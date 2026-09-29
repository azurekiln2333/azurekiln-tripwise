import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripwise/services/petal_map_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  PetalMapMarker marker({int? sequenceNumber}) => PetalMapMarker(
    id: 'activity-id',
    name: 'Museum',
    longitude: 120.1,
    latitude: 30.2,
    sequenceNumber: sequenceNumber,
  );

  test(
    'numbered marker survives the actual platform codec without renumbering',
    () {
      final Map<String, Object> payload = marker(sequenceNumber: 4).toJson();
      const StandardMessageCodec codec = StandardMessageCodec();
      final Map<dynamic, dynamic> decoded =
          codec.decodeMessage(codec.encodeMessage(payload))
              as Map<dynamic, dynamic>;
      expect(decoded['sequenceNumber'], 4);
      expect(decoded['id'], 'activity-id');
      expect(decoded['longitude'], 120.1);
      expect(decoded['latitude'], 30.2);
    },
  );

  test('legacy and invalid sequence numbers omit the optional native key', () {
    for (final int? sequenceNumber in <int?>[null, 0, -1]) {
      expect(
        marker(sequenceNumber: sequenceNumber).toJson(),
        isNot(contains('sequenceNumber')),
      );
    }
  });

  test('nearby attractions keep separated real POIs in provider order', () {
    const List<PetalMapPlace> places = <PetalMapPlace>[
      PetalMapPlace(
        id: 'old-town',
        name: 'Old town',
        longitude: 116.63,
        latitude: 23.66,
      ),
      PetalMapPlace(
        id: 'same-block',
        name: 'Same block',
        longitude: 116.631,
        latitude: 23.661,
      ),
      PetalMapPlace(
        id: 'bridge',
        name: 'Bridge',
        longitude: 116.645,
        latitude: 23.66,
      ),
    ];
    expect(
      PetalMapService.spacedNearbyPlaces(
        places,
      ).map((PetalMapPlace place) => place.id),
      <String>['old-town', 'bridge'],
    );
  });

  test(
    'map update carries numbered markers and finite physical inset',
    () async {
      const MethodChannel channel = MethodChannel('tripwise/map/view');
      final List<MethodCall> calls = <MethodCall>[];
      final TestDefaultBinaryMessenger messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (MethodCall call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      await PetalMapService.updateMap(
        viewId: 17,
        markers: <PetalMapMarker>[marker(sequenceNumber: 3)],
        routes: const <PetalMapRouteSegment>[],
        bottomInsetPixels: 640.5,
      );
      final Map<dynamic, dynamic> arguments =
          calls.single.arguments as Map<dynamic, dynamic>;
      expect(arguments['bottomInsetPixels'], 640.5);
      expect(
        (arguments['markers'] as List<dynamic>).single['sequenceNumber'],
        3,
      );
      expect(arguments, isNot(contains('initialCenter')));

      for (final double invalid in <double>[-1, double.nan, double.infinity]) {
        await PetalMapService.updateMap(
          viewId: 17,
          markers: const <PetalMapMarker>[],
          routes: const <PetalMapRouteSegment>[],
          bottomInsetPixels: invalid,
        );
        expect(
          (calls.last.arguments as Map<dynamic, dynamic>)['bottomInsetPixels'],
          0.0,
        );
      }
    },
  );
}
