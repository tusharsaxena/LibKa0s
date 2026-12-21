# `testkit` — version 79

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 78](version-78-docs.md) lists |
| Version | **79** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.138.0 (unreleased) |
| Status | Superseded |
| Supersedes | [version 78](version-78-docs.md) — a recorded frame had no `CreateMaskTexture` and a recorded Texture raised on `AddMaskTexture`, so a masked texture could not be built under the paint recorder |
| Superseded by | [version 80](version-80-docs.md) — `vendor_sync.lua` holds the payload and the root TOCs to the `LibKa0s forever:` declaration, and `Loader.libKa0sFiles` reads both aggregates (LibKa0s#153) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `79` |

Everything revision 78 describes is unchanged here except what follows. `Kit.VERSION` is 79.
`mock_paint.lua` models mask textures (LibKa0s#143 item 3). No member is added to the kit table, and
no other file changes.

## What changed

### The paint recorder models mask textures (`mock_paint.lua`, LibKa0s#143)

Quick Comms' dial slice cuts its bead with a mask: `ring:CreateMaskTexture(nil, "BACKGROUND")`, then
`texture:AddMaskTexture(mask)` (Quick Comms `modules/Dial_Slices.lua`). Under the paint recorder a
slice built after install crashed, because a recorded frame answered `CreateMaskTexture` from the
base's metatable with the frame itself, and a recorded Texture raised on `AddMaskTexture` ("a region
has no AddMaskTexture"). Quick Comms worked around it in one test.

| Member | What it does |
|---|---|
| `frame:CreateMaskTexture(name, layer, template, sublevel)` | A NEW MaskTexture region the frame owns, listed by `GetRegions` after the regions made before it, as in the client. Put back by `restore()` on a frame decorated in place |
| MaskTexture region | Answers what a recorded Texture answers (`SetTexture` with its wrap modes, which record the file; `SetAtlas`; points, size, `Show`, `Hide`, alpha). `GetObjectType()` is `"MaskTexture"`; `IsObjectType` is true for `"MaskTexture"` and `"Region"`, false for `"Texture"`. It takes no mask itself: `AddMaskTexture` on it raises, as any method a region does not model |
| `texture:AddMaskTexture(mask)` | Adds `mask` to the texture's masks, in the order added; a mask already held is not added twice. Anything but a MaskTexture region raises, as the client refuses it |
| `texture:RemoveMaskTexture(mask)` | Drops `mask`; a mask the texture does not hold changes nothing |
| `texture:GetNumMaskTextures()`, `texture:GetMaskTexture(i)` | How many masks the texture holds (0 when none), and the `i`-th |
| `M.__paint(texture).masks` | A copy of the texture's masks, nil when it holds none |

A FontString takes no mask, as in the client: `AddMaskTexture` on it raises.

`tests/test_mock_paint.lua` drives the three cases (red under revision 78), and
`tests/test_kit_inventory.lua` pins revision 79.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 78
re-pins it at 79. A host suite that worked around the missing mask calls (Quick Comms' one test that
builds a dial slice before installing the recorder, or stubs `AddMaskTexture`) may drop the
workaround. No member or `NEEDS_*` floor moves.

## Moving to revision 80

Copy the whole folder again. Revision 80 changes three files: `vendor_sync.lua` reads the
`LibKa0s forever:` line and holds `libs/LibKa0s/` and the root TOCs to it where the tag carries
`LibKa0sForever.xml`, `loader.lua` gains `Loader.libKa0sFiles([dir])`, and `framework.lua`'s
`Kit.VERSION` is 80 (LibKa0s#153). A suite pinning `KIT_VERSION` at 79 re-pins it at 80. See
[version 80](version-80-docs.md).
