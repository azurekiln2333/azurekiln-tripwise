# Design

Read `.trellis/tasks/11-16-ui-home-agent-cleanup/design.md` in full; it owns shared design and coordination.

## Local boundary
Update agentPageTitle and agentWelcome exactly as the parent design specifies. Run flutter gen-l10n as the sole localization generation owner. Preserve unrelated ARB changes and keys.

## Files
lib/l10n/app_zh.arb; lib/l10n/app_en.arb; lib/l10n/app_localizations.dart; lib/l10n/app_localizations_zh.dart; lib/l10n/app_localizations_en.dart

## Dependencies
Home and page edits can proceed independently. Copy owner is the only flutter gen-l10n writer. Test preparation can proceed now; final test/analyze execution follows source/localization completion. No cross-owner writes.
