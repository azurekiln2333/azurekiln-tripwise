# LLM Provider Integration

## Scenario: Authenticated itinerary and chat generation

### 1. Scope / Trigger
- Trigger: an OpenAI-compatible provider is called by the Node backend and consumed by the Flutter assistant. This is a cross-layer API and secret-configuration contract.
- Provider credentials belong to the server process. The app receives model output through the Tripwise API and never receives the provider key.

### 2. Signatures
- `GET /api/ai/status` with Tripwise Bearer auth returns `{ configured: boolean, model: string | null }`.
- `POST /api/ai/chat` with `{ message: string, locale: string }` returns `{ reply: string, model: string }`.
- `POST /api/ai/itinerary` with `{ prompt: string, locale: string }` returns `{ itinerary, model }`.
- `itinerary` is `{ destination, title, overview, days }`; each day is `{ dayIndex, activities }`; each activity is `{ title, time, type, note }`, with `note` nullable.
- Flutter calls these through `AiService`, using `ApiClient` and the existing access token.

### 3. Contracts
- `LLM_API_BASE_URL` is an OpenAI-compatible API root, defaulting to `https://api.openai.com/v1`; `LLM_API_KEY` and `LLM_MODEL` are required to enable generation. `LLM_TIMEOUT_MS` defaults to `60000` and is bounded to `1000..120000`.
- The server calls `{baseUrl}/chat/completions` with `Authorization: Bearer <LLM_API_KEY>`. It must not return or log the key, authorization header, prompt, or raw provider body.
- Requests require a plain object, a 1..4000 character prompt/message, and a locale of at most 16 characters. Chat replies are 1..8000 characters.
- Itineraries have 1..14 sequential zero-based days; 1..8 activities per day and at most 60 total. Destination and title are 1..120 characters, overview 1..1000, activity title 1..120, note at most 300, and time is null or strict `HH:mm`. Activity types are `sightseeing`, `transport`, `food`, `hotel`, `shopping`, or `free`.
- Stable server errors are `401` auth, `400` invalid input, `503` provider not configured, `502` provider/response failure, and `504` timeout. Error bodies must be sanitized.
- Flutter uses a 70-second generation timeout. If status is unavailable or unconfigured, the assistant may use its explicitly labeled local behavior. Once a configured model request starts, failures show a localized error and must not be replaced with a local answer. Local trip/profile data is never attached implicitly. A generated itinerary is only persisted after the user taps its create action; invalid drafts produce no partial write.

### 4. Validation & Error Matrix
| Condition | Server behavior | App behavior |
|---|---|---|
| Missing/invalid Tripwise token | `401` | Do not submit; show request failure if a request was attempted |
| Invalid request body or length | `400` | Map to a safe localized error |
| Missing provider key/model | `503`; status reports `configured: false` | Use labeled local mode |
| Upstream error or invalid model JSON/schema | `502`, sanitized | Show model request error; do not use local reply |
| Provider timeout | `504` | Show timeout/request error |
| Invalid app-side draft | No server write; repository rejects before mutation | Keep trip list unchanged |

### 5. Good/Base/Bad Cases
- Good: a valid prompt reaches the configured model; a valid itinerary is labeled with the model and is added locally only after confirmation.
- Base: no provider is configured; other server APIs stay usable and the app labels local knowledge responses as local.
- Bad: the app embeds `LLM_API_KEY`, sends trip/profile data implicitly, trusts unvalidated model JSON, or silently substitutes local text after a configured request fails.

### 6. Tests Required
- Backend `npm run smoke`: assert auth gates, provider model/key forwarding, JSON mode, exact input/output limits, malformed provider response rejection, timeout mapping, missing-config behavior, and absence of prompt/key/upstream-body markers from logs.
- Flutter AI service tests: assert request path/body/Bearer/timeout, response decoding, and rejection of unsupported types or malformed day indices.
- Flutter Agent widget tests: assert configured model/source labels, explicit itinerary persistence, and no local substitution after model failure.
- Repository tests: assert valid itinerary conversion and unchanged trip count for an invalid draft.

### 7. Wrong vs Correct
#### Wrong
```dart
final response = await api.post('/chat/completions', {
  'api_key': providerKey,
  'trips': repository.trips.map((trip) => trip.toJson()).toList(),
});
```

#### Correct
```dart
final result = await aiService.generateItinerary(
  prompt: userPrompt,
  locale: l10n.localeName,
  bearer: authService.accessToken,
);
// Persist only after the user confirms the returned draft.
```
