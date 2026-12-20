# Current Architecture Findings

- The Flutter app lives at `D:/MyOtherNewProj/tripwise`; the existing Node backend is the sibling repository `D:/MyOtherNewProj/azurekiln-tripwise-server`.
- Flutter `lib/config.dart` sets `kApiBaseUrl` from `TRIPWISE_API` (default `http://192.168.68.78:8787`). `ApiClient` already sends JSON and optional Bearer auth. `AuthService.instance.accessToken` is available.
- The server is a dependency-free Node >=18 HTTP service. `src/server.js` registers route modules; `src/auth.js` exports `requireAuth`; trip routes use that middleware. Configuration reads `process.env` directly. No LLM route or provider config exists.
- `lib/services/agent_service.dart` documents that `AgentBrain` is local and uses `_repo.destinations`, `Destination.dailyPlan`, and localized templates. `AppRepository.createTripFromDestination` calls `_fillItinerary` to materialize that static daily plan.
- The Flutter worktree contains pre-existing user changes across `.trellis/spec`, `lib/`, `ohos/`, and `presentation/`. The backend worktree was clean at inspection. Preserve all pre-existing app changes and keep edits scoped to the AI integration.
- No provider SDK or Flutter secure-storage dependency is needed: use Node's built-in `fetch` and keep provider credentials in the server environment. The app calls only the Tripwise API, authenticated with its existing access token.
