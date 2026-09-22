import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/models.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'destination_detail_page.dart';
import 'trip_detail_page.dart';
import 'trip_edit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.onOpenAgent,
    required this.onOpenDiscover,
    required this.onOpenTrips,
    required this.onAction,
    super.key,
  });

  final VoidCallback onOpenAgent;
  final VoidCallback onOpenDiscover;
  final VoidCallback onOpenTrips;
  final ValueChanged<String> onAction;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tipIndex = 0;

  String get _greeting {
    final int hour = DateTime.now().hour;
    if (hour < 6) return '夜深了';
    if (hour < 11) return '早上好';
    if (hour < 14) return '中午好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  void _openSearch(String query) {
    if (query.trim().isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _SearchPage(query: query.trim())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Trip? nextTrip = repo.nextUpcomingTrip;
    final (String, String) tip = kTravelTips[_tipIndex % kTravelTips.length];

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverAppBar(
          automaticallyImplyLeading: false,
          floating: true,
          titleSpacing: 20,
          title: Row(
            children: [
              Icon(Icons.navigation, color: colors.primary, size: 26),
              const SizedBox(width: 8),
              Text(
                '行程有谱',
                style: text.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: '旅行智能体',
              onPressed: widget.onOpenAgent,
              icon: const Icon(Icons.auto_awesome_outlined),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Text(
                _greeting,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nextTrip == null
                    ? '准备好开启下一次探索了吗?'
                    : '距离「${nextTrip.title}」出发还有 ${nextTrip.daysUntilStart} 天',
                style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              TextField(
                onSubmitted: _openSearch,
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: '搜索目的地、景点或行程',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              _AgentBanner(onPressed: widget.onOpenAgent),
              const SizedBox(height: 26),
              SectionHeading(
                title: '即将出发',
                actionLabel: '全部行程',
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
                      '还没有即将出发的行程',
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: const Text('新建一个,或让智能体帮你规划'),
                    trailing: FilledButton.tonal(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const TripEditPage(),
                        ),
                      ),
                      child: const Text('新建'),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              SectionHeading(title: '今日概览'),
              const SizedBox(height: 12),
              _OverviewRow(repo: repo),
              const SizedBox(height: 14),
              _TodayActionCard(repo: repo),
              const SizedBox(height: 26),
              Text(
                '快捷功能',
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
                    widget.onAction('先创建一个行程,再来准备行李吧');
                    return;
                  }
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TripDetailPage(tripId: trip.id),
                    ),
                  );
                },
                onAgent: widget.onOpenAgent,
                onDiscover: widget.onOpenDiscover,
              ),
              const SizedBox(height: 26),
              SectionHeading(
                title: '旅途小贴士',
                actionLabel: '换一条',
                onAction: () => setState(() => _tipIndex = _tipIndex + 1),
              ),
              const SizedBox(height: 12),
              _TipCard(title: tip.$1, message: tip.$2),
            ]),
          ),
        ),
      ],
    );
  }
}

class _AgentBanner extends StatelessWidget {
  const _AgentBanner({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      color: colors.secondaryContainer,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 12, 15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.secondary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.auto_awesome, color: colors.onSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '旅行智能体',
                      style: text.titleMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '说出目的地,一键生成行程和行李清单',
                      style: text.bodySmall?.copyWith(
                        color: colors.onSecondaryContainer.withValues(
                          alpha: .78,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: colors.onSecondaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UpcomingTripCard extends StatelessWidget {
  const _UpcomingTripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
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
                      countdownLabel(trip),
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
                '${trip.destination}  ·  ${trip.dayCount}天${trip.dayCount - 1}晚',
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
                      '行程单 ${trip.doneActivityCount}/${trip.activities.length}'
                      ' · 待办 $openTodos 项'
                      ' · 行李 ${trip.packing.where((p) => p.done).length}/${trip.packing.length}',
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
                      tripDateRange(trip),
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
                    label: const Text('打开'),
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
    final DateTime today = DateTime.now().withoutTime();
    Trip? active;
    for (final Trip trip in repo.trips) {
      if (!trip.startDate.isAfter(today) && !trip.endDate.isBefore(today)) {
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
          title: const Text('今日行动'),
          subtitle: const Text('创建行程后，这里会汇总当天的活动和待办。'),
        ),
      );
    }

    final List<String> actions = <String>[];
    final bool inTrip = active != null;
    if (inTrip) {
      final int dayIndex = today.difference(trip.startDate).inDays;
      for (final Activity activity in trip.activitiesOf(dayIndex)) {
        if (!activity.done && actions.length < 3) {
          actions.add(
            '${activity.time == null ? '' : '${activity.time} · '}${activity.title}',
          );
        }
      }
    }
    for (final Todo todo in trip.todos) {
      if (!todo.done && actions.length < 4) actions.add('待办 · ${todo.title}');
    }
    for (final PackItem item in trip.packing) {
      if (!item.done && actions.length < 4) actions.add('行李 · ${item.name}');
    }
    if (repo.remindersEnabled) {
      for (final TripMilestone milestone in trip.milestones) {
        if (!milestone.done &&
            !milestone.dueDate.isAfter(today) &&
            actions.length < 4) {
          actions.add('准备 · ${milestone.title}');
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
                      inTrip ? '今日行动 · ${trip.title}' : '下一次行动 · ${trip.title}',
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
                  inTrip ? '今天没有未完成事项，享受旅程吧。' : '已准备好，打开行程继续完善计划。',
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
    final Trip? next = repo.nextUpcomingTrip;
    return Row(
      children: [
        Expanded(
          child: _OverviewItem(
            icon: Icons.flight_takeoff_outlined,
            value: next == null ? '—' : '${next.daysUntilStart}天',
            label: next == null ? '暂无行程' : '距下次出发',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OverviewItem(
            icon: Icons.luggage_outlined,
            value: '${repo.trips.length}',
            label: '全部行程',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _OverviewItem(
            icon: Icons.checklist_outlined,
            value: '${repo.openTodoCount}项',
            label: '待办事项',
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
    required this.onAgent,
    required this.onDiscover,
  });

  final VoidCallback onNewTrip;
  final VoidCallback onPacking;
  final VoidCallback onAgent;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) {
    final List<(IconData, String, VoidCallback)> actions = [
      (Icons.add_location_alt_outlined, '新建行程', onNewTrip),
      (Icons.luggage_outlined, '行李清单', onPacking),
      (Icons.auto_awesome_outlined, '智能体', onAgent),
      (Icons.explore_outlined, '发现', onDiscover),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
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

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      color: colors.tertiaryContainer,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
        leading: Icon(
          Icons.lightbulb_outline,
          color: colors.onTertiaryContainer,
        ),
        title: Text(
          title,
          style: text.titleSmall?.copyWith(
            color: colors.onTertiaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            message,
            style: text.bodySmall?.copyWith(
              color: colors.onTertiaryContainer.withValues(alpha: .78),
            ),
          ),
        ),
      ),
    );
  }
}

/// 首页搜索结果页:同时检索目的地库与已有行程。
class _SearchPage extends StatelessWidget {
  const _SearchPage({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final List<Destination> destinations = repo.searchDestinations(query);
    final List<Trip> trips = repo.searchTrips(query);
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('“$query”的搜索结果')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            '行程(${trips.length})',
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (trips.isEmpty)
            Text('没有匹配的行程', style: text.bodySmall)
          else
            ...trips.map(
              (Trip t) => Card(
                child: ListTile(
                  leading: const Icon(Icons.luggage_outlined),
                  title: Text(t.title),
                  subtitle: Text('${t.destination} · ${tripDateRange(t)}'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TripDetailPage(tripId: t.id),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            '目的地(${destinations.length})',
            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (destinations.isEmpty)
            Text('没有匹配的目的地', style: text.bodySmall)
          else
            ...destinations.map(
              (Destination d) => Card(
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(d.name),
                  subtitle: Text('${d.region} · ${d.suggestedDays}天参考行程'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DestinationDetailPage(destinationId: d.id),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
