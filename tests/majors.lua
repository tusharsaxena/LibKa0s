-- tests/majors.lua — every major this library ships and the files that make it up, in
-- LibKa0s.xml order. Returns the table; loaded with `dofile`.
--
-- It lives in its own file because it has two readers that must never disagree: tests/run.lua,
-- which publishes it to the suites as `T.majors`, and tools/gen-api-members.lua, which is not a
-- test and cannot reach a local inside the runner. A second copy in the tool is a second thing to
-- update when a major is added, and the failure it produces — a published member manifest for nine
-- majors out of ten — is silent in exactly the way this repo keeps building gates against.

-- tests/test_versioning.lua iterates this instead of naming Perf's two files inline, so adding a
-- major is one row here rather than an edit scattered through the suite — and a major added to the
-- XML but forgotten here surfaces as a versioning failure instead of as silence.
--
-- `paired` names a secondary file carrying the __<file>Minor / __<file>ProbeMinor guard, so the
-- pairing assertion generalizes with the rest.
local MAJORS = {
  {
    major = "LibKa0s-Core-1.0",
    files = { "Core", "CorePixel", "CoreIcon" },
    primary = "Core",
    paired = {
      { file = "CorePixel", minorField = "__pixelMinor", probeField = "__pixelShellMinor" },
      { file = "CoreIcon", minorField = "__iconMinor", probeField = "__iconShellMinor" },
    },
  },
  {
    major = "LibKa0s-Tooltip-1.0",
    files = { "Tooltip" },
    primary = "Tooltip",
  },
  {
    major = "LibKa0s-TooltipBlock-1.0",
    files = { "TooltipBlock", "TooltipBlockRoles" },
    primary = "TooltipBlock",
    paired = {
      { file = "TooltipBlockRoles", minorField = "__rolesMinor", probeField = "__rolesShellMinor" },
    },
  },
  {
    major = "LibKa0s-Env-1.0",
    files = { "Env" },
    primary = "Env",
  },
  {
    major = "LibKa0s-Compat-1.0",
    files = { "Compat" },
    primary = "Compat",
  },
  {
    major = "LibKa0s-Role-1.0",
    files = { "Role" },
    primary = "Role",
  },
  {
    major = "LibKa0s-Lifecycle-1.0",
    files = { "Lifecycle" },
    primary = "Lifecycle",
  },
  {
    major = "LibKa0s-Stepper-1.0",
    files = { "Stepper", "StepperIndex" },
    primary = "Stepper",
    paired = {
      { file = "StepperIndex", minorField = "__indexMinor", probeField = "__indexShellMinor" },
    },
  },
  {
    major = "LibKa0s-Bus-1.0",
    files = { "Bus" },
    primary = "Bus",
  },
  {
    major = "LibKa0s-Schema-1.0",
    files = { "Schema" },
    primary = "Schema",
  },
  {
    major = "LibKa0s-Pool-1.0",
    files = { "Pool" },
    primary = "Pool",
  },
  {
    major = "LibKa0s-Item-1.0",
    files = { "Item" },
    primary = "Item",
  },
  {
    major = "LibKa0s-ForeverDB-1.0",
    files = { "ForeverDB", "ForeverDBCreatures", "ForeverDBLoad", "ForeverDBSpots", "ForeverDBStore", "ForeverDBSources" },
    primary = "ForeverDB",
    paired = {
      { file = "ForeverDBCreatures", minorField = "__creaturesMinor", probeField = "__creaturesShellMinor" },
      { file = "ForeverDBLoad", minorField = "__loadMinor", probeField = "__loadShellMinor" },
      { file = "ForeverDBSpots", minorField = "__spotsMinor", probeField = "__spotsShellMinor" },
      { file = "ForeverDBStore", minorField = "__storeMinor", probeField = "__storeShellMinor" },
      { file = "ForeverDBSources", minorField = "__sourcesMinor", probeField = "__sourcesShellMinor" },
    },
  },
  {
    major = "LibKa0s-Recipes-1.0",
    files = { "Recipes", "RecipesForever", "GatherNodes" },
    primary = "Recipes",
    paired = {
      { file = "RecipesForever", minorField = "__dataMinor", probeField = "__dataShellMinor" },
      { file = "GatherNodes", minorField = "__gatherMinor", probeField = "__gatherShellMinor" },
    },
  },
  {
    major = "LibKa0s-Verdict-1.0",
    files = { "Verdict", "VerdictConstants", "VerdictClassData", "VerdictTierTokens", "VerdictEvaluate",
      "VerdictReads", "VerdictCollect", "VerdictFacts", "VerdictScore", "VerdictGear",
      "VerdictSettings" },
    primary = "Verdict",
    paired = {
      { file = "VerdictConstants", minorField = "__constantsMinor", probeField = "__constantsShellMinor" },
      { file = "VerdictClassData", minorField = "__classDataMinor", probeField = "__classDataShellMinor" },
      { file = "VerdictTierTokens", minorField = "__tierTokensMinor", probeField = "__tierTokensShellMinor" },
      { file = "VerdictEvaluate", minorField = "__evaluateMinor", probeField = "__evaluateShellMinor" },
      { file = "VerdictReads", minorField = "__readsMinor", probeField = "__readsShellMinor" },
      { file = "VerdictCollect", minorField = "__collectMinor", probeField = "__collectShellMinor" },
      { file = "VerdictFacts", minorField = "__factsMinor", probeField = "__factsShellMinor" },
      { file = "VerdictScore", minorField = "__scoreMinor", probeField = "__scoreShellMinor" },
      { file = "VerdictGear", minorField = "__gearMinor", probeField = "__gearShellMinor" },
      { file = "VerdictSettings", minorField = "__settingsMinor", probeField = "__settingsShellMinor" },
    },
  },
  {
    major = "LibKa0s-Glow-1.0",
    files = { "Glow" },
    primary = "Glow",
  },
  {
    major = "LibKa0s-Toast-1.0",
    files = { "Toast" },
    primary = "Toast",
  },
  {
    major = "LibKa0s-Feed-1.0",
    files = { "Feed", "FeedModel", "FeedRow", "FeedRowFit", "FeedInput", "FeedPreview" },
    primary = "Feed",
    paired = {
      { file = "FeedModel", minorField = "__modelMinor", probeField = "__modelShellMinor" },
      { file = "FeedRow", minorField = "__rowMinor", probeField = "__rowShellMinor" },
      { file = "FeedRowFit", minorField = "__fitMinor", probeField = "__fitShellMinor" },
      { file = "FeedInput", minorField = "__inputMinor", probeField = "__inputShellMinor" },
      { file = "FeedPreview", minorField = "__previewMinor", probeField = "__previewShellMinor" },
    },
  },
  {
    major = "LibKa0s-Callout-1.0",
    files = { "Callout", "CalloutRoute", "CalloutSound", "CalloutSettings" },
    primary = "Callout",
    paired = {
      { file = "CalloutRoute", minorField = "__routeMinor", probeField = "__routeShellMinor" },
      { file = "CalloutSound", minorField = "__soundMinor", probeField = "__soundShellMinor" },
      { file = "CalloutSettings", minorField = "__settingsMinor", probeField = "__settingsShellMinor" },
    },
  },
  {
    major = "LibKa0s-WaypointArrow-1.0",
    files = { "WaypointArrow", "WaypointArrowSettings", "WaypointArrowProvider" },
    primary = "WaypointArrow",
    paired = {
      { file = "WaypointArrowSettings", minorField = "__settingsMinor", probeField = "__settingsShellMinor" },
      { file = "WaypointArrowProvider", minorField = "__providerMinor", probeField = "__providerShellMinor" },
    },
  },
  {
    major = "LibKa0s-Charts-1.0",
    files = { "Charts", "ChartsRender", "ChartsHeatmap" },
    primary = "Charts",
    paired = {
      { file = "ChartsRender", minorField = "__renderMinor", probeField = "__renderShellMinor" },
      { file = "ChartsHeatmap", minorField = "__heatmapMinor", probeField = "__heatmapShellMinor" },
    },
  },
  {
    major = "LibKa0s-Media-1.0",
    files = { "Media", "MediaIcons" },
    primary = "Media",
    paired = {
      { file = "MediaIcons", minorField = "__iconsMinor", probeField = "__iconsShellMinor" },
    },
  },
  {
    major = "LibKa0s-Skin-1.0",
    files = { "Skin", "SkinOwnerTokens", "SkinDefs", "SkinDefsOthers", "SkinPaint", "SkinPaintExtras", "SkinPaintTitle", "SkinPaintHud", "SkinAceConfirm", "SkinPaintControls", "SkinPaintNav", "SkinEUI", "SkinAce" },
    primary = "Skin",
    paired = {
      { file = "SkinOwnerTokens", minorField = "__tokensMinor", probeField = "__tokensShellMinor" },
      { file = "SkinDefs", minorField = "__defsMinor", probeField = "__defsShellMinor" },
      { file = "SkinDefsOthers", minorField = "__othersMinor", probeField = "__othersShellMinor" },
      { file = "SkinPaint", minorField = "__paintMinor", probeField = "__paintShellMinor" },
      { file = "SkinPaintExtras", minorField = "__extrasMinor", probeField = "__extrasShellMinor" },
      { file = "SkinPaintTitle", minorField = "__titleMinor", probeField = "__titleShellMinor" },
      { file = "SkinPaintHud", minorField = "__hudMinor", probeField = "__hudShellMinor" },
      { file = "SkinAceConfirm", minorField = "__confirmMinor", probeField = "__confirmShellMinor" },
      { file = "SkinPaintControls", minorField = "__controlsMinor", probeField = "__controlsShellMinor" },
      { file = "SkinPaintNav", minorField = "__paintNavMinor", probeField = "__paintNavShellMinor" },
      { file = "SkinEUI", minorField = "__euiMinor", probeField = "__euiShellMinor" },
      { file = "SkinAce", minorField = "__aceMinor", probeField = "__aceShellMinor" },
    },
  },
  {
    major = "LibKa0s-Widgets-1.0",
    files = { "Widgets", "WidgetsDropdown", "WidgetsReorder", "WidgetsDragHandle", "WidgetsDragHandleTip", "WidgetsLineChart", "WidgetsAutocomplete", "WidgetsCopyWindow", "WidgetsHeader", "WidgetsBar", "WidgetsDragPlace", "WidgetsFramePick", "WidgetsFade", "WidgetsSearchBox", "WidgetsLoading", "WidgetsVirtualList", "WidgetsReorderPool", "WidgetsVirtualBand", "WidgetsMarker", "WidgetsToolScale", "WidgetsSaveBox" },
    primary = "Widgets",
    paired = {
      { file = "WidgetsDropdown",   minorField = "__dropdownMinor", probeField = "__dropdownShellMinor" },
      { file = "WidgetsReorder",    minorField = "__reorderMinor", probeField = "__reorderShellMinor" },
      { file = "WidgetsDragHandle", minorField = "__dragMinor",    probeField = "__dragShellMinor" },
      { file = "WidgetsDragHandleTip", minorField = "__dragTipMinor", probeField = "__dragTipShellMinor" },
      { file = "WidgetsLineChart",  minorField = "__chartMinor",   probeField = "__chartShellMinor" },
      { file = "WidgetsAutocomplete", minorField = "__autocompleteMinor", probeField = "__autocompleteShellMinor" },
      { file = "WidgetsCopyWindow", minorField = "__copyMinor", probeField = "__copyShellMinor" },
      { file = "WidgetsHeader", minorField = "__headerMinor", probeField = "__headerShellMinor" },
      { file = "WidgetsBar", minorField = "__barMinor", probeField = "__barShellMinor" },
      { file = "WidgetsDragPlace", minorField = "__placeMinor", probeField = "__placeShellMinor" },
      { file = "WidgetsFramePick", minorField = "__framePickMinor", probeField = "__framePickShellMinor" },
      { file = "WidgetsFade", minorField = "__fadeMinor", probeField = "__fadeShellMinor" },
      { file = "WidgetsSearchBox", minorField = "__searchMinor", probeField = "__searchShellMinor" },
      { file = "WidgetsLoading", minorField = "__loadingMinor", probeField = "__loadingShellMinor" },
      { file = "WidgetsVirtualList", minorField = "__vlistMinor", probeField = "__vlistShellMinor" },
      { file = "WidgetsReorderPool", minorField = "__reorderPoolMinor", probeField = "__reorderPoolShellMinor" },
      { file = "WidgetsVirtualBand", minorField = "__vbandMinor", probeField = "__vbandShellMinor" },
      { file = "WidgetsMarker", minorField = "__markerMinor", probeField = "__markerShellMinor" },
      { file = "WidgetsToolScale", minorField = "__toolScaleMinor", probeField = "__toolScaleShellMinor" },
      { file = "WidgetsSaveBox", minorField = "__saveMinor", probeField = "__saveShellMinor" },
    },
  },
  {
    major = "LibKa0s-Export-1.0",
    files = { "Export", "ExportWindow", "ExportChat" },
    primary = "Export",
    paired = {
      { file = "ExportWindow", minorField = "__windowMinor", probeField = "__windowShellMinor" },
      { file = "ExportChat", minorField = "__chatMinor", probeField = "__chatShellMinor" },
    },
  },
  {
    major = "LibKa0s-DebugLog-1.0",
    files = { "DebugLog", "DebugLogDiagnostics", "DebugLogGates", "DebugLogWindow", "DebugLogTiming" },
    primary = "DebugLog",
    paired = {
      { file = "DebugLogDiagnostics", minorField = "__diagMinor",  probeField = "__diagShellMinor" },
      { file = "DebugLogGates",       minorField = "__gatesMinor", probeField = "__gatesShellMinor" },
      { file = "DebugLogWindow",      minorField = "__windowMinor", probeField = "__windowShellMinor" },
      { file = "DebugLogTiming",      minorField = "__timingMinor", probeField = "__timingShellMinor" },
    },
  },
  {
    major = "LibKa0s-Slash-1.0",
    files = { "Slash", "SlashParse" },
    primary = "Slash",
    paired = { { file = "SlashParse", minorField = "__parseMinor", probeField = "__parseShellMinor" } },
  },
  {
    major = "LibKa0s-Launcher-1.0",
    files = { "Launcher" },
    primary = "Launcher",
  },
  {
    major = "LibKa0s-Options-1.0",
    files = { "Options", "OptionsRegistry", "OptionsWidgets", "OptionsFlow", "OptionsIds", "OptionsIdSuggest", "OptionsIdList", "OptionsTabs", "OptionsTabbed", "OptionsHeader", "OptionsCombat", "OptionsCompose", "OptionsComposeMaster", "OptionsScroll", "OptionsNav", "OptionsDrawer", "OptionsKeybinds", "OptionsAppearance", "OptionsSkinPicker", "OptionsSkinPickerQueue", "OptionsSkinPickerRows", "OptionsSwitch", "OptionsMedia", "OptionsIconChooser", "OptionsDefaultLine", "OptionsWindowTab", "OptionsSaveBox" },
    primary = "Options",
    paired = {
      { file = "OptionsRegistry", minorField = "__registryMinor", probeField = "__registryShellMinor" },
      { file = "OptionsWidgets", minorField = "__widgetsMinor", probeField = "__widgetsShellMinor" },
      { file = "OptionsFlow", minorField = "__flowMinor", probeField = "__flowShellMinor" },
      { file = "OptionsIds",     minorField = "__idsMinor",     probeField = "__idsShellMinor" },
      { file = "OptionsIdSuggest", minorField = "__suggestMinor", probeField = "__suggestShellMinor" },
      { file = "OptionsIdList",  minorField = "__idListMinor",  probeField = "__idListShellMinor" },
      { file = "OptionsTabs",    minorField = "__tabsMinor",    probeField = "__tabsShellMinor" },
      { file = "OptionsTabbed", minorField = "__tabbedMinor", probeField = "__tabbedShellMinor" },
      { file = "OptionsHeader", minorField = "__headerMinor", probeField = "__headerShellMinor" },
      { file = "OptionsCombat",  minorField = "__combatMinor",  probeField = "__combatShellMinor" },
      { file = "OptionsCompose", minorField = "__composeMinor", probeField = "__composeShellMinor" },
      { file = "OptionsComposeMaster", minorField = "__masterMinor", probeField = "__masterShellMinor" },
      { file = "OptionsScroll",  minorField = "__scrollMinor",  probeField = "__scrollShellMinor" },
      { file = "OptionsNav",     minorField = "__navMinor",     probeField = "__navShellMinor" },
      { file = "OptionsDrawer",  minorField = "__drawerMinor",  probeField = "__drawerShellMinor" },
      { file = "OptionsKeybinds", minorField = "__keybindsMinor", probeField = "__keybindsShellMinor" },
      { file = "OptionsAppearance", minorField = "__appearanceMinor", probeField = "__appearanceShellMinor" },
      { file = "OptionsSkinPicker", minorField = "__pickerMinor", probeField = "__pickerShellMinor" },
      { file = "OptionsSkinPickerQueue", minorField = "__pickerQueueMinor", probeField = "__pickerQueueShellMinor" },
      { file = "OptionsSkinPickerRows", minorField = "__pickerRowsMinor", probeField = "__pickerRowsShellMinor" },
      { file = "OptionsSwitch", minorField = "__switchMinor", probeField = "__switchShellMinor" },
      { file = "OptionsMedia", minorField = "__mediaMinor", probeField = "__mediaShellMinor" },
      { file = "OptionsIconChooser", minorField = "__chooserMinor", probeField = "__chooserShellMinor" },
      { file = "OptionsDefaultLine", minorField = "__defaultLineMinor", probeField = "__defaultLineShellMinor" },
      { file = "OptionsWindowTab", minorField = "__windowTabMinor", probeField = "__windowTabShellMinor" },
      { file = "OptionsSaveBox", minorField = "__saveBoxMinor", probeField = "__saveBoxShellMinor" },
    },
  },
  {
    major = "LibKa0s-IconBrowser-1.0",
    files = { "IconBrowserSources", "IconBrowserWindow", "IconBrowser", "IconBrowserLease" },
    primary = "IconBrowserSources",
    paired = {
      { file = "IconBrowserWindow", minorField = "__windowMinor", probeField = "__windowShellMinor" },
      { file = "IconBrowser", minorField = "__browserMinor", probeField = "__browserShellMinor" },
      { file = "IconBrowserLease", minorField = "__leaseMinor", probeField = "__leaseShellMinor" },
    },
  },
  {
    major = "LibKa0s-Perf-1.0",
    files = { "Perf", "PerfSampler", "PerfCommands", "PerfPanel" },
    primary = "Perf",
    paired = {
      { file = "PerfSampler",  minorField = "__samplerMinor",  probeField = "__samplerShellMinor" },
      { file = "PerfCommands", minorField = "__commandsMinor", probeField = "__commandsShellMinor" },
      { file = "PerfPanel",    minorField = "__panelMinor",    probeField = "__panelProbeMinor" },
    },
  },
  {
    major = "LibKa0s-Sim-1.0",
    files = { "Sim", "SimTimeline", "SimPanel", "SimPanelRender" },
    primary = "Sim",
    paired = {
      { file = "SimTimeline", minorField = "__timelineMinor", probeField = "__timelineShellMinor" },
      { file = "SimPanel", minorField = "__panelMinor", probeField = "__panelShellMinor" },
      { file = "SimPanelRender", minorField = "__renderMinor", probeField = "__renderShellMinor" },
    },
  },
}
return MAJORS
