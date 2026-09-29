import common from '@ohos.app.ability.common';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { MapComponent, map, mapCommon } from '@kit.MapKit';
import { drawing } from '@kit.ArkGraphics2D';
import { image } from '@kit.ImageKit';
import MethodChannel from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import PlatformView, { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';

interface PetalCoordinate {
  longitude: number;
  latitude: number;
}

interface PetalMarker {
  id: string;
  name: string;
  address: string;
  longitude: number;
  latitude: number;
  sequenceNumber?: number;
}

@Builder
function PetalMapBuilder(params: Params) {
  MapComponent({
    mapOptions: (params.platformView as PetalMapPlatformView).getMapOptions(),
    mapCallback: (error: BusinessError | undefined | null,
      controller: map.MapComponentController | undefined | null): void => {
      (params.platformView as PetalMapPlatformView).onMapReady(error, controller);
    },
  })
    .width('100%')
    .height('100%');
}

export class PetalMapPlatformView extends PlatformView {
  private readonly viewId: number;
  private readonly channel: MethodChannel;
  private readonly onDisposed: (viewId: number) => void;
  private markers: Array<PetalMarker> = [];
  private routes: Array<Array<PetalCoordinate>> = [];
  private initialCenter: PetalCoordinate = { longitude: 0, latitude: 0 };
  private selectedMarkerId: string = '';
  private bottomInsetPixels: number = 0;
  private controller: map.MapComponentController | null = null;
  private markerClickListener: ((marker: map.Marker) => void) | null = null;
  private renderVersion: number = 0;
  private renderQueue: Promise<void> = Promise.resolve();
  private renderStage: string = 'render-clear';
  private markerIcons: Array<image.PixelMap> = [];
  private disposed: boolean = false;

  constructor(
    context: common.Context,
    viewId: number,
    args: Object,
    channel: MethodChannel,
    onDisposed: (viewId: number) => void,
  ) {
    super();
    this.viewId = viewId;
    this.channel = channel;
    this.onDisposed = onDisposed;
    this.readConfiguration(args);
  }

  getView(): WrappedBuilder<[Params]> {
    return new WrappedBuilder(PetalMapBuilder);
  }

  getMapOptions(): mapCommon.MapOptions {
    return {
      position: {
        target: { longitude: this.initialCenter.longitude, latitude: this.initialCenter.latitude },
        zoom: 12,
      },
      zoomControlsEnabled: true,
      scrollGesturesEnabled: true,
      zoomGesturesEnabled: true,
      rotateGesturesEnabled: true,
      tiltGesturesEnabled: true,
    };
  }

  onMapReady(error: BusinessError | undefined | null,
    controller: map.MapComponentController | undefined | null): void {
    if (this.disposed) {
      try {
        controller?.clear();
      } catch (error) {
        this.logMapError('dispose', error as BusinessError);
      }
      return;
    }
    if (error || controller === undefined || controller === null) {
      this.reportMapError('initialize', error);
      return;
    }
    this.controller = controller;
    this.markerClickListener = (marker: map.Marker): void => {
      const markerId = marker.getTag();
      if (typeof markerId === 'string' && markerId.length > 0) {
        this.channel.invokeMethod('markerTapped', {
          viewId: this.viewId,
          markerId: markerId,
        });
      }
    };
    try {
      controller.getEventManager().on('markerClick', this.markerClickListener);
    } catch (error) {
      this.reportMapError('initialize-events', error as BusinessError);
      return;
    }
    hilog.info(0x0001, 'TripwiseMap', 'stage=initialize view=%{public}d nativeCode=0', this.viewId);
    this.sendMapStatus('ready', '');
    this.scheduleRender();
  }

  updateMap(markers: Object, routes: Object, initialCenter: Object | null | undefined,
    selectedMarkerId: Object, bottomInsetPixels: Object | null | undefined = undefined): void {
    if (this.disposed) {
      return;
    }
    this.selectedMarkerId = typeof selectedMarkerId === 'string' ? selectedMarkerId : '';
    this.readBottomInset(bottomInsetPixels);
    this.readMarkers(markers);
    this.readRoutes(routes);
    if (initialCenter !== null && initialCenter !== undefined) {
      this.readCenter(initialCenter);
    }
    this.scheduleRender();
  }

  private readConfiguration(args: Object): void {
    const config = args as Map<string, Object>;
    const markers = config.get('markers');
    const routes = config.get('routes');
    const center = config.get('initialCenter');
    const selected = config.get('selectedMarkerId');
    this.readBottomInset(config.get('bottomInsetPixels'));
    if (markers !== undefined) {
      this.readMarkers(markers);
    }
    if (routes !== undefined) {
      this.readRoutes(routes);
    }
    if (center !== undefined) {
      this.readCenter(center);
    }
    if (typeof selected === 'string') {
      this.selectedMarkerId = selected;
    }
  }

  private readBottomInset(value: Object | null | undefined): void {
    this.bottomInsetPixels = typeof value === 'number' && Number.isFinite(value) && value >= 0 ? value : 0;
  }

  private readMarkers(value: Object): void {
    const next: Array<PetalMarker> = [];
    if (!Array.isArray(value)) {
      this.markers = next;
      return;
    }
    for (const item of value as Array<Object>) {
      const marker = item as Map<string, Object>;
      const id = marker.get('id');
      const name = marker.get('name');
      const address = marker.get('address');
      const longitude = marker.get('longitude');
      const latitude = marker.get('latitude');
      const sequenceNumber = marker.get('sequenceNumber');
      if (typeof id !== 'string' || id.length === 0 || typeof name !== 'string' ||
        typeof longitude !== 'number' || typeof latitude !== 'number' ||
        !this.isValidCoordinate(longitude, latitude)) {
        continue;
      }
      next.push({
        id: id,
        name: name,
        address: typeof address === 'string' ? address : '',
        longitude: longitude,
        latitude: latitude,
        sequenceNumber: typeof sequenceNumber === 'number' &&
          Number.isSafeInteger(sequenceNumber) && sequenceNumber > 0 ? sequenceNumber : undefined,
      });
    }
    this.markers = next;
    if (this.selectedMarkerId.length === 0) {
      this.initialCenter = this.averageCenter(next);
    }
  }

  private readRoutes(value: Object): void {
    const next: Array<Array<PetalCoordinate>> = [];
    if (!Array.isArray(value)) {
      this.routes = next;
      return;
    }
    for (const item of value as Array<Object>) {
      if (!Array.isArray(item)) {
        continue;
      }
      const line: Array<PetalCoordinate> = [];
      let valid = true;
      for (const rawPoint of item as Array<Object>) {
        const point = rawPoint as Map<string, Object>;
        const longitude = point.get('longitude');
        const latitude = point.get('latitude');
        if (typeof longitude !== 'number' || typeof latitude !== 'number' ||
          !this.isValidCoordinate(longitude, latitude)) {
          valid = false;
          break;
        }
        line.push({ longitude: longitude, latitude: latitude });
      }
      if (valid && line.length >= 2) {
        next.push(line);
      }
    }
    this.routes = next;
  }

  private readCenter(value: Object): void {
    if (!(value instanceof Map)) {
      return;
    }
    const point = value as Map<string, Object>;
    const longitude = point.get('longitude');
    const latitude = point.get('latitude');
    if (typeof longitude === 'number' && typeof latitude === 'number' &&
      this.isValidCoordinate(longitude, latitude)) {
      this.initialCenter = { longitude: longitude, latitude: latitude };
    }
  }

  private averageCenter(markers: Array<PetalMarker>): PetalCoordinate {
    if (markers.length === 0) {
      return this.initialCenter;
    }
    let longitude = 0;
    let latitude = 0;
    for (const marker of markers) {
      longitude += marker.longitude;
      latitude += marker.latitude;
    }
    return { longitude: longitude / markers.length, latitude: latitude / markers.length };
  }

  private scheduleRender(): void {
    if (this.controller === null || this.disposed) {
      return;
    }
    const version = ++this.renderVersion;
    this.renderQueue = this.renderQueue
      .then(() => this.renderConfiguration(version))
      .then(() => {
        if (!this.disposed && version === this.renderVersion) {
          this.sendMapStatus('ready', '');
        }
      })
      .catch((error: BusinessError) => {
        if (!this.disposed && version === this.renderVersion) {
          this.reportMapError(this.renderStage, error);
        }
      });
  }

  private async renderConfiguration(version: number): Promise<void> {
    const controller = this.controller;
    if (controller === null || this.disposed || version !== this.renderVersion) {
      return;
    }
    this.renderStage = 'render-clear';
    controller.clear();
    await this.releaseMarkerIcons();
    if (version !== this.renderVersion || this.disposed) {
      return;
    }
    this.renderStage = 'render-camera';
    controller.setPadding({ bottom: this.bottomInsetPixels });
    controller.setLogoPadding({ bottom: this.bottomInsetPixels });
    let hasSelectedMarker: boolean = false;
    for (const marker of this.markers) {
      if (version !== this.renderVersion || this.disposed) {
        return;
      }
      this.renderStage = 'render-marker';
      const options: mapCommon.MarkerOptions = {
        position: { longitude: marker.longitude, latitude: marker.latitude },
        title: marker.name,
        snippet: marker.address,
        clickable: true,
      };
      if (marker.sequenceNumber !== undefined) {
        options.icon = this.createNumberedMarkerIcon(marker.sequenceNumber, marker.id === this.selectedMarkerId);
        options.anchorU = 0.5;
        options.anchorV = 1;
      }
      const nativeMarker = await controller.addMarker(options);
      if (version !== this.renderVersion || this.disposed) {
        return;
      }
      nativeMarker.setTag(marker.id);
      if (marker.id === this.selectedMarkerId) {
        hasSelectedMarker = true;
        this.renderStage = 'render-camera';
        controller.animateCamera(map.newLatLng({
          longitude: marker.longitude,
          latitude: marker.latitude,
        }, 15));
      }
    }
    if (!hasSelectedMarker && this.markers.length > 0) {
      this.renderStage = 'render-camera';
      let bounds: mapCommon.LatLngBounds | undefined = undefined;
      for (const marker of this.markers) {
        if (marker.sequenceNumber !== undefined) {
          bounds = map.LatLngBoundsUtils.include({ longitude: marker.longitude, latitude: marker.latitude }, bounds);
        }
      }
      if (bounds !== undefined && (bounds.northeast.longitude !== bounds.southwest.longitude ||
        bounds.northeast.latitude !== bounds.southwest.latitude)) {
        controller.animateCamera(map.newLatLngBounds(bounds, 64));
      } else {
        const target: mapCommon.LatLng = bounds !== undefined ? bounds.southwest : {
          longitude: this.initialCenter.longitude,
          latitude: this.initialCenter.latitude,
        };
        controller.animateCamera(map.newLatLng(target, bounds !== undefined ? 15 : 12));
      }
    }
    for (const line of this.routes) {
      if (version !== this.renderVersion || this.disposed) {
        return;
      }
      this.renderStage = 'render-polyline';
      await controller.addPolyline({
        points: line,
        color: 0xff2563eb,
        width: 8,
        clickable: false,
      });
    }
  }

  private createNumberedMarkerIcon(sequenceNumber: number, selected: boolean): image.PixelMap {
    const text = sequenceNumber.toString();
    const font = new drawing.Font();
    font.setSize(32);
    font.enableEmbolden(true);
    const textWidth = font.measureText(text, drawing.TextEncoding.TEXT_ENCODING_UTF8);
    const width = Math.max(76, Math.ceil(textWidth + 28));
    const height = width + 20;
    const center = width / 2;
    const radius = center - 4;
    const icon = image.createPixelMapSync(new ArrayBuffer(width * height * 4), {
      size: { width: width, height: height },
      pixelFormat: image.PixelMapFormat.RGBA_8888,
      editable: true,
    });
    // MapKit may retain the bitmap; release only after overlays are cleared.
    this.markerIcons.push(icon);
    const canvas = new drawing.Canvas(icon);
    const brush = new drawing.Brush();
    brush.setAntiAlias(true);
    canvas.attachBrush(brush);
    try {
      const tip = new drawing.Path();
      tip.moveTo(center - 15, center + radius - 12);
      tip.lineTo(center, height - 2);
      tip.lineTo(center + 15, center + radius - 12);
      tip.close();
      brush.setColor(255, 37, 99, 235);
      canvas.attachBrush(brush);
      canvas.drawPath(tip);
      brush.setColor(255, selected ? 30 : 255, selected ? 58 : 255, selected ? 138 : 255);
      canvas.attachBrush(brush);
      canvas.drawCircle(center, center, radius);
      if (selected) {
        brush.setColor(255, 255, 255, 255);
        canvas.attachBrush(brush);
        canvas.drawCircle(center, center, radius - 4);
      }
      brush.setColor(255, 37, 99, 235);
      canvas.attachBrush(brush);
      canvas.drawCircle(center, center, radius - (selected ? 8 : 4));
      brush.setColor(255, 255, 255, 255);
      canvas.attachBrush(brush);
      const metrics = font.getMetrics();
      const blob = drawing.TextBlob.makeFromString(text, font, drawing.TextEncoding.TEXT_ENCODING_UTF8);
      canvas.drawTextBlob(blob, (width - textWidth) / 2, center - (metrics.ascent + metrics.descent) / 2);
    } finally {
      canvas.detachBrush();
    }
    return icon;
  }

  private async releaseMarkerIcons(): Promise<void> {
    const icons = this.markerIcons;
    this.markerIcons = [];
    for (const icon of icons) {
      try {
        await icon.release();
      } catch (error) {
        this.logMapError('dispose', error as BusinessError);
      }
    }
  }

  private isValidCoordinate(longitude: number, latitude: number): boolean {
    return Number.isFinite(longitude) && Number.isFinite(latitude) &&
      longitude >= -180 && longitude <= 180 && latitude >= -90 && latitude <= 90;
  }

  private mapErrorCode(error: BusinessError | undefined | null): string {
    if (error?.code === 1002600002 || error?.code === 1002600005) {
      return 'MAP_NETWORK_UNAVAILABLE';
    }
    if (error?.code === 1002600003) {
      return 'MAP_AUTH_FAILED';
    }
    if (error?.code === 1002600004) {
      return 'MAP_NOT_ENABLED';
    }
    return 'MAP_UNAVAILABLE';
  }

  private logMapError(stage: string, error: BusinessError | undefined | null): void {
    hilog.error(0x0001, 'TripwiseMap',
      'stage=%{public}s view=%{public}d nativeCode=%{public}d',
      stage, this.viewId, error?.code ?? -1);
  }

  private reportMapError(stage: string, error: BusinessError | undefined | null): void {
    if (this.disposed) {
      return;
    }
    this.logMapError(stage, error);
    this.sendMapStatus('error', this.mapErrorCode(error), error?.code);
  }

  private sendMapStatus(status: string, code: string, nativeCode?: number): void {
    this.channel.invokeMethod('mapStatus', {
      viewId: this.viewId,
      status: status,
      code: code,
      nativeCode: nativeCode ?? (status === 'error' ? -1 : 0),
    });
  }

  dispose(): void {
    if (this.disposed) {
      return;
    }
    this.disposed = true;
    this.releaseMap();
    this.onDisposed(this.viewId);
  }

  private releaseMap(): void {
    const controller = this.controller;
    if (controller !== null) {
      try {
        if (this.markerClickListener !== null) {
          controller.getEventManager().off('markerClick', this.markerClickListener);
        }
      } catch (error) {
        this.logMapError('dispose', error as BusinessError);
      }
      this.controller = null;
      this.markerClickListener = null;
    }
    // Pending addMarker must settle before clearing and releasing its icon.
    this.renderQueue = this.renderQueue.then(async () => {
      try {
        controller?.clear();
      } catch (error) {
        this.logMapError('dispose', error as BusinessError);
      }
      await this.releaseMarkerIcons();
    });
  }
}
