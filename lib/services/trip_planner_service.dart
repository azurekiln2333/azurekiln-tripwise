import '../l10n/app_localizations.dart';
import '../models/models.dart';
import 'transport_schedule_service.dart';

enum CalendarEntryKind { trip, activity, booking }

class CalendarEntry {
  const CalendarEntry({
    required this.tripId,
    required this.date,
    required this.title,
    required this.kind,
    this.subtitle,
  });

  final String tripId;
  final DateTime date;
  final String title;
  final CalendarEntryKind kind;
  final String? subtitle;
}

class TripConflict {
  const TripConflict({
    required this.dayIndex,
    required this.first,
    required this.second,
  });

  final int dayIndex;
  final Activity first;
  final Activity second;

  String get message => '“${first.title}”与“${second.title}”时间重叠';
}

/// 规划层的纯计算逻辑,不持有仓库也不修改行程。
class TripPlannerService {
  const TripPlannerService._();

  static List<CalendarEntry> entriesOnDate(
    Iterable<Trip> trips,
    DateTime date, {
    required AppLocalizations l10n,
  }) {
    final DateTime target = date.withoutTime();
    final List<CalendarEntry> entries = <CalendarEntry>[];
    for (final Trip trip in trips) {
      for (int day = 0; day < trip.dayCount; day++) {
        final DateTime tripDate = trip.startDate
            .add(Duration(days: day))
            .withoutTime();
        if (tripDate == target) {
          entries.add(
            CalendarEntry(
              tripId: trip.id,
              date: tripDate,
              title: trip.title,
              kind: CalendarEntryKind.trip,
              subtitle: trip.destination,
            ),
          );
          for (final Activity activity
              in TransportScheduleService.activitiesForDay(trip, day)) {
            entries.add(
              CalendarEntry(
                tripId: trip.id,
                date: tripDate,
                title: activity.title,
                kind: CalendarEntryKind.activity,
                subtitle: activity.type == ActivityType.transport
                    ? TransportScheduleService.formatForDay(
                        trip,
                        activity,
                        day,
                        l10n: l10n,
                      )
                    : activity.time,
              ),
            );
          }
        }
      }
      for (final Booking booking in trip.bookings) {
        final DateTime? start = booking.start;
        if (start != null && start.withoutTime() == target) {
          entries.add(
            CalendarEntry(
              tripId: trip.id,
              date: target,
              title: booking.title,
              kind: CalendarEntryKind.booking,
              subtitle: '预订',
            ),
          );
        }
      }
    }
    return entries;
  }

  static List<TripConflict> conflictsForDay(Trip trip, int dayIndex) {
    final List<Activity> timed =
        trip
            .activitiesOf(dayIndex)
            .where((Activity activity) => _minutes(activity.time) != null)
            .toList()
          ..sort((Activity a, Activity b) {
            return _minutes(a.time)!.compareTo(_minutes(b.time)!);
          });
    final List<TripConflict> conflicts = <TripConflict>[];
    for (int index = 1; index < timed.length; index++) {
      final Activity previous = timed[index - 1];
      final Activity current = timed[index];
      if (_minutes(current.time)! < _minutes(previous.time)! + 60) {
        conflicts.add(
          TripConflict(dayIndex: dayIndex, first: previous, second: current),
        );
      }
    }
    return conflicts;
  }

  static List<TripConflict> conflictsForTrip(Trip trip) {
    return <TripConflict>[
      for (int day = 0; day < trip.dayCount; day++)
        ...conflictsForDay(trip, day),
    ];
  }

  static int? _minutes(String? value) {
    if (value == null) return null;
    final RegExpMatch? match = RegExp(
      r'^(\d{1,2}):(\d{2})$',
    ).firstMatch(value.trim());
    if (match == null) return null;
    final int hour = int.parse(match.group(1)!);
    final int minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return hour * 60 + minute;
  }
}
