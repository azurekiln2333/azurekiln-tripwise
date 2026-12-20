import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../models/travel_growth.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import '../widgets/passport_card.dart';
import 'travel_kit_editor_page.dart';
import 'trip_detail_page.dart';

enum _PassportSection { challenges, kits, covers, history }

class TravelPassportPage extends StatefulWidget {
  const TravelPassportPage({super.key});

  @override
  State<TravelPassportPage> createState() => _TravelPassportPageState();
}

class _TravelPassportPageState extends State<TravelPassportPage>
    with WidgetsBindingObserver {
  _PassportSection _section = _PassportSection.challenges;
  Timer? _dayTimer;
  AppRepository? _repo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = AppScope.of(context);
    _scheduleRefresh();
  }

  void _scheduleRefresh() {
    _dayTimer?.cancel();
    final DateTime now = _repo!.growthNow;
    final DateTime tomorrow = DateTime(now.year, now.month, now.day + 1);
    _dayTimer = Timer(tomorrow.difference(now), () {
      if (!mounted) return;
      setState(() {});
      _scheduleRefresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {});
      _scheduleRefresh();
    }
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  String _date(AppLocalizations l10n, DateTime date) =>
      intl.DateFormat.yMMMd(l10n.localeName).add_Hm().format(date);

  void _message(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _copySummary() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TravelGrowthState growth = _repo!.travelGrowth;
    final Set<TravelChallengeKind> stamps = growth.awards
        .map((TravelAward award) => award.kind)
        .toSet();
    final String summary = l10n.passportShareSummary(
      growth.level,
      growth.xp,
      stamps.length,
      growth.kits.length,
      passportCoverLabel(l10n, growth.selectedCover),
    );
    await Clipboard.setData(ClipboardData(text: summary));
    if (mounted) _message(l10n.passportSummaryCopied);
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TravelGrowthState growth = repo.travelGrowth;
    final Set<TravelChallengeKind> stamps = growth.awards
        .map((TravelAward award) => award.kind)
        .toSet();
    final Map<_PassportSection, String> labels = {
      _PassportSection.challenges: l10n.passportChallenges,
      _PassportSection.kits: l10n.passportKits,
      _PassportSection.covers: l10n.passportCovers,
      _PassportSection.history: l10n.passportHistory,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.passportTitle),
        actions: [
          IconButton(
            tooltip: l10n.passportCopySummary,
            onPressed: _copySummary,
            icon: const Icon(Icons.copy_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          PassportCard(growth: growth),
          const SizedBox(height: 12),
          Text(
            l10n.passportLocalHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.passportStamps,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (stamps.isEmpty)
            Text(l10n.passportNoStamps)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stamps
                  .map(
                    (TravelChallengeKind kind) => Chip(
                      avatar: Icon(travelChallengeIcon(kind), size: 18),
                      label: Text(travelChallengeLabel(l10n, kind)),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: labels.entries
                .map(
                  (MapEntry<_PassportSection, String> entry) => ChoiceChip(
                    key: ValueKey<String>('passport-${entry.key.name}'),
                    label: Text(entry.value),
                    selected: _section == entry.key,
                    onSelected: (_) => setState(() => _section = entry.key),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          ...switch (_section) {
            _PassportSection.challenges => _challenges(repo, l10n),
            _PassportSection.kits => _kits(repo, l10n),
            _PassportSection.covers => _covers(repo, l10n),
            _PassportSection.history => _history(repo, l10n),
          },
        ],
      ),
    );
  }

  List<Widget> _challenges(AppRepository repo, AppLocalizations l10n) {
    final List<TravelChallenge> challenges = repo.growthChallenges
        .where(
          (TravelChallenge c) =>
              c.status == TravelChallengeStatus.available ||
              c.status == TravelChallengeStatus.active ||
              c.status == TravelChallengeStatus.cancelled,
        )
        .toList();
    challenges.sort((TravelChallenge a, TravelChallenge b) {
      final int aOrder = a.status == TravelChallengeStatus.active ? 0 : 1;
      final int bOrder = b.status == TravelChallengeStatus.active ? 0 : 1;
      return aOrder.compareTo(bOrder);
    });
    return [
      Text(l10n.passportVoluntaryHint),
      const SizedBox(height: 12),
      if (challenges.isEmpty) Text(l10n.passportNoChallenges),
      ...challenges.map((TravelChallenge c) => _challenge(repo, l10n, c)),
    ];
  }

  Widget _challenge(
    AppRepository repo,
    AppLocalizations l10n,
    TravelChallenge challenge,
  ) {
    final Trip? trip = challenge.tripId == null
        ? null
        : repo.tripById(challenge.tripId!);
    final bool active = challenge.status == TravelChallengeStatus.active;
    final bool missing = challenge.tripId != null && trip == null;
    final String requirement = switch (challenge.kind) {
      TravelChallengeKind.preparation => l10n.passportPreparationRequirement(
        challenge.targetKeys.length,
      ),
      TravelChallengeKind.dailyRecord => l10n.passportDailyRequirement,
      TravelChallengeKind.reflection => l10n.passportReflectionRequirement,
      TravelChallengeKind.weeklyKit => l10n.passportWeeklyRequirement,
    };
    final bool late = !repo.growthNow.isBefore(challenge.deadline);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(travelChallengeIcon(challenge.kind)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    travelChallengeLabel(l10n, challenge.kind),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            if (trip != null) ...[const SizedBox(height: 6), Text(trip.title)],
            const SizedBox(height: 10),
            Text(requirement),
            const SizedBox(height: 8),
            Text(
              challenge.bonusXp > 0
                  ? l10n.passportReward(challenge.baseXp, challenge.bonusXp)
                  : l10n.passportBaseReward(challenge.baseXp),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            if (challenge.hasDeadline)
              Text(l10n.passportDeadline(_date(l10n, challenge.deadline))),
            Text(switch (challenge.kind) {
              TravelChallengeKind.preparation =>
                late
                    ? l10n.passportPreparationLate
                    : l10n.passportPreparationConsequence,
              TravelChallengeKind.reflection =>
                l10n.passportReflectionConsequence,
              _ => l10n.passportPeriodConsequence,
            }, style: Theme.of(context).textTheme.bodySmall),
            if (active &&
                challenge.kind == TravelChallengeKind.preparation) ...[
              const SizedBox(height: 8),
              Text(
                l10n.passportTargetProgress(
                  challenge.completedTargetKeys.length,
                  challenge.targetKeys.length,
                ),
              ),
            ],
            if (missing) ...[
              const SizedBox(height: 8),
              Text(l10n.passportSourceMissing),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!active)
                  FilledButton.tonal(
                    key: ValueKey<String>('accept-${challenge.id}'),
                    onPressed: missing
                        ? null
                        : () {
                            if (!repo.acceptGrowthChallenge(challenge.id)) {
                              _message(l10n.passportAcceptUnavailable);
                            }
                          },
                    child: Text(
                      challenge.status == TravelChallengeStatus.cancelled
                          ? l10n.passportResume
                          : l10n.passportAccept,
                    ),
                  ),
                if (active && !missing)
                  ..._challengeActions(repo, l10n, challenge),
                if (active)
                  TextButton(
                    onPressed: () {
                      if (!repo.cancelGrowthChallenge(challenge.id)) {
                        _message(l10n.passportAcceptUnavailable);
                      }
                    },
                    child: Text(l10n.passportCancelChallenge),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _challengeActions(
    AppRepository repo,
    AppLocalizations l10n,
    TravelChallenge challenge,
  ) {
    if (challenge.kind == TravelChallengeKind.weeklyKit) {
      return [
        FilledButton.tonal(
          onPressed: () => _editKit(),
          child: Text(l10n.passportCreateKit),
        ),
        if (repo.travelGrowth.kits.isNotEmpty)
          OutlinedButton(
            onPressed: () => setState(() => _section = _PassportSection.kits),
            child: Text(l10n.passportEditKit),
          ),
      ];
    }
    if (challenge.kind == TravelChallengeKind.reflection) {
      return [
        FilledButton.tonal(
          onPressed: () => _editKit(sourceTripId: challenge.tripId),
          child: Text(l10n.passportSaveReflection),
        ),
      ];
    }
    final Map<TripDetailSection, String> sections =
        challenge.kind == TravelChallengeKind.dailyRecord
        ? {
            TripDetailSection.journal: l10n.tripDetailTabJournal,
            TripDetailSection.budget: l10n.tripDetailTabBudget,
          }
        : {
            if (challenge.targetKeys.any(
              (String key) => key.startsWith('todo:'),
            ))
              TripDetailSection.todos: l10n.tripDetailTabTodos,
            if (challenge.targetKeys.any(
              (String key) => key.startsWith('packing:'),
            ))
              TripDetailSection.packing: l10n.tripDetailTabPacking,
            if (challenge.targetKeys.any(
              (String key) => key.startsWith('milestone:'),
            ))
              TripDetailSection.preparation: l10n.tripDetailTabPreparation,
          };
    return sections.entries
        .map(
          (MapEntry<TripDetailSection, String> entry) => FilledButton.tonal(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TripDetailPage(
                  tripId: challenge.tripId!,
                  initialSection: entry.key,
                ),
              ),
            ),
            child: Text(entry.value),
          ),
        )
        .toList();
  }

  Future<void> _editKit({TravelKit? kit, String? sourceTripId}) async {
    final bool? saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            TravelKitEditorPage(kit: kit, sourceTripId: sourceTripId),
      ),
    );
    if (saved == true && mounted) {
      _message(AppLocalizations.of(context).passportKitSaved);
    }
  }

  List<Widget> _kits(AppRepository repo, AppLocalizations l10n) => [
    Text(l10n.passportKitsHint),
    const SizedBox(height: 12),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton.icon(
        onPressed: () => _editKit(),
        icon: const Icon(Icons.add),
        label: Text(l10n.passportCreateKit),
      ),
    ),
    const SizedBox(height: 12),
    if (repo.travelGrowth.kits.isEmpty) Text(l10n.passportNoKits),
    ...repo.travelGrowth.kits.map(
      (TravelKit kit) => Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kit.name, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                l10n.passportKitCounts(kit.todos.length, kit.packing.length),
              ),
              if (kit.lesson.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(kit.lesson),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.tonal(
                    onPressed: () => _applyKit(repo, l10n, kit),
                    child: Text(l10n.passportApplyKit),
                  ),
                  OutlinedButton(
                    onPressed: () => _editKit(kit: kit),
                    child: Text(l10n.passportEditKit),
                  ),
                  TextButton(
                    onPressed: () async {
                      final bool confirmed = await confirmDialog(
                        context,
                        title: l10n.passportDeleteKit,
                        content: l10n.passportDeleteKitConfirm(kit.name),
                      );
                      if (confirmed && mounted) repo.deleteTravelKit(kit.id);
                    },
                    child: Text(l10n.commonDelete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ];

  Future<void> _applyKit(
    AppRepository repo,
    AppLocalizations l10n,
    TravelKit kit,
  ) async {
    final List<Trip> trips = repo.trips
        .where(
          (Trip trip) =>
              trip.id != kit.sourceTripId &&
              trip.statusOn(repo.growthNow) != TripStatus.ended,
        )
        .toList();
    if (trips.isEmpty) {
      _message(l10n.passportKitNeedsTrip);
      return;
    }
    final String? tripId = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.passportApplyKit),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.passportApplyKitHint),
                const SizedBox(height: 12),
                ...trips.map(
                  (Trip trip) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(trip.title),
                    subtitle: Text(
                      tripDateRange(trip, localeName: l10n.localeName),
                    ),
                    trailing: const Icon(Icons.add),
                    onTap: () => Navigator.of(dialogContext).pop(trip.id),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
        ],
      ),
    );
    if (tripId == null || !mounted) return;
    _message(
      repo.applyTravelKit(kit.id, tripId)
          ? l10n.passportKitApplied
          : l10n.passportKitApplyUnavailable,
    );
  }

  List<Widget> _covers(AppRepository repo, AppLocalizations l10n) => [
    Text(l10n.passportCoversHint),
    const SizedBox(height: 12),
    ...PassportCover.values.map((PassportCover cover) {
      final bool selected = repo.travelGrowth.selectedCover == cover;
      final bool unlocked = repo.travelGrowth.isCoverUnlocked(cover);
      final int requiredXp = switch (cover) {
        PassportCover.blue => 0,
        PassportCover.forest => 80,
        PassportCover.sunset => 200,
      };
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PassportCard(growth: repo.travelGrowth, cover: cover),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  unlocked
                      ? l10n.passportCoverUnlocked
                      : l10n.passportCoverLocked(requiredXp),
                ),
                FilledButton.tonal(
                  key: ValueKey<String>('cover-${cover.name}'),
                  onPressed: !unlocked || selected
                      ? null
                      : () {
                          if (!repo.selectPassportCover(cover)) {
                            _message(l10n.passportCoverUnavailable);
                          }
                        },
                  child: Text(
                    selected ? l10n.passportCoverUsed : l10n.passportUseCover,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }),
  ];

  List<Widget> _history(AppRepository repo, AppLocalizations l10n) {
    final List<TravelChallenge> history =
        repo.growthChallenges
            .where(
              (TravelChallenge c) =>
                  c.status != TravelChallengeStatus.available,
            )
            .toList()
          ..sort(
            (TravelChallenge a, TravelChallenge b) =>
                (b.completedAt ?? b.acceptedAt ?? b.deadline).compareTo(
                  a.completedAt ?? a.acceptedAt ?? a.deadline,
                ),
          );
    return [
      Text(l10n.passportHistoryHint),
      const SizedBox(height: 12),
      if (history.isEmpty) Text(l10n.passportNoHistory),
      ...history.map((TravelChallenge challenge) {
        final String status = switch (challenge.status) {
          TravelChallengeStatus.available => l10n.passportAccept,
          TravelChallengeStatus.active => l10n.passportStatusActive,
          TravelChallengeStatus.cancelled => l10n.passportStatusCancelled,
          TravelChallengeStatus.completed => l10n.passportStatusCompleted,
          TravelChallengeStatus.expired => l10n.passportStatusExpired,
        };
        final Trip? trip = challenge.tripId == null
            ? null
            : repo.tripById(challenge.tripId!);
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  travelChallengeLabel(l10n, challenge.kind),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (trip != null) Text(trip.title),
                if (trip == null && challenge.tripId != null)
                  Text(l10n.passportArchivedTrip),
                const SizedBox(height: 6),
                Text(l10n.passportHistoryStatus(status, challenge.awardedXp)),
                Text(
                  _date(
                    l10n,
                    challenge.completedAt ??
                        challenge.acceptedAt ??
                        challenge.deadline,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ];
  }
}
