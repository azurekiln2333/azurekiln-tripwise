import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/services/trip_intelligence_service.dart';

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

  test('local intelligence explains conflicts and budget risk', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '智能分析',
      destination: '上海',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 2),
      budget: 1000,
    );
    repo.addActivity(trip.id, 0, '外滩', '10:00');
    repo.addActivity(trip.id, 0, '豫园', '10:30');
    repo.addExpense(trip.id, '酒店', 850, ExpenseCategory.hotel);
    repo.addPackingItem(trip.id, '护照');

    final List<TripInsight> insights = TripIntelligenceService.analyze(trip);
    expect(
      insights.any((item) => item.type == TripInsightType.timeConflicts),
      isTrue,
    );
    expect(
      insights.any((item) => item.type == TripInsightType.budgetNearLimit),
      isTrue,
    );
    expect(
      insights.any((item) => item.type == TripInsightType.unpackedItems),
      isTrue,
    );
  });

  test(
    'pace mode redistributes existing activities without deleting them',
    () async {
      final AppRepository repo = AppRepository();
      await repo.load();
      final Trip trip = repo.createTrip(
        title: '节奏调整',
        destination: '苏州',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 3),
      );
      for (int index = 0; index < 7; index++) {
        repo.addActivity(trip.id, 0, '活动$index', null);
      }
      repo.applyPaceMode(trip.id, comfortable: true);
      expect(trip.activities, hasLength(7));
      expect(trip.activities.every((item) => item.dayIndex <= 2), isTrue);
      expect(trip.activitiesOf(0), hasLength(3));
      expect(trip.activitiesOf(1), hasLength(3));
    },
  );
}
