import 'package:flutter/services.dart';

import '../data/app_repository.dart';
import '../data/seed_data.dart';
import '../models/models.dart';
import 'trip_intelligence_service.dart';

/// 智能体回复中可以由用户一键执行的动作。
class AgentAction {
  const AgentAction.createTrip({
    required this.label,
    required this.destinationId,
    this.days,
    this.compact = false,
  }) : kind = AgentActionKind.createTrip,
       tripId = null,
       template = null,
       comfortable = false;

  const AgentAction.addPacking({
    required this.label,
    required this.tripId,
    this.template,
  }) : kind = AgentActionKind.addPacking,
       destinationId = null,
       days = null,
       compact = false,
       comfortable = false;

  const AgentAction.openTrip({required this.label, required this.tripId})
    : kind = AgentActionKind.openTrip,
      destinationId = null,
      days = null,
      compact = false,
      template = null,
      comfortable = false;

  const AgentAction.generatePreparation({
    required this.label,
    required this.tripId,
  }) : kind = AgentActionKind.generatePreparation,
       destinationId = null,
       days = null,
       compact = false,
       template = null,
       comfortable = false;

  const AgentAction.applyPace({
    required this.label,
    required this.tripId,
    required this.comfortable,
  }) : kind = AgentActionKind.applyPace,
       destinationId = null,
       days = null,
       compact = false,
       template = null;

  final AgentActionKind kind;
  final String label;
  final String? destinationId;
  final String? tripId;
  final int? days;
  final bool compact;
  final bool comfortable;

  /// 行李模板名(addPacking 时可用)。
  final String? template;
}

enum AgentActionKind {
  createTrip,
  addPacking,
  openTrip,
  generatePreparation,
  applyPace,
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
/// ohos 侧通过 MethodChannel 预检查并拉起小艺原生智能体;对话本身由
/// [AgentBrain] 基于本地目的地库完成行程规划、行李清单与建议问答,
/// 不依赖任何后端。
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
  AgentBrain(this._repo);

  final AppRepository _repo;

  AgentReply think(String input) {
    final String text = input.trim();
    if (text.isEmpty) {
      return const AgentReply(text: '告诉我目的地或天数,我来帮你安排。', source: '本地智能体');
    }

    final Destination? dest = _matchDestination(text);
    final int? days = _parseDays(text);
    final bool compact = _isCompact(text);
    final bool relaxed = _isRelaxed(text);

    if (_containsAny(text, const ['行李', '清单', '带什么', '收拾'])) {
      return _packingReply(dest, text);
    }
    if (_containsAny(text, const ['天气', '季节', '什么时候去', '几月'])) {
      return _seasonReply(dest);
    }
    if (_containsAny(text, const ['推荐', '去哪', '哪里好', '目的地'])) {
      return _recommendReply(text);
    }
    final Trip? targetTrip = _matchTrip(text);
    if (targetTrip != null &&
        _containsAny(text, const [
          '冲突',
          '预算',
          '超支',
          '准备',
          '节奏',
          '舒适',
          '压缩',
          '安排',
          '风险',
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
    final String rhythmLabel = useCompact ? '舒适慢逛' : '紧凑打卡';
    final StringBuffer buffer = StringBuffer()
      ..writeln('好嘞,给你排一版${dest.name}$dayCount日行程($rhythmLabel):')
      ..writeln();
    final List<List<String>> plan = dest.dailyPlan;
    for (int day = 0; day < dayCount; day++) {
      List<String> spots = day < plan.length
          ? List<String>.of(plan[day])
          : <String>['自由活动', '周边探索'];
      if (useCompact) {
        spots = spots.take(2).toList()..add('自由活动 · 随心逛');
      }
      buffer.writeln('第${day + 1}天:${spots.join(' → ')}');
    }
    buffer
      ..writeln()
      ..write('${dest.name}适合${dest.bestSeason}出行,点下方按钮即可把行程存入“我的行程”。');
    return AgentReply(
      text: buffer.toString(),
      source: '本地行程引擎',
      actions: <AgentAction>[
        AgentAction.createTrip(
          label: '生成${dest.name}$dayCount日行程($rhythmLabel)',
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
        dest?.name ?? (nextTrip != null ? '「${nextTrip.title}」' : '下一次旅行');
    final List<String> items =
        kPackingTemplates[template] ??
        kPackingTemplates[kDefaultPackingTemplate]!;
    final StringBuffer buffer = StringBuffer()
      ..writeln('给你一份“$template”行李清单(按 $target 准备):')
      ..writeln();
    for (int i = 0; i < items.length; i++) {
      buffer.writeln('${i + 1}. ${items[i]}');
    }
    buffer
      ..writeln()
      ..write('想要别的组合,直接说“海岛清单”“徒步清单”“冬季清单”。');
    final List<AgentAction> actions = <AgentAction>[];
    if (nextTrip != null) {
      actions.add(
        AgentAction.addPacking(
          label: '把“$template”清单填入「${nextTrip.title}」',
          tripId: nextTrip.id,
          template: template,
        ),
      );
    }
    return AgentReply(
      text: buffer.toString(),
      source: '本地清单引擎',
      actions: actions,
    );
  }

  AgentReply _seasonReply(Destination? dest) {
    if (dest == null) {
      final StringBuffer buffer = StringBuffer()..writeln('想查哪个目的地?我这有:');
      for (final Destination d in _repo.destinations) {
        buffer.writeln('· ${d.name}(${d.bestSeason})');
      }
      return AgentReply(text: buffer.toString(), source: '目的地库');
    }
    return AgentReply(
      text:
          '${dest.name}的最佳出行时间是${dest.bestSeason}。'
          '高峰期住宿建议提前 1-2 个月预订,价格也更友好。',
      source: '目的地库',
      actions: <AgentAction>[
        AgentAction.createTrip(
          label: '按最佳季节生成${dest.name}行程',
          destinationId: dest.id,
        ),
      ],
    );
  }

  AgentReply _recommendReply(String text) {
    final List<Destination> pool = List<Destination>.of(_repo.destinations);
    final String season = text.contains('冬')
        ? '冬'
        : text.contains('夏')
        ? '夏'
        : text.contains('春')
        ? '春'
        : text.contains('秋')
        ? '秋'
        : '';
    final List<Destination> picks = <Destination>[];
    for (final Destination d in pool) {
      if (picks.length >= 3) break;
      if (season.isEmpty || _seasonMatches(d.bestSeason, season)) {
        picks.add(d);
      }
    }
    final StringBuffer buffer = StringBuffer()
      ..writeln(season.isEmpty ? '这三个方向最近很合适:' : '$season季推荐这三个:');
    for (final Destination d in picks) {
      buffer.writeln('· ${d.name} — ${d.tags.take(3).join(' / ')}');
    }
    buffer.write('想细看哪个,直接说名字,我来排行程。');
    return AgentReply(text: buffer.toString(), source: '目的地库');
  }

  AgentReply _helpReply() {
    final StringBuffer buffer = StringBuffer()
      ..writeln('我可以帮你:')
      ..writeln('· 规划行程 — 比如“规划京都4天”,还能说“舒适一点”或“特种兵节奏”')
      ..writeln('· 行李清单 — 比如“海岛清单”“大理5天要带什么”')
      ..writeln('· 出行季节 — 比如“几月去冰岛好”')
      ..writeln('· 找目的地 — 比如“推荐适合秋天的地方”')
      ..writeln('· 检查行程 — 比如“检查我的行程冲突”或“给我舒适节奏”')
      ..writeln()
      ..write('目前我的目的地库有:${_repo.destinations.map((d) => d.name).join('、')}。');
    return AgentReply(text: buffer.toString(), source: '本地智能体');
  }

  AgentReply _tripInsightReply(Trip trip, String input) {
    final List<TripInsight> insights = TripIntelligenceService.analyze(trip);
    final StringBuffer buffer = StringBuffer()
      ..writeln('我检查了「${trip.title}」的本地数据:')
      ..writeln();
    for (final TripInsight insight in insights) {
      buffer.writeln('· ${insight.title}: ${insight.detail}');
    }
    final List<AgentAction> actions = <AgentAction>[];
    if (trip.milestones.isEmpty || input.contains('准备')) {
      actions.add(
        AgentAction.generatePreparation(
          label: '生成出发准备清单',
          tripId: trip.id,
        ),
      );
    }
    if (_containsAny(input, const ['舒适', '慢', '轻松'])) {
      actions.add(
        AgentAction.applyPace(
          label: '按舒适节奏重新分配活动',
          tripId: trip.id,
          comfortable: true,
        ),
      );
    } else if (_containsAny(input, const ['压缩', '紧凑', '特种兵'])) {
      actions.add(
        AgentAction.applyPace(
          label: '按紧凑节奏重新分配活动',
          tripId: trip.id,
          comfortable: false,
        ),
      );
    }
    if (!actions.any(
      (AgentAction action) => action.kind == AgentActionKind.openTrip,
    )) {
      actions.add(AgentAction.openTrip(label: '打开行程详情', tripId: trip.id));
    }
    return AgentReply(
      text: buffer.toString().trim(),
      source: '本地行程分析',
      actions: actions,
    );
  }

  bool _isCompact(String text) =>
      _containsAny(text, const ['特种兵', '紧凑', '暴走', '多逛', '满档']);

  bool _isRelaxed(String text) =>
      _containsAny(text, const ['舒适', '慢', '休闲', '轻松', '佛系', '躺']);

  String _matchPackingTemplate(String text) {
    for (final String name in kPackingTemplates.keys) {
      if (name == kDefaultPackingTemplate) continue;
      if (text.contains(name)) return name;
    }
    if (_containsAny(text, const ['海边', '海岛', '潜水', '沙滩'])) return '海岛';
    if (_containsAny(text, const ['徒步', '登山', '爬山'])) return '徒步';
    if (_containsAny(text, const ['滑雪', '雪', '冬'])) return '冬季';
    return kDefaultPackingTemplate;
  }

  Destination? _matchDestination(String text) {
    for (final Destination d in _repo.destinations) {
      if (text.contains(d.name)) return d;
    }
    // “冰岛环岛”这类条目支持只打地区名。
    for (final Destination d in _repo.destinations) {
      final String shortName = d.name.replaceAll('环岛', '');
      if (shortName.isNotEmpty && text.contains(shortName)) return d;
    }
    return null;
  }

  Trip? _matchTrip(String text) {
    for (final Trip trip in _repo.trips) {
      if (text.contains(trip.title) || text.contains(trip.destination)) {
        return trip;
      }
    }
    if (_containsAny(text, const [
      '我的行程',
      '当前行程',
      '下一次',
      '行程',
      '准备',
      '预算',
      '冲突',
      '节奏',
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
