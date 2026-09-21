import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/app_scope.dart';
import 'trip_detail_page.dart';

/// 新建或编辑行程。tripId 为空表示新建。
class TripEditPage extends StatefulWidget {
  const TripEditPage({this.tripId, super.key});

  final String? tripId;

  @override
  State<TripEditPage> createState() => _TripEditPageState();
}

class _TripEditPageState extends State<TripEditPage> {
  late final AppRepository _repo = AppScope.of(context);

  late final TextEditingController _titleController;
  late final TextEditingController _destinationController;
  late final TextEditingController _noteController;
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _membersController = TextEditingController();
  final FocusNode _destinationFocusNode = FocusNode();

  late DateTime _startDate;
  late DateTime _endDate;
  final List<String> _members = <String>[];
  bool _initialized = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _destinationController = TextEditingController();
    _noteController = TextEditingController();
    final DateTime now = DateTime.now().withoutTime();
    _startDate = now.add(const Duration(days: 7));
    _endDate = _startDate.add(const Duration(days: 3));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final Trip? trip = widget.tripId == null
        ? null
        : _repo.tripById(widget.tripId!);
    if (trip != null) {
      _titleController.text = trip.title;
      _destinationController.text = trip.destination;
      _noteController.text = trip.note;
      if (trip.budget != null) {
        _budgetController.text = trip.budget! % 1 == 0
            ? trip.budget!.toStringAsFixed(0)
            : trip.budget!.toStringAsFixed(2);
      }
      _members
        ..clear()
        ..addAll(trip.members);
      _startDate = trip.startDate;
      _endDate = trip.endDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _destinationController.dispose();
    _noteController.dispose();
    _budgetController.dispose();
    _membersController.dispose();
    _destinationFocusNode.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked == null) return;
    setState(() {
      _startDate = picked;
      if (_endDate.isBefore(_startDate)) {
        _endDate = _startDate;
      }
    });
  }

  Future<void> _pickEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate.isBefore(_startDate) ? _startDate : _endDate,
      firstDate: _startDate,
      lastDate: _startDate.add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _endDate = picked);
  }

  void _save() {
    final String title = _titleController.text.trim();
    final String destination = _destinationController.text.trim();
    if (title.isEmpty || destination.isEmpty) {
      setState(() => _errorText = '请填写行程名称和目的地');
      return;
    }
    if (_endDate.isBefore(_startDate)) {
      setState(() => _errorText = '返回日期不能早于出发日期');
      return;
    }
    final String budgetText = _budgetController.text.trim();
    double? budget;
    if (budgetText.isNotEmpty) {
      budget = double.tryParse(budgetText);
      if (budget == null || budget <= 0) {
        setState(() => _errorText = '预算需为大于 0 的数字');
        return;
      }
    }
    setState(() => _errorText = null);

    final List<String> typedMembers = _membersController.text
        .split(RegExp(r'[、,，]'))
        .map((String m) => m.trim())
        .where((String m) => m.isNotEmpty)
        .toList();
    final List<String> members = <String>{
      ..._members,
      ...typedMembers,
    }.toList();

    final AppRepository repo = _repo;
    if (widget.tripId == null) {
      final Trip trip = repo.createTrip(
        title: title,
        destination: destination,
        startDate: _startDate,
        endDate: _endDate,
        note: _noteController.text.trim(),
        budget: budget,
      );
      if (members.isNotEmpty) repo.setMembers(trip.id, members);
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TripDetailPage(tripId: trip.id),
        ),
      );
    } else {
      repo.updateTrip(
        widget.tripId!,
        title: title,
        destination: destination,
        startDate: _startDate,
        endDate: _endDate,
        note: _noteController.text.trim(),
        budget: budget,
      );
      repo.setMembers(widget.tripId!, members);
      Navigator.of(context).pop();
    }
  }

  void _addMember() {
    final String value = _membersController.text.trim();
    if (value.isEmpty) return;
    final List<String> values = value
        .split(RegExp(r'[、,，]'))
        .map((String member) => member.trim())
        .where((String member) => member.isNotEmpty)
        .toList();
    setState(() {
      for (final String member in values) {
        if (!_members.contains(member)) _members.add(member);
      }
      _membersController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final bool isEditing = widget.tripId != null;
    final List<String> names = _repo.destinations
        .map((Destination d) => d.name)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? '编辑行程' : '新建行程')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: '行程名称',
              hintText: '例如:大理环海慢游',
            ),
          ),
          const SizedBox(height: 14),
          RawAutocomplete<String>(
            textEditingController: _destinationController,
            focusNode: _destinationFocusNode,
            optionsBuilder: (TextEditingValue value) {
              final String q = value.text.trim();
              if (q.isEmpty) return const Iterable<String>.empty();
              return names.where((String n) => n.contains(q));
            },
            fieldViewBuilder:
                (
                  BuildContext context,
                  TextEditingController controller,
                  FocusNode focusNode,
                  VoidCallback onFieldSubmitted,
                ) {
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: '目的地',
                      hintText: '输入或从目的地库选择',
                      prefixIcon: Icon(Icons.place_outlined),
                    ),
                    onSubmitted: (String _) => onFieldSubmitted(),
                  );
                },
            optionsViewBuilder:
                (
                  BuildContext context,
                  AutocompleteOnSelected<String> onSelected,
                  Iterable<String> options,
                ) {
                  return Align(
                    alignment: Alignment.topLeft,
                    child: Material(
                      elevation: 4,
                      borderRadius: BorderRadius.circular(12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxHeight: 200,
                          maxWidth: 280,
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          children: options
                              .map(
                                (String option) => ListTile(
                                  dense: true,
                                  title: Text(option),
                                  onTap: () => onSelected(option),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  );
                },
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: '出发日期',
                  value: _startDate,
                  onTap: _pickStartDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DateField(
                  label: '返回日期',
                  value: _endDate,
                  onTap: _pickEndDate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '共 ${_endDate.difference(_startDate).inDays + 1} 天',
            style: text.labelMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: '备注(可选)',
              hintText: '预算、同行人、注意事项…',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '预算(可选)',
              prefixText: '¥ ',
              hintText: '用于在详情页对照花费',
            ),
          ),
          const SizedBox(height: 14),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: '同行人(可选)',
              prefixIcon: Icon(Icons.group_outlined),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_members.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: _members
                          .map(
                            (String member) => InputChip(
                              label: Text(member),
                              onDeleted: () =>
                                  setState(() => _members.remove(member)),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                TextField(
                  controller: _membersController,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addMember(),
                  decoration: InputDecoration(
                    hintText: '输入姓名后添加',
                    suffixIcon: IconButton(
                      tooltip: '添加同行人',
                      icon: const Icon(Icons.add),
                      onPressed: _addMember,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              style: text.bodySmall?.copyWith(color: colors.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(isEditing ? '保存修改' : '创建行程'),
          ),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.event_outlined),
        ),
        child: Text(
          '${value.year}/${value.month}/${value.day}',
          style: TextStyle(color: colors.onSurface),
        ),
      ),
    );
  }
}
