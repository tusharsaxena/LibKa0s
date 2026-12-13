# `testkit` — version 74

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 73](version-73-docs.md) lists |
| Version | **74** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.130.1 |
| Status | Superseded |
| Supersedes | [version 73](version-73-docs.md) — the runner's perf suite counted and tabled only five-column scenario rows, so a host that printed a sixth column recorded 0 scenarios and an empty Perf table over a run that measured every scenario |
| Superseded by | [version 75](version-75-docs.md) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `74` |

Everything revision 73 describes is unchanged here except what follows. No file is added or removed,
no kit suite is added, removed or renamed, and no public member moves. One file changes,
`run-automated-tests.sh`. `Kit.VERSION` is 74.

## What changed

### The perf suite reads scenario rows wider than five columns (`run-automated-tests.sh`, KC-AT-1)

The runner reads the scenario table a host's `tests/perf.lua` prints, from its
`scenario  iters ...` header line to the first blank line, twice: once for the count that becomes
`manifest.json`'s `suites.perf.scenarios` and the console's `N scenarios`, and once for the table in
`RESULTS.md`'s `## Perf` section. Through revision 73 both reads took a row only when it had exactly
five fields with a numeric second field (`NF==5`). Ka0s KickCD's `tests/perf.lua` added a sixth
column, `book/iter`, so its 20261209-191814 bundle recorded `scenarios: 0` and no Perf table,
although all seven scenarios ran and are in its `perf.json` (KC-AT-1 of Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`).

From revision 74 one predicate serves both reads:

| Row | Counted and tabled |
|---|---|
| five fields, the second an integer | yes, as through revision 73, whatever the other fields hold |
| six or more fields, the second an integer and every field from the third on a number | yes |
| six or more fields with any non-numeric field after the second | no |
| fewer than five fields, or a non-integer second field | no |

A number is an optional sign, digits with an optional fraction (or a bare fraction), and an optional
exponent. The table is as wide as its widest counted row. Each column is named by the header line's
field in that position; a position the header does not name, and a cell a narrower row does not
have, is left blank rather than invented. A five-column table renders byte for byte as it did through
revision 73.

`perf.json` is the host's own file, written by its `tests/perf.lua`; the runner passes `--out` and
never reads or rewrites it, so the extra columns a host records there are untouched at every
revision.

Kit cases: `tests/test_kit_runner.lua` gains three, each driving the runner over a fixture addon
whose `tests/perf.lua` prints a table: five columns counted and tabled exactly as revision 73 did;
six columns counted and tabled under the header's six names (red under revision 73, which counted
0); a wide row with a word after the iteration count left out of both the count and the table (red
under revision 73 too, which counted neither row of that fixture). `tests/test_kit_inventory.lua`
pins revision 74.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 73
re-pins it at 74. A host whose `tests/perf.lua` prints more than five columns (KickCD) sees its
scenario count and its Perf table on the next run after the re-vendor, with nothing to change in its
`tests/perf.lua`. No `NEEDS_*` floor rises.

## Moving to revision 75

Copy the whole folder again. Revision 75 adds one file, `real_name.lua`: `Kit.guardRealName` and
`Kit.assertNoRealName` put a sentinel identity behind the player's name readers while a fixture runs
and fail when it reaches any recorded text, and `Kit.REAL_NAME` is the sentinel. `framework.lua`
loads it and `Kit.expose` publishes the three. A suite pinning `KIT_VERSION` at 74 re-pins it at 75;
nothing else moves. See [version 75](version-75-docs.md).
