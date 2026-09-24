import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/local_media_service.dart';
import '../services/trip_finance_service.dart';
import '../widgets/app_scope.dart';

class ExpenseDetailPage extends StatefulWidget {
  const ExpenseDetailPage({
    required this.tripId,
    required this.expenseId,
    super.key,
  });

  final String tripId;
  final String expenseId;

  @override
  State<ExpenseDetailPage> createState() => _ExpenseDetailPageState();
}

class _ExpenseDetailPageState extends State<ExpenseDetailPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _transactionNumberController =
      TextEditingController();
  final TextEditingController _merchantOrderNumberController =
      TextEditingController();

  AppRepository? _repository;
  bool _initialized = false;
  bool _saved = false;
  bool _pickedImageDuringDraft = false;
  String? _loadError;
  List<String> _candidateMembers = const <String>[];
  final Set<String> _selectedMembers = <String>{};
  String _payer = '我';
  ExpenseCategory _category = ExpenseCategory.other;
  DateTime? _transactionAt;
  String? _receiptPhotoPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AppRepository repo = AppScope.of(context);
    _repository = repo;
    if (_initialized) return;

    final Trip? trip = repo.tripById(widget.tripId);
    final Expense? expense = _findExpense(trip);
    if (trip == null || expense == null) {
      _loadError = '找不到这笔费用';
      return;
    }

    _candidateMembers = <String>{
      '我',
      ...trip.members,
      if (expense.payer != null) expense.payer!,
      ...expense.allocations.map(
        (ExpenseAllocation allocation) => allocation.member,
      ),
    }.where((String member) => member.trim().isNotEmpty).toList();
    _payer = _candidateMembers.contains(expense.payer)
        ? expense.payer!
        : _candidateMembers.first;
    _selectedMembers
      ..clear()
      ..addAll(
        expense.allocations
            .map((ExpenseAllocation allocation) => allocation.member)
            .where(_candidateMembers.contains),
      );
    if (_selectedMembers.isEmpty && expense.allocations.isNotEmpty) {
      _selectedMembers.add(_payer);
    }
    _titleController.text = expense.title;
    _amountController.text = expense.amount.toStringAsFixed(2);
    _transactionNumberController.text = expense.transactionNumber ?? '';
    _merchantOrderNumberController.text = expense.merchantOrderNumber ?? '';
    _category = expense.category;
    _transactionAt = expense.transactionAt;
    _receiptPhotoPath = expense.receiptPhotoPath;
    _initialized = true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _transactionNumberController.dispose();
    _merchantOrderNumberController.dispose();
    if (!_saved && _pickedImageDuringDraft) {
      unawaited(_repository?.cleanupLocalImages());
    }
    super.dispose();
  }

  Expense? _findExpense(Trip? trip) {
    if (trip == null) return null;
    for (final Expense expense in trip.expenses) {
      if (expense.id == widget.expenseId) return expense;
    }
    return null;
  }

  bool _allocationDraftMatches(Expense expense) {
    final double? amount = double.tryParse(_amountController.text.trim());
    if (amount == null || !amount.isFinite || amount <= 0) return false;
    if ((expense.payer ?? '我') != _payer) return false;

    final List<ExpenseAllocation> recalculated = _draftAllocations(amount);
    if (recalculated.length != expense.allocations.length) return false;
    for (final ExpenseAllocation next in recalculated) {
      if (!expense.allocations.any(
        (ExpenseAllocation current) =>
            current.member == next.member &&
            current.amountCents == next.amountCents,
      )) {
        return false;
      }
    }
    return true;
  }

  List<ExpenseAllocation> _draftAllocations(double amount) =>
      TripFinanceService.splitEqually(amount, _selectedMembers)
          .map(
            (ExpenseAllocation allocation) => ExpenseAllocation(
              member: allocation.member,
              amountCents: allocation.amountCents,
              settled: allocation.member == _payer,
            ),
          )
          .toList();

  Future<void> _pickTransactionTime() async {
    final DateTime now = DateTime.now();
    final DateTime initial = _transactionAt ?? now;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(() {
      _transactionAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickReceiptPhoto() async {
    final List<String>? paths = await LocalMediaService.instance.pickImages(
      maxCount: 1,
    );
    if (!mounted || paths == null || paths.isEmpty) return;
    setState(() {
      _receiptPhotoPath = paths.first;
      _pickedImageDuringDraft = true;
    });
  }

  void _toggleMember(String member, bool selected) {
    setState(() {
      if (selected) {
        _selectedMembers.add(member);
      } else {
        _selectedMembers.remove(member);
      }
    });
  }

  void _setSettled(Expense expense, ExpenseAllocation allocation, bool value) {
    if (!_allocationDraftMatches(expense)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('保存金额或分摊成员后，再更新结清状态')));
      return;
    }
    if (_pickedImageDuringDraft &&
        _receiptPhotoPath != null &&
        _receiptPhotoPath != expense.receiptPhotoPath) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先保存凭证图片，再更新结清状态')));
      return;
    }
    AppScope.of(context).setExpenseAllocationSettled(
      widget.tripId,
      widget.expenseId,
      allocation.member,
      value,
    );
  }

  void _save(Expense expense) {
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty ||
        amount == null ||
        !amount.isFinite ||
        amount <= 0 ||
        _candidateMembers.isEmpty ||
        !_candidateMembers.contains(_payer)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写有效项目、金额和付款人')));
      return;
    }

    final Expense updated = Expense(
      id: expense.id,
      title: title,
      amount: amount,
      category: _category,
      currency: expense.currency,
      payer: _payer,
      transactionAt: _transactionAt,
      transactionNumber: _nonEmpty(_transactionNumberController.text),
      merchantOrderNumber: _nonEmpty(_merchantOrderNumberController.text),
      receiptPhotoPath: _receiptPhotoPath,
      allocations: _draftAllocations(amount),
    );
    _repository?.updateExpense(widget.tripId, updated);
    _saved = true;
    Navigator.of(context).pop();
  }

  String? _nonEmpty(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(widget.tripId);
    final Expense? expense = _findExpense(trip);
    if (!_initialized || trip == null || expense == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('费用详情')),
        body: Center(child: Text(_loadError ?? '费用暂不可用')),
      );
    }

    final bool shareDraftMatches = _allocationDraftMatches(expense);
    final double? draftAmount = double.tryParse(_amountController.text.trim());
    final List<ExpenseAllocation>? previewAllocations =
        draftAmount != null && draftAmount.isFinite && draftAmount > 0
        ? _draftAllocations(draftAmount)
        : null;
    final List<ExpenseAllocation> displayedAllocations = shareDraftMatches
        ? expense.allocations
        : previewAllocations ?? expense.allocations;

    return Scaffold(
      appBar: AppBar(title: const Text('费用详情')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: '项目'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: '金额',
              prefixText: '${expense.currency} ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ExpenseCategory>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: '类别'),
            items: ExpenseCategory.values
                .map(
                  (ExpenseCategory category) =>
                      DropdownMenuItem<ExpenseCategory>(
                        value: category,
                        child: Text(_categoryLabel(category)),
                      ),
                )
                .toList(),
            onChanged: (ExpenseCategory? value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 20),
          Text('参与分摊', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _candidateMembers
                .map(
                  (String member) => FilterChip(
                    label: Text(member),
                    selected: _selectedMembers.contains(member),
                    onSelected: (bool selected) =>
                        _toggleMember(member, selected),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text('分摊与结清', style: Theme.of(context).textTheme.titleSmall),
          if (!shareDraftMatches &&
              (expense.allocations.isNotEmpty || _selectedMembers.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '保存金额或分摊成员后，结清状态会按新份额重新计算。',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 4),
          if (displayedAllocations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                _selectedMembers.isEmpty ? '未设置分摊' : '填写有效金额后可预览分摊',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final ExpenseAllocation allocation in displayedAllocations)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(allocation.member),
              subtitle: Text(
                '${expense.currency} ${(allocation.amountCents / 100).toStringAsFixed(2)}',
              ),
              value: allocation.settled || allocation.member == _payer,
              onChanged:
                  shareDraftMatches &&
                      allocation.member != (expense.payer ?? '我')
                  ? (bool? value) =>
                        _setSettled(expense, allocation, value ?? false)
                  : null,
            ),
          const SizedBox(height: 20),
          Text('交易资料', style: Theme.of(context).textTheme.titleSmall),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('交易时间'),
            subtitle: Text(
              _transactionAt == null ? '未填写' : _formatDateTime(_transactionAt!),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_transactionAt != null)
                  IconButton(
                    tooltip: '清除交易时间',
                    onPressed: () => setState(() => _transactionAt = null),
                    icon: const Icon(Icons.close),
                  ),
                IconButton(
                  tooltip: '选择交易时间',
                  onPressed: _pickTransactionTime,
                  icon: const Icon(Icons.edit_calendar_outlined),
                ),
              ],
            ),
          ),
          TextField(
            controller: _transactionNumberController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: '交易单号'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _merchantOrderNumberController,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: '商户单号'),
          ),
          const SizedBox(height: 20),
          Text('凭证照片', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          if (_receiptPhotoPath == null)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: _pickReceiptPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('添加照片'),
              ),
            )
          else ...[
            _ReceiptPhoto(path: _receiptPhotoPath!),
            Row(
              children: [
                IconButton(
                  tooltip: '替换凭证照片',
                  onPressed: _pickReceiptPhoto,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: '移除凭证照片',
                  onPressed: () => setState(() => _receiptPhotoPath = null),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('取消'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _save(expense),
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptPhoto extends StatelessWidget {
  const _ReceiptPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: FutureBuilder<Uint8List?>(
          future: LocalMediaService.instance.readImage(path),
          builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
            final Uint8List? bytes = snapshot.data;
            if (bytes == null) {
              return const Center(child: Icon(Icons.broken_image_outlined));
            }
            return Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (BuildContext context, Object error, _) =>
                  const Center(child: Icon(Icons.broken_image_outlined)),
            );
          },
        ),
      ),
    ),
  );
}

String _categoryLabel(ExpenseCategory category) {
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

String _formatDateTime(DateTime dateTime) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${dateTime.year}-${twoDigits(dateTime.month)}-${twoDigits(dateTime.day)} '
      '${twoDigits(dateTime.hour)}:${twoDigits(dateTime.minute)}';
}
