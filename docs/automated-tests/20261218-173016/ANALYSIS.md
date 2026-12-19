# Analysis — 20261218-173016

- **Addon:** LibKa0s 1.136.0 (release run, `--release 1.136.0`; `addonVersion` reads 1.136.0 because
  the local tag `v1.136.0` is the nearest `git describe` finds; `release` is the version this run is
  for)
- **Verdict:** green
- **Commit:** `e8655982` (`feat/2026-12-18-npc-search`), clean: v1.136.0 re-cut with `NS-FIX-2` of
  Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/` (the creature indexes' stepped build and the
  packed pair indexes, after the owner's smoke of 2026-12-18 found Item Search freezing on the
  window's first open over a creature). The record (this bundle, its `RESULTS.md` row and band
  disposition, and the changelog's release-notes lines) follows as one commit, which the local tag
  is moved to.
- **Previous run:** [`20261218-105958`](../20261218-105958/) (at `290b2484`), the first
  `--release 1.136.0` run. Its record stays frozen: v1.136.0 was never pushed, so this run replaces
  it as the release's record rather than recording a new release.

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.136.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.136.0 was verified across **three**
suites, not four. One earlier `--release 1.136.0` attempt at `f3b977a6` was discarded unrecorded:
its complexity suite read `lib.PrepareIndexesStep` at CCN 19, which `e8655982` split into
`newSlice` and `runStep` (max now 15).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261218-105958 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 510 files | [`lint.txt`](lint.txt) | 509 -> 510 files |
| tests | pass | 6499 passed, 4 skipped, 0 failed, 6503 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6489 -> 6503 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 148860 |
| Functions | 21102 |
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

**Perf** is the standing skip, and this release is the one whose change is a performance fix, so the
hole is filled by hand and recorded here rather than left implied. Measured offline over the real
ForeverDB v2026.12.14.248 and ForeverDB_Full of the same build, from a scratch script in no repo
(Lua 5.1, `os.clock`; the client folder read-only; no row of the data copied anywhere):

| Build | Before (`0f8475b6`) | After (`e8655982`) |
|---|---|---|
| Six indexes over the base, in one go | 119 ms, +16.5 MB retained | 95 to 104 ms, +8.9 MB |
| `drops` over the base | 71 ms, 14.0 MB | 58 to 62 ms, 4.8 MB |
| Rebuild over ForeverDB_Full, in one go | 783 ms, +98.0 MB retained (one frame) | 606 to 635 ms, +33.3 MB |
| `drops` over Full (1,670,797 pairs) | 774 ms, 111.8 MB | 597 to 625 ms, 37.8 MB |
| Base, stepped at 4 ms | (no stepping) | 26 to 31 calls, 106 to 123 ms in all, largest call 4.6 ms |
| Full rebuild, stepped at 4 ms | (no stepping) | 161 to 173 calls, 645 to 695 ms in all, largest call 4.1 ms |
| Stepped at 2 ms (base / Full) | (no stepping) | 53 / 341 calls, largest 3.3 ms (the item -> quests index's own step) |

The answers of fourteen creatures (drops, skins, stock, quests), base and Full, were identical byte
for byte before and after, in one go and stepped. `LibKa0s#147` (the library's own offline perf
scenario for the index builds) stays open; this table is a hand measurement, not that scenario.

## What moved

Against the previous run (`20261218-105958`, the first v1.136.0 record):

- **Payload:** `ForeverDBCreatures.lua`, still minor 1: `PrepareIndexesStep(budgetMs)` (the fifteenth
  member), the opt-in under which no lookup builds, `IndexStatus()`'s `current`, `pending`, `steps`
  and second value, and the packed `drops` and `skins` entries. `ForeverDB.lua`, still minor 7: the
  private kit's `availableNow` and `CHANCE_SCALE`. Neither minor moves because neither shipped; key
  ForeverDB 7.1 unchanged. No major is new and no `NEEDS_*` floor rises.
- **Kit:** revision 77, unchanged.
- **Tests:** 6485 -> 6499 passed, 6489 -> 6503 total, per [`test-cases.md`](test-cases.md): the new
  suite `test_foreverdb_creatures_step.lua` (13 cases); the other movement since the previous run's
  sha is `NS-REV`'s vendor-stack case. The four skips are declared skips, not passes. The suite also
  ran green under `KA0S_KIT_CLIENT=forever` (6499 passed) before this run, and the seed tool's
  cases (64) passed.
- **Lint:** 509 -> 510 files (the new suite); still 0/0.
- **Complexity:** NLOC 148422 -> 148860, functions 21045 -> 21102; averages unchanged; max CCN 15
  with 0 warnings.
- **Band:** fourteen files, unchanged in membership. `LibKa0s/ForeverDB.lua` moved 1170 -> 1185,
  under its 1200-line trigger, with no public member, so its trigger has not fired; its disposition
  in [`../RESULTS.md`](../RESULTS.md) records the move. `ForeverDBCreatures.lua` moved 773 -> 977,
  outside the band. No other trigger fired.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/ForeverDB.lua` | 1185 | Accepted 2026-12-08 in `../RESULTS.md`; 1170 -> 1185 at the unreleased minor 7 with no public member, under the 1200-line trigger. |
| 1000–1500 (on notice) | the other thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them fired in this release. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-18, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 0
- **Note:** the re-cut moved only `ForeverDB.lua` and `ForeverDBCreatures.lua`; none of step 5's
  minors moved, and no host's scenarios or test-mode strips are affected.

## Actions

1. Move the local tag `v1.136.0` to the record commit (done locally); push it and merge
   `feat/2026-12-18-npc-search` to `master` on the owner's go-ahead.
2. Re-vendor this v1.136.0 into Ka0s Item Search, and have it step the builds
   (`PrepareIndexesStep` once a frame after its first lookup loaded ForeverDB and again after
   `LoadFull()`), replacing its next-frame `PrepareIndexes()`. Until it does, Item Search still
   builds in one frame: smaller (the packed entries) but not spread out.
3. Smoke in game on WoW Forever: the Item Search window's first open over a creature and the first
   tooltip after a `/reload`, with the frame rate watched; `IndexStatus()` in Item Search's
   diagnostics. Those rows belong to the bundle's smoke sheet, not to this repo.
