# TripWise Midterm Presentation Design

## Goal and scope

Create a 14-slide Chinese 16:9 course midterm presentation from the current local codebase. Audience: teachers and classmates in an online presentation. Speaking target: 12–14 minutes, hard cap 15 minutes. Primary emphasis: project background, development objectives, Flutter technical route, system architecture and multiplatform adaptation.

## Boundaries and delivery

Output: `presentation/行程有谱_Flutter多平台期中汇报/行程有谱_Flutter多平台期中汇报.pptx`.
Keep all application code and existing presentation documents unchanged. Page sources live in the new delivery directory's `slides/`. No cloud upload, application deployment, service calls, new app features or Git commits without explicit separate permission.

## Global visual design

- Academic/software-project presentation; clean white background, restrained blue structure, no generic marketing imagery.
- Canvas 1280×720; padding 60px all sides; content width 1160px and height 600px.
- Main blue #2563EB (matches `lib/main.dart`); secondary #E8EFFB; text #17253D; secondary text #56657B; borders #DCE3ED; white #FFFFFF. Blue usage approximately 20%, white at least 60%. Tiny muted accent only if semantically needed.
- Fonts: Source Han Sans SC for Chinese (fallback Microsoft YaHei if environment does not provide it), Arial for isolated English display text. Cover 64–72px, page title 36px, section labels 26px, body 22px, footer 14px. No more than four size/weight combinations per page.
- Consistent blue title band or title rule within the safe area. Text is editable, diagrams built from vector primitives and editable labels. Fine lines and alignment create structure; avoid floating rounded cards, shadows and gradients.
- Regular content footer at y=670: project name, topic and page count. Cover and ending have no footer.
- Most content uses wide diagrams with small explanatory side columns; alternate concept flow, layered architecture, relationship diagram, timeline and comparison rows. No repeated equal-card grids.
- No photography or generated decorative pictures. L1 visuals are custom structural diagrams, with functional device outlines only on the multiplatform page. Feature examples are labeled as examples, not presented as screenshots.
- No standalone catalog or chapter-divider pages; 14 pages are used for substantive material.

## Slide narrative and page specification

| Page | Title | Type / Role / Rhythm | Layout and visual | Visual role | Density | Anti-pattern | Content |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 01 | 行程有谱 | cover / hero / peak | Oversized project name with blue typographic block; L3 brand text | anchor | ~35 characters, no photos, 45% whitespace | No KPI, false author or decorative landscape | Flutter 多平台旅行助手; 期中汇报; 2026.11 |
| 02 | 一趟旅行，信息却散在几处 | content / supporting / valley | Wide trip-preparation scenario diagram plus short problem statements; L1 | evidence | ~170 characters, 1 diagram, 25% whitespace | No invented user-survey statistics | Plans, tickets, packing and expenses are dispersed; short trips and small groups are the target scenario |
| 03 | 把准备、出行和复盘接起来 | content / supporting / valley | Horizontal three-stage journey with concrete deliverables; L1 | evidence | ~170 characters, 1 diagram, 25% whitespace | No empty improve-efficiency slogans | Plan before travel; edit and record during travel; review and reuse afterward; share business logic across devices |
| 04 | 四个入口，围绕同一份行程 | content / supporting / valley | Asymmetric navigation map focused on Trips; L1 | evidence | ~180 characters, 1 diagram, 25% whitespace | Do not list all eleven tabs as equal decorative tiles | Home / Trips / Discover / Profile; grouped detail capabilities; flow from finding a place to adding it to a day's plan |
| 05 | 技术路线：先复用业务，再接平台能力 | content / supporting / valley | Technology-to-responsibility rows, short implementation chain; L1 | evidence | ~190 characters, 1 diagram, 20% whitespace | No logo wall or unsupported ecosystem claims | Dart and Flutter, Material 3 and localization, ChangeNotifier plus InheritedNotifier, pure services, JSON and ZIP, REST auth and platform channels |
| 06 | 设计框架：界面、状态、服务、适配 | content / supporting / valley | Large four-layer architecture plus one transaction annotation; L1 | evidence | ~180 characters, 1 diagram, 20% whitespace | No invented microservices or database | UI → AppScope/AppRepository → model/rule services → storage/API/native bridge; edit expense updates repository and dependent pages |
| 07 | Flutter 多平台：共用什么，适配什么 | content / hero / peak | Shared-code trunk to mobile/desktop/web branches; lower implementation-status rows; L1 | anchor | ~190 characters, 1 diagram, 25% whitespace | Do not equate seven project directories with seven finished products | Shared pages/models/rules; HarmonyOS native bridge is current implementation focus; Android/iOS/desktop adapters and wide-screen layouts next; Web HTTP/storage compatibility next |
| 08 | 核心数据以一趟旅行为中心 | content / supporting / valley | Trip-centered model diagram plus cross-trip growth state; L1 | evidence | ~180 characters, 1 diagram, 25% whitespace | No exhaustive class list | Trip aggregates Activity, TripPlace, Expense and preparation records; place references reused; payment and allocation separate; passport outside individual trip |
| 09 | 跨夜交通，保存一次，按天呈现 | content / supporting / valley | Departure-to-arrival timeline with one-source/two-day projection; L1 | evidence | ~150 characters, 1 diagram, 25% whitespace | No map tiles or fabricated route prediction | Illustrative Nov 14 22:00 to Nov 15 06:00; one source record; departure/arrival day views; per-day ordering |
| 10 | 多人分账，把垫付和承担分开算 | content / supporting / valley | Editable ledger and clear settlement result; L1 | evidence | ~150 characters, 1 table/flow, 25% whitespace | No floating-point accuracy boast or unverified claims | Dinner example 360; payments 240/120/0 vs obligations 120 each; settlement 120; integer cents and total checks |
| 11 | 建议接进行程，经验留给下一次 | content / supporting / valley | Larger local-advice flow plus smaller passport reuse strip; L1 | evidence | ~200 characters, 2 connected flows, 20% whitespace | No AI buzzwords or LLM hallucination | Input destination/days/pace → local rules/template → editable plan → user saves; accepted challenge → actual action → stable reward; kit reused as fresh unchecked items |
| 12 | 期中进展：主流程已有实现 | content / supporting / valley | Progress/work-evidence matrix paired with test scenarios; L1 | evidence | ~200 characters, 1 matrix, 20% whitespace | No invented pass rate, completion percent or fresh test claims | Itinerary, split bill, backup/recycle, passport, HarmonyOS native work; repository tests cover cross-day edits, state restoration, duplicates and boundaries |
| 13 | 下一阶段，先把多端体验补齐 | content / supporting / valley | Ordered roadmap with observable deliverables; L1 | evidence | ~190 characters, 1 roadmap, 25% whitespace | No arbitrary deadlines or 100% promises | Native adapters and screen layouts; trip synchronization with versions/offline conflicts; cross-platform complete flow and performance/device checks |
| 14 | 行程有谱，下一程继续完善 | ending / hero / peak | Large title and brief thanks, cover-aligned blue typography; L3 | anchor | ~30 characters, no photos, 50% whitespace | No new claims or dense conclusion blocks | 感谢聆听; 欢迎老师和同学提出建议 |

## Pacing

Page timing in seconds: 20, 55, 50, 55, 55, 75, 60, 55, 65, 65, 65, 55, 55, 15. Total 745 seconds (12 minutes 25 seconds), leaving 155 seconds for transitions and pauses; aim for roughly 13 minutes in rehearsal.

## Factual boundaries

Use `research/project-facts.md`. The platform slide has concise positive status descriptions and future tasks. Do not use the user's disallowed defensive phrases. Existing materials remain intact. No personal names are assumed. All examples are clearly illustrative. The user approved immediate creation and requested a script. Provide a separate Chinese TXT script with page headings, timing and natural first-person speech; also embed the corresponding speech as PPT speaker notes. No Word document is needed.

## Rollback

All new deliverables and source files are confined to the new presentation subdirectory. Existing application and presentation files are untouched. No deletion or commit is required to deliver the presentation.
