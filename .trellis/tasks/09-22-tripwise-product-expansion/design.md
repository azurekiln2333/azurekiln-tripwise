# 技术设计

## Boundaries

- Flutter domain remains centered on `AppRepository`; pages never mutate storage payloads directly.
- `models.dart` owns serializable domain records and backward-compatible defaults.
- New UI is added as focused pages/tabs and keeps `HomeShell` navigation stable.
- Native bridges remain optional. Platform-specific reminders, media and calendar operations must have no-op or manual fallbacks.
- The Node backend remains a separate repository and receives only contracts that have a client use case and smoke coverage.

## Data Model

Add versioned records with stable string IDs:

- `TripTemplate`: name, source trip metadata, copied activities, packing and default checklist.
- `TripMilestone`: trip ID, title, due date, kind, completion and optional note.
- `ExpenseShare`: expense ID, participant ID, amount or ratio, paid flag.
- `Settlement`: payer, receiver, amount, currency, status and created time.
- `TravelDocument`: kind, label, masked value, expiry, local-only flag and note.
- `EmergencyContact`: name, relationship, phone, note.
- `TripMediaRef`: trip ID, journal ID, platform URI and caption; no binary embedding in JSON.
- `SyncState`: local revision, remote revision, pending operations and last error.

Every new record has `toJson`/`fromJson`, stable IDs, safe defaults and is included in repository export/import validation. Unknown optional fields are ignored.

## Core Services

- `TripPlannerService`: derives calendar entries, detects activity/booking overlap, and creates template copies without mutating the source.
- `TripFinanceService`: calculates shares and settlements using integer cents internally; display formatting stays in UI helpers.
- `TripInsightService`: generates deterministic local suggestions from existing records; no claims of live external data.
- `SyncService`: later maps repository changes to backend requests with a local queue and idempotency keys.
- `ExternalDataProvider` interfaces: weather, map, exchange rate and ticket providers return `available/data/error` states and require explicit configuration.

## UI Flow

1. Trips tab gains a view switch for list/calendar and a template action.
2. Trip detail gains planning/prepare/finance/memories sections without removing existing tabs.
3. Profile/settings gains privacy, reminders, sync status and storage controls.
4. Every destructive action requires confirmation and every import/sync conflict is reviewable before replacement.

## Compatibility / Failure Handling

- Old exports without new keys load with empty collections.
- Invalid IDs, dates, negative amounts, duplicate records and out-of-range day indexes are rejected before assignment.
- Sensitive values are masked in list UI and excluded from short share text by default.
- External provider timeout, missing key, cancellation and offline state are user-visible and preserve local data.
- Sync never silently overwrites newer local edits; conflicts become a review list.

## Testing Strategy

- Repository tests cover model round trips, migration defaults, atomic import and persistence.
- Service tests cover overlap boundaries, copy isolation, integer-cent split rounding, settlement reduction and deterministic suggestions.
- Widget tests cover calendar/list switching, template creation, masked documents, export warnings and empty/error states.
- Backend smoke tests are extended only after a client contract consumes the endpoint.
- Run HAP build after native bridge or platform wrapper changes.

## Trade-offs

- Local-first delivers immediately and remains usable without network, at the cost of delayed real-time weather/map/order data.
- Stable IDs and explicit sync state add model complexity, but avoid a later destructive migration when cloud sync is enabled.
- Deterministic local insights are less broad than an LLM, but they are testable, private and honest when offline.
