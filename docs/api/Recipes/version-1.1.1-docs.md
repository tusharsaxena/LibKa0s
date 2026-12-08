# `LibKa0s-Recipes-1.0` — version 1.1.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Recipes surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Recipes-1.0` |
| Files and minors | `Recipes.lua` minor **1** · `RecipesForever.lua` minor **1** (`DATA_MINOR`, generated) · `GatherNodes.lua` minor **1** (`GATHER_MINOR`) |
| Shipped in | v1.127.0 |
| Status | Superseded |
| Supersedes | — (the first version of this major) |
| Superseded by | [version 2.1.1](./version-2.1.1-docs.md) (v1.129.0) — an empty list is a fresh table each call |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); `LibKa0s-Compat-1.0`'s `IsForever`, read once at load by the two data files, with no floor |
| Confirm in-game | `LibStub("LibKa0s-Recipes-1.0").MODULES` → `{ Recipes = 1, RecipesForever = 1, GatherNodes = 1 }`; `LibStub("LibKa0s-Recipes-1.0").Build()` → `"1.60.1.71139"` on WoW Forever, nil elsewhere |

## What changed at this version: the major is new (Ka0s TradeCraft, Task 0b)

The recipe table Ka0s Item Search generated (`core/RecipeReagentsForever.lua`, from Ka0s Drop Watcher before it, DropWatcher#17 and #19) and its hand-curated gathering nodes (`core/GatherNodes.lua`) move here, so Ka0s TradeCraft and Item Search read one copy (the TradeCraft design's "Recipe → reagent data", the owner's pick). Three things are new beside the move:

- **The yield.** Each recipe that makes an item carries `madeMin` and `madeMax`, from the build's `SpellEffect` effect 24. The wowf DB2 has no `EffectBasePoints` / `EffectDieSides`: it has `EffectBasePointsF` (the mean count) and `Variance` (the spread as a fraction of it), so `madeMin = round(base * (1 - Variance / 2))` and `madeMax = round(base * (1 + Variance / 2))`, each at least 1 (a base of 0 creates one item). On 1.60.1.71139, 105 of the 2,494 recipes make more than one item or a range; Coarse Dynamite reads 1 to 3, Heavy Dynamite 1 to 5, Smelt Bronze 2.
- **The reverse index** `ByMade(item)`: the recipes whose `made` is the item, which is how a host tells "crafted" from "gathered".
- **A fresh freeze** on the current `wowf` build, 1.60.1.71139 (`docs/seed-research/2026-12-04-forever-recipes/`). Against Item Search's 1.60.1.70938 table it has one recipe more (2,494) and one more taught by an item (1,976).

Item Search keeps its own copy until it adopts this major (the TradeCraft design's open question, default: a GitHub issue on Item Search).

## What this major is

WoW Forever's recipes as data: what each recipe takes and makes, its skill ranks, the item that teaches it, and the gathering nodes a host names a skill for. The client answers a recipe's reagents only for the open profession's learned recipes (`C_TradeSkillUI.GetRecipeSchematic`), so a chain across professions, or a recipe the player has not learned, has no live answer; ForeverDB has no reagent lists. A host's live schematic wins for the open profession; this table answers everything else.

## Lib-level surface

| Member | Answers |
|---|---|
| `Build()` | The `wowf` build the table was generated from (`"1.60.1.71139"`), or nil when no table registered (any client but WoW Forever). Builds nothing. |
| `Get(spell)` | The recipe record, or nil (an unknown spell, or an argument that is not a number). |
| `ByReagent(item)` | The spells that use `item` as a reagent, in ascending spell order; the shared empty list when none. |
| `ByMade(item)` | The spells whose `made` is `item`, in ascending spell order; the shared empty list when none. An enchantment (no `made`) is in no list. |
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
2. **WoW Forever only, decided at load.** `RecipesForever.lua` and `GatherNodes.lua` register their minors on every client (so `MODULES` and the versioning gate read the same everywhere), and their builders only when `LibKa0s-Compat-1.0`'s `IsForever()` answers true at load. On any other client the rows are never kept, and every member answers its empty form: nil, 0, or the shared empty list. A host vendoring LibKa0s on Retail pays for compiling the file once and keeps nothing.
3. **Shared and read-only.** `Get` answers the table's own record and `ByReagent` / `ByMade` the index's own list, never a copy: a caller **MUST NOT** edit them. Every empty list is one shared table, and writing to it raises.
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

## Moving to version 2.1.1

**Take it; nothing to change.** `ByReagent` and `ByMade` answer a fresh empty table where this
version answered one shared table, so a host that wrote into an empty answer (this version raised on
`t[k] = v` but not on `table.insert` or `rawset`) no longer changes anyone else's. A host that
compared an empty answer by identity against another (`a == b`) compares `#a == 0` instead. A suite
pinning `Recipes` 1 re-pins it. See [version 2.1.1](./version-2.1.1-docs.md).
