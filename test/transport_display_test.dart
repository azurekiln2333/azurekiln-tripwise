import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_preview_page.dart';
import 'package:tripwise/pages/home_page.dart';
import 'package:tripwise/pages/trip_activity_detail_page.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());
  setUp(() {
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

  test('both text share paths include departure and arrival dates', () async {
    final AppRepository repo = AppRepository();
    final Trip trip = _nightTrip(repo);
    final AppLocalizations l10n = await AppLocalizations.delegate.load(
      const Locale('en'),
    );
    for (final String text in [
      tripShareText(trip, l10n),
      TripShareService.fullText(trip, l10n),
    ]) {
      expect(text, contains('Departs at 10/1/2026 22:00'));
      expect(text, contains('Arrives at 10/2/2026 06:00'));
      expect('Night train'.allMatches(text), hasLength(2));
      expect(
        text.indexOf('Arrives at'),
        greaterThan(text.indexOf(l10n.commonShareDay(2, '10/2/2026'))),
      );
    }
  });

  testWidgets('itinerary and activity details show dated endpoints', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _nightTrip(repo);
    await tester.pumpWidget(_app(repo, TripDetailPage(tripId: trip.id)));
    await tester.pumpAndSettle();
    final Finder departureDay = find.byKey(
      const ValueKey<String>('day-section-0'),
    );
    final Finder arrivalDay = find.byKey(
      const ValueKey<String>('day-section-1'),
    );
    final Finder departure = find.descendant(
      of: departureDay,
      matching: find.text('Departs at 10/1/2026 22:00'),
    );
    await tester.ensureVisible(departure);
    await tester.pumpAndSettle();
    expect(departure, findsOneWidget);
    expect(
      find.descendant(
        of: arrivalDay,
        matching: find.text('Arrives at 10/2/2026 06:00'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: departureDay, matching: find.text('Night train')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TripActivityDetailPage), findsOneWidget);
    expect(find.text('Departs at 10/1/2026 22:00'), findsOneWidget);
    expect(find.text('Arrives at 10/2/2026 06:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('route preview retains cross-day transport and detail entry', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _nightTrip(repo);
    for (int day = 0; day <= 1; day++) {
      await tester.pumpWidget(
        _app(
          repo,
          DailyRoutePreviewPage(
            key: ValueKey<int>(day),
            tripId: trip.id,
            dayIndex: day,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Night train'), findsOneWidget);
      expect(
        find.text(
          day == 0
              ? 'Departs at 10/1/2026 22:00'
              : 'Arrives at 10/2/2026 06:00',
        ),
        findsOneWidget,
      );
    }
    await tester.tap(find.text('Night train'));
    await tester.pumpAndSettle();
    expect(find.byType(TripActivityDetailPage), findsOneWidget);
    expect(find.text('Arrives at 10/2/2026 06:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('today actions include transport arriving from yesterday', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime yesterday = DateTime(now.year, now.month, now.day - 1);
    final Trip trip = repo.createTrip(
      title: 'Journey',
      destination: 'City',
      startDate: yesterday,
      endDate: today,
    );
    repo.saveDayActivities(trip.id, 0, [
      Activity(
        id: 'train',
        dayIndex: 0,
        title: 'Night train',
        type: ActivityType.transport,
        departureDate: yesterday,
        arrivalDate: today,
        departureTime: '22:00',
        arrivalTime: '06:00',
      ),
    ]);
    await tester.pumpWidget(
      _app(
        repo,
        Scaffold(
          body: HomePage(
            onOpenDiscover: () {},
            onOpenTrips: () {},
            onAction: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Arrives at'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Arrives at'), findsOneWidget);
    expect(find.textContaining('06:00'), findsOneWidget);
    expect(trip.activities, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}

Trip _nightTrip(AppRepository repo) {
  final Trip trip = repo.createTrip(
    title: 'Journey',
    destination: 'City',
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 10, 2),
  );
  repo.saveDayActivities(trip.id, 0, [
    Activity(
      id: 'train',
      dayIndex: 0,
      title: 'Night train',
      type: ActivityType.transport,
      departureDate: DateTime(2026, 10, 1),
      arrivalDate: DateTime(2026, 10, 2),
      departureTime: '22:00',
      arrivalTime: '06:00',
    ),
  ]);
  return trip;
}

Widget _app(AppRepository repo, Widget home) => AppScope(
  repository: repo,
  child: MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);
