# Analysis — 20261204-001714

- **Addon:** LibKa0s 1.124.1 (release run, `--release 1.125.0`; `addonVersion` reads 1.124.1 because
  the tag `v1.124.1` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `4fe611db` (`feat/2026-12-03-lh-toast-feedback-43`), clean: the v1.125.0 release, all but
  its own record: Ka0s Loot History #43's library work (`d0c83c74` through `8e84fb87`), the
  version-pointer commit (`b8773042`) and the CCN split (`4fe611db`). The record (this bundle, its
  `RESULTS.md` row and the changelog's release-gate lines) follows as one commit, which the tag names.
- **Previous run:** [`20261201-093231`](../20261201-093231/) (at `9c29036d`, v1.124.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.125.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15. **Perf was not measured**: this
repository ships no `tests/perf.lua`, so v1.125.0 was verified across **three** suites, not four.

One file is new to the `layout-§1` band, `tests/test_feed_style.lua` (1213), a suite, ruled on notice in
`CLAUDE.md`'s band census. An earlier release run at `b8773042` warned on two #43 functions above CCN 15
(`paintIconEdge` 21 in `LibKa0s/FeedRow.lua`, `titleRects` 20 in `LibKa0s/FeedPreview.lua`); its bundle
was not committed, the two were split in `4fe611db` with no behavior change, and this run re-measured
the tree: 0 warnings.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261201-093231 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 451 files | [`lint.txt`](lint.txt) | 450 -> 451 files |
| tests | pass | 5951 passed, 4 skipped, 0 failed, 5955 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5931 -> 5951 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +504, functions +50; Avg tokens 62.8 -> 62.9 |

| Metric | Value |
|---|---|
| Total NLOC | 136181 |
| Functions | 19304 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 62.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 15 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` outside the runner, at `b8773042` (before the
CCN split) and, by the split's author, at `4fe611db`: 5951 passed, 0 failed, 4 skipped, 5955 total each time.

## What moved

The previous bundle is v1.124.0's: v1.124.1 was tagged without a release bundle, so every delta below
spans two releases, v1.124.1 and v1.125.0.

- **Payload:** `LibKa0s-Feed-1.0` key 3.5.4.1.2.1 -> 4.7.6.3.3.3. v1.124.1 moved every Feed file one
  minor (the secret-first `finite` readers), with WidgetsDragPlace 2 and Callout 7. v1.125.0 moves
  FeedModel 6 -> 7, FeedRow 5 -> 6, FeedRowFit 2 -> 3 and FeedPreview 2 -> 3: `layout.countEdge` (F45),
  `style.iconZoom`, `iconAlpha` and the icon's own edge off the skin (F47), `style.barAlpha` in every
  color mode (F48). No `NEEDS_*` floor rises.
- **Kit:** unchanged at revision 68.
- **Contract changes:** additive. Every new layout and style key defaults to the old look; no member
  is added or removed (`members-4.7.6.3.3.3.json`).
- **Lint:** 450 -> 451 files: `tests/test_secret_first.lua` (v1.124.1).
- **Tests:** 5931 -> 5951 passed, +20: sixteen for #43 (`test_feed_style.lua` 45 -> 59,
  `test_feed_model.lua` 35 -> 36, `test_feed_preview.lua` 12 -> 13) and four for v1.124.1
  (`test_secret_first.lua` 2, `test_widgets_draghandle_anchor.lua` 44 -> 46), per
  [`test-cases.md`](test-cases.md). The four skips are declared skips, not passes.
- **Complexity:** NLOC 135677 -> 136181, functions 19254 -> 19304; Avg tokens 62.8 -> 62.9; Avg CCN and
  Avg NLOC unchanged at 2.2 and 6.9. Max CCN still 15, 0 warnings.
- **Band:** 14 -> 15 files: `tests/test_feed_style.lua` came in at 1213; `LibKa0s/Callout.lua` 1113 ->
  1119 (v1.124.1). `LibKa0s/FeedRow.lua` stays out of the band at 998.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_feed_style.lua` | 1213 | New: on notice, unruled, in `CLAUDE.md`'s band census (seam: the #43 cases, to a suite of their own; trigger: 1300 lines or the next Feed minor's cases). |
| 1000–1500 (on notice) | the other fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same fourteen as the previous run, each disposition carried. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-04, by hand
- **Files reviewed:** none required: no Sim file and not `Widgets.lua` moved. `Feed.PreviewRow`'s
  count rect is a settings-page drawing entry, not a feed preview path; the feed's `Preview` and
  `SetStrip` are untouched.
- **Commits since the previous release touching them:** 0.

## Actions

1. Tag `v1.125.0` on the record commit and merge `feat/2026-12-03-lh-toast-feedback-43` to `master`
   (the owner's go-ahead, "go merge #43").
2. Loot History re-vendors this build from the tag (`libs/LibKa0s/` and `tests/_kit/` at revision 68),
   rolling its `CLAUDE.md` provenance line to `v1.125.0`.
3. The other consumers re-vendor with their own next re-vendor (LibKa0s#126).
