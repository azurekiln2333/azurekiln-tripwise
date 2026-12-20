import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/l10n/app_localizations_zh.dart';
import 'package:tripwise/models/data_transfer_failure.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/services/ai_service.dart';
import 'package:tripwise/services/trip_finance_service.dart';
import 'package:tripwise/services/trip_planner_service.dart';
import 'package:tripwise/services/trip_share_service.dart';

void main() {
  setUpAll(() => initializeDateFormatting('zh'));
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  test('first launch has no seeded trips or favorites', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    expect(repo.trips, isEmpty);
    expect(repo.favoriteDestinations, isEmpty);
    expect(repo.nextUpcomingTrip, isNull);
  });

  test(
    'generate trip from destination fills itinerary, packing and todos',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Destination kyoto = repo.destinationByName(
        '京都',
      )!; // ignore: unnecessary_non_null_assertion

      final Trip trip = repo.createTripFromDestination(kyoto, days: 4);
      expect(trip.title, '京都4日游');
      expect(trip.dayCount, 4);
      expect(trip.activities, isNotEmpty);
      expect(trip.activitiesOf(0), isNotEmpty);
      expect(trip.packing, isNotEmpty);
    },
  );

  test('create model itinerary persists a valid draft atomically', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final GeneratedItinerary draft = GeneratedItinerary(
      destination: '京都',
      title: '京都慢游',
      overview: '按街区安排，留出休息时间。',
      model: 'example-model',
      days: <GeneratedItineraryDay>[
        GeneratedItineraryDay(
          dayIndex: 0,
          activities: <GeneratedActivity>[
            const GeneratedActivity(
              title: '锦市场',
              time: '10:00',
              type: ActivityType.sightseeing,
            ),
          ],
        ),
      ],
    );

    final Trip? created = repo.createTripFromGeneratedItinerary(draft);
    expect(created, isNotNull);
    expect(created!.title, '京都慢游');
    expect(created.destination, '京都');
    expect(created.activities.single.title, '锦市场');
    expect(created.activities.single.type, ActivityType.sightseeing);
    expect(created.dayCount, 1);

    final GeneratedItinerary invalid = GeneratedItinerary(
      destination: '京都',
      title: '无效行程',
      overview: '天数序号不连续。',
      model: 'example-model',
      days: <GeneratedItineraryDay>[
        GeneratedItineraryDay(
          dayIndex: 1,
          activities: <GeneratedActivity>[
            const GeneratedActivity(
              title: '清水寺',
              type: ActivityType.sightseeing,
            ),
          ],
        ),
      ],
    );
    final int countBeforeInvalidDraft = repo.trips.length;
    expect(repo.createTripFromGeneratedItinerary(invalid), isNull);
    expect(repo.trips, hasLength(countBeforeInvalidDraft));
  });

  test('budget and expense accounting', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '测试行程',
      destination: '大理',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 3),
      budget: 500,
    );

    expect(trip.remaining, 500);
    repo.addExpense(trip.id, '高铁票', 150, ExpenseCategory.transport);
    repo.addExpense(trip.id, '客栈两晚', 200.5, ExpenseCategory.hotel);
    repo.addExpense(trip.id, '门票', 0, ExpenseCategory.ticket); // 非法金额被忽略

    final Trip? updated = repo.tripById(trip.id);
    expect(updated!.spent, closeTo(350.5, 0.001));
    expect(updated.remaining, closeTo(149.5, 0.001));

    repo.setBudget(trip.id, 300);
    expect(repo.tripById(trip.id)!.remaining, closeTo(-50.5, 0.001));

    repo.removeExpense(trip.id, updated.expenses.first.id);
    expect(repo.tripById(trip.id)!.expenses.length, 1);
  });

  test('favorites toggle on and off', () async {
    final AppRepository repo = AppRepository();
    await repo.load();

    repo.toggleFavorite('kyoto');
    expect(repo.isFavorite('kyoto'), isTrue);
    expect(repo.favoriteDestinations.single.id, 'kyoto');

    repo.toggleFavorite('kyoto');
    expect(repo.isFavorite('kyoto'), isFalse);
    expect(repo.favoriteDestinations, isEmpty);
  });

  test('packing template fill is idempotent', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Destination dali = repo.destinationByName('大理')!;
    final Trip trip = repo.createTripFromDestination(dali, days: 3);
    final int firstFill = trip.packing.length;
    expect(firstFill, greaterThan(0));

    repo.fillPackingFromTemplate(trip.id);
    expect(trip.packing.length, firstFill);

    // 变体模板叠加:海岛模板追加泳衣等条目。
    repo.fillPackingFromTemplate(trip.id, '海岛');
    expect(trip.packing.any((PackItem p) => p.name == '泳衣 / 泳镜'), isTrue);
    expect(trip.packing.length, greaterThan(firstFill));
  });

  test('bookings sorted by date and removable', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '预订测试',
      destination: '大阪',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 4),
    );
    repo.addBooking(
      trip.id,
      type: BookingType.hotel,
      title: '难波酒店',
      start: DateTime(2026, 10, 1),
      confirmationNo: 'HTL-9',
    );
    repo.addBooking(
      trip.id,
      type: BookingType.flight,
      title: 'MU225',
      start: DateTime(2026, 9, 30),
      confirmationNo: 'PNR-1',
    );
    final Trip? updated = repo.tripById(trip.id);
    expect(updated!.bookings.first.type, BookingType.flight); // 按日期排前
    expect(updated.bookings.first.confirmationNo, 'PNR-1');

    repo.removeBooking(trip.id, updated.bookings.first.id);
    expect(repo.tripById(trip.id)!.bookings.length, 1);
  });

  test('journal entries clamp to trip days', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '日记测试',
      destination: '京都',
      startDate: DateTime(2026, 11, 1),
      endDate: DateTime(2026, 11, 2),
    );
    repo.addJournalEntry(
      trip.id,
      dayIndex: 9,
      text: '越界天',
      mood: Mood.unforgettable,
    );
    repo.addJournalEntry(trip.id, dayIndex: 1, text: '红叶见顷', title: '东福寺');
    final Trip? updated = repo.tripById(trip.id);
    expect(updated!.journal.length, 2);
    expect(updated.journal.first.dayIndex, 1); // clamp 到最大天数-1
    expect(updated.journal.first.mood, Mood.unforgettable); // 越界条目被夹到第2天
    expect(updated.journal.last.title, '东福寺');

    repo.removeJournalEntry(trip.id, updated.journal.first.id);
    expect(repo.tripById(trip.id)!.journal.length, 1);
  });

  test('expense breakdown by category and yearly stats', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '统计测试',
      destination: '清迈',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 3),
      budget: 1000,
    );
    repo.addExpense(trip.id, '机票', 800, ExpenseCategory.transport);
    repo.addExpense(trip.id, '夜市', 120, ExpenseCategory.food);
    repo.addExpense(trip.id, '咖啡', 80, ExpenseCategory.food);

    final Map<ExpenseCategory, double> breakdown = repo.expenseBreakdown(
      trip.id,
    );
    expect(breakdown[ExpenseCategory.food], 200);
    expect(breakdown.keys.first, ExpenseCategory.transport); // 金额降序

    expect(repo.totalSpentAll, closeTo(1000, 0.001));
    expect(repo.topDestination, '清迈');
  });

  test('members set and deduplicated via edit helpers', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '成员测试',
      destination: '成都',
      startDate: DateTime(2026, 10, 10),
      endDate: DateTime(2026, 10, 12),
    );
    repo.setMembers(trip.id, <String>['妈妈', ' 老王 ', '']);
    final Trip? updated = repo.tripById(trip.id);
    expect(updated!.members, <String>['妈妈', '老王']);
  });

  test('trip templates copy snapshots without sharing mutable state', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip source = repo.createTrip(
      title: '周末模板源',
      destination: '苏州',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addActivity(source.id, 0, '园林', '09:00');
    final TripTemplate template = repo.saveTripAsTemplate(source.id)!;

    final Trip copy = repo.createTripFromTemplate(
      template.id,
      startDate: DateTime(2026, 11, 6),
    )!;
    expect(copy.id, isNot(source.id));
    expect(copy.startDate, DateTime(2026, 11, 6));
    expect(copy.endDate, DateTime(2026, 11, 7));
    expect(copy.activities.single.title, '园林');

    repo.toggleActivity(copy.id, copy.activities.single.id);
    expect(source.activities.single.done, isFalse);
    expect(template.snapshot.activities.single.done, isFalse);
  });

  test('activities can reorder and move across trip days', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '排序测试',
      destination: '杭州',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 3),
    );
    repo.addActivity(trip.id, 0, '西湖', '09:00');
    repo.addActivity(trip.id, 0, '河坊街', '14:00');
    repo.addActivity(trip.id, 0, '夜游', '19:00');
    repo.reorderActivities(trip.id, 0, 2, 0);
    expect(trip.activitiesOf(0).map((Activity a) => a.title), <String>[
      '夜游',
      '西湖',
      '河坊街',
    ]);

    repo.moveActivity(trip.id, trip.activitiesOf(0).first.id, 2);
    expect(trip.activitiesOf(0).length, 2);
    expect(trip.activitiesOf(2).single.title, '夜游');

    final Activity firstStop = trip.activitiesOf(0).first;
    firstStop.description = '湖边散步';
    firstStop.transitMode = '地铁';
    firstStop.transitNote = '约 20 分钟';
    repo.updateActivity(trip.id, firstStop);
    repo.swapDayActivities(trip.id, 0, 2);
    expect(trip.activitiesOf(0).single.title, '夜游');
    expect(trip.activitiesOf(2).first.title, '西湖');
    expect(trip.activitiesOf(2).first.description, '湖边散步');
    expect(trip.activitiesOf(2).first.transitMode, '地铁');
    expect(
      Activity.fromJson(trip.activitiesOf(2).first.toJson()).transitNote,
      '约 20 分钟',
    );

    repo.saveDayActivities(trip.id, 1, <Activity>[
      Activity(
        id: '',
        dayIndex: 1,
        title: '地铁',
        type: ActivityType.transport,
        fromLocation: '学校',
        toLocation: '杭州东站',
        vehicleNumber: '地铁 1 号线',
        departureTime: '07:00',
        arrivalTime: '07:40',
      ),
      Activity(
        id: '',
        dayIndex: 1,
        title: '高铁',
        type: ActivityType.transport,
        fromLocation: '杭州东站',
        toLocation: '上海虹桥',
        vehicleNumber: 'G103',
        departureTime: '08:00',
        arrivalTime: '09:15',
      ),
      Activity(
        id: '',
        dayIndex: 1,
        title: '住宿',
        type: ActivityType.hotel,
        address: '静安区示例路 1 号',
        checkInTime: '20:00',
        checkOutTime: '09:00',
      ),
    ]);
    expect(trip.activitiesOf(1), hasLength(3));
    expect(trip.activitiesOf(1).first.fromLocation, '学校');
    expect(trip.activitiesOf(1)[1].vehicleNumber, 'G103');
    expect(trip.activitiesOf(1).last.address, '静安区示例路 1 号');
    expect(
      trip.activitiesOf(1).every((Activity item) => item.id.isNotEmpty),
      isTrue,
    );

    final Activity legacy = Activity.fromJson(<String, dynamic>{
      'id': 'legacy',
      'dayIndex': 0,
      'title': '旧景点',
      'type': 'sightseeing',
      'done': false,
    });
    expect(legacy.description, isNull);
    expect(legacy.transitMode, isNull);
  });

  test(
    'calendar projection and timed conflict detection use real trip data',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '日历测试',
        destination: '大理',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 2),
      );
      repo.addActivity(trip.id, 0, '洱海', '09:00');
      repo.addActivity(trip.id, 0, '古城', '09:30');
      repo.addActivity(trip.id, 0, '模糊时间', '上午');

      final List<CalendarEntry> entries = TripPlannerService.entriesOnDate(
        repo.trips,
        DateTime(2026, 10, 1),
        l10n: AppLocalizationsZh(),
      );
      expect(entries.map((CalendarEntry e) => e.title), contains('洱海'));
      expect(entries.map((CalendarEntry e) => e.title), contains('日历测试'));
      final List<TripConflict> conflicts = TripPlannerService.conflictsForTrip(
        trip,
      );
      expect(conflicts.length, 1);
      expect(conflicts.single.first.title, '洱海');
      expect(conflicts.single.second.title, '古城');
    },
  );

  test(
    'preparation milestones generate idempotently and persist state',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '准备测试',
        destination: '西安',
        startDate: DateTime(2026, 10, 20),
        endDate: DateTime(2026, 10, 22),
      );
      repo.addDefaultMilestones(trip.id);
      repo.addDefaultMilestones(trip.id);
      expect(trip.milestones.length, 5);
      expect(trip.milestones.first.kind, MilestoneKind.document);
      repo.toggleMilestone(trip.id, trip.milestones.first.id);
      expect(trip.milestones.first.done, isTrue);

      final AppRepository restored = AppRepository();
      await restored.load();
      expect(await restored.importJson(repo.exportJson()), isNull);
      expect(restored.trips.single.milestones.length, 5);
      expect(restored.trips.single.milestones.first.done, isTrue);
    },
  );

  test('legacy export without templates remains importable', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    expect(
      await repo.importJson('{"version":1,"trips":[],"favorites":[]}'),
      isNull,
    );
    expect(repo.templates, isEmpty);
  });

  test('finance split rounds integer cents and suggests settlements', () async {
    final List<ExpenseAllocation> allocation = TripFinanceService.splitEqually(
      100,
      <String>['我', '小王', '小李'],
    );
    expect(allocation.map((ExpenseAllocation item) => item.amountCents), [
      3334,
      3333,
      3333,
    ]);
    expect(
      allocation.fold<int>(
        0,
        (int sum, ExpenseAllocation item) => sum + item.amountCents,
      ),
      10000,
    );

    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '分账测试',
      destination: '成都',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addExpense(
      trip.id,
      '晚餐',
      100,
      ExpenseCategory.food,
      payer: '我',
      participants: <String>['我', '小王', '小李'],
    );
    final List<SettlementSuggestion> suggestions = repo.settlementSuggestions(
      trip.id,
    );
    expect(suggestions.length, 2);
    expect(
      suggestions.every((SettlementSuggestion item) => item.from != item.to),
      isTrue,
    );
    expect(
      suggestions.fold<int>(
        0,
        (int sum, SettlementSuggestion item) => sum + item.amountCents,
      ),
      6666,
    );
  });

  test('manual currency rates persist with the trip', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '汇率测试',
      destination: '东京',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addCurrencyRate(trip.id, base: 'cny', quote: 'jpy', rate: 20.5);
    expect(trip.currencyRates.single.base, 'CNY');
    expect(trip.currencyRates.single.rate, 20.5);
    final AppRepository restored = AppRepository();
    await restored.load();
    expect(await restored.importJson(repo.exportJson()), isNull);
    expect(restored.trips.single.currencyRates.single.quote, 'JPY');
  });

  test('reminder preference persists and legacy defaults to enabled', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    repo.setRemindersEnabled(false);
    expect(repo.remindersEnabled, isFalse);

    final AppRepository restored = AppRepository();
    await restored.load();
    expect(await restored.importJson(repo.exportJson()), isNull);
    expect(restored.remindersEnabled, isFalse);

    final AppRepository legacy = AppRepository();
    await legacy.load();
    expect(
      await legacy.importJson('{"version":1,"trips":[],"favorites":[]}'),
      isNull,
    );
    expect(legacy.remindersEnabled, isTrue);
  });

  test(
    'sensitive travel documents and emergency contacts stay masked and persist',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '资料测试',
        destination: '大阪',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 2),
      );
      repo.addTravelDocument(
        trip.id,
        kind: '护照',
        label: '我的护照',
        value: 'E12345678',
        expiry: DateTime(2030, 1, 1),
      );
      repo.addEmergencyContact(
        trip.id,
        name: '家人',
        relationship: '父亲',
        phone: '13800138000',
      );
      expect(trip.documents.single.maskedValue, 'E1••••78');
      expect(trip.emergencyContacts.single.phone, '13800138000');

      final AppRepository restored = AppRepository();
      await restored.load();
      expect(await restored.importJson(repo.exportJson()), isNull);
      expect(restored.trips.single.documents.single.value, 'E12345678');
      expect(restored.trips.single.emergencyContacts.single.name, '家人');
    },
  );

  test('media references persist without embedding media bytes', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '回忆测试',
      destination: '青岛',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addMediaReference(
      trip.id,
      dayIndex: 1,
      uri: 'content://media/external/images/42',
      caption: '海边日落',
    );

    final String json = repo.exportJson();
    expect(json, contains('content://media/external/images/42'));
    expect(json, isNot(contains('base64')));

    final AppRepository restored = AppRepository();
    await restored.load();
    expect(await restored.importJson(json), isNull);
    expect(restored.trips.single.media.single.dayIndex, 1);
    expect(restored.trips.single.media.single.caption, '海边日落');
  });

  test('export and import round trip preserves trips and favorites', () async {
    final AppRepository source = AppRepository();
    await source.load();
    final Trip trip = source.createTrip(
      title: '备份测试',
      destination: '杭州',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    source.setMembers(trip.id, <String>['妈妈', '老王']);
    source.toggleFavorite('kyoto');

    final AppRepository restored = AppRepository();
    await restored.load();
    expect(await restored.importJson(source.exportJson()), isNull);
    expect(restored.trips.single.title, '备份测试');
    expect(restored.trips.single.members, <String>['妈妈', '老王']);
    expect(restored.isFavorite('kyoto'), isTrue);
  });

  test('export and import preserves trip templates', () async {
    final AppRepository source = AppRepository();
    await source.load();
    final Trip trip = source.createTrip(
      title: '模板备份',
      destination: '厦门',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    source.saveTripAsTemplate(trip.id, name: '海边周末');

    final AppRepository restored = AppRepository();
    await restored.load();
    expect(await restored.importJson(source.exportJson()), isNull);
    expect(restored.templates.single.name, '海边周末');
    expect(restored.templates.single.snapshot.destination, '厦门');
  });

  test('invalid import keeps existing data unchanged', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    repo.createTrip(
      title: '保留测试',
      destination: '苏州',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 1),
    );

    expect(await repo.importJson('{"trips":[invalid]}'), isNotNull);
    expect(repo.trips.single.title, '保留测试');
  });

  test(
    'share service creates statistics and excludes sensitive data by default',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '分享测试',
        destination: '成都',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 3),
      );
      repo.addActivity(trip.id, 0, '宽窄巷子', null);
      repo.addTravelDocument(
        trip.id,
        kind: '护照',
        label: '护照',
        value: 'E12345678',
      );
      repo.addJournalEntry(trip.id, dayIndex: 0, text: '吃到了好吃的火锅');
      final TripStatistics report = TripShareService.statistics(trip);
      expect(report.days, 3);
      expect(report.activityCount, 1);
      expect(report.journalCount, 1);
      expect(
        TripShareService.shortText(trip, AppLocalizationsZh()),
        contains('成都'),
      );
      expect(
        TripShareService.fullText(trip, AppLocalizationsZh()),
        contains('宽窄巷子'),
      );

      final String bundle = TripShareService.encodeBundle(trip);
      expect(bundle, contains('tripwise-trip-share'));
      expect(bundle, contains('sensitiveDataOmitted'));
      expect(bundle, isNot(contains('E12345678')));
      final TripShareBundle decoded = TripShareService.decodeBundle(bundle);
      expect(decoded.trip.documents, isEmpty);
      expect(decoded.trip.title, '分享测试');
    },
  );

  test('share bundle can explicitly include sensitive data', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '敏感分享测试',
      destination: '厦门',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 1),
    );
    repo.addTravelDocument(
      trip.id,
      kind: '保险',
      label: '保单',
      value: 'POLICY-42',
    );
    final TripShareBundle decoded = TripShareService.decodeBundle(
      TripShareService.encodeBundle(trip, includeSensitive: true),
    );
    expect(decoded.includesSensitive, isTrue);
    expect(decoded.trip.documents.single.value, 'POLICY-42');
  });

  test(
    'share bundle import confirms by validation and never overwrites',
    () async {
      final AppRepository source = AppRepository();
      await source.load();
      final Trip sourceTrip = source.createTrip(
        title: '可分享行程',
        destination: '西安',
        startDate: DateTime(2026, 11, 1),
        endDate: DateTime(2026, 11, 2),
      );
      final String bundle = TripShareService.encodeBundle(sourceTrip);

      final AppRepository target = AppRepository();
      await target.load();
      expect(await target.importShareBundle(bundle), isNull);
      expect(target.trips.single.title, '可分享行程');
      expect(
        await target.importShareBundle(bundle),
        DataTransferFailure.duplicateTripId,
      );
      expect(target.trips, hasLength(1));
      expect(await target.importShareBundle('{"format":"bad"}'), isNotNull);
    },
  );
}
