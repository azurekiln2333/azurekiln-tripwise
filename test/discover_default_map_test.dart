import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/main.dart';
import 'package:tripwise/pages/discover_page.dart';
import 'package:tripwise/widgets/app_scope.dart';
import 'package:tripwise/widgets/petal_map_view.dart';
import 'package:tripwise/widgets/petal_places_map_panel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  int searches = 0;
  int locations = 0;
  setUp(() {
    searches = 0;
    locations = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/map/service'), (
          MethodCall call,
        ) async {
          if (call.method == 'searchPlaces') {
            searches++;
            return <String, Object>{'places': <Object>[]};
          }
          if (call.method == 'currentLocation') {
            locations++;
            return <String, Object>{'longitude': 120.0, 'latitude': 30.0};
          }
          if (call.method == 'nearbyAttractions') {
            searches++;
            return <String, Object>{
              'places': <Object>[
                <String, Object>{
                  'id': 'nearby-spot',
                  'name': 'Nearby spot',
                  'longitude': 120.01,
                  'latitude': 30.01,
                },
              ],
            };
          }
          return null;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          (_) async => null,
        );
  });
  tearDown(() {
    for (final String channel in <String>[
      'tripwise/map/service',
      'tripwise/storage',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), null);
    }
  });

  testWidgets('Discover opens on the map without the destination cards', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(_app(const DiscoverPage()));
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(DiscoverPage)),
    );
    expect(find.byType(PetalPlacesMapPanel), findsOneWidget);
    expect(find.byType(PetalMapView), findsOneWidget);
    expect(tester.getSize(find.byType(PetalMapView)).height, greaterThan(100));
    expect(find.byType(Card), findsNothing);
    expect(find.byTooltip(l10n.discoverShowCatalog), findsNothing);
    expect(find.byTooltip(l10n.discoverShowMap), findsNothing);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(find.text('Nearby spot'), findsOneWidget);
    expect(find.byTooltip(l10n.mapLocateNearby), findsOneWidget);
    expect(find.byTooltip(l10n.mapSearchButton), findsOneWidget);
    expect(searches, greaterThan(0));
    expect(locations, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home initializes Discover map on first visit and retains it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(const HomeShell()));
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(HomeShell)),
    );
    expect(find.byType(PetalPlacesMapPanel, skipOffstage: false), findsNothing);
    expect(searches, 0);

    await tester.tap(find.text(l10n.discoverTab).last);
    await tester.pumpAndSettle();
    expect(find.byType(PetalPlacesMapPanel), findsOneWidget);
    expect(find.byType(PetalMapView), findsOneWidget);
    expect(searches, greaterThan(0));
    final int firstVisitSearches = searches;

    await tester.tap(find.text(l10n.tripsTab).last);
    await tester.pumpAndSettle();
    expect(
      find.byType(PetalPlacesMapPanel, skipOffstage: false),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.discoverTab).last);
    await tester.pumpAndSettle();
    expect(find.byType(PetalMapView), findsOneWidget);
    expect(searches, firstVisitSearches);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(Widget home) => AppScope(
  repository: AppRepository(),
  child: MaterialApp(
    locale: const Locale('zh'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  ),
);
