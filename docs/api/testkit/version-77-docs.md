# `testkit` — version 77

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 76](version-76-docs.md) lists |
| Version | **77** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.136.0 |
| Status | Superseded |
| Supersedes | [version 76](version-76-docs.md) — the ForeverDB fake carried no row for a creature's services, money, rare row, trainer table, recipes, quest flags, quest rewards, vendor limits or item prices, and no creature or object quest objective, so LibKa0s-ForeverDB-1.0's creature lookups had nothing to read headless |
| Superseded by | [version 78](version-78-docs.md) — the ForeverDB fake's comments call `vendx`'s `s` and `vp`'s second field a stock (and a sighting count), where ForeverDB means the purchase stack (LibKa0s#146) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `77` |

Everything revision 76 describes is unchanged here except what follows. One file changes,
`mock_foreverdb.lua`, and `Kit.VERSION` is 77. No member is added to the kit table or to the fake's
handle.

## What changed

### The ForeverDB fake carries the creature lookups' rows (`mock_foreverdb.lua`, NPC Search, ItemSearch#10)

LibKa0s-ForeverDB-1.0 v1.136.0 adds the creature lookups (`ForeverDBCreatures.lua`, [the ForeverDB
document](../ForeverDB/version-7.1-docs.md)). `FDB.fixture()` and `FDB.fullFixture()` gain, every row
INVENTED (ForeverDB is GPL-3.0 and the kit is MIT) and every id in 990000..990999:

| `FDB.IDS` | What it is |
|---|---|
| `stalker` (990006) | a rare elite creature (`npc` rank 2, a `rarenpc` row): drops the fang and the tonic, skinned into the pelt, a creature objective of the hunt, a `gold` row with two fields |
| `mentor` (990007) | a class trainer (`trainer` t 0, class 1) |
| `artisan` (990008) | a profession trainer (`trainer` t 2) whose `need` is the mentor's spell, teaching `brew` (a `recipe` row that makes the tonic) and `brewTwo` (none) |
| `fang` (990111) | "Invented Fang": drops from the stalker and the gnoll; the fangs' item objective |
| `pelt` (990112) | "Invented Pelt": skinned from the stalker; an `iprice` row the Full fixture overrides |
| `tonic` (990113) | "Invented Tonic": the brew's made item; drops from the stalker; a negative `iprice` buy price |
| `pattern` (990114) | "Invented Pattern": the recipe item |
| `fangs` (990204) | a quest given and ended by the vendor, `qflag` "pA" (repeatable, Alliance) |
| `gone` (990205) | a quest `qgone` marks, given by the gnoll, with the gnoll as a creature objective |
| `brew`, `brewTwo`, `strike` (990601..990603) | trainer spell ids |

The tables added to the base fixture: `nsvc`, `gold`, `iprice`, `rarenpc`, `trainer`, `recipe`,
`qflag`, `qgone`, `qrw` and `vlim`, each in ForeverDB's shape (the fixture's comments give each
shape), and `qx` positions 8 (creature objectives, on the hunt and the lost errand) and 9 (object
objectives, on the hunt). The Full fixture adds `spell` (the brew's name; the base carries no
`spell`, as in ForeverDB), and `iprice`, `gold`, `nsvc` and `vlim` rows that differ from the base's.
Bad entries ride along on purpose: a pair with a string creature in the tonic's `drop` row, a
string, a repeat and an object in `qx` positions 8 and 9, a string `gold` average, a numeric
`qflag`, a string `qrw` money and reward id, and a non-table spell entry on the artisan.

**Every earlier answer is unchanged.** No earlier item gains a source, a vendor, a quest or a reward,
no earlier row changes, and no new item is named with a word earlier cases search for ("blade",
"fixture", "cop"), so a host suite's `SearchItems`, `ItemSources` and quest pins hold.

`tests/test_foreverdb_creatures.lua` and `tests/test_foreverdb_npc_rows.lua` read it,
`tests/test_mock_foreverdb.lua` pins the new tables' shape and invented ids, and
`tests/test_kit_inventory.lua` pins revision 77.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 76
re-pins it at 77. A suite that iterates a whole fixture table (`npc`, `item`, `quest`, `drop`, `skin`,
`qx`) and pins its size moves with the new rows. Nothing else is owed. No `NEEDS_*` floor rises.

## Moving to revision 78

Copy the whole folder again. Revision 78 changes one file, `mock_foreverdb.lua`, and only its
comments: `vendx`'s `s` and `vp`'s second field are named the purchase stack, as ForeverDB means
them, never a stock limit (LibKa0s#146; only `vlim` limits an item). No row changes, so every answer
a host suite pinned is unchanged. A suite pinning `KIT_VERSION` at 77 re-pins it at 78; nothing else
moves. See [version 78](version-78-docs.md).
