# Worker Assignments

## PI 1: Backend

Own only `D:/MyOtherNewProj/azurekiln-tripwise-server`. Implement the provider environment configuration, OpenAI-compatible `fetch` adapter, authenticated `/api/ai/status`, `/api/ai/chat`, and `/api/ai/itinerary` endpoints, input/output bounds, sanitized failures, fake-provider smoke tests, `.env.example`, and README instructions. Do not edit the Flutter repository. Never log prompts, provider headers, or raw provider bodies. Keep provider keys server-side.

## PI 2: Flutter Domain And Client

Own Flutter service/domain/repository files and domain tests. Add the typed AI API client using `ApiClient` and `AuthService.accessToken`, safe response decoding, generated-itinerary validation, and an explicit repository operation that persists a valid generated itinerary as normal local trip/activity records. Do not edit `AgentPage`, localization, or backend files. Follow the shared type/method contract in `design.md`; communicate any necessary change to the coordinator before changing that contract.

## PI 3: Flutter Agent UI

Own `lib/pages/agent_page.dart`, localization resources/generated localization outputs, and focused UI tests. Call the shared `AiService` contract for remote chat and route requests, display the actual configured model/local status, present a generated itinerary and explicit create-trip action, and keep local `AgentBrain` behavior for unavailable/unconfigured AI. If a configured request fails, display an error without silently substituting local content. Do not edit service/domain/repository/backend files.

## PI 4: Cross-Layer Reviewer

Read-only. Review the PRD/design before implementation for API contract, authentication, key secrecy, model-output validation, local fallback semantics, and data mutation risks. After implementation, review only files belonging to this task, explicitly excluding pre-existing dirty Flutter files. Report concrete findings and test gaps; do not edit files, run formatters that rewrite files, commit, or push.
