# `testkit` — version 76

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 75](version-75-docs.md) lists |
| Version | **76** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.134.0 |
| Status | Superseded |
| Supersedes | [version 75](version-75-docs.md) — a headless suite had no way to run a LibKa0s fade: the fader's real `Hide` waits for a fade-out the mock's frames never step, so every routed hide would read shown |
| Superseded by | [version 77](version-77-docs.md) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `76` |

Everything revision 75 describes is unchanged here except what follows. One file changes,
`mock_base.lua`, and `Kit.VERSION` is 76. No member is added to the kit table.

## What changed

### The fade runs instant headless (`mock_base.lua`, LK-FADE, LibKa0s#98)

LibKa0s-Widgets-1.0 v1.134.0 adds the fader (`WidgetsFade.lua`, [the Widgets
document](../Widgets/version-32.4.7.19.3.8.8.9.6.2.3.1.1-docs.md)): a show fades a frame in, a hide
fades it out and runs the real `Hide` only when the fade ends, on a library driver frame's
`OnUpdate`. A headless suite never steps an `OnUpdate`, so without a switch a routed hide would leave
the frame shown for the rest of the case.

The mock set now carries **`M.LIBKA0S_FADE_MODE = "instant"`**, the global the fader reads when no
`W.FadeMode` override is set. Instant completes every show and hide inside the call: the frame is
shown or hidden, its alpha at rest, and no fade runs. The client defines no such global, so the
fade runs live there.

A suite that tests the ramp sets `W.FadeMode("live")` for its case, advances every running fade with
`W.FadeStep(seconds)` (the driver's own step) or completes them with `W.FadeFinish()`, and restores
with `W.FadeMode(nil)`. Setting `M.LIBKA0S_FADE_MODE = "live"` on a mock set switches every case
built on it.

`tests/test_widgets_fade.lua` reads it (the default instant case), and `tests/test_kit_inventory.lua`
pins revision 76.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 75
re-pins it at 76. Nothing else is owed: a host's own suites see routed shows and hides complete at
once, as they did before the host routed them. No `NEEDS_*` floor rises.

## Moving to revision 77

Copy the whole folder again. Revision 77 changes one file, `mock_foreverdb.lua`, whose fixture gains
the rows LibKa0s-ForeverDB-1.0's creature lookups read (v1.136.0): three creatures, four items, two
quests, `qx` positions 8 and 9, and ten more tables, with Full rows that differ from the base's. No
earlier row changes and no earlier item gains a source, so every answer a host suite pinned is
unchanged. A suite pinning `KIT_VERSION` at 76 re-pins it at 77; nothing else moves. See
[version 77](version-77-docs.md).
