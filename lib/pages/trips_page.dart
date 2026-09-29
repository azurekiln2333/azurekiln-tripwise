import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../services/trip_planner_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'agent_page.dart';
import 'trip_detail_page.dart';
import 'trip_edit_page.dart';
import 'trip_search_page.dart';

enum _TripsView { list, calendar }

/// “我的行程”标签页:列表、日历、模板和快捷复制入口。
class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  _TripsView _view = _TripsView.list;

  void _openSearch(String query) {
    if (query.trim().isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripSearchPage(query: query.trim()),
      ),
    );
  }

  Future<void> _openCreateSheet() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? useAgent = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.auto_awesome_outlined),
              title: Text(l10n.tripsAiCreate),
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(l10n.tripsManualCreate),
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (useAgent == null || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => useAgent ? const AgentPage() : const TripEditPage(),
      ),
    );
  }

  Future<void> _deleteTrip(BuildContext context, Trip trip) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await confirmDialog(
      context,
      title: l10n.tripDetailDeleteTrip,
      content: l10n.tripDetailDeleteConfirm(trip.title),
    );
    if (!confirmed || !context.mounted) return;
    final bool saved = await AppScope.of(context).deleteTrip(trip.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? l10n.tripsMovedToRecycleBin : l10n.tripsRecycleSaveFailed,
        ),
      ),
    );
  }

  Future<void> _openTemplateSheet(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tripsTemplates,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (repo.templates.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text(l10n.tripsNoTemplates),
                )
              else
                ...repo.templates.map(
                  (TripTemplate template) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.copy_all_outlined),
                    title: Text(template.name),
                    subtitle: Text(
                      l10n.tripsTemplateSubtitle(
                        template.snapshot.destination,
                        template.snapshot.dayCount,
                      ),
                    ),
                    trailing: IconButton(
                      tooltip: l10n.tripsDeleteTemplate,
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        repo.deleteTemplate(template.id);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    onTap: () {
                      final Trip? trip = repo.createTripFromTemplate(
                        template.id,
                      );
                      Navigator.of(sheetContext).pop();
                      if (trip != null && context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => TripDetailPage(tripId: trip.id),
                          ),
                        );
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveTemplate(BuildContext context, Trip trip) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? name = await inputDialog(
      context,
      title: l10n.tripsSaveAsTemplate,
      hint: l10n.tripsTemplateNameHint,
      initialValue: trip.title,
    );
    if (name == null || !context.mounted) return;
    final TripTemplate? template = AppScope.of(
      context,
    ).saveTripAsTemplate(trip.id, name: name);
    if (template != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.tripsTemplateSaved(template.name))),
      );
    }
  }

  void _duplicateTrip(BuildContext context, Trip trip) {
    final Trip? copy = AppScope.of(context).duplicateTrip(trip.id);
    if (copy == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TripDetailPage(tripId: copy.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Trip> upcoming = List<Trip>.of(repo.upcomingTrips)
      ..sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    final List<Trip> past = List<Trip>.of(repo.pastTrips)
      ..sort((Trip a, Trip b) => b.endDate.compareTo(a.endDate));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: _view == _TripsView.calendar
            ? _CalendarView(
                trips: repo.trips,
                onBackToList: () => setState(() => _view = _TripsView.list),
              )
            : CustomScrollView(
                slivers: [
                  SliverAppBar(
                    automaticallyImplyLeading: false,
                    floating: true,
                    title: Text(l10n.tripsTitle),
                    actions: [
                      IconButton(
                        tooltip: l10n.tripsTemplates,
                        icon: const Icon(Icons.copy_all_outlined),
                        onPressed: () => _openTemplateSheet(context),
                      ),
                      IconButton(
                        tooltip: l10n.tripsOpenCalendar,
                        icon: const Icon(Icons.calendar_month_outlined),
                        onPressed: () =>
                            setState(() => _view = _TripsView.calendar),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: TextField(
                        onSubmitted: _openSearch,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.homeSearchHint,
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                  ),
                  if (upcoming.isEmpty && past.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.luggage_outlined,
                        title: l10n.tripsEmptyTitle,
                        message: l10n.tripsEmptyMessage,
                        actionLabel: l10n.tripsNewTrip,
                        onAction: _openCreateSheet,
                      ),
                    )
                  else ...[
                    if (upcoming.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                          child: SectionHeading(title: l10n.tripsUpcoming),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) => _TripCard(
                              trip: upcoming[index],
                              onSaveTemplate: _saveTemplate,
                              onDuplicate: _duplicateTrip,
                              onDelete: _deleteTrip,
                            ),
                            childCount: upcoming.length,
                          ),
                        ),
                      ),
                    ],
                    if (past.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                          child: SectionHeading(title: l10n.tripsHistory),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) => _TripCard(
                              trip: past[index],
                              onSaveTemplate: _saveTemplate,
                              onDuplicate: _duplicateTrip,
                              onDelete: _deleteTrip,
                            ),
                            childCount: past.length,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.tripsNewTrip,
        onPressed: _openCreateSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.onSaveTemplate,
    required this.onDuplicate,
    required this.onDelete,
  });

  final Trip trip;
  final Future<void> Function(BuildContext, Trip) onSaveTemplate;
  final void Function(BuildContext, Trip) onDuplicate;
  final Future<void> Function(BuildContext, Trip) onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool past = trip.endDate.isBefore(DateTime.now());
    final double progress = trip.activities.isEmpty
        ? 0
        : trip.doneActivityCount / trip.activities.length;

    return Card(
      color: past ? colors.surfaceContainerLow : colors.primaryContainer,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: trip.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trip.title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: past
                            ? colors.onSurface
                            : colors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  Text(
                    countdownLabel(trip, l10n),
                    style: text.labelSmall?.copyWith(
                      color: past
                          ? colors.onSurfaceVariant
                          : colors.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l10n.tripsActions,
                    onSelected: (String value) {
                      if (value == 'template') {
                        onSaveTemplate(context, trip);
                      } else if (value == 'duplicate') {
                        onDuplicate(context, trip);
                      } else if (value == 'delete') {
                        onDelete(context, trip);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'duplicate',
                        child: Text(l10n.tripsDuplicate),
                      ),
                      PopupMenuItem<String>(
                        value: 'template',
                        child: Text(l10n.tripsSaveAsTemplate),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Text(l10n.tripDetailDeleteTrip),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 15,
                    color: past
                        ? colors.onSurfaceVariant
                        : colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    trip.destination,
                    style: text.bodySmall?.copyWith(
                      color: past
                          ? colors.onSurfaceVariant
                          : colors.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 15,
                    color: past
                        ? colors.onSurfaceVariant
                        : colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    tripDateRange(trip, localeName: l10n.localeName),
                    style: text.bodySmall?.copyWith(
                      color: past
                          ? colors.onSurfaceVariant
                          : colors.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              if (!past && trip.activities.isNotEmpty) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: colors.onPrimaryContainer.withValues(
                      alpha: .18,
                    ),
                    valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.tripsProgress(
                    trip.doneActivityCount,
                    trip.activities.length,
                  ),
                  style: text.labelSmall?.copyWith(
                    color: colors.onPrimaryContainer.withValues(alpha: .8),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarView extends StatefulWidget {
  const _CalendarView({required this.trips, required this.onBackToList});

  final List<Trip> trips;
  final VoidCallback onBackToList;

  @override
  State<_CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<_CalendarView> {
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<CalendarEntry> entries = TripPlannerService.entriesOnDate(
      widget.trips,
      _selected,
      l10n: l10n,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 96),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.tripsBackToList,
              icon: const Icon(Icons.view_list_outlined),
              onPressed: widget.onBackToList,
            ),
            Expanded(
              child: Text(
                l10n.tripsCalendarTitle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            IconButton(
              tooltip: l10n.tripsReturnToday,
              icon: const Icon(Icons.today_outlined),
              onPressed: () => setState(() => _selected = DateTime.now()),
            ),
          ],
        ),
        Card(
          child: CalendarDatePicker(
            initialDate: _selected,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
            onDateChanged: (DateTime date) => setState(() => _selected = date),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          MaterialLocalizations.of(context).formatMediumDate(_selected),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (entries.isEmpty)
          EmptyState(
            icon: Icons.event_available_outlined,
            title: l10n.tripsCalendarEmptyTitle,
            message: l10n.tripsCalendarEmptyMessage,
          )
        else
          ...entries.map(
            (CalendarEntry entry) => Card(
              child: ListTile(
                leading: Icon(_entryIcon(entry.kind)),
                title: Text(entry.title),
                subtitle: Text(entry.subtitle ?? ''),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TripDetailPage(tripId: entry.tripId),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  IconData _entryIcon(CalendarEntryKind kind) {
    switch (kind) {
      case CalendarEntryKind.trip:
        return Icons.luggage_outlined;
      case CalendarEntryKind.activity:
        return Icons.place_outlined;
      case CalendarEntryKind.booking:
        return Icons.confirmation_number_outlined;
    }
  }
}
