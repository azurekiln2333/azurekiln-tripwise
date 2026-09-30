import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../l10n/app_labels.dart' as app_labels;
import '../models/models.dart';
import '../pages/petal_place_picker_page.dart';
import '../services/petal_map_service.dart';
import 'petal_map_view.dart';

class PlaceLocationMap extends StatefulWidget {
  const PlaceLocationMap({
    required this.name,
    required this.place,
    required this.onPlaceSelected,
    this.keyPrefix = 'activity-map',
    super.key,
  });

  final String name;
  final TripPlace? place;
  final bool Function(PetalMapPlace) onPlaceSelected;
  final String keyPrefix;

  @override
  State<PlaceLocationMap> createState() => _PlaceLocationMapState();
}

class _PlaceLocationMapState extends State<PlaceLocationMap> {
  String? _errorCode;
  int _mapRevision = 0;

  String get _mapIdentity =>
      '${widget.place?.id}:${widget.place?.longitude}:${widget.place?.latitude}:$_mapRevision';

  Future<void> _pickLocation() async {
    final PetalMapPlace? selected = await Navigator.of(context)
        .push<PetalMapPlace>(
          MaterialPageRoute<PetalMapPlace>(
            builder: (_) => PetalPlacePickerPage(initialQuery: widget.name),
          ),
        );
    if (selected == null || !mounted || !widget.onPlaceSelected(selected)) {
      return;
    }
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
                key: ValueKey<String>('${widget.keyPrefix}-choose-location'),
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
            key: ValueKey<String>('${widget.keyPrefix}-choose-location'),
            onPressed: _pickLocation,
            icon: const Icon(Icons.add_location_alt_outlined),
            label: Text(l10n.tripActivityMapChooseLocation),
          ),
        ] else
          SizedBox(
            key: ValueKey<String>('${widget.keyPrefix}-region'),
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
                                key: ValueKey<String>(
                                  '${widget.keyPrefix}-retry',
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
