# Design: Real LLM Route Generation

## Current Behavior

The Flutter repository is local-first. `AgentBrain` in `lib/services/agent_service.dart` matches prompts against bundled destinations and builds plans from `Destination.dailyPlan`. `AppRepository.createTripFromDestination` also fills activities from that catalog. The app has an `ApiClient` for auth and trip APIs and uses `TRIPWISE_API` as its base URL. The backend is the sibling Node project `../azurekiln-tripwise-server`; it uses Node 18 built-ins, a small router, and Bearer-authenticated routes.

## Change Boundary

The behavior gap is that the route shown as generated is static catalog data, and no model provider is called. The source of truth for provider credentials and model requests belongs in the existing server. Flutter owns request initiation, truthful source labels, user confirmation, and local persistence of the returned itinerary.

Expected files: server `src/config.js`, a new AI route/service module, `src/server.js`, `.env.example`, `README.md`, and backend smoke tests; app `lib/services/ai_service.dart`, `lib/pages/agent_page.dart`, the smallest repository/action changes needed to persist a typed plan, localization resources, and focused tests; Trellis task artifacts. Do not change unrelated auth, trip sync, or the destination catalog.

## Server Contract

Configuration: `LLM_API_BASE_URL` (OpenAI-compatible API root, default `https://api.openai.com/v1`), `LLM_API_KEY` (secret), `LLM_MODEL` (required to enable generation), and bounded `LLM_TIMEOUT_MS` (default 60000, maximum 120000). Call `{baseUrl}/chat/completions` using Node's built-in `fetch`. Keep the key only in server process configuration.

- `GET /api/ai/status` (Bearer): `{configured: boolean, model: string|null}`. Never expose the key or authorization header.
- `POST /api/ai/chat` (Bearer): `{message, locale}` -> `{reply, model}`. Limit message length; do not include local account/trip data unless it is part of the user message.
- `POST /api/ai/itinerary` (Bearer): `{prompt, locale}` -> `{itinerary: {destination, title, overview, days: [{dayIndex, activities: [{title, time, type, note}]}]}, model}`. Request JSON output from the provider, parse it, and validate every field and collection bound before returning it. `dayIndex` is zero-based and activity types use the six existing backend API values.

Use stable errors: 401 for auth, 400 for invalid input/model structure, 503 for missing config, 502 for upstream errors or invalid provider responses, and 504 for timeout. Error payloads must not include credentials or raw upstream response bodies. Do not log prompts, provider request headers, or provider response bodies.

Validation limits shared with Flutter: request message/prompt 1-4000 characters; locale at most 16 characters; chat reply 1-8000 characters. Itinerary destination 1-120 characters, title 1-120, overview 1-1000, 1-14 days with sequential unique zero-based indices, 1-8 activities per day and at most 60 total, activity title 1-120, optional note at most 300, and time either null or strict 24-hour `HH:mm`. Activity type must be one of `sightseeing`, `transport`, `food`, `hotel`, `shopping`, `free`. The Flutter model also has `ActivityType.location`; keep it out of generated itineraries until the backend trip API supports it. Reject incorrect shape, empty values, duplicate/nonsequential day indices, over-limit output, and model JSON that does not satisfy the complete contract.

## App Flow

Use the existing `ApiClient` base URL and `AuthService.accessToken`. Add an AI-specific request timeout of 70 seconds so the existing short auth/API timeout does not terminate model generation prematurely. A small AI service owns status/chat/itinerary decoding and maps server errors without exposing raw payloads. `AgentPage` queries status and chooses the local path when the endpoint is unavailable, unauthenticated, or reports no configured model. When configured, free-form travel questions use the remote chat endpoint and route-planning prompts use the structured itinerary endpoint. Keep local trip analysis and existing local mutation actions local; never attach repository trips or profile data to provider requests implicitly. If a configured provider request fails, show a localized failure and offer retry; do not use the local answer for that request.

Represent a returned route with a typed draft. The UI shows the destination, overview, and day-by-day activities as a model-generated suggestion, with an explicit create-trip action. The repository validates day bounds and nonempty activity titles again before constructing ordinary `Activity` records. Reuse current default trip-date behavior and packing defaults where appropriate. No action occurs until the user taps the create action.

Shared app contract for parallel work: `AiService.instance.status(bearer:)`, `chat(message:, locale:, bearer:)`, and `generateItinerary(prompt:, locale:, bearer:)`; result types `AiStatus(configured, model)`, `AiChatResult(reply, model)`, `GeneratedItinerary(destination, title, overview, days, model)`, `GeneratedItineraryDay(dayIndex, activities)`, and `GeneratedActivity(title, time, type, note)`. `AgentAction.createGeneratedTrip(itinerary:)` carries the draft to `AppRepository.createTripFromGeneratedItinerary(itinerary)`. Error types expose safe codes/messages only. Workers may refine signatures if they preserve these semantics and update the shared UI/domain boundary consistently.

Keep `AgentBrain` for local mode and preserve its existing tests/behavior. The conversation source label and header status must clearly distinguish local output from the configured remote model.

## Verification

Use a local fake OpenAI-compatible server for backend smoke coverage; tests must not call a paid external API. Verify provider headers/model forwarding, auth, missing config, provider timeout/failure, malformed output, response secrecy, and route bounds. Flutter tests cover status selection, error-without-fallback, invalid itinerary rejection, and explicit persistence of a valid model draft. Run `npm run smoke` in the sibling backend and `flutter analyze` plus focused tests in the Flutter repo.
