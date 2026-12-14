# Analysis — 20261214-102353

- **Addon:** LibKa0s 1.132.0 (release run, `--release 1.133.0`; `addonVersion` reads 1.132.0 because
  the tag `v1.132.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `39231f1e` (`feat/2026-12-13-issue-batch`), clean: the v1.133.0 release (the library
  half of the M6 minimize rollout, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md`,
  ruling D9), all but its own record. The record (this bundle, its `RESULTS.md` row and the
  changelog's release-notes lines) follows as one commit, which the tag names.
- **Previous run:** [`20261213-225640`](../20261213-225640/) (at `9371f3da`, the v1.132.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.133.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.133.0 was verified across **three**
suites, not four. No release since the previous run went out without a record.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261213-225640 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 500 files | [`lint.txt`](lint.txt) | 499 -> 500 files |
| tests | pass | 6385 passed, 4 skipped, 0 failed, 6389 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6377 -> 6389 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 145744 |
| Functions | 20666 |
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

Against the previous run (`20261213-225640`, v1.132.0, also the previous release run):

- **Payload:** one minor moved, `DebugLogWindow.lua` 5 -> 6 (the debug console's stock minimize mark
  and its fold to the title bar, LibKa0s#139). No payload file is added, no major is new and no
  `NEEDS_*` floor rises. Key: DebugLog 24.17.2.6. `DebugLogWindow.lua` grows 616 -> 699 lines,
  outside the band.
- **Kit:** unchanged at revision 75.
- **Tests:** 6373 -> 6385 passed, 6377 -> 6389 total, per [`test-cases.md`](test-cases.md): the new
  suite `test_debuglog_fold.lua` (twelve cases, three of them characterization committed before the
  change). Existing console cases in `test_debuglog.lua`, `test_header_buttons.lua` and
  `test_resize_windows.lua` were re-pinned (title-bar order, offsets, minimum widths), not added. The
  four skips are declared skips, not passes.
- **Lint:** 499 -> 500 files, the new suite; still 0/0.
- **Complexity:** NLOC 145552 -> 145744, functions 20631 -> 20666; Avg CCN 2.2, Avg NLOC 6.9 and Avg
  tokens 66.5 unchanged; max CCN 15 with 0 warnings.
- **Band:** thirteen files, unchanged; no member grew past its trigger in this release.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them moved in this release. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-14, by hand
- **Reason:** the release moved none of step 5's minors (`Sim.lua`, `SimTimeline.lua`,
  `SimPanel.lua`, or `Widgets.lua`, which defines `W.TestStrip`); only `DebugLogWindow.lua` moved.
  The sim step panel was checked for the carve-out alone: `tests/test_debuglog_fold.lua` pins that it
  carries no minimize mark.

## Actions

1. Tag `v1.133.0` on the record commit (done locally); push it and merge
   `feat/2026-12-13-issue-batch` to `master` on the owner's go-ahead, with WowAddonStandards v2.132.0
   (renumber the README's standards pointer if that version moves before finalize).
2. `docs/releasing.md` step 8: re-vendor v1.133.0 into the consumers (the batch's `RV133-<addon>`
   items); Ka0s Bank Ledger, Ka0s Panel Master and Ka0s Loot History re-pin their console pins.
3. Smoke the console fold in game: the folded height against each skin's title band, the title bar
   staying put, and the resize grip's bounds not clamping the folded height.
