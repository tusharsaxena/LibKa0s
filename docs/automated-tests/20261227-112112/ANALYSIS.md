# Analysis — 20261227-112112

- **Addon:** LibKa0s 1.145.0 (release run, `--release 1.145.0`).
- **Verdict:** green: lint, tests, perf and complexity all `pass`.
- **Commit:** `df543f73`, clean.

## Headline

Lint 0/0 in 578 files. Tests: 7201 passed, 0 failed, 4 skipped. Perf: 55 of 55 budget checks within. Complexity: 0
functions over CCN 15.

One major moves, `LibKa0s-Charts-1.0` to 6.4: a bar, stacked or range section's name and number columns fit their
widest text. The ten cases more than the last release (7191) are the new column cases of `tests/test_charts_draw.lua`.
How the fitted columns look with the client's own font measures is not covered here; the hosts' smoke rows are. The run
was taken in a worktree of this repository, on the same commit.
