# Design: App Localization

## Architecture

- Use Flutter's generated localization support with ARB resources and typed `AppLocalizations` accessors.
- Put source translations under `lib/l10n/` and configure `gen-l10n` through `l10n.yaml` and the Flutter `generate` setting.
- Provide `zh_CN` and `en_US` resources. `MaterialApp` uses the platform locale when supported and resolves all unsupported locales to `zh_CN`; it must not pin `locale` to Chinese.
- Use generated accessors in widgets. Services return stable error/status codes or enums for UI-visible outcomes; widgets map those values to localized messages rather than displaying service-owned Chinese strings.

## Migration Scope

- Review all existing user-visible text in the 30 Dart source files that currently contain Chinese literals, including navigation, page content, dialogs, form validation, snackbars, accessibility labels, and loading/empty/error states.
- Migrate feature additions in the location, ticket, map, itinerary, expense, and calendar tasks to the same localization API before implementation is considered complete.
- Translate the HarmonyOS resource strings visible to users in both `zh_CN` and `en_US`. Native bridge responses use stable codes; user-facing wording remains in Flutter ARB resources.
- Keep product names, user-entered trip content, provider POI names, and generated agent responses as data. Do not translate or rewrite them as part of static UI localization.

## Formatting and Storage

- Use locale-aware formatting for displayed dates, decimal values, and currency. Keep the existing 24-hour itinerary time convention.
- Preserve stored ISO date strings, integer-cent monetary amounts, currency codes, enums, and JSON keys; none of them depend on locale.
- Use ARB placeholders and plural forms for variable values instead of concatenating translated fragments in widgets.
- Language changes affect rendering only and do not trigger repository writes or alter backups.

## Compatibility and Failure Handling

- `zh_CN` remains the deterministic fallback, so current Chinese-only behavior continues on devices whose language is unsupported.
- Generated localization resources are built by Flutter's supported `gen-l10n` flow. Missing ARB keys should fail generation/review rather than silently fall back to hard-coded widget text.
- Existing OS resource directories remain valid; add or revise visible strings consistently for `zh_CN` and `en_US`.

## Risks / Deferred

- The migration crosses most Flutter screens and may expose strings assembled in services, models, or helper functions; each user-visible path needs review.
- Static catalogue content and user-generated/provider data are not automatically translated. Only interface copy and controlled static messages are localized.
- No in-app language selector, additional locales, or translation of agent-generated/provider text is included in the first release.
