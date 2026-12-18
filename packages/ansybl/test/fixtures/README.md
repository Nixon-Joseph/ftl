# Test feeds

One folder per Ansybl version. Each holds test feeds and `expected.json`, which declares by hand what reading and checking each feed must give. `test/fixtures_test.dart` runs the 1.0 feeds and `test/fixtures_1_1_test.dart` the 1.1 ones.

**Kept for good.** FTL reads every Ansybl version it ever supported (decision D7). Once released, a fixture and its expected result are never edited or deleted: a change that breaks one is a bug. Fixes and new cases add new fixtures. `tool/make_fixtures.dart` (1.0) and `tool/make_fixtures_1_1.mjs` (1.1) add missing fixtures and refuse to change existing ones.

**Test-only keys.** The 1.0 fixtures are signed with keys whose seeds are published in `tool/make_fixtures.dart`. A signature by them proves nothing outside these tests.

**What these can't prove.** Fixtures signed by FTL's own port of the signing rules can't show where that port differs from the reference code. Feeds signed by other software (snapshots of live feeds) cover that.

**Snapshots.** `develgame-*.ansybl` are copies of live DevelGame feeds, signed by DevelGame's software: they're the cross-check above. They aren't made by the tool; their expected results were added to `expected.json` by hand, and the tool keeps them. Fields no signature covers may be redacted (each snapshot's `_ftl_snapshot` field says what).

## Ansybl 1.1

A 1.1 feed is a folder of files (a feed root), not one document, so each fixture is one or more feed-root folders, each named after its identity's fingerprint as a real feed root is. A fixture with several steps (`1/`, `2/`, …) is the same feed seen by a reader polling it: a rollback, a hard redaction or a move only shows against what was held before.

**Made by the spec's own code.** `spec/` is a byte-for-byte copy of the spec's `examples/1.1/` (deshittify PR #6, revision 2, commit `e14d6d7`, MIT; D41): the example feed, its lists and `test-vectors.json`. Every other 1.1 fixture is that example with one thing changed, built by `tool/make_fixtures_1_1.mjs` with the spec's reference publisher (`schema/v1.1/ansybl11.js`). So the 1.1 feeds are signed and chained by software FTL didn't write: they are the cross-check the 1.0 snapshots are for 1.0. Running the tool needs a checkout of the spec at that commit with `npm install` done in its `schema/`; CI only reads the committed files.

**The reference checker's verdict** on each feed root, on its own, is recorded in `expected.json` as `reference`, and FTL's checker must agree with it, except where `differsFromReference` says why: a reader must skip entry types it doesn't know (CORE §6.1) and treat a short open chunk as a stale cache (CHUNK §8.1), where the reference checker, written for publishers, reports both.

**Test-only key.** The example is signed with RFC 8032's TEST 1 key, whose private half is public; the extra identities in the move and rotation fixtures are derived from published labels. Nothing they sign proves anything outside these tests.

**Not fixtures: the demo feeds.** `demo/1.1/` at the top of the repository holds 1.1 feeds to try in the app on a phone, served from GitHub (see `demo/README.md`). They're made by `tool/make_demo_1_1.mjs`, the same way, and checked by `test/demo_test.dart`. Unlike fixtures they may be remade at any time.
