# Trip attractions tab and cross-day transport

## Goal

List scheduled sightseeing places in trip details and persist, edit, validate and display transport spanning dates.

## Requirements

- Add an Attractions tab immediately after Itinerary in trip details, listing real scheduled sightseeing places for this trip, with visit dates and detail navigation.
- Deduplicate shared place IDs without merging unrelated places that share a name. Show a meaningful empty state.
- Transport supports independently selected departure and arrival dates and times, including overnight and multiple-day journeys.
- Preserve date information through save, reopening, JSON backup, sharing and templates; legacy same-day records stay readable.
- Reject arrival before departure with actionable field feedback.
- Preserve existing work and localizations. User explicitly requested multiple implementation agents.
- A transport spanning dates appears on every affected trip day, with departure
  on the first day, arrival on the last day and an in-transit interval between.
- Itinerary, daily preview/editor, calendar and text shares use the same daily
  projection. Keep one stored activity and preserve day-save/reorder ownership.
- Editing or deleting the original transport immediately updates all days.
- Cross-day projected transport is draggable alongside ordinary activities on
  each day's itinerary and route editor. Store independent daily ordering by
  activity ID without copying transports or changing their dates/owner day.
- Persist each day's order through route save/reopen, JSON backup, sharing and
  template/copy. Cancelled route editing leaves persisted order unchanged.
- Attraction details display an interactive Petal map at the canonical shared
  place coordinates. Unlocated places expose the existing POI picker; selecting
  a position updates coordinates only and preserves place and itinerary fields.
- Map errors remain visible and retryable. Diagnose authorization against this
  HarmonyOS app's identity and provide the required AGC setup without fabricated
  credentials or claiming that provider authorization was verified on a device.
- POI search success must coexist with a working native map view. Omitted
  optional centers must not crash initial creation; ready states must recover
  visible errors and stale/disposed view callbacks must not replace newer state.
- Map initialization/render failures preserve their provider code and a bounded
  native diagnostic stage, without logging place data or signing credentials.

## Acceptance Criteria

- [x] Attractions tab lists only this trip's sightseeing places and opens existing details.
- [x] A departure at 22:00 today and arrival at 06:00 tomorrow can be saved and reopened without losing dates.
- [x] Invalid date/time ordering cannot be saved.
- [x] Route preview, itinerary, activity detail and share text show the correct cross-day timing.
- [x] Focused regressions and Flutter analysis pass.
- [x] October 1 departure / October 2 arrival appears on both daily routes.
- [x] Intermediate days of a multi-night journey show in-transit timing.
- [x] Arrival-day editor shows a linked entry without duplicating or removing it
  on save; edits/deletion propagate across days.
- [x] Daily route, calendar and share projections agree and legacy behavior remains.
- [x] Arrival/intermediate day transport can drag before/after owned activities.
- [x] Day-specific order survives save/reopen and transfer without affecting
  other days, transport dates, owner IDs or stored record counts.
- [x] New/removed editor drafts coexist with linked rows without lost records.
- [x] Attraction details show the correct map marker and center, with a usable
  missing-location state and coordinate selection/persistence.
- [x] Map failure/retry and narrow layouts pass regression checks; AGC setup
  requirements and current confirmed configuration gaps are documented.
- [x] Empty native-map initialization, callback timing and recovery regressions
  pass alongside native compilation and full Flutter checks.

## Attraction Editing And Route Map Presentation Follow-Up

- Place/attraction details expose direct editing and persist changes through the
  repository, retaining shared identity, ticket data and unrelated daily records.
- Change the application's primary palette from teal to blue using its shared
  Material theme. Preserve semantic status/category colors and navigation.
- Daily route preview displays the map across the available screen, with route
  order in a draggable bottom sheet that can collapse, expand and scroll.
- Remove driving/walking/cycling selectors and provider route-planning requests
  from daily preview. Display the stored itinerary's coordinate connectors and
  retain existing transport information in daily order.
- Located map markers carry the same sequence number as their route-order row,
  including gaps for transport/unlocated rows. Other map consumers remain valid
  without a sequence number.
- Verify direct-edit save/cancel, ownership/data preservation, sheet gestures,
  map/list number agreement, narrow layouts and native numbered marker drawing.

### Acceptance

- [x] Direct attraction editing saves shared place details and preserves daily data.
- [x] The app uses a blue primary palette.
- [x] Daily preview has no transport-mode selector or route-planning call.
- [x] Route order expands/collapses by dragging over the map and scrolls when expanded.
- [x] Native marker numbers match displayed itinerary row numbers.
- [ ] Flutter checks, native regressions, HAP compilation and device smoke checks pass.

## Earlier Verification Notes

- This presentation/editing follow-up passes all 118 Flutter tests, 21 native
  adapter regressions, analysis and HAP compilation. Five edit regressions cover
  targeted saves/cancel, shared propagation, persistence and narrow blank-title
  feedback; eight sheet regressions exercise gestures, scrolling, native
  channels, numbering, retry and narrow/enlarged text. Three Dart payload tests
  cover optional numbers/insets. Independent review found no confirmed defect.
- The new HAP was installed as an update. Device launch currently waits for
  the user to unlock the screen; numbered pixels and sheet composition are not
  yet claimed verified on this package.

## Discover Default Map Follow-Up

- The Discover tab opens its real Petal map and search panel immediately.
- Remove the destination catalogue cards and map/catalog toggle from Discover.
- Keep the existing destination catalogue as data for map selection and home
  search; do not mislabel destination summaries as example trip itineraries.
- Mount Discover lazily on its first visit, then retain its state across tabs.
- [x] Map/search is the first Discover screen with no catalogue cards or toggle.
- [x] No featured POI search begins while Home is the initial visible tab.
- [x] Reopening Discover keeps the same panel state after navigating to Trips.
- [x] Full analysis and all 120 Flutter tests pass after this follow-up.
- [x] Debug HAP compilation passes after this follow-up.

The signed debug HAP was installed as an update and launched on the connected
device. Opening Discover shows the Petal map with tiles and place markers,
destination selection, search, and place results; the catalogue cards and
map/catalog toggle are absent.

## Map-Backed Attraction Capture Follow-Up

- [x] Map-picked sightseeing POIs save their real name, address, coordinates
  and provider ID. An unscheduled attraction opens a detail map with location
  editing and a trip-bounded date picker that schedules a real visit.
- [x] Repeated scheduling for one place/day returns the existing activity;
  invalid dates and unrelated places do not mutate the trip.
- [x] The same nonempty sightseeing POI ID reuses a shared place. Cross-trip
  reuse prompts before attaching the existing identity and explains that
  canonical detail edits affect both trips.
- [x] Backup/share round trips and focused widget/repository regressions pass.
- [ ] Inspect the new add/detail/schedule workflow on a signed device.

Verified 2026-09-30: 32 focused Flutter tests pass across attraction,
coordinate, detail-edit and native-map lifecycle suites. `flutter analyze
--no-pub`, `flutter build hap --debug --no-pub` and `git diff --check` pass.
The full test run did not complete: earlier default and single-concurrency runs
hit Dart OOM on this Windows host; the remaining files were run separately.
The connected TCP device reports Offline and `hdc tconn` returned
`[Fail]Connect failed`, so this HAP was not installed or visually checked.

- Verified 2026-09-27 with `flutter analyze --no-pub` (no issues),
  `flutter test --no-pub` (60 passing tests), and
  `git -c core.safecrlf=false diff --check`.
- Four new test files provide 16 focused cases for attractions, transport
  persistence/editor, display/share and independent review.
- Independent review found and fixed enlarged-text narrow layout issues.
- Existing unrelated working changes were preserved; no commit or device install
  was performed in this task.
- Follow-up verified with `flutter analyze --no-pub` (no issues),
  `flutter test --no-pub` (73 passing tests), and the diff whitespace check.
  New tests scope departure/arrival to their actual day sections and verify
  calendar, today actions, linked edits/deletion and ownership-safe route saves.
- Daily drag correction verified with `flutter analyze --no-pub` (no issues)
  and `flutter test --no-pub` (86 passing tests). Thirteen new regressions cover
  real gestures, save/reopen/cancel, new/removed drafts, returning from source
  editing with unsaved drafts, independent daily order, transfer persistence and
  preview/calendar/share order. Independent code review found no remaining
  sorting or ownership defect.
- Attraction detail maps verified on 2026-09-28: all 95 tests pass, including
  nine new coordinate/detail-map regressions and stale-map callback coverage.
  Debug HAP build and native signature verification pass; its embedded Profile
  contains MapKit permission. See `map-auth-setup.md` for the old-artifact
  permission gap, current signing evidence and remaining device verification.
- Native display follow-up verified on 2026-09-28: all 102 Flutter tests and
  12 executable native adapter regressions pass. Analysis reports no issues,
  the whitespace check passes, and the signed debug HAP compiles and passes
  `verify-app`. Its embedded debug Profile matches the app bundle and contains
  the `com.huawei.service.mapkit` capability. Independent review found no
  remaining confirmed defect in this scope. After explicit user approval, the
  new HAP was installed as an update and launched on the connected device.
  Screenshots confirm visible base tiles and search markers in the place picker,
  and visible tiles, markers and route polylines in daily route preview. Native
  initialization logged `nativeCode=0`; the unavailable error is absent from
  these screens. This verifies the observed display failure on these surfaces,
  without asserting that every provider operation or page has been device-tested.
