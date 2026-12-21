# `LibKa0s-Recipes-1.0` — version 2.1.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Recipes surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Recipes-1.0` |
| Files and minors | `Recipes.lua` minor **2** · `RecipesForever.lua` minor **1** (`DATA_MINOR`, generated) · `GatherNodes.lua` minor **1** (`GATHER_MINOR`) |
| Shipped in | v1.129.0 |
| Status | Superseded |
| Supersedes | [version 1.1.1](./version-1.1.1-docs.md) (v1.127.0 to v1.128.0) — every empty list was one shared table that raised on assignment but let `table.insert` and `rawset` write through to every later caller |
| Superseded by | [version 3.2.1](./version-3.2.1-docs.md) (v1.138.0) — the stepped index build: `IndexStep`, `IndexReady`, `StartIndexing`, and the builder written in parts |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); `LibKa0s-Compat-1.0`'s `IsForever`, read once at load by the two data files, with no floor |
| Confirm in-game | `LibStub("LibKa0s-Recipes-1.0").MODULES` → `{ Recipes = 2, RecipesForever = 1, GatherNodes = 1 }`; `LibStub("LibKa0s-Recipes-1.0").Build()` → `"1.60.1.71139"` on WoW Forever, nil elsewhere |

## What changed at this version: an empty list is a fresh table (`LKA-20`)

`Recipes.lua` moves 1 -> **2**; the two data files do not move. No member is added or removed.

The library's 2026-12-08 review (`F-006`, `LKA-20` of Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/`) found version 1's shared empty answer only half read-only: its
metatable's `__newindex` raised on `t[k] = v`, but `table.insert` and `rawset` bypass `__newindex`
and wrote straight into the one table every later empty answer returned, so the next host's "no
recipes" list was not empty. Nothing reached it (Ka0s TradeCraft and Ka0s Item Search only read).

- **`ByReagent(item)` and `ByMade(item)`** (**2**): an empty answer (no list for the item, a
  non-number id, or no data on this client) is a **fresh table each call**, the caller's to keep or
  fill; no other caller sees what it writes. A non-empty answer is still the index's own list, which
  a caller **MUST NOT** edit (rule 3).
- The cost is one small table per empty lookup, which version 1 avoided; a host calling either in a
  hot loop over items that are mostly no reagent keeps its own empty sentinel.

## What this major is

WoW Forever's recipes as data: what each recipe takes and makes, its skill ranks, the item that teaches it, and the gathering nodes a host names a skill for. The client answers a recipe's reagents only for the open profession's learned recipes (`C_TradeSkillUI.GetRecipeSchematic`), so a chain across professions, or a recipe the player has not learned, has no live answer; ForeverDB has no reagent lists. A host's live schematic wins for the open profession; this table answers everything else.

## Lib-level surface

| Member | Answers |
|---|---|
| `Build()` | The `wowf` build the table was generated from (`"1.60.1.71139"`), or nil when no table registered (any client but WoW Forever). Builds nothing. |
| `Get(spell)` | The recipe record, or nil (an unknown spell, or an argument that is not a number). |
| `ByReagent(item)` | The spells that use `item` as a reagent, in ascending spell order; a fresh empty list when none (since 2; one shared table before). |
| `ByMade(item)` | The spells whose `made` is `item`, in ascending spell order; a fresh empty list when none (since 2). An enchantment (no `made`) is in no list. |
| `GatherNode(name)` | `{ prof = "herbalism" \| "mining", skill = n }` for a gathering node's English object name, or nil. Fishing has no per-node skill on this client and no node is listed. |
| `Count()` | The number of recipes; 0 when no table registered. |

Every member takes a colon call as well (`R:Get(spell)`).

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

1. **Lazy.** Nothing is built at file load. The first recipe lookup (`Get`, `ByReagent`, `ByMade`, `Count`) runs `RecipesForever.lua`'s builder once, indexes what it answers and lets the builder go; the first `GatherNode` does the same for `GatherNodes.lua`'s. `Build()` builds nothing.
2. **WoW Forever only, decided at load.** `RecipesForever.lua` and `GatherNodes.lua` register their minors on every client (so `MODULES` and the versioning gate read the same everywhere), and their builders only when `LibKa0s-Compat-1.0`'s `IsForever()` answers true at load. On any other client the rows are never kept, and every member answers its empty form: nil, 0, or a fresh empty list. A host vendoring LibKa0s on Retail pays for compiling the file once and keeps nothing.
3. **Shared and read-only.** `Get` answers the table's own record and `ByReagent` / `ByMade` the index's own list, never a copy: a caller **MUST NOT** edit them. An empty list is the exception: from version 2 it is a fresh table each call, the caller's to keep or fill (version 1's one shared table raised on assignment only, and `table.insert` or `rawset` wrote through it).
4. **No pcall and no raise on a bad argument**: an id that is not a number, or a name that is not a string, is no answer.

## The data seam (internal)

Not host contract (`__`), written here because the kit's fake uses it. A data file sets `lib.__data = { build = "<wowf build>", rows = function() return recipes end }` and `lib.__gather = function() return nodes end`, and clears `lib.__built` / `lib.__gatherBuilt`, so a newer data file loaded after a lookup is indexed again. Both data files pair on the shell's minor (`__dataMinor` / `__dataShellMinor`, `__gatherMinor` / `__gatherShellMinor`), as `CorePixel.lua` does.

## The data files

- **`RecipesForever.lua`** is GENERATED by `tools/seeds/recipes.py` from a frozen bundle under `docs/seed-research/<date>-forever-recipes/`; its header names the build, the date, the extract's sha256, the bundle and `Minor:` (its `DATA_MINOR`, which `apply` raises whenever the bytes change). `tools/seeds/test_recipes.py` fails when the shipped file differs from the generator's output. The procedure is [`docs/validate-seeds.md`](../../validate-seeds.md), flavor `forever-recipes`.
- **`GatherNodes.lua`** is HAND-CURATED: 28 herbs, 15 veins and deposits and 6 "Ooze Covered" variants, each at the classic client's minimum skill, moved unchanged from Item Search. No ForeverDB row is copied.

Both are Blizzard game data from the client's own DB2 or the game's own facts; nothing here or in the kit's fake is a ForeverDB row (GPL-3.0).

## What a headless harness answers

`tests/_kit/mock_recipes.lua` (kit revision 70) installs an invented fixture (six recipes plus a two-recipe cycle, ids 990201 to 990401) and two invented nodes into the live major, under either kit profile, and counts the builder's runs: `local fake = dofile("tests/_kit/mock_recipes.lua").install(M)`, then `fake.builds`, `fake.gatherBuilds`, `fake.restore()`. `opts.none = true` installs no source, as on Retail. Without the fake, the real table answers under `KA0S_KIT_CLIENT=forever` and nothing under the default profile.

## Adopting it

```lua
local R = LibStub("LibKa0s-Recipes-1.0", true)
local rec = R and R.Get(spellID)
for _, spell in ipairs(R and R.ByMade(itemID) or {}) do ... end
```

A host whose winning copy has no Recipes major gets nil from `LibStub(..., true)`; a host on Retail gets the empty answers. Neither raises.

## What is not here

- No live read: the open profession's `GetRecipeSchematic` is the host's, and wins for that profession.
- No "known" state: which recipes the character has learned is the host's cache.
- No source policy: whether an item is gathered, bought or crafted is the host's classification, from `ByMade` and LibKa0s-ForeverDB-1.0.
