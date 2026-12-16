# Test feeds

One folder per Ansybl version. Each holds test feeds and `expected.json`, which declares by hand what reading and checking each feed must give. `test/fixtures_test.dart` runs them all.

**Kept for good.** FTL reads every Ansybl version it ever supported (decision D7). Once released, a fixture and its expected result are never edited or deleted: a change that breaks one is a bug. Fixes and new cases add new fixtures. `tool/make_fixtures.dart` adds missing fixtures and refuses to change existing ones.

**Test-only keys.** The 1.0 fixtures are signed with keys whose seeds are published in `tool/make_fixtures.dart`. A signature by them proves nothing outside these tests.

**What these can't prove.** Fixtures signed by FTL's own port of the signing rules can't show where that port differs from the reference code. Feeds signed by other software (snapshots of live feeds) cover that.

**Snapshots.** `develgame-*.ansybl` are copies of live DevelGame feeds, signed by DevelGame's software: they're the cross-check above. They aren't made by the tool; their expected results were added to `expected.json` by hand, and the tool keeps them. Fields no signature covers may be redacted (each snapshot's `_ftl_snapshot` field says what).
