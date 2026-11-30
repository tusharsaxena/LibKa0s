# Analysis — 20261201-052356

- **Addon:** LibKa0s 1.122.0 (release run, `--release 1.123.0`; `addonVersion` reads 1.122.0 because
  the tag `v1.122.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `635f12c4` (`feat/2026-11-30-libka0s-112-125`), clean: the v1.123.0 release, all but its
  own record. `635f12c4` is the REL-01 review fix (three doc blocks moved back above the functions
  they document in `Tooltip.lua`, `WidgetsHeader.lua` and `WidgetsDragPlace.lua`; comments and order
  only). The record (this bundle, its `RESULTS.md` row and the changelog's release-gate line) follows
  as one commit. No tag is cut in this run: the tag and the merge wait for the owner's go-ahead
  (Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`).
- **Previous run:** [`20261201-050440`](../20261201-050440/) (at `4eee7bb6`, the first v1.123.0
  release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.123.0`, `git.dirty` is `false`, `git.sha` is
`635f12c4`, lint, tests and complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15.
**Perf was not measured**: this repository ships no `tests/perf.lua`, so v1.123.0 was verified across
**three** suites, not four.

Why a re-take: the review fix moved Lua source after `20261201-050440`, so that bundle's sha
(`4eee7bb6`) is no longer the commit to tag or its parent, which step 7's preconditions require. This
run measures the tree the tag is cut over. `20261201-050440` stays as written.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261201-050440 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 447 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 5898 passed, 4 skipped, 0 failed, 5902 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | No |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | No |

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

The four skips are the same four as the previous run, including kit revision 68's
`test_toc_paths.lua` live case (no `.toc` at a library repository's root). A skip is counted in the
total and never in `passed`, and at the release gate it is NOT EVALUATED.

## What moved

- **Payload:** nothing since `20261201-050440`: comments and function order in three files, no minor
  and no member. The release's payload, kit and contract deltas against `v1.122.0` are as
  [`../20261201-050440/ANALYSIS.md`](../20261201-050440/ANALYSIS.md) records them.
- **Lint, tests, complexity:** every figure identical to the previous run.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fourteen as the previous run, each disposition carried. |
| under the band, at its edge | `LibKa0s/Core.lua`, `LibKa0s/FeedRow.lua`, `LibKa0s/Perf.lua`, `LibKa0s/Widgets.lua` (999 each), `LibKa0s/WidgetsDragHandle.lua` (997) | 997–999 | Watch, unchanged: the next growth of any enters the band and owes a census row or a peel. |

## Preview and simulation data

- **Answer:** Current (unchanged from the previous run's re-look; this commit moved no step-5 file)
- **Asked:** 2026-12-01, by hand

## Actions

1. At the owner's go-ahead: merge `feat/2026-11-30-libka0s-112-125` to `master` and tag `v1.123.0`,
   after re-reading the tag preconditions in `docs/releasing.md` step 7 off this bundle.
2. After the tag, the standard branch's `scripts/check-standard.sh` reads `../LibKa0s` at v1.123.0
   (29 majors, 105 files) and its `libka0s-counts` check passes; before the tag it fails there, by
   design, against v1.122.0's 28 and 102.
3. The owner's re-vendor of each consumer, with the hints in `CHANGELOG.md`'s v1.123.0 *Re-vendor
   notes*.
