# Execution

1. [x] Read implement.jsonl entries, this PRD, design and parent plan; inspect current code/diff.
2. [x] State the narrow change boundary and implement the assigned work: Remove the full-width status strip and Xiaoyi launch action plus unused private UI code. Keep AI configuration detection for sending, all generation/save behavior, provenance, failures, chat controls and localized title lookup.
3. [x] Check only owned diff; preserve all earlier work. Format only owned Dart files if needed.
4. [x] Report changed files, exact validation commands/results and remaining issues.

Owner: `w41:p3`. Assigned requirements: R6.
Validation and ownership gates: `.trellis/tasks/11-16-ui-home-agent-cleanup/implement.md`.
Do not commit, push, archive, install a build or control other agents. Do not repeat a planning approval request; the dispatcher has prepared the authorized scoped artifacts.

## Execution record

### Change boundary
`lib/pages/agent_page.dart` only. Presentation removal; no AI behavior, repository, service,
localization source, native or test edits.

### Applied changes
- Removed the full-width AI status strip (`Container` above the message list): status icon,
  `agentAiChecking` / `agentAiConnected(model)` / `agentLocalMode` label, and its
  `surfaceContainerLow` background/padding. The message list is now the first body child and
  expands directly under the AppBar.
- Removed the Xiaoyi launch AppBar action and its private `_launchNativeAgent()` callback
  (which called `AgentService.instance.launchAgent` and showed `agentNativeUnavailable`).
  The clear-conversation action is now the only AppBar action.
- Removed only state/locals made unused by that presentation: `aiConnected`, `aiStatusLabel`
  and `TextTheme text` in `build`.
- Deliberately retained: `_checkAi()` / `_checkingAi` / `_aiStatus` and the
  `if (_checkingAi) await _checkAi();` + `_aiStatus?.configured != true` gates in `_send` /
  `_answer`; the `import '../services/agent_service.dart'` (it still supplies `AgentBrain`,
  `AgentAction`, `AgentActionKind` — dropping it breaks compilation).
- Unchanged: generation (`generateItinerary`, `_formatItinerary`), chat (`chat`), save action
  (`createGeneratedTrip` -> `TripDetailPage`), all other `AgentAction` handling, message
  provenance (`_sourceLabel`, model label), `agentAiRequestFailed` failure path, local fallback,
  prompt chips, input field, send button, clear action, `l10n.agentPageTitle` title lookup.

### Validation (executed)
- `dart format --output=none --set-exit-if-changed lib/pages/agent_page.dart`
  -> `Formatted 1 file (0 changed)`, exit 0.
- `flutter analyze --no-pub lib/pages/agent_page.dart` -> `No issues found! (ran in 1.3s)`.
- `git diff --no-index .dart_tool/ui-cleanup-baseline/lib/pages/agent_page.dart lib/pages/agent_page.dart`
  -> exactly the three hunks above (strip, launch action, unused locals). No other product
  hunk touched; pre-existing dirty-tree changes preserved.
- `flutter test --no-pub test/agent_ai_widget_test.dart` -> 1 failure, 1 pass. Only failing
  assertion is `line 64 expect(find.text('Model service: test-model'), findsOneWidget)`, i.e.
  the removed strip label. That file is owned by `w41:p5`, who must drop/replace this
  expectation. Generation, provenance (`Model: test-model`), no-auto-save and the
  request-failure/local-fallback test pass.

### Remaining issues / handoff
- `test/agent_ai_widget_test.dart:64` must be updated by `w41:p5` (strip no longer renders).
- `test/widget_test.dart:96` expecting `旅行智能体` belongs to R5 copy/test ownership, not this file.
- `agentLaunchXiaoyiTooltip`, `agentNativeUnavailable`, `agentAiChecking`, `agentAiConnected`,
  `agentLocalMode` are now unused by this page; `ProfilePage` keeps its own Xiaoyi UI via
  `AgentService`, so ARB cleanup is out of scope here (parent design: do not remove still
  referenced Xiaoyi strings globally).
- Final `flutter analyze` / `flutter test --no-pub` full runs belong to `w41:p5` after all
  three source owners finish.

## Device delivery handoff
Source work is complete. Final HAP delivery is blocked by missing Tripwise signing material in `ohos/build-profile.json5`; no unsigned artifact was installed.
