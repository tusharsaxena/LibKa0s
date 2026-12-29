# `LibKa0s-Charts-1.0` — version 7.5.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Charts surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Charts-1.0` |
| Files and minors | `Charts.lua` minor **7** · `ChartsRender.lua` minor **5** · `ChartsHeatmap.lua` minor **1** |
| Shipped in | v1.149.0 |
| Status | **Current** |
| Supersedes | [version 6.4.1](./version-6.4.1-docs.md) (v1.148.0) — a value longer than 92 px was cut, and a section could not ask for more room |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` ≥ 1 (`NEEDS_CORE = 1`) |
| Optional at call time | `LibKa0s-Pool-1.0` (the default `host.pool`), `LibKa0s-Skin-1.0` (`host.owner`), `LibKa0s-Tooltip-1.0` (where a tooltip opens, `ctx:PlaceTip`), `GameTooltip` (the default tooltip) |
| Confirm in-game | `LibStub("LibKa0s-Charts-1.0").MODULES` → `{ Charts = 7, ChartsRender = 5, ChartsHeatmap = 1 }` |

## What changed at this version: a section may ask for a wider value column (`LK-178`, LibKa0s#178)

Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`. `Charts.lua` 6 -> **7**, `ChartsRender.lua` 4 -> **5**; `ChartsHeatmap.lua` does not move. A long value, such as a large sum of gold with its coins, was cut at `K.VALW` (92).

- **`opts`, a last argument on the three bar sections (Since ChartsRender 5)**: `renderBarSection(pool, header, rows, y, w, pad, legendPool, opts)`, `renderStackedBarSection(pool, header, rows, y, w, pad, opts)` and `renderRangeSection(pool, header, rows, y, w, pad, scalePool, fmt, opts)`. The table is only read.
- **`opts.valueW`** is the widest the section's value column may grow. It is a limit, not a width: the column still fits the section's own values, so short ones leave the bars as long as before. A width of `K.VALW` or less, an endless one, a secret or anything that is not a number is the default.
- **The track keeps `K.TRACK_MIN` (80, Since 7).** In a narrow window the value column gives way first, down to what it would be without the option; the option never makes a section tighter than it was.
- **The scale line and the legend follow it**, as they follow any fitted section.

With no `opts` every section draws what it drew.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `Charts` 6 or `ChartsRender` 4 re-pins 7 and 5. **To adopt:** pass `{ valueW = 140 }`, say, to the sections whose values are money, with a smoke row whose Result is blank.

Cases: `tests/test_charts_draw.lua`, four new, three of them red under 6.4.1; the fourth pins what counts as no option.

## What changed at version 6.4.1: a heatmap (LibKa0s#169)

**A new file, `ChartsHeatmap.lua` minor 1**, paired on the shell and loaded directly after `ChartsRender.lua`. `Charts.lua` and `ChartsRender.lua` do not move. It is Ka0s Better Who's own heatmap (its `modules/Heatmap.lua`) with its geometry, its pool names and its look unchanged, so a host that carried that file swaps the call.

- **`ctx:renderHeatmap(pool, header, grid, y, w, pad)` (Since heatmap 1)** draws a grid of shaded cells: row labels at the left, axis labels under it, and an optional legend at the right end of the heading's line. It answers the cursor and the cells, row by row. *The heatmap* below has the grid's fields.
- **`Charts.HeatShade`, `Charts.HeatColor` and `Charts.HeatCellWidth` (Since heatmap 1)** are its pure helpers, and nine `K.HEAT_*` constants its figures.
- **`grid.ramp` is optional.** Without it the ramp is the palette's 4th, 3rd and 1st colors, green to yellow to red in Ka0s Default.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning the Charts `MODULES` table adds `ChartsHeatmap = 1`, and a harness that loads library files by name adds `ChartsHeatmap.lua` after `ChartsRender.lua`.

## What changed at version 6.4: a bar's label and value columns fit their text

**`Charts.lua` moves to minor 6 and `ChartsRender.lua` to minor 4**, for the owner's round of 2026-12-27: on Better Who's Insights tab a one-digit count stood some 80 px from the end of its bar. No member is added or removed and no signature changes.

- **A section measures its rows.** `renderBarSection`, `renderStackedBarSection` and `renderRangeSection` bind every row, then make the label column as wide as the widest label or sublabel and the value column as wide as the widest value, each `K.COLUMN_SLACK` (2, **Since 6**) more than its text. `K.TRACK_GAP` (6) stands on each side of the track, and the track takes the rest, so the bars grow. Every bar of one section shares one track; two sections of one page may start theirs in different places.
- **`K.LABELW` (108) and `K.VALW` (92) are the widest a column may be**, no longer what it always is. A longer value is cut as before, and `K.LABEL_MAXCHARS` still cuts a label first.
- **A width that cannot be read takes the widest column**: 0, a negative or an endless one, one that is not a number (a font not loaded, a headless run), or a secret on Retail, which is never compared. So a mock whose `GetStringWidth` answers 0 draws what 5.3 drew. The unbounded width (`GetUnboundedStringWidth`) is asked first, where the client has it. A section none of whose rows has a value keeps no room for one.
- **What lines up with the track follows it.** `ctx:placeScale` and a `ctx:renderLegend` given no `x0` read the columns of the section drawn last. After a strip, a list panel, an empty section, a `ctx:placeHeader` or a `ctx:ReleaseAll`, they read the widest columns, as at 5.3.
- **A text never reaches a bar.** Each keeps its column as its width, so one that outgrows it (a skin's wider face, before the host draws the rows again) is cut by the client. A host's `onReskin` should draw the rows again, as it already must for the rows' own colors.
- `ctx:bindBarText` is unchanged for a host that lays out a row of its own: it still gives the label and the sublabel `K.LABELW`.

**What a consumer owes at its re-vendor:** a host whose `onReskin` does not draw its rows again adds that. Multi Meters' `modules/Insights_View.lua` passes no `onReskin`, so an open Insights window keeps the columns fitted to the old face after a skin, font or outline change, and a wider face is cut with an ellipsis until the next draw: give it one that redraws (`View.Refresh(true)`). The other four already redraw. A suite pinning `Charts` 5 or `ChartsRender` 3 re-pins 6 and 4, and a golden of draw calls taken with a mock that measures its strings moves (one that answers 0 does not). A host that computes a track's place from `K.LABELW` itself reads `bar.track` instead; none of the five does. A smoke row for the bars' look with a blank Result.

`tests/test_charts_draw.lua`, ten new cases and three re-pinned, eleven of them red under 5.3 (the other two hold the fallback).

## What changed at version 5.3: a stat card is the collection's figure box

**`Charts.lua` moves to minor 5 and `ChartsRender.lua` to minor 3**, for the owner's ruling of 2026-12-26 that every small box showing a figure look like the boxes of Loot History's Farm Session panel, in styling and not in size. No member is added or removed; `host.colors` takes one more name, `figure`.

- **The caption stands first and the figure under it.** `ctx:card` hangs the caption from the card's top and stands the figure on its bottom; through 2 the figure was on top. `K.CARD_H` (52) and both font objects stay.
- **`ctx:setCard` lays the two again**, each time. A host that anchors `card.label` itself (Ka0s Better Who, for a caption that wraps) and then calls `setCard` gets the caption at the top, not where it stood through 2, which is where the figure now stands. The caption's word wrap is the host's and is left alone. A host that makes a card taller for a second caption line needs nothing else: the figure stays on the card's bottom.
- **The figure is `figure`** (new, **Since 5**): the owner's `text.highlight`, white with no owner. It was `heading`, a gold figure. A host's `colors.heading` no longer colors a figure. `setCard`'s `color` still wins, for a figure whose color means something (a gain or a loss, a state).
- **The caption reads `text.muted`**, where it read `text.disabled`. A host's `colors.caption` still wins.
- **An owner's card is the skin's `Card`** (`card.bg` under `card.border`, no token remap), whatever `host.panel` draws. `host.panel` still draws the list panels, and with no owner the cards too.

**What a consumer owes at its re-vendor:** no code. A suite pinning `Charts` 4 or `ChartsRender` 2 re-pins 5 and 3 (Loot History's `tests/test_libka0s_releases.lua` pins `ChartsRender` 2). A smoke row for the cards' look with a blank Result, and a row whose expectation named the gold figure on top loses its Result. A comment that places the caption under the figure is out of date (Better Who's `modules/InsightsTab.lua`, whose own caption anchors `setCard` now replaces), and so is one that says the host's panel is a card's (Combat Trail's `core/ChartsSetup.lua`).

`tests/test_charts_draw.lua` and `tests/test_charts_host.lua`, seven cases red under 4.2.

## What changed at version 4.2

**Lint only; the contract does not move.** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `Charts.lua` (minor 4), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from version 3.2's only in the minor.

## What changed at version 3.2: a bar of data is drawn only through `barFill`, and wears the skin's gloss (`SD-LK-97` Batch B, LibKa0s#97)

**`Charts.lua` moves to minor 3**, for the owner's ruling R-2 (2026-11-20; skinning-§6: under any skin every skinnable element takes the skin's value by default) and the audit Ka0sAddonsCommonTasks `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/` (rows SD-LK-97.15 and SD-LK-97.3's Charts part, the owner's U-4). **`ChartsRender.lua` moves to minor 2** for the gloss's alpha (below). No member, no `K` figure and no host field is added or removed.

- **`barFill` is the bar seam (97.15).** A bar, a stacked segment, a range bar and a strip column are drawn through `ctx.barFill` and nothing else. Left out by the host: an owner's context paints the owner's `S.BarTexture` (as at 2), and an owner-less one paints **Ka0s Default's bar texture** through the Skin major where it is loaded (its facade for the name `LibKa0s-Charts-1.0`, which no addon registers), a flat color without it. Through 2 an owner-less host's **`fill` stood in** for a missing `barFill`, so a host that passed `fill` and no owner (Ka0s Combat Trail's Insights) drew every bar of data flat under every skin. `fill` now paints only what it names: the track, the rules, a swatch, the axis and the mark.
- **A window chart bar wears the skin's gloss (U-4).** With no host `barFill`, an owner's bar is handed to `S.BarGloss` after `S.BarTexture` (Skin `SkinPaintHud` 2, which takes a Texture): under Glass (`bar.gloss = true`) a chart bar wears the one gloss look a HUD bar does, a region of the bar's frame over its fill, recorded, so a skin switch shows or hides it. The gloss takes the Texture's own alpha when it is laid, and a strip column's alpha is now set before its fill is painted (`ChartsRender.lua` 2), so a zero column's faint stub (alpha 0.12) wears an equally faint gloss rather than a full-strength one. A host `barFill` draws what it draws; a host that wants the gloss calls `S.BarGloss(texture)` after its own texture.

`tests/test_skin_follow_bars.lua` (the Charts cases) and `tests/test_charts_host.lua`'s host-fill case, re-pinned, red under 2.

**Still minor 3: an owner-less context in an owned window is reported (`SD-LK-97` Batch D, 97.1).** `Charts:New(content, host)` runs `LibKa0s-Widgets-1.0`'s owner check on `content` (read at call time; a payload without it checks nothing): with a host's sink registered through `W.OwnerWarnings(owner, sink)`, a context built with no registered `host.owner` under a frame that owner's skin paints is reported to it once, as "a chart context" (the Widgets document's *An owner-less widget in an owned window is reported*). Nothing is drawn differently. Combat Trail's Insights contexts (`SD-SK-CT.1`) are the case it names. `tests/test_skin_follow_shells.lua`.

**What a consumer owes at its re-vendor:** a host that passed `fill` and no `barFill` sees its bars of data drawn in a bar texture (Ka0s Default's with no owner, the owner's with one) where they were flat; a host that wants them flat passes `barFill = fill`. Ka0s Combat Trail still owes `SD-SK-CT.1` (pass its owner and a `barFill` through its own skin). Loot History and Drop Watcher (an owner, or a `barFill`) owe nothing.

## What changed at version 2.1: a mark's tooltip opens beside the window group (`LK-92B`, LibKa0s#92)

**`Charts.lua` moves to minor 2** for WowAddonStandards v2.112.0 (standalone-windows, *Tooltip placement*; anti-pattern #119, a tooltip that follows the cursor). `ChartsRender.lua` does not move.

- **The default tooltip** (a host with no `tip`) is owned at `ANCHOR_NONE`, filled, shown, then placed by **`ctx:PlaceTip(tip, owner)` (Since 2)**: beside the window group through `LibKa0s-Tooltip-1.0`'s `PlaceBeside` (`TOPLEFT` at the group's right edge + 2 when it fits, else `TOPRIGHT` at its left edge - 2, level with the mark's top). With unreadable geometry, or no Tooltip major, it is attached above the mark (`BOTTOM` on its `TOP`, 2; `SR-L1`). It answers the placer's side, or `"attached"`. The per-mark legacy anchors (the strip bar's `ANCHOR_TOP`) are not read by the default.
- **`host.group` (Since 2)**, optional: the group a mark's tooltip opens beside, a frame, a list of frames (the main window first), `{ main = f, panels = {...} }`, or a function answering one. Left out, the group the mark sits in (`Tip.GroupOf`: a registered window, else the outermost frame under UIParent).
- **`host.tip` is additive**: still called as `tip(owner, lines, anchor)`, with the same legacy anchor (`ANCHOR_CURSOR_RIGHT` by default, `ANCHOR_TOP` for a strip bar), and now **a fourth argument, the context**, so a host draws its lines, shows the tooltip and calls `ctx:PlaceTip(tip, owner)` to place it the library's way. A host that ignores the fourth argument is unchanged.

**What a consumer owes at its re-vendor:** nothing for a host with its own `tip` (Ka0s DPS Race and Ka0s Combat Trail's `cursorTip`, Ka0s Loot History's `showTip`): it keeps the cursor or its own anchor until its adoption moves it onto `ctx:PlaceTip`. A host on the default tooltip (Ka0s Drop Watcher) sees it open beside its window, a smoke line. A suite that pinned the default's `ANCHOR_CURSOR_RIGHT` re-pins `ANCHOR_NONE`.

## What this major is

**The Insights chart renderers.** Pooled horizontal bars, stacked bars, range bars, vertical strips,
ranked list panels, heatmaps, swatch legends, stat cards and section dividers, drawn into a content frame the
host owns, with every number in the hover. The library owns the widgets and their geometry; the host
owns the rows, the layout pass that walks the sections, and when to render.

It is promoted from Ka0s Loot History's Insights tab (`modules/AnalyticsCharts.lua`,
`AnalyticsFormat.lua`, the cards in `Analytics.lua`) by way of Ka0s DPS Race's host-agnostic port
(`modules/Results_InsightsCharts.lua`, DpsRace#12), under
[LibKa0s#66](https://github.com/tusharsaxena/LibKa0s/issues/66). `library-stack-§7`'s three bars:

1. **Two consumers, same semantics.** Loot History and DPS Race each carry a copy of these shapes, and
   the port kept Loot History's names so the two diff. Ka0s Bank Ledger and Ka0s Drop Watcher (its
   DropWatcher#12) are the next in line.
2. **No per-consumer escape hatches.** Every `host` field is a look or a seam, never a behavior flag.
   Neither consumer needs a branch here.
3. **A stable abstraction.** A label, a track and a value is a long-lived shape.

Depends on LibStub and `LibKa0s-Core-1.0` (minor 1 or newer), and on no addon framework. Nothing here
is a protected call, so it works in combat.

## Members

Read straight off the LibStub table. The manifest beside this document is the same list as data.

| Name | Since | Meaning |
|---|---|---|
| `Charts:New(content, host)` | 1 | A context drawing into `content`. `host` is optional. Raises when neither `host.pool` nor `LibKa0s-Pool-1.0` is there. One per content frame, for the session |
| `Charts.K` | 1 | The layout constants. Shared across addons: read them and never write them. `LABELW` and `VALW` are the widest a bar section's text columns may be (from 6; their fixed widths before), `COLUMN_SLACK` is **Since 6**, and `TRACK_MIN`, the track a wider value column leaves, **Since 7** |
| `Charts.OTHER` | 1 | The key `StackSegments` folds a remainder under |
| `Charts.truncate(text, maxChars)` | 1 | `text` capped at `maxChars` glyphs, `"..."` among them, and whether it was cut. Counts UTF-8 glyphs, so a cut never splits one |
| `Charts.tipText(label, value)` | 1 | The hover text: the whole label and the value it encodes |
| `Charts.fitFontSize(stringWidth, maxWidth, baseSize, minSize)` | 1 | `baseSize`, shrunk only when the string overflows, never under `minSize` |
| `Charts.StackSegments(mags, order, maxSegs)` | 1 | `{ key -> magnitude }` as at most `maxSegs` segments, the rest under `OTHER`, in `order`'s order, and the total. Pure |
| `Charts.RangeScale(rows)` | 1 | A range section's two ends. Pure |
| `Charts.StripSlots(innerW, n)` | 1 | A strip's slot and column widths. Pure |
| `Charts.StripLabels(buckets, slot, innerW)` | 1 | `{ [bucket index] = x offset }` for the labels that show. Pure |
| `Charts.HeatShade(count, max, steps)` | heatmap 1 | The step, 0 to `steps` (`K.HEAT_STEPS`, 9, when nil), of a count in a grid whose largest is `max`: 0 for zero, nil or an empty grid, at least 1 for anything above zero. Pure |
| `Charts.HeatColor(level, ramp, steps)` | heatmap 1 | A step's `{ r, g, b }` on `ramp` = `{ low, mid, high }`, or nil for step 0. Pure |
| `Charts.HeatCellWidth(innerW, cols)` | heatmap 1 | A cell's width across `innerW`, the row labels' column taken off first; at least 3. Pure |
| `MAJOR`, `MINOR`, `MODULES` | 1 | As on every major |

## The host table

Every field is optional, so `Charts:New(content)` draws a working chart in Ka0s Default's look.

| Field | Shape | Left out |
|---|---|---|
| `owner` | a registered skin owner (the addon's folder name) | no skin. An owner `LibKa0s-Skin-1.0` does not know, or no Skin at all, is the same |
| `pool` | `New()`, `Acquire(pool, factory)`, `ReleaseAll(pool)` | `LibKa0s-Pool-1.0`. `Reskin` also reads a pool's `active` and `free` arrays when it has them |
| `panel` | `function(parent) -> frame` | the owner's `Panel`, else a plain `BackdropTemplate` frame. It draws the list panels; a card is the owner's `Card` whatever this is (**from 5**), and this frame only with no owner |
| `tip` | `function(owner, lines, anchor, ctx)`; `ctx` **Since 2**, the context, whose `ctx:PlaceTip(tip, owner)` places a shown tooltip | `GameTooltip`: the first line as a title in `tipTitle`, the rest in `tipBody`, wrapped, owned at `ANCHOR_NONE` and placed by `ctx:PlaceTip` (**Since 2**; the cursor before) |
| `group` | **Since 2.** The window group a mark's tooltip opens beside: a frame, a list of frames, `{ main, panels }`, or a function answering one | the group the mark sits in (`GroupOf`) |
| `hideTip` | `function()` | `GameTooltip:Hide()` |
| `colors` | a table by the names below, each `{ r, g, b[, a] }` or a function answering one | per name, the owner's token, else Ka0s Default's value |
| `fonts` | `{ label, axis, heading, divider, panelTitle, caption, figure }`, font object names | per name, `GameFontHighlightSmall`, `GameFontDisableSmall`, `GameFontNormal`, `GameFontNormalLarge`, `GameFontNormalSmall`, `GameFontDisableSmall`, `GameFontNormalHuge` |
| `palette` | a list of `{ r, g, b }`, or a function answering one, read at every draw | the owner's `chart.series`, else Ka0s Default's 21 hues. A function answering an empty list reads the same defaults |
| `text` | `function(parent, font, justify) -> FontString` | a plain FontString in that font object, and with an owner on the owner's face (`S.Font`) |
| `paint` | `function(fs, color)` | `SetTextColor` |
| `fill` | `function(texture, color, alpha)`, for flat color: tracks, rules, swatches, the axis, the mark; never a bar of data (from 3) | `SetColorTexture` |
| `barFill` | `function(texture, color, alpha)`, **the bar seam**: a bar, a stacked segment, a range bar and a strip column | the owner's `BarTexture` then `BarGloss` (from 3); with no owner, Ka0s Default's bar texture through the Skin major (from 3; `host.fill` through 2), else `SetColorTexture` |
| `onReskin` | `function(ctx)` | nothing. See *Reskin* |

### Where a look comes from

The host first, then the owner's skin, then Ka0s Default's value, field by field.

| Color | Token | Draws |
|---|---|---|
| `body` | `text.body` | a stacked or list row's default label, a range bar's mark |
| `value` | `text.value` | the value column, legend labels |
| `muted` | `text.muted` | a sublabel, axis labels, a range scale |
| `heading` | `text.heading` | headings, dividers, panel titles (a card's figure through 4) |
| `caption` | `text.muted` (from 5; `text.disabled` through 4) | a card's caption |
| `figure` | `text.highlight` | **Since 5.** a card's figure |
| `rule` | `section.rule` | a divider's rules |
| `track` | `chart.track` | a bar's track |
| `bar` | `chart.bar` | a bar or a column with no color of its own |
| `axis` | `chart.axis` | a strip's axis line |
| `tipTitle` | `gtip.title` | the default tooltip's title |
| `tipBody` | `gtip.value` | the default tooltip's lines |

## The context

`ctx.colors` and `ctx.fonts` are readable. `ctx.colors` is filled in place, so a reference a host
keeps moves with `Reskin`. `ctx.content` is the frame given to `New`.

| Member | Meaning |
|---|---|
| `ctx:Pool(name)` | The pool called `name`, made on first ask |
| `ctx:ReleaseAll()` | Park every pool made here, and forget the last section's columns (from 6). A layout pass starts here, and a pass after the first builds no frame |
| `ctx:Reskin()` | See *Reskin* |
| `ctx:paletteColor(rank)` | The palette color at 1-based `rank`, cycling |
| `ctx:paletteMap(orderedKeys)` | `{ key -> color }` by position, so a key keeps one color across charts |
| `ctx:showTip(owner, tip, anchor)` | Show a string, or lines (a title, then strings). Nothing for nil, `""` or an empty table. The anchor, handed to a host's `tip`, defaults to `ANCHOR_CURSOR_RIGHT`; the default tooltip does not read it (Since 2) |
| `ctx:PlaceTip(tip, owner)` | **Since 2.** Place a filled, shown `tip` for `owner`: beside `host.group` (else the mark's group) through `LibKa0s-Tooltip-1.0`'s `PlaceBeside`, else attached above `owner`. Answers `"right"`, `"left"`, `"above"`, `"below"` or `"attached"` |
| `ctx:acquire(pool, factory, parent)` | A pooled widget from `factory(ctx, parent or content)`, for a host's own widget in a context's pool |
| `ctx:sectionHeader(parent, title)` | A heading FontString; the renderer or the caller places it |
| `ctx:sectionDivider(parent, title)` | A centered title flanked by two rules; the caller anchors its TOPLEFT |
| `ctx:listPanel(parent, title)` | A list panel with its title |
| `ctx:strip(parent)` | A strip's frame |
| `ctx:card(parent, caption)` | A stat card, the collection's figure box: a small muted caption over a large white figure, centered, on the skin's `Card`. `{ frame, label, value, caption }` |
| `ctx:setCard(card, value, tip, maxW, color)` | Its figure, its color (`color`, for a color that means something, else `figure`, and `Reskin` keeps a caller's color), its hover (`tip`, else `caption:  value`). `maxW` shrinks an overflowing figure, and each call starts from the full size. Each call lays the caption and the figure again (from 3), so an anchor a host gave either does not outlast it |
| `ctx:placeHeader(header, y, pad)` | Place a heading at the cursor; answers the cursor under it |
| `ctx:bindBarText(bar, row, labelColor)` | A bar row's words, for a host binding a pooled row of its own |
| `ctx:placeScale(pool, y, w, pad, lo0, hi0, fmt)` | The scale line under a range section, as long as the track of the section drawn last (from 6) |
| `ctx:placeAxisLine(strip, width)` | The axis line under a strip's columns |

`parent` defaults to `ctx.content` everywhere.

### The renderers

Each answers the cursor under what it drew and skips an empty `rows`, hiding its header and leaving
the cursor. `w` is the content's width and `pad` the left and right margin. No renderer writes a
row. From 6 the three bar sections fit their label and value columns to their rows' text, at most
`K.LABELW` and `K.VALW` wide, and the track takes the rest. From 7.5.1 their last argument, `opts`, may
name a `valueW` over `K.VALW` for that section's value column, while the track keeps `K.TRACK_MIN`.

| Renderer | Rows |
|---|---|
| `ctx:renderBarSection(pool, header, rows, y, w, pad, legendPool, opts)` | `{ label, sublabel, color, labelColor, frac, value, tip }`. The longest `frac` fills the track. `color` defaults to `bar`, `labelColor` to the bar's color. A `sublabel` is a second, muted line, and every row of the section is then `K.BAR_H2` tall. With `legendPool`, a legend of the rows follows |
| `ctx:renderStackedBarSection(pool, header, rows, y, w, pad, opts)` | `{ label, sublabel, labelColor, value, tip, segments }`, a segment `{ frac, color, tip }`. Fracs are already relative to the longest row. A row draws at most `K.MAX_STACK_SEGS` |
| `ctx:renderRangeSection(pool, header, rows, y, w, pad, scalePool, fmt, opts)` | `{ label, sublabel, color, labelColor, lo, hi, mark, value, tip }`, from `lo` to `hi` with a mark at `mark` (optional), on one scale from the lowest `lo` to the highest `hi` (not 0-based). With `scalePool` and `fmt`, a line names the scale's two ends |
| `ctx:renderLegend(pool, rows, y, w, pad, x0)` | `{ label, color, value, tip }`. Chips start at `x0`, by default the left edge of the track of the section drawn last (from 6; after anything else, `K.LABELW + K.TRACK_GAP` in from `pad`), and wrap |
| `ctx:renderStrip(pool, header, strip, buckets, y, w, pad, top)` | `{ count, label, info, color }`. A column's height is `count / top`, `top` being the largest count (at least 1) when nil. A zero column is a faint stub. `info` is the hover. `Charts.StripLabels` picks the labels that show, level, in a band under the axis |
| `ctx:renderListPanel(pool, panel, rows, y, colW, pad, rightW)` | `{ name, nameColor, right, tip, onClick }`, at most `K.LIST_MAX`. `rightW` sizes the value column (48 without). Answers the panel's **height**, not a cursor. A reused row forgets the last one's click |
| `ctx:renderHeatmap(pool, header, grid, y, w, pad)` | **Since heatmap 1.** One table, not rows: *The heatmap* below. `pool` is a pool's **name**, not a pool. Answers the cursor **and** the cells |

A row's `tip` (a string, or lines) replaces the default hover, which is `Charts.tipText` of its label
and value.

### The heatmap

`y, cells = ctx:renderHeatmap("heat", header, grid, y, w, pad)`. Rows and columns are numbered from 1.
**Add nothing to `grid`; it is only read**, and what a render works out stays in the render.

| Field | Shape | Left out |
|---|---|---|
| `rows` | the row labels, `{ "Mon", ... }`, each in a column `K.HEAT_LABEL_W` (34) wide | required; an empty list hides the heading and answers `y, {}` |
| `cols` | how many columns | required; 0 is the same |
| `max` | the largest count | every cell reads as empty |
| `count` | `function(r, c) -> number` | required |
| `colLabel` | `function(c) -> string` or nil, the axis labels; nil leaves that column unlabeled | no axis labels; the band under the grid stays |
| `info` | `function(r, c, n) -> ` the cell's hover, a string or lines. Asked once a cell, while drawing | the count |
| `rowTip`, `colTip` | `function(r)`, `function(c) -> ` a label's hover, asked when the label is pointed at | no hover |
| `rowColor` | `function() -> { r, g, b }` for the row labels, read again on a reskin | `muted` |
| `ramp` | `function() -> { low, mid, high }`, read again on a reskin | the palette's 4th, 3rd and 1st colors |
| `legend` | `{ few, many, tip }`: the steps at the right end of the heading's line, between two words | no legend |

A cell is `K.HEAT_CELL_H` (15) tall with `K.HEAT_CELL_GAP` (2) round it, and as wide as `w` allows. An
empty cell is the chart's `track`; every other one is drawn through `barFill` at `K.HEAT_ALPHA` (0.95).
The cells live in the pool `pool`, the labels in `pool .. "Labels"` and the legend's steps in
`pool .. "Legend"`, all parked by `ctx:ReleaseAll()`. After a skin change the cells repaint with the
new ramp and no new render is needed.

```lua
y = ctx:renderHeatmap("heat", header, {
  rows = days, cols = 24, max = busiest,
  count = function(r, c) return byDay[r][c] or 0 end,
  colLabel = function(c) return (c - 1) % 6 == 0 and ("%02d"):format(c - 1) or nil end,
  legend = { few = L["Fewer"], many = L["More"], tip = L["Drops in an hour"] },
}, y, w, pad)
```

## Reskin

`ctx:Reskin()` refills `ctx.colors`, repaints every pooled widget on the active **and** the free
list and the chrome the context made, then calls `host.onReskin(ctx)`. What a row was bound with is
the host's data, so `onReskin` is where a host re-runs its layout. A context with an `owner` runs this
itself on the owner's `OnLooksChanged`, and its faces, panels and bar textures are recorded with the
engine, so the skin switch reaches them without a call. Any other host calls `Reskin` when its look
moves, and needs it only for colors that are functions or for a redraw through `onReskin`.

## Adopting it

Nothing is owed until a host adopts. The names are the ones both addons already call, except the
constructor, which is a colon call here (the port's `Charts.New`), and `Charts.Host`, which stays in
DPS Race.

- **Set up a host table,** in the addon's own setup seam, and fall back to its existing drawing path or
  to an empty tab when the major is absent. A host that names `owner` and nothing else has Loot
  History's look.
- **Ka0s DPS Race:** `modules/Results_InsightsCharts.lua` becomes its `Charts.Host()` section. Pass
  `barFill` for its bars of data: from 3 `fill` never draws one. Then delete the private
  port and its deviation row in that repo's `docs/ARCHITECTURE.md`.
- **Ka0s Loot History:** `modules/AnalyticsCharts.lua` moves its renderers from `Analytics:render*`
  onto a context, and `Analytics:Reskin` keeps only what is Insights' own. It stays the owner of
  `renderCharCompanion` and its row builder, which call `Charts.StackSegments` in place of
  `Analytics._charStackSegments`.

Three things a Loot History adoption sees change, all from DPS Race's owner round of 2026-10-28:

- A strip's labels are level, in a band `K.STRIP_LABEL_H` (16) tall, not rotated in one 44 tall, and a
  column may be `K.STRIP_BAR_MAX` (36) wide, not 14.
- `truncate` counts glyphs, and writes `"..."`: the ellipsis glyph is the one thing the port kept that
  `tests/test_prose.lua` refuses in a shipped file, because a skin's face may draw it as an empty box.
  `K.LABEL_MAXCHARS` is the whole string's cap, the periods among it.
- Loot History's `tests/analytics_golden.txt` pins its draw calls, so it moves with the adoption.

## What is not here

- **Row building.** What a bar means, class and quality colors, money strings, day keys, and sorting a
  map are each one addon's domain, or one line.
- **The layout pass.** A host walks its own sections, passing the cursor along.
- **Rotated axis labels,** for the reason above.
- **Line charts.** `LibKa0s-Widgets-1.0`'s `LineChart` is the time-series chart, with its own math.
- **Per-section sizes.** `K` is one set of numbers shared by every consumer, which is the point. The
  two text columns fit a section's own rows, inside those numbers. A host's one say is `opts.valueW`,
  how wide a section's value column may grow (from 7.5.1).

## Vendoring

A new major in a whole-folder re-vendor: two new files, `Charts.lua` and `ChartsRender.lua`, and two
new rows in `LibKa0s.xml` (a third of each from v1.148.0, `ChartsHeatmap.lua`). A consumer whose degradation stub does not name this major owes nothing
until it adopts. `ChartsRender.lua` is paired on the shell's minor (`__renderMinor`,
`__renderShellMinor`), as `WidgetsLineChart.lua` is on Widgets', and so is
`ChartsHeatmap.lua` (`__heatmapMinor`, `__heatmapShellMinor`).

## Consumers

None as of v1.84.0's first cut. Loot History and DPS Race adopt it at their re-vendor
(Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/M2_LIBRARY_RELEASE.md`, step 4).
