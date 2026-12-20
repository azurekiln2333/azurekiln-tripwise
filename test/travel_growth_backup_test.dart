import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/models/travel_growth.dart';
import 'package:tripwise/services/backup_archive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late DateTime now;
  String? persistedState;
  List<int>? exportedArchive;
  List<int>? selectedArchive;

  String path(String name) => '${directory.path}/$name';

  Future<void> flushState(AppRepository repo) async {
    final String expected = repo.exportJson(pretty: false);
    for (int attempt = 0; attempt < 50; attempt++) {
      if (persistedState == expected) return;
      await Future<void>.delayed(Duration.zero);
    }
    expect(
      persistedState,
      expected,
      reason: 'The queued snapshot must persist.',
    );
  }

  void earnWeeklyKit(AppRepository repo, {String item = 'Check documents'}) {
    final TravelChallenge challenge = repo.growthChallenges.firstWhere(
      (TravelChallenge item) =>
          item.kind == TravelChallengeKind.weeklyKit &&
          item.status == TravelChallengeStatus.available,
    );
    expect(repo.acceptGrowthChallenge(challenge.id), isTrue);
    expect(
      repo.saveTravelKit(
        name: 'My preparation',
        todos: <String>[item],
        packing: const <String>['Reusable bottle'],
        lesson: 'Prepare the night before departure',
      ),
      isNotNull,
    );
  }

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'tripwise_growth_backup_',
    );
    now = DateTime(2026, 10, 2, 10);
    persistedState = null;
    exportedArchive = null;
    selectedArchive = null;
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
              return persistedState;
            case 'write':
              persistedState = args['content'] as String;
              return true;
            case 'cleanupUnusedImages':
              return true;
            case 'readImage':
              return File(path(args['path'] as String)).readAsBytes();
            case 'exportArchiveFile':
              exportedArchive = await File(
                path(args['sourceName'] as String),
              ).readAsBytes();
              return true;
            case 'importArchiveFile':
              if (selectedArchive == null) return null;
              await File(path('selected.zip')).writeAsBytes(selectedArchive!);
              return 'selected.zip';
            case 'deleteTemporaryFile':
              final File file = File(path(args['name'] as String));
              if (await file.exists()) await file.delete();
              return null;
          }
          return null;
        });
  });

  tearDown(() async {
    await Future<void>.delayed(Duration.zero);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
    await directory.delete(recursive: true);
  });

  test(
    'ZIP export and repeated restore replace passport and personal kits',
    () async {
      final AppRepository source = AppRepository(clock: () => now);
      await source.load();
      earnWeeklyKit(source);
      final Trip trip = source.createTrip(
        title: 'Upcoming journey',
        destination: 'Hangzhou',
        startDate: DateTime(2026, 10, 10),
        endDate: DateTime(2026, 10, 12),
      );
      source.addTodo(trip.id, 'Book train');
      final TravelChallenge preparation = source.growthChallenges.firstWhere(
        (TravelChallenge item) => item.kind == TravelChallengeKind.preparation,
      );
      expect(source.acceptGrowthChallenge(preparation.id), isTrue);
      await flushState(source);
      final Map<String, dynamic> expected = source.travelGrowth.toJson();

      expect(await BackupArchiveService.instance.exportToFile(source), isNull);
      expect(exportedArchive, isNotNull);
      final Archive archive = ZipDecoder().decodeBytes(exportedArchive!);
      final ArchiveFile json = archive.files.singleWhere(
        (ArchiveFile file) => file.name == 'tripwise-backup.json',
      );
      final Map<String, dynamic> payload =
          jsonDecode(utf8.decode(json.content as List<int>))
              as Map<String, dynamic>;
      expect(payload['travelGrowth'], expected);
      expect(
        directory.listSync().where(
          (FileSystemEntity file) => file.path.endsWith('.zip'),
        ),
        isEmpty,
        reason: 'The exported temporary archive must be removed.',
      );

      now = now.add(const Duration(days: 7));
      earnWeeklyKit(source, item: 'Check passport expiry');
      expect(source.travelGrowth.xp, 30);
      await flushState(source);
      selectedArchive = exportedArchive;
      expect(
        await BackupArchiveService.instance.importFromFile(source),
        isNull,
      );
      expect(source.travelGrowth.toJson(), expected);
      expect(source.travelGrowth.xp, 15);
      expect(source.travelGrowth.kits, hasLength(1));
      expect(
        await BackupArchiveService.instance.importFromFile(source),
        isNull,
      );
      expect(source.travelGrowth.toJson(), expected);
      await flushState(source);

      final AppRepository restarted = AppRepository(clock: () => now);
      await restarted.load();
      expect(restarted.travelGrowth.toJson(), expected);
      expect(restarted.trips.single.id, trip.id);
      expect(await File(path('selected.zip')).exists(), isFalse);
    },
  );

  test(
    'legacy ZIP replaces growth with empty state without historical XP',
    () async {
      final AppRepository repo = AppRepository(clock: () => now);
      await repo.load();
      earnWeeklyKit(repo);
      final Trip trip = repo.createTrip(
        title: 'Legacy trip',
        destination: 'Dali',
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 3),
      );
      repo.addTodo(trip.id, 'Old completed preparation');
      repo.toggleTodo(trip.id, trip.todos.single.id);
      await flushState(repo);
      final Map<String, dynamic> legacy =
          jsonDecode(repo.exportJson()) as Map<String, dynamic>
            ..remove('travelGrowth');
      selectedArchive = _archive(legacy);

      expect(await BackupArchiveService.instance.importFromFile(repo), isNull);
      expect(repo.trips.single.todos.single.done, isTrue);
      expect(repo.travelGrowth.xp, 0);
      expect(repo.travelGrowth.challenges, isEmpty);
      expect(repo.travelGrowth.awards, isEmpty);
      expect(repo.travelGrowth.kits, isEmpty);
      expect(repo.travelGrowth.selectedCover, PassportCover.blue);
      await flushState(repo);
      final AppRepository restarted = AppRepository(clock: () => now);
      await restarted.load();
      expect(restarted.travelGrowth.xp, 0);
      expect(restarted.travelGrowth.challenges, isEmpty);
    },
  );

  test(
    'malformed growth in ZIP rolls back images and leaves live state intact',
    () async {
      final AppRepository repo = AppRepository(clock: () => now);
      await repo.load();
      earnWeeklyKit(repo);
      final Trip trip = repo.createTrip(
        title: 'Keep my trip',
        destination: 'Suzhou',
        startDate: DateTime(2026, 10, 4),
        endDate: DateTime(2026, 10, 6),
      );
      await flushState(repo);
      final String original = repo.exportJson(pretty: false);
      final File existing = File(path('images/kept.png'));
      await existing.parent.create(recursive: true);
      await existing.writeAsBytes(<int>[1, 2, 3]);
      final Map<String, dynamic> malformed =
          jsonDecode(original) as Map<String, dynamic>;
      final Map<String, dynamic> incomingTrip =
          (malformed['trips'] as List<dynamic>).single as Map<String, dynamic>;
      incomingTrip['title'] = 'Must not replace';
      incomingTrip['media'] = <Map<String, dynamic>>[
        MediaReference(
          id: 'existing-photo',
          dayIndex: 0,
          uri: 'images/kept.png',
        ).toJson(),
        MediaReference(
          id: 'new-photo',
          dayIndex: 0,
          uri: 'images/new.png',
        ).toJson(),
      ];
      final Map<String, dynamic> growth =
          malformed['travelGrowth'] as Map<String, dynamic>;
      (growth['awards'] as List<dynamic>).single['xp'] = -1;
      selectedArchive = _archive(
        malformed,
        images: <String, List<int>>{
          'images/kept.png': <int>[9, 9, 9],
          'images/new.png': <int>[8, 8, 8],
        },
      );

      expect(
        await BackupArchiveService.instance.importFromFile(repo),
        isNotNull,
      );
      expect(repo.exportJson(pretty: false), original);
      expect(repo.tripById(trip.id)!.title, 'Keep my trip');
      expect(repo.travelGrowth.xp, 15);
      expect(persistedState, original);
      expect(await existing.readAsBytes(), <int>[1, 2, 3]);
      expect(await File(path('images/new.png')).exists(), isFalse);
      expect(await File(path('selected.zip')).exists(), isFalse);
      expect(
        directory.listSync().where(
          (FileSystemEntity file) => file.path.contains('tripwise_restore_'),
        ),
        isEmpty,
      );
    },
  );

  test(
    'recycling, clearing trips and restoring preserve earned passport',
    () async {
      final AppRepository repo = AppRepository(clock: () => now);
      await repo.load();
      earnWeeklyKit(repo);
      final Trip trip = repo.createTrip(
        title: 'Preparation trip',
        destination: 'Nanjing',
        startDate: DateTime(2026, 10, 10),
        endDate: DateTime(2026, 10, 12),
      );
      repo.addTodo(trip.id, 'Buy tickets');
      final TravelChallenge challenge = repo.growthChallenges.firstWhere(
        (TravelChallenge item) => item.kind == TravelChallengeKind.preparation,
      );
      expect(repo.acceptGrowthChallenge(challenge.id), isTrue);
      repo.toggleTodo(trip.id, trip.todos.single.id);
      expect(repo.travelGrowth.xp, 55);
      final Map<String, dynamic> earned = repo.travelGrowth.toJson();

      expect(await repo.deleteTrip(trip.id), isTrue);
      expect(repo.travelGrowth.toJson(), earned);
      await repo.clearAll();
      await flushState(repo);
      expect(repo.travelGrowth.toJson(), earned);
      final AppRepository restarted = AppRepository(clock: () => now);
      await restarted.load();
      expect(restarted.travelGrowth.toJson(), earned);
      expect(await restarted.restoreTrip(trip.id), isTrue);
      restarted.toggleTodo(trip.id, trip.todos.single.id);
      restarted.toggleTodo(trip.id, trip.todos.single.id);
      expect(restarted.travelGrowth.toJson(), earned);
      expect(restarted.acceptGrowthChallenge(challenge.id), isFalse);
      await flushState(restarted);
    },
  );
}

List<int> _archive(
  Map<String, dynamic> payload, {
  Map<String, List<int>> images = const <String, List<int>>{},
}) {
  final Uint8List json = Uint8List.fromList(utf8.encode(jsonEncode(payload)));
  final Archive archive = Archive()
    ..addFile(ArchiveFile('tripwise-backup.json', json.length, json));
  for (final MapEntry<String, List<int>> image in images.entries) {
    archive.addFile(ArchiveFile(image.key, image.value.length, image.value));
  }
  return ZipEncoder().encode(archive)!;
}
