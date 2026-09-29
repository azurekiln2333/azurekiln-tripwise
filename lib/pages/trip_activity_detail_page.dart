import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../l10n/app_labels.dart' as app_labels;
import '../models/models.dart';
import '../services/local_media_service.dart';
import '../services/petal_map_service.dart';
import '../services/transport_schedule_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/petal_map_view.dart';
import 'daily_route_edit_page.dart';
import 'petal_place_picker_page.dart';

class TripActivityDetailPage extends StatelessWidget {
  const TripActivityDetailPage({
    required this.tripId,
    required this.activityId,
    super.key,
  });

  final String tripId;
  final String activityId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Trip? trip = AppScope.of(context).tripById(tripId);
    Activity? activity;
    if (trip != null) {
      for (final Activity item in trip.activities) {
        if (item.id == activityId) {
          activity = item;
          break;
        }
      }
    }
    if (trip == null || activity == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.tripDetailMissingMessage)),
      );
    }

    final TripPlace? place = AppScope.of(context).placeFor(activity);
    final ActivityType type = place?.type ?? activity.type;
    final TicketInfo? ticketInfo = place?.ticketInfo ?? activity.ticketInfo;
    final DateTime day = trip.startDate.add(Duration(days: activity.dayIndex));
    final String title = place?.name ?? activity.title;
    final String departure = TransportScheduleService.endpoint(
      trip,
      activity,
      departure: true,
      locale: l10n.localeName,
    );
    final String arrival = TransportScheduleService.endpoint(
      trip,
      activity,
      departure: false,
      locale: l10n.localeName,
    );
    final String? description = _nonEmpty(
      place?.description ?? activity.description,
    );
    final String? address = _nonEmpty(place?.address ?? activity.address);
    final String? locationTag = _nonEmpty(
      place?.locationTag ?? activity.locationTag,
    );
    final bool hasTicketDetails =
        ticketInfo != null &&
        (ticketInfo.price != null ||
            ticketInfo.validFrom != null ||
            ticketInfo.validUntil != null ||
            ticketInfo.reservationRequired ||
            ticketInfo.photoPaths.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (TripPlace.supportsActivityType(type))
            IconButton(
              key: const ValueKey<String>('activity-edit-details'),
              tooltip: l10n.tripDetailEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DailyRouteEditPage(
                    tripId: tripId,
                    dayIndex: activity!.dayIndex,
                    activityId: activityId,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: Icon(_activityIcon(type), size: 18),
                label: Text(app_labels.activityTypeLabel(l10n, type)),
              ),
              Chip(
                avatar: const Icon(Icons.event_outlined, size: 18),
                label: Text(
                  l10n.tripDetailDayHeader(
                    activity.dayIndex + 1,
                    MaterialLocalizations.of(context).formatMediumDate(day),
                  ),
                ),
              ),
            ],
          ),
          if (TripPlace.supportsActivityType(type)) ...[
            const SizedBox(height: 16),
            _ActivityLocationMap(
              tripId: tripId,
              activityId: activityId,
              name: title,
              place: place,
            ),
          ],
          if (_nonEmpty(activity.time) != null &&
              (type != ActivityType.transport ||
                  (departure.isEmpty && arrival.isEmpty)))
            _DetailRow(icon: Icons.schedule_outlined, text: activity.time!),
          if (description != null) ...[
            const SizedBox(height: 12),
            Text(description, style: Theme.of(context).textTheme.bodyLarge),
          ],
          if (address != null)
            _DetailRow(icon: Icons.location_on_outlined, text: address),
          if (locationTag != null)
            _DetailRow(
              icon: Icons.local_offer_outlined,
              text: app_labels.locationTagLabel(l10n, locationTag),
            ),
          if (type == ActivityType.hotel) ...[
            if (_nonEmpty(activity.checkInTime) != null)
              _DetailRow(
                icon: Icons.login_outlined,
                text: l10n.routeCheckInSummary(activity.checkInTime!),
              ),
            if (_nonEmpty(activity.checkOutTime) != null)
              _DetailRow(
                icon: Icons.logout_outlined,
                text: l10n.routeCheckOutSummary(activity.checkOutTime!),
              ),
          ],
          if (type == ActivityType.transport) ...[
            for (final String value in <String>[
              if (_nonEmpty(activity.fromLocation) != null &&
                  _nonEmpty(activity.toLocation) != null)
                '${activity.fromLocation} → ${activity.toLocation}',
              if (_nonEmpty(activity.vehicleNumber) != null)
                activity.vehicleNumber!,
              if (departure.isNotEmpty) l10n.tripDetailDepartureTime(departure),
              if (arrival.isNotEmpty) l10n.tripDetailArrivalTime(arrival),
              if (_nonEmpty(activity.transitMode) != null)
                activity.transitMode!,
              if (_nonEmpty(activity.transitNote) != null)
                activity.transitNote!,
            ])
              _DetailRow(icon: Icons.directions_transit_outlined, text: value),
          ],
          if (_nonEmpty(activity.note) != null)
            _DetailRow(icon: Icons.notes_outlined, text: activity.note!),
          if (type == ActivityType.sightseeing &&
              ticketInfo != null &&
              hasTicketDetails) ...[
            const SizedBox(height: 20),
            Text(
              l10n.routeTicketInfoSection,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            if (ticketInfo.price != null)
              _DetailRow(
                icon: Icons.payments_outlined,
                text: l10n.tripDetailTicketPrice(
                  '${ticketInfo.currency} ${ticketInfo.price!.toStringAsFixed(2)}',
                ),
              ),
            if (ticketInfo.validFrom != null || ticketInfo.validUntil != null)
              _DetailRow(
                icon: Icons.event_available_outlined,
                text: l10n.tripDetailTicketValidity(
                  ticketInfo.validFrom == null
                      ? l10n.tripDetailUnlimited
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(ticketInfo.validFrom!),
                  ticketInfo.validUntil == null
                      ? l10n.tripDetailUnlimited
                      : MaterialLocalizations.of(
                          context,
                        ).formatMediumDate(ticketInfo.validUntil!),
                ),
              ),
            if (ticketInfo.reservationRequired)
              _DetailRow(
                icon: Icons.event_note_outlined,
                text:
                    '${l10n.routeReservationRequired} · '
                    '${l10n.tripReservationsAdvanceNotice(ticketInfo.reservationAdvanceDays)}',
              ),
            if (ticketInfo.photoPaths.isNotEmpty) ...[
              _DetailRow(
                icon: Icons.photo_library_outlined,
                text: l10n.routeTicketPhotoCount(ticketInfo.photoPaths.length),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final String path in ticketInfo.photoPaths)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _TicketPhoto(path: path),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String? _nonEmpty(String? value) {
    final String trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  IconData _activityIcon(ActivityType type) => switch (type) {
    ActivityType.sightseeing => Icons.attractions_outlined,
    ActivityType.transport => Icons.directions_transit_outlined,
    ActivityType.food => Icons.restaurant_outlined,
    ActivityType.hotel => Icons.hotel_outlined,
    ActivityType.shopping => Icons.shopping_bag_outlined,
    ActivityType.free => Icons.self_improvement_outlined,
    ActivityType.location => Icons.place_outlined,
  };
}

class _ActivityLocationMap extends StatefulWidget {
  const _ActivityLocationMap({
    required this.tripId,
    required this.activityId,
    required this.name,
    required this.place,
  });

  final String tripId;
  final String activityId;
  final String name;
  final TripPlace? place;

  @override
  State<_ActivityLocationMap> createState() => _ActivityLocationMapState();
}

class _ActivityLocationMapState extends State<_ActivityLocationMap> {
  String? _errorCode;
  int _mapRevision = 0;

  String get _mapIdentity =>
      '${widget.place?.id}:${widget.place?.longitude}:${widget.place?.latitude}:$_mapRevision';

  Future<void> _pickLocation() async {
    final AppRepository repo = AppScope.of(context);
    final PetalMapPlace? selected = await Navigator.of(context)
        .push<PetalMapPlace>(
          MaterialPageRoute<PetalMapPlace>(
            builder: (_) => PetalPlacePickerPage(initialQuery: widget.name),
          ),
        );
    if (selected == null || !mounted) return;
    final bool updated = repo.updateActivityPlaceCoordinates(
      widget.tripId,
      widget.activityId,
      TripPlaceCoordinates(
        longitude: selected.longitude,
        latitude: selected.latitude,
        petalPoiId: selected.poiId,
      ),
    );
    if (!updated) return;
    setState(() {
      _errorCode = null;
      _mapRevision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TripPlace? place = widget.place;
    final bool located = place?.hasCoordinates == true;
    final String mapIdentity = _mapIdentity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.tripActivityMapTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (located)
              IconButton(
                key: const ValueKey<String>('activity-map-choose-location'),
                tooltip: l10n.tripActivityMapChooseLocation,
                onPressed: _pickLocation,
                icon: const Icon(Icons.edit_location_alt_outlined),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (!located) ...[
          Text(
            l10n.tripActivityMapMissingCoordinates,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            key: const ValueKey<String>('activity-map-choose-location'),
            onPressed: _pickLocation,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: Text(l10n.tripActivityMapChooseLocation),
          ),
        ] else
          SizedBox(
            key: const ValueKey<String>('activity-map-region'),
            height: 280,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PetalMapView(
                  key: ValueKey<String>(mapIdentity),
                  markers: <PetalMapMarker>[
                    PetalMapMarker(
                      id: place!.id,
                      name: place.name,
                      address: place.address ?? '',
                      longitude: place.longitude!,
                      latitude: place.latitude!,
                    ),
                  ],
                  initialCenter: PetalMapCoordinate(
                    longitude: place.longitude!,
                    latitude: place.latitude!,
                  ),
                  selectedMarkerId: place.id,
                  onMapError: (String code) {
                    if (!mounted ||
                        mapIdentity != _mapIdentity ||
                        _errorCode == code) {
                      return;
                    }
                    setState(() => _errorCode = code);
                  },
                  onMapReady: () {
                    if (!mounted ||
                        mapIdentity != _mapIdentity ||
                        _errorCode == null) {
                      return;
                    }
                    setState(() => _errorCode = null);
                  },
                ),
                if (_errorCode != null)
                  ColoredBox(
                    color: Theme.of(context).colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.map_outlined),
                              const SizedBox(height: 8),
                              Text(
                                app_labels.petalMapErrorLabel(
                                  l10n,
                                  _errorCode!,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                key: const ValueKey<String>(
                                  'activity-map-retry',
                                ),
                                onPressed: () => setState(() {
                                  _errorCode = null;
                                  _mapRevision++;
                                }),
                                icon: const Icon(Icons.refresh),
                                label: Text(l10n.tripActivityMapRetry),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _TicketPhoto extends StatelessWidget {
  const _TicketPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 128,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: FutureBuilder<Uint8List?>(
        future: LocalMediaService.instance.readImage(path),
        builder: (BuildContext context, AsyncSnapshot<Uint8List?> snapshot) {
          if (snapshot.data == null) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined),
            );
          }
          return Image.memory(snapshot.data!, fit: BoxFit.cover);
        },
      ),
    ),
  );
}
