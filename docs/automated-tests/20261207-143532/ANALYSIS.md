# Analysis — 20261207-143532

- **Addon:** LibKa0s 1.127.0 (release run, `--release 1.128.0`; `addonVersion` reads 1.127.0 because
  the tag `v1.127.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `f97e3704` (`feat/2026-12-07-lh-suite-hook`), clean: the v1.128.0 release, all but its
  own record. That is Ka0s Loot History's open items (its plan `docs/superpowers/plans/2026-12-07-open-items.md`,
  task K1): the kit's per-suite hook (`9157ac70`), the version-pointer commit (`11275453`) and the
  review fixes (`f97e3704`). The record (this bundle, its `RESULTS.md` row and the changelog's
  release-gate lines) follows as one commit, which the tag names.
- **Previous run:** [`20261204-115349`](../20261204-115349/) (at `5fc0ec5f`, v1.127.0's release run)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.128.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed.
**Perf was not measured**: this repository ships no `tests/perf.lua`, so v1.128.0 was verified across
**three** suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261204-115349 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 457 files | [`lint.txt`](lint.txt) | 456 -> 457 files |
| tests | pass | 5993 passed, 4 skipped, 0 failed, 5997 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5982 -> 5993 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +273, functions +26 |

| Metric | Value |
|---|---|
| Total NLOC | 137912 |
| Functions | 19429 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 67.1 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 15 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` outside the runner, at `f97e3704`: 5993
passed, 0 failed, 4 skipped.

## What moved

- **Payload:** `LibKa0s-Feed-1.0` key 5.7.6.3.3.3 -> 5.8.7.3.3.3 (FeedModel 7 -> 8, FeedRow 6 -> 7):
  `style.glowThickness` (whole UI units, 1..4, default 2) and `style.glowIntensity` (breath peak,
  0..1, default 0.7). The defaults reproduce the old glow exactly. No member is added, and no
  `NEEDS_*` floor rises.
- **Kit:** revision 70 -> 71: `Kit.run{ afterSuite = fn }`, called once per suite before the leak gate
  measures it, and the runner drops each case's body once it has run. `tests/_kit/` is re-synced.
- **Contract changes:** additive. One behavior change under an unchanged signature: a case's `fn` is
  nil after the case has run. Only this repo's own tests read `Kit.__tests()`.
- **Lint:** 456 -> 457 files, +1: `tests/test_kit_after_suite.lua`.
- **Tests:** 5982 -> 5993 passed, +11: the new `test_kit_after_suite.lua` 6, `test_feed_model.lua` +1
  and `test_feed_style.lua` +4, per [`test-cases.md`](test-cases.md). The four skips are declared
  skips, not passes.
- **Complexity:** NLOC 137639 -> 137912, functions 19403 -> 19429. Avg CCN, Avg NLOC and Avg tokens
  stay at 2.2, 6.9 and 67.1. Max CCN is still 15, with 0 warnings; `Kit.run` reached 16 during the
  work and its option check moved to a helper.
- **Band:** still 15 files. `tests/test_feed_style.lua` grows 1213 -> 1294 within the band (a suite,
  case count rather than tangle; its seam is unchanged). `LibKa0s/FeedRow.lua` is held at 998 lines,
  under the band, by condensing its older minor notes.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fifteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fifteen as the previous run, each disposition carried. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-07, by hand
- **Files reviewed:** none needed. No Sim file moved, and neither did `Widgets.lua`. Feed's
  `PreviewRow` draws its glow through the same FeedRow paint, so it takes a host's new thickness
  and peak with no change of its own.
- **Commits since the previous release touching them:** 0.

## Actions

1. Tag `v1.128.0` on the record commit and merge `feat/2026-12-07-lh-suite-hook` to `master`, under
   the owner's go-ahead of 2026-12-07.
2. Ka0s Loot History vendors this build from the tag (`libs/LibKa0s/`, and `tests/_kit/` at revision 71).
3. The other consumers re-vendor at the owner's later re-vendor pass (LibKa0s#126).
