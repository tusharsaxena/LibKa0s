# Analysis — 20261216-015148

- **Addon:** LibKa0s 1.134.0 (release run, `--release 1.135.0`; `addonVersion` reads 1.134.0 because
  the tag `v1.134.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `07386942` (`feat/2026-12-16-owner-feedback-r8b`), clean: the v1.135.0 release (the
  library half of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`, `R8B-LK1`: a locked
  window hides its resize grip), all but its own record. The record (this bundle, its `RESULTS.md`
  row and band disposition, and the changelog's release-notes lines) follows as one commit, which the
  tag names.
- **Previous run:** [`20261215-105244`](../20261215-105244/) (at `c80e28ef`, the v1.134.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.135.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.135.0 was verified across **three**
suites, not four. No release since the previous run went out without a record. This is the first
`--release 1.135.0` run; none was discarded.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261215-105244 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 506 files | [`lint.txt`](lint.txt) | 505 -> 506 files |
| tests | pass | 6443 passed, 4 skipped, 0 failed, 6447 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6432 -> 6447 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 147186 |
| Functions | 20874 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip: the repository ships no `tests/perf.lua`, so the run says nothing about
runtime cost. The change adds no per-frame work: a grip re-reads its lock only at build, on its
window's `OnShow` and when the host syncs. It is a recorded hole in the gate, not a pass
([`../README.md`](../README.md)).

## What moved

Against the previous run (`20261215-105244`, v1.134.0, also the previous release run):

- **Payload:** no file added. Minors moved: Core 22 (`MakeResizable`'s `opts.isLocked`,
  `grip:Sync()`, `grip:IsLocked()`, `SyncResizeGrips([owner])`), Widgets 33 (`Footer`'s inset follows
  its grip), WidgetsHeader 7 (`Fold` keeps a locked grip hidden on expand; the marker font comment,
  LibKa0s#143) and OptionsComposeMaster 4 (*Lock frame*'s tooltip names resizing). Keys: Core 22.3,
  Widgets 33.4.7.19.3.8.8.9.7.2.3.1.1, Options 41.5.48.4.7.2.9.19.3.2.4.22.4.13.7.5.8.9.14.3.1.2.5.2.
  No major is new and no `NEEDS_*` floor rises.
- **Kit:** revision 76, unchanged.
- **Tests:** 6428 -> 6443 passed, 6432 -> 6447 total, per [`test-cases.md`](test-cases.md): the new
  suite `test_core_resize_lock.lua` (fourteen cases) and one footer case, plus re-pinned minors. The
  four skips are declared skips, not passes. The suite also ran green under `KA0S_KIT_CLIENT=forever`
  (6443 passed) before this run.
- **Lint:** 505 -> 506 files (the new suite); still 0/0.
- **Complexity:** NLOC 146977 -> 147186, functions 20839 -> 20874; averages unchanged; max CCN 15
  with 0 warnings.
- **Band:** thirteen -> fourteen files. `LibKa0s/Core.lua` joins at 1047 lines (999 at minor 21),
  ruled *accepted* in [`../RESULTS.md`](../RESULTS.md) with the resize-grip section as its seam and a
  1100-line trigger. `Widgets.lua` stays at 999, under its 1000-line trigger. No other trigger fired.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/Core.lua` | 1047 | Accepted 2026-12-16 in `../RESULTS.md`: seam the resize-grip section, trigger 1100 lines or the next minor that adds a function to it. |
| 1000–1500 (on notice) | the other thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them fired in this release. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-16, by hand
- **Reason:** of step 5's files, `Widgets.lua` moved (to 33), but only `Footer`'s right inset;
  `W.TestStrip`, its docking and its flavors are byte-identical. `Sim.lua`, `SimTimeline.lua` and
  `SimPanel.lua` did not move. `tests/test_widgets_teststrip.lua`, `tests/test_widgets_teststrip_dock.lua`,
  `tests/fixture_sim_panel.lua` and every `tests/test_sim_*.lua` pass unchanged. No host's scenarios
  or test-mode strips are affected.

## Actions

1. Tag `v1.135.0` on the record commit (done locally); push it and merge
   `feat/2026-12-16-owner-feedback-r8b` to `master` on the owner's go-ahead, with WowAddonStandards
   v2.134.0 (the locked-grip rule); move the README's standards pointer from v2.133.0 when it merges.
2. `docs/releasing.md` step 8: re-vendor v1.135.0 into every consumer; suites re-pin moved minors,
   and a stub of the Core table adds `SyncResizeGrips`. Adoption: every lockable resizable window
   passes `isLocked` and syncs from its lock reaction.
3. Smoke in game: lock a resizable window (grip hidden, corner press does nothing), unlock (grip
   back), lock while closed then open, fold and expand while locked, the footer's corner, and combat.
