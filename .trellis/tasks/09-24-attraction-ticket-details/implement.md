# Implementation Plan

- [ ] Add `TripPlace`, `Trip.places`, and optional `Activity.placeId`; migrate old activities into distinct places and preserve legacy ticket fields.
- [ ] Make route occurrences reference existing places while keeping time, note, and completion state per occurrence.
- [ ] Keep ticket information on shared sightseeing places; validate price and preserve date-picker cancellation behavior.
- [ ] Add optional reservation-required and advance-days fields to `TicketInfo`, preserving old JSON defaults and shared-place semantics.
- [ ] Store selected photos under the app sandbox `images` directory and persist only relative paths.
- [ ] Export/import ZIP backups containing JSON and referenced images; preserve regular JSON import/export compatibility.
- [ ] Render shared place and ticket details; do not render redemption codes or include ticket price in budget totals.
- [ ] Add the trip-level `门票预约` tab, derive each occurrence's deadline from its visit date, and show only applicable calendar actions.
- [ ] Add a Flutter-to-ArkTS bridge that opens a prefilled all-day HarmonyOS calendar event with a 9:00 AM reminder; handle save, cancel, unsupported API, and failure results.
- [ ] Review legacy migration and cross-layer storage behavior; format changed files, run Flutter analysis, task validation, and `git diff --check`. Tests were not run.
