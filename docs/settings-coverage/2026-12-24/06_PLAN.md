# Settings coverage, LibKa0s: 06 plan and rulings

**State: rulings owed.** Phase 1 and the proposal (files 01 to 05) were written on 2026-12-24 as pilot item
PIL-COV-LK, and a completeness check (CC-LK-1..7, 01_INVENTORY.md) was folded in the same day. The
owner was not in the session, so no ruling is recorded and nothing is built. The run stops here, as the
skill requires (Phase 2a, *Rulings*).

## Rulings owed

The owner rules each gap **build**, **fixed** or **later**. A whole surface, or the whole list, may be ruled
"as recommended" in one answer.

| Group | IDs | Recommended | Ruling |
|---|---|---|---|
| Display opacity (P2) | SC-1 waypoint arrow, SC-2 toast, SC-3 feed, SC-4 call-out | build | pending |
| Call-out fine knobs (P3) | SC-5 tag line size, SC-6 fade-out duration (`rework`) | build | pending |
| Toast sound channel (P3) | SC-50 | build | pending |
| Tool window scale (P3) | SC-7 | later | pending |
| Register (P3) | SC-8 to SC-49 and SC-51 to SC-53 (45 rows, 04_FIXED_BY_DESIGN.md) | fixed | pending |

## Claude's calls (within a ruling, once given)

- Widgets: sliders for every build. A percentage row stores alpha 0.1..1 and shows 10..100 (%), as
  options-ui-§21's units ask. SC-50 is a dropdown over the call-out's channel list.
- SC-1 applies its opacity through the fader's display-opacity hook (`W.Fader(frame, { alpha = fn })`,
  `SetRestingAlpha`), never a plain `SetAlpha`, which the arrow's next `FadeShow` would overwrite.
- Wording: the labels and tooltips in 03_GAP_LIST.md, in the glossary's words (options-ui-§33), ending
  with the default sentence (options-ui-§32).
- Each build is a new minor of its file (WaypointArrow, WaypointArrowSettings, Toast for SC-2 and SC-50,
  FeedModel and Feed, Callout and CalloutSettings), with a new version document and members manifest and a
  `CHANGELOG.md` entry (`docs/releasing.md`). No tag: a library release is the owner's ask.

## Hand-offs

- **`rework`:** SC-6. If it is ruled *build*, `/dev-copilot:wow-settings-rework` splits the call-out's *Look*
  section into *Text* and *Animation* (05_MOCKUPS.md).
- **test-sim:** SC-3. FeedPreview should pass `layout.alpha` through (`/dev-copilot:wow-test-sim-mode-data`).
- **Consumers, at their next re-vendor:** SC-1 to CharacterLedger, ItemSearch and TradeCraft. SC-2 and SC-50 to
  CharacterLedger, CombatTrail, DropWatcher, QuickComms and TradeCraft. SC-3 to LootHistory and
  LibKa0sSkinTester. SC-4 to SC-6 to CombatTrail.

## Ledger

Filled once the rulings are recorded: one row per approved item, with Status and Commit.

| Item | Ruling | Status | Commit |
|---|---|---|---|
| (none yet) | | | |
