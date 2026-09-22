# Implementation Plan

1. Fix route stack and app-level Chinese localization; add regression coverage for create/detail/back and picker locale.
2. Replace the single companion text field with add/remove member controls and repository normalization tests.
3. Add shared trip text export and clipboard action in the detail app bar.
4. Add repository JSON export/import with atomic validation and tests for round-trip and invalid input preservation.
5. Reshape unauthenticated profile into a shell with a login route; add settings/about/feedback and data management screens.
6. Add Flutter Huawei auth service/channel contract and HarmonyOS Account Kit implementation.
7. Add the backend Huawei route and provider configuration, then extend server smoke coverage and client auth tests.
8. Run `dart format`, `flutter analyze`, `flutter test`, backend syntax/smoke tests, and inspect the final diff for scope leaks.

## Risk checkpoints

- Navigation must be verified from both home and trips tabs; no `pop` followed by replacement route.
- Import must parse and validate before assigning `_trips` or favorites.
- Huawei backend must never trust client-supplied OpenID/UnionID; only server-verified Account Kit response is accepted.
- Backend changes are in a separate repository and must be staged/committed independently from the Flutter repository.
