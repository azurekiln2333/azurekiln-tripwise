# Implementation Plan

1. Add server-side LLM configuration and a small OpenAI-compatible adapter using Node built-ins. Add authenticated status, chat, and itinerary endpoints with input/output validation and sanitized errors.
2. Extend backend smoke coverage using a local fake provider; update `.env.example` and `README.md` with setup instructions that keep the key server-side.
3. Add a typed Flutter AI client using the existing `ApiClient` and access token. Decode/validate chat and itinerary responses, and expose clear unavailable versus request-failed results.
4. Add a repository operation to validate and persist a generated route as normal trip/activity records; avoid changing existing catalog-based trip creation.
5. Integrate remote chat and structured itinerary generation into `AgentPage`. Keep local `AgentBrain` fallback when remote AI is not configured/unreachable, label the source truthfully, and require an explicit action to create a model-generated trip. Do not silently fall back after a configured model call fails.
6. Add localized English/Chinese state, source, and error text plus focused backend, service, repository, and widget tests.
7. Review the complete diff against the PRD and relevant backend/frontend specs. Preserve all pre-existing dirty files unrelated to this task.

## Parallel Work Split

- PI 1: backend provider adapter, endpoints, validation, environment docs, backend tests.
- PI 2: Flutter AI client and generated-itinerary repository/action model, with domain tests.
- PI 3: AgentPage integration, actual-source status/labels, localization, and widget tests; consume the API/domain contract in `design.md`.
- PI 4: read-only cross-layer/security review of the contract and final task-scoped diff; report findings to the coordinator without editing files.

The coordinator owns integration, conflict resolution, full verification, and the Trellis wrap-up.

## Execution Record (2026-11-16)

### Completed
- The server reads `LLM_API_BASE_URL`, `LLM_API_KEY`, `LLM_MODEL`, and bounded `LLM_TIMEOUT_MS`; authenticated status, chat, and structured itinerary routes call the configured OpenAI-compatible provider. Responses and logs do not expose the provider key or raw upstream details.
- Flutter uses the existing Tripwise API base URL and access token through `AiService`. Local knowledge behavior is labeled when the provider is unavailable; configured-request failures remain visible errors. Generated routes are validated and only saved after the user taps the create action.
- English/Chinese strings, fake-provider backend coverage, service/repository/widget tests, startup documentation, and the executable cross-layer contract in `.trellis/spec/backend/llm-provider-integration.md` are present.

### Verification
- `npm run smoke`: 120 passed, 0 failed.
- `flutter test`: 190 passed.
- Targeted `flutter analyze --no-pub` for the 12 affected Dart files: no issues.
- Full `flutter analyze` still exits non-zero on six warnings under the pre-existing `build/midterm_presentation/ai_revision/` files; no affected task file is reported.
- `git diff --check` passes in both repositories.
- No live provider key was configured in this workspace, so upstream behavior was verified with a local fake OpenAI-compatible provider.

### Trellis Dispatch Note
- The four workstream roles were dispatched in `cr-llm-route-final`. This Trellis CLI's channel provider list is `claude|codex`; the installed Pi CLI had no configured provider credentials. Four Codex workers were therefore used as the available Trellis runtime. Their worker execution bridge failed before code changes (and the backend repo was outside the worker's writable root), so the coordinator completed the implementation and verification directly. No worker changes were integrated.
- No commit or push was made.
