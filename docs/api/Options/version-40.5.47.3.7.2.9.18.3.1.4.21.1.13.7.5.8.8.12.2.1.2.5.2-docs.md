# `LibKa0s-Options-1.0` — version 40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Options surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Options-1.0` |
| Files and minors | `Options.lua` **40** · `OptionsRegistry.lua` **5** · `OptionsWidgets.lua` **47** · `OptionsFlow.lua` **3** · `OptionsIds.lua` **7** · `OptionsIdSuggest.lua` **2** · `OptionsIdList.lua` **9** · `OptionsTabs.lua` **18** · `OptionsTabbed.lua` **3** · `OptionsHeader.lua` **1** · `OptionsCombat.lua` **4** · `OptionsCompose.lua` **21** · `OptionsComposeMaster.lua` **1** · `OptionsScroll.lua` **13** · `OptionsNav.lua` **7** · `OptionsDrawer.lua` **5** · `OptionsKeybinds.lua` **8** · `OptionsAppearance.lua` **8** · `OptionsSkinPicker.lua` **12** · `OptionsSkinPickerQueue.lua` **2** · `OptionsSkinPickerRows.lua` **1** · `OptionsSwitch.lua` **2** · `OptionsMedia.lua` **5** · `**`OptionsIconChooser.lua`** **2** |
| Version key | `<Options>.<OptionsRegistry>.<OptionsWidgets>.<OptionsFlow>.<OptionsIds>.<OptionsIdSuggest>.<OptionsIdList>.<OptionsTabs>.<OptionsTabbed>.<OptionsHeader>.<OptionsCombat>.<OptionsCompose>.<OptionsComposeMaster>.<OptionsScroll>.<OptionsNav>.<OptionsDrawer>.<OptionsKeybinds>.<OptionsAppearance>.<OptionsSkinPicker>.<OptionsSkinPickerQueue>.<OptionsSkinPickerRows>.<OptionsSwitch>.<OptionsMedia>.<OptionsIconChooser>` = `39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1` |
| Shipped in | v1.129.0 |
| Status | Superseded |
| Supersedes | [version 39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1](./version-39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1-docs.md) (v1.124.0) — the surface less `TextRow`'s `gapBelow`, `Section`'s `gapAbove`, the spacer record, function tooltips, `CreateMediaPicker`, `SkinNoticeArm` and the chooser's per-request `fileIdOnly` and pool-safe picker tracking, with its unread receivers declared as an implicit `self` |
| Superseded by | [version 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2](./version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md) |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`); `OptionsWidgets.lua` additionally requires `LibKa0s-Pool-1.0` minor ≥ 1 (`NEEDS_POOL = 1`), since 14.14.3.3. `OptionsRegistry.lua`, `OptionsIds.lua`, `OptionsIdList.lua` and `OptionsCombat.lua` declare no floor of their own, and neither do `OptionsDrawer.lua`, `OptionsKeybinds.lua` and `OptionsAppearance.lua` (which reads `LibKa0s-Skin-1.0` at call time, not as a floor). `O.IdList` uses `LibKa0s-Item-1.0`'s `LoadItem` when it is present, looked up at call time; it is not a floor, and without it an uncached item stays unnamed. `O.IdInput`'s pre-warm and name lookup use it too, and fall back to `C_Item.RequestLoadItemDataByID` with `C_Timer.After` without it; `OptionsNav.lua` requires `LibKa0s-Pool-1.0` minor ≥ 1 (`NEEDS_POOL = 1`), since 25.31.5.7.4.1. |
| Confirm in-game | `LibStub("LibKa0s-Options-1.0").MODULES` → `{ Options = 40, OptionsRegistry = 5, OptionsWidgets = 47, OptionsFlow = 3, OptionsIds = 7, OptionsIdSuggest = 2, OptionsIdList = 9, OptionsTabs = 18, OptionsTabbed = 3, OptionsHeader = 1, OptionsCombat = 4, OptionsCompose = 21, OptionsComposeMaster = 1, OptionsScroll = 13, OptionsNav = 7, OptionsDrawer = 5, OptionsKeybinds = 8, OptionsAppearance = 8, OptionsSkinPicker = 12, OptionsSkinPickerQueue = 2, OptionsSkinPickerRows = 1, OptionsSwitch = 2, OptionsMedia = 5, OptionsIconChooser = 2 }` |

## What changed at this version: a note's gap below it (`ISS-LK127`, LibKa0s#127)

Two files move: `OptionsWidgets.lua` 46 -> **47** and `OptionsAppearance.lua` 7 -> **8**; `Options.lua` (already at 40 on this release) rewords `SECTION_TOP_SPACER`'s `INTERNAL:` line, no key published. Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item `ISS-LK127`. Nothing is opt-out: no shipped page moves until its host asks.

- **`O.TextRow(ctx, text, { gapBelow = true | n })`** (**W47**): a schema row gets `ROW_VSPACER` after its line from the flow engine, and a note a host drew with `TextRow` got nothing, so a note sat flush on the host-drawn control under it (37 sites, 2 in the library). `true` is `ROW_VSPACER` (8), a finite number `>= 0` is itself (`0` none), anything else none. The spacer goes on the same scroll right after the label and is the **second return value**. The default stays none, because `TextRow` returns before the next child exists and an always-on gap would double every hand-written spacer and split text-on-text stacks.
- **`O.Section(ctx, label, { gapAbove = true })`** (**W47**): `SECTION_TOP_SPACER` (10) above the heading even with `ctx.lastGroup` nil, as on a hand-drawn page. One gap either way. It replaces a copied `10` and a hand-set `ctx.lastGroup`; the scalar itself stays internal (anti-pattern #55).
- **The spacer record** (**W47**): `O.AddSpacer` records its widget in a weak-keyed library table, read through the internal `lib.__isSpacer(w)` (and `O.__isSpacer`), because a host holder has a spacer's exact shape. The kit's `Kit.flushNotes` (revision 72) reads it. AceGUI pooling can leave a stale record on a reused widget in game; that only hides a flush note.
- **The library's own pages:** the Skin tab's skin section (`OptionsAppearance.lua` 8) puts one `O.ROW_VSPACER` spacer after its last note, above the radio group, where the note sat flush. (`LibKa0s-Verdict-1.0`'s editor notes and `LibKa0s-Callout-1.0`'s sample line take `gapBelow` in their own majors.)
- **What a consumer owes at its re-vendor:** nothing unless it opts in; no new member to bind, since both are options on members every host binds. An adopter writes a red `<Page> has no flush note` case first (`assertEqual(#T.flushNotes(ctx.scroll), 0)`), then adds `gapBelow = true` at each site and deletes any hand-written `AddSpacer(scroll, O.ROW_VSPACER)` the option replaces, so no gap doubles.

Cases: `tests/test_options_landing.lua` (nine: `gapBelow` true, a number, 0/false/nil, bad values, no scroll; `gapAbove` with `lastGroup` nil, without opts, with `lastGroup` set; the spacer record), `tests/test_options_appearance.lua` (*a spacer separates the skin section's last note from its choices*), `tests/test_kit_flush_notes.lua` (five).

## What changed at this version, too: function tooltips (`ISS-LK133`, LibKa0s#133)

Still `OptionsWidgets.lua` **47** (one release with `ISS-LK127`). A row's `tooltip` (or `desc`), `O.AttachTooltip`'s third argument, `SessionCheckbox`'s and `InlineButtonPair`'s `spec.tooltip` and a `ChoiceGrid` cell's `tooltip` may be a function answering a string, called on every hover under `pcall`, its answer asked `issecretvalue` before anything compares it; a raise draws the label alone and is reported once per row through `d.debug("Cfg", ...)`. See [Function tooltips](#function-tooltips-w47). A string body draws byte for byte as before; no member, field name or default moves, so the manifest is unchanged.

- **What a consumer owes at its re-vendor:** nothing unless it opts in. An adopter's own schema test that asserts `type(row.tooltip) == "string"` must accept a function that answers a non-empty string (call it and check the answer's enUS key). M6 adopters: Ka0s TradeCraft's `list.elsewhere` (a pure `H:Current()` read naming Ka0s Loot History or Syndicator) and Ka0s Item Search's `waypoints` (`WP.MethodLabel(WP.Method())`).

Cases: `tests/test_options_tooltip_fn.lua` (new, eleven), `tests/test_options_compose_tooltips.lua` (*a function entry is ignored*).

## What changed at this version, too: `lib.CreateMediaPicker` (`LIB-LKST-17`)

`OptionsMedia.lua` 4 -> **5**. One lib-level member, **`lib.CreateMediaPicker(kind [, opts])`**: the picker a settings row of that kind draws, with `opts.lazy` (faces wait for the first open) and `opts.ace` (the AceGUI handle), nil where there is no picker to draw. See [`lib.CreateMediaPicker`](#libcreatemediapickerkind--opts--widget-or-nil). Born of LibKa0sSkinTester's review F-009 (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item `LIB-LKST-17`): its showroom reached for the internal `lib.__createLazyMedia`, which a rename would have degraded to a non-lazy picker. No picker changed; the manifest gains the member.

- **What a consumer owes at its re-vendor:** nothing. LibKa0sSkinTester (M6) replaces `acquirePicker`'s `O.__MediaWidgetType` / `O.__createLazyMedia` pair in `modules/ShowroomControls.lua` with `O.CreateMediaPicker(kind, { lazy = true, ace = AceGUI })`, keeping its nil fallback.

Cases: `tests/test_options_media.lua` (four: the kinds and names, a colon call passing its opts; nil for no kind and no stock Dropdown; `lazy`; the host's handle).

## What changed at this version, too: `O.SkinNoticeArm` (`LIB-PCS-25`)

`OptionsSkinPickerQueue.lua` 1 -> **2**, and `Options.lua` (already at 40 on this release) gains one attach line, `lib.__AttachSkinNoticeArm(O)`, after the skin picker's. One instance member, **`O.SkinNoticeArm(spec, store, opts)`**, the skin notice's combat retry owned by the library: a handle whose `Ask()` replaces a host's `MaybeShowSkinNotice` body and whose `Cancel()` is its stand-down arm. See [`O.SkinNoticeArm`](#oskinnoticearmspec-store-opts--handle). It lives in the queue's file because `OptionsSkinPicker.lua` sits one line under its band trigger (1399 of 1400). `O.SkinNotice` itself is unchanged and still arms no timer. The lib-level manifest is unchanged (an instance member).

- **What a consumer owes at its re-vendor:** nothing unless it adopts. M6 adopters: the fourteen addons carrying `NOTICE_RETRY` in `core/SkinSetup.lua` (AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DpsRace, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, QuickComms, WhatGroup) replace the block with the snippet above. A host whose stand-down already cancels through its own seam passes it: QuickComms `schedule = function(d, fn) return NS.addon:ScheduleTimer(fn, d) end, cancel = function(h) NS.addon:CancelTimer(h) end`; LootHistory `schedule = NS.After` (whose handle `Cancel`s), or the default and `notice.Cancel()` from `NS.StandDown`. AuraMaster keeps its separate `offerTimer` and calls `notice.Cancel()` from `NS.CancelSkinOffers`.

Cases: `tests/test_options_skin_notice_arm.lua` (new, eleven).

## What changed at this version, too: the chooser's per-request `fileIdOnly` and a pool-safe picker (`LIB-ORB-17`, `LIB-QCS-15`)

`OptionsIconChooser.lua` 1 -> **2**. No member moves.

- **`fileIdOnly` in the request** (**IC2**, `LIB-ORB-17`): a `fileIdOnly` row hands `fileIdOnly = true`
  in the request it opens its lease with, beside `icon`, `color` (nil), `owner`, `lift`, `valid` and
  `onChoose`. On a host's own `spec.lease` shared with full openers, the browser (IconBrowser minor 4,
  `req.fileIdOnly`) is FileDataID-only for that open alone: no Markers, no Glyphs, a non-FileDataID
  Choose refused `"notFileId"`. Born of Outfitter Reborn's review U-002 (its ORB-1: the shared
  browser offered Glyphs to its FileDataID-only default-icon row, which dropped the pick unwritten).
  A plain row passes no `fileIdOnly`. The row still drops a non-FileDataID pick itself, for a lease
  older than IconBrowser minor 4.
- **A pool-safe picker** (**IC2**, `LIB-QCS-15`): the swatch noted the click that opened Blizzard's
  ColorPickerFrame with a `HookScript("OnClick")` on its frame, which AceGUI pools and a hook can never
  leave (options-ui-§19, anti-pattern #93; gated, so inert for the frame's next owner, but still on
  it). It now wraps the frame's own OnClick and puts it back from the swatch's single `"OnRelease"`,
  so the frame goes back to the pool as AceGUI built it. ColorPickerFrame's `OnHide`, Blizzard's own
  frame, is still hooked once.
- **What a consumer owes at its re-vendor:** nothing. Outfitter Reborn (M6) passes `fileIdOnly = true`
  in its `DefaultOpener`'s request too, or relies on this row's, and deletes its glyph-refusing
  `onChoose` wrapper (its C-001b). A host test pinning `MODULES.OptionsIconChooser` re-pins 2.

Cases: `tests/test_options_icon_chooser.lua` (*a FileDataID-only row hands fileIdOnly to the host's own
lease in the request*; *the swatch's picker tracking leaves nothing on the frame AceGUI pools*, red
under minor 1).

## What changed at this version, too: lint (`LKA-7`)

**Lint only; the contract does not move.** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `Options.lua` (minor 40), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from the previous version's only in the minor.

## What changed at this version: four `acts` on the banner (Ka0s Loot History feedback round 2, F32)

One file moves: `OptionsTabs.lua` 17 -> **18**. `O.PageBanner`'s `acts` (minor 13, ruling U-08d of Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/inputs/LAYOUT_CROSS_ADDON.md`) holds up to **four** entries beside the picker, where it held three: U-08d's cap (`MAX_BANNER_ACTS`) moves from 3 to 4, for Ka0s Loot History's feedback round 2, item F32 (that repo's `docs/superpowers/specs/2026-11-30-feedback-round-2-design.md`). No member is added or removed, so `members-39.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1.json` lists the same names as the version before.

- **Still one row of equal cells.** The picker and each act take `width / (#acts + 1)`, so four acts split the band into five cells, re-placed when the chrome learns its width, as before. options-ui-§14 asks only that the band be one row and records a banner of several acts as an open evolution; a fourth cell keeps it one row.
- **Past four the rest are not drawn, and a line says so** (`PageBanner: N acts given, the band holds 4.`), the same rule at the new cap.
- **Not changed:** the act shapes (Button, CheckBox), the combat refusal, the pcall, the release order on a re-render, `acts` winning over `action`, and the three returns.

Cases: `tests/test_options_banner_acts.lua` (four acts drawn in five cells with nothing reported; a fifth refused, the line naming the cap of 4). This change was first cut on v1.122.0 as version 38.5.46.3.7.2.9.18.3.1.4.21.1.13.7.5.8.7.12.1.1.1.4, superseded before v1.124.0 when the work was rebased onto v1.123.0.

## What changed at version 39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1: `O.IconChooser`, the icon chooser row (`LK-123`, LibKa0s#123)

Two files move: `Options.lua` 38 -> **39** (one attach line, no member) and **`OptionsIconChooser.lua`
minor 1**, new, the major's twenty-fourth file, loaded after `OptionsMedia.lua` and paired on the shell
(`__chooserMinor`, `__chooserShellMinor`). Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`,
item `LK-123`. The member manifest gains no lib-level name but `STRINGS`' new keys; the instance gains
`IconChooser`, `IconChooserLease`, `IconChooserStandDown`, `IconChooserStandUp` and
`IconChooserIsStoodDown` (**IC1**).

- **`O.IconChooser(ctx, spec[, parent])`** (**IC1**): the row Quick Comms' `settings/Editors.lua`
  (`Ed.IconChooser`) drew, promoted because Loot History and Outfitter Reborn each built the same row
  by hand. See [The icon chooser](#the-icon-chooser-optionsiconchooserlua-minor-2).
- **Nothing loads before the first open.** Drawing the row reads the stored pick and resolves it with
  `LibKa0s-IconBrowser-1.0`'s `Resolve` (a path parse); the browser is leased (`IB.Lease`, IconBrowser
  1.3.3) and built on the first click, so a page carrying a chooser never asks the client for its game
  icon list until the player opens the browser.
- **The browser major absent** (or older than 1.3.3, with no `Lease`): the row is still drawn with the
  stored pick, every control disabled, and each tooltip says why (`STRINGS.ICON_CHOOSER_MISSING`).
- **`STRINGS`** gains `ICON_CHOOSER_LABEL`, `_CHOOSE`, `_CHOOSE_TIP`, `_PREVIEW_TIP`, `_CLEAR`,
  `_CLEAR_TIP`, `_COLOR`, `_COLOR_TIP`, `_MISSING` and `_NO_OWNER`; a host overrides each through
  `spec.L` by its short key (`CHOOSE`, `CLEAR`, ...), read with `rawget`.
- **What a consumer owes at its re-vendor:** nothing. Quick Comms can move its `Ed.IconChooser` and
  `settings/IconBrowser.lua` seam onto the row and `IB.Lease`; Loot History's Tooltip page icon buttons
  (`settings/PanelTooltip.lua`) and Outfitter Reborn's default outfit icon are the other candidates.
  Feature-detect with `type(O.IconChooser) == "function"` while an older copy can still win LibStub. A
  host whose tests load the Options files by name adds `OptionsIconChooser` after `OptionsMedia`.

Cases: `tests/test_options_icon_chooser.lua` (twenty: the row's parts, the default, a glyph and its
swatch, nothing built or loaded at render, Choose and its repaint, the clear, the swatch's writes and
its picker, combat before and during an open, the major absent, a disabled page, the FileDataID-only
row, the host's lease, the host's stand-down on the instance's lease and not on a host lease, the
words, a refresh and a released row, a raising read).

## What changed at version 38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4: `shownWhen.all`, the AND form (`LK-125`, LibKa0s#125)

One file moves: `OptionsSwitch.lua` 1 -> **2** (`LK-125` of Ka0sAddonsCommonTasks
`docs/2026-11-30-LIBKA0S_ISSUES_112_125/`). No public member is added or removed, so
`members-38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.json` lists the same names as the version before.

- **`shownWhen = { all = { { path = p1, equals = ... }, { path = p2, equals = ... }, ... } }`**
  (**SW2**). The row is drawn while **every** well-formed clause holds; each clause is the single
  form's `{ path, equals = <value> | { <value>, ... } }`, read the same way. Every clause's path is a
  selector, watched as the single form's is, so a change to any of them re-renders the page once, on
  the next frame, coalesced per page. The case it was raised for: Ka0s Character Ledger's LDB-tooltip
  *Custom text* box, shown only while the preset is Custom **and** the style is Window.
- **`any` and `all` nest** (**SW2**). A clause of either list may itself be an `{ any = ... }` or
  `{ all = ... }` node, to any depth: `{ all = { A, { any = { B, C } } } }` reads A and (B or C), and
  every path anywhere in the tree is watched. The walk stops at sixteen levels (a cycle, in
  practice): the part of the tree past the cap is **left out like a malformed clause**, so its formed
  siblings still decide (`{ all = { A, loop } }` holds exactly while A does), and a tree with nothing
  formed above the cap switches nothing, so the row is drawn.
- **Malformed clauses, as `any` treats them.** A clause that is not a table, or a node naming no
  `path` and no list, holds for nothing, is never watched, and is **left out** of an `all` rather
  than failing it (the formed clauses decide). An `all` with no well-formed clause switches nothing,
  so its row is drawn. A raising read reads as holding, so a broken selector never hides a row by
  itself; the other clauses of an `all` still can.
- **A node carrying both lists** holds while both do (its `any` holding and its `all` holding).
  With either list present, the node's own `path` is ignored, as it was with `any`.
- **Not changed:** the single form and the `any` form, the selector watch, the next-frame re-render
  and a copy without `OptionsSwitch.lua` (every row drawn). A consumer owes nothing at its re-vendor;
  a host that worked around the missing AND (a documented deviation, a pair of rows) can retire it,
  feature-detected on `LibStub("LibKa0s-Options-1.0").MODULES.OptionsSwitch >= 2` while an older copy
  can still win LibStub (minor 1 reads an `all` node as no switch, so its row is always drawn).

Cases: `tests/test_options_switched.lua`, eight new (the Character Ledger case, the re-render on
either selector, nesting both ways, malformed clauses, a raising read, a cycle, a node with both
lists, the minor).

## What changed at version 38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.1.4: the Master controls block peels out (`FU-LK-COMPOSE`)

A pure move, on the seam `CLAUDE.md`'s census entry named for `OptionsCompose.lua` (`FU-LK-COMPOSE` of Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`, the owner's ruling *fix* on the band files): no member and no behavior changes, so `members-38.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.1.4.json` lists the same names as the version before.

- **`OptionsComposeMaster.lua` minor 1** (new, loaded after `OptionsCompose.lua`) carries the Master controls block, unchanged: the Lock frame and Sim mode words, `withNote` and `emitNoted`, THE SIM ROW (`simHooks`, `emitSim`, `armSimShow`), `masterTail`, `masterRows`, `masterButtons` and `O.MasterControls`, the same member with the same spec. It is paired on the Options shell's minor (`__masterMinor`, `__masterShellMinor`), reads `OptionsCompose.lua`'s locals through `lib.__composeKit` (private), and attaches through `lib.__AttachComposeMaster(O, desc)`, which `lib.__AttachCompose` calls last, so `Options.lua`'s attach list does not move.
- **`OptionsCompose.lua` minor 21** keeps every other composer. 1217 -> 883 lines.

A payload without the new file has every other composer and no `O.MasterControls`. The whole-folder copy brings it and `LibKa0s.xml` loads it, so a host's TOC does not change; a host whose tests load library files by name adds `OptionsComposeMaster.lua` directly after `OptionsCompose.lua`, and a suite pinning `OptionsCompose 20` re-pins it at 21.

## What changed at version 38.5.46.3.7.2.9.17.3.1.4.20.13.7.5.8.7.12.1.1.1.4: every group composer starts on the skin (`SD-LK-97`, LibKa0s#97, Batch A)

One file moves: `OptionsCompose.lua` 19 -> **20** (SD-LK-97.6 to SD-LK-97.9 of Ka0sAddonsCommonTasks `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/`, the owner's ruling R-2 of `docs/2026-11-20-LIBKA0S_94_97_99_100/`). No member is added or removed. **This is a consumer-visible change of defaults:** a host that passes nothing new gets more rows. skinning-§6 says From skin is the default for every element; through C19 the composers made each part an opt-in, so a host that forgot one kept the Ka0s pick under every skin.

- **The picker follows by default (97.6, 97.9).** `O.FontGroup`, `O.BorderGroup` and `O.BarGroup` with no `fromSkin` emit their picker's companion (`fontFromSkin`, `borderStyleFromSkin`, `barTextureFromSkin`) exactly as `fromSkin = true` does: default `true`, governing the picker, which shows the skin's value meanwhile. `fromSkin = "bar"` and `"icon"` are unchanged; no `fromSkin` is the plain family, so a border's thickness stays the player's.
- **Font flags From skin by default (97.7).** No `flagsFromSkin` is `flagsFromSkin = true` (C14's row: *From skin* first and the default). It resolves only through `S.FontFlags`, so a host that hands its stored flags to `SetFont` any other way passes `flagsFromSkin = false`, or `"@skin"` reaches the client as a flag.
- **A companion for every swatch and for Font shadow (97.8).** Each composed swatch is followed by `<color key>FromSkin`, *Use the skin's color*: `fontColorFromSkin`, `borderColorFromSkin`, `barColorFromSkin`, and ColorPair's `<key>FromSkin`. Font shadow is followed by `fontShadowFromSkin`, *Use the skin's shadow*. Each is a `bool` defaulting `true`, and its tooltip names the row it governs and says class color comes first. **A swatch is never disabled** (options-ui-§17): it stays live and keeps its stored value for when the companion goes off. **Font shadow is disabled while its companion is on**, reading ticked where the skin draws a shadow (`hud.shadow` a color) and its stored value otherwise.
- **Where they go.** After the canonical rows, before `extra`: the picker's, then the color's, then the shadow's. The first opens a line and the next pairs beside it, so FontGroup ends `[Use the skin's font] [Use the skin's color]` / `[Use the skin's shadow]`. Each is stored beside the row it governs, that row's own key plus `FromSkin` (`prefix` and `keys` included, so `keys = { fontColor = "textColor" }` gives `textColorFromSkin`); `keys` names another stored key by the companion's canonical leaf (`keys = { fontColorFromSkin = "fontColorFromSkin" }`). `omit`, `defaults`, `labels` and `tooltips` reach each by that leaf. Under `bind` each is a record field.
- **A host that already writes a companion keeps it.** A companion whose key an `extra` row declares (its `path`, or its `field` under `bind`) is the host's: the composer emits none and governs Font shadow with the host's row. Combat Trail's and Absorb Tracker's hand-written color and shadow companions therefore stay single.
- **The opt-out.** `fromSkin = false` is C19's block byte for byte: no companion, typed Font flags, no `disabledIf` or `skinValue` anywhere (`flagsFromSkin = true` still adds From skin). `flagsFromSkin = false`, `colorFromSkin = false` and `shadowFromSkin = false` each take one part back. A class or meaning color (a ColorPair over a `sem.*` meaning, a class-only tint) passes `colorFromSkin = false`, or `fromSkin = false` on a ColorPair: it takes no companion (skinning-§6).
- **Not changed:** the picker defaults (C17), the class-color pair and its words, `MasterControls`, `PositionBlock`, `O.FONT_FLAGS` and `O.FONT_FLAGS_SORT`. Font size has no companion, by ruling. `LibKa0s-WaypointArrow-1.0`'s `WaypointArrowSettings` keeps only the rows it names, so its Text block is unchanged.

Cases: `tests/test_options_compose_follow.lua` (new), and `tests/test_options_compose_skin.lua`, `_flags.lua`, `.lua`, `_arm.lua` and `_sim.lua` re-pinned; `tests/fixture_compose_golden.lua`'s calls pass `fromSkin = false`, and its strings, the C3 record, are unchanged.

## Moving to version 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2

**Take it; nothing to change.** The Master-controls *Test mode* row now declares `default = false`, so Reset all settings ends test mode as options-ui-§15 says it does; a host that patched the default onto the row deletes the patch. A group composer takes `needs`, the options-ui-§21 dependent tail, and its skin tooltips name *the General page > Skin*; a host quoting the old words re-quotes them. `O.PageHeader` takes `layout` and hands its builder the band's AceGUI container, so a host's hand-built band `SimpleGroup` can go. `O.RefuseInCombat` publishes the combat refusal for a host's own confirmation (an alias of `O.__combatRefused`). `O.Section` takes `opts.parent`, so a bespoke editor's hand-built heading can go. The flow engine reports a row with no `subgroup` after a subsection, so a page carrying one shows a Lua error until the row is fixed. A suite pinning `Options` 40, `OptionsWidgets` 47, `OptionsFlow` 3, `OptionsComposeMaster` 1, `OptionsCompose` 21 or `OptionsHeader` 1 re-pins 41, 48, 4, 2, 22 and 2. See [version 41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2](./version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2-docs.md).
