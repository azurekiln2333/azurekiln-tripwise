import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tripwise/l10n/app_localizations.dart';

import '../l10n/app_labels.dart' as app_labels;
import '../models/models.dart';
import '../services/petal_map_service.dart';
import '../services/transport_schedule_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/petal_map_view.dart';
import 'daily_route_edit_page.dart';
import 'trip_activity_detail_page.dart';

class DailyRoutePreviewPage extends StatefulWidget {
  const DailyRoutePreviewPage({
    required this.tripId,
    required this.dayIndex,
    super.key,
  });

  final String tripId;
  final int dayIndex;

  @override
  State<DailyRoutePreviewPage> createState() => _DailyRoutePreviewPageState();
}

class _DailyRoutePreviewPageState extends State<DailyRoutePreviewPage> {
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  String? _selectedMarkerId;
  String? _mapErrorCode;
  int _mapRevision = 0;

  Future<void> _editLocations(Trip trip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            DailyRouteEditPage(tripId: trip.id, dayIndex: widget.dayIndex),
      ),
    );
  }

  void _moveSheet(double extent, ScrollController scrollController) {
    if (!_sheetController.isAttached) return;
    if (scrollController.hasClients) scrollController.jumpTo(0);
    unawaited(
      _sheetController.animateTo(
        extent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  void _snapSheet(
    DragEndDetails details,
    List<double> extents,
    ScrollController scrollController,
  ) {
    if (!_sheetController.isAttached) return;
    final double current = _sheetController.size;
    final double velocity = details.primaryVelocity ?? 0;
    final double target;
    if (velocity < -400) {
      target = extents.firstWhere(
        (double extent) => extent > current + 0.01,
        orElse: () => extents.last,
      );
    } else if (velocity > 400) {
      target = extents.lastWhere(
        (double extent) => extent < current - 0.01,
        orElse: () => extents.first,
      );
    } else {
      target = extents.reduce(
        (double a, double b) =>
            (a - current).abs() <= (b - current).abs() ? a : b,
      );
    }
    _moveSheet(target, scrollController);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppRepository repo = AppScope.of(context);
    final Trip? trip = repo.tripById(widget.tripId);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.tripDetailMissingMessage)),
      );
    }

    final List<_RouteStop> stops = _routeStops(trip, widget.dayIndex, repo);
    final Map<String, _RouteStop> stopsById = <String, _RouteStop>{
      for (final _RouteStop stop in stops) stop.activity.id: stop,
    };
    final List<Activity> routeItems =
        TransportScheduleService.activitiesForDay(trip, widget.dayIndex)
            .where(
              (Activity activity) =>
                  stopsById.containsKey(activity.id) ||
                  activity.type == ActivityType.transport,
            )
            .toList();
    final List<_RouteStop> locatedStops = stops
        .where((_RouteStop stop) => stop.isLocated)
        .toList();
    final List<_RouteStop> missingStops = stops
        .where((_RouteStop stop) => !stop.isLocated)
        .toList();
    final List<PetalMapMarker> markers = <PetalMapMarker>[
      for (int index = 0; index < routeItems.length; index++)
        if (stopsById[routeItems[index].id]?.isLocated == true)
          PetalMapMarker(
            id: routeItems[index].id,
            name: stopsById[routeItems[index].id]!.name,
            address: stopsById[routeItems[index].id]!.address ?? '',
            longitude: stopsById[routeItems[index].id]!.longitude!,
            latitude: stopsById[routeItems[index].id]!.latitude!,
            sequenceNumber: index + 1,
          ),
    ];
    final String? selectedMarkerId =
        markers.any((PetalMapMarker marker) => marker.id == _selectedMarkerId)
        ? _selectedMarkerId
        : null;
    final List<PetalMapCoordinate> points = markers
        .map((PetalMapMarker marker) => marker.coordinate)
        .toList();
    final List<PetalMapRouteSegment> connectors = <PetalMapRouteSegment>[
      if (points.length >= 2) PetalMapRouteSegment(polyline: points),
    ];
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String dateLabel = MaterialLocalizations.of(context).formatMediumDate(
      DateTime(
        trip.startDate.year,
        trip.startDate.month,
        trip.startDate.day + widget.dayIndex,
      ),
    );
    final int mapRevision = _mapRevision;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routePreviewTitle(widget.dayIndex + 1))),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final TextStyle titleStyle = Theme.of(
              context,
            ).textTheme.titleSmall!;
            final TextStyle dateStyle = Theme.of(context).textTheme.bodySmall!;
            final TextPainter headerText = TextPainter(
              text: TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: l10n.routePreviewPlaceOrder,
                    style: titleStyle,
                  ),
                  TextSpan(text: '\n$dateLabel', style: dateStyle),
                ],
              ),
              textDirection: Directionality.of(context),
              textScaler: MediaQuery.textScalerOf(context),
              maxLines: 3,
            )..layout(maxWidth: math.max(1, constraints.maxWidth - 128));
            final double headerHeight = math.max(48, headerText.height) + 26;
            headerText.dispose();
            final double collapsedExtent =
                ((headerHeight + 28) / constraints.maxHeight).clamp(0.18, 0.70);
            final double midExtent = math.max(0.40, collapsedExtent + 0.08);
            const double expandedExtent = 0.94;
            final List<double> extents = <double>[
              collapsedExtent,
              midExtent,
              expandedExtent,
            ];
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                PetalMapView(
                  key: ValueKey<String>('route-preview-map-$mapRevision'),
                  markers: markers,
                  routes: connectors,
                  initialCenter: _centerForStops(locatedStops),
                  bottomInsetPixels:
                      midExtent *
                      constraints.maxHeight *
                      MediaQuery.devicePixelRatioOf(context),
                  selectedMarkerId: selectedMarkerId,
                  onMarkerTap: (String id) {
                    if (!mounted ||
                        mapRevision != _mapRevision ||
                        !markers.any(
                          (PetalMapMarker marker) => marker.id == id,
                        )) {
                      return;
                    }
                    setState(() => _selectedMarkerId = id);
                  },
                  onMapError: (String code) {
                    if (!mounted ||
                        mapRevision != _mapRevision ||
                        _mapErrorCode == code) {
                      return;
                    }
                    setState(() => _mapErrorCode = code);
                  },
                  onMapReady: () {
                    if (!mounted ||
                        mapRevision != _mapRevision ||
                        _mapErrorCode == null) {
                      return;
                    }
                    setState(() => _mapErrorCode = null);
                  },
                ),
                DraggableScrollableSheet(
                  key: const ValueKey<String>('route-preview-sheet'),
                  controller: _sheetController,
                  minChildSize: collapsedExtent,
                  initialChildSize: midExtent,
                  maxChildSize: expandedExtent,
                  snap: true,
                  snapSizes: <double>[midExtent],
                  shouldCloseOnMinExtent: false,
                  builder:
                      (
                        BuildContext context,
                        ScrollController scrollController,
                      ) => Material(
                        key: const ValueKey<String>(
                          'route-preview-sheet-surface',
                        ),
                        color: colors.surface,
                        elevation: 0,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: <Widget>[
                            GestureDetector(
                              key: const ValueKey<String>(
                                'route-preview-sheet-header',
                              ),
                              behavior: HitTestBehavior.opaque,
                              onVerticalDragStart: (_) {
                                if (scrollController.hasClients) {
                                  scrollController.jumpTo(0);
                                }
                              },
                              onVerticalDragUpdate:
                                  (DragUpdateDetails details) {
                                    if (!_sheetController.isAttached) return;
                                    _sheetController.jumpTo(
                                      (_sheetController.size -
                                              details.delta.dy /
                                                  constraints.maxHeight)
                                          .clamp(
                                            collapsedExtent,
                                            expandedExtent,
                                          ),
                                    );
                                  },
                              onVerticalDragEnd: (DragEndDetails details) =>
                                  _snapSheet(
                                    details,
                                    extents,
                                    scrollController,
                                  ),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                                child: Column(
                                  children: <Widget>[
                                    Center(
                                      child: Container(
                                        key: const ValueKey<String>(
                                          'route-preview-sheet-handle',
                                        ),
                                        width: 36,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: colors.outline,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                l10n.routePreviewPlaceOrder,
                                                style: titleStyle,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              Text(
                                                dateLabel,
                                                style: dateStyle,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          key: const ValueKey<String>(
                                            'route-preview-sheet-collapse',
                                          ),
                                          tooltip:
                                              l10n.routePreviewCollapseOrder,
                                          onPressed: () => _moveSheet(
                                            collapsedExtent,
                                            scrollController,
                                          ),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_down,
                                          ),
                                        ),
                                        IconButton(
                                          key: const ValueKey<String>(
                                            'route-preview-sheet-expand',
                                          ),
                                          tooltip: l10n.routePreviewExpandOrder,
                                          onPressed: () => _moveSheet(
                                            expandedExtent,
                                            scrollController,
                                          ),
                                          icon: const Icon(
                                            Icons.keyboard_arrow_up,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: ListView(
                                key: const ValueKey<String>(
                                  'route-preview-order-list',
                                ),
                                controller: scrollController,
                                padding: EdgeInsets.zero,
                                children: <Widget>[
                                  if (_mapErrorCode != null)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        8,
                                        16,
                                        4,
                                      ),
                                      child: _statusMessage(
                                        icon: Icons.map_outlined,
                                        title: app_labels.petalMapErrorLabel(
                                          l10n,
                                          _mapErrorCode!,
                                        ),
                                        actionLabel: l10n.tripActivityMapRetry,
                                        onAction: () => setState(() {
                                          _mapErrorCode = null;
                                          _mapRevision++;
                                        }),
                                      ),
                                    ),
                                  if (missingStops.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        8,
                                        16,
                                        4,
                                      ),
                                      child: _statusMessage(
                                        icon: Icons.location_off_outlined,
                                        title: l10n
                                            .routePreviewMissingCoordinatesTitle,
                                        message: l10n
                                            .routePreviewMissingCoordinates(
                                              missingStops
                                                  .map(
                                                    (_RouteStop stop) =>
                                                        stop.name,
                                                  )
                                                  .join(', '),
                                            ),
                                        actionLabel:
                                            l10n.routePreviewEditLocations,
                                        onAction: () => _editLocations(trip),
                                      ),
                                    ),
                                  if (routeItems.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: _statusMessage(
                                        icon: Icons.place_outlined,
                                        title: l10n.routePreviewNoPlaces,
                                      ),
                                    ),
                                  for (
                                    int index = 0;
                                    index < routeItems.length;
                                    index++
                                  )
                                    _routeTile(
                                      trip,
                                      routeItems[index],
                                      stopsById[routeItems[index].id],
                                      index,
                                      selectedMarkerId,
                                      l10n,
                                    ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _routeTile(
    Trip trip,
    Activity activity,
    _RouteStop? stop,
    int index,
    String? selectedMarkerId,
    AppLocalizations l10n,
  ) {
    final bool transport = activity.type == ActivityType.transport;
    final bool located = stop?.isLocated ?? false;
    final String? timing = transport
        ? TransportScheduleService.formatForDay(
            trip,
            activity,
            widget.dayIndex,
            l10n: l10n,
          )
        : activity.time;
    final ColorScheme colors = Theme.of(context).colorScheme;
    return ListTile(
      key: ValueKey<String>('route-preview-activity-${activity.id}'),
      selected: activity.id == selectedMarkerId,
      selectedTileColor: colors.primaryContainer,
      leading: SizedBox.square(
        dimension: 32,
        child: CircleAvatar(
          backgroundColor: activity.id == selectedMarkerId
              ? colors.primary
              : colors.surfaceContainerHighest,
          foregroundColor: activity.id == selectedMarkerId
              ? colors.onPrimary
              : colors.onSurface,
          child: FittedBox(fit: BoxFit.scaleDown, child: Text('${index + 1}')),
        ),
      ),
      title: Text(stop?.name ?? activity.title),
      subtitle: located || transport
          ? timing == null
                ? null
                : Text(timing)
          : Text(l10n.routePreviewNotLocated),
      trailing: Icon(
        transport
            ? Icons.chevron_right
            : located
            ? Icons.location_on_outlined
            : Icons.location_off_outlined,
        color: located || transport ? null : colors.error,
      ),
      onTap: transport
          ? () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => TripActivityDetailPage(
                  tripId: trip.id,
                  activityId: activity.id,
                ),
              ),
            )
          : located
          ? () => setState(() => _selectedMarkerId = activity.id)
          : () => _editLocations(trip),
    );
  }

  Widget _statusMessage({
    required IconData icon,
    required String title,
    String? message,
    String? actionLabel,
    VoidCallback? onAction,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            if (message != null) ...<Widget>[
              const SizedBox(height: 2),
              Text(message, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (actionLabel != null && onAction != null)
              TextButton.icon(
                onPressed: onAction,
                icon: Icon(
                  icon == Icons.map_outlined
                      ? Icons.refresh
                      : Icons.edit_location_alt_outlined,
                  size: 18,
                ),
                label: Text(actionLabel),
              ),
          ],
        ),
      ),
    ],
  );

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }
}

PetalMapCoordinate? _centerForStops(List<_RouteStop> stops) {
  if (stops.isEmpty) return null;
  double minLongitude = stops.first.longitude!;
  double maxLongitude = minLongitude;
  double minLatitude = stops.first.latitude!;
  double maxLatitude = minLatitude;
  for (final _RouteStop stop in stops.skip(1)) {
    minLongitude = math.min(minLongitude, stop.longitude!);
    maxLongitude = math.max(maxLongitude, stop.longitude!);
    minLatitude = math.min(minLatitude, stop.latitude!);
    maxLatitude = math.max(maxLatitude, stop.latitude!);
  }
  return PetalMapCoordinate(
    longitude: (minLongitude + maxLongitude) / 2,
    latitude: (minLatitude + maxLatitude) / 2,
  );
}

List<_RouteStop> _routeStops(Trip trip, int dayIndex, AppRepository repo) {
  if (dayIndex < 0 || dayIndex >= trip.dayCount) return <_RouteStop>[];
  return TransportScheduleService.activitiesForDay(trip, dayIndex)
      .map((Activity activity) {
        final TripPlace? place = repo.placeFor(activity);
        final ActivityType type = place?.type ?? activity.type;
        if (!TripPlace.supportsActivityType(type)) return null;
        return _RouteStop(
          activity: activity,
          name: place?.name ?? activity.title,
          address: place?.address ?? activity.address,
          longitude: place?.longitude,
          latitude: place?.latitude,
        );
      })
      .whereType<_RouteStop>()
      .toList();
}

class _RouteStop {
  const _RouteStop({
    required this.activity,
    required this.name,
    required this.address,
    required this.longitude,
    required this.latitude,
  });

  final Activity activity;
  final String name;
  final String? address;
  final double? longitude;
  final double? latitude;

  bool get isLocated => longitude != null && latitude != null;
}
