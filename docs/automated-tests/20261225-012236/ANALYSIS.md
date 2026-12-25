# Analysis — 20261225-012236

- **Addon:** LibKa0s 1.142.0. This is a release run (`--release 1.142.0`). The console header reads 1.141.0 because `git describe` finds `v1.141.0` as the nearest tag.
- **Verdict:** amber. Perf is `fail`, which does not gate; lint, tests and complexity are `pass`.
- **Commit:** `093a1038` (`feat/2026-12-24-settings-release`), clean.
- **Previous run:** [`20261225-003448`](../20261225-003448/).

## Headline

This is the third release run, taken by the run lead after the pilot gate. It started at load average 3.0.

- Lint, tests (7184 passed, 4 skipped) and complexity (0 over CCN 15) pass.
- **Perf is `fail`: 54 of 55 budget checks were within.** The one over was `iconBrowser.gameTab` at 32.051 ms against a 32 ms ceiling, over on wall clock only. Its bytes were within (7.53 MB of 8.27 MB).
- About a minute into the run, the run lead started the collection's merge gates, which raised the load.
- The lead's gate on the same tree a few minutes earlier, at load 3.6, had 55 of 55 within. IconBrowser did not move a minor in this release.

This bundle does not meet the tag precondition either. It is recorded because every run is, and the next run is taken once the machine is idle.

## Suites

| Suite | Status | Result |
|---|---|---|
| lint | pass | 0 warnings / 0 errors in 578 files |
| tests | pass | 7184 passed, 4 skipped, 0 failed, 7188 total |
| perf | fail (non-gating) | 12 scenarios, 55 budget checks, 1 over (wall clock, by 0.05 ms) |
| complexity | pass | 0 warnings, max CCN 15 |
