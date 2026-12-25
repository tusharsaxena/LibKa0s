# Analysis — 20261225-002523

- **Addon:** LibKa0s 1.142.0 (release run, `--release 1.142.0`; the console header reads 1.141.0
  because `v1.141.0` is the nearest tag `git describe` finds; no `v1.142.0` tag is cut by this run)
- **Verdict:** amber (perf `fail`, non-gating; lint, tests and complexity `pass`)
- **Commit:** `f238286e` (`feat/2026-12-24-settings-release`), clean: v1.142.0 with the review fixes
  PBR-LK-1 to PBR-LK-6 (item `PIL-BLD-LK` of Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/`).
- **Previous run:** [`20261224-232914`](../20261224-232914/) (at `c92eb69c`), the first v1.142.0 record,
  taken before the review; this run supersedes it as the record of the release's tree.

## Headline

Lint, tests and complexity pass off [`manifest.json`](manifest.json): `release` is `1.142.0`,
`git.dirty` is `false`, `complexity.warnings` is 0, max CCN is 15, no file blind or crashed.
**Perf is `fail` with every frame budget within: 55 of 55 checks ok.** The one failing figure is the
offline `prepareIndexesStep` scenario's largest step, **10.005 ms against a 10 ms fail line** (step
budget 5 ms), in the ForeverDB creature-index stepper, which no file of this release touches. It is a
wall-clock figure: the previous run on this release measured 10.579 ms there under a heavier load, and
v1.141.0's record 6.350 ms; the step count and bytes are in line with both (69.0 steps, 29978304 bytes
per iteration). **This bundle does not meet `docs/releasing.md` step 7's tag precondition (`perf` must
read `pass`).** It is recorded, not discarded; the tag needs a release run with perf `pass`.

**Four keys move, no file new, no major, no floor.** Callout **9.1.1.8**, WaypointArrow **6.4.1**,
Toast **6** and Feed **6.10.9.3.4.4**. The Feed key differs from the first record's 6.10.9.3.3.4:
PBR-LK-2 moved `FeedInput.lua` 3 -> 4. Kit revision 81, unchanged.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261224-232914 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 578 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7184 passed, 4 skipped, 0 failed, 7188 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 7184 -> 7188 total (+4: two feed, one toast, one arrow) |
| perf | fail (non-gating) | 12 scenarios, 55 budget checks, 0 over; `prepareIndexesStep` largest step 10.005 ms (fails past 10) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 9 -> 0 budgets over |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | NLOC 168318 -> 168390, functions 23979 -> 23991 |

| Metric | Value |
|---|---|
| Total NLOC | 168390 |
| Functions | 23991 |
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

- **Budgets: 55 of 55 within.** The nine wall-clock overs of the previous run are all back under
  budget (for example `skin.repaintAll`, `recipes.indexOneGo`, `iconBrowser.gameTab` 28.256 ms / 32),
  which supports that run's reading of a loaded machine.
- **The fail:** `prepareIndexesStep`'s largest step, 10.005 ms past the 10 ms line, with the item-name
  index's own step at 7.602 ms. ForeverDB, ForeverDBCreatures and ForeverDBLoad did not move a minor in
  this release; the figure is wall clock on one step out of 69, five thousandths of a millisecond over.
- **What this release can reach:** `feed.previewRepaint` is ok (0.305 ms / 32, bytes 5776 / 6400, as
  before). The review fixes run once, when a handle, strip or close mark is built; no scenario draws the
  call-out, the arrow or a toast.

## What moved

- Since the previous record (`c92eb69c..f238286e`, PBR-LK-1 to PBR-LK-6):
  `LibKa0s/FeedInput.lua` 3 -> 4 (the drag handle and the strips ignore the container's alpha);
  `LibKa0s/Toast.lua` (still 6: the close mark ignores the toast's alpha); `LibKa0s/WaypointArrow.lua`
  (still 6: the sample strip ignores the arrow's alpha); `LibKa0s/CalloutSettings.lua` (still 8: the row
  is *Tag line scale*, options-ui-§33). The Feed document and manifest renamed to 6.10.9.3.4.4, README's
  major table on the current documents, every superseded range written out.
- Over the whole release: Callout 9 / CalloutSettings 8, WaypointArrow 6 / WaypointArrowSettings 4,
  Toast 6, Feed 6 / FeedModel 10 / FeedInput 4, and `docs/fixed-by-design.md`.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twenty files [`../RESULTS.md`](../RESULTS.md) lists | see there | Carried. `WaypointArrow.lua` 1335 -> 1339 with PBR-LK-3, no function added, under its 1350-line trigger, re-noted in its cell. |

## Preview and simulation data

- **Answer:** Not applicable
- **Asked:** 2026-12-25, by hand
- **Files reviewed:** `docs/releasing.md` step 5's list: the file that defines `W.TestStrip`
  (`Widgets.lua`), `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`
- **Commits since v1.141.0 touching them:** none; none of step 5's minors moved. PBR-LK-2 and PBR-LK-3
  set a built strip to ignore its parent's alpha from the host file (`FeedInput.lua`,
  `WaypointArrow.lua`); `W.TestStrip` itself is unchanged.

## Actions

1. Before any `v1.142.0` tag: a release run with perf `pass`, then the tag only on the owner's go-ahead.
2. Push and merge `feat/2026-12-24-settings-release` on the owner's go-ahead only.
3. Consumers adopt at the next re-vendor (`docs/releasing.md` step 8's v1.142.0 note).
