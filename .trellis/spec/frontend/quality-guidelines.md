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
- Derived behavior belongs in a pure service such as `TripShareService` or
  `TripIntelligenceService`, using real model data rather than UI-only copies.
- Import paths validate the complete payload before replacing or appending data.
  Trip share imports must never overwrite an existing trip ID.
- Local intelligent suggestions state their source and expose user-triggered
  actions. They must not silently modify a trip.

## Scenario: Shared Trip Places And Attraction Tickets

### 1. Scope / Trigger

`Trip.places` stores reusable location and sightseeing entities. Daily
`Activity.placeId` references a shared entity while time, note, and completion
state stay on the daily activity. Ticket details belong to the shared
sightseeing `TripPlace` and cross the route editor, `AppRepository`, local JSON
persistence, local image storage, ZIP backup, and itinerary display.

### 2. Signatures

- `Trip.places: List<TripPlace>` and `Activity.placeId: String?`
- `Trip.placeFor(Activity)` resolves the shared entity.
- `TripPlace.ticketInfo: TicketInfo?`
- `TicketInfo.copy()`, `TicketInfo.toJson()`, and `TicketInfo.fromJson(...)`
- `AppRepository.saveDayActivities(...)` keeps place data shared while saving
  per-day activity fields independently.

### 3. Contracts

- Missing `Trip.places` / `Activity.placeId` loads from legacy activity data.
  Each legacy place activity gets a stable ID; do not merge by display name.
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
  by any saved trip. Do not clean after a failed or malformed state read.
- Ticket price is informational and does not enter trip expense totals.

### 4. Validation & Error Matrix

| Condition | Behavior |
|---|---|
| Existing activity has no `placeId` or trip has no `places` key | Add a stable one-to-one place record without changing activity data |
| Two legacy activities share a title | Keep them as separate places unless an explicit shared ID exists |
| All new ticket fields are empty | Save as `null` and omit the JSON key |
| Non-empty price is invalid, negative, or non-finite | Block route save and show field feedback |
| Validity picker is cancelled | Keep the existing date range |
| Photo is removed but referenced by another record | Keep its local image file |
| Photo has no references after a successful save | Remove its file from the app images directory |
| ZIP has an unsafe path or invalid JSON | Reject it without replacing existing data |
| Stored date is not valid ISO-8601 | Deserialization fails consistently with other strict date fields |

### 5. Good / Base / Bad Cases

- Good: two daily activities reference one sightseeing place and share ticket
  data while retaining different times and notes.
- Base: legacy activities without place references remain readable and keep all
  prior fields.
- Bad: a negative price is saved, two same-named legacy places are conflated,
  or image bytes are embedded in JSON.

### 6. Tests Required

- Assert place references and ticket JSON round-trip with multiple photo paths.
- Assert a legacy trip migrates without changing activity fields or merging names.
- Assert repository day-save shares canonical place details but not daily fields.
- Assert ticket details render only for sightseeing places.
- Assert invalid prices block save and JSON contains paths but no image bytes.
- Assert ZIP round-trip restores referenced photos and cleanup respects shared refs.

### 7. Wrong vs Correct

#### Wrong

Duplicate each shared place and ticket object into every day activity, merge
legacy places only by name, or put image bytes in JSON.

#### Correct

Keep identity and ticket details on `TripPlace`, use optional `Activity.placeId`
references, store safe relative image paths, and put binaries only in ZIP
backups. This keeps daily schedule fields independent and old JSON readable.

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
