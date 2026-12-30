# `testkit` — version 84

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 83](version-83-docs.md) lists |
| Version | **84** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.150.0 |
| Status | **Current** |
| Supersedes | [version 83](version-83-docs.md) — `assertDegradation` did not know `RecipeTaught` |
| Superseded by | — |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `84` |

Everything revision 83 describes is unchanged here except what follows. `Kit.VERSION` is 84. No member
is added to the kit table. `degradation.lua` gains one entry.

## What changed

### A ForeverDB stub's `RecipeTaught` answers nil (`degradation.lua`, `LK-01`)

`Kit.DEGRADATION["LibKa0s-ForeverDB-1.0"]` lists `RecipeTaught`, the member `ForeverDBCreatures.lua` 6
adds ([ForeverDB](../ForeverDB/version-12.6.3.1.1.2-docs.md#degradation)), with nil as its answer. A stub
that lacks it is still `assertSurfaceParity`'s to name.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 83
re-pins it at 84.

No `NEEDS_*` floor moves.
