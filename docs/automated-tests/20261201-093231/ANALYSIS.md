# Analysis — 20261201-093231

- **Addon:** LibKa0s 1.123.0 (release run, `--release 1.124.0`; `addonVersion` reads 1.123.0 because
  the tag `v1.123.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `9c29036d` (`feat/2026-11-30-lh-feedback-2`), clean: the v1.124.0 release, all but its own
  record: Ka0s Loot History's feedback round 2 rebased onto v1.123.0 as one commit (`0885f353`, by the
  owner's ruling F40) and the version-pointer commit. The record (this bundle, its `RESULTS.md` row and the
  changelog's release-gate lines) follows as one commit; the tag is cut on the merge, at the owner's go-ahead.
- **Previous run:** [`20261201-052356`](../20261201-052356/) (at `635f12c4`, v1.123.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.124.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0 and max CCN is 15. **Perf was not measured**: this
repository ships no `tests/perf.lua`, so v1.124.0 was verified across **three** suites, not four.

No file is new to the `layout-§1` band: the two new Feed files are small (`FeedRowFit.lua` 141,
`FeedPreview.lua` 243), `FeedRow.lua` is 949 after its peel, and `OptionsTabs.lua` (1187) was already one
of the fourteen band files, each disposition carried.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261201-052356 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 450 files | [`lint.txt`](lint.txt) | 447 -> 450 files |
| tests | pass | 5931 passed, 4 skipped, 0 failed, 5935 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5898 -> 5931 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +772, functions +81; Avg tokens 62.6 -> 62.8 |

| Metric | Value |
|---|---|
| Total NLOC | 135677 |
| Functions | 19254 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 62.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` on the same tree, outside the runner: 5931
passed, 0 failed, 4 skipped, 5935 total. The seed tools' own cases, `python3 -m pytest -q tools/seeds`,
ran outside the runner too: 51 passed.

## What moved

- **Payload:** `LibKa0s-Feed-1.0` key 2.4.3.2 -> 3.5.4.1.2.1: Feed 2 -> 3 (its file list), FeedModel
  4 -> 5 (exit animations, `motion.exit` / `exitTime`; v1.123.0's unclamped drop kept, and with
  `PlaceFromRect` a drop re-slots to the nearest slot and lands exactly where released on any width,
  the owner's ruling F40), FeedRow 3 -> 4 (the countdown bar's height in UI units snapped to whole
  pixels, F38/F39; the parts-and-fit block peeled out), FeedRowFit 1 and FeedPreview 1 new
  (`Feed.PreviewRow`, F34), FeedInput unchanged at 2. `OptionsTabs` 17 -> 18: `O.PageBanner` holds four
  acts beside its picker (F32). No `NEEDS_*` floor rises.
- **Kit:** unchanged at revision 68.
- **Contract changes:** additive. Every new motion and style key defaults to the old look;
  `PreviewRow` is a new member; a fourth banner act is accepted where three were.
- **Lint:** 447 -> 450 files: the two new Feed files and `tests/test_feed_preview.lua`.
- **Tests:** 5898 -> 5931 passed: the exit, preview, snap, drop-sweep and close cases (`tests/test_feed_model.lua`,
  `test_feed_motion.lua`, `test_feed_style.lua`, `test_feed_preview.lua`, `test_feed_close.lua`,
  `test_options_banner_acts.lua`). The four skips are declared skips, not passes.
- **Complexity:** NLOC 134905 -> 135677, functions 19173 -> 19254; Avg tokens 62.6 -> 62.8; Avg CCN and
  Avg NLOC unchanged at 2.2 and 6.9. Max CCN still 15, 0 warnings.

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
- **Asked:** 2026-12-01, by hand
- **Files reviewed:** none required: no Sim file and not `Widgets.lua` moved. `Feed.PreviewRow` is a
  settings-page drawing entry, not a feed preview path; the feed's `Preview` and `SetStrip` are untouched.
- **Commits since the previous release touching them:** 0.

## Actions

1. Merge `feat/2026-11-30-lh-feedback-2` to `master` and tag `v1.124.0` on the merge (owner's rulings F40
   and the release order).
2. Loot History re-vendors this build from the tag (`libs/LibKa0s/` and `tests/_kit/` at revision 68),
   rolling its `CLAUDE.md` provenance line to `v1.124.0`.
3. The other consumers re-vendor with their own next re-vendor (LibKa0s#126).
