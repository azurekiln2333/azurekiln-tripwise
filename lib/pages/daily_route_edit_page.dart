import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/local_media_service.dart';
import '../widgets/app_scope.dart';

const List<String> _locationTagOptions = <String>[
  '高铁站',
  '火车站',
  '地铁站',
  '机场',
  '公交站',
  '客运站',
  '码头',
  '其他',
];

class DailyRouteEditPage extends StatefulWidget {
  const DailyRouteEditPage({
    required this.tripId,
    required this.dayIndex,
    super.key,
  });

  final String tripId;
  final int dayIndex;

  @override
  State<DailyRouteEditPage> createState() => _DailyRouteEditPageState();
}

class _DailyRouteEditPageState extends State<DailyRouteEditPage> {
  late List<_ActivityDraft> _drafts;
  late AppRepository _repo;
  bool _initialized = false;
  bool _cleanupRequested = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _repo = AppScope.of(context);
    final Trip trip = _repo.tripById(widget.tripId)!;
    _drafts = trip
        .activitiesOf(widget.dayIndex)
        .map(
          (Activity activity) =>
              _ActivityDraft.from(activity, place: trip.placeFor(activity)),
        )
        .toList();
  }

  @override
  void dispose() {
    if (_initialized) _cleanupUnusedImages();
    for (final _ActivityDraft draft in _drafts) {
      draft.dispose();
    }
    super.dispose();
  }

  void _save() {
    bool hasInvalidTicketPrice = false;
    for (final _ActivityDraft draft in _drafts) {
      if (draft.type != ActivityType.sightseeing) continue;
      final String rawPrice = draft.ticketPrice.text.trim();
      final double? price = rawPrice.isEmpty ? null : double.tryParse(rawPrice);
      draft.ticketPriceError =
          rawPrice.isNotEmpty &&
          (price == null || !price.isFinite || price.isNegative);
      hasInvalidTicketPrice |= draft.ticketPriceError;
    }
    if (hasInvalidTicketPrice) {
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写有效的非负门票价格')));
      return;
    }

    _repo.saveDayActivities(
      widget.tripId,
      widget.dayIndex,
      _drafts.map((_ActivityDraft draft) => draft.toActivity()).toList(),
    );
    _cleanupUnusedImages();
    Navigator.of(context).pop();
  }

  void _cleanupUnusedImages() {
    if (_cleanupRequested) return;
    _cleanupRequested = true;
    unawaited(_repo.cleanupLocalImages());
  }

  void _addStop(ActivityType type) => setState(() {
    for (final _ActivityDraft draft in _drafts) {
      draft.expanded = false;
    }
    _drafts.add(_ActivityDraft.empty(type)..expanded = true);
  });

  Future<void> _addExistingPlace(Trip trip) async {
    final TripPlace? place = await showModalBottomSheet<TripPlace>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Text(
                '选择行程地点',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ...trip.places.map(
              (TripPlace place) => ListTile(
                leading: Icon(
                  place.type == ActivityType.location
                      ? Icons.place_outlined
                      : Icons.attractions_outlined,
                ),
                title: Text(place.name),
                subtitle: Text(
                  [
                    _activityTypeName(place.type),
                    if (place.locationTag?.trim().isNotEmpty == true)
                      place.locationTag!,
                  ].join(' · '),
                ),
                onTap: () => Navigator.of(context).pop(place),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted || place == null) return;
    setState(() {
      for (final _ActivityDraft draft in _drafts) {
        draft.expanded = false;
      }
      _drafts.add(_ActivityDraft.fromPlace(place)..expanded = true);
    });
  }

  Future<void> _pickTicketPhotos(_ActivityDraft draft) async {
    final int remaining = 10 - draft.ticketPhotoPaths.length;
    if (remaining <= 0) return;
    try {
      final List<String>? pickedPaths = await LocalMediaService.instance
          .pickImages(maxCount: remaining);
      final List<String> paths = pickedPaths ?? const <String>[];
      if (!mounted || paths.isEmpty) return;
      setState(() {
        final Set<String> knownPaths = draft.ticketPhotoPaths.toSet();
        for (final String path in paths) {
          if (draft.ticketPhotoPaths.length >= 10) break;
          if (knownPaths.add(path)) draft.ticketPhotoPaths.add(path);
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('无法添加照片')));
    }
  }

  Widget _ticketPhotosField(_ActivityDraft draft) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              '附件照片 ${draft.ticketPhotoPaths.length}/10',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          IconButton.filledTonal(
            tooltip: '添加照片',
            onPressed: draft.ticketPhotoPaths.length >= 10
                ? null
                : () => _pickTicketPhotos(draft),
            icon: const Icon(Icons.add_photo_alternate_outlined),
          ),
        ],
      ),
      if (draft.ticketPhotoPaths.isEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            '尚未添加照片',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        )
      else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final String path in draft.ticketPhotoPaths)
              _ticketPhotoThumbnail(
                path,
                draft: draft,
                onRemove: () =>
                    setState(() => draft.ticketPhotoPaths.remove(path)),
              ),
          ],
        ),
    ],
  );

  Widget _ticketPhotoThumbnail(
    String path, {
    required _ActivityDraft draft,
    VoidCallback? onRemove,
  }) => SizedBox.square(
    dimension: 76,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: FutureBuilder<Uint8List?>(
            future: draft.imageFor(path),
            builder:
                (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
                  if (snapshot.data == null) {
                    return ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: Center(
                        child:
                            snapshot.connectionState == ConnectionState.waiting
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.broken_image_outlined),
                      ),
                    );
                  }
                  return Image.memory(
                    snapshot.data!,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? trace,
                        ) => const Icon(Icons.broken_image_outlined),
                  );
                },
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              tooltip: '移除照片',
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 16),
            ),
          ),
      ],
    ),
  );

  List<Widget> _fields(_ActivityDraft draft) {
    Widget sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      ),
    );

    final List<Widget> fields = <Widget>[
      DropdownButtonFormField<ActivityType>(
        initialValue: draft.type,
        decoration: const InputDecoration(labelText: '路线点类型'),
        items: ActivityType.values
            .map(
              (ActivityType type) => DropdownMenuItem(
                value: type,
                child: Text(_activityTypeName(type)),
              ),
            )
            .toList(),
        onChanged: draft.placeId != null
            ? null
            : (ActivityType? type) {
                if (type == null) return;
                setState(() {
                  draft.type = type;
                  if (type != ActivityType.location) draft.locationTag = null;
                });
              },
      ),
      TextField(
        controller: draft.title,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: switch (draft.type) {
            ActivityType.transport => '交通方式',
            ActivityType.hotel => '住宿名称',
            ActivityType.location => '地点名称',
            _ => '景点 / 安排名称',
          },
          hintText: switch (draft.type) {
            ActivityType.transport => '例如：高铁、机场大巴、地铁',
            ActivityType.hotel => '例如：酒店、民宿名称',
            ActivityType.location => '例如：学校、车站、集合点',
            _ => '例如：学校、杭州东站、西湖',
          },
        ),
      ),
    ];
    if (draft.type == ActivityType.location) {
      fields.add(
        DropdownButtonFormField<String>(
          initialValue: draft.locationTag ?? '',
          decoration: const InputDecoration(labelText: '地点标签'),
          items: <DropdownMenuItem<String>>[
            const DropdownMenuItem(value: '', child: Text('未设置')),
            ..._locationTagOptions.map(
              (String tag) =>
                  DropdownMenuItem<String>(value: tag, child: Text(tag)),
            ),
          ],
          onChanged: (String? tag) => setState(
            () => draft.locationTag = tag == null || tag.isEmpty ? null : tag,
          ),
        ),
      );
    }
    if (draft.type == ActivityType.location ||
        draft.type == ActivityType.sightseeing) {
      fields.add(
        TextField(
          controller: draft.address,
          decoration: const InputDecoration(labelText: '地址（可选）'),
        ),
      );
    }
    if (draft.type == ActivityType.transport) {
      fields.addAll([
        sectionTitle('行程区间'),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: draft.fromLocation,
                decoration: InputDecoration(
                  labelText: '起点',
                  hintText: '例如：学校',
                  suffixIcon: _placePicker(draft.fromLocation),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward, size: 18),
            ),
            Expanded(
              child: TextField(
                controller: draft.toLocation,
                decoration: InputDecoration(
                  labelText: '终点',
                  hintText: '例如：高铁站',
                  suffixIcon: _placePicker(draft.toLocation),
                ),
              ),
            ),
          ],
        ),
        sectionTitle('班次与时间'),
        TextField(
          controller: draft.vehicleNumber,
          decoration: const InputDecoration(
            labelText: '车次 / 线路 / 车牌（可选）',
            hintText: '例如：G103、地铁 2 号线',
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _timeField(controller: draft.departureTime, label: '出发时间'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeField(controller: draft.arrivalTime, label: '到达时间'),
            ),
          ],
        ),
      ]);
    } else if (draft.type == ActivityType.hotel) {
      fields.addAll([
        sectionTitle('住宿信息'),
        TextField(
          controller: draft.address,
          decoration: const InputDecoration(labelText: '住宿地址 / 区域'),
        ),
        Row(
          children: [
            Expanded(
              child: _timeField(controller: draft.checkInTime, label: '入住时间'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeField(controller: draft.checkOutTime, label: '退房时间'),
            ),
          ],
        ),
      ]);
    } else {
      fields.add(_timeField(controller: draft.time, label: '时间（可选）'));
    }
    if (draft.type == ActivityType.sightseeing) {
      fields.addAll([
        sectionTitle('门票信息'),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: draft.ticketPrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (String value) {
                  final double? price = double.tryParse(value.trim());
                  setState(() {
                    draft.ticketPriceError =
                        value.trim().isNotEmpty &&
                        (price == null || !price.isFinite || price.isNegative);
                  });
                },
                decoration: InputDecoration(
                  labelText: '票价（可选）',
                  errorText: draft.ticketPriceError ? '请输入有效的非负价格' : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: draft.ticketCurrency,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: '币种'),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        _ticketValidityField(draft),
        _ticketPhotosField(draft),
      ]);
    }
    fields.addAll([
      TextField(
        controller: draft.description,
        minLines: 1,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: draft.type == ActivityType.transport
              ? '乘车说明（可选）'
              : '描述（可选）',
          hintText: draft.type == ActivityType.transport
              ? '例如：提前 20 分钟进站、在南广场集合'
              : '游览重点、预约提示或住宿备注',
        ),
      ),
      TextField(
        controller: draft.note,
        decoration: const InputDecoration(labelText: '其他备注（可选）'),
      ),
      if (draft.transitMode.text.isNotEmpty ||
          draft.transitNote.text.isNotEmpty) ...[
        TextField(
          controller: draft.transitMode,
          decoration: const InputDecoration(labelText: '旧版接驳方式'),
        ),
        TextField(
          controller: draft.transitNote,
          decoration: const InputDecoration(labelText: '旧版接驳说明'),
        ),
      ],
    ]);
    return fields
        .map(
          (Widget field) =>
              Padding(padding: const EdgeInsets.only(bottom: 12), child: field),
        )
        .toList();
  }

  Widget _ticketValidityField(_ActivityDraft draft) {
    String label = '选择有效期';
    if (draft.ticketValidFrom != null && draft.ticketValidUntil != null) {
      label =
          '${_dateLabel(draft.ticketValidFrom!)} - '
          '${_dateLabel(draft.ticketValidUntil!)}';
    } else if (draft.ticketValidFrom != null) {
      label = '自 ${_dateLabel(draft.ticketValidFrom!)} 起';
    } else if (draft.ticketValidUntil != null) {
      label = '截至 ${_dateLabel(draft.ticketValidUntil!)}';
    }
    final bool hasDate =
        draft.ticketValidFrom != null || draft.ticketValidUntil != null;
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: () => _pickTicketValidity(draft),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: '门票有效期（可选）',
          suffixIcon: hasDate
              ? IconButton(
                  tooltip: '清除有效期',
                  onPressed: () => setState(() {
                    draft.ticketValidFrom = null;
                    draft.ticketValidUntil = null;
                  }),
                  icon: const Icon(Icons.clear),
                )
              : const Icon(Icons.date_range),
        ),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: hasDate ? null : Theme.of(context).hintColor,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickTicketValidity(_ActivityDraft draft) async {
    int firstYear = 1900;
    int lastYear = 2100;
    for (final DateTime? date in [
      draft.ticketValidFrom,
      draft.ticketValidUntil,
    ]) {
      if (date == null) continue;
      if (date.year < firstYear) firstYear = date.year;
      if (date.year > lastYear) lastYear = date.year;
    }
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(firstYear),
      lastDate: DateTime(lastYear, 12, 31),
      initialDateRange: draft.ticketDateRange,
      helpText: '选择门票有效期',
      saveText: '确定',
    );
    if (!mounted || picked == null) return;
    setState(() {
      draft.ticketValidFrom = picked.start;
      draft.ticketValidUntil = picked.end;
    });
  }

  Widget _placePicker(TextEditingController controller) =>
      PopupMenuButton<String>(
        tooltip: '选择已添加的地点',
        icon: const Icon(Icons.place_outlined),
        itemBuilder: (BuildContext context) => _drafts
            .where(
              ((_ActivityDraft item) =>
                  item.type == ActivityType.location &&
                  item.title.text.trim().isNotEmpty),
            )
            .map(
              ((_ActivityDraft item) => PopupMenuItem<String>(
                value: item.title.text.trim(),
                child: Text(item.title.text.trim()),
              )),
            )
            .toList(),
        onSelected: (String place) => setState(() => controller.text = place),
      );

  Widget _timeField({
    required TextEditingController controller,
    required String label,
  }) => TextField(
    controller: controller,
    keyboardType: TextInputType.datetime,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      labelText: label,
      suffixIcon: IconButton(
        tooltip: '选择时间',
        icon: const Icon(Icons.schedule),
        onPressed: () => _pickTime(controller),
      ),
    ),
  );

  Future<void> _pickTime(TextEditingController controller) async {
    final List<String> parts = controller.text.split(':');
    final int? hour = parts.length == 2 ? int.tryParse(parts[0]) : null;
    final int? minute = parts.length == 2 ? int.tryParse(parts[1]) : null;
    final TimeOfDay initialTime =
        hour != null &&
            minute != null &&
            hour >= 0 &&
            hour < 24 &&
            minute >= 0 &&
            minute < 60
        ? TimeOfDay(hour: hour, minute: minute)
        : TimeOfDay.now();
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || picked == null) return;
    setState(() {
      controller.text =
          '${picked.hour.toString().padLeft(2, '0')}:'
          '${picked.minute.toString().padLeft(2, '0')}';
    });
  }

  String _summary(_ActivityDraft draft) {
    if (draft.type == ActivityType.transport) {
      final String route = [
        if (draft.fromLocation.text.isNotEmpty) draft.fromLocation.text,
        if (draft.toLocation.text.isNotEmpty) draft.toLocation.text,
      ].join(' → ');
      final String times = [
        if (draft.departureTime.text.isNotEmpty) draft.departureTime.text,
        if (draft.arrivalTime.text.isNotEmpty) draft.arrivalTime.text,
      ].join('–');
      return [
        if (route.isNotEmpty) route,
        if (draft.vehicleNumber.text.isNotEmpty) draft.vehicleNumber.text,
        if (times.isNotEmpty) times,
      ].join(' · ');
    }
    if (draft.type == ActivityType.hotel) {
      return [
        if (draft.address.text.isNotEmpty) draft.address.text,
        if (draft.checkInTime.text.isNotEmpty) '入住 ${draft.checkInTime.text}',
        if (draft.checkOutTime.text.isNotEmpty) '退房 ${draft.checkOutTime.text}',
      ].join(' · ');
    }
    if (draft.type == ActivityType.location) {
      return [
        if (draft.locationTag != null) draft.locationTag!,
        if (draft.time.text.isNotEmpty) draft.time.text,
      ].join(' · ');
    }
    if (draft.type == ActivityType.sightseeing) {
      return [
        if (draft.time.text.isNotEmpty) draft.time.text,
        if (_ticketSummary(draft).isNotEmpty) _ticketSummary(draft),
      ].join(' · ');
    }
    return draft.time.text;
  }

  String _ticketSummary(_ActivityDraft draft) {
    final String price = draft.ticketPrice.text.trim();
    final String currency = draft.ticketCurrency.text.trim().isEmpty
        ? 'CNY'
        : draft.ticketCurrency.text.trim().toUpperCase();
    final DateTime? from = draft.ticketValidFrom;
    final DateTime? until = draft.ticketValidUntil;
    return [
      if (price.isNotEmpty) '门票 $currency $price',
      if (from != null && until != null)
        '有效期 ${_dateLabel(from)}-${_dateLabel(until)}'
      else if (from != null)
        '有效期自 ${_dateLabel(from)} 起'
      else if (until != null)
        '有效期至 ${_dateLabel(until)}',
      if (draft.ticketPhotoPaths.isNotEmpty)
        '${draft.ticketPhotoPaths.length} 张门票照片',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(widget.tripId)!;
    final DateTime date = trip.startDate.add(Duration(days: widget.dayIndex));
    return Scaffold(
      appBar: AppBar(
        title: Text('第${widget.dayIndex + 1}天路线'),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '${trip.destination} · ${date.year}/${date.month}/${date.day}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            '添加景点、交通或住宿作为路线节点；拖动卡片调整先后顺序。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: const Text('添加景点'),
                onPressed: () => _addStop(ActivityType.sightseeing),
              ),
              ActionChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: const Text('添加地点'),
                onPressed: () => _addStop(ActivityType.location),
              ),
              ActionChip(
                avatar: const Icon(Icons.link, size: 18),
                label: const Text('引用已有地点/景点'),
                onPressed: trip.places.isEmpty
                    ? null
                    : () => _addExistingPlace(trip),
              ),
              ActionChip(
                avatar: const Icon(Icons.directions_transit_outlined, size: 18),
                label: const Text('添加交通'),
                onPressed: () => _addStop(ActivityType.transport),
              ),
              ActionChip(
                avatar: const Icon(Icons.hotel_outlined, size: 18),
                label: const Text('添加住宿'),
                onPressed: () => _addStop(ActivityType.hotel),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_drafts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('这一天还没有景点安排')),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _drafts.length,
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final _ActivityDraft draft = _drafts.removeAt(oldIndex);
                  _drafts.insert(newIndex, draft);
                });
              },
              itemBuilder: (BuildContext context, int index) {
                final _ActivityDraft draft = _drafts[index];
                return Card(
                  key: ObjectKey(draft),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        leading: ReorderableDragStartListener(
                          index: index,
                          child: const Icon(Icons.drag_handle),
                        ),
                        title: Text(
                          '${_activityTypeName(draft.type)} ${index + 1} · '
                          '${draft.title.text.isEmpty ? '未命名' : draft.title.text}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: _summary(draft).isEmpty
                            ? null
                            : Text(
                                _summary(draft),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (draft.placeId != null)
                              const Tooltip(
                                message: '引用行程地点',
                                child: Icon(Icons.link, size: 18),
                              ),
                            IconButton(
                              tooltip: '删除路线点',
                              onPressed: () => setState(() {
                                _drafts.removeAt(index).dispose();
                              }),
                              icon: const Icon(Icons.delete_outline),
                            ),
                            Icon(
                              draft.expanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                          ],
                        ),
                        onTap: () => setState(() {
                          final bool shouldExpand = !draft.expanded;
                          for (final _ActivityDraft item in _drafts) {
                            item.expanded = false;
                          }
                          draft.expanded = shouldExpand;
                        }),
                      ),
                      if (draft.expanded)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          child: Column(children: _fields(draft)),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

String _activityTypeName(ActivityType type) => switch (type) {
  ActivityType.location => '地点',
  ActivityType.sightseeing => '游览',
  ActivityType.transport => '交通',
  ActivityType.food => '餐饮',
  ActivityType.hotel => '住宿',
  ActivityType.shopping => '购物',
  ActivityType.free => '自由活动',
};

String _dateLabel(DateTime date) =>
    '${date.year}/${date.month.toString().padLeft(2, '0')}/'
    '${date.day.toString().padLeft(2, '0')}';

class _ActivityDraft {
  _ActivityDraft({
    required this.id,
    required this.placeId,
    required this.type,
    required String title,
    required String time,
    required this.locationTag,
    required String ticketPrice,
    required String ticketCurrency,
    required this.ticketValidFrom,
    required this.ticketValidUntil,
    required this.legacyRedemptionCode,
    required this.legacyAttachmentUri,
    required List<String> ticketPhotoPaths,
    required String description,
    required String note,
    required String transitMode,
    required String transitNote,
    required String fromLocation,
    required String toLocation,
    required String vehicleNumber,
    required String departureTime,
    required String arrivalTime,
    required String address,
    required String checkInTime,
    required String checkOutTime,
    this.expanded = false,
    required this.done,
  }) : title = TextEditingController(text: title),
       time = TextEditingController(text: time),
       ticketPrice = TextEditingController(text: ticketPrice),
       ticketCurrency = TextEditingController(text: ticketCurrency),
       ticketPhotoPaths = List<String>.of(ticketPhotoPaths),
       description = TextEditingController(text: description),
       note = TextEditingController(text: note),
       transitMode = TextEditingController(text: transitMode),
       transitNote = TextEditingController(text: transitNote),
       fromLocation = TextEditingController(text: fromLocation),
       toLocation = TextEditingController(text: toLocation),
       vehicleNumber = TextEditingController(text: vehicleNumber),
       departureTime = TextEditingController(text: departureTime),
       arrivalTime = TextEditingController(text: arrivalTime),
       address = TextEditingController(text: address),
       checkInTime = TextEditingController(text: checkInTime),
       checkOutTime = TextEditingController(text: checkOutTime);

  factory _ActivityDraft.from(Activity activity, {TripPlace? place}) {
    final TicketInfo? ticketInfo = place == null
        ? activity.ticketInfo
        : place.ticketInfo;
    return _ActivityDraft(
      id: activity.id,
      placeId: place?.id ?? activity.placeId,
      type: place?.type ?? activity.type,
      title: place?.name ?? activity.title,
      time: activity.time ?? '',
      locationTag: place == null ? activity.locationTag : place.locationTag,
      ticketPrice: ticketInfo?.price?.toString() ?? '',
      ticketCurrency: ticketInfo?.currency ?? 'CNY',
      ticketValidFrom: ticketInfo?.validFrom,
      ticketValidUntil: ticketInfo?.validUntil,
      legacyRedemptionCode: ticketInfo?.redemptionCode ?? '',
      legacyAttachmentUri: ticketInfo?.attachmentUri ?? '',
      ticketPhotoPaths: ticketInfo?.photoPaths ?? const <String>[],
      description: place == null
          ? activity.description ?? ''
          : place.description ?? '',
      note: activity.note ?? '',
      transitMode: activity.transitMode ?? '',
      transitNote: activity.transitNote ?? '',
      fromLocation: activity.fromLocation ?? '',
      toLocation: activity.toLocation ?? '',
      vehicleNumber: activity.vehicleNumber ?? '',
      departureTime: activity.departureTime ?? '',
      arrivalTime: activity.arrivalTime ?? '',
      address: place == null ? activity.address ?? '' : place.address ?? '',
      checkInTime: activity.checkInTime ?? '',
      checkOutTime: activity.checkOutTime ?? '',
      done: activity.done,
    );
  }

  factory _ActivityDraft.fromPlace(TripPlace place) => _ActivityDraft(
    id: '',
    placeId: place.id,
    type: place.type,
    title: place.name,
    time: '',
    locationTag: place.locationTag,
    ticketPrice: place.ticketInfo?.price?.toString() ?? '',
    ticketCurrency: place.ticketInfo?.currency ?? 'CNY',
    ticketValidFrom: place.ticketInfo?.validFrom,
    ticketValidUntil: place.ticketInfo?.validUntil,
    legacyRedemptionCode: place.ticketInfo?.redemptionCode ?? '',
    legacyAttachmentUri: place.ticketInfo?.attachmentUri ?? '',
    ticketPhotoPaths: place.ticketInfo?.photoPaths ?? const <String>[],
    description: place.description ?? '',
    note: '',
    transitMode: '',
    transitNote: '',
    fromLocation: '',
    toLocation: '',
    vehicleNumber: '',
    departureTime: '',
    arrivalTime: '',
    address: place.address ?? '',
    checkInTime: '',
    checkOutTime: '',
    expanded: true,
    done: false,
  );

  factory _ActivityDraft.empty(ActivityType type) => _ActivityDraft(
    id: '',
    placeId: null,
    type: type,
    title: '',
    time: '',
    locationTag: null,
    ticketPrice: '',
    ticketCurrency: 'CNY',
    ticketValidFrom: null,
    ticketValidUntil: null,
    legacyRedemptionCode: '',
    legacyAttachmentUri: '',
    ticketPhotoPaths: const <String>[],
    description: '',
    note: '',
    transitMode: '',
    transitNote: '',
    fromLocation: '',
    toLocation: '',
    vehicleNumber: '',
    departureTime: '',
    arrivalTime: '',
    address: '',
    checkInTime: '',
    checkOutTime: '',
    expanded: true,
    done: false,
  );

  final String id;
  final String? placeId;
  ActivityType type;
  final TextEditingController title;
  final TextEditingController time;
  String? locationTag;
  final TextEditingController ticketPrice;
  final TextEditingController ticketCurrency;
  DateTime? ticketValidFrom;
  DateTime? ticketValidUntil;
  final String legacyRedemptionCode;
  final String legacyAttachmentUri;
  final List<String> ticketPhotoPaths;
  bool ticketPriceError = false;
  final TextEditingController description;
  final TextEditingController note;
  final TextEditingController transitMode;
  final TextEditingController transitNote;
  final TextEditingController fromLocation;
  final TextEditingController toLocation;
  final TextEditingController vehicleNumber;
  final TextEditingController departureTime;
  final TextEditingController arrivalTime;
  final TextEditingController address;
  final TextEditingController checkInTime;
  final TextEditingController checkOutTime;
  bool expanded;
  final bool done;
  final Map<String, Future<Uint8List?>> _photoReads =
      <String, Future<Uint8List?>>{};

  Future<Uint8List?> imageFor(String path) => _photoReads.putIfAbsent(
    path,
    () => LocalMediaService.instance.readImage(path),
  );

  DateTimeRange? get ticketDateRange {
    final DateTime? from = ticketValidFrom;
    final DateTime? until = ticketValidUntil;
    if (from == null || until == null || from.isAfter(until)) return null;
    return DateTimeRange(start: from, end: until);
  }

  Activity toActivity() {
    final String rawPrice = ticketPrice.text.trim();
    final bool hasTicketMetadata =
        rawPrice.isNotEmpty ||
        ticketValidFrom != null ||
        ticketValidUntil != null ||
        legacyRedemptionCode.trim().isNotEmpty ||
        legacyAttachmentUri.trim().isNotEmpty ||
        ticketPhotoPaths.isNotEmpty;
    return Activity(
      id: id,
      dayIndex: 0,
      placeId: placeId,
      title: title.text,
      time: time.text,
      type: type,
      locationTag: locationTag,
      description: description.text,
      note: note.text,
      transitMode: transitMode.text,
      transitNote: transitNote.text,
      fromLocation: fromLocation.text,
      toLocation: toLocation.text,
      vehicleNumber: vehicleNumber.text,
      departureTime: departureTime.text,
      arrivalTime: arrivalTime.text,
      address: address.text,
      checkInTime: checkInTime.text,
      checkOutTime: checkOutTime.text,
      ticketInfo: type == ActivityType.sightseeing && hasTicketMetadata
          ? TicketInfo(
              price: rawPrice.isEmpty ? null : double.parse(rawPrice),
              currency: ticketCurrency.text.trim().isEmpty
                  ? 'CNY'
                  : ticketCurrency.text.trim().toUpperCase(),
              validFrom: ticketValidFrom,
              validUntil: ticketValidUntil,
              redemptionCode: legacyRedemptionCode.trim().isEmpty
                  ? null
                  : legacyRedemptionCode,
              attachmentUri: legacyAttachmentUri.trim().isEmpty
                  ? null
                  : legacyAttachmentUri,
              photoPaths: List<String>.of(ticketPhotoPaths),
            )
          : null,
      done: done,
    );
  }

  void dispose() {
    title.dispose();
    time.dispose();
    ticketPrice.dispose();
    ticketCurrency.dispose();
    description.dispose();
    note.dispose();
    transitMode.dispose();
    transitNote.dispose();
    fromLocation.dispose();
    toLocation.dispose();
    vehicleNumber.dispose();
    departureTime.dispose();
    arrivalTime.dispose();
    address.dispose();
    checkInTime.dispose();
    checkOutTime.dispose();
    _photoReads.clear();
  }
}
