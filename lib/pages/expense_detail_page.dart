import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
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
  final List<_ExpensePaymentDraft> _paymentDrafts = <_ExpensePaymentDraft>[];
  bool _multiplePayments = false;
  ExpenseCategory _category = ExpenseCategory.other;
  DateTime? _transactionAt;
  String? _receiptPhotoPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    _repository = repo;
    if (_initialized) return;

    final Trip? trip = repo.tripById(widget.tripId);
    final Expense? expense = _findExpense(trip);
    if (trip == null || expense == null) {
      _loadError = l10n.expenseUnavailable;
      return;
    }

    _candidateMembers = <String>{
      '我',
      ...trip.members,
      if (expense.payer != null) expense.payer!,
      ...expense.payments.map((ExpensePayment payment) => payment.member),
      ...expense.allocations.map(
        (ExpenseAllocation allocation) => allocation.member,
      ),
    }.where((String member) => member.trim().isNotEmpty).toList();
    final List<ExpensePayment> payments = expense.payments.isEmpty
        ? <ExpensePayment>[
            ExpensePayment(
              member: expense.payer ?? '我',
              amountCents: TripFinanceService.cents(expense.amount),
            ),
          ]
        : expense.payments;
    _multiplePayments = payments.length > 1;
    _paymentDrafts
      ..clear()
      ..addAll(
        payments.map(
          (ExpensePayment payment) => _ExpensePaymentDraft(
            member: _candidateMembers.contains(payment.member)
                ? payment.member
                : _candidateMembers.first,
            amount: _formatCents(payment.amountCents),
          ),
        ),
      );
    _selectedMembers
      ..clear()
      ..addAll(
        expense.allocations
            .map((ExpenseAllocation allocation) => allocation.member)
            .where(_candidateMembers.contains),
      );
    if (_selectedMembers.isEmpty && expense.allocations.isNotEmpty) {
      _selectedMembers.add(_paymentDrafts.first.member);
    }
    _titleController.text = expense.title;
    _amountController.text = expense.amount.toString();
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
    for (final _ExpensePaymentDraft payment in _paymentDrafts) {
      payment.dispose();
    }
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
    if (amount == null ||
        !TripFinanceService.hasAtMostTwoDecimalPlaces(
          _amountController.text,
        ) ||
        !TripFinanceService.hasExactCentPrecision(amount)) {
      return false;
    }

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
              settled:
                  _paymentDrafts.length == 1 &&
                  allocation.member == _paymentDrafts.single.member,
            ),
          )
          .toList();

  void _addPayment(Expense expense) {
    if (!_canAddPayment()) return;
    setState(() {
      if (!_multiplePayments) {
        _paymentDrafts.single.amountController.text = expense.amount
            .toStringAsFixed(2);
        _multiplePayments = true;
      }
      final Set<String> used = _paymentDrafts
          .map((_ExpensePaymentDraft payment) => payment.member)
          .toSet();
      final String nextMember = _candidateMembers.firstWhere(
        (String member) => !used.contains(member),
        orElse: () => '',
      );
      _paymentDrafts.add(_ExpensePaymentDraft(member: nextMember));
    });
  }

  bool _canAddPayment() {
    final Set<String> used = _paymentDrafts
        .map((_ExpensePaymentDraft payment) => payment.member)
        .toSet();
    return _candidateMembers.any((String member) => !used.contains(member));
  }

  void _removePayment(int index) {
    if (_paymentDrafts.length <= 1) return;
    setState(() {
      _paymentDrafts.removeAt(index).dispose();
      if (_paymentDrafts.length == 1) _multiplePayments = false;
    });
  }

  Widget _paymentEditorRow(int index, Expense expense, AppLocalizations l10n) {
    final _ExpensePaymentDraft payment = _paymentDrafts[index];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: payment.member,
              decoration: InputDecoration(
                labelText: l10n.expensePaymentMemberLabel,
              ),
              items: _candidateMembers
                  .map(
                    (String member) => DropdownMenuItem<String>(
                      value: member,
                      child: Text(_memberLabel(member, l10n)),
                    ),
                  )
                  .toList(),
              onChanged: (String? value) {
                if (value != null) {
                  setState(() => payment.member = value);
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 132,
            child: TextField(
              controller: payment.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.expensePaymentAmountLabel,
                prefixText: '${expense.currency} ',
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          IconButton(
            tooltip: l10n.expenseRemovePayer,
            onPressed: _paymentDrafts.length > 1
                ? () => _removePayment(index)
                : null,
            icon: const Icon(Icons.remove_circle_outline),
          ),
        ],
      ),
    );
  }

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!_allocationDraftMatches(expense)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.expenseSaveBeforeSettle)));
      return;
    }
    if (_pickedImageDuringDraft &&
        _receiptPhotoPath != null &&
        _receiptPhotoPath != expense.receiptPhotoPath) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.expenseSaveReceiptFirst)));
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = _titleController.text.trim();
    final double? amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty ||
        amount == null ||
        !TripFinanceService.hasAtMostTwoDecimalPlaces(
          _amountController.text,
        ) ||
        !TripFinanceService.hasExactCentPrecision(amount) ||
        _candidateMembers.isEmpty ||
        _paymentDrafts.isEmpty ||
        _paymentDrafts.any(
          (_ExpensePaymentDraft payment) =>
              !_candidateMembers.contains(payment.member),
        )) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.expenseSaveValidation)));
      return;
    }

    final int totalCents = TripFinanceService.cents(amount);
    final List<ExpensePayment> payments;
    if (!_multiplePayments) {
      payments = <ExpensePayment>[
        ExpensePayment(
          member: _paymentDrafts.single.member,
          amountCents: totalCents,
        ),
      ];
    } else {
      final List<int?> contributions = _paymentDrafts
          .map(
            (_ExpensePaymentDraft payment) =>
                TripFinanceService.parsePositiveCents(
                  payment.amountController.text,
                ),
          )
          .toList();
      final Set<String> members = _paymentDrafts
          .map((_ExpensePaymentDraft payment) => payment.member.trim())
          .toSet();
      if (members.length != _paymentDrafts.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.expensePaymentDuplicateMember)),
        );
        return;
      }
      if (contributions.any((int? value) => value == null)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.expensePaymentInvalid)));
        return;
      }
      final int paidCents = contributions.fold<int>(
        0,
        (int total, int? value) => total + value!,
      );
      if (paidCents != totalCents) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.expensePaymentTotalMismatch)),
        );
        return;
      }
      payments = <ExpensePayment>[
        for (int index = 0; index < _paymentDrafts.length; index++)
          ExpensePayment(
            member: _paymentDrafts[index].member.trim(),
            amountCents: contributions[index]!,
          ),
      ];
    }
    if (payments.length > 1 && _selectedMembers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.expenseMultiPayerRequiresAllocation)),
      );
      return;
    }

    final Expense updated = Expense(
      id: expense.id,
      title: title,
      amount: amount,
      category: _category,
      currency: expense.currency,
      payer: payments.length == 1 ? payments.single.member : null,
      transactionAt: _transactionAt,
      transactionNumber: _nonEmpty(_transactionNumberController.text),
      merchantOrderNumber: _nonEmpty(_merchantOrderNumberController.text),
      receiptPhotoPath: _receiptPhotoPath,
      payments: payments,
      allocations: _draftAllocations(amount),
    );
    if (_repository?.updateExpense(widget.tripId, updated) != true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.expensePaymentInvalid)));
      return;
    }
    _saved = true;
    Navigator.of(context).pop();
  }

  String? _nonEmpty(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(widget.tripId);
    final Expense? expense = _findExpense(trip);
    if (!_initialized || trip == null || expense == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.expenseDetailTitle)),
        body: Center(child: Text(_loadError ?? l10n.expenseUnavailable)),
      );
    }

    final bool shareDraftMatches = _allocationDraftMatches(expense);
    final double? draftAmount = double.tryParse(_amountController.text.trim());
    final int displayedTotalCents =
        draftAmount == null ||
            !TripFinanceService.hasAtMostTwoDecimalPlaces(
              _amountController.text,
            ) ||
            !TripFinanceService.hasExactCentPrecision(draftAmount)
        ? 0
        : TripFinanceService.cents(draftAmount);
    final List<int?> parsedPaymentCents = _paymentDrafts
        .map(
          (_ExpensePaymentDraft payment) =>
              TripFinanceService.parsePositiveCents(
                payment.amountController.text,
              ),
        )
        .toList();
    final bool paymentEntriesValid =
        !_multiplePayments ||
        parsedPaymentCents.every((int? value) => value != null);
    final int displayedPaidCents = _multiplePayments
        ? parsedPaymentCents.fold<int>(
            0,
            (int total, int? value) => total + (value ?? 0),
          )
        : displayedTotalCents;
    final List<ExpenseAllocation>? previewAllocations =
        draftAmount == null ||
            !TripFinanceService.hasAtMostTwoDecimalPlaces(
              _amountController.text,
            ) ||
            !TripFinanceService.hasExactCentPrecision(draftAmount)
        ? null
        : _draftAllocations(draftAmount);
    final List<ExpenseAllocation> displayedAllocations = shareDraftMatches
        ? expense.allocations
        : previewAllocations ?? expense.allocations;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.expenseDetailTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          TextField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.expenseTitleLabel),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.expenseAmountLabel,
              prefixText: '${expense.currency} ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ExpenseCategory>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.expenseCategoryLabel),
            items: ExpenseCategory.values
                .map(
                  (ExpenseCategory category) =>
                      DropdownMenuItem<ExpenseCategory>(
                        value: category,
                        child: Text(_categoryLabel(category, l10n)),
                      ),
                )
                .toList(),
            onChanged: (ExpenseCategory? value) {
              if (value != null) setState(() => _category = value);
            },
          ),
          const SizedBox(height: 12),
          Text(
            l10n.expensePaymentDetailsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          if (!_multiplePayments)
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _paymentDrafts.single.member,
                    decoration: InputDecoration(
                      labelText: l10n.expensePayerLabel,
                    ),
                    items: _candidateMembers
                        .map(
                          (String member) => DropdownMenuItem<String>(
                            value: member,
                            child: Text(_memberLabel(member, l10n)),
                          ),
                        )
                        .toList(),
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() => _paymentDrafts.single.member = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    l10n.expensePaymentFullAmount(
                      '${expense.currency} ${_formatCents(displayedTotalCents)}',
                    ),
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  tooltip: l10n.expenseAddPayer,
                  onPressed: _canAddPayment()
                      ? () => _addPayment(expense)
                      : null,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                ),
              ],
            )
          else ...[
            for (int index = 0; index < _paymentDrafts.length; index++)
              _paymentEditorRow(index, expense, l10n),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _canAddPayment()
                      ? () => _addPayment(expense)
                      : null,
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(l10n.expenseAddPayer),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    l10n.expensePaymentTotalProgress(
                      '${expense.currency} ${_formatCents(displayedPaidCents)}',
                      '${expense.currency} ${_formatCents(displayedTotalCents)}',
                    ),
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color:
                          paymentEntriesValid &&
                              displayedPaidCents == displayedTotalCents
                          ? Theme.of(context).colorScheme.onSurfaceVariant
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          Text(
            l10n.expenseAllocationsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _candidateMembers
                .map(
                  (String member) => FilterChip(
                    label: Text(_memberLabel(member, l10n)),
                    selected: _selectedMembers.contains(member),
                    onSelected: (bool selected) =>
                        _toggleMember(member, selected),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.expenseSettlementTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (!shareDraftMatches &&
              (expense.allocations.isNotEmpty || _selectedMembers.isNotEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.expenseAllocationChangedHint,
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
                _selectedMembers.isEmpty
                    ? l10n.expenseUnallocated
                    : l10n.expenseAllocationPreviewHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final ExpenseAllocation allocation in displayedAllocations)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(_memberLabel(allocation.member, l10n)),
              subtitle: Text(
                '${expense.currency} ${(allocation.amountCents / 100).toStringAsFixed(2)}',
              ),
              value: allocation.settled,
              onChanged: shareDraftMatches
                  ? (bool? value) =>
                        _setSettled(expense, allocation, value ?? false)
                  : null,
            ),
          const SizedBox(height: 20),
          Text(
            l10n.expenseTransactionDetailsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule_outlined),
            title: Text(l10n.expenseTransactionTimeLabel),
            subtitle: Text(
              _transactionAt == null
                  ? l10n.expenseTransactionTimeUnset
                  : _formatDateTime(_transactionAt!),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_transactionAt != null)
                  IconButton(
                    tooltip: l10n.expenseClearTransactionTime,
                    onPressed: () => setState(() => _transactionAt = null),
                    icon: const Icon(Icons.close),
                  ),
                IconButton(
                  tooltip: l10n.expenseChooseTransactionTime,
                  onPressed: _pickTransactionTime,
                  icon: const Icon(Icons.edit_calendar_outlined),
                ),
              ],
            ),
          ),
          TextField(
            controller: _transactionNumberController,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.expenseTransactionNumberLabel,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _merchantOrderNumberController,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.expenseMerchantOrderNumberLabel,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.expenseReceiptPhotoLabel,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          if (_receiptPhotoPath == null)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.tonalIcon(
                onPressed: _pickReceiptPhoto,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(l10n.expenseAddReceiptPhoto),
              ),
            )
          else ...[
            _ReceiptPhoto(path: _receiptPhotoPath!),
            Row(
              children: [
                IconButton(
                  tooltip: l10n.expenseReplaceReceiptPhoto,
                  onPressed: _pickReceiptPhoto,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: l10n.expenseRemoveReceiptPhoto,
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
                child: Text(l10n.expenseCancel),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _save(expense),
                child: Text(l10n.expenseSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _formatCents(int amountCents) =>
    '${(amountCents ~/ 100)}.${(amountCents % 100).toString().padLeft(2, '0')}';

String _memberLabel(String member, AppLocalizations l10n) =>
    member == '我' ? l10n.expenseSelfMember : member;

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

String _categoryLabel(ExpenseCategory category, AppLocalizations l10n) {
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

String _formatDateTime(DateTime dateTime) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${dateTime.year}-${twoDigits(dateTime.month)}-${twoDigits(dateTime.day)} '
      '${twoDigits(dateTime.hour)}:${twoDigits(dateTime.minute)}';
}

class _ExpensePaymentDraft {
  _ExpensePaymentDraft({required this.member, String amount = ''})
    : amountController = TextEditingController(text: amount);

  String member;
  final TextEditingController amountController;

  void dispose() => amountController.dispose();
}
