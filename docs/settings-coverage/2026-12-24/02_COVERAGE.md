# Settings coverage, LibKa0s: 02 coverage matrix and standards check

Marks follow the skill. In LibKa0s mode, `L:<major>.<field>` covers both a spec field the host passes and
a composed row the library's composer draws. The library has no `R` marks because it has no schema of its
own. It has no `K` marks because `Kit.skinValues` is unset here (01_INVENTORY.md). It has no `F` marks
because there is no register yet. It has no `/` marks because no library value is reachable only by a slash
verb. Kinds: **look**, **size** (size, position, scale, opacity), **shows** (what shows), **geometry**
(inside a complex window), **behavior**. `hot` marks a value read on a hot path.

Every row exists on both clients. One value differs by client: the verdict decision rule (H8), `ilvlFirst` on
Retail and `scoreFirst` on WoW Forever. The score tie margin (H7) is read only under `scoreFirst`, so by
default only Forever reaches it, though a host on either client may name that mode (Verdict.lua:50).

## A. HUD displays

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| A1 | Call-out word: face, outline, shadow, colors, glow color | Callout.lua:199 | skin through companions | look | T:`hud.font`/`hud.outline`/`glow.color`/`sem.*` (`fontShadowFromSkin`, `numberColorFromSkin`, `glowColorFromSkin`) | |
| A2 | Call-out word size | Callout.lua:200 | 96 | size | L:Callout.size (composed, 32..200) | |
| A3 | Call-out position | Callout.lua:209 | CENTER 0, 180 | size | L:Callout.point (unlock and drag) | |
| A4 | Call-out shadow offsets, glow intensity, thickness, offsets | Callout.lua:201..:207 | 1, 1; 1, 1, 1, -1 | size | L:Callout.shadowX/shadowY/glow* (composed) | |
| A5 | Call-out animation and hold | Callout.lua:210 | slam, 1.5 s | behavior | L:Callout.anim/hold (composed) | |
| A6 | Call-out end fade | Callout.lua:244 | 0.25 s | behavior | — | |
| A7 | Call-out tag line size | Callout.lua:247 | 0.45 of the word | size | — | |
| A8 | Call-out frame width and height factor | Callout.lua:192, :243 | 900 px, 1.5 | geometry | — | |
| A9 | Call-out opacity | Callout.lua:735 | 1 | size | — | |
| A10 | Call-out texts, mutes, voice, channel, speak-from, TTS | Callout.lua:211..:216 | stock | shows | L:Callout.texts/muted/voice/channel/speakFrom/tts* (composed) | |
| A11 | Call-out longest countdown | Callout.lua:168 | 20 | behavior | — | |
| A12 | Call-out strata | Callout.lua:191 | FULLSCREEN | size | n/a (frame-layering fixes the tier) | |
| A13 | Toast look (shell, close mark) | Toast.lua via Core.ApplySkin | owner's skin | look | T:`S.Shell` with `noTopBar` | |
| A14 | Toast duration, scale, sound | Toast.lua:78 | 8 s, 1, host | behavior | L:Toast.duration/scale/sound/soundKit/soundFile | |
| A15 | Toast position | Toast.lua:81 | TOP 0, -160 | size | L:Toast.getPosition/setPosition/defaultPosition (drag) | |
| A16 | Toast stack, grow, gap, queue | Toast.lua:79, :84 | 1, DOWN, 6, 5 | size | L:Toast.stack/stackGrow/stackGap/maxQueue | |
| A17 | Toast content | Toast.lua `d.build` | host | shows | L:Toast.build | |
| A18 | Toast opacity | Toast.lua (never set) | 1 | size | — | |
| A19 | Toast resume floor after hover | Toast.lua:87 | 1 s | behavior | — | |
| A20 | Toast close mark inset, hover poll | Toast.lua:88, :89 | 4 px, 0.2 s | geometry | — | |
| A21 | Feed look: row ground, edge, title, sub, count, badge, bar | FeedRow.lua | skin tokens and style | look | T:feed style tokens through `d.owner` | |
| A22 | Feed rows shown, width, row height, padding, gap, icon size, align, icon side, scale, grow, slot, nudge | FeedModel.lua:181..:194 | 5, 320, 48, 6, 5, 36, left, left, 1 | size | L:Feed.layout.* (`scale`, `align`, `iconSide` at FeedModel.lua:191..:194) | |
| A23 | Feed life bar height, position, direction | FeedModel.lua:158 | 2 px, bottom | size | L:Feed.style.barHeight/barPosition/barDirection | |
| A24 | Feed enter, hold, fade, merge window, exit, pulse on or off | FeedModel.lua:198..:203 | 0.25, 5, 1, 3 s | behavior | L:Feed.motion.* | |
| A25 | Feed opacity | Feed.lua (never set) | 1 | size | — | |
| A26 | Feed merge pulse, slide, drop fade timings | Feed.lua:120..:122 | 0.6, 0.15, 0.2 s | behavior | — | |
| A27 | Feed slot inset from the screen edge | Feed.lua:113 | 20 px | size | — | |
| A28 | Feed most rows | Feed.lua:107 | 10 | behavior | — | |
| A29 | Waypoint arrow look: style, far and near colors, font group | WaypointArrow.lua:132 | raised, skin colors | look | T:`text.accent`/`sem.good`/`hud.font` (`useSkinColors`, `fontFromSkin`, `fontColorFromSkin`, `fontShadowFromSkin`) | |
| A30 | Waypoint arrow scale, font size, text position, label, distance units, X and Y | WaypointArrow.lua:136..:142 | 1, 12, BELOW, off, yards, 0, 200 | size | L:WaypointArrow.scale/fontSize/textPosition/showLabel/distanceUnits/x/y (composed) | |
| A31 | Waypoint arrow opacity | WaypointArrow.lua:880, :896 (no row; `W.FadeShow`/`W.FadeHide` end at the fader's resting alpha, WidgetsFade.lua:383, :409) | 1 | size | — | |
| A32 | Waypoint arrival, near and far edges | WaypointArrow.lua:151 | 5, 30, 300 yd | behavior | L:WaypointArrow.arrive/near/far | hot |
| A33 | Waypoint label dim while no distance | WaypointArrow.lua:168 | 0.6 | size | — | |
| A34 | Waypoint compact units threshold | WaypointArrow.lua:125 | 1000 yd | shows | — | |
| A35 | Waypoint measure throttle | WaypointArrow.lua:152 | 0.03 s | behavior | — | hot |
| A36 | Waypoint menu items | WaypointArrow.lua:165 | five stock items | shows | L:WaypointArrow.menuItems | |
| A37 | Glow: style, color, every knob | Glow.lua | host's knobs | look | L:Glow.knobs (color falls back to T:`glow.color`) | |
| A38 | Bar fill, background, border, text, gloss | WidgetsBar.lua:85 | tokens | look | T:`bar.fill`/`bar.bg`/`bar.border`/`hud.text` (`borderFromSkin`, `glossFromSkin`) | |
| A39 | Bar height, font size, text anchor, opacity, reverse, segmented, timer, spark, template | WidgetsBar.lua:85 | presets | size | L:Widgets.BarStyle overrides | |
| A40 | Bar timer width, redraw, fill inset | WidgetsBar.lua:70..:71, :65 | 38 px, 0.2 s, 1 px | geometry | — | hot |
| A41 | Test strip look | Widgets.lua | `strip.test`, `strip.sim` | look | T:`strip.*` (meaning) | |
| A42 | Test strip height | Widgets.lua:350 | strip height | geometry | — | |
| A43 | Drag handle look and label font | WidgetsDragHandle.lua | skin | look | T plus L:Widgets.labelFont | |
| A44 | Drag handle geometry | WidgetsDragHandle.lua:183 | 18 high, marks | geometry | — | |
| A45 | Snap reach (opt-in) | WidgetsDragPlace.lua:106 | 24 | behavior | L:Widgets.place.snap.radius | |
| A46 | Snap glow width, drag throttle | WidgetsDragPlace.lua:106 | 3 px, 0.05 s | geometry | — | hot |
| A47 | Loading indicator text and spot | WidgetsLoading.lua:45, :49 | "Loading...", 8 px | shows | L:Widgets.text/anchor (text); spot — | |
| A48 | Toast sound channel | Toast.lua:409, :416 | Master | behavior | — | |

## B. Charts

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| B1 | Chart colors, fonts | Charts.lua, ChartsRender.lua | owner's skin | look | T:chart and `text.*` tokens through the owner | |
| B2 | Chart layout table (bar heights, gaps, columns, strips, ranges, cards) | Charts.lua:113..:139 | `lib.K` | geometry | — | |
| B3 | Chart label and legend caps | Charts.lua:134..:135 | 16, 13 glyphs | geometry | — | |
| B4 | Chart list rows | Charts.lua:129 | at most 10 | shows | — | |
| B5 | Line chart colors | WidgetsLineChart.lua:91 | owner palette | look | T:the owner's chart palette (minor 4) | |
| B6 | Line chart margins, ticks, px per point | WidgetsLineChart.lua:92..:93 | 52, 8, 8, 18; 5 and 6 ticks; 2 | geometry | — | |
| B7 | Line chart fill opacity, dash, gap | WidgetsLineChart.lua:93 | 0.25, 4, 3 | look | — | |
| B8 | Line chart series, ranges, markers | WidgetsLineChart.lua | host | shows | L:Widgets.LineChart series/x/y/markers | |

## C. Tooltips and the launcher

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| C1 | Tooltip block lines, roles, colors | TooltipBlock.lua | host lines, skin tokens | look | T:`divider`/`list.header.bg`/role tokens; L:TooltipBlock.token/colorOf | hot |
| C2 | Tooltip block contents | TooltipBlock.lua | host | shows | L:TooltipBlock (the host's lines) | hot |
| C3 | Tooltip block role size steps | TooltipBlockRoles.lua:76 | +2, +1, 0, -1 | size | — | hot |
| C4 | Tooltip block rule inset, band inset and padding | TooltipBlock.lua:90, TooltipBlockRoles.lua:97..:98 | 8, 4, 2 | geometry | — | |
| C5 | Tooltip placement side and follow | Tooltip.lua | host | size | L:Tooltip.place/prefer/follow | |
| C6 | Tooltip gap from its owner | Tooltip.lua:114 | 2 px | geometry | — | |
| C7 | Launcher tooltip content | Launcher.lua | host | shows | L:Launcher.onTooltipShow | |
| C8 | Launcher minimap button shown | Launcher.lua (LibDBIcon) | host | shows | L:Launcher.minimap (the host's hide row) | |
| C9 | Launcher extra menu entries | Launcher.lua:179 | at most 2 | shows | — | |

## D. Tool windows

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| D1 | Window shell look (ground, edge, title, scrollbar, divider) | Core.lua:95, SkinPaint*.lua | Core.SKIN fallback, owner's skin | look | T:`S.Shell`/`S.ScrollBar`/`S.Divider` | |
| D2 | Window fade in and out | WidgetsFade.lua:72 | on, 0.2, 0.2 s | behavior | L:Widgets.FadeRows (options-ui-§24) | |
| D3 | Window close button and grip size | Core.lua:258..:259, :667 | 18 and 12, 16 | geometry | — | |
| D4 | Window header and footer geometry | WidgetsHeader.lua:149, Widgets.lua:707 | header sizes; 24, 8, 22 | geometry | — | |
| D5 | Tool window scale (console, copy, export, perf, sim, icon browser) | each window | 1 | size | — | |
| D6 | Tool window position | each window | drag | size | n/a (the player drags it; the client's layout cache keeps a dragged frame, Core.lua:652) | |
| D7 | Debug console size | DebugLogWindow.lua | resize grip | size | n/a (the player resizes it) | |
| D8 | Debug console font size and face | DebugLog.lua:237 | 10, monospace | size | L:DebugLog.fontSize/font (the face is skinning-§9's Leave class) | |
| D9 | Debug console inner geometry | DebugLogWindow.lua:131..:173 | 30, 24, 8, 6, 42, 40, 18; at least 4 lines | geometry | — | |
| D10 | Debug buffer | DebugLog.lua:90 | 3000 lines | behavior | — | |
| D11 | Diagnostics report caps | DebugLogDiagnostics.lua:92, :96 | 1200, 40 | behavior | — | |
| D12 | Copy window size and font | WidgetsCopyWindow.lua | host | size | L:Widgets.width/height/font/fontSize | |
| D13 | Copy window inner geometry | WidgetsCopyWindow.lua:102, :210 | 18, 30 | geometry | — | |
| D14 | Export window rows, formats, labels | ExportWindow.lua | host | shows | L:Export.rows/formats/label/chat | |
| D15 | Export window geometry | ExportWindow.lua:102 | `lib.WINDOW` | geometry | — | |
| D16 | Chat export pacing | ExportChat.lua:88..:92 | 0.3 s, 5, 1.0 s, 255 bytes | behavior | — | |
| D17 | Perf panel and sim panel inner geometry | PerfPanel.lua:60..:66, SimPanel.lua:175..:183, SimPanelRender.lua:88..:97 | columns, title 30 | geometry | — | |
| D18 | Sim panel locked-step dim | SimPanelRender.lua:95 | 0.35 | look | — | |
| D19 | Perf captures kept | Perf.lua:58 | 10 | behavior | L:Perf.ring | |
| D20 | Simulation step delay | SimTimeline.lua:107 | 2 s | behavior | L:Sim.stepDelay (the host's options-ui-§21 row) | |
| D21 | Sim crowd | Sim.lua:505 | 64 | behavior | — | |
| D22 | Icon browser size | IconBrowserWindow.lua | host | size | L:IconBrowser.width/height | |
| D23 | Icon browser, icon chooser, skin picker inner geometry | IconBrowser.lua:173, OptionsIconChooser.lua:90, OptionsSkinPicker.lua:220..:232 | -6, 44, 18, 10, 0.75 | geometry | — | |

## E. Options chrome

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| E1 | Settings page look (rail, tabs, drawer, header, scroll, media pickers, combat cover) | Options*.lua, SkinPaint*.lua | skin under the Scope | look | T:the owner's skin, *Ignore settings panel* (skinning-§3) | |
| E2 | Rail, tab, drawer, header, gutter constants | OptionsNav.lua:60..:68, OptionsTabs.lua:178..:193, OptionsDrawer.lua:53..:69, OptionsScroll.lua:72 | options-ui-§8 values | geometry | n/a (options-ui-§8 states them exactly) | |
| E3 | Muted tab opacity | OptionsTabs.lua:186 | 0.5 | look | n/a (options-ui-§13's muted tab) | |
| E4 | Media picker row preview face and play mark | OptionsMedia.lua:93..:98 | 12, 14, tint 0.65 | geometry | — | |
| E5 | Every host row | the host's schema | host | shows | L:Options (the host's rows) | |
| E6 | Composed groups (font, border, bar, fade, master, keybinds, skin tab) | OptionsCompose*.lua, OptionsAppearance.lua, OptionsKeybinds.lua | composed | shows | L:Options.FontGroup/BorderGroup/BarGroup/FadeRows/MasterRows | |

## F. Inputs, lists and menus

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| F1 | Menu, autocomplete, search box look | WidgetsDropdown.lua:77, WidgetsAutocomplete.lua:98, WidgetsSearchBox.lua | skin `menu.*` | look | T:`menu.text`/`menu.textSel`/`menu.hover` | |
| F2 | Search box debounce | WidgetsSearchBox.lua:151 | 0.15 s | behavior | — | |
| F3 | Autocomplete rows, row height, minimum characters, debounce | WidgetsAutocomplete.lua:98..:99 | 8, 18, 1, 0.15 s | behavior | — | |
| F4 | Id suggest rows, minimum characters, debounce, index cap | OptionsIdSuggest.lua:49..:57 | 10, 2, 0.1 s, 2000 | behavior | — | |
| F5 | Wheel rows per notch | WidgetsVirtualList.lua:68 | 3 | behavior | L:Widgets.opts.wheel | |
| F6 | Internal polls (skin picker lock wake, color throttle, sim gate poll) | OptionsSkinPicker.lua:238, OptionsWidgets.lua:116, SimTimeline.lua:105 | 0.25, 0.05, 0.25 s | behavior | — | |
| F7 | Reorder list look: handle at rest and hover, insertion line, ghost ground, text and icon, row box | WidgetsReorder.lua:93..:109, SkinDefs.lua:272, :442 | skin tokens | look | T:`handle.rest`/`text.accent`/`list.dropLine`/`list.ghostBg`/`list.ghostIcon`/`list.box*`/`gtip.value` | |
| F8 | Reorder list drag chrome: ghost size, opacity and icon, insertion line, handle gutter, box edge | WidgetsReorder.lua:186, :190, :198, :333, :168..:169 | 300 x 30, 0.9, 18 px; 3 px; 30 px, 1 px | geometry | — | |
| F9 | Frame picker outline, name and hint colors | WidgetsFramePick.lua:200..:212 | `sem.info`, `text.accent`, `cover.text` | look | T:`sem.info`/`text.accent`/`cover.text`, and L:FramePick.edge (the outline's token) | |
| F10 | Frame picker outline thickness and label offset | WidgetsFramePick.lua:74 | 2, 16 | geometry | — | |
| F11 | Frame picker strata | WidgetsFramePick.lua:74, :298 | TOOLTIP | size | n/a (frame-layering: it must sit over the picked frame's own GameTooltip) | |

## G. Chat lines and load-time work

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| G1 | Slash and debug chat lines | Slash.lua, DebugLog.lua | standard shapes | shows | n/a (slash-commands and debug-logging fix the lines) | |
| G2 | Load notice on or off, words | Stepper.lua:519..:528 | host | shows | L:Stepper.Announce.enabled/L | |
| G3 | Load notice linger | Stepper.lua:560 | 3 s | behavior | — | |
| G4 | Idle load delay | Stepper.lua:381 | 5 s | behavior | — | |
| G5 | Step budget and frame budgets | Stepper.lua:73, DebugLogTiming.lua:57 | 5 ms; 16, 50, 16, 5 ms | behavior | n/a (performance-§13 fixes the budgets) | |
| G6 | Icon crop | CoreIcon.lua:45 | 0.08 | look | n/a (skinning-§11 fixes it) | |

## H. Verdict (loot judgment)

| # | Element | Where | Today | Kind | Control | |
|---|---|---|---|---|---|---|
| H1 | Score with | VerdictSettings.lua:114, :187 | auto | behavior | L:Settings.scorer (composed, *Score with*) | |
| H2 | Sidegrade band | VerdictSettings.lua:116, :165, :189 | 0 item levels (0..20 step 1) | behavior | L:Settings.sidegradeBand (composed, *Sidegrade band*) | |
| H3 | Compare against items in my bags | VerdictSettings.lua:117, :192 | off | behavior | L:Settings.compareOwned (composed) | |
| H4 | Protect heirlooms | VerdictSettings.lua:118, :194 | on | behavior | L:Settings.heirloomProtect (composed) | |
| H5 | Stat weights | VerdictSettings.lua:115, :196 | empty | behavior | L:Settings.weights (composed map, *Stat weights*) | |
| H6 | Unwanted item types | VerdictSettings.lua:119, :198 | empty | shows | L:Settings.undesired (composed map, *Unwanted item types*) | |
| H7 | Score tie margin (`scoreFirst` only) | VerdictEvaluate.lua:319, :323 | 1% of the worn score | behavior | — | |
| H8 | Verdict decision rule, per client | VerdictEvaluate.lua:26, :332; Verdict.lua:192, :219 | Retail: `ilvlFirst` (item level decides by the band; with a score, the two must agree in sign, else a sidegrade, VerdictEvaluate.lua:306); Forever: `scoreFirst` (the score decides, item level breaks a tie or stands in with no score) | behavior | L:Verdict.config.verdictMode (the host's config names it, Verdict.lua:50; absent, `VerdictModeFor(client)`; no composed row) | |

## Totals

Counted over the 119 rows above. A row with two marks counts once, under its first mark. A47 is counted
as `L`: its text is covered and its spot is not.

| Mark | Rows | |
|---|---|---|
| `T` (skin token) | 15 | every look the library draws, except B7 and D18 |
| `L` (spec field or composed row) | 42 | |
| `K` | 0 | `Kit.skinValues` is unset in the library |
| `F` | 0 | no register yet |
| `/` | 0 | |
| `—` (gap) | 53 | see 03_GAP_LIST.md |
| `n/a` | 9 | strata (A12, F11), values the standard fixes, the player's own drag and resize |
| **Covered (`T` + `L`)** | **57 of 110 applicable (52%)** | |

By kind, the 53 `—` rows are:

- 21 geometry: A8, A20, A40, A42, A44, A46, B2, B3, B6, C4, C6, D3, D4, D9, D13, D15, D17, D23, E4, F8 and F10.
- 18 behavior: A6, A11, A19, A26, A28, A35, A48, D10, D11, D16, D21, F2, F3, F4, F6, G3, G4 and H7.
- 9 size: A7, A9, A18, A25, A27, A31, A33, C3 and D5.
- 3 what-shows: A34, B4 and C9.
- 2 look: B7 and D18.

Of the 53, 21 are geometry options-ui-§25's carve-out allows to stay fixed. The totals are the same on
both clients: H8 carries both clients' values in one row, and H7 exists on both because a host on either
client may name `scoreFirst`.

## 1.5 The standards check

| Rule | Status |
|---|---|
| options-ui-§25, *Look goes through the skin* | **Compliant.** Every color, face, flag, shadow, texture, border and background in the library resolves through a token for an owned element (A1, A13, A21, A29, A37, A38, B1, B5, C1, D1, E1, F1, F7, F9). The typed values left are the unowned fallbacks equal to Ka0s Default's token values, and the white base art. Two dims (B7's fill opacity, D18's locked-step dim) are skinning-§9's Leave class ("fades, dims"), so no token is owed. They go on the register as fixed values. |
| options-ui-§25, *Size, position and what shows are rows* | **Mostly compliant.** Every HUD display's size and position reach the host through a spec field or a composed row. The gaps: **opacity on the toast, the feed and the waypoint arrow** (A18, A25, A31) and on the call-out (A9), **scale on the tool windows** (D5), and the call-out's tag line size (A7). |
| options-ui-§25, *Behavior knobs are settings* | **Mostly compliant.** Durations, holds, sounds, queues, stacks, edges and the step delay are all spec fields or composed rows. The verdict's judgment knobs are composed rows (H1..H6) and its decision rule a host config field (H8). The knobs left are the toast's sound channel (A48, which the call-out already exposes), the verdict's score tie margin (H7), fine timings (A6, A19, A26), internal polls (A20, A35, A40, A46, F6), input latency and list limits (F2..F4), memory and report caps (D10, D11) and load-time pacing (G3, G4). |
| options-ui-§25, *Where coverage stops* | The chart layout (B2, B3, B6), the tooltip block insets (C4), every tool window's inner layout (D9, D13, D15, D17, D23) the reorder list's and frame picker's drag-time chrome (F8, F10) and the chrome geometry (A8, A20, A40, A42, A44, D3, D4, E4) are geometry inside a complex window. Each is drafted as one register row (04_FIXED_BY_DESIGN.md). The windows' own size and position are covered. Their scale is not (D5). |
| options-ui-§26, *Defaults keep today* | Every proposed build in 03_GAP_LIST.md defaults to today's literal, so no consumer changes until it passes the field. |
| options-ui-§27, *The register* | **Missing.** `docs/fixed-by-design.md` does not exist. Phase 2 creates it from the rows the owner rules *fixed*. It must hold no `K` literal. The library has none to exclude, and it holds no element that no longer exists. |
| options-ui-§25, *The library first* | This bundle **is** the library-first pass. An element a consumer cannot reach is a library gap here, and it is built here. |
| options-ui-§28, §29, §30 | Bind settings added after v2.138.0. They are applied to the proposed builds (03_GAP_LIST.md). The existing composed rows' notes are side findings (01_INVENTORY.md 1.4). |
| options-ui-§34, density | The call-out's composed *Look* main section is at 10 rows. SC-4 and SC-5 would take it to 11 and then 12, which is the soft ceiling. SC-6 would be the 13th row, so it is marked `rework` (03_GAP_LIST.md). |
| skinning-§4, §9 | Compliant for owned elements (the `test_skin_switch` cases in tests/ cover the shells, bars and call-out). The library's own typed fallbacks are not gated, because `Kit.skinValues` is unset (side finding SF-1). |
| anti-patterns #141..#144 | **#141** does not bind yet: it starts from this bundle with the owner's rulings applied (options-ui-§25, *Commencement*). Until then every `—` is a coverage item, not a finding. **#142..#144:** no setting has been added since v2.138.0, so there is nothing to grade. |
