# Design

## Boundaries
All changes are presentation-only. Keep existing AppRepository, AgentBrain, AiService and passport data contracts. Three source owners and one test owner avoid concurrent edits to the same file.

## Home
Use the existing CustomScrollView and SliverAppBar with pinned true and non-floating behavior. Replace the icon/title Row with the existing styled title Text; retain automaticallyImplyLeading false. Consolidate the travel-tip section label and next-tip control inside `_TipCard`; reduce internal padding and external spacing, preserve the complete tip content and localized next-tip accessibility label. Do not impose a fixed height that clips text at narrow widths or enlarged text. Use existing theme colors and fonts. Remove Home's PassportCard and its now-unused imports, then collapse the adjacent duplicate gap. Do not alter the reusable PassportCard or Profile.

## Intelligent itinerary page
Keep title lookup through agentPageTitle. Remove the full-width status Container above the message list and the Xiaoyi launch AppBar action. Remove only private code/state made unused by this UI removal. In particular, retain the AI status/configuration result and detection required by `_send`; do not turn a presentation cleanup into an AI behavior change. Keep message provenance and error feedback. The initial welcome is retained as useful guidance with neutral planner wording.

## Localization
Only w41:p4 changes ARB files or runs flutter gen-l10n. Update agentPageTitle and agentWelcome in Chinese/English. Chinese welcome: 告诉我目的地、天数或偏好，我来帮你规划行程；生成后可一键保存到“我的行程”。 English welcome: Tell me your destination, trip length, or preferences and I will help plan your itinerary. Save the result to My Trips with one tap. Preserve keys and unrelated translations. Do not remove still-referenced Xiaoyi strings globally.

## Coordination
Single writer: Home=w41:p2; AgentPage=w41:p3; localization=w41:p4; tests=w41:p5; task planning/integration=dispatcher. Workers may read all files. Request reassignment if another source file needs an edit. Each worker reads its context manifest and task documents first. Trellis child metadata records Herdr assignment; delivery uses explicit pane IDs, not inherited/focused workspace IDs. Current inherited Herdr environment points at a different workspace, so confirmed w41 identities and cwd are authoritative for this user request.

## Compatibility and rollback
No stored schema, navigation destination, generated-trip semantics, native API or dependencies change. Baseline copies of all authorized source/test files are under ignored `.dart_tool/ui-cleanup-baseline/`. Compare against this snapshot, not HEAD alone, to separate this work from the pre-existing dirty tree. Roll back only this task's hunks if needed; never restore whole files or reset the worktree.
