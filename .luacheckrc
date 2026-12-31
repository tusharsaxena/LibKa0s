std = "lua51"
max_line_length = false
codes = true
exclude_files = { "tests/_kit/" }
read_globals = {
  "LibStub", "CreateFrame", "UIParent", "UISpecialFrames", "DEFAULT_CHAT_FRAME",
  "STATICPOPUP_NUMDIALOGS",   -- how many StaticPopupN frames Core.RaiseStaticPopups walks
  "time", "date", "debugprofilestop", "UnitAffectingCombat", "InCombatLockdown",
  "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE", "WOW_PROJECT_CAMELOT",   -- LibKa0s-Compat-1.0's client helpers; CAMELOT is nil on Retail
  "C_AddOns",   -- Env's TOC reader and the id list help-art guard; never the bare globals
  "C_Map",   -- the player's map id, read by LibKa0s-Env-1.0
  "C_Item", "C_Timer", "ITEM_QUALITY_COLORS",   -- read by LibKa0s-Item-1.0
  "ForeverDB",   -- the data addon LibKa0s-ForeverDB-1.0 reads, bare and at call time, after its own LoadAddOn
  "ForeverDBAPI",   -- ForeverDB's own API, read bare and at call time by Recipes.GatherNode while ForeverDB is loaded
  "ForeverDBFull",   -- ForeverDB_Full's global, read bare and at call time once a host's LoadFull() loaded it
  -- An id list's name lookups (LibKa0s-Options-1.0's ResolveId / IdInput / IdList, minor 16), each
  -- read at call time and guarded, so a client without one degrades to id-only input.
  "C_Spell", "C_CurrencyInfo",
  -- IdInput's suggestions (issue #31): the bags and the spellbook it lists, the quality tier it
  -- labels an item's rank with, and the dropdown's backdrop. All read at call time and guarded.
  "C_Container", "C_SpellBook", "C_TradeSkillUI", "Enum", "NUM_TOTAL_EQUIPPED_BAG_SLOTS",
  "NUM_BAG_SLOTS", "BackdropTemplateMixin",
  "GetBuildInfo",   -- the client interface version a perf record stamps
  "GetLocale",      -- the client locale, printed by the DebugLog diagnostics report's header
  -- The settings canvas (LibKa0s-Options-1.0). `Settings` is the public registration API;
  -- `SettingsPanel` is private and only ever reached inside a pcall, for expanding the left tree,
  -- or guarded, for the combat refusal, or type-checked for IB.Lease's OnHide hook (IconBrowser
  -- minor 3). `HideUIPanel` is that refusal's older fallback.
  "Settings", "SettingsPanel", "HideUIPanel", "GameTooltip",
  -- The client's red error line, LibKa0s-Widgets-1.0's fold refusal in combat when the host says
  -- nothing itself (WidgetsHeader minor 5), type-checked at call time.
  "UIErrorsFrame",
  -- LibKa0s-TooltipBlock-1.0: the post-call registry and the item tooltips ShownItemID reads,
  -- each existence-checked at call time.
  "TooltipDataProcessor", "ItemRefTooltip", "ShoppingTooltip1", "ShoppingTooltip2",
  -- The pointer, for LibKa0s-Widgets-1.0's ReorderList drag. GetCursorPosition answers SCALED
  -- coordinates, so callers divide by UIParent:GetEffectiveScale(); IsMouseButtonDown is polled
  -- to end a drag whose release was never delivered back to the handle.
  "GetCursorPosition", "IsMouseButtonDown",
  -- A name dropped on a settings page's save box (OptionsSaveBox.lua) is typed text, not a save.
  "GetCursorInfo",
  -- The frame under the cursor, for LibKa0s-Widgets-1.0's frame picker (WidgetsFramePick minor 1);
  -- both clients have it, read at call time and guarded.
  "GetMouseFoci",
  -- Blizzard stopwatch, driven by the measurement windows. Called as Lua functions rather than
  -- via "/sw play": RunMacroText is protected and would fail in combat.
  "Stopwatch_Clear", "Stopwatch_Play", "Stopwatch_Pause", "StopwatchFrame",
  -- Capture context, so a saved record says who/where/what.
  "UnitName", "UnitLevel", "UnitClass", "UnitExists", "GetRealmName", "GetZoneText", "GetSubZoneText",
  -- The client's class palette, read by LibKa0s-Core-1.0's ClassColor. RAID_CLASS_COLORS rather
  -- than C_ClassColor because it is the table every other UI on the player's screen already reads.
  "RAID_CLASS_COLORS",
  -- The client's own "would RegisterEvent raise?", the front gate of Core's SafeRegisterEvent
  -- family. Read at call time and optional: a client without it takes the pcall rung.
  "C_EventUtils",
  -- `C_SpecializationInfo` is the namespaced rung P.Context prefers; the two bare names are the
  -- deprecated fallback it keeps for a client that has not moved yet.
  "C_SpecializationInfo",
  -- Compat minor 4's character identity (W1-LK-02): the regional-names test and AceDB 40's rungs.
  "RegionalUniqueNamesEnabled", "UnitNameUnmodified", "C_GameRules",
  -- Compat minor 6's bank readers (K101-LK-01, LibKa0s#101): CanViewBank and the purchased-tab count.
  "C_Bank",
  "GetSpecialization", "GetSpecializationInfo", "IsInInstance", "IsInRaid", "IsInGroup",
  "GetNumGroupMembers",
  -- LibKa0s-Compat-1.0's ladders: the deprecated spell globals below C_Spell, and 12.0's secret
  -- tests. Every one read bare, at call time, and guarded for absence.
  "GetSpellInfo", "GetSpellTexture", "GetSpellCooldown", "issecretvalue", "canaccessvalue",
  -- LibKa0s-Role-1.0 (Role.lua): the class list, the per-class spec reads, the group-assigned role
  -- and WoW Forever's talent groups. Every one read bare, at call time, and guarded for absence.
  "GetNumClasses", "GetClassInfo", "C_CreatureInfo", "GetNumSpecializationsForClassID",
  "GetSpecializationInfoForClassID", "UnitGroupRolesAssigned", "C_ClassTalents", "C_Traits",
  -- The client's context menu (11.0+), which LibKa0s-Launcher-1.0's right click opens (minor 4).
  -- Read at call time and guarded: a client without it degrades to opening the settings panel.
  "MenuUtil", "MenuResponse",
  -- The macro icon selector's lists, which LibKa0s-IconBrowser-1.0 reads (IconBrowserSources.lua,
  -- IB.MacroIcons). Read at call time, presence-checked and pcall'd.
  "GetLooseMacroIcons", "GetMacroIcons", "GetLooseMacroItemIcons", "GetMacroItemIcons",
  -- Its window: the template probe (C_XMLUtil.GetTemplateInfo) and the color picker the glyph
  -- swatch opens, hidden when the browser closes. Both read at call time and guarded.
  "C_XMLUtil", "ColorPickerFrame",
  -- The client's key-binding API and its words, for LibKa0s-Options-1.0's Keybindings tab
  -- (OptionsKeybinds.lua). Every one read bare, at call time, and guarded for absence; the tab
  -- writes no BINDING_* global and never reads Bindings.xml.
  "GetBindingKey", "GetBindingAction", "SetBinding", "SaveBindings", "GetCurrentBindingSet",
  "GetBindingText", "GetBindingName", "GetConvertedKeyOrButton", "IsKeyPressIgnoredForBinding",
  "CreateKeyChordStringUsingMetaKeyState", "IsAltKeyDown", "IsControlKeyDown", "IsShiftKeyDown",
  "IsMetaKeyDown", "Screenshot", "NOT_BOUND", "KEY_BOUND", "KEY_UNBOUND_ERROR",
  "CHARACTER_BINDINGS", "ACCOUNT_BINDINGS",
  -- The client's error handler, which LibKa0s-Skin-1.0 hands a raising repaint primitive or
  -- OnLooksChanged listener so the rest of the pass still runs. Read at call time and guarded.
  "geterrorhandler",
  -- The Skin primitives (SkinPaint*.lua): a ColorMixin for SetGradient, the per-owner font objects,
  -- the client's standard face (S.GetFont when a skin names none) and the hook a checkbox's mark
  -- follows SetChecked through. Each read at call time and guarded for absence.
  "CreateColor", "CreateFont", "STANDARD_TEXT_FONT", "hooksecurefunc",
  -- The client's pixel factor, which a 1 px skin edge is sized by (SkinPaintExtras' P.px), read at
  -- call time and guarded for absence.
  "PixelUtil",
  -- The Appearance tab (OptionsAppearance.lua): its copy confirmation and its reload popup are
  -- Blizzard StaticPopups, and the reload accept calls the client's reload. Each read at call time
  -- and guarded. The tab defines its two dialogs in StaticPopupDialogs, keyed LIBKA0S_SKIN_*, when
  -- it shows them, so that one table's fields are writable; the table itself is never replaced.
  "C_UI", "ReloadUI", "StaticPopup_Show",
  -- LibKa0s-Toast-1.0: the clock its countdown pauses and resumes on, and the alert sound, played
  -- only when the host asks (PlaySound and SOUNDKIT read at call time and guarded).
  "GetTime", "PlaySound", "SOUNDKIT",
  "PlaySoundFile",   -- the sound picker's play button, read at call time and guarded (OptionsMedia.lua)
  -- LibKa0s-Callout-1.0's text to speech (SpeakText, GetTtsVoices), read at call time and guarded.
  "C_VoiceChat",
  -- LibKa0s-WaypointArrow-1.0: the player's facing and the map vector its world reads build, each
  -- read at call time, presence-checked and pcall'd.
  "GetPlayerFacing", "CreateVector2D",
  -- Its right-click menu (minor 2): the chat box Share in chat opens (12.0's ChatFrameUtil, else the
  -- older global) and the world map Show on map opens, each read at call time and guarded.
  "ChatFrameUtil", "ChatFrame_OpenChat", "OpenWorldMap",
  StaticPopupDialogs = { other_fields = true, read_only = false },
}
-- The host's SavedVariables global is named at runtime by the descriptor, so persistence writes
-- through _G[name]. That is the one sanctioned _G mutation in this library.
globals = { "_G" }
-- No top-level `ignore` (lint, v2.127.0): it reaches every file, so it is a blanket whatever
-- codes it names. A receiver a calling convention forces and the body never reads -- `lib:New`,
-- which every host calls with a colon but whose body reads `lib` (a LibStub minor upgrade
-- mutates the shared table in place), or an instance method that closes over its instance -- is
-- written `function lib.New(_, descriptor)`: the colon call still lands, and an unused receiver
-- is a name luacheck already ignores rather than a code silenced for the whole tree.

-- The test tree is linted. Only `tests/_kit/` is excluded, because it is a byte copy of
-- `testkit/`, which is linted here as source: linting both would report every finding twice, and
-- would let the copy drift green while the original went red.
--
-- The kit publishes its exposed table under a per-repo global -- `LK_TEST` here, written at
-- tests/run.lua:37 and read by every suite file. It is declared in this stanza rather than in the
-- top-level `read_globals` on purpose: a name declared at the top level is a name `LibKa0s/*.lua`
-- may then read unchallenged, and no shipped library file may ever reach for the harness.
-- `globals` rather than `read_globals` because tests/run.lua is the writer.
files["tests/"] = {
  globals = { "LK_TEST" },
}

-- EllesmereUI's two globals, readable in LibKa0s/SkinEUI.lua and no other file, so luacheck itself
-- holds library-stack-§6's skinning exception to its one file: the provider reads the EllesmereUI
-- table and its EllesmereUIDB SavedVariables at call time, nil-guarded, and never writes either.
files["LibKa0s/SkinEUI.lua"] = {
  read_globals = { "EllesmereUI", "EllesmereUIDB" },
}

-- TomTom's global (WaypointArrowProvider.lua, IR-LK-141, LibKa0s#141): read at call time only after
-- C_AddOns says the TomTom folder is loaded, guarded for a table with an AddWaypoint, and called
-- under pcall. Scoped to the one file, so no other payload file may reach for it unchallenged.
files["LibKa0s/WaypointArrowProvider.lua"] = {
  read_globals = { "TomTom" },
}

-- The chat send (ExportChat.lua, FU-LK-163, LibKa0s#163): the client's senders, the target reads and
-- the localized "no player named" line, each read at call time and checked for absence. Scoped to
-- the one file, so no other payload file may send chat unchallenged.
files["LibKa0s/ExportChat.lua"] = {
  read_globals = { "C_ChatInfo", "SendChatMessage", "UnitIsPlayer", "GetUnitName", "ERR_CHAT_PLAYER_NOT_FOUND_S" },
}

-- The fade's headless switch (WidgetsFade.lua, LK-FADE): the test kit's mock sets it to "instant";
-- the client never defines it, so the fade runs live there. Scoped to the one file that reads it.
files["LibKa0s/WidgetsFade.lua"] = {
  read_globals = { "LIBKA0S_FADE_MODE" },
}

-- LibKa0s-Verdict-1.0's client reads (VerdictReads.lua): the item, tooltip, inventory, container,
-- collection and profession APIs it reads, and the two optional addons it calls (Pawn, CanIMogIt),
-- each read bare at call time, guarded for absence and, for the addons, pcall'd. Scoped to the one
-- file, so no other payload file may reach for them unchallenged.
files["LibKa0s/VerdictReads.lua"] = {
  read_globals = {
    "C_TooltipInfo", "GetInventoryItemLink", "ItemLocation", "C_TransmogCollection",
    "LOCALIZED_CLASS_NAMES_MALE", "LOCALIZED_CLASS_NAMES_FEMALE", "C_MountJournal", "C_PetJournal",
    "C_ToyBox", "PlayerHasToy", "GetProfessions", "GetProfessionInfo", "CanIMogIt",
    "PawnIsReady", "PawnIsInitialized", "PawnGetItemData", "PawnIsItemAnUpgrade", "PawnFindScaleForSpec",
    "PawnIsScaleVisible", "PawnCommon", "PawnGetSingleValueFromItem", "GetSpecializationInfoByID",
  },
}
