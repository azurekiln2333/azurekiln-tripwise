import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/services/petal_map_service.dart';
import 'package:tripwise/widgets/petal_map_view.dart';
import 'package:tripwise/widgets/petal_places_map_panel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _NativeMapHarness native;
  final TargetPlatformVariant ohos = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.ohos,
  });

  setUp(() {
    native = _NativeMapHarness()..install();
  });
  tearDown(() {
    native.uninstall();
  });

  for (final String status in <String>['error', 'ready']) {
    testWidgets('native $status before platform create reply reaches the map', (
      WidgetTester tester,
    ) async {
      native.delayCreate = true;
      final List<String> errors = <String>[];
      int readyCount = 0;
      await tester.pumpWidget(
        _mapApp(errors: errors, onReady: () => readyCount++),
      );
      await tester.pump();
      expect(find.byType(OhosView), findsOneWidget);
      final int id = native.createdIds.single;
      await native.status(tester, id + 1000, 'error', code: 'MAP_NOT_ENABLED');
      await native.status(tester, id, status, code: 'MAP_AUTH_FAILED');
      expect(errors, isEmpty);
      expect(readyCount, 0);
      native.finishCreate(id);
      await tester.pumpAndSettle();
      if (status == 'error') {
        expect(errors, <String>['MAP_AUTH_FAILED']);
        expect(readyCount, 0);
      } else {
        expect(errors, isEmpty);
        expect(readyCount, 1);
      }
      expect(native.updates.single.viewId, id);
      expect(tester.takeException(), isNull);
    }, variant: ohos);
  }

  testWidgets('only the latest early status survives native creation', (
    WidgetTester tester,
  ) async {
    native.delayCreate = true;
    final List<String> errors = <String>[];
    int readyCount = 0;
    await tester.pumpWidget(
      _mapApp(errors: errors, onReady: () => readyCount++),
    );
    await tester.pump();
    final int id = native.createdIds.single;
    await native.status(tester, id, 'error', code: 'MAP_NETWORK_UNAVAILABLE');
    await native.status(tester, id, 'ready');
    native.finishCreate(id);
    await tester.pumpAndSettle();
    expect(errors, isEmpty);
    expect(readyCount, 1);
    expect(tester.takeException(), isNull);
  }, variant: ohos);

  testWidgets(
    'superseded native update failure does not overwrite newer data',
    (WidgetTester tester) async {
      native.delayUpdate = true;
      final List<String> errors = <String>[];
      await tester.pumpWidget(_mapApp(errors: errors));
      await tester.pumpAndSettle();
      expect(native.updates, hasLength(1));
      await tester.pumpWidget(_mapApp(errors: errors, name: 'Updated museum'));
      await tester.pump();
      expect(native.updates, hasLength(2));
      native.updates.last.reply.complete();
      await tester.pump();
      native.updates.first.reply.completeError(
        PlatformException(code: 'MAP_NETWORK_UNAVAILABLE'),
      );
      await tester.pumpAndSettle();
      expect(errors, isEmpty);
      final Map<dynamic, dynamic> markers =
          (native.updates.last.arguments['markers'] as List<dynamic>).single
              as Map<dynamic, dynamic>;
      expect(markers['name'], 'Updated museum');
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );

  testWidgets('native ready supersedes an earlier pending update failure', (
    WidgetTester tester,
  ) async {
    native.delayUpdate = true;
    final List<String> errors = <String>[];
    int readyCount = 0;
    await tester.pumpWidget(
      _mapApp(errors: errors, onReady: () => readyCount++),
    );
    await tester.pumpAndSettle();
    await native.status(tester, native.createdIds.single, 'ready');
    native.updates.single.reply.completeError(
      PlatformException(code: 'MAP_UNAVAILABLE'),
    );
    await tester.pumpAndSettle();
    expect(readyCount, 1);
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
  }, variant: ohos);

  testWidgets('disposed map ignores late native update failure', (
    WidgetTester tester,
  ) async {
    native.delayUpdate = true;
    final List<String> errors = <String>[];
    await tester.pumpWidget(_mapApp(errors: errors));
    await tester.pumpAndSettle();
    final int id = native.createdIds.single;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(native.disposedIds, contains(id));
    native.updates.single.reply.completeError(
      PlatformException(code: 'MAP_VIEW_NOT_FOUND'),
    );
    await tester.pumpAndSettle();
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
  }, variant: ohos);

  testWidgets(
    'discovery keeps POI results while native error recovers to ready',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        _app(const PetalPlacesMapPanel(initialQuery: 'Museum')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OhosView), findsOneWidget);
      expect(find.text('Museum result'), findsOneWidget);
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(PetalPlacesMapPanel)),
      );
      final int id = native.createdIds.single;
      await native.status(tester, id, 'error', code: 'MAP_UNAVAILABLE');
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorUnavailable), findsOneWidget);
      expect(find.text('Museum result'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Another museum');
      await tester.tap(find.byTooltip(l10n.mapSearchButton));
      await tester.pumpAndSettle();
      expect(find.text('Museum result'), findsOneWidget);
      expect(find.text(l10n.mapErrorUnavailable), findsOneWidget);
      await native.status(tester, id, 'ready');
      await tester.pumpAndSettle();
      expect(find.text(l10n.mapErrorUnavailable), findsNothing);
      expect(find.text('Museum result'), findsOneWidget);
      final PetalMapView map = tester.widget(find.byType(PetalMapView));
      expect(map.markers.single.id, 'museum-poi');
      expect(map.markers.single.longitude, 120.1);
      expect(tester.takeException(), isNull);
    },
    variant: ohos,
  );
}

Widget _mapApp({
  required List<String> errors,
  VoidCallback? onReady,
  String name = 'Museum',
}) => _app(
  PetalMapView(
    markers: <PetalMapMarker>[
      PetalMapMarker(
        id: 'museum',
        name: name,
        longitude: 120.1,
        latitude: 30.2,
      ),
    ],
    initialCenter: const PetalMapCoordinate(longitude: 120.1, latitude: 30.2),
    onMapError: errors.add,
    onMapReady: onReady,
  ),
);

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

class _PendingUpdate {
  _PendingUpdate(this.arguments);

  final Map<dynamic, dynamic> arguments;
  final Completer<void> reply = Completer<void>();

  int get viewId => arguments['viewId'] as int;
}

class _NativeMapHarness {
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final List<int> createdIds = <int>[];
  final List<int> disposedIds = <int>[];
  final Map<int, Completer<int>> creationReplies = <int, Completer<int>>{};
  final List<_PendingUpdate> updates = <_PendingUpdate>[];
  bool delayCreate = false;
  bool delayUpdate = false;

  void install() {
    messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
      MethodCall call,
    ) async {
      final Map<dynamic, dynamic> arguments =
          call.arguments as Map<dynamic, dynamic>;
      if (call.method == 'create') {
        final int id = arguments['id'] as int;
        createdIds.add(id);
        final Completer<int> reply = Completer<int>();
        creationReplies[id] = reply;
        if (!delayCreate) reply.complete(id + 100);
        return reply.future;
      }
      if (call.method == 'dispose') {
        disposedIds.add(arguments['id'] as int);
      }
      if (call.method == 'resize') {
        return <String, Object>{
          'width': (arguments['width'] as num).round(),
          'height': (arguments['height'] as num).round(),
        };
      }
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/view'),
      (MethodCall call) async {
        if (call.method != 'updateMap') return;
        final _PendingUpdate update = _PendingUpdate(
          call.arguments as Map<dynamic, dynamic>,
        );
        updates.add(update);
        if (!delayUpdate) update.reply.complete();
        return update.reply.future;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('tripwise/map/service'),
      (MethodCall call) async => <String, Object>{
        'places': <Map<String, Object>>[
          <String, Object>{
            'id': 'museum-poi',
            'name': 'Museum result',
            'longitude': 120.1,
            'latitude': 30.2,
          },
        ],
      },
    );
  }

  void finishCreate(int id) => creationReplies[id]!.complete(id + 100);

  Future<void> status(
    WidgetTester tester,
    int id,
    String status, {
    String code = '',
  }) async {
    unawaited(
      messenger.handlePlatformMessage(
        'tripwise/map/view',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('mapStatus', <String, Object>{
            'viewId': id,
            'status': status,
            'code': code,
          }),
        ),
        null,
      ),
    );
    await tester.pump();
  }

  void uninstall() {
    for (final MethodChannel channel in <MethodChannel>[
      SystemChannels.platform_views,
      const MethodChannel('tripwise/map/view'),
      const MethodChannel('tripwise/map/service'),
    ]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
  }
}
