import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/trip_finance_service.dart';
import '../widgets/app_scope.dart';
import 'expense_detail_page.dart';

String expenseMoney(double v) =>
    v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

String _centsMoney(int cents) => (cents / 100).toStringAsFixed(2);

String _currencyTotalsText(Map<String, int> totals, AppLocalizations l10n) {
  if (totals.isEmpty) return l10n.expenseNoRecords;
  final List<String> currencies = totals.keys.toList()..sort();
  return currencies
      .map((String currency) => '$currency ${_centsMoney(totals[currency]!)}')
      .join(' · ');
}

IconData expenseIcon(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.transport:
      return Icons.directions_car_outlined;
    case ExpenseCategory.hotel:
      return Icons.hotel_outlined;
    case ExpenseCategory.food:
      return Icons.restaurant_outlined;
    case ExpenseCategory.ticket:
      return Icons.confirmation_number_outlined;
    case ExpenseCategory.shopping:
      return Icons.shopping_bag_outlined;
    case ExpenseCategory.other:
      return Icons.receipt_long_outlined;
  }
}

String expenseLabel(ExpenseCategory category, AppLocalizations l10n) {
  switch (category) {
    case ExpenseCategory.transport:
      return l10n.expenseCategoryTransport;
    case ExpenseCategory.hotel:
      return l10n.expenseCategoryAccommodation;
    case ExpenseCategory.food:
      return l10n.expenseCategoryFood;
    case ExpenseCategory.ticket:
      return l10n.expenseCategoryTicket;
    case ExpenseCategory.shopping:
      return l10n.expenseCategoryShopping;
    case ExpenseCategory.other:
      return l10n.expenseCategoryOther;
  }
}

String expenseMemberLabel(String member, AppLocalizations l10n) =>
    member == '我' ? l10n.expenseSelfMember : member;

/// 预算标签页:预算概览(已花/剩余)+ 花费明细增删。
class BudgetTab extends StatelessWidget {
  const BudgetTab({required this.trip, super.key});

  final Trip trip;

  Future<void> _editBudget(BuildContext context) async {
    final ({bool confirmed, double? value})? result =
        await showDialog<({bool confirmed, double? value})>(
          context: context,
          builder: (_) => _BudgetDialog(budget: trip.budget),
        );
    if (result == null || !result.confirmed || !context.mounted) return;
    AppScope.of(context).setBudget(trip.id, result.value);
  }

  Future<void> _addExpense(BuildContext context) async {
    final (String, double, ExpenseCategory, String, List<String>)? result =
        await showDialog<
          (String, double, ExpenseCategory, String, List<String>)
        >(
          context: context,
          builder: (BuildContext context) =>
              _ExpenseDialog(members: trip.members),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addExpense(
      trip.id,
      result.$1,
      result.$2,
      result.$3,
      payer: result.$4,
      participants: result.$5,
    );
  }

  Future<void> _addRate(BuildContext context) async {
    final (String, String, double)? result =
        await showDialog<(String, String, double)>(
          context: context,
          builder: (_) => const _CurrencyRateDialog(),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addCurrencyRate(
      trip.id,
      base: result.$1,
      quote: result.$2,
      rate: result.$3,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final ExpenseBudgetSummary financeSummary =
        TripFinanceService.budgetSummary(trip);
    final double budgetSpent =
        ((financeSummary.selfPaidByCurrency['CNY'] ?? 0) +
            (financeSummary.othersPaidByCurrency['CNY'] ?? 0)) /
        100;
    final double? remaining = trip.budget == null
        ? null
        : trip.budget! - budgetSpent;
    final double progress = trip.budget == null || trip.budget! <= 0
        ? 0
        : budgetSpent / trip.budget!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.expenseBudgetSpent(
                          '¥${expenseMoney(budgetSpent)}',
                        ),
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.expenseEditBudget,
                      onPressed: () => _editBudget(context),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                Text(
                  trip.budget == null
                      ? l10n.expenseBudgetUnset
                      : '${l10n.expenseBudgetAmount('¥${expenseMoney(trip.budget!)}')} · '
                            '${remaining! >= 0 ? l10n.expenseBudgetRemaining('¥${expenseMoney(remaining)}') : l10n.expenseBudgetOverrun('¥${expenseMoney(-remaining)}')}',
                  style: text.labelLarge?.copyWith(
                    color: remaining != null && remaining < 0
                        ? colors.error
                        : colors.onPrimaryContainer,
                  ),
                ),
                if (trip.budget != null && trip.budget! > 0) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: colors.onPrimaryContainer.withValues(
                        alpha: .18,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progress > 1 ? colors.error : colors.primary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _PaymentSummary(
                  label: l10n.expenseSelfPaid,
                  totals: financeSummary.selfPaidByCurrency,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(height: 4),
                _PaymentSummary(
                  label: l10n.expenseOthersPaid,
                  totals: financeSummary.othersPaidByCurrency,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(height: 4),
                _PaymentSummary(
                  label: l10n.expensePersonalShare,
                  totals: financeSummary.myShareByCurrency,
                  color: colors.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
        _OutstandingSharingCard(summary: financeSummary),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => _addExpense(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.expenseAddEntry),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              tooltip: l10n.expenseAddManualRate,
              onPressed: () => _addRate(context),
              icon: const Icon(Icons.currency_exchange),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _CategoryBreakdown(trip: trip, personalSummary: financeSummary),
        _CategoryBreakdown(trip: trip),
        _SettlementCard(trip: trip),
        if (trip.currencyRates.isNotEmpty) _CurrencyRateCard(trip: trip),
        const SizedBox(height: 4),
        if (trip.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              trip.budget == null
                  ? l10n.expenseEmptyBudgetAndExpenses
                  : l10n.expenseEmptyExpenses,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...trip.expenses.reversed.map((Expense e) {
            final int myShareCents = TripFinanceService.myShareCents(e);
            final String currency = TripFinanceService.normalizedCurrency(
              e.currency,
            );
            final String paymentSummary = e.payments
                .map(
                  (ExpensePayment payment) =>
                      '${expenseMemberLabel(payment.member, l10n)} $currency ${_centsMoney(payment.amountCents)}',
                )
                .join(' · ');
            return Dismissible(
              key: ValueKey<String>(e.id),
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
              onDismissed: (_) => repo.removeExpense(trip.id, e.id),
              child: ListTile(
                onTap: () => _openExpenseDetails(context, e),
                leading: Icon(expenseIcon(e.category), color: colors.primary),
                title: Text(e.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${expenseLabel(e.category, l10n)} · $currency',
                      style: text.labelSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.expensePaymentContributors(paymentSummary),
                      style: text.labelSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      myShareCents > 0
                          ? l10n.expensePersonalShareAmount(
                              currency,
                              _centsMoney(myShareCents),
                            )
                          : l10n.expenseNotInPersonalShare,
                      style: text.labelSmall?.copyWith(
                        color: myShareCents > 0
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontWeight: myShareCents > 0 ? FontWeight.w600 : null,
                      ),
                    ),
                    if (e.allocations.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        runSpacing: 2,
                        children: [
                          Text(
                            'AA',
                            style: text.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                          for (final ExpenseAllocation allocation
                              in e.allocations)
                            Text(
                              '${expenseMemberLabel(allocation.member, l10n)} '
                              '$currency ${_centsMoney(allocation.amountCents)}',
                              style: text.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 92),
                      child: Text(
                        '$currency ${expenseMoney(e.amount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.expenseEditDetails,
                      onPressed: () => _openExpenseDetails(context, e),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  void _openExpenseDetails(BuildContext context, Expense expense) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ExpenseDetailPage(tripId: trip.id, expenseId: expense.id),
      ),
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({
    required this.label,
    required this.totals,
    required this.color,
  });

  final String label;
  final Map<String, int> totals;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 128,
          child: Text(label, style: text.labelMedium?.copyWith(color: color)),
        ),
        Expanded(
          child: Text(
            _currencyTotalsText(totals, l10n),
            style: text.labelMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _OutstandingSharingCard extends StatelessWidget {
  const _OutstandingSharingCard({required this.summary});

  final ExpenseBudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> currencies =
        summary.outstandingByCurrencyAndMember.keys.toList()..sort();
    final List<Widget> rows = <Widget>[];
    for (final String currency in currencies) {
      final Map<String, int> members =
          summary.outstandingByCurrencyAndMember[currency]!;
      final List<String> names = members.keys.toList()..sort();
      final List<String> outstandingNames = names
          .where((String member) => members[member]! > 0)
          .toList();
      if (outstandingNames.isEmpty) continue;
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            currency,
            style: text.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
      for (final String member in outstandingNames) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    expenseMemberLabel(member, l10n),
                    style: text.bodySmall,
                  ),
                ),
                Text(
                  '$currency ${_centsMoney(members[member]!)}',
                  style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      }
    }

    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.expenseOutstandingTitle,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.expenseOutstandingEmpty,
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              ...rows,
          ],
        ),
      ),
    );
  }
}

class _SettlementCard extends StatelessWidget {
  const _SettlementCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final List<SettlementSuggestion> suggestions = repo.settlementSuggestions(
      trip.id,
    );
    if (suggestions.isEmpty) return const SizedBox.shrink();
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.expenseSettlementSuggestionsTitle,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ...suggestions.map(
              (SettlementSuggestion suggestion) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.swap_horiz_outlined),
                title: Text(
                  '${expenseMemberLabel(suggestion.from, l10n)} → '
                  '${expenseMemberLabel(suggestion.to, l10n)}',
                ),
                trailing: Text(
                  '¥${(suggestion.amountCents / 100).toStringAsFixed(2)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyRateCard extends StatelessWidget {
  const _CurrencyRateCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.expenseManualRatesTitle,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(l10n.expenseManualRateDisclaimer, style: text.labelSmall),
            ...trip.currencyRates.map(
              (CurrencyRate rate) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text('${rate.base}/${rate.quote} = ${rate.rate}'),
                subtitle: Text(
                  l10n.expenseRateUpdated(
                    '${rate.updatedAt.month}/${rate.updatedAt.day}',
                  ),
                ),
                trailing: IconButton(
                  tooltip: l10n.expenseDeleteRate,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => repo.removeCurrencyRate(trip.id, rate.id),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 分类统计:每类花费占比条 + 金额。
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.trip, this.personalSummary});

  final Trip trip;
  final ExpenseBudgetSummary? personalSummary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Map<String, Map<ExpenseCategory, int>> breakdown =
        personalSummary?.myShareByCurrencyAndCategory ??
        <String, Map<ExpenseCategory, int>>{};
    if (personalSummary == null) {
      for (final Expense expense in trip.expenses) {
        final String currency = TripFinanceService.normalizedCurrency(
          expense.currency,
        );
        final Map<ExpenseCategory, int> categoryTotals = breakdown.putIfAbsent(
          currency,
          () => <ExpenseCategory, int>{},
        );
        categoryTotals[expense.category] =
            (categoryTotals[expense.category] ?? 0) +
            TripFinanceService.cents(expense.amount);
      }
    }
    if (breakdown.isEmpty) {
      if (personalSummary == null) return const SizedBox.shrink();
      return Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.expenseMyCategoryTitle,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.expenseMyCategoryEmpty,
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }
    final List<String> currencies = breakdown.keys.toList()..sort();
    final Map<String, int> totalsByCurrency = <String, int>{
      for (final String currency in currencies)
        currency: breakdown[currency]!.values.reduce((int a, int b) => a + b),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              personalSummary == null
                  ? l10n.expenseAllCategoryTitle
                  : l10n.expenseMyCategoryTitle,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final String currency in currencies) ...[
              Text(
                currency,
                style: text.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              for (final ExpenseCategory category in ExpenseCategory.values)
                if (breakdown[currency]!.containsKey(category)) ...[
                  Row(
                    children: [
                      Icon(
                        expenseIcon(category),
                        size: 16,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(expenseLabel(category, l10n), style: text.bodySmall),
                      const Spacer(),
                      Text(
                        '$currency ${_centsMoney(breakdown[currency]![category]!)} · '
                        '${(breakdown[currency]![category]! / totalsByCurrency[currency]! * 100).toStringAsFixed(0)}%',
                        style: text.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value:
                          breakdown[currency]![category]! /
                          totalsByCurrency[currency]!,
                      minHeight: 4,
                      backgroundColor: colors.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog({required this.members});

  final List<String> members;

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;
  String _payer = '我';
  late List<String> _candidateMembers;
  late Set<String> _selectedParticipants;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _candidateMembers = <String>{'我', ...widget.members}.toList();
    _selectedParticipants = <String>{..._candidateMembers};
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty ||
        amount == null ||
        !amount.isFinite ||
        !TripFinanceService.hasAtMostTwoDecimalPlaces(
          _amountController.text,
        ) ||
        !TripFinanceService.hasExactCentPrecision(amount)) {
      setState(() => _errorText = l10n.expenseFormInvalid);
      return;
    }
    Navigator.of(
      context,
    ).pop((title, amount, _category, _payer, _selectedParticipants.toList()));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.expenseAddEntry),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.expenseTitleLabel,
                hintText: l10n.expenseTitleExample,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.expenseAmountYuanLabel,
                prefixText: '¥ ',
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 0,
              children: ExpenseCategory.values
                  .map(
                    (ExpenseCategory c) => ChoiceChip(
                      label: Text(expenseLabel(c, l10n)),
                      avatar: Icon(expenseIcon(c), size: 15),
                      selected: _category == c,
                      onSelected: (bool _) => setState(() => _category = c),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _payer,
              decoration: InputDecoration(labelText: l10n.expensePayerLabel),
              items: _candidateMembers
                  .map(
                    (String member) => DropdownMenuItem<String>(
                      value: member,
                      child: Text(expenseMemberLabel(member, l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value != null) setState(() => _payer = value);
              },
            ),
            const SizedBox(height: 10),
            Text(l10n.expenseParticipantsLabel, style: text.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _candidateMembers
                  .map(
                    (String member) => FilterChip(
                      label: Text(expenseMemberLabel(member, l10n)),
                      selected: _selectedParticipants.contains(member),
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedParticipants.add(member);
                          } else {
                            _selectedParticipants.remove(member);
                          }
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.expenseUnallocatedPayerHint,
              style: text.labelSmall?.copyWith(color: colors.onSurfaceVariant),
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
          child: Text(l10n.expenseCancel),
        ),
        FilledButton(
          onPressed: () => _submit(context),
          child: Text(l10n.expenseSave),
        ),
      ],
    );
  }
}

class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.budget});

  final double? budget;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.budget == null ? '' : expenseMoney(widget.budget!),
  );
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double? value = double.tryParse(_controller.text.trim());
    if (value == null || !value.isFinite || value <= 0) {
      setState(() => _errorText = l10n.expenseBudgetInvalid);
      return;
    }
    Navigator.of(context).pop((confirmed: true, value: value));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.expenseEditBudget),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: l10n.expenseBudgetAmountCnyLabel,
          prefixText: '¥ ',
          errorText: _errorText,
        ),
      ),
      actions: [
        if (widget.budget != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop((confirmed: true, value: null)),
            child: Text(l10n.expenseClearBudget),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.expenseCancel),
        ),
        FilledButton(
          onPressed: () => _save(context),
          child: Text(l10n.expenseSave),
        ),
      ],
    );
  }
}

class _CurrencyRateDialog extends StatefulWidget {
  const _CurrencyRateDialog();

  @override
  State<_CurrencyRateDialog> createState() => _CurrencyRateDialogState();
}

class _CurrencyRateDialogState extends State<_CurrencyRateDialog> {
  final TextEditingController _baseController = TextEditingController(
    text: 'CNY',
  );
  final TextEditingController _quoteController = TextEditingController(
    text: 'JPY',
  );
  final TextEditingController _rateController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _baseController.dispose();
    _quoteController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.expenseAddManualRate),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _baseController,
                  decoration: InputDecoration(
                    labelText: l10n.expenseBaseCurrency,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('/'),
              ),
              Expanded(
                child: TextField(
                  controller: _quoteController,
                  decoration: InputDecoration(
                    labelText: l10n.expenseQuoteCurrency,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.expenseRateLabel),
          ),
          if (_errorText != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _errorText!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.expenseCancel),
        ),
        FilledButton(
          onPressed: () {
            final String base = _baseController.text.trim().toUpperCase();
            final String quote = _quoteController.text.trim().toUpperCase();
            final double? rate = double.tryParse(_rateController.text.trim());
            if (base.isEmpty ||
                quote.isEmpty ||
                base == quote ||
                rate == null ||
                rate <= 0) {
              setState(() => _errorText = l10n.expenseRateInvalid);
              return;
            }
            Navigator.of(context).pop((base, quote, rate));
          },
          child: Text(l10n.expenseSave),
        ),
      ],
    );
  }
}
