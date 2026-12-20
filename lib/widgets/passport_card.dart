import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/travel_growth.dart';

String passportCoverLabel(AppLocalizations l10n, PassportCover cover) =>
    switch (cover) {
      PassportCover.blue => l10n.passportCoverBlue,
      PassportCover.forest => l10n.passportCoverForest,
      PassportCover.sunset => l10n.passportCoverSunset,
    };

String travelChallengeLabel(AppLocalizations l10n, TravelChallengeKind kind) =>
    switch (kind) {
      TravelChallengeKind.preparation => l10n.passportPreparation,
      TravelChallengeKind.dailyRecord => l10n.passportDailyRecord,
      TravelChallengeKind.reflection => l10n.passportReflection,
      TravelChallengeKind.weeklyKit => l10n.passportWeeklyKit,
    };

IconData travelChallengeIcon(TravelChallengeKind kind) => switch (kind) {
  TravelChallengeKind.preparation => Icons.fact_check_outlined,
  TravelChallengeKind.dailyRecord => Icons.edit_note_outlined,
  TravelChallengeKind.reflection => Icons.auto_stories_outlined,
  TravelChallengeKind.weeklyKit => Icons.backpack_outlined,
};

/// Shared passport surface; covers decorate this card, never the app theme.
class PassportCard extends StatelessWidget {
  const PassportCard({required this.growth, this.cover, this.onTap, super.key});

  final TravelGrowthState growth;
  final PassportCover? cover;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final PassportCover selected = cover ?? growth.selectedCover;
    final List<Color> colors = switch (selected) {
      PassportCover.blue => const [Color(0xff173c6b), Color(0xff235e86)],
      PassportCover.forest => const [Color(0xff174c40), Color(0xff326652)],
      PassportCover.sunset => const [Color(0xff773e4c), Color(0xff9a513b)],
    };
    return Semantics(
      button: onTap != null,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.public, color: Color(0xffffd998)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.passportTitle,
                          style: text.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (onTap != null)
                        const Icon(Icons.chevron_right, color: Colors.white70),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 14,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.passportLevel(growth.level),
                        style: text.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.passportXp(growth.xp),
                        style: text.bodyMedium?.copyWith(color: Colors.white),
                      ),
                      Text(
                        passportCoverLabel(l10n, selected),
                        style: text.labelMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: growth.xpInLevel / 100,
                    minHeight: 4,
                    backgroundColor: Colors.white24,
                    color: const Color(0xffffd998),
                    borderRadius: BorderRadius.circular(4),
                    semanticsLabel: l10n.passportNextLevel(
                      100 - growth.xpInLevel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    growth.xp == 0
                        ? l10n.passportStartHint
                        : l10n.passportNextLevel(100 - growth.xpInLevel),
                    style: text.bodySmall?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
