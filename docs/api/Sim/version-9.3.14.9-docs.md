# `LibKa0s-Sim-1.0` — version 9.3.14.9

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Sim surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Sim-1.0` |
| Files and minors | `Sim.lua` **9** · `SimTimeline.lua` **3** · `SimPanel.lua` **14** · `SimPanelRender.lua` **9** |
| Version key | `<Sim>.<SimTimeline>.<SimPanel>.<SimPanelRender>` = `9.3.14.9` |
| Shipped in | v1.148.0 |
| Status | **Current** |
| Supersedes | [version 9.3.13.8](./version-9.3.13.8-docs.md) (v1.134.0) — the step panel was at scale 1 whatever the player set |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` ≥ 1 (no Core member is called); `SimTimeline.lua` needs nothing beyond the shell; `SimPanel.lua` has an attach-file floor of `LibKa0s-Core-1.0` ≥ 9 and `LibKa0s-Widgets-1.0` present (*The panel*, below) |
| Confirm in-game | `LibStub("LibKa0s-Sim-1.0").MODULES` → `{ Sim = 9, SimTimeline = 3, SimPanel = 14, SimPanelRender = 9 }` |

## What changed at this version: the step panel takes the tool window scale (LibKa0s#167)

Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item `LK-167`. `SimPanel.lua` 13 -> **14** and `SimPanelRender.lua` 8 -> **9**: the step panel takes the player's *Tool window scale* (`LibKa0s-Widgets-1.0`'s `ApplyToolScale`, for the descriptor's `name`) on each show. The dock side is worked out in `UIParent`'s units, so an anchor or a panel that is not at scale 1 docks where it fits, and the 8 px gap and the +420 float are the same on screen at every scale. A dragged point is kept with the scale it was read at. No member changes, and with no `toolScale` in the addon's fade settings nothing is scaled.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `SimPanel` 13 and `SimPanelRender` 8 re-pins 14 and 9. A host that adopts the Tool window scale row follows the four steps in the Options document.

## What changed at version 9.3.13.8: the step panel fades (`LK-FADE`, LibKa0s#98)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FADE`, LibKa0s#98, the lead's call C4: every library-built window and HUD display fades with the defaults). `SimPanelRender.lua` moves 7 -> **8**; the other three files stay. The step panel's `Show` and `Hide` (so `ShowPanel`, `HidePanel`, the close mark and the toggle) go through LibKa0s-Widgets-1.0's fader (its document's *The fade*, `WidgetsFade.lua` 1) for the descriptor's `addonName`, and its `IsShown` (so `sim.IsPanelShown`) answers the logical state. Escape still hides the frame directly (`CloseSpecialWindows`). Under a Widgets copy with no fader (before v1.134.0) every call behaves as before: the fader is resolved at call time.

## What changed at version 9.3.13.7: the sample "you" (`LK-138`, LibKa0s#138)

**`Sim.lua` moves 8 -> 9**; the other three files are unchanged. Three lib-level members are added
(**Since 9**): `SAMPLE_YOU`, `SampleYou(client)` and `SampleYouAs(client, classFile, spec)`, the
sample row a test mode, a sim or a showcase draws wherever its data would name the player. No
existing member, descriptor field or row field moves, and `SAMPLE` keeps its five people per client
in the same order (hosts index it).

- **Why.** Through 8.3.13.7 nothing in the library stood for the player, so Drop Watcher's group
  headers, `[YOU]` rows, Rolls panel and compact line, Party Frame Enhanced's solo stand-in and
  Multi Meters' sim group drew the real character's name and realm beside the sample people, and
  every showcase capture carried it (LibKa0s#138).
- **The owner's ruling** (2026-12-13, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`,
  `LK-138`): only the name and realm come from the sample; **the class and spec stay the player's
  real ones**. So the row carries no class, spec or role, and `SampleYouAs` takes the real pair.
  A host swaps at the display edge, never in a self-detection key: an "is this me" compare keeps
  the real name. *The sample "you"*, under *Sample characters* below.
- **The kit check.** Test kit revision 75 adds `Kit.assertNoRealName(M, fn)` and
  `Kit.guardRealName(M)`: a sentinel identity behind the player's name readers while a fixture
  runs, red when the sentinel reaches any recorded text ([the kit document](../testkit/version-75-docs.md)).
- **What a host owes.** At the re-vendor, nothing. At adoption, a host's test or sim data draws
  `SampleYouAs(nil, <real classFile>, <real spec>)` (or `SampleYou()`) wherever it would draw
  the player's name or realm, and its suite wraps that fixture in `Kit.assertNoRealName`. A suite
  pinning `MODULES.Sim` 8 re-pins 9. A host that stubs the library table by name adds the three.

## At version 8.3.13.7: the unpin gives the close mark its slot back

**`SimPanelRender.lua` moves 6 -> 7**; the other three files are unchanged. Under
`d.panel.close = "session"`, the stop's unpin now clears the close mark's HeaderButtons flag
(`__shown = nil`) instead of leaving it `false`, so the strip lays the close mark in the corner and
settings beside it again. At version 8.3.13.6 the flag was `false` both ways, and every panel that
had run a session drew settings over its shown close mark while idle (the owner's KickCD report,
2026-12-12). No member, descriptor field or row field changes.

## At version 8.3.13.6: `d.panel.close = "session"`, a pin that follows the session (`LG-02`)

**`Sim.lua` moves 7 -> 8, `SimPanel.lua` 12 -> 13 and `SimPanelRender.lua` 5 -> 6**; `SimTimeline.lua`
does not move. One value is added to an existing `d.panel` field (**Since 8**): `close` takes the
string `"session"` beside its booleans. No member moves; `true` and `false` behave exactly as at
7.3.12.5.

- **`d.panel.close = "session"` pins the panel only while `IsActive()`.** While a session runs the
  close mark is hidden and gives up its slot (the settings mark takes the corner), and the frame is
  off `UISpecialFrames`, so Escape leaves it. While idle the panel is a closable one: the close mark
  shows beside settings and the frame is on `UISpecialFrames`, once. The panel is built closable;
  a panel first built by a start (the start shows it) is pinned before it is first shown.
- **The edges.** `SimPanel.lua` syncs the pin, idempotently, on each transition it hears: `ShowPanel`
  (before the Show), `HidePanel`, and the session listener (the start, the stop, every repaint).
  Each edge calls the renderer's `SetPinned(active)` exactly once. A stop leaves the idle panel
  closable; `HidePanel` and the stand-down stop still hide the panel, and the stand-down stop
  unpins it for its next show. A second session pins it again.
- **Any other string raises at `New`**, naming `panel.close` and what it accepts (`boolean or
  "session"`). A host on 7.3.12.5 that passes `"session"` raises there too, so a payload older than
  v1.130.0 cannot be paired with the adoption.
- **Why.** preview-mode (standard v2.129.0, *The in-game simulator*, the marker bullet): a host pins
  the step panel whenever no strip is certain to stay on screen for the whole session, which covers
  a host whose only strip rides a window the player can close mid-session. At 7.3.12.5 the pin was
  fixed for the instance, so it held the idle panel too, and KickCD (its smoke SIM-13) pinned only
  during a session by reaching the frame through its unpublished global name, hiding the private
  `closeButton` and editing `UISpecialFrames` itself: the host-members rule's private reach.
- **What a host owes.** Nothing unless it adopts: pass `close = "session"` in `d.panel` and delete
  its own pinning (KickCD's `Host.PinPanel` / `Host.UnpinPanel` and their call sites). A host on
  `close = false` (BankLedger, RangeMaster) is unchanged and MAY switch so its idle panel gets its
  close mark and Escape back. A suite pinning `Sim` 7, `SimPanel` 12 or `SimPanelRender` 5 re-pins
  8, 13 and 6.

The cases are in `tests/test_sim_panel_close.lua`.

## At version 7.3.12.5: the host contract corrected in place (`LG-01`)

No surface, minor or behavior moved; a documentation correction to the 7.3.12.5 document, carried here.
The host contract below had fallen behind the standard's preview-mode, and a host that followed it
shipped a non-compliant simulator. Corrected: the host wiring and H7 (three surfaces onto one
handler, standard v2.99.0), the C.11 ruling (now *Unsaved (C.11, narrowed)*, the step delay may be
read from the host's own options-ui-§21 row), H8 and the marker row (the docked cyan `TestStrip`,
v2.110.0), H5 and the refusal row (combat, instance and group in every host, with preview-mode's
own waiver), *What a consumer owes* (no named sample person with the library absent), and two
*What is not here* rows. `SimTimeline.lua`'s two comments that repeated the old wording are
reworded, comments only. `tests/test_sim_doc_contract.lua` keeps the overtaken phrases out.

## At version 7.3.12.5: `d.panel.close` passes through (`LIB-RNG-3`)

**`SimPanelRender.lua` moves 4 -> 5**; `Sim.lua` 7 and `SimPanel.lua` 12 carry it too (the same
release as `onShown`, below, so neither moves twice). One `d.panel` field is added (**Since 7**):
`close`. No member moves.

- **`d.panel.close`**, a boolean, default `true`. **`false` pins the panel:** no close mark (the
  settings mark takes the corner alone) **and** the frame is not put on `UISpecialFrames`, so Escape
  does not close it either. `HidePanel()` and the stop's hide still do. Any other type raises at
  `New`, naming `panel.close`. Through version 6.3.11.4 `New` refused the field although the
  renderer honored `close == false`, and the renderer put the frame on `UISpecialFrames` whatever
  `close` said.
- **Why.** preview-mode: a host whose running session no window strip marks builds its step panel
  with `close = false`, so nothing the player clicks leaves a running session unmarked. Ka0s Range
  Master (its review F-003) and KickCD pinned it by hiding the frame's private `closeButton` and
  removing the frame's name from `UISpecialFrames`.
- **The pin is fixed for the instance**, read when the panel is first built: the panel stays pinned
  while idle too, closed by the host's own `HidePanel` (a toggle verb, the stop). Since 8,
  `close = "session"` pins only while a session runs (above).
- **What a host owes.** Nothing unless it adopts: pass `close = false` in `d.panel` and delete its
  own pinning. A suite pinning `MODULES.SimPanelRender` at 4 re-pins 5.

The cases are in `tests/test_sim_panel_close.lua`.

## At version 7.3.12.5: the step window's show/hide notification (`LIB-ABT-13`)

**`Sim.lua` moves 6 -> 7** and **`SimPanel.lua` 11 -> 12**; `SimTimeline.lua` does not move. One
`d.panel` field is added (**Since 7**): `onShown`. No library or instance member moves, so the
member manifest differs only in its version key.

- **`d.panel.onShown(shown)`**, a function: called once each time the step window's own shown flag
  changes, `true` on a show and `false` on a hide, whatever moved it: `ShowPanel` (the bare verb,
  every start, a host's box or launcher), `HidePanel`, and the close mark and Escape, which hide the
  frame directly and never reach `HidePanel`. A show of a shown window and a hide of a hidden one
  are no edge, and neither is a parent hide (UIParent toggled), which fires the frame's `OnHide`
  while its own flag stays set. `sim:IsPanelShown()` already answers the new state inside the call.
  Under `pcall`: a raising callback is one SIM debug line, `panel onShown failed: <err>`, never a
  failed show. Any other type raises at `New`, naming `panel.onShown`.
- **Why.** The session's listeners (`AddListener`) fire on session transitions, not for a
  window-only show, so Ka0s Absorb Tracker overwrote the instance's `ShowPanel` with a wrapper and
  found the frame by the unpublished global `<name>SimPanel` to hook its `OnShow` and `OnHide`
  (its audit AT-98, review F-011; preview-mode's host-members rule). The field is the documented
  hook in place of both.
- **What a host owes.** Nothing unless it adopts: pass `onShown` in `d.panel` and delete the
  wrapper and the frame hook. A suite pinning `Sim.MINOR` / `MODULES.Sim` at 6 re-pins 7, and one
  pinning `MODULES.SimPanel` at 11 re-pins 12.

The cases are in `tests/test_sim_panel_shown.lua`.

## At version 6.3.11.4: one seam covers a second table (LibKa0s#111)

**`Sim.lua` moves 5 -> 6**; `SimTimeline.lua`, `SimPanel.lua` and `SimPanelRender.lua` do not move.
One lib-level member is added (**Since 6**): `Sim:Cover(seam, tbl, opts)`. The seam's four members,
the session and the panel are version 5.3.11.4's exactly.

Ka0s Drop Watcher's simulator wraps its Compat table, and its `LibKa0s-Verdict-1.0` instance made its
reads through the library's own `lib.Reads`, outside the seam. To keep its providers and guards in
front of them, the host handed the instance a copy of every read (50 of 53, LibKa0s#111). On the
owner's ruling of 2026-11-28 (seam-wrapping), the instance's read table (`v.R`, `Verdict.lua` minor 3)
is a table a seam can wrap, and `Cover` wraps it: the design is
`docs/superpowers/specs/2026-11-28-verdict-read-seam.md`.

- **`Sim:Cover(seam, tbl, opts) -> keys`** wraps every function member of `tbl` that is not pure
  (the seam's `pure` or `opts.pure`) **in place**, under the seam's own state: the same active flag,
  the same `Live` bypass and the same providers, keyed by member name. A provider answers a
  same-named member of either table, handed **that table's** live member as its fallback. A key the
  seam guards is guarded on `tbl` too; `opts.guarded` guards keys of `tbl`'s own (checked as
  `NewSeam` checks its own). Answers the keys it wrapped, sorted. *Covering a second table*, below.
- **`seam:SetProvider`** takes a key only a covered table has, **`seam:Keys()`** lists covered keys
  too (once each), and **`seam:Unwrapped()`** reports a member added to or replaced on a covered
  table after `Cover`.

**What a consumer owes at its re-vendor:** nothing. `Cover` is lib-level, so no seam stub moves (the
reference stub keeps its four members); a host that stubs the library table by name adds `Cover`. A
suite that pins `Sim.MINOR` or `MODULES.Sim` at 5 re-pins it at 6. **At adoption** (Drop Watcher,
LibKa0s#111): the host covers its Verdict instance's `v.R` once the instance exists and before its
providers register, and deletes its compat copies of the library's reads.

## At version 5.3.11.4: every start shows the step panel (`FB2-LK-01`), and the sample crowd (`FB2-LK-03`, LibKa0s#104)

**`Sim.lua` moves 4 -> 5**; `SimTimeline.lua`, `SimPanel.lua` and `SimPanelRender.lua` do not move. Two changes ride the one bump.

### Every start shows the step panel (`FB2-LK-01`)

The owner, 2026-11-24 (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, decision D2): "When i do /lh sim start loot - it plays the simulation but doesnt show the simulation window - sim mode whether started from a command like /xx sim start <scenario> or from just plain /xx sim should always show the sim stepper window". Through version 4.3.11.4 only the bare line (`RunVerb("")`) called `ShowPanel()`.

- **`sim:Start(opts)` shows the panel on success** (since 5): after `prepare` returns with the session still live, and before listeners are told, `Start` calls `sim:ShowPanel()`, read at call time and under `pcall` (a panel that raises is a debug line, never a failed start). `Start` is the one choke point, so every start shows it: the typed `start`, the panel's Start row and its picker's Start, a `Restart` (typed, the controls' or a test strip's), the Master controls Sim box (the host's `toggleSim`) and a host's own `sim:Start` call. A panel the player closed opens again at the next start.
- **Headless stays headless.** Where `SimPanel.lua` has not attached (its floor unmet, or no panel file), `ShowPanel` is the shell's fallback and answers `false`; `Start` still answers `true`.
- **A refused start shows nothing**: an unknown scenario, already running, the host's refusal, stood down, and a session that ended inside `prepare`. `SimPanel.lua`'s own `ShowPanel()` still refuses while `isStoodDown()`.
- The bare line still prints the status and the usage and shows the panel, starting nothing.

**What a consumer owes at its re-vendor:** nothing in code. A host that called `sim:ShowPanel()` itself after its own start may drop the call (it is harmless). A host whose simulator does not run on this major follows the same rule by hand (WowAddonStandards v2.120.0). A suite that pins `Sim.MINOR` or `MODULES.Sim` at 4 re-pins it at 5, and one that asserted the panel stays closed after a start re-pins it shown. Smoke: `/<slash> sim start <scenario>` opens the step panel.

### The sample crowd (`FB2-LK-03`, LibKa0s#104)

The owner, 2026-11-24: "adopt the predefined test mode names consistently across all addon's test/sim modes" (decision D1, option (a) of LibKa0s#104). Two lib-level members are added (**Since 5**): `SampleCrowd(client, n, seed)`, a deterministic crowd of up to `CROWD_MAX` (64) sample people beyond the five protagonists, and `CROWD_MAX`. The naming convention's **rule 6 is retired**: every named sample person in every addon comes from the library, the five or the crowd, and a host keeps its seeded determinism by seeding the crowd, never by keeping a list of its own (*Sample characters*, below). `SAMPLE` and `Sample(client)` are unchanged.

**What a consumer owes at its re-vendor:** nothing; a host that stubs the library table by name adds `SampleCrowd` and `CROWD_MAX`. **At adoption** (LibKa0s#104's step 3, every roster addon): its own `Sample*`/`Mock*` literals and invented pools (DropWatcher's `OTHERS` and its sim roster's `NAMES`, `RAID_NAMES` and `SURNAMES`; Loot History's, Bank Ledger's, Multi Meters', Skill Master's and Combat Trail's) move onto `Sample()` and `SampleCrowd()`, seeded where its suites depend on the order.

## What changed at version 4.3.11.4: one citation (`FU-LK-REL`)

**Comment-only; no member or behavior change.** **`Sim.lua` moves 3 -> 4** so a corrected copy wins the LibStub race; `SimTimeline.lua`, `SimPanel.lua` and `SimPanelRender.lua` do not move. WowAddonStandards v2.117.0 split its quirks catalog per client and moved the WoW Forever two-word names entry out of client-quirks-§5 into **forever-quirks-§4** (*Names and realms*); the sample-character convention's comment cited the old place and now cites the new one, as does *Sample characters* below. `SAMPLE`, `Sample(client)` and every seam, session and panel member are version 3.3.11.4's exactly.

**What a consumer owes at its re-vendor:** nothing. A suite that pins `Sim.MINOR` or `MODULES.Sim` at 3 re-pins it at 4. No scenario, sample character or test-mode strip changes.

## What changed at version 3.3.11.4: the sample characters (`LK-87`, LibKa0s#87)

**`Sim.lua` moves 2 -> 3** (this release's one bump; Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.9, the owner's ruling Q4). Two lib-level members are added, `SAMPLE` (a retail and a forever set of five sample characters) and `Sample(client)` (a copy of the active client's set), with the naming convention they follow: *Sample characters*, below. No instance or seam member moves, and no behavior of the seam or the session.

**What a consumer owes at its re-vendor:** nothing (*What a consumer owes*, under *Sample characters*). Adopting the data is phase [3].

## What changed at version 2.3.11.4: the panel's header marks (`LK-86`, LibKa0s#86)

`SimPanelRender.lua` moves 3 -> **4**, and `SimPanel.lua` stays at **11** (this release's one bump; Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7). No member is added or removed.

- **The marks.** The step panel's title band is LibKa0s-Widgets-1.0's `HeaderButtons`: left to right settings, close, on the band's middle; an owned panel's `S.Header` places both. Under `d.close == false` the settings mark takes the corner alone. `frame.settingsButton` and `frame.headerButtons` are recorded beside `frame.closeButton`.
- **What settings opens.** The addon's registered opener, LibKa0s-Core-1.0 minor 18's `OpenSettings` by the panel's `addonName`, which is the Sim descriptor's `name`: the host's folder, the name its launcher registered. There is no override: `d.panel` takes presentation fields only, and a new one would move the Sim shell. The tooltip is *Open settings*, attached above the mark (`SR-L1`).

**What a consumer owes at its re-vendor:** nothing. A suite that counted the panel's title-band frames counts one more.

**Amended before the tag, smoke round 2 (`SR2-L3`, the owner's answer 3 of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/SR2_SMOKE_ROUND2.md`), still `SimPanelRender.lua` **4** and `SimPanel.lua` **11**:** the panel's footer buttons (the picker's Start, the controls) light their label in `text.link` under the pointer, where they lit `text.accent` (TOKENS `hot`; an owner-less panel's `DEFAULT.hot` is `HOT_LINK`, Ka0s Default's orange, where it was gold). Under Azeroth `text.accent` stood 16.3 ΔE00 off the label's `sem.stepReady`; `text.link` stands at least 20 off it in every skin (`tests/test_footer_button_hover.lua`). The step rows still hover `text.accent`. **What a consumer owes:** a suite that pinned a sim button's hover gold or at `text.accent` re-pins it at `text.link`.

## What changed at version 2.3.11.3: the panel's tooltips go through the placers (`LK-92B`, LibKa0s#92)

Still `SimPanel.lua` minor **11** (one bump for the release). WowAddonStandards v2.112.0 (standalone-windows, *Tooltip placement*): the step panel is a library-drawn window, the library's to move in the same release. The panel's `showTip`, which every control and every step row's tooltip goes through (`d.tooltip` of the step panel), is owned at `ANCHOR_NONE`, filled, shown, and then placed **beside the panel's window group** by `LibKa0s-Tooltip-1.0`'s `PlaceBeside` (the group `GroupOf` finds: the panel, the outermost frame under UIParent): `TOPLEFT` at its right edge + 2 when it fits, else `TOPRIGHT` at its left edge - 2, level with the control's top. It was `SetOwner(control, "ANCHOR_RIGHT")`, over the panel. With unreadable geometry, or no Tooltip major, it attaches above the control (`SR-L1`). No member and no string moves. **A consumer owes nothing** at its re-vendor; it is a smoke line in every host with a sim panel. A host whose tests load library files by name adds `Tooltip.lua` after `CorePixel.lua`.

## What changed at version 9.3.13.7: the default title says SIM (`LK-78`)

**`SimPanel.lua` moves to minor 11** (LibKa0s#78, plan row LK-78 of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`). A panel whose host sets no `d.panel.title` is titled by a new string, `PANEL_TITLE` = `%s - SIM` (the descriptor's `name`), where it read the literal `name .. " - Simulation"`. A host overrides the string through `d.L` like every other panel string. `Sim.STRINGS` gains the key; no other member moves. Every live host sets its own `"<Brand> - SIM"` title, so no player sees the change.

## What changed at version 2.3.10.3: the panel's header on the band (`R5-L3`)

`SimPanelRender.lua` moves to minor **3** (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, feedback item 5 and the lead's call 6). No member moves. An owned panel hands its title (by `title.align`) and its close mark to the facade's `S.Header`, anchored to the band at y 0. A panel with no skin owner is as it was. No scenario, step or strip moves.

## What changed at version 2.3.10.2: one title bar shape (`FS-L9`)

Cause L9 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, the library's half. **`SimPanelRender.lua` moves to minor 2.** The title band is 30 high, the skin's `title.height` and what `S.Shell` paints, not 24, with the title and the close mark on its middle. The panel grows by 6 px and a footer's `TITLE_H` answers 30. No member moves.

## What changed at version 9.3.13.7: the tooltip title follows the skin (`FS-L2`)

**`SimPanel.lua` minor 10**, cause L2 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`: an owned panel's row and button tooltips draw their title in `gtip.title`, the token its key column reads. Ka0s Default's is the client's gold, so its look does not move. An owner-less panel's title still names no color, because that panel's key column is `0.9, 0.82, 0.5`, not the client's gold. The section below that says the title stays the client's describes the earlier version. No member moves.

## What changed at version 9.3.13.7: the peels (`LK-M2-PEEL`)

A pure move, on the seam `CLAUDE.md`'s census named; no public member and no behavior moves.

**`SimPanelRender.lua` minor 1** (new) carries the renderer section out of `SimPanel.lua`, which moves to **minor 9** and keeps the adapter. It loads after the adapter, which keeps the six locals the two share and hands them over as `lib.__panelKit`; the adapter reads `lib.__StepPanel` on the first Show. Those two are all that crosses the cut, and both are internal. The file carries `SimPanel.lua`'s attach floor, Core 9 and Widgets, and without it there is no panel, so the shell's fallbacks answer as they do for an unmet floor.

## What changed at version 9.3.13.7

**`SimPanel.lua` minor 8: an owned panel's tooltips take its skin's tooltip colors, its labels obey
*Ignore fonts*, its dropdowns and its resize grip wear its skin.** **No member is added or removed**,
and the members manifest lists the same surface. `Sim.lua` and `SimTimeline.lua` are untouched, so
the key moves in its third number, 2.3.7 → 2.3.8, and the attach-file floor does not move (LK-06d of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`, ruling R-5, decision D-14; and
LK-06b of the same plan, ruling R-5, decisions D-01 and D-13).

- **The row and button tooltips** read the panel's palette at each hover: the key column of a
  `{ left, right }` tip line takes `gtip.title` and every white line (a right column, a string line,
  a one-element line, a button's typed command) `gtip.value`. A skin switch refills the palette, so
  the next hover draws the new skin.
- **Ka0s Default's key column is its tooltip gold** (`1, 0.82, 0`), where minor 7 drew
  `0.9, 0.82, 0.5`: D-14's recorded shift, for one tooltip palette across the collection. Its white
  lines are unchanged (`gtip.value` is white in all nine skins).
- **A window, not the settings panel** (D-01): an owner that ignores its settings panel keeps its
  panel's tooltips skinned. An owner-less panel keeps minor 7's literals, and the title line still
  names no color, so it stays the client's.
- The private renderer's `d.tooltip` is called `(button, row, palette)`; the third argument is new
  and the library's own adapter is the only filler.
- **Every label an owned panel draws in its skin's body face** (LK-06b): each row's label and
  command column and every button's label (Start, Pause / Resume, Restart, Stop) drew their template's
  face (`GameFontNormalSmall`) in every skin. They are painted through the owner's facade
  (`S.Font`), a recorded paint, so a skin switch reaches them and the owner's *Ignore fonts* gives
  each its template back, live. Under Ka0s Default that face is Oxanium where the template drew Friz
  Quadrata (decision D-13). Their colors are the palette's, as before.
- **The picker's two dropdowns have the panel's owner** (LK-06b; finding F-2 of that plan's
  inventory): minor 7 built the scenario and size dropdowns with no owner, so they drew
  `LibKa0s-Widgets-1.0`'s literals in every skin and their menu opened as an owner-less one. An owned
  panel builds them with `{ owner = <the panel's owner> }`, so the button wears the skin and the
  menu opens in it, its rows in the skin's face. Not `panel`: a window's dropdowns keep the skin
  under *Ignore settings panel*. An owner-less panel builds them as minor 7 did.
- **The resize grip wears the panel's skin** (LK-06b): the panel passes its owner to
  `LibKa0s-Core-1.0`'s `MakeResizable` as `opts.owner` (Core minor 14), so the grip's art takes the
  owner's `icon.grip`.

**What a host must change: nothing.**

**Previously, at 2.3.7** (v1.78.0 – v1.80.0):

**`SimPanel.lua` minor 7: the step panel and its buttons follow the skin owner.** **No member is
added or removed**, and the members manifest lists the same surface. `Sim.lua` and `SimTimeline.lua`
are untouched (the timeline draws nothing), so the key moves in its third number, 2.3.6 → 2.3.7, and
the attach-file floor does not move (LK-09 of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`).

- **The owner is the descriptor's `name`**, the folder the panel's close mark is already built from,
  once that addon called LibKa0s-Skin-1.0's `RegisterOwner` (asked through Core's `__SkinFacade`
  when the panel is built; no floor on the Skin major). No descriptor field is added.
- **An owned panel** hands its window to the owner's facade (`Core.ApplySkin(frame, nil, owner)`, so
  `S.Shell`) and each picker and control button's box to `S.Shell` with no top bar, and reads every
  color from the owner's tokens: the rows' states as Perf's panel does (done and used `sem.on`, ready
  `sem.stepReady`, busy `sem.stepBusy`, locked `sem.stepLocked`, cancel `sem.stepCancel`, the done
  mark tinted the same), the hover (`text.accent`, `sem.stepCancelHot` on Stop), the command column
  (`text.faint`), and the buttons' labels (`sem.stepReady` enabled, `text.accent` under the pointer,
  `text.faint` disabled). On each of the owner's skin switches the colors are read again, the
  command column recolored and the panel refreshed; the boxes are replayed by the Skin major. The
  GameTooltip lines kept the client tooltip's colors (until 2.3.8).
- **Any other panel draws the constants**, call for call: an unregistered name and a client without
  the Skin major build the panel exactly as 2.3.6 did (`tests/test_tool_windows_skin.lua`), and Ka0s
  Default's tokens are the same constants (SkinDefs minor 4).

**What a host must change: nothing.** An adopter registers its owner under the name it passes.

**Previously, at 2.3.6** (v1.77.0):

**`SimPanel.lua` minor 6: the step panel is toplevel and re-raises a shown StaticPopup.** **No
member is added or removed**, and the members manifest lists the same surface. `Sim.lua` and
`SimTimeline.lua` stay where they were, so the key moves in its third number, 2.3.5 → 2.3.6, and the
attach-file floor (`LibKa0s-Core-1.0` ≥ 9) does not move. Through the previous version the window was DIALOG but not toplevel, so a click on it did not bring it in front of a DIALOG peer such as the Settings panel the Test button opens it from, and a window shown after a Blizzard confirmation (a *Reset all settings* StaticPopup) could cover that confirmation (frame-layering-§1 T6 and §4; XS-06, XS-08; the 2026-10-24 strata review, STRATA_MODEL LK-01).

- **Toplevel.** `buildChrome` calls `frame:SetToplevel(true)` beside its
  `SetFrameStrata("DIALOG")`; the panel stays clamped.
- **A shown confirmation stays on top.** `buildChrome` hooks the frame's `OnShow` (guarded on
  `HookScript`, as its `OnHide` hook is) to call `LibKa0s-Core-1.0`'s `RaiseStaticPopups()` (Core
  minor 12), read at call time and only when it is a function, so a Core 9 to 11 raises nothing.

**What a host must change: nothing.**

**Previously, at 2.3.5** (v1.76.0):


**`SimTimeline.lua` minor 3 and `SimPanel.lua` minor 5: a simulation plays on its own.** **No
member is added or removed**, and the members manifest lists the same surface. `Sim.lua` stays at
2, so the key moves in its second and third numbers.

- **The verb layer arms a run; the members do not.** A typed `start <name> [size]`, and so the
  picker's `START` and the idle Start row, and a typed `restart`, and so the controls' `RESTART`,
  arm the new session's run once the member answers true. The run is `playing` from then on, the
  building phase included (`Status().playing` is true while `Status().ready` is still false, and
  the state word reads `building`), and its first tick is scheduled through the session's
  `After(0)` as soon as `ready()` has fired: at once when `prepare` called it synchronously, else
  from a listener the timeline registers on the instance at attach, the first listener, when
  `ready()` notifies. `After(0)` is the next frame, so no step plays inside the host's `prepare` or
  inside a listener loop. Every later tick waits `stepDelay(step)`, as `Run`'s do. The members
  `sim:Start(opts)` and `sim:Restart()` are unchanged: they start a session and play nothing, so a
  host script or suite that drives them stays deterministic.
- **A manual act holds a playing run.** `sim:Step()` (a typed `step`, or a click on the panel's
  ready row) and the panel's click-ahead first hold a playing run (a `Run`, an armed run, or a
  click-ahead polling a closed gate): the pending tick or poll is canceled, `playing` goes false
  and `paused` true. Then they act. A hold happens only when the act can proceed past its blocked
  codes, so a `step` refused as `building` leaves an armed run armed. At 2.2.4 a click on the next
  row while a run played stepped beside it (the run's tick then played the step after as well), and
  a click ahead was refused with `PLAYING`; a second click-ahead during a poll now retargets rather
  than answering `playing`. `Run` during a pending click-ahead poll still answers `playing` (C.2).
- **A manual act leaves the run paused while steps remain.** After `Step` plays or settles, and
  after a click-ahead that ends short of the last step, `paused` is true, so `RESUME` (or a typed
  `run`) is always what continues it. Finishing the last step clears `paused`. At 2.2.4 both left
  the run "waiting" (neither playing nor paused), and only Run all continued from there.
- **`Resume` checks its blocked codes before it clears `paused`.** A `Resume` refused as `building`
  (or `done`) answers that code and keeps `paused`; at 2.2.4 it cleared the flag first and lost it.
  `Pause` while an armed run is still building answers true, and no first tick is ever scheduled.
- **The controls are Pause/Resume, Restart and Stop.** Three equal buttons spanning the bar
  (`CONTROL_W`, 116, at x 0, 122 and 244); the picker's `START` keeps its 84. The first reads
  `PAUSE` (verb `pause`, enabled) while the run plays; otherwise `RESUME`, enabled while the world
  is ready and steps remain, sending `resume` when the run is paused and `run` when it is merely
  waiting (a session a host started through the member), and its tooltip names the verb it sends.
  **Run all is gone, and `RUN_ALL` leaves `Sim.STRINGS`.**
- **Two usage lines.** `USAGE_START` reads `%s start <scenario> [size]: start a simulation. It plays
  at once; pause it to step by hand.` (it keeps the substring `start a simulation.` hosts match), and
  `USAGE_RUN` reads `%s run: play the remaining steps (the same as resume).` The `run` verb stays,
  the synonym of `resume` and the way to play a member-started session.
- **A step label stops at the command column** (LK-91, the owner's report on BankLedger's panel,
  2026-10-23). A long label (`Deposit 1 x Flask of the Shattered Sun to Character Bank (1
  recorded)`) ran under the right-hand `/bl sim step`, because the label was anchored on its left
  only. It is now bounded on both sides with word wrap off, so the client truncates it with an
  ellipsis: see *Row layout* under the panel's rows. The tooltip still opens with the whole label.

The key moves `2.2.4` -> `2.3.5`.

**Previously, at `2.2.4`** (v1.75.2):

**`SimPanel.lua` minor 4: the picker's scenario dropdown takes the width the bar leaves, on one
line.** **No member is added or removed**, and the members manifest lists the same surface.

- **The scenario dropdown is no longer a fixed 140 wide.** It takes everything left of `START`
  (270 in the 360-wide bar), less the size dropdown and its gap while the chosen scenario has
  `sizes` (174). The size dropdown is 90 wide (it was 120) and sits right after it. Its label is
  one line: a name too long for the width truncates rather than wrapping out of the box. At minor 3
  LootHistory's `Open world: kill, lockbox, quest` wrapped onto two lines beside a hidden size
  dropdown (found in game, 2026-10-23).

The key moves `2.2.3` -> `2.2.4`.

**Previously, at `2.2.3`** (v1.75.1):

**`SimPanel.lua` minor 3: a disabled row or control still shows its tip.** **No member is added
or removed**, and the members manifest lists the same surface.

- **Rows and controls keep their hover scripts while disabled.** The panel disables every row it
  will not act on (a played step, the started Start row, the idle Start row with nothing listed)
  and every control with nothing to do (`PAUSE` before a run, `RUN_ALL` while playing; Run all is gone at 2.3.5). The client
  runs no `OnEnter` or `OnLeave` on a disabled Button unless `SetMotionScriptsWhileDisabled(true)`
  was called on it, and minor 2 never called it, so in game those rows and controls drew no tip at
  all: a played loot step's drops and where they went, `RAN_AGO`, and a disabled control's typed
  command. Minor 3 calls it on every row and every control the panel builds, guarded where the
  method is absent. A disabled row still does not hover gold, and a click on it still dispatches
  nothing. Found in game on DropWatcher (`/dw sim`), on 2026-10-23.

The key moves `2.2.2` -> `2.2.3`.

**Previously, at `2.2.2`** (v1.75.0):

**`SimPanel.lua` minor 2: the picker reads its scenario at use (a third contract gap DropWatcher's
migration found, its item DW-04).** **No member is added or removed**, and the members manifest
lists the same surface.

- **The panel's scenario is read at use, not at `New`.** Minor 1 read `d.scenarios.names[1]` once,
  inside `New`, to seed the picker, so a host that fills its scenarios after `New` (legal since
  `Sim.lua` 2) got a picker choice of nil for good: an idle Start row reading `Start: nil`, and a
  picker whose `START` ran `start nil`. Now the panel's scenario is the picker's choice while that
  def resolves, else the first name `d.scenarios.names` lists **when the rows are composed or the
  button is pressed**: the idle Start row, its preview steps, its command, its click, the picker's
  selected value, its size dropdown, its `START` button and that button's tooltip all read it. A
  picked scenario the host later drops from `defs` falls back the same way.
- **Nothing listed yet: the Start row is inert.** While `d.scenarios.names` is empty the idle Start
  row is `locked` and not actionable (label `PANEL_START` with an empty name, command
  `slash .. " start"`), the picker's `START` is disabled, and no preview steps are drawn. At minor 1
  that row was `ready` and ran `start nil`, which printed `UNKNOWN_SCENARIO`.
- **An audit of every other descriptor read** found none fixed at `New` that a host can fill
  later; *What is read at use, and what is fixed* (under *Descriptor*, below) is the list.

The key moves `2.2.1` -> `2.2.2`. Key `2.2.1` was carried by the local `v1.75.0` tag the adopters'
run branches re-vendored from, so its document is kept, Superseded, rather than renamed.

**Previously, at `2.2.1`** (the local `v1.75.0` tag only): **`Sim.lua` minor 2 and
`SimTimeline.lua` minor 2: two contract gaps DropWatcher's migration found (its item DW-02).** Both widen what existing members accept; **no member is added or removed**, and
the members manifest lists the same surface.

- **`Start` reads the scenarios at call time.** Minor 1 froze the set of known names when `New`
  ran, so a host that filled `d.scenarios` after `New` (DropWatcher builds its scenario table when
  its world module loads) had every name refused as unknown. Now `Start` reads `d.scenarios.names`
  and `d.scenarios.defs` when it is called, as the step machine, the verbs and the panel already
  did. `New` still checks every entry present when it runs and still accepts an empty `names`
  list. A def listed after `New` is checked on its `Start`, with the checks and the error text `New`
  uses (a missing def, a missing `timeline`, `sizes` that is not a list), naming `Start` instead of
  `New`; it **raises**, as `New` does, because it is a host programming error. `UNKNOWN_SCENARIO`
  lists the live names.
- **`prepare` receives the caller's extra start options.** Minor 1 handed `prepare` a fresh
  `{ scenario, size, seed }`, so a host's own start fields (DropWatcher's `band` and `classFilter`)
  never arrived. Now `prepare`'s `opts` is a shallow copy of the table passed to `Start`, with
  `scenario`, `size` and `seed` set to the resolved values; the caller's table is never written.
  The library reads no other field, the timeline's `opts` stay `{ scenario, size, seed }`, and
  `refusal(opts)` still gets the caller's own table. **`Restart()`** (`SimTimeline.lua`) starts
  again with the same extra fields, every one but `seed`, which is fresh as before. The panel's
  Start row and picker run the typed `start` verb, which has no extra fields, so they are
  unchanged.

The key moves `1.1.1` -> `2.2.1`. Key `1.1.1` was carried only by the local `v1.75.0` tag, which
three adopters' run branches had re-vendored from, so its document is kept, Superseded, rather than
renamed.

**Previously, at `1.1.1`** (the local `v1.75.0` tag only): `SimPanel.lua` minor 1 joined the
major, the third file, paired on the shell's minor (`lib.__panelMinor` / `lib.__panelShellMinor`),
and the version key grew from `1.1` to `1.1.1`. It overwrites the shell's panel fallbacks with the docked step panel (*The panel*, below):
`ShowPanel`, `HidePanel`, `TogglePanel`, `IsPanelShown`, `RefreshPanel`, `ResetPanelPosition` and
`PanelRows`, the picker and the run controls, and the session-only placement. The descriptor's
`panel` fields now draw something: `title`, `stepLabel`, `stepTip`, `startTip`, `stopTip`,
`anchorTo` and `check`. `Sim.STRINGS` gains `PANEL_START`, `START`, `PANEL_STOP`, `RUN_ALL` (removed
at 2.3.5), `PAUSE`, `RESUME`, `RESTART`, `STOP`, `RANDOM` and `RAN_AGO`. No member of the shell or of
`SimTimeline.lua` changed. Neither `1` nor `1.1` was released: that document was
`version-1-docs.md`, then `version-1.1-docs.md`, until the key moved, on the release branch (the
unreleased-key rule).

**Previously, at `1.1`** (never released): `SimTimeline.lua` minor 1 joined the major and the key
grew from `1` to `1.1`, overwriting the shell's timeline fallbacks with the step machine and the
`RunVerb` fallback with the typed grammar (*The step machine* and *The verbs*, below).

## What this major is

**The in-client simulator's shell.** A host simulates the client by answering every client read
and every outward action from the simulator while a session runs. The host already routes those
through its own Compat table (compat), so the simulator's whole reach into the host is one
wrap of that table: the seam.

Three hosts simulate this way: DropWatcher wrote the seam first (`core/SimSeam.lua`), and
LootHistory and BankLedger would have copied it. The owner ruled the seam, the session and the step
machine into one major with one set of semantics
([#54](https://github.com/tusharsaxena/LibKa0s/issues/54)), so that a fix to "a guarded member never
reaches the client" is made once.

Depends on LibStub and `LibKa0s-Core-1.0` (minor 1 or newer), and on no addon framework. **No Core
member is called**: the gate is there so that a host holding a partial payload gets every module
absent rather than a working half.

## Members

Read straight off the LibStub table.

| Name | Since | Meaning |
|---|---|---|
| `Sim:NewSeam(compat, opts) -> seam` | 1 | Wraps the host's Compat table in place, once, and answers its seam. Below. |
| `Sim:Cover(seam, tbl, opts) -> keys` | **6** | Wraps a second host table in place under the seam (an instance's reads). *Covering a second table*, below. |
| `Sim:New(d) -> sim` | 1 | Binds one session to a seam and answers its instance. Below. |
| `STRINGS` | 1 | The built-in English lines, every key overridable through `d.L` (below). |
| `SAMPLE` | 3 | `{ retail = rows, forever = rows }`: the collection's sample characters, five per client. Read-only. *Sample characters*, below. |
| `Sample(client) -> rows` | 3 | A copy of one client's set; nil is the active client. *Sample characters*, below. |
| `SampleCrowd(client, n, seed) -> rows` | **5** | A copy of `n` sample people beyond the five, `0` to `CROWD_MAX`, the same for the same seed. *The crowd*, below. |
| `CROWD_MAX` | **5** | `64`: the largest crowd `SampleCrowd` answers, enough for a 40-player raid roster with the five. |
| `SAMPLE_YOU` | **9** | `{ retail = row, forever = row }`: the sample "you", one identity per client (name and realm only). Read-only. *The sample "you"*, below. |
| `SampleYou(client) -> row` | **9** | A copy of one client's sample "you"; nil is the active client. *The sample "you"*, below. |
| `SampleYouAs(client, classFile, spec) -> row` | **9** | The player's display identity in a test or sim: the sample name and realm with the player's real class and spec. *The sample "you"*, below. |
| `MAJOR` · `MINOR` | 1 | `"LibKa0s-Sim-1.0"` and the live minor. |
| `MODULES` | 1 | `{ Sim = <minor>, SimTimeline = <minor>, SimPanel = <minor>, SimPanelRender = <minor> }`: the live minors, and the values that pick this document. |

## Sample characters: `Sim.SAMPLE`, `Sim.Sample(client)` (`Sim.lua` minor 3), `Sim.SampleCrowd(client, n, seed)` (minor 5) and the sample "you" (minor 9)

The collection's one set of named sample characters: the protagonists a test mode, a sim or a showcase draws (LibKa0s#87; the owner's ruling Q4 of 2026-11-16 in Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`: the standard owns the naming convention, in preview-mode, and LibKa0s owns the data). They are pure data on the shell: no frame, no event, no read of the client until `Sample()` asks which client it is. They are not tied to `Sim:New`; a host's test mode reads them with no session.

### The naming convention

WowAddonStandards preview-mode mirrors this list (`STD-02` of the same run). `tests/test_sim_sample.lua` holds the library's data to it, case by case.

1. **Obviously fictional.** A character name, a surname and a pet name is one capitalized word of 2 to 12 letters (a name the client could hold) that **starts `Sample` or `Mock`**: `Samplehunter`, `Mockflame`, `Mockfang`. A guild follows the same pattern (`Sample Company`, `Mock Brigade`).
2. **Fixed fictional realms.** `Samplerealm`, and `Mockrealm` for a character from another realm. **Never a real realm name**, and so never a real-looking `Name-Realm` pair, and never a real player's name.
3. **The client's identity shape** (the standard's `clients` and `forever-quirks-§4`). Retail: `Name-Realm`, with a `specID` that is one of the class's own. WoW Forever: `First Surname`, with **no realm in the identity**, a class the client has (no Death Knight, Monk, Demon Hunter or Evoker), and a classic talent tree (1 to 3, in `LibKa0s-Role-1.0`'s `TALENT_GROUP_ROLE` order) in place of a spec ID, which is class-wide there and the client's alone.
4. **A pet only on a class that has one** (Hunter, Warlock).
5. **Names are data, never localized**, and never pass through a host's `L` table. A spec label in the data is English, for docs and tests; a host that draws a spec name asks the client for its own.
Rule 6 is **retired at minor 5** (LibKa0s#104). Through version 4.3.11.4 it read "The protagonists converge; roster pools do not": a host that seeded a crowd (DropWatcher's sim roster, MultiMeters' sim world) kept its own pool. Now **every named sample person comes from the library**: the five below, or `SampleCrowd`'s crowd. A host seeds the crowd for its determinism.

### The data

`Sim.SAMPLE` is `{ retail = { ... }, forever = { ... } }`, each an array of five character rows in this order. The same five people appear on both clients: only the identity shape and the spec form differ.

| # | `name` | Retail `fullName` · `specID` | Forever `fullName` · `tree` | `realm` | `classFile` | `spec` | `role` | `pet` |
|---|---|---|---|---|---|---|---|---|
| 1 | `Samplehunter` | `Samplehunter-Samplerealm` · 253 | `Samplehunter Mockstride` · 1 | `Samplerealm` | `HUNTER` | Beast Mastery | `DAMAGER` | `Mockfang` |
| 2 | `Sampleblade` | `Sampleblade-Samplerealm` · 70 | `Sampleblade Mockvale` · 3 | `Samplerealm` | `PALADIN` | Retribution | `DAMAGER` | — |
| 3 | `Mockflame` | `Mockflame-Mockrealm` · 63 | `Mockflame Samplewick` · 2 | `Mockrealm` | `MAGE` | Fire | `DAMAGER` | — |
| 4 | `Samplemender` | `Samplemender-Samplerealm` · 257 | `Samplemender Mockbrook` · 2 | `Samplerealm` | `PRIEST` | Holy | `HEALER` | — |
| 5 | `Mockshield` | `Mockshield-Mockrealm` · 73 | `Mockshield Sampleforge` · 3 | `Mockrealm` | `WARRIOR` | Protection | `TANK` | — |

A row's fields: `name`, `realm`, `fullName`, `classFile`, `spec`, `role`; Retail's `specID`; Forever's `surname` and `tree`; `pet` where the class has one. On Forever, `realm` is the sample stand-in for what the client's realm label would be, and it is **never part of `fullName`**. `SAMPLE` is read-only by contract: a host that wants to change a row takes a copy.

### `Sim.Sample(client) -> rows`

A fresh copy of one client's set, which the caller owns (a write to it never reaches `SAMPLE` or another host). `client` is `"retail"` or `"forever"`; nil asks `LibKa0s-Compat-1.0`'s `ClientKey()` **at call time** and answers Retail's set where Compat is absent or the client is neither. Anything else raises `Sample: unknown client "<value>"` at the caller's line.

### `Sim.SampleCrowd(client, n, seed) -> rows` (Since 5)

`n` sample people beyond the five, as a fresh array the caller owns, each row shaped as `Sample(client)`'s (`name`, `realm`, `fullName`, `classFile`, `spec`, `role`; Retail's `specID`; Forever's `surname` and `tree`; `pet` on a Hunter or a Warlock). Every row follows rules 1 to 5, and no crowd name, surname or pet is a protagonist's.

- **`client`** as `Sample` takes it: `"retail"`, `"forever"`, or nil for the active client through `LibKa0s-Compat-1.0` at call time (Retail without it). Anything else raises `SampleCrowd: unknown client "<value>"` at the caller's line.
- **`n`** an integer from `0` to `CROWD_MAX` (64); anything else, nil included, raises `SampleCrowd: n must be an integer from 0 to 64, got <value>`. A 40-player raid is you, the five and 34 of the crowd (or 39 of the crowd).
- **`seed`** a number, floored, or nil, which is seed `1`. **The same seed answers the same crowd on every call and every client load**, and a smaller crowd is the head of a larger one with the same seed, so a host that asks for more keeps its first people. The seed orders the 64 people, the order classes break ties in, and each spec; a non-number raises `SampleCrowd: seed must be a number or nil`.
- **The same people on both clients.** A seed names the same people in the same order on Retail and on WoW Forever; only the identity shape, the class (Forever has no Death Knight, Monk, Demon Hunter or Evoker) and the spec differ.
- **Roles balanced.** Slot `i` takes the role `TANK`, `HEALER`, `DAMAGER`, `DAMAGER`, `DAMAGER` in turn, so any crowd holds `floor((n + 4) / 5)` tanks, `floor((n + 3) / 5)` healers and the rest damage: a five-person group's shape, repeated.
- **Every class the client has.** Each slot takes the least-used class with a spec of its role (a pure damage class before a hybrid in a tie, so the hybrids are left for the tank and healer slots), so a crowd of at least the client's class count (13 on Retail, 9 on WoW Forever) holds every class.
- **Realms and pets.** Every third person is from `Mockrealm`, the rest from `Samplerealm` (on Forever the realm is the stand-in label, never part of `fullName`). Every Hunter and Warlock carries a pet from a fixed list (`Mockclaw`, `Mockimp`, ...), cycled in crowd order.

The default crowd's head (seed 1):

| # | `name` | Retail `fullName` · class spec · `specID` | Forever `fullName` · class spec · `tree` | `role` (Retail / Forever) | `pet` (Retail / Forever) |
|---|---|---|---|---|---|
| 1 | `Samplefrost` | `Samplefrost-Samplerealm` · WARRIOR Protection · 73 | `Samplefrost Mocklace` · WARRIOR Protection · 3 | `TANK` / `TANK` | — / — |
| 2 | `Samplecliff` | `Samplecliff-Samplerealm` · SHAMAN Restoration · 264 | `Samplecliff Mockcrag` · PRIEST Discipline · 1 | `HEALER` / `HEALER` | — / — |
| 3 | `Mockcopper` | `Mockcopper-Mockrealm` · ROGUE Assassination · 259 | `Mockcopper Samplecoin` · ROGUE Subtlety · 3 | `DAMAGER` / `DAMAGER` | — / — |
| 4 | `Samplelight` | `Samplelight-Samplerealm` · MAGE Frost · 64 | `Samplelight Mockhalo` · HUNTER Marksmanship · 2 | `DAMAGER` / `DAMAGER` | — / Mockclaw |
| 5 | `Samplecoal` | `Samplecoal-Samplerealm` · WARLOCK Destruction · 267 | `Samplecoal Mockkiln` · WARLOCK Demonology · 2 | `DAMAGER` / `DAMAGER` | Mockimp / Mockimp |
| 6 | `Samplepalm` | `Samplepalm-Mockrealm` · DEMONHUNTER Vengeance · 581 | `Samplepalm Mockreed` · PALADIN Protection · 2 | `TANK` / `TANK` | — / — |
| 7 | `Sampleiron` | `Sampleiron-Samplerealm` · EVOKER Preservation · 1468 | `Sampleiron Mockanvil` · SHAMAN Restoration · 3 | `HEALER` / `HEALER` | — / — |
| 8 | `Samplealt` | `Samplealt-Samplerealm` · HUNTER Beast Mastery · 253 | `Samplealt Mockbank` · MAGE Frost · 3 | `DAMAGER` / `DAMAGER` | Mockclaw / — |
| 9 | `Samplemarsh` | `Samplemarsh-Mockrealm` · PRIEST Shadow · 258 | `Samplemarsh Mockbog` · DRUID Feral · 2 | `DAMAGER` / `DAMAGER` | — / — |
| 10 | `Mockfrost` | `Mockfrost-Samplerealm` · DEATHKNIGHT Unholy · 252 | `Mockfrost Sampleice` · ROGUE Subtlety · 3 | `DAMAGER` / `DAMAGER` | — / — |

### The sample "you": `Sim.SAMPLE_YOU`, `Sim.SampleYou(client)`, `Sim.SampleYouAs(client, classFile, spec)` (Since 9)

The row that stands for **the player** wherever a test mode, a sim or a showcase would name them, so
no capture shows the real character's name or realm (LibKa0s#138). It is not one of the five and
not in the crowd: no name, surname or full name of it is any sample person's. Rules 1, 2, 3 and 5
of the convention bind it.

| Client | `name` | `surname` | `realm` | `fullName` |
|---|---|---|---|---|
| Retail | `Sampleself` | — | `Samplerealm` | `Sampleself-Samplerealm` |
| WoW Forever | `Sampleself` | `Mockmirror` | `Samplerealm` | `Sampleself Mockmirror` |

**The class and spec stay the player's** (the owner's ruling of 2026-12-13, `LK-138` of
Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`): only the name and realm are swapped, so a
class-colored row or a spec icon still shows what the player is playing. The row therefore has **no**
`classFile`, `spec`, `specID`, `tree`, `role` or `pet`.

- **`Sim.SampleYou(client) -> row`**: a fresh copy of the client's row, which the caller owns.
  `client` as `Sample` takes it (nil is the active client through `LibKa0s-Compat-1.0`, read at call
  time, Retail without it); anything else raises `SampleYou: unknown client "<value>"` at the
  caller's line.
- **`Sim.SampleYouAs(client, classFile, spec) -> row`**: the player's display identity, a copy of
  `SampleYou(client)` plus `classFile` and the spec as the client keys it, **Retail's `specID`,
  WoW Forever's talent `tree`** (1 to 3). Hand it the player's real values; either may be nil and is
  then absent from the row. A `classFile` that is not a string, or a `spec` that is not a number,
  raises `SampleYouAs: classFile must be a string or nil` / `SampleYouAs: spec must be a number or
  nil` at the caller's line; an unknown client raises as `SampleYou` does.
- **Swap at the display edge, never in a key.** A host that decides "is this row me" (Drop Watcher's
  `[YOU]`, a self-highlight) keeps comparing the real name or GUID and draws the sample identity
  only where it renders the label. Swapping the key breaks self-detection.
- **Real reads stay real outside test and sim.** The member is a stand-in for a test or sim fixture,
  never a privacy mode for live data.
- **The check.** Test kit revision 75's `Kit.assertNoRealName(M, fn)` runs a fixture with a
  sentinel identity behind `UnitName("player")` and the other player-name readers, and fails when
  the sentinel reaches a recorded frame text, tooltip line, paint region or chat line
  ([the kit document](../testkit/version-75-docs.md)).

### What a consumer owes

**At its re-vendor: nothing.** The two members are lib-level; the five hosts that check a Sim stub by name (BankLedger, KickCD, LootHistory, Skill Master, DropWatcher) compare it with the **instance** `Sim:New` builds, which gains no member, so no stub moves. A host that also stubs the library table by name adds `SAMPLE` and `Sample`, since 5 `SampleCrowd` and `CROWD_MAX`, and since 9 `SAMPLE_YOU`, `SampleYou` and `SampleYouAs`. **At adoption** (phase [3] of the same run), a host's own sample characters move onto the data and its names onto the convention; a host that reads them draws no named sample person with the library absent: its sample data degrades to unnamed rows, or to none, and never to a host-held list of the names above (preview-mode, *Sample characters*, after rule 6; anti-pattern #128).

## The seam: `Sim:NewSeam(compat, opts)`

Call it at file load, in a setup file the TOC loads **straight after** the host's Compat files (a
LOAD-BEARING TOC comment), before any other file can read a Compat member.

### Arguments

| Field | Required | Meaning |
|---|---|---|
| `compat` | yes | The host's own Compat table. Wrapped **in place, once**: a second `NewSeam` on the same table raises. |
| `opts.name` | yes | A non-empty string naming the seam in every error and debug line. |
| `opts.pure` | no | `{[key] = true}`. These members answer for nobody (secret guards, text helpers) and are never wrapped. |
| `opts.guarded` | no | `{[key] = fn}`. The safe answer while a session is active. A key that is not a wrapped member (pure, unknown, or not a function) raises at load, and so does an answer that is not a function. |
| `opts.debug` | no | `fn(tag, fmt, ...)`. The sink `Live` writes a traceback to until a session binds, with the tag `"Sim"`; once one binds, the traceback goes to the session's own `d.debug` as a `SIM` line. Anything but a function or `nil` raises. |

Members of `compat` that are not functions are left alone.

### The wrap rule

Every function member not in `opts.pure` is replaced by a closure whose idle path is one
upvalue-field test:

```lua
if state.active and (g or not state.bypass) then return answer(key, live, g, ...) end
return live(...)
```

`g` is `opts.guarded[key]`. `answer` calls the key's provider as `provider(fallback, ...)`, where
`fallback = g or live`; with no provider it calls `fallback(...)`.

- **Idle cost.** One table read per call, and no allocation (pinned by
  `tests/test_sim_seam.lua`). Arguments, returns and nil holes pass straight through.
- **The active flag is driven only by a bound session.** It is on from `sim:Start` until step (4)
  of the stop; at any other time the seam is idle and every member answers live, guarded members
  included. There is no other route to it, and no test hook.
- **A guarded member never reaches the client while a session is active**, inside `Live` included,
  and a provider's first argument is the guarded answer, never the live member, so no provider can
  reach the client by mistake. Idle, a guarded member calls live.

### Seam members

The seam is a plain table with exactly these four members, colon-called.

| Member | Contract |
|---|---|
| `seam:SetProvider(key, fn)` | Registers the provider `fn(fallback, ...)` for one wrapped key; `nil` releases it. **Raises** on a key that is not wrapped (pure, unknown or not a function): a typo is caught at load. **Raises** when a second non-nil provider is set for a key that already has one, even the same function: two owners of one answer is a bug. Release with `nil` first. A provider that is not a function raises. |
| `seam:Live(fn, ...) -> ...` | Runs `fn(...)` with bypass on: ordinary members answer live, guarded members stay guarded. Nesting-safe, and bypass is restored on every exit. An error is re-raised **with its original value** (`error(v, 0)`, so a table survives and a string gets no second position prefix), after its traceback is written to the debug sink; a sink that raises never masks the error. Nil holes in the returns survive. `fn` that is not a function raises. |
| `seam:Keys()` | The wrapped keys, sorted, as a fresh table each call, a covered table's included (each key once; since 6). For diagnostics and host coverage tests. |
| `seam:Unwrapped()` | The sorted keys of function members of `compat`, and of each covered table (since 6), that are neither pure nor still the seam's wrapper: a member added after `NewSeam` (or `Cover`), or one replaced by assignment. **A host suite MUST assert it is empty** after the whole addon loads. A non-function member and a replaced pure member are not escapes. |

### Covering a second table: `Sim:Cover(seam, tbl, opts)` (Since 6)

For a table of the host's that a library builds and the simulator must answer through: an
instance's reads (`LibKa0s-Verdict-1.0`'s `v.R`, which holds a real function member per read since
its `Verdict.lua` minor 3, LibKa0s#111). Call it once the table exists and **before** the providers
for its keys register.

| Argument | Required | Meaning |
|---|---|---|
| `seam` | yes | From `Sim:NewSeam`. Anything else raises (`seam must come from Sim:NewSeam`). |
| `tbl` | yes | The table, wrapped **in place, once**: a table `NewSeam` or `Cover` already wrapped raises, the seam's own Compat table included. Its non-function members are left alone, and it gets no metatable. |
| `opts.pure` | no | `{[key] = true}`, beside the seam's own `pure`: never wrapped. Name a member that is already a seam-wrapped Compat member (a host's own read it hands the library), so one call is not routed through the seam twice. |
| `opts.guarded` | no | `{[key] = fn}`: the safe answer while a session is active, for a key of `tbl` the seam does not guard. A key that is not a wrapped member of `tbl`, or an answer that is not a function, raises. |

- **One state.** Each wrapped member is the same closure `NewSeam` builds, over the seam's state:
  idle it costs one field test; active it asks the key's provider, `provider(fallback, ...)`, with
  `fallback` the guarded answer or **`tbl`'s** live member (so the same provider, registered once,
  answers `Compat.UnitClass` with the Compat member as its fallback and `v.R.UnitClass` with the
  library's read). `Live` reads it live; a guarded key stays guarded, inside `Live` included.
- **The guards carry over by name.** `NewSeam`'s `opts.guarded[key]` guards `tbl[key]` too; a key of
  `opts.guarded` wins over it.
- **Answers** the keys it wrapped, sorted, as a fresh table. `seam:Keys()`, `SetProvider` and
  `Unwrapped()` take them in from here on.

## The session: `Sim:New(d)`

Call it when the host's simulator module loads. It binds the seam `d.seam` names: **one seam binds
one session**, and a second `New` on the same seam raises, as does a seam `NewSeam` did not make.

### Descriptor

A missing required field raises in `New`, naming the field (Perf's `required()` style); an optional
field of the wrong type raises the same way.

| Field | Required | Contract |
|---|---|---|
| `name` | yes | The addon folder. Error text, the panel's close-mark folder, and its frame name, `<name>SimPanel`. |
| `seam` | yes | From `Sim:NewSeam`, not yet bound. |
| `slash` | yes | The typed prefix, for example `"/dw sim"`. |
| `deliver` | yes | `fn(event, ...) -> n`. Calls exactly the handlers the client's registration would call for this event, in order, and answers how many ran. **Any string is a legal event name** (`hook:<name>`, `GUILDBANK_FRAME_SHOWN`). Each call is `pcall`ed by the library; per-handler isolation is the host's. |
| `isStoodDown` | yes | `fn() -> bool`, read at call time. |
| `scenarios` | yes | `{ names = {ordered}, defs = { [name] = { label, sizes = {n, ...}?, timeline = fn(def, opts) -> steps } } }`. Every listed name needs a def with a `timeline` function; a name that is not in `names` is unknown to `Start`. **Read at call time** (since 2): `New` checks the entries present when it runs and accepts an empty `names` list, and a host may fill both tables in place afterwards; `Start` checks a def listed after `New` the way `New` would, and raises on the same errors. The panel's picker reads them at use too (since `SimPanel.lua` 2). |
| `prepare` | yes | `fn(session, def, opts, ready)`. Builds the host's world and calls `ready()`, sync or async. `opts` is a shallow copy of the table the host passed to `Start`, with `scenario`, `size` and `seed` set to the resolved values (since 2; at 1 it was a fresh `{ scenario, size, seed }`), so a host's own start fields reach it. The library reads no other field. |
| `play` | yes | `fn(step, session) -> detail?`. Drives one step's events through `sim:Fire`; its answer is the step's `detail`. It runs under `pcall`, and an error pauses the run (*The step machine*). |
| `refusal` | no | `fn(opts) -> line|nil`. Run **inside `seam:Live`**, so it reads the real world; it owns every host rule (stood-down wording, test mode, combat, instance, group, per-scenario prerequisites). The library adds no world rule and relaxes none. An error in it is re-raised by `Start` after `Live` writes its traceback. |
| `gate` | no | `fn(session) -> open, line?`. Checked before every step: by `Step`, by every `Run` tick and by the panel's click-ahead. Closed means the host's world has not settled (LootHistory passes its Reconciler settle, OWNER_SCOPE C.12). With no gate, the gate is always open (DropWatcher). A gate that raises counts as closed and writes a debug line. |
| `stepDelay` | no | A number, or `fn(step) -> seconds`: the pause after `step` before `Run` plays the next one. Default `2`. Read when each timer is set. The library reads no setting: a host passes a fixed constant, a function of the step (BankLedger's is `math.max(1.5, step.settle or 0)`), or a function that reads its own profile row at call time. That row, where a host ships one, is options-ui-§21's *Simulation step delay (seconds)* under a *Simulator* heading (BankLedger's and KickCD's `sim.stepDelay`, DropWatcher's, which predates the major); it is the host's setting and never written by a simulation (*Unsaved (C.11, narrowed)*, below). |
| `verbs` | no | `{ [verb] = { parse = fn(words) -> cmd|nil, run = fn(cmd, sim) -> ok, code, free = bool? } }`: the host's extra verbs, tried after the generic ones (*The verbs*). `words[1]` is the verb, lowercased. |
| `why` | no | `{ [code] = line }`: the line a host verb's failure code prints. |
| `usage` | no | `{ lines }`, printed verbatim after the library's usage. |
| `statusLine` | no | `fn(status, session) -> line|{lines}`, appended to the library's status line. An error in it is a debug line. |
| `stopText` | no | `{ [reason] = line }`. The stop line for a reason, the library's own reasons included. |
| `L` | no | Locale table. Any `STRINGS` key is overridden through `rawget`, so a locale table whose metatable answers an unknown key with the key does not shadow the built-in line. |
| `print` | no | `fn(line)`, read at call time. Default: `DEFAULT_CHAT_FRAME:AddMessage`. |
| `debug` | no | `fn(tag, fmt, ...)`, read at call time, tag `"SIM"`. Default: none. A sink that raises is ignored. |
| `panel` | no | Presentation only: `title`, `stepLabel`, `stepTip`, `startTip`, `stopTip`, `anchorTo`, `check`, `close` (**Since 7**; `"session"` **Since 8**), and the notification `onShown` (**Since 7**) (*The panel*, below). Any other key raises: there is no `button` and no `tooltip` (the library draws its own button and uses GameTooltip) and no `store` (the panel position is session-only, nothing is written to SavedVariables). OWNER_SCOPE C.7 and C.11. |

### What is read at use, and what is fixed

A host may fill any descriptor table in place after `New`, or assign an optional field for the
first time, and the library reads the new value at its next use: `scenarios` (`Start`, the step
machine, the verbs, the panel and its picker), `verbs`, `why`, `usage`, `statusLine`, `stopText`,
`L`, `print`, `debug`, `refusal`, `gate`, `stepDelay`, `isStoodDown`, `deliver`, `prepare`, `play`,
`slash`, and the `panel` fields `title`, `stepLabel`, `stepTip`, `startTip`, `stopTip` and
`anchorTo`. `tests/test_sim_panel.lua` pins each of them filled or reassigned after `New`, in its last two cases
(among them `Run`'s tick reading a late `stepDelay` and the panel docking to a late `anchorTo`). Fixed, on purpose:

- **`seam`** is bound at `New`: one seam binds one session, and a later `d.seam` is never read.
- **The descriptor's checks** (the required fields, the optional fields' types, the `panel` keys)
  run at `New` only. A field assigned later is not type-checked; every reader guards its type and
  treats a wrong one as absent. A scenario def listed later is checked by `Start` instead.
- **`name`** names the panel's frame (`<name>SimPanel`) and its close mark's addon folder when the
  panel is built, on the first `ShowPanel`: a frame's global name cannot change.
- **`panel.check`** is read when the panel is built, on the first `ShowPanel`, because the done
  mark is a texture created with each row. A host sets it before the panel is first shown.
- **`panel.close`** is read when the panel is built, on the first `ShowPanel`: the close mark and
  the `UISpecialFrames` entry are made then. Under `"session"` the pin then follows the session
  (Since 8); a value assigned after the build is never read.
- **A session's steps** are built from its def's `timeline` once, on the session's first read, and
  are that session's for its life (the timeline is pure; a restart builds them again).

### Instance members

Colon-called. Every member is a closure over the instance's private state; the instance carries no
public `active` or `delivering` field and **no `Live`** (the one `Live` is on the seam).

| Member | Contract |
|---|---|
| `sim:Start(opts) -> ok, line` | `opts = { scenario, size?, seed?, ... }`: any other field is the host's own, passed through to `prepare` untouched (since 2). The scenarios are read when `Start` is called (since 2); a listed scenario whose def is malformed raises, naming the field, as `New` would. Refusals, in this order, each printed and answered `false, line`: (1) an unknown scenario, `UNKNOWN_SCENARIO` with the scenario names as they stand; (2) `ALREADY_RUNNING` (a session is live or stopping); (3) `refusal(opts)`, inside `seam:Live`; (4) the backstop, `isStoodDown()`, `STOOD_DOWN`. Then the session `{ sim = true, scenario, size, seed, startedAt = time(), events = 0 }`, the seam on, `STARTED` printed (formatted with the def's `label`, else the scenario name), `prepare` called under `pcall` with the resolved copy of `opts` and a `ready` bound to this session, then (since 5) `ShowPanel()` under `pcall`, and listeners told. `size` is set only when the def has `sizes` (`0`, the default, means random); `seed` defaults to a time-derived integer that differs on every start. A `prepare` error becomes `Stop("error")`; when the session ends inside `prepare`, `Start` answers `false` with no line, the stop line having printed. |
| `sim:Stop(reason) -> bool` | The stop below. `reason` defaults to `"stop"`. Answers `false` when idle and when a stop is already under way. |
| `sim:IsActive()` | True from `Start` until step (4) of the stop. |
| `sim:IsDelivering()` | True only inside `Fire`, nesting-safe; false again once a session that ended inside `deliver` returns. Hosts use it to tell a simulated input from a real one. |
| `sim:Session()` | The live session table, or nil. **Host fields go on this table** (the host bag: a world, members, a log); the library's fields on it are read-only by convention. Timers and internals are not on it. |
| `sim:Fire(event, ...) -> n` | `0` unless a session is active and not stopping. An observed stand-down (`isStoodDown()` true while active) first calls `Stop("standDown")` and answers `0`. Otherwise it counts the event, writes a debug line, sets delivering, `pcall`s `deliver(event, ...)` and restores delivering; an error is a debug line and answers `0`. |
| `sim:After(delay, fn) -> handle|nil` | A session timer (`C_Timer`): nil when idle or stopping. `fn` runs under `pcall`, only while the same session is live. `handle:Cancel()` cancels it **and forgets it**; every live handle is canceled at stop. |
| `sim:OnStopGuarded(fn)` | Registers `fn(session)`, run at stop **while the seam still answers**. Permanent and ordered, normally at file load. |
| `sim:OnStop(fn)` | Registers `fn(session, reason)`, run at stop **after the seam is off**. Permanent and ordered. |
| `sim:DeliverForCleanup(event, ...) -> n` | Delivers through `deliver` **only during the OnStop phase**, with the seam off, and answers `0` at any other time **and while `isStoodDown()`** (OWNER_SCOPE C.3). For undoing an edge the simulation raised. |
| `sim:Status() -> t` | `{ active, scenario, size, seed, startedAt, events, ready, pos, total, playing, paused, settling }`. While idle, or when `SimTimeline.lua` is absent, `pos` and `total` are `0` and the three flags `false`. A fresh table each call; a host merges its own fields into its copy. |
| `sim:AddListener(fn)` | Registers `fn(sim)`, run under `pcall` on every transition: start, ready, step, run, pause, stop (and a gate that closes under a step). Permanent. |

**Fallbacks.** When `SimTimeline.lua` or `SimPanel.lua` has not attached, the instance still
answers every member it owns: `Steps()` and `PanelRows()` answer `{}`, `Step()` answers
`nil, "absent"`, `Run`, `Pause`, `Resume` and `Restart` answer `false, "absent"`, `RunVerb` prints
`NO_TIMELINE` and answers `false, "absent"`, `ShowPanel`, `TogglePanel` and `IsPanelShown` answer
`false`, and `HidePanel`, `RefreshPanel` and `ResetPanelPosition` do nothing. The attach files
overwrite them through an internal handshake (`lib.__AttachTimeline`, `lib.__AttachPanel`, and the
ctx table `New` hands both) that is not contract. At this version both attach in a full payload;
`SimPanel.lua` stays out when its attach-file floor is unmet, and the panel members are then the
fallbacks while the seam, the session, the step machine and the verbs work unchanged.

## The step machine (`SimTimeline.lua`)

A session's steps are its scenario's `timeline(def, { scenario, size, seed })`, built the first
time the session is read. A step is the host's table with at least `kind`; the library adds
`ranAt`, `detail` and `index` to a step that has run, and **writes nothing else into it**. A step's
label in the lines below is `d.panel.stepLabel(step, i, steps)` when the host gives one, else
`step.label`, else `step.kind`.

| Member | Answers | Contract |
|---|---|---|
| `sim:Steps()` | the live list | The session's steps, the same table each call. `{}` while idle. |
| `sim:Step()` | `step` or `nil, code` | Codes: `notRunning`, `building` (until the session's `ready()`), `done`, `settling`, `failed`. `settling`: the gate is closed; its line, else `SETTLING`, is printed and the step does not advance. On success it advances `pos`, `pcall`s `play`, stamps `ranAt`, `detail` (`play`'s answer) and `index`, prints `STEP_LINE` and tells listeners. **A `play` error** counts the step as run with detail `ERROR`, pauses the run, writes the error to the debug sink, prints `STEP_FAILED` and answers `nil, "failed"`. **Since `SimTimeline.lua` 3:** a playing run is held first (*The auto-run and the hold rule*, below), and after the step plays or settles the run is left `paused` while steps remain. |
| `sim:Run()` | `true` or `false, code` | Codes: `notRunning`, `building`, `playing`, `done`. Clears `paused`, tells listeners and plays to the end: the first tick runs at once, and each tick checks the gate. Closed: it re-polls after `GATE_POLL` (0.25 s) without advancing, printing the gate's line once per settling spell. Open: it plays a step and sets the next tick after `stepDelay(step)`. `playing` is true from `Run` until the run finishes, pauses or stops. |
| `sim:Pause()` | `true` or `false, code` | Code: `notPlaying`. Cancels the pending tick or poll, **leaving no live timer**, and sets `paused`. An armed run still building pauses too, and its first tick is then never scheduled (since `SimTimeline.lua` 3). |
| `sim:Resume()` | `true` or `false, code` | Codes: `notPaused`, then `building` or `done` with `paused` **kept** (since `SimTimeline.lua` 3; at 2 the flag was cleared first and lost). Otherwise clears `paused` and answers `Run()`. |
| `sim:Restart()` | `true` or `false, code` | Code: `notRunning`. `Stop("restart")`, then `Start{ scenario, size, ... }` with a **fresh seed**, so `prepare` runs again; the host's extra start fields the session was started with are carried, every one but `seed` (since 2). A refusal is printed by `Start` and answered `false, "refused"`. |

**The end.** When the step that plays is the last one, whether `Step`, `Run` or the click-ahead
played it, `FINISHED` is printed, formatted with `d.slash`, the playing slot and `paused` clear and
listeners are told.

**The auto-run and the hold rule (since `SimTimeline.lua` 3).** The verb layer arms a run, the
members do not. `RunVerb("start …")` and `RunVerb("restart")` (and so the picker's `START`, the
idle Start row and the controls' `RESTART`) arm the new session's run once `Start` or `Restart`
answers true: `playing` is true from then on, **the building phase included**, and the first tick
is scheduled through `sim:After(0, …)` once `ready()` has fired, at once if it already has, else
from the listener the timeline registers first on the instance at attach. Every later tick waits
`stepDelay(step)`. `sim:Start(opts)` and `sim:Restart()` called as members arm nothing: such a
session waits, and `Run` (the panel's `RESUME`, which sends `run` for it) plays it. A manual act
(`Step`, and the click-ahead) **holds** a playing run before it acts: it cancels the pending tick
or poll and leaves `playing` false and `paused` true, so a click does exactly what its row says
and never plays beside the run. The hold happens only when the act can proceed past its blocked
codes. After the act the run stays `paused` while steps remain. Host verbs (`d.verbs`) do not
hold: they inject beside the timeline and are not steps, so a host that wants a quiet timeline
tells its player to pause first.

**The session token (OWNER_SCOPE C.1).** `Step`, every `Run` tick and the click-ahead capture the
session before `play` and bail if it changed during `play` (a `Stop` or a `Restart` from inside the
host's own `play`): no stamp, no `STEP_LINE`, no next tick. A `ready()` from an earlier session is
ignored (*`ready()`*, above), so a restart during an async `prepare` cannot ready the new session.

**Timers.** Every tick and poll is the session's own `sim:After`, so it dies with the session:
`Stop`'s step (1) cancels the pending one and forgets the run.

**The click-ahead is internal (OWNER_SCOPE C.7).** The panel's click on a row ahead plays every step
up to and including that row, back to back with no `stepDelay`, honoring the gate by polling, and
synchronous while the gate stays open; a step failure or a `done` / `notRunning` answer ends it,
and ending short of the last step leaves the run `paused` (since `SimTimeline.lua` 3). It is a
file-local function the panel receives through the attach handshake, **never an instance member**
(`sim.RunTo` is nil). It occupies `Run`'s `playing` slot (C.2): while its gate poll is pending,
`Run` answers `playing`, and `Pause` and `Stop` cancel it. A click-ahead while anything plays (a
`Run`, an armed run, or another click-ahead's poll) holds it and retargets (since `SimTimeline.lua`
3; at 2 it answered `playing`).

## The panel (`SimPanel.lua`)

A docked window listing the session's steps as clickable rows, each beside the slash command that
does the same thing, with the scenario picker under them while no simulation runs and the run
controls while one does. It teaches the typed form while the player clicks: **the click path is the
typed path.**

**Attach-file floor.** `SimPanel.lua` attaches only with `LibKa0s-Core-1.0` ≥ 9 (the width-only
resize) and `LibKa0s-Widgets-1.0` present (the picker's `W.Dropdown`). With the floor unmet the file
returns before it registers, `MODULES.SimPanel` is absent, and the shell's panel fallbacks answer;
a headless simulator (seam, session, timeline, verbs) is never lost to a missing panel.

**The renderer is library-internal (LK-11's outcome B, [#53](https://github.com/tusharsaxena/LibKa0s/issues/53)).**
The owner's scope made the step panel a public widget, `W.StepPanel`, only if Perf's panel could be
rebuilt on it with every Perf suite passing unedited. It could not, so there is **no public step
panel**: the renderer is `SimPanelRender.lua`'s (a section of `SimPanel.lua` until `SimPanelRender.lua` 1), with no contract a host may read,
and a deliberate duplicate of `PerfPanel.lua`'s renderer (the same geometry, palette and chrome;
each file's header names the other). The library's own suites reach it through
`lib.__StepPanel`, an **internal test seam** under `library-stack-§7`'s `__` clause: no host reads
it, the members manifest leaves it out, and it may change or go with a minor bump.

**The skin owner (minor 7).** The renderer's `addonName`, which the adapter fills with the
descriptor's `name`, is the panel's skin owner once that addon registered with `LibKa0s-Skin-1.0`;
see [What changed at this version](#what-changed-at-this-version) for what an owned panel paints.

### Rows

`Start`, then one row per timeline step, then `Stop`. A row is addressed by its **index**, because
step keys repeat: `0` for Start, `i` for timeline step `i`, `#steps + 1` for Stop. States are Perf's
set and no other: `done`, `busy`, `ready`, `locked`, `cancel` (no new state, ever).

| Row | State | Actionable |
|---|---|---|
| Timeline row before `pos` | `done` | no |
| Timeline row at `pos` | `busy` while the run plays or the gate holds the next step, else `done` | no |
| Timeline row at `pos + 1` | `ready` | yes: the typed `step` |
| Timeline rows further ahead | `locked` | **yes**: the click-ahead plays every step up to and including it |
| Any timeline row while idle, stopping, or before the session's `ready()` | `locked` | no |
| Start | `ready` while idle (`locked` while no scenario is listed), `busy` until `ready()` (and while stopping), then `done` | only while idle, and a scenario is listed |
| Stop | `cancel` while a session runs, else `locked` | only while a session runs |

- **Row layout.** A status dot at x 8, the label from x 26, and the command right-aligned 10 in
  from the row's right edge at its natural width. The label is one line (word wrap off) and bounded
  on the right 8 short of the command's left edge, or at the row's right inset (10) when the row's
  command is nil or empty, so a label too long for its row ends in an ellipsis and never runs under
  the command (2.3.5). The bound is anchors, not a width, so widening the panel shows more of the
  label. The full label is the tooltip's first line, which every row the adapter composes shows.
- **Command column.** Start: `slash .. " start " .. name`, plus `" " .. size` when the picked
  scenario has sizes and a size other than random (`0`) is picked. A timeline row:
  `slash .. " step"`. Stop: `slash .. " stop"`.
- **Labels.** Start: `PANEL_START` with the scenario's `label` (else its name). A timeline row:
  `d.panel.stepLabel(step, i, steps)`, else `step.label`, else `step.kind`. Stop: `PANEL_STOP`.
- **Tips.** Start: `d.panel.startTip`; a timeline row: `d.panel.stepTip(step, i)`; Stop:
  `d.panel.stopTip`. Each is a list of lines, a line being `{ left, right? }` or a string; a done
  row adds `RAN_AGO` (Start from the session's `startedAt`, a step from its `ranAt`), formatted
  with `12s`, `3m` or `2h`. The tip is drawn on GameTooltip, the row's label as its title and a
  `{ left, right }` line as a double line; an owned panel colors the title and the left column `gtip.title` and
  every other line `gtip.value` (minors 8 and 10), an owner-less one names no title color and draws `0.9, 0.82, 0.5` and white. A disabled
  row shows its tip too (minor 3): every row has
  `SetMotionScriptsWhileDisabled(true)`, without which the client runs no `OnEnter` on it.
- **Preview while idle.** The rows are the picked scenario's `timeline(def, { scenario, size,
  seed = 0 })` at `pos` 0, every step `locked`. The timeline is pure, so composing plays nothing;
  one that raises previews no steps and writes a debug line.

`sim:PanelRows()` answers exactly these rows as a fresh list of fresh tables
`{ key, index, label, command, state, actionable, tip }`, where `key` is `"start"`, `"step"` or
`"stop"`. It is published so a host suite asserts its rows without reaching a `__` field, and it
composes whether or not the panel was ever shown.

### Clicks

A click re-composes the rows from the live model and re-checks `actionable` at the clicked
position, so **a stale row never acts** (a row painted actionable on a panel that has not repainted
since does nothing). Then: Start runs `RunVerb("start <name> [size]")`; Stop runs
`RunVerb("stop")`; the `ready` row runs `RunVerb("step")`; a row ahead runs the internal
click-ahead (*The step machine*), whose per-step lines are the typed ones, and a failure code it
answers prints its WHY line. A click on a step row while the run plays **holds the run first**, then
acts (since `SimPanel.lua` 5 and `SimTimeline.lua` 3, the hold rule), so the run is left paused and
`RESUME` continues it; at 2.2.4 a click ahead printed `PLAYING` there and played nothing. Every
action is a verb or the click-ahead, so a click prints exactly what typing prints.

### The footer

- **Idle: the picker.** A scenario `W.Dropdown` built from `scenarios.names` and each def's
  `label`; a size `W.Dropdown`, shown only when the picked def has `sizes`, offering `RANDOM` (`0`)
  then each size; and a `START` button that runs the same verb the Start row does. The picker starts
  on the first scenario, and while a session runs it follows the session's scenario. The choice is
  read at use (since `SimPanel.lua` 2): while the picked def resolves it stands, otherwise the first
  name `scenarios.names` lists at that moment, so scenarios filled after `New` are picked up; with
  none listed, `START` is disabled. The scenario dropdown takes the width the bar leaves (everything left of
  `START`, less the 90-wide size dropdown and its gap while that is shown) and keeps its label on
  one line (since `SimPanel.lua` 4).
- **Running: the controls (since `SimPanel.lua` 5).** Three equal buttons spanning the bar
  (`CONTROL_W` = `floor((360 - 2 * 6) / 3)` = 116, at x 0, 122 and 244): `PAUSE` / `RESUME`,
  `RESTART` (`restart`) and `STOP` (`stop`). While the run plays the first reads `PAUSE` (verb
  `pause`, enabled). Otherwise it reads `RESUME`, enabled while the world is ready and steps
  remain, and sends `resume` when the run is paused or `run` when it is merely waiting (a session
  started through the member); its tooltip names the verb it sends. There is **no Run all**: a
  start from the picker or the Start row, and a Restart, play on their own. `RESTART` and `STOP`
  are always enabled. Every control is a verb.
- **The button** is the library's own: a Core-skinned box with a centered label, the link color
  under the pointer (`text.link`, Ka0s Default's orange, from `SR2-L3`; gold before), gray while disabled, and a GameTooltip naming its typed command, shown while disabled
  too (minor 3). There is no
  `d.panel.button` and no `d.panel.tooltip` (OWNER_SCOPE C.7).

### Refresh and visibility

- A shown panel repaints on **every listener notification** (a typed verb, a click, a timer step,
  ready, stop), and its height follows the row count, the width-only resize bounds re-pinned
  whenever the count changes (OWNER_SCOPE C.5).
- `ShowPanel()` answers `false` and does nothing **while `isStoodDown()`**. The stop hides the panel
  when it runs stood down (step 6) and repaints it otherwise.
- Every non-click way the picker leaves the screen closes the shared dropdown menu (Widgets'
  `CloseMenu`), so none leaves it orphaned: `HidePanel()`, Escape (the frame's `OnHide`, since
  `UISpecialFrames` hides the frame without going through `HidePanel`), and a typed start that
  swaps the picker out for the controls.
- **`d.panel.onShown(shown)`** (Since 7, `SimPanel.lua` 12) hears every change of the window's own
  shown flag exactly once, whatever moved it: `ShowPanel`, `HidePanel`, the close mark and Escape.
  It is edge-detected against the last answer rather than fired per script: the client's `Show`
  fires `OnShow` from inside itself and the check after `ShowPanel` then sees no change; a parent
  hide fires `OnHide` while the flag stays set, which is no edge.

### Placement (session-only)

1. **A point dragged this session wins.** On drag stop the panel's point is remembered in the
   instance's memory and nowhere else: **nothing is written to SavedVariables**, and there is no
   `d.panel.store` (OWNER_SCOPE C.11). A `/reload` forgets it.
2. Else it **docks right** of `d.panel.anchorTo()`, `DOCK_GAP` (8) px from it, top edges aligned,
3. or **left** of it when the right has no room on the screen,
4. or **floats** at `CENTER` +420 when neither side fits, or when `anchorTo` is absent or answers
   nil.

It is placed on **every** `ShowPanel`, so with no dragged point it redocks to wherever the anchor is
now. `ResetPanelPosition()` forgets the dragged point and, when the panel is shown, redocks it at
once.

**The tool window scale** (since `SimPanel.lua` 14): the side is chosen in `UIParent`'s units, the gap and
the float are the same distance on screen at every scale, and a dragged point keeps the scale it was
read at, so the panel opens where it was dropped. A live change grows the panel around its center: a
dragged panel remembers that place, a docked one docks again on its next show.

### Instance members

| Member | Contract |
|---|---|
| `sim:ShowPanel() -> bool` | Builds the panel on first use, places it and shows it. `false` while stood down, and headless (no `CreateFrame`). |
| `sim:HidePanel()` | Hides it (and the shared dropdown menu). |
| `sim:TogglePanel() -> bool` | Hides a shown panel (`false`), else `ShowPanel()`. |
| `sim:IsPanelShown() -> bool` | Whether it is shown. |
| `sim:RefreshPanel()` | Repaints a shown panel; a no-op otherwise. |
| `sim:ResetPanelPosition()` | Forgets the dragged point (above). |
| `sim:PanelRows() -> rows` | The composed rows (above). Pure. |

### `d.panel` fields (presentation only)

| Field | Default | Contract |
|---|---|---|
| `title` | `PANEL_TITLE` formatted with `name`, so `name .. " - SIM"` (since `SimPanel.lua` 11; `name .. " - Simulation"` before) | A string, or `fn() -> string`, re-read on every repaint. |
| `stepLabel` | `step.label`, else `step.kind` | `fn(step, i, steps) -> string`. Also names a step in `STEP_LINE` and `STEP_FAILED`. |
| `stepTip` | none | `fn(step, i) -> { lines }`. |
| `startTip`, `stopTip` | none | `{ lines }`, or a function answering them. |
| `anchorTo` | none (float) | `fn() -> frame|nil`: the window the panel docks beside. |
| `close` | `true` | **Since 7** (`SimPanelRender.lua` 5). A boolean, or since 8 the string `"session"`. `false` pins the panel: no close mark and not on `UISpecialFrames`, so Escape does not close it; `HidePanel()` still does. Read when the panel is first built. **`"session"`** (**Since 8**, `SimPanel.lua` 13, `SimPanelRender.lua` 6) pins it only while `IsActive()`: no close mark (settings takes the corner) and off `UISpecialFrames` while a session runs, both back on the idle panel, synced on every start, stop, `ShowPanel` and `HidePanel`. Any other value raises at `New`. preview-mode's pinned panel. |
| `onShown` | none | **Since 7.** `fn(shown)`, called once per change of the window's shown flag (*Refresh and visibility*, above). Not presentation but a notification; a function or absent, anything else raises at `New`. |
| `check` | none (the dot only) | The done mark's texture path, **host-passed** (for example the host's `NS.Icon("confirm")`), drawn over a hidden dot and tinted with the state color. The library draws no icon of its own here, so the set of library-drawn icons does not grow; the host declares the icon it resolves on its own `LibKa0s icons:` line. |

A callback that raises is a debug line and its default.

## The verbs: `sim:RunVerb(line) -> ok, code` (`SimTimeline.lua`)

One grammar for every host's `/<slash> sim`. Every result is printed through `d.print`. The line
is split on whitespace and its first word, the verb, is lowercased.

| Typed | Effect | Answers |
|---|---|---|
| (empty, or blank) | The status line, then the usage, then `ShowPanel()`; nothing starts | `true` |
| `start <name> [size]` | `Start{ scenario = name, size = tonumber(size) }`. The name matches a scenario exactly, else ignoring case. With no name, the usage. **Since `SimTimeline.lua` 3** it then arms the run, which plays on its own (*The auto-run and the hold rule*). The panel opens with the start (`Sim.lua` 5: every successful `Start` shows it) | `true`; `false, "refused"` (Start printed its line, nothing armed); `false, "usage"` |
| `run` · `step` · `pause` · `resume` · `restart` | The control of the same name, printing exactly its own lines. `run` is the synonym of `resume`, and the way to play a member-started session. A `restart` that answers true arms the new session's run (since `SimTimeline.lua` 3) | `true` or `false, code` |
| `stop` | `Stop("stop")` | `true` |
| `status` | The status line | `true` |
| `panel` | `TogglePanel()` | `true` |
| a key of `d.verbs` | The host's verb (below) | its `ok, code` |
| anything else, `help` included | The usage | `false, "usage"` |

- **There is no `help` verb (OWNER_SCOPE C.7).** `help` is an unknown word, and the usage it prints
  is the help. A host that defines its own `help` in `d.verbs` gets it, like any host verb.
- **The generic verbs win.** A host verb with a generic verb's name is never reached.
- **Free verbs** run idle: the empty line, `status`, `start`, `panel`, and a host verb marked
  `free = true`. Every other verb prints `NOT_RUNNING` and answers `false, "notRunning"` while no
  session is active, before its control or its `parse` is called.
- **WHY lines.** A failure code prints the library's line for it (`notRunning` → `NOT_RUNNING`,
  `building` → `BUILDING`, `playing` → `PLAYING`, `done` → `DONE`, `settling` → `SETTLING`,
  `notPlaying` → `NOT_PLAYING`, `notPaused` → `NOT_PAUSED`), else `d.why[code]`, else nothing. A
  code whose line has already printed is **silent**: `refused` (the refusal line), `failed`
  (`STEP_FAILED`) and `usage`; and a typed `step` on a closed gate answers `settling` after `Step`
  printed the gate's own line, so it prints no second one.
- **A host verb** is `parse(words)` then `run(cmd, sim)`, each under `pcall`. `parse` answering
  `nil` prints the usage (`false, "usage"`). An error in either writes a debug line, prints
  `VERB_FAILED` and answers `false, "error"`. `run`'s failure code prints its WHY line by the rule
  above, so a host verb may answer a library code too.
- **The status line.** Idle: `STATUS_IDLE` with the scenario names. Running: `STATUS_RUNNING` with
  the scenario (`STATUS_SIZE` adds the size when the scenario has sizes, `STATUS_RANDOM` for `0`),
  the seed, `pos` of `total` and a state word: `STATE_BUILDING` before `ready()`, else
  `STATE_DONE` once every step has run, else `STATE_SETTLING`, `STATE_PLAYING`, `STATE_PAUSED`, or
  `STATE_WAITING`. Then `d.statusLine(Status(), Session())`, a line or a list.
- **The usage.** The ten `USAGE_*` lines, each formatted with `d.slash`, then `d.usage` verbatim.
- **The click path is the typed path.** The panel calls `RunVerb` (or the internal click-ahead,
  which prints the same per-step lines), so a click prints exactly what typing prints.

**Host wiring** (documented, not enforced): one Slash-1.0 feature-verb row,
`{ "sim", desc, function(rest) NS.Sim:RunVerb(rest) end }`. Being a feature verb, the dispatcher
refuses it while the addon is disabled. That row is one of **three surfaces onto one handler, and no
key binding** (preview-mode, *The in-game simulator*, standard v2.99.0/v2.100.0): the Slash-1.0 `sim`
feature-verb row; the launcher's *Sim mode* entry (`toggleSim`, launcher-§2, Launcher minor 7); and
the *Sim mode* checkbox in General → Master controls (options-ui-§15, OptionsCompose minor 19). The
checkbox shows live state and is never persisted. The key binding stays *Show window*'s
(launcher-§6). OWNER_SCOPE C.11's lone-verb reading is superseded by these rulings (H7).

### `ready()` (OWNER_SCOPE C.1)

`ready` is bound to the session that issued it. A `ready()` from an earlier session (after a
restart, or a stop then a start), a second `ready()` from this one, and a `ready()` during a stop are
ignored. The first good call sets `Status().ready` and tells listeners.

### The stop

`Stop` sets `stopping` as it is entered; that is what makes it **re-entrancy-safe**: a `Stop` from
inside `Fire` → `deliver`, from a stop callback or a listener, or a second `Stop` in a row is a no-op
answering `false`. Each step after (1) runs under `pcall`, so one that raises never skips the rest.

1. Cancel the run and every session timer.
2. `stopping`: `IsActive()` stays true and the seam still answers, but `Fire` and `After` refuse.
3. The `OnStopGuarded` list.
4. The seam off; the session and delivering cleared; the cleanup phase entered.
5. The `OnStop` list (`DeliverForCleanup` is legal here).
6. The cleanup phase left; the panel hidden if `isStoodDown()`, else repainted; listeners told.
7. The stop line: `stopText[reason]`, else the library's line for `stop` (`STOPPED`), `restart`
   (`STOPPED_RESTART`) and `error` (`STOPPED_ERROR`), else `STOPPED_REASON` formatted with the
   reason. Then one debug line with the event count and the reason.

The library emits four reasons itself: `stop`, `restart`, `error` and `standDown` (the self-stop
backstop in `Fire`, which prints `STOPPED_REASON` unless `stopText.standDown` says otherwise). Every
other reason comes from the host.

**Simulated delivery swallows errors on purpose.** A live dispatcher rethrows the first error; `Fire`
turns an error in `deliver` into a debug line and answers `0`, so a session survives a bad handler.

### STRINGS

| Key | Built-in |
|---|---|
| `STARTED` | `Simulation started (%s).` Neutral: **it makes no saved-data claim**, because that guarantee is the host's, and each host overrides it with its own line. |
| `STOPPED` | `Simulation stopped.` |
| `STOPPED_RESTART` | `Simulation stopped to restart.` |
| `STOPPED_ERROR` | `Simulation stopped: it failed to build. The debug log has the error.` |
| `STOPPED_REASON` | `Simulation stopped (%s).` |
| `ALREADY_RUNNING` | `A simulation is already running.` |
| `STOOD_DOWN` | `A simulation cannot start while the addon is disabled.` |
| `UNKNOWN_SCENARIO` | `Unknown scenario '%s'. Scenarios: %s.` |
| `NOT_RUNNING` | `No simulation is running.` |
| `NO_TIMELINE` | `The simulator's timeline is not loaded (SimTimeline.lua).` |
| `BUILDING` | `The simulation is still building its world.` (`SimTimeline.lua`, as are the keys below) |
| `PLAYING` | `The simulation is already playing.` |
| `NOT_PLAYING` | `The simulation is not playing.` |
| `NOT_PAUSED` | `The simulation is not paused.` |
| `DONE` | `Every step of the simulation has run.` |
| `SETTLING` | `Waiting for the simulated world to settle.` The gate's own line wins when it gives one. |
| `STEP_LINE` | `Simulation step %d of %d: %s.` (position, total, label) |
| `STEP_FAILED` | `Simulation step %d of %d failed: %s. The run is paused; the debug log has the error.` |
| `FINISHED` | `Simulation finished: %s stop ends it.` (`d.slash`) |
| `ERROR` | `error`: a failed step's `detail`. |
| `STATUS_IDLE` | `Simulation: idle. Scenarios: %s.` (the scenario names) |
| `STATUS_RUNNING` | `Simulation: %s, seed %s, step %d of %d, %s.` (scenario, seed, position, total, state word) |
| `STATUS_SIZE` | `%s (size %s)` (scenario, size) |
| `STATUS_RANDOM` | `random`: size `0`. |
| `STATE_BUILDING` · `STATE_PLAYING` · `STATE_PAUSED` · `STATE_SETTLING` · `STATE_WAITING` · `STATE_DONE` | `building` · `playing` · `paused` · `settling` · `waiting for a step` · `finished` |
| `VERB_FAILED` | `Simulation verb '%s' failed. The debug log has the error.` |
| `USAGE_BARE` | `%s: the status, this usage and the step panel.` (each `USAGE_*` takes `d.slash`) |
| `USAGE_START` | `%s start <scenario> [size]: start a simulation. It plays at once; pause it to step by hand.` (since `SimTimeline.lua` 3) |
| `USAGE_RUN` | `%s run: play the remaining steps (the same as resume).` (since `SimTimeline.lua` 3) |
| `USAGE_STEP` | `%s step: play the next step.` |
| `USAGE_PAUSE` | `%s pause: pause a run.` |
| `USAGE_RESUME` | `%s resume: resume a paused run.` |
| `USAGE_RESTART` | `%s restart: start the same scenario again with a fresh seed.` |
| `USAGE_STOP` | `%s stop: end the simulation.` |
| `USAGE_STATUS` | `%s status: where the simulation stands.` |
| `USAGE_PANEL` | `%s panel: show or hide the step panel.` |
| `PANEL_TITLE` | `%s - SIM` (the descriptor's `name`): the default panel title, when `d.panel.title` is unset. Since `SimPanel.lua` 11; `SimPanel.lua`, as are the keys below. |
| `PANEL_START` | `Start: %s` (the scenario's label) |
| `START` | `Start`: the picker's button. |
| `PANEL_STOP` | `Stop simulation` |
| `PAUSE` · `RESUME` · `RESTART` · `STOP` | `Pause` · `Resume` · `Restart` · `Stop`: the controls. `RUN_ALL` (`Run all`) is gone since `SimPanel.lua` 5. |
| `RANDOM` | `Random`: the size dropdown's `0`. |
| `RAN_AGO` | `Ran %s ago` (`12s`, `3m`, `2h`): a done row's tip line. |

## What the library enforces, and what it only documents

[#54](https://github.com/tusharsaxena/LibKa0s/issues/54) listed five safety rules as "enforced by
the library". Only one of them, that stop cleans everything, can be: the library never sees a
host's saved data, its sends, its players or its world, so it guards only what the host routes
through the seam. This table is the split
(design-sim §5, with OWNER_SCOPE C's fixes). A **yes** is pinned by this repo's suites; a **no** is
the host's, and its row names what the host owes.

| Property | Enforced by the library | Host obligation |
|---|---|---|
| A guarded member never reaches the client while a session is active, inside `Live` and providers included | **yes** | Classify its members correctly: every member that sends or acts on the world is `guarded` (H1). |
| The idle seam costs one field test and allocates nothing | **yes** | — |
| The refusal order: unknown scenario, already running, the host's `refusal` read inside `Live`, then the stood-down backstop | **yes** | Own every world rule in `refusal` (H5): the library adds none and relaxes none. |
| No simulated event outside a live, not-stopping, not-stood-down session | **yes**: `Fire` answers `0`, and self-stops on an observed stand-down | Call `Stop("standDown")` **first** in its stand-down steps (H6). |
| Timers die with the session; a canceled handle is forgotten | **yes** | Use `sim:After`, never a raw `C_Timer`, inside the simulation. |
| The stop runs the guarded steps, then turns the seam off, then runs the rest, each step isolated; a second or nested `Stop` is a no-op (C.1) | **yes** | Put a step that must still see simulated answers in `OnStopGuarded`. |
| Cleanup delivery happens only in the `OnStop` phase, and never while stood down (C.3) | **yes** | — |
| A `ready()` acts only for the session that issued it (C.1); the click-ahead shares `Run`'s `playing` slot (C.2) | **yes** | — |
| `Live` restores bypass on every exit and keeps the original error value (C.8) | **yes** | Read the real world only through `Live`. |
| One owner per answer: a second `SetProvider` for a key raises (C.8) | **yes** | Release with `nil` before handing a key to a new provider. |
| Nothing escapes the wrap | **detected**, not prevented: `seam:Unwrapped()` (C.8), over every covered table too (since 6) | Create the seam straight after the Compat files (a LOAD-BEARING TOC comment), never `local x = Compat.Member`, and assert `Unwrapped()` empty in a suite (H2). |
| The panel position is session-only (C.11) | **yes**: held in the instance's memory, never in SavedVariables | — (H10) |
| Saved data is untouched | **no**: the library never sees a write | Session-only stores for every SavedVariables write the capture path reaches, and a byte-identical before/after test (H4). |
| Nothing is sent, and nothing acts on a real player | **only for guarded keys** | Never call a hooked or world-changing client function from a simulator file except through a guarded Compat member (LootHistory pins this with a static scan). |
| Reads that other LibKa0s majors (Env, Item) make on the host's behalf | **no**: they are outside the seam, unless the major hands the host a table to cover (since 6: `LibKa0s-Verdict-1.0`'s `v.R`, through `Sim:Cover`) | Route through Compat whatever the simulation must answer (LootHistory's zone and map reads), or cover the table a major hands over. |
| Dispatch fidelity | **no** | `deliver` calls only the handlers the client's registration would call, in client order, skipping events the client rejected (H3). |
| Real input in the middle of a session | **no** | Classify it: stop and deliver it live (LootHistory's interference), stop first (BankLedger's real bank open), or absorb it. |
| Test mode and simulation are exclusive | **no** | Refuse each while the other runs (H5). |
| A marker on screen while a session runs | **no**: the library supplies `IsActive` | The step panel stays on screen for the whole session, and every window and HUD display drawing simulated data carries `LibKa0s-Widgets-1.0`'s `TestStrip` with `kind = "sim"`, placed by its own docking (H8). |
| It refuses in a real group, an instance or combat | **no**: no world rule is the library's | Every host's `refusal` covers all three (H5), save preview-mode's instance and group waiver for a host whose simulation reads neither and sends nothing. |

**Simulated delivery swallows errors on purpose.** A live dispatcher rethrows the first error;
`Fire` turns an error in `deliver` into a debug line and answers `0`, so a session survives a bad
handler. A host suite that wants to see a handler's error reads the debug sink.

**`STARTED` makes no saved-data claim.** Whether a simulation writes nothing is the host's guarantee
(H4), not the library's, so the built-in line says only that a simulation started, and each host
overrides it through `d.L` with its own line once its invariant test backs the claim.

## The host contract (H1–H10)

MUSTs for every host, restated in each host's own spec. The library enforces none of them (the table
above says where it backs one up), so each is the host's to test.

- **H1. Every client read the simulator answers, and every outward action, is a Compat member read
  at call time** (`NS.Compat.Member(...)`). A captured member (`local x = Compat.Member`) is the live
  one and escapes the seam. Every member that sends or acts on the world is in `opts.guarded`.
- **H2. `Sim:NewSeam` runs in a setup file loaded straight after the Compat files**, with a
  LOAD-BEARING TOC comment, before any other file can read a Compat member. A suite asserts
  `seam:Unwrapped()` is empty after the whole addon loads.
- **H3. One `deliver`** reproduces the client's handler set and order for any event name the host
  fires, pseudo-events included (`hook:<name>`, `GUILDBANK_FRAME_SHOWN`), and skips the events the
  client rejected at registration.
- **H4. Session-only storage** for every SavedVariables write the capture path reaches, plus a
  byte-identical before/after test of the saved tables across a whole session.
- **H5. `refusal`** MUST refuse, on every surface alike: while stood down, while test mode is on,
  and in combat, in an instance or in a group, all three in every host (preview-mode's refusal
  bullet). The one relief is preview-mode's own (standard v2.129.0): combat always refuses, and a host
  whose simulation computes, shows and fires nothing that reads group or instance state, and sends
  nothing, MAY waive the instance refusal, the group refusal or both, naming each waiver at its
  `refusal` checks and in its simulator spec. A host MAY add per-scenario prerequisites. A refused
  tick of the *Sim mode* checkbox leaves it unticked. Test mode refuses while a simulation runs.
  Destructive host commands (a purge, a reset, a delete) refuse while a session is active.
- **H6. `sim:Stop("standDown")` is the first stand-down step.** A host reason (a profile event,
  combat, a real frame opening) calls `Stop` with that reason, and a `stopText` entry where it wants
  its own line.
- **H7. One Slash-1.0 feature-verb row**, `{ "sim", desc, function(rest) NS.Sim:RunVerb(rest) end }`,
  which the dispatcher refuses while the addon is disabled. **Three surfaces onto one handler, and no
  key binding** (preview-mode, *The in-game simulator*, standard v2.99.0/v2.100.0): the Slash-1.0
  `sim` feature-verb row; the launcher's *Sim mode* entry (`toggleSim`, launcher-§2, Launcher
  minor 7); and the *Sim mode* checkbox in General → Master controls (options-ui-§15, OptionsCompose
  minor 19). The checkbox shows live state and is never persisted. The key binding stays *Show
  window*'s (launcher-§6). OWNER_SCOPE C.11's lone-verb reading is superseded by these rulings.
- **H8. A preview-mode marker** while a session runs: `LibKa0s-Widgets-1.0`'s `TestStrip` with
  `kind = "sim"` (cyan), placed by its own docking (Widgets minor 27, LibKa0s v1.103.0) and never
  anchored by hand. In each window it sits directly under the title bar; on each HUD display, at its
  top edge and outside it. The title bar carries no mode word while the strip shows. On an unlocked
  HUD display, a `DragHandle` tagged `SIM` MAY stand in for the strip. The step panel stays on screen
  (preview-mode, *Where the strip sits*, standard v2.110.0/v2.114.0/v2.125.0). Also a `sim` section
  in the diagnostics dump, and a `Sim` debug tag (the descriptor's `debug` sink).
- **H9. The degradation stub** below, with a surface-parity case for the session and the seam.
- **H10. The panel position is session-only** (C.11, superseding design-sim's window-state reading):
  the library holds a dragged point in memory, the host writes nothing for it, it is never a schema
  row and never a SavedVariables key, and the host's window-state documentation says so. Nothing a
  simulation does writes to SavedVariables.

And four rulings that bind every host alongside them:

- **Host members never hang on the library instance (C.4).** The host keeps its own table, for
  example `NS.SimHost`, for its host fields: its `Status` extras, `HistoryLog`, `MarkGUID`,
  `SetRestriction` and the like. It holds the seam separately (for example `NS.SimSeam`) for
  `SetProvider` and `Live`. Host fields of a running session go on the session table
  (`sim:Session()`, the host bag). `tests/test_sim_host.lua` pins a host shaped this way.
- **Restriction and chat-lockdown simulation stays host code (C.9).** DropWatcher's model, its
  providers and its verbs are DropWatcher's; the library carries no restriction notion.
- **Unsaved (C.11, narrowed).** Nothing a simulation does writes to SavedVariables, and the panel
  position is session-only (H10). The step delay is a host constant, `fn(step)`, or a function that
  reads the host's own profile row at call time. That row, where a host ships one, is the
  *Simulation step delay (seconds)* row (options-ui-§21). It is the host's setting, never written by
  a simulation. The launcher entry and the checkbox are H7's surfaces.
- **A host whose world settles asynchronously passes a `gate` (C.12).** LootHistory's answers closed
  while its Reconciler has a pending settle, BankLedger's while a lag timer or a held baseline is
  pending, and each answers its own line, so a player stepping by hand is told what the world waits
  for. The gate is read before every step, by `Step`, every `Run` tick and the click-ahead, so the
  click-ahead waits correctly where a per-step delay alone would only pace `Run`. A host with nothing
  to settle passes none (DropWatcher).

Two presentation obligations close it: `d.panel.anchorTo` answers the host's main window while it is
shown and nil while it is not, so the panel floats rather than docking beside a hidden frame; and
`d.panel.check` is the host's own resolved icon path, declared on its `LibKa0s icons:` line.

## Adopting it

**Adoption is required of none** (OWNER_SCOPE F, the Compat, Bus and Schema precedent). A host that
never calls `NewSeam` or `New` owes nothing: the files arrive with the whole-folder copy and never
run.

**1. The setup file, straight after Compat.** One file, in the TOC slot right after the host's Compat
files, with the comment that keeps it there:

```toc
# LOAD-BEARING: wraps every NS.Compat member at load (LibKa0s-Sim-1.0's seam). It must load straight
# after the Compat files and before any file that reads a Compat member.
core\SimSetup.lua
```

```lua
local _, NS = ...
-- core/SimSetup.lua: the LibKa0s-Sim-1.0 seam (library-stack-§7). Absent major: the inert stubs below.
local Sim = LibStub and LibStub("LibKa0s-Sim-1.0", true)
if Sim then
  NS.SimSeam = Sim:NewSeam(NS.Compat, {
    name = "MyAddon",
    pure = PURE,          -- { [key] = true }: secret guards, text helpers
    guarded = GUARDED,    -- { [key] = fn }: the safe answer for every member that acts
    debug = function(tag, fmt, ...) NS.Debug(tag, fmt, ...) end,
  })
else
  NS.SimSeam = newSeamStub()
end
```

The simulator module then calls `Sim:New(d)` with `seam = NS.SimSeam` and publishes the instance as
`NS.Sim` (or `newSimStub(print)` when the major is absent). Host fields go on `NS.SimHost`, never on
`NS.Sim` (C.4).

**2. The reference stub.** A host reads `NS.Sim:IsActive()` and `NS.Sim:IsDelivering()` on hot
real-event paths and calls `NS.SimSeam:Live(fn, ...)` around client reads, so the stub is
**mandatory**: one missing member raises on exactly the degraded path it exists to survive. Copy it
from `tests/test_sim_stub.lua`, which pins it member by member:

```lua
local NEEDS_LINE = "The simulator needs LibKa0s-Sim-1.0."

local function newSeamStub()
  local seam = {}
  function seam.SetProvider() end
  function seam.Live(_, fn, ...) return fn(...) end
  function seam.Keys() return {} end
  function seam.Unwrapped() return {} end
  return seam
end

local function newSimStub(say)
  local sim = {}
  local function no() return false end
  local function noop() end
  local function absent() return false, "absent" end
  sim.IsActive, sim.IsDelivering, sim.IsPanelShown = no, no, no
  function sim.Fire() return 0 end
  function sim.DeliverForCleanup() return 0 end
  function sim.After() return nil end
  function sim.Start() say(NEEDS_LINE); return false, NEEDS_LINE end
  sim.Stop = no
  sim.OnStop, sim.OnStopGuarded, sim.AddListener = noop, noop, noop
  function sim.Status() return { active = false } end
  function sim.Session() return nil end
  function sim.Steps() return {} end
  function sim.Step() return nil, "absent" end
  sim.Run, sim.Pause, sim.Resume, sim.Restart = absent, absent, absent, absent
  function sim.RunVerb() say(NEEDS_LINE); return false, "absent" end
  sim.ShowPanel, sim.TogglePanel = no, no
  sim.HidePanel, sim.RefreshPanel, sim.ResetPanelPosition = noop, noop, noop
  function sim.PanelRows() return {} end
  return sim
end
```

The instance surface is the same whether or not `SimTimeline.lua` and `SimPanel.lua` attached (the
shell's fallbacks), so one stub fits every payload. It must carry nothing the live surface does
not: no `IsGuarded`, no `IsActive` on the seam.

**3. The `Unwrapped`-empty assertion**, in a host suite that loads the whole addon:

```lua
T.assertEqual(#NS.SimSeam:Unwrapped(), 0, "every Compat member is wrapped or pure")
```

**4. A stub parity case.** No manifest lists instance members, because `Sim:New` builds them per
host, so the live half is a real instance registered through `Kit.setSurfaceSource`, compared both
ways with an empty ignore set:

```lua
local restore = T.setSurfaceSource({ ["LibKa0s-Sim-1.0"] = liveSim })
T.assertSurfaceParity(newSimStub(print), "LibKa0s-Sim-1.0", {})
T.setSurfaceSource(restore)
T.assertSurfaceParity(newSimStub(print), liveSim, "stub over the live instance", {})
T.assertSurfaceParity(newSeamStub(), liveSeam, "seam stub over the live seam", {})
```

### Adopters

| Host | Shape | Since |
|---|---|---|
| **DropWatcher** | **Migrated**: its own seam, session, step machine, verbs and panel (`core/SimSeam.lua` and its `modules/Sim*.lua`) were the source of this major; it moves onto it and deletes its generic copy, keeping its world, events, roster, scenarios, restriction model (C.9) and `sim.stepDelay` setting reader. | its v1.75.0 re-vendor |
| **LootHistory** | **New simulator** (`/lh sim`): a deterministic fixture world, six scenarios, a Reconciler-settled `gate`, one `loot` host verb, destructive surfaces refused during a session. | its v1.75.0 re-vendor |
| **BankLedger** | **New simulator** (`/bl sim`): warband, guild and one-sided scenarios with a `gate` and a `settle`-paced `stepDelay`, `/bl purge` refused during a session. | its v1.75.0 re-vendor |

**Future candidates**, left open and repointed at this major: MultiMeters#60, WhatGroup#24 and
KickCD#38. None is owed; each adopts when its own simulator is built.

**Consumer census, v1.75.0** ([`CONSUMERS.md`](../CONSUMERS.md)). Measured after the three
adopters landed: `NewSeam` and `New` have all three hosts, and the session and seam members split
as that page's rows show (several by hand, because the scan does not resolve a `NewSeam` result and
BankLedger's stubs read as calls). No host calls or passes these:

- `lib.STRINGS`: no consumer as of v1.75.0, kept because it is the English fallback every Sim, SimTimeline and SimPanel line resolves through; hosts override by key through the descriptor's `L`.
- `PanelRows`: no consumer as of v1.75.0, kept because it is what the library's own step panel draws, published pure so a suite can pin the composed rows.
- `Pause`: no consumer as of v1.75.0, kept because every host drives the step machine through its `/x sim` verbs and the panel's buttons, which `RunVerb` and the panel dispatch to it inside the library.
- `RefreshPanel`: no consumer as of v1.75.0, kept because the panel refreshes on the library's own transitions and toggles through the `panel` verb that `RunVerb` dispatches.
- `Restart`: no consumer as of v1.75.0, kept because every host drives the step machine through its `/x sim` verbs and the panel's buttons, which `RunVerb` and the panel dispatch to it inside the library.
- `Resume`: no consumer as of v1.75.0, kept because every host drives the step machine through its `/x sim` verbs and the panel's buttons, which `RunVerb` and the panel dispatch to it inside the library.
- `Run`: no consumer as of v1.75.0, kept because every host drives the step machine through its `/x sim` verbs and the panel's buttons, which `RunVerb` and the panel dispatch to it inside the library. **It has a consumer from v1.129.0**: RangeMaster `modules/Sim.lua:156` (thin, [`CONSUMERS.md`](../CONSUMERS.md)).
- `Step`: no consumer as of v1.75.0, kept because it is the one-step read beside `Steps()`; the hosts' panels and status lines read the whole list.
- `TogglePanel`: no consumer as of v1.75.0, kept because the panel refreshes on the library's own transitions and toggles through the `panel` verb that `RunVerb` dispatches.
- `Unwrapped`: no consumer as of v1.75.0, kept because a host suite MUST assert it empty after the whole addon loads (the Sim document's H2), and the census never counts a test. **It has a consumer from v1.129.0**: CharacterLedger `modules/Diagnostics.lua:190`; MultiMeters `core/Diagnostics_Runtime.lua:412` (thin, [`CONSUMERS.md`](../CONSUMERS.md)).
- `addonName`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.
- `close`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.
- `footer`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.
- `onClick`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.
- `rows`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.
- `tooltip`: no consumer as of v1.75.0, kept because it is a field of the Sim-private step-panel renderer (the W.StepPanel spike took outcome B, LK-11), which SimPanel.lua's own adapter fills; no host descriptor carries it.

## What is not here

| Not in Sim-1.0 | Stays in | Re-check trigger |
|---|---|---|
| The five "safety rules enforced by the library" as [#54](https://github.com/tusharsaxena/LibKa0s/issues/54) worded them: nothing is sent; saved data is never written; the simulator never acts on a real player; stop cleans everything; it refuses to start in a real group, an instance or combat | **Stop cleans everything** is enforced (the two-phase stop, every session timer canceled). The other four are host obligations: guarded members cover only what the host routes through the seam, and every world rule is the host's `refusal` (*What the library enforces*, H4, H5) | a library-level hook that can see a host's sends, saved writes or world without the host routing them, which no addon framework offers |
| `seam:IsActive()` | the session (`sim:IsActive()`) | never on the seam: OWNER_SCOPE C.7 |
| `sim:RunTo(index)` | the panel's click-ahead, through the internal attach handshake | never public: OWNER_SCOPE C.7 |
| A `help` verb | the usage, which any unknown word prints | never: OWNER_SCOPE C.7 |
| A key binding for the simulator | *Show window*'s binding alone | never: launcher-§6 |
| The step delay's storage | the host's profile, read through `d.stepDelay` as a function | never in the library: nothing a simulation does is saved (C.11) |
| `sim:Live(fn, ...)` | the seam (`seam:Live`): one `Live` | never: OWNER_SCOPE C.7 |
| `d.panel.button`, `d.panel.tooltip` | the library's own button and GameTooltip | never: OWNER_SCOPE C.7 (DropWatcher's visible line changes are accepted and on its smoke list) |
| A saved panel position (`d.panel.store`) | a dragged point held in the instance's memory for the session (H10) | never: nothing a simulation does writes to SavedVariables (OWNER_SCOPE C.11) |
| A public step-panel widget (`W.StepPanel`) | the renderer in `SimPanelRender.lua`, duplicated on purpose with `PerfPanel.lua`'s; `lib.__StepPanel` is an internal test seam | a second consumer that can take the renderer with no edit to its suites (LK-11's outcome B, [#53](https://github.com/tusharsaxena/LibKa0s/issues/53)) |
| A StepPanel `place` or `onDragStop` hook | `SimPanel.lua` positions the frame itself and hooks `OnDragStop` | never: OWNER_SCOPE C.7 |
| `seam:IsGuarded(key)` | the host, which classified its own keys | never: OWNER_SCOPE C.7 |
| A `__newindex` auto-wrap on the host's table | `seam:Unwrapped()` and the host suite that asserts it empty | never: it adds magic to the host's table and still misses a replacement (OWNER_SCOPE C.8) |
| Restriction and chat-lockdown simulation | the host (DropWatcher) | never: OWNER_SCOPE C.9 |
| Any SavedVariables read or write | the host's session-only stores | never |
| Behavior flags | host data, callbacks with one meaning, presentation arguments | never: `library-stack-§7` bar 2 |

## Vendoring

Whole-folder, exactly as every other major in this payload:

```sh
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
diff -r --strip-trailing-cr LibKa0s <Addon>/libs/LibKa0s   # content — MUST be empty
diff -r LibKa0s <Addon>/libs/LibKa0s                       # bytes  — SHOULD be empty
```

`Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` and `SimPanelRender.lua` are entries in `LibKa0s.xml`, after `PerfPanel.lua`, so the
whole-folder copy brings them in with no load-list change in the host. **Payload weight:** the file
bodies only define functions; no frame, timer or event registration exists until `NewSeam` or
`New` is called (and no timer until a session calls `After`, no frame until `ShowPanel`), so a
host that never simulates pays parse time and nothing else. Whole-folder vendoring ships the major
into all fourteen consumers of this payload; the three adopters wire it, and the other eleven pay
parse time only.
