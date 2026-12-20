# Analysis — 20261220-113806

- **Addon:** LibKa0s 1.137.0 (release run, `--release 1.137.0`; `addonVersion` reads 1.137.0 because
  the local tag `v1.137.0`, last moved to `5b84770d`, is the nearest `git describe` finds; it moves to
  this record's commit afterwards)
- **Verdict:** green
- **Commit:** `3f158f6d` (`feat/2026-12-19-perf-loads-windows`), clean: v1.137.0 with `PL-LK-R2`, the
  fixes for an independent review of the M2b library round (`3503778e..5b84770d`).
- **Previous run:** [`20261220-053750`](../20261220-053750/) (at `49776973`), v1.137.0's third record.
  It stays frozen with `20261219-222452` and `20261219-232740`; this run supersedes them as the
  release's record, and the tag moves here.

## Headline

Green on **all four suites**, and the release gate holds off [`manifest.json`](manifest.json):
`release` is `1.137.0`, `git.dirty` is `false`, lint, tests, perf and complexity are `pass`,
`complexity.warnings` is 0, max CCN is 15, and no file is blind or crashed. **30 of 30 frame-budget
checks within budget** (`perf.budgets` 30 checked, 0 over): one more check than the previous record,
`skin.repaintAgain`.

**A run before this one was discarded, not committed.** The first `--release 1.137.0` run on the same
commit (`20261220-113000`) read `amber`: every suite passed but the non-gating perf suite, where
`iconBrowser.gameTab` took 33.647 ms against its 32 ms line (twice the 16 ms transition budget). No
line the Game tab runs moved in `PL-LK-R2`, and its bytes were identical (7,517,228). Re-measured on
this machine right after, three runs each: 27.2, 33.4 and 28.6 ms at `3f158f6d`, and 24.3, 30.3 and
30.9 ms on a scratch worktree of the previous record's commit `5b84770d`. The machine ran some 25%
slower than at the previous record (`skin.repaintAll` 22-29 ms against 19.9 ms there), so the check
sat on its line either way. The uncommitted bundle was removed, the tree was clean again, and this
run was taken. The Game tab stays the in-game capture's first candidate (Actions).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261220-053750 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 540 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 6751 passed, 4 skipped, 0 failed, 6755 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 6749 -> 6755 total |
| perf | pass | 10 scenarios, 30 budget checks, 0 over | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | budgets 29 -> 30 checked |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC and functions |

| Metric | Value |
|---|---|
| Total NLOC | 156161 |
| Functions | 22254 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 16 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code (`tests/fixture_fdb_large.lua`, 268000 index rows); no row is
ForeverDB's.

| Scenario | iters | ms/iter | rows/iter | bytes/iter | steps/iter | maxstep_ms |
|---|---|---|---|---|---|---|
| `prepareIndexes` | 3 | 218.613 | 268000 | 26192480 | 1.0 | 191.973 |
| `index.drops` | 1 | 114.339 | 185000 | 7638824 | 1.0 | 114.339 |
| `index.skins` | 1 | 6.861 | 12000 | 1596968 | 1.0 | 6.861 |
| `index.vendors` | 1 | 14.462 | 18000 | 4630808 | 1.0 | 14.462 |
| `index.quests` | 1 | 44.229 | 24000 | 7897648 | 1.0 | 44.229 |
| `index.npcNames` | 1 | 17.212 | 20000 | 2533280 | 1.0 | 17.212 |
| `index.questTitles` | 1 | 8.053 | 9000 | 1200848 | 1.0 | 8.053 |
| `prepareIndexesStep` | 3 | 274.379 | 268000 | 25710896 | 46.3 | 6.832 |
| `verdict.judgeGear` | 200 | 0.377 | 1 | 7781.9 | 2.6 | 0.729 |
| `verdict.judgeGear.noTree` | 200 | 1.037 | 1 | 8840.1 | 7.6 | 1.672 |

- **The index builds and the stepped build.** No line of them moved since the previous record; the
  rows and bytes are the same, and the times are this slower machine's (`index.drops` 114.3 ms against
  86.7 ms there). The stepped build's largest step read 6.832 ms, under the suite's 10 ms fail line
  and still over the owner's 5 ms a step, as recorded at the previous record.
- **The verdict judge** (LibKa0s#152): unchanged code, Pawn calls per judged item 2.6 / 7.6, worn
  calls after the first 0.531 under the 0.75 ceiling.
- **The frame-budget checks** (owner budgets: open 50 ms, transition and repaint 16 ms, frame 16 ms,
  step 5 ms; the kit judges ms against twice the budget, the other figures strictly). All 30 within:
  - **The skin surface moved with `PL-LK-R2`.** A hidden recorded frame's watcher is now one child
    frame, made the first time a repaint passes it over. `skin.repaintShown` (the first change after
    the bench is built) still makes exactly 75 primitive calls and now 2,032,140 bytes against
    452,172: the 297 watchers, on the mock's paint recorder some 5.3 KB a frame, which the client's
    bare frame is not. Its ceiling was re-baselined to 2,240,000 in `tests/perf.lua`. The new
    `skin.repaintAgain` (a second change over the same bench, no watcher made) holds the steady state:
    75 calls, 224,564 bytes, 6.363 ms. `skin.showPending` fires the watchers and reads as before,
    27 calls and 176,260 bytes. `skin.repaintAll` 22.924 ms is the old behavior kept as the comparison.
  - `iconBrowser.gameTab` (transition) 22.705 ms against 32 in this run, 33.6 ms in the discarded one
    (see the Headline): over the 16 ms budget itself on this machine. Still the first candidate for
    the in-game capture.
  - `fdbSearch.*` 4.0 to 8.7 ms with exactly 50 rows and the same scan counts as the previous record:
    the refill `PL-LK-R2` added runs only when a kept hit's row is gone, which the bench's data never
    does.
  - The three step checks sit at or a few hundredths over 5 ms (`searchWarm` 5.131, `fontPreload`
    5.074, `skinPicker.warm` 5.049), under the 10 ms fail line; `debuglog.reportFill` 3.209 ms a step.
  - `virtualList.*` under 0.7 ms with 20 rows bound: the per-bind pcall `PL-LK-R2` added moves no
    count and no ceiling.

## What moved

Against the previous run (`20261220-053750`):

- **Payload** (`PL-LK-R2`, one commit, `3f158f6d`; v1.137.0 is unreleased, so no minor moves and no
  key changes): `Skin.lua` 20 (the deferred paint's watcher is a library-owned child frame, not a
  `HookScript("OnShow")` a host's `SetScript` dropped), `ForeverDB.lua` 8 and `ForeverDBCreatures.lua`
  2 (the top-K name searches refill when a kept hit's row is gone, through the shell's private
  `fillRows`), `WidgetsSearchBox.lua` 1 (`OnEditFocusLost` applies a pending typed change),
  `OptionsSkinPickerQueue.lua` 4 (the face list kept while LibSharedMedia's registrations are
  watched), `DebugLog.lua` 26 and `DebugLogDiagnostics.lua` 18 (the new string `REPORT_QUEUED` for a
  stepped report's chat line) and `WidgetsVirtualList.lua` 1 (each `bind` under pcall). No public
  member is added beside `lib.STRINGS.REPORT_QUEUED`; the API member manifests regenerate with no
  difference. The kit is unchanged at revision 78.
- **Tests:** 6745 -> 6751 passed, 6749 -> 6755 total: six new cases, each red first (the host
  `SetScript` and watcher cases in `tests/test_skin_repaint_shown.lua`, the refill, the focus-loss
  flush, the kept face list, the raising bind), and `REPORT_QUEUED` in the stepped-report case. The
  four skips are the declared ones, unchanged. The suite also ran green under
  `KA0S_KIT_CLIENT=forever` (6751 passed, 0 failed) on the same tree, before the run.
- **Lint:** 540 files, 0/0, unchanged.
- **Complexity:** NLOC 156001 -> 156161, functions 22228 -> 22254, max CCN 15, 0 warnings.
- **Band:** sixteen files, unchanged membership. `LibKa0s/ForeverDB.lua` 1354 -> 1369 (under its 1400
  trigger, no public member), `LibKa0s/ForeverDBCreatures.lua` 1030 -> 1025, `tests/perf.lua`
  1094 -> 1109 (no new surface, under 1200) and `LibKa0s/Skin.lua` 1199 -> 1199 (the watcher written
  in the hook's lines, one under its 1200 trigger) are re-read and no trigger fired. All
  dispositions are in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the sixteen files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried from the previous run; `ForeverDB.lua`, `ForeverDBCreatures.lua`, `Skin.lua` and `tests/perf.lua` re-read by `PL-LK-R2`. |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-20, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: `grep -l 'TestStrip' LibKa0s/*.lua` (Widgets,
  WidgetsHeader, WidgetsDragPlace, WaypointArrow, FeedInput, SkinPaintExtras), `Sim.lua`,
  `SimTimeline.lua`, `SimPanel.lua`, `tests/fixture_sim_panel.lua`, `tests/test_sim_*.lua`,
  `tests/test_widgets_teststrip*.lua`
- **Commits since the previous record touching them:** none (`git diff 5b84770d..HEAD` over those
  files is empty)
- **Note:** the earlier answer stands; no host's scenarios or test-mode strips are affected.

## Actions

1. Push `feat/2026-12-19-perf-loads-windows` and the local tag `v1.137.0` (moved to this record's
   commit), and merge to `master`, on the owner's go-ahead only.
2. Re-vendor v1.137.0 into every consumer: as the earlier records' actions, plus `PL-LK-R2`'s owed
   items (`docs/releasing.md` step 8): a suite reading a hidden frame's paint after a skin change fires
   its watcher (`Skin.__showWatch[frame]`) or calls `Skin:PaintPending`; a host measuring text in a
   frame's own `OnShow` calls `Skin:PaintPending(owner, frame)` first; a suite pinning a long stepped
   report's chat line expects `REPORT_QUEUED`; the search box's default debounce is a contract change
   under an unchanged signature, re-checked per host in the rollout.
3. The Game tab's 22-34 ms transition on this machine is the in-game perf capture's first candidate.
4. LibKa0s#152 stays open until the owner's in-game check of the badge cost.
5. In-game smoke on both clients belongs to the bundle's smoke sheet, not to this repo; the
   watcher's firing on a parent's show and the search box's flush on Escape are the client facts this
   round leans on.
