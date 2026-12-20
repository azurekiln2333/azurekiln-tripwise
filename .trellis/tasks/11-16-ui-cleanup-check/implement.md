# Execution

1. [x] Read implement.jsonl entries, this PRD, design and parent plan; inspect current code/diff.
2. [x] State the narrow change boundary and implement the assigned work: Update affected existing test expectations, verify scrolling and compact tips, Profile-only passport access, title/no status strip, and unchanged generation/save/error behavior. Review source read-only. Delay final Flutter commands until the other three owners finish; report findings to the dispatcher.
3. [x] Check only owned diff; preserve all earlier work. Format only owned Dart files if needed.
4. [x] Report changed files, exact validation commands/results and remaining issues.

Owner: `w41:p5`. Assigned requirements: R1-R6.
Validation and ownership gates: `.trellis/tasks/11-16-ui-home-agent-cleanup/implement.md`.
Do not commit, push, archive, install a build or control other agents. Do not repeat a planning approval request; the dispatcher has prepared the authorized scoped artifacts.

## Release-gate evidence (read-only checks of w41:p2/p3/p4)

Gate = all three source owners tick every checklist item and report done.

| Pane | Task | Checklist | Herdr status | Report |
| --- | --- | --- | --- | --- |
| w41:p2 | 11-16-ui-home-layout | 4/4 `[x]` | idle (done at 0:20:21, `home_page.dart` mtime 0:20:21) | 90+ lines, "Task … complete" |
| w41:p3 | 11-16-ui-agent-page | 4/4 `[x]` | idle, `completion_seq` 127 (`done`) | "Changed (product) — agent_page.dart" |
| w41:p4 | 11-16-ui-agent-copy | 4/4 `[x]` | idle, `completion_seq` 126 (`done`) | gen-l10n exit 0, 2 keys only |

Source mtimes after localization generation: `app_localizations*.dart` 23:43:23 <
`agent_page.dart` 23:50:27 < `home_page.dart` 0:20:21. No ARB/gen-l10n write
after generation, so no generated-file race. All three panes were `idle` at
the moment the final commands started; nobody was writing.

## Changes (only the files this subtask may write)

`test/home_ui_cleanup_test.dart` (new, 11 tests) — focused coverage for R1-R6:
- R1/R2 at 320 and 390 logical px with an actual `ScrollPosition.jumpTo`
  to 0, `max/2` and `max`: the title stays inside the viewport, exactly one
  `SliverAppBar`, `maxScrollExtent > 0` (proves real scrolling), no
  `Icons.navigation`, `BackButton`, `CloseButton`, or `arrow_back`.
- R3 at 390×844, zh, textScale 1: one `Card` owns the `旅途小贴士` label, the
  next-tip action and the content; the old separate heading row is gone;
  all six tips cycle and wrap; every tip keeps a card height ≤130.
  Compactness is measured against a **live** legacy reference block
  (`_LegacyTipsBlock`, same theme/strings/ListTile at 350px) rather than a
  hard-coded pixel guess: the new band must be ≤75% of it (PRD −25%).
- R3 at 320×640, zh, textScale 1 and 2: the tip card stays inside 0..320 and
  every tip title/message stays inside the card across all six tips.
- R4: Home has no `PassportCard`/passport route before and after scrolling;
  guest Profile still opens `TravelPassportPage` with `xp`, `awards`, `kits`
  and `selectedCover` unchanged.
- R5/R6 en + zh: exact `智能生成行程` / `Smart itinerary planner`, neutral
  `agentWelcome`, no old agent identity, no status strip
  (`agentAiChecking`/`agentLocalMode`/`Model service:`/progress bar), no
  `agentLaunchXiaoyiTooltip` / `Icons.open_in_new`; input, send, clear and
  prompt chips still present.
- R6 behaviour retained through the cleaned page: `status()` still called
  once for detection, configured-model generation + provenance label + no
  silent auto-save + explicit save creates the trip; request failure still
  shows `agentAiRequestFailed` + `agentSourceRequestError` with no local
  answer.

`test/agent_ai_widget_test.dart` — the two stale assertions that p3
predicted would fail now assert the new contract: the removed strip label
`Model service: test-model` is `findsNothing` (plus no
`LinearProgressIndicator`) in both the success and the failure test.
Generation/save/error expectations are otherwise unchanged.

`test/widget_test.dart` — R5/R6: `旅行智能体` must not appear anywhere; the
generation screen asserts `智能生成行程` present and `旅行智能体` absent, plus
no `Icons.open_in_new` and no `正在检查模型服务`. The travel-plan creation flow
and its trip result are unchanged.

`test/travel_passport_widget_test.dart` — the first test was renamed to
"Passport entry lives only on Profile, guest and signed-in" and rewritten:
Home must have no `PassportCard`/`TravelPassportPage`; guest and signed-in
Profile both still open the passport with `xp`, `awards`, `kits` and cover
untouched (previously it drove Home → passport, which R4 removed).

Not changed: `test/trip_status_test.dart` (baseline-identical, still passes),
any `lib/` source, Profile, services, native code, signing, dependency,
workspace config, or another pane's task files. No `git restore/reset/clean`,
commit, push or archive was run.

## Observed source state used by the tests (read-only review)

- Home: `pinned: true` (was `floating: true`), title is a single styled
  `Text` (Row + `Icons.navigation` gone), `_TipCard` owns
  `label`/`actionLabel`/`title`/`message`/`onNext`; next-tip is
  `IconButton(Icons.autorenew, tooltip: l10n.homeNextTip)`, padding
  `fromLTRB(12,6,4,8)`, no fixed height; `PassportCard` + both imports and
  the duplicate `SizedBox(26)` removed.
- AgentPage: status `Container` and the Xiaoyi `IconButton` +
  `_launchNativeAgent` removed; `_checkAi`/`_checkingAi`/`_aiStatus` and both
  `_send`/`_answer` gates retained, as are provenance, failures, chat
  controls and the `l10n.agentPageTitle` lookup.
- l10n: only `agentPageTitle` and `agentWelcome` differ from the baseline in
  zh/en (2/2 lines per ARB; 2-3 lines per generated file); every other key
  byte-identical.

Diff summaries vs `.dart_tool/ui-cleanup-baseline/`: home_page 81+/51−,
agent_page 0+/52−, app_zh.arb 2+/2−, app_en.arb 2+/2−,
app_localizations.dart 2+/2−, `_zh.dart` 2+/3−, `_en.dart` 2+/2−.

## Exact validation commands and results (executed)

1. `dart format --output=none --set-exit-if-changed test/widget_test.dart
   test/agent_ai_widget_test.dart test/travel_passport_widget_test.dart
   test/home_ui_cleanup_test.dart` → recheck exit 0 (only my four files
   formatted; no broad formatting).
2. `flutter test --no-pub test/home_ui_cleanup_test.dart` →
   `00:02 +11: All tests passed!`
3. `flutter test --no-pub test/widget_test.dart
   test/agent_ai_widget_test.dart test/travel_passport_widget_test.dart
   test/trip_status_test.dart test/home_ui_cleanup_test.dart` →
   `00:04 +38: All tests passed!`
4. `flutter analyze --no-pub` → 6 issues, **all** under
   `build/midterm_presentation/ai_revision/*.dart` (unused imports /
   `invalid_use_of_visible_for_testing_member`) — pre-existing presentation
   capture scripts outside `lib/` and `test/`. `lib/` and `test/` report
   **no issues**.
5. `flutter test --no-pub` (full suite) → `00:10 +201: All tests passed!`
6. `git diff --check` → exit 0 (only LF/CRLF informational warnings).
7. Re-ran step 3 after formatting → `00:04 +27: All tests passed!` (the
   subset without `trip_status_test.dart`).

## Verification limits (must not be overstated)

- Widget tests prove Flutter presentation and data contracts only. They are
  not evidence of device/native rendering; no HAP build or device install was
  performed and none is claimed.
- Test fonts are the fixed-width Ahem-like default, so px numbers quoted by
  p2/p4 are provisional; the tests assert layout invariants (in-viewport,
  contained, ratio vs live legacy block) instead.

## Findings / risks for the dispatcher

1. **Pre-existing overflow outside this task's scope (not fixed).** At 320px
   with textScale ≥ ~1.5 the standalone `SectionHeading` action row
   (`lib/widgets/common.dart`, used by 即将出发 / 全部行程, 今日概览, and the
   passport owner's screens) overflows, and Home's no-trip `ListTile`
   (trailing `FilledButton.tonal`) throws "Trailing widget consumes the
   entire tile width". Both reproduce at baseline, are owned by other files,
   and the narrow/large-text test drains only those foreign exceptions while
   asserting the tip card itself stays contained. R3's card-level
   acceptance is proven; a whole-Home narrow/large-text claim is **not**.
2. **`trip_status_test.dart` unchanged and green** — the Home status-strip /
   countdown semantics still hold after R1-R4.
3. Unused ARB keys (`agentAiChecking`, `agentAiConnected`, `agentLocalMode`,
   `agentLaunchXiaoyiTooltip`, `agentNativeUnavailable`) are intentionally
   retained by design; Profile still uses its own Xiaoyi UI.
4. `git status` shows 56 entries (mostly the pre-existing dirty tree plus
   other panes' task dirs). Verified by mtime that this subtask wrote only
   the four test files listed above; `test/repository_test.dart` and other
   unrelated modifications were already present and untouched.
5. `agent_page.dart` keeps `import '../services/agent_service.dart'` because
   `AgentBrain`/`AgentAction` live there — p3 verified removing it breaks the
   build (27 errors); this is correct, not dead code.
6. No commit/push/archive; TASK STATUS for this child is left
   `in_progress` for the dispatcher to close.

## Device delivery handoff
Source work is complete. Final HAP delivery is blocked by missing Tripwise signing material in `ohos/build-profile.json5`; no unsigned artifact was installed.
