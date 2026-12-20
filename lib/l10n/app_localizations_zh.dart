// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get tripDetailTabAttractions => '景点';

  @override
  String get tripAttractionsEmptyTitle => '暂无景点';

  @override
  String get tripAttractionsEmptyMessage => '添加景点后，可在行程页选择日期安排。';

  @override
  String get tripAttractionsName => '景点名称';

  @override
  String get tripAttractionsNameRequired => '请输入景点名称';

  @override
  String get tripAttractionsUnscheduled => '待安排行程';

  @override
  String get tripAttractionsEdit => '编辑景点';

  @override
  String get tripAttractionsAddManually => '手动添加';

  @override
  String get tripAttractionsSchedule => '安排游览日期';

  @override
  String get tripAttractionsChooseDay => '选择游览日期';

  @override
  String get tripAttractionsReuseTitle => '共享景点';

  @override
  String tripAttractionsReuseMessage(Object name) {
    return '该地图地点已保存为“$name”。是否在此行程中复用？修改景点详情会同时影响两个行程。';
  }

  @override
  String get tripAttractionsRemove => '移出当前行程';

  @override
  String tripAttractionsRemoveConfirm(Object name) {
    return '将“$name”移出当前行程？已安排的日程不会受影响。';
  }

  @override
  String get routeDepartureDate => '出发日期';

  @override
  String get routeArrivalDate => '到达日期';

  @override
  String get routeTransportInProgress => '在途 · 00:00 - 24:00';

  @override
  String get routeChooseDate => '选择日期';

  @override
  String get routeInvalidTransportTime => '请输入有效时间，格式为 HH:mm';

  @override
  String get routeArrivalBeforeDeparture => '到达时间不能早于出发时间，请检查到达日期和时刻。';

  @override
  String get appTitle => '行程有谱';

  @override
  String get homeTab => '首页';

  @override
  String get tripsTab => '行程';

  @override
  String get discoverTab => '发现';

  @override
  String get profileTab => '我的';

  @override
  String get tripEditTitle => '编辑行程';

  @override
  String get tripCreateTitle => '新建行程';

  @override
  String get tripNameLabel => '行程名称';

  @override
  String get tripNameHint => '例如：大理环海慢游';

  @override
  String get destinationLabel => '目的地';

  @override
  String get destinationHint => '输入或从目的地库选择';

  @override
  String get departureDateLabel => '出发日期';

  @override
  String get returnDateLabel => '返回日期';

  @override
  String tripDuration(int days) {
    return '共 $days 天';
  }

  @override
  String get optionalNoteLabel => '备注（可选）';

  @override
  String get tripNoteHint => '预算、同行人、注意事项…';

  @override
  String get optionalBudgetLabel => '预算（可选）';

  @override
  String get tripBudgetHint => '用于在详情页对照花费';

  @override
  String get tripMembersLabel => '同行人（可选）';

  @override
  String get memberNameHint => '输入姓名后添加';

  @override
  String get addMemberTooltip => '添加同行人';

  @override
  String get saveChanges => '保存修改';

  @override
  String get createTrip => '创建行程';

  @override
  String get tripNameDestinationRequired => '请填写行程名称和目的地';

  @override
  String get returnDateBeforeDeparture => '返回日期不能早于出发日期';

  @override
  String get budgetMustBePositive => '预算需为大于 0 的数字';

  @override
  String get routeInvalidTicketPrice => '请填写有效的非负门票价格';

  @override
  String get routeChooseTripPlace => '选择共享地点';

  @override
  String get routeCouldNotAddPhoto => '无法添加照片';

  @override
  String routeTicketPhotosCount(int count, int max) {
    return '门票照片 $count/$max';
  }

  @override
  String get routeAddPhoto => '添加照片';

  @override
  String get routeNoPhotos => '尚未添加照片';

  @override
  String get routeRemovePhoto => '移除照片';

  @override
  String get routePointType => '路线点类型';

  @override
  String get routeTypeLocation => '地点';

  @override
  String get routeTypeSightseeing => '游览';

  @override
  String get routeTypeTransport => '交通方式';

  @override
  String get routeTypeTransportShort => '交通';

  @override
  String get routeTypeAccommodation => '住宿名称';

  @override
  String get routeTypeAccommodationShort => '住宿';

  @override
  String get routeTypeFood => '餐饮';

  @override
  String get routeTypeShopping => '购物';

  @override
  String get routeTypeFreeTime => '自由活动';

  @override
  String get routeTypeActivity => '景点 / 安排名称';

  @override
  String get routeTransportHint => '例如：高铁、机场大巴、地铁';

  @override
  String get routeAccommodationHint => '例如：酒店、民宿名称';

  @override
  String get routeLocationHint => '例如：学校、车站、集合点';

  @override
  String get routeActivityHint => '例如：学校、杭州东站、西湖';

  @override
  String get routeLocationTagLabel => '地点标签';

  @override
  String get routeLocationTagUnset => '未设置';

  @override
  String get locationTagHighSpeedRail => '高铁站';

  @override
  String get locationTagRailStation => '火车站';

  @override
  String get locationTagMetroStation => '地铁站';

  @override
  String get locationTagAirport => '机场';

  @override
  String get locationTagBusStop => '公交站';

  @override
  String get locationTagCoachStation => '客运站';

  @override
  String get locationTagFerryTerminal => '码头';

  @override
  String get locationTagOther => '其他';

  @override
  String get routeAddressOptional => '地址（可选）';

  @override
  String get routeLegSection => '行程区间';

  @override
  String get routeStartLabel => '起点';

  @override
  String get routeStartHint => '例如：学校';

  @override
  String get routeEndLabel => '终点';

  @override
  String get routeEndHint => '例如：高铁站';

  @override
  String get routeScheduleSection => '班次与时间';

  @override
  String get routeVehicleNumberOptional => '车次 / 线路 / 车牌（可选）';

  @override
  String get routeVehicleNumberHint => '例如：G103、地铁 2 号线';

  @override
  String get routeDepartureTime => '出发时间';

  @override
  String get routeArrivalTime => '到达时间';

  @override
  String get routeStaySection => '住宿信息';

  @override
  String get routeStayAddress => '住宿地址 / 区域';

  @override
  String get routeCheckInTime => '入住时间';

  @override
  String get routeCheckOutTime => '退房时间';

  @override
  String get routeTimeOptional => '时间（可选）';

  @override
  String get routeTicketInfoSection => '门票信息';

  @override
  String get routeTicketPriceOptional => '票价（可选）';

  @override
  String get routeTicketPriceInvalid => '请输入有效的非负价格';

  @override
  String get routeCurrencyLabel => '币种';

  @override
  String get routeTransitDescriptionOptional => '乘车说明（可选）';

  @override
  String get routeDescriptionOptional => '描述（可选）';

  @override
  String get routeTransitDescriptionHint => '例如：提前 20 分钟进站、在南广场集合';

  @override
  String get routeDescriptionHint => '游览重点、预约提示或住宿备注';

  @override
  String get routeOtherNoteOptional => '其他备注（可选）';

  @override
  String get routeLegacyTransitMode => '旧版接驳方式';

  @override
  String get routeLegacyTransitNote => '旧版接驳说明';

  @override
  String get routeSelectValidity => '选择有效期';

  @override
  String routeValidityFrom(Object date) {
    return '$date 起';
  }

  @override
  String routeValidityUntil(Object date) {
    return '截至 $date';
  }

  @override
  String get routeTicketValidityOptional => '门票有效期（可选）';

  @override
  String get routeClearValidity => '清除有效期';

  @override
  String get routeChooseTicketValidity => '选择门票有效期';

  @override
  String get commonConfirm => '确定';

  @override
  String get routeSelectSavedPlace => '选择已添加的地点';

  @override
  String get routeChooseTime => '选择时间';

  @override
  String routeCheckInSummary(Object time) {
    return '入住 $time';
  }

  @override
  String routeCheckOutSummary(Object time) {
    return '退房 $time';
  }

  @override
  String routeTicketPriceSummary(Object currency, Object price) {
    return '门票 $currency $price';
  }

  @override
  String routeValidityRangeSummary(Object start, Object end) {
    return '有效期 $start - $end';
  }

  @override
  String routeValidityFromSummary(Object date) {
    return '有效期自 $date 起';
  }

  @override
  String routeValidityUntilSummary(Object date) {
    return '有效期至 $date';
  }

  @override
  String routeTicketPhotoCount(int count) {
    return '$count 张门票照片';
  }

  @override
  String routeDayTitle(int day) {
    return '第 $day 天路线';
  }

  @override
  String get commonSave => '保存';

  @override
  String get routeEditorDescription => '添加景点、交通或住宿作为路线节点；拖动卡片调整先后顺序。';

  @override
  String get routeAddAttraction => '添加景点';

  @override
  String get routeAddLocation => '添加地点';

  @override
  String get routeReusePlace => '引用共享地点';

  @override
  String get routeAddTransport => '添加交通';

  @override
  String get routeAddAccommodation => '添加住宿';

  @override
  String get routeEmptyDay => '这一天还没有景点安排';

  @override
  String get commonUnnamed => '未命名';

  @override
  String get routeReferencedPlace => '引用共享地点';

  @override
  String get routeDeleteStop => '删除路线点';

  @override
  String get homeGreetingLate => '夜深了';

  @override
  String get homeGreetingMorning => '早上好';

  @override
  String get homeGreetingNoon => '中午好';

  @override
  String get homeGreetingAfternoon => '下午好';

  @override
  String get homeGreetingEvening => '晚上好';

  @override
  String get homeExplorePrompt => '准备好开启下一次探索了吗？';

  @override
  String homeDepartureCountdown(Object tripTitle, int days) {
    return '距离「$tripTitle」出发还有 $days 天';
  }

  @override
  String homeTripOngoing(Object tripTitle) {
    return '「$tripTitle」进行中';
  }

  @override
  String get homeCurrentTrip => '当前行程';

  @override
  String get homeSearchHint => '搜索目的地、景点或行程';

  @override
  String get homeUpcomingTrips => '即将出发';

  @override
  String get homeAllTrips => '全部行程';

  @override
  String get homeNoUpcomingTrip => '还没有即将出发的行程';

  @override
  String get homeCreateOrPlanSubtitle => '新建一个，或让智能体帮你规划';

  @override
  String get homeCreateTrip => '新建行程';

  @override
  String get homeTodayOverview => '今日概览';

  @override
  String get homeQuickActions => '快捷功能';

  @override
  String get homePackingNeedsTrip => '先创建一个行程，再来准备行李吧';

  @override
  String get homeTravelTips => '旅途小贴士';

  @override
  String get homeNextTip => '换一条';

  @override
  String get homeTravelAgent => '旅行智能体';

  @override
  String get homeAgentBannerMessage => '说出目的地，一键生成行程和行李清单';

  @override
  String homeTripDuration(Object destination, int days, int nights) {
    return '$destination · $days天$nights晚';
  }

  @override
  String homeTripChecklist(
    int doneActivities,
    int totalActivities,
    int pendingTodos,
    int packedItems,
    int totalPackingItems,
  ) {
    return '行程单 $doneActivities/$totalActivities · 待办 $pendingTodos 项 · 行李 $packedItems/$totalPackingItems';
  }

  @override
  String get homeOpenTrip => '打开';

  @override
  String get homeTodayAction => '今日行动';

  @override
  String get homeTodayActionSetupHint => '创建行程后，这里会汇总当天的活动和待办。';

  @override
  String homeActivityActionWithTime(Object time, Object title) {
    return '$time · $title';
  }

  @override
  String homeTodoAction(Object title) {
    return '待办 · $title';
  }

  @override
  String homePackingAction(Object name) {
    return '行李 · $name';
  }

  @override
  String homePreparationAction(Object title) {
    return '准备 · $title';
  }

  @override
  String homeTodayActionForTrip(Object tripTitle) {
    return '今日行动 · $tripTitle';
  }

  @override
  String homeNextActionForTrip(Object tripTitle) {
    return '下一次行动 · $tripTitle';
  }

  @override
  String get homeNoPendingToday => '今天没有未完成事项，享受旅程吧。';

  @override
  String get homeNextActionReady => '已准备好，打开行程继续完善计划。';

  @override
  String get homeNoTripValue => '—';

  @override
  String homeDaysUntilDeparture(int count) {
    return '$count天';
  }

  @override
  String get homeNoTripLabel => '暂无行程';

  @override
  String get homeUntilNextDeparture => '距下次出发';

  @override
  String homeTodoCount(int count) {
    return '$count项';
  }

  @override
  String get homeTodoItems => '待办事项';

  @override
  String get homePackingList => '行李清单';

  @override
  String homeSearchResults(Object query) {
    return '“$query”的搜索结果';
  }

  @override
  String homeSearchTripCount(int count) {
    return '行程（$count）';
  }

  @override
  String get homeSearchNoTrips => '没有匹配的行程';

  @override
  String homeSearchDestinationCount(int count) {
    return '目的地（$count）';
  }

  @override
  String get homeSearchNoDestinations => '没有匹配的目的地';

  @override
  String homeSearchDestinationSubtitle(Object region, int days) {
    return '$region · $days天参考行程';
  }

  @override
  String get homeTipOneTitle => '把每天的第一站留给附近的街区';

  @override
  String get homeTipOneMessage => '步行探索，常常比打卡更多惊喜。';

  @override
  String get homeTipTwoTitle => '行程留白，才装得下意外之喜';

  @override
  String get homeTipTwoMessage => '每天只安排 2–3 个重点，剩下的交给街头。';

  @override
  String get homeTipThreeTitle => '日出与日落各留一次给地标';

  @override
  String get homeTipThreeMessage => '光线最好，人也最少。';

  @override
  String get homeTipFourTitle => '行李按“三层法”收纳';

  @override
  String get homeTipFourMessage => '常用层、备用层、贵重物品贴身层，翻找次数减半。';

  @override
  String get homeTipFiveTitle => '在当地市场吃早餐';

  @override
  String get homeTipFiveMessage => '比景点餐厅更地道，也更便宜。';

  @override
  String get homeTipSixTitle => '把订票确认邮件统一存好';

  @override
  String get homeTipSixMessage => '行程有谱的预订页就是干这个的。';

  @override
  String get tripsTitle => '我的行程';

  @override
  String get tripsTemplates => '行程模板';

  @override
  String get tripsNoTemplates => '还没有模板，可在行程卡片菜单中保存。';

  @override
  String tripsTemplateSubtitle(Object destination, int days) {
    return '$destination · $days天';
  }

  @override
  String get tripsDeleteTemplate => '删除模板';

  @override
  String get tripsSaveAsTemplate => '保存为模板';

  @override
  String get tripsTemplateNameHint => '例如：周末城市漫游';

  @override
  String tripsTemplateSaved(Object name) {
    return '已保存模板「$name」';
  }

  @override
  String get tripsOpenCalendar => '切换到日历';

  @override
  String get tripsEmptyTitle => '还没有行程';

  @override
  String get tripsEmptyMessage => '从一次说走就走的规划开始，或让智能体帮你生成行程。';

  @override
  String get tripsNewTrip => '新建行程';

  @override
  String get tripsAiCreate => 'AI 生成行程';

  @override
  String get tripsManualCreate => '手动创建';

  @override
  String get tripsMovedToRecycleBin => '行程已移入回收站';

  @override
  String get tripsRecycleSaveFailed => '保存到回收站失败，行程未删除';

  @override
  String get tripsUpcoming => '即将出发';

  @override
  String get tripsHistory => '历史行程';

  @override
  String get tripsActions => '行程操作';

  @override
  String get tripsDuplicate => '复制为新行程';

  @override
  String tripsProgress(int done, int total) {
    return '行程单进度 $done/$total';
  }

  @override
  String get tripsBackToList => '返回列表';

  @override
  String get tripsCalendarTitle => '行程日历';

  @override
  String get tripsReturnToday => '返回今天';

  @override
  String get tripsCalendarEmptyTitle => '这天没有安排';

  @override
  String get tripsCalendarEmptyMessage => '选择其他日期，或从行程详情添加安排。';

  @override
  String get discoverTitle => '发现目的地';

  @override
  String get discoverSearchHint => '搜索目的地、地区或玩法';

  @override
  String get discoverNoMatchesTitle => '没有匹配的目的地';

  @override
  String get discoverNoMatchesMessage => '换个关键词或清空筛选试试。';

  @override
  String get discoverFavorite => '收藏';

  @override
  String get discoverUnfavorite => '取消收藏';

  @override
  String discoverSuggestedDays(int count) {
    return '$count天参考行程';
  }

  @override
  String get destinationMissingTitle => '目的地不存在';

  @override
  String get destinationMissingMessage => '内容可能已更新，返回发现页重新进入。';

  @override
  String get destinationFavorite => '收藏';

  @override
  String get destinationUnfavorite => '取消收藏';

  @override
  String get destinationBestSeason => '最佳季节';

  @override
  String get destinationSuggestedDuration => '建议天数';

  @override
  String destinationSuggestedDays(int count) {
    return '$count 天';
  }

  @override
  String get destinationHighlights => '必去亮点';

  @override
  String get destinationMustEat => '必吃美食';

  @override
  String get destinationPracticalTips => '实用贴士';

  @override
  String get destinationReferencePlan => '参考行程';

  @override
  String destinationDayNumber(int day) {
    return '$day';
  }

  @override
  String get destinationCreateFromPlan => '按参考行程生成我的行程';

  @override
  String get loginTagline => '登录后同步你的行程与收藏';

  @override
  String get loginHuaweiOneTap => '华为账号一键登录';

  @override
  String get loginOrRegularAccount => '或使用普通账号';

  @override
  String get loginAction => '登录';

  @override
  String get loginRegisterAction => '注册';

  @override
  String get loginAccountLabel => '账号';

  @override
  String get loginAccountHint => '手机号或邮箱';

  @override
  String get loginNicknameLabel => '昵称';

  @override
  String get loginNicknameHint => '在应用里展示的名字';

  @override
  String get loginPasswordLabel => '密码';

  @override
  String get loginShowPassword => '显示密码';

  @override
  String get loginHidePassword => '隐藏密码';

  @override
  String get loginConfirmPasswordLabel => '确认密码';

  @override
  String get loginPasswordMismatch => '两次输入的密码不一致';

  @override
  String get loginBackendOffline => '未检测到行程有谱云服务，账号仅保存在本机';

  @override
  String get loginBackendLocal => '已连接行程有谱云服务';

  @override
  String get loginBackendGateway => '已连接行程有谱云（联动 azurekiln-oauth2 网关）';

  @override
  String get loginBackendChecking => '正在检测云服务…';

  @override
  String get loginAccountRequired => '请输入账号';

  @override
  String get loginAccountInvalid => '请输入正确的手机号或邮箱';

  @override
  String get loginNicknameRequired => '请输入昵称';

  @override
  String get loginNicknameTooLong => '昵称不能超过 20 个字';

  @override
  String get loginPasswordTooShort => '密码至少 6 位';

  @override
  String get loginRegistrationFailed => '注册失败，请稍后重试';

  @override
  String get loginRegistrationSucceededAutoLoginFailed => '注册成功，但自动登录失败。请重新登录';

  @override
  String get loginAccountAlreadyRegistered => '该账号已注册，请直接登录';

  @override
  String get loginInvalidCredentials => '账号或密码错误';

  @override
  String get loginHuaweiAuthorizationIncomplete => '华为账号授权未完成';

  @override
  String get loginHuaweiHarmonyOnly => '华为账号登录仅支持 HarmonyOS 设备';

  @override
  String get loginCloudUnavailable => '云端服务暂不可用，请稍后重试';

  @override
  String get loginHuaweiLoginFailed => '华为账号登录失败';

  @override
  String get loginServiceResponseInvalid => '服务响应无效，请稍后重试';

  @override
  String get profileLoginManaged => '登录后管理你的旅程';

  @override
  String get profileLoginSubtitle => '优先使用华为账号一键登录';

  @override
  String get profileSettingsSubtitle => '关于、反馈、数据导入导出';

  @override
  String get profileClearDataTitle => '清空数据';

  @override
  String get profileClearDataContent =>
      '这会永久删除所有行程、共享地点、行程模板、收藏和它们的本地图片。旅行护照、已有经验、印章、个人锦囊、账号和回收站会保留。继续吗？';

  @override
  String get profileClearDataAction => '清空';

  @override
  String get profileDataCleared => '已清空本机旅程数据';

  @override
  String get profileStatVisitedDestinations => '去过的目的地';

  @override
  String get profileStatOpenTodos => '待办事项';

  @override
  String get profileStatFavoriteDestinations => '收藏目的地';

  @override
  String get profileFootprints => '足迹与回顾';

  @override
  String profileDaysVisited(int days) {
    return '已走过 $days 天旅程';
  }

  @override
  String get profileDaysFromCompletedTrips => '完成的行程会记入旅程天数';

  @override
  String profileTripsThisYear(int count) {
    return '今年完成 $count 段旅程';
  }

  @override
  String profileFavoriteDestination(Object name) {
    return '最爱目的地：$name';
  }

  @override
  String profileTotalSpent(Object amount) {
    return '累计花费：$amount';
  }

  @override
  String get profileFavorites => '我的收藏';

  @override
  String get profileSettingsAndData => '设置与数据管理';

  @override
  String get profileAccountChannel => '账号通道';

  @override
  String get profileAccountCloud => '行程有谱云（联动 azurekiln-oauth2 网关）';

  @override
  String get profileAccountLocal => '本机账号（未连接云端）';

  @override
  String get profileAccountAuto => '登录时自动选择云端或本机';

  @override
  String get profileXiaoyiIntegration => '小艺智能体接入';

  @override
  String get profileChecking => '检测中…';

  @override
  String get profileAgentAvailable => '可用，可在智能体页一键拉起';

  @override
  String get profileAgentUnsupported => '未配置 agentId 或设备不支持';

  @override
  String get profileRecheck => '重新检测';

  @override
  String get profileDataStorage => '数据存储';

  @override
  String get profileStoragePersisted => '本地沙箱文件，跨启动保留';

  @override
  String get profileStorageMemory => '内存模式（HarmonyOS 真机自动持久化）';

  @override
  String get profileClearTripsAndFavorites => '清空本机旅程数据';

  @override
  String get profileLogoutConfirmTitle => '退出登录';

  @override
  String get profileLogoutConfirmContent => '退出后需要重新登录才能查看个人页，行程数据仍保留在本机。';

  @override
  String get profileLogoutAction => '退出登录';

  @override
  String get settingsPageTitle => '设置';

  @override
  String get settingsExportSensitiveTitle => '导出敏感资料';

  @override
  String settingsSensitiveBackupWarning(int count) {
    return '备份中包含 $count 条证件或紧急联系人信息，请妥善保管。仍要继续吗？';
  }

  @override
  String get settingsContinueExport => '继续导出';

  @override
  String get settingsExportDataTitle => '导出数据';

  @override
  String get settingsCopiedJsonBackup => '数据已复制，可粘贴保存为备份文件';

  @override
  String get settingsCopyJson => '复制 JSON';

  @override
  String get commonDone => '完成';

  @override
  String get settingsArchiveExported => '完整 ZIP 备份已导出';

  @override
  String get settingsImportArchiveTitle => '导入完整备份';

  @override
  String get settingsImportArchiveWarning => '导入会替换当前所有行程、模板和收藏，并恢复备份中的照片。';

  @override
  String get settingsConfirmImport => '确认导入';

  @override
  String get settingsArchiveImported => '完整备份已导入';

  @override
  String get settingsImportDataTitle => '导入数据';

  @override
  String get settingsPasteJsonBackup => '粘贴此前导出的 JSON';

  @override
  String get commonCancel => '取消';

  @override
  String get settingsValidateAndImport => '校验并导入';

  @override
  String get settingsImportSucceeded => '数据导入成功';

  @override
  String get settingsImportShareBundleTitle => '导入分享包';

  @override
  String get settingsPasteTripShareBundle => '粘贴行程分享包 JSON';

  @override
  String get commonValidate => '校验';

  @override
  String get settingsInvalidShareBundle => '分享包格式无效或已损坏';

  @override
  String get settingsConfirmImportTrip => '确认导入行程';

  @override
  String settingsImportBundleConfirmation(Object title, Object destination) {
    return '将新增「$title」· $destination，不会覆盖已有行程。';
  }

  @override
  String get settingsImportBundleSensitiveWarning =>
      '该分享包还包含证件或紧急联系人，请先确认来源可信。';

  @override
  String get settingsShareBundleImported => '分享包导入成功';

  @override
  String get settingsFeedbackTitle => '意见反馈';

  @override
  String get settingsFeedbackHint => '告诉我们遇到的问题或想要的功能';

  @override
  String get settingsCopyFeedback => '复制反馈';

  @override
  String get settingsFeedbackCopied => '反馈内容已复制，请粘贴到反馈渠道发送';

  @override
  String get settingsAboutDescription => '轻松规划、记录和分享每一段旅程。';

  @override
  String get settingsAboutDataDescription => '数据默认保存在设备本地，你可以在设置中备份或恢复。';

  @override
  String get settingsSectionApp => '应用';

  @override
  String get settingsAboutApp => '关于行程有谱';

  @override
  String get settingsLocalReminderTitle => '本地提醒状态';

  @override
  String get settingsRemindersEnabled => '应用内显示截止日期和逾期提醒';

  @override
  String get settingsRemindersDisabled => '已关闭应用内提醒提示';

  @override
  String get settingsSectionDataManagement => '数据管理';

  @override
  String get settingsExportJsonTitle => '导出数据';

  @override
  String settingsExportJsonSubtitle(int count) {
    return '$count 个行程 · JSON 备份';
  }

  @override
  String get settingsExportZipTitle => '导出 ZIP 备份';

  @override
  String get settingsExportZipSubtitle => '包含行程数据和已添加的图片';

  @override
  String get settingsImportJsonTitle => '导入数据';

  @override
  String get settingsImportJsonSubtitle => '粘贴 JSON 备份并恢复行程与收藏';

  @override
  String get settingsImportZipTitle => '导入 ZIP 备份';

  @override
  String get settingsImportZipSubtitle => '恢复完整行程数据和图片';

  @override
  String get settingsImportShareTitle => '导入行程分享包';

  @override
  String get settingsImportShareSubtitle => '校验后新增单个行程，不覆盖已有数据';

  @override
  String get settingsLocalStorageTitle => '本地存储';

  @override
  String get settingsStorageSaved => '已保存到设备沙箱';

  @override
  String get settingsStorageMemory => '当前为内存模式';

  @override
  String get agentWelcome => '告诉我目的地、天数或偏好，我来帮你规划行程；生成后可一键保存到“我的行程”。';

  @override
  String get agentDefaultPrompt => '请帮我规划一次旅行';

  @override
  String get agentNativeUnavailable => '当前设备未配置小艺原生 Agent';

  @override
  String agentPackingGenerated(Object template) {
    return '已按“$template”生成行李清单，可在行程详情中查看';
  }

  @override
  String get agentGenericTemplate => '通用';

  @override
  String get agentPreparationGenerated => '已生成出发准备清单，可在行程详情的准备页签查看';

  @override
  String get agentPaceComfortable => '已调整为舒适节奏';

  @override
  String get agentPaceCompact => '已调整为紧凑节奏';

  @override
  String get agentPageTitle => '智能生成行程';

  @override
  String get agentLaunchXiaoyiTooltip => '拉起小艺';

  @override
  String get agentClearConversationTooltip => '清空对话';

  @override
  String get agentNativeConnected => '已连接小艺原生智能体能力';

  @override
  String get agentLocalMode => '本地知识库模式';

  @override
  String get agentAiChecking => '正在检查模型服务';

  @override
  String agentAiConnected(Object model) {
    return '大模型服务：$model';
  }

  @override
  String get agentAiRequestFailed => '模型请求失败，请检查服务后重试。';

  @override
  String agentAiItineraryIntro(Object destination, Object title) {
    return '大模型生成的$destination行程：$title';
  }

  @override
  String get agentAiItineraryDisclaimer => '建议路线，请出行前核实地点和开放信息。';

  @override
  String get agentInputHint => '说说你的旅行想法';

  @override
  String get agentSendMessage => '发送消息';

  @override
  String get agentPromptKyoto => '规划京都4天';

  @override
  String get agentPromptDaliPacking => '大理5天要带什么';

  @override
  String get agentPromptIcelandSeason => '几月去冰岛好';

  @override
  String get agentPromptAutumnDestinations => '推荐适合秋天的地方';

  @override
  String get agentActionCreateTrip => '生成行程';

  @override
  String agentActionSaveGeneratedTrip(Object destination) {
    return '创建$destination行程';
  }

  @override
  String agentActionCreateTripForDays(
    Object destination,
    int days,
    Object pace,
  ) {
    return '生成$destination$days日行程（$pace）';
  }

  @override
  String agentActionCreateTripForSeason(Object destination) {
    return '按$destination最佳季节生成行程';
  }

  @override
  String agentActionFillPacking(Object template, Object trip) {
    return '将“$template”行李清单填入“$trip”';
  }

  @override
  String get agentActionGeneratePreparation => '生成出发准备清单';

  @override
  String get agentActionOpenTrip => '打开行程详情';

  @override
  String get agentActionApplyComfortablePace => '按舒适节奏重新分配活动';

  @override
  String get agentActionApplyCompactPace => '按紧凑节奏重新分配活动';

  @override
  String get agentActionComfortablePace => '舒适慢逛';

  @override
  String get agentActionCompactPace => '紧凑打卡';

  @override
  String get agentSourceLocal => '本地智能体';

  @override
  String agentSourceRemoteModel(Object model) {
    return '大模型：$model';
  }

  @override
  String get agentSourceRequestError => '模型请求错误';

  @override
  String get agentSourceItineraryEngine => '本地行程引擎';

  @override
  String get agentSourcePackingEngine => '本地清单引擎';

  @override
  String get agentSourceDestinationCatalog => '目的地库';

  @override
  String get agentSourceItineraryAnalysis => '本地行程分析';

  @override
  String get agentEmptyPromptReply => '告诉我目的地或天数，我来帮你安排。';

  @override
  String agentPlanIntro(Object destination, int days, Object pace) {
    return '给你排一版$destination$days日行程（$pace）：';
  }

  @override
  String agentPlanDay(int day, Object activities) {
    return '第$day天：$activities';
  }

  @override
  String get agentPlanFreeActivity => '自由活动';

  @override
  String get agentPlanNearbyExplore => '周边探索';

  @override
  String get agentPlanRelaxedWalk => '自由活动 · 随心逛';

  @override
  String agentPlanFooter(Object destination, Object season) {
    return '$destination适合$season出行，可用下方按钮将行程保存到“我的行程”。';
  }

  @override
  String agentPackingIntro(Object template, Object target) {
    return '给你一份“$template”行李清单（按$target准备）：';
  }

  @override
  String get agentUpcomingTripTarget => '下一次旅行';

  @override
  String get agentPackingAlternatives => '还可以试试“海岛清单”“徒步清单”或“冬季清单”。';

  @override
  String get agentAskDestination => '想查哪个目的地？目前有：';

  @override
  String agentDestinationSeasonItem(Object destination, Object season) {
    return '$destination（$season）';
  }

  @override
  String agentDestinationTagItem(Object destination, Object tags) {
    return '$destination — $tags';
  }

  @override
  String agentSeasonReply(Object destination, Object season) {
    return '$destination的最佳出行时间是$season。';
  }

  @override
  String get agentSeasonBookingTip => '旺季住宿建议提前 1–2 个月预订。';

  @override
  String get agentSeasonSpring => '春季';

  @override
  String get agentSeasonSummer => '夏季';

  @override
  String get agentSeasonAutumn => '秋季';

  @override
  String get agentSeasonWinter => '冬季';

  @override
  String get agentRecommendationsRecent => '这三个方向最近很合适：';

  @override
  String agentRecommendationsSeason(Object season) {
    return '适合$season出行的目的地：';
  }

  @override
  String get agentRecommendationsFooter => '想细看哪个目的地，告诉我名字就行。';

  @override
  String get agentHelpTitle => '我可以帮你：';

  @override
  String agentHelpPlan(Object example) {
    return '· 规划行程，例如“$example”';
  }

  @override
  String agentHelpPacking(Object example) {
    return '· 准备行李，例如“$example”';
  }

  @override
  String agentHelpSeason(Object example) {
    return '· 查询出行季节，例如“$example”';
  }

  @override
  String agentHelpDestinations(Object example) {
    return '· 推荐目的地，例如“$example”';
  }

  @override
  String get agentHelpTripReview => '· 检查行程冲突或调整节奏';

  @override
  String agentHelpDestinationList(Object destinations) {
    return '当前目的地库：$destinations。';
  }

  @override
  String agentTripInsightIntro(Object trip) {
    return '我检查了“$trip”的本地数据：';
  }

  @override
  String get agentPackingTemplateGeneral => '通用';

  @override
  String get agentPackingTemplateIsland => '海岛';

  @override
  String get agentPackingTemplateCityWalk => '城市漫步';

  @override
  String get agentPackingTemplateHiking => '徒步';

  @override
  String get agentPackingTemplateWinter => '冬季';

  @override
  String get memoriesTitle => '旅程回顾';

  @override
  String get memoriesAddMediaTooltip => '添加媒体引用';

  @override
  String get memoriesLocalStatsDescription => '统计来自当前行程本地数据，媒体仅保存 URI 或平台标识。';

  @override
  String get memoriesMediaReferences => '媒体引用';

  @override
  String memoriesMediaCount(int count) {
    return '$count 条';
  }

  @override
  String get memoriesEmptyTitle => '还没有回忆媒体';

  @override
  String get memoriesEmptyDescription => '可以粘贴本地图片路径或系统媒体标识，备份不会复制图片文件。';

  @override
  String memoriesDayMedia(int day) {
    return '第$day天媒体';
  }

  @override
  String memoriesMediaLocation(int day, Object uri) {
    return '第$day天 · $uri';
  }

  @override
  String get memoriesStatTrip => '旅程';

  @override
  String get memoriesStatActivities => '活动';

  @override
  String get memoriesStatTodos => '待办';

  @override
  String get memoriesStatPacking => '行李';

  @override
  String get memoriesStatBookings => '预订';

  @override
  String get memoriesStatMemories => '回忆';

  @override
  String memoriesDayCount(int count) {
    return '$count 天';
  }

  @override
  String memoriesCompletedOfTotal(Object completed, Object total) {
    return '$completed/$total';
  }

  @override
  String get memoriesAddMediaTitle => '添加媒体引用';

  @override
  String get memoriesDayLabel => '归属天数';

  @override
  String memoriesDayOption(int day) {
    return '第$day天';
  }

  @override
  String get memoriesMediaUriLabel => '本地 URI 或媒体标识';

  @override
  String get memoriesMediaUriHint => '例如 content://media/... 或 /storage/...';

  @override
  String get memoriesCaptionOptional => '说明（可选）';

  @override
  String get memoriesMediaUriRequired => '请填写媒体 URI 或标识';

  @override
  String get commonDelete => '删除';

  @override
  String get commonNoActivities => '暂无安排';

  @override
  String get commonTripEnded => '已结束';

  @override
  String get commonTripOngoing => '进行中';

  @override
  String get commonTripLeavesToday => '今天出发';

  @override
  String get commonTripLeavesTomorrow => '明天出发';

  @override
  String commonTripLeavesInDays(int days) {
    return '还有 $days 天';
  }

  @override
  String commonShareTripTitle(Object title) {
    return '【$title】';
  }

  @override
  String commonShareDestination(Object destination) {
    return '目的地：$destination';
  }

  @override
  String commonShareDates(Object dates) {
    return '日期：$dates';
  }

  @override
  String commonShareMembers(Object members) {
    return '同行人：$members';
  }

  @override
  String commonShareNote(Object note) {
    return '备注：$note';
  }

  @override
  String get commonShareItinerary => '行程安排：';

  @override
  String tripShareShortSummary(
    Object title,
    Object destination,
    int days,
    Object dates,
    int activities,
    int journals,
    Object spent,
  ) {
    return '【$title】$destination · $days天\n$dates · $activities项安排 · 日记$journals篇$spent';
  }

  @override
  String tripShareSpent(Object amount) {
    return ' · 花费$amount';
  }

  @override
  String get tripShareStatisticsHeading => '旅程统计：';

  @override
  String tripShareActivityProgress(int done, int total) {
    return '活动 $done/$total 完成';
  }

  @override
  String tripShareTodoProgress(int done, int total) {
    return '待办 $done/$total 完成';
  }

  @override
  String tripSharePackingProgress(int done, int total) {
    return '行李 $done/$total 已准备';
  }

  @override
  String tripShareBookingJournalMedia(int bookings, int journals, int media) {
    return '预订 $bookings 项 · 日记 $journals 篇 · 回忆 $media 条';
  }

  @override
  String tripShareExpense(Object amount) {
    return '花费：$amount';
  }

  @override
  String get tripShareNoActivities => '暂无安排';

  @override
  String tripShareJournalEntry(Object title, Object text) {
    return '记忆 · $title：$text';
  }

  @override
  String tripShareMediaEntry(Object caption) {
    return '媒体 · $caption';
  }

  @override
  String get tripShareQuickNote => '随手记';

  @override
  String commonShareDay(int day, Object date) {
    return '第$day天 $date';
  }

  @override
  String get expenseNoRecords => '暂无记录';

  @override
  String get expenseCategoryTransport => '交通';

  @override
  String get expenseCategoryAccommodation => '住宿';

  @override
  String get expenseCategoryFood => '餐饮';

  @override
  String get expenseCategoryTicket => '门票';

  @override
  String get expenseCategoryShopping => '购物';

  @override
  String get expenseCategoryOther => '其他';

  @override
  String get expenseSelfMember => '我';

  @override
  String expenseBudgetSpent(Object amount) {
    return '计入预算 $amount';
  }

  @override
  String get expenseEditBudget => '修改预算';

  @override
  String get expenseBudgetUnset => 'CNY · 未设预算';

  @override
  String expenseBudgetAmount(Object amount) {
    return 'CNY 预算 $amount';
  }

  @override
  String expenseBudgetRemaining(Object amount) {
    return '剩余 $amount';
  }

  @override
  String expenseBudgetOverrun(Object amount) {
    return '超支 $amount';
  }

  @override
  String get expenseSelfPaid => '我付款';

  @override
  String get expenseOthersPaid => '其他人付款';

  @override
  String get expensePersonalShare => '我消费份额';

  @override
  String expensePersonalShareAmount(Object currency, Object amount) {
    return '我消费份额 $currency $amount';
  }

  @override
  String get expenseNotInPersonalShare => '未计入我的消费份额';

  @override
  String get expenseAddEntry => '记一笔';

  @override
  String get expenseAddManualRate => '添加手动汇率';

  @override
  String get expenseEmptyBudgetAndExpenses => '预算尚未设置，也没有花费记录。';

  @override
  String get expenseEmptyExpenses => '还没有花费记录。';

  @override
  String expensePaymentContributors(Object summary) {
    return '付款明细：$summary';
  }

  @override
  String get expenseEditDetails => '编辑费用';

  @override
  String get expenseOutstandingTitle => '待结清 AA 分摊';

  @override
  String get expenseOutstandingEmpty => '暂无待结清分摊';

  @override
  String get expenseSettlementSuggestionsTitle => 'AA 分账建议（仅 CNY）';

  @override
  String get expenseManualRatesTitle => '手动汇率';

  @override
  String get expenseManualRateDisclaimer => '仅作为你的记录，不代表实时汇率。';

  @override
  String expenseRateUpdated(Object date) {
    return '更新于 $date';
  }

  @override
  String get expenseDeleteRate => '删除汇率';

  @override
  String get expenseMyCategoryTitle => '我的消费分类';

  @override
  String get expenseMyCategoryEmpty => '暂无我的消费';

  @override
  String get expenseAllCategoryTitle => '全部费用分类';

  @override
  String get expenseFormInvalid => '请填写项目名称和大于 0 的金额';

  @override
  String get expenseTitleLabel => '项目';

  @override
  String get expenseTitleExample => '例如：晚餐';

  @override
  String get expenseAmountYuanLabel => '金额（元）';

  @override
  String get expensePayerLabel => '付款人';

  @override
  String get expenseParticipantsLabel => '参与分摊的人';

  @override
  String get expenseUnallocatedPayerHint => '未配置参与人时，这笔费用只记在付款人名下。';

  @override
  String get expenseBudgetInvalid => '请输入大于 0 的预算金额';

  @override
  String get expenseBudgetAmountCnyLabel => '预算金额（CNY）';

  @override
  String get expenseClearBudget => '清除预算';

  @override
  String get expenseBaseCurrency => '基准币种';

  @override
  String get expenseQuoteCurrency => '目标币种';

  @override
  String get expenseRateLabel => '汇率';

  @override
  String get expenseRateInvalid => '请填写不同币种和大于 0 的汇率';

  @override
  String get expenseCancel => '取消';

  @override
  String get expenseSave => '保存';

  @override
  String get expenseDetailTitle => '费用详情';

  @override
  String get expenseUnavailable => '找不到这笔费用';

  @override
  String get expenseAmountLabel => '金额';

  @override
  String get expenseCategoryLabel => '类别';

  @override
  String get expensePaymentDetailsTitle => '付款明细';

  @override
  String expensePaymentFullAmount(Object amount) {
    return '全额 $amount';
  }

  @override
  String expensePaymentTotalProgress(Object paid, Object total) {
    return '已付 $paid / 总额 $total';
  }

  @override
  String get expenseAddPayer => '添加付款人';

  @override
  String get expenseRemovePayer => '移除付款人';

  @override
  String get expensePaymentMemberLabel => '付款人';

  @override
  String get expensePaymentAmountLabel => '金额';

  @override
  String get expensePaymentTotalMismatch => '付款金额合计必须与费用总额一致';

  @override
  String get expensePaymentInvalid => '请输入大于 0 的有效付款金额';

  @override
  String get expensePaymentDuplicateMember => '付款人不能重复';

  @override
  String get expenseMultiPayerRequiresAllocation => '多人付款时，请至少选择一位分摊参与人';

  @override
  String get expenseAllocationsTitle => '参与分摊的人';

  @override
  String get expenseSettlementTitle => '分摊与结清';

  @override
  String get expenseAllocationChangedHint => '保存金额或分摊成员后，结清状态会按新份额重新计算。';

  @override
  String get expenseUnallocated => '未设置分摊';

  @override
  String get expenseAllocationPreviewHint => '填写有效金额后可预览分摊';

  @override
  String get expenseTransactionDetailsTitle => '交易资料';

  @override
  String get expenseTransactionTimeLabel => '交易时间';

  @override
  String get expenseTransactionTimeUnset => '未填写';

  @override
  String get expenseClearTransactionTime => '清除交易时间';

  @override
  String get expenseChooseTransactionTime => '选择交易时间';

  @override
  String get expenseTransactionNumberLabel => '交易单号';

  @override
  String get expenseMerchantOrderNumberLabel => '商户单号';

  @override
  String get expenseReceiptPhotoLabel => '凭证照片';

  @override
  String get expenseAddReceiptPhoto => '添加照片';

  @override
  String get expenseReplaceReceiptPhoto => '替换凭证照片';

  @override
  String get expenseRemoveReceiptPhoto => '移除凭证照片';

  @override
  String get expenseSaveBeforeSettle => '保存金额或分摊成员后，再更新结清状态';

  @override
  String get expenseSaveReceiptFirst => '请先保存凭证图片，再更新结清状态';

  @override
  String get expenseSaveValidation => '请填写有效项目、金额和付款人';

  @override
  String get tripDetailMissingTitle => '行程不存在';

  @override
  String get tripDetailMissingMessage => '这条行程可能已被删除。';

  @override
  String get tripDetailShareTrip => '分享行程';

  @override
  String get tripDetailEditTrip => '编辑行程';

  @override
  String get tripDetailDeleteTrip => '删除行程';

  @override
  String tripDetailDeleteConfirm(Object title) {
    return '将「$title」移入回收站？之后可在我的页面恢复。';
  }

  @override
  String get tripDetailTabItinerary => '行程单';

  @override
  String get tripDetailTabBookings => '预订';

  @override
  String get tripDetailTabTodos => '待办';

  @override
  String get tripDetailTabPacking => '行李';

  @override
  String get tripDetailTabBudget => '预算';

  @override
  String get tripDetailTabJournal => '日记';

  @override
  String get tripDetailTabPreparation => '准备';

  @override
  String get tripDetailTabDocuments => '资料';

  @override
  String get tripDetailTabMemories => '回忆';

  @override
  String get tripDetailShareShortTitle => '短摘要';

  @override
  String get tripDetailShareShortSubtitle => '适合聊天窗口快速分享';

  @override
  String get tripDetailShareFullTitle => '完整文本';

  @override
  String get tripDetailShareFullSubtitle => '包含每日安排、统计和回忆文字';

  @override
  String get tripDetailShareBundleTitle => '安全分享包';

  @override
  String get tripDetailShareBundleSubtitle => 'JSON 格式，默认不包含证件和紧急联系人';

  @override
  String get tripDetailShareOpened => '已打开系统分享面板';

  @override
  String get tripDetailContentCopied => '内容已复制';

  @override
  String get tripDetailNoTimeConflicts => '时间安排没有发现重叠';

  @override
  String get tripDetailNoTimeConflictsDetail => '已按同一天内的 HH:mm 时间检查相邻活动。';

  @override
  String tripDetailTimeConflictCount(int count) {
    return '$count 处时间冲突';
  }

  @override
  String tripDetailTimeOverlap(Object first, Object second) {
    return '「$first」与「$second」时间重叠';
  }

  @override
  String get tripDetailBudgetExceeded => '预算已超出';

  @override
  String tripDetailBudgetExceededDetail(Object spent, Object budget) {
    return 'CNY 已记录 $spent，预算为 $budget。其他币种未换算。';
  }

  @override
  String get tripDetailBudgetNearLimit => '预算接近上限';

  @override
  String tripDetailBudgetNearLimitDetail(int percent) {
    return 'CNY 已使用 $percent%，建议为交通和返程保留余量。';
  }

  @override
  String tripDetailUnpackedItems(int count) {
    return '还有 $count 件行李未确认';
  }

  @override
  String get tripDetailUnpackedItemsDetail => '出发前逐项勾选，能减少遗漏证件和常用物品的风险。';

  @override
  String tripDetailUnfinishedPreparation(int count) {
    return '有 $count 项出发准备未完成';
  }

  @override
  String get tripDetailUnfinishedPreparationDetail =>
      '优先处理截止日期更近的证件、签证、保险和支付事项。';

  @override
  String tripDetailBusyDay(int day) {
    return '第 $day 天安排较满';
  }

  @override
  String tripDetailBusyDayDetail(int count) {
    return '当天有 $count 项活动，可考虑舒适节奏，把部分活动分散到有空档的日期。';
  }

  @override
  String get tripDetailFlexibleItinerary => '行程留有弹性';

  @override
  String get tripDetailFlexibleItineraryDetail => '每天安排不超过 2 项，可以保留临时探索和休息时间。';

  @override
  String get tripDetailInsightUnavailable => '提示暂不可用';

  @override
  String get tripDetailInsightUnavailableDetail => '当前无法生成这条行程提示。';

  @override
  String get tripDetailAddPreparation => '添加准备事项';

  @override
  String get tripDetailPreparationChecklist => '出发准备清单';

  @override
  String tripDetailPreparationProgress(int done, int total) {
    return '已完成 $done / $total 项';
  }

  @override
  String get tripDetailPreparationIntro => '把证件、签证、保险和出发检查集中在这里。';

  @override
  String get tripDetailGenerateDefaultChecklist => '生成基础清单';

  @override
  String get tripDetailTaskName => '事项名称';

  @override
  String get tripDetailTaskNameHint => '例如：确认护照有效期';

  @override
  String get tripDetailTaskType => '事项类型';

  @override
  String get tripDetailDueDate => '截止日期';

  @override
  String get tripDetailOptionalNote => '备注（可选）';

  @override
  String get tripDetailTaskNameRequired => '请填写事项名称';

  @override
  String tripDetailMilestoneDue(Object kind, Object date) {
    return '$kind · 截止 $date';
  }

  @override
  String get tripDetailMilestoneDocument => '证件';

  @override
  String get tripDetailMilestoneVisa => '签证';

  @override
  String get tripDetailMilestoneInsurance => '保险';

  @override
  String get tripDetailMilestonePayment => '支付';

  @override
  String get tripDetailMilestoneDeparture => '出发';

  @override
  String get tripDetailMilestoneCustom => '自定义';

  @override
  String get tripDetailOverdue => '已逾期';

  @override
  String get tripDetailDocumentsAndInsurance => '证件与保险';

  @override
  String get tripDetailAddDocument => '添加资料';

  @override
  String get tripDetailSensitiveInfoPrivacy => '资料只保存在本地，分享短文本不会包含这些内容。';

  @override
  String get tripDetailNoSensitiveInfo => '还没有敏感资料';

  @override
  String get tripDetailSensitiveInfoHint => '可记录护照、签证、保险单号和有效期。';

  @override
  String tripDetailDocumentExpires(Object date) {
    return '有效期 $date';
  }

  @override
  String get tripDetailHideSensitiveInfo => '隐藏内容';

  @override
  String get tripDetailShowSensitiveInfo => '显示内容';

  @override
  String get tripDetailEmergencyContacts => '紧急联系人';

  @override
  String get tripDetailAddContact => '添加联系人';

  @override
  String get tripDetailNoEmergencyContacts => '还没有紧急联系人';

  @override
  String get tripDetailEmergencyContactsHint => '建议添加家人、领队或保险救援电话。';

  @override
  String get tripDetailAddSensitiveInfo => '添加敏感资料';

  @override
  String get tripDetailDocumentType => '类型';

  @override
  String get tripDetailPassport => '护照';

  @override
  String get tripDetailDocumentName => '名称';

  @override
  String get tripDetailDocumentNameHint => '例如：我的护照';

  @override
  String get tripDetailDocumentNumber => '号码/保单号';

  @override
  String get tripDetailOptionalExpiry => '有效期（可选）';

  @override
  String get tripDetailNotSet => '未设置';

  @override
  String get tripDetailDocumentRequired => '请填写名称和号码';

  @override
  String get tripDetailAddEmergencyContact => '添加紧急联系人';

  @override
  String get tripDetailContactName => '姓名';

  @override
  String get tripDetailContactRelationship => '关系';

  @override
  String get tripDetailContactRelationshipHint => '例如：家人/领队';

  @override
  String get tripDetailContactPhone => '电话';

  @override
  String get tripDetailContactRequired => '请填写姓名和电话';

  @override
  String get tripDetailContactDefault => '联系人';

  @override
  String get tripDetailPreview => '预览';

  @override
  String get tripDetailEdit => '编辑';

  @override
  String get tripDetailEmptyItinerary => '还没有安排，点每天的“添加”开始规划吧。';

  @override
  String get tripDetailSmartChecks => '智能检查';

  @override
  String get tripDetailLocalDataOnly => '仅基于本地数据';

  @override
  String get tripDetailGeneratePreparationList => '生成准备清单';

  @override
  String get tripDetailAdjustPace => '调整为舒适节奏';

  @override
  String tripDetailDayHeader(int day, Object date) {
    return '第 $day 天 · $date';
  }

  @override
  String get tripDetailEditDayRoute => '编辑当天路线';

  @override
  String get tripDetailSwapDayRoute => '对调当天路线';

  @override
  String tripDetailSwapRouteWithDay(int day) {
    return '与第 $day 天对调路线';
  }

  @override
  String tripDetailDepartureTime(Object time) {
    return '$time 出发';
  }

  @override
  String tripDetailArrivalTime(Object time) {
    return '$time 到达';
  }

  @override
  String get tripDetailMoveToAnotherDay => '移动到其他天';

  @override
  String tripDetailMoveActivityToDay(int day) {
    return '移动到第 $day 天';
  }

  @override
  String tripDetailTicketPrice(Object price) {
    return '票价 $price';
  }

  @override
  String tripDetailTicketValidity(Object start, Object end) {
    return '有效期 $start 至 $end';
  }

  @override
  String get tripDetailUnlimited => '不限';

  @override
  String tripDetailAddActivityTitle(int day) {
    return '第 $day 天 · 新增安排';
  }

  @override
  String get tripDetailActivityContent => '内容';

  @override
  String get tripDetailActivityContentHint => '例如：清水寺 / 午餐 / 机场大巴';

  @override
  String get tripDetailActivityTimeHint => '上午 / 14:00';

  @override
  String get tripDetailActivityNoteHint => '预约号 / 开门时间 / 想吃的东西';

  @override
  String get tripDetailActivityRequired => '请填写安排内容';

  @override
  String get tripDetailBookingFlight => '机票';

  @override
  String get tripDetailBookingHotel => '酒店';

  @override
  String get tripDetailBookingTrain => '车票';

  @override
  String get tripDetailBookingOther => '其他';

  @override
  String get tripDetailAddBooking => '添加预订';

  @override
  String get tripDetailBookingEmpty => '把机票、酒店、车票的确认号记在这里，出发前一目了然。';

  @override
  String tripDetailBookingConfirmationNo(Object confirmationNo) {
    return '确认号 $confirmationNo';
  }

  @override
  String tripDetailBookingDateRange(Object start, Object end) {
    return '$start 至 $end';
  }

  @override
  String tripDetailBookingStartDate(Object date) {
    return '日期 $date';
  }

  @override
  String get tripDetailBookingTitle => '标题';

  @override
  String get tripDetailBookingTitleHint => '例如：MU5137 浦东-大阪';

  @override
  String get tripDetailBookingProviderOptional => '航司/平台（可选）';

  @override
  String get tripDetailBookingProviderHint => '例如：东航 / 携程';

  @override
  String get tripDetailBookingConfirmationOptional => '确认号（可选）';

  @override
  String get tripDetailBookingConfirmationHint => 'PNR / 订单号';

  @override
  String get tripDetailSelectDate => '选择日期';

  @override
  String get tripDetailEndDateOptional => '结束日期（可选）';

  @override
  String get tripDetailNoteOptional => '备注（可选）';

  @override
  String get tripDetailBookingNoteHint => '值机柜台 / 入住时间';

  @override
  String get tripDetailBookingTitleRequired => '请填写标题';

  @override
  String get tripDetailAddTodo => '添加待办';

  @override
  String get tripDetailTodoHint => '例如：预订酒店';

  @override
  String get tripDetailTodoEmpty => '没有待办事项，出行前把机票、酒店、签证都记在这里。';

  @override
  String get tripDetailChoosePackingTemplate => '选择清单模板';

  @override
  String get tripDetailPackingTemplateGeneral => '通用';

  @override
  String get tripDetailPackingTemplateIsland => '海岛';

  @override
  String get tripDetailPackingTemplateCityWalk => '城市漫步';

  @override
  String get tripDetailPackingTemplateHiking => '徒步';

  @override
  String get tripDetailPackingTemplateWinter => '冬季';

  @override
  String get tripDetailGeneratePackingTemplate => '按模板生成';

  @override
  String get tripDetailAddPackingItem => '添加行李';

  @override
  String get tripDetailPackingItemHint => '例如：泳衣';

  @override
  String tripDetailPackingProgress(int done, int total) {
    return '已备 $done / $total 件';
  }

  @override
  String get tripDetailPackingEmpty => '行李清单是空的，先按模板生成或手动添加。';

  @override
  String get tripDetailPackingDeleteTitle => '删除行李';

  @override
  String tripDetailPackingDeleteConfirm(Object name) {
    return '确定删除「$name」吗？';
  }

  @override
  String get tripDetailWriteJournal => '写一篇';

  @override
  String get tripDetailJournalEmpty => '旅行中随手记两笔，回来就是一本回忆录。';

  @override
  String get tripDetailJournalTitleOptional => '标题（可选）';

  @override
  String get tripDetailJournalTitleHint => '例如：岚山的一碗抹茶';

  @override
  String get tripDetailJournalBody => '正文';

  @override
  String get tripDetailJournalBodyHint => '今天发生了什么值得记住的事？';

  @override
  String get tripDetailJournalBodyRequired => '写点什么再保存吧';

  @override
  String get tripDetailMoodOkay => '😐 一般';

  @override
  String get tripDetailMoodFine => '🙂 还行';

  @override
  String get tripDetailMoodHappy => '😄 开心';

  @override
  String get tripDetailMoodSurprised => '🤩 惊喜';

  @override
  String get tripDetailMoodUnforgettable => '🥹 难忘';

  @override
  String get routeReservationRequired => '需要提前预约';

  @override
  String get routeReservationAdvanceDays => '提前预约天数';

  @override
  String get routeReservationAdvanceDaysInvalid => '请输入 1 至 365 的整数天数';

  @override
  String get tripReservationsTabTitle => '门票预约';

  @override
  String get tripReservationsEmptyTitle => '暂无需要预约的门票';

  @override
  String get tripReservationsEmptyMessage => '行程中设置了预约要求的景点会显示在这里。';

  @override
  String tripReservationsDay(int day, Object date) {
    return '第 $day 天 · $date';
  }

  @override
  String tripReservationsVisitDate(Object date) {
    return '游玩日期：$date';
  }

  @override
  String tripReservationsDeadline(Object date) {
    return '最晚预约：$date';
  }

  @override
  String tripReservationsAdvanceNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '提前 # 天预约',
      one: '提前 1 天预约',
      zero: '游玩当天预约',
    );
    return '$_temp0';
  }

  @override
  String get tripReservationsAddToCalendar => '添加预约提醒';

  @override
  String tripReservationsCalendarEventTitle(Object place) {
    return '预约：$place';
  }

  @override
  String tripReservationsCalendarEventDescription(
    Object place,
    Object visitDate,
    int days,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$place预约提醒：请在 $visitDate 游玩前提前 # 天预约。',
      one: '$place预约提醒：请在 $visitDate 游玩前提前 1 天预约。',
      zero: '$place预约提醒：请在游玩当天预约。',
    );
    return '$_temp0';
  }

  @override
  String get tripReservationsCalendarSaved => '预约提醒已添加到系统日历';

  @override
  String get tripReservationsCalendarCancelled => '已取消添加日历提醒';

  @override
  String get tripReservationsCalendarUnsupported => '此设备暂不支持系统日历';

  @override
  String get tripReservationsCalendarPermissionDenied => '系统未能打开日历，请检查日历权限后重试';

  @override
  String get tripReservationsCalendarInvalid => '预约信息无效，无法创建日历提醒';

  @override
  String get tripReservationsCalendarError => '未能添加日历提醒，请重试';

  @override
  String get discoverShowMap => '地图浏览';

  @override
  String get discoverShowCatalog => '目的地目录';

  @override
  String get mapDestinationLabel => '目的地';

  @override
  String get mapFeaturedAttractions => '知名景点';

  @override
  String get mapNearbyAttractions => '附近景点';

  @override
  String get mapLocateNearby => '重新定位并搜索附近景点';

  @override
  String get mapLocationPermissionDenied => '未获得位置权限，请授权后重试。';

  @override
  String get mapLocationUnavailable => '暂时无法获取当前位置，请稍后重试。';

  @override
  String get mapSearchHint => '搜索地点或地址';

  @override
  String get mapSearchButton => '搜索';

  @override
  String get mapSearchPromptTitle => '搜索 Petal 地图地点';

  @override
  String get mapSearchPromptMessage => '搜索高铁站、景点或地址，结果来自 Petal MapKit。';

  @override
  String get mapSearching => '正在搜索地点';

  @override
  String get mapSearchResults => '搜索结果';

  @override
  String get mapSearchEmptyTitle => '没有找到地点';

  @override
  String get mapSearchEmptyMessage => '换个关键词再试试。';

  @override
  String get recycleBin => '回收站';

  @override
  String get recycleEmpty => '回收站为空';

  @override
  String get recycleRestore => '恢复行程';

  @override
  String get recycleRestored => '行程已恢复';

  @override
  String get recycleRestoreFailed => '恢复失败，行程可能已存在';

  @override
  String get recycleDeletePermanently => '彻底删除';

  @override
  String recycleDeleteConfirm(Object title) {
    return '彻底删除「$title」？此操作无法撤销。';
  }

  @override
  String get recycleDeleted => '已彻底删除';

  @override
  String get recycleDeleteFailed => '删除失败，请重试';

  @override
  String get mapPickPlaceTitle => '从地图选择地点';

  @override
  String get tripActivityMapTitle => '位置地图';

  @override
  String get tripActivityMapMissingCoordinates => '这个地点尚未选择地图位置。';

  @override
  String get tripActivityMapChooseLocation => '选择地图位置';

  @override
  String get tripActivityMapRetry => '重试地图';

  @override
  String get mapErrorAuthFailed => 'Petal MapKit 授权失败';

  @override
  String get mapErrorNotEnabled => '此应用尚未启用 Petal MapKit 服务';

  @override
  String get mapErrorNetworkUnavailable => '网络不可用，无法连接地图服务';

  @override
  String get mapErrorNoResult => '地图服务没有返回结果';

  @override
  String get mapErrorRouteFailed => 'Petal 未能规划这段路线';

  @override
  String get mapErrorUnsupportedMode => '此设备暂不支持该路线方式';

  @override
  String get mapErrorInvalidData => '地图服务返回的数据无效';

  @override
  String get mapErrorUnavailable => '地图服务当前不可用';

  @override
  String get tripDetailPreviewDayRoute => '在地图中预览当天路线';

  @override
  String routePreviewTitle(int day) {
    return '第 $day 天路线';
  }

  @override
  String get routePreviewDriving => '驾车';

  @override
  String get routePreviewWalking => '步行';

  @override
  String get routePreviewCycling => '骑行';

  @override
  String get routePreviewPlanning => '正在规划路线';

  @override
  String get routePreviewMissingCoordinatesTitle => '补充地点坐标以显示完整路线';

  @override
  String routePreviewMissingCoordinates(Object places) {
    return '尚未定位：$places';
  }

  @override
  String get routePreviewEditLocations => '编辑地点';

  @override
  String get routePreviewNoPlaces => '当天行程中没有可显示的地点';

  @override
  String get routePreviewNeedsTwoPlaces => '至少需要两个已定位的地点才能规划路线';

  @override
  String get routePreviewPlaceOrder => '当天路线顺序';

  @override
  String get routePreviewExpandOrder => '展开路线顺序';

  @override
  String get routePreviewCollapseOrder => '收起路线顺序';

  @override
  String get routePreviewNotLocated => '尚未定位';

  @override
  String get routePreviewRouteUnavailable => '当前无法显示道路路线';

  @override
  String get routePreviewSelectPlace => '请选择地图地点';

  @override
  String get routePreviewOnlyOnePlace => '当天只有一个已定位地点，无法规划道路路线';

  @override
  String get transferStorageUnavailable => '此平台无法访问应用本地文件目录';

  @override
  String get transferPhotoUnavailable => '备份中的照片无法读取或恢复';

  @override
  String get transferArchiveCreateFailed => '无法生成 ZIP 备份';

  @override
  String get transferExportCancelled => '备份导出已取消或失败';

  @override
  String get transferWriteFailed => '无法写入备份文件';

  @override
  String get transferExportFailed => 'ZIP 备份导出失败';

  @override
  String get transferArchiveNotSelected => '未选择 ZIP 备份文件';

  @override
  String get transferArchiveSizeInvalid => 'ZIP 文件为空或超过大小限制';

  @override
  String get transferArchiveDuplicateFiles => 'ZIP 中存在重复文件';

  @override
  String get transferArchiveJsonMissing => 'ZIP 中缺少有效的行程数据文件';

  @override
  String get transferArchivePhotoInvalid => 'ZIP 中的照片数据无效';

  @override
  String get transferArchiveInvalid => 'ZIP 文件无效或已损坏';

  @override
  String get transferReadFailed => '无法读取备份或恢复其中的照片';

  @override
  String get transferImportFailed => 'ZIP 备份导入失败';

  @override
  String get transferJsonInvalid => '备份内容不是有效的 JSON';

  @override
  String get transferJsonMissingData => '备份缺少行程或收藏数据';

  @override
  String get transferBackupInvalid => '备份数据无效或无法识别';

  @override
  String get transferShareMissingTrip => '分享包缺少必要的行程信息';

  @override
  String get transferShareTripInvalid => '分享包中的目的地或日期范围无效';

  @override
  String get transferShareDuplicateTrip => '已有相同 ID 的行程，为避免覆盖未导入';

  @override
  String get transferShareInvalid => '分享包无效或已损坏';

  @override
  String get transferShareUnreadable => '无法识别分享包内容';

  @override
  String get passportTitle => '旅行护照';

  @override
  String get passportCoverBlue => '蔚蓝';

  @override
  String get passportCoverForest => '森林';

  @override
  String get passportCoverSunset => '落日';

  @override
  String passportLevel(int level) {
    return 'Lv. $level';
  }

  @override
  String passportXp(int xp) {
    return '$xp XP';
  }

  @override
  String passportNextLevel(int xp) {
    return '再积累 $xp XP，开启下一等级';
  }

  @override
  String get passportStartHint => '从一次准备、一段记录开始积累';

  @override
  String get passportPreparation => '出发前准备';

  @override
  String get passportDailyRecord => '今日旅行记录';

  @override
  String get passportReflection => '旅行复盘';

  @override
  String get passportWeeklyKit => '本周旅行锦囊';

  @override
  String get passportLocalHint => '无需登录，护照与锦囊保存在本机，并随完整备份一起保存。';

  @override
  String get passportStamps => '已获印章';

  @override
  String get passportNoStamps => '完成自愿领取的挑战后，真实的收获会留在这里。';

  @override
  String get passportChallenges => '挑战';

  @override
  String get passportKits => '锦囊';

  @override
  String get passportCovers => '封面';

  @override
  String get passportHistory => '成长记录';

  @override
  String get passportVoluntaryHint =>
      '按自己的节奏领取。不会因未出游、取消或错过期限扣除已有经验，也不影响任何原有功能。';

  @override
  String get passportNoChallenges => '本期挑战已完成。你仍可整理锦囊，下一个周期会有新的邀请。';

  @override
  String passportPreparationRequirement(int count) {
    return '领取后完成当前 $count 项未完成准备。目标固定；删除项目不算完成，新增项目不增加奖励。';
  }

  @override
  String get passportDailyRequirement =>
      '领取后新增一篇对应今天行程日期且有内容的日记，或一笔今天记录的有效支出。每天每个行程一次，奖励不随金额增加。';

  @override
  String get passportReflectionRequirement =>
      '领取后，把此已结束行程的待办或行李保存为锦囊，并写下一条有用的经验。每个行程一次；复制的行程须先获得自己的准备或每日记录奖励。';

  @override
  String get passportWeeklyRequirement =>
      '领取后新建一个实用锦囊，或实质修改已有锦囊。无需行程，每周一次；重复保存相同内容不计入。';

  @override
  String passportReward(int base, int bonus) {
    return '基础 $base XP · 按时完成额外 $bonus XP';
  }

  @override
  String passportBaseReward(int xp) {
    return '完成可获得 $xp XP';
  }

  @override
  String passportDeadline(String date) {
    return '期限：$date';
  }

  @override
  String get passportPreparationConsequence =>
      '逾期只失去本次额外奖励，之后完成仍可获得基础经验。修改行程日期不会延长期限。';

  @override
  String get passportPreparationLate => '已过期限：仍可完成并获得基础经验，本次额外奖励不再发放。';

  @override
  String get passportReflectionConsequence => '复盘没有期限，准备好时再记录。已有经验不会减少。';

  @override
  String get passportPeriodConsequence => '本期到期后未完成的奖励不再发放，下个周期可重新领取。已有经验不受影响。';

  @override
  String passportTargetProgress(int done, int total) {
    return '固定目标已完成 $done / $total';
  }

  @override
  String get passportSourceMissing => '原行程已移除，恢复行程后可继续。已有荣誉保留。';

  @override
  String get passportAccept => '自愿领取';

  @override
  String get passportResume => '继续原挑战';

  @override
  String get passportCancelChallenge => '取消挑战';

  @override
  String get passportAcceptUnavailable => '挑战已变化或本期已结束，请查看最新状态后重试。';

  @override
  String get passportSaveReflection => '整理为锦囊';

  @override
  String get passportCreateKit => '新建锦囊';

  @override
  String get passportEditKit => '编辑锦囊';

  @override
  String get passportKitsHint => '把常用准备与旅行经验留给下次出发。行程模板与行李模板仍可免费使用。';

  @override
  String get passportNoKits => '还没有个人锦囊。即使暂不出游，也可以整理一份。';

  @override
  String passportKitCounts(int todos, int packing) {
    return '$todos 项待办 · $packing 项行李';
  }

  @override
  String get passportApplyKit => '应用到行程';

  @override
  String get passportDeleteKit => '删除锦囊';

  @override
  String passportDeleteKitConfirm(String name) {
    return '删除“$name”？已经获得的经验、印章和行程中的项目会保留。';
  }

  @override
  String get passportKitNeedsTrip => '请先创建另一个尚未结束的行程，再应用此锦囊。';

  @override
  String get passportApplyKitHint => '选择行程后，将添加全新的未完成待办和行李，不复制支出、日记或完成状态。';

  @override
  String get passportKitApplied => '已添加为新的未完成项目';

  @override
  String get passportKitApplyUnavailable => '锦囊或行程已变化，无法应用，请重新选择。';

  @override
  String get passportKitEditorHint => '按行填写可复用的待办与行李，至少填写一项。保存本身不会自动领取挑战。';

  @override
  String get passportReflectionEditorHint => '内容来自原行程，请补充一条值得留给下次旅行的经验。';

  @override
  String get passportKitName => '锦囊名称';

  @override
  String get passportKitNameRequired => '请填写锦囊名称';

  @override
  String get passportKitTodos => '待办事项';

  @override
  String get passportKitPacking => '行李物品';

  @override
  String get passportKitOnePerLine => '每行一项';

  @override
  String get passportKitLesson => '旅行经验';

  @override
  String get passportKitLessonRequired => '请写下一条旅行经验';

  @override
  String get passportKitNeedsItems => '请至少填写一项待办或行李';

  @override
  String get passportKitSaveFailed => '未能保存：请检查锦囊内容以及原行程是否仍存在。';

  @override
  String get passportKitSaved => '锦囊已保存';

  @override
  String get passportCoversHint => '下方可预览所有封面。经验达到要求后可自由切换，不消耗经验。';

  @override
  String get passportCoverUnlocked => '已解锁';

  @override
  String passportCoverLocked(int xp) {
    return '累计 $xp XP 解锁';
  }

  @override
  String get passportUseCover => '使用封面';

  @override
  String get passportCoverUsed => '正在使用';

  @override
  String get passportCoverUnavailable => '该封面尚未解锁，请查看最新经验。';

  @override
  String get passportCopySummary => '复制护照分享摘要';

  @override
  String passportShareSummary(
    int level,
    int xp,
    int stamps,
    int kits,
    String cover,
  ) {
    return '我的 Tripwise 旅行护照\nLv. $level · $xp XP\n$stamps 枚印章 · $kits 份个人锦囊\n封面：$cover\n把真实准备与旅行经验，留给下一次出发。';
  }

  @override
  String get passportSummaryCopied => '护照摘要已复制，可粘贴分享';

  @override
  String get passportHistoryHint => '这里只记录实际领取和完成的挑战，不会从过去的行程虚构成长记录。';

  @override
  String get passportNoHistory => '尚未领取挑战，成长记录为空。';

  @override
  String get passportStatusActive => '进行中';

  @override
  String get passportStatusCancelled => '已取消';

  @override
  String get passportStatusCompleted => '已完成';

  @override
  String get passportStatusExpired => '本期已结束';

  @override
  String passportHistoryStatus(String status, int xp) {
    return '$status · 已获 $xp XP';
  }

  @override
  String get passportArchivedTrip => '已移除的行程';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');
}
