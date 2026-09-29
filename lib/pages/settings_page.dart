import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tripwise/l10n/app_localizations.dart';
import '../models/data_transfer_failure.dart';
import '../models/models.dart';
import '../services/backup_archive_service.dart';
import '../services/trip_share_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';

String _transferFailureLabel(
  AppLocalizations l10n,
  DataTransferFailure failure,
) => switch (failure) {
  DataTransferFailure.storageUnavailable => l10n.transferStorageUnavailable,
  DataTransferFailure.unreadableImage ||
  DataTransferFailure.missingArchiveImage => l10n.transferPhotoUnavailable,
  DataTransferFailure.archiveCreateFailed => l10n.transferArchiveCreateFailed,
  DataTransferFailure.exportCancelled => l10n.transferExportCancelled,
  DataTransferFailure.writeFailed => l10n.transferWriteFailed,
  DataTransferFailure.exportFailed => l10n.transferExportFailed,
  DataTransferFailure.archiveNotSelected => l10n.transferArchiveNotSelected,
  DataTransferFailure.invalidArchiveSize => l10n.transferArchiveSizeInvalid,
  DataTransferFailure.duplicateArchiveEntry =>
    l10n.transferArchiveDuplicateFiles,
  DataTransferFailure.missingArchiveJson => l10n.transferArchiveJsonMissing,
  DataTransferFailure.invalidArchiveImage => l10n.transferArchivePhotoInvalid,
  DataTransferFailure.invalidArchiveFormat => l10n.transferArchiveInvalid,
  DataTransferFailure.readFailed => l10n.transferReadFailed,
  DataTransferFailure.importFailed => l10n.transferImportFailed,
  DataTransferFailure.invalidBackupObject ||
  DataTransferFailure.invalidBackupJson => l10n.transferJsonInvalid,
  DataTransferFailure.missingBackupData => l10n.transferJsonMissingData,
  DataTransferFailure.invalidBackupData ||
  DataTransferFailure.unreadableBackup => l10n.transferBackupInvalid,
  DataTransferFailure.missingShareTrip => l10n.transferShareMissingTrip,
  DataTransferFailure.invalidShareTrip => l10n.transferShareTripInvalid,
  DataTransferFailure.duplicateTripId => l10n.transferShareDuplicateTrip,
  DataTransferFailure.invalidShareBundle => l10n.transferShareInvalid,
  DataTransferFailure.unrecognizedShareBundle => l10n.transferShareUnreadable,
};

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<bool> _confirmSensitiveExport(
    BuildContext context,
    AppRepository repo,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int sensitiveCount = repo.trips.fold<int>(
      0,
      (int total, Trip trip) =>
          total + trip.documents.length + trip.emergencyContacts.length,
    );
    if (sensitiveCount == 0) return true;
    return confirmDialog(
      context,
      title: l10n.settingsExportSensitiveTitle,
      content: l10n.settingsSensitiveBackupWarning(sensitiveCount),
      confirmLabel: l10n.settingsContinueExport,
    );
  }

  Future<void> _showExport(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final bool proceed = await _confirmSensitiveExport(context, repo);
    if (!proceed || !context.mounted) return;
    final String json = repo.exportJson();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.settingsExportDataTitle),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.settingsCopiedJsonBackup)),
                );
              }
            },
            child: Text(l10n.settingsCopyJson),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonDone),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportArchive(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final bool proceed = await _confirmSensitiveExport(context, repo);
    if (!proceed || !context.mounted) return;
    final DataTransferFailure? failure = await BackupArchiveService.instance
        .exportToFile(repo);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.settingsArchiveExported
              : _transferFailureLabel(l10n, failure),
        ),
      ),
    );
  }

  Future<void> _showImportArchive(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool proceed = await confirmDialog(
      context,
      title: l10n.settingsImportArchiveTitle,
      content: l10n.settingsImportArchiveWarning,
      confirmLabel: l10n.settingsConfirmImport,
    );
    if (!proceed || !context.mounted) return;
    final DataTransferFailure? failure = await BackupArchiveService.instance
        .importFromFile(AppScope.of(context));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.settingsArchiveImported
              : _transferFailureLabel(l10n, failure),
        ),
      ),
    );
  }

  Future<void> _showImport(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextEditingController controller = TextEditingController();
    final String? content = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.settingsImportDataTitle),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: l10n.settingsPasteJsonBackup,
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.settingsValidateAndImport),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || !context.mounted) return;
    final DataTransferFailure? failure = await AppScope.of(
      context,
    ).importJson(content);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.settingsImportSucceeded
              : _transferFailureLabel(l10n, failure),
        ),
      ),
    );
  }

  Future<void> _showImportShareBundle(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextEditingController controller = TextEditingController();
    final String? content = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.settingsImportShareBundleTitle),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: l10n.settingsPasteTripShareBundle,
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.commonValidate),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || !context.mounted) return;

    TripShareBundle bundle;
    try {
      bundle = TripShareService.decodeBundle(content);
    } on FormatException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsInvalidShareBundle)),
        );
      }
      return;
    }
    final bool proceed = await confirmDialog(
      context,
      title: l10n.settingsConfirmImportTrip,
      content: [
        l10n.settingsImportBundleConfirmation(
          bundle.trip.title,
          bundle.trip.destination,
        ),
        if (bundle.includesSensitive) l10n.settingsImportBundleSensitiveWarning,
      ].join('\n\n'),
      confirmLabel: l10n.settingsConfirmImport,
    );
    if (!proceed || !context.mounted) return;
    final DataTransferFailure? failure = await AppScope.of(
      context,
    ).importShareBundle(content);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          failure == null
              ? l10n.settingsShareBundleImported
              : _transferFailureLabel(l10n, failure),
        ),
      ),
    );
  }

  Future<void> _showFeedback(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextEditingController controller = TextEditingController();
    final String? feedback = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.settingsFeedbackTitle),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: l10n.settingsFeedbackHint,
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.settingsCopyFeedback),
          ),
        ],
      ),
    );
    controller.dispose();
    if (feedback == null || feedback.trim().isEmpty || !context.mounted) return;
    await Clipboard.setData(ClipboardData(text: feedback.trim()));
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.settingsFeedbackCopied)));
    }
  }

  void _showAbout(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    showAboutDialog(
      context: context,
      applicationName: l10n.appTitle,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.explore_outlined),
      children: [
        Text(l10n.settingsAboutDescription),
        SizedBox(height: 12),
        Text(l10n.settingsAboutDataDescription),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPageTitle)),
      body: ListView(
        children: [
          _SettingsSectionTitle(l10n.settingsSectionApp),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsAboutApp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showAbout(context),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: Text(l10n.settingsFeedbackTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFeedback(context),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l10n.settingsLocalReminderTitle),
            subtitle: Text(
              repo.remindersEnabled
                  ? l10n.settingsRemindersEnabled
                  : l10n.settingsRemindersDisabled,
            ),
            value: repo.remindersEnabled,
            onChanged: repo.setRemindersEnabled,
          ),
          const Divider(height: 1),
          _SettingsSectionTitle(l10n.settingsSectionDataManagement),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: Text(l10n.settingsExportJsonTitle),
            subtitle: Text(l10n.settingsExportJsonSubtitle(repo.trips.length)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showExport(context),
          ),
          ListTile(
            leading: const Icon(Icons.archive_outlined),
            title: Text(l10n.settingsExportZipTitle),
            subtitle: Text(l10n.settingsExportZipSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showExportArchive(context),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(l10n.settingsImportJsonTitle),
            subtitle: Text(l10n.settingsImportJsonSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImport(context),
          ),
          ListTile(
            leading: const Icon(Icons.unarchive_outlined),
            title: Text(l10n.settingsImportZipTitle),
            subtitle: Text(l10n.settingsImportZipSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImportArchive(context),
          ),
          ListTile(
            leading: const Icon(Icons.move_to_inbox_outlined),
            title: Text(l10n.settingsImportShareTitle),
            subtitle: Text(l10n.settingsImportShareSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImportShareBundle(context),
          ),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: Text(l10n.settingsLocalStorageTitle),
            subtitle: Text(
              repo.persisted
                  ? l10n.settingsStorageSaved
                  : l10n.settingsStorageMemory,
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  const _SettingsSectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
