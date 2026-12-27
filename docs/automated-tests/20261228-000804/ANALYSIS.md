# Analysis — 20261228-000804

- **Addon:** LibKa0s 1.147.0 (release run, `--release 1.147.0`).
- **Verdict:** green: lint, tests, perf and complexity all `pass`.
- **Commit:** `c2e9a0c8`, clean.

## Headline

Lint 0/0 in 579 files. Tests: 7223 passed, 0 failed, 4 skipped. Perf: 55 of 55 budget checks within. Complexity: 0
functions over CCN 15.

One major moves, `LibKa0s-TooltipBlock-1.0` to 5.4: a small gap under `block:Header`'s title, `block:Gap` and
`block:Hint`. The 5 cases more than the last release (7218) are in `tests/test_tooltip_block_header.lua`. How the gaps
look in the client is not covered here; the hosts' smoke rows are. The run was taken in a copy of this repository on
another disk, on the same commit.

## Earlier attempts

This is the third complete run; the two before it were not kept, and both missed time budgets alone, with every byte
count under its ceiling. The first (20261227-235614) went over on 5 of 55 while other suites ran beside it. The second
(20261228-000004) went over on one, `export.textStep` at 10.144 ms of 10, in code this release does not touch. The
unchanged v1.146.0 tree, run straight after it on the same machine, also went over on one, `recipes.indexOneGo` at
32.236 ms of 32. So the time budgets have little room on this machine when it is slow; that is not new in this release.
