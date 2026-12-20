import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('en', 'US'),
    Locale('zh'),
    Locale('zh', 'CN'),
  ];

  /// No description provided for @tripDetailTabAttractions.
  ///
  /// In zh, this message translates to:
  /// **'景点'**
  String get tripDetailTabAttractions;

  /// No description provided for @tripAttractionsEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂无景点'**
  String get tripAttractionsEmptyTitle;

  /// No description provided for @tripAttractionsEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'添加景点后，可在行程页选择日期安排。'**
  String get tripAttractionsEmptyMessage;

  /// No description provided for @tripAttractionsName.
  ///
  /// In zh, this message translates to:
  /// **'景点名称'**
  String get tripAttractionsName;

  /// No description provided for @tripAttractionsNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入景点名称'**
  String get tripAttractionsNameRequired;

  /// No description provided for @tripAttractionsUnscheduled.
  ///
  /// In zh, this message translates to:
  /// **'待安排行程'**
  String get tripAttractionsUnscheduled;

  /// No description provided for @tripAttractionsEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑景点'**
  String get tripAttractionsEdit;

  /// No description provided for @tripAttractionsAddManually.
  ///
  /// In zh, this message translates to:
  /// **'手动添加'**
  String get tripAttractionsAddManually;

  /// No description provided for @tripAttractionsSchedule.
  ///
  /// In zh, this message translates to:
  /// **'安排游览日期'**
  String get tripAttractionsSchedule;

  /// No description provided for @tripAttractionsChooseDay.
  ///
  /// In zh, this message translates to:
  /// **'选择游览日期'**
  String get tripAttractionsChooseDay;

  /// No description provided for @tripAttractionsReuseTitle.
  ///
  /// In zh, this message translates to:
  /// **'共享景点'**
  String get tripAttractionsReuseTitle;

  /// No description provided for @tripAttractionsReuseMessage.
  ///
  /// In zh, this message translates to:
  /// **'该地图地点已保存为“{name}”。是否在此行程中复用？修改景点详情会同时影响两个行程。'**
  String tripAttractionsReuseMessage(Object name);

  /// No description provided for @tripAttractionsRemove.
  ///
  /// In zh, this message translates to:
  /// **'移出当前行程'**
  String get tripAttractionsRemove;

  /// No description provided for @tripAttractionsRemoveConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将“{name}”移出当前行程？已安排的日程不会受影响。'**
  String tripAttractionsRemoveConfirm(Object name);

  /// No description provided for @routeDepartureDate.
  ///
  /// In zh, this message translates to:
  /// **'出发日期'**
  String get routeDepartureDate;

  /// No description provided for @routeArrivalDate.
  ///
  /// In zh, this message translates to:
  /// **'到达日期'**
  String get routeArrivalDate;

  /// No description provided for @routeTransportInProgress.
  ///
  /// In zh, this message translates to:
  /// **'在途 · 00:00 - 24:00'**
  String get routeTransportInProgress;

  /// No description provided for @routeChooseDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get routeChooseDate;

  /// No description provided for @routeInvalidTransportTime.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效时间，格式为 HH:mm'**
  String get routeInvalidTransportTime;

  /// No description provided for @routeArrivalBeforeDeparture.
  ///
  /// In zh, this message translates to:
  /// **'到达时间不能早于出发时间，请检查到达日期和时刻。'**
  String get routeArrivalBeforeDeparture;

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'行程有谱'**
  String get appTitle;

  /// No description provided for @homeTab.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get homeTab;

  /// No description provided for @tripsTab.
  ///
  /// In zh, this message translates to:
  /// **'行程'**
  String get tripsTab;

  /// No description provided for @discoverTab.
  ///
  /// In zh, this message translates to:
  /// **'发现'**
  String get discoverTab;

  /// No description provided for @profileTab.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get profileTab;

  /// No description provided for @tripEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑行程'**
  String get tripEditTitle;

  /// No description provided for @tripCreateTitle.
  ///
  /// In zh, this message translates to:
  /// **'新建行程'**
  String get tripCreateTitle;

  /// No description provided for @tripNameLabel.
  ///
  /// In zh, this message translates to:
  /// **'行程名称'**
  String get tripNameLabel;

  /// No description provided for @tripNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：大理环海慢游'**
  String get tripNameHint;

  /// No description provided for @destinationLabel.
  ///
  /// In zh, this message translates to:
  /// **'目的地'**
  String get destinationLabel;

  /// No description provided for @destinationHint.
  ///
  /// In zh, this message translates to:
  /// **'输入或从目的地库选择'**
  String get destinationHint;

  /// No description provided for @departureDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'出发日期'**
  String get departureDateLabel;

  /// No description provided for @returnDateLabel.
  ///
  /// In zh, this message translates to:
  /// **'返回日期'**
  String get returnDateLabel;

  /// No description provided for @tripDuration.
  ///
  /// In zh, this message translates to:
  /// **'共 {days} 天'**
  String tripDuration(int days);

  /// No description provided for @optionalNoteLabel.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get optionalNoteLabel;

  /// No description provided for @tripNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'预算、同行人、注意事项…'**
  String get tripNoteHint;

  /// No description provided for @optionalBudgetLabel.
  ///
  /// In zh, this message translates to:
  /// **'预算（可选）'**
  String get optionalBudgetLabel;

  /// No description provided for @tripBudgetHint.
  ///
  /// In zh, this message translates to:
  /// **'用于在详情页对照花费'**
  String get tripBudgetHint;

  /// No description provided for @tripMembersLabel.
  ///
  /// In zh, this message translates to:
  /// **'同行人（可选）'**
  String get tripMembersLabel;

  /// No description provided for @memberNameHint.
  ///
  /// In zh, this message translates to:
  /// **'输入姓名后添加'**
  String get memberNameHint;

  /// No description provided for @addMemberTooltip.
  ///
  /// In zh, this message translates to:
  /// **'添加同行人'**
  String get addMemberTooltip;

  /// No description provided for @saveChanges.
  ///
  /// In zh, this message translates to:
  /// **'保存修改'**
  String get saveChanges;

  /// No description provided for @createTrip.
  ///
  /// In zh, this message translates to:
  /// **'创建行程'**
  String get createTrip;

  /// No description provided for @tripNameDestinationRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写行程名称和目的地'**
  String get tripNameDestinationRequired;

  /// No description provided for @returnDateBeforeDeparture.
  ///
  /// In zh, this message translates to:
  /// **'返回日期不能早于出发日期'**
  String get returnDateBeforeDeparture;

  /// No description provided for @budgetMustBePositive.
  ///
  /// In zh, this message translates to:
  /// **'预算需为大于 0 的数字'**
  String get budgetMustBePositive;

  /// No description provided for @routeInvalidTicketPrice.
  ///
  /// In zh, this message translates to:
  /// **'请填写有效的非负门票价格'**
  String get routeInvalidTicketPrice;

  /// No description provided for @routeChooseTripPlace.
  ///
  /// In zh, this message translates to:
  /// **'选择共享地点'**
  String get routeChooseTripPlace;

  /// No description provided for @routeCouldNotAddPhoto.
  ///
  /// In zh, this message translates to:
  /// **'无法添加照片'**
  String get routeCouldNotAddPhoto;

  /// No description provided for @routeTicketPhotosCount.
  ///
  /// In zh, this message translates to:
  /// **'门票照片 {count}/{max}'**
  String routeTicketPhotosCount(int count, int max);

  /// No description provided for @routeAddPhoto.
  ///
  /// In zh, this message translates to:
  /// **'添加照片'**
  String get routeAddPhoto;

  /// No description provided for @routeNoPhotos.
  ///
  /// In zh, this message translates to:
  /// **'尚未添加照片'**
  String get routeNoPhotos;

  /// No description provided for @routeRemovePhoto.
  ///
  /// In zh, this message translates to:
  /// **'移除照片'**
  String get routeRemovePhoto;

  /// No description provided for @routePointType.
  ///
  /// In zh, this message translates to:
  /// **'路线点类型'**
  String get routePointType;

  /// No description provided for @routeTypeLocation.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get routeTypeLocation;

  /// No description provided for @routeTypeSightseeing.
  ///
  /// In zh, this message translates to:
  /// **'游览'**
  String get routeTypeSightseeing;

  /// No description provided for @routeTypeTransport.
  ///
  /// In zh, this message translates to:
  /// **'交通方式'**
  String get routeTypeTransport;

  /// No description provided for @routeTypeTransportShort.
  ///
  /// In zh, this message translates to:
  /// **'交通'**
  String get routeTypeTransportShort;

  /// No description provided for @routeTypeAccommodation.
  ///
  /// In zh, this message translates to:
  /// **'住宿名称'**
  String get routeTypeAccommodation;

  /// No description provided for @routeTypeAccommodationShort.
  ///
  /// In zh, this message translates to:
  /// **'住宿'**
  String get routeTypeAccommodationShort;

  /// No description provided for @routeTypeFood.
  ///
  /// In zh, this message translates to:
  /// **'餐饮'**
  String get routeTypeFood;

  /// No description provided for @routeTypeShopping.
  ///
  /// In zh, this message translates to:
  /// **'购物'**
  String get routeTypeShopping;

  /// No description provided for @routeTypeFreeTime.
  ///
  /// In zh, this message translates to:
  /// **'自由活动'**
  String get routeTypeFreeTime;

  /// No description provided for @routeTypeActivity.
  ///
  /// In zh, this message translates to:
  /// **'景点 / 安排名称'**
  String get routeTypeActivity;

  /// No description provided for @routeTransportHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：高铁、机场大巴、地铁'**
  String get routeTransportHint;

  /// No description provided for @routeAccommodationHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：酒店、民宿名称'**
  String get routeAccommodationHint;

  /// No description provided for @routeLocationHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：学校、车站、集合点'**
  String get routeLocationHint;

  /// No description provided for @routeActivityHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：学校、杭州东站、西湖'**
  String get routeActivityHint;

  /// No description provided for @routeLocationTagLabel.
  ///
  /// In zh, this message translates to:
  /// **'地点标签'**
  String get routeLocationTagLabel;

  /// No description provided for @routeLocationTagUnset.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get routeLocationTagUnset;

  /// No description provided for @locationTagHighSpeedRail.
  ///
  /// In zh, this message translates to:
  /// **'高铁站'**
  String get locationTagHighSpeedRail;

  /// No description provided for @locationTagRailStation.
  ///
  /// In zh, this message translates to:
  /// **'火车站'**
  String get locationTagRailStation;

  /// No description provided for @locationTagMetroStation.
  ///
  /// In zh, this message translates to:
  /// **'地铁站'**
  String get locationTagMetroStation;

  /// No description provided for @locationTagAirport.
  ///
  /// In zh, this message translates to:
  /// **'机场'**
  String get locationTagAirport;

  /// No description provided for @locationTagBusStop.
  ///
  /// In zh, this message translates to:
  /// **'公交站'**
  String get locationTagBusStop;

  /// No description provided for @locationTagCoachStation.
  ///
  /// In zh, this message translates to:
  /// **'客运站'**
  String get locationTagCoachStation;

  /// No description provided for @locationTagFerryTerminal.
  ///
  /// In zh, this message translates to:
  /// **'码头'**
  String get locationTagFerryTerminal;

  /// No description provided for @locationTagOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get locationTagOther;

  /// No description provided for @routeAddressOptional.
  ///
  /// In zh, this message translates to:
  /// **'地址（可选）'**
  String get routeAddressOptional;

  /// No description provided for @routeLegSection.
  ///
  /// In zh, this message translates to:
  /// **'行程区间'**
  String get routeLegSection;

  /// No description provided for @routeStartLabel.
  ///
  /// In zh, this message translates to:
  /// **'起点'**
  String get routeStartLabel;

  /// No description provided for @routeStartHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：学校'**
  String get routeStartHint;

  /// No description provided for @routeEndLabel.
  ///
  /// In zh, this message translates to:
  /// **'终点'**
  String get routeEndLabel;

  /// No description provided for @routeEndHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：高铁站'**
  String get routeEndHint;

  /// No description provided for @routeScheduleSection.
  ///
  /// In zh, this message translates to:
  /// **'班次与时间'**
  String get routeScheduleSection;

  /// No description provided for @routeVehicleNumberOptional.
  ///
  /// In zh, this message translates to:
  /// **'车次 / 线路 / 车牌（可选）'**
  String get routeVehicleNumberOptional;

  /// No description provided for @routeVehicleNumberHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：G103、地铁 2 号线'**
  String get routeVehicleNumberHint;

  /// No description provided for @routeDepartureTime.
  ///
  /// In zh, this message translates to:
  /// **'出发时间'**
  String get routeDepartureTime;

  /// No description provided for @routeArrivalTime.
  ///
  /// In zh, this message translates to:
  /// **'到达时间'**
  String get routeArrivalTime;

  /// No description provided for @routeStaySection.
  ///
  /// In zh, this message translates to:
  /// **'住宿信息'**
  String get routeStaySection;

  /// No description provided for @routeStayAddress.
  ///
  /// In zh, this message translates to:
  /// **'住宿地址 / 区域'**
  String get routeStayAddress;

  /// No description provided for @routeCheckInTime.
  ///
  /// In zh, this message translates to:
  /// **'入住时间'**
  String get routeCheckInTime;

  /// No description provided for @routeCheckOutTime.
  ///
  /// In zh, this message translates to:
  /// **'退房时间'**
  String get routeCheckOutTime;

  /// No description provided for @routeTimeOptional.
  ///
  /// In zh, this message translates to:
  /// **'时间（可选）'**
  String get routeTimeOptional;

  /// No description provided for @routeTicketInfoSection.
  ///
  /// In zh, this message translates to:
  /// **'门票信息'**
  String get routeTicketInfoSection;

  /// No description provided for @routeTicketPriceOptional.
  ///
  /// In zh, this message translates to:
  /// **'票价（可选）'**
  String get routeTicketPriceOptional;

  /// No description provided for @routeTicketPriceInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的非负价格'**
  String get routeTicketPriceInvalid;

  /// No description provided for @routeCurrencyLabel.
  ///
  /// In zh, this message translates to:
  /// **'币种'**
  String get routeCurrencyLabel;

  /// No description provided for @routeTransitDescriptionOptional.
  ///
  /// In zh, this message translates to:
  /// **'乘车说明（可选）'**
  String get routeTransitDescriptionOptional;

  /// No description provided for @routeDescriptionOptional.
  ///
  /// In zh, this message translates to:
  /// **'描述（可选）'**
  String get routeDescriptionOptional;

  /// No description provided for @routeTransitDescriptionHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：提前 20 分钟进站、在南广场集合'**
  String get routeTransitDescriptionHint;

  /// No description provided for @routeDescriptionHint.
  ///
  /// In zh, this message translates to:
  /// **'游览重点、预约提示或住宿备注'**
  String get routeDescriptionHint;

  /// No description provided for @routeOtherNoteOptional.
  ///
  /// In zh, this message translates to:
  /// **'其他备注（可选）'**
  String get routeOtherNoteOptional;

  /// No description provided for @routeLegacyTransitMode.
  ///
  /// In zh, this message translates to:
  /// **'旧版接驳方式'**
  String get routeLegacyTransitMode;

  /// No description provided for @routeLegacyTransitNote.
  ///
  /// In zh, this message translates to:
  /// **'旧版接驳说明'**
  String get routeLegacyTransitNote;

  /// No description provided for @routeSelectValidity.
  ///
  /// In zh, this message translates to:
  /// **'选择有效期'**
  String get routeSelectValidity;

  /// No description provided for @routeValidityFrom.
  ///
  /// In zh, this message translates to:
  /// **'{date} 起'**
  String routeValidityFrom(Object date);

  /// No description provided for @routeValidityUntil.
  ///
  /// In zh, this message translates to:
  /// **'截至 {date}'**
  String routeValidityUntil(Object date);

  /// No description provided for @routeTicketValidityOptional.
  ///
  /// In zh, this message translates to:
  /// **'门票有效期（可选）'**
  String get routeTicketValidityOptional;

  /// No description provided for @routeClearValidity.
  ///
  /// In zh, this message translates to:
  /// **'清除有效期'**
  String get routeClearValidity;

  /// No description provided for @routeChooseTicketValidity.
  ///
  /// In zh, this message translates to:
  /// **'选择门票有效期'**
  String get routeChooseTicketValidity;

  /// No description provided for @commonConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get commonConfirm;

  /// No description provided for @routeSelectSavedPlace.
  ///
  /// In zh, this message translates to:
  /// **'选择已添加的地点'**
  String get routeSelectSavedPlace;

  /// No description provided for @routeChooseTime.
  ///
  /// In zh, this message translates to:
  /// **'选择时间'**
  String get routeChooseTime;

  /// No description provided for @routeCheckInSummary.
  ///
  /// In zh, this message translates to:
  /// **'入住 {time}'**
  String routeCheckInSummary(Object time);

  /// No description provided for @routeCheckOutSummary.
  ///
  /// In zh, this message translates to:
  /// **'退房 {time}'**
  String routeCheckOutSummary(Object time);

  /// No description provided for @routeTicketPriceSummary.
  ///
  /// In zh, this message translates to:
  /// **'门票 {currency} {price}'**
  String routeTicketPriceSummary(Object currency, Object price);

  /// No description provided for @routeValidityRangeSummary.
  ///
  /// In zh, this message translates to:
  /// **'有效期 {start} - {end}'**
  String routeValidityRangeSummary(Object start, Object end);

  /// No description provided for @routeValidityFromSummary.
  ///
  /// In zh, this message translates to:
  /// **'有效期自 {date} 起'**
  String routeValidityFromSummary(Object date);

  /// No description provided for @routeValidityUntilSummary.
  ///
  /// In zh, this message translates to:
  /// **'有效期至 {date}'**
  String routeValidityUntilSummary(Object date);

  /// No description provided for @routeTicketPhotoCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 张门票照片'**
  String routeTicketPhotoCount(int count);

  /// No description provided for @routeDayTitle.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天路线'**
  String routeDayTitle(int day);

  /// No description provided for @commonSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get commonSave;

  /// No description provided for @routeEditorDescription.
  ///
  /// In zh, this message translates to:
  /// **'添加景点、交通或住宿作为路线节点；拖动卡片调整先后顺序。'**
  String get routeEditorDescription;

  /// No description provided for @routeAddAttraction.
  ///
  /// In zh, this message translates to:
  /// **'添加景点'**
  String get routeAddAttraction;

  /// No description provided for @routeAddLocation.
  ///
  /// In zh, this message translates to:
  /// **'添加地点'**
  String get routeAddLocation;

  /// No description provided for @routeReusePlace.
  ///
  /// In zh, this message translates to:
  /// **'引用共享地点'**
  String get routeReusePlace;

  /// No description provided for @routeAddTransport.
  ///
  /// In zh, this message translates to:
  /// **'添加交通'**
  String get routeAddTransport;

  /// No description provided for @routeAddAccommodation.
  ///
  /// In zh, this message translates to:
  /// **'添加住宿'**
  String get routeAddAccommodation;

  /// No description provided for @routeEmptyDay.
  ///
  /// In zh, this message translates to:
  /// **'这一天还没有景点安排'**
  String get routeEmptyDay;

  /// No description provided for @commonUnnamed.
  ///
  /// In zh, this message translates to:
  /// **'未命名'**
  String get commonUnnamed;

  /// No description provided for @routeReferencedPlace.
  ///
  /// In zh, this message translates to:
  /// **'引用共享地点'**
  String get routeReferencedPlace;

  /// No description provided for @routeDeleteStop.
  ///
  /// In zh, this message translates to:
  /// **'删除路线点'**
  String get routeDeleteStop;

  /// No description provided for @homeGreetingLate.
  ///
  /// In zh, this message translates to:
  /// **'夜深了'**
  String get homeGreetingLate;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In zh, this message translates to:
  /// **'早上好'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingNoon.
  ///
  /// In zh, this message translates to:
  /// **'中午好'**
  String get homeGreetingNoon;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In zh, this message translates to:
  /// **'下午好'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In zh, this message translates to:
  /// **'晚上好'**
  String get homeGreetingEvening;

  /// No description provided for @homeExplorePrompt.
  ///
  /// In zh, this message translates to:
  /// **'准备好开启下一次探索了吗？'**
  String get homeExplorePrompt;

  /// No description provided for @homeDepartureCountdown.
  ///
  /// In zh, this message translates to:
  /// **'距离「{tripTitle}」出发还有 {days} 天'**
  String homeDepartureCountdown(Object tripTitle, int days);

  /// No description provided for @homeTripOngoing.
  ///
  /// In zh, this message translates to:
  /// **'「{tripTitle}」进行中'**
  String homeTripOngoing(Object tripTitle);

  /// No description provided for @homeCurrentTrip.
  ///
  /// In zh, this message translates to:
  /// **'当前行程'**
  String get homeCurrentTrip;

  /// No description provided for @homeSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索目的地、景点或行程'**
  String get homeSearchHint;

  /// No description provided for @homeUpcomingTrips.
  ///
  /// In zh, this message translates to:
  /// **'即将出发'**
  String get homeUpcomingTrips;

  /// No description provided for @homeAllTrips.
  ///
  /// In zh, this message translates to:
  /// **'全部行程'**
  String get homeAllTrips;

  /// No description provided for @homeNoUpcomingTrip.
  ///
  /// In zh, this message translates to:
  /// **'还没有即将出发的行程'**
  String get homeNoUpcomingTrip;

  /// No description provided for @homeCreateOrPlanSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'新建一个，或让智能体帮你规划'**
  String get homeCreateOrPlanSubtitle;

  /// No description provided for @homeCreateTrip.
  ///
  /// In zh, this message translates to:
  /// **'新建行程'**
  String get homeCreateTrip;

  /// No description provided for @homeTodayOverview.
  ///
  /// In zh, this message translates to:
  /// **'今日概览'**
  String get homeTodayOverview;

  /// No description provided for @homeQuickActions.
  ///
  /// In zh, this message translates to:
  /// **'快捷功能'**
  String get homeQuickActions;

  /// No description provided for @homePackingNeedsTrip.
  ///
  /// In zh, this message translates to:
  /// **'先创建一个行程，再来准备行李吧'**
  String get homePackingNeedsTrip;

  /// No description provided for @homeTravelTips.
  ///
  /// In zh, this message translates to:
  /// **'旅途小贴士'**
  String get homeTravelTips;

  /// No description provided for @homeNextTip.
  ///
  /// In zh, this message translates to:
  /// **'换一条'**
  String get homeNextTip;

  /// No description provided for @homeTravelAgent.
  ///
  /// In zh, this message translates to:
  /// **'旅行智能体'**
  String get homeTravelAgent;

  /// No description provided for @homeAgentBannerMessage.
  ///
  /// In zh, this message translates to:
  /// **'说出目的地，一键生成行程和行李清单'**
  String get homeAgentBannerMessage;

  /// No description provided for @homeTripDuration.
  ///
  /// In zh, this message translates to:
  /// **'{destination} · {days}天{nights}晚'**
  String homeTripDuration(Object destination, int days, int nights);

  /// No description provided for @homeTripChecklist.
  ///
  /// In zh, this message translates to:
  /// **'行程单 {doneActivities}/{totalActivities} · 待办 {pendingTodos} 项 · 行李 {packedItems}/{totalPackingItems}'**
  String homeTripChecklist(
    int doneActivities,
    int totalActivities,
    int pendingTodos,
    int packedItems,
    int totalPackingItems,
  );

  /// No description provided for @homeOpenTrip.
  ///
  /// In zh, this message translates to:
  /// **'打开'**
  String get homeOpenTrip;

  /// No description provided for @homeTodayAction.
  ///
  /// In zh, this message translates to:
  /// **'今日行动'**
  String get homeTodayAction;

  /// No description provided for @homeTodayActionSetupHint.
  ///
  /// In zh, this message translates to:
  /// **'创建行程后，这里会汇总当天的活动和待办。'**
  String get homeTodayActionSetupHint;

  /// No description provided for @homeActivityActionWithTime.
  ///
  /// In zh, this message translates to:
  /// **'{time} · {title}'**
  String homeActivityActionWithTime(Object time, Object title);

  /// No description provided for @homeTodoAction.
  ///
  /// In zh, this message translates to:
  /// **'待办 · {title}'**
  String homeTodoAction(Object title);

  /// No description provided for @homePackingAction.
  ///
  /// In zh, this message translates to:
  /// **'行李 · {name}'**
  String homePackingAction(Object name);

  /// No description provided for @homePreparationAction.
  ///
  /// In zh, this message translates to:
  /// **'准备 · {title}'**
  String homePreparationAction(Object title);

  /// No description provided for @homeTodayActionForTrip.
  ///
  /// In zh, this message translates to:
  /// **'今日行动 · {tripTitle}'**
  String homeTodayActionForTrip(Object tripTitle);

  /// No description provided for @homeNextActionForTrip.
  ///
  /// In zh, this message translates to:
  /// **'下一次行动 · {tripTitle}'**
  String homeNextActionForTrip(Object tripTitle);

  /// No description provided for @homeNoPendingToday.
  ///
  /// In zh, this message translates to:
  /// **'今天没有未完成事项，享受旅程吧。'**
  String get homeNoPendingToday;

  /// No description provided for @homeNextActionReady.
  ///
  /// In zh, this message translates to:
  /// **'已准备好，打开行程继续完善计划。'**
  String get homeNextActionReady;

  /// No description provided for @homeNoTripValue.
  ///
  /// In zh, this message translates to:
  /// **'—'**
  String get homeNoTripValue;

  /// No description provided for @homeDaysUntilDeparture.
  ///
  /// In zh, this message translates to:
  /// **'{count}天'**
  String homeDaysUntilDeparture(int count);

  /// No description provided for @homeNoTripLabel.
  ///
  /// In zh, this message translates to:
  /// **'暂无行程'**
  String get homeNoTripLabel;

  /// No description provided for @homeUntilNextDeparture.
  ///
  /// In zh, this message translates to:
  /// **'距下次出发'**
  String get homeUntilNextDeparture;

  /// No description provided for @homeTodoCount.
  ///
  /// In zh, this message translates to:
  /// **'{count}项'**
  String homeTodoCount(int count);

  /// No description provided for @homeTodoItems.
  ///
  /// In zh, this message translates to:
  /// **'待办事项'**
  String get homeTodoItems;

  /// No description provided for @homePackingList.
  ///
  /// In zh, this message translates to:
  /// **'行李清单'**
  String get homePackingList;

  /// No description provided for @homeSearchResults.
  ///
  /// In zh, this message translates to:
  /// **'“{query}”的搜索结果'**
  String homeSearchResults(Object query);

  /// No description provided for @homeSearchTripCount.
  ///
  /// In zh, this message translates to:
  /// **'行程（{count}）'**
  String homeSearchTripCount(int count);

  /// No description provided for @homeSearchNoTrips.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的行程'**
  String get homeSearchNoTrips;

  /// No description provided for @homeSearchDestinationCount.
  ///
  /// In zh, this message translates to:
  /// **'目的地（{count}）'**
  String homeSearchDestinationCount(int count);

  /// No description provided for @homeSearchNoDestinations.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的目的地'**
  String get homeSearchNoDestinations;

  /// No description provided for @homeSearchDestinationSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{region} · {days}天参考行程'**
  String homeSearchDestinationSubtitle(Object region, int days);

  /// No description provided for @homeTipOneTitle.
  ///
  /// In zh, this message translates to:
  /// **'把每天的第一站留给附近的街区'**
  String get homeTipOneTitle;

  /// No description provided for @homeTipOneMessage.
  ///
  /// In zh, this message translates to:
  /// **'步行探索，常常比打卡更多惊喜。'**
  String get homeTipOneMessage;

  /// No description provided for @homeTipTwoTitle.
  ///
  /// In zh, this message translates to:
  /// **'行程留白，才装得下意外之喜'**
  String get homeTipTwoTitle;

  /// No description provided for @homeTipTwoMessage.
  ///
  /// In zh, this message translates to:
  /// **'每天只安排 2–3 个重点，剩下的交给街头。'**
  String get homeTipTwoMessage;

  /// No description provided for @homeTipThreeTitle.
  ///
  /// In zh, this message translates to:
  /// **'日出与日落各留一次给地标'**
  String get homeTipThreeTitle;

  /// No description provided for @homeTipThreeMessage.
  ///
  /// In zh, this message translates to:
  /// **'光线最好，人也最少。'**
  String get homeTipThreeMessage;

  /// No description provided for @homeTipFourTitle.
  ///
  /// In zh, this message translates to:
  /// **'行李按“三层法”收纳'**
  String get homeTipFourTitle;

  /// No description provided for @homeTipFourMessage.
  ///
  /// In zh, this message translates to:
  /// **'常用层、备用层、贵重物品贴身层，翻找次数减半。'**
  String get homeTipFourMessage;

  /// No description provided for @homeTipFiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'在当地市场吃早餐'**
  String get homeTipFiveTitle;

  /// No description provided for @homeTipFiveMessage.
  ///
  /// In zh, this message translates to:
  /// **'比景点餐厅更地道，也更便宜。'**
  String get homeTipFiveMessage;

  /// No description provided for @homeTipSixTitle.
  ///
  /// In zh, this message translates to:
  /// **'把订票确认邮件统一存好'**
  String get homeTipSixTitle;

  /// No description provided for @homeTipSixMessage.
  ///
  /// In zh, this message translates to:
  /// **'行程有谱的预订页就是干这个的。'**
  String get homeTipSixMessage;

  /// No description provided for @tripsTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的行程'**
  String get tripsTitle;

  /// No description provided for @tripsTemplates.
  ///
  /// In zh, this message translates to:
  /// **'行程模板'**
  String get tripsTemplates;

  /// No description provided for @tripsNoTemplates.
  ///
  /// In zh, this message translates to:
  /// **'还没有模板，可在行程卡片菜单中保存。'**
  String get tripsNoTemplates;

  /// No description provided for @tripsTemplateSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{destination} · {days}天'**
  String tripsTemplateSubtitle(Object destination, int days);

  /// No description provided for @tripsDeleteTemplate.
  ///
  /// In zh, this message translates to:
  /// **'删除模板'**
  String get tripsDeleteTemplate;

  /// No description provided for @tripsSaveAsTemplate.
  ///
  /// In zh, this message translates to:
  /// **'保存为模板'**
  String get tripsSaveAsTemplate;

  /// No description provided for @tripsTemplateNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：周末城市漫游'**
  String get tripsTemplateNameHint;

  /// No description provided for @tripsTemplateSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存模板「{name}」'**
  String tripsTemplateSaved(Object name);

  /// No description provided for @tripsOpenCalendar.
  ///
  /// In zh, this message translates to:
  /// **'切换到日历'**
  String get tripsOpenCalendar;

  /// No description provided for @tripsEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有行程'**
  String get tripsEmptyTitle;

  /// No description provided for @tripsEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'从一次说走就走的规划开始，或让智能体帮你生成行程。'**
  String get tripsEmptyMessage;

  /// No description provided for @tripsNewTrip.
  ///
  /// In zh, this message translates to:
  /// **'新建行程'**
  String get tripsNewTrip;

  /// No description provided for @tripsAiCreate.
  ///
  /// In zh, this message translates to:
  /// **'AI 生成行程'**
  String get tripsAiCreate;

  /// No description provided for @tripsManualCreate.
  ///
  /// In zh, this message translates to:
  /// **'手动创建'**
  String get tripsManualCreate;

  /// No description provided for @tripsMovedToRecycleBin.
  ///
  /// In zh, this message translates to:
  /// **'行程已移入回收站'**
  String get tripsMovedToRecycleBin;

  /// No description provided for @tripsRecycleSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'保存到回收站失败，行程未删除'**
  String get tripsRecycleSaveFailed;

  /// No description provided for @tripsUpcoming.
  ///
  /// In zh, this message translates to:
  /// **'即将出发'**
  String get tripsUpcoming;

  /// No description provided for @tripsHistory.
  ///
  /// In zh, this message translates to:
  /// **'历史行程'**
  String get tripsHistory;

  /// No description provided for @tripsActions.
  ///
  /// In zh, this message translates to:
  /// **'行程操作'**
  String get tripsActions;

  /// No description provided for @tripsDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'复制为新行程'**
  String get tripsDuplicate;

  /// No description provided for @tripsProgress.
  ///
  /// In zh, this message translates to:
  /// **'行程单进度 {done}/{total}'**
  String tripsProgress(int done, int total);

  /// No description provided for @tripsBackToList.
  ///
  /// In zh, this message translates to:
  /// **'返回列表'**
  String get tripsBackToList;

  /// No description provided for @tripsCalendarTitle.
  ///
  /// In zh, this message translates to:
  /// **'行程日历'**
  String get tripsCalendarTitle;

  /// No description provided for @tripsReturnToday.
  ///
  /// In zh, this message translates to:
  /// **'返回今天'**
  String get tripsReturnToday;

  /// No description provided for @tripsCalendarEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'这天没有安排'**
  String get tripsCalendarEmptyTitle;

  /// No description provided for @tripsCalendarEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'选择其他日期，或从行程详情添加安排。'**
  String get tripsCalendarEmptyMessage;

  /// No description provided for @discoverTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现目的地'**
  String get discoverTitle;

  /// No description provided for @discoverSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索目的地、地区或玩法'**
  String get discoverSearchHint;

  /// No description provided for @discoverNoMatchesTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的目的地'**
  String get discoverNoMatchesTitle;

  /// No description provided for @discoverNoMatchesMessage.
  ///
  /// In zh, this message translates to:
  /// **'换个关键词或清空筛选试试。'**
  String get discoverNoMatchesMessage;

  /// No description provided for @discoverFavorite.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get discoverFavorite;

  /// No description provided for @discoverUnfavorite.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get discoverUnfavorite;

  /// No description provided for @discoverSuggestedDays.
  ///
  /// In zh, this message translates to:
  /// **'{count}天参考行程'**
  String discoverSuggestedDays(int count);

  /// No description provided for @destinationMissingTitle.
  ///
  /// In zh, this message translates to:
  /// **'目的地不存在'**
  String get destinationMissingTitle;

  /// No description provided for @destinationMissingMessage.
  ///
  /// In zh, this message translates to:
  /// **'内容可能已更新，返回发现页重新进入。'**
  String get destinationMissingMessage;

  /// No description provided for @destinationFavorite.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get destinationFavorite;

  /// No description provided for @destinationUnfavorite.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get destinationUnfavorite;

  /// No description provided for @destinationBestSeason.
  ///
  /// In zh, this message translates to:
  /// **'最佳季节'**
  String get destinationBestSeason;

  /// No description provided for @destinationSuggestedDuration.
  ///
  /// In zh, this message translates to:
  /// **'建议天数'**
  String get destinationSuggestedDuration;

  /// No description provided for @destinationSuggestedDays.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天'**
  String destinationSuggestedDays(int count);

  /// No description provided for @destinationHighlights.
  ///
  /// In zh, this message translates to:
  /// **'必去亮点'**
  String get destinationHighlights;

  /// No description provided for @destinationMustEat.
  ///
  /// In zh, this message translates to:
  /// **'必吃美食'**
  String get destinationMustEat;

  /// No description provided for @destinationPracticalTips.
  ///
  /// In zh, this message translates to:
  /// **'实用贴士'**
  String get destinationPracticalTips;

  /// No description provided for @destinationReferencePlan.
  ///
  /// In zh, this message translates to:
  /// **'参考行程'**
  String get destinationReferencePlan;

  /// No description provided for @destinationDayNumber.
  ///
  /// In zh, this message translates to:
  /// **'{day}'**
  String destinationDayNumber(int day);

  /// No description provided for @destinationCreateFromPlan.
  ///
  /// In zh, this message translates to:
  /// **'按参考行程生成我的行程'**
  String get destinationCreateFromPlan;

  /// No description provided for @loginTagline.
  ///
  /// In zh, this message translates to:
  /// **'登录后同步你的行程与收藏'**
  String get loginTagline;

  /// No description provided for @loginHuaweiOneTap.
  ///
  /// In zh, this message translates to:
  /// **'华为账号一键登录'**
  String get loginHuaweiOneTap;

  /// No description provided for @loginOrRegularAccount.
  ///
  /// In zh, this message translates to:
  /// **'或使用普通账号'**
  String get loginOrRegularAccount;

  /// No description provided for @loginAction.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get loginAction;

  /// No description provided for @loginRegisterAction.
  ///
  /// In zh, this message translates to:
  /// **'注册'**
  String get loginRegisterAction;

  /// No description provided for @loginAccountLabel.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get loginAccountLabel;

  /// No description provided for @loginAccountHint.
  ///
  /// In zh, this message translates to:
  /// **'手机号或邮箱'**
  String get loginAccountHint;

  /// No description provided for @loginNicknameLabel.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get loginNicknameLabel;

  /// No description provided for @loginNicknameHint.
  ///
  /// In zh, this message translates to:
  /// **'在应用里展示的名字'**
  String get loginNicknameHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'密码'**
  String get loginPasswordLabel;

  /// No description provided for @loginShowPassword.
  ///
  /// In zh, this message translates to:
  /// **'显示密码'**
  String get loginShowPassword;

  /// No description provided for @loginHidePassword.
  ///
  /// In zh, this message translates to:
  /// **'隐藏密码'**
  String get loginHidePassword;

  /// No description provided for @loginConfirmPasswordLabel.
  ///
  /// In zh, this message translates to:
  /// **'确认密码'**
  String get loginConfirmPasswordLabel;

  /// No description provided for @loginPasswordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get loginPasswordMismatch;

  /// No description provided for @loginBackendOffline.
  ///
  /// In zh, this message translates to:
  /// **'未检测到行程有谱云服务，账号仅保存在本机'**
  String get loginBackendOffline;

  /// No description provided for @loginBackendLocal.
  ///
  /// In zh, this message translates to:
  /// **'已连接行程有谱云服务'**
  String get loginBackendLocal;

  /// No description provided for @loginBackendGateway.
  ///
  /// In zh, this message translates to:
  /// **'已连接行程有谱云（联动 azurekiln-oauth2 网关）'**
  String get loginBackendGateway;

  /// No description provided for @loginBackendChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检测云服务…'**
  String get loginBackendChecking;

  /// No description provided for @loginAccountRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入账号'**
  String get loginAccountRequired;

  /// No description provided for @loginAccountInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入正确的手机号或邮箱'**
  String get loginAccountInvalid;

  /// No description provided for @loginNicknameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入昵称'**
  String get loginNicknameRequired;

  /// No description provided for @loginNicknameTooLong.
  ///
  /// In zh, this message translates to:
  /// **'昵称不能超过 20 个字'**
  String get loginNicknameTooLong;

  /// No description provided for @loginPasswordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'密码至少 6 位'**
  String get loginPasswordTooShort;

  /// No description provided for @loginRegistrationFailed.
  ///
  /// In zh, this message translates to:
  /// **'注册失败，请稍后重试'**
  String get loginRegistrationFailed;

  /// No description provided for @loginRegistrationSucceededAutoLoginFailed.
  ///
  /// In zh, this message translates to:
  /// **'注册成功，但自动登录失败。请重新登录'**
  String get loginRegistrationSucceededAutoLoginFailed;

  /// No description provided for @loginAccountAlreadyRegistered.
  ///
  /// In zh, this message translates to:
  /// **'该账号已注册，请直接登录'**
  String get loginAccountAlreadyRegistered;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In zh, this message translates to:
  /// **'账号或密码错误'**
  String get loginInvalidCredentials;

  /// No description provided for @loginHuaweiAuthorizationIncomplete.
  ///
  /// In zh, this message translates to:
  /// **'华为账号授权未完成'**
  String get loginHuaweiAuthorizationIncomplete;

  /// No description provided for @loginHuaweiHarmonyOnly.
  ///
  /// In zh, this message translates to:
  /// **'华为账号登录仅支持 HarmonyOS 设备'**
  String get loginHuaweiHarmonyOnly;

  /// No description provided for @loginCloudUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'云端服务暂不可用，请稍后重试'**
  String get loginCloudUnavailable;

  /// No description provided for @loginHuaweiLoginFailed.
  ///
  /// In zh, this message translates to:
  /// **'华为账号登录失败'**
  String get loginHuaweiLoginFailed;

  /// No description provided for @loginServiceResponseInvalid.
  ///
  /// In zh, this message translates to:
  /// **'服务响应无效，请稍后重试'**
  String get loginServiceResponseInvalid;

  /// No description provided for @profileLoginManaged.
  ///
  /// In zh, this message translates to:
  /// **'登录后管理你的旅程'**
  String get profileLoginManaged;

  /// No description provided for @profileLoginSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'优先使用华为账号一键登录'**
  String get profileLoginSubtitle;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'关于、反馈、数据导入导出'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileClearDataTitle.
  ///
  /// In zh, this message translates to:
  /// **'清空数据'**
  String get profileClearDataTitle;

  /// No description provided for @profileClearDataContent.
  ///
  /// In zh, this message translates to:
  /// **'这会永久删除所有行程、共享地点、行程模板、收藏和它们的本地图片。旅行护照、已有经验、印章、个人锦囊、账号和回收站会保留。继续吗？'**
  String get profileClearDataContent;

  /// No description provided for @profileClearDataAction.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get profileClearDataAction;

  /// No description provided for @profileDataCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清空本机旅程数据'**
  String get profileDataCleared;

  /// No description provided for @profileStatVisitedDestinations.
  ///
  /// In zh, this message translates to:
  /// **'去过的目的地'**
  String get profileStatVisitedDestinations;

  /// No description provided for @profileStatOpenTodos.
  ///
  /// In zh, this message translates to:
  /// **'待办事项'**
  String get profileStatOpenTodos;

  /// No description provided for @profileStatFavoriteDestinations.
  ///
  /// In zh, this message translates to:
  /// **'收藏目的地'**
  String get profileStatFavoriteDestinations;

  /// No description provided for @profileFootprints.
  ///
  /// In zh, this message translates to:
  /// **'足迹与回顾'**
  String get profileFootprints;

  /// No description provided for @profileDaysVisited.
  ///
  /// In zh, this message translates to:
  /// **'已走过 {days} 天旅程'**
  String profileDaysVisited(int days);

  /// No description provided for @profileDaysFromCompletedTrips.
  ///
  /// In zh, this message translates to:
  /// **'完成的行程会记入旅程天数'**
  String get profileDaysFromCompletedTrips;

  /// No description provided for @profileTripsThisYear.
  ///
  /// In zh, this message translates to:
  /// **'今年完成 {count} 段旅程'**
  String profileTripsThisYear(int count);

  /// No description provided for @profileFavoriteDestination.
  ///
  /// In zh, this message translates to:
  /// **'最爱目的地：{name}'**
  String profileFavoriteDestination(Object name);

  /// No description provided for @profileTotalSpent.
  ///
  /// In zh, this message translates to:
  /// **'累计花费：{amount}'**
  String profileTotalSpent(Object amount);

  /// No description provided for @profileFavorites.
  ///
  /// In zh, this message translates to:
  /// **'我的收藏'**
  String get profileFavorites;

  /// No description provided for @profileSettingsAndData.
  ///
  /// In zh, this message translates to:
  /// **'设置与数据管理'**
  String get profileSettingsAndData;

  /// No description provided for @profileAccountChannel.
  ///
  /// In zh, this message translates to:
  /// **'账号通道'**
  String get profileAccountChannel;

  /// No description provided for @profileAccountCloud.
  ///
  /// In zh, this message translates to:
  /// **'行程有谱云（联动 azurekiln-oauth2 网关）'**
  String get profileAccountCloud;

  /// No description provided for @profileAccountLocal.
  ///
  /// In zh, this message translates to:
  /// **'本机账号（未连接云端）'**
  String get profileAccountLocal;

  /// No description provided for @profileAccountAuto.
  ///
  /// In zh, this message translates to:
  /// **'登录时自动选择云端或本机'**
  String get profileAccountAuto;

  /// No description provided for @profileXiaoyiIntegration.
  ///
  /// In zh, this message translates to:
  /// **'小艺智能体接入'**
  String get profileXiaoyiIntegration;

  /// No description provided for @profileChecking.
  ///
  /// In zh, this message translates to:
  /// **'检测中…'**
  String get profileChecking;

  /// No description provided for @profileAgentAvailable.
  ///
  /// In zh, this message translates to:
  /// **'可用，可在智能体页一键拉起'**
  String get profileAgentAvailable;

  /// No description provided for @profileAgentUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'未配置 agentId 或设备不支持'**
  String get profileAgentUnsupported;

  /// No description provided for @profileRecheck.
  ///
  /// In zh, this message translates to:
  /// **'重新检测'**
  String get profileRecheck;

  /// No description provided for @profileDataStorage.
  ///
  /// In zh, this message translates to:
  /// **'数据存储'**
  String get profileDataStorage;

  /// No description provided for @profileStoragePersisted.
  ///
  /// In zh, this message translates to:
  /// **'本地沙箱文件，跨启动保留'**
  String get profileStoragePersisted;

  /// No description provided for @profileStorageMemory.
  ///
  /// In zh, this message translates to:
  /// **'内存模式（HarmonyOS 真机自动持久化）'**
  String get profileStorageMemory;

  /// No description provided for @profileClearTripsAndFavorites.
  ///
  /// In zh, this message translates to:
  /// **'清空本机旅程数据'**
  String get profileClearTripsAndFavorites;

  /// No description provided for @profileLogoutConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get profileLogoutConfirmTitle;

  /// No description provided for @profileLogoutConfirmContent.
  ///
  /// In zh, this message translates to:
  /// **'退出后需要重新登录才能查看个人页，行程数据仍保留在本机。'**
  String get profileLogoutConfirmContent;

  /// No description provided for @profileLogoutAction.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get profileLogoutAction;

  /// No description provided for @settingsPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settingsPageTitle;

  /// No description provided for @settingsExportSensitiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出敏感资料'**
  String get settingsExportSensitiveTitle;

  /// No description provided for @settingsSensitiveBackupWarning.
  ///
  /// In zh, this message translates to:
  /// **'备份中包含 {count} 条证件或紧急联系人信息，请妥善保管。仍要继续吗？'**
  String settingsSensitiveBackupWarning(int count);

  /// No description provided for @settingsContinueExport.
  ///
  /// In zh, this message translates to:
  /// **'继续导出'**
  String get settingsContinueExport;

  /// No description provided for @settingsExportDataTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出数据'**
  String get settingsExportDataTitle;

  /// No description provided for @settingsCopiedJsonBackup.
  ///
  /// In zh, this message translates to:
  /// **'数据已复制，可粘贴保存为备份文件'**
  String get settingsCopiedJsonBackup;

  /// No description provided for @settingsCopyJson.
  ///
  /// In zh, this message translates to:
  /// **'复制 JSON'**
  String get settingsCopyJson;

  /// No description provided for @commonDone.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get commonDone;

  /// No description provided for @settingsArchiveExported.
  ///
  /// In zh, this message translates to:
  /// **'完整 ZIP 备份已导出'**
  String get settingsArchiveExported;

  /// No description provided for @settingsImportArchiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入完整备份'**
  String get settingsImportArchiveTitle;

  /// No description provided for @settingsImportArchiveWarning.
  ///
  /// In zh, this message translates to:
  /// **'导入会替换当前所有行程、模板和收藏，并恢复备份中的照片。'**
  String get settingsImportArchiveWarning;

  /// No description provided for @settingsConfirmImport.
  ///
  /// In zh, this message translates to:
  /// **'确认导入'**
  String get settingsConfirmImport;

  /// No description provided for @settingsArchiveImported.
  ///
  /// In zh, this message translates to:
  /// **'完整备份已导入'**
  String get settingsArchiveImported;

  /// No description provided for @settingsImportDataTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入数据'**
  String get settingsImportDataTitle;

  /// No description provided for @settingsPasteJsonBackup.
  ///
  /// In zh, this message translates to:
  /// **'粘贴此前导出的 JSON'**
  String get settingsPasteJsonBackup;

  /// No description provided for @commonCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get commonCancel;

  /// No description provided for @settingsValidateAndImport.
  ///
  /// In zh, this message translates to:
  /// **'校验并导入'**
  String get settingsValidateAndImport;

  /// No description provided for @settingsImportSucceeded.
  ///
  /// In zh, this message translates to:
  /// **'数据导入成功'**
  String get settingsImportSucceeded;

  /// No description provided for @settingsImportShareBundleTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入分享包'**
  String get settingsImportShareBundleTitle;

  /// No description provided for @settingsPasteTripShareBundle.
  ///
  /// In zh, this message translates to:
  /// **'粘贴行程分享包 JSON'**
  String get settingsPasteTripShareBundle;

  /// No description provided for @commonValidate.
  ///
  /// In zh, this message translates to:
  /// **'校验'**
  String get commonValidate;

  /// No description provided for @settingsInvalidShareBundle.
  ///
  /// In zh, this message translates to:
  /// **'分享包格式无效或已损坏'**
  String get settingsInvalidShareBundle;

  /// No description provided for @settingsConfirmImportTrip.
  ///
  /// In zh, this message translates to:
  /// **'确认导入行程'**
  String get settingsConfirmImportTrip;

  /// No description provided for @settingsImportBundleConfirmation.
  ///
  /// In zh, this message translates to:
  /// **'将新增「{title}」· {destination}，不会覆盖已有行程。'**
  String settingsImportBundleConfirmation(Object title, Object destination);

  /// No description provided for @settingsImportBundleSensitiveWarning.
  ///
  /// In zh, this message translates to:
  /// **'该分享包还包含证件或紧急联系人，请先确认来源可信。'**
  String get settingsImportBundleSensitiveWarning;

  /// No description provided for @settingsShareBundleImported.
  ///
  /// In zh, this message translates to:
  /// **'分享包导入成功'**
  String get settingsShareBundleImported;

  /// No description provided for @settingsFeedbackTitle.
  ///
  /// In zh, this message translates to:
  /// **'意见反馈'**
  String get settingsFeedbackTitle;

  /// No description provided for @settingsFeedbackHint.
  ///
  /// In zh, this message translates to:
  /// **'告诉我们遇到的问题或想要的功能'**
  String get settingsFeedbackHint;

  /// No description provided for @settingsCopyFeedback.
  ///
  /// In zh, this message translates to:
  /// **'复制反馈'**
  String get settingsCopyFeedback;

  /// No description provided for @settingsFeedbackCopied.
  ///
  /// In zh, this message translates to:
  /// **'反馈内容已复制，请粘贴到反馈渠道发送'**
  String get settingsFeedbackCopied;

  /// No description provided for @settingsAboutDescription.
  ///
  /// In zh, this message translates to:
  /// **'轻松规划、记录和分享每一段旅程。'**
  String get settingsAboutDescription;

  /// No description provided for @settingsAboutDataDescription.
  ///
  /// In zh, this message translates to:
  /// **'数据默认保存在设备本地，你可以在设置中备份或恢复。'**
  String get settingsAboutDataDescription;

  /// No description provided for @settingsSectionApp.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get settingsSectionApp;

  /// No description provided for @settingsAboutApp.
  ///
  /// In zh, this message translates to:
  /// **'关于行程有谱'**
  String get settingsAboutApp;

  /// No description provided for @settingsLocalReminderTitle.
  ///
  /// In zh, this message translates to:
  /// **'本地提醒状态'**
  String get settingsLocalReminderTitle;

  /// No description provided for @settingsRemindersEnabled.
  ///
  /// In zh, this message translates to:
  /// **'应用内显示截止日期和逾期提醒'**
  String get settingsRemindersEnabled;

  /// No description provided for @settingsRemindersDisabled.
  ///
  /// In zh, this message translates to:
  /// **'已关闭应用内提醒提示'**
  String get settingsRemindersDisabled;

  /// No description provided for @settingsSectionDataManagement.
  ///
  /// In zh, this message translates to:
  /// **'数据管理'**
  String get settingsSectionDataManagement;

  /// No description provided for @settingsExportJsonTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出数据'**
  String get settingsExportJsonTitle;

  /// No description provided for @settingsExportJsonSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个行程 · JSON 备份'**
  String settingsExportJsonSubtitle(int count);

  /// No description provided for @settingsExportZipTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出 ZIP 备份'**
  String get settingsExportZipTitle;

  /// No description provided for @settingsExportZipSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'包含行程数据和已添加的图片'**
  String get settingsExportZipSubtitle;

  /// No description provided for @settingsImportJsonTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入数据'**
  String get settingsImportJsonTitle;

  /// No description provided for @settingsImportJsonSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'粘贴 JSON 备份并恢复行程与收藏'**
  String get settingsImportJsonSubtitle;

  /// No description provided for @settingsImportZipTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入 ZIP 备份'**
  String get settingsImportZipTitle;

  /// No description provided for @settingsImportZipSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'恢复完整行程数据和图片'**
  String get settingsImportZipSubtitle;

  /// No description provided for @settingsImportShareTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入行程分享包'**
  String get settingsImportShareTitle;

  /// No description provided for @settingsImportShareSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'校验后新增单个行程，不覆盖已有数据'**
  String get settingsImportShareSubtitle;

  /// No description provided for @settingsLocalStorageTitle.
  ///
  /// In zh, this message translates to:
  /// **'本地存储'**
  String get settingsLocalStorageTitle;

  /// No description provided for @settingsStorageSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存到设备沙箱'**
  String get settingsStorageSaved;

  /// No description provided for @settingsStorageMemory.
  ///
  /// In zh, this message translates to:
  /// **'当前为内存模式'**
  String get settingsStorageMemory;

  /// No description provided for @agentWelcome.
  ///
  /// In zh, this message translates to:
  /// **'告诉我目的地、天数或偏好，我来帮你规划行程；生成后可一键保存到“我的行程”。'**
  String get agentWelcome;

  /// No description provided for @agentDefaultPrompt.
  ///
  /// In zh, this message translates to:
  /// **'请帮我规划一次旅行'**
  String get agentDefaultPrompt;

  /// No description provided for @agentNativeUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前设备未配置小艺原生 Agent'**
  String get agentNativeUnavailable;

  /// No description provided for @agentPackingGenerated.
  ///
  /// In zh, this message translates to:
  /// **'已按“{template}”生成行李清单，可在行程详情中查看'**
  String agentPackingGenerated(Object template);

  /// No description provided for @agentGenericTemplate.
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get agentGenericTemplate;

  /// No description provided for @agentPreparationGenerated.
  ///
  /// In zh, this message translates to:
  /// **'已生成出发准备清单，可在行程详情的准备页签查看'**
  String get agentPreparationGenerated;

  /// No description provided for @agentPaceComfortable.
  ///
  /// In zh, this message translates to:
  /// **'已调整为舒适节奏'**
  String get agentPaceComfortable;

  /// No description provided for @agentPaceCompact.
  ///
  /// In zh, this message translates to:
  /// **'已调整为紧凑节奏'**
  String get agentPaceCompact;

  /// No description provided for @agentPageTitle.
  ///
  /// In zh, this message translates to:
  /// **'智能生成行程'**
  String get agentPageTitle;

  /// No description provided for @agentLaunchXiaoyiTooltip.
  ///
  /// In zh, this message translates to:
  /// **'拉起小艺'**
  String get agentLaunchXiaoyiTooltip;

  /// No description provided for @agentClearConversationTooltip.
  ///
  /// In zh, this message translates to:
  /// **'清空对话'**
  String get agentClearConversationTooltip;

  /// No description provided for @agentNativeConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接小艺原生智能体能力'**
  String get agentNativeConnected;

  /// No description provided for @agentLocalMode.
  ///
  /// In zh, this message translates to:
  /// **'本地知识库模式'**
  String get agentLocalMode;

  /// No description provided for @agentAiChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查模型服务'**
  String get agentAiChecking;

  /// No description provided for @agentAiConnected.
  ///
  /// In zh, this message translates to:
  /// **'大模型服务：{model}'**
  String agentAiConnected(Object model);

  /// No description provided for @agentAiRequestFailed.
  ///
  /// In zh, this message translates to:
  /// **'模型请求失败，请检查服务后重试。'**
  String get agentAiRequestFailed;

  /// No description provided for @agentAiItineraryIntro.
  ///
  /// In zh, this message translates to:
  /// **'大模型生成的{destination}行程：{title}'**
  String agentAiItineraryIntro(Object destination, Object title);

  /// No description provided for @agentAiItineraryDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'建议路线，请出行前核实地点和开放信息。'**
  String get agentAiItineraryDisclaimer;

  /// No description provided for @agentInputHint.
  ///
  /// In zh, this message translates to:
  /// **'说说你的旅行想法'**
  String get agentInputHint;

  /// No description provided for @agentSendMessage.
  ///
  /// In zh, this message translates to:
  /// **'发送消息'**
  String get agentSendMessage;

  /// No description provided for @agentPromptKyoto.
  ///
  /// In zh, this message translates to:
  /// **'规划京都4天'**
  String get agentPromptKyoto;

  /// No description provided for @agentPromptDaliPacking.
  ///
  /// In zh, this message translates to:
  /// **'大理5天要带什么'**
  String get agentPromptDaliPacking;

  /// No description provided for @agentPromptIcelandSeason.
  ///
  /// In zh, this message translates to:
  /// **'几月去冰岛好'**
  String get agentPromptIcelandSeason;

  /// No description provided for @agentPromptAutumnDestinations.
  ///
  /// In zh, this message translates to:
  /// **'推荐适合秋天的地方'**
  String get agentPromptAutumnDestinations;

  /// No description provided for @agentActionCreateTrip.
  ///
  /// In zh, this message translates to:
  /// **'生成行程'**
  String get agentActionCreateTrip;

  /// No description provided for @agentActionSaveGeneratedTrip.
  ///
  /// In zh, this message translates to:
  /// **'创建{destination}行程'**
  String agentActionSaveGeneratedTrip(Object destination);

  /// No description provided for @agentActionCreateTripForDays.
  ///
  /// In zh, this message translates to:
  /// **'生成{destination}{days}日行程（{pace}）'**
  String agentActionCreateTripForDays(
    Object destination,
    int days,
    Object pace,
  );

  /// No description provided for @agentActionCreateTripForSeason.
  ///
  /// In zh, this message translates to:
  /// **'按{destination}最佳季节生成行程'**
  String agentActionCreateTripForSeason(Object destination);

  /// No description provided for @agentActionFillPacking.
  ///
  /// In zh, this message translates to:
  /// **'将“{template}”行李清单填入“{trip}”'**
  String agentActionFillPacking(Object template, Object trip);

  /// No description provided for @agentActionGeneratePreparation.
  ///
  /// In zh, this message translates to:
  /// **'生成出发准备清单'**
  String get agentActionGeneratePreparation;

  /// No description provided for @agentActionOpenTrip.
  ///
  /// In zh, this message translates to:
  /// **'打开行程详情'**
  String get agentActionOpenTrip;

  /// No description provided for @agentActionApplyComfortablePace.
  ///
  /// In zh, this message translates to:
  /// **'按舒适节奏重新分配活动'**
  String get agentActionApplyComfortablePace;

  /// No description provided for @agentActionApplyCompactPace.
  ///
  /// In zh, this message translates to:
  /// **'按紧凑节奏重新分配活动'**
  String get agentActionApplyCompactPace;

  /// No description provided for @agentActionComfortablePace.
  ///
  /// In zh, this message translates to:
  /// **'舒适慢逛'**
  String get agentActionComfortablePace;

  /// No description provided for @agentActionCompactPace.
  ///
  /// In zh, this message translates to:
  /// **'紧凑打卡'**
  String get agentActionCompactPace;

  /// No description provided for @agentSourceLocal.
  ///
  /// In zh, this message translates to:
  /// **'本地智能体'**
  String get agentSourceLocal;

  /// No description provided for @agentSourceRemoteModel.
  ///
  /// In zh, this message translates to:
  /// **'大模型：{model}'**
  String agentSourceRemoteModel(Object model);

  /// No description provided for @agentSourceRequestError.
  ///
  /// In zh, this message translates to:
  /// **'模型请求错误'**
  String get agentSourceRequestError;

  /// No description provided for @agentSourceItineraryEngine.
  ///
  /// In zh, this message translates to:
  /// **'本地行程引擎'**
  String get agentSourceItineraryEngine;

  /// No description provided for @agentSourcePackingEngine.
  ///
  /// In zh, this message translates to:
  /// **'本地清单引擎'**
  String get agentSourcePackingEngine;

  /// No description provided for @agentSourceDestinationCatalog.
  ///
  /// In zh, this message translates to:
  /// **'目的地库'**
  String get agentSourceDestinationCatalog;

  /// No description provided for @agentSourceItineraryAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'本地行程分析'**
  String get agentSourceItineraryAnalysis;

  /// No description provided for @agentEmptyPromptReply.
  ///
  /// In zh, this message translates to:
  /// **'告诉我目的地或天数，我来帮你安排。'**
  String get agentEmptyPromptReply;

  /// No description provided for @agentPlanIntro.
  ///
  /// In zh, this message translates to:
  /// **'给你排一版{destination}{days}日行程（{pace}）：'**
  String agentPlanIntro(Object destination, int days, Object pace);

  /// No description provided for @agentPlanDay.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天：{activities}'**
  String agentPlanDay(int day, Object activities);

  /// No description provided for @agentPlanFreeActivity.
  ///
  /// In zh, this message translates to:
  /// **'自由活动'**
  String get agentPlanFreeActivity;

  /// No description provided for @agentPlanNearbyExplore.
  ///
  /// In zh, this message translates to:
  /// **'周边探索'**
  String get agentPlanNearbyExplore;

  /// No description provided for @agentPlanRelaxedWalk.
  ///
  /// In zh, this message translates to:
  /// **'自由活动 · 随心逛'**
  String get agentPlanRelaxedWalk;

  /// No description provided for @agentPlanFooter.
  ///
  /// In zh, this message translates to:
  /// **'{destination}适合{season}出行，可用下方按钮将行程保存到“我的行程”。'**
  String agentPlanFooter(Object destination, Object season);

  /// No description provided for @agentPackingIntro.
  ///
  /// In zh, this message translates to:
  /// **'给你一份“{template}”行李清单（按{target}准备）：'**
  String agentPackingIntro(Object template, Object target);

  /// No description provided for @agentUpcomingTripTarget.
  ///
  /// In zh, this message translates to:
  /// **'下一次旅行'**
  String get agentUpcomingTripTarget;

  /// No description provided for @agentPackingAlternatives.
  ///
  /// In zh, this message translates to:
  /// **'还可以试试“海岛清单”“徒步清单”或“冬季清单”。'**
  String get agentPackingAlternatives;

  /// No description provided for @agentAskDestination.
  ///
  /// In zh, this message translates to:
  /// **'想查哪个目的地？目前有：'**
  String get agentAskDestination;

  /// No description provided for @agentDestinationSeasonItem.
  ///
  /// In zh, this message translates to:
  /// **'{destination}（{season}）'**
  String agentDestinationSeasonItem(Object destination, Object season);

  /// No description provided for @agentDestinationTagItem.
  ///
  /// In zh, this message translates to:
  /// **'{destination} — {tags}'**
  String agentDestinationTagItem(Object destination, Object tags);

  /// No description provided for @agentSeasonReply.
  ///
  /// In zh, this message translates to:
  /// **'{destination}的最佳出行时间是{season}。'**
  String agentSeasonReply(Object destination, Object season);

  /// No description provided for @agentSeasonBookingTip.
  ///
  /// In zh, this message translates to:
  /// **'旺季住宿建议提前 1–2 个月预订。'**
  String get agentSeasonBookingTip;

  /// No description provided for @agentSeasonSpring.
  ///
  /// In zh, this message translates to:
  /// **'春季'**
  String get agentSeasonSpring;

  /// No description provided for @agentSeasonSummer.
  ///
  /// In zh, this message translates to:
  /// **'夏季'**
  String get agentSeasonSummer;

  /// No description provided for @agentSeasonAutumn.
  ///
  /// In zh, this message translates to:
  /// **'秋季'**
  String get agentSeasonAutumn;

  /// No description provided for @agentSeasonWinter.
  ///
  /// In zh, this message translates to:
  /// **'冬季'**
  String get agentSeasonWinter;

  /// No description provided for @agentRecommendationsRecent.
  ///
  /// In zh, this message translates to:
  /// **'这三个方向最近很合适：'**
  String get agentRecommendationsRecent;

  /// No description provided for @agentRecommendationsSeason.
  ///
  /// In zh, this message translates to:
  /// **'适合{season}出行的目的地：'**
  String agentRecommendationsSeason(Object season);

  /// No description provided for @agentRecommendationsFooter.
  ///
  /// In zh, this message translates to:
  /// **'想细看哪个目的地，告诉我名字就行。'**
  String get agentRecommendationsFooter;

  /// No description provided for @agentHelpTitle.
  ///
  /// In zh, this message translates to:
  /// **'我可以帮你：'**
  String get agentHelpTitle;

  /// No description provided for @agentHelpPlan.
  ///
  /// In zh, this message translates to:
  /// **'· 规划行程，例如“{example}”'**
  String agentHelpPlan(Object example);

  /// No description provided for @agentHelpPacking.
  ///
  /// In zh, this message translates to:
  /// **'· 准备行李，例如“{example}”'**
  String agentHelpPacking(Object example);

  /// No description provided for @agentHelpSeason.
  ///
  /// In zh, this message translates to:
  /// **'· 查询出行季节，例如“{example}”'**
  String agentHelpSeason(Object example);

  /// No description provided for @agentHelpDestinations.
  ///
  /// In zh, this message translates to:
  /// **'· 推荐目的地，例如“{example}”'**
  String agentHelpDestinations(Object example);

  /// No description provided for @agentHelpTripReview.
  ///
  /// In zh, this message translates to:
  /// **'· 检查行程冲突或调整节奏'**
  String get agentHelpTripReview;

  /// No description provided for @agentHelpDestinationList.
  ///
  /// In zh, this message translates to:
  /// **'当前目的地库：{destinations}。'**
  String agentHelpDestinationList(Object destinations);

  /// No description provided for @agentTripInsightIntro.
  ///
  /// In zh, this message translates to:
  /// **'我检查了“{trip}”的本地数据：'**
  String agentTripInsightIntro(Object trip);

  /// No description provided for @agentPackingTemplateGeneral.
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get agentPackingTemplateGeneral;

  /// No description provided for @agentPackingTemplateIsland.
  ///
  /// In zh, this message translates to:
  /// **'海岛'**
  String get agentPackingTemplateIsland;

  /// No description provided for @agentPackingTemplateCityWalk.
  ///
  /// In zh, this message translates to:
  /// **'城市漫步'**
  String get agentPackingTemplateCityWalk;

  /// No description provided for @agentPackingTemplateHiking.
  ///
  /// In zh, this message translates to:
  /// **'徒步'**
  String get agentPackingTemplateHiking;

  /// No description provided for @agentPackingTemplateWinter.
  ///
  /// In zh, this message translates to:
  /// **'冬季'**
  String get agentPackingTemplateWinter;

  /// No description provided for @memoriesTitle.
  ///
  /// In zh, this message translates to:
  /// **'旅程回顾'**
  String get memoriesTitle;

  /// No description provided for @memoriesAddMediaTooltip.
  ///
  /// In zh, this message translates to:
  /// **'添加媒体引用'**
  String get memoriesAddMediaTooltip;

  /// No description provided for @memoriesLocalStatsDescription.
  ///
  /// In zh, this message translates to:
  /// **'统计来自当前行程本地数据，媒体仅保存 URI 或平台标识。'**
  String get memoriesLocalStatsDescription;

  /// No description provided for @memoriesMediaReferences.
  ///
  /// In zh, this message translates to:
  /// **'媒体引用'**
  String get memoriesMediaReferences;

  /// No description provided for @memoriesMediaCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String memoriesMediaCount(int count);

  /// No description provided for @memoriesEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有回忆媒体'**
  String get memoriesEmptyTitle;

  /// No description provided for @memoriesEmptyDescription.
  ///
  /// In zh, this message translates to:
  /// **'可以粘贴本地图片路径或系统媒体标识，备份不会复制图片文件。'**
  String get memoriesEmptyDescription;

  /// No description provided for @memoriesDayMedia.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天媒体'**
  String memoriesDayMedia(int day);

  /// No description provided for @memoriesMediaLocation.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天 · {uri}'**
  String memoriesMediaLocation(int day, Object uri);

  /// No description provided for @memoriesStatTrip.
  ///
  /// In zh, this message translates to:
  /// **'旅程'**
  String get memoriesStatTrip;

  /// No description provided for @memoriesStatActivities.
  ///
  /// In zh, this message translates to:
  /// **'活动'**
  String get memoriesStatActivities;

  /// No description provided for @memoriesStatTodos.
  ///
  /// In zh, this message translates to:
  /// **'待办'**
  String get memoriesStatTodos;

  /// No description provided for @memoriesStatPacking.
  ///
  /// In zh, this message translates to:
  /// **'行李'**
  String get memoriesStatPacking;

  /// No description provided for @memoriesStatBookings.
  ///
  /// In zh, this message translates to:
  /// **'预订'**
  String get memoriesStatBookings;

  /// No description provided for @memoriesStatMemories.
  ///
  /// In zh, this message translates to:
  /// **'回忆'**
  String get memoriesStatMemories;

  /// No description provided for @memoriesDayCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 天'**
  String memoriesDayCount(int count);

  /// No description provided for @memoriesCompletedOfTotal.
  ///
  /// In zh, this message translates to:
  /// **'{completed}/{total}'**
  String memoriesCompletedOfTotal(Object completed, Object total);

  /// No description provided for @memoriesAddMediaTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加媒体引用'**
  String get memoriesAddMediaTitle;

  /// No description provided for @memoriesDayLabel.
  ///
  /// In zh, this message translates to:
  /// **'归属天数'**
  String get memoriesDayLabel;

  /// No description provided for @memoriesDayOption.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天'**
  String memoriesDayOption(int day);

  /// No description provided for @memoriesMediaUriLabel.
  ///
  /// In zh, this message translates to:
  /// **'本地 URI 或媒体标识'**
  String get memoriesMediaUriLabel;

  /// No description provided for @memoriesMediaUriHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 content://media/... 或 /storage/...'**
  String get memoriesMediaUriHint;

  /// No description provided for @memoriesCaptionOptional.
  ///
  /// In zh, this message translates to:
  /// **'说明（可选）'**
  String get memoriesCaptionOptional;

  /// No description provided for @memoriesMediaUriRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写媒体 URI 或标识'**
  String get memoriesMediaUriRequired;

  /// No description provided for @commonDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get commonDelete;

  /// No description provided for @commonNoActivities.
  ///
  /// In zh, this message translates to:
  /// **'暂无安排'**
  String get commonNoActivities;

  /// No description provided for @commonTripEnded.
  ///
  /// In zh, this message translates to:
  /// **'已结束'**
  String get commonTripEnded;

  /// No description provided for @commonTripOngoing.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get commonTripOngoing;

  /// No description provided for @commonTripLeavesToday.
  ///
  /// In zh, this message translates to:
  /// **'今天出发'**
  String get commonTripLeavesToday;

  /// No description provided for @commonTripLeavesTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'明天出发'**
  String get commonTripLeavesTomorrow;

  /// No description provided for @commonTripLeavesInDays.
  ///
  /// In zh, this message translates to:
  /// **'还有 {days} 天'**
  String commonTripLeavesInDays(int days);

  /// No description provided for @commonShareTripTitle.
  ///
  /// In zh, this message translates to:
  /// **'【{title}】'**
  String commonShareTripTitle(Object title);

  /// No description provided for @commonShareDestination.
  ///
  /// In zh, this message translates to:
  /// **'目的地：{destination}'**
  String commonShareDestination(Object destination);

  /// No description provided for @commonShareDates.
  ///
  /// In zh, this message translates to:
  /// **'日期：{dates}'**
  String commonShareDates(Object dates);

  /// No description provided for @commonShareMembers.
  ///
  /// In zh, this message translates to:
  /// **'同行人：{members}'**
  String commonShareMembers(Object members);

  /// No description provided for @commonShareNote.
  ///
  /// In zh, this message translates to:
  /// **'备注：{note}'**
  String commonShareNote(Object note);

  /// No description provided for @commonShareItinerary.
  ///
  /// In zh, this message translates to:
  /// **'行程安排：'**
  String get commonShareItinerary;

  /// No description provided for @tripShareShortSummary.
  ///
  /// In zh, this message translates to:
  /// **'【{title}】{destination} · {days}天\n{dates} · {activities}项安排 · 日记{journals}篇{spent}'**
  String tripShareShortSummary(
    Object title,
    Object destination,
    int days,
    Object dates,
    int activities,
    int journals,
    Object spent,
  );

  /// No description provided for @tripShareSpent.
  ///
  /// In zh, this message translates to:
  /// **' · 花费{amount}'**
  String tripShareSpent(Object amount);

  /// No description provided for @tripShareStatisticsHeading.
  ///
  /// In zh, this message translates to:
  /// **'旅程统计：'**
  String get tripShareStatisticsHeading;

  /// No description provided for @tripShareActivityProgress.
  ///
  /// In zh, this message translates to:
  /// **'活动 {done}/{total} 完成'**
  String tripShareActivityProgress(int done, int total);

  /// No description provided for @tripShareTodoProgress.
  ///
  /// In zh, this message translates to:
  /// **'待办 {done}/{total} 完成'**
  String tripShareTodoProgress(int done, int total);

  /// No description provided for @tripSharePackingProgress.
  ///
  /// In zh, this message translates to:
  /// **'行李 {done}/{total} 已准备'**
  String tripSharePackingProgress(int done, int total);

  /// No description provided for @tripShareBookingJournalMedia.
  ///
  /// In zh, this message translates to:
  /// **'预订 {bookings} 项 · 日记 {journals} 篇 · 回忆 {media} 条'**
  String tripShareBookingJournalMedia(int bookings, int journals, int media);

  /// No description provided for @tripShareExpense.
  ///
  /// In zh, this message translates to:
  /// **'花费：{amount}'**
  String tripShareExpense(Object amount);

  /// No description provided for @tripShareNoActivities.
  ///
  /// In zh, this message translates to:
  /// **'暂无安排'**
  String get tripShareNoActivities;

  /// No description provided for @tripShareJournalEntry.
  ///
  /// In zh, this message translates to:
  /// **'记忆 · {title}：{text}'**
  String tripShareJournalEntry(Object title, Object text);

  /// No description provided for @tripShareMediaEntry.
  ///
  /// In zh, this message translates to:
  /// **'媒体 · {caption}'**
  String tripShareMediaEntry(Object caption);

  /// No description provided for @tripShareQuickNote.
  ///
  /// In zh, this message translates to:
  /// **'随手记'**
  String get tripShareQuickNote;

  /// No description provided for @commonShareDay.
  ///
  /// In zh, this message translates to:
  /// **'第{day}天 {date}'**
  String commonShareDay(int day, Object date);

  /// No description provided for @expenseNoRecords.
  ///
  /// In zh, this message translates to:
  /// **'暂无记录'**
  String get expenseNoRecords;

  /// No description provided for @expenseCategoryTransport.
  ///
  /// In zh, this message translates to:
  /// **'交通'**
  String get expenseCategoryTransport;

  /// No description provided for @expenseCategoryAccommodation.
  ///
  /// In zh, this message translates to:
  /// **'住宿'**
  String get expenseCategoryAccommodation;

  /// No description provided for @expenseCategoryFood.
  ///
  /// In zh, this message translates to:
  /// **'餐饮'**
  String get expenseCategoryFood;

  /// No description provided for @expenseCategoryTicket.
  ///
  /// In zh, this message translates to:
  /// **'门票'**
  String get expenseCategoryTicket;

  /// No description provided for @expenseCategoryShopping.
  ///
  /// In zh, this message translates to:
  /// **'购物'**
  String get expenseCategoryShopping;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get expenseCategoryOther;

  /// No description provided for @expenseSelfMember.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get expenseSelfMember;

  /// No description provided for @expenseBudgetSpent.
  ///
  /// In zh, this message translates to:
  /// **'计入预算 {amount}'**
  String expenseBudgetSpent(Object amount);

  /// No description provided for @expenseEditBudget.
  ///
  /// In zh, this message translates to:
  /// **'修改预算'**
  String get expenseEditBudget;

  /// No description provided for @expenseBudgetUnset.
  ///
  /// In zh, this message translates to:
  /// **'CNY · 未设预算'**
  String get expenseBudgetUnset;

  /// No description provided for @expenseBudgetAmount.
  ///
  /// In zh, this message translates to:
  /// **'CNY 预算 {amount}'**
  String expenseBudgetAmount(Object amount);

  /// No description provided for @expenseBudgetRemaining.
  ///
  /// In zh, this message translates to:
  /// **'剩余 {amount}'**
  String expenseBudgetRemaining(Object amount);

  /// No description provided for @expenseBudgetOverrun.
  ///
  /// In zh, this message translates to:
  /// **'超支 {amount}'**
  String expenseBudgetOverrun(Object amount);

  /// No description provided for @expenseSelfPaid.
  ///
  /// In zh, this message translates to:
  /// **'我付款'**
  String get expenseSelfPaid;

  /// No description provided for @expenseOthersPaid.
  ///
  /// In zh, this message translates to:
  /// **'其他人付款'**
  String get expenseOthersPaid;

  /// No description provided for @expensePersonalShare.
  ///
  /// In zh, this message translates to:
  /// **'我消费份额'**
  String get expensePersonalShare;

  /// No description provided for @expensePersonalShareAmount.
  ///
  /// In zh, this message translates to:
  /// **'我消费份额 {currency} {amount}'**
  String expensePersonalShareAmount(Object currency, Object amount);

  /// No description provided for @expenseNotInPersonalShare.
  ///
  /// In zh, this message translates to:
  /// **'未计入我的消费份额'**
  String get expenseNotInPersonalShare;

  /// No description provided for @expenseAddEntry.
  ///
  /// In zh, this message translates to:
  /// **'记一笔'**
  String get expenseAddEntry;

  /// No description provided for @expenseAddManualRate.
  ///
  /// In zh, this message translates to:
  /// **'添加手动汇率'**
  String get expenseAddManualRate;

  /// No description provided for @expenseEmptyBudgetAndExpenses.
  ///
  /// In zh, this message translates to:
  /// **'预算尚未设置，也没有花费记录。'**
  String get expenseEmptyBudgetAndExpenses;

  /// No description provided for @expenseEmptyExpenses.
  ///
  /// In zh, this message translates to:
  /// **'还没有花费记录。'**
  String get expenseEmptyExpenses;

  /// No description provided for @expensePaymentContributors.
  ///
  /// In zh, this message translates to:
  /// **'付款明细：{summary}'**
  String expensePaymentContributors(Object summary);

  /// No description provided for @expenseEditDetails.
  ///
  /// In zh, this message translates to:
  /// **'编辑费用'**
  String get expenseEditDetails;

  /// No description provided for @expenseOutstandingTitle.
  ///
  /// In zh, this message translates to:
  /// **'待结清 AA 分摊'**
  String get expenseOutstandingTitle;

  /// No description provided for @expenseOutstandingEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无待结清分摊'**
  String get expenseOutstandingEmpty;

  /// No description provided for @expenseSettlementSuggestionsTitle.
  ///
  /// In zh, this message translates to:
  /// **'AA 分账建议（仅 CNY）'**
  String get expenseSettlementSuggestionsTitle;

  /// No description provided for @expenseManualRatesTitle.
  ///
  /// In zh, this message translates to:
  /// **'手动汇率'**
  String get expenseManualRatesTitle;

  /// No description provided for @expenseManualRateDisclaimer.
  ///
  /// In zh, this message translates to:
  /// **'仅作为你的记录，不代表实时汇率。'**
  String get expenseManualRateDisclaimer;

  /// No description provided for @expenseRateUpdated.
  ///
  /// In zh, this message translates to:
  /// **'更新于 {date}'**
  String expenseRateUpdated(Object date);

  /// No description provided for @expenseDeleteRate.
  ///
  /// In zh, this message translates to:
  /// **'删除汇率'**
  String get expenseDeleteRate;

  /// No description provided for @expenseMyCategoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'我的消费分类'**
  String get expenseMyCategoryTitle;

  /// No description provided for @expenseMyCategoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无我的消费'**
  String get expenseMyCategoryEmpty;

  /// No description provided for @expenseAllCategoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'全部费用分类'**
  String get expenseAllCategoryTitle;

  /// No description provided for @expenseFormInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请填写项目名称和大于 0 的金额'**
  String get expenseFormInvalid;

  /// No description provided for @expenseTitleLabel.
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get expenseTitleLabel;

  /// No description provided for @expenseTitleExample.
  ///
  /// In zh, this message translates to:
  /// **'例如：晚餐'**
  String get expenseTitleExample;

  /// No description provided for @expenseAmountYuanLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额（元）'**
  String get expenseAmountYuanLabel;

  /// No description provided for @expensePayerLabel.
  ///
  /// In zh, this message translates to:
  /// **'付款人'**
  String get expensePayerLabel;

  /// No description provided for @expenseParticipantsLabel.
  ///
  /// In zh, this message translates to:
  /// **'参与分摊的人'**
  String get expenseParticipantsLabel;

  /// No description provided for @expenseUnallocatedPayerHint.
  ///
  /// In zh, this message translates to:
  /// **'未配置参与人时，这笔费用只记在付款人名下。'**
  String get expenseUnallocatedPayerHint;

  /// No description provided for @expenseBudgetInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入大于 0 的预算金额'**
  String get expenseBudgetInvalid;

  /// No description provided for @expenseBudgetAmountCnyLabel.
  ///
  /// In zh, this message translates to:
  /// **'预算金额（CNY）'**
  String get expenseBudgetAmountCnyLabel;

  /// No description provided for @expenseClearBudget.
  ///
  /// In zh, this message translates to:
  /// **'清除预算'**
  String get expenseClearBudget;

  /// No description provided for @expenseBaseCurrency.
  ///
  /// In zh, this message translates to:
  /// **'基准币种'**
  String get expenseBaseCurrency;

  /// No description provided for @expenseQuoteCurrency.
  ///
  /// In zh, this message translates to:
  /// **'目标币种'**
  String get expenseQuoteCurrency;

  /// No description provided for @expenseRateLabel.
  ///
  /// In zh, this message translates to:
  /// **'汇率'**
  String get expenseRateLabel;

  /// No description provided for @expenseRateInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请填写不同币种和大于 0 的汇率'**
  String get expenseRateInvalid;

  /// No description provided for @expenseCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get expenseCancel;

  /// No description provided for @expenseSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get expenseSave;

  /// No description provided for @expenseDetailTitle.
  ///
  /// In zh, this message translates to:
  /// **'费用详情'**
  String get expenseDetailTitle;

  /// No description provided for @expenseUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'找不到这笔费用'**
  String get expenseUnavailable;

  /// No description provided for @expenseAmountLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额'**
  String get expenseAmountLabel;

  /// No description provided for @expenseCategoryLabel.
  ///
  /// In zh, this message translates to:
  /// **'类别'**
  String get expenseCategoryLabel;

  /// No description provided for @expensePaymentDetailsTitle.
  ///
  /// In zh, this message translates to:
  /// **'付款明细'**
  String get expensePaymentDetailsTitle;

  /// No description provided for @expensePaymentFullAmount.
  ///
  /// In zh, this message translates to:
  /// **'全额 {amount}'**
  String expensePaymentFullAmount(Object amount);

  /// No description provided for @expensePaymentTotalProgress.
  ///
  /// In zh, this message translates to:
  /// **'已付 {paid} / 总额 {total}'**
  String expensePaymentTotalProgress(Object paid, Object total);

  /// No description provided for @expenseAddPayer.
  ///
  /// In zh, this message translates to:
  /// **'添加付款人'**
  String get expenseAddPayer;

  /// No description provided for @expenseRemovePayer.
  ///
  /// In zh, this message translates to:
  /// **'移除付款人'**
  String get expenseRemovePayer;

  /// No description provided for @expensePaymentMemberLabel.
  ///
  /// In zh, this message translates to:
  /// **'付款人'**
  String get expensePaymentMemberLabel;

  /// No description provided for @expensePaymentAmountLabel.
  ///
  /// In zh, this message translates to:
  /// **'金额'**
  String get expensePaymentAmountLabel;

  /// No description provided for @expensePaymentTotalMismatch.
  ///
  /// In zh, this message translates to:
  /// **'付款金额合计必须与费用总额一致'**
  String get expensePaymentTotalMismatch;

  /// No description provided for @expensePaymentInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入大于 0 的有效付款金额'**
  String get expensePaymentInvalid;

  /// No description provided for @expensePaymentDuplicateMember.
  ///
  /// In zh, this message translates to:
  /// **'付款人不能重复'**
  String get expensePaymentDuplicateMember;

  /// No description provided for @expenseMultiPayerRequiresAllocation.
  ///
  /// In zh, this message translates to:
  /// **'多人付款时，请至少选择一位分摊参与人'**
  String get expenseMultiPayerRequiresAllocation;

  /// No description provided for @expenseAllocationsTitle.
  ///
  /// In zh, this message translates to:
  /// **'参与分摊的人'**
  String get expenseAllocationsTitle;

  /// No description provided for @expenseSettlementTitle.
  ///
  /// In zh, this message translates to:
  /// **'分摊与结清'**
  String get expenseSettlementTitle;

  /// No description provided for @expenseAllocationChangedHint.
  ///
  /// In zh, this message translates to:
  /// **'保存金额或分摊成员后，结清状态会按新份额重新计算。'**
  String get expenseAllocationChangedHint;

  /// No description provided for @expenseUnallocated.
  ///
  /// In zh, this message translates to:
  /// **'未设置分摊'**
  String get expenseUnallocated;

  /// No description provided for @expenseAllocationPreviewHint.
  ///
  /// In zh, this message translates to:
  /// **'填写有效金额后可预览分摊'**
  String get expenseAllocationPreviewHint;

  /// No description provided for @expenseTransactionDetailsTitle.
  ///
  /// In zh, this message translates to:
  /// **'交易资料'**
  String get expenseTransactionDetailsTitle;

  /// No description provided for @expenseTransactionTimeLabel.
  ///
  /// In zh, this message translates to:
  /// **'交易时间'**
  String get expenseTransactionTimeLabel;

  /// No description provided for @expenseTransactionTimeUnset.
  ///
  /// In zh, this message translates to:
  /// **'未填写'**
  String get expenseTransactionTimeUnset;

  /// No description provided for @expenseClearTransactionTime.
  ///
  /// In zh, this message translates to:
  /// **'清除交易时间'**
  String get expenseClearTransactionTime;

  /// No description provided for @expenseChooseTransactionTime.
  ///
  /// In zh, this message translates to:
  /// **'选择交易时间'**
  String get expenseChooseTransactionTime;

  /// No description provided for @expenseTransactionNumberLabel.
  ///
  /// In zh, this message translates to:
  /// **'交易单号'**
  String get expenseTransactionNumberLabel;

  /// No description provided for @expenseMerchantOrderNumberLabel.
  ///
  /// In zh, this message translates to:
  /// **'商户单号'**
  String get expenseMerchantOrderNumberLabel;

  /// No description provided for @expenseReceiptPhotoLabel.
  ///
  /// In zh, this message translates to:
  /// **'凭证照片'**
  String get expenseReceiptPhotoLabel;

  /// No description provided for @expenseAddReceiptPhoto.
  ///
  /// In zh, this message translates to:
  /// **'添加照片'**
  String get expenseAddReceiptPhoto;

  /// No description provided for @expenseReplaceReceiptPhoto.
  ///
  /// In zh, this message translates to:
  /// **'替换凭证照片'**
  String get expenseReplaceReceiptPhoto;

  /// No description provided for @expenseRemoveReceiptPhoto.
  ///
  /// In zh, this message translates to:
  /// **'移除凭证照片'**
  String get expenseRemoveReceiptPhoto;

  /// No description provided for @expenseSaveBeforeSettle.
  ///
  /// In zh, this message translates to:
  /// **'保存金额或分摊成员后，再更新结清状态'**
  String get expenseSaveBeforeSettle;

  /// No description provided for @expenseSaveReceiptFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先保存凭证图片，再更新结清状态'**
  String get expenseSaveReceiptFirst;

  /// No description provided for @expenseSaveValidation.
  ///
  /// In zh, this message translates to:
  /// **'请填写有效项目、金额和付款人'**
  String get expenseSaveValidation;

  /// No description provided for @tripDetailMissingTitle.
  ///
  /// In zh, this message translates to:
  /// **'行程不存在'**
  String get tripDetailMissingTitle;

  /// No description provided for @tripDetailMissingMessage.
  ///
  /// In zh, this message translates to:
  /// **'这条行程可能已被删除。'**
  String get tripDetailMissingMessage;

  /// No description provided for @tripDetailShareTrip.
  ///
  /// In zh, this message translates to:
  /// **'分享行程'**
  String get tripDetailShareTrip;

  /// No description provided for @tripDetailEditTrip.
  ///
  /// In zh, this message translates to:
  /// **'编辑行程'**
  String get tripDetailEditTrip;

  /// No description provided for @tripDetailDeleteTrip.
  ///
  /// In zh, this message translates to:
  /// **'删除行程'**
  String get tripDetailDeleteTrip;

  /// No description provided for @tripDetailDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将「{title}」移入回收站？之后可在我的页面恢复。'**
  String tripDetailDeleteConfirm(Object title);

  /// No description provided for @tripDetailTabItinerary.
  ///
  /// In zh, this message translates to:
  /// **'行程单'**
  String get tripDetailTabItinerary;

  /// No description provided for @tripDetailTabBookings.
  ///
  /// In zh, this message translates to:
  /// **'预订'**
  String get tripDetailTabBookings;

  /// No description provided for @tripDetailTabTodos.
  ///
  /// In zh, this message translates to:
  /// **'待办'**
  String get tripDetailTabTodos;

  /// No description provided for @tripDetailTabPacking.
  ///
  /// In zh, this message translates to:
  /// **'行李'**
  String get tripDetailTabPacking;

  /// No description provided for @tripDetailTabBudget.
  ///
  /// In zh, this message translates to:
  /// **'预算'**
  String get tripDetailTabBudget;

  /// No description provided for @tripDetailTabJournal.
  ///
  /// In zh, this message translates to:
  /// **'日记'**
  String get tripDetailTabJournal;

  /// No description provided for @tripDetailTabPreparation.
  ///
  /// In zh, this message translates to:
  /// **'准备'**
  String get tripDetailTabPreparation;

  /// No description provided for @tripDetailTabDocuments.
  ///
  /// In zh, this message translates to:
  /// **'资料'**
  String get tripDetailTabDocuments;

  /// No description provided for @tripDetailTabMemories.
  ///
  /// In zh, this message translates to:
  /// **'回忆'**
  String get tripDetailTabMemories;

  /// No description provided for @tripDetailShareShortTitle.
  ///
  /// In zh, this message translates to:
  /// **'短摘要'**
  String get tripDetailShareShortTitle;

  /// No description provided for @tripDetailShareShortSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'适合聊天窗口快速分享'**
  String get tripDetailShareShortSubtitle;

  /// No description provided for @tripDetailShareFullTitle.
  ///
  /// In zh, this message translates to:
  /// **'完整文本'**
  String get tripDetailShareFullTitle;

  /// No description provided for @tripDetailShareFullSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'包含每日安排、统计和回忆文字'**
  String get tripDetailShareFullSubtitle;

  /// No description provided for @tripDetailShareBundleTitle.
  ///
  /// In zh, this message translates to:
  /// **'安全分享包'**
  String get tripDetailShareBundleTitle;

  /// No description provided for @tripDetailShareBundleSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'JSON 格式，默认不包含证件和紧急联系人'**
  String get tripDetailShareBundleSubtitle;

  /// No description provided for @tripDetailShareOpened.
  ///
  /// In zh, this message translates to:
  /// **'已打开系统分享面板'**
  String get tripDetailShareOpened;

  /// No description provided for @tripDetailContentCopied.
  ///
  /// In zh, this message translates to:
  /// **'内容已复制'**
  String get tripDetailContentCopied;

  /// No description provided for @tripDetailNoTimeConflicts.
  ///
  /// In zh, this message translates to:
  /// **'时间安排没有发现重叠'**
  String get tripDetailNoTimeConflicts;

  /// No description provided for @tripDetailNoTimeConflictsDetail.
  ///
  /// In zh, this message translates to:
  /// **'已按同一天内的 HH:mm 时间检查相邻活动。'**
  String get tripDetailNoTimeConflictsDetail;

  /// No description provided for @tripDetailTimeConflictCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 处时间冲突'**
  String tripDetailTimeConflictCount(int count);

  /// No description provided for @tripDetailTimeOverlap.
  ///
  /// In zh, this message translates to:
  /// **'「{first}」与「{second}」时间重叠'**
  String tripDetailTimeOverlap(Object first, Object second);

  /// No description provided for @tripDetailBudgetExceeded.
  ///
  /// In zh, this message translates to:
  /// **'预算已超出'**
  String get tripDetailBudgetExceeded;

  /// No description provided for @tripDetailBudgetExceededDetail.
  ///
  /// In zh, this message translates to:
  /// **'CNY 已记录 {spent}，预算为 {budget}。其他币种未换算。'**
  String tripDetailBudgetExceededDetail(Object spent, Object budget);

  /// No description provided for @tripDetailBudgetNearLimit.
  ///
  /// In zh, this message translates to:
  /// **'预算接近上限'**
  String get tripDetailBudgetNearLimit;

  /// No description provided for @tripDetailBudgetNearLimitDetail.
  ///
  /// In zh, this message translates to:
  /// **'CNY 已使用 {percent}%，建议为交通和返程保留余量。'**
  String tripDetailBudgetNearLimitDetail(int percent);

  /// No description provided for @tripDetailUnpackedItems.
  ///
  /// In zh, this message translates to:
  /// **'还有 {count} 件行李未确认'**
  String tripDetailUnpackedItems(int count);

  /// No description provided for @tripDetailUnpackedItemsDetail.
  ///
  /// In zh, this message translates to:
  /// **'出发前逐项勾选，能减少遗漏证件和常用物品的风险。'**
  String get tripDetailUnpackedItemsDetail;

  /// No description provided for @tripDetailUnfinishedPreparation.
  ///
  /// In zh, this message translates to:
  /// **'有 {count} 项出发准备未完成'**
  String tripDetailUnfinishedPreparation(int count);

  /// No description provided for @tripDetailUnfinishedPreparationDetail.
  ///
  /// In zh, this message translates to:
  /// **'优先处理截止日期更近的证件、签证、保险和支付事项。'**
  String get tripDetailUnfinishedPreparationDetail;

  /// No description provided for @tripDetailBusyDay.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天安排较满'**
  String tripDetailBusyDay(int day);

  /// No description provided for @tripDetailBusyDayDetail.
  ///
  /// In zh, this message translates to:
  /// **'当天有 {count} 项活动，可考虑舒适节奏，把部分活动分散到有空档的日期。'**
  String tripDetailBusyDayDetail(int count);

  /// No description provided for @tripDetailFlexibleItinerary.
  ///
  /// In zh, this message translates to:
  /// **'行程留有弹性'**
  String get tripDetailFlexibleItinerary;

  /// No description provided for @tripDetailFlexibleItineraryDetail.
  ///
  /// In zh, this message translates to:
  /// **'每天安排不超过 2 项，可以保留临时探索和休息时间。'**
  String get tripDetailFlexibleItineraryDetail;

  /// No description provided for @tripDetailInsightUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'提示暂不可用'**
  String get tripDetailInsightUnavailable;

  /// No description provided for @tripDetailInsightUnavailableDetail.
  ///
  /// In zh, this message translates to:
  /// **'当前无法生成这条行程提示。'**
  String get tripDetailInsightUnavailableDetail;

  /// No description provided for @tripDetailAddPreparation.
  ///
  /// In zh, this message translates to:
  /// **'添加准备事项'**
  String get tripDetailAddPreparation;

  /// No description provided for @tripDetailPreparationChecklist.
  ///
  /// In zh, this message translates to:
  /// **'出发准备清单'**
  String get tripDetailPreparationChecklist;

  /// No description provided for @tripDetailPreparationProgress.
  ///
  /// In zh, this message translates to:
  /// **'已完成 {done} / {total} 项'**
  String tripDetailPreparationProgress(int done, int total);

  /// No description provided for @tripDetailPreparationIntro.
  ///
  /// In zh, this message translates to:
  /// **'把证件、签证、保险和出发检查集中在这里。'**
  String get tripDetailPreparationIntro;

  /// No description provided for @tripDetailGenerateDefaultChecklist.
  ///
  /// In zh, this message translates to:
  /// **'生成基础清单'**
  String get tripDetailGenerateDefaultChecklist;

  /// No description provided for @tripDetailTaskName.
  ///
  /// In zh, this message translates to:
  /// **'事项名称'**
  String get tripDetailTaskName;

  /// No description provided for @tripDetailTaskNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：确认护照有效期'**
  String get tripDetailTaskNameHint;

  /// No description provided for @tripDetailTaskType.
  ///
  /// In zh, this message translates to:
  /// **'事项类型'**
  String get tripDetailTaskType;

  /// No description provided for @tripDetailDueDate.
  ///
  /// In zh, this message translates to:
  /// **'截止日期'**
  String get tripDetailDueDate;

  /// No description provided for @tripDetailOptionalNote.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get tripDetailOptionalNote;

  /// No description provided for @tripDetailTaskNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写事项名称'**
  String get tripDetailTaskNameRequired;

  /// No description provided for @tripDetailMilestoneDue.
  ///
  /// In zh, this message translates to:
  /// **'{kind} · 截止 {date}'**
  String tripDetailMilestoneDue(Object kind, Object date);

  /// No description provided for @tripDetailMilestoneDocument.
  ///
  /// In zh, this message translates to:
  /// **'证件'**
  String get tripDetailMilestoneDocument;

  /// No description provided for @tripDetailMilestoneVisa.
  ///
  /// In zh, this message translates to:
  /// **'签证'**
  String get tripDetailMilestoneVisa;

  /// No description provided for @tripDetailMilestoneInsurance.
  ///
  /// In zh, this message translates to:
  /// **'保险'**
  String get tripDetailMilestoneInsurance;

  /// No description provided for @tripDetailMilestonePayment.
  ///
  /// In zh, this message translates to:
  /// **'支付'**
  String get tripDetailMilestonePayment;

  /// No description provided for @tripDetailMilestoneDeparture.
  ///
  /// In zh, this message translates to:
  /// **'出发'**
  String get tripDetailMilestoneDeparture;

  /// No description provided for @tripDetailMilestoneCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get tripDetailMilestoneCustom;

  /// No description provided for @tripDetailOverdue.
  ///
  /// In zh, this message translates to:
  /// **'已逾期'**
  String get tripDetailOverdue;

  /// No description provided for @tripDetailDocumentsAndInsurance.
  ///
  /// In zh, this message translates to:
  /// **'证件与保险'**
  String get tripDetailDocumentsAndInsurance;

  /// No description provided for @tripDetailAddDocument.
  ///
  /// In zh, this message translates to:
  /// **'添加资料'**
  String get tripDetailAddDocument;

  /// No description provided for @tripDetailSensitiveInfoPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'资料只保存在本地，分享短文本不会包含这些内容。'**
  String get tripDetailSensitiveInfoPrivacy;

  /// No description provided for @tripDetailNoSensitiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'还没有敏感资料'**
  String get tripDetailNoSensitiveInfo;

  /// No description provided for @tripDetailSensitiveInfoHint.
  ///
  /// In zh, this message translates to:
  /// **'可记录护照、签证、保险单号和有效期。'**
  String get tripDetailSensitiveInfoHint;

  /// No description provided for @tripDetailDocumentExpires.
  ///
  /// In zh, this message translates to:
  /// **'有效期 {date}'**
  String tripDetailDocumentExpires(Object date);

  /// No description provided for @tripDetailHideSensitiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'隐藏内容'**
  String get tripDetailHideSensitiveInfo;

  /// No description provided for @tripDetailShowSensitiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'显示内容'**
  String get tripDetailShowSensitiveInfo;

  /// No description provided for @tripDetailEmergencyContacts.
  ///
  /// In zh, this message translates to:
  /// **'紧急联系人'**
  String get tripDetailEmergencyContacts;

  /// No description provided for @tripDetailAddContact.
  ///
  /// In zh, this message translates to:
  /// **'添加联系人'**
  String get tripDetailAddContact;

  /// No description provided for @tripDetailNoEmergencyContacts.
  ///
  /// In zh, this message translates to:
  /// **'还没有紧急联系人'**
  String get tripDetailNoEmergencyContacts;

  /// No description provided for @tripDetailEmergencyContactsHint.
  ///
  /// In zh, this message translates to:
  /// **'建议添加家人、领队或保险救援电话。'**
  String get tripDetailEmergencyContactsHint;

  /// No description provided for @tripDetailAddSensitiveInfo.
  ///
  /// In zh, this message translates to:
  /// **'添加敏感资料'**
  String get tripDetailAddSensitiveInfo;

  /// No description provided for @tripDetailDocumentType.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get tripDetailDocumentType;

  /// No description provided for @tripDetailPassport.
  ///
  /// In zh, this message translates to:
  /// **'护照'**
  String get tripDetailPassport;

  /// No description provided for @tripDetailDocumentName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get tripDetailDocumentName;

  /// No description provided for @tripDetailDocumentNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：我的护照'**
  String get tripDetailDocumentNameHint;

  /// No description provided for @tripDetailDocumentNumber.
  ///
  /// In zh, this message translates to:
  /// **'号码/保单号'**
  String get tripDetailDocumentNumber;

  /// No description provided for @tripDetailOptionalExpiry.
  ///
  /// In zh, this message translates to:
  /// **'有效期（可选）'**
  String get tripDetailOptionalExpiry;

  /// No description provided for @tripDetailNotSet.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get tripDetailNotSet;

  /// No description provided for @tripDetailDocumentRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写名称和号码'**
  String get tripDetailDocumentRequired;

  /// No description provided for @tripDetailAddEmergencyContact.
  ///
  /// In zh, this message translates to:
  /// **'添加紧急联系人'**
  String get tripDetailAddEmergencyContact;

  /// No description provided for @tripDetailContactName.
  ///
  /// In zh, this message translates to:
  /// **'姓名'**
  String get tripDetailContactName;

  /// No description provided for @tripDetailContactRelationship.
  ///
  /// In zh, this message translates to:
  /// **'关系'**
  String get tripDetailContactRelationship;

  /// No description provided for @tripDetailContactRelationshipHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：家人/领队'**
  String get tripDetailContactRelationshipHint;

  /// No description provided for @tripDetailContactPhone.
  ///
  /// In zh, this message translates to:
  /// **'电话'**
  String get tripDetailContactPhone;

  /// No description provided for @tripDetailContactRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写姓名和电话'**
  String get tripDetailContactRequired;

  /// No description provided for @tripDetailContactDefault.
  ///
  /// In zh, this message translates to:
  /// **'联系人'**
  String get tripDetailContactDefault;

  /// No description provided for @tripDetailPreview.
  ///
  /// In zh, this message translates to:
  /// **'预览'**
  String get tripDetailPreview;

  /// No description provided for @tripDetailEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get tripDetailEdit;

  /// No description provided for @tripDetailEmptyItinerary.
  ///
  /// In zh, this message translates to:
  /// **'还没有安排，点每天的“添加”开始规划吧。'**
  String get tripDetailEmptyItinerary;

  /// No description provided for @tripDetailSmartChecks.
  ///
  /// In zh, this message translates to:
  /// **'智能检查'**
  String get tripDetailSmartChecks;

  /// No description provided for @tripDetailLocalDataOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅基于本地数据'**
  String get tripDetailLocalDataOnly;

  /// No description provided for @tripDetailGeneratePreparationList.
  ///
  /// In zh, this message translates to:
  /// **'生成准备清单'**
  String get tripDetailGeneratePreparationList;

  /// No description provided for @tripDetailAdjustPace.
  ///
  /// In zh, this message translates to:
  /// **'调整为舒适节奏'**
  String get tripDetailAdjustPace;

  /// No description provided for @tripDetailDayHeader.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天 · {date}'**
  String tripDetailDayHeader(int day, Object date);

  /// No description provided for @tripDetailEditDayRoute.
  ///
  /// In zh, this message translates to:
  /// **'编辑当天路线'**
  String get tripDetailEditDayRoute;

  /// No description provided for @tripDetailSwapDayRoute.
  ///
  /// In zh, this message translates to:
  /// **'对调当天路线'**
  String get tripDetailSwapDayRoute;

  /// No description provided for @tripDetailSwapRouteWithDay.
  ///
  /// In zh, this message translates to:
  /// **'与第 {day} 天对调路线'**
  String tripDetailSwapRouteWithDay(int day);

  /// No description provided for @tripDetailDepartureTime.
  ///
  /// In zh, this message translates to:
  /// **'{time} 出发'**
  String tripDetailDepartureTime(Object time);

  /// No description provided for @tripDetailArrivalTime.
  ///
  /// In zh, this message translates to:
  /// **'{time} 到达'**
  String tripDetailArrivalTime(Object time);

  /// No description provided for @tripDetailMoveToAnotherDay.
  ///
  /// In zh, this message translates to:
  /// **'移动到其他天'**
  String get tripDetailMoveToAnotherDay;

  /// No description provided for @tripDetailMoveActivityToDay.
  ///
  /// In zh, this message translates to:
  /// **'移动到第 {day} 天'**
  String tripDetailMoveActivityToDay(int day);

  /// No description provided for @tripDetailTicketPrice.
  ///
  /// In zh, this message translates to:
  /// **'票价 {price}'**
  String tripDetailTicketPrice(Object price);

  /// No description provided for @tripDetailTicketValidity.
  ///
  /// In zh, this message translates to:
  /// **'有效期 {start} 至 {end}'**
  String tripDetailTicketValidity(Object start, Object end);

  /// No description provided for @tripDetailUnlimited.
  ///
  /// In zh, this message translates to:
  /// **'不限'**
  String get tripDetailUnlimited;

  /// No description provided for @tripDetailAddActivityTitle.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天 · 新增安排'**
  String tripDetailAddActivityTitle(int day);

  /// No description provided for @tripDetailActivityContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get tripDetailActivityContent;

  /// No description provided for @tripDetailActivityContentHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：清水寺 / 午餐 / 机场大巴'**
  String get tripDetailActivityContentHint;

  /// No description provided for @tripDetailActivityTimeHint.
  ///
  /// In zh, this message translates to:
  /// **'上午 / 14:00'**
  String get tripDetailActivityTimeHint;

  /// No description provided for @tripDetailActivityNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'预约号 / 开门时间 / 想吃的东西'**
  String get tripDetailActivityNoteHint;

  /// No description provided for @tripDetailActivityRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写安排内容'**
  String get tripDetailActivityRequired;

  /// No description provided for @tripDetailBookingFlight.
  ///
  /// In zh, this message translates to:
  /// **'机票'**
  String get tripDetailBookingFlight;

  /// No description provided for @tripDetailBookingHotel.
  ///
  /// In zh, this message translates to:
  /// **'酒店'**
  String get tripDetailBookingHotel;

  /// No description provided for @tripDetailBookingTrain.
  ///
  /// In zh, this message translates to:
  /// **'车票'**
  String get tripDetailBookingTrain;

  /// No description provided for @tripDetailBookingOther.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get tripDetailBookingOther;

  /// No description provided for @tripDetailAddBooking.
  ///
  /// In zh, this message translates to:
  /// **'添加预订'**
  String get tripDetailAddBooking;

  /// No description provided for @tripDetailBookingEmpty.
  ///
  /// In zh, this message translates to:
  /// **'把机票、酒店、车票的确认号记在这里，出发前一目了然。'**
  String get tripDetailBookingEmpty;

  /// No description provided for @tripDetailBookingConfirmationNo.
  ///
  /// In zh, this message translates to:
  /// **'确认号 {confirmationNo}'**
  String tripDetailBookingConfirmationNo(Object confirmationNo);

  /// No description provided for @tripDetailBookingDateRange.
  ///
  /// In zh, this message translates to:
  /// **'{start} 至 {end}'**
  String tripDetailBookingDateRange(Object start, Object end);

  /// No description provided for @tripDetailBookingStartDate.
  ///
  /// In zh, this message translates to:
  /// **'日期 {date}'**
  String tripDetailBookingStartDate(Object date);

  /// No description provided for @tripDetailBookingTitle.
  ///
  /// In zh, this message translates to:
  /// **'标题'**
  String get tripDetailBookingTitle;

  /// No description provided for @tripDetailBookingTitleHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：MU5137 浦东-大阪'**
  String get tripDetailBookingTitleHint;

  /// No description provided for @tripDetailBookingProviderOptional.
  ///
  /// In zh, this message translates to:
  /// **'航司/平台（可选）'**
  String get tripDetailBookingProviderOptional;

  /// No description provided for @tripDetailBookingProviderHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：东航 / 携程'**
  String get tripDetailBookingProviderHint;

  /// No description provided for @tripDetailBookingConfirmationOptional.
  ///
  /// In zh, this message translates to:
  /// **'确认号（可选）'**
  String get tripDetailBookingConfirmationOptional;

  /// No description provided for @tripDetailBookingConfirmationHint.
  ///
  /// In zh, this message translates to:
  /// **'PNR / 订单号'**
  String get tripDetailBookingConfirmationHint;

  /// No description provided for @tripDetailSelectDate.
  ///
  /// In zh, this message translates to:
  /// **'选择日期'**
  String get tripDetailSelectDate;

  /// No description provided for @tripDetailEndDateOptional.
  ///
  /// In zh, this message translates to:
  /// **'结束日期（可选）'**
  String get tripDetailEndDateOptional;

  /// No description provided for @tripDetailNoteOptional.
  ///
  /// In zh, this message translates to:
  /// **'备注（可选）'**
  String get tripDetailNoteOptional;

  /// No description provided for @tripDetailBookingNoteHint.
  ///
  /// In zh, this message translates to:
  /// **'值机柜台 / 入住时间'**
  String get tripDetailBookingNoteHint;

  /// No description provided for @tripDetailBookingTitleRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写标题'**
  String get tripDetailBookingTitleRequired;

  /// No description provided for @tripDetailAddTodo.
  ///
  /// In zh, this message translates to:
  /// **'添加待办'**
  String get tripDetailAddTodo;

  /// No description provided for @tripDetailTodoHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：预订酒店'**
  String get tripDetailTodoHint;

  /// No description provided for @tripDetailTodoEmpty.
  ///
  /// In zh, this message translates to:
  /// **'没有待办事项，出行前把机票、酒店、签证都记在这里。'**
  String get tripDetailTodoEmpty;

  /// No description provided for @tripDetailChoosePackingTemplate.
  ///
  /// In zh, this message translates to:
  /// **'选择清单模板'**
  String get tripDetailChoosePackingTemplate;

  /// No description provided for @tripDetailPackingTemplateGeneral.
  ///
  /// In zh, this message translates to:
  /// **'通用'**
  String get tripDetailPackingTemplateGeneral;

  /// No description provided for @tripDetailPackingTemplateIsland.
  ///
  /// In zh, this message translates to:
  /// **'海岛'**
  String get tripDetailPackingTemplateIsland;

  /// No description provided for @tripDetailPackingTemplateCityWalk.
  ///
  /// In zh, this message translates to:
  /// **'城市漫步'**
  String get tripDetailPackingTemplateCityWalk;

  /// No description provided for @tripDetailPackingTemplateHiking.
  ///
  /// In zh, this message translates to:
  /// **'徒步'**
  String get tripDetailPackingTemplateHiking;

  /// No description provided for @tripDetailPackingTemplateWinter.
  ///
  /// In zh, this message translates to:
  /// **'冬季'**
  String get tripDetailPackingTemplateWinter;

  /// No description provided for @tripDetailGeneratePackingTemplate.
  ///
  /// In zh, this message translates to:
  /// **'按模板生成'**
  String get tripDetailGeneratePackingTemplate;

  /// No description provided for @tripDetailAddPackingItem.
  ///
  /// In zh, this message translates to:
  /// **'添加行李'**
  String get tripDetailAddPackingItem;

  /// No description provided for @tripDetailPackingItemHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：泳衣'**
  String get tripDetailPackingItemHint;

  /// No description provided for @tripDetailPackingProgress.
  ///
  /// In zh, this message translates to:
  /// **'已备 {done} / {total} 件'**
  String tripDetailPackingProgress(int done, int total);

  /// No description provided for @tripDetailPackingEmpty.
  ///
  /// In zh, this message translates to:
  /// **'行李清单是空的，先按模板生成或手动添加。'**
  String get tripDetailPackingEmpty;

  /// No description provided for @tripDetailPackingDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除行李'**
  String get tripDetailPackingDeleteTitle;

  /// No description provided for @tripDetailPackingDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」吗？'**
  String tripDetailPackingDeleteConfirm(Object name);

  /// No description provided for @tripDetailWriteJournal.
  ///
  /// In zh, this message translates to:
  /// **'写一篇'**
  String get tripDetailWriteJournal;

  /// No description provided for @tripDetailJournalEmpty.
  ///
  /// In zh, this message translates to:
  /// **'旅行中随手记两笔，回来就是一本回忆录。'**
  String get tripDetailJournalEmpty;

  /// No description provided for @tripDetailJournalTitleOptional.
  ///
  /// In zh, this message translates to:
  /// **'标题（可选）'**
  String get tripDetailJournalTitleOptional;

  /// No description provided for @tripDetailJournalTitleHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：岚山的一碗抹茶'**
  String get tripDetailJournalTitleHint;

  /// No description provided for @tripDetailJournalBody.
  ///
  /// In zh, this message translates to:
  /// **'正文'**
  String get tripDetailJournalBody;

  /// No description provided for @tripDetailJournalBodyHint.
  ///
  /// In zh, this message translates to:
  /// **'今天发生了什么值得记住的事？'**
  String get tripDetailJournalBodyHint;

  /// No description provided for @tripDetailJournalBodyRequired.
  ///
  /// In zh, this message translates to:
  /// **'写点什么再保存吧'**
  String get tripDetailJournalBodyRequired;

  /// No description provided for @tripDetailMoodOkay.
  ///
  /// In zh, this message translates to:
  /// **'😐 一般'**
  String get tripDetailMoodOkay;

  /// No description provided for @tripDetailMoodFine.
  ///
  /// In zh, this message translates to:
  /// **'🙂 还行'**
  String get tripDetailMoodFine;

  /// No description provided for @tripDetailMoodHappy.
  ///
  /// In zh, this message translates to:
  /// **'😄 开心'**
  String get tripDetailMoodHappy;

  /// No description provided for @tripDetailMoodSurprised.
  ///
  /// In zh, this message translates to:
  /// **'🤩 惊喜'**
  String get tripDetailMoodSurprised;

  /// No description provided for @tripDetailMoodUnforgettable.
  ///
  /// In zh, this message translates to:
  /// **'🥹 难忘'**
  String get tripDetailMoodUnforgettable;

  /// No description provided for @routeReservationRequired.
  ///
  /// In zh, this message translates to:
  /// **'需要提前预约'**
  String get routeReservationRequired;

  /// No description provided for @routeReservationAdvanceDays.
  ///
  /// In zh, this message translates to:
  /// **'提前预约天数'**
  String get routeReservationAdvanceDays;

  /// No description provided for @routeReservationAdvanceDaysInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入 1 至 365 的整数天数'**
  String get routeReservationAdvanceDaysInvalid;

  /// No description provided for @tripReservationsTabTitle.
  ///
  /// In zh, this message translates to:
  /// **'门票预约'**
  String get tripReservationsTabTitle;

  /// No description provided for @tripReservationsEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'暂无需要预约的门票'**
  String get tripReservationsEmptyTitle;

  /// No description provided for @tripReservationsEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'行程中设置了预约要求的景点会显示在这里。'**
  String get tripReservationsEmptyMessage;

  /// No description provided for @tripReservationsDay.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天 · {date}'**
  String tripReservationsDay(int day, Object date);

  /// No description provided for @tripReservationsVisitDate.
  ///
  /// In zh, this message translates to:
  /// **'游玩日期：{date}'**
  String tripReservationsVisitDate(Object date);

  /// No description provided for @tripReservationsDeadline.
  ///
  /// In zh, this message translates to:
  /// **'最晚预约：{date}'**
  String tripReservationsDeadline(Object date);

  /// No description provided for @tripReservationsAdvanceNotice.
  ///
  /// In zh, this message translates to:
  /// **'{days, plural, =0{游玩当天预约} one{提前 1 天预约} other{提前 # 天预约}}'**
  String tripReservationsAdvanceNotice(int days);

  /// No description provided for @tripReservationsAddToCalendar.
  ///
  /// In zh, this message translates to:
  /// **'添加预约提醒'**
  String get tripReservationsAddToCalendar;

  /// No description provided for @tripReservationsCalendarEventTitle.
  ///
  /// In zh, this message translates to:
  /// **'预约：{place}'**
  String tripReservationsCalendarEventTitle(Object place);

  /// No description provided for @tripReservationsCalendarEventDescription.
  ///
  /// In zh, this message translates to:
  /// **'{days, plural, =0{{place}预约提醒：请在游玩当天预约。} one{{place}预约提醒：请在 {visitDate} 游玩前提前 1 天预约。} other{{place}预约提醒：请在 {visitDate} 游玩前提前 # 天预约。}}'**
  String tripReservationsCalendarEventDescription(
    Object place,
    Object visitDate,
    int days,
  );

  /// No description provided for @tripReservationsCalendarSaved.
  ///
  /// In zh, this message translates to:
  /// **'预约提醒已添加到系统日历'**
  String get tripReservationsCalendarSaved;

  /// No description provided for @tripReservationsCalendarCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消添加日历提醒'**
  String get tripReservationsCalendarCancelled;

  /// No description provided for @tripReservationsCalendarUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'此设备暂不支持系统日历'**
  String get tripReservationsCalendarUnsupported;

  /// No description provided for @tripReservationsCalendarPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'系统未能打开日历，请检查日历权限后重试'**
  String get tripReservationsCalendarPermissionDenied;

  /// No description provided for @tripReservationsCalendarInvalid.
  ///
  /// In zh, this message translates to:
  /// **'预约信息无效，无法创建日历提醒'**
  String get tripReservationsCalendarInvalid;

  /// No description provided for @tripReservationsCalendarError.
  ///
  /// In zh, this message translates to:
  /// **'未能添加日历提醒，请重试'**
  String get tripReservationsCalendarError;

  /// No description provided for @discoverShowMap.
  ///
  /// In zh, this message translates to:
  /// **'地图浏览'**
  String get discoverShowMap;

  /// No description provided for @discoverShowCatalog.
  ///
  /// In zh, this message translates to:
  /// **'目的地目录'**
  String get discoverShowCatalog;

  /// No description provided for @mapDestinationLabel.
  ///
  /// In zh, this message translates to:
  /// **'目的地'**
  String get mapDestinationLabel;

  /// No description provided for @mapFeaturedAttractions.
  ///
  /// In zh, this message translates to:
  /// **'知名景点'**
  String get mapFeaturedAttractions;

  /// No description provided for @mapNearbyAttractions.
  ///
  /// In zh, this message translates to:
  /// **'附近景点'**
  String get mapNearbyAttractions;

  /// No description provided for @mapLocateNearby.
  ///
  /// In zh, this message translates to:
  /// **'重新定位并搜索附近景点'**
  String get mapLocateNearby;

  /// No description provided for @mapLocationPermissionDenied.
  ///
  /// In zh, this message translates to:
  /// **'未获得位置权限，请授权后重试。'**
  String get mapLocationPermissionDenied;

  /// No description provided for @mapLocationUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'暂时无法获取当前位置，请稍后重试。'**
  String get mapLocationUnavailable;

  /// No description provided for @mapSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索地点或地址'**
  String get mapSearchHint;

  /// No description provided for @mapSearchButton.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get mapSearchButton;

  /// No description provided for @mapSearchPromptTitle.
  ///
  /// In zh, this message translates to:
  /// **'搜索 Petal 地图地点'**
  String get mapSearchPromptTitle;

  /// No description provided for @mapSearchPromptMessage.
  ///
  /// In zh, this message translates to:
  /// **'搜索高铁站、景点或地址，结果来自 Petal MapKit。'**
  String get mapSearchPromptMessage;

  /// No description provided for @mapSearching.
  ///
  /// In zh, this message translates to:
  /// **'正在搜索地点'**
  String get mapSearching;

  /// No description provided for @mapSearchResults.
  ///
  /// In zh, this message translates to:
  /// **'搜索结果'**
  String get mapSearchResults;

  /// No description provided for @mapSearchEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'没有找到地点'**
  String get mapSearchEmptyTitle;

  /// No description provided for @mapSearchEmptyMessage.
  ///
  /// In zh, this message translates to:
  /// **'换个关键词再试试。'**
  String get mapSearchEmptyMessage;

  /// No description provided for @recycleBin.
  ///
  /// In zh, this message translates to:
  /// **'回收站'**
  String get recycleBin;

  /// No description provided for @recycleEmpty.
  ///
  /// In zh, this message translates to:
  /// **'回收站为空'**
  String get recycleEmpty;

  /// No description provided for @recycleRestore.
  ///
  /// In zh, this message translates to:
  /// **'恢复行程'**
  String get recycleRestore;

  /// No description provided for @recycleRestored.
  ///
  /// In zh, this message translates to:
  /// **'行程已恢复'**
  String get recycleRestored;

  /// No description provided for @recycleRestoreFailed.
  ///
  /// In zh, this message translates to:
  /// **'恢复失败，行程可能已存在'**
  String get recycleRestoreFailed;

  /// No description provided for @recycleDeletePermanently.
  ///
  /// In zh, this message translates to:
  /// **'彻底删除'**
  String get recycleDeletePermanently;

  /// No description provided for @recycleDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'彻底删除「{title}」？此操作无法撤销。'**
  String recycleDeleteConfirm(Object title);

  /// No description provided for @recycleDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已彻底删除'**
  String get recycleDeleted;

  /// No description provided for @recycleDeleteFailed.
  ///
  /// In zh, this message translates to:
  /// **'删除失败，请重试'**
  String get recycleDeleteFailed;

  /// No description provided for @mapPickPlaceTitle.
  ///
  /// In zh, this message translates to:
  /// **'从地图选择地点'**
  String get mapPickPlaceTitle;

  /// No description provided for @tripActivityMapTitle.
  ///
  /// In zh, this message translates to:
  /// **'位置地图'**
  String get tripActivityMapTitle;

  /// No description provided for @tripActivityMapMissingCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'这个地点尚未选择地图位置。'**
  String get tripActivityMapMissingCoordinates;

  /// No description provided for @tripActivityMapChooseLocation.
  ///
  /// In zh, this message translates to:
  /// **'选择地图位置'**
  String get tripActivityMapChooseLocation;

  /// No description provided for @tripActivityMapRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试地图'**
  String get tripActivityMapRetry;

  /// No description provided for @mapErrorAuthFailed.
  ///
  /// In zh, this message translates to:
  /// **'Petal MapKit 授权失败'**
  String get mapErrorAuthFailed;

  /// No description provided for @mapErrorNotEnabled.
  ///
  /// In zh, this message translates to:
  /// **'此应用尚未启用 Petal MapKit 服务'**
  String get mapErrorNotEnabled;

  /// No description provided for @mapErrorNetworkUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'网络不可用，无法连接地图服务'**
  String get mapErrorNetworkUnavailable;

  /// No description provided for @mapErrorNoResult.
  ///
  /// In zh, this message translates to:
  /// **'地图服务没有返回结果'**
  String get mapErrorNoResult;

  /// No description provided for @mapErrorRouteFailed.
  ///
  /// In zh, this message translates to:
  /// **'Petal 未能规划这段路线'**
  String get mapErrorRouteFailed;

  /// No description provided for @mapErrorUnsupportedMode.
  ///
  /// In zh, this message translates to:
  /// **'此设备暂不支持该路线方式'**
  String get mapErrorUnsupportedMode;

  /// No description provided for @mapErrorInvalidData.
  ///
  /// In zh, this message translates to:
  /// **'地图服务返回的数据无效'**
  String get mapErrorInvalidData;

  /// No description provided for @mapErrorUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'地图服务当前不可用'**
  String get mapErrorUnavailable;

  /// No description provided for @tripDetailPreviewDayRoute.
  ///
  /// In zh, this message translates to:
  /// **'在地图中预览当天路线'**
  String get tripDetailPreviewDayRoute;

  /// No description provided for @routePreviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'第 {day} 天路线'**
  String routePreviewTitle(int day);

  /// No description provided for @routePreviewDriving.
  ///
  /// In zh, this message translates to:
  /// **'驾车'**
  String get routePreviewDriving;

  /// No description provided for @routePreviewWalking.
  ///
  /// In zh, this message translates to:
  /// **'步行'**
  String get routePreviewWalking;

  /// No description provided for @routePreviewCycling.
  ///
  /// In zh, this message translates to:
  /// **'骑行'**
  String get routePreviewCycling;

  /// No description provided for @routePreviewPlanning.
  ///
  /// In zh, this message translates to:
  /// **'正在规划路线'**
  String get routePreviewPlanning;

  /// No description provided for @routePreviewMissingCoordinatesTitle.
  ///
  /// In zh, this message translates to:
  /// **'补充地点坐标以显示完整路线'**
  String get routePreviewMissingCoordinatesTitle;

  /// No description provided for @routePreviewMissingCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'尚未定位：{places}'**
  String routePreviewMissingCoordinates(Object places);

  /// No description provided for @routePreviewEditLocations.
  ///
  /// In zh, this message translates to:
  /// **'编辑地点'**
  String get routePreviewEditLocations;

  /// No description provided for @routePreviewNoPlaces.
  ///
  /// In zh, this message translates to:
  /// **'当天行程中没有可显示的地点'**
  String get routePreviewNoPlaces;

  /// No description provided for @routePreviewNeedsTwoPlaces.
  ///
  /// In zh, this message translates to:
  /// **'至少需要两个已定位的地点才能规划路线'**
  String get routePreviewNeedsTwoPlaces;

  /// No description provided for @routePreviewPlaceOrder.
  ///
  /// In zh, this message translates to:
  /// **'当天路线顺序'**
  String get routePreviewPlaceOrder;

  /// No description provided for @routePreviewExpandOrder.
  ///
  /// In zh, this message translates to:
  /// **'展开路线顺序'**
  String get routePreviewExpandOrder;

  /// No description provided for @routePreviewCollapseOrder.
  ///
  /// In zh, this message translates to:
  /// **'收起路线顺序'**
  String get routePreviewCollapseOrder;

  /// No description provided for @routePreviewNotLocated.
  ///
  /// In zh, this message translates to:
  /// **'尚未定位'**
  String get routePreviewNotLocated;

  /// No description provided for @routePreviewRouteUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前无法显示道路路线'**
  String get routePreviewRouteUnavailable;

  /// No description provided for @routePreviewSelectPlace.
  ///
  /// In zh, this message translates to:
  /// **'请选择地图地点'**
  String get routePreviewSelectPlace;

  /// No description provided for @routePreviewOnlyOnePlace.
  ///
  /// In zh, this message translates to:
  /// **'当天只有一个已定位地点，无法规划道路路线'**
  String get routePreviewOnlyOnePlace;

  /// No description provided for @transferStorageUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'此平台无法访问应用本地文件目录'**
  String get transferStorageUnavailable;

  /// No description provided for @transferPhotoUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'备份中的照片无法读取或恢复'**
  String get transferPhotoUnavailable;

  /// No description provided for @transferArchiveCreateFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法生成 ZIP 备份'**
  String get transferArchiveCreateFailed;

  /// No description provided for @transferExportCancelled.
  ///
  /// In zh, this message translates to:
  /// **'备份导出已取消或失败'**
  String get transferExportCancelled;

  /// No description provided for @transferWriteFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法写入备份文件'**
  String get transferWriteFailed;

  /// No description provided for @transferExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 备份导出失败'**
  String get transferExportFailed;

  /// No description provided for @transferArchiveNotSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择 ZIP 备份文件'**
  String get transferArchiveNotSelected;

  /// No description provided for @transferArchiveSizeInvalid.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 文件为空或超过大小限制'**
  String get transferArchiveSizeInvalid;

  /// No description provided for @transferArchiveDuplicateFiles.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 中存在重复文件'**
  String get transferArchiveDuplicateFiles;

  /// No description provided for @transferArchiveJsonMissing.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 中缺少有效的行程数据文件'**
  String get transferArchiveJsonMissing;

  /// No description provided for @transferArchivePhotoInvalid.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 中的照片数据无效'**
  String get transferArchivePhotoInvalid;

  /// No description provided for @transferArchiveInvalid.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 文件无效或已损坏'**
  String get transferArchiveInvalid;

  /// No description provided for @transferReadFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法读取备份或恢复其中的照片'**
  String get transferReadFailed;

  /// No description provided for @transferImportFailed.
  ///
  /// In zh, this message translates to:
  /// **'ZIP 备份导入失败'**
  String get transferImportFailed;

  /// No description provided for @transferJsonInvalid.
  ///
  /// In zh, this message translates to:
  /// **'备份内容不是有效的 JSON'**
  String get transferJsonInvalid;

  /// No description provided for @transferJsonMissingData.
  ///
  /// In zh, this message translates to:
  /// **'备份缺少行程或收藏数据'**
  String get transferJsonMissingData;

  /// No description provided for @transferBackupInvalid.
  ///
  /// In zh, this message translates to:
  /// **'备份数据无效或无法识别'**
  String get transferBackupInvalid;

  /// No description provided for @transferShareMissingTrip.
  ///
  /// In zh, this message translates to:
  /// **'分享包缺少必要的行程信息'**
  String get transferShareMissingTrip;

  /// No description provided for @transferShareTripInvalid.
  ///
  /// In zh, this message translates to:
  /// **'分享包中的目的地或日期范围无效'**
  String get transferShareTripInvalid;

  /// No description provided for @transferShareDuplicateTrip.
  ///
  /// In zh, this message translates to:
  /// **'已有相同 ID 的行程，为避免覆盖未导入'**
  String get transferShareDuplicateTrip;

  /// No description provided for @transferShareInvalid.
  ///
  /// In zh, this message translates to:
  /// **'分享包无效或已损坏'**
  String get transferShareInvalid;

  /// No description provided for @transferShareUnreadable.
  ///
  /// In zh, this message translates to:
  /// **'无法识别分享包内容'**
  String get transferShareUnreadable;

  /// No description provided for @passportTitle.
  ///
  /// In zh, this message translates to:
  /// **'旅行护照'**
  String get passportTitle;

  /// No description provided for @passportCoverBlue.
  ///
  /// In zh, this message translates to:
  /// **'蔚蓝'**
  String get passportCoverBlue;

  /// No description provided for @passportCoverForest.
  ///
  /// In zh, this message translates to:
  /// **'森林'**
  String get passportCoverForest;

  /// No description provided for @passportCoverSunset.
  ///
  /// In zh, this message translates to:
  /// **'落日'**
  String get passportCoverSunset;

  /// No description provided for @passportLevel.
  ///
  /// In zh, this message translates to:
  /// **'Lv. {level}'**
  String passportLevel(int level);

  /// No description provided for @passportXp.
  ///
  /// In zh, this message translates to:
  /// **'{xp} XP'**
  String passportXp(int xp);

  /// No description provided for @passportNextLevel.
  ///
  /// In zh, this message translates to:
  /// **'再积累 {xp} XP，开启下一等级'**
  String passportNextLevel(int xp);

  /// No description provided for @passportStartHint.
  ///
  /// In zh, this message translates to:
  /// **'从一次准备、一段记录开始积累'**
  String get passportStartHint;

  /// No description provided for @passportPreparation.
  ///
  /// In zh, this message translates to:
  /// **'出发前准备'**
  String get passportPreparation;

  /// No description provided for @passportDailyRecord.
  ///
  /// In zh, this message translates to:
  /// **'今日旅行记录'**
  String get passportDailyRecord;

  /// No description provided for @passportReflection.
  ///
  /// In zh, this message translates to:
  /// **'旅行复盘'**
  String get passportReflection;

  /// No description provided for @passportWeeklyKit.
  ///
  /// In zh, this message translates to:
  /// **'本周旅行锦囊'**
  String get passportWeeklyKit;

  /// No description provided for @passportLocalHint.
  ///
  /// In zh, this message translates to:
  /// **'无需登录，护照与锦囊保存在本机，并随完整备份一起保存。'**
  String get passportLocalHint;

  /// No description provided for @passportStamps.
  ///
  /// In zh, this message translates to:
  /// **'已获印章'**
  String get passportStamps;

  /// No description provided for @passportNoStamps.
  ///
  /// In zh, this message translates to:
  /// **'完成自愿领取的挑战后，真实的收获会留在这里。'**
  String get passportNoStamps;

  /// No description provided for @passportChallenges.
  ///
  /// In zh, this message translates to:
  /// **'挑战'**
  String get passportChallenges;

  /// No description provided for @passportKits.
  ///
  /// In zh, this message translates to:
  /// **'锦囊'**
  String get passportKits;

  /// No description provided for @passportCovers.
  ///
  /// In zh, this message translates to:
  /// **'封面'**
  String get passportCovers;

  /// No description provided for @passportHistory.
  ///
  /// In zh, this message translates to:
  /// **'成长记录'**
  String get passportHistory;

  /// No description provided for @passportVoluntaryHint.
  ///
  /// In zh, this message translates to:
  /// **'按自己的节奏领取。不会因未出游、取消或错过期限扣除已有经验，也不影响任何原有功能。'**
  String get passportVoluntaryHint;

  /// No description provided for @passportNoChallenges.
  ///
  /// In zh, this message translates to:
  /// **'本期挑战已完成。你仍可整理锦囊，下一个周期会有新的邀请。'**
  String get passportNoChallenges;

  /// No description provided for @passportPreparationRequirement.
  ///
  /// In zh, this message translates to:
  /// **'领取后完成当前 {count} 项未完成准备。目标固定；删除项目不算完成，新增项目不增加奖励。'**
  String passportPreparationRequirement(int count);

  /// No description provided for @passportDailyRequirement.
  ///
  /// In zh, this message translates to:
  /// **'领取后新增一篇对应今天行程日期且有内容的日记，或一笔今天记录的有效支出。每天每个行程一次，奖励不随金额增加。'**
  String get passportDailyRequirement;

  /// No description provided for @passportReflectionRequirement.
  ///
  /// In zh, this message translates to:
  /// **'领取后，把此已结束行程的待办或行李保存为锦囊，并写下一条有用的经验。每个行程一次；复制的行程须先获得自己的准备或每日记录奖励。'**
  String get passportReflectionRequirement;

  /// No description provided for @passportWeeklyRequirement.
  ///
  /// In zh, this message translates to:
  /// **'领取后新建一个实用锦囊，或实质修改已有锦囊。无需行程，每周一次；重复保存相同内容不计入。'**
  String get passportWeeklyRequirement;

  /// No description provided for @passportReward.
  ///
  /// In zh, this message translates to:
  /// **'基础 {base} XP · 按时完成额外 {bonus} XP'**
  String passportReward(int base, int bonus);

  /// No description provided for @passportBaseReward.
  ///
  /// In zh, this message translates to:
  /// **'完成可获得 {xp} XP'**
  String passportBaseReward(int xp);

  /// No description provided for @passportDeadline.
  ///
  /// In zh, this message translates to:
  /// **'期限：{date}'**
  String passportDeadline(String date);

  /// No description provided for @passportPreparationConsequence.
  ///
  /// In zh, this message translates to:
  /// **'逾期只失去本次额外奖励，之后完成仍可获得基础经验。修改行程日期不会延长期限。'**
  String get passportPreparationConsequence;

  /// No description provided for @passportPreparationLate.
  ///
  /// In zh, this message translates to:
  /// **'已过期限：仍可完成并获得基础经验，本次额外奖励不再发放。'**
  String get passportPreparationLate;

  /// No description provided for @passportReflectionConsequence.
  ///
  /// In zh, this message translates to:
  /// **'复盘没有期限，准备好时再记录。已有经验不会减少。'**
  String get passportReflectionConsequence;

  /// No description provided for @passportPeriodConsequence.
  ///
  /// In zh, this message translates to:
  /// **'本期到期后未完成的奖励不再发放，下个周期可重新领取。已有经验不受影响。'**
  String get passportPeriodConsequence;

  /// No description provided for @passportTargetProgress.
  ///
  /// In zh, this message translates to:
  /// **'固定目标已完成 {done} / {total}'**
  String passportTargetProgress(int done, int total);

  /// No description provided for @passportSourceMissing.
  ///
  /// In zh, this message translates to:
  /// **'原行程已移除，恢复行程后可继续。已有荣誉保留。'**
  String get passportSourceMissing;

  /// No description provided for @passportAccept.
  ///
  /// In zh, this message translates to:
  /// **'自愿领取'**
  String get passportAccept;

  /// No description provided for @passportResume.
  ///
  /// In zh, this message translates to:
  /// **'继续原挑战'**
  String get passportResume;

  /// No description provided for @passportCancelChallenge.
  ///
  /// In zh, this message translates to:
  /// **'取消挑战'**
  String get passportCancelChallenge;

  /// No description provided for @passportAcceptUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'挑战已变化或本期已结束，请查看最新状态后重试。'**
  String get passportAcceptUnavailable;

  /// No description provided for @passportSaveReflection.
  ///
  /// In zh, this message translates to:
  /// **'整理为锦囊'**
  String get passportSaveReflection;

  /// No description provided for @passportCreateKit.
  ///
  /// In zh, this message translates to:
  /// **'新建锦囊'**
  String get passportCreateKit;

  /// No description provided for @passportEditKit.
  ///
  /// In zh, this message translates to:
  /// **'编辑锦囊'**
  String get passportEditKit;

  /// No description provided for @passportKitsHint.
  ///
  /// In zh, this message translates to:
  /// **'把常用准备与旅行经验留给下次出发。行程模板与行李模板仍可免费使用。'**
  String get passportKitsHint;

  /// No description provided for @passportNoKits.
  ///
  /// In zh, this message translates to:
  /// **'还没有个人锦囊。即使暂不出游，也可以整理一份。'**
  String get passportNoKits;

  /// No description provided for @passportKitCounts.
  ///
  /// In zh, this message translates to:
  /// **'{todos} 项待办 · {packing} 项行李'**
  String passportKitCounts(int todos, int packing);

  /// No description provided for @passportApplyKit.
  ///
  /// In zh, this message translates to:
  /// **'应用到行程'**
  String get passportApplyKit;

  /// No description provided for @passportDeleteKit.
  ///
  /// In zh, this message translates to:
  /// **'删除锦囊'**
  String get passportDeleteKit;

  /// No description provided for @passportDeleteKitConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除“{name}”？已经获得的经验、印章和行程中的项目会保留。'**
  String passportDeleteKitConfirm(String name);

  /// No description provided for @passportKitNeedsTrip.
  ///
  /// In zh, this message translates to:
  /// **'请先创建另一个尚未结束的行程，再应用此锦囊。'**
  String get passportKitNeedsTrip;

  /// No description provided for @passportApplyKitHint.
  ///
  /// In zh, this message translates to:
  /// **'选择行程后，将添加全新的未完成待办和行李，不复制支出、日记或完成状态。'**
  String get passportApplyKitHint;

  /// No description provided for @passportKitApplied.
  ///
  /// In zh, this message translates to:
  /// **'已添加为新的未完成项目'**
  String get passportKitApplied;

  /// No description provided for @passportKitApplyUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'锦囊或行程已变化，无法应用，请重新选择。'**
  String get passportKitApplyUnavailable;

  /// No description provided for @passportKitEditorHint.
  ///
  /// In zh, this message translates to:
  /// **'按行填写可复用的待办与行李，至少填写一项。保存本身不会自动领取挑战。'**
  String get passportKitEditorHint;

  /// No description provided for @passportReflectionEditorHint.
  ///
  /// In zh, this message translates to:
  /// **'内容来自原行程，请补充一条值得留给下次旅行的经验。'**
  String get passportReflectionEditorHint;

  /// No description provided for @passportKitName.
  ///
  /// In zh, this message translates to:
  /// **'锦囊名称'**
  String get passportKitName;

  /// No description provided for @passportKitNameRequired.
  ///
  /// In zh, this message translates to:
  /// **'请填写锦囊名称'**
  String get passportKitNameRequired;

  /// No description provided for @passportKitTodos.
  ///
  /// In zh, this message translates to:
  /// **'待办事项'**
  String get passportKitTodos;

  /// No description provided for @passportKitPacking.
  ///
  /// In zh, this message translates to:
  /// **'行李物品'**
  String get passportKitPacking;

  /// No description provided for @passportKitOnePerLine.
  ///
  /// In zh, this message translates to:
  /// **'每行一项'**
  String get passportKitOnePerLine;

  /// No description provided for @passportKitLesson.
  ///
  /// In zh, this message translates to:
  /// **'旅行经验'**
  String get passportKitLesson;

  /// No description provided for @passportKitLessonRequired.
  ///
  /// In zh, this message translates to:
  /// **'请写下一条旅行经验'**
  String get passportKitLessonRequired;

  /// No description provided for @passportKitNeedsItems.
  ///
  /// In zh, this message translates to:
  /// **'请至少填写一项待办或行李'**
  String get passportKitNeedsItems;

  /// No description provided for @passportKitSaveFailed.
  ///
  /// In zh, this message translates to:
  /// **'未能保存：请检查锦囊内容以及原行程是否仍存在。'**
  String get passportKitSaveFailed;

  /// No description provided for @passportKitSaved.
  ///
  /// In zh, this message translates to:
  /// **'锦囊已保存'**
  String get passportKitSaved;

  /// No description provided for @passportCoversHint.
  ///
  /// In zh, this message translates to:
  /// **'下方可预览所有封面。经验达到要求后可自由切换，不消耗经验。'**
  String get passportCoversHint;

  /// No description provided for @passportCoverUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get passportCoverUnlocked;

  /// No description provided for @passportCoverLocked.
  ///
  /// In zh, this message translates to:
  /// **'累计 {xp} XP 解锁'**
  String passportCoverLocked(int xp);

  /// No description provided for @passportUseCover.
  ///
  /// In zh, this message translates to:
  /// **'使用封面'**
  String get passportUseCover;

  /// No description provided for @passportCoverUsed.
  ///
  /// In zh, this message translates to:
  /// **'正在使用'**
  String get passportCoverUsed;

  /// No description provided for @passportCoverUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'该封面尚未解锁，请查看最新经验。'**
  String get passportCoverUnavailable;

  /// No description provided for @passportCopySummary.
  ///
  /// In zh, this message translates to:
  /// **'复制护照分享摘要'**
  String get passportCopySummary;

  /// No description provided for @passportShareSummary.
  ///
  /// In zh, this message translates to:
  /// **'我的 Tripwise 旅行护照\nLv. {level} · {xp} XP\n{stamps} 枚印章 · {kits} 份个人锦囊\n封面：{cover}\n把真实准备与旅行经验，留给下一次出发。'**
  String passportShareSummary(
    int level,
    int xp,
    int stamps,
    int kits,
    String cover,
  );

  /// No description provided for @passportSummaryCopied.
  ///
  /// In zh, this message translates to:
  /// **'护照摘要已复制，可粘贴分享'**
  String get passportSummaryCopied;

  /// No description provided for @passportHistoryHint.
  ///
  /// In zh, this message translates to:
  /// **'这里只记录实际领取和完成的挑战，不会从过去的行程虚构成长记录。'**
  String get passportHistoryHint;

  /// No description provided for @passportNoHistory.
  ///
  /// In zh, this message translates to:
  /// **'尚未领取挑战，成长记录为空。'**
  String get passportNoHistory;

  /// No description provided for @passportStatusActive.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get passportStatusActive;

  /// No description provided for @passportStatusCancelled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get passportStatusCancelled;

  /// No description provided for @passportStatusCompleted.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get passportStatusCompleted;

  /// No description provided for @passportStatusExpired.
  ///
  /// In zh, this message translates to:
  /// **'本期已结束'**
  String get passportStatusExpired;

  /// No description provided for @passportHistoryStatus.
  ///
  /// In zh, this message translates to:
  /// **'{status} · 已获 {xp} XP'**
  String passportHistoryStatus(String status, int xp);

  /// No description provided for @passportArchivedTrip.
  ///
  /// In zh, this message translates to:
  /// **'已移除的行程'**
  String get passportArchivedTrip;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'US':
            return AppLocalizationsEnUs();
        }
        break;
      }
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'CN':
            return AppLocalizationsZhCn();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
