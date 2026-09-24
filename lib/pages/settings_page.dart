import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/backup_archive_service.dart';
import '../services/trip_share_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<bool> _confirmSensitiveExport(
    BuildContext context,
    AppRepository repo,
  ) async {
    final int sensitiveCount = repo.trips.fold<int>(
      0,
      (int total, Trip trip) =>
          total + trip.documents.length + trip.emergencyContacts.length,
    );
    if (sensitiveCount == 0) return true;
    return confirmDialog(
      context,
      title: '导出敏感资料',
      content: '备份中包含 $sensitiveCount 条证件或紧急联系人信息，请妥善保管。仍要继续吗?',
      confirmLabel: '继续导出',
    );
  }

  Future<void> _showExport(BuildContext context) async {
    final AppRepository repo = AppScope.of(context);
    final bool proceed = await _confirmSensitiveExport(context, repo);
    if (!proceed || !context.mounted) return;
    final String json = repo.exportJson();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('导出数据'),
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
                  const SnackBar(content: Text('数据已复制，可粘贴保存为备份文件')),
                );
              }
            },
            child: const Text('复制 JSON'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportArchive(BuildContext context) async {
    final AppRepository repo = AppScope.of(context);
    final bool proceed = await _confirmSensitiveExport(context, repo);
    if (!proceed || !context.mounted) return;
    final String? error = await BackupArchiveService.instance.exportToFile(
      repo,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '完整 ZIP 备份已导出')));
  }

  Future<void> _showImportArchive(BuildContext context) async {
    final bool proceed = await confirmDialog(
      context,
      title: '导入完整备份',
      content: '导入会替换当前所有行程、模板和收藏，并恢复备份中的照片。',
      confirmLabel: '确认导入',
    );
    if (!proceed || !context.mounted) return;
    final String? error = await BackupArchiveService.instance.importFromFile(
      AppScope.of(context),
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '完整备份已导入')));
  }

  Future<void> _showImport(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    final String? content = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('导入数据'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: '粘贴此前导出的 JSON',
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('校验并导入'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || !context.mounted) return;
    final String? error = await AppScope.of(context).importJson(content);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '数据导入成功')));
  }

  Future<void> _showImportShareBundle(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    final String? content = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('导入分享包'),
        content: SizedBox(
          width: 520,
          child: TextField(
            controller: controller,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: '粘贴行程分享包 JSON',
              alignLabelWithHint: true,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('校验'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (content == null || !context.mounted) return;

    TripShareBundle bundle;
    try {
      bundle = TripShareService.decodeBundle(content);
    } on FormatException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
      return;
    }
    final bool proceed = await confirmDialog(
      context,
      title: '确认导入行程',
      content:
          '将新增「${bundle.trip.title}」· ${bundle.trip.destination}，不会覆盖已有行程。'
          '${bundle.includesSensitive ? '\n\n该分享包包含证件或紧急联系人，请确认来源可信。' : ''}',
      confirmLabel: '确认导入',
    );
    if (!proceed || !context.mounted) return;
    final String? error = await AppScope.of(context).importShareBundle(content);
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(error ?? '分享包导入成功')));
  }

  Future<void> _showFeedback(BuildContext context) async {
    final TextEditingController controller = TextEditingController();
    final String? feedback = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('意见反馈'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: '告诉我们遇到的问题或想要的功能',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('复制反馈'),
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
      ).showSnackBar(const SnackBar(content: Text('反馈内容已复制，请粘贴到反馈渠道发送')));
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: '行程有谱',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.explore_outlined),
      children: const [
        Text('轻松规划、记录和分享每一段旅程。'),
        SizedBox(height: 12),
        Text('数据默认保存在设备本地，你可以在设置中备份或恢复。'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          const _SettingsSectionTitle('应用'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('关于行程有谱'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showAbout(context),
          ),
          ListTile(
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('意见反馈'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showFeedback(context),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: const Text('本地提醒状态'),
            subtitle: Text(
              repo.remindersEnabled ? '应用内显示截止日期和逾期提醒' : '已关闭应用内提醒提示',
            ),
            value: repo.remindersEnabled,
            onChanged: repo.setRemindersEnabled,
          ),
          const Divider(height: 1),
          const _SettingsSectionTitle('数据管理'),
          ListTile(
            leading: const Icon(Icons.upload_file_outlined),
            title: const Text('导出数据'),
            subtitle: Text('${repo.trips.length} 个行程 · JSON 备份'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showExport(context),
          ),
          ListTile(
            leading: const Icon(Icons.archive_outlined),
            title: const Text('导出 ZIP 备份'),
            subtitle: const Text('包含行程数据和已添加的图片'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showExportArchive(context),
          ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: const Text('导入数据'),
            subtitle: const Text('粘贴 JSON 备份并恢复行程与收藏'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImport(context),
          ),
          ListTile(
            leading: const Icon(Icons.unarchive_outlined),
            title: const Text('导入 ZIP 备份'),
            subtitle: const Text('恢复完整行程数据和图片'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImportArchive(context),
          ),
          ListTile(
            leading: const Icon(Icons.move_to_inbox_outlined),
            title: const Text('导入行程分享包'),
            subtitle: const Text('校验后新增单个行程，不覆盖已有数据'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showImportShareBundle(context),
          ),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: const Text('本地存储'),
            subtitle: Text(repo.persisted ? '已保存到设备沙箱' : '当前为内存模式'),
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
