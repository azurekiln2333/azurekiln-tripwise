# Execution

1. [x] Read implement.jsonl entries, this PRD, design and parent plan; inspect current code/diff.
2. [x] State the narrow change boundary and implement the assigned work: Pin the existing SliverAppBar, remove title icon, consolidate/compact the tip card with its next-tip action, and remove only the Home passport card and unused imports. Preserve Profile and reusable passport components.
3. [x] Check only owned diff; preserve all earlier work. Format only owned Dart files if needed.
4. [x] Report changed files, exact validation commands/results and remaining issues.

## Execution record (w41:p2)

Changed: `lib/pages/home_page.dart` only (+95/-42 vs pre-task worktree, earlier hunks preserved).

- R1: `SliverAppBar` now `pinned: true`; `floating: true` removed.
- R2: title `Row` + `Icons.navigation` + `SizedBox` replaced by the existing styled title `Text`; `automaticallyImplyLeading: false` and `titleSpacing: 20` kept.
- R3: inline `SectionHeading(homeTravelTips, homeNextTip)` + `SizedBox(12)` + card replaced by one `_TipCard` owning `label`, `actionLabel`, `title`, `message`, `onNext`. Compact `IconButton(Icons.autorenew, tooltip: homeNextTip)` instead of a text action; padding `fromLTRB(12,6,4,8)`, gaps 2px, no fixed height. Previous gap above the category heading 26 -> 20.
- R4: Home `PassportCard` + its `TravelPassportPage` route and the now-unused `../widgets/passport_card.dart` / `travel_passport_page.dart` imports removed; the following duplicate `SizedBox(26)` collapsed. `PassportCard`, `TravelPassportPage` and `ProfilePage` untouched.

Validation (executed, then removed the throwaway harness): `flutter test --no-pub .dart_tool/ui-cleanup-baseline/home-layout-scratch-verify.dart` -> All tests passed. Measured at 390x844, textScale 1, zh: pinned title y = 14.0 at initial/middle/end scroll (single `AppBar`); six tips cycle A..F then wrap; tip card 70.0px vs old heading(28)+12+card block 152.0-153.0px (-53.9%..-54.2%); no `Icons.navigation`, no `PassportCard` on Home. Tip card at 320x640: 70.0 (x1), 133.0 (x1.3), 150.0 (x1.5), 194.0 (x2.0); 390x844 x1.3: 86.0; en 320 x2.0: 650.0 - no overflow reported from `home_page.dart`.

Pre-existing issues found, NOT mine and not fixed (outside write scope):
- `lib/widgets/common.dart:25 SectionHeading` Row overflows at 320px with textScale >= 1.5 (reproduced standalone with `即将出发的行程` + `全部行程`: 55px) and at 390px with English textScale >= 1.3 (24px).
- Home no-trip `ListTile` at `home_page.dart` (trailing `FilledButton.tonal`) throws "Trailing widget consumes the entire tile width" at 320px with large text (>= ~1.5).
- Narrow/large-text measurements therefore depend on those widgets, not on `_TipCard`.

Left to w41:p5 (not run here to avoid the instructed final-check race): `flutter analyze`, targeted/full `flutter test`, `git diff --check`. No commit, push, archive, gen-l10n or non-owned file change was made.

Owner: `w41:p2`. Assigned requirements: R1-R4.
Validation and ownership gates: `.trellis/tasks/11-16-ui-home-agent-cleanup/implement.md`.
Do not commit, push, archive, install a build or control other agents. Do not repeat a planning approval request; the dispatcher has prepared the authorized scoped artifacts.

## Device delivery handoff
Source work is complete. Final HAP delivery is blocked by missing Tripwise signing material in `ohos/build-profile.json5`; no unsigned artifact was installed.
