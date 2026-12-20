# Project facts for the midterm presentation

## Evidence and content boundaries

- `lib/main.dart:25-47` instantiates AppRepository, loads trips and account, and wraps MaterialApp in AppScope. `lib/main.dart:77-86` uses Material 3 with primary blue #2563EB. Lines 122-172 define Home, Trips, Discover and Profile navigation.
- `lib/widgets/app_scope.dart:7-16` uses InheritedNotifier<AppRepository>. `lib/data/app_repository.dart` extends ChangeNotifier and has a queued JSON persistence pipeline plus load/import/export operations.
- `lib/pages/trip_detail_page.dart` defines eleven TripDetailSection values: itinerary, attractions, reservations, bookings, todos, packing, budget, journal, preparation, documents and memories.
- `lib/models/models.dart` defines Trip, Activity, TripPlace, Expense, ExpensePayment, ExpenseAllocation, Settlement, Booking, JournalEntry and related records. Travel growth is separately modeled in `lib/models/travel_growth.dart`.
- `lib/services/transport_schedule_service.dart:7-36` projects activities onto dates and applies dayActivityOrder. Lines 39-89 produce departure/day-in-transit/arrival representations from one source record.
- `lib/services/trip_finance_service.dart:57-86` uses integer cents for calculations. Lines 89-133 validate total payments and allocations against expense totals. The deck may use the explicitly illustrative dinner example: 360 total, three people each owe 120, payments 240/120/0, settlement 120 from the third person to the first.
- `lib/services/agent_service.dart` has local AgentBrain rules for destination, days and pace, plus AgentService's tripwise/agent native bridge. `trip_intelligence_service.dart` and `trip_planner_service.dart` provide itinerary analysis and planning. Describe as local travel advice, without claiming an LLM model is locally trained or deployed.
- `.trellis/spec/frontend/travel-growth.md:23-64` documents preparation, daily record, reflection and weekly kit challenges, stable award identity, reusable kit contents and backup/share separation. Current source is in travel_growth_service.dart, travel_passport_page.dart and travel_kit_editor_page.dart.
- `lib/services/storage_bridge.dart:5-26` documents and implements the OHOS file bridge with null/false fallback when unavailable. Image, archive and file operations are exposed in the same bridge.
- `ohos/entry/src/main/ets/entryability/EntryAbility.ets` registers native channels for storage, platform functions, account, calendar, map and agent. HarmonyOS has the concentrated native implementation.
- Platform project directories exist for Android, iOS, Web, Windows, macOS, Linux and HarmonyOS. These are project targets, not an assertion that all native functions are implemented or device-tested on every target.
- `lib/services/api_client.dart:1-26` uses dart:io HttpClient. Browser HTTP/storage adaptation belongs in future work. `auth_service.dart` invokes auth register/login/logout/Huawei endpoints and supports local account fallback. `README.md:20-26` describes a separate Node.js service and planned client trip synchronization; its server implementation is outside this task's inspected workspace.
- `test/` includes 30 Dart test files and 2 native JavaScript test files in the current snapshot. Relevant groups include transport_daily_projection/order/drag, shared_places, repository, agent/intelligence, recycle_bin, travel_growth/backup/passport and native startup/map tests. Tests are authored; no new full test run is part of this slide-only task. Do not report a fresh pass rate.

## Existing presentation materials

`presentation/行程有谱_期中汇报讲稿.txt` provides a prior 14-page, 12m45s narrative. It is reference material only; the new deck will independently emphasize the multiplatform work. All existing presentation files remain unchanged.

## Narrative choice

Use a natural course-project tone and concrete user actions. Background is framed as the design scenario of a small group trip with dispersed plans, tickets and expenses, not as a fabricated user study. Do not invent school/team names, performance metrics, market statistics, device validation or live cloud synchronization. Use diagrams and explicitly labeled feature examples, not fabricated application screenshots.
