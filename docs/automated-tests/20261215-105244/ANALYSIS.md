# Analysis — 20261215-105244

- **Addon:** LibKa0s 1.133.0 (release run, `--release 1.134.0`; `addonVersion` reads 1.133.0 because
  the tag `v1.133.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `c80e28ef` (`feat/2026-12-15-fade-fold-marker`), clean: the v1.134.0 release (the
  library half of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`: the window fade,
  LibKa0s#98, and the fold's mode marker), all but its own record. The record (this bundle, its
  `RESULTS.md` row and the changelog's release-notes lines) follows as one commit, which the tag names.
- **Previous run:** [`20261214-102353`](../20261214-102353/) (at `39231f1e`, the v1.133.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.134.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.134.0 was verified across **three**
suites, not four. No release since the previous run went out without a record.

One earlier `--release 1.134.0` run on this branch, at `fda63234`, read complexity **3 over CCN 15**
(`FADER.Hide` 16 in `WidgetsFade.lua`, `Browser.Open` 17 in `IconBrowser.lua`, `markerString` 23
in `WidgetsHeader.lua`, all three new or grown in this release). That bundle failed the tag's
precondition and was discarded uncommitted. `c80e28ef` split each function into file locals with no
behavior or member change, and this run is the one the tag is cut from.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261214-102353 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 505 files | [`lint.txt`](lint.txt) | 500 -> 505 files |
| tests | pass | 6428 passed, 4 skipped, 0 failed, 6432 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6389 -> 6432 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 146977 |
| Functions | 20839 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 13 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip: the repository ships no `tests/perf.lua`, so the run says nothing about
runtime cost, the per-frame cost of a running fade included. It is a recorded hole in the gate, not
a pass ([`../README.md`](../README.md)).

## What moved

Against the previous run (`20261214-102353`, v1.133.0, also the previous release run):

- **Payload:** one file added, `WidgetsFade.lua` (minor 1, paired on the Widgets shell, loaded after
  `WidgetsFramePick.lua`). Minors moved: WidgetsCopyWindow 9, WidgetsHeader 6 (the fold's mode
  marker), OptionsAppearance 9 (`O.FadeRows`), OptionsSkinPicker 14, DebugLog 25, ExportWindow 2,
  PerfPanel 15, SimPanelRender 8, IconBrowser 5 and WaypointArrow 5 (each library window routed
  through the fader). Keys: Widgets 32.4.7.19.3.8.8.9.6.2.3.1.1, Options
  41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2, DebugLog 25.17.2.6, Export 1.2, Perf
  19.1.1.15, Sim 9.3.13.8, IconBrowser 1.3.5.1, WaypointArrow 5.3. No major is new and no `NEEDS_*`
  floor rises.
- **Kit:** revision 75 -> 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`).
- **Tests:** 6385 -> 6428 passed, 6389 -> 6432 total, per [`test-cases.md`](test-cases.md): the new
  suites `test_widgets_fade.lua`, `test_options_fade_rows.lua`, `test_fade_windows.lua` and
  `test_header_fold_marker.lua`, plus re-pinned minors in existing suites. The four skips are
  declared skips, not passes.
- **Lint:** 500 -> 505 files (the new payload file and the four new suites); still 0/0.
- **Complexity:** NLOC 145744 -> 146977, functions 20666 -> 20839; Avg CCN 2.2 and Avg NLOC 6.9
  unchanged, Avg tokens 66.5 -> 66.4; max CCN 15 with 0 warnings after the split described above.
- **Band:** thirteen files, unchanged in membership. Two triggers fired in this release and are
  re-ruled in [`../RESULTS.md`](../RESULTS.md): `OptionsSkinPicker.lua` 1399 -> 1404, past its
  1400-line trigger, from the picker's fade-in (five lines, no function); and `IconBrowser.lua`
  1104 -> 1126, whose minor-5 half fired when the CCN split added two file locals. Neither seam
  moved. `WaypointArrow.lua` grew 1311 -> 1320 with no function added and stays under its trigger.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/OptionsSkinPicker.lua` | 1404 | Re-ruled 2026-12-15 in `../RESULTS.md`: new trigger 1425 lines, or the next minor that adds a function, which peels first. |
| 1000–1500 (on notice) | `LibKa0s/IconBrowser.lua` | 1126 | Re-ruled 2026-12-15 in `../RESULTS.md`: 1150 lines, or the next minor (6 onward) that adds a function. |
| 1000–1500 (on notice) | the other eleven files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them fired in this release. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-15, by hand
- **Reason:** of step 5's files, `SimPanelRender.lua` (the step panel's render half) moved, to minor
  8: the step panel's Show and Hide go through the fader and `IsPanelShown` reads the logical
  state. `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` and `Widgets.lua` (`W.TestStrip`) did not
  move. `tests/fixture_sim_panel.lua` and every `tests/test_sim_*.lua` pass unchanged, because the
  kit's instant fade mode completes each fade inside its call; `tests/test_fade_windows.lua` covers
  the panel's fade both ways. No scenario, step, verb or strip changed, so no host's scenarios or
  test-mode strips are affected. The fold's mode marker (WidgetsHeader 6) is the folded-window form
  of a host's test or sim strip; the hosts that adopt it are listed in the CHANGELOG block.

## Actions

1. Tag `v1.134.0` on the record commit (done locally); push it and merge
   `feat/2026-12-15-fade-fold-marker` to `master` on the owner's go-ahead, with WowAddonStandards
   v2.133.0 (move the README's standards pointer from v2.132.0 when that version merges).
2. `docs/releasing.md` step 8: re-vendor v1.134.0 into every consumer; suites re-pin `KIT_VERSION`
   76 and any moved minor, and a stub of the Widgets or Options table adds the new members.
3. Smoke the fade in game (the library windows both ways, Escape mid-fade, combat start) and the
   folded mode marker; the perf cost of a running fade is unmeasured here.
4. Peel `OptionsSkinPicker.lua`'s instance verbs at its next function-adding minor.
