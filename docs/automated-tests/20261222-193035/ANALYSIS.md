# Analysis — 20261222-193035

- **Addon:** LibKa0s 1.139.0 (release run, `--release 1.139.0`; `addonVersion` reads 1.138.0 because
  `v1.138.0` is the nearest tag `git describe` finds; `v1.139.0` is cut on this record's commit
  afterwards, locally)
- **Verdict:** green
- **Commit:** `1444b261` (`feat/2026-12-22-ir-followups`), clean: v1.139.0 (`FU-LK-REL`, dated
  2026-12-22) over the library half of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`
  (`FU-LK-VB`, `FU-LK-POOL`, `FU-LK-KEEP`, `FU-LK-163`, `FU-LK-TIPFONT` and the review fixes
  `FU-LK-REV`), with the release item's CCN split (`53608c6f`).
- **Previous run:** [`20261222-041223`](../20261222-041223/) (at `8cde6a0b`), v1.138.0's record and
  its tag.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.139.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **55 of 55 frame-budget
checks within budget** (`perf.budgets` 55 checked, 0 over), five more than v1.138.0's record: the
extended pooled reorder list's checks (`FU-LK-POOL`).

**This is the first release run of v1.139.0; no run was discarded.** The release item measured the
complexity suite through the sighted shadow before the run, on `be2377ce`, and found **2 functions
over CCN 15** (max 20): `OptionsTabbed.lua`'s `O.KeepDefer` `part` (20, `FU-LK-KEEP` and its
`FU-LK-REV` fix) and `WidgetsVirtualBand.lua`'s `paintBand` (17, `FU-LK-VB`). Both were split with
no change in behavior at `53608c6f`; both files are unreleased at their minors (OptionsTabbed 6,
WidgetsVirtualBand 2), so no minor moves. A first cut of the `paintBand` split moved the paint call
into a per-entry helper, and `virtualBand.refresh` then read 6616 bytes against its 6600 ceiling
(5976 before): the deeper call grew the Lua stack inside the measured repaint. The split that
shipped lifts out only the entry test (`paintableKind`) and reads 5976 again, as below.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261222-041223 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 570 files | [`lint.txt`](lint.txt) | 563 -> 570 files |
| tests | pass | 7093 passed, 4 skipped, 0 failed, 7097 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6983 -> 7097 total |
| perf | pass | 12 scenarios, 55 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets 50 -> 55 |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 166519 |
| Functions | 23717 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code (`tests/fixture_fdb_large.lua`, 308000 index rows); no row is
ForeverDB's or QuestieDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 252.885 | 308000 | 32150368 | 1.0 | 222.718 |
| `index.itemNames` | 1 | 32.941 | 40000 | 5954720 | 1.0 | 32.941 |
| `index.drops` | 1 | 83.794 | 185000 | 7638824 | 1.0 | 83.794 |
| `index.skins` | 1 | 6.469 | 12000 | 1596968 | 1.0 | 6.469 |
| `index.vendors` | 1 | 12.401 | 18000 | 4630808 | 1.0 | 12.401 |
| `index.quests` | 1 | 42.012 | 24000 | 7897648 | 1.0 | 42.012 |
| `index.npcNames` | 1 | 18.162 | 20000 | 2533280 | 1.0 | 18.162 |
| `index.questTitles` | 1 | 8.166 | 9000 | 1200848 | 1.0 | 8.166 |
| `prepareIndexesStep` | 3 | 315.258 | 308000 | 29937016 | 53.7 | 6.216 |
| `itemNamesStep` | 3 | 56.036 | 40000 | 4221664 | 11.3 | 6.144 |
| `verdict.judgeGear` | 200 | 0.372 | 1 | 7781.9 | 2.6 | 0.674 |
| `verdict.judgeGear.noTree` | 200 | 1.014 | 1 | 8840.1 | 7.6 | 1.719 |

- **The index builds.** No ForeverDB file moved in this release, and the rows and bytes read as at
  v1.138.0's record. The stepped build's largest step is 6.216 ms whole and 6.144 ms for the
  item-name index alone (6.241 and 5.578 there): run-to-run noise on the same code, still over the
  owner's 5 ms a step and under the suite's 10 ms fail line.
- **The verdict judge** (LibKa0s#152): unchanged code, Pawn calls per judged item 2.6 / 7.6.
- **The frame-budget checks** (owner budgets: open 50 ms, transition and repaint 16 ms, frame 16 ms,
  step 5 ms; the kit judges ms against twice the budget, the other figures strictly). All 55 within:
  - **New this release** (`FU-LK-POOL`, `tests/perf_widgets.lua`): `reorderPool.mixedOpen` (25
    entries of mixed heights split by headings, 11.539 ms, 66 frames), `reorderPool.mixedRepaint`
    (3.432 ms, 0 rows made), `reorderPool.sectionMove` (a drag clamped at a heading, 2.521 ms),
    `reorderPool.stepFirst` (the 48-row stepped build's first frame, 8 rows, 4.905 ms) and
    `reorderPool.stepRest` (the other 40 rows in 4 steps against a ceiling of 6, 4.861 ms a step).
  - `virtualBand.open` / `scroll` / `refresh` (`FU-LK-VB` changed the band's pass): 513960, 9280 and
    5976 bytes, the counts unchanged, so the band's re-entry guard costs nothing measured.
  - The step checks sit at or a few tenths over 5 ms (`searchWarm` 5.260, `tabFirstSteps` 5.050,
    `recipes.rows` 5.110, `recipes.indexStep` 5.074, `export.csvStep` 5.506, `export.textStep`
    5.391, `fontPreload` 5.070, `skinPicker.warm` 5.357), all under the 10 ms fail line: a step runs
    to its budget and returns on the first check past it.
  - `iconBrowser.gameTab` 20.050 ms against 32 (19.669 at v1.138.0's record): still over the 16 ms
    transition budget itself on this machine and still the in-game capture's first candidate.
  - `export.start` reads 0 rows and 0 calls in the click's frame with ExportWindow 4; the chat path
    has no perf scenario, as the CHANGELOG entry says (at most `CHAT_BATCH` lines a frame, the
    host's own lines).

## What moved

Against the previous run (`20261222-041223`), the whole of v1.139.0's library round:

- **Payload:** one new file (`ExportChat.lua`, after `ExportWindow.lua`); four version keys move
  (Widgets 35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2, Options
  43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3, Export 2.4.1, TooltipBlock 5.2); no major
  is new. The `CHANGELOG.md` block names every minor; the API documents and member manifests are
  current (`tests/test_versioning.lua` regenerates and compares them).
- **Kit:** revision 81, unchanged.
- **Tests:** 6979 -> 7093 passed, 6983 -> 7097 total; the four skips are the declared ones,
  unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (7093 passed, 0 failed) on the
  same tree, before the run.
- **Lint:** 563 -> 570 files, 0/0.
- **Complexity:** NLOC 162872 -> 166519, functions 23199 -> 23717, max CCN 15, 0 warnings (after the
  release item's split in the Headline).
- **Band:** nineteen files -> twenty. New: `LibKa0s/OptionsTabbed.lua` (1012: 855 at v1.138.0, 998
  after `FU-LK-KEEP` and `FU-LK-REV`, over 1000 with this release's split), ruled *accepted* by
  `FU-LK-REL` with a seam (the kept-body machinery) and a 1100-line trigger. `tests/perf.lua`
  1287 -> 1289 (two header-comment lines, `FU-LK-POOL`; its checks went to `tests/perf_widgets.lua`),
  re-read, under its trigger. All dispositions are in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried, re-read or ruled this release; `LibKa0s/OptionsTabbed.lua` ruled and `tests/perf.lua` re-read by `FU-LK-REL`. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-22, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`, `tests/fixture_sim_panel.lua`,
  `tests/test_sim_*.lua`, `tests/test_widgets_teststrip*.lua`
- **Commits since v1.138.0 touching them:** none. The payload diff since the tag is `ExportChat.lua`,
  `ExportWindow.lua`, `LibKa0s.xml`, `OptionsTabbed.lua`, `TooltipBlock.lua`,
  `TooltipBlockRoles.lua`, `WidgetsReorder.lua`, `WidgetsReorderPool.lua` and
  `WidgetsVirtualBand.lua`; none of step 5's minors moved.
- **Note:** no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-22-ir-followups` and the local tag `v1.139.0`, and merge to `master`, on the
   owner's go-ahead only.
2. Re-vendor v1.139.0 into every consumer (`docs/releasing.md` step 8's v1.139.0 note): the re-pins
   and stubs, then the M2 rollout's adoption (`FU-CM-LISTS`, `FU-QC-LISTS`, `FU-CL-BOX`,
   `FU-MM-EXPORT`).
3. The stepped indexes' largest steps (6.216 ms whole, 6.144 ms item names) stay over the owner's
   5 ms a step on this machine, under the 10 ms fail line; the in-game capture on WoW Forever rules.
4. The Game tab's 20.1 ms transition on this machine stays the in-game capture's first candidate.
5. Item-level complexity, again: two functions over CCN 15 reached the release item a second time
   (five at v1.138.0). Running the sighted shadow in each payload item's gate would split them in
   the change that writes them.
6. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo.
