# Releasing LibKa0s

Two version numbers, one of which is load-bearing at runtime.

| Number | Lives in | Who reads it | When it moves |
|---|---|---|---|
| Repo semver (`v1.152.0`) | git tag, `CHANGELOG.md` heading | humans | once per release |
| File minor (integer) | `MINOR` / `PIXEL_MINOR` / `PARSE_MINOR` / `DROPDOWN_MINOR` / `REORDER_MINOR` / `DRAG_MINOR` / `DIAG_MINOR` / `GATES_MINOR` / `WINDOW_MINOR` / `REGISTRY_MINOR` / `WIDGETS_MINOR` / `FLOW_MINOR` / `IDS_MINOR` / `SUGGEST_MINOR` / `IDLIST_MINOR` / `TABS_MINOR` / `TABBED_MINOR` / `COMBAT_MINOR` / `SCROLL_MINOR` / `NAV_MINOR` / `DRAWER_MINOR` / `KEYBINDS_MINOR` / `APPEARANCE_MINOR` / `MEDIA_MINOR` / `CHOOSER_MINOR` / `DEFAULT_LINE_MINOR` / `WINDOW_TAB_MINOR` / `COMPOSE_MINOR` / `SAMPLER_MINOR` / `COMMANDS_MINOR` / `PANEL_MINOR` / `CHART_MINOR` / `AUTOCOMPLETE_MINOR` / `COPY_MINOR` / `ICONS_MINOR` / `TOKENS_MINOR` / `DEFS_MINOR` / `OTHERS_MINOR` / `PAINT_MINOR` / `EXTRAS_MINOR` / `HUD_MINOR` / `CONFIRM_MINOR` / `CONTROLS_MINOR` / `EUI_MINOR` / `ACE_MINOR` / `TIMELINE_MINOR` / `SIM_PANEL_MINOR` / `RENDER_MINOR` / `ROWS_MINOR` / `BROWSER_MINOR` / `LEASE_MINOR` / `CONSTANTS_MINOR` / `CLASSDATA_MINOR` / `TIERTOKENS_MINOR` / `EVALUATE_MINOR` / `READS_MINOR` / `COLLECT_MINOR` / `FACTS_MINOR` / `SCORE_MINOR` / `GEAR_MINOR` / `MODEL_MINOR` / `ROW_MINOR` / `INPUT_MINOR` / `PLACE_MINOR` / `FRAMEPICK_MINOR` / `CREATURES_MINOR` / `LOAD_MINOR` / `ICON_MINOR` / `ROLES_MINOR` / `PROVIDER_MINOR` / `TITLE_MINOR` / `POOL_MINOR` / `BAND_MINOR` / `CHAT_MINOR` / `SPOTS_MINOR` / `STORE_MINOR` / `SOURCES_MINOR` / `HEATMAP_MINOR` / `INDEX_MINOR` / `MARKER_MINOR` at the top of each file in `LibKa0s/` | **LibStub, at load time** | every released change to that file |

The semver tag is a courtesy. The **file minor is the mechanism**: LibStub keeps the highest minor it
is offered for a major and discards the rest, so of the copies vendored across every installed addon,
exactly one wins. A released change that does not bump its file's minor therefore does not ship — any
host already carrying the old copy keeps running it, and nothing errors to say so.

**Branch names.** Every branch this repo merges is `feat/<YYYY-MM-DD>-<topic>` (`versioning-git`),
a patch fix and a chore included: there is no `fix/` or `chore/` prefix. Five merged branches
since 2026-10-07 were named outside it, `feat/drawer-widget` (v1.73.0),
`fix/2026-10-23-sim-picker-step-delay`, `fix/2026-10-23-sim-tooltips-pushed-loot`,
`chore/2026-10-28-skin-screenshots-vnn` and `fix/2026-12-02-dragplace-secret-compare` (v1.124.1)
(`LKA-15` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-51` of
`docs/audits/2026-12-08/`). Merged history is not rewritten; the names are recorded here so the
next one is not.

## Order of operations

1. **Make the change**, with its test. Green gate: `lua tests/run.lua` and `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0).
   That `luacheck` figure is **scoped by `.luacheckrc`'s `exclude_files`**, not repo-wide — here it
   is everything but `tests/_kit/`, which is excluded only because it is a byte copy of `testkit/`
   and would report every finding twice. How many files that is, luacheck prints (`in N files`)
   and every run's `docs/automated-tests/RESULTS.md` *Lint* section carries, generated; no prose
   copy of the count is kept here to drift. A consumer's is scoped too,
   and usually excludes `libs/` and `tests/`. 0/0
   only means something if the files carrying the seam are inside the checked set, so confirm that
   before reading a clean run as a clean adoption.
2. **Bump the minor of every file you changed** — and if you touched `testkit/`, bump
   `Kit.VERSION` too and re-vendor the kit into `tests/_kit/` here before the gate can pass. All
   of them, every file `tests/majors.lua`'s `MAJORS` lists (no count is kept here, because a count is one more figure to drift, and this one did), by their exact constant names: `MINOR` in `Core.lua`, `PIXEL_MINOR` in `CorePixel.lua`, `ICON_MINOR` in `CoreIcon.lua`, `MINOR` in `Tooltip.lua`, `MINOR` in `TooltipBlock.lua`, `ROLES_MINOR` in `TooltipBlockRoles.lua`, `MINOR` in `Env.lua`, `MINOR` in
   `Compat.lua`, `MINOR` in `Role.lua`, `MINOR` in `Lifecycle.lua`, `MINOR` in `Stepper.lua`, `INDEX_MINOR` in `StepperIndex.lua`, `MINOR` in `Bus.lua`, `MINOR` in `Schema.lua`, `MINOR` in
   `Pool.lua`, `MINOR` in `Item.lua`, `MINOR` in `ForeverDB.lua`, `CREATURES_MINOR` in `ForeverDBCreatures.lua`, `LOAD_MINOR` in `ForeverDBLoad.lua`, `SPOTS_MINOR` in `ForeverDBSpots.lua`, `STORE_MINOR` in `ForeverDBStore.lua`, `SOURCES_MINOR` in `ForeverDBSources.lua`, `MINOR` in `Recipes.lua`, `DATA_MINOR` in `RecipesForever.lua`, `GATHER_MINOR` in `GatherNodes.lua`, `MINOR` in `Verdict.lua`, `CONSTANTS_MINOR` in `VerdictConstants.lua`, `CLASSDATA_MINOR` in `VerdictClassData.lua`, `TIERTOKENS_MINOR` in `VerdictTierTokens.lua`, `EVALUATE_MINOR` in `VerdictEvaluate.lua`, `READS_MINOR` in `VerdictReads.lua`, `COLLECT_MINOR` in `VerdictCollect.lua`, `FACTS_MINOR` in `VerdictFacts.lua`, `SCORE_MINOR` in `VerdictScore.lua`, `GEAR_MINOR` in `VerdictGear.lua`, `SETTINGS_MINOR` in `VerdictSettings.lua`, `MINOR` in `Glow.lua`, `MINOR` in `Toast.lua`, `MINOR` in `Feed.lua`, `MODEL_MINOR` in `FeedModel.lua`, `ROW_MINOR` in `FeedRow.lua`, `FIT_MINOR` in `FeedRowFit.lua`, `INPUT_MINOR` in `FeedInput.lua`, `PREVIEW_MINOR` in `FeedPreview.lua`, `MINOR` in `Callout.lua`, `ROUTE_MINOR` in `CalloutRoute.lua`, `SOUND_MINOR` in `CalloutSound.lua`, `SETTINGS_MINOR` in `CalloutSettings.lua`, `MINOR` in `WaypointArrow.lua`, `SETTINGS_MINOR` in `WaypointArrowSettings.lua`, `PROVIDER_MINOR` in `WaypointArrowProvider.lua`, `MINOR` in `Charts.lua`, `RENDER_MINOR` in `ChartsRender.lua`, `HEATMAP_MINOR` in `ChartsHeatmap.lua`, `MINOR` in `Media.lua`, `ICONS_MINOR` in `MediaIcons.lua` (a generated file: change the
   constant in `tools/artwork/icon_cleaner.py` and rebuild, never the file), `MINOR` in `Skin.lua`, `TOKENS_MINOR` in `SkinOwnerTokens.lua`, `DEFS_MINOR` in `SkinDefs.lua`, `OTHERS_MINOR` in `SkinDefsOthers.lua`, `PAINT_MINOR` in `SkinPaint.lua`, `EXTRAS_MINOR` in `SkinPaintExtras.lua`, `TITLE_MINOR` in `SkinPaintTitle.lua`, `HUD_MINOR` in `SkinPaintHud.lua`, `CONFIRM_MINOR` in `SkinAceConfirm.lua`, `CONTROLS_MINOR` in `SkinPaintControls.lua`, `PAINTNAV_MINOR` in `SkinPaintNav.lua`, `EUI_MINOR` in `SkinEUI.lua`, `ACE_MINOR` in `SkinAce.lua`, `MINOR` in `DebugLog.lua`, `MINOR` in
   `Slash.lua`, `PARSE_MINOR` in `SlashParse.lua`, `MINOR` in `Launcher.lua`, `MINOR` in `Options.lua`, `REGISTRY_MINOR` in `OptionsRegistry.lua`, `DROPDOWN_MINOR` in `WidgetsDropdown.lua`, `REORDER_MINOR` in
   `WidgetsReorder.lua`, `DRAG_MINOR` in
   `WidgetsDragHandle.lua`, `DRAGTIP_MINOR` in `WidgetsDragHandleTip.lua`, `CHART_MINOR` in `WidgetsLineChart.lua`, `AUTOCOMPLETE_MINOR` in `WidgetsAutocomplete.lua`, `COPY_MINOR` in `WidgetsCopyWindow.lua`, `HEADER_MINOR` in `WidgetsHeader.lua`, `BAR_MINOR` in `WidgetsBar.lua`, `PLACE_MINOR` in `WidgetsDragPlace.lua`, `FRAMEPICK_MINOR` in `WidgetsFramePick.lua`, `FADE_MINOR` in `WidgetsFade.lua`, `SEARCH_MINOR` in `WidgetsSearchBox.lua`, `LOADING_MINOR` in `WidgetsLoading.lua`, `VLIST_MINOR` in `WidgetsVirtualList.lua`, `POOL_MINOR` in `WidgetsReorderPool.lua`, `BAND_MINOR` in `WidgetsVirtualBand.lua`, `MARKER_MINOR` in `WidgetsMarker.lua`, `TOOL_SCALE_MINOR` in `WidgetsToolScale.lua`, `SAVE_MINOR` in `WidgetsSaveBox.lua`, `MINOR` in `Export.lua`, `CHAT_MINOR` in `ExportChat.lua`, `WINDOW_MINOR` in `ExportWindow.lua`, `DIAG_MINOR` in `DebugLogDiagnostics.lua`, `GATES_MINOR` in `DebugLogGates.lua`, `WINDOW_MINOR` in `DebugLogWindow.lua`, `TIMING_MINOR` in `DebugLogTiming.lua`, `WIDGETS_MINOR` in
   `OptionsWidgets.lua`, `FLOW_MINOR` in `OptionsFlow.lua`, `IDS_MINOR` in `OptionsIds.lua`, `SUGGEST_MINOR` in `OptionsIdSuggest.lua`, `IDLIST_MINOR` in `OptionsIdList.lua`,
   `TABS_MINOR` in `OptionsTabs.lua`, `TABBED_MINOR` in `OptionsTabbed.lua`, `HEADER_MINOR` in `OptionsHeader.lua`, `COMBAT_MINOR` in `OptionsCombat.lua`, `SCROLL_MINOR`
   in `OptionsScroll.lua`, `NAV_MINOR` in `OptionsNav.lua`, `DRAWER_MINOR` in `OptionsDrawer.lua`, `KEYBINDS_MINOR` in `OptionsKeybinds.lua`, `APPEARANCE_MINOR` in `OptionsAppearance.lua`, `PICKER_MINOR` in `OptionsSkinPicker.lua`, `QUEUE_MINOR` in `OptionsSkinPickerQueue.lua`, `ROWS_MINOR` in `OptionsSkinPickerRows.lua`, `SWITCH_MINOR` in `OptionsSwitch.lua`, `MEDIA_MINOR` in `OptionsMedia.lua`, `CHOOSER_MINOR` in `OptionsIconChooser.lua`, `DEFAULT_LINE_MINOR` in `OptionsDefaultLine.lua`, `WINDOW_TAB_MINOR` in `OptionsWindowTab.lua`, `COMPOSE_MINOR` in `OptionsCompose.lua`, `MASTER_MINOR` in `OptionsComposeMaster.lua`, `MINOR` in `Perf.lua`,
   `SAMPLER_MINOR` in `PerfSampler.lua`, `COMMANDS_MINOR` in `PerfCommands.lua`, `PANEL_MINOR` in `PerfPanel.lua`, `MINOR` in `Widgets.lua`, `MINOR` in `Sim.lua`,
   `TIMELINE_MINOR` in `SimTimeline.lua`, `SIM_PANEL_MINOR` in `SimPanel.lua`, `RENDER_MINOR` in `SimPanelRender.lua`, `MINOR` in `IconBrowserSources.lua`, `WINDOW_MINOR` in `IconBrowserWindow.lua`, `BROWSER_MINOR` in `IconBrowser.lua`, `LEASE_MINOR` in `IconBrowserLease.lua`. The secondary files carry
   their own name rather than `MINOR` because they attach to a shell that already owns that local. A
   file you did not touch does not move. Bumping the whole lib in lockstep would discard the
   narrow-skew property that made one major per module worth having.
3. **A new module is also a new row in `tests/majors.lua`'s `MAJORS`** — its major string, its files in
   `LibKa0s.xml` order, its primary, and any `paired` secondary. `tests/test_versioning.lua` iterates
   that table rather than naming files inline, so a module missing from it is a module nothing
   checks. A new major is also a row in `docs/adoption-prompt.md`'s majors index (between its
   `majors-index` markers: the major, the release, the `api/<Major>/` folder link, when to reach
   for it, what it replaces, its clients) and an entry under *The majors shipped after v1.78.0*;
   `tests/test_versioning.lua` is red on a registered major with no row. A new public member a host
   could otherwise hand-roll is a row in that page's *Members since v1.78.0* table, a reviewer's
   call rather than a gate. `LibKa0s-Options-1.0` is the widest row and the one to copy: a `files` list of twenty-six and a
   `paired` array of twenty-five (`{ OptionsRegistry, __registryMinor, __registryShellMinor }`,
   `{ OptionsWidgets, __widgetsMinor, __widgetsShellMinor }`, `{ OptionsFlow, __flowMinor, __flowShellMinor }`,
   `{ OptionsIds, __idsMinor, __idsShellMinor }`, `{ OptionsIdSuggest, __suggestMinor, __suggestShellMinor }`, `{ OptionsIdList, __idListMinor, __idListShellMinor }`,
   `{ OptionsTabs, __tabsMinor, __tabsShellMinor }`, `{ OptionsTabbed, __tabbedMinor, __tabbedShellMinor }`, `{ OptionsHeader, __headerMinor, __headerShellMinor }`, `{ OptionsCombat, __combatMinor, __combatShellMinor }`,
   `{ OptionsCompose, __composeMinor, __composeShellMinor }`, `{ OptionsComposeMaster, __masterMinor, __masterShellMinor }`,
   `{ OptionsScroll, __scrollMinor, __scrollShellMinor }`, `{ OptionsNav, __navMinor, __navShellMinor }`,
   `{ OptionsDrawer, __drawerMinor, __drawerShellMinor }`,
   `{ OptionsKeybinds, __keybindsMinor, __keybindsShellMinor }`,
   `{ OptionsAppearance, __appearanceMinor, __appearanceShellMinor }`,
   `{ OptionsSkinPicker, __pickerMinor, __pickerShellMinor }`, `{ OptionsSkinPickerQueue, __pickerQueueMinor, __pickerQueueShellMinor }`, `{ OptionsSkinPickerRows, __pickerRowsMinor, __pickerRowsShellMinor }`,
   `{ OptionsSwitch, __switchMinor, __switchShellMinor }`, `{ OptionsMedia, __mediaMinor, __mediaShellMinor }`, `{ OptionsIconChooser, __chooserMinor, __chooserShellMinor }`, `{ OptionsDefaultLine, __defaultLineMinor, __defaultLineShellMinor }`, `{ OptionsWindowTab, __windowTabMinor, __windowTabShellMinor }`). **A file added to an existing major moves
   that major's version key**, because the key is every file's minor in load order — the Options key
   ran three numbers through 13.12.3, four from 14.13.1.3, five from 21.20.1.7.3, six from 25.31.5.7.4.1, eight from 25.32.1.1.5.7.4.1, nine from 25.32.1.1.6.1.7.4.1, ten from 26.1.32.1.1.6.1.7.4.1, eleven from 29.2.34.2.4.8.1.7.4.2.1, twelve from 30.2.34.3.5.9.2.11.4.2.1.4, thirteen from 33.3.35.4.6.10.3.12.8.3.2.5.2, fourteen from 34.4.35.4.6.10.3.12.8.3.2.5.3.1 fifteen from 34.4.37.5.7.11.3.14.9.4.3.6.4.3.1, sixteen from 34.4.38.5.7.11.3.14.9.4.3.6.5.4.1.1 twenty from 34.4.39.1.6.1.7.12.1.3.14.9.4.3.6.5.5.1.1.1, the four files of v1.84.0's peels at once, twenty-four from 39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1 (`OptionsIconChooser.lua`, v1.123.0), and twenty-six from 43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.1 (`OptionsDefaultLine.lua` and `OptionsWindowTab.lua`, v1.148.0), and twenty-seven from 44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1 (`OptionsSaveBox.lua`, v1.151.0), and twenty-six again from 46.5.52.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2 (v1.152.0, which took that file out). The table
   carries one row per shipped major — thirty-two today (with `LibKa0s-Stepper-1.0` from v1.137.0, one file, `files = { Stepper }`, its key 1, and two from v1.148.0, `files = { Stepper, StepperIndex }`, paired `{ StepperIndex, __indexMinor, __indexShellMinor }`, its key 3.1; with `LibKa0s-Export-1.0` from v1.129.0, `files = { Export, ExportWindow }`, paired `{ ExportWindow, __windowMinor, __windowShellMinor }`, its key 1.1, and three from v1.139.0, `files = { Export, ExportWindow, ExportChat }`, with `{ ExportChat, __chatMinor, __chatShellMinor }` paired too, its key 2.4.1; with `LibKa0s-Recipes-1.0` from v1.127.0, `files = { Recipes, RecipesForever, GatherNodes }`, paired `{ RecipesForever, __dataMinor, __dataShellMinor }` and `{ GatherNodes, __gatherMinor, __gatherShellMinor }`, its key 1.1.1; with `LibKa0s-TooltipBlock-1.0` from v1.123.0, one file, `files = { TooltipBlock }`, its key 1, and two from v1.138.0, `files = { TooltipBlock, TooltipBlockRoles }`, paired `{ TooltipBlockRoles, __rolesMinor, __rolesShellMinor }`, its key 4.1; with `LibKa0s-Feed-1.0` from v1.121.0, `files = { Feed, FeedModel, FeedRow, FeedInput }`, paired `{ FeedModel, __modelMinor, __modelShellMinor }`, `{ FeedRow, __rowMinor, __rowShellMinor }` and `{ FeedInput, __inputMinor, __inputShellMinor }`, its key 1.1.1.1, and six files from v1.124.0, `files = { Feed, FeedModel, FeedRow, FeedRowFit, FeedInput, FeedPreview }`, with `{ FeedRowFit, __fitMinor, __fitShellMinor }` and `{ FeedPreview, __previewMinor, __previewShellMinor }` paired too, its key 3.5.4.1.2.1; with `LibKa0s-Verdict-1.0` at v1.119.0, eleven files, `files = { Verdict, VerdictConstants, VerdictClassData, VerdictTierTokens, VerdictEvaluate, VerdictReads, VerdictCollect, VerdictFacts, VerdictScore, VerdictGear, VerdictSettings }`, the ten secondaries each paired on the shell, its key 1.1.1.1.1.1.1.1.1.1.1; with `LibKa0s-ForeverDB-1.0` at v1.114.0, one file, `files = { ForeverDB }`, its key 1, and two from v1.136.0, `files = { ForeverDB, ForeverDBCreatures }`, paired `{ ForeverDBCreatures, __creaturesMinor, __creaturesShellMinor }`, its key 7.1, and three from v1.137.0, `files = { ForeverDB, ForeverDBCreatures, ForeverDBLoad }`, with `{ ForeverDBLoad, __loadMinor, __loadShellMinor }` paired too, its key 8.2.1, and four from v1.141.0, `files = { ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSpots }`, with `{ ForeverDBSpots, __spotsMinor, __spotsShellMinor }` paired too, its key 11.4.3.1, and six from v1.148.0, `files = { ForeverDB, ForeverDBCreatures, ForeverDBLoad, ForeverDBSpots, ForeverDBStore, ForeverDBSources }`, with `{ ForeverDBStore, __storeMinor, __storeShellMinor }` and `{ ForeverDBSources, __sourcesMinor, __sourcesShellMinor }` paired too, its key 12.5.3.1.1.1; with `LibKa0s-Tooltip-1.0` at v1.105.0, one file, `files = { Tooltip }`, its key 1; with `LibKa0s-WaypointArrow-1.0` at v1.99.0, `files = { WaypointArrow, WaypointArrowSettings }`, paired `{ WaypointArrowSettings, __settingsMinor, __settingsShellMinor }`, its key 1.1, and three from v1.138.0, with `{ WaypointArrowProvider, __providerMinor, __providerShellMinor }` paired too, its key 5.3.1), since `LibKa0s-Glow-1.0` and
   `LibKa0s-Sim-1.0` at v1.75.0, `LibKa0s-Skin-1.0` at v1.78.0, `LibKa0s-Toast-1.0` at v1.79.0, `LibKa0s-Charts-1.0` at v1.84.0 (two files, and three from v1.148.0, `files = { Charts, ChartsRender, ChartsHeatmap }`, with `{ ChartsHeatmap, __heatmapMinor, __heatmapShellMinor }` paired too, its key 6.4.1), `LibKa0s-Role-1.0` at v1.95.0 (one file, `files = { Role }`), `LibKa0s-Callout-1.0` at v1.96.0 (`files = { Callout, CalloutSettings }`, paired `{ CalloutSettings, __settingsMinor, __settingsShellMinor }`, so its key is two numbers, 1.1 at v1.96.0) and `LibKa0s-IconBrowser-1.0` at v1.86.0 (its key three numbers, `files = { IconBrowserSources, IconBrowserWindow, IconBrowser }`, paired `{ IconBrowserWindow, __windowMinor, __windowShellMinor }` and `{ IconBrowser, __browserMinor, __browserShellMinor }`; four numbers from v1.129.0, when `IconBrowserLease` joined after `IconBrowser`, paired `{ IconBrowserLease, __leaseMinor, __leaseShellMinor }`, key 1.3.4.1). The Sim row is the example of a smaller major paired on its
   shell: `files = { Sim, SimTimeline, SimPanel, SimPanelRender }` and a `paired`
   array of three (`{ SimTimeline, __timelineMinor, __timelineShellMinor }`,
   `{ SimPanel, __panelMinor, __panelShellMinor }`, `{ SimPanelRender, __renderMinor, __renderShellMinor }`), so its key is four numbers (2.2.2 at v1.75.0, three then).
4. **Update `CHANGELOG.md`**: the release's version block names each file's new minor, and the entries
   say what changed. `tests/test_versioning.lua` fails if the block and any major's `lib.MODULES`
   disagree, so this is enforced rather than remembered. A block written ahead of the release may
   head itself `## vX.Y.Z — unreleased`; at release, replace `unreleased` with the date and confirm
   `X.Y.Z` is the version actually being tagged, since a dated heading is what moves step 7's
   pointers.
5. **Write the API document for every major whose minor moved.** `docs/api/` is the source of truth
   for every public contract, versioned by folder because different consumers run different versions
   at the same time. Copy the current document to a new file named for the new version key —
   `docs/api/<Major>/version-<minors>-docs.md`, the minors joined in load order exactly as
   `lib.MODULES` reports them — then:
   - in the **new** document: `Status` → **Current**, fill in `Supersedes`, write the
     *What changed at this version* section, and give every member, descriptor field or row field the
     bump introduced a `Since` of the new minor;
   - in the **old** document: `Status` → Superseded, fill in `Superseded by`, and add the closing
     *Moving to …* section;
   - add the row to the table in [`api/README.md`](api/README.md).

   Never edit a superseded document to describe new behavior — an adopter still on that copy has to
   be able to read what their copy actually does. A minor bump is not released until its document
   exists, and since v1.8.0 that is a gate rather than a rule:
   `tests/test_versioning.lua` derives `docs/api/<Major>/version-<minors>-docs.md` from each major's
   live `lib.MODULES` and fails naming every major whose document is missing — the same bargain
   `tests/test_kitsync.lua` strikes for `Kit.VERSION`. Bump a minor and the suite is red until the
   document is written, so step 7's green gate cannot be reached without it.

   **Then regenerate the member manifests**, in the same commit as the document:

   ```sh
   lua tools/gen-api-members.lua
   ```

   That writes `docs/api/<Major>/members-<version-key>.json` for every major — the public surface as
   data, which is what a stub author reads to learn what a stub of the lib-level table owes. It is
   not what `Kit.assertSurfaceParity(stub, majorName)` checks: that reads `Kit.publicMembers` of the
   live surface the consumer's runner registers with `Kit.setSurfaceSource` — the library table, or,
   for most Slash and Options stubs, the instance `lib:New(descriptor)` returned, whose members no
   manifest lists (see *Where v1.63.0 stood* below). It is a generated file and never hand-edited, and
   `tests/test_versioning.lua` regenerates and compares it on every run, so a bumped minor whose
   manifest has not been written is red for the same reason a bumped minor with no document is.

   **The preview and simulation re-look.** When the release moves the minor of `Sim.lua`,
   `SimTimeline.lua`, `SimPanel.lua`, or of the file that defines `W.TestStrip` and its flavors
   (find it with `grep -l 'TestStrip' LibKa0s/*.lua`, which today prints `LibKa0s/Widgets.lua`),
   re-read against the change the fixtures and suites that exercise them —
   `tests/fixture_sim_panel.lua`, every `tests/test_sim_*.lua` and `tests/test_widgets_teststrip.lua`
   — and the new `docs/api/Sim/` and `docs/api/Widgets/` documents. Then list the hosts whose
   scenarios or test-mode strips the change affects, from the Consumers table's Sim and Widgets
   rows, for step 8. This is the library's half of the standard's `preview-mode`, *Kept current at
   every release*. That rule binds the hosts; `preview-mode` itself does not bind a library
   (`library-stack-§7` applicability), so the practice is this checklist's own.
6. **Regenerate the case list**: `lua tests/run.lua --list` into `docs/test-cases.md`, keeping CRLF
   (see that file's own banner for the exact command).
7. **Move every version-bearing line to the version being released, then prove the tree.** Two
   hand-maintained pointers move here and nothing reads either of them, which is exactly why they
   are inside a numbered step: both have already drifted, and neither drift was visible until
   somebody went looking.

   **The provenance template in this file** — the templated line under "Re-vendoring consumers"
   below, and the repo semver in the table at the top. It moves here, before the tag, so the tagged
   commit already says what it bundles and step 8 is a copy rather than a recollection. This is part
   of the step because the alternative is remembering, and at v1.5.0 the remembering did not happen:
   the template still read v1.4.0 while every consumer had been updated correctly by hand.

   **The standards pointer**, in `README.md`. It names the version of the Ka0s WoW Addon Standard
   this library is built to, which `library-stack-§7`'s *Substitutes* list requires of a library
   README. `CLAUDE.md` names the standard and **no version** of it, on purpose: `documentation-§6`
   asks for none there, and a second copy of the number is a second place for it to go stale. Check
   the README against the source, here, rather than leaving it to the next audit:

   ```sh
   head -1 ../WowAddonStandards/standards/STANDARDS.md
   git -C ../WowAddonStandards log -1 --format='%h %cs %d'
   grep -n 'v2\.' README.md | head -1
   ```

   The version the first prints must be the version the third carries. The second says which
   commit of the sibling checkout that is, and on which branch: a checkout left behind on an old
   commit, or sitting on a feature branch the standard has not merged, reads as current to the first
   line alone (`LKA-8` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, where v1.128.0
   shipped naming v2.125.0 after v2.126.0 had merged). When the
   2026-09-07 review looked, `CLAUDE.md` and `README.md` both read v2.28.0 against a live v2.38.0 — ten versions of the standard
   — while `OptionsCompose.lua` cited `options-ui-§15`–`§18`, sections that arrived at v2.38.0 and
   did not exist at the version the two files claimed the library was built to. Moving the number is
   half of it: read what changed in the standard between the two, because a pointer that moves
   without anyone reading the diff lies more confidently than one that is merely stale.

   **Then the record, and the tree it is taken from.** Green gate again, then commit everything
   above — the whole release except its own evidence. The tree must be clean before the next
   command: since kit revision 15 the runner **refuses** `--release` on a dirty tree and exits 2
   before a suite runs, and there is no override flag.

   ```sh
   git status --porcelain                                # must print nothing
   tests/_kit/run-automated-tests.sh --release <X.Y.Z>
   ```

   Then the write-up, the second commit, the checks and the tag, as four sub-steps in this order:

   1. **Write `docs/automated-tests/<stamp>/ANALYSIS.md`** per the uniform analysis prompt in the
      standards repo's `AUTOMATED_TESTS.md` (*Step 2 — Write `<bundle>/ANALYSIS.md`*).
      `automated-tests-§5` makes it a MUST for every release run and forbids backfill, so a release
      bundle that ships without one cannot be repaired afterwards, only noted by the next write-up.
      Every figure comes from the manifest or a suite artifact in the same bundle, and the perf skip
      is written up as not measured, never as passed. Until this sub-step existed the procedure never
      asked for the file, and 32 of the 38 release-stamped bundles from 2026-09-08 through v1.55.0
      went without one.
   2. **Fill the release-notes line** below into the version's `CHANGELOG.md` block, from the same
      manifest. It needs the manifest's figures, so it cannot ride in the first commit, and it must
      be in the tree before the second commit or the tag is cut over a working-tree edit.
   3. **Commit the bundle, its `ANALYSIS.md`, its `RESULTS.md` row and the release-notes line** as
      the second commit. The write-up and the line ride in that commit, before the tag, never in a
      follow-up after it.
   4. **Check the tag's preconditions** below, off the manifest and the bundle on disk, then tag
      the second commit.

   Two
   commits rather than one, deliberately: the manifest names the sha its suites actually measured,
   and the tagged tree still contains the evidence for itself. The two trees differ by the record
   and the one `CHANGELOG.md` line that reports it, and nothing else. Taking the run first and committing everything together is what produced the
   history this order replaces — of this library's twenty-nine release bundles, twenty-eight record
   `"dirty": true`, and `20260903-161751` stamps `"release": "1.25.0"` at sha `895cdf4`, a tree
   nobody can check out. Each of them reads, from a trend line, exactly like a reproducible run.

   The run itself is a step, not a nicety. Every other repo in the collection gets its release
   bundle from `/dev-copilot:bump-version`; this repo has no such command and this order was the only
   place the run could be written down, so until v1.8.0 it was written down nowhere. The cost is on
   disk: the one bundle taken before this step existed, `20260805-002859`, carries `"release": null`
   on a commit later than `v1.7.0^{}` — it records a working tree nobody released rather than the
   bytes anyone got. **v1.8.0 is the first release of this library with a test record naming it.**
   `--release` is what ties a bundle to a version; without the flag the field stays null however
   carefully the run is timed.

   **The tag's preconditions, and they are hard.** Read them off the manifest the run just wrote —
   the file, not the console text, and not a memory of the console text:

   ```sh
   S=docs/automated-tests/<stamp>/manifest.json
   jq -r '.release'                     "$S"    # the version being tagged, never null
   jq -r '.git.dirty'                   "$S"    # false
   jq -r '.git.sha'                     "$S"    # the commit being tagged, or its parent
   jq -r '.suites | to_entries[] | "\(.key) \(.value.status)"' "$S"
   jq -r '.suites.complexity.warnings'  "$S"    # 0
   grep -n '^Preview and simulation re-look:' CHANGELOG.md | head -1  # inside the block being tagged
   grep -l '"release": "<X.Y.Z>"' docs/automated-tests/*/manifest.json  # >= 1 path, <stamp> among them
   test -f docs/automated-tests/<stamp>/ANALYSIS.md && echo present     # present
   ```

   The `grep -l` must print at least one path, and `<stamp>` must be one of them: the newest clean,
   all-pass bundle for this version, which is the one the tag is cut from. It does not have to be
   the only one. Re-running the gate for one release is normal (1.35.0 has five bundles), and a
   check for exactly one path would block a correctly released version.

   `lint`, `tests` and `complexity` must read `pass` and `complexity.warnings` must be zero — no
   function above CCN 15 (`automated-tests-§3`, *The release gate*). A `skip` is NOT EVALUATED
   rather than passed. `perf` must read `pass` too: from v1.137.0 this repo ships a `tests/perf.lua`
   (LibKa0s#147), and through v1.136.0 `perf` was a standing `skip`, a recorded hole in the gate
   rather than a pass — see [`automated-tests/README.md`](automated-tests/README.md). **No tag is cut without a bundle whose
   `release` field names it.** `v1.24.0` is the reason that sentence is here: the tag exists, the
   bundles jump 1.23.0 to 1.25.0, and there is a released version of this library whose test record
   does not. Six more followed it: `v1.28.0`, `v1.29.0`, `v1.36.0`, `v1.36.1`, `v1.54.1` and
   `v1.54.2` carry no bundle, the last two tagged five minutes apart. They are not backfilled; the
   `grep -l` line above was meant to stop a seventh, and seven more went out anyway: `v1.73.0`,
   `v1.75.1`, `v1.75.2`, `v1.92.0`, `v1.93.0`, `v1.94.0` and `v1.124.1` (`LKA-14` of
   Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-50` of `docs/audits/2026-12-08/`).
   Those are not backfilled either, because a bundle taken now would measure a different tree. The
   rule binds **every** tag, a patch tag included: three of the seven (`v1.75.1`, `v1.75.2`,
   `v1.124.1`) are patch tags, which is where the step is easiest to skip. The first release after the gap names
   it in its `ANALYSIS.md`.

   **The release-notes line.** `automated-tests-§3` requires the perf skip to be stated in the
   release notes when a repo ships no `tests/perf.lua`, and from v1.47.0 on it came and went with
   whoever wrote the entry. Through v1.136.0 the line ended *Perf SKIPPED, not measured — no
   `tests/perf.lua` — so the gate covered three suites, not four.* From v1.137.0 (LibKa0s#147) it
   names the perf suite's result instead. End the version's `CHANGELOG.md` block with this line,
   every figure read off `$S` (`lint.warnings`/`lint.errors`/`lint.files`,
   `tests.total`/`tests.failed`, `perf.scenarios`, `complexity.warnings`):

   ```text
   Release gate (`docs/automated-tests/<stamp>/`): lint pass, <warnings>/<errors> in <files> files;
   tests pass, <total> tests, <failed> failed; perf pass, <scenarios> scenarios; complexity pass,
   <warnings> over CCN 15.
   ```

   Directly after it, write the second fixed line, the answer to step 5's re-look:

   ```text
   Preview and simulation re-look: <Current|Refreshed|Deferred|Not applicable> — <files reviewed, commits, or reason>.
   ```

   Not applicable is the answer when the release moved none of step 5's minors.
   `/dev-copilot:bump-version` (2.5.0+) asks the question and writes this line; by hand, write it
   from the step-5 re-read. It rides in the second commit with the release-gate line, and the
   preconditions above prove it: `grep -n '^Preview and simulation re-look:' CHANGELOG.md | head -1`
   must hit the block being tagged.

   The line goes into the new entry only. Released entries stay as written.
8. **Re-vendor every consumer** — see below. This is part of the release, not a follow-up, and it
   includes bumping the version named in each consumer's `CLAUDE.md` provenance line, in the same
   commit as the copy. When step 5 listed affected hosts, each affected host's re-vendor report
   names the change, so the host re-looks at its scenarios or test-mode data at its next release.
   **Facade members block a re-vendor.** A host's Skin degradation facade answers
   `Kit.assertSurfaceParity` against the release's manifest, so every member a release adds goes
   into every facade in the re-vendor commit, or that host's parity case is red. At v1.85.0 those
   are `Mark`, `MarkText`, `HudTextColor`, `HudLabelColor`, `BarFillColor`, `HudShadow`, `BarGloss`,
   `HudFont`, `BarBorder` and `HoverArt`. Each may be a no-op but `HudFont`, which must draw: a no-op
   leaves the host with no face, so a stub writes `fs:SetFont(opts.face, opts.size, opts.flags)` and,
   on the string, the stored shadow; and `BarBorder`, which must answer the stored style, show and
   size it is handed. `Skin.FollowOnce` is on the major and not the facade, so a host with no Skin major
   keeps its own walk and writes the record itself (the Options document, *Moving to*, step 4).
   v1.86.0 adds no Skin facade member: the icon browser's four owner tokens (`ib.*`) are laid onto
   the host's owner by the browser itself, so a facade owes nothing new.
   v1.87.0 adds none either: Widgets minor 23 adds row options and no lib-level member. Nor does
   v1.88.0: Toast minor 4's `SetStack`, `Visible` and `FrameFor` are instance members, so a host's
   Toast instance stub gains them at its re-vendor, and no Skin facade moves. Nor does v1.89.0:
   it moves the test kit alone (revision 51), and no LibStub minor. Nor does v1.90.0: Core minor 16's
   pixel edges and Widgets minor 25's `__pixelLine` are internal, Skin minor 17's `keepScope` is a `RegisterOwner` option, and no member
   moves on the major, a facade or an instance. Ka0s Skin Tester registers with `keepScope = true`.
   Nor does v1.91.0: WidgetsLineChart minor 7 changes how thick the chart's lines draw, and the four
   peels move code between files with every member where it was. **What the peels do owe is a test
   loader line.** v1.91.0 adds four payload files — `CorePixel.lua`, `WidgetsDropdown.lua`,
   `SkinPaintHud.lua` and `SkinAceConfirm.lua`, each loaded by `LibKa0s.xml` directly after its
   shell or sibling — so a consumer whose tests load library files by name (a `tests/loader.lua`, a
   suite's own file list, a surface-parity or budget suite) adds each new file beside the one it was
   peeled from, in the re-vendor commit. A list that keeps the old file alone loads a Core with no
   pixel members, a Widgets with no `Dropdown`, `ContextMenu` or `CloseMenu`, and a Skin major
   with no `BarGloss` or `HudFont`; a host suite that reaches for them goes red, and one that
   does not silently tests the degraded payload instead of the shipped one.
   v1.92.0 adds no payload file and no Skin facade, major or instance member: the `clients` gate is an
   optional descriptor field, `Compat` gains four members, and a host owes nothing but the re-vendor.
   A host's tests that load library files by name need no new line. The kit moves to revision 52, whose
   `tests/_kit/mock_client.lua` is a new kit file a consumer's re-vendor copies whole.
   v1.95.0 adds one payload file, `Role.lua` (the new `LibKa0s-Role-1.0`, loaded by `LibKa0s.xml`
   directly after `Compat.lua`), so a host whose tests load library files by name adds it after
   `Compat.lua` in the re-vendor commit. No Skin facade, major or instance member moves. The kit
   moves to revision 54 (`client_globals.lua` split under CCN 15, no behavior change), which a
   consumer's whole-folder re-vendor of `tests/_kit/` carries. `DebugLogDiagnostics.lua` moves to
   minor 8 and `Launcher.lua` to minor 10 (no behavior change), so a host suite that pins
   `DebugLogDiagnostics 7` or `Launcher 9` re-pins it at 8 or 10.
   v1.96.0 moves the kit to revision 55, whose vendor gate holds `media/sounds/` to the
   `LibKa0s sounds:` line, no line meaning none: the re-vendor runs the tag's
   `tools/prune-icons.lua` as before, which now prunes the voice packs in the same run, and a host
   that passes its own `pairs` to `VendorSync.register` adds `sounds = "media/sounds"` to its
   library pair. It adds two payload files, `Callout.lua` and `CalloutSettings.lua` (the new
   `LibKa0s-Callout-1.0`, loaded by `LibKa0s.xml` directly after `Toast.lua`), so a host whose tests
   load library files by name and reach for the major adds both after `Toast.lua` in the re-vendor
   commit; a host that does not adopt it owes no loader line. No Skin facade, major or instance
   member moves. `DebugLogDiagnostics.lua` moves to minor 9 (the report's `LibKa0s running:` line
   names Callout, no member change), so a host suite that pins `DebugLogDiagnostics 8` re-pins it
   at 9.
   v1.97.0 adds no payload file and no Skin facade or major member. `media/fonts/` gains
   `BebasNeue-Regular.ttf` and `RussoOne-Regular.ttf` with their `-OFL.txt` texts (Media minor 13),
   which the whole-folder copy brings; a host suite that counts `Media.FONTS` (33) or
   `Skin.__FACE_SIZES` (33, SkinDefsOthers minor 9) counts thirty-five. `CalloutSettings.lua` minor 2
   adds a lib-level `FONT_FACES` to the Callout major, so a host's Callout stub, if any, gains it.
   The kit moves to revision 56 (the glyph guard's face list, the safe set unchanged at 117), which a
   consumer's whole-folder re-vendor of `tests/_kit/` carries; no string changes verdict.
   v1.98.0 adds no payload file, no lib-level member and no kit revision. `Callout.lua` moves to
   minor 2 and `CalloutSettings.lua` to minor 3 (key 2.3): the instance gains `SchemaRows`, so a
   host's Callout instance stub gains it (`SchemaRows = function() return {}, {} end`), and the
   descriptor gains `path`, `set` and `colorEncode`. A host that passes none of them is unchanged. A
   Ka0s host adopting the call-out takes the route in the same change: it registers
   `SchemaRows("callout.")` in its schema, lists the second answer (`callout.point`) in its Schema
   descriptor's `writeThrough` and names it as non-setting state, and passes `path` and `set`
   (`NS.SetByPath`) to `New`; a suite that reads `profile.callout` the instance wrote directly now
   reads what the seam stored, colors in the host's shape.
   v1.99.0 adds two payload files, `WaypointArrow.lua` and `WaypointArrowSettings.lua` (the new
   `LibKa0s-WaypointArrow-1.0`, loaded by `LibKa0s.xml` directly after `CalloutSettings.lua`), and a
   fifth media folder, `media/waypoint/`, which the whole-folder copy brings; a host whose tests load
   library files by name and reach for the major adds both after `CalloutSettings.lua`, and a host
   that does not adopt it owes no loader line. No Skin facade, major or instance member moves, and no
   kit revision. `DebugLogDiagnostics.lua` moves to minor 10 (the report's `LibKa0s running:` line
   names WaypointArrow, no member change), so a host suite that pins `DebugLogDiagnostics 9` re-pins
   it at 10.
   v1.100.0 adds no Lua file and no kit revision (still 56). The payload gains six voice-pack
   folders under `media/sounds/callout/` (`male-arena-john`, `female-kristin`, `female-cori`,
   `female-bella`, `male-john`, `male-norman`), which `tools/prune-icons.lua` removes unless the
   host's `LibKa0s sounds:` line names them. `Callout.lua` moves to minor 3 and
   `CalloutSettings.lua` to minor 4 (key 3.4): the major gains `PLAY_COUNTDOWN`,
   `SETTINGS_SIDE_TABS`, `GLOW_LEGACY` and `MigrateGlow`, and the instance `SettingsTab` and
   `GetGlowColor`, so a host's Callout stub gains them. `OptionsNav.lua` moves to minor 7: the
   Options instance gains `SideTabs`, so a host's Options instance stub, if it is checked for
   parity against a live instance, gains it. Two behavior changes reach a host that changes
   nothing: `Get("glow")` and `Look().glow` answer a boolean (a suite comparing to `"soft"`
   compares to `true`), and `DEFAULTS.voice` is `"male-arena-john"`, so a host that pruned its
   packs and never passed `d.packs` passes them (its `LibKa0s sounds:` folders) or it defaults to
   a pack it does not carry and is silent. A host carrying `female-bella` credits SIWIS and
   Koniwa `tnc` in its README, as for `female-kathleen`.
   v1.101.0 (Character Ledger round 9) adds no payload file and no kit revision (still 56).
   `WaypointArrow.lua` and `WaypointArrowSettings.lua` move to minor 2 (key 2.2) and
   `OptionsWidgets.lua` to minor 46, so a host suite that pins `WaypointArrow 1` re-pins it at 2.
   The arrow's instance gains `SetLocked`, `IsLocked`, `MenuItems` and `OpenMenu`, its major the
   members in `members-2.2.json`, and `SettingsRows` a second answer (`{}` in a stub). Four
   behavior changes reach a host that changes nothing: the arrow draws 1.25x larger at the same
   scale, its frame is centered on the art, a right-click opens the menu where the Widgets major
   is loaded (`menu = false` keeps `onClick`), and the text is drawn through the skin's `HudFont`
   rather than its `Text` role. Character Ledger, the one consumer, adopts the new settings in the same
   round (its rows R9-1 to R9-3). No Skin facade member moves.
   v1.102.0 adds no payload file, no member and no kit revision (still 56). `Callout.lua` moves to
   minor 4 and `CalloutSettings.lua` to minor 5 (key 4.5), so a host suite that pins the Callout's
   `MODULES` re-pins them; a stub needs no change. Two visible changes reach a host that changes
   nothing: the Look defaults are the owner's (`FONT_DEFAULT` `"Ka0s Oxanium SemiBold"`, the shadow
   at 1, 1, a black glow at 100%, 1 px thick, at 1, −1, `glowCustom` on), so a suite that pins the
   old defaults or a schema row's default re-pins them, and a stored `"soft"` or `"strong"` glow
   draws in the black swatch unless the host stores `glowCustom = false`; and the one tab's preview
   block draws no sample line, so a suite that reads `view.preview` from `layout = "side"` reads nil.
   v1.103.0 (the owner's window-chrome rulings of 2026-11-15, WowAddonStandards v2.110.0) adds no
   payload file and no kit revision (still 56). `Widgets.lua` moves to minor 27 (key 27.1.6.13.7.8.5):
   the major gains `Footer`, `FOOTER` and `DockTestStrip`, so a host's Widgets stub gains them, and a
   docked strip gains `Place`, `BodyOffset` and `IsFlipped`. Nothing changes for a host that changes
   nothing: an undocked strip is minor 26's. The standard makes both MUST from this re-vendor: every
   window's strip docks under its title bar (`dock = "title"`) and every HUD display drawing test or
   sim data carries one on its top edge (`dock = "hud"`, `clear` = its drag handle, `Place()` after
   a move), the header's mode word goes while the strip shows, and every window footer is `Footer`,
   24 px (`FOOTER.HEIGHT`), its grip through `resize` or `gripParent = foot`. Each affected host's
   re-vendor report names the move, for step 5's re-look. No Skin facade member moves: the footer
   paints through `Divider`, `Text` and `Mark`, which every facade already answers. v1.102.0 is a
   separate tag on another branch (the call-out defaults), not in this tree's history.
   v1.104.0 joins v1.102.0 and v1.103.0, both cut from v1.101.0, and adds no payload file, no member
   and no kit revision (still 56). It carries `Callout.lua` 4 and `CalloutSettings.lua` 5 (key 4.5)
   from v1.102.0 and `Widgets.lua` 27 from v1.103.0, so a host owes the notes of whichever of the
   two it does not already hold: v1.102.0's above for the Callout, v1.103.0's above for the Widgets
   footer and docking. No Skin facade member moves. The tag is the first that holds both.
   v1.105.0 (LibKa0s issues #75 and up) adds six payload files and one major, and moves the kit to
   revision 57. The new files are `Tooltip.lua` (the new `LibKa0s-Tooltip-1.0`, after `CorePixel.lua`),
   `WidgetsDragHandleTip.lua` (after `WidgetsDragHandle.lua`), `WidgetsHeader.lua` (after
   `WidgetsCopyWindow.lua`), `WidgetsBar.lua` (after `WidgetsHeader.lua`) and
   `OptionsSkinPickerQueue.lua` (after `OptionsSkinPicker.lua`). A host whose tests load library files by
   name adds all five in that order in the re-vendor commit; Ka0s Premade Groups Filter Extension, What
   Group and the Skin Tester keep hand-written lists. Stub members: the DebugLog instance gains `Report`
   and `Serialize`, so every host with a by-name DebugLog parity case adds both. The Options instance's
   `SideTabs` (v1.100.0) is still owed by a host re-vendoring from before it. A stub of the Sim library
   table gains `SAMPLE` and `Sample`, but the instance `Sim:New` builds gains nothing. A stub of the
   Widgets table gains `HeaderButtons`, `HeaderButton`, `HEADER`, `HEADER_STRINGS` and the `W.Bar`
   family. No Skin facade member moves, and no Launcher instance member moves (`extraEntries` is a
   descriptor field). Kit revision 57 holds a frame while it has a raw event registration, so a suite
   that relied on a collection dropping one goes red. Its vendor gate adds `settings` to
   `LIBRARY_MARKS`, so every host with a `LibKa0s icons:` list declares `settings`. A host suite that
   pins a moved minor re-pins it (the CHANGELOG block lists all nineteen). The visible changes reach
   players from the re-vendor alone: the skins' row and hot colors, the settings mark on every library
   window, the console's footer and its plain-text Copy, and the library's tooltips placed by the new
   major. Each is a smoke line, and each affected host's re-vendor report names them for step 5's
   re-look. Adopting the new surfaces is owed under WowAddonStandards v2.113.0 when a host adopts the
   feature, not at the re-vendor.
   v1.106.0 (RangeMaster#17) adds no payload file, no member and no kit revision (still 57).
   `Widgets.lua` moves to minor 28 (key 28.2.7.14.1.7.8.6.1.1): the HUD dock's measurements are
   guarded, so a strip docked on a display anchored to a nameplate is placed unflipped instead of
   raising. A host suite that pins `Widgets 27` re-pins it at 28; a stub needs no change. Nothing
   visible changes for a host that changes nothing.
   v1.107.0 (Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`, `AF-LK-01`, `AF-LK-02`,
   LibKa0s#96) adds no payload file, no member and no kit revision (still 57).
   `WidgetsDragHandle.lua` moves to minor 15, `WidgetsDragHandleTip.lua` to 2 and `Widgets.lua` to 29,
   which reads secret dock geometry as none (LibKa0s#95; key 29.2.7.15.2.7.8.6.1.1). Visible from the re-vendor alone: every HUD drag strip's marks read `?`,
   settings, close, closer together, in the window header's tints, and every strip's tooltip opens
   above the strip. A strip with no `settings` field gains the settings mark (28 px wider), so a host
   with a strip declares `settings` on its `LibKa0s icons:` line; a host's strip `tooltipPlace` stops
   placing and is deleted, and every strip passes `onClose` (the run's `AF-STRIP-*`). A suite that
   pinned strip literals or the hook re-pins them (the CHANGELOG's v1.107.0 block lists them).
   v1.108.0 (Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/`, LibKa0s#94, #97, #99,
   #100) adds no payload file, no `NEEDS_*` floor and kit revision 58. Seven majors move (Core 19.1,
   Widgets 30.3.7.16.3.8.8.6.1.2, Callout 5.6, WaypointArrow 3.3, Charts 3.2, Skin
   18.1.28.10.20.19.2.1.19.4.9, Options 38.5.46.3.7.2.9.17.3.1.4.20.13.7.5.8.7.12.1.1.1.4); Callout
   gains `FROM_SKIN`, `MEANING`, `FOLLOW_FROM`, `FollowKeys` and `MoveToSkin`, Widgets
   `OwnerWarnings`. **It changes defaults (LibKa0s#97):** every composed font, border and bar group,
   swatch and shadow starts on the skin, a `W.Bar`'s border and gloss, a Charts bar of data, the
   call-out's look and the waypoint arrow's text follow the skin, so a host's look moves from the
   re-vendor alone wherever it kept a Ka0s pick by leaving an option out; an owner-sanctioned
   override opts out (`fromSkin = false` and the per-part opt-outs). Kit revision 58's skin guards
   may turn a host's suite red, which is intended. The CHANGELOG's v1.108.0 block lists, per host,
   what each owes (the companions' AceDB defaults, one-time moves through `Skin.ResetToSkin` or
   `Callout:MoveToSkin`, re-pins), and each is a re-vendor smoke line.
   v1.109.0 (Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`, `FU-LK-*`) adds four payload files, no member,
   no `NEEDS_*` floor and kit revision 59 (a README-only count fix). The three band peels move code and nothing else:
   `CalloutRoute.lua` and `CalloutSound.lua` after `Callout.lua` (Callout 6.1.1.6), `OptionsComposeMaster.lua` after
   `OptionsCompose.lua` (OptionsCompose 21) and `SkinPaintNav.lua` after `SkinPaintControls.lua` (SkinPaintControls 20).
   Two comment-only bumps ride with them: `Compat.lua` 5 (Compat key 5) and `Sim.lua` 4 (Sim key 4.3.11.4), whose comments
   now cite the standard's forever-quirks-§4 for the Forever names entry v2.117.0 moved out of client-quirks-§5.
   `LibKa0s.xml` loads all four new files, so a host's TOC does not change. A host whose tests load library files by name (a
   `tests/loader.lua`, a fixture's file list) adds each new file directly after the file it was peeled from in the re-vendor
   commit: without them its call-outs have no `Get` / `Set` and no voice, its Options instance no `O.MasterControls`, and
   its tabs, nav items, drawers and list rows go unpainted. A suite pinning `Callout 5`, `OptionsCompose 20`,
   `SkinPaintControls 19`, `Compat 4`, `Sim 3` or `KIT_VERSION` 58 re-pins it. No Skin facade, major or instance member moves, no icon or
   sound is added, and nothing a player sees changes, so the re-vendor owes no smoke line of its own.
   v1.110.0 (LibKa0s#101, Ka0sAddonsCommonTasks `docs/2026-11-22-LIBKA0S_101_CONTAINER_READER/`) adds no payload file and
   no `NEEDS_*` floor, and moves the kit to revision 60. `Compat.lua` moves to minor 6 (Compat key 6): the major gains
   `ContainerGroups`, `CONTAINER_PATTERNS_BY_CLIENT`, `CanViewCharacterBank`, `NumPurchasedBankTabs`, `BankerKind` and
   `UnreadyBankContainers`, so a host whose gate runs `Kit.assertSurfaceParity` on `LibKa0s-Compat-1.0` wires the six or
   lists them in `ignore`, and a suite pinning `Compat 5` re-pins it at 6. Kit revision 60's client profiles install
   `Enum.BagIndex`, `Enum.BankType` and `C_Bank.CanViewBank` only where the host's mock set and `_G` have none, so a
   host's own `tests/wow_mock.lua` build still wins; a suite pinning `KIT_VERSION` 59 re-pins it at 60. No Skin facade or
   instance member moves, no icon or sound is added, and nothing a player sees changes from the re-vendor alone. Bank
   Ledger, Loot History and Outfitter Reborn adopt the readers in the same run; the version 6 document's adoption notes
   say what each keeps (Loot History maps nil from `CanViewCharacterBank` to readable at the call site).
   v1.111.0 (Ka0sAddonsCommonTasks `docs/2026-11-23-STRIP_RIGHT_CLICK/`) adds no payload file, no member and no
   `NEEDS_*` floor, and leaves the kit at revision 60. `WidgetsDragHandle.lua` moves to minor 17 (Widgets key
   30.3.7.17.3.8.8.6.1.2): a strip that carries the settings mark and no `onRightClick` answers a right-click, on the
   strip and every mark, with the settings mark's own action, so a suite pinning `WidgetsDragHandle 16`, or no click
   registered on a strip with a gear, re-pins it. A host whose `onRightClick` opens another page than its gear (KickCD's
   cast-bar and icon-grid strips, Quick Comms' pad strip) drops it in the re-vendor commit, per WowAddonStandards
   v2.118.0's unlock-strip rule (anti-pattern #123); one whose `onRightClick` calls the gear's function (Aura Master,
   Range Master) may drop it as redundant. Each host's re-vendor owes one smoke line: a right-click on each unlock strip
   opens what its gear opens.
   v1.112.0 (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/`) adds no payload file and no `NEEDS_*` floor, and
   leaves the kit at revision 60. Core moves to minor 20 (key 20.1): `ClassColor` and `ResolveColor` take an optional
   `standIn`, and the lib-level `FollowColor` is new, so a host whose gate checks `Kit.assertSurfaceParity` on
   `LibKa0s-Core-1.0` wires it or lists it in `ignore`. Skin moves to 18.1.28.11.20.19.2.1.21.1.4.9 (SkinDefsOthers 11:
   High Contrast's HUD shadow 1, -1; SkinPaintControls 21: a disabled primary Button paints the plain `btn.*` box), so
   a suite pinning either re-pins it. Widgets moves to 30.3.7.17.3.8.8.7.2.2 (WidgetsHeader 2: `HeaderButtons`'
   `companion = true`; WidgetsCopyWindow 7: the copy window is a companion, its settings mark gone) and IconBrowser to
   1.3.2. A host suite that clicked the copy window's settings mark drops that case. Per WowAddonStandards v2.119.0
   (anti-patterns #124, #125), each host's companion windows move to `companion = true` in the re-vendor commit, and
   its class-color ladders follow class, then skin, then swatch, with `standIn = "player"` in a preview.
   v1.113.0 (Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md`, round 2) adds no payload file
   and no `NEEDS_*` floor, and leaves the kit at revision 60. Sim moves to minor 5 (key 5.3.11.4): every successful
   `sim:Start` shows the step panel (headless sessions excepted), and the lib-level `SampleCrowd` and `CROWD_MAX` are
   new, so a host stub of the Sim library table adds both and a suite pinning `Sim 4` re-pins it at 5. Widgets moves to
   30.4.7.17.3.8.8.7.2.2 (WidgetsDropdown 4: an owned menu's selected row is Ka0s Default's gold in every skin, the
   skin's `menu.textSel` only where the gold stands under 20 CIEDE2000 off `menu.text`, which no shipped skin does; a
   ticked `W.ContextMenu` row paints selected; `W.SelectedColor(owner)` answers that color for a host's own menu), so a
   suite pinning an owned selection at the skin's `menu.textSel` or a ticked row's plain color re-pins it at the gold. Per WowAddonStandards v2.120.0 (anti-patterns #126 to
   #128), each host drops any hide of the panel after a start, draws its own menus' selections apart, and moves every
   named sample person onto `Sim.Sample` and `Sim.SampleCrowd` (LibKa0s#104), each a re-vendor smoke line.
   v1.114.0 (Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`) adds one payload file, `ForeverDB.lua` (the
   new `LibKa0s-ForeverDB-1.0`, loaded by `LibKa0s.xml` directly after `Item.lua`), and no `NEEDS_*` floor, so a host
   whose tests load library files by name and reach for the major adds it after `Item.lua` in the re-vendor commit; a
   host that does not adopt it owes no loader line. `DebugLogDiagnostics.lua` moves to minor 12 (the report names
   ForeverDB and prints one `ForeverDB:` identity line, no member change), so a host suite that pins
   `DebugLogDiagnostics 11` re-pins it at 12. The kit moves to revision 62: revision 61's opt-in
   `tests/_kit/mock_foreverdb.lua`, and `client_globals_forever.lua` regenerated at Ketho's `forever` `e230342` (17 names
   added, 3 removed, none called by any consumer), which a consumer's whole-folder re-vendor of `tests/_kit/` carries; a
   suite pinning `KIT_VERSION` re-pins it at 62. Per WowAddonStandards v2.121.0 (clients-§11), a host that adopts the
   major lists ForeverDB in `## OptionalDeps` only and gates the feature on Forever.
   v1.115.0 (Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH/`) adds no payload file and no `NEEDS_*` floor.
   `ForeverDB.lua` moves to minor 2 (key 2): `SearchItems`, `QuestsForItem`, `RewardFrom`, `StartsQuest` and
   `SkinnedFrom` are new, every minor 1 member unchanged, so a host stub of the ForeverDB library table adds the five
   (four answering `{}`, `StartsQuest` nil) and a suite pinning `ForeverDB 1` or the member list re-pins it. The kit
   moves to revision 63 (`mock_foreverdb.lua`'s fixture gains invented `qx`, `rew`, `start` and `skin` rows, five
   items and two quests; every earlier row unchanged), which a whole-folder re-vendor of `tests/_kit/` carries; a suite
   pinning `KIT_VERSION` re-pins it at 63, and one counting the fixture's items or quests re-counts them. Consumers:
   only Drop Watcher re-vendors in that run and calls the new members; Loot History and Bank Ledger remove their
   ForeverDB features there and leave the major's Consumers row, which now names Drop Watcher, Character Ledger and
   Outfitter Reborn.
   v1.116.0 (Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_FEEDBACK/`) adds no payload file and no `NEEDS_*`
   floor. `ForeverDB.lua` moves to minor 3 (key 3): `Object` is new (an object's `{ id, name }`, or nil), every minor 2
   member unchanged, so a host stub of the ForeverDB library table adds `Object` answering nil and a suite pinning
   `ForeverDB 2` or the member list re-pins it. The kit moves to revision 64 (`mock_foreverdb.lua`'s fixture gains
   invented `obj` rows, two sharing a name, one nameless and one not a table, the item that drops from them and two
   spots; every earlier row unchanged), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning
   `KIT_VERSION` re-pins it at 64, and one counting the fixture's items or objects re-counts them. Consumers: only
   Drop Watcher re-vendors in that run and calls `Object`; Character Ledger and Outfitter Reborn remove their ForeverDB
   reads there without re-vendoring and leave the major's Consumers row, which now names Drop Watcher alone.
   v1.117.0 (Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_ROUND3/`) adds no payload file and no `NEEDS_*`
   floor. `ForeverDB.lua` moves to minor 4 (key 4): `WorldToMap`, `VendorPriceAt`, `FullStatus`, `LoadFull` and
   `FullCost` are new; `Spots` gains a second return (its origin, `"spz"`, `"spm"` or `"spw"`) and answers sources
   minor 3 had no spot for, from ForeverDB_Full's `spz` once a host loads it and from the base `spw` world
   coordinates; `VendorPrice` can answer a lower price, from `vendx`; `Status()` gains `full` and `fullCost`. A host
   stub of the ForeverDB library table adds the five new members and a suite pinning `ForeverDB 3` or the member
   list re-pins it. The kit moves to revision 65 (`mock_foreverdb.lua`'s fixture gains an invented continent in
   `umaa` with `zbord` zones, `spw` rows, a `vendx` price and a ForeverDB_Full fake behind `opts.full`; every earlier
   row unchanged, `meta.counts.npc` 5), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning
   `KIT_VERSION` re-pins it at 65, and one counting the fixture's creatures re-counts them. Consumers: only Drop
   Watcher re-vendors in that run; it calls `LoadFull` under its own policy (never from a tooltip, never in combat),
   `VendorPriceAt` and `Spots`' origin, and clears its cached spots when ForeverDB_Full loads.
   v1.118.0 (Ka0sAddonsCommonTasks `docs/2026-11-26-OWNER_FEEDBACK_ROUND4/`, `R4-LK-01`) adds one payload file pair,
   `media/icons/dash.tga` and `media/icons/CREDITS.txt`, and no `NEEDS_*` floor. `Media.lua` moves to minor 14 (key
   14.1): `ICONS` gains `dash`, its 114th name, drawn by `tools/artwork/dash_icon.py` (MIT, the library's own art);
   no name moves and no signature changes. A suite counting the unprefixed (Open Iconic folder) names counts 225, and
   one pinning `Media 13` re-pins it. The kit stays at revision 65. The pruned icon folder carries the new files only
   for a host whose `LibKa0s icons:` line declares an unprefixed icon (`CREDITS.txt` rides with that folder's
   license) or `dash` itself. Consumers: only Drop Watcher re-vendors in that run, and declares and draws `dash`.
   v1.119.0 (Ka0s Drop Watcher's plan `docs/superpowers/plans/2026-11-27-itemsearch-split.md`, DropWatcher#19) adds
   eleven payload files, the new `LibKa0s-Verdict-1.0` (`Verdict.lua` and its ten secondaries, loaded by `LibKa0s.xml`
   directly after `ForeverDB.lua`, in the order the Verdict row of `tests/majors.lua` names), and no `NEEDS_*` floor,
   so a host whose tests load library files by name and reach for the major adds the eleven after `ForeverDB.lua` in
   the re-vendor commit; a host that does not adopt it owes no loader line. `DebugLogDiagnostics.lua` moves to minor
   13 (the report names Verdict, no member change), so a host suite that pins `DebugLogDiagnostics 12` re-pins it at
   13. The kit moves to revision 66 (`run-automated-tests.sh` runs a library checked out as a `git worktree`,
   named by its repository), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning
   `KIT_VERSION` re-pins it at 66. Consumers: Drop Watcher re-vendors in that run and moves its verdict engine onto
   one `New(host)` instance (deleting its own copies of the moved files), and Ka0s Item Search, new in that run,
   vendors it from its first commit with `client = "forever"`; each drops the Comparison section in through
   `Settings.Section` and adds the import's "no stat" line to its locale.
   v1.120.0 (Ka0s Drop Watcher's plan `docs/superpowers/plans/2026-11-28-issue-fixes.md`, LibKa0s#107, #108, #109,
   #110 and #111) adds no payload file and no `NEEDS_*` floor. `Verdict.lua` moves to minor 3 and `VerdictGear.lua`
   and `VerdictSettings.lua` to minor 2 (key 3.1.1.1.1.1.1.1.1.2.2): `v:StandUp{ lazy = true }` registers the events
   and leaves the first gear read to the first ask, with no `onChange("gear")` for it; `v.R` holds a forwarder per
   read, so `host.reads` names only the reads the host answers itself, and a member is no longer `rawequal` to the
   host's or the library's function, so a suite comparing identities compares answers; the weight slider runs
   -5..20 and stretches to a stored weight (`Settings.WeightRange`). `Sim.lua` moves to minor 6 (key 6.3.11.4):
   `Sim:Cover(seam, tbl, opts)`, lib-level, so no host's seam stub changes. A host suite pinning `Verdict 1`,
   `VerdictGear 1`, `VerdictSettings 1` or `Sim 5` re-pins. The kit moves to revision 67 (`vendor_sync.lua` skips,
   naming the reason, a provenance tag the sibling cannot resolve, where 66 failed; a resolved tag that differs
   still fails), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning `KIT_VERSION` re-pins it
   at 67, and a consumer's pre-tag shim around the vendor-sync gate can be deleted. `tools/seeds/classseeds.py`
   takes Drop Watcher's class-list seed contract, beside `VerdictClassData.lua`, with no payload change.
   Consumers: Drop Watcher and Ka0s Item Search re-vendor in that run and stand their instance up lazily; Drop
   Watcher hands over `PlayerRole` alone and covers the instance's reads with `Sim:Cover`, and drops its class-list
   seed half; Item Search hands over no read.
   v1.121.0 (Ka0s Loot History #38, its plan `docs/superpowers/plans/2026-11-27-tooltip-toasts-farm.md`) adds
   four payload files, the new `LibKa0s-Feed-1.0` (`Feed.lua`, `FeedModel.lua`, `FeedRow.lua` and `FeedInput.lua`,
   loaded by `LibKa0s.xml` directly after `Toast.lua`, in the order the Feed row of `tests/majors.lua` names), and no
   `NEEDS_*` floor, so a host whose tests load library files by name and reach for the major adds the four after
   `Toast.lua` in the re-vendor commit; a host that does not adopt it owes no loader line. `DebugLogDiagnostics.lua`
   moves to minor 14 (the report names Feed, no member change), so a host suite that pins `DebugLogDiagnostics 13`
   re-pins it at 14. The kit stays at revision 67. Consumers: Loot History re-vendors in that run and draws its toast
   feeds through one `Feed:New(d)` each (`core/FeedSetup.lua`, `NS.NewFeed`, with `NS.FeedStub` as the degraded answer).
   v1.122.0 (Ka0s Loot History's feedback round of 2026-11-29: F10, F11, F17, F25) moves three Feed files and no other: `FeedModel.lua` to minor 3 (`PlaceFromRect`, the countdown bar's style keys), `FeedRow.lua` to minor 3 (the bar's height, edge, side, direction and track; a part's own text style; parts that fit their line) and `FeedInput.lua` to minor 2 (a drop goes to the nearest slot, `onMoved(x, y, slot)`, the handle docked away from the growth at the toasts' width, `d.onAnchorClick`), all additive; the kit stays at revision 67. A host that does not draw a feed owes nothing but the copy. **Consumers: Loot History re-vendors in that run. The other consumers are NOT re-vendored with this release, on the owner's ruling of 2026-11-30**, since only Loot History draws a feed and theirs would be a byte refresh of three files they never load; their re-vendor rides on the next release that touches a file they use, and is tracked in this repo's issue store.
   v1.123.0 (LibKa0s issues #112 to #125, Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`) moves Core (CorePixel 2), DebugLog (DebugLogDiagnostics 15), Feed (Feed 2, FeedModel 4), IconBrowser (IconBrowser 3), Options (Options 39, OptionsSwitch 2, the new `OptionsIconChooser.lua` 1), Tooltip (2), Widgets (Widgets 31, WidgetsDragHandle 18, WidgetsHeader 3, the new `WidgetsDragPlace.lua` 1) and adds the major `LibKa0s-TooltipBlock-1.0` (`TooltipBlock.lua` 1, after `Tooltip.lua`), all additive, no `NEEDS_*` floor; the kit moves to revision 68. **Consumers are NOT re-vendored with this release**: the owner re-vendors after it. Each re-vendor adds the kit suite entry `{ name = "test_toc_paths", dir = "tests/_kit/" }`, loads the three new files where its tests name library files, re-pins any exact minor pin, and Bank Ledger (`BankLedger.toc:64`) and Panel Master (`PanelMaster.toc:77`) first fix a TOC comment naming the retired `modules/DebugLog.lua`, which the new gate fails; the version's `CHANGELOG.md` block lists the rest.
   v1.124.0 (Ka0s Loot History's feedback round 2: F31, F32, F34, F38/F39, rebased onto v1.123.0 by the owner's ruling F40) moves `LibKa0s-Feed-1.0` to key 3.5.4.1.2.1 (Feed 3, FeedModel 5: exit animations, `motion.exit`/`exitTime`; FeedRow 4: the countdown bar's height in UI units snapped to whole pixels; FeedRowFit 1 and FeedPreview 1, new files loaded after FeedRow and FeedInput, `Feed.PreviewRow`) and `OptionsTabs` to 18 (`O.PageBanner` holds four acts), all additive; the kit stays at revision 68. A host whose tests load library files by name adds `FeedRowFit.lua` after `FeedRow.lua` and `FeedPreview.lua` after `FeedInput.lua`; a host pinning FeedModel 4, FeedRow 3 or OptionsTabs 17 re-pins. **Consumers: Loot History re-vendors in that run; the other consumers re-vendor with their own next re-vendor (LibKa0s#126), as at v1.122.0.**
   v1.125.0 (Ka0s Loot History's feedback round 3, its issue #43: F45, F47, F48) moves `LibKa0s-Feed-1.0` to key 4.7.6.3.3.3 (FeedModel 7, FeedRow 6, FeedRowFit 3, FeedPreview 3: `layout.countEdge`, the count at the title line's corner; `style.iconZoom`, `iconAlpha` and the icon's own edge off the skin, `iconBorderFromSkin`/`iconBorderStyle`/`iconBorderSize`/`iconBorderColor` and a row's `spec.iconBorderColor`; `style.barAlpha` in every color mode), all additive, no member change; the kit stays at revision 68. A host pinning FeedModel 6, FeedRow 5, FeedRowFit 2 or FeedPreview 2 re-pins. **Consumers: Loot History re-vendors in that run; the other consumers re-vendor with their own next re-vendor (LibKa0s#126).**
   v1.126.0 (Ka0s Loot History's feedback round 4, its issue #45: F50 and the toasts over its own windows) moves `LibKa0s-Widgets-1.0` to key 31.4.7.18.3.8.8.7.4.2.2 (WidgetsHeader 4: a mark's rest tint, `btn:SetTint(token)` and `btn:GetTint()`) and `LibKa0s-Feed-1.0` to key 5.7.6.3.3.3 (Feed 5: `d.strata`, the container's strata, default `STRATA` HIGH), all additive, no lib-level member change; the kit stays at revision 68. A host pinning WidgetsHeader 3 or Feed 4 re-pins; a host's header-mark stub gains `SetTint`/`GetTint` only if its suite reaches for them. **Consumers: Loot History re-vendors in that run; the other consumers re-vendor with their own next re-vendor (LibKa0s#126).**
   v1.127.0 (Ka0s TradeCraft's plan, Task 0a, M0a) adds no payload file and no `NEEDS_*` floor. `ForeverDB.lua` moves to minor 5 (key 5): no member is added or removed and no signature moves; while ForeverDB_Full is loaded `ItemSources`, `SkinnedFrom`, `VendorPrice` and `VendorPriceAt` read Full's uncapped rows where Full has one, `ItemSources` gains `origin` (`"full"` or `"base"`) and `vendorInfo` (each vendor's `{ id, limited, stock, price }`, from `vendx`'s stock, beside `vendors`, which keeps its id form), and `Status()` gains `sources`. A suite pinning `ForeverDB 4` re-pins it. The kit moves to revision 69 (`mock_foreverdb.lua`'s fixture gains an invented ore and ForeverDB_Full source rows for it and the leather; every earlier row unchanged, `meta.counts.item` 10), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning `KIT_VERSION` re-pins it at 69, and one counting the fixture's items re-counts them. **Consumers: Ka0s TradeCraft vendors it new in its own scaffold; Drop Watcher and Ka0s Item Search see more sources once ForeverDB_Full loads, and re-vendor with their own next re-vendor.**
   v1.127.0's Task 0b (Ka0s TradeCraft M0b, the same release) adds the major `LibKa0s-Recipes-1.0` (`Recipes.lua` 1, `RecipesForever.lua` 1, `GatherNodes.lua` 1, loaded after `ForeverDB.lua`, its key 1.1.1; `RecipesForever.lua` is generated by `tools/seeds/recipes.py`, and its `DATA_MINOR` is raised by `recipes.py apply` whenever the regenerated bytes change, so a re-frozen table is a new minor and a release like any other) and moves `DebugLogDiagnostics.lua` to 16 (the identity header names Recipes; key 23.16.1.5), all additive, no `NEEDS_*` floor. A host whose tests load library files by name adds the three files after `ForeverDB.lua`; a suite pinning `DebugLogDiagnostics 15` re-pins it. The kit moves to revision 70 (`mock_recipes.lua`, opt-in), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning `KIT_VERSION` re-pins it at 70. **Consumers: Ka0s TradeCraft vendors it new in its own scaffold; Ka0s Item Search keeps its own copy of the table until it adopts the major (an issue on Item Search).**
   v1.128.0 (Ka0s Loot History's open items after #48/#44/#40, its plan task K1) adds no payload file and no `NEEDS_*` floor. `LibKa0s-Feed-1.0` moves to key 5.8.7.3.3.3 (FeedModel 8, FeedRow 7: `style.glowThickness`, whole UI units 1..4, default 2, and `style.glowIntensity`, the breath's peak alpha, default 0.7, both defaulting to the old glow), all additive, no member change. A host pinning FeedModel 7 or FeedRow 6 re-pins. The kit moves to revision 71 (`Kit.run{ afterSuite = fn }`, called after each suite's last case and before the leak gate measures it; each case's body dropped once it has run), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning `KIT_VERSION` re-pins it at 71, and a host that wrapped `Kit.test` or read `Kit.__tests()` to release a finished suite moves that into `afterSuite`. **Consumers: Loot History re-vendors in that run (its `tests/suite_release.lua` moves to the hook, its toast glow to 1 UI unit at a 0.4 peak); the other consumers re-vendor with their own next re-vendor (LibKa0s#126).**
   v1.129.0 (the 2026-12-08 collection sweep, milestone M3) opens with `LKA-7`, lint only: seventeen payload files name an unread receiver `_` (`function lib.New(_, d)`), each one minor, moving the keys of `Core`, `Lifecycle`, `Bus`, `Schema`, `Verdict`, `Charts`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser` and `Perf` with no member, signature or floor change, and the kit moves to revision 72 (five fake methods, the same rename). A host pinning any of those minors, or `KIT_VERSION` at 71, re-pins; a host calls every function as before, with a colon. `LK-128` (LibKa0s#128) peels `IB.FALLBACK_ICON`, `IB.Resolve` and `IB.Lease`, unchanged, out of `IconBrowser.lua` into the new `IconBrowserLease.lua` (minor 1, paired on the IconBrowser shell), so the IconBrowser key is **1.3.4.1**; no member moves, but a host harness that hand-types the library's file list adds `IconBrowserLease.lua` after `IconBrowser.lua`, and one that pins `MODULES` re-pins. The rest of the release is additive and opt-in, each item's *What a consumer owes* in the v1.129.0 `CHANGELOG.md` block naming its M6 adopters: `Core.PixelStop` and Footer's `pixelStopAt` (CorePixel 3, Widgets 32), `place.width` (WidgetsDragPlace 3), `O.TextRow`'s `gapBelow` and function tooltips (OptionsWidgets 47; VerdictSettings 3, CalloutSettings 7 and OptionsAppearance 8 draw their own flush notes with it), `lib.CreateMediaPicker` (OptionsMedia 5), `O.SkinNoticeArm` (OptionsSkinPickerQueue 2), `req.fileIdOnly` and the pool-safe swatch picker (IconBrowser 4, OptionsIconChooser 2), Slash's `isPerfHeld`, Sim's `panel.onShown` and `panel.close` (Sim 7, SimPanel 12, SimPanelRender 5), DebugLog's `unchangedSuffix` (DebugLogGates 2), `Skin.Escape`, and the new `LibKa0s-Export-1.0` (`Export.lua` and `ExportWindow.lua`, key 1.1, loaded after `WidgetsDragPlace.lua`, so a harness that hand-types the library's file list adds both). Four fixes owe nothing but a re-pin: TooltipBlock 2 (`LineFont` reads each font once), ForeverDB 6 (`Available()` answers `false, "combat"` in combat, never kept, so a host reading every non-true answer as absent for the session reads it as ask-again), Recipes 2 (a fresh empty table per answer; compare `#t == 0`, never identity) and FeedRow 8 (no glow corner lit twice; a zero `glowIntensity` sleeps), with Toast 5 reading a secret size first. One Skin member is new, `Escape`, in the Skin manifest, so a host whose Skin degradation facade answers `Kit.assertSurfaceParity` adds an `Escape` stub (answering `tostring(text)` is enough) in its re-vendor commit; no `NEEDS_*` floor rises, and the kit is at revision 72. **Consumers: every consumer re-vendors in the sweep's M6.**
   v1.130.0 (the 2026-12-09 addon polish, its LG work list, released with WowAddonStandards v2.129.0) adds no payload file, no major and no `NEEDS_*` floor, so a harness that hand-types the library's file list needs no new line. Four keys move: `LibKa0s-Options-1.0` to **41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.12.2.1.2.5.2** (Options 41: `O.RefuseInCombat`, an alias of `O.__combatRefused`; OptionsWidgets 48: `O.Section`'s `opts.parent`; OptionsFlow 4: a no-subgroup row after a subsection is reported through `geterrorhandler`, so a page carrying one raises a Lua error report until its row is fixed; OptionsHeader 2: `O.PageHeader{ layout }`; OptionsCompose 22: composers' `needs` and the skin tooltips naming *the General page > Skin*; OptionsComposeMaster 2: the composed *Test mode* row declares `default = false`), `LibKa0s-Sim-1.0` to **8.3.13.6** (Sim 8, SimPanel 13, SimPanelRender 6: `d.panel.close = "session"`), `LibKa0s-Callout-1.0` to **8.1.1.7** (Callout 8: the tag line, `Stats().tag`) and `LibKa0s-WaypointArrow-1.0` to **4.3** (WaypointArrow 4: `d.sampleStrip`, with the instance member `SampleStrip()`, so a stub of the arrow instance gains it). The Sim 7.3.12.5 document was corrected in place to preview-mode's host contract (no minor). No Skin facade or lib-level member moves on any other major. The kit moves to revision 73 (`Kit.installSecretValue(env)` on the mock table, `Kit.installSecretType(env)`, `Kit.expose` publishing the secret simulator, and the prose gate skipping `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/`), which a whole-folder re-vendor of `tests/_kit/` carries; a suite pinning `KIT_VERSION` 72, or any moved minor, re-pins. Each item's *What a consumer owes* in the v1.130.0 `CHANGELOG.md` block names its adopters from the gap's consumer list in Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/GAPS.md`. **Consumers: every Ka0s addon re-vendors in that run's P4 follow-up.**
   v1.130.1 (KickCD's side finding KC-AT-1 of the 2026-12-09 addon polish, a patch) moves the test kit alone, to revision 74, and no LibStub minor, payload file, major or `NEEDS_*` floor: `run-automated-tests.sh`'s perf suite counts and tables a scenario row wider than five columns when every field after the iteration count is a number, and a five-column table renders as before. A whole-folder re-vendor of `tests/_kit/` carries it; a suite pinning `KIT_VERSION` 73 re-pins 74, and KickCD's next run records its seven `book/iter` scenarios with no change to its `tests/perf.lua`.
   v1.131.0 (the library half of the 2026-12-10 perf findings remediation, with the owner's first-run defaults ruling) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision 74. Three keys move: `LibKa0s-Perf-1.0` to **18.1.1.14** (Perf 18: an empty bucket table prints `(no bucket fired)` under its header), `LibKa0s-TooltipBlock-1.0` to **3** (`block:Guard` passes `perf.Note` a third argument, the new optional `spec.perfParent` or `false`, observed at top level; a host whose block runs inside one of its own buckets must name it) and `LibKa0s-Options-1.0` to **41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2** (OptionsSkinPicker 13, OptionsSkinPickerQueue 3: a player's close of the skin picker settles a store holding no skin on `Skin:DefaultSkin()`, applied and stored, after combat when closed in it). No member moves. A host pinning Perf 17, TooltipBlock 2, OptionsSkinPicker 12 or OptionsSkinPickerQueue 2 re-pins; a host suite pinning an empty capture's report line count counts one more.
   v1.132.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, released with WowAddonStandards v2.131.1) adds one payload file, `WidgetsFramePick.lua` (minor 1, paired on the Widgets shell and loaded by `LibKa0s.xml` directly after `WidgetsDragPlace.lua`), no major and no `NEEDS_*` floor, and moves the kit to revision 75. Five keys move: `LibKa0s-Options-1.0` to **41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.8.13.3.1.2.5.2** (OptionsTabs 19: a tab spec's `muted`; OptionsComposeMaster 3: the *Lock frame* preview sentence names the player's own content), `LibKa0s-Widgets-1.0` to **32.4.7.19.3.8.8.8.5.2.3.1** (WidgetsHeader 5: `HeaderButtons`' `spec.minimize` and `W.Fold`; WidgetsFramePick 1: `FramePick`, `FramePickTarget`, `FramePickStop`, `FramePickActive`, `MouseFocus`, `ResolveFrame`, `FRAME_PICK`, `FRAME_PICK_STRINGS`, `ANCHOR_POINTS`, `ANCHOR_POINT_LABELS`), `LibKa0s-Skin-1.0` to **19.1.28.11.20.19.2.1.21.1.5.10** (SkinEUI 5: `S.Checkbox` hands EllesmereUI `borderInset` and `hover`), `LibKa0s-Sim-1.0` to **9.3.13.7** (Sim 9: `SAMPLE_YOU`, `SampleYou`, `SampleYouAs`) and `LibKa0s-Perf-1.0` to **19.1.1.14** (Perf 19: `context.client` and the Forever identity, a leading `client:` context line). No Skin facade or instance member moves. A host whose tests load library files by name adds `WidgetsFramePick.lua` after `WidgetsDragPlace.lua`; a host that stubs the Widgets table by name adds `Fold` and the ten frame-pick members, and one that stubs the Sim table adds the three sample-you members. A suite pinning `OptionsTabs 18`, `OptionsComposeMaster 2`, `WidgetsHeader 4`, `SkinEUI 4`, `Sim 8`, `Perf 18` or `KIT_VERSION` 74 re-pins; one counting a Perf report's context lines counts one more, and one comparing the `lockIsPreview` tooltip byte for byte re-pins the sentence. Kit revision 75 adds `Kit.guardRealName`, `Kit.assertNoRealName` and `Kit.REAL_NAME`, which a whole-folder re-vendor of `tests/_kit/` carries. Each item's *What a consumer owes* in the v1.132.0 `CHANGELOG.md` block names its adopters (Multi Meters for the fold, Aura Master, AbsorbTracker and Panel Master for the frame picker, PrettyChat for the muted tab, Drop Watcher, Party Frame Enhanced and Multi Meters for the sample you).
   v1.133.0 (the library half of the M6 minimize rollout, Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/M6_MINIMIZE_ROLLOUT.md` ruling D9, released with WowAddonStandards v2.132.0) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision 75. One key moves: `LibKa0s-DebugLog-1.0` to **24.17.2.6** (DebugLogWindow 6: the debug console carries the stock minimize mark between Clear and settings and folds to its title bar for the session; `f.fold` and `f.minimizeButton`). No lib-level, Skin facade or instance member moves, and a harness that loads library files by name needs no new line. A suite pinning `DebugLogWindow 5` re-pins 6, and one pinning the console's `titleBarOffsets`, title-bar order or minimum width re-pins them one slot further in (Ka0s Bank Ledger's and Ka0s Panel Master's `tests/test_libka0s.lua`, Ka0s Loot History's `tests/test_libka0s_releases.lua`). Nothing to adopt: every console carries the mark from the re-vendor on.
   v1.134.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/`: the window fade, LibKa0s#98, and the fold's mode marker) adds one payload file, `WidgetsFade.lua` (minor 1, paired on the Widgets shell and loaded by `LibKa0s.xml` directly after `WidgetsFramePick.lua`), no major and no `NEEDS_*` floor, and the kit moves to revision 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`, so every fade completes inside its call headless). A harness that loads library files by name adds `WidgetsFade.lua` after `WidgetsFramePick.lua`. Eight keys move: `LibKa0s-Widgets-1.0` to **32.4.7.19.3.8.8.9.6.2.3.1.1** (WidgetsCopyWindow 9, WidgetsHeader 6: `W.Fold`'s `spec.marker`, WidgetsFade 1: `W.Fader`, `W.FadeShow`/`FadeHide`/`FadeSetShown`/`FadeToggle`/`FadeShown`/`FadeIsFading`/`FaderOf`, `W.RegisterFade`, `W.FadeConfig`, `W.FADE_DEFAULTS`, `W.FADE` and the headless `W.FadeMode`/`FadeStep`/`FadeFinish`/`FadeActive`), `LibKa0s-Options-1.0` to **41.5.48.4.7.2.9.19.3.2.4.22.3.13.7.5.8.9.14.3.1.2.5.2** (OptionsAppearance 9: `O.FadeRows`, `lib.FadeRows`, `lib.FadeDefaults`, `lib.WINDOW_STRINGS`; OptionsSkinPicker 14), `LibKa0s-DebugLog-1.0` to **25.17.2.6**, `LibKa0s-Export-1.0` to **1.2**, `LibKa0s-Perf-1.0` to **19.1.1.15**, `LibKa0s-Sim-1.0` to **9.3.13.8**, `LibKa0s-IconBrowser-1.0` to **1.3.5.1** and `LibKa0s-WaypointArrow-1.0` to **5.3**, each because its window now routes through the fader. A host's stub of the Widgets or Options library table adds the new members; no Skin facade member moves. A suite that pins `KIT_VERSION` 75 re-pins 76, and one that pins a moved minor re-pins it. Nothing to adopt for the library's own windows, which fade with the defaults from the re-vendor on; the host's own toggle, `O.FadeRows` on its General > Window tab, its own windows routed through `W.FadeShow`/`W.FadeHide`, and `spec.marker` in place of a hand-built folded mode word are adoption.
   v1.135.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/`, `R8B-LK1`: the owner's ruling of 2026-12-16 that a locked window hides its resize grip) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision 76, so a harness that loads library files by name needs no new line. Three keys move: `LibKa0s-Core-1.0` to **22.3** (Core 22: `MakeResizable`'s `opts.isLocked`, a locked grip hidden and its press refused; `grip:Sync()`, `grip:IsLocked()` and the lib-level `SyncResizeGrips([owner])`), `LibKa0s-Widgets-1.0` to **33.4.7.19.3.8.8.9.7.2.3.1.1** (Widgets 33: `Footer`'s right inset follows its resize grip's shown state; WidgetsHeader 7: `Fold` with no `gripShown` keeps a locked Core 22 grip hidden on expand and writes `grip.__folded`) and `LibKa0s-Options-1.0` to **41.5.48.4.7.2.9.19.3.2.4.22.4.13.7.5.8.9.14.3.1.2.5.2** (OptionsComposeMaster 4: *Lock frame*'s plain tooltip reads "Stop the frame being dragged or resized."). A host stub of the Core library table that answers `Kit.assertSurfaceParity` adds `SyncResizeGrips`; no Skin facade or instance member moves. A suite pinning `Core` 21, `Widgets` 32, `WidgetsHeader` 6, `OptionsComposeMaster` 3 or the old *Lock frame* sentence re-pins. Nothing changes for a host that passes no `isLocked`, except that a `Footer` whose grip the host hides by hand now gives the grip's corner back while it is hidden. Adoption (every roster host with a lockable, resizable window, WowAddonStandards' rule from the release that follows this one): pass `isLocked`, call `grip:Sync()` or `Core.SyncResizeGrips(<addon folder>)` from the lock's reaction, and delete the host's own grip `SetShown` writers and any `gripShown` that only mirrored the lock.
   v1.136.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-18-NPC_SEARCH/`, NPC Search, ItemSearch#10, item `NS-LK-01`) adds one payload file, `ForeverDBCreatures.lua` (`CREATURES_MINOR` 1, paired on the ForeverDB shell and loaded by `LibKa0s.xml` directly after `ForeverDB.lua`), no major and no `NEEDS_*` floor, and moves the kit to revision 77 (`mock_foreverdb.lua`'s fixture gains invented rows for every table the creature lookups read; every earlier answer is unchanged). One key moves: `LibKa0s-ForeverDB-1.0` to **7.1** (ForeverDB 7: no public member, the private `lib.__fdbKit` readers; ForeverDBCreatures 1: `DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`, `SearchNPCs`, `SearchQuests`, `Services`, `Rare`, `Money`, `ItemPrice`, `Trains`, `QuestInfo`, `PrepareIndexes`, `PrepareIndexesStep` and `IndexStatus`). A harness that loads library files by name and reaches for the creature lookups adds `ForeverDBCreatures.lua` after `ForeverDB.lua`; one that does not owes no loader line. A host stub of the ForeverDB library table that answers `Kit.assertSurfaceParity` adds the fifteen members; no Skin facade or instance member moves. A suite pinning `ForeverDB` 6 or `KIT_VERSION` 76 re-pins 7 or 77. Nothing changes for a host that calls none of the new members. Adoption is Ka0s Item Search's NPC Search (`NS-IS-*` of the same bundle).
   v1.137.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`, LibKa0s#146 to #150 and #152, items `PL-LK-146` to `PL-LK-KIT`, `PL-LK-R`, and the M2b library round `PL-LK-X1` to `PL-LK-X13`) adds five payload files and one major, and no `NEEDS_*` floor: `Stepper.lua` (the new major `LibKa0s-Stepper-1.0`, minor 1, loaded directly after `Lifecycle.lua`), `WidgetsSearchBox.lua` (`SEARCH_MINOR` 1, after `WidgetsFade.lua`: `W.SearchBox` peeled out of `Widgets.lua` unchanged, plus its clear mark), `WidgetsLoading.lua` (`LOADING_MINOR` 1, after it), `WidgetsVirtualList.lua` (`VLIST_MINOR` 1, after that), `DebugLogTiming.lua` (`TIMING_MINOR` 1, after `DebugLogWindow.lua`) and `ForeverDBLoad.lua` (`LOAD_MINOR` 1, after `ForeverDBCreatures.lua`), each paired on its shell and loaded by `LibKa0s.xml`. Nine keys move or are new: `LibKa0s-ForeverDB-1.0` to **8.2.1** (ForeverDB 8: `vendorInfo`'s `limited`, `stock` and `restock` from `vlim` alone and the purchase stack as `stack`, a contract change under an unchanged signature that Ka0s TradeCraft's `unlimitedVendor` reads; ForeverDBCreatures 2: the stepped build's name-index sort and item -> quests index split across steps; ForeverDBLoad 1: `ScheduleLoad`, `RequestLoad`, `LoadMoment`, `LoadStats`, `LoadLine`, `LOAD_DELAY`), `LibKa0s-Widgets-1.0` to **34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1** (Widgets 34, WidgetsSearchBox 1: `box.clear`, `W.SEARCH_BOX`, `W.SEARCH_STRINGS`, the typing debounce `opts.debounce` and `W.SearchFlush`; WidgetsLoading 1: `W.LoadingState`, `LOADING_STRINGS`, `LOADING_STATE`; WidgetsVirtualList 1: `W.VirtualList`, `VIRTUAL_LIST`), `LibKa0s-DebugLog-1.0` to **26.18.2.6.1** (DebugLog 26, DebugLogDiagnostics 18: `Stepper` in the running-majors header and the `ForeverDB load:` line; DebugLogTiming 1: `D:OpenTimer`, `D:TimingNote`, `D:Timings`, `D.TimingSection`, `D:WatchLongFrames`, `FRAME_BUDGETS`), `LibKa0s-Verdict-1.0` to **4.1.1.1.1.1.1.1.3.4.3** (VerdictScore 3, VerdictGear 4: the judge keeps its scorer and candidate per snapshot), `LibKa0s-IconBrowser-1.0` to **2.3.6.1** (IconBrowserSources 2: `Sources.WarmSearch`; IconBrowser 6: the search box is the Widgets `SearchBox`, debounced, with its one clear mark, and a large tab's search text warmed a step at a time), `LibKa0s-Options-1.0` to **42.5.48.4.7.2.9.19.4.2.4.22.4.14.7.5.8.9.15.4.1.2.6.2** (Options 42: `ClearScroll` asks the tabbed page first, and a refresh sweep flags a hidden page dirty and renders it once on its next show, now stated; OptionsTabbed 4: kept tabs, `RenderTabbedSchema`'s opt-in `opts.keep`, `O.ViewSwitch`, `O.ForgetTabs`; OptionsScroll 14 and OptionsMedia 6: the font preload stepped from a show, and in idle time with `fontPreload = "idle"`; OptionsSkinPicker 15 and OptionsSkinPickerQueue 4: the skin list's rows made on its first open, the skin faces cached and warmed a step at a time, in idle time for a host that opts in with `skinPickerWarm = "idle"`), `LibKa0s-Skin-1.0` to **20.1.28.11.20.19.2.1.21.1.5.10** (Skin 20: `Skin:Repaint` paints the frames shown now and a hidden one as it next comes into view, through a child watcher frame; `Skin:PaintPending(owner[, frame])`), `LibKa0s-Feed-1.0` to **5.8.8.3.3.4** (FeedPreview 4: a preview repaint reuses its snapshot) and the new `LibKa0s-Stepper-1.0` at **1** (its idle queue, `Stepper.WhenIdle`, included). `DebugLogDiagnostics` 18 also carries the opt-in stepped report (`stepReports = true`, `D:CancelReport`), and ForeverDB 8's name searches keep only the best `limit` rows, with no member moved. The kit moves to revision **78** (`perf_budget.lua`, and the new kit suite `test_foreverdb_loads.lua` with `foreverdb_loads.lua`). A harness that loads library files by name adds `WidgetsSearchBox.lua` after `WidgetsFade.lua` where it builds a search box, `WidgetsLoading.lua` for a loading state, `WidgetsVirtualList.lua` for a virtual list, `DebugLogTiming.lua` after `DebugLogWindow.lua` for the open timer, `ForeverDBLoad.lua` after `ForeverDBCreatures.lua` for the scheduler, and `Stepper.lua` after `Lifecycle.lua`. **The re-vendor's `tests/run.lua` gains one kit suite row**, `{ name = "test_foreverdb_loads", dir = "tests/_kit/" }`, or the kit's suite inventory goes red; a host with an own ForeverDB `LoadAddOn` moves it to the library or records it in `tests/foreverdb_loads_allow.lua`. A host stub of the ForeverDB library table that answers `Kit.assertSurfaceParity` adds the six scheduler members, a degraded Options stub adds `ViewSwitch` and `ForgetTabs`, and a console degradation stub adds `CancelReport` (a no-op answering 0). A suite that types into a search box and asserts `onChange`'s effect at once runs its timers first (or passes `debounce = 0`): the default debounce is a contract change under `W.SearchBox`'s unchanged signature, so every host's `onChange` now waits 0.15 s after a typed key, and runs at once when the box lets go of the keys; one that reads a hidden frame's paint after a skin change fires its watcher's `OnShow` first (`Skin.__showWatch[frame]`, a child frame the kit does not fire) or calls `Skin:PaintPending`, and a host that measures text in a frame's own `OnShow` calls `Skin:PaintPending(owner, frame)` first; one that pins a long stepped report's chat line expects `REPORT_QUEUED`; one that reads the skin list's rows right after a picker show opens the list first. A suite pinning `ForeverDB` 7, `Widgets` 33, `IconBrowserSources` 1, `IconBrowser` 5, `DebugLog` 25, `DebugLogDiagnostics` 17, `VerdictGear` 3, `VerdictScore` 2, `Options` 41, `OptionsTabbed` 3, `OptionsScroll` 13, `OptionsMedia` 5, `OptionsSkinPicker` 14, `OptionsSkinPickerQueue` 3, `Skin` 19, `FeedPreview` 3 or `KIT_VERSION` 77 re-pins, an exact running-majors header expects `Stepper 1`, and a suite that changes a stand-in Pawn value for an item already judged calls `RefreshGear` between. Adoption is the rollout of the same bundle: every window search box drops its own clear control for the mark (none on a settings page), a build past 5 ms a frame steps through `Stepper`, a waiting view shows a `LoadingState`, a list that builds a frame per data row draws through `VirtualList`, each window open and transition is bracketed with `D:OpenTimer`, a tabbed settings page whose tabs redraw faithfully passes `keep` (and runs its own rail switch through `O.ViewSwitch`), every ForeverDB reader calls `ScheduleLoad` at `OnEnable` and `RequestLoad` in place of its own load, a host's Options descriptor passes `fontPreload = "idle"` (and `skinPickerWarm = "idle"` where it shows the first-run picker), a console whose reports run past 100 lines passes `stepReports = true`, and each host's `tests/perf.lua` checks its windows through `perf_budget.lua`.
   v1.138.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`: the icon crop at 0.08, LibKa0s#140 to #143 and #153 to #162, items `IR-LK-ICON` to `IR-LK-162` and the review fixes `IR-LK-REV`) adds six payload files and no major, and no `NEEDS_*` floor: `CoreIcon.lua` (`ICON_MINOR` 1, after `CorePixel.lua`), `TooltipBlockRoles.lua` (`ROLES_MINOR` 1, after `TooltipBlock.lua`), `WaypointArrowProvider.lua` (`PROVIDER_MINOR` 1, after `WaypointArrowSettings.lua`), `SkinPaintTitle.lua` (`TITLE_MINOR` 1, after `SkinPaintExtras.lua`), `WidgetsReorderPool.lua` (`POOL_MINOR` 1, after `WidgetsVirtualList.lua`) and `WidgetsVirtualBand.lua` (`BAND_MINOR` 1, after it), each paired on its shell and loaded by `LibKa0s.xml`. **A second aggregate, `LibKa0sForever.xml`, now lists the six WoW Forever data files `LibKa0s.xml` stops listing** (LibKa0s#153, the owner's R13); no file's minor moves for the split. Twelve keys move: `LibKa0s-Core-1.0` to **22.3.1** (CoreIcon 1: `ICON_CROP` 0.08, `IsIconArt`, `CropIcon`, `SetIcon`, `IconFloor`), `LibKa0s-TooltipBlock-1.0` to **4.1** (TooltipBlock 4, TooltipBlockRoles 1: several rules per tooltip, `ROLES`, `SIZES`, the heading band), `LibKa0s-Skin-1.0` to **20.1.28.11.20.20.1.2.1.22.1.6.10** (SkinPaintExtras 20 and SkinPaintTitle 1: the header title bounded against its controls, `Skin:RelayTitle`, `S.Font(fs, role)`; SkinPaintControls 22: the icon crop; SkinEUI 6), `LibKa0s-Widgets-1.0` to **35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.1** (Widgets 35: `IconText` at `8:92` on a 100 grid; WidgetsReorder 8: `IsDragging()`; WidgetsAutocomplete 9; WidgetsHeader 8: the mode word's room; WidgetsReorderPool 1: `W.ReorderPool`; WidgetsVirtualBand 1: `W.VirtualBand`), `LibKa0s-Feed-1.0` to **5.9.9.3.3.4** (FeedModel 9, FeedRow 9: the 0.08 floor), `LibKa0s-WaypointArrow-1.0` to **5.3.1** (WaypointArrowProvider 1: who shows a waypoint, the shared TomTom adapter, `Resolve`, `ProviderRow`, `SetLine`, `MigrateProvider`), `LibKa0s-IconBrowser-1.0` to **2.4.6.1** (IconBrowserWindow 4), `LibKa0s-Options-1.0` to **43.5.48.5.7.3.10.19.5.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3** (Options 43, OptionsFlow 5, OptionsTabbed 5, OptionsScroll 15, OptionsNav 8: kept tab bodies across every switch and a first visit above the fold, `O.KeepProbe`; OptionsIdSuggest 3, OptionsIdList 10, OptionsIconChooser 3: the icon crop), `LibKa0s-DebugLog-1.0` to **27.19.2.6.1** (DebugLog 27, DebugLogDiagnostics 19: `RunDiagnostics` fills a step a frame on a `stepReports` console), `LibKa0s-ForeverDB-1.0` to **10.3.2** (ForeverDB 10: `ItemSources(id, { kinds })`, `ItemSourceCounts`; ForeverDBCreatures 3: the stepped item-name index, `IndexReady`; ForeverDBLoad 2: `WithdrawLoad`, `FullStatus` `"failed"`), `LibKa0s-Recipes-1.0` to **3.2.1** (Recipes 3, RecipesForever 2: the stepped index build, `IndexStep`, `IndexReady`, `StartIndexing`) and `LibKa0s-Export-1.0` to **2.3** (Export 2, ExportWindow 3: the stepped `Job` and the Preparing button). The kit moves to revision **81** (`mock_paint.lua`'s mask textures at 79; the `LibKa0s forever:` declaration in `vendor_sync.lua` and `Loader.libKa0sFiles` at 80; the diagnostics contract's drain at 81). **The re-vendor writes the `LibKa0s forever:` line** under the `LibKa0s icons:` declaration: Ka0s Item Search and Ka0s TradeCraft declare `yes.`, keep the six files and add `libs\LibKa0s\LibKa0sForever.xml` to the TOC directly after `libs\LibKa0s\LibKa0s.xml`, and their runners load through `Loader.libKa0sFiles()`; every other addon declares `no.` or nothing and runs `lua tools/prune-icons.lua <Addon>`, and a hand-typed test loader that names the six files drops them. A harness that loads library files by name adds each new file after the file named above where it reaches its surface. A host stub answering `Kit.assertSurfaceParity` adds the new members its major gained (the CHANGELOG block's *What a consumer owes* lines list them), a suite pinning a moved minor, a `MODULES` table, a 0.07 crop, `W.IconText`'s `64:64:5:59:5:59` or `KIT_VERSION` 78 to 80 re-pins, and a suite that reads a first settings visit, a stepped export over 1000 rows or a long diagnostics report on an opted-in console in the same call drains the frames first. Adoption is the M2 and M3 rollout of the same bundle: every hand-written crop of game icon art moves to `Core.CropIcon` / `Core.SetIcon` and its markup to `W.IconText` (the owner's R18); a host's own title bound, tooltip rule pool, TomTom adapter, `CSVJob`, `WindowSpan` or `.dragging` read moves to the library surface named above; every addon's settings take the first visit through the library (R17); and Item Search and TradeCraft adopt the ForeverDB, Recipes and Withdraw members.
   v1.139.0 (the library half of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`: LibKa0s#163, the owner's C6 and C7 and the band and tooltip-font fixes, items `FU-LK-VB`, `FU-LK-POOL`, `FU-LK-KEEP`, `FU-LK-163`, `FU-LK-TIPFONT` and the review fixes `FU-LK-REV`) adds one payload file and no major, and no `NEEDS_*` floor: `ExportChat.lua` (`CHAT_MINOR` 1, paired on the Export shell and loaded by `LibKa0s.xml` directly after `ExportWindow.lua`). The kit stays at revision **81**. Four keys move: `LibKa0s-Widgets-1.0` to **35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2** (WidgetsReorder 9: the drag takes a list's own drop target and clamp, `RowBox` and `ReleaseRowBox`; WidgetsReorderPool 2: kinds, row heights, measured rows, fixed headings that split a list into sections, a host's own widgets and a stepped first build; WidgetsVirtualBand 2: a band is never redrawn inside its own pass), `LibKa0s-Options-1.0` to **43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3** (OptionsTabbed 6: `O.KeepOwn`, a kept body carrying the host's own objects, and `O.KeepDefer`, a host's later fill), `LibKa0s-Export-1.0` to **2.4.1** (ExportWindow 4: opt-in host rows, Channel and Whisper-to rows with Print to Chat, `memory`, `available()`, `hideSingleFormat`, `chevron`, `statusRole` and a dataset's `false, reason`; ExportChat 1: `ChatSend`, `CHAT_CHANNELS`, `ChatRecipient`, Ka0s MultiMeters' Print to Chat send promoted) and `LibKa0s-TooltipBlock-1.0` to **5.2** (TooltipBlock 5, TooltipBlockRoles 2: a watched tooltip's `OnShow` hooked once, and a held string another addon re-pointed on show, EllesmereUI's tooltip skin, put back on its role font). A harness that hand-types the file list adds `ExportChat.lua` after `ExportWindow.lua`. A host stub answering `Kit.assertSurfaceParity` adds `KeepOwn` and `KeepDefer` (Options) and the `Chat*` and `CHAT_*` members (Export); a suite pinning `WidgetsReorder` 8, `WidgetsReorderPool` 1, `WidgetsVirtualBand` 1, `OptionsTabbed` 5, `ExportWindow` 3, `TooltipBlock` 4, `TooltipBlockRoles` 1 or a moved `MODULES` set re-pins. Nothing changes for a host that passes none of the new options: an export descriptor with no new field draws v1.138.0's modal frame for frame. Adoption is the M2 rollout of the same bundle: Consumable Master, Quick Comms and Character Ledger move the lists that stayed on `ReorderList` onto the pool (`FU-CM-LISTS`, `FU-QC-LISTS`, `FU-CL-BOX`), Quick Comms makes its Groups, Pad and Dial pages kept, and Ka0s MultiMeters moves onto the export window and retires its own modal and send (`FU-MM-EXPORT`); Item Search, TradeCraft, Character Ledger, Drop Watcher and Loot History keep their tooltip role sizes under another addon's tooltip skin with the re-vendor alone.
   v1.139.1 (a patch to v1.139.0 for the owner's in-game debug log of 2026-12-22, item `FU-LK-SBLOOP` of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **81**. One key moves: `LibKa0s-Widgets-1.0` to **35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2** (WidgetsSearchBox 2: the box sets its text insets only when they move, and a change that is not typed and carries the text it already held is inert, so the client's own `OnTextChanged` from `SetTextInsets` no longer loops once a frame, which had kept a host's type-ahead timer from ever running and every library search box's caret from blinking). A suite pinning `WidgetsSearchBox` 1 or the Widgets `MODULES` set re-pins. Nothing changes in host code; a host that set the box to the text it already holds to run `onChange` again calls its own refresh instead. Every host with a window search box (Bank Ledger, Drop Watcher, Item Search, Loot History, the Skin Tester) takes the fix with the re-vendor alone; Item Search, whose type-ahead the log showed broken, is re-vendored first (`FU-RV2-ItemSearch`).
   v1.140.0 (the library half of the owner's load-time notice request of 2026-12-23, item `LN-LK-01` of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **81**. Three keys move: `LibKa0s-Stepper-1.0` to **2** (Stepper 2: the load-time announcer `Announce` with `Host`, `Unhost`, `Active`, `Begin`, `End`, `Drop`, `ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`, `ANNOUNCE_STRINGS`, the descriptor's `announce` and `host`, and `Stats().paused`), `LibKa0s-ForeverDB-1.0` to **10.4.3** (ForeverDBLoad 3: the load frame announces the base load and an idle Full load; ForeverDBCreatures 4: `PrepareIndexesStep` announces the stepped build) and `LibKa0s-Recipes-1.0` to **4.2.1** (Recipes 4: the index job announces itself once). No ForeverDB or Recipes member moves and every answer is unchanged. A suite pinning `Stepper` 1, `ForeverDBCreatures` 3, `ForeverDBLoad` 2, `Recipes` 3 or those `MODULES` sets re-pins, an exact running-majors header expects `Stepper 2` and `ForeverDBCreatures 4`, and a host stub of the Stepper table answering `Kit.assertSurfaceParity` adds `Announce` and the three `ANNOUNCE_*` members. Nothing prints until a host registers. Adoption is the rollout of the same bundle: Ka0s Item Search and Ka0s TradeCraft add the setting "Announce load-time indexing in chat" (default on) and `Stepper.Announce:Host` with `shared` naming the ForeverDB load, the creature indexes and the recipe index they wish (the library's seams announce those); Loot History and Drop Watcher add the setting, `Announce:Host` with no shared jobs, and `announce`/`host` on (or `Begin`/`End` around) their own load-time steppers, the History warm and the feed restore.
   v1.140.1 (a patch to v1.140.0 for the owner's ruling of 2026-12-23 after the first in-game look, "change the indexing message to just the done message to reduce clutter and spam", item `LN-LK-02` of Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **81**. One key moves: `LibKa0s-Stepper-1.0` to **3** (Stepper 3: a host's summary prints its end line alone, `Indexing done: ...`, and never the start line `Indexing: ...`; `ANNOUNCE_STRINGS.ANNOUNCE_START` and the start line's next-frame handle are removed, every member, the descriptor and the end line unchanged). A suite pinning `Stepper` 2 or its `MODULES` set re-pins at 3, and an exact running-majors header expects `Stepper 3`. No member moves, so a host stub of the Stepper table owes nothing new. Nothing changes in host code. What moves is the host's tests and docs: a test that asserted the start line (`Indexing: <job>...` as line 1, or two lines a summary) expects the end line alone as line 1, and a settings tooltip, smoke check or doc that promises a start line says one end line. The four adopters of v1.140.0 (Ka0s Item Search, Ka0s TradeCraft, Loot History, Drop Watcher) re-vendor it on their load-notices branches.
   v1.141.0 (the library half of the owner's request of 2026-12-24 to add toys to Ka0s Item Search's Still need, item `LK-TOY-1` of Ka0sAddonsCommonTasks `docs/2026-12-24-IS_TOYS/`) adds one payload file and no major, and no `NEEDS_*` floor: `ForeverDBSpots.lua` (`SPOTS_MINOR` 1, paired on the ForeverDB shell and loaded by `LibKa0sForever.xml` directly after `ForeverDBLoad.lua`), the world-to-map section, `WorldToMap` and `Spots` moved out of `ForeverDB.lua` unchanged on the band cell's named seam. The kit stays at revision **81**. One key moves: `LibKa0s-ForeverDB-1.0` to **11.4.3.1** (ForeverDB 11: `IsToy(itemID)`, whether ForeverDB's `toy` table, the base's or else ForeverDB_Full's, lists the item, true or false; ForeverDBSpots 1). A harness that loads library files by name rather than through the kit's `Loader.libKa0sFiles` adds `ForeverDBSpots.lua` after `ForeverDBLoad.lua`, or it has neither `WorldToMap` nor `Spots`; a suite pinning `ForeverDB` 10 or the ForeverDB `MODULES` set re-pins at 11 and the four-file set, an exact running-majors header expects `ForeverDB 11` and `ForeverDBSpots 1`, and a host stub of the ForeverDB table answering `Kit.assertSurfaceParity` adds `IsToy`. Only a `LibKa0s forever: yes.` host carries the file; every other host's prune removes it with the aggregate. Owner ruling of 2026-12-24: this release is re-vendored into Ka0s Item Search alone (`IS-TOY-1`), whose Still need adopts `IsToy` (`IS-TOY-2`); the other hosts take it at the next collection-wide re-vendor.
   v1.142.0 (the library's first settings coverage pass, LibKa0s#164, its gap list ruled by the owner on 2026-12-24 in `docs/settings-coverage/2026-12-24/`, item `PIL-BLD-LK` of Ka0sAddonsCommonTasks `docs/2026-12-24-SETTINGS_RELEASE/`) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **81**. Four keys move: `LibKa0s-Callout-1.0` to **9.1.1.8** (Callout 9: `alpha`, `tagScale` and `fade` settings, the call-out's opacity, tag line scale and fade-out duration; CalloutSettings 8: their three rows in the Look section), `LibKa0s-WaypointArrow-1.0` to **6.4.1** (WaypointArrow 6: the `alpha` setting through the fader's display opacity; WaypointArrowSettings 4: the Arrow opacity row), `LibKa0s-Toast-1.0` to **6** (Toast 6: `d.alpha` and `SetAlpha`, `d.channel`, `CHANNELS`) and `LibKa0s-Feed-1.0` to **6.10.9.3.4.4** (Feed 6 and FeedModel 10: `layout.alpha`, the whole feed's opacity; FeedInput 4: the drag handle and the strips at full opacity under it). Every default is today's draw, so nothing changes in a host that passes none of them. A suite pinning one of those minors or `MODULES` sets re-pins; a Toast degradation stub gains `SetAlpha`. Adoption is per host and needs a settings row, its default (a new key, no migration) and a smoke row with a blank Result: the call-out's rows to Combat Trail, the arrow's opacity to Character Ledger, Item Search and Trade Craft, the toast's opacity and channel to Character Ledger, Combat Trail, Drop Watcher, Quick Comms and Trade Craft, the feed's opacity to Loot History and the Skin Tester. The release also adds the living `docs/fixed-by-design.md` register (options-ui-§27). No re-vendor is ruled with it; the hosts take it at the next collection-wide re-vendor.
   v1.143.0 (the owner's ruling of 2026-12-26 that every figure box has one look, WowAddonStandards v2.144.0's skinning-§12) adds no payload file, no major, no member and no `NEEDS_*` floor, and the kit stays at revision **81**. One key moves: `LibKa0s-Charts-1.0` to **5.3** (Charts 5: an owner's stat card is the skin's `Card`, the color name `figure`, `caption` from `text.muted`; ChartsRender 3: the caption over the figure). A suite pinning `Charts` 4 or `ChartsRender` 2 re-pins 5 and 3 (Loot History's does). Nothing changes in host code; a host whose cards sit on a page a player sees takes a smoke row with a blank Result. The consumers are Better Who, Combat Trail, Drop Watcher, Loot History and Multi Meters, the five the owner ruled this release into; the other hosts take it at their next collection re-vendor.
   v1.144.0 (WowAddonStandards#32) moves the test kit alone: no payload file, no minor, no major, no member and no `NEEDS_*` floor. The kit goes to revision **82**: `test_eol.lua` holds the canonical `.gitattributes` bodies of WowAddonStandards v2.145.0, which mark `*.webp` binary, and `vendor_sync.lua` compares WebP files raw. **What every host owes is one line**, `*.webp binary` under `*.gif binary` in its own `.gitattributes`, in the re-vendor commit: the new gate fails without it and the old gate fails with it. A suite pinning `KIT_VERSION` at 81 re-pins it at 82. Nothing changes in game.
   v1.145.0 (the owner's feedback of 2026-12-27 on Ka0s Better Who's Insights tab) adds no payload file, no major, no member and no `NEEDS_*` floor, and the kit stays at revision **82**. One key moves: `LibKa0s-Charts-1.0` to **6.4** (Charts 6 and ChartsRender 4: a bar, stacked or range section's label and value columns are as wide as their widest text, up to the old 108 and 92). A suite pinning `Charts` 5 or `ChartsRender` 3 re-pins 6 and 4. **Multi Meters owes code**: its Insights context passes no `onReskin`, so it gains one that draws the open window again. The other consumers (Better Who, Combat Trail, Drop Watcher, Loot History) owe none; a host whose bars a player sees takes a smoke row with a blank Result.
   v1.146.0 (the owner's ruling of 2026-12-27 that every Ka0s block in the game's own tooltips opens like Loot History's Holdings block) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **82**. One key moves: `LibKa0s-TooltipBlock-1.0` to **5.3** (TooltipBlockRoles 3: `block:Header` and the lib-level `HEADER`), additive. A suite pinning `TooltipBlockRoles` 2 or the TooltipBlock `MODULES` table re-pins to 3, and a TooltipBlock stub answering `Kit.assertSurfaceParity` adds `HEADER`. **Adopters:** Loot History, Search Master and Better Who, each in its own change; Character Ledger, Trade Craft and Drop Watcher owe nothing.

   v1.147.0 (the owner's ruling of 2026-12-27 on the gaps of a Ka0s block in the game's own tooltips) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **82**. One key moves: `LibKa0s-TooltipBlock-1.0` to **5.4** (TooltipBlockRoles 4: the lib-level `GAP`, `block:Gap`, `block:Hint`, and a gap under `block:Header`'s title). **Not only additive:** a block that calls `Header` gains one line, so its rows start two lines after the title; a host with a gap of its own there drops it. A suite pinning `TooltipBlockRoles` 3 or the TooltipBlock `MODULES` table re-pins to 4, and a TooltipBlock stub answering `Kit.assertSurfaceParity` adds `GAP`. **Adopters:** Loot History, Search Master and Better Who, each in its own change; Character Ledger, Trade Craft and Drop Watcher call no `Header` and owe nothing.
   v1.148.0 (Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`: LibKa0s#144, #167, #168, #169, #170 and #171, SearchMaster#19 and #21, and DropWatcher#26) adds eight payload files and no major. Six load from `LibKa0s.xml`: `StepperIndex.lua` after `Stepper.lua`, `ChartsHeatmap.lua` after `ChartsRender.lua`, `WidgetsMarker.lua` and `WidgetsToolScale.lua` after `WidgetsVirtualBand.lua`, `OptionsDefaultLine.lua` and `OptionsWindowTab.lua` after `OptionsIconChooser.lua`. Two load from `LibKa0sForever.xml`, so only a host whose line reads `LibKa0s forever: yes.` gets them: `ForeverDBStore.lua` and `ForeverDBSources.lua` after `ForeverDBSpots.lua`. A harness that loads library files by name adds the ones of the majors it loads, in that order; `Recipes.lua` does not register without `StepperIndex.lua` before it, and `ForeverDBCreatures.lua` adds nothing without it. The kit goes to revision **83** (`lizard_sighted.lua` counts a loop whose header spans lines; `Kit.assertDegradation`, in the new `degradation.lua`), so a function the old gate could not see may show above CCN 15. Fourteen keys move: Stepper **3.1**, ForeverDB **12.5.3.1.1.1**, Recipes **5.2.2**, Verdict **5.2.1.1.1.1.2.2.3.4.4**, Callout **9.1.1.9**, WaypointArrow **6.5.1**, Charts **6.4.1**, Widgets **35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1**, Export **2.5.1**, DebugLog **28.19.2.7.1**, Options **43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.1**, IconBrowser **2.4.7.1**, Perf **19.1.1.16** and Sim **9.3.14.9**; the CHANGELOG block names each file's minor. **Not only additive:** a suite that pins one of those minors, a `MODULES` table or `KIT_VERSION` 82 re-pins it; every row the library composes ends its tooltip with its default, so a host that typed the default into the words, or compares the drawn tooltip, changes that; and rows from `DropsOf` and `ItemSources` can carry `seen` and `looted`, so a suite that compares whole rows may need them. Stubs that answer `Kit.assertSurfaceParity` against the library table add `UseIndexStore`, `Readable`, `DescribeSources`, `MergeNamedObjects`, `IsTestSource` and `ChanceText` (ForeverDB), `GatherKind` (Recipes), `Index` (Stepper), `HeatShade`, `HeatColor` and `HeatCellWidth` (Charts), `TitleMarker`, `ToolScale`, `ApplyToolScale`, `RefreshToolScale` and `TOOL_SCALE` (Widgets) and `DEFAULT_WORDS` (Options). No Skin facade member moves. **Adopters:** every roster host for `toolScale = true` (WowAddonStandards v2.152.0); Better Who, Drop Watcher, Combat Trail, Bank Ledger and Loot History for the heatmap; Multi Meters, Bank Ledger, Loot History and Better Who for `marker`; Search Master for `UseIndexStore` and the source rules, Trade Craft for the source rules and `GatherKind`, and Drop Watcher for `questItems = true`, each in its own change with a smoke row whose Result is blank.
   v1.149.0 (Ka0sAddonsCommonTasks `docs/2026-12-29-ISSUE_BATCH_2/`: LibKa0s#175, #176, #177, #178 and #179, and DropWatcher#27) adds no payload file, no major, no `NEEDS_*` floor and no member a stub owes, and the kit stays at revision **83**. Five keys move: Verdict **6.2.1.1.1.1.2.3.4.4.4** (Verdict 6, VerdictFacts 3, VerdictScore 4), Options **43.5.49.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2** (OptionsWindowTab 2), Charts **7.5.1** (Charts 7, ChartsRender 5), ForeverDB **12.5.3.1.1.2** (ForeverDBSources 2) and Recipes **6.2.3** (Recipes 6, GatherNodes 3). **Not only additive:** a suite that pins one of those minors re-pins it; the *Tool window scale* tooltip of a host that passes `toolScale = true` reads differently, so a suite or a smoke row that quotes it changes; a merged chest row whose parts have samples carries their pooled `chance`, `seen` and `looted`; and an item of the Quest class that can be traded, a tier token for its class line alone until now, gets the kind it would have had. **Adopters:** every roster host names its own tool windows in `toolScale = { windows = { ... }, masterScale = true }`, and the five that pass their own `TOOL_SCALE_TIP` (Aura Master, Combat Trail, Multi Meters, Quick Comms and Trade Craft) drop it or correct it; Drop Watcher and Search Master pass `debugEnabled`; Trade Craft passes the object's id to `GatherNode`; and Loot History passes `opts.valueW`, each in its own change with a smoke row whose Result is blank.
   v1.150.0 (TradeCraft#8, of TradeCraft `docs/superpowers/plans/2026-12-30-matsbar-header-trainers.md`) adds no payload file, no major and no `NEEDS_*` floor. One key moves: ForeverDB **12.6.3.1.1.2** (ForeverDBCreatures 6: the lib-level `RecipeTaught`), and the kit goes to revision **84** (`Kit.assertDegradation` holds a stand-in's `RecipeTaught` to nil). **What a consumer owes:** a host whose ForeverDB stand-in is held to the surface adds `RecipeTaught`, answering nil; a suite that pins `ForeverDBCreatures` 5 or `KIT_VERSION` 83 re-pins 6 and 84; and a host that saves its indexes (`UseIndexStore`, today Search Master) has them built again once, since the saved copy's key names the file's minor. **Adopter:** Trade Craft, in its own change, with a smoke row whose Result is blank.
   v1.151.0 (Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`) adds two payload files, no major and no `NEEDS_*` floor, and the kit stays at revision **84**. `WidgetsSaveBox.lua` loads after `WidgetsToolScale.lua`, and `OptionsSaveBox.lua` after `OptionsWindowTab.lua`; a harness that loads library files by name adds both. Two keys move: Widgets **35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.1** (WidgetsSaveBox 1) and Options **44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1** (Options 44, OptionsWidgets 50, OptionsSaveBox 1). **Not only additive:** every `dialogControl = "EditBox"` row becomes a save box, so a refresh keeps what is being typed and Enter on unchanged text writes nothing; and a suite that pins `Options` 43 or `OptionsWidgets` 49 re-pins 44 and 50. **What a consumer owes:** `O.DropSaveDrafts()` in its profile handler, and a stand-in held to the surface adds the new members. **Adopters:** each addon's own one-line boxes that store text, each in its own change with a smoke row whose Result is blank.
   v1.151.1 (a patch to v1.151.0 for four faults the first adopters found, of the same bundle) adds no payload file, no major and no `NEEDS_*` floor, and the kit stays at revision **84**. Two keys move: Widgets **35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.2** (WidgetsSaveBox 2) and Options **45.5.51.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.2** (Options 45, OptionsWidgets 51, OptionsSaveBox 2). A box drawn again inside the two seconds after a save keeps the green; a page's Defaults forgets the unsaved text of the rows it wrote and of no other place; `row.saveBox = false` keeps AceGUI's plain box in a draft editor; and a refresh that changes nothing makes no garbage. **What a consumer owes:** a suite that pins v1.151.0's minors (`Options` 44, `OptionsWidgets` 50, `OptionsSaveBox` 1, `WidgetsSaveBox` 1) re-pins 45, 51, 2 and 2, and an `applyDefault` that leaves a row alone answers `false`. **Adopters:** Quick Comms' callout popup takes `saveBox = false` in place of its hand-made Name box.
   v1.152.0 (the owner's two rulings of 2026-12-31 on the same bundle) takes `OptionsSaveBox.lua` out again and adds no payload file, no major and no `NEEDS_*` floor; the kit stays at revision **84**. Two keys move: Widgets **35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.3** (WidgetsSaveBox 3: whole pixels and a quarter tall) and Options **46.5.52.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2** (Options 46 and OptionsWidgets 52, the code of 43 and 49). `O.SaveBox`, `O.SaveBoxState`, `O.DropSaveDrafts`, `row.saveBox` and `row.draftKey` are gone, never having been published. **What a consumer owes:** it drops every call and stand-in of them, and re-pins 46, 52 and 3.
9. **Re-sweep the Consumers table against the source**, because the wiring moves and the table does not
   follow by itself. From the repo root, with every addon checked out beside it:

   ```
   python3 tools/consumers_table.py                      # compare; exit 1 and a line for each difference
   python3 tools/consumers_table.py --write 'the <date> census (`<issue or bundle id>`)'
   ```

   The tool reads the roster from `WowAddonStandards/standards/ADDONS.md`, because a list kept here goes stale with
   every roster change, and each addon's own Lua at its checked-out commit, `libs/` and `tests/` left out. It counts
   `LibStub("LibKa0s-X-1.0", true)`, a host's own helper called with the name (TradeCraft's `lib("LibKa0s-Core-1.0")` in
   `modules/MatsBarSlot.lua`) and a file-level constant holding it (KickCD's `TIP_MAJOR` and `WIDGETS`). A comment, a
   printed name or a diagnostics list naming the major is not a lookup.

   `--write` rewrites the Consumers cell and the sentence that opens the third cell. The prose after that sentence is
   the record of the sweep or adoption it names, and a count inside it is as of that sweep: read it when a host leaves
   a row, and add to it by hand. A major with no row is reported and never added: write its row, then run the tool again.

   A second lookup site nobody recorded is a file the checklist never points a reviewer at, which is exactly how
   AbsorbTracker's `settings/Schema.lua` went unnamed until the 2026-08-01 v2 adoption run. DpsRace left the table on
   2026-11-19 (`AF-DR-LK` of Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`): it is retired, merged into
   Combat Trail.

   **The 2026-12-29 sweep** (LibKa0s#180, every roster addon's `master` after the v1.148.0 re-vendor) is the first the
   tool wrote. BetterWho, on the roster since 2026-12-27, was in no row; `LibKa0s-Stepper-1.0` had none; and
   BankLedger, ConsumableMaster, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PrettyChat and SearchMaster
   were each missing from at least one. No host had left a row.

   **The 2026-12-08 sweep** (`ISS-LK129` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, every roster
   addon at its `feat/2026-12-08-collection-sweep` tip, the snapshots `docs/api/CONSUMERS.md`'s v1.129.0 census read)
   **found these hosts looking a major up that its row's Consumers cell did not name**: TradeCraft in `Core`,
   `DebugLog`, `Slash`, `Launcher`, `Options`, `Media`, `Widgets`, `Perf`, `Lifecycle`, `Env`, `Pool`, `ForeverDB`,
   `Recipes`, `Toast`, `Tooltip`, `TooltipBlock`, `WaypointArrow`, `Compat`, `Bus`, `Schema` and `Skin`; ItemSearch in
   `Recipes`; LootHistory in `Export`. No host had left a row. Each row's Consumers cell now names exactly the hosts
   that print, and its third column opens with every file that printed, so the lead sentence is the measurement and
   the prose after it is the record of the sweep or adoption it names.

## Re-vendoring consumers

Two payloads, with different destinations and different reasons for existing.

**The library** is the inner `LibKa0s/` folder and nothing else — every `.lua` file `LibKa0s.xml` loads, the
`.xml`, `LICENSE`, and since v1.9.0 the `media/` subtree. The license lives in the ship folder so
that every `cp -r` carries the MIT notice into the consumer's zip with no per-addon step;
`LibKa0s.xml` does not load it and nothing else needs to know it is there. `docs/`, `README.md`,
`CHANGELOG.md` and `tools/` stay here — they describe or produce the payload, they are not part of
it.

**`media/` is the first payload that is not code** — `icons/`, `textures/`, `fonts/` and, from v1.96.0, `sounds/` —, and it changes two things about copying. The
`cp -r` is unchanged — it already recurses — but the consumer-side gate was not: until **kit revision
11** `vendor_sync.lua` listed one directory level and normalized line endings on everything, so it
read `media` as a file and would have mangled the comparison of any binary containing the byte pair
`0D 0A`. **A consumer re-vendoring v1.9.0 or newer must take kit revision 11 in the same commit.**
One older-payload rule still holds: art is regenerated by `tools/artwork/icon_cleaner.py` here and
committed here, never edited in a consumer.

```
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
diff -r --strip-trailing-cr LibKa0s <Addon>/libs/LibKa0s   # content — MUST be empty
diff -r LibKa0s <Addon>/libs/LibKa0s                       # bytes  — SHOULD be empty
# now write or roll the CLAUDE.md lines (provenance + `LibKa0s icons:`, and `LibKa0s sounds:`
# only for a bundled voice, `LibKa0s forever: yes.` only for a ForeverDB or Recipes reader; below),
# THEN prune
lua tools/prune-icons.lua <Addon>                          # media/icons/, media/sounds/ and the Forever data down to them
cd <Addon> && lua tests/run.lua && ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
```

The two diffs run **before** the prune, against the whole copy; after it, `diff -r` reports every
pruned icon as `Only in LibKa0s/media/icons`, which is the declaration working, not a fork. From
then on the consumer's `tests/test_vendor_sync.lua` is the check.

Three traps in the kit-40 sequence, one rule each:

- **A prune refusal stops the run.** When `prune-icons.lua` refuses a name (a typo, a name the tag
  does not carry, a name an earlier prune already removed), it has removed nothing, and nothing
  after it runs: re-copy the folder, correct the line, prune again. Never hand-delete icons to get
  past it — a hand-pruned copy is held to the same declaration by the gate, and the line, not the
  hand, is what a later re-vendor reads.
- **The declaration is the next non-blank line under the provenance line.** A consumer whose
  provenance sentence runs on into prose (*"…bundles [LibKa0s](…) v1.75.0 (MIT), which supplies…"*)
  splits it: the provenance sentence ends its line, and `LibKa0s icons:` is the next non-blank line.
  The gate and the tool refuse a declaration with any other line between the two.
- **Delete a whole-catalog file test.** A consumer suite with a loop that opens every `lib.ICONS`
  file goes red on the first pruned icon; the kit gate already holds declared == shipped, so the
  loop goes, rather than the declaration growing to satisfy it.

**Before the prune**, add or update the provenance line in `<Addon>/CLAUDE.md`, in the same commit as
the copy. The tool reads the declaration under it, and on a consumer that has no icons line yet it
finds none and removes no icon, so the icons are committed whole (it still removes every voice pack
there, since no sounds line means none):

> Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).

**And directly under it, the icon declaration** (`library-stack-§7`, standard v2.85.0; kit revision
40), one line in one of three forms:

```text
LibKa0s icons: all (icon picker).
LibKa0s icons: none.
LibKa0s icons: settings, close, ph:sword, gi:skull.
```

`media/icons/` is the one carve-out from whole-folder vendoring: v1.74.0 made it 5,836 icons, about
18 MB (28 MB on disk), and a consumer ships **exactly the icons it declares**. Names are `lib.ICONS` names (Open
Iconic unprefixed, `ph:` Phosphor, `gi:` Game-icons), comma-separated, the line ending in a period.
`all` is only for an addon whose UI lets the player choose among the catalog (an icon picker), and
its parenthesized reason names that chooser. A set's attribution files (`LICENSE-open-iconic.txt`,
`phosphor/LICENSE-phosphor.txt`, `game-icons/LICENSE-game-icons.txt` and `game-icons/AUTHORS.txt`)
travel with the set: present when any of its icons ships, absent when none does; `none` ships no
icon file and no icon license. `tools/prune-icons.lua` applies exactly that after the `cp -r`,
printing every path it removes; it refuses a name the copy does not carry and then removes nothing.
A consumer with no line is gated as a whole-folder copy, which is the transition state; the MUST
binds from the first release whose kit carries the declaration-aware gate.

**And directly under that, the sound declaration** (`library-stack-§7`, *The sound subset*,
standard v2.108.0; kit revision 55, from v1.96.0), one line in one of three forms:

```text
LibKa0s sounds: none.
LibKa0s sounds: all.
LibKa0s sounds: callout/female-kathleen, callout/male-joe.
```

`media/sounds/` is the second carve-out: the Callout's voice packs, one folder each at
`media/sounds/callout/<voice>/`, each holding its `.ogg` lines and its own license and credits
files. A name is a pack folder under `media/sounds/`, declared whole, so its license and credits
travel with it; `all` is bare, with no reason. **No line means none**, the opposite of the icons
line: only a consumer that adopts the Callout with a bundled voice needs a pack, so the gate holds
every other consumer's `media/sounds/` empty, and the re-vendor that brings the folder (v1.96.0's)
is the one that prunes it. The same `tools/prune-icons.lua` run prunes it after the icons, and it
reads and resolves both lines before it removes anything, so a pack the copy does not carry, or a
malformed sounds line, refuses the whole run with both folders untouched. A pack that ships under a
license that makes attribution a condition is credited in the consumer's README as its
`CREDITS.md` states (documentation-§1 item 12).

**And directly under that, the Forever declaration** (`library-stack-§7`, *The Forever data
opt-in*, standard v2.137.0; kit revision 80, from v1.138.0, LibKa0s#153), one line in one of two
forms, under the sounds line, or under the icons line where there is no sounds line:

```text
LibKa0s forever: yes.
LibKa0s forever: no.
```

The WoW Forever data are the third carve-out and the first of code: `ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `ForeverDBSpots.lua` (from v1.141.0), `ForeverDBStore.lua` and `ForeverDBSources.lua` (from v1.148.0), `Recipes.lua`, `RecipesForever.lua` and
`GatherNodes.lua` load from `LibKa0sForever.xml`, which `LibKa0s.xml` does not list. **No line means
no**: the same `prune-icons.lua` run deletes the aggregate and every file it lists, and the gate
holds the copy to having none of them and every root TOC to not listing the aggregate. Under `yes`
the files stay, and the consumer adds `libs\LibKa0s\LibKa0sForever.xml` to its TOC on the line
directly after `libs\LibKa0s\LibKa0s.xml`, which the gate checks; the tool never edits a TOC and
only prints a `NOTE` where one is at odds with the line. Only an addon that reads
`LibKa0s-ForeverDB-1.0` or `LibKa0s-Recipes-1.0` declares `yes`, and a Retail-only addon never does.
Its test runners load the library through the kit's `Loader.libKa0sFiles()`, which reads the second
aggregate exactly when it is there.

**Library-drawn icons are the host's to declare.** Some modules call `Media.Icon(<host>, ...)` on
the host's behalf, so the art comes out of the host's copy and its name must be in the host's line:

| Name | Drawn by |
|---|---|
| `close` | `Core.MakeCloseButton` when given the addon name: the DebugLog console's close, `PerfPanel.lua`'s close (no `decorate`), the Widgets copy window's close, the Sim step panel's close (`SimPanel.lua`) |
| `clear`, `copy` | the DebugLog console's title-bar buttons (`DebugLog.lua`) |
| `minimise`, `expand` | from v1.133.0 (LK-139), the DebugLog console's minimize mark, both faces (`DebugLogWindow.lua`, through `HeaderButtons`' `spec.minimize`), and every host's own stock minimize mark. A host that wires the console and omits them draws a blank mark |
| `settings` | from v1.105.0, every library window's header settings mark (`WidgetsHeader.lua`'s `HeaderButtons`: the debug console, the copy window, the perf panel, the sim panel, the skin picker's gear), and a drag handle's settings mark with no `settingsIcon` (`WidgetsDragHandle.lua`; opt-in at v1.105.0, on every strip that does not pass `settings = false` from v1.107.0) |
| `info` | the Options id list's help mark, unless the spec passes its own `helpIcon` (`OptionsIdList.lua`); an owned drag handle's help mark with no `helpIcon` (`WidgetsDragHandle.lua`) |
| `close` also | the id list's X, the EllesmereUI gate's cross, an owned drag handle's close mark with no `closeIcon` |
| `confirm` | the EllesmereUI gate's check (`OptionsAppearance.lua`), an owned multi-select dropdown's tick with no `check`, and from Widgets minor 23 an owned `W.ContextMenu`'s `radio` / `selected` tick with no `opts.check` (`Widgets.lua`) |
| `chevron-down` | the skin picker's dropdown (`OptionsSkinPicker.lua`), an owned dropdown with no `chevron` (`Widgets.lua`) |
| `chevron-down`, `chevron-up` | every skinned scroll bar's step buttons (`SkinPaintControls.lua`'s `P.stepArrows`, through `S.ScrollBar` and `SkinAce.lua`) |
| `reset` | the skin picker's two reset buttons (`OptionsSkinPicker.lua`) |
| `volume-high` | a skinned sound picker's play button (`OptionsMedia.lua`) |
| `move` | a skinned reorder list with no `handleIcon` (`WidgetsReorder.lua`) |
| `search` | the icon browser's search magnifier (`IconBrowser.lua`, v1.86.0) |
| `close` also | the icon browser's search clear mark (`IconBrowser.lua`) and its window's close (`IconBrowserWindow.lua`, through `Core.MakeCloseButton` with the host's `spec.owner`), and the icon chooser row's clear on a skinned page (`OptionsIconChooser.lua`, v1.123.0) |

Every host with a list declares `chevron-down, chevron-up, close, confirm, info, move, reset, settings, volume-high`;
from kit revision 48 the vendor gate goes red on any of them left out (`VendorSync.LIBRARY_MARKS`; `settings` from revision 57). A
host that wires the debug console also declares `copy, clear`, and a host that builds an icon
browser declares `search, close` (in practice `all (icon browser)`, since its Glyphs tab offers the
catalog unless `spec.hide.glyphs`). A pruned icon is **not** an absent
one to these modules: `Icon` still answers a path, so the text fallback (the `×`, the CLEAR and COPY
words, the client glyph) never runs and the control draws blank. `copy` and `clear` are the one pair
the gate cannot see, because whether a host wires the console is not in the declaration.

**Host-passed art is declared too.** Three surfaces draw a mark the host resolves and passes in:
`W.TestStrip`'s icon (its adopters pass their own `info`), `W.SearchBox`'s mark (BankLedger passes
its own magnifier name) and the Sim step panel's done check (`SimPanel.lua`'s `check`, the host's
`confirm` or whatever it passes). The library draws none of these, so none joins the set above. But the host resolves each from its
own copy, so the host declares it, and a pruned one draws blank the same way.

**Attribution travels with the set.** After the prune, the consumer's README `## Credits` credits
the icon sets that copy still ships (documentation-§1 item 12, standard v2.86.0; LibKa0s#55). Where
any `gi:` icon ships, `all` included, it **MUST** credit Game-icons.net: the set's name, CC BY 3.0,
a link to <https://game-icons.net>, the authors of the shipped marks (`Media.IconAuthor(name)` per
icon, or the shipped `game-icons/AUTHORS.txt` in full for `all`) and a statement that the marks
were modified. It **SHOULD** credit each MIT set it ships (Open Iconic, Phosphor) with author,
license and link. A set the prune removed loses its credit in the same commit. Credit names sets,
never `LibKa0s`: the README's ban on a bundled-library inventory still holds.

The version in that template is **the one being released**, not a literal to copy — at v1.5.0 the
line reads v1.5.0, and this template moves with it rather than being corrected after the fact. That
is step 7's job, and it is a step because at v1.5.0 it was a memory and the memory failed.

**`CLAUDE.md`, not `README.md`, since kit revision 9 (v1.8.1).** The line answers "which LibKa0s does
this build carry?", which is a maintainer's question on a page written for players — and `README.md`
across this collection no longer carries a bundled-library inventory at all. `vendor_sync.lua` reads
`CLAUDE.md` by default and takes a `provenanceFile` opt for a repo that keeps it elsewhere. There is
**no fallback**: a repo whose line is still in `README.md` reads as carrying none and fails, rather
than sitting half-migrated with two lines that can disagree.

What the template fixes is the **shape, not the wording**. A line that names the library and names
the version satisfies it wherever it sits in a sentence: some repos phrase it mid-sentence
(*"…it bundles [LibKa0s](…) v1.5.0"*) and that is equally correct. The gate greps `[Bb]undles`
for precisely that reason — an earlier capital-anchored sweep returned nothing for a repo that wrote
it mid-sentence and reported it as carrying no provenance line at all, which it has always had. So
both phrasings pass, and a consistency sweep that rewrites them to match the template above is
spending effort to make two true lines look alike.

That line is not decoration. Every consumer's `tests/test_vendor_sync.lua` READS it, resolves the tag
it names, and asserts both `libs/LibKa0s/` and `tests/_kit/` match the library repo **at that tag**,
file by file. So a provenance line that is ahead of the tag, or a re-vendor taken from untagged
`master`, fails there — which is exactly how the untagged kit revision was caught. Re-vendor from a
tag, and move the line in the same commit.

That line is part of the re-vendor, not a follow-up to it. It is the only artifact that answers
"which LibKa0s does this addon carry?" without grepping eight minor constants out of the vendored
source, and it is only true if it moves with the bytes — and only checkable if step 7's tag exists,
which is why the tag is not the optional half of that step.

**Run both diffs, and read the difference between them.** The first compares content with CR
ignored; if it reports anything, a copy has genuinely forked and re-vendoring is the fix. The second
compares raw bytes. If the first is empty and the second is not, **nothing has forked** — the two
checkouts merely disagree about line endings, which every repo here pins to CRLF via
`.gitattributes` and which `git status` will never show you, because the blobs are LF on both sides
either way. The fix is to renormalize whichever side drifted (`git add --renormalize .`, and if the
working tree does not flip, delete the affected paths and `git checkout -- .` to pull them back
through the filter). It is **never** an edit to `libs/`. Editing `libs/` to settle a line-ending
disagreement creates a fork to fix a fork that was not there.

**The test kit** is `testkit/`, and it goes to `<Addon>/tests/_kit/` — never to `libs/`, because
`libs/` is the ship payload and the kit must never be zipped. Under `tests/` it is already covered
by the `- tests` entry every addon's `.pkgmeta` already carries, so adopting it needs no packaging
change.

The kit carries its own revision, `Kit.VERSION` at the top of `framework.lua`, exposed to suites as
`KIT_VERSION`. It is **not** a LibStub minor and nothing negotiates on it — the gate below is still
byte-identity — but it names which copy a consumer holds, and it names that copy's API document
under [`api/testkit/`](api/testkit/). **Bump it on every released change to any file in `testkit/`,
and write the document for the new number**; `tests/test_kitsync.lua` fails if the document for the
live revision is missing, the same bargain `tests/test_versioning.lua` strikes for the library's
minors in step 5. That parity is real as of v1.8.0 and was not before it: this sentence claimed it
while `test_versioning.lua` checked `CHANGELOG.md` and nothing else, so step 5 was a rule nothing
enforced. The gate now exists — see step 5.

```
cp -r testkit/. <Addon>/tests/_kit/
diff -r --strip-trailing-cr testkit <Addon>/tests/_kit   # content — MUST be empty
diff -r testkit <Addon>/tests/_kit                       # bytes  — SHOULD be empty
```

The same reading applies: content-empty and bytes-nonempty is a line-ending divergence, fixed by
renormalizing the side that drifted, never by editing the vendored copy.

In THIS repo the same check is mechanical rather than remembered: `tests/test_kitsync.lua`
compares `testkit/` against `tests/_kit/` byte for byte — every file, README included, with no
line-ending normalization — and names the file that drifted. It exists because the commit before
it shipped a `testkit/README.md` that was never re-vendored while three documents asserted the
gate was passing; both copies worked and both suites stayed green. A consuming addon has no such
gate yet, so downstream the `diff -r` above is still yours to run.

Rules, and the reason each exists:

- **Copy the WHOLE folder, always. Never one module.** The two carve-outs are `media/icons/` and
  `media/sounds/`, which ship only the icons and voice packs the consumer declares (above); they
  carry no Lua, so no minor and no floor can skew through them. With one major per module and independent
  minors, per-module re-vendoring is exactly how cross-major skew gets manufactured: an addon ends
  up carrying a new `Perf.lua` over an old `Core.lua`, or a `Core.lua` that never arrived at all.
  The only negotiation between majors is a floor — a dependent file names the minimum minor it needs
  (`NEEDS_CORE`, at the top of every major's primary file but Core's — `Env.lua`, `Compat.lua`, `Role.lua`,
  `Lifecycle.lua`, `Bus.lua`, `Schema.lua`, `Pool.lua`, `Item.lua`, `ForeverDB.lua`, `Glow.lua`, `Toast.lua`, `Callout.lua`, `Charts.lua`, `Media.lua`, `Skin.lua`, `Widgets.lua`, `DebugLog.lua`, `Slash.lua`, `Launcher.lua`,
  `Options.lua`, `Perf.lua` and `Sim.lua`; `Tooltip.lua` alone names no floor, because it reads no
  other major)
  and returns
  before `NewLibrary` if the dependency is missing or older, so the module is **absent** rather than
  half-wired. That is the honest failure, not a working one: the host's setup file reports the
  library as missing and falls back. Nothing negotiates the other direction, and the
  paired-minor guards that protect a secondary file within a major (`SkinDefs`, `SkinPaint`, `SkinPaintExtras`, `SkinPaintControls`, `SkinEUI`, `SkinAce`, `CalloutSettings`, `SlashParse`, `OptionsRegistry`, `OptionsWidgets`,
  `OptionsIds`, `OptionsIdList`, `OptionsTabs`, `OptionsCombat`, `OptionsCompose`, `OptionsScroll`, `OptionsNav`, `OptionsDrawer`, `PerfSampler`, `PerfCommands`, `PerfPanel`, `SimTimeline`, `SimPanel`) do not generalize across them. Whole-folder copying is the
  mitigation.
- **A partly-copied `LibKa0s-Options-1.0` fails at CALL time, not at load time.** ELEVEN files since
  v1.73.0 (ten from v1.62.0, six from v1.61.0, five from v1.39.0). The other majors
  fail loudly and early; this one does not. If `Options.lua` itself is missing or refused, every
  attach file bails on their own `LibStub("LibKa0s-Options-1.0", true)` lookup and the module is
  cleanly absent. But if only one of `OptionsWidgets.lua` / `OptionsTabs.lua` /
  `OptionsCompose.lua` / `OptionsScroll.lua` / `OptionsNav.lua` fails to arrive, `lib:New` still succeeds — the shell
  guards each attach step with `if lib.__AttachWidgets then … end`, `if lib.__AttachTabs then … end`,
  `if lib.__AttachCompose then … end`, `if lib.__AttachScroll then … end` and `if lib.__AttachNav then … end` — and the host holds an
  instance that looks whole until something calls `O.AttachTooltip`, `O.TabStrip`, a composer such as
  `O.MasterControls`, `O.PatchAlwaysShowScrollbar`, or `O.NavRail`, which may be a panel build away. The two
  cross-file calls between `OptionsWidgets.lua` and `OptionsTabs.lua` are themselves guarded and
  degrade rather than raise (a tabbed page renders untabbed; a banner loses its tooltip), which
  narrows that window without closing it.
  A copy missing `OptionsIds.lua` or `OptionsIdList.lua` has no id widgets: `lib.__AttachWidgets`
  guards both attach calls (`if ids and lib.__AttachIdList then … end`), so `O.IdInput` or `O.IdList`
  is nil until something calls it.
  A copy missing `OptionsCombat.lua` has no combat cover: `lib.__AttachTabs` guards its attach call
  (`if lib.__AttachCombat then … end`) and `Options.lua` guards every call into the library half
  (`lib.__pageShown`, `lib.__pageHidden`, `lib.__coverLevel`, `O.__buildCover`), so a page registers no
  combat event and draws no cover, and the refusal still answers `InCombatLockdown()`.
  A copy missing `OptionsRegistry.lua` has no page registry: `lib:New` guards its attach call
  (`if lib.__AttachRegistry then … end`), so `O.RegisterOptionsPage`, `O.CreateOptionsPanel` and
  `O.OpenOptionsPanel` are nil and the host's first `RegisterOptionsPage` raises, at file load of its
  first page file. That is the loudest of these failures, and the earliest.
  A copy missing only `OptionsNav.lua` degrades rather than fails at layout: the three inset reads (`anchorScroll`, `placeTabs`, `drawContentPanel`) are guarded, so every page lays out as at v1.60.0 until a host calls `O.NavRail`.
  A copy missing only `OptionsDrawer.lua` has no `O.Drawer`: `lib:New` guards its attach call and
  `RefreshPanel`'s read of `__drawerPage` is a plain field read, so every other page draws as at
  v1.72.0 and a host's first `O.Drawer` call raises.
  Eleven files, one major, one copy.
- **Raising a dependency floor is a breaking change to the vendoring, not to the API.** If a change
  to `Perf.lua` needs something Core only gained this release, `NEEDS_CORE` moves with it — and every
  consumer whose `libs/` still holds the older `Core.lua` loses the whole module until it is
  re-vendored — which is another way of saying the floor is only ever safe because step 8 is not
  optional.
- **The vendored copy MUST be identical to the ship folder in content, and SHOULD be identical in
  bytes** — under `media/icons/`, exactly the declared icons and their sets' attribution files, each
  identical. Both diffs above, every time. A hand-patched `libs/` copy is a fork nobody knows about —
  but a CR-only difference is not one, and treating it as one is how a `libs/` edit gets
  rationalised.
- **A library change MUST be followed by a re-vendor commit in every consumer that depends on it**,
  and that commit SHOULD be its own, so the sync is legible in history rather than buried in a feature
  diff.
- **This is the step that gets forgotten.** It already happened once, during the extraction that
  created this library: a fix landed here, AbsorbTracker was not re-vendored, and both repos' test
  suites stayed green the whole time — the library's tests passed against the library, and the addon's
  tests passed against a stale copy that still worked. An `after-the-fact` `diff -r` was the only
  thing that caught it. Nothing about "the tests are green" will tell you the copies have diverged.

Vendoring a third-party library is a one-time copy that stays stable for months. Vendoring a library
you also author is an ongoing **sync**, and the drift window is a single afternoon.

## Consumers

Tracked **per module**, because addons adopt modules independently. Step 8 re-vendors the whole
folder into every addon in this list whatever changed; the per-module column is the other question —
which hosts' descriptors a change to one module can reach.

**Both columns were re-read on 2026-12-29** (LibKa0s#180) from the roster addons' `master`, after the v1.148.0
re-vendor, by `tools/consumers_table.py` (step 9). A host is listed when its own `*.lua` (outside `libs/` and `tests/`)
looks the major up, directly or through a file-level constant or helper holding that name; a comment or a diagnostics
list naming the major does not count. Each *Where the wiring lives* cell opens with every file that looks its major up, a
path shared by every host in the Consumers cell written once. The prose after that lead is the record of the sweep or
adoption it names: a count or a "does not" inside it is that sweep's, and the lead sentence and the Consumers column are
today's.

| Module | Consumers | Where the wiring lives |
|---|---|---|
| `LibKa0s-Core-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/CoreSetup.lua` in every host in the Consumers cell; `core/MediaSetup.lua` (LootHistory); `core/SkinSetup.lua` (CharacterLedger); `defaults/Profile.lua` (LootHistory); `modules/IconStyle.lua` (DropWatcher); `modules/ItemSearchGrid.lua` (SearchMaster); `modules/ItemSearchHeadIcons.lua` (SearchMaster); `modules/ItemSearchTipIcons.lua` (SearchMaster); `modules/ItemSearchWindow.lua` (SearchMaster); `modules/MatsBarSlot.lua` (TradeCraft); `modules/ShowroomWidgets.lua` (LibKa0sSkinTester); `settings/BandSetDialogs.lua` (RangeMaster); `settings/PresetPicker.lua` (AuraMaster); `settings/Presets.lua` (RangeMaster); `settings/SchemaMembers.lua` (QuickComms); `settings/SchemaToasts.lua` (LootHistory); `settings/ToastPresetPicker.lua` (LootHistory). PrettyChat is the **first host to pass `sep = ""`** — its `[PC]` tag bakes its own trailing space, so the default `" "` would double-space every line it prints. It also **declines the window-chrome half** for the same reason PanelMaster does: its only window is the debug console, which reaches Core's chrome from inside the DebugLog major. PanelMaster **declines the window-chrome half** (`SKIN`/`ApplySkin`/`MakeCloseButton`): its only standalone window is the debug console, which reaches Core's chrome from inside the DebugLog major. **Minor 8's `SafeRegisterEvent` family has no consumer yet** (v1.56.0 sweep, 2026-09-24): no host's own code calls `SafeRegisterEvent`, `SafeRegisterUnitEvent` or `SafeRegisterEvents`; the adoptions are the remediation plan's Milestone 2 and 3 items, and each adopter is named here as it lands. Every Core degradation stub gains the three members on the v1.56.0 re-vendor all the same, because `Kit.assertSurfaceParity` reads the manifest. **Minor 10's `MakeResizable` fields (`canResize`, `onResizeStop`, `gripParent`; v1.67.0) have no consumer yet**, and no host calls `MakeResizable` at all today: the first host consumers, planned in the 2026-10-02 census adoption, are LootHistory (`canResize`, `onResizeStop`; LootHistory#33), BankLedger (both windows, `onResizeStop`; BankLedger#21) and MultiMeters (`gripParent`, `onResizeStop`; MultiMeters#58), each named here as it lands. No degradation stub moves, because no member is added DropWatcher wires the `SafeRegisterEvent` family at `core/CoreSetup.lua` and registers its events through `SafeRegisterEvent` (`core/DropWatcher.lua`). **Quick Comms has a second lookup at `settings/SchemaMembers.lua`**, for `RGBA` when it rebuilds an imported color to its four channels (found by the v1.75.0 sweep). DpsRace has a second lookup at `modules/Hud_Appearance.lua`, Ka0s Skin Tester at `modules/ShowroomWidgets.lua`. |
| `LibKa0s-DebugLog-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/DebugLogSetup.lua` in every host in the Consumers cell; `core/SkinSetup.lua` (PrettyChat); `settings/Panel.lua` (PrettyChat). ConsumableMaster's lookup was at `modules/DebugLog.lua` when this table was written and is not there now; that file no longer exists, and the lookup, its `LibStub("LibKa0s-DebugLog-1.0", true)`, is in `core/DebugLogSetup.lua` with everyone else's. PrettyChat passes **none** of `skin` / `applySkin` / `makeCloseButton` and deleted a 424-line hand-written console to take the library's edge as-is — the first adoption where the Core-minor-3 default *was* the answer rather than something to override. **LootHistory is the second host on minor 4's `applySkin` — and both it and BankLedger have since dropped `makeCloseButton`, which as of v1.5.0 has no consumer at all** — it asserts the derived title-bar offsets rather than assuming them. **`DebugLogDiagnostics` minor 1 (v1.60.0) has no consumer yet**: every host's DebugLog degradation stub gains `RunDiagnostics`, `BuildDiagnostics` and `DebugVerb` on the v1.60.0 re-vendor, because `Kit.assertSurfaceParity` reads the manifest, and each host's report sections are the diagnostics rollout's per-addon items; each adopter is named here as it lands. PrettyChat has a **second lookup at `PrettyChat@1d7cdb5:settings/Panel.lua:84`**, resolved once at file load to tell a live console from `core/DebugLogSetup.lua`'s degraded stub for `/pc test`'s report (PC-08; missing from this row until the v1.61.0 sweep). **`DebugLogGates` minor 1 (v1.65.0) has no consumer yet**: `DebugOnce`, `DebugChanged`, `DebugForget`, `DebugAtEnable` and the `onClear` field are adopted by the debug-gaps run's `DG-<XX>-01` items, which replace MultiMeters', PanelMaster's, KickCD's, PartyFrameEnhanced's and ConsumableMaster's hand-rolled gates; each adopter is named here as it lands. PrettyChat has a second lookup at `core/SkinSetup.lua`, missing from this row until the v1.87.0 step-9 sweep |
| `LibKa0s-Slash-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `settings/Slash.lua` in every host in the Consumers cell; `settings/Schema.lua` (AbsorbTracker, CombatTrail, OutfitterReborn, PartyFrameEnhanced, PrettyChat, RangeMaster); `core/LifecycleSetup.lua` (OutfitterReborn). PrettyChat: `settings/Slash.lua`, **plus a second lookup at `settings/Schema.lua`** — the same shape as AbsorbTracker's and found the same way, by the sweep above. `Schema.FormatValue` is the addon's ONE value renderer, and it has two consumers that are not both CLI surfaces: the descriptor's `format` hook and the `[Set]` debug trace at the write seam, so it lives beside the rows rather than in the slash file. PrettyChat is also the **second host on minor 5's `format` hook and the first to use it on a row type the library can already render** — the case this doc listed as untried: it doubles `\|` to `\|\|` so a Blizzard format string's color escapes read as text instead of coloring the chat line, delegating to `lib.FormatValue` first so the empty-string `(none)` stays the library's. Its `parse` adapter exists for a **gap**, not an exotic type — see the note under the table. `settings/Slash.lua` (AbsorbTracker, KickCD, BankLedger, LootHistory, MultiMeters, WhatGroup, AuraMaster, DropWatcher, PremadeGroupsFilterExtension, QuickComms) — LootHistory is the **second host on minor 5's `format` hook**, for the same set-valued row shape BankLedger drove it for; ConsumableMaster: `settings/Slash.lua` — moved there from `core/SlashCommands.lua` (CM-47/CM-54); this table said the old path until the v1.7.0 sweep, which is what the step-9 re-sweep is for. PanelMaster: `settings/Slash.lua`, and it is the **first host to pass a descriptor `L`** — a plain one-key table (`RESET_ALL`), so the override path is now exercised as well as the fallback; it also carries a `parse` adapter that up-cases enum input before delegating to `lib.ParseValue`. AbsorbTracker has a **second** lookup at `settings/Schema.lua`, stashed at file load so `NS.FormatSchemaValue` can call `lib.FormatValue(row, v)` — the seam every panel widget and every `/at set` renders through PartyFrameEnhanced: `settings/Slash.lua`, **plus a second lookup at `PartyFrameEnhanced@e0a453e:settings/Schema.lua:294`**, found by the v1.37.0 sweep. **Slash minor 17's `profile` verb (v1.63.0) is wired in every host then on the roster**, by the 2026-09-29 rollout on each repo's `feat/2026-09-29-smoke-and-profile`: the `profile` COMMANDS row sits in `settings/Slash.lua` in eight, in `settings/Schema.lua` in BankLedger and LootHistory, and in `core/KickCD.lua` in KickCD. AbsorbTracker and PartyFrameEnhanced keep their own `profile` sub-verb trees and route into the library from them: `list` (and, in AbsorbTracker, the bare verb and a word that is not a sub-verb) to `CliProfile`, `use <name>` to `ProfileSwitch`. **Slash minor 18's `debug` field (v1.65.0) has no consumer yet**; the debug-gaps run's `DG-<XX>-01` items pass it in every host then on the roster. **Slash minor 19 (v1.66.0) threads the host's `L` into every parse refusal and the empty-string `(none)`**, with no new field: a host whose Slash `L` carries `ERR_*` or `NONE` keys sees its own wording on re-vendor, ConsumableMaster the first (LibKa0s#40). Both call it from `settings/Slash.lua`, and DpsRace has a second lookup at `settings/Schema.lua`. |
| `LibKa0s-Launcher-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/LauncherSetup.lua` in every host in the Consumers cell. **This cell named no consumer until the v1.42.0 sweep**, three releases after the major shipped at v1.39.0 and after every host had adopted `launcher-§5` — the third time this table has carried that error, for the reason its own warning gave: a major that lands everywhere at once has no first host to prompt a revisit. AbsorbTracker has a **second lookup at `core/Constants.lua`**. **Minor 3's tooltip fields (`version`, `isLocked`, `isTestMode`) and minor 4's menu pairs (`setEnabled`, `toggleLock`, `toggleTestMode`, `isWindowShown`, `toggleWindow`) have no consumer yet** (v1.58.0, 2026-09-24), though every host gets the library-drawn tooltip and the left-click-opens-settings behavior on re-vendor; the adoptions are the M5 and M6 re-vendor items, and each adopter is named here as it lands. Minor 4 retires `onClick`, `leftClickLabel`, `disabledLine` and `slash`, which every host still passes today and which the M6 items delete. **Minor 5's `debugAtEnable` field (v1.65.0) has no consumer yet**; the debug-gaps run's `DG-<XX>-01` items wire it to each host's `DebugAtEnable`. | 
| `LibKa0s-Options-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `settings/OptionsSetup.lua` in every host in the Consumers cell; `modules/ShowroomControls.lua` (LibKa0sSkinTester); `settings/PanelTooltip.lua` (LootHistory); `settings/SchemaWindow.lua` (PrettyChat); `settings/Schema_Compose.lua` (MultiMeters); `settings/Schema_General.lua` (MultiMeters). AuraMaster: `settings/OptionsSetup.lua`, decorated by its page files under `settings/`, which call the composers at file load; it passes `skipRestoreAll` to veto the Profiles page and every profile-backed row. PrettyChat: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`. It **declines `RestoreDefaults` / `RestoreAllDefaults`** — both are row-by-row over ~171 rows, which would run its `ApplyStrings` once per row and emit one `[Set]` line per row into a 500-line console buffer; its own batch resets stay, reached through `defaultsOnClick` so `CreatePanel`'s `OnDefault` forwarding still makes the footer control and the header button one body. Its per-string editor is an AceGUI `TreeGroup` — a 200px list of the category's format strings beside one full-width editor — that `RenderGrid` cannot express either (HALF or full width, no third ratio). LootHistory: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`. BankLedger: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`. AbsorbTracker: `settings/OptionsSetup.lua` + `settings/UnitPanel.lua`. KickCD: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`, `Panel_Widgets.lua`, `Panel_Render.lua`. ConsumableMaster: `settings/OptionsSetup.lua`, the only place the instance is built, with the addon's own half in `settings/Panel.lua` — this cell named `settings/Panel.lua` alone until the v1.30.0 sweep. MultiMeters: `settings/OptionsSetup.lua`, decorated by fourteen page files under `settings/` (`Bars`, `Columns`, `Data`, `Frame`, `General`, `Header`, `Icons`, `Profiles`, `Rows`, `Text`, `Tooltip`, `Visibility`, `Windows`, `Schema`) — the widest decoration surface of any host, and the reason its descriptor reaches the instance through a `helpers()` accessor at call time (`MultiMeters@97fdd8e:settings/OptionsSetup.lua:36`) rather than capturing a member: every one of those files runs after the seam. It has a **second lookup at `MultiMeters@d4fea8f:settings/Schema_Compose.lua:463`**, guarded on `__AttachCompose`, for the composer products that forward to `NS.Helpers` at call time. It passes `skipRestoreAll`, vetoing the Profiles page from Restore All because those rows are AceDBOptions' and resetting them deletes profiles — this cell called it the only host to do so, but AbsorbTracker, KickCD and AuraMaster pass it too. PanelMaster: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`, which **wraps `RenderField` and `EnsureScroll` on the instance** for its own open-dropdown registry — the first host to need either. WhatGroup: `settings/OptionsSetup.lua`, decorated by `settings/Panel.lua`, and it is the **second host to wrap instance members** — `SetRenderer` and `EnsureDefaultsButton`, so both the page body and the Defaults button build on the NEXT frame rather than synchronously inside `OnShow`. It is a taint fix that addon had already shipped: Blizzard's GameMenu / Logout flows can dispatch a settings canvas's `OnShow` inside a secure-execute chain. Wrapping on the instance is load-bearing for the same reason it was for PanelMaster — `SetRenderer`'s handler resolves `EnsureDefaultsButton` from the instance at call time PartyFrameEnhanced: `settings/OptionsSetup.lua`. **The two `testModePath` adopters (compose minor 6, v1.37.0)** are PartyFrameEnhanced (`state.testMode`, replacing a `leadButton`) and AuraMaster (`state.preview`, moved from a hand-written Display-tab row, its degradation stub mirroring the row). PanelMaster, KickCD and ConsumableMaster drop the row under the standard's v2.49.0 exemption (an addon whose unlocked view is its preview omits Test mode); AuraMaster no longer does — unlocking a container leaves it draggable with its live auras still drawing (B1, 2026-09-19), so the unlocked view is no longer a preview and the exemption no longer applies. `settings/General.lua` composes the row again, now on `state.testMode`: a SESSION row driven by `/am test` and the launcher's left-click, both reaching `modules/Preview.lua`'s `Preview.SetTestMode`. AuraMaster is also the **first host on OptionsWidgets minor 21's `removeStyle = "icon"`** — the X moves to the left of every entry on its `IdList`s in `settings/GeneralSpells.lua` and `settings/Filters.lua`. `shownWhen` (minor 22): Aura Master (`settings/Layout.lua`, Layout → Anchor) and Party Frame Enhanced (`settings/ElementRows.lua`, Size & Position, pending its merge). **`OptionsNav` minor 1 (v1.61.0), `O.NavRail`:** AuraMaster alone, on its unmerged `feat/2026-09-26-settings-redesign` (`settings/OptionsSetup.lua`'s `Helpers.RenderContainerPage`, the Containers page's rail, AuraMaster#6); the other ten hosts stay on v1.60.0 and add a `NavRail` no-op to an Options degradation stub pinned by name when they re-vendor, MultiMeters (#55) and KickCD (#33) the next adopters. **OptionsWidgets minor 34's `RenderGrid` `parent` and `opts.gap` (v1.66.0) have no consumer yet**; KickCD adopts `{ gap = false }` for its Spells list (KickCD#10). **OptionsTabs minor 8's `untabbedSkipRender`, `disabledReplaces` / `disabledNoticeFont` and `rerender` (v1.66.0) have no consumer yet**; AbsorbTracker adopts all four on its Appearance page (AbsorbTracker#32). **The descriptor's `addonName`, checked against the client's loaded addons from OptionsIdList minor 3 (v1.67.0), has no consumer yet**; every host then on the roster is planned to adopt it in the 2026-10-02 census adoption (LibKa0s#42), each in `settings/OptionsSetup.lua`, and only AuraMaster draws help marks with it. DropWatcher: `settings/OptionsSetup.lua`, decorated by its page files under `settings/`. PremadeGroupsFilterExtension: `settings/OptionsSetup.lua`. QuickComms: `settings/OptionsSetup.lua`. **`OptionsDrawer` minor 1 (v1.73.0), `O.Drawer`, has one consumer at release**: Quick Comms' When tab (`settings/Groups_When.lua`), which is why `CLAUDE.md` carries a `library-stack-§7` row; the other thirteen hosts add a `Drawer` no-op to an Options degradation stub pinned by name when they re-vendor. **Planned at v1.77.0**: the Keybindings tab (`O.KeybindingsTab`, `O.KeybindRows`, `O.KEYBINDS_UNCHANGED`; OptionsKeybinds minors 1-3, `options-ui-§20`) is to be adopted by BankLedger, DpsRace, DropWatcher, LootHistory, MultiMeters, QuickComms and WhatGroup, and `O.StrataTooltip` (OptionsCompose minor 8, `frame-layering-§1`) by AuraMaster, MultiMeters, PanelMaster and PartyFrameEnhanced, in M2 of Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`. Every addon's Options degradation stub gains the four new instance members (`KeybindingsTab`, `KeybindRows`, `KEYBINDS_UNCHANGED`, `StrataTooltip`) at its re-vendor (`<PFX>-RV`) item, because `Kit.assertSurfaceParity` is red until it does. **Planned at v1.77.0 (M3)**, the settings-layout extension (OptionsCompose minors 9-11, `options-ui-§12`, `§15` and `§16`): `O.ResetAllTooltip` as the General page's header Defaults tooltip by BankLedger, DropWatcher, LootHistory, QuickComms, WhatGroup, PremadeGroupsFilterExtension and PrettyChat (MultiMeters, first listed here, does not adopt it: its General Defaults is a page reset); `MasterControls`' `notes` by BankLedger, ConsumableMaster, LootHistory and WhatGroup, its `lockIsPreview` by AbsorbTracker, ConsumableMaster, KickCD and PartyFrameEnhanced, and its `resetPositionTooltip` per each addon's LY item; the group composers' `tooltips` by AbsorbTracker. The *Master opacity* label and the frameless packing reach every consumer at its RV2, and every addon's Options stub gains `ResetAllTooltip` at its RV2. Test kit revision 42 rides with it: the keybinding (KB) items opt in to `tests/_kit/mock_bindings.lua`, `T.assertBindingsXml` and `T.keybindThroughTab`, and the strata (ZS) items to `tests/_kit/mock_layers.lua`. Both wire it at `settings/OptionsSetup.lua`. Ka0s Skin Tester also looks the major up at `modules/ShowroomControls.lua`, missing from this row until the v1.87.0 step-9 sweep. |
| `LibKa0s-Media-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/MediaSetup.lua` in every host in the Consumers cell; `modules/Hud_Appearance.lua` (CombatTrail). `core/MediaSetup.lua` (AuraMaster's came with the addon, not with the v1.9.0 pass). **This row did not exist until the v1.15.0 sweep** — the major shipped at v1.9.0, went into every consumer in the same pass, and was never added here, which is precisely the failure the re-sweep exists to catch: nine wiring sites the table pointed a reviewer at zero of. There is no first host and no second host to name, because it landed everywhere at once. Two hosts reach it for more than the font: MultiMeters resolves an icon per call site rather than caching one (`MultiMeters@b5c5903:modules/Export.lua:1323`), and it is `core/LSMPatch.lua`'s reason for existing — the bar textures the library owns are registered into LibSharedMedia by the library, not by the addon. LibSharedMedia itself is OPTIONAL to the major (`LibKa0s/Media.lua`'s header), so a host that has it gets the registrations and a host that does not still gets the paths |
| `LibKa0s-Widgets-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/WidgetsSetup.lua` (AbsorbTracker, BetterWho, CharacterLedger, CombatTrail, DropWatcher, LootHistory, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, SearchMaster, TradeCraft); `core/CoreSetup.lua` (AuraMaster, ConsumableMaster, KickCD, MultiMeters, TradeCraft); `core/FadeSetup.lua` (KickCD, PartyFrameEnhanced); `core/Compat.lua` (PanelMaster); `core/ConsumableMaster.lua` (ConsumableMaster); `core/LibKa0sSkinTester.lua` (LibKa0sSkinTester); `core/MediaSetup.lua` (LootHistory); `core/Namespace.lua` (MultiMeters); `core/PrettyChat.lua` (PrettyChat); `core/RangeMaster.lua` (RangeMaster); `core/Util.lua` (BankLedger); `core/WhatGroup.lua` (WhatGroup); `modules/Anchors.lua` (AuraMaster); `modules/Anchors_Screen.lua` (RangeMaster); `modules/Browser.lua` (BankLedger); `modules/Browser_Chrome.lua` (BankLedger); `modules/Castbar_Handle.lua` (KickCD); `modules/Container.lua` (RangeMaster); `modules/Elements_Indicator.lua` (RangeMaster); `modules/Frame.lua` (WhatGroup); `modules/FrameLayout.lua` (WhatGroup); `modules/FramePicker.lua` (AuraMaster); `modules/HeaderControls.lua` (MultiMeters); `modules/IconGrid_Handle.lua` (KickCD); `modules/Insights.lua` (BankLedger); `modules/Insights_View.lua` (MultiMeters); `modules/ItemSearchHeadIcons.lua` (SearchMaster); `modules/MacroBar.lua` (ConsumableMaster); `modules/Selector.lua` (LibKa0sSkinTester); `modules/SessionWindow.lua` (BankLedger); `modules/Showroom.lua` (LibKa0sSkinTester); `modules/ShowroomControls.lua` (LibKa0sSkinTester); `modules/ShowroomOverlays.lua` (LibKa0sSkinTester); `modules/ShowroomWidgets.lua` (LibKa0sSkinTester); `modules/SimStrip.lua` (KickCD); `modules/Window.lua` (MultiMeters); `modules/Window_Frame.lua` (MultiMeters); `modules/Window_Header.lua` (MultiMeters); `modules/Window_Placement.lua` (MultiMeters); `modules/Wowhead.lua` (SearchMaster); `settings/BandSetDialogs.lua` (RangeMaster); `settings/Blocklist.lua` (PremadeGroupsFilterExtension); `settings/BoxList.lua` (CharacterLedger); `settings/CategoryPools.lua` (ConsumableMaster); `settings/ColumnBlocks.lua` (MultiMeters); `settings/Containers_Display.lua` (RangeMaster); `settings/Containers_SpellChips.lua` (RangeMaster); `settings/MacroBarSlots.lua` (ConsumableMaster); `settings/PresetPicker.lua` (AuraMaster); `settings/Presets.lua` (RangeMaster); `settings/SectionList.lua` (SearchMaster); `settings/Spells.lua` (KickCD); `settings/Spells_Rows.lua` (KickCD); `settings/StatPriority.lua` (ConsumableMaster). **AbsorbTracker was missing from this row until the v1.56.0 sweep**: it looks the major up twice, at `modules/Bar.lua` for `DragHandle` over each unlocked bar and at `modules/Display.lua` for the strip's published height and gap, with no `core/<Name>Setup.lua` seam. **The v1.48.0 `DragHandle` adopters were missing from this row until the v1.55.0 sweep**: AuraMaster joined on it alone, at `modules/Anchors.lua`; ConsumableMaster has a **fourth lookup at `modules/MacroBar.lua`** for the Macro Bar's strip; KickCD has **third and fourth lookups at `modules/Castbar_Handle.lua` and `modules/IconGrid_Handle.lua`** for the cast bar's and each grid's strip (the grid's was in `modules/IconGrid.lua` until KickCD's 2026-10-01 `GI-KC-01` peel moved it out; found by the v1.67.0 sweep). **KickCD was missing from this row until the v1.30.0 sweep**: `settings/Spells.lua` looks the major up twice, at `KickCD@2c6733b:settings/Spells.lua:740` to read the handle gutter off `ROW_BOX.HANDLE_W` rather than restating it, and at `KickCD@2c6733b:settings/Spells.lua:1001` for `ReorderList`. **The v1.61.0 sweep found the gutter read moved**: KC-13 peeled the row builders into `settings/Spells_Rows.lua`, which reads `ROW_BOX.HANDLE_W` at `KickCD@abc06cd:settings/Spells_Rows.lua:287`, and `settings/Spells.lua` keeps the one `ReorderList` lookup, at `KickCD@53afa9d:settings/Spells.lua:789` then. **ConsumableMaster joined at v1.19.0**, on `ReorderList`: `settings/Category.lua`, which drags a priority row to a new position, **plus a second lookup at `ConsumableMaster@9f2b7b7:settings/StatPriority.lua:122`** for the same member, which reads its handle width the same way Category does, **and a third at `ConsumableMaster@0add959:settings/MacroBar.lua:723`** for the Macro Bar's Buttons tab, which drags the bar's slots with the shown ones ahead of a dimmed hidden group (added by the v1.34.0 sweep). It is the second consumer that minor 8 waited for — MultiMeters had recorded the deviation of keeping the widget local, with "a second addon wants an orderable list" written in as the condition that ends it. MultiMeters has a **second lookup at `settings/ColumnBlocks.lua`** for the same member, and the two adopt it from opposite directions: MultiMeters' list has two groups and a clamp at the divide, ConsumableMaster's is flat. Between them they are why the member owns the gesture and no row content — their rows have nothing in common. BankLedger: `modules/Browser.lua`, which is where this widget was lifted FROM — its adoption at v1.11.1 is what found `CloseMenu()`, **plus a second lookup in `modules/Export.lua`, its `LibStub("LibKa0s-Widgets-1.0", true)`** for `CloseMenu()` alone: the popup is a process-wide singleton parented to UIParent, so the export modal's own `Hide()` does not reach it. LootHistory: `core/WidgetsSetup.lua` (`LootHistory@179b0c74:core/WidgetsSetup.lua:85`), the only host to put the lookup behind a NAMED seam file rather than in the surface that draws — `NS.MakeDropdown`, `NS.HasWidgets` and `NS.CloseMenu`, with `HasWidgets` existing so a surface whose only control is a dropdown can learn of a degraded install BEFORE it builds a globally-named frame it would then have to leak. MultiMeters: `modules/Export_Modal.lua` (the lookup moved there from `modules/Export.lua`), the second adopter and the reason the widget was lifted at all; it drives two dropdowns from one export modal and calls `CloseMenu()` on that modal's hide. All of them look the major up once at file load and refuse to draw the surface at all when it answers `nil`. **None passes `glyphFont`** — the glyph column is BankLedger's store-direction case and nothing in either shipped host uses it today, which is why v1.11.0's and v1.11.1's crash on the first click reached both of them and was found by neither's suite. **WidgetsDragHandle minor 4's `tooltipPlace` (and a descriptor's `place`; v1.68.0) has no consumer yet**; AuraMaster adopts it at `modules/Anchors.lua` (AuraMaster#22), so a container's strip tooltip sits beside the strip rather than at the cursor. AbsorbTracker, ConsumableMaster and KickCD pass no hook and draw exactly as before. **WidgetsLineChart minor 1's `LineChart` (v1.69.0) has one consumer at release**: LootHistory adopts it behind a named seam, `NS.MakeLineChart` in `core/WidgetsSetup.lua`, for its Timeline tab; no other host draws a chart. **WidgetsLineChart minor 2's `opts.pxPerPoint` (v1.70.0)** is LootHistory's too, passed through the same seam for a smoother Timeline line. **WidgetsAutocomplete minor 1's `Autocomplete` (v1.70.0) has two consumers named at promotion**, LootHistory (its search box on every tab: History, Insights, Timeline and Holdings, attached in `modules/BrowserFilterBar.lua` through a planned `NS.MakeAutocomplete` seam in `core/WidgetsSetup.lua`, beside `NS.MakeLineChart`) and BankLedger (its browser's search box in `modules/Browser.lua`'s filter bar, through a host seam), which is `library-stack-§7`'s bar. Both adoptions land after the tag, on LootHistory's `feat/2026-10-06-timeline-ledger` and BankLedger's `feat/2026-10-07-autocomplete-typesubtype`; the measured census at the tag finds no host call yet ([`CONSUMERS.md`](api/CONSUMERS.md)), and the next sweep confirms the two sites or corrects them DropWatcher: `core/WidgetsSetup.lua`. **Widgets minor 13 (v1.75.0) adds two promotions, each replacing hand-built copies on `feat/2026-10-22-libka0s-issues-45-58`**: `W.SearchBox` in LootHistory, BankLedger and DropWatcher, and `W.TestStrip` in DropWatcher (moving its own strip into the library), LootHistory, BankLedger and MultiMeters. The v1.75.0 sweep names the sites: `SearchBox` at BankLedger's `modules/Browser.lua` and behind DropWatcher's and LootHistory's `core/WidgetsSetup.lua`; `TestStrip` behind DropWatcher's and LootHistory's `core/WidgetsSetup.lua`, at BankLedger's `modules/Browser.lua` **plus a new lookup at `modules/SessionWindow.lua`** for the session window's strip, and at MultiMeters' **new lookup at `modules/Window.lua`** for each meter window's. **Quick Comms was missing from this row until the v1.75.0 sweep**: `core/WidgetsSetup.lua` publishes `NS.MakeDragHandle` and `NS.MakeCopyWindow`, and `settings/Editors.lua` looks the major up again for `ReorderList`. **Widgets minor 14 (v1.76.0)** adds `W.TestStrip`'s `kind = "sim"` flavor and no member; BankLedger, DropWatcher, LootHistory, MultiMeters and KickCD adopt it in the v1.76.0 run, KickCD as a new `TestStrip` caller. **Planned at v1.77.0**: `DragHandle`'s `spec.level`, `spec.ignoreParentAlpha` and `handle:ApplyLevel()` (WidgetsDragHandle minor 5, `frame-layering-§2`) are to be adopted by AbsorbTracker, AuraMaster, ConsumableMaster, KickCD and QuickComms in M2 of Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`, each in place of its hand re-level after construction. Widgets minor 15 and WidgetsAutocomplete minor 3 clamp the dropdown menu and the autocomplete list to the screen and add no member, so every Widgets host takes them by re-vendoring. DpsRace looks it up at `core/WidgetsSetup.lua`, and Ka0s Skin Tester at `modules/ShowroomControls.lua`, `modules/ShowroomOverlays.lua` and `modules/ShowroomWidgets.lua`. ConsumableMaster has a further lookup at `settings/MacroBarSlots.lua`, MultiMeters at `modules/Window_Frame.lua` and QuickComms at `modules/PreviewWindow.lua`. **Widgets minor 23 (v1.87.0)** adds `W.ContextMenu`'s cascading rows (`submenu`, `radio`, `selected`) and `opts.check`, and no lib-level member; its one intended consumer is Outfitter Reborn, whose `core/WidgetsSetup.lua` `NS.OpenMenu` draws its outfit menu through `W.ContextMenu` today and passes the whole tree as `submenu` rows at its re-vendor (OutfitterReborn `docs/superpowers/plans/2026-11-05-smoke-round-2.md`, Task 3.1). Every other host's menus are flat and take the minor by re-vendoring, with no change. **The v1.87.0 step-9 sweep found four lookups this row did not carry**: PremadeGroupsFilterExtension at `core/WidgetsSetup.lua`, MultiMeters at `modules/Window_Header.lua`, and Ka0s Skin Tester at `modules/Selector.lua` and `modules/ShowroomControls.lua`. **The v1.96.0 sweep found a second QuickComms lookup**, at `settings/CalloutPopup.lua` (two sites, for `W.ContextMenu`'s cascading emote menu), which this cell did not carry. |
| `LibKa0s-Perf-1.0` | AbsorbTracker, AuraMaster, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/PerfSetup.lua` in every host in the Consumers cell. `core/PerfSetup.lua` (AuraMaster's is built at file load, ahead of every module that takes `NS.Perf` as a load-time upvalue) — ConsumableMaster's was at `modules/PerfSetup.lua` when this table was written and is not there now. MultiMeters is the host with the deepest bucket tree, and the only one that NESTS: `renderRow` sits inside `render` because 20 players times 7 columns is 140 cells a pass, and per-row is the only grain at which "the window is slow" becomes "the window is slow because of how many rows it has" (`core/PerfSetup.lua`'s bucket tree, `renderRow` under `render`). A reader must never sum a parent with its children. **Declined** by BankLedger (`LIBKA0S-17`), PanelMaster (`LIBKA0S-31`), PrettyChat (`LIBKA0S-12`) and WhatGroup (`LIBKA0S-15`), all on structural grounds — none has work that runs inside a combat-gated measurement window. WhatGroup declines on two independent reasons: no hot path (zero `OnUpdate`; its one repeating timer, added 2026-08-06, is the teleport-cooldown countdown, armed only while its popup is on screen and doing one cooldown read and one `SetText` a second; otherwise a combat-gated window reaches a roster handler that fires zero times on most pulls and a combat-edge visibility check), **and** the suspend contract — it is a CAPTURE addon, so an inert arm means an LFG apply or an invite-accept inside the window is never recorded and the popup the player joined for silently does not appear. That second reason is LootHistory's, arrived at independently. PrettyChat is the strongest case of the three: a whole-repo sweep finds **zero** `OnUpdate` handlers and tickers, and its only event registration is an opt-in combat-boundary watcher (armed only for the two combat-scoped visibility modes, firing at most twice per fight) beside one one-shot `C_Timer.After(0, …)` on the settings-panel render path, so every bucket would read `0.000` by construction — and its `suspend` would have to restore Blizzard's own chat formats for the duration of the window, visibly flipping the player's chat mid-fight for a capture that can only report zero. **Perf minor 14's report-only bucket `budget` (v1.66.0) has no consumer yet**; each of the six wired hosts may declare ceilings in its `core/PerfSetup.lua` from its committed captures (LibKa0s#1). **Perf minor 15's `false` parent for `Perf.Note` (v1.72.0) has no consumer at release**; DropWatcher adopts it after its re-vendor, for `evaluate` and `quality.gate` where they run outside `Receive` (its 2026-10-14 remediation plan's DW-P24). **LootHistory was missing from this row until the v1.75.0 sweep**: it wired the major in `core/PerfSetup.lua` with its timeline ledger (its spec's §13 F2, five in-combat buckets and `/lh perf`), retiring the performance-§12 exemption this row recorded as a decline |
| `LibKa0s-Lifecycle-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/LifecycleSetup.lua` (AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup); `core/Lifecycle.lua` (AbsorbTracker); `modules/Diagnostics.lua` (LootHistory). `core/LifecycleSetup.lua` (fifteen of the sixteen; **AbsorbTracker's is `core/Lifecycle.lua`**), beside `core/PerfSetup.lua`, which is the seam this major generalizes. Four hosts reach it a second time: AuraMaster from `core/PerfSetup.lua` and `modules/ContainerManager.lua`, PrettyChat from `modules/Override.lua` and `settings/Schema.lua`, WhatGroup from `core/WhatGroup.lua`, and LootHistory from `modules/Diagnostics.lua`, whose diagnostics report names which latch is live (DR-LH-03; added by the v1.61.0 sweep). **This cell named no consumer until the v1.42.0 sweep**, a release after every host had wired it — the fourth time this table has done that, after Media, Env and Launcher. **Lifecycle minor 3's `debug` field (v1.65.0) has no consumer yet**; the debug-gaps run's `DG-<XX>-01` items pass it and delete each host's own edge line. |
| `LibKa0s-Env-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/EnvSetup.lua` in every host in the Consumers cell; `core/Compat.lua` (LootHistory). **This row named no consumer until the v1.19.0 sweep**, which is the second time this table has carried that exact error — the Media row did it at v1.15.0, and the note there says why: the major landed everywhere at once, so there is no first host to notice and no second host to prompt a revisit. A row claiming no consumers is worse than a row that is merely stale, because it reads as a decision rather than as an omission. **LootHistory has a second lookup at `core/Compat.lua`**, where its zone and map readers moved from `core/EnvSetup.lua` so its Sim seam can wrap them (found by the v1.75.0 sweep) |
| `LibKa0s-Pool-1.0` | AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/PoolSetup.lua` (AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, SearchMaster); `core/WidgetsSetup.lua` (TradeCraft). Each host looks it up in `core/PoolSetup.lua` (TradeCraft in `core/WidgetsSetup.lua`, with an inline fallback table) and exposes it as `NS.Pool`, each keeping a local fallback so a degraded install still pools rather than allocating a frame per row per refresh. BankLedger: five sites across four files — `modules/LedgerTable.lua` and `modules/SessionWindow.lua` row pools, plus `modules/Insights.lua` and `modules/InsightsWidgets.lua`, where a nested `ReleaseAll(pool, fn)` hook releases each panel's `_rows`. LootHistory: the heaviest consumer and the leak that motivated the module — `modules/BrowserTable.lua`'s row pool plus ~36 array pools in `modules/Analytics.lua` (bars, swatches, legends, list rows). MultiMeters: `modules/Window.lua`, and the ONLY consumer that takes position from acquire order — the pooled object is the row TABLE, not the frame it wraps, with `row:Release()` as the `before` hook. It is why minor 3 exists: see the CHANGELOG. KickCD: the only KEYED consumer — `modules/IconGrid.lua` keys buttons by spellID through `NewKeyed`/`AcquireKeyed`/`ReleaseAllKeyed` so a cooldown message reaches one widget without a scan, which is why `NewKeyed` was added at minor 2. AuraMaster: an array pool per container for the preview's placeholder elements, with `modules/Preview.lua` its only caller. The live aura buttons are Blizzard's and never come from the pool. **Ordering matters to two of them.** Minor 3's guarantee — a position gets its own object back — is load-bearing for MultiMeters and for AuraMaster, where a re-dressed preview keeps every placeholder in the slot it held (its local fallback reproduces the same backward release). It is inert for the three whose redraws are event-driven and whose figures are plain, and meaningless for KickCD, where the key is the mapping DropWatcher takes the array shape only, for the offer panel's rows (`modules/OfferPanel.lua`) and the compact view's cards and headers (`modules/CompactGroup.lua`); the keyed family is not wired. QuickComms looks it up in `core/PoolSetup.lua` and exposes it as `NS.Pool`. |
| `LibKa0s-Item-1.0` | BankLedger, BetterWho, ConsumableMaster, DropWatcher, LootHistory, OutfitterReborn | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/ItemSetup.lua` (BankLedger, ConsumableMaster, DropWatcher, LootHistory, OutfitterReborn); `modules/CardView.lua` (BetterWho). `core/ItemSetup.lua` (DropWatcher joined with v1.71.0). The adoption plan named BankLedger and LootHistory; **ConsumableMaster is a third that arrived without one**, which is the sort of thing only this sweep finds. MultiMeters is a deliberate NON-consumer and says so upstream — a damage meter has no item surface — so its absence here is a decision rather than a gap, unlike the addons that simply have no reason to look it up. **Item minor 3's `BonusIDsFromLink` (v1.75.0)** is adopted by BankLedger and LootHistory on `feat/2026-10-22-libka0s-issues-45-58`, each replacing its own link walk |
| `LibKa0s-ForeverDB-1.0` | SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/ForeverDBSetup.lua` in every host in the Consumers cell. **At v1.127.0** (Ka0s TradeCraft's plan, Task 0a) minor 5 reads ForeverDB_Full's uncapped source rows in `ItemSources`, `SkinnedFrom`, `VendorPrice` and `VendorPriceAt` while Full is loaded, with `ItemSources`' `origin` and `vendorInfo` (`vendx` stock) and `Status().sources`; Ka0s TradeCraft is the consumer it is cut for and adopts it from its scaffold, and Search Master's answers widen once Full loads. **At v1.117.0** (`ISR3-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_ROUND3/`) minor 4 fills `Spots` from ForeverDB_Full's `spz` and the base `spw` world coordinates (through `WorldToMap`), with an origin, adds `VendorPriceAt` and `vendx` prices, and `FullStatus`, `LoadFull` and `FullCost`; Drop Watcher alone calls them, and owns the policy of when ForeverDB_Full loads. **At v1.116.0** (`ISF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_FEEDBACK/`) minor 3 adds `Object` for Drop Watcher's object sources, and the owner made Drop Watcher ForeverDB's only consumer (that bundle's `03_SPEC.md` §8): Character Ledger's `modules/ForeverDBSources.lua` and Outfitter Reborn's `core/ForeverDBSetup.lua` are deleted in that run, and both keep their vendored LibKa0s unchanged. A change to the adapter's answers now reaches Drop Watcher's Item Search and drop sources alone. **At v1.115.0** (`IS-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH/`) minor 2 adds `SearchItems`, `QuestsForItem`, `RewardFrom`, `StartsQuest` and `SkinnedFrom` for Drop Watcher's Item Search, the only host that calls them; the owner removed Loot History's item sources and Bank Ledger's vendor buy price in that run (its `03_SPEC.md` §5 and §6), so the runtime consumers are Drop Watcher (`core/ForeverDBSetup.lua`), Character Ledger (`modules/ForeverDBSources.lua`) and Outfitter Reborn (`core/ForeverDBSetup.lua`). New at v1.114.0 (`SF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`), the one reader of WoW Forever's optional ForeverDB data addon. The owner named the five consumers on 2026-11-25 (that bundle's `03_SPEC.md` §8 and §9): Drop Watcher's drop sources, Loot History's drops and vendor price, Bank Ledger's vendor buy price, Character Ledger's recipe sources and trainer spots, Outfitter Reborn's quality and required level for an item not in the bags. Each lists `ForeverDB` in `## OptionalDeps`, never `## Dependencies`, and tests on the kit's `mock_foreverdb.lua` (kit revision 61). A change to the adapter's answers reaches exactly those features. |
| `LibKa0s-Recipes-1.0` | SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/RecipesSetup.lua` in every host in the Consumers cell; `modules/Diagnostics.lua` (TradeCraft). New at v1.127.0 (Ka0s TradeCraft's plan, Task 0b): WoW Forever's recipe table and gathering nodes, moved from Ka0s Item Search with the generator. Ka0s TradeCraft is the consumer it is cut for and adopts it from its scaffold (milestone M1 onward); Ka0s TradeCraft looks it up at `core/RecipesSetup.lua`, with a second lookup at `modules/Diagnostics.lua` for its diagnostics line; Ka0s Search Master adopted it too, at `core/RecipesSetup.lua`. |
| `LibKa0s-Verdict-1.0` | DropWatcher, SearchMaster | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/VerdictSetup.lua` in every host in the Consumers cell; `core/Constants.lua` (SearchMaster); `defaults/Profile.lua` (SearchMaster). New at v1.119.0 (`IS-B1` to `IS-B4` of Drop Watcher's plan `docs/superpowers/plans/2026-11-27-itemsearch-split.md`), Drop Watcher's verdict engine promoted on the owner's ruling R4. Drop Watcher adopts it in that run (task C1, `core/VerdictSetup.lua`, one `New(host)` instance whose `reads` are its Compat members) and Ka0s Item Search from its first port (task C3, its own `core/VerdictSetup.lua`, `client = "forever"`); each draws the Comparison page from `Settings`. Both adopted it at v1.119.0, each at `core/VerdictSetup.lua` (Drop Watcher also looks the major up in `core/VerdictViews.lua`, `core/TextParse.lua` and `modules/CollectFeed.lua`; Search Master in `modules/ItemSearchVerdict.lua` and `modules/Diagnostics.lua`). At v1.120.0 each moves onto `StandUp{ lazy = true }` and hands over only the reads it answers itself (Drop Watcher `PlayerRole`, Search Master none). |
| `LibKa0s-Export-1.0` | BankLedger, BetterWho, LootHistory, MultiMeters | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/WidgetsSetup.lua` (BetterWho, LootHistory); `modules/Export.lua` (BankLedger, MultiMeters). New at v1.129.0 (LibKa0s#122, `ISS-LK122` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`): the export serializer (`Serialize`, `Cell`, `Plain`; csv, tsv, Markdown and plain text) and the export modal (`Window`), promoted from the twin `modules/Export.lua` of Ka0s Loot History and Ka0s Bank Ledger and the secret-aware quoter of Ka0s MultiMeters. Ka0s Loot History adopts it on all five History-window tabs, the Farm Details window and the sessions list (that sweep's M6, after its re-vendor of v1.129.0); Bank Ledger and MultiMeters are declined adopters, recorded in that sweep's `DECLINES.md`. Loot History looks it up inside `core/WidgetsSetup.lua`'s export lease (`return LibStub and LibStub("LibKa0s-Export-1.0", true)`), so `docs/api/CONSUMERS.md` reads its consumers by hand. |
| `LibKa0s-Glow-1.0` | DropWatcher, KickCD, QuickComms | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/GlowSetup.lua` in every host in the Consumers cell. `core/GlowSetup.lua` as `NS.GlowLib`. New at v1.75.0, a stateless driver over the host's own vendored `LibCustomGlow-1.0`; the three adopt on `feat/2026-10-22-libka0s-issues-45-58` |
| `LibKa0s-Toast-1.0` | BetterWho, CharacterLedger, CombatTrail, DropWatcher, LootHistory, QuickComms, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/ToastSetup.lua` (CombatTrail, DropWatcher, LootHistory, QuickComms); `modules/Alerts.lua` (CharacterLedger); `modules/PartySummary.lua` (BetterWho); `modules/Tracker.lua` (TradeCraft); `modules/TrackerToast.lua` (TradeCraft). New at v1.79.0 (LibKa0s#60). **Re-derived on 2026-12-01** (LibKa0s#119) from the sibling checkouts (`grep -rl 'LibKa0s-Toast-1.0' ../*/ --include='*.lua'` outside `libs/` and `tests/_kit/`, retired DpsRace left out); the row had named Drop Watcher alone since DpsRace's retirement. Three hosts look the major up in `core/ToastSetup.lua` as `NS.NewToast`, with `NS.ToastStub` as the degraded answer: Ka0s Combat Trail's new-best toast in `modules/BestToast.lua` (inherited from DpsRace's DpsRace#5 toast at the 2026-11-19 merge; one toast at a time, `Toast.PREVIEW` and `soundFile`), Ka0s Drop Watcher's upgrade toast in `modules/Toast.lua`, which keeps its content, its qualification and its combat hold (`Hold` / `Release`) and has taken the Toast minor 4 stack (`stack`, `stackGrow`, `SetStack`; its issue #14), and Ka0s Quick Comms' auto-thank toast in `modules/AutoThank_Toast.lua` (a stack of `C.THANK.STACK` growing `UP`, held in combat). Ka0s Character Ledger looks it up in `modules/Alerts.lua` itself, as `A.NewToast` with `A.ToastStub` (its rank-cap alerts, `stack` and `debug`), with no `core/ToastSetup.lua` seam. Search Master's `tests/wow_mock_search.lua` and Loot History's `tests/test_libka0s.lua` and `tests/test_libka0s_releases.lua` name the major in tests only, so neither is a consumer |
| `LibKa0s-Feed-1.0` | LibKa0sSkinTester, LootHistory | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/FeedSetup.lua` (LootHistory); `modules/ShowroomWidgets.lua` (LibKa0sSkinTester). New at v1.121.0 (Loot History #38; promoted with one consumer on the owner's ruling X1 / plan D24 of 2026-11-27, recorded in [its document](api/Feed/version-1.1.1.1-docs.md)). `core/FeedSetup.lua` as `NS.NewFeed` (it sets `d.owner` to the addon's folder name), with `NS.FeedStub` as the degraded answer and its instance parity case; Loot History's three toast feeds (main, progress, extra) are its callers. The seam lands in Loot History's re-vendor of the unreleased branch (L8 of `docs/superpowers/specs/2026-11-27-libka0s-feed-design.md`), so this row names the planned wiring until the step-9 sweep finds it. A change to the feed's answers reaches Loot History's toasts alone. |
| `LibKa0s-Role-1.0` | ConsumableMaster, DropWatcher, QuickComms | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/Compat.lua` (QuickComms); `core/CompatClient.lua` (DropWatcher); `core/SpecHelper.lua` (ConsumableMaster). New at v1.95.0 (`QFE-LK1`). **This row did not exist until the v1.96.0 sweep.** Both look the major up in `core/Compat.lua` as `RoleLib` and keep `NS.Compat`'s spec and role reads as the call surface: Quick Comms for `Resolve`, `SetOverride` and `SpecsForClass` over its per-character store, with a library-absent ladder of its own; Drop Watcher for `Spec`, and a second time in `core/CompatClient.lua` for `Groups` and `Resolve`. Drop Watcher is the second consumer, so `CLAUDE.md`'s one-consumer deviation row for the major is retired at v1.96.0 (its trigger: a second addon reads the role through it). |
| `LibKa0s-Callout-1.0` | CombatTrail | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/CalloutSetup.lua` (CombatTrail); `core/Database.lua` (CombatTrail). New at v1.96.0 (LibKa0s#85), built for Ka0s Combat Trail's race countdown on the owner's rulings of 2026-11-13 (`docs/superpowers/plans/2026-11-13-callout.md`). Combat Trail adopted it on `feat/2026-11-13-callout`, merged to its `main` on 2026-11-15 vendoring v1.102.0: one `Callout:New` instance in `core/CalloutSetup.lua` replaces its own countdown, its cue sounds and their settings, the `CalloutSettings.lua` tab sits on its Race page and its packs are declared on a `LibKa0s sounds:` line. Combat Trail is in neither step 9's loop nor the other rows of this table yet, and joins both at its first sweep. |
| `LibKa0s-Charts-1.0` | BankLedger, BetterWho, CombatTrail, DropWatcher, LootHistory, MultiMeters | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/ChartsSetup.lua` (BankLedger, BetterWho, CombatTrail, DropWatcher); `modules/AnalyticsCharts.lua` (LootHistory); `modules/Insights.lua` (MultiMeters); `modules/Insights_View.lua` (MultiMeters). New at v1.84.0 (LibKa0s#66). **DpsRace adopted it** (`XX-ADOPT`, DpsRace `3a43be4`): `core/ChartsSetup.lua` looks the major up as `NS.Charts` and builds `NS.ChartsHost()`, and `modules/Results_Insights.lua` draws through both; the v1.86.0 step-9 sweep found the lookup, which this row did not carry. The rest of this cell is the v1.84.0 record. LootHistory draws its Insights tab from its own `modules/AnalyticsCharts.lua` and DpsRace from its private port, `modules/Results_InsightsCharts.lua`; both adopt at this release's re-vendor. BankLedger and DropWatcher are named as later consumers. **The v1.105.0 step-9 sweep finds four lookups**, on each host's default branch: DpsRace `core/ChartsSetup.lua`, LootHistory `modules/AnalyticsCharts.lua`, DropWatcher `core/ChartsSetup.lua` and CombatTrail `core/ChartsSetup.lua`; the Consumers column moves to them. |
| `LibKa0s-Tooltip-1.0` | BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `modules/RowTooltip.lua` (DropWatcher, SearchMaster); `modules/Tooltip.lua` (MultiMeters, TradeCraft); `core/Compat.lua` (LootHistory); `core/CoreSetup.lua` (OutfitterReborn); `core/MacroDisplay.lua` (ConsumableMaster); `core/Tip.lua` (BetterWho); `core/TooltipSetup.lua` (QuickComms); `core/Util.lua` (BankLedger); `modules/Browser_Chrome.lua` (BankLedger); `modules/CardView.lua` (BetterWho); `modules/Chrome.lua` (CharacterLedger); `modules/FarmSessions.lua` (LootHistory); `modules/Frame.lua` (WhatGroup); `modules/HeaderControls.lua` (MultiMeters); `modules/IconGrid_Render.lua` (KickCD); `modules/MacroBar.lua` (ConsumableMaster); `modules/PanelRows.lua` (PremadeGroupsFilterExtension); `modules/ReagentBadges.lua` (TradeCraft); `modules/RecipeList.lua` (TradeCraft); `modules/ShoppingWindow.lua` (TradeCraft); `modules/ShowroomOverlays.lua` (LibKa0sSkinTester); `modules/Style.lua` (CombatTrail); `modules/TreeCard.lua` (TradeCraft); `modules/TreeCardList.lua` (TradeCraft); `modules/TreeChrome.lua` (TradeCraft); `modules/TreeReopen.lua` (TradeCraft); `modules/TreeRows.lua` (TradeCraft); `modules/TreeView.lua` (TradeCraft); `settings/ColumnBlocks.lua` (MultiMeters); `settings/Containers_Display.lua` (RangeMaster); `settings/Containers_SpellChips.lua` (RangeMaster). New at v1.105.0 (`LK-92A`), the placement surface WowAddonStandards v2.112.0 (standalone-windows, *Tooltip placement*) names. The library's own widgets move onto it in the same release (`LK-92B`); every host's own tooltips move at its adoption, not at its re-vendor. |
| `LibKa0s-TooltipBlock-1.0` | BetterWho, CharacterLedger, LootHistory, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/DebugTrace.lua` (SearchMaster); `core/LauncherSetup.lua` (LootHistory); `modules/Chrome.lua` (CharacterLedger); `modules/HoldingsTip.lua` (LootHistory); `modules/ItemSearchKey.lua` (SearchMaster); `modules/ItemSearchTip.lua` (SearchMaster); `modules/ItemSearchTipFonts.lua` (SearchMaster); `modules/NPCSearchTip.lua` (SearchMaster); `modules/RowTooltip.lua` (CharacterLedger); `modules/Tooltip.lua` (TradeCraft); `modules/UnitTip.lua` (BetterWho). New at v1.123.0 (`LK-124B`, LibKa0s#124 part 1 and #116): the tooltip block machinery Ka0s Item Search and Ka0s Loot History each carried, promoted. Four hosts adopted it after the LibKa0s #112 to #125 run. |
| `LibKa0s-IconBrowser-1.0` | LootHistory, OutfitterReborn, QuickComms, SearchMaster | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/IconBrowserSetup.lua` (LootHistory, QuickComms, SearchMaster); `modules/IconBrowserSetup.lua` (OutfitterReborn). New at v1.86.0, promoted from Quick Comms' `settings/IconBrowser.lua` and `settings/IconBrowser_Sources.lua` (OutfitterReborn `docs/superpowers/plans/2026-11-04-sheet-window-feedback.md`, M1). Quick Comms keeps its own copy until its re-vendor (M2), where `settings/IconBrowser.lua` becomes the adapter that calls `IB:New`; Outfitter Reborn's outfit icon picker is its second host (M3). The major's verdict is *zero — planned at v1.86.0* until both call `IB:New`. The v1.87.0 step-9 sweep finds both lookups on the hosts' unmerged branches: Quick Comms at `core/IconBrowserSetup.lua` (`feat/2026-11-04-icon-browser-revendor`) and Outfitter Reborn at `modules/IconBrowserSetup.lua`; the Consumers column moves when they merge. The v1.105.0 step-9 sweep finds both on `master`, so the column names them. Re-derived 2026-12-01 for LibKa0s#123 (`LK-123`) from the sibling checkouts' `master`: Loot History is the third host (`core/IconBrowserSetup.lua`, `IB:New` at `LootHistory@31de917e:settings/PanelTooltip.lua:193`). v1.123.0 adds `IB.Lease`, `IB.Resolve` and `spec.fileIdOnly`, and the Options major's `O.IconChooser` leases a browser; no host calls them yet. |
| `LibKa0s-WaypointArrow-1.0` | CharacterLedger, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/Database.lua` in every host in the Consumers cell; `core/WaypointSetup.lua` (TradeCraft); `modules/ItemSearchWaypoint.lua` (SearchMaster); `modules/WaypointArrow.lua` (CharacterLedger); `modules/Waypoints.lua` (CharacterLedger); `settings/Pages.lua` (TradeCraft); `settings/Trainers.lua` (CharacterLedger). New at v1.99.0, built for Ka0s Character Ledger's waypoint arrow. **This row did not exist until the v1.105.0 sweep**, which finds the lookup at Character Ledger `modules/WaypointArrow.lua` on its `main`. |
| `LibKa0s-Compat-1.0` | AuraMaster, BankLedger, BetterWho, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/Compat.lua` in every host in the Consumers cell; `core/CompatClient.lua` (BankLedger, KickCD, LootHistory); `core/Secrets.lua` (AuraMaster, MultiMeters); `modules/Browser_Chrome.lua` (BankLedger). `core/Compat.lua`, each wiring only the members it calls and keeping `NS.Compat.X` as the call surface: AuraMaster `GetSpellInfo`; ConsumableMaster `GetSpecialization`, `GetSpecializationInfo`, `GetSpellName`, `IsSecret`; KickCD `GetSpecialization`, `GetSpecializationInfo`, `GetSpellCooldown`, `GetSpellInfo`, `GetSpellTexture`, `IsSecret`; LootHistory `GetSpellName`; MultiMeters `GetSpecialization`, `GetSpecializationInfo`, `GetSpellInfo`, `GetSpellTexture`; PartyFrameEnhanced `IsSecret` alone; WhatGroup `GetSpellCooldown`, `GetSpellName`, `GetSpellTexture`; DropWatcher the three guards alone, `IsSecret`, `CanAccess` and `IsSafeKey`; PremadeGroupsFilterExtension `GetSpecialization`, `GetSpecializationInfo`; QuickComms the two guards alone, `IsSecret` and `IsSafeKey`. AuraMaster and MultiMeters have a **second lookup at `core/Secrets.lua`** for the three guards, `IsSecret`, `CanAccess` and `IsSafeKey`. Every host takes the reader arm (a reader answers the documented no-rung value) and, where it wires a guard, the guard arm's one-rung body ([Degradation](api/Compat/version-1-docs.md#degradation)). AbsorbTracker, BankLedger, PanelMaster and PrettyChat keep their own `core/Compat.lua` and do not look the major up (v1.55.0 sweep) |
| `LibKa0s-Bus-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, QuickComms, RangeMaster, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/Bus.lua` (AbsorbTracker, AuraMaster, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, SearchMaster, TradeCraft); `core/Constants.lua` (BankLedger, KickCD, LootHistory, MultiMeters); `core/BusSetup.lua` (PanelMaster); `core/Namespace.lua` (MultiMeters); `modules/Diagnostics.lua` (PartyFrameEnhanced). Two members, adopted separately. **`Catalog`**: `core/Bus.lua` in AbsorbTracker, AuraMaster, ConsumableMaster, PartyFrameEnhanced, DropWatcher and QuickComms; `core/Constants.lua` in BankLedger, KickCD, LootHistory and MultiMeters; `core/BusSetup.lua` in PanelMaster, which offers `Catalog` alone and stubs it as an identity function (PM-12). **`New`, the stand-down record** (four, the hosts whose hand-written records it replaced): `core/Bus.lua` in AbsorbTracker, ConsumableMaster and PartyFrameEnhanced, and MultiMeters' **second lookup at `core/Namespace.lua`**. BankLedger carries the untracked-target stub's full shape but calls only `Catalog`; its receivers keep the addon's own untracked factory. AuraMaster (`core/Bus.lua`) and LootHistory (`core/Constants.lua`) stub `Catalog` alone. KickCD and MultiMeters' `core/Constants.lua` lookup carry no stub table: each falls back inline to the plain declared table (`NS.MSG = Bus and Bus.Catalog(addonName, MSG) or MSG` in KickCD, `Constants.MSG = BusLib and BusLib.Catalog(addonName, MSG) or MSG` in MultiMeters); MultiMeters' full stub sits on the `core/Namespace.lua` lookup, which calls `New`. PartyFrameEnhanced has a **second lookup at `PartyFrameEnhanced@22ee022:modules/Diagnostics.lua:215`**, where its diagnostics report checks the live major (DR-PF-03). PrettyChat and WhatGroup do not look the major up. **PanelMaster and PartyFrameEnhanced's second lookup were missing from this row until the v1.61.0 sweep**; the v1.55.0 sweep had listed PanelMaster among the hosts without it QuickComms calls `Catalog` and `New` from `core/Bus.lua`, with the untracked-target stub on the absent-library path. DropWatcher calls `Catalog` and `New` from `core/Bus.lua`, from its first commit rather than in place of a hand-written record. DpsRace looks it up at `core/Bus.lua`. |
| `LibKa0s-Schema-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `settings/Schema.lua` (AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, LootHistory, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, SearchMaster, TradeCraft); `settings/SchemaSetup.lua` (DropWatcher, KickCD, LibKa0sSkinTester, PremadeGroupsFilterExtension, QuickComms, WhatGroup); `settings/Panel.lua` (ConsumableMaster); `settings/Schema_Paths.lua` (MultiMeters). `settings/Schema.lua` (the first five): the host keeps its rows and hands the runtime to this major, each with the runtime-completing stub `options-ui-§1` names for a degraded install. PrettyChat passes no `resolveRoot` (every row carries its own get/set); BankLedger's and LootHistory's root is the account-wide store, PanelMaster's the active profile, and AbsorbTracker's splits on a leading `global.` segment. AbsorbTracker and PrettyChat look up `LibKa0s-Slash-1.0` in the same file as well (see the Slash row). **The other six adopted it on 2026-09-24 and were missing from this row until the v1.61.0 sweep** (the v1.55.0 and v1.56.0 sweeps had them as not looking the major up): AuraMaster (AM-15) and PartyFrameEnhanced (PF-11) at `settings/Schema.lua`, ConsumableMaster at `settings/SchemaStub.lua` (CM-17), KickCD at `settings/SchemaSetup.lua` (KC-18), MultiMeters at `settings/Schema_Paths.lua` (MM-14) and WhatGroup at `settings/SchemaSetup.lua` (WG-12). The behavior a host crosses on adoption is listed in [Adoption notes](api/Schema/version-2-docs.md#adoption-notes). **Minor 2 (v1.56.0) adds `SetMany`, `row.normalize` and `descriptor.writeThrough`, and no host passed any of them at v1.56.0**: every one of the five instance stubs gains `SetMany` on the re-vendor for surface parity; `writeThrough` is planned for AbsorbTracker and PartyFrameEnhanced (`{ "enabled", "locked" }`), and `SetMany` for the owner-scope batches of ConsumableMaster#39, KickCD#22 and MultiMeters#52, which did not look the major up then. ConsumableMaster's `settings/Panel.lua` carries its own `KCM.Schema:SetMany`, a host method the library's replaces on adoption DropWatcher looks the major up at `settings/SchemaSetup.lua`, with its rows in `settings/Schema.lua` and `settings/SchemaRows.lua`. PremadeGroupsFilterExtension looks the major up at `settings/SchemaSetup.lua`. QuickComms looks the major up at `settings/SchemaSetup.lua`. DpsRace looks it up at `settings/Schema.lua`, Ka0s Skin Tester at `settings/SchemaSetup.lua`. |
| `LibKa0s-Sim-1.0` | AbsorbTracker, BankLedger, BetterWho, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, PartyFrameEnhanced, QuickComms, RangeMaster, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `modules/Sim.lua` (AbsorbTracker, BankLedger, BetterWho, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster); `core/SimSetup.lua` (BankLedger, BetterWho, CharacterLedger, CombatTrail, DropWatcher, KickCD, MultiMeters); `modules/Preview.lua` (CharacterLedger, QuickComms); `modules/TestData.lua` (BetterWho, DropWatcher); `core/Diagnostics_Runtime.lua` (MultiMeters); `core/SimSeam.lua` (LootHistory); `core/TestPreview.lua` (WhatGroup); `core/VerdictSetup.lua` (DropWatcher); `modules/Aggregator_Preview.lua` (MultiMeters); `modules/AutoThank_Toast.lua` (QuickComms); `modules/CastBars.lua` (PartyFrameEnhanced); `modules/Diagnostics.lua` (AbsorbTracker); `modules/SimRoster.lua` (DropWatcher); `modules/SimScenario.lua` (KickCD); `modules/SimWorld.lua` (MultiMeters); `modules/Simulator.lua` (CharacterLedger); `modules/StandIn.lua` (PartyFrameEnhanced); `modules/TargetFrames.lua` (PartyFrameEnhanced); `modules/TargetOfTarget.lua` (PartyFrameEnhanced); `settings/Editors.lua` (DropWatcher). Two lookups in each, the seam and the session (v1.75.0 sweep): BankLedger and DropWatcher at `core/SimSetup.lua` (`Sim:NewSeam`) and `modules/Sim.lua` (`Sim:New`), LootHistory at `core/SimSeam.lua` and `modules/Sim.lua`. New at v1.75.0: DropWatcher migrates its own simulator onto the major, LootHistory and BankLedger gain new simulators, all on `feat/2026-10-22-libka0s-issues-45-58`. Each host keeps its own members on its own table (for example `NS.SimHost`), never on the library instance. MultiMeters and KickCD joined at v1.76.0 (MultiMeters#60, KickCD#38), each at `core/SimSetup.lua` and `modules/Sim.lua`, and MultiMeters has a third lookup at `core/Diagnostics_Runtime.lua`. **The v1.87.0 step-9 sweep found two hosts this row did not carry**: AbsorbTracker at `modules/Sim.lua` and DpsRace at `core/SimSetup.lua`. At v1.120.0 Drop Watcher alone calls `Sim:Cover`, at `core/VerdictSetup.lua`, over its Verdict instance's reads |
| `LibKa0s-Skin-1.0` | AbsorbTracker, AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft, WhatGroup | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/SkinSetup.lua` in every host in the Consumers cell; `core/Database.lua` (AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, PartyFrameEnhanced); `modules/Diagnostics.lua` (BetterWho, CharacterLedger, LibKa0sSkinTester, PremadeGroupsFilterExtension, SearchMaster, TradeCraft); `core/Database_Migrations.lua` (AuraMaster, KickCD, MultiMeters); `modules/HeaderControls.lua` (MultiMeters); `modules/Library_Migrate.lua` (QuickComms); `modules/Selector.lua` (LibKa0sSkinTester); `modules/Showroom.lua` (LibKa0sSkinTester); `modules/ShowroomFonts.lua` (LibKa0sSkinTester); `modules/ShowroomHud.lua` (LibKa0sSkinTester); `modules/ShowroomValues.lua` (LibKa0sSkinTester); `modules/ShowroomWidgets.lua` (LibKa0sSkinTester); `modules/Style.lua` (CombatTrail); `modules/Window.lua` (CharacterLedger); `settings/BoxList.lua` (CharacterLedger); `settings/Containers_Display.lua` (RangeMaster); `settings/OptionsSetup.lua` (AuraMaster). `core/SkinSetup.lua` in each. LootHistory first (`LH-01` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`) and Ka0s Skin Tester from its first commit; the others at v1.80.0's rollout (Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`). New at v1.78.0. Whole-folder vendoring ships the major into every consumer at its re-vendor, and it creates no frame, timer or event until a host calls `Skin:RegisterOwner`. **Step 8 for v1.78.0 is deferred** (only LootHistory re-vendors in leg 1, `LH-RV`); the other consumers stay on v1.77.0 until leg 2, and adopt there. **From v1.79.0** the two adopt the owner overrides and the first-run picker (`LH-01` and `ST-01` of Ka0sAddonsCommonTasks `docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER/`): LootHistory in `core/SkinSetup.lua` and `settings/OptionsSetup.lua`, Ka0s Skin Tester in `core/SkinSetup.lua`, `settings/OptionsSetup.lua` and `modules/ShowroomTextures.lua`; both re-vendor the tag in `LH-02` and `ST-02`. **v1.80.0** adds the surfaces the rollout's M0 inventory asked for (owner tokens, `opts.tokens`, `AliasAceType` and the `TreeGroup` painter, the icon border family, `opts.stockDefault`; `LK-01` to `LK-05` of Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`); the fourteen other addons adopt skins and re-vendor the tag in that run's M2 (`<PFX>-RV`), each adopter's `core/SkinSetup.lua` joining this row then. **v1.81.0** meets the owner's rulings on that rollout's follow-ups (`LK-01` to `LK-11` and `LK-A1` of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`): *Ignore fonts* reaches the HUD, `opts.stockDefault` is retired (Ka0s Default looks like Ka0s Default everywhere), every skin draws HUD text in a face of its own, the custom widgets wear the skin and obey both Scope switches (`panel = true` on a settings page), `Skin:DrawsKey(owner)` is public, the quality colors are the client's exactly and the picker reads "Choose a skin" with the addon's name on its own line; every addon that vendors the major, LootHistory included, re-vendors the tag in that run's M2 (`<PFX>-RV`) and deletes the workarounds it makes unnecessary (`<PFX>-01`). **v1.82.0** meets the owner's skin fonts and feedback batch (`LK-01` to `LK-14` and `LK-A1` of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`): Ka0s Default draws Prototype and Obsidian Expressway, every skin's text and HUD text is as wide as Ka0s Default's (`S.HudFontSize`), text is outlined by default under a per-owner *Font outline* mode (`Skin:SetOutline`, `media.outline`), every element's font flags follow it from skin (`S.FontFlags`, `O.FontGroup`'s `flagsFromSkin`), a skin change resets the font and texture overrides, and a fitted drag handle re-fits its title after every repaint; every addon that vendors the major re-vendors the tag in that run's M2 (`<PFX>-01`), carrying the facade's `FontFlags` and `HudFontSize` and the Options stub's `SkinVerb` in that one commit Further lookups, found by the 2026-10-31 sweep: `core/Database.lua` in AbsorbTracker, AuraMaster, ConsumableMaster, DpsRace, DropWatcher and MultiMeters, `core/Database_Migrations.lua` in KickCD, `modules/Library_Migrate.lua` in QuickComms, `modules/Diagnostics.lua` in PremadeGroupsFilterExtension, `modules/Style.lua` in DpsRace, and in Ka0s Skin Tester `modules/Diagnostics.lua`, `modules/Selector.lua`, `modules/Showroom.lua`, `modules/ShowroomFonts.lua`, `modules/ShowroomHud.lua`, `modules/ShowroomValues.lua` and `modules/ShowroomWidgets.lua`. |
| `LibKa0s-Stepper-1.0` | AuraMaster, BankLedger, BetterWho, CharacterLedger, CombatTrail, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PrettyChat, QuickComms, RangeMaster, SearchMaster, TradeCraft | **Lookups at the 2026-12-29 census (`LibKa0s#180`):** `core/AnnounceSetup.lua` (SearchMaster, TradeCraft); `settings/Panel.lua` (LibKa0sSkinTester, PrettyChat); `core/KickCD.lua` (KickCD); `core/LifecycleSetup.lua` (LootHistory); `core/RangeMaster.lua` (RangeMaster); `core/StepperSetup.lua` (PanelMaster); `modules/FeedRejudge.lua` (DropWatcher); `modules/FeedRestore.lua` (DropWatcher); `modules/Insights.lua` (BankLedger); `modules/ItemSearch.lua` (SearchMaster); `modules/NPCSearch.lua` (SearchMaster); `modules/Preview.lua` (AuraMaster); `modules/Reads.lua` (BetterWho); `modules/Retention.lua` (CombatTrail); `modules/Showroom.lua` (LibKa0sSkinTester); `modules/StatisticsData.lua` (CharacterLedger); `modules/Surfaces.lua` (QuickComms); `modules/Tooltip.lua` (TradeCraft); `modules/WindowHistory.lua` (DropWatcher); `modules/WindowInsights.lua` (DropWatcher); `modules/WindowManager.lua` (MultiMeters); `settings/PresetPicker.lua` (AuraMaster). New at v1.137.0 (LibKa0s#149): a host's long job, one budgeted step a frame. The load-time announcer came at v1.140.0 and `Stepper.Index` at v1.148.0. This row was missing until the 2026-12-29 sweep. |

**A gap the Slash consumers had, found by PrettyChat and closed at Slash minor 10 (v1.34.0).**
Through Slash minor 9, `lib.ParseValue` split the remainder on whitespace and a `string` row took the
first token, so a free-text row could not hold a value containing a **space**: `/pc set <path> You
receive loot: %s` stored `"You"`, and an enum entry with a space in it (an LSM font name) could not be
set at all. The value was stored, no error was raised, and only the echo showed the truncation.
PrettyChat supplied a descriptor `parse`, which slash-commands-§6 sanctions; the same bug later
reached AuraMaster's `container.name`, found by a test agent. From Slash minor 10 a `string` row
takes the whole remainder, trimmed at both ends, and an enum is matched on the full string.
PrettyChat's adapter keeps its `||` unescape; its whitespace half is redundant from v1.34.0.

AbsorbTracker vendors to `libs/LibKa0s/` and is consumer #1 for the five it drove — Core, DebugLog, Slash, Options, Perf. Media is not one of them and never was: it reached all nine consumers in one pass at v1.9.0, so it has no #1. Its `settings/UnitPanel.lua`
is the one non-obvious entry: it **decorates the library instance itself** — `NS.Helpers` *is* the
`lib:New` return, not a wrapper — with the two pieces of the old helpers file that did not
generalize, `ResetAllPositions` and `RenderUnitPanel`. A change to the Options instance surface can
therefore collide with a host member, which no other module can do.

KickCD is consumer #2 for those same five, and two of its wirings are worth knowing about before changing a
descriptor:

- **`LibKa0s-Slash-1.0` had no color codec, and KickCD is why that surfaced.** Fixed in Slash minor
  4: `colorDecode` / `colorEncode` now exist on the Slash descriptor under the same names the
  Options one uses, and `lib.FormatValue` reads the positional shape directly so the common case
  needs no descriptor at all. KickCD had closed the gap with `get`/`parse` closures and then removed
  them by migrating its stored color shape; neither workaround is needed now. The asymmetry
  between the two modules is gone.
- **`RenderRows` pcalls each row** as of OptionsWidgets minor 4, so one corrupt saved value or one
  throwing `values` function costs that row and nothing else — which is what KickCD's own flow
  engine did before it adopted. `RenderGrid` guards its items the same way.

Add each addon here as it adopts a module, so "every consumer" in step 8 is a list rather than a
memory. **AuraMaster is the tenth consumer, and until the v1.30.0 sweep it was on no row of this
table** and not in step 9's loop, although it had shipped carrying v1.29.0. It takes eight majors:
Core, DebugLog, Slash, Options, Media, Env, Pool and Perf. It does not look up Widgets or Item. It
is the host that found the four kit gaps revision 16 closes (#27–#30). **No addon on the standard
remains unadopted.**

**Where v1.75.0 stands (2026-10-22).** Four files are added and eight files' minors move, for the
LibKa0s issues #45-#58 run. Added: `Glow.lua` 1 (the new major `LibKa0s-Glow-1.0`, key 1) and
`Sim.lua` 2, `SimTimeline.lua` 2 and `SimPanel.lua` 2 (the new major `LibKa0s-Sim-1.0`, key 2.2.2;
the step panel is Sim-private, and `W.StepPanel` was withdrawn; key 1.1.1 was carried only by the
local tag, before `Start` read the scenarios live and handed `prepare` the host's start fields, and key 2.2.1 only by the local tag before the panel's picker read its scenario at use). Moved: `Item.lua` 3
(`BonusIDsFromLink`), `Widgets.lua` 13 (`SearchBox`, `TestStrip`; key 13.1.4.3.2), `OptionsTabs.lua`
9 (`O.__releaseChrome` no longer exported; Options key 29.2.34.2.5.9.1.7.4.2.1),
`DebugLogDiagnostics.lua` 3 (the identity header names Glow and Sim; DebugLog key 20.3.1), and the
comment-only `Core.lua` 11, `DebugLog.lua` 20, `OptionsIdList.lua` 5 and `PerfPanel.lua` 7 (Perf key
15.1.1.7). The payload is now seventeen majors across forty files. The kit moves to **revision 41**,
carrying revision 40's icon declaration and `tools/prune-icons.lua` with it. No `NEEDS_*` floor
rises; one `__` member leaves the Options instance under the narrowed `__` clause, and the Widgets
and Item surfaces gain members that a stub pinned by name must mirror. Built to standard v2.86.0.
Released on `feat/2026-10-22-libka0s-issues-45-58` with a **local** tag only, movable until
finalize (OWNER_SCOPE B): a Sim gap that DropWatcher's migration or the LootHistory and BankLedger
simulators find lands additively here on the run branch, the local tag moves, and each affected
addon takes an RV2 refresh. **Step 8 is all fourteen roster consumers**, each on its own
`feat/2026-10-22-libka0s-issues-45-58`, run through the installed
`/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.4.0 knows the `LibKa0s icons:` declaration and
the prune), each declaring its icons and writing its README credits as above.

**Where v1.74.0 stands (2026-10-19).** One file is added and one file's minor moves, for Ka0s
Quick Comms' icons-and-polish batch: `MediaIcons.lua` 1 (generated by
`tools/artwork/icon_cleaner.py`, paired on the shell's minor) and `Media.lua` 5 (`lib.ICON_SETS`,
prefix resolution in `lib.Icon`, `lib.IconAuthor`), so `LibKa0s-Media-1.0` is key 5.1 and the
payload is now fifteen majors across thirty-six files. `ICONS` grows from 113 names to 5,836 and
the art from about 0.2 MB to about 28 MB, which every consumer carries on its next re-vendor. The
kit stays at **revision 39**. No `NEEDS_*` floor rises and no member is removed; two are added
(`ICON_SETS`, `IconAuthor`), so a Media degradation stub pinned by name gains them. Built to
standard v2.84.0. Released on `feat/2026-10-19-icons-and-polish` with its release run and a
**local** tag; the branch is pushed, and the merge to `master` and the tag push wait on the owner.
**Step 8 is Quick Comms alone for now**, re-vendoring from the local tag on its own
`feat/2026-10-19-icons-and-polish`; the owner re-vendors the other thirteen later, and Game-icons'
CC BY attribution in each consumer is tracked by LibKa0s#55.

**Where v1.73.0 stands (2026-10-18).** One file is added and one file's minor moves, for Ka0s
Quick Comms' When tab: `OptionsDrawer.lua` 1 (`O.Drawer`) and `Options.lua` 29, which attaches it
and has `RefreshPanel` take a drawer's body ctx back to its page (`LibKa0s-Options-1.0` key
29.2.34.2.4.8.1.7.4.2.1). The payload is now fifteen majors across thirty-five files. The kit stays
at **revision 39**. No `NEEDS_*` floor rises and no member is removed; one is added (`O.Drawer`), so
an Options degradation stub pinned by name gains a no-op. The drawer has one consumer, ratified as
`CLAUDE.md`'s second `library-stack-§7` row. Built to standard v2.83.0. Built on
`feat/drawer-widget` and **not tagged, merged or pushed**, with no release run: those wait on the
owner. **Step 8 is every consumer**: Quick Comms re-vendors from the branch head on its own
`feat/when-drawers`, and the other thirteen after the tag.

**Where v1.72.0 stands (2026-10-14).** No file is added and one file's minor moves, from Ka0s Drop
Watcher's 2026-10-14 review and audit: `Perf.lua` 15 (`LibKa0s-Perf-1.0` key 15.1.1.6), whose
`Perf.Note` takes `false` as the parent of an observation made at top level. The payload is still
fifteen majors across thirty-four files. The kit moves to **revision 39**: `M.__fireUnconditional`
reaches a handler registered under a method name after unregister, and the new `testkit/latch.lua`
publishes `Kit.assertLatchHoldOrder`. No `NEEDS_*` floor rises and no member is added or removed.
What a consumer owes is the whole-folder copy of both payloads and the provenance line; a
stand-down case that now reaches a method-name handler may go red for a real reason. Built to
standard v2.81.0. Built on `feat/2026-10-14-drop-watcher-review-audit` and **not tagged, merged or
pushed**: the tag waits on the owner's approval of the merge. **Step 8 is every consumer**:
DropWatcher re-vendors from the branch head on its own `feat/2026-10-14-drop-watcher-review-audit`,
and the other thirteen after the tag.

**Where v1.71.0 stands (2026-10-07).** No file is added and six files' minors move, all from the
2026-10-07 review and standards audit: `WidgetsLineChart.lua` 3 and `WidgetsAutocomplete.lua` 2
(`LibKa0s-Widgets-1.0` key 12.1.4.3.2), `Slash.lua` 20 and `SlashParse.lua` 2 (`LibKa0s-Slash-1.0`
key 20.2), `Env.lua` 2, and `OptionsIdList.lua` 4 (`LibKa0s-Options-1.0` key
28.2.34.2.4.8.1.7.4.2), so the payload is still fifteen majors across thirty-four files. The kit
moves to **revision 38**: `--list`'s Totals count only the cases that run, and the new
`testkit/secrets.lua` publishes `Kit.secret`. No `NEEDS_*` floor rises and no existing member is
removed. What a consumer owes is the whole-folder copy of both payloads, the provenance line, and
`docs/test-cases.md` regenerated in the same commit (revision 38 changes its Totals table);
WhatGroup also adopts `Kit.secret`. Built to standard v2.77.0. Built on
`feat/2026-10-07-review-audit-remediation`, tagged locally, **not merged or pushed**; push, merge
and tag push wait on the owner's go-ahead. **Step 8 is every consumer**, each on its own
`feat/2026-10-07-review-audit-remediation`, re-vendoring from the local tag.

**Where v1.70.0 stands (2026-10-07).** One file is added and one existing file's minor moves:
`WidgetsAutocomplete.lua` 1 (`lib.Autocomplete` and `lib.AUTOCOMPLETE`) and `WidgetsLineChart.lua`
1 to 2 (`opts.pxPerPoint`), so `LibKa0s-Widgets-1.0` is key 12.1.4.2.1 and the payload is now
fifteen majors across thirty-four files. The kit stays at **revision 37**. No `NEEDS_*` floor rises
and no existing member is removed. The autocomplete is promoted with two consumers named
(LootHistory and BankLedger), so `library-stack-§7`'s bar is met and no deviation row is added. The
line chart still has one consumer, so this release reaches the re-check trigger of `CLAUDE.md`'s
`library-stack-§7` row ("one release passes after v1.69.0 with no second consumer named"): the
choice between that row and moving the chart back into LootHistory is reopened for the owner. The
row is left as written until the owner rules; this release does not decide it. What a consumer owes is the whole-folder
copy of both payloads and the provenance line. Built on `feat/2026-10-06-line-chart`, tagged
locally, **not merged or pushed**; push, merge and GitHub release wait on the owner's go-ahead.
**Step 8 is every consumer**: nine add a commit to `feat/2026-10-06-revendor-libka0s-v1.69.0`,
LootHistory re-vendors on `feat/2026-10-06-timeline-ledger` and BankLedger on
`feat/2026-10-07-autocomplete-typesubtype`. Since merged to `master` (`a8b008f`) and the tag pushed,
on the owner's go-ahead (2026-10-07); the GitHub release is not used for this library (tags only).
The owner has since ruled on the line chart (2026-10-07): it stays in LibKa0s, the `library-stack-§7`
row is an accepted deviation, and its re-check trigger is now "a second addon draws a chart (then
the row is retired), or the chart's API needs a breaking change".

**Where v1.69.0 stands (2026-10-06).** One file is added and no existing file's minor moves:
`WidgetsLineChart.lua` 1 (`LibKa0s-Widgets-1.0` 12.1.4.1), the line chart (`lib.LINE_CHART`,
`lib.ChartMath` and `lib.LineChart`), so the payload is now fifteen majors across thirty-three files.
The kit moves to **revision 37**: the new `mock_lines.lua` answers `CreateLine` on every tracked frame
with a recording Line. No `NEEDS_*` floor rises and no existing member is removed. The chart has one
consumer at release (LootHistory), which `library-stack-§7` asks two of; that is a row in
`CLAUDE.md`'s `## Documented deviations`. What a consumer owes is the whole-folder copy of both
payloads and the provenance line. Built on `feat/2026-10-06-line-chart`, tagged locally, **not
merged or pushed**; push, merge and GitHub release wait on the owner's go-ahead.
**Step 8 is every consumer**, each on `feat/2026-10-06-revendor-libka0s-v1.69.0`. Since merged to
`master` (`a8b008f`, together with v1.70.0) and the tag pushed, on the owner's go-ahead (2026-10-07).

**Where v1.68.1 stands (2026-10-04).** No LibStub minor moves and no file is added, so the payload
is still fifteen majors across thirty-two files, byte-identical to v1.68.0's. The kit moves to
**revision 36**: `run-automated-tests.sh` names `/dev-copilot:bump-version` in the `RESULTS.md` lead-in
where it named `/wow-addon:bump-version`, and three runner comments and one `test_eol.lua` comment
follow the same rename (the `wow-addon` plugin was merged into `dev-copilot`). No `NEEDS_*` floor
rises, no member is added or removed and no kit case is renamed. What a consumer owes is the
whole-folder copy of both payloads and the provenance line. Built on
`feat/2026-10-04-dev-copilot-rename`, and **not merged**: steps 1-7 are done on that branch, the
release record and its `ANALYSIS.md` riding in the second commit; the tag, the merge and the tag's
push wait on the owner's go-ahead.
**Step 8 is every consumer**, one re-vendor item each in the rename's Stage B.

**Where v1.68.0 stood (2026-10-02).** One LibStub minor moves and no file is added:
`WidgetsDragHandle.lua` 4 (`LibKa0s-Widgets-1.0` 12.1.4), so the payload is still fifteen majors across
thirty-two files. The kit stays at **revision 35**; no `NEEDS_*` floor rises and no member is added or
removed. It is the library's half of AuraMaster#22: the drag handle's spec gains `tooltipPlace` (and its
tooltip descriptor `place`), a host hook that owns the tooltip by `UIParent` at `"ANCHOR_NONE"`, shows it,
and lets the host anchor it beside the strip, falling back to the cursor owner when the hook raises or
does not answer `true`. A host that sets neither field draws exactly as on v1.67.0. What a consumer owes
is the whole-folder copy of both payloads and the provenance line; AuraMaster's adoption of the hook is
its own item. Built on `feat/2026-10-02-drag-attach`, since merged, with the tag `v1.68.0` published;
all eleven consumers have taken its step 8.

**Where v1.67.0 stood (2026-10-02).** Three LibStub minors move and no file is added: `Core.lua` 10
(`LibKa0s-Core-1.0` 10), and `Options.lua` 28 with `OptionsIdList.lua` 3 (`LibKa0s-Options-1.0`
28.2.34.2.3.8.1.7.4.2), so the payload is still fifteen majors across thirty-two files. The kit stays at
**revision 35**; no `NEEDS_*` floor rises and no member is added or removed. It is the library's half of
the 2026-10-02 census adoption: `MakeResizable` gains `canResize`, `onResizeStop` and `gripParent`
(#41), and an `O.IdList` help mark takes its default art from the descriptor's `addonName` only when
the client reports that addon loaded (#42). What a consumer owes is the whole-folder copy of both
payloads and the provenance line; the hosts' adoptions of the new fields are their own items. Built on
`feat/2026-10-02-libka0s-census-adoption`, and **not merged**: steps 1-7 are done on that branch, the
tag `v1.67.0` exists **locally only**, on it, and the tag's push and the branch's merge wait on the
owner's go-ahead. **Step 8 is every consumer**, one re-vendor item each in the run (`CA-<XX>-RV`).

**Where v1.66.0 stood (2026-10-01).** Six LibStub minors move and four files are added:
`Slash.lua` 19 and the new `SlashParse.lua` 1 (`LibKa0s-Slash-1.0` 19.1), `Widgets.lua` 12 and the new `WidgetsReorder.lua` 1
(`LibKa0s-Widgets-1.0` 12.1.3), `DebugLog.lua` 19 (`LibKa0s-DebugLog-1.0` 19.2.1), `OptionsWidgets.lua`
34 and `OptionsTabs.lua` 8 (`LibKa0s-Options-1.0` 27.2.34.2.2.8.1.7.4.2), and `Perf.lua` 14 and the new
`PerfSampler.lua` 1 and `PerfCommands.lua` 1 (`LibKa0s-Perf-1.0` 14.1.1.6), thirty-two files now. The kit moves to **revision 35**,
which adds `testkit/lizard_sighted.lua` and `testkit/test_lizard_sighted.lua`: the complexity suite
measures a sanitized shadow of the tree and fails on a function-count parity mismatch
(WowAddonStandards#6). No `NEEDS_*` floor rises and no member is added or removed. It is the library's
half of the 2026-10-01 GitHub issue pass: two peels (#7, #36), two test-suite splits (#35, #38), the
host's `L` in every parse refusal (#40), a declared parent in the record (#12), report-only Perf
budgets (#1), `RenderGrid`'s `parent` and `opts.gap` (KickCD#10), three opt-in `RenderTabbedSchema`
fields (AbsorbTracker#32), and every function the sighted suite revealed here brought to CCN 15 or
under. What a consumer owes is the whole-folder copy of both payloads and the provenance line, and
`test_lizard_sighted` wired in `tests/run.lua`; the `CHANGELOG.md` block's *What a consumer owes* has
the rest. Built on `feat/2026-10-01-github-issue-pass`, and **not merged**: steps 1–7 are done on
that branch, the tag `v1.66.0` exists **locally only**, on it, and the tag's push and the branch's
merge wait on the owner's go-ahead. **Step 8 is every consumer**, one re-vendor item each in the run
(`GI-<XX>-RV`).

**Where v1.65.0 stood (2026-10-01).** Eleven LibStub minors move and one file is added: `Slash.lua`
18 (`LibKa0s-Slash-1.0` 18), `DebugLog.lua` 18 and the new `DebugLogGates.lua` 1
(`LibKa0s-DebugLog-1.0` 18.2.1, twenty-eight files now), `Options.lua` 27 with `OptionsRegistry.lua` 2,
`OptionsWidgets.lua` 33, `OptionsIds.lua` 2, `OptionsIdList.lua` 2, `OptionsTabs.lua` 7 and
`OptionsNav.lua` 2 (`LibKa0s-Options-1.0` 27.2.33.2.2.7.1.7.4.2), `Launcher.lua` 5 and `Lifecycle.lua` 3.
The kit stays at **revision 34**; no `NEEDS_*` floor rises. It is the library's half of the
2026-09-30 debug-gaps run (G1 to G5): Slash's and Lifecycle's descriptors take the host's gated
`debug(tag, message)` sink as Launcher's and Options' already did, and each module writes its own
refusals and edges through it (the dispatcher's refusals, the combat lock's refusals and the park's
flush, the latch's stand-down and stand-up edges); the console gains change gates (`DebugOnce`,
`DebugChanged`, `DebugForget`) that `Clear()` and the enable edge re-arm, an `onClear` hook, and an
at-enable queue (`DebugAtEnable`) that Launcher's `debugAtEnable` field feeds, so its dependency
lines land the first time logging is turned on. A descriptor that passes none of it is silent, as
through v1.64.0. What a consumer owes is the whole-folder copy of both payloads and the provenance
line, **four members on any DebugLog degradation stub a by-name `assertSurfaceParity` case checks**,
and, to adopt, `debug` on every descriptor that takes it with the host's duplicate lines and
hand-rolled gates deleted; the `CHANGELOG.md` block's *What a consumer owes* has the rest. Built on
`feat/2026-09-30-libka0s-debug-gaps`, and **not merged**: steps 1–7 are done on that branch, the tag
`v1.65.0` exists **locally only**, on it, and the tag's push and the branch's merge wait on the
owner's go-ahead. **Step 8 is every consumer**, one adoption item each in the run (`DG-<XX>-01`).
Since merged to `master` (`512d2c8`) and the tag pushed, on the owner's go-ahead.

**Where v1.64.0 stood (2026-09-30).** Five LibStub minors move: `Core.lua` 9
(`LibKa0s-Core-1.0` 9), `DebugLog.lua` 17 and `DebugLogDiagnostics.lua` 2 (`LibKa0s-DebugLog-1.0`
17.2), `Widgets.lua` 11 (`LibKa0s-Widgets-1.0` 11.3) and `PerfPanel.lua` 6 (`LibKa0s-Perf-1.0`
13.6), and the kit moves to **revision 34**, which adds one file, `testkit/mock_resize.lua` (revision
33), and has the diagnostics contract expect a run to turn logging on (34); no `NEEDS_*` floor rises and no
payload file is added. It is the library's half of the 2026-09-30 resizable-windows item: one
guarded Core helper, `MakeResizable`, and the debug console, every copy window and the perf panel
(width only) resizable from a bottom-right grip, the size kept on the frame for the session and
today's defaults unchanged. It also carries, folded in before the tag was published, the
orange **Diagnostics** link in the console's title bar (addendum A1): DebugLog went to 15 for the
resize and on to 16 for the link, so a copy at 16 wins over the 15 an earlier re-vendor on the
rollout branch carries; and then the owner's call that running the report turns debug logging on
for the session (addendum A2, `debug-logging-§14` at v2.71.0): `DebugLogDiagnostics` went to 2 and
DebugLog to 17, so that pair wins over the 16.1 the AuraMaster preview carries. What a consumer owes is the whole-folder copy of both payloads and the
provenance line, **and a `MakeResizable` member on any Core degradation stub a by-name
`assertSurfaceParity` case checks** (a function answering nil), in the same commit; the
`CHANGELOG.md` block's *What a consumer owes* has the rest. Built on
`feat/2026-09-30-debug-logs-and-resize`, and **not merged**: steps 1–7 are done on that branch, the
tag `v1.64.0` exists **locally only**, on it, and the tag's push and the branch's merge wait on the
owner's go-ahead. **Step 8 is every consumer**, one re-vendor item each in the rollout
(`DL-<XX>-01`).

**Where v1.63.0 stood (2026-09-29).** One LibStub minor moves: `Slash.lua` 17
(`LibKa0s-Slash-1.0` 17), and the kit moves to **revision 32** (a README-only count correction);
no `NEEDS_*` floor rises and no file is added. It is the library's half of the 2026-09-29 `profile` verb rollout: the descriptor field
`profiles`, `Sl:CliProfile`, `Sl:ProfileSwitch`, `lib.ProfileNames` and nine `PROFILE_*` strings,
with `profile` kept out of `lib.LIVE_VERBS`. What a consumer owes is the whole-folder copy of both
payloads and the provenance line, **and, in six of the eleven, two members on its Slash degradation
stub in the same commit**. A consumer whose suite runs the kit's by-name
`T.assertSurfaceParity(<stub>, "LibKa0s-Slash-1.0", ignore)` against the live dispatcher goes red
on the copy alone, whether or not it wires the verb: the by-name form reads `Kit.publicMembers` of
the live instance its runner registered with `Kit.setSurfaceSource`, not the member manifest, and
that instance now carries `CliProfile` and `ProfileSwitch`. The stub carries **both**, each
printing the library-absent line, or names `ProfileSwitch` in that call's `ignore` list. Measured on
2026-09-29 with each consumer's `master` cloned into a scratch directory and the v1.63.0 payloads
dropped in: AbsorbTracker, AuraMaster, KickCD, PartyFrameEnhanced, PrettyChat and WhatGroup each fail
that one case (`CliProfile is missing (live: function); ProfileSwitch is missing (live: function)`)
and nothing else; BankLedger, ConsumableMaster, LootHistory, MultiMeters and PanelMaster stay green,
because their Slash parity case compares two tables they build themselves, or they have none. The
Slash version-17 document's *Compatibility* section has the detail. Wiring the verb itself (a
COMMANDS row, the `profiles` field, `"profile"` in its `liveVerbs`) is its own item. Built on
`feat/2026-09-29-smoke-and-profile`, and **not merged**: steps 1–7 are done on that branch, the tag
`v1.63.0` exists **locally only**, on it, and the tag's push and the branch's merge wait on the
owner's go-ahead. **Step 8 is every consumer**, one re-vendor item each in the rollout.

**Where v1.62.0 stood (2026-09-26).** Three LibStub minors move and four files are added:
`Options.lua` 26, `OptionsWidgets.lua` 32 and `OptionsTabs.lua` 6, and the new `OptionsRegistry.lua`,
`OptionsIds.lua`, `OptionsIdList.lua` and `OptionsCombat.lua` at 1 each (`LibKa0s-Options-1.0`
26.1.32.1.1.6.1.7.4.1, twenty-seven files now), and the kit moves to **revision 31**; no `NEEDS_*`
floor rises and no member, descriptor field or row field changes. It is the library's half of the
2026-09-26 automated-tests sweep: four peels, moves along real seams with no behavior change, that
empty `layout-§1`'s census (issues #32 and #33) and take the six band entries carried past
`automated-tests-§4`'s shelf life off notice, the suite splits that go with them, and two runner
fixes (an empty watch-list table prints `None.`; a file `Kit.layoutCap.exempt` names leaves the band
table). What a consumer owes is the whole-folder copy of both payloads and the provenance line; a
copy missing a new Options file fails at call time (see *Re-vendoring consumers* above), and a kit copy
missing `inventory.lua`, `prose_coverage.lua` or `prose_selftests.lua` fails at load. Built on
`feat/2026-09-26-automated-tests-sweep`, stacked on v1.61.0 (`cf38896`), and **not merged**: steps
1–7 are done on that branch, the tag `v1.62.0` exists **locally only**, on it, and the tag's push
and the branch's merge wait on the sweep's finalize. **Step 8 is every consumer**, one re-vendor item
each in the sweep (`<P>-ATS-RV`).

**Where v1.61.0 stood (2026-09-26).** Three LibStub minors move and one file is added:
`Options.lua` 25, `OptionsTabs.lua` 5 and the new `OptionsNav.lua` 1 (`LibKa0s-Options-1.0`
25.31.5.7.4.1, twenty-three files now), and the kit stays at **revision 27**; no `NEEDS_*` floor
rises. It is the library's half of the Ka0s WoW Addon Standard v2.69.0's nav rail (`options-ui-§13`,
`options-ui-§14`): `O.NavRail`, the pinned first level of a page that edits one instance out of many,
and `lib.__railInset`, the one inset the strip, the content panel and the scroll read, so a page with
no rail lays out exactly as at v1.60.0. AuraMaster#6 asked for it: its Containers page folds the
Filters, Layout, Bars, Icons and Text sub-pages under the rail. What a consumer owes is in the
`CHANGELOG.md` block: the copy, the provenance line, and a `NavRail` no-op in an Options degradation
stub pinned by name. Built on `feat/2026-09-26-settings-redesign`, stacked on v1.60.0 (`bed0eb1`),
and **not merged**: steps 1–7 are done on that branch, the tag `v1.61.0` exists **locally only**, on
it, and the tag's push, the branch's merge and `master`'s push wait on the owner's go-ahead.
**Step 8 is AuraMaster alone**, as v1.59.0's was; the other ten consumers stay on v1.60.0 until they
take the rail (MultiMeters#55 and KickCD#33 are next) or a later release.

**Where v1.60.0 stood (2026-09-26).** Three LibStub minors move and one file is added:
`DebugLog.lua` 14 and the new `DebugLogDiagnostics.lua` 1 (`LibKa0s-DebugLog-1.0` 14.1, twenty-two
files now) and `Slash.lua` 16, and the kit moves to **revision 27**; no `NEEDS_*` floor rises. It is
the library's half of the Ka0s WoW Addon Standard v2.68.0's diagnostics dump (`debug-logging-§14`):
the report helper, `diagnostics` on `LIVE_VERBS`, the kit's shared `test_diagnostics_contract.lua`,
and a debug buffer of **3000** lines (was 1500) with a compaction slack of **128** (was 64), sized by
the owner's in-client measurement of the copy window on 2026-09-26 (3000 lines cost 246 ms against a
250 ms limit at 120 columns; 5000 cost 378 ms and was sluggish by hand). What a consumer owes is in
the `CHANGELOG.md` block: the copy, the kit, the provenance line, three stub members and any literal
1500 in its suite. Built on `feat/2026-09-25-diagnostics-rollout`, stacked on v1.59.0 (`53c141a`),
and merged to `master` (`db0c54a`) with the owner's approval. Steps 1–7 are done on `master` and
the tag `v1.60.0` exists **locally only**; its push, and `master`'s, wait on the owner's check.
**Step 8 is every consumer**, one re-vendor item each in the rollout (its M3).

**Where v1.59.0 stood (2026-09-25).** One LibStub minor moves, `WidgetsDragHandle.lua` 3
(`LibKa0s-Widgets-1.0` 10.3), and the kit stays at **revision 26**; no `NEEDS_*` floor rises. It is
an opt-in close mark on `DragHandle` (`spec.onClose`, `closeIcon`, `closeTooltip`), asked for by
AuraMaster's feedback batch 8 (`CX-1`): an X the help mark's size and tint, immediately left of it,
with the label kept centered by a reserve that grows on both sides. A host that passes no `onClose`
draws exactly what it drew at v1.58.0, and a suite case pins that as literals. What a consumer owes
is in the `CHANGELOG.md` block: the copy and the provenance line, and nothing more unless it adopts
the X. No member moves, so no degradation stub does. Steps 1–7 are done in this repository on
`feat/2026-09-25-draghandle-close` and the tag `v1.59.0` exists **locally only**. **Step 8 is
AuraMaster alone** (batch 8, `D3`), taken on its `feat/2026-09-25-feedback-batch8` branch against
the local tag; ConsumableMaster, KickCD and AbsorbTracker take v1.59.0 on their next re-vendor, and
the tag's push waits on the owner's approval of the merge.

**Where v1.58.0 stood (2026-09-24).** One LibStub minor moves, `Launcher.lua` 4
(`LibKa0s-Launcher-1.0` 4), and the kit stays at **revision 26**; no `NEEDS_*` floor rises. It is the
click behavior the Ka0s WoW Addon Standard v2.67.0 makes a library-drawn MUST (`launcher-§2`, M6 of
the 2026-09-23 remediation): left-click opens the settings panel on every host in either state, and
right-click opens the client's context menu of the toggles the descriptor supplies (*Enabled*,
*Locked*, *Test mode*, *Show window*), the last three grayed while the addon is disabled. What a
consumer owes is in the `CHANGELOG.md` block: the copy and the provenance line, and in
`core/LauncherSetup.lua` the accessor-and-toggle pairs the addon really has, wired to the handlers
its slash verbs use, with `onClick`, `leftClickLabel`, `disabledLine` and `slash` deleted. No member
moves, so no degradation stub does. Steps 1–7 are done in this repository and the tag `v1.58.0`
exists **locally only**; it is cut on this branch after v1.57.0's, and leaves v1.56.0's and
v1.57.0's where they are. **Step 8 is the M6 re-vendor items**, which supersede the M5 ones for any
consumer not yet re-vendored: each takes v1.58.0 on its `feat/2026-09-23-review-audit-remediation`
branch against the local tag, and the push of all three tags waits on the owner's approval of the
merge.

**Where v1.57.0 stood (2026-09-24).** One LibStub minor moves, `Launcher.lua` 3
(`LibKa0s-Launcher-1.0` 3), and the kit stays at **revision 26**; no `NEEDS_*` floor rises. It is the
status tooltip the Ka0s WoW Addon Standard v2.66.0 makes a library-drawn MUST (`launcher-§1`, M5 of
the 2026-09-23 remediation): the library always sets the LDB object's `OnTooltipShow`, draws the
fixed status block and click hints, and calls a host's `onTooltipShow` inside it to append the
addon's own lines. What a consumer owes is in the `CHANGELOG.md` block: the copy and the provenance
line, and in `core/LauncherSetup.lua` the new `version`, `leftClickLabel`, `isLocked` and
`isTestMode` where the addon has them, with any title, version, status line or click hint its own
hook drew deleted (anti-pattern #89). No member moves, so no degradation stub does. Steps 1–7 are
done in this repository and the tag `v1.57.0` exists **locally only**; it is cut on this branch
after v1.56.0's, which it leaves where it is. **Step 8 is the M5 re-vendor items**, taken on each
consumer's `feat/2026-09-23-review-audit-remediation` branch against the local tag, and the push of
both tags waits on the owner's approval of the merge, as v1.56.0's does.

**Where v1.56.0 stood (2026-09-24).** Twelve majors' minors move and none is added: Core 8, Item 2,
Media 4, Bus 2, Lifecycle 2, Launcher 2, Slash 15, DebugLog 13, Perf 13 (key 13.5), Widgets 10 (key
10.2), Schema 2 and Options 24.31.4.7.4; Env, Compat and Pool do not move, and the kit is at
**revision 26**. No `NEEDS_*` floor rises. The `CHANGELOG.md` block's *What a consumer owes* section
is the list a re-vendor works from: three new Core members and `SetMany` on the Schema instance for
every stub under `Kit.assertSurfaceParity`, and six behavioral kit flips (frames start shown, the
AceDB fake raises, `EventRegistry` is recorded, lone CRs, the store-root prose files, `§` in case
names), each of which can redden a suite that was green on revision 25. **Steps 1–7 are done**:
the gates are green, the standards pointer reads v2.65.0, the release run is committed with its
`ANALYSIS.md`, which carries the collection dry-run of this payload per addon, and the tag
`v1.56.0` exists **locally only**. **Step 8 waits on the owner's approval** of this branch's
merge; only then is the branch merged and `git push origin v1.56.0` run. Each consumer's
`tests/test_vendor_sync.lua` resolves the tag from the local sibling checkout, so the re-vendors can
be prepared on branches against the local tag before it is pushed. The one ruling owed before the
tag could be pushed or re-vendored is made: `CreateOptionsPanel`'s combat park stays, and the
standard was amended to permit it (`options-ui-§5` and `options-ui-§9`, v2.65.0). The provisional
`options-ui-§9` row is gone from `CLAUDE.md`'s `## Documented deviations`, and the local tag was
re-cut on that commit (`LK-34`), so it no longer points at `446b7c1`, the commit the release run's
frozen `ANALYSIS.md` names. All eleven consumers bundle
**v1.55.0** on `master`, and each `CLAUDE.md` provenance line says so. Step 9's sweep was run
against the eleven working trees on 2026-09-24: 144 lookup sites, every one in the table above
after adding AbsorbTracker's two Widgets lookups, which the v1.55.0 sweep missed.

**Where v1.34.0 stands in the consumers (2026-09-13).** Step 8 is done and merged. All ten
consumers bundle v1.34.0 on `master`, and each `CLAUDE.md` provenance line says so. v1.33.0 and
v1.34.0 were re-vendored in the same batch, so every `master` went from v1.32.0 straight to v1.34.0,
kit revision 19 included. Six hosts adopted `profilesPage`: AbsorbTracker, AuraMaster, KickCD and
PanelMaster on the descriptor, ConsumableMaster with `resetProfile` supplied for the tooltip alone
(its reset stays its own and never reaches `RestoreAllDefaults`), and MultiMeters through a compose
descriptor handed to `__AttachCompose`, since its Master controls are composed at file load before its
Options descriptor exists. The step-9 sweep above was run against the merged `master`s: 85 lookup
files, every one in the table; the one it found missing — ConsumableMaster's `settings/MacroBar.lua`,
the Macro Bar's Buttons drag list — was added to the Widgets row by that sweep. `WhoGotLoots` and
`BuffTextNotifications` are out of scope until they are on the standard at all.

**Where v1.48.0 stands (2026-09-21).** One LibStub minor moves, and it is a **new file**:
`WidgetsDragHandle.lua` at minor 1 (`LibKa0s-Widgets-1.0` 9.1). `Widgets.lua` does not move — it
stays at 9 — and the kit stays at revision 23. It is `lib.DragHandle`, the unlocked drag strip
AuraMaster and ConsumableMaster each drew a copy of, with the help mark at 8px rather than 14 and
dimmed to the dropdown chevron's own tint.
**What a consumer owes is more than the usual copy**: the payload folder gained a file and
`LibKa0s.xml` names it, so a re-vendor that copied only the files it already had would leave the XML
pointing at a file that is not on disk and the game would fail to load it. `cp -r LibKa0s/.` is
already the rule and already handles this; a hand-picked copy does not. No existing member,
descriptor field or row field changes, so no degradation stub moves — `DragHandle`, `DRAG_HANDLE`
and `__DragHandleMeasurer` are additions, and `docs/api/Widgets/members-9.1.json` carries them.
Adoption in AuraMaster (`modules/Anchors.lua`) and ConsumableMaster (`modules/MacroBar.lua`) is a
deletion as well as a re-vendor — roughly 60–70 and 70–75 lines respectively — and it carries two
visible changes in each host: every strip's natural width grows by 6px, and ConsumableMaster's
handle stops being a `BackdropTemplate` and its "?" becomes draggable. Steps 1–6 are done in this
repository — the gates are green (1245 cases, lint 0/0, nothing above CCN 15) — and **step 7's
record, the tag and step 8 are not**. All eleven consumers bundle v1.46.1 or earlier on `master`.

**Where v1.47.0 stands (2026-09-20).** One LibStub minor moves — `OptionsWidgets.lua` 24
(`LibKa0s-Options-1.0` 23.24.3.7.3) — and the kit stays at revision 23. It is `O.IdList`'s
`columns`: a list that asks for it packs that many entries into each Flow row, and two is the cap.
What a consumer owes: the copy of both payloads and the provenance line, and nothing more unless it
adopts `columns`. Two things arrive **without** being asked for, and only in the icon style: the X's
frame is an absolute 26px around its 16px art rather than `0.06` of the row, so the delete control
is no longer flush against the entry's own icon and its click target is 26x26 rather than 16 wide,
and the name beside it takes `0.90` rather than `0.92`. No member, descriptor field or row field is
added, so no degradation stub moves. Steps 1–7 are done in this repository — the gates are green
(1211 cases, `luacheck` 0/0, nothing above CCN 15) and both standards pointers were checked
against `../WowAddonStandards/standards/STANDARDS.md` and rolled to v2.61.0 by this step; **the
release-mode automated-test bundle, the tag and step 8 are not**. All eleven consumers bundle
v1.46.1 on `master` — this line read "ten of the eleven" when it was written, which was wrong on the
day and contradicted the step-8 paragraph below that said eleven; corrected 2026-09-21 against the
provenance line on each consumer's own `master` (LibKa0s #34). Aura Master is the host this release was written for — its Hard CC and Soft CC
spell lists are what a one-entry-per-line list made unreadable — and it carries a v1.47.0 provenance
line on its own feature branch ahead of the tag.

**Where v1.46.1 stands (2026-09-19).** A patch to v1.46.0's combat lock: `Options.lua` 23 and
`OptionsTabs.lua` 3 (`LibKa0s-Options-1.0` 23.23.3.7.3); the kit stays at revision 23. v1.46.0
registered `PLAYER_REGEN_DISABLED` / `_ENABLED` for the life of the process and covered hidden pages
at combat start, so seven consumers' stand-down suites counted a live registration, a REGEN handler
and shown frames on a stood-down addon. Now the library registers only while one of its pages is on
screen and covers only pages on screen. What a consumer owes beyond the copy and the provenance line:
a stand-down suite that runs after other suites left a settings page shown closes that page first
(`panel:Hide()` and, in the kit's mock, `panel:__fire("OnHide")`) — a page on screen is watched on
purpose — and a host test that pinned v1.45.0's close-the-window refusal is inverted. Steps 1–7 are
done; the tag and step 8 wait.

**Where v1.46.0 stood (2026-09-19).** Three LibStub minors move — `Options.lua` 22,
`OptionsWidgets.lua` 23 and `OptionsTabs.lua` 2 (`LibKa0s-Options-1.0` 22.23.2.7.3) — and the kit
stays at revision 23. It is the combat lock the Ka0s WoW Addon Standard v2.60.0 asks for
(options-ui-§2, §13; anti-pattern #88), and it is a fix to every consumer's settings window rather
than an opt-in: a page shown in combat is covered instead of closing Blizzard's window. What a
consumer owes: the copy of both payloads and the provenance line — and the removal of any
hand-rolled combat guard of its own on a settings page or a tab strip, which the standard now
forbids beside the library's. No member, descriptor field or row field is added, so no degradation
stub moves. Tagged; step 8 was taken on branches, and the stand-down failures it found are v1.46.1.

**Where v1.45.0 stood (2026-09-19).** One LibStub minor moves — `OptionsWidgets.lua` 22
(`LibKa0s-Options-1.0` 21.22.1.7.3) — and the kit stays at revision 23. What a consumer owes: the
copy of both payloads and the provenance line; nothing more unless it adopts `shownWhen`, which Aura
Master and Party Frame Enhanced do. Step 8 is done on branches: every consumer carries v1.45.0 on
`chore/libka0s-v1.45.0` (Aura Master on its feature branch), each green, none merged yet.

**Where v1.44.0 stood (2026-09-19).** One LibStub minor moves — `OptionsWidgets.lua` 21
(`LibKa0s-Options-1.0` 21.21.1.7.3) — and the kit stays at revision 23. What a consumer owes: the
copy of both payloads and the provenance line; nothing more unless it adopts `removeStyle`, which
Aura Master does on its spell lists.

**Where v1.43.0 stood (2026-09-17).** A kit-only release: **kit revision 23**, and no LibStub
minor moves, so every consumer's `libs/LibKa0s/` is byte-identical before and after. Step 8 copies
both payloads anyway, because `tests/test_vendor_sync.lua` resolves both from the tag the provenance
line names. What a consumer owes: the copy, the provenance line, and — only where its docs cite
`tests/_kit/framework.lua` by line number — re-pointed citations, since the load-time guard moves
every line below it. No suite in the eleven trips the new heap, leak, CPU or host-path gates at their
defaults (measured with revision 23 swapped into all eleven, run in parallel), so no runner raises a
budget. v1.42.0's step 8, below, is done: all eleven carried v1.42.0 before this release.

**Where v1.42.0 stood (2026-09-17).** Steps 1–7 are done in this repository; **step 8 is not**, and
it is the smallest step 8 this library has had. All eleven consumers are otherwise **current**: each
one's `CLAUDE.md` provenance line reads v1.41.0, each carries `core/LauncherSetup.lua` and
`tests/test_disabled.lua`, and each looks up `LibKa0s-Lifecycle-1.0` in its own setup file. So the
work downstream is a re-vendor of a **one-file fix** into eleven repos that have already adopted
everything around it — no new major, no new member, no descriptor field, no adoption changeset.

v1.42.0 is one change, and it removes the last exception from minor 13's rule:

- `LibKa0s-Slash-1.0` minor 14 stops refusing **a reserved verb the host never registered**. It
  answers `unknown command '<verb>'` and the help index while disabled, exactly as it already did
  while enabled. `lib.LIVE_VERBS` does not move and no member or descriptor field changes; one
  branch of the dispatcher is deleted. The usual case is `perf`: a verb is reserved always but
  **registered when wired**, so the five hosts holding a performance no-combat-path exemption —
  BankLedger, LootHistory, PanelMaster, PrettyChat and WhatGroup — ship no `perf` entry at all, and
  all five reported `/<slash> perf` answering the stand-down line within a day of adopting minor 13.
  Nothing was refused, so nothing says it was.

What a consumer owes on this re-vendor:

- **Nothing in its own code.** A host that passes no `isEnabled` is unaffected, as it was at 13.
- **One expectation in `tests/test_disabled.lua`, and only in the five above.** A host that pinned
  the refusal line for a verb it does not ship inverts that case to the unknown-command line. The
  six that pinned only their own feature verbs change nothing; those are still refused, and they are
  now the whole of what the disabled gate refuses.
- **The provenance line moves to v1.42.0 in the same commit as the copy**, as always.

The kit stays at **revision 22**, so `tests/test_vendor_sync.lua` pairs the two payloads at the
v1.42.0 tag exactly as it did at v1.41.0 — the kit bytes are identical, but both are resolved from
the tag the provenance line names, so both are copied.

**Every step 8 through v1.71.0 is done on the default branch; v1.75.0's, which takes in v1.72.0's to
v1.74.0's, is done on the run branch and waits on the owner's merge.** All fourteen consumers bundle **v1.71.0** or
later on `master` (`main` in PremadeGroupsFilterExtension; Quick Comms' `origin/HEAD` names
`master`), as re-measured on 2026-10-14. Step 8 for **v1.75.0** (local tag `v1.75.0` at `9e5c4e2`)
is done in all fourteen, each on its own `feat/2026-10-22-libka0s-issues-45-58`, on top of that
repo's default branch, with the `CLAUDE.md` provenance line at v1.75.0 in the same commit as the
copy: the three Sim hosts by their `*-RV3` refresh from the tag's final position (BankLedger
`5a5d0b4`, DropWatcher `2027aa6`, LootHistory `290e527`) and the other eleven by addendum 03's
`*-RV2` (AbsorbTracker `90b4b9b`, AuraMaster `4b4393c`, ConsumableMaster `ddda153`, KickCD
`920640f`, MultiMeters `7e84ab3`, PanelMaster `45add34`, PartyFrameEnhanced `fc4105b`,
PremadeGroupsFilterExtension `3975ef6`, PrettyChat `7b6d914`, QuickComms `ef38fd2`, WhatGroup
`e6b5d13`). Re-measured 2026-10-23: every consumer's `tests/_kit/` is byte-identical to the tag's
`testkit/`, and its `libs/LibKa0s/` to the tag's `LibKa0s/` apart from the icons its `LibKa0s
icons:` declaration prunes. Every adoption the release named has landed on those branches (Glow in
DropWatcher, KickCD and Quick Comms; Sim in DropWatcher, LootHistory and BankLedger; `SearchBox`
and `TestStrip` in the hosts the Widgets row names; `BonusIDsFromLink` in BankLedger and
LootHistory), and [`CONSUMERS.md`](api/CONSUMERS.md) is restamped at v1.75.0 to match. **The
merges to each default branch, the pushes and the tag push wait on the owner**, and are the run's
finalize item; until then `master` in every consumer still carries what it carried before the run.
Step 8 for **v1.77.0** ran as the `<PFX>-RV` items of M2 of Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`, which
replaced each addon's `libs/LibKa0s/` and `tests/_kit/` whole from the tag, and was merged on 2026-10-24: every
consumer's `master` names v1.77.0 in its provenance line (re-measured 2026-10-25, DpsRace included).
**Step 8 for v1.78.0 (local tag `v1.78.0`) is deferred, by the lead's call.** Only LootHistory re-vendors in
leg 1, in its `LH-RV` item of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`, on its own
`feat/2026-10-25-skinning`; the other fourteen consumers stay on v1.77.0 until leg 2 re-vendors and adopts
skins. In a client where LootHistory is installed, its v1.78.0 copy wins every shared major for every addon,
and an addon that registers no skin owner draws what it drew on v1.77.0 (the v1.78.0 `CHANGELOG.md`
block). The step-5 hosts (Sim and `TestStrip`: BankLedger, DropWatcher, LootHistory, MultiMeters, KickCD;
`TestStrip` only: DpsRace, whose HUD test-mode strip is not yet in the Widgets row) re-look at their leg-2
re-vendor. DpsRace bundles LibKa0s too and is missing from the step-9 loop and the
table's module rows; the next step-9 sweep adds it.
**Step 8 for v1.79.0 (local tag `v1.79.0`) is LootHistory and Ka0s Skin Tester**, the two first adopters of
the owner overrides and the skin picker, in `LH-02` and `ST-02` of Ka0sAddonsCommonTasks
`docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER/`, each on its own `feat/2026-10-28-skin-overrides-picker`; every
other consumer re-vendors at the collection-wide skinning adoption pass. Step 5 named no host: no minor of
`Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` or `Widgets.lua` moved. Toast has no consumer yet.
**Step 8 for v1.80.0 (local tag `v1.80.0`, cut by the lead) is that adoption pass**: the `<PFX>-RV` items of M2 of
Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/` re-vendor the tag into the fourteen addons other than
LootHistory, each on its own `feat/2026-10-29-skinning-rollout`, and Ka0s Skin Tester carries the showroom samples
(`ST-01`). LootHistory stays on v1.79.0 until its next re-vendor. Step 5 named no host: no minor of `Sim.lua`,
`SimTimeline.lua`, `SimPanel.lua` or `Widgets.lua` moved since v1.79.0.
**Step 8 for v1.81.0 (local tag `v1.81.0`, cut at the close, `LK-90`) is the follow-ups' M2**: the `<PFX>-RV` items of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/` re-vendor the tag into the fifteen addons that vendor
the Skin major, LootHistory included (v1.79.0 -> v1.81.0, meeting v1.80.0's obligations too), each on its own
`feat/2026-10-30-skin-library-followups`, and each addon's `<PFX>-01` deletes the workarounds the release makes
unnecessary; Ka0s Skin Tester carries the showroom samples (`ST-01`). **Step 5 names hosts this time**:
`Widgets.lua` minor 17 and `SimPanel.lua` minor 8 moved. Owned sim panels (BankLedger, DropWatcher, LootHistory)
draw their labels in the skin's body face, their dropdowns in the skin and their tooltips in its tooltip colors;
owned test-mode and sim strips (BankLedger, DpsRace, DropWatcher, KickCD, LootHistory, MultiMeters, Ka0s Skin
Tester) draw their line in `text.accent` and the body face, and take `panel = true` on a settings page. No
scenario, step or test-mode datum changes: each host re-looks at its smoke checks for the look, and Quick Comms'
preview window, which mirrors the sim panel's step buttons, re-looks at its mirror.
**Step 8 for v1.82.0 (local tag `v1.82.0`, cut at the close, `LK-90`) is the skin fonts and feedback run's M2**: each
addon's `<PFX>-01` item of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/` re-vendors the tag, on its
own `feat/2026-10-30-skin-fonts-feedback`, carrying in that one commit every stub and facade member the tag needs
(the Skin facade's `FontFlags` and `HudFontSize`, the Options stub's `SkinVerb`) and the skin block's `outline` key,
so no addon suite is red between commits; that addon's own items follow it. Ka0s Skin Tester carries the showroom
samples (`ST-01`). Step 5 names no host: `Sim.lua`, `SimTimeline.lua`, `SimPanel.lua` and `Widgets.lua` (which
defines `W.TestStrip`) did not move; `WidgetsDragHandle.lua` did, and a host pinning a natural strip width re-pins
it by 2 px.

**Step 8 for v1.83.0 (local tag `v1.83.0`, cut at the close, `LK-F90`) is the font pickers and skin faces run's M2**: each
addon's `<PFX>-F01` item of Ka0sAddonsCommonTasks `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/` re-vendors the tag, on its
own `feat/2026-10-31-font-pickers-skin-faces`, moves a profile default that stores the font outline `"all"` to `"hud"`,
re-pins any test that pins a skin's face or size, and takes font text out of its README; its `<PFX>-F02` moves its media
rows to the preview pickers. Ka0s Skin Tester shows every picker kind (`ST-F01`). Step 5 names no host: `Sim.lua`,
`SimTimeline.lua`, `SimPanel.lua` and `Widgets.lua` (which defines `W.TestStrip`) did not move.

**Step 8 for v1.84.0 (local tag `v1.84.0`, cut at the close, `LK-M2-REL`) is the re-vendor of Ka0sAddonsCommonTasks
`docs/2026-10-31-FINDINGS_REMEDIATION/M2_LIBRARY_RELEASE.md`**: all sixteen consumers on the same branch, one re-vendor.
A consumer's degradation stubs owe `O.PositionBlock`, and a suite pinning `DebugLogDiagnostics 5` moves with it. The tag was
re-cut locally on 2026-11-01 for `LK-M3`, the owner's ruling that `Ka0sMedia_*` is the only media picker: the re-vendor comes
again, a host's own test pinning `LSM30_*` on a composed row or calling `__PatchLSM30Border` (deleted, `LK-M4`) moves, and LibKa0sSkinTester's two `LSM30_*` samples go. Step 5 names no
host: `SimPanel.lua` moved only as the pure split into `SimPanelRender.lua`, and `Sim.lua`, `SimTimeline.lua` and `Widgets.lua` did not move.

**Step 8 for v1.85.0 (local tag `v1.85.0`, cut at the close, `FS-REL`) is the re-vendor of Ka0sAddonsCommonTasks
`docs/2026-11-01-FULL_SKINNING/`**: every consumer on the same branch, one re-vendor, then each host's half of the causes. A consumer's
degradation stubs owe `O.LabelFont` and, on Widgets, `ContextMenu`, and its skin facade `Mark`, `MarkText`, `HudTextColor`, `HudLabelColor`, `BarFillColor`, `HudShadow`, `BarGloss`, `HudFont`, `BarBorder` and `HoverArt`: `HudFont` must draw and `BarBorder` must answer its stored three, and the rest may be no-ops (the Options document's *Moving to this version*, section 7). Its
`LibKa0s icons:` line owes `chevron-down, chevron-up, close, confirm, info, move, reset, volume-high`, or kit revision 49's vendor gate goes red. Its
`tests/run.lua` owes `test_skin_values` and `test_skin_switch` by the pair, or the inventory goes red; adoption is kit revision 50's document. No
composer row moves on the copy: each host opts its rows over in its flip commit. **Step 5 names hosts this time**: `SimPanel.lua`, `SimPanelRender.lua`
and `Widgets.lua` moved, in the look only, so each report names the 30 high Steps title band, `gtip.title` on an owned tooltip title and `icon.tint` on
an owned strip's icon. Strip and Sim: BankLedger, DropWatcher, LootHistory, MultiMeters. Sim only: KickCD. Strip only: DpsRace, LibKa0sSkinTester.
The tag was re-cut locally on 2026-11-01 for `S.BarGloss`, `S.HudFont` and `Skin.FollowOnce` (`FS-FIX`), and again for Toast minor 2's `soundFile`, so a re-vendor of an earlier cut comes again. `soundFile` is an additive descriptor field: no member moves, and no facade or stub owes anything for it.
The tag moves again for the owner's rulings of 2026-11-01 and the gaps the flips found (`FS-FIX`): every skin's own `bar.bg`, `bar.border`, `icon.border`, `glow.color` and `cover.dim`, a skin's None deferring and a real `bar.borderStyle` winning, `S.BarBorder`, `S.HoverArt`, `S.HudFont`'s `shadowToken` and its one font object per look, `S.IconBorder` on a Texture, `W.ContextMenu` and the menu's row options. Every consumer re-vendors again. **Three things move under a host with no call changed**: a companion on `bar.borderStyle` now draws the player's stored style under a skin's None, and a real style under four skins; a pin on `S.HudFont`'s one object per string moves; and every test or comment that says every skin answers one bar, icon, glow or cover value is stale. A host's own step is the Options document's *Moving to this version*: a degraded `S.Color` over stored colors, a no-HUD branch, the color after `S.HudFont` on a deferred path, the Show toggle, number and string owner tokens, a `spec.extra` stamper, `S.Mark` on white glyphs only, `STANDARD_TEXT_FONT` in a mock and the probe-skin switch test. The library's `S.Mark` handles a pooled AceGUI widget; every other recorded primitive on one stays `options-ui-§19`'s rule.
The tag moves once more for the review of those rulings and the gate (`FS-FIX`, `FS-GATE`), so a re-vendor of an earlier cut comes again. **Kit revision 50 is the gate this re-vendor must clear**: both new suites go in `tests/run.lua` by the pair, `{ name = "test_skin_values", dir = "tests/_kit/" }` and `{ name = "test_skin_switch", dir = "tests/_kit/" }`, in the re-vendor commit, or the inventory is red. Declared with no facts, each is one skip that names `skinning-§1`, so that commit stays green, and the skip is not the end of it. M3's `FS-<p>-GATE` commit then sets `Kit.skinValues` and `Kit.skinSwitch`: fix each typed value through a token or give it a `{ file, substring, why, cause }` row, name the host's own paint calls, and declare its painted surfaces. AuraMaster, BankLedger, DpsRace, DropWatcher, LootHistory, PanelMaster, PartyFrameEnhanced and WhatGroup retire `tests/test_skin_literals.lua` into it; a row a kit category already takes goes stale and fails on purpose, and PanelMaster keeps its picker and tooltip cases. Adoption is `docs/api/testkit/version-50-docs.md`. A host's own `Solid` border registration, if it kept one, is redundant: Media minor 12 offers it. **Two more move with no call changed**: a bar-family composer row's `disabledIf` is now a function and Show border gains one, so a pin that reads a string goes red (the Options document); and a host whose shipped bar default is a real style behind a companion draws that style under a skin's None, so it ships None or `borderShow` false with a migration. PartyFrameEnhanced, AbsorbTracker, ConsumableMaster, QuickComms and MultiMeters ship such a default today. Widgets minor 21's `ContextMenu` and row options, and Media minor 12, owe nothing else. **A numeric path owes no repair today.** Only AuraMaster's `containers` and MultiMeters' `windows` are keyed by number, and neither handed the library a numeric path: AuraMaster walks a view table with string keys and MultiMeters calls `ResetToSkin` per window, so no profile has its record set with its entries unmoved. Each may simplify. QuickComms' `pads.<id>` and `dials.<id>` look the same and are not, their ids being strings like `p3`. Step 5, at this cut: no Sim file moved. `Widgets.lua` moved in the shared menu and the dropdown only and `lib.TestStrip` not at all, so the Sim panel's two pickers take the dropdown's one-line label and nothing else, and step 5's list of hosts stands.

The tag moves again for the owner's smoke feedback (`SF-L1` to `SF-L5`, Ka0sAddonsCommonTasks `docs/2026-11-01-SMOKE_FEEDBACK/`), so a re-vendor of an earlier cut comes again. **One new token is owed**: a host that colors its own sort marks reads `list.header.arrow`, not `icon.arrow` or `list.header.text`, and a host token table gains the row beside `list.header.text`. BankLedger and LootHistory both do. No member moves, so no facade or stub owes anything. The rest arrive with the copy: wrapped picker tooltips, `list.stripe`, `title.bg`, `divider` and High Contrast's 1px edges. A host whose stripe keeps its own alpha and takes only the color (BankLedger's slider) sees no change in `list.stripe`'s strength from the copy. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved.

The tag moves again for the second round of the smoke feedback (`SF-L6` to `SF-L8`, `SF-F1`, `SF-F2`; LibKa0s#70, #71, #72). **Hosts owe, in one list**: (1) every addon with a skin passes `openSkinPicker = NS.RunSkinVerb` (or its `/<slash> skin` act) in its `Launcher:New` descriptor, in `core/LauncherSetup.lua`, or the menu has no Open skin selector: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DpsRace, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms and WhatGroup. (2) Every `W.TestStrip` host passes `onEnd` for a test strip (the host's own end of test mode) and `sim = <its Sim instance>` for a sim strip, or the strip takes no right-click: BankLedger, DpsRace, DropWatcher, LootHistory, MultiMeters and LibKa0sSkinTester. (3) PremadeGroupsFilterExtension and the Skin Tester may drop their `opts.stock` and own `dd.arrow` work-round for `WowStyle1DropdownTemplate`. (4) DpsRace's Damage profile moves onto the line chart's `series[i].fill`. A frame anchored to another frame under `MakeResizable` now keeps its anchor, so a host's `onResizeStop` re-anchor can go. Nothing else is owed; no member is removed. Step 5 names Sim and TestStrip hosts: `Widgets.lua` moved (`lib.TestStrip`) and no Sim file did.

The tag moves once more for the owner's second smoke round (`SG-L1` to `SG-L3`, Ka0sAddonsCommonTasks `docs/2026-11-01-SMOKE_FEEDBACK/`). **Hosts owe, in one list**: (1) every addon with a sim passes `isSimMode` and `toggleSim` in its `Launcher:New` descriptor (the act of its `/<slash> sim` verb), or the menu has no Sim mode; (2) every addon with a skin calls `O.SkinNotice(NS.SkinPickerSpec(), { get, set })` at login (a stood-down addon passes `recordOnly = true` as the third argument) and again when combat ends, with an account-wide `skinNotice` number in `db.global`, so the picker shows once per account on the release that carries it; (3) nothing else moves: Open settings arrives with the copy, and the duplicate button in a collector (`SG-L2`) is the collector's. The facade owes nothing, since no Skin member moved.

The tag moves once more for the owner's third smoke round (`R3-DR-1L`, `R3-L1` to `R3-L7`, Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`), so a re-vendor of an earlier cut comes again, and the new font file means the owner's smoke starts from a full client restart. **Hosts owe, in one list**: (1) `Ka0s Friz Quadrata TT` is gone from the payload and `Ka0s Ubuntu` takes its place, so every host default, test pin or stored font setting of its own that names the retired face moves to `Ka0s Ubuntu`, a stored pick by a one-time migration (`R3-FRIZ`); the library's `Skin.RETIRED_FONTS` only carries a skin font override. Today the name appears in LibKa0sSkinTester's `tests/test_showroom_hud.lua` and MultiMeters' `tests/test_settings_pin.lua`, and in no host's shipped Lua. (2) `Skin.RETIRED_FONTS` is on the major, not the facade, as `Skin.FollowOnce` is, so no facade owes it. (3) A HUD string given its own `SetFont` now takes the skin's face through `S.HudFont` and `S.Text` (`R3-DR-1L`), so a host pin that read its creation face under a skin moves; hosts should still create a HUD string from a font-object template (DpsRace, `R3-DR-1`). (4) Kit revision 50 changed in place: `mock_paint.lua`'s `SetFontObject` keeps a string's own font and `GetFont` answers it, so a host suite that read a font object's face off a string given `SetFont` can go red on the copy, having passed what the client never drew. Nothing else is owed: the skinned AceGUI and media-picker dropdowns, `S.FadeNineSlice`'s edge, `S.IconBorder`'s 1 px outline and 0.07 zoom, Obsidian's body at 12 and the stronger `list.stripe` arrive with the copy. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved.

The tag moves once more for the round's independent review (`R3-FIX`, the same bundle). **Hosts owe, in one list**: (1) a re-vendor, nothing else in code: pixel edges re-size themselves after a scale change, so a host that calls `SetScale` owes no repaint; (2) a host that draws its own icon border from `icon.borderStyle` / `icon.borderSize` (KickCD, ConsumableMaster, Drop Watcher) now draws Solid 1px in every skin, so a test that pinned a skin's 2 or its Blizzard Tooltip style moves to 1 and Solid; (3) a host that hands `S.IconBorder` a bare edge frame names its icon in `opts.icon`, or the zoom never reaches it (DpsRace's `Style.IconEdge`); (4) stale comments that describe a 2 px or art-style icon border move with it (PartyFrameEnhanced, MultiMeters).

The tag moves once more for the owner's fourth smoke round (`R4-L1`, Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`), so a re-vendor of an earlier cut comes again. **Hosts owe, in one list**: (1) a re-vendor, nothing else in code: OptionsCombat minor 4 moves the Options key to 37.4.44.2.7.1.8.15.2.4.18.13.5.5.7.6.9.1.1.4 and adds no public member, so no Options stub, Skin facade or kit pin owes anything; (2) an AceGUI `Dropdown` and every type built from it (the `Ka0sMedia_*` pickers, AuraMaster's `AuraMasterDropdown`) closes its pullout on a press outside it on a Ka0s settings page or a `Shell`-painted window, with the copy, and no host carries an outside-press closer of its own to retire; (3) a host stand-down suite sees no new registration: `GLOBAL_MOUSE_DOWN` is registered through `lib.SafeRegisterEvent` only while such a pullout is open, and the one post-hook on `AceGUI.SetFocus` registers no event. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved.

The tag moves once more for the round's second milestone (`R4-L2`, `R4-L3`, `R4-SEP`, the same bundle, the owner's sign-off in `R4_SIGNOFF.md`), so a re-vendor of an earlier cut comes again. **Hosts owe, in one list**: (1) a host copy of Ka0s Default's `title.bg` moves to the blend `#2C2408`, opaque (`{ 0x2c / 255, 0x24 / 255, 0x08 / 255, 1 }`), where it was `{ 0, 0, 0, 0.9 }`: MultiMeters' `NS.SKIN_FALLBACK` in `core/SkinSetup.lua`, which its `tests/test_skinsetup.lua` pins equal to the live library value, so its suite goes red on the copy until the fallback moves in the same commit; (2) a host that reads `title.bg` flat (MultiMeters' meter header strip under `header.bgColorFromSkin`) draws the blend under Ka0s Default, an olive-gold strip where it drew near-black, with the copy; every window that paints its band through `S.Shell` or `S.TitleBar` draws the gradient with the copy; (3) `icon.outline` is a new token (`R4-L3`): `S.IconBorder` and `S.SquareIcon` draw it before `icon.border`, so a host suite that pins their edge to `icon.border` reads `icon.outline` (LibKa0sSkinTester's `tests/test_showroom_owner.lua`, unless its duplicate Addon surfaces sample goes first), and the outline under Ka0s Default, Glass, Ember, WoW Midnight and WoW Forever moves with the copy (DpsRace's three `IconBorder` sites, the Skin Tester's samples); `icon.border` does not move in any skin, so a HUD host's own icon edge, and every host fallback copy of `icon.border` (DpsRace, QuickComms), owes nothing; (4) no window has a line under its title (`R4-SEP`): every debug console loses its divider and `Core.ApplySkin`, and `S.Shell` through it, hides any `frame.divider`, with the copy, which takes DpsRace's HUD and Results, Drop Watcher's main window and WhatGroup's popup; a header line a host draws itself is the host's to remove in its own `R4-SEP` commit (BankLedger's ledger, `modules/Browser.lua`, and session window, `modules/SessionWindow.lua`; Loot History's browser, `modules/Browser.lua`; DpsRace's Gear and Timeline modals, `modules/Results_Gear.lua` and `modules/Results_Timeline.lua`; MultiMeters' meter window, `modules/Window_Frame.lua`, and its `header.divider` option in `modules/Window_Header.lua`, which defaults on and colors its own line in its class and custom modes), and a host may drop the `frame.divider` it still creates for `ApplySkin`; a host suite that asserted the console's `frame.divider` or a window divider's tint reads it absent or hidden; whether the QuickComms modal's page header rule counts is the lead's call. The standard's `standalone-windows`, `debug-logging` and `skinning` sections still make the line normative and move upstream with it. No member moves, so no facade or stub owes anything. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the re-cut (`R4-REL2`) moves `Core.lua`, `DebugLogWindow.lua`, `SkinDefs.lua`, `SkinDefsOthers.lua`, `SkinEUI.lua`, `SkinPaintControls.lua` and `SkinPaintExtras.lua`, and no kit file.

The tag moves once more for the round's HUD icon edge (`R4-L4`, the same bundle, `R4_ADDENDUM_HUD_ICON_EDGE.md`), so a re-vendor of an earlier cut comes again. SkinPaintControls moves to minor 17 and the Skin key to 15.1.26.8.17.16.17.4.9; `opts.hud` is a new option of an existing member, so no facade, stub or members manifest owes a new name. **Hosts owe, in one list**: (1) every HUD site that edges an icon through `S.IconBorder` passes `hud = true`, so its edge is `icon.border` (black under Ka0s Default) and not `R4-L3`'s `icon.outline`: DpsRace's race HUD spell rows (`DpsRace@5bfa6e5:modules/Hud_Breakdown.lua:81`, through `Style.IconEdge`, which gains a hud flag) and the HUD chart's cooldown icons (`DpsRace@5bfa6e5:modules/Hud_Chart.lua:698`), MultiMeters' meter row unit icons (`MultiMeters@ecc0fea:modules/Row_NameCell.lua:139`) and PartyFrameEnhanced's party cast bar spell icon (`PartyFrameEnhanced@fe898f7:modules/Element.lua:78`); (2) window sites pass nothing and keep the outline: DpsRace's Results, Compare and Timeline windows, WhatGroup's teleport icon, the Skin Tester's samples; (3) each HUD host's docs and smoke rows name black under Ka0s Default for those edges, with a suite case that fails on the outline color. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the re-cut (`R4-REL3`) moves `SkinPaintControls.lua` alone, and no kit file.

The tag moves once more for the owner's fifth smoke round (`R5-L1`, Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, the owner's option C in `R5_SIGNOFF.md`), so a re-vendor of an earlier cut comes again. SkinDefs moves to minor 27 and the Skin key to 15.1.27.8.17.16.17.4.9; no member moves. **Hosts owe, in one list**: (1) a host copy of Ka0s Default's `title.bg` moves to the new blend `#1D1805`, opaque (`{ 0x1d / 255, 0x18 / 255, 0x05 / 255, 1 }`), where it was `#2C2408`: MultiMeters' `NS.SKIN_FALLBACK["title.bg"]` in `core/SkinSetup.lua`, which its `tests/test_skinsetup.lua` pins equal to the live library value, so it moves in the re-vendor commit or that suite goes red on the copy; (2) a host that reads `title.bg` flat (MultiMeters' meter header strip under `header.bgColorFromSkin`) draws the darker blend, and every window that paints its band through `S.Shell` or `S.TitleBar` draws the darker gradient, `#262006` over `#141103`, with the copy; (3) a host doc or smoke row that quotes option E's hexes (`#3A2F0A`, `#1F1905`, `#2C2408`) is stale and moves, or a round-5 row supersedes it: LibKa0sSkinTester `docs/smoke-tests.md` (SHOW-45, its swatch too), AuraMaster, BankLedger, PanelMaster, WhatGroup (and its `docs/frame.md`), MultiMeters (SKIN-44) and DpsRace `docs/smoke-tests.md`; a smoke row describes the band as darker than round 4 rather than quoting a rendered hex, since a capture renders some ten levels darker than its tokens. Nothing else is owed. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the step moves `SkinDefs.lua` alone, and no kit file.

The tag moves once more for the band over a backdrop window's fill (`R5-L2`, the same bundle, the lead's call 3), so a re-vendor of an earlier cut comes again. SkinPaint moves to minor 18 (Skin key 15.1.27.8.18.16.17.4.9) and Toast to minor 3; no member moves, so no facade, stub or members manifest owes a new name. **Hosts owe, in one list**: (1) a backdrop window painted by `S.Shell` without `noTopBar` now shows its title band, with the copy: DpsRace's HUD, Results, ability timeline and gear view (`NS.ApplySkin`, `Timeline.SHELL` and `Gear.SHELL`), whose titles and controls the host then centers on it (`R5-DR1`, and `R5-L3`'s band); Drop Watcher's offer panel (`modules/OfferPanel.lua`), note editor and detail card (`modules/DetailCard.lua`) and the QuickComms preview window (`modules/PreviewWindow.lua`), each `Core.ApplySkin` with the owner, whose titles at TOPLEFT -9 and close marks at -6,-6 are placed for no band, so each re-anchors its title and close on the band (the lead's call 3: the full band, title and close centered); QuickComms' settings modal (`settings/ModalWindow.lua`, `S.Shell(f, { stock = ... })`) on its `BackdropTemplate` fallback, where its page's own header sits under the band; (2) hosts that paint a window twice end with one band and owe nothing: Drop Watcher's main window (`modules/Window.lua`, `NS.ApplySkin` then `Shell(f, { noTopBar = true })`), WhatGroup's popup (`modules/FrameLayout.lua` then `modules/FrameSkin.lua`) and MultiMeters' meter window (`modules/Window_Frame.lua`'s `paintShell`, both calls on every paint), since a later bare `Shell` repeats the host's opts; a host suite that asserted a later bare `ApplySkin` re-showing the band is stale; (3) hosts that already pass `noTopBar` with a child title bar owe nothing: BankLedger's ledger, session window and export modal, LootHistory's browser and export modal, the Skin Tester's showroom, MultiMeters' export modal, QuickComms' preview buttons and fallback modal background; (4) a host region in BACKGROUND at sublevel 0 to 3 inside the top `title.height` of a newly banded window is now under the band, so a host check names it; (5) toasts owe nothing: Toast minor 3 opts out with `noTopBar` (DpsRace's personal-best toast, Drop Watcher's toasts). Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the step moves `SkinPaint.lua` and `Toast.lua`, and no kit file.

The tag moves once more for the title band as a frame and every header child on its middle (`R5-L3`, the same bundle, feedback item 5, the lead's call 6), so a re-vendor of an earlier cut comes again. Skin moves to minor 16 and SkinPaintExtras to 17 (Skin key 16.1.27.8.18.17.17.4.9), DebugLogWindow to 4 (DebugLog 22.6.1.4), WidgetsCopyWindow to 5 (Widgets 21.5.12.6.6.5), PerfPanel to 13 (Perf 15.1.1.13), SimPanelRender to 3 (Sim 2.3.10.3) and OptionsSkinPicker to 10 (Options 37.4.44.2.7.1.8.15.2.4.18.13.5.5.7.6.10.1.1.4). `S.Band` and `S.Header` are new facade names (`lib.VOCAB`); no other member moves. **Hosts owe, in one list**: (1) **every host** (AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DpsRace, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, WhatGroup) adds `Band` and `Header` to the degraded facade's copy of `VOCAB` in `core/SkinSetup.lua` (`Band` answering nil, `Header` a no-op), in the re-vendor commit, or its surface-parity test goes red on the copy; (2) **every host header child moves onto the band** in the host's own `R5-WIN` item: a title, close mark, header button, chevron or badge is anchored `LEFT`, `CENTER` or `RIGHT` to `S.Band(frame)` at y 0, best through `S.Header(frame, { title, right, left, bars, align })`, never TOP-anchored at a hard-coded offset, and a child title bar painted with `S.TitleBar` under `noTopBar` takes the band's rect (`spec.bars`, or `SetAllPoints(S.Band(frame))`) rather than sitting at a fixed 1,-1, so it follows a 2 px edge and EllesmereUI's 25 px bar. Per host: PremadeGroupsFilterExtension (`modules/Panel.lua`: the template's `TitleContainer.TitleText` keeps Blizzard's TOP anchor about 4 px above the band's middle, the cause of image 42; anchor it LEFT and RIGHT on the band, keep the justify from `title.align`, move the min/max button to the band's RIGHT and retire the local `titleBand()` copy; seed `tests/wow_mock.lua`'s TitleText with the template's TOP anchor first, or a band test passes vacuously); QuickComms (`settings/ModalWindow.lua`'s `NineSlice.Text` and `ClosePanelButton`, which keep the template's anchors, after ruling whether the band is 30 or the template's 24 px header the page overlaps; `modules/PreviewWindow.lua`'s title and close at `-band / 2`; the pad window's new header, `R5-QC1`); MultiMeters (`modules/Window_Header.lua`'s `TitleRowMid` and `headerBG` onto one band at the shell inset, the title and `modules/HeaderControls.lua`'s controls on it, `R5-MM1`; `modules/Export_Modal.lua`'s bar); DpsRace (the HUD, `modules/Hud.lua`, with `align = "LEFT"`, item 3a; Results, `modules/Results.lua`, its view toggle and drag strip included, and its tab strip starting under the band; `modules/Results_Gear.lua` and `modules/Results_Timeline.lua` by `title.align`; all at `-HEADER_H / 2` today, 1 px above the band's middle, `R5-DR1`); DropWatcher (`modules/WindowTitleBar.lua`, `modules/CompactChrome.lua`; the offer panel, `modules/OfferPanel.lua`, and the detail card and note editor, `modules/DetailCard.lua`, whose titles sit at TOPLEFT -9 and close marks at -6,-6 on what is now a visible band, the lead's call 3: the full band, title and close on it); WhatGroup (`modules/FrameLayout.lua`'s bar at 0,0); BankLedger (`modules/Browser.lua`, `modules/SessionWindow.lua`, `modules/Export.lua`); LootHistory (`modules/Browser.lua`, `modules/Export.lua`, its bars at 1,-1); LibKa0sSkinTester (`modules/Showroom.lua`'s bar, and `modules/ShowroomOwner.lua`'s `SettingsFrameTemplate` sample, whose `NineSlice.Text` and `ClosePanelButton` keep the template's anchors). AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, PanelMaster, PartyFrameEnhanced and PrettyChat draw no window header of their own: their library windows (console, copy window, perf and sim panels, skin picker) move with the copy, so they owe (1) alone; (3) a host suite can pin a header the way `tests/test_header_band.lua` does: one LEFT, CENTER or RIGHT point whose relative frame is `S.Band(frame)` and whose y is 0, in every registered skin; glyph baselines are the owner's smoke check, within 1 px; (4) under WoW Midnight's 2 px edge every library window's header moves 1 px down with the copy, so a host test that pinned a console, copy window, perf or sim panel title at `-(1 + h / 2)` under an owner reads the band. Step 5: `SimPanelRender.lua` moved in the owned panel's header only, so the Sim hosts' scenarios and strips owe nothing; no `Widgets.lua` and no Sim shell file moved, and no kit file.

The tag moves once more for the skin list's outside-press close (`R5-L4`, the same bundle, feedback item 6, the lead's call 7), so a re-vendor of an earlier cut comes again. `OptionsSkinPicker.lua` stays at minor 10, because no host vendors 10 yet, and the Options key stays 37.4.44.2.7.1.8.15.2.4.18.13.5.5.7.6.10.1.1.4; no member moves, so no facade, stub or members manifest owes a new name. **Hosts owe** nothing but the re-vendor, and one smoke check per host: open its skin picker's list, then press the window's body, the game world and the Font dropdown; each press closes the list, and the last opens the Font pullout. A host's own pullouts are swept by `R5-DD`. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the step moves `OptionsSkinPicker.lua` alone, and no kit file.

The tag moves once more for the icon rule (`R5-L5`, the same bundle, feedback item 7, the lead's call 9), so a re-vendor of an earlier cut comes again. OptionsIdSuggest moves to minor 2 and OptionsIdList to 9 (Options 37.4.44.2.7.2.9.15.2.4.18.13.5.5.7.6.10.1.1.4), Widgets to 22 and WidgetsAutocomplete to 7 (Widgets 22.5.12.6.7.5). `W.IconText` is a new Widgets member; no other member moves. The rule is in `docs/api/README.md` (*Icon art: the rule*). **Hosts owe, in one list**: (1) **every host** whose degradation stub or facade copy lists the Widgets surface adds `IconText` (an uncropped markup or `""` is a fair stand-in), in the re-vendor commit, or its surface-parity test goes red on the copy; (2) **every host's own icon art** follows the rule in the host's own `R5-ICON` item: a window or settings-page icon cropped at least 0.07 and edged with `S.IconBorder(tex, { fromSkin = true })` (DpsRace's Used column, Usage list, spec and class icons, where a class atlas sub-rect is trimmed inside `SetClassIcon` and edged with `zoom = false` or on a separate Texture; DropWatcher's window item buttons, which read `icon.outline` first and snap their edge to physical pixels; ConsumableMaster's options item rows and `KCMIconButton`/`KCMScoreButton`; KickCD's `settings/Spells_Rows.lua`; QuickComms' `settings/IconBrowser.lua` and `settings/Editors.lua`; an AceGUI `Icon` or `Label` crops through its own `SetImage` texcoords and is edged on a frame of the host's own, never on the pooled image); a HUD or toast icon passes `hud = true` (DpsRace's `BestToast.lua`, DropWatcher's toast); inline `|T` markup for icon art takes `W.IconText` or `:0:0:64:64:5:59:5:59` (DpsRace `Results_Usage.lua`, MultiMeters' tooltip builders and lines, KickCD's `Spells_Header.lua` spec icon, ConsumableMaster's `StatPriority.lua`); (3) a host suite that pinned `:<s>:<s>|t` or `:<s>:<s>:0:0|t` markup, or an id list label's `image` as the icon alone, reads the cropped form. **One smoke check per host that draws an id list or an autocomplete** (AuraMaster, DpsRace, BankLedger, LootHistory and the other `O.IdList` hosts): the entry icons, the suggestion icons and the search box's suggestion icons show no bevel and a 1 px outline in `icon.outline`; an owner-less page shows them cropped only. Step 5 names no hosts: `Widgets.lua` moved to minor 22 for `W.IconText` alone and `lib.TestStrip` did not move, and no Sim file moved, so no scenario or strip changes; the step moves `OptionsIdList.lua`, `OptionsIdSuggest.lua`, `Widgets.lua` and `WidgetsAutocomplete.lua`, and no kit file. The re-cut (`R5-REL`) carries `R5-L1` to `R5-L5` in one re-vendor: it moves `DebugLogWindow.lua`, `OptionsIdList.lua`, `OptionsIdSuggest.lua`, `OptionsSkinPicker.lua`, `PerfPanel.lua`, `SimPanelRender.lua`, `Skin.lua`, `SkinDefs.lua`, `SkinPaint.lua`, `SkinPaintExtras.lua`, `Toast.lua`, `Widgets.lua`, `WidgetsAutocomplete.lua` and `WidgetsCopyWindow.lua`, and no kit file, so a host re-vendoring it owes the five lists above together, and in the re-vendor commit itself the facade names `Band`, `Header` and `IconText` and MultiMeters' `title.bg` fallback `#1D1805`.

The tag moves once more for the skin picker's preview contract (`R6-L1`, Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/`, the owner's images 62, 63 and 66, the lead's call 1), so a re-vendor of an earlier cut comes again. `OptionsSkinPicker.lua` moves to minor 11 (Options 37.4.44.2.7.2.9.15.2.4.18.13.5.5.7.6.11.1.1.4), because minor 10 sits in every host's vendored tree; Outfitter's copy stays at 10 and is not re-vendored, and a client that loads it beside an 11 copy runs 11. No member moves, so no facade, stub or members manifest owes a new name, and no host's degraded-facade `VOCAB` copy changes. **Hosts owe, in one list**: (1) **every host with a preview** passes `spec.preview = { mode, enter, exit, isActive, isShown }` in `core/SkinSetup.lua` in place of `onPreview`, with the mode the round's `00_PLAN.md` call 2 gives it: test mode for AuraMaster, BankLedger, DpsRace, DropWatcher, LootHistory, MultiMeters, QuickComms and WhatGroup; unlock mode for AbsorbTracker, ConsumableMaster, KickCD, PanelMaster and PartyFrameEnhanced (`isActive` answers "unlocked"); `"window"` for LibKa0sSkinTester (the showroom); `"console"` for PrettyChat (the debug console with `/pc test`'s sample lines). Each `enter` and `exit` goes through the addon's own write seam (the one its settings panel, launcher and slash verb use), so they stay in step and its combat refusals still apply; `isActive` and `isShown` read the same state the Launcher descriptor's `isTestMode` / `isLocked` / `isWindowShown` read. PremadeGroupsFilterExtension has no window of its own and passes none; (2) **the host's own enter-only preview goes**: PartyFrameEnhanced's `previewSkin` (`SetByPath("locked", false)` and never back), DropWatcher's and AuraMaster's `SetTestMode(true)` with no undo, and every other `onPreview` that only enters; (3) an unlock host notes in its smoke step that unlock is a stored setting, so a /reload while the picker is up leaves the frames unlocked until `/xx lock`; (4) **one smoke check per host**: with the main surface hidden, open the picker: the mode turns on and the picker stays in front; the eye turns it off and on, dims and lights, and its tooltip says which; close the picker by any route: the addon is back as it was; open it with the mode already on, turn it off with the eye and close: it is on again. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the step moves `OptionsSkinPicker.lua` alone, and no kit file. The re-cut (`R6-REL`) carries `R6-L1` alone, with the review's tooltip fix and `R6-REL`'s CCN split of the eye's paint (`eyeTip`, no behavior change): it moves `OptionsSkinPicker.lua` to minor 11 and no other file, and no kit file, so a host re-vendoring it over the round 5 cut owes the four items above and nothing in the re-vendor commit itself: no facade name, no stub, no fallback copy and no `VOCAB` entry moves. A host re-vendoring over an earlier cut owes the round 5 lists too.

The tag moves once more for the Sim mode checkbox (`R6-SIM-L`, Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND6/` `R6_ADDENDUM_SIM_RENAME_FINISH.md`, the owner's "a sim checkbox in settings (next to test)"), so a re-vendor of an earlier cut comes again. `OptionsCompose.lua` moves to minor 19 (Options 37.4.44.2.7.2.9.15.2.4.19.13.5.5.7.6.11.1.1.4), because minor 18 sits in every host's vendored tree; Outfitter's copy stays at 18 and is not re-vendored, and a client that loads it beside a 19 copy runs 19. No member moves, so no facade, stub or members manifest owes a new name, and no host's degraded-facade `VOCAB` copy changes; a host's degraded `MasterControls` stub keeps answering `{}, function() end`. A host that passes no sim hooks draws exactly the tab it drew, so a host golden of its Master controls rows holds. **Hosts owe, in one list**: (1) **every host with a simulation** (AbsorbTracker, BankLedger, DpsRace, DropWatcher, KickCD, LootHistory and MultiMeters) passes `isSimMode` and `toggleSim` on its `MasterControls` spec, the SAME functions its Launcher descriptor carries (`core/LauncherSetup.lua`), so the box, the launcher's Sim mode entry and `/<slash> sim` are one act; a host whose launcher pair is built inline hoists it to one `NS` pair both read. DpsRace's `toggleSim` (stop if running, else the bare verb's idle step panel) is passed as it is: the composer calls the host's function and picks no scenario; (2) the host's descriptor `get` / `set` answer a row's own `get` / `set` for its path: LibKa0s-Schema's `S.Get` / `S.Set` already do, and a host with its own dispatch (an `ownStorage` table keyed by path, KickCD's own `applyDefault`) routes `state.sim`, or its `simPath`, to the row's functions, and its reset veto keeps the row in the session walk so Reset all settings stops a running sim; (3) the host calls `O.RefreshScalars()` (its `NS.Helpers.RefreshScalars()`) from its sim's listener (`Sim:AddListener`, or the host's own start and stop seams), so a sim started from the slash verb, the sim panel or the launcher, and one that stops itself, shows on an open page at once; (4) a host whose test mode and sim share one preview decides for itself whether the two boxes exclude each other; the composer enforces nothing; (5) **one smoke check per host**: open Master controls; Sim mode sits beside Test mode (beside Lock frame where there is no Test mode); tick it: the sim starts exactly as `/<slash> sim` starts it; untick it: the sim stops; start the sim with `/<slash> sim` with the page open, and again with it closed, then open it: the box is ticked; tick it in combat: it stays unticked; Reset all settings with the sim running stops it; /reload: the box is unticked. Hosts without a simulation owe nothing. Step 5 names no hosts: no Sim file and no `Widgets.lua` moved; the step moves `OptionsCompose.lua` alone, and no kit file. The re-cut (`R6-REL2`) carries `R6-SIM-L` alone: it moves `OptionsCompose.lua` to minor 19 and no other file, and no kit file, so a host re-vendoring it over the round 6 cut (`R6-REL`) owes the five items above and nothing in the re-vendor commit itself: no facade name, no stub, no fallback copy and no `VOCAB` entry moves. A host re-vendoring over an earlier cut owes the `R6-L1` list and the round 5 lists too.

The tag does **not** move for the owner's seventh smoke round's Sim mode rule (`R7-L1`, Ka0sAddonsCommonTasks `docs/2026-11-04-SMOKE_ROUND7/`, call 2: "checked while the sim window is open and/or a sim is running"). The library already expresses it. The Master controls row's get is the host's `isSimMode()` verbatim, its `set(v)` calls `toggleSim()` only when `v` differs, and it re-reads after every write, on every `O.RefreshScalars()` and on each show of its panel. The Launcher menu's Sim mode entry asks `isSimMode()` every time the client draws it. No file under `LibKa0s/` or `tests/_kit/` moved, so there is no re-cut, no re-vendor and no minor. The contract is now stated in the current Options and Launcher documents, and pinned by the *R7-L1* cases in `tests/test_options_compose_sim.lua` and `tests/test_launcher.lua`. **Hosts owe, in one list** (every host with a simulation: AbsorbTracker, BankLedger, DpsRace, DropWatcher, KickCD, LootHistory and MultiMeters): (1) `isSimMode` answers `simWindowShown or simRunning`, read from the same state the sim window and the session report, and both the `MasterControls` spec and the Launcher descriptor carry that one function; (2) `toggleSim` stays the bare `/<slash> sim` verb. From off it opens the sim window, so the box stays ticked after a tick. From *window open, idle* it closes the window, and from running it stops the sim and closes the window, so one untick, or one click on the launcher's entry, leaves the box unticked. A host whose bare verb today only toggles a running sim, or only opens the window, changes the verb's off branch, not the composer's; (3) the host calls `O.RefreshScalars()` from the sim window's `OnShow` and `OnHide` as well as from its sim's listener, so an open settings page follows a window opened or closed from the slash verb, the launcher or the window's own close button. The launcher's menu needs nothing: it asks again on every open; (4) **one smoke check per host**: with Master controls open, `/<slash> sim` opens the window idle and the box is ticked; untick it: the window closes and the box is unticked; tick it: the window opens and the box stays ticked; start a run from the window, close the window with its close button while it runs (where the host lets a run outlive its window): the box stays ticked until the run ends; with the window open and idle, the launcher's right-click menu shows Sim mode ticked, and clicking it closes the window. Hosts without a simulation owe nothing.

The local tag `v1.90.0` moves once, before any push, for the three lines its first cut left on one UI unit (`SF2-L1`, folded in as `SF2-L2`, Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/SF2_REMAINING_EDGES.md`), so a re-vendor of the first cut comes again. Widgets moves to minor 25, WidgetsReorder to 6 and WidgetsDragHandle to 13 (Widgets key 25.6.13.6.8.5, whose document replaces the unreleased 24.5.12.6.8.5 one): the shared menu's divider rule at every depth, a ReorderList row box's edges and a DragHandle strip's own edges are one physical pixel at any UI scale, re-sized on a scale change, through Core minor 16's pixel size and watch. **Hosts owe, in one list**: (1) a re-vendor, nothing else in code: no member, option, facade or stub moves, and no `NEEDS_*` floor rises; (2) a host suite that pins a row box's or a strip's edge thickness reads physical pixels, which the kit's mocks answer as 1 where no `PixelUtil` is stubbed; (3) a host's own `spec.edge` painter is still called with `size = 1`. Step 5 names no host: `Widgets.lua` moved, but `W.TestStrip` draws none of the three lines, and no Sim file moved. The release run is taken again (`docs/automated-tests/20261106-155947/`).

**Step 9 was run for v1.91.0 on 2026-11-06** (`FU-L3`), over the sixteen listed hosts: 305 lookup lines in 284 files, Outfitter Reborn's 19 aside. Every file the sixteen print is named in the Consumers table, so no row moves. The line chart's pixel lines and the four peels add no lookup: a host still finds Core, Widgets and Skin by their majors.

**Step 9 was run for v1.90.0 on 2026-11-06** (`SF1-L3`), over the sixteen listed hosts: 305 lookup lines, Outfitter Reborn's 19 aside. Every file the sixteen print is named in the Consumers table, so no row moves. The pixel edges and `keepScope` add no lookup, and neither do the refresh's three lines (`SF2-L2`).

**Step 9 was run for v1.89.0 on 2026-11-05** (`LK-K2`), over the sixteen listed hosts and Outfitter Reborn: 324 lookup lines. Every file the sixteen print is named in the Consumers table, so no row moves; Outfitter Reborn's lookups other than `modules/IconBrowserSetup.lua` still get no rows.

**Step 9 was run for v1.88.0 on 2026-11-05** (`LK-T2`), over the sixteen listed hosts and Outfitter Reborn: 323 lookup lines. Every file the sixteen print is named in the Consumers table, so no row moves; Outfitter Reborn's lookups other than `modules/IconBrowserSetup.lua` still get no rows, as at v1.87.0. The Toast lookups are unchanged: DpsRace's and Drop Watcher's `core/ToastSetup.lua`.

**Step 9 was run for v1.83.0 on 2026-10-31** (`FX-LK-DOCS` of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`), with DpsRace and LibKa0sSkinTester added to its loop: both were absent from it, and from every row but Toast and Skin. KickCD and MultiMeters joined the Sim row. A broader string grep also shows Perf in BankLedger, PanelMaster, PrettyChat and WhatGroup, but all four stay declined: none of them has a lookup in the loop's sense.

**Step 9 was run for v1.75.0 on 2026-10-23**, over the fourteen run branches: 209 lookup lines in
205 files across the fourteen. Every one is now named in the Consumers table; the sweep found
seven files the table did not name, plus the Sim row's six, and the table names them all: Quick Comms' second Core lookup (`settings/SchemaMembers.lua`) and
its two Widgets lookups (`core/WidgetsSetup.lua`, `settings/Editors.lua`; Quick Comms was missing
from the Widgets row), LootHistory's second Env lookup (`core/Compat.lua`) and its Perf lookup
(`core/PerfSetup.lua`; LootHistory was missing from the Perf row), BankLedger's
`modules/SessionWindow.lua` and MultiMeters' `modules/Window.lua` (both `TestStrip`), and the Sim
row's six seam and session files, which it had left to the host items.

This paragraph says where the consumers stand as of the release being prepared, so it is stale the
moment it is not rewritten. **Rewrite it at the next release**, in the same commit as step 7's other
version-bearing lines. It was carried unchanged from v1.42.0 through v1.46.1 — four releases — on
the strength of the one-line instruction that used to sit here, which is the remembering step 7
exists to replace.

WhatGroup has Core, Env, DebugLog, Media, Options and Slash — `core/CoreSetup.lua`,
`core/EnvSetup.lua`, `core/DebugLogSetup.lua`, `core/MediaSetup.lua`, `settings/OptionsSetup.lua`
(decorated by `settings/Panel.lua`) and `settings/Slash.lua` — and **declines Perf** (`LIBKA0S-15`). It is the host that drove **DebugLog minor 7**: its hand-written
sink had `pcall`'d the format since its own WG-22, and its suite went red on the first load of the
library's, which pre-stringified every vararg and then handed the sentinel to a numeric slot. It is
also the first host to wrap `SetRenderer` **and** `EnsureDefaultsButton` on the Options instance —
to keep a `C_Timer.After(0, …)` hop between a settings canvas's `OnShow` and the AceGUI frames it
builds, which is a taint fix it had already shipped.
LootHistory has Core, Env, Pool, Item, Media, Widgets, DebugLog, Slash and Options. It **declined Perf** until its timeline
ledger wired it (see the Perf row; the v1.75.0 sweep found the row had not caught up), for two independent
reasons — it owns no `OnUpdate`, no repeating ticker and no repaint loop, so there is no bucket to
fill; and its `suspend` would have to stop recording the loot dropping inside window B, so an
experiment would silently cost the user real history (LIBKA0S-17, recorded in its GitHub issues). It
drove no library change: every v1.2.0 surface it needed was already there and all of them fitted.
BankLedger has Core, Env, Pool, Item, Media, Widgets, DebugLog, Slash and Options; it **declines Perf** (its capture engine never runs in combat, and the probe's windows are combat-gated, so every bucket would read 0.000 by construction — see LIBKA0S-17 in its GitHub issues).
`WhoGotLoots` and `BuffTextNotifications` are out of scope until they are on the standard at all.

## Before the first public release

Publication freezes the descriptor contract in the wild — after it, a field may be added but never
removed or repurposed, because you cannot know who has vendored what. Outstanding items to settle
first are tracked as issues on the repo.
