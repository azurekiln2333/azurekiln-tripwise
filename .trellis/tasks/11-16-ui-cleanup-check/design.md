# Design

Read `.trellis/tasks/11-16-ui-home-agent-cleanup/design.md` in full; it owns shared design and coordination.

## Local boundary
Update affected existing test expectations, verify scrolling and compact tips, Profile-only passport access, title/no status strip, and unchanged generation/save/error behavior. Review source read-only. Delay final Flutter commands until the other three owners finish; report findings to the dispatcher.

## Files
test/widget_test.dart; test/agent_ai_widget_test.dart; test/travel_passport_widget_test.dart; optional test/home_ui_cleanup_test.dart

## Dependencies
Home and page edits can proceed independently. Copy owner is the only flutter gen-l10n writer. Test preparation can proceed now; final test/analyze execution follows source/localization completion. No cross-owner writes.
