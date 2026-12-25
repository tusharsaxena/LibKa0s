# Settings coverage, LibKa0s: 06 plan and rulings

**State: ruled, being built.** Phase 1 and the proposal (files 01 to 05) were written on 2026-12-24 as pilot
item PIL-COV-LK, and a completeness check (CC-LK-1..7, 01_INVENTORY.md) was folded in the same day. The
owner ruled the gap list on 2026-12-24 (AskUserQuestion, relayed by the run lead of Ka0sAddonsCommonTasks
`docs/2026-12-24-SETTINGS_RELEASE/`), and Phase 2 runs as item PIL-BLD-LK of that plan. Files 01 to 05 are
frozen from the rulings on; only the ledger below moves.

## Rulings

The owner ruled the whole list **as recommended**.

| Group | IDs | Recommended | Ruling |
|---|---|---|---|
| Display opacity (P2) | SC-1 waypoint arrow, SC-2 toast, SC-3 feed, SC-4 call-out | build | **build** (2026-12-24) |
| Call-out fine knobs (P3) | SC-5 tag line size, SC-6 fade-out duration (`rework`) | build | **build** (2026-12-24) |
| Toast sound channel (P3) | SC-50 | build | **build** (2026-12-24) |
| Tool window scale (P3) | SC-7 | later | **later** (2026-12-24), a GitHub issue owed (the run lead files it) |
| Register (P3) | SC-8 to SC-49 and SC-51 to SC-53 (45 rows, 04_FIXED_BY_DESIGN.md) | fixed | **fixed** (2026-12-24), written to the living `docs/fixed-by-design.md` |

The SC-6 ruling came with a condition: if building SC-6 would put the call-out's *Look* section past 12
rows, the composer takes the minimal split the bundle proposes (*Text* and *Animation*), keeping every
schema path, and the split is recorded here.

## Claude's calls (within the rulings)

- **SC-6 needs no split.** The call-out's *Look* main section (`lookRows` in CalloutSettings.lua, the rows
  with no subgroup) holds 9 rows today, not the 10 that 02 and 05 counted: Font, Size, Outline, Shadow,
  Use the skin's shadow, Shadow X offset, Shadow Y offset, Animation and Hold. With SC-4, SC-5 and SC-6 it
  holds 12, at options-ui-§34's soft ceiling and not past it. So the ruling's condition does not fire, no
  row moves and the rework hand-off for SC-6 is closed as not needed. The Glow subsection (9 rows) and
  the Colors subsection are unchanged.
- **Widgets:** sliders for every composed row. A percentage row stores 0.1..1 and draws a percent readout
  (`isPercent`, step 0.05), so it shows 10..100%. SC-50 is a spec field, drawn by each host as a
  dropdown over the call-out's channel list (`Master`, `SFX`, `Dialog`), which Toast publishes as
  `lib.CHANNELS`.
- **Wording follows the glossary (options-ui-§33) where it differs from 03's drafts.** *Opacity* rows are
  *<Object> opacity* with the percent readout and no "(%)" (*Arrow opacity*, and *Opacity* under the
  call-out's *Look*), and their tooltip opens 'Opacity of <the object>.'. *Tag line size (%)* keeps the
  unit, because its readout is a share of the call-out's size. *Fade-out duration (seconds, 0 = no fade)*
  uses the glossary's Duration form. Every new tooltip ends with its default sentence (options-ui-§32).
- **Out-of-range values.** A composed row's stored value outside its range reads as the default, the rule
  every setting of Callout and WaypointArrow already follows (the host's slider is what clamps). A spec
  field (Toast's `d.alpha`, the feed's `layout.alpha`) is clamped to 0.1..1, as the feed's other layout
  numbers are clamped.
- **SC-1** applies its opacity through the fader's display-opacity hook (`W.Fader(frame, { alpha = fn })`
  and `SetRestingAlpha`), never a plain `SetAlpha`, which the arrow's next `FadeShow` would overwrite.
  Without a Widgets major the arrow sets its alpha directly.
- **SC-2** adds `SetAlpha(a)` beside `SetStack`, for a host's settings row, and `Refresh` re-reads
  `d.alpha` as it re-reads `d.stack`.
- **SC-6 at 0** hides the call-out at the end of its hold with no fade.
- Each build is a new minor of its file (Callout 9 and CalloutSettings 8; WaypointArrow 6 and
  WaypointArrowSettings 4; Toast 6; Feed 6 and FeedModel 10), with a new version document and members
  manifest and a `CHANGELOG.md` entry (`docs/releasing.md`). The release prep for v1.142.0 follows the
  builds; no tag (a library release is the owner's go-ahead).
- **SF-4 is not folded into SC-42's register row.** 03's note says the loading indicator's 8 px top offset is
  the one position a host cannot pass. The code says otherwise: `LOADING_STATE.TOP_Y` (WidgetsLoading.lua) is
  only the default of the host's `y` under `anchor = "TOP"` (`place`, WidgetsLoading.lua:61), so the offset is
  covered by a spec field and is not a register row. `docs/fixed-by-design.md` says so under *What is not here*.
- **The register's *Where* cells** carry each line as of v1.142.0; the rows for the four files this run
  changed (WaypointArrow.lua, Callout.lua, Toast.lua, Feed.lua) were re-measured and name the constant.

## Later

| ID | Why | Re-open |
|---|---|---|
| SC-7 tool window scale | How a library window's scale composes with the host's *Master scale* (options-ui-§15) and the client's UI scale needs its own design; a spec field per window would give six hosts six rows for one idea. | A GitHub issue on LibKa0s, filed by the run lead, carries the design ask. |

## Hand-offs

- **`rework`:** none. SC-6 was marked `rework` for the *Look* split, which the row count above does not
  need. `/dev-copilot:wow-settings-review` still reads the section's density when it runs.
- **test-sim:** SC-3. FeedPreview should pass `layout.alpha` through (`/dev-copilot:wow-test-sim-mode-data`).
- **Consumers, at their next re-vendor:** SC-1 to CharacterLedger, ItemSearch and TradeCraft. SC-2 and SC-50 to
  CharacterLedger, CombatTrail, DropWatcher, QuickComms and TradeCraft. SC-3 to LootHistory and
  LibKa0sSkinTester. SC-4 to SC-6 to CombatTrail.

## Ledger

| Item | Ruling | Status | Commit |
|---|---|---|---|
| SC-4, SC-5, SC-6 (call-out) | build | done (Callout 9, CalloutSettings 8; no split) | `PIL-BLD-LK: the call-out's opacity, tag line size and fade-out duration` |
| SC-1 (waypoint arrow) | build | done (WaypointArrow 6, WaypointArrowSettings 4) | `PIL-BLD-LK: the waypoint arrow's opacity` |
| SC-2, SC-50 (toast) | build | done (Toast 6) | `PIL-BLD-LK: the toast's opacity and sound channel` |
| SC-3 (feed) | build | done (Feed 6, FeedModel 10) | `PIL-BLD-LK: the feed's opacity` |
| SC-7 | later | handed off: issue owed (run lead) | none |
| SC-8 to SC-49, SC-51 to SC-53 (register) | fixed | done (45 rows in `docs/fixed-by-design.md`; SF-4 not folded, see Claude's calls) | `PIL-BLD-LK: the fixed-by-design register` |
