# Analysis — 20261228-203509

- **Addon:** LibKa0s 1.148.0 (release run, `--release 1.148.0`; `addonVersion` reads 1.147.0 because `v1.147.0` is the
  nearest tag, and `v1.148.0` is cut on this record's commit)
- **Verdict:** green
- **Commit:** `11d9fda5` (`feat/2026-12-28-issue-batch`), clean
- **Previous run:** [`20261228-000804`](../20261228-000804/), v1.147.0's record

## Headline

Lint, tests, perf and complexity all pass: 7418 tests passed, 0 failed, 4 skipped; 58 of 58 budget checks within; no
function over CCN 15. The release adds eight payload files and moves fourteen version keys (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`).
It took four runs to get this record, two of them over a time budget on a busy machine (*What moved*).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261228-000804 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 599 files | [`lint.txt`](lint.txt) | 579 -> 599 files |
| tests | pass | 7418 passed, 4 skipped, 0 failed, 7422 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7227 -> 7422 total |
| perf | pass | 12 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 55 -> 58 checks |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC and functions up, averages level |

| Metric | Value |
|---|---|
| Total NLOC | 173530 |
| Functions | 24856 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The four skipped cases are the same four as before: they do not apply to a library repo, or are declined by a recorded
deviation.

## What moved

- **Tests:** 195 cases more, mostly for the eight new files and the kit's `degradation.lua` and `lizard_sighted.lua`.
- **Perf:** three checks are new, all in `tests/perf_foreverdb_full.lua`. `fdbFull.arrive` is 6.985 ms a step of 10,
  `store.save` 5.094 and `store.load` 5.093. The byte ceilings of `fdbSources.whole` and `fdbSources.oneKind` rose with
  the two fields a drop row gained (`LK-21`); `tests/perf.lua` says why beside them. The closest check to its ceiling is
  `iconBrowser.gameTab`, 28.740 ms of 32, in code this release does not change on that path.
- **Complexity:** NLOC 169026 -> 173530 and functions 24083 -> 24856, with the averages where they were. From kit
  revision 83 the gate counts a function whose loop header spans lines; it found none over 15.
- **Earlier runs.** Two complete runs of this same commit missed time budgets alone, every byte and count check within,
  while other repositories' suites ran on the machine. The first (20261228-200527) went over on `recipes.indexOneGo`,
  37.322 ms of 32, and `export.textStep`, 10.480 of 10. The second (20261228-202104) went over on `fdbFull.arrive`,
  13.758 of 10. The v1.147.0 tree, measured in turn with this one three times each, was over once in three, as this one
  was, and its `recipes.indexOneGo` ran from 19.4 to 29.5 ms against 19.9 to 35.0 here, so the misses are the machine's.
  They are still a thin margin. The third run (20261228-202830) was green but recorded the wrong repository name, its
  folder's, and was taken again as this one. None of the three was kept. This run and the third were taken in a clone
  on another disk, on the same commit.
- **Not measured here:** nothing about how the new windows, strips and charts look in the client, or what a step costs
  there. The hosts' smoke rows are.

## Complexity watch list

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/Callout.lua` | 1182 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Core.lua` | 1047 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/FeedRow.lua` | 1012 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/ForeverDB.lua` | 1252 | New ruling of 2026-12-28 in `RESULTS.md`: accepted, trigger 1200 lines |
| 1000–1500 (on notice) | `LibKa0s/ForeverDBCreatures.lua` | 1152 | New ruling of 2026-12-28 in `RESULTS.md`: accepted, trigger 1200 lines |
| 1000–1500 (on notice) | `LibKa0s/IconBrowser.lua` | 1150 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Options.lua` | 1363 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsIdList.lua` | 1344 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsSkinPicker.lua` | 1420 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsTabbed.lua` | 1012 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsTabs.lua` | 1209 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/OptionsWidgets.lua` | 1274 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Perf.lua` | 1048 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Sim.lua` | 1121 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/Skin.lua` | 1199 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/SkinPaint.lua` | 1048 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `LibKa0s/WaypointArrow.lua` | 1339 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `testkit/vendor_sync.lua` | 1163 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `tests/perf.lua` | 1309 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
| 1000–1500 (on notice) | `tests/test_kit_vendor_sync.lua` | 1034 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-28, by hand (`docs/releasing.md` step 5)
- **Files reviewed:** `SimPanel.lua`, `SimPanelRender.lua`, `WidgetsMarker.lua`, `tests/fixture_sim_panel.lua`,
  `tests/test_sim_*.lua`, `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 2 (`2c3fd1ca`, `9435e994`)
- **Note:** the panel takes a scale, and no scenario, step or sample changed.

## Actions

None.
