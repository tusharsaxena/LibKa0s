# Analysis — 20261220-053750

- **Addon:** LibKa0s 1.137.0 (release run, `--release 1.137.0`; `addonVersion` reads 1.137.0 because
  the local tag `v1.137.0`, last moved to `3503778e`, is the nearest `git describe` finds; it moves to
  this record's commit afterwards)
- **Verdict:** green
- **Commit:** `49776973` (`feat/2026-12-19-perf-loads-windows`), clean: v1.137.0 with the M2b library
  round of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X1` to `PL-LK-X13`,
  `5a2838e3` to `c27ae322`) and `PL-LK-REL2`'s release-doc catch-up (`49776973`).
- **Previous run:** [`20261219-232740`](../20261219-232740/) (at `e31e4032`), v1.137.0's second
  record. It stays frozen with the first, `20261219-222452`; this run supersedes both as the
  release's record, and the tag moves here.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.137.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. For the first time the
perf suite checks through the kit's `perf_budget.lua`: **29 of 29 frame-budget checks within
budget** (`perf.budgets` 29 checked, 0 over).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261219-232740 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 540 files | [`lint.txt`](lint.txt) | 531 -> 540 files |
| tests | pass | 6745 passed, 4 skipped, 0 failed, 6749 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6638 -> 6749 total |
| perf | pass | 10 scenarios, 29 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets 0 -> 29 checked |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 156001 |
| Functions | 22228 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 16 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code (`tests/fixture_fdb_large.lua`, 268000 index rows); no row is
ForeverDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 202.248 | 268000 | 26192480 | 1.0 | 185.096 |
| `index.drops` | 1 | 86.712 | 185000 | 7638824 | 1.0 | 86.712 |
| `index.skins` | 1 | 6.482 | 12000 | 1596968 | 1.0 | 6.482 |
| `index.vendors` | 1 | 12.090 | 18000 | 4630808 | 1.0 | 12.090 |
| `index.quests` | 1 | 43.838 | 24000 | 7897648 | 1.0 | 43.838 |
| `index.npcNames` | 1 | 17.051 | 20000 | 2533280 | 1.0 | 17.051 |
| `index.questTitles` | 1 | 7.400 | 9000 | 1200848 | 1.0 | 7.400 |
| `prepareIndexesStep` | 3 | 241.568 | 268000 | 25704800 | 41.7 | 6.200 |
| `verdict.judgeGear` | 200 | 0.370 | 1 | 7781.9 | 2.6 | 0.671 |
| `verdict.judgeGear.noTree` | 200 | 1.001 | 1 | 8840.1 | 7.6 | 1.746 |

- **The stepped build.** No line of it moved since the previous record. Its largest step read
  6.200 ms here against 5.476 ms there, inside the 5.1 to 6.4 ms the previous write-up measured over
  five runs of the same code: a collector pause or a loop body landing past the budget, under the
  suite's 10 ms fail line. Still over the owner's 5 ms a step, as recorded at the previous record.
- **The verdict judge** (LibKa0s#152): unchanged code, Pawn calls per judged item 2.6 / 7.6, worn
  calls after the first 0.531 under the 0.75 ceiling.
- **The frame-budget checks** (new in the M2b round; owner budgets: open 50 ms, transition and repaint
  16 ms, frame 16 ms, step 5 ms; the kit judges ms against twice the budget, the other figures
  strictly). All 29 are within. Read with the machine factor in mind, the widest margins used are:
  - `iconBrowser.gameTab` (transition) 22.185 ms against 32: over the 16 ms budget itself on this
    machine. It builds the Game tab's whole icon list in the click's frame; the stepped search-text
    warm (`iconBrowser.searchWarm`, 5.176 ms a step) sits beside it. Worth the in-game capture.
  - `skin.repaintAll` 19.942 ms is the old behaviour kept as a comparison; `skin.repaintShown`
    (5.316 ms, 75 primitives against 372) is what a skin change now costs, and `skin.showPending`
    2.162 ms what a hidden frame costs on its show (`PL-LK-X3`).
  - `iconBrowser.searchPerKey` 14.572 ms is four searches without the debounce; `searchBurst`
    3.053 ms is the same burst through it, one search (`PL-LK-X2`).
  - `options.tabReshow` 0.849 ms and 0 widgets against `options.tabBuild` 5.908 ms and 428 widgets
    (`PL-LK-X1`); `options.sweepHidden` 0.018 ms and 0 widgets against `sweepShown` 7.512 ms
    (`PL-LK-X13`).
  - The three step checks are each a few tenths over 5 ms in this run (`searchWarm` 5.176,
    `fontPreload` 5.057, `skinPicker.warm` 5.852) and under the 10 ms fail line: a step overshoots by
    its last unit of work. `debuglog.reportFill` 3.221 ms a step.
  - `fdbSearch.*` 3.6 to 8.6 ms with exactly 50 rows; `virtualList.*` under 0.6 ms with 20 rows bound
    whatever the length; `skinPicker.firstOpen` 3.991 ms with one face loaded.

## What moved

Against the previous run (`20261219-232740`):

- **Payload:** `Options.lua` 41 -> 42 and `OptionsTabbed.lua` 3 -> 4 (kept tabs), `Skin.lua` 19 -> 20
  and `FeedPreview.lua` 3 -> 4 (a skin change paints what is shown), `IconBrowserSources.lua` 1 -> 2
  and `IconBrowser.lua` 5 -> 6 (the search box, debounced, and the stepped text warm),
  `OptionsScroll.lua` 13 -> 14 and `OptionsMedia.lua` 5 -> 6 (the font preload), `OptionsSkinPicker.lua`
  14 -> 15 and `OptionsSkinPickerQueue.lua` 3 -> 4 (the picker's first open), and the new
  `WidgetsVirtualList.lua` 1. Inside unreleased minors: `WidgetsSearchBox.lua` 1 (debounce),
  `ForeverDB.lua` 8 (bounded top-K name searches), `Stepper.lua` 1 (the idle queue), `DebugLog.lua` 26
  and `DebugLogDiagnostics.lua` 18 (the stepped report). Keys: Widgets
  34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1, Options 42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2,
  Skin 20.1.28.11.20.19.2.1.21.1.5.10, Feed 5.8.8.3.3.4, IconBrowser 2.3.6.1. No major is new in the
  round and no `NEEDS_*` floor rises; the kit is unchanged at revision 78.
- **Tests:** 6634 -> 6745 passed, 6638 -> 6749 total, the M2b items' cases (each added red first by its
  item). The four skips are the declared ones, unchanged. The suite also ran green under
  `KA0S_KIT_CLIENT=forever` (6745 passed, 0 failed), before the run, on the same tree.
- **Lint:** 531 -> 540 files (the new payload file and the new suites), 0/0.
- **Complexity:** NLOC 152771 -> 156001, functions 21663 -> 22228, max CCN 15, 0 warnings.
- **Band:** fifteen files -> sixteen. `tests/perf.lua` joins at 1094, accepted with a per-surface seam
  and a 1200-line trigger. `LibKa0s/IconBrowser.lua` 1126 -> 1147 fired its minor half at minor 6
  and is re-ruled (one function fewer, both new locals the search's; trigger 1200 lines or minor 7's
  next function). `LibKa0s/Options.lua` 1297 -> 1339 and `LibKa0s/Skin.lua` 1144 -> 1199 are re-read,
  neither trigger fired (Skin one line under its 1200). `LibKa0s/ForeverDB.lua` 1354 was re-ruled by
  `PL-LK-X5`. All dispositions are in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the sixteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried from the previous run; `IconBrowser.lua` re-ruled, `Options.lua` and `Skin.lua` re-read and `tests/perf.lua` accepted by `PL-LK-REL2`. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-20, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `grep -l 'TestStrip' LibKa0s/*.lua` (Widgets,
  WidgetsHeader, WidgetsDragPlace, WaypointArrow, FeedInput, SkinPaintExtras), `Sim.lua`,
  `SimTimeline.lua`, `SimPanel.lua`, `tests/fixture_sim_panel.lua`, `tests/test_sim_*.lua`,
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous record touching them:** none (`git diff 3503778e..HEAD` over
  `Widgets.lua`, the Sim files and those suites is empty)
- **Note:** the earlier answer stands; no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-19-perf-loads-windows` and the local tag `v1.137.0` (moved to this record's
   commit), and merge to `master`, on the owner's go-ahead only.
2. Re-vendor v1.137.0 into every consumer: as the earlier records' actions, plus `docs/releasing.md`
   step 8's re-pins for the round (`Options` 41, `OptionsTabbed` 3, `OptionsScroll` 13, `OptionsMedia`
   5, `OptionsSkinPicker` 14, `OptionsSkinPickerQueue` 3, `Skin` 19, `FeedPreview` 3, `IconBrowserSources`
   1, `IconBrowser` 5) and the stub members (`ViewSwitch`, `ForgetTabs`, `CancelReport`).
3. The Game tab's 22 ms transition on this machine is a candidate for the in-game perf capture.
4. LibKa0s#152 stays open until the owner's in-game check of the badge cost.
5. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo.
