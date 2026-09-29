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

/// Derived budget values in cents, grouped by currency to avoid mixed totals.
class ExpenseBudgetSummary {
  ExpenseBudgetSummary({
    required Map<String, int> selfPaidByCurrency,
    required Map<String, int> othersPaidByCurrency,
    required Map<String, int> myShareByCurrency,
    required Map<String, Map<ExpenseCategory, int>>
    myShareByCurrencyAndCategory,
    required Map<String, Map<String, int>> outstandingByCurrencyAndMember,
  }) : selfPaidByCurrency = Map<String, int>.unmodifiable(selfPaidByCurrency),
       othersPaidByCurrency = Map<String, int>.unmodifiable(
         othersPaidByCurrency,
       ),
       myShareByCurrency = Map<String, int>.unmodifiable(myShareByCurrency),
       myShareByCurrencyAndCategory =
           Map<String, Map<ExpenseCategory, int>>.unmodifiable(
             myShareByCurrencyAndCategory.map(
               (String currency, Map<ExpenseCategory, int> categories) =>
                   MapEntry<String, Map<ExpenseCategory, int>>(
                     currency,
                     Map<ExpenseCategory, int>.unmodifiable(categories),
                   ),
             ),
           ),
       outstandingByCurrencyAndMember =
           Map<String, Map<String, int>>.unmodifiable(
             outstandingByCurrencyAndMember.map(
               (String currency, Map<String, int> members) =>
                   MapEntry<String, Map<String, int>>(
                     currency,
                     Map<String, int>.unmodifiable(members),
                   ),
             ),
           );

  final Map<String, int> selfPaidByCurrency;
  final Map<String, int> othersPaidByCurrency;
  final Map<String, int> myShareByCurrency;
  final Map<String, Map<ExpenseCategory, int>> myShareByCurrencyAndCategory;
  final Map<String, Map<String, int>> outstandingByCurrencyAndMember;
}

/// 旅行财务纯计算服务:金额按分计算,显示层再格式化为货币文本。
class TripFinanceService {
  const TripFinanceService._();

  static final RegExp _amountTextPattern = RegExp(
    r'^\+?(?:\d+(?:\.\d{0,2})?|\.\d{1,2})$',
  );

  static int cents(double amount) => (amount * 100).round();

  static bool hasAtMostTwoDecimalPlaces(String value) =>
      _amountTextPattern.hasMatch(value.trim());

  static bool hasExactCentPrecision(double amount) {
    if (!amount.isFinite || amount <= 0) return false;
    final int amountCents = cents(amount);
    return amount == amountCents / 100.0;
  }

  static int? parsePositiveCents(String value) {
    final String normalized = value.trim();
    if (!RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(normalized)) return null;
    final List<String> parts = normalized.split('.');
    final int? whole = int.tryParse(parts.first);
    final int? fractional = parts.length == 1
        ? 0
        : int.tryParse(parts.last.padRight(2, '0'));
    if (whole == null || fractional == null) return null;
    final int amountCents = whole * 100 + fractional;
    return amountCents > 0 ? amountCents : null;
  }

  static bool isValidExpense(Expense expense) {
    if (expense.title.trim().isEmpty ||
        !hasExactCentPrecision(expense.amount)) {
      return false;
    }
    final String? receiptPath = expense.receiptPhotoPath;
    if (receiptPath != null &&
        !RegExp(
          r'^images/[A-Za-z0-9_-][A-Za-z0-9._-]*\.(?:jpg|jpeg|png|webp|heic|gif|bmp|img)$',
          caseSensitive: false,
        ).hasMatch(receiptPath)) {
      return false;
    }
    final int totalCents = cents(expense.amount);
    if (totalCents <= 0 || expense.payments.isEmpty) return false;

    final Set<String> paymentMembers = <String>{};
    int paidCents = 0;
    for (final ExpensePayment payment in expense.payments) {
      final String member = payment.member.trim();
      if (member.isEmpty ||
          payment.amountCents <= 0 ||
          !paymentMembers.add(member)) {
        return false;
      }
      paidCents += payment.amountCents;
    }
    if (paidCents != totalCents) return false;
    if (expense.payments.length > 1 && expense.allocations.isEmpty) {
      return false;
    }
    if (expense.allocations.isEmpty) return true;

    final Set<String> allocationMembers = <String>{};
    int allocatedCents = 0;
    for (final ExpenseAllocation allocation in expense.allocations) {
      final String member = allocation.member.trim();
      if (member.isEmpty ||
          allocation.amountCents <= 0 ||
          !allocationMembers.add(member)) {
        return false;
      }
      allocatedCents += allocation.amountCents;
    }
    return allocatedCents == totalCents;
  }

  static String normalizedCurrency(String currency) {
    final String normalized = currency.trim().toUpperCase();
    return normalized.isEmpty ? 'CNY' : normalized;
  }

  static int myShareCents(Expense expense) {
    if (expense.allocations.isEmpty) {
      return expense.payments.length == 1 &&
              expense.payments.single.member == '我'
          ? cents(expense.amount)
          : 0;
    }
    return expense.allocations
        .where((ExpenseAllocation allocation) => allocation.member == '我')
        .fold<int>(
          0,
          (int total, ExpenseAllocation allocation) =>
              total + allocation.amountCents,
        );
  }

  static ExpenseBudgetSummary budgetSummary(Trip trip) {
    final Map<String, int> selfPaid = <String, int>{};
    final Map<String, int> othersPaid = <String, int>{};
    final Map<String, int> myShare = <String, int>{};
    final Map<String, Map<ExpenseCategory, int>> myShareByCategory =
        <String, Map<ExpenseCategory, int>>{};
    final Map<String, Map<String, int>> outstanding =
        <String, Map<String, int>>{};

    for (final Expense expense in trip.expenses) {
      final String normalizedCurrency = TripFinanceService.normalizedCurrency(
        expense.currency,
      );
      for (final ExpensePayment payment in expense.payments) {
        final Map<String, int> paid = payment.member == '我'
            ? selfPaid
            : othersPaid;
        paid[normalizedCurrency] =
            (paid[normalizedCurrency] ?? 0) + payment.amountCents;
      }

      final int myExpenseShareCents = myShareCents(expense);
      if (myExpenseShareCents != 0) {
        myShare[normalizedCurrency] =
            (myShare[normalizedCurrency] ?? 0) + myExpenseShareCents;
        final Map<ExpenseCategory, int> categoryTotals = myShareByCategory
            .putIfAbsent(normalizedCurrency, () => <ExpenseCategory, int>{});
        categoryTotals[expense.category] =
            (categoryTotals[expense.category] ?? 0) + myExpenseShareCents;
      }

      for (final ExpenseAllocation allocation in expense.allocations) {
        if (allocation.settled) continue;
        final Map<String, int> byMember = outstanding.putIfAbsent(
          normalizedCurrency,
          () => <String, int>{},
        );
        byMember[allocation.member] =
            (byMember[allocation.member] ?? 0) + allocation.amountCents;
      }
    }

    return ExpenseBudgetSummary(
      selfPaidByCurrency: selfPaid,
      othersPaidByCurrency: othersPaid,
      myShareByCurrency: myShare,
      myShareByCurrencyAndCategory: myShareByCategory,
      outstandingByCurrencyAndMember: outstanding,
    );
  }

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
      if (normalizedCurrency(expense.currency) != 'CNY') continue;
      if (expense.payments.length > 1 && expense.allocations.isEmpty) {
        continue;
      }
      for (final ExpensePayment payment in expense.payments) {
        paid[payment.member] =
            (paid[payment.member] ?? 0) + payment.amountCents;
      }
      final List<ExpenseAllocation> allocations =
          expense.allocations.isEmpty && expense.payments.length == 1
          ? <ExpenseAllocation>[
              ExpenseAllocation(
                member: expense.payments.single.member,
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
