import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'trip_detail_page.dart';

/// 目的地详情:概览、亮点、参考行程,并支持一键生成行程。
class DestinationDetailPage extends StatelessWidget {
  const DestinationDetailPage({required this.destinationId, super.key});

  final String destinationId;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Destination? dest = repo.destinationById(destinationId);
    if (dest == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.explore_off_outlined,
          title: '目的地不存在',
          message: '内容可能已更新,返回发现页重新进入。',
        ),
      );
    }

    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(dest.name),
        actions: [
          IconButton(
            tooltip: repo.isFavorite(dest.id) ? '取消收藏' : '收藏',
            onPressed: () => repo.toggleFavorite(dest.id),
            icon: Icon(
              repo.isFavorite(dest.id)
                  ? Icons.star
                  : Icons.star_border_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            dest.region,
            style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(dest.summary, style: text.bodyMedium?.copyWith(height: 1.5)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: dest.tags.map(TagChip.new).toList(),
          ),
          const SizedBox(height: 20),
          _InfoRow(
            icon: Icons.calendar_today_outlined,
            label: '最佳季节',
            value: dest.bestSeason,
          ),
          _InfoRow(
            icon: Icons.schedule_outlined,
            label: '建议天数',
            value: '${dest.suggestedDays} 天',
          ),
          const SizedBox(height: 20),
          Text(
            '必去亮点',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < dest.highlights.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.star, size: 16, color: colors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(dest.highlights[i])),
                ],
              ),
            ),
          const SizedBox(height: 20),
          if (dest.food.isNotEmpty) ...[
            Text(
              '必吃美食',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: dest.food.map((String f) => TagChip(f)).toList(),
            ),
            const SizedBox(height: 20),
          ],
          if (dest.tips.isNotEmpty) ...[
            Text(
              '实用贴士',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (final String tip in dest.tips)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.tips_and_updates_outlined,
                      size: 16,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tip)),
                  ],
                ),
              ),
            const SizedBox(height: 20),
          ],
          Text(
            '参考行程',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (int day = 0; day < dest.dailyPlan.length; day++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    '${day + 1}',
                    style: text.titleSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                title: Text(
                  dest.dailyPlan[day].join(' → '),
                  style: text.bodyMedium,
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () {
              final Trip trip = repo.createTripFromDestination(dest);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => TripDetailPage(tripId: trip.id),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome),
            label: const Text('按参考行程生成我的行程'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          Text(
            label,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const Spacer(),
          Text(
            value,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
