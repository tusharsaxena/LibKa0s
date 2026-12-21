# Automated test records

Every run of the four out-of-game suites, recorded. The normative rules are the standard's
[`automated-tests`](https://github.com/tusharsaxena/WowAddonStandards/blob/master/standards/standards/automated-tests.md)
section; this file is the local how-to.

## Running

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate; writes nothing
```

**This repo is where the runner comes from.** Every other Ka0s repo vendors `tests/_kit/` *from*
here; this one vendors it from its own `testkit/` one directory over, and `tests/test_kitsync.lua`
fails the build if the two copies drift by a single byte. The rule that a kit fix goes upstream and
is never patched in `tests/_kit/` still applies — upstream is just `../../testkit/` rather than
another repo. Fix there, copy across, and let `test_kitsync` confirm it.

Because LibKa0s is a **library**, not an addon, it has no `.toc`: it is loaded through each host
addon's TOC and carries per-file LibStub minors instead of one addon version. The runner derives its
identity from the repo directory and its version from the newest semver tag.

## What gates, and what only records

"Does it gate?" has no single answer, because there are **two checkpoints** and a suite answers
differently at each. The columns name both.

| Suite | Command | Gates the run and the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `luacheck .` | **yes** (`testing-§4`) | **yes** |
| `tests` | `lua tests/run.lua` | **yes** (`testing-§4`) | **yes** |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** |
| `complexity` | `lizard -l lua -L 1500 -x "./libs/*" -x "./tests/_kit/*" .` (length threshold = the `layout-§1` file cap), over the kit's sanitized shadow, with function-count parity (kit revision 35) | no — recorded only | **yes**, plus zero functions above CCN 15; a parity mismatch is `fail` |

`perf` and `complexity` are **measured, recorded and diffed — never used to fail a run, and never
used to block a commit.** A threshold that fails a run teaches everyone to reach for `--no-verify`,
after which the gate protects nothing and the habit remains. They contribute `amber`, which is a
signal rather than a stop.

At the tag they are not decoration. **The release gate requires all four suites at `pass` plus zero
functions above CCN 15** (`automated-tests-§3`, *The release gate*), evaluated by
`/dev-copilot:bump-version` from the release run's `manifest.json` — not by this script, whose exit
code is unchanged by either suite. Saying "`perf` and `complexity` do not gate" without naming the
checkpoint is the half-truth this section used to carry; `RESULTS.md` carries the same correction in
its runner-emitted lead-in.

**A missing tool is a skip, not a failure**, and the skip is recorded with its reason — so a green
run that measured nothing cannot be mistaken for a green run that measured everything. A `skip` is
never a pass, and **at the release gate it is NOT EVALUATED rather than passed**: install the tool
and re-run. A `—` is a suite that was not selected, which is a different fact again.

From v1.137.0 this repo ships a `tests/perf.lua` (LibKa0s#147), so `perf` is measured here like
every other suite. It measures one thing, the library's own hot path that no host can bracket from
outside: `LibKa0s-ForeverDB-1.0`'s creature reverse index builds (`LibKa0s/ForeverDBCreatures.lua`),
in one go (`PrepareIndexes`) and stepped (`PrepareIndexesStep`), over a large invented database the
runner generates in code (`tests/fixture_fdb_large.lua`: 185,000 drop pairs, ForeverDB's base order
of size, and not one of its rows, since ForeverDB is GPL-3.0). From LibKa0s#152 it measures a second:
`LibKa0s-Verdict-1.0`'s gear judge (`v:JudgeFacts`) over 50 invented gear drops for a WoW Forever
Hunter in a full set, through the Pawn adapter over a stand-in whose calls each cost the same and are
counted (`verdict.judgeGear`, and `verdict.judgeGear.noTree` for the best-of-class scale pick).

What it prints: one row a scenario, `scenario iters ms/iter rows/iter bytes/iter steps/iter
maxstep_ms`, which the runner tables as it reads any host's. `prepareIndexes` is the six builds in
one go, one `index.<name>` row per index off `IndexStatus()`, and `prepareIndexesStep` the same
builds five ms at a time. `bytes/iter` is gross, measured once with the collector stopped, so the
collector's pace cannot move it.

What fails it (exit 1, after the table and the JSON are written), the deterministic figures first:
a build whose `rows` differ from the generator's exact count; a build over its byte ceiling (each
ceiling sits in `tests/perf.lua` with the figure it was set from and its date, and moves only with
its reason beside it); and a stepped build whose largest step runs past twice the 5 ms step budget
(the owner's frame budgets of 2026-12-19, with Item Search's factor of two as the slack a wall clock
needs). For the verdict rows, `rows/iter` is the verdicts per judged item, `steps/iter` the Pawn
calls per judged item and `maxstep_ms` the largest single judgment; below the table it prints the
`evaluate` perf note's split per judged item, and it fails on a verdict that moves between passes and
when the worn items' Pawn calls pass 0.75 per judged item after a list's first (each worn item is
valued once a snapshot). The ms are printed for orientation within one run and never compared across
machines.

### The skip this replaced

**Recorded decision, 2026-08-05; superseded 2026-12-19 by LibKa0s#147.** Through v1.136.0 this repo
shipped no `tests/perf.lua` and `perf` was a standing `skip`, on the reading that `performance-§9`'s
fifth bullet keeps scenarios per addon ("they are about that addon's own hot paths, so they stay in
the addon rather than moving into the shared lib"). Its re-check trigger was the library growing a
hot path of its own that no host can bracket from the outside. v1.136.0's creature index builds are
that: a consumer can time `PrepareIndexes` as a whole, as Item Search's `npcIndexBuild` does, but
not one index's build, and a regression in one would reach every consumer with no warning. The
bundles up to `20261219-101003` record the skip and stay as written.

The other half of that decision stands: `performance-§2`'s "free when off" claim for the dormant
`Perf.Open`/`Perf.Close` bracket is a **test case**, `tests/test_perf_isolation.lua`, *"iso: a
dormant Open/Close bracket allocates nothing and records nothing"*, inside the green gate on every
commit, which a `tests/perf.lua` deliberately is not (`testing-§4`).

## What is here

- **`RESULTS.md`** — one row per run across all four suites, plus the current complexity watch list.
  **One file, overwritten in place**: the git history of that single path is the trend line.
- **`<YYYYMMDD-HHMMSS>/`** — one frozen bundle per run: `manifest.json`, one file per suite, and
  `ANALYSIS.md` (the write-up). Bundles are **never edited** once written and **never pruned**.

There is no `perf-analysis/` beside this directory. In-game captures are taken in a live client against
a **host addon**, and a library cannot be loaded on its own — so the in-game perf evidence for this
code lives in the consumers' repos, recorded against the addon that loaded it.
