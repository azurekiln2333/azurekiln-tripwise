import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/trip_finance_service.dart';
import '../widgets/app_scope.dart';
import 'expense_detail_page.dart';

String expenseMoney(double v) =>
    v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

String _centsMoney(int cents) => (cents / 100).toStringAsFixed(2);

String _currencyTotalsText(Map<String, int> totals) {
  if (totals.isEmpty) return '暂无记录';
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

String expenseLabel(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.transport:
      return '交通';
    case ExpenseCategory.hotel:
      return '住宿';
    case ExpenseCategory.food:
      return '餐饮';
    case ExpenseCategory.ticket:
      return '门票';
    case ExpenseCategory.shopping:
      return '购物';
    case ExpenseCategory.other:
      return '其他';
  }
}

/// 预算标签页:预算概览(已花/剩余)+ 花费明细增删。
class BudgetTab extends StatelessWidget {
  const BudgetTab({required this.trip, super.key});

  final Trip trip;

  Future<void> _editBudget(BuildContext context) async {
    final ({bool confirmed, double? value})? result = await showDialog<
      ({bool confirmed, double? value})
    >(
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
                        '计入预算 ¥${expenseMoney(budgetSpent)}',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: '修改预算',
                      onPressed: () => _editBudget(context),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),
                Text(
                  trip.budget == null
                      ? 'CNY · 未设预算'
                      : 'CNY 预算 ¥${expenseMoney(trip.budget!)} · '
                            '${remaining! >= 0 ? '剩余 ¥${expenseMoney(remaining)}' : '超支 ¥${expenseMoney(-remaining)}'}',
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
                  label: '我付款',
                  totals: financeSummary.selfPaidByCurrency,
                  color: colors.onPrimaryContainer,
                ),
                const SizedBox(height: 4),
                _PaymentSummary(
                  label: '其他人付款',
                  totals: financeSummary.othersPaidByCurrency,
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
                label: const Text('记一笔'),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              tooltip: '添加手动汇率',
              onPressed: () => _addRate(context),
              icon: const Icon(Icons.currency_exchange),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _CategoryBreakdown(trip: trip),
        _SettlementCard(trip: trip),
        if (trip.currencyRates.isNotEmpty) _CurrencyRateCard(trip: trip),
        const SizedBox(height: 4),
        if (trip.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              trip.budget == null
                  ? '预算尚未设置，也没有花费记录。'
                  : '还没有花费记录,点“记一笔”开始记账。',
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          ...trip.expenses.reversed.map(
            (Expense e) => Dismissible(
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
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExpenseDetailPage(
                      tripId: trip.id,
                      expenseId: e.id,
                    ),
                  ),
                ),
                leading: Icon(expenseIcon(e.category), color: colors.primary),
                title: Text(e.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${expenseLabel(e.category)} · ${e.currency}'
                      '${e.payer == null ? '' : ' · 付款人 ${e.payer}'}',
                      style: text.labelSmall,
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
                              '${allocation.member} '
                              '${e.currency} ${_centsMoney(allocation.amountCents)}',
                              style: text.labelSmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
                trailing: Text(
                  '${e.currency} ${expenseMoney(e.amount)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
      ],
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
    final TextTheme text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 76,
          child: Text(label, style: text.labelMedium?.copyWith(color: color)),
        ),
        Expanded(
          child: Text(
            _currencyTotalsText(totals),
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
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final List<String> currencies = summary.outstandingByCurrencyAndMember.keys
        .toList()
      ..sort();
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
                Expanded(child: Text(member, style: text.bodySmall)),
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
              '待结清 AA 分摊',
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '暂无待结清分摊',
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
              'AA 分账建议（仅 CNY）',
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            ...suggestions.map(
              (SettlementSuggestion suggestion) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.swap_horiz_outlined),
                title: Text('${suggestion.from} → ${suggestion.to}'),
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
              '手动汇率',
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text('仅作为你的记录，不代表实时汇率。', style: text.labelSmall),
            ...trip.currencyRates.map(
              (CurrencyRate rate) => ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                title: Text('${rate.base}/${rate.quote} = ${rate.rate}'),
                subtitle: Text(
                  '更新于 ${rate.updatedAt.month}/${rate.updatedAt.day}',
                ),
                trailing: IconButton(
                  tooltip: '删除汇率',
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
  const _CategoryBreakdown({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Map<String, Map<ExpenseCategory, int>> breakdown =
        <String, Map<ExpenseCategory, int>>{};
    for (final Expense expense in trip.expenses) {
      final String currency = expense.currency.trim().toUpperCase().isEmpty
          ? 'CNY'
          : expense.currency.trim().toUpperCase();
      final Map<ExpenseCategory, int> categoryTotals = breakdown.putIfAbsent(
        currency,
        () => <ExpenseCategory, int>{},
      );
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) +
          TripFinanceService.cents(expense.amount);
    }
    if (breakdown.isEmpty) return const SizedBox.shrink();
    final List<String> currencies = breakdown.keys.toList()..sort();
    final Map<String, int> totalsByCurrency = <String, int>{
      for (final String currency in currencies)
        currency: breakdown[currency]!.values.reduce(
          (int a, int b) => a + b,
        ),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '分类统计',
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
                      Text(expenseLabel(category), style: text.bodySmall),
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
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty || amount == null || amount <= 0) {
      setState(() => _errorText = '请填写项目名称和大于 0 的金额');
      return;
    }
    Navigator.of(context).pop((
      title,
      amount,
      _category,
      _payer,
      _selectedParticipants.toList(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('记一笔'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '项目',
                hintText: '例如:晚餐',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: '金额(元)',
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
                      label: Text(expenseLabel(c)),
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
              decoration: const InputDecoration(labelText: '付款人'),
              items: _candidateMembers
                  .map(
                    (String member) => DropdownMenuItem<String>(
                      value: member,
                      child: Text(member),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value != null) setState(() => _payer = value);
              },
            ),
            const SizedBox(height: 10),
            Text('参与分摊的人', style: text.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _candidateMembers
                  .map(
                    (String member) => FilterChip(
                      label: Text(member),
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
              '未配置参与人时，这笔费用只记在付款人名下。',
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
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => _submit(context),
          child: const Text('保存'),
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
    final double? value = double.tryParse(_controller.text.trim());
    if (value == null || !value.isFinite || value <= 0) {
      setState(() => _errorText = '请输入大于 0 的预算金额');
      return;
    }
    Navigator.of(context).pop((confirmed: true, value: value));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('修改预算'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: '预算金额（CNY）',
          prefixText: '¥ ',
          errorText: _errorText,
        ),
      ),
      actions: [
        if (widget.budget != null)
          TextButton(
            onPressed: () => Navigator.of(
              context,
            ).pop((confirmed: true, value: null)),
            child: const Text('清除预算'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => _save(context),
          child: const Text('保存'),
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
    return AlertDialog(
      title: const Text('添加手动汇率'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _baseController,
                  decoration: const InputDecoration(labelText: '基准币种'),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('/'),
              ),
              Expanded(
                child: TextField(
                  controller: _quoteController,
                  decoration: const InputDecoration(labelText: '目标币种'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: '汇率'),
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
          child: const Text('取消'),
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
              setState(() => _errorText = '请填写不同币种和大于 0 的汇率');
              return;
            }
            Navigator.of(context).pop((base, quote, rate));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}
