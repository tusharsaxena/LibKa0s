# Analysis — 20261231-133943

- **Addon:** LibKa0s 1.152.0 (release run, `--release 1.152.0`)
- **Verdict:** amber, so **no tag is cut from this bundle**
- **Commit:** `91c9a84e` (`feat/2026-12-31-save-boxes`), clean
- **Previous run:** [`20261230-104434`](../20261230-104434/), v1.150.0's record

## Headline

Lint, tests and complexity pass: 7497 tests passed, 0 failed, 4 skipped; no function over CCN 15. Perf fails: 56 of 58
budget checks are within, and two are over on time alone. Other repos' suites were running on the same machine. The run
is repeated on a quiet one before the tag.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261230-104434 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 603 files | [`lint.txt`](lint.txt) | 599 -> 603 files |
| tests | pass | 7497 passed, 4 skipped, 0 failed, 7501 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7452 -> 7501 total |
| perf | **fail** | 12 scenarios, budgets 56/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 58/58 -> 56/58, both on time |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC and functions up, averages level |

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

- **Tests:** 49 cases more, for `W.SaveBox`.
- **Perf, the two misses:** `iconBrowser.gameTab` 24.349 -> 39.392 ms of 32, and `skin.repaintAll` 21.590 -> 35.560 ms
  of 32. Their bytes and counts are what they were, and most other timings rose too (`prepareIndexes` 245.226 ->
  372.827 ms). No byte or count ceiling is over and none was changed.
- **Compared afterwards:** `tests/perf.lua` in turn on this commit and on v1.150.0, three runs each, machine still in
  use. Neither check was over in any of the six: `gameTab` 26.0 to 31.3 ms here and 24.3 to 30.5 on v1.150.0,
  `repaintAll` 22.1 to 30.2 here and 21.9 to 30.6 there. Other checks missed on time in one run of this commit and in
  all three of v1.150.0. That points to load, not to this release. Those runs are not in the bundle.
- **Complexity:** NLOC 174085 -> 175367 and functions 24947 -> 25154, averages level.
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

- Repeat the release run on a quiet machine. The tag is cut from that bundle, if all four suites pass.
