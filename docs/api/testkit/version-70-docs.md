# `testkit` — version 70

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 69](version-69-docs.md) lists, plus `mock_recipes.lua` |
| Version | **70** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.127.0 |
| Status | Superseded |
| Supersedes | [version 69](version-69-docs.md) — no fake for `LibKa0s-Recipes-1.0`, so a suite could only read the generated WoW Forever table, under the Forever profile alone, and could not count the major's builder runs |
| Superseded by | [version 71](version-71-docs.md) (v1.128.0, unreleased) — `Kit.run{ afterSuite = fn }`, the per-suite hook before the leak gate |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `70` |

Everything revision 69 describes is unchanged here except what follows. One file is added; no public
member of an existing file is added, removed or renamed, and no kit case is added, removed or
renamed. `framework.lua`'s `Kit.VERSION` is 70. The item is Task 0b of the Ka0s TradeCraft plan
(milestone M0b, the new major `LibKa0s-Recipes-1.0`, [its document](../Recipes/version-1.1.1-docs.md)).

## What changed

### `mock_recipes.lua`: the opt-in fake recipe table (new)

```lua
local MR = dofile("tests/_kit/mock_recipes.lua")
local fake = MR.install(M, opts)   -- M: the finished mock; LibKa0s-Recipes-1.0 must be loaded on it
```

`MR.install` puts an invented recipe table and two invented gathering nodes into the live
`LibKa0s-Recipes-1.0` through its internal data seam (`__data`, `__gather`), clears its built state, and
answers a handle. Nothing is built at install: the major's first lookup runs the fake's builder, so a
suite can prove the major is lazy and builds once. It works under either kit profile, because the
generated table registers on WoW Forever alone and the fake does not depend on it.

- `opts.recipes` / `opts.nodes` / `opts.build`: the table, the nodes and the build string the fake
  answers (defaults `MR.fixture()`, `MR.nodes()`, `MR.BUILD` = `"9.9.9.99999"`).
- `opts.none = true`: no source at all, as on a client the generated table does not register on.
- The handle: `fake.builds` and `fake.gatherBuilds` (builder runs so far), `fake.recipes` (the table
  answered), `fake.restore()` (the major's four seam fields as they were).
- `MR.fixture()`: seven invented recipes. Two make the bar (Mining's smelt and a Blacksmithing
  recipe), a potion with a yield of 2 to 3 taught by an invented scroll, a dagger two professions
  share, an enchantment that makes nothing, and a two-recipe cycle (dust A from dust B and back).
  Every id is in 990000..990999 and named in `MR.IDS`; every name is made up. Nothing is copied from
  the client's tables or from any database addon.

`testkit/README.md`'s file table gains its row. `tests/test_kit_inventory.lua` pins revision 70.
`tests/test_recipes.lua` is the fake's first reader.

## Moving to revision 70

Copy the whole folder again. Revision 70 adds `mock_recipes.lua`, opt-in, and changes no other file
but `framework.lua`'s `Kit.VERSION` and the README. A suite that pins `KIT_VERSION` at 69 re-pins it at
70.
