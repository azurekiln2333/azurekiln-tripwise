import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';

String expenseMoney(double v) =>
    v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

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

  Future<void> _addExpense(BuildContext context) async {
    final (String title, double amount, ExpenseCategory category)? result =
        await showDialog<(String, double, ExpenseCategory)>(
          context: context,
          builder: (BuildContext context) => const _ExpenseDialog(),
        );
    if (result == null || !context.mounted) return;
    AppScope.of(context).addExpense(trip.id, result.$1, result.$2, result.$3);
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final double? remaining = trip.remaining;
    final double progress = trip.budget == null || trip.budget! <= 0
        ? 0
        : trip.spent / trip.budget!;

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
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        '已花 ¥${expenseMoney(trip.spent)}',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                    ),
                    Text(
                      trip.budget == null
                          ? '未设预算'
                          : (remaining! >= 0
                                ? '剩余 ¥${expenseMoney(remaining)}'
                                : '超支 ¥${expenseMoney(-remaining)}'),
                      style: text.labelLarge?.copyWith(
                        color: remaining != null && remaining < 0
                            ? colors.error
                            : colors.onPrimaryContainer,
                      ),
                    ),
                  ],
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: () => _addExpense(context),
          icon: const Icon(Icons.add),
          label: const Text('记一笔'),
        ),
        const SizedBox(height: 12),
        _CategoryBreakdown(trip: trip),
        const SizedBox(height: 4),
        if (trip.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              trip.budget == null
                  ? '先在编辑行程里设置预算,再记录每笔花费。'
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
                leading: Icon(expenseIcon(e.category), color: colors.primary),
                title: Text(e.title),
                subtitle: Text(
                  expenseLabel(e.category),
                  style: text.labelSmall,
                ),
                trailing: Text(
                  '¥${expenseMoney(e.amount)}',
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 分类统计:每类花费占比条 + 金额。
class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final Map<ExpenseCategory, double> breakdown = repo.expenseBreakdown(
      trip.id,
    );
    if (breakdown.isEmpty) return const SizedBox.shrink();
    final double total = trip.spent;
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
            for (final MapEntry<ExpenseCategory, double> e
                in breakdown.entries) ...[
              Row(
                children: [
                  Icon(expenseIcon(e.key), size: 16, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(expenseLabel(e.key), style: text.bodySmall),
                  const Spacer(),
                  Text(
                    '¥${expenseMoney(e.value)} · ${(e.value / total * 100).toStringAsFixed(0)}%',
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
                  value: total > 0 ? e.value / total : 0,
                  minHeight: 4,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog();

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.food;
  String? _errorText;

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
    Navigator.of(context).pop((title, amount, _category));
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
