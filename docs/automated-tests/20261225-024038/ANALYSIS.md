# Analysis — 20261225-024038

- **Addon:** LibKa0s 1.142.0 (release run, `--release 1.142.0`).
- **Verdict:** amber (perf `fail`, non-gating; lint, tests and complexity `pass`).
- **Commit:** `7a6e59e9`, clean, on an idle machine (load 2.2 over 5 minutes).

## Headline

Lint, tests (7184 passed, 4 skipped) and complexity (0 over CCN 15) pass.

**Perf: 54 of 55 within.** `recipes.rows` step was over on wall clock only, at 10.377 ms against a 10 ms ceiling. Bytes and rows were within.

This is the sixth release run in a row with exactly one or two wall-clock checks over. Each time it is a different check, and none is in a surface this release touched.

The A/B against v1.141.0 in 20261225-021555 shows no regression. The run lead stopped re-taking the run here, rather than re-running until one passes, and took the tag precondition to the owner.
