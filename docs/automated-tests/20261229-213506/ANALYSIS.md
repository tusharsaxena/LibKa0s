# Analysis — 20261229-213506

- **Addon:** LibKa0s 1.149.0 (release run, `--release 1.149.0`; `addonVersion` reads 1.148.0 because `v1.148.0` is the
  nearest tag, and `v1.149.0` is cut on this record's commit)
- **Verdict:** green
- **Commit:** `25278716` (`feat/2026-12-29-issue-batch-2`), clean
- **Previous run:** [`20261228-203509`](../20261228-203509/), v1.148.0's record

## Headline

Lint, tests, perf and complexity all pass: 7441 tests passed, 0 failed, 4 skipped; 58 of 58 budget checks within; no
function over CCN 15. The release adds no payload file and moves five version keys (Ka0sAddonsCommonTasks
`docs/2026-12-29-ISSUE_BATCH_2/`). This is the first and only release run of it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261228-203509 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 599 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7441 passed, 4 skipped, 0 failed, 7445 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7422 -> 7445 total |
| perf | pass | 12 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | the same 58 checks |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC and functions up, averages level |

| Metric | Value |
|---|---|
| Total NLOC | 173995 |
| Functions | 24924 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The four skipped cases are the same four as before: they do not apply to a library repo, or are declined by a recorded
deviation.

## What moved

- **Tests:** 23 cases more, for the six items of the release.
- **Perf:** no check was added and no ceiling changed. No byte figure moved by more than 0.05%. The check closest to its
  time budget is `export.textStep`, 6.935 ms of 10; the closest to a byte ceiling are `fdbFull.arrive` and `store.load`,
  at 98.0%, both pinned at measured plus 2% in v1.148.0. Other suites ran on the machine before this run, and its load
  average read 8.42 at the start and 3.29 at the end; no time budget was missed.
- **Complexity:** NLOC 173530 -> 173995 and functions 24856 -> 24924, with the averages where they were.
- **Not measured here:** no perf scenario covers what this release changed (a merged chest list, a node read through
  ForeverDB, a debug line not built). Nor does anything here say how a wider value column or the new tooltip looks in the
  client; the hosts' smoke rows do.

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
| 1000–1500 (on notice) | `LibKa0s/ForeverDBCreatures.lua` | 1152 | As ruled in [`RESULTS.md`](../RESULTS.md); no trigger fired |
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

- **Answer:** Not applicable
- **Asked:** 2026-12-29, by hand (`docs/releasing.md` step 5)
- **Files reviewed:** the version keys of `LibKa0s-Sim-1.0` and `LibKa0s-Widgets-1.0`, neither of which moved
- **Commits since the previous release touching them:** 0

## Actions

None.
