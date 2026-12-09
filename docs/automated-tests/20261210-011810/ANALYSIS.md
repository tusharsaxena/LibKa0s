# Analysis — 20261210-011810

- **Addon:** LibKa0s 1.130.0 (release run, `--release 1.130.1`; `addonVersion` reads 1.130.0 because
  the tag `v1.130.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `8fbfb952` (`feat/2026-12-10-side-findings`), clean: the v1.130.1 release (KickCD's
  side finding KC-AT-1 of the 2026-12-09 addon polish), all but its own record. The record (this
  bundle, its `RESULTS.md` row and the changelog's two release lines) follows as one commit, which
  the tag names.
- **Previous run:** [`20261209-160439`](../20261209-160439/) (at `0b002608`, the v1.130.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.130.1`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.130.1 was verified across **three**
suites, not four. The fix this release carries is to the kit runner's perf parser, which this
repository's own perf skip never exercises; it is proven by the three new `tests/test_kit_runner.lua`
cases, which drive the runner over fixture addons that do ship a `tests/perf.lua`.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-160439 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 491 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 6279 passed, 4 skipped, 0 failed, 6283 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6280 -> 6283 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions only |

| Metric | Value |
|---|---|
| Total NLOC | 143489 |
| Functions | 20289 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.7 |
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

Against the previous run (`20261209-160439`, v1.130.0, also the previous release run):

- **Payload:** nothing. No LibStub minor moves, no payload file is added, no major is new and no
  `NEEDS_*` floor rises.
- **Kit:** revision 73 -> 74; `tests/_kit/` re-synced. `run-automated-tests.sh` counts and tables a
  perf scenario row wider than five columns when every field after the iteration count is a number;
  a five-column table renders as before.
- **Tests:** 6276 -> 6279 passed, 6280 -> 6283 total, per [`test-cases.md`](test-cases.md): the three
  new `test_kit_runner.lua` cases. The four skips are declared skips, not passes.
- **Complexity:** NLOC 143433 -> 143489, functions 20284 -> 20289 (the two fixture helpers and three
  case bodies the new cases add); Avg CCN 2.2, Avg NLOC 6.9 and Avg tokens 66.7 unchanged; max CCN
  15 with 0 warnings. The runner is a shell script, so its change is outside lizard's Lua scope.
- **Lint, band:** unchanged (491 files; 12 band files, the same twelve).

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

- **Answer:** Not applicable
- **Asked:** 2026-12-10, by hand
- **Reason:** v1.130.1 moves no LibStub minor. `git log v1.130.0.. -- LibKa0s/` names no commit, so
  `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` and `Widgets.lua` (`W.TestStrip`) are unchanged, and no
  host's scenarios or test-mode strips are affected.

## Actions

1. Tag `v1.130.1` on the record commit and merge `feat/2026-12-10-side-findings` to `master`, on the
   owner's go-ahead.
2. `docs/releasing.md` step 8: re-vendor `tests/_kit/` into the consumers. KickCD is the one whose
   record changes: its next automated-tests run should show seven perf scenarios and a six-column
   Perf table, with no change to its `tests/perf.lua`.
