# Analysis — 20261130-154323

- **Addon:** LibKa0s 1.121.0 (release run, `--release 1.122.0`; `addonVersion` reads 1.121.0 because
  the tag `v1.121.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `a291c2c8` (`feat/2026-11-29-lh-feedback`), clean: the v1.122.0 release, all but its own
  record (the three Feed commits `a0a96941`, `4bdc0214`, `8df37dd6` and the version-pointer commit).
  The record (this bundle, its `RESULTS.md` row and the changelog's release-gate lines) follows as one
  commit, and the tag is cut on it at the owner's go-ahead (Ka0s Loot History's feedback round).
- **Previous run:** [`20261129-100047`](../20261129-100047/) (at `11d87cc7`, v1.121.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.122.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15. **Perf was not measured**: this
repository ships no `tests/perf.lua`, so v1.122.0 was verified across **three** suites, not four.

No file is new to the `layout-§1` band. `FeedRow.lua` stands at 999 lines, one under the band's floor:
its next growth enters the band and owes a census row or a peel (the parts-and-fit block is the seam).
The fourteen band files are the previous run's fourteen, each disposition carried.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261129-100047 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 431 files | [`lint.txt`](lint.txt) | No (431 files) |
| tests | pass | 5702 passed, 3 skipped, 0 failed, 5705 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5673 -> 5702 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +718, functions +89; Avg tokens 62.3 -> 62.5 |

| Metric | Value |
|---|---|
| Total NLOC | 130116 |
| Functions | 18471 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 62.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` on the same tree, outside the runner: 5702
passed, 0 failed, 3 skipped, 5705 total. The seed tools' own cases, `python3 -m pytest -q tools/seeds`,
ran outside the runner too: 51 passed.

## What moved

- **Payload:** three Feed files move, no other: `FeedModel.lua` 1 -> 3 (`PlaceFromRect`, a drop goes
  to the nearest slot; the countdown bar's style keys), `FeedRow.lua` 1 -> 3 (the bar's height, edge,
  side, direction and track; a part's own text style; parts that fit their line) and `FeedInput.lua`
  1 -> 2 (`onMoved(x, y, slot)`, the handle docked away from the growth at the toasts' width,
  `d.onAnchorClick`). Feed key 1.1.1.1 -> 1.3.3.2 (the branch's interim keys 1.2.1.2 and 1.3.2.2 were
  never released). `Feed.lua` stays at minor 1. No `NEEDS_*` floor rises.
- **Kit:** unchanged at revision 67; the branch did not touch `testkit/`.
- **Contract changes:** additive. A two-argument `onMoved` host keeps running, but should save the
  slot it is now handed (the 1.2.1.2 document's *Moving to* section says why); every new style key
  and spec field defaults to the old look.
- **Lint:** unchanged at 431 files: no file was added.
- **Tests:** 5673 -> 5702 passed: 29 new cases in `tests/test_feed_model.lua`,
  `tests/test_feed_input.lua` and `tests/test_feed_style.lua`, and re-pins in `tests/test_feed.lua`.
  The three skips are unchanged declared skips, not passes.
- **Complexity:** NLOC 129398 -> 130116, functions 18382 -> 18471; Avg tokens 62.3 -> 62.5; Avg CCN
  and Avg NLOC unchanged at 2.2 and 6.9. Max CCN still 15, 0 warnings.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fourteen as the previous run, each disposition carried. |
| under the band, at its edge | `LibKa0s/FeedRow.lua` | 999 | Watch: the next growth enters the band; peel the parts-and-fit block or add a census row then. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-11-30, by hand
- **Files reviewed:** none required: no Sim file and not `Widgets.lua` moved. The feed's `Preview` and
  `SetStrip` paths are untouched; the new placement and drop behavior is pinned by
  `tests/test_feed_input.lua` and `tests/test_feed_model.lua`.
- **Commits since the previous release touching them:** 0.

## Actions

1. Tag `v1.122.0` on this record commit and merge `feat/2026-11-29-lh-feedback` to `master` (owner's
   go-ahead, 2026-11-30).
2. Loot History re-vendors this build from the tag (`libs/LibKa0s/`, the kit unchanged at revision 67),
   rolling its `CLAUDE.md` provenance line to the tagged `v1.122.0`.
3. The other consumers are not re-vendored with this release (owner's ruling, 2026-11-30); tracked in
   LibKa0s#126.
