# Analysis — 20261201-050440

- **Addon:** LibKa0s 1.122.0 (release run, `--release 1.123.0`; `addonVersion` reads 1.122.0 because
  the tag `v1.122.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `4eee7bb6` (`feat/2026-11-30-libka0s-112-125`), clean: the v1.123.0 release, all but its
  own record (LibKa0s issues #112 to #125, the version-pointer commit `c90a41fe` and the complexity
  commit `4eee7bb6`). The record (this bundle, its `RESULTS.md` row and the changelog's release-gate
  lines) follows as one commit. No tag is cut in this run: the tag and the merge wait for the owner's
  go-ahead (Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`).
- **Previous run:** [`20261130-154323`](../20261130-154323/) (at `a291c2c8`, v1.122.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.123.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15. **Perf was not measured**: this
repository ships no `tests/perf.lua`, so v1.123.0 was verified across **three** suites, not four.

A first `--release 1.123.0` run on `c90a41fe` (stamp `20261201-045541`, not committed) measured seven
functions above CCN 15, all new on this branch; `4eee7bb6` split each into small local helpers with no
behavior or member change, and this run is the re-take. No file is new to the `layout-§1` band; four
library files stand at 997 to 999 lines, one to three under it.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261130-154323 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 447 files | [`lint.txt`](lint.txt) | 431 -> 447 files |
| tests | pass | 5898 passed, 4 skipped, 0 failed, 5902 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5702 -> 5898 passed; 3 -> 4 skipped |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +4789, functions +702; Avg tokens 62.5 -> 62.6 |

| Metric | Value |
|---|---|
| Total NLOC | 134905 |
| Functions | 19173 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 62.6 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` on the same source, outside the runner: 5898
passed, 0 failed, 4 skipped, 5902 total. The seed tools' own cases, `python3 -m pytest -q tools/seeds`,
ran outside the runner too: 51 passed.

**The new skip.** Kit revision 68's `test_toc_paths.lua` live case reports a skip here, carrying its
reason in [`tests.txt`](tests.txt): no `.toc` at the repository root (a library repo), so there is no
TOC comment to check. Its self-test (a planted stale path fails, a live one passes) runs and passes.
It is counted in the total and never in `passed`, and at the release gate it is NOT EVALUATED.

## What moved

- **Payload:** Core 20.1 -> 20.2 (CorePixel 2, `PixelSize`); DebugLog 23.14.1.5 -> 23.15.1.5
  (DebugLogDiagnostics 15); Feed 1.3.3.2 -> 2.4.3.2 (Feed 2, `onClose`; FeedModel 4, the nudge clamp
  lifted); IconBrowser 1.3.2 -> 1.3.3 (IconBrowser 3, `Resolve`, `ValidFileId`, `Lease`, `fileIdOnly`);
  Options to 39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1 (Options 39, OptionsSwitch 2, the new
  `OptionsIconChooser.lua` 1); Tooltip 1 -> 2 (`PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines`);
  Widgets to 31.4.7.18.3.8.8.7.3.2.1 (Widgets 31, WidgetsDragHandle 18, WidgetsHeader 3, the new
  `WidgetsDragPlace.lua` 1); and the new major `LibKa0s-TooltipBlock-1.0` key 1. No `NEEDS_*` floor
  rises. The branch's interim keys (Options 38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4, Widgets 30.4.7.17.3.8.8.7.3.2, Feed 2.3.3.2)
  were never released.
- **Kit:** 67 -> 68 (`toc_paths.lua` and `test_toc_paths.lua`, the TOC-comment path gate, toc-file-§5;
  `Kit.keybindThroughTab`'s trailing mock).
- **Contract changes:** additive. A saved Feed nudge past 600 now reads back unclamped (up to
  `NUDGE_LIMIT`); every other new field defaults to the old behavior.
- **Lint:** 431 -> 447 files: the new library, kit and suite files.
- **Tests:** 5702 -> 5898 passed (196 new cases across the branch's new and extended suites); the
  skips move 3 -> 4 with the TOC-path live case above. The three older skips are unchanged declared
  skips, not passes.
- **Complexity:** NLOC 130116 -> 134905, functions 18471 -> 19173; Avg tokens 62.5 -> 62.6; Avg CCN
  and Avg NLOC unchanged at 2.2 and 6.9. Max CCN still 15, 0 warnings, after the seven splits.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fourteen as the previous run, each disposition carried. |
| under the band, at its edge | `LibKa0s/Core.lua`, `LibKa0s/FeedRow.lua`, `LibKa0s/Perf.lua`, `LibKa0s/Widgets.lua` (999 each), `LibKa0s/WidgetsDragHandle.lua` (997) | 997–999 | Watch: the next growth of any enters the band and owes a census row or a peel. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-01, by hand
- **Files reviewed:** `Widgets.lua` moved (minor 31, `dock = "anchor"` for `TestStrip` /
  `DockTestStrip`), so step 5's re-look ran: `tests/test_widgets_teststrip.lua` (21 cases, unchanged on
  the branch and passing), `tests/fixture_sim_panel.lua` and every `tests/test_sim_*.lua` (unchanged;
  no Sim file moved), and `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md`. The new dock is
  opt-in and pinned by `tests/test_widgets_draghandle_anchor.lua`; every existing dock is unchanged.
- **Commits since the previous release touching them:** 2 (`f1bffb75`, `39f6a964`, both `LK-120`,
  `Widgets.lua` only).
- **Note:** hosts affected: none until one opts into `dock = "anchor"` at its re-vendor.

## Actions

1. At the owner's go-ahead: merge `feat/2026-11-30-libka0s-112-125` to `master` and tag `v1.123.0`,
   after re-reading the tag preconditions in `docs/releasing.md` step 7 off this bundle.
2. The owner's re-vendor of each consumer, with the hints in `CHANGELOG.md`'s v1.123.0 *Re-vendor
   notes*: the `test_toc_paths` suite entry; Bank Ledger (`BankLedger.toc:64`) and Panel Master
   (`PanelMaster.toc:77`) fix a TOC comment naming the retired `modules/DebugLog.lua` first.
