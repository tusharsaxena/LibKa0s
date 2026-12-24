# Analysis — 20261224-232914

- **Addon:** LibKa0s 1.142.0 (release run, `--release 1.142.0`; the console header reads 1.141.0
  because `v1.141.0` is the nearest tag `git describe` finds; no `v1.142.0` tag is cut by this run)
- **Verdict:** amber (perf `fail`, non-gating; lint, tests and complexity `pass`)
- **Commit:** `c92eb69c` (`feat/2026-12-24-settings-release`), clean: v1.142.0 (dated 2026-12-24) over
  the library's first settings coverage pass, item `PIL-BLD-LK` of Ka0sAddonsCommonTasks
  `docs/2026-12-24-SETTINGS_RELEASE/` (LibKa0s#164, `docs/settings-coverage/2026-12-24/`).
- **Previous run:** [`20261224-124253`](../20261224-124253/) (at `e26471e9`), v1.141.0's record.

## Headline

Lint, tests and complexity pass off [`manifest.json`](manifest.json): `release` is `1.142.0`,
`git.dirty` is `false`, `complexity.warnings` is 0, max CCN is 15, no file blind or crashed.
**Perf is `fail`: 46 of 55 frame-budget checks within budget, 9 over**, every one of them over on
wall clock alone (7 `over=ms`, 2 `over=steps`, where the step count is set by the per-step
millisecond budget), and every one with its bytes and its exact counts within the ceiling. The run
shared the machine with other bounded runs (the runner waited for one of 7 slots; load average 19 to
24 on 16 cores at the time), and the 9 checks are in surfaces this release does not touch. **This
bundle does not meet `docs/releasing.md` step 7's tag precondition (`perf` must read `pass`).** It is
recorded, not discarded, because a skip or a quiet re-run would hide it; the tag needs a fresh
release run on a quiet machine with perf `pass` (several bundles per version are normal).

**Four keys move, no file new, no major, no floor.** Callout 9 / CalloutSettings 8 (the call-out's
opacity, tag line size and fade-out duration), WaypointArrow 6 / WaypointArrowSettings 4 (the arrow's
opacity), Toast 6 (the toast's opacity and sound channel) and Feed 6 / FeedModel 10 (the feed's
opacity). Keys: Callout **9.1.1.8**, WaypointArrow **6.4.1**, Toast **6**, Feed **6.10.9.3.3.4**.
The living register `docs/fixed-by-design.md` arrives with 45 rows. Kit revision 81, unchanged.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261224-124253 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 578 files | [`lint.txt`](lint.txt) | 574 -> 578 files (four new suites) |
| tests | pass | 7180 passed, 4 skipped, 0 failed, 7184 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7144 -> 7184 total (+40: 16 call-out, 9 arrow, 9 toast, 6 feed) |
| perf | fail (non-gating) | 12 scenarios, 55 budget checks, 9 over (wall clock) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 0 -> 9 over |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC 167799 -> 168318, functions 23914 -> 23979 |

| Metric | Value |
|---|---|
| Total NLOC | 168318 |
| Functions | 23979 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 15 |
| Avg tokens / function | 65.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 20 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

## Perf

One machine's figures, for comparison inside this run only ([`perf.txt`](perf.txt)). The fixtures
are invented data generated in code.

- **The 9 overs:** `iconBrowser.gameTab` (35.1 ms / 32), `iconBrowser.searchWarm` (13 steps / 12),
  `iconBrowser.searchPerKey` (36.5 / 32), `skin.repaintAll` (36.6 / 32), `recipes.rows` (10.7 / 10),
  `recipes.indexOneGo` (40.8 / 32), `recipes.indexStep` (13.7 / 10), `export.textStep` (12.6 / 10)
  and `reorderPool.stepRest` (steps over). None of IconBrowser, Skin, Recipes, Export or
  WidgetsReorderPool moved a minor in this release, and each check's bytes and exact counts
  (searches, primitives, rows) equal or stay within v1.141.0's record, which passed 55 of 55.
- **The machine was slow, not the code.** The untouched offline scenarios moved the same way:
  `prepareIndexes` 536.745 ms (324.772 at v1.141.0), `index.itemNames` 53.904 (43.522). The same
  scenarios over with this release's code stashed, in a run taken earlier the same evening (9 over),
  confirm the overs do not follow the change.
- **What this release can reach:** `feed.previewRepaint` is ok (0.307 ms / 32, bytes 5776 / 6400,
  as before); the feed's opacity is read where the container anchors, never per tick, and
  `tests/test_feed_alloc.lua` still proves 100 ticks allocate nothing. No scenario draws the call-out,
  the arrow or a toast; their new reads are on a show or an apply, not a hot path.

## What moved

- `LibKa0s/Callout.lua` 8 -> 9, `LibKa0s/CalloutSettings.lua` 7 -> 8: settings `alpha`, `tagScale`,
  `fade`, three Look rows (the main section at 12 rows, at options-ui-§34's ceiling, so SC-6's
  conditional split did not fire).
- `LibKa0s/WaypointArrow.lua` 5 -> 6, `LibKa0s/WaypointArrowSettings.lua` 3 -> 4: the `alpha`
  setting through the fader's display opacity, the Arrow opacity row.
- `LibKa0s/Toast.lua` 5 -> 6: `d.alpha`, `SetAlpha`, `d.channel`, `CHANNELS`, `DEFAULT_CHANNEL`.
- `LibKa0s/Feed.lua` 5 -> 6, `LibKa0s/FeedModel.lua` 9 -> 10: `layout.alpha`.
- Docs: four new API documents and manifests, `docs/fixed-by-design.md`, the CHANGELOG block,
  `docs/releasing.md`'s pointers and v1.142.0 note, README's standards pointer (v2.138.0),
  CONSUMERS and adoption-prompt rows.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried. `Callout.lua` (1149 -> 1182) and `WaypointArrow.lua` (1320 -> 1335) grew under their triggers (1250 lines or a new function; 1350 lines or a new function) with no function added, re-noted in their cells. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-24, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.141.0 touching them:** none; none of step 5's minors moved.
- **Note:** the feed's preview row (`FeedPreview.lua`, unchanged at 4) is a row, not a container,
  and takes no opacity; whether a host's test mode should show the feed's opacity is handed to
  `/dev-copilot:wow-test-sim-mode-data` (the coverage plan's hand-off for SC-3).

## Actions

1. Before any `v1.142.0` tag: re-run `tests/_kit/run-automated-tests.sh --release 1.142.0` on a quiet
   machine at this commit's record and confirm perf `pass` (55 of 55), then cut the tag only on the
   owner's go-ahead.
2. Push and merge `feat/2026-12-24-settings-release` on the owner's go-ahead only.
3. Consumers adopt at the next re-vendor, each with a settings row, its default and a smoke row with a
   blank Result (`docs/releasing.md` step 8's v1.142.0 note).
4. The run lead files SC-7 (the library's tool windows under a host's master scale) as a GitHub issue.
