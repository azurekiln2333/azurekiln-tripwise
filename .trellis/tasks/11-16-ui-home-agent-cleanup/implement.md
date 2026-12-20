# Implementation plan

## Execution
1. [x] Inspect UI source, specs, existing tests and Herdr identities; preserve a dirty-tree baseline.
2. [x] Create parent and four child tasks with requirements, design, execution plan, context manifests and exclusive file ownership.
3. [x] Validate manifests, activate scoped tasks, and dispatch to existing Pi panes w41:p2/p3/p4/p5.
4. [ ] Home, AgentPage and localization owners implement independently. Only the localization owner runs flutter gen-l10n.
5. [ ] Test owner updates existing expectations and checks observable behavior. It can prepare tests immediately, but final Flutter validation waits for source/localization completion to avoid SDK/cache and generated-file races.
6. [ ] Dispatcher reviews delta against baseline, resolves findings with source owners, collects checks and records delivery state.

## Ownership and dependency matrix
| Pane | Child | Allowed write paths | Depends on |
| --- | --- | --- | --- |
| w41:p2 | ui-home-layout | lib/pages/home_page.dart | none |
| w41:p3 | ui-agent-page | lib/pages/agent_page.dart | copy worker for final title |
| w41:p4 | ui-agent-copy | lib/l10n/app_zh.arb; app_en.arb; app_localizations*.dart | none; sole localization generator |
| w41:p5 | ui-cleanup-check | test/widget_test.dart; test/agent_ai_widget_test.dart; test/travel_passport_widget_test.dart; optional test/home_ui_cleanup_test.dart | final runs after other three complete |

Each worker may update only its own child implement.md checklist. Workers report changed paths, exact commands/results and any remaining issue through their Herdr response. No worker commits, archives tasks, installs a build, changes dependencies or modifies device state. No broad formatting.

## Validation
- Check actual Home drag behavior keeps the title visible, navigation icon removed, all six tips cycle, and tips are compact against the prior layout (390px default), with narrow/enlarged-text overflow checks.
- Verify no Home passport, and Profile still reaches passport. Update outdated Home-entry tests to assert the new contract while preserving coverage of passport functionality.
- Verify Chinese/English title and neutral welcome, no top status strip/Xiaoyi action, existing local and configured-model generation/save and request-failure coverage passes.
- Run targeted tests: flutter test --no-pub test/widget_test.dart test/agent_ai_widget_test.dart test/travel_passport_widget_test.dart test/trip_status_test.dart (plus new focused test if created).
- Run flutter analyze, then flutter test --no-pub, and git diff --check. Report pre-existing unrelated failures separately with evidence; do not broaden scope to fix them.
- No HAP build/device deployment is required by this Dart-only UI task. Native visual verification must not be claimed from widget tests.

## Review gates
Source owners do not edit tests or each other's files. Test owner reports source defects back to dispatcher. Final evidence distinguishes actual execution from planned checks. Keep task status truthful; dispatch is not implementation completion. Preserve existing source and spec changes.
