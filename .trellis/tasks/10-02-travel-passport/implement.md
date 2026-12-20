# Implementation

- [x] Recover reviewed proposal and persist requirements/design; user continued
  after the detailed proposal in the preceding session.
- [x] Core: typed models/rules, repository events, kits and JSON persistence;
  deterministic time/idempotency/import/cold-load regressions.
- [x] UI: passport/covers/kits, guest/signed-in/Home entries, typed tab links,
  Chinese/English text and executable widget tests.
- [x] Independent cross-layer review and scoped fixes.
- [x] flutter analyze --no-pub; flutter test --no-pub --concurrency=1;
  node --test test/native/*.cjs; git diff --check;
  flutter build hap --debug --no-pub.
- [x] Record confirmed contracts/results; check device availability once and
  report actual device verification separately.
- [x] Prepare narrow conventional commit; exclude prior unrelated work and
  ohos/build-profile.json5. Honor existing authorization; otherwise show plan.
- [ ] Execute the reviewed commit plan after confirmation; no commit or push
  performed in this continuation.

Core agent owns new model/service, AppRepository and core tests.
UI agent owns passport/editor/widgets, Home/Profile/TripDetail, ARBs/generated
localizations and widget tests. Root owns task/spec records and integration.
Agents must not commit. Do not run competing Flutter builds/tests.

## Final Verification (2026-10-02)

- Full analysis: no issues.
- Full Flutter suite: 183 passed, concurrency 1, exit 0. Includes 13 core growth,
  4 real ZIP/recycle integration and 8 passport widget tests.
- Native adapter/startup suite: 23 passed, exit 0.
- Debug HAP: build/ohos/hap/entry-default-signed.hap compiled successfully.
- Whitespace/context manifests: passed. The existing large quality guideline
  exceeds injection size; relevant beginning and scenario/test sections were
  explicitly read, and the new compact travel-growth spec is in both manifests.
- Device list was empty; no installation or device pixel verification claimed.
- Independent final review: findings resolved, no remaining confirmed defect.

The first whole-suite pass exposed a Home placement regression: the passport
card pushed the saved trip out of the first rendered lazy slivers. Moving the
card below the trip restored the unchanged startup test. Review also caught the
journal dialog's day-1 default conflicting with today's reward condition; it
now defaults to today's in-range calendar day, with an actual day-2 save/award
widget regression. Final full suite and build were run after these fixes.

Logs remain ignored under .dart_tool/passport-full-test.log and
.dart_tool/passport-hap-build.log. Persistent contracts are recorded in
.trellis/spec/frontend/travel-growth.md. Previous trip-status/native-startup
and local signing work remains outside the proposed passport commit.
