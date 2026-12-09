# Analysis — 20261209-160439

- **Addon:** LibKa0s 1.129.0 (release run, `--release 1.130.0`; `addonVersion` reads 1.129.0 because
  the tag `v1.129.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `0b002608` (`feat/2026-12-09-addon-polish`), clean: the v1.130.0 release (the
  2026-12-09 addon polish, its LG work list), all but its own record. The record (this bundle, its
  `RESULTS.md` row and the changelog's two release lines) follows as one commit, which the tag names.
- **Previous run:** [`20261209-155446`](../20261209-155446/) (at `f8d0114a`, this release's first run,
  which did not meet the gate); previous release run [`20261208-174215`](../20261208-174215/) (at
  `06292add`, v1.129.0)

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.130.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. The previous run read
three functions above CCN 15; `0b002608` split them, with no behavior change, and this run is the one
the tag is cut from. **Perf was not measured**: this repository ships no `tests/perf.lua`, so v1.130.0
was verified across **three** suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-155446 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 491 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 6276 passed, 4 skipped, 0 failed, 6280 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | No |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | warnings 3 -> 0, max CCN 17 -> 15 |

| Metric | Value |
|---|---|
| Total NLOC | 143433 |
| Functions | 20284 |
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

Against the previous run (`20261209-155446`, same release):

- **Complexity:** NLOC 143425 -> 143433, functions 20281 -> 20284 (the three helpers the split added:
  `runBuilder`, `decorate`, `stripOpts`); warnings 3 -> 0, max CCN 17 -> 15. Avg CCN 2.2, Avg NLOC 6.9
  and Avg tokens 66.7 unchanged.
- **Lint, tests, band:** unchanged (491 files, 6280 cases, 12 band files; `LibKa0s/WaypointArrow.lua`
  1307 -> 1311, under its 1350-line re-check trigger).

Against the previous release run (`20261208-174215`, v1.129.0):

- **Payload:** the v1.130.0 `CHANGELOG.md` block lists every key: Options
  41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2, Sim 8.3.13.6, Callout 8.1.1.7, WaypointArrow
  4.3. No new major, no new payload file, no `NEEDS_*` floor rises.
- **Kit:** revision 72 -> 73; `tests/_kit/` re-synced.
- **Lint:** 483 -> 491 files.
- **Tests:** 6187 -> 6276 passed, 6191 -> 6280 total, per [`test-cases.md`](test-cases.md). The four
  skips are declared skips, not passes.
- **Complexity:** NLOC 142089 -> 143433, functions 20072 -> 20284; Avg CCN 2.2 and Avg NLOC 6.9
  unchanged, Avg tokens 66.8 -> 66.7; max CCN 15 with 0 warnings, as at v1.129.0.
- **Band:** 12 files, the same twelve.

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
- **Asked:** 2026-12-09, by hand
- **Files reviewed:** `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` (one new,
  `test_sim_doc_contract.lua`; `test_sim_panel_close.lua` gains ten cases; `test_sim_sample.lua` and
  `test_sim_seam.lua` re-pinned to Sim 8), `tests/test_widgets_teststrip.lua`,
  `docs/api/Sim/version-8.3.13.6-docs.md` and the corrected `docs/api/Sim/version-7.3.12.5-docs.md`.
- **Commits since the previous release touching them:** `b3437fda` (`LG-01`, the Sim document's host
  contract, two `SimTimeline.lua` comments, no minor) and `a1514d5e` (`LG-02`, Sim 8, SimPanel 13 and
  SimPanelRender 6, `panel.close = "session"`): two. `git log v1.129.0.. -- LibKa0s/Widgets.lua`
  names none, so `W.TestStrip` is unchanged; its two new callers this release, WaypointArrow's
  `sampleStrip` (`LG-11`) and nothing in Callout (whose tag draws on the call-out's own frame,
  `LG-10`), are opt-in.
- **Note:** `close = "session"` is opt-in, so a scenario is unchanged unless its host adopts. Hosts
  for step 8: KickCD (adopts `close = "session"`), BankLedger and RangeMaster (MAY switch from
  `close = false`); for the `LG-01` contract re-read, LootHistory, BankLedger, KickCD, DropWatcher,
  RangeMaster, Skill Master and AbsorbTracker.

## Actions

1. Merge `feat/2026-12-09-addon-polish` to `master` and tag `v1.130.0` on the record commit, under
   the owner's pre-authorization for this run.
2. `docs/releasing.md` step 8 (re-vendor every consumer) is this run's P4 follow-up, not this run:
   every Ka0s addon re-vendors v1.130.0 there, each adopter named in the block's *What a consumer
   owes* lines.
