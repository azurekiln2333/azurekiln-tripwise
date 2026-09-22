# 执行计划

## Batch 1: Planning workspace

- [x] Add backward-compatible calendar projection and trip template/duplicate repository operations.
- [x] Add activity reorder/cross-day move and overlap detection service.
- [x] Add list/calendar/template UI and regression tests.
- [x] Run format, analyze and tests; commit `feat: add trip planning workspace`.

## Batch 2: Preparation and daily execution

- [x] Add milestones, departure checklist and deterministic due/overdue state.
- [x] Add a dedicated today action center and app-local reminder controls; defer system notifications behind the native adapter.
- [x] Add UI states and repository/service/widget tests; commit `feat: add trip preparation tools`.

## Batch 3: Finance and settlement

- [x] Add payer/participant shares, integer-cent split calculation and settlements.
- [x] Add manual currency/rate records and richer budget report.
- [x] Add finance UI and rounding/edge-case tests; commit `feat: add shared trip finance`.

## Batch 4: Documents, memories and sharing

- [x] Add masked travel documents, insurance and emergency contacts.
- [x] Add media references, journey statistics, complete share bundle and export warnings.
- [x] Add settings/privacy UI and import/export tests; commit `feat: add travel records and memories`.

## Batch 5: Local intelligence

- [x] Add deterministic conflict explanations, packing/finance risk suggestions and itinerary compression/comfort actions.
- [x] Add agent actions and widget coverage; commit `feat: expand local trip intelligence`.

## Batch 6: Sync and provider contracts

- [ ] Add sync state, local operation queue and conflict review model.
- [ ] Add backend client contracts and only then extend the separate Node server endpoints/smoke tests.
- [ ] Commit Flutter and backend independently with `feat: add trip sync foundation`.

## Validation Gate

- `dart format lib test`
- `flutter analyze`
- `flutter test --no-pub`
- `npm run smoke` in `D:\MyNewProjects\azurekiln-tripwise-server`
- `flutter build hap --debug` after HarmonyOS changes
- `git diff --check` and clean status in both repositories

## Commit Rules

- Each batch is a separate Conventional Commit.
- Never mix Flutter and backend files in one commit.
- Do not commit generated build output or fake external-service data.
