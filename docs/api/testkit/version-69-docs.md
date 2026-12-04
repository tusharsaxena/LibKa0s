# `testkit` — version 69

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 68](version-68-docs.md) lists |
| Version | **69** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.127.0 (provisional until the release) |
| Status | Superseded |
| Supersedes | [version 68](version-68-docs.md) — the ForeverDB_Full fake held `spz` alone, so nothing could exercise `LibKa0s-ForeverDB-1.0` minor 5's Full source rows or a `vendx` stock in Full |
| Superseded by | [version 70](version-70-docs.md) (v1.127.0) — adds `mock_recipes.lua`, the opt-in fake for `LibKa0s-Recipes-1.0` |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `69` |

Everything revision 68 describes is unchanged here except what follows. No file is added or removed,
no public member is added, removed or renamed, and no kit case is added, removed or renamed.
`framework.lua`'s `Kit.VERSION` is 69. The item is Task 0a of the Ka0s TradeCraft plan (milestone
M0a, `LibKa0s-ForeverDB-1.0` minor 5).

## What changed

### `mock_foreverdb.lua`: an ore, and ForeverDB_Full's source rows

`FDB.fixture()` and `FDB.fullFixture()` gain the rows `LibKa0s-ForeverDB-1.0` minor 5 reads
([its document](../ForeverDB/version-5-docs.md)), in ForeverDB's shape and **invented**, like every
other row of the fake (ForeverDB's data is GPL-3.0; the kit is MIT):

| Table | Rows | What a case can prove with them |
|---|---|---|
| base `item` | `ore` ("Invented Ore", 990110) | an item whose sources differ between the base and Full; the name holds no "blade" and no "fixture", so no `SearchItems` answer moves |
| base `drop`, `vend`, `vp` | the ore drops from the gnoll (1000), the vendor sells it, at 60 in `vp` | the base's capped answer: one creature, one vendor, no object |
| Full `drop` | the ore from the gnoll (1000), the kobold (500) and the wanderer (0, the rate unknown) | `ItemSources` preferring Full's row, three creatures against the base's one |
| Full `odrop` | the ore from the crate (3000) | a source table the base has no row in at all |
| Full `vend`, `vendx` | the vendor and the trainer sell the ore; the trainer's `vendx` entry is `{ p = 45, s = 3 }` | `vendorInfo`'s stock and price read from Full, and `VendorPrice` answering a cheaper vendor once Full is loaded |
| Full `skin` | the leather from the gnoll, the kobold and the wanderer (1000) | `SkinnedFrom` reading Full |

`FDB.IDS` gains `ore`. `meta.counts` reads `item = 10`. Full has no row for the blade, so a Full
lookup of the blade answers the base's rows. The base's `vendx` entry for the vendor's blade already
carried `s = 5` at revision 65; it is unchanged, and minor 5 now reads it. Every row revision 68 had
is unchanged.

## Tests

`tests/test_mock_foreverdb.lua` gains one case: the ore's base and Full rows, Full's outnumbering the
base's, Full's `vendx` stock, the third skinning creature, no Full row for the blade, and every id in
Full's new rows invented. `tests/test_kit_inventory.lua` pins revision 69.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 68
re-pins it at 69. A consumer case that counts the fixture's items (`#` over `item`, or
`meta.counts.item`) re-counts them. A consumer case that loads ForeverDB_Full through the fake and
asserts a lookup of the leather, or of the ore, sees Full's rows once it runs against
`LibKa0s-ForeverDB-1.0` minor 5.

## Moving to revision 70

Copy the whole folder again. Revision 70 adds `mock_recipes.lua`, the opt-in fake recipe table for
`LibKa0s-Recipes-1.0` (Ka0s TradeCraft M0b). No existing member or kit suite changes. A suite that
pins `KIT_VERSION` at 69 re-pins it at 70. See [version 70](version-70-docs.md).
