# Analysis — 20261208-173207

- **Addon:** LibKa0s 1.128.0 (release run, `--release 1.129.0`; `addonVersion` reads 1.128.0 because
  the tag `v1.128.0` is the nearest `git describe` finds; `release` is the version this run is for)
- **Verdict:** green (the runner's verdict); **the release gate is NOT met**, see the headline
- **Commit:** `4819cd20` (`feat/2026-12-08-collection-sweep`), clean: the v1.129.0 release (the
  2026-12-08 collection sweep, milestone M3), all but its own record.
- **Previous run:** [`20261207-143532`](../20261207-143532/) (at `f97e3704`, v1.128.0's release run)

## Headline

Lint and tests pass, and complexity reads `pass` with **5 functions above CCN 15** (max 19), per
[`manifest.json`](manifest.json) `suites.complexity.warnings`. The tag's gate is zero functions above
CCN 15 (`automated-tests-§3`, *The release gate*), so **this bundle does not release v1.129.0**: no tag
is cut from it. All five were written in this release, and the commit after this bundle splits each
one; the next `--release 1.129.0` run is the one the tag is judged on. Perf was not measured: this
repository ships no `tests/perf.lua`.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261207-143532 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 483 files | [`lint.txt`](lint.txt) | 457 -> 483 files |
| tests | pass | 6187 passed, 4 skipped, 0 failed, 6191 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 5993 -> 6187 passed |
| perf | skip | not measured: no `tests/perf.lua` | none | No (still skip) |
| complexity | pass, 5 warned | 5 over CCN 15, max 19 | [`complexity.txt`](complexity.txt) | warnings 0 -> 5, max CCN 15 -> 19 |

| Metric | Value |
|---|---|
| Total NLOC | 142076 |
| Functions | 20066 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 2.2 |
| Max CCN | 19 |
| Avg tokens / function | 66.8 |
| Warnings (CCN > 15) | 5 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 12 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**Complexity.** `complexity.txt`'s warnings block names `Sl.OnSlash` (19, `LibKa0s/Slash.lua`, the
perf-hold refusal of `LIB-ABT-6`), `Browser.Open` (17, `LibKa0s/IconBrowser.lua`, `req.fileIdOnly` of
`LIB-ORB-17`), an anonymous test body (19, `tests/test_register.lua`, the band case of `LKA-2`),
`Kit.flushNotes` (16, `testkit/flush_notes.lua`, `ISS-LK127`) and `M.__fire` (17,
`testkit/mock_record.lua`, `LIB-ORB-3`). Each is a regression of this release, not a pre-existing
condition: the previous run warned on none.

## What moved

- **Lint:** 457 -> 483 files.
- **Tests:** 5993 -> 6187 passed, 5997 -> 6191 total, per [`test-cases.md`](test-cases.md); the four
  skips are declared skips.
- **Complexity:** NLOC 137912 -> 142076, functions 19429 -> 20066; Avg CCN 2.2 and Avg NLOC 6.9
  unchanged, Avg tokens 67.1 -> 66.8; warnings 0 -> 5, max CCN 15 -> 19.
- **Band:** 15 -> 12 files: `tests/test_feed_style.lua`, `tests/test_media.lua` and
  `tests/test_verdict_kernel.lua` peeled out of it.

## Complexity watch list

### Functions the complexity suite warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Sl.OnSlash` | 19 | `LibKa0s/Slash.lua` | Peel next: fixed before the tag (`LK-REL-129`) |
| `Browser.Open` | 17 | `LibKa0s/IconBrowser.lua` | Peel next: fixed before the tag (`LK-REL-129`) |
| `(anonymous)` | 19 | `tests/test_register.lua` | Peel next: fixed before the tag (`LK-REL-129`) |
| `Kit.flushNotes` | 16 | `testkit/flush_notes.lua` | Peel next: fixed before the tag (`LK-REL-129`) |
| `M.__fire` | 17 | `testkit/mock_record.lua` | Peel next: fixed before the tag (`LK-REL-129`) |

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | the twelve files [`../RESULTS.md`](../RESULTS.md) lists | see there | Each disposition carried. |

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-08, by hand
- **Files reviewed:** `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua`,
  `tests/test_widgets_teststrip.lua`, `docs/api/Sim/version-7.3.12.5-docs.md` and
  `docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`.
- **Commits since the previous release touching them:** 2 (`8bd0e938`, `783508b9`), plus the
  `LKA-7` lint commit that moved `Widgets.lua`.
- **Note:** this bundle is not the release's; the next run's write-up carries the answer the tag
  is cut with.

## Actions

1. Split the five functions under CCN 16 (`LK-REL-129`) and run `--release 1.129.0` again on the
   clean tree.
