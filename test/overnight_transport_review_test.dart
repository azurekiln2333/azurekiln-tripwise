import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/services/trip_planner_service.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart' show AppScope;
import 'package:tripwise/widgets/common.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting('zh'));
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

  test(
    'Chinese shares put transport on departure, transit and arrival days',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      repo.saveDayActivities(trip.id, 0, <Activity>[
        Activity(
          id: 'train',
          dayIndex: 0,
          title: 'Night train',
          type: ActivityType.transport,
          departureDate: DateTime(2026, 10, 1),
          arrivalDate: DateTime(2026, 10, 3),
          departureTime: '22:00',
          arrivalTime: '06:00',
        ),
      ]);
      final AppLocalizations l10n = lookupAppLocalizations(const Locale('zh'));
      for (final String text in <String>[
        TripShareService.fullText(trip, l10n),
        tripShareText(trip, l10n),
      ]) {
        expect('Night train'.allMatches(text), hasLength(3));
        final List<String> days = <String>[
          for (int day = 0; day < trip.dayCount; day++)
            _shareDay(text, trip, day, l10n),
        ];
        expect(days[0], contains('Night train'));
        expect(days[0], contains('22:00'));
        expect(days[0], isNot(contains('06:00')));
        expect(days[1], contains('Night train'));
        expect(days[1], contains(l10n.routeTransportInProgress));
        expect(days[1], isNot(contains('22:00')));
        expect(days[1], isNot(contains('06:00')));
        expect(days[2], contains('Night train'));
        expect(days[2], contains('06:00'));
        expect(days[2], isNot(contains('22:00')));
        expect(days[3], isNot(contains('Night train')));
      }
      expect(trip.activities, hasLength(1));
      expect(trip.activitiesOf(1), isEmpty);
      expect(trip.activitiesOf(2), isEmpty);
    },
  );

  test('calendar projection never clones transport and clears on deletion', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('zh'));
    repo.saveDayActivities(trip.id, 0, <Activity>[
      Activity(
        id: 'train',
        dayIndex: 0,
        title: 'Night train',
        type: ActivityType.transport,
        departureDate: DateTime(2026, 10, 1),
        arrivalDate: DateTime(2026, 10, 3),
        departureTime: '22:00',
        arrivalTime: '06:00',
      ),
    ]);
    for (int day = 1; day <= 4; day++) {
      final List<CalendarEntry> trains = TripPlannerService.entriesOnDate(
        repo.trips,
        DateTime(2026, 10, day),
        l10n: l10n,
      ).where((CalendarEntry entry) => entry.title == 'Night train').toList();
      expect(trains, hasLength(day <= 3 ? 1 : 0));
      if (day == 1) {
        expect(trains.single.subtitle, contains('22:00'));
      }
      if (day == 2) {
        expect(trains.single.subtitle, l10n.routeTransportInProgress);
      }
      if (day == 3) {
        expect(trains.single.subtitle, contains('06:00'));
      }
    }
    expect(trip.activities, hasLength(1));
    expect(trip.activities.single.dayIndex, 0);
    repo.removeActivity(trip.id, 'train');
    for (int day = 1; day <= 3; day++) {
      expect(
        TripPlannerService.entriesOnDate(
          repo.trips,
          DateTime(2026, 10, day),
          l10n: l10n,
        ).where((CalendarEntry entry) => entry.title == 'Night train'),
        isEmpty,
      );
    }
  });

  testWidgets('date cancellation keeps legacy timing on its itinerary day', (
    WidgetTester tester,
  ) async {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    repo.saveDayActivities(trip.id, 1, <Activity>[
      Activity(
        id: 'train',
        dayIndex: 1,
        title: 'Legacy train',
        type: ActivityType.transport,
        departureTime: '07:00',
        arrivalTime: '09:00',
      ),
    ]);
    await _openEditor(tester, repo, trip, dayIndex: 1);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    final Finder departureDate = find.byKey(
      const ValueKey<String>('transport-departure-date-train'),
    );
    final Finder arrivalDate = find.byKey(
      const ValueKey<String>('transport-arrival-date-train'),
    );
    await tester.ensureVisible(departureDate);
    await tester.pumpAndSettle();
    await tester.tap(departureDate);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    final String dayDate = MaterialLocalizations.of(
      tester.element(find.byType(DailyRouteEditPage)),
    ).formatCompactDate(DateTime(2026, 10, 2));
    for (final Finder field in <Finder>[departureDate, arrivalDate]) {
      expect(
        find.descendant(of: field, matching: find.text(dayDate)),
        findsOneWidget,
      );
    }
    expect(trip.activities.single.departureDate, isNull);
    expect(trip.activities.single.arrivalDate, isNull);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Open editor'), findsOneWidget);
    expect(trip.activities.single.departureDate, DateTime(2026, 10, 2));
    expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 2));
    expect(trip.activities.single.departureTime, '07:00');
    expect(trip.activities.single.arrivalTime, '09:00');
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow enlarged transport date fields show ordering feedback', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    repo.saveDayActivities(trip.id, 0, <Activity>[
      Activity(
        id: 'train',
        dayIndex: 0,
        title: 'Train',
        type: ActivityType.transport,
        departureDate: DateTime(2026, 10, 2),
        arrivalDate: DateTime(2026, 10, 1),
        departureTime: '22:00',
        arrivalTime: '06:00',
      ),
    ]);
    await _openEditor(tester, repo, trip, largeText: true);
    final Finder row = find.byType(ListTile).first;
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final Finder arrivalDate = find.byKey(
      const ValueKey<String>('transport-arrival-date-train'),
    );
    await tester.ensureVisible(arrivalDate);
    await tester.pumpAndSettle();
    final String dayDate = MaterialLocalizations.of(
      tester.element(find.byType(DailyRouteEditPage)),
    ).formatCompactDate(DateTime(2026, 10, 1));
    final RenderParagraph dateText = tester.renderObject<RenderParagraph>(
      find.descendant(of: arrivalDate, matching: find.text(dayDate)),
    );
    final List<TextBox> dateBoxes = dateText.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: dayDate.length),
    );
    expect(
      dateBoxes.map((TextBox box) => box.top).toSet(),
      hasLength(1),
      reason: 'A date must remain readable on one line at enlarged text sizes.',
    );
    final Finder orderingFeedback = find.descendant(
      of: arrivalDate,
      matching: find.textContaining('Arrival cannot be before departure'),
    );
    expect(orderingFeedback, findsOneWidget);
    expect(
      tester.renderObject<RenderParagraph>(orderingFeedback).didExceedMaxLines,
      isFalse,
      reason: 'Arrival ordering feedback must remain fully readable.',
    );
    expect(find.byType(DailyRouteEditPage), findsOneWidget);
    expect(trip.activities.single.arrivalDate, DateTime(2026, 10, 1));
    expect(tester.takeException(), isNull);
  });
}

Trip _trip(AppRepository repo) => repo.createTrip(
  title: 'Journey',
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 4),
);

String _shareDay(String text, Trip trip, int day, AppLocalizations l10n) {
  String heading(int index) => l10n.commonShareDay(
    index + 1,
    DateFormat.yMd(l10n.localeName).format(
      DateTime(
        trip.startDate.year,
        trip.startDate.month,
        trip.startDate.day + index,
      ),
    ),
  );
  final int start = text.indexOf(heading(day));
  expect(start, greaterThanOrEqualTo(0));
  final int end = day + 1 < trip.dayCount
      ? text.indexOf(heading(day + 1), start + 1)
      : text.length;
  expect(end, greaterThan(start));
  return text.substring(start, end);
}

Future<void> _openEditor(
  WidgetTester tester,
  AppRepository repo,
  Trip trip, {
  int dayIndex = 0,
  bool largeText = false,
}) async {
  await tester.pumpWidget(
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
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              )
            : null,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      DailyRouteEditPage(tripId: trip.id, dayIndex: dayIndex),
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
