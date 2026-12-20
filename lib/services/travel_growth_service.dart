import '../models/models.dart';
import '../models/travel_growth.dart';

/// Pure passport rules. Only explicit repository actions call the award methods;
/// reading a trip, restoring a backup, or opening a screen never awards XP.
class TravelGrowthService {
  static DateTime day(DateTime value) =>
      DateTime(value.year, value.month, value.day);
  static String dayKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  static DateTime weekStart(DateTime value) =>
      DateTime(value.year, value.month, value.day - value.weekday + 1);
  static String sourceFor(TravelGrowthState state, String tripId) =>
      state.tripSources[tripId] ?? tripId;

  /// Shared content keeps stable item IDs even when a copy has a fresh trip ID.
  /// Recover that non-private provenance when a share arrives without our ledger.
  static TravelGrowthState inferSources(
    TravelGrowthState state,
    Iterable<Trip> trips,
  ) {
    final Map<String, String> sources = Map<String, String>.of(
      state.tripSources,
    );
    final List<Trip> seen = <Trip>[];
    Set<String> identities(Trip trip) => <String>{
      ...preparation(trip).keys,
      ...trip.activities.map((Activity item) => 'activity:${item.id}'),
      ...trip.expenses.map((Expense item) => 'expense:${item.id}'),
      ...trip.journal.map((JournalEntry item) => 'journal:${item.id}'),
      ...trip.bookings.map((Booking item) => 'booking:${item.id}'),
    };
    for (final Trip trip in trips) {
      // Existing contracts and roots remain stable even if a newly imported
      // snapshot happens to appear earlier in the list.
      if (!sources.containsKey(trip.id) &&
          !sources.containsValue(trip.id) &&
          !state.challenges.any(
            (TravelChallenge item) => item.tripId == trip.id,
          )) {
        final Set<String> ids = identities(trip);
        String? source;
        for (final TravelChallenge challenge in state.challenges) {
          if (challenge.targetKeys.any(ids.contains)) {
            source = challenge.sourceTripId;
            break;
          }
        }
        if (source == null) {
          for (final Trip previous in seen) {
            if (previous.id != trip.id &&
                identities(previous).any(ids.contains)) {
              source = sources[previous.id] ?? previous.id;
              break;
            }
          }
        }
        if (source != null && source != trip.id) {
          final String root = sources[source] ?? source;
          if (root != trip.id) sources[trip.id] = root;
        }
      }
      seen.add(trip);
    }
    return state.copyWith(tripSources: sources);
  }

  static String challengeId(
    TravelChallengeKind kind, {
    String? identity,
    String? period,
  }) =>
      '${kind.name}:${identity == null ? '' : Uri.encodeComponent(identity)}${period == null ? '' : ':$period'}';

  static Map<String, bool> preparation(Trip trip) => <String, bool>{
    for (final Todo item in trip.todos) 'todo:${item.id}': item.done,
    for (final PackItem item in trip.packing) 'packing:${item.id}': item.done,
    for (final TripMilestone item in trip.milestones)
      'milestone:${item.id}': item.done,
  };

  static bool isExpired(TravelChallenge challenge, DateTime now) =>
      (challenge.kind == TravelChallengeKind.dailyRecord ||
          challenge.kind == TravelChallengeKind.weeklyKit) &&
      !now.isBefore(challenge.deadline);

  static List<TravelChallenge> challenges(
    TravelGrowthState state,
    Iterable<Trip> trips,
    DateTime now,
  ) {
    final List<TravelChallenge> result = state.challenges.map((
      TravelChallenge item,
    ) {
      if (item.status == TravelChallengeStatus.active ||
          item.status == TravelChallengeStatus.cancelled) {
        if (isExpired(item, now)) {
          return item.copyWith(status: TravelChallengeStatus.expired);
        }
        if (item.kind == TravelChallengeKind.preparation) {
          Trip? current;
          for (final Trip trip in trips) {
            if (trip.id == item.tripId) current = trip;
          }
          final Map<String, bool> present = current == null
              ? <String, bool>{}
              : preparation(current);
          return item.copyWith(
            completedTargetKeys: item.completedTargetKeys
                .where((String key) => present[key] == true)
                .toList(),
          );
        }
      }
      return item;
    }).toList();
    final Set<String> known = result
        .map((TravelChallenge item) => item.id)
        .toSet();
    void offer(TravelChallenge challenge) {
      if (known.add(challenge.id)) result.add(challenge);
    }

    final DateTime today = day(now);
    for (final Trip trip in trips) {
      final String source = sourceFor(state, trip.id);
      final List<String> targets = preparation(trip).entries
          .where((MapEntry<String, bool> item) => !item.value)
          .map((MapEntry<String, bool> item) => item.key)
          .toList();
      final Set<String> reserved = state.challenges
          .where(
            (TravelChallenge item) =>
                item.kind == TravelChallengeKind.preparation &&
                item.tripId != trip.id,
          )
          .expand((TravelChallenge item) => item.targetKeys)
          .toSet();
      if (today.isBefore(day(trip.startDate)) &&
          targets.any((String target) => !reserved.contains(target))) {
        offer(
          TravelChallenge(
            id: challengeId(TravelChallengeKind.preparation, identity: trip.id),
            kind: TravelChallengeKind.preparation,
            status: TravelChallengeStatus.available,
            deadline: day(trip.startDate),
            tripId: trip.id,
            sourceTripId: source,
            targetKeys: targets,
          ),
        );
      }
      if (!today.isBefore(day(trip.startDate)) &&
          !today.isAfter(day(trip.endDate))) {
        offer(
          TravelChallenge(
            id: challengeId(
              TravelChallengeKind.dailyRecord,
              identity: source,
              period: dayKey(today),
            ),
            kind: TravelChallengeKind.dailyRecord,
            status: TravelChallengeStatus.available,
            deadline: DateTime(today.year, today.month, today.day + 1),
            tripId: trip.id,
            sourceTripId: source,
            periodKey: dayKey(today),
          ),
        );
      }
      final bool hasOwnWork =
          source == trip.id ||
          state.awards.any(
            (TravelAward award) =>
                award.tripId == trip.id &&
                (award.kind == TravelChallengeKind.preparation ||
                    award.kind == TravelChallengeKind.dailyRecord),
          );
      if (hasOwnWork &&
          today.isAfter(day(trip.endDate)) &&
          (trip.todos.isNotEmpty || trip.packing.isNotEmpty)) {
        offer(
          TravelChallenge(
            id: challengeId(TravelChallengeKind.reflection, identity: trip.id),
            kind: TravelChallengeKind.reflection,
            status: TravelChallengeStatus.available,
            // Reflection has no deadline; this boundary is never shown or rewarded.
            deadline: day(trip.endDate),
            tripId: trip.id,
            sourceTripId: source,
          ),
        );
      }
    }
    final DateTime monday = weekStart(now);
    offer(
      TravelChallenge(
        id: challengeId(TravelChallengeKind.weeklyKit, period: dayKey(monday)),
        kind: TravelChallengeKind.weeklyKit,
        status: TravelChallengeStatus.available,
        deadline: DateTime(monday.year, monday.month, monday.day + 7),
        periodKey: dayKey(monday),
      ),
    );
    return List<TravelChallenge>.unmodifiable(result);
  }

  static TravelGrowthState? accept(
    TravelGrowthState state,
    Iterable<Trip> trips,
    String id,
    DateTime now,
  ) {
    for (final TravelChallenge challenge in challenges(state, trips, now)) {
      if (challenge.id != id ||
          (challenge.status != TravelChallengeStatus.available &&
              challenge.status != TravelChallengeStatus.cancelled) ||
          (challenge.tripId != null &&
              !trips.any((Trip trip) => trip.id == challenge.tripId))) {
        continue;
      }
      final TravelChallenge accepted = challenge.copyWith(
        status: TravelChallengeStatus.active,
        acceptedAt: challenge.acceptedAt ?? now,
      );
      return state.copyWith(
        challenges: <TravelChallenge>[
          ...state.challenges.where((TravelChallenge item) => item.id != id),
          accepted,
        ],
      );
    }
    return null;
  }

  static TravelGrowthState preparationCompleted(
    TravelGrowthState state,
    Trip trip,
    String target,
    DateTime now,
  ) {
    final Map<String, bool> current = preparation(trip);
    if (current[target] != true) return state;
    for (final TravelChallenge challenge in state.challenges) {
      if (challenge.kind != TravelChallengeKind.preparation ||
          challenge.status != TravelChallengeStatus.active ||
          now.isBefore(challenge.acceptedAt!) ||
          challenge.tripId != trip.id ||
          !challenge.targetKeys.contains(target)) {
        continue;
      }
      final Set<String> completed = <String>{
        ...challenge.completedTargetKeys,
        target,
      };
      final TravelChallenge updated = challenge.copyWith(
        completedTargetKeys: completed.toList(),
      );
      final TravelGrowthState progress = _replace(state, updated);
      if (challenge.targetKeys.every(
        (String key) => completed.contains(key) && current[key] == true,
      )) {
        return _award(progress, updated, now);
      }
      return progress;
    }
    return state;
  }

  static TravelGrowthState recordAdded(
    TravelGrowthState state,
    Trip trip,
    DateTime now,
  ) {
    final DateTime today = day(now);
    if (today.isBefore(day(trip.startDate)) ||
        today.isAfter(day(trip.endDate))) {
      return state;
    }
    for (final TravelChallenge challenge in state.challenges) {
      if (challenge.kind == TravelChallengeKind.dailyRecord &&
          challenge.status == TravelChallengeStatus.active &&
          !now.isBefore(challenge.acceptedAt!) &&
          challenge.tripId == trip.id &&
          challenge.periodKey == dayKey(now) &&
          !isExpired(challenge, now)) {
        return _award(state, challenge, now);
      }
    }
    return state;
  }

  static TravelGrowthState kitSaved(
    TravelGrowthState state,
    TravelKit kit,
    Trip? source,
    DateTime now,
  ) {
    final bool freshContent =
        !state.seenKitContents.contains(kit.contentKey) &&
        !state.kits.any((TravelKit item) => item.contentKey == kit.contentKey);
    TravelGrowthState next = state.copyWith(
      kits: <TravelKit>[
        ...state.kits.where((TravelKit item) => item.id != kit.id),
        kit,
      ],
      seenKitContents: <String>{
        ...state.seenKitContents,
        kit.contentKey,
      }.toList(),
    );
    if (!freshContent) return next;
    for (final TravelChallenge challenge in state.challenges) {
      if (challenge.status != TravelChallengeStatus.active ||
          now.isBefore(challenge.acceptedAt!)) {
        continue;
      }
      if (challenge.kind == TravelChallengeKind.weeklyKit &&
          !isExpired(challenge, now)) {
        next = _award(next, challenge, now);
      }
      if (challenge.kind == TravelChallengeKind.reflection &&
          source != null &&
          challenge.tripId == source.id &&
          kit.sourceTripId == source.id &&
          day(now).isAfter(day(source.endDate)) &&
          kit.lesson.trim().isNotEmpty &&
          _containsSourcePreparation(kit, source)) {
        next = _award(next, challenge, now);
      }
    }
    return next;
  }

  static bool _containsSourcePreparation(TravelKit kit, Trip source) =>
      kit.todos.any(
        (String text) =>
            source.todos.any((Todo item) => item.title.trim() == text),
      ) ||
      kit.packing.any(
        (String text) =>
            source.packing.any((PackItem item) => item.name.trim() == text),
      );

  static TravelGrowthState _replace(
    TravelGrowthState state,
    TravelChallenge challenge,
  ) => state.copyWith(
    challenges: state.challenges
        .map(
          (TravelChallenge item) => item.id == challenge.id ? challenge : item,
        )
        .toList(),
  );

  static TravelGrowthState _award(
    TravelGrowthState state,
    TravelChallenge challenge,
    DateTime now,
  ) {
    if (now.isBefore(challenge.acceptedAt!) ||
        state.awards.any((TravelAward item) => item.key == challenge.id)) {
      return state;
    }
    final int xp =
        challenge.baseXp +
        (now.isBefore(challenge.deadline) ? challenge.bonusXp : 0);
    final TravelChallenge completed = challenge.copyWith(
      status: TravelChallengeStatus.completed,
      completedAt: now,
      awardedXp: xp,
    );
    return _replace(state, completed).copyWith(
      awards: <TravelAward>[
        ...state.awards,
        TravelAward(
          key: challenge.id,
          kind: challenge.kind,
          xp: xp,
          awardedAt: now,
          tripId: challenge.tripId,
        ),
      ],
    );
  }
}
