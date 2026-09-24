# Design

## Data Contract

Add a per-trip `TripPlace` catalog for reusable location and sightseeing entities. Each daily `Activity` keeps its route-specific fields and an optional `placeId` reference. `TripPlace` owns shared name, type, location tag, description/address, and optional ticket information. `TicketInfo` owns:

- `double? price` and `String currency` (default `CNY`). Price is informational and is not included in trip expense totals.
- `DateTime? validFrom` and `DateTime? validUntil` for an optional validity range.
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

## Compatibility And Scope

All new JSON fields are optional. Legacy route data is preserved and migrated without automatic name-based merging. No network ticket lookup, QR decoding, booking integration, or expense creation is included.
