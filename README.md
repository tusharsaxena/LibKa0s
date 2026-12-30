# LibKa0s

Built to the **[Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards)**, v2.152.0,
as a library repo. That is a scope of its own. What binds here is `library-stack-§7`'s applicability
list, not the addon rule set, because there is no TOC, no player-facing README, no settings canvas and
no install. [`CLAUDE.md`](CLAUDE.md) says which sections apply and which do not, and you should read it
before changing anything. [`DEPENDENCIES.md`](DEPENDENCIES.md) lists what to install first.

## What it is

LibKa0s is a Ka0s-owned shared library. Ka0s WoW addons vendor it the way they vendor Ace3: each one
copies it into its own `libs/` folder instead of depending on it at runtime. Every module is one
LibStub major, and thirty-two of them ship today:

- `LibKa0s-Core-1.0`: the small stateless seams every other module sits on. That means secret-safe
  stringification, the window skin and its close button, a prefixed chat printer,
  `SafeRegisterEvent`, the pcalled event registration helper that stops one unknown event name from
  taking the rest of a registration block down with it, and `MakeResizable`, the bottom-right grip
  the debug console, the copy windows and the perf panel resize from.
- `LibKa0s-Tooltip-1.0` places a tooltip where WowAddonStandards' tooltip-placement rule puts it:
  beside the window group for a body element, attached and centered for a chrome element, and toward
  the screen's center for a minimap button, 2 px (`TIP_GAP`) off what it is placed against. It reads
  the frames' geometry and writes one point; it depends on LibStub and nothing else.
- `LibKa0s-TooltipBlock-1.0` writes content into a tooltip someone else owns: a block of lines under
  every item or currency tooltip, its one-pixel separator, its line fonts and the frames hung on its
  lines, kept across the client's rebuilds and put back when the tooltip clears. One post call per
  data type, ever, dispatching to hooks a newer copy can swap. Several rules and heading bands per
  tooltip, and one line-role table (heading, group, row, subrow, rate, note, hints) every Ka0s tooltip
  draws by. One call opens the block with its separator and its name, and one closes it with its key hint, alike in every addon.
- `LibKa0s-Env-1.0` reads the handful of client facts every addon needs, and reads them one way: the
  TOC manifest, the player's map id and the player's zone labels.
- `LibKa0s-Compat-1.0` holds the version-variant spell and spec readers that two or more addons had
  written the same way, plus the secret-value seam (`IsSecret`, `CanAccess`, `IsSafeKey`) every guard
  checks before it compares, and the client's container groups and bank readiness readers.
- `LibKa0s-Role-1.0` reads the player's specialization and the group role it plays, the same way on
  Retail and on WoW Forever, where the talent group with the most points tells a tank from a damage
  dealer. The host keeps the per-character store; the module keeps nothing.
- `LibKa0s-Lifecycle-1.0` is the stand-down latch. An addon can have many reasons to go inert, but
  there is one way down and one way back up. `disabled` and `perf` are two named holds on one set,
  and releasing one never brings back an addon the other is still holding down.
- `LibKa0s-Stepper-1.0` runs a host's long build a few milliseconds a frame, one step per frame,
  instead of in one frame the player feels: paused in combat, canceled at the stand-down, and never
  in the frame a large load ran in. Its idle queue runs work no frame the player caused should pay
  for (the settings panel's font preload, for a host that opts in) once a session, a few seconds
  after login. Its announcer tells the player in chat what indexing ran at load and what it took.
  `Stepper.Index` keeps an index over another addon's data, rebuilt only when that data changed.
- `LibKa0s-Bus-1.0` keeps the stand-down record for an addon's tracked bus receivers. When the addon
  stands down, every registration goes down; when it stands up, exactly what it wants now comes back.
  The strict declare-once message catalog (`Catalog`) lives here too.
- `LibKa0s-Schema-1.0`: the settings schema's runtime, minus the schema. You get the dotted-path
  primitives, the row registry, the single write seam, the bulk bracket, the profile reset's count
  and the load-time shape check.
- `LibKa0s-Pool-1.0` is the free/active widget pool this collection kept rewriting, keyed and
  unkeyed. Acquire order survives a release.
- `LibKa0s-Item-1.0` treats item identity as five primitives with no policy: read a link and its
  bonus ids, name a quality, ask the client to cache an id.
- `LibKa0s-ForeverDB-1.0` reads ForeverDB, WoW Forever's optional data addon, for what the client
  cannot say: who drops an item and how often, who sells it, where a creature stands, what an
  object is called, who gives a quest, what a trainer teaches, which quests want an item or reward
  it, what it is skinned from, and items by name. Its first lookup is what loads ForeverDB; it answers plain tables, or nil (an
  empty list) on Retail and when ForeverDB is absent, and never raises. Spots also come from the
  base addon's world coordinates, converted to map positions with ForeverDB's own zone tables, and
  from ForeverDB_Full, which loads only when a host asks for it and never in combat. Once it is
  loaded, the source lookups read its uncapped rows too, and each vendor carries its stock limit.
  From v1.136.0 it also answers the other way round, for a creature: what it drops, sells, trains
  and is skinned into, which quests it gives, ends or is killed or looted for, what a kill is worth,
  its services and its rare row, and creatures and quests by name, through indexes it builds once
  and never in combat.
- `LibKa0s-Recipes-1.0` is WoW Forever's recipe table: what each recipe takes, what it makes and
  how many (`madeMin` to `madeMax`), its skill ranks and the item that teaches it, with the reverse
  indexes `ByReagent` and `ByMade` and the gathering nodes a host names a skill for. The table is
  generated from the client's own DB2 and built on the first lookup; off WoW Forever every lookup
  answers empty.
- `LibKa0s-Verdict-1.0` answers "what is this item to me": an upgrade, a sidegrade, a downgrade,
  something you cannot use or do not want, for you or for another player. Each host builds one
  instance with `New(host)`, naming its client, and the instance keeps its own item cache, gear
  snapshot and scorer; the six Comparison settings and their two editors come with it as a
  drop-in settings section. Ka0s Drop Watcher and Ka0s Search Master judge the same item the same way
  through it. A host names only the reads it answers itself, and can stand an instance up lazily, so
  the first gear read waits for the first ask.
- `LibKa0s-Glow-1.0` is the stateless LibCustomGlow-1.0 driver: one of four glow styles and its knob
  values mapped to LibCustomGlow's positional arguments, with its two traps handled. It resolves
  LibCustomGlow-1.0 at call time and does nothing without it.
- `LibKa0s-Toast-1.0` is the alert-toast shell: one toast at a time from a queue, or a stack of
  them when the host opts in, each closed by a timer that pauses under the pointer, by its close
  mark or by a right-click, placed by a drag the host allows in test mode. The host draws the
  content with one builder.
- `LibKa0s-Feed-1.0` is the toast feed: a stack of short-lived rows, the newest at the anchor and
  the oldest dropped when it is full, each entering, holding and leaving on one clock, a repeat of
  the same key merged into its row in place, and the whole feed frozen under the pointer. The host
  fills each row from its payload with one function; the rows wear the owner's skin.
- `LibKa0s-Callout-1.0` is the center-screen call-out: a countdown of up to 20 seconds timed on an
  `endsAt` the host's own clock shares, so the two never disagree, the stock call-outs (READY, GO,
  STOP and the rest) and the host's own texts, drawn in a look the player sets and spoken by a
  bundled voice pack or the client's text to speech. Its settings section is the host's to drop
  into its own panel.
- `LibKa0s-WaypointArrow-1.0` is a small movable arrow that points the way to a
  waypoint with the distance beside it: it turns toward the target, fades from a far color to a near
  color as the player closes in (the skin's, or the player's own two), scales, drags and locks,
  draws its distance in the player's font, opens a right-click menu, and has a sample for test
  mode, in five looks. Its settings rows go into the host's own schema on the host's own paths.
  It also decides who shows a waypoint, from one list (automatic, TomTom, the arrow, chat): TomTom
  told by its folder name, one chat line and a migration from each addon's saved choice.
- `LibKa0s-Charts-1.0` is the Insights chart renderers: pooled bars, stacked bars, range bars,
  strips, heatmaps, ranked lists, legends and stat cards, drawn from the rows a host hands them, in the look
  of one host config table or its skin.
- `LibKa0s-Media-1.0` carries the art and type the collection draws with, inside the payload, along
  with the paths that reach them and the LibSharedMedia registration.
- `LibKa0s-Skin-1.0` is the skin engine: which skin each addon wears, chosen per addon, what each
  token resolves to, and the per-addon record of painted frames that lets a skin switch repaint them
  live. It ships nine skins: Ka0s Default (today's look) and eight more drawn from the owner's
  mockups, and an EllesmereUI provider that hands an addon's frames to EllesmereUI's own skin.
- `LibKa0s-Widgets-1.0` has the flat-skin dropdown button, the reorderable-list drag, the unlocked
  drag handle a player moves a frame by, a pooled line chart over a time axis, `SearchBox` (the flat
  filter-bar search box in the dropdown's skin, with a gold focus line), `TestStrip` (the amber band
  a window lays over sample data in test mode, docked under its title bar or on a HUD's top edge),
  `Footer` (a window's 24 px footer with no fill, a hairline, two muted lines, marks and the grip's corner), an autocomplete list hung under a search box, and
  the one popup menu that every instance of the dropdown drops, shared
  process-wide.
- `LibKa0s-Export-1.0` is the export every table view ends in: a view declares its columns and its
  rows, and the library writes them as CSV, TSV, Markdown or plain text, every cell guarded against
  secret values and stripped of the client's UI markup, and offers them in one modal with a Data set
  and a Format picker that ends in the copy window. From v1.139.0 the modal can also print the
  host's lines to a chat channel or a whisper, paced, and remember the player's choices.
- `LibKa0s-DebugLog-1.0` is the on-screen debug console: the window, the copy window, the two
  formatters, the buffer, and the seam that turns logging on and off.
- `LibKa0s-Slash-1.0`: the slash dispatcher, the help renderer, the schema CLI
  (`list`/`get`/`set`/`reset`/`resetall`/`version`), the shared `profile` verb and the type-aware
  value parser.
- `LibKa0s-Launcher-1.0` builds the minimap button and the broker plugin as ONE LibDataBroker
  object, registered twice. Neither broker library is a dependency.
- `LibKa0s-Options-1.0` has the most files: twenty-seven, under one major. It holds the Blizzard
  settings-canvas shell, the translation from schema row to AceGUI widget, the page's chrome (the tab
  strip, the banner, the header block, the secondary strip and the nav rail), the two-column flow
  engine that lays a page out, the drawer that folds a row of choices under a header bar, the key binding model under a
  settings-page Keybindings tab, the Skin tab where a player picks an addon's skin, its scope, its font and bar texture and its font outline, the first-run skin picker with the same rows, the dropdowns that preview each font, bar, border, background and sound they offer, and the schema composers that expand one declaration into a canonical block.
- `LibKa0s-IconBrowser-1.0` is the icon browser, promoted from Ka0s Quick Comms: a window
  where a player picks an icon from tabs (raid markers, the client's macro icons, the catalog's
  glyphs with a color), with search and a preview. A host adds tabs of its own and hides built-in
  ones.
- `LibKa0s-Perf-1.0` runs a repeatable A/B performance capture for one host addon.
- `LibKa0s-Sim-1.0` is the in-client simulator's shell. So far it is the Compat answer seam: a
  host's own Compat table, wrapped in place once, that answers from the simulator while a session
  runs and costs one field test per call while none does, and the session that binds it: start and
  its refusals, the two-phase stop, simulated event delivery and timers that die with the session,
  the step machine that plays a scenario's steps behind the host's gate, the typed verbs every
  host's `sim` slash verb shares, and the docked step panel that clicks through them.

Every module except Core requires Core, and refuses to register without it.

Each module's full contract lives in [`docs/api/`](docs/api/), one document per shipped version:
the decisions that shaped it, its `lib:New` descriptor and its public surface. This file maps the
modules and points you there. It does not restate them.

## Installing

1. Copy `LibKa0s/` into `<Addon>/libs/LibKa0s/`. Copy the whole folder, every time. The modules are
   siblings that ship as one released copy, and every file except `Core.lua` returns without
   registering anything when `Core.lua` is missing or older than the minor it needs. If `Options.lua`
   bails that way, `OptionsRegistry.lua`, `OptionsWidgets.lua`, `OptionsFlow.lua`, `OptionsIds.lua`, `OptionsIdSuggest.lua`, `OptionsIdList.lua`,
   `OptionsTabs.lua`, `OptionsTabbed.lua`, `OptionsHeader.lua`, `OptionsCombat.lua`, `OptionsCompose.lua`, `OptionsComposeMaster.lua`, `OptionsScroll.lua`, `OptionsNav.lua`,
   `OptionsDrawer.lua`, `OptionsKeybinds.lua`, `OptionsAppearance.lua`, `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `OptionsSkinPickerRows.lua`, `OptionsSwitch.lua`, `OptionsMedia.lua`, `OptionsIconChooser.lua`, `OptionsDefaultLine.lua`, `OptionsWindowTab.lua` and `OptionsSaveBox.lua` bail too, on their own `LibStub("LibKa0s-Options-1.0", true)` lookup, so the whole twenty-seven-file module
   is absent instead of half-attached. `WidgetsDropdown.lua`, `WidgetsReorder.lua`, `WidgetsDragHandle.lua`, `WidgetsDragHandleTip.lua`, `WidgetsLineChart.lua`, `WidgetsAutocomplete.lua`, `WidgetsCopyWindow.lua`, `WidgetsHeader.lua`, `WidgetsBar.lua`, `WidgetsDragPlace.lua`, `WidgetsFramePick.lua`, `WidgetsFade.lua`, `WidgetsSearchBox.lua`, `WidgetsLoading.lua`, `WidgetsVirtualList.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`, `WidgetsMarker.lua`, `WidgetsToolScale.lua` and `WidgetsSaveBox.lua` do the same
   behind `Widgets.lua`, `SkinOwnerTokens.lua`, `SkinDefs.lua`, `SkinDefsOthers.lua`, `SkinPaint.lua`, `SkinPaintExtras.lua`, `SkinPaintTitle.lua`, `SkinPaintHud.lua`, `SkinAceConfirm.lua`, `SkinPaintControls.lua`, `SkinPaintNav.lua`, `SkinEUI.lua` and `SkinAce.lua` behind `Skin.lua` (the extras, the header title's bound, the HUD looks, the confirmation box, the controls, the navigation and the AceGUI rows also behind `SkinPaint.lua`, whose painter helpers they use), `SlashParse.lua` behind `Slash.lua`, and `PerfSampler.lua`, `PerfCommands.lua` and
   `PerfPanel.lua` behind `Perf.lua`, `CorePixel.lua` and `CoreIcon.lua` behind `Core.lua`, `CalloutRoute.lua`, `CalloutSound.lua` and `CalloutSettings.lua` behind `Callout.lua`, `WaypointArrowSettings.lua` and `WaypointArrowProvider.lua` behind `WaypointArrow.lua`, `ExportWindow.lua` and `ExportChat.lua` behind `Export.lua`, `ChartsRender.lua` and `ChartsHeatmap.lua` behind `Charts.lua`, `StepperIndex.lua` behind `Stepper.lua`, and `SimTimeline.lua`, `SimPanel.lua` and `SimPanelRender.lua` behind `Sim.lua`, and `IconBrowserWindow.lua`, `IconBrowser.lua` and `IconBrowserLease.lua` behind
   `IconBrowserSources.lua`, which also returns when Media is absent or older than the minor it needs.
   `SimPanel.lua` and `SimPanelRender.lua` also return when Widgets is absent, since its scenario picker is a
   `W.Dropdown`; the simulator then runs headless from its slash verb, with no panel.
   Since v1.48.0 the folder has carried one more file than it used to. That is why you copy the whole
   folder, and never just the files you happen to have.
   **The one exception is `media/icons/`** (`library-stack-§7`, standard v2.85.0): it holds 5,837 icons,
   about 18 MB (28 MB on disk), and an addon ships only the icons it declares. Put one line directly under the
   provenance line in the addon's `CLAUDE.md` — `LibKa0s icons: all (icon picker).` for an addon whose
   UI lets the player choose among the catalog, `LibKa0s icons: none.`, or the names it draws,
   `LibKa0s icons: settings, close, ph:sword.` — then, after the copy, run
   `lua tools/prune-icons.lua <Addon>` from this checkout. The addon's vendor-sync gate (kit revision
   40) holds the copy to that line; see [docs/releasing.md](docs/releasing.md#re-vendoring-consumers).
   Icons the library draws for you count as yours: `close` (`Core.MakeCloseButton`, so the debug
   console, the perf panel and the Widgets copy window), `clear` and `copy` (the debug console) and
   `info` (the Options id list's help mark). A host that wires the debug console declares at least
   `close, copy, clear`; a pruned one draws blank, not the text fallback. Those four are the whole
   set, and it is closed at v1.75.0 (`library-stack-§7`, standard v2.86.0): no later release resolves
   a further name from your folder, and art you pass to a library widget (`W.TestStrip`'s mark, the
   simulator panel's step marks) is your own use, declared as such.
   **The second exception is `media/sounds/`** (`library-stack-§7`, *The sound subset*, standard
   v2.108.0): the Callout's voice packs, one folder each at `media/sounds/callout/<voice>/` with its
   license and credits. An addon ships only the packs it declares, on the line directly under its
   icons line (`LibKa0s sounds: none.`, `LibKa0s sounds: all.`, or the packs,
   `LibKa0s sounds: callout/female-kathleen, callout/male-joe.`), and **no line means none**, so
   only an addon that adopts the Callout with a bundled voice carries any. From v1.100.0 there are
   eight packs, about 2.7 MB in all (about 0.3 MB each): `callout/male-arena-john` (the default
   voice), `callout/female-kathleen`, `callout/female-kristin`, `callout/female-cori`,
   `callout/female-bella`, `callout/male-joe`, `callout/male-john` and `callout/male-norman`. The same
   `prune-icons.lua` run prunes it, and the vendor-sync gate (kit revision 55 and later) holds the copy to the
   line. A pack whose license makes attribution a condition is credited in the addon's README as
   its `CREDITS.md` states.
   **The third exception is the WoW Forever data** (`library-stack-§7`, *The Forever data opt-in*,
   standard v2.137.0; LibKa0s#153), and the first of code: from v1.138.0 `ForeverDB.lua`,
   `ForeverDBCreatures.lua`, `ForeverDBLoad.lua` (and from v1.141.0 `ForeverDBSpots.lua`, from v1.148.0 `ForeverDBStore.lua` and `ForeverDBSources.lua`), `Recipes.lua`, `RecipesForever.lua` and
   `GatherNodes.lua` (about 0.4 MB of Lua, the recipe table most of it) load from a second
   aggregate, `LibKa0sForever.xml`, which `LibKa0s.xml` does not list. An addon that reads
   `LibKa0s-ForeverDB-1.0` or `LibKa0s-Recipes-1.0` puts `LibKa0s forever: yes.` on the line
   directly under its sounds line (under its icons line where it has no sounds line), keeps the
   files and lists `libs\LibKa0s\LibKa0sForever.xml` in its TOC on the line directly after
   `libs\LibKa0s\LibKa0s.xml`. Every other addon writes `LibKa0s forever: no.` or nothing, since
   **no line means no**: the same `prune-icons.lua` run deletes the aggregate and every file it
   lists, and the TOC does not list it. The vendor-sync gate (kit revision 80) holds both the copy
   and the root TOCs to the line; a Retail-only addon never declares `yes`. A test runner reads the
   payload through the kit's `Loader.libKa0sFiles()`, which takes the second aggregate exactly
   when it is there.
2. Add `libs\LibKa0s\LibKa0s.xml` to the TOC's lib block, after Ace3 (and, under
   `LibKa0s forever: yes.`, `libs\LibKa0s\LibKa0sForever.xml` on the next line).
3. If you adopt Perf, declare `## SavedVariables: <Addon>PerfDB` in the TOC. That is the global name
   you'll pass as the descriptor's `sv`. Core and DebugLog persist nothing.

Do **not** list LibKa0s under `## Dependencies:`. It is vendored, not depended on, and every Ka0s
addon must work with no other addon installed.

## The modules

There are thirty-two LibStub majors, and a host adopts each one independently. The full contract for
each (the descriptor, every public member, every row field) lives in [`docs/api/`](docs/api/), one
document per shipped version. This section is the map and that directory is the reference. Nothing
here restates a signature, because a second copy of a contract is a contract that drifts.

| Major | What it is | Files | Current version |
|---|---|---|---|
| `LibKa0s-Core-1.0` | The secret-safe seam, the shared window skin, and the prefixed chat printer, with `PixelSize(frame[, n])`, the public read of `n` physical pixels (one by default) in a frame's units (CorePixel minor 2), and `PixelStop(root)` / `RefreshPixels()`, which end every pixel watch at a host's own root so nothing above it is hooked (CorePixel minor 3), and the icon crop every game icon takes, `ICON_CROP` (0.08 a side) through `IsIconArt`, `CropIcon`, `SetIcon` and `IconFloor` (CoreIcon minor 1). It depends on LibStub and nothing else, and that is what keeps the rest adoptable by non-Ace addons. | `Core.lua`, `CorePixel.lua`, `CoreIcon.lua` | [22.3.1](docs/api/Core/version-22.3.1-docs.md) |
| `LibKa0s-Tooltip-1.0` | Tooltip placement (WowAddonStandards standalone-windows, *Tooltip placement*). `PlaceBeside` (the body rule: beside the window group, right when it fits else left, top level with the element, a companion's tips on its side away from the main window), `PlaceAttached` (the chrome rule: centered above the element, below only when there is no room above), `PlaceLauncher` (toward the screen's center), `SetGroup` / `GroupOf` (window groups), `Replace`, `TIP_GAP = 2`, `AttachTitleTip` with `CLOSE_STRINGS` / `SetCloseTip` / `CloseTip` (every title-bar control's tooltip, the close's "Close"), and the wrappers every addon wrote: `PlaceOr` (place by kind, else attached above), `FollowGrowth` (re-place on growth while the element owns it), `HideFor`, `ShowLines`. No dependency, no frames, no events. | `Tooltip.lua` | [2](docs/api/Tooltip/version-2-docs.md) |
| `LibKa0s-TooltipBlock-1.0` | Content in a tooltip someone else owns (LibKa0s#124, #116). The secret-safe reads (`HookType` with one trampoline per data type, `ItemID`, `CurrencyID`, `Writable`, `IsComparison`, `ShownItemID`, `LeftLine`/`RightLine`, `NumLines`), and `NewBlock`: a per-block re-entry `Guard`, a mark cleared by OnHide and OnTooltipCleared, `AppendRows` in `gtip.*` tokens, the anchored one-pixel `Separator` with its next-frame sweep and skin repaint, `LineFont`/`RestoreFonts` (font objects swapped, never `SetFont` on the client's strings), `Hang`, `MinWidth`/`ResetWidth` and `ReleaseAll`; several rules per tooltip (`Rule`), the heading band (`Band`) and the line-role table every Ka0s tooltip draws by (`ROLES`, `SIZES`, `RoleColor`, `RoleText`, `RoleFont`, `AppendRoles`; LibKa0s#142), held on their role fonts when another addon re-fonts the tooltip on show (TooltipBlockRoles minor 2); and the one header every block opens with, the separator and the title (`Header`, `HEADER`; TooltipBlockRoles minor 3); and the one small gap under the header and over the closing key hint (`GAP`, `Gap`, `Hint`; TooltipBlockRoles minor 4). Core and Skin read at call time. | `TooltipBlock.lua`, `TooltipBlockRoles.lua` | [5.4](docs/api/TooltipBlock/version-5.4-docs.md) |
| `LibKa0s-Env-1.0` | The handful of client facts every Ka0s addon reads, read one way: the TOC manifest, the player's map id and the player's zone labels. It has no state, no frames and no events. | `Env.lua` | [2](docs/api/Env/version-2-docs.md) |
| `LibKa0s-Compat-1.0` | The version-variant client readers that two or more Ka0s addons wrote the same way: `GetSpellInfo`, `GetSpellName`, `GetSpellTexture`, `GetSpellCooldown`, `GetSpecialization` and `GetSpecializationInfo`, each a ladder from the namespaced API down to the deprecated global. Add the secret-value seam every guard asks before it compares (`IsSecret`, `CanAccess`, `IsSafeKey`) and you have nine stateless functions, with no frames, no events and no addon framework. Minor 6 adds the client's container groups and bank readiness (`ContainerGroups`, `CanViewCharacterBank`, `NumPurchasedBankTabs`, `BankerKind`, `UnreadyBankContainers`), each id matched by `Enum.BagIndex` name per client. | `Compat.lua` | [6](docs/api/Compat/version-6-docs.md) |
| `LibKa0s-Role-1.0` | The player's specialization and the role it plays. `Spec()`, `SpecsForClass(classFile)` (read from the client, so WoW Forever needs no seed), `Groups()` (WoW Forever's talent groups and the points in each), `Resolve(store)` (`role, source, detail`: the player's override, the group-assigned role, on Forever the talent group with the most points through a per-class seed, the spec API's role, then the last saved answer) and `SetOverride(store, role)`. Framework-free; the host passes its per-character store. | `Role.lua` | [1](docs/api/Role/version-1-docs.md) |
| `LibKa0s-Lifecycle-1.0` | The stand-down latch: a hold set, an edge, and two host callbacks. `standDown` fires only when the set goes from empty to non-empty and `standUp` only when it goes back to empty, so a perf run that ends under a `disabled` hold does not bring the addon back. There is deliberately no `StandUp()` member, because a bare stand-up is the bug the latch exists to prevent. Persists nothing. | `Lifecycle.lua` | [4](docs/api/Lifecycle/version-4-docs.md) |
| `LibKa0s-Stepper-1.0` | The frame stepper: a host's build one budgeted step a frame (5 ms by default, the owner's step budget) through a chain of cancelable next-frame timers. It waits out combat on one shared frame, stops while a Lifecycle latch is down, and takes no step under a hold or in a frame a large load marked (`Hold`, `Release`, `SkipFrame`); `Stats` and the host's debug sink give the steps, the ms and the largest step. The host keeps its own progress. The idle queue (`WhenIdle`, `RunIdle`, `IdleState`) runs keyed jobs once a session, `IDLE_DELAY` (5) seconds after `PLAYER_ENTERING_WORLD`, out of combat and one a frame. From v1.140.0 the load-time announcer (`Announce`: `Host`, `Begin`, `End`, `Drop`, and a stepper's `announce` field) puts one line a host in chat for its load-time indexing, each job's wall time in it (from v1.140.1 the end line alone, no start line), a shared library job (the ForeverDB load, the creature indexes, the recipe index) announced once across hosts and a disabled host silent. From v1.148.0 `Stepper.Index` builds an index over another addon's tables the same way: rebuilt only when those tables changed, the old index answering until the new one is whole. | `Stepper.lua`, `StepperIndex.lua` | [3.1](docs/api/Stepper/version-3.1-docs.md) |
| `LibKa0s-Bus-1.0` | The stand-down record for an addon's tracked bus receivers. `New` builds an instance whose `NewTarget` hands out AceEvent targets that remember what they are registered for, so `StandDown` takes every event and message down and `StandUp` puts back what is wanted now, `arg` included. Beside it sits `Catalog`, the strict declare-once message catalog, which validates the `Ka0s_<Addon>_<Event>` names at load and raises on a mistyped key. Bus owns no hold set; the host calls it from its own Lifecycle callbacks. AceEvent is resolved at call time, never required. | `Bus.lua` | [3](docs/api/Bus/version-3-docs.md) |
| `LibKa0s-Schema-1.0` | The settings schema's runtime without the schema. The host keeps its rows, and this module supplies the dotted-path primitives (`SplitPath`, `Read`, `Write`, `SameValue`), the path index, the single write seam `Set` and its all-or-nothing batch `SetMany`, the bulk bracket that makes a sweep one debug line, the profile reset's changed-row count and `Validate`. It owns no storage, sends no message and formats no value. | `Schema.lua` | [4](docs/api/Schema/version-4-docs.md) |
| `LibKa0s-Pool-1.0` | The free/active widget pool this collection kept rewriting, in a keyed and an unkeyed form. `ReleaseAll` parks backward, so a position gets its own object back on the next pass. The keyed form leaves order undefined on purpose. | `Pool.lua` | [3](docs/api/Pool/version-3-docs.md) |
| `LibKa0s-Item-1.0` | Item identity as five primitives and no policy: read an item link and its bonus ids, name a quality, ask the client to cache an id. What an uncached item *means* stays the host's decision, because two addons here disagree about it in writing. | `Item.lua` | [3](docs/api/Item/version-3-docs.md) |
| `LibKa0s-ForeverDB-1.0` | The one reader of ForeverDB, WoW Forever's LoadOnDemand data addon (an optional dependency: `## OptionalDeps`, never `## Dependencies`). `Available()` (`ok, reason`: `"client"` off Forever, `"missing"`, the client's load reason, `"reshaped"`; the first call is the one `LoadAddOn`, once a session), `IsLoaded()` and `Status()` (the diagnostics' reads, which never load), and the lookups `Meta`, `NPC`, `Item`, `Quest`, `ItemSources` (drop, object and container sources with chances on 0..1, vendors, the world-drop level), `VendorPrice`, `Spots` (map points on 0..1) and `TrainerSpells`, each a fresh table or nil, never a raise; from minor 2, Item Search's `SearchItems` (by name, through a session index), `QuestsForItem` (quest item objectives), `RewardFrom`, `StartsQuest` and `SkinnedFrom`, each `{}` (or nil) when unavailable; from minor 3, `Object` (an object's name, or nil for a nameless row); from minor 4, `Spots` reads ForeverDB_Full's `spz` (when loaded), then `spm`, then the base `spw` world coordinates through the pure `WorldToMap` (ForeverDB's `umaa` and `zbord`, no client map API), and answers its origin second; `VendorPriceAt` (`vendx`, then `vp`) and `VendorPrice` across both; `FullStatus()` (never loads), `LoadFull()` (the one ForeverDB_Full load: refused in combat, once a session, measured) and `FullCost()`; from minor 5, while ForeverDB_Full is loaded, `ItemSources`, `SkinnedFrom`, `VendorPrice` and `VendorPriceAt` read its uncapped rows, `ItemSources` answers its `origin` and each vendor's limit and price in `vendorInfo`, and `Status()` its `sources`; from minor 8 that limit is `vlim`'s alone, with its `restock`, and the purchase stack is `stack` (LibKa0s#146). From minor 7 a second file, `ForeverDBCreatures.lua`, adds the creature lookups (`DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`, `SearchNPCs`, `SearchQuests`, `Services`, `Rare`, `Money`, `ItemPrice`, `Trains`, `QuestInfo`) over reverse indexes built once and never in combat, with `PrepareIndexes()`, `PrepareIndexesStep()` (the builds a few milliseconds a frame, never loading ForeverDB, from v1.138.0 `SearchItems`' item-name index among them), `IndexStatus()` and, from v1.138.0, `IndexReady(name)` (a host's "Indexing..."); and the shell's `QuestsSourcingItem` answers the quests whose source item (`qx` position 18: a letter, or a quest item carried to the turn-in) is the item, and `ItemVendors` an item's vendors alone (`ItemSources`' `vendors` and `vendorInfo`, none of its drop rows read). From v1.137.0 a third file, `ForeverDBLoad.lua`, schedules the load itself (LibKa0s#150): `ScheduleLoad{ host, moment, full, delay }` (idle, the default, a few seconds after login and out of combat, once a session across every host; use; never), `RequestLoad{ host, full, onDone }` for a hover, key or window (the next safe frame, never the caller's), and `LoadStats()` / `LoadLine()`, each load's ms and MB for the diagnostics; from v1.138.0 `WithdrawLoad(host)` takes back a host's pending asks when it stands down (LibKa0s#155), and `FullStatus()` answers `"failed"` after a failed Full load. From v1.138.0 `ItemSources(id, { kinds })` builds only the kinds asked and `ItemSourceCounts(id)` counts each kind without building a row, for a host that builds an item's tabs one at a time (LibKa0s#157). From v1.140.0 the scheduler's base load, an idle Full load and the stepped creature build announce themselves through the Stepper's load-time announcer. From v1.141.0 `IsToy(itemID)` answers whether ForeverDB's `toy` table lists the item (true or false, never nil), and `WorldToMap` and `Spots` live in a fourth file, `ForeverDBSpots.lua`, unchanged. From v1.148.0 `UseIndexStore(store)` keeps the base's indexes in a table of the host's SavedVariables, in a fifth file, `ForeverDBStore.lua`, so a session with the same ForeverDB reads them back instead of building them, and ForeverDB_Full arriving with the base's skins and vendors keeps those two. In a sixth, `ForeverDBSources.lua`, `DescribeSources(itemOrSources, opts)` names, orders, merges and filters an item's drop sources, with `MergeNamedObjects`, `IsTestSource`, `ChanceText` (a chance as text) and `Readable()` (whether ForeverDB is readable now, never loading it); a drop row's `seen` and `looted` say how many corpses or opens its chance rests on. From v1.150.0 `RecipeTaught(spellID)` answers who and what teaches a recipe: its trainers (name, title, faction) and the items that do. No row of ForeverDB's GPL data is in the library or its tests. | `ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua`, `ForeverDBStore.lua`, `ForeverDBSources.lua` | [12.6.3.1.1.2](docs/api/ForeverDB/version-12.6.3.1.1.2-docs.md) |
| `LibKa0s-Recipes-1.0` | WoW Forever's recipe table and gathering nodes, moved from Ka0s Search Master (then Ka0s Item Search) for it and Ka0s TradeCraft. `Get(spell)` (reagents, the item made with `madeMin` / `madeMax`, skill ranks, the teaching item), `ByReagent(item)`, `ByMade(item)` (the recipes that make an item), `GatherNode(name)` (from v1.149.0 `GatherNode(name, id)`, ForeverDB's own node by object id first), `Count()` and `Build()`. `GatherKind(name, item)` (from v1.148.0) says whether an object is fished, mined or picked, and the skill it needs. Lazy: the first lookup builds the indexes and lets the builder go; `StartIndexing()` builds them a step a frame through the Stepper instead, `IndexStep(budgetMs)` is one such step and `IndexReady()` says whether a lookup would build. The table is generated by `tools/seeds/recipes.py` from a frozen `wowf` bundle and registers on WoW Forever alone, so elsewhere every lookup answers empty. From v1.140.0 the index build announces itself once, through the Stepper's load-time announcer, however many steppers advance it. | `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua` | [6.2.3](docs/api/Recipes/version-6.2.3-docs.md) |
| `LibKa0s-Verdict-1.0` | The upgrade verdict engine, promoted from Ka0s Drop Watcher on the owner's ruling (R4 of DropWatcher#19's design) for its two consumers, Drop Watcher and Ka0s Search Master. The lib-level kernel is pure and names the client per call: `Evaluate(facts, candidate, opts)` (the verdict, its deltas and reasons), `Equippability`, `ItemVerdict`, `TrackDelta`, `SubClassKey`, `OffSpec`, the per-client `ClassData`, `TierTokens`, the constants `C`, the default client `Reads`, `Collect`, `ItemRead`, `Facts`, `Score` and `Gear`. `New(host)` answers an instance bound to one client (`"retail"` or `"forever"`) and the host's `config`, `L`, `reads`, events and `onChange`, with its own facts cache, gear snapshot, timers and pending scores: `Judge(link)` (`me, pending`), `JudgeFacts`, `Facts`, `Request`, `Snapshot`, `Candidate`, `ScoreFor`, `StandUp` (`StandUp{ lazy = true }` defers the first gear read to the first ask, quietly) and `StandDown`; `host.reads` names only the reads the host answers itself, every other read forwarding to `Reads` at each call. `questItems = true` on the host (from v1.148.0) names a tradable quest item's kind. `Settings` is the Comparison section a host drops into its LibKa0s-Options-1.0 panel: `DEFAULTS`, `Rows(spec)`, `Section(ctx, O, spec, tab)`, `Tabs(O, spec)` and `WeightRange(v)` (the weight slider runs -5..20 and stretches to a stored weight beyond it), every write handed to the host's `spec.set`. | `Verdict.lua`, `VerdictConstants.lua`, `VerdictClassData.lua`, `VerdictTierTokens.lua`, `VerdictEvaluate.lua`, `VerdictReads.lua`, `VerdictCollect.lua`, `VerdictFacts.lua`, `VerdictScore.lua`, `VerdictGear.lua`, `VerdictSettings.lua` | [6.2.1.1.1.1.2.3.4.4.4](docs/api/Verdict/version-6.2.1.1.1.1.2.3.4.4.4-docs.md) |
| `LibKa0s-Glow-1.0` | The stateless LibCustomGlow-1.0 driver. `Start(frame, style, knobs, key, frameLevel)` and `Stop(frame, style, key)` map one of four styles (`button`, `proc`, `pixel`, `autocast`) and its knob values to LibCustomGlow's positional arguments, with its two traps handled (`pixelLength` 0 means automatic; a boolean is false only when false). No defaults, no ranges, no lifecycle: the repaint gate, the proc burst and the triggers stay the host's. LibCustomGlow-1.0 is resolved at call time, and without it nothing is drawn. | `Glow.lua` | [2](docs/api/Glow/version-2-docs.md) |
| `LibKa0s-Toast-1.0` | The alert-toast shell. `Toast:New(d)` answers a toast that shows one payload at a time, or with `d.stack` up to that many stacked `"DOWN"` or `"UP"` from the saved point (`SetStack` for a host's settings rows), and queues the rest (the oldest dropped past a cap), closes after the host's duration with the countdown paused under the pointer, closes on its close mark or a right-click, and can be dragged only while the host's `draggable` says so, its position kept in the host's profile through `getPosition` / `setPosition` in UIParent's units. Scale and an optional alert sound come from the host; the frame is frame-layering's T5 alert tier. The content is the host's: `d.build(frame, payload)` is the one presentation argument. `Clear` is the stand-down, `Hold` / `Release` a host's combat hold, `Preview` test mode's placement. From v1.142.0 `d.alpha` (a value or a getter, 10 to 100%) is every toast's opacity, with its close mark kept at full opacity, `SetAlpha(a)` changes it on every toast on screen until the next `Refresh`, and `d.channel` is the alert's sound channel, one of `CHANNELS` (`DEFAULT_CHANNEL` `"Master"`). It needs only Core's `ApplySkin` and `MakeCloseButton`, so it runs beside the v1.77.0 payload. | `Toast.lua` | [6](docs/api/Toast/version-6-docs.md) |
| `LibKa0s-Feed-1.0` | The toast feed, promoted with one consumer (Loot History #38) on the owner's ruling. `Feed:New(d)` answers a feed of up to ten rows on screen, the newest at the anchor of one of nine slots and growing up or down from it, the oldest dropped past the player's cap. One unparented clock, armed only while a row needs it, drives each row's enter (a fade or a slide), hold, exit (a fade, a slide or none), optional countdown bar, merge pulse and smooth slide, so the bar and the fade never drift. A push under a live key within the merge window folds into that row in place (`d.merge`), restarting its hold. Hover freezes the feed (`motion.pin`), a right-click dismisses, `SetClickThrough` lets the pointer through, `SetLocked(false)` docks a Widgets drag handle whose drop becomes a nudge from the nearest slot (`onMoved`), never clamped to the nudge sliders' range, and `SetStrip` docks the test or sim strip. `d.onClose(row, reason, payload, key)` tells the host once per shown row as it is freed. Pushes wait while frozen or held (`Hold` / `Release`, a host's combat hold) and drain the newest `shown`. The look is `d.style` over the owner's skin, part by part, with a plain look without one. The content is the host's: `d.content(spec, payload, key)` fills a reused flat row spec. `Clear` is the stand-down, `Preview` test mode's rows, and `Feed.PreviewRow` draws one row inside a host's settings page with every part's rect. From v1.142.0 `layout.alpha` (10 to 100%, `ALPHA_MIN` .. `ALPHA_MAX`) is the whole feed's opacity, taken on the build and every `Refresh`, with the drag handle and the strips kept at full opacity. | `Feed.lua`, `FeedModel.lua`, `FeedRow.lua`, `FeedRowFit.lua`, `FeedInput.lua`, `FeedPreview.lua` | [6.10.9.3.4.4](docs/api/Feed/version-6.10.9.3.4.4-docs.md) |
| `LibKa0s-Callout-1.0` | The center-screen call-out. `Callout:New(d)` answers an instance that keeps its settings in the host's `db`. `Countdown{ endsAt, from, finish, onTick, onDone }` counts down up to 20 s, the number read as `math.ceil(endsAt - GetTime())` on the frame, so a host clock reading the same `endsAt` flips on the same frame; `Show(keyOrSpec, opts)` shows one of the 23 stock call-outs, a number, or a custom text with an optional host sound file. The look (font, size, outline, shadow, per-kind colors, a glow behind the text as AuraMaster's, with its intensity, thickness, offsets and a custom, class or skin color, animation, a saved position moved with unlock-to-move) and the sound (one of eight bundled voice packs, an arena announcer by default, the client's text to speech, or none) are the player's settings. `CalloutSettings.lua` builds the settings over the host's Options instance or plain frames: one Callout tab, a Preview block (test buttons that play the real call-out, with no sample line from 4.5) over Look and Sound side tabs with no stock texts (`SettingsTab`, the documented shape), or the Look, Sound and Texts tabs with a live sample line (`BuildSettings`, `SettingsTabs`). From 4.5 the look's defaults are the owner's: Oxanium SemiBold, a 1 px shadow and a black 1 px glow. From 5.6 the descriptor's `onClose` and `onSettings` give the drag strip its close mark and what its settings mark opens, and the look follows the skin (the Skin font, its outline, glow color and shadow, numbers in its HUD text color and the meaning kinds in its `sem.*` colors until the player picks one), the text drawn through the owner's `S.HudFont`; `FollowKeys` names what a host's one-time step moves and `MoveToSkin` moves it. From 8.1.1.7 `Show(what, { tag })` and `Countdown{ tag }` draw a test or simulated call-out's mode tag as a smaller line under the word, keeping a stock key's voice line. For a Ka0s host (`architecture-§5`), `SchemaRows(prefix)` answers every setting as a schema row the host registers in its own schema (`{ texts = false }`, from 3.4, leaves out the stock texts' rows, the one tab's shape, and then the host's seam refuses a stock text's or a mute's write), and with the descriptor's `path` and `set` every write, a drag's saved point included, goes through the host's write seam. From 9.1.1.8 three more settings, each defaulting to the draw before it: `alpha` (the call-out's opacity at its peak), `tagScale` (the tag line's share of the word's size) and `fade` (the end fade's length, 0 for none), with their Look rows Opacity, Tag line scale and Fade-out duration. No SavedVariables of its own, no secret value; `Suspend` / `Resume` stand it down. | `Callout.lua`, `CalloutRoute.lua`, `CalloutSound.lua`, `CalloutSettings.lua` | [9.1.1.9](docs/api/Callout/version-9.1.1.9-docs.md) |
| `LibKa0s-WaypointArrow-1.0` | The waypoint arrow. `WaypointArrow:New(d)` answers an instance that owns no settings: `SetTarget{ mapID, x, y }` (or world yards, or `SetProvider(fn)`) points it, measured against the player's place and facing while shown; `Clear` hides it. Five looks (Flat, Ridge, Raised the default, Faceted, On the ground, the last an angle sheet), a far-to-near color fade (the skin's accent and good color, or the host's two), the distance text in the player's font on any side of the arrow (or hidden), in the skin's HUD text color and shadow by default (`fontColorFromSkin`, `fontShadowFromSkin`; a class color first), with the target's name under it and the distance in yards or compact, scale, x and y offsets and a lock (a drag writes the offsets back through the host's `set`), a right-click menu (Clear waypoint, Share in chat, Show on map, Lock, Reset position, and the host's own items), a sample for test mode, which from 4.3 carries its own docked `TestStrip` when the descriptor's `sampleStrip` asks for it. `SettingsRows(opts)` answers path schema rows on the host's own paths, the Font and Position blocks composed by the host's Options instance when it passes one. Who shows a waypoint (LibKa0s#141): `PROVIDERS` (auto, tomtom, arrow, chat), `TomTomLoaded()` by folder name, `AddTomTomWaypoint(spec, from)` under pcall, the pure `Resolve(choice, tomtomLoaded, arrowAvailable)`, `ProviderRow(opts)` with `ProviderValues` and `ProviderLabel`, the shared chat line `SetLine(spec, providerLabel[, fmt])` and `MigrateProvider(old, map)` with `PROVIDER_MIGRATIONS` for Search Master, Trade Craft and Character Ledger. From 6.4.1 the `alpha` setting (10 to 100%) is the arrow's and its text's opacity, the fader's resting alpha, with the sample's strip kept at full opacity, and `SettingsRows` answers its Arrow opacity row. | `WaypointArrow.lua`, `WaypointArrowSettings.lua`, `WaypointArrowProvider.lua`, `media/waypoint/` | [6.5.1](docs/api/WaypointArrow/version-6.5.1-docs.md) |
| `LibKa0s-Charts-1.0` | The Insights chart renderers. `Charts:New(content, host)` answers a context whose pooled bars, stacked bars, range bars, strips, heatmaps, list panels, legends, stat cards and dividers draw into `content`, every hover stating its value. One host table carries the pool, the colors, the fonts, the tooltip and the drawing seams, each optional: `host.owner` takes them from that owner's skin, and a skin switch repaints the free list as well as the active one. The rows and the layout pass are the host's. | `Charts.lua`, `ChartsRender.lua`, `ChartsHeatmap.lua` | [7.5.1](docs/api/Charts/version-7.5.1-docs.md) |
| `LibKa0s-Media-1.0` | The art and type this collection draws with: 5,837 white icon TGAs from three sets (Open Iconic and Phosphor, MIT; Game-icons.net, CC BY 3.0) and one the library draws itself (`dash`, MIT), fifteen generated statusbar textures (a bar of its own for every skin but WoW Default among them), the Glass skin's generated rounded border and fill (the LSM `border` and `background` catalogs), and thirty-five faces, each under its own locale mask: Ka0s Default's Prototype, Obsidian's Expressway, WoW Forever's Fira Sans Medium and SemiBold, the faces the other skins draw (Azeroth's Open Sans, Glass's Avant Garde, High Contrast's Doris PP, Ember's Emblem, WoW Default's Ubuntu and WoW Midnight's Segoe UI, with their other weights), and every older face, kept whether or not a skin names it (JetBrains Mono, Nunito, Vollkorn, Bitter, Philosopher, Atkinson Hyperlegible, Oxanium, Inter and Fira Sans Regular), and the Callout's two display faces, Bebas Neue and Russo One. `media/fonts/FONTS.md` is the record of each face. All of it sits inside the payload, along with the paths that reach it, the set catalog and the LibSharedMedia registration. | `Media.lua`, `MediaIcons.lua`, `media/` | [14.1](docs/api/Media/version-14.1-docs.md) |
| `LibKa0s-Skin-1.0` | The skin engine. A skin is a token table; each addon registers as an **owner** (`Skin:RegisterOwner`, its folder name) and wears its own choice of skin, read once from its profile and moved by `SetChoice`, which resolves the skin, repaints every frame recorded for that owner (and no other) that is shown now, a hidden one on its next show (`PaintPending` paints those at once), and fires the owner's `OnLooksChanged`. `Skin:For(owner)` is the owner's facade, the painting vocabulary as late-bound trampolines that survive a minor upgrade. `FROM_SKIN`, `Resolve` and `ResetToSkin` let a HUD setting follow the skin. `GetIgnore` and `SetIgnore` hold an owner's two exceptions, its settings panel and its fonts left as the client draws them, and a change applies live. `GetOverride` and `SetOverride` hold an owner's font and bar texture overrides, laid over its skin's tokens, and the `BarTexture` primitive paints that bar on a Texture or a StatusBar. `GetOutline` and `SetOutline` hold an owner's font outline mode (all text, HUD text only, or off; HUD text only by default), applied wherever the skin's outline tokens are read; the facade's `FontFlags` resolves an element's stored font flags (*From skin* by default) through it, and `HudFontSize` scales a HUD element's stored size so every skin's HUD text is as wide as Ka0s Default's, as each skin's body and title sizes are. `RegisterOwner`'s `opts.tokens` gives an addon its own named colors, which keep their Ka0s Default value under Ka0s Default and resolve through whichever skin it wears otherwise. `SkinDefs.lua` holds the token schema and the nine skins: Ka0s Default, which sets every token and draws Prototype and a bar of its own, then Obsidian, Azeroth, Glass, High Contrast, Ember, WoW Default, WoW Midnight and WoW Forever. `SkinPaint.lua`, `SkinPaintExtras.lua`, `SkinPaintHud.lua` and `SkinPaintControls.lua` are the primitives the facade calls (`S.Shell`, `S.Button`, `S.ListRow`, ...): each paints from the owner's tokens, fades stock art by alpha, keeps its overlays on a holder frame, records what it painted so a skin switch repaints it, and never branches on Ka0s Default: that skin is painted from its tokens like any other, and its tokens carry the look of the code it replaces. `SkinEUI.lua` is the EllesmereUI provider: an owner on the `eui` source is painted by EllesmereUI's own skinning facade while its gate holds (`GetEUIStatus`), with the Ka0s extras colored from EllesmereUI's accent, panel color and font, one reload away from a Ka0s skin once EllesmereUI has painted. `SkinAce.lua` paints the AceGUI rows a settings page acquires for that page's owner (`PaintAce`, through a proxy on the Options instance's `O.AceGUI`) and gives each one back to AceGUI's shared pool stock on release; `AliasAceType` paints a host's own AceGUI type as the stock type it is built from. | `Skin.lua`, `SkinOwnerTokens.lua`, `SkinDefs.lua`, `SkinDefsOthers.lua`, `SkinPaint.lua`, `SkinPaintExtras.lua`, `SkinPaintTitle.lua`, `SkinPaintHud.lua`, `SkinAceConfirm.lua`, `SkinPaintControls.lua`, `SkinPaintNav.lua`, `SkinEUI.lua`, `SkinAce.lua` | [20.1.28.11.20.20.1.2.1.22.1.6.10](docs/api/Skin/version-20.1.28.11.20.20.1.2.1.22.1.6.10-docs.md) |
| `LibKa0s-Widgets-1.0` | The collection's flat-skin dropdown button and the one popup menu every instance of it drops, shared process-wide across addons. `SaveBox`, a one-line text box that shows whether its text is stored and stores it on Enter or its Save button (v1.151.0). Then `SearchBox`, the flat filter-bar search box in the same skin, with a hint while empty, a gold border while it has focus and, from WidgetsSearchBox minor 1, an "x" clear mark inside its right edge while it holds text (none on a settings page) and a typing debounce: what the player types reaches the host's `onChange` once, 0.15 s after the last key, and Enter, the mark and a host's `SetText` at once. Then `TestStrip`, the mode strip: the amber band a window lays between its chrome and sample data while test mode is on, or with `kind = "sim"` the cyan band of a simulation, born hidden, and from minor 27 docked by the library directly under a window's title bar or on a HUD's top edge (flipped under it near the screen's top), with the body offset it publishes. Then `Footer`, a window's footer in the Combat Trail look: no fill, a one-pixel hairline in the skin's `divider`, a left and a right line in `text.muted`, a slot of catalog marks and the resize grip's corner, `FOOTER.HEIGHT` 24 under every skin. Then `HeaderButtons`, a window header's one strip of marks (extras, settings, close), where from WidgetsHeader minor 3 any mark takes a badge (`SetBadge`) and an extra takes an ink-box crop, art swapped at run time (`SetArt`) and a shown state (`SetShownState`; a hidden extra takes no slot). Then `ReorderList`, which gives any list drag-to-reorder: the handle, the copy carried under the cursor, the insertion line, the bounded box each row sits in and the clamp, but no row content at all. And `DragHandle`, the labeled strip with a help mark (and optionally a close mark) that a player drags a movable frame by; from minor 18 a host may hand it its placement (`spec.place`: on the edge the display grows away from, as wide as the display, its test strip docked beyond it with `dock = "anchor"`, a free drop saved where released and an opt-in snap) and one `openSettings` for the gear and every right-click. And `LineChart`, a pooled line chart over a time axis with markers, dashed ranges and a hover crosshair. And `Autocomplete`, a suggestion list hung directly under a host's `EditBox`, in the box's own width and skin, with a debounced provider and keyboard picking. And `VirtualList`, a list of any length drawn through a fixed pool of rows sized to its viewport, each row bound to the data row it shows as the list scrolls, so 10,000 rows build only the rows in view. And `ReorderPool`, a drag-to-reorder list that owns its rows, each made once with its handle and row box and bound again on every repaint, the same drag as `ReorderList`, whose controller and the pool both answer `IsDragging()`; from WidgetsReorderPool minor 2, opt-in, its rows may be of several kinds and heights, with headings a drag cannot cross, may hold the host's own widgets with a release path, and may be built a step at a time, and `RowBox` draws the row box alone for a list that is never reordered. And `VirtualBand`, the visible band of a host's own scroll frame drawn first, over entries of several kinds and heights (a header, a row, a detail card measured once it is painted), each kind from its own pool, so a long mixed table lays out as arithmetic and builds frames for the band alone. And `FramePick`, the frame picker: point at any frame on screen and click it to name the frame a host attaches something to (the nearest named ancestor, never a forbidden frame, the screen or the host's own), with `ResolveFrame` to find it again by name and `ANCHOR_POINTS` for the anchor dropdowns. Widgets takes its art and its glyph face as parameters, because a vendored copy cannot know which addon folder it sits in. Every constructor takes an optional skin owner, the caller's folder name: once that addon registered it with `LibKa0s-Skin-1.0` the control wears and follows its skin, the shared menu included, and any other name draws exactly as before; `OwnerWarnings` tells a host of each widget built with no owner inside a window its skin paints. `LoadingState` is the "Loading..." line a pane or a list shows while it waits on a load or a stepped build. `TitleMarker` is the line under a window's title bar that says its rows are a test mode's samples or a simulation's. `ToolScale`, `ApplyToolScale` and `RefreshToolScale` give the library's own windows the player's one Tool window scale. | `Widgets.lua`, `WidgetsDropdown.lua`, `WidgetsReorder.lua`, `WidgetsDragHandle.lua`, `WidgetsDragHandleTip.lua`, `WidgetsLineChart.lua`, `WidgetsAutocomplete.lua`, `WidgetsCopyWindow.lua`, `WidgetsHeader.lua`, `WidgetsBar.lua`, `WidgetsDragPlace.lua`, `WidgetsFramePick.lua`, `WidgetsFade.lua`, `WidgetsSearchBox.lua`, `WidgetsLoading.lua`, `WidgetsVirtualList.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`, `WidgetsMarker.lua`, `WidgetsToolScale.lua` | [35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1](docs/api/Widgets/version-35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1-docs.md) |
| `LibKa0s-Export-1.0` | The shared export surface (LibKa0s#122). `Serialize(data, format, opts)` writes a table (`columns`, `rows`) or a book of tables as CSV (RFC 4180, byte-identical to Ka0s Loot History's), TSV, Markdown or aligned plain text, each cell through `Cell` (the secret guard first, then `Plain`, which strips the client's color, texture, atlas, link and protected-string escapes), with an optional raw sibling per column (copper, seconds, epoch). `Window(descriptor)` is the export modal handle: a Data set and a Format picker and one button, ending in `Widgets.CopyWindow`, a companion window in its owner's skin. From v1.138.0 `Job(data, format, opts)` is the same serializer a slice of rows a step (`Serialize` is that job run in one call), and the modal builds an export over `STEP_ROWS` rows, or a dataset's stepped `prepare` provider, a step a frame behind a "Preparing... N%" button that a click, a pick or a close cancels (LibKa0s#159). From v1.139.0 `ChatSend(lines, spec)` puts an export's lines in chat, Ka0s MultiMeters' send promoted (eight channels with Whisper and Whisper my target, a 0.3 s stagger with a 1 s gap every 5 lines, Say, Yell and Channel inside the click, a 255-byte cut, the no-such-player cancel), and the modal takes opt-in host rows, a Channel row, a Whisper-to row and a Print to Chat button, remembered choices through the host's `memory`, an `available()` gate and a dataset's refusal (LibKa0s#163). From v1.148.0 a host's `marker` makes the modal say when the rows it exports are a test mode's samples or a simulation's (LibKa0s#171). | `Export.lua`, `ExportWindow.lua`, `ExportChat.lua` | [2.5.1](docs/api/Export/version-2.5.1-docs.md) |
| `LibKa0s-DebugLog-1.0` | The on-screen debug console (movable window, color-coded log, copy box, and the one seam that turns logging on and off), plus the diagnostics report a player sends with a bug report, the change gates (log once, log on change) the console re-arms on Clear and on enable, and the at-enable queue that holds a state line written while logging is off until it is turned on. The library writes the markers, the identity header and the cap, and runs each section an addon supplies under its own pcall. The console window lives in its own file, and it wears and follows its skin owner, the host's `addonName`, once that addon registered with `LibKa0s-Skin-1.0`. The open timer brackets a window open or a transition and writes one TIMING line with its parts, the heap move and the owner's budget, keeping per-label counts for the report, and the long-frame watch names the host's last work before a hitch. On a console that opts in (`stepReports`), a long report writes its header at once and the rest a few milliseconds a frame, in order. | `DebugLog.lua`, `DebugLogDiagnostics.lua`, `DebugLogGates.lua`, `DebugLogWindow.lua`, `DebugLogTiming.lua` | [28.19.2.7.1](docs/api/DebugLog/version-28.19.2.7.1-docs.md) |
| `LibKa0s-Slash-1.0` | The slash dispatcher, help renderer, schema CLI and type-aware value parser. In other words, everything between "the user typed `/at something`" and "a setting changed". | `Slash.lua`, `SlashParse.lua` | [24.2](docs/api/Slash/version-24.2-docs.md) |
| `LibKa0s-Launcher-1.0` | The minimap button and the broker plugin, as ONE LibDataBroker-1.1 object of `type = "launcher"` registered twice: with LibDBIcon-1.0 for the button, and with whatever broker display the player runs. It has one `OnClick`, implementing launcher-§2. Left-click opens the settings panel; right-click opens the client's context menu of the toggles the host supplies (Enabled, Locked, Test mode, Show window). There is one library-drawn status tooltip (launcher-§1), and LibDBIcon's own `minimap` table comes from the host. Neither broker library is a dependency. Both are resolved with `LibStub(…, true)` at register time, and every degradation is named, not raised. | `Launcher.lua` | [12](docs/api/Launcher/version-12-docs.md) |
| `LibKa0s-Options-1.0` | The settings panel: canvas shell, page registry, lazy Defaults button, the refresh trio, five widget makers (a text row is a save box from v1.151.0), a grid of one-choice-per-row checkbox cells, an input and list for adding spells, items or currencies by id, link or name, the two-column flow engine, the tab strip every page draws (a page may keep each tab built across clicks, `opts.keep`, so a click back re-shows it with no widget made; from OptionsTabbed minor 6 a kept host tab's own objects live and are released with its body, `O.KeepOwn`, and a fill that lands later is held to it, `O.KeepDefer`), the nav rail a page that edits one instance out of many may lead with, the same look as side tabs inside a page's content, a drawer (a header bar that opens a bordered box of ordinary rows), the Keybindings tab that edits a host's own key bindings in the client's binding set, the Skin tab (`appearance`, its key kept) where a player picks the skin an addon wears, says whether it reaches the settings panel and the fonts, overrides its font and bar texture, sets its font outline (and copies all of it to every other loaded Ka0s addon), the first-run skin picker a host shows before any settings are opened, which carries the tab's font, texture, outline and scope rows (a pick previews, **Apply** saves, closing puts it back, **Apply to all Ka0s addons** copies the lot, one window at a time across every Ka0s addon; its skin list is built on its first open, and the skins' faces load a step at a time, in idle time after login for a host that opts in) and `O.SkinVerb`, which opens that picker again for a host's `/xx skin`, rows a page shows only while a selector (any of several, or all of several, the two nesting) holds a value (`shownWhen`), the schema composers that expand one declaration into a canonical font / border / bar / Master-controls block (a media picker can follow the skin through an opt-in companion), and the `Ka0sMedia_*` AceGUI picker types, dropdowns that draw each entry in its own face or beside its swatch, with a play button on a sound row, which a row asks for by name and which an `LSM30_*` row draws too, whether or not that type is registered, and `O.IconChooser`, the row that shows a setting's icon and opens the icon browser to change it, through one browser lease per instance and key unless the host hands its own (`O.IconChooserLease`, stood down and up with the host by `O.IconChooserStandDown` / `O.IconChooserStandUp`, read by `O.IconChooserIsStoodDown`). A page whose host is a registered skin owner wears that owner's skin: header, tab strip, nav rail, drawers, combat cover, scrollbar and the AceGUI rows. It re-registers no AceGUI type it did not define, today: AceGUI's widget table is shared by every addon in the client, so a re-registration of a foreign type, if one were ever needed, would live here (library-stack-§9), and the `Ka0sMedia_*` pickers are types of the library's own. From v1.148.0 a composed row's tooltip says its default (LibKa0s#168). | `Options.lua`, `OptionsRegistry.lua`, `OptionsWidgets.lua`, `OptionsFlow.lua`, `OptionsIds.lua`, `OptionsIdSuggest.lua`, `OptionsIdList.lua`, `OptionsTabs.lua`, `OptionsTabbed.lua`, `OptionsHeader.lua`, `OptionsCombat.lua`, `OptionsCompose.lua`, `OptionsComposeMaster.lua`, `OptionsScroll.lua`, `OptionsNav.lua`, `OptionsDrawer.lua`, `OptionsKeybinds.lua`, `OptionsAppearance.lua`, `OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`, `OptionsSkinPickerRows.lua`, `OptionsSwitch.lua`, `OptionsMedia.lua`, `OptionsIconChooser.lua`, `OptionsDefaultLine.lua`, `OptionsWindowTab.lua` | [43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2](docs/api/Options/version-43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2-docs.md) |
| `LibKa0s-IconBrowser-1.0` | The icon browser: a window that lets a player pick an icon from tabs (raid markers, the client's macro icons, the catalog's glyphs with a color) with search, a footer preview and Choose and Cancel. Each tab is a descriptor, so a host adds tabs of its own and hides built-in ones. `IB:New(spec)` answers a browser per host, configured with the host's owner, title, layers, Options instance, timers and combat test; picks come back through `onChoose`. `IB.Lease(spec)` is the host seam (built on the first ask, closed on stand-down, a profile change and the settings window hiding), `IB.Resolve` turns a stored pick into its texture and tint with a fallback, and `spec.fileIdOnly` offers FileDataIDs only. Promoted from Ka0s Quick Comms. | `IconBrowserSources.lua`, `IconBrowserWindow.lua`, `IconBrowser.lua`, `IconBrowserLease.lua` | [2.4.7.1](docs/api/IconBrowser/version-2.4.7.1-docs.md) |
| `LibKa0s-Perf-1.0` | A repeatable A/B performance capture for one host: the probe, the guided run, the record, and the clickable step panel. | `Perf.lua`, `PerfSampler.lua`, `PerfCommands.lua`, `PerfPanel.lua` | [19.1.1.16](docs/api/Perf/version-19.1.1.16-docs.md) |
| `LibKa0s-Sim-1.0` | The in-client simulator's shell. `Sim:NewSeam(compat, opts)` wraps a host's own Compat table in place, once: every non-pure function answers from the simulator's providers while a bound session is active, a guarded member never reaches the client while active, and an idle call costs one field test. The seam carries `SetProvider`, `Live`, `Keys` and `Unwrapped`, and `Sim:Cover(seam, tbl, opts)` wraps a second host table in place under the same seam (one flag, one `Live`, the providers and guards by key), for a library instance's reads. `Sim:New(d)` binds one session to a seam: `Start` (the scenarios read at call time; unknown scenario, already running, the host's refusal read live, stood down; the host's own start fields passed through to `prepare`), a two-phase `Stop` (guarded steps while the seam still answers, then cleanup with it off), `Fire`, `After`, `DeliverForCleanup`, listeners and `Status`; a successful `Start` shows the step panel. `Sim.Sample(client)` and `Sim.SampleCrowd(client, n, seed)` answer the collection's one source of named sample people, the five protagonists and a seeded crowd of up to 64 beyond them. `SimTimeline.lua` plays the scenario's steps behind the host's `gate`: `Step`, `Run` (a per-step delay), `Pause`, `Resume` and `Restart`, and `RunVerb(line)` gives every host one typed grammar (`start`, the controls, `status`, `panel`, then the host's own verbs; no `help` verb). `SimPanel.lua` draws the docked step panel (Start, one row per step, Stop, each beside its typed command; a click runs the same verb, a row ahead plays every step up to it), the scenario picker and the run controls, placed beside the host's window with a session-only dragged point, and pinned (no close mark, no Escape) for the instance with `panel.close = false` or only while a session runs with `"session"`; `PanelRows()` answers the composed rows. The library never touches SavedVariables and carries no behavior flags. | `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua`, `SimPanelRender.lua` | [9.3.14.9](docs/api/Sim/version-9.3.14.9-docs.md) |

Every major except Core depends on LibStub and `LibKa0s-Core-1.0`, and on no addon framework. Each
one returns before `NewLibrary` if Core is missing or below the minor it needs. So a consumer that
copied a new `Perf.lua` over an old `Core.lua` gets no probe at all, rather than a half-updated one.

One Options asymmetry is worth knowing before you plan a page around it: **`RenderGrid` does not
lay out.** `RenderRows` ends with `scroll:DoLayout()`; `RenderGrid` does not, because hosts render
several grids into one page and lay out once. Call `container:DoLayout()` after your last render.

### Finding the document for the copy you are running

Ask the game, not the changelog. Each major publishes `lib.MODULES`, which names the live minor of
every file in that major. Join those numbers in load order and you have the filename:

```lua
/dump LibStub("LibKa0s-Options-1.0").MODULES
--> { Options = 7, OptionsWidgets = 7, OptionsScroll = 3 }
--> docs/api/Options/version-7.7.3-docs.md
```

[`docs/api/README.md`](docs/api/README.md) indexes every shipped version of every major, the release
that carried it, and the minors that were never shipped at all.

### Two contracts, two different rules

The API (`lib:New`, descriptor fields, instance members) is **additive-only forever**. A later minor
may add a field but never removes or repurposes one, so a host written against minor 1 keeps working,
unmodified, against any later minor.

The record schema is the Perf capture persisted to SavedVariables, and it plays by the opposite
rule. Schema 2 was a clean break from schema 1, with no migration. That is exactly why it has its own
document, [`docs/record-schema.md`](docs/record-schema.md).

## The `L` trap

Every module that takes an `L` override resolves it with `rawget`: the host's table first, then the
module's own `STRINGS`. That choice is deliberate. `rawget` makes the override safe against a locale
table with a metatable fallback, and every Ka0s addon has one of those, because the standard mandates
it (anti-patterns #2, "AceLocale strict mode — use metatable fallback"):

```lua
local L = setmetatable({}, { __index = function(_, k) return k end })   -- locales/enUS.lua
```

On such a table, `L["STEP_START"]` answers `"STEP_START"`. Before `DebugLog` minor 3 / `Slash` minor 3
/ `Perf` minor 4, the resolver used a plain index. It took that synthesized string at face value and
never reached this library's own strings. Hosts rendered raw keys (`STEP_START`,
`PANEL_TITLE_SUFFIX`, `LIST_HEADER`) in place of English, for every key at once, and nothing showed
it outside the game. KickCD shipped a perf panel titled `Ka0s KickCDPANEL_TITLE_SUFFIX` this way.

`rawget` asks the question the resolver should have asked all along: *did the host actually put a value here?* A
genuine entry still overrides, and a fallback-only table falls through as it should. **You no longer
have to strip your locale table before passing it.** The guidance below is still the clearer habit,
though, and it keeps a host working against an older vendored copy:

- If you translate nothing, omit `L`. That is the common case, and it is what AbsorbTracker does for
  every module.
- If you translate something, build a plain table of just those keys:

  ```lua
  L = { LIST_HEADER = ("|cff33ff99%s|r"):format(NS.L["Available settings"]) },
  ```

  The values may come from the locale table. The table you pass must not be it.
- You **SHOULD NOT** pass `NS.L`, an AceLocale table, or anything else whose `__index` synthesizes a
  value for an unknown key. From the minors above it is safe. Still, a host that does it gets no
  override at all for the keys it *did* translate through the fallback, and it breaks outright
  against any older vendored copy that still has the plain-index resolver.

A host suite can pin this cheaply: assert that a rendered label does not match `^[A-Z][A-Z0-9_]+$`.
A resolved string is prose. An unresolved one is the key, and no English label is SCREAMING_SNAKE_CASE.

## Development

Run the green gate from the repo root before every commit:

```bash
lua tests/run.lua
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
python3 -m pytest -q tools/seeds
```

The third line runs the seed tools' own cases ([docs/validate-seeds.md](docs/validate-seeds.md));
without pytest, `python3 -m unittest discover -s tools/seeds` runs the same ones.

The first two must be 0/0 before a release. `lua tests/run.lua` reports
`N passed, 0 failed, S skipped, N total`, and the lint reports `0 warnings / 0 errors`. A skipped
case is a case that did not run. It never counts as a pass, and the suite prints the reason beside it.

Outside the gate, `lua tests/perf.lua` runs the library's offline perf scenarios: the creature
index builds (`LibKa0s-ForeverDB-1.0`'s `PrepareIndexes` and `PrepareIndexesStep`) over a large
invented database generated in code (`tests/fixture_fdb_large.lua`, 185,000 drop pairs), and
`LibKa0s-Verdict-1.0`'s gear judge through the Pawn adapter over 50 invented drops. It prints
one row a scenario and exits 1 when a build's rows or bytes pass their pinned figures, or when a
stepped build's largest step runs past twice the 5 ms step budget. The kit's runner records it as
the `perf` suite ([docs/automated-tests/README.md](docs/automated-tests/README.md)).

`docs/test-cases.md` is the generated inventory of what the suite covers, and it is the authoritative
case count. Regenerate it in the same change that adds or removes a test:

```bash
lua tests/run.lua --list > docs/test-cases.md
```

`--list` builds every suite and prints the case names without running them, which also makes it the
quickest way to check that a new suite file is actually wired into the suite list. The renderer in
`testkit/framework.lua` writes CRLF itself, matching the `.gitattributes` convention for `docs/`. You
don't need a `| sed 's/$/\r/'` on the end. A regeneration command with a pipeline in it is one that
somebody eventually runs without the pipeline.

### The shared test kit

`testkit/` holds the registry, the assertions, the source loader and the universal half of the
WoW-API mock. The whole collection shares it, and each addon vendors it as `tests/_kit/`. It is not a
LibStub major and it never ships, but it does carry a plain revision integer, `Kit.VERSION` (exposed
to suites as `KIT_VERSION`), so a consumer can say which copy it holds; v1.147.0 carries revision
82. Its full surface is in
[`docs/api/testkit/`](docs/api/testkit/), indexed alongside the majors, and
[`testkit/README.md`](./testkit/README.md) covers what it is and the vendoring discipline.

This repo consumes its own kit through `tests/_kit/` instead of reaching into `testkit/` directly.
That puts LibKa0s on the same terms as every addon: a kit change that would break a consumer breaks
this repo first. `tests/test_kitsync.lua` enforces the byte-identity, so nobody has to trust a
remembered `diff -r`. It checks every file, README included, with no line-ending normalization.

### Versioning

There are two version numbers, and they are not the same thing. The repo carries a semver tag for
humans. Separately, each **file** in `LibKa0s/` carries a LibStub **minor** integer, bumped on every
released change to that file. LibStub compares that minor when it picks a winner between two
vendored copies, so a released change that skips its bump never reaches a host that already carries
the old copy.

Each major publishes its own `lib.MODULES`, naming the live minor of every file *in that major*.
There is no single combined table, because the majors are independent and a host may hold a
different vendored copy of each. A table looks like `Item = { Item = 3 }`, or for a major with several
files `Perf = { Perf = 15, PerfSampler = 1, PerfCommands = 1, PerfPanel = 7 }`. Those numbers move every release, so read them from the top of
each file, or from the newest version block in [CHANGELOG.md](CHANGELOG.md), not from here. Grouping
by major is what lets you answer "which panel is attached to which probe?" from inside the game, once
several addons each ship their own vendored copy. `tests/test_versioning.lua` checks that `MODULES`
and the version block in `CHANGELOG.md` agree, so a bump cannot land without its changelog entry, and
an entry cannot land without its bump.

Those same numbers name the API document for the copy in front of you:
`{ Options = 8, OptionsWidgets = 7, OptionsScroll = 3 }` is
[`docs/api/Options/version-8.7.3-docs.md`](docs/api/Options/version-8.7.3-docs.md). A minor bump is
not released until its API document exists; see [`docs/api/README.md`](docs/api/README.md).

[docs/releasing.md](docs/releasing.md) has the full release order: bump, changelog, regenerate, tag,
then **re-vendor every consumer**. That last step is the one that gets forgotten. It has been
forgotten once already, with both repos' suites green the whole time.

Re-vendoring is **whole-folder**, never file by file, with three carve-outs: `media/icons/` and
`media/sounds/` ship only the icons and voice packs the consumer declares, and the WoW Forever data
files `LibKa0sForever.xml` lists ship only under `LibKa0s forever: yes.` (see *Installing* above). Every major except Core, Tooltip and TooltipBlock (Env, Compat, Role, Lifecycle, Stepper,
Bus, Schema, Pool, Item, ForeverDB, Verdict, Glow, Toast, Feed, Callout, Charts, Media, Skin, Widgets, DebugLog, Slash, Launcher, Options, IconBrowser, Perf and Sim) resolves
`LibKa0s-Core-1.0` before it calls `NewLibrary`, and returns outright if Core is missing or below the
minor it needs. A consumer that copied a new `Perf.lua` over an old `Core.lua` gets no probe at all,
not a half-updated one, and the host's setup stub then says "perf is not installed". That is the
honest answer. AbsorbTracker's `core/DebugLogSetup.lua` and `settings/OptionsSetup.lua` report the
same way for their modules.

## Repo layout

```
LibKa0s/            -- the only folder that ships; vendor this into <Addon>/libs/LibKa0s/
  LibKa0s.xml        -- lib load list, referenced from the host addon's TOC lib block; Core first
  LibKa0sForever.xml -- the WoW Forever data's load list (ForeverDB and Recipes, six files), listed in
                        the TOC directly after LibKa0s.xml only by a `LibKa0s forever: yes.` addon
                        and pruned from every other (LibKa0s#153)
  Core.lua           -- LibKa0s-Core-1.0, MINOR at the top of the file
  CorePixel.lua      -- pixel edges, shared by Widgets and the Skin major, and the public PixelSize, same module,
                        PIXEL_MINOR of its own
  CoreIcon.lua       -- the icon crop (ICON_CROP 0.08, IsIconArt, CropIcon, SetIcon, IconFloor), same module,
                        ICON_MINOR of its own
  Tooltip.lua        -- LibKa0s-Tooltip-1.0, MINOR at the top of the file; needs nothing but LibStub
  TooltipBlock.lua   -- LibKa0s-TooltipBlock-1.0, MINOR at the top of the file; needs nothing but LibStub
  TooltipBlockRoles.lua -- several rules per tooltip, the heading band and the line-role table, same
                        module, ROLES_MINOR of its own
  Env.lua            -- LibKa0s-Env-1.0, MINOR at the top of the file; needs Core
  Compat.lua         -- LibKa0s-Compat-1.0, MINOR at the top of the file; needs Core
  Role.lua           -- LibKa0s-Role-1.0, MINOR at the top of the file; needs Core (Compat at call time)
  Lifecycle.lua      -- LibKa0s-Lifecycle-1.0, MINOR at the top of the file; needs Core
  Stepper.lua        -- LibKa0s-Stepper-1.0, MINOR at the top of the file; needs Core
  StepperIndex.lua   -- Stepper.Index, same module, INDEX_MINOR of its own
  Bus.lua            -- LibKa0s-Bus-1.0, MINOR at the top of the file; needs Core
  Schema.lua         -- LibKa0s-Schema-1.0, MINOR at the top of the file; needs Core
  Pool.lua           -- LibKa0s-Pool-1.0, MINOR at the top of the file; needs Core
  Item.lua           -- LibKa0s-Item-1.0, MINOR at the top of the file; needs Core
  ForeverDB.lua      -- LibKa0s-ForeverDB-1.0, MINOR at the top of the file; needs Core (Compat
                        and the ForeverDB addon at call time)
  ForeverDBCreatures.lua -- the creature lookups, same module, CREATURES_MINOR of its own; needs
                        ForeverDB.lua minor 7's private readers and StepperIndex.lua (minor 5)
  ForeverDBLoad.lua  -- the load scheduler, same module, LOAD_MINOR of its own; needs
                        ForeverDB.lua minor 8's private readers (Stepper at call time)
  ForeverDBSpots.lua -- WorldToMap and Spots, same module, SPOTS_MINOR of its own; needs
                        ForeverDB.lua minor 7's private readers
  ForeverDBStore.lua -- UseIndexStore, same module, STORE_MINOR of its own; needs ForeverDB.lua
                        minor 12's private hook (read by ForeverDBCreatures.lua at call time)
  ForeverDBSources.lua -- DescribeSources and the source rules, same module, SOURCES_MINOR of its
                        own; needs ForeverDB.lua minor 7's private readers
  Recipes.lua        -- LibKa0s-Recipes-1.0, MINOR at the top of the file; needs Core and
                        StepperIndex.lua (minor 5)
  RecipesForever.lua -- the WoW Forever recipe table, same module, DATA_MINOR of its own; GENERATED
                        by tools/seeds/recipes.py (Compat at load)
  GatherNodes.lua    -- the gathering nodes, same module, GATHER_MINOR of its own (Compat at load)
                        -- these six load from LibKa0sForever.xml, not LibKa0s.xml (v1.138.0)
  Verdict.lua        -- LibKa0s-Verdict-1.0, MINOR at the top of the file; needs Core (Compat, Item
                        and Role at call time, each optional)
  VerdictConstants.lua -- the item, slot and quality numbers, same module, CONSTANTS_MINOR of its own
  VerdictClassData.lua -- the class lists, one per client, same module, CLASSDATA_MINOR of its own
  VerdictTierTokens.lua -- tier tokens judged as gear, same module, TIERTOKENS_MINOR of its own
  VerdictEvaluate.lua -- the kernel and the off-spec pass, same module, EVALUATE_MINOR of its own
  VerdictReads.lua   -- the client reads an instance makes, same module, READS_MINOR of its own
  VerdictCollect.lua -- the category and the collection verdict, same module, COLLECT_MINOR of its own
  VerdictFacts.lua   -- an item link's facts, cached per instance, same module, FACTS_MINOR of its own
  VerdictScore.lua   -- the scorers and the Pawn adapter, same module, SCORE_MINOR of its own
  VerdictGear.lua    -- the gear snapshot, the candidate and the judge, same module, GEAR_MINOR of its own
  VerdictSettings.lua -- the Comparison settings section, same module, SETTINGS_MINOR of its own
  Glow.lua           -- LibKa0s-Glow-1.0, MINOR at the top of the file; needs Core (LibCustomGlow-1.0
                        is the host's, resolved at call time)
  Toast.lua          -- LibKa0s-Toast-1.0, MINOR at the top of the file; needs Core
  Feed.lua           -- LibKa0s-Feed-1.0, MINOR at the top of the file; needs Core (Skin, Widgets
                        and LibSharedMedia-3.0 at call time, each optional)
  FeedModel.lua      -- the feed's pure model (layout, motion, merge), same module, MODEL_MINOR of its own
  FeedRow.lua        -- the feed's rows and their paint, same module, ROW_MINOR of its own
  FeedRowFit.lua     -- a feed row's parts fitted to their lines, same module, FIT_MINOR of its own
  FeedInput.lua      -- the feed's pointer, drag handle and strip, same module, INPUT_MINOR of its own
  FeedPreview.lua    -- PreviewRow, one feed row outside any feed, same module, PREVIEW_MINOR of its own
  Callout.lua        -- LibKa0s-Callout-1.0, MINOR at the top of the file; needs Core (Media, Skin,
                        Widgets and LibSharedMedia-3.0 at call time, each optional)
  CalloutRoute.lua   -- the call-out's write route and setting verbs, same module, ROUTE_MINOR of its own
  CalloutSound.lua   -- the call-out's voice and text to speech, same module, SOUND_MINOR of its own
  CalloutSettings.lua -- the call-out's settings section, same module, SETTINGS_MINOR of its own
  WaypointArrow.lua  -- LibKa0s-WaypointArrow-1.0, MINOR at the top of the file; needs Core (Skin,
                        Widgets and LibSharedMedia-3.0 at call time, each optional); its art is
                        media/waypoint/
  WaypointArrowSettings.lua -- the arrow's settings rows, same module, SETTINGS_MINOR of its own
  WaypointArrowProvider.lua -- who shows a waypoint (TomTom, the arrow or chat), same module,
                        PROVIDER_MINOR of its own
  Charts.lua         -- LibKa0s-Charts-1.0, MINOR at the top of the file; needs Core
  ChartsRender.lua   -- the same module's widgets and renderers, RENDER_MINOR of its own
  ChartsHeatmap.lua  -- the heatmap, same module, HEATMAP_MINOR of its own
  Media.lua          -- LibKa0s-Media-1.0, MINOR at the top of the file; needs Core
  MediaIcons.lua     -- the generated icon catalog, same module, ICONS_MINOR of its own;
                        written by tools/artwork/icon_cleaner.py, never by hand
  media/             -- THE ONLY NON-CODE PAYLOAD: icons/ (224 Open Iconic TGAs, MIT, flat, and
                        the library's own dash.tga, MIT, credited in CREDITS.txt;
                        phosphor/ 1,434 Phosphor Fill, MIT; game-icons/ 4,178 Game-icons.net,
                        CC BY 3.0, with AUTHORS.txt), textures/ (15 generated statusbar bars and
                        the Glass skin's generated border and fill), fonts/ (35 faces, recorded
                        face by face in fonts/FONTS.md), sounds/callout/ (the Callout's eight
                        voice packs, 43 Ogg Vorbis lines each) and waypoint/ (the waypoint arrow's
                        eight generated TGAs); each icon set and each voice
                        pack carries its license beside it
  Skin.lua           -- LibKa0s-Skin-1.0, MINOR at the top of the file; needs Core
  SkinOwnerTokens.lua -- an owner's own tokens and the slot remap, same module, TOKENS_MINOR of its own
  SkinDefs.lua       -- the token schema and Ka0s Default, same module, DEFS_MINOR of its own
  SkinDefsOthers.lua -- the eight other skins and each face's sizes, same module, OTHERS_MINOR of its own
  SkinPaint.lua      -- the paint primitives' helpers, Shell, Panel, Inset, PAINT_MINOR
  SkinPaintExtras.lua -- the window extras, the faders, text and getters, same module, EXTRAS_MINOR
  SkinPaintTitle.lua -- a header title bounded against its bar's controls, same module, TITLE_MINOR of its own
  SkinPaintHud.lua   -- the HUD's shared looks, BarGloss and HudFont, same module, HUD_MINOR of its own
  SkinAceConfirm.lua -- AceConfigDialog's confirmation box on a Ka0s profile page, same module, CONFIRM_MINOR
  SkinPaintControls.lua -- the control primitives, same module, CONTROLS_MINOR of its own
  SkinPaintNav.lua   -- the tab, nav item, drawer and list row primitives, same module, PAINTNAV_MINOR of its own
  SkinEUI.lua        -- the EllesmereUI provider, same module, EUI_MINOR of its own
  SkinAce.lua        -- the AceGUI rows, same module, ACE_MINOR of its own
  Widgets.lua        -- LibKa0s-Widgets-1.0, MINOR at the top of the file; needs Core
  WidgetsDropdown.lua -- the dropdown and its shared, cascading menu, same module, DROPDOWN_MINOR of its own
  WidgetsReorder.lua -- ReorderList and the row box, same module, REORDER_MINOR of its own
  WidgetsDragHandle.lua -- the unlocked drag handle, same module, DRAG_MINOR of its own
  WidgetsDragHandleTip.lua -- the drag handle's tooltip half, same module, DRAGTIP_MINOR of its own
  WidgetsLineChart.lua -- the line chart, same module, CHART_MINOR of its own
  WidgetsAutocomplete.lua -- the autocomplete list, same module, AUTOCOMPLETE_MINOR of its own
  WidgetsCopyWindow.lua -- the copy window, same module, COPY_MINOR of its own
  WidgetsHeader.lua  -- the window header's marks (extras, settings, close), same module, HEADER_MINOR of its own
  WidgetsBar.lua     -- the data bar (fill, bonus, segments, markers, text, timer) and its pool helpers, same module, BAR_MINOR of its own
  WidgetsDragPlace.lua -- the drag handle's opt-in placement (unlock anchor, anchor dock, free drop, snap), same module, PLACE_MINOR of its own
  WidgetsFramePick.lua -- the frame picker (pick a named frame on screen, resolve it by name, the nine anchor points), same module, FRAMEPICK_MINOR of its own
  WidgetsFade.lua    -- the fade (windows and HUD displays fade in on show and out on hide, per-owner config, the logical shown state), same module, FADE_MINOR of its own
  WidgetsSearchBox.lua -- the flat search box and its clear mark, same module, SEARCH_MINOR of its own
  WidgetsLoading.lua -- the loading state of a pane or a list, same module, LOADING_MINOR of its own
  WidgetsVirtualList.lua -- the virtual list (a fixed pool of rows sized to the viewport, bound on scroll), same module, VLIST_MINOR of its own
  WidgetsReorderPool.lua -- the pooled reorder list (rows made once, bound on every repaint, ReorderList's drag), same module, POOL_MINOR of its own
  WidgetsVirtualBand.lua -- the virtual band (a host's own scroll frame, entries of several kinds and heights, the band painted from a pool a kind), same module, BAND_MINOR of its own
  WidgetsMarker.lua -- the test or simulation line under a window's title bar, same module, MARKER_MINOR of its own
  WidgetsToolScale.lua -- one scale for the windows the library draws for an addon, same module, TOOL_SCALE_MINOR of its own
  WidgetsSaveBox.lua -- the save box and the state machine and look the settings pages share, same module, SAVE_MINOR of its own
  Export.lua         -- LibKa0s-Export-1.0, MINOR at the top of the file; the serializer, needs no client
  ExportChat.lua     -- the chat send (ChatSend) and the modal's chat rows, same module, CHAT_MINOR of its own
  ExportWindow.lua   -- the export modal handle, same module, WINDOW_MINOR of its own
  DebugLog.lua       -- LibKa0s-DebugLog-1.0, MINOR at the top of the file; needs Core
  DebugLogDiagnostics.lua -- the diagnostics report, same module, DIAG_MINOR of its own
  DebugLogGates.lua  -- the change gates and the at-enable queue, same module, GATES_MINOR
  DebugLogWindow.lua -- the console window and its skin owner, same module, WINDOW_MINOR of its own
  DebugLogTiming.lua -- the open timer and the long-frame watch, same module, TIMING_MINOR of its own
  Slash.lua          -- LibKa0s-Slash-1.0, MINOR at the top of the file; needs Core
  SlashParse.lua     -- the value parser behind `set`, same module, PARSE_MINOR of its own
  Launcher.lua       -- LibKa0s-Launcher-1.0, MINOR at the top of the file; needs Core
  Options.lua        -- LibKa0s-Options-1.0, MINOR at the top of the file; needs Core
  OptionsRegistry.lua -- the page registry, the category and its combat park, REGISTRY_MINOR
  OptionsWidgets.lua -- the makers, same module, WIDGETS_MINOR of its own
  OptionsFlow.lua    -- the two-column flow engine, same module, FLOW_MINOR of its own
  OptionsIds.lua     -- id resolution and the id input, same module, IDS_MINOR
  OptionsIdSuggest.lua -- the id input's suggestions and dropdown, same module, SUGGEST_MINOR
  OptionsIdList.lua  -- the editable id list, same module, IDLIST_MINOR of its own
  OptionsTabs.lua    -- the page's chrome: the tab strip and the banner (up to four acts beside its picker), TABS_MINOR
  OptionsHeader.lua  -- the header block and the sub-strip, same module, HEADER_MINOR of its own
  OptionsTabbed.lua  -- the tabbed page, O.RenderTabbedSchema, same module, TABBED_MINOR of its own
  OptionsCombat.lua  -- the combat lock's event frame, dispatcher and cover, COMBAT_MINOR
  OptionsCompose.lua -- the schema composers, same module, COMPOSE_MINOR of its own
  OptionsComposeMaster.lua -- the Master controls composer, same module, MASTER_MINOR of its own
  OptionsScroll.lua  -- the always-shown scrollbar patch and the chrome's skin helpers, SCROLL_MINOR of its own
  OptionsNav.lua     -- the nav rail a page may lead with and the side tabs, same module, NAV_MINOR of its own
  OptionsDrawer.lua  -- the drawer: a header bar over a box of rows, same module, DRAWER_MINOR
  OptionsKeybinds.lua -- the Keybindings tab and its binding model, same module, KEYBINDS_MINOR
  OptionsAppearance.lua -- the Skin tab: skin source, skin, font and texture, copy to every addon, APPEARANCE_MINOR
  OptionsSkinPicker.lua -- the first-run skin picker, same module, PICKER_MINOR of its own
  OptionsSkinPickerQueue.lua -- the picker's queue every addon's picker shares, same module, QUEUE_MINOR
  OptionsSkinPickerRows.lua -- the picker's media, outline and scope rows, same module, ROWS_MINOR
  OptionsSwitch.lua  -- the switched sections (shownWhen, its any and all forms, nested), same module, SWITCH_MINOR
  OptionsMedia.lua   -- the Ka0sMedia_* preview pickers for fonts, bars, borders, backgrounds and sounds, MEDIA_MINOR
  OptionsIconChooser.lua -- O.IconChooser, the icon chooser row, same module, CHOOSER_MINOR
  OptionsDefaultLine.lua -- "Default: <value>." in a composed row's tooltip, same module, DEFAULT_LINE_MINOR
  OptionsWindowTab.lua -- the Window tab's rows (fade, tool window scale), same module, WINDOW_TAB_MINOR
  OptionsSaveBox.lua -- the save box on AceGUI's EditBox: every text row, and O.SaveBox, same module, SAVEBOX_MINOR
  IconBrowserSources.lua -- LibKa0s-IconBrowser-1.0, MINOR at the top of the file; needs Core and Media
  IconBrowserWindow.lua -- the browser's window, same module, WINDOW_MINOR of its own
  IconBrowser.lua    -- the browser, IB:New(spec), same module, BROWSER_MINOR of its own
  IconBrowserLease.lua -- IB.Lease, IB.Resolve, IB.FALLBACK_ICON, same module, LEASE_MINOR of its own
  Perf.lua           -- LibKa0s-Perf-1.0, MINOR at the top of the file; needs Core
  PerfSampler.lua    -- the capture: brackets, combat-gated windows, the FPS sampler, same module, SAMPLER_MINOR of its own
  PerfCommands.lua   -- the perf command surface a host wires in, same module, COMMANDS_MINOR of its own
  PerfPanel.lua      -- the clickable step panel, part of the same module, PANEL_MINOR of its own
  Sim.lua            -- LibKa0s-Sim-1.0, MINOR at the top of the file; needs Core
  SimTimeline.lua    -- the gated step machine and RunVerb, same module, TIMELINE_MINOR of its own
  SimPanel.lua       -- the docked step panel, picker and controls, same module, SIM_PANEL_MINOR of its own;
                        also needs Widgets (the picker's W.Dropdown)
  SimPanelRender.lua -- the panel's private renderer, same module, RENDER_MINOR of its own
  LICENSE            -- ships INSIDE the payload, so every vendored copy carries the MIT notice
tools/gen-api-members.lua -- writes docs/api/<Major>/members-<version-key>.json from the LIVE
                        surface, loaded through the same mock the suites use. Generated, never
                        hand-edited; tests/test_versioning.lua regenerates and compares on every run
tools/client_globals_data.lua -- writes the kit's generated client name sets,
                        testkit/client_globals_live.lua and client_globals_forever.lua, from
                        Ketho/BlizzardInterfaceResources' GlobalAPI.lua and FrameXML.lua, as frozen
                        in a seed bundle; `tools/seeds/libseeds.py apply` drives it. Pure Lua 5.1.
                        Not shipped
tools/seeds/libseeds.py -- the seed contract's tool (docs/validate-seeds.md): checks the source
                        branch for a newer commit, freezes it into a bundle under docs/seed-research/,
                        derives candidates and flags, records rulings in
                        tools/seeds/{retail,forever}_rulings.json, and regenerates the kit's name
                        sets. Python 3 stdlib only, its tests in tools/seeds/test_libseeds.py. Not shipped
tools/seeds/classseeds.py -- the class lists' seed tool (docs/validate-seeds.md, flavors
                        retail-classes and forever-classes): re-checks LibKa0s/VerdictClassData.lua
                        against a pinned wago.tools build, records rulings in
                        tools/seeds/{retail,forever}-classes_rulings.json, and writes a ruled WEAPONS
                        edit. Python 3 stdlib only, its tests in tools/seeds/test_classseeds.py. Not shipped
tools/prune-icons.lua -- after the cp -r re-vendor, deletes every icon under <Addon>/libs/LibKa0s/
                        media/icons/ that the addon's `LibKa0s icons:` line does not declare, and
                        every voice pack under media/sounds/ its `LibKa0s sounds:` line does not
                        (no line: none), and LibKa0sForever.xml with every file it lists unless
                        its `LibKa0s forever:` line says yes (no line: no), with the kit's own
                        parser (testkit/vendor_sync.lua); it resolves all three lines before it
                        removes anything, and only reports the TOC. Pure Lua 5.1
tools/glyph_safe_set.py -- regenerates the kit's display-glyph safe set (testkit/glyphs.lua, kit
                        revision 45) from the cmap of every face in LibKa0s/media/fonts; `--check`
                        reports a stale block. Needs fontTools; tests/test_glyph_guard.lua is red
                        while the block's face list disagrees with the folder. Not shipped
tools/skin_gallery.py -- crops in-game screenshots of one addon window, one per skin, to the window,
                        and builds seven showcases of every skin (a grid and six overlapping
                        layouts) in PNG and JPEG, into media/screenshots/skins/; reads the skins,
                        their order and swatches from SkinDefs.lua. Not shipped (docs/skins/README.md)
tools/consumers_table.py -- compares the Consumers table of docs/releasing.md with what each roster
                        addon's own Lua looks up, and rewrites it with `--write`. Not shipped
tools/artwork/       -- icon_cleaner.py rebuilds media/icons/ and MediaIcons.lua from Open Iconic,
                        Phosphor and Game-icons (pinned commits, its own venv); bar_textures.py
                        and glass_textures.py synthesize media/textures/ from named constants,
                        waypoint_arrow.py media/waypoint/ from the arrow mockup's geometry,
                        and dash_icon.py media/icons/dash.tga, the library's own mark;
                        fonts.py fetches the skin faces at pinned commits or archive hashes,
                        copies the rest from the owner's WoW install by hash, and cuts static
                        weights from the variable ones. Each IS the provenance record for its
                        art -- upstream repos, commits, licenses and authors, or every value
                        that decides a pixel. Not shipped, not a build step: the art is committed and the tools
                        regenerate it
testkit/             -- the shared headless harness, vendored into each addon as tests/_kit/
                        (never shipped: it lives under tests/, which every .pkgmeta already excludes)
                        Kit.VERSION at the top of framework.lua names the revision
tests/               -- this repo's own test harness, consuming testkit/ through tests/_kit/
media/screenshots/skins/ -- in-game skin screenshots, one vN/ folder per set (never shipped)
docs/                -- development docs (not shipped)
  api/               -- THE API REFERENCE, and the source of truth for every public contract
                        <Major>/version-<minors>-docs.md, one per shipped version, never edited
                        after that version stops being current; api/README.md indexes them all.
                        Beside each, <Major>/members-<minors>.json -- the same version's public
                        surface as DATA, which is what a degradation stub is checked against.
                        api/CONSUMERS.md is the consumer census: which hosts call each public
                        export, stamped with the release it measured
  skins/             -- the skin mockups and how a set of in-game screenshots is made
  seed-research/     -- one frozen bundle per seed run, <date>-<flavor>/: the pinned sources, the
                        candidates, the rulings and the analysis (validate-seeds.md)
  releasing.md       -- the two version numbers, the release order, the re-vendor rule
  validate-seeds.md  -- the seed contract: re-validating the kit's client name sets against their source
  record-schema.md   -- the capture record, field by field
  adoption-prompt.md -- the per-addon adoption prompt
  fast-gate-adoption-prompt.md -- the drop-in brief for adopting the fast test gate in a consumer
  adoption-report.md -- the reusable adoption-fidelity report, run per date into adoption/
  adoption/          -- frozen dated adoption reports, one folder per run
  test-cases.md      -- generated case inventory
  automated-tests/   -- the out-of-game test record: README.md (the local how-to), RESULTS.md
                        (one row per run, overwritten in place — its git history is the trend
                        line) and one frozen <YYYYMMDD-HHMMSS>/ bundle per run, never edited
                        after it is written and never pruned
  audits/            -- frozen dated standards-audit bundles
  reviews/           -- frozen dated review bundles
  superpowers/       -- the extraction plans and design specs, kept as the record of why
LICENSE              -- also copied into LibKa0s/ above, so the payload carries it
README.md
CLAUDE.md            -- which standards sections bind a LIBRARY repo, and the compliance directive
DEPENDENCIES.md      -- the toolchain: lua5.1 (setfenv), luacheck, lizard, and how to install them
CHANGELOG.md         -- required at a library root, unlike an addon root: tests/test_versioning.lua
                        asserts it accounts for the version every file is at
.luacheckrc
```

## Credits

The icon art in `LibKa0s/media/icons/` comes from three sets, each license shipped beside its art:

- **[Open Iconic](https://github.com/iconic/open-iconic)** by Waybury, MIT
  (`media/icons/LICENSE-open-iconic.txt`).
- **[Phosphor Icons](https://github.com/phosphor-icons/core)**, the Fill weight, MIT
  (`media/icons/phosphor/LICENSE-phosphor.txt`).
- **[Game-icons.net](https://game-icons.net)**, CC BY 3.0 (`media/icons/game-icons/LICENSE-game-icons.txt`).
  Icons made by Lorc, Delapouite, Skoll, Caro Asercion, Viscious Speed, Sbed, Aussiesim,
  DarkZaitzev, Cathelineau, Quoting, Faithtoken, Lord Berandas, PriorBlue, Willdabeast, Carl Olsen,
  Felbrigg, Lucas, SeregaCthtuf, Guard13007, John Redman, Kier Heyl, Pierre Leducq, Rihlsul, Andy
  Meneely, GeneralAce135, HeavenlyDog, Zajkonur, Zeromancer, Catsu, Irongamer, John Colburn, Pepijn
  Poolman, Sparker, SpencerDub and Starseeker. Every mark's author is listed in
  `media/icons/game-icons/AUTHORS.txt`. Changed from the originals: rasterized to 64×64 TGA,
  background removed, recolored white, some names suffixed or respelled.

The fonts in `LibKa0s/media/fonts/` are recorded in `media/fonts/FONTS.md`.

The waypoint arrow's art in `LibKa0s/media/waypoint/` is generated, pixel by pixel, by
`tools/artwork/waypoint_arrow.py` from the geometry of the owner's mockup; nothing is traced or sampled,
and it is MIT with the rest of the library.

The voice packs in `LibKa0s/media/sounds/callout/` were synthesized: seven with
[Piper](https://github.com/OHF-Voice/piper1-gpl) from the
[piper-voices](https://huggingface.co/rhasspy/piper-voices) models (MIT), and one with
[Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). No person recorded these
lines. Each pack's `CREDITS.md` records the model, its hash, the generation settings and the
changes, and its license texts ship beside it (or, for a public-domain source, the
`LICENSE-PUBLIC-DOMAIN.txt` status note that stands in for one):

- **`male-arena-john`**, the default voice: the `male-john` takes below, processed into an
  arena-announcer sound (pitch, EQ, compression, saturation and a synthetic hall reverb), own work
  on a public-domain source (`LICENSE-PUBLIC-DOMAIN.txt`).

- **`female-kathleen`**, Piper `en_US-kathleen-medium`. Dataset: the kathleen voice dataset of the
  Nabu Casa Voice Datasets ([OHF-Voice/voice-datasets](https://github.com/OHF-Voice/voice-datasets)),
  CC0 1.0. Base model: Piper's `en_US-hifi_tts_92-medium`, trained on reader 92 (Cori Samuel, a
  LibriVox volunteer) of the Hi-Fi Multi-Speaker English TTS Dataset by NVIDIA Corporation
  ([openslr.org/109](https://www.openslr.org/109/)), CC BY 4.0; Bakhturina, Lavrukhin, Ginsburg and
  Zhang, "Hi-Fi Multi-Speaker English TTS Dataset", Interspeech 2021. Changed: the base model was
  fine-tuned on another speaker, and the clips are that model's output, trimmed and normalized
  (`LICENSE-CC0-1.0.txt`, `LICENSE-CC-BY-4.0.txt`).
- **`female-kristin`**, Piper `en_US-kristin-medium`, and **`female-cori`**, Piper
  `en_GB-cori-high`. Dataset: LibriVox recordings ([librivox.org](https://librivox.org)), public
  domain in the US, assembled by Bryce Beattie ([brycebeattie.com/files/tts](https://brycebeattie.com/files/tts/)),
  who states each voice's license as public domain (`LICENSE-PUBLIC-DOMAIN.txt`).
- **`female-bella`**, Kokoro-82M v1.0 voice `af_bella` by hexgrad, on the StyleTTS 2 architecture
  (MIT), run through kokoro-onnx (MIT); the weights' license text ships in the pack (its terms are in
  `DEPENDENCIES.md`). Its
  training data credited as CC BY: the SIWIS French Speech Synthesis Database by Junichi Yamagishi,
  Pierre-Edouard Honnet, Philip Garner and Alexandros Lazaridis, published by the University of
  Edinburgh ([doi.org/10.7488/ds/1705](https://doi.org/10.7488/ds/1705)), CC BY 4.0
  (`LICENSE-CC-BY-4.0.txt`), and Koniwa `tnc`, read-aloud audio by the announcers of TV Nishi-Nippon
  ([tnc.co.jp/forchildren/roudoku](https://www.tnc.co.jp/forchildren/roudoku)), collected in Koniwa
  ([koniwa/koniwa](https://github.com/koniwa/koniwa), maintained by shirayu), CC BY 3.0 ([creativecommons.org/licenses/by/3.0](https://creativecommons.org/licenses/by/3.0/)).
  Changed: that audio was one part of a model's training data, and the clips are the model's
  output, resampled, trimmed and normalized. The rest of the model's training data is not
  published; `CREDITS.md` records that caveat and the owner's acceptance of it (2026-11-14).
- **`male-joe`**, Piper `en_US-joe-medium`. Dataset: the joe voice dataset of the Nabu Casa Voice
  Datasets, CC0 1.0. Base model: Piper's `nl_BE-rdh-medium`, trained on
  [r-dh/dutch-vl-tts](https://github.com/r-dh/dutch-vl-tts), CC0 1.0 (`LICENSE-CC0-1.0.txt`).
- **`male-john`**, Piper `en_US-john-medium`, fine-tuned from `en_US-kristin-medium`, and
  **`male-norman`**, Piper `en_US-norman-medium`. Dataset: LibriVox recordings assembled by Bryce
  Beattie, public domain, as for kristin (`LICENSE-PUBLIC-DOMAIN.txt`).
