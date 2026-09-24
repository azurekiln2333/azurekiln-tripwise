import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/seed_data.dart';
import '../models/models.dart';
import '../services/trip_planner_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import '../services/platform_bridge.dart';
import '../services/trip_intelligence_service.dart';
import '../services/trip_share_service.dart';
import 'trip_budget_tab.dart';
import 'daily_route_edit_page.dart';
import 'trip_edit_page.dart';
import 'trip_memories_tab.dart';

String activityTypeLabel(ActivityType type) {
  switch (type) {
    case ActivityType.sightseeing:
      return '游览';
    case ActivityType.transport:
      return '交通';
    case ActivityType.food:
      return '餐饮';
    case ActivityType.hotel:
      return '住宿';
    case ActivityType.shopping:
      return '购物';
    case ActivityType.free:
      return '自由';
    case ActivityType.location:
      return '地点';
  }
}

IconData activityTypeIcon(ActivityType type) {
  switch (type) {
    case ActivityType.sightseeing:
      return Icons.photo_camera_outlined;
    case ActivityType.transport:
      return Icons.directions_transit_outlined;
    case ActivityType.food:
      return Icons.restaurant_outlined;
    case ActivityType.hotel:
      return Icons.hotel_outlined;
    case ActivityType.shopping:
      return Icons.shopping_bag_outlined;
    case ActivityType.free:
      return Icons.self_improvement_outlined;
    case ActivityType.location:
      return Icons.place_outlined;
  }
}

String bookingTypeLabel(BookingType type) {
  switch (type) {
    case BookingType.flight:
      return '机票';
    case BookingType.hotel:
      return '酒店';
    case BookingType.train:
      return '车票';
    case BookingType.other:
      return '其他';
  }
}

IconData bookingTypeIcon(BookingType type) {
  switch (type) {
    case BookingType.flight:
      return Icons.flight;
    case BookingType.hotel:
      return Icons.hotel;
    case BookingType.train:
      return Icons.train;
    case BookingType.other:
      return Icons.confirmation_number;
  }
}

String moodLabel(Mood mood) {
  switch (mood) {
    case Mood.okay:
      return '😐 一般';
    case Mood.fine:
      return '🙂 还行';
    case Mood.happy:
      return '😄 开心';
    case Mood.surprised:
      return '🤩 惊喜';
    case Mood.unforgettable:
      return '🥹 难忘';
  }
}

String milestoneKindLabel(MilestoneKind kind) {
  switch (kind) {
    case MilestoneKind.document:
      return '证件';
    case MilestoneKind.visa:
      return '签证';
    case MilestoneKind.insurance:
      return '保险';
    case MilestoneKind.payment:
      return '支付';
    case MilestoneKind.departure:
      return '出发';
    case MilestoneKind.custom:
      return '自定义';
  }
}

IconData milestoneKindIcon(MilestoneKind kind) {
  switch (kind) {
    case MilestoneKind.document:
      return Icons.badge_outlined;
    case MilestoneKind.visa:
      return Icons.assignment_outlined;
    case MilestoneKind.insurance:
      return Icons.shield_outlined;
    case MilestoneKind.payment:
      return Icons.account_balance_wallet_outlined;
    case MilestoneKind.departure:
      return Icons.flight_takeoff_outlined;
    case MilestoneKind.custom:
      return Icons.flag_outlined;
  }
}

/// 行程详情:行程单(按天)、预订、待办、行李、预算、日记 + 同行人。
class TripDetailPage extends StatelessWidget {
  const TripDetailPage({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(tripId);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.explore_off_outlined,
          title: '行程不存在',
          message: '这条行程可能已被删除。',
        ),
      );
    }
    return DefaultTabController(
      length: 9,
      child: Scaffold(
        appBar: AppBar(
          title: Text(trip.title),
          actions: [
            IconButton(
              tooltip: '复制分享文本',
              icon: const Icon(Icons.ios_share_outlined),
              onPressed: () => showTripShareOptions(context, trip),
            ),
            IconButton(
              tooltip: '编辑行程',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TripEditPage(tripId: trip.id),
                ),
              ),
            ),
            IconButton(
              tooltip: '删除行程',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final bool ok = await confirmDialog(
                  context,
                  title: '删除行程',
                  content: '确定删除「${trip.title}」吗?行程单、预订、待办与行李清单会一并删除。',
                );
                if (!ok || !context.mounted) return;
                repo.deleteTrip(trip.id);
                Navigator.of(context).pop();
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: '行程单'),
              Tab(text: '预订'),
              Tab(text: '待办'),
              Tab(text: '行李'),
              Tab(text: '预算'),
              Tab(text: '日记'),
              Tab(text: '准备'),
              Tab(text: '资料'),
              Tab(text: '回忆'),
            ],
          ),
        ),
        body: Column(
          children: [
            _MembersBar(tripId: tripId),
            Expanded(
              child: TabBarView(
                children: [
                  _ItineraryTab(tripId: tripId),
                  _BookingsTab(tripId: tripId),
                  _TodoTab(tripId: tripId),
                  _PackingTab(tripId: tripId),
                  _BudgetHost(tripId: tripId),
                  _JournalTab(tripId: tripId),
                  _PreparationTab(tripId: tripId),
                  _TravelInfoTab(tripId: tripId),
                  MemoriesTab(tripId: tripId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showTripShareOptions(BuildContext context, Trip trip) async {
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.short_text_outlined),
            title: const Text('短摘要'),
            subtitle: const Text('适合聊天窗口快速分享'),
            onTap: () => Navigator.of(sheetContext).pop('short'),
          ),
          ListTile(
            leading: const Icon(Icons.subject_outlined),
            title: const Text('完整文本'),
            subtitle: const Text('包含每日安排、统计和回忆文字'),
            onTap: () => Navigator.of(sheetContext).pop('full'),
          ),
          ListTile(
            leading: const Icon(Icons.data_object_outlined),
            title: const Text('安全分享包'),
            subtitle: const Text('JSON 格式，默认不包含证件和紧急联系人'),
            onTap: () => Navigator.of(sheetContext).pop('bundle'),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final String content = switch (choice) {
    'short' => TripShareService.shortText(trip),
    'bundle' => TripShareService.encodeBundle(trip),
    _ => TripShareService.fullText(trip),
  };
  bool shared = false;
  try {
    await PlatformBridge.shareText(title: trip.title, text: content);
    shared = true;
  } on MissingPluginException {
    // 非 HarmonyOS 平台使用剪贴板作为分享降级。
  } on PlatformException {
    // 系统分享面板取消或不可用时仍保留文本复制能力。
  }
  if (!shared) await Clipboard.setData(ClipboardData(text: content));
  if (context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(shared ? '已打开系统分享面板' : '内容已复制')));
  }
}

/// 同行人条(有成员时展示)。
class _MembersBar extends StatelessWidget {
  const _MembersBar({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final Trip trip = AppScope.of(context).tripById(tripId)!;
    if (trip.members.isEmpty) return const SizedBox.shrink();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      color: colors.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.group_outlined, size: 16, color: colors.onSurfaceVariant),
          const SizedBox(width: 2),
          for (final String member in trip.members)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                member,
                style: text.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------- 出发准备 ----------

class _PreparationTab extends StatelessWidget {
  const _PreparationTab({required this.tripId});

  final String tripId;

  Future<void> _addDialog(BuildContext context, Trip trip) async {
    final (String, DateTime, MilestoneKind, String?)? input =
        await showDialog<(String, DateTime, MilestoneKind, String?)>(
          context: context,
          builder: (_) => _MilestoneDialog(initialDate: trip.startDate),
        );
    if (input == null || !context.mounted) return;
    AppScope.of(context).addMilestone(
      trip.id,
      title: input.$1,
      dueDate: input.$2,
      kind: input.$3,
      note: input.$4,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int done = trip.milestones.where((TripMilestone m) => m.done).length;
    final DateTime today = DateTime.now().withoutTime();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                trip.milestones.isEmpty
                    ? '出发准备清单'
                    : '已完成 $done / ${trip.milestones.length} 项',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: '添加准备事项',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _addDialog(context, trip),
            ),
          ],
        ),
        if (trip.milestones.isEmpty)
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('把证件、签证、保险和出发检查集中在这里。'),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => repo.addDefaultMilestones(trip.id),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: const Text('生成基础清单'),
                  ),
                ],
              ),
            ),
          ),
        if (trip.milestones.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: done / trip.milestones.length,
              minHeight: 7,
            ),
          ),
          const SizedBox(height: 10),
          ...trip.milestones.map((TripMilestone milestone) {
            final bool overdue =
                !milestone.done && milestone.dueDate.isBefore(today);
            return Dismissible(
              key: ValueKey<String>(milestone.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removeMilestone(trip.id, milestone.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: CheckboxListTile(
                  value: milestone.done,
                  onChanged: (_) => repo.toggleMilestone(trip.id, milestone.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  secondary: Icon(
                    milestoneKindIcon(milestone.kind),
                    color: overdue ? colors.error : colors.primary,
                  ),
                  title: Text(
                    milestone.title,
                    style: text.bodyMedium?.copyWith(
                      decoration: milestone.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  subtitle: Text(
                    '${milestoneKindLabel(milestone.kind)} · 截止 ${milestone.dueDate.year}/${milestone.dueDate.month}/${milestone.dueDate.day}'
                    '${overdue ? ' · 已逾期' : ''}'
                    '${milestone.note == null ? '' : ' · ${milestone.note}'}',
                    style: text.labelSmall?.copyWith(
                      color: overdue ? colors.error : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _MilestoneDialog extends StatefulWidget {
  const _MilestoneDialog({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_MilestoneDialog> createState() => _MilestoneDialogState();
}

class _MilestoneDialogState extends State<_MilestoneDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late DateTime _dueDate;
  MilestoneKind _kind = MilestoneKind.custom;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _dueDate = widget.initialDate.withoutTime();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? value = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _dueDate = value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加准备事项'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '事项名称',
                hintText: '例如:确认护照有效期',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MilestoneKind>(
              initialValue: _kind,
              decoration: const InputDecoration(labelText: '事项类型'),
              items: MilestoneKind.values
                  .map(
                    (MilestoneKind kind) => DropdownMenuItem<MilestoneKind>(
                      value: kind,
                      child: Text(milestoneKindLabel(kind)),
                    ),
                  )
                  .toList(),
              onChanged: (MilestoneKind? value) {
                if (value != null) setState(() => _kind = value);
              },
            ),
            const SizedBox(height: 4),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('截止日期'),
              subtitle: Text(
                '${_dueDate.year}/${_dueDate.month}/${_dueDate.day}',
              ),
              onTap: _pickDate,
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: '备注(可选)'),
            ),
            if (_errorText != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = '请填写事项名称');
              return;
            }
            Navigator.of(context).pop((
              title,
              _dueDate,
              _kind,
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

// ---------- 资料与紧急联系人 ----------

class _TravelInfoTab extends StatefulWidget {
  const _TravelInfoTab({required this.tripId});

  final String tripId;

  @override
  State<_TravelInfoTab> createState() => _TravelInfoTabState();
}

class _TravelInfoTabState extends State<_TravelInfoTab> {
  final Set<String> _revealed = <String>{};

  Future<void> _addDocument(BuildContext context) async {
    final (String, String, String, DateTime?, String?)? result =
        await showDialog<(String, String, String, DateTime?, String?)>(
          context: context,
          builder: (_) => const _DocumentDialog(),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addTravelDocument(
      widget.tripId,
      kind: result.$1,
      label: result.$2,
      value: result.$3,
      expiry: result.$4,
      note: result.$5,
    );
  }

  Future<void> _addContact(BuildContext context) async {
    final (String, String, String, String?)? result =
        await showDialog<(String, String, String, String?)>(
          context: context,
          builder: (_) => const _ContactDialog(),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addEmergencyContact(
      widget.tripId,
      name: result.$1,
      relationship: result.$2,
      phone: result.$3,
      note: result.$4,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(widget.tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '证件与保险',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: '添加资料',
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _addDocument(context),
            ),
          ],
        ),
        Text(
          '资料只保存在本地，分享短文本不会包含这些内容。',
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        if (trip.documents.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('还没有敏感资料'),
              subtitle: Text('可记录护照、签证、保险单号和有效期。'),
            ),
          )
        else
          ...trip.documents.map(
            (TravelDocument document) => Dismissible(
              key: ValueKey<String>(document.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) =>
                  repo.removeTravelDocument(widget.tripId, document.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(document.label),
                  subtitle: Text(
                    '${document.kind} · ${_revealed.contains(document.id) ? document.value : document.maskedValue}'
                    '${document.expiry == null ? '' : ' · 有效期 ${document.expiry!.year}/${document.expiry!.month}/${document.expiry!.day}'}',
                  ),
                  trailing: IconButton(
                    tooltip: _revealed.contains(document.id) ? '隐藏内容' : '显示内容',
                    icon: Icon(
                      _revealed.contains(document.id)
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() {
                      if (!_revealed.add(document.id)) {
                        _revealed.remove(document.id);
                      }
                    }),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                '紧急联系人',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: '添加联系人',
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: () => _addContact(context),
            ),
          ],
        ),
        if (trip.emergencyContacts.isEmpty)
          const Card(
            child: ListTile(
              leading: Icon(Icons.contact_phone_outlined),
              title: Text('还没有紧急联系人'),
              subtitle: Text('建议添加家人、领队或保险救援电话。'),
            ),
          )
        else
          ...trip.emergencyContacts.map(
            (EmergencyContact contact) => Dismissible(
              key: ValueKey<String>(contact.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) =>
                  repo.removeEmergencyContact(widget.tripId, contact.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const Icon(Icons.contact_phone_outlined),
                  title: Text('${contact.name} · ${contact.relationship}'),
                  subtitle: Text(_maskedPhone(contact.phone)),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _maskedPhone(String value) {
    final String trimmed = value.trim();
    if (trimmed.length <= 4) return '••••';
    return '${trimmed.substring(0, 3)}••••${trimmed.substring(trimmed.length - 2)}';
  }
}

class _DocumentDialog extends StatefulWidget {
  const _DocumentDialog();

  @override
  State<_DocumentDialog> createState() => _DocumentDialogState();
}

class _DocumentDialogState extends State<_DocumentDialog> {
  final TextEditingController _kindController = TextEditingController(
    text: '护照',
  );
  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _expiry;
  String? _errorText;

  @override
  void dispose() {
    _kindController.dispose();
    _labelController.dispose();
    _valueController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final DateTime? value = await showDatePicker(
      context: context,
      initialDate: _expiry ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _expiry = value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加敏感资料'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _kindController,
              decoration: const InputDecoration(labelText: '类型'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _labelController,
              decoration: const InputDecoration(
                labelText: '名称',
                hintText: '例如:我的护照',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _valueController,
              obscureText: true,
              decoration: const InputDecoration(labelText: '号码/保单号'),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('有效期(可选)'),
              subtitle: Text(
                _expiry == null
                    ? '未设置'
                    : '${_expiry!.year}/${_expiry!.month}/${_expiry!.day}',
              ),
              onTap: _pickExpiry,
            ),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: '备注(可选)'),
            ),
            if (_errorText != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
            final String label = _labelController.text.trim();
            final String value = _valueController.text.trim();
            if (label.isEmpty || value.isEmpty) {
              setState(() => _errorText = '请填写名称和号码');
              return;
            }
            Navigator.of(context).pop((
              _kindController.text.trim(),
              label,
              value,
              _expiry,
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _relationshipController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _relationshipController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加紧急联系人'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(labelText: '姓名'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _relationshipController,
              decoration: const InputDecoration(
                labelText: '关系',
                hintText: '例如:家人/领队',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: '电话'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: '备注(可选)'),
            ),
            if (_errorText != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _errorText!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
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
            final String name = _nameController.text.trim();
            final String phone = _phoneController.text.trim();
            if (name.isEmpty || phone.isEmpty) {
              setState(() => _errorText = '请填写姓名和电话');
              return;
            }
            Navigator.of(context).pop((
              name,
              _relationshipController.text.trim().isEmpty
                  ? '联系人'
                  : _relationshipController.text.trim(),
              phone,
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

// ---------- 行程单 ----------

class _ItineraryTab extends StatelessWidget {
  const _ItineraryTab({required this.tripId});

  final String tripId;

  Future<void> _editDayRoute(
    BuildContext context,
    Trip trip,
    int dayIndex,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => DailyRouteEditPage(tripId: trip.id, dayIndex: dayIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        _TripInsightsCard(trip: trip),
        for (int day = 0; day < trip.dayCount; day++)
          _DaySection(
            trip: trip,
            dayIndex: day,
            date: trip.startDate.add(Duration(days: day)),
            onAdd: () => _editDayRoute(context, trip, day),
          ),
        if (trip.activities.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '还没有安排,点每天的“添加”开始规划吧。',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _TripInsightsCard extends StatelessWidget {
  const _TripInsightsCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final List<TripInsight> insights = TripIntelligenceService.analyze(trip);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool hasBusyDay = trip.activities.any(
      (Activity activity) => trip.activitiesOf(activity.dayIndex).length >= 5,
    );
    return Card(
      color: colors.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  '智能检查',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                Text(
                  '仅基于本地数据',
                  style: text.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...insights
                .take(4)
                .map(
                  (TripInsight insight) => Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _insightIcon(insight.severity),
                          size: 17,
                          color: _insightColor(colors, insight.severity),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            '${insight.title} · ${insight.detail}',
                            style: text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (trip.milestones.isEmpty || hasBusyDay) ...[
              const SizedBox(height: 5),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (trip.milestones.isEmpty)
                    FilledButton.tonalIcon(
                      onPressed: () => repo.addDefaultMilestones(trip.id),
                      icon: const Icon(Icons.checklist_outlined, size: 17),
                      label: const Text('生成准备清单'),
                    ),
                  if (hasBusyDay)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          repo.applyPaceMode(trip.id, comfortable: true),
                      icon: const Icon(Icons.spa_outlined, size: 17),
                      label: const Text('调整为舒适节奏'),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _insightIcon(TripInsightSeverity severity) {
    switch (severity) {
      case TripInsightSeverity.info:
        return Icons.info_outline;
      case TripInsightSeverity.warning:
        return Icons.warning_amber_outlined;
      case TripInsightSeverity.urgent:
        return Icons.error_outline;
    }
  }

  static Color _insightColor(ColorScheme colors, TripInsightSeverity severity) {
    switch (severity) {
      case TripInsightSeverity.info:
        return colors.primary;
      case TripInsightSeverity.warning:
        return colors.tertiary;
      case TripInsightSeverity.urgent:
        return colors.error;
    }
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({
    required this.trip,
    required this.dayIndex,
    required this.date,
    required this.onAdd,
  });

  final Trip trip;
  final int dayIndex;
  final DateTime date;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Activity> items = trip.activitiesOf(dayIndex);
    final List<TripConflict> conflicts = TripPlannerService.conflictsForDay(
      trip,
      dayIndex,
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '第${dayIndex + 1}天 · ${date.month}/${date.day}',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: '编辑当天路线',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onAdd,
                ),
                if (trip.dayCount > 1)
                  PopupMenuButton<int>(
                    tooltip: '对调当天路线',
                    icon: const Icon(Icons.swap_vert),
                    onSelected: (int targetDay) =>
                        repo.swapDayActivities(trip.id, dayIndex, targetDay),
                    itemBuilder: (BuildContext context) => [
                      for (
                        int targetDay = 0;
                        targetDay < trip.dayCount;
                        targetDay++
                      )
                        PopupMenuItem<int>(
                          value: targetDay,
                          enabled: targetDay != dayIndex,
                          child: Text('与第${targetDay + 1}天对调路线'),
                        ),
                    ],
                  ),
              ],
            ),
            if (conflicts.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_outlined,
                      size: 18,
                      color: colors.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        conflicts.map((TripConflict c) => c.message).join('；'),
                        style: text.bodySmall?.copyWith(
                          color: colors.onErrorContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
                child: Text(
                  '暂无安排',
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                itemCount: items.length,
                onReorder: (int oldIndex, int newIndex) => repo
                    .reorderActivities(trip.id, dayIndex, oldIndex, newIndex),
                itemBuilder: (BuildContext context, int index) {
                  final Activity a = items[index];
                  final TripPlace? place = trip.placeFor(a);
                  final ActivityType type = place?.type ?? a.type;
                  final String title = place?.name ?? a.title;
                  final String? description = place == null
                      ? a.description
                      : place.description;
                  final String? locationTag = place == null
                      ? a.locationTag
                      : place.locationTag;
                  final String? address = place == null
                      ? a.address
                      : place.address;
                  final TicketInfo? ticketInfo =
                      place?.ticketInfo ?? a.ticketInfo;
                  final bool hasVisibleTicketInfo =
                      ticketInfo != null &&
                      (ticketInfo.price != null ||
                          ticketInfo.validFrom != null ||
                          ticketInfo.validUntil != null ||
                          ticketInfo.photoPaths.isNotEmpty);
                  final String transportRoute = [
                    if (a.fromLocation?.isNotEmpty == true) a.fromLocation!,
                    if (a.toLocation?.isNotEmpty == true) a.toLocation!,
                  ].join(' → ');
                  final String transportTimes = [
                    if (a.departureTime?.isNotEmpty == true)
                      '${a.departureTime} 出发',
                    if (a.arrivalTime?.isNotEmpty == true)
                      '${a.arrivalTime} 到达',
                  ].join(' · ');
                  return Dismissible(
                    key: ValueKey<String>(a.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 18),
                      color: colors.errorContainer,
                      child: Icon(
                        Icons.delete_outline,
                        color: colors.onErrorContainer,
                      ),
                    ),
                    onDismissed: (_) => repo.removeActivity(trip.id, a.id),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      leading: SizedBox(
                        width: 54,
                        child: Row(
                          children: [
                            ReorderableDragStartListener(
                              index: index,
                              child: const Icon(Icons.drag_handle, size: 18),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircleAvatar(
                                    radius: 11,
                                    backgroundColor: colors.primaryContainer,
                                    child: Text(
                                      '${index + 1}',
                                      style: text.labelSmall,
                                    ),
                                  ),
                                  if (index < items.length - 1)
                                    Container(
                                      width: 2,
                                      height: 24,
                                      color: colors.outlineVariant,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: PopupMenuButton<int>(
                        tooltip: '移动到其他天',
                        icon: const Icon(Icons.more_vert),
                        onSelected: (int targetDay) =>
                            repo.moveActivity(trip.id, a.id, targetDay),
                        itemBuilder: (BuildContext context) => [
                          for (
                            int targetDay = 0;
                            targetDay < trip.dayCount;
                            targetDay++
                          )
                            PopupMenuItem<int>(
                              value: targetDay,
                              enabled: targetDay != dayIndex,
                              child: Text('移动到第${targetDay + 1}天'),
                            ),
                        ],
                      ),
                      title: Row(
                        children: [
                          Tooltip(
                            message: activityTypeLabel(type),
                            child: Icon(
                              activityTypeIcon(type),
                              size: 20,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              style: text.bodyMedium?.copyWith(
                                decoration: a.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: a.done
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle:
                          (a.time != null ||
                              a.note != null ||
                              (type == ActivityType.location &&
                                  locationTag != null) ||
                              description != null ||
                              (type == ActivityType.sightseeing &&
                                  hasVisibleTicketInfo) ||
                              a.transitMode != null ||
                              a.transitNote != null ||
                              transportRoute.isNotEmpty ||
                              a.vehicleNumber != null ||
                              transportTimes.isNotEmpty ||
                              address != null ||
                              a.checkInTime != null ||
                              a.checkOutTime != null)
                          ? Padding(
                              padding: const EdgeInsets.only(top: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (a.time != null || a.note != null)
                                    Text(
                                      [
                                        if (a.time != null) a.time!,
                                        if (a.note != null) a.note!,
                                      ].join(' · '),
                                      style: text.labelSmall,
                                    ),
                                  if (description != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        description,
                                        style: text.bodySmall,
                                      ),
                                    ),
                                  if (type == ActivityType.sightseeing &&
                                      hasVisibleTicketInfo)
                                    _TicketSummary(ticketInfo: ticketInfo),
                                  if (type == ActivityType.location &&
                                      locationTag != null)
                                    _RouteDetail(
                                      icon: Icons.local_offer_outlined,
                                      text: locationTag,
                                    ),
                                  if ((type == ActivityType.location ||
                                          type == ActivityType.sightseeing) &&
                                      address?.trim().isNotEmpty == true)
                                    _RouteDetail(
                                      icon: Icons.location_on_outlined,
                                      text: address!,
                                    ),
                                  if (a.type == ActivityType.transport &&
                                      (transportRoute.isNotEmpty ||
                                          a.vehicleNumber != null ||
                                          transportTimes.isNotEmpty))
                                    _RouteDetail(
                                      icon: Icons.directions_transit,
                                      text: [
                                        if (transportRoute.isNotEmpty)
                                          transportRoute,
                                        if (a.vehicleNumber != null)
                                          a.vehicleNumber!,
                                        if (transportTimes.isNotEmpty)
                                          transportTimes,
                                      ].join(' · '),
                                    ),
                                  if (a.type == ActivityType.hotel &&
                                      (address != null ||
                                          a.checkInTime != null ||
                                          a.checkOutTime != null))
                                    _RouteDetail(
                                      icon: Icons.hotel_outlined,
                                      text: [
                                        ?address,
                                        if (a.checkInTime != null)
                                          '入住 ${a.checkInTime}',
                                        if (a.checkOutTime != null)
                                          '退房 ${a.checkOutTime}',
                                      ].join(' · '),
                                    ),
                                  if (a.transitMode != null ||
                                      a.transitNote != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.subdirectory_arrow_right,
                                            size: 16,
                                            color: colors.primary,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              [
                                                if (a.transitMode != null)
                                                  a.transitMode!,
                                                if (a.transitNote != null)
                                                  a.transitNote!,
                                              ].join(' · '),
                                              style: text.labelSmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : null,
                      onTap: () => repo.toggleActivity(trip.id, a.id),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _RouteDetail extends StatelessWidget {
  const _RouteDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.labelSmall),
        ),
      ],
    ),
  );
}

class _TicketSummary extends StatelessWidget {
  const _TicketSummary({required this.ticketInfo});

  final TicketInfo ticketInfo;

  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final String currency = ticketInfo.currency.trim();
    final String price = ticketInfo.price?.toStringAsFixed(2) ?? '';
    final String priceLabel = currency.isEmpty ? price : '$currency $price';
    final List<String> details = [
      if (ticketInfo.price != null) '票价 $priceLabel',
      if (ticketInfo.validFrom != null || ticketInfo.validUntil != null)
        '有效期 ${ticketInfo.validFrom == null ? '不限' : _date(ticketInfo.validFrom!)}'
            ' 至 ${ticketInfo.validUntil == null ? '不限' : _date(ticketInfo.validUntil!)}',
      if (ticketInfo.photoPaths.isNotEmpty)
        '${ticketInfo.photoPaths.length} 张门票照片',
    ];
    if (details.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 16,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              details.join(' · '),
              softWrap: true,
              overflow: TextOverflow.clip,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityDialog extends StatefulWidget {
  const _ActivityDialog({required this.dayIndex});

  final int dayIndex;

  @override
  State<_ActivityDialog> createState() => _ActivityDialogState();
}

class _ActivityDialogState extends State<_ActivityDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  ActivityType _type = ActivityType.sightseeing;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _timeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text('第${widget.dayIndex + 1}天 · 新增安排'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 0,
              children: ActivityType.values
                  .map(
                    (ActivityType t) => ChoiceChip(
                      label: Text(activityTypeLabel(t)),
                      avatar: Icon(activityTypeIcon(t), size: 15),
                      selected: _type == t,
                      onSelected: (bool _) => setState(() => _type = t),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '内容',
                hintText: '例如:清水寺 / 午餐 / 机场大巴',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _timeController,
              decoration: const InputDecoration(
                labelText: '时间(可选)',
                hintText: '上午 / 14:00',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: '备注(可选)',
                hintText: '预约号 / 开门时间 / 想吃的东西',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: text.bodySmall?.copyWith(color: colors.error),
              ),
            ],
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
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = '请填写安排内容');
              return;
            }
            Navigator.of(context).pop((
              widget.dayIndex,
              title,
              _timeController.text.trim().isEmpty
                  ? null
                  : _timeController.text.trim(),
              _type,
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

// ---------- 预订 ----------

class _BookingsTab extends StatelessWidget {
  const _BookingsTab({required this.tripId});

  final String tripId;

  Future<void> _addDialog(BuildContext context, Trip trip) async {
    final AppRepository repo = AppScope.of(context);
    final (
      BookingType,
      String,
      String?,
      String?,
      DateTime?,
      DateTime?,
      String?,
    )?
    input =
        await showDialog<
          (BookingType, String, String?, String?, DateTime?, DateTime?, String?)
        >(
          context: context,
          builder: (BuildContext context) => const _BookingDialog(),
        );
    if (input == null) return;
    repo.addBooking(
      trip.id,
      type: input.$1,
      title: input.$2,
      provider: input.$3,
      confirmationNo: input.$4,
      start: input.$5,
      end: input.$6,
      note: input.$7,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _addDialog(context, trip),
          icon: const Icon(Icons.add),
          label: const Text('添加预订'),
        ),
        const SizedBox(height: 12),
        if (trip.bookings.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              '把机票、酒店、车票的确认号记在这里,出发前一目了然。',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...trip.bookings.map(
            (Booking b) => Dismissible(
              key: ValueKey<String>(b.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removeBooking(trip.id, b.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      bookingTypeIcon(b.type),
                      color: colors.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                  title: Text(b.title),
                  subtitle: Text(
                    [
                      bookingTypeLabel(b.type),
                      if (b.provider != null) b.provider!,
                      if (b.confirmationNo != null) '确认号 ${b.confirmationNo!}',
                      if (b.start != null)
                        '${b.start!.year}/${b.start!.month}/${b.start!.day}'
                            '${b.end != null && b.end != b.start ? ' - ${b.end!.month}/${b.end!.day}' : ''}',
                      if (b.note != null) b.note!,
                    ].join(' · '),
                    style: text.labelSmall,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _BookingDialog extends StatefulWidget {
  const _BookingDialog();

  @override
  State<_BookingDialog> createState() => _BookingDialogState();
}

class _BookingDialogState extends State<_BookingDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _providerController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  BookingType _type = BookingType.flight;
  DateTime? _start;
  DateTime? _end;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _providerController.dispose();
    _confirmationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _start ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end != null && _end!.isBefore(_start!)) _end = picked;
      } else {
        _end = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('添加预订'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SegmentedButton<BookingType>(
              segments: BookingType.values
                  .map(
                    (BookingType t) => ButtonSegment(
                      value: t,
                      label: Text(bookingTypeLabel(t)),
                    ),
                  )
                  .toList(),
              selected: {_type},
              onSelectionChanged: (Set<BookingType> s) =>
                  setState(() => _type = s.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '标题',
                hintText: '例如:MU5137 浦东-大阪',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _providerController,
              decoration: const InputDecoration(
                labelText: '航司/平台(可选)',
                hintText: '例如:东航 / 携程',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmationController,
              decoration: const InputDecoration(
                labelText: '确认号(可选)',
                hintText: 'PNR / 订单号',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickDate(isStart: true),
                    child: Text(
                      _start == null
                          ? '选择日期'
                          : '${_start!.month}/${_start!.day}',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickDate(isStart: false),
                    child: Text(
                      _end == null ? '结束(可选)' : '${_end!.month}/${_end!.day}',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: '备注(可选)',
                hintText: '值机柜台 / 入住时间',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: text.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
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
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = '请填写标题');
              return;
            }
            Navigator.of(context).pop((
              _type,
              title,
              _providerController.text.trim(),
              _confirmationController.text.trim(),
              _start,
              _end,
              _noteController.text.trim(),
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

// ---------- 待办 ----------

class _TodoTab extends StatelessWidget {
  const _TodoTab({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        FilledButton.tonalIcon(
          onPressed: () async {
            final String? title = await inputDialog(
              context,
              title: '新增待办',
              hint: '例如:预订酒店',
            );
            if (title != null) repo.addTodo(tripId, title);
          },
          icon: const Icon(Icons.add),
          label: const Text('添加待办'),
        ),
        const SizedBox(height: 12),
        if (trip.todos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              '没有待办事项,出行前把机票、酒店、签证都记在这里。',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...trip.todos.map(
            (Todo t) => Dismissible(
              key: ValueKey<String>(t.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removeTodo(tripId, t.id),
              child: CheckboxListTile(
                value: t.done,
                onChanged: (_) => repo.toggleTodo(tripId, t.id),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  t.title,
                  style: text.bodyMedium?.copyWith(
                    decoration: t.done ? TextDecoration.lineThrough : null,
                    color: t.done ? colors.onSurfaceVariant : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------- 行李 ----------

class _PackingTab extends StatelessWidget {
  const _PackingTab({required this.tripId});

  final String tripId;

  Future<void> _pickTemplate(BuildContext context) async {
    final AppRepository repo = AppScope.of(context);
    final String? template = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        title: const Text('选择清单模板'),
        children: kPackingTemplates.keys
            .map(
              (String name) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(name),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (template != null) repo.fillPackingFromTemplate(tripId, template);
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int done = trip.packing.where((PackItem p) => p.done).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _pickTemplate(context),
                icon: const Icon(Icons.auto_fix_high_outlined),
                label: const Text('按模板生成'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () async {
                  final String? name = await inputDialog(
                    context,
                    title: '添加行李',
                    hint: '例如:泳衣',
                  );
                  if (name != null) repo.addPackingItem(tripId, name);
                },
                icon: const Icon(Icons.add),
                label: const Text('手动添加'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (trip.packing.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              '已备 $done / ${trip.packing.length} 件',
              style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ),
        if (trip.packing.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              '行李清单是空的,先按模板生成一份吧(通用/海岛/徒步/冬季…)',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...trip.packing.map(
            (PackItem p) => Dismissible(
              key: ValueKey<String>(p.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removePackingItem(tripId, p.id),
              child: CheckboxListTile(
                value: p.done,
                onChanged: (_) => repo.togglePackingItem(tripId, p.id),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  p.name,
                  style: text.bodyMedium?.copyWith(
                    decoration: p.done ? TextDecoration.lineThrough : null,
                    color: p.done ? colors.onSurfaceVariant : colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ---------- 预算 ----------

class _BudgetHost extends StatelessWidget {
  const _BudgetHost({required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final Trip trip = AppScope.of(context).tripById(tripId)!;
    return BudgetTab(trip: trip);
  }
}

// ---------- 日记 ----------

class _JournalTab extends StatelessWidget {
  const _JournalTab({required this.tripId});

  final String tripId;

  Future<void> _addDialog(BuildContext context, Trip trip) async {
    final AppRepository repo = AppScope.of(context);
    final (int, String?, String, Mood)? input =
        await showDialog<(int, String?, String, Mood)>(
          context: context,
          builder: (BuildContext context) =>
              _JournalDialog(dayCount: trip.dayCount),
        );
    if (input == null) return;
    repo.addJournalEntry(
      trip.id,
      dayIndex: input.$1,
      title: input.$2,
      text: input.$3,
      mood: input.$4,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<JournalEntry> entries = List<JournalEntry>.of(trip.journal)
      ..sort(
        (JournalEntry a, JournalEntry b) => b.createdAt.compareTo(a.createdAt),
      );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _addDialog(context, trip),
          icon: const Icon(Icons.edit_note_outlined),
          label: const Text('写一篇'),
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              '旅行中随手记两笔,回来就是一本回忆录。',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...entries.map(
            (JournalEntry j) => Dismissible(
              key: ValueKey<String>(j.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: colors.errorContainer,
                child: Icon(
                  Icons.delete_outline,
                  color: colors.onErrorContainer,
                ),
              ),
              onDismissed: (_) => repo.removeJournalEntry(tripId, j.id),
              child: Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(moodLabel(j.mood), style: text.titleSmall),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '第${j.dayIndex + 1}天'
                              '${j.title != null ? ' · ${j.title!}' : ''}',
                              style: text.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(j.text, style: text.bodyMedium),
                      const SizedBox(height: 6),
                      Text(
                        '${j.createdAt.month}/${j.createdAt.day} '
                        '${j.createdAt.hour}:${j.createdAt.minute.toString().padLeft(2, '0')}',
                        style: text.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _JournalDialog extends StatefulWidget {
  const _JournalDialog({required this.dayCount});

  final int dayCount;

  @override
  State<_JournalDialog> createState() => _JournalDialogState();
}

class _JournalDialogState extends State<_JournalDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  int _dayIndex = 0;
  Mood _mood = Mood.happy;
  String? _errorText;

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('写一篇日记'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 6,
                runSpacing: 0,
                children: [
                  for (int day = 0; day < widget.dayCount; day++)
                    ChoiceChip(
                      label: Text('第${day + 1}天'),
                      selected: _dayIndex == day,
                      onSelected: (bool _) => setState(() => _dayIndex = day),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              runSpacing: 0,
              children: Mood.values
                  .map(
                    (Mood m) => ChoiceChip(
                      label: Text(moodLabel(m)),
                      selected: _mood == m,
                      onSelected: (bool _) => setState(() => _mood = m),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '标题(可选)',
                hintText: '例如:岚山的一碗抹茶',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 4,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '正文',
                hintText: '今天发生了什么值得记住的事?',
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: text.bodySmall?.copyWith(color: colors.error),
              ),
            ],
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
            final String text = _textController.text.trim();
            if (text.isEmpty) {
              setState(() => _errorText = '写点什么再保存吧');
              return;
            }
            Navigator.of(context).pop((
              _dayIndex,
              _titleController.text.trim().isEmpty
                  ? null
                  : _titleController.text.trim(),
              text,
              _mood,
            ));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
