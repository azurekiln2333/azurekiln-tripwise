import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/trip_share_service.dart';
import '../widgets/app_scope.dart';

class MemoriesTab extends StatelessWidget {
  const MemoriesTab({required this.tripId, super.key});

  final String tripId;

  Future<void> _addMedia(BuildContext context, Trip trip) async {
    final (int, String, String?)? result =
        await showDialog<(int, String, String?)>(
          context: context,
          builder: (_) => _MediaDialog(dayCount: trip.dayCount),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addMediaReference(
      trip.id,
      dayIndex: result.$1,
      uri: result.$2,
      caption: result.$3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final TripStatistics report = TripShareService.statistics(trip);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.memoriesTitle,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: l10n.memoriesAddMediaTooltip,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: () => _addMedia(context, trip),
            ),
          ],
        ),
        Text(
          l10n.memoriesLocalStatsDescription,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        _StatsGrid(report: report),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.memoriesMediaReferences,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              l10n.memoriesMediaCount(trip.media.length),
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (trip.media.isEmpty)
          Card(
            child: ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.memoriesEmptyTitle),
              subtitle: Text(l10n.memoriesEmptyDescription),
            ),
          )
        else
          ...trip.media.map(
            (MediaReference media) => Dismissible(
              key: ValueKey<String>(media.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removeMediaReference(trip.id, media.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(
                    media.caption ?? l10n.memoriesDayMedia(media.dayIndex + 1),
                  ),
                  subtitle: Text(
                    l10n.memoriesMediaLocation(media.dayIndex + 1, media.uri),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.report});

  final TripStatistics report;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final intl.NumberFormat numberFormat = intl.NumberFormat.decimalPattern(
      l10n.localeName,
    );
    final List<(String, String, IconData)> stats = [
      (
        l10n.memoriesStatTrip,
        l10n.memoriesDayCount(report.days),
        Icons.calendar_today_outlined,
      ),
      (
        l10n.memoriesStatActivities,
        l10n.memoriesCompletedOfTotal(
          numberFormat.format(report.completedActivityCount),
          numberFormat.format(report.activityCount),
        ),
        Icons.route_outlined,
      ),
      (
        l10n.memoriesStatTodos,
        l10n.memoriesCompletedOfTotal(
          numberFormat.format(report.completedTodoCount),
          numberFormat.format(report.todoCount),
        ),
        Icons.checklist_outlined,
      ),
      (
        l10n.memoriesStatPacking,
        l10n.memoriesCompletedOfTotal(
          numberFormat.format(report.packedCount),
          numberFormat.format(report.packingCount),
        ),
        Icons.luggage_outlined,
      ),
      (
        l10n.memoriesStatBookings,
        numberFormat.format(report.bookingCount),
        Icons.confirmation_number_outlined,
      ),
      (
        l10n.memoriesStatMemories,
        numberFormat.format(report.journalCount + report.mediaCount),
        Icons.auto_stories_outlined,
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: 72,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: stats.length,
      itemBuilder: (BuildContext context, int index) {
        final (String label, String value, IconData icon) = stats[index];
        return Card(
          color: colors.surfaceContainerLow,
          child: ListTile(
            leading: Icon(icon, color: colors.primary),
            title: Text(value),
            subtitle: Text(label),
            dense: true,
          ),
        );
      },
    );
  }
}

class _MediaDialog extends StatefulWidget {
  const _MediaDialog({required this.dayCount});

  final int dayCount;

  @override
  State<_MediaDialog> createState() => _MediaDialogState();
}

class _MediaDialogState extends State<_MediaDialog> {
  final TextEditingController _uriController = TextEditingController();
  final TextEditingController _captionController = TextEditingController();
  int _dayIndex = 0;
  String? _error;

  @override
  void dispose() {
    _uriController.dispose();
    _captionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.memoriesAddMediaTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _dayIndex,
              decoration: InputDecoration(labelText: l10n.memoriesDayLabel),
              items: List<int>.generate(widget.dayCount, (int index) => index)
                  .map(
                    (int index) => DropdownMenuItem<int>(
                      value: index,
                      child: Text(l10n.memoriesDayOption(index + 1)),
                    ),
                  )
                  .toList(),
              onChanged: (int? value) {
                if (value != null) setState(() => _dayIndex = value);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _uriController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.memoriesMediaUriLabel,
                hintText: l10n.memoriesMediaUriHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _captionController,
              decoration: InputDecoration(
                labelText: l10n.memoriesCaptionOptional,
              ),
            ),
            if (_error != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String uri = _uriController.text.trim();
            if (uri.isEmpty) {
              setState(() => _error = l10n.memoriesMediaUriRequired);
              return;
            }
            Navigator.of(context).pop((
              _dayIndex,
              uri,
              _captionController.text.trim().isEmpty
                  ? null
                  : _captionController.text.trim(),
            ));
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
