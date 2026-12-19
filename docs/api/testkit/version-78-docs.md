# `testkit` — version 78

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 76](version-76-docs.md) lists |
| Version | **78** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.137.0 |
| Status | **Current** |
| Supersedes | [version 77](version-77-docs.md) — the ForeverDB fake's comments called `vendx`'s `s` a stock and `vp`'s second field a sighting count, where ForeverDB means the purchase stack, the misreading LibKa0s-ForeverDB-1.0's `vendorInfo` shipped with until version 8.1 |
| Superseded by | — |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `78` |

Everything revision 77 describes is unchanged here except what follows. One file changes,
`mock_foreverdb.lua`, and `Kit.VERSION` is 78. No member is added to the kit table or to the fake's
handle, and no fixture row changes.

## What changed

### The ForeverDB fake names the purchase stack (`mock_foreverdb.lua`, LibKa0s#146)

LibKa0s-ForeverDB-1.0 version 8.1 (v1.137.0, [its document](../ForeverDB/version-8.1.1-docs.md)) reads
`vendorInfo`'s limit from `vlim[npc][item] = { count, restockSeconds }` alone and exposes
`vendx[npc][item].s`, else `vp[npc][item][2]`, as `stack`. The fake's comments said otherwise:
`vendx`'s shape read `{ p = price, s = stock }` (twice), `vp`'s `{ price, seen }`, and the header and
the Full fixture's description spoke of "a `vendx` price with a stock". Each now names the purchase
stack, and the header records that only `vlim` limits an item.

The rows are the same. Under version 8.1 they answer, for the blade's vendor in the base, `stock = 2,
restock = 3600` (its `vlim` row) and `stack = 5` (its `vendx` `s`); for the trainer's Full ore, `stack
= 3` and no limit, the stacked vendor row that is not limited.

`tests/test_foreverdb_lookups.lua` reads it, and `tests/test_kit_inventory.lua` pins revision 78.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 77
re-pins it at 78. Nothing else is owed: no row, member or `NEEDS_*` floor moves.
