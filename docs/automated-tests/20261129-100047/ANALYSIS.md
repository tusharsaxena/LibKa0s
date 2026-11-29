# Analysis — 20261129-100047

- **Addon:** LibKa0s 1.120.0 (release run, `--release 1.121.0`; `addonVersion` reads 1.120.0 because
  the tag `v1.120.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `11d87cc7` (`feat/2026-11-27-feed`), clean: the v1.121.0 release, all but its own
  record, the merge of `master` (v1.119.0, v1.120.0) into the Feed branch with the renumber from
  v1.119.0. The record (this bundle, its `RESULTS.md` row and the changelog's release-gate lines)
  follows as one commit, and the tag is cut on it at the owner's go-ahead (Loot History #38).
- **Previous run:** [`20261128-140211`](../20261128-140211/) (at `df1b9704`, v1.120.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.121.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15. **Perf was not measured**: this
repository ships no `tests/perf.lua`, so v1.121.0 was verified across **three** suites, not four.

No file is new to the `layout-§1` band: the four Feed files are each under it (`Feed.lua` 813,
`FeedRow.lua` 758, `FeedModel.lua` 403, `FeedInput.lua` 252), and the fourteen band files are the
previous run's fourteen, each disposition carried.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261128-140211 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 431 files | [`lint.txt`](lint.txt) | 421 -> 431 files |
| tests | pass | 5673 passed, 3 skipped, 0 failed, 5676 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5578 -> 5673 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +3436, functions +425; Avg CCN 2.1 -> 2.2 |

| Metric | Value |
|---|---|
| Total NLOC | 129398 |
| Functions | 18382 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 62.3 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` on the same tree, outside the runner: 5673
passed, 0 failed, 3 skipped, 5676 total. The seed tools' own cases, `python3 -m pytest -q tools/seeds`,
ran outside the runner too: 51 passed.

## What moved

- **Payload:** four files are added, the new `LibKa0s-Feed-1.0` (`Feed.lua`, `FeedModel.lua`,
  `FeedRow.lua`, `FeedInput.lua`, each minor 1, key 1.1.1.1), loaded directly after `Toast.lua`.
  `DebugLogDiagnostics.lua` 13 -> 14 (DebugLog key 23.13.1.5 -> 23.14.1.5): the report's major list
  names Feed beside v1.119.0's Verdict. The branch had taken 13 for the same change; the merge moves
  it above `master`'s 13. No `NEEDS_*` floor rises.
- **Kit:** unchanged at revision 67; the branch did not touch `testkit/`.
- **Contract changes:** additive. The Feed member manifest is new (`docs/api/Feed/members-1.1.1.1.json`);
  DebugLog's 23.14.1.5 manifest carries no member change.
- **Lint:** 421 -> 431 files: the four Feed files, `tests/fixture_feed.lua` and the five Feed suites.
- **Tests:** 5578 -> 5673 passed: 95 new cases in `tests/test_feed.lua`, `tests/test_feed_model.lua`,
  `tests/test_feed_style.lua`, `tests/test_feed_motion.lua` and `tests/test_feed_input.lua`. The three
  skips are unchanged declared skips, not passes.
- **Complexity:** NLOC 125962 -> 129398, functions 17957 -> 18382; Avg CCN 2.1 -> 2.2, Avg NLOC
  6.8 -> 6.9, Avg tokens 61.8 -> 62.3. Max CCN still 15, 0 warnings.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fourteen as the previous run, each disposition carried. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-11-29, by hand
- **Files reviewed:** none required: no Sim file and not `Widgets.lua` moved. The feed's `Preview` and
  `SetStrip` ride the rows' own present and paint path, pinned by `tests/test_feed.lua` and
  `tests/test_feed_input.lua`.
- **Commits since the previous release touching them:** 0.

## Actions

1. Tag `v1.121.0` on this record commit and merge `feat/2026-11-27-feed` to `master` (owner's go-ahead).
2. Loot History re-vendors this build (`libs/LibKa0s/` and `tests/_kit/`, kit revision 67), rolling its
   `CLAUDE.md` provenance line to v1.121.0 and re-pinning `DebugLogDiagnostics 14` where its suites pin it.
