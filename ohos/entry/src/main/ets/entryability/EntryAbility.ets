
import { FlutterAbility, FlutterEngine } from '@ohos/flutter_ohos';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';
import MethodChannel, { MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { FunctionController } from '@kit.AgentFrameworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { fileIo as fs, picker } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { authentication } from '@kit.AccountKit';
import { systemShare } from '@kit.ShareKit';
import { common } from '@kit.AbilityKit';
import { AGENT_ID, AGENT_ENTRY_QUERY_KEY, AGENT_ENTRY_VISIBLE_KEY } from '../agent/AgentConfig';

const AGENT_CHANNEL = 'tripwise/agent';
const STORAGE_CHANNEL = 'tripwise/storage';
const PLATFORM_CHANNEL = 'tripwise/platform';
const HUAWEI_CHANNEL = 'tripwise/huawei_account';
const HILOG_DOMAIN = 0x0001;
const TAG = 'TripwiseAgent';

export default class EntryAbility extends FlutterAbility {
  private agentController: FunctionController = new FunctionController();

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)

    const abilityContext = this.context as common.UIAbilityContext;

    const agentChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      AGENT_CHANNEL,
    );
    agentChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        if (call.method === 'isAvailable') {
          this.checkAgentSupport()
            .then((supported: boolean) => result.success(supported));
          return;
        }
        if (call.method === 'launchAgent') {
          const prompt = (call.argument('prompt') as string) ?? '';
          this.checkAgentSupport()
            .then((supported: boolean) => {
              if (supported) {
                AppStorage.setOrCreate(AGENT_ENTRY_QUERY_KEY, prompt);
                AppStorage.setOrCreate(AGENT_ENTRY_VISIBLE_KEY, true);
              }
              result.success(supported);
            });
          return;
        }
        result.notImplemented();
      },
    });

    const platformChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      PLATFORM_CHANNEL,
    );
    platformChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        if (call.method !== 'shareText') {
          result.notImplemented();
          return;
        }
        const title = (call.argument('title') as string) ?? '行程有谱';
        const text = (call.argument('text') as string) ?? '';
        const record: systemShare.SharedRecord = {
          utd: 'general.plain-text',
          content: text,
          title: title,
        };
        const data = new systemShare.SharedData(record);
        const controller = new systemShare.ShareController(data);
        controller.show(abilityContext, {})
          .then(() => result.success(null))
          .catch((err: BusinessError) =>
            result.error('SHARE_FAILED', `${err.code}: ${err.message}`, null));
      },
    });

    const huaweiChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      HUAWEI_CHANNEL,
    );
    huaweiChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        if (call.method !== 'login') {
          result.notImplemented();
          return;
        }
        try {
          const provider = new authentication.HuaweiIDProvider();
          const request: authentication.AuthorizationWithHuaweiIDRequest =
            provider.createAuthorizationWithHuaweiIDRequest();
          request.scopes = ['openid'];
          request.permissions = [];
          const controller = new authentication.AuthenticationController(abilityContext);
          controller.executeRequest(request)
            .then((response: authentication.AuthenticationResponse) => {
              const authResponse =
                response as authentication.AuthorizationWithHuaweiIDResponse;
              const code = authResponse.data?.authorizationCode ?? '';
              if (code.length > 0) {
                result.success(code);
              } else {
                result.error('HUAWEI_LOGIN_EMPTY', '未获取到授权码', null);
              }
            })
            .catch((err: BusinessError) =>
              result.error('HUAWEI_LOGIN_FAILED', `${err.code}: ${err.message}`, null));
        } catch (err) {
          const failure = err as BusinessError;
          result.error('HUAWEI_LOGIN_ERROR', `${failure.code}: ${failure.message}`, null);
        }
      },
    });

    const storageChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      STORAGE_CHANNEL,
    );
    storageChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        this.onStorageCall(call, result);
      },
    });
  }

  // Kit 仅在 HarmonyOS 6.0(20)+ 真机可用；任何失败都按“不支持”返回，由 Flutter 侧走演示模式。
  // 常见错误码：1022400011 未同意隐私协议 / 1022400012 未登录华为账号 / 1022400013 网络异常。
  private checkAgentSupport(): Promise<boolean> {
    if (AGENT_ID.length === 0) {
      hilog.warn(HILOG_DOMAIN, TAG,
        'AGENT_ID is empty. Create an agent on the Celia open platform, then fill it in AgentConfig.ets.');
      return Promise.resolve(false);
    }
    return this.agentController.isAgentSupport(this.context, AGENT_ID)
      .catch((err: BusinessError) => {
        hilog.error(HILOG_DOMAIN, TAG,
          'isAgentSupport failed: %{public}d %{public}s', err.code, err.message);
        return false;
      });
  }

  // 应用数据持久化:写入沙箱 filesDir 的单个 JSON 文件,文件名只允许简单标识符,
  // 防止路径穿越。读取失败(不存在/损坏)一律返回 null,由 Dart 侧重新播种。
  private onStorageCall(call: MethodCall, result: MethodResult): void {
    if (call.method === 'filesDirectory') {
      result.success(this.context.filesDir);
      return;
    }
    if (call.method === 'pickImages') {
      const requestedCount = Number(call.argument('maxCount') ?? 10);
      const maxCount = Math.max(1, Math.min(10, Math.floor(requestedCount)));
      this.pickImages(maxCount)
        .then((paths: Array<string>) => result.success(paths))
        .catch((err: BusinessError) => {
          hilog.error(HILOG_DOMAIN, TAG, 'image pick failed: %{public}s', JSON.stringify(err));
          result.error('IMAGE_PICK_FAILED', '无法读取所选图片', null);
        });
      return;
    }
    if (call.method === 'readImage') {
      const path = (call.argument('path') as string) ?? '';
      if (!this.isValidImagePath(path)) {
        result.success(null);
        return;
      }
      try {
        const fullPath = `${this.context.filesDir}/${path}`;
        const stat = fs.statSync(fullPath);
        const fd = fs.openSync(fullPath, fs.OpenMode.READ_ONLY).fd;
        try {
          const buffer = new ArrayBuffer(stat.size);
          const length = fs.readSync(fd, buffer, { length: stat.size });
          result.success(new Uint8Array(buffer, 0, length));
        } finally {
          fs.closeSync(fd);
        }
      } catch (err) {
        result.success(null);
      }
      return;
    }
    if (call.method === 'deleteImages') {
      const paths = call.argument('paths') as Array<string> ?? [];
      if (!paths.every((path: string) => this.isValidImagePath(path))) {
        result.success(false);
        return;
      }
      try {
        for (const path of paths) {
          const fullPath = `${this.context.filesDir}/${path}`;
          try {
            fs.unlinkSync(fullPath);
          } catch (err) {
            // Missing files are already deleted; any other failure is reported below.
            if (fs.accessSync(fullPath)) {
              throw new Error('Failed to delete image');
            }
          }
        }
        result.success(true);
      } catch (err) {
        result.success(false);
      }
      return;
    }
    if (call.method === 'cleanupUnusedImages') {
      const referencedPaths = call.argument('referencedPaths') as Array<string> ?? [];
      if (!referencedPaths.every((path: string) => this.isValidImagePath(path))) {
        result.success(false);
        return;
      }
      const referenced = new Set<string>(referencedPaths);
      const imagesDirectory = `${this.context.filesDir}/images`;
      try {
        if (!fs.accessSync(imagesDirectory)) {
          result.success(true);
          return;
        }
        for (const name of fs.listFileSync(imagesDirectory)) {
          if (!/^[A-Za-z0-9_-][A-Za-z0-9._-]*\.(jpg|jpeg|png|webp|heic|gif|bmp|img)$/i.test(name)) {
            continue;
          }
          const relativePath = `images/${name}`;
          if (referenced.has(relativePath)) continue;
          const fullPath = `${imagesDirectory}/${name}`;
          const stat = fs.statSync(fullPath);
          if (stat.isFile() && !stat.isSymbolicLink()) {
            fs.unlinkSync(fullPath);
          }
        }
        result.success(true);
      } catch (err) {
        hilog.error(HILOG_DOMAIN, TAG, 'unused image cleanup failed: %{public}s', JSON.stringify(err));
        result.success(false);
      }
      return;
    }
    if (call.method === 'importArchiveFile') {
      this.importArchiveFile()
        .then((name: string | null) => result.success(name))
        .catch((err: BusinessError) => {
          hilog.error(HILOG_DOMAIN, TAG, 'archive import picker failed: %{public}s', JSON.stringify(err));
          result.error('ARCHIVE_PICK_FAILED', '无法打开所选 ZIP 文件', null);
        });
      return;
    }
    if (call.method === 'exportArchiveFile') {
      const sourceName = (call.argument('sourceName') as string) ?? '';
      const suggestedName = (call.argument('suggestedName') as string) ?? 'tripwise-backup.zip';
      if (!this.isValidStorageName(sourceName) || !this.isValidExportName(suggestedName)) {
        result.success(false);
        return;
      }
      this.exportArchiveFile(sourceName, suggestedName)
        .then((saved: boolean) => result.success(saved))
        .catch((err: BusinessError) => {
          hilog.error(HILOG_DOMAIN, TAG, 'archive export picker failed: %{public}s', JSON.stringify(err));
          result.error('ARCHIVE_SAVE_FAILED', '无法保存 ZIP 备份', null);
        });
      return;
    }
    if (call.method === 'deleteTemporaryFile') {
      const name = (call.argument('name') as string) ?? '';
      if (!/^tripwise_import_[0-9]+\.zip$/.test(name)) {
        result.success(false);
        return;
      }
      try {
        fs.unlinkSync(`${this.context.filesDir}/${name}`);
        result.success(true);
      } catch (err) {
        result.success(false);
      }
      return;
    }
    if (call.method === 'read') {
      const name = (call.argument('name') as string) ?? '';
      if (!this.isValidStorageName(name)) {
        result.success(null);
        return;
      }
      const filePath = `${this.context.filesDir}/${name}`;
      try {
        fs.accessSync(filePath);
        const stat = fs.statSync(filePath);
        if (!stat.isFile()) {
          result.success(null);
          return;
        }
        // options 缺省时 length 默认为整个文件长度。
        result.success(fs.readTextSync(filePath));
      } catch (err) {
        result.success(null);
      }
      return;
    }
    if (call.method === 'write') {
      const name = (call.argument('name') as string) ?? '';
      const content = (call.argument('content') as string) ?? '';
      if (!this.isValidStorageName(name)) {
        result.success(false);
        return;
      }
      const filePath = `${this.context.filesDir}/${name}`;
      try {
        const file = fs.openSync(filePath,
          fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
        fs.writeSync(file.fd, content);
        fs.closeSync(file.fd);
        result.success(true);
      } catch (err) {
        hilog.error(HILOG_DOMAIN, TAG, 'storage write failed: %{public}s', JSON.stringify(err));
        result.success(false);
      }
      return;
    }
    result.notImplemented();
  }

  private isValidStorageName(name: string): boolean {
    return name.length > 0 && /^[A-Za-z0-9._-]+$/.test(name) && !name.startsWith('.');
  }

  private isValidImagePath(path: string): boolean {
    return /^images\/[A-Za-z0-9_-][A-Za-z0-9._-]*\.(jpg|jpeg|png|webp|heic|gif|bmp|img)$/i.test(path);
  }

  private isValidExportName(name: string): boolean {
    return /^tripwise-backup\.zip$/i.test(name);
  }

  private async pickImages(maxCount: number): Promise<Array<string>> {
    const options: photoAccessHelper.PhotoSelectOptions = {
      MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
      maxSelectNumber: maxCount,
    };
    const selected = await new photoAccessHelper.PhotoViewPicker().select(options);
    if (selected.photoUris.length === 0) return [];

    const imagesDirectory = `${this.context.filesDir}/images`;
    try {
      fs.mkdirSync(imagesDirectory, true);
    } catch (err) {
      if (!fs.accessSync(imagesDirectory)) {
        throw new Error('Failed to create image directory');
      }
    }

    const copied: Array<string> = [];
    try {
      for (let index = 0; index < selected.photoUris.length; index++) {
        const sourceUri = selected.photoUris[index];
        const extension = this.imageExtension(sourceUri);
        const name = `ticket_${Date.now()}_${index}_${this.mediaSequence++}${extension}`;
        const destination = `${imagesDirectory}/${name}`;
        copied.push(`images/${name}`);
        let sourceFd: number = -1;
        let destinationFd: number = -1;
        try {
          sourceFd = fs.openSync(sourceUri, fs.OpenMode.READ_ONLY).fd;
          destinationFd = fs.openSync(destination,
            fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC).fd;
          fs.copyFileSync(sourceFd, destinationFd);
        } finally {
          if (sourceFd >= 0) fs.closeSync(sourceFd);
          if (destinationFd >= 0) fs.closeSync(destinationFd);
        }
      }
      return copied;
    } catch (err) {
      for (const path of copied) {
        try {
          fs.unlinkSync(`${this.context.filesDir}/${path}`);
        } catch (cleanupError) {
          hilog.warn(HILOG_DOMAIN, TAG, 'image cleanup failed: %{public}s', JSON.stringify(cleanupError));
        }
      }
      throw new Error('Failed to copy selected image');
    }
  }

  private imageExtension(uri: string): string {
    const match = uri.split(/[?#]/)[0].match(/\.(jpg|jpeg|png|webp|heic|gif|bmp)$/i);
    return match == null ? '.img' : `.${match[1].toLowerCase()}`;
  }

  private async importArchiveFile(): Promise<string | null> {
    const documentPicker = new picker.DocumentViewPicker(this.context as common.UIAbilityContext);
    const selected = await documentPicker.select({
      fileSuffixFilters: ['ZIP archive|.zip'],
      maxSelectNumber: 1,
    });
    if (selected.length === 0) return null;
    const sourceStat = fs.statSync(selected[0]);
    if (sourceStat.size <= 0 || sourceStat.size > 512 * 1024 * 1024) {
      throw new Error('ZIP file exceeds the supported size');
    }

    const name = `tripwise_import_${Date.now()}.zip`;
    let sourceFd: number = -1;
    let destinationFd: number = -1;
    try {
      sourceFd = fs.openSync(selected[0], fs.OpenMode.READ_ONLY).fd;
      destinationFd = fs.openSync(`${this.context.filesDir}/${name}`,
        fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC).fd;
      fs.copyFileSync(sourceFd, destinationFd);
    } finally {
      if (sourceFd >= 0) fs.closeSync(sourceFd);
      if (destinationFd >= 0) fs.closeSync(destinationFd);
    }
    return name;
  }

  private async exportArchiveFile(sourceName: string, suggestedName: string): Promise<boolean> {
    const documentPicker = new picker.DocumentViewPicker(this.context as common.UIAbilityContext);
    const saved = await documentPicker.save({
      newFileNames: [suggestedName],
      fileSuffixChoices: ['ZIP archive|.zip'],
    });
    if (saved.length === 0) return false;

    let sourceFd: number = -1;
    let destinationFd: number = -1;
    try {
      sourceFd = fs.openSync(
        `${this.context.filesDir}/${sourceName}`,
        fs.OpenMode.READ_ONLY,
      ).fd;
      destinationFd = fs.openSync(saved[0],
        fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC).fd;
      fs.copyFileSync(sourceFd, destinationFd);
    } finally {
      if (sourceFd >= 0) fs.closeSync(sourceFd);
      if (destinationFd >= 0) fs.closeSync(destinationFd);
    }
    return true;
  }

  private mediaSequence: number = 0;
}
