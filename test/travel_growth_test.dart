import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/models/travel_growth.dart';
import 'package:tripwise/services/trip_share_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  late AppRepository repo;
  late Directory directory;
  String? stored;

  setUp(() async {
    now = DateTime(2026, 10, 1, 10);
    stored = null;
    directory = await Directory.systemTemp.createTemp('tripwise_passport_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/storage'), (
          MethodCall call,
        ) async {
          final Map<dynamic, dynamic> args =
              call.arguments as Map<dynamic, dynamic>? ?? <dynamic, dynamic>{};
          switch (call.method) {
            case 'filesDirectory':
              return directory.path;
            case 'read':
              return stored;
            case 'write':
              stored = args['content'] as String;
              return true;
            case 'cleanupUnusedImages':
              return true;
          }
          return null;
        });
    repo = AppRepository(clock: () => now);
    await repo.load();
  });

  tearDown(() async {
    await repo.flushPersistence();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
    await directory.delete(recursive: true);
  });

  Trip trip({DateTime? start, DateTime? end}) => repo.createTrip(
    title: 'Journey',
    destination: 'Hangzhou',
    startDate: start ?? DateTime(2026, 10, 5),
    endDate: end ?? DateTime(2026, 10, 7),
  );
  TravelChallenge offer(TravelChallengeKind kind, {String? tripId}) =>
      repo.growthChallenges.firstWhere(
        (TravelChallenge item) =>
            item.kind == kind &&
            item.status == TravelChallengeStatus.available &&
            (tripId == null || item.tripId == tripId),
      );
  TravelChallenge accept(TravelChallengeKind kind, {String? tripId}) {
    final TravelChallenge challenge = offer(kind, tripId: tripId);
    expect(repo.acceptGrowthChallenge(challenge.id), isTrue);
    return repo.growthChallenges.firstWhere(
      (TravelChallenge item) => item.id == challenge.id,
    );
  }

  TravelKit saveKit({
    String? id,
    String name = 'My kit',
    String todo = 'Check passport',
    String lesson = '',
    String? sourceTripId,
  }) => repo.saveTravelKit(
    id: id,
    name: name,
    todos: <String>[todo],
    packing: <String>['Charger'],
    lesson: lesson,
    sourceTripId: sourceTripId,
  )!;

  test(
    'guest weekly challenge requires acceptance and meaningful new content',
    () {
      final TravelKit prior = saveKit();
      expect(repo.travelGrowth.xp, 0);
      final TravelChallenge weekly = accept(TravelChallengeKind.weeklyKit);
      expect(weekly.deadline, DateTime(2026, 10, 5));
      saveKit(id: prior.id, name: 'Only renamed');
      expect(repo.travelGrowth.xp, 0);
      final TravelKit improved = saveKit(
        id: prior.id,
        lesson: 'Carry an adapter',
      );
      expect(repo.travelGrowth.xp, 15);
      expect(repo.acceptGrowthChallenge(weekly.id), isFalse);
      saveKit(todo: 'Different task');
      expect(repo.travelGrowth.xp, 15);
      now = DateTime(2026, 10, 5);
      accept(TravelChallengeKind.weeklyKit);
      saveKit(
        id: improved.id,
        lesson: 'Carry an adapter',
        name: 'Renamed again',
      );
      saveKit(todo: 'Different task');
      expect(repo.travelGrowth.xp, 15);
      saveKit(id: improved.id, lesson: 'Check plug type before packing');
      expect(repo.travelGrowth.xp, 30);
      expect(repo.travelGrowth.awards.length, 2);
    },
  );

  test(
    'preparation captures only unfinished targets and requires current done state',
    () {
      final Trip source = trip();
      repo.addTodo(source.id, 'Already done');
      repo.toggleTodo(source.id, source.todos.first.id);
      repo.addTodo(source.id, 'Reserve train');
      repo.addPackingItem(source.id, 'Charger');
      repo.addMilestone(
        source.id,
        title: 'Check insurance',
        dueDate: DateTime(2026, 10, 3),
      );
      final TravelChallenge challenge = accept(TravelChallengeKind.preparation);
      expect(challenge.targetKeys.length, 3);
      expect(repo.travelGrowth.xp, 0);
      repo.addTodo(source.id, 'Added later');
      final String todoId = source.todos[1].id;
      repo.toggleTodo(source.id, todoId);
      expect(repo.growthChallenges.first.completedTargetKeys.length, 1);
      repo.toggleTodo(source.id, todoId);
      expect(repo.growthChallenges.first.completedTargetKeys, isEmpty);
      repo.togglePackingItem(source.id, source.packing.single.id);
      repo.toggleMilestone(source.id, source.milestones.single.id);
      expect(repo.travelGrowth.xp, 0);
      repo.toggleTodo(source.id, todoId);
      expect(repo.travelGrowth.xp, 40);
      expect(source.todos.last.done, isFalse);
      repo.toggleTodo(source.id, todoId);
      repo.toggleTodo(source.id, todoId);
      expect(repo.travelGrowth.xp, 40);
      expect(repo.travelGrowth.challenges.single.targetKeys.length, 3);
    },
  );

  test(
    'deleting a target never completes preparation or shrinks denominator',
    () {
      final Trip source = trip();
      repo.addTodo(source.id, 'First');
      repo.addTodo(source.id, 'Second');
      final TravelChallenge challenge = accept(TravelChallengeKind.preparation);
      repo.removeTodo(source.id, source.todos.first.id);
      repo.toggleTodo(source.id, source.todos.single.id);
      expect(repo.travelGrowth.xp, 0);
      final TravelChallenge progress = repo.growthChallenges.firstWhere(
        (TravelChallenge item) => item.id == challenge.id,
      );
      expect(progress.targetKeys.length, 2);
      expect(progress.completedTargetKeys.length, 1);
    },
  );

  test(
    'cancel resume and trip date edits preserve acceptance targets and deadline',
    () {
      final Trip source = trip();
      repo.addTodo(source.id, 'Documents');
      final TravelChallenge challenge = accept(TravelChallengeKind.preparation);
      repo.cancelGrowthChallenge(challenge.id);
      repo.addTodo(source.id, 'Later task');
      repo.updateTrip(
        source.id,
        title: source.title,
        destination: source.destination,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 3),
        note: '',
      );
      now = DateTime(2026, 10, 5);
      expect(repo.acceptGrowthChallenge(challenge.id), isTrue);
      final TravelChallenge resumed = repo.travelGrowth.challenges.single;
      expect(resumed.deadline, challenge.deadline);
      expect(resumed.acceptedAt, challenge.acceptedAt);
      expect(resumed.targetKeys, challenge.targetKeys);
      repo.toggleTodo(source.id, source.todos.first.id);
      expect(repo.travelGrowth.xp, 30);
      expect(repo.travelGrowth.awards.single.xp, 30);
    },
  );

  test('clock rollback cannot create an award before acceptance', () async {
    final Trip source = trip();
    repo.addTodo(source.id, 'Documents');
    accept(TravelChallengeKind.preparation);
    now = DateTime(2026, 9, 30);
    repo.toggleTodo(source.id, source.todos.single.id);
    expect(repo.travelGrowth.xp, 0);
    now = DateTime(2026, 10, 1, 11);
    repo.toggleTodo(source.id, source.todos.single.id);
    repo.toggleTodo(source.id, source.todos.single.id);
    expect(repo.travelGrowth.xp, 40);
    expect(
      await AppRepository(clock: () => now).importJson(repo.exportJson()),
      isNull,
    );
  });

  test(
    'daily records require today and acceptance, expire at midnight, cap each source day',
    () {
      final Trip source = trip(start: DateTime(2026, 10, 1));
      repo.addJournalEntry(source.id, dayIndex: 0, text: 'Before acceptance');
      expect(repo.travelGrowth.xp, 0);
      final TravelChallenge first = accept(TravelChallengeKind.dailyRecord);
      repo.addExpense(source.id, 'Invalid', 0, ExpenseCategory.food);
      repo.addJournalEntry(source.id, dayIndex: 1, text: 'Tomorrow plan');
      expect(repo.travelGrowth.xp, 0);
      repo.addJournalEntry(source.id, dayIndex: 0, text: 'Arrived today');
      expect(repo.travelGrowth.xp, 15);
      repo.addExpense(source.id, 'Lunch', 999, ExpenseCategory.food);
      expect(repo.travelGrowth.xp, 15);
      final Trip copy = repo.duplicateTrip(source.id)!;
      expect(
        repo.growthChallenges.where(
          (TravelChallenge item) =>
              item.kind == TravelChallengeKind.dailyRecord &&
              item.tripId == copy.id,
        ),
        isEmpty,
      );
      now = DateTime(2026, 10, 2, 12);
      final TravelChallenge second = accept(TravelChallengeKind.dailyRecord);
      repo.cancelGrowthChallenge(second.id);
      now = DateTime(2026, 10, 3);
      expect(repo.acceptGrowthChallenge(second.id), isFalse);
      expect(
        repo.growthChallenges
            .firstWhere((TravelChallenge item) => item.id == second.id)
            .status,
        TravelChallengeStatus.expired,
      );
      repo.addExpense(
        source.id,
        'No accepted challenge',
        1,
        ExpenseCategory.food,
      );
      expect(repo.travelGrowth.xp, 15);
      accept(TravelChallengeKind.dailyRecord);
      repo.addExpense(source.id, 'A real record', 1, ExpenseCategory.food);
      expect(repo.travelGrowth.xp, 30);
      expect(repo.acceptGrowthChallenge(first.id), isFalse);
    },
  );

  test('weekly calendar boundary and cancelled week cannot be renewed', () {
    now = DateTime(2026, 10, 4, 23, 59);
    final TravelChallenge sunday = accept(TravelChallengeKind.weeklyKit);
    repo.cancelGrowthChallenge(sunday.id);
    now = DateTime(2026, 10, 5);
    expect(repo.acceptGrowthChallenge(sunday.id), isFalse);
    saveKit();
    expect(repo.travelGrowth.xp, 0);
    final TravelChallenge monday = accept(TravelChallengeKind.weeklyKit);
    expect(monday.id, isNot(sunday.id));
    expect(monday.deadline, DateTime(2026, 10, 12));
    saveKit(lesson: 'New week, new learning');
    expect(repo.travelGrowth.xp, 15);
  });

  test(
    'reflection requires completed actual source preparation and useful lesson',
    () {
      final Trip source = trip(
        start: DateTime(2026, 9, 1),
        end: DateTime(2026, 9, 3),
      );
      repo.addTodo(source.id, 'Reserve train');
      final TravelChallenge reflection = accept(TravelChallengeKind.reflection);
      expect(reflection.hasDeadline, isFalse);
      saveKit(
        sourceTripId: source.id,
        todo: 'Unrelated content',
        lesson: 'A lesson',
      );
      expect(repo.travelGrowth.xp, 0);
      saveKit(sourceTripId: source.id, todo: 'Reserve train');
      expect(repo.travelGrowth.xp, 0);
      final TravelKit kit = saveKit(
        sourceTripId: source.id,
        todo: 'Reserve train',
        lesson: 'Book seats early',
      );
      expect(repo.travelGrowth.xp, 30);
      saveKit(id: kit.id, todo: 'Reserve train', lesson: 'Another lesson');
      expect(repo.travelGrowth.xp, 30);
      final Trip next = trip();
      expect(repo.applyTravelKit(kit.id, next.id), isTrue);
      expect(next.todos.single.done, isFalse);
      expect(next.todos.single.id, isNot(source.todos.single.id));
      expect(next.packing.single.done, isFalse);
      expect(next.expenses, isEmpty);
      expect(next.journal, isEmpty);
      expect(repo.applyTravelKit(kit.id, source.id), isFalse);
    },
  );

  test(
    'later template trip can earn for fresh preparation and then its own reflection',
    () {
      final Trip source = trip();
      repo.addTodo(source.id, 'Original preparation');
      final TripTemplate template = repo.saveTripAsTemplate(source.id)!;
      final Trip copy = repo.createTripFromTemplate(
        template.id,
        startDate: DateTime(2026, 10, 10),
      )!;
      accept(TravelChallengeKind.preparation, tripId: source.id);
      expect(
        repo.growthChallenges.where(
          (TravelChallenge item) =>
              item.kind == TravelChallengeKind.preparation &&
              item.tripId == copy.id,
        ),
        isEmpty,
      );
      repo.toggleTodo(source.id, source.todos.single.id);
      expect(repo.travelGrowth.xp, 40);
      repo.addTodo(copy.id, 'Research the new destination');
      accept(TravelChallengeKind.preparation, tripId: copy.id);
      for (final Todo todo in copy.todos) {
        repo.toggleTodo(copy.id, todo.id);
      }
      expect(repo.travelGrowth.xp, 80);
      final Trip untouchedCopy = repo.duplicateTrip(source.id)!;
      now = DateTime(2026, 10, 20);
      expect(
        repo.growthChallenges.where(
          (TravelChallenge item) =>
              item.kind == TravelChallengeKind.reflection &&
              item.tripId == untouchedCopy.id,
        ),
        isEmpty,
      );
      accept(TravelChallengeKind.reflection, tripId: copy.id);
      saveKit(
        sourceTripId: copy.id,
        todo: 'Research the new destination',
        lesson: 'Plan a quieter route',
      );
      expect(repo.travelGrowth.xp, 110);
    },
  );

  test(
    'ledger and kit survive recycle restore, reload and clear without reawarding',
    () async {
      final Trip source = trip();
      repo.addTodo(source.id, 'Documents');
      accept(TravelChallengeKind.preparation);
      repo.toggleTodo(source.id, source.todos.single.id);
      accept(TravelChallengeKind.weeklyKit);
      saveKit();
      expect(await repo.deleteTrip(source.id), isTrue);
      expect(repo.travelGrowth.xp, 55);
      await repo.flushPersistence();
      final AppRepository cold = AppRepository(clock: () => now);
      await cold.load();
      expect(cold.travelGrowth.xp, 55);
      expect(cold.travelGrowth.kits.length, 1);
      expect(await cold.restoreTrip(source.id), isTrue);
      cold.toggleTodo(source.id, source.todos.single.id);
      cold.toggleTodo(source.id, source.todos.single.id);
      expect(cold.travelGrowth.xp, 55);
      await cold.clearAll();
      await cold.flushPersistence();
      expect(cold.trips, isEmpty);
      expect(cold.travelGrowth.xp, 55);
      expect(cold.travelGrowth.kits.length, 1);
    },
  );

  test('cover selection persists and levels continue beyond unlocks', () async {
    expect(repo.selectPassportCover(PassportCover.forest), isFalse);
    for (int week = 0; week < 20; week++) {
      now = DateTime(2026, 10, 1 + week * 7, 10);
      accept(TravelChallengeKind.weeklyKit);
      saveKit(todo: 'Useful task $week');
    }
    expect(repo.travelGrowth.xp, 300);
    expect(repo.travelGrowth.level, 4);
    expect(repo.travelGrowth.xpInLevel, 0);
    expect(repo.selectPassportCover(PassportCover.sunset), isTrue);
    await repo.flushPersistence();
    final AppRepository cold = AppRepository(clock: () => now);
    await cold.load();
    expect(cold.travelGrowth.selectedCover, PassportCover.sunset);
    expect(cold.travelGrowth.xp, 300);
  });

  test(
    'legacy import resets growth and malformed new fields never replace current state',
    () async {
      trip();
      accept(TravelChallengeKind.weeklyKit);
      saveKit();
      final String original = repo.exportJson();
      final List<void Function(Map<String, dynamic>)> corruptions =
          <void Function(Map<String, dynamic>)>[
            (Map<String, dynamic> json) => json['travelGrowth'] = null,
            (Map<String, dynamic> json) => json['travelGrowth']['version'] = 9,
            (Map<String, dynamic> json) =>
                json['travelGrowth']['awards'][0]['xp'] = -10,
            (Map<String, dynamic> json) =>
                json['travelGrowth']['awards'][0]['xp'] = 999,
            (Map<String, dynamic> json) =>
                json['travelGrowth']['challenges'][0]['id'] = 'arbitrary',
            (Map<String, dynamic> json) =>
                json['travelGrowth']['challenges'][0]['deadline'] =
                    '2026-99-99T00:00:00.000',
            (Map<String, dynamic> json) =>
                json['travelGrowth']['selectedCover'] = 'sunset',
            (Map<String, dynamic> json) =>
                json['travelGrowth']['kits'][0]['todos'] = <int>[7],
            (Map<String, dynamic> json) => json['travelGrowth']['awards'].add(
              json['travelGrowth']['awards'][0],
            ),
          ];
      for (final void Function(Map<String, dynamic>) corrupt in corruptions) {
        final Map<String, dynamic> json =
            jsonDecode(original) as Map<String, dynamic>;
        corrupt(json);
        expect(await repo.importJson(jsonEncode(json)), isNotNull);
        expect(repo.exportJson(), original);
      }
      await repo.flushPersistence();
      stored = '{"trips": [], "travelGrowth": {"version":99}}';
      await repo.load();
      expect(repo.exportJson(), original);
      final Map<String, dynamic> legacy =
          jsonDecode(original) as Map<String, dynamic>;
      legacy.remove('travelGrowth');
      expect(await repo.importJson(jsonEncode(legacy)), isNull);
      expect(repo.trips.length, 1);
      expect(repo.travelGrowth.xp, 0);
      expect(repo.travelGrowth.kits, isEmpty);
    },
  );

  test(
    'shared original and copy recover provenance without exporting private ledger',
    () async {
      final Trip source = trip();
      repo.addTodo(source.id, 'Tickets');
      final Trip copy = repo.duplicateTrip(source.id)!;
      final String originalShare = TripShareService.encodeBundle(source);
      final String copyShare = TripShareService.encodeBundle(copy);
      expect(originalShare, isNot(contains('travelGrowth')));
      expect(originalShare, isNot(contains('seenKitContents')));
      final AppRepository receiver = AppRepository(clock: () => now);
      expect(await receiver.importShareBundle(originalShare), isNull);
      expect(await receiver.importShareBundle(copyShare), isNull);
      final TravelChallenge prep = receiver.growthChallenges.firstWhere(
        (TravelChallenge item) =>
            item.kind == TravelChallengeKind.preparation &&
            item.tripId == source.id,
      );
      receiver.acceptGrowthChallenge(prep.id);
      receiver.toggleTodo(source.id, source.todos.single.id);
      expect(receiver.travelGrowth.xp, 40);
      expect(
        receiver.growthChallenges.where(
          (TravelChallenge item) =>
              item.kind == TravelChallengeKind.preparation &&
              item.tripId == copy.id,
        ),
        isEmpty,
      );
      expect(receiver.travelGrowth.tripSources[copy.id], source.id);
      expect(await receiver.deleteTrip(source.id), isTrue);
      expect(await receiver.importShareBundle(originalShare), isNull);
      receiver.toggleTodo(source.id, source.todos.single.id);
      expect(receiver.travelGrowth.xp, 40);
      await receiver.flushPersistence();
    },
  );
}
