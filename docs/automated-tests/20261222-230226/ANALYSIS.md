# Analysis — 20261222-230226

- **Addon:** LibKa0s 1.139.1 (release run, `--release 1.139.1`; `addonVersion` reads 1.139.0 because
  `v1.139.0` is the nearest tag `git describe` finds; `v1.139.1` is cut on this record's commit
  afterwards, locally)
- **Verdict:** green
- **Commit:** `a8a57746` (`feat/2026-12-22-ir-followups`), clean: v1.139.1 (`FU-LK-REL2`, dated
  2026-12-22) over `FU-LK-SBLOOP` (`e6dda225`), the search box's re-fire fix from the owner's in-game
  debug log of 2026-12-22.
- **Previous run:** [`20261222-193035`](../20261222-193035/) (at `1444b261`), v1.139.0's record and
  its tag.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.139.1`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **55 of 55 frame-budget
checks within budget** (`perf.budgets` 55 checked, 0 over), the same set as v1.139.0's record.

**A patch release: one payload file moved.** `WidgetsSearchBox.lua` 1 -> 2 (`FU-LK-SBLOOP`): the
box sets its text insets only when they move, and a change that is not typed and carries the text
the box already held is inert, so the client's own `OnTextChanged` from `SetTextInsets` no longer
loops once a frame. This is the first release run of v1.139.1; no run was discarded, and no function
needed a split before it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261222-193035 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 570 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 7097 passed, 4 skipped, 0 failed, 7101 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7097 -> 7101 total |
| perf | pass | 12 scenarios, 55 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets unchanged |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 166640 |
| Functions | 23731 |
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
are invented data generated in code; no row is ForeverDB's or QuestieDB's.

- **The machine was slower this run, across the board.** Code this release did not touch read some
  10-25% slower than at v1.139.0's record: `prepareIndexes` 289.791 ms against 252.885,
  `index.itemNames` 40.060 against 32.941, `index.drops` 93.124 against 83.794, with the rows and
  bytes identical. Read every ms figure below against that.
- **The stepped indexes.** Largest step 8.149 ms whole and 5.245 ms for the item-name index alone
  (6.216 and 6.144 at v1.139.0's record), over the owner's 5 ms a step and under the suite's 10 ms
  fail line. No ForeverDB file moved.
- **The search box's scenarios** (the one file that moved): `iconBrowser.searchBurst` 4.748 ms,
  16273 bytes (4.469 ms, 16417 bytes before) and `iconBrowser.searchPerKey` 15.105 ms, 1791108 bytes
  (13.267 ms, 1791252 bytes), searches 1 and 4 as pinned. The bytes fall by 144 in each: the insets
  are no longer set on a change that leaves them where they were.
- **`iconBrowser.gameTab`** 30.736 ms against its 32 ms ceiling (20.050 ms at v1.139.0's record),
  bytes identical (7526692): the slower machine, not the change, since the tab switch's work is the
  same to the byte. Within budget, but nearest its ceiling of any check this run, and still over the
  16 ms transition budget itself; it stays the in-game capture's first candidate. A single
  `tests/perf.lua` run taken while three other suites ran beside it read 34.753 ms here (over), and a
  lone re-run read within budget; that pair is why this record is read as machine load.
- Every other check within its ceiling; counts (rows, binds, frames, searches) are exact, as before.

## What moved

Against the previous run (`20261222-193035`):

- **Payload:** `WidgetsSearchBox.lua` 1 -> 2; the Widgets key moves to
  35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2. No file is new, no major is new, no `NEEDS_*` floor moves.
  The `CHANGELOG.md` block names the minor; the API document and member manifest are current
  (`tests/test_versioning.lua` regenerates and compares them).
- **Kit:** revision 81, unchanged.
- **Tests:** 7093 -> 7097 passed, 7097 -> 7101 total: the four re-fire cases in
  `tests/test_widgets_searchbox_debounce.lua`, all four red under minor 1. The four skips are the
  declared ones, unchanged. The suite also ran green under `KA0S_KIT_CLIENT=forever` (7097 passed, 0
  failed) on the same tree, before the run.
- **Lint:** 570 files, 0/0, unchanged.
- **Complexity:** NLOC 166519 -> 166640, functions 23717 -> 23731, max CCN 15, 0 warnings.
- **Band:** twenty files, unchanged; `LibKa0s/WidgetsSearchBox.lua` is 460 lines, far under it.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried; no member moved this release. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-22, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.139.0 touching them:** none. The payload diff since the tag is
  `WidgetsSearchBox.lua` alone; none of step 5's minors moved.
- **Note:** no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-22-ir-followups` and the local tags `v1.139.0` and `v1.139.1`, and merge to
   `master`, on the owner's go-ahead only.
2. Re-vendor v1.139.1 into every consumer with a window search box (`docs/releasing.md` step 8's
   v1.139.1 note); Item Search first (`FU-RV2-ItemSearch`).
3. In-game smoke on WoW Forever: type into Item Search's box and stop; the type-ahead search runs
   about 0.25 s later with no Enter, the debug log shows one `typed` line per key and none after, and
   the caret blinks. The same caret check in every other library search box. The smoke sheet is the
   bundle's, not this repo's.
4. The Game tab's transition stays the in-game capture's first candidate.
