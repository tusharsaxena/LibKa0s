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
| Status | Superseded |
| Supersedes | [version 72](version-72-docs.md) — `Kit.installSecretValue` set `_G.issecretvalue` alone, which the loader's env never reaches while the mock defines the name; nothing answered a wrapper's underlying type; `Kit.expose` carried none of the simulator's members, so every runner threaded them through by hand; and the prose gate read three stores `documentation-§3` names frozen |
| Superseded by | [version 74](version-74-docs.md) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `73` |

Everything revision 72 describes is unchanged here except what follows. No file is added or removed,
and no kit suite is added, removed or renamed. One public member is added,
`Kit.installSecretType(env)`, **Since 73**; `Kit.installSecretValue` gains an optional argument, and
`Kit.expose` publishes six more members. None is removed or renamed. The prose gate's
`SKIPPED_DIRS` gains three folders. `Kit.VERSION` is 73.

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

### The prose gate skips three more frozen stores (`prose_lists.lua`, G-23)

`SKIPPED_DIRS` carries the exclusions `localization-§5` names, and its frozen-bundle half follows the
stores `documentation-§3` names. Through revision 72 it missed three: `docs/seed-research/`, named
frozen since standard v2.122.0, and `docs/test-sim/` and `docs/settings-rework/`, the bundles
`/dev-copilot:wow-test-sim-mode-data` and `/dev-copilot:wow-settings-rework` write, named at
v2.129.0. A bundle carrying one British spelling turned a consumer's gate red, so Ka0s TradeCraft
carried a local `skipDirs` waiver for `docs/test-sim/`. All three are now skipped:

```lua
"docs/superpowers/", "docs/investigations/",
"docs/seed-research/", "docs/test-sim/", "docs/settings-rework/",
```

Each is a folder, never a pattern, so `docs/testing.md` beside them is still read. `SCAN_BACK` is
unchanged: none of the three has a store-root file rewritten in place. The gate only skips more, so
nothing that passed fails. A repository `skipDirs` entry naming one of the three still works and is
disclosed as suppressing nothing (`(0): nothing`), the same treatment a restated kit folder already
had, which is the consumer's cue to delete it. `testkit/README.md`'s *What it reads* names the three.

Kit cases: `prose_selftests.lua` gains one (a file under each of the three bundles is filtered out
by the scan's own sets and `docs/testing.md` is read and reported), which runs wherever the kit's
gate is wired. `tests/test_kit_prose.lua` gains five here: each store skipped through the gate in a
git fixture, `docs/testing.md` read beside the test-sim and settings-rework bundles, a restated
`docs/test-sim/` disclosed as suppressing nothing, and `SKIPPED_DIRS` naming the three.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 72
re-pins it at 73. Nothing else moves unless a suite adopts: Ka0s Panel Master MAY replace its
hand-written `type` shadow with `T.installSecretType(M)`, Ka0s Party Frame Enhanced its
`mocks.issecretvalue` nil dance with `T.installSecretValue(mocks)`, and every runner that threads
`Kit`, `secret` or `reveal` through to its exposed table MAY drop the line. A repository whose
`skipDirs` names `docs/seed-research/`, `docs/test-sim/` or `docs/settings-rework/` sees that entry
disclosed as suppressing nothing and SHOULD delete it (TradeCraft's `tests/prose_waivers.lua`). No
`NEEDS_*` floor rises.

## Moving to revision 74

Copy the whole folder again. Revision 74 changes one file, `run-automated-tests.sh`: its perf
suite counts and tables a scenario row wider than five columns where every field after the iteration
count is a number, and a five-column record is unchanged byte for byte. A suite pinning `KIT_VERSION`
at 73 re-pins it at 74; nothing else moves. See [version 74](version-74-docs.md).
