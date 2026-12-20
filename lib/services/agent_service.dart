import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/app_repository.dart';
import '../data/seed_data.dart';
import '../l10n/app_localizations.dart';
import '../l10n/trip_insight_messages.dart';
import '../models/models.dart';
import 'ai_service.dart';
import 'trip_intelligence_service.dart';

/// 智能体回复中可以由用户一键执行的动作。
class AgentAction {
  const AgentAction.createTrip({
    required this.destinationId,
    this.days,
    this.compact = false,
  }) : kind = AgentActionKind.createTrip,
       tripId = null,
       template = null,
       comfortable = false,
       itinerary = null;

  const AgentAction.createGeneratedTrip({required this.itinerary})
    : kind = AgentActionKind.createGeneratedTrip,
      destinationId = null,
      tripId = null,
      days = null,
      compact = false,
      comfortable = false,
      template = null;

  const AgentAction.addPacking({required this.tripId, this.template})
    : kind = AgentActionKind.addPacking,
      destinationId = null,
      days = null,
      compact = false,
      comfortable = false,
      itinerary = null;

  const AgentAction.openTrip({required this.tripId})
    : kind = AgentActionKind.openTrip,
      destinationId = null,
      days = null,
      compact = false,
      template = null,
      comfortable = false,
      itinerary = null;

  const AgentAction.generatePreparation({required this.tripId})
    : kind = AgentActionKind.generatePreparation,
      destinationId = null,
      days = null,
      compact = false,
      template = null,
      comfortable = false,
      itinerary = null;

  const AgentAction.applyPace({required this.tripId, required this.comfortable})
    : kind = AgentActionKind.applyPace,
      destinationId = null,
      days = null,
      compact = false,
      template = null,
      itinerary = null;

  final AgentActionKind kind;
  final String? destinationId;
  final String? tripId;
  final int? days;
  final bool compact;
  final bool comfortable;
  final GeneratedItinerary? itinerary;

  /// 行李模板名(addPacking 时可用)。
  final String? template;
}

enum AgentActionKind {
  createTrip,
  addPacking,
  openTrip,
  generatePreparation,
  applyPace,
  createGeneratedTrip,
}

class AgentReply {
  const AgentReply({
    required this.text,
    required this.source,
    this.native = false,
    this.actions = const <AgentAction>[],
  });

  final String text;
  final String source;
  final bool native;
  final List<AgentAction> actions;
}

/// 跨平台智能体入口。
///
/// ohos 侧通过 MethodChannel 预检查并拉起小艺原生智能体。
/// [AiService] 连接已配置的模型服务,[AgentBrain] 提供本地降级与行程数据操作。
class AgentService {
  AgentService._();

  static final AgentService instance = AgentService._();

  static const MethodChannel _channel = MethodChannel('tripwise/agent');

  Future<bool> isNativeAdapterAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> launchAgent({String? prompt}) async {
    try {
      final dynamic result = await _channel.invokeMethod<dynamic>(
        'launchAgent',
        {'prompt': prompt ?? ''},
      );
      return result == true || (result is Map && result['handled'] == true);
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

/// 本地对话大脑:意图识别 + 基于目的地库的内容生成。
class AgentBrain {
  AgentBrain(this._repo, {AppLocalizations? l10n})
    : _l10n = l10n ?? lookupAppLocalizations(const Locale('zh', 'CN'));

  final AppRepository _repo;
  final AppLocalizations _l10n;

  AgentReply think(String input) {
    final String text = input.trim();
    if (text.isEmpty) {
      return AgentReply(
        text: _l10n.agentEmptyPromptReply,
        source: 'localAssistant',
      );
    }

    final Destination? dest = _matchDestination(text);
    final int? days = _parseDays(text);
    final bool compact = _isCompact(text);
    final bool relaxed = _isRelaxed(text);

    if (_containsAny(text.toLowerCase(), const [
      '行李',
      '清单',
      '带什么',
      '收拾',
      'packing',
      'pack',
      'luggage',
    ])) {
      return _packingReply(dest, text);
    }
    if (_containsAny(text.toLowerCase(), const [
      '天气',
      '季节',
      '什么时候去',
      '几月',
      'season',
      'best time',
      'when to visit',
      'weather',
    ])) {
      return _seasonReply(dest);
    }
    if (_containsAny(text.toLowerCase(), const [
      '推荐',
      '去哪',
      '哪里好',
      '目的地',
      'recommend',
      'suggest',
      'destination',
      'where to go',
    ])) {
      return _recommendReply(text);
    }
    final Trip? targetTrip = _matchTrip(text);
    if (targetTrip != null &&
        _containsAny(text.toLowerCase(), const [
          '冲突',
          '预算',
          '超支',
          '准备',
          '节奏',
          '舒适',
          '压缩',
          '安排',
          '风险',
          'conflict',
          'budget',
          'over budget',
          'preparation',
          'pace',
          'schedule',
          'itinerary',
        ])) {
      return _tripInsightReply(targetTrip, text);
    }
    if (dest != null) {
      return _planReply(dest, days, compact: compact, relaxed: relaxed);
    }
    return _helpReply();
  }

  AgentReply _planReply(
    Destination dest,
    int? days, {
    required bool compact,
    required bool relaxed,
  }) {
    final int dayCount = days ?? dest.suggestedDays;
    final bool useCompact = compact || relaxed;
    final String rhythmLabel = useCompact
        ? _l10n.agentActionComfortablePace
        : _l10n.agentActionCompactPace;
    final StringBuffer buffer = StringBuffer()
      ..writeln(_l10n.agentPlanIntro(dest.name, dayCount, rhythmLabel))
      ..writeln();
    final List<List<String>> plan = dest.dailyPlan;
    for (int day = 0; day < dayCount; day++) {
      List<String> spots = day < plan.length
          ? List<String>.of(plan[day])
          : <String>[_l10n.agentPlanFreeActivity, _l10n.agentPlanNearbyExplore];
      if (useCompact) {
        spots = spots.take(2).toList()..add(_l10n.agentPlanRelaxedWalk);
      }
      buffer.writeln(_l10n.agentPlanDay(day + 1, spots.join(' → ')));
    }
    buffer
      ..writeln()
      ..write(_l10n.agentPlanFooter(dest.name, dest.bestSeason));
    return AgentReply(
      text: buffer.toString(),
      source: 'localItineraryEngine',
      actions: <AgentAction>[
        AgentAction.createTrip(
          destinationId: dest.id,
          days: dayCount,
          compact: useCompact,
        ),
      ],
    );
  }

  AgentReply _packingReply(Destination? dest, String input) {
    final String template = _matchPackingTemplate(input);
    final Trip? nextTrip = dest == null ? _repo.nextUpcomingTrip : null;
    final String target =
        dest?.name ?? (nextTrip?.title ?? _l10n.agentUpcomingTripTarget);
    final String templateLabel = _packingTemplateLabel(template);
    final List<String> items =
        kPackingTemplates[template] ??
        kPackingTemplates[kDefaultPackingTemplate]!;
    final StringBuffer buffer = StringBuffer()
      ..writeln(_l10n.agentPackingIntro(templateLabel, target))
      ..writeln();
    for (int i = 0; i < items.length; i++) {
      buffer.writeln('${i + 1}. ${items[i]}');
    }
    buffer
      ..writeln()
      ..write(_l10n.agentPackingAlternatives);
    final List<AgentAction> actions = <AgentAction>[];
    if (nextTrip != null) {
      actions.add(
        AgentAction.addPacking(tripId: nextTrip.id, template: template),
      );
    }
    return AgentReply(
      text: buffer.toString(),
      source: 'localPackingEngine',
      actions: actions,
    );
  }

  AgentReply _seasonReply(Destination? dest) {
    if (dest == null) {
      final StringBuffer buffer = StringBuffer()
        ..writeln(_l10n.agentAskDestination);
      for (final Destination d in _repo.destinations) {
        buffer.writeln(
          '· ${_l10n.agentDestinationSeasonItem(d.name, d.bestSeason)}',
        );
      }
      return AgentReply(text: buffer.toString(), source: 'destinationCatalog');
    }
    return AgentReply(
      text:
          '${_l10n.agentSeasonReply(dest.name, dest.bestSeason)}\n'
          '${_l10n.agentSeasonBookingTip}',
      source: 'destinationCatalog',
      actions: <AgentAction>[AgentAction.createTrip(destinationId: dest.id)],
    );
  }

  AgentReply _recommendReply(String text) {
    final List<Destination> pool = List<Destination>.of(_repo.destinations);
    final String input = text.toLowerCase();
    final String season = input.contains('冬') || input.contains('winter')
        ? '冬'
        : input.contains('夏') || input.contains('summer')
        ? '夏'
        : input.contains('春') || input.contains('spring')
        ? '春'
        : input.contains('秋') ||
              input.contains('autumn') ||
              input.contains('fall')
        ? '秋'
        : '';
    final String seasonLabel = switch (season) {
      '冬' => _l10n.agentSeasonWinter,
      '夏' => _l10n.agentSeasonSummer,
      '春' => _l10n.agentSeasonSpring,
      '秋' => _l10n.agentSeasonAutumn,
      _ => '',
    };
    final List<Destination> picks = <Destination>[];
    for (final Destination d in pool) {
      if (picks.length >= 3) break;
      if (season.isEmpty || _seasonMatches(d.bestSeason, season)) {
        picks.add(d);
      }
    }
    final StringBuffer buffer = StringBuffer()
      ..writeln(
        season.isEmpty
            ? _l10n.agentRecommendationsRecent
            : _l10n.agentRecommendationsSeason(seasonLabel),
      );
    for (final Destination d in picks) {
      buffer.writeln(
        '· ${_l10n.agentDestinationTagItem(d.name, d.tags.take(3).join(' / '))}',
      );
    }
    buffer.write(_l10n.agentRecommendationsFooter);
    return AgentReply(text: buffer.toString(), source: 'destinationCatalog');
  }

  AgentReply _helpReply() {
    final String joiner = _l10n.localeName.startsWith('en') ? ', ' : '、';
    final StringBuffer buffer = StringBuffer()
      ..writeln(_l10n.agentHelpTitle)
      ..writeln(_l10n.agentHelpPlan(_l10n.agentPromptKyoto))
      ..writeln(_l10n.agentHelpPacking(_l10n.agentPromptDaliPacking))
      ..writeln(_l10n.agentHelpSeason(_l10n.agentPromptIcelandSeason))
      ..writeln(
        _l10n.agentHelpDestinations(_l10n.agentPromptAutumnDestinations),
      )
      ..writeln(_l10n.agentHelpTripReview)
      ..writeln()
      ..write(
        _l10n.agentHelpDestinationList(
          _repo.destinations.map((d) => d.name).join(joiner),
        ),
      );
    return AgentReply(text: buffer.toString(), source: 'localAssistant');
  }

  AgentReply _tripInsightReply(Trip trip, String input) {
    final List<TripInsight> insights = TripIntelligenceService.analyze(trip);
    final StringBuffer buffer = StringBuffer()
      ..writeln(_l10n.agentTripInsightIntro(trip.title))
      ..writeln();
    for (final TripInsight insight in insights) {
      final (String title, String detail) = localizeTripInsight(
        _l10n,
        trip,
        insight,
      );
      buffer.writeln('· $title: $detail');
    }
    final List<AgentAction> actions = <AgentAction>[];
    final String normalizedInput = input.toLowerCase();
    if (trip.milestones.isEmpty ||
        _containsAny(normalizedInput, const [
          '准备',
          'preparation',
          'checklist',
        ])) {
      actions.add(AgentAction.generatePreparation(tripId: trip.id));
    }
    if (_isRelaxed(input)) {
      actions.add(AgentAction.applyPace(tripId: trip.id, comfortable: true));
    } else if (_isCompact(input)) {
      actions.add(AgentAction.applyPace(tripId: trip.id, comfortable: false));
    }
    if (!actions.any(
      (AgentAction action) => action.kind == AgentActionKind.openTrip,
    )) {
      actions.add(AgentAction.openTrip(tripId: trip.id));
    }
    return AgentReply(
      text: buffer.toString().trim(),
      source: 'localTripAnalysis',
      actions: actions,
    );
  }

  bool _isCompact(String text) => _containsAny(text.toLowerCase(), const [
    '特种兵',
    '紧凑',
    '暴走',
    '多逛',
    '满档',
    'compact',
    'packed',
    'busy',
  ]);

  bool _isRelaxed(String text) => _containsAny(text.toLowerCase(), const [
    '舒适',
    '慢',
    '休闲',
    '轻松',
    '佛系',
    '躺',
    'relaxed',
    'comfortable',
    'easy',
  ]);

  String _matchPackingTemplate(String text) {
    for (final String name in kPackingTemplates.keys) {
      if (name == kDefaultPackingTemplate) continue;
      if (text.contains(name)) return name;
    }
    final String input = text.toLowerCase();
    if (_containsAny(input, const [
      '海边',
      '海岛',
      '潜水',
      '沙滩',
      'beach',
      'island',
      'snorkel',
    ])) {
      return '海岛';
    }
    if (_containsAny(input, const ['徒步', '登山', '爬山', 'hiking', 'hike'])) {
      return '徒步';
    }
    if (_containsAny(input, const ['滑雪', '雪', '冬', 'ski', 'winter'])) {
      return '冬季';
    }
    if (_containsAny(input, const ['城市漫步', 'city walk', 'urban walk'])) {
      return '城市漫步';
    }
    return kDefaultPackingTemplate;
  }

  String _packingTemplateLabel(String template) => switch (template) {
    '海岛' => _l10n.agentPackingTemplateIsland,
    '城市漫步' => _l10n.agentPackingTemplateCityWalk,
    '徒步' => _l10n.agentPackingTemplateHiking,
    '冬季' => _l10n.agentPackingTemplateWinter,
    _ => _l10n.agentPackingTemplateGeneral,
  };

  Destination? _matchDestination(String text) {
    for (final Destination d in _repo.destinations) {
      if (text.toLowerCase().contains(d.name.toLowerCase())) return d;
    }
    // “冰岛环岛”这类条目支持只打地区名。
    for (final Destination d in _repo.destinations) {
      final String shortName = d.name.replaceAll('环岛', '');
      if (shortName.isNotEmpty &&
          text.toLowerCase().contains(shortName.toLowerCase())) {
        return d;
      }
    }
    return null;
  }

  Trip? _matchTrip(String text) {
    for (final Trip trip in _repo.trips) {
      if (text.toLowerCase().contains(trip.title.toLowerCase()) ||
          text.toLowerCase().contains(trip.destination.toLowerCase())) {
        return trip;
      }
    }
    if (_containsAny(text.toLowerCase(), const [
      '我的行程',
      '当前行程',
      '下一次',
      '行程',
      '准备',
      '预算',
      '冲突',
      '节奏',
      'my trip',
      'current trip',
      'next trip',
      'trip',
      'preparation',
      'budget',
      'conflict',
      'pace',
      'schedule',
    ])) {
      return _repo.nextUpcomingTrip;
    }
    return null;
  }

  int? _parseDays(String text) {
    final RegExp arabic = RegExp(r'(\d+)\s*天');
    final RegExpMatch? m = arabic.firstMatch(text);
    if (m != null) {
      final int days = int.parse(m.group(1)!);
      if (days >= 1 && days <= 30) return days;
    }
    final RegExp englishDays = RegExp(r'(\d+)\s*days?', caseSensitive: false);
    final RegExpMatch? englishMatch = englishDays.firstMatch(text);
    if (englishMatch != null) {
      final int days = int.parse(englishMatch.group(1)!);
      if (days >= 1 && days <= 30) return days;
    }
    const Map<String, int> cn = <String, int>{
      '一': 1,
      '两': 2,
      '二': 2,
      '三': 3,
      '四': 4,
      '五': 5,
      '六': 6,
      '七': 7,
      '八': 8,
      '九': 9,
      '十': 10,
    };
    final RegExp chinese = RegExp(r'([一二两三四五六七八九十]+)天');
    final RegExpMatch? cm = chinese.firstMatch(text);
    if (cm != null) {
      final String word = cm.group(1)!;
      if (word.length == 1 && cn.containsKey(word)) return cn[word];
      if (word == '十一') return 11;
      if (word == '十二') return 12;
    }
    return null;
  }

  bool _seasonMatches(String bestSeason, String season) =>
      bestSeason.contains(season);

  bool _containsAny(String text, List<String> keys) => keys.any(text.contains);
}
