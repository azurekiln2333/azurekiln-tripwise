# Design

Read `.trellis/tasks/11-16-ui-home-agent-cleanup/design.md` in full; it owns shared design and coordination.

## Local boundary
Remove the full-width status strip and Xiaoyi launch action plus unused private UI code. Keep AI configuration detection for sending, all generation/save behavior, provenance, failures, chat controls and localized title lookup.

## Files
lib/pages/agent_page.dart

## Dependencies
Home and page edits can proceed independently. Copy owner is the only flutter gen-l10n writer. Test preparation can proceed now; final test/analyze execution follows source/localization completion. No cross-owner writes.
