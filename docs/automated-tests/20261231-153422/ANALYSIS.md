# Analysis — 20261231-153422

- **Addon:** LibKa0s 1.152.0 (release run, `--release 1.152.0`)
- **Verdict:** green; `v1.152.0` is cut on this record's commit
- **Commit:** `933893d0` (`feat/2026-12-31-save-boxes`), clean
- **Previous run:** [`20261231-142424`](../20261231-142424/), this release's second run, amber; the last release's record is
  [`20261230-104434`](../20261230-104434/), v1.150.0

## Headline

Lint, tests, perf and complexity all pass: 7497 tests passed, 0 failed, 4 skipped; 58 of 58 budget checks within; no
function over CCN 15. This is the release's third run. The first two missed one or two checks on time alone, with other
suites or the game client running on the same machine; both were off for this one.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261231-142424 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 603 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7497 passed, 4 skipped, 0 failed, 7501 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | none |
| perf | pass | 12 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 57/58 -> 58/58 |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | none |

| Metric | Value |
|---|---|
| Total NLOC | 175367 |
| Functions | 25154 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## What moved

- **Since v1.150.0's record:** tests 7452 -> 7501, all for `W.SaveBox`; NLOC 174085 -> 175367 and functions 24947 ->
  25154, averages level; lint 599 -> 603 files.
- **Perf:** no check was added and no ceiling changed. `iconBrowser.gameTab`, which missed in both earlier runs, is at
  20.288 ms of 32 (24.349 in v1.150.0's record), and `skin.repaintAll` at 20.270 (21.590). The check closest to a time
  budget is `fdbFull.arrive`, 9.341 ms of 10; it is also the closest to a byte ceiling, at 98.0%, where it was.
- **Not measured here:** no perf scenario covers `W.SaveBox`.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/Callout.lua` | 1182 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Core.lua` | 1047 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/FeedRow.lua` | 1012 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/ForeverDB.lua` | 1252 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/ForeverDBCreatures.lua` | 1180 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/IconBrowser.lua` | 1150 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Options.lua` | 1365 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsIdList.lua` | 1344 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsSkinPicker.lua` | 1420 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsTabbed.lua` | 1012 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsTabs.lua` | 1209 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsWidgets.lua` | 1276 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Perf.lua` | 1048 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Sim.lua` | 1121 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Skin.lua` | 1199 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/SkinPaint.lua` | 1048 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/WaypointArrow.lua` | 1339 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `testkit/vendor_sync.lua` | 1163 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `tests/perf.lua` | 1309 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `tests/test_kit_vendor_sync.lua` | 1034 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-31, by hand (`docs/releasing.md` step 5)
- **Files reviewed:** `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` and `Widgets.lua`, none of which moved
- **Commits since the previous release touching them:** 0

## Actions

- `fdbFull.arrive`: 9.341 ms of 10 here and 6.130 in v1.150.0's record, and no code of its own moved. Read it again at the
  next release run.
