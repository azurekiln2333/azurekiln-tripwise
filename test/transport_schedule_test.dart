import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/services/transport_schedule_service.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart' show AppScope;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('en'));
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

  test('transport dates normalize and survive JSON; legacy stays same day', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final Activity activity = _transport()
      ..departureDate = DateTime(2026, 10, 1, 22)
      ..arrivalDate = DateTime(2026, 10, 3, 6);
    final Activity restored = Activity.fromJson(activity.toJson());
    expect(restored.departureDate, DateTime(2026, 10, 1));
    expect(restored.arrivalDate, DateTime(2026, 10, 3));
    expect(restored.departureTime, '22:00');
    expect(restored.arrivalTime, '06:00');
    final Map<String, dynamic> legacy = activity.toJson()
      ..remove('departureDate')
      ..remove('arrivalDate');
    final Activity old = Activity.fromJson(legacy)..dayIndex = 2;
    expect(old.departureDate, isNull);
    expect(old.arrivalDate, isNull);
    expect(
      TransportScheduleService.departureDate(trip, old),
      DateTime(2026, 10, 3),
    );
    expect(
      TransportScheduleService.arrivalDate(trip, old),
      DateTime(2026, 10, 3),
    );
    expect(
      TransportScheduleService.format(trip, old, locale: 'en'),
      '22:00 - 06:00',
    );
    expect(
      TransportScheduleService.format(trip, restored, locale: 'en'),
      '10/1/2026 22:00 - 10/3/2026 06:00',
    );
    expect(TransportScheduleService.dateTime(DateTime(2026), '24:00'), isNull);
    expect(TransportScheduleService.dateTime(DateTime(2026), '06:70'), isNull);
  });

  test(
    'day saves, backup, share, copies and templates retain transport dates',
    () async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.saveDayActivities(trip.id, 0, <Activity>[
        _transport()
          ..departureDate = DateTime(2026, 10, 1)
          ..arrivalDate = DateTime(2026, 10, 3),
      ]);
      expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 3));
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(repo.exportJson()), isNull);
      expect(
        restored.trips.single.activities.single.departureDate,
        DateTime(2026, 10, 1),
      );
      expect(
        restored.trips.single.activities.single.arrivalDate,
        DateTime(2026, 10, 3),
      );
      final Trip shared = TripShareService.decodeBundle(
        TripShareService.encodeBundle(trip),
      ).trip;
      expect(shared.activities.single.arrivalDate, DateTime(2026, 10, 3));
      final Trip copy = repo.duplicateTrip(
        trip.id,
        startDate: DateTime(2026, 11, 1),
      )!;
      expect(copy.activities.single.departureDate, DateTime(2026, 11, 1));
      expect(copy.activities.single.arrivalDate, DateTime(2026, 11, 3));
      final TripTemplate template = repo.saveTripAsTemplate(trip.id)!;
      final Trip reused = repo.createTripFromTemplate(
        template.id,
        startDate: DateTime(2027, 1, 1),
      )!;
      expect(reused.activities.single.departureDate, DateTime(2027, 1, 1));
      expect(reused.activities.single.arrivalDate, DateTime(2027, 1, 3));
      expect(
        template.snapshot.activities.single.arrivalDate,
        DateTime(2026, 10, 3),
      );
      expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 3));
    },
  );

  test(
    'moving, swapping and changing trip dates preserve the transport span',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.addActivity(
        trip.id,
        0,
        'Night train',
        null,
        type: ActivityType.transport,
        departureDate: DateTime(2026, 10, 1),
        arrivalDate: DateTime(2026, 10, 2),
        departureTime: '22:00',
        arrivalTime: '06:00',
      );
      final Activity train = trip.activities.single;
      repo.moveActivity(trip.id, train.id, 1);
      expect(train.departureDate, DateTime(2026, 10, 2));
      expect(train.arrivalDate, DateTime(2026, 10, 3));
      repo.swapDayActivities(trip.id, 1, 2);
      expect(train.departureDate, DateTime(2026, 10, 3));
      expect(train.arrivalDate, DateTime(2026, 10, 4));
      repo.applyPaceMode(trip.id, comfortable: true);
      expect(train.departureDate, DateTime(2026, 10, 1));
      expect(train.arrivalDate, DateTime(2026, 10, 2));
      repo.updateTrip(
        trip.id,
        title: trip.title,
        destination: trip.destination,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 4),
        note: '',
      );
      expect(train.departureDate, DateTime(2026, 12, 1));
      expect(train.arrivalDate, DateTime(2026, 12, 2));
    },
  );

  testWidgets(
    'night train selects tomorrow, saves and reopens with both dates',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.saveDayActivities(trip.id, 0, <Activity>[_transport()]);
      await _openEditor(tester, repo, trip);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      final Finder arrivalDate = find.byKey(
        const ValueKey<String>('transport-arrival-date-train'),
      );
      await tester.dragUntilVisible(
        arrivalDate,
        find.byType(Scrollable).first,
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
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
      expect(find.text('Open editor'), findsOneWidget);
      expect(trip.activities.single.departureDate, DateTime(2026, 10, 1));
      expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 2));
      expect(trip.activities.single.departureTime, '22:00');
      expect(trip.activities.single.arrivalTime, '06:00');
      await tester.tap(find.text('Open editor'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      final MaterialLocalizations dates = MaterialLocalizations.of(
        tester.element(find.byType(DailyRouteEditPage)),
      );
      expect(
        find.text(dates.formatCompactDate(DateTime(2026, 10, 1))),
        findsOneWidget,
      );
      expect(
        find.text(dates.formatCompactDate(DateTime(2026, 10, 2))),
        findsOneWidget,
      );
      expect(_field(tester, 'Departure time').controller!.text, '22:00');
      expect(_field(tester, 'Arrival time').controller!.text, '06:00');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('earlier arrival and malformed clocks block saving', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    repo.saveDayActivities(trip.id, 0, <Activity>[_transport()]);
    await _openEditor(tester, repo, trip);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(DailyRouteEditPage), findsOneWidget);
    expect(
      find.textContaining('Arrival cannot be before departure'),
      findsWidgets,
    );
    expect(trip.activities.single.departureDate, isNull);
    final Finder departure = _fieldFinder('Departure time');
    await tester.ensureVisible(departure);
    await tester.enterText(departure, '25:00');
    await tester.enterText(_fieldFinder('Arrival time'), '23:00');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(DailyRouteEditPage), findsOneWidget);
    expect(find.text('Enter a valid time in HH:mm format'), findsWidgets);
    expect(trip.activities.single.departureTime, '22:00');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'departure and arrival can be selected independently across multiple days',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.saveDayActivities(trip.id, 0, <Activity>[_transport()]);
      await _openEditor(tester, repo, trip);
      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      for (final (String, String) selection in <(String, String)>[
        ('departure', '2'),
        ('arrival', '4'),
      ]) {
        final Finder field = find.byKey(
          ValueKey<String>('transport-${selection.$1}-date-train'),
        );
        await tester.dragUntilVisible(
          field,
          find.byType(Scrollable).first,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        await tester.tap(field);
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.text(selection.$2),
          ),
        );
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(trip.activities.single.departureDate, DateTime(2026, 10, 2));
      expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 4));
      expect(trip.activities.single.dayIndex, 0);
      expect(tester.takeException(), isNull);
    },
  );
}

Trip _trip(AppRepository repo) => repo.createTrip(
  title: 'Journey',
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 4),
);

Activity _transport() => Activity(
  id: 'train',
  dayIndex: 0,
  title: 'Night train',
  type: ActivityType.transport,
  departureTime: '22:00',
  arrivalTime: '06:00',
);

Finder _fieldFinder(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

TextField _field(WidgetTester tester, String label) =>
    tester.widget<TextField>(_fieldFinder(label));

Future<void> _openEditor(
  WidgetTester tester,
  AppRepository repo,
  Trip trip,
) async {
  await tester.pumpWidget(
    AppScope(
      repository: repo,
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      DailyRouteEditPage(tripId: trip.id, dayIndex: 0),
                ),
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Open editor'));
  await tester.pumpAndSettle();
}
