import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../l10n/app_labels.dart' as app_labels;
import '../models/models.dart';
import '../services/petal_map_service.dart';
import 'petal_map_view.dart';

class PetalPlacesMapPanel extends StatefulWidget {
  const PetalPlacesMapPanel({
    this.initialQuery = '',
    this.destinations = const <Destination>[],
    this.initialDestinationId,
    this.nearbyOnOpen = false,
    this.onPlaceSelected,
    super.key,
  });

  final String initialQuery;
  final List<Destination> destinations;
  final String? initialDestinationId;
  final bool nearbyOnOpen;
  final ValueChanged<PetalMapPlace>? onPlaceSelected;

  @override
  State<PetalPlacesMapPanel> createState() => _PetalPlacesMapPanelState();
}

class _PetalPlacesMapPanelState extends State<PetalPlacesMapPanel> {
  final PetalMapService _service = PetalMapService();
  late final TextEditingController _queryController;
  List<PetalMapPlace> _places = <PetalMapPlace>[];
  String? _selectedPlaceId;
  String? _selectedDestinationId;
  String? _errorCode;
  String? _mapErrorCode;
  PetalMapCoordinate? _mapCenter;
  bool _searching = false;
  bool _hasSearched = false;
  int _searchVersion = 0;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery);
    _selectedDestinationId =
        widget.destinations.any(
          (Destination destination) =>
              destination.id == widget.initialDestinationId,
        )
        ? widget.initialDestinationId
        : widget.destinations.isEmpty
        ? null
        : widget.destinations.first.id;
    if (widget.nearbyOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadNearby());
    } else if (widget.initialQuery.trim().isNotEmpty ||
        _selectedDestinationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final String keyword = _queryController.text.trim();
    if (keyword.isEmpty) {
      if (widget.nearbyOnOpen) {
        await _loadNearby();
        return;
      }
      final Destination? destination = _selectedDestination;
      if (destination != null && destination.highlights.isNotEmpty) {
        await _searchFeaturedAttractions(destination);
        return;
      }
      _searchVersion++;
      setState(() {
        _places = <PetalMapPlace>[];
        _selectedPlaceId = null;
        _errorCode = null;
        _hasSearched = false;
      });
      return;
    }
    final int version = ++_searchVersion;
    setState(() {
      _searching = true;
      _errorCode = null;
    });
    try {
      final List<PetalMapPlace> places = await _service.searchPlaces(
        keyword: keyword,
        city: _selectedDestination?.name,
      );
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _places = places;
        _selectedPlaceId = null;
        _mapCenter = null;
        _hasSearched = true;
      });
    } on PetalMapException catch (error) {
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _places = <PetalMapPlace>[];
        _selectedPlaceId = null;
        _errorCode = error.code;
        _hasSearched = true;
      });
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _loadNearby() async {
    final int version = ++_searchVersion;
    setState(() {
      _searching = true;
      _errorCode = null;
    });
    try {
      final PetalMapCoordinate center = await _service.currentLocation();
      if (!mounted || version != _searchVersion) return;
      setState(() => _mapCenter = center);
      final List<PetalMapPlace> places = await _service.nearbyAttractions(
        center,
      );
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _places = places;
        _selectedPlaceId = null;
        _hasSearched = true;
      });
    } on PetalMapException catch (error) {
      if (!mounted || version != _searchVersion) return;
      setState(() {
        _places = <PetalMapPlace>[];
        _selectedPlaceId = null;
        _errorCode = error.code;
        _hasSearched = true;
      });
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _searching = false);
      }
    }
  }

  Future<void> _searchFeaturedAttractions(Destination destination) async {
    final int version = ++_searchVersion;
    setState(() {
      _searching = true;
      _errorCode = null;
    });
    try {
      final List<(List<PetalMapPlace>, String?)> results = await Future.wait(
        destination.highlights
            .take(6)
            .map((String name) => _searchHighlight(destination.name, name)),
      );
      if (!mounted || version != _searchVersion) return;
      final Map<String, PetalMapPlace> uniquePlaces = <String, PetalMapPlace>{};
      String? errorCode;
      for (final (List<PetalMapPlace>, String?) result in results) {
        if (result.$1.isNotEmpty) {
          final PetalMapPlace place = result.$1.first;
          uniquePlaces.putIfAbsent(place.id, () => place);
        } else {
          errorCode ??= result.$2;
        }
      }
      setState(() {
        _places = uniquePlaces.values.toList();
        _selectedPlaceId = null;
        _errorCode = errorCode;
        _hasSearched = true;
      });
    } finally {
      if (mounted && version == _searchVersion) {
        setState(() => _searching = false);
      }
    }
  }

  Future<(List<PetalMapPlace>, String?)> _searchHighlight(
    String city,
    String name,
  ) async {
    try {
      return (await _service.searchPlaces(keyword: name, city: city), null);
    } on PetalMapException catch (error) {
      return (<PetalMapPlace>[], error.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PetalMapPlace? selectedPlace = _placeById(_selectedPlaceId);
    final PetalMapPlace? centerPlace =
        selectedPlace ?? (_places.isEmpty ? null : _places.first);
    final String? visibleErrorCode = _errorCode ?? _mapErrorCode;
    return Column(
      children: [
        if (!widget.nearbyOnOpen && widget.destinations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedDestinationId,
              decoration: InputDecoration(
                labelText: l10n.mapDestinationLabel,
                prefixIcon: const Icon(Icons.location_city_outlined),
              ),
              items: widget.destinations
                  .map(
                    (Destination destination) => DropdownMenuItem<String>(
                      value: destination.id,
                      child: Text(destination.name),
                    ),
                  )
                  .toList(),
              onChanged: (String? destinationId) {
                if (destinationId == null ||
                    destinationId == _selectedDestinationId) {
                  return;
                }
                setState(() {
                  _selectedDestinationId = destinationId;
                  _queryController.clear();
                });
                _search();
              },
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: TextField(
            controller: _queryController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: l10n.mapSearchHint,
              prefixIcon: widget.nearbyOnOpen
                  ? IconButton(
                      tooltip: l10n.mapLocateNearby,
                      onPressed: _searching ? null : _loadNearby,
                      icon: const Icon(Icons.my_location_outlined),
                    )
                  : const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: l10n.mapSearchButton,
                onPressed: _searching ? null : _search,
                icon: const Icon(Icons.arrow_forward),
              ),
            ),
          ),
        ),
        if (_searching) const LinearProgressIndicator(minHeight: 2),
        if (visibleErrorCode != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    visibleErrorCode == 'LOCATION_PERMISSION_DENIED'
                        ? l10n.mapLocationPermissionDenied
                        : visibleErrorCode == 'LOCATION_UNAVAILABLE'
                        ? l10n.mapLocationUnavailable
                        : app_labels.petalMapErrorLabel(l10n, visibleErrorCode),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          flex: 6,
          child: PetalMapView(
            markers: _places
                .map(
                  (PetalMapPlace place) => PetalMapMarker(
                    id: place.id,
                    name: place.name,
                    address: place.address,
                    longitude: place.longitude,
                    latitude: place.latitude,
                  ),
                )
                .toList(),
            initialCenter:
                _mapCenter ?? _centerForPlaces() ?? centerPlace?.coordinate,
            selectedMarkerId: _selectedPlaceId,
            onMarkerTap: (String id) => setState(() => _selectedPlaceId = id),
            onMapError: (String code) {
              if (_mapErrorCode == code || !mounted) return;
              setState(() => _mapErrorCode = code);
            },
            onMapReady: () {
              if (!mounted || _mapErrorCode == null) return;
              setState(() => _mapErrorCode = null);
            },
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              _queryController.text.trim().isEmpty
                  ? widget.nearbyOnOpen
                        ? l10n.mapNearbyAttractions
                        : l10n.mapFeaturedAttractions
                  : l10n.mapSearchResults,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: _places.isEmpty
              ? _emptySearchState(l10n)
              : ListView.builder(
                  itemCount: _places.length,
                  itemBuilder: (BuildContext context, int index) {
                    final PetalMapPlace place = _places[index];
                    final bool selected = place.id == _selectedPlaceId;
                    return ListTile(
                      dense: true,
                      selected: selected,
                      leading: const Icon(Icons.place_outlined),
                      title: Text(place.name),
                      subtitle: place.address.isEmpty
                          ? null
                          : Text(
                              place.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                      trailing: widget.onPlaceSelected == null
                          ? null
                          : const Icon(Icons.arrow_forward),
                      onTap: () {
                        setState(() => _selectedPlaceId = place.id);
                        widget.onPlaceSelected?.call(place);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _emptySearchState(AppLocalizations l10n) {
    final bool hasQuery =
        _queryController.text.trim().isNotEmpty || _hasSearched;
    final String title = hasQuery
        ? l10n.mapSearchEmptyTitle
        : l10n.mapSearchPromptTitle;
    final String message = hasQuery
        ? l10n.mapSearchEmptyMessage
        : l10n.mapSearchPromptMessage;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.place_outlined, size: 28),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  PetalMapPlace? _placeById(String? id) {
    if (id == null) return null;
    for (final PetalMapPlace place in _places) {
      if (place.id == id) return place;
    }
    return null;
  }

  Destination? get _selectedDestination {
    final String? id = _selectedDestinationId;
    if (id == null) return null;
    for (final Destination destination in widget.destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  PetalMapCoordinate? _centerForPlaces() {
    if (_places.isEmpty) return null;
    double longitude = 0;
    double latitude = 0;
    for (final PetalMapPlace place in _places) {
      longitude += place.longitude;
      latitude += place.latitude;
    }
    return PetalMapCoordinate(
      longitude: longitude / _places.length,
      latitude: latitude / _places.length,
    );
  }
}
