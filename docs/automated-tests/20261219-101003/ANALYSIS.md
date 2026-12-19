# Analysis — 20261219-101003

- **Addon:** LibKa0s 1.136.0 (release run, `--release 1.136.0`; `addonVersion` reads 1.136.0 because
  the local tag `v1.136.0` is the nearest `git describe` finds; `release` is the version this run is
  for)
- **Verdict:** green
- **Commit:** `b9ec5b07` (`feat/2026-12-18-npc-search`), clean: v1.136.0 re-cut with `NS-FIX-11` of
  Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/` (LibKa0s#151: `ItemVendors`, an item's vendors
  alone, so Item Search's drop badges stop building and sorting every drop row to read the vendors).
  The record (this bundle, its `RESULTS.md` row, and the changelog's release-gate lines) follows as
  one commit; the run's lead moves the local tag to it.
- **Previous run:** [`20261219-005258`](../20261219-005258/) (at `b496e2ac`), the `NS-FIX-7` re-run.
  Its record stays frozen: v1.136.0 was never pushed, so this run replaces it as the release's record
  rather than recording a new release.

## Headline

Green on the three suites that ran, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.136.0`, `git.dirty` is `false`, lint, tests and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **Perf was not
measured**: this repository ships no `tests/perf.lua`, so v1.136.0 was verified across **three**
suites, not four.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261219-005258 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 511 files | [`lint.txt`](lint.txt) | No |
| tests | pass | 6518 passed, 4 skipped, 0 failed, 6522 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6518 -> 6522 total |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 149263 |
| Functions | 21164 |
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

**Perf** is the standing skip, and the change is a cost fix, so what it saves is stated here from
LibKa0s#151's offline measurement, not from this run. Over creature 7444's 577 drops, a cold Item
Search `IS.BadgeFacts` took 308.1 ms, of which `ItemSources` was 302.9 ms (98%): 365,655 source rows
built and sorted for 577 items, 2 of which have a vendor. `ItemVendors` reads `vend`, `vendx` and
`vp` only (a test proves zero reads of `drop`, `odrop`, `idrop` and `world`), so a badge pays one
`vend` row read per item and the vendor entries of the few items that have vendors. The in-game
figure is the owner's smoke after Item Search adopts it, not this run's.

**Complexity:** `lib.ItemVendors` reads CCN 6 and `vendorsFor`, unchanged, 7
([`complexity.txt`](complexity.txt)).

## What moved

Against the previous run (`20261219-005258`):

- **Payload:** `ForeverDB.lua` gains `ItemVendors(itemID)`, a new `{ vendors, vendorInfo, origin }`
  or nil, still at minor 7 (unshipped; `NS-FIX-5`'s `QuestsSourcingItem` set the precedent). The 7.1
  document and member manifest carry it. No minor moves, no major is new and no `NEEDS_*` floor
  rises. Verdict 4.1.1.1.1.1.1.1.2.3.3 unchanged.
- **Kit:** revision 77, unchanged (the fixture's rows already carry what the cases read).
- **Tests:** 6514 -> 6518 passed, 6518 -> 6522 total, per [`test-cases.md`](test-cases.md): four
  `ItemVendors` cases in `test_foreverdb_lookups.lua` (the same answer as `ItemSources`' vendor half,
  base and Full; `origin` both ways; nil for drops but no vendor, bad ids and every unavailable
  preset; fresh tables; zero reads of the drop tables); `test_foreverdb.lua` re-pins the member list
  in its existing case. The four skips are declared skips, not passes. The suite also ran green under
  `KA0S_KIT_CLIENT=forever` (6518 passed, 0 failed) before this run.
- **Lint:** 511 files, still 0/0.
- **Complexity:** NLOC 149176 -> 149263, functions 21149 -> 21164; averages unchanged; max CCN 15
  with 0 warnings.
- **Band:** fourteen files, unchanged in membership. `LibKa0s/ForeverDB.lua` 1217 -> 1237, under its
  re-ruled 1300-line re-check, and the member is minor 7's, so neither half of the trigger fired; its
  disposition in [`../RESULTS.md`](../RESULTS.md) gains one dated sentence saying so.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the fourteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried from the previous run; `ForeverDB.lua`'s gains the `NS-FIX-11` re-read (no trigger fired), the rest untouched. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-19, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`,
  `Widgets.lua` (`W.TestStrip`), `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous release touching them:** 0
- **Note:** the re-cut moved `ForeverDB.lua`, `VerdictScore.lua` and `VerdictGear.lua` and added
  `ForeverDBCreatures.lua`; none of step 5's minors moved, and no host's scenarios or test-mode
  strips are affected.

## Actions

1. Move the local tag `v1.136.0` to the record commit (the run's lead); push it and merge
   `feat/2026-12-18-npc-search` to `master` on the owner's go-ahead.
2. Re-vendor this v1.136.0 into Ka0s Item Search and adopt `ItemVendors` in `IS.BadgeFacts`
   (LibKa0s#151's adoption, the same run). A host stub that answers `Kit.assertSurfaceParity` adds
   the member.
3. Smoke in game on WoW Forever with `/is debug on`: open the window over creature 7444 (or 7458)
   and read the `badges in view` line's `facts` figure against the 11-32 ms of the 2026-12-19 log.
   That row belongs to the bundle's smoke sheet, not to this repo.
