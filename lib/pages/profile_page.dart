import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/agent_service.dart';
import '../services/auth_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import 'destination_detail_page.dart';
import 'login_page.dart';
import 'settings_page.dart';

/// “我的”标签页:未登录先展示入口,登录后展示账号信息、统计和设置。
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool? _nativeAvailable;

  @override
  void initState() {
    super.initState();
    _checkAgent();
  }

  Future<void> _checkAgent() async {
    final bool ok = await AgentService.instance.isNativeAdapterAvailable();
    if (mounted) setState(() => _nativeAvailable = ok);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: AuthService.instance,
          builder: (BuildContext context, Widget? _) {
            final AuthService auth = AuthService.instance;
            return auth.isLoggedIn
                ? _ProfileView(
                    auth: auth,
                    nativeAvailable: _nativeAvailable,
                    onRecheckAgent: _checkAgent,
                  )
                : const _LoggedOutProfileView();
          },
        ),
      ),
    );
  }
}

class _LoggedOutProfileView extends StatelessWidget {
  const _LoggedOutProfileView();

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext loginContext) => Scaffold(
          appBar: AppBar(title: Text('登录')),
          body: LoginView(
            onAuthenticated: () => Navigator.of(loginContext).pop(),
          ),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text('我的', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Card(
          color: colors.primaryContainer,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            leading: CircleAvatar(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              child: const Icon(Icons.person_outline),
            ),
            title: const Text('登录后管理你的旅程'),
            subtitle: const Text('优先使用华为账号一键登录'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openLogin(context),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('设置'),
                subtitle: const Text('关于、反馈、数据导入导出'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openSettings(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({
    required this.auth,
    required this.nativeAvailable,
    required this.onRecheckAgent,
  });

  final AuthService auth;
  final bool? nativeAvailable;
  final VoidCallback onRecheckAgent;

  Future<void> _confirmClear(BuildContext context) async {
    final AppRepository repo = AppScope.of(context);
    final bool ok = await confirmDialog(
      context,
      title: '清空数据',
      content: '将删除所有行程与收藏记录,且不可恢复。确定继续吗?',
      confirmLabel: '清空',
    );
    if (ok) {
      await repo.clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('已清空行程与收藏')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Account user = auth.current!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Destination> favorites = repo.favoriteDestinations;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: colors.primaryContainer,
              child: Text(
                user.nickname.characters.first.toUpperCase(),
                style: text.titleLarge?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nickname,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    auth.maskAccount(user.account),
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          padding: EdgeInsets.zero,
          children: [
            StatCard(value: '${repo.trips.length}', label: '行程'),
            StatCard(value: '${repo.visitedDestinationCount}', label: '去过的目的地'),
            StatCard(value: '${repo.openTodoCount}', label: '待办事项'),
            StatCard(value: '${favorites.length}', label: '收藏目的地'),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          color: colors.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '足迹与回顾',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        repo.traveledDays > 0
                            ? '已走过 ${repo.traveledDays} 天旅程'
                            : '完成的行程会记入旅程天数',
                        style: text.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '今年完成 ${repo.tripsThisYear} 段旅程'
                  '${repo.topDestination != null ? ' · 最爱 ${repo.topDestination}' : ''}'
                  '${repo.totalSpentAll > 0 ? ' · 累计花费 ¥${repo.totalSpentAll % 1 == 0 ? repo.totalSpentAll.toStringAsFixed(0) : repo.totalSpentAll.toStringAsFixed(2)}' : ''}',
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (favorites.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            '我的收藏',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: favorites
                .map(
                  (Destination d) => ActionChip(
                    avatar: Icon(
                      Icons.favorite,
                      size: 15,
                      color: colors.primary,
                    ),
                    label: Text(d.name),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            DestinationDetailPage(destinationId: d.id),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          '设置',
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('设置与数据管理'),
                subtitle: const Text('关于、反馈、导出与导入'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: Icon(
                  auth.backend == AuthBackend.remote
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  color: auth.backend == AuthBackend.remote
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
                title: const Text('账号通道'),
                subtitle: Text(
                  auth.backend == AuthBackend.remote
                      ? '行程有谱云(联动 azurekiln-oauth2 网关)'
                      : auth.backend == AuthBackend.local
                      ? '本机账号(未连接云端)'
                      : '登录时自动选择云端/本机',
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: Icon(
                  nativeAvailable == null
                      ? Icons.autorenew
                      : (nativeAvailable!
                            ? Icons.check_circle
                            : Icons.info_outline),
                  color: nativeAvailable == true
                      ? colors.primary
                      : colors.onSurfaceVariant,
                ),
                title: const Text('小艺智能体接入'),
                subtitle: Text(
                  nativeAvailable == null
                      ? '检测中…'
                      : nativeAvailable!
                      ? '可用,可在智能体页一键拉起'
                      : '未配置 agentId 或设备不支持',
                ),
                trailing: IconButton(
                  tooltip: '重新检测',
                  icon: const Icon(Icons.refresh),
                  onPressed: onRecheckAgent,
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.storage_outlined),
                title: const Text('数据存储'),
                subtitle: Text(
                  repo.persisted ? '本地沙箱文件,跨启动保留' : '内存模式(ohos 真机上自动持久化)',
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined),
                title: const Text('清空行程与收藏'),
                onTap: () => _confirmClear(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.error,
            side: BorderSide(color: colors.error.withValues(alpha: .5)),
          ),
          onPressed: () async {
            final bool ok = await confirmDialog(
              context,
              title: '退出登录',
              content: '退出后需要重新登录才能查看个人页,行程数据仍保留在本机。',
              confirmLabel: '退出',
            );
            if (ok) await auth.logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('退出登录'),
        ),
      ],
    );
  }
}
