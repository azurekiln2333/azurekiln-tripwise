import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_preview_page.dart';
import 'package:tripwise/services/trip_planner_service.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/common.dart';
import 'package:tripwise/widgets/petal_map_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());
  List<dynamic>? routePoints;
  setUp(() {
    routePoints = null;
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/storage'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/service'),
      (MethodCall call) async {
        if (call.method != 'planRoute') return null;
        routePoints =
            (call.arguments as Map<dynamic, dynamic>)['points']
                as List<dynamic>;
        return <String, dynamic>{
          'mode': 'driving',
          'segments': [
            <String, dynamic>{
              'polyline': routePoints,
              'distanceMeters': 100,
              'durationSeconds': 60,
            },
          ],
        };
      },
    );
  });
  tearDown(() {
    final TestDefaultBinaryMessenger messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/storage'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/service'),
      null,
    );
  });

  test('calendar and both shares retain arrival-day reordered position', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _orderedTrip(repo);
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));
    final List<CalendarEntry> entries = TripPlannerService.entriesOnDate(
      repo.trips,
      DateTime(2026, 10, 2),
      l10n: l10n,
    );
    expect(
      entries
          .where((CalendarEntry e) => e.kind == CalendarEntryKind.activity)
          .map((CalendarEntry e) => e.title),
      ['Gallery B', 'Museum A', 'Night train'],
    );
    for (final String text in [
      tripShareText(trip, l10n),
      TripShareService.fullText(trip, l10n),
    ]) {
      final String arrivalDay = text
          .split(l10n.commonShareDay(2, '10/2/2026'))
          .last;
      expect(
        arrivalDay.indexOf('Gallery B'),
        lessThan(arrivalDay.indexOf('Museum A')),
      );
      expect(
        arrivalDay.indexOf('Museum A'),
        lessThan(arrivalDay.indexOf('Night train')),
      );
    }
    expect(trip.activities, hasLength(3));
    expect(trip.activitiesOf(0).single.id, 'train');
  });

  testWidgets(
    'preview mixes transport and connects stored places without road planning',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final AppRepository repo = AppRepository();
      final Trip trip = _orderedTrip(repo);
      await tester.pumpWidget(
        AppScope(
          repository: repo,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: DailyRoutePreviewPage(tripId: trip.id, dayIndex: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final Finder gallery = find.byKey(
        const ValueKey<String>('route-preview-activity-b'),
      );
      final Finder museum = find.byKey(
        const ValueKey<String>('route-preview-activity-a'),
      );
      final Finder train = find.byKey(
        const ValueKey<String>('route-preview-activity-train'),
      );
      expect(
        tester.getTopLeft(gallery).dy,
        lessThan(tester.getTopLeft(museum).dy),
      );
      expect(
        tester.getTopLeft(museum).dy,
        lessThan(tester.getTopLeft(train).dy),
      );
      expect(find.text('Arrives at 10/2/2026 06:00'), findsOneWidget);
      final PetalMapView map = tester.widget(find.byType(PetalMapView));
      expect(map.routes.single.polyline.map((point) => point.toJson()), [
        <String, double>{'longitude': 121, 'latitude': 31},
        <String, double>{'longitude': 120, 'latitude': 30},
      ]);
      expect(map.markers.map((marker) => marker.sequenceNumber), [1, 2]);
      expect(routePoints, isNull);
      expect(tester.takeException(), isNull);
    },
  );
}

Trip _orderedTrip(AppRepository repo) {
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
  repo.saveDayActivities(
    trip.id,
    1,
    [
      Activity(id: 'a', dayIndex: 1, title: 'Museum A', time: '10:00'),
      Activity(id: 'b', dayIndex: 1, title: 'Gallery B', time: '14:00'),
    ],
    placeLocationsByItemIndex: {
      0: const TripPlaceCoordinates(longitude: 120, latitude: 30),
      1: const TripPlaceCoordinates(longitude: 121, latitude: 31),
    },
  );
  repo.reorderDailyActivities(trip.id, 1, 0, 3);
  repo.reorderDailyActivities(trip.id, 1, 1, 0);
  return trip;
}
