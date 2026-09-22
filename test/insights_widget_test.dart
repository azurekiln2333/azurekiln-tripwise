import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/widgets/app_scope.dart';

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

  testWidgets('trip detail renders local insight card', (WidgetTester tester) async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final Trip trip = repo.createTrip(
      title: '检查页面',
      destination: '杭州',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2026, 12, 2),
    );
    repo.addActivity(trip.id, 0, '西湖', '10:00');
    repo.addActivity(trip.id, 0, '灵隐寺', '10:30');

    await tester.pumpWidget(
      AppScope(
        repository: repo,
        child: MaterialApp(home: TripDetailPage(tripId: trip.id)),
      ),
    );
    await tester.pump();

    expect(find.text('智能检查'), findsOneWidget);
    expect(find.textContaining('时间冲突'), findsOneWidget);
  });
}
