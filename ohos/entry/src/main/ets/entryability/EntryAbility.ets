
import { FlutterAbility, FlutterEngine } from '@ohos/flutter_ohos';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';
import MethodChannel, { MethodResult } from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import MethodCall from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodCall';
import { FunctionController } from '@kit.AgentFrameworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { fileIo as fs } from '@kit.CoreFileKit';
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
}
