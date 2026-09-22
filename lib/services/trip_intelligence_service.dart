import '../models/models.dart';
import 'trip_finance_service.dart';
import 'trip_planner_service.dart';

enum TripInsightSeverity { info, warning, urgent }

class TripInsight {
  const TripInsight({
    required this.title,
    required this.detail,
    required this.severity,
  });

  final String title;
  final String detail;
  final TripInsightSeverity severity;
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
          title: '有 ${conflicts.length} 处时间冲突',
          detail: conflicts.map((TripConflict item) => item.message).join('；'),
          severity: TripInsightSeverity.warning,
        ),
      );
    } else {
      result.add(
        const TripInsight(
          title: '时间安排没有发现重叠',
          detail: '已按同一天内的 HH:mm 时间检查相邻活动。',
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
            title: '预算已超出',
            detail:
                'CNY 已记录 ¥${cnySpent.toStringAsFixed(2)}，预算为 ¥${trip.budget!.toStringAsFixed(2)}。其他币种未换算，避免误加。',
            severity: TripInsightSeverity.urgent,
          ),
        );
      } else if (ratio >= .8) {
        result.add(
          TripInsight(
            title: '预算接近上限',
            detail:
                'CNY 已使用 ${(ratio * 100).round()}%，建议为交通和返程保留余量。',
            severity: TripInsightSeverity.warning,
          ),
        );
      }
    }

    final int unpacked = trip.packing.where((PackItem item) => !item.done).length;
    if (unpacked > 0) {
      result.add(
        TripInsight(
          title: '还有 $unpacked 件行李未确认',
          detail: '出发前逐项勾选，能减少遗漏证件和常用物品的风险。',
          severity: TripInsightSeverity.warning,
        ),
      );
    }

    final int undoneMilestones = trip.milestones
        .where((TripMilestone item) => !item.done)
        .length;
    if (undoneMilestones > 0) {
      result.add(
        TripInsight(
          title: '有 $undoneMilestones 项出发准备未完成',
          detail: '优先处理截止日期更近的证件、签证、保险和支付事项。',
          severity: TripInsightSeverity.warning,
        ),
      );
    }

    final int busiestDay = _busiestDay(trip);
    if (busiestDay >= 5) {
      result.add(
        TripInsight(
          title: '第 ${_busiestDayIndex(trip) + 1} 天安排较满',
          detail: '当天有 $busiestDay 项活动，可考虑舒适节奏，把部分活动分散到有空档的日期。',
          severity: TripInsightSeverity.warning,
        ),
      );
    } else if (trip.activities.isNotEmpty && busiestDay <= 2) {
      result.add(
        const TripInsight(
          title: '行程留有弹性',
          detail: '每天安排不超过 2 项，可以保留临时探索和休息时间。',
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
