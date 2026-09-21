import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'trip_detail_page.dart';
import 'trip_edit_page.dart';

/// “我的行程”标签页:即将出发 + 历史行程两个分区。
class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final List<Trip> upcoming = List<Trip>.of(repo.upcomingTrips)
      ..sort((Trip a, Trip b) => a.startDate.compareTo(b.startDate));
    final List<Trip> past = List<Trip>.of(repo.pastTrips)
      ..sort((Trip a, Trip b) => b.endDate.compareTo(a.endDate));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              automaticallyImplyLeading: false,
              floating: true,
              title: const Text('我的行程'),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: FilledButton.tonalIcon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const TripEditPage(),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('新建'),
                  ),
                ),
              ],
            ),
            if (upcoming.isEmpty && past.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.luggage_outlined,
                  title: '还没有行程',
                  message: '从一次说走就走的规划开始,或让智能体帮你生成行程。',
                  actionLabel: '新建行程',
                  onAction: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const TripEditPage(),
                    ),
                  ),
                ),
              )
            else ...[
              if (upcoming.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: SectionHeading(title: '即将出发'),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) =>
                          _TripCard(trip: upcoming[index]),
                      childCount: upcoming.length,
                    ),
                  ),
                ),
              ],
              if (past.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 10),
                    child: SectionHeading(title: '历史行程'),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) =>
                          _TripCard(trip: past[index]),
                      childCount: past.length,
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: past
                          ? colors.surfaceContainerHighest
                          : colors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      countdownLabel(trip),
                      style: text.labelSmall?.copyWith(
                        color: past
                            ? colors.onSurfaceVariant
                            : colors.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
                    tripDateRange(trip),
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
                  '行程单进度 ${trip.doneActivityCount}/${trip.activities.length}',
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
