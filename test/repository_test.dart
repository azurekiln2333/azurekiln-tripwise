import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';

void main() {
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
}
