import 'package:flutter/material.dart';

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
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '旅程回顾',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: '添加媒体引用',
              icon: const Icon(Icons.add_photo_alternate_outlined),
              onPressed: () => _addMedia(context, trip),
            ),
          ],
        ),
        Text(
          '统计来自当前行程本地数据，媒体仅保存 URI 或平台标识。',
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        _StatsGrid(report: report),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                '媒体引用',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '${trip.media.length} 条',
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (trip.media.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.photo_library_outlined),
              title: Text('还没有回忆媒体'),
              subtitle: Text('可以粘贴本地图片路径或系统媒体标识，备份不会复制图片文件。'),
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
                child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
              ),
              onDismissed: (_) => repo.removeMediaReference(trip.id, media.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(media.caption ?? '第${media.dayIndex + 1}天媒体'),
                  subtitle: Text('第${media.dayIndex + 1}天 · ${media.uri}'),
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
    final List<(String, String, IconData)> stats = [
      ('旅程', '${report.days} 天', Icons.calendar_today_outlined),
      ('活动', '${report.completedActivityCount}/${report.activityCount}', Icons.route_outlined),
      ('待办', '${report.completedTodoCount}/${report.todoCount}', Icons.checklist_outlined),
      ('行李', '${report.packedCount}/${report.packingCount}', Icons.luggage_outlined),
      ('预订', '${report.bookingCount}', Icons.confirmation_number_outlined),
      ('回忆', '${report.journalCount + report.mediaCount}', Icons.auto_stories_outlined),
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
    return AlertDialog(
      title: const Text('添加媒体引用'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: _dayIndex,
              decoration: const InputDecoration(labelText: '归属天数'),
              items: List<int>.generate(widget.dayCount, (int index) => index)
                  .map(
                    (int index) => DropdownMenuItem<int>(
                      value: index,
                      child: Text('第${index + 1}天'),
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
              decoration: const InputDecoration(
                labelText: '本地 URI 或媒体标识',
                hintText: '例如 content://media/... 或 /storage/...',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _captionController,
              decoration: const InputDecoration(labelText: '说明(可选)'),
            ),
            if (_error != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final String uri = _uriController.text.trim();
            if (uri.isEmpty) {
              setState(() => _error = '请填写媒体 URI 或标识');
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
          child: const Text('保存'),
        ),
      ],
    );
  }
}
