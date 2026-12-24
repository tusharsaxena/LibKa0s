# `LibKa0s-Feed-1.0` — version 6.10.9.3.4.4

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Feed surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Feed-1.0` |
| Files and minors | `Feed.lua` minor **6** · `FeedModel.lua` minor **10** (paired on `Feed.lua`'s minor) · `FeedRow.lua` minor 9 (paired on `Feed.lua`'s minor) · `FeedRowFit.lua` minor 3 (paired on `Feed.lua`'s minor) · `FeedInput.lua` minor **4** (paired on `Feed.lua`'s minor) · `FeedPreview.lua` minor 4 (paired on `Feed.lua`'s minor) |
| Shipped in | v1.142.0 |
| Status | **Current** |
| Supersedes | [version 5.9.9.3.3.4](./version-5.9.9.3.3.4-docs.md) (v1.138.0 – v1.141.0) — the feed drew fully opaque, with no `layout.alpha` |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 20 (`NEEDS_CORE = 20`, for `ClassColor`) |
| Optional at call time | `LibKa0s-Skin-1.0` (through Core's `__SkinFacade`), `LibKa0s-Widgets-1.0` (the drag handle and the strips) and LibSharedMedia-3.0 (a named font, bar or background), each resolved at call time behind a type check, with no floor |
| Confirm in-game | `LibStub("LibKa0s-Feed-1.0").MODULES` → `{ Feed = 6, FeedModel = 10, FeedRow = 9, FeedRowFit = 3, FeedInput = 4, FeedPreview = 4 }` |

## What changed at this version: the feed's opacity (SC-3)

`Feed.lua` 5 -> **6**, `FeedModel.lua` 9 -> **10** and `FeedInput.lua` 3 -> **4**; the other three files do
not move and re-attach on the shell's minor. This is the library's settings coverage item SC-3
(`docs/settings-coverage/2026-12-24/`), ruled **build** by the owner on 2026-12-24 (options-ui-§25 to
options-ui-§28, WowAddonStandards v2.138.0).

- **`layout.alpha`** (FeedModel **10**): the whole feed's opacity, clamped to `ALPHA_MIN` .. `ALPHA_MAX`
  (0.1 .. 1); anything that is no finite number (a secret is asked about first) is `1`, today's draw
  (options-ui-§26). It is in the layout snapshot like `scale`.
- **The container takes it** (Feed **6**): set where the container anchors, so on the build and on every
  `Refresh`, never per tick. The rows' own enter, fade, drop and pulse alphas run inside it, so a held row
  is still at its own full alpha.
- **The edit chrome keeps full opacity** (FeedInput **4**): the drag handle is built with the
  DragHandle's `ignoreParentAlpha`, and each test or sim strip calls `SetIgnoreParentAlpha(true)`
  (presence-checked), so a feed at 10% still shows the handle and the strip a player needs to find and
  place it (frame-layering-§2, as the call-out's handle; PBR-LK-2 of the v1.142.0 review).
- **Lib-level members** (Feed **6**): `ALPHA_MIN`, `ALPHA_MAX` (`members-6.10.9.3.4.4.json`).

Cases: `tests/test_feed_opacity.lua` (new, eight cases: the minors and the range, the default 1, the
clamp, the container fully opaque with no field, the build and `Refresh` reach, the rows untouched,
FeedInput 4, and the handle and both strips ignoring the container's alpha at 10%; six red under
version 5.9.9.3.3.4). `tests/test_feed.lua` pins the shell 6, the model 10 and the input 4. The
allocation suite (`tests/test_feed_alloc.lua`) and `tests/perf.lua` stay inside their ceilings: the read
is on the anchor, not the tick.

**What a consumer owes at its re-vendor:** nothing unless it adopts. A host exposing the row adds an
opacity slider (10 to 100%, `isPercent`, step 0.05, "<Feed> opacity" in options-ui-§33's words) whose
`onChange` calls `Refresh`, passes `alpha` in its `layout` group, adds the default `1` (a new key, no
migration) and a smoke row with a blank Result. A suite pinning `Feed` 5, `FeedModel` 9 or `FeedInput` 3
re-pins 6, 10 and 4. The consumers are Loot History and the Skin Tester's showroom. A host's own preview row
(`PreviewRow`) is a row, not a container, and takes no opacity; the test-mode follow-up is handed to
`/dev-copilot:wow-test-sim-mode-data`.

## What changed at version 5.9.9.3.3.4: the icon crop is 0.08 (`IR-LK-ICON`)

IR-LK-ICON of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the owner's ruling of 2026-12-21 (R10: every game icon cropped 0.08 a side through LibKa0s; R11: a player's zoom floored at 0.08 at draw time), which supersedes the 0.07 of the lead's call 9 in `docs/2026-11-03-SMOKE_ROUND5/`. `FeedModel.lua` 8 -> **9**, `FeedRow.lua` 8 -> **9**; the other four files do not move.

- **FeedModel 9.** `M.ICON_ZOOM`, the `style.iconZoom` default, is Core's `ICON_CROP` (0.08), read at load, where it was 0.07; 0.08 itself under a Core without `CoreIcon.lua`. The clamp is unchanged (0..`ICON_ZOOM_MAX`, 0.3), so a stored value keeps the value it was saved with.
- **FeedRow 9.** The row's crop constant reads `ICON_CROP`, so the icon's first crop and the skin's `S.IconBorder` zoom are 0.08. At draw time an `iconZoom` below the crop is floored to it when the row's icon is game icon art (Core's `IsIconArt`, or a spec that names no icon and keeps the art it drew): the owner's R11, the floor `Core.IconFloor` applies, so a stored 0.07 or 0 draws at 0.08 and a stored 0.10 stands. Other art (a Ka0s glyph) still takes its `iconZoom` as given.

`tests/test_feed_style_43.lua` gains the floor case (game icon art at 0.08 under `iconZoom` 0 and 0.05, a glyph whole) and re-pins the default crop; `tests/test_feed_style.lua`, `tests/test_feed_model.lua` and `tests/test_feed.lua` re-pin 0.08 and the minors.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning the 0.07 crop, `FeedModel` 8 or `FeedRow` 8 re-pins it. A host whose own `iconZoom` default is 0.07 (Loot History's feed) raises it to the crop in its rollout item (`03_SPEC.md` §1.4); stored values need no migration.

## What changed at version 5.8.8.3.3.4: a preview repaint reuses its snapshot (`PL-LK-X3`)

`FeedPreview.lua` moves 3 -> **4**; the shell and the other secondaries are unchanged. No member or
style key is added. Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X3`, the
audit's X-3): the Skin Tester's toast sample repaints its `PreviewRow` on every skin change, and each
`Paint` took a fresh snapshot of the descriptor, which a feed takes only on `Refresh`.

- **`:Paint` reads `layout` and `style` at every call, as before, and takes a new snapshot only when
  what they hold differs from what they held at the last one** (FeedPreview **4**). The compare is
  over the raw fields, a table field (a color) one level further, which is everything the snapshot
  reads; a field added, removed or changed, a color edited in place and a getter's new answer all
  take a new snapshot. A compare that raises (a secret value) takes a new one too. `motion` and
  `maxQueue` are no longer read at all, which they never drew.
- **Measured** (`tests/perf.lua`, `feed.previewRepaint`, a second paint with the look unchanged, the
  skin path loaded): 11,088 bytes at minor 3, 5,776 at minor 4.

Cases: `tests/test_feed_preview.lua` gains two: three paints of one look take one snapshot and each
kind of change takes a new one; a getter is read at every paint and only a new answer re-snapshots.

**What a consumer owes at its re-vendor:** re-pin a suite that pins `MODULES.FeedPreview` 3. Nothing
else: a host that writes its settings and repaints sees them on the next paint, as before.

## What changed at version 5.8.8.3.3.3: no glow corner is lit twice (`LKA-24`), a zero glow sleeps, and the push allocation measured (`LKA-23`)

`FeedRow.lua` moves 7 -> **8**; the shell and the other secondaries are unchanged. No member or
style key is added.

- **The glow's side strips are inset** (FeedRow **8**; `F-010` of the library's 2026-12-08 review,
  `LKA-24` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`). Through FeedRow **7** the
  glow hung its strips as every border does: top and bottom across the full width, left and right
  down the full height, so each corner square sat under two strips. The glow draws in ADD, where the
  second strip doubles the light, so every corner was a bright dot, plainer at version 5.8.7.3.3.3's
  thicker glow. From **8** the left and right strips run from `glowThickness` under the top to
  `glowThickness` over the bottom (`TOPLEFT 0, -size` / `BOTTOMLEFT 0, size`), so the four strips tile
  the ring once. A `Refresh` that changes the thickness re-insets them. The row's own border and the
  icon's edges are alpha-blended and keep their full-length strips.
- **A zero glow is no glow** (FeedRow **8**; `F-009` of the same review, `LKA-23`). A highlighted
  row keeps the clock armed for its breath, every frame while it glows. At `glowIntensity = 0` the
  breath peaks at alpha 0, so the clock ran for a glow that drew nothing; from **8** a zero peak hides
  the holder and needs no tick, so a feed of sticky rows at that setting sleeps. A breathing glow
  still keeps the clock: the breath is per-frame by design, and what it costs per tick is measured
  below.
- **The allocation claims are measured** (`LKA-23`). The header's "a push allocates nothing once the
  pools are warm" was never measured; `tests/test_feed_alloc.lua` now measures it, with the bench's
  own recorders quieted so the count is the library's: 40 warm pushes of new keys, 40 merges into a
  live row, and 100 ticks with one glowing sticky row each allocate nothing (under 0.01 KB in all),
  and a planted allocation in `Push` or in the tick turns each red. The claim stands as written.

**What a consumer owes at its re-vendor:** nothing in code. A host suite that pinned the glow's side
strips at full height, or a shown glow holder at `glowIntensity = 0`, re-pins. Confirm on a live client: a highlighted toast at `glowThickness = 4`
shows no bright corner dots.

## What changed at version 5.8.7.3.3.3: the glow's thickness and intensity (v1.128.0)

Ka0s Loot History wants a thinner, softer glow on its highlighted toasts (its plan
`docs/superpowers/plans/2026-12-07-open-items.md`, task K1). Two files move: `FeedModel.lua` 7 ->
**8** (the snapshot reads the two keys) and `FeedRow.lua` 6 -> **7** (the glow draws them). The shell
and the other secondaries are unchanged. No member is added.

- **`style.glowThickness`** (FeedModel **8**, FeedRow **7**): the glow strips' width in UI units, a
  finite number clamped to `GLOW_THICKNESS_MIN`..`GLOW_THICKNESS_MAX` (1..4) and rounded to a whole
  UI unit; anything else is `GLOW_THICKNESS` (`2`, the old fixed width). The width is not snapped to
  physical pixels, as the countdown bar is (FeedRow **4**): where one UI unit is not a whole number of
  pixels (1440p at scale 1, about 1.875), a strip can draw a pixel wider on one edge than another, as
  the old fixed glow could. Snapping it would move the default glow off today's rendering.
- **`style.glowIntensity`** (FeedModel **8**, FeedRow **7**): the breath's peak alpha, a finite number
  clamped to 0..1; anything else is `GLOW_INTENSITY` (`0.7`). The holder's alpha is
  `p/2 + p/2 * sin(clock * 4)` for a peak `p`: it runs from 0 to `p` around a midline of half the
  peak, so the default draws the old `0.35 + 0.35 * sin(clock * 4)` exactly.
- **Repainted with the rest of the style.** Both are applied in `Restyle`, so a host's `Refresh()`
  re-hangs the strips and re-reads the peak on every live row, and a skin switch keeps them. A
  preview row (`PreviewRow`) draws its glow at the same thickness and at its peak.
- `FeedModel` publishes the defaults and bounds as `__model.GLOW_THICKNESS`, `GLOW_THICKNESS_MIN`,
  `GLOW_THICKNESS_MAX` and `GLOW_INTENSITY`, beside its other style constants; they are internal to
  the major, as those are.

**What a consumer owes at its re-vendor:** nothing. A host that passes neither key draws the old glow.
A host suite pinning `FeedModel 7` or `FeedRow 6` re-pins.

## What changed at version 5.7.6.3.3.3: a feed's own strata (v1.126.0)

Ka0s Loot History's feedback round 4 (its issue #45) needs its toasts drawn over its own HIGH
windows. The owner ruled that an accepted deviation in Loot History from frame-layering-§1 (T5
interactive toast = HIGH), recorded in that addon's deviations register, and **not** a change to the
standard, so the library keeps `STRATA = "HIGH"` as the default and gains an opt-in lever. One file
moves: `Feed.lua` 4 -> **5**; the five secondaries are unchanged and re-attach to the new shell
minor as they always do. No member is added.

- **`d.strata`** (Feed **5**): one of the client's eight strata names, `"BACKGROUND"`, `"LOW"`,
  `"MEDIUM"`, `"HIGH"`, `"DIALOG"`, `"FULLSCREEN"`, `"FULLSCREEN_DIALOG"` or `"TOOLTIP"`, read once by
  `New` and set on the container when it is built. Absent, or anything else (a lower-case name, an
  unknown string, a number, a getter), is `STRATA`. An invalid value **falls back rather than
  raising**, as every optional descriptor field does: `New` raises only for a missing `content`.
  It is a plain value, not a getter, and `Refresh` does not re-read it.
- **What follows it.** The rows and the drag handle are the container's children and inherit its
  strata; the test and sim strips take it from Widgets' HUD docking, which copies the display's
  strata. So all of them move with the container and nothing else is set.
- **It is a deviation lever.** The default is frame-layering's T5 HIGH. A host that passes another
  strata records that as a documented deviation from frame-layering-§1 in its own register; the
  library does not judge which strata a host picks.

**What a consumer owes at its re-vendor:** nothing. A host suite pinning `Feed 4` re-pins.

## What changed at version 4.7.6.3.3.3: a corner count, the icon's look, and the bar's opacity in every color mode (v1.125.0)

Ka0s Loot History's feedback round 3 (its issue #43, items F45, F47 and F48) asked for these, over
v1.124.1's 4.6.5.2.3.2. Four files move: `FeedModel.lua` 6 -> **7**, `FeedRow.lua` 5 -> **6**,
`FeedRowFit.lua` 2 -> **3**, `FeedPreview.lua` 2 -> **3**. Every new key is optional and its default
draws exactly as 4.6.5.2.3.2 did. No member is added.

- **The corner count** (F45). `layout.countEdge` (`false`; FeedModel **7**, FeedRow **6**): the count
  draws at the title line's far text edge, `TOPRIGHT` at `-padding` (the icon's width counted when it
  is on the right), and under `align = "right"` at the near one, `TOPLEFT`, so right alignment mirrors
  it. The prefix and the title then lay out as they do without a count. The count holds the corner:
  it is fitted first, a parted count's pieces against the whole width the prefix leaves, and the
  title, parted or not, fits what the count then takes (its bound when it has one), an unparted title
  bounded to that width when it is wider, so the title is what ellipsizes, never the count
  (FeedRowFit **3**; without `countEdge` the pair fits as before and an unparted title stays
  unbounded). `PreviewRow`'s `Regions` puts a filled count's rect
  at the same corner (FeedPreview **3**). False, or no count, is the old title line.
- **The icon's look** (F47; FeedModel **7**, FeedRow **6**). `style.iconZoom` (`0.07`, clamped to
  0..0.3) is the crop on every side. It is set on the texture before the skin's `S.IconBorder`, and
  handed to it as `opts.zoom`, so a looser zoom loosens even though the skin's zoom only tightens.
  `style.iconAlpha` (`1`, 0..1) is the icon texture's alpha. `style.iconBorderFromSkin` (`true`) keeps
  the skin's `S.IconBorder` edge. Turned off, the library makes no `S.IconBorder` call, hides the
  holder the skin drew its edge on (through Skin's public `painted` record, as the fill's override
  does; a skin switch's replay shows it again until the feed's repaint, which runs on the same
  `OnLooksChanged`), and draws the icon's own edge the way the row's border is drawn:
  `iconBorderStyle` (`"none"` or `"None"` draws nothing; nil or `"Solid"` four flat edges; any other
  name an LSM `border` on the backdrop of the frame over the icon, flat when it does not resolve),
  `iconBorderSize` (`1`) thick, in `spec.iconBorderColor` when the row gives one (the host's quality
  color), else `iconBorderColor` (`{0, 0, 0, 1}`, black like the HUD's). A `spec.tint` draws its 1 px
  edge over the skin's, but not over the own edge, which would hide the own color under it: off the
  skin the own edge is the icon's whole border, and a host that wants the quality color there sends it
  as `spec.iconBorderColor`.
- **The bar's opacity** (F48; FeedModel **7**, FeedRow **6**). `style.barAlpha` (`1`, 0..1) is
  multiplied into the alpha of whichever color the bar draws: the skin's `S.BarFillColor()` under
  `barColorFromSkin`, else `barColor`, with or without the skin's texture. A host that folded its
  opacity into `barColor` stops: under the skin's color that fold never reached the bar.

**What a consumer owes at its re-vendor:** nothing for the old look. To use the new keys, pass them
through its layout and style getters.

## What changed at version 4.6.5.2.3.2: the number readers ask about a secret first (v1.124.1)

Every file moves one minor: `Feed.lua` 3 -> **4**, `FeedModel.lua` 5 -> **6**, `FeedRow.lua` 4 -> **5**, `FeedRowFit.lua` 1 -> **2**, `FeedInput.lua` 2 -> **3**, `FeedPreview.lua` 1 -> **2**. No member, field or default changes.

Each file's private `finite` reader compared `v ~= v` and `v == math.huge` before anything asked whether the value was secret. In the client `type()` of a secret number answers `"number"` and comparing one raises. WidgetsDragPlace minor 1 raised in exactly this way on Aura Master's secret-anchored containers in the owner's v1.124.0 smoke. Each reader now asks `issecretvalue` first, and a secret reads as "not a number". The likeliest secret here is a text width: `FeedRowFit`'s `WidthOf` measures a row's drawn string, and a row showing secret text would hand it a secret width.

`tests/test_secret_first.lua` asserts the order over the source of every payload `finite`, and through FeedRowFit's text-width read under the client's view of a secret. That case is red under FeedRowFit minor 1.

**What a consumer owes at its re-vendor:** nothing.

## What changed at version 3.5.4.1.2.1: the exit, a stand-alone preview row, and a bar on the pixel grid

Ka0s Loot History's feedback round 2 (its items F31, F34, F38 and F39, and the owner's ruling F40 on
the drop) asked for these, over v1.123.0's 2.4.3.2. A host that sets none of the new keys and calls no
new member draws and moves exactly as at 2.4.3.2, save the bar's snap on a client that answers a pixel
grid (the third item), and its `onClose` and free drop are unchanged.

- **The exit** (F31, FeedModel minor 5). Two optional `motion` keys, read through the motion getter
  and normalized in the snapshot like the rest (*`motion` keys*). `exit` is `"none"`, `"fade"` (the
  default, the old behavior), `"left"`, `"right"`, `"up"` or `"down"`; a direction names the side the
  row **leaves toward**, the same word family `enter` uses for the side it comes **from**, so
  `enter = "right", exit = "right"` slides in from the right and back out to the right. A host that
  speaks other words (Loot History's "slide out toward the screen edge") translates them to these.
  `exitTime` is seconds, and defaults to **`fadeTime`**, so an untouched host, or one that only ever
  set `fadeTime`, is byte-identical; `fadeTime` is still read and still the default, and `exitTime`
  wins when both are set. A slide exit moves the row out by its width (left, right) or its height
  (up, down), eased in (`u * u` of the distance at progress `u`), **and** fades its alpha linearly to
  0 over the same time, as most toast frameworks do. `"none"` forces `exitTime` 0: the row is freed
  the moment its hold ends. The exit's phase keeps its old name, `"fade"`, internally. A row leaving
  early (a right-click or `Dismiss`, the shown cap, its content skipping it) takes the same exit over
  the drop's own `DROP_FADE`, from the alpha and, for a slide, the offset it had; `"none"` frees it on
  the next tick; `"fade"` is the old drop exactly. A paused row (the feed frozen under `pin`, or the
  row hovered with `pin` off) holds its exit where it is, as it held its fade. `onClose` (Feed 2) is
  untouched: a row closes once, when its exit **ends**, with the reason its path names, so a slide
  exit closes `"fade"` and a dismissed slide `"dismiss"`, and under `"none"` a capped drop closes
  `"drop"` on the next tick.
- **A stand-alone preview row** (F34, the new `FeedPreview.lua`). `Feed.PreviewRow(parent, d)` draws
  **one** row exactly as a feed draws it, inside a host's own frame (a settings page), through
  FeedRow's own `Paint`, `Place` and `Bar`, with no clock, motion, countdown, pointer or feed state
  (*The preview row*). Its handle's `Regions()` answers every part's rect in the row's coordinates,
  an empty part's included, so a host can lay clickable frames over the parts.
- **A bar on the pixel grid** (F38, F39, FeedRow minor 4; the owner's ruling of 2026-12-01). The owner
  saw some rows' bars drawn thicker than others: a bar 1 UI unit high at a UI scale where that is 1.69
  physical pixels covers one or two pixel rows by where the row happens to sit. `barHeight` stays in
  **UI units**, as at 2.4.3.2, so the default look is unchanged, and each bar is snapped to whole
  physical pixels so every bar of one height draws the same thickness wherever its row sits: the drawn
  height is `max(1, round(barHeight × pixels per UI unit))` physical pixels, converted back to UI
  units for `SetHeight` (pixels per UI unit is the row's effective scale over PixelUtil's factor). The
  border inset the bar and its track are anchored at is snapped to the nearest whole pixel; the bar's
  width counts the snapped inset. Where PixelUtil's factor or the row's effective scale is unreadable
  (an older client, the headless suites), the bar draws in UI units, unsnapped, as before. So at 2.8
  pixels per unit a `barHeight` of 2 draws `round(5.6)` = 6 pixels (6 / 2.8 units); at 0.7 a
  `barHeight` of 1 draws `max(1, round(0.7))` = 1 pixel; and at 1.6875 a `barHeight` of 1 draws 2
  pixels, which the ruling accepts: a height of 1 may draw 2 px on a high-DPI screen. The snap is
  taken on every paint, so a `Refresh` (or a skin switch) after a UI-scale change re-snaps it.
- **The drop, reconciled** (F40, the owner's ruling; FeedModel minor 5). Both drop rules hold: 1.2.1.2's
  re-slot (`PlaceFromRect`, the nearest of the nine slots, and `onMoved(x, y, slot)` naming it) and
  2.4.3.2's free drop (`NudgeFromRect` clamped only to the screen's span, never to `NUDGE_MAX`; the
  snapshot keeping a nudge up to `NUDGE_LIMIT`). A drop re-slots to the nearest slot and lands exactly
  where it was released on any screen width, the 32:9 residual LibKa0s#120 named included. No code
  moved for it; the two compose as 2.4.3.2 shipped them, and the suites pin that over four ultrawide
  screens (*Placement*).

To fit FeedRow's growth under `layout-§1`'s band, its parts-and-fit block moved, unchanged, to the new
`FeedRowFit.lua` (`lib.__fit`, internal), and `Feed.lua` moved to minor 3 for its header's file list
only. `FeedInput.lua` did not change. This release's work was cut on v1.122.0 as keys 2.4.4.1.2.1 and
2.4.5.1.2.1 and rebased onto v1.123.0 before it shipped; both cuts are superseded before v1.124.0, and
their Feed 2 and FeedModel 4 are not the minors v1.123.0 shipped under those numbers.

## What changed at 2.4.3.2: a drop is never clamped to `NUDGE_MAX`

LibKa0s#120 (`LK-120`, the owner's ruling Q7: free drop, saved where released, clamped only to the
screen). The root cause of Ka0s Loot History's drops snapping back was a nudge clamped at
`NUDGE_MAX`; FeedModel minor 2's nearest slot fixed it on a 1920-wide screen, but on a UIParent wider
than about 2440 units (a 32:9 display at a low UI scale) a drop midway between two slot columns is
still more than 600 from both, and both the drag stop and the snapshot clamped it. `FeedModel.lua`
moves 3 -> **4**; `Feed.lua` (at 2 in v1.123.0) publishes one constant:

- **`NudgeFromRect`** clamps only to the screen's own span: the nudge across to `±W`, up to `±H`
  (Since FeedModel **4**; through 3 to `±NUDGE_MAX`).
- **The snapshot** keeps `layout.x` and `layout.y` up to `±NUDGE_LIMIT` (Since FeedModel **4**;
  through 3 `±NUDGE_MAX`), so a drop the host saved is read back unchanged.
- **`NUDGE_LIMIT`** = `16384` UIParent units (Since Feed **2**, v1.123.0): the most a stored
  nudge holds, either way. **`NUDGE_MAX`** stays `600`, now only the range of a host's nudge sliders.

A feed at `BOTTOMRIGHT` on a 4267 x 1200 UIParent dragged 2600 units left now saves the nudge
(-646, 0) from `BOTTOM` and redraws on the rect it was dropped on, after the host's `Refresh` too;
through FeedModel 3 it saved -600 and redrew 46 units off. Nothing is owed: a host whose sliders
range over `NUDGE_MAX` keeps them; a saved value past the slider range is the drop's and is kept.

## What changed at 2.3.3.2: a row tells the host when it closes

LibKa0s#118 (`LK-118`). Ka0s Loot History's toast hover tooltip (its item D36) had to infer a row's
end from `onLeave` and its own unhover path; a row that faded out unhovered, or was dropped by the
shown cap, told the host nothing. `Feed.lua` minor 2 adds one optional descriptor field:

- **`d.onClose(row, reason, payload, key)`**, under `pcall` like every other host callback, fired
  **exactly once** for every row that was shown, as the row is freed: after the `onLeave` a hovered
  row is owed and before the row frame is reset and handed back to the pool, so `row` is still the
  frame `onEnter` was given and still shown. `reason` names the path that freed it:

  | `reason` | When |
  |---|---|
  | `"fade"` | its life ran out: the fade after the hold ended |
  | `"drop"` | the end of the drop fade (`DROP_FADE`) of a row the shown cap pushed out (a `Push`, a `Preview`, a `Refresh` that lowered `shown`) or whose content now skips it (`Update`, `Repaint`, `RepaintAll`, a merge, the settle re-read) |
  | `"dismiss"` | the end of the drop fade of a row taken by `Dismiss(key)` or the right-click (`motion.rightDismiss`) |
  | `"clear"` | `Clear()` (live and dropping rows alike, whatever began their drop) or `ClearPreview()` |

  A dropped or dismissed row closes when its fade **ends**, not when it begins, because the frame is
  still on screen until then. A payload that never showed closes nothing: one whose `content`
  skipped it on present, and one freed off the waiting list (past `maxQueue`, by `Dismiss`, by the
  drain or by `Clear`) never had a row. A raise reaches `geterrorhandler()` and the row is still
  released. Call no member of the same feed from inside `onClose`: it runs inside the tick's loop
  and inside `Clear`, as `onLeave` does; defer such a call to the next frame.

`FeedModel.lua`, `FeedRow.lua` and `FeedInput.lua` did not change; the three re-attach to the new
shell minor as the pairing rule says (*Vendoring*).

## What changed at 1.3.3.2: a part's own text style, and parts that fit their line

Ka0s Loot History's feedback round (its item F17) asked for two things of the row's text, both
optional spec fields that FeedRow minor 3 draws (*The payload and the row spec*); a host that sets
none draws exactly what 1.3.2.2 drew.

- **A style per part.** `titleStyle`, `countStyle`, `prefixStyle`, `badgeStyle`, `subStyle`, and on
  each line table `leftStyle` and `rightStyle`, each `{ size, font, outline, shadow }` with every
  field optional. `size` is points, clamped to 8..24 and scaled by `S.HudFontSize` the way
  `fontSize2` is; `font` is an LSM `font` name or a path; `outline` is `"NONE"`, `"OUTLINE"` or
  `"THICKOUTLINE"`; `shadow` is a boolean, drawn under every skin. A field of another type or value
  is no field, and a part with no style, or a style with no valid field, draws in the row's look.
  The styled look goes through the same `S.HudFont` as every other string, which keeps **one font
  object per resolved look** (face, size, flags, shadow) for the session: two parts styled alike
  share one, a repaint makes none, and no string gets a `SetFont` of its own. A part without a style
  wears the row's object, the same one it wore at 1.3.2.2. The spec is wiped before every `content`
  call, so a part whose style is gone on the next paint goes back to the row's object. A styled size
  is a measured size: the title line is as tall as its largest string, each secondary line as its
  largest part, and the sub as its own, so the row grows and the lines under it step down. The plain
  look draws no part style (it draws none of the style's font overrides either).
- **Parts that drop from the end.** `titleParts`, `countParts`, `subParts`, and on each line table
  `leftParts` and `rightParts`: an array of strings, joined with `titleSep` (and so on; a string,
  `" "` when absent) in place of the string, which the paint writes back into the spec as the full
  join. `Place` fits the join to the width its line leaves it, dropping pieces from the **end** until
  the text fits. That width is the row's inner width (less the icon and the padding), less the prefix
  and its 3 px gap on the title line, less the line's other string and its 4 px gap: the count after
  the title, a line's right part after its left. Where both strings on a line carry parts, the second
  (the count, the right part) is fitted first against what the first one's first piece takes, then
  the first against what the second took. The **first piece is never dropped**; a first piece still
  too wide is bounded to that width, so the client truncates it with its own ellipsis, and the bound
  is let go on the next paint that fits. Widths are the string's `GetUnboundedStringWidth`
  (`GetStringWidth` where it has none), read after the font is set; a width that is not above 0 is
  unmeasurable, and then every piece shows. A string given no parts is laid out exactly as at
  1.3.2.2 and is never bounded.

`Feed.lua`, `FeedModel.lua` and `FeedInput.lua` did not change. The row height still comes from the
model's `RowHeight`; what styled lines add past `fontSize2` rides on its title term, so the
`rowHeight` floor applies to the whole.

## What changed at 1.3.2.2: the countdown bar's look is the host's

Ka0s Loot History's feedback round (its item F25) asked for the countdown bar to be more than a
2 px line draining along the row's foot. Six optional `style` keys shape it, each read through the
style getter like `barColor` and `barTexture`, normalized in the snapshot (FeedModel minor 3), and
each defaulting to the old look, so a host that passes none drew exactly what 1.2.1.2 drew
(*Style over the skin*, the *Countdown bar* rows):

- `barHeight`, px, clamped to 1..12, default `2`; a value that is not a finite number is the default.
- `barPosition`, `"bottom"` (the row's foot, the default) or `"top"` (its top inner edge).
- `barFrom`, `"left"` (the default) or `"right"`: the edge the bar is anchored at, inset by the border.
- `barDirection`, `"drain"` (the default: it shrinks as the hold runs out) or `"fill"` (it grows from
  empty to full over the hold, drawn at `1 - frac` of the width).
- `barTrack`, bool, default `false`: a flat track behind the bar across the whole inner width, at its
  height and edge, made on first use. It shows while the countdown runs, whichever the direction, and
  hides with the bar when the fade starts.
- `barTrackColor`, a color, default `{0, 0, 0, 0.5}`, with its companion `barTrackColorFromSkin`
  (default `true`): from skin, the skin's `bar.bg` token, the token every skin already carries for a
  bar's background; else `barTrackColor`.

FeedRow minor 2 draws them. The bar's anchor moved from `Place` into `Restyle`, which also drops the
bar's width cache, so a `Refresh` that changes only the direction, the side, the edge or the height
re-anchors and re-sizes every live row's bar on the next tick, at the same point of its hold. The
row reserves no space for the bar, as before: moving it top or bottom, or making it taller, never
moves the row's height or its text. The caller's `frac` is still the time left; the direction is
applied inside the row.

## What changed at 1.2.1.2: a drop lands where it is dropped

Ka0s Loot History's feedback round (its items F10 and F11) found two things wrong with the drag.

- **A drop far from the slot snapped back** (F10). At 1.1.1.1 a drag stop turned the container's
  rect into a nudge from the feed's *current* slot, clamped to `±NUDGE_MAX` (600). A feed at
  `BOTTOMRIGHT` dropped at the screen's left (rect 100, 300, 420, 348 on a 1920 x 1080 UIParent)
  came out as the nudge (-600, 280) and redrew with its right edge at 1300, not at 420. Now the drop
  picks, of the nine `SLOTS`, the slot whose anchor point (the screen point plus its `SLOT_INSET`)
  is nearest the rect's grow origin for that slot, a tie going to the first in `SLOTS` order, and
  the nudge is measured from that slot (FeedModel minor 2's `PlaceFromRect`, internal). That drop now
  lands at `LEFT` with the nudge (80, -240), and the feed redraws on the rect it was dropped on.
  `onMoved` takes the slot as a **third argument**, always passed, so the host saves the slot with
  the nudge; a host that reads two arguments still runs, but its next `Refresh` reads back its own
  slot with a nudge measured from another one, so a host saves all three (*Moving to 1.2.1.2* in the
  previous document).
- **The drag handle sat over the newest row** (F11). It docks on the edge the stack grows *away*
  from: under the stack growing up, over it growing down (1.1.1.1 had it the other way round, on the
  far edge). It is as wide as the toasts, `layout.width`, through the handle's own `ApplyWidth`
  with that floor, re-applied when a `Refresh` changes the width. The new optional
  `d.onAnchorClick(button)` answers the handle's right-click (`"RightButton"`) and its settings
  mark's left click (`"LeftButton"`), under `pcall` like the other host callbacks; without it those
  clicks are the handle's own, as at 1.1.1.1. The strips are unchanged: on the container's top edge
  with the handle as `clear`, so they still never overlap it, whichever way the stack grows.

At 1.2.1.2 `Feed.lua` and `FeedRow.lua` did not change, so their minors stayed at 1; the two
secondaries that did are paired on the shell's minor as before.

## Where the major came from (1.1.1.1)

Ka0s Loot History #38 asks for toast feeds: up to ten short-lived rows on screen at once, the newest
at the anchor, merged in place on a repeat, frozen under the pointer. `LibKa0s-Toast-1.0` is the
other shape (the oldest toast at the saved point, one timer per toast), and a feed mode there would be
a behavior flag that turns its members around, so the feed is a major of its own in four files:
`Feed.lua` (the shell), `FeedModel.lua` (the pure model), `FeedRow.lua` (the rows) and
`FeedInput.lua` (the pointer, the drag and the strip). The design planned three; it named the
fourth as the peel to make if `Feed.lua` passed 900 lines, and with the input written into it the
shell was 954, so the input left on that seam before the release, which is why the version key has
four parts. The design is `docs/superpowers/specs/2026-11-27-libka0s-feed-design.md`.

## Why this exists: the promotion record

`library-stack-§7` bar 1 asks for two consumers before a component is promoted into the library, as a
SHOULD; a promotion the owner rules a suite-wide component is conformant and takes no deviation row.
This one is that ruling:

| | |
|---|---|
| Ruled by | Tushar Saxena (owner) |
| Date | 2026-11-27 |
| Where | Ka0s Loot History plan `docs/superpowers/plans/2026-11-27-tooltip-toasts-farm.md`, decision D24 (ruling X1 of the #38 design): extend LibKa0s upstream, as a Toast minor 5 or a new major, whichever the M3.0 design shows fits the library's conventions; that design chose the new major |
| Ships with | Ka0s Loot History #38 |
| Second consumer | none named yet |

Bar 2 holds because there is one presentation argument (`d.content`) and one optional reducer
(`d.merge`); every other field is a value or a getter carrying a player's setting (where, how big,
how it moves, how it looks), never a switch that says which consumer is calling, and overflow has no
option: a full feed drops its oldest row. The two fields closest to the line, `motion.pin` and
`motion.rightDismiss`, are player toggles: hover always pauses, and `pin` only widens the pause from
the hovered row to the whole feed.

## The lib-level surface

| Member | What it is | Since |
|---|---|---|
| `New(d)` | A new feed instance. Raises naming `d.content` when `d` is not a table or `d.content` is not a function | **1** |
| `PreviewRow(parent, d)` | One feed row drawn outside any feed, under `parent`; answers a handle (*The preview row*). Raises naming the parent when `parent` is not a table | FeedPreview **1** |
| `STRATA` | `"HIGH"`, frame-layering's T5 interactive toast tier: the container's strata unless `d.strata` names another | **1** |
| `SLOTS` | `{ "TOPLEFT", "TOP", "TOPRIGHT", "LEFT", "CENTER", "RIGHT", "BOTTOMLEFT", "BOTTOM", "BOTTOMRIGHT" }`, the anchor slots. Never mutate it | **1** |
| `MAX_QUEUE` | `10` payloads waiting while frozen or held | **1** |
| `SHOWN`, `SHOWN_MAX` | `5` and `10` rows on screen at once: the default and the most | **1** |
| `ALPHA_MIN`, `ALPHA_MAX` | `0.1` and `1`: `layout.alpha`'s range | **6** |
| `WIDTH`, `ROW_HEIGHT`, `ICON_SIZE`, `PADDING`, `GAP` | `320`, `48`, `36`, `6`, `5` px | **1** |
| `SLOT_INSET` | `20` px a slot keeps from the screen edge | **1** |
| `NUDGE_MAX` | `600` UIParent units a host's nudge sliders range over, either way (through 1.3.3.2 also the clamp on every nudge) | **1** |
| `NUDGE_LIMIT` | `16384` UIParent units a stored nudge (a drop's) may hold, either way | **2** |
| `ENTER_TIME`, `HOLD`, `FADE_TIME` | `0.25`, `5`, `1` s | **1** |
| `MERGE_WINDOW` | `3` s a key stays open to a merge after its last push | **1** |
| `PULSE_TIME`, `SLIDE_TIME`, `DROP_FADE` | `0.6`, `0.15`, `0.2` s | **1** |
| `MAX_DT` | `0.1` s, the most one tick advances | **1** |

`lib.__methods`, `lib.__model`, `lib.__row`, `lib.__fit`, `lib.__input` and `lib.__shell` are this
major's internals (the method table every `New` copies, the pure half, the rows, the rows' parts and
fit, the input, and the shell's own steps the input calls back into), for its paired files and its
suites only. They are not
contract, and the member manifest leaves them out.

## The contract

### The constructor

```lua
local Feed = LibStub("LibKa0s-Feed-1.0", true)
local feed = Feed:New(d)   -- one feed instance; raises when d.content is not a function
```

One `New` per on-screen feed (Loot History makes three). Nothing is built until the first `Push`,
`Preview` or `SetLocked(false)`. `New` copies the shell's method table into the instance; the shell
reaches its model, row and input halves through `lib.__model`, `lib.__row` and `lib.__input` at call
time, so a newer secondary reaches an existing feed on its next call.

### The descriptor `d`

"Value or getter" means the field may be a plain value or a function of no arguments that answers
one. Getters are read **only** on the first build and on `Refresh()`, once each into a cached
snapshot; the clock never calls a getter. A getter that raises answers nothing, and a field that
answers nothing usable falls back to the published default.

| Field | Type | Default | Meaning | Since |
|---|---|---|---|---|
| `content` | **function, required** | — | `content(spec, payload, key)` fills the reused row spec (below). Answers `false` to skip the payload (a `Push` of it answers `false`). Runs under `pcall`; an error goes to `geterrorhandler()` and the payload is skipped. Called on present, merge, `Update`, `Repaint`, `RepaintAll`, a skin switch and the settle re-read, **never** from the clock's per-frame path | **1** |
| `merge` | function or nil | nil | `merge(old, new, key)` answers the merged payload, under `pcall`. nil, a reducer answering nil, or one that raises (its error to `geterrorhandler()`) keeps the newer payload. Called only on a merge | **1** |
| `owner` | string or nil | nil | The skin owner (the addon's folder name). The rows, the drag handle and the strips follow that owner's skin. nil, or an unregistered owner, draws the plain look | **1** |
| `name` | string or nil | nil | Global name of the container; rows are unnamed | **1** |
| `strata` | string or nil | nil (`STRATA`) | The container's strata, one of the client's eight names; anything else is `STRATA`, never an error. Read once by `New`, a plain value, not a getter. A host passing it documents a frame-layering-§1 deviation (*Frame layering*) | Feed **5** |
| `layout` | table, or a getter answering one | see below | Placement and size | **1** |
| `motion` | table, or a getter answering one | see below | Enter, hold, exit, merge window, pulse, bar, slide, pin, settle | **1** |
| `style` | table, or a getter answering one | see *Style over the skin* | The style overrides over the owner's skin | **1** |
| `maxQueue` | number, or a getter | `MAX_QUEUE` (10) | Payloads waiting while frozen or held; the oldest is dropped past it. Floored; under 1 takes the default | **1** |
| `onEnter` | function or nil | nil | `onEnter(row, payload, key)` on pointer enter, under `pcall`. For the host's tooltip | **1** |
| `onLeave` | function or nil | nil | `onLeave(row, payload, key)`, under `pcall`. Called exactly once for every `onEnter`, a row dropped or freed while hovered included | **1** |
| `onClose` | function or nil | nil | `onClose(row, reason, payload, key)`, under `pcall`, exactly once for every shown row as it is freed (after its `onLeave`, before the frame is reset); `reason` is `"fade"`, `"drop"`, `"dismiss"` or `"clear"` (*What changed at 2.3.3.2*). For releasing per-row state | Feed **2** |
| `onClick` | function or nil | nil | `onClick(payload, button, key)` on mouse up, under `pcall`. Not called for a right-click while `rightDismiss` is on, nor for the left button while unlocked. The host reads modifiers itself | **1** |
| `onMoved` | function or nil | nil | `onMoved(x, y, slot)` after a drag: the slot nearest the drop and the nudge from it in UIParent units, already clamped, under `pcall`. The host writes all three through its write seam; the library has already re-anchored. `slot` is always passed | **1**; `slot` FeedInput **2** |
| `onAnchorClick` | function or nil | nil | `onAnchorClick(button)` on the drag handle's right-click (`"RightButton"`) and its settings mark's left click (`"LeftButton"`), under `pcall`. Without it those clicks are the handle's own (its settings mark opens the owner's registered settings) | FeedInput **2** |
| `strings` | table or nil | nil | `{ HANDLE = "...", HANDLE_TIP = "..." }`, the drag handle's label and its tooltip's body (titled with the label), read raw. Every string the library draws comes from the host | **1** |
| `debug` | function or nil | nil | `debug(tag, fmt, ...)` sink, under `pcall`, tag `"Feed"` | **1** |

The three grouped tables are read with `rawget`, and an unknown key is ignored, so a later minor adds
keys additively.

#### `layout` keys

| Key | Values | Default | Since |
|---|---|---|---|
| `slot` | one of `SLOTS` | `"BOTTOMRIGHT"` | **1** |
| `x`, `y` | nudge in UIParent units, clamped to `±NUDGE_LIMIT` (to `±NUDGE_MAX` through FeedModel 3) | `0`, `0` | **1** |
| `grow` | `"UP"` or `"DOWN"` | `"UP"` | **1** |
| `shown` | rows on screen at once, floored and clamped to 1..`SHOWN_MAX` | `SHOWN` (5) | **1** |
| `width` | px, the container's and every row's | `WIDTH` (320) | **1** |
| `rowHeight` | the least a row is high, px | `ROW_HEIGHT` (48) | **1** |
| `iconSize` | px, clamped to the row's inner height (`rowHeight - 2 * padding`) | `ICON_SIZE` (36) | **1** |
| `padding` | px inside a row | `PADDING` (6) | **1** |
| `gap` | px between rows | `GAP` (5) | **1** |
| `align` | `"left"` or `"right"`: text justification; `"right"` also swaps each secondary line's left and right parts | `"left"` | **1** |
| `iconSide` | `"left"` or `"right"` | `"left"` | **1** |
| `countEdge` | bool: the count at the title line's far text edge (the near one under `align = "right"`), the title fitted before it; `false` draws it after the title | `false` | FeedModel **7**, FeedRow **6** |
| `scale` | the container's scale | `1` | **1** |
| `alpha` | the whole feed's opacity, set on the container as it anchors (the build and every `Refresh`), clamped to `ALPHA_MIN`..`ALPHA_MAX`; the rows' own alphas run inside it | `1` | Feed **6**, FeedModel **10** |

#### `motion` keys

| Key | Values | Default | Since |
|---|---|---|---|
| `enter` | `"none"`, `"fade"`, `"left"`, `"right"`, `"up"`, `"down"` (a slide from that side) | `"fade"` | **1** |
| `enterTime` | s; `"none"` forces 0 | `ENTER_TIME` (0.25) | **1** |
| `hold` | s at full alpha | `HOLD` (5) | **1** |
| `fadeTime` | s; 0 vanishes. The exit's time when `exitTime` is not set | `FADE_TIME` (1) | **1** |
| `exit` | `"none"`, `"fade"`, `"left"`, `"right"`, `"up"`, `"down"`: how a row leaves at the end of its hold, and when it leaves early. A direction is the side it leaves **toward** (the mirror of `enter`, which names the side it comes from): a slide out by the row's width or height, eased in, while its alpha falls to 0. `"none"` ends it at once | `"fade"` | FeedModel **5** |
| `exitTime` | s; `"none"` forces 0. The exit's length at the end of the hold; an early leave takes `DROP_FADE` | `fadeTime` | FeedModel **5** |
| `mergeWindow` | s; 0 never merges | `MERGE_WINDOW` (3) | **1** |
| `pulse` | bool: a merge pulses the border and the count | `true` | **1** |
| `timerBar` | bool: the countdown bar, on the edge and in the shape the style's *Countdown bar* keys give it (the row's foot by default) | `false` | **1** |
| `smooth` | bool: rows slide to a new Y at a constant speed that covers the distance in `SLIDE_TIME`; off snaps | `true` | **1** |
| `pin` | bool: hover freezes the **whole** feed (true) or pauses only the hovered row (false) | `true` | **1** |
| `rightDismiss` | bool: a right-click dismisses the row | `true` | **1** |
| `settle` | s; 0 is off. One extra `content` call at `paintedAt + settle`, for state that lags its own event (client-quirks-§3) | `0` | **1** |

### The payload and the row spec

The library stores the host's `payload` untouched (it never reads into it) and hands it back to
`content`, `merge`, the callbacks and `Get`. `content` fills a **reused flat spec**: one spec table
per pooled row, wiped before each call (its three `lines` tables kept and wiped too), so a push or a
merge allocates nothing once the pools are warm (measured from version 5.8.8.3.3.3 by
`tests/test_feed_alloc.lua`).

| Spec field | Type | Drawn as | Since |
|---|---|---|---|
| `icon` | texture path or file id | the row's icon, cropped at `style.iconZoom` (0.08, Core's `ICON_CROP`; game icon art never looser, FeedRow 9) | **1** |
| `tint` | `{ r, g, b[, a] }` | the payload's meaning color (quality, for example): the icon's edge, and the row border when `style.borderTint` is on | **1** |
| `iconBorderColor` | `{ r, g, b[, a] }` | the icon's own edge color while `style.iconBorderFromSkin` is off, over `style.iconBorderColor` (a quality color, for example) | FeedRow **6** |
| `badge` | string | small text over the icon's top-left corner (an item level) | **1** |
| `title`, `titleColor` | string, color | the first line | **1** |
| `count`, `countColor` | string, color | a chip after the title (`"x3"`); while the row pulses it is drawn in the glow color unless `countColor` is set | **1** |
| `prefix`, `prefixColor` | string, color | dim text before the title | **1** |
| `lines[1..3]` | `{ left, leftColor, right, rightColor }` | up to three secondary lines | **1** |
| `sub`, `subColor` | string, color | a last small line | **1** |
| `highlight` | bool, or a color | the ADD-blend glow edge, breathing on the clock; `true` takes the glow color | **1** |
| `titleStyle`, `countStyle`, `prefixStyle`, `badgeStyle`, `subStyle`; a line's `leftStyle`, `rightStyle` | `{ size, font, outline, shadow }`, each optional | that part's own look over the row's: `size` in points (8..24, scaled as `fontSize2` is), `font` (an LSM name or a path), `outline` (`"NONE"`, `"OUTLINE"`, `"THICKOUTLINE"`), `shadow` (bool); one cached font object per resolved look; the skinned look only | FeedRow **3** |
| `titleParts` / `titleSep`, `countParts` / `countSep`, `subParts` / `subSep`; a line's `leftParts` / `leftSep`, `rightParts` / `rightSep` | array of strings, string (`" "`) | the string joined from its pieces, the pieces dropped from the end until it fits the width its line leaves it; the first piece kept, bounded to ellipsize; every piece where the width is unmeasurable | FeedRow **3** |

Strings arrive finished: inline icon markup and colored coin text are the host's. A color left nil
takes the style's text color. The spec has no kind, quality rule, price or source; those stay in the
host. A row is never under `rowHeight`, and grows by `fontSize2 + 2` for each filled secondary line
(`sub` included) past the padding and the title's `fontSize + 2`; a styled part counts its own size
instead, the title line at its largest string and a secondary line at its larger part.

### Instance members

Every member raises when called on anything but an instance from `Feed:New`.

| Member | Answers | Contract | Since |
|---|---|---|---|
| `Push(key, payload, opts)` | `"new"`, `"merged"`, `"queued"` or `false` | `key` may be nil (never merges). `opts.sticky` gives the row no countdown. A live (not dropping) or waiting entry under `key` whose last push is within `mergeWindow` takes a merge (below) and answers `"merged"`, or `false` when the merged payload's content skips it (its row drops). Else, while frozen or held, the payload waits (`"queued"`). Else it presents at the anchor (`"new"`), the oldest row past `shown` dropping. `false` when `content` answered false or raised. The host plays its own sound on `"new"` | **1** |
| `Get(key)` | payload or nil | The live or waiting payload under `key` (a dropping row's is gone) | **1** |
| `Update(key, payload)` | bool | Replace the payload and repaint in place: no hold restart, no pulse, no move. A row whose content now skips it drops. A waiting entry takes the payload only | **1** |
| `Repaint(key)` | bool | Re-run `content` for the row on screen under `key`; false when there is none | **1** |
| `RepaintAll()` | — | Re-run `content` and the style paint for every live row (a dropping row is restyled only). Also run by the library on the owner's `OnLooksChanged` | **1** |
| `Dismiss(key)` | bool | Start that row's drop, by the exit over `DROP_FADE` (FeedModel **5**; the fade before), at whose end it closes with `"dismiss"`; a waiting payload under `key` is let go at once | **1** |
| `Clear()` | — | The stand-down: every row released and hidden, entries freed, the waiting list emptied, the clock disarmed, hover and freeze cleared, the strip forgotten and hidden, the handle hidden, locked again. Each shown row, live or dropping, closes with `"clear"`. The pools are kept and the instance is reusable | **1** |
| `Hold()` / `Release()` | — | While held, new payloads wait (merging there). Live rows keep running. `Release` drains. The host's "show in combat: off" calls these; the library carries no combat flag | **1** |
| `Refresh()` | — | Re-read every getter, re-snapshot `layout`, `motion` and `style`, re-anchor, apply the shown cap, re-lay out and repaint. After a profile switch or a settings write. Nothing before the first build | **1** |
| `Preview(list)` | number | `list` is `{ { key, payload }, ... }`; each presents sticky and marked a preview row through the same present and paint path (preview-mode's same-render-path rule). Neither a hold nor a freeze queues them, and they take no merge and no `Get`. Replaces the previous preview rows. Answers how many show | **1** |
| `ClearPreview()` | — | Frees only the preview rows, at once (no drop fade), each closing with `"clear"` | **1** |
| `SetLocked(locked)` | bool (now locked) | `false` makes the container movable and docks a `LibKa0s-Widgets-1.0` `DragHandle` on the stack's far edge with `d.strings.HANDLE`. Refused (answers true) in combat and without Widgets. `true` hides the handle; a lock during a drag ends the move and saves it through `onMoved` | **1** |
| `IsLocked()` | bool | | **1** |
| `SetClickThrough(on)` | — | `EnableMouse(not on)` on every row, and on every row acquired while on. Turning it on **also** ends every hover (each with its `onLeave`) and the freeze, and drains the waiting list, because the client fires no `OnLeave` when the mouse is disabled | **1** |
| `SetStrip(kind, text)` | — | `kind` `"test"` or `"sim"` shows a `W.TestStrip` with the host's `text`, placed by the library's own HUD docking (`dock = "hud"`, preview-mode's *Where the strip sits*): on the container's top edge, flipped under it only while the top edge would leave the screen, stacked beyond the drag handle while that shows. Any other `kind` hides it. Called before the build, it applies when the feed builds | **1** |
| `Visible()` | array of keys | Newest first; `false` for a key-less row. A new table per call (not a hot path) | **1** |
| `Stats()` | table | `{ live, waiting, dropping, frozen, held, locked, clickThrough, awake, shown, built }`, every field always present; `shown` is the layout's cap once built, else 0 | **1** |
| `Frame()` | frame or nil | The container once built | **1** |

`__Step(dt)` is an **internal test seam**: one tick of exactly `dt` seconds (no `MAX_DT` clamp),
whether the clock is armed or not, and nothing before the first build. It is not contract
(`library-stack-§7`), and `Kit.publicMembers` leaves it out of the parity surface.

### Merge in place

On a merge the library:

1. sets the payload to `d.merge(old, new, key)` under `pcall`, or to `new` when there is no reducer,
   it answers nil, or it raises;
2. sets the entry's last push time to now, which reopens the merge window;
3. restarts the hold. A row still entering keeps its enter (the enter never replays and never cuts
   short); any other row goes back to the start of its hold, and a fading row snaps back to alpha 1;
4. sets the pulse to `PULSE_TIME` when `motion.pulse` is on;
5. moves the entry to the newest slot, unless the feed is frozen, in which case it stays put;
6. repaints through `content`, re-lays out and wakes the clock.

A merge into a waiting entry replaces its payload and its time only. A dropping entry never takes a
merge: the push is a new entry. The window is wall-clock time since the last push, so a row frozen
under the pointer, or one already fading at default motion, can fall outside it.

### The waiting list and the drain

Entries wait while the feed is frozen or held, in arrival order, capped at `maxQueue` (the oldest
dropped silently). On unfreeze, `Release()` or `SetClickThrough(true)`, only the **newest `shown`**
waiting entries present, oldest first, so the newest ends at the anchor and nothing flashes in only
to be dropped. The rest are freed.

### Placement

The container is anchored by its **grow-origin edge** at the slot (`BOTTOM` growing up, `TOP` growing
down, joined to the slot's column), so a height change never moves the newest row. The slot keeps
`SLOT_INSET` from the screen edges it touches, and the nudge is added to that inset; the offsets are
divided by the container's scale, so the stored nudge stays in UIParent units and a scale change grows
the stack about its anchor. Rows fill the container's width, the newest at Y 0 and each next one above
(or below) it by its height and the gap. The container is clamped to the screen, so a grow-up stack in
a `TOP` slot is pushed down by the clamp.

A drag stop turns the container's rect into a slot and a nudge from it: of the nine `SLOTS`, the
slot whose anchor point (the screen point plus its inset) is nearest the rect's grow origin for that
slot, a tie going to the first in `SLOTS` order, and the inverse of the placement from it, clamped
only to the screen's span (`±W` across, `±H` up; FeedModel 4). It keeps both in the snapshot until
the host's next `Refresh`, re-anchors from that slot and calls `onMoved(x, y, slot)`. The slot is the
save: the container is not left user-placed. Every drop redraws on the rect it was dropped on, on any
UIParent: through FeedModel 3 a drop midway between two columns of a UIParent wider than about 2440
units was more than `NUDGE_MAX` from both and clamped, by the difference.

### The preview row

```lua
local row = Feed.PreviewRow(parent, d)   -- one row, outside any feed; raises when parent is not a table
row:Paint(spec, 0.6)                     -- answers the row's height
local R = row:Regions()                  -- every part's rect, filled or empty
row:Release()
```

For a host's settings page: the toast exactly as a feed draws it, built over a frame parented to
`parent` and anchored `TOPLEFT` on it (the host may re-anchor `row:Frame()`). `d` is optional and
carries what `New`'s does for the look: `layout`, `style` and `owner`, each a value or a getter, read
again at **every** `Paint` (so the page's own setting writes show on the next paint, with no
`Refresh`). `content`, `merge`, `motion`, `maxQueue` and the callbacks are not read. From FeedPreview **4** a paint takes a new snapshot only when `layout` or `style` holds something new (*What changed at version 5.8.8.3.3.4*). The preview row
registers with no feed: it builds no container, arms no clock, takes no mouse and sets no script, and
`Stats()` of every feed is unchanged by it.

| Member | Answers | Contract | Since |
|---|---|---|---|
| `:Paint(spec, frac)` | number, or nil once released | Draws `spec`, a row spec as `content` would fill it (*The payload and the row spec*), through FeedRow's own `Paint`, `Place` and `Bar` with the snapshot of `d`. The spec is **copied** (its line tables too) before the paint, so the host's table is never kept or written. `frac` (0..1) draws a static countdown bar at that fraction, in the style's shape, with its track when `barTrack` is on; nil or 0 draws none. A `highlight` glow draws at its breath's peak (alpha 0.7), still. No enter, no exit, no pulse. Answers the row's height | FeedPreview **1** |
| `:Frame()` | frame, or nil once released | The row's frame | FeedPreview **1** |
| `:Regions()` | table, or nil | Every part's rect (below), a new table per call; nil before the first `Paint` and once released | FeedPreview **1** |
| `:Release()` | — | Hides the row and keeps it for this parent's next `PreviewRow` (never another parent's). The handle then answers nil to everything; a second `Release` is harmless | FeedPreview **1** |

**The rects.** `Regions()` answers `{ icon, badge, prefix, title, count, lines = { [1] = { left,
right }, [2] = ..., [3] = ... }, sub, bar, width, height }`, `width` and `height` the row's, and each
part a rect `{ x, y, w, h, filled }` in the row's own coordinates: `x` from the row's left edge and
`y` the `TOPLEFT` offset from its top (0 or below it, so negative), exactly the pair a host passes to
`hit:SetPoint("TOPLEFT", row:Frame(), "TOPLEFT", x, y)` with `hit:SetSize(w, h)`. `filled` is whether
the part draws something (`spec.icon ~= nil` for the icon, a bar drawn for the bar, a non-empty string
for the rest).

- **A filled string** (the prefix, title, count, a line's part, the sub, the badge) is its drawn box:
  at its line's top and its line's drawn height (the size the line draws at, plus 2), as wide as the
  string draws: its bound when a fit bounded it (FeedRow minor 3's parts), else its measured width
  (`GetUnboundedStringWidth`, `GetStringWidth` without it), capped to the inner width (the row's
  width less the padding on both sides and the icon's width and padding). Its `x` follows `Place`:
  the prefix, title and count chained from the text's left edge, or from the right edge leftward under
  `align = "right"`, with their 3 px and 4 px gaps; a line's left part at the left edge and its right
  part at the right edge, swapped under `align = "right"`; the sub on the alignment's side. Under
  `layout.countEdge` (FeedPreview **3**) a filled count sits at the far text edge (`x` the inner
  right less its width), or at the near one under `align = "right"`, and the prefix and the title take
  the places they take without a count.
- **An empty part is its slot**, at the height it would draw: the prefix the title line's leading
  (left) quarter of the inner width; the count its trailing (right) quarter; the title the whole inner
  width; a line's part the half of the inner width it is anchored on (the left part's left half and
  the right part's right half, swapped under `align = "right"`), at the `y` that line would take; the
  sub the whole inner width. **An empty line takes no height**, so its slot sits where the next drawn
  line (or the sub) is, and slots may overlap drawn parts and each other. A host that wants distinct
  rects for the empty parts of a slot editor paints a placeholder string into them, which makes them
  filled.
- **A filled string whose width cannot be measured** (the client answers none above 0) takes its slot.
- **The icon** is its square on its side (`iconSize`, `padding` in, centered on the row's height),
  whether or not one is drawn. **The badge** is its drawn box at the icon's top-left corner, 1 px in,
  or half the icon's width there when empty.
- **The bar** is its lane: the whole inner width between the border insets, at the bar's height and on
  its edge (on the pixel grid where the bar is), `filled` while a bar is drawn.

## Style over the skin

The facade is Core's `__SkinFacade(d.owner)`, read at **call time** (the Feed files load before the
Skin major), and every name used on it is one of Skin's trampolines, so a newer Skin minor's code
draws. Every part has a `<part>FromSkin` companion that defaults to **true**, so a host that passes no
`style` draws the skin (skinning-§9). Every color is `{ r, g, b, a }` (or `r`, `g`, `b`, `a` keys),
clamped to 0..1.

| Part | Keys (defaults) | Resolution | Since |
|---|---|---|---|
| Background | `bgColorFromSkin` (the companion `O.ColorPair` emits for `bgColor`; it rules the whole fill, so `bgType` and `bgTexture` follow it too), `bgType` (`"solid"`; or `"none"`, `"gradient"`, `"texture"`), `bgColor` (`{0, 0, 0, 0.7}`), `bgColor2` (`{0.15, 0.15, 0.15, 0.7}`), `bgTexture` (an LSM `background` name) | From skin: `S.Shell(row, { noTopBar = true, noBands = true, noBorder = true })`, recorded, so a skin switch repaints it. Override: the row's Shell record is replaced with `keepEdge`, so a skin repaint leaves the host's fill alone, and the row's own fill draws nothing, a tinted `WHITE8X8`, a horizontal gradient from `bgColor` to `bgColor2`, or the LSM background (solid when LibSharedMedia-3.0 or the name is absent) | **1** |
| Border | `borderStyleFromSkin`, `borderStyle`, `borderSize` (`1`), `borderColorFromSkin`, `borderColor` (`{0.3, 0.3, 0.3, 1}`), `borderTint` (`false`), `borderClass` (`false`) | The style, whether it shows and its size from `S.BarBorder(borderStyle, true, borderSize, borderStyleFromSkin)`, drawn on the row's own edge. The color, meaning and class first (skinning-§6): `borderTint` with a `spec.tint`, then `borderClass` (`core.ClassColor("player")`), then the skin's `bar.border`, else `borderColor`. While a row pulses the border's alpha breathes `0.6 + 0.4 * sin(pulse / PULSE_TIME * pi)` | **1** |
| Fonts | `fontFromSkin`, `font` (an LSM `font` name or a path), `fontSizeFromSkin`, `fontSize` (`12`, the title), `fontSize2` (`10`, every other string), `fontFlags` (`"@skin"`), `fontShadowFromSkin`, `fontShadow` (`true`) | Every string through `S.HudFont` with the face from `S.Resolve("hud.font", font, fontFromSkin)`, the size from `S.HudFontSize`, the flags from `S.FontFlags`. One font object per look; no string gets a `SetFont` of its own. The owner's *Ignore fonts* is honored by the facade itself. A part's own style (FeedRow **3**, the spec's `<part>Style`) changes only the fields it names, through the same `S.HudFont` | **1** |
| Text color | `fontColorFromSkin`, `fontColor` (white), `fontClass` (`false`) | The spec's own color wins (meaning first). Then `fontClass` (the class color); then from skin, `S.HudTextColor()` for the title and `S.HudLabelColor()` for the prefix, the secondary lines and the sub; else `fontColor` | **1** |
| Countdown bar | `barTextureFromSkin`, `barTexture` (an LSM `statusbar` name), `barColorFromSkin`, `barColor` (white), `barAlpha` (`1`, 0..1; FeedModel **7**, FeedRow **6**) | The two companions `O.BarGroup` emits, each on its own part. The texture: from skin `S.BarTexture`, else the named bar, flat where none resolves. The color: from skin `S.BarFillColor()`, else `barColor`, its alpha times `barAlpha` in either case. Drawn only with `motion.timerBar` on, its time left `frac = 1 - (t - enterTime) / hold` | **1** |
| Countdown bar's shape | `barHeight` (`2`, clamped to 1..12), `barPosition` (`"bottom"`; or `"top"`), `barFrom` (`"left"`; or `"right"`), `barDirection` (`"drain"`; or `"fill"`) | A bar `barHeight` px high on the row's foot or its top inner edge, anchored at its left or right edge, each inset by the border's size (`BOTTOMLEFT`, `TOPLEFT`, `BOTTOMRIGHT` or `TOPRIGHT` at `±borderSize`). On the pixel grid (FeedRow **4**): where the client answers `PixelUtil.GetPixelToUIUnitFactor()` and the row an effective scale, `barHeight` stays UI units and draws as `max(1, round(barHeight × pixels per UI unit))` **whole physical pixels**, and the inset the nearest whole number of them (the bar's track the same), so every bar of one height draws the same thickness on every row; otherwise UI units, unsnapped. `"drain"` draws `frac` of the inner width, `"fill"` draws `1 - frac`; a `frac` of 0 or none (the fade, a sticky row, `timerBar` off) hides it either way. Set on every repaint, so a `Refresh` re-anchors and re-sizes it. The row reserves no space for it | FeedModel **3**, FeedRow **2** |
| Countdown bar's track | `barTrack` (`false`), `barTrackColorFromSkin`, `barTrackColor` (`{0, 0, 0, 0.5}`) | A flat texture behind the bar (the bar's draw layer, one sublevel under it) across the whole inner width, anchored at both inner edges on the bar's edge, at its height; made the first time `barTrack` is on. The color: from skin the `bar.bg` token, else `barTrackColor`. Shown while the countdown runs (`frac` over 0, whichever the direction, so a filling bar starts on an empty track), hidden with the bar | FeedModel **3**, FeedRow **2** |
| Icon | `iconZoom` (`0.08`, Core's `ICON_CROP`, from FeedModel **9**; 0..0.3), `iconAlpha` (`1`, 0..1), `iconBorderFromSkin`, `iconBorderStyle` (nil: `"Solid"`), `iconBorderSize` (`1`), `iconBorderColor` (`{0, 0, 0, 1}`) (FeedModel **7**, FeedRow **6**) | The crop `iconZoom` on every side, set before the skin's call; the texture at `iconAlpha`. From skin: `S.IconBorder(holder, { fromSkin = true, hud = true, zoom = iconZoom })` draws the HUD's icon edge. Off the skin: no `S.IconBorder` call, the skin's edge holder hidden, and the icon's own edge drawn as the row's border is, `iconBorderStyle` (`"none"`/`"None"`, `"Solid"` flat edges, or an LSM `border` on the backdrop over the icon) `iconBorderSize` thick in `spec.iconBorderColor`, else `iconBorderColor`. A `spec.tint` draws a 1 px edge of its own in the tint over the skin's edge, never over the own edge, with the badge on the same frame | **1** |
| Glow | `glowColorFromSkin`, `glowColor` (`{1, 0.82, 0, 1}`), `glowThickness` (`2`, whole UI units 1..4, unsnapped) and `glowIntensity` (`0.7`, 0..1) (FeedModel **8**, FeedRow **7**) | ADD-blend `WHITE8X8` strips on a holder over the row (skinning-§1's overlay rule), at the top of the row's level band (*Frame layering*), shown while `spec.highlight` is set. From FeedRow **8** the side strips are inset by the thickness top and bottom, so the four strips tile the ring and no corner is lit twice, and a `glowIntensity` of 0 is no glow at all (the holder hidden, no tick). The color: `spec.highlight` when it is a color; else, from skin, `S.GlowColor()`, then the `sem.gold` token; else `glowColor`. The strips are `glowThickness` UI units wide, not snapped to the pixel grid. Its alpha breathes `p/2 + p/2 * sin(clock * 4)` on the clock for a peak `p` = `glowIntensity`, so the default is `0.35 + 0.35 * sin(clock * 4)`. No `LibKa0s-Glow-1.0` (it needs LibCustomGlow) | **1** |

**A live skin switch.** On the first build the library subscribes `OnLooksChanged` on the owner's
facade and runs `RepaintAll` from it; the host wires nothing. A `style` change is the host's
`Refresh()`.

## The plain look (degraded)

No Core facade, no Skin major or an unregistered owner: the style's stored values are the fallback
(skinning-§6), whatever the `FromSkin` companions say. The icon is cropped at `iconZoom` at
`iconAlpha`, edged 1 px in `{0.3, 0.3, 0.3, 1}` (or its `spec.tint`), or, under
`iconBorderFromSkin = false`, in its own style edge. The fill is `bgType` in `bgColor` (by default a
`WHITE8X8` at `{0, 0, 0, 0.7}`), the 1 px edge `borderColor` (`{0.3, 0.3, 0.3, 1}`), the text
`fontColor` (white) with the spec's colors where given, the bar `barColor`, flat, and its track
`barTrackColor`. The fonts are
`GameFontHighlight` for the title and `GameFontHighlightSmall` for the rest (the client's templates,
not a typed face): `font`, `fontSize`, `fontSize2`, `fontFlags` and `fontShadow` need the facade's
`S.HudFont` and do not draw here, nor does a part's own style (FeedRow 3), and a row is laid out at
the templates' own sizes. Parts still fit their line, measured on the templates. Without `LibKa0s-Widgets-1.0` there is no drag
handle and no strip: `SetLocked(false)` answers true and stays locked, and the host's nudge rows still
move the feed. Every facade call is presence-checked; none raises. This is the Toast plain-skin
precedent.

## Motion: one clock and the phase machine

One clock drives every row: an **unparented** frame (a hidden UI never stops a countdown) whose
`OnUpdate` is set only while some row needs a tick, and cleared at the end of a tick where none does
(`Stats().awake`). A feed at rest costs nothing (performance-§2). A tick is the time since the last
one, capped at `MAX_DT`, so a loading-screen hitch never skips a row's life. A row needs a tick while
it enters, holds with a countdown and is not paused, fades, drops, slides toward a new Y, pulses,
glows (from FeedRow **8**, a glow at a peak above 0), or has a settle re-read due; so a feed showing
only sticky, unhighlighted rows sleeps, and so does a frozen one with no pulse or glow. A breathing
glow keeps the clock every frame by design; that tick allocates nothing (`tests/test_feed_alloc.lua`). Every member that can make work (`Push`, a merge, `Dismiss`,
an unfreeze, `Release`, `Refresh`) wakes it. There are no AnimationGroups.

Each row's `t` advances by the tick only while it is not paused; the pulse and the glow run even
while paused, so a merge under the pin still pulses. A row is paused while the feed is frozen, or
while it is hovered and `pin` is off.

| Phase | While | Alpha | Offset | Bar |
|---|---|---|---|---|
| enter | `t < enterTime` | `k` for `"fade"`, 1 for a slide | a slide: `(1 - k)` of the distance, toward the side it comes from; the distance is the width (left, right) or the row's height (up, down) | 1 |
| hold | `t < enterTime + hold` | 1 | 0 | `1 - (t - enterTime) / hold` |
| exit (named `"fade"` internally) | `t < enterTime + hold + exitTime` | `1 - u`, `u = (t - enterTime - hold) / exitTime` | `"fade"`: 0. A slide: `u^2` of the distance toward the side it leaves by (the width for left and right, the row's height for up and down) | 0 |
| done | past that (at once at the hold's end for `exit = "none"`) | the row is freed (`onClose` with `"fade"`) | — | — |
| drop (forced) | its own time `< DROP_FADE` (`"none"`: freed on its first tick) | the alpha it had when the drop began, falling linearly to 0 | `"fade"`: 0. A slide: the offset it had, plus `u^2` of the distance toward its exit side, `u` its own time over `DROP_FADE` | 0 |

`k = 1 - (1 - t / enterTime)^2`, an ease-out; the exit's slide is the mirror ease-in. A sticky row
stops at the end of its enter and draws no bar. The bar and the exit read the same `t`, so the two
cannot drift. A row dropped by the shown cap, by `Dismiss` or a right-click, or by its content
skipping it leaves the stack at once and leaves by the exit over `DROP_FADE` (with the default
`"fade"`, fading where it stood), so the stack closes up without it; a row past its exit is freed
directly. Up and down exits move the row along the stack's own axis, over or under its neighbors; the
row keeps its own level band (*Frame layering*), so it never interleaves with them.

With `smooth` on, a row moves toward its new Y at a constant speed set at each re-layout (the
distance over `SLIDE_TIME`); off, it snaps. `SetPoint` is called only when a row's Y or offsets
changed. While frozen, rows hold their Y; the freeze ending re-lays them out and drains.

The settle re-read (`motion.settle > 0`) runs `content` once more at the paint time plus `settle`,
and never again for that paint.

## Input

- **Rows** take the mouse unless the feed is click-through, and carry three scripts, set once when a
  pooled row is built: `OnEnter`, `OnLeave` and `OnMouseUp`. The container takes no mouse.
- **Hover.** `OnEnter` marks the row hovered and calls `onEnter`; `OnLeave` clears the mark and
  calls `onLeave`. The freeze is **derived**, recomputed as "a live row is hovered and `pin` is on"
  on every enter, leave, drop, release, `Clear` and click-through change, never latched. A row that
  drops or is freed while hovered clears its own mark first, with its `onLeave`.
- **Clicks.** `OnMouseUp(button)`: the left button while unlocked is a drag's and reaches nobody; the
  right button with `rightDismiss` on dismisses the row; anything else is
  `onClick(payload, button, key)`.
- **The drag.** `SetLocked(false)` builds the feed if it is not built, makes the container movable
  and docks a Widgets `DragHandle` (`label = d.strings.HANDLE`, `owner = d.owner`, a tooltip when
  `HANDLE_TIP` is set, `onRightClick` and `onSettings` calling `onAnchorClick` when the host passes
  one) centered 2 px off the edge the stack grows away from: under it growing up, over it growing
  down (FeedInput minor 2; the far edge at minor 1), as wide as the toasts (`ApplyWidth` floored at
  `layout.width`, re-applied when a `Refresh` changes it). A drag stop writes the slot and the nudge
  and re-anchors (see *Placement*). Combat refuses an unlock; the
  host also locks at `PLAYER_REGEN_DISABLED`, since it owns the combat rows.
- **The strip.** `SetStrip` builds the strip with the library's HUD docking (Widgets minor 27,
  `dock = "hud"`, `target` the container, `gap` 2, `clear` the drag handle) and never anchors it by
  hand: on the container's top edge, outside it, whichever way the stack grows, flipped under its
  bottom edge only while the top edge would leave the screen; no mouse; the chrome band Widgets sets;
  stacked beyond the drag handle while that shows, so the two never overlap. A move or a re-anchor
  fires no script, so the feed calls `strip:Place()` after each. Each kind is built once and reused
  with new text, and it shows whenever its kind is set, locked or not.
- **No polling.** `OnEnter` and `OnLeave` are the source; there is no `IsMouseOver` or `GetMouseFoci`
  call, so no client split is needed.

Nothing the feed calls is protected (`Show`, `Hide`, `SetAlpha`, `SetPoint` on unprotected frames,
`EnableMouse`), so every member is legal in combat (events-frames-taint-§2), with `SetLocked(false)`
the one refusal, by choice.

## Frame layering

- **The container:** `STRATA` (`"HIGH"`), frame-layering's T5 **interactive** toast tier, by default.
  Not toplevel (rows must not raise over each other or over a window the player clicks), clamped to
  the screen, mouse off. A host sets another strata only through `d.strata` (Feed **5**), the lever
  for a documented deviation from frame-layering-§1 (Ka0s Loot History draws its toasts over its own
  HIGH windows, #45); it never calls `SetFrameStrata` on `Frame()` itself.
- **Peer feeds** stack whole (frame-layering-§3): each container takes a base of its own, level 1 plus
  128 per feed built (wrapping after 16 feeds), a stride over a feed's whole row band.
- **Rows:** children of the container, the strata inherited. Each row takes a band of its own, six
  levels, fixed when the row is built (the container's level plus 1, plus 6 per row built before it,
  wrapping after 20, twice `SHOWN_MAX`): the row at +0, the icon holder +1 (the skin's icon edge
  +2, which `IconBorder` makes one over it), the tint edge, the badge and the style's own icon edge
  (FeedRow **6**, its LSM form on that frame's backdrop) +3, an LSM border's backdrop
  +4, the glow +5 (skinning-§1's overlay rule). So a row fading where it stood while the stack slides
  over it, or a row sliding in across its neighbor, never interleaves with it.
- **The drag handle and the strip:** Widgets sets their own levels. The handle, the container's
  child, inherits the feed's strata; the strips take it from Widgets' HUD docking. Both follow
  `d.strata`.
- Click-through keeps the strata; only the mouse changes.
- **Upstream:** frame-layering-§6's table of library-owned tiers gains the Feed row beside Callout's
  at the release (`LibKa0s-Feed-1.0 feed container | HIGH | inherited | not toplevel, clamped`). A
  library row is a standard change first, so that edit is made in WowAddonStandards after the tag.
  At 5.7.6.3.3.3 that row's tier stays `HIGH`, the default; `d.strata` is a per-host override whose
  use each host records as its own deviation, so the standard's row does not change.

## Adopting it

A host keeps the content, the decision to push, which feed gets what, the sounds, the settings rows
and every string. It leases the major once in a setup file and wraps `New` so every feed gets its
skin owner, Loot History's shape:

```lua
-- core/FeedSetup.lua
local Feed = LibStub and LibStub("LibKa0s-Feed-1.0", true)
function NS.NewFeed(d)
    if not Feed then return NS.FeedStub end
    d.owner = addonName
    return Feed:New(d)
end
```

The host's stand-down calls `Clear()`; its profile reload and its settings writes call `Refresh()`;
its test mode calls `Preview(samples)` and `SetStrip("test", text)`, and `ClearPreview()` and
`SetStrip(nil)` off. A "show in combat: off" row becomes `Hold()` on `PLAYER_REGEN_DISABLED` and
`Release()` on `PLAYER_REGEN_ENABLED`.

### The degradation stub

A host that loads without the library, or with a copy that predates Feed, carries a stub of the
**instance**, since that is what it calls (anti-pattern #47). Each member answers what an empty,
locked feed answers:

```lua
NS.FeedStub = {
    Push = function() return false end, Get = function() return nil end,
    Update = function() return false end, Repaint = function() return false end,
    RepaintAll = function() end, Dismiss = function() return false end,
    Clear = function() end, Hold = function() end, Release = function() end,
    Refresh = function() end, Preview = function() return 0 end, ClearPreview = function() end,
    SetLocked = function() return true end, IsLocked = function() return true end,
    SetClickThrough = function() end, SetStrip = function() end,
    Visible = function() return {} end, Frame = function() return nil end,
    Stats = function() return { live = 0, waiting = 0, dropping = 0, frozen = false,
        held = false, locked = true, clickThrough = false, awake = false, shown = 0,
        built = false } end,
}
```

A host that uses `Feed.PreviewRow` checks it exists before calling it (`Feed and Feed.PreviewRow`): a
copy that predates 3.5.4.1.2.1 (v1.124.0) has none, and its settings page then draws its own placeholder or no
preview. The lib-level member is in `members-3.5.4.1.2.1.json`.

Pin it with a parity case against a live instance (`T.assertSurfaceParity(liveFeed, NS.FeedStub,
"Feed instance")`), the instance form, because `members-1.1.1.1.json` lists the lib-level surface
only, which a host reads through `Feed:New`. `__Step` is outside the parity surface; a host test that
steps a live feed reaches it only after checking it exists.

## What is not here

| Not in Feed-1.0 | Stays in | Re-check trigger |
|---|---|---|
| Row content, kinds, prices, sources, the upgrade rule | the host's `content` | — (the one presentation argument) |
| When to push, filters, which feed gets what | the host | — |
| A combat flag | the host's event rows calling `Hold` / `Release`, `SetClickThrough` and `SetLocked(true)` | a behavior only the library can express (it would fail bar 2) |
| Sounds | the host, on `Push` answering `"new"` | a second consumer plays sounds the same way |
| An overflow policy (queue instead of drop) | — | a consumer asks for one |
| Settings rows (`O.FeedGroup` or `SchemaRows`) | each host's schema | a second consumer's rows converge (Callout's `SchemaRows` precedent) |
| Item tooltips on hover | the host's `onEnter` | — |

## Compatibility

The API is **additive-only**: a member, a descriptor field, a `layout`, `motion` or `style` key or a
spec field may be added in a later minor, never removed or repurposed. Every member and field above is
`Since 1` except where its row names FeedInput **2**: `onAnchorClick`, and `onMoved`'s third
argument, which a two-argument host ignores; and FeedModel **3** with FeedRow **2**: the countdown
bar's shape and track keys (`barHeight`, `barPosition`, `barFrom`, `barDirection`, `barTrack`,
`barTrackColor`, `barTrackColorFromSkin`), which a host that passes none never sees; and FeedRow
**3**: the spec's part styles and parts (`<part>Style`, `<part>Parts`, `<part>Sep`), which a host
that sets none never sees; and Feed **2**: `onClose`, which a host that passes none never sees; and
FeedModel **5**: `motion.exit` and `motion.exitTime`, whose defaults are the old fade over `fadeTime`;
and FeedPreview **1**: `PreviewRow` and its handle; and Feed **5**: `d.strata`, which a host that
passes none never sees; and FeedModel **7** with FeedRow **6**:
`layout.countEdge`, the icon's `iconZoom`, `iconAlpha`, `iconBorderFromSkin`, `iconBorderStyle`,
`iconBorderSize` and `iconBorderColor`, the spec's `iconBorderColor` and `barAlpha`, each defaulting
to the old look; and FeedModel **8** with FeedRow **7**: `glowThickness` and `glowIntensity`, whose
defaults are the old glow. FeedRow **4**'s pixel-grid bar is not a key:
`barHeight` is UI units, as at FeedRow 2, and a client with a pixel grid rounds the drawn bar to whole
physical pixels (at least one), which is the fix F38 asked for. An unreleased cut (2.4.4.1.2.1) had
counted it in physical pixels; it never shipped.

### Design note: an instance runs the shell copy that built it

Recorded at version 5.8.8.3.3.3 (`F-008` of the library's 2026-12-08 review, `LKA-22` of
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`); no code moves for it yet.

**What holds today.** `Feed:New` copies the shell's method table onto the instance
(`for name, fn in pairs(METHODS) do inst[name] = fn end`), and every instance's state lives in a
file-local, weak-keyed `STATE` table of the `Feed.lua` copy that ran `New`, as do the clock closure and
the shell steps it calls. When a later, higher `Feed.lua` copy loads (another addon vendoring a newer
LibKa0s), LibStub hands it the same `lib`: it republishes `lib.__shell` and `lib.__methods`, and the
five secondaries re-attach to its minor, but an instance built before it keeps the older copy's
methods and state, and reaches the newer secondaries through `lib.__model`, `lib.__row`, `lib.__fit`,
`lib.__input` and `lib.__shell` at call time. FeedInput, for one, calls the newer shell's steps
against an instance whose state the older copy owns. This is the class of skew LibKa0s-Verdict-1.0's
`lib.__Stale(order)` / `lib.__Ran(order)` closed for that major (the 2026-11-28 review's `F-001`).

**Why it is latent.** It needs two hosts on one client that both call `Feed:New`, vendoring different
`Feed.lua` minors, with the older one loading first. At 5.8.8.3.3.3 Ka0s Loot History is the only
`Feed:New` caller; Ka0s Skin Tester, on an older Feed, calls `Feed.PreviewRow` alone, which builds no
instance.

**The trigger, and the fix it calls for.** The first time a second host calls `Feed:New`, the release
that ships its adoption adopts Verdict's pattern here: `STATE` kept on `lib`
(`lib.__feedState = lib.__feedState or setmetatable({}, { __mode = "k" })`), the clock's `OnUpdate`
reaching the shell through `lib` at call time, and each instance member a dispatcher that calls
`lib.__methods[name]` at call time rather than the function the building copy held. Its proof is a
case that loads shell minor N, builds an instance, loads N + 1, and asserts the instance's calls run
the new code against intact state.

## Vendoring

Whole-folder, exactly as every other major in this payload:

```sh
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
diff -r --strip-trailing-cr LibKa0s <Addon>/libs/LibKa0s   # content — MUST be empty
diff -r LibKa0s <Addon>/libs/LibKa0s                       # bytes  — SHOULD be empty
```

`LibKa0s.xml` loads `Feed.lua`, `FeedModel.lua`, `FeedRow.lua`, `FeedRowFit.lua`, `FeedInput.lua`
and `FeedPreview.lua` directly after `Toast.lua`, so the whole-folder copy brings them in with no
load-list change in the host. The five secondaries are paired on the shell's minor
(`lib.__modelMinor` / `lib.__modelShellMinor`, `lib.__rowMinor` / `lib.__rowShellMinor`,
`lib.__fitMinor` / `lib.__fitShellMinor`, `lib.__inputMinor` / `lib.__inputShellMinor`,
`lib.__previewMinor` / `lib.__previewShellMinor`): a secondary re-attaches whenever the winning
shell's minor is not the one it attached to. A FeedRow without `FeedRowFit.lua` beside it still draws,
its parts unjoined and unfitted. A host that vendors the six files alone ahead of a full re-vendor
lists them in its TOC after `LibKa0s.xml` and records that as a temporary deviation.
