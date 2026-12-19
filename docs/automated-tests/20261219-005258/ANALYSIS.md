# Analysis — 20261219-005258

- **Addon:** LibKa0s 1.136.0 (release run, `--release 1.136.0`; `addonVersion` reads 1.136.0 because
  the local tag `v1.136.0` is the nearest `git describe` finds; `release` is the version this run is
  for)
- **Verdict:** green
- **Commit:** `b496e2ac` (`feat/2026-12-18-npc-search`), clean: v1.136.0 re-cut with `NS-FIX-7` of
  Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/` (a Pawn score that never comes settles at once,
  and the verdict engine's score retry is bounded per tick, after the owner's WoW Forever `[TIMING]`
  log of 2026-12-19 showed four or five frames of 130-200 ms after every Item Search window). The
  record (this bundle, its `RESULTS.md` row, and the changelog's release-gate lines) follows as one
  commit, which the local tag is moved to.
- **Previous run:** [`20261218-232151`](../20261218-232151/) (at `0c238291`), the `NS-FIX-5` re-run.
  Its record stays frozen: v1.136.0 was never pushed, so this run replaces it as the release's record
  rather than recording a new release.

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.136.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.136.0 was verified across **three**
suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261218-232151 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 511 files | [`lint.txt`](lint.txt) | 510 -> 511 files (the new suite) |
| tests | pass | 6514 passed, 4 skipped, 0 failed, 6518 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6508 -> 6518 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 149176 |
| Functions | 21149 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip, and the change is a frame-time fix, so what it bounds is stated here
as a design figure, not a measurement. The owner's log (WoW Forever, 2026-12-19) put a retry pass at
130-200 ms for 13-16 pending links, about 10-13 ms a judgment. Before: every pending link judged in
one frame, every second, five times, and queued again by every window paint. After: no more than
`Gear.SCORE_PER_TICK` (4) judgments a tick, and the tick stops once `Gear.SCORE_BUDGET_MS` (4) of
`debugprofilestop` time is spent, one judgment always, so a tick costs about one judgment in that
client; a link Pawn still has no data on is not judged at all; a given-up link is not queued again
until the gear moves. The links in that log (random-suffix base links and effect-only trinkets and
rings, which Pawn reads no stats on) no longer reach the retry: they settle at their first judgment.
The in-game figure is the owner's smoke, not this run's.

**Complexity:** the Pawn scorer's closure (`VerdictScore.lua` 358-368) reads CCN 15, at the limit and
not above it (two guard lines and three early answers); `retryScores` 14, `tryScore` 7, `noData` 5,
`pawnNone` 5.

## What moved

Against the previous run (`20261218-232151`):

- **Payload:** `VerdictScore.lua` minor 1 -> **2** (`PawnScorer`'s scorer answers no score, never
  `"pending"`, for an item the client shows no stat on that Pawn has no data on) and `VerdictGear.lua`
  minor 2 -> **3** (the bounded retry, `Gear.SCORE_PER_TICK`, `Gear.SCORE_BUDGET_MS`). Both had
  shipped, so both minors move; the Verdict key is 4.1.1.1.1.1.1.1.2.3.3, its document and member
  manifest written, the 4.1.1.1.1.1.1.1.1.2.3 document superseded. No major is new and no `NEEDS_*`
  floor rises. ForeverDB 7.1 unchanged.
- **Kit:** revision 77, unchanged.
- **Tests:** 6504 -> 6514 passed, 6508 -> 6518 total, per [`test-cases.md`](test-cases.md): the new
  `test_verdict_score_retry.lua` (ten cases, invented items); `test_verdict_gear.lua` re-pins both
  minors in its existing case. The four skips are declared skips, not passes. The suite also ran
  green under `KA0S_KIT_CLIENT=forever` (6514 passed, 0 failed) before this run.
- **Lint:** 511 files, still 0/0.
- **Complexity:** NLOC 148951 -> 149176, functions 21118 -> 21149; averages unchanged; max CCN 15
  with 0 warnings.
- **Band:** fourteen files, unchanged in membership and none of them touched. `VerdictGear.lua` is
  608 lines and `VerdictScore.lua` 427, both outside the band.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; no change in this release touched one, and no trigger fired. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-19, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 0
- **Note:** the re-cut moved `ForeverDB.lua`, `VerdictScore.lua` and `VerdictGear.lua` and added
  `ForeverDBCreatures.lua`; none of step 5's minors moved, and no host's scenarios or test-mode
  strips are affected. Ka0s Drop Watcher's simulator covers the Verdict reads through `Sim:Cover`;
  neither change adds a read.

## Actions

1. Move the local tag `v1.136.0` to the record commit (done locally); push it and merge
   `feat/2026-12-18-npc-search` to `master` on the owner's go-ahead.
2. Re-vendor this v1.136.0 into Ka0s Item Search (and Ka0s Drop Watcher at its next re-vendor); a
   suite pinning `VerdictGear` 2 or `VerdictScore` 1 re-pins. The bundle's lead owns it.
3. Smoke in game on WoW Forever with `/is debug on`: open the window over creature 7045 and watch for
   the `score retry` lines and long frames after it; expect no "gave up" batch for random-suffix and
   effect-only items, and no retry frame over about one judgment. That row belongs to the bundle's
   smoke sheet, not to this repo.
