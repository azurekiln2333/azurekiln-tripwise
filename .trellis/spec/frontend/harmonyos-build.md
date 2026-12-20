# HarmonyOS Build Verification

## 1. Scope / Trigger

This contract applies when validating the Flutter HarmonyOS target or changing
`ohos/hvigorw.bat`. The wrapper is part of the Flutter build boundary and must
resolve the local DevEco Studio toolchain before application code is assessed.

## 2. Signatures

- Wrapper: `ohos/hvigorw.bat <hvigor task and options>`
- Flutter validation: `flutter build hap --debug`
- Direct smoke check: `cmd /c ohos\hvigorw.bat --help`

## 3. Contracts

- Optional environment key: `TRIPWISE_DEVECO_HOME`.
- Default DevEco root: `D:\ProgramFiles\Huawei\DevEco Studio`.
- Node executable: `%IDE_ROOT%\tools\node\node.exe`.
- Hvigor entrypoint: `%IDE_ROOT%\tools\hvigor\bin\hvigorw.js`.
- The wrapper must prepend `tools\ohpm\bin`, `tools\node`, and
  `tools\hvigor\bin` to `PATH` before invoking Hvigor.

## 4. Validation & Error Matrix

| Condition | Expected result |
| --- | --- |
| Default DevEco installation exists | `hvigorw.bat --help` exits successfully |
| `TRIPWISE_DEVECO_HOME` points to another valid installation | The override is used |
| Node or Hvigor path is missing | The wrapper exits with the tool error; it must not report an app-code failure |
| Full debug build succeeds | A signed debug HAP is produced under `build/ohos/hap/` |

## 5. Good / Base / Bad Cases

- Good: preserve backslashes in the batch file and quote paths containing spaces.
- Base: use the default local DevEco path when no override is configured.
- Bad: write `D:ProgramFiles...` or allow `\tools\node` to become tab/newline
  control characters; this produces misleading `ode` or invalid-path errors.

## 6. Tests Required

- Run `cmd /c ohos\hvigorw.bat --help` and assert Hvigor usage output.
- Run `flutter analyze` and `flutter test --no-pub` for Dart changes.
- Run `flutter build hap --debug` when the wrapper or HarmonyOS bridge changes.

## 7. Wrong vs Correct

### Wrong

```bat
set "IDE_ROOT=D:ProgramFilesHuaweiDevEco Studio"
set "NODE_EXE=!IDE_ROOT!\tools\node\node.exe"
```

### Correct

```bat
set "IDE_ROOT=D:\ProgramFiles\Huawei\DevEco Studio"
set "NODE_EXE=%IDE_ROOT%\tools\node\node.exe"
```

## Scenario: Native Startup Splash And First Frame

### 1. Scope / Trigger

The HarmonyOS engine can leave an empty window before its first rendered frame.
Keep a native icon and progress bar visible across local startup loading and
the handoff to Flutter. Reference implementation: `qflistudio` native splash.

### 2. Signatures

- `NativeStartup.load(loadTrips:, loadAccount:)` runs the existing local loaders.
- Method channel `tripwise/platform`, method `startupProgress`, payload
  `{ progress: double }` in the range 0 through 1.
- `StartupProgress.ets` owns `tripwise.startup.progress` in `AppStorage`.
- `FlutterPage({ splashScreenView: this.startupSplash })` owns splash removal.

### 3. Contracts

- Only HarmonyOS defers the first frame. Register deferral during app init,
  start both loaders after the initial build callback, await their completion
  and a subsequent `endOfFrame`, then release with `allowFirstFrame` in `finally`.
- Progress represents actual checkpoints: bootstrap begun, each loader settled,
  and initial home layout ready. Do not add a minimum display delay or timer-based
  fake percentage. The renderer's `onFirstFrame` removes the native splash;
  receipt of progress 1 alone must not remove it.
- Progress reporting is optional and never awaited by data loading or handoff.
  Each report times out after one second. Each loader has a ten-second startup
  wait limit; report failures and release the first frame with available state.
  Timing out does not cancel the loader or overwrite its eventual result.
- Cache early updates in `AppStorage` so mounting order cannot lose progress.
  Reset when configuring an engine, reject nonnumeric/nonfinite payloads, clamp
  valid numbers, and never regress within a startup session.
- System launch, native window and splash backgrounds match the app's current
  light `ColorScheme.surface` (`#FAF8FF`). Read the native window color from the
  same resource. Update the resource if the Flutter theme changes.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Local trips/account still loading | Native splash remains above Flutter |
| Both loaders settled and home laid out | Release frame; renderer removes splash |
| Missing, failing or unresponsive progress bridge | Handoff still completes |
| Loader throws or exceeds ten seconds | Report error; do not retain splash forever |
| Progress arrives before splash mounts | Splash reads cached progress |
| Other platforms | Existing asynchronous loading; no native frame deferral |

### 5. Good / Base / Bad Cases

Good: restored trips are built before the first displayed Flutter frame. Base:
empty local data enters Home promptly. Bad: dismiss the splash after a fixed
timeout or progress message before the renderer has displayed Flutter.

### 6. Tests Required

- `test/native_startup_test.dart`: delayed real storage, concurrent loading,
  first-frame deferral/release, bridge failure/timeout, loader failure/timeout,
  other platforms and theme/resource color agreement.
- `node --test test/native/startup_progress_test.cjs`: cached early progress,
  monotonic updates, reset, bounds and malformed input.
- Compile with `flutter build hap --debug --no-pub`. Check cold launch and
  foreground resume on a connected device; build/test success does not prove
  device-level absence of flashes or startup latency.

### 7. Wrong vs Correct

Wrong: add a Flutter loading widget while leaving the native pre-render window
empty, or dismiss native loading when Dart merely calls `runApp`.

Correct: provide the native `splashScreenView`, defer until local loading and
layout settle, and let `FlutterPage.onFirstFrame` perform the final handoff.

## Scenario: App-Local Image Bridge

### 1. Scope / Trigger

Use this contract when ArkTS copies picker results into the app sandbox, reads
saved images for Flutter, or removes unreferenced files.

### 2. Signatures

- `fs.openSync(path, mode)` returns a `File` object with numeric `File.fd`.
- `fs.readSync(fd, buffer, options)` and `fs.copyFileSync(src, dest)` accept
  numeric descriptors; `fs.closeSync` accepts either a descriptor or `File`.
- The Flutter bridge exchanges safe relative paths such as
  `images/<generated-name>`; bytes stay in the app files directory and ZIP.

### 3. Contracts

- Pass `file.fd` to APIs typed for `number`; do not pass the returned `File`
  object to `readSync` or `copyFileSync`.
- Close every opened descriptor in `finally`.
- When a `catch` must rethrow in ArkTS, throw a concrete `Error`, not the
  caught value whose type may be arbitrary.
- Cleanup receives references from every saved trip and only removes image
  files absent from that set after JSON persistence succeeds.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Image picker is cancelled | Return an empty path list |
| Image path is invalid | Return null/false without accessing outside `images/` |
| File operation fails | Close opened descriptors and return the bridge's failure value |
| Delete sees an already missing file | Treat it as already removed |
| Delete fails while the file remains accessible | Report failure; do not claim cleanup succeeded |

### 5. Good / Base / Bad Cases

- Good: keep descriptors numeric at `readSync` / `copyFileSync` boundaries and
  close them in `finally`.
- Base: the picker returns no images and no files are created.
- Bad: pass `fs.openSync(...)` directly to a numeric API or rethrow an unknown
  caught value.

### 6. Tests Required

- Run `flutter build hap --debug` after changing the bridge.
- On HarmonyOS, verify one image can be picked, read, replaced, and deleted
  after its last saved reference is removed.

### 7. Wrong vs Correct

#### Wrong

```ts
const fd: number = fs.openSync(path, fs.OpenMode.READ_ONLY);
fs.readSync(fd, buffer);
```

#### Correct

```ts
const fd: number = fs.openSync(path, fs.OpenMode.READ_ONLY).fd;
fs.readSync(fd, buffer);
```

## Scenario: Native MapKit Authorization

- The app uses HarmonyOS `@kit.MapKit`, not Android HMS or a web map API.
  Bundle identity is `com.azurekiln.tripwise`.
- Huawei's MapKit preparation guide states that HarmonyOS 5.0.2(API 14) and
  later do not require manually configured Client ID or public-key fingerprint.
  The project minimum is 5.1(API 18). Missing `client_id` metadata or an
  `agconnect-services.json` file alone is not evidence of a configuration error.
- Enable Map Service for the HarmonyOS app in AGC Open Capabilities Management
  before requesting its debug Profile. Refresh the Profile, then sign with the
  matching development certificate and keystore and rebuild/reinstall the HAP.
  DevEco 6 Beta5+ also exposes Map Kit in Signing Configs > Enable open capabilities.
- Runtime code `1002600003` means app authentication failed; `1002600004` means
  map permission is not enabled. These have several provider causes. Do not
  infer one cause solely from a translated UI message.
- Verify the Profile embedded in the actual HAP using `hap-sign-tool verify-app`,
  then decode its CMS payload to check `app-services-capabilities` contains
  `com.huawei.service.mapkit`. Configuration paths or a successful build alone
  do not prove which Profile a previously installed app uses.
- A PEM certificate file may contain a full chain. Compare the Profile's
  development certificate with the leaf certificate, not the first/root PEM block.
- Keep credential values, full Profiles and device identifiers out of logs and
  task artifacts. Store generated inspection files under ignored `.dart_tool/`.
- References: [MapKit preparation](https://developer.huawei.com/consumer/cn/doc/doccenter-capabilities/map-config-agc.md)
  and [MapKit errors](https://developer.huawei.com/consumer/cn/doc/doccenter-references/api/errorcode-map.md).

## Scenario: Native Map View Lifecycle

- Dart omits `initialCenter` when no position is available. A missing ArkTS
  `MethodCall.argument` is `undefined`, not necessarily `null`. Accept both and
  validate that a supplied center is a `Map` before reading it.
- MapComponent initialization succeeds when the error is falsy and a controller
  exists. Accept both `undefined` and `null` success errors; never require only
  `error === null`.
- Preserve provider error classification for initialization and rendering:
  `1002600002` / `1002600005` are network errors, `1002600003` is authentication
  failure, and `1002600004` is missing map permission. Unknown errors remain
  `MAP_UNAVAILABLE`. The `mapStatus` event retains the numeric `nativeCode`.
- Serialize native renders, ignore failures from superseded/disposed renders,
  and emit ready after the current render completes successfully.
- Diagnostic tag `TripwiseMap` records only stage, view ID and numeric provider
  code. Stages are `initialize`, `initialize-events`, `render-clear`,
  `render-marker`, `render-camera`, `render-polyline` and `dispose`. Do not log
  exception messages, place data, coordinates or signing credentials.
- A `render-*` failure means initialization produced a controller; it can be
  an overlay operation failure. It does not establish that base tiles failed.
  Likewise, a ready event or successful HAP build does not prove visible tiles.
- Run `node --test test/native/petal_map_platform_view_test.cjs` and
  `flutter build hap --debug --no-pub` after native adapter changes. The native
  tests execute adapter methods with SDK controller/channel doubles; only the
  HAP build checks ArkTS compilation, and actual map display needs a device run.

## Scenario: Numbered Native Map Markers

### 1. Scope / Trigger

The daily preview adds optional marker numbers and a stable bottom-sheet inset
to the Flutter/ArkTS platform-view payload.

### 2. Signatures

- Marker field: optional positive integer `sequenceNumber`.
- Map field: `bottomInsetPixels`, a finite nonnegative physical-pixel number.
- `MarkerOptions.icon` accepts `image.PixelMap`; `drawing.Canvas(PixelMap)`
  draws the numbered icon created by `image.createPixelMapSync`.
- `MapComponentController.setPadding` and `setLogoPadding` take physical pixels.
- `map.LatLngBoundsUtils.include` and `map.newLatLngBounds(bounds, 64)` frame
  numbered locations; selected markers retain `map.newLatLng(point, 15)`.

### 3. Contracts

- Dart emits a number only when positive; native accepts positive safe integers.
  Unnumbered/invalid numbers retain native default icons and legacy camera behavior.
- Numbered icons use primary blue `#2563EB`, white complete labels and a
  distinguishable selected ring. Measure text width so multiple digits fit.
  Marker tags/click events keep activity identity, never sequence identity.
- Retain PixelMaps until pending marker creation settles and overlays are cleared.
  Dispose invalidates renders, waits for pending creation, clears overlays and
  releases icons. A failed draw detaches the brush and retains cleanup ownership.
- Omitted/null/invalid insets restore zero padding. Pass the optional value from
  EntryAbility through the factory to the actual native view.
- Overview fits numbered bounds inside the padded map region. A single numbered
  location centers on that coordinate; do not average unrelated unnumbered points.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Number is absent, zero, negative, fractional or unsafe | Use the default native icon |
| Numbered rows are 1 and 4 | Draw those labels and retain their original click IDs |
| Insets are absent/null/negative/nonfinite | Apply zero map/logo padding |
| View disposes during `addMarker` | Wait before releasing the retained bitmap |
| Bitmap drawing fails | Report safe `render-marker` stage and clean on clear/disposal |

### 5. Good/Base/Bad Cases

- Good: map shows numbered blue pins above the initial sheet and selection
  retains the number with an extra ring.
- Base: a discovery map without sequence numbers uses normal provider markers.
- Bad: release a bitmap before its asynchronous marker creation finishes.

### 6. Tests Required

- Native regressions execute drawing/camera/marker lifecycle methods with SDK
  doubles, including multi-digit labels, number gaps, bounds, selection,
  invalid/default fields and pending-create/draw-failure cleanup.
- Dart tests assert number and inset payloads at creation/update boundaries.
- Compile HAP after SDK changes and inspect real marker icons, camera framing,
  controls and sheet composition on a device; doubles do not prove pixels.

### 7. Wrong vs Correct

Wrong: send a row number as the marker ID and release an icon immediately after
calling asynchronous `addMarker`.

Correct: retain activity IDs and optional number labels, keeping icon ownership
until rendering has settled and native overlays are cleared.
