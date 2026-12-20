import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tripwise/l10n/app_localizations.dart';

import '../data/seed_data.dart';
import '../l10n/app_labels.dart' as app_labels;
import '../l10n/trip_insight_messages.dart';
import '../models/models.dart';
import '../services/trip_planner_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import '../services/platform_bridge.dart';
import '../services/trip_intelligence_service.dart';
import '../services/trip_share_service.dart';
import '../services/transport_schedule_service.dart';
import 'trip_budget_tab.dart';
import 'daily_route_edit_page.dart';
import 'daily_route_preview_page.dart';
import 'trip_edit_page.dart';
import 'trip_memories_tab.dart';
import 'ticket_reservations_tab.dart';
import 'trip_activity_detail_page.dart';
import 'trip_attractions_tab.dart';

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

String bookingTypeLabel(AppLocalizations l10n, BookingType type) =>
    switch (type) {
      BookingType.flight => l10n.tripDetailBookingFlight,
      BookingType.hotel => l10n.tripDetailBookingHotel,
      BookingType.train => l10n.tripDetailBookingTrain,
      BookingType.other => l10n.tripDetailBookingOther,
    };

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

String moodLabel(AppLocalizations l10n, Mood mood) => switch (mood) {
  Mood.okay => l10n.tripDetailMoodOkay,
  Mood.fine => l10n.tripDetailMoodFine,
  Mood.happy => l10n.tripDetailMoodHappy,
  Mood.surprised => l10n.tripDetailMoodSurprised,
  Mood.unforgettable => l10n.tripDetailMoodUnforgettable,
};

String milestoneKindLabel(AppLocalizations l10n, MilestoneKind kind) =>
    switch (kind) {
      MilestoneKind.document => l10n.tripDetailMilestoneDocument,
      MilestoneKind.visa => l10n.tripDetailMilestoneVisa,
      MilestoneKind.insurance => l10n.tripDetailMilestoneInsurance,
      MilestoneKind.payment => l10n.tripDetailMilestonePayment,
      MilestoneKind.departure => l10n.tripDetailMilestoneDeparture,
      MilestoneKind.custom => l10n.tripDetailMilestoneCustom,
    };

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

/// Keep the order aligned with the existing detail tabs.
enum TripDetailSection {
  itinerary,
  attractions,
  reservations,
  bookings,
  todos,
  packing,
  budget,
  journal,
  preparation,
  documents,
  memories,
}

/// 行程详情:行程单(按天)、预订、待办、行李、预算、日记 + 同行人。
class TripDetailPage extends StatelessWidget {
  const TripDetailPage({
    required this.tripId,
    this.initialSection = TripDetailSection.itinerary,
    super.key,
  });

  final String tripId;
  final TripDetailSection initialSection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(tripId);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.explore_off_outlined,
          title: l10n.tripDetailMissingTitle,
          message: l10n.tripDetailMissingMessage,
        ),
      );
    }
    return DefaultTabController(
      length: TripDetailSection.values.length,
      initialIndex: initialSection.index,
      child: Scaffold(
        appBar: AppBar(
          title: Tooltip(
            message: trip.title,
            child: Text(
              trip.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            IconButton(
              tooltip: l10n.tripDetailShareTrip,
              icon: const Icon(Icons.ios_share_outlined),
              onPressed: () => showTripShareOptions(context, trip),
            ),
            IconButton(
              tooltip: l10n.tripDetailEditTrip,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TripEditPage(tripId: trip.id),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.tripDetailDeleteTrip,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final bool ok = await confirmDialog(
                  context,
                  title: l10n.tripDetailDeleteTrip,
                  content: l10n.tripDetailDeleteConfirm(trip.title),
                );
                if (!ok || !context.mounted) return;
                final bool saved = await repo.deleteTrip(trip.id);
                if (!context.mounted) return;
                if (!saved) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.tripsRecycleSaveFailed)),
                  );
                  return;
                }
                Navigator.of(context).pop();
              },
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.tripDetailTabItinerary),
              Tab(text: l10n.tripDetailTabAttractions),
              Tab(text: l10n.tripReservationsTabTitle),
              Tab(text: l10n.tripDetailTabBookings),
              Tab(text: l10n.tripDetailTabTodos),
              Tab(text: l10n.tripDetailTabPacking),
              Tab(text: l10n.tripDetailTabBudget),
              Tab(text: l10n.tripDetailTabJournal),
              Tab(text: l10n.tripDetailTabPreparation),
              Tab(text: l10n.tripDetailTabDocuments),
              Tab(text: l10n.tripDetailTabMemories),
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
                  TripAttractionsTab(tripId: tripId),
                  TicketReservationsTab(tripId: tripId),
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
  final AppLocalizations l10n = AppLocalizations.of(context);
  final String? choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.short_text_outlined),
            title: Text(l10n.tripDetailShareShortTitle),
            subtitle: Text(l10n.tripDetailShareShortSubtitle),
            onTap: () => Navigator.of(sheetContext).pop('short'),
          ),
          ListTile(
            leading: const Icon(Icons.subject_outlined),
            title: Text(l10n.tripDetailShareFullTitle),
            subtitle: Text(l10n.tripDetailShareFullSubtitle),
            onTap: () => Navigator.of(sheetContext).pop('full'),
          ),
          ListTile(
            leading: const Icon(Icons.data_object_outlined),
            title: Text(l10n.tripDetailShareBundleTitle),
            subtitle: Text(l10n.tripDetailShareBundleSubtitle),
            onTap: () => Navigator.of(sheetContext).pop('bundle'),
          ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final String content = switch (choice) {
    'short' => TripShareService.shortText(trip, l10n),
    'bundle' => TripShareService.encodeBundle(
      trip,
      places: AppScope.of(context).placesForTrip(trip),
    ),
    _ => TripShareService.fullText(trip, l10n),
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
      ..showSnackBar(
        SnackBar(
          content: Text(
            shared ? l10n.tripDetailShareOpened : l10n.tripDetailContentCopied,
          ),
        ),
      );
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                    ? l10n.tripDetailPreparationChecklist
                    : l10n.tripDetailPreparationProgress(
                        done,
                        trip.milestones.length,
                      ),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: l10n.tripDetailAddPreparation,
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
                  Text(l10n.tripDetailPreparationIntro),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => repo.addDefaultMilestones(trip.id),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Text(l10n.tripDetailGenerateDefaultChecklist),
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
                    [
                      l10n.tripDetailMilestoneDue(
                        milestoneKindLabel(l10n, milestone.kind),
                        MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(milestone.dueDate),
                      ),
                      if (overdue) l10n.tripDetailOverdue,
                      if (milestone.note != null) milestone.note!,
                    ].join(' · '),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.tripDetailAddPreparation),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.tripDetailTaskName,
                hintText: l10n.tripDetailTaskNameHint,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<MilestoneKind>(
              initialValue: _kind,
              decoration: InputDecoration(labelText: l10n.tripDetailTaskType),
              items: MilestoneKind.values
                  .map(
                    (MilestoneKind kind) => DropdownMenuItem<MilestoneKind>(
                      value: kind,
                      child: Text(milestoneKindLabel(l10n, kind)),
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
              title: Text(l10n.tripDetailDueDate),
              subtitle: Text(
                MaterialLocalizations.of(context).formatMediumDate(_dueDate),
              ),
              onTap: _pickDate,
            ),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailOptionalNote,
              ),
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = l10n.tripDetailTaskNameRequired);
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
          child: Text(l10n.commonSave),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                l10n.tripDetailDocumentsAndInsurance,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: l10n.tripDetailAddDocument,
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _addDocument(context),
            ),
          ],
        ),
        Text(
          l10n.tripDetailSensitiveInfoPrivacy,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        if (trip.documents.isEmpty)
          Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text(l10n.tripDetailNoSensitiveInfo),
              subtitle: Text(l10n.tripDetailSensitiveInfoHint),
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
                    [
                      document.kind,
                      _revealed.contains(document.id)
                          ? document.value
                          : document.maskedValue,
                      if (document.expiry != null)
                        l10n.tripDetailDocumentExpires(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(document.expiry!),
                        ),
                    ].join(' · '),
                  ),
                  trailing: IconButton(
                    tooltip: _revealed.contains(document.id)
                        ? l10n.tripDetailHideSensitiveInfo
                        : l10n.tripDetailShowSensitiveInfo,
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
                l10n.tripDetailEmergencyContacts,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              tooltip: l10n.tripDetailAddContact,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: () => _addContact(context),
            ),
          ],
        ),
        if (trip.emergencyContacts.isEmpty)
          Card(
            child: ListTile(
              leading: Icon(Icons.contact_phone_outlined),
              title: Text(l10n.tripDetailNoEmergencyContacts),
              subtitle: Text(l10n.tripDetailEmergencyContactsHint),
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
  final TextEditingController _kindController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();
  final TextEditingController _valueController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _expiry;
  String? _errorText;
  bool _defaultKindInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_defaultKindInitialized) return;
    _kindController.text = AppLocalizations.of(context).tripDetailPassport;
    _defaultKindInitialized = true;
  }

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.tripDetailAddSensitiveInfo),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _kindController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailDocumentType,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _labelController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailDocumentName,
                hintText: l10n.tripDetailDocumentNameHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _valueController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: l10n.tripDetailDocumentNumber,
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(l10n.tripDetailOptionalExpiry),
              subtitle: Text(
                _expiry == null
                    ? l10n.tripDetailNotSet
                    : MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(_expiry!),
              ),
              onTap: _pickExpiry,
            ),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailOptionalNote,
              ),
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String label = _labelController.text.trim();
            final String value = _valueController.text.trim();
            if (label.isEmpty || value.isEmpty) {
              setState(() => _errorText = l10n.tripDetailDocumentRequired);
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
          child: Text(l10n.commonSave),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.tripDetailAddEmergencyContact),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.tripDetailContactName,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _relationshipController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailContactRelationship,
                hintText: l10n.tripDetailContactRelationshipHint,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.tripDetailContactPhone,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailOptionalNote,
              ),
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String name = _nameController.text.trim();
            final String phone = _phoneController.text.trim();
            if (name.isEmpty || phone.isEmpty) {
              setState(() => _errorText = l10n.tripDetailContactRequired);
              return;
            }
            Navigator.of(context).pop((
              name,
              _relationshipController.text.trim().isEmpty
                  ? l10n.tripDetailContactDefault
                  : _relationshipController.text.trim(),
              phone,
              _noteController.text.trim().isEmpty
                  ? null
                  : _noteController.text.trim(),
            ));
          },
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

// ---------- 行程单 ----------

class _ItineraryTab extends StatefulWidget {
  const _ItineraryTab({required this.tripId});

  final String tripId;

  @override
  State<_ItineraryTab> createState() => _ItineraryTabState();
}

class _ItineraryTabState extends State<_ItineraryTab> {
  bool _isEditing = false;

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

  Future<void> _previewDayRoute(
    BuildContext context,
    Trip trip,
    int dayIndex,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            DailyRoutePreviewPage(tripId: trip.id, dayIndex: dayIndex),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(widget.tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: <ButtonSegment<bool>>[
                ButtonSegment<bool>(
                  value: false,
                  icon: Icon(Icons.visibility_outlined),
                  label: Text(l10n.tripDetailPreview),
                ),
                ButtonSegment<bool>(
                  value: true,
                  icon: Icon(Icons.edit_outlined),
                  label: Text(l10n.tripDetailEdit),
                ),
              ],
              selected: <bool>{_isEditing},
              onSelectionChanged: (Set<bool> selection) =>
                  setState(() => _isEditing = selection.first),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _TripInsightsCard(trip: trip),
        for (int day = 0; day < trip.dayCount; day++)
          _DaySection(
            trip: trip,
            dayIndex: day,
            date: trip.startDate.add(Duration(days: day)),
            isEditing: _isEditing,
            onAdd: () => _editDayRoute(context, trip, day),
            onPreview: () => _previewDayRoute(context, trip, day),
          ),
        if (trip.activities.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.tripDetailEmptyItinerary,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
                Expanded(
                  flex: 3,
                  child: Text(
                    l10n.tripDetailSmartChecks,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 2,
                  child: Text(
                    l10n.tripDetailLocalDataOnly,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: text.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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
                          child: Builder(
                            builder: (BuildContext context) {
                              final (String title, String detail) =
                                  localizeTripInsight(l10n, trip, insight);
                              return Text(
                                '$title · $detail',
                                style: text.bodySmall,
                              );
                            },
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
                      label: Text(l10n.tripDetailGeneratePreparationList),
                    ),
                  if (hasBusyDay)
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          repo.applyPaceMode(trip.id, comfortable: true),
                      icon: const Icon(Icons.spa_outlined, size: 17),
                      label: Text(l10n.tripDetailAdjustPace),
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
    required this.isEditing,
    required this.onAdd,
    required this.onPreview,
  });

  final Trip trip;
  final int dayIndex;
  final DateTime date;
  final bool isEditing;
  final VoidCallback onAdd;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<Activity> items = TransportScheduleService.activitiesForDay(
      trip,
      dayIndex,
      includeOwned: isEditing,
    );
    final List<TripConflict> conflicts = TripPlannerService.conflictsForDay(
      trip,
      dayIndex,
    );
    return Card(
      key: ValueKey<String>('day-section-$dayIndex'),
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Widget heading = Text(
                  l10n.tripDetailDayHeader(
                    dayIndex + 1,
                    MaterialLocalizations.of(context).formatMediumDate(date),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                );
                final Widget actions = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: ValueKey<String>('day-edit-$dayIndex'),
                      tooltip: l10n.tripDetailEditDayRoute,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: onAdd,
                    ),
                    IconButton(
                      key: ValueKey<String>('day-preview-$dayIndex'),
                      tooltip: l10n.tripDetailPreviewDayRoute,
                      icon: const Icon(Icons.map_outlined),
                      onPressed: onPreview,
                    ),
                    if (isEditing && trip.dayCount > 1)
                      PopupMenuButton<int>(
                        tooltip: l10n.tripDetailSwapDayRoute,
                        icon: const Icon(Icons.swap_vert),
                        onSelected: (int targetDay) => repo.swapDayActivities(
                          trip.id,
                          dayIndex,
                          targetDay,
                        ),
                        itemBuilder: (BuildContext context) => [
                          for (
                            int targetDay = 0;
                            targetDay < trip.dayCount;
                            targetDay++
                          )
                            PopupMenuItem<int>(
                              value: targetDay,
                              enabled: targetDay != dayIndex,
                              child: Text(
                                l10n.tripDetailSwapRouteWithDay(targetDay + 1),
                              ),
                            ),
                        ],
                      ),
                  ],
                );
                final double actionWidth = isEditing && trip.dayCount > 1
                    ? 144
                    : 96;
                final bool stacked =
                    constraints.maxWidth <
                    actionWidth + MediaQuery.textScalerOf(context).scale(160);
                if (stacked) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading,
                      Align(alignment: Alignment.centerRight, child: actions),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: heading),
                    actions,
                  ],
                );
              },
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
                        conflicts
                            .map(
                              (TripConflict conflict) =>
                                  l10n.tripDetailTimeOverlap(
                                    conflict.first.title,
                                    conflict.second.title,
                                  ),
                            )
                            .join('\n'),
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
                  l10n.routeEmptyDay,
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
                onReorder: (int oldIndex, int newIndex) {
                  if (!isEditing) return;
                  repo.reorderDailyActivities(
                    trip.id,
                    dayIndex,
                    oldIndex,
                    newIndex,
                  );
                },
                itemBuilder: (BuildContext context, int index) {
                  final Activity a = items[index];
                  final bool linked = a.dayIndex != dayIndex;
                  final TripPlace? place = repo.placeFor(a);
                  final ActivityType type = place?.type ?? a.type;
                  final String title = place?.name ?? a.title;
                  final String? description = place == null
                      ? a.description
                      : place.description;
                  final String? locationTag = place == null
                      ? a.locationTag
                      : place.locationTag;
                  final String? localizedLocationTag = locationTag == null
                      ? null
                      : app_labels.locationTagLabel(l10n, locationTag);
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
                  final String transportTiming =
                      TransportScheduleService.formatForDay(
                        trip,
                        a,
                        dayIndex,
                        l10n: l10n,
                      );
                  final List<String> scheduleTimes = [
                    if (a.time?.trim().isNotEmpty == true &&
                        (type != ActivityType.transport ||
                            transportTiming.isEmpty))
                      a.time!,
                    if (a.type == ActivityType.transport &&
                        transportTiming.isNotEmpty)
                      transportTiming,
                    if (type == ActivityType.hotel) ...[
                      if (a.checkInTime?.isNotEmpty == true)
                        l10n.routeCheckInSummary(a.checkInTime!),
                      if (a.checkOutTime?.isNotEmpty == true)
                        l10n.routeCheckOutSummary(a.checkOutTime!),
                    ],
                  ];
                  final Widget tile = ListTile(
                    key: linked
                        ? ValueKey<String>('linked-transport-$dayIndex-${a.id}')
                        : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: SizedBox(
                      width: isEditing ? 54 : 30,
                      child: Row(
                        children: [
                          if (isEditing) ...[
                            ReorderableDragStartListener(
                              key: ValueKey<String>(
                                'daily-drag-$dayIndex-${a.id}',
                              ),
                              index: index,
                              child: const Icon(Icons.drag_handle, size: 18),
                            ),
                            const SizedBox(width: 5),
                          ],
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 11,
                                  backgroundColor: colors.primaryContainer,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${index + 1}',
                                      style: text.labelSmall,
                                    ),
                                  ),
                                ),
                                if (index < items.length - 1)
                                  Flexible(
                                    child: Container(
                                      width: 2,
                                      height: isEditing ? 24 : 40,
                                      color: colors.outlineVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: isEditing
                        ? linked
                              ? IconButton(
                                  key: ValueKey<String>(
                                    'linked-transport-edit-$dayIndex-${a.id}',
                                  ),
                                  tooltip: l10n.tripDetailEditDayRoute,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DailyRouteEditPage(
                                        tripId: trip.id,
                                        dayIndex: a.dayIndex,
                                      ),
                                    ),
                                  ),
                                )
                              : PopupMenuButton<int>(
                                  tooltip: l10n.tripDetailMoveToAnotherDay,
                                  icon: const Icon(Icons.more_vert),
                                  onSelected: (int targetDay) => repo
                                      .moveActivity(trip.id, a.id, targetDay),
                                  itemBuilder: (BuildContext context) => [
                                    for (
                                      int targetDay = 0;
                                      targetDay < trip.dayCount;
                                      targetDay++
                                    )
                                      PopupMenuItem<int>(
                                        value: targetDay,
                                        enabled: targetDay != dayIndex,
                                        child: Text(
                                          l10n.tripDetailMoveActivityToDay(
                                            targetDay + 1,
                                          ),
                                        ),
                                      ),
                                  ],
                                )
                        : null,
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (scheduleTimes.isNotEmpty)
                          Padding(
                            key: ValueKey<String>('activity-time-${a.id}'),
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.schedule,
                                  size: 18,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    scheduleTimes.join('\n'),
                                    style: text.labelMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Row(
                          children: [
                            Tooltip(
                              message: app_labels.activityTypeLabel(l10n, type),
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
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
                      ],
                    ),
                    subtitle:
                        (a.note != null ||
                            (type == ActivityType.location &&
                                localizedLocationTag != null) ||
                            description != null ||
                            (type == ActivityType.sightseeing &&
                                hasVisibleTicketInfo) ||
                            a.transitMode != null ||
                            a.transitNote != null ||
                            transportRoute.isNotEmpty ||
                            a.vehicleNumber != null ||
                            address != null)
                        ? Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (a.note != null)
                                  Text(a.note!, style: text.labelSmall),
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
                                    localizedLocationTag != null)
                                  _RouteDetail(
                                    icon: Icons.local_offer_outlined,
                                    text: localizedLocationTag,
                                  ),
                                if (TripPlace.supportsActivityType(type) &&
                                    address?.trim().isNotEmpty == true)
                                  _RouteDetail(
                                    icon: Icons.location_on_outlined,
                                    text: address!,
                                  ),
                                if (a.type == ActivityType.transport &&
                                    (transportRoute.isNotEmpty ||
                                        a.vehicleNumber != null))
                                  _RouteDetail(
                                    icon: Icons.directions_transit,
                                    text: [
                                      if (transportRoute.isNotEmpty)
                                        transportRoute,
                                      if (a.vehicleNumber != null)
                                        a.vehicleNumber!,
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
                    onTap: isEditing
                        ? () => repo.toggleActivity(trip.id, a.id)
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TripActivityDetailPage(
                                tripId: trip.id,
                                activityId: a.id,
                              ),
                            ),
                          ),
                  );
                  final Widget spacedTile = Padding(
                    padding: EdgeInsets.only(bottom: isEditing ? 0 : 20),
                    child: tile,
                  );
                  if (isEditing && !linked) {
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
                      child: spacedTile,
                    );
                  }
                  return KeyedSubtree(
                    key: ValueKey<String>(a.id),
                    child: spacedTile,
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String currency = ticketInfo.currency.trim();
    final String price = ticketInfo.price?.toStringAsFixed(2) ?? '';
    final String priceLabel = currency.isEmpty ? price : '$currency $price';
    final List<String> details = [
      if (ticketInfo.price != null) l10n.tripDetailTicketPrice(priceLabel),
      if (ticketInfo.validFrom != null || ticketInfo.validUntil != null)
        l10n.tripDetailTicketValidity(
          ticketInfo.validFrom == null
              ? l10n.tripDetailUnlimited
              : MaterialLocalizations.of(
                  context,
                ).formatMediumDate(ticketInfo.validFrom!),
          ticketInfo.validUntil == null
              ? l10n.tripDetailUnlimited
              : MaterialLocalizations.of(
                  context,
                ).formatMediumDate(ticketInfo.validUntil!),
        ),
      if (ticketInfo.photoPaths.isNotEmpty)
        l10n.routeTicketPhotoCount(ticketInfo.photoPaths.length),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.tripDetailAddActivityTitle(widget.dayIndex + 1)),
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
                      label: Text(app_labels.activityTypeLabel(l10n, t)),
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
              decoration: InputDecoration(
                labelText: l10n.tripDetailActivityContent,
                hintText: l10n.tripDetailActivityContentHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _timeController,
              decoration: InputDecoration(
                labelText: l10n.routeTimeOptional,
                hintText: l10n.tripDetailActivityTimeHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.routeOtherNoteOptional,
                hintText: l10n.tripDetailActivityNoteHint,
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = l10n.tripDetailActivityRequired);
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
          child: Text(l10n.commonSave),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
          label: Text(l10n.tripDetailAddBooking),
        ),
        const SizedBox(height: 12),
        if (trip.bookings.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.tripDetailBookingEmpty,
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
                      bookingTypeLabel(l10n, b.type),
                      if (b.provider != null) b.provider!,
                      if (b.confirmationNo != null)
                        l10n.tripDetailBookingConfirmationNo(b.confirmationNo!),
                      if (b.start != null && b.end != null && b.end != b.start)
                        l10n.tripDetailBookingDateRange(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(b.start!),
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(b.end!),
                        )
                      else if (b.start != null)
                        l10n.tripDetailBookingStartDate(
                          MaterialLocalizations.of(
                            context,
                          ).formatMediumDate(b.start!),
                        ),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.tripDetailAddBooking),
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
                      label: Text(bookingTypeLabel(l10n, t)),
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
              decoration: InputDecoration(
                labelText: l10n.tripDetailBookingTitle,
                hintText: l10n.tripDetailBookingTitleHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _providerController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailBookingProviderOptional,
                hintText: l10n.tripDetailBookingProviderHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmationController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailBookingConfirmationOptional,
                hintText: l10n.tripDetailBookingConfirmationHint,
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
                          ? l10n.tripDetailSelectDate
                          : MaterialLocalizations.of(
                              context,
                            ).formatMediumDate(_start!),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _pickDate(isStart: false),
                    child: Text(
                      _end == null
                          ? l10n.tripDetailEndDateOptional
                          : MaterialLocalizations.of(
                              context,
                            ).formatMediumDate(_end!),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailNoteOptional,
                hintText: l10n.tripDetailBookingNoteHint,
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String title = _titleController.text.trim();
            if (title.isEmpty) {
              setState(() => _errorText = l10n.tripDetailBookingTitleRequired);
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
          child: Text(l10n.commonSave),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
              title: l10n.tripDetailAddTodo,
              hint: l10n.tripDetailTodoHint,
            );
            if (title != null) repo.addTodo(tripId, title);
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.tripDetailAddTodo),
        ),
        const SizedBox(height: 12),
        if (trip.todos.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.tripDetailTodoEmpty,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final String? template = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => SimpleDialog(
        title: Text(l10n.tripDetailChoosePackingTemplate),
        children: kPackingTemplates.keys
            .map(
              (String name) => SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(name),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    _packingTemplateLabel(l10n, name),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(tripId)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final int done = trip.packing.where((PackItem p) => p.done).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _pickTemplate(context),
              icon: const Icon(Icons.auto_fix_high_outlined),
              label: Text(l10n.tripDetailGeneratePackingTemplate),
            ),
            FilledButton.icon(
              onPressed: () async {
                final String? name = await inputDialog(
                  context,
                  title: l10n.tripDetailAddPackingItem,
                  hint: l10n.tripDetailPackingItemHint,
                );
                if (name != null) repo.addPackingItem(tripId, name);
              },
              icon: const Icon(Icons.add),
              label: Text(l10n.tripDetailAddPackingItem),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (trip.packing.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.tripDetailPackingProgress(done, trip.packing.length),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${(done * 100 / trip.packing.length).round()}%',
                style: text.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: done / trip.packing.length,
              minHeight: 6,
              backgroundColor: colors.surfaceContainerHighest,
              semanticsLabel: l10n.tripDetailPackingProgress(
                done,
                trip.packing.length,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (trip.packing.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.tripDetailPackingEmpty,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool twoColumns =
                  constraints.maxWidth >=
                  (MediaQuery.textScalerOf(context).scale(14) > 19 ? 400 : 270);
              final double itemWidth = twoColumns
                  ? (constraints.maxWidth - 8) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final PackItem p in trip.packing)
                    SizedBox(
                      width: itemWidth,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Dismissible(
                          key: ValueKey<String>(p.id),
                          direction: DismissDirection.endToStart,
                          dismissThresholds: const <DismissDirection, double>{
                            DismissDirection.endToStart: 0.55,
                          },
                          confirmDismiss: (_) => confirmDialog(
                            context,
                            title: l10n.tripDetailPackingDeleteTitle,
                            content: l10n.tripDetailPackingDeleteConfirm(
                              p.name,
                            ),
                          ),
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 14),
                            color: colors.errorContainer,
                            child: Icon(
                              Icons.delete_outline,
                              color: colors.onErrorContainer,
                            ),
                          ),
                          onDismissed: (_) =>
                              repo.removePackingItem(tripId, p.id),
                          child: Material(
                            color: colors.surfaceContainerLow,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: BorderSide(
                                color: p.done
                                    ? colors.primary.withValues(alpha: 0.4)
                                    : colors.outlineVariant,
                              ),
                            ),
                            child: CheckboxListTile(
                              dense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              value: p.done,
                              onChanged: (_) =>
                                  repo.togglePackingItem(tripId, p.id),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(
                                p.name,
                                softWrap: true,
                                style: text.bodyMedium?.copyWith(
                                  decoration: p.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: p.done
                                      ? colors.onSurfaceVariant
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

String _packingTemplateLabel(AppLocalizations l10n, String name) =>
    switch (name) {
      '通用' => l10n.tripDetailPackingTemplateGeneral,
      '海岛' => l10n.tripDetailPackingTemplateIsland,
      '城市漫步' => l10n.tripDetailPackingTemplateCityWalk,
      '徒步' => l10n.tripDetailPackingTemplateHiking,
      '冬季' => l10n.tripDetailPackingTemplateWinter,
      _ => name,
    };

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
    final DateTime now = repo.growthNow;
    // Subtract calendar components in UTC so DST changes cannot shift the day.
    final int todayIndex = DateTime.utc(now.year, now.month, now.day)
        .difference(
          DateTime.utc(
            trip.startDate.year,
            trip.startDate.month,
            trip.startDate.day,
          ),
        )
        .inDays;
    final (int, String?, String, Mood)? input =
        await showDialog<(int, String?, String, Mood)>(
          context: context,
          builder: (BuildContext context) => _JournalDialog(
            dayCount: trip.dayCount,
            initialDayIndex: todayIndex >= 0 && todayIndex < trip.dayCount
                ? todayIndex
                : 0,
          ),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
          label: Text(l10n.tripDetailWriteJournal),
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.tripDetailJournalEmpty,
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
                          Text(moodLabel(l10n, j.mood), style: text.titleSmall),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              j.title == null
                                  ? l10n.memoriesDayOption(j.dayIndex + 1)
                                  : '${l10n.memoriesDayOption(j.dayIndex + 1)} · ${j.title!}',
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
                        intl.DateFormat.yMd(
                          l10n.localeName,
                        ).add_Hm().format(j.createdAt),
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
  const _JournalDialog({required this.dayCount, required this.initialDayIndex});

  final int dayCount;
  final int initialDayIndex;

  @override
  State<_JournalDialog> createState() => _JournalDialogState();
}

class _JournalDialogState extends State<_JournalDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _textController = TextEditingController();
  late int _dayIndex;
  Mood _mood = Mood.happy;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _dayIndex = widget.initialDayIndex;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.tripDetailWriteJournal),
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
                      label: Text(l10n.memoriesDayOption(day + 1)),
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
                      label: Text(moodLabel(l10n, m)),
                      selected: _mood == m,
                      onSelected: (bool _) => setState(() => _mood = m),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: l10n.tripDetailJournalTitleOptional,
                hintText: l10n.tripDetailJournalTitleHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _textController,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.tripDetailJournalBody,
                hintText: l10n.tripDetailJournalBodyHint,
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
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () {
            final String text = _textController.text.trim();
            if (text.isEmpty) {
              setState(() => _errorText = l10n.tripDetailJournalBodyRequired);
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
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
