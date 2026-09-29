import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../services/ticket_calendar_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';

class TicketReservationsTab extends StatefulWidget {
  const TicketReservationsTab({required this.tripId, super.key});

  final String tripId;

  @override
  State<TicketReservationsTab> createState() => _TicketReservationsTabState();
}

class _TicketReservationsTabState extends State<TicketReservationsTab> {
  String? _busyActivityId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Trip? trip = AppScope.of(context).tripById(widget.tripId);
    if (trip == null) {
      return EmptyState(
        icon: Icons.confirmation_number_outlined,
        title: l10n.tripDetailMissingTitle,
        message: l10n.tripDetailMissingMessage,
      );
    }

    final List<_ReservationVisit> visits = _reservationVisits(
      trip,
      AppScope.of(context),
    );
    if (visits.isEmpty) {
      return EmptyState(
        icon: Icons.event_available_outlined,
        title: l10n.tripReservationsEmptyTitle,
        message: l10n.tripReservationsEmptyMessage,
      );
    }

    final MaterialLocalizations material = MaterialLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: visits.length,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final _ReservationVisit visit = visits[index];
        final bool isBusy = _busyActivityId == visit.activity.id;
        final String visitDate = material.formatMediumDate(visit.visitDate);
        final String reservationDate = material.formatMediumDate(
          visit.reservationDate,
        );
        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.placeName,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.tripReservationsDay(
                    visit.activity.dayIndex + 1,
                    visitDate,
                  ),
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(l10n.tripReservationsDeadline(reservationDate)),
                const SizedBox(height: 2),
                Text(
                  l10n.tripReservationsAdvanceNotice(
                    visit.ticketInfo.reservationAdvanceDays,
                  ),
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    onPressed: isBusy
                        ? null
                        : () => _addCalendarReminder(trip, visit, visitDate),
                    icon: isBusy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.event_outlined),
                    label: Text(l10n.tripReservationsAddToCalendar),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _addCalendarReminder(
    Trip trip,
    _ReservationVisit visit,
    String formattedVisitDate,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime start = visit.reservationDate;
    final DateTime end = start.add(const Duration(days: 1));
    setState(() => _busyActivityId = visit.activity.id);
    try {
      final TicketCalendarResult result = await TicketCalendarService.instance
          .addTicketReminder(
            title: l10n.tripReservationsCalendarEventTitle(visit.placeName),
            description: l10n.tripReservationsCalendarEventDescription(
              visit.placeName,
              formattedVisitDate,
              visit.ticketInfo.reservationAdvanceDays,
            ),
            location: visit.address ?? trip.destination,
            startTimeMs: start.millisecondsSinceEpoch,
            endTimeMs: end.millisecondsSinceEpoch,
            isAllDay: true,
            reminderMinutes: const <int>[0],
          );
      if (!mounted) return;
      final String message = switch (result.status) {
        TicketCalendarStatus.saved => l10n.tripReservationsCalendarSaved,
        TicketCalendarStatus.cancelled =>
          l10n.tripReservationsCalendarCancelled,
        TicketCalendarStatus.unsupported =>
          l10n.tripReservationsCalendarUnsupported,
        TicketCalendarStatus.invalidArgument =>
          l10n.tripReservationsCalendarInvalid,
        TicketCalendarStatus.permissionDenied =>
          l10n.tripReservationsCalendarPermissionDenied,
        TicketCalendarStatus.failed => l10n.tripReservationsCalendarError,
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.tripReservationsCalendarError)),
        );
    } finally {
      if (mounted) setState(() => _busyActivityId = null);
    }
  }
}

List<_ReservationVisit> _reservationVisits(Trip trip, AppRepository repo) {
  final DateTime firstDay = DateTime(
    trip.startDate.year,
    trip.startDate.month,
    trip.startDate.day,
  );
  final List<_ReservationVisit> visits = <_ReservationVisit>[];
  for (int dayIndex = 0; dayIndex < trip.dayCount; dayIndex++) {
    final DateTime visitDate = firstDay.add(Duration(days: dayIndex));
    for (final Activity activity in trip.activitiesOf(dayIndex)) {
      final TripPlace? place = repo.placeFor(activity);
      final TicketInfo? ticketInfo = place?.ticketInfo ?? activity.ticketInfo;
      if ((place?.type ?? activity.type) != ActivityType.sightseeing ||
          ticketInfo?.reservationRequired != true) {
        continue;
      }
      final int advanceDays = ticketInfo!.reservationAdvanceDays;
      final DateTime reservationDate = visitDate.subtract(
        Duration(days: advanceDays),
      );
      visits.add(
        _ReservationVisit(
          activity: activity,
          ticketInfo: ticketInfo,
          placeName: place?.name ?? activity.title,
          address: place?.address ?? activity.address,
          visitDate: visitDate,
          reservationDate: reservationDate,
        ),
      );
    }
  }
  return visits;
}

class _ReservationVisit {
  const _ReservationVisit({
    required this.activity,
    required this.ticketInfo,
    required this.placeName,
    required this.address,
    required this.visitDate,
    required this.reservationDate,
  });

  final Activity activity;
  final TicketInfo ticketInfo;
  final String placeName;
  final String? address;
  final DateTime visitDate;
  final DateTime reservationDate;
}
