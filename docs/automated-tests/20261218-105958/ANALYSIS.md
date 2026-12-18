# Analysis — 20261218-105958

- **Addon:** LibKa0s 1.135.0 (release run, `--release 1.136.0`; `addonVersion` reads 1.135.0 because
  the tag `v1.135.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green
- **Commit:** `290b2484` (`feat/2026-12-18-npc-search`), clean: the v1.136.0 release (the library
  half of Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/`, NPC Search, ItemSearch#10: the
  ForeverDB creature lookups), all but its own record. The record (this bundle, its `RESULTS.md` row
  and band disposition, and the changelog's release-notes lines) follows as one commit, which the
  tag names.
- **Previous run:** [`20261216-015148`](../20261216-015148/) (at `07386942`, the v1.135.0 release
  run), which is also the previous release run

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.136.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.136.0 was verified across **three**
suites, not four. No release since the previous run went out without a record. This is the first
`--release 1.136.0` run; none was discarded.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261216-015148 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 509 files | [`lint.txt`](lint.txt) | 506 -> 509 files |
| tests | pass | 6485 passed, 4 skipped, 0 failed, 6489 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6447 -> 6489 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 148422 |
| Functions | 21045 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 66.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 14 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Perf** is the standing skip: the repository ships no `tests/perf.lua`, so the run says nothing about
runtime cost. The change adds no per-frame work: the creature lookups run only when a host calls
them, and each reverse index is built once on first use (or at the host's `PrepareIndexes()`), never
in a combat lockdown, with its build time, heap and rows reported by `IndexStatus()`. Those figures
are in-game readings, not part of this run. It is a recorded hole in the gate, not a pass
([`../README.md`](../README.md)).

## What moved

Against the previous run (`20261216-015148`, v1.135.0, also the previous release run):

- **Payload:** one file added, `ForeverDBCreatures.lua` (`CREATURES_MINOR` 1, paired on the
  ForeverDB shell, loaded after `ForeverDB.lua`): `DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`,
  `SearchNPCs`, `SearchQuests`, `Services`, `Rare`, `Money`, `ItemPrice`, `Trains`, `QuestInfo`,
  `PrepareIndexes` and `IndexStatus`. ForeverDB moved to minor 7 (no public member; the private
  `lib.__fdbKit` readers). Key: ForeverDB 7.1. No major is new and no `NEEDS_*` floor rises.
- **Kit:** revision 76 -> 77 (`mock_foreverdb.lua`'s fixture gains invented rows for every table the
  creature lookups read).
- **Tests:** 6443 -> 6485 passed, 6447 -> 6489 total, per [`test-cases.md`](test-cases.md): the new
  suites `test_foreverdb_creatures.lua` (27 cases) and `test_foreverdb_npc_rows.lua` (14), and one
  `test_mock_foreverdb.lua` case for revision 77. The four skips are declared skips, not passes. The
  suite also ran green under `KA0S_KIT_CLIENT=forever` (6485 passed) before this run.
- **Lint:** 506 -> 509 files (the new payload file and the two new suites); still 0/0.
- **Complexity:** NLOC 147186 -> 148422, functions 20874 -> 21045; avg tokens 66.4 -> 66.5, other
  averages unchanged; max CCN 15 with 0 warnings.
- **Band:** fourteen files, unchanged in membership. `LibKa0s/ForeverDB.lua` moved 1133 -> 1170, under
  its 1200-line trigger, and minor 7 adds no public member, so neither half of its trigger fired; its
  disposition in [`../RESULTS.md`](../RESULTS.md) records the move. The new
  `ForeverDBCreatures.lua` is 773 lines, outside the band. No other trigger fired.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/ForeverDB.lua` | 1170 | Accepted 2026-12-08 in `../RESULTS.md`; 1133 -> 1170 at minor 7 with no public member, under the 1200-line trigger. The creature lookups went to a new secondary rather than into this file. |
| 1000–1500 (on notice) | the other thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them fired in this release. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-18, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 0
- **Note:** the release moved only `ForeverDB.lua` and added `ForeverDBCreatures.lua`; none of step
  5's minors moved, and no host's scenarios or test-mode strips are affected. Item Search's own test
  mode for NPC Search is that host's work (`NS-IS-*` of the same bundle).

## Actions

1. Tag `v1.136.0` on the record commit (done locally); push it and merge `feat/2026-12-18-npc-search`
   to `master` on the owner's go-ahead.
2. `docs/releasing.md` step 8: re-vendor v1.136.0 into Ka0s Item Search (`NS-IS-00` of the same
   bundle) and, at their next re-vendor, every other consumer; suites re-pin `ForeverDB` 7 and
   `KIT_VERSION` 77, and a stub of the ForeverDB table adds the fourteen members.
3. Smoke in game on WoW Forever: the creature lookups through Item Search's NPC Search, the first
   index build's cost in `IndexStatus()`, the combat refusal, and the ForeverDB_Full swap. Those rows
   belong to the bundle's smoke sheet, not to this repo.
