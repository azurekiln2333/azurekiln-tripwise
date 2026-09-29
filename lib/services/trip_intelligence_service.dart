import '../models/models.dart';
import 'trip_finance_service.dart';
import 'trip_planner_service.dart';

enum TripInsightSeverity { info, warning, urgent }

enum TripInsightType {
  timeConflicts,
  noTimeConflicts,
  budgetExceeded,
  budgetNearLimit,
  unpackedItems,
  unfinishedPreparation,
  busyDay,
  flexibleItinerary,
}

class TripInsight {
  const TripInsight({
    required this.type,
    required this.severity,
    this.count = 0,
    this.day = 0,
    this.spentAmount = 0,
    this.budgetAmount = 0,
  });

  final TripInsightType type;
  final TripInsightSeverity severity;
  final int count;
  final int day;
  final double spentAmount;
  final double budgetAmount;
}

/// 基于本地数据的确定性旅行分析,不调用模型和外部服务。
class TripIntelligenceService {
  const TripIntelligenceService._();

  static List<TripInsight> analyze(Trip trip) {
    final List<TripInsight> result = <TripInsight>[];
    final List<TripConflict> conflicts = TripPlannerService.conflictsForTrip(
      trip,
    );
    if (conflicts.isNotEmpty) {
      result.add(
        TripInsight(
          type: TripInsightType.timeConflicts,
          severity: TripInsightSeverity.warning,
          count: conflicts.length,
        ),
      );
    } else {
      result.add(
        const TripInsight(
          type: TripInsightType.noTimeConflicts,
          severity: TripInsightSeverity.info,
        ),
      );
    }

    final double cnySpent = trip.expenses
        .where((Expense item) => item.currency.toUpperCase() == 'CNY')
        .fold<double>(0, (double total, Expense item) => total + item.amount);
    if (trip.budget != null && trip.budget! > 0) {
      final double ratio = cnySpent / trip.budget!;
      if (ratio >= 1) {
        result.add(
          TripInsight(
            type: TripInsightType.budgetExceeded,
            severity: TripInsightSeverity.urgent,
            spentAmount: cnySpent,
            budgetAmount: trip.budget!,
          ),
        );
      } else if (ratio >= .8) {
        result.add(
          TripInsight(
            type: TripInsightType.budgetNearLimit,
            severity: TripInsightSeverity.warning,
            spentAmount: cnySpent,
            budgetAmount: trip.budget!,
          ),
        );
      }
    }

    final int unpacked = trip.packing
        .where((PackItem item) => !item.done)
        .length;
    if (unpacked > 0) {
      result.add(
        TripInsight(
          type: TripInsightType.unpackedItems,
          severity: TripInsightSeverity.warning,
          count: unpacked,
        ),
      );
    }

    final int undoneMilestones = trip.milestones
        .where((TripMilestone item) => !item.done)
        .length;
    if (undoneMilestones > 0) {
      result.add(
        TripInsight(
          type: TripInsightType.unfinishedPreparation,
          severity: TripInsightSeverity.warning,
          count: undoneMilestones,
        ),
      );
    }

    final int busiestDay = _busiestDay(trip);
    if (busiestDay >= 5) {
      result.add(
        TripInsight(
          type: TripInsightType.busyDay,
          severity: TripInsightSeverity.warning,
          count: busiestDay,
          day: _busiestDayIndex(trip) + 1,
        ),
      );
    } else if (trip.activities.isNotEmpty && busiestDay <= 2) {
      result.add(
        const TripInsight(
          type: TripInsightType.flexibleItinerary,
          severity: TripInsightSeverity.info,
        ),
      );
    }
    return result;
  }

  static int _busiestDay(Trip trip) {
    int busiest = 0;
    for (int day = 0; day < trip.dayCount; day++) {
      final int count = trip.activitiesOf(day).length;
      if (count > busiest) busiest = count;
    }
    return busiest;
  }

  static int _busiestDayIndex(Trip trip) {
    int busiest = 0;
    int index = 0;
    for (int day = 0; day < trip.dayCount; day++) {
      final int count = trip.activitiesOf(day).length;
      if (count > busiest) {
        busiest = count;
        index = day;
      }
    }
    return index;
  }

  static Map<String, int> settlementRisk(Trip trip) =>
      TripFinanceService.balances(trip);
}
