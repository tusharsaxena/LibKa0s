# Analysis — 20261219-222452

- **Addon:** LibKa0s 1.136.0 (release run, `--release 1.137.0`; `addonVersion` reads 1.136.0 because
  the local tag `v1.136.0` is the nearest `git describe` finds; `release` is the version this run is
  for)
- **Verdict:** green
- **Commit:** `f960fb64` (`feat/2026-12-19-perf-loads-windows`), clean: v1.137.0, the library half of
  Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (LibKa0s#146 to #150 and #152, items
  `PL-LK-146` to `PL-LK-KIT`), dated by `PL-LK-REL` at `94b3156a`, with the two functions over CCN 15
  split at `f960fb64`. The record (this bundle, its `RESULTS.md` row, and the changelog's release-gate
  lines) follows as one commit, and the local tag `v1.137.0` is cut at it.
- **Previous run:** [`20261219-101003`](../20261219-101003/) (at `b9ec5b07`), v1.136.0's record.
- **A run not kept:** a first `--release 1.137.0` run at `94b3156a` read complexity 2 over CCN 15
  (max 17: `foreverDB` in `LibKa0s/DebugLogDiagnostics.lua`, 17, and `Budget.check` in
  `testkit/perf_budget.lua`, 16). The tag's preconditions refuse that, so its bundle was never
  committed; `f960fb64` splits both and this run is the release's only record.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.137.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **This is the first
release of LibKa0s whose perf suite ran** (LibKa0s#147): through v1.136.0 perf was a standing skip,
so every earlier release was verified across three suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261219-101003 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 531 files | [`lint.txt`](lint.txt) | 511 -> 531 files |
| tests | pass | 6630 passed, 4 skipped, 0 failed, 6634 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6522 -> 6634 total |
| perf | pass | 10 scenarios, no budget line printed (`budgets` 0/0) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | skip -> pass (first run) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 152636 |
| Functions | 21645 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

The figures are one machine's, for comparison inside this run only ([`perf.txt`](perf.txt)). The
fixture is invented data generated in code (`tests/fixture_fdb_large.lua`, 268000 index rows); no
row is ForeverDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 200.405 | 268000 | 26480440 | 1.0 | 177.295 |
| `index.drops` | 1 | 88.389 | 185000 | 7638824 | 1.0 | 88.389 |
| `index.skins` | 1 | 6.562 | 12000 | 1596968 | 1.0 | 6.562 |
| `index.vendors` | 1 | 12.176 | 18000 | 4630808 | 1.0 | 12.176 |
| `index.quests` | 1 | 42.918 | 24000 | 7897648 | 1.0 | 42.918 |
| `index.npcNames` | 1 | 17.498 | 20000 | 2533280 | 1.0 | 17.498 |
| `index.questTitles` | 1 | 7.702 | 9000 | 1200848 | 1.0 | 7.702 |
| `prepareIndexesStep` | 3 | 221.756 | 268000 | 25190800 | 38.7 | 7.375 |
| `verdict.judgeGear` | 200 | 0.368 | 1 | 7853.3 | 2.6 | 0.987 |
| `verdict.judgeGear.noTree` | 200 | 0.986 | 1 | 8840.1 | 7.6 | 1.469 |

- **The creature index builds** (LibKa0s#147). Built in one go they take some 200 ms, the drops index
  alone 88 ms: no frame can carry that, which is why the stepped build exists. Stepped, the same
  268000 rows take 38.7 steps and **the largest step is 7.375 ms, over the owner's 5 ms step budget**
  and under the suite's 10 ms fail line (2 x the budget). The steps over 5 ms are the two builds a
  step cannot split: the creature-name index's `table.sort` and the shell's item -> quests index,
  which `runStep` gives a step of its own. Recorded, not fixed here; it is a finding against the
  step budget for the rollout to rule on.
- **The verdict judge** (LibKa0s#152). Pawn calls per judged gear item read 2.6 with a talent tree
  and 7.6 without (4.0 and 11.0 before the change, measured on the old code at `PL-LK-152`), and
  worn-item calls per judged item after the first 0.531, under the suite's 0.75 ceiling. The perf
  notes put almost all of what is left in the drop's own value (`evaluate.scorer.drop` 0.274 of
  0.360 ms an item), which cannot be kept, since each drop is judged once. The cut falls short of
  the issue's "at least half" of the Pawn calls (35% and 31%); the in-game figure under 8 ms a badge
  is the owner's smoke, not this run's.
- **Budget lines:** `tests/perf.lua` does not yet check through the kit's `perf_budget.lua`, so the
  manifest's `perf.budgets` reads 0 checked, 0 over. The figures above are judged by the suite's own
  ceilings and fail lines, and it exits 0.

## What moved

Against the previous run (`20261219-101003`):

- **Payload:** five files added (`Stepper.lua`, a new major `LibKa0s-Stepper-1.0` at 1;
  `WidgetsSearchBox.lua` 1 and `WidgetsLoading.lua` 1 on Widgets; `DebugLogTiming.lua` 1 on
  DebugLog; `ForeverDBLoad.lua` 1 on ForeverDB). Keys: ForeverDB 8.1.1, Widgets
  34.4.7.19.3.8.8.9.7.2.3.1.1.1.1, DebugLog 26.18.2.6.1, Verdict 4.1.1.1.1.1.1.1.3.4.3, Stepper 1.
  No `NEEDS_*` floor rises. Each moved major has its `docs/api/` document and member manifest
  (`tests/test_versioning.lua` holds both).
- **Kit:** revision 77 -> 78: `perf_budget.lua`, the `test_foreverdb_loads.lua` suite with
  `foreverdb_loads.lua`, the runner's budget-line reading, and the `mock_foreverdb.lua` comments.
- **Tests:** 6518 -> 6630 passed, 6522 -> 6634 total, per [`test-cases.md`](test-cases.md): the new
  suites `test_fdb_large_fixture`, `test_widgets_searchbox_clear`, `test_stepper`,
  `test_widgets_loading`, `test_debuglog_timing`, `test_foreverdb_load`, `test_verdict_judge_cache`,
  `test_kit_perf_budget`, `test_kit_foreverdb_loads` and the kit's own `test_foreverdb_loads`, plus
  the cases `PL-LK-146` and `PL-LK-KIT` added to existing suites. The four skips are declared skips
  (the declined kit prose gate, the diagnostics opt-out case, `Kit.skinValues` unset, no TOC in a
  library repo), unchanged, not passes. The suite also ran green under `KA0S_KIT_CLIENT=forever`
  (6630 passed, 0 failed) before this run.
- **Lint:** 511 -> 531 files, still 0/0.
- **Complexity:** NLOC 149263 -> 152636, functions 21164 -> 21645; averages unchanged but tokens
  66.5 -> 66.4; max CCN 15 with 0 warnings, after the two splits above.
- **Band:** fourteen files, unchanged in membership. `LibKa0s/ForeverDB.lua` 1237 -> 1294 at minor 8:
  `vendorInfoFor` and the base-load measurement, no public member (the scheduler's six went to
  `ForeverDBLoad.lua`, 454 lines, outside the band), under its 1300-line re-check, so neither half of
  the trigger fired; its disposition in [`../RESULTS.md`](../RESULTS.md) gains one dated sentence
  saying so, and that the next change adding to the file, 6 lines under the line, peels first or
  re-rules. `LibKa0s/Widgets.lua` 999 -> 893 with the search-box peel, outside the band.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; `ForeverDB.lua`'s gains the `PL-LK-REL` re-read (no trigger fired), the rest untouched. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-19, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`, and the new `docs/api/Widgets/` document's TestStrip section
- **Commits since the previous release touching them:** 1, `ebb73e1d` (`PL-LK-148`), on `Widgets.lua`
  only
- **Note:** `Widgets.lua` moved 33 -> 34 because `W.SearchBox` peeled out of it; no line of
  `W.TestStrip`, its flavors or its docking changed, no Sim file moved, and the fixtures and suites
  above are unchanged and green. No host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-19-perf-loads-windows` and the local tag `v1.137.0`, and merge to `master`, on
   the owner's go-ahead only.
2. Re-vendor v1.137.0 into every consumer (`docs/releasing.md` step 8's v1.137.0 note): each
   re-vendor's `tests/run.lua` adds `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`, and the
   suites pinning a moved minor re-pin.
3. The rollout adopts the clear mark, `Stepper`, `LoadingState`, `D:OpenTimer`, `ScheduleLoad` /
   `RequestLoad` and `perf_budget.lua` per window, and rules on the stepped build's 7.4 ms step.
4. `docs/api/CONSUMERS.md` is still the v1.129.0 census; it is re-measured once the rollout's
   adoptions land, not at this tag.
5. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo.
