import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../services/recycle_bin_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';

class RecycleBinPage extends StatelessWidget {
  const RecycleBinPage({super.key});

  Future<void> _restore(BuildContext context, RecycledTrip item) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool restored = await AppScope.of(context).restoreTrip(item.trip.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          restored ? l10n.recycleRestored : l10n.recycleRestoreFailed,
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, RecycledTrip item) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await confirmDialog(
      context,
      title: l10n.recycleDeletePermanently,
      content: l10n.recycleDeleteConfirm(item.trip.title),
    );
    if (!confirmed || !context.mounted) return;
    final bool deleted = await AppScope.of(
      context,
    ).permanentlyDeleteTrip(item.trip.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(deleted ? l10n.recycleDeleted : l10n.recycleDeleteFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recycleBin)),
      body: repo.recycledTrips.isEmpty
          ? Center(child: Text(l10n.recycleEmpty))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: repo.recycledTrips.length,
              itemBuilder: (BuildContext context, int index) {
                final RecycledTrip item = repo.recycledTrips[index];
                return Card(
                  child: ListTile(
                    title: Text(item.trip.title),
                    subtitle: Text(
                      '${item.trip.destination} · ${DateFormat.yMd(l10n.localeName).add_Hm().format(item.deletedAt)}',
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: l10n.tripsActions,
                      onSelected: (String action) => action == 'restore'
                          ? _restore(context, item)
                          : _delete(context, item),
                      itemBuilder: (_) => <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'restore',
                          child: Text(l10n.recycleRestore),
                        ),
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Text(l10n.recycleDeletePermanently),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
