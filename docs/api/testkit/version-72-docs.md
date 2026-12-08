# `testkit` — version 72

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 70](version-70-docs.md) lists |
| Version | **72** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.129.0 |
| Status | **Current** |
| Supersedes | [version 71](version-71-docs.md) — the same surface, with five fake methods declaring an implicit `self` they never read |
| Superseded by | — |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `72` |

Everything revision 71 describes is unchanged here except what follows. No file is added or removed,
no public member is added, removed or renamed, and no kit suite is added, removed or renamed.
`Kit.VERSION` is 72.

## What changed

### Lint only: an unread receiver is named `_`

LibKa0s's `.luacheckrc` dropped its top-level `ignore = { "212/self", "212/event", "432/self" }`,
which the standard's lint section forbids from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/`). `testkit/` is linted there as source, and five fake methods
declared an implicit `self` they never read: `mock_base.lua`'s frame `GetName` and
`SettingsPanel:Close`, and `mock_paint.lua`'s font string `GetStringWidth`, `GetStringHeight` and
`GetUnboundedStringWidth`. Each now names that receiver `_` (`function f.GetName(_)`), so a suite's
colon call lands exactly as before and answers what it answered. `tests/test_kit_inventory.lua`
pins revision 72.

## Moving to revision 72

Copy the whole folder again. A suite that pins `KIT_VERSION` at 71 re-pins it at 72. Nothing else
moves.
