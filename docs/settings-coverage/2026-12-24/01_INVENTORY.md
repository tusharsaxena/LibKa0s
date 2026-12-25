# Settings coverage, LibKa0s: 01 inventory

The first `/dev-copilot:wow-settings-coverage` bundle for the library, run in LibKa0s mode as pilot item
PIL-COV-LK of Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/00_PLAN.md` (LibKa0s#164).

- **Standard:** Ka0s WoW Addon Standard v2.138.0 (2026-12-24), read from a clean `../WowAddonStandards`
  checkout whose HEAD `d95e280` equals `origin/master`.
- **Subject:** the working tree of `LibKa0s/` on `feat/2026-12-24-settings-release`, payload v1.141.0.
- **Phase:** 1 and 2a (research and proposal). The owner's rulings are owed. No library code changed.

In LibKa0s mode a look is reached through a library token (skinning-§4), and a size, position,
what-shows choice or behavior knob through a **spec field** the host passes when it creates the element,
or through a **composed row** one of the library's settings composers draws. The library has no settings
panel of its own. Its register is `docs/fixed-by-design.md` (options-ui-§27), which does not exist yet.

## Inputs read

| Input | What it gave |
|---|---|
| Register | None. `docs/fixed-by-design.md` does not exist, so no row counts as covered and no trigger can fire. |
| Earlier coverage bundle | None. No *later* rulings to carry forward. |
| Open issues (`gh issue list`, 15 open) | Nothing asks to change one library element. #164 is this command's own ask. #134, shared appearance settings with "Use global", is about look, which the skin already carries. #121 is a layout preview editor, not coverage. **No P1 gaps.** |
| CurseForge journal | Not applicable. The library is not a CurseForge project (#3). |
| `## Documented deviations` | The library keeps it in `CLAUDE.md` (no `docs/ARCHITECTURE.md`, per library-stack-§7). No row there allows a shape that would look like a coverage gap. |
| Vendored surfaces | LibKa0s mode reads the library itself, at v1.141.0, the working tree. |
| Completeness check | A critic's pass over the first draft found seven misses (CC-LK-1..7). Each was checked against the code and all seven hold. They are folded in here and in files 02 to 06: SC-1's apply path, the verdict surface (H1..H8, SC-51), the reorder list and the frame picker (F7..F11, SC-52, SC-53), the toast's sound channel (A48, SC-50) and the feed's `scale`, `align` and `iconSide` (A22). |
| Clients value | The library is not in the roster (`roster_clients.py`: "not in the roster"). It ships both clients. Every element below exists on both clients unless its row says otherwise. One value differs by client: the verdict decision rule, `ilvlFirst` on Retail and `scoreFirst` on WoW Forever (VerdictEvaluate.lua:26, :332; Verdict.lua:192, :219). |

## 1.1 What the player sees: the element inventory

Discovery ran the skill's three greps over `LibKa0s/*.lua` (130 files, 80,329 lines): 479 look calls,
817 size and position calls and 593 knob candidates. It also read every file-level constant table
(`lib.<NAME> = ...` and `local <NAME> = <number>`, 197 constants) and the spec fields each drawing
module reads. The hits group into the surfaces below. For each one the table names where each kind of
value comes from.

### Look (color, face, flags, shadow, texture, border, background)

Every look the library draws is resolved through the Skin major when the element has a registered
owner (`S.Color`, `S.Token`, `S.Font`, `S.Shell`, `S.ScrollBar`, `S.Divider`, the HUD getters, the
`<key>FromSkin` companions). The typed look literals left in shipped code fall into two groups:

- **Unowned fallbacks.** These are the values an element draws when no owner is registered. Each equals Ka0s
  Default's value for the token that repaints it. Examples: `Core.SKIN` (Core.lua:95), the debug
  console's scrollbar track and thumb (DebugLogWindow.lua:491, 493, repainted by `S.ScrollBar` at :615),
  the combat cover's dim and gray line (OptionsCombat.lua:396, 399, which equal the `cover.dim` and `cover.text`
  tokens in SkinDefs.lua:451 and are painted through SkinPaintExtras.lua:373), the menu palette
  (WidgetsDropdown.lua:77, repainted from `menu.*`), the autocomplete palette
  (WidgetsAutocomplete.lua:98, repainted from `menu.text` and `menu.hover`), the line chart palette
  (WidgetsLineChart.lua:91, replaced by the owner's palette from minor 4), the bar fallback
  (WidgetsBar.lua `lib.__barFallback`, pinned to Ka0s Default by tests/test_widgets_bar.lua) and the
  reorder list's palette (WidgetsReorder.lua:83..:88: `GHOST_BG`, `GHOST_TEXT`, `HANDLE_REST`,
  `HANDLE_HOVER`, `LINE_COLOR`, repainted from `list.ghostBg`, `text.accent`, `handle.rest` and
  `list.dropLine` by `skinPalette`, :93..:109).
- **White base art for tinting.** These are `SetVertexColor(1, 1, 1)` and `SetColorTexture(1, 1, 1, 1)`
  on art a later call tints (FeedRow.lua:546, OptionsTabs.lua:236, 294, SkinPaint.lua:401 and others).
  They draw no look of their own.

**Meaning colors** (callout kinds through `lib.MEANING`, the bar's `sem.*`, the test strip's
`strip.*`), **game art** (icons cropped 0.08 per skinning-§11, the cooldown art) and the **Leave classes**
(the monospace face of the debug console, chat line colors, dims and fades) are the exceptions
skinning-§9 lists. None of them is a coverage gap.

The library carries no `Kit.skinValues` rows: tests/run.lua:143 leaves that gate unset because "a library
draws no addon's surfaces". So no row in the matrix is marked `K`. The fallbacks above are covered by the token that
repaints them (`T`). That they are ungated is a side finding (03_GAP_LIST.md).

### Size, position and what shows, by surface

| Surface | Module | What the host can pass (spec field or composed row) | Literals left in the library |
|---|---|---|---|
| Call-out (the big word and countdown) | Callout.lua, CalloutSettings.lua | Composed rows: font, size (`lib.SIZE_MIN`..`lib.SIZE_MAX`), outline, shadow and offsets, glow (on, color, class color, intensity, thickness, offsets), anim, hold, voice, channel, speak-from, TTS, texts, mutes, unlock and position (`point`) | width 900 (Callout.lua:192), height factor 1.5 (:243), end fade 0.25 s (:244), handle gap 2 (:245), tag line at 0.45 of the word (:247), countdown at most 20 (:168), strata `FULLSCREEN` (:191) |
| Toast | Toast.lua | `d.duration`, `d.scale`, `d.sound`, `d.soundKit`, `d.soundFile`, `d.stack`, `d.stackGrow`, `d.stackGap`, `d.maxQueue`, `d.draggable`, `d.getPosition`, `d.setPosition`, `d.defaultPosition`, `d.width`, `d.height`, `d.build` (all content), `d.owner` | no opacity at all (the frame is never given an alpha); sound channel `"Master"` (:409, :416); resume floor 1 s (:87); close inset 4 (:88); hover poll 0.2 s (:89); fallback duration 8 s (:78), queue 5 (:79), point TOP -160 (:81), stack gap 6 (:84) |
| Feed (stacked rows) | Feed.lua, FeedModel.lua, FeedRow.lua | `layout.shown`, `layout.width`, `layout.grow`, `layout.rowHeight`, `layout.padding`, `layout.gap`, `layout.iconSize`, `layout.align`, `layout.iconSide`, `layout.countEdge`, `layout.scale` (FeedModel.lua:191..:194; the scale is set on the container, Feed.lua:333), slot and nudge; `motion.enter`, `enterTime`, `hold`, `fadeTime`, `mergeWindow`, `exit`, `exitTime`, `pulse`, `smooth`, `pin`, `rightDismiss`; style: bar height (1..12), bar position, direction, badge, title, sub, count and prefix styles; `d.strata`, `d.maxQueue` | no whole-feed opacity; slot inset 20 px (Feed.lua:113); pulse 0.6 s (:120); slide 0.15 s (:121); drop fade 0.2 s (:122); at most 10 rows (:107) |
| Waypoint arrow | WaypointArrow.lua, WaypointArrowSettings.lua | Composed rows: style, skin colors, far and near colors, scale, font group, text position, show label, distance units, lock, X and Y offset. Spec: `arrive`, `near`, `far` (yards), `strata`, `point`, `menuItems`, `format`, `label`, `icon` | no opacity row (the frame shows and hides through the fader, `W.FadeShow`/`W.FadeHide` at :880, :896, which end at the fader's resting alpha); label alpha 0.6 while no distance shows (:168); compact units from 1000 yd (:125); measure throttle 0.03 s (:152); art box and hit padding (:98..:104) |
| Glow | Glow.lua | Every LibCustomGlow knob and `color` (the host's whole config), owner's `glow.color` | none; the library deliberately sets no defaults |
| Bar | WidgetsBar.lua | `W.BarStyle(key, overrides)`: height, fontSize, textAnchor, border (show, style, size, from skin), gloss from skin, alpha, reverse, segmented, showTimer, spark, the text `template`, every color as a token name | timer width 38 (`lib.BAR.TIMER_W`), timer redraw 0.2 s (`TIMER_TICK`), fill inset 1 (:65) |
| Charts (bars, strips, ranges, lists, cards) | Charts.lua, ChartsRender.lua | The data, the fonts, the owner | the `lib.K` layout table (Charts.lua:113..:139): bar heights, gaps, columns 108 and 92 px, label caps 16 and 13 glyphs, list at most 10 rows, card height |
| Line chart | WidgetsLineChart.lua | series, x and y ranges, markers, hover, font, owner palette | `lib.LINE_CHART` (:91): margins 52, 8, 8, 18; 2 px per point; fill opacity 0.25; dash 4 and gap 3; 5 y ticks and 6 x ticks |
| Tooltip blocks | TooltipBlock.lua, TooltipBlockRoles.lua | The host's lines and roles, `token`, `colorOf`, `inset`, `side`, `point` | role size steps +2, +1, 0, -1 over the tooltip's font (`lib.SIZES`); rule inset 8; band inset 4 and padding 2 |
| Tooltip placement | Tooltip.lua | `place`, `prefer`, `follow`, `rect`, `comparisons` | gap 2 px from the owner (:114) |
| Launcher (LDB and minimap) | Launcher.lua | `onTooltipShow` (all tooltip content), `extraEntries`, `icon`, `label`, the LibDBIcon minimap hide that hosts expose | at most 2 extra menu entries (:179) |
| Test strip, drag handle, drag place, window header, footer | Widgets.lua, WidgetsDragHandle.lua, WidgetsDragPlace.lua, WidgetsHeader.lua | label, label font, marks, `place.snap.radius`, header extras, badge | strip height; drag handle 18 high with its mark geometry (`lib.DRAG_HANDLE`); header sizes (`lib.HEADER`); footer 24, pad 8, grip 22 (Widgets.lua:707); snap glow 3 px and drag throttle 0.05 s (`lib.DRAG_PLACE`) |
| Window shell | Core.lua | `skin`, `applySkin`, owner | close button 18 with 12 art (:258), resize grip 16 (:667) |
| Debug console | DebugLogWindow.lua, DebugLog.lua | `fontSize` (default 10), font, labels and tips, the footer callbacks; the player drags and resizes it | title 30, footer 24, bar 8, pad 6, button widths, at least 4 lines (:131..:173); buffer 3000 lines (DebugLog.lua:90); diagnostics caps 1200 lines and 40 per list |
| Copy window | WidgetsCopyWindow.lua | `width`, `height`, `editWidth`, `font`, `fontSize`, `anchorTo` | title 30, scroll bottom 18 |
| Export window and chat export | ExportWindow.lua, ExportChat.lua, Export.lua | formats, rows, labels, chat channels, `strata` | `lib.WINDOW` geometry (:102); chat pacing 0.3 s, 5 a batch, 1 s between batches, 255 bytes (ExportChat.lua:88..:92); job sizes |
| Perf panel, Sim panel | PerfPanel.lua, SimPanel.lua, SimPanelRender.lua | scenarios, slash, `d.ring` (captures kept, default 10), `d.stepDelay` (default 2 s, the host's *Simulation step delay* row) | column and title geometry; float spot 420 and center -320; locked dot alpha 0.35 |
| Icon browser, icon chooser, first-run skin picker | IconBrowser*.lua, OptionsIconChooser.lua, OptionsSkinPicker*.lua | `width`, `height`, title, tabs and sources | search offset, preview 44, label 18, swatch 10, height share 0.75 |
| Options chrome | Options*.lua | Every row is the host's schema; the composers emit the composed rows | nav rail 120 and entry 20, tab insets, drawer header 26, gutter 20 and the rest of the layout constants options-ui-§8 states exactly; media picker preview face 12 and play mark 14 |
| Reorder list (drag a row to a new place) | WidgetsReorder.lua | the host's rows, `owner` (the skin), the row box dim pair | ghost 300 x 30 at alpha 0.9 with an 18 px icon (:186, :190, :198), strata `TOOLTIP` (:185); insertion line 3 px (:333); handle gutter 30 and box edge 1 (`lib.ROW_BOX`, :168..:169) |
| Frame picker overlay | WidgetsFramePick.lua | `owner`, `edge` (the outline's token, default `sem.info`), `spec.L` words | `lib.FRAME_PICK` (:73..:75): outline edge 2, label 16 from the cursor, strata `TOOLTIP`, walk 32 hops |
| Verdict (loot judgment) | Verdict.lua, VerdictEvaluate.lua, VerdictSettings.lua | Composed rows (VerdictSettings.lua:186..:199): *Score with*, *Sidegrade band* (0..20, default 0), *Compare against items in my bags*, *Protect heirlooms*, *Stat weights*, *Unwanted item types*; host config `verdictMode` (Verdict.lua:50) | score tie margin 1% of the worn score (`SCORE_TIE`, VerdictEvaluate.lua:319), used under `scoreFirst` only |
| Search, autocomplete, id suggest, dropdown menu | WidgetsSearchBox.lua, WidgetsAutocomplete.lua, OptionsIdSuggest.lua, WidgetsDropdown.lua, WidgetsVirtualList.lua | `opts.wheel` (rows per wheel notch, default 3), list contents | search debounce 0.15 s; autocomplete at most 8 rows, 18 px rows, 1 character to start, 0.15 s debounce; id suggest 10 rows, 2 characters, 0.1 s debounce, index cap 2000 |
| Loading indicator | WidgetsLoading.lua | `text`, `anchor` | "Loading..." 8 px from the top |
| Chat lines | Slash.lua, DebugLog.lua, Stepper.lua (Announce), ExportChat.lua | Announce: the host's `print`, `enabled()` (its per-addon load-notice setting) and `L`; Slash: the host's verbs and words | line shapes slash-commands and debug-logging fix |

### Internal geometry of a complex window (options-ui-§25's carve-out)

These are marked as geometry and may stay fixed: the `lib.K` chart layout, the line chart's margins and
ticks, the tooltip block's insets, the debug console's, export window's, perf panel's, sim panel's,
icon browser's and skin picker's inner layout, the window header, footer and drag handle geometry, the
reorder list's drag chrome (ghost, insertion line, handle gutter), the frame picker's outline and label
offset, and the options chrome's constants (which options-ui-§8 fixes outright). A window's **own** size, position,
scale and opacity are not geometry. Size and position are covered for each tool window (resize grip,
drag, `width` and `height` spec fields). **Scale is reachable on none of them** (SC-7).

## 1.2 What the library decides: the knob inventory

Of the 593 knob-pattern hits, most are loop bounds, API constants, minor gates (`NEEDS_*`) and
indices. The knobs a player could reasonably want different are listed here.

| Knob | Where | Value today | Unit | Path | Control today |
|---|---|---|---|---|---|
| Toast duration | Toast.lua:78 | 8 (fallback) | seconds | toast lifetime | `L:Toast.duration` |
| Toast stack, grow, gap | Toast.lua:84 | 1, DOWN, 6 | count, px | toast layout | `L:Toast.stack/stackGrow/stackGap` |
| Toast resume floor after hover | Toast.lua:87 | 1 | seconds | hover pause | `—` |
| Toast hover poll | Toast.lua:89 | 0.2 | seconds | `watchLeave` | `—` (internal) |
| Toast sound | Toast.lua | host | kit id or file | Show | `L:Toast.sound/soundKit/soundFile` |
| Toast sound channel | Toast.lua:409, :416 | Master | sound channel | `playSound` | `—` (the call-out's sound has `channel`, Callout.lua:186, :210) |
| Call-out hold | Callout.lua:210 | 1.5 | seconds | each call-out | composed row `hold` |
| Call-out end fade | Callout.lua:244 | 0.25 | seconds | end of hold | `—` |
| Call-out voice, channel, speak-from, TTS | Callout.lua:211..:213 | male-arena-john, Master, 5, off | | countdown | composed rows |
| Call-out longest countdown | Callout.lua:168 | 20 | count | countdown | `—` (the voice packs record 1..20) |
| Feed enter, hold, fade, merge window | Feed.lua:116..:119 | 0.25, 5, 1, 3 | seconds | row life | `L:Feed.motion.*` |
| Feed merge pulse, slide, drop fade | Feed.lua:120..:122 | 0.6, 0.15, 0.2 | seconds | row motion | `—` |
| Feed queue | Feed.lua:105 | 10 | payloads | frozen or held | `L:Feed.maxQueue` |
| Waypoint arrival, near and far edges | WaypointArrow.lua:151 | 5, 30, 300 | yards | arrival and color blend | `L:WaypointArrow.arrive/near/far` |
| Waypoint compact units from | WaypointArrow.lua:125 | 1000 | yards | distance text | `—` |
| Waypoint measure throttle | WaypointArrow.lua:152 | 0.03 | seconds | OnUpdate | `—` (internal, hot) |
| Bar timer redraw | WidgetsBar.lua (`TIMER_TICK`) | 0.2 | seconds | timer | `—` (internal, hot) |
| Snap reach (opt-in) | WidgetsDragPlace.lua:106 | 24 | UIParent units | drag drop | `L:Widgets.place.snap.radius` |
| Wheel rows per notch | WidgetsVirtualList.lua:68 | 3 | rows | wheel | `L:Widgets.opts.wheel` |
| Search and suggest debounce | WidgetsSearchBox.lua:151, WidgetsAutocomplete.lua:98, OptionsIdSuggest.lua:57 | 0.15, 0.15, 0.1 | seconds | typing | `—` |
| Suggestion rows and minimum characters | WidgetsAutocomplete.lua:98, OptionsIdSuggest.lua:49..:51 | 8 and 1; 10 and 2 | rows, characters | typing | `—` |
| Simulation step delay | SimTimeline.lua:107 | 2 | seconds | sim steps | `L:Sim.stepDelay` (the host's *Simulation step delay* row) |
| Perf captures kept | Perf.lua:58 | 10 | captures | ring | `L:Perf.ring` |
| Load notice on or off | Stepper.lua (Announce) | host | | login | `L:Stepper.Announce.enabled` |
| Load notice linger | Stepper.lua:560 | 3 | seconds | summary | `—` |
| Idle load delay | Stepper.lua:381 | 5 | seconds | after login | `—` |
| Step budget | Stepper.lua:73 | 5 | ms | every stepped job | `n/a` (performance-§13 fixes the budgets) |
| Frame budgets | DebugLogTiming.lua:57 | 16, 50, 16, 5 | ms | timing | `n/a` (performance-§13) |
| Debug buffer | DebugLog.lua:90 | 3000 | lines | logging | `—` |
| Diagnostics report caps | DebugLogDiagnostics.lua:92, :96 | 1200, 40 | lines | report | `—` |
| Chat export pacing | ExportChat.lua:88..:92 | 0.3, 5, 1.0, 255 | s, lines, s, bytes | chat send | `—` (server throttle) |
| Window fade in and out | WidgetsFade.lua:72 | on, 0.2, 0.2 | seconds | every window | `L:Widgets.FadeRows` (options-ui-§24's *Window* tab) |
| Skin picker lock wake, color throttle, sim gate poll | OptionsSkinPicker.lua:238, OptionsWidgets.lua:116, SimTimeline.lua:105 | 0.25, 0.05, 0.25 | seconds | internal | `—` (internal) |
| Sim crowd | Sim.lua:505 | 64 | people | sample crowd | `—` |
| Launcher extra menu entries | Launcher.lua:179 | 2 | entries | options menu | `—` |
| Verdict scorer | VerdictSettings.lua:114, :187 | auto | auto, pawn, weights, none | every verdict | `L:Settings.scorer` (*Score with*) |
| Verdict sidegrade band | VerdictSettings.lua:116, :165, :189 | 0 (0..20 step 1) | item levels | every verdict | `L:Settings.sidegradeBand` (*Sidegrade band*) |
| Verdict compare owned, heirloom protection | VerdictSettings.lua:117..:118, :192..:195 | off, on | | every verdict | `L:Settings.compareOwned/heirloomProtect` |
| Verdict stat weights, unwanted item types | VerdictSettings.lua:115, :119, :196..:199 | empty maps | per spec | every verdict | `L:Settings.weights/undesired` (*Stat weights*, *Unwanted item types*) |
| Verdict decision rule | VerdictEvaluate.lua:26, :332; Verdict.lua:192, :219 | `ilvlFirst` on Retail, `scoreFirst` on Forever | | every verdict | `L:Verdict.config.verdictMode` (host config, Verdict.lua:50; no composed row) |
| Verdict score tie margin | VerdictEvaluate.lua:319 | 0.01 | share of the worn score | `scoreFirst` only | `—` |

## 1.4 The settings already there

The library's composed rows are the settings a host draws. Checked against options-ui-§26 to §30 as if
new. These rules bind only settings added after v2.138.0, so everything here is a **side finding**, reported
and left alone:

- **Call-out *Look* density.** The main *Look* section emits 10 rows (CalloutSettings.lua:399..:414)
  and the glow subsection 9 (:376..:391). The main section is 2 under options-ui-§34's soft ceiling of 12.
  Two new rows (SC-4, SC-5) would put it at the ceiling, and SC-6 would pass it (05_MOCKUPS.md).
- **Units in labels.** The waypoint *Arrow scale* tip states its range in words ("0.5 to 2",
  WaypointArrowSettings.lua:71) and the label carries no unit. A scale is unitless, so this is
  compliant. Recorded so the review does not re-check it.
- **Smoke rows.** The library has no `docs/smoke-tests.md` (library-stack-§7). Composed rows are
  smoke-tested in each consumer. A library Phase 2 owes its smoke rows to the consumers that adopt the
  new field. It does not owe them here.
- **Hot-path reads.** The waypoint arrow resolves its look on apply, not per measure. The bar's timer
  reads its style once per `ApplyStyle`. The feed reads `layout` and `motion` once into the model
  (FeedModel.lua:181..:203). No composed or spec value is walked per frame.
- **Scope.** Every composed row writes through the host's `get` and `set`, so the host decides its
  scope. No library row stores anything itself. `Role`'s per-character override is the one per-character
  value, and it is an owner ruling (Role.lua header).

## 1.6 The baseline

Run once, output in the session scratchpad, nothing written into the repo.

| Gate | Command | Result |
|---|---|---|
| Lint | `ka0s-bounded luacheck .` | 0 warnings / 0 errors in 574 files |
| Suite, Retail profile | `ka0s-bounded lua tests/run.lua` | 7140 passed, 0 failed, 4 skipped (7144). The skips are the declined `test_prose`, the diagnostics opt-out case, `Kit.skinValues` unset, and no root TOC. |
| Suite, Forever profile | `KA0S_KIT_CLIENT=forever ka0s-bounded lua tests/run.lua` | 7140 passed, 0 failed, 4 skipped (7144) |
| Perf | the suite's perf files (`tests/perf.lua`, `perf_export.lua`, `perf_recipes.lua`, `perf_widgets.lua`) run inside the suite | inside their ceilings (no failure) |

The baseline is green. Phase 2 is not blocked on it.
