# Analysis — 20261218-232151

- **Addon:** LibKa0s 1.136.0 (release run, `--release 1.136.0`; `addonVersion` reads 1.136.0 because
  the local tag `v1.136.0` is the nearest `git describe` finds; `release` is the version this run is
  for)
- **Verdict:** green
- **Commit:** `0c238291` (`feat/2026-12-18-npc-search`), clean: v1.136.0 re-cut with `NS-FIX-5` of
  Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/` (`QuestsSourcingItem`, the quests whose `qx`
  source item, position 18, is the item, after the owner's smoke of 2026-12-18 found a carried quest
  item reading "Quest item (quest unknown)" in Item Search). The record (this bundle, its
  `RESULTS.md` row, and the changelog's release-gate lines) follows as one commit, which the local
  tag is moved to.
- **Previous run:** [`20261218-173016`](../20261218-173016/) (at `e8655982`), the `NS-FIX-2` re-run.
  Its record stays frozen: v1.136.0 was never pushed, so this run replaces it as the release's record
  rather than recording a new release.

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.136.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.136.0 was verified across **three**
suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261218-173016 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 510 files | [`lint.txt`](lint.txt) | No (510 files) |
| tests | pass | 6504 passed, 4 skipped, 0 failed, 6508 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6503 -> 6508 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 148951 |
| Functions | 21118 |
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

**Perf** is the standing skip. The change adds work to one index build, so that build was measured
by hand, offline over the real ForeverDB v2026.12.14.248, from a scratch script in no repo (Lua 5.1,
`os.clock`, seven builds a run, median; the client folder read-only; no row of the data copied
anywhere). The item -> quests index (`questIndexFor`, which `PrepareIndexesStep` gives a step of its
own) now also files `qx` position 18:

| Build | Before (`7f940a2a`) | After (`0c238291`) |
|---|---|---|
| Item -> quests index, medians of three runs | 3.4 / 4.1 / 3.6 ms | 5.0 / 4.4 / 5.4 ms |
| Heap kept by the index | 417 KB | 588 KB |
| Items indexed | 2820 (objectives) | 2820 (objectives) + 1112 (source items) |

**Complexity:** `questIndexFor` reads CCN 15 in [`complexity.txt`](complexity.txt), at the limit and
not above it: guarding (`id(questID) and type(r) == "table"`, `type(list) == "table" and list or {}`)
and three sort loops, not tangle. The new `fileQuest` reads 4 and `questRows` 12.

## What moved

Against the previous run (`20261218-173016`):

- **Payload:** `ForeverDB.lua`, still minor 7: the public member `QuestsSourcingItem`, the
  `bySource` half of the item -> quests index, the shared row builder `questRows`, and `preQuests`
  reading `qx` positions 3 and 4 each by number (a position 4 without a position 3 used to answer no
  prequests). The minor does not move because it never shipped; key ForeverDB 7.1 unchanged. No
  major is new and no `NEEDS_*` floor rises. The member manifest `members-7.1.json` gains the member.
- **Kit:** revision 77, unchanged (the suite adds its own invented position-18 entries).
- **Tests:** 6499 -> 6504 passed, 6503 -> 6508 total, per [`test-cases.md`](test-cases.md): five new
  cases in `test_foreverdb_lookups.lua`. The four skips are declared skips, not passes. The suite
  also ran green under `KA0S_KIT_CLIENT=forever` (6504 passed, 0 failed) after this run.
- **Lint:** 510 files, still 0/0.
- **Complexity:** NLOC 148860 -> 148951, functions 21102 -> 21118; averages unchanged; max CCN 15
  with 0 warnings.
- **Band:** fourteen files, unchanged in membership. `LibKa0s/ForeverDB.lua` moved 1185 -> 1217, which
  fired both halves of its trigger (1200 lines, and a public member at minor 7). The change that fired
  it re-ruled the cell in [`../RESULTS.md`](../RESULTS.md) (commit `0c238291`): accepted, not
  peeled, with a new trigger of 1300 lines or the next minor after 7 that adds a public member. No
  other trigger fired.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `LibKa0s/ForeverDB.lua` | 1217 | Re-ruled 2026-12-18 (`NS-FIX-5`) in `../RESULTS.md`: trigger fired at 1217 lines with a public member; accepted, new trigger 1300 lines or the next ForeverDB minor after 7 with a public member. |
| 1000–1500 (on notice) | the other thirteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; none of them fired in this release. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-18, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 0
- **Note:** the re-cut moved only `ForeverDB.lua`; none of step 5's minors moved, and no host's
  scenarios or test-mode strips are affected.

## Actions

1. Move the local tag `v1.136.0` to the record commit (done locally); push it and merge
   `feat/2026-12-18-npc-search` to `master` on the owner's go-ahead.
2. Re-vendor this v1.136.0 into Ka0s Item Search and read `QuestsSourcingItem` beside
   `QuestsForItem` (its quest rows, quest links and verdict), so a carried quest item names its quest
   and a quest in the log scores it Keep. New here; the bundle's lead owns it.
3. Smoke in game on WoW Forever: hover a carried quest item whose quest is in the log (the owner's
   case, item 11133). That row belongs to the bundle's smoke sheet, not to this repo.
