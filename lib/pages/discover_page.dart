import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'destination_detail_page.dart';

/// “发现”标签页:目的地库,支持搜索与标签筛选。
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({super.key});

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  String _query = '';
  String? _activeTag;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;
    List<Destination> list = repo.searchDestinations(_query);
    if (_activeTag != null) {
      list = list
          .where((Destination d) => d.tags.contains(_activeTag))
          .toList();
    }
    final List<String> tags = repo.allTags;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              automaticallyImplyLeading: false,
              floating: true,
              title: const Text('发现目的地'),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: TextField(
                  onChanged: (String value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    hintText: '搜索目的地、地区或玩法',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: tags.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String tag = tags[index];
                    final bool selected = tag == _activeTag;
                    return FilterChip(
                      selected: selected,
                      label: Text(tag),
                      onSelected: (bool value) =>
                          setState(() => _activeTag = value ? tag : null),
                    );
                  },
                ),
              ),
            ),
            if (list.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.explore_off_outlined,
                  title: '没有匹配的目的地',
                  message: '换个关键词或清空筛选试试。',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((
                    BuildContext context,
                    int index,
                  ) {
                    final Destination d = list[index];
                    final bool fav = repo.isFavorite(d.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DestinationDetailPage(destinationId: d.id),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      d.name,
                                      style: text.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: fav ? '取消收藏' : '收藏',
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => repo.toggleFavorite(d.id),
                                    icon: Icon(
                                      fav
                                          ? Icons.star
                                          : Icons.star_border_outlined,
                                      color: colors.primary,
                                    ),
                                  ),
                                  Text(
                                    '${d.suggestedDays}天参考行程',
                                    style: text.labelSmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                d.region,
                                style: text.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                d.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: d.tags.map(TagChip.new).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }, childCount: list.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
