# `testkit` — version 73

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 72](version-72-docs.md) lists |
| Version | **73** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.130.0 |
| Status | **Current** |
| Supersedes | [version 72](version-72-docs.md) — `Kit.installSecretValue` set `_G.issecretvalue` alone, which the loader's env never reaches while the mock defines the name; nothing answered a wrapper's underlying type; and `Kit.expose` carried none of the simulator's members, so every runner threaded them through by hand |
| Superseded by | — |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `73` |

Everything revision 72 describes is unchanged here except what follows. No file is added or removed,
and no kit suite is added, removed or renamed. One public member is added,
`Kit.installSecretType(env)`, **Since 73**; `Kit.installSecretValue` gains an optional argument, and
`Kit.expose` publishes six more members. None is removed or renamed. `Kit.VERSION` is 73.

## What changed

### The secret installers reach the mock env (`secrets.lua`, G-22)

`Loader.makeEnv(mocks)` answers a name from `mocks` before `_G`. Through revision 72
`Kit.installSecretValue()` rawset `_G.issecretvalue` alone, so wherever the consumer's mock defined
`issecretvalue` the install did nothing a loaded chunk could see; Ka0s Party Frame Enhanced nil'd
`mocks.issecretvalue` around the call to get past it. And `type(s)` answers `"table"` for a wrapper,
where the client answers the underlying type, so a guard followed by `type(v) == "string"` could not
be shown to matter: Ka0s Panel Master removed its `IsSecret` guard and its cases stayed green, then
wrote its own `type` shadow on the mock table (G-22 of Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`).

| Member | Since | Contract |
|---|---|---|
| `Kit.installSecretValue([env])` | 38; `env` 73 | Sets `_G.issecretvalue` to a function answering `Kit.isSecret`, and returns a restore. With no argument (or a non-table) it is exactly revision 72's. Handed `env`, the mock table the loader's env reads first, it also rawsets `env.issecretvalue` to the same function, and the restore puts back both prior values, nil included. |
| `Kit.installSecretType(env)` | 73 | Rawsets `env.type` to a function answering `type(Kit.reveal(v))` for a wrapper and `type(v)` for anything else, and returns a restore that puts back the env's prior `rawget(env, "type")`, absent included. `env` is required: anything but a table raises. It never touches `_G.type`, because a global shadow would hand the kit's own asserts `"string"` for a wrapper, and their next operation on it would hit a trap. |

Nothing installs either by default; a suite that wants them asks, and calls the restore in its
teardown:

```lua
local restoreIsv  = T.installSecretValue(M)   -- M: the mock table the runner loads chunks over
local restoreType = T.installSecretType(M)
-- ... drive the guard with T.secret("Name") ...
restoreType(); restoreIsv()
```

### `Kit.expose` carries the simulator (`framework.lua`)

`Kit.expose(t)` also sets `t.SECRET_ERROR`, `t.secret`, `t.isSecret`, `t.reveal`,
`t.installSecretValue` and `t.installSecretType`, each **only where `t[k]` is nil**, so a runner
that already passes its own `secret =` (or the kit table) keeps it. More than ten runners in the
collection threaded these through by hand.

Kit cases: `tests/test_kit_secrets.lua` gains six (the env install reaching a chunk loaded through
`Loader.makeEnv` although the mock defines `issecretvalue`; its restore putting back both values,
absence included; `installSecretType` answering the underlying type inside the env and `"table"`
outside it; its restore putting back a present env `type`; no env raising; `Kit.expose` carrying all
six members and keeping a pre-set `t.secret`). `tests/test_kit_inventory.lua` pins revision 73.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 72
re-pins it at 73. Nothing else moves unless a suite adopts: Ka0s Panel Master MAY replace its
hand-written `type` shadow with `T.installSecretType(M)`, Ka0s Party Frame Enhanced its
`mocks.issecretvalue` nil dance with `T.installSecretValue(mocks)`, and every runner that threads
`Kit`, `secret` or `reveal` through to its exposed table MAY drop the line. No `NEEDS_*` floor rises.
