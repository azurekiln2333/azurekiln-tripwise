# Real LLM Route Generation Backend

## Goal

Make Tripwise's assistant call a real LLM through the existing Tripwise server. Generated itinerary content must come from the configured model, and the user must be able to add that generated itinerary to the local trip list. Keep the current local assistant available as an explicitly identified fallback.

## Requirements

- Configure an OpenAI-compatible provider on the server with environment variables for API base URL, API key, and model. The provider key must remain on the server and must not be bundled into Flutter, returned by an endpoint, written to logs, or persisted in Trellis artifacts.
- Add authenticated server endpoints for AI configuration status, conversational completion, and structured itinerary generation. Requests must use the existing authenticated API contract.
- Validate user input and model output at the server boundary. Bound prompt size, itinerary day count, activities per day, activity title, time, and activity type. Handle unconfigured, upstream, timeout, and malformed-model-response cases with stable non-secret error responses.
- The Flutter app calls the backend through the existing `TRIPWISE_API` base URL and the current access token. When no configured AI backend is available, it may use `AgentBrain`, but the UI must identify that response as local.
- When the backend reports that a model is configured, free-form travel questions and itinerary requests use the model. Requests that operate on existing local trip state or return existing local mutation actions remain local; do not send repository data to the provider implicitly. A failed model request must be shown as an error and must not silently replace the answer with local catalog content.
- A generated itinerary is presented as an explicit user action before it is written into the local repository. Persist generated activity titles, day indices, times, and types as normal `Trip`/`Activity` data. Keep the generated itinerary source visible in the conversation.
- Preserve local-first behavior and existing destination catalog flows. Do not require AI credentials to launch or use the rest of the app.

## Acceptance Criteria

- [ ] Server documentation and `.env.example` describe provider configuration and startup. An unset key/model reports AI unavailable without breaking other APIs.
- [ ] Authenticated status reports configured state and model name only; it never returns the provider API key. AI endpoints reject missing/invalid authentication.
- [ ] A backend test with a local fake OpenAI-compatible endpoint proves the server forwards the configured model/key, returns parsed chat/itinerary content, validates the response, and does not disclose the key.
- [ ] Flutter displays a distinct remote-model or local-mode state. Remote chat and generated route replies are labeled by their actual source.
- [ ] A model-generated route can be reviewed and explicitly added as a normal local trip with valid dates and activities. Invalid model output cannot mutate the repository.
- [ ] Missing backend/configuration uses the existing local assistant. Upstream failure after a configured response is shown as an error, not disguised as local AI output.
- [ ] `npm run smoke` passes in the backend repo; `flutter analyze` and focused Flutter tests pass in the app repo.

## Constraints

- The Flutter app already points to the sibling server through `TRIPWISE_API`; do not introduce a second provider credential in the app. The provider key is configured in the server runtime environment.
- The model has no live search, map, booking, or opening-hours tool in this MVP. Present generated locations and schedules as suggestions, and do not invent coordinates, current availability, prices, or booking state.
- Existing uncommitted changes in the Flutter repository are user work and are outside this task unless a specific file is required; inspect and preserve them.
