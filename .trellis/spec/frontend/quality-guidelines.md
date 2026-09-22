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

---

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
