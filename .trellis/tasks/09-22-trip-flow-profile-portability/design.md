# Technical Design

## Boundaries

- Flutter UI: keep the existing `HomeShell` bottom navigation. Add only focused routes for trip detail, login, and settings.
- Flutter domain: keep `AppRepository` as the single owner of trip JSON. Add validated export/import methods there so UI does not parse storage payloads itself.
- Platform bridge: extend the existing `tripwise/storage` channel for backup file operations and add a dedicated `tripwise/huawei_account` channel for Account Kit sign-in.
- Backend: add `POST /api/auth/huawei` to `azurekiln-tripwise-server`. It accepts an Account Kit authorization code, exchanges it server-side, finds or creates a Huawei-linked user, and returns the existing token response shape.

## Data flow

1. Trip create: edit page creates the trip, then pushes `TripDetailPage`; system back pops to the source page.
2. Date picker: app-level `Locale('zh', 'CN')` and Material localization delegates control all Material pickers.
3. Members: edit page owns temporary chips/text input; repository receives a normalized unique list through `setMembers`.
4. Share: detail page asks a shared formatter for text and copies it to the clipboard.
5. Backup: repository validates a versioned `{version,trips,favorites}` payload before replacing in-memory state; native file bridge is optional on non-HarmonyOS platforms and clipboard fallback remains usable.
6. Huawei auth: Account Kit returns `authorizationCode` to Dart, Dart calls `/api/auth/huawei`, and AuthService adopts the same tokens/user response used by password login.

## Compatibility and failure handling

- Older local state without `version` remains readable; imports reject malformed root shape, invalid trip records, duplicate ids, invalid dates, and unknown enum values through existing model fallbacks where possible.
- Native channel absence, cancellation, unsupported device, and HTTP failure are user-visible errors and never mutate the session.
- Backend Huawei exchange is configured through environment variables; when not configured it returns a clear 501-style error rather than accepting unverified identifiers from the client.

## Scope exclusions

- No bottom-navigation redesign.
- No fake account, trip, or Huawei identity data.
- No changes to the remote OAuth2 gateway contract beyond the new server endpoint.
