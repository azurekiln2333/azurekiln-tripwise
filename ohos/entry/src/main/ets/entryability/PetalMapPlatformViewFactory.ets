import common from '@ohos.app.ability.common';
import { StandardMessageCodec } from '@ohos/flutter_ohos';
import MethodChannel from '@ohos/flutter_ohos/src/main/ets/plugin/common/MethodChannel';
import PlatformView from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';
import PlatformViewFactory from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformViewFactory';
import { PetalMapPlatformView } from './PetalMapPlatformView';

export class PetalMapPlatformViewFactory extends PlatformViewFactory {
  private readonly channel: MethodChannel;
  private readonly views: Map<number, PetalMapPlatformView> = new Map();

  constructor(channel: MethodChannel) {
    super(new StandardMessageCodec());
    this.channel = channel;
  }

  create(context: common.Context, viewId: number, args: Object): PlatformView {
    const view = new PetalMapPlatformView(
      context,
      viewId,
      args,
      this.channel,
      (disposedViewId: number): void => {
        this.views.delete(disposedViewId);
      },
    );
    this.views.set(viewId, view);
    return view;
  }

  updateMap(viewId: number, markers: Object, routes: Object, initialCenter: Object | null | undefined,
    selectedMarkerId: Object, bottomInsetPixels: Object | null | undefined = undefined): boolean {
    const view = this.views.get(viewId);
    if (view === undefined) {
      return false;
    }
    view.updateMap(markers, routes, initialCenter, selectedMarkerId, bottomInsetPixels);
    return true;
  }
}
