# Analysis — 20261208-174215

- **Addon:** LibKa0s 1.128.0 (release run, `--release 1.129.0`; `addonVersion` reads 1.128.0 because
  the tag `v1.128.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `06292add` (`feat/2026-12-08-collection-sweep`), clean: the v1.129.0 release (the
  2026-12-08 collection sweep, milestone M3), all but its own record. The record (this bundle, its
  `RESULTS.md` row and the changelog's two release lines) follows as one commit, which the tag names.
- **Previous run:** [`20261208-173207`](../20261208-173207/) (at `4819cd20`, this release's first run,
  which did not meet the gate); previous release run [`20261207-143532`](../20261207-143532/) (at
  `f97e3704`, v1.128.0)

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.129.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. The previous run read
five functions above CCN 15; `06292add` split them, with no behavior change, and this run is the one
the tag is cut from. **Perf was not measured**: this repository ships no `tests/perf.lua`, so v1.129.0
was verified across **three** suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261208-173207 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 483 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 6187 passed, 4 skipped, 0 failed, 6191 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | No |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | warnings 5 -> 0, max CCN 19 -> 15 |

| Metric | Value |
|---|---|
| Total NLOC | 142089 |
| Functions | 20072 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip: the repository ships no `tests/perf.lua`, so the run says nothing about
runtime cost. It is a recorded hole in the gate, not a pass
([`../README.md`](../README.md)).

## What moved

Against the previous run (`20261208-173207`, same release):

- **Complexity:** NLOC 142076 -> 142089, functions 20066 -> 20072 (the six helpers the split added);
  warnings 5 -> 0, max CCN 19 -> 15. Avg CCN 2.2, Avg NLOC 6.9 and Avg tokens 66.8 unchanged.
- **Lint, tests, band:** unchanged (483 files, 6191 cases, 12 band files).

Against the previous release run (`20261207-143532`, v1.128.0):

- **Payload:** the v1.129.0 `CHANGELOG.md` block lists every key; one new major,
  `LibKa0s-Export-1.0` (key 1.1), and one new file in an existing major, `IconBrowserLease.lua`
  (IconBrowser key 1.3.4.1). No `NEEDS_*` floor rises.
- **Kit:** revision 71 -> 72; `tests/_kit/` re-synced.
- **Lint:** 457 -> 483 files.
- **Tests:** 5993 -> 6187 passed, 5997 -> 6191 total, per [`test-cases.md`](test-cases.md). The four
  skips are declared skips, not passes.
- **Complexity:** NLOC 137912 -> 142089, functions 19429 -> 20072; Avg CCN 2.2 and Avg NLOC 6.9
  unchanged, Avg tokens 67.1 -> 66.8; max CCN 15 with 0 warnings, as at v1.128.0.
- **Band:** 15 -> 12 files: `tests/test_feed_style.lua`, `tests/test_media.lua` and
  `tests/test_verdict_kernel.lua` peeled out; `LibKa0s/IconBrowser.lua` 1205 -> 1104.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twelve files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same twelve as the previous run, each disposition carried. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-08, by hand
- **Files reviewed:** `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` (two new,
  `test_sim_panel_shown.lua` and `test_sim_panel_close.lua`; `test_sim_sample.lua` and
  `test_sim_seam.lua` re-pinned), `tests/test_widgets_teststrip.lua`,
  `docs/api/Sim/version-7.3.12.5-docs.md` and `docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`.
- **Commits since the previous release touching them:** `8bd0e938` (`LIB-ABT-13`, Sim 7 and
  SimPanel 12, `panel.onShown`), `783508b9` (`LIB-RNG-3`, SimPanelRender 5, `panel.close`) and
  `de79080c` (`ISS-LK132`, Widgets 32, Footer's `pixelStopAt`): three. The previous run's write-up
  credited a Widgets move to the `LKA-7` lint commit as well; `git log v1.128.0.. -- LibKa0s/Widgets.lua`
  names `de79080c` alone.
- **Note:** both Sim fields are opt-in, so a scenario is unchanged unless its host adopts. Widgets
  minor 32 touches the Footer's hairline only; `W.TestStrip` draws none of it, so no test-mode strip
  changes. Hosts for step 8: AbsorbTracker (`onShown`), RangeMaster and KickCD (`close = false`).

## Actions

1. Tag `v1.129.0` on the record commit and merge `feat/2026-12-08-collection-sweep` to `master`,
   under the owner's pre-authorization for this run.
2. `docs/releasing.md` step 8 (re-vendor every consumer) is milestone M6 of the 2026-12-08
   collection sweep, not this run: every consumer re-vendors v1.129.0 there, each adopter named in
   the block's *What a consumer owes* lines.
