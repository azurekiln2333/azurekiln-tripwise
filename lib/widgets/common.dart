import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/transport_schedule_service.dart';

/// 页面通用小组件与日期/文案工具。

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: colors.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({required this.value, required this.label, super.key});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      color: colors.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: colors.onSecondaryContainer),
      ),
    );
  }
}

String tripDateRange(Trip trip, {String? localeName}) {
  final DateTime s = trip.startDate;
  final DateTime e = trip.endDate;
  final intl.DateFormat dateFormat = intl.DateFormat.yMd(localeName);
  return '${dateFormat.format(s)} - ${dateFormat.format(e)}';
}

String countdownLabel(Trip trip, AppLocalizations l10n) {
  switch (trip.status) {
    case TripStatus.ongoing:
      return l10n.commonTripOngoing;
    case TripStatus.ended:
      return l10n.commonTripEnded;
    case TripStatus.upcoming:
      break;
  }
  final int days = trip.daysUntilStart;
  if (days == 0) return l10n.commonTripLeavesToday;
  if (days == 1) return l10n.commonTripLeavesTomorrow;
  return l10n.commonTripLeavesInDays(days);
}

String tripShareText(Trip trip, AppLocalizations l10n) {
  final StringBuffer text = StringBuffer()
    ..writeln(l10n.commonShareTripTitle(trip.title))
    ..writeln(l10n.commonShareDestination(trip.destination))
    ..writeln(
      l10n.commonShareDates(tripDateRange(trip, localeName: l10n.localeName)),
    );
  if (trip.members.isNotEmpty) {
    text.writeln(l10n.commonShareMembers(trip.members.join(', ')));
  }
  if (trip.note.trim().isNotEmpty) {
    text.writeln(l10n.commonShareNote(trip.note.trim()));
  }
  text.writeln();
  text.writeln(l10n.commonShareItinerary);
  for (int day = 0; day < trip.dayCount; day++) {
    final DateTime date = trip.startDate.add(Duration(days: day));
    text.writeln(
      l10n.commonShareDay(
        day + 1,
        intl.DateFormat.yMd(l10n.localeName).format(date),
      ),
    );
    final List<Activity> activities = TransportScheduleService.activitiesForDay(
      trip,
      day,
    );
    if (activities.isEmpty) {
      text.writeln('  · ${l10n.commonNoActivities}');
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
  }
  return text.toString().trim();
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String content,
  String? confirmLabel,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel ?? l10n.commonDelete),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// 弹出输入对话框,返回输入文本(取消返回 null)。
Future<String?> inputDialog(
  BuildContext context, {
  required String title,
  String hint = '',
  String? initialValue,
  String? confirmLabel,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  String value = initialValue ?? '';
  final String? result = await showDialog<String>(
    context: context,
    builder: (BuildContext context) => AlertDialog(
      title: Text(title),
      content: TextFormField(
        initialValue: initialValue,
        autofocus: true,
        decoration: InputDecoration(hintText: hint),
        onChanged: (String text) => value = text,
        onFieldSubmitted: (String text) =>
            Navigator.of(context).pop(text.trim().isEmpty ? null : text.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop(value.trim().isEmpty ? null : value.trim()),
          child: Text(confirmLabel ?? l10n.commonConfirm),
        ),
      ],
    ),
  );
  return result;
}
