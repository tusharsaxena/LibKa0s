# `LibKa0s-Core-1.0` — version 22.3.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Core surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Core-1.0` |
| Files and minors | `Core.lua` minor **22** · `CorePixel.lua` minor **3** · `CoreIcon.lua` minor **1** (new; paired on `Core.lua`'s minor) |
| Shipped in | v1.138.0 (unreleased) |
| Status | **Current** |
| Supersedes | [version 22.3](./version-22.3-docs.md) (v1.135.0) — no icon crop of its own: the library's crops were private 0.07 constants and each host wrote its own number |
| Superseded by | — |
| Requires | nothing new: `LibKa0s-Skin-1.0` is resolved at call time and is optional |
| Confirm in-game | `LibStub("LibKa0s-Core-1.0").MODULES` → `{ Core = 22, CorePixel = 3, CoreIcon = 1 }` |

`Since` in the tables below is the Core minor in which the member first appeared. Minors 1 and 2
were never tagged, so they have no document of their own — a `Since` of 1 or 2 means "present for
as long as any consumer could have had this major". A member of `CorePixel.lua` says so in its
`Since` (`CorePixel 2`), and a member of `CoreIcon.lua` the same way (`CoreIcon 1`).

## What changed at this version: the icon crop (`IR-LK-ICON`)

IR-LK-ICON of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the owner's ruling of 2026-12-21 (R10: every game icon cropped 0.08 a side through LibKa0s; R11: a player's zoom floored at 0.08 at draw time), which supersedes the 0.07 of the lead's call 9 in `docs/2026-11-03-SMOKE_ROUND5/`. `CoreIcon.lua` minor **1** is new, the third file of this major, loaded after `CorePixel.lua` and paired on `Core.lua`'s minor (`__iconMinor`, `__iconShellMinor`), as `CorePixel.lua` is. `Core.lua` stays 22 and `CorePixel.lua` 3. It is a file of its own because `Core.lua` stood at 1047 lines against its 1100-line re-check trigger (`docs/automated-tests/RESULTS.md`).

- **`ICON_CROP` (CoreIcon 1)** is `0.08`. Every crop the library draws reads it: `S.IconBorder`'s default zoom and `S.SquareIcon`'s `opts.crop` (SkinPaintControls 22), `W.IconText` (Widgets 35), the autocomplete's rows (WidgetsAutocomplete 9), the Feed's icon and its `iconZoom` default (FeedRow 9, FeedModel 9), the icon browser's game icons (IconBrowserWindow 4) and the settings page's icon chooser, id list and id suggestions (OptionsIconChooser 3, OptionsIdList 10, OptionsIdSuggest 3). Each reader falls back to 0.08 itself under a Core that predates this file.
- **`IsIconArt(v)` (CoreIcon 1)** is the one classifier: a file id or an `Interface\Icons\` path. It promotes the test the icon browser (`W.NativeEdge`), the icon chooser and Item Search's head icons each kept for themselves.
- **`CropIcon(tex[, z[, coords]])`, `SetIcon(tex, icon[, z])` and `IconFloor(z)` (CoreIcon 1)**: the crop on a Texture (inside a class atlas's sub-rect with `coords`), the texture and its crop in one call, and the draw-time floor for a player's zoom setting.
- **Never cropped** (the rule's exemptions, `docs/api/README.md`'s *Icon art: the rule*): Ka0s Media glyphs, atlases, round or framed UI art, sprite-sheet and ink-box pieces (a class atlas's piece crops inside it), nine-slice pieces, WHITE8X8 swatches, user artwork, mirrored Blizzard GlobalStrings and an addon's own logo.
- **Secret values.** `IsIconArt` and every number read here ask `issecretvalue` first, so a secret answers false or the crop and never raises.

`tests/test_core_icon.lua` (new) pins the members, each red under v1.137.0, where no file published them.

**What a consumer owes at its re-vendor:** nothing in code; a suite pinning the Core `MODULES` table exactly adds `CoreIcon = 1`, and a host stub answering `Kit.assertSurfaceParity` for the Core table adds the five members. **To adopt** (the owner's R18): every hand-written crop of game icon art becomes `Core.CropIcon` or `Core.SetIcon`, every `|T` markup of it `W.IconText`, and a player zoom setting is read through `Core.IconFloor` where it draws game icon art. Feature-detect while an older Core can win LibStub: `if Core.CropIcon then Core.CropIcon(tex) else tex:SetTexCoord(0.08, 0.92, 0.08, 0.92) end`.

## What changed at version 22.3: a locked window hides its resize grip (`R8B-LK1`)

Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (`R8B-LK1`), the owner's ruling of 2026-12-16: *"Hide the resize drag handle when the window is locked. Check this for all other addons and windows. Make this an upstream standard."* `Core.lua` 21 -> **22**; `CorePixel.lua` stays 3.

- **Why.** Until this version the grip was shown once, at build, and the library never hid it: a host that hid a locked grip owned every `SetShown` writer for it, and `canResize` was only a gate on the press. Hosts did it three different ways (an inert visible grip, a hidden one, nothing), and a window that folds (`W.Fold`) showed the grip again on every expand unless the host passed `gripShown`.
- **`opts.isLocked` (Since 22).** `function(frame) -> truthy` while the window is locked. When given, the grip is shown only while it answers falsy and no `W.Fold` has folded the window, and **every left mouse-down while it answers truthy is refused**, before `canResize` is asked (the two are AND-ed: unlocked, a falsy `canResize` still refuses). Visibility reads `isLocked` **alone**, never `canResize`, because a host's `canResize` may have side effects. It is read at build, on the sized frame's `OnShow` (hooked, not set), and whenever the host syncs (below). Not a function: ignored. Not `pcall`'d, as every other callback here.
- **`grip:Sync()` (Since 22).** Re-reads `isLocked` and shows or hides the grip. There is no lock bus: the host calls it, or `SyncResizeGrips`, from wherever its lock changes. On a grip built without `isLocked` it does nothing, so the host's own `SetShown` stays the only writer there.
- **`grip:IsLocked()` (Since 22).** Whether `isLocked` answers truthy now; `false` on a grip built without it. `W.Fold` (WidgetsHeader minor 7) reads it.
- **`SyncResizeGrips([owner])` (Since 22).** `Sync` on every grip built with `isLocked` and with `opts.owner == owner`, or on every such grip when `owner` is nil. The registry is weak-keyed (`__lockGrips`), so it never keeps a grip alive. Dot or colon call (`Core.SyncResizeGrips("MyAddon")` or `Core:SyncResizeGrips("MyAddon")`).
- **Folded.** `W.Fold` writes `grip.__folded` at each lay-out (WidgetsHeader minor 7), so a `Sync` or an `OnShow` while folded keeps the grip hidden; folded always hides.
- **Combat and clients.** The grip is a non-secure `Button`, so `SetShown` is legal in combat on Retail and on WoW Forever alike; nothing here reads a secret value.
- **Unchanged without `isLocked`:** the grip is minor 21's, shown at build and pressable, `Sync` a no-op, never registered.

`tests/test_core_resize_lock.lua` (new): the grip cases each red under `Core.lua` 21, and the fold cases red under WidgetsHeader 6. `tests/test_widgets_footer.lua` gains the footer case (Widgets 33).

**What a consumer owes at its re-vendor:** nothing; a host passing no `isLocked` is unchanged. **To adopt** (the owner's ruling makes it the standard for every lockable window): pass `isLocked = function() return <the window's lock> end` to `MakeResizable` (or in `W.Footer`'s `opts.resize`), call `grip:Sync()` or `Core.SyncResizeGrips(<owner>)` from the lock's reaction, and delete the host's own grip `SetShown` writers and any `gripShown` it passed to `W.Fold` only to keep a locked grip hidden. Feature-detect while an older Core can win LibStub: an older grip has no `Sync`, so call `if grip.Sync then grip:Sync() end`, and `if Core.SyncResizeGrips then ... end`.

## What changed at version 21.3: the pixel watch stops where the host says (`ISS-LK132`, LibKa0s#132)

Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (`ISS-LK132`, the owner's option 1: opt-in). `CorePixel.lua` 2 -> **3**; `Core.lua` 21 (moved by the lint change below, in the same release).

- **Why.** The pixel watch (`__WatchPixels`, reached by every pixel-true Widgets surface: the Footer's hairline, a Dropdown's or SearchBox's edge, the shared menu's rule, a Bar's lines, a LineChart, and the Skin major's `P.pxWatch` edges) post-hooks `SetScale` on the watched frame and on every ancestor. A per-instance `hooksecurefunc` writes a `SetScale` key onto each hooked frame, so a host that hangs a panel off a frame it does not own (a Blizzard frame, another addon's dialog) wrote onto that frame. PremadeGroupsFilterExtension's flat Dropdowns do so today, onto PremadeGroupsFilter's dialog and PVEFrame.
- **`PixelStop(root)` (Since CorePixel 3).** Records `root` as a pixel stop for the life of the frame, in the library's own weak-keyed table (`__pxStops`); nothing is written on `root`. Answers `root`; a non-frame answers nil and records nothing. Dot or colon call. Every later watch whose walk passes through `root` ends there, **inclusive**, whoever starts it: a widget built without any option, a skin repaint, a line chart. **Register the root before building under it:** a hook already made cannot be unmade (`hooksecurefunc` has no inverse), so a stop registered after its children were built leaves the keys they wrote.
- **`RefreshPixels()` (Since CorePixel 3).** Runs every pixel-scale listener once, each under `pcall` with an error routed to `geterrorhandler()`. It is the host's re-lay for a scale change above its stop that no hook sees (a third party's `SetScale` on a non-owned ancestor). Cheap: each listener re-lays only what moved. Dot or colon call.
- **`__WatchPixels(frame, stopAt)` and `__PixelBackdrop(frame, stopAt)`** (internal) take an optional stop. Before hooking anything the walk finds its bound read-only (`GetParent` alone, guard 32): the first frame on the chain that is `stopAt` or a registered stop. It hooks `frame` up to the bound, inclusive, and nothing above it. With no `stopAt` and no registered stop on the chain it walks to the top exactly as before (the default). A `stopAt` that is **not on the chain** (or not a frame) **fails closed**: `frame` alone is hooked, because a foreign write is the one outcome the caller asked to prevent.
- **The screen hook is made in every case.** `UIParent:HookScript("OnSizeChanged", ...)` writes no Lua key on UIParent, so a UI scale or display-size change still re-lays every pixel surface under a stop, on both clients. A `SetScale` above the stop is picked up on the next screen change, a Footer's next show (Widgets 32's `pixelStopAt`) or `RefreshPixels()`.
- **Safety.** Above the bound only identity comparisons and table lookups run (`f == stopAt`, `__pxStops[f]`); no scale or geometry is read off a frame the host does not own, and no secret value reaches a comparison this adds. The same code path on Retail and WoW Forever.

`tests/test_core_pixel_watch.lua` (ten cases; nine red under CorePixel 2, the first the characterization of the unchanged default). `tests/test_widgets_pixel_edges.lua` gains two cases (a Dropdown and a SearchBox, and a non-flat skin's holder edge, under a registered stop).

**What a consumer owes at its re-vendor:** nothing unless it hosts pixel-true widgets under a frame it does not own. Such a host calls `Core.PixelStop(root)` once, on its own root frame, **before** building anything under it, feature-detected while an older copy can win LibStub: `local Core = LibStub("LibKa0s-Core-1.0", true); if Core and Core.PixelStop then Core.PixelStop(f) end`. A host whose root's ancestors can change scale while it shows calls `Core.RefreshPixels()` where it already re-reads that scale.

## What changed at version 21.3: the size readers ask about a secret first (`LKA-25`)

``Core.lua` minor 21 (already moved by `LKA-7` on this branch).` A value that may be secret is asked about with `issecretvalue` (read bare, at call time) before
anything compares it, as v1.124.1 did for every reader named `finite` (`F-011` of the library's
2026-12-08 review, `LKA-25` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`). In the
client `type()` of a secret number answers `"number"` and any comparison of it raises. No member,
argument or answer moves for a plain number; no reaching path was known.

- **`MakeResizable`'s size reads** (**21**): the frame's `GetWidth` / `GetHeight` and
  `UIParent`'s, and the `minWidth`, `minHeight`, `maxWidth` and `maxHeight` options, read through one
  helper. A secret is no size there: a secret width or height bounds the frame as an unlaid one
  does (minimum 0, maximum the screen), where version 20.2 raised "attempt to compare".

## What changed at version 21.3: lint only (`LKA-7`)

**Lint only; the contract does not move.** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `Core.lua` (minor 21), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from the previous version's only in the minor.

## What changed at version 21.3: a public pixel size (`LK-117`, LibKa0s#117)

Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/` (`LK-117`). `CorePixel.lua` 1 -> **2**; `Core.lua` stays 20.

- **Why.** Core had no public pixel-size surface, so Ka0s Loot History's tooltip separator (`modules/HoldingsTipPaint.lua`) and Item Search read the double-underscore `__PixelSize` through LibStub at call time, depending on an internal.
- **`PixelSize(frame[, n])` (Since CorePixel 2).** `n` physical pixels (1 by default; a non-number is 1) in `frame`'s UI units: `PixelUtil.GetPixelToUIUnitFactor()` over `frame:GetEffectiveScale()`. `n` itself where the client has no PixelUtil, `frame` is not a frame, or its effective scale is not a positive number. Either call form works: `Core.PixelSize(frame, n)` and `Core:PixelSize(frame, n)` answer the same (the colon call's `self` is dropped). Both clients: PixelUtil is read through an existence check, never assumed.
- **`__PixelSize` stays, as an alias.** It is the same function, so every reader of the old name (Widgets, the Skin major's `P.px`, the line chart, and the hosts above) answers exactly what it did at 20.1. The other pixel members (`__WatchPixels`, `__OnPixelScale`, `__PixelBackdrop`, `__RefreshPixelBackdrops`) stay internal.

`tests/test_core_pixel_size.lua` (four cases), red under CorePixel 1.

**What a consumer owes at its re-vendor:** nothing. A host that reads `__PixelSize` may switch to `PixelSize`, feature-detected (`type(core.PixelSize) == "function"`) while a copy older than CorePixel 2 can still win LibStub.


## What changed at version 20.1: the preview stand-in and the class -> skin -> swatch ladder (`FB-LK-01`)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/` (`FB-LK-01`), the owner's 2026-11-24 K and P findings: "Unit > Text label > font when use class is enabled, it doesnt actually use the class color, instead it uses the label color (on my hunter I expect it to be green)", and on Party Frame Enhanced's cast bar "Use class color for fill doesnt seem to work, always uses the normal cast color". `Core.lua` 19 -> 20.

- **`ClassColor(unit[, standIn])` and `ResolveColor(stored, on[, unit][, standIn])` (Since 20).** `standIn` (default nil) is resolved in place of `unit` while `UnitExists(unit)` answers false. A host passes `"player"` while it previews, unlocks or simulates, so a frame describing a target, focus or party member that is not there shows the player's class. A unit that exists is never replaced, an NPC included, and with no `standIn` both answer exactly as at 19.
- **`FollowColor(stored, classOn, unit, fromSkin, skinReader[, token][, standIn])` (Since 20).** The collection's one ladder (options-ui-§17): a class color that resolved first, whatever the skin companion says, keeping the stored alpha; else, while `fromSkin` is true, `skinReader(token)` (r, g, b[, a] or a color table; nil where the skin leaves the token alone), its alpha else the stored one; else the stored swatch. Five values out: `r, g, b, a` and `"class"`, `"skin"` or `"stored"`. So a class toggle with no class to show follows the skin like a toggle that is off, which the private copies in KickCD and Absorb Tracker did not do.

`tests/test_core_follow_color.lua` (nine cases), red under 19.

**What a consumer owes at its re-vendor:** nothing; every new parameter is optional. A host with a private class/skin ladder may replace it with `FollowColor`, and a host that previews a unit that is absent passes `"player"` as `standIn`.


## What changed at version 19.1: a host skin wears its owner's bands (`SD-LK-97.16`, LibKa0s#97)

`Core.lua` moves 18 -> **19** (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, Batch D; the
audit is `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/`, the owner's ruling R-2). No member is added.

- **Why.** Through minor 18 `ApplySkin(frame, skin, owner)` took the owner's facade only when `skin` was
  nil. A host that draws its own window edge hands its own table (Quick Comms' pad window, `R.SkinFor`), so
  `S.Shell` never ran on it and a skin's window gradient (`win.bgTop` / `win.bgBottom`: WoW Midnight, WoW
  Forever) and background art (`win.bgTexture`: WoW Default) never drew there, although the same skin's
  Preview window, modal and toast wore both.
- **`skin.skinBands`.** A host table with `skinBands = true` and a registered `owner` is painted as before
  (the host's backdrop, fill, edge, inner rule and title tint), then handed to the owner's `S.Shell` with
  `{ keepEdge = true, noTopBar = true, inset = skin.insets.left }` (LibKa0s-Skin-1.0's SkinPaint minor 20):
  the skin's gradient and tiled art draw inside the host's inset and follow the owner's switches, and the
  host's edge is never replaced. The host sets it while its background follows the skin (Quick Comms:
  `backgroundFromSkin` on and no class color), so the bands sit under the skin's own fill.
- **A later host table without it** hides those bands again (`S.Shell` with `noBands`), on a frame whose
  last Shell call for this owner was a `keepEdge` one; a host that stops following the skin loses them.
  And a later call with no `skin` on such a frame is the owner's whole `S.Shell` again (`S.Shell(frame, {})`,
  not a bare call, which would repeat the recorded `keepEdge`).
- **Unchanged.** A host table without `skinBands`, an unregistered owner, or no owner paints exactly what
  minor 18 painted, call for call (`tests/test_skin_follow_shells.lua`); `skin == nil` with an owner is
  minor 13's hand-off.

**What a consumer owes at its re-vendor:** nothing. Quick Comms adds `skinBands` in `R.SkinFor` while its
pad window's background follows the skin (its addon item under `SD-SK-QC`, which closes the pad-window
GAP of the audit's QuickComms table).

## What changed at version 18.1: the settings-opener registry (`LK-86`, LibKa0s#86)

`Core.lua` moves 17 -> **18** (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7, research notes R4 §1.2 and R9 C8). Three lib-level members are added; nothing else moves.

- **Why.** Every window the library draws carries a settings mark from this release (LibKa0s-Widgets-1.0's `HeaderButtons`, owner ruling Q3: left to right *extras · settings · close*), and no window descriptor says how its addon's settings open. Only the launcher knows (`openSettings`, required by launcher-§1). So `LibKa0s-Launcher-1.0`'s `New` (minor 11) registers that opener here, keyed by the addon's folder name, and a window's mark asks by its own `addonName`.
- **`RegisterSettingsOpener(owner, fn)`** records `fn` for `owner` (a non-empty string) and answers `true`; a later call replaces it; anything else records nothing and answers `false`.
- **`HasSettings(owner)`** answers whether `owner` has an opener.
- **`OpenSettings(owner, ...)`** calls `owner`'s opener with `...` under `pcall`, a raise going to the error handler and never into the click that asked, and answers `true` when it ran clean; `false` with no opener or after a raise. A combat refusal is the opener's own: the launcher's is the host's `openSettings`.
- **The key is the addon's folder name.** Every library window's settings mark asks by its descriptor's `addonName` (the console's, the copy window's, the perf panel's `addonName` else `name`, the sim panel's host `name`, the skin picker's owner). `tests/test_header_buttons.lua` pins the lookup. A host whose launcher `name` is not its windows' `addonName` gets a settings mark that opens nothing; each host is checked at its re-vendor (R9 C8).
- **Kept across minors.** The registry is `lib.__settingsOpeners`, created once (`or {}`), so a newer Core copy keeps the openers an older one held.

**What a consumer owes at its re-vendor:** nothing. Core is parity-checked by no host.

## Also at version 18.1: the close's tooltip (`SR-L2`, smoke round 1)

Still `Core.lua` minor **18**: ruling 3 of the same bundle's `SR1_SMOKE_ROUND1.md`, every title-bar control on every library window carries a tooltip. No Core member is added.

- **`MakeCloseButton`'s close says "Close".** Its docblock said it had no tooltip, "as it has always been"; that ends. It is `LibKa0s-Tooltip-1.0`'s `AttachTitleTip` with that major's `CloseTip(addonName)` (`CLOSE_STRINGS.CLOSE_TIP`, "Close", or the owner's own words through `SetCloseTip`), resolved at call time: on hover the game tooltip owned by the close at `ANCHOR_NONE`, one line in the owner's `gtip.title` when `addonName` is a registered skin owner, attached and centered **above** the close by `PlaceAttached`, hidden on leave. It is hooked (`HookScript`) after the skin's own hover pair, so the rest and hover colors are unchanged. A payload without the Tooltip major builds the close with no tooltip, as before. See the Tooltip 1 document's *The title-bar tooltip*.

**What a consumer owes at its re-vendor:** a suite that hovers a library close and pinned that nothing shows re-pins it.

## Also at version 18.1: the close rests as every title-bar control does (`SR-L3`, smoke round 1)

Still `Core.lua` minor **18**: ruling 4 of the same bundle's `SR1_SMOKE_ROUND1.md`, every title-bar control rests in `icon.tint` and lights in `text.link`, the close X in `close.hot`. No code in `MakeCloseButton` moves: its gray (`CLOSE_REST`, 0.7, 0.7, 0.72) is Ka0s Default's `icon.tint` and its red (`CLOSE_HOT`) is `close.hot`, and an owned close is still painted by the facade's `S.CloseButton` in `close.rest` / `close.hot`. What moves is the skins: **every skin's `close.rest` is its `icon.tint`** (LibKa0s-Skin-1.0, SkinDefsOthers 10, through `FOLLOW`), where the eight other skins each set their mockup's `closeColor`. `tests/test_skin.lua` pins `CLOSE_REST` to Ka0s Default's `icon.tint` as well as its `close.rest`.

**Why an alias, not the close painted in `icon.tint`.** `close.rest` stays the token the close is painted from, so a host owner token over it (or a skin that sets one) still draws, and `S.CloseButton`'s contract does not move; each skin's value equals its `icon.tint`. A host that overrides `icon.tint` with an owner token and wants its close to follow sets `close.rest` to the same value.

**What a consumer owes at its re-vendor:** a suite that pinned a skin's close color at its old `close.rest` re-pins it. No Core member moves.

## What changed at version 17.1: the pixel edges peel (FU-L2)

A pure move, on the seam `CLAUDE.md`'s census named (FU-L2 of Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`); no public or internal member and no behavior changes, so `members-17.1.json` lists the same names as version 16.

**`CorePixel.lua` minor 1** (new, loaded after `Core.lua`) carries the pixel edges section out of `Core.lua`, which moves to **minor 17**: `__PixelSize`, `__OnPixelScale`, `__WatchPixels`, `__PixelBackdrop` and `__RefreshPixelBackdrops`, with their state tables (`__pxScales`, `__pxBackdrops`, `__pxListeners`), unchanged. It is paired on the shell's minor (`__pixelMinor`, `__pixelShellMinor`), as every secondary file of a major is. This is the first time `LibKa0s-Core-1.0` spans two files, so its version key is two numbers from here. A payload without the file loads whole and has no pixel members; Widgets and the Skin major resolve them at call time and draw in UI units, as under a Core older than minor 16.

## What changed at version 16: pixel edges (SF1-L1)

**`Core.lua` minor 16** (Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/SF1_SMOKE_FEEDBACK.md`, feedback items 3 and 4). No public member is added, removed or renamed, so `members-16.json` lists the same names as version 15. Four internal members (`__`, not host contract) are the one mechanism `LibKa0s-Widgets-1.0` and `LibKa0s-Skin-1.0` share, here because Widgets has no Skin dependency:

| Member | Since | Meaning |
|---|---|---|
| `__PixelSize(frame, n)` | 16 | `n` physical pixels (1 by default) in `frame`'s UI units: `PixelUtil.GetPixelToUIUnitFactor()` over `frame:GetEffectiveScale()`. `n` itself where the client has no PixelUtil or the frame no scale. The Skin major's `P.px` calls it (its body until SkinPaintExtras minor 18). |
| `__WatchPixels(frame)` | 16 | Hooks UIParent's `OnSizeChanged` once (a UI scale or display size change) and post-hooks `SetScale` on `frame` and each ancestor once each, recording the last scale so the same scale again costs one comparison. A change runs every listener. Hooks, never an event: a library-wide registration would outlive every host's stand-down. |
| `__OnPixelScale(key, fn)` | 16 | Run `fn` on every pixel-scale change, one per `key`, so a newer copy's listener replaces its own. Each runs under pcall. Core's own re-lays the pixel backdrops; the Skin major's re-sizes its recorded pixel edges (`Skin:__RefreshPixels`). |
| `__PixelBackdrop(frame)` | 16 | Makes a BackdropTemplate frame's backdrop pixel-exact; a frame with no `SetBackdrop` of its own is left alone. From then on every `SetBackdrop` on it, a skin's included, reads `edgeSize` and every `insets` side as **physical pixels**, and `GetBackdrop` answers the table as given, so a skin that saves and restores the backdrop restores the same pixel count. The backdrop's pieces (`TopLeftCorner` … `Center`) are snapped to the pixel grid, because the template turns snapping off and a 1 px edge at a fractional position smears over two pixels. It is laid again, both colors kept, on a pixel-scale change and on each show (a reparent), only when the pixel size moved. A backdrop already laid when it is called is laid again at once where a pixel is not one UI unit. Idempotent. Answers `frame`. |

A host calls none of them. Widgets minor 24 calls `__PixelBackdrop` on its dropdown, search box, menu levels and autocomplete list, resolved at call time, so a Core without it draws them in UI units as before and no `NEEDS_CORE` floor rises.

## What changed at version 15

**`MakeResizable` keeps a frame's anchors** (`Core.lua` minor **15**; SF-L6, LibKa0s#72). No member is
added, removed or renamed, so `members-15.json` lists the same names as version 14.

- A frame with an anchor on a frame other than the screen (a cell, a parent) is put back on that
  anchor after a drag, with the size the drag made. The anchors are read at mouse-down and restored at
  mouse-up. A window anchored to `UIParent` behaves as before: the drag's anchor stands.

**`ApplySkin` hides the line under a window's title** (`Core.lua` minor **15**, not yet shipped, so no
bump; `R4-SEP` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`, the owner's "no separator line
below header" for every window of every addon, images 23 to 29). No member moves.

- A `frame.divider` (a table with `Hide`) is hidden on every call, whatever `skin` says, where it was
  tinted `skin.divider` and left shown. The title tint, the backdrop and the inner border are as they
  were. Through `S.Shell`, which reaches this seam, no Shell-painted window draws the rule under any
  skin: DpsRace's HUD and Results, Drop Watcher's main window, WhatGroup's popup and every debug
  console (whose own divider `LibKa0s-DebugLog-1.0` no longer makes). `lib.SKIN.divider` keeps its
  value, which Ka0s Default's `divider` token equals, for a body rule drawn in it.
- **This moves a look** in every window that carried the convention. **Hosts owe**: a header line a
  host draws itself, not as `frame.divider` (BankLedger's ledger and session window, Loot History's
  browser, DpsRace's Gear and Timeline modals, MultiMeters' meter window), is the host's to remove; a
  host test that pinned the divider's tint reads it hidden.

### Version 14, for the record

**The resize grip takes a skin owner** (`Core.lua` minor **14**; LK-06b of Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, ruling R-5, decision D-14). No member is added, removed or
renamed, so `members-14.json` lists the same names as version 13.

- **`MakeResizable`'s `opts.owner`**: an addon folder name. When it names a **registered** skin
  owner (resolved at call time through `lib.__SkinFacade`, as `ApplySkin`'s `owner` is), the grip's
  three art textures (normal, highlight, pushed, as the `Button` answers them) take the owner's
  `icon.grip` (`LibKa0s-Skin-1.0`, SkinDefs minor 16): a color desaturates the art and tints it, so
  the token's hue is what shows; `false`, which Ka0s Default and WoW Default carry, leaves the
  client's art as drawn. Every other skin's `icon.grip` is its `icon.tint`. The grip is painted
  again after each of the owner's skin switches, a tinted grip given its own color back when the
  new skin says `false`.
- **A window's grip**: neither *Ignore settings panel* nor *Ignore fonts* applies (there is no face,
  and a resizable frame is a window, not the settings panel).
- **Anything else is version 13, call for call**: no `owner`, a value that is not a string, an
  unregistered name, a client without the Skin major, and an older Skin copy without the token. On
  Ka0s Default an owned grip is never touched.
- **The library's windows pass their owner**: the debug console (`DebugLogWindow.lua` minor 2), the
  perf panel (`PerfPanel.lua` minor 11), the sim panel (`SimPanel.lua` minor 8) and every copy window
  (`WidgetsCopyWindow.lua` minor 2), each its own skin owner, and only when it is a registered one.

**What a host must change: nothing.** A host that adopted skins and builds its own resizable window
may pass its folder name as `opts.owner`.

## What changed at version 13

**The window skin and the close control take a skin owner** (`Core.lua` minor **13**; LK-06 of
Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`). No member is added, removed or renamed, so
`members-13.json` lists the same names as version 12.

- **`ApplySkin(frame[, skin[, owner]])`**: a third argument, an addon folder name. When it names a
  **registered** skin owner (`LibKa0s-Skin-1.0`'s `IsOwner`: the addon called
  `Skin:RegisterOwner`) and `skin` is absent, the window is painted as before and then handed to that
  owner's facade, `S.Shell(frame)`, which paints it from the owner's skin and records it so a skin
  switch repaints it. On Ka0s Default, `S.Shell` is this very call with `lib.SKIN`, so the window
  looks as it always did. A host's own `skin` table wins over the owner and is never handed to a
  facade.
- **`MakeCloseButton(parent, onClick[, addonName])`**: when `addonName` is a registered skin owner,
  the control is built exactly as before (the Media `close` icon or the multiplication sign) and then
  handed to the owner's facade, `S.CloseButton(b, { own = true })`: its rest and hover colors become
  the skin's `close.rest` and `close.hot` (Ka0s Default's are the gray and red below) and follow a
  switch. The facade replaces the button's `OnEnter` / `OnLeave` pair with its own, which reads the
  skin at call time.
- **Anything else is version 12, call for call.** A name counts as an owner only once that addon
  registered it, because every consumer already passes its folder name to `MakeCloseButton` and the
  ones that never adopted skins must keep drawing exactly what they drew; an unregistered name, no
  name, and a client without the Skin major all take version 12's path, Media behavior included.
  `tests/test_widgets_skin.lua` pins the three spellings to one trace.
- **Core does not floor on the Skin major.** The Skin major floors on Core, so Core resolves it at
  call time through `LibStub("LibKa0s-Skin-1.0", true)`, as `MakeCloseButton` resolves Media; an
  older Skin copy without `IsOwner` or `For` counts as none. The resolver is the internal
  `lib.__SkinFacade(owner)` (`__`-prefixed: not host contract, not in the manifest).

**What a host must change: nothing.** A host that adopted skins (registered its owner) passes its
folder name as `owner` to `ApplySkin`; its `MakeCloseButton` calls already pass it.

## What changed at version 12

**One member is added: `RaiseStaticPopups()`** (`Core.lua` minor **12**; STRATA_MODEL LK-01 of the
2026-10-24 strata review, XS-08). It walks `StaticPopup1` through `StaticPopup<N>`, where `N` is the
client's `STATICPOPUP_NUMDIALOGS` when that is a number and 4 otherwise, and calls `Raise()` on
each one that is a table with `IsShown` and `Raise` functions and is shown. Each `Raise` is
`pcall`'d; the count of popups actually raised is the answer. It never shows, hides, re-stratas or
`SetToplevel`s a Blizzard frame (XS-21), and a client without those globals raises nothing and
answers 0.

It is public, not file-local, because three majors call it: the DebugLog console, the Perf panel and
the Sim panel each run it from their window's `OnShow` (DebugLog minor 21, PerfPanel minor 9,
SimPanel minor 6), so a tool window shown after a destructive confirmation never covers it. That is
the library half of `frame-layering-§4`'s "a toplevel tool window re-raises a shown StaticPopup when
it shows". Each caller reads it at call time and guards it, so none of them raises its Core floor.

**What a host must change: nothing.** A host may call it from a window of its own that shows over a
confirmation, but nothing asks it to.

## What changed at version 11

**Comment-only; no member or behavior change** (LibKa0s#57). `Core.lua` moves to minor **11** so a
corrected copy wins the LibStub race. `MakeCloseButton`'s docblock said the × is what "every window
gets on an install missing the art". It never was. The × is what a caller that passes no
`addonName` gets and what a host without the Media module gets. A host that passes its name but did
not declare `close` on its `LibKa0s icons:` line gets a **blank** control, because `Media.Icon`
answers a path from the catalog and never checks that the file exists: no fallback for a missing
file ever existed, before pruning or after. `close` is the host's to declare (`library-stack-§7`'s
icon subset; the library-drawn table in [docs/releasing.md](../../releasing.md)). See
[Which close control you get](#which-close-control-you-get).

## What changed at version 10

**No member is added: `MakeResizable` gains three optional `opts` fields** (LibKa0s#41), so the
three hosts that hand-roll the same grip can adopt the library's: a lock gate, a once-per-release
callback for persisting, and a parent for the grip. Nothing is removed, no existing field changes,
and every existing caller (the library's own debug console, copy window and perf panel included)
passes none of them and behaves exactly as at version 9.

| `opts` field on `MakeResizable` | | Since |
|---|---|---|
| `canResize` | `function(frame)`, read at every left mouse-down; falsy refuses the resize and leaves the grip visible. | **10** |
| `onResizeStop` | `function(width, height)`, once per completed grip sizing, after `onResize`; never from `OnSizeChanged`. | **10** |
| `gripParent` | The frame the grip is drawn on and anchored to; sizing still acts on `frame`. | **10** |

### The resize grip

`MakeResizable(frame, opts)` makes `frame` resizable (`SetResizable(true)`), bounds it, and builds a
16 × 16 `Button` in its bottom-right corner (of `opts.gripParent` when one is given, else of `frame`),
one pixel inside the edge and ten frame levels above that frame so no content child covers it, wearing the client's own chat size-grabber art
(`Interface\ChatFrame\UI-ChatIM-SizeGrabber-Up`, `-Highlight`, `-Down`). The art is stock rather
than a collection icon because it ships with every client and needs no addon folder to resolve,
which is the reason `MakeCloseButton` needs one. The grip is shown at build, unless `isLocked` (**22**) answers truthy then. It is answered and kept
as `frame.resizeGrip`. Call it once, after the frame has its default size.

| `opts` field | Meaning | Default |
|---|---|---|
| `minWidth`, `minHeight` | The smallest the window may be. | The frame's current size |
| `maxWidth`, `maxHeight` | The largest. | The size of `UIParent` (4096 where it cannot say, which is headless only) |
| `widthOnly` | Pin the height: min and max height are both `minHeight`, or the current height when `minHeight` is not given. | `false` |
| `onResize` | `function(width, height)`, run on mouse-up after sizing and on every `OnSizeChanged`. Either argument may be `nil` where the frame cannot say; relayout from the frame when it matters. It runs on every size tick, so it is for **relayout**, never for persisting. | none |
| `canResize` (**10**) | `function(frame) -> truthy/falsy`, handed the sized frame and read fresh at every left mouse-down, before `StartSizing`. Falsy refuses: nothing starts, and the next mouse-up is inert (no stop, no user-placed restore, no `onResize`, no `onResizeStop`). A drag already under way finishes even if the answer flips mid-drag; it is never read at mouse-up. It never touches the grip's visibility. Not a function: ignored, and the grip always resizes. | none (always resizes) |
| `onResizeStop` (**10**) | `function(width, height)`, run exactly once per mouse-up that ends a sizing the grip started, after `StopMovingOrSizing`, the user-placed restore and `onResize`, with the same size. Never from `OnSizeChanged`, never after a refused mouse-down or a stray mouse-up. This is where a host **persists** geometry. Not a function: ignored. | none |
| `gripParent` (**10**) | The frame the grip is built on, anchored to and leveled from. Sizing, the bounds, the user-placed flag, the `OnSizeChanged` hook and `frame.resizeGrip` all stay on `frame`. For a host that sizes a clean anchor and draws on an art frame laid over it, so the grip takes the art frame's strata, alpha and visibility. Not a table: ignored. | `frame` |
| `isLocked` (**22**) | `function(frame) -> truthy` while the window is locked. The grip shows only while it answers falsy (and no `W.Fold` has folded the window): read at build, on the frame's `OnShow`, at `grip:Sync()` and at `SyncResizeGrips(owner)`. Every left mouse-down while it answers truthy is refused, before `canResize` is asked. Visibility never reads `canResize`. Not a function: ignored, and the grip is minor 21's. | none (shown, never hidden by the library) |
| `owner` (**14**) | An addon folder name. A **registered** skin owner's `icon.grip` tints the grip's art, live across its skin switches (*What changed at version 21.3*). Anything else, a non-string included: the client's art as drawn. | none |

- **Bounds through a Compat-style guard.** `SetResizeBounds(minW, minH, maxW, maxH)` where the frame
  has it, else the pre-10.0 `SetMinResize` / `SetMaxResize` pair, else nothing.
- **Mouse-down** with the left button (or no button named) asks `canResize` when one is given and,
  unless it refuses, runs `StartSizing("BOTTOMRIGHT")`; any other button does nothing. **Mouse-up**
  after a sizing it started runs `StopMovingOrSizing()`, restores the user-placed flag (below), calls
  `onResize` with the frame's size and then `onResizeStop` with it. A mouse-up with no sizing in
  progress does nothing, so a stray one cannot rewrite the flag or fire either callback.
- **`onResize` versus `onResizeStop`.** `onResize` runs on every `OnSizeChanged` as well as on
  mouse-up, so a drag calls it once per frame and a programmatic `SetSize` calls it too: relayout
  there. `onResizeStop` runs once, on release: save there. A host that maps its SavedVariables write
  onto `onResize` writes on every frame of a drag.
- **A locked grip is hidden (22).** With `isLocked` the library hides the grip while the window is
  locked or folded and refuses every press while locked; the host re-syncs it from its lock reaction
  (`grip:Sync()` or `SyncResizeGrips(owner)`), and the frame's `OnShow` re-reads it. The owner ruled
  on 2026-12-16 that a locked window shows no resize handle, so the inert visible grip version 21.3
  allowed (LootHistory's `canResize = function() return not locked end` alone) is retired at
  adoption. Without `isLocked` the library still shows the grip once and never hides or dims it, and
  a host that hides it owns every `SetShown` writer.
- **No callback is wrapped in `pcall`**, the same as `onResize`: an `isLocked`, `canResize` or `onResizeStop` that
  raises is a host bug, and it reaches the error handler from the grip's script handler.
- **`OnSizeChanged` is hooked, not set**, so a script the frame already had keeps running, first.
- **It answers `nil` and changes nothing** where there is no `CreateFrame`, or the frame has no
  `SetResizable` / `StartSizing`.

**The size is session state and lives on the frame.** Each window is built once and kept, so a
size the player drags to survives a hide and a show: nothing stores it and nothing reapplies the
default on a later show. It is never written to SavedVariables (`debug-logging-§1` forbids a host to
save it either), and a `/reload` rebuilds the window at its default.

**The client's layout cache, and what was found about it.** The client keeps `layout-local.txt` for
frames the player moved or sized. `StartMoving` and `StartSizing` both mark a frame *user-placed*,
and a named user-placed frame has its anchor and its size written to that cache at logout and put
back when a frame of that name is created again. Every window here is named, and the drag each has
always had goes through `StartMoving` and never clears the flag, so a **dragged** window is
user-placed today. That is unchanged: position behaves exactly as it did. What the grip prevents is
a resize making a window user-placed that a drag had not, which is the one route by which a chosen
size could reach the next session: it reads `IsUserPlaced()` before `StartSizing` and puts that
answer back after `StopMovingOrSizing`. A window that was only resized stays out of the cache; one
that was dragged as well is in it exactly as it is today, and its builder sets the default size
after `CreateFrame` returns, so a size the cache put back at creation is replaced before the window
is shown. When the client applies the cache is not something a headless suite can observe, so the
in-game smoke check (resize, `/reload`, the default size is back, dragged and undragged) is the
confirmation.

### The degradation stub at version 10

Unchanged from version 9, and no new member is owed: the member manifest is the same, so a host's
Core degradation stub keeps the one line it already has. A host that passes the new fields to the
stub gets `nil`, which every caller reads as "no grip".

```lua
Core.MakeResizable = function() return nil end
```

## What changed at version 9

**One lib-level member arrives: `MakeResizable`, the resize grip the collection's diagnostic
windows share.** Nothing is removed, no existing member changes, and no descriptor field changes.
It is additive and guarded from the caller's side: `LibKa0s-DebugLog-1.0` 15, `LibKa0s-Widgets-1.0`
11 and `PerfPanel.lua` 6 call it only when it exists and keep their fixed windows when it does not,
so no module raises its Core floor for it (a floor raise would make those modules absent in a host
still carrying Core 8).

| | | Since |
|---|---|---|
| `MakeResizable(frame[, opts])` | A bottom-right grip that resizes `frame`, with bounds, a relayout callback and the user-placed flag handled. Answers the grip, or `nil`. | **9** |

The grip is described as it is now, minor 10's three fields included, under
[The resize grip](#the-resize-grip). At version 9 it had none of them: every left mouse-down sized,
`onResize` was the only callback, and the grip was always the sized frame's child.

### The degradation stub at version 9

A host whose Core degradation stub is held to this version's member manifest by
`Kit.assertSurfaceParity` adds `MakeResizable` to it. The body is one line, and answering `nil` is
the whole contract: every caller in this library treats a missing or `nil`-answering helper as "keep
the fixed window".

```lua
Core.MakeResizable = function() return nil end
```

## What changed at version 8

**`Format` no longer raises on a secret in a numeric slot, and three lib-level members arrive: the
collection's one pcalled event registration helper.** No member is removed and no descriptor field
changes, so a host that calls none of the new three needs a re-vendor and no code change. A host
with a Core degradation stub adds the three to it (see [Degradation](#degradation)).

| | | Since |
|---|---|---|
| `Format(fmt, ...)` on a format string that cannot be satisfied | Emits the format string verbatim, then the stringified arguments, space-joined, instead of raising. | **8** |
| `SafeRegisterEvent(target, event, handler, rejected)` | Registers one event without letting an unknown name raise. Answers `true` or `false`. | **8** |
| `SafeRegisterUnitEvent(frame, event, rejected, unit1[, unit2])` | The same through `RegisterUnitEvent`. | **8** |
| `SafeRegisterEvents(target, events, handler, rejected)` | Walks an array of names through `SafeRegisterEvent`. Answers how many registered. | **8** |

### The pcalled event registration helper

The client **raises** `Attempt to register unknown event "<NAME>"` on a name it does not know, and a
block of bare `RegisterEvent` calls loses every line after the one that raised. One event retired by a
patch takes an addon's whole enable path down with it (`events-frames-taint-§1`, review finding
`AuraMaster-R-05`). These three members are the helper that rule names.

**The name is checked before the target sees it.** An AceEvent target's own answer cannot be
trusted for this. CallbackHandler stores the callback and only then asks the client's frame for the
event, and it asks only for the event's **first** registrant in a registry the whole client shares.
The raise leaves that callback behind, so every later registrant gets a call that does not raise for a
name the client never registered. That covers the same target registering again, a second module and
any other addon. A helper that trusted the target's `pcall` would answer `true`, count the name as
registered and never record it.

**Three rungs, and a refused name never reaches the target on the first two.**

1. **The front gate.** When `C_EventUtils.IsEventValid` exists and answers a boolean, that answer
   decides. `false` rejects the name. Nothing raises, and no AceEvent callback is left behind.
2. **The probe frame.** Otherwise the library asks a private frame of its own, made once on first
   need. The frame registers the name under `pcall` and unregisters it at once. A raw frame asks the
   client on every call, so its answer holds for every registrant. A raise rejects the name.
3. **The target's own pcall.** Past the gate, the call runs as
   `pcall(target.RegisterEvent, target, event, handler)`, and a raise for any other reason (a
   method name the target does not have) rejects the name too. The helper never unregisters on the
   target, because that would drop a live, earlier registration of the same event. Only where
   `CreateFrame` is unavailable (a load path with no UI) does this rung decide alone, and there it
   inherits AceEvent's first-registrant blind spot described above.

**The call goes through `target.RegisterEvent`, whatever that is.** An AceEvent-embedded object, a
Frame (which ignores `handler`) and a `LibKa0s-Bus-1.0` target all work, and a Bus target still
records the registration for its replay after a stand-down, because the Bus tracking wrapper *is*
that member. `SafeRegisterUnitEvent` takes a frame and passes the unit tokens through exactly as
given.

**The library keeps no registration state and prints nothing.** The probe frame holds no
registration between calls. `rejected` is an optional array the **caller**
owns. A refused name is appended once, and a name already in it is not appended again, so a
disable/enable cycle that runs the same block twice leaves the list as it was. The host decides where
the player sees it: the `[Init]` summary, a debug verb, or both. A host that passes no list still gets
the isolation. A `target` that is not a table raises, naming the member: that is a host bug, not an
unknown event.

### Degradation

A host that runs without LibKa0s-Core carries a Core stub, and `Kit.assertSurfaceParity` holds that
stub to this document's member manifest. The stub carries the three members with **one-rung
bodies**: the pcall and the rejected-list append, no front gate. A stub is the path for a missing
library, not a second implementation, and the pcall alone is what keeps one bad name from taking the
block down. It has no probe, so on an AceEvent target it inherits the first-registrant blind spot:
only the name's first registrant is told `false`.

```lua
local function safeRegister(method, target, event, rejected, ...)
  if pcall(method, target, event, ...) then return true end
  if type(rejected) == "table" then
    for i = 1, #rejected do if rejected[i] == event then return false end end
    rejected[#rejected + 1] = event
  end
  return false
end
Core.SafeRegisterEvent = function(t, e, h, r) return safeRegister(t.RegisterEvent, t, e, r, h) end
Core.SafeRegisterUnitEvent = function(f, e, r, ...) return safeRegister(f.RegisterUnitEvent, f, e, r, ...) end
Core.SafeRegisterEvents = function(t, events, h, r)
  local n = 0
  for _, e in ipairs(events) do if safeRegister(t.RegisterEvent, t, e, r, h) then n = n + 1 end end
  return n
end
```

### Why `Format` raised, and what it emits now

`Format` has always run every argument through `SafeToString` before `format()` sees it, so a secret
reaching a `%s` slot renders as `<secret>`. But `SafeToString` answers a **string**, and a string
in a **numeric** slot is exactly what `string.format` rejects: `Format("%d rows", secret)` handed
`"<secret>"` to `%d` and raised `number expected, got string` on the way to the chat frame, which is
the raise the stringifying existed to prevent (review finding `LibKa0s-R-08`).
`LibKa0s-DebugLog-1.0`'s `D.Debug` had already met and fixed the identical failure.

Since minor 8 the format call is `pcall`ed. When it fails, the line still **lands**: the format
string verbatim, a space, then every stringified argument joined by single spaces —
`Format("%d rows", secret)` emits `%d rows <secret>` behind the prefix. That is the fallback `D.Debug`
uses, so a host reading its chat and its debug console sees one shape. Dropping the line would be the
other way to lose the diagnostic, and an unfilled format is more useful to read than nothing.

**A satisfiable format is untouched.** `Format("%d rows", 3)` still prints `3 rows`: Lua 5.1 coerces
a numeric string in a numeric slot, so an ordinary number that went through `SafeToString` formats
exactly as it did before. The fallback also covers a format string that is malformed in its own
right (a stray `%` or too few arguments), which raised before and now prints the same joined line.

## What changed at version 7

**Two new lib-level members, and nothing else moves.** Every other member, value and behavior is
byte-for-byte what version 6 shipped, so a host that does not call the new pair needs a re-vendor
and no code change.

| | | Since |
|---|---|---|
| `ClassColor(unit)` | The class color of a unit, as three numbers, or **`nil`**. `unit` defaults to the player. | **7** |
| `ResolveColor(stored, on, unit)` | Resolve a stored swatch through its *use class color* companion. Four numbers out, always. | **7** |

### The one class-color resolver

Every addon in the collection is growing a *use class color* companion beside every color swatch it
draws (`options-ui-§17`), and each was about to answer the same three questions its own way. Three
implementations already existed and **two of them disagreed about the source**: AbsorbTracker read
`C_ClassColor.GetClassColor`; PanelMaster and MultiMeters read `RAID_CLASS_COLORS`.

`RAID_CLASS_COLORS` wins, and not by coin toss — it is the table every other UI on the player's
screen is already reading, so it is what the unit frames next to ours are showing.

**`nil` is an answer.** An NPC, an out-of-range unit, a token the client rejects, a class the palette
half-knows (an entry with a hex string and no channels) — none of them is a color, and substituting
one invents a hue nobody chose that appears only in the cases nobody tests. Every caller falls
through to the stored swatch instead.

**What is cached, and what is not.** The *player's* own answer is memoized, because a class cannot
change inside a session — and **on success only**, so a class the client has not answered for yet
resolves on the next read rather than being pinned `nil`. **No other unit is ever cached.** A
target's class changes every time the player retargets, and a per-unit cache would need invalidating
on `PLAYER_TARGET_CHANGED` and `PLAYER_FOCUS_CHANGED` to save one table index. `lib.__ResetClassColor()`
forgets the memo; it is a suite seam and a session cannot want it.

`UnitClass` is called inside a `pcall`, because the token is the **caller's**: a unit string the
client rejects raises rather than answering nil, and one bad token must cost this color rather than
the frame being repainted.

### `ResolveColor(stored, on, unit)` — three rules, ratified

All three were already unanimous across the three implementations this replaces, and written down in
none of them:

1. **The configured alpha survives the mode.** No class-color source carries an alpha, so the
   swatch's is always the one used.
2. **An unresolvable class falls through to the stored swatch**, never to a default color.
3. **The swatch is read under both modes**, which is why a color row must never be `disabledIf` its
   companion (`anti-patterns #74`). Setting the color before turning the mode on is the normal order
   of operations, and a disabled control makes it a two-visit job. The panel says it in the swatch's
   tooltip instead.

`stored` goes through `lib.RGBA`, so both persisted shapes — keyed and positional — work here exactly
as they do everywhere else; a host with a codec of its own may decode first, but does not have to.
The defaults are `1, 1, 1, 1`.

**Which unit is passed is the host's call**, and it is the class-color rule's whole content: the unit
the surface **describes**, never the unit whose settings table the value was read from. A per-unit
cast bar or label passes its tracked unit; a player-owned display that merely lives under a
`units.<unit>.` path — an interrupt icon, a ready glow, a mirrored bar — passes `nil`. Because a path
prefix cannot be trusted to say which it is, the schema composers stamp `classColorSource` on both
rows of every pair, and that declaration is what an audit reads.

**Not moved into the library:** AbsorbTracker's darkened per-class *background* palette. That is a
different set of hues, not the class color times a constant, and the two must not be substituted for
each other. A background swatch resolves through the addon's own palette where it has one, and
through `ResolveColor` where it does not.

### Which close control you get

**The argument is a name and not a boolean** because a texture path is absolute from
`Interface\AddOns\` and this library is **vendored**: there is no one path to it, there are as many
as there are consumers, and a copy cannot know which folder it was copied into. Core cannot ask
Media for a path without being told that, and it must not guess — a wrong texture path draws nothing
and raises nothing.

**The × is not a legacy spelling to migrate away from.** It is what a caller that passes no
`addonName` gets and what a host without the Media module gets. Both are the same branch, which is
why there is no separate degraded path to keep working. It is **not** what a host whose copy lacks
the art gets: a host that passes its name but did not declare `close` on its `LibKa0s icons:` line
gets a blank control, because `Media.Icon` answers a path and never checks that the file exists.

Either way the control is **18×18** — every window in the collection lays its title bar out around
that number, and `LibKa0s-DebugLog-1.0` derives two more offsets from it. The art is inset to 12px
inside that slot, because a glyph that reaches its own edges reads far heavier than the title beside
it. Both spellings are gray at rest (`0.7, 0.7, 0.72`) and red under the pointer (`1, 0.3, 0.3`).

The Media lookup happens at **call** time, not at load: Core is the first file in `LibKa0s.xml` and
Media the second, so a load-time lookup would answer nil for the life of the session.

## What this major is

Two seams that have nothing to do with each other except that both are tiny, stateless and wanted by
everything. The **secret-safe seam**: a value WoW protects in combat survives `tostring()` and the
`..` operator and raises only inside `table.concat`, so a detector has to probe the operation that
actually rejects it. The **window chrome seam**: a debug console and a perf panel that each draw
their own lookalike backdrop drift apart one hex digit at a time, so the values are shared rather
than copied. On top of both sits the prefixed chat printer, the one instance-shaped thing here.

Core depends on LibStub and nothing else — no Ace3 — which is what keeps `LibKa0s-Perf-1.0`
adoptable by addons that are not on the Ace substrate even now that Perf requires it.

Everything on the cross-module path is a lib-level function, never a handed-around instance: a
stateless function that exists at minor 1 still exists at minor 10, which makes "a Core from any
vendored copy works with a caller from any other" true by construction.

## Lib-level surface

Read straight off the LibStub table — `LibStub("LibKa0s-Core-1.0").SafeToString(v)`.

| Name | Since | Meaning |
|---|---|---|
| `IsConcatSafe(v)` | 1 | Whether `v` survives the `table.concat` every emitted line ends in. Probes `table.concat` itself, not `..` — `..` silently propagates secretness and reports a secret as safe. |
| `SafeToString(v)` | 1 | Concat-safe stringifier. Ordinary values → `tostring(v)`; an un-concatenable (secret) value → `lib.SECRET`. `nil` and booleans are answered up front, so they are never masked. |
| `SECRET` | 1 | What an un-renderable value renders as (`"<secret>"`). Exported so a host's tests, its docs and this implementation cannot drift apart. |
| `SKIN` | 1 | The one skin every Ka0s window wears. **Values changed at minor 3** and three keys were added — see [The skin table](#the-skin-table). Backdrop fields and every color travel in one table, because taking the backdrop without the colors is exactly the drift this prevents. |
| `ApplySkin(frame[, skin[, owner]])` | 1 (2nd arg: 3; 3rd arg: 13; `skin.skinBands`: **19**) | Wear the skin. Makes the three calls a table cannot describe as well as the backdrop: the inner-border child frame (built once, re-tinted after), the title tint, and (until `R4-SEP`, at this version) the divider tint — each guarded on the skin key AND the frame member, so a window with no divider is fine. Since `R4-SEP` a `frame.divider` is hidden on every call, never tinted: no Ka0s window draws a line under its title. `skin` defaults to `lib.SKIN`; it exists so DebugLog's `skin` override reaches one implementation. A no-op on a frame with no `SetBackdrop`: undecorated is not broken. `owner`, a registered skin owner, hands the window to that owner's facade after the paint (`S.Shell`), so it wears and follows the owner's skin; any other value changes nothing. A host `skin` table with `skinBands = true` and a registered `owner` also draws that owner's window gradient and art inside the host's own edge, live (minor 19). See [What changed at version 21.3](#what-changed-at-this-version-a-host-skin-wears-its-owners-bands-sd-lk-9716-libka0s97). |
| `RGBA(c, dr, dg, db, da)` | 4 | Read a stored color in **either** shape the collection persists — keyed `{ r =, g =, b =, a = }` or positional `{ r, g, b, a }` — and return four **numbers**, never a table. See [Reading a stored color](#reading-a-stored-color). |
| `ClassColor([unit][, standIn])` | **7** (`standIn` since **20**) | `r, g, b` for the unit's class, out of `RAID_CLASS_COLORS`, or **`nil`** where there is no class color to give. `unit` defaults to `"player"`, whose answer is memoized on success; no other unit is cached. See [The one class-color resolver](#the-one-class-color-resolver). |
| `ResolveColor(stored, on[, unit][, standIn])` | **7** (`standIn` since **20**) | `r, g, b, a` for a stored swatch read through its *use class color* companion. The stored alpha always applies; an unresolvable class falls through to the stored rgb. See [`ResolveColor(stored, on, unit)` — three rules, ratified](#resolvecolorstored-on-unit--three-rules-ratified). |
| `SafeRegisterEvent(target, event[, handler[, rejected]])` | **8** | Register one event on an AceEvent-embedded object, a Bus target or a Frame without letting an unknown name raise. Front gate on `C_EventUtils.IsEventValid` when present, otherwise a private probe frame, then `pcall` on the target. `true` when it registered; `false` when refused, with the name appended once to the caller's `rejected` array. See [The pcalled event registration helper](#the-pcalled-event-registration-helper). |
| `SafeRegisterUnitEvent(frame, event, rejected, unit1[, unit2])` | **8** | The same through `frame:RegisterUnitEvent`; the unit tokens pass through as given. |
| `SafeRegisterEvents(target, events[, handler[, rejected]])` | **8** | `SafeRegisterEvent` over each name in the array `events`, one refusal costing only itself. Answers the number that registered. |
| `FollowColor(stored, classOn, unit, fromSkin, skinReader[, token][, standIn])` | **20** | `r, g, b, a, from`: a class color that resolved, else the skin reader's color while `fromSkin` is true, else the stored swatch; `from` is `"class"`, `"skin"` or `"stored"`. See *What changed at version 20.1*. |
| `PixelSize(frame[, n])` | **CorePixel 2** | `n` physical pixels (1 by default) in `frame`'s UI units: the client's PixelUtil factor over the frame's effective scale, or `n` itself where either cannot say. Dot or colon call. `__PixelSize`, internal since 16, is the same function, kept as an alias. See *What changed at version 21.3: a public pixel size*. |
| `PixelStop(root)` | **CorePixel 3** | Record `root` as a pixel stop: every pixel watch whose walk passes through it ends there, inclusive, so nothing above `root` gains a `SetScale` hook. Answers `root`, or nil for a non-frame. Dot or colon call. Register before building under `root`. See *What changed at version 21.3: the pixel watch stops where the host says*. |
| `ICON_CROP` | **CoreIcon 1** | `0.08`: the inset a side every game icon art is drawn with (the owner's R10). Every crop the library draws reads it. See *What changed at version 22.3*. |
| `IsIconArt(v)` | **CoreIcon 1** | Whether `v` names game icon art: a finite numeric file id, or a path under `Interface\Icons\` (either slash, any case). False for a secret value, a Ka0s Media glyph, a raid or world marker, an atlas name and anything else. Dot or colon call. |
| `CropIcon(tex[, z[, coords]])` | **CoreIcon 1** | `tex:SetTexCoord` inset `z` a side (`ICON_CROP` when `z` is not a finite number; kept in 0..0.49). With `coords = { l, r, t, b }` the inset is taken inside that sub-rect, a share of its own size (a class atlas's piece). Does nothing to a value that is not a Texture. Answers whether it set the coords. Dot or colon call. |
| `SetIcon(tex, icon[, z])` | **CoreIcon 1** | `tex:SetTexture(icon)`, then `CropIcon(tex, z)` when `IsIconArt(icon)`, else the coords reset to `0, 1, 0, 1`, so a pooled Texture that drew art draws a glyph whole. Answers whether it cropped. Dot or colon call. |
| `IconFloor(z)` | **CoreIcon 1** | `max(z, ICON_CROP)`, and `ICON_CROP` for a value that is not a finite number: a player's zoom setting floored at the crop for game icon art, applied at draw time (the owner's R11), so a stored 0.07 draws at 0.08 and a stored 0.10 stands. Dot or colon call. |
| `RefreshPixels()` | **CorePixel 3** | Run every pixel-scale listener once, each under `pcall` into `geterrorhandler()`: the re-lay for a scale change above a stop that no hook sees. |
| `__ResetClassColor()` | **7** | Forget the memoized player color. A suite seam — `__`-prefixed, and a live session cannot need it. |
| `MakeResizable(frame[, opts])` | **9** (`canResize`, `onResizeStop`, `gripParent`: **10**; `owner`: **14**; `isLocked`, `grip:Sync()`, `grip:IsLocked()`: **22**) | Make `frame` resizable from a bottom-right grip, bounded (min from `opts` or the current size, max `UIParent`'s size, `widthOnly` pins the height), relayout through `opts.onResize` on mouse-up and on every `OnSizeChanged`, persist through `opts.onResizeStop` once per release, gated by `opts.isLocked` and `opts.canResize` at every mouse-down, hidden while `opts.isLocked` answers truthy, drawn on `opts.gripParent` when given, and the user-placed flag put back so a resize alone never reaches the client's layout cache. Answers the grip (also `frame.resizeGrip`) or `nil`. See [The resize grip](#the-resize-grip). |
| `SyncResizeGrips([owner])` | **22** | Re-read `isLocked` on every grip `MakeResizable` built with it (with `opts.owner == owner`, or all of them when `owner` is nil) and show or hide each. A host calls it from its lock reaction. See *What changed at version 22.3*. |
| `RaiseStaticPopups()` | **12** | Raise every shown Blizzard StaticPopup (`StaticPopup1` … `StaticPopup<STATICPOPUP_NUMDIALOGS>`, 4 when that global is not a number), each `Raise` `pcall`'d, and answer how many were raised. Never shows, hides, re-stratas or sets toplevel on a Blizzard frame; a client without the globals raises nothing. Called from the OnShow of DebugLog's console, Perf's panel and Sim's panel. See [What changed at version 12](#what-changed-at-version-12). |
| `RegisterSettingsOpener(owner, fn)` | **18** | Record `fn` as how `owner`'s settings open (LibKa0s-Launcher-1.0's `New` calls it with the addon's folder name). Answers whether it was recorded. See *What changed at version 18.1*. |
| `HasSettings(owner)` | **18** | Whether `owner` has a registered settings opener. |
| `OpenSettings(owner, ...)` | **18** | Call `owner`'s opener under `pcall`; `true` when it ran clean, `false` with none or after a raise. Every library window's settings mark calls this. |
| `MakeCloseButton(parent, onClick[, addonName])` | 1 (3rd arg: **6**) | The close control a Ka0s window closes with, returned unanchored for the caller to place. From **18** it carries a "Close" tooltip above it (LibKa0s-Tooltip-1.0's `CloseTip(addonName)`, in the owner's `gtip.title`). Returns `nil` where `CreateFrame` is unavailable (headless harness, or a load path with no UI). With `addonName` it draws the collection's own `close` icon; without, the multiplication sign. A registered skin owner's `addonName` also colors it from that owner's skin (`close.rest`, `close.hot`; **13**). See [Which close control you get](#which-close-control-you-get). |
| `MODULES` | 1 | `{ Core = <minor>, CorePixel = <minor>, CoreIcon = <minor> }` — the live minor of every file in this major. The in-game answer to "which version am I actually running?", and the value that picks this document. |
| `lib:New(descriptor)` | 1 | Build a prefixed chat printer for one host. See below. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). Every Core export has a host consumer.
Two left the zero-consumer list at v1.67.0:

- `lib.MakeResizable`: three hosts, BankLedger, LootHistory and MultiMeters, each from its own `core/CoreSetup.lua` (BankLedger#21, LootHistory#33, MultiMeters#58), on the contract settled here (LibKa0s#41).
- `lib.SECRET`: three hosts, AbsorbTracker, KickCD and MultiMeters, each from its own `core/CoreSetup.lua` (AbsorbTracker#33, KickCD#36, MultiMeters#58).

### The skin table

`lib.SKIN` at minor 3. The values are part of the contract: a host that hard-codes a matching
backdrop instead of reading this table is the drift the table exists to prevent.

| Key | Value at minor 3 | Note |
|---|---|---|
| `bgFile` | `Interface\Buttons\WHITE8x8` | unchanged since 1 |
| `edgeFile` | `Interface\Buttons\WHITE8x8` | **changed at 3** — was `Interface\Tooltips\UI-Tooltip-Border` |
| `edgeSize` | `1` | **changed at 3** — was `12` |
| `insets` | `{ left = 1, right = 1, top = 1, bottom = 1 }` | **changed at 3** — was `3` on every side |
| `bg` | `{ 0.06, 0.06, 0.08, 0.92 }` | **changed at 3** — was `{ 0.06, 0.06, 0.07, 0.95 }` |
| `border` | `{ 0, 0, 0, 1 }` | unchanged since 1 |
| `innerBorder` | `{ 0.24, 0.24, 0.27, 0.85 }` | **new at 3** |
| `divider` | `{ 0.24, 0.24, 0.27, 0.85 }` | **new at 3**; not drawn by `ApplySkin` since `R4-SEP` (minor 15), which hides `frame.divider` |
| `title` | `{ 1.0, 0.82, 0.0 }` | **new at 3** |

A host on Core 3 that passes its own `applySkin` to DebugLog is now overriding a default that
already draws the full Ka0s edge — see the DebugLog docs for why that is usually the wrong answer.

## Reading a stored color

`lib.RGBA(c, dr, dg, db, da) -> r, g, b, a`, new at minor 4.

The collection persists colors in **both** shapes, and neither can be retired without migrating
users' SavedVariables — so a reader that handles both is permanent rather than transitional:

| Shape | Written by |
|---|---|
| keyed `{ r =, g =, b =, a = }` | AbsorbTracker, KickCD, `LibKa0s-Slash-1.0`'s color parser |
| positional `{ r, g, b, a }` | the Ka0s options color widget |

The rules, in order:

1. A non-table (`nil` included) yields the four defaults, unchanged.
2. Any of `c.r` / `c.g` / `c.b` present means the **keyed** shape wins for all four channels — so a
   `{ r = 1 }` cannot silently borrow its green from `c[2]`.
3. Otherwise the positional shape.
4. Each channel falls back **independently**, so a three-element color still gets its alpha.

Absence is tested with `== nil`, not `or`. That is what makes a stored `false` survive: `or` would
swallow it and hand back the default. A stored `0` was never at risk: `0` is **truthy** in Lua, so
`(0 or 99)` evaluates to `0` and the `or` chain this replaced already returned it. `false` and `nil`
are the only two values `or` swallows.

The four defaults are **per-channel parameters and are deliberately not defaulted here.** The call
sites across the collection genuinely disagree — `0,0,0,1` for a chat echo, `1,1,1,1` for a swatch,
a per-widget tint elsewhere — and inventing a house default would silently recolor one of them.

Nothing is allocated: four numbers in, four numbers out, which is what makes it safe on a repaint
path.

**Why it is in Core.** This library itself had two disagreeing readers: `LibKa0s-Slash-1.0`'s
`FormatValue` read both shapes, `OptionsWidgets`' `decodeColor` read only the keyed one — so the
library's own CLI could render a color its own widget could not decode. One decoder ends that.

**Neither of those two call sites has adopted it yet, and that is deliberate.** `Slash.lua` and
`Options.lua` declare `NEEDS_CORE = 1`, and [`../../releasing.md`](../../releasing.md) treats
raising that floor as a breaking change to the *vendoring*: every consumer whose `libs/` still holds
an older `Core.lua` would lose the whole major until it is re-vendored. It is the same reason
`enumList` is duplicated verbatim between two majors rather than hoisted. So `lib.RGBA` ships for
hosts now; the library folds its own copies in only alongside a floor raise made for other reasons.

## What changed at version 5

**Comments only. The surface does not move.** Every member, descriptor field, row field, value and
behavior described below is exactly what version 4 shipped, so a host written against version
4 is correct here unmodified and there is nothing to migrate.

`Core.lua`'s comments and docstrings were rewritten to US English — the *-our*, *-ise* and
*-yse* spellings became *-or*, *-ize* and *-yze*. `localization-§5` mandates US English and
anti-pattern #46 names code comments explicitly. **No identifier, no key, no user-visible string
and no Blizzard symbol moves**,
and `tests/test_prose.lua` fails the run on a regression. `lib.SKIN`'s keys and values are
untouched, so nothing redraws.

The bump exists because the file's bytes changed and LibStub decides which vendored copy wins by
comparing minors: a minor that does not move is a minor that does not ship, so a consumer already
carrying version 4 would keep running it and never receive the corrected source. That is why a
comment-only change still bumps — see [`docs/releasing.md`](../../releasing.md) step 2.
## The printer descriptor

Everything a host supplies to `lib:New(descriptor)`.

| Field | Type | Required | Since | Meaning |
|---|---|---|---|---|
| `prefix` | string or function | yes | 1 | The tag, **verbatim** — never synthesized from an abbreviation, because the collection's tags differ in case, color and trailing space. A function is re-read on *every* call, which is what lets a host whose prefix constant lives in a later-loading file pass `function() return NS.PREFIX end` instead of capturing `nil` forever. A prefix that has not resolved yet emits the body alone: an untagged line beats one reading `nil something happened`. |
| `sep` | string | no | 1 | Separates the prefix from the body. Defaults to `" "`; a tag that carries its own trailing space passes `""`. |
| `sink` | function(line) | no | 1 | Where a finished line goes. Defaults to `DEFAULT_CHAT_FRAME:AddMessage`. Injectable because hosts capture chat at exactly this seam in their headless harnesses. |

## The instance surface

Everything `lib:New(descriptor)` returns. Both members are plain functions, not methods — a host
does `local print = NS.Print` at file scope and calls it bare, so neither may need a `self`:

| Name | Since | Meaning |
|---|---|---|
| `Print(...)` | 1 | Space-joined, prefix-tagged, secret-safe. Mirrors `print()`'s shape, so a host's existing naked `print(...)` call sites keep working once `print` is bound to this. |
| `Format(fmt, ...)` | 1 (fallback: **8**) | `format()` over pre-stringified arguments, so a secret reaching a `%s` slot renders as the sentinel instead of raising on its way to the chat frame. A format that still cannot be satisfied (a secret in a `%d` slot) emits the format verbatim and the stringified arguments, space-joined, rather than raising. See [Why `Format` raised, and what it emits now](#why-format-raised-and-what-it-emits-now). |

## Compatibility

The API is **additive-only**: a member or descriptor field may be added in a later minor, never
removed or repurposed, so a host written against minor 1 keeps working unmodified here.

`lib.SKIN` is the one documented exception, and it is a *values* change rather than a shape change —
minor 3 is the only release in this major's history to have moved them. A host that read the table
gets the new look for free; a host that copied the old values keeps the old look and no longer
matches the collection.
