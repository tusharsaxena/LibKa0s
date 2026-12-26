# Analysis — 20261227-010846

- **Addon:** LibKa0s 1.143.0 (release run, `--release 1.143.0`).
- **Verdict:** green: lint, tests, perf and complexity all `pass`.
- **Commit:** `6351834f`, clean.

## Headline

Lint 0/0 in 578 files. Tests: 7189 passed, 0 failed, 4 skipped. Perf: 55 of 55 budget checks within, on the first
measurement of this tree. Complexity: 0 functions over CCN 15.

The release moves `Charts.lua` (5) and `ChartsRender.lua` (3), the figure box look of skinning-§12, and nothing else of
the payload; the kit stays at revision 81. The run before it, 20261227-005937, was red on a test that compared two
traces across a tick of the real clock. The commit between the two changes that test alone.
