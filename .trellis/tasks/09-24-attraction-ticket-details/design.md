# Design

## Data Contract

Add a per-trip `TripPlace` catalog for reusable location and sightseeing entities. Each daily `Activity` keeps its route-specific fields and an optional `placeId` reference. `TripPlace` owns shared name, type, location tag, description/address, and optional ticket information. `TicketInfo` owns:

- `double? price` and `String currency` (default `CNY`). Price is informational and is not included in trip expense totals.
- `DateTime? validFrom` and `DateTime? validUntil` for an optional validity range.
- `bool requiresReservation` and nullable/non-negative `int reservationLeadDays` for optional advance booking requirements. Missing legacy fields mean no advance reservation is recorded.
- `List<String> photoPaths` of relative `images/<safe-name>` paths stored in the app sandbox.
- Legacy `redemptionCode` and `attachmentUri` fields remain deserializable and round-trip for existing user data, but are not editable or displayed in the new UI.

Serialize shared entities under `Trip.places`; activity references use `placeId`. Serialize `TicketInfo` under sightseeing `TripPlace` only. Missing `places` and `placeId` in old data are migrated additively: each existing location/sightseeing activity receives its own stable place ID, with no title-based deduplication. Legacy activity ticket data is copied into that place before activity JSON stops emitting the legacy child. Do not persist a new empty `TicketInfo`.

## Data Flow

Daily route form -> `_ActivityDraft` -> `Activity.placeId` / `TripPlace` -> `AppRepository.saveDayActivities` -> `Trip.toJson` -> existing local storage bridge. Place identity and ticket details are shared; each route occurrence retains its own time, note, and done state.

The photo picker copies selected media into `filesDir/images`; JSON stores only relative paths. ZIP backup combines the regular state JSON with referenced image files at those same relative paths. ZIP import validates entries, restores image files, then applies the JSON. Existing JSON clipboard export/import stays supported for backups without binary media.

## UI

- Show shared-place ticket fields only for sightseeing entities.
- Use a decimal numeric field for price, a currency code field defaulted to CNY, and a date-range picker. Add one photo section supporting multiple images; do not show a redemption-code row.
- Let a daily route add an existing place as another occurrence. Shared place fields follow the reference; time and note remain per occurrence.
- Invalid non-empty or negative prices prevent saving and produce visible feedback.
- Keep empty ticket metadata absent and preserve an existing date range when the picker is cancelled.
- Display price, validity, and photo previews/count in the itinerary card without changing budget calculations.
- Add a `门票预约` tab immediately after `行程单`. Derive one display row per sightseeing occurrence from the daily route; use `trip.startDate + activity.dayIndex` as the visit date and calculate the booking deadline by subtracting the shared place's lead days.
- Keep all ticket-bearing sightseeing occurrences visible in the tab. Show a deadline and calendar action only when advance reservation is enabled.
- Add a Flutter `SystemCalendarBridge` and an ArkTS MethodChannel handler using `calendarManager.editEvent`. The native system event editor receives a prefilled all-day event on the booking deadline with a 9:00 AM reminder; saving remains an explicit system-calendar confirmation.
- Do not request calendar read/write permissions or inspect existing calendar entries. Map native API cancellation, unsupported capability, and failures into explicit Flutter results.

## Compatibility And Scope

All new JSON fields are optional. Legacy route data is preserved and migrated without automatic name-based merging. System calendar entries are user-owned snapshots: changing a trip date or lead time does not modify or remove an event already saved in the system calendar. No network ticket lookup, QR decoding, booking integration, or expense creation is included.

## Platform Evidence

- The installed HarmonyOS SDK exports `@kit.CalendarKit` and `calendarManager.editEvent(Event)`, available since API 12. The project compatible SDK is 5.1.0(18), so the API is within the declared compatibility level.
- The edit page returns a positive event ID when saved and a negative value when cancelled. It does not require calendar read/write permissions; direct insertion through a Calendar object is a separate permissioned path and is not used.
- `Event.isAllDay`, `startTime`, `endTime`, and `reminderTime` support a date-only booking deadline with a 9:00 AM reminder.
- The feature is HarmonyOS-specific. Other Flutter targets receive an explicit unsupported result until they have a platform adapter.
