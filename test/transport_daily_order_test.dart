import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/services/transport_schedule_service.dart';
import 'package:tripwise/services/trip_share_service.dart';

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

  test(
    'departure, intermediate and arrival days reorder independently with one transport',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Activity train = _train();
      trip.activities = <Activity>[
        _stop('before-0', 0),
        train,
        _stop('after-0', 0),
        _stop('before-1', 1),
        _stop('after-1', 1),
        _stop('before-2', 2),
        _stop('after-2', 2),
      ];
      repo.exportJson();
      final List<Activity> original = List<Activity>.of(trip.activities);
      final String originalActivities = jsonEncode(
        trip.activities.map((Activity a) => a.toJson()).toList(),
      );
      repo.reorderDailyActivities(trip.id, 0, 1, 0);
      repo.reorderDailyActivities(trip.id, 1, 0, 3);
      repo.reorderDailyActivities(trip.id, 2, 0, 2);
      expect(_ids(trip, 0), <String>['train', 'before-0', 'after-0']);
      expect(_ids(trip, 1), <String>['before-1', 'after-1', 'train']);
      expect(_ids(trip, 2), <String>['before-2', 'train', 'after-2']);
      expect(trip.activities, original);
      expect(
        jsonEncode(trip.activities.map((Activity a) => a.toJson()).toList()),
        originalActivities,
      );
      expect(
        trip.activities.where((Activity activity) => activity.id == 'train'),
        hasLength(1),
      );
      for (int day = 0; day < 3; day++) {
        expect(
          identical(
            TransportScheduleService.activitiesForDay(
              trip,
              day,
            ).firstWhere((Activity activity) => activity.id == 'train'),
            train,
          ),
          isTrue,
        );
      }
      repo.reorderDailyActivities(trip.id, 1, 2, 0);
      expect(_ids(trip, 0), <String>['train', 'before-0', 'after-0']);
      expect(_ids(trip, 2), <String>['before-2', 'train', 'after-2']);
    },
  );

  test(
    'stale and duplicate order IDs are ignored with stable fallback and source reachability',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Activity train = _train()
        ..departureDate = DateTime(2026, 10, 2)
        ..arrivalDate = DateTime(2026, 10, 3);
      trip.activities = <Activity>[
        train,
        _stop('a', 0),
        _stop('b', 0),
        _stop('c', 0),
      ];
      trip.dayActivityOrder[0] = <String>['removed', 'b', 'b', 'train'];
      expect(_ids(trip, 0), <String>['b', 'a', 'c']);
      expect(_ids(trip, 0, includeOwned: true), <String>[
        'b',
        'train',
        'a',
        'c',
      ]);
      repo.reorderDailyActivities(trip.id, 0, 1, 0);
      expect(trip.dayActivityOrder[0], <String>['train', 'b', 'a', 'c']);
      expect(_ids(trip, 0), <String>['b', 'a', 'c']);
      expect(train.dayIndex, 0);
      expect(train.departureDate, DateTime(2026, 10, 2));
    },
  );

  test(
    'owner drafts and linked order save together, pruning removed and blank drafts',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Activity train = _train();
      trip.activities = <Activity>[train, _stop('a', 1), _stop('removed', 1)];
      trip.dayActivityOrder[2] = <String>['train', 'removed'];
      final String newId = repo.newActivityId();
      final String blankId = repo.newActivityId();
      expect(newId, isNotEmpty);
      expect(newId, isNot(blankId));
      final Activity newStop = _stop(newId, 1);
      repo.saveDayActivities(
        trip.id,
        1,
        <Activity>[_stop('a', 1), newStop, _stop(blankId, 1)..title = ' '],
        activityOrder: <String>[
          newId,
          'train',
          newId,
          'a',
          blankId,
          'removed',
          'missing',
        ],
      );
      expect(_ids(trip, 1), <String>[newId, 'train', 'a']);
      expect(trip.dayActivityOrder[1], <String>[newId, 'train', 'a']);
      expect(trip.dayActivityOrder[2], <String>['train']);
      expect(
        trip.activitiesOf(1).map((Activity activity) => activity.id),
        <String>['a', newId],
      );
      expect(
        trip.activities
            .where((Activity activity) => activity.id == 'train')
            .single,
        same(train),
      );
      expect(train.dayIndex, 0);
      expect(train.departureDate, DateTime(2026, 10, 1));
      expect(train.arrivalDate, DateTime(2026, 10, 3));
      repo.removeActivity(trip.id, 'train');
      expect(trip.dayActivityOrder[1], <String>[newId, 'a']);
      expect(trip.dayActivityOrder.containsKey(2), isFalse);
      expect(_ids(trip, 2), isEmpty);
    },
  );

  test(
    'daily order survives JSON, backup, share, copies and templates as deep copies',
    () async {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      trip.activities = <Activity>[_train(), _stop('a', 1), _stop('b', 1)];
      repo.reorderDailyActivities(trip.id, 1, 0, 3);
      final List<String> expected = <String>['a', 'b', 'train'];
      final Map<String, dynamic> json = trip.toJson();
      expect(json['dayActivityOrder'], <String, dynamic>{'1': expected});
      final Trip fromJson = Trip.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, dynamic>,
      );
      expect(_ids(fromJson, 1), expected);
      fromJson.dayActivityOrder[1]!.remove('train');
      expect(trip.dayActivityOrder[1], expected);
      final Map<String, dynamic> legacy = trip.toJson()
        ..remove('dayActivityOrder');
      expect(Trip.fromJson(legacy).dayActivityOrder, isEmpty);
      final AppRepository imported = AppRepository();
      expect(await imported.importJson(repo.exportJson()), isNull);
      expect(_ids(imported.trips.single, 1), expected);
      final Trip shared = TripShareService.decodeBundle(
        TripShareService.encodeBundle(trip),
      ).trip;
      expect(_ids(shared, 1), expected);
      shared.dayActivityOrder[1]!.clear();
      expect(trip.dayActivityOrder[1], expected);
      final Trip duplicate = repo.duplicateTrip(
        trip.id,
        startDate: DateTime(2026, 11, 1),
      )!;
      expect(_ids(duplicate, 1), expected);
      expect(duplicate.activities.first.arrivalDate, DateTime(2026, 11, 3));
      duplicate.dayActivityOrder[1]!.clear();
      expect(trip.dayActivityOrder[1], expected);
      final TripTemplate template = repo.saveTripAsTemplate(trip.id)!;
      final Trip reused = repo.createTripFromTemplate(
        template.id,
        startDate: DateTime(2027, 1, 1),
      )!;
      expect(_ids(reused, 1), expected);
      reused.dayActivityOrder[1]!.clear();
      expect(template.snapshot.dayActivityOrder[1], expected);
      expect(trip.dayActivityOrder[1], expected);
      final Map<int, List<String>> sourceOrder = <int, List<String>>{
        0: <String>['train'],
      };
      final Trip constructed = Trip(
        id: 'constructed',
        title: 'Journey',
        destination: 'City',
        startDate: DateTime(2026, 10, 1),
        endDate: DateTime(2026, 10, 4),
        dayActivityOrder: sourceOrder,
      );
      sourceOrder[0]!.clear();
      expect(constructed.dayActivityOrder[0], <String>['train']);
    },
  );

  test(
    'schedule edits and day moves prune stale order while retaining surviving daily positions',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      final Activity train = _train();
      trip.activities = <Activity>[
        train,
        _stop('a', 0),
        _stop('b', 1),
        _stop('c', 2),
      ];
      trip.dayActivityOrder.addAll(<int, List<String>>{
        0: <String>['a', 'train'],
        1: <String>['b', 'train'],
        2: <String>['c', 'train'],
      });
      repo.moveActivity(trip.id, 'train', 1);
      expect(trip.dayActivityOrder[0], <String>['a']);
      expect(trip.dayActivityOrder[1], <String>['b', 'train']);
      expect(trip.dayActivityOrder[2], <String>['c', 'train']);
      expect(train.arrivalDate, DateTime(2026, 10, 4));
      train.arrivalDate = DateTime(2026, 10, 2);
      repo.updateActivity(trip.id, train);
      expect(trip.dayActivityOrder[2], <String>['c']);
      repo.swapDayActivities(trip.id, 0, 1);
      expect(_ids(trip, 0), <String>['train', 'b']);
      expect(_ids(trip, 1), <String>['a']);
      expect(trip.dayActivityOrder.containsKey(1), isFalse);
      expect(trip.dayActivityOrder[2], <String>['c']);
    },
  );

  test(
    'legacy owner-only day save remains usable and invalid reorder is a no-op',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo);
      trip.activities = <Activity>[_train(), _stop('a', 1)];
      repo.saveDayActivities(trip.id, 1, <Activity>[
        _stop('a', 1),
        _stop('b', 1),
      ]);
      expect(_ids(trip, 1), <String>['train', 'a', 'b']);
      expect(trip.dayActivityOrder, isEmpty);
      final String before = repo.exportJson();
      repo.reorderDailyActivities(trip.id, -1, 0, 1);
      repo.reorderDailyActivities(trip.id, 1, 10, 0);
      repo.reorderDailyActivities(trip.id, 1, 0, 10);
      expect(repo.exportJson(), before);
    },
  );
}

Trip _trip(AppRepository repo) => repo.createTrip(
  title: 'Journey',
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 4),
);

Activity _train() => Activity(
  id: 'train',
  title: 'Train',
  dayIndex: 0,
  type: ActivityType.transport,
  departureDate: DateTime(2026, 10, 1),
  arrivalDate: DateTime(2026, 10, 3),
  departureTime: '22:00',
  arrivalTime: '06:00',
);

Activity _stop(String id, int day) =>
    Activity(id: id, title: id, dayIndex: day);

List<String> _ids(Trip trip, int day, {bool includeOwned = false}) =>
    TransportScheduleService.activitiesForDay(
      trip,
      day,
      includeOwned: includeOwned,
    ).map((Activity activity) => activity.id).toList();
