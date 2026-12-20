# Home and intelligent itinerary UI cleanup

## Goal
Keep the Home identity visible during scrolling, reduce low-priority visual bulk, and present itinerary generation with clear task-focused wording.

## Authorization
On 2026-11-16 the user explicitly requested these UI changes, creation of Trellis plans, and immediate delegation to their four existing Pi agents in the same Herdr workspace. This is authorization to prepare artifacts and dispatch the scoped implementation without another process approval. Preserve all pre-existing working-tree changes.

## Evidence
- `lib/pages/home_page.dart:61`: Home uses a floating, unpinned SliverAppBar; its title Row includes Icons.navigation at line 67.
- `lib/pages/home_page.dart:102`: tips use a separate SectionHeading plus a large card; `_TipCard` starts at line 631.
- `lib/pages/home_page.dart:146`: Home contains PassportCard and its passport-page route.
- `lib/pages/profile_page.dart:460`: Profile independently provides PassportCard.
- `lib/pages/agent_page.dart:329`: the generation screen has an AppBar using agentPageTitle, a Xiaoyi launch action, and a full-width status strip starting at line 358. In this working tree the strip says checking/model/local mode; the user's remembered Xiaoyi wording refers to this same top presentation area.
- `lib/l10n/app_zh.arb:447`: agentPageTitle is currently 旅行智能体. Welcome text at line 436 also describes a travel agent.
- `test/widget_test.dart:96` and `test/agent_ai_widget_test.dart:74`: existing assertions expect the old title/status presentation.

## Requirements and acceptance
| ID | Requirement | Observable acceptance |
| --- | --- | --- |
| R1 | Pin the Home top bar | 行程有谱 remains within the viewport at initial, middle and end scroll positions; no duplicate top bar or covered content. |
| R2 | Remove title navigation icon | No navigation-arrow decoration to the left of the Home title; title starts cleanly at normal horizontal padding. |
| R3 | Compact travel tips | One compact card contains its label, next-tip action and content, replacing the separate section heading and excess gaps. Default typography at 390 logical-pixel width uses at least 25% less vertical space than the old heading-plus-card block. Tips still cycle; narrow and enlarged-text layouts have no overflow and can grow naturally. |
| R4 | Passport only on Profile | Home contains no passport card or orphan gap. Profile still opens the existing passport page, including for guests, without changing XP, stamps, kits or saved data. |
| R5 | Rename generation screen | Chinese AppBar title is exactly 智能生成行程; English equivalent is Smart itinerary planner. The welcome is task-focused rather than an agent identity introduction. |
| R6 | Remove the top hint row | The full-width status strip and Xiaoyi launch action disappear from this page. Chat, prompts, send, clear and save-generated-itinerary actions remain functional. AI availability detection, source attribution on responses, real request failures and local fallback semantics remain intact. |

## Out of scope
Backend/model/native changes, signing or deployment, data migrations, deletion of passport functionality, Profile's separate Xiaoyi integration UI, changing trip-generation algorithms, and renaming every occurrence of agent in the repository. The trip creation menu label AI 生成行程 can remain; the requested rename targets the page title.

## Delivery map
- `11-16-ui-home-layout` / `w41:p2`: R1-R4, Home source only.
- `11-16-ui-agent-page` / `w41:p3`: R6, AgentPage source only.
- `11-16-ui-agent-copy` / `w41:p4`: R5, localization sources and generated outputs only.
- `11-16-ui-cleanup-check` / `w41:p5`: tests and integration review for R1-R6.

## Constraints
Use the four existing Pi agents in Herdr workspace w41, cwd D:/MyOtherNewProj/tripwise. No alternate workspace, worktree, extra agents, commit, push, install, or device data changes are needed. No blocking product question remains; compactness uses the concrete layout target above.
