import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../services/petal_map_service.dart';

class PetalMapView extends StatefulWidget {
  const PetalMapView({
    required this.markers,
    this.routes = const <PetalMapRouteSegment>[],
    this.initialCenter,
    this.selectedMarkerId,
    this.bottomInsetPixels = 0,
    this.onMarkerTap,
    this.onMapError,
    this.onMapReady,
    super.key,
  });

  final List<PetalMapMarker> markers;
  final List<PetalMapRouteSegment> routes;
  final PetalMapCoordinate? initialCenter;
  final String? selectedMarkerId;
  final double bottomInsetPixels;
  final ValueChanged<String>? onMarkerTap;
  final ValueChanged<String>? onMapError;
  final VoidCallback? onMapReady;

  @override
  State<PetalMapView> createState() => _PetalMapViewState();
}

class _PetalMapViewState extends State<PetalMapView> {
  StreamSubscription<PetalMapViewEvent>? _eventSubscription;
  int? _viewId;
  final Map<int, PetalMapViewEvent> _pendingStatuses =
      <int, PetalMapViewEvent>{};
  int _updateVersion = 0;
  bool _unsupportedReported = false;

  @override
  void initState() {
    super.initState();
    _eventSubscription = PetalMapService.viewEvents.listen(_handleViewEvent);
  }

  @override
  void didUpdateWidget(covariant PetalMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_updateMap());
  }

  void _onPlatformViewCreated(int viewId) {
    if (!mounted) return;
    _viewId = viewId;
    final PetalMapViewEvent? pending = _pendingStatuses[viewId];
    _pendingStatuses.clear();
    if (pending != null) _handleViewEvent(pending);
    unawaited(_updateMap());
  }

  Future<void> _updateMap() async {
    final int? viewId = _viewId;
    if (viewId == null) {
      return;
    }
    final int updateVersion = ++_updateVersion;
    try {
      await PetalMapService.updateMap(
        viewId: viewId,
        markers: widget.markers,
        routes: widget.routes,
        initialCenter: widget.initialCenter,
        selectedMarkerId: widget.selectedMarkerId,
        bottomInsetPixels: widget.bottomInsetPixels,
      );
    } on PetalMapException catch (error) {
      if (!mounted || viewId != _viewId || updateVersion != _updateVersion) {
        return;
      }
      widget.onMapError?.call(error.code);
    }
  }

  void _handleViewEvent(PetalMapViewEvent event) {
    if (!mounted) return;
    if (_viewId == null) {
      // Native map status may arrive before the platform create reply.
      if (event.status != null) {
        _pendingStatuses[event.viewId] = event;
        if (_pendingStatuses.length > 16) {
          _pendingStatuses.remove(_pendingStatuses.keys.first);
        }
      }
      return;
    }
    if (event.viewId != _viewId) {
      return;
    }
    if (event.markerId != null) {
      widget.onMarkerTap?.call(event.markerId!);
    } else if (event.status == 'ready') {
      _updateVersion++;
      widget.onMapReady?.call();
    } else if (event.status == 'error') {
      _updateVersion++;
      widget.onMapError?.call(event.errorCode ?? 'MAP_UNAVAILABLE');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.ohos) {
      if (!_unsupportedReported) {
        _unsupportedReported = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            widget.onMapError?.call('MAP_UNAVAILABLE');
          }
        });
      }
      return const SizedBox.expand();
    }
    return OhosView(
      viewType: 'tripwise/map',
      onPlatformViewCreated: _onPlatformViewCreated,
      hitTestBehavior: PlatformViewHitTestBehavior.opaque,
      gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
        Factory<OneSequenceGestureRecognizer>(() => EagerGestureRecognizer()),
      },
      creationParams: <String, Object>{
        'markers': widget.markers
            .map((PetalMapMarker marker) => marker.toJson())
            .toList(),
        'routes': widget.routes
            .map(
              (PetalMapRouteSegment route) => route.polyline
                  .map((PetalMapCoordinate point) => point.toJson())
                  .toList(),
            )
            .toList(),
        if (widget.initialCenter != null)
          'initialCenter': widget.initialCenter!.toJson(),
        'selectedMarkerId': widget.selectedMarkerId ?? '',
        'bottomInsetPixels':
            widget.bottomInsetPixels.isFinite && widget.bottomInsetPixels >= 0
            ? widget.bottomInsetPixels
            : 0.0,
      },
      creationParamsCodec: const StandardMessageCodec(),
    );
  }

  @override
  void dispose() {
    _updateVersion++;
    _pendingStatuses.clear();
    _eventSubscription?.cancel();
    super.dispose();
  }
}
