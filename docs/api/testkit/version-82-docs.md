# `testkit` — version 82

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 81](version-81-docs.md) lists |
| Version | **82** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.144.0 |
| Status | Superseded |
| Supersedes | [version 81](version-81-docs.md) — the canonical `.gitattributes` bodies had no line for WebP, so a repo that added one failed the gate |
| Superseded by | [version 83](version-83-docs.md) — a loop whose header spans lines was lost to the complexity suite |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `82` |

Everything revision 81 describes is unchanged here except what follows. `Kit.VERSION` is 82. No
member is added to the kit table. `test_eol.lua` and `vendor_sync.lua` change with it, one line's worth each.

## What changed

### The canonical `.gitattributes` marks WebP binary (`test_eol.lua`, WowAddonStandards#32)

WowAddonStandards v2.145.0 adds `*.webp binary` after `*.gif binary` to both bodies of
`line-endings-§5`. `test_eol.lua` copies both bodies whole, so it takes the line too: they are 85
lines client-bound and 86 non-client. The case *.gitattributes is line-endings-§5's canonical body
for this repo kind* fails a file without the line and names it.

`tests/test_kit_eol.lua` has the two cases (red under revision 81), and
`tests/test_kit_inventory.lua` pins revision 82.

### The vendor gate compares WebP raw (`vendor_sync.lua`)

`BINARY_EXT`, the extensions the vendor gate compares byte for byte with no line-ending conversion,
takes `webp` as well. `tests/test_vendor_sync.lua` holds it to the `binary` lines of this repo's
`.gitattributes`.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision, and **one line in its own
`.gitattributes` in the same commit**: `*.webp binary`, under `*.gif binary`. Until that re-vendor the
older body is compliant (`line-endings-§5`, *When a line joins the body*), and the line on its own
would fail revision 81's gate. A suite that pins `KIT_VERSION` at 81 re-pins it at 82.

No `NEEDS_*` floor moves.

## Moving to revision 83

Copy the whole folder again and re-pin a suite that pins `KIT_VERSION` at 82. The complexity suite may
now list functions it was blind to, so a release run can name a function above CCN 15 that no earlier
run saw. See [version 83](version-83-docs.md).
