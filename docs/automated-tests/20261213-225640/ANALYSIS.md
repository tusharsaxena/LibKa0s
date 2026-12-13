# Analysis — 20261213-225640

- **Addon:** LibKa0s 1.131.1 (release run, `--release 1.132.0`; `addonVersion` reads 1.131.1 because
  the tag `v1.131.1` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `9371f3da` (`feat/2026-12-13-issue-batch`), clean: the v1.132.0 release (the library
  half of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`), all but its own record. The record
  (this bundle, its `RESULTS.md` row and the changelog's release-notes line) follows as one commit,
  which the tag names.
- **Previous run:** [`20261210-150428`](../20261210-150428/) (at `034cfdcb`, the v1.131.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.132.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.132.0 was verified across **three**
suites, not four. One of this release's changes is to the Perf major itself (the record's
`context.client` and the Forever identity); it is proven by suite cases over a real Perf context,
not by an offline scenario, which this repository does not carry.

**A release went out with no record.** `v1.131.1` (2026-12-12, SimPanelRender minor 7, the session
pin's unpin) was tagged with no bundle whose `release` field names it: no manifest under
`docs/automated-tests/` carries `"release": "1.131.1"`, and this run's previous run is the v1.131.0
release run. It joins the tags `docs/releasing.md` step 7 lists as released without a record, and
like three of them it is a patch tag, where the step is easiest to skip. It is not backfilled, because a bundle taken now would
measure a different tree; this run measures every change v1.131.1 carried, since its tree contains
them.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-150428 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 499 files | [`lint.txt`](lint.txt) | 492 -> 499 files |
| tests | pass | 6373 passed, 4 skipped, 0 failed, 6377 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6305 -> 6377 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC, functions and band |

| Metric | Value |
|---|---|
| Total NLOC | 145552 |
| Functions | 20631 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 13 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip: the repository ships no `tests/perf.lua`, so the run says nothing about
runtime cost. It is a recorded hole in the gate, not a pass
([`../README.md`](../README.md)).

## What moved

Against the previous run (`20261210-150428`, v1.131.0, also the previous release run; v1.131.1
between them has no record):

- **Payload:** one file added, `WidgetsFramePick.lua` 1 (the frame picker peeled from Aura Master,
  paired on the Widgets shell after `WidgetsDragPlace.lua`), and seven minors moved since v1.131.0:
  `SimPanelRender.lua` 6 -> 7 (v1.131.1), `OptionsTabs.lua` 18 -> 19 (a tab's `muted`),
  `OptionsComposeMaster.lua` 2 -> 3 (the *Lock frame* preview sentence), `WidgetsHeader.lua` 4 -> 5
  (the minimize mark and `W.Fold`), `SkinEUI.lua` 4 -> 5 (`borderInset` and `hover` reach
  EllesmereUI), `Sim.lua` 8 -> 9 (`SAMPLE_YOU`, `SampleYou`, `SampleYouAs`) and `Perf.lua` 18 -> 19
  (`context.client` and the Forever identity). No major is new and no `NEEDS_*` floor rises. Keys:
  Options 41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2, Widgets 32.4.7.19.3.8.8.8.5.2.3.1,
  Skin 19.1.28.11.20.19.2.1.21.1.5.10, Sim 9.3.13.7, Perf 19.1.1.14.
- **Kit:** revision 74 -> 75 (`real_name.lua`: `Kit.guardRealName`, `Kit.assertNoRealName`,
  `Kit.REAL_NAME`), re-vendored into `tests/_kit/` byte for byte.
- **Tests:** 6301 -> 6373 passed, 6305 -> 6377 total, per [`test-cases.md`](test-cases.md): the new
  suites `test_kit_real_name.lua`, `test_header_minimize.lua`, `test_perf_client.lua`,
  `test_widgets_framepick.lua` and `test_options_tabs_muted.lua`, and new cases in
  `test_sim_sample.lua`, `test_sim_panel_close.lua` (v1.131.1), `test_options_compose_master.lua` and
  `test_skin_eui.lua`. The four skips are declared skips, not passes.
- **Lint:** 492 -> 499 files, the new payload file and suites; still 0/0.
- **Complexity:** NLOC 143744 -> 145552, functions 20328 -> 20631; Avg CCN 2.2 and Avg NLOC 6.9
  unchanged, Avg tokens 66.7 -> 66.5; max CCN 15 with 0 warnings.
- **Band:** twelve -> thirteen files. `Perf.lua` enters at 1048 (999 before), accepted in its
  `RESULTS.md` cell with a 1100-line trigger. `Sim.lua` grows 1070 -> 1121, past its 1100-line
  trigger, and its cell is re-ruled (1200 lines, and the next minor that adds to the sample people
  section peels it); that re-ruling was the item executor's call and awaits the owner's
  confirmation. `OptionsTabs.lua` grows 1187 -> 1209, under its 1300-line trigger, and adds no member.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The twelve of the previous run, each disposition carried (`Sim.lua` re-ruled), plus `Perf.lua`, new and accepted. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-13, by hand
- **Reason:** `Sim.lua` moved (minor 9, the sample "you"), so `tests/fixture_sim_panel.lua`, every
  `tests/test_sim_*.lua`, `tests/test_widgets_teststrip.lua` and the new `docs/api/Sim/` and
  `docs/api/Widgets/` documents were re-read against the change at LK-138: the new members are
  lib-level data and readers that no session, panel, verb or strip path reads, and `Widgets.lua`
  (`W.TestStrip`) did not move. Hosts affected, for step 8: those whose test or sim data names the
  player (Drop Watcher, Party Frame Enhanced, Multi Meters, and whatever the roster grep for
  `UnitName("player")`, `UnitFullName`, `GetRealmName` and `CharacterKey` on test and sim paths
  finds); no scenario or test-mode strip changes.

## Actions

1. Tag `v1.132.0` on the record commit (done locally); push it and merge
   `feat/2026-12-13-issue-batch` to `master` on the owner's go-ahead, with WowAddonStandards v2.131.1
   (renumber the README's standards pointer if that version moves before finalize).
2. `docs/releasing.md` step 8: re-vendor v1.132.0 into the consumers; each item's *What a consumer
   owes* in the CHANGELOG block names its adopters.
3. Confirm or overturn the `Sim.lua` band re-ruling (LK-138), and file the follow-ups the item
   reports name: the standalone-windows rule and per-addon HUD rollout for the minimize mark, and the
   dev-copilot `wow-perf-analysis` wording for the new `client:` line.
