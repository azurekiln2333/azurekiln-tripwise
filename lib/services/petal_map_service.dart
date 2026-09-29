import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';

const String _serviceChannelName = 'tripwise/map/service';
const String _viewChannelName = 'tripwise/map/view';

class PetalMapException implements Exception {
  const PetalMapException(this.code);

  final String code;

  @override
  String toString() => 'PetalMapException($code)';
}

class PetalMapCoordinate {
  const PetalMapCoordinate({required this.longitude, required this.latitude});

  final double longitude;
  final double latitude;

  Map<String, Object> toJson() => <String, Object>{
    'longitude': longitude,
    'latitude': latitude,
  };

  factory PetalMapCoordinate.fromJson(Object? value) {
    final Map<Object?, Object?> json = _asMap(value);
    final double longitude = _asDouble(json['longitude']);
    final double latitude = _asDouble(json['latitude']);
    if (longitude < -180 ||
        longitude > 180 ||
        latitude < -90 ||
        latitude > 90) {
      throw const PetalMapException('INVALID_RESPONSE');
    }
    return PetalMapCoordinate(longitude: longitude, latitude: latitude);
  }
}

class PetalMapMarker {
  const PetalMapMarker({
    required this.id,
    required this.name,
    required this.longitude,
    required this.latitude,
    this.address = '',
    this.sequenceNumber,
  });

  final String id;
  final String name;
  final String address;
  final double longitude;
  final double latitude;
  final int? sequenceNumber;

  PetalMapCoordinate get coordinate =>
      PetalMapCoordinate(longitude: longitude, latitude: latitude);

  Map<String, Object> toJson() => <String, Object>{
    'id': id,
    'name': name,
    'address': address,
    if (sequenceNumber != null && sequenceNumber! > 0)
      'sequenceNumber': sequenceNumber!,
    ...coordinate.toJson(),
  };
}

class PetalMapPlace extends PetalMapMarker {
  const PetalMapPlace({
    required super.id,
    required super.name,
    required super.longitude,
    required super.latitude,
    super.address = '',
  });

  String get poiId => id;

  factory PetalMapPlace.fromJson(Object? value) {
    final Map<Object?, Object?> json = _asMap(value);
    final String id = _asString(json['id']);
    final String name = _asString(json['name']);
    final String address = _optionalString(json['address']) ?? '';
    final PetalMapCoordinate coordinate = PetalMapCoordinate.fromJson(json);
    return PetalMapPlace(
      id: id,
      name: name,
      address: address,
      longitude: coordinate.longitude,
      latitude: coordinate.latitude,
    );
  }
}

class PetalMapRouteSegment {
  const PetalMapRouteSegment({
    required this.polyline,
    this.distanceMeters = 0,
    this.durationSeconds = 0,
  });

  final List<PetalMapCoordinate> polyline;
  final double distanceMeters;
  final double durationSeconds;

  Map<String, Object> toJson() => <String, Object>{
    'polyline': polyline
        .map((PetalMapCoordinate point) => point.toJson())
        .toList(),
    'distanceMeters': distanceMeters,
    'durationSeconds': durationSeconds,
  };

  factory PetalMapRouteSegment.fromJson(Object? value) {
    final Map<Object?, Object?> json = _asMap(value);
    final Object? rawPolyline = json['polyline'];
    if (rawPolyline is! List || rawPolyline.length < 2) {
      throw const PetalMapException('INVALID_RESPONSE');
    }
    return PetalMapRouteSegment(
      polyline: rawPolyline.map(PetalMapCoordinate.fromJson).toList(),
      distanceMeters: _optionalDouble(json['distanceMeters']) ?? 0,
      durationSeconds: _optionalDouble(json['durationSeconds']) ?? 0,
    );
  }
}

class PetalMapRouteResult {
  const PetalMapRouteResult({required this.mode, required this.segments});

  final String mode;
  final List<PetalMapRouteSegment> segments;
}

class PetalMapViewEvent {
  const PetalMapViewEvent({
    required this.viewId,
    this.markerId,
    this.status,
    this.errorCode,
  });

  final int viewId;
  final String? markerId;
  final String? status;
  final String? errorCode;
}

class PetalMapService {
  PetalMapService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(_serviceChannelName) {
    _ensureViewEvents();
  }

  final MethodChannel _channel;

  static const MethodChannel _viewChannel = MethodChannel(_viewChannelName);
  static final StreamController<PetalMapViewEvent> _viewEventController =
      StreamController<PetalMapViewEvent>.broadcast();
  static bool _viewHandlerInstalled = false;

  static Stream<PetalMapViewEvent> get viewEvents {
    _ensureViewEvents();
    return _viewEventController.stream;
  }

  Future<List<PetalMapPlace>> searchPlaces({
    required String keyword,
    String? city,
  }) async {
    if (keyword.trim().isEmpty) {
      throw const PetalMapException('INVALID_ARGUMENT');
    }
    final Object? response = await _invoke('searchPlaces', <String, Object>{
      'keyword': keyword.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    });
    return _decodePlaces(response);
  }

  Future<PetalMapCoordinate> currentLocation() async {
    final Object? response = await _invoke(
      'currentLocation',
      <String, Object>{},
    );
    return PetalMapCoordinate.fromJson(response);
  }

  Future<List<PetalMapPlace>> nearbyAttractions(
    PetalMapCoordinate center,
  ) async {
    final Object? response = await _invoke(
      'nearbyAttractions',
      center.toJson(),
    );
    return spacedNearbyPlaces(_decodePlaces(response));
  }

  static List<PetalMapPlace> spacedNearbyPlaces(List<PetalMapPlace> places) {
    final List<PetalMapPlace> selected = <PetalMapPlace>[];
    for (final PetalMapPlace place in places) {
      final bool overlaps = selected.any((PetalMapPlace existing) {
        final double latitudeMeters =
            (place.latitude - existing.latitude) * 111195;
        final double meanLatitude =
            (place.latitude + existing.latitude) / 2 * math.pi / 180;
        final double longitudeMeters =
            (place.longitude - existing.longitude) *
            111195 *
            math.cos(meanLatitude);
        return latitudeMeters * latitudeMeters +
                longitudeMeters * longitudeMeters <
            900 * 900;
      });
      if (!overlaps) selected.add(place);
      if (selected.length == 8) break;
    }
    return selected;
  }

  Future<List<PetalMapPlace>> geocode({
    required String address,
    String? city,
  }) async {
    if (address.trim().isEmpty) {
      throw const PetalMapException('INVALID_ARGUMENT');
    }
    final Object? response = await _invoke('geocode', <String, Object>{
      'address': address.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
    });
    return _decodePlaces(response);
  }

  Future<PetalMapRouteResult> planRoute({
    required String mode,
    required List<PetalMapCoordinate> points,
  }) async {
    if (points.length < 2) {
      throw const PetalMapException('INVALID_ARGUMENT');
    }
    final Object? response = await _invoke('planRoute', <String, Object>{
      'mode': mode,
      'points': points
          .map((PetalMapCoordinate point) => point.toJson())
          .toList(),
    });
    final Map<Object?, Object?> json = _asMap(response);
    final Object? rawSegments = json['segments'];
    if (rawSegments is! List || rawSegments.length != points.length - 1) {
      throw const PetalMapException('MAP_ROUTE_FAILED');
    }
    return PetalMapRouteResult(
      mode: _optionalString(json['mode']) ?? mode,
      segments: rawSegments.map(PetalMapRouteSegment.fromJson).toList(),
    );
  }

  Future<Object?> _invoke(String method, Map<String, Object> arguments) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } on PlatformException catch (error) {
      throw PetalMapException(_normalizeErrorCode(error.code));
    } on MissingPluginException {
      throw const PetalMapException('MAP_UNAVAILABLE');
    }
  }

  static Future<void> updateMap({
    required int viewId,
    required List<PetalMapMarker> markers,
    required List<PetalMapRouteSegment> routes,
    PetalMapCoordinate? initialCenter,
    String? selectedMarkerId,
    double bottomInsetPixels = 0,
  }) async {
    _ensureViewEvents();
    try {
      await _viewChannel.invokeMethod<void>('updateMap', <String, Object>{
        'viewId': viewId,
        'markers': markers
            .map((PetalMapMarker marker) => marker.toJson())
            .toList(),
        'routes': routes
            .map(
              (PetalMapRouteSegment route) => route.polyline
                  .map((PetalMapCoordinate point) => point.toJson())
                  .toList(),
            )
            .toList(),
        if (initialCenter != null) 'initialCenter': initialCenter.toJson(),
        'selectedMarkerId': selectedMarkerId ?? '',
        'bottomInsetPixels':
            bottomInsetPixels.isFinite && bottomInsetPixels >= 0
            ? bottomInsetPixels
            : 0.0,
      });
    } on PlatformException catch (error) {
      throw PetalMapException(_normalizeErrorCode(error.code));
    } on MissingPluginException {
      throw const PetalMapException('MAP_UNAVAILABLE');
    }
  }

  static void _ensureViewEvents() {
    if (_viewHandlerInstalled) {
      return;
    }
    _viewHandlerInstalled = true;
    _viewChannel.setMethodCallHandler((MethodCall call) async {
      final Map<Object?, Object?> json = _asMap(call.arguments);
      final int? viewId = _optionalInt(json['viewId']);
      if (viewId == null) {
        return null;
      }
      if (call.method == 'markerTapped') {
        _viewEventController.add(
          PetalMapViewEvent(
            viewId: viewId,
            markerId: _optionalString(json['markerId']),
          ),
        );
      } else if (call.method == 'mapStatus') {
        _viewEventController.add(
          PetalMapViewEvent(
            viewId: viewId,
            status: _optionalString(json['status']),
            errorCode: _optionalString(json['code']),
          ),
        );
      }
      return null;
    });
  }

  static List<PetalMapPlace> _decodePlaces(Object? response) {
    final Map<Object?, Object?> json = _asMap(response);
    final Object? rawPlaces = json['places'];
    if (rawPlaces is! List) {
      throw const PetalMapException('INVALID_RESPONSE');
    }
    return rawPlaces.map(PetalMapPlace.fromJson).toList();
  }

  static String _normalizeErrorCode(String code) {
    const Set<String> knownCodes = <String>{
      'INVALID_ARGUMENT',
      'MAP_AUTH_FAILED',
      'MAP_NOT_ENABLED',
      'MAP_NETWORK_UNAVAILABLE',
      'MAP_NO_RESULT',
      'MAP_ROUTE_FAILED',
      'MAP_UNSUPPORTED_MODE',
      'MAP_VIEW_NOT_FOUND',
      'MAP_UNAVAILABLE',
      'LOCATION_PERMISSION_DENIED',
      'LOCATION_UNAVAILABLE',
    };
    return knownCodes.contains(code) ? code : 'MAP_UNAVAILABLE';
  }
}

Map<Object?, Object?> _asMap(Object? value) {
  if (value is Map) {
    return Map<Object?, Object?>.from(value);
  }
  throw const PetalMapException('INVALID_RESPONSE');
}

String _asString(Object? value) {
  if (value is String && value.isNotEmpty) {
    return value;
  }
  throw const PetalMapException('INVALID_RESPONSE');
}

String? _optionalString(Object? value) => value is String ? value : null;

double _asDouble(Object? value) {
  final double? number = _optionalDouble(value);
  if (number != null) {
    return number;
  }
  throw const PetalMapException('INVALID_RESPONSE');
}

double? _optionalDouble(Object? value) {
  if (value is num && value.isFinite) {
    return value.toDouble();
  }
  return null;
}

int? _optionalInt(Object? value) => value is int ? value : null;
