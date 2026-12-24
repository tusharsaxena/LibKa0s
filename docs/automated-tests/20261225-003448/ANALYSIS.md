# Analysis — 20261225-003448

- **Addon:** LibKa0s 1.142.0 (release run, `--release 1.142.0`; the console header reads 1.141.0
  because `v1.141.0` is the nearest tag `git describe` finds; no `v1.142.0` tag is cut by this run)
- **Verdict:** amber (perf `fail`, non-gating; lint, tests and complexity `pass`)
- **Commit:** `83eed616` (`feat/2026-12-24-settings-release`), clean: the record commit of
  [`20261225-002523`](../20261225-002523/), whose tree differs from `f238286e` by that bundle, its
  `RESULTS.md` row and the CHANGELOG release-gate line alone; the payload and the suites are the same.
- **Previous run:** [`20261225-002523`](../20261225-002523/) (at `f238286e`).

## Headline

A second release run, taken straight after the first to try for a perf `pass` before any tag. Lint,
tests and complexity pass off [`manifest.json`](manifest.json): `release` is `1.142.0`, `git.dirty` is
`false`, `complexity.warnings` is 0, max CCN 15. **Perf is `fail`: 53 of 55 budget checks within, 2 over,
both on wall clock alone** (`over=ms`), with bytes and exact counts within every ceiling:
`iconBrowser.gameTab` 40.103 ms / 32 and `recipes.indexStep` 10.349 ms / 10. Neither IconBrowser nor
Recipes moved a minor in this release, and the previous run, one commit earlier with the same payload,
had both within (28.256 ms and under 10). The machine's load average was 12 at the start (6.8 for the
previous run). `prepareIndexesStep`'s largest step, the previous run's one failing figure, is 9.132 ms
here, under its 10 ms line. **This bundle does not meet the tag precondition either**; it is recorded
because every run is. The tag still needs a release run with perf `pass`, on a quieter machine.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261225-002523 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 578 files | [`lint.txt`](lint.txt) | none |
| tests | pass | 7184 passed, 4 skipped, 0 failed, 7188 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | none |
| perf | fail (non-gating) | 12 scenarios, 55 budget checks, 2 over (wall clock) | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 0 -> 2 budgets over; `prepareIndexesStep` 10.005 -> 9.132 ms |
| complexity | pass | 0 over CCN 15, max 15 | [`complexity.txt`](complexity.txt) | none (NLOC 168390, functions 23991) |

## What moved

Nothing in the payload or the suites since [`20261225-002523`](../20261225-002523/): this run measures the
same code, so the difference in perf is the machine's.

## Complexity watch list

None warned; the band is as the previous run left it (twenty files, [`../RESULTS.md`](../RESULTS.md)).

## Preview and simulation data

- **Answer:** Not applicable, as in [`20261225-002523`](../20261225-002523/ANALYSIS.md): none of
  `docs/releasing.md` step 5's minors moved.

## Actions

1. Before any `v1.142.0` tag: a release run with perf `pass` on a quiet machine, then the tag only on the
   owner's go-ahead.
