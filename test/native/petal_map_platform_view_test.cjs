const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const devecoRoot = process.env.TRIPWISE_DEVECO_HOME || 'D:/ProgramFiles/Huawei/DevEco Studio';
const ts = require(path.join(devecoRoot,
  'sdk/default/openharmony/ets/build-tools/ets-loader/node_modules/typescript'));
const sourcePath = path.resolve(__dirname,
  '../../ohos/entry/src/main/ets/entryability/PetalMapPlatformView.ets');

function adapter(args = new Map(), options = {}) {
  const nativeSource = fs.readFileSync(sourcePath, 'utf8');
  const builderStart = nativeSource.indexOf('@Builder');
  const classStart = nativeSource.indexOf('export class PetalMapPlatformView');
  assert.ok(builderStart > 0 && classStart > builderStart);
  // ArkUI's builder syntax needs its own compiler; retain all production class methods.
  const source = nativeSource.slice(0, builderStart) + nativeSource.slice(classStart);
  const compiled = ts.transpileModule(source, {
    fileName: 'PetalMapPlatformView.ts',
    compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2022 },
    reportDiagnostics: true,
  });
  const errors = (compiled.diagnostics || []).filter(
    (diagnostic) => diagnostic.category === ts.DiagnosticCategory.Error);
  assert.deepEqual(errors, []);
  const events = [];
  const logs = [];
  const bitmaps = [];
  const exports = {};
  const context = {
    exports,
    Map,
    Promise,
    require(name) {
      if (name === '@kit.MapKit') {
        return { map: {
          newLatLng: (point, zoom) => ({ point, zoom }),
          newLatLngBounds: (bounds, padding) => ({ bounds, padding }),
          LatLngBoundsUtils: { include: (point, bounds) => ({
            southwest: { longitude: Math.min(point.longitude, bounds?.southwest.longitude ?? point.longitude),
              latitude: Math.min(point.latitude, bounds?.southwest.latitude ?? point.latitude) },
            northeast: { longitude: Math.max(point.longitude, bounds?.northeast.longitude ?? point.longitude),
              latitude: Math.max(point.latitude, bounds?.northeast.latitude ?? point.latitude) },
          }) },
        } };
      }
      if (name === '@kit.ImageKit') {
        return { image: {
          PixelMapFormat: { RGBA_8888: 3 },
          createPixelMapSync: (buffer, configuration) => {
            assert.equal(buffer.byteLength, configuration.size.width * configuration.size.height * 4);
            const bitmap = { configuration, operations: [], releaseCount: 0,
              release: async () => { bitmap.releaseCount += 1; } };
            bitmaps.push(bitmap);
            return bitmap;
          },
        } };
      }
      if (name === '@kit.ArkGraphics2D') {
        return { drawing: {
          TextEncoding: { TEXT_ENCODING_UTF8: 0 },
          Font: class Font {
            setSize(size) { this.size = size; }
            enableEmbolden(value) { this.embolden = value; }
            measureText(text) { return text.length * 18; }
            getMetrics() { return { ascent: -24, descent: 8 }; }
          },
          Brush: class Brush {
            setAntiAlias(value) { this.antiAlias = value; }
            setColor(...color) { this.color = color; }
          },
          Path: class Path {
            constructor() { this.points = []; }
            moveTo(x, y) { this.points.push([x, y]); }
            lineTo(x, y) { this.points.push([x, y]); }
            close() { this.closed = true; }
          },
          TextBlob: { makeFromString: (text, font) => ({ text, font }) },
          Canvas: class Canvas {
            constructor(bitmap) { this.bitmap = bitmap; }
            attachBrush(brush) { this.brush = brush; }
            detachBrush() { this.bitmap.detached = true; }
            drawPath(path) { this.bitmap.operations.push({ kind: 'path', path, color: this.brush.color }); }
            drawCircle(x, y, radius) {
              this.bitmap.operations.push({ kind: 'circle', x, y, radius, color: this.brush.color });
            }
            drawTextBlob(blob, x, y) {
              if (options.failDraw) throw new TypeError('Private drawing failure');
              this.bitmap.operations.push({ kind: 'text', blob, x, y, color: this.brush.color });
            }
          },
        } };
      }
      if (name === '@kit.PerformanceAnalysisKit') {
        return { hilog: {
          info: (...values) => logs.push(values),
          error: (...values) => logs.push(values),
        } };
      }
      if (name.endsWith('/PlatformView')) {
        return { __esModule: true, default: class PlatformView {} };
      }
      throw new Error(`Unexpected native dependency: ${name}`);
    },
  };
  vm.runInNewContext(compiled.outputText, context, { filename: sourcePath });
  const view = new exports.PetalMapPlatformView({}, 17, args,
    { invokeMethod: (method, payload) => events.push({ method, payload }) }, () => {});
  return { view, events, logs, bitmaps };
}

function controller(overrides = {}) {
  return {
    clear() {},
    getEventManager: () => ({ on() {}, off() {} }),
    addMarker: async () => ({ setTag() {} }),
    animateCamera() {},
    setPadding() {},
    setLogoPadding() {},
    addPolyline: async () => ({}),
    ...overrides,
  };
}

function marker() {
  return new Map([
    ['id', 'private-place-id'], ['name', 'Private place'], ['address', 'Private address'],
    ['longitude', 120.312345], ['latitude', 30.612345],
  ]);
}

function failures(events) {
  return events.filter((event) => event.method === 'mapStatus' && event.payload.status === 'error');
}

test('omitted center follows the actual codec Map.get path and keeps computed center', async () => {
  const { view, events } = adapter();
  const update = new Map([['markers', [marker()]], ['routes', []], ['selectedMarkerId', '']]);
  assert.equal(update.get('initialCenter'), undefined);
  assert.doesNotThrow(() => view.updateMap(update.get('markers'), update.get('routes'),
    update.get('initialCenter'), update.get('selectedMarkerId')));
  assert.equal(view.getMapOptions().position.target.longitude, 120.312345);
  assert.equal(view.getMapOptions().position.target.latitude, 30.612345);
  view.onMapReady(undefined, controller());
  await view.renderQueue;
  assert.equal(failures(events).length, 0);
  assert.ok(events.some((event) => event.payload.status === 'ready'));
});

test('null success callback accepts a real controller, while missing controller reports failure', async () => {
  const good = adapter();
  good.view.onMapReady(null, controller());
  await good.view.renderQueue;
  assert.equal(failures(good.events).length, 0);
  assert.ok(good.events.some((event) => event.payload.status === 'ready'));
  const missing = adapter();
  missing.view.onMapReady(undefined, null);
  assert.equal(failures(missing.events).length, 1);
  assert.equal(failures(missing.events)[0].payload.nativeCode, -1);
});

test('initialization auth failure retains its native code and never reports ready', () => {
  const { view, events, logs } = adapter();
  view.onMapReady({ code: 1002600003, message: 'Private provider response' }, undefined);
  assert.equal(failures(events)[0].payload.code, 'MAP_AUTH_FAILED');
  assert.equal(failures(events)[0].payload.nativeCode, 1002600003);
  assert.equal(events.some((event) => event.payload.status === 'ready'), false);
  assert.ok(logs.some((values) => values.includes('initialize') && values.includes(1002600003)));
  assert.equal(JSON.stringify(logs).includes('Private provider response'), false);
});

for (const [nativeCode, expectedCode] of [
  [1002600003, 'MAP_AUTH_FAILED'],
  [1002600002, 'MAP_NETWORK_UNAVAILABLE'],
  [1002600005, 'MAP_NETWORK_UNAVAILABLE'],
]) {
  test(`render failure ${nativeCode} preserves provider classification and privacy`, async () => {
    const { view, events, logs } = adapter(new Map([['markers', [marker()]]]));
    const native = controller({ addMarker: async () => {
      throw { code: nativeCode, message: 'Private provider response' };
    } });
    view.onMapReady(undefined, native);
    await view.renderQueue;
    assert.equal(failures(events)[0].payload.code, expectedCode);
    assert.equal(failures(events)[0].payload.nativeCode, nativeCode);
    const diagnostic = logs.find((values) => values.includes('render-marker'));
    assert.ok(diagnostic.includes(nativeCode));
    const text = JSON.stringify(logs);
    for (const secret of ['Private provider response', 'Private place', 'Private address',
      'private-place-id', '120.312345', '30.612345']) {
      assert.equal(text.includes(secret), false);
    }
    native.addMarker = async () => ({ setTag() {} });
    view.updateMap([marker()], [], undefined, '');
    await view.renderQueue;
    assert.equal(events.at(-1).payload.status, 'ready');
  });
}

for (const [method, stage] of [
  ['clear', 'render-clear'],
  ['addMarker', 'render-marker'],
  ['animateCamera', 'render-camera'],
  ['addPolyline', 'render-polyline'],
]) {
  test(`unclassified ${method} failure identifies its exact safe stage`, async () => {
    const point = new Map([['longitude', 120.4], ['latitude', 30.7]]);
    const { view, events, logs } = adapter(new Map([
      ['markers', [marker()]], ['routes', [[point, point]]],
    ]));
    const native = controller({ [method]: () => {
      throw new TypeError('Private provider response');
    } });
    view.onMapReady(undefined, native);
    await view.renderQueue;
    assert.equal(failures(events)[0].payload.code, 'MAP_UNAVAILABLE');
    assert.equal(failures(events)[0].payload.nativeCode, -1);
    assert.ok(logs.some((values) => values.includes(stage) && values.includes(-1)));
    assert.equal(JSON.stringify(logs).includes('Private provider response'), false);
  });
}

test('disposed late render failure does not notify a replacement view', async () => {
  const { view, events } = adapter(new Map([['markers', [marker()]]]));
  let rejectMarker;
  view.onMapReady(undefined, controller({ addMarker: () => new Promise((resolve, reject) => {
    rejectMarker = reject;
  }) }));
  await new Promise(setImmediate);
  assert.equal(typeof rejectMarker, 'function');
  view.dispose();
  const afterDisposal = events.length;
  rejectMarker({ code: 1002600003 });
  await view.renderQueue;
  assert.equal(events.length, afterDisposal);
  assert.equal(failures(events).length, 0);
});

test('superseded render failure is ignored and current data recovers', async () => {
  const { view, events } = adapter(new Map([['markers', [marker()]]]));
  let rejectMarker;
  let markerCalls = 0;
  view.onMapReady(undefined, controller({ addMarker: () => {
    markerCalls += 1;
    if (markerCalls === 1) {
      return new Promise((resolve, reject) => { rejectMarker = reject; });
    }
    return Promise.resolve({ setTag() {} });
  } }));
  await new Promise(setImmediate);
  view.updateMap([marker()], [], undefined, '');
  rejectMarker({ code: 1002600003 });
  await view.renderQueue;
  assert.equal(failures(events).length, 0);
  assert.equal(markerCalls, 2);
  assert.equal(events.at(-1).payload.status, 'ready');
});

test('numbered markers draw blue pins with complete white sequence labels and keep activity click IDs', async () => {
  const place = marker();
  place.set('sequenceNumber', 123);
  const { view, events, bitmaps } = adapter(new Map([['markers', [place]]]));
  let click;
  let options;
  let tag;
  const native = controller({
    getEventManager: () => ({ on: (event, callback) => { click = callback; }, off() {} }),
    addMarker: async (value) => { options = value; return { setTag: (value) => { tag = value; } }; },
  });
  view.onMapReady(undefined, native);
  await view.renderQueue;
  assert.equal(failures(events).length, 0);
  assert.equal(options.icon, bitmaps[0]);
  assert.equal(options.anchorU, 0.5);
  assert.equal(options.anchorV, 1);
  assert.equal(tag, 'private-place-id');
  const text = bitmaps[0].operations.find((op) => op.kind === 'text');
  assert.equal(text.blob.text, '123');
  assert.equal(text.blob.font.embolden, true);
  assert.deepEqual(Array.from(text.color), [255, 255, 255, 255]);
  assert.ok(text.x >= 0 && text.x + 54 <= bitmaps[0].configuration.size.width);
  assert.ok(bitmaps[0].operations.some((op) => op.kind === 'circle' && op.color.join() === '255,37,99,235'));
  assert.equal(bitmaps[0].detached, true);
  assert.equal(bitmaps[0].releaseCount, 0);
  click({ getTag: () => tag });
  assert.equal(events.at(-1).method, 'markerTapped');
  assert.equal(events.at(-1).payload.markerId, tag);
  view.dispose();
  await view.renderQueue;
  assert.equal(bitmaps[0].releaseCount, 1);
});

test('selected number keeps its label and blue fill with a distinguishing outer ring', async () => {
  const place = marker();
  place.set('sequenceNumber', 2);
  const { view, bitmaps } = adapter(new Map([['markers', [place]]]));
  const cameras = [];
  view.onMapReady(undefined, controller({ animateCamera: (value) => cameras.push(value) }));
  await view.renderQueue;
  const normalRings = bitmaps[0].operations.filter((op) => op.kind === 'circle');
  view.updateMap([place], [], undefined, 'private-place-id');
  await view.renderQueue;
  assert.equal(bitmaps[0].releaseCount, 1);
  const selected = bitmaps[1];
  const selectedRings = selected.operations.filter((op) => op.kind === 'circle');
  assert.equal(selectedRings.length, normalRings.length + 1);
  assert.equal(selectedRings[0].color.join(), '255,30,58,138');
  assert.equal(selected.operations.find((op) => op.kind === 'text').blob.text, '2');
  assert.equal(cameras.at(-1).zoom, 15);
  assert.equal(cameras.at(-1).bounds, undefined);
  view.dispose();
  await view.renderQueue;
  assert.equal(selected.releaseCount, 1);
});

test('unnumbered and invalid sequence values retain native default icons and legacy camera', async () => {
  const values = [undefined, null, 0, -1, 1.5, '2', NaN, Infinity, Number.MAX_SAFE_INTEGER + 1];
  const places = values.map((value, i) => {
    const place = marker();
    place.set('id', `place-${i}`);
    place.set('sequenceNumber', value);
    return place;
  });
  const { view, bitmaps, events } = adapter(new Map([['markers', places]]));
  const options = [];
  const cameras = [];
  view.onMapReady(undefined, controller({
    addMarker: async (value) => { options.push(value); return { setTag() {} }; },
    animateCamera: (value) => cameras.push(value),
  }));
  await view.renderQueue;
  assert.equal(failures(events).length, 0);
  assert.equal(options.length, values.length);
  assert.ok(options.every((value) => value.icon === undefined));
  assert.equal(bitmaps.length, 0);
  assert.equal(cameras.at(-1).zoom, 12);
});

test('route overview fits numbered locations and keeps intentional numbering gaps', async () => {
  const first = marker();
  first.set('sequenceNumber', 1);
  const last = marker();
  last.set('sequenceNumber', 4);
  last.set('id', 'last-place');
  last.set('longitude', 126.8);
  last.set('latitude', 45.7);
  const unrelated = marker();
  unrelated.set('id', 'unnumbered');
  unrelated.set('longitude', -80);
  const { view, bitmaps } = adapter(new Map([['markers', [first, last, unrelated]]]));
  const cameras = [];
  const lines = [];
  view.onMapReady(undefined, controller({
    animateCamera: (value) => cameras.push(value),
    addPolyline: async (value) => { lines.push(value); return {}; },
  }));
  await view.renderQueue;
  assert.deepEqual(bitmaps.map((bitmap) => bitmap.operations.find((op) => op.kind === 'text').blob.text), ['1', '4']);
  const camera = cameras.at(-1);
  assert.equal(camera.bounds.southwest.longitude, 120.312345);
  assert.equal(camera.bounds.northeast.longitude, 126.8);
  assert.equal(camera.bounds.northeast.latitude, 45.7);
  assert.equal(camera.padding, 64);
  view.updateMap([first, last], [[first, last]], undefined, '');
  await view.renderQueue;
  assert.equal(lines[0].color, 0xff2563eb);
  view.dispose();
  await view.renderQueue;
  assert.ok(bitmaps.every((bitmap) => bitmap.releaseCount === 1));
});

test('numbered bitmap stays alive through pending marker creation and releases after disposed render settles', async () => {
  const place = marker();
  place.set('sequenceNumber', 7);
  const { view, bitmaps, events } = adapter(new Map([['markers', [place]]]));
  let resolveMarker;
  let clears = 0;
  view.onMapReady(undefined, controller({
    clear: () => { clears += 1; },
    addMarker: () => new Promise((resolve) => { resolveMarker = resolve; }),
  }));
  await new Promise(setImmediate);
  assert.equal(bitmaps.length, 1);
  view.dispose();
  assert.equal(bitmaps[0].releaseCount, 0);
  const before = events.length;
  resolveMarker({ setTag: () => assert.fail('Disposed marker must not be tagged') });
  await view.renderQueue;
  assert.equal(clears, 2);
  assert.equal(bitmaps[0].releaseCount, 1);
  assert.equal(events.length, before);
});

test('one numbered location uses its own center instead of unrelated unnumbered markers', async () => {
  const first = marker();
  first.set('sequenceNumber', 1);
  const unrelated = marker();
  unrelated.set('id', 'unnumbered');
  unrelated.set('longitude', -80);
  const { view, events } = adapter(new Map([['markers', [first, unrelated]]]));
  const cameras = [];
  view.onMapReady(undefined, controller({ animateCamera: (value) => cameras.push(value) }));
  await view.renderQueue;
  assert.equal(failures(events).length, 0);
  assert.equal(cameras.at(-1).zoom, 15);
  assert.equal(cameras.at(-1).point.longitude, 120.312345);
  view.dispose();
  await view.renderQueue;
});

test('failed icon draw detaches brush, reports a safe marker stage and releases allocated bitmap on disposal', async () => {
  const place = marker();
  place.set('sequenceNumber', 1);
  const { view, bitmaps, events, logs } = adapter(new Map([['markers', [place]]]), { failDraw: true });
  view.onMapReady(undefined, controller());
  await view.renderQueue;
  assert.equal(failures(events)[0].payload.code, 'MAP_UNAVAILABLE');
  assert.ok(logs.some((values) => values.includes('render-marker')));
  assert.equal(JSON.stringify(logs).includes('Private drawing failure'), false);
  assert.equal(bitmaps[0].detached, true);
  view.dispose();
  await view.renderQueue;
  assert.equal(bitmaps[0].releaseCount, 1);
});

test('stable route inset defines a visible camera region and logo offset for overview and selection', async () => {
  const first = marker();
  first.set('sequenceNumber', 1);
  const last = marker();
  last.set('sequenceNumber', 3);
  last.set('id', 'last');
  last.set('longitude', 122);
  const { view } = adapter(new Map([['markers', [first, last]], ['bottomInsetPixels', 640.5]]));
  const insets = [];
  const logoInsets = [];
  const cameras = [];
  view.onMapReady(undefined, controller({
    setPadding: (value) => insets.push(value.bottom),
    setLogoPadding: (value) => logoInsets.push(value.bottom),
    animateCamera: (value) => cameras.push(value),
  }));
  await view.renderQueue;
  assert.equal(insets.at(-1), 640.5);
  assert.equal(logoInsets.at(-1), 640.5);
  assert.ok(cameras.at(-1).bounds);
  assert.equal(cameras.at(-1).padding, 64);
  view.updateMap([first, last], [], undefined, 'last', 640.5);
  await view.renderQueue;
  assert.equal(insets.at(-1), 640.5);
  assert.equal(cameras.at(-1).zoom, 15);
  assert.equal(cameras.at(-1).point.longitude, 122);
  view.dispose();
  await view.renderQueue;
});

test('omitted, null, negative and nonfinite map insets safely restore zero padding', async () => {
  const { view, events } = adapter(new Map([['bottomInsetPixels', -1]]));
  const insets = [];
  const logoInsets = [];
  view.onMapReady(undefined, controller({
    setPadding: (value) => insets.push(value.bottom),
    setLogoPadding: (value) => logoInsets.push(value.bottom),
  }));
  await view.renderQueue;
  assert.equal(insets.at(-1), 0);
  for (const invalid of [undefined, null, -1, NaN, Infinity, '20']) {
    view.updateMap([], [], undefined, '', invalid);
    await view.renderQueue;
    assert.equal(insets.at(-1), 0);
    assert.equal(logoInsets.at(-1), 0);
  }
  assert.equal(failures(events).length, 0);
});
