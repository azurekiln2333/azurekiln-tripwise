# Proposed Commit

`feat: add travel passport challenges and reusable kits`

One work commit containing only the reviewed passport feature. No push.

## New Files

- lib/models/travel_growth.dart
- lib/services/travel_growth_service.dart
- lib/pages/travel_passport_page.dart
- lib/pages/travel_kit_editor_page.dart
- lib/widgets/passport_card.dart
- test/travel_growth_test.dart
- test/travel_growth_backup_test.dart
- test/travel_passport_widget_test.dart
- .trellis/spec/frontend/travel-growth.md
- .trellis/tasks/10-02-travel-passport/prd.md
- .trellis/tasks/10-02-travel-passport/design.md
- .trellis/tasks/10-02-travel-passport/implement.md
- .trellis/tasks/10-02-travel-passport/implement.jsonl
- .trellis/tasks/10-02-travel-passport/check.jsonl
- .trellis/tasks/10-02-travel-passport/task.json
- .trellis/tasks/10-02-travel-passport/commit-plan.md

## Modified Files

- .trellis/spec/frontend/index.md: passport contract index entry.
- lib/data/app_repository.dart: only growth/kit/backup hooks; exclude preceding
  trip-status grouping changes.
- lib/pages/home_page.dart: passport import/card only; exclude preceding status
  and countdown changes.
- lib/pages/profile_page.dart: guest and signed-in passport entry.
- lib/pages/trip_detail_page.dart: typed initial tab and today's journal default.
- lib/l10n/app_en.arb and lib/l10n/app_zh.arb: passport strings and explicit
  clear-data preservation wording; exclude earlier status/countdown additions.
- lib/l10n/app_localizations.dart, lib/l10n/app_localizations_en.dart,
  lib/l10n/app_localizations_zh.dart: corresponding generated passport changes;
  exclude earlier generated status/countdown additions.

Use selective patches for files containing earlier work and inspect the staged
diff before committing. Do not stage entire mixed files blindly.

## Earlier Dirty Work Excluded

- ohos/build-profile.json5: local signing configuration, never include.
- .trellis/spec/frontend/harmonyos-build.md and quality-guidelines.md:
  prior native-startup and trip-status contracts.
- lib/main.dart and lib/services/native_startup.dart.
- lib/models/models.dart, lib/pages/trips_page.dart, lib/widgets/common.dart:
  prior trip-status fix, plus its shared-file hunks listed above.
- ohos/entry/src/main/ets/entryability/EntryAbility.ets
- ohos/entry/src/main/ets/pages/Index.ets
- ohos/entry/src/main/ets/startup/StartupProgress.ets
- ohos/entry/src/main/ets/startup/StartupSplash.ets
- ohos/entry/src/main/resources/base/element/color.json
- test/native/startup_progress_test.cjs
- test/native_startup_test.dart
- test/trip_status_test.dart

Build artifacts and ignored verification logs are not commit content.

## Verification

183 Flutter tests and 23 native tests pass, full analysis has no issues,
debug HAP compiles, and the whitespace check passes. No connected device was
available for physical-device testing. Independent final review found no
remaining confirmed defect.
