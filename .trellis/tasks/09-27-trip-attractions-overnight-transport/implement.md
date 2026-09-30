# Implementation

1. Dispatch two implement workers for the Attractions tab and transport model/editor respectively. Both read frontend quality guidelines before editing.
2. Agree localization keys and transport field contract with main agent; main agent updates ARB files and generates localization.
3. Main agent wires cross-day date display through preview, detail, itinerary and share paths.
4. Run focused tests for attraction aggregation/navigation and overnight save/reopen/validation plus model and repository round trips.
5. Dispatch a review worker for the complete changes, then run Flutter analysis, full tests and diff whitespace check as supported locally.
6. Record verified completion without including unrelated dirty files in a commit.

## Verified Result

All implementation and independent review steps are complete. Two implement
workers and one review worker delivered the requested behavior. Final full
analysis and all 60 tests pass; the diff whitespace check passes. New focused
tests also cover 320px enlarged-text layouts, cancelled date pickers, multiple
nights and both localized text-share paths. No device installation was performed.

## Daily Projection Follow-Up

1. Add pure `activitiesForDay` selection and localized `formatForDay` timing
   in TransportScheduleService, with date-span/legacy tests.
2. Render daily projections in itinerary and linked entries in daily editor.
   Editing linked entries opens the original owner day; saves never clone them.
3. Use the projection in route preview, calendar and both text shares.
4. Test both days, intermediate days, edit/delete propagation and arrival-day
   save ownership, then run full analysis/tests and update the spec contract.

Completed: original activities project onto each occupied trip date in the
itinerary, linked editor entries, route preview, calendar, today actions and both
text-share paths. Source records and repository mutation ownership remain
unchanged. Final full tests: 73 passing; analysis: no issues; diff check passes.

## Daily Drag Ordering Follow-Up

1. Persist daily activity ID order, apply it in the shared projection and add
   repository daily reorder/save APIs that retain one transport source record.
2. Combine owner and linked rows in both drag lists. Stage route-editor order,
   save it atomically with owner drafts and keep cancel behavior unchanged.
3. Verify actual pointer drags, independent day order, new/removed drafts,
   source-record safety, reopen, backup/share and template copies.
4. Update preview ordering/spec contracts and run full analysis/tests.

Completed: both editing surfaces combine linked transports and owner activities
in one drag list. Route saves retain independent per-day ID order with owner
drafts; cancelling discards staged order. Preview place stops and transport rows,
calendar and both text shares reflect that order. Backups, copies and templates
preserve it without duplicate transport records. Five real-gesture/workflow
cases, six persistence cases and two consumer cases were added. Full tests:
86 passing; analysis: no issues. Independent review found no remaining defect
within this correction's scope. No commit or device installation was performed.

## Attraction Detail Map Follow-Up

1. Reuse the native Petal map and POI picker in attraction details, retaining
   canonical shared-place coordinates and localized missing/failure/retry states.
2. Add a validated coordinate-only repository mutation; verify persistence,
   shared references and preservation of place/ticket/daily fields.
3. Inspect actual HarmonyOS module metadata, app identity and SDK auth errors;
   verify provider setup requirements and document confirmed local gaps.
4. Check focused widgets and repository tests, full Flutter analysis/tests and
   the whitespace gate. Report provider/device verification limits separately.

Completed: place details include native map marker/center, POI selection,
coordinate-only persistence and localized failure/retry. Independent review
found and fixed stale callbacks after map replacement, with a regression.
Full tests: 95 passing. `flutter build hap --debug --no-pub` and signature
verification pass; the new HAP embeds the current MapKit-capable Profile.
The old build artifact lacked that permission, but device certificate evidence
does not establish which capability payload is currently installed. AGC setup
and these verification limits are recorded in `map-auth-setup.md`. No device
installation or provider-success claim is made.

## Native Map Display Follow-Up

1. Handle omitted optional center and success callback values correctly in the
   native view; preserve provider error codes and safe diagnostic stages.
2. Keep early status events until the Dart view ID is bound; prevent disposed
   or superseded updates from reporting errors, and clear panel errors on ready.
3. Exercise the actual native adapter class with controller/channel doubles and
   use platform-channel-driven Flutter tests for callback timing and recovery.
4. Build and verify the signed HAP and full analysis/tests. Device log evidence
   and remaining real-render verification limits must be reported explicitly.

Completed: omitted centers and undefined success errors are handled by the
native adapter. Render failures retain provider classification and safe stage
diagnostics; obsolete render failures are ignored. Dart retains early statuses,
guards asynchronous updates and clears discovery errors on native ready only.
Successful POI searches retain unresolved map errors and existing results.

Verification on 2026-09-28: all 102 Flutter tests pass, including seven real
platform-channel lifecycle regressions; 12 executable native adapter tests
pass. Analysis reports no issues, the whitespace check passes, and
`flutter build hap --debug --no-pub` succeeds. `verify-app` confirms the new
signed debug HAP; CMS decoding confirms the expected bundle and MapKit
capability. Independent review found no remaining confirmed bridge defect.
The executable lifecycle contracts are recorded in frontend quality and
HarmonyOS build guidelines.

After explicit user approval, `hdc install -r` successfully updated the
connected device, and `aa start` launched EntryAbility. A native diagnostic
reported `stage=initialize view=0 nativeCode=0`. Device screenshots confirm
visible tiles and search markers in the place picker, and visible tiles,
markers and route polylines in daily route preview at different camera scales.
The unavailable error is absent from these screens. Evidence remains under
ignored `.dart_tool/map-auth-inspection/`; place data and device identifiers
are not copied into task artifacts. This confirms the observed display
recovery on the inspected surfaces, not exhaustive provider/device coverage.

## Attraction Editing And Route Map Presentation Follow-Up

1. Add direct place editing using existing editor behavior and repository
   persistence. Exercise save/cancel and shared/daily record preservation.
2. Replace daily preview planning controls and fixed split layout with stored
   itinerary connectors, a full map and draggable/scrollable route-order sheet.
3. Add optional sequence numbers across Dart/native marker payload and draw
   numbered marker icons; cover numbered and unnumbered native behavior.
4. Switch the shared primary theme to blue and integrate localization changes.
5. Verify map/list numbering, actual sheet gestures, narrow layouts, full Flutter
   and native checks, HAP compilation, and the authorized device smoke check.
6. Update task/spec results; preserve unrelated work and do not commit or push.

Implementation and code checks completed: the detail action opens a single
activity form using existing editor fields/validation; targeted repository save
preserves original identity/day/completion and other daily data. Theme and
native accents use primary blue. Daily preview displays itinerary connectors,
numbered places and a draggable/scrollable order sheet with no mode/planning
request. Stable physical-pixel insets keep native framing clear of the initial
sheet. Independent integration review found no confirmed defect.

All 118 Flutter tests, 21 native adapter regressions and full analysis pass;
`flutter build hap --debug --no-pub` succeeds. The new HAP was installed as an
update, but application launch is currently blocked by device screen lock.
The user has been asked to unlock for actual marker/sheet pixel verification.
No commit or push was performed.

## Discover Default Map Follow-Up

1. Replace the catalogue/toggle branches of Discover with the map/search panel.
2. Mount Discover on first activation in HomeShell and retain it afterward.
3. Verify direct map entry, absence of cards/toggle, lazy featured search and
   retained map state across tab changes. Update old navigation expectations.
4. Run full Flutter analysis/tests, whitespace check and debug HAP compilation.

Focused Discover and navigation tests pass. All 120 Flutter tests and full
analysis pass, as does the whitespace check. The debug HAP compiles and was
installed as an update on the connected device. Opening Discover shows map
tiles and place markers, search and results, with no catalogue cards or
map/catalog toggle. No destination, trip or template records were created or
moved.

## Map-Backed Attraction Capture Follow-Up

`TripAttractionsTab` adds selected Petal POIs as canonical places, shows
unscheduled place maps, and schedules a visit directly from the place detail.
`PlaceLocationMap` preserves the existing activity-map retry and stale-callback
behavior for both detail surfaces. Repository scheduling validates ownership
and date range, and returns an existing same-day visit without a second write.
Matching sightseeing POIs reuse the global identity; cross-trip reuse now asks
for confirmation before attaching it.

The focused test group (32 cases), Flutter analysis, debug HAP build and diff
check pass. Earlier full-suite attempts hit Dart OOM; this is not recorded as
a full-suite pass. Device verification remains open because the TCP target is
offline and reconnection failed. The pre-existing `ohos/build-profile.json5`
signing-password change is excluded from this follow-up and its commit.
