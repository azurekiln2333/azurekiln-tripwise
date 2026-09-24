import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/trip_finance_service.dart';
import '../services/storage_bridge.dart';
import '../services/trip_share_service.dart';
import 'seed_data.dart';

/// 全局数据仓库:持有行程、收藏与目的地库,负责增删改查、统计与 JSON 持久化。
/// ohos 上通过 StorageBridge 写入沙箱文件;其他平台退化为内存模式。
/// 首次启动为空数据,不预置任何示例行程。
class AppRepository extends ChangeNotifier {
  AppRepository() {
    _destinations = List<Destination>.of(kDestinations);
  }

  static const String _storageFile = 'tripwise_state.json';

  final StorageBridge _storage = StorageBridge.instance;
  final Random _random = Random();

  late final List<Destination> _destinations;
  List<Trip> _trips = <Trip>[];
  List<TripTemplate> _templates = <TripTemplate>[];
  final Set<String> _favoriteIds = <String>{};
  bool _remindersEnabled = true;
  bool _loaded = false;
  bool _persisted = false;

  bool get loaded => _loaded;
  bool get persisted => _persisted;
  List<Trip> get trips => List<Trip>.unmodifiable(_trips);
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

  // ---------- 查询 ----------

  Trip? tripById(String id) {
    for (final Trip trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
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

  /// 最近一个尚未出发(或今天出发)的行程。
  Trip? get nextUpcomingTrip {
    final List<Trip> upcoming = List<Trip>.of(upcomingTrips);
    if (upcoming.isEmpty) return null;
    upcoming.sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    return upcoming.first;
  }

  List<Trip> get upcomingTrips =>
      _trips.where((Trip t) => t.endDate.isBefore(_today) == false).toList();

  List<Trip> get pastTrips =>
      _trips.where((Trip t) => t.endDate.isBefore(_today)).toList();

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
    trip
      ..title = title
      ..destination = destination
      ..startDate = startDate.withoutTime()
      ..endDate = endDate.withoutTime()
      ..note = note
      ..budget = budget;
    _notifyAndPersist();
  }

  void deleteTrip(String id) {
    _trips.removeWhere((Trip t) => t.id == id);
    _notifyAndPersist();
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
      if (milestone.id == milestoneId) milestone.done = !milestone.done;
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
    tripById(
      tripId,
    )?.activities.removeWhere((Activity a) => a.id == activityId);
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
      ordered[index].dayIndex = (index ~/ perDay).clamp(0, trip.dayCount - 1);
    }
    trip.activities = ordered;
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
    activity.dayIndex = targetDayIndex;
    _replaceDayActivities(
      trip,
      targetDayIndex,
      trip.activitiesOf(targetDayIndex),
    );
    _notifyAndPersist();
  }

  void saveDayActivities(String tripId, int dayIndex, List<Activity> items) {
    final Trip? trip = tripById(tripId);
    if (trip == null || dayIndex < 0 || dayIndex >= trip.dayCount) return;
    trip.ensurePlaceCatalog();
    final List<Activity> saved = items
        .where((Activity item) => item.title.trim().isNotEmpty)
        .map((Activity item) {
          final String id = item.id.isEmpty ? _newId() : item.id;
          final bool isPlace =
              item.type == ActivityType.location ||
              item.type == ActivityType.sightseeing;
          return Activity(
            id: id,
            dayIndex: dayIndex,
            title: item.title.trim(),
            time: _optionalText(item.time),
            type: item.type,
            note: _optionalText(item.note),
            placeId: isPlace
                ? _optionalText(item.placeId) ?? 'place-$id'
                : null,
            locationTag: _optionalText(item.locationTag),
            description: _optionalText(item.description),
            transitMode: _optionalText(item.transitMode),
            transitNote: _optionalText(item.transitNote),
            fromLocation: _optionalText(item.fromLocation),
            toLocation: _optionalText(item.toLocation),
            vehicleNumber: _optionalText(item.vehicleNumber),
            departureTime: _optionalText(item.departureTime),
            arrivalTime: _optionalText(item.arrivalTime),
            address: _optionalText(item.address),
            checkInTime: _optionalText(item.checkInTime),
            checkOutTime: _optionalText(item.checkOutTime),
            ticketInfo: item.ticketInfo == null || item.ticketInfo!.isEmpty
                ? null
                : item.ticketInfo!.copy(),
            done: item.done,
          );
        })
        .toList();

    for (final Activity activity in saved) {
      final String? placeId = activity.placeId;
      if (placeId == null) continue;
      TripPlace? place = trip.placeById(placeId);
      if (place == null) {
        place = TripPlace.fromActivity(activity, id: placeId);
        trip.places.add(place);
      } else {
        place.updateFromActivity(activity);
      }
    }
    trip.activities.removeWhere((Activity item) => item.dayIndex == dayIndex);
    trip.activities.addAll(saved);
    _replaceDayActivities(trip, dayIndex, trip.activitiesOf(dayIndex));
    trip.syncActivitiesFromPlaces();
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
    _notifyAndPersist();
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
        activity.dayIndex = secondDay;
      } else if (activity.dayIndex == secondDay) {
        activity.dayIndex = firstDay;
      }
    }
    final List<Activity> first = trip.activitiesOf(firstDay);
    final List<Activity> second = trip.activitiesOf(secondDay);
    _replaceDayActivities(trip, firstDay, first);
    _replaceDayActivities(trip, secondDay, second);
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
      if (t.id == todoId) t.done = !t.done;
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
      if (p.id == itemId) p.done = !p.done;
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
    if (trip == null || title.trim().isEmpty || amount <= 0) return;
    final String? normalizedPayer = payer?.trim().isEmpty == true
        ? null
        : payer?.trim();
    final String effectivePayer = normalizedPayer ?? '我';
    trip.expenses.add(
      Expense(
        id: _newId(),
        title: title.trim(),
        amount: amount,
        category: category,
        currency: currency.trim().isEmpty
            ? 'CNY'
            : currency.trim().toUpperCase(),
        payer: normalizedPayer,
        allocations: TripFinanceService.splitEqually(amount, participants)
            .map(
              (ExpenseAllocation allocation) => ExpenseAllocation(
                member: allocation.member,
                amountCents: allocation.amountCents,
                settled: allocation.member == effectivePayer,
              ),
            )
            .toList(),
      ),
    );
    _notifyAndPersist();
  }

  void updateExpense(String tripId, Expense updated) {
    final Trip? trip = tripById(tripId);
    if (trip == null) return;
    final int expenseIndex = trip.expenses.indexWhere(
      (Expense expense) => expense.id == updated.id,
    );
    if (expenseIndex < 0) return;

    final Expense existing = trip.expenses[expenseIndex];
    final bool payerUnchanged =
        (existing.payer ?? '我') == (updated.payer ?? '我');
    final List<bool> matchedOldAllocations = List<bool>.filled(
      existing.allocations.length,
      false,
    );
    final String effectivePayer = updated.payer ?? '我';
    updated.allocations = updated.allocations.map((ExpenseAllocation next) {
      bool? preservedSettled;
      if (payerUnchanged) {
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
    trip.expenses[expenseIndex] = updated;
    _notifyAndPersist();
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
        expense
          ..payer = effectivePayer
          ..allocations =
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
    for (final Trip trip in _trips) {
      trip.ensurePlaceCatalog();
    }
    final Map<String, dynamic> payload = <String, dynamic>{
      'version': 2,
      'trips': _trips.map((Trip t) => t.toJson()).toList(),
      'templates': _templates.map((TripTemplate t) => t.toJson()).toList(),
      'favorites': _favoriteIds.toList(),
      'remindersEnabled': _remindersEnabled,
    };
    return pretty
        ? const JsonEncoder.withIndent('  ').convert(payload)
        : jsonEncode(payload);
  }

  /// 校验后原子替换本地数据。解析失败时不触碰当前行程。
  Future<String?> importJson(String content) async {
    try {
      final dynamic decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) return '备份内容不是有效的 JSON 对象';
      final dynamic rawTrips = decoded['trips'];
      final dynamic rawTemplates = decoded['templates'];
      final dynamic rawFavorites = decoded['favorites'];
      if (rawTrips is! List<dynamic> || rawFavorites is! List<dynamic>) {
        return '备份缺少行程或收藏数据';
      }
      if (rawTemplates != null && rawTemplates is! List<dynamic>) {
        return '模板数据格式错误';
      }
      final dynamic rawReminders = decoded['remindersEnabled'];
      if (rawReminders != null && rawReminders is! bool) {
        return '提醒设置格式错误';
      }
      final List<Trip> importedTrips = <Trip>[];
      final Set<String> ids = <String>{};
      for (final dynamic rawTrip in rawTrips) {
        if (rawTrip is! Map<String, dynamic>) return '行程数据格式错误';
        final Trip trip = Trip.fromJson(rawTrip);
        if (trip.id.trim().isEmpty || !ids.add(trip.id)) {
          return '行程 ID 重复或为空';
        }
        if (trip.title.trim().isEmpty || trip.destination.trim().isEmpty) {
          return '行程名称和目的地不能为空';
        }
        if (trip.endDate.isBefore(trip.startDate)) return '行程日期范围无效';
        importedTrips.add(trip);
      }
      final List<TripTemplate> importedTemplates = <TripTemplate>[];
      final Set<String> templateIds = <String>{};
      final Iterable<dynamic> templatePayload =
          rawTemplates as List<dynamic>? ?? const <dynamic>[];
      for (final dynamic rawTemplate in templatePayload) {
        if (rawTemplate is! Map<String, dynamic>) return '模板数据格式错误';
        final TripTemplate template = TripTemplate.fromJson(rawTemplate);
        if (template.id.trim().isEmpty || !templateIds.add(template.id)) {
          return '模板 ID 重复或为空';
        }
        if (template.name.trim().isEmpty) return '模板名称不能为空';
        if (template.snapshot.endDate.isBefore(template.snapshot.startDate)) {
          return '模板日期范围无效';
        }
        importedTemplates.add(template);
      }
      final Set<String> importedFavorites = <String>{};
      for (final dynamic rawFavorite in rawFavorites) {
        if (rawFavorite is! String || rawFavorite.trim().isEmpty) {
          return '收藏数据格式错误';
        }
        importedFavorites.add(rawFavorite);
      }

      _trips = importedTrips;
      _templates = importedTemplates;
      if (rawReminders is bool) _remindersEnabled = rawReminders;
      _favoriteIds
        ..clear()
        ..addAll(importedFavorites);
      _notifyAndPersist();
      return null;
    } on FormatException {
      return '备份内容不是有效的 JSON';
    } catch (_) {
      return '备份内容无法识别';
    }
  }

  /// 校验并追加单行程分享包,永不覆盖已有行程。
  Future<String?> importShareBundle(String content) async {
    try {
      final TripShareBundle bundle = TripShareService.decodeBundle(content);
      final Trip trip = bundle.trip;
      if (trip.id.trim().isEmpty || trip.title.trim().isEmpty) {
        return '分享包中的行程缺少必要信息';
      }
      if (trip.destination.trim().isEmpty ||
          trip.endDate.isBefore(trip.startDate)) {
        return '分享包中的行程日期或目的地无效';
      }
      if (tripById(trip.id) != null) {
        return '当前已有同 ID 行程,为避免覆盖未导入';
      }
      _trips.add(trip);
      _notifyAndPersist();
      return null;
    } on FormatException catch (error) {
      return error.message.toString();
    } catch (_) {
      return '分享包无法识别';
    }
  }

  /// 清空所有行程与收藏(保留目的地库;不影响登录账号)。
  Future<void> clearAll() async {
    _trips = <Trip>[];
    _templates = <TripTemplate>[];
    _favoriteIds.clear();
    _notifyAndPersist();
  }

  Future<void> load() async {
    final String? content = await _storage.readText(_storageFile);
    bool canCleanImages = false;
    if (content == null || content.isEmpty) {
      _trips = <Trip>[];
    } else {
      try {
        final Map<String, dynamic> decoded =
            jsonDecode(content) as Map<String, dynamic>;
        _trips = ((decoded['trips'] as List<dynamic>? ?? <dynamic>[]))
            .map((dynamic j) => Trip.fromJson(j as Map<String, dynamic>))
            .toList();
        _templates = ((decoded['templates'] as List<dynamic>? ?? <dynamic>[]))
            .map(
              (dynamic j) => TripTemplate.fromJson(j as Map<String, dynamic>),
            )
            .toList();
        _remindersEnabled = decoded['remindersEnabled'] as bool? ?? true;
        _favoriteIds
          ..clear()
          ..addAll(
            (decoded['favorites'] as List<dynamic>? ?? <dynamic>[]).map(
              (dynamic id) => id as String,
            ),
          );
        _persisted = true;
        canCleanImages = true;
      } catch (_) {
        _trips = <Trip>[];
      }
    }
    _loaded = true;
    if (canCleanImages) await cleanupLocalImages();
    notifyListeners();
  }

  Future<void> cleanupLocalImages() =>
      _storage.cleanupUnusedImages(_referencedLocalImages().toList());

  Set<String> _referencedLocalImages() {
    final Set<String> paths = <String>{};
    for (final Trip trip in _trips) {
      trip.ensurePlaceCatalog();
      for (final TripPlace place in trip.places) {
        paths.addAll(place.ticketInfo?.photoPaths ?? const <String>[]);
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
    return paths;
  }

  void _notifyAndPersist() {
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    final String json = exportJson(pretty: false);
    final bool ok = await _storage.writeText(_storageFile, json);
    if (ok) await cleanupLocalImages();
    if (ok && !_persisted) {
      _persisted = true;
      notifyListeners();
    }
  }

  // ---------- 内部工具 ----------

  DateTime _defaultStartDate() => _today.add(const Duration(days: 7));

  String _newId() =>
      DateTime.now().microsecondsSinceEpoch.toString() +
      _random.nextInt(0x10000).toRadixString(16);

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
    final int offset = start.difference(source.startDate.withoutTime()).inDays;
    copy
      ..id = _newId()
      ..title = title.trim().isEmpty ? source.title : title.trim()
      ..startDate = start
      ..endDate = start.add(Duration(days: source.dayCount - 1));
    for (final Booking booking in copy.bookings) {
      if (booking.start != null) {
        booking.start = booking.start!.add(Duration(days: offset));
      }
      if (booking.end != null) {
        booking.end = booking.end!.add(Duration(days: offset));
      }
    }
    _trips.add(copy);
    _notifyAndPersist();
    return copy;
  }

  Trip _cloneTrip(Trip source) => Trip.fromJson(source.toJson());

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
