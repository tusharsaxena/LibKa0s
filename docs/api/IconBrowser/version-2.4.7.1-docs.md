# `LibKa0s-IconBrowser-1.0` — version 2.4.7.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the IconBrowser surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-IconBrowser-1.0` |
| Files and minors | `IconBrowserSources.lua` minor **2** · `IconBrowserWindow.lua` minor **4** · `IconBrowser.lua` minor **7** · `IconBrowserLease.lua` minor **1** |
| Shipped in | v1.148.0 |
| Status | **Current** |
| Supersedes | [version 2.4.6.1](./version-2.4.6.1-docs.md) (v1.138.0) — the browser was at scale 1 whatever the player set |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` ≥ 1 and `LibKa0s-Media-1.0` ≥ 5 (the shell's floors); the browser needs the host's LibKa0s Options instance (`spec.helpers`) and AceGUI-3.0 through it |
| Optional at call time | `LibKa0s-Stepper-1.0` (the search text warm, from **2.3.6.1**), `LibKa0s-Compat-1.0` (the macro lists' secret guard), `LibKa0s-Skin-1.0` (the owner's facade and the four owner tokens), `LibKa0s-Widgets-1.0` (`SearchBox` and `SearchFlush`, the search box, from **2.3.6.1**; `CopyWindow`, the Wowhead link window; the fader), `LibKa0s-Tooltip-1.0` (where a tooltip opens) |
| Confirm in-game | `LibStub("LibKa0s-IconBrowser-1.0").MODULES` → `{ IconBrowserSources = 2, IconBrowserWindow = 4, IconBrowser = 7, IconBrowserLease = 1 }` |

## What changed at this version: the browser takes the tool window scale (LibKa0s#167)

Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item `LK-167`. `IconBrowser.lua` 6 -> **7**: the window takes the player's *Tool window scale* (`LibKa0s-Widgets-1.0`'s `ApplyToolScale`, for `spec.owner`) as it opens, still centered on the screen. Its full-screen click-catcher keeps scale 1. The host's `width` and `height` stay the window's own units. No member changes, and with no `toolScale` in the addon's fade settings nothing is scaled.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `IconBrowser` 6 re-pins 7. A host that adopts the Tool window scale row follows the four steps in the Options document.

## What changed at version 2.4.6.1: the icon crop is 0.08 (`IR-LK-ICON`)

IR-LK-ICON of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the owner's ruling of 2026-12-21 (R10: every game icon cropped 0.08 a side through LibKa0s; R11: a player's zoom floored at 0.08 at draw time), which supersedes the 0.07 of the lead's call 9 in `docs/2026-11-03-SMOKE_ROUND5/`. `IconBrowserWindow.lua` 3 -> **4**; the other three files do not move.

- **The crop.** `W.NATIVE_CROP` reads Core's `ICON_CROP` (0.08), where it was 0.07, so every game icon in the grid and in the footer's preview is cropped 0.08 a side (`W.CROP` follows it).
- **What is game icon art.** `W.NativeEdge(v)` is Core's `IsIconArt(v)`: a file id or an `Interface\Icons\` path. Under a Core without `CoreIcon.lua` it is the old test (not a Ka0s glyph, not a raid marker). A glyph and a marker are drawn whole and bare, as before.

`tests/test_icon_browser.lua` re-pins the grid's crop at 0.08.

**What a consumer owes at its re-vendor:** nothing. A suite pinning `IconBrowserWindow` 3 or the 0.07 crop re-pins it.

## What changed at version 2.3.6.1: the search box is the library's, debounced (`PL-LK-X2`)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X2`; X-10 of its `01_AUDIT.md`, which found the browser's own search box hand-rolled, with a clear mark of its own and an undebounced `OnTextChanged` over the Game icons tab's tens of thousands of ids). `IconBrowserSources.lua` moves 1 -> **2** (the shell: `Sources.WarmSearch`, the one new member) and `IconBrowser.lua` 5 -> **6**; the window and the lease stay. The key's first number moves with the shell, so it reads **2.3.6.1**.

- **The box** is `LibKa0s-Widgets-1.0`'s `SearchBox` (its document's *The search box*, `WidgetsSearchBox.lua` 1), resolved when the browser is built: owned by `spec.owner`, scoped to the settings page the browser opens over (`panel = true`) with its clear mark kept (`clear = true`: the browser is a window), the library's `search` art in the host's copy as its magnifier, and the hint `Search` (`lib.STRINGS.SEARCH`). It sits where AceGUI's label-less EditBox drew its input (6 px down the toolbar band) and keeps the widths it had (190, 160 on Glyphs). The AceGUI EditBox, the inset re-applier AceGUI's resets needed, the hand-drawn magnifier (`log.tag`) and the hand-rolled clear button (`ib.markGray`) are gone; the box and its mark wear the search box's own look, as every other search box in the collection does. `ib.markGray` stays in `SKIN_TOKENS`, drawn by nothing here, for a host that reads it.
- **Typing is debounced.** The box's `onChange` runs `SetSearch` once, the box's debounce (0.15 s) after the last key, so `Sources.Search` runs once a burst rather than once a key. Enter and the clear mark apply at once. A tab switch or any redraw of the toolbar first applies a search still waiting (`W.SearchFlush`), so what was typed is applied to the new tab and never written back over; `SetSearch` does the same first, so a host's call is the newer one and nothing stale lands after it.
- **The search text warm** (`Sources.WarmSearch`, IconBrowserSources 2). Measured offline over 40,000 invented ids, the first search built every icon's search text in its own frame (some 30 ms; 32-34 ms and 3.9 MB for a first burst of four keys), which a debounce does not shorten. So once a tab with 2,000 icons or more shows (the Game icons tab), the browser builds that text through a `LibKa0s-Stepper-1.0` stepper, 5 ms a step, one step a frame, never in the tab's own frame and paused in combat (6 or 7 steps for 40,000 ids); a burst of keys then costs some 3 ms and 16 KB for its one search. A close or a stand-down cancels the next step and a later show goes on from where it stopped (the text is kept per list for the session). Without the Stepper major, or under a Sources copy with no `WarmSearch`, nothing is warmed and the first search builds the text, as before.
- **`Widgets()`** answers the box as `search` (an EditBox now, not an AceGUI widget), its clear mark as `clear`, its magnifier as `magnifier` and the mark's art as `clearGlyph`.
- **Without the Widgets search box** (an older Widgets copy won LibStub with no `SearchBox`) the browser builds no search box and works otherwise; `SetSearch` still filters.
- **What a host owes:** nothing in code. A suite that typed into the old AceGUI box (`w.search:__fire("OnTextChanged", text)`) now sets the EditBox's text and fires `OnTextChanged` with `userInput` true, then runs its timers (or presses Enter); one that read `w.search.frame` or `w.search.text` reads the box itself and `GetText()`; one that pinned the magnifier's `log.tag` or the mark's `ib.markGray` paint pins the search box's `icon.tint` instead. A harness that hand-types the library's file list loads `WidgetsSearchBox.lua`. A suite pinning `MODULES` re-pins `IconBrowserSources` 2 and `IconBrowser` 6. A suite that counts a tab descriptor's `search` reads, or runs every timer after showing the Game icons tab, sees the warm's reads (one per icon, once).

## What changed at version 1.3.5.1: the browser fades in (`LK-FADE`, LibKa0s#98)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FADE`, LibKa0s#98, the lead's call C4: every library-built window and HUD display fades with the defaults). `IconBrowser.lua` moves 4 -> **5**; the other files stay. `Open` shows the browser through LibKa0s-Widgets-1.0's fader (its document's *The fade*, `WidgetsFade.lua` 1) for the browser's `owner`, so it fades in; the window is built hidden, so the first `Open` fades in as every later one does. Its close stays immediate: a close tears down the request, the click-catcher, the swatch's color picker, the address window and the AceGUI panel in one pass, and a fade-out of the frame alone would leave those out of step with it. Under a Widgets copy with no fader (before v1.134.0) every call behaves as before: the fader is resolved at call time.

## What changed at version 1.3.4.1

**A pure move; the contract does not move, and a consumer owes nothing.** `IB.FALLBACK_ICON`, `IB.Resolve` and `IB.Lease` (with `Resolve`'s private helpers and every `Lease` method) move unchanged out of `IconBrowser.lua` into the new `IconBrowserLease.lua` (minor **1**), loaded after it in `LibKa0s.xml` and paired on the shell's minor as `IconBrowserWindow.lua` is (`lib.__leaseMinor`, `lib.__leaseShellMinor`). `layout-§1`'s size band asked for the peel: `IconBrowser.lua` was 1205 lines, past its 1100-line trigger (`LK-128` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, LibKa0s#128). `IB.ValidFileId` and the FileDataID-only tabs spec stay in `IconBrowser.lua`, because `New` and `Choose` call them, so the browser never needs the lease file; the lease file reads `New` and `ValidFileId` at call time only, and `Lease:Browser()` already answers nil without `New`. No member is added, removed or changed: the manifest differs from 1.3.3's only in `versionKey` and its fourth `modules` row. The key gains a fourth number, `<IconBrowserSources>.<IconBrowserWindow>.<IconBrowser>.<IconBrowserLease>`.

- **Mixed copies.** An older copy (`IconBrowser.lua` 3, the lease inside it) loading first is overwritten by this one's `IconBrowser.lua` 4 and then `IconBrowserLease.lua` 1, which defines the same functions again; this copy loading first makes the older `IconBrowser.lua` 3 return at its guard. No lease object is created at load, so none is stranded under an old metatable.
- **A host harness that hand-types the library's file list** adds `IconBrowserLease.lua` after `IconBrowser.lua`; without it `IB.Lease` and `IB.Resolve` are nil in that harness (a TOC loads `LibKa0s.xml` and needs nothing). A suite that pins `MODULES` re-pins `IconBrowser` 4 and pins `IconBrowserLease` 1.

Cases: `tests/test_icon_browser_lease.lua`'s minor case rewritten and *the stored pick and the lease live in IconBrowserLease.lua, read at call time*, and `tests/test_icon_browser.lua`'s *IconBrowser.lua alone builds and refuses a non-FileDataID, with no lease file*, each red under the v1.128.0 tree.

**And lint, in the same release:** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `IconBrowser.lua` (minor 4), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from the previous version's only in the minor.

## What changed at version 1.3.4.1, too: a FileDataID-only request (`LIB-ORB-17`)

Still `IconBrowser.lua` **4** (one release with the peel). One additive request field.

- **`req.fileIdOnly`** on `Open` (**1.3.4.1**): `true` makes this request alone what a `spec.fileIdOnly`
  browser always is: no Markers and no Glyphs tab (the spec's `hide` still holds for the rest), no
  color kept or handed out, and `Choose()` answers `false, "notFileId"` for a selection that is not a
  plain FileDataID. The next request without it has every tab back. A browser built with
  `spec.fileIdOnly` stays FileDataID-only whatever the request says. A FileDataID-only request that
  leaves no tab to show (a spec hiding `game` with no host tab) is refused: `Open` answers false.
  `State().fileIdOnly` says which the open request is. `Lease:Open(req)` hands the field through
  unchanged.
- **Why:** one shared browser (Outfitter Reborn's, "one browser, never a second") could not be
  FileDataID-only for one opener and full for another: its FileDataID-only default-icon row was
  offered Glyphs and dropped the pick unwritten (its ORB-1, review U-002). `LibKa0s-Options-1.0`'s
  `O.IconChooser` passes it for a `fileIdOnly` row (`OptionsIconChooser.lua` 2).
- **What a consumer owes at its re-vendor:** nothing. Outfitter Reborn (M6): `DefaultOpener` passes
  `req.fileIdOnly = true` (or keeps the chooser's) and deletes its glyph-refusing `onChoose` wrapper
  (its C-001b). Feature-detect with `(IB.MODULES.IconBrowser or 0) >= 4` while an older copy can win
  LibStub: an older browser ignores the field and shows every tab.

Cases: `tests/test_icon_browser_lease.lua` (*one browser is full for one opener and FileDataID-only for
the next*, red under 1.3.3; *a browser built FileDataID-only stays so whatever the request says*; *a
FileDataID-only request with no tab left to show is refused*; *a lease hands the request's fileIdOnly to
its browser*).

## What changed at version 1.3.4.1, too: a pool-safe swatch picker (`LIB-QCS-15`)

Still `IconBrowser.lua` **4**. The glyph swatch is an AceGUI `ColorPicker` the browser creates, and
AceGUI pools its frame. The browser's own picker tracking hooked that frame's `OnClick` with
`HookScript`, which nothing can take off, and so did any host's `spec.trackPicker` (Quick Comms'
`Ed.TrackPicker`, its audit QC-40): options-ui-§19, anti-pattern #93.

- **The browser's tracking** (**1.3.4.1**) wraps the frame's own `OnClick` (AceGUI's, read with
  `GetScript`) and the swatch's single `"OnRelease"` puts it back and hides a picker it opened, so the
  frame goes back to the pool as AceGUI built it and a click by its next owner reaches nothing of the
  browser's. ColorPickerFrame's `OnHide`, Blizzard's own frame and never pooled, is still hooked once.
- **`spec.onPickerOpen(swatch)` / `spec.onPickerClose(swatch)`** (**1.3.4.1**): the host is told when
  the swatch's click leaves the picker shown, and when that picker hides (its OK or Cancel, the
  browser closing, another swatch's click re-opening it), each under `pcall` into `geterrorhandler()`.
  They ride the browser's own tracking, so a host passing `trackPicker` gets neither.
- **`spec.trackPicker` / `spec.releasePicker`** are unchanged and kept for a host that has not moved:
  given, the browser does no tracking of its own and calls them as before. A host **SHOULD** drop
  them: the browser's own tracking already hides the picker its swatch opened, and the picker's own
  `OnHide` (which fires when any other swatch re-opens it) already tells it that picker is no longer
  its.
- **What a consumer owes at its re-vendor:** nothing. Quick Comms (M6): delete `trackPicker` and
  `releasePicker` from `B.Lease`'s spec (`settings/IconBrowser.lua`), and with them `Ed.TrackPicker`'s
  `HookScript` on the library's pooled frame; pass `onPickerOpen` / `onPickerClose` only if
  `Ed.ReleasePicker` must still know the browser's swatch owns the picker.

Cases: `tests/test_icon_browser.lua` (*the swatch's picker tracking leaves nothing on the frame AceGUI
pools*, red under 1.3.3; *onPickerOpen and onPickerClose hand the host the swatch, with no hook of its
own*). `tests/fixture_icon_browser.lua`'s `colorPickerType(m)` registers a `ColorPicker` whose frame
carries AceGUI's own OnClick, so a suite can see a release put it back.

## What changed at version 1.3.3: a stored pick, a FileDataID-only browser and the lease (`LK-123`, LibKa0s#123)

`IconBrowser.lua` moves 2 -> **3** (Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`,
item `LK-123`). Four additions; nothing a host already calls changes.

- **`Resolve(stored, default, color)`** → `texture, tint, fellBack` (**1.3.3**): the stored pick when it
  is usable (a FileDataID, or a path with something in it), else `default`, else `FALLBACK_ICON`
  (134400, the question mark on both clients). `tint` is nil for anything but a glyph, `{ 1, 1, 1 }` for
  a glyph with no valid color or one that fell back, else `{ r, g, b }`, one shared table per color for
  the session (never write into one). It reads only what it is handed and the glyph catalog, so a
  settings row or a toast drawing a stored pick never loads the game icon list. Every host carried its
  own fallback (Loot History's `C.TIP_ICON_FALLBACK`).
- **`ValidFileId(v)`** (**1.3.3**): a positive whole number, never NaN or infinite.
- **`spec.fileIdOnly`** on `New` (**1.3.3**): no Markers and no Glyphs tab, whatever `hide` says (a
  host's own `hide` still holds for the rest), and `Choose()` answers `false, "notFileId"` for a
  selection that is not a plain FileDataID (a host tab may list a path), handing out no color. For a
  macro consumer: a macro icon is a FileDataID.
- **`Lease(spec)`** (**1.3.3**): the host seam Quick Comms, Loot History and Outfitter Reborn each
  carried around `New`. Built on the first ask, never at load; closed on the host's stand-down (and
  refusing an Open until its stand-up), on a profile change (an AceDB `db`'s OnProfileChanged / Copied /
  Reset) and when the settings window hides. See [The lease](#the-lease-iblease-spec).
- **What a consumer owes at its re-vendor:** nothing. Quick Comms (`core/IconBrowserSetup.lua`,
  `settings/IconBrowser.lua`), Loot History (`settings/PanelTooltip.lua`'s `TT.Browser`) and Outfitter
  Reborn (`modules/IconBrowserSetup.lua`) can replace their build-once seam with `IB.Lease`, and their
  icon fallbacks with `IB.Resolve`; Consumable Master's macro icons are the `fileIdOnly` candidate.
  Feature-detect with `type(IB.Lease) == "function"` while a 1.3.2 copy can still win LibStub.

Cases: `tests/test_icon_browser_lease.lua` (eighteen, each red under `IconBrowser.lua` 2).

## What changed at version 1.3.2: the browser is a companion (`FB-LK-03`)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/` (`FB-LK-03`): `IconBrowserWindow.lua` 2 -> 3. The browser records its header through `HeaderButtons`' `companion = true` (LibKa0s-Widgets-1.0's `WidgetsHeader` 2), so `frame.headerButtons.companion` is true and `optOut` is nil; it is a companion of the settings row that opened it. The spec still carries `settings = false` and `SETTINGS_OPT_OUT` for a Widgets copy older than `WidgetsHeader` 2, which reads them as before. No member moves.

`tests/test_icon_browser.lua`, the header case rewritten, red under 2.


## What changed at version 1.2.2: the window opts out of the settings mark (`LK-86`, LibKa0s#86)

`IconBrowserWindow.lua` moves 1 -> **2** (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7). No member, `spec` field or string is added or removed, and nothing a player sees moves.

- Every window the library draws carries a settings mark from this release (LibKa0s-Widgets-1.0's `HeaderButtons`), and **the icon browser opts out, with its reason**: it is opened from a settings row, so the settings panel is already beneath it. Both chrome paths hand their close to `HeaderButtons` with `settings = false` and the reason (`"opened from a settings row; the panel is already beneath it"`) and `place = false`, so the template and `S.Header` place the close as before. The window's `headerButtons` records it (`order` is `{ "close" }`, `optOut` the reason).

## What changed at version 1.1.2: the browser's tooltips go through the placers (`LK-92B`, LibKa0s#92)

`IconBrowser.lua` moves 1 -> **2** for WowAddonStandards v2.112.0 (standalone-windows, *Tooltip placement*: the icon browser is a library-drawn window, the library's to move in the same release). No member, `spec` field or string is added or removed.

- **A cell's tooltip** (the icon's name, a credit, the click hint) is owned at `ANCHOR_NONE`, filled, shown, then placed **beside the browser window** (`LibKa0s-Tooltip-1.0`'s `PlaceBeside`, the window as the group): `TOPLEFT` at its right edge + 2 when it fits, else `TOPRIGHT` at its left edge - 2, level with the cell's top. It was `SetOwner(cell, "ANCHOR_RIGHT")`, inside the window.
- **A toolbar control's tooltip** (the filter, the set, the swatch, the search) attaches centered **above the control** (`PlaceAttached(tip, control)`; below only when the screen has no room above, `SR-L1` of the run's smoke round 1, where it opened below). The browser draws it itself, in `AttachTooltip`'s lines and colors (the host Options instance's `__tipColor`: the title `gtip.value`, the body `gtip.line`), and no longer calls `spec.helpers.AttachTooltip`, whose `ANCHOR_RIGHT` the Settings canvas keeps.
- With unreadable geometry, or no Tooltip major, either is attached above its element by a relative point, never at the cursor.

**What a consumer owes at its re-vendor:** nothing; both are smoke lines in every host that opens the browser (Ka0s Quick Comms, OutfitterReborn). A host whose tests load library files by name adds `Tooltip.lua` after `CorePixel.lua`.

## What changed at version 1.1.1: the browser window joins the major

`IconBrowserWindow.lua` and `IconBrowser.lua` are new, each paired on the shell's minor
(`__windowMinor` / `__windowShellMinor`, `__browserMinor` / `__browserShellMinor`). They are Quick
Comms' `settings/IconBrowser.lua`, the part of its `settings/ModalWindow.lua` the browser uses and
its window icon edge (`modules/IconStyle.lua`), with every Quick Comms dependency turned into a
`spec` field. New members: `New`, `SKIN_TOKENS`, `WOWHEAD_ICONS`, and the browser's words in
`STRINGS`. `IconBrowserSources.lua` is unchanged.

## What this major is

**The icon browser's sources**: what each tab of an icon browser offers, what it calls an icon, the
search over it, the client's macro icon lists, and the stored shape of a glyph pick. Pure: it draws
nothing.

Promoted from Ka0s Quick Comms (`settings/IconBrowser_Sources.lua`, the glyph helpers of its
`modules/Library.lua` and its `Compat.MacroIcons`), because Outfitter Reborn wants the same browser
with the same semantics (`library-stack-§7`, *What earns promotion*). The one change on the way in is
that **a tab is a descriptor**, so a host adds tabs of its own and hides built-in ones.

## Members

Read straight off the LibStub table. Every function is dot-called.

| Name | Since | Meaning |
|---|---|---|
| `BUILTIN_TABS` | 1 | `{ "markers", "game", "glyphs" }`, the built-in tabs' keys in their order. |
| `Sources` | 1 | The sources table (below). |
| `IsGlyph(path)` | 1 | The Media catalog name (`"ph:arrow-up"`) of a glyph path at **any** host's folder, else nil: a texture id, a raid marker, any other texture. Checked by building the path back with `Media.Icon`, and kept per path for the session. |
| `ValidColor(hex)` | 1 | `true` for none (nil, false) or six lowercase hex digits; else `false, "badColor"`. |
| `ColorFrom(r, g, b)` | 1 | The stored color for a picked r, g, b (0..1, clamped): six lowercase hex digits, or `false` for white. |
| `Tint(hex)` | 1 | `r, g, b` (0..1) for a stored color; white (1, 1, 1) for none or a malformed one. |
| `MacroIcons(kind)` | 1 | The macro icon selector's texture ids for `"spells"` (`GetLooseMacroIcons`, then `GetMacroIcons`) or `"items"` (`GetLooseMacroItemIcons`, then `GetMacroItemIcons`): plain numbers only, repeats kept. A reader that is absent, raises or has not loaded adds nothing; any other kind answers `{}`. |
| `STRINGS` | 1 | Every word the major can show (the browser's joined at 1.1.1: `HEADER`, `CHOOSE`, `CANCEL`, `COMBAT`, `HINT`, `COUNT`, `COUNT_OF` and the rest), by key (`TAB_MARKERS`, `TEXTURE_ID`, `MARKER_1`..`MARKER_8`, `SET_*`, `GLYPH_*` and the rest). A host overrides any of them with `spec.L`, read with `rawget`, so a locale table that answers its own key is ignored. |
| `GLYPH_LABELS` | 1 | The curated glyphs' labels: catalog name → `STRINGS` key. Every other glyph is labeled from its name. |
| `MAJOR` · `MINOR` | 1 | `"LibKa0s-IconBrowser-1.0"` and the live minor. |
| `MODULES` | 1 | `{ IconBrowserSources = <minor>, IconBrowserWindow = <minor>, IconBrowser = <minor>, IconBrowserLease = <minor> }` (`IconBrowserLease` from 1.3.4.1): the value that picks this document. |
| `New(spec)` | 1.1.1 | Colon-called: `IB:New(spec)` → a browser (below). Raises when `spec.owner` or `spec.helpers` is missing. |
| `SKIN_TOKENS` | 1.1.1 | The four owner tokens the browser draws in (below). |
| `WOWHEAD_ICONS` | 1.1.1 | `"https://www.wowhead.com/icons"`, the address the Game icons hint's button shows. |
| `ValidFileId(v)` | **1.3.3** | `true` for a plain FileDataID: a positive whole number, never NaN or infinite. A path, a glyph or a marker is not one. |
| `Resolve(stored, default, color)` | **1.3.3** | `texture, tint, fellBack` for a stored pick: `stored` when usable (a FileDataID or a non-empty path), else `default` when usable, else `FALLBACK_ICON`. `tint` nil unless the texture is a glyph; `{ 1, 1, 1 }` for a glyph with no valid color or one that fell back; else `{ r, g, b }` from `color`, one shared read-only table per color. Asks the client for nothing. |
| `FALLBACK_ICON` | **1.3.3** | `134400`, the question mark (`INV_Misc_QuestionMark`), a FileDataID on both clients: what `Resolve` draws when neither pick nor default is usable. |
| `Lease(spec)` | **1.3.3** | A lease over one host's browser (below). Raises unless `spec.owner` is a non-empty string. |

### The tab descriptor

```lua
{
  key     = "rec",                      -- unique within the tabs
  label   = "Recommended",              -- the strip's text
  tooltip = "...",                      -- optional
  list    = function(filter) return icons, loaded end,
  name    = function(icon) return "..." end,   -- optional: what the tab calls an icon
  search  = function(icon) return "..." end,   -- optional: the text a search reads
  owns    = function(icon) return true end,    -- optional: a stored icon opens on this tab
  swatch  = false,                      -- optional: the tab's icons take a color
}
```

`icons` is a list of icon **values**: a texture path or a texture id, never a table per icon. A
`loaded` of `false` says the client has not answered yet; nil reads as loaded. A descriptor without
a string `key` or a `list` function is skipped.

The built-ins:

| Key | Lists | `filter` | `swatch` |
|---|---|---|---|
| `markers` | the eight raid target markers, `Interface\TargetingFrame\UI-RaidTargetingIcon_1`..`_8` | ignored | no |
| `game` | `GameIcons(filter)`: both macro lists, spells first, each id once | `"all"`, `"spells"`, `"items"` | no |
| `glyphs` | `Glyphs(owner, filter)`: the Media catalog at the host's folder | `"all"` or a set id | yes |

### `Sources`

| Name | Since | Meaning |
|---|---|---|
| `Tabs(spec)` | 1 | The tabs a host is offered: `spec.tabs` first in the host's order (a repeated key keeps the first), then the built-ins `spec.hide` (`{ markers = true, ... }`) does not name and no host tab replaced. `spec.owner` is the host's folder, the glyph tab's paths; `spec.L` its override of `STRINGS`. The built-ins are built once per owner and `L`, so a descriptor keeps its identity for the session. |
| `TabFor(icon, tabs)` | 1 | The key of the first of `tabs` whose `owns(icon)` is true, else nil. Host tabs come first, so they are asked first. |
| `List(tab, filter)` | 1 | `tab.list(filter)`: `icons, loaded`, `loaded` true unless the descriptor answered `false`. |
| `Label(tab, icon)` | 1 | `tab.name(icon)` when it answers a string, else `"Texture id N"` for a texture id, else the path (`""` for nil). `tab` may be nil. |
| `Search(list, tab, query)` | 1 | The icons of `list` whose text on `tab` holds `query`: case-insensitive, plain text, trimmed; a blank query answers `list` itself. The text is `tab.search(icon)`, else `tab.name(icon)` (with a texture id's digits), else the id's digits or the path. Memoized per list and tab (weak), and a query that holds the last one narrows the last results. |
| `Markers()` · `MarkerPath(i)` | 1 | The eight markers' paths; one marker's. |
| `Glyphs(owner, set)` | 1 | The catalog's glyph paths at `owner`'s folder: every one (`set` nil or `"all"`) or one set's. The same table on every call for the same owner and set; `{}` without an owner. |
| `GlyphSets(L)` | 1 | `{ id, label, prefix }` for each of `Media.ICON_SETS`, in its order. |
| `GlyphLabel(name, L)` | 1 | A catalog name's label: the curated one, else the name without its set's prefix, dashes as spaces, first letter capitalized (`"ph:arrow-up"` → `"Arrow up"`). |
| `SetOf(icon)` | 1 | The set id of a glyph path, else nil. |
| `Credit(icon, L)` | 1 | The set's shown name for a glyph path, with its author where the set's license asks (`"Game-icons, by Lorc"`), else nil. |
| `GameIcons(filter)` | 1 | The game list for `filter`, and whether it is loaded. Kept once the client answered with icons; an empty answer is asked again on the next call. |
| `WarmSearch(list, tab, budgetMs)` | **2** | Builds the search text `Search` reads for `list`'s icons on `tab`, for about `budgetMs` ms (`debugprofilestop`, read at call time; without it 2,048 icons an ask), going on from where the last ask stopped; a later `Search` then builds none. `true` once every icon's text is kept (at once for an empty or missing list), `false` while there is more. The browser calls it a step at a time; a host need not. |

## The browser (`IB:New(spec)`)

```lua
local browser = IB:New({
  owner   = "MyAddon",          -- required: the host's folder (its skin owner, its glyphs' path)
  helpers = O,                  -- required: the host's LibKa0s Options instance
  title   = "Ka0s My Addon",    -- the window's title: the host's brand
  layers  = { strata = "FULLSCREEN", level = 1200, over = 1400, popup = "FULLSCREEN_DIALOG" },
  tabs    = { recommended },    -- host tab descriptors, shown first
  hide    = { markers = true }, -- built-in tabs not offered
  L       = L,                  -- overrides of STRINGS, read with rawget
  name    = "MyAddonIconBrowser",
  print   = function(line) end, -- the combat refusal's chat line
  inCombat = function() return InCombatLockdown() end,
  schedule = function(sec, fn) return handle end,
  copyWindow = function(d) return window end,
  onPickerOpen = function(swatch) end, onPickerClose = function(swatch) end,   -- 1.3.4.1
  trackPicker = function(swatch) end, releasePicker = function(swatch) end,     -- the host's own; prefer the two above
  fileIdOnly = false,           -- 1.3.3: no Markers, no Glyphs; Choose hands out FileDataIDs only
})
```

Only `owner` and `helpers` are required. `layers`: the catcher and the window sit in `strata`
(default `DIALOG`), at a band of levels whose base is UIParent's level plus `over` when given (a
browser over another modal of the host's) else `level`: the catcher at the base, the template's
background +1, the window +2, the page +3, the close X +5. `popup` (default: the strata over
`strata`) is where the Wowhead link window goes. `name` defaults to the owner's folder and
`IconBrowser`, numbered from an owner's second browser. Without `inCombat` the client's
`InCombatLockdown` is read; without `schedule`, `C_Timer.After`; without `copyWindow`,
`LibKa0s-Widgets-1.0`'s `CopyWindow` (the owner's folder as its `addonName`); without
`trackPicker` / `releasePicker`, the browser hides a color picker its own swatch opened, tracked
without leaving anything on the swatch's pooled frame (**1.3.4.1**), and tells `onPickerOpen` /
`onPickerClose`.

The browser is built on its first Open, once. Each browser holds its own selection, search, filter,
glyph set and window: two browsers share nothing.

| Method | Meaning |
|---|---|
| `Open(req)` | `req = { icon, color, onChoose(icon, color|nil), owner, lift = { names }, valid(), fileIdOnly }`. Replaces an open request. `fileIdOnly = true` (**1.3.4.1**) makes this request alone FileDataID-only, as `spec.fileIdOnly` makes every request. The first tab whose `owns` answers for `icon` (host tabs first) is opened, scrolled to it and the icon selected; an icon no tab owns, or none, opens the first tab with nothing selected. `color` is kept only for a glyph and only when valid. `lift` names the opener's special frames, taken out of `UISpecialFrames` while open and put back on the next frame after. Answers false while stood down, without AceGUI, or with no tab offered (for this request). |
| `Choose()` | `true`, or `false` and `"notOpen"` / `"combat"` / `"noSelection"` / `"notFileId"` (**1.3.3**, a `fileIdOnly` browser, or since **1.3.4.1** request, whose selection is not a plain FileDataID; nothing handed out, the browser stays open). Hands `onChoose` the icon and, for a glyph, its color (`"rrggbb"`, nil for white), then closes. In combat nothing is handed out, the browser stays open and `spec.print` gets one gray line. An opener whose `valid` answers false closes it and answers `"notOpen"`. |
| `Cancel(owner?)` | Close without choosing; with `owner`, only a browser opened for that `req.owner`. The close X, Escape and a hide of the window are a Cancel. |
| `Revalidate()` | Close when the open request's `valid` answers false. The library registers no bus message: the host calls this (or Cancel) from its own handlers. |
| `IsOpen()` | Whether a request is open. |
| `Select(icon)` | Select `icon` (nil clears). |
| `SetTab(key)` | Show a tab the host is offered; a hidden built-in's key is refused. |
| `SetFilter(key)` | Game icons: `"all"`, `"spells"`, `"items"`. |
| `SetGlyphSet(key)` | Glyphs: `"all"` or a set id; an unknown one is refused. |
| `SetSearch(text)` | Filter the shown tab (Sources.Search), from the top; kept for the session. From **2.3.6.1** a search the box still holds back (its typing debounce) is applied first, so this call wins. |
| `SetColor(hex)` | The glyph color, `"rrggbb"` or nil; a malformed one is refused. |
| `ScrollTo(row)` | Scroll the grid. |
| `State()` | `{ tab, filter, glyphSet, selected, color, offset, count, total, search, loaded, owner, fileIdOnly }` (`fileIdOnly` since **1.3.4.1**: whether the open request is FileDataID-only), nil while closed. |
| `Widgets()` | The toolbar's, grid's and footer's parts, for tests; nil before the first Open. From **2.3.6.1** `search` is the Widgets search box (an EditBox), `clear` its clear mark, `magnifier` its icon and `clearGlyph` the mark's art. |
| `LinkWindow()` | The Wowhead copy window, built on first use, in `layers.popup`. |
| `StandDown()` · `StandUp()` | The host's lifecycle: a stand-down closes the browser and refuses Open until the stand-up. |

Fields: `tabs` (the descriptors offered to the open request, in order; since **1.3.4.1** a
FileDataID-only request's set), `cells` (the `COLS` × `ROWS` virtualized cells,
each with `ibIcon`), `COLS` (12), `ROWS` (7), `GRID_TOP`, and after the first Open `frame`, `catcher`,
`chrome` and `ctx` (the page's Options panel context).

### The lease (`IB.Lease(spec)`)

```lua
local lease = IB.Lease({
  owner = "MyAddon", title = "Ka0s My Addon", layers = { ... }, tabs = { ... },   -- New's spec
  helpers = function() return NS.Options end,   -- New's helpers, or a function read at the first build
  db = NS.db,                  -- optional AceDB: a profile change, copy or reset closes the browser
  settingsFrame = nil,         -- default SettingsPanel; its hide closes the browser; false for none
})
```

Nothing is built at `Lease`: the db callbacks are registered (under pcall; a db without
`RegisterCallback` is skipped), and that is all. The browser is built by the first `Browser()` or
`Open(req)`, once, from a shallow copy of `spec` with `helpers` resolved (a function answering nil means
not yet: the next ask tries again) and without `db` / `settingsFrame`; the settings frame's `OnHide` is
hooked then, once. Building the browser reads no icon list.

| Method | Meaning |
|---|---|
| `Browser()` | The browser, built on the first ask; nil while `helpers` answers no table. A spec `New` refuses raises here, as `New` does. |
| `Built()` | Whether it has been built. |
| `Open(req)` | `Browser:Open(req)`, building first; false while stood down or with nothing to build. |
| `Cancel(owner?)` · `IsOpen()` · `Revalidate()` | The browser's, when built; nothing (false) before. |
| `ProfileChanged()` | Cancel, for a host that routes its profile change through its own bus rather than `db`. |
| `StandDown()` · `StandUp()` · `IsStoodDown()` | The host's lifecycle, built or not: a stand-down closes the browser and refuses Open until the stand-up. A host that wants the browser to keep opening while disabled calls `Cancel` instead. |

### The window

`SettingsFrameTemplate` (wow-ui-source@297d7aa:Interface/AddOns/Blizzard_Settings_Shared/Mainline/
Blizzard_SettingsPanelTemplates.xml:4-29) when `C_XMLUtil.GetTemplateInfo` does not deny it and it
still has `NineSlice` (with `Text`), `Bg` and `ClosePanelButton`; else a plain frame with the owner's
Shell, the title on its band and Core's close mark. A full-screen catcher under it swallows clicks
and the wheel, dimmed in `ib.modalDim`. Clamped to the screen, never toplevel. The page is the
helpers' `CreatePanel` (header `Choose an icon`), laid under the title band and again on every looks
change.

### The owner tokens (`SKIN_TOKENS`)

| Token | Ka0s Default | Follows | Drawn as |
|---|---|---|---|
| `ib.selStrong` | gold at 0.7 | `list.sel` | the selected cell |
| `ib.note` | `#aaaaaa` | `text.muted` | the footer's "Click an icon to select it." |
| `ib.markGray` | 0.54 gray | `icon.dim` | nothing from **2.3.6.1** (the search box's clear mark to 1.3.5.1; the box's own mark wears `icon.tint` now); kept registered |
| `ib.modalDim` | black at 0.45 | `cover.dim` | the catcher's dim |

Laid onto the host's own skin owner with `Skin:RegisterOwner(owner, { tokens = SKIN_TOKENS })` on
the browser's first build, once the host is a registered owner. A host that is not a skin owner gets
these Ka0s Default values and the window unskinned.

## What is not here

- **Storage.** A host stores a pick as it likes. The values handed out are a marker path, a texture
  id, or a glyph path with `"rrggbb"` or none for white; `IsGlyph` turns a glyph path into the catalog
  name a host may store instead.
- **Bus messages.** The browser listens to nothing; the host closes it from its own lifecycle and
  handlers (or hands `IB.Lease` its AceDB `db`).
- **The settings row.** The chooser row that opens the browser is `LibKa0s-Options-1.0`'s
  `O.IconChooser` (OptionsIconChooser 1), which leases a browser through `Lease`.
