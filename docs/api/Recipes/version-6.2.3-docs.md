# `LibKa0s-Recipes-1.0` — version 6.2.3

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Recipes surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Recipes-1.0` |
| Files and minors | `Recipes.lua` minor **6** · `RecipesForever.lua` minor **2** (`DATA_MINOR`, generated) · `GatherNodes.lua` minor **3** (`GATHER_MINOR`) |
| Shipped in | v1.149.0 |
| Status | **Current** |
| Supersedes | [version 5.2.2](./version-5.2.2-docs.md) (v1.148.0) — the same surface; `GatherNode` read a name alone |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); `LibKa0s-Compat-1.0`'s `IsForever`, read once at load by the two data files, with no floor; `LibKa0s-Stepper-1.0` with `Index` (since 5: `StepperIndex.lua` 1), read at load. At call time, each optional and with no floor: `LibKa0s-ForeverDB-1.0`'s `Readable` and ForeverDB's own `ForeverDBAPI.GetGatherNode` (since 6, for `GatherNode`'s `id`) |
| Confirm in-game | `LibStub("LibKa0s-Recipes-1.0").MODULES` → `{ Recipes = 6, RecipesForever = 2, GatherNodes = 3 }`; `LibStub("LibKa0s-Recipes-1.0").Build()` → `"1.60.1.71139"` on WoW Forever, nil elsewhere |

## What changed at this version: `GatherNode` takes an object id (`LK-176`, LibKa0s#176)

Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`. `Recipes.lua` 5 -> **6** and `GatherNodes.lua` 2 -> **3** (a comment; its rows are unchanged); `RecipesForever.lua` does not move. No member is added or removed.

- **`GatherNode(name, id)`**: `id`, optional, is the object's id. With one, and with ForeverDB loaded, the profession and the skill are ForeverDB's own, read at that call through its public `ForeverDBAPI.GetGatherNode(id)`. Its build of 2026-12-27 has 152 nodes, 120 of them with a skill.
- **What ForeverDB lacks comes from the curated list, by name, field by field.** The list lends its skill only to a node of its own profession. **`skill` is nil when neither knows it**, which an answer by name never is.
- **An id ForeverDB has no node for, and a fishing pool, answer by name**, as does every call without an id, without ForeverDB, with a ForeverDB too old for `GetGatherNode`, and off WoW Forever. `ForeverDB` is never loaded by this: a host that wants the richer answer loads it as it does today.
- `GatherKind(name, item)` does not take an id and answers as it did.
- No row of ForeverDB is in this repo (it is GPL-3.0, the library MIT).

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `Recipes` 5 or `GatherNodes` 2 re-pins 6 and 3. **To adopt:** pass the object's id where the host has one (TradeCraft's `modules/Classify.lua` and `modules/RecipeCard.lua`), read a nil `skill` as "not known", and write a smoke row with a blank Result.

Cases: `tests/test_recipes.lua`, three new, two of them red under 5.2.2; the third pins every way the answer falls back to the name.

## What changed at version 5.2.2: `GatherKind` (`LK-144B`), and the build runs on `Stepper.Index` (`LK-19B`)

`Recipes.lua` moves 4 -> **5** and `GatherNodes.lua` 1 -> **2** (a comment; its rows are unchanged); `RecipesForever.lua` does not move. **One member is added, none is removed, and no answer changed**: `IndexStep`, `IndexReady`, `StartIndexing`, the sync fallback and every lookup answer as they did. Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, items `LK-19B`, for SearchMaster#19, and `LK-144B`, for LibKa0s#144.

- **`GatherKind(name, item)`**, new: what gathering an object is and the skill it needs (*What gathering an object is*). The rules are Search Master's, moved, so TradeCraft tells the same veins.
- The slice, the coroutine, the dropped job and the notice are [`Stepper.Index`](../Stepper/version-3.1-docs.md)'s now, and this file's own copies are gone. The index is named `LibKa0s-Recipes index` and steps in combat, as before: pausing is the host's stepper's.
- **It needs a Stepper with `Index`.** The whole-folder copy brings it. A payload without `StepperIndex.lua` registers no Recipes, so `LibStub("LibKa0s-Recipes-1.0", true)` is nil there.
- `lib.__built` and `lib.__job` keep their meaning for a test or a perf file that sets them to nil to start over.

**What a consumer owes:** nothing in code. A suite pinning `Recipes` 4 re-pins to 5 and one pinning `GatherNodes` 1 to 2; a stub of the surface adds `GatherKind`; a harness that loads library files by name loads `StepperIndex.lua` before `Recipes.lua`.

## What changed at version 4.2.1: the index build's load-time notice (`LN-LK-01`)

`Recipes.lua` moved 3 -> **4**; `RecipesForever.lua` and `GatherNodes.lua` do not move. No member is
added or removed, and every answer is unchanged. Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`,
item `LN-LK-01`: the owner's chat notice for load-time indexing.

- **The index job announces itself** as LibKa0s-Stepper-1.0's shared Announce job `"recipes"`
  (Stepper minor 2, resolved at call time, no floor): the job's creation begins it, the build's finish
  (`lib.__built` set) ends it with the steps it took, and a job dropped for swapped data, or whose
  builder raised, is dropped unprinted. The job is one however many steppers advance it (Item Search's
  and TradeCraft's) and the sync fallback finishes the same job, so it is announced once, by the one
  host Announce attributes it to (*The load-time notice* below).
- With no Announce host registered only the Active guard is read: no table, no closure.

## What changed at version 3.2.1: the stepped index build (LibKa0s#158)

`Recipes.lua` moves 2 -> **3** and `RecipesForever.lua` 1 -> **2** (regenerated from the same bundle, `docs/seed-research/2026-12-04-forever-recipes`: the same recipes, written in parts); `GatherNodes.lua` does not move. Three members are added and none removed. `IR-LK-158` of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`.

Ka0s TradeCraft warmed the recipe index in one idle frame (audit X-4 of the perf, loads and windows run, 2026-12-19): the builder, the walk into two indexes and a sort of every spell, in one go. The owner's ruling (2026-12-21, #158): the build is stepped, each step within the 5 ms step budget, and the generator writes the builder in parts only if the builder alone measures over 5 ms offline.

- **`IndexStep(budgetMs)`** (**3**): advances the build by one step of about `budgetMs` (default 5): `true, nil` once built, or when no data file registered; `false, "pending"` while work remains. Each list is sorted on its own once the walk is done, so no step holds a sort of every spell.
- **`IndexReady()`** (**3**): `true, nil` when a lookup answers from a whole index without building (built, or no data file); `false, "pending"` while a stepped build is under way; `false, "unbuilt"` before any. Never builds.
- **`StartIndexing(descriptor)`** (**3**): a new `LibKa0s-Stepper-1.0` stepper whose step is `IndexStep`, started; the descriptor's `name`, `budget`, `combat`, `lifecycle`, `onDone` and `debug` are passed to it (`name` defaults to `"LibKa0s-Recipes index"`). Answers the stepper, which the host's stand-down cancels, or nil when the index is ready already (`onDone` is not called) or the Stepper major is not loaded.
- **The sync fallback.** `Get`, `ByReagent`, `ByMade` and `Count` are unchanged: before the index is ready, the call builds it in the caller's frame, going on from where the steps were (never starting again, never running the builder twice). A host that needs an answer now calls them; a host that does not reads `IndexReady()` first.
- **The builder in parts** (`RecipesForever.lua` **2**). The ruling's measurement, the builder alone in one call over invented recipes in the generated shape (`tests/fixture_recipes_large.lua`), Lua 5.1, one machine, ms:

  | Recipes | A fresh process (min / median / max of 15) | `tests/perf.lua`, after the ForeverDB benches |
  |---|---|---|
  | the shipped table, 2,494 | 1.59 / 1.64 / 3.06 | — |
  | 2,494 invented | 1.27 / 1.31 / 1.54 | 4.2 to 5.1 (largest of five calls, five runs) |
  | 5,000 invented | 2.43 / 2.52 / 2.79 | 8.1 to 11.6 |
  | 10,000 invented | 4.97 / 5.17 / 5.81 | — |

  A clean heap keeps the shipped size near 1.5 ms, but the same call in the perf run's worn heap (and a client's heap is worn) measured past 5 ms, so the generator writes the builder in parts: at most 250 recipes a part (`tools/seeds/recipes.py`'s `PART_SIZE`), plus one part for the `yields()`, `shared()` and `teachers()` rows, eleven parts for the shipped table. A stepped build runs a part at a time and reads the clock after each; over 5,000 invented recipes in parts it took 3 or 4 steps, the largest 5.0 to 5.2 ms, where the one-call builder's first step was 6.7 to 9.2 ms. The whole build in one go measured 14.3 to 18.7 ms there. The figures are `tests/perf.lua`'s `recipes.*` scenarios.

## What this major is

WoW Forever's recipes as data: what each recipe takes and makes, its skill ranks, the item that teaches it, and the gathering nodes a host names a skill for. The client answers a recipe's reagents only for the open profession's learned recipes (`C_TradeSkillUI.GetRecipeSchematic`), so a chain across professions, or a recipe the player has not learned, has no live answer; ForeverDB has no reagent lists. A host's live schematic wins for the open profession; this table answers everything else.

## Lib-level surface

| Member | Answers |
|---|---|
| `Build()` | The `wowf` build the table was generated from (`"1.60.1.71139"`), or nil when no table registered (any client but WoW Forever). Builds nothing. |
| `Get(spell)` | The recipe record, or nil (an unknown spell, or an argument that is not a number). |
| `ByReagent(item)` | The spells that use `item` as a reagent, in ascending spell order; a fresh empty list when none (since 2; one shared table before). |
| `ByMade(item)` | The spells whose `made` is `item`, in ascending spell order; a fresh empty list when none (since 2). An enchantment (no `made`) is in no list. |
| `GatherNode(name[, id])` | `{ prof = "herbalism" \| "mining", skill = n }` for a gathering node, or nil. By its English object name from the curated list; with the object's `id` (since 6) from ForeverDB first, where it is loaded, and `skill` is nil when neither knows it. Fishing has no per-node skill on this client: no pool is listed, and an `id` that is one answers by name. |
| `GatherKind(name[, item])` | `prof, skill` (exactly two values): `"fishing"`, `"mining"`, `"herbalism"` or nil, and the curated node's skill or nil. The one lookup that answers on every client (since 5.2.2). |
| `Count()` | The number of recipes; 0 when no table registered. |
| `IndexStep(budgetMs)` | Advances the index build one step of about `budgetMs` ms (default 5): `done, reason`, exactly two values: `true, nil` built (or no table), `false, "pending"` while work remains (since 3). Usable as a Stepper step as it is: `step = R.IndexStep`. |
| `IndexReady()` | `ready, reason`: `true, nil` built (or no table), `false, "pending"` under a stepped build, `false, "unbuilt"` before any. Never builds (since 3). |
| `StartIndexing(descriptor)` | Starts a `LibKa0s-Stepper-1.0` stepper over `IndexStep` (descriptor: `name`, `budget`, `combat`, `lifecycle`, `onDone`, `debug`, all optional) and answers it; nil when ready already (since 3). The build is one shared job: two hosts' steppers advance the same build. |

Every member takes a colon call as well (`R:Get(spell)`).

### What gathering an object is

`GatherKind(name, item)` reads the object's English name, then the item it was found under. `item` is optional: `{ name, classID, subclassID }`. The first line that fits answers:

| Answer | When |
|---|---|
| `"fishing"` | the name holds "School", or is Floating Wreckage, Floating Debris, Oil Spill or Patch of Elemental Water; or it holds "Pool" and the item is not a quest item (class 12) |
| `"mining"` | the name holds "Vein", "Deposit" or "Obsidian Chunk" |
| `"herbalism"` | `GatherNode(name)` is a herb |
| `"herbalism"` | the item is a herb (class 7, subclass 9) with the object's own name |
| nil | anything else, such as a chest or a crate |

`skill` is the curated node's, and only when that node is of the profession answered: nil for every fishing node, for a node the list lacks and off WoW Forever. A curated mining node with none of the three words in its name would answer nil; there is none in the list today.

### The record

```
{ skillLine, skillLines?, min, yellow, gray, made?, madeMin?, madeMax?, name?, taught?, taughtBy?,
  reagents = { [item] = count } }
```

- `skillLine` is the profession's skill line; `skillLines` is set only on a recipe two professions share, every line in `SkillLineAbility` order.
- `min`, `yellow`, `gray` are `MinSkillLineRank`, `TrivialSkillLineRankLow`, `TrivialSkillLineRankHigh`; green is `floor((yellow + gray) / 2)`.
- `made` is the item made, nil for a recipe that makes none (an enchantment). `madeMin` and `madeMax` are set exactly when `made` is: 1 and 1 for most recipes. **A host's craft maths reads `madeMin`**, so a count is never optimistic.
- `name` is the recipe's name, nil when the build has none.
- `taught` is the item that teaches the recipe (the lowest id), nil for a trainer's recipe; `taughtBy` lists every such item, ascending, set only when more than one teaches it.
- `reagents` maps each reagent item to its count.

## The rules every member obeys

1. **Lazy.** Nothing is built at file load. The first recipe lookup (`Get`, `ByReagent`, `ByMade`, `Count`) runs `RecipesForever.lua`'s builder once, indexes what it answers and lets the builder go; the first `GatherNode` that finds a name to look up does the same for `GatherNodes.lua`'s. `Build()`, `IndexReady()` and `StartIndexing()` build nothing in the caller's frame.
2. **WoW Forever only, decided at load.** `RecipesForever.lua` and `GatherNodes.lua` register their minors on every client (so `MODULES` and the versioning gate read the same everywhere), and their builders only when `LibKa0s-Compat-1.0`'s `IsForever()` answers true at load. On any other client the rows are never kept, and every member answers its empty form: nil, 0, or a fresh empty list. ForeverDB is not readable there either, so `GatherNode`'s `id` changes nothing. A host vendoring LibKa0s on Retail pays for compiling the file once and keeps nothing. `GatherKind` is the exception: its name rules read no table, so it answers on every client, there without a skill.
3. **Shared and read-only.** `Get` answers the table's own record and `ByReagent` / `ByMade` the index's own list, never a copy: a caller **MUST NOT** edit them, nor `GatherNode`'s record, which is the list's own when it answers by name. An empty list is the exception: from version 2 it is a fresh table each call, the caller's to keep or fill (version 1's one shared table raised on assignment only, and `table.insert` or `rawset` wrote through it).
4. **No pcall and no raise on a bad argument**: an id that is not a number, or a name that is not a string, is no answer.
5. **Stepped, with the lookups as the sync fallback** (since 3). `IndexStep` (or a stepper from `StartIndexing`) builds the index a budget at a time: the builder a part at a time, then the walk into the two indexes, then each list's sort, yielding between entries once the step's budget (`debugprofilestop`, read bare at call time; without it 200 entries a ms) is spent. A lookup before the steps finish finishes the build in its own frame from where the steps were. A data file loaded mid-build (or the kit's fake swapped in or out) drops the build under way, and the next step or lookup starts on the new table. A builder that raises clears the build and raises from the step or lookup that ran it.

## The data seam (internal)

Not host contract (`__`), written here because the kit's fake uses it. A data file sets `lib.__data = { build = "<wowf build>", rows = function() return recipes end, parts = n, part = function(i, t) end }` (`parts` and `part` from version 3: `part(i, t)` fills `t` with part `i` of `n`; a seam with `rows` alone, as the kit's fake installs, is built in one call) and `lib.__gather = function() return nodes end`, and clears `lib.__built` / `lib.__gatherBuilt`, so a newer data file loaded after a lookup is indexed again. Both data files pair on the shell's minor (`__dataMinor` / `__dataShellMinor`, `__gatherMinor` / `__gatherShellMinor`), as `CorePixel.lua` does.

## The data files

- **`RecipesForever.lua`** is GENERATED by `tools/seeds/recipes.py`, its builder in parts of at most 250 recipes from `DATA_MINOR` 2, from a frozen bundle under `docs/seed-research/<date>-forever-recipes/`; its header names the build, the date, the extract's sha256, the bundle and `Minor:` (its `DATA_MINOR`, which `apply` raises whenever the bytes change). `tools/seeds/test_recipes.py` fails when the shipped file differs from the generator's output. The procedure is [`docs/validate-seeds.md`](../../validate-seeds.md), flavor `forever-recipes`.
- **`GatherNodes.lua`** is HAND-CURATED: 28 herbs, 15 veins and deposits and 6 "Ooze Covered" variants, each at the classic client's minimum skill, moved unchanged from Item Search. No ForeverDB row is copied: `GatherNode(name, id)` reads ForeverDB's at call time (since `Recipes.lua` 6).

Both are Blizzard game data from the client's own DB2 or the game's own facts; nothing here or in the kit's fake is a ForeverDB row (GPL-3.0).

## The load-time notice

**Since 4** (`LN-LK-01`). The index job is the seam for LibKa0s-Stepper-1.0's load-time announcer
(its version 2 document, *The load-time announcer*): the job's creation calls `Announce:Begin(nil,
"recipes")`, its finish `Announce:End(nil, "recipes", { steps = n })`, and a job dropped (its data
swapped, or its builder raising) `Announce:Drop(nil, "recipes")`. Whichever stepper or lookup creates
or finishes the job, it is announced once, by the first registered host whose `shared` lists
`"recipes"` and whose `enabled()` answers true. A build finished in one call (the sync fallback, or a
step that does it all) begins and ends in one frame, so the host's summary names it with no start line
of its own. A host neither calls Begin nor End for it, nor passes `announce` to `StartIndexing`.

## What a headless harness answers

`tests/_kit/mock_recipes.lua` (kit revision 70) installs an invented fixture (six recipes plus a two-recipe cycle, ids 990201 to 990401) and two invented nodes into the live major, under either kit profile, and counts the builder's runs: `local fake = dofile("tests/_kit/mock_recipes.lua").install(M)`, then `fake.builds`, `fake.gatherBuilds`, `fake.restore()`. `opts.none = true` installs no source, as on Retail. Without the fake, the real table answers under `KA0S_KIT_CLIENT=forever` and nothing under the default profile.

## Adopting it

```lua
local R = LibStub("LibKa0s-Recipes-1.0", true)
local rec = R and R.Get(spellID)
for _, spell in ipairs(R and R.ByMade(itemID) or {}) do ... end
```

A host that warms the index ahead of its first lookup (Ka0s TradeCraft's idle warm) starts it stepped, out of the frame it asks in, and cancels it at its stand-down:

```lua
indexer = R and R.StartIndexing({ name = "TradeCraft recipes", lifecycle = latch,
  onDone = function() indexed = true end })
-- standDown: if indexer then indexer:Cancel() end
-- before a lookup that must not build in this frame: if R.IndexReady() then ... end
```

A host whose winning copy has no Recipes major gets nil from `LibStub(..., true)`; a host on Retail gets the empty answers. Neither raises.

## Degradation

A host's stand-in for an absent major answers these values. From kit revision 83
`T.assertDegradation(stub, "LibKa0s-Recipes-1.0", "<Addon>")` holds it to them.

| Member | The stand-in's answer |
|---|---|
| `Build`, `Get`, `GatherNode`, `GatherKind`, `StartIndexing` | nil |
| `ByReagent`, `ByMade` | `{}`, a fresh table |
| `Count` | `0` |
| `IndexStep`, `IndexReady` | `true, nil` |

## What is not here

- No live read: the open profession's `GetRecipeSchematic` is the host's, and wins for that profession.
- No "known" state: which recipes the character has learned is the host's cache.
- No source policy: whether an item is gathered, bought or crafted is the host's classification, from `ByMade` and LibKa0s-ForeverDB-1.0.
