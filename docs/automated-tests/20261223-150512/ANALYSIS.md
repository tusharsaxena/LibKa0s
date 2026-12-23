# Analysis — 20261223-150512

- **Addon:** LibKa0s 1.140.1 (release run, `--release 1.140.1`; `addonVersion` reads 1.140.0 because
  `v1.140.0` is the nearest tag `git describe` finds; `v1.140.1` is cut on this record's commit
  afterwards)
- **Verdict:** green
- **Commit:** `b5490300` (`feat/2026-12-23-load-notices`), clean: v1.140.1 (`LN-LK-REL2`, dated
  2026-12-23) over `LN-LK-02` (`3283712e`), the load-time notice as the end line alone, from the
  owner's ruling of 2026-12-23 (Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`).
- **Previous run:** [`20261223-123819`](../20261223-123819/) (at `afe69995`), v1.140.0's record and
  its local tag.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.140.1`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed (`blindFiles` 0,
`crashedFiles` 0). **55 of 55 frame-budget checks within budget** (`perf.budgets` 55 checked, 0
over), the same set as v1.140.0's record.

**One payload file moved, one key, no new file or major.** `Stepper.lua` 2 -> 3: the announcer
prints a host's end line alone and never the start line; `ANNOUNCE_STRINGS.ANNOUNCE_START`, the
start line's next-frame handle and the private `__announceFlush` are removed. This is the first
release run of v1.140.1; no run was discarded, and no function needed a split before it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261223-123819 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 572 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 7132 passed, 4 skipped, 0 failed, 7136 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7135 -> 7136 total |
| perf | pass | 12 scenarios, 55 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets unchanged |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 167670 |
| Functions | 23888 |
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

- **The machine was loaded.** Other test runs shared it, so code this release did not touch read
  slower than v1.140.0's record: `prepareIndexes` 343.501 ms (252.547 at v1.140.0),
  `index.itemNames` 49.756 (35.751), `index.drops` 103.794 (84.753), rows and bytes identical.
  `iconBrowser.gameTab` reads 29.102 ms against its 32 ms ceiling (19.229 at v1.140.0) and
  `iconBrowser.searchPerKey` 27.118 against 32 (13.700); both allocate exactly what they did
  (7527036 and 1791108 bytes), so the time is the machine's, as v1.139.1's record read the same
  figure.
- **No host registers in `tests/perf.lua`**, so the announcer is never reached past
  `Announce:Active()`. Every one-go scenario's bytes are identical to v1.140.0's, the recipe
  scenarios included (`recipes.indexOneGo` 6015688, `recipes.indexStep` 6017224, `recipes.rows`
  2354632).
- **The stepped scenarios took more steps, and their bytes follow the step count.**
  `prepareIndexesStep` 75.3 steps a run (55.3) and 29964208 bytes (29935960), `itemNamesStep` 13.7
  (12.0) and 4224272 (4221664), `export.csvStep` 82 steps (75) and 37866405 bytes (37863717),
  `export.textStep` 96 (87) and 30060856 (30057400): a slower machine fits less work in a 5 ms step,
  and each step costs its own few hundred bytes. Stepper 3 removes allocation (no next-frame handle
  at a `Begin`) and adds none, and no announcer runs here. `debuglog.reportLong` reads 98592 bytes
  (98576), 16 more, inside its 108000 ceiling. Largest step 7.438 ms whole and 6.450 ms for the
  item-name index alone (6.189 and 5.993 at v1.140.0), over the owner's 5 ms a step and under the
  suite's 10 ms fail line, as before.
- Every other check within its ceiling; counts (rows, binds, frames, searches) are exact, as before.

## What moved

Against the previous run (`20261223-123819`):

- **Payload:** `Stepper.lua` 2 -> 3 (key **3**). No file is new, no major is new, no `NEEDS_*` floor
  moves. The `CHANGELOG.md` block names the minor; the Stepper 3 document and its member manifest
  are current (`tests/test_versioning.lua` regenerates and compares them). The manifest's member list
  is unchanged from minor 2; the removal of `ANNOUNCE_STRINGS.ANNOUNCE_START` is a change to a
  member's contents, recorded in the Stepper 3 document and the old document's *Moving to version 3*.
- **Kit:** revision 81, unchanged.
- **Tests:** 7131 -> 7132 passed, 7135 -> 7136 total: `tests/test_stepper_announce.lua` 25 -> 26
  cases (new: a job running many frames prints nothing and arms no handle until its end line), its
  start-line cases and `tests/test_announce_seams.lua`'s rewritten to assert no start line and the
  end line unchanged, and `tests/test_stepper.lua`'s minor pin moved to 3; 20 cases were red on the
  old payload. The four skips are the declared ones, unchanged. The suite also ran green under
  `KA0S_KIT_CLIENT=forever` (7132 passed, 0 failed, 4 skipped, 7136 total) on the same tree, after
  the run.
- **Lint:** 572 files, 0/0, unchanged.
- **Complexity:** NLOC 167680 -> 167670, functions 23890 -> 23888 (`__announceFlush` and `armFlush`
  and the `startLine` helper gone, net of the new case), max CCN 15, 0 warnings. The highest CCN in
  `Stepper.lua` is 13 (`Announce.End`).
- **Band:** twenty files, unchanged; `LibKa0s/Stepper.lua` is 940 lines (967 at v1.140.0), under the
  band's floor.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried; `Stepper.lua` (940), the one moved file, is outside the band. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-23, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.140.0 touching them:** none. The payload diff since the tag is `Stepper.lua`
  alone; none of step 5's minors moved.
- **Note:** no host's scenarios or test-mode strips are affected.

## Actions

1. Tag `v1.140.1` on this record's commit (local); push `feat/2026-12-23-load-notices` and the tags
   `v1.140.0` and `v1.140.1`, and merge to `master`, on the owner's go-ahead only.
2. Re-vendor v1.140.1 into the four adopting hosts (`docs/releasing.md` step 8's v1.140.1 note):
   re-pin `Stepper` 3, and change each host test that asserted the start line to expect the end
   line alone (Drop Watcher's `tests/test_load_notices.lua`, Item Search's
   `tests/test_announce.lua`), with the settings and smoke-sheet text that promised a start line.
3. In-game smoke on WoW Forever, the bundle's sheet, not this repo's: one `Indexing done: ...` line
   with each job's time at login, no `Indexing: ...` line, once per session across hosts; nothing
   with the setting off.
