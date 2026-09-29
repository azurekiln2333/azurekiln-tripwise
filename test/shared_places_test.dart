import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/data/app_repository.dart';
import 'package:tripwise/l10n/app_localizations.dart';
import 'package:tripwise/models/data_transfer_failure.dart';
import 'package:tripwise/models/models.dart';
import 'package:tripwise/pages/daily_route_edit_page.dart';
import 'package:tripwise/services/trip_share_service.dart';
import 'package:tripwise/widgets/app_scope.dart' show AppScope;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  String? storedJson;
  List<String> retainedImages = <String>[];

  setUp(() {
    storedJson = null;
    retainedImages = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('tripwise/storage'), (
          MethodCall call,
        ) async {
          if (call.method == 'read') return storedJson;
          if (call.method == 'filesDirectory') return null;
          if (call.method == 'cleanupUnusedImages') {
            final Map<dynamic, dynamic> arguments =
                call.arguments as Map<dynamic, dynamic>;
            retainedImages = List<String>.from(
              arguments['referencedPaths'] as List<dynamic>,
            );
            return true;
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
    'legacy catalogues preserve day references and conflicting place IDs',
    () async {
      final Trip first = _trip('first', <Activity>[
        _activity('visit-1', placeId: 'local-place', time: '08:00'),
        _activity('visit-2', day: 1, placeId: 'local-place', time: '17:00'),
        _activity('hotel', type: ActivityType.hotel, title: 'Hotel'),
        _activity('duplicate-name', title: 'School'),
      ]);
      final Trip second = _trip('second', <Activity>[
        _activity('visit-3', placeId: 'local-place'),
      ]);
      final Map<String, dynamic> firstJson = first.toJson()
        ..['places'] = <Map<String, dynamic>>[
          TripPlace(
            id: 'local-place',
            name: 'School',
            type: ActivityType.location,
            address: 'First address',
            longitude: 120,
            latitude: 30,
            ticketInfo: TicketInfo(
              price: 20,
              photoPaths: <String>['images/ticket.jpg'],
            ),
          ).toJson(),
        ];
      final Map<String, dynamic> secondJson = second.toJson()
        ..['places'] = <Map<String, dynamic>>[
          TripPlace(
            id: 'local-place',
            name: 'School',
            type: ActivityType.location,
            address: 'Another address',
          ).toJson(),
        ];
      storedJson = _backup(<Map<String, dynamic>>[firstJson, secondJson]);
      final AppRepository repo = AppRepository();
      await repo.load();

      final Trip loadedFirst = repo.tripById('first')!;
      final Trip loadedSecond = repo.tripById('second')!;
      expect(repo.places, hasLength(4));
      expect(
        loadedFirst.activities[0].placeId,
        loadedFirst.activities[1].placeId,
      );
      expect(
        loadedSecond.activities.single.placeId,
        isNot(loadedFirst.activities.first.placeId),
      );
      expect(
        repo.placeFor(loadedFirst.activities.first)!.address,
        'First address',
      );
      expect(
        repo.placeFor(loadedSecond.activities.single)!.address,
        'Another address',
      );
      expect(
        loadedFirst.activities.map((Activity a) => a.time).take(2),
        <String>['08:00', '17:00'],
      );
      expect(
        repo.placeFor(loadedFirst.activities[2])!.type,
        ActivityType.hotel,
      );
      expect(retainedImages, contains('images/ticket.jpg'));

      final Map<String, dynamic> exported =
          jsonDecode(repo.exportJson()) as Map<String, dynamic>;
      expect(exported['version'], 3);
      expect(
        (exported['trips'] as List<dynamic>).first,
        isNot(contains('places')),
      );
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(jsonEncode(exported)), isNull);
      expect(restored.places, hasLength(4));
      expect(
        restored
            .placeFor(restored.tripById('first')!.activities.first)!
            .longitude,
        120,
      );
    },
  );

  test(
    'one app place is reused by multiple trips with independent schedules',
    () async {
      final AppRepository repo = AppRepository();
      final Trip first = _createTrip(repo, 'First');
      final Trip second = _createTrip(repo, 'Second');
      repo.saveDayActivities(
        first.id,
        0,
        <Activity>[
          _activity(
              'hotel-1',
              type: ActivityType.hotel,
              title: 'Hotel',
              time: '18:00',
            )
            ..note = 'First note'
            ..done = true,
        ],
        placeLocationsByItemIndex: <int, TripPlaceCoordinates>{
          0: const TripPlaceCoordinates(
            longitude: 120,
            latitude: 30,
            petalPoiId: 'poi',
          ),
        },
      );
      final TripPlace place = repo.places.single;
      repo.saveDayActivities(second.id, 1, <Activity>[
        _activity(
          'hotel-2',
          type: ActivityType.hotel,
          title: place.name,
          placeId: place.id,
          time: '20:00',
        )..note = 'Second note',
      ]);
      expect(repo.places, hasLength(1));
      expect(
        repo.placeFor(first.activities.single),
        same(repo.placeFor(second.activities.single)),
      );

      final Activity edited =
          Activity.fromJson(second.activities.single.toJson())
            ..title = 'Renamed hotel'
            ..address = 'Updated address';
      repo.saveDayActivities(second.id, 1, <Activity>[edited]);
      expect(first.activities.single.title, 'Renamed hotel');
      expect(first.activities.single.time, '18:00');
      expect(first.activities.single.note, 'First note');
      expect(first.activities.single.done, isTrue);
      expect(second.activities.single.time, '20:00');
      expect(second.activities.single.note, 'Second note');
      expect(repo.places.single.petalPoiId, 'poi');

      final TripTemplate template = repo.saveTripAsTemplate(first.id)!;
      final Trip copy = repo.createTripFromTemplate(template.id)!;
      expect(copy.activities.single.placeId, place.id);
      expect(repo.places, hasLength(1));
      await repo.deleteTrip(first.id);
      await repo.deleteTrip(second.id);
      expect(repo.places, hasLength(1));
      expect(repo.placeFor(copy.activities.single)!.address, 'Updated address');
    },
  );

  test(
    'global place photos survive trip deletion and removed photos stay removed',
    () async {
      final AppRepository repo = AppRepository();
      final Trip first = _createTrip(repo, 'First');
      final Trip second = _createTrip(repo, 'Second');
      repo.saveDayActivities(first.id, 0, <Activity>[
        _activity('sight', title: 'Sight', type: ActivityType.sightseeing)
          ..ticketInfo = TicketInfo(photoPaths: <String>['images/ticket.jpg']),
      ]);
      final TripPlace place = repo.places.single;
      repo.saveDayActivities(second.id, 0, <Activity>[
        _activity(
          'other-visit',
          title: 'Sight',
          type: ActivityType.sightseeing,
          placeId: place.id,
        )..ticketInfo = place.ticketInfo!.copy(),
      ]);
      final TripTemplate template = repo.saveTripAsTemplate(first.id)!;
      await repo.deleteTrip(first.id);
      await repo.cleanupLocalImages();
      expect(retainedImages, contains('images/ticket.jpg'));
      final Activity edited = Activity.fromJson(
        second.activities.single.toJson(),
      )..ticketInfo = null;
      repo.saveDayActivities(second.id, 0, <Activity>[edited]);
      expect(place.ticketInfo, isNull);
      expect(second.activities.single.ticketInfo, isNull);
      expect(template.snapshot.activities.single.ticketInfo, isNull);
      await repo.cleanupLocalImages();
      expect(retainedImages, contains('images/ticket.jpg'));
      await repo.deleteTrip(second.id);
      final AppRepository restored = AppRepository();
      expect(await restored.importJson(repo.exportJson()), isNull);
      expect(restored.trips, isEmpty);
      expect(restored.places.single.name, 'Sight');
    },
  );

  test(
    'share bundles carry referenced places and remap conflicting library IDs',
    () async {
      final AppRepository source = AppRepository();
      final Trip trip = _createTrip(source, 'Shared');
      source.saveDayActivities(
        trip.id,
        0,
        <Activity>[_activity('a', title: 'Incoming')],
        placeLocationsByItemIndex: <int, TripPlaceCoordinates>{
          0: const TripPlaceCoordinates(longitude: 121, latitude: 31),
        },
      );
      final TripPlace incoming = source.places.single;
      final AppRepository target = AppRepository();
      final Trip existing = _trip('existing', <Activity>[
        _activity('b', title: 'Existing', placeId: incoming.id),
      ]);
      final Map<String, dynamic> payload =
          jsonDecode(_backup(<Map<String, dynamic>>[existing.toJson()]))
              as Map<String, dynamic>;
      payload['places'] = <Map<String, dynamic>>[
        TripPlace(
          id: incoming.id,
          name: 'Existing',
          type: ActivityType.location,
        ).toJson(),
      ];
      expect(await target.importJson(jsonEncode(payload)), isNull);
      final String bundle = TripShareService.encodeBundle(
        trip,
        places: source.placesForTrip(trip),
      );
      expect(await target.importShareBundle(bundle), isNull);
      final Activity imported = target.tripById(trip.id)!.activities.single;
      expect(imported.placeId, isNot(incoming.id));
      expect(target.placeFor(imported)!.name, 'Incoming');
      expect(target.placeFor(imported)!.longitude, 121);
      expect(target.placeById(incoming.id)!.name, 'Existing');
    },
  );

  test('invalid global catalogue does not replace current app data', () async {
    final AppRepository repo = AppRepository();
    final Trip trip = _createTrip(repo, 'Keep');
    repo.saveDayActivities(trip.id, 0, <Activity>[_activity('a')]);
    final String before = repo.exportJson(pretty: false);
    final Map<String, dynamic> invalid =
        jsonDecode(before) as Map<String, dynamic>;
    final List<dynamic> places = invalid['places'] as List<dynamic>;
    places.add(places.single);
    expect(
      await repo.importJson(jsonEncode(invalid)),
      DataTransferFailure.invalidBackupData,
    );
    expect(repo.exportJson(pretty: false), before);
  });

  testWidgets(
    'shared selector reuses another trip hotel on a narrow English screen',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      final AppRepository repo = AppRepository();
      final Trip source = _createTrip(repo, 'Source');
      final Trip target = _createTrip(repo, 'Target');
      repo.saveDayActivities(source.id, 0, <Activity>[
        _activity('hotel', type: ActivityType.hotel, title: 'Shared hotel'),
        _activity('station', title: 'Rail station'),
      ]);
      final String sharedId = source.activities.first.placeId!;
      await tester.pumpWidget(
        AppScope(
          repository: repo,
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: DailyRouteEditPage(tripId: target.id, dayIndex: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reuse a shared place'));
      await tester.pumpAndSettle();
      expect(find.text('Shared hotel'), findsOneWidget);
      expect(find.text('Rail station'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 220);
      await tester.enterText(find.byType(TextField), 'hotel');
      await tester.pumpAndSettle();
      expect(find.text('Rail station'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Shared hotel'));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(target.activities.single.placeId, sharedId);
      expect(repo.places, hasLength(2));
      expect(tester.takeException(), isNull);
    },
  );
}

Trip _trip(String id, List<Activity> activities) => Trip(
  id: id,
  title: id,
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 2),
  activities: activities,
);

Trip _createTrip(AppRepository repo, String title) => repo.createTrip(
  title: title,
  destination: 'City',
  startDate: DateTime(2026, 10, 1),
  endDate: DateTime(2026, 10, 2),
);

Activity _activity(
  String id, {
  int day = 0,
  String title = 'School',
  String? placeId,
  String? time,
  ActivityType type = ActivityType.location,
}) => Activity(
  id: id,
  dayIndex: day,
  title: title,
  placeId: placeId,
  time: time,
  type: type,
);

String _backup(List<Map<String, dynamic>> trips) => jsonEncode(
  <String, dynamic>{'version': 2, 'trips': trips, 'favorites': <String>[]},
);
