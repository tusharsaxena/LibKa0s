# `LibKa0s-ForeverDB-1.0` — version 12.6.3.1.1.2

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the ForeverDB surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-ForeverDB-1.0` |
| Files and minors | `ForeverDB.lua` minor **12**, `ForeverDBCreatures.lua` minor **6**, `ForeverDBLoad.lua` minor **3**, `ForeverDBSpots.lua` minor **1**, `ForeverDBStore.lua` minor **1**, `ForeverDBSources.lua` minor **2** |
| Shipped in | v1.150.0 |
| Status | **Current** |
| Supersedes | [version 12.5.3.1.1.2](./version-12.5.3.1.1.2-docs.md) (v1.149.0) — the same surface without `RecipeTaught` |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); `LibKa0s-Compat-1.0` at call time, with no floor; the ForeverDB addon at run time, optional; ForeverDB_Full at run time, optional, loaded only through `LoadFull()`; `LibKa0s-Stepper-1.0` at call time, with no floor, for the load scheduler and the notices (absent, nothing is held or skipped), and with `Index` (`StepperIndex.lua` 1) at load for the creature lookups |
| Version key | `<ForeverDB>.<ForeverDBCreatures>.<ForeverDBLoad>.<ForeverDBSpots>.<ForeverDBStore>.<ForeverDBSources>` = `12.6.3.1.1.2` |
| Confirm in-game | `LibStub("LibKa0s-ForeverDB-1.0").MODULES` → `{ ForeverDB = 12, ForeverDBCreatures = 6, ForeverDBLoad = 3, ForeverDBSpots = 1, ForeverDBStore = 1, ForeverDBSources = 2 }` |

## What changed at this version: who teaches a recipe (`LK-01`, TradeCraft#8)

`ForeverDBCreatures.lua` 5 -> **6**; the other five files do not move. One member is added and none is removed.

- **`RecipeTaught(spellID)`**, new: the trainers that teach a recipe and the items that do, from ForeverDB's own `recipe` table. `Trains(npcID)` answers what one trainer teaches; this is the question the other way round, and it covers the recipes whose trainers have no `trainer` row (*Who teaches a recipe*).

**What a consumer owes at its re-vendor:** a host whose stand-in is held to the surface (`assertSurfaceParity`) adds `RecipeTaught`, answering nil. A suite pinning `ForeverDBCreatures` 5 re-pins 6. A host that gave `UseIndexStore` a table has its saved indexes built again once: the copy's key names this file's minor.

Cases: `tests/test_foreverdb_npc_rows.lua`, seven new, all red under 12.5.3.1.1.2.

## What changed at version 12.5.3.1.1.2: a merged row pools its parts' samples (`LK-177`, LibKa0s#177)

Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`. `ForeverDBSources.lua` 1 -> **2**; the other five files do not move. No member is added or removed.

A chest the database holds as several objects was shown with the highest chance of them, so one opened four times with a lucky drop spoke for one opened four hundred times. `MergeNamedObjects`, and `DescribeSources` with `mergeObjects`, now pool the parts:

- **`seen` and `looted` are the sums** over the parts that have a sample, and **`chance` is their chances weighted by `looted`**. A chance is not computed as `seen / looted`: the database's own figure for each part is kept, and it need not equal the two counts.
- **A part without a sample counts only when no part has one.** Then the highest chance stands, as before. A chance of 0 or none is an unknown rate, and such a part is not pooled.
- The pooled chance never leaves the range of the chances it is made of, and equal ones stay exact. `ChanceText` over it and "`seen` of `looted`" beside it rest on the same parts.
- The merged row is sorted by its new chance, so it may stand lower in the list than before. `ids` still names every part, the ones left out of the pool too.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `ForeverDBSources` 1 re-pins 2, and one pinning a merged row whose parts have samples takes the pooled figures. A host that shows merged chests (Search Master) owes a smoke row with a blank Result.

Cases: `tests/test_foreverdb_sources.lua`, four new in place of one, all red under 12.5.3.1.1.1.

## What changed at version 12.5.3.1.1.1: indexes kept, not rebuilt, samples, and the source rules (`LK-19C`, `LK-19D`, `LK-21`, `LK-144A`)

`ForeverDBCreatures.lua` moves 4 -> **5**, `ForeverDB.lua` 11 -> **12** (a private hook), and a fifth and a
sixth file, `ForeverDBStore.lua` and `ForeverDBSources.lua`, arrive at **1**, loaded by `LibKa0sForever.xml` in
that order after `ForeverDBSpots.lua` and paired on the shell's minor. **Six members are added, none is
removed, and every lookup answers as it did**, but for two new optional fields on drop rows. Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, items `LK-19C`
and `LK-19D`, for SearchMaster#19: an index that rebuilds only when its data changed, and is not built
again next session; `LK-21`, for SearchMaster#21; and `LK-144A`, for LibKa0s#144.

- **`UseIndexStore(store)`**, new: the host hands over a table of its SavedVariables and the base's
  indexes are kept in it, read back by a session that starts with the same ForeverDB, and thrown away
  when it is another (*Saved indexes*). A host that never calls it has what it had.

- **`DescribeSources`, `MergeNamedObjects`, `IsTestSource`, `ChanceText` and `Readable`**, new, in
  `ForeverDBSources.lua`: an item's sources named, ordered, merged and filtered, and the text of a chance,
  so two addons give one answer (*Source rows*). The rules are Search Master's, moved.
- **`seen` and `looted`** on `DropsOf`'s rows and on `ItemSources`' `creatures`, `objects` and `items`
  rows: how many times the item dropped, over how many corpses or opens (*How well a chance is known*).
- **The builds run on [`Stepper.Index`](../Stepper/version-3.1-docs.md)**, one object an index, and the
  file's own copies of that machinery are gone. A payload with no `Stepper.Index` has the shell's members
  and none of the creature lookups, as a payload without this file does.
- **`skins` and `vendors` are kept when ForeverDB_Full changes nothing in them.** In the installed data
  Full's `skin` and `vend` hold exactly the base's rows, in tables of their own, and Full's arrival used
  to rebuild both. The new tables are now compared with the old cell for cell, stepped, and the index is
  kept when every row is equal; it then answers `"full"` for a creature that has rows, as a rebuilt one
  does. No version text decides it: one changed cell rebuilds (*The stepped build*).
- **`IndexStatus()`'s entries gain `how`**: `"built"`, `"kept"` when the last build was that comparison, or
  `"saved"` when the index was read from the host's store; `ms`, `kb` and `steps` are then that work's.
  Nil before a build.
- **The load-time notice begins when a builder runs**, so a session that only reads its saved copy prints
  no `creatures` line (*The load-time notice*).
- **What a host owes.** Nothing in its code. A harness that loads library files by name loads
  `StepperIndex.lua` before `ForeverDBCreatures.lua` and `ForeverDBStore.lua` and `ForeverDBSources.lua` after `ForeverDBSpots.lua`; a suite
  pinning `ForeverDB` 11, `ForeverDBCreatures` 4 or the `MODULES` set re-pins; a stub of the surface adds
  the six members (*Degradation*).
- **`drops` builds faster.** Its loop packs the common pair (a whole id, a whole rate) in place: over the
  185,000 invented pairs of `tests/perf.lua`, 83.5 ms against 94.1 at minor 4 (medians of eleven
  alternating runs), and 7,639,512 bytes against 7,638,824.

## What changed at version 11.4.3.1: `IsToy`, and `WorldToMap` and `Spots` move to `ForeverDBSpots.lua` (`LK-TOY-1`)

`ForeverDB.lua` moved 10 -> **11** and a fourth file, `ForeverDBSpots.lua`, arrived at **1**, loaded by
`LibKa0sForever.xml` after `ForeverDBLoad.lua` and paired on the shell's minor (`__spotsMinor`,
`__spotsShellMinor`) as the other two secondaries are. Ka0sAddonsCommonTasks
`docs/2026-12-24-IS_TOYS/`, item `LK-TOY-1`: toys in Ka0s Item Search's Still need.

- **`IsToy(itemID)`**, new on the shell: `true` when ForeverDB's `toy` table lists the item, else
  `false`, never nil (*Toys*). Item Search asks it because ForeverDB's item class files a toy with
  lockboxes and junk, so the class alone cannot pick a toy out; whether the player has the toy stays
  the host's to read from the client.

- **The peel.** `ForeverDB.lua`'s band disposition in `docs/automated-tests/RESULTS.md` (re-ruled
  2026-12-21 at 1452 lines) set its re-check trigger at any line added to the file, and named the
  world-to-map section as the seam to peel first. The section moved with `Spots`, the one caller of its
  `spw` conversion, and the map-point readers only `Spots` used. **No member is added or removed, and
  every answer is unchanged**: `WorldToMap` and `Spots` are on the same library table, with the same
  contracts (*Spots*, *World to map*), the same memo and the same one parse of `umaa` and `zbord`.
- **What a host owes.** Nothing in its code. A host whose tests load the library's files by name (rather
  than through the kit's `Loader.libKa0sFiles`, which reads `LibKa0sForever.xml`) adds
  `ForeverDBSpots.lua` after `ForeverDBLoad.lua`; without it the payload has neither `WorldToMap` nor
  `Spots`. A suite pinning `ForeverDB` 10, the key `10.4.3` or the `MODULES` set re-pins at 11,
  `11.4.3.1` and the four-file set.

## What changed at version 10.4.3: the load-time notice (`LN-LK-01`)

`ForeverDBCreatures.lua` moves 3 -> **4** and `ForeverDBLoad.lua` 2 -> **3**; `ForeverDB.lua` does not
move. No member is added or removed, and every answer is unchanged. Ka0sAddonsCommonTasks
`docs/2026-12-23-LOAD_NOTICES/`, item `LN-LK-01`: the owner's chat notice for load-time indexing,
through LibKa0s-Stepper-1.0 minor 2's announcer (resolved at call time, no floor).

- **`ForeverDBLoad.lua` 3**: the load frame announces the base load as the shared job `"foreverdb"`
  (at the idle moment or on a host's `RequestLoad`, including the base a Full ask loads first) and an
  idle ForeverDB_Full load as `"foreverdbFull"`. A Full asked for by a window's open is not load-time
  work and says nothing; a base another addon or a lookup loaded first is not announced (*The load
  scheduler*, *The load-time notice*).
- **`ForeverDBCreatures.lua` 4**: `PrepareIndexesStep` announces the stepped build as `"creatures"`
  (or `"creaturesRebuild"` when some index was already built, the rebuild after ForeverDB_Full came
  in), from the first step that finds work to the step that answers done, with the number of steps
  that did work (*The stepped build*, *The load-time notice*). `PrepareIndexes` and a lookup's own
  build are not announced.
- With no Announce host registered, each seam reads only the Active guard: no table, no closure, and
  the stepped build reads no extra stale list.

## What changed at version 10.3.2: `ItemSources`' kinds and `ItemSourceCounts` (`IR-LK-157`, LibKa0s#157)

Item Search's `itemShowColdMany` perf check measured 13 to 22 ms and 6.1 MB the first time it showed
an item with 300 sources, over the owner's 16 ms frame budget of 2026-12-19. The owner's ruling of
2026-12-21 (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, *#157*): `ItemSources(id,
{kinds = {...}})` reads part of an item's sources, `ItemSourceCounts(id)` gives the counts cheaply for
the tab labels, and Item Search builds a tab's rows when the tab is first opened.
`ForeverDB.lua` moves 9 -> **10**, a second move inside v1.138.0 (as `Widgets.lua` moved 24 -> 25
inside v1.90.0), because its public surface grew; the key moves to 10.3.2.

- **`ItemSources(id, opts)`**: `opts.kinds`, an array of names or a set, from `"creatures"`,
  `"objects"`, `"items"`, `"vendors"` and `"vendorInfo"`, builds only those kinds; a kind not asked is
  absent (nil) and its table is never read. Without `opts.kinds` the answer is exactly version 9's.
  See *Item sources*.
- **`ItemSourceCounts(id)`, new**: each kind's count, `worldMinLevel` and `origin`, with no row built
  and nothing sorted, nil exactly when `ItemSources(id)` is. See *Counting an item's sources*.
- Measured offline (`tests/perf.lua`, `fdbSources.*`, an invented item with 300 sources): the whole
  call 0.9 to 1.0 ms and 64,360 bytes, one kind (150 creatures) 0.2 ms and 26,360 bytes, the counts
  0.07 ms and 384 bytes. The library's call is a small share of the host's cold show; what #157 buys
  is that the host builds and draws the open tab's rows alone.

## What changed at version 9.3.2: the item-name index is stepped, and `IndexReady` (`IR-LK-156`, LibKa0s#156)

Item Search built its item-name index (`SearchItems`') in one frame of its own, some 45 ms offline,
over the owner's 16 ms frame and 5 ms step budgets of 2026-12-19. The owner's ruling of 2026-12-21
(Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, *#156*): item names join the stepped
index, and a search typed before the index is ready shows "Indexing..." and runs again when it is.
`ForeverDBCreatures.lua` moves 2 -> **3**, so the key moves to 9.3.2; the shell's `SearchItems` asks
the creature file which index to read through a private hook, inside `ForeverDB.lua` minor 9 (not yet
released, so its minor does not move again).

- **`itemNames`, a seventh index** (*The creature indexes*): the same lower-cased name index
  `SearchItems` always built over `item`, built by the stepped name index `npcNames` uses, and
  **first** in the stepped order, so the search box waits on no reverse index. `PrepareIndexes()`
  builds it too, and `IndexStatus()` names it.
- **`SearchItems` once a host steps** reads that index alone: it never builds one, answers the
  digits query's id row first as `SearchNPCs` does, and answers no name matches until the steps
  built it (see *Searching by name*). **Before a host steps, `SearchItems` is unchanged**: it builds
  its own index on first use, in combat too, as it always has; and a build of `itemNames` takes that
  index over rather than building a second copy, while `SearchItems` reads the one `PrepareIndexes()`
  built.
- **`IndexReady(name)`, new**: `ready, reason`, whether a lookup over an index answers from a whole
  one now; `false, "pending"` is the host's "Indexing..." (see *The stepped build*).
- **No new search entry point.** `SearchItems`, `SearchNPCs` and `SearchQuests` are already one
  search per group, so a host with a tab per group runs only the open tab's; the other tabs' counts
  come from the same members in a later frame (a `limit` bounds each answer).

## What changed at version 9.2.2: withdrawing an ask, and a failed Full load (`IR-LK-155`, LibKa0s#155)

Two gaps Ka0s TradeCraft hit while standing its ForeverDB use down to the shared idle load. The
owner's rulings of 2026-12-21 (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`) settle
both. `ForeverDB.lua` moves 8 -> **9** and `ForeverDBLoad.lua` 1 -> **2**, so the key moves to 9.2.2;
`ForeverDBCreatures.lua` is unchanged (it re-runs on the shell's new minor, as a paired file does).

- **`WithdrawLoad(host)`, new** (`ForeverDBLoad.lua` 2). A host that stands down before its
  `RequestLoad` ran (its feature turned off before the load) withdraws its asks, base and Full,
  keyed by the host name its `RequestLoad` gave: its waiters leave and are never told. When no
  waiter remains on a load and no host's `ScheduleLoad` wish for it is `"idle"`, the armed load (or
  the one waiting for combat's end) is canceled and its stepper hold released. **Withdrawing does
  not clear the host's `ScheduleLoad` wish**; a host changes that with `ScheduleLoad`. Answers
  `withdrawn, canceled`. See *The load scheduler*.
- **Each waiter is kept with its host.** `RequestLoad` records an ask with no `onDone` too, so a
  host's bare ask is withdrawn like any other; a waiter a minor-1 copy recorded is carried over with
  no host, and is never withdrawn.
- **`FullStatus()` answers `"failed"`** (`ForeverDB.lua` 9) once `LoadFull()` tried and kept a
  failure: the client's load reason, or `"reshaped"`. It answered `"available"` before, so a host
  offered a load that could not work. A combat refusal is never kept, so never `"failed"`.
  `Status().full` carries it, and `RequestLoad{ full = true }` now refuses with `false, "failed"`
  where it armed a load that answered the kept failure. See *ForeverDB_Full*.

## What changed at version 8.2.1: `vendorInfo`'s limit comes from `vlim` (`PL-LK-146`, LibKa0s#146)

`ForeverDB.lua` moves 7 -> **8**. No member is added or removed; one field's meaning moves and two
fields are added.

In ForeverDB's data `vendx[npc][item].s` is the **purchase stack**, how many one purchase gives
(ForeverDB ships `s = 200` on arrows and `s = 5` on water), and `vp[npc][item]` is `{ price, stack }`.
ForeverDB_Collector records each merchant row's limit only in `vlim[npc][item] = { count,
restockSeconds }`. Versions 5 to 7.1 read `s` as the vendor's stock limit, so every vendor row that
carried an `s` came back `limited = true, stock = <stack size>`. Version 7.1 recorded that as a known
limitation; `VendorItems` (7.1) already read the fields right.

- **`ItemSources`' and `ItemVendors`' `vendorInfo`** (**8**): `stock` is `vlim`'s count when 1 or
  more, `limited` is whether there is one, and the new `restock` is `vlim`'s seconds. The new `stack`
  is `vendx`'s `s`, else `vp`'s second field, when 1 or more. `price` is unchanged. Each table is
  ForeverDB_Full's entry where Full is loaded and has one, as before. See *Item sources*.
- **A contract change under an unchanged signature.** A vendor that sells an item in stacks and has
  no `vlim` row now answers `limited = false, stock = nil`, where 7.1 answered `limited = true,
  stock = <stack>`; a vendor with a `vlim` row answers its count, where 7.1 answered its stack or no
  limit at all. A host that read `limited` (Ka0s TradeCraft's `modules/Classify.lua`
  `unlimitedVendor`) gets the right category from here; one that showed `stock` as a count shows the
  real limit.
- **`VendorItems`** and every other member are unchanged.

## What changed at version 8.2.1: the load scheduler (`PL-LK-150`, LibKa0s#150)

A third file on the major, **`ForeverDBLoad.lua` minor 1**, paired on the shell's minor
(`__loadMinor`, `__loadShellMinor`) as `ForeverDBCreatures.lua` is, decides **when** ForeverDB and
ForeverDB_Full load, for every host at once. The key gains a third number (8.1.1; 8.2.1 with `ForeverDBCreatures.lua` 2, below). v1.137.0 is
unreleased, so the shell stays at 8.

- **New members:** `ScheduleLoad`, `RequestLoad`, `LoadMoment`, `LoadStats`, `LoadLine` and
  `LOAD_DELAY`. See *The load scheduler*.
- **`ForeverDB.lua` 8** measures the base load as `LoadFull()` measures Full's
  (`collectgarbage("count")` before and after, `debugprofilestop()` when the client has it, and
  which moment asked), and raises `LibKa0s-Stepper-1.0`'s `SkipFrame()` after either load, so no
  stepped work lands in a load's frame. `Available()` and `LoadFull()` stay the only callers of
  `LoadAddOn`; the scheduler calls them. `FullCost()` is unchanged.
- **The diagnostics report** (`LibKa0s-DebugLog-1.0`'s `DebugLogDiagnostics.lua` 18) prints
  `LoadLine()` under the `ForeverDB:` line once a host asked for a moment or a load was made.
- **Nothing changes for a host that does not ask.** A lookup still loads in its own call; nothing
  loads at login unless a host calls `ScheduleLoad`.
- **A base and a Full asked in one frame** (`PL-LK-R`): the base's load and Full's both fire in the
  next frame, and Full then sees the base loaded in that same frame and arms again for the next one,
  so the two never share a frame (the scheduler reads `GetTime()`, which the client keeps for a
  frame).

## What changed at version 8.2.1: no stepped build holds a step of its own (`PL-LK-R`)

`ForeverDBCreatures.lua` moves 1 -> **2**, so the key's second number moves: 8.2.1. No member is
added or removed, and every answer is unchanged. The owner's budget of 2026-12-19 is 5 ms a step, and
two builds still ran whole inside one `PrepareIndexesStep` call, some 7 ms each over the library's
large invented fixture (`tests/perf.lua`): the name indexes' sort of every id, and the shell's item
-> quests index.

- **The name indexes' sort** (`npcNames`, `questTitles`): while a step runs, the ids are sorted in
  runs of 256 and the runs merged a tick an entry, so a step yields inside the merge; built in one go
  (`PrepareIndexes()` or a lookup), it is one `table.sort` as before.
- **The shell's item -> quests index** is a stepped job too: `ForeverDB.lua`'s private builder takes
  the step's tick and yields between quests, where 7.1 gave it a step of its own. A step that
  finishes the six indexes goes on into it while its budget lasts, so a frozen clock builds all of it
  in one call (two before).
- **The cost**: the stepped build allocates some 0.8 MB more over the fixture (one run buffer and a
  merge buffer as long as the list); the largest step over the fixture fell from 7.4-8.1 ms to
  5.2-6.4 ms, the rest being a garbage-collector pause or a loop body that lands past the
  budget.

## What this major is

**ForeverDB** (<https://github.com/foreverfraddons/forever-db>, CurseForge `forever-db`) is a WoW
Forever data addon: QuestieDB, VMaNGOS, cMaNGOS and pfQuest merged and cross-checked, plus in-game
recordings. It carries what the client's own data (DB2) cannot: which creature drops an item and how
often, who sells it and for how much, where a creature or an object stands, who gives and ends a
quest, what a trainer teaches. It is a **LoadOnDemand** addon of some 12 MB (`ForeverDB`, global
`ForeverDB`), built as immutable `vYYYY.MM.DD.N` tags. Its tables are short names (`npc`, `item`,
`drop`, `spm`, ...) holding **positional** rows; its README's table list is the authority for what each
position means.

This major is the one place that knows those positions, the one place that decides **when** the
12 MB load happens, and the one place that answers plainly when ForeverDB is not there. A host never
reads `ForeverDB` itself (WowAddonStandards clients-§11).

**ForeverDB is optional for every player.** A host lists it in `## OptionalDeps` and MAY list it under
`.pkgmeta`'s `optional-dependencies`; it never lists it in `## Dependencies` or `required-dependencies`
(ForeverDB's own README asks consumers to require it; this collection deliberately does not). Without
it the host works unchanged, and the one feature that would read it says so where the player sees the
feature.

**Licensing.** ForeverDB's data is GPL-3.0; LibKa0s is MIT and vendored into every consumer. Nothing in
this library, its tests or the kit holds a row of ForeverDB. The kit's fake
(`tests/_kit/mock_foreverdb.lua`, kit revision 65) is invented data in ForeverDB's shape. The measured
numbers below are counts and percentages only, never a row.

## Lib-level surface

| Member | Kind | Since | Contract |
|---|---|---|---|
| `Available()` | function | 1 | `ok, reason` (exactly two values); from version 6 `false, "combat"`, not kept, for a load it would make in combat. See *When it loads*. |
| `IsLoaded()` | function | 1 | Whether the client has ForeverDB loaded now, by any addon (`C_AddOns.IsAddOnLoaded`). Never loads anything; not gated on the client. |
| `Status()` | function | 1 | A new `{ present, loaded, version, build, hash, full, fullCost, sources }` for the diagnostics report: `present` (the client knows the addon) and `loaded` are booleans, `version` is the TOC `Version` (readable unloaded; read only when `present`), `build` and `hash` are `meta`'s and only when loaded; from version 4 `full` is `FullStatus()`'s answer and `fullCost` a new copy of `FullCost()`'s (nil before this library loaded Full); from version 5 `sources` is `"full"` when `full` is `"loaded"`, else `"base"`. Never loads anything; not gated on the client. |
| `FullStatus()` | function | 4 | `"loaded"`, `"available"`, `"missing"`, `"disabled"`, `"client"` or `"base"`, and from version 9 `"failed"` after a failed `LoadFull()`. Never loads anything and never calls `Available()`. See *ForeverDB_Full*. |
| `LoadFull()` | function | 4 | `ok, reason` (exactly two values): the one `C_AddOns.LoadAddOn("ForeverDB_Full")`. See *ForeverDB_Full*. |
| `FullCost()` | function | 4 | A new `{ kb = n, ms = n \| nil }`, or nil before `LoadFull()` loaded Full. |
| `ScheduleLoad(d)` | function | 8.2.1 | `ok, reason`: records host `d.host`'s wish, `d.moment` (`"idle"`, the default, `"use"` or `"never"`) for the base and `d.full` for ForeverDB_Full, with `d.delay` seconds for idle; replaces that host's last wish. Raises on a bad descriptor. See *The load scheduler*. |
| `RequestLoad(d)` | function | 8.2.1 | `ok, how`: a hover's, key's or window's ask for the base (or Full, `d.full = true`) on the next safe frame; `d.onDone(ok, reason)` a frame after the load. `true, "loaded"`, `true, "pending"`, `true, "combat"`, or `false, reason`. See *The load scheduler*. |
| `WithdrawLoad(host)` | function | 9.2.2 | `withdrawn, canceled`: removes host `host`'s pending `RequestLoad` waiters (base and Full); when no waiter and no idle wish remain, cancels the armed load (never one the idle moment armed, nor a base a Full idle wish needs). Keeps the host's `ScheduleLoad` wish. Raises unless `host` is a non-empty string. See *The load scheduler*. |
| `LoadMoment(full)` | function | 8.2.1 | The strongest wish over every host: `"idle"`, `"use"` or `"never"`; `"use"` for the base and `"never"` for Full when no host asked. |
| `LoadStats()` | function | 8.2.1 | A new `{ moment, fullMoment, requests, fullRequests, base, full, loaded, fullLoaded, pending, waiting, combatWaits }`; `base` and `full` are `{ ms, kb, mb, via }` for each load this library made. Never loads anything. |
| `LoadLine()` | function | 8.2.1 | The one diagnostics line: `ForeverDB load: moment=idle (2 hosts); base 512 ms +128.0 MB (idle); Full not loaded`, or `ForeverDB load: nothing asked, nothing loaded`. Never loads anything. |
| `LOAD_DELAY` | number | 8.2.1 | `5`: the idle load's seconds after `PLAYER_ENTERING_WORLD` when no host gives a `delay`. |
| `Meta()` | function | 1 | A new `{ version, build, hash, counts }`, or nil when unavailable. `counts` is a new table of `meta.counts`' numeric entries. |
| `NPC(id)` | function | 1 | A new `{ id, name, subname, minLevel, maxLevel, rank, faction }`, or nil. `faction` is `"A"`, `"H"`, `"AH"` or nil. |
| `Item(id)` | function | 1 | A new `{ id, name, quality, requiredLevel, itemLevel, classID, subclassID, inventoryType, icon }`, or nil. |
| `Object(id)` | function | 3 | A new `{ id, name }`, or nil: nil for an id with no row, a row that is not a table, or a row whose name is not a non-empty string. See *Objects*. |
| `Quest(id)` | function | 1 | A new `{ id, title, level, minLevel, givers, enders }`, or nil. `givers` and `enders` are arrays (possibly empty) of `{ kind = "npc" \| "object", id }`. |
| `ItemSources(id[, opts])` | function | 1 | A new `{ creatures, objects, items, vendors, vendorInfo, worldMinLevel, origin }` (`vendorInfo` and `origin` since 5; `vendorInfo`'s limit from `vlim`, and its `restock` and `stack`, since 8), or nil when ForeverDB names no source at all. From 10.3.2 `opts.kinds` builds only the kinds named, the others absent, and the answer is nil when none of them has a row and there is no world drop. See *Item sources*. |
| `ItemSourceCounts(id)` | function | 10.3.2 | A new `{ creatures, objects, items, vendors, vendorInfo, worldMinLevel, origin }` whose five kinds are counts, the lengths `ItemSources(id)`'s arrays would have; nil exactly when `ItemSources(id)` is. Builds no row, sorts nothing, reads no `vendx`, `vp` or `vlim` entry. See *Counting an item's sources*. |
| `ItemVendors(id)` | function | 7 | A new `{ vendors, vendorInfo, origin }`: `ItemSources`' `vendors` and `vendorInfo`, and `"full"` or `"base"` for the `vend` row alone; nil when the id is bad, ForeverDB is unavailable or it names no vendor. Never reads `drop`, `odrop`, `idrop` or `world`. See *An item's vendors alone*. |
| `VendorPrice(itemID)` | function | 1 | `price, npcID` (copper; exactly two values): the lowest price any vendor of the item was seen asking, across `vendx` and `vp` from version 4, or `nil, nil`. |
| `VendorPriceAt(npcID, itemID)` | function | 4 | `price, origin` (copper; exactly two values): `vendx[npc][item].p` (origin `"vendx"`), else `vp[npc][item][1]` (origin `"vp"`), else `nil, nil`. See *Vendor prices*. |
| `Spots(kind, id)` | function | 1 | `spots, origin`: a new `{ [uiMapID] = { { x = 0..1, y = 0..1 }, ... } }` and, from version 4, the table it came from (`"spz"`, `"spm"` or `"spw"`); or nil. `kind` is `"npc"` or `"object"`. From 11.4.3.1 defined in `ForeverDBSpots.lua`, unchanged. See *Spots*. |
| `WorldToMap(continent, worldX, worldY)` | function | 4 | `uiMapID, x, y` (x and y on 0..1), or nil. Pure: reads `umaa` and `zbord`, no client map API. From 11.4.3.1 defined in `ForeverDBSpots.lua`, unchanged. See *World to map*. |
| `TrainerSpells(npcID)` | function | 1 | A new `{ [spellName] = { cost = copper, level = n } }`, or nil. |
| `IsToy(itemID)` | function | 11.4.3.1 | `true` when ForeverDB's `toy` table (the base's, else ForeverDB_Full's while it is loaded and the base has none) lists the item, else `false`; never nil. See *Toys*. |
| `SearchItems(query, limit)` | function | 2 | A new array of at most `limit` (default 50) new `{ id, name, quality, icon, requiredLevel }`, `{}` when nothing matches. See *Searching by name*. |
| `QuestsForItem(itemID)` | function | 2 | A new array, by quest id, of new `{ id, title, level, minLevel, races, classes, preQuests }`: the quests with the item among their objectives. `{}` when none. See *Quests for an item*. |
| `QuestsSourcingItem(itemID)` | function | 7 | `QuestsForItem`'s rows, for the quests whose **source item** (`qx` position 18) is the item: the item the quest hands the player at its accept and is carried to the turn-in. `{}` when none. See *Quests whose source item it is*. |
| `RewardFrom(itemID)` | function | 2 | A new array of new `{ id, title, level }`: the quests that reward the item, in `rew`'s order, once each. `{}` when none. |
| `StartsQuest(itemID)` | function | 2 | A new `{ id, title, level }`: the quest the item starts, or nil. |
| `SkinnedFrom(itemID)` | function | 2 | A new array of new `{ id, name, chance }`: the creatures the item is skinned from, most likely first as `ItemSources` sorts. `{}` when none. |
| `DropsOf(npcID)` | function | 7.1 | `rows, origin`: a new array of new `{ id, chance, name, quality }` (and `seen`, `looted` where known, from 12.5.3.1.1.1), what the creature drops, most likely first, and `"full"` or `"base"`; `{}, nil` when no answer can be given. See *The creature indexes* and *Drops, skins and stock*. |
| `SkinsInto(npcID)` | function | 7.1 | `rows, origin`, as `DropsOf` without `seen` and `looted`, from the reversed `skin` table. |
| `VendorItems(npcID)` | function | 7.1 | `rows, origin`: a new array, by item id, of new `{ id, name, quality, price, priceOrigin, stack, limited, stock, restock }`. See *Drops, skins and stock*. |
| `QuestsOf(npcID)` | function | 7.1 | A new array of new `{ id, title, level, minLevel, races, classes, preQuests, flags, relation, items }`, one per quest and relation (`"gives"`, `"ends"`, `"kill"`, `"drop"`). `{}` when none. See *Quests of a creature*. |
| `SearchNPCs(query, limit)` | function | 7.1 | `SearchItems` over creature names: a new array of new `{ id, name, subname, minLevel, maxLevel, rank }`. |
| `SearchQuests(query, limit)` | function | 7.1 | `SearchItems` over quest titles: a new array of new `{ id, title, level, minLevel }`. |
| `Services(npcID)` | function | 7.1 | A new `{ letters, vendor, repair, innkeeper, trainer, banker, auctioneer, stable, flight, questgiver }`, or nil. See *One creature's rows*. |
| `Rare(npcID)` | function | 7.1 | A new `{ rank, minLevel, maxLevel, zones, spawns, sightings, gap, items }`, or nil. |
| `Money(npcID)` | function | 7.1 | A new `{ average, smallest, largest, kills }` (copper), or nil. |
| `ItemPrice(itemID)` | function | 7.1 | A new `{ buy, sell }` (copper), or nil. |
| `Trains(npcID)` | function | 7.1 | A new `{ kind, class, need, origin, spells }`, or nil. See *What a trainer teaches*. |
| `RecipeTaught(spellID)` | function | 12.6.3.1.1.2 | A new `{ skillLine, skill, trainers, items }`, or nil. See *Who teaches a recipe*. |
| `QuestInfo(questID)` | function | 7.1 | `Quest(id)`'s answer with `races`, `classes`, `preQuests`, `flags`, `objectives` and `rewards`; nil when `Quest` answers nil. See *One quest in full*. |
| `PrepareIndexes()` | function | 7.1 | `ok, reason` (exactly two values): builds every creature index now; `false, "combat"` in a combat lockdown, `false, <Available()'s reason>` when ForeverDB cannot be read. |
| `PrepareIndexesStep(budgetMs)` | function | 7.1 | `done, reason` (exactly two values): advances the index builds by about `budgetMs` (default 4) of work; `true, nil` once all are built for the tables read now, else `false, "pending"`, `"combat"`, `"unloaded"` or `<Available()'s reason>`. Never loads ForeverDB. The first call opts the host in: no lookup builds from then on. See *The stepped build*. |
| `IndexStatus()` | function | 7.1 | `indexes, overall`: a new `{ [name] = { built, current, pending, ms, kb, rows, origin, steps, how } }` (`how` from 12.5.3.1.1.1) for the six indexes (seven from 9.3.2, `itemNames` added), and a new `{ pending, stepping }`. Never loads or builds. |
| `UseIndexStore(store)` | function | 12.5.3.1.1.1 | Keeps the base's indexes in `store`, a table of the host's SavedVariables; nil, or anything that is not a table, for none. Answers nothing, loads nothing. The last call wins. Defined in `ForeverDBStore.lua`. See *Saved indexes*. |
| `Readable()` | function | 12.5.3.1.1.1 | `true` when ForeverDB is loaded and readable now, else `false`. Never loads it. This member and the four below are defined in `ForeverDBSources.lua`. See *Source rows*. |
| `DescribeSources(itemOrSources[, opts])` | function | 12.5.3.1.1.1 | `rows, dropped` (exactly two values): an item's drop sources as new `{ kind, id, ids, name, named, chance, minLevel, maxLevel, rank, seen, looted }`, most likely first, and a new `{ unnamed = n, test = n }`. |
| `MergeNamedObjects(rows)` | function | 12.5.3.1.1.1 | A new list of new rows, the object rows that share a name as one with `ids`. |
| `IsTestSource(name)` | function | 12.5.3.1.1.1 | Whether a source's name is test or dev data: `true` or `false`. |
| `ChanceText(chance)` | function | 12.5.3.1.1.1 | A chance as text (`12.6%`, `0.02%`, `<0.01%`), or nil for an unknown rate. |
| `IndexReady(name)` | function | 9.3.2 | `ready, reason` (exactly two values): `true, nil` when a lookup over index `name` answers from a whole index now (or none of its tables is there); `false, "pending"` once a host steps and before the steps built it; `false, "unbuilt"` before a host steps and before a build; `false, "unknown"` for a name `IndexStatus()` does not list; `false, <reason>` when ForeverDB cannot be read without a load. Never loads or builds. See *The stepped build*. |

`MAJOR`, `MINOR` and `MODULES` are the usual bookkeeping and are not listed in the member manifest.
From version 7.1, `__fdbKit` (the shell's private readers), `__creaturesMinor`,
`__creaturesShellMinor` and `__resetCreatures` are private too: a host never reads or calls them.
From version 9.3.2 so is `__itemNamesIndex`, the hook through which the shell's `SearchItems` asks
which item-name index to read.
From version 8.2.1 so are `__loadMinor`, `__loadShellMinor`, `__loadState`, `__loadFrame`, `__loadVia`,
`__onLoadEvent`, `__onLoadIdle` and `__resetLoad` (the scheduler's state, its event frame and its
reset, which `__reset()` calls).
From version 11.4.3.1 so are `__spotsMinor`, `__spotsShellMinor` and `__resetSpots` (the parsed map
geometry and the `spw` memo, now `ForeverDBSpots.lua`'s, which `__reset()` forgets through it).
From version 12.5.3.1.1.1 so are `__storeMinor`, `__storeShellMinor`, `__indexStore` (what the creature lookups
call to read and write a part) and `__resetStore`, which forgets the store without emptying it, and
`__sourcesMinor` and `__sourcesShellMinor`.
`__reset()` forgets the cached `Available()` answer and, from version 2, the two session indexes, and
from version 4 the kept `LoadFull()` answer, its cost, the parsed map geometry and the `spw` memo; it
is private, for tests, and a host never calls it.

## When it loads

`Available()` answers the first of these that applies, and keeps the answer for the session, except
`"combat"` (row 3), which is never kept:

| # | Answer | When |
|---|---|---|
| 1 | `false, "client"` | The client is not WoW Forever (Compat's `IsForever`, read at call time; without Compat, not Forever) |
| 2 | `false, "missing"` | The client does not know the addon (`C_AddOns.DoesAddOnExist`, else `GetAddOnInfo`'s `MISSING` reason), or there is no `C_AddOns` |
| 3 | `false, "combat"` | **Since 6.** It is not loaded and `InCombatLockdown()` (read bare, at call time) answers true: nothing loads, and the next call tries again |
| 4 | `false, <reason>` | It was not loaded, and `C_AddOns.LoadAddOn("ForeverDB")` failed: the client's own reason (`"DISABLED"`, `"DEP_MISSING"`, ...), or `"failed"` when it gave none |
| 5 | `false, "reshaped"` | It loaded, but the `ForeverDB` global is not a table |
| 6 | `true, nil` | Otherwise |

- **The first lookup is what loads.** Every lookup calls `Available()` first, and `Available()` is the
  only place this library calls `C_AddOns.LoadAddOn("ForeverDB")`: once a session, and only when the
  addon is not already loaded (another addon, Command Center for one, may have loaded it). Loading the
  library loads nothing; neither do `IsLoaded()`, `Status()`, `FullStatus()` or the diagnostics
  report. **Neither load runs in combat** (from version 6 for the base addon): a lookup in combat
  before the first load answers nothing, and the first call out of combat loads. **ForeverDB_Full
  loads only when a host calls `LoadFull()`**, never from a lookup (see *ForeverDB_Full*).
- **A load costs some 0.5 s and 128 MB in one frame** (Full some 0.85 s and 210 MB; measured
  2026-12-18), so from version 8.2.1 a host asks the scheduler for a moment the player cannot feel
  (`ScheduleLoad`, idle by default) or for the next safe frame (`RequestLoad`), rather than making its
  first call where the player asked for the feature; it records the memory in its perf ceiling
  (WowAddonStandards clients-§11). See *The load scheduler*.
- On any answer but `true`, every version 1 lookup answers nil (`VendorPrice` answers `nil, nil`);
  the version 2 lookups answer `{}`, and `StartsQuest` nil; version 3's `Object` answers nil (see
  *Degradation*).
- **The session indexes are built at the first call that needs them**, not at the load: a host that
  wants the cost off a hover makes one `SearchItems` and one `QuestsForItem` call where it loads.

## The load scheduler

**Since 8.2.1** (`ForeverDBLoad.lua` 1, LibKa0s#150). The owner's ruling of 2026-12-19: the base
loads in idle time a few seconds after login, out of combat, once a session shared across every
addon. The scheduler is that moment; `Available()` and `LoadFull()` still make the load.

```lua
local F = LibStub("LibKa0s-ForeverDB-1.0", true)
-- OnEnable (before PLAYER_ENTERING_WORLD): the host's wish, from its own setting.
if F and F.ScheduleLoad then
  F.ScheduleLoad{ host = "Ka0s Item Search", moment = "idle", full = "use" }   -- each "idle"|"use"|"never"
end
-- A hover that finds the base not loaded: ask, never load in the hover's frame.
if not F.IsLoaded() then
  F.RequestLoad{ host = "Ka0s Item Search", onDone = function(ok) if ok then refreshTooltip() end end }
end
```

| Moment | What happens |
|---|---|
| `"idle"` (the default) | `LOAD_DELAY` (5) seconds after `PLAYER_ENTERING_WORLD` (the shortest `delay` a host gave), or after the wish when the world was already entered. The timer's frame only arms the load: it takes `Stepper.Hold("ForeverDB")` and the load runs on the next frame, which then releases it (skipping that frame for every stepper). In combat it waits for `PLAYER_REGEN_ENABLED` and arms on the frame after. Once a session: a later loading screen or a later host arms nothing. |
| `"use"` | Nothing at login. The host's `RequestLoad` loads on the next safe frame; a lookup called first still loads in its own call, as before. |
| `"never"` | This host never triggers a load: no idle timer for it, and its `RequestLoad` answers `false, "never"`. Another host's idle wish still loads. |

- **The strongest wish wins**, idle over use over never (`LoadMoment()`), over every host that called
  `ScheduleLoad`; LibStub shares the one major, so two addons never each pay for a load. A host
  calling again replaces its own wish, and an idle timer no host wants any more is canceled.
- **ForeverDB_Full keeps the host's own policy** (`d.full`): `"idle"` loads Full on a frame after the
  idle base, never in the base's frame; `"use"` and `"never"` arm nothing, and
  `RequestLoad{ full = true }` loads it through the same gate and frame rules (the base first, in a
  frame of its own, when it is not loaded). `LoadFull()` called directly behaves as before.
- **Never in the caller's frame, never in the load's frame for the host.** `RequestLoad` arms a
  `C_Timer.NewTimer(0)` handle and answers; its `onDone(ok, reason)` runs a frame after the load, so a
  host's index build or repaint never lands on the load. Several asks share one pending load. A
  raising `onDone` reaches `geterrorhandler()` and costs no other host its call.
- **Withdrawing** (from 9.2.2, LibKa0s#155). `WithdrawLoad(host)` is for a host that stands down
  before its ask ran, its feature turned off say: it takes the host name its `RequestLoad` gave and
  removes that host's waiters on the base and on Full, an ask with no `onDone` included, and none of
  them is told. When no waiter remains on a load and the idle moment does not want it, the armed
  load is canceled (its timer canceled, its stepper hold released) or, waiting for combat's end, it
  is dropped and `PLAYER_REGEN_ENABLED` unheard once nothing else waits. An idle wish, the host's
  own or another's, keeps the load: the idle moment would load it anyway. For the base that
  includes a Full idle wish (Full's idle load chains on the base's), and a load the idle moment
  itself armed is never canceled, whatever the moments read now (IR-LK-REV). **The host's
  `ScheduleLoad` wish is kept**; a host that wants no idle load any more says so with
  `ScheduleLoad{ host, moment = "use" }` or `"never"`. Answers `withdrawn` (the host had a pending
  ask) and `canceled` (a load was canceled). A host that asks again later simply calls
  `RequestLoad`.

  ```lua
  -- the feature's toggle turned off, before the load came:
  if F and F.WithdrawLoad then F.WithdrawLoad("Ka0s TradeCraft") end
  ```
- **Refusals.** Off WoW Forever `ScheduleLoad` and `RequestLoad` answer `false, "client"`, with
  ForeverDB not installed `false, "missing"`, after a failed load Available()'s kept reason, and for
  Full FullStatus()'s answer; nothing is armed. `ScheduleLoad` records the wish either way.
- **What each load cost.** `LoadStats()` answers each load this library made, base and Full: `ms`
  (nil with no `debugprofilestop`), `kb` and `mb` (the Lua heap it added), and `via` (`"idle"`,
  `"use"` or `"lookup"`), with the wishes, what is pending or waiting for combat, and `combatWaits`.
  `LoadLine()` is the one line for `/x diagnostics`; the library's diagnostics report prints it on
  its own once there is something to say.
- **One event frame**, made at file load: it hears `PLAYER_ENTERING_WORLD` until it first fires, and
  `PLAYER_REGEN_ENABLED` only while a load waits for combat's end.

## The load-time notice

**Since 10.4.3** (`ForeverDBLoad.lua` 3, `ForeverDBCreatures.lua` 4, `LN-LK-01`). The scheduler's load
frame and `PrepareIndexesStep` are the seams for LibKa0s-Stepper-1.0's load-time announcer (its version
2 document, *The load-time announcer*). Each job is shared: announced once, by the first registered
Announce host whose `shared` lists it and whose `enabled()` answers true, however many hosts wished the
load or step the build. A host calls nothing for them.

| Job key | Begun | Ended (dropped) |
|---|---|---|
| `foreverdb` | In the load frame, just before the scheduler's `Available()` loads the base: at the idle moment, on a host's `RequestLoad`, or ahead of a Full ask. Not when the base is already loaded (another addon, or a lookup's own load) | Just after, when it answered true (dropped when it did not) |
| `foreverdbFull` | In the load frame, before `LoadFull()`, **only when the idle moment loads Full** (a host's `full = "idle"`). A Full asked for by a window's open is not load-time work | Just after, the same way |
| `creatures` | At the first `PrepareIndexesStep` (out of combat, ForeverDB loaded) that finds an index or the item -> quests index stale, when no index was built yet | At the step that answers `true, nil`, with `steps`, the calls that did work, the last included |
| `creaturesRebuild` | The same, when some index was already built (the rebuild after ForeverDB_Full came in, or a swapped table) | The same |

The load runs in one frame, so its `Begin` and `End` fall in the same frame and the host's summary names
it with no start line of its own (`Indexing done: ForeverDB 0.52 s`); the creature build's steps span
many frames and got the start line (`Indexing: ForeverDB, creatures...`) under Stepper 2; from Stepper 3
(v1.140.1, `LN-LK-02`) no job gets a start line and the host sees the end line alone. When `Begin` found no host
to attribute the creature job to, the cycle is not retried until it is done.

## The field mapping

| Member | ForeverDB table and positions |
|---|---|
| `NPC` | `npc[id] = { name, sub, minLv, maxLv, rank }` → `name`, `subname`, `minLevel`, `maxLevel`, `rank`; `nfac[id]` → `faction` |
| `Item` | `item[id] = { name, quality, reqLevel, itemLevel, class, subclass, inventoryType, icon, ... }` → `name`, `quality`, `requiredLevel`, `itemLevel`, `classID`, `subclassID`, `inventoryType`, `icon`. The positions past the icon (allowable classes, required skill and rank, allowable races, faction and reputation) are not read in this version. |
| `Object` | `obj[id] = { name, ... }` → `name`; the positions past the name are not read in this version |
| `Quest` | `quest[id] = { title, level, minLevel }`; `qg[id]` and `qe[id] = { "c<id>", "o<id>", ... }` → `givers`, `enders` (`c` a creature, `kind = "npc"`; `o` an object, `kind = "object"`; any other entry skipped) |
| `ItemSources` | `drop[id]`, `odrop[id]`, `idrop[id] = { sourceId, chancePer10000, ... }`; `vend[id] = { npcId, ... }`; `world[id]`. `chance` is the per-10000 figure over 10000, and nil (the rate unknown) unless it is above 0 and at most 10000. From version 5 the four source rows are ForeverDB_Full's where Full is loaded and has one (`world` is the base's); `vendorInfo`'s `price` is `VendorPriceAt`'s; from version 8 its `stock` and `restock` are `vlim[npc][item] = { count, restockSeconds }` and its `stack` is `vendx[npc][item].s`, else `vp[npc][item][2]` (versions 5 to 7.1 took `vendx`'s `s` for `stock`); from 12.5.3.1.1.1 `seen` and `looted` are the base's `seenq["c<id>" \| "o<id>" \| "i<id>"][item] = { seen, looted }`, else `seen`'s |
| `ItemSourceCounts` | `drop[id]`, `odrop[id]`, `idrop[id]` (the pairs whose source is an id, counted), `vend[id]` (the entries that are ids, counted) and `world[id]`, each source row Full's where Full is loaded and has one, as `ItemSources`' are; no `vendx`, `vp` or `vlim` entry |
| `ItemVendors` | `vend[id]`, then `vendx`, `vp` and (from version 8) `vlim` for each vendor, exactly as `ItemSources`' `vendors` and `vendorInfo` (the same reader); Full's `vend` row where Full is loaded and has one |
| `VendorPrice` | `vend[item]` × `VendorPriceAt(npc, item)` for each vendor |
| `VendorPriceAt` | `vendx[npc] = { [item] = { p = price, s = stack, r = { requirement, ... }, u = usable } }` → `p` (`s` is the purchase stack, how many one purchase gives: ForeverDB ships `s = 200` on arrows and `s = 5` on water. `ItemSources`' `vendorInfo` read it as a stock limit in versions 5 to 7.1, a misreading fixed in version 8, where it is `vendorInfo`'s `stack`; see *Item sources*. `r` and `u` are not read); each entry ForeverDB_Full's where Full is loaded and has one, from version 5; else `vp[npc][item] = { price, stack }` → `price`. A price that is not a number, or is negative, is no answer from that table |
| `Spots` | ForeverDB_Full's `spz[key]` (when loaded), else `spm[key]`, both `{ [uiMap] = { x, y, x, y, ... } }` on 0..1000 with `key` `"c<id>"` or `"o<id>"` → each pair becomes a named point `{ x = x / 1000, y = y / 1000 }`, a pair with either value outside 0..1000 skipped; else `spw[key] = { { continent, worldX, worldY, worldX, worldY, ... }, ... }` (a list of runs), each point through `WorldToMap` |
| `WorldToMap` | `umaa[assignment] = { uiMap, continent, areaID, uiMinX, uiMinY, uiMaxX, uiMaxY, minX, minY, minZ, maxX, maxY, maxZ }` (positions 10 and 13, the Z bounds, are not read); `zbord[areaID] = { c = continent, m = { { x, y, x, y, ... }, ... } }` on the zone's 0..1000 map scale |
| `FullStatus`, `LoadFull` | `C_AddOns.DoesAddOnExist`, `GetAddOnInfo`, `IsAddOnLoaded` and `LoadAddOn` for `"ForeverDB_Full"`; the `ForeverDBFull` global |
| `TrainerSpells` | `trn[npc] = { [spellName] = { cost, level, ... } }` → named fields `{ cost = cost, level = level }` |
| `IsToy` | `toy[item] = 1` → `true` when the entry is a number or `true`, else `false` |
| `Meta` | `meta = { build, hash, counts, ... }` and the TOC `Version` |
| `SearchItems` | `item[id]` positions 1 (name), 2 (quality), 3 (required level) and 8 (icon) → `name`, `quality`, `requiredLevel`, `icon` |
| `QuestsForItem` | `qx[quest] = { raceMask, classMask, preQuestsA, preQuestsB, ..., [10] = { itemId, ... }, ..., [18] = sourceItemId, ... }` → `races`, `classes`, `preQuests` (positions 3 and 4 merged, each read on its own), indexed by position 10; `quest[id]` → `title`, `level`, `minLevel` |
| `QuestsSourcingItem` | `qx` as `QuestsForItem`, indexed by position 18 (the source item: one id; a list of ids is read too) instead of position 10 |
| `RewardFrom` | `rew[item] = { questId, ... }`; `quest[id]` → `title`, `level` |
| `StartsQuest` | `start[item] = questId`; `quest[id]` → `title`, `level` |
| `SkinnedFrom` | `skin[item] = { npcId, chancePer10000, ... }` (flat pairs, scaled as `ItemSources`' are; ForeverDB_Full's row where Full is loaded and has one, from version 5); `npc[id]` position 1 → `name` |
| `DropsOf`, `SkinsInto` | `drop` and `skin` reversed: each `[item] = { npcId, chancePer10000, ... }` pair becomes the creature's `{ id = item, chance }`, scaled as `ItemSources`' are; ForeverDB_Full's row for an item replaces the base's while Full is loaded; `item[id]` positions 1 and 2 → `name`, `quality`; on `DropsOf` alone `seenq["c<id>"][item]`, else `seen`'s → `seen`, `looted` |
| `VendorItems` | `vend[item] = { npcId, ... }` reversed (Full's row first), with the keys of `vp[npc]`, `vendx[npc]` and `vlim[npc]`; price as `VendorPriceAt`, else `iprice[item][1]`; `vendx[npc][item].s`, else `vp[npc][item][2]` → `stack`; `vlim[npc] = { [item] = { count, restockSeconds } }` → `stock`, `restock` |
| `QuestsOf` | `qg` and `qe` reversed (`"c<id>"` entries only); `qx[quest][8] = { npcId, ... }` reversed → `"kill"`; the creature's `DropsOf` items through `QuestsForItem`'s index over `qx` position 10 → `"drop"`; `quest`, `qx` 1 to 4 as `QuestsForItem`; `qflag[quest]` (letters) and `qgone[quest]` → `flags` |
| `SearchNPCs` | `npc[id]` positions 1 to 5 → `name`, `subname`, `minLevel`, `maxLevel`, `rank` |
| `SearchQuests` | `quest[id]` positions 1 to 3 → `title`, `level`, `minLevel` |
| `Services` | `nsvc[npc]`, a string of letters |
| `Rare` | `rarenpc[npc] = { r, lv = { min, max }, z = { [uiMap] = spawns }, n, gap, i = { itemId, ... } }` |
| `Money` | `gold[npc] = { average, smallest, largest, kills }` |
| `ItemPrice` | `iprice[item] = { buy, sell }` |
| `Trains` | `trainer[npc] = { t, cl, need, s = { [spellId] = { cost, skillLine, skillValue, level } } }`; `recipe[spell].m` → `makes`; ForeverDB_Full's `spell[id].n` → `name`; else `trn` through `TrainerSpells` |
| `RecipeTaught` | `recipe[spell] = { s = skillLine, l = learnAt, t = { npcId, ... }, i = { itemId, ... } }`; `npc` and `nfac` through `NPC` → a trainer's `name`, `subname`, `faction` |
| `QuestInfo` | `Quest`'s tables; `qx[quest]` positions 1 to 4 and 8 to 10; `qflag`, `qgone`; `qrw[quest] = { money, xp, { choiceItem, ... }, { fixedItem, ... } }` |

A table this version does not read (`spf`, Shortest Path Forever's data, among them) is simply not
reached. Of ForeverDB_Full, version 5 reads `spz`, `drop`, `odrop`, `idrop`, `vend`, `skin`, `vendx` and `vp`,
and version 7.1 adds `iprice`, `gold`, `nsvc`, `rarenpc`, `trainer`, `vlim`, `qrw` and `spell`, each
Full's row where Full is loaded and has one (the creature lookups' rule is the source lookups' rule);
ForeverDB_Locales is not read.

## Spots

`Spots(kind, id)` answers `spots, origin`. The order is:

1. **`ForeverDBFull.spz[key]`**, when ForeverDB_Full is loaded (its global is a table). Same shape as
   `spm`. It held 16536 keys at ForeverDB v2026.11.25.48 against `spm`'s 5000.
2. **`ForeverDB.spm[key]`**, the base slice, read as version 3 read it.
3. **`ForeverDB.spw[key]`**, world coordinates (15877 keys at v2026.11.25.48), each point converted on
   its own by `WorldToMap` and grouped under the map it lands on. A point that lands on no map, or off
   0..1 there, is skipped; if none converts, this table gives no answer.

A table whose row gives no usable point is passed over for the next, so a malformed `spz` row falls
to `spm`. The answer is always a fresh table. The converted `spw` answer is **memoized per key for the
session**, kept with the `spw` table and the parsed geometry it was built from (a swapped table is
converted afresh), and each call hands out a deep copy. The first `spw` answer of a session also parses
`umaa` and `zbord` once.

## World to map

`WorldToMap(continent, worldX, worldY)` answers `uiMapID, x, y`, or nil. It reads only ForeverDB's
`umaa` (61 rows at v2026.11.25.48) and `zbord` (48 of those rows have one), and no client map API, so it
works headless and needs no probe. **The conversion**, for a `umaa` row whose continent matches and
whose world region holds the point (`minX ≤ worldX ≤ maxX`, `minY ≤ worldY ≤ maxY`):

```
u = (maxY − worldY) / (maxY − minY)        -- world Y runs east to west; map x runs west to east
v = (maxX − worldX) / (maxX − minX)        -- world X runs south to north; map y runs north to south
x = uiMinX + u · (uiMaxX − uiMinX)
y = uiMinY + v · (uiMaxY − uiMinY)
```

**Which map, when several regions hold the point.** Zone rectangles overlap, so of the rows that hold
it, smallest world area first:

1. the first whose `zbord` polygons (for its `areaID`, on its continent) hold `(x · 1000, y · 1000)`,
   by the even-odd rule;
2. otherwise the smallest that has no `zbord` entry, normally the continent's own map, so the point is
   still at the right place in the world;
3. otherwise nil.

A `umaa` row with a field the conversion needs missing or not a number, a whole-number continent below
0, or an empty world or map range is skipped. A `zbord` polygon with fewer than three points or a value
that is not a number is skipped, and a `zbord` entry whose `c` names another continent is not read; a
zone with no usable polygon is treated as having no `zbord` entry.

**Measured offline** at ForeverDB v2026.11.25.48 (the client folder read-only, from a scratch script in
no repo), over the 1517 keys that are in both `spm` and `spw`, converting each key's `spw` with its
`spm` row hidden:

| Measure | Value |
|---|---|
| The map holding most converted points is one of `spm`'s maps | 1428 keys (94.1%); another map on 88; no map on 1 |
| Each `spm` point to the nearest converted point on the same map | median 0.89% of the map's width, p90 2.53% (9892 points) |
| Each converted point to the nearest `spm` point on the same map | median 1.53%, p90 12.77% (33480 points; `spw` holds spawns the capped `spm` slice leaves out) |
| The same, with the map's x and y swapped | median 16.73%: the axis order above is the right one |
| `spw` keys with no `spm` row | 14360, of which 11637 convert |
| Time, cold memo, Lua 5.1 `os.clock` | 0.24 s over the 1517 shared keys, 0.38 s over the 14360 others |

The planning recon (that bundle's `inputs/RECON.md`) measured 93.4% agreement and a 0.31% median by a
method it does not spell out; the numbers above are this version's own, by the method in the table. A
point near a zone border can land on the neighbor's map or the continent's (about 6% of the measured
keys), and it is still at the right place in the world.

## Vendor prices

- `VendorPriceAt(npcID, itemID)` answers `price, origin`: `vendx[npc][item].p` (`"vendx"`), else
  `vp[npc][item][1]` (`"vp"`), else `nil, nil`. Copper.
- `VendorPrice(itemID)` takes the lowest `VendorPriceAt` price across every vendor in `vend[item]`; the
  first vendor in `vend`'s order still wins a tie. Its returns are version 1's.
- From version 5, while ForeverDB_Full is loaded, each `vendx` and `vp` entry and the `vend` row are
  Full's where Full has one, else the base's; the origin still names the table.
- Both tables are sparse: at v2026.11.25.48 `vendx` holds 6 vendors and 60 entries, `vp` 32 vendors and
  443 entries. A host that wants a price for every vendor records what the merchant window shows.

## ForeverDB_Full

ForeverDB_Full is a LoadOnDemand companion addon (global `ForeverDBFull`, some 20 MB of Lua in seven
files) holding the uncapped database. Version 4 reads its `spz` once it is loaded, and version 5 its
source rows too (*Item sources*, *Vendor prices*); **the library never decides when to load it**.
That is the host's policy.

**"Loaded" for the source lookups** is `FullStatus()`'s `"loaded"`: the client reports
ForeverDB_Full loaded and `ForeverDBFull` is a table, whoever loaded it. Each lookup then takes
Full's row for that table and key where it is a table, and the base's where Full has none, or where
Full's table or row is not a table; a Full row replaces the base's whole, it is not merged with it.

`FullStatus()` answers the first that applies, and never loads anything:

| Answer | When |
|---|---|
| `"client"` | Not WoW Forever |
| `"loaded"` | The client has ForeverDB_Full loaded and `ForeverDBFull` is a table |
| `"missing"` | The client does not know ForeverDB_Full (`DoesAddOnExist`, else `GetAddOnInfo`'s `MISSING`) |
| `"base"` | The base ForeverDB is not available: the client does not know it, `GetAddOnInfo` gives Full a `DEP_*` reason, or `Available()` has already answered false |
| `"failed"` | **Since 9.** `LoadFull()` tried and kept a failure: the client's load reason, or `"reshaped"`. Kept for the session, as `LoadFull()`'s answer is; a combat refusal is never kept, so never `"failed"` |
| `"disabled"` | `GetAddOnInfo` says Full is not loadable, for any other reason (`DISABLED`, `INTERFACE_VERSION`, ...) |
| `"available"` | Otherwise: installed and loadable (`DEMAND_LOADED`) |

`LoadFull()` answers `ok, reason`:

1. `false, "combat"` while `InCombatLockdown()` answers true. **Not kept**: a later call tries again.
2. `false, "client"` off WoW Forever.
3. `false, "base"` unless `Available()` answers true (this call may load the base addon, as any lookup
   does).
4. `false, "missing"`, `"disabled"` or `"base"` as `FullStatus()` reports.
5. Otherwise it loads, once a session, and keeps the answer: `true, nil`; the client's load reason
   (`"failed"` when it gives none); or `false, "reshaped"` when `ForeverDBFull` is still not a table.
   When another addon already loaded Full, nothing loads and the answer is `true, nil`.

**The load is measured**: `collectgarbage("count")` before and after (KB), and `debugprofilestop()`
before and after (ms) where the client has it. `FullCost()` answers a fresh `{ kb, ms }` after a load
this library made (a reshaped one included), and nil before one or when another addon loaded Full.
`Status()` carries the same as `full` and `fullCost`, and from version 5 `sources`: `"full"` while
`full` is `"loaded"`, else `"base"`.

## Item sources

`ItemSources(id)` answers:

- `creatures` (from `drop`), `objects` (`odrop`) and `items` (`idrop`, the containers the item comes
  out of): arrays of `{ id = sourceID, chance = 0..1, seen = n | nil, looted = n | nil }` (the last two
  from 12.5.3.1.1.1, *How well a chance is known*). `chance` is the database's per-10000 figure
  over 10000, and **nil where the database says 0**, its "rate unknown". Each array is sorted **most
  likely first**, an unknown rate last, ties by id, so a host that shows the top three takes the first
  three.
- `vendors`: an array of creature ids, in `vend`'s order.
- `vendorInfo` (version 5): an array beside `vendors`, in its order, of new
  `{ id = npcID, limited = bool, stock = n | nil, restock = seconds | nil, stack = n | nil,
  price = copper | nil }`. From version 8 (LibKa0s#146):
  - `stock` is the count of the vendor's `vlim[npc][item] = { count, restockSeconds }` when that is a
    number of 1 or more (anything else, a 0 among them, is no limit), `limited` is whether there is a
    `stock`, and `restock` is the row's seconds when there is one;
  - `stack` is the purchase stack, how many one purchase gives: `vendx[npc][item].s`, else
    `vp[npc][item][2]`, when 1 or more. A stack is never a limit: arrows sold 200 at a time answer
    `stack = 200, limited = false` unless `vlim` has a row for them;
  - `price` is `VendorPriceAt(npc, item)`'s price.

  Each of `vendx`, `vp` and `vlim` is ForeverDB_Full's entry where Full is loaded and has one. In
  versions 5 to 7.1 `stock` was `vendx[npc][item].s`, the purchase stack misread as a limit, and
  there was no `restock` or `stack`.
- `worldMinLevel`: the minimum level of a world drop, or nil.
- `origin` (version 5): `"full"` when any of `drop`, `odrop`, `idrop` or `vend` was read from
  ForeverDB_Full's row, else `"base"`. Full not loaded is always `"base"`, and so is Full loaded
  with no row for the item.

Every array is present, empty when it has none. The answer is nil only when the four source arrays are empty
and there is no world level. Names are a second call: `NPC(id)` for a creature or a vendor, `Item(id)`
for a container, and from version 3 `Object(id)` for an object.

**Part of an item's sources** (from 10.3.2, LibKa0s#157). `ItemSources(id, { kinds = {...} })`
builds only the kinds named, for a host that shows one tab of an item at a time:

- `kinds` is an array of names (`{ "creatures", "vendors" }`) or a set (`{ creatures = true }`; a
  `false` entry is not asked), from `"creatures"`, `"objects"`, `"items"`, `"vendors"` and
  `"vendorInfo"`. An unknown name, a repeat or an entry of another type is skipped.
- An asked kind is exactly the whole answer's field of that name: the same rows, order and Full-first
  rule. A kind **not asked is absent** (nil), not empty, and its table is not read: `"creatures"`
  reads `drop` alone, `"vendors"` reads `vend` alone and no `vendx`, `vp` or `vlim` entry, and
  `"vendorInfo"` reads `vend` and each vendor's entries. Either vendor kind may be asked without the
  other.
- `worldMinLevel` is always read. `origin` is `"full"` when any **asked** kind came from Full's row.
- The answer is nil when none of the asked kinds has a row and there is no world drop; so an empty
  `kinds` answers `{ worldMinLevel, origin }` for a world drop and nil otherwise. A host that asks for
  one tab's kind reads nil as "nothing for this tab", never as "nothing at all": that is
  `ItemSourceCounts`' nil.
- With no `opts`, or `opts.kinds` not a table, every kind is built, exactly as before.

### How well a chance is known

From version 12.5.3.1.1.1 (`LK-21`) a row of `creatures`, `objects` or `items`, and a row of `DropsOf`, also
has `seen`, how many times the item dropped, and `looted`, over how many corpses or opens. A 100% that
rests on one corpse can then be told from one that rests on two hundred.

- Both are there or neither is. They come from ForeverDB's `seenq["c<id>"][item] = { seen, looted }`,
  else `seen` in the same shape (`c` a creature, `o` an object, `i` a container). An entry counts only
  when both are numbers of 1 or more; one of `seenq`'s that does not read leaves `seen`'s.
- **`chance` is the database's own figure, and `seen / looted` need not equal it.** ForeverDB may have
  taken the rate from another source than the sample. Compare the two before correcting one by the other.
- ForeverDB_Full has no such table: a row read from Full has the base's sample when the base has one.
- `SkinsInto`, `SkinnedFrom`, `VendorItems`, `vendorInfo` and the `items` of a `QuestsOf` row never have them.

### Source rows

From version 12.5.3.1.1.1 (`LK-144A`, LibKa0s#144) `ForeverDBSources.lua` turns `ItemSources`' ids and
chances into rows a host can draw. It was Ka0s Search Master's code; Ka0s TradeCraft had a thinner copy.

**`DescribeSources(itemOrSources, opts)`** answers `rows, dropped`. A number asks `reader.ItemSources` for the
three drop kinds; a table is taken as an `ItemSources` answer. Each row is new:

| Field | Meaning |
|---|---|
| `kind`, `id` | `"npc"`, `"object"` or `"item"` (a container), and its id |
| `name`, `named` | the database's name and `true`; with no name, `named` is `false` and there is no `name`, so the host writes its own words |
| `chance`, `seen`, `looted` | `ItemSources`' (*How well a chance is known*) |
| `minLevel`, `maxLevel`, `rank` | a named creature's |
| `ids` | on a merged object row alone: every object id, most likely first |

- **Order:** the most likely first, an unknown rate last; then creatures, objects, containers; then the id.
- **An object with no name is left out** and counted in `dropped.unnamed`: it has nothing to show. A
  creature or a container with none stays.
- `opts.mergeObjects` gives the answer through `MergeNamedObjects`.
- `opts.dropTest` leaves out a creature or an object whose name is test data and counts it in
  `dropped.test`. A container stays whatever it is called: it is an item, and items are not judged here.
- `opts.reader` is a table with `NPC`, `Item`, `Object` and, for a number, `ItemSources`, each called with a
  dot. It defaults to the library. A host's test mode passes its canned one, and then nothing of the
  library's is asked. A member it lacks answers nothing.
- `{}, { unnamed = 0, test = 0 }` for nil, a bad id, an item with no source and an unreadable ForeverDB. An
  item id asks a lookup, and the first lookup loads ForeverDB: ask `Readable()` first where a load is not wanted.

**`MergeNamedObjects(rows)`** makes the object rows that share a name one row, and changes nothing it is given.
The first in the list's order stands for them, with `ids`. The parts that have a sample are pooled (from
12.5.3.1.1.2): `seen` and `looted` are the sums, and `chance` is their chances weighted by `looted`. With no
sample in any part the highest chance stands, with no `seen` or `looted`. An object no other shares a name
with has no `ids`. A host that draws a waypoint for a merged row searches every one of its `ids`.

**`IsTestSource(name)`** is true for the whole word "test" in any case ("Contest" and "Testament" are not),
`(DND)`, `UNUSED` in capitals and `[PH]`.

**`ChanceText(chance)`** writes at most one decimal from 1% up and at most two below it, with no trailing
zeros: 1 is `100%`, 0.126 `12.6%`, 0.01 `1%`, 0.005 `0.5%`, 0.0002 `0.02%`, and anything under 0.005% is
`<0.01%`. Nil for nil, 0, a negative figure or no number.

**`Readable()`** is `true` when ForeverDB is loaded and answers now, whoever loaded it. `Available()` is the
question that loads.

## Counting an item's sources

`ItemSourceCounts(id)` (from 10.3.2, LibKa0s#157) answers a new
`{ creatures, objects, items, vendors, vendorInfo, worldMinLevel, origin }` for a host's tab labels
("Drops 16"):

- `creatures`, `objects`, `items` and `vendors` are the lengths `ItemSources(id)`'s arrays of those
  names would have: the same rows (Full's first while it is loaded and has one), the same entries
  skipped (a pair whose source is not an id, a pair missing its chance at the end of a row, a vendor
  that is not an id). `vendorInfo` is `vendors`' count, since it is one entry a vendor.
- `worldMinLevel` and `origin` are `ItemSources(id)`'s.
- It is nil exactly when `ItemSources(id)` is: a bad id, `Available()` false, or no source and no
  world drop.

It builds no row, sorts nothing and reads `drop`, `odrop`, `idrop`, `vend` and `world` only, never a
`vendx`, `vp` or `vlim` entry. Offline over an invented item with 300 sources it is 384 bytes and
some 0.07 ms a call, against 64,360 bytes and some 1 ms for the whole `ItemSources` (93,920 bytes from
12.5.3.1.1.1, with a sample on every row).

## An item's vendors alone

`ItemVendors(id)` (from version 7, `NS-FIX-11`, LibKa0s#151) answers a new
`{ vendors, vendorInfo, origin }` for a host that needs only who sells an item:

- `vendors` and `vendorInfo` are `ItemSources`' fields of those names, built by the one reader both
  members call, so the shape, the order, the Full-first rule (version 5) and the `vendorInfo` limit
  from `vlim` (version 8) are the same.
- `origin` is `"full"` when the `vend` row was ForeverDB_Full's, else `"base"`. It speaks for the
  vendors alone, so it can be `"base"` where `ItemSources`' `origin` is `"full"` because of a Full
  drop row.

It answers nil when the id is bad, when `Available()` is false, and when ForeverDB names no vendor
for the item (no `vend` row, or none of its entries an id), even when the item drops. It reads `vend`,
`vendx`, `vp` and `vlim` only, never `drop`, `odrop`, `idrop` or `world`, so it skips `ItemSources`' source
rows and their sort. Measured offline over the real database (Item Search's NPC Search,
ItemSearch#10): over one creature's 577 drops, `ItemSources` built and sorted 365,655 source rows to
answer the 2 items that have a vendor, and was 302.9 ms of a 308.1 ms cold badge pass.

## Toys

`IsToy(itemID)` (11.4.3.1) answers `true` or `false`, never nil, so a host can use it as a test without
a nil check. ForeverDB's `toy` table is keyed by item id, each value `1`; it held 22 rows at ForeverDB
v2026.12.23.306 (its `meta.counts`), in the base addon and in ForeverDB_Full alike (counted offline, no
row copied). The order:

1. **`ForeverDB.toy`**, the base's, when it is a table. An entry lists the item when it is a number or
   `true`; any other value, and no entry, is `false`. Full's table is not read while the base has one.
2. **`ForeverDBFull.toy`**, only when the base has no `toy` table (absent, or not a table) and
   ForeverDB_Full is loaded, read the same way.
3. Otherwise `false`.

A bad id (not a number, NaN, zero or below) is `false` and loads nothing. Otherwise it is a lookup like
the others: its first call is `Available()`'s load, and off Forever, with ForeverDB missing, a failed
load or a reshaped global it answers `false`.

**What it does not say.** Whether the player has the toy is the client's (`PlayerHasToy`,
`C_ToyBox`), never this major's: LibKa0s-Verdict-1.0's collection part reads it. The item class cannot
stand in for this table, because ForeverDB files a toy with lockboxes and junk.

## Objects

`Object(id)` answers `{ id, name }` from `obj[id]`'s first position, and nothing else: the name is
the one fact about an object this version reads. It is nil for an id with no row, for a row that is
not a table, and for a row whose name is not a string or is empty, so a host never has a nameless
object to draw. What a host does with the answers is its own:

- **Many object ids share a name** in ForeverDB (one chest drawn on several maps, say). The library
  answers each id on its own; a host that wants one row per name merges by `name` itself, and its
  merged row takes what it chooses of the parts (Drop Watcher: the highest chance, the union of the
  spots).
- **An object source with no name is the host's to leave out.** The library does not guess one, and a
  host that would draw "Object <id>" drops the source (Drop Watcher counts it in its debug log).

## Searching by name

`SearchItems(query, limit)`:

- **Plain and case-insensitive.** `query` is trimmed and lower-cased and found with a plain find, so
  `%`, `.` and the other pattern characters are themselves. A `query` that is not a string, or is
  under two characters once trimmed, answers `{}` and looks nothing up (so it never loads).
- **Order:** names that **start** with the query first, then shorter names, then lower ids. A `query` of
  digits alone also matches the item with **that id**, which comes first and is never listed twice.
- **`limit`** is a number of at least 1 (floored); anything else is the default, 50. The id match counts
  toward it. `math.huge` answers every match, in the same order.
- **The index.** The first call builds, once a session, a lower-cased copy of every item name with a
  numeric id (32,279 rows at ForeverDB v2026.11.24.46), kept by the library with the `item` table it
  was built from; later calls only scan it. The rows answered are read off `item` at answer time,
  in the database's own spelling.
- **The index once a host steps** (9.3.2). The index is the creature file's `itemNames` (*The creature
  indexes*). Before a host steps, a call builds it on first use as above (in combat too), and reads
  the one `PrepareIndexes()` built when that one is current; there is only ever one copy. Once a host
  has called `PrepareIndexesStep`, a call never builds it: it answers from the index the steps built
  (even one built for an older `item` table), and before the first build answers the digits query's
  id row alone (or `{}`), the way `SearchNPCs` does. `IndexReady("itemNames")` answering
  `false, "pending"` is the host's cue to show "Indexing..." and search again once it answers true.
- **The cost of a call** (from minor 8, PL-LK-X5). Only the `limit` best matches are ordered: the
  scan keeps them in a bounded heap and sorts those alone, never every hit (a two-letter query can
  hit most of the names). And the index keeps its last query's hits: a query that **holds** the last
  one (typing on: `"ro"`, then `"ron"`) scans only those hits, since no other name can hold it; any
  other query (a backspace, a new word) scans every name again. The kept hits are a list of index
  positions, replaced by each call and dropped with the index when the `item` table changes. A kept
  hit whose row is gone since the index was built (removed from the same `item` table) answers no
  row; when that leaves the answer short of `limit` and the top-K came back full, the call orders
  every hit once more, so an answer is short only when the matches are (`PL-LK-R2`; `SearchNPCs` and
  `SearchQuests` share it through the shell's `fillRows`).
  Offline, over 40,000 invented names: a fresh two-letter query 4.9-5.1 ms and 678 KB (32-36 ms and
  1.4 MB before), the next key 3.6-3.9 ms and 285 KB, scanning 23,279 names rather than 40,000.
  Answers are unchanged.

## Quests for an item

`QuestsForItem(itemID)` answers every quest whose item objectives (`qx` position 10) list the item,
ordered by quest id. Each row:

| Field | From | Notes |
|---|---|---|
| `id` | the quest id | |
| `title`, `level`, `minLevel` | `quest[id]` positions 1–3 | nil when `quest` has no row for it; the quest is still answered |
| `races`, `classes` | `qx` positions 1 and 2 | the masks as numbers; **nil means any** (a 0 or a missing mask reads as nil) |
| `preQuests` | `qx` positions 3 and 4 | one new array, position 3's ids then position 4's, without repeats; empty when none |

The item → quests index is built once a session at the first call, from `qx`, and kept with the `qx`
table it was built from. A host filters by the player's race and class itself (`bit.band` on the
masks): the library answers the facts, not a verdict.

## Quests whose source item it is

`QuestsSourcingItem(itemID)` (from version 7, `NS-FIX-5`) answers every quest whose **source item**
(`qx` position 18) is the item, ordered by quest id, in exactly `QuestsForItem`'s rows. The source
item is what the quest gives the player when it is accepted (or the item that offered it) and what
the turn-in takes back: a letter to deliver, a sword to return, documents to carry. It is no
objective, so `QuestsForItem` never lists it, and before this member a quest item of that kind (class
12) answered no quest at all, though ForeverDB names the quest. At ForeverDB v2026.12.14.248, 1359
`qx` rows carry a source item (1112 distinct items; 158 of them source more than one quest), and
only 4 of those rows list the same item among their objectives. Position 18 is one id; a list of ids
is read too, ids only, and anything else is no entry.

**Why it is a separate member.** `QuestsForItem` means "the quests that need this item", and its
hosts read it so: Ka0s TradeCraft and `QuestsOf`'s `"drop"` relation (a creature drops an item a
quest needs) both take an answer as an objective. Folding the source items into it would make every
dropped letter look like a quest objective there. A host that wants both asks both; an item can be in
both answers for the same quest.

Both members read **one index**, built in one pass over `qx` (`byItem` from position 10, `bySource`
from position 18), so `PrepareIndexes()` and the stepped build (*The stepped build*) cover it with no
new job. Measured offline over the real ForeverDB v2026.12.14.248 (Lua 5.1, a scratch script in no
repo): the build went from about 3.4–4.1 ms and 417 KB kept to about 4.4–5.4 ms and 588 KB.

## The creature indexes

`DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`, `SearchNPCs` and `SearchQuests` read six
**reverse indexes**, each built on the first call that needs it, and from 9.3.2 `SearchItems` reads
a seventh, `itemNames` (its own rules are under *Searching by name*):

| Index | Built from | Answers |
|---|---|---|
| `drops` | `drop` (Full's row for an item where Full is loaded and has one, else the base's) | `DropsOf`, `QuestsOf`'s `"drop"` relation |
| `skins` | `skin`, the same way | `SkinsInto` |
| `vendors` | `vend`, the same way | `VendorItems` |
| `quests` | `qg`, `qe` and `qx` position 8 | `QuestsOf` |
| `npcNames` | `npc` names | `SearchNPCs` |
| `questTitles` | `quest` titles | `SearchQuests` |
| `itemNames` (9.3.2) | `item` names; the shell's own `SearchItems` index taken over when it is built for the same table | `SearchItems` |

- **Built once, kept with its tables.** An index is kept with the identity of every table it was built
  from, Full's included. A database the client swapped in builds it afresh, and so does a
  ForeverDB_Full load (or an unload): the next call reads Full's rows. Once a host steps the builds
  (*The stepped build*), only `PrepareIndexesStep` and `PrepareIndexes` build, never a lookup. A row added to a table the
  index was built from is not seen; ForeverDB is static data.
- **Never built in combat.** A call that needs an index not built for the current tables answers as
  though ForeverDB were unavailable while `InCombatLockdown()` answers true: `{}` and an origin of
  nil, or `{}` alone, and builds nothing, so the next call out of combat builds it. An index already
  built answers in combat. `QuestsOf` needs `quests`, `drops` and the shell's item -> quests index
  (`QuestsForItem`'s), all three, or answers `{}`.
- **Built where the host chooses.** `PrepareIndexes()` builds all six (seven from 9.3.2) and the item -> quests index
  now: `true, nil`; `false, "combat"` in a lockdown (nothing kept); `false, <Available()'s reason>`
  when ForeverDB cannot be read (the call may load it, as any lookup does). An index none of whose
  tables is there is left unbuilt and is not a failure. A host calls it where the player asked for the
  feature, or the frame after its first lookup loaded ForeverDB, never inside a tooltip's post call.
- **Measured.** `IndexStatus()` answers a fresh `{ drops, skins, vendors, quests, npcNames,
  questTitles }` (and from 9.3.2 `itemNames`), each `{ built, current, pending, ms, kb, rows, origin, steps, how }`: whether it is
  built now, whether that build read the tables read now (`current`), whether a stepped rebuild of
  it is in progress (`pending`), and of its last build the time (`debugprofilestop`, nil without
  it; for a stepped build the sum of its steps), the Lua heap it added (`collectgarbage`, KB, never
  below 0), the entries it holds, `"full"` when it read a Full table (the three source indexes),
  else `"base"`, the steps it took (1 for a build in one go), and from 12.5.3.1.1.1 `how`, `"built"`,
  `"kept"` (*The stepped build*) or `"saved"` (*Saved indexes*). All nil before a build. A second
  value, a new `{ pending, stepping }`, says whether any index (or the shell's item -> quests index)
  is not yet built for the tables read now, and whether a host has opted in to stepping; a host
  that reads only the first value sees exactly the six entries (seven from 9.3.2). `current` and `pending` read false
  while ForeverDB is not loaded. It never loads or builds, so a host's diagnostics print it freely.
- **Origin.** `DropsOf`, `SkinsInto` and `VendorItems` answer a second value: `"full"` when any of the
  creature's rows came from a Full row, `"base"` otherwise (an unknown creature included), and nil
  when no answer could be given (ForeverDB unavailable, a bad id, which loads nothing, the index's tables all absent, or a
  build refused in combat). `{}, "base"` is "nothing"; `{}, nil` is "cannot say now".

**Measured offline** at ForeverDB v2026.12.14.248, the base addon alone (the client folder read-only,
from a scratch script in no repo, Lua 5.1 with `os.clock` as the clock; `kb` is the heap growth over
the build, garbage included):

| Index | Entries | Time | Heap |
|---|---|---|---|
| `drops` | 184,772 creature-item pairs | 115 ms | 14.4 MB |
| `skins` | 1,621 | 1 ms | 0.2 MB |
| `vendors` | 14,105 | 8 ms | 2.4 MB |
| `quests` | 13,115 | 24 ms | 4.3 MB |
| `npcNames` | 15,020 | 12 ms | 1.3 MB |
| `questTitles` | 6,224 | 5 ms | 0.6 MB |

Some 170 ms and 23 MB in all, once a session, which is why a host builds them with
`PrepareIndexes()` at a moment it chooses. Once built, a `DropsOf` and a `QuestsOf` call for a
creature with 70 drops and 42 quest rows took 0.4 ms together. (The table above was measured before
the packed entries; see *The stepped build* for the figures that replace its `drops` row and for
ForeverDB_Full.)

## The stepped build

The figures above are the base addon's. Once ForeverDB_Full is loaded the source indexes rebuild over
its uncapped rows, and `drops` alone is some 1.7 million creature-item pairs: built in one go, that
rebuild froze the client for most of a second in the frame after the load (NS-FIX-2 of
Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/`, the owner's smoke of 2026-12-18). So the builds
can be spread across frames:

- **`PrepareIndexesStep(budgetMs)`** advances every index that is not built for the tables read now,
  in the order `itemNames` (from 9.3.2), `drops`, `skins`, `vendors`, `quests`, `npcNames`, `questTitles`, then the shell's item
  -> quests index (stepped too, from 8.2.1; before it, built in one go as its own step), spending
  about `budgetMs` (default 4) of `debugprofilestop` time per call. Each index build is a coroutine
  that yields between entries of its loops (never inside a `table.sort`: from 8.2.1 the name indexes
  sort their ids in runs of 256 merged a tick an entry, so no step holds a sort of every id), and
  picks up where it stopped on the next call. A host
  calls it once a frame (a ticker, or an `OnUpdate` it removes once the call answers `true`).
- **Answers.** `true, nil` once every index is built for the tables read now; `false, "pending"`
  while work remains; `false, "combat"` in a combat lockdown (nothing advances, and the progress is
  kept for the next call out of combat); `false, "unloaded"` while ForeverDB is not loaded, and
  `false, <Available()'s reason>` (`"client"`, `"missing"`, the kept load reason) when it cannot be
  read. Exactly two values.
- **It never loads ForeverDB.** Unlike every lookup, it reads no table until ForeverDB is loaded
  (by the host's own first lookup, or by another addon), so a host can step from login without
  paying the 12 MB load. Without `debugprofilestop`, a budget of `budgetMs` is `budgetMs * 200`
  entries (at least one), so a headless suite is deterministic.
- **The tables move under it.** A build whose tables change before it finishes (ForeverDB_Full
  loaded mid-build, a database swapped in) is dropped and starts again on the new tables. A built
  index is replaced only when its rebuild finishes.
- **Kept when nothing changed** (12.5.3.1.1.1). When ForeverDB_Full arrives over a base `skins` or `vendors`
  index, the step compares Full's table with the base's, every row and every cell, both ways, and keeps
  the index when they are equal. It yields as a build does, and the old index answers (`"base"`) until it
  ends. Any other change of tables, and any difference at all, rebuilds. `PrepareIndexes()` and a
  lookup's own build make the same check in one go.
- **`drops` has no such path, and none that adds only Full's new pairs.** Nine Full pairs in ten are new,
  and a delta still has to check every old one: measured over the installed data it took 606 to 631 ms
  against 600 to 671 ms for the rebuild, for a second way to be wrong. So Full rebuilds `drops` whole.
- **Opting in.** The first `PrepareIndexesStep` call opts the host in, for the session: from then on
  no lookup (`DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`, `SearchNPCs`, `SearchQuests`) ever
  builds or rebuilds an index. A lookup answers from the index last built, even one built for older
  tables (the base's, while Full's rebuild steps: its rows' origin says `"base"`), and answers as
  unavailable (`{}, nil`, or `{}`) before any index is built, the same as the combat refusal.
  `QuestsOf` peeks at the shell's item -> quests index rather than building it. A host that never
  steps keeps the build on first use, and `PrepareIndexes()` still builds in one go when called,
  ending any stepped build it overtakes. From 9.3.2 `SearchItems` is among the lookups that never
  build once a host steps.
- **Is it ready** (9.3.2). `IndexReady(name)` answers `ready, reason`, exactly two values, for one
  index by its `IndexStatus()` name. `true, nil` when the index is built (once a host steps, even one
  built for older tables, which is what the lookups answer from) or when none of its tables is there
  (a lookup answers at once, empty). `false, "pending"` once a host steps and before the steps built
  it: show "Indexing..." where the lookup's answer would go, and after each `PrepareIndexesStep` call
  ask again; when it answers true, run the lookup again. `false, "unbuilt"` before a host steps and
  before a build (the next lookup builds it in one go; for `itemNames` the shell's own index counts
  as built). `false, "unknown"` for any other name, and `false, <reason>` when ForeverDB cannot be
  read without a load (`"unloaded"`, `"client"`, `"missing"`, the kept load reason). It never loads
  ForeverDB and never builds.

**The packed entries.** `drops` and `skins` keep one number per creature-item pair, `item * 32768 +
rate * 2 + fromFull`, the rate per 10,000 (0 for unknown) and `fromFull` 1 for a Full row. Every
whole item id below 2^37 and every whole rate packs exactly under 2^53; ForeverDB's largest item id
is under 300,000 and every rate it carries is a whole number from 0 to 10,000. Anything else (a
fractional id or rate) is kept as a small table, so every answer is exactly the flat triples'
(order, a nil chance for unknown, origin).

**Full arriving over kept indexes** (12.5.3.1.1.1, `tests/perf_foreverdb_full.lua`: the 185,000-pair invented
database and an invented Full with twice the drop pairs and the same skins and vendors): 36 to 54 calls
at 5 ms, the largest 5.0 to 9.2 ms on a busy machine, some 12.8 MB in all, of which the two comparisons
allocated 1,672 bytes.

**The item-name index, stepped** (9.3.2, measured offline by `tests/perf.lua`'s `itemNamesStep` over
40,000 invented item names, three runs, Lua 5.1): built in one go some 34 ms and 5.9 MB; rebuilt alone
at 5 ms a call, 11 to 12 calls, the largest 5.6 to 6.4 ms (the perf runner's step check fails past
twice the 5 ms budget).

**Measured offline** at ForeverDB v2026.12.14.248 with ForeverDB_Full of the same build (the client
folder read-only, from a scratch script in no repo, Lua 5.1, `os.clock` as the clock; heap is
`collectgarbage("count")` over the build, garbage included; NS-FIX-2):

| Index | Base: entries | Base: time | Base: heap | Full: entries | Full: time | Full: heap |
|---|---|---|---|---|---|---|
| `drops`, flat triples (before) | 184,772 | 71 ms | 14.0 MB | 1,670,797 | 774 ms | 111.8 MB |
| `drops`, packed | 184,772 | 62 ms | 4.8 MB | 1,670,797 | 625 ms | 37.8 MB |
| `skins`, packed | 1,621 | 1 ms | 0.1 MB | 1,621 | 1 ms | 0.1 MB |
| `vendors` | 14,105 | 6 ms | 2.4 MB | 18,512 | 10 ms | 2.9 MB |
| `quests` | 13,115 | 19 ms | 4.2 MB | (base tables) | | |
| `npcNames` | 15,020 | 10 ms | 1.3 MB | (base tables) | | |
| `questTitles` | 6,224 | 4 ms | 0.6 MB | (base tables) | | |

Built in one go, all six took some 104 ms over the base and 635 ms for the Full rebuild (119 ms and
783 ms before the packing). Stepped at 4 ms a call (three runs): the base's 26 to 31 calls took
106 to 123 ms in all, the Full rebuild's 161 to 173 calls 645 to 695 ms in all, and the largest
single call was 4.6 ms. At 2 ms a call: 53 and 341 calls, the largest 3.3 ms, which is the shell's
item -> quests index (some 3 ms, one sort-bound build) in the step of its own it always got at 7.1 (stepped from 8.2.1). The retained heap of the Full indexes fell from
98 MB to 33 MB. The answers of fourteen creatures, base and Full, were identical byte for byte
before and after, in one go and stepped.

From 12.5.3.1.1.1 a cycle that reads every index from the host's store announces nothing: the notice begins
when the first builder runs, and ends with the last build, before the copy is written.

From 10.4.3 the stepped build announces itself through LibKa0s-Stepper-1.0's load-time announcer
(`creatures`, or `creaturesRebuild` after an index was built), from the first step that finds work to
the step that answers done; *The load-time notice* above.

## Saved indexes

`UseIndexStore(store)` (12.5.3.1.1.1) keeps the indexes between sessions. The host makes an empty table in its
SavedVariables, account-wide, and hands it over once, before its first `PrepareIndexesStep`:

```lua
local db = MyAddonDB   -- the addon's SavedVariables, at ADDON_LOADED or later
db.foreverIndexes = db.foreverIndexes or {}
if type(F.UseIndexStore) == "function" then F.UseIndexStore(db.foreverIndexes) end
```

The host never reads inside it, never keeps it in a profile and lists it in no export. The game writes
SavedVariables at logout and `/reload`, so a crash loses the copy and nothing else. To let a player turn
it off, call `UseIndexStore(nil)` and empty the table.

- **Read.** An index with nothing built reads its part before it is built, whether by
  `PrepareIndexesStep`, `PrepareIndexes` or a lookup's own build. `IndexStatus()` then says
  `how = "saved"`, no table of ForeverDB is walked, and every answer is the built index's.
- **Written.** `PrepareIndexesStep` goes on after the last build and writes what was built, a budget at a
  time, answering `false, "pending"` until it is done; every index answers meanwhile. `PrepareIndexes()`
  and a lookup write nothing, and the next stepped call does. Nothing is written in combat. With no store
  the steps end where they did.
- **The key** is ForeverDB's TOC Version, its `meta.hash` and the minors of the shell, the creature file
  and the store file. It is checked once ForeverDB is loaded and before any part is read, so **a saved
  index never answers for a database it was not made from**. Any difference empties the table, and the new
  indexes are written in its place. A ForeverDB with no hash is neither read into nor out of a store.
- **A bad part is thrown away alone**: one that is missing, no table, cut short, holding a character that
  is not its own, or whose counts do not agree. Its index is built and saved again. Nothing a player does
  to the file raises.
- **The base's indexes only.** `drops`, `skins` and `vendors` are written only when built from the base's
  tables. ForeverDB_Full arriving over a saved copy keeps `skins` and `vendors` as over a built one, and
  rebuilds `drops`. **A player whose Full loads before the first build saves no `drops`** (nor `skins` nor
  `vendors`): those are built each session, and the other five parts are saved.
- **An index that cannot be written exactly is not saved**: a fractional id or rate, or a name holding a
  newline. ForeverDB has none.
- **One store at a time**, the last call's, whichever addon made it. What was built while there was no
  store is written once there is one; what was already written to one store, or read from
  one, is not written again to another in the same session. So a player who switches saving off and on
  again in one session has an empty store until the next session, which builds the indexes and saves
  them; every answer is right meanwhile.

**The shape**, for a reader of the file and not for a host:

```lua
store = {
  format = 1,
  key    = { version = "<TOC Version>", hash = "<meta.hash>", builder = "12.6.1" },
  parts  = {
    drops = { rows = n, keys = n, bytes = n, "<chunk>", "<chunk>" },   -- skins, vendors and the names the same
    quests = { rows = n, gives = {...}, ends = {...}, kill = {...} },  -- and itemQuests: byItem, bySource
  },
}
```

A chunk is up to 32,000 bytes of records, a line each: `npc:entry,entry` (the packed entries above),
`npc:item,item`, `id:quest,quest` or `id:name`. `keys` counts a part's records and `bytes` its chunks'.

### Saved indexes: size and cost

Measured offline over the installed ForeverDB 2026.12.27.348, the base addon alone (the client folder
read-only, a scratch script in no repo, Lua 5.1, best of five, stepped at 4 ms a call):

| | |
|---|---|
| Size in the SavedVariables file | 3.5 MB (`drops` 1.9 MB, `itemNames` 0.8 MB, the rest 0.8 MB) |
| Parsed by the client at login | 9 to 15 ms, in one block |
| Read back | 73 to 77 ms in all, 19 or 20 calls, the largest 4.1 ms |
| Written, once a ForeverDB version | 125 ms in all, 32 calls, the largest 4.0 ms |
| Built, for comparison | 200 to 208 ms in all, 50 to 52 calls, the largest 4.6 to 5.5 ms |

So a session saves some 130 ms of steps, spread over some 30 frames, and pays 9 to 15 ms at login for it. Three formats
were measured before this one was chosen:

| Format | File | Login parse | Decode | Longest step | Constants |
|---|---|---|---|---|---|
| Nested tables | 4.4 MB | 143 ms | none | | 161,672 |
| Strings, every line split at login | 3.5 MB | 15 ms | 177 ms | 4.1 ms | 151 |
| Strings, a creature's `drops` and `skins` line split when it is asked for (this one) | 3.5 MB | 15 ms | 67 ms | 4.1 ms | 151 |

Lua 5.1 refuses a file with more than 262,143 constants, which nested tables would meet as ForeverDB grows.
`tests/perf_foreverdb_full.lua` holds both ways to byte ceilings and the step budget over an invented database.

## Drops, skins and stock

- **`DropsOf(npcID)`** answers the creature's drop table as new `{ id, chance, name, quality, seen, looted }`:
  `chance` on 0..1 (the database's per-10000 figure over 10000, nil where it says 0, the rate
  unknown), `name` and `quality` from `item`. Most likely first, an unknown rate last, ties by item
  id, the order `ItemSources` uses. `seen` and `looted` as in *How well a chance is known*.
- **`SkinsInto(npcID)`** is the same over `skin`.
- **`VendorItems(npcID)`** answers every item `vend` names for the vendor and every item its own `vp`,
  `vendx` and `vlim` rows name, by item id, as new rows:

| Field | From |
|---|---|
| `id`, `name`, `quality` | the item id; `item` positions 1 and 2 |
| `price`, `priceOrigin` | `VendorPriceAt`'s (`"vendx"`, then `"vp"`), else `iprice`'s buy price (`"iprice"`), else nil. Copper; 0 is a price, a negative figure is none |
| `stack` | `vendx[npc][item].s`, else `vp[npc][item][2]`, when 1 or more: how many one purchase gives |
| `limited`, `stock`, `restock` | `vlim[npc][item] = { count, seconds }`: `stock` the count when 1 or more, `limited` whether there is one, `restock` the seconds |

## Quests of a creature

`QuestsOf(npcID)` answers one row per quest and relation, by quest id and then relation:

| `relation` | The creature |
|---|---|
| `"gives"` | is named in `qg[quest]` (`"c<id>"`) |
| `"ends"` | is named in `qe[quest]` |
| `"kill"` | is one of the quest's creature objectives, `qx` position 8 |
| `"drop"` | drops an item that is one of the quest's item objectives (`qx` position 10); `items` is a new array of those `{ id, chance }`, most likely first |

A repeated entry is answered once; `items` is `{}` for the first three. `title`, `level` and
`minLevel` are `quest`'s (nil when it has no row; the quest is still answered); `races`, `classes`
(nil means any) and `preQuests` are `qx`'s as `QuestsForItem` reads them. `flags` is a new `{ letters,
gone, breadcrumb, exclusive, unobtainable, noKnownStart, eventOnly, classOnly, allianceOnly,
hordeOnly, repeatable }`: `letters` is `qflag[quest]` as written (`""` when it is not a string; an
unknown letter is kept there and sets nothing), each named flag its letter (b, x, u, n, e, c, A, H, p),
and `gone` whether `qgone` names the quest. The library answers facts: whether the player can take a
quest, has it or has done it, and whether a repeatable is grouped, is the host's call.

## One creature's rows

Each reads one row, ForeverDB_Full's while Full is loaded and has one, else the base's, and answers nil
for a bad id, an unknown one, a missing table or a row that is not a table (a string for `nsvc`).

- **`Services(npcID)`**: `nsvc[npc]`'s letters as booleans, `vendor` (v), `repair` (r), `innkeeper`
  (i), `trainer` (t), `banker` (b), `auctioneer` (a), `stable` (s), `flight` (f) and `questgiver` (q),
  every key present; `letters` the string as written (an unknown letter is kept there).
- **`Rare(npcID)`**: `rarenpc[npc]`: `rank` (`r`: 2 rare elite, 4 rare), `minLevel` and `maxLevel`
  (`lv`), `zones` a new `{ [uiMapID] = spawns }` (an entry with a bad map or a count that is not a
  number of 0 or more skipped), `spawns` their sum, `sightings` (`n`), `gap` (seconds), `items` a new
  array of ids (once each, bad ids skipped).
- **`Money(npcID)`**: `gold[npc]`'s `average`, `smallest` and `largest` copper per kill and the
  `kills` seen; a field that is not a number of 0 or more is nil, and a row where none reads is nil.
- **`ItemPrice(itemID)`**: `iprice[item]`'s `buy` and `sell` copper, each nil when not a number of 0
  or more, nil when neither reads. The base carries a slice of `iprice`; ForeverDB_Full the rest.

## What a trainer teaches

`Trains(npcID)` reads `trainer[npc]` (`origin` `"trainer"`): `kind` is `"class"` (`t` 0), `"mounts"`
(1), `"professions"` (2) or `"pets"` (3), else nil; `class` the class id (`cl`); `need` the spell the
player must already know (`need`); `spells` a new array of new `{ id, cost, skillLine, skill, level,
makes, name }`, by level, then skill, then id. `skillLine` and `skill` are nil where the row says 0
(a class spell). `makes` is `recipe[spell].m`, the item the recipe makes; `name` is ForeverDB_Full's
`spell[id].n` while Full is loaded (the base carries no `spell` table), else the made item's name,
else nil. An entry whose key is not an id or whose value is not a table is skipped.

When `trainer` has no row for the creature, `trn`'s answers through `TrainerSpells`: `origin` `"trn"`,
no `kind`, `class` or `need`, and `spells` of `{ name, cost, level }` (no id), by level then name. Nil
when neither names the creature.

## Who teaches a recipe

`RecipeTaught(spellID)` reads the base's `recipe[spell]`, keyed by the recipe's spell id: `skillLine` is
`s`, `skill` the skill it can be learned at (`l`), each nil unless above 0; `trainers` a new array of new
`{ id, name, subname, faction }`, read through `NPC` (`faction` `"A"`, `"H"`, `"AH"` or
nil when ForeverDB names none); `items` a new array of the ids of the items that teach it. Both are in
ForeverDB's order, each id once. A bad id, and a creature ForeverDB has no name for, is skipped.

Both arrays are always there, empty when ForeverDB records nothing of that kind: a recipe with neither is
one ForeverDB lists without saying how it is learned. Nil means no answer: ForeverDB is unavailable, the
id is bad or there is no row. A `t` or `i` that is not a table reads as none, a bare number too, as
ForeverDB's own `list()` reads it. It loads ForeverDB as `Trains` does, on the first lookup of the
session, so a host that must not load asks `Readable()` first.

## One quest in full

`QuestInfo(questID)` answers `Quest(questID)`'s new table (nil when `Quest` answers nil) with:

- `races`, `classes`, `preQuests` from `qx` as `QuestsForItem` reads them, and `flags` as `QuestsOf`'s;
- `objectives`, a new `{ creatures, objects, items }`, each an array of new `{ id, name }` from `qx`
  positions 8, 9 and 10 in order (once each; `name` the creature's, object's or item's, nil when
  unknown); empty arrays when `qx` has no row;
- `rewards`, a new `{ money, xp, choice, fixed }` from `qrw[quest] = { money, xp, { choice item, ... },
  { fixed item, ... } }`, `choice` and `fixed` arrays of new `{ id, name }`; nil when `qrw` has no row.

## Searching creatures and quests

`SearchNPCs(query, limit)` and `SearchQuests(query, limit)` follow `SearchItems`' rules (plain,
case-insensitive, trimmed, two characters or more, prefix matches then shorter names then id, a
default limit of 50, `math.huge` for every match) over `npc` names and `quest` titles, through the
same bounded top-K and the same reuse of the last query's hits, kept on each name index (from
minor 8, PL-LK-X5; over 20,000 creatures every one a hit, a fresh query 6.6-7.8 ms rather than
24-26 ms). A query of digits alone matches that id first, and that row is answered **even before the
name index is built** (in combat, say); the matches by name need the index.

## The rules every member obeys

- **WoW Forever only**, through Compat's `IsForever` at call time (clients-§3). The Retail answer is
  "not available".
- **Globals are read bare and at call time** (`ForeverDB`, `ForeverDBFull`, `C_AddOns`,
  `InCombatLockdown`, `debugprofilestop`), never through the global table and never captured at load,
  pinned by a case.
- **No pcall, and no raise** on a missing, old or reshaped ForeverDB: a table that is not a table or a
  row that is not a table is no answer, and a field of the wrong type reads nil. An unknown kind or
  entry inside a list is skipped.
- **Every answer is a fresh table** built here, never one of ForeverDB's rows, so a caller can sort,
  keep or edit it without touching the database every addon on the client shares.
- **Ids are plain positive numbers**; a string id or anything else is no answer.

## What a headless harness answers

The kit's fake, `tests/_kit/mock_foreverdb.lua` (kit revision 61, rows for version 2's lookups since
revision 63, `obj` rows for version 3's `Object` since revision 64, and since revision 65 an invented
continent in `umaa` with `zbord` zones, `spw` world coordinates, a `vendx` price and a ForeverDB_Full
fake, `opts.full`, and since revision 69 an ore with ForeverDB_Full source rows that outnumber the
base's and a Full `vendx` stock; [its document](../testkit/version-69-docs.md)):

```lua
local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local fake = FDB.install(M, { preset = "present", client = "forever" })
-- ... the first adapter lookup loads it: fake.loads == 1
fake.restore()
```

Presets `present`, `missing`, `loadfails` and `reshaped`; `fake.loads` counts the loads, so a host
proves that nothing loads at its login. `opts.full` (`present`, `missing`, `disabled`, `loadfails`,
`reshaped`) adds the ForeverDB_Full fake, with `fake.fullLoads` and `opts.onFullLoad` for a case that
measures the load. Because the adapter keeps its answer for the session, a host
suite that switches presets calls `LibStub("LibKa0s-ForeverDB-1.0").__reset()` between them.
`tests/test_foreverdb.lua` is this library's own suite: the client gate, every failure answer, every
member's mapping, the chance and coordinate scaling, fresh tables, a reshaped database, no load at file
load, and the diagnostics line with and without the addon loaded. `tests/test_foreverdb_lookups.lua`
covers version 2's five: the search order, the limit, the digit match, both session indexes and
their rebuild, every field mapping, bad entries skipped, and every degraded answer. Version 3's
`Object` is in `tests/test_foreverdb.lua`: the name, a shared name, a nameless row, a row that is
not a table, a non-string or empty name, an absent `obj`, a fresh table, and nil when unavailable.
`tests/test_foreverdb_spots.lua` covers version 4: each `Spots` origin and their precedence, the
formula on hand-worked points, the overlap pick, the no-polygon fallback and nil off every region,
malformed `umaa`, `zbord`, `spw` and `spz` rows, the memo's fresh tables and rebuild, `VendorPriceAt`'s
two origins and `VendorPrice`'s lowest-of-both, `FullStatus` never loading, `LoadFull`'s combat refusal
(not kept), its single load, its cost, its refusals and `"reshaped"`, and `Status`' Full fields.
Version 5's cases are in `tests/test_foreverdb_lookups.lua`: `ItemSources` preferring Full's rows
once Full is loaded (by `LoadFull()` or by another addon) and falling back to the base's before, a
Full with no row or a reshaped table or row reading as absent, `vendorInfo`'s limit from `vlim` in
the base and in Full (version 8; a 0 count or a reshaped `vlim` as no limit), its `stack` from `vendx`'s
`s`, else `vp`'s second field, a stacked vendor row that is not limited and a 0 stack as no stack, `SkinnedFrom`, `VendorPrice` and `VendorPriceAt`
reading Full, and `Status().sources`, which never loads.
Version 7.1's creature lookups read kit revision 77's rows (a rare stalker, a class mentor, a
profession artisan, an invented fang, pelt, tonic and pattern, the fangs and the lost errand, `qx`
positions 8 and 9, and `nsvc`, `gold`, `iprice`, `rarenpc`, `trainer`, `recipe`, `qflag`, `qgone`,
`qrw`, `vlim` and Full rows that differ from the base's; [its document](../testkit/version-77-docs.md)).
`tests/test_foreverdb_creatures.lua` covers the index-backed members: every mapping and order, every
degraded answer, bad ids, fresh tables, the index kept with its table and rebuilt when it is swapped,
the combat refusal and an index built before combat answering in it, the digit search in combat,
`PrepareIndexes`, `IndexStatus` with and without `debugprofilestop`, and the Full swap.
From 12.5.3.1.1.1 `tests/test_foreverdb_creatures_step.lua` covers Full over the same skins and vendors: both
kept with `how`, their origins before, during and after the comparison, every answer equal to a fresh
build's, one changed cell of four kinds rebuilding, and the comparison stepped.
`tests/test_foreverdb_store.lua` covers `UseIndexStore`: a second session answering from the copy with no
table walked, the key's four parts, a database with no hash, fourteen bad parts, rubbish, Full before and
after, combat, and a payload without the file. A suite makes a reload by handing the library a deep copy
of the store after `__reset()`.
`tests/test_foreverdb_creatures_step.lua` covers `PrepareIndexesStep`: a build over many calls with
the synchronous answers, base and Full; the clock budget; the combat refusal keeping progress; Full
loaded mid-build; the lookups once a host steps (unavailable before a build, the old index while a
rebuild steps, no rebuild of a swapped table); `PrepareIndexes` after stepping; the never-load
guarantee; and the packed entries at their extremes. From 9.3.2 it also covers `itemNames` and
`IndexReady`: the index stepped and named in `IndexStatus()`, `SearchItems` once a host steps (no
build, the id row, the synchronous answers once built), unchanged before a host steps (built on first
use, in combat too), `PrepareIndexes`' index read by `SearchItems` and the shell's taken over, a
swapped `item` table, and every `IndexReady` reason.
From 10.3.2 `tests/test_foreverdb_lookups.lua` covers `ItemSources`' kinds and `ItemSourceCounts`:
every single kind and two pairs against the whole answer for seven fixture items, base and Full; the
default unchanged for a missing or non-table `kinds`; the set form, an unknown name, a repeat and an
empty list; `origin` over the asked kinds alone; a fixture counting every read of `drop`, `odrop`,
`idrop`, `vend`, `vendx`, `vp` and `vlim` (base and Full) proving each kind reads only its tables;
every count against the whole answer's lengths, base, Full and over reshaped rows; nil for no source,
a bad id and every unavailable preset; and no row table, no `table.sort` call and no vendor entry read
by `ItemSourceCounts`.
`tests/test_foreverdb_npc_rows.lua` covers the one-row members, Full's rows among them.
From 11.4.3.1 `tests/test_foreverdb_toys.lua` covers `IsToy`: the base's table, an entry's value, bad
ids, every unavailable answer and ForeverDB_Full's table when the base has none, over the kit's fake
with a `toy` table of invented ids added per case (the kit's fixture carries none).
From 12.5.3.1.1.1 the kit's fixture has invented `seen` and `seenq` rows, and the `foreverdb seen:` cases in
`tests/test_foreverdb_npc_rows.lua` and `tests/test_foreverdb_lookups.lua` cover the two fields: which
table wins, ten bad entries, Full's rows, the lookups that never have them, and neither table there.
`tests/test_foreverdb_sources.lua` covers `ForeverDBSources.lua`: the chance text case by case, the test
names, the order, every field, what is left out and counted, a canned reader in a library that raises, the
merge and its samples, unchanged input, and `Readable` never loading.
`ItemVendors`' cases are in `tests/test_foreverdb_lookups.lua` too: the same `vendors` and
`vendorInfo` as `ItemSources` with Full loaded and not, `origin` both ways, nil for an item that drops
but has no vendor, a bad id and every unavailable preset, a fresh table each call, and a fixture
whose `drop`, `odrop`, `idrop` and `world` tables count every read (base and Full) proving it reads
none. `QuestsSourcingItem`'s cases are in `tests/test_foreverdb_lookups.lua`, over the kit's fixture with
invented `qx` position 18 entries added by the suite itself (the kit's rows are unchanged): the
mapping, a list in position 18, an item both objective and source of one quest answered by both
members, a quest with no `quest` row, bad entries, every degraded answer, fresh rows and the shared
index; and `preQuests` reading position 4 alone.

## Degradation

A host resolves the major with `LibStub("LibKa0s-ForeverDB-1.0", true)` and needs a stand-in when it
is absent (a partial payload, or an addon whose `CLAUDE.md` says `LibKa0s forever: no.`). The stand-in
answers these values, whatever it is asked:

| Member | The stand-in's answer |
|---|---|
| `Available`, `LoadFull`, `PrepareIndexes`, `PrepareIndexesStep`, `IndexReady`, `ScheduleLoad`, `RequestLoad` | `false, "missing"` |
| `IsLoaded`, `IsToy`, `Readable`, `IsTestSource` | `false` |
| `Status` | `{ present = false, loaded = false }` |
| `FullStatus` | `"missing"` |
| `VendorPrice`, `VendorPriceAt` | `nil, nil` |
| `SearchItems`, `QuestsForItem`, `QuestsSourcingItem`, `RewardFrom`, `SkinnedFrom`, `QuestsOf`, `SearchNPCs`, `SearchQuests`, `MergeNamedObjects` | `{}` |
| `DropsOf`, `SkinsInto`, `VendorItems` | `{}, nil` |
| `DescribeSources` | `{}, { unnamed = 0, test = 0 }` |
| `IndexStatus` | `{}, { pending = false, stepping = false }` |
| `LoadMoment(false)`, `LoadMoment(true)` | `"use"`, `"never"` |
| `LoadStats` | `{ requests = {}, fullRequests = {}, loaded = false, fullLoaded = false }` |
| `LoadLine` | `"ForeverDB load: nothing asked, nothing loaded"` |
| `LOAD_DELAY` | `5` |
| every other member, `UseIndexStore`, `ChanceText` and `WithdrawLoad` among them | nil |

Each `{}` is a fresh table. **The kit holds a host to this table:** from kit revision 83
`T.assertDegradation(stub, "LibKa0s-ForeverDB-1.0", "<Addon>")` calls every member the stub has and lists
every answer that differs, beside `T.assertSurfaceParity`, which names the members it lacks. The values are
data in the kit (`testkit/degradation.lua`), so a new member adds its line there and here in the same change.
Earlier documents named none of the load scheduler's members and gave `IndexStatus` one value.

A payload whose shell is 7 or later but which lacks `ForeverDBCreatures.lua` has none of the 7.1 members:
resolve each with a type check. Likewise a payload whose shell is 11 or later but which lacks
`ForeverDBSpots.lua` has neither `Spots` nor `WorldToMap`, and one whose shell is 12 but which lacks
`ForeverDBSources.lua` has none of its five.

The library itself answers the same way when the major is present but ForeverDB is not readable
(off Forever, missing, a failed load, a reshaped global), and when a table it reads is absent or not
a table:

| Member | Unavailable, or its table absent | A bad id | Bad entries |
|---|---|---|---|
| `SearchItems` | `{}` | n/a (a non-string or short query is `{}`) | a row that is not a table, or has no string name, or a non-numeric key, is not indexed |
| `QuestsForItem` | `{}` | `{}` | a non-numeric quest or item id, a position 10 that is not a list, a non-numeric prequest is skipped |
| `QuestsSourcingItem` | `{}` | `{}` | as `QuestsForItem`, over position 18: an entry that is not an id (or a list entry that is not one) is skipped |
| `RewardFrom` | `{}` | `{}` | a non-numeric quest id is skipped; a repeat is answered once |
| `StartsQuest` | nil | nil | a `start` value that is not an id is nil |
| `DescribeSources` | `{}, { unnamed = 0, test = 0 }` for an item id | the same | a source that is not a table, or whose id is no number, is skipped; an object with no name is left out and counted |
| `Readable` | `false` | n/a | n/a |
| `ItemVendors` | nil | nil | a `vend` entry that is not an id is skipped; nil when none is left |
| `ItemSourceCounts` | nil | nil | an entry `ItemSources` skips is not counted |
| `SkinnedFrom` | `{}` | `{}` | a pair with a bad creature id is skipped; a chance outside 0..10000 is nil |
| `Object` | nil | nil | a row that is not a table, or a name that is not a non-empty string, is nil |
| `Spots` | nil | nil | see *Spots*: a row with no usable point passes to the next table |
| `IsToy` | `false` | `false` | an entry that is neither a number nor `true` is `false` |
| `WorldToMap` | nil | nil (a non-number or a continent that is not a whole number from 0) | see *World to map* |
| `VendorPriceAt` | `nil, nil` | `nil, nil` | a price that is not a number, or is negative, is no answer from that table |
| `DropsOf`, `SkinsInto` | `{}, nil` (and in combat before its index is built) | `{}, nil` | a pair whose creature is not an id is skipped; a chance outside 0..10000 is nil |
| `VendorItems` | `{}, nil` (as `DropsOf`) | `{}, nil` | an item key that is not an id is skipped; a price, stack or count that does not read is nil |
| `QuestsOf` | `{}` (as `DropsOf`) | `{}` | a `qg` / `qe` entry that is not `"c<id>"`, a `qx` 8 entry that is not an id, and a repeat are skipped |
| `SearchNPCs`, `SearchQuests` | `{}`; the digit id row still answers in combat | n/a | a row with no string name or title, or a non-numeric key, is not indexed |
| `Services`, `Rare`, `Money`, `ItemPrice`, `Trains`, `RecipeTaught` | nil | nil | see *One creature's rows*, *What a trainer teaches* and *Who teaches a recipe* |
| `QuestInfo` | nil | nil | an objective or reward entry that is not an id is skipped |

## Adopting it

1. Re-vendor v1.114.0 or later, whole-folder (v1.115.0 or later for the version 2 lookups, v1.116.0
   or later for `Object`, v1.117.0 or later for version 4's spots, prices and ForeverDB_Full,
   v1.127.0 or later for version 5's Full source rows and vendor stock, v1.136.0 or later for version
   7.1's creature lookups, v1.137.0 or later for version 8's `vendorInfo` limit from `vlim`, v1.138.0
   or later for version 9.2.2's `WithdrawLoad` and `FullStatus()`'s `"failed"`, and for version
   9.3.2's stepped item-name index and `IndexReady`, and version 10.3.2's `ItemSources` kinds and
   `ItemSourceCounts`, v1.141.0 or later for version 11.4.3.1's `IsToy`, v1.148.0 or later for
   version 12.5.3.1.1.1's `UseIndexStore`, `DescribeSources` and its four neighbors, and the drop rows' `seen` and `looted`, v1.150.0 or later for
   version 12.6.3.1.1.2's `RecipeTaught`).
2. Add `ForeverDB` to the TOC's `## OptionalDeps` (and, if wanted, `forever-db` to `.pkgmeta`'s
   `optional-dependencies`). Never to `## Dependencies`.
3. Gate the feature on Forever (clients-§4), and make its first lookup where the player asked for it.
   From version 6 the library refuses that load in combat (`"combat"`, not kept), so a host drops its
   own combat guard around the first lookup and treats `"combat"` as "ask again later".
4. Show the feature only when `Available()` answers true; where the player would look for it, say
   that it needs ForeverDB.
5. Test it on the kit's fake with `present`, `missing` and `reshaped`, and on the Retail profile that
   it stays inert.
6. Record the memory the load adds in the perf ceiling of the addon that loads it.
7. To read ForeverDB_Full, call `LoadFull()` where the player asked for the feature (never from a
   tooltip, never in combat: wait for `PLAYER_REGEN_ENABLED`), check `FullStatus()` first, list
   `ForeverDB_Full` in `## OptionalDeps` too, clear whatever the host cached from `Spots` once it
   loads, and record `FullCost()` in the host's diagnostics and perf notes. From version 5 the same
   load widens `ItemSources`, `SkinnedFrom` and `VendorPrice`: clear what the host cached from them
   too, and print `Status().sources` in the host's diagnostics.
8. For the creature lookups (7.1), **step the builds**: call `PrepareIndexesStep(budgetMs)` once a
   frame (4 ms, say) from the frame after the host's first lookup loaded ForeverDB until it answers
   `true`, and start stepping again after `LoadFull()`, so no frame pays for a whole build. Once a
   host steps no lookup builds, so treat `{}, nil` as "cannot say now" and ask again when the step
   answers `true` (`IndexStatus()`'s second value says whether anything is pending). A host may
   instead call `PrepareIndexes()` once out of combat at the same moments; over ForeverDB_Full that
   is a frame of most of a second. Print `IndexStatus()` in the host's diagnostics and record its
   build costs in the host's perf notes. Clear whatever the host cached from the creature lookups
   when ForeverDB_Full loads, and again when the rebuild finishes.
9. Where a host reads only an item's vendors from `ItemSources`, call `ItemVendors` instead
   (version 7): same `vendors` and `vendorInfo`, nil for "no vendor", and none of the drop rows built
   and sorted.
10. (9.2.2) Where the host's feature can be turned off while its `RequestLoad` is pending, call
   `WithdrawLoad(host)` in the stand-down, and treat `FullStatus()`'s `"failed"` as "Full will not
   load this session": stop offering the load and say why where the player asked for it.
11. (9.3.2) A host that steps the builds and searches items: where `IndexReady("itemNames")` answers
   `false, "pending"`, show "Indexing..." in the result list, keep the query, and run the search again
   once it answers true (check it after each `PrepareIndexesStep` call). The same reads hold for
   `npcNames` and `questTitles`. Run only the open group's search on a keystroke; the other groups'
   counts can come from the same members a frame later.
12. (10.3.2) A host that shows an item's sources a tab at a time labels every tab from
   `ItemSourceCounts(id)` and builds the open tab's rows with `ItemSources(id, { kinds = { ... } })`
   when it is first opened, keeping what it built for the item. Read a kind's nil as "not asked",
   and a nil answer to a part as "nothing of these kinds".

## What is not here

- **ForeverDB's other tables.** Achievements, areas, flight paths, quest texts, Shortest Path
  Forever's data and the rest are not read in version 8.1; a later minor adds what a host asks for.
  `vendx`'s requirements (`r`) are not read. Pickpocket loot has no table in ForeverDB.
- **A verdict on a creature.** The creature lookups answer facts: con color, whether a quest is in
  the player's log, which drops the player still needs and what a kill is worth to them are the
  host's to work out.
- **A creature's spots.** `Spots("npc", id)` (version 4) is the reader; the creature lookups add none.
- **Reagents.** ForeverDB carries no recipe reagent lists, so "what is this item crafted into" is not
  here; Drop Watcher ships its own table from the client's DB2.
- **A verdict on a quest.** `QuestsForItem` answers the masks and prequests; whether the player can take
  the quest, has it or has done it is the host's to read from the client.
- **ForeverDB_Full's other tables, and ForeverDB_Locales.** Of Full, version 8.1 reads `spz`, the
  source rows and the creature lookups' rows named under *The field mapping*; `world`, `npc`, `item`,
  `quest`, `qg`, `qe`, `qx`, `qflag`, `qgone` and `recipe` are the base's.
- **A merge of Full's row with the base's.** Full's row replaces the base's whole for that table and
  key; the base's slice of an uncapped row adds nothing.
- **`C_Map.GetMapPosFromWorldPos`.** The conversion is the library's own, over ForeverDB's tables, so
  it is pure and headless; the client API is unprobed on Forever. A host may compare the two in game.
- **A diagnostics-line change.** `LibKa0s-DebugLog-1.0`'s report prints the ForeverDB line as version 3
  did (its running-minors line names `ForeverDBCreatures 6` beside `ForeverDB 12`); the Full state and
  `sources` are in `Status()`, and the index costs in `IndexStatus()`, for a host's own diagnostics to
  print.
- **Any copy of the data.** This major reads the live global and copies only the fields it answers.
- **Events and timers.** ForeverDB is static data; nothing here watches anything, and nothing here
  schedules a frame. A host that loads ForeverDB_Full steps (or calls `PrepareIndexes()`) again
  itself; the library does not notice the load until the next call.
