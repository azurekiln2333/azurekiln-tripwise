import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/pages/trip_activity_detail_page.dart';
import 'package:tripwise/widgets/app_scope.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String? writtenJson;
  setUp(() {
    writtenJson = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/storage'), (
          MethodCall call,
        ) async {
          if (call.method == 'write') {
            writtenJson =
                (call.arguments as Map<dynamic, dynamic>)['content'] as String;
          }
          return false;
        });
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
  });

  test(
    'single detail save retains identity, other days and shared references',
    () async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Trip otherTrip = repo.createTrip(
        title: 'Other trip',
        destination: 'City',
        startDate: DateTime(2026, 10, 5),
        endDate: DateTime(2026, 10, 5),
      );
      repo.saveDayActivities(otherTrip.id, 0, [
        Activity.fromJson(_visit(trip).toJson())
          ..id = 'other-visit'
          ..dayIndex = 0
          ..time = '14:00'
          ..note = 'Other daily note',
      ]);
      final TripTemplate template = repo.saveTripAsTemplate(trip.id)!;
      final TripPlace shared = repo.placeFor(_visit(trip))!;
      final List<Map<String, dynamic>> unrelated = trip.activities
          .where((Activity a) => a.id != 'visit')
          .map((Activity a) => a.toJson())
          .toList();
    final String order = jsonEncode(trip.toJson()['dayActivityOrder']);
      final Activity draft = Activity.fromJson(_visit(trip).toJson())
        ..dayIndex = 0
        ..placeId = 'must-not-replace-identity'
        ..type = ActivityType.food
        ..title = ' Edited museum '
        ..time = '11:30'
        ..note = 'New daily note'
        ..description = 'New description'
        ..address = 'New address'
        ..done = false
        ..ticketInfo = TicketInfo(price: 90, currency: 'CNY');
      int notifications = 0;
      repo.addListener(() => notifications++);

      expect(
        repo.saveActivityDetails(
          trip.id,
          draft,
          coordinates: const TripPlaceCoordinates(longitude: 121, latitude: 31),
        ),
        isTrue,
      );
      final Activity saved = _visit(trip);
      expect(saved.dayIndex, 1);
      expect(saved.placeId, 'shared-museum');
      expect(saved.type, ActivityType.sightseeing);
      expect(saved.done, isTrue);
      expect(saved.time, '11:30');
      expect(saved.note, 'New daily note');
      expect(shared.name, 'Edited museum');
      expect(shared.description, 'New description');
      expect(shared.address, 'New address');
      expect(shared.ticketInfo!.price, 90);
      expect(shared.longitude, 121);
      expect(repo.placeFor(otherTrip.activities.single), same(shared));
      expect(otherTrip.activities.single.time, '14:00');
      expect(otherTrip.activities.single.note, 'Other daily note');
      expect(repo.placeFor(_visit(template.snapshot)), same(shared));
      expect(
        trip.activities
            .where((Activity a) => a.id != 'visit')
            .map((Activity a) => a.toJson())
            .toList(),
        unrelated,
      );
    expect(jsonEncode(trip.toJson()['dayActivityOrder']), order);
      expect(trip.activities, hasLength(3));
      expect(notifications, 1);
      await Future<void>.delayed(Duration.zero);
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(writtenJson!), isNull);
      final Trip restoredTrip = restored.tripById(trip.id)!;
      expect(restored.placeFor(_visit(restoredTrip))!.name, 'Edited museum');
      expect(_visit(restoredTrip).time, '11:30');
    expect(jsonEncode(restoredTrip.toJson()['dayActivityOrder']), order);
    },
  );

  test('invalid or deleted detail cannot mutate the repository', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    final String before = repo.exportJson();
    final Activity blank = Activity.fromJson(_visit(trip).toJson())
      ..title = '  ';
    expect(repo.saveActivityDetails(trip.id, blank), isFalse);
    expect(
      repo.saveActivityDetails(
        trip.id,
        _visit(trip),
        coordinates: const TripPlaceCoordinates(
          longitude: double.nan,
          latitude: 31,
        ),
      ),
      isFalse,
    );
    expect(repo.exportJson(), before);
    final Activity deletedDraft = Activity.fromJson(_visit(trip).toJson());
    repo.removeActivity(trip.id, 'visit');
    final String deleted = repo.exportJson();
    expect(repo.saveActivityDetails(trip.id, deletedDraft), isFalse);
    expect(repo.exportJson(), deleted);
  });

  testWidgets(
    'detail edit opens one form and saves without replacing the day',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Map<String, dynamic> originalTrain = trip.activities.first.toJson();
    final String order = jsonEncode(trip.toJson()['dayActivityOrder']);
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripActivityDetailPage)),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('activity-edit-details')),
      );
      await tester.pumpAndSettle();
      final DailyRouteEditPage editor = tester.widget(
        find.byType(DailyRouteEditPage),
      );
      expect(editor.activityId, 'visit');
      expect(editor.dayIndex, 1);
      expect(find.text(l10n.routeAddAttraction), findsNothing);
      expect(find.byType(ReorderableListView), findsNothing);
      await tester.enterText(
        _field(l10n.routeTypeActivity),
        'Renamed attraction',
      );
      await tester.enterText(
        _field(l10n.routeAddressOptional),
        'Edited address',
      );
      await tester.tap(find.text(l10n.commonSave));
      await tester.pumpAndSettle();
      expect(find.byType(DailyRouteEditPage), findsNothing);
      expect(find.text('Renamed attraction'), findsOneWidget);
      expect(repo.placeFor(_visit(trip))!.address, 'Edited address');
      expect(trip.activities.first.toJson(), originalTrain);
      expect(trip.activities, hasLength(3));
      expect(_visit(trip).dayIndex, 1);
      expect(_visit(trip).done, isTrue);
    expect(jsonEncode(trip.toJson()['dayActivityOrder']), order);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'cancelled detail editing leaves shared and daily data unchanged',
    (WidgetTester tester) async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final String before = repo.exportJson();
      await tester.pumpWidget(_app(repo, trip));
      await tester.pumpAndSettle();
      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(TripActivityDetailPage)),
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('activity-edit-details')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(_field(l10n.routeTypeActivity), 'Unsaved name');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(repo.exportJson(), before);
      expect(find.text('Museum'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('blank detail name blocks saving on a narrow screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo);
    await tester.pumpWidget(_app(repo, trip, textScale: 1.4));
    await tester.pumpAndSettle();
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.byType(TripActivityDetailPage)),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('activity-edit-details')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(_field(l10n.routeTypeActivity), ' ');
    await tester.tap(find.text(l10n.commonSave));
    await tester.pumpAndSettle();
    expect(find.byType(DailyRouteEditPage), findsOneWidget);
    expect(find.text(l10n.tripDetailActivityRequired), findsOneWidget);
    expect(repo.placeFor(_visit(trip))!.name, 'Museum');
    expect(tester.takeException(), isNull);
  });
}

Finder _field(String label) => find.byWidgetPredicate(
  (Widget widget) =>
      widget is TextField && widget.decoration?.labelText == label,
);

Activity _visit(Trip trip) =>
    trip.activities.firstWhere((Activity a) => a.id == 'visit');

Trip _trip(AppRepository repo) {
  final Trip trip = repo.createTrip(
    title: 'Journey',
    destination: 'City',
    startDate: DateTime(2026, 10, 1),
    endDate: DateTime(2026, 10, 2),
  );
  repo.saveDayActivities(trip.id, 0, [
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
  repo.saveDayActivities(trip.id, 1, [
    Activity(
      id: 'visit',
      dayIndex: 1,
      title: 'Museum',
      type: ActivityType.sightseeing,
      placeId: 'shared-museum',
      time: '09:00',
      note: 'Daily note',
      address: 'Museum address',
      description: 'Museum description',
      done: true,
      ticketInfo: TicketInfo(price: 80, currency: 'CNY'),
    ),
    Activity(id: 'meal', dayIndex: 1, title: 'Lunch', type: ActivityType.food),
  ]);
  trip.dayActivityOrder[1] = ['meal', 'train', 'visit'];
  return trip;
}

Widget _app(AppRepository repo, Trip trip, {double textScale = 1}) => AppScope(
  repository: repo,
  child: MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: TripActivityDetailPage(tripId: trip.id, activityId: 'visit'),
  ),
);
