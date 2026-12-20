import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../services/transport_schedule_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'trip_detail_page.dart';
import 'trip_edit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.onOpenDiscover,
    required this.onOpenTrips,
    required this.onAction,
    super.key,
  });

  final VoidCallback onOpenDiscover;
  final VoidCallback onOpenTrips;
  final ValueChanged<String> onAction;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tipIndex = 0;

  String _greeting(AppLocalizations l10n) {
    final int hour = DateTime.now().hour;
    if (hour < 6) return l10n.homeGreetingLate;
    if (hour < 11) return l10n.homeGreetingMorning;
    if (hour < 14) return l10n.homeGreetingNoon;
    if (hour < 18) return l10n.homeGreetingAfternoon;
    return l10n.homeGreetingEvening;
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Trip? nextTrip = repo.nextUpcomingTrip;
    final List<(String, String)> tips = <(String, String)>[
      (l10n.homeTipOneTitle, l10n.homeTipOneMessage),
      (l10n.homeTipTwoTitle, l10n.homeTipTwoMessage),
      (l10n.homeTipThreeTitle, l10n.homeTipThreeMessage),
      (l10n.homeTipFourTitle, l10n.homeTipFourMessage),
      (l10n.homeTipFiveTitle, l10n.homeTipFiveMessage),
      (l10n.homeTipSixTitle, l10n.homeTipSixMessage),
    ];
    final (String, String) tip = tips[_tipIndex % tips.length];

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverAppBar(
          automaticallyImplyLeading: false,
          pinned: true,
          titleSpacing: 20,
          title: Text(
            l10n.appTitle,
            style: text.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                _greeting(l10n),
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nextTrip == null
                    ? l10n.homeExplorePrompt
                    : nextTrip.status == TripStatus.ongoing
                    ? l10n.homeTripOngoing(nextTrip.title)
                    : l10n.homeDepartureCountdown(
                        nextTrip.title,
                        nextTrip.daysUntilStart,
                      ),
                style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              _TipCard(
                label: l10n.homeTravelTips,
                actionLabel: l10n.homeNextTip,
                title: tip.$1,
                message: tip.$2,
                onNext: () => setState(() => _tipIndex = _tipIndex + 1),
              ),
              const SizedBox(height: 26),
              SectionHeading(
                title: nextTrip?.status == TripStatus.ongoing
                    ? l10n.homeCurrentTrip
                    : l10n.homeUpcomingTrips,
                actionLabel: l10n.homeAllTrips,
                onAction: widget.onOpenTrips,
              ),
              const SizedBox(height: 12),
              if (nextTrip != null)
                _UpcomingTripCard(trip: nextTrip)
              else
                Card(
                  color: colors.primaryContainer,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    title: Text(
                      l10n.homeNoUpcomingTrip,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(l10n.homeCreateOrPlanSubtitle),
                    trailing: FilledButton.tonal(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TripEditPage(),
                        ),
                      ),
                      child: Text(l10n.homeCreateTrip),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              SectionHeading(title: l10n.homeTodayOverview),
              const SizedBox(height: 12),
              _OverviewRow(repo: repo),
              const SizedBox(height: 14),
              _TodayActionCard(repo: repo),
              const SizedBox(height: 26),
              Text(
                l10n.homeQuickActions,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _QuickActions(
                onNewTrip: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const TripEditPage()),
                ),
                onPacking: () {
                  final Trip? trip = repo.nextUpcomingTrip;
                  if (trip == null) {
                    widget.onAction(l10n.homePackingNeedsTrip);
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TripDetailPage(tripId: trip.id),
                    ),
                  );
                },
                onDiscover: widget.onOpenDiscover,
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _UpcomingTripCard extends StatelessWidget {
  const _UpcomingTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int openTodos = trip.todos.where((Todo t) => !t.done).length;

    return Card(
      color: colors.primaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: trip.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      countdownLabel(trip, l10n),
                      style: text.labelMedium?.copyWith(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.more_horiz, color: colors.onPrimaryContainer),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                trip.title,
                style: text.headlineSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.homeTripDuration(
                  trip.destination,
                  trip.dayCount,
                  trip.dayCount - 1,
                ),
                style: text.bodyMedium?.copyWith(
                  color: colors.onPrimaryContainer.withValues(alpha: .78),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.checklist_outlined,
                    size: 17,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.homeTripChecklist(
                        trip.doneActivityCount,
                        trip.activities.length,
                        openTodos,
                        trip.packing.where((p) => p.done).length,
                        trip.packing.length,
                      ),
                      style: text.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer.withValues(alpha: .85),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: colors.onPrimaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tripDateRange(trip, localeName: l10n.localeName),
                      style: text.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => TripDetailPage(tripId: trip.id),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: Text(l10n.homeOpenTrip),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayActionCard extends StatelessWidget {
  const _TodayActionCard({required this.repo});

  final AppRepository repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime today = DateTime.now().withoutTime();
    Trip? active;
    for (final Trip trip in repo.trips) {
      if (trip.statusOn(today) == TripStatus.ongoing) {
        active = trip;
        break;
      }
    }
    final Trip? trip = active ?? repo.nextUpcomingTrip;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    if (trip == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.wb_sunny_outlined),
          title: Text(l10n.homeTodayAction),
          subtitle: Text(l10n.homeTodayActionSetupHint),
        ),
      );
    }

    final List<String> actions = <String>[];
    final bool inTrip = active != null;
    if (inTrip) {
      final int dayIndex = today.difference(trip.startDate).inDays;
      for (final Activity activity in TransportScheduleService.activitiesForDay(
        trip,
        dayIndex,
      )) {
        if (!activity.done && actions.length < 3) {
          final String timing = TransportScheduleService.formatForDay(
            trip,
            activity,
            dayIndex,
            l10n: l10n,
          );
          actions.add(
            timing.isEmpty
                ? activity.title
                : l10n.homeActivityActionWithTime(timing, activity.title),
          );
        }
      }
    }
    for (final Todo todo in trip.todos) {
      if (!todo.done && actions.length < 4) {
        actions.add(l10n.homeTodoAction(todo.title));
      }
    }
    for (final PackItem item in trip.packing) {
      if (!item.done && actions.length < 4) {
        actions.add(l10n.homePackingAction(item.name));
      }
    }
    if (repo.remindersEnabled) {
      for (final TripMilestone milestone in trip.milestones) {
        if (!milestone.done &&
            !milestone.dueDate.isAfter(today) &&
            actions.length < 4) {
          actions.add(l10n.homePreparationAction(milestone.title));
        }
      }
    }
    return Card(
      color: colors.surfaceContainerHighest,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TripDetailPage(tripId: trip.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      inTrip
                          ? l10n.homeTodayActionForTrip(trip.title)
                          : l10n.homeNextActionForTrip(trip.title),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 6),
              if (actions.isEmpty)
                Text(
                  inTrip ? l10n.homeNoPendingToday : l10n.homeNextActionReady,
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                ...actions.map(
                  (String action) => Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(
                          Icons.radio_button_unchecked,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(action, style: text.bodySmall)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow({required this.repo});

  final AppRepository repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Trip? next = repo.nextUpcomingTrip;
    final bool ongoing = next?.status == TripStatus.ongoing;
    return Row(
      children: [
        Expanded(
          child: _OverviewItem(
            icon: Icons.flight_takeoff_outlined,
            value: next == null
                ? l10n.homeNoTripValue
                : ongoing
                ? l10n.commonTripOngoing
                : l10n.homeDaysUntilDeparture(next.daysUntilStart),
            label: next == null
                ? l10n.homeNoTripLabel
                : ongoing
                ? l10n.homeCurrentTrip
                : l10n.homeUntilNextDeparture,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OverviewItem(
            icon: Icons.luggage_outlined,
            value: '${repo.trips.length}',
            label: l10n.homeAllTrips,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OverviewItem(
            icon: Icons.checklist_outlined,
            value: l10n.homeTodoCount(repo.openTodoCount),
            label: l10n.homeTodoItems,
          ),
        ),
      ],
    );
  }
}

class _OverviewItem extends StatelessWidget {
  const _OverviewItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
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
            Icon(icon, color: colors.primary, size: 22),
            const SizedBox(height: 12),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onNewTrip,
    required this.onPacking,
    required this.onDiscover,
  });

  final VoidCallback onNewTrip;
  final VoidCallback onPacking;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(IconData, String, VoidCallback)> actions = [
      (Icons.add_location_alt_outlined, l10n.homeCreateTrip, onNewTrip),
      (Icons.luggage_outlined, l10n.homePackingList, onPacking),
      (Icons.explore_outlined, l10n.discoverTab, onDiscover),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: .82,
      ),
      itemBuilder: (BuildContext context, int index) {
        final (IconData icon, String label, VoidCallback onTap) =
            actions[index];
        return _QuickAction(icon: icon, label: label, onTap: onTap);
      },
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: colors.primary, size: 25),
              const SizedBox(height: 9),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact travel tip card that owns its section label and the next-tip action.
class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.label,
    required this.actionLabel,
    required this.title,
    required this.message,
    required this.onNext,
  });

  final String label;
  final String actionLabel;
  final String title;
  final String message;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline,
                        size: 15,
                        color: colors.onTertiaryContainer.withValues(alpha: .8),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: colors.onTertiaryContainer.withValues(
                              alpha: .8,
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: text.titleSmall?.copyWith(
                      color: colors.onTertiaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: text.bodySmall?.copyWith(
                      color: colors.onTertiaryContainer.withValues(alpha: .78),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onNext,
              tooltip: actionLabel,
              icon: const Icon(Icons.autorenew),
              iconSize: 20,
              visualDensity: VisualDensity.compact,
              color: colors.onTertiaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}
