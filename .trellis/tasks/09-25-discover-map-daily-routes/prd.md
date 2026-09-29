# 发现地图与每日线路预览

## Goal

在发现页提供真实地图地点浏览，并让用户从行程单按天打开该日线路预览；地点保存在应用级共享目录中，所有行程和日期都可引用同一地点及其位置。

## Background / Confirmed Facts

- `DiscoverPage` 当前展示本地目的地目录、文本搜索和标签筛选；`Destination` 没有坐标。
- 行程中的可复用 `TripPlace` 与 `Activity.placeId` 已支持同一地点跨日引用；`TripPlace` 当前只有名称、地址等文字字段，没有坐标或地图 POI ID。
- `Trip.activitiesOf(dayIndex)` 按行程活动顺序提供当天数据。每日行程卡已处于预览/编辑模式，但预览卡目前不能打开地图。
- 本机 DevEco SDK 提供 `@kit.MapKit` 的 ArkUI `MapComponent`、Petal 地点搜索和路线 API；当前工程兼容 API 为 5.1.0(18)。公交路线 API 从 5.1.1(19) 起，必须做 API 可用性保护。
- 本机 Flutter HarmonyOS SDK 支持 `OhosView` 和 ArkTS `PlatformViewFactory`，可承载原生地图组件；MapKit 服务仍受网络、应用认证和服务授权状态影响。
- 项目规范要求没有真实地图数据时显示明确不可用状态，不绘制伪造地图或路线；旧 JSON 必须能继续读取。

## Requirements

- Daily itinerary cards always expose direct edit and route preview icons in both modes. Separate schedule, departure/arrival, and accommodation times above place details; narrow screens and large text move day actions below the heading.
- 地点目录属于应用：景点、普通地点、住宿、餐饮、购物和站点添加一次后，各行程、各天都能引用。共享地点保存名称、地址、标签、说明、坐标和现有门票信息；活动的日期、时间、备注、入住/退房时间与完成状态独立。
- 原有行程和模板中的地点迁入根级 `places`。保留已有跨日 ID 引用；ID 冲突时重映射，不按名称合并不同地点。删除行程保留共享地点，清空应用数据才移除目录。
- JSON / ZIP 备份包含全局目录及其图片；单行程分享包只携带该行程引用的地点，导入时不得覆盖现有地点或行程。
- 发现页地图默认按所选目的地搜索目录中的知名景点并展示真实 POI 标记，无需先创建行程或输入搜索词。
- 发现页保留现有目的地目录和搜索/标签能力，并提供地图浏览入口。地图地点来自 Petal MapKit 的真实搜索结果，结果可在地图标记与地点列表间对应；加载、空结果、无网络和服务未授权状态需清楚展示。
- 使用 Petal MapKit 原生 `MapComponent`，通过 Flutter HarmonyOS 原生视图桥接接入。地图生命周期、用户手势和 Flutter 页面切换需正确处理。
- `TripPlace` 增加可选坐标及 provider POI 标识等必要字段。缺少这些新字段的旧备份继续正常读取；不能根据名称或地址伪造精确坐标。
- 行程单预览模式中的每一天可点击进入当日地图预览。预览按当天活动顺序呈现地点、序号和 Petal 路线规划返回的真实道路线路；未定位地点需指出并提供补录入口，不得静默遗漏或错误落点。
- 地点编辑/选择流程能从真实 Petal POI 搜索结果为共享地点补充坐标；坐标保存在 `TripPlace`，所有复用该地点的日期同步使用该坐标。
- 当日预览提供 Petal 支持的路线方式选择。道路路线按当天活动顺序计算；公交 API 按当前设备版本能力做运行时保护。
- 地图服务不可用、地点坐标缺失或路线计算失败时保留原行程数据，明确指出无法定位/规划的地点和线路状态；不得用直线替代真实道路路线。

## Decision

- 每日路线使用 Petal MapKit 路线规划服务返回的真实道路路线。服务无网络、认证/权限不可用、API 不支持或没有足够坐标时，不绘制示意直线来冒充规划结果；保留地图、地点顺序和明确的失败原因。

## Acceptance Criteria

- [x] 任一行程新建的住宿、景点或其他地点可在另一个行程引用，并在预览/路线/预约页读取同一地点；各天安排信息保持独立。
- [x] 旧 JSON、旧模板和旧分享包迁移后保留门票、坐标、图片路径和引用关系；冲突地点不覆盖，同名地点不合并；新备份全局目录可往返。
- [ ] All new map, routing, permission, unavailable, and error text uses the app's localization resources.

- [ ] 发现页可切换到地图浏览，Petal 搜索结果、地图标记和结果列表相互对应；原有目录、筛选与详情流程仍可用。
- [ ] 新增 POI 可以关联到行程地点，地点坐标序列化、导入导出并在多个日程引用中共享。
- [ ] 旧备份中无地点坐标时仍可加载；未定位条目显示补录入口，不出现猜测坐标。
- [ ] 点击任一行程日卡可查看该日已定位地点的完整顺序及 Petal 真实道路路线；缺坐标/网络/认证/API 能力错误有明确说明，不显示假路线。
- [ ] 预览不会修改活动顺序、日分配或地点身份；退出后原页面状态正常。
- [ ] `flutter analyze`、`flutter test --no-pub`、`git diff --check` 和 `flutter build hap --debug` 通过；HarmonyOS 运行时需验证地图手势、POI 搜索及服务不可用状态。

## Out of Scope

- 后台定位、持续轨迹记录、用户位置蓝点和导航播报。
- 高德 SDK 第二套适配，以及云端地图代理/账号服务。
- 在缺少 provider 坐标或路线结果时生成模拟点位或假路网。
