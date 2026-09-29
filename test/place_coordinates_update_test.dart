import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/models/models.dart';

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
            final Map<dynamic, dynamic> arguments =
                call.arguments as Map<dynamic, dynamic>;
            writtenJson = arguments['content'] as String;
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
    'coordinate update preserves shared place and daily data and persists',
    () async {
      final AppRepository repo = AppRepository();
      final Trip first = _trip(repo, 'First trip');
      final Trip second = _trip(repo, 'Second trip');
      final Activity visit = Activity(
        id: 'visit',
        title: 'Original attraction',
        dayIndex: 0,
        type: ActivityType.sightseeing,
        placeId: 'shared-attraction',
        time: '09:00',
        note: 'Daily note',
        address: 'Original address',
        ticketInfo: TicketInfo(price: 80, photoPaths: ['images/ticket.jpg']),
      );
      repo.saveDayActivities(first.id, 0, [visit]);
      repo.saveDayActivities(second.id, 1, [
        Activity.fromJson(visit.toJson())
          ..id = 'other-visit'
          ..dayIndex = 1
          ..time = '14:00',
      ]);
      final TripTemplate template = repo.saveTripAsTemplate(first.id)!;
      first.dayActivityOrder[0] = ['visit'];
      final String dailyData = jsonEncode([
        ...first.activities.map((Activity a) => a.toJson()),
        ...second.activities.map((Activity a) => a.toJson()),
      ]);
      final TripPlace place = repo.placeFor(first.activities.single)!;
      final Map<String, dynamic> placeBefore = place.toJson();
      int notifications = 0;
      repo.addListener(() => notifications++);

      expect(
        repo.updateActivityPlaceCoordinates(
          first.id,
          'visit',
          const TripPlaceCoordinates(
            longitude: 120.15,
            latitude: 30.25,
            petalPoiId: 'provider-poi',
          ),
        ),
        isTrue,
      );
      expect(notifications, 1);
      expect(place.longitude, 120.15);
      expect(place.latitude, 30.25);
      expect(place.petalPoiId, 'provider-poi');
      expect(repo.placeFor(second.activities.single), same(place));
      expect(repo.placeFor(template.snapshot.activities.single), same(place));
      final Map<String, dynamic> placeAfter = place.toJson()
        ..remove('longitude')
        ..remove('latitude')
        ..remove('petalPoiId');
      expect(placeAfter, placeBefore);
      expect(
        jsonEncode([
          ...first.activities.map((Activity a) => a.toJson()),
          ...second.activities.map((Activity a) => a.toJson()),
        ]),
        dailyData,
      );
      expect(first.dayActivityOrder[0], ['visit']);
      await Future<void>.delayed(Duration.zero);
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(writtenJson!), isNull);
      final Trip restoredFirst = restored.tripById(first.id)!;
      expect(
        restored.placeFor(restoredFirst.activities.single)!.longitude,
        120.15,
      );
      expect(
        restored.placeFor(restoredFirst.activities.single)!.petalPoiId,
        'provider-poi',
      );
    },
  );

  test('invalid coordinates or activity cannot mutate or notify', () {
    final AppRepository repo = AppRepository();
    final Trip trip = _trip(repo, 'Journey');
    repo.saveDayActivities(trip.id, 0, [
      Activity(id: 'visit', title: 'Attraction', dayIndex: 0),
      Activity(
        id: 'train',
        title: 'Train',
        dayIndex: 0,
        type: ActivityType.transport,
      ),
      Activity(
        id: 'free',
        title: 'Free time',
        dayIndex: 0,
        type: ActivityType.free,
      ),
    ]);
    final String before = repo.exportJson();
    int notifications = 0;
    repo.addListener(() => notifications++);
    for (final TripPlaceCoordinates coordinates in [
      const TripPlaceCoordinates(longitude: double.nan, latitude: 30),
      const TripPlaceCoordinates(longitude: 120, latitude: double.infinity),
      const TripPlaceCoordinates(longitude: -181, latitude: 30),
      const TripPlaceCoordinates(longitude: 181, latitude: 30),
      const TripPlaceCoordinates(longitude: 120, latitude: -91),
      const TripPlaceCoordinates(longitude: 120, latitude: 91),
    ]) {
      expect(
        repo.updateActivityPlaceCoordinates(trip.id, 'visit', coordinates),
        isFalse,
      );
    }
    const TripPlaceCoordinates valid = TripPlaceCoordinates(
      longitude: 120,
      latitude: 30,
    );
    expect(
      repo.updateActivityPlaceCoordinates('missing', 'visit', valid),
      isFalse,
    );
    for (final String id in ['missing', 'train', 'free']) {
      expect(repo.updateActivityPlaceCoordinates(trip.id, id, valid), isFalse);
    }
    expect(notifications, 0);
    expect(repo.exportJson(), before);
  });

  test(
    'legacy unreferenced activity acquires a canonical place on selection',
    () {
      final AppRepository repo = AppRepository();
      final Trip trip = _trip(repo, 'Legacy journey');
      final Activity visit = Activity(
        id: 'legacy',
        title: 'Legacy attraction',
        type: ActivityType.sightseeing,
        dayIndex: 0,
        time: '08:00',
        note: 'Keep daily fields',
      );
      trip.activities.add(visit);
      expect(repo.placeFor(visit), isNull);
      expect(
        repo.updateActivityPlaceCoordinates(
          trip.id,
          visit.id,
          const TripPlaceCoordinates(longitude: 0, latitude: 0),
        ),
        isTrue,
      );
      expect(repo.places, hasLength(1));
      expect(repo.placeFor(visit)!.name, 'Legacy attraction');
      expect(repo.placeFor(visit)!.longitude, 0);
      expect(repo.placeFor(visit)!.latitude, 0);
      expect(visit.time, '08:00');
      expect(visit.note, 'Keep daily fields');
      expect(trip.activities.single, same(visit));
    },
  );
}

Trip _trip(AppRepository repo, String title) => repo.createTrip(
  title: title,
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 2),
);
