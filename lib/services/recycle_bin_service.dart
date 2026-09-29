import 'dart:convert';
import 'dart:io';

import '../models/models.dart';
import 'storage_bridge.dart';

class RecycledTrip {
  const RecycledTrip({
    required this.trip,
    required this.deletedAt,
    required this.places,
  });

  final Trip trip;
  final DateTime deletedAt;
  final List<TripPlace> places;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'version': 1,
    'deletedAt': deletedAt.toIso8601String(),
    'trip': trip.toJson(),
    'places': places.map((TripPlace place) => place.toJson()).toList(),
  };

  factory RecycledTrip.fromJson(Map<String, dynamic> json) => RecycledTrip(
    trip: Trip.fromJson(json['trip'] as Map<String, dynamic>),
    deletedAt: DateTime.parse(json['deletedAt'] as String),
    places: (json['places'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (dynamic place) => TripPlace.fromJson(place as Map<String, dynamic>),
        )
        .toList(),
  );
}

class RecycleBinService {
  RecycleBinService({StorageBridge? storage})
    : _storage = storage ?? StorageBridge.instance;

  final StorageBridge _storage;
  bool hadUnreadableFiles = false;

  Future<Directory?> _directory() async {
    final String? root = await _storage.getFilesDirectory();
    if (root == null || root.isEmpty) return null;
    return Directory('$root${Platform.pathSeparator}recycler_bin');
  }

  String _fileName(String id) => '${base64Url.encode(utf8.encode(id))}.json';

  Future<List<RecycledTrip>> load() async {
    hadUnreadableFiles = false;
    final Directory? directory = await _directory();
    if (directory == null || !await directory.exists()) return <RecycledTrip>[];
    final List<RecycledTrip> trips = <RecycledTrip>[];
    await for (final FileSystemEntity entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.json')) continue;
      try {
        trips.add(
          RecycledTrip.fromJson(
            jsonDecode(await entity.readAsString()) as Map<String, dynamic>,
          ),
        );
      } on FormatException {
        hadUnreadableFiles = true;
        // Leave damaged files in place for manual recovery.
      } catch (_) {
        hadUnreadableFiles = true;
        // Leave damaged files in place for manual recovery.
      }
    }
    trips.sort(
      (RecycledTrip a, RecycledTrip b) => b.deletedAt.compareTo(a.deletedAt),
    );
    return trips;
  }

  Future<bool> save(RecycledTrip item) async {
    final Directory? directory = await _directory();
    if (directory == null) return Platform.operatingSystem != 'ohos';
    final File file = File(
      '${directory.path}${Platform.pathSeparator}${_fileName(item.trip.id)}',
    );
    final File temporary = File('${file.path}.tmp');
    try {
      await directory.create(recursive: true);
      await temporary.writeAsString(jsonEncode(item.toJson()), flush: true);
      await temporary.rename(file.path);
      return true;
    } on FileSystemException {
      return false;
    }
  }

  Future<bool> remove(String id) async {
    final Directory? directory = await _directory();
    if (directory == null) return Platform.operatingSystem != 'ohos';
    final File file = File(
      '${directory.path}${Platform.pathSeparator}${_fileName(id)}',
    );
    try {
      if (await file.exists()) await file.delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
