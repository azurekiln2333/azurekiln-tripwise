import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/petal_place_picker_page.dart';
import 'package:tripwise/pages/trip_activity_detail_page.dart';
import 'package:tripwise/services/petal_map_service.dart';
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
                  'id': 'selected-poi',
                  'name': 'Selected museum POI',
                  'address': 'Selected address',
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
    for (final String channel in <String>[
      'tripwise/storage',
      'tripwise/map/service',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), null);
    }
  });

  testWidgets('detail map marker and center use the canonical attraction', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo, located: true);
    trip.activities.first
      ..title = 'Stale snapshot name'
      ..address = 'Stale address';
    await tester.pumpWidget(_app(repo, trip));
    await tester.pumpAndSettle();
    final PetalMapView map = tester.widget(find.byType(PetalMapView));
    final PetalMapMarker marker = map.markers.single;
    expect(marker.id, 'museum-place');
    expect(marker.name, 'Museum');
    expect(marker.address, 'Canonical museum address');
    expect(marker.longitude, 120.1);
    expect(marker.latitude, 30.2);
    expect(map.initialCenter!.longitude, marker.longitude);
    expect(map.initialCenter!.latitude, marker.latitude);
    expect(map.selectedMarkerId, marker.id);
    expect(map.routes, isEmpty);
    expect(find.text('Stale snapshot name'), findsNothing);
    expect(
      tester
          .getSize(find.byKey(const ValueKey<String>('activity-map-region')))
          .height,
      280,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'missing coordinates open picker and persist the selected location',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Map<String, dynamic> original = trip.activities.single.toJson();
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripActivityDetailPage)),
      );
      expect(find.byType(PetalMapView), findsNothing);
      expect(find.text(l10n.tripActivityMapMissingCoordinates), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('activity-map-choose-location')),
      );
      await tester.pumpAndSettle();
      final PetalPlacePickerPage picker = tester.widget(
        find.byType(PetalPlacePickerPage),
      );
      expect(picker.initialQuery, 'Museum');
      await tester.tap(find.text('Selected museum POI'));
      await tester.pumpAndSettle();
      expect(find.byType(PetalPlacePickerPage), findsNothing);
      expect(find.text(l10n.tripActivityMapMissingCoordinates), findsNothing);
      final TripPlace place = repo.placeFor(trip.activities.single)!;
      expect(place.longitude, 121.5);
      expect(place.latitude, 31.2);
      expect(place.petalPoiId, 'selected-poi');
      expect(place.name, 'Museum');
      expect(place.address, 'Canonical museum address');
      expect(trip.activities.single.toJson(), original);
      final PetalMapView map = tester.widget(find.byType(PetalMapView));
      expect(map.markers.single.longitude, 121.5);
      expect(map.initialCenter!.latitude, 31.2);
      final Map<String, dynamic> json =
          jsonDecode(repo.exportJson()) as Map<String, dynamic>;
      final List<dynamic> places = json['places'] as List<dynamic>;
      final Map<String, dynamic> saved = places.single as Map<String, dynamic>;
      expect(saved['longitude'], 121.5);
      expect(saved['latitude'], 31.2);
      expect(saved['petalPoiId'], 'selected-poi');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('cancelled map picking leaves the attraction unlocated', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    await tester.pumpWidget(_app(repo, trip));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey<String>('activity-map-choose-location')),
    );
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(PetalPlacePickerPage))).pop();
    await tester.pumpAndSettle();
    expect(repo.placeFor(trip.activities.single)!.hasCoordinates, isFalse);
    expect(find.byType(PetalMapView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'map errors show localized feedback and retry recreates the map',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, located: true);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripActivityDetailPage)),
      );
      final PetalMapView map = tester.widget(find.byType(PetalMapView));
      expect(find.text(l10n.mapErrorUnavailable), findsOneWidget);
      map.onMapError!('MAP_AUTH_FAILED');
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorAuthFailed), findsOneWidget);
      expect(find.text(l10n.tripActivityMapRetry), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('activity-map-retry')),
      );
      await tester.pumpAndSettle();
      final PetalMapView recreated = tester.widget(find.byType(PetalMapView));
      expect(recreated.key, isNot(map.key));
      recreated.onMapReady!();
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorUnavailable), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('activity-map-retry')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'late callbacks from a replaced map cannot change current feedback',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, located: true);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripActivityDetailPage)),
      );
      final PetalMapView oldMap = tester.widget(find.byType(PetalMapView));
      await tester.tap(
        find.byKey(const ValueKey<String>('activity-map-retry')),
      );
      await tester.pumpAndSettle();
      final PetalMapView newMap = tester.widget(find.byType(PetalMapView));
      expect(newMap.key, isNot(oldMap.key));
      newMap.onMapReady!();
      await tester.pumpAndSettle();
      oldMap.onMapError!('MAP_AUTH_FAILED');
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorAuthFailed), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('activity-map-retry')),
        findsNothing,
      );
      newMap.onMapError!('MAP_NETWORK_UNAVAILABLE');
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorNetworkUnavailable), findsOneWidget);
      oldMap.onMapReady!();
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorNetworkUnavailable), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('detail map feedback fits a narrow screen with enlarged text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo, located: true);
    await tester.pumpWidget(_app(repo, trip, largeText: true));
    await tester.pumpAndSettle();
    final PetalMapView map = tester.widget(find.byType(PetalMapView));
    map.onMapError!('MAP_NETWORK_UNAVAILABLE');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final Finder retry = find.byKey(
      const ValueKey<String>('activity-map-retry'),
    );
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    expect(retry, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Trip _trip(AppRepository repo, {bool located = false}) {
  final Trip trip = repo.createTrip(
    title: 'Trip',
    destination: 'City',
    startDate: DateTime(2026, 9, 28),
    endDate: DateTime(2026, 9, 28),
  );
  repo.saveDayActivities(
    trip.id,
    0,
    <Activity>[
      Activity(
        id: 'museum-visit',
        dayIndex: 0,
        title: 'Museum',
        placeId: 'museum-place',
        address: 'Canonical museum address',
      ),
    ],
    placeLocationsByItemIndex: <int, TripPlaceCoordinates>{
      if (located)
        0: const TripPlaceCoordinates(longitude: 120.1, latitude: 30.2),
    },
  );
  return trip;
}

Widget _app(AppRepository repo, Trip trip, {bool largeText = false}) =>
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
        home: TripActivityDetailPage(
          tripId: trip.id,
          activityId: 'museum-visit',
        ),
      ),
    );
