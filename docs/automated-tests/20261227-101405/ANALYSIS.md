# Analysis — 20261227-101405

- **Addon:** LibKa0s 1.144.0 (release run, `--release 1.144.0`).
- **Verdict:** green: lint, tests, perf and complexity all `pass`.
- **Commit:** `ede8a90b`, clean.

## Headline

Lint 0/0 in 578 files. Tests: 7191 passed, 0 failed, 4 skipped. Perf: 55 of 55 budget checks within. Complexity: 0
functions over CCN 15.

The release moves the test kit alone, to revision 82: the canonical `.gitattributes` bodies and the vendor gate's
binary list take WebP (WowAddonStandards#32). No payload file changes, so the two cases more than the last release
(7189) are the kit's own. The run was taken in a clone of this repository, on the same commit.
