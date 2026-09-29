import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/widgets/app_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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

  testWidgets(
    'adding one packing item closes the dialog without an exception',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = repo.createTrip(
        title: 'Packing trip',
        destination: 'City',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 2),
      );
      await tester.pumpWidget(
        AppScope(
          repository: repo,
          child: MaterialApp(
            locale: const Locale('zh', 'CN'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: TripDetailPage(tripId: trip.id),
          ),
        ),
      );
      await tester.pumpAndSettle();
      DefaultTabController.of(tester.element(find.byType(TabBar))).animateTo(5);
      await tester.pumpAndSettle();

      await tester.tap(find.text('添加行李'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '雨伞');
      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();

      expect(trip.packing.single.name, '雨伞');
      expect(find.text('雨伞'), findsOneWidget);
      await tester.tap(find.text('添加行李'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '充电器');
      await tester.tap(find.text('确定'));
      await tester.pumpAndSettle();

      expect(trip.packing.map((PackItem item) => item.name), <String>[
        '雨伞',
        '充电器',
      ]);
      expect(find.text('充电器'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('packing grid confirms swipe deletion and updates progress', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = repo.createTrip(
      title: 'Packing trip',
      destination: 'City',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addPackingItem(trip.id, '雨伞');
    repo.addPackingItem(trip.id, '充电器');
    await tester.pumpWidget(
      AppScope(
        repository: repo,
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TripDetailPage(tripId: trip.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    DefaultTabController.of(tester.element(find.byType(TabBar))).animateTo(5);
    await tester.pumpAndSettle();

    final Finder umbrella = find.byKey(ValueKey<String>(trip.packing.first.id));
    final Finder charger = find.byKey(ValueKey<String>(trip.packing.last.id));
    expect(tester.getTopLeft(umbrella).dy, tester.getTopLeft(charger).dy);
    expect(
      tester.getTopLeft(umbrella).dx,
      lessThan(tester.getTopLeft(charger).dx),
    );
    await tester.tap(
      find.descendant(of: umbrella, matching: find.byType(Checkbox)),
    );
    await tester.pumpAndSettle();
    expect(trip.packing.first.done, isTrue);
    expect(find.text('50%'), findsOneWidget);

    await tester.drag(umbrella, const Offset(-40, 0));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(trip.packing.length, 2);

    await tester.drag(umbrella, const Offset(-140, 0));
    await tester.pumpAndSettle();
    expect(find.text('确定删除「雨伞」吗？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(trip.packing.length, 2);
    expect(find.text('雨伞'), findsOneWidget);

    await tester.drag(umbrella, const Offset(-140, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(trip.packing.map((PackItem item) => item.name), <String>['充电器']);
    expect(find.text('雨伞'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('packing adapts to narrow enlarged text', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = repo.createTrip(
      title: 'Packing trip',
      destination: 'City',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 2),
    );
    repo.addPackingItem(trip.id, 'Sunscreen and personal care items');
    repo.addPackingItem(trip.id, 'Portable charger and spare cable');
    await tester.pumpWidget(
      AppScope(
        repository: repo,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (BuildContext context, Widget? child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: TripDetailPage(tripId: trip.id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    DefaultTabController.of(tester.element(find.byType(TabBar))).animateTo(5);
    await tester.pumpAndSettle();

    final Finder first = find.byKey(ValueKey<String>(trip.packing.first.id));
    final Finder second = find.byKey(ValueKey<String>(trip.packing.last.id));
    expect(
      tester.getTopLeft(second).dy,
      greaterThan(tester.getTopLeft(first).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
