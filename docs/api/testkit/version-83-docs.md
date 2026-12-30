# `testkit` — version 83

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 81](version-81-docs.md) lists, and `degradation.lua` |
| Version | **83** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.148.0 |
| Status | Superseded |
| Supersedes | [version 82](version-82-docs.md) — a loop whose header spans lines was lost to the complexity suite |
| Superseded by | [version 84](version-84-docs.md) — `assertDegradation` did not know `RecipeTaught` |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `83` |

Everything revision 82 describes is unchanged here except what follows. `Kit.VERSION` is 83. Two
members are added to the kit table, `assertDegradation` and `DEGRADATION`, and `S.sanitize(src)` keeps its signature. `lizard_sighted.lua` and
`test_lizard_sighted.lua` change with it, and `mock_foreverdb.lua` gains rows.

## What changed

### A loop whose header spans lines is counted (`lizard_sighted.lua`, LibKa0s#170)

lizard 1.24.0 opens a block at a `while` or `for` that starts its line, and another at the `do` when a
line break stands between them. One `end` cannot close both, so the enclosing function stayed open and
was never listed, and functions after it could be lost too. Better Who's walkers were the case that
found it.

The shadow now writes `_ ` before such a keyword, and lizard opens one block:

| Source (⏎ is a line break) | Shadow |
|---|---|
| `while a ⏎ or b do` | `_ while a ⏎ or b do` |
| `for _, v in ⏎ ipairs(a) do` | `_ for _, v in ⏎ ipairs(a) do` |
| `while a or b ⏎ do` | unchanged: lizard reads it right |

- **What counts:** the keyword is the first code on its line, and a line break stands between it and
  the last code token before the header's own `do`. A `do` inside a function literal in the header is
  not taken for the header's.
- **What does not move:** line numbers, terminators and CCN. The loop and each `and` / `or` in its
  header are still counted.
- **What does:** lizard counts one more token per rewritten header, so `Avg.token` rises by that much.
- **The function-literal limit:** a literal in a header that stays on one line is still not listed and
  parity still flags the file. A literal in a header that spans lines is now listed on its own, and the
  keyed form (`K = function … end`) that made lizard raise no longer does.

`tests/_kit/test_lizard_sighted.lua` has the new cases, and `tests/test_kit_inventory.lua` pins
revision 83.

### A host's stub is held to the documented answers (`degradation.lua`, LibKa0s#144)

```lua
T.assertSurfaceParity(stub, "LibKa0s-ForeverDB-1.0")             -- the stub has every member
T.assertDegradation(stub, "LibKa0s-ForeverDB-1.0", "MyAddon")    -- and each answers as documented
```

`Kit.assertDegradation(stub, major [, label])`, published by `Kit.expose`, calls each documented member the
stub has with a dot and compares **all** it returns with the "Degradation" table of
[ForeverDB](../ForeverDB/version-12.5.3.1.1.1-docs.md#degradation) or
[Recipes](../Recipes/version-5.2.2-docs.md#degradation).

- A table is compared by its contents, so a missing key and an extra one both count, and so does a second
  value. A trailing nil and no value are the same answer.
- A member the stub lacks is skipped, because `assertSurfaceParity` names it. A member the document does not
  have is the host's own and is skipped too.
- A member that raises, or is no function, is a difference. Every difference is in the one message.
- Any other major fails, and so does a stub that is no table.

The values are data, `Kit.DEGRADATION[major]`, a list of `{ member, args, want }` (`{ member, value }` for a
constant). `tests/test_kit_degradation.lua` fails when a public member of either live major is not in it.

### Drop samples in the ForeverDB fixture (`mock_foreverdb.lua`, `LK-21`)

`FDB.fixture()` gains two invented tables, `seen` and `seenq`: how many times an item dropped and over
how many corpses or opens, keyed `"c<creature>"`, `"o<object>"` or `"i<container>"` and then by item. The
gnoll's blade is a thin sample (1 of 4), the stalker's fang is in both tables and `seenq`'s 30 of 40 wins,
the crate's and the coffer's blade have one each, and two entries are no sample (0 of 9, and a string).
No earlier row changes. A suite that compares a whole drop row of those four sources has two fields more
once its LibKa0s-ForeverDB-1.0 is at `ForeverDB` 12.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 82
re-pins it at 83. A function lizard could not see before may now show above CCN 15; that is a finding
the old gate missed, not one this revision makes. An addon with a stub of `LibKa0s-ForeverDB-1.0` or
`LibKa0s-Recipes-1.0` adds the `assertDegradation` case beside its parity case and corrects the stub where
the two differ.

No `NEEDS_*` floor moves.

## Moving to revision 84

Copy the whole folder again and re-pin a suite that pins `KIT_VERSION` at 83. A ForeverDB stub that has
`RecipeTaught` is now held to answering nil. See [version 84](version-84-docs.md).
