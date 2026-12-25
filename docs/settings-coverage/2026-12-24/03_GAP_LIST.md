# Settings coverage, LibKa0s: 03 gap list

There is one row for each `—` cell in 02_COVERAGE.md. The matrix has no `/` cells, and no register row
has a trigger that has fired. Each row carries the outcome recommended to the owner: **build** (a spec
field or composed row), **fixed** (a register row in 04_FIXED_BY_DESIGN.md) or **later** (with its
reason). **The owner's rulings are owed. Nothing here is built.**

| Priority | Gaps | build | fixed | later |
|---|---|---|---|---|
| P1, asked for | 0 | 0 | 0 | 0 |
| P2, what players see and meet | 4 | 4 | 0 | 0 |
| P3, fine knobs | 49 | 3 | 45 | 1 |
| **Total** | **53** | **7** | **45** | **1** |

No open issue or comment names a library element (01_INVENTORY.md), so P1 is empty.

## The list

| ID | Matrix | Priority | Element (today's value) | Recommend | Proposed control, in one line |
|---|---|---|---|---|---|
| SC-1 | A31 | P2 | Waypoint arrow opacity (1, never set; WaypointArrow.lua:132, shown through the fader at :880, :896) | **build** | Composed row *Arrow opacity (%)*, slider 10..100 step 5, default 100, after *Arrow scale* in the arrow's look rows; `lib.DEFAULTS.alpha = 1`, applied as the fader's resting alpha (`W.Fader(frame, { alpha = fn })`), never a plain `SetAlpha` |
| SC-2 | A18 | P2 | Toast opacity (1, never set; Toast.lua) | **build** | Spec field `d.alpha` (value or getter, 0.1..1), default 1, applied to each toast frame on show and on `SetAlpha` |
| SC-3 | A25 | P2 | Feed opacity (1, never set; Feed.lua) | **build** | Spec field `layout.alpha` (0.1..1), default 1, set once on the feed's container when its layout applies |
| SC-4 | A9 | P2 | Call-out opacity (1; Callout.lua:735) | **build** | Composed row *Opacity (%)*, slider 10..100 step 5, default 100, in the call-out's *Look* section after *Size*; the end fade runs from it to 0 |
| SC-5 | A7 | P3 | Call-out tag line size (0.45 of the word; Callout.lua:247) | **build** | Composed row *Tag line size (%)*, slider 20..100 step 5, default 45, in *Look* after *Opacity* |
| SC-6 | A6 | P3 | Call-out end fade (0.25 s; Callout.lua:244) | **build** (`rework`) | Composed row *Fade-out duration (seconds, 0 = no fade)*, slider 0..2 step 0.05, default 0.25, after *Hold*; the 13th row of *Look*, so the section's split goes to the rework |
| SC-7 | D5 | P3 | Tool window scale: debug console, copy, export, perf, sim, icon browser (1) | **later** | Reason: how a library window's scale composes with the host's *Master scale* (options-ui-§15) and the client's UI scale needs its own design. A spec field per window would give six hosts six rows for one idea. Re-open with a design for one collection-wide *Tool window scale*, or when a player asks. |
| SC-8 | A33 | P3 | Waypoint label dim while no distance shows (0.6) | fixed | Register: a state signal, not a display opacity |
| SC-9 | A34 | P3 | Waypoint compact distance from (1000 yd) | fixed | Register: the meaning of *compact* (`4.2k yd`) |
| SC-10 | A35 | P3 | Waypoint measure throttle (0.03 s) | fixed | Register: internal, a value with no player meaning |
| SC-11 | A8 | P3 | Call-out frame width and height factor (900 px, 1.5) | fixed | Register: invisible bounds, only the word draws |
| SC-12 | A11 | P3 | Call-out longest countdown (20) | fixed | Register: the voice packs record 1 to 20 |
| SC-13 | A19 | P3 | Toast resume floor after a hover (1 s) | fixed | Register: a floor that stops a toast vanishing as the pointer leaves |
| SC-14 | A20 | P3 | Toast close mark inset and hover poll (4 px, 0.2 s) | fixed | Register: chrome geometry and an internal poll |
| SC-15 | A26 | P3 | Feed merge pulse, slide and drop fade (0.6, 0.15, 0.2 s) | fixed | Register: transition timings under the row's own enter, hold and fade, which are spec fields |
| SC-16 | A27 | P3 | Feed slot inset from the screen edge (20 px) | fixed | Register: the host's nudge already moves the feed off its slot |
| SC-17 | A28 | P3 | Feed most rows (10) | fixed | Register: the frame-level band budget (FeedRow.lua:119) is sized to it |
| SC-18 | A40 | P3 | Bar timer width, redraw and fill inset (38 px, 0.2 s, 1 px) | fixed | Register: geometry inside the bar and a hot-path tick |
| SC-19 | A42 | P3 | Test strip height | fixed | Register: chrome geometry |
| SC-20 | A44 | P3 | Drag handle geometry (18 px high, marks) | fixed | Register: chrome geometry |
| SC-21 | A46 | P3 | Snap glow width and drag throttle (3 px, 0.05 s) | fixed | Register: a drag-time cue and an internal poll |
| SC-22 | B2 | P3 | Chart layout table (`lib.K`) | fixed | Register: complex window geometry (options-ui-§25 names a chart's margins) |
| SC-23 | B3 | P3 | Chart label and legend caps (16, 13 glyphs) | fixed | Register: they follow the fixed 108 px label column and 120 px chip |
| SC-24 | B4 | P3 | Chart list rows (at most 10) | fixed | Register: the list panel's height is laid out for 10 |
| SC-25 | B6 | P3 | Line chart margins, ticks, px per point | fixed | Register: complex window geometry |
| SC-26 | B7 | P3 | Line chart fill opacity, dash and gap (0.25, 4, 3) | fixed | Register: skinning-§9 Leave class (dims), and the drawn style of the line |
| SC-27 | C3 | P3 | Tooltip block role size steps (+2, +1, 0, -1) | fixed | Register: they are offsets from the client's tooltip font, so the block matches the tooltip it sits in |
| SC-28 | C4 | P3 | Tooltip block rule and band insets (8, 4, 2) | fixed | Register: tooltip padding (options-ui-§25 names it) |
| SC-29 | C6 | P3 | Tooltip gap from its owner (2 px) | fixed | Register: tooltip geometry |
| SC-30 | C9 | P3 | Launcher extra menu entries (at most 2) | fixed | Register: a limit for host authors, not players |
| SC-31 | D3 | P3 | Window close button and grip size (18 and 12, 16) | fixed | Register: chrome geometry every window shares |
| SC-32 | D4 | P3 | Window header and footer geometry | fixed | Register: chrome geometry every window shares |
| SC-33 | D9 | P3 | Debug console inner geometry | fixed | Register: complex window geometry |
| SC-34 | D10 | P3 | Debug buffer (3000 lines) | fixed | Register: a memory bound, sized against the compaction slack (DebugLog.lua:92..:104) |
| SC-35 | D11 | P3 | Diagnostics report caps (1200 lines, 40 per list) | fixed | Register: they keep a pasted report inside what a GitHub issue takes |
| SC-36 | D13 | P3 | Copy window inner geometry (18, 30) | fixed | Register: complex window geometry |
| SC-37 | D15 | P3 | Export window geometry (`lib.WINDOW`) | fixed | Register: complex window geometry |
| SC-38 | D16 | P3 | Chat export pacing (0.3 s, 5 a batch, 1 s, 255 bytes) | fixed | Register: a client limit, the server's chat throttle and line length |
| SC-39 | D17 | P3 | Perf panel and sim panel inner geometry | fixed | Register: complex window geometry |
| SC-40 | D18 | P3 | Sim panel locked-step dim (0.35) | fixed | Register: skinning-§9 Leave class (dims), and a state signal |
| SC-41 | D21 | P3 | Sim crowd (64 people) | fixed | Register: test data size, with no player meaning |
| SC-42 | D23 | P3 | Icon browser, icon chooser and skin picker inner geometry | fixed | Register: complex window geometry |
| SC-43 | E4 | P3 | Media picker row preview face and play mark (12, 14, tint 0.65) | fixed | Register: geometry inside the picker's pull-out |
| SC-44 | F2 | P3 | Search box debounce (0.15 s) | fixed | Register: input latency, with no player meaning |
| SC-45 | F3 | P3 | Autocomplete rows, row height, minimum characters, debounce (8, 18, 1, 0.15 s) | fixed | Register: geometry of a pop-up list and input latency |
| SC-46 | F4 | P3 | Id suggest rows, minimum characters, debounce, index cap (10, 2, 0.1 s, 2000) | fixed | Register: input latency and a search-cost bound |
| SC-47 | F6 | P3 | Internal polls: skin picker lock wake, color throttle, sim gate poll (0.25, 0.05, 0.25 s) | fixed | Register: internal, a value with no player meaning |
| SC-48 | G3 | P3 | Load notice linger (3 s) | fixed | Register: waits for a chained job, so it decides one line or two |
| SC-49 | G4 | P3 | Idle load delay after login (5 s) | fixed | Register: it keeps load-time work off the login frames that performance-§13 budgets |
| SC-50 | A48 | P3 | Toast sound channel (Master; Toast.lua:409, :416) | **build** | Spec field `d.channel` (value or getter), one of Master, SFX, Dialog, default Master, read in `playSound` for both the file and the kit path |
| SC-51 | H7 | P3 | Verdict score tie margin under `scoreFirst` (1% of the worn score; VerdictEvaluate.lua:319) | fixed | Register: the score-side "equal", inside which item level and the player's *Sidegrade band* decide |
| SC-52 | F8 | P3 | Reorder list drag chrome: ghost 300 x 30 at 0.9 with an 18 px icon, insertion line 3 px, handle gutter 30, box edge 1 | fixed | Register: a drag-time cue and chrome geometry |
| SC-53 | F10 | P3 | Frame picker outline thickness and label offset (2, 16) | fixed | Register: a pick-time cue, seen only while picking |

## The proposed controls

All seven builds are LibKa0s-mode surfaces. Each is a new minor of its file, with its own version document
and members manifest (`docs/releasing.md`). No consumer changes until it passes the field or composes
the row. Every default is today's literal (options-ui-§26).

### SC-1: Waypoint arrow opacity

| Field | Holds |
|---|---|
| Element | The waypoint arrow and its text, drawn at full opacity. WaypointArrow.lua:132 (`lib.DEFAULTS` has no alpha). The frame shows and hides through the fader (`W.FadeShow` at :880, `W.FadeHide` at :896), and a fade-in ends at the fader's resting alpha (WidgetsFade.lua:168, `restOf`). So a plain `S.frame:SetAlpha` in `Apply` is overwritten by the next show. |
| Kind | composed row (and a `lib.DEFAULTS` field) |
| Control | slider, through WaypointArrowSettings' row list, kept in `lib.SETTINGS`; the value goes to the fader's display-opacity hook |
| Label | *Arrow opacity (%)*. Tooltip: "How see-through the arrow and its distance are. 100% is fully opaque. Default: 100%." |
| Default | 100% (alpha 1), today's draw |
| Range and units | 10 to 100, step 5, (%). The floor keeps a placed arrow findable. |
| Scope | profile (the host's `get` and `set`) |
| Placement | the arrow's look rows, directly after *Arrow scale* (WaypointArrowSettings.lua:170). The host's section grows by one. Each consumer checks options-ui-§34 at adoption. |
| Hot path | no. The fader reads it at each show and on `SetRestingAlpha`, never per measure. |
| Apply | live. The arrow attaches its fader with a display opacity, `W.Fader(S.frame, { alpha = function() return S.alpha end })` (WidgetsFade.lua:409), before the first `FadeShow`; a change in `Apply` calls the fader's `SetRestingAlpha(a)` (:383), which a shown frame takes at once and a fade-in under way ends at. With no Widgets major resolved (the `S.frame:Show()` branch at :880), `Apply` sets the alpha directly. |
| Stored key | new (`<prefix>alpha`), additive |
| Test | `test_waypoint_arrow_settings`: the row exists with 10..100 step 5 and default 100. `test_waypoint_arrow`: an arrow with no stored alpha draws at alpha 1 (red under: none, pins today). Under a fade-enabled owner, a stored 50 gives `W.FaderOf(frame):RestingAlpha() == 0.5`, and after a hide, a show and `W.FadeFinish()` the frame's alpha is 0.5 (red under: a plain `SetAlpha` in `Apply`, which the fade-in ends at 1). A live change while shown reaches the frame at once. A `set` of 5 clamps to 10. |
| Smoke | In each consumer: set *Arrow opacity* to 40%. The arrow and its distance fade at once. Clear the waypoint and set a new one: the arrow fades in to 40%, not to full. At 100% the arrow looks exactly as before. |
| Clients | both |
| Follow-ups | Consumers CharacterLedger, ItemSearch and TradeCraft. Each composes the arrow rows from `lib.SETTINGS`, so the row appears at re-vendor. Each adds `alpha = 1` to its AceDB defaults and a smoke row (options-ui-§28). test-sim: none, because test mode draws the arrow at its stored look. |

### SC-2: Toast opacity

| Field | Holds |
|---|---|
| Element | Every toast, drawn at full opacity. Toast.lua: no `SetAlpha` on the toast frame. |
| Kind | spec |
| Control | `d.alpha`, a value or a getter like `d.scale`. A host draws it as a slider. |
| Label | Host row, glossary words: *Toast opacity (%)*. Tooltip: "How see-through toasts are. Default: 100%." |
| Default | 1 (absent reads as 1), today's draw |
| Range and units | 0.1 to 1, clamped. A host row shows 10..100 (%) step 5. |
| Scope | the host's (profile by default) |
| Placement | the host's toast rows, beside its existing toast *scale* row |
| Hot path | no. It is read at each `Show` and by a new `SetAlpha(a)`, and applied to every frame on screen. |
| Apply | live (`SetAlpha` re-applies to the visible stack) |
| Stored key | new in each host, additive |
| Test | `test_toast`: a toast with no `d.alpha` has alpha 1. A getter answering 0.5 sets 0.5 on show. `SetAlpha(0.3)` reaches every visible frame of a stack of 3 (red under: the apply loop missing). 0 and 5 clamp to 0.1 and 1. |
| Smoke | In a consumer that exposes it: set toast opacity to 50% and trigger a toast. It shows half see-through. At 100% it looks exactly as before. |
| Clients | both |
| Follow-ups | Consumers CharacterLedger, CombatTrail, DropWatcher, QuickComms and TradeCraft. Each needs a host row, its default and a smoke row to expose it. |

### SC-3: Feed opacity

| Field | Holds |
|---|---|
| Element | The feed's container and its rows, at full opacity. The rows' own life alpha (FeedModel.lua:426, :476) multiplies under it. |
| Kind | spec |
| Control | `layout.alpha` in the feed's layout table, normalized in FeedModel's layout like `width` |
| Label | Host row: *Feed opacity (%)*. Tooltip: "How see-through the feed's rows are. Default: 100%." |
| Default | 1, today's draw |
| Range and units | 0.1 to 1, clamped. A host row shows 10..100 (%) step 5. |
| Scope | the host's |
| Placement | the host's feed *Size and position* rows |
| Hot path | **hot avoided.** It is set once on the container frame when a layout applies (`SetLayout` and build), never multiplied into the per-tick row alpha. `perf_widgets.lua`'s feed scenario covers the tick and must stay inside its ceiling. |
| Apply | live |
| Stored key | new in each host, additive |
| Test | `test_feed_model`: a layout without `alpha` normalizes to 1, 0.5 stays 0.5, and 0 and 3 clamp. `test_feed`: a feed built with `layout.alpha = 0.5` has container alpha 0.5, and `SetLayout{ alpha = 1 }` restores it (red under: the container apply missing). `test_feed_alloc`: the tick allocates nothing new. |
| Smoke | In LootHistory, if it exposes it: set feed opacity to 50%. Rows show half see-through, and enter and fade still animate. At 100% the feed looks exactly as before. |
| Clients | both |
| Follow-ups | Consumers LootHistory and LibKa0sSkinTester. FeedPreview should pass the layout through, so the preview shows the opacity (test-sim follow-up). |

### SC-4: Call-out opacity

| Field | Holds |
|---|---|
| Element | The call-out word, tag line and glow, at full opacity. Callout.lua:735 and :863 `S.frame:SetAlpha(1)`. The end fade animates 1 to 0 (:742). |
| Kind | composed row (and a `lib.DEFAULTS` field) |
| Control | slider, CalloutSettings' `slider(B, ...)` |
| Label | *Opacity (%)*. Tooltip: "How see-through the call-out is at its peak. 100% is fully opaque. Default: 100%." |
| Default | 100% (alpha 1) |
| Range and units | 10 to 100, step 5, (%) |
| Scope | profile (the host's) |
| Placement | Call-out page, *Look*, main section, after *Size* (CalloutSettings.lua:401). The section goes from 10 to 11 rows. |
| Hot path | no. It is read once per call-out at show, and the fade's `from` takes it. |
| Apply | live (the next call-out, and the preview at once) |
| Stored key | new (`<prefix>alpha`), additive. Validated in Callout's schema table (Callout.lua:315) with `between(0.1, 1)`. |
| Test | `test_callout_look`: no stored alpha shows at alpha 1 and fades from 1 (pins today). 0.6 shows at 0.6 and the fade's `from` is 0.6 (red under: the fade still from 1). `test_callout_schema`: 0.05 is refused. `test_callout_settings`: the row's range and default. |
| Smoke | In CombatTrail: set *Opacity* to 50% and press *Test countdown*. The words show half see-through and fade out from there. At 100% they look exactly as before. |
| Clients | both |
| Follow-ups | Consumer CombatTrail adds `alpha = 1` to its call-out defaults and a smoke row. |

### SC-5: Call-out tag line size

| Field | Holds |
|---|---|
| Element | The tag line under a call-out word, drawn at 0.45 of the word's size. Callout.lua:247, :640, :648. |
| Kind | composed row |
| Control | slider |
| Label | *Tag line size (%)*. Tooltip: "The tag line's size, as a share of the call-out's size. Default: 45%." |
| Default | 45, today's `TAG_SCALE` |
| Range and units | 20 to 100, step 5, (%) |
| Scope | profile |
| Placement | *Look*, main section, after *Opacity* (SC-4). The section goes to 12 rows, at options-ui-§34's ceiling. |
| Hot path | no. It is read in `applyLook` with the size. |
| Apply | live |
| Stored key | new (`<prefix>tagScale`, stored as 0.2..1), additive |
| Test | `test_callout_tag`: no stored value gives `floor(size * 0.45 + 0.5)` (pins today), and 0.8 gives `floor(size * 0.8 + 0.5)` (red under: the literal still read). |
| Smoke | In CombatTrail: set *Tag line size* to 80% and press *Test countdown* on a tagged call-out. The tag reads larger. At 45% it looks exactly as before. |
| Clients | both |
| Follow-ups | CombatTrail, its defaults and a smoke row. |

### SC-6: Call-out fade-out duration (`rework`)

| Field | Holds |
|---|---|
| Element | The fade at the end of a call-out's hold, 0.25 s. Callout.lua:244, :742. |
| Kind | composed row |
| Control | slider |
| Label | *Fade-out duration (seconds, 0 = no fade)*. Tooltip: "How long the call-out takes to fade at the end of its hold. Default: 0.25 seconds." |
| Default | 0.25 |
| Range and units | 0 to 2, step 0.05, (seconds, 0 = no fade) |
| Scope | profile |
| Placement | *Look*, after *Hold* (CalloutSettings.lua:414). It is the 13th row of the main section, past options-ui-§34's soft ceiling. **`rework`:** `/dev-copilot:wow-settings-rework` splits *Look* into *Text* (face through tag size) and *Animation* (animation, hold, fade-out). That split changes the composer's order, which this command does not do. Until then the row can stand after *Hold*. |
| Hot path | no. It is read when the fade group is built for a call-out. |
| Apply | live (the next call-out) |
| Stored key | new (`<prefix>fade`), additive |
| Test | `test_callout_look`: no stored value builds the fade at 0.25 s (pins today). 1.0 builds it at 1.0 (red under: `FADE` still read). 0 skips the fade and hides at the hold's end. |
| Smoke | In CombatTrail: set *Fade-out duration* to 1 second and press *Test countdown*. Each word lingers as it fades. At 0.25 it looks exactly as before. |
| Clients | both |
| Follow-ups | CombatTrail. The *Look* split goes to the rework. |

### SC-50: Toast sound channel

| Field | Holds |
|---|---|
| Element | The toast's sound, played on the Master channel. Toast.lua:409 (`PlaySoundFile(file, "Master")`) and :416 (`PlaySound(id, "Master")`). The call-out already lets the host pick its channel (`lib.CHANNELS`, Callout.lua:186; `channel = "Master"`, :210). |
| Kind | spec |
| Control | `d.channel`, a value or a getter like `d.sound`. A host draws it as a dropdown. |
| Label | Host row, the call-out's words: *Sound channel*. Tooltip: "The game sound channel toast sounds play on. Master plays even when sound effects are off. Default: Master." |
| Default | "Master" (absent or unknown reads as Master), today's sound |
| Range and units | one of Master, SFX, Dialog (the call-out's `lib.CHANNELS`) |
| Scope | the host's (profile by default) |
| Placement | the host's toast rows, directly after its toast sound row |
| Hot path | no. It is read once per sound in `playSound`. |
| Apply | live (the next toast) |
| Stored key | new in each host, additive |
| Test | `test_toast`: with no `d.channel`, a file sound and a kit sound both play on "Master" (pins today). A getter answering "SFX" plays both on "SFX" (red under: the literal still passed). "Bogus" plays on "Master". |
| Smoke | In a consumer that exposes it: set the channel to SFX, turn sound effects off in the game's sound options and trigger a toast. It is silent. Set Master: it plays. |
| Clients | both |
| Follow-ups | Consumers CharacterLedger, CombatTrail, DropWatcher, QuickComms and TradeCraft. Each needs a host row, its default and a smoke row to expose it. |

## Upstream items

None. This is the library, and every library element is built here. The consumers' adoptions are follow-ups
at their next re-vendor (`/dev-copilot:wow-revendor-libka0s`), listed per build above.

## Side findings (reported, left alone)

- **SF-1: the library's typed look fallbacks are ungated.** tests/run.lua:143 leaves `Kit.skinValues` unset,
  so `Core.SKIN`, the debug console's scrollbar fallback (DebugLogWindow.lua:491, 493), the combat cover
  (OptionsCombat.lua:396, 399), the menu, autocomplete and line chart palettes and the bar fallback are
  checked by no gate. So are the reorder list's ghost ground and text, handle tints and insertion line
  (`GHOST_BG`, `GHOST_TEXT`, `HANDLE_REST`, `HANDLE_HOVER`, `LINE_COLOR`, WidgetsReorder.lua:83..:88).
  Each equals the token that repaints an owned element today, but nothing stops one from drifting from
  its token. A run that wires `Kit.skinValues` with a row per fallback (cause: "unowned
  fallback, equals Ka0s Default") would close it.
- **SF-2: the call-out *Look* main section is near the density ceiling** (10 of 12) before any addition. SC-6
  is marked `rework` for that reason.
- **SF-3: no library window scales** (SC-7, *later*). The host's *Master scale* multiplies the host's own displays.
  The library's tool windows are outside it, which a player with a large UI scale meets first in the debug console.
- **SF-4: A47's spot.** The loading indicator's 8 px top offset is the one position the host cannot pass. It
  is drawn inside its anchor (`LOADING_STATE.TOP_Y`), so it is geometry inside a window. It is left out of the gap
  count and should be folded into SC-42's register row if the owner rules SC-42 *fixed*.

## Carry-overs

None. This is the library's first coverage bundle.
