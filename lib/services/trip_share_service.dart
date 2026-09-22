import 'dart:convert';

import '../models/models.dart';

/// 行程复盘统计,所有数字均由本地行程数据计算,不依赖外部服务。
class TripStatistics {
  const TripStatistics({
    required this.days,
    required this.activityCount,
    required this.completedActivityCount,
    required this.todoCount,
    required this.completedTodoCount,
    required this.packingCount,
    required this.packedCount,
    required this.bookingCount,
    required this.journalCount,
    required this.mediaCount,
    required this.memberCount,
    required this.spentByCurrency,
    required this.budget,
  });

  final int days;
  final int activityCount;
  final int completedActivityCount;
  final int todoCount;
  final int completedTodoCount;
  final int packingCount;
  final int packedCount;
  final int bookingCount;
  final int journalCount;
  final int mediaCount;
  final int memberCount;
  final Map<String, double> spentByCurrency;
  final double? budget;

  double get activityCompletion => _ratio(completedActivityCount, activityCount);
  double get todoCompletion => _ratio(completedTodoCount, todoCount);
  double get packingCompletion => _ratio(packedCount, packingCount);

  Map<String, dynamic> toJson() => {
    'days': days,
    'activityCount': activityCount,
    'completedActivityCount': completedActivityCount,
    'todoCount': todoCount,
    'completedTodoCount': completedTodoCount,
    'packingCount': packingCount,
    'packedCount': packedCount,
    'bookingCount': bookingCount,
    'journalCount': journalCount,
    'mediaCount': mediaCount,
    'memberCount': memberCount,
    'spentByCurrency': spentByCurrency,
    'budget': budget,
  };

  static TripStatistics fromTrip(Trip trip) {
    final Map<String, double> spent = <String, double>{};
    for (final Expense expense in trip.expenses) {
      final String currency = expense.currency.trim().toUpperCase();
      spent[currency] = (spent[currency] ?? 0) + expense.amount;
    }
    return TripStatistics(
      days: trip.dayCount,
      activityCount: trip.activities.length,
      completedActivityCount: trip.activities.where((a) => a.done).length,
      todoCount: trip.todos.length,
      completedTodoCount: trip.todos.where((todo) => todo.done).length,
      packingCount: trip.packing.length,
      packedCount: trip.packing.where((item) => item.done).length,
      bookingCount: trip.bookings.length,
      journalCount: trip.journal.length,
      mediaCount: trip.media.length,
      memberCount: trip.members.length,
      spentByCurrency: Map<String, double>.unmodifiable(spent),
      budget: trip.budget,
    );
  }

  static double _ratio(int done, int total) => total == 0 ? 0 : done / total;
}

/// 可分享的单行程结构化包。默认不包含敏感资料,但保留明确的省略标记。
class TripShareBundle {
  TripShareBundle({
    required this.trip,
    required this.statistics,
    required this.exportedAt,
    required this.includesSensitive,
  });

  final Trip trip;
  final TripStatistics statistics;
  final DateTime exportedAt;
  final bool includesSensitive;

  Map<String, dynamic> toJson() => {
    'format': 'tripwise-trip-share',
    'version': 1,
    'exportedAt': exportedAt.toIso8601String(),
    'includesSensitive': includesSensitive,
    'sensitiveDataOmitted': !includesSensitive,
    'trip': trip.toJson(),
    'statistics': statistics.toJson(),
  };

  String encode({bool pretty = true}) => pretty
      ? const JsonEncoder.withIndent('  ').convert(toJson())
      : jsonEncode(toJson());

  factory TripShareBundle.fromJson(Map<String, dynamic> json) {
    if (json['format'] != 'tripwise-trip-share' || json['version'] != 1) {
      throw const FormatException('不是受支持的行程分享包');
    }
    final dynamic rawTrip = json['trip'];
    if (rawTrip is! Map<String, dynamic>) {
      throw const FormatException('分享包缺少行程数据');
    }
    final dynamic exportedAt = json['exportedAt'];
    return TripShareBundle(
      trip: Trip.fromJson(rawTrip),
      statistics: TripStatistics.fromTrip(Trip.fromJson(rawTrip)),
      exportedAt: exportedAt is String
          ? DateTime.parse(exportedAt)
          : DateTime.now(),
      includesSensitive: json['includesSensitive'] as bool? ?? false,
    );
  }
}

/// 行程分享与回忆报告生成器。
class TripShareService {
  const TripShareService._();

  static TripStatistics statistics(Trip trip) => TripStatistics.fromTrip(trip);

  static String shortText(Trip trip) {
    final TripStatistics report = statistics(trip);
    final String spent = _money(report.spentByCurrency);
    return '【${trip.title}】${trip.destination} · ${report.days}天\n'
        '${tripDate(trip)} · ${report.activityCount}项安排 · 日记${report.journalCount}篇'
        '${spent.isEmpty ? '' : ' · 花费$spent'}';
  }

  static String fullText(Trip trip) {
    final TripStatistics report = statistics(trip);
    final StringBuffer text = StringBuffer()
      ..writeln('【${trip.title}】')
      ..writeln('目的地：${trip.destination}')
      ..writeln('日期：${tripDate(trip)} · 共${report.days}天');
    if (trip.members.isNotEmpty) text.writeln('同行人：${trip.members.join('、')}');
    if (trip.note.trim().isNotEmpty) text.writeln('备注：${trip.note.trim()}');
    text
      ..writeln()
      ..writeln('旅程统计：')
      ..writeln('活动 ${report.completedActivityCount}/${report.activityCount} 完成')
      ..writeln('待办 ${report.completedTodoCount}/${report.todoCount} 完成')
      ..writeln('行李 ${report.packedCount}/${report.packingCount} 已准备')
      ..writeln('预订 ${report.bookingCount} 项 · 日记 ${report.journalCount} 篇 · 回忆 ${report.mediaCount} 条');
    if (report.spentByCurrency.isNotEmpty) {
      text.writeln('花费：${_money(report.spentByCurrency)}');
    }
    text.writeln();
    for (int day = 0; day < trip.dayCount; day++) {
      final DateTime date = trip.startDate.add(Duration(days: day));
      text.writeln('第${day + 1}天 ${_date(date)}');
      final List<Activity> activities = trip.activitiesOf(day);
      if (activities.isEmpty) {
        text.writeln('  · 暂无安排');
      } else {
        for (final Activity activity in activities) {
          final String time = activity.time == null ? '' : '${activity.time} · ';
          text.writeln('  · $time${activity.title}');
        }
      }
      for (final JournalEntry entry in trip.journal.where((j) => j.dayIndex == day)) {
        text.writeln('  记忆 · ${entry.title ?? '随手记'}：${entry.text}');
      }
      for (final MediaReference media in trip.media.where((m) => m.dayIndex == day)) {
        text.writeln('  媒体 · ${media.caption ?? media.uri}');
      }
    }
    return text.toString().trim();
  }

  static String encodeBundle(
    Trip trip, {
    bool includeSensitive = false,
    bool pretty = true,
  }) {
    final Trip exported = Trip.fromJson(trip.toJson());
    if (!includeSensitive) {
      exported
        ..documents.clear()
        ..emergencyContacts.clear();
    }
    return TripShareBundle(
      trip: exported,
      statistics: statistics(exported),
      exportedAt: DateTime.now(),
      includesSensitive: includeSensitive,
    ).encode(pretty: pretty);
  }

  static TripShareBundle decodeBundle(String content) {
    final dynamic decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('分享包不是有效的 JSON 对象');
    }
    return TripShareBundle.fromJson(decoded);
  }

  static String tripDate(Trip trip) => '${_date(trip.startDate)} - ${_date(trip.endDate)}';

  static String _date(DateTime date) => '${date.year}/${date.month}/${date.day}';

  static String _money(Map<String, double> values) => values.entries
      .map((entry) => '${entry.key} ${entry.value.toStringAsFixed(2)}')
      .join('、');
}
