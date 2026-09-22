import '../models/models.dart';

class SettlementSuggestion {
  const SettlementSuggestion({
    required this.from,
    required this.to,
    required this.amountCents,
  });

  final String from;
  final String to;
  final int amountCents;
}

/// 旅行财务纯计算服务:金额按分计算,显示层再格式化为货币文本。
class TripFinanceService {
  const TripFinanceService._();

  static int cents(double amount) => (amount * 100).round();

  static List<ExpenseAllocation> splitEqually(
    double amount,
    Iterable<String> participants,
  ) {
    final List<String> people = participants
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toSet()
        .toList();
    if (people.isEmpty || amount <= 0) return <ExpenseAllocation>[];
    final int total = cents(amount);
    final int base = total ~/ people.length;
    final int remainder = total % people.length;
    return <ExpenseAllocation>[
      for (int index = 0; index < people.length; index++)
        ExpenseAllocation(
          member: people[index],
          amountCents: base + (index < remainder ? 1 : 0),
        ),
    ];
  }

  static Map<String, int> balances(Trip trip) {
    final Map<String, int> paid = <String, int>{};
    final Map<String, int> owed = <String, int>{};
    for (final Expense expense in trip.expenses) {
      // Settlement suggestions use CNY only until multi-currency conversion is explicit.
      if (expense.currency.toUpperCase() != 'CNY') continue;
      final String payer = expense.payer ?? '我';
      paid[payer] = (paid[payer] ?? 0) + cents(expense.amount);
      final List<ExpenseAllocation> allocations = expense.allocations.isEmpty
          ? <ExpenseAllocation>[
              ExpenseAllocation(
                member: payer,
                amountCents: cents(expense.amount),
              ),
            ]
          : expense.allocations;
      for (final ExpenseAllocation allocation in allocations) {
        owed[allocation.member] =
            (owed[allocation.member] ?? 0) + allocation.amountCents;
      }
    }
    final Set<String> people = <String>{...paid.keys, ...owed.keys};
    return <String, int>{
      for (final String person in people)
        person: (paid[person] ?? 0) - (owed[person] ?? 0),
    };
  }

  static List<SettlementSuggestion> suggestions(Trip trip) {
    final Map<String, int> balance = balances(trip);
    final List<MapEntry<String, int>> debtors = balance.entries
        .where((MapEntry<String, int> entry) => entry.value < 0)
        .map((MapEntry<String, int> entry) => MapEntry(entry.key, -entry.value))
        .toList();
    final List<MapEntry<String, int>> creditors = balance.entries
        .where((MapEntry<String, int> entry) => entry.value > 0)
        .toList();
    final List<SettlementSuggestion> result = <SettlementSuggestion>[];
    int debtorIndex = 0;
    int creditorIndex = 0;
    while (debtorIndex < debtors.length && creditorIndex < creditors.length) {
      final MapEntry<String, int> debtor = debtors[debtorIndex];
      final MapEntry<String, int> creditor = creditors[creditorIndex];
      final int amount = debtor.value < creditor.value
          ? debtor.value
          : creditor.value;
      result.add(
        SettlementSuggestion(
          from: debtor.key,
          to: creditor.key,
          amountCents: amount,
        ),
      );
      debtors[debtorIndex] = MapEntry(debtor.key, debtor.value - amount);
      creditors[creditorIndex] = MapEntry(
        creditor.key,
        creditor.value - amount,
      );
      if (debtors[debtorIndex].value == 0) debtorIndex++;
      if (creditors[creditorIndex].value == 0) creditorIndex++;
    }
    return result;
  }
}
