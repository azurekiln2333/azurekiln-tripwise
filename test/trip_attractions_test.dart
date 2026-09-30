import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/pages/petal_place_picker_page.dart';
import 'package:tripwise/pages/trip_activity_detail_page.dart';
import 'package:tripwise/pages/trip_attractions_tab.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/petal_map_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (MethodCall call) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/map/service'), (
          MethodCall call,
        ) async {
          if (call.method == 'searchPlaces') {
            return <String, Object>{
              'places': <Map<String, Object>>[
                <String, Object>{
                  'id': 'museum-poi',
                  'name': 'Map Museum',
                  'address': 'Map Street',
                  'longitude': 121.5,
                  'latitude': 31.2,
                },
              ],
            };
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/map/service'),
          null,
        );
  });

  testWidgets(
    'scheduled attractions use canonical identity and show all visit dates',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.saveDayActivities(trip.id, 0, <Activity>[
        _visit('first', 'shared'),
        _visit('repeat-same-day', 'shared'),
        _visit('same-name', 'distinct', address: 'Separate address'),
        Activity(
          id: 'hotel',
          dayIndex: 0,
          title: 'Hotel',
          type: ActivityType.hotel,
        ),
      ]);
      repo.saveDayActivities(trip.id, 2, <Activity>[
        _visit('later-visit', 'shared'),
      ]);
      final Trip other = _trip(repo, title: 'Other trip');
      repo.saveDayActivities(other.id, 0, <Activity>[
        _visit('other', 'other-place', title: 'Other trip attraction'),
      ]);

      // Old activity snapshots must not override the shared place catalogue.
      trip.activities.first
        ..title = 'Stale snapshot'
        ..type = ActivityType.food
        ..address = 'Old address';
      trip.activities.firstWhere((Activity a) => a.id == 'hotel').type =
          ActivityType.sightseeing;
      repo.placeById('distinct')!.address = null;
      await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
      await tester.pumpAndSettle();

      expect(find.byType(ListTile), findsNWidgets(2));
      expect(find.text('Museum'), findsNWidgets(2));
      expect(find.text('Stale snapshot'), findsNothing);
      expect(find.text('Old address'), findsNothing);
      expect(find.text('Separate address'), findsNothing);
      expect(find.text('Hotel'), findsNothing);
      expect(find.text('Other trip attraction'), findsNothing);
      final Finder shared = find.byKey(
        const ValueKey<String>('attraction-place:shared'),
      );
      expect(
        find.descendant(of: shared, matching: find.text('Canonical address')),
        findsOneWidget,
      );
      final BuildContext context = tester.element(shared);
      final AppLocalizations l10n = AppLocalizations.of(context);
      final MaterialLocalizations material = MaterialLocalizations.of(context);
      for (final int day in <int>[0, 2]) {
        expect(
          find.descendant(
            of: shared,
            matching: find.text(
              l10n.tripDetailDayHeader(
                day + 1,
                material.formatMediumDate(
                  trip.startDate.add(Duration(days: day)),
                ),
              ),
            ),
          ),
          findsOneWidget,
        );
      }

      await tester.tap(shared);
      await tester.pumpAndSettle();
      final TripActivityDetailPage detail = tester.widget(
        find.byType(TripActivityDetailPage),
      );
      expect(detail.tripId, trip.id);
      expect(detail.activityId, 'first');
      expect(find.text('Canonical address'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'attractions tab is immediately after itinerary in trip details',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      await tester.pumpWidget(_app(repo, TripDetailPage(tripId: trip.id)));
      await tester.pumpAndSettle();
      final BuildContext context = tester.element(find.byType(TripDetailPage));
      final AppLocalizations l10n = AppLocalizations.of(context);
      final TabBar tabs = tester.widget(find.byType(TabBar));
      expect((tabs.tabs[0] as Tab).text, l10n.tripDetailTabItinerary);
      expect((tabs.tabs[1] as Tab).text, l10n.tripDetailTabAttractions);
      await tester.tap(find.text(l10n.tripDetailTabAttractions));
      await tester.pumpAndSettle();
      expect(find.text(l10n.tripAttractionsEmptyTitle), findsOneWidget);
      expect(find.text(l10n.tripAttractionsEmptyMessage), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('non-attraction activities leave the attraction list empty', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    repo.addActivity(
      trip.id,
      0,
      'Train',
      '22:00',
      type: ActivityType.transport,
    );
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(TripAttractionsTab)),
    );
    expect(find.text(l10n.tripAttractionsEmptyTitle), findsOneWidget);
    expect(find.text('Train'), findsNothing);
    expect(find.byType(ListTile), findsNothing);
  });

  testWidgets('quick-added attraction is reused by the itinerary', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add manually'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an attraction name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Quick Museum');
    await tester.enterText(find.byType(TextFormField).last, 'Main street');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final TripPlace place = repo.placeById(trip.attractionPlaceIds.single)!;
    expect(place.name, 'Quick Museum');
    expect(place.address, 'Main street');
    expect(trip.activities, isEmpty);
    expect(find.text('Not scheduled yet'), findsOneWidget);

    Navigator.of(tester.element(find.byType(TripAttractionsTab))).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DailyRouteEditPage(tripId: trip.id, dayIndex: 0),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reuse a shared place'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quick Museum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(trip.activities.single.placeId, place.id);
    expect(repo.places.length, 1);
    expect(find.text('Quick Museum'), findsOneWidget);
    expect(find.text('Not scheduled yet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('primary attraction action selects and persists a map POI', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add attraction'));
    await tester.pumpAndSettle();
    expect(find.byType(PetalPlacePickerPage), findsOneWidget);
    await tester.tap(find.text('Map Museum'));
    await tester.pumpAndSettle();

    final TripPlace place = repo.placeById(trip.attractionPlaceIds.single)!;
    expect(place.name, 'Map Museum');
    expect(place.address, 'Map Street');
    expect(place.longitude, 121.5);
    expect(place.latitude, 31.2);
    expect(place.petalPoiId, 'museum-poi');
    expect(trip.activities, isEmpty);
    expect(find.text('Map Museum'), findsOneWidget);

    await tester.tap(find.text('Map Museum'));
    await tester.pumpAndSettle();
    final PetalMapView map = tester.widget(find.byType(PetalMapView));
    expect(map.markers.single.id, place.id);
    expect(map.markers.single.longitude, 121.5);
    expect(map.initialCenter!.latitude, 31.2);
    expect(find.text('Schedule visit'), findsOneWidget);

    final AppRepository restored = AppRepository();
    expect(await restored.importJson(repo.exportJson()), isNull);
    expect(restored.placeById(place.id)!.petalPoiId, 'museum-poi');
    final String bundle = TripShareService.encodeBundle(
      trip,
      places: repo.placesForTrip(trip),
    );
    final AppRepository shared = AppRepository();
    expect(await shared.importShareBundle(bundle), isNull);
    expect(shared.placeById(place.id)!.longitude, 121.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling map selection leaves the trip unchanged', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add attraction'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(PetalPlacePickerPage))).pop();
    await tester.pumpAndSettle();
    expect(trip.attractionPlaceIds, isEmpty);
    expect(repo.places, isEmpty);
  });

  testWidgets('cross-trip map reuse requires confirmation', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip first = _trip(repo);
    final Trip second = _trip(repo, title: 'Second trip');
    final TripPlace shared = repo.addTripAttraction(
      first.id,
      name: 'Original museum',
      coordinates: const TripPlaceCoordinates(
        longitude: 121.5,
        latitude: 31.2,
        petalPoiId: 'museum-poi',
      ),
    )!;
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: second.id)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add attraction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map Museum'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Original museum'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(second.attractionPlaceIds, isEmpty);

    await tester.tap(find.text('Add attraction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map Museum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reuse a shared place'));
    await tester.pumpAndSettle();
    expect(second.attractionPlaceIds, <String>[shared.id]);
    expect(repo.places, hasLength(1));
    expect(find.text('Original museum'), findsOneWidget);
  });

  testWidgets('manual attraction can be located from its edit dialog', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final TripPlace place = repo.addTripAttraction(
      trip.id,
      name: 'Unlocated museum',
    )!;
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unlocated museum'));
    await tester.pumpAndSettle();
    expect(
      find.text('No map location has been selected for this place.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Edit attraction'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a place from the map'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Map Museum'));
    await tester.pumpAndSettle();
    expect(find.text('Map Museum'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.placeById(place.id), same(place));
    expect(place.name, 'Map Museum');
    expect(place.address, 'Map Street');
    expect(place.petalPoiId, 'museum-poi');
    expect(place.longitude, 121.5);
    expect(trip.attractionPlaceIds, <String>[place.id]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unscheduled place selects a location and schedules a real visit',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final TripPlace place = repo.addTripAttraction(
        trip.id,
        name: 'Unlocated museum',
      )!;
      await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlocated museum'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('attraction-map-choose-location')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Map Museum'));
      await tester.pumpAndSettle();
      expect(place.petalPoiId, 'museum-poi');
      expect(find.byType(PetalMapView), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('attraction-schedule')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('28').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.byType(TripActivityDetailPage), findsOneWidget);
      expect(trip.activities, hasLength(1));
      expect(trip.activities.single.dayIndex, 1);
      expect(trip.activities.single.placeId, place.id);
      expect(repo.placeFor(trip.activities.single), same(place));
      expect(repo.places, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelling visit date leaves the attraction unscheduled', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    repo.addTripAttraction(trip.id, name: 'Gallery');
    await tester.pumpWidget(_app(repo, TripAttractionsTab(tripId: trip.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('attraction-schedule')));
    await tester.pumpAndSettle();
    final MaterialLocalizations material = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    );
    await tester.tap(find.text(material.cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(trip.activities, isEmpty);
    expect(find.text('Schedule visit'), findsOneWidget);
  });

  test(
    'unscheduled attraction survives backup, copy and trip sharing',
    () async {
      final AppRepository source = AppRepository();
      final Trip trip = _trip(source);
      final TripPlace place = source.addTripAttraction(
        trip.id,
        name: '  Gallery  ',
        address: '  Riverside  ',
        coordinates: const TripPlaceCoordinates(
          longitude: 121.5,
          latitude: 31.2,
          petalPoiId: 'gallery-poi',
        ),
      )!;
      expect(place.name, 'Gallery');
      expect(place.address, 'Riverside');
      expect(source.placesForTrip(trip).single.id, place.id);

      final AppRepository restored = AppRepository();
      expect(await restored.importJson(source.exportJson()), isNull);
      expect(restored.tripById(trip.id)!.attractionPlaceIds, <String>[
        place.id,
      ]);
      expect(restored.placeById(place.id)!.name, 'Gallery');
      expect(restored.placeById(place.id)!.petalPoiId, 'gallery-poi');
      final Trip duplicate = restored.duplicateTrip(trip.id)!;
      expect(duplicate.attractionPlaceIds, <String>[place.id]);

      final String bundle = TripShareService.encodeBundle(
        trip,
        places: source.placesForTrip(trip),
      );
      final AppRepository imported = AppRepository();
      expect(await imported.importShareBundle(bundle), isNull);
      final Trip shared = imported.tripById(trip.id)!;
      expect(shared.attractionPlaceIds, <String>[place.id]);
      expect(imported.placesForTrip(shared).single.name, 'Gallery');
      expect(imported.placesForTrip(shared).single.longitude, 121.5);
    },
  );

  test('shared unscheduled attraction remaps a conflicting place ID', () async {
    final AppRepository target = AppRepository();
    final Trip existingTrip = _trip(target);
    final TripPlace existing = target.addTripAttraction(
      existingTrip.id,
      name: 'Existing gallery',
    )!;
    final Trip incoming = Trip(
      id: 'incoming-trip',
      title: 'Incoming',
      destination: 'City',
      startDate: DateTime(2026, 9, 27),
      endDate: DateTime(2026, 9, 29),
      attractionPlaceIds: <String>[existing.id],
    );
    final String bundle = TripShareService.encodeBundle(
      incoming,
      places: <TripPlace>[
        TripPlace(
          id: existing.id,
          name: 'Incoming gallery',
          type: ActivityType.sightseeing,
        ),
      ],
    );

    expect(await target.importShareBundle(bundle), isNull);
    final Trip imported = target.tripById(incoming.id)!;
    expect(imported.attractionPlaceIds.single, isNot(existing.id));
    expect(target.placesForTrip(imported).single.name, 'Incoming gallery');
    expect(target.placeById(existing.id)!.name, 'Existing gallery');
  });

  test('editing and removing a trip attraction keeps its shared place', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final TripPlace place = repo.addTripAttraction(
      trip.id,
      name: 'Gallery',
      address: 'Old address',
    )!;

    expect(
      repo.updateTripAttraction(
        trip.id,
        place.id,
        name: '  New gallery  ',
        address: '  New address  ',
      ),
      isTrue,
    );
    expect(repo.placeById(place.id)!.name, 'New gallery');
    expect(repo.placeById(place.id)!.address, 'New address');

    repo.removeTripAttraction(trip.id, place.id);
    expect(trip.attractionPlaceIds, isEmpty);
    expect(repo.placesForTrip(trip), isEmpty);
    expect(repo.placeById(place.id)!.name, 'New gallery');
  });

  test(
    'map POIs reuse one shared place across trips without merging names',
    () {
      final AppRepository repo = AppRepository();
      final Trip first = _trip(repo);
      final Trip second = _trip(repo, title: 'Second trip');
      const TripPlaceCoordinates coordinates = TripPlaceCoordinates(
        longitude: 121.5,
        latitude: 31.2,
        petalPoiId: 'same-poi',
      );
      final TripPlace original = repo.addTripAttraction(
        first.id,
        name: 'Museum',
        coordinates: coordinates,
      )!;
      expect(
        repo.addTripAttraction(
          first.id,
          name: 'Updated provider label',
          coordinates: coordinates,
        ),
        same(original),
      );
      expect(
        repo.addTripAttraction(
          second.id,
          name: 'Updated provider label',
          coordinates: coordinates,
        ),
        same(original),
      );
      expect(repo.places, hasLength(1));
      expect(first.attractionPlaceIds, <String>[original.id]);
      expect(second.attractionPlaceIds, <String>[original.id]);
      expect(original.name, 'Museum');
      final TripPlace differentPoi = repo.addTripAttraction(
        first.id,
        name: 'Museum',
        coordinates: const TripPlaceCoordinates(
          longitude: 121.6,
          latitude: 31.3,
          petalPoiId: 'different-poi',
        ),
      )!;
      expect(differentPoi.id, isNot(original.id));
    },
  );

  test(
    'scheduling validates day and preserves one shared place in transfers',
    () async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final TripPlace place = repo.addTripAttraction(
        trip.id,
        name: 'Museum',
        coordinates: const TripPlaceCoordinates(
          longitude: 121.5,
          latitude: 31.2,
          petalPoiId: 'museum-poi',
        ),
      )!;
      final String before = repo.exportJson();
      expect(repo.scheduleTripAttraction(trip.id, place.id, -1), isNull);
      expect(
        repo.scheduleTripAttraction(trip.id, place.id, trip.dayCount),
        isNull,
      );
      expect(repo.scheduleTripAttraction('missing', place.id, 0), isNull);
      expect(repo.exportJson(), before);

      final Activity first = repo.scheduleTripAttraction(trip.id, place.id, 1)!;
      expect(repo.scheduleTripAttraction(trip.id, place.id, 1), same(first));
      expect(trip.activities, hasLength(1));
      expect(first.dayIndex, 1);
      expect(first.placeId, place.id);
      expect(repo.placeFor(first), same(place));
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(repo.exportJson()), isNull);
      expect(restored.tripById(trip.id)!.activities.single.placeId, place.id);
      expect(restored.placeById(place.id)!.petalPoiId, 'museum-poi');
      final String bundle = TripShareService.encodeBundle(
        trip,
        places: repo.placesForTrip(trip),
      );
      final AppRepository shared = AppRepository();
      expect(await shared.importShareBundle(bundle), isNull);
      expect(shared.tripById(trip.id)!.activities.single.placeId, place.id);
      expect(shared.placeById(place.id)!.longitude, 121.5);
    },
  );

  test('invalid map coordinates do not add or update an attraction', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    const TripPlaceCoordinates invalid = TripPlaceCoordinates(
      longitude: double.nan,
      latitude: 31,
    );
    expect(
      repo.addTripAttraction(trip.id, name: 'Invalid', coordinates: invalid),
      isNull,
    );
    final TripPlace place = repo.addTripAttraction(trip.id, name: 'Valid')!;
    final String before = repo.exportJson();
    expect(
      repo.updateTripAttraction(
        trip.id,
        place.id,
        name: 'Changed',
        coordinates: invalid,
      ),
      isFalse,
    );
    expect(repo.exportJson(), before);
  });

  testWidgets('legacy same-name stops stay separate on a narrow screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    const String longName = 'Museum with a long attraction name';
    trip.activities.addAll(<Activity>[
      Activity(id: 'legacy-1', dayIndex: 0, title: longName),
      Activity(id: 'legacy-2', dayIndex: 1, title: longName),
    ]);
    await tester.pumpWidget(
      _app(repo, TripAttractionsTab(tripId: trip.id), largeText: true),
    );
    await tester.pumpAndSettle();
    expect(find.text(longName), findsNWidgets(2));
    expect(find.byType(ListTile), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}

Trip _trip(AppRepository repo, {String title = 'Attractions trip'}) =>
    repo.createTrip(
      title: title,
      destination: 'City',
      startDate: DateTime(2026, 9, 27),
      endDate: DateTime(2026, 9, 29),
    );

Activity _visit(
  String id,
  String placeId, {
  String title = 'Museum',
  String address = 'Canonical address',
}) => Activity(
  id: id,
  dayIndex: 0,
  title: title,
  placeId: placeId,
  address: address,
);

Widget _app(AppRepository repo, Widget home, {bool largeText = false}) =>
    AppScope(
      repository: repo,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: largeText
            ? (BuildContext context, Widget? child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              )
            : null,
        home: home is TripDetailPage ? home : Scaffold(body: home),
      ),
    );
