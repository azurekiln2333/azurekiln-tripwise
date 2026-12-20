import 'dart:convert';

enum TravelChallengeKind { preparation, dailyRecord, reflection, weeklyKit }

enum TravelChallengeStatus { available, active, cancelled, completed, expired }

enum PassportCover { blue, forest, sunset }

class TravelChallenge {
  TravelChallenge({
    required this.id,
    required this.kind,
    required this.status,
    required this.deadline,
    this.tripId,
    this.sourceTripId,
    this.periodKey,
    this.acceptedAt,
    this.completedAt,
    this.awardedXp = 0,
    List<String> targetKeys = const <String>[],
    List<String> completedTargetKeys = const <String>[],
  }) : targetKeys = List<String>.unmodifiable(targetKeys),
       completedTargetKeys = List<String>.unmodifiable(completedTargetKeys);

  final String id;
  final TravelChallengeKind kind;
  final TravelChallengeStatus status;
  final String? tripId;
  final String? sourceTripId;
  final String? periodKey;
  final DateTime deadline;
  final DateTime? acceptedAt;
  final DateTime? completedAt;
  final List<String> targetKeys;
  final List<String> completedTargetKeys;
  final int awardedXp;
  bool get hasDeadline => kind != TravelChallengeKind.reflection;

  int get baseXp => switch (kind) {
    TravelChallengeKind.preparation || TravelChallengeKind.reflection => 30,
    TravelChallengeKind.dailyRecord => 10,
    TravelChallengeKind.weeklyKit => 15,
  };
  int get bonusXp => switch (kind) {
    TravelChallengeKind.preparation => 10,
    TravelChallengeKind.dailyRecord => 5,
    _ => 0,
  };

  TravelChallenge copyWith({
    TravelChallengeStatus? status,
    DateTime? acceptedAt,
    DateTime? completedAt,
    List<String>? completedTargetKeys,
    int? awardedXp,
  }) => TravelChallenge(
    id: id,
    kind: kind,
    status: status ?? this.status,
    deadline: deadline,
    tripId: tripId,
    sourceTripId: sourceTripId,
    periodKey: periodKey,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    completedAt: completedAt ?? this.completedAt,
    targetKeys: targetKeys,
    completedTargetKeys: completedTargetKeys ?? this.completedTargetKeys,
    awardedXp: awardedXp ?? this.awardedXp,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'kind': kind.name,
    'status': status.name,
    'tripId': tripId,
    'sourceTripId': sourceTripId,
    'periodKey': periodKey,
    'deadline': deadline.toIso8601String(),
    'acceptedAt': acceptedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'targetKeys': targetKeys,
    'completedTargetKeys': completedTargetKeys,
    'awardedXp': awardedXp,
  };

  factory TravelChallenge.fromJson(Map<String, dynamic> json) {
    final TravelChallenge result = TravelChallenge(
      id: _text(json['id']),
      kind: _enum(json['kind'], TravelChallengeKind.values),
      status: _enum(json['status'], TravelChallengeStatus.values),
      deadline: _date(json['deadline']),
      tripId: _nullableText(json['tripId']),
      sourceTripId: _nullableText(json['sourceTripId']),
      periodKey: _nullableText(json['periodKey']),
      acceptedAt: _nullableDate(json['acceptedAt']),
      completedAt: _nullableDate(json['completedAt']),
      targetKeys: _strings(json['targetKeys']),
      completedTargetKeys: _strings(json['completedTargetKeys']),
      awardedXp: _integer(json['awardedXp'] ?? 0),
    );
    final bool completed = result.status == TravelChallengeStatus.completed;
    final String? identity = result.kind == TravelChallengeKind.weeklyKit
        ? null
        : result.kind == TravelChallengeKind.dailyRecord
        ? result.sourceTripId
        : result.tripId;
    final String expectedId =
        '${result.kind.name}:${identity == null ? '' : Uri.encodeComponent(identity)}${result.periodKey == null ? '' : ':${result.periodKey}'}';
    if (result.status == TravelChallengeStatus.available ||
        result.status == TravelChallengeStatus.expired ||
        result.acceptedAt == null ||
        result.id != expectedId ||
        (result.kind == TravelChallengeKind.weeklyKit
            ? result.tripId != null || result.sourceTripId != null
            : result.tripId == null || result.sourceTripId == null) ||
        ((result.kind == TravelChallengeKind.dailyRecord ||
                result.kind == TravelChallengeKind.weeklyKit) !=
            (result.periodKey != null)) ||
        (completed != (result.completedAt != null)) ||
        (completed
            ? (result.awardedXp != result.baseXp &&
                  result.awardedXp != result.baseXp + result.bonusXp)
            : result.awardedXp != 0) ||
        result.completedTargetKeys.any(
          (String id) => !result.targetKeys.contains(id),
        ) ||
        (result.kind == TravelChallengeKind.preparation &&
            result.targetKeys.isEmpty) ||
        (result.kind != TravelChallengeKind.preparation &&
            result.targetKeys.isNotEmpty) ||
        result.targetKeys.any(
          (String id) => !RegExp(r'^(todo|packing|milestone):.+$').hasMatch(id),
        ) ||
        (result.completedAt != null &&
            result.completedAt!.isBefore(result.acceptedAt!))) {
      throw const FormatException('Invalid travel challenge');
    }
    if (result.periodKey != null) {
      final DateTime? period = DateTime.tryParse(result.periodKey!);
      if (period == null ||
          !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(result.periodKey!) ||
          period.toIso8601String().substring(0, 10) != result.periodKey ||
          (result.kind == TravelChallengeKind.weeklyKit &&
              period.weekday != DateTime.monday)) {
        throw const FormatException('Invalid challenge period');
      }
      final DateTime expectedDeadline = DateTime(
        period.year,
        period.month,
        period.day + (result.kind == TravelChallengeKind.weeklyKit ? 7 : 1),
      );
      if (result.deadline != expectedDeadline ||
          result.acceptedAt!.isBefore(period) ||
          !result.acceptedAt!.isBefore(expectedDeadline) ||
          (completed && !result.completedAt!.isBefore(expectedDeadline))) {
        throw const FormatException('Invalid challenge deadline');
      }
    }
    if (completed &&
        (result.awardedXp !=
                result.baseXp +
                    (result.completedAt!.isBefore(result.deadline)
                        ? result.bonusXp
                        : 0) ||
            (result.kind == TravelChallengeKind.preparation &&
                result.completedTargetKeys.length !=
                    result.targetKeys.length))) {
      throw const FormatException('Invalid completed challenge');
    }
    return result;
  }
}

class TravelAward {
  const TravelAward({
    required this.key,
    required this.kind,
    required this.xp,
    required this.awardedAt,
    this.tripId,
  });
  final String key;
  final TravelChallengeKind kind;
  final int xp;
  final DateTime awardedAt;
  final String? tripId;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'key': key,
    'kind': kind.name,
    'xp': xp,
    'awardedAt': awardedAt.toIso8601String(),
    'tripId': tripId,
  };
  factory TravelAward.fromJson(Map<String, dynamic> json) => TravelAward(
    key: _text(json['key']),
    kind: _enum(json['kind'], TravelChallengeKind.values),
    xp: _integer(json['xp']),
    awardedAt: _date(json['awardedAt']),
    tripId: _nullableText(json['tripId']),
  );
}

class TravelKit {
  TravelKit({
    required this.id,
    required this.name,
    required this.lesson,
    required this.updatedAt,
    this.sourceTripId,
    List<String> todos = const <String>[],
    List<String> packing = const <String>[],
  }) : todos = List<String>.unmodifiable(todos),
       packing = List<String>.unmodifiable(packing);
  final String id;
  final String name;
  final List<String> todos;
  final List<String> packing;
  final String lesson;
  final String? sourceTripId;
  final DateTime updatedAt;
  bool get isUseful => todos.isNotEmpty || packing.isNotEmpty;

  // Names and line ordering are cosmetic; changing them is not new learning.
  String get contentKey {
    List<String> normalized(List<String> values) =>
        values
            .map((String value) => value.trim().toLowerCase())
            .toSet()
            .toList()
          ..sort();
    return jsonEncode(<dynamic>[
      normalized(todos),
      normalized(packing),
      lesson.trim().toLowerCase(),
    ]);
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'todos': todos,
    'packing': packing,
    'lesson': lesson,
    'sourceTripId': sourceTripId,
    'updatedAt': updatedAt.toIso8601String(),
  };
  factory TravelKit.fromJson(Map<String, dynamic> json) {
    final TravelKit kit = TravelKit(
      id: _text(json['id']),
      name: _text(json['name']),
      todos: _strings(json['todos']),
      packing: _strings(json['packing']),
      lesson: _text(json['lesson'] ?? '', allowEmpty: true),
      sourceTripId: _nullableText(json['sourceTripId']),
      updatedAt: _date(json['updatedAt']),
    );
    if (!kit.isUseful) throw const FormatException('Empty travel kit');
    return kit;
  }
}

class TravelGrowthState {
  TravelGrowthState({
    this.selectedCover = PassportCover.blue,
    List<TravelChallenge> challenges = const <TravelChallenge>[],
    List<TravelAward> awards = const <TravelAward>[],
    List<TravelKit> kits = const <TravelKit>[],
    Map<String, String> tripSources = const <String, String>{},
    List<String> seenKitContents = const <String>[],
  }) : challenges = List<TravelChallenge>.unmodifiable(challenges),
       awards = List<TravelAward>.unmodifiable(awards),
       kits = List<TravelKit>.unmodifiable(kits),
       tripSources = Map<String, String>.unmodifiable(tripSources),
       seenKitContents = List<String>.unmodifiable(seenKitContents);

  final PassportCover selectedCover;
  final List<TravelChallenge> challenges;
  final List<TravelAward> awards;
  final List<TravelKit> kits;
  final Map<String, String> tripSources;
  final List<String> seenKitContents;
  int get xp =>
      awards.fold<int>(0, (int total, TravelAward award) => total + award.xp);
  int get level => xp ~/ 100 + 1;
  int get xpInLevel => xp % 100;
  bool isCoverUnlocked(PassportCover cover) =>
      xp >=
      switch (cover) {
        PassportCover.blue => 0,
        PassportCover.forest => 80,
        PassportCover.sunset => 200,
      };

  TravelGrowthState copyWith({
    PassportCover? selectedCover,
    List<TravelChallenge>? challenges,
    List<TravelAward>? awards,
    List<TravelKit>? kits,
    Map<String, String>? tripSources,
    List<String>? seenKitContents,
  }) => TravelGrowthState(
    selectedCover: selectedCover ?? this.selectedCover,
    challenges: challenges ?? this.challenges,
    awards: awards ?? this.awards,
    kits: kits ?? this.kits,
    tripSources: tripSources ?? this.tripSources,
    seenKitContents: seenKitContents ?? this.seenKitContents,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'version': 1,
    'selectedCover': selectedCover.name,
    'challenges': challenges
        .map((TravelChallenge item) => item.toJson())
        .toList(),
    'awards': awards.map((TravelAward item) => item.toJson()).toList(),
    'kits': kits.map((TravelKit item) => item.toJson()).toList(),
    'tripSources': tripSources,
    'seenKitContents': seenKitContents,
  };

  factory TravelGrowthState.fromJson(dynamic value) {
    if (value == null) return TravelGrowthState();
    if (value is! Map<String, dynamic> || value['version'] != 1) {
      throw const FormatException('Unsupported travel passport');
    }
    final dynamic sources = value['tripSources'] ?? <String, dynamic>{};
    if (sources is! Map<String, dynamic>) {
      throw const FormatException('Invalid trip sources');
    }
    final TravelGrowthState state = TravelGrowthState(
      selectedCover: _enum(
        value['selectedCover'] ?? 'blue',
        PassportCover.values,
      ),
      challenges: _objects(value['challenges'], TravelChallenge.fromJson),
      awards: _objects(value['awards'], TravelAward.fromJson),
      kits: _objects(value['kits'], TravelKit.fromJson),
      tripSources: sources.map(
        (String key, dynamic source) =>
            MapEntry<String, String>(_text(key), _text(source)),
      ),
      seenKitContents: _strings(value['seenKitContents']),
    );
    _unique(state.challenges.map((TravelChallenge item) => item.id));
    _unique(state.awards.map((TravelAward item) => item.key));
    _unique(state.kits.map((TravelKit item) => item.id));
    for (final MapEntry<String, String> entry in state.tripSources.entries) {
      if (entry.key == entry.value ||
          state.tripSources.containsKey(entry.value)) {
        throw const FormatException('Invalid source lineage');
      }
    }
    for (final TravelChallenge challenge in state.challenges) {
      if (challenge.tripId != null &&
          (state.tripSources[challenge.tripId] ?? challenge.tripId) !=
              challenge.sourceTripId) {
        throw const FormatException('Inconsistent challenge source');
      }
      final List<TravelAward> awards = state.awards
          .where((TravelAward award) => award.key == challenge.id)
          .toList();
      if (challenge.status == TravelChallengeStatus.completed) {
        if (awards.length != 1 ||
            awards.single.xp != challenge.awardedXp ||
            awards.single.kind != challenge.kind ||
            awards.single.tripId != challenge.tripId ||
            awards.single.awardedAt != challenge.completedAt) {
          throw const FormatException('Inconsistent travel award');
        }
      } else if (awards.isNotEmpty) {
        throw const FormatException('Unfinished travel award');
      }
    }
    if (state.awards.any(
          (TravelAward award) => !state.challenges.any(
            (TravelChallenge item) => item.id == award.key,
          ),
        ) ||
        !state.isCoverUnlocked(state.selectedCover)) {
      throw const FormatException('Invalid passport ledger');
    }
    return state;
  }
}

String _text(dynamic value, {bool allowEmpty = false}) {
  if (value is! String || (!allowEmpty && value.trim().isEmpty)) {
    throw const FormatException('Expected text');
  }
  return value;
}

String? _nullableText(dynamic value) => value == null ? null : _text(value);
int _integer(dynamic value) {
  if (value is! int || value < 0) {
    throw const FormatException('Expected integer');
  }
  return value;
}

DateTime _date(dynamic value) {
  if (value is! String) throw const FormatException('Expected date');
  final DateTime? date = DateTime.tryParse(value);
  final RegExpMatch? parts = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})',
  ).firstMatch(value);
  if (date == null || parts == null) {
    throw const FormatException('Invalid date');
  }
  final int year = int.parse(parts[1]!);
  final int month = int.parse(parts[2]!);
  final int day = int.parse(parts[3]!);
  final DateTime calendar = DateTime(year, month, day);
  if (calendar.year != year ||
      calendar.month != month ||
      calendar.day != day ||
      int.parse(parts[4]!) > 23 ||
      int.parse(parts[5]!) > 59 ||
      int.parse(parts[6]!) > 59) {
    throw const FormatException('Invalid date');
  }
  return date;
}

DateTime? _nullableDate(dynamic value) => value == null ? null : _date(value);
T _enum<T extends Enum>(dynamic value, List<T> values) {
  for (final T item in values) {
    if (item.name == value) return item;
  }
  throw const FormatException('Unknown value');
}

List<String> _strings(dynamic value) {
  if (value == null) return <String>[];
  if (value is! List<dynamic>) throw const FormatException('Expected list');
  final List<String> result = value.map((dynamic item) => _text(item)).toList();
  _unique(result);
  return result;
}

List<T> _objects<T>(dynamic value, T Function(Map<String, dynamic>) parse) {
  if (value == null) return <T>[];
  if (value is! List<dynamic>) throw const FormatException('Expected list');
  return value.map((dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const FormatException('Expected object');
    }
    return parse(item);
  }).toList();
}

void _unique(Iterable<String> ids) {
  final Set<String> seen = <String>{};
  if (ids.any((String id) => !seen.add(id))) {
    throw const FormatException('Duplicate identity');
  }
}
