# Analysis — 20261222-041223

- **Addon:** LibKa0s 1.138.0 (release run, `--release 1.138.0`; `addonVersion` reads 1.137.0 because
  `v1.137.0` is the nearest tag `git describe` finds; `v1.138.0` is cut on this record's commit
  afterwards, locally)
- **Verdict:** green
- **Commit:** `8cde6a0b` (`feat/2026-12-21-is-redesign-lk140`), clean: v1.138.0 (`IR-LK-REL`, dated
  2026-12-21) over the library half of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`
  (`IR-LK-ICON` to `IR-LK-162` and the review fixes `IR-LK-REV`), with the two release-run fixes below.
- **Previous run:** [`20261220-113806`](../20261220-113806/) (at `3f158f6d`), v1.137.0's record and
  its tag.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.138.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **50 of 50 frame-budget
checks within budget** (`perf.budgets` 50 checked, 0 over), twenty more than v1.137.0's record: the
checks this release's items added for the stepped item-name index, item sources, the Recipes index,
the export job, kept tab bodies, the pooled reorder list and the virtual band.

**Two runs before this one were discarded, not committed.** Both were `--release 1.138.0` runs on a
clean tree:

1. `20261222-035235` at `8c72fdfb` (the dated release commit) read complexity `fail`, **5 functions
   over CCN 15** (max 25): `OptionsTabbed.lua`'s first-visit `step` (17, `IR-LK-160`),
   `ExportWindow.lua`'s `win.Start` (16, `IR-LK-159`), `W.VirtualBand` (21, `IR-LK-162`),
   `SkinPaintTitle.lua`'s `lay` (22, `IR-LK-140`) and the kit's `VendorSync.tocForeverProblems`
   (25, `IR-LK-153`). Every item's own gate ran luacheck and the suite, not the complexity suite, so
   none of them saw it. Each was split with no change in behavior at `c2b600e7`; all five files are
   unreleased at their minors, so no minor moves.
2. `20261222-040323` at `c2b600e7` read 0 over CCN 15 (max 15) and still `fail`: **one blind file**,
   `tools/prune-icons.lua`, where lizard 1.24.0 listed 6 of 7 functions and lost `planForever`
   (`IR-LK-153`), whose `for ... in ipairs(` call ran onto a second line before its `do`. The call
   moved to a local at `8cde6a0b`, and the shadow lists all 7.

Neither bundle was committed; both measured a tree the tag cannot carry.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261220-113806 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 563 files | [`lint.txt`](lint.txt) | 540 -> 563 files |
| tests | pass | 6979 passed, 4 skipped, 0 failed, 6983 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6755 -> 6983 total |
| perf | pass | 12 scenarios, 50 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenarios 10 -> 12, budgets 30 -> 50 |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 162872 |
| Functions | 23199 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 19 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code (`tests/fixture_fdb_large.lua`, now 308000 index rows with the
40,000-row item-name index); no row is ForeverDB's or QuestieDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 251.118 | 308000 | 32150368 | 1.0 | 216.359 |
| `index.itemNames` | 1 | 34.707 | 40000 | 5954720 | 1.0 | 34.707 |
| `index.drops` | 1 | 89.908 | 185000 | 7638824 | 1.0 | 89.908 |
| `index.skins` | 1 | 6.806 | 12000 | 1596968 | 1.0 | 6.806 |
| `index.vendors` | 1 | 12.902 | 18000 | 4630808 | 1.0 | 12.902 |
| `index.quests` | 1 | 43.426 | 24000 | 7897648 | 1.0 | 43.426 |
| `index.npcNames` | 1 | 17.720 | 20000 | 2533280 | 1.0 | 17.720 |
| `index.questTitles` | 1 | 7.739 | 9000 | 1200848 | 1.0 | 7.739 |
| `prepareIndexesStep` | 3 | 323.653 | 308000 | 29937984 | 55.0 | 6.241 |
| `itemNamesStep` | 3 | 57.008 | 40000 | 4220360 | 12.0 | 5.578 |
| `verdict.judgeGear` | 200 | 0.381 | 1 | 7781.9 | 2.6 | 0.679 |
| `verdict.judgeGear.noTree` | 200 | 1.048 | 1 | 8840.1 | 7.6 | 4.249 |

- **The index builds.** The new `itemNames` index (`IR-LK-156`, LibKa0s#156) adds 40,000 rows and
  34.7 ms to the whole build in one go, which is why `prepareIndexes` moved 268000 -> 308000 rows.
  Stepped, the whole build's largest step is 6.241 ms and the item-name index's alone 5.578 ms: under
  the suite's 10 ms fail line, over the owner's 5 ms a step, as v1.137.0's record noted for the
  creature build (6.832 ms there). The other index rows and bytes are unchanged.
- **The verdict judge** (LibKa0s#152): unchanged code, Pawn calls per judged item 2.6 / 7.6, worn
  calls after the first 0.531 under the 0.75 ceiling. `noTree`'s 4.249 ms largest call is a single
  outlier over 200 iterations; its mean is unchanged (1.048 ms).
- **The frame-budget checks** (owner budgets: open 50 ms, transition and repaint 16 ms, frame 16 ms,
  step 5 ms; the kit judges ms against twice the budget, the other figures strictly). All 50 within:
  - **New this release:** `fdbSources.whole` / `oneKind` / `counts` (1.143, 0.185, 0.056 ms; 300,
    150 and 0 rows: `ItemSources(id, { kinds })` builds only the asked kind and `ItemSourceCounts`
    builds no row); `recipes.rows`, `rows2x`, `indexOneGo` (16.237 ms, at the 16 ms frame budget on
    this machine, which is why the index build is stepped) and `indexStep` (5.184 ms a step, 3 steps
    against a ceiling of 8); `export.start` (0 rows and 0 calls in the click's frame), `export.csvStep` and
    `export.textStep` (20,000 rows in 72 and 87 steps of about 5.3 ms); `options.tabFirstFold`
    (46 widgets, 1.341 ms above the fold), `options.tabFirstSteps` (the other 382 in two steps of
    5.017 ms), `options.profileSwitch` and `options.railBack` (0 widgets rebuilt onto kept bodies);
    `reorderPool.open` / `repaint` / `move` (25 rows, 76 frames made once, then 0); and
    `virtualBand.open` / `scroll` / `refresh` (22 frames for 5,000 entries and one measured card).
  - The step checks sit at or a few tenths over 5 ms (`searchWarm` 5.202, `tabFirstSteps` 5.017,
    `recipes.indexStep` 5.184, `export.csvStep` 5.368, `export.textStep` 5.319, `fontPreload` 5.068,
    `skinPicker.warm` 5.027), all under the 10 ms fail line: a step runs to its budget and returns on
    the first check past it.
  - `iconBrowser.gameTab` 19.669 ms against 32 (22.7 ms at v1.137.0's record): still over the 16 ms
    transition budget itself on this machine and still the in-game capture's first candidate.
  - Everything carried from v1.137.0 reads the same counts as there; `skin.repaintShown`'s bytes
    moved 2,032,140 -> 2,048,772, still 75 primitive calls and under its 2,240,000 ceiling.

## What moved

Against the previous run (`20261220-113806`), the whole of v1.138.0's library round:

- **Payload:** six new files (`CoreIcon.lua`, `TooltipBlockRoles.lua`, `WaypointArrowProvider.lua`,
  `SkinPaintTitle.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`) and the second aggregate
  `LibKa0sForever.xml`; twelve version keys move (Core 22.3.1, TooltipBlock 4.1, Skin
  20.1.28.11.20.20.1.2.1.22.1.6.10, Widgets 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.1, Feed 5.9.9.3.3.4,
  WaypointArrow 5.3.1, IconBrowser 2.4.6.1, Options 43.5.48.5.7.3.10.19.5.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3,
  DebugLog 27.19.2.6.1, ForeverDB 10.3.2, Recipes 3.2.1, Export 2.3); no major is new. The
  `CHANGELOG.md` block names every minor; the API documents and member manifests are current
  (`tests/test_versioning.lua` regenerates and compares them).
- **Kit:** revision 78 -> 81 (mask textures in the paint recorder, the `LibKa0s forever:`
  declaration and `Loader.libKa0sFiles`, the diagnostics contract's drain).
- **Tests:** 6751 -> 6979 passed, 6755 -> 6983 total; the four skips are the declared ones,
  unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (6979 passed, 0 failed) on the
  same tree, before the run.
- **Lint:** 540 -> 563 files, 0/0.
- **Complexity:** NLOC 156161 -> 162872, functions 22254 -> 23199, max CCN 15, 0 warnings (after the
  two release-run fixes in the Headline).
- **Band:** sixteen files -> nineteen. New: `LibKa0s/FeedRow.lua` (1012), `testkit/vendor_sync.lua`
  (1163) and `tests/test_kit_vendor_sync.lua` (1034), each ruled by `IR-LK-REV`; `vendor_sync.lua`
  1145 -> 1163 with this run's split, under its 1250 trigger, re-read by `IR-LK-REL`. Moved and
  re-read or re-ruled by their items: `ForeverDB.lua` 1369 -> 1452 (re-ruled at `IR-LK-157`; the
  next line added peels the world-to-map seam first), `ForeverDBCreatures.lua` 1025 -> 1096
  (re-ruled at `IR-LK-156`), `Options.lua` 1339 -> 1363, `OptionsIdList.lua` 1339 -> 1344 (6 lines
  under its trigger) and `tests/perf.lua` 1109 -> 1287 (peeled by `IR-LK-REV`). All dispositions are
  in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the nineteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried, re-read or ruled this release; `testkit/vendor_sync.lua` re-read by `IR-LK-REL`. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-22, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `grep -l 'TestStrip' LibKa0s/*.lua` (Widgets,
  WidgetsHeader, WidgetsDragPlace, WaypointArrow, FeedInput, SkinPaintExtras), `Sim.lua`,
  `SimTimeline.lua`, `SimPanel.lua`, `tests/fixture_sim_panel.lua`, `tests/test_sim_*.lua`,
  `tests/test_widgets_teststrip*.lua`
- **Commits since v1.137.0 touching them:** `Widgets.lua` 34 -> 35 (`6aa840ec`, `IR-LK-ICON`: only
  `lib.IconText`'s crop), `WidgetsHeader.lua` 7 -> 8 (`IR-LK-140`, the fold's mode-word room) and
  `SkinPaintExtras.lua` 19 -> 20 (`IR-LK-140` and `IR-LK-143`, the header title bound and
  `S.Font`'s role); none of those diffs touches `W.TestStrip`, its flavors or its docking. The Sim
  files, the fixture and the strip and sim suites did not move.
- **Note:** no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-21-is-redesign-lk140` and the local tag `v1.138.0`, and merge to `master`, on
   the owner's go-ahead only.
2. Re-vendor v1.138.0 into every consumer (`docs/releasing.md` step 8's v1.138.0 note): the
   `LibKa0s forever:` line and its prune (Item Search and TradeCraft `yes.` with the
   `LibKa0sForever.xml` TOC line; every other addon `no.`), and the re-pins; then the M2 and M3
   rollout's adoption.
3. The stepped indexes' largest steps (6.241 ms whole, 5.578 ms item names) stay over the owner's
   5 ms a step on this machine, under the 10 ms fail line; the in-game capture on WoW Forever rules.
4. The Game tab's 19.7 ms transition on this machine stays the in-game capture's first candidate.
5. Item-level complexity: run the complexity suite (or the sighted shadow) in each payload item's
   gate, so a function over CCN 15 is split in the change that writes it rather than at the release.
6. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo.
