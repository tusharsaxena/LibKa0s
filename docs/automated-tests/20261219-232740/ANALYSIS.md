# Analysis — 20261219-232740

- **Addon:** LibKa0s 1.137.0 (release run, `--release 1.137.0`; `addonVersion` reads 1.137.0 because
  the local tag `v1.137.0`, cut at `1e5d8d71` and moved to this record's commit afterwards, is the
  nearest `git describe` finds)
- **Verdict:** green
- **Commit:** `e31e4032` (`feat/2026-12-19-perf-loads-windows`), clean: v1.137.0 with `PL-LK-R`, the
  fixes for an independent review's findings against the first record (`02e1ea71`, `e31e4032`).
- **Previous run:** [`20261219-222452`](../20261219-222452/) (at `f960fb64`), v1.137.0's first
  record. It stays frozen; this run supersedes it as the release's record, and the tag moves here.
- **A run not kept:** a first re-run at `02e1ea71` read complexity 1 over CCN 15 (`questIndexFor` in
  `LibKa0s/ForeverDB.lua`, 16, from the step tick). The tag's preconditions refuse that, so its
  bundle was deleted uncommitted; `e31e4032` brings the builder back under 15.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.137.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. The stepped creature
index build's largest step fell from 7.375 ms to **5.476 ms** against the owner's 5 ms a step.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261219-222452 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 531 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 6634 passed, 4 skipped, 0 failed, 6638 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6634 -> 6638 total |
| perf | pass | 10 scenarios, no budget line printed (`budgets` 0/0) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | largest step 7.375 -> 5.476 ms |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 152771 |
| Functions | 21663 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 15 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixture is
invented data generated in code (`tests/fixture_fdb_large.lua`, 268000 index rows); no row is
ForeverDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 196.697 | 268000 | 26192480 | 1.0 | 178.140 |
| `index.drops` | 1 | 83.571 | 185000 | 7638824 | 1.0 | 83.571 |
| `index.skins` | 1 | 6.654 | 12000 | 1596968 | 1.0 | 6.654 |
| `index.vendors` | 1 | 11.970 | 18000 | 4630808 | 1.0 | 11.970 |
| `index.quests` | 1 | 40.323 | 24000 | 7897648 | 1.0 | 40.323 |
| `index.npcNames` | 1 | 15.697 | 20000 | 2533280 | 1.0 | 15.697 |
| `index.questTitles` | 1 | 6.824 | 9000 | 1200848 | 1.0 | 6.824 |
| `prepareIndexesStep` | 3 | 244.625 | 268000 | 25710896 | 42.7 | 5.476 |
| `verdict.judgeGear` | 200 | 0.381 | 1 | 7853.3 | 2.6 | 1.027 |
| `verdict.judgeGear.noTree` | 200 | 0.967 | 1 | 8840.1 | 7.6 | 1.270 |

- **The stepped build** (`PL-LK-R`). The two builds that ran whole inside one step at the first
  record now step: the name indexes sort their ids in runs of 256 merged a tick an entry, and the
  shell's item -> quests index yields between quests. Steps 38.7 -> 42.7, the largest 7.375 ->
  5.476 ms. Over five runs at the change the largest step read 5.1 to 6.4 ms: what is left over
  5 ms is a collector pause or a loop body that lands past the budget, not a build a step cannot
  split. The suite's fail line is still 10 ms (2 x the budget, `performance.md` v2.136.0). The
  stepped build allocates up to some 0.8 MB more for the merge buffer (25,190,800 -> 25,710,896 in
  this run, up to 25,996,448 over the five); its ceiling moved 25,700,000 -> 26,520,000.
- **The verdict judge** (LibKa0s#152). Unchanged from the first record: Pawn calls per judged item
  2.6 with a talent tree, 7.6 without (4.0 and 11.0 before), worn-item calls after the first 0.531
  under the 0.75 ceiling. Most of what is left is the drop's own value (`evaluate.scorer.drop` 0.281
  of 0.372 ms an item). The cut is short of the issue's "at least half" (35% and 31%), so #152 is not
  closed on the library change; the in-game figure is the owner's smoke. The judge's kept scorer now
  lives at most `Gear.SCORER_TTL` (10 s), which costs one worn-item re-read per 10 s at most and does
  not move these figures (the scenario's clock stands still).
- **Budget lines:** `tests/perf.lua` does not check through the kit's `perf_budget.lua`, so
  `perf.budgets` reads 0 checked, 0 over; the suite's own ceilings and fail lines judge it, exit 0.

## What moved

Against the previous run (`20261219-222452`):

- **Payload:** `ForeverDBCreatures.lua` 1 -> 2, so the ForeverDB key is **8.2.1** (its document and
  member manifest renamed from 8.1.1). `ForeverDBLoad.lua` 1 (a base and a Full asked in one frame
  no longer load in one frame), `VerdictGear.lua` 4 (`Gear.SCORER_TTL`) and `ForeverDB.lua` 8 (the
  builder's tick, `fileQuest` filing a table's ids) change inside unreleased minors. No `NEEDS_*`
  floor rises; the kit is unchanged at revision 78.
- **Tests:** 6630 -> 6634 passed, 6634 -> 6638 total: a base and a Full in one frame
  (`test_foreverdb_load`), an edited Pawn scale read once the scorer's lifetime ends
  (`test_verdict_judge_cache`), no long list sorted in a step and the quest index over several steps
  (`test_fdb_large_fixture`); each was red before its fix. A frozen clock's stepped build re-pinned
  at one call (two before), and ForeverDBCreatures re-pinned at 2. The four skips are the declared
  ones, unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (6634 passed, 0 failed).
- **Lint:** 531 files, 0/0, unchanged.
- **Complexity:** NLOC 152636 -> 152771, functions 21645 -> 21663, max CCN 15, 0 warnings.
- **Band:** fourteen files -> fifteen. `LibKa0s/ForeverDBCreatures.lua` joins at 1030 (978 before:
  the run sort and the stepped quest job), accepted with a seam and a 1100-line trigger.
  `LibKa0s/ForeverDB.lua` 1294 -> 1295 re-ruled (one private line, no public member). Both
  dispositions are in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fifteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried from the previous run; `ForeverDB.lua` re-ruled and `ForeverDBCreatures.lua` accepted by `PL-LK-R`. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-19, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list, as at the first record
- **Commits since the first record touching them:** none (`PL-LK-R` moved ForeverDB, ForeverDBLoad,
  ForeverDBCreatures and VerdictGear only)
- **Note:** the first record's answer stands; no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-19-perf-loads-windows` and the local tag `v1.137.0` (moved to this record's
   commit), and merge to `master`, on the owner's go-ahead only.
2. Re-vendor v1.137.0 into every consumer: as the first record's actions, plus re-pin a suite
   pinning `ForeverDBCreatures` 1 or a frozen clock's stepped build at two calls.
3. LibKa0s#152 stays open until the owner's in-game check of the badge cost.
4. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo.
