import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/data_transfer_failure.dart';
import '../models/models.dart';
import '../models/travel_growth.dart';
import '../services/ai_service.dart';
import '../services/travel_growth_service.dart';
import '../services/trip_finance_service.dart';
import '../services/storage_bridge.dart';
import '../services/recycle_bin_service.dart';
import '../services/trip_share_service.dart';
import '../services/transport_schedule_service.dart';
import 'seed_data.dart';

/// 全局数据仓库:持有行程、收藏与目的地库,负责增删改查、统计与 JSON 持久化。
/// ohos 上通过 StorageBridge 写入沙箱文件;其他平台退化为内存模式。
/// 首次启动为空数据,不预置任何示例行程。
class AppRepository extends ChangeNotifier {
  AppRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _destinations = List<Destination>.of(kDestinations);
  }

  static const String _storageFile = 'tripwise_state.json';

  final StorageBridge _storage = StorageBridge.instance;
  final RecycleBinService _recycleBin = RecycleBinService();
  final Random _random = Random();
  final DateTime Function() _clock;
  TravelGrowthState _travelGrowth = TravelGrowthState();

  late final List<Destination> _destinations;
  List<Trip> _trips = <Trip>[];
  List<RecycledTrip> _recycledTrips = <RecycledTrip>[];
  List<TripTemplate> _templates = <TripTemplate>[];
  List<TripPlace> _places = <TripPlace>[];
  final Set<String> _favoriteIds = <String>{};
  bool _remindersEnabled = true;
  bool _loaded = false;
  bool _persisted = false;
  Future<void> _persistQueue = Future<void>.value();

  bool get loaded => _loaded;
  TravelGrowthState get travelGrowth => _travelGrowth;
  DateTime get growthNow => _clock();
  Future<void> flushPersistence() => _persistQueue;
  List<TravelChallenge> get growthChallenges =>
      TravelGrowthService.challenges(_travelGrowth, _trips, _clock());
  bool get persisted => _persisted;
  List<Trip> get trips => List<Trip>.unmodifiable(_trips);
  List<RecycledTrip> get recycledTrips =>
      List<RecycledTrip>.unmodifiable(_recycledTrips);
  List<TripPlace> get places => List<TripPlace>.unmodifiable(_places);
  List<TripTemplate> get templates =>
      List<TripTemplate>.unmodifiable(_templates);
  bool get remindersEnabled => _remindersEnabled;
  List<Destination> get destinations =>
      List<Destination>.unmodifiable(_destinations);

  /// 收藏的目的地(按收藏顺序)。
  List<Destination> get favoriteDestinations {
    final List<Destination> result = <Destination>[];
    for (final String id in _favoriteIds) {
      final Destination? d = destinationById(id);
      if (d != null) result.add(d);
    }
    return result;
  }

  bool isFavorite(String destinationId) => _favoriteIds.contains(destinationId);

  void toggleFavorite(String destinationId) {
    if (!_favoriteIds.add(destinationId)) {
      _favoriteIds.remove(destinationId);
    }
    _notifyAndPersist();
  }

  void setRemindersEnabled(bool enabled) {
    if (_remindersEnabled == enabled) return;
    _remindersEnabled = enabled;
    _notifyAndPersist();
  }

  bool acceptGrowthChallenge(String challengeId) {
    final TravelGrowthState? next = TravelGrowthService.accept(
      _travelGrowth,
      _trips,
      challengeId,
      _clock(),
    );
    if (next == null) return false;
    _travelGrowth = next;
    _notifyAndPersist();
    return true;
  }

  bool cancelGrowthChallenge(String challengeId) {
    final int index = _travelGrowth.challenges.indexWhere(
      (TravelChallenge item) =>
          item.id == challengeId &&
          item.status == TravelChallengeStatus.active &&
          !TravelGrowthService.isExpired(item, _clock()),
    );
    if (index < 0) return false;
    final List<TravelChallenge> challenges = List<TravelChallenge>.of(
      _travelGrowth.challenges,
    );
    challenges[index] = challenges[index].copyWith(
      status: TravelChallengeStatus.cancelled,
    );
    _travelGrowth = _travelGrowth.copyWith(challenges: challenges);
    _notifyAndPersist();
    return true;
  }

  bool selectPassportCover(PassportCover cover) {
    if (!_travelGrowth.isCoverUnlocked(cover)) return false;
    if (_travelGrowth.selectedCover == cover) return true;
    _travelGrowth = _travelGrowth.copyWith(selectedCover: cover);
    _notifyAndPersist();
    return true;
  }

  TravelKit? kitDraftFromTrip(String tripId) {
    final Trip? trip = tripById(tripId);
    if (trip == null || (trip.todos.isEmpty && trip.packing.isEmpty)) {
      return null;
    }
    return TravelKit(
      id: '',
      name: trip.title,
      todos: _kitLines(trip.todos.map((Todo item) => item.title)),
      packing: _kitLines(trip.packing.map((PackItem item) => item.name)),
      lesson: '',
      sourceTripId: trip.id,
      updatedAt: _clock(),
    );
  }

  TravelKit? saveTravelKit({
    String? id,
    required String name,
    required List<String> todos,
    required List<String> packing,
    required String lesson,
    String? sourceTripId,
  }) {
    final List<String> cleanTodos = _kitLines(todos);
    final List<String> cleanPacking = _kitLines(packing);
    if (name.trim().isEmpty || (cleanTodos.isEmpty && cleanPacking.isEmpty)) {
      return null;
    }
    TravelKit? previous;
    if (id != null && id.isNotEmpty) {
      for (final TravelKit kit in _travelGrowth.kits) {
        if (kit.id == id) previous = kit;
      }
      if (previous == null) return null;
      // The source belongs to the kit; changing it cannot manufacture a reflection.
      sourceTripId = previous.sourceTripId;
    }
    final Trip? source = sourceTripId == null ? null : tripById(sourceTripId);
    if (previous == null &&
        sourceTripId != null &&
        (source == null ||
            !TravelGrowthService.day(
              _clock(),
            ).isAfter(TravelGrowthService.day(source.endDate)))) {
      return null;
    }
    final TravelKit kit = TravelKit(
      id: previous?.id ?? _newId(),
      name: name.trim(),
      todos: cleanTodos,
      packing: cleanPacking,
      lesson: lesson.trim(),
      sourceTripId: sourceTripId,
      updatedAt: _clock(),
    );
    _travelGrowth = TravelGrowthService.kitSaved(
      _travelGrowth,
      kit,
      source,
      _clock(),
    );
    _notifyAndPersist();
    return kit;
  }

  bool deleteTravelKit(String kitId) {
    if (!_travelGrowth.kits.any((TravelKit kit) => kit.id == kitId)) {
      return false;
    }
    _travelGrowth = _travelGrowth.copyWith(
      kits: _travelGrowth.kits
          .where((TravelKit kit) => kit.id != kitId)
          .toList(),
    );
    _notifyAndPersist();
    return true;
  }

  bool applyTravelKit(String kitId, String tripId) {
    final Trip? trip = tripById(tripId);
    TravelKit? kit;
    for (final TravelKit item in _travelGrowth.kits) {
      if (item.id == kitId) kit = item;
    }
    if (trip == null ||
        kit == null ||
        kit.sourceTripId == trip.id ||
        TravelGrowthService.day(
          _clock(),
        ).isAfter(TravelGrowthService.day(trip.endDate))) {
      return false;
    }
    trip.todos.addAll(
      kit.todos.map((String text) => Todo(id: _newId(), title: text)),
    );
    trip.packing.addAll(
      kit.packing.map((String text) => PackItem(id: _newId(), name: text)),
    );
    _notifyAndPersist();
    return true;
  }

  static List<String> _kitLines(Iterable<String> lines) => lines
      .map((String value) => value.trim())
      .where((String value) => value.isNotEmpty)
      .toSet()
      .toList();

  void _recordGrowthPreparation(Trip trip, String target) {
    _travelGrowth = TravelGrowthService.preparationCompleted(
      _travelGrowth,
      trip,
      target,
      _clock(),
    );
  }

  // ---------- 查询 ----------

  Trip? tripById(String id) {
    for (final Trip trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  TripPlace? placeById(String id) {
    for (final TripPlace place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  TripPlace? placeFor(Activity activity) {
    final String? id = activity.placeId;
    return id == null ? null : placeById(id);
  }

  List<TripPlace> placesForTrip(Trip trip) {
    final Set<String> ids =
        trip.activities
            .map((Activity activity) => activity.placeId)
            .whereType<String>()
            .toSet()
          ..addAll(trip.attractionPlaceIds);
    return _places.where((TripPlace place) => ids.contains(place.id)).toList();
  }

  TripPlace? addTripAttraction(
    String tripId, {
    required String name,
    String? address,
    TripPlaceCoordinates? coordinates,
  }) {
    final Trip? trip = tripById(tripId);
    final String trimmedName = name.trim();
    if (trip == null ||
        trimmedName.isEmpty ||
        (coordinates != null && !_validPlaceCoordinates(coordinates))) {
      return null;
    }
    final String? poiId = coordinates?.petalPoiId?.trim();
    if (poiId != null && poiId.isNotEmpty) {
      for (final TripPlace existing in _places) {
        if (existing.type != ActivityType.sightseeing ||
            existing.petalPoiId != poiId) {
          continue;
        }
        if (!trip.attractionPlaceIds.contains(existing.id)) {
          trip.attractionPlaceIds.add(existing.id);
          _notifyAndPersist();
        }
        return existing;
      }
    }
    final TripPlace place = TripPlace(
      id: _newId(),
      name: trimmedName,
      type: ActivityType.sightseeing,
      address: _optionalText(address),
    );
    if (coordinates != null) place.updateCoordinates(coordinates);
    _places.add(place);
    trip.attractionPlaceIds.add(place.id);
    _notifyAndPersist();
    return place;
  }

  Activity? scheduleTripAttraction(
    String tripId,
    String placeId,
    int dayIndex,
  ) {
    final Trip? trip = tripById(tripId);
    final TripPlace? place = placeById(placeId);
    if (trip == null ||
        dayIndex < 0 ||
        dayIndex >= trip.dayCount ||
        !trip.attractionPlaceIds.contains(placeId) ||
        place?.type != ActivityType.sightseeing) {
      return null;
    }
    for (final Activity activity in trip.activitiesOf(dayIndex)) {
      if (activity.placeId == placeId) return activity;
    }
    final Activity activity = Activity(
      id: _newId(),
      dayIndex: dayIndex,
      title: place!.name,
      type: ActivityType.sightseeing,
      placeId: placeId,
    );
    place.applyTo(activity);
    trip.activities.add(activity);
    _notifyAndPersist();
    return activity;
  }

  bool updateTripAttraction(
    String tripId,
    String placeId, {
    required String name,
    String? address,
    TripPlaceCoordinates? coordinates,
  }) {
    final Trip? trip = tripById(tripId);
    final TripPlace? place = placeById(placeId);
    final String trimmedName = name.trim();
    if (trip == null ||
        !trip.attractionPlaceIds.contains(placeId) ||
        place?.type != ActivityType.sightseeing ||
        trimmedName.isEmpty ||
        (coordinates != null && !_validPlaceCoordinates(coordinates))) {
      return false;
    }
    place!
      ..name = trimmedName
      ..address = _optionalText(address);
    if (coordinates != null) place.updateCoordinates(coordinates);
    _notifyAndPersist();
    return true;
  }

  bool _validPlaceCoordinates(TripPlaceCoordinates coordinates) =>
      coordinates.longitude.isFinite &&
      coordinates.latitude.isFinite &&
      coordinates.longitude >= -180 &&
      coordinates.longitude <= 180 &&
      coordinates.latitude >= -90 &&
      coordinates.latitude <= 90;

  void removeTripAttraction(String tripId, String placeId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    if (trip.attractionPlaceIds.remove(placeId)) _notifyAndPersist();
  }

  Destination? destinationById(String id) {
    for (final Destination d in _destinations) {
      if (d.id == id) return d;
    }
    return null;
  }

  Destination? destinationByName(String name) {
    for (final Destination d in _destinations) {
      if (d.name == name) return d;
    }
    return null;
  }

  /// 最早开始的未结束行程，优先展示进行中的行程。
  Trip? get nextUpcomingTrip {
    final List<Trip> upcoming = List<Trip>.of(upcomingTrips);
    if (upcoming.isEmpty) return null;
    upcoming.sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    return upcoming.first;
  }

  List<Trip> get upcomingTrips =>
      _trips.where((Trip t) => t.status != TripStatus.ended).toList();

  List<Trip> get pastTrips =>
      _trips.where((Trip t) => t.status == TripStatus.ended).toList();

  DateTime get _today => DateTime.now().withoutTime();

  int get openTodoCount {
    int count = 0;
    for (final Trip trip in _trips) {
      count += trip.todos.where((Todo t) => !t.done).length;
    }
    return count;
  }

  int get visitedDestinationCount =>
      _trips.map((Trip t) => t.destination).toSet().length;

  /// 已走过行程的总天数(按结束的行程计)。
  int get traveledDays {
    int days = 0;
    for (final Trip trip in pastTrips) {
      days += trip.dayCount;
    }
    return days;
  }

  List<String> get allTags {
    final Set<String> tags = <String>{};
    for (final Destination d in _destinations) {
      tags.addAll(d.tags);
    }
    return tags.toList();
  }

  List<Destination> searchDestinations(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return destinations;
    return _destinations.where((Destination d) {
      final bool inName = d.name.toLowerCase().contains(q);
      final bool inRegion = d.region.toLowerCase().contains(q);
      final bool inTags = d.tags.any((String t) => t.toLowerCase().contains(q));
      return inName || inRegion || inTags;
    }).toList();
  }

  List<Trip> searchTrips(String query) {
    final String q = query.trim().toLowerCase();
    if (q.isEmpty) return const <Trip>[];
    return _trips.where((Trip t) {
      return t.title.toLowerCase().contains(q) ||
          t.destination.toLowerCase().contains(q);
    }).toList();
  }

  // ---------- 行程 ----------

  Trip createTripFromDestination(
    Destination destination, {
    DateTime? startDate,
    int? days,
    bool compact = false,
  }) {
    final int dayCount = days ?? destination.suggestedDays;
    final DateTime start = (startDate ?? _defaultStartDate()).withoutTime();
    final DateTime end = start.add(Duration(days: dayCount - 1));
    final Trip trip = Trip(
      id: _newId(),
      title: '${destination.name}$dayCount日游',
      destination: destination.name,
      startDate: start,
      endDate: end,
      note: destination.bestSeason,
    );
    _fillItinerary(trip, destination, dayCount, compact: compact);
    trip.packing
      ..clear()
      ..addAll(_packingFromTemplate());
    _trips.add(trip);
    _notifyAndPersist();
    return trip;
  }

  /// Persists a validated model-generated itinerary as ordinary local data.
  Trip? createTripFromGeneratedItinerary(GeneratedItinerary itinerary) {
    if (!itinerary.isValid) return null;
    final DateTime start = _defaultStartDate().withoutTime();
    final Trip trip = Trip(
      id: _newId(),
      title: itinerary.title,
      destination: itinerary.destination,
      startDate: start,
      endDate: start.add(Duration(days: itinerary.days.length - 1)),
      note: itinerary.overview,
      activities: <Activity>[
        for (final GeneratedItineraryDay day in itinerary.days)
          for (final GeneratedActivity item in day.activities)
            Activity(
              id: _newId(),
              dayIndex: day.dayIndex,
              title: item.title,
              time: item.time,
              type: item.type,
              note: item.note,
            ),
      ],
      packing: _packingFromTemplate(),
    );
    _trips.add(trip);
    _notifyAndPersist();
    return trip;
  }

  Trip createTrip({
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    String note = '',
    double? budget,
  }) {
    final Trip trip = Trip(
      id: _newId(),
      title: title,
      destination: destination,
      startDate: startDate.withoutTime(),
      endDate: endDate.withoutTime(),
      note: note,
      budget: budget,
    );
    _trips.add(trip);
    _notifyAndPersist();
    return trip;
  }

  void updateTrip(
    String id, {
    required String title,
    required String destination,
    required DateTime startDate,
    required DateTime endDate,
    required String note,
    double? budget,
  }) {
    final Trip? trip = tripById(id);
    if (trip == null) return;
    final int dateOffset = _calendarDayOffset(trip.startDate, startDate);
    for (final Activity activity in trip.activities) {
      _shiftTransportDates(activity, dateOffset);
    }
    trip
      ..title = title
      ..destination = destination
      ..startDate = startDate.withoutTime()
      ..endDate = endDate.withoutTime()
      ..note = note
      ..budget = budget;
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  Future<bool> deleteTrip(String id) async {
    final Trip? trip = tripById(id);
    if (trip == null) return false;
    final int tripIndex = _trips.indexOf(trip);
    final RecycledTrip item = RecycledTrip(
      trip: Trip.fromJson(trip.toJson()),
      deletedAt: DateTime.now(),
      places: placesForTrip(
        trip,
      ).map((TripPlace place) => TripPlace.fromJson(place.toJson())).toList(),
    );
    if (!await _recycleBin.save(item)) return false;
    _recycledTrips.add(item);
    _trips.removeWhere((Trip candidate) => candidate.id == id);
    _ensureGlobalPlaceReferences();
    notifyListeners();
    final bool persisted = await _persist();
    if (!persisted && Platform.operatingSystem == 'ohos') {
      _trips.insert(tripIndex, trip);
      _recycledTrips.remove(item);
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<bool> restoreTrip(String id) async {
    if (tripById(id) != null) return false;
    final int index = _recycledTrips.indexWhere(
      (RecycledTrip item) => item.trip.id == id,
    );
    if (index < 0) return false;
    final RecycledTrip item = _recycledTrips[index];
    final List<String> addedPlaceIds = <String>[];
    for (final TripPlace place in item.places) {
      if (placeById(place.id) == null) {
        _places.add(TripPlace.fromJson(place.toJson()));
        addedPlaceIds.add(place.id);
      }
    }
    _trips.add(Trip.fromJson(item.trip.toJson()));
    _recycledTrips.removeAt(index);
    _ensureGlobalPlaceReferences();
    notifyListeners();
    final bool persisted = await _persist();
    if (!persisted && Platform.operatingSystem == 'ohos') {
      _trips.removeWhere((Trip trip) => trip.id == id);
      _places.removeWhere(
        (TripPlace place) => addedPlaceIds.contains(place.id),
      );
      _recycledTrips.insert(index, item);
      notifyListeners();
      return false;
    }
    await _recycleBin.remove(id);
    return true;
  }

  Future<bool> permanentlyDeleteTrip(String id) async {
    final int index = _recycledTrips.indexWhere(
      (RecycledTrip item) => item.trip.id == id,
    );
    if (index < 0 || !await _recycleBin.remove(id)) return false;
    _recycledTrips.removeAt(index);
    notifyListeners();
    await cleanupLocalImages();
    return true;
  }

  /// 将已有行程保存为可复用的完整快照。
  TripTemplate? saveTripAsTemplate(String tripId, {String? name}) {
    final Trip? source = tripById(tripId);
    if (source == null) return null;
    final String trimmed = (name ?? source.title).trim();
    if (trimmed.isEmpty) return null;
    final TripTemplate template = TripTemplate(
      id: _newId(),
      name: trimmed,
      snapshot: _cloneTrip(source),
    );
    _templates.add(template);
    _notifyAndPersist();
    return template;
  }

  void deleteTemplate(String templateId) {
    _templates.removeWhere((TripTemplate t) => t.id == templateId);
    _notifyAndPersist();
  }

  Trip? createTripFromTemplate(
    String templateId, {
    DateTime? startDate,
    String? title,
  }) {
    TripTemplate? template;
    for (final TripTemplate item in _templates) {
      if (item.id == templateId) {
        template = item;
        break;
      }
    }
    if (template == null) return null;
    return _createTripCopy(
      template.snapshot,
      startDate: startDate,
      title: title ?? template.name,
    );
  }

  Trip? duplicateTrip(String tripId, {DateTime? startDate, String? title}) {
    final Trip? source = tripById(tripId);
    if (source == null) return null;
    return _createTripCopy(
      source,
      startDate: startDate,
      title: title ?? '${source.title} · 副本',
    );
  }

  void addMilestone(
    String tripId, {
    required String title,
    required DateTime dueDate,
    MilestoneKind kind = MilestoneKind.custom,
    String? note,
  }) {
    final Trip? trip = tripById(tripId);
    final String trimmed = title.trim();
    if (trip == null || trimmed.isEmpty) return;
    trip.milestones.add(
      TripMilestone(
        id: _newId(),
        title: trimmed,
        dueDate: dueDate.withoutTime(),
        kind: kind,
        note: note?.trim().isEmpty == true ? null : note?.trim(),
      ),
    );
    trip.milestones.sort(
      (TripMilestone a, TripMilestone b) => a.dueDate.compareTo(b.dueDate),
    );
    _notifyAndPersist();
  }

  void addDefaultMilestones(String tripId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final List<(String, int, MilestoneKind)> defaults = [
      ('确认证件有效期', -14, MilestoneKind.document),
      ('确认签证/入境要求', -10, MilestoneKind.visa),
      ('购买或确认旅行保险', -7, MilestoneKind.insurance),
      ('准备支付方式与少量现金', -3, MilestoneKind.payment),
      ('出发前最终检查', -1, MilestoneKind.departure),
    ];
    for (final (String, int, MilestoneKind) item in defaults) {
      if (trip.milestones.any((TripMilestone m) => m.title == item.$1)) {
        continue;
      }
      trip.milestones.add(
        TripMilestone(
          id: _newId(),
          title: item.$1,
          dueDate: trip.startDate.add(Duration(days: item.$2)).withoutTime(),
          kind: item.$3,
        ),
      );
    }
    trip.milestones.sort(
      (TripMilestone a, TripMilestone b) => a.dueDate.compareTo(b.dueDate),
    );
    _notifyAndPersist();
  }

  void toggleMilestone(String tripId, String milestoneId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final TripMilestone milestone in trip.milestones) {
      if (milestone.id == milestoneId) {
        milestone.done = !milestone.done;
        if (milestone.done) {
          _recordGrowthPreparation(trip, 'milestone:$milestoneId');
        }
        break;
      }
    }
    _notifyAndPersist();
  }

  void removeMilestone(String tripId, String milestoneId) {
    tripById(tripId)?.milestones.removeWhere(
      (TripMilestone milestone) => milestone.id == milestoneId,
    );
    _notifyAndPersist();
  }

  // ---------- 行程单 ----------

  void addActivity(
    String tripId,
    int dayIndex,
    String title,
    String? time, {
    ActivityType type = ActivityType.sightseeing,
    String? note,
    String? locationTag,
    String? description,
    String? transitMode,
    String? transitNote,
    String? fromLocation,
    String? toLocation,
    String? vehicleNumber,
    String? departureTime,
    String? arrivalTime,
    DateTime? departureDate,
    DateTime? arrivalDate,
    String? address,
    String? checkInTime,
    String? checkOutTime,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || title.trim().isEmpty) return;
    trip.activities.add(
      Activity(
        id: _newId(),
        dayIndex: dayIndex,
        title: title.trim(),
        time: (time == null || time.trim().isEmpty) ? null : time.trim(),
        type: type,
        note: (note == null || note.trim().isEmpty) ? null : note.trim(),
        locationTag: _optionalText(locationTag),
        description: _optionalText(description),
        transitMode: _optionalText(transitMode),
        transitNote: _optionalText(transitNote),
        fromLocation: _optionalText(fromLocation),
        toLocation: _optionalText(toLocation),
        vehicleNumber: _optionalText(vehicleNumber),
        departureTime: _optionalText(departureTime),
        arrivalTime: _optionalText(arrivalTime),
        departureDate: departureDate,
        arrivalDate: arrivalDate,
        address: _optionalText(address),
        checkInTime: _optionalText(checkInTime),
        checkOutTime: _optionalText(checkOutTime),
      ),
    );
    _notifyAndPersist();
  }

  void toggleActivity(String tripId, String activityId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final Activity a in trip.activities) {
      if (a.id == activityId) a.done = !a.done;
    }
    _notifyAndPersist();
  }

  void removeActivity(String tripId, String activityId) {
    final Trip? trip = tripById(tripId);
    if (trip != null) {
      trip.activities.removeWhere(
        (Activity activity) => activity.id == activityId,
      );
      _cleanDailyActivityOrder(trip);
    }
    _notifyAndPersist();
  }

  void reorderDailyActivities(
    String tripId,
    int dayIndex,
    int oldIndex,
    int newIndex,
  ) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final List<Activity> items = TransportScheduleService.activitiesForDay(
      trip,
      dayIndex,
      includeOwned: true,
    );
    if (oldIndex < 0 || oldIndex >= items.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex < 0 || newIndex >= items.length || newIndex == oldIndex) {
      return;
    }
    final Activity moving = items.removeAt(oldIndex);
    items.insert(newIndex, moving);
    _setDailyActivityOrder(
      trip,
      dayIndex,
      items.map((Activity item) => item.id),
    );
    _notifyAndPersist();
  }

  void reorderActivities(
    String tripId,
    int dayIndex,
    int oldIndex,
    int newIndex,
  ) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final List<Activity> dayItems = trip.activitiesOf(dayIndex);
    if (oldIndex < 0 || oldIndex >= dayItems.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex < 0 || newIndex >= dayItems.length) return;
    final Activity moving = dayItems.removeAt(oldIndex);
    dayItems.insert(newIndex, moving);
    _replaceDayActivities(trip, dayIndex, dayItems);
    _notifyAndPersist();
  }

  /// 以确定性规则调整活动节奏,只移动已有活动,不删除内容。
  void applyPaceMode(String tripId, {required bool comfortable}) {
    final Trip? trip = tripById(tripId);
    if (trip == null || trip.dayCount <= 1 || trip.activities.isEmpty) return;
    final List<Activity> ordered = List<Activity>.of(trip.activities)
      ..sort((Activity a, Activity b) {
        final int day = a.dayIndex.compareTo(b.dayIndex);
        return day == 0 ? a.id.compareTo(b.id) : day;
      });
    final int perDay = comfortable ? 3 : 5;
    for (int index = 0; index < ordered.length; index++) {
      final int targetDay = (index ~/ perDay).clamp(0, trip.dayCount - 1);
      _shiftTransportDates(ordered[index], targetDay - ordered[index].dayIndex);
      ordered[index].dayIndex = targetDay;
    }
    trip.activities = ordered;
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  void moveActivity(String tripId, String activityId, int targetDayIndex) {
    final Trip? trip = tripById(tripId);
    if (trip == null || targetDayIndex < 0 || targetDayIndex >= trip.dayCount) {
      return;
    }
    Activity? activity;
    for (final Activity item in trip.activities) {
      if (item.id == activityId) {
        activity = item;
        break;
      }
    }
    if (activity == null || activity.dayIndex == targetDayIndex) return;
    _shiftTransportDates(activity, targetDayIndex - activity.dayIndex);
    activity.dayIndex = targetDayIndex;
    _replaceDayActivities(
      trip,
      targetDayIndex,
      trip.activitiesOf(targetDayIndex),
    );
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  void saveDayActivities(
    String tripId,
    int dayIndex,
    List<Activity> items, {
    List<String>? activityOrder,
    Map<int, TripPlaceCoordinates> placeLocationsByItemIndex =
        const <int, TripPlaceCoordinates>{},
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || dayIndex < 0 || dayIndex >= trip.dayCount) return;
    final List<Activity> saved = <Activity>[];
    final Map<String, TripPlaceCoordinates> savedPlaceLocations =
        <String, TripPlaceCoordinates>{};
    for (final MapEntry<int, Activity> entry in items.asMap().entries) {
      final Activity item = entry.value;
      if (item.title.trim().isEmpty) continue;
      final String id = item.id.isEmpty ? _newId() : item.id;
      final bool isPlace = TripPlace.supportsActivityType(item.type);
      saved.add(
        Activity(
          id: id,
          dayIndex: dayIndex,
          title: item.title.trim(),
          time: _optionalText(item.time),
          type: item.type,
          note: _optionalText(item.note),
          placeId: isPlace ? _optionalText(item.placeId) ?? 'place-$id' : null,
          locationTag: _optionalText(item.locationTag),
          description: _optionalText(item.description),
          transitMode: _optionalText(item.transitMode),
          transitNote: _optionalText(item.transitNote),
          fromLocation: _optionalText(item.fromLocation),
          toLocation: _optionalText(item.toLocation),
          vehicleNumber: _optionalText(item.vehicleNumber),
          departureTime: _optionalText(item.departureTime),
          arrivalTime: _optionalText(item.arrivalTime),
          departureDate: item.departureDate,
          arrivalDate: item.arrivalDate,
          address: _optionalText(item.address),
          checkInTime: _optionalText(item.checkInTime),
          checkOutTime: _optionalText(item.checkOutTime),
          ticketInfo: item.ticketInfo == null || item.ticketInfo!.isEmpty
              ? null
              : item.ticketInfo!.copy(),
          done: item.done,
        ),
      );
      final TripPlaceCoordinates? placeLocation =
          placeLocationsByItemIndex[entry.key];
      if (placeLocation != null) savedPlaceLocations[id] = placeLocation;
    }

    for (final Activity activity in saved) {
      final String? placeId = activity.placeId;
      if (placeId == null) continue;
      TripPlace? place = placeById(placeId);
      if (place == null) {
        place = TripPlace.fromActivity(activity, id: placeId);
        _places.add(place);
      } else {
        place.updateFromActivity(activity);
      }
      final TripPlaceCoordinates? coordinates =
          savedPlaceLocations[activity.id];
      if (coordinates != null) place.updateCoordinates(coordinates);
    }
    trip.activities.removeWhere((Activity item) => item.dayIndex == dayIndex);
    trip.activities.addAll(saved);
    _replaceDayActivities(trip, dayIndex, trip.activitiesOf(dayIndex));
    if (activityOrder != null) {
      _setDailyActivityOrder(trip, dayIndex, activityOrder);
    }
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  void updateActivity(String tripId, Activity updated) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final int index = trip.activities.indexWhere(
      (Activity item) => item.id == updated.id,
    );
    if (index < 0) return;
    trip.activities[index] = updated;
    if (TripPlace.supportsActivityType(updated.type)) {
      placeFor(updated)?.updateFromActivity(updated);
    }
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  bool updateActivityPlaceCoordinates(
    String tripId,
    String activityId,
    TripPlaceCoordinates coordinates,
  ) {
    if (!coordinates.longitude.isFinite ||
        !coordinates.latitude.isFinite ||
        coordinates.longitude < -180 ||
        coordinates.longitude > 180 ||
        coordinates.latitude < -90 ||
        coordinates.latitude > 90) {
      return false;
    }
    final Trip? trip = tripById(tripId);
    if (trip == null) return false;
    Activity? activity;
    for (final Activity item in trip.activities) {
      if (item.id == activityId) {
        activity = item;
        break;
      }
    }
    if (activity == null || !TripPlace.supportsActivityType(activity.type)) {
      return false;
    }
    _ensureGlobalPlaceReferences();
    final TripPlace? place = placeFor(activity);
    if (place == null) return false;
    place.updateCoordinates(coordinates);
    _notifyAndPersist();
    return true;
  }

  bool saveActivityDetails(
    String tripId,
    Activity details, {
    TripPlaceCoordinates? coordinates,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || details.title.trim().isEmpty) return false;
    final int index = trip.activities.indexWhere(
      (Activity a) => a.id == details.id,
    );
    if (index < 0) return false;
    if (coordinates != null &&
        (!coordinates.longitude.isFinite ||
            !coordinates.latitude.isFinite ||
            coordinates.longitude < -180 ||
            coordinates.longitude > 180 ||
            coordinates.latitude < -90 ||
            coordinates.latitude > 90)) {
      return false;
    }
    _ensureGlobalPlaceReferences();
    final Activity source = trip.activities[index];
    final TripPlace? place = placeFor(source);
    if (place == null) return false;
    final Activity updated = Activity.fromJson(details.toJson())
      ..id = source.id
      ..dayIndex = source.dayIndex
      ..placeId = place.id
      ..type = place.type
      ..title = details.title.trim()
      ..time = _optionalText(details.time)
      ..note = _optionalText(details.note)
      ..description = _optionalText(details.description)
      ..address = _optionalText(details.address)
      ..locationTag = _optionalText(details.locationTag)
      ..checkInTime = _optionalText(details.checkInTime)
      ..checkOutTime = _optionalText(details.checkOutTime)
      ..done = source.done;
    trip.activities[index] = updated;
    place.updateFromActivity(updated);
    if (coordinates != null) place.updateCoordinates(coordinates);
    _notifyAndPersist();
    return true;
  }

  void swapDayActivities(String tripId, int firstDay, int secondDay) {
    final Trip? trip = tripById(tripId);
    if (trip == null ||
        firstDay == secondDay ||
        firstDay < 0 ||
        secondDay < 0 ||
        firstDay >= trip.dayCount ||
        secondDay >= trip.dayCount) {
      return;
    }
    for (final Activity activity in trip.activities) {
      if (activity.dayIndex == firstDay) {
        _shiftTransportDates(activity, secondDay - firstDay);
        activity.dayIndex = secondDay;
      } else if (activity.dayIndex == secondDay) {
        _shiftTransportDates(activity, firstDay - secondDay);
        activity.dayIndex = firstDay;
      }
    }
    final List<Activity> first = trip.activitiesOf(firstDay);
    final List<Activity> second = trip.activitiesOf(secondDay);
    _replaceDayActivities(trip, firstDay, first);
    _replaceDayActivities(trip, secondDay, second);
    _cleanDailyActivityOrder(trip);
    _notifyAndPersist();
  }

  String? _optionalText(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();

  // ---------- 待办 ----------

  void addTodo(String tripId, String title) {
    final Trip? trip = tripById(tripId);
    if (trip == null || title.trim().isEmpty) return;
    trip.todos.add(Todo(id: _newId(), title: title.trim()));
    _notifyAndPersist();
  }

  void toggleTodo(String tripId, String todoId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final Todo t in trip.todos) {
      if (t.id == todoId) {
        t.done = !t.done;
        if (t.done) _recordGrowthPreparation(trip, 'todo:$todoId');
        break;
      }
    }
    _notifyAndPersist();
  }

  void removeTodo(String tripId, String todoId) {
    tripById(tripId)?.todos.removeWhere((Todo t) => t.id == todoId);
    _notifyAndPersist();
  }

  // ---------- 行李 ----------

  void fillPackingFromTemplate(String tripId, [String? templateName]) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final List<String> names =
        kPackingTemplates[templateName ?? kDefaultPackingTemplate] ??
        kPackingTemplates[kDefaultPackingTemplate]!;
    final Set<String> existing = trip.packing
        .map((PackItem p) => p.name)
        .toSet();
    for (final String name in names) {
      if (!existing.contains(name)) {
        trip.packing.add(PackItem(id: _newId(), name: name));
      }
    }
    _notifyAndPersist();
  }

  void addPackingItem(String tripId, String name) {
    final Trip? trip = tripById(tripId);
    if (trip == null || name.trim().isEmpty) return;
    final String trimmed = name.trim();
    final bool exists = trip.packing.any((PackItem p) => p.name == trimmed);
    if (exists) return;
    trip.packing.add(PackItem(id: _newId(), name: trimmed));
    _notifyAndPersist();
  }

  void togglePackingItem(String tripId, String itemId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final PackItem p in trip.packing) {
      if (p.id == itemId) {
        p.done = !p.done;
        if (p.done) _recordGrowthPreparation(trip, 'packing:$itemId');
        break;
      }
    }
    _notifyAndPersist();
  }

  void removePackingItem(String tripId, String itemId) {
    tripById(tripId)?.packing.removeWhere((PackItem p) => p.id == itemId);
    _notifyAndPersist();
  }

  // ---------- 预算与花费 ----------

  void setBudget(String tripId, double? budget) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    trip.budget = budget;
    _notifyAndPersist();
  }

  void addExpense(
    String tripId,
    String title,
    double amount,
    ExpenseCategory category, {
    String currency = 'CNY',
    String? payer,
    List<String> participants = const <String>[],
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null ||
        title.trim().isEmpty ||
        !TripFinanceService.hasExactCentPrecision(amount)) {
      return;
    }
    final String? normalizedPayer = payer?.trim().isEmpty == true
        ? null
        : payer?.trim();
    final String effectivePayer = normalizedPayer ?? '我';
    final Expense expense = Expense(
      id: _newId(),
      title: title.trim(),
      amount: amount,
      category: category,
      currency: currency.trim().isEmpty ? 'CNY' : currency.trim().toUpperCase(),
      payer: effectivePayer,
      payments: <ExpensePayment>[
        ExpensePayment(
          member: effectivePayer,
          amountCents: TripFinanceService.cents(amount),
        ),
      ],
      allocations: TripFinanceService.splitEqually(amount, participants)
          .map(
            (ExpenseAllocation allocation) => ExpenseAllocation(
              member: allocation.member,
              amountCents: allocation.amountCents,
              settled: allocation.member == effectivePayer,
            ),
          )
          .toList(),
    );
    if (!TripFinanceService.isValidExpense(expense)) return;
    trip.expenses.add(expense);
    _travelGrowth = TravelGrowthService.recordAdded(
      _travelGrowth,
      trip,
      _clock(),
    );
    _notifyAndPersist();
  }

  bool updateExpense(String tripId, Expense updated) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return false;
    final int expenseIndex = trip.expenses.indexWhere(
      (Expense expense) => expense.id == updated.id,
    );
    if (expenseIndex < 0) return false;

    final Expense normalized = Expense(
      id: updated.id,
      title: updated.title.trim(),
      amount: updated.amount,
      category: updated.category,
      currency: TripFinanceService.normalizedCurrency(updated.currency),
      payer: updated.payments.length == 1
          ? updated.payments.single.member.trim()
          : null,
      transactionAt: updated.transactionAt,
      transactionNumber: updated.transactionNumber?.trim(),
      merchantOrderNumber: updated.merchantOrderNumber?.trim(),
      receiptPhotoPath: updated.receiptPhotoPath,
      payments: updated.payments
          .map(
            (ExpensePayment payment) => ExpensePayment(
              member: payment.member.trim(),
              amountCents: payment.amountCents,
            ),
          )
          .toList(),
      allocations: updated.allocations
          .map(
            (ExpenseAllocation allocation) => ExpenseAllocation(
              member: allocation.member.trim(),
              amountCents: allocation.amountCents,
              settled: allocation.settled,
            ),
          )
          .toList(),
    );
    if (!TripFinanceService.isValidExpense(normalized)) return false;

    final Expense existing = trip.expenses[expenseIndex];
    final List<bool> matchedOldAllocations = List<bool>.filled(
      existing.allocations.length,
      false,
    );
    final String? previousEffectivePayer = existing.payments.length == 1
        ? existing.payments.single.member.trim()
        : null;
    final String? effectivePayer = normalized.payments.length == 1
        ? normalized.payments.single.member
        : null;
    final bool effectivePayerUnchanged =
        previousEffectivePayer == effectivePayer;
    normalized.allocations = normalized.allocations.map((
      ExpenseAllocation next,
    ) {
      bool? preservedSettled;
      if (effectivePayerUnchanged) {
        for (int index = 0; index < existing.allocations.length; index++) {
          final ExpenseAllocation previous = existing.allocations[index];
          if (!matchedOldAllocations[index] &&
              previous.member == next.member &&
              previous.amountCents == next.amountCents) {
            matchedOldAllocations[index] = true;
            preservedSettled = previous.settled;
            break;
          }
        }
      }
      return ExpenseAllocation(
        member: next.member,
        amountCents: next.amountCents,
        settled: preservedSettled ?? next.member == effectivePayer,
      );
    }).toList();
    trip.expenses[expenseIndex] = normalized;
    _notifyAndPersist();
    return true;
  }

  void setExpenseAllocationSettled(
    String tripId,
    String expenseId,
    String member,
    bool settled,
  ) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final Expense expense in trip.expenses) {
      if (expense.id != expenseId) continue;
      for (final ExpenseAllocation allocation in expense.allocations) {
        if (allocation.member != member) continue;
        if (allocation.settled == settled) return;
        allocation.settled = settled;
        _notifyAndPersist();
        return;
      }
      return;
    }
  }

  void removeExpense(String tripId, String expenseId) {
    tripById(tripId)?.expenses.removeWhere((Expense e) => e.id == expenseId);
    _notifyAndPersist();
  }

  void splitExpenseEqually(
    String tripId,
    String expenseId, {
    required String payer,
    required List<String> participants,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    for (final Expense expense in trip.expenses) {
      if (expense.id == expenseId) {
        final String effectivePayer = payer.trim().isEmpty ? '我' : payer.trim();
        final List<String> people = <String>{
          effectivePayer,
          ...participants.map((String value) => value.trim()),
        }.where((String value) => value.isNotEmpty).toList();
        if (people.isEmpty) return;
        expense.allocations =
            TripFinanceService.splitEqually(expense.amount, people)
                .map(
                  (ExpenseAllocation allocation) => ExpenseAllocation(
                    member: allocation.member,
                    amountCents: allocation.amountCents,
                    settled: allocation.member == effectivePayer,
                  ),
                )
                .toList();
        _notifyAndPersist();
        return;
      }
    }
  }

  List<SettlementSuggestion> settlementSuggestions(String tripId) {
    final Trip? trip = tripById(tripId);
    return trip == null
        ? const <SettlementSuggestion>[]
        : TripFinanceService.suggestions(trip);
  }

  void addCurrencyRate(
    String tripId, {
    required String base,
    required String quote,
    required double rate,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || rate <= 0) return;
    final String from = base.trim().toUpperCase();
    final String to = quote.trim().toUpperCase();
    if (from.isEmpty || to.isEmpty || from == to) return;
    trip.currencyRates.removeWhere(
      (CurrencyRate item) => item.base == from && item.quote == to,
    );
    trip.currencyRates.add(
      CurrencyRate(id: _newId(), base: from, quote: to, rate: rate),
    );
    _notifyAndPersist();
  }

  void removeCurrencyRate(String tripId, String rateId) {
    tripById(
      tripId,
    )?.currencyRates.removeWhere((CurrencyRate rate) => rate.id == rateId);
    _notifyAndPersist();
  }

  void addTravelDocument(
    String tripId, {
    required String kind,
    required String label,
    required String value,
    DateTime? expiry,
    String? note,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || label.trim().isEmpty || value.trim().isEmpty) return;
    trip.documents.add(
      TravelDocument(
        id: _newId(),
        kind: kind.trim().isEmpty ? '其他' : kind.trim(),
        label: label.trim(),
        value: value.trim(),
        expiry: expiry?.withoutTime(),
        note: note?.trim().isEmpty == true ? null : note?.trim(),
      ),
    );
    _notifyAndPersist();
  }

  void removeTravelDocument(String tripId, String documentId) {
    tripById(tripId)?.documents.removeWhere(
      (TravelDocument document) => document.id == documentId,
    );
    _notifyAndPersist();
  }

  void addEmergencyContact(
    String tripId, {
    required String name,
    required String relationship,
    required String phone,
    String? note,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || name.trim().isEmpty || phone.trim().isEmpty) return;
    trip.emergencyContacts.add(
      EmergencyContact(
        id: _newId(),
        name: name.trim(),
        relationship: relationship.trim(),
        phone: phone.trim(),
        note: note?.trim().isEmpty == true ? null : note?.trim(),
      ),
    );
    _notifyAndPersist();
  }

  void removeEmergencyContact(String tripId, String contactId) {
    tripById(tripId)?.emergencyContacts.removeWhere(
      (EmergencyContact contact) => contact.id == contactId,
    );
    _notifyAndPersist();
  }

  /// 按分类汇总花费(从高到低)。
  Map<ExpenseCategory, double> expenseBreakdown(String tripId) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return const <ExpenseCategory, double>{};
    final Map<ExpenseCategory, double> result = <ExpenseCategory, double>{};
    for (final Expense e in trip.expenses) {
      result[e.category] = (result[e.category] ?? 0) + e.amount;
    }
    final List<MapEntry<ExpenseCategory, double>> entries =
        result.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Map<ExpenseCategory, double>.fromEntries(entries);
  }

  // ---------- 预订(TripIt 式归集) ----------

  void addBooking(
    String tripId, {
    required BookingType type,
    required String title,
    String? provider,
    String? confirmationNo,
    DateTime? start,
    DateTime? end,
    String? note,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || title.trim().isEmpty) return;
    trip.bookings.add(
      Booking(
        id: _newId(),
        type: type,
        title: title.trim(),
        provider: (provider == null || provider.trim().isEmpty)
            ? null
            : provider.trim(),
        confirmationNo:
            (confirmationNo == null || confirmationNo.trim().isEmpty)
            ? null
            : confirmationNo.trim(),
        start: start,
        end: end,
        note: (note == null || note.trim().isEmpty) ? null : note.trim(),
      ),
    );
    trip.bookings.sort((Booking a, Booking b) {
      final DateTime? as = a.start;
      final DateTime? bs = b.start;
      if (as == null && bs == null) return 0;
      if (as == null) return 1;
      if (bs == null) return -1;
      return as.compareTo(bs);
    });
    _notifyAndPersist();
  }

  void removeBooking(String tripId, String bookingId) {
    tripById(tripId)?.bookings.removeWhere((Booking b) => b.id == bookingId);
    _notifyAndPersist();
  }

  // ---------- 旅行日记 ----------

  void addJournalEntry(
    String tripId, {
    required int dayIndex,
    required String text,
    String? title,
    Mood mood = Mood.happy,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || text.trim().isEmpty) return;
    trip.journal.add(
      JournalEntry(
        id: _newId(),
        dayIndex: dayIndex.clamp(0, trip.dayCount - 1),
        title: (title == null || title.trim().isEmpty) ? null : title.trim(),
        text: text.trim(),
        mood: mood,
      ),
    );
    final DateTime now = _clock();
    if (dayIndex == _calendarDayOffset(trip.startDate, now)) {
      _travelGrowth = TravelGrowthService.recordAdded(_travelGrowth, trip, now);
    }
    _notifyAndPersist();
  }

  void removeJournalEntry(String tripId, String entryId) {
    tripById(tripId)?.journal.removeWhere((JournalEntry j) => j.id == entryId);
    _notifyAndPersist();
  }

  // ---------- 回忆媒体 ----------

  void addMediaReference(
    String tripId, {
    required int dayIndex,
    required String uri,
    String? caption,
  }) {
    final Trip? trip = tripById(tripId);
    if (trip == null || uri.trim().isEmpty) return;
    trip.media.add(
      MediaReference(
        id: _newId(),
        dayIndex: dayIndex.clamp(0, trip.dayCount - 1),
        uri: uri.trim(),
        caption: caption?.trim().isEmpty == true ? null : caption?.trim(),
      ),
    );
    _notifyAndPersist();
  }

  void removeMediaReference(String tripId, String mediaId) {
    tripById(
      tripId,
    )?.media.removeWhere((MediaReference item) => item.id == mediaId);
    _notifyAndPersist();
  }

  // ---------- 同行人 ----------

  void setMembers(String tripId, List<String> members) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    trip.members
      ..clear()
      ..addAll(
        members.map((String m) => m.trim()).where((String m) => m.isNotEmpty),
      );
    _notifyAndPersist();
  }

  // ---------- 年度回顾 ----------

  int get tripsThisYear => pastTrips
      .where((Trip t) => t.startDate.year == DateTime.now().year)
      .length;

  String? get topDestination {
    if (_trips.isEmpty) return null;
    final Map<String, int> counter = <String, int>{};
    for (final Trip t in _trips) {
      counter[t.destination] = (counter[t.destination] ?? 0) + 1;
    }
    String? best;
    int bestCount = 0;
    counter.forEach((String dest, int count) {
      if (count > bestCount) {
        best = dest;
        bestCount = count;
      }
    });
    return best;
  }

  double get totalSpentAll {
    double sum = 0;
    for (final Trip t in _trips) {
      sum += t.spent;
    }
    return sum;
  }

  // ---------- 清空 / 持久化 ----------

  /// 导出与本地持久化相同的版本化 JSON,便于备份和跨设备复制。
  String exportJson({bool pretty = true}) {
    _ensureGlobalPlaceReferences();
    final Map<String, dynamic> payload = <String, dynamic>{
      'version': 3,
      'places': _places.map((TripPlace place) => place.toJson()).toList(),
      'trips': _trips.map((Trip t) => t.toJson()).toList(),
      'templates': _templates.map((TripTemplate t) => t.toJson()).toList(),
      'favorites': _favoriteIds.toList(),
      'remindersEnabled': _remindersEnabled,
      'travelGrowth': _travelGrowth.toJson(),
    };
    return pretty
        ? const JsonEncoder.withIndent('  ').convert(payload)
        : jsonEncode(payload);
  }

  /// 校验后原子替换本地数据。解析失败时不触碰当前行程。
  Future<DataTransferFailure?> importJson(String content) async {
    try {
      final dynamic decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) {
        return DataTransferFailure.invalidBackupObject;
      }
      final dynamic rawTrips = decoded['trips'];
      final dynamic rawTemplates = decoded['templates'];
      final dynamic rawFavorites = decoded['favorites'];
      final dynamic rawPlaces = decoded['places'];
      if (decoded.containsKey('travelGrowth') &&
          decoded['travelGrowth'] == null) {
        return DataTransferFailure.invalidBackupData;
      }
      TravelGrowthState importedGrowth = TravelGrowthState.fromJson(
        decoded['travelGrowth'],
      );
      if (rawTrips is! List<dynamic> || rawFavorites is! List<dynamic>) {
        return DataTransferFailure.missingBackupData;
      }
      if (rawTemplates != null && rawTemplates is! List<dynamic>) {
        return DataTransferFailure.invalidBackupData;
      }
      if (rawPlaces != null && rawPlaces is! List<dynamic>) {
        return DataTransferFailure.invalidBackupData;
      }
      final List<TripPlace> importedPlaces = <TripPlace>[];
      final Set<String> placeIds = <String>{};
      for (final dynamic rawPlace
          in rawPlaces as List<dynamic>? ?? <dynamic>[]) {
        if (rawPlace is! Map<String, dynamic>) {
          return DataTransferFailure.invalidBackupData;
        }
        final TripPlace place = TripPlace.fromJson(rawPlace);
        if (place.id.trim().isEmpty ||
            place.name.trim().isEmpty ||
            !placeIds.add(place.id)) {
          return DataTransferFailure.invalidBackupData;
        }
        importedPlaces.add(place);
      }
      final dynamic rawReminders = decoded['remindersEnabled'];
      if (rawReminders != null && rawReminders is! bool) {
        return DataTransferFailure.invalidBackupData;
      }
      final List<Trip> importedTrips = <Trip>[];
      final Set<String> ids = <String>{};
      for (final dynamic rawTrip in rawTrips) {
        if (rawTrip is! Map<String, dynamic>) {
          return DataTransferFailure.invalidBackupData;
        }
        final Trip trip = Trip.fromJson(rawTrip);
        if (trip.id.trim().isEmpty || !ids.add(trip.id)) {
          return DataTransferFailure.invalidBackupData;
        }
        if (trip.title.trim().isEmpty || trip.destination.trim().isEmpty) {
          return DataTransferFailure.invalidBackupData;
        }
        if (trip.endDate.isBefore(trip.startDate)) {
          return DataTransferFailure.invalidBackupData;
        }
        importedTrips.add(trip);
      }
      final List<TripTemplate> importedTemplates = <TripTemplate>[];
      final Set<String> templateIds = <String>{};
      final Iterable<dynamic> templatePayload =
          rawTemplates as List<dynamic>? ?? const <dynamic>[];
      for (final dynamic rawTemplate in templatePayload) {
        if (rawTemplate is! Map<String, dynamic>) {
          return DataTransferFailure.invalidBackupData;
        }
        final TripTemplate template = TripTemplate.fromJson(rawTemplate);
        if (template.id.trim().isEmpty || !templateIds.add(template.id)) {
          return DataTransferFailure.invalidBackupData;
        }
        if (template.name.trim().isEmpty) {
          return DataTransferFailure.invalidBackupData;
        }
        if (template.snapshot.endDate.isBefore(template.snapshot.startDate)) {
          return DataTransferFailure.invalidBackupData;
        }
        importedTemplates.add(template);
      }
      final Set<String> importedFavorites = <String>{};
      for (final dynamic rawFavorite in rawFavorites) {
        if (rawFavorite is! String || rawFavorite.trim().isEmpty) {
          return DataTransferFailure.invalidBackupData;
        }
        importedFavorites.add(rawFavorite);
      }

      _normalizeGlobalPlaceReferences(importedPlaces, <Trip>[
        ...importedTrips,
        ...importedTemplates.map((TripTemplate template) => template.snapshot),
      ]);
      importedGrowth = TravelGrowthService.inferSources(importedGrowth, <Trip>[
        ...importedTemplates.map((TripTemplate template) => template.snapshot),
        ...importedTrips,
      ]);
      _trips = importedTrips;
      _templates = importedTemplates;
      _places = importedPlaces;
      _travelGrowth = importedGrowth;
      if (rawReminders is bool) _remindersEnabled = rawReminders;
      _favoriteIds
        ..clear()
        ..addAll(importedFavorites);
      _notifyAndPersist();
      return null;
    } on FormatException {
      return DataTransferFailure.invalidBackupJson;
    } catch (_) {
      return DataTransferFailure.unreadableBackup;
    }
  }

  /// 校验并追加单行程分享包,永不覆盖已有行程。
  Future<DataTransferFailure?> importShareBundle(String content) async {
    try {
      final TripShareBundle bundle = TripShareService.decodeBundle(content);
      final Trip trip = bundle.trip;
      if (trip.id.trim().isEmpty || trip.title.trim().isEmpty) {
        return DataTransferFailure.missingShareTrip;
      }
      if (trip.destination.trim().isEmpty ||
          trip.endDate.isBefore(trip.startDate)) {
        return DataTransferFailure.invalidShareTrip;
      }
      if (tripById(trip.id) != null) {
        return DataTransferFailure.duplicateTripId;
      }
      trip.legacyPlaces.addAll(bundle.places);
      final List<TripPlace> importedPlaces = List<TripPlace>.of(_places);
      _normalizeGlobalPlaceReferences(importedPlaces, <Trip>[trip]);
      _places = importedPlaces;
      _trips.add(trip);
      _travelGrowth = TravelGrowthService.inferSources(_travelGrowth, <Trip>[
        ..._recycledTrips.map((RecycledTrip item) => item.trip),
        ..._trips,
      ]);
      _notifyAndPersist();
      return null;
    } on FormatException {
      return DataTransferFailure.invalidShareBundle;
    } catch (_) {
      return DataTransferFailure.unrecognizedShareBundle;
    }
  }

  /// 清空旅程、共享地点、模板与收藏,保留旅行护照、经验包、回收站与账号。
  Future<void> clearAll() async {
    _trips = <Trip>[];
    _templates = <TripTemplate>[];
    _places = <TripPlace>[];
    _favoriteIds.clear();
    _notifyAndPersist();
  }

  Future<void> load() async {
    final String? content = await _storage.readText(_storageFile);
    bool canCleanImages = false;
    if (content == null || content.isEmpty) {
      _trips = <Trip>[];
      _travelGrowth = TravelGrowthState();
    } else {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(content) as Map<String, dynamic>;
        if (decoded.containsKey('travelGrowth') &&
            decoded['travelGrowth'] == null) {
          throw const FormatException('Invalid travel passport');
        }
        TravelGrowthState loadedGrowth = TravelGrowthState.fromJson(
          decoded['travelGrowth'],
        );
        final List<Trip> loadedTrips =
            ((decoded['trips'] as List<dynamic>? ?? <dynamic>[]))
                .map((dynamic j) => Trip.fromJson(j as Map<String, dynamic>))
                .toList();
        final List<TripTemplate> loadedTemplates =
            ((decoded['templates'] as List<dynamic>? ?? <dynamic>[]))
                .map(
                  (dynamic j) =>
                      TripTemplate.fromJson(j as Map<String, dynamic>),
                )
                .toList();
        final List<TripPlace> loadedPlaces =
            ((decoded['places'] as List<dynamic>? ?? <dynamic>[]))
                .map(
                  (dynamic j) => TripPlace.fromJson(j as Map<String, dynamic>),
                )
                .toList();
        final bool loadedReminders =
            decoded['remindersEnabled'] as bool? ?? true;
        final List<String> loadedFavorites =
            (decoded['favorites'] as List<dynamic>? ?? <dynamic>[])
                .map((dynamic id) => id as String)
                .toList();
        _normalizeGlobalPlaceReferences(loadedPlaces, <Trip>[
          ...loadedTrips,
          ...loadedTemplates.map((TripTemplate template) => template.snapshot),
        ]);
        loadedGrowth = TravelGrowthService.inferSources(loadedGrowth, <Trip>[
          ...loadedTemplates.map((TripTemplate template) => template.snapshot),
          ...loadedTrips,
        ]);
        _trips = loadedTrips;
        _templates = loadedTemplates;
        _places = loadedPlaces;
        _travelGrowth = loadedGrowth;
        _remindersEnabled = loadedReminders;
        _favoriteIds
          ..clear()
          ..addAll(loadedFavorites);
        _persisted = true;
        canCleanImages = true;
      } catch (_) {
        // Keep the previous state intact when any part of the saved payload fails.
      }
    }
    try {
      _recycledTrips = await _recycleBin.load();
      if (_recycleBin.hadUnreadableFiles) canCleanImages = false;
    } catch (_) {
      _recycledTrips = <RecycledTrip>[];
      canCleanImages = false;
    }
    _loaded = true;
    if (canCleanImages) await cleanupLocalImages();
    notifyListeners();
  }

  Future<void> cleanupLocalImages() =>
      _storage.cleanupUnusedImages(_referencedLocalImages().toList());

  Set<String> _referencedLocalImages() {
    final Set<String> paths = <String>{};

    void addTicketInfoReferences(TicketInfo? ticketInfo) {
      if (ticketInfo == null) return;
      for (final String photoPath in ticketInfo.photoPaths) {
        if (photoPath.startsWith('images/')) paths.add(photoPath);
      }
      final String? attachmentUri = ticketInfo.attachmentUri?.trim();
      if (attachmentUri != null && attachmentUri.startsWith('images/')) {
        paths.add(attachmentUri);
      }
    }

    void addTripReferences(Trip trip) {
      for (final Activity activity in trip.activities) {
        addTicketInfoReferences(activity.ticketInfo);
      }
      for (final Expense expense in trip.expenses) {
        final String? receiptPhotoPath = expense.receiptPhotoPath;
        if (receiptPhotoPath != null &&
            receiptPhotoPath.startsWith('images/')) {
          paths.add(receiptPhotoPath);
        }
      }
      for (final MediaReference media in trip.media) {
        if (media.uri.startsWith('images/')) paths.add(media.uri);
      }
    }

    for (final TripPlace place in _places) {
      addTicketInfoReferences(place.ticketInfo);
    }
    for (final Trip trip in _trips) {
      addTripReferences(trip);
    }
    for (final RecycledTrip item in _recycledTrips) {
      addTripReferences(item.trip);
      for (final TripPlace place in item.places) {
        addTicketInfoReferences(place.ticketInfo);
      }
    }
    for (final TripTemplate template in _templates) {
      addTripReferences(template.snapshot);
    }
    return paths;
  }

  void _notifyAndPersist() {
    _ensureGlobalPlaceReferences();
    notifyListeners();
    _persist();
  }

  Future<bool> _persist() async {
    final String json = exportJson(pretty: false);
    final Future<bool> write = _persistQueue.then((_) async {
      final bool ok = await _storage.writeText(_storageFile, json);
      if (ok) await cleanupLocalImages();
      if (ok && !_persisted) {
        _persisted = true;
        notifyListeners();
      }
      return ok;
    });
    _persistQueue = write.then<void>((_) {}, onError: (Object _) {});
    return write;
  }

  // ---------- 内部工具 ----------

  void _ensureGlobalPlaceReferences() =>
      _normalizeGlobalPlaceReferences(_places, <Trip>[
        ..._trips,
        ..._templates.map((TripTemplate template) => template.snapshot),
      ]);

  void _normalizeGlobalPlaceReferences(
    List<TripPlace> catalogue,
    Iterable<Trip> trips,
  ) {
    for (final Trip trip in trips) {
      final Map<String, String> migratedIds = <String, String>{};
      for (final TripPlace legacyPlace in trip.legacyPlaces) {
        if (legacyPlace.ticketInfo == null) {
          for (final Activity activity in trip.activities) {
            if (activity.placeId == legacyPlace.id &&
                activity.ticketInfo != null) {
              legacyPlace.ticketInfo = activity.ticketInfo!.copy();
              break;
            }
          }
        }
        final TripPlace place = _importGlobalPlace(legacyPlace, catalogue);
        migratedIds.putIfAbsent(legacyPlace.id, () => place.id);
      }
      trip.legacyPlaces.clear();
      for (int index = 0; index < trip.attractionPlaceIds.length; index++) {
        final String id = trip.attractionPlaceIds[index];
        trip.attractionPlaceIds[index] = migratedIds[id] ?? id;
      }
      trip.attractionPlaceIds.removeWhere(
        (String id) =>
            _cataloguePlaceById(catalogue, id)?.type !=
            ActivityType.sightseeing,
      );
      for (final Activity activity in trip.activities) {
        if (!TripPlace.supportsActivityType(activity.type)) continue;
        final String previousId = activity.placeId?.trim() ?? '';
        final String id = migratedIds[previousId] ?? previousId;
        TripPlace? place = id.isEmpty
            ? null
            : _cataloguePlaceById(catalogue, id);
        if (place == null) {
          final String newId = id.isEmpty
              ? 'place-${trip.id}-${activity.id.isEmpty ? _newId() : activity.id}'
              : id;
          place = _importGlobalPlace(
            TripPlace.fromActivity(activity, id: newId),
            catalogue,
          );
        }
        place.applyTo(activity);
      }
    }
  }

  // Legacy IDs were scoped to one trip. Preserve both records on a collision.
  TripPlace _importGlobalPlace(TripPlace incoming, List<TripPlace> catalogue) {
    final String baseId = incoming.id.trim().isEmpty ? _newId() : incoming.id;
    String id = baseId;
    int suffix = 2;
    while (true) {
      final TripPlace? existing = _cataloguePlaceById(catalogue, id);
      if (existing == null) {
        final TripPlace place = incoming.copy()..id = id;
        catalogue.add(place);
        return place;
      }
      final Map<String, dynamic> existingData = existing.toJson()..remove('id');
      final Map<String, dynamic> incomingData = incoming.toJson()..remove('id');
      if (jsonEncode(existingData) == jsonEncode(incomingData)) return existing;
      id = '$baseId-${suffix++}';
    }
  }

  static TripPlace? _cataloguePlaceById(
    Iterable<TripPlace> catalogue,
    String id,
  ) {
    for (final TripPlace place in catalogue) {
      if (place.id == id) return place;
    }
    return null;
  }

  DateTime _defaultStartDate() => _today.add(const Duration(days: 7));

  String _newId() =>
      DateTime.now().microsecondsSinceEpoch.toString() +
      _random.nextInt(0x10000).toRadixString(16);

  String newActivityId() => _newId();

  static void _setDailyActivityOrder(
    Trip trip,
    int dayIndex,
    Iterable<String> order,
  ) {
    final Set<String> applicable = TransportScheduleService.activitiesForDay(
      trip,
      dayIndex,
      includeOwned: true,
    ).map((Activity activity) => activity.id).toSet();
    final Set<String> seen = <String>{};
    final List<String> cleaned = order
        .where((String id) => applicable.contains(id) && seen.add(id))
        .toList();
    if (cleaned.isEmpty) {
      trip.dayActivityOrder.remove(dayIndex);
    } else {
      trip.dayActivityOrder[dayIndex] = cleaned;
    }
  }

  static void _cleanDailyActivityOrder(Trip trip) {
    for (final int day in trip.dayActivityOrder.keys.toList()) {
      _setDailyActivityOrder(trip, day, trip.dayActivityOrder[day]!);
    }
  }

  List<PackItem> _packingFromTemplate() =>
      kPackingTemplates[kDefaultPackingTemplate]!
          .map((String name) => PackItem(id: _newId(), name: name))
          .toList();

  Trip _createTripCopy(
    Trip source, {
    DateTime? startDate,
    required String title,
  }) {
    final Trip copy = _cloneTrip(source);
    final DateTime start = (startDate ?? source.startDate).withoutTime();
    final int offset = _calendarDayOffset(source.startDate, start);
    copy
      ..id = _newId()
      ..title = title.trim().isEmpty ? source.title : title.trim()
      ..startDate = start
      ..endDate = start.add(Duration(days: source.dayCount - 1));
    for (final Activity activity in copy.activities) {
      _shiftTransportDates(activity, offset);
    }
    for (final Booking booking in copy.bookings) {
      if (booking.start != null) {
        booking.start = booking.start!.add(Duration(days: offset));
      }
      if (booking.end != null) {
        booking.end = booking.end!.add(Duration(days: offset));
      }
    }
    _trips.add(copy);
    _travelGrowth = _travelGrowth.copyWith(
      tripSources: <String, String>{
        ..._travelGrowth.tripSources,
        copy.id: TravelGrowthService.sourceFor(_travelGrowth, source.id),
      },
    );
    _notifyAndPersist();
    return copy;
  }

  Trip _cloneTrip(Trip source) => Trip.fromJson(source.toJson());

  static int _calendarDayOffset(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static void _shiftTransportDates(Activity activity, int days) {
    if (activity.type != ActivityType.transport || days == 0) return;
    final DateTime? departure = activity.departureDate;
    final DateTime? arrival = activity.arrivalDate;
    if (departure != null) {
      activity.departureDate = DateTime(
        departure.year,
        departure.month,
        departure.day + days,
      );
    }
    if (arrival != null) {
      activity.arrivalDate = DateTime(
        arrival.year,
        arrival.month,
        arrival.day + days,
      );
    }
  }

  void _replaceDayActivities(
    Trip trip,
    int dayIndex,
    List<Activity> reorderedDay,
  ) {
    final List<Activity> result = <Activity>[];
    for (int day = 0; day < trip.dayCount; day++) {
      result.addAll(day == dayIndex ? reorderedDay : trip.activitiesOf(day));
    }
    trip.activities = result;
  }

  /// 按目的地参考行程填充行程单。compact=true 为"舒适"节奏:
  /// 每天只保留前两个点并追加自由活动;false 为"紧凑"节奏。
  void _fillItinerary(
    Trip trip,
    Destination destination,
    int dayCount, {
    bool compact = false,
  }) {
    final List<List<String>> plan = destination.dailyPlan;
    for (int day = 0; day < dayCount; day++) {
      List<String> spots = day < plan.length
          ? List<String>.of(plan[day])
          : <String>['自由活动', '周边探索'];
      if (compact) {
        spots = spots.take(2).toList()..add('自由活动 · 随心逛');
      }
      for (int i = 0; i < spots.length; i++) {
        trip.activities.add(
          Activity(
            id: _newId(),
            dayIndex: day,
            title: spots[i],
            time: i == 0 ? '上午' : (i == 1 ? '下午' : '晚上'),
            type: _guessActivityType(spots[i]),
          ),
        );
      }
    }
  }

  /// 根据名称猜条目类型,让行程单带图标可扫读。
  ActivityType _guessActivityType(String title) {
    if (RegExp(r'机场|高铁|火车|车站|航站|巴士|地铁|自驾|骑行|渡轮').hasMatch(title)) {
      return ActivityType.transport;
    }
    if (RegExp(r'餐|食|市场|小吃|夜市|咖啡|茶|酒').hasMatch(title)) {
      return ActivityType.food;
    }
    if (RegExp(r'酒店|客栈|民宿|温泉').hasMatch(title)) {
      return ActivityType.hotel;
    }
    if (RegExp(r'购物|商店|免税|Outlet|奥莱').hasMatch(title)) {
      return ActivityType.shopping;
    }
    if (RegExp(r'自由|随心|放空|休整').hasMatch(title)) {
      return ActivityType.free;
    }
    return ActivityType.sightseeing;
  }
}
