# Analysis — 20261204-092432

- **Addon:** LibKa0s 1.125.0 (release run, `--release 1.126.0`; `addonVersion` reads 1.125.0 because
  the tag `v1.125.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `70593832` (`feat/2026-12-04-lh-feedback-45`), clean: the v1.126.0 release, all but its
  own record: Ka0s Loot History #45's library work (`e4b264bb`, `5358e8ee`), the version-pointer commit
  (`a1c3b21e`) and the lizard-sight fix (`70593832`). The record (this bundle, its `RESULTS.md` row and
  the changelog's release-gate lines) follows as one commit, which the tag names.
- **Previous run:** [`20261204-001714`](../20261204-001714/) (at `4fe611db`, v1.125.0's release record)

## Headline

Green on the three suites that ran, and the release gate's conditions hold off
[`manifest.json`](manifest.json): `release` is `1.126.0`, `git.dirty` is `false`, lint, tests and
complexity are `pass`, `complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed.
**Perf was not measured**: this repository ships no `tests/perf.lua`, so v1.126.0 was verified across
**three** suites, not four.

An earlier release run at `a1c3b21e` (`20261204-091856`) came back amber: no CCN warning, but lizard was
blind in `tests/test_feed.lua`, listing 43 of its 44 functions. It missed the one-line getter inside
the invalid-strata case's table constructor. That bundle was not committed. `70593832` makes the
getter a local function, leaving the case unchanged, and this run re-measured the tree with 0 blind files.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261204-001714 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 451 files | [`lint.txt`](lint.txt) | No (451 files) |
| tests | pass | 5962 passed, 4 skipped, 0 failed, 5966 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5951 -> 5962 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC +156, functions +16; Avg tokens 62.9 -> 63.0 |

| Metric | Value |
|---|---|
| Total NLOC | 136337 |
| Functions | 19320 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 63.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 15 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The suite was also run under `KA0S_KIT_CLIENT=forever` outside the runner, at `70593832`: 5962 passed,
0 failed, 4 skipped, 5966 total.

## What moved

- **Payload:** `LibKa0s-Widgets-1.0` key 31.4.7.18.3.8.8.7.3.2.2 -> 31.4.7.18.3.8.8.7.4.2.2
  (WidgetsHeader 3 -> 4: `btn:SetTint(token)` and `btn:GetTint()`, a header mark's rest tint, F50), and
  `LibKa0s-Feed-1.0` key 4.7.6.3.3.3 -> 5.7.6.3.3.3 (Feed 4 -> 5: `d.strata`, the container's strata,
  falling back to `STRATA` HIGH). No `NEEDS_*` floor rises.
- **Kit:** unchanged at revision 68.
- **Contract changes:** additive. The two members are on a header mark instance and the descriptor
  field is optional. No lib-level member is added or removed (`members-31.4.7.18.3.8.8.7.4.2.2.json`,
  `members-5.7.6.3.3.3.json`).
- **Lint:** unchanged at 451 files.
- **Tests:** 5951 -> 5962 passed, +11: `test_feed.lua` 25 -> 29, `test_feed_input.lua` 22 -> 23 and
  `test_header_buttons_state.lua` 13 -> 19, per [`test-cases.md`](test-cases.md). The four skips are
  declared skips, not passes.
- **Complexity:** NLOC 136181 -> 136337, functions 19304 -> 19320; Avg tokens 62.9 -> 63.0; Avg CCN and
  Avg NLOC unchanged at 2.2 and 6.9. Max CCN still 15, 0 warnings.
- **Band:** unchanged at 15 files. The touched files are all under 1000: `LibKa0s/Feed.lua` 850,
  `LibKa0s/WidgetsHeader.lua` 542, and the three suites 480, 588 and 459.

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
- **Asked:** 2026-12-04, by hand
- **Files reviewed:** none needed. No Sim file moved, and neither did `Widgets.lua`. Feed's preview
  rows (`Preview`, `PreviewRow`) draw in the container or the host's parent, as before.
- **Commits since the previous release touching them:** 0.

## Actions

1. Tag `v1.126.0` on the record commit and merge `feat/2026-12-04-lh-feedback-45` to `master`, on the
   owner's go-ahead ("go").
2. Loot History re-vendors this build from the tag (`libs/LibKa0s/` and `tests/_kit/` at revision 68)
   and rolls its `CLAUDE.md` provenance line to `v1.126.0`.
3. The other consumers re-vendor with their own next re-vendor (LibKa0s#126).
