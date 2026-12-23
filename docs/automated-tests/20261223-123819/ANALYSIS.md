# Analysis — 20261223-123819

- **Addon:** LibKa0s 1.140.0 (release run, `--release 1.140.0`; `addonVersion` reads 1.139.1 because
  `v1.139.1` is the nearest tag `git describe` finds; `v1.140.0` is cut on this record's commit
  afterwards)
- **Verdict:** green
- **Commit:** `afe69995` (`feat/2026-12-23-load-notices`), clean: v1.140.0 (`LN-LK-REL`, dated
  2026-12-23) over `LN-LK-01` (`2025ef26`), the load-time announcer from the owner's request of
  2026-12-23 (Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`).
- **Previous run:** [`20261222-230226`](../20261222-230226/) (at `a8a57746`), v1.139.1's record and
  its tag.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.140.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed (`blindFiles` 0,
`crashedFiles` 0). **55 of 55 frame-budget checks within budget** (`perf.budgets` 55 checked, 0
over), the same set as v1.139.1's record.

**Four payload files moved, three keys, no new file or major.** `Stepper.lua` 1 -> 2 (the
announcer, `Stepper.Announce` and the three `ANNOUNCE_*` members), `ForeverDBLoad.lua` 2 -> 3,
`ForeverDBCreatures.lua` 3 -> 4 and `Recipes.lua` 3 -> 4 (each seam announces its load-time job
once a host registers). This is the first release run of v1.140.0; no run was discarded, and no
function needed a split before it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261222-230226 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 572 files | [`lint.txt`](lint.txt) | 570 -> 572 files |
| tests | pass | 7131 passed, 4 skipped, 0 failed, 7135 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7101 -> 7135 total |
| perf | pass | 12 scenarios, 55 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets unchanged |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 167680 |
| Functions | 23890 |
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

- **The machine was back at v1.139.0's pace.** Code this release did not touch read near v1.139.0's
  record and under v1.139.1's slower one: `prepareIndexes` 252.547 ms (289.791 at v1.139.1, 252.885
  at v1.139.0), `index.itemNames` 35.751 (40.060), `index.drops` 84.753 (93.124), rows and bytes
  identical. `iconBrowser.gameTab` reads 19.229 ms against its 32 ms ceiling (30.736 at v1.139.1),
  which bears out v1.139.1's reading of that figure as machine load.
- **No host registers in `tests/perf.lua`**, so every announcer seam reads only `Announce:Active()`
  and returns. The recipe scenarios' bytes are identical to v1.139.1's (`recipes.indexOneGo`
  6015688, `recipes.indexStep` 6017224, `recipes.rows` 2354632), and the ForeverDB index scenarios'
  one-go bytes are identical too.
- **The stepped indexes.** Largest step 6.189 ms whole and 5.993 ms for the item-name index alone
  (8.149 and 5.245 at v1.139.1), over the owner's 5 ms a step and under the suite's 10 ms fail line,
  as before. `prepareIndexesStep` 29935960 bytes and `itemNamesStep` 4221664 sit back within a few
  KB of v1.139.0's figures; the step counts (55.3 and 12.0 a run) follow the machine's pace.
- **Two transitions allocate 344 bytes more:** `iconBrowser.gameTab` 7526692 -> 7527036 and
  `options.tabFirstFold` 465712 -> 466056. Both drive a stepper (`IconBrowser.lua` and
  `OptionsTabbed.lua` reach `LibKa0s-Stepper-1.0`), and Stepper 2's `New` builds three more closures
  a run (`announceBegin`, `announceEnd`, `announceDrop`) and two more run fields (`announced`,
  `paused`): the cost of the seam with no host, well inside both ceilings (8270000 and 512000).
- Every other check within its ceiling; counts (rows, binds, frames, searches) are exact, as before.

## What moved

Against the previous run (`20261222-230226`):

- **Payload:** `Stepper.lua` 1 -> 2 (key **2**), `ForeverDBCreatures.lua` 3 -> 4 and
  `ForeverDBLoad.lua` 2 -> 3 (ForeverDB key **10.4.3**), `Recipes.lua` 3 -> 4 (Recipes key
  **4.2.1**). No file is new, no major is new, no `NEEDS_*` floor moves. The `CHANGELOG.md` block
  names the minors; the API documents and member manifests are current
  (`tests/test_versioning.lua` regenerates and compares them). The Stepper manifest gains `Announce`,
  `ANNOUNCE_LINGER`, `ANNOUNCE_JOBS` and `ANNOUNCE_STRINGS`; no ForeverDB or Recipes member moves.
- **Kit:** revision 81, unchanged.
- **Tests:** 7097 -> 7131 passed, 7101 -> 7135 total: `tests/test_stepper_announce.lua` (new, 25
  cases) and `tests/test_announce_seams.lua` (new, 9 cases); four existing cases re-pin the moved
  minors (`test_stepper`, `foreverdb creatures`, `foreverdb load`, `Recipes step`). The four skips
  are the declared ones, unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (7131
  passed, 0 failed, 4 skipped, 7135 total) on the same tree, after the run.
- **Lint:** 570 -> 572 files (the two new suites), 0/0.
- **Complexity:** NLOC 166640 -> 167680, functions 23731 -> 23890, max CCN 15, 0 warnings. The
  highest CCN in the moved files is 15 (`reverseQuests` and `spellOrder` in `ForeverDBCreatures.lua`,
  neither touched by `LN-LK-01`), then 14 (`loadFrame` in `ForeverDBLoad.lua`).
- **Band:** twenty files, unchanged; `LibKa0s/Stepper.lua` is 967 lines, under the band's floor.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried; `Stepper.lua` (967) is the moved file nearest the band. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-23, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.139.1 touching them:** none. The payload diff since the tag is `Stepper.lua`,
  `ForeverDBCreatures.lua`, `ForeverDBLoad.lua` and `Recipes.lua`; none of step 5's minors moved.
- **Note:** no host's scenarios or test-mode strips are affected. A host that adopts the announcer
  adds a setting, not a preview or simulation surface.

## Actions

1. Tag `v1.140.0` on this record's commit, push `feat/2026-12-23-load-notices` and the tag, and
   merge to `master`, on the owner's go-ahead only.
2. Re-vendor v1.140.0 into the adopting hosts (`docs/releasing.md` step 8's v1.140.0 note): Ka0s
   Item Search and Ka0s TradeCraft add the setting and `Stepper.Announce:Host` with their shared
   jobs; Loot History and Drop Watcher add the setting, `Announce:Host` with no shared jobs and
   `announce`/`host` on their own load-time steppers. Every re-vendoring host re-pins the moved
   minors and adds the four Stepper members to a parity stub.
3. In-game smoke on WoW Forever, the bundle's sheet, not this repo's: one start line and one end
   line with each job's time at login, once per session across hosts; nothing with the setting off.
