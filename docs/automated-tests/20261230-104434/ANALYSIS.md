# Analysis — 20261230-104434

- **Addon:** LibKa0s 1.150.0 (release run, `--release 1.150.0`; `addonVersion` reads 1.149.0 because `v1.149.0` is the
  nearest tag, and `v1.150.0` is cut on this record's commit)
- **Verdict:** green
- **Commit:** `a2a180c8` (`feat/2026-12-30-matsbar-header-trainers`), clean
- **Previous run:** [`20261229-213506`](../20261229-213506/), v1.149.0's record

## Headline

Lint, tests, perf and complexity all pass: 7448 tests passed, 0 failed, 4 skipped; 58 of 58 budget checks within; no
function over CCN 15. The release adds one lookup, `RecipeTaught` on `LibKa0s-ForeverDB-1.0`, and kit revision 84
(TradeCraft#8). One band file's re-check trigger fired and is re-ruled. This is the first and only release run of it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261229-213506 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 599 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7448 passed, 4 skipped, 0 failed, 7452 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7445 -> 7452 total |
| perf | pass | 12 scenarios, budgets 58/58 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | the same 58 checks |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC and functions up, averages level |

| Metric | Value |
|---|---|
| Total NLOC | 174085 |
| Functions | 24947 |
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

- **Tests:** 7 cases more, all for `RecipeTaught`.
- **Perf:** no check was added and no ceiling changed. No byte figure moved by more than 0.02%. The check closest to a
  time budget is `iconBrowser.gameTab`, 24.349 ms of 32; the closest to a byte ceiling is `fdbFull.arrive`, at 98.0%,
  where it was.
- **Complexity:** NLOC 173995 -> 174085 and functions 24924 -> 24947, with average NLOC and CCN where they were.
- **Not measured here:** no perf scenario covers `RecipeTaught`, and these figures come from the kit's invented database,
  not from ForeverDB in the client. Trade Craft's smoke rows cover that.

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
| 1000–1500 (on notice) | `LibKa0s/ForeverDBCreatures.lua` | 1180 | Trigger fired (a new public member); re-ruled 2026-12-30 in [`RESULTS.md`](../RESULTS.md), accepted |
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
- **Asked:** 2026-12-30, by hand (`docs/releasing.md` step 5)
- **Files reviewed:** the version keys of `LibKa0s-Sim-1.0` and `LibKa0s-Widgets-1.0`, neither of which moved
- **Commits since the previous release touching them:** 0

## Actions

- `LibKa0s/ForeverDBCreatures.lua`: the next public member, or 1200 lines, peels the index definitions and their steps.
