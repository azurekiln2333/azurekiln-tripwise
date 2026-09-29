import 'dart:convert';

import 'package:intl/intl.dart' as intl;

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import 'transport_schedule_service.dart';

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

  double get activityCompletion =>
      _ratio(completedActivityCount, activityCount);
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
    this.places = const <TripPlace>[],
  });

  final Trip trip;
  final TripStatistics statistics;
  final DateTime exportedAt;
  final bool includesSensitive;
  final List<TripPlace> places;

  Map<String, dynamic> toJson() => {
    'format': 'tripwise-trip-share',
    'version': 1,
    'exportedAt': exportedAt.toIso8601String(),
    'includesSensitive': includesSensitive,
    'sensitiveDataOmitted': !includesSensitive,
    'trip': trip.toJson(),
    'places': places.map((TripPlace place) => place.toJson()).toList(),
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
    final Trip trip = Trip.fromJson(rawTrip);
    return TripShareBundle(
      trip: trip,
      statistics: TripStatistics.fromTrip(trip),
      places: (json['places'] as List<dynamic>? ?? <dynamic>[])
          .map(
            (dynamic value) =>
                TripPlace.fromJson(value as Map<String, dynamic>),
          )
          .toList(),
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

  static String shortText(Trip trip, AppLocalizations l10n) {
    final TripStatistics report = statistics(trip);
    final String spent = _money(report.spentByCurrency, l10n);
    return l10n.tripShareShortSummary(
      trip.title,
      trip.destination,
      report.days,
      tripDate(trip, localeName: l10n.localeName),
      report.activityCount,
      report.journalCount,
      spent.isEmpty ? '' : l10n.tripShareSpent(spent),
    );
  }

  static String fullText(Trip trip, AppLocalizations l10n) {
    final TripStatistics report = statistics(trip);
    final StringBuffer text = StringBuffer()
      ..writeln(l10n.commonShareTripTitle(trip.title))
      ..writeln(l10n.commonShareDestination(trip.destination))
      ..writeln(
        l10n.commonShareDates(tripDate(trip, localeName: l10n.localeName)),
      );
    if (trip.members.isNotEmpty) {
      final String separator = l10n.localeName.startsWith('zh') ? '、' : ', ';
      text.writeln(l10n.commonShareMembers(trip.members.join(separator)));
    }
    if (trip.note.trim().isNotEmpty) {
      text.writeln(l10n.commonShareNote(trip.note.trim()));
    }
    text
      ..writeln()
      ..writeln(l10n.tripShareStatisticsHeading)
      ..writeln(
        l10n.tripShareActivityProgress(
          report.completedActivityCount,
          report.activityCount,
        ),
      )
      ..writeln(
        l10n.tripShareTodoProgress(report.completedTodoCount, report.todoCount),
      )
      ..writeln(
        l10n.tripSharePackingProgress(report.packedCount, report.packingCount),
      )
      ..writeln(
        l10n.tripShareBookingJournalMedia(
          report.bookingCount,
          report.journalCount,
          report.mediaCount,
        ),
      );
    if (report.spentByCurrency.isNotEmpty) {
      text.writeln(l10n.tripShareExpense(_money(report.spentByCurrency, l10n)));
    }
    text.writeln();
    for (int day = 0; day < trip.dayCount; day++) {
      final DateTime date = trip.startDate.add(Duration(days: day));
      text.writeln(
        l10n.commonShareDay(
          day + 1,
          intl.DateFormat.yMd(l10n.localeName).format(date),
        ),
      );
      final List<Activity> activities =
          TransportScheduleService.activitiesForDay(trip, day);
      if (activities.isEmpty) {
        text.writeln('  · ${l10n.tripShareNoActivities}');
      } else {
        for (final Activity activity in activities) {
          final String transportTime = activity.type == ActivityType.transport
              ? TransportScheduleService.formatForDay(
                  trip,
                  activity,
                  day,
                  l10n: l10n,
                )
              : '';
          final String schedule = transportTime.isEmpty
              ? activity.time ?? ''
              : transportTime;
          final String time = schedule.isEmpty ? '' : '$schedule · ';
          text.writeln('  · $time${activity.title}');
        }
      }
      for (final JournalEntry entry in trip.journal.where(
        (j) => j.dayIndex == day,
      )) {
        text.writeln(
          '  ${l10n.tripShareJournalEntry(entry.title ?? l10n.tripShareQuickNote, entry.text)}',
        );
      }
      for (final MediaReference media in trip.media.where(
        (m) => m.dayIndex == day,
      )) {
        text.writeln(
          '  ${l10n.tripShareMediaEntry(media.caption ?? media.uri)}',
        );
      }
    }
    return text.toString().trim();
  }

  static String encodeBundle(
    Trip trip, {
    List<TripPlace> places = const <TripPlace>[],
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
      places: places.map((TripPlace place) => place.copy()).toList(),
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

  static String tripDate(Trip trip, {String localeName = 'zh_CN'}) {
    final intl.DateFormat dateFormat = intl.DateFormat.yMd(localeName);
    return '${dateFormat.format(trip.startDate)} - '
        '${dateFormat.format(trip.endDate)}';
  }

  static String _money(Map<String, double> values, AppLocalizations l10n) {
    final List<String> amounts = values.entries.map((entry) {
      return intl.NumberFormat.currency(
        locale: l10n.localeName,
        name: entry.key,
      ).format(entry.value);
    }).toList();
    return amounts.join(l10n.localeName.startsWith('zh') ? '、' : ', ');
  }
}
