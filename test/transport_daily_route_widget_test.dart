import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/pages/trip_detail_page.dart';
import 'package:tripwise/services/transport_schedule_service.dart';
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

  testWidgets('itinerary shows departure and arrival in their daily sections', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _nightTrip(repo);
    await tester.pumpWidget(_app(repo, TripDetailPage(tripId: trip.id)));
    await tester.pumpAndSettle();
    for (final (int, String, String) day in <(int, String, String)>[
      (0, '22:00', '06:00'),
      (1, '06:00', '22:00'),
    ]) {
      final Finder section = _section(day.$1);
      await tester.dragUntilVisible(
        section,
        find.byType(ListView).first,
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: section, matching: find.text('Night train')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: section, matching: find.textContaining(day.$2)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: section, matching: find.textContaining(day.$3)),
        findsNothing,
      );
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(section),
      );
      expect(
        find.descendant(of: section, matching: find.text(l10n.routeEmptyDay)),
        findsNothing,
      );
    }
    repo.removeActivity(trip.id, 'train');
    await tester.pumpAndSettle();
    expect(find.text('Night train'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final bool withOwnedStop in <bool>[false, true]) {
    testWidgets(
      'arrival-day save preserves one original transport, owned stop: $withOwnedStop',
      (WidgetTester tester) async {
        final AppRepository repo = AppRepository();
        final Trip trip = _nightTrip(repo);
        if (withOwnedStop) {
          repo.addActivity(trip.id, 1, 'Museum', '10:00');
        }
        await _openArrivalEditor(tester, repo, trip);
        final Finder linked = _linked();
        expect(linked, findsOneWidget);
        expect(
          find.descendant(of: linked, matching: find.textContaining('06:00')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: linked, matching: find.byType(Dismissible)),
          findsNothing,
        );
        expect(
          find.descendant(
            of: linked,
            matching: find.byType(ReorderableDragStartListener),
          ),
          findsOneWidget,
        );
        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(DailyRouteEditPage)),
        );
        expect(find.text(l10n.routeEmptyDay), findsNothing);
        await tester.tap(find.text(l10n.commonSave));
        await tester.pumpAndSettle();
        expect(find.text('Open arrival editor'), findsOneWidget);
        expect(
          trip.activities.where((Activity a) => a.id == 'train'),
          hasLength(1),
        );
        expect(trip.activitiesOf(0).single.id, 'train');
        expect(trip.activitiesOf(0).single.arrivalDate, DateTime(2026, 10, 2));
        expect(trip.activitiesOf(1), hasLength(withOwnedStop ? 1 : 0));
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('linked entry edits and deletes through the original day', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _nightTrip(repo);
    await _openArrivalEditor(tester, repo, trip);
    await tester.tap(
      find.byKey(const ValueKey<String>('linked-transport-edit-1-train')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DailyRouteEditPage>(find.byType(DailyRouteEditPage))
          .dayIndex,
      0,
    );
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    final Finder arrival = find.byWidgetPredicate(
      (Widget widget) =>
          widget is TextField && widget.decoration?.labelText == 'Arrival time',
    );
    await tester.ensureVisible(arrival);
    await tester.enterText(arrival, '06:30');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DailyRouteEditPage>(find.byType(DailyRouteEditPage))
          .dayIndex,
      1,
    );
    expect(trip.activities.single.arrivalTime, '06:30');
    expect(
      find.descendant(of: _linked(), matching: find.textContaining('06:30')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('linked-transport-edit-1-train')),
    );
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(DailyRouteEditPage)),
    );
    await tester.tap(find.byTooltip(l10n.routeDeleteStop));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.commonSave));
    await tester.pumpAndSettle();
    expect(trip.activities, isEmpty);
    expect(_linked(), findsNothing);
    expect(find.text(l10n.routeEmptyDay), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'itinerary editing retains owner reorder indexes and linked rows',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _nightTrip(repo);
      repo.addActivity(trip.id, 0, 'Museum', '10:00');
      trip.activities.first
        ..departureDate = DateTime(2026, 10, 2)
        ..arrivalDate = DateTime(2026, 10, 3);
      trip.endDate = DateTime(2026, 10, 3);
      await tester.pumpWidget(_app(repo, TripDetailPage(tripId: trip.id)));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripDetailPage)),
      );
      await tester.tap(find.text(l10n.tripDetailEdit));
      await tester.pumpAndSettle();
      final Finder ownerList = find.descendant(
        of: _section(0),
        matching: find.byType(ReorderableListView),
      );
      await tester.dragUntilVisible(
        ownerList,
        find.byType(ListView).first,
        const Offset(0, -180),
      );
      final ReorderableListView list = tester.widget(ownerList);
      expect(list.itemCount, 2);
      list.onReorder(0, 2);
      await tester.pumpAndSettle();
      expect(trip.activitiesOf(0).map((Activity a) => a.title), <String>[
        'Night train',
        'Museum',
      ]);
      expect(
        TransportScheduleService.activitiesForDay(
          trip,
          0,
          includeOwned: true,
        ).map((Activity a) => a.title),
        <String>['Museum', 'Night train'],
      );
      final Finder linked = _linked();
      await tester.dragUntilVisible(
        linked,
        find.byType(ListView).first,
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      expect(linked, findsOneWidget);
      expect(
        find.ancestor(of: linked, matching: find.byType(Dismissible)),
        findsNothing,
      );
      expect(
        find.descendant(
          of: linked,
          matching: find.byType(ReorderableDragStartListener),
        ),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('linked-transport-edit-1-train')),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DailyRouteEditPage>(find.byType(DailyRouteEditPage))
            .dayIndex,
        0,
      );
      expect(trip.activities, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _section(int day) => find.byKey(ValueKey<String>('day-section-$day'));

Finder _linked() =>
    find.byKey(const ValueKey<String>('linked-transport-1-train'));

Trip _nightTrip(AppRepository repo) {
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
  return trip;
}

Future<void> _openArrivalEditor(
  WidgetTester tester,
  AppRepository repo,
  Trip trip,
) async {
  await tester.pumpWidget(
    _app(
      repo,
      Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    DailyRouteEditPage(tripId: trip.id, dayIndex: 1),
              ),
            ),
            child: const Text('Open arrival editor'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open arrival editor'));
  await tester.pumpAndSettle();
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
