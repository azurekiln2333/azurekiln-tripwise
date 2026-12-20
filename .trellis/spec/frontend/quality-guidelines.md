# Quality Guidelines

> Code quality standards for frontend development.

---

## Overview

<!--
Document your project's quality standards here.

Questions to answer:
- What patterns are forbidden?
- What linting rules do you enforce?
- What are your testing requirements?
- What code review standards apply?
-->

Tripwise is a local-first Flutter application. New features must remain usable
without a configured backend or third-party credentials.

---

## Forbidden Patterns

<!-- Patterns that should never be used and why -->

- Do not render fabricated weather, maps, prices, live exchange rates, or
  booking data. Show an unavailable/manual state until a real provider exists.
- Do not store media bytes in the JSON backup. Store a `MediaReference` URI or
  platform media identifier only.
- Do not expose travel documents or emergency contacts in normal share text or
  the default trip share bundle. Sensitive export requires an explicit warning.
- Do not mix currencies in totals or settlement calculations. Currency amounts
  must remain grouped by their code until a recorded manual rate is explicitly
  applied.

---

## Required Patterns

<!-- Patterns that must always be used -->

- New model fields must have a default in `fromJson` so older backups remain
  importable.
- Repository mutations go through `AppRepository`, call `notifyListeners`, and
  persist through its existing storage bridge.
- A `showDialog` result can complete before its exit animation removes the
  dialog's text field. Do not dispose a caller-owned `TextEditingController`
  immediately after awaiting `showDialog`; use a dialog-owned controller or
  `TextFormField(initialValue:, onChanged:)`. Exercise confirm and reopening in
  widget tests for reusable input dialogs.
- Derived behavior belongs in a pure service such as `TripShareService` or
  `TripIntelligenceService`, using real model data rather than UI-only copies.
- Import paths validate the complete payload before replacing or appending data.
  Trip share imports must never overwrite an existing trip ID.
- Local intelligent suggestions state their source and expose user-triggered
  actions. They must not silently modify a trip.

## Scenario: Shared App Places And Attraction Tickets

### 1. Scope / Trigger

`AppRepository.places` stores reusable location, sightseeing, accommodation,
food and shopping entities across all trips. Daily
`Activity.placeId` references a shared entity while time, note, and completion
state stay on the daily activity. Ticket details belong to the shared
sightseeing `TripPlace` and cross the route editor, `AppRepository`, local JSON
persistence, local image storage, ZIP backup, and itinerary display.

### 2. Signatures

- `AppRepository.places: List<TripPlace>` and `Activity.placeId: String?`
- `AppRepository.placeFor(Activity)` resolves the shared entity.
- `AppRepository.placesForTrip(Trip)` selects entities for a single-trip share.
- `Trip.attractionPlaceIds` keeps unscheduled sightseeing places attached to a
  trip without creating a daily activity. Daily route reuse retains the same
  `TripPlace.id`; trip copies, backups and shares preserve this list.
- `Trip.legacyPlaces` temporarily reads old nested `places` for migration.
- `TripPlace.ticketInfo: TicketInfo?`
- `TicketInfo.copy()`, `TicketInfo.toJson()`, and `TicketInfo.fromJson(...)`
- `AppRepository.saveDayActivities(...)` keeps place data shared while saving
  per-day activity fields independently.
- `AppRepository.updateActivityPlaceCoordinates(tripId, activityId, coordinates)`
  validates and persists shared position fields without replacing day activities.
- `AppRepository.saveActivityDetails(tripId, details, {coordinates}) -> bool`
  saves one existing place activity. `DailyRouteEditPage.activityId` selects the
  single-record form used by the detail page's edit action.
- `AppRepository.addTripAttraction(tripId, name:, address:, coordinates:)`
  returns the canonical `TripPlace`; a nonempty matching Petal POI ID reuses an
  existing sightseeing place and attaches its ID to the trip once.
- `AppRepository.scheduleTripAttraction(tripId, placeId, dayIndex) -> Activity?`
  schedules an attached sightseeing place and returns the existing visit if the
  same place is already on that day.
- `PlaceLocationMap` renders canonical coordinates and accepts a persistence
  callback for picker results. Activity and unscheduled attraction details use
  the same stale-event, error and retry behavior.

### 3. Contracts

- Backup version 3 stores the canonical `places` array at the app root. Old
  nested trip/template catalogues and activities without `placeId` migrate on
  repository load/import. Each legacy place gets a stable ID; never merge by
  display name. Conflicting legacy IDs with different payloads get new IDs and
  their activity references are remapped before persistence.
- Deleting a trip retains shared places. `clearAll()` clears the user catalogue.
- Single-trip share version 1 adds an optional `places` sidecar containing only
  referenced entities, including unscheduled trip attractions; old nested
  catalogues remain importable. Imports must not overwrite existing place data
  when IDs conflict, and must remap `attractionPlaceIds` with the sidecar IDs.
- New-format ticket JSON is nested under `TripPlace.ticketInfo`, with `price`,
  `currency`, `validFrom`, `validUntil`, and relative `photoPaths` fields.
- Missing ticket data loads as `null`; missing currency defaults to `CNY`.
- Dates use ISO-8601 strings. Empty ticket objects are omitted from JSON.
- Historical `redemptionCode` and `attachmentUri` values remain readable and
  round-trip, but are not shown or edited by the new UI.
- `photoPaths` contains only safe relative paths like
  `images/<generated-name>`. Image bytes live in the app sandbox, never in the
  JSON document.
- ZIP backups include every referenced image alongside JSON. Import validates
  paths and stages image restoration before replacing app data.
- After successful persistence, clean only image files that are not referenced
  by any global place, trip or template. Keep images on saved places even when
  no itinerary currently references them. Do not clean after a failed state read.
- Activity shared-field snapshots allow standalone copies and older clients to
  read data. Canonical updates refresh snapshots everywhere. Never restore a
  cleared ticket from a stale activity snapshot during normal saves.
- Ticket price is informational and does not enter trip expense totals.
- Place details render PetalMapView using the canonical shared place marker and
  center. Missing positions require explicit POI selection; do not auto-geocode
  names or invent coordinates. Position changes preserve names, addresses,
  tickets, activity ownership/daily fields and per-day ordering.
- Detail map failures remain visible with retry. Bind callbacks to immutable
  map identity (place ID, coordinates and revision) so old map errors or ready
  events cannot change a replacement map's state.
- Map-selected sightseeing places may reuse a global place only when their
  nonempty Petal POI IDs match. A matching display name alone never merges
  records. Cross-trip reuse requires confirmation because editing canonical
  details affects both trips. Reusing a place preserves its existing canonical
  details and avoids duplicate trip attachments; manual attractions retain
  separate IDs until explicitly resolved.
- Scheduling validates the trip, attached sightseeing place and in-range day,
  then creates one activity with the existing `placeId` and shared-field
  snapshot. A repeated request for the same place/day returns the existing
  activity without writing again. Date selection is limited to the trip range.
- Single-record detail editing reuses existing fields, picker and ticket
  validation with detached draft controllers. It has no add/reorder/type-change
  actions. Cancel must leave canonical and daily data unchanged.
- Detail save resolves the current original activity and canonical place by ID.
  Preserve original activity/place identity, owner day, type and completion.
  Replace only this activity, update canonical shared fields and coordinates,
  then use the existing notification/persistence path to refresh shared snapshots.
  Preserve unrelated activities, other visits' daily fields and daily order.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Existing activity has no `placeId` or trip has no `places` key | Add a stable one-to-one place record without changing activity data |
| Two legacy activities share a title | Keep them as separate places unless an explicit shared ID exists |
| Two legacy catalogues reuse an ID with different payloads | Preserve both records and remap the second catalogue's references |
| Global catalogue has duplicate IDs on backup import | Reject the payload before replacing app data |
| A trip is deleted | Keep global places and their photos available for other trips |
| All new ticket fields are empty | Save as `null` and omit the JSON key |
| Non-empty price is invalid, negative, or non-finite | Block route save and show field feedback |
| Validity picker is cancelled | Keep the existing date range |
| Photo is removed but referenced by another record | Keep its local image file |
| Photo has no references after a successful save | Remove its file from the app images directory |
| ZIP has an unsafe path or invalid JSON | Reject it without replacing existing data |
| Stored date is not valid ISO-8601 | Deserialization fails consistently with other strict date fields |
| Detail source no longer exists or title is blank | Return false without restoring or replacing records |
| Detail coordinates are nonfinite or outside valid ranges | Reject before mutating saved state |
| Detail form is cancelled | Retain shared place and every daily record |
| Map POI already attached to this trip | Return the same place and do not add a duplicate ID |
| Same POI in another trip | Attach the existing shared sightseeing place without replacing its details |
| Schedule on an invalid day or with an unattached/non-sightseeing place | Return null without changing the trip |
| Schedule the same place on the same day twice | Return its existing activity without a second record |

### 5. Good / Base / Bad Cases

- Good: activities in two different trips reference one sightseeing place and share ticket
  data while retaining different times and notes.
- Base: legacy activities without place references remain readable and keep all
  prior fields.
- Bad: a negative price is saved, two same-named legacy places are conflated,
  or image bytes are embedded in JSON.
- Good: a map-picked museum remains one canonical place across trips and one
  activity per scheduled day; an unscheduled visit shows its saved marker.
- Bad: selecting the same provider POI creates duplicate catalogue entries, or
  scheduling an unattached place mutates another trip.

### 6. Tests Required

- Assert place references and ticket JSON round-trip with multiple photo paths.
- Assert a legacy trip migrates without changing activity fields or merging names.
- Assert repository day-save shares canonical place details but not daily fields.
- Assert cross-trip reuse, template references and share-bundle collision remaps.
- Assert root-level version 3 backup round trips preserve unreferenced places.
- Assert cleared ticket photos are not restored from stale activity snapshots.
- Assert ticket details render only for sightseeing places.
- Assert invalid prices block save and JSON contains paths but no image bytes.
- Assert ZIP round-trip restores referenced photos and cleanup respects shared refs.
- Exercise direct detail edit/save/cancel and blank title on narrow/enlarged text
  layouts. Assert shared propagation across trips/templates, other daily fields,
  source identity/day/completion, record count, daily order and persistence.
- Assert POI-ID reuse across trips, same-name/different-POI separation,
  schedule idempotence and invalid-day rejection. Exercise unscheduled map
  display, picker, date cancellation, saved visit navigation and transfer.

### 7. Wrong vs Correct

#### Wrong

Treat copied activity fields as canonical place or ticket identities, merge
legacy places only by name, or put image bytes in JSON.

#### Correct

Keep identity and ticket details on `TripPlace` in the app catalogue, use optional `Activity.placeId`
references, store safe relative image paths, and put binaries only in ZIP
backups. This keeps daily schedule fields independent and old JSON readable.

When adding a mapped attraction, reuse a known sightseeing Petal POI after
confirmation instead of creating another `TripPlace`. Attach its existing ID,
then create only the visit record for the selected day. Locating an already
saved manual attraction does not merge it with other catalogue records.

---

## Scenario: Expense Details, AA Status, And Receipt Images

### 1. Scope / Trigger

Expense editing crosses the budget UI, `Expense` JSON, finance calculations,
`AppRepository`, local image storage, and ZIP backup. Keep legacy expenses
readable and bind each AA confirmation to the exact share it confirms.

### 2. Signatures

- `Expense.transactionAt: DateTime?`, `transactionNumber: String?`,
  `merchantOrderNumber: String?`, and `receiptPhotoPath: String?`
- `ExpenseAllocation.settled: bool`
- `AppRepository.updateExpense(String tripId, Expense updated)`
- `AppRepository.setExpenseAllocationSettled(String tripId, String expenseId, String member, bool settled)`
- `TripFinanceService.budgetSummary(Trip)` returns
  `ExpenseBudgetSummary.selfPaidByCurrency`, `.othersPaidByCurrency`, and
  `.outstandingByCurrencyAndMember`; values are integer cents.
- `TripFinanceService.myShareCents(Expense)` returns the current user's share
  in integer cents. `budgetSummary` also returns `.myShareByCurrency` and
  `.myShareByCurrencyAndCategory`, both grouped by normalized currency.

### 3. Contracts

- Missing detail fields load as `null`; `receiptPhotoPath` stores one safe
  relative `images/<generated-name>` path, never image bytes.
- Missing legacy `settled` defaults to true for the payer's share and false for
  other members. An empty allocation list means “not shared”; editing unrelated
  expense details must keep it unshared.
- `updateExpense` preserves settlement only when the effective payer and the
  member's amount in cents remain unchanged. New or changed shares use the
  payer default; editing transaction metadata alone preserves statuses.
- Budget values have no currency field and are treated as CNY. Compare budget
  progress with CNY expenses; group payments and unsettled shares by currency
  without silent conversion.
- For a shared expense, the current user's consumption is the sum of allocation
  amounts whose member is `我`, regardless of whether that share is settled.
  For an expense with no allocations, the payer bears the full amount; it counts
  toward `我` only when the payer is `我`.
- Personal category amounts use the same per-expense share as the personal total.
  For each currency, the category amounts sum to the personal total; currencies
  are never merged or converted.
- After a successful JSON write, image cleanup must include expense receipts,
  ticket photos, and trip media across every trip. Keep files still referenced
  anywhere. ZIP export/import includes safe `images/...` paths found in JSON.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Legacy expense lacks new keys | Preserve existing amount, payer, category, currency, and allocations |
| Legacy allocation lacks `settled` | Default payer share to settled and other shares to unsettled |
| Expense has no allocations | Keep AA absent until the user selects members |
| Title or amount is invalid | Block save and keep the expense unchanged |
| Payer/member share basis changes | Reset statuses that no longer identify the same share |
| Receipt is removed but another record references it | Keep the local file |
| Receipt loses its last reference after successful save | Delete it from app `images` |
| ZIP references a missing or unsafe image | Reject restore without replacing current data |

### 5. Good / Base / Bad Cases

- Good: editing a transaction number preserves AA confirmations; changing a
  member's share resets statuses that no longer refer to that share.
- Base: adding a receipt to a legacy non-AA expense leaves it unshared.
- Bad: sum foreign currencies against a CNY budget, turn empty allocations
  into payer-only AA, or delete an image still referenced by a ticket.

### 6. Tests Required

- Assert detail and settlement JSON round-trip, legacy payer defaults, and empty
  allocations.
- Assert payment and outstanding summaries group by currency.
- Assert personal shares include allocations assigned to `我` regardless of
  settlement state, and unshared expenses are attributed to their payer.
- Assert personal category amounts sum to the personal total for each currency.
- Assert `updateExpense` preserves unchanged shares and resets changed shares.
- Assert ZIP round-trip and cleanup when another trip or ticket shares an image.
- Assert budget editing, detail navigation, member re-selection, and receipt
  add/replace/remove states in widget coverage.

### 7. Wrong vs Correct

#### Wrong

Sum USD and CNY against the CNY budget, initialize every empty allocation list
with the payer, or delete a receipt before new JSON state is saved.

#### Correct

Use CNY expenses for budget progress, retain empty allocations as “not shared”,
and clean images after persistence by checking every saved reference.

## Scenario: Cross-Day Transport And Trip Attractions

### 1. Scope / Trigger

Transport dates cross the route editor, Activity JSON, repository day saves,
trip copies/templates and schedule display/share paths. The attractions tab
derives its list from the current trip's scheduled activities.

### 2. Signatures

- `Activity.departureDate` and `Activity.arrivalDate`: optional calendar dates.
- `TransportScheduleService.departureDate(trip, activity)` and
  `arrivalDate(trip, activity)` resolve legacy dates.
- `TransportScheduleService.endpoint(trip, activity, departure: ..., locale: ...)`
  and `format(trip, activity, locale: ...)` own date-aware display.
- `AppRepository.addActivity(...)` and `saveDayActivities(...)` retain both dates.
- `TransportScheduleService.activitiesForDay(trip, dayIndex)` returns original
  Activity references for that day's visible schedule in persisted daily order.
  `includeOwned: true` also keeps out-of-span owner records reachable in editors.
- `TransportScheduleService.formatForDay(trip, activity, dayIndex, l10n: ...)`
  returns departure, arrival or in-transit timing for the viewed day.
- `Trip.dayActivityOrder: Map<int, List<String>>` stores activity IDs per day.
- `AppRepository.reorderDailyActivities(tripId, dayIndex, oldIndex, newIndex)`
  changes only daily order metadata. `saveDayActivities(..., activityOrder: ...)`
  saves owner drafts and the combined daily order together.
- `AppRepository.newActivityId()` gives new editor drafts stable identities.

### 3. Contracts

- Dates normalize with `withoutTime()` and serialize as optional ISO-8601 keys.
  Missing legacy dates resolve to the activity's trip day; do not silently infer
  an arrival date from a clock that is earlier than departure.
- Transport editor picks dates and clocks independently. Explicit dates survive
  JSON backup, share bundle and reopening. Cross-day display includes each date.
- Daily itinerary, editor links, route preview, calendar, today actions and text
  shares project transports onto their inclusive departure-to-arrival span.
  Departure/arrival days show their own endpoint; intermediate days show in
  transit. Explicit date spans determine display even when different from owner
  `dayIndex`; invalid reversed spans use the legacy owner-day fallback.
- `Trip.activitiesOf(dayIndex)` selects stored ownership and stays unchanged.
  Owner replacement/delete logic must never use projected schedule indexes.
  Arrival-day editor links open the original owner editor and are not copied
  into owner drafts. All visible segments retain the same Activity ID.
- Daily itinerary editing and route editing use one sortable list containing
  owned and linked activities. Each day has independent order; dragging arrival
  or intermediate-day transport never changes dates, ownership, source record
  count or another day's order. Linked rows retain the original-record edit action.
- Route editing stages the combined ID order separately from owner drafts.
  New drafts get stable IDs before dragging. Saving passes only owner payloads
  to day replacement and saves the combined order in the same mutation.
  Cancelling discards staged edits and order. Returning from linked source
  editing preserves the current owner's unsaved drafts and staged order.
- Missing daily-order JSON defaults to an empty map. Ignore stale or duplicate
  IDs and append unspecified applicable activities in stable storage order.
  Repository mutations prune removed or no-longer-applicable IDs. Copy, backup,
  share and template paths retain independent copies of daily order lists.
- Preview, calendar and text shares consume the ordered daily projection.
  Preview transport and place rows share that order; map route points use its
  place order without inventing coordinates for transport.
- Editing or deleting the original updates every projected day on the next
  repository notification. Completion/share statistics still count one activity.
- Move/swap/pace changes and trip start-date changes shift both explicit dates
  by the same calendar-day offset. Copies/templates shift dates to their new
  start while retaining the span and preserving the source.
- Calendar shifts use date components, not elapsed local hours, to avoid DST
  truncation. Transport schedule belongs to Activity, never shared TripPlace.
- Attractions resolve canonical place fields and group by place ID. An activity
  without a place ID retains its own identity; never deduplicate by name.
- Only sightseeing scheduled in the current trip appears in the attractions tab.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Dates absent in old JSON | Read as null and display relative to the activity day |
| Departure today 22:00, arrival tomorrow 06:00 | Save and reopen both dates/clocks |
| View tomorrow's route | Show the same transport with arrival 06:00 |
| A journey includes intermediate dates | Show one in-transit segment on each intermediate trip day |
| Save arrival-day route | Keep original transport and do not store a second record |
| Drag transport on arrival or intermediate day | Save only that day's order without changing source dates or ownership |
| Cancel after dragging in route editor | Keep the persisted order unchanged |
| Add or remove owner drafts around a linked transport | Keep stable IDs and save only surviving owner drafts |
| Daily order contains deleted, duplicate or out-of-span IDs | Ignore them and retain stable fallback order |
| Arrival date/time precedes departure | Block editor save and show field feedback |
| Nonempty clock is malformed or out of range | Block editor save |
| Date/time picker cancelled | Retain the draft value |
| Shared attraction visited on several days | One row with all unique visit dates |
| Different place IDs share a name | Separate rows |

### 5. Good / Base / Bad Cases

- Good: a two-night journey retains its dates through template reuse and sharing.
- Base: an old same-day transport stays readable with optional date fields absent.
- Bad: compare only clock strings, drop dates in manual Activity reconstruction,
  or reuse source transport dates when copying a trip to a new month.

### 6. Tests Required

- Cover model JSON/legacy defaults, repository save/backup/share round trips,
  copy/template relocation and day/start-date shifts.
- Widget tests must exercise next-day and multi-day picker/save/reopen behavior,
  invalid arrival ordering and narrow layouts.
- Assert dated endpoints in itinerary/detail/route preview and both text shares.
- Assert departure and arrival in their respective day sections, intermediate
  days, date-bound exclusions, no cloning, arrival-day save and edit/delete
  propagation. Test owner reachability when display dates differ.
- Use actual pointer drags in both editing surfaces; assert independent daily
  order, source ownership/dates/count, save/reopen and cancel behavior.
- Cover new/removed drafts, linked source edit/return with unsaved drafts,
  stale-order cleanup, legacy defaults and deep copies through transfers.
- Assert preview, calendar and both text shares respect the saved daily order,
  including preview place coordinates passed to itinerary connectors.
- Assert attraction identity, canonical fields, trip scoping and detail navigation.

### 7. Wrong vs Correct

Wrong: store only `22:00` and `06:00`, or add date controls without passing dates
through `saveDayActivities`.

Correct: retain separate calendar dates alongside clocks, validate combined
endpoints, and use shared daily selection/formatting across display consumers.
Keep mutation ownership independent from daily projections.
Store daily ID order separately so every visible segment can be dragged without
copying or moving the transport record.

## Scenario: Petal Map Platform Events

- `PetalMapView` subscribes before native creation. Cache the latest early status
  by view ID until creation binds that ID, then replay only its status. Bound the
  cache to 16 IDs and clear it after binding or disposal.
- Guard asynchronous update failures with mounted state, view ID and request
  version. A newer update or native ready/error event supersedes earlier pending
  failures; disposal invalidates every pending result.
- Discovery map error state is independent of POI search results. Successful
  search must retain an unresolved map error; native ready clears that error.
- Regression tests use the actual `OhosView`, platform creation/update channels
  and native `mapStatus` events. Delay replies to exercise early events,
  superseded failures and disposal. Use `TargetPlatformVariant` for HarmonyOS
  tests rather than retaining a global platform override between tests.
- Test discovery recovery by performing another actual POI search while a map
  error is visible, retaining both results and error, then sending native ready.
- `DiscoverPage` opens directly on `PetalPlacesMapPanel`. The former destination
  cards and map/catalog toggle are not part of this screen. Keep destination
  catalogue data available to the map selector and existing home search/details;
  catalogue entries are not complete trip templates.
- `HomeShell` mounts Discover only after its first visit so app startup does not
  initialize the native map or start featured POI searches offstage. Keep the
  visited page in `IndexedStack` so switching tabs preserves its map/search state.

## Scenario: Daily Route Map And Order Sheet

### 1. Scope / Trigger

Daily preview displays existing itinerary data, location markers and transport
timing together. Sheet gestures must not change persisted order or disrupt map
interaction, and marker numbering must agree across Dart/native boundaries.

### 2. Signatures

- `DailyRoutePreviewPage(tripId, dayIndex)` uses the ordered daily projection.
- `PetalMapMarker.sequenceNumber: int?` is the overall route row index plus one.
- `PetalMapView.bottomInsetPixels: double` defaults to zero.
- `DraggableScrollableSheet` and its route-list `ScrollController` share scrolling.

### 3. Contracts

- The map fills the page body behind the sheet. The sheet has collapsed,
  intermediate and expanded extents, a reachable drag handle/header and icon
  controls with localized tooltips. Measure header height for narrow/large text.
- Daily preview has no driving/walking/cycling selector or `planRoute` request.
  Connect real located points in stored order to represent itinerary sequence;
  do not invent road paths, travel metrics or transport coordinates.
- Use the same route row list for marker and tile numbering. Transport and
  unlocated rows consume numbers, so visible map numbers can contain gaps.
- Header dragging and list scrolling must not rebuild/update the native map.
  The stable initial sheet obstruction is converted to physical pixels with
  device pixel ratio; do not send new map configuration on every drag frame.
- Map selection and list selection share original activity IDs. Transport
  details retain daily endpoint timing; missing locations retain their edit path.
- Map errors remain retryable and clear on native ready. Revision-bound callbacks
  cannot update the replacement map after retry.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Day contains transport then located place | Place marker has row number 2 |
| Some places have no coordinates | Retain their rows/edit actions; draw only real markers/connectors |
| No mapped places | Show empty/missing-position state and keep the sheet usable |
| Drag sheet or scroll expanded list | Keep native update count and saved data unchanged |
| Map retry replaces view | Ignore callbacks from the previous revision |

### 5. Good/Base/Bad Cases

- Good: the route list includes a cross-day arrival and marker numbers match
  the remaining located rows, while the expanded sheet scrolls to the last item.
- Base: one located place displays its marker without any planning request.
- Bad: renumber only mapped points or reinitialize/refocus the map while dragging.

### 6. Tests Required

- Use actual header/list gestures to collapse, expand and scroll to a late row.
- Exercise icon controls, native marker events, list selection, retry and edit.
- Assert map fills its parent, numbering gaps agree, connectors respect stored
  order and no provider planning or drag-time update is invoked.
- Check 320px Chinese/English and enlarged landscape layouts; build HAP and
  inspect native numbered pins and sheet composition on a connected device.

### 7. Wrong vs Correct

Wrong: render only mapped places and assign consecutive numbers separately, or
request driving directions for all saved transport activities.

Correct: derive markers, connectors and sheet rows from one ordered itinerary;
use overall row numbers and keep transport timing as original schedule data.

## Scenario: Trip Recycle Bin

- Archive a complete trip and its referenced shared places under the app
  `filesDir/recycler_bin` before removing it from active trips. A failed archive
  write must leave the trip active.
- Restore through `AppRepository` so generated and manual trips use the same
  data path. Persist the restored trip before removing its archive file.
- Include recycled trip and place image references in unused-image cleanup.
  Damaged recycle files must remain on disk and must block startup image cleanup.
- Keep permanent deletion explicit and limited to a recycle-bin action.

## Scenario: Trip Status And Departure Countdown

### 1. Scope / Trigger

Home summaries, trip cards and repository grouping must agree on whether a trip
has started or ended. Departure day offsets alone cannot determine trip status.

### 2. Signatures

- `TripStatus { upcoming, ongoing, ended }`
- `Trip.statusOn(DateTime date)` compares calendar dates; `Trip.status` uses now.
- `countdownLabel(Trip trip, AppLocalizations l10n)` renders the shared status.

### 3. Contracts

Start and end dates are inclusive. Ignore time components when classifying a
trip. Status is derived, never persisted. `AppRepository.upcomingTrips` retains
both upcoming and ongoing trips; `nextUpcomingTrip` selects the earliest start
among them. Only upcoming trips use departure countdown text or numeric values;
ongoing trips use localized current-trip labels throughout Home.

### 4. Validation & Error Matrix

| Today | Status / presentation |
|---|---|
| Before start | Upcoming / positive departure countdown |
| Start through end, including both endpoints | Ongoing / active card style |
| After end | Ended / history and past card style |
| Single-day trip on its date | Ongoing for the entire day |

### 5. Good / Base / Bad Cases

Good: yesterday-to-tomorrow stays ongoing. Base: tomorrow retains its departure
label. Bad: yesterday-to-today becomes ended just after midnight today.

### 6. Tests Required

`test/trip_status_test.dart` covers fixed midnight boundaries, single-day trips,
repository selection, Chinese/English Home and list labels, active card colors,
positive future countdowns and absence of negative-day hints.

### 7. Wrong vs Correct

Wrong: `daysUntilStart < 0` means ended, or compare `endDate` with a full timestamp
in card styling. Correct: use `Trip.status` for text, grouping and styling, and
render a departure countdown only for an upcoming trip.

## Testing Requirements

<!-- What level of testing is expected -->

- Run `flutter analyze`, `flutter test --no-pub`, and `git diff --check` before
  committing frontend changes.
- Add unit tests for serialization round trips, invalid imports, calculations,
  and pure service decisions.
- Add widget coverage for new user-visible states and action entry points.
- Test empty, legacy, malformed, duplicate-ID, sensitive, and multi-currency
  cases where applicable.

---

## Code Review Checklist

<!-- What reviewers should check -->

- Confirm the data flow is `UI -> AppRepository -> StorageBridge` and derived
  services do not own persistent state.
- Confirm new fields round-trip through JSON and default safely for legacy
  payloads.
- Confirm share/export boundaries do not leak sensitive fields or media bytes.
- Confirm every executable suggestion has a visible user action and a test.
- Confirm no generated build artifacts, fake provider data, or unrelated
  navigation changes are included.
