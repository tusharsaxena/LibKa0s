# Analysis — 20261225-021555

- **Addon:** LibKa0s 1.142.0 (release run, `--release 1.142.0`).
- **Verdict:** amber (perf `fail`, non-gating; lint, tests and complexity `pass`).
- **Commit:** `c1637156`, clean.

## Headline

Lint, tests (7184 passed, 4 skipped) and complexity (0 over CCN 15) pass.

**Perf: 54 of 55 within.** `recipes.indexOneGo` was over on wall clock only, at 35.739 ms against a 32 ms ceiling. Bytes and rows were within. Load average was 2.3, with a browser session running.

Each run since 20261225-002523 has a different wall-clock check over by 0.05 to 8 ms, and every bytes and count check is within.

The run lead A/B-tested v1.141.0 against this tree, 9 pairs alternated, IconBrowser only. The medians were 27.6 and 21.5 ms for v1.141.0, against 25.7 and 21.8 ms here: no regression. The 32 ms wall-clock lines sit inside this machine's run-to-run spread.

This run is not the tag's record.
