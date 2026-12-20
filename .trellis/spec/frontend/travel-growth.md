# Travel Passport Contracts

## 1. Scope / Trigger

Use this contract when changing travel challenges, earned passport appearance,
personal preparation kits, repository action hooks or backup handling.

## 2. Signatures

- `AppRepository({DateTime Function()? clock})`, `growthNow`, `travelGrowth`,
  `growthChallenges` and `flushPersistence()`.
- `acceptGrowthChallenge(id)`, `cancelGrowthChallenge(id)` and
  `selectPassportCover(cover)` return whether the requested action is valid.
- `saveTravelKit({id, name, todos, packing, lesson, sourceTripId})` returns the
  saved kit or null; `applyTravelKit(kitId, tripId)` returns a success boolean.
- `TravelGrowthService` derives offers/status and transforms immutable
  `TravelGrowthState` after explicit repository actions.
- `TripDetailPage(initialSection: TripDetailSection...)` preserves itinerary as
  the default. Enum order matches the existing eleven tabs.

## 3. Contracts

The private top-level JSON field `travelGrowth` has version 1 and holds
`challenges`, `awards`, `kits`, `tripSources`, `seenKitContents` and
`selectedCover`. XP is the sum of validated awards; every 100 XP adds a level.
Blue is free; forest unlocks at 80 and sunset at 200. Covers only decorate
passport surfaces. Personal ZIP/JSON backups carry this field; individual trip
share bundles exclude it. Missing legacy growth starts empty, without awards.

| Challenge | Acceptance/action | Reward and period |
| --- | --- | --- |
| Preparation | Before departure; lock incomplete todo/packing/milestone IDs; complete through subsequent actual toggles | 30 XP plus 10 before original departure midnight; late completion earns 30 |
| Daily record | During inclusive trip dates; accept then save today's journal or a valid expense | 10 + 5 XP, once per source trip/calendar day; expires at next midnight |
| Reflection | Ended trip; save a kit containing source preparation and a nonempty lesson | 30 XP once per actual trip; no deadline |
| Weekly kit | Accept, then create or meaningfully update a useful personal kit | 15 XP once per Monday-based calendar week; available without a trip |

Captured preparation target count never shrinks after deletion. Displayed
progress intersects recorded completion events with currently present/done
targets. Unchecking/removing an item before settlement cannot complete the task.
After settlement, deleting records cannot remove earned XP or grant it again.
Cancellation retains identity, original acceptance time, targets and deadline.

Copied preparations keep original item IDs. Reserved target IDs prevent the
same inherited checklist being accepted again; a later trip with fresh targets
can earn its own preparation award. Copies require an award from their own new
preparation or daily activity before reflection becomes available. Reconstruct
provenance from shared stable item IDs when individual shares lack the private
source map. Do not treat copy/import/load/recycle itself as a rewarded action.

Kit content identity ignores name and line order. Record seen content even when
no challenge is active, and preserve it on deletion, so identical saves and
delete/recreate do not mint new rewards. Kit application copies only reusable
todo/packing strings to fresh incomplete IDs on a different non-ended trip;
it does not copy records, expenses or completed state. A retained kit remains
editable after its source trip has been removed.

All rule time comes from the repository clock. Calendar boundaries use date
components, not elapsed 24-hour divisions. Actions before acceptance cannot
complete or award. Passport UI refreshes on midnight and foreground resume and
disposes its timer/observer. Reflection never renders an artificial deadline.

`clearAll()` retains passport/kits, account and recycle data, as stated in the
confirmation. Missing-trip challenges show an unavailable-source explanation;
they do not run against another trip. No inactivity deduction or utility lock.

## 4. Validation & Error Matrix

| Condition | Expected behavior |
| --- | --- |
| Missing `travelGrowth` in old JSON/ZIP | Empty baseline; preserve imported business data |
| Invalid enum/date/award, duplicate ID or inconsistent ledger | Reject before replacing live data |
| Invalid growth in ZIP after staging images | Existing import rollback restores images and live data |
| Locked cover selection | False; selected appearance unchanged |
| Empty kit name/items or invalid new source | Null; do not persist or reward |
| Accept stale offer / missing source | False; localized feedback |
| Prep item removed | Denominator retained; no completion from removal |
| Repeated settle/restore/recheck | No extra award |
| Daily/weekly deadline reached | Expired; previous honors unchanged |

## 5. Good / Base / Bad Cases

Good: a user prepares a trip, earns a cover, turns lessons into a kit and uses
it with fresh incomplete items for another trip. Base: an empty guest accepts a
weekly kit activity without generating sample travel data. Bad: sum historical
completed items on load, award per expense amount, or lock existing templates.

## 6. Tests Required

- `travel_growth_test.dart`: events, fixed targets/deadlines, calendar periods,
  cancellation, clock rollback, fresh copied work, content identity, covers,
  legacy/invalid JSON and private share boundaries.
- `travel_growth_backup_test.dart`: actual ZIP export/import, repeated replace,
  legacy restore, malformed ledger with image rollback, recycle/cold reload.
- `travel_passport_widget_test.dart`: guest/signed-in/Home navigation, actual
  kit edit/apply and task actions, default/target tabs, cover preview/apply/share,
  Chinese/English narrow/large text and timer disposal.
- Run full analysis/tests and debug HAP compilation. Mocked storage confirms
  serialization behavior; it does not prove device rendering or persistence on
  platforms that lack the existing native storage bridge.

## 7. Wrong vs Correct

Wrong: add experience in a widget build or infer new completion from imported
snapshot totals. Correct: a validated AppRepository mutation passes its actual
event to the pure rule service, then saves business data and the resulting
idempotent award in the same queued JSON snapshot.
