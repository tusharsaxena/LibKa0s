# Analysis — 20261227-005937

- **Addon:** LibKa0s 1.143.0 (release run, `--release 1.143.0`).
- **Verdict:** red. No tag is cut from this run.
- **Commit:** `c6212b53`, clean.

## Headline

Lint, perf (55 of 55 within) and complexity (0 over CCN 15) pass. **Tests: 7188 passed, 1 failed, 4 skipped.**

The failure is `tool windows skin: without a registered owner each window is the previous minors' paint`. It traces the
same console twice and compares the two, and the real clock moved on between them: one stamped its lines 01:00:50, the
other 01:00:51. Nothing else differs. It is a fault of the test, not of the library, and it is older than this release.

The test now holds the clock still. The release is measured again in the next run.
