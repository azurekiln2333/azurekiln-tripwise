import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/agent_service.dart';
import '../services/auth_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import '../widgets/passport_card.dart';
import 'destination_detail_page.dart';
import 'login_page.dart';
import 'recycle_bin_page.dart';
import 'settings_page.dart';
import 'travel_passport_page.dart';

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
          appBar: AppBar(
            title: Text(AppLocalizations.of(loginContext).loginAction),
          ),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(l10n.profileTab, style: Theme.of(context).textTheme.headlineSmall),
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
            title: Text(l10n.profileLoginManaged),
            subtitle: Text(l10n.profileLoginSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openLogin(context),
          ),
        ),
        const SizedBox(height: 12),
        const _ProfilePassportEntry(),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.restore_from_trash_outlined),
                title: Text(l10n.recycleBin),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecycleBinPage(),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(l10n.settingsPageTitle),
                subtitle: Text(l10n.profileSettingsSubtitle),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool ok = await confirmDialog(
      context,
      title: l10n.profileClearDataTitle,
      content: l10n.profileClearDataContent,
      confirmLabel: l10n.profileClearDataAction,
    );
    if (ok) {
      await repo.clearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.profileDataCleared)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Account user = auth.current!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final intl.NumberFormat numberFormat = intl.NumberFormat.decimalPattern(
      l10n.localeName,
    );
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
        const _ProfilePassportEntry(),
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
            StatCard(
              value: numberFormat.format(repo.trips.length),
              label: l10n.tripsTab,
            ),
            StatCard(
              value: numberFormat.format(repo.visitedDestinationCount),
              label: l10n.profileStatVisitedDestinations,
            ),
            StatCard(
              value: numberFormat.format(repo.openTodoCount),
              label: l10n.profileStatOpenTodos,
            ),
            StatCard(
              value: numberFormat.format(favorites.length),
              label: l10n.profileStatFavoriteDestinations,
            ),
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
                  l10n.profileFootprints,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        repo.traveledDays > 0
                            ? l10n.profileDaysVisited(repo.traveledDays)
                            : l10n.profileDaysFromCompletedTrips,
                        style: text.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.profileTripsThisYear(repo.tripsThisYear),
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (repo.topDestination != null)
                  Text(
                    l10n.profileFavoriteDestination(repo.topDestination!),
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                if (repo.totalSpentAll > 0)
                  Text(
                    l10n.profileTotalSpent(
                      intl.NumberFormat.currency(
                        locale: l10n.localeName,
                        name: 'CNY',
                      ).format(repo.totalSpentAll),
                    ),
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
            l10n.profileFavorites,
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
          l10n.settingsPageTitle,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.restore_from_trash_outlined),
                title: Text(l10n.recycleBin),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecycleBinPage(),
                  ),
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: Text(l10n.profileSettingsAndData),
                subtitle: Text(l10n.profileSettingsSubtitle),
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
                title: Text(l10n.profileAccountChannel),
                subtitle: Text(
                  auth.backend == AuthBackend.remote
                      ? l10n.profileAccountCloud
                      : auth.backend == AuthBackend.local
                      ? l10n.profileAccountLocal
                      : l10n.profileAccountAuto,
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
                title: Text(l10n.profileXiaoyiIntegration),
                subtitle: Text(
                  nativeAvailable == null
                      ? l10n.profileChecking
                      : nativeAvailable!
                      ? l10n.profileAgentAvailable
                      : l10n.profileAgentUnsupported,
                ),
                trailing: IconButton(
                  tooltip: l10n.profileRecheck,
                  icon: const Icon(Icons.refresh),
                  onPressed: onRecheckAgent,
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.storage_outlined),
                title: Text(l10n.profileDataStorage),
                subtitle: Text(
                  repo.persisted
                      ? l10n.profileStoragePersisted
                      : l10n.profileStorageMemory,
                ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined),
                title: Text(l10n.profileClearTripsAndFavorites),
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
              title: l10n.profileLogoutConfirmTitle,
              content: l10n.profileLogoutConfirmContent,
              confirmLabel: l10n.profileLogoutAction,
            );
            if (ok) await auth.logout();
          },
          icon: const Icon(Icons.logout),
          label: Text(l10n.profileLogoutAction),
        ),
      ],
    );
  }
}

class _ProfilePassportEntry extends StatelessWidget {
  const _ProfilePassportEntry();

  @override
  Widget build(BuildContext context) => PassportCard(
    growth: AppScope.of(context).travelGrowth,
    onTap: () => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TravelPassportPage())),
  );
}
