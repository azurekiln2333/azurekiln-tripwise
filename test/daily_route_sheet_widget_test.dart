import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/pages/daily_route_preview_page.dart';
import 'package:tripwise/pages/trip_activity_detail_page.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/petal_map_view.dart';

const ValueKey<String> _sheetKey = ValueKey<String>('route-preview-sheet');
const ValueKey<String> _headerKey = ValueKey<String>(
  'route-preview-sheet-header',
);
const ValueKey<String> _listKey = ValueKey<String>('route-preview-order-list');
const ValueKey<String> _expandKey = ValueKey<String>(
  'route-preview-sheet-expand',
);
const ValueKey<String> _collapseKey = ValueKey<String>(
  'route-preview-sheet-collapse',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TargetPlatformVariant ohos = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.ohos,
  });
  late _MapHarness native;

  setUp(() {
    native = _MapHarness()..install();
  });
  tearDown(() => native.uninstall());

  testWidgets(
    'full map connects ordered real places with matching gapped row numbers',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final PetalMapView map = tester.widget(find.byType(PetalMapView));
      final DraggableScrollableSheet sheet = tester.widget(
        find.byKey(_sheetKey),
      );
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(DailyRoutePreviewPage)),
      );
      final Size mapSize = tester.getSize(find.byType(PetalMapView));
      final Rect surface = tester.getRect(
        find.byKey(const ValueKey<String>('route-preview-sheet-surface')),
      );
      expect(mapSize.height, greaterThan(surface.height));
      expect(
        surface.bottom,
        tester.getBottomLeft(find.byType(PetalMapView)).dy,
      );
      expect(map.markers.map((marker) => marker.id), ['a', 'b']);
      expect(map.markers.map((marker) => marker.sequenceNumber), [2, 4]);
      expect(map.routes.single.polyline.map((point) => point.toJson()), [
        <String, double>{'longitude': 120.1, 'latitude': 30.2},
        <String, double>{'longitude': 120.3, 'latitude': 30.4},
      ]);
      expect(map.initialCenter!.longitude, closeTo(120.2, 0.000001));
      expect(map.initialCenter!.latitude, closeTo(30.3, 0.000001));
      expect(
        map.bottomInsetPixels,
        closeTo(
          mapSize.height *
              sheet.initialChildSize *
              tester.view.devicePixelRatio,
          0.001,
        ),
      );
      expect(native.serviceCalls, isEmpty);
      expect(find.byType(SegmentedButton<String>), findsNothing);
      for (final String removed in <String>[
        l10n.routePreviewDriving,
        l10n.routePreviewWalking,
        l10n.routePreviewCycling,
        l10n.routePreviewPlanning,
      ]) {
        expect(find.text(removed), findsNothing);
      }
      await tester.tap(find.byKey(_expandKey));
      await tester.pumpAndSettle();
      for (final (String, int) row in <(String, int)>[
        ('train', 1),
        ('a', 2),
        ('missing', 3),
        ('b', 4),
      ]) {
        expect(
          find.descendant(of: _row(row.$1), matching: find.text('${row.$2}')),
          findsOneWidget,
        );
      }
      expect(find.text('Arrives at 10/2/2026 06:00'), findsOneWidget);
      expect(trip.activitiesOf(0).single.id, 'train');
      expect(trip.activities, hasLength(4));
      // HarmonyOS retains an animation velocity timer for 500 milliseconds.
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  testWidgets(
    'sheet header drags between extents without repainting the native route',
    (WidgetTester tester) async {
      _viewport(tester, const Size(800, 900));
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, extraStops: 20);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final DraggableScrollableSheet sheet = tester.widget(
        find.byKey(_sheetKey),
      );
      final int updates = native.updates.length;
      expect(sheet.controller!.size, closeTo(sheet.initialChildSize, 0.001));
      await tester.drag(find.byKey(_headerKey), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(sheet.controller!.size, closeTo(sheet.maxChildSize, 0.001));
      await tester.drag(find.byKey(_headerKey), const Offset(0, 650));
      await tester.pumpAndSettle();
      expect(sheet.controller!.size, closeTo(sheet.minChildSize, 0.001));
      expect(find.byKey(_headerKey), findsOneWidget);
      expect(native.updates.length, updates);
      expect(native.serviceCalls, isEmpty);
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  testWidgets(
    'route list drag expands the sheet and scrolls through the full itinerary',
    (WidgetTester tester) async {
      _viewport(tester, const Size(800, 900));
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, extraStops: 20);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final DraggableScrollableSheet sheet = tester.widget(
        find.byKey(_sheetKey),
      );
      final int updates = native.updates.length;
      await tester.drag(find.byKey(_listKey), const Offset(0, -650));
      await tester.pumpAndSettle();
      expect(sheet.controller!.size, closeTo(sheet.maxChildSize, 0.001));
      final Finder scrollable = find.descendant(
        of: find.byKey(_listKey),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        _row('extra-19'),
        250,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      expect(_row('extra-19').hitTestable(), findsOneWidget);
      final ListView list = tester.widget(find.byKey(_listKey));
      expect(list.controller!.offset, greaterThan(0));
      expect(sheet.controller!.size, closeTo(sheet.maxChildSize, 0.001));
      await tester.tap(find.byKey(_collapseKey));
      await tester.pumpAndSettle();
      expect(sheet.controller!.size, closeTo(sheet.minChildSize, 0.001));
      expect(list.controller!.offset, 0);
      await tester.tap(find.byKey(_expandKey));
      await tester.pumpAndSettle();
      expect(sheet.controller!.size, closeTo(sheet.maxChildSize, 0.001));
      expect(native.updates.length, updates);
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  testWidgets(
    'native and list selection agree while transport opens its original details',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(_expandKey));
      await tester.pumpAndSettle();
      await tester.tap(_row('a'));
      await tester.pumpAndSettle();
      expect((tester.widget(_row('a')) as ListTile).selected, isTrue);
      expect(native.updates.last['selectedMarkerId'], 'a');
      await native.event(tester, 'markerTapped', <String, Object>{
        'markerId': 'b',
      });
      await tester.pumpAndSettle();
      expect((tester.widget(_row('a')) as ListTile).selected, isFalse);
      expect((tester.widget(_row('b')) as ListTile).selected, isTrue);
      expect(native.updates.last['selectedMarkerId'], 'b');
      await tester.tap(_row('train'));
      await tester.pumpAndSettle();
      final TripActivityDetailPage detail = tester.widget(
        find.byType(TripActivityDetailPage),
      );
      expect(detail.activityId, 'train');
      expect(find.text('Departs at 10/1/2026 22:00'), findsOneWidget);
      expect(trip.activitiesOf(0).single.id, 'train');
      expect(native.serviceCalls, isEmpty);
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  testWidgets(
    'native errors recover and missing positions retain the day edit workflow',
    (WidgetTester tester) async {
      _viewport(tester, const Size(800, 900));
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(DailyRoutePreviewPage)),
      );
      await native.event(tester, 'mapStatus', <String, Object>{
        'status': 'error',
        'code': 'MAP_NETWORK_UNAVAILABLE',
      });
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorNetworkUnavailable), findsOneWidget);
      expect(find.text(l10n.routePreviewEditLocations), findsOneWidget);
      await native.event(tester, 'mapStatus', <String, Object>{
        'status': 'ready',
      });
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorNetworkUnavailable), findsNothing);
      await tester.tap(find.text(l10n.routePreviewEditLocations));
      await tester.pumpAndSettle();
      final DailyRouteEditPage editor = tester.widget(
        find.byType(DailyRouteEditPage),
      );
      expect(editor.dayIndex, 1);
      expect(editor.tripId, trip.id);
      Navigator.of(tester.element(find.byType(DailyRouteEditPage))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(DailyRoutePreviewPage), findsOneWidget);
      expect(trip.activities, hasLength(4));
      expect(trip.activitiesOf(0).single.id, 'train');
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  for (final (Locale, Size) layout in <(Locale, Size)>[
    (const Locale('en'), const Size(320, 640)),
    (const Locale('zh'), const Size(320, 640)),
    (const Locale('en'), const Size(640, 320)),
  ]) {
    testWidgets(
      'sheet controls and rows fit ${layout.$1.languageCode} ${layout.$2} with large text',
      (WidgetTester tester) async {
        _viewport(tester, layout.$2);
        final AppRepository repo = AppRepository();
        final Trip trip = _trip(repo, extraStops: 3);
        await tester.pumpWidget(
          _app(repo, trip, locale: layout.$1, textScale: 2),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(DailyRoutePreviewPage)),
        );
        expect(find.byTooltip(l10n.routePreviewExpandOrder), findsOneWidget);
        expect(find.byTooltip(l10n.routePreviewCollapseOrder), findsOneWidget);
        await tester.tap(find.byKey(_collapseKey));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byKey(_expandKey).hitTestable(), findsOneWidget);
        await tester.tap(find.byKey(_expandKey));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          _row('b'),
          100,
          scrollable: find.descendant(
            of: find.byKey(_listKey),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();
        expect(_row('b').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(native.serviceCalls, isEmpty);
      },
      variant: ohos,
    );
  }
}

Finder _row(String id) =>
    find.byKey(ValueKey<String>('route-preview-activity-$id'));

void _viewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(
  AppRepository repo,
  Trip trip, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => AppScope(
  repository: repo,
  child: MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: DailyRoutePreviewPage(tripId: trip.id, dayIndex: 1),
  ),
);

Trip _trip(AppRepository repo, {int extraStops = 0}) {
  final Trip trip = repo.createTrip(
    title: 'Journey',
    destination: 'City',
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 10, 2),
  );
  repo.saveDayActivities(trip.id, 0, <Activity>[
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
    <Activity>[
      Activity(id: 'a', dayIndex: 1, title: 'Museum A', time: '10:00'),
      Activity(
        id: 'missing',
        dayIndex: 1,
        title: 'Unlocated gallery',
        time: '12:00',
      ),
      Activity(id: 'b', dayIndex: 1, title: 'Museum B', time: '14:00'),
      for (int index = 0; index < extraStops; index++)
        Activity(
          id: 'extra-$index',
          dayIndex: 1,
          title: 'Stop $index',
          time: '16:00',
        ),
    ],
    placeLocationsByItemIndex: <int, TripPlaceCoordinates>{
      0: const TripPlaceCoordinates(longitude: 120.1, latitude: 30.2),
      2: const TripPlaceCoordinates(longitude: 120.3, latitude: 30.4),
      for (int index = 0; index < extraStops; index++)
        index + 3: TripPlaceCoordinates(
          longitude: 120.3 + index * 0.001,
          latitude: 30.4 + index * 0.001,
        ),
    },
    activityOrder: <String>[
      'train',
      'a',
      'missing',
      'b',
      for (int index = 0; index < extraStops; index++) 'extra-$index',
    ],
  );
  return trip;
}

class _MapHarness {
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final List<int> viewIds = <int>[];
  final List<Map<dynamic, dynamic>> updates = <Map<dynamic, dynamic>>[];
  final List<String> serviceCalls = <String>[];

  void install() {
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/storage'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      MethodCall call,
    ) async {
      final Map<dynamic, dynamic> args =
          call.arguments as Map<dynamic, dynamic>;
      if (call.method == 'create') {
        final int id = args['id'] as int;
        viewIds.add(id);
        return id + 100;
      }
      if (call.method == 'resize') {
        return <String, Object>{
          'width': (args['width'] as num).round(),
          'height': (args['height'] as num).round(),
        };
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/view'),
      (MethodCall call) async {
        if (call.method == 'updateMap') {
          updates.add(call.arguments as Map<dynamic, dynamic>);
        }
        return null;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/service'),
      (MethodCall call) async {
        serviceCalls.add(call.method);
        return null;
      },
    );
  }

  Future<void> event(
    WidgetTester tester,
    String method,
    Map<String, Object> payload,
  ) async {
    unawaited(
      messenger.handlePlatformMessage(
        'tripwise/map/view',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall(method, <String, Object>{
            'viewId': viewIds.last,
            ...payload,
          }),
        ),
        null,
      ),
    );
    await tester.pump();
  }

  void uninstall() {
    for (final MethodChannel channel in <MethodChannel>[
      const MethodChannel('tripwise/storage'),
      const MethodChannel('tripwise/map/view'),
      const MethodChannel('tripwise/map/service'),
      SystemChannels.platform_views,
    ]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
  }
}
