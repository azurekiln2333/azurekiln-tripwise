# Design

## Behavior Gap And Ownership

TripDetailPage has no sightseeing catalogue view. Add TripAttractionsTab using canonical repository place resolution and the trip's scheduled activities. Keep current tab contents and add one tab after Itinerary.

Activity currently stores departureTime and arrivalTime as clock strings only. Extend Activity with optional departureDate and arrivalDate, normalized calendar dates serialized as ISO-8601. Legacy missing dates resolve to the activity day. DailyRouteEditPage owns date/time selection and validation; reusable formatting serves the existing display and sharing consumers.

## Change Boundary

- Attractions worker owns the new tab, its focused widget tests, and tab registration in TripDetailPage.
- Transport worker owns Activity fields, DailyRouteEditPage, focused transport tests and a shared timing formatter if needed.
- Integration owner updates route preview, activity detail, existing itinerary display and share service with the final transport contract.
- Main agent owns ARB translation additions and localization generation to avoid shared-file writes.
- No changes to expense behavior, maps, root navigation, network providers or unrelated work.

## Compatibility

Dates are optional for historical JSON. Activity JSON round trips retain the fields through repository copies, templates and share bundles. Shared TripPlace data must not own transport scheduling.

## Daily Projection Correction

The previous implementation displayed a complete date range only on the stored
activity's owner day. Daily views still filtered by `Trip.activitiesOf(day)`,
which is an ownership API used by repository mutations. Changing that API would
duplicate or delete transports when saving/reordering an arrival day.

Add pure daily projections to TransportScheduleService, retaining original
Activity references and IDs. Select transports whose inclusive calendar span
contains the viewed date, alongside ordinary owned activities. Display departure,
arrival or in-transit timing for that particular day. Preserve legacy ownership
behavior when dates are absent or invalid.

Changes: service and regression tests own date selection; itinerary and editor
render linked entries with navigation to the owner's editor; preview, calendar
and text share consumers use the same projection. Repository storage and
`Trip.activitiesOf` remain owner-based. No model migration, map-provider changes,
attraction changes or unrelated redesign is required.

## Daily Drag Ordering Correction

The linked-row protection in the previous follow-up excluded projected entries
from ReorderableListView. Independent persisted daily order is required to make
the same activity draggable on multiple dates while preserving one source record.

Add optional `Trip.dayActivityOrder: Map<int, List<String>>` JSON metadata with
empty legacy default. Shared day projection applies this order and ignores IDs
not applicable to the viewed day. Editing can include unscheduled owned records
to keep every source record reachable. Repository daily reorder mutates only
the day's ID order, preserving physical storage ownership and dates.

The daily editor stages a combined owner/linked ID order. New drafts obtain
stable IDs using the repository's ID allocator. Saving submits owner drafts and
the daily ID order together; linked entries never enter owner-day replacement.
Cancel drops staged order. Both itinerary editing and the daily route editor use
one sortable list with linked-row drag handles and original-record edit actions.

Data worker owns model/repository/projection and persistence tests; UI worker
owns itinerary/editor and drag/save tests. Main integrates preview place order,
reviews transfer consumers and updates task/spec verification. No traffic date
change, duplicate activities or unrelated page redesign is involved.

## Attraction Detail Map Follow-Up

The attraction detail route currently displays text and tickets but no map.
Reuse PetalMapView for located shared places and PetalPlacePickerPage for an
explicit user-selected POI. Keep a stable map viewport and localized missing,
failure and retry states. Resolve canonical coordinates and title through the
repository. Do not auto-geocode place names or display fabricated coordinates.

The repository has no coordinate-only mutation. Add
`updateActivityPlaceCoordinates(tripId, activityId, coordinates)` to validate
coordinates, resolve/migrate the shared place and persist only its positioning
fields. This avoids replacing an entire day from a detail page and preserves
canonical tickets/names and daily ownership/order. The UI worker owns the detail
page and widget tests; main owns the repository mutation/tests, localization and
task documentation. A read-only worker checks native MapKit authentication,
SDK error definitions and AGC setup. External authorization requires real AGC
configuration and an actual signed-device run; compile success is insufficient.

## Native Map Display Follow-Up

POI search works while the native map reports unavailable. Inspection finds an
optional argument mismatch: Dart omits initialCenter for an empty map, but
ArkTS checks only null and attempts Map.get on undefined. The map render queue
also discards every provider exception code, and the discovery panel never
clears map errors on a ready event. The shared Dart view drops events before
native creation completes and lacks stale-update/disposal guards.

Native worker owns PetalMapPlatformView, its factory and executable native-class
regressions. Dart worker owns the shared map widget/panel and real platform-
channel widget tests. Main integrates diagnostics, task/spec updates, full
analysis/tests and HAP build. Preserve the MapKit provider, app signing material,
place data and page navigation. Do not alter AGC credentials or invent a map.

## Attraction Editing And Route Map Presentation Follow-Up

The detail page owns read-only place and ticket display but has no content edit
action. Reuse the existing activity editor fields and validation where practical
to edit the selected original record. Repository mutations own persistence and
shared-place propagation; saving one detail must not replace unrelated day data.

Daily preview currently plans all stops with a global driving mode and divides
the screen into a header, map and fixed-height list. Replace this with a full
map Stack and a DraggableScrollableSheet. One scroll controller owns sheet/list
dragging; a visible header/handle remains reachable at its minimum extent.
Preview connectors derive from real coordinates in saved daily order, with no
provider route-planning request or invented transport coordinates.

Extend PetalMapMarker with optional positive `sequenceNumber`, passed through
the platform codec. The route page assigns overall row index + 1 to located
markers. The native adapter draws readable blue numbered markers using the
installed SDK's bitmap support; unnumbered markers retain normal behavior.
Selection/marker tags continue using Activity IDs. Keep lifecycle protections
from the map display fix. The application theme defines the primary blue;
native map accents use the corresponding blue while semantic colors remain.

Ownership: attraction worker owns detail editing and its focused tests; route
worker owns preview layout/connectors and its tests; native worker owns marker
payload/drawing and native tests. Main owns theme/localization integration,
task/spec documentation, full checks, HAP build and authorized device checks.
Do not change app navigation, transport scheduling/order persistence, signing
material or unrelated dirty work. No commit or push is requested.

## Discover Default Map Follow-Up

The previous `DiscoverPage` started in catalogue mode and created the map only
after its app-bar toggle was pressed. The destination cards describe places,
regions and suggested days; they are not `Trip` or `TripTemplate` records. The
user offered removal or moving them into a self-built/example itinerary split.
Choose the direct-removal option because moving them would present catalogue
entries as complete itineraries. Keep their underlying data in `AppRepository`
for the map destination selector, home search and destination detail navigation.

`DiscoverPage` becomes one map/search page. `HomeShell` keeps its IndexedStack,
but mounts Discover only on first tab activation; otherwise the default map
would start native view creation and featured searches while Home is showing.
Once visited, the map remains mounted so tab switching retains selection and
search state. No trip/template persistence, root navigation or provider bridge
changes are required.

## Earlier Debugging Retrospective

The root cause was an implicit same-day assumption: Activity stored only clocks,
so an overnight endpoint could not be represented. The earlier picker task's
scope included HH:mm selection but no calendar dates. Regression coverage now
traces dates through editor save/reopen, manually reconstructed repository
activities, backups, templates and display/share consumers. The executable
contract is recorded in frontend quality guidelines.

The follow-up exposed a change propagation and test coverage gap: the first
tests checked full date text inside the owner day's tile but did not verify an
arrival-day route. Regression assertions now scope endpoint clocks to separate
day sections and verify linked edit/save/delete without duplicating records.

The next follow-up exposed an ordering gap: linked display was protected from
owner replacement by placing it outside the sortable list. That also prevented
valid daily reordering. Daily ID metadata separates visual order from source
ownership. Regression tests now drag the actual handles and verify persistence,
cancel behavior and unchanged transport identity/dates across days. Preview and
transfer consumers use the same saved order so sorting remains visible beyond
the editor.
