import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  String? state;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('tripwise_recycle_');
    state = null;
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
              return state;
            case 'write':
              state = args['content'] as String;
              return true;
            case 'cleanupUnusedImages':
              return true;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('tripwise/storage'),
          null,
        );
    await directory.delete(recursive: true);
  });

  test('deleted trip survives restart in recycler_bin and restores', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final trip = repo.createTrip(
      title: 'Weekend trip',
      destination: 'Hangzhou',
      startDate: DateTime(2026, 10, 1),
      endDate: DateTime(2026, 10, 3),
    );
    repo.addTodo(trip.id, 'Tickets');
    expect(await repo.deleteTrip(trip.id), isTrue);
    expect(repo.trips, isEmpty);
    expect(repo.recycledTrips.single.trip.todos.single.title, 'Tickets');

    final Directory bin = Directory(
      '${directory.path}${Platform.pathSeparator}recycler_bin',
    );
    expect(await bin.exists(), isTrue);
    expect(await bin.list().length, 1);

    final AppRepository restarted = AppRepository();
    await restarted.load();
    expect(restarted.trips, isEmpty);
    expect(restarted.recycledTrips.single.trip.id, trip.id);
    expect(await restarted.restoreTrip(trip.id), isTrue);
    expect(restarted.trips.single.todos.single.title, 'Tickets');
    expect(restarted.recycledTrips, isEmpty);
    expect(await bin.list().length, 0);

    final AppRepository afterRestore = AppRepository();
    await afterRestore.load();
    expect(afterRestore.trips.single.id, trip.id);
  });

  test('permanent deletion removes the archived trip', () async {
    final AppRepository repo = AppRepository();
    await repo.load();
    final trip = repo.createTrip(
      title: 'Old trip',
      destination: 'Dali',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 1, 2),
    );
    expect(await repo.deleteTrip(trip.id), isTrue);
    expect(await repo.permanentlyDeleteTrip(trip.id), isTrue);
    expect(repo.recycledTrips, isEmpty);
    expect(await repo.restoreTrip(trip.id), isFalse);

    final AppRepository restarted = AppRepository();
    await restarted.load();
    expect(restarted.trips, isEmpty);
    expect(restarted.recycledTrips, isEmpty);
  });
}
