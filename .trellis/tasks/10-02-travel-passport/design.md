# Design

## Change Boundary
Add typed growth models/pure rules and AppRepository mutations; widgets render
and call those APIs. The missing behavior is a reward loop around existing useful
actions. Do not derive rewards by scanning historical completed snapshots.
Preserve all prior uncommitted work, especially local signing configuration.

## Rules And Persistence
- New lib/models/travel_growth.dart and lib/services/travel_growth_service.dart.
- AppRepository owns state, challenge acceptance/cancellation, cosmetics and kits.
  Inject a clock for deterministic calendar tests. Save action and reward in the
  same serialized snapshot through the current persistence queue.
- Versioned top-level travelGrowth includes accepted challenges, fixed targets
  and deadlines, settled award keys, source-trip lineage/baselines as needed,
  chosen cover and kits. Derive XP/unlocks from validated awards.
- Preparation: fixed 30 base + 10 timely bonus; at least one unfinished target.
  Daily record: 10+5 once per trip/calendar day for a new journal or valid expense.
  Reflection: 30 once per actual trip for saving a useful kit with lesson after
  acceptance. No-trip kit maintenance: 15 once per calendar week for creating or
  meaningfully editing a kit. Identical saves and opening screens never award.
- Blue cover free, forest at 80 XP, sunset at 200. Every 100 XP adds a level,
  without a terminal cap. Covers decorate passport surfaces, not global theme.
- Track actual post-acceptance action events. Fixed target IDs cannot disappear
  through deletion. Preparation is once per actual trip, reserving stable target
  IDs so an unchanged copied checklist cannot be accepted again. A later copy
  with fresh preparation can accept its own challenge. Daily awards are once per
  source/day. Copied-trip reflection requires its own new preparation or daily
  award before it becomes available. This keeps templates useful on later trips
  without rewarding inherited completion. Keep settled keys on recycling.
- Preparation remains active after its deadline with base-only reward. Daily and
  weekly challenges expire at the next local midnight/Monday respectively;
  reflection has no deadline. Deleting a source disables actions visibly without
  deleting honor; restoring it resumes the fixed contract.
- Typed parsing is shared by load/import. Missing legacy growth starts empty
  without backfill. Invalid growth rejects import before any live mutation.
  JSON/ZIP carry growth; individual trip shares remain private-ledger-free.
- clearAll keeps passport and kits, as it already keeps account/recycle state;
  update confirmation wording. Desktop remains in-memory outside mocked tests.

## UI
TravelPassportPage with shared compact PassportCard for Home and both Profile
branches. Display XP, earned stamps, offers/active/history, cover gallery, kits
and a localized share summary. Typed TripDetailSection optional initial section
preserves the default itinerary and existing 11-tab order.
Preparation links to relevant todo/packing/preparation; records to journal/budget.
Reflection opens kit editor seeded from actual trip preparation. Editor supports
name, todo/packing lines and a lesson, no-trip editing and target-trip application.
Use AppScope, existing dialogs/forms and generated ARB localizations.

## Compatibility
No added network/native dependency. Restore replaces state, never merges rewards.
State remains local with existing backup support. No destructive migration.
Do not claim protection against deliberate JSON edits/device clock manipulation.
