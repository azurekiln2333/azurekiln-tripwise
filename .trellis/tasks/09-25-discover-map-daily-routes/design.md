# 设计：发现地图与每日线路预览

## Scope Boundary

本任务只增加 Petal MapKit 地点浏览、共享地点坐标和每日真实路线预览。保留现有底部导航、发现页目录/筛选和行程编辑状态。无定位权限时仍能用搜索浏览地图；不启用后台定位。

## Architecture

- Flutter 页面负责搜索、结果列表、目的地筛选、每日活动顺序、缺坐标提示和路由错误文案。
- Dart `PetalMapService` 通过一个原生 MethodChannel 请求 Petal POI 搜索和路线规划，并把 provider payload 转换成应用内 typed DTO；UI 不解析原生 `unknown` payload。
- HarmonyOS 原生层注册 `tripwise/petal-map` `PlatformViewFactory`，承载 `@kit.MapKit` 的 ArkUI `MapComponent`。工厂接收当前标记/路线配置并绘制 marker 和路线 polyline；平台视图负责转发地图 marker 选择事件并在 dispose 时释放 controller/listeners。
- `EntryAbility.configureFlutterEngine` 注册 platform view factory 和 MapKit MethodChannel handler，复用现有原生桥接注册位置。
- `TripPlace` 是应用级地点、景点、住宿、餐饮和购物的共享实体，增加可空纬度、经度和 Petal POI ID。坐标由用户从 MapKit 搜索结果确认后写入 `AppRepository`；旧 Activity 的名称/地址不做自动地理编码。
- 每日路线页按 `Trip.activitiesOf(dayIndex)` 的顺序收集所有可复用地点活动，并经 `placeId` 从 `AppRepository` 取共享 `TripPlace`。缺少坐标时明确提示线路不完整，不跨过未定位活动连接其前后两点。
- 每段使用用户选择的 Petal 路线方式规划；驾驶等支持多途经点的请求按 API 限额批次提交，公交路线按设备 API 能力保护。所有结果转换为真实路线 polyline 后再交给 MapComponent 绘制。

## User Flows

1. 发现页保留现有“目的地”浏览，并增加“地图”入口。用户在地图模式输入关键词后，通过 Petal `site.searchByText` 获取 POI；选择结果时列表高亮、地图居中并显示详情。空关键词、空结果、网络、认证或 MapKit 服务错误都有明确状态。
2. 地点编辑页提供 Petal POI 搜索/选择。用户明确选中真实结果后才保存 `TripPlace` 的坐标和 POI ID；清除结果时只清除地图定位字段，不删除地点或活动。
3. 行程预览的每日卡可点击进入地图预览。页面按当天顺序显示带编号 marker、已规划的真实道路 route 和地点清单；缺坐标的地点保留在清单并可打开补录流程。
4. 网络、MapKit 授权或路线规划失败时显示错误状态，不伪造直线 fallback；已有行程数据不受影响。

## Data Contracts

- `AppRepository.places` is the canonical app catalogue; `placeFor(Activity)` resolves every trip and day through `Activity.placeId`. App backup version 3 stores `places` at the root.
- `Trip.legacyPlaces` is temporary compatibility data decoded from old per-trip `places`; repository migration promotes it and clears it before persistence. Missing legacy IDs get stable trip/activity-derived IDs. Conflicting IDs with different payloads get distinct IDs and remapped references; names never determine identity.
- Templates reference the same app catalogue. Deleting a trip keeps its places. `clearAll()` clears trips, templates, places and favourites.
- Single-trip shares keep format version 1 and add an optional `places` sidecar limited to referenced entities. Import resolves collisions without changing existing app entities. Old shares with nested places remain readable.
- Image cleanup includes all global places, including places without an itinerary reference, plus activity snapshots, templates, expense receipts and trip media.
- `TripPlace.latitude` / `longitude` 同时为空或同时为有效有限数值；纬度范围 `[-90, 90]`，经度范围 `[-180, 180]`。`petalPoiId` 可空。
- 旧 JSON 缺坐标字段时读取为 null；序列化时空字段省略。`Activity` 保留共享信息快照用于独立复制/旧版本兼容，展示和写入以全局地点为准，时间/备注/交通文本保留各自安排。
- POI 搜索输入：关键词及可选城市限定；输出：provider ID、名称、地址和坐标。搜索失败返回明确错误类型，不返回伪造候选。
- Route input：路线方式和有序坐标列表；输出：每个连续规划片段的真实 polyline / 可读错误。纬经度和 API 模式映射只在 MapKit 适配层处理。
- API 5.1.0(18) 不保证公交路线函数；运行时能力不足时，公交方式显示不可用提示，不尝试调用更高版本 API。

## Compatibility / Failure Handling

- MapKit service reports app-authentication, map-permission, network, quota and API-capability failures; Dart error DTO preserves a stable code and safe display message.
- The project already declares `ohos.permission.INTERNET`. Map browsing and static itinerary points do not require current-location permission.
- Existing backups load without coordinate fields. They show unmapped places and a user-triggered search action; they are not auto-mutated on open.
- A day with missing coordinates is marked incomplete. Route calls are made only for continuous resolved sequences; no route is rendered across a missing stop.
- API failure does not change activity order, place identity, or repository data.

## Verification

- Model serialization tests cover null/valid coordinates, range validation, and old JSON.
- Service tests cover POI DTO decoding, route DTO/error mapping, ordered coordinates, and gaps.
- Widget tests cover map/list entry, POI selection, day-card navigation, missing-coordinate prompts, and route failure states.
- Run `flutter analyze`, `flutter test --no-pub`, `git diff --check`, and `flutter build hap --debug`. On HarmonyOS device, separately verify MapKit authentication, markers, gestures, POI search, route planning, lifecycle disposal, and unavailable/error states.

## Risks / Deferred

- Runtime MapKit search/routing requires a valid app identity, service authorization, device support, network and quota. The repo currently contains no explicit Petal MapKit configuration, so a successful compile alone does not prove provider calls will succeed.
- Transit route API starts at API 5.1.1(19), while the app compatible SDK is 5.1.0(18); the route mode must remain guarded and unavailable on unsupported devices.
- Long inter-city route requests may exceed provider region/distance limits. Show provider failures by segment; do not draw a false complete route.
- No current location, continuous tracking, spoken navigation, cloud proxy or AMap provider is included.
