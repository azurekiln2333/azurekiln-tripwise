# 应用多语言支持

## Goal

为 Tripwise 全部 Flutter 界面建立本地化资源并迁出现有硬编码文案，让界面随系统语言显示对应翻译。

## Background

- `MaterialApp` currently pins `zh_CN` and lists only that locale; Flutter Material delegates are enabled, but the app has no generated app-specific translations.
- A source search found Chinese literals across 30 Dart files and 1,084 matching lines. The count includes comments and other non-UI text; visible labels, dialogs, validation, empty/error states, and surfaced service messages need a full review.
- HarmonyOS has `zh_CN` and `en_US` native resource files, but they currently translate only a few module/ability labels and do not localize Flutter screens.
- The project already depends on `flutter_localizations`; no ARB resource files or `gen-l10n` setup were found.

## Requirements

- Migrate all static user-facing Flutter text, including navigation, page headings, buttons, dialogs, validation, empty/loading/error states, snackbars, and accessibility labels, into generated localization resources.
- All new user-facing text for the map, itinerary, expenses, tickets, and calendar features must use the same localization resources. Widgets and services must not add hard-coded display strings.
- Use locale-aware date, number, and currency formatting where displayed; keep stored dates, amounts, category IDs, and JSON values locale-independent.
- The first release supports Simplified Chinese (`zh_CN`) and English (`en_US`).
- Follow the device locale when it is supported and fall back to Simplified Chinese when it is not.
- Preserve user-created content such as trip names, notes, destination names, and member names verbatim; localization must not rewrite saved data.
- Translate native HarmonyOS strings that are visible to users in every supported app locale. Native bridge errors return stable codes; Flutter maps them to localized messages.

## Acceptance Criteria

- [ ] `MaterialApp` resolves supported device locales and falls back to Simplified Chinese without pinning the UI to `zh_CN`.
- [ ] Every user-facing static string in the existing Flutter screens is available through generated localization resources in each selected locale.
- [ ] New feature UI uses localized resource keys for labels, actions, errors, empty states, and accessibility text; no new hard-coded display strings remain in widgets or surfaced service results.
- [ ] Dates, numbers, and currency formatting follow the active locale without changing stored values or mixing currencies.
- [ ] User-entered trip content remains unchanged when the active locale changes.
- [ ] Existing HarmonyOS native user-visible resource keys have translations for every selected locale.
