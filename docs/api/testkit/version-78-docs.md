# `testkit` — version 78

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 76](version-76-docs.md) lists, plus `perf_budget.lua`, `foreverdb_loads.lua` and `test_foreverdb_loads.lua` |
| Version | **78** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.137.0 |
| Status | Superseded |
| Supersedes | [version 77](version-77-docs.md) — the ForeverDB fake's comments called `vendx`'s `s` a stock and `vp`'s second field a sighting count, where ForeverDB means the purchase stack, the misreading LibKa0s-ForeverDB-1.0's `vendorInfo` shipped with until version 8.1 |
| Superseded by | [version 79](version-79-docs.md) — the paint recorder models mask textures (`CreateMaskTexture`, `AddMaskTexture`, `RemoveMaskTexture`; LibKa0s#143) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `78` |

Everything revision 77 describes is unchanged here except what follows. `Kit.VERSION` is 78.
`mock_foreverdb.lua`'s comments change (LibKa0s#146); three files are added and two change for the
frame budgets and the ForeverDB load gate (LibKa0s#149, #150; `PL-LK-KIT`, the same unreleased
revision, so no second bump): `perf_budget.lua` and `foreverdb_loads.lua` with
`test_foreverdb_loads.lua` are new, `inventory.lua` gains one gate-rule row, and
`run-automated-tests.sh` reads the budget lines. `skin_switch.lua` paints what a switch left pending
(`PL-LK-X3`, the same revision). No member is added to the kit table or to the
fake's handle, and no fixture row changes.

## What changed

### The ForeverDB fake names the purchase stack (`mock_foreverdb.lua`, LibKa0s#146)

LibKa0s-ForeverDB-1.0 version 8.1 (v1.137.0, [its document](../ForeverDB/version-8.2.1-docs.md)) reads
`vendorInfo`'s limit from `vlim[npc][item] = { count, restockSeconds }` alone and exposes
`vendx[npc][item].s`, else `vp[npc][item][2]`, as `stack`. The fake's comments said otherwise:
`vendx`'s shape read `{ p = price, s = stock }` (twice), `vp`'s `{ price, seen }`, and the header and
the Full fixture's description spoke of "a `vendx` price with a stock". Each now names the purchase
stack, and the header records that only `vlim` limits an item.

The rows are the same. Under version 8.1 they answer, for the blade's vendor in the base, `stock = 2,
restock = 3600` (its `vlim` row) and `stack = 5` (its `vendx` `s`); for the trainer's Full ore, `stack
= 3` and no limit, the stacked vendor row that is not limited.

`tests/test_foreverdb_lookups.lua` reads it, and `tests/test_kit_inventory.lua` pins revision 78.

### Frame-budget helpers for `tests/perf.lua` (`perf_budget.lua`, new, LibKa0s#149)

A helper a host's `tests/perf.lua` loads with `dofile("tests/_kit/perf_budget.lua")`; no suite loads
it. It checks a window's first open, a repaint, a transition and stepped work against the owner's
budgets of 2026-12-19 (`performance-§13`).

| Member | What it is |
|---|---|
| `PB.BUDGETS` | `{ open = 50, transition = 16, repaint = 16, frame = 16, step = 5 }`, ms. The same figures LibKa0s-DebugLog-1.0 publishes as `FRAME_BUDGETS` |
| `PB.FACTOR` | `2`, the machine factor wall clock is judged with (Item Search's "twice the step budget"). `KA0S_PERF_FACTOR=<n>` or `PB.new{ factor }` widens it; it must be at least 1 |
| `PB.MAX_STEPS` | `100000`, the default `maxSteps` of a stepped check |
| `PB.countCalls(mocks)` | Wraps every string-keyed function the mock set publishes (not `__`-prefixed, not `LibStub`) and every function member of a `C_*` table so each call counts; answers `{ count, reset, restore }`. Frame methods are not counted, as in every addon's `api/iter` |
| `PB.new(opts)` | A budget run. `opts.factor`, `opts.counters` (name -> running total, sampled around each iteration), and the test seams `clock` (ms), `heap` (KB), `gc`, `print`, `getenv` |
| `PB.line(rec)` | The one line a check prints |
| `B:check(kind, name, fn, spec)` | Runs `fn` `spec.iters` times (default 1), `spec.setup` untimed before each, a full collection and the collector stopped around each. Records the LARGEST ms, bytes (gross) and counter deltas; `rows` is the `rows` counter's delta, else a number `fn` answers. Judges ms against `spec.budget` (default the kind's) x factor, and each figure against `spec.ceilings` (at most) and `spec.exact` (equal). A ceiling on a figure not measured, an unknown kind or a raising `fn` raises |
| `B:open`, `B:transition`, `B:repaint`, `B:frame` | `B:check` with that kind |
| `B:stepped(name, step, spec)` | `spec.start` untimed, then `step(budgetMs)` until it answers true. The largest step against the step budget x factor; `steps`, the whole run's `bytes` and the counters' deltas are its figures; `rec.totalMs` the sum. Past `spec.maxSteps` it raises |
| `B:results()`, `B:overCount()` | The records so far (`name, kind, ok, ms, limit, budget, factor, figures, ceilings, exact, over`), for the host's JSON; how many went over |
| `B:finish(noExit)` | Prints `budget: <n> checks, <n> over (factor <f>)`; on a breach names each on stderr and exits 1, or answers the count with `noExit` |

Each check prints `budget: <name> <kind> <ok|OVER> ms=<largest>/<limit> <figure>=<n>[/<ceiling>|/=<exact>] ...`
and, when over, `over=<figures>`.

### The ForeverDB load gate (`test_foreverdb_loads.lua`, `foreverdb_loads.lua`, new, LibKa0s#150)

A kit suite (`performance-§14`; `Kit.__kitGateRule.test_foreverdb_loads`): no tracked `.lua` outside
`libs/` and `tests/` calls a function whose name ends `LoadAddOn` (or a local alias of one, or passes
one to `pcall`) on ForeverDB, ForeverDB_Full, ForeverDB_Locales or any `ForeverDB_<Part>`, by
literal, or by a computed name in a file that names ForeverDB in a string literal. Comments,
definitions, mentions and other addons are not findings. Three cases: the live scan, the allowlist's
rows (a path and a reason each, and none stale), and a planted load the scanner must flag.

`foreverdb_loads.lua`: `FL.SKIP`, `FL.isLarge(name)`, `FL.scanFile(path, src)`, `FL.scan(files)`,
`FL.format(hit)`, `FL.judge(found, allow)` (unexcused, malformed, stale), `FL.collect(root, skip)`
and `FL.allowlist(path)`. Facts: `Kit.foreverdbLoads = { root, allow, skip }`; the allowlist is
`tests/foreverdb_loads_allow.lua`, `{ { path, reason } }`, a path being a file or a folder ending `/`.

### The runner records the budget checks (`run-automated-tests.sh`)

Every `budget: <name> <kind> <ok|OVER>` line of `tests/perf.lua`'s output is counted. The console's
perf line adds `budgets K/M within`; `manifest.json`'s `suites.perf` gains `budgets = { checked,
over }` (0 and 0 when none); the `RESULTS.md` row's Perf cell reads `pass (budgets K/M)`, a field in
the existing cell so no file on disk is widened; the Perf section adds *Frame budgets: K of M checks
within budget* and a table, one row a check. A host that prints no budget line records what it
recorded at revision 77.

`tests/test_kit_perf_budget.lua`, `tests/test_kit_foreverdb_loads.lua` (new) and two cases in
`tests/test_kit_runner.lua` drive these here; `tests/test_kit_inventory.lua` pins the gate rule.

### The skin-switch check shows a hidden surface (`skin_switch.lua`, PL-LK-X3)

LibKa0s-Skin-1.0 minor 20 ([its document](../Skin/version-20.1.28.11.20.19.2.1.21.1.5.10-docs.md))
repaints only the frames shown now; a hidden one paints on its next `OnShow`, which the mock's `Show`
never fires. A declared surface that sits hidden (a scroll bar with nothing to scroll, a closed menu,
a note shown only on demand) drew nothing on the gate's switch and read as not following the skin. Each
flip now calls `Skin:PaintPending(owner)`, where the loaded Skin has it, before the host's own paint,
and the restore at the end does too, so the check asks whether a surface follows the skin, as the
client shows it when it next appears, and leaves nothing pending for the cases after it. With an older
Skin the gate runs as before. Found by running every consumer's suite on this library: Drop Watcher's
column head band, the Skin Tester's scroll bar and What Group's teleport note.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 77
re-pins it at 78. The kit suite inventory now finds `test_foreverdb_loads.lua` in `tests/_kit/`, so
every consumer's `tests/run.lua` adds `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }` (or a
`## Documented deviations` row declining it under `performance-§14`), and an addon that does load
ForeverDB itself moves the load to LibKa0s-ForeverDB-1.0 or records it in
`tests/foreverdb_loads_allow.lua`. `perf_budget.lua` is opt-in: an addon's `tests/perf.lua` adopts it
in the rollout (a scenario per window). No member or `NEEDS_*` floor moves. A suite of the addon's own that reads a hidden frame's paint right after a skin
change fires its `OnShow` first or calls `Skin:PaintPending(owner)` (Skin minor 20).

## Moving to revision 79

Copy the whole folder again. Revision 79 changes one file, `mock_paint.lua`: a recorded frame answers
`CreateMaskTexture`, and a recorded Texture `AddMaskTexture`, `RemoveMaskTexture`,
`GetNumMaskTextures` and `GetMaskTexture` (LibKa0s#143 item 3). Where those calls raised before
("a region has no AddMaskTexture"), they now record. A suite pinning `KIT_VERSION` at 78 re-pins it at
79; nothing else moves. See [version 79](version-79-docs.md).
