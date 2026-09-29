# Implementation Plan

1. Configure Flutter `gen-l10n`, add ARB source files for `zh_CN` and `en_US`, and establish typed localization access for UI code.
2. Remove the pinned Chinese locale from `MaterialApp`; resolve from the device and use Simplified Chinese as the fallback.
3. Migrate visible copy across navigation, shared widgets, pages, dialogs, validation, feedback, and accessibility labels. Replace service-owned display strings with stable outcomes mapped by the UI.
4. Localize date, number, currency, plural, and placeholder formatting while preserving stored data and the 24-hour itinerary display.
5. Add consistent English and Chinese translations to user-visible HarmonyOS resource strings and keep native bridge errors language-neutral.
6. Update all active feature UI tasks to use the shared localization API and check that no new visible strings bypass it.
7. Run `flutter gen-l10n`, Dart analysis, and `git diff --check`; manually launch with Chinese and English system locales and review navigation, representative forms, errors, and empty states.

## Expected Files

- `pubspec.yaml`, `l10n.yaml`, and new ARB files under `lib/l10n/`
- `lib/main.dart`, `lib/widgets/`, `lib/pages/`, and any service/helper that returns visible copy
- `ohos/entry/src/main/resources/zh_CN/element/string.json`
- `ohos/entry/src/main/resources/en_US/element/string.json`

## Rollback

Generated localization code can be regenerated from ARB source. If migration is interrupted, retain Simplified Chinese as the fallback locale and continue using generated accessors; do not reintroduce the pinned `MaterialApp.locale` or leave mixed hard-coded UI copy in newly changed screens.
