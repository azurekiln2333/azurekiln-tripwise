import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../models/models.dart';
import '../services/petal_map_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/common.dart';
import '../widgets/place_location_map.dart';
import 'petal_place_picker_page.dart';
import 'trip_activity_detail_page.dart';

class TripAttractionsTab extends StatelessWidget {
  const TripAttractionsTab({required this.tripId, super.key});

  final String tripId;

  Future<PetalMapPlace?> _pickFromMap(
    BuildContext context, {
    required String query,
  }) => Navigator.of(context).push<PetalMapPlace>(
    MaterialPageRoute<PetalMapPlace>(
      builder: (_) => PetalPlacePickerPage(initialQuery: query),
    ),
  );

  Future<void> _addFromMap(BuildContext context, Trip trip) async {
    final PetalMapPlace? selected = await _pickFromMap(
      context,
      query: trip.destination,
    );
    if (!context.mounted || selected == null) return;
    final AppRepository repo = AppScope.of(context);
    final String poiId = selected.poiId.trim();
    if (poiId.isNotEmpty) {
      for (final TripPlace existing in repo.places) {
        if (existing.type != ActivityType.sightseeing ||
            existing.petalPoiId != poiId ||
            trip.attractionPlaceIds.contains(existing.id)) {
          continue;
        }
        final AppLocalizations l10n = AppLocalizations.of(context);
        final bool reuse = await confirmDialog(
          context,
          title: l10n.tripAttractionsReuseTitle,
          content: l10n.tripAttractionsReuseMessage(existing.name),
          confirmLabel: l10n.routeReusePlace,
        );
        if (!context.mounted || !reuse) return;
        break;
      }
    }
    repo.addTripAttraction(
      tripId,
      name: selected.name,
      address: selected.address,
      coordinates: TripPlaceCoordinates(
        longitude: selected.longitude,
        latitude: selected.latitude,
        petalPoiId: selected.poiId,
      ),
    );
  }

  Future<void> _editAttraction(BuildContext context, {TripPlace? place}) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    String name = place?.name ?? '';
    String address = place?.address ?? '';
    TripPlaceCoordinates? coordinates;
    int pickerRevision = 0;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final ({String name, String? address, TripPlaceCoordinates? coordinates})?
    result =
        await showDialog<
          ({String name, String? address, TripPlaceCoordinates? coordinates})
        >(
          context: context,
          builder: (BuildContext dialogContext) => StatefulBuilder(
            builder: (BuildContext dialogContext, StateSetter setDialogState) =>
                AlertDialog(
                  title: Text(
                    place == null
                        ? l10n.routeAddAttraction
                        : l10n.tripAttractionsEdit,
                  ),
                  content: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final PetalMapPlace? selected =
                                  await _pickFromMap(
                                    dialogContext,
                                    query: name.isEmpty ? '' : name,
                                  );
                              if (!dialogContext.mounted || selected == null) {
                                return;
                              }
                              setDialogState(() {
                                name = selected.name;
                                address = selected.address;
                                coordinates = TripPlaceCoordinates(
                                  longitude: selected.longitude,
                                  latitude: selected.latitude,
                                  petalPoiId: selected.poiId,
                                );
                                pickerRevision++;
                              });
                            },
                            icon: const Icon(Icons.map_outlined),
                            label: Text(l10n.mapPickPlaceTitle),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: ValueKey<String>(
                              'attraction-name-$pickerRevision',
                            ),
                            initialValue: name,
                            autofocus: true,
                            decoration: InputDecoration(
                              labelText: l10n.tripAttractionsName,
                            ),
                            onChanged: (String value) => name = value,
                            validator: (String? value) =>
                                value == null || value.trim().isEmpty
                                ? l10n.tripAttractionsNameRequired
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            key: ValueKey<String>(
                              'attraction-address-$pickerRevision',
                            ),
                            initialValue: address,
                            decoration: InputDecoration(
                              labelText: l10n.routeAddressOptional,
                            ),
                            onChanged: (String value) => address = value,
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                    FilledButton(
                      onPressed: () {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.of(dialogContext).pop((
                          name: name.trim(),
                          address: address.trim().isEmpty
                              ? null
                              : address.trim(),
                          coordinates: coordinates,
                        ));
                      },
                      child: Text(l10n.commonSave),
                    ),
                  ],
                ),
          ),
        );
    if (result == null || !context.mounted) return;
    final AppRepository repo = AppScope.of(context);
    if (place == null) {
      repo.addTripAttraction(
        tripId,
        name: result.name,
        address: result.address,
        coordinates: result.coordinates,
      );
    } else {
      repo.updateTripAttraction(
        tripId,
        place.id,
        name: result.name,
        address: result.address,
        coordinates: result.coordinates,
      );
    }
  }

  Future<void> _removeAttraction(BuildContext context, TripPlace place) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await confirmDialog(
      context,
      title: l10n.tripAttractionsRemove,
      content: l10n.tripAttractionsRemoveConfirm(place.name),
    );
    if (confirmed && context.mounted) {
      AppScope.of(context).removeTripAttraction(tripId, place.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(tripId);
    if (trip == null) {
      return EmptyState(
        icon: Icons.explore_off_outlined,
        title: l10n.tripDetailMissingTitle,
        message: l10n.tripDetailMissingMessage,
      );
    }

    final List<(int, Activity)> scheduled = trip.activities.indexed.toList()
      ..sort((a, b) {
        final int byDay = a.$2.dayIndex.compareTo(b.$2.dayIndex);
        return byDay == 0 ? a.$1.compareTo(b.$1) : byDay;
      });
    final Map<String, List<Activity>> visitsByPlace =
        <String, List<Activity>>{};
    for (final (_, Activity activity) in scheduled) {
      final TripPlace? place = repo.placeFor(activity);
      if ((place?.type ?? activity.type) != ActivityType.sightseeing) continue;
      final String identity = activity.placeId == null
          ? 'activity:${activity.id}'
          : 'place:${activity.placeId}';
      visitsByPlace.putIfAbsent(identity, () => <Activity>[]).add(activity);
    }
    for (final String placeId in trip.attractionPlaceIds) {
      if (repo.placeById(placeId)?.type == ActivityType.sightseeing) {
        visitsByPlace.putIfAbsent('place:$placeId', () => <Activity>[]);
      }
    }
    final List<MapEntry<String, List<Activity>>> attractions = visitsByPlace
        .entries
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => _editAttraction(context),
                icon: const Icon(Icons.edit_outlined),
                label: Text(l10n.tripAttractionsAddManually),
              ),
              FilledButton.icon(
                onPressed: () => _addFromMap(context, trip),
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.routeAddAttraction),
              ),
            ],
          ),
        ),
        Expanded(
          child: attractions.isEmpty
              ? EmptyState(
                  icon: Icons.attractions_outlined,
                  title: l10n.tripAttractionsEmptyTitle,
                  message: l10n.tripAttractionsEmptyMessage,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: attractions.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (BuildContext context, int index) {
                    final MapEntry<String, List<Activity>> entry =
                        attractions[index];
                    final Activity? activity = entry.value.isEmpty
                        ? null
                        : entry.value.first;
                    final TripPlace? place = activity == null
                        ? repo.placeById(entry.key.substring('place:'.length))
                        : repo.placeFor(activity);
                    final String? address = place == null
                        ? activity?.address
                        : place.address;
                    final Set<int> visitDays = entry.value
                        .map((Activity visit) => visit.dayIndex)
                        .toSet();
                    return ListTile(
                      key: ValueKey<String>('attraction-${entry.key}'),
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      leading: const Icon(Icons.attractions_outlined),
                      title: Text(place?.name ?? activity!.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (address != null && address.trim().isNotEmpty)
                            Text(address),
                          if (activity == null)
                            Text(l10n.tripAttractionsUnscheduled),
                          for (final int dayIndex in visitDays)
                            Text(
                              l10n.tripDetailDayHeader(
                                dayIndex + 1,
                                MaterialLocalizations.of(
                                  context,
                                ).formatMediumDate(
                                  trip.startDate.add(Duration(days: dayIndex)),
                                ),
                              ),
                            ),
                        ],
                      ),
                      trailing: activity == null && place != null
                          ? IconButton(
                              tooltip: l10n.tripAttractionsRemove,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () =>
                                  _removeAttraction(context, place),
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: activity == null
                          ? place == null
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => _TripAttractionDetailPage(
                                        tripId: tripId,
                                        placeId: place.id,
                                        onEdit: (BuildContext detailContext) =>
                                            _editAttraction(
                                              detailContext,
                                              place: place,
                                            ),
                                      ),
                                    ),
                                  )
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => TripActivityDetailPage(
                                  tripId: tripId,
                                  activityId: activity.id,
                                ),
                              ),
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _TripAttractionDetailPage extends StatelessWidget {
  const _TripAttractionDetailPage({
    required this.tripId,
    required this.placeId,
    required this.onEdit,
  });

  final String tripId;
  final String placeId;
  final Future<void> Function(BuildContext) onEdit;

  Future<void> _schedule(BuildContext context, Trip trip) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: trip.startDate,
      firstDate: trip.startDate,
      lastDate: trip.endDate,
      helpText: l10n.tripAttractionsChooseDay,
    );
    if (!context.mounted || date == null) return;
    final int dayIndex = DateTime.utc(date.year, date.month, date.day)
        .difference(
          DateTime.utc(
            trip.startDate.year,
            trip.startDate.month,
            trip.startDate.day,
          ),
        )
        .inDays;
    final Activity? activity = AppScope.of(
      context,
    ).scheduleTripAttraction(tripId, placeId, dayIndex);
    if (activity == null || !context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) =>
            TripActivityDetailPage(tripId: tripId, activityId: activity.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(tripId);
    final TripPlace? place = repo.placeById(placeId);
    if (trip == null ||
        place == null ||
        !trip.attractionPlaceIds.contains(placeId)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.tripDetailMissingMessage)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.tripAttractionsEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => onEdit(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (place.address?.trim().isNotEmpty == true) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(place.address!),
            ),
            const SizedBox(height: 12),
          ],
          PlaceLocationMap(
            name: place.name,
            place: place,
            keyPrefix: 'attraction-map',
            onPlaceSelected: (PetalMapPlace selected) =>
                repo.updateTripAttraction(
                  tripId,
                  placeId,
                  name: selected.name,
                  address: selected.address,
                  coordinates: TripPlaceCoordinates(
                    longitude: selected.longitude,
                    latitude: selected.latitude,
                    petalPoiId: selected.poiId,
                  ),
                ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey<String>('attraction-schedule'),
            onPressed: () => _schedule(context, trip),
            icon: const Icon(Icons.event_available_outlined),
            label: Text(l10n.tripAttractionsSchedule),
          ),
        ],
      ),
    );
  }
}
