# Analysis — 20261231-142424

- **Addon:** LibKa0s 1.152.0 (release run, `--release 1.152.0`)
- **Verdict:** amber, so **no tag is cut from this bundle**
- **Commit:** `1aed5acb` (`feat/2026-12-31-save-boxes`), clean
- **Previous run:** [`20261231-133943`](../20261231-133943/), this release's first run, amber

## Headline

Lint, tests and complexity pass: 7497 tests passed, 0 failed, 4 skipped; no function over CCN 15. Perf fails: 57 of 58
budget checks are within, and `iconBrowser.gameTab` is over on time alone. The Linux side was quiet, but the game client
was running on the Windows side and held some 2.7 cores a minute after the run. The run is repeated with the client
closed.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261231-133943 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 603 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7497 passed, 4 skipped, 0 failed, 7501 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | none |
| perf | **fail** | 12 scenarios, budgets 57/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 56/58 -> 57/58 |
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

- **Tests, lint, complexity:** nothing. The commit measured differs from the previous run's by that run's record.
- **Perf, the miss:** `iconBrowser.gameTab` at 34.699 ms of 32 (39.392 in the previous run, 24.349 in v1.150.0's record).
  Its bytes are what they were. `skin.repaintAll` is back within, 29.951 ms of 32. No byte or count ceiling is over and
  none was changed.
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

- Repeat the release run with the game client closed. The tag is cut from that bundle, if all four suites pass.
