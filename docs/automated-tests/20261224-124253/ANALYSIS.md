# Analysis — 20261224-124253

- **Addon:** LibKa0s 1.141.0 (release run, `--release 1.141.0`; `addonVersion` reads 1.140.1 because
  `v1.140.1` is the nearest tag `git describe` finds; `v1.141.0` is cut on this record's commit
  afterwards, on the owner's go-ahead)
- **Verdict:** green
- **Commit:** `e26471e9` (`feat/2026-12-24-is-toys`), clean: v1.141.0 (`LK-TOY-REL`, dated
  2026-12-24) over `LK-TOY-1` (`efb3c099`), `ForeverDB.IsToy` and the world-to-map peel, for toys in
  Ka0s Item Search's Still need (Ka0sAddonsCommonTasks `docs/2026-12-24-IS_TOYS/`).
- **Previous run:** [`20261223-150512`](../20261223-150512/) (at `b5490300`), v1.140.1's record.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.141.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed (`blindFiles` 0,
`crashedFiles` 0). **55 of 55 frame-budget checks within budget** (`perf.budgets` 55 checked, 0
over), the same set as v1.140.1's record.

**One payload file moved, one file new, one key, no new major.** `ForeverDB.lua` 10 -> 11 adds
`IsToy(itemID)`; `ForeverDBSpots.lua` arrives at 1 with `WorldToMap` and `Spots` moved out of the
shell unchanged, the seam `ForeverDB.lua`'s band cell named. The key is **11.4.3.1**. This is the
first release run of v1.141.0; no run was discarded, and no function needed a split before it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261223-150512 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 574 files | [`lint.txt`](lint.txt) | 572 -> 574 files |
| tests | pass | 7140 passed, 4 skipped, 0 failed, 7144 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7136 -> 7144 total |
| perf | pass | 12 scenarios, 55 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets unchanged |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 167799 |
| Functions | 23914 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code; no row is ForeverDB's or QuestieDB's.

- **No scenario reads what this release changed.** `tests/perf.lua` measures no toy lookup (`IsToy`
  is one guarded table read) and no spot or world-to-map conversion, so the move of `WorldToMap` and
  `Spots` to `ForeverDBSpots.lua` is not on any measured path. The four `fdbSearch.*` and three
  `fdbSources.*` checks, the ones that read the ForeverDB shell, report the same bytes, rows and finds
  as v1.140.1's record; only their milliseconds differ.
- **The machine read slightly faster than v1.140.1's run.** `prepareIndexes` 324.772 ms (343.501),
  `index.itemNames` 43.522 (49.756), `iconBrowser.gameTab` 24.931 against its 32 ms ceiling (29.102)
  and `iconBrowser.searchPerKey` 17.478 against 32 (27.118), each with exactly the bytes it allocated
  before (7527036 and 1791108 for the two icon-browser checks).
- **The stepped scenarios' step counts moved with the machine, and their bytes with the steps.**
  `prepareIndexesStep` 65.3 steps a run (75.3) and 29958984 bytes (29964208), `itemNamesStep` 14.0
  (13.7) and 4222968 (4224272); `export.csvStep` 96 steps (82) and 37871781 bytes (37866405),
  `export.textStep` 105 (96) and 30064312 (30060856); `iconBrowser.searchWarm` 10 steps (8) and
  `options.fontPreload` 7 (6), each within its step ceiling and with its bytes unchanged. None of
  those files moved. Largest step 6.350 ms, the item-name index's alone (7.438 and 6.450 at v1.140.1),
  over the owner's 5 ms a step and under the suite's 10 ms fail line, as before.
- Every other check within its ceiling; counts (rows, binds, frames, searches) are exact, as before.

## What moved

Against the previous run (`20261223-150512`):

- **Payload:** `ForeverDB.lua` 10 -> 11 and `ForeverDBSpots.lua` new at 1 (key **11.4.3.1**), loaded
  by `LibKa0sForever.xml` after `ForeverDBLoad.lua` and paired on the shell (`__spotsMinor`,
  `__spotsShellMinor`). No major is new and no `NEEDS_*` floor moves. The `CHANGELOG.md` block names
  both minors; the ForeverDB 11.4.3.1 document and its member manifest are current
  (`tests/test_versioning.lua` regenerates and compares them), and the manifest adds `IsToy` and
  nothing else.
- **Kit:** revision 81, unchanged. The toy cases add a `toy` table of invented ids to the kit's
  fixture per case; the fixture itself carries none.
- **Tests:** 7132 -> 7140 passed, 7136 -> 7144 total: `tests/test_foreverdb_toys.lua` is new (7 cases,
  every one red under ForeverDB minor 10), and `tests/test_foreverdb.lua` gains the case that proves
  the shell alone has neither `WorldToMap` nor `Spots` (red under minor 10) and re-pins minor 11, the
  four-file `MODULES` set and the member list with `IsToy`. The four skips are the declared ones,
  unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (7140 passed, 0 failed, 4
  skipped, 7144 total) on the same tree, before the run.
- **Lint:** 572 -> 574 files (`LibKa0s/ForeverDBSpots.lua` and `tests/test_foreverdb_toys.lua`), 0/0.
- **Complexity:** NLOC 167670 -> 167799, functions 23888 -> 23914 (the new suite's cases and
  `IsToy`; the moved functions are counted once, in their new file), max CCN 15, 0 warnings.
- **Band:** twenty files, unchanged in membership. `LibKa0s/ForeverDB.lua` 1452 -> 1201: its cell's
  trigger (any added line) fired with `IsToy` and was acted on by the peel its cell named, and the cell
  is re-ruled with the next seam (the minor 2 lookups) and a new trigger (1300 lines, or the next public
  member after minor 11). `LibKa0s/ForeverDBSpots.lua` is 324 lines, outside the band.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried; `ForeverDB.lua` (1201) peeled on its named seam and re-ruled there; `ForeverDBSpots.lua` (324), the new file, is outside the band. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-24, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.140.1 touching them:** none. The payload diff since the tag is `ForeverDB.lua`,
  the new `ForeverDBSpots.lua` and `LibKa0sForever.xml`; none of step 5's minors moved.
- **Note:** no host's scenarios or test-mode strips are affected by the library. Ka0s Item Search's own
  test mode answers the new toy lookup through its own reader, which is that host's change
  (`IS-TOY-2`).

## Actions

1. Tag `v1.141.0` on this record's commit; push `feat/2026-12-24-is-toys` and the tag, and merge to
   `master`, on the owner's go-ahead only.
2. Re-vendor v1.141.0 into Ka0s Item Search alone (the owner's ruling of 2026-12-24, `IS-TOY-1`;
   `docs/releasing.md` step 8's v1.141.0 note): it loads the library through
   `Loader.libKa0sFiles`, so the new file needs no loader line; re-pin any `ForeverDB` 10 pin at 11.
   The other hosts take it at the next collection-wide re-vendor.
3. In-game smoke on WoW Forever, the bundle's sheet, not this repo's: a creature-dropped toy the
   player lacks listed in Still need, and one the player has not listed.
