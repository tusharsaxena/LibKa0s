# Analysis — 20261227-151500

- **Addon:** LibKa0s 1.146.0 (release run, `--release 1.146.0`).
- **Verdict:** green: lint, tests, perf and complexity all `pass`.
- **Commit:** `d142767d`, clean.

## Headline

Lint 0/0 in 579 files. Tests: 7218 passed, 0 failed, 4 skipped. Perf: 55 of 55 budget checks within. Complexity: 0
functions over CCN 15.

One major moves, `LibKa0s-TooltipBlock-1.0` to 5.3: `block:Header`, the opening every tooltip block shares. The 17
cases more than the last release (7201) are `tests/test_tooltip_block_header.lua`. How the header looks in the client
is not covered here; the hosts' smoke rows are. The run was taken in a worktree of this repository, on the same commit.
