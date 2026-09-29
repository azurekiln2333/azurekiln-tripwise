# Implementation Plan

## 2026-09-26 Shared Catalogue Clarification

- Move the canonical place catalogue into `AppRepository`, use backup schema version 3, and migrate legacy trip/template catalogues while preserving shared IDs and collision remaps.
- Switch route editing, itinerary detail, activity preview, daily map preview and reservation lookup to the app catalogue; provide search over all saved places.
- Carry only referenced places in single-trip share bundles and preserve all global place image references during cleanup and ZIP backup.
- Verify migration, cross-trip reuse, independent schedule fields, templates, share collisions, round trips and photo removal in `test/shared_places_test.dart`.

1. Add nullable coordinates and Petal POI ID to `TripPlace`, including validation, JSON round-trip and legacy defaults; add an `AppRepository` mutation that persists a confirmed POI selection.
2. Add typed Dart DTOs and `PetalMapService` for POI search and route requests over a MethodChannel. Normalize service/auth/network/API errors at this boundary.
3. Add the ArkTS MapComponent `PlatformView` and factory. Register `tripwise/petal-map` and MapKit service methods in `EntryAbility`; implement initial markers, route polylines, marker selection, gesture handoff and disposal.
4. Add a map/list entry to `DiscoverPage`. Preserve current local catalogue search and tags; map mode uses real provider search results, selected-result details and explicit loading/empty/failure states.
5. Add a POI selection flow in the shared place editing path. Persist only the selected provider result; do not infer coordinates from free-form text.
6. Add a daily map preview page and make preview-mode day cards open it. Build ordered location/sightseeing stops from activities and shared places; display all missing coordinates and split route requests around gaps.
7. Add API-version-guarded route-mode options and real route planning. Keep route failure visible and never draw a straight-line fallback.
8. Add focused model/service/repository/widget coverage, then run Dart analysis, HAP build, and diff validation. Device-level MapKit validation is required for runtime provider behavior.

## Files Expected

- Dart: `lib/models/models.dart`, `lib/data/app_repository.dart`, `lib/services/petal_map_service.dart`, `lib/widgets/petal_map_view.dart`, `lib/pages/discover_page.dart`, `lib/pages/daily_route_edit_page.dart`, new `lib/pages/daily_route_map_page.dart`, `lib/pages/trip_detail_page.dart`.
- HarmonyOS: `ohos/entry/src/main/ets/entryability/EntryAbility.ets`, new Petal MapComponent view/factory files under `ohos/entry/src/main/ets`.
- Tests: model/repository/finance-style tests and focused map/route widget tests under `test/`.

## Rollback / Compatibility

- All new persisted fields are optional. Removing map UI later does not invalidate old or newly exported trip JSON.
- If the MapKit API or authentication is unavailable, retain the old list and show map-provider unavailability; do not disable itinerary editing.
- Keep all native registration isolated behind `tripwise/petal-map` and one service channel so it can be removed without changing storage contracts.

## Verification (2026-09-27)

- Shared catalogue migration, independent schedules, global hotel reuse, template references, share ID collisions, retained global image paths and ticket-photo removal are covered by `test/shared_places_test.dart`.
- `flutter test --no-pub --reporter expanded`: 44 tests passed. The final large-text edit-mode interaction checks were rerun separately: all 3 itinerary widget tests passed.
- Dart analysis across `lib` and `test`: no issues.
- `flutter build hap --debug --no-pub`: succeeded; signed artifact at `build/ohos/hap/entry-default-signed.hap`.
- Fixed the reproduced 6px itinerary timeline overflow by letting the line fit the remaining ListTile leading height. Checked Chinese and English at 320px and 2x text size in both modes, plus the shared-place selector with keyboard insets.
- Petal provider authentication, POI results, native map gestures and route rendering still require a HarmonyOS device check.
