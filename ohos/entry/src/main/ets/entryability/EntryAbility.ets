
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
import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { geoLocationManager } from '@kit.LocationKit';
import { calendarManager } from '@kit.CalendarKit';
import { AGENT_ID, AGENT_ENTRY_QUERY_KEY, AGENT_ENTRY_VISIBLE_KEY } from '../agent/AgentConfig';
import { PetalMapPlatformViewFactory } from './PetalMapPlatformViewFactory';
import { mapCommon, navi, site } from '@kit.MapKit';
import { window } from '@kit.ArkUI';
import { resetStartupProgress, updateStartupProgress } from '../startup/StartupProgress';

const AGENT_CHANNEL = 'tripwise/agent';
const STORAGE_CHANNEL = 'tripwise/storage';
const PLATFORM_CHANNEL = 'tripwise/platform';
const HUAWEI_CHANNEL = 'tripwise/huawei_account';
const CALENDAR_CHANNEL = 'tripwise/calendar';
const MAP_SERVICE_CHANNEL = 'tripwise/map/service';
const MAP_VIEW_CHANNEL = 'tripwise/map/view';
const MAP_VIEW_TYPE = 'tripwise/map';
const HILOG_DOMAIN = 0x0001;
const TAG = 'TripwiseAgent';

interface PetalMapPlacePayload {
  id: string;
  name: string;
  address: string;
  longitude: number;
  latitude: number;
}

interface PetalRouteCoordinate {
  longitude: number;
  latitude: number;
}

interface PetalRouteSegmentPayload {
  polyline: Array<PetalRouteCoordinate>;
  distanceMeters: number;
  durationSeconds: number;
}

export default class EntryAbility extends FlutterAbility {
  private agentController: FunctionController = new FunctionController();

  onWindowStageCreate(windowStage: window.WindowStage): void {
    try {
      const color: number = this.context.resourceManager.getColorSync(
        $r('app.color.start_window_background').id);
      windowStage.getMainWindowSync().setWindowBackgroundColor(
        `#${(color >>> 0).toString(16).padStart(8, '0')}`);
    } catch (err) {
      hilog.warn(HILOG_DOMAIN, TAG, 'startup window background unavailable');
    }
    super.onWindowStageCreate(windowStage);
  }

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    resetStartupProgress();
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
        if (call.method === 'startupProgress') {
          if (updateStartupProgress(call.argument('progress') as number)) {
            result.success(null);
          } else {
            result.error('INVALID_PROGRESS', 'Startup progress must be a finite number', null);
          }
          return;
        }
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

    const calendarChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      CALENDAR_CHANNEL,
    );
    calendarChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        this.onCalendarCall(call, result, abilityContext);
      },
    });

    const mapViewChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      MAP_VIEW_CHANNEL,
    );
    const mapViewFactory = new PetalMapPlatformViewFactory(mapViewChannel);
    flutterEngine.getPlatformViewsController()?.getRegistry().registerViewFactory(
      MAP_VIEW_TYPE,
      mapViewFactory,
    );
    mapViewChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        if (call.method !== 'updateMap') {
          result.notImplemented();
          return;
        }
        const viewId = call.argument('viewId') as number;
        const markers = call.argument('markers') as Object;
        const routes = call.argument('routes') as Object;
        const initialCenter = call.argument('initialCenter') as Object | null | undefined;
        const selectedMarkerId = call.argument('selectedMarkerId') as Object;
        const bottomInsetPixels = call.argument('bottomInsetPixels') as Object | null | undefined;
        if (typeof viewId !== 'number' || !Number.isInteger(viewId)) {
          result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
          return;
        }
        if (!mapViewFactory.updateMap(viewId, markers, routes, initialCenter,
          selectedMarkerId, bottomInsetPixels)) {
          result.error('MAP_VIEW_NOT_FOUND', 'MAP_VIEW_NOT_FOUND', null);
          return;
        }
        result.success(null);
      },
    });

    const mapServiceChannel = new MethodChannel(
      flutterEngine.getDartExecutor(),
      MAP_SERVICE_CHANNEL,
    );
    mapServiceChannel.setMethodCallHandler({
      onMethodCall: (call: MethodCall, result: MethodResult): void => {
        this.onMapServiceCall(call, result, abilityContext);
      },
    });
  }

  private onMapServiceCall(
    call: MethodCall,
    result: MethodResult,
    context: common.UIAbilityContext,
  ): void {
    if (call.method === 'currentLocation') {
      abilityAccessCtrl.createAtManager().requestPermissionsFromUser(context,
        ['ohos.permission.APPROXIMATELY_LOCATION', 'ohos.permission.LOCATION'])
        .then((permissionResult) => {
          if (!permissionResult.authResults.some((status: number) => status === 0)) {
            result.error('LOCATION_PERMISSION_DENIED', 'LOCATION_PERMISSION_DENIED', null);
            return;
          }
          geoLocationManager.getCurrentLocation()
            .then((location) => result.success({
              longitude: location.longitude,
              latitude: location.latitude,
            }))
            .catch((error: BusinessError) => {
              hilog.error(HILOG_DOMAIN, TAG, 'location failed: %{public}s', JSON.stringify(error));
              result.error('LOCATION_UNAVAILABLE', 'LOCATION_UNAVAILABLE', null);
            });
        })
        .catch((error: BusinessError) => {
          hilog.error(HILOG_DOMAIN, TAG, 'location permission failed: %{public}s', JSON.stringify(error));
          result.error('LOCATION_PERMISSION_DENIED', 'LOCATION_PERMISSION_DENIED', null);
        });
      return;
    }

    if (call.method === 'nearbyAttractions') {
      const longitude = call.argument('longitude') as number;
      const latitude = call.argument('latitude') as number;
      if (!this.isValidCoordinate(longitude, latitude)) {
        result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
        return;
      }
      site.nearbySearch(context, {
        query: '景点',
        location: { longitude: longitude, latitude: latitude },
        radius: 15000,
        pageSize: 20,
      }).then((response: site.NearbySearchResult) => {
        result.success({ places: this.mapPlaces(response.sites) });
      }).catch((error: BusinessError) => this.replyMapError(result, error, false));
      return;
    }

    if (call.method === 'searchPlaces') {
      const keyword = call.argument('keyword') as string;
      const city = call.argument('city') as string;
      if (typeof keyword !== 'string' || keyword.trim().length === 0) {
        result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
        return;
      }
      const query = typeof city === 'string' && city.trim().length > 0
        ? `${city.trim()} ${keyword.trim()}`
        : keyword.trim();
      site.searchByText(context, { query: query })
        .then((response: site.SearchByTextResult) => {
          result.success({ places: this.mapPlaces(response.sites) });
        })
        .catch((error: BusinessError) => this.replyMapError(result, error, false));
      return;
    }

    if (call.method === 'geocode') {
      const address = call.argument('address') as string;
      const city = call.argument('city') as string;
      if (typeof address !== 'string' || address.trim().length === 0) {
        result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
        return;
      }
      const query = typeof city === 'string' && city.trim().length > 0
        ? `${city.trim()} ${address.trim()}`
        : address.trim();
      site.geocode(context, { query: query })
        .then((response: site.GeocodeResult) => {
          result.success({ places: this.mapPlaces(response.sites) });
        })
        .catch((error: BusinessError) => this.replyMapError(result, error, false));
      return;
    }

    if (call.method === 'planRoute') {
      this.planPetalRoute(call, result, context);
      return;
    }

    result.notImplemented();
  }

  private mapPlaces(sites: Array<site.Site> | undefined): Array<PetalMapPlacePayload> {
    const places: Array<PetalMapPlacePayload> = [];
    if (sites === undefined) {
      return places;
    }
    for (const place of sites) {
      const point = place.location;
      if (point === undefined || !this.isValidCoordinate(point.longitude, point.latitude)) {
        continue;
      }
      const mappedPlace: PetalMapPlacePayload = {
        id: place.siteId,
        name: place.name ?? '',
        address: place.formatAddress ?? '',
        longitude: point.longitude,
        latitude: point.latitude,
      };
      places.push(mappedPlace);
    }
    return places;
  }

  private planPetalRoute(
    call: MethodCall,
    result: MethodResult,
    context: common.UIAbilityContext,
  ): void {
    const mode = call.argument('mode') as string;
    const rawPoints = call.argument('points') as Array<Object>;
    if (mode !== 'driving' && mode !== 'walking' && mode !== 'cycling') {
      result.error('MAP_UNSUPPORTED_MODE', 'MAP_UNSUPPORTED_MODE', null);
      return;
    }
    if (!Array.isArray(rawPoints) || rawPoints.length < 2) {
      result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
      return;
    }

    const points: Array<mapCommon.LatLng> = [];
    for (const rawPoint of rawPoints) {
      const point = rawPoint as Map<string, Object>;
      const longitude = point.get('longitude');
      const latitude = point.get('latitude');
      if (typeof longitude !== 'number' || typeof latitude !== 'number' ||
        !this.isValidCoordinate(longitude, latitude)) {
        result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
        return;
      }
      points.push({ longitude: longitude, latitude: latitude });
    }

    this.planRouteSegments(mode, points, context)
      .then((segments: Array<PetalRouteSegmentPayload>) => result.success({ mode: mode, segments: segments }))
      .catch((error: BusinessError) => this.replyMapError(result, error, true));
  }

  private async planRouteSegments(
    mode: string,
    points: Array<mapCommon.LatLng>,
    context: common.UIAbilityContext,
  ): Promise<Array<PetalRouteSegmentPayload>> {
    const segments: Array<PetalRouteSegmentPayload> = [];
    for (let index = 0; index < points.length - 1; index++) {
      const start = points[index];
      const end = points[index + 1];
      const params: navi.RouteParams = {
        origins: [{ longitude: start.longitude, latitude: start.latitude }],
        destination: { longitude: end.longitude, latitude: end.latitude },
      };
      let response: navi.RouteResult;
      if (mode === 'driving') {
        response = await navi.getDrivingRoutes(context, params as navi.DrivingRouteParams);
      } else if (mode === 'walking') {
        response = await navi.getWalkingRoutes(context, params);
      } else {
        response = await navi.getCyclingRoutes(context, params);
      }
      const route = response.routes[0];
      if (route === undefined) {
        throw new Error('MAP_ROUTE_FAILED');
      }
      const overview = route.overviewPolyline;
      if (overview === undefined || overview.length < 2) {
        throw new Error('MAP_ROUTE_FAILED');
      }
      const polyline: Array<PetalRouteCoordinate> = [];
      for (const coordinate of overview) {
        const routeCoordinate: PetalRouteCoordinate = {
          longitude: coordinate.longitude,
          latitude: coordinate.latitude,
        };
        polyline.push(routeCoordinate);
      }
      let distanceMeters: number = 0;
      let durationSeconds: number = 0;
      for (const step of route.steps) {
        distanceMeters += step.distance ?? 0;
        durationSeconds += step.duration ?? 0;
      }
      const segment: PetalRouteSegmentPayload = {
        polyline: polyline,
        distanceMeters: distanceMeters,
        durationSeconds: durationSeconds,
      };
      segments.push(segment);
    }
    return segments;
  }

  private isValidCoordinate(longitude: number, latitude: number): boolean {
    return Number.isFinite(longitude) && Number.isFinite(latitude) &&
      longitude >= -180 && longitude <= 180 && latitude >= -90 && latitude <= 90;
  }

  private replyMapError(result: MethodResult, error: BusinessError, isRoute: boolean): void {
    let code = isRoute ? 'MAP_ROUTE_FAILED' : 'MAP_UNAVAILABLE';
    if (error.code === 401) {
      code = 'INVALID_ARGUMENT';
    } else if (error.code === 1002600002) {
      code = 'MAP_NETWORK_UNAVAILABLE';
    } else if (error.code === 1002600003) {
      code = 'MAP_AUTH_FAILED';
    } else if (error.code === 1002600004) {
      code = 'MAP_NOT_ENABLED';
    } else if (error.code === 1002603001) {
      code = 'MAP_NO_RESULT';
    }
    result.error(code, code, null);
  }

  private onCalendarCall(
    call: MethodCall,
    result: MethodResult,
    context: common.UIAbilityContext,
  ): void {
    if (call.method !== 'addTicketReminder') {
      result.notImplemented();
      return;
    }

    const title = call.argument('title') as string;
    const description = call.argument('description') as string;
    const location = call.argument('location') as string;
    const startTimeMs = call.argument('startTimeMs') as number;
    const endTimeMs = call.argument('endTimeMs') as number;
    const isAllDay = call.argument('isAllDay') as boolean;
    const reminderMinutes = call.argument('reminderMinutes') as Array<number>;

    if (typeof title !== 'string' || title.trim().length === 0 ||
      typeof description !== 'string' || typeof location !== 'string' ||
      typeof startTimeMs !== 'number' || !Number.isInteger(startTimeMs) ||
      startTimeMs < 1000000000000 || startTimeMs > 9999999999999 ||
      typeof endTimeMs !== 'number' || !Number.isInteger(endTimeMs) ||
      endTimeMs <= startTimeMs || endTimeMs > 9999999999999 ||
      typeof isAllDay !== 'boolean' || !Array.isArray(reminderMinutes)) {
      result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
      return;
    }
    for (const minutes of reminderMinutes) {
      if (typeof minutes !== 'number' || !Number.isInteger(minutes) || minutes < 0) {
        result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
        return;
      }
    }

    const event: calendarManager.Event = {
      type: calendarManager.EventType.NORMAL,
      title: title,
      description: description,
      location: { location: location },
      startTime: startTimeMs,
      endTime: endTimeMs,
      isAllDay: isAllDay,
      reminderTime: reminderMinutes,
    };

    try {
      calendarManager.getCalendarManager(context).editEvent(event)
        .then((eventId: number) => {
          if (eventId < 0) {
            result.success({ status: 'cancelled' });
          } else if (eventId > 0) {
            result.success({ status: 'saved', eventId: eventId });
          } else {
            result.error('FAILED', 'FAILED', null);
          }
        })
        .catch((err: BusinessError) => this.replyCalendarError(result, err));
    } catch (err) {
      this.replyCalendarError(result, err as BusinessError);
    }
  }

  private replyCalendarError(result: MethodResult, err: BusinessError): void {
    if (err.code === 801) {
      result.error('CALENDAR_UNSUPPORTED', 'CALENDAR_UNSUPPORTED', null);
      return;
    }
    if (err.code === 201) {
      result.error('PERMISSION_DENIED', 'PERMISSION_DENIED', null);
      return;
    }
    if (err.code === 401) {
      result.error('INVALID_ARGUMENT', 'INVALID_ARGUMENT', null);
      return;
    }
    result.error('FAILED', 'FAILED', null);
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
