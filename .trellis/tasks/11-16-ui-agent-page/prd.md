# 11-16-ui-agent-page

## Goal
Deliver R6 from [11-16-ui-home-agent-cleanup](../11-16-ui-home-agent-cleanup/prd.md). The parent PRD is the source requirement set and defines acceptance.

## Requirement
Remove the full-width status strip and Xiaoyi launch action plus unused private UI code. Keep AI configuration detection for sending, all generation/save behavior, provenance, failures, chat controls and localized title lookup.

## Acceptance
All assigned parent requirements are observable and verified. Existing unrelated working-tree changes and product behavior remain intact. Only the owned files are changed.

## Scope
Assigned Pi: `w41:p3`, cwd `D:/MyOtherNewProj/tripwise`.
Allowed write paths: `lib/pages/agent_page.dart`. No other product source, native code, backend, data, commits or deployment.

## Authorization
User explicitly requested Trellis planning followed by immediate delegation to the four existing Pi agents. Read the finalized parent plan before implementation.
