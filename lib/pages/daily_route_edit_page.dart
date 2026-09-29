import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/app_labels.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';
import '../services/local_media_service.dart';
import '../services/petal_map_service.dart';
import '../services/transport_schedule_service.dart';
import '../widgets/app_scope.dart';
import 'petal_place_picker_page.dart';

const List<String> _locationTagValues = <String>[
  'highSpeedRail',
  'railStation',
  'metroStation',
  'airport',
  'busStop',
  'coachStation',
  'ferryTerminal',
  'other',
];

class DailyRouteEditPage extends StatefulWidget {
  const DailyRouteEditPage({
    required this.tripId,
    required this.dayIndex,
    this.activityId,
    super.key,
  });

  final String tripId;
  final int dayIndex;
  final String? activityId;

  @override
  State<DailyRouteEditPage> createState() => _DailyRouteEditPageState();
}

class _DailyRouteEditPageState extends State<DailyRouteEditPage> {
  late List<_ActivityDraft> _drafts;
  late List<String> _activityOrder;
  late AppRepository _repo;
  bool _initialized = false;
  bool _cleanupRequested = false;
  bool _titleError = false;

  bool get _editingActivity => widget.activityId != null;

  DateTime get _dayDate {
    final DateTime start = _repo.tripById(widget.tripId)!.startDate;
    return DateTime(start.year, start.month, start.day + widget.dayIndex);
  }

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
    _drafts =
        (_editingActivity
                ? trip.activities.where(
                    (Activity a) => a.id == widget.activityId,
                  )
                : trip.activitiesOf(widget.dayIndex))
            .map(
              (Activity activity) => _ActivityDraft.from(
                activity,
                place: _repo.placeFor(activity),
              ),
            )
            .toList();
    _activityOrder = TransportScheduleService.activitiesForDay(
      trip,
      widget.dayIndex,
      includeOwned: true,
    ).map((Activity activity) => activity.id).toList();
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_editingActivity &&
        (_drafts.isEmpty || _drafts.single.title.text.trim().isEmpty)) {
      setState(() => _titleError = true);
      return;
    }
    bool hasInvalidTicketPrice = false;
    bool hasInvalidReservationDays = false;
    bool hasInvalidTransport = false;
    for (final _ActivityDraft draft in _drafts) {
      if (draft.type == ActivityType.transport) {
        draft.departureDate ??= _dayDate;
        draft.arrivalDate ??= _dayDate;
        final DateTime? departure = TransportScheduleService.dateTime(
          draft.departureDate!,
          draft.departureTime.text,
        );
        final DateTime? arrival = TransportScheduleService.dateTime(
          draft.arrivalDate!,
          draft.arrivalTime.text,
        );
        draft.departureTimeError =
            draft.departureTime.text.trim().isNotEmpty && departure == null;
        draft.arrivalTimeError =
            draft.arrivalTime.text.trim().isNotEmpty && arrival == null;
        draft.arrivalBeforeDeparture =
            draft.arrivalDate!.isBefore(draft.departureDate!) ||
            (departure != null &&
                arrival != null &&
                arrival.isBefore(departure));
        hasInvalidTransport |=
            draft.departureTimeError ||
            draft.arrivalTimeError ||
            draft.arrivalBeforeDeparture;
      }
      if (draft.type != ActivityType.sightseeing) continue;
      final String rawPrice = draft.ticketPrice.text.trim();
      final double? price = rawPrice.isEmpty ? null : double.tryParse(rawPrice);
      draft.ticketPriceError =
          rawPrice.isNotEmpty &&
          (price == null || !price.isFinite || price.isNegative);
      hasInvalidTicketPrice |= draft.ticketPriceError;
      final int? days = int.tryParse(draft.reservationAdvanceDays.text.trim());
      draft.reservationAdvanceDaysError =
          draft.reservationRequired && (days == null || days < 1 || days > 365);
      hasInvalidReservationDays |= draft.reservationAdvanceDaysError;
    }
    if (hasInvalidTransport) {
      setState(() {
        for (final _ActivityDraft draft in _drafts) {
          if (draft.departureTimeError ||
              draft.arrivalTimeError ||
              draft.arrivalBeforeDeparture) {
            draft.expanded = true;
          }
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _drafts.any((_ActivityDraft draft) => draft.arrivalBeforeDeparture)
                ? l10n.routeArrivalBeforeDeparture
                : l10n.routeInvalidTransportTime,
          ),
        ),
      );
      return;
    }
    if (hasInvalidTicketPrice) {
      setState(() {});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.routeInvalidTicketPrice)));
      return;
    }
    if (hasInvalidReservationDays) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.routeReservationAdvanceDaysInvalid)),
      );
      return;
    }

    if (_editingActivity) {
      final _ActivityDraft draft = _drafts.single;
      final bool saved = _repo.saveActivityDetails(
        widget.tripId,
        draft.toActivity(),
        coordinates: draft.longitude != null && draft.latitude != null
            ? TripPlaceCoordinates(
                longitude: draft.longitude!,
                latitude: draft.latitude!,
                petalPoiId: draft.petalPoiId,
              )
            : null,
      );
      if (!saved) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.tripDetailMissingMessage)));
        return;
      }
      _cleanupUnusedImages();
      Navigator.of(context).pop();
      return;
    }
    _repo.saveDayActivities(
      widget.tripId,
      widget.dayIndex,
      _drafts.map((_ActivityDraft draft) => draft.toActivity()).toList(),
      activityOrder: _activityOrder,
      placeLocationsByItemIndex: <int, TripPlaceCoordinates>{
        for (int index = 0; index < _drafts.length; index++)
          if (_drafts[index].longitude != null &&
              _drafts[index].latitude != null)
            index: TripPlaceCoordinates(
              longitude: _drafts[index].longitude!,
              latitude: _drafts[index].latitude!,
              petalPoiId: _drafts[index].petalPoiId,
            ),
      },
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
    final _ActivityDraft draft = _ActivityDraft.empty(
      type,
      id: _repo.newActivityId(),
    )..expanded = true;
    _drafts.add(draft);
    _activityOrder.add(draft.id);
  });

  Future<void> _addExistingPlace() async {
    String query = '';
    final TripPlace? place = await showModalBottomSheet<TripPlace>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) {
        final AppLocalizations l10n = AppLocalizations.of(context);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: FractionallySizedBox(
            heightFactor: 0.75,
            child: SafeArea(
              top: false,
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setSheetState) {
                  final List<TripPlace> matches = _repo.places.where((
                    TripPlace place,
                  ) {
                    return '${place.name} ${place.address ?? ''} ${activityTypeLabel(l10n, place.type)} ${locationTagLabel(l10n, place.locationTag)}'
                        .toLowerCase()
                        .contains(query);
                  }).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Text(
                          l10n.routeChooseTripPlace,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: l10n.mapSearchHint,
                            prefixIcon: const Icon(Icons.search),
                          ),
                          onChanged: (String value) => setSheetState(() {
                            query = value.trim().toLowerCase();
                          }),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: matches.isEmpty
                            ? Center(child: Text(l10n.mapSearchEmptyTitle))
                            : ListView.builder(
                                itemCount: matches.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final TripPlace place = matches[index];
                                  return ListTile(
                                    leading: Icon(switch (place.type) {
                                      ActivityType.sightseeing =>
                                        Icons.attractions_outlined,
                                      ActivityType.hotel =>
                                        Icons.hotel_outlined,
                                      ActivityType.food =>
                                        Icons.restaurant_outlined,
                                      ActivityType.shopping =>
                                        Icons.shopping_bag_outlined,
                                      _ => Icons.place_outlined,
                                    }),
                                    title: Text(place.name),
                                    subtitle: Text(
                                      [
                                        [
                                          activityTypeLabel(l10n, place.type),
                                          if (place.locationTag
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true)
                                            locationTagLabel(
                                              l10n,
                                              place.locationTag,
                                            ),
                                        ].join(' · '),
                                        if (place.address?.trim().isNotEmpty ==
                                            true)
                                          place.address!,
                                      ].join('\n'),
                                    ),
                                    onTap: () =>
                                        Navigator.of(context).pop(place),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
    if (!mounted || place == null) return;
    setState(() {
      for (final _ActivityDraft draft in _drafts) {
        draft.expanded = false;
      }
      final _ActivityDraft draft = _ActivityDraft.fromPlace(
        place,
        id: _repo.newActivityId(),
      )..expanded = true;
      _drafts.add(draft);
      _activityOrder.add(draft.id);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).routeCouldNotAddPhoto),
        ),
      );
    }
  }

  Widget _ticketPhotosField(_ActivityDraft draft) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.routeTicketPhotosCount(draft.ticketPhotoPaths.length, 10),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.routeAddPhoto,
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
              l10n.routeNoPhotos,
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
  }

  Widget _ticketPhotoThumbnail(
    String path, {
    required _ActivityDraft draft,
    VoidCallback? onRemove,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox.square(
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
                              snapshot.connectionState ==
                                  ConnectionState.waiting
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
                tooltip: l10n.routeRemovePhoto,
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
  }

  List<Widget> _fields(_ActivityDraft draft) {
    final AppLocalizations l10n = AppLocalizations.of(context);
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
        isExpanded: true,
        decoration: InputDecoration(labelText: l10n.routePointType),
        items: ActivityType.values
            .map(
              (ActivityType type) => DropdownMenuItem(
                value: type,
                child: Text(activityTypeLabel(l10n, type)),
              ),
            )
            .toList(),
        onChanged: draft.placeId != null || _editingActivity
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
        onChanged: (_) => setState(() => _titleError = false),
        decoration: InputDecoration(
          errorText: _editingActivity && _titleError
              ? l10n.tripDetailActivityRequired
              : null,
          labelText: switch (draft.type) {
            ActivityType.transport => l10n.routeTypeTransport,
            ActivityType.hotel => l10n.routeTypeAccommodation,
            ActivityType.location => l10n.routeTypeLocation,
            _ => l10n.routeTypeActivity,
          },
          hintText: switch (draft.type) {
            ActivityType.transport => l10n.routeTransportHint,
            ActivityType.hotel => l10n.routeAccommodationHint,
            ActivityType.location => l10n.routeLocationHint,
            _ => l10n.routeActivityHint,
          },
        ),
      ),
    ];
    if (draft.type == ActivityType.location) {
      fields.add(
        DropdownButtonFormField<String>(
          initialValue: locationTagValue(draft.locationTag) ?? '',
          decoration: InputDecoration(labelText: l10n.routeLocationTagLabel),
          items: <DropdownMenuItem<String>>[
            DropdownMenuItem(
              value: '',
              child: Text(l10n.routeLocationTagUnset),
            ),
            ..._locationTagValues.map(
              (String tag) => DropdownMenuItem<String>(
                value: tag,
                child: Text(locationTagLabel(l10n, tag)),
              ),
            ),
          ],
          onChanged: (String? tag) =>
              setState(() => draft.locationTag = locationTagValue(tag)),
        ),
      );
    }
    if (TripPlace.supportsActivityType(draft.type) &&
        draft.type != ActivityType.hotel) {
      fields.add(
        TextField(
          controller: draft.address,
          decoration: InputDecoration(
            labelText: l10n.routeAddressOptional,
            suffixIcon: IconButton(
              tooltip: l10n.mapPickPlaceTitle,
              onPressed: () => _pickPlaceFromMap(draft),
              icon: const Icon(Icons.map_outlined),
            ),
          ),
        ),
      );
    }
    if (draft.type == ActivityType.transport) {
      fields.addAll([
        sectionTitle(l10n.routeLegSection),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: draft.fromLocation,
                decoration: InputDecoration(
                  labelText: l10n.routeStartLabel,
                  hintText: l10n.routeStartHint,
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
                  labelText: l10n.routeEndLabel,
                  hintText: l10n.routeEndHint,
                  suffixIcon: _placePicker(draft.toLocation),
                ),
              ),
            ),
          ],
        ),
        sectionTitle(l10n.routeScheduleSection),
        TextField(
          controller: draft.vehicleNumber,
          decoration: InputDecoration(
            labelText: l10n.routeVehicleNumberOptional,
            hintText: l10n.routeVehicleNumberHint,
          ),
        ),
        _transportFieldPair(
          _transportDateField(draft, departure: true),
          _transportDateField(draft, departure: false),
        ),
        _transportFieldPair(
          _timeField(
            controller: draft.departureTime,
            label: l10n.routeDepartureTime,
            errorText: draft.departureTimeError
                ? l10n.routeInvalidTransportTime
                : null,
          ),
          _timeField(
            controller: draft.arrivalTime,
            label: l10n.routeArrivalTime,
            errorText: draft.arrivalTimeError
                ? l10n.routeInvalidTransportTime
                : draft.arrivalBeforeDeparture
                ? l10n.routeArrivalBeforeDeparture
                : null,
          ),
        ),
      ]);
    } else if (draft.type == ActivityType.hotel) {
      fields.addAll([
        sectionTitle(l10n.routeStaySection),
        TextField(
          controller: draft.address,
          decoration: InputDecoration(
            labelText: l10n.routeStayAddress,
            suffixIcon: IconButton(
              tooltip: l10n.mapPickPlaceTitle,
              onPressed: () => _pickPlaceFromMap(draft),
              icon: const Icon(Icons.map_outlined),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _timeField(
                controller: draft.checkInTime,
                label: l10n.routeCheckInTime,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _timeField(
                controller: draft.checkOutTime,
                label: l10n.routeCheckOutTime,
              ),
            ),
          ],
        ),
      ]);
    } else {
      fields.add(
        _timeField(controller: draft.time, label: l10n.routeTimeOptional),
      );
    }
    if (draft.type == ActivityType.sightseeing) {
      fields.addAll([
        sectionTitle(l10n.routeTicketInfoSection),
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
                  labelText: l10n.routeTicketPriceOptional,
                  errorText: draft.ticketPriceError
                      ? l10n.routeTicketPriceInvalid
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: draft.ticketCurrency,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l10n.routeCurrencyLabel),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        _ticketValidityField(draft),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.routeReservationRequired),
          value: draft.reservationRequired,
          onChanged: (bool? value) => setState(() {
            draft.reservationRequired = value ?? false;
            draft.reservationAdvanceDaysError = false;
            if (!draft.reservationRequired) {
              draft.reservationAdvanceDays.clear();
            }
          }),
        ),
        TextField(
          controller: draft.reservationAdvanceDays,
          enabled: draft.reservationRequired,
          keyboardType: TextInputType.number,
          onChanged: (String value) {
            final int? days = int.tryParse(value.trim());
            setState(() {
              draft.reservationAdvanceDaysError =
                  draft.reservationRequired &&
                  (days == null || days < 1 || days > 365);
            });
          },
          decoration: InputDecoration(
            labelText: l10n.routeReservationAdvanceDays,
            errorText: draft.reservationAdvanceDaysError
                ? l10n.routeReservationAdvanceDaysInvalid
                : null,
          ),
        ),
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
              ? l10n.routeTransitDescriptionOptional
              : l10n.routeDescriptionOptional,
          hintText: draft.type == ActivityType.transport
              ? l10n.routeTransitDescriptionHint
              : l10n.routeDescriptionHint,
        ),
      ),
      TextField(
        controller: draft.note,
        decoration: InputDecoration(labelText: l10n.routeOtherNoteOptional),
      ),
      if (draft.transitMode.text.isNotEmpty ||
          draft.transitNote.text.isNotEmpty) ...[
        TextField(
          controller: draft.transitMode,
          decoration: InputDecoration(labelText: l10n.routeLegacyTransitMode),
        ),
        TextField(
          controller: draft.transitNote,
          decoration: InputDecoration(labelText: l10n.routeLegacyTransitNote),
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    String label = l10n.routeSelectValidity;
    if (draft.ticketValidFrom != null && draft.ticketValidUntil != null) {
      label = l10n.routeValidityRangeSummary(
        dates.formatMediumDate(draft.ticketValidFrom!),
        dates.formatMediumDate(draft.ticketValidUntil!),
      );
    } else if (draft.ticketValidFrom != null) {
      label = l10n.routeValidityFrom(
        dates.formatMediumDate(draft.ticketValidFrom!),
      );
    } else if (draft.ticketValidUntil != null) {
      label = l10n.routeValidityUntil(
        dates.formatMediumDate(draft.ticketValidUntil!),
      );
    }
    final bool hasDate =
        draft.ticketValidFrom != null || draft.ticketValidUntil != null;
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: () => _pickTicketValidity(draft),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n.routeTicketValidityOptional,
          suffixIcon: hasDate
              ? IconButton(
                  tooltip: l10n.routeClearValidity,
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
    final AppLocalizations l10n = AppLocalizations.of(context);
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
      helpText: l10n.routeChooseTicketValidity,
      saveText: l10n.commonConfirm,
    );
    if (!mounted || picked == null) return;
    setState(() {
      draft.ticketValidFrom = picked.start;
      draft.ticketValidUntil = picked.end;
    });
  }

  Widget _placePicker(TextEditingController controller) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Set<String> names = <String>{
      ..._repo.places.map((TripPlace place) => place.name.trim()),
      ..._drafts
          .where(
            (_ActivityDraft draft) =>
                TripPlace.supportsActivityType(draft.type),
          )
          .map((_ActivityDraft draft) => draft.title.text.trim()),
    }..remove('');
    return PopupMenuButton<String>(
      tooltip: l10n.routeSelectSavedPlace,
      icon: const Icon(Icons.place_outlined),
      itemBuilder: (BuildContext context) => names
          .map(
            (String name) =>
                PopupMenuItem<String>(value: name, child: Text(name)),
          )
          .toList(),
      onSelected: (String place) => setState(() => controller.text = place),
    );
  }

  Future<void> _pickPlaceFromMap(_ActivityDraft draft) async {
    final PetalMapPlace? selected = await Navigator.of(context)
        .push<PetalMapPlace>(
          MaterialPageRoute<PetalMapPlace>(
            builder: (_) =>
                PetalPlacePickerPage(initialQuery: draft.title.text.trim()),
          ),
        );
    if (!mounted || selected == null) return;
    setState(() {
      draft
        ..title.text = selected.name
        ..address.text = selected.address
        ..longitude = selected.longitude
        ..latitude = selected.latitude
        ..petalPoiId = selected.poiId;
    });
  }

  Widget _timeField({
    required TextEditingController controller,
    required String label,
    String? errorText,
  }) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.datetime,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 8,
        suffixIcon: IconButton(
          tooltip: l10n.routeChooseTime,
          icon: const Icon(Icons.schedule),
          onPressed: () => _pickTime(controller),
        ),
      ),
    );
  }

  Widget _transportDateField(_ActivityDraft draft, {required bool departure}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime date =
        (departure ? draft.departureDate : draft.arrivalDate) ?? _dayDate;
    final String label = departure
        ? l10n.routeDepartureDate
        : l10n.routeArrivalDate;
    return InkWell(
      key: ValueKey<String>(
        'transport-${departure ? 'departure' : 'arrival'}-date-${draft.id}',
      ),
      onTap: () => _pickTransportDate(draft, departure: departure),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: Tooltip(
            message: l10n.routeChooseDate,
            child: const Icon(Icons.calendar_today_outlined),
          ),
          errorText: !departure && draft.arrivalBeforeDeparture
              ? l10n.routeArrivalBeforeDeparture
              : null,
          errorMaxLines: 8,
        ),
        child: Text(MaterialLocalizations.of(context).formatCompactDate(date)),
      ),
    );
  }

  Widget _transportFieldPair(Widget departure, Widget arrival) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) {
      final double minimumWidth =
          176 * MediaQuery.textScalerOf(context).scale(14) / 14;
      if (constraints.maxWidth < minimumWidth * 2 + 12) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [departure, const SizedBox(height: 12), arrival],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: departure),
          const SizedBox(width: 12),
          Expanded(child: arrival),
        ],
      );
    },
  );

  Future<void> _pickTransportDate(
    _ActivityDraft draft, {
    required bool departure,
  }) async {
    final DateTime initial =
        (departure ? draft.departureDate : draft.arrivalDate) ?? _dayDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 100),
      lastDate: DateTime(initial.year + 100, 12, 31),
      helpText: departure
          ? AppLocalizations.of(context).routeDepartureDate
          : AppLocalizations.of(context).routeArrivalDate,
    );
    if (!mounted || picked == null) return;
    setState(() {
      if (departure) {
        draft.departureDate = picked.withoutTime();
      } else {
        draft.arrivalDate = picked.withoutTime();
      }
      draft.arrivalBeforeDeparture = false;
    });
  }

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
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (draft.type == ActivityType.transport) {
      final String route = [
        if (draft.fromLocation.text.isNotEmpty) draft.fromLocation.text,
        if (draft.toLocation.text.isNotEmpty) draft.toLocation.text,
      ].join(' → ');
      final String times = TransportScheduleService.format(
        _repo.tripById(widget.tripId)!,
        Activity(
          id: draft.id,
          title: draft.title.text,
          dayIndex: widget.dayIndex,
          departureTime: draft.departureTime.text,
          arrivalTime: draft.arrivalTime.text,
          departureDate: draft.departureDate,
          arrivalDate: draft.arrivalDate,
        ),
        locale: l10n.localeName,
      );
      return [
        if (route.isNotEmpty) route,
        if (draft.vehicleNumber.text.isNotEmpty) draft.vehicleNumber.text,
        if (times.isNotEmpty) times,
      ].join(' · ');
    }
    if (draft.type == ActivityType.hotel) {
      return [
        if (draft.address.text.isNotEmpty) draft.address.text,
        if (draft.checkInTime.text.isNotEmpty)
          l10n.routeCheckInSummary(draft.checkInTime.text),
        if (draft.checkOutTime.text.isNotEmpty)
          l10n.routeCheckOutSummary(draft.checkOutTime.text),
      ].join(' · ');
    }
    if (draft.type == ActivityType.location) {
      return [
        if (draft.locationTag != null)
          locationTagLabel(l10n, draft.locationTag),
        if (draft.time.text.isNotEmpty) draft.time.text,
      ].join(' · ');
    }
    if (draft.type == ActivityType.sightseeing) {
      return [
        if (draft.time.text.isNotEmpty) draft.time.text,
        if (_ticketSummary(draft).isNotEmpty) _ticketSummary(draft),
      ].join(' · ');
    }
    if (draft.type == ActivityType.food ||
        draft.type == ActivityType.shopping) {
      return [
        if (draft.address.text.isNotEmpty) draft.address.text,
        if (draft.time.text.isNotEmpty) draft.time.text,
      ].join(' · ');
    }
    return draft.time.text;
  }

  String _ticketSummary(_ActivityDraft draft) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final String price = draft.ticketPrice.text.trim();
    final String currency = draft.ticketCurrency.text.trim().isEmpty
        ? 'CNY'
        : draft.ticketCurrency.text.trim().toUpperCase();
    final DateTime? from = draft.ticketValidFrom;
    final DateTime? until = draft.ticketValidUntil;
    return [
      if (price.isNotEmpty) l10n.routeTicketPriceSummary(currency, price),
      if (from != null && until != null)
        l10n.routeValidityRangeSummary(
          dates.formatMediumDate(from),
          dates.formatMediumDate(until),
        )
      else if (from != null)
        l10n.routeValidityFromSummary(dates.formatMediumDate(from))
      else if (until != null)
        l10n.routeValidityUntilSummary(dates.formatMediumDate(until)),
      if (draft.ticketPhotoPaths.isNotEmpty)
        l10n.routeTicketPhotoCount(draft.ticketPhotoPaths.length),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations dates = MaterialLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip trip = repo.tripById(widget.tripId)!;
    if (_editingActivity) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.tripDetailEdit),
          actions: [
            if (_drafts.isNotEmpty)
              TextButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Text(l10n.commonSave),
              ),
          ],
        ),
        body: _drafts.isEmpty
            ? Center(child: Text(l10n.tripDetailMissingMessage))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: _fields(_drafts.single),
              ),
      );
    }
    final Map<String, Activity> linkedTransports = <String, Activity>{
      for (final Activity activity in TransportScheduleService.activitiesForDay(
        trip,
        widget.dayIndex,
      ))
        if (activity.dayIndex != widget.dayIndex) activity.id: activity,
    };
    final Map<String, _ActivityDraft> draftsById = <String, _ActivityDraft>{
      for (final _ActivityDraft draft in _drafts) draft.id: draft,
    };
    final Set<String> availableIds = <String>{
      ...linkedTransports.keys,
      ...draftsById.keys,
    };
    _activityOrder = <String>[
      for (final String id in _activityOrder)
        if (availableIds.contains(id)) id,
      for (final String id in availableIds)
        if (!_activityOrder.contains(id)) id,
    ];
    final DateTime date = trip.startDate.add(Duration(days: widget.dayIndex));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routeDayTitle(widget.dayIndex + 1)),
        actions: [
          TextButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check),
            label: Text(l10n.commonSave),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(
            '${trip.destination} · ${dates.formatMediumDate(date)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            l10n.routeEditorDescription,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(l10n.routeAddAttraction),
                onPressed: () => _addStop(ActivityType.sightseeing),
              ),
              ActionChip(
                avatar: const Icon(Icons.place_outlined, size: 18),
                label: Text(l10n.routeAddLocation),
                onPressed: () => _addStop(ActivityType.location),
              ),
              ActionChip(
                avatar: const Icon(Icons.link, size: 18),
                label: Text(l10n.routeReusePlace),
                onPressed: _repo.places.isEmpty ? null : _addExistingPlace,
              ),
              ActionChip(
                avatar: const Icon(Icons.directions_transit_outlined, size: 18),
                label: Text(l10n.routeAddTransport),
                onPressed: () => _addStop(ActivityType.transport),
              ),
              ActionChip(
                avatar: const Icon(Icons.hotel_outlined, size: 18),
                label: Text(l10n.routeAddAccommodation),
                onPressed: () => _addStop(ActivityType.hotel),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_activityOrder.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text(l10n.routeEmptyDay)),
            ),
          if (_activityOrder.isNotEmpty)
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _activityOrder.length,
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final String id = _activityOrder.removeAt(oldIndex);
                  _activityOrder.insert(newIndex, id);
                });
              },
              itemBuilder: (BuildContext context, int index) {
                final String id = _activityOrder[index];
                final _ActivityDraft? draft = draftsById[id];
                if (draft == null) {
                  final Activity activity = linkedTransports[id]!;
                  return Card(
                    key: ValueKey<String>('route-item-$id'),
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      key: ValueKey<String>(
                        'linked-transport-${widget.dayIndex}-$id',
                      ),
                      leading: ReorderableDragStartListener(
                        key: ValueKey<String>(
                          'route-drag-${widget.dayIndex}-$id',
                        ),
                        index: index,
                        child: const Icon(Icons.drag_handle),
                      ),
                      title: Text(activity.title),
                      subtitle: Text(
                        TransportScheduleService.formatForDay(
                          trip,
                          activity,
                          widget.dayIndex,
                          l10n: l10n,
                        ),
                      ),
                      trailing: IconButton(
                        key: ValueKey<String>(
                          'linked-transport-edit-${widget.dayIndex}-$id',
                        ),
                        tooltip: l10n.tripDetailEditDayRoute,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DailyRouteEditPage(
                                tripId: trip.id,
                                dayIndex: activity.dayIndex,
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                    ),
                  );
                }
                return Card(
                  key: ValueKey<String>('route-item-$id'),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    children: [
                      ListTile(
                        key: ValueKey<String>(
                          'route-stop-${widget.dayIndex}-$id',
                        ),
                        leading: ReorderableDragStartListener(
                          key: ValueKey<String>(
                            'route-drag-${widget.dayIndex}-$id',
                          ),
                          index: index,
                          child: const Icon(Icons.drag_handle),
                        ),
                        title: Text(
                          '${activityTypeLabel(l10n, draft.type)} ${index + 1} · '
                          '${draft.title.text.isEmpty ? l10n.commonUnnamed : draft.title.text}',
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
                              Tooltip(
                                message: l10n.routeReferencedPlace,
                                child: Icon(Icons.link, size: 18),
                              ),
                            IconButton(
                              tooltip: l10n.routeDeleteStop,
                              onPressed: () => setState(() {
                                _drafts.remove(draft);
                                _activityOrder.remove(id);
                                draft.dispose();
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
    this.longitude,
    this.latitude,
    this.petalPoiId,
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
    this.departureDate,
    this.arrivalDate,
    required String address,
    required String checkInTime,
    required String checkOutTime,
    this.reservationRequired = false,
    int reservationAdvanceDays = 0,
    this.expanded = false,
    required this.done,
  }) : title = TextEditingController(text: title),
       time = TextEditingController(text: time),
       ticketPrice = TextEditingController(text: ticketPrice),
       ticketCurrency = TextEditingController(text: ticketCurrency),
       reservationAdvanceDays = TextEditingController(
         text: reservationAdvanceDays > 0
             ? reservationAdvanceDays.toString()
             : '',
       ),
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
      locationTag: locationTagValue(
        place == null ? activity.locationTag : place.locationTag,
      ),
      ticketPrice: ticketInfo?.price?.toString() ?? '',
      ticketCurrency: ticketInfo?.currency ?? 'CNY',
      ticketValidFrom: ticketInfo?.validFrom,
      ticketValidUntil: ticketInfo?.validUntil,
      longitude: place?.longitude,
      latitude: place?.latitude,
      petalPoiId: place?.petalPoiId,
      reservationRequired: ticketInfo?.reservationRequired ?? false,
      reservationAdvanceDays: ticketInfo?.reservationRequired == true
          ? ticketInfo!.reservationAdvanceDays
          : 0,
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
      departureDate: activity.departureDate,
      arrivalDate: activity.arrivalDate,
      address: place == null ? activity.address ?? '' : place.address ?? '',
      checkInTime: activity.checkInTime ?? '',
      checkOutTime: activity.checkOutTime ?? '',
      done: activity.done,
    );
  }

  factory _ActivityDraft.fromPlace(TripPlace place, {required String id}) =>
      _ActivityDraft(
        id: id,
        placeId: place.id,
        type: place.type,
        title: place.name,
        time: '',
        locationTag: locationTagValue(place.locationTag),
        ticketPrice: place.ticketInfo?.price?.toString() ?? '',
        ticketCurrency: place.ticketInfo?.currency ?? 'CNY',
        ticketValidFrom: place.ticketInfo?.validFrom,
        ticketValidUntil: place.ticketInfo?.validUntil,
        longitude: place.longitude,
        latitude: place.latitude,
        petalPoiId: place.petalPoiId,
        reservationRequired: place.ticketInfo?.reservationRequired ?? false,
        reservationAdvanceDays: place.ticketInfo?.reservationRequired == true
            ? place.ticketInfo!.reservationAdvanceDays
            : 0,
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

  factory _ActivityDraft.empty(ActivityType type, {required String id}) =>
      _ActivityDraft(
        id: id,
        placeId: null,
        type: type,
        title: '',
        time: '',
        locationTag: null,
        ticketPrice: '',
        ticketCurrency: 'CNY',
        ticketValidFrom: null,
        ticketValidUntil: null,
        longitude: null,
        latitude: null,
        petalPoiId: null,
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
  double? longitude;
  double? latitude;
  String? petalPoiId;
  bool reservationRequired;
  final TextEditingController reservationAdvanceDays;
  final String legacyRedemptionCode;
  final String legacyAttachmentUri;
  final List<String> ticketPhotoPaths;
  bool ticketPriceError = false;
  bool reservationAdvanceDaysError = false;
  final TextEditingController description;
  final TextEditingController note;
  final TextEditingController transitMode;
  final TextEditingController transitNote;
  final TextEditingController fromLocation;
  final TextEditingController toLocation;
  final TextEditingController vehicleNumber;
  final TextEditingController departureTime;
  final TextEditingController arrivalTime;
  DateTime? departureDate;
  DateTime? arrivalDate;
  bool departureTimeError = false;
  bool arrivalTimeError = false;
  bool arrivalBeforeDeparture = false;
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
        reservationRequired ||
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
      locationTag: locationTagValue(locationTag),
      description: description.text,
      note: note.text,
      transitMode: transitMode.text,
      transitNote: transitNote.text,
      fromLocation: fromLocation.text,
      toLocation: toLocation.text,
      vehicleNumber: vehicleNumber.text,
      departureTime: departureTime.text,
      arrivalTime: arrivalTime.text,
      departureDate: departureDate,
      arrivalDate: arrivalDate,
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
              reservationRequired: reservationRequired,
              reservationAdvanceDays: reservationRequired
                  ? int.tryParse(reservationAdvanceDays.text.trim()) ?? 0
                  : 0,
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
    reservationAdvanceDays.dispose();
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
