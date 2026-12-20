# 11-16-ui-agent-copy

## Goal
Deliver R5 from [11-16-ui-home-agent-cleanup](../11-16-ui-home-agent-cleanup/prd.md). The parent PRD is the source requirement set and defines acceptance.

## Requirement
Update agentPageTitle and agentWelcome exactly as the parent design specifies. Run flutter gen-l10n as the sole localization generation owner. Preserve unrelated ARB changes and keys.

## Acceptance
All assigned parent requirements are observable and verified. Existing unrelated working-tree changes and product behavior remain intact. Only the owned files are changed.

## Scope
Assigned Pi: `w41:p4`, cwd `D:/MyOtherNewProj/tripwise`.
Allowed write paths: `lib/l10n/app_zh.arb; lib/l10n/app_en.arb; lib/l10n/app_localizations.dart; lib/l10n/app_localizations_zh.dart; lib/l10n/app_localizations_en.dart`. No other product source, native code, backend, data, commits or deployment.

## Authorization
User explicitly requested Trellis planning followed by immediate delegation to the four existing Pi agents. Read the finalized parent plan before implementation.
