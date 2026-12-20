# 11-16-ui-cleanup-check

## Goal
Deliver R1-R6 from [11-16-ui-home-agent-cleanup](../11-16-ui-home-agent-cleanup/prd.md). The parent PRD is the source requirement set and defines acceptance.

## Requirement
Update affected existing test expectations, verify scrolling and compact tips, Profile-only passport access, title/no status strip, and unchanged generation/save/error behavior. Review source read-only. Delay final Flutter commands until the other three owners finish; report findings to the dispatcher.

## Acceptance
All assigned parent requirements are observable and verified. Existing unrelated working-tree changes and product behavior remain intact. Only the owned files are changed.

## Scope
Assigned Pi: `w41:p5`, cwd `D:/MyOtherNewProj/tripwise`.
Allowed write paths: `test/widget_test.dart; test/agent_ai_widget_test.dart; test/travel_passport_widget_test.dart; optional test/home_ui_cleanup_test.dart`. No other product source, native code, backend, data, commits or deployment.

## Authorization
User explicitly requested Trellis planning followed by immediate delegation to the four existing Pi agents. Read the finalized parent plan before implementation.
