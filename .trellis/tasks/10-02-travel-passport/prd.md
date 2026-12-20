# Travel Passport And Repeatable Challenges

## Goal

Continue the detailed travel-passport proposal reviewed in session
01a0f3f6-7061-7070-ba81-f4971b123ed0. The subsequent user continuation authorizes
implementation: lasting growth from real preparation, travel records and reusable
lessons. Home/Profile entries work for guests and signed-in users.

## Requirements

1. Persist unlimited levels/XP, earned stamps, challenge history and selectable
   passport covers. Preview/apply/switch covers; show selection on Home/passport
   and provide a localized shareable summary.
2. Voluntary preparation, daily travel record, post-trip reflection and repeatable
   no-trip kit challenges show requirements, base/bonus and deadlines before
   acceptance. Actions navigate to actual trip tabs/editor. Preserve navigation.
3. Capture unfinished todo/packing/milestone IDs and deadline on acceptance.
   Deletion cannot shrink the target; additions cannot inflate rewards. Require
   real subsequent actions, not historical completed snapshots.
4. Fixed rewards independent of spend/count. Stable daily/weekly calendar keys;
   cancel/reaccept/recheck/copy/template/import/restore cannot double reward.
   Changing trip dates cannot reset accepted deadlines. Fresh preparation and
   actual records on later template-created trips remain eligible; inherited
   completion alone is insufficient.
5. Missing a deadline forfeits prospective bonus only; late preparation can earn
   base XP. No inactivity penalties, debts or loss of existing utility features.
6. Personal kits contain todo/packing text and lessons. Create/edit without a trip
   or save from a completed trip. Apply to a later trip as fresh incomplete items,
   without expenses/journal/completion state. Existing templates remain free.
7. Existing JSON/ZIP state includes the private ledger and kits. Restore replaces,
   never awards; legacy backups have no invented history. Invalid new fields fail
   before state replacement. Individual trip shares exclude personal growth.
   Delete/recycle preserves honors; clearing trips retains passport/kits with
   explicit confirmation wording.
8. Chinese/English localization, usable narrow/large-text layouts and honest
   empty states. Preserve previous uncommitted date/startup/signing edits.

## Acceptance Criteria

- [x] Empty guest can enter from Home/Profile and perform a no-trip task.
- [x] Real preparation/record/reflection actions navigate, award once and persist.
- [x] Deadlines, calendar boundaries, cancelled/late states, date edits, deletion,
      toggles, copied/imported content and cold reload have regression coverage.
- [x] Cover selection persists; a kit creates fresh unfinished items on a new trip.
- [x] New/legacy/malformed backup and private share contracts are tested.
- [x] Analysis, Flutter tests, native regressions and debug HAP build pass;
      actual connected-device verification is reported separately.

## Notes

Out of scope: remote leaderboards, money, mandatory login/check-in, push campaigns,
anti-tamper guarantees for manually modified backups/clocks, navigation redesign.
