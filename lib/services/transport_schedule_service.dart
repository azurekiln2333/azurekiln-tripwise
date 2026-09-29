import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';

class TransportScheduleService {
  static List<Activity> activitiesForDay(
    Trip trip,
    int dayIndex, {
    bool includeOwned = false,
  }) {
    if (dayIndex < 0 || dayIndex >= trip.dayCount) return <Activity>[];
    final List<Activity> applicable = trip.activities
        .where(
          (Activity activity) =>
              _occursOnDay(trip, activity, dayIndex) ||
              (includeOwned && activity.dayIndex == dayIndex),
        )
        .toList();
    final Map<String, int> positions = <String, int>{};
    final List<String> order =
        trip.dayActivityOrder[dayIndex] ?? const <String>[];
    for (int index = 0; index < order.length; index++) {
      positions.putIfAbsent(order[index], () => index);
    }
    final List<MapEntry<int, Activity>> indexed =
        applicable.asMap().entries.toList()..sort((
          MapEntry<int, Activity> first,
          MapEntry<int, Activity> second,
        ) {
          final int firstPosition = positions[first.value.id] ?? order.length;
          final int secondPosition = positions[second.value.id] ?? order.length;
          final int comparison = firstPosition.compareTo(secondPosition);
          return comparison == 0 ? first.key.compareTo(second.key) : comparison;
        });
    return indexed.map((MapEntry<int, Activity> entry) => entry.value).toList();
  }

  static bool _occursOnDay(Trip trip, Activity activity, int dayIndex) {
    if (activity.type != ActivityType.transport) {
      return activity.dayIndex == dayIndex;
    }
    final DateTime departure = departureDate(trip, activity);
    final DateTime arrival = arrivalDate(trip, activity);
    if (arrival.isBefore(departure)) return activity.dayIndex == dayIndex;
    final DateTime date = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day + dayIndex,
    );
    return !date.isBefore(departure) && !date.isAfter(arrival);
  }

  static String formatForDay(
    Trip trip,
    Activity activity,
    int dayIndex, {
    required AppLocalizations l10n,
  }) {
    if (dayIndex < 0 ||
        dayIndex >= trip.dayCount ||
        !_occursOnDay(trip, activity, dayIndex)) {
      return '';
    }
    if (activity.type != ActivityType.transport) {
      return activity.time?.trim() ?? '';
    }
    final DateTime departure = departureDate(trip, activity);
    final DateTime arrival = arrivalDate(trip, activity);
    if (!arrival.isAfter(departure)) {
      final String timing = format(trip, activity, locale: l10n.localeName);
      return timing.isEmpty ? activity.time?.trim() ?? '' : timing;
    }
    final DateTime date = DateTime(
      trip.startDate.year,
      trip.startDate.month,
      trip.startDate.day + dayIndex,
    );
    if (date == departure) {
      return l10n.tripDetailDepartureTime(
        endpoint(trip, activity, departure: true, locale: l10n.localeName),
      );
    }
    if (date == arrival) {
      return l10n.tripDetailArrivalTime(
        endpoint(trip, activity, departure: false, locale: l10n.localeName),
      );
    }
    return l10n.routeTransportInProgress;
  }

  static DateTime activityDate(Trip trip, Activity activity) => DateTime(
    trip.startDate.year,
    trip.startDate.month,
    trip.startDate.day + activity.dayIndex,
  );

  static DateTime departureDate(Trip trip, Activity activity) =>
      (activity.departureDate ?? activityDate(trip, activity)).withoutTime();

  static DateTime arrivalDate(Trip trip, Activity activity) =>
      (activity.arrivalDate ?? activityDate(trip, activity)).withoutTime();

  static DateTime? dateTime(DateTime date, String? clock) {
    final RegExpMatch? match = RegExp(
      r'^(\d{1,2}):(\d{2})$',
    ).firstMatch(clock?.trim() ?? '');
    if (match == null) return null;
    final int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static String endpoint(
    Trip trip,
    Activity activity, {
    required bool departure,
    required String locale,
  }) {
    final String clock =
        (departure ? activity.departureTime : activity.arrivalTime)?.trim() ??
        '';
    final DateTime date = departure
        ? departureDate(trip, activity)
        : arrivalDate(trip, activity);
    final bool showDate =
        departureDate(trip, activity) != arrivalDate(trip, activity) ||
        date != activityDate(trip, activity);
    return [
      if (showDate) DateFormat.yMd(locale).format(date),
      if (clock.isNotEmpty) clock,
    ].join(' ');
  }

  static String format(
    Trip trip,
    Activity activity, {
    required String locale,
  }) => [
    endpoint(trip, activity, departure: true, locale: locale),
    endpoint(trip, activity, departure: false, locale: locale),
  ].where((String value) => value.isNotEmpty).join(' - ');
}
