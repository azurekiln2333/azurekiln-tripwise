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

  for (final int arrivalDay in <int>[2, 3]) {
    testWidgets(
      'linked ${arrivalDay == 2 ? 'arrival' : 'in-transit'} transport drag saves, reopens and cancels independently',
      (WidgetTester tester) async {
        _largeView(tester);
        final AppRepository repo = AppRepository();
        final Trip trip = _trip(repo, arrivalDay: arrivalDay);
        final Map<String, dynamic> source = trip.activities.first.toJson();
        await _openEditor(tester, repo, trip);
        await _dragRoute(tester, 'train', 'museum', after: true);
        _expectRouteBefore(tester, 'museum', 'train');
        expect(trip.dayActivityOrder, isEmpty);
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(trip.dayActivityOrder[1], <String>['museum', 'train']);
        expect(trip.dayActivityOrder[0], isNull);
        expect(trip.activities.first.toJson(), source);
        expect(trip.activities, hasLength(2));

        await tester.tap(find.text('Open day editor'));
        await tester.pumpAndSettle();
        _expectRouteBefore(tester, 'museum', 'train');
        await _dragRoute(tester, 'train', 'museum', after: false);
        _expectRouteBefore(tester, 'train', 'museum');
        expect(trip.dayActivityOrder[1], <String>['museum', 'train']);
        Navigator.of(tester.element(find.byType(DailyRouteEditPage))).pop();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open day editor'));
        await tester.pumpAndSettle();
        _expectRouteBefore(tester, 'museum', 'train');
        expect(trip.activities.first.toJson(), source);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'new and removed drafts share a stable sortable list with transport',
    (WidgetTester tester) async {
      _largeView(tester);
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Map<String, dynamic> source = trip.activities.first.toJson();
      await _openEditor(tester, repo, trip);
      final String garden = await _addDraft(tester, 'New garden');
      final String temporary = await _addDraft(tester, 'Temporary stop');
      expect(garden, isNot(temporary));
      expect(garden, isNotEmpty);
      await _deleteDraft(tester, 'museum');
      await _deleteDraft(tester, temporary);
      await _dragRoute(tester, 'train', garden, after: true);
      _expectRouteBefore(tester, garden, 'train');
      expect(trip.activitiesOf(1).single.id, 'museum');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(trip.activities, hasLength(2));
      expect(trip.activities.first.toJson(), source);
      expect(trip.activitiesOf(1).single.id, garden);
      expect(trip.activitiesOf(1).single.title, 'New garden');
      expect(trip.dayActivityOrder[1], <String>[garden, 'train']);
      await tester.tap(find.text('Open day editor'));
      await tester.pumpAndSettle();
      _expectRouteBefore(tester, garden, 'train');
      expect(
        find.byKey(ValueKey<String>('route-item-$temporary')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('route-item-museum')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('itinerary linked drag persists only the viewed day order', (
    WidgetTester tester,
  ) async {
    _largeView(tester);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final List<Map<String, dynamic>> records = trip.activities
        .map((Activity a) => a.toJson())
        .toList();
    await tester.pumpWidget(_app(repo, TripDetailPage(tripId: trip.id)));
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(TripDetailPage)),
    );
    await tester.tap(find.text(l10n.tripDetailEdit));
    await tester.pumpAndSettle();
    final Finder train = find.byKey(
      const ValueKey<String>('daily-drag-1-train'),
    );
    final Finder museum = find.byKey(
      const ValueKey<String>('daily-drag-1-museum'),
    );
    await tester.ensureVisible(museum);
    await tester.pumpAndSettle();
    await _pointerDrag(tester, train, museum, after: true);
    expect(trip.dayActivityOrder[1], <String>['museum', 'train']);
    expect(trip.dayActivityOrder[0], isNull);
    expect(
      TransportScheduleService.activitiesForDay(
        trip,
        1,
      ).map((Activity a) => a.id),
      <String>['museum', 'train'],
    );
    expect(trip.activities.map((Activity a) => a.toJson()), records);
    expect(tester.getTopLeft(museum).dy, lessThan(tester.getTopLeft(train).dy));
    await _pointerDrag(tester, train, museum, after: false);
    expect(trip.dayActivityOrder[1], <String>['train', 'museum']);
    expect(trip.activities.map((Activity a) => a.toJson()), records);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'source editor return retains staged owned drafts and drag order',
    (WidgetTester tester) async {
      _largeView(tester);
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, arrivalDay: 3);
      await _openEditor(tester, repo, trip);
      final String garden = await _addDraft(tester, 'New garden');
      await _dragRoute(tester, 'train', 'museum', after: true);
      final Finder museum = find.byKey(
        const ValueKey<String>('route-stop-1-museum'),
      );
      await tester.tap(museum);
      await tester.pumpAndSettle();
      AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(DailyRouteEditPage)),
      );
      final Finder title = _field(l10n.routeTypeActivity);
      await tester.ensureVisible(title);
      await tester.enterText(title, 'Renamed museum');
      await tester.tap(museum);
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('linked-transport-edit-1-train')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      l10n = AppLocalizations.of(
        tester.element(find.byType(DailyRouteEditPage)),
      );
      await tester.enterText(_field(l10n.routeTypeTransport), 'Updated train');
      final Finder arrivalDate = find.byKey(
        const ValueKey<String>('transport-arrival-date-train'),
      );
      await tester.ensureVisible(arrivalDate);
      await tester.tap(arrivalDate);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('2'),
        ),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      _expectRouteBefore(tester, 'museum', 'train');
      _expectRouteBefore(tester, 'train', garden);
      expect(find.textContaining('Renamed museum'), findsOneWidget);
      expect(find.text('Updated train'), findsOneWidget);
      expect(trip.dayActivityOrder[1], isNull);
      expect(trip.activitiesOf(1).single.title, 'Museum');
      expect(trip.activitiesOf(0).single.arrivalDate, DateTime(2026, 10, 2));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(trip.dayActivityOrder[1], <String>['museum', 'train', garden]);
      expect(trip.activitiesOf(1).map((Activity a) => a.title), <String>[
        'Renamed museum',
        'New garden',
      ]);
      expect(
        trip.activities.where((Activity a) => a.type == ActivityType.transport),
        hasLength(1),
      );
      expect(tester.takeException(), isNull);
    },
  );
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

void _largeView(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _dragRoute(
  WidgetTester tester,
  String source,
  String target, {
  required bool after,
}) => _pointerDrag(
  tester,
  find.byKey(ValueKey<String>('route-drag-1-$source')),
  find.byKey(ValueKey<String>('route-drag-1-$target')),
  after: after,
);

Future<void> _pointerDrag(
  WidgetTester tester,
  Finder source,
  Finder target, {
  required bool after,
}) async {
  await tester.ensureVisible(source);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  final Offset start = tester.getCenter(source);
  final Offset end = Offset(
    start.dx,
    tester.getCenter(target).dy + (after ? -10 : -55),
  );
  final TestGesture gesture = await tester.startGesture(start);
  await tester.pump(const Duration(milliseconds: 100));
  await gesture.moveBy(Offset(0, after ? 24 : -24));
  await tester.pump(const Duration(milliseconds: 100));
  for (int step = 1; step <= 12; step++) {
    await gesture.moveTo(Offset.lerp(start, end, step / 12)!);
    await tester.pump(const Duration(milliseconds: 30));
  }
  await tester.pump(const Duration(milliseconds: 700));
  await gesture.up();
  await tester.pumpAndSettle();
}

void _expectRouteBefore(WidgetTester tester, String first, String second) =>
    expect(
      tester.getTopLeft(find.byKey(ValueKey<String>('route-item-$first'))).dy,
      lessThan(
        tester
            .getTopLeft(find.byKey(ValueKey<String>('route-item-$second')))
            .dy,
      ),
    );

Future<String> _addDraft(WidgetTester tester, String name) async {
  final AppLocalizations l10n = AppLocalizations.of(
    tester.element(find.byType(DailyRouteEditPage)),
  );
  await tester.ensureVisible(find.text(l10n.routeAddAttraction));
  await tester.tap(find.text(l10n.routeAddAttraction));
  await tester.pumpAndSettle();
  final Finder title = find.byWidgetPredicate(
    (Widget widget) =>
        widget is TextField &&
        widget.decoration?.labelText == l10n.routeTypeActivity,
  );
  await tester.ensureVisible(title);
  await tester.enterText(title, name);
  await tester.pumpAndSettle();
  final Finder row = find.byWidgetPredicate(
    (Widget widget) =>
        widget is ListTile &&
        widget.title is Text &&
        ((widget.title! as Text).data?.contains(name) ?? false),
  );
  final String key =
      (tester.widget<ListTile>(row).key! as ValueKey<String>).value;
  final String id = key.substring('route-stop-1-'.length);
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
  return id;
}

Future<void> _deleteDraft(WidgetTester tester, String id) async {
  final AppLocalizations l10n = AppLocalizations.of(
    tester.element(find.byType(DailyRouteEditPage)),
  );
  final Finder button = find.descendant(
    of: find.byKey(ValueKey<String>('route-stop-1-$id')),
    matching: find.byTooltip(l10n.routeDeleteStop),
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Trip _trip(AppRepository repo, {int arrivalDay = 2}) {
  final Trip trip = repo.createTrip(
    title: 'Journey',
    destination: 'City',
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 10, arrivalDay),
  );
  repo.saveDayActivities(trip.id, 0, <Activity>[
    Activity(
      id: 'train',
      dayIndex: 0,
      title: 'Night train',
      type: ActivityType.transport,
      departureDate: DateTime(2026, 10, 1),
      arrivalDate: DateTime(2026, 10, arrivalDay),
      departureTime: '22:00',
      arrivalTime: '06:00',
    ),
  ]);
  repo.saveDayActivities(trip.id, 1, <Activity>[
    Activity(id: 'museum', dayIndex: 1, title: 'Museum', time: '10:00'),
  ]);
  return trip;
}

Future<void> _openEditor(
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
            child: const Text('Open day editor'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open day editor'));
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
