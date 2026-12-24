# Analysis — 20261225-015442

- **Addon:** LibKa0s 1.142.0, a release run (`--release 1.142.0`).
- **Verdict:** red, because tests are `fail`.
- **Commit:** `5f8ff1d5`, clean.
- **Previous run:** [`20261225-012236`](../20261225-012236/).

## Headline

**One test failed: `eol: every tracked file carries the terminator .gitattributes declares for it`.**

- The cause is the previous record commit. Its `20261225-012236/ANALYSIS.md` was written with LF endings, and the working copy was not checked out again as CRLF before this run started.
- The fix touches the working copy only: delete the file and check it out again. The blob in git is unchanged.

**Perf: 54 of 55 within.** `iconBrowser.searchPerKey` was over on wall clock at 32.137 ms against a 32 ms ceiling. Bytes and counts were within. Load average was 1.9.

Neither problem is in the release payload. The run is re-taken with the working copy fixed.
