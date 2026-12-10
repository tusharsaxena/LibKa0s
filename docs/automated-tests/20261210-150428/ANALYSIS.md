# Analysis — 20261210-150428

- **Addon:** LibKa0s 1.130.1 (release run, `--release 1.131.0`; `addonVersion` reads 1.130.1 because
  the tag `v1.130.1` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `034cfdcb` (`feat/2026-12-10-perf-findings`), clean: the v1.131.0 release (the library
  half of the 2026-12-10 perf findings remediation, with the owner's first-run defaults ruling), all
  but its own record. The record (this bundle, its `RESULTS.md` row and the changelog's release-notes
  line) follows as one commit, which the tag names.
- **Previous run:** [`20261210-011810`](../20261210-011810/) (at `8fbfb952`, the v1.130.1 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.131.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.131.0 was verified across **three**
suites, not four. Two of this release's changes are to the Perf major itself (the report's empty
bucket table) and to how TooltipBlock feeds it; both are proven by suite cases over a real Perf
capture, not by an offline scenario, which this repository does not carry.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-011810 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 492 files | [`lint.txt`](lint.txt) | 491 -> 492 files |
| tests | pass | 6301 passed, 4 skipped, 0 failed, 6305 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6283 -> 6305 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions only |

| Metric | Value |
|---|---|
| Total NLOC | 143744 |
| Functions | 20328 |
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

Against the previous run (`20261210-011810`, v1.130.1, also the previous release run):

- **Payload:** four files move one minor each, and no file is added, no major is new and no
  `NEEDS_*` floor rises. `Perf.lua` 17 -> 18 (`P.FormatReport` prints `(no bucket fired)` under an
  empty bucket table), `TooltipBlock.lua` 2 -> 3 (`block:Guard` passes `perf.Note` a parent, the new
  optional `spec.perfParent` or `false`), `OptionsSkinPicker.lua` 12 -> 13 and
  `OptionsSkinPickerQueue.lua` 2 -> 3 (a player's close of the skin picker settles a store holding no
  skin on `Skin:DefaultSkin()`, parked until combat ends when closed in combat). Keys: Perf
  18.1.1.14, TooltipBlock 3, Options 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2.
- **Kit:** unchanged at revision 74.
- **Tests:** 6279 -> 6301 passed, 6283 -> 6305 total, per [`test-cases.md`](test-cases.md): two
  `test_perf_core.lua` cases, five `test_tooltip_block.lua` cases and fifteen in the new
  `test_options_skin_picker_default.lua` (two of them the independent review's combat cases). The
  four skips are declared skips, not passes.
- **Lint:** 491 -> 492 files, the new suite file; still 0/0.
- **Complexity:** NLOC 143489 -> 143744, functions 20289 -> 20328 (the new cases and the settle
  helpers); Avg CCN 2.2, Avg NLOC 6.9 and Avg tokens 66.7 unchanged; max CCN 15 with 0 warnings.
- **Band:** unchanged, the same twelve files. `OptionsSkinPicker.lua` stands at 1399 lines, one under
  the 1400-line trigger its `RESULTS.md` disposition names, and `Perf.lua` at 999, one under its
  1000-line `CLAUDE.md` trigger: the next change to either must peel or re-rule it.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twelve files [`../RESULTS.md`](../RESULTS.md) lists | see there | The same twelve as the previous run, each disposition carried; `OptionsSkinPicker.lua` one line under its trigger. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-10, by hand
- **Reason:** `git log v1.130.1.. -- LibKa0s/` names commits to `Perf.lua`, `TooltipBlock.lua`,
  `OptionsSkinPicker.lua` and `OptionsSkinPickerQueue.lua` only. `Sim.lua`, `SimTimeline.lua`,
  `SimPanel.lua` and `Widgets.lua` (`W.TestStrip`) are unchanged, and no host's scenarios or
  test-mode strips read what moved.

## Actions

1. Tag `v1.131.0` on the record commit (done locally); push it and merge
   `feat/2026-12-10-perf-findings` to `master` on the owner's go-ahead.
2. `docs/releasing.md` step 8: re-vendor v1.131.0 into the consumers. Item Search, Loot History and
   Trade Craft read their tooltip bucket as observed at top level in their next capture; check Loot
   History's Forever scan path does not fire `Guard` inside one of its own buckets.
3. The preset half of the owner's first-run ruling (a preset picker closed with no choice applies
   the simplest preset) is each host's: AuraMaster, RangeMaster and Loot History.
