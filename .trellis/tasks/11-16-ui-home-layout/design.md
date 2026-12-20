# Design

Read `.trellis/tasks/11-16-ui-home-agent-cleanup/design.md` in full; it owns shared design and coordination.

## Local boundary
Pin the existing SliverAppBar, remove title icon, consolidate/compact the tip card with its next-tip action, and remove only the Home passport card and unused imports. Preserve Profile and reusable passport components.

## Files
lib/pages/home_page.dart

## Dependencies
Home and page edits can proceed independently. Copy owner is the only flutter gen-l10n writer. Test preparation can proceed now; final test/analyze execution follows source/localization completion. No cross-owner writes.
