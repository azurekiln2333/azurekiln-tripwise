import 'package:intl/intl.dart' as intl;

import '../models/models.dart';
import '../services/trip_intelligence_service.dart';
import '../services/trip_planner_service.dart';
import 'app_localizations.dart';

(String, String) localizeTripInsight(
  AppLocalizations l10n,
  Trip trip,
  TripInsight insight,
) {
  switch (insight.type) {
    case TripInsightType.noTimeConflicts:
      return (
        l10n.tripDetailNoTimeConflicts,
        l10n.tripDetailNoTimeConflictsDetail,
      );
    case TripInsightType.timeConflicts:
      final List<TripConflict> conflicts = TripPlannerService.conflictsForTrip(
        trip,
      );
      return (
        l10n.tripDetailTimeConflictCount(insight.count),
        conflicts
            .map(
              (TripConflict conflict) => l10n.tripDetailTimeOverlap(
                conflict.first.title,
                conflict.second.title,
              ),
            )
            .join('\n'),
      );
    case TripInsightType.budgetExceeded:
      final String spent = intl.NumberFormat.currency(
        locale: l10n.localeName,
        name: 'CNY',
      ).format(insight.spentAmount);
      final String budget = intl.NumberFormat.currency(
        locale: l10n.localeName,
        name: 'CNY',
      ).format(insight.budgetAmount);
      return (
        l10n.tripDetailBudgetExceeded,
        l10n.tripDetailBudgetExceededDetail(spent, budget),
      );
    case TripInsightType.budgetNearLimit:
      final int percent = (insight.spentAmount / insight.budgetAmount * 100)
          .round();
      return (
        l10n.tripDetailBudgetNearLimit,
        l10n.tripDetailBudgetNearLimitDetail(percent),
      );
    case TripInsightType.unpackedItems:
      return (
        l10n.tripDetailUnpackedItems(insight.count),
        l10n.tripDetailUnpackedItemsDetail,
      );
    case TripInsightType.unfinishedPreparation:
      return (
        l10n.tripDetailUnfinishedPreparation(insight.count),
        l10n.tripDetailUnfinishedPreparationDetail,
      );
    case TripInsightType.busyDay:
      return (
        l10n.tripDetailBusyDay(insight.day),
        l10n.tripDetailBusyDayDetail(insight.count),
      );
    case TripInsightType.flexibleItinerary:
      return (
        l10n.tripDetailFlexibleItinerary,
        l10n.tripDetailFlexibleItineraryDetail,
      );
  }
}
