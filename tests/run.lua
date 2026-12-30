-- Headless test runner for LibKa0s.
-- Run from the repo root:  lua tests/run.lua
--
-- The registry, the assertions, the source loader and the universal WoW-API mock live in the shared
-- kit. This repo consumes its own kit through tests/_kit/ rather than reaching into testkit/
-- directly, so LibKa0s is a consumer on exactly the same terms as every addon: `diff -r testkit
-- tests/_kit` is the same gate here as it is downstream, and a kit change that would break a
-- consumer breaks this repo first.

local Kit        = dofile("tests/_kit/framework.lua")
local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

-- Loader.addonName stays nil: library chunks take no arguments, unlike an addon's
-- `local addonName, NS = ...` header.
--
-- The load list is DERIVED from LibKa0s.xml rather than re-typed here. The XML is what the game
-- loads; a list typed beside it is a second copy that drifts, and a short copy does not raise —
-- it just leaves a module undefined for whichever cases never reach it. Deriving makes the two
-- impossible to disagree, and a file added to the XML with nothing on disk fails the run loudly.
-- This is the shape `testing-§10` asks every consumer for, so the reference implementation runs it
-- on itself first.
-- From kit revision 80 (LibKa0s#153) it is both aggregates, LibKa0s.xml then LibKa0sForever.xml,
-- through `Loader.libKa0sFiles`: this repo ships every file, so it loads every file.
local mocks = buildMocks()
Loader.loadAll(Loader.libKa0sFiles("LibKa0s"), nil, mocks)

-- Every major this library ships and the files that make it up, in LibKa0s.xml order.
--
-- tests/test_versioning.lua iterates this instead of naming Perf's two files inline, so adding a
-- major is one row there rather than an edit scattered through the suite — and a major added to
-- the XML but forgotten here surfaces as a versioning failure instead of as silence. It is
-- declared in tests/majors.lua rather than here because tools/gen-api-members.lua reads the same
-- list to publish each major's member manifest, and cannot reach a local inside this file.
local MAJORS = dofile("tests/majors.lua")

-- Kit.expose merges `test` and the assertions in, so the key set every existing suite file reads is
-- unchanged by the move to the shared harness.
_G.LK_TEST = Kit.expose{
  mocks = mocks,
  -- The one source loader, so a fixture dofile'd by many suites shares its chunk cache rather than
  -- holding a compiled copy of every file it loads per suite (the leak gate counts those).
  loader = Loader,
  lib = mocks.LibStub("LibKa0s-Perf-1.0"),
  media = mocks.LibStub("LibKa0s-Media-1.0"),
  widgets = mocks.LibStub("LibKa0s-Widgets-1.0"),
  core = mocks.LibStub("LibKa0s-Core-1.0"),
  tooltip = mocks.LibStub("LibKa0s-Tooltip-1.0"),
  tooltipBlock = mocks.LibStub("LibKa0s-TooltipBlock-1.0"),
  env = mocks.LibStub("LibKa0s-Env-1.0"),
  compat = mocks.LibStub("LibKa0s-Compat-1.0"),
  role = mocks.LibStub("LibKa0s-Role-1.0"),
  lifecycle = mocks.LibStub("LibKa0s-Lifecycle-1.0"),
  stepper = mocks.LibStub("LibKa0s-Stepper-1.0"),
  bus = mocks.LibStub("LibKa0s-Bus-1.0"),
  schema = mocks.LibStub("LibKa0s-Schema-1.0"),
  pool = mocks.LibStub("LibKa0s-Pool-1.0"),
  item = mocks.LibStub("LibKa0s-Item-1.0"),
  foreverdb = mocks.LibStub("LibKa0s-ForeverDB-1.0"),
  recipes = mocks.LibStub("LibKa0s-Recipes-1.0"),
  verdict = mocks.LibStub("LibKa0s-Verdict-1.0"),
  glow = mocks.LibStub("LibKa0s-Glow-1.0"),
  toast = mocks.LibStub("LibKa0s-Toast-1.0"),
  feed = mocks.LibStub("LibKa0s-Feed-1.0"),
  callout = mocks.LibStub("LibKa0s-Callout-1.0"),
  arrow = mocks.LibStub("LibKa0s-WaypointArrow-1.0"),
  charts = mocks.LibStub("LibKa0s-Charts-1.0"),
  skin = mocks.LibStub("LibKa0s-Skin-1.0"),
  sim = mocks.LibStub("LibKa0s-Sim-1.0"),
  debuglog = mocks.LibStub("LibKa0s-DebugLog-1.0"),
  slash = mocks.LibStub("LibKa0s-Slash-1.0"),
  options = mocks.LibStub("LibKa0s-Options-1.0"),
  launcher = mocks.LibStub("LibKa0s-Launcher-1.0"),
  export = mocks.LibStub("LibKa0s-Export-1.0"),
  majors = MAJORS,
}

-- The load list above is DERIVED and says so; this one is HAND-TYPED, and the difference is worth
-- a line because the file otherwise reads as though the two lists were held to the same standard.
-- What holds this one honest is `Kit.assertSuiteInventory` (`testkit/framework.lua`), which runs
-- before anything else here because `dir` is given explicitly: a suite file on disk and missing
-- from this list fails the run, and a name here with no file behind it fails it too. That is the
-- gate, not the typing — the failure mode a hand-typed list has is that a new suite is written,
-- never declared, and the run stays green over a file that never executed.
-- The two consumer facts the kit's cap gate cannot infer (`layout-§1`). `hub` is where this repo
-- keeps its engineer context and therefore its over-cap census: the root CLAUDE.md, not
-- `docs/ARCHITECTURE.md`, because a Ka0s-owned library repo has no tier model to host one. There is
-- no `exempt` set: the generated-data carve-out has no instance here, and an empty set is the
-- honest answer rather than a placeholder. It rides on the kit table because a vendored suite is
-- handed the kit and nothing else -- the same reason `test_eol.lua` and `test_prose.lua` take the
-- kit as their chunk argument rather than reading the exposed table by its consumer-chosen name.
Kit.layoutCap = { hub = "CLAUDE.md" }

-- The consumer facts for the kit's shared diagnostics contract (debug-logging-§14). A library has
-- no slash command, so the contract runs against a fixture host built from this repo's own DebugLog
-- and Slash; see tests/fixture_diagnostics.lua.
Kit.diagnostics = dofile("tests/fixture_diagnostics.lua")(_G.LK_TEST)

-- The consumer facts for the kit's skin-switch test (skinning-§1): a fixture host on this repo's
-- real Skin major, for the same reason; see tests/fixture_skin_switch.lua.
Kit.skinSwitch = dofile("tests/fixture_skin_switch.lua")
_G.LK_TEST.skinSwitchFacts = Kit.skinSwitch   -- tests/test_kit_skin_switch.lua reads the live facts

-- The library's tooling (the kit, tools/) runs on a developer's machine and never ships, so the
-- missing-globals gate leaves it out and reads the payload under LibKa0s/.
Kit.clientGlobals = { skip = { "testkit/", "tools/" } }

-- The same tooling stays out of the ForeverDB load gate: the kit's ForeverDB fake defines a LoadAddOn,
-- and nothing under testkit/ or tools/ ships.
Kit.foreverdbLoads = { skip = { "testkit/", "tools/" } }

Kit.run{
  dir = "tests/",
  suites = {
    "test_core", "test_core_follow_color", "test_core_pixel_size", "test_core_pixel_watch", "test_core_icon", "test_core_resize", "test_core_resize_lock", "test_tooltip", "test_tooltip_place", "test_tooltip_sites", "test_tooltip_guard", "test_tooltip_follow", "test_tooltip_block", "test_tooltip_block_paint", "test_tooltip_block_roles", "test_tooltip_block_header", "test_tooltip_block_show", "test_env", "test_compat", "test_compat_containers", "test_role", "test_lifecycle", "test_lifecycle_debug", "test_stepper", "test_stepper_idle", "test_stepper_announce", "test_stepper_index", "test_bus", "test_schema", "test_schema_write", "test_schema_batch", "test_pool", "test_item", "test_foreverdb", "test_foreverdb_lookups", "test_foreverdb_spots", "test_foreverdb_toys", "test_foreverdb_creatures", "test_foreverdb_creatures_step", "test_foreverdb_store", "test_foreverdb_sources", "test_foreverdb_search_topk", "test_foreverdb_npc_rows", "test_foreverdb_load", "test_fdb_large_fixture", "test_recipes", "test_recipes_step", "test_announce_seams", "test_forever_aggregate", "test_verdict", "test_verdict_classdata", "test_verdict_tokens", "test_verdict_kernel", "test_verdict_forever", "test_verdict_offspec", "test_verdict_reads", "test_verdict_collect", "test_verdict_facts", "test_verdict_score", "test_verdict_score_retry", "test_verdict_judge_cache", "test_verdict_gear", "test_verdict_instances", "test_verdict_settings", "test_verdict_golden", "test_glow", "test_toast", "test_toast_stack", "test_toast_coverage", "test_feed", "test_feed_model", "test_feed_style", "test_feed_style_43", "test_feed_glow", "test_feed_alloc", "test_feed_motion", "test_feed_input", "test_feed_close", "test_feed_preview", "test_feed_opacity", "test_secret_first", "test_secret_readers", "test_callout", "test_callout_look", "test_callout_voice", "test_callout_settings", "test_callout_schema", "test_callout_layout", "test_callout_glow", "test_callout_tag", "test_callout_coverage", "test_waypoint_arrow", "test_waypoint_arrow_settings", "test_waypoint_arrow_text", "test_waypoint_arrow_position", "test_waypoint_arrow_menu", "test_waypoint_arrow_sample_strip", "test_waypoint_arrow_provider", "test_waypoint_arrow_opacity", "test_charts", "test_charts_draw", "test_charts_host", "test_charts_heatmap", "test_media", "test_media_fonts", "test_icon_browser_sources", "test_icon_browser", "test_icon_browser_search", "test_icon_browser_lease", "test_skin", "test_skin_override", "test_skin_outline", "test_skin_owner_tokens", "test_skin_escape", "test_skin_remap", "test_skin_repaint_shown", "test_skin_icon_border", "test_skin_stock_default", "test_skin_defs", "test_skin_row_contrast", "test_skin_hud_tokens", "test_skin_hud_members", "test_skin_host_gaps", "test_skin_width_parity", "test_skin_button_contrast", "test_footer_button_hover", "test_skin_primary_disabled", "test_skin_paint", "test_skin_paint_controls", "test_skin_eui", "test_skin_ace", "test_skin_ace_tree", "test_widgets", "test_widgets_menu", "test_widgets_menu_selected", "test_widgets_submenu", "test_widgets_menu_follow", "test_widgets_reorderlist", "test_widgets_draghandle", "test_widgets_draghandle_place", "test_widgets_draghandle_layers", "test_widgets_draghandle_fit", "test_widgets_draghandle_marks", "test_widgets_draghandle_rightclick", "test_widgets_draghandle_anchor", "test_widgets_linechart_math", "test_widgets_linechart", "test_widgets_autocomplete", "test_widgets_searchbox", "test_widgets_searchbox_clear", "test_widgets_searchbox_debounce", "test_widgets_savebox", "test_widgets_savebox_skin", "test_widgets_loading", "test_widgets_virtual_list", "test_widgets_virtual_band", "test_widgets_reorder_pool", "test_widgets_reorder_pool_ext", "test_widgets_teststrip", "test_widgets_teststrip_dock", "test_widgets_marker", "test_widgets_tool_scale", "test_widgets_footer", "test_widgets_bar", "test_skin_follow_bars", "test_skin_follow_callout", "test_skin_follow_shells", "test_header_buttons", "test_header_buttons_state", "test_header_minimize", "test_header_fold_marker", "test_widgets_fade", "test_fade_windows", "test_widgets_framepick", "test_export", "test_export_job", "test_export_window", "test_export_window_step", "test_export_window_pin", "test_export_chat", "test_export_window_chat", "test_export_window_marker", "test_widgets_reorder", "test_widgets_skin", "test_widgets_skin_scope", "test_widgets_pixel_edges", "test_debuglog", "test_debuglog_coreskew", "test_debuglog_copytiming", "test_debuglog_diagnostics", "test_debuglog_gates", "test_debuglog_unchanged", "test_debuglog_descriptor", "test_debuglog_plain", "test_debuglog_report", "test_debuglog_report_step", "test_debuglog_footer", "test_debuglog_fold", "test_debuglog_timing", "test_resize_windows", "test_tool_windows_layering", "test_tool_windows_skin", "test_tool_windows_scope", "test_tool_scale_windows", "test_slash", "test_slash_parse", "test_slash_disabled", "test_slash_refusal", "test_slash_profile", "test_slash_debug", "test_slash_perfheld",
    "test_launcher", "test_launcher_skin", "test_launcher_extras", "test_atenable",
    "test_options", "test_options_render", "test_options_bulk", "test_options_fontpreload", "test_options_widgets",
    "test_options_choicegrid", "test_options_flow", "test_options_flow_seams", "test_options_landing", "test_options_section_parent",
    "test_options_ids", "test_options_idlist", "test_options_idlist_layout",
    "test_options_tabs", "test_options_tabs_muted", "test_options_tabbed", "test_options_tabbed_keep", "test_options_tabbed_switch", "test_options_tabbed_step", "test_options_tabbed_own", "test_options_clients", "test_gate_clients", "test_options_banner_acts",
    "test_options_nav", "test_options_sidetabs", "test_options_drawer", "test_options_keybinds_model", "test_options_keybinds", "test_options_keybinds_sync", "test_options_appearance", "test_options_fade_rows", "test_options_default_line", "test_options_savebox", "test_options_savebox_host", "test_options_appearance_overrides", "test_options_skin_picker", "test_options_skin_picker_shared", "test_options_skin_picker_close", "test_options_skin_picker_default", "test_options_skin_picker_preview", "test_options_skin_picker_faces", "test_options_skin_picker_rows", "test_options_skin_picker_warm", "test_options_skin_verb", "test_options_skin_notice", "test_options_skin_notice_arm",
    "test_options_idsuggest", "test_options_idsuggest_frames", "test_options_idlist_remove", "test_skin_marks", "test_skin_ace_confirm", "test_skin_step_arrows", "test_skin_ace_dropdown", "test_widgets_small_misses", "test_title_shape", "test_shell_band", "test_header_band", "test_header_title_bound", "test_skin_font_role", "test_options_header_layout", "test_options_switched", "test_options_media", "test_options_icon_chooser", "test_options_combat", "test_options_combat_debug", "test_options_refuse_combat", "test_options_pullout_close", "test_options_compose", "test_options_compose_arm", "test_options_compose_master", "test_options_compose_sim", "test_options_compose_tooltips", "test_options_compose_needs", "test_options_reset_tooltip", "test_options_skin", "test_options_tooltip_skin", "test_options_tooltip_fn", "test_options_chrome_skin", "test_icon_rule", "test_options_compose_skin", "test_options_compose_flags", "test_options_compose_follow",
    "test_options_throttle",
    "test_perf_core", "test_perf_run", "test_perf_panel", "test_perf_command", "test_perf_budget", "test_perf_toplevel", "test_perf_isolation", "test_perf_client",
    "test_sim_seam", "test_sim_session", "test_sim_timeline", "test_sim_verbs", "test_sim_autoplay", "test_sim_panel", "test_sim_panel_controls", "test_sim_panel_render", "test_sim_panel_shown", "test_sim_panel_close",
    "test_sim_isolation", "test_sim_stub", "test_sim_host", "test_sim_sample", "test_sim_start_panel", "test_sim_doc_contract",
    "test_loader", "test_parallel", "test_kit_limits", "test_kit_after_suite", "test_kit_asserts", "test_kit_secrets", "test_kit_latch", "test_kit_flush_notes", "test_kit_real_name", "test_kit_bindings", "test_kit_degradation", "test_glyph_guard",
    "test_mock_base", "test_mock_ace", "test_mock_record", "test_mock_events", "test_mock_resize", "test_mock_client", "test_mock_lines", "test_mock_bindings", "test_mock_layers", "test_mock_paint", "test_mock_screen", "test_mock_foreverdb",
    "test_surface_parity",
    "test_versioning", "test_api_page_integrity", "test_kitsync", "test_prose", "test_lintconfig",
    "test_register", "test_kit_inventory", "test_kit_eol", "test_kit_prose", "test_kit_runner", "test_kit_vendor_sync", "test_kit_skin_values", "test_kit_skin_switch", "test_kit_client_globals", "test_kit_toc_paths", "test_kit_perf_budget", "test_kit_foreverdb_loads",
    -- Shipped in the kit, so every consumer inherits the gate instead of re-typing it; the
    -- inventory assertion goes red in any repo that vendors it and leaves it undeclared.
    -- Declared by the PAIR (basename, directory) from kit revision 25: a bare name here wires
    -- this repo's own file of that name, and the kit's copy would load nothing while the suite
    -- list went on asserting the gate was covered. `test_prose` is the one kit gate this repo
    -- does not wire, and the decline is a row in CLAUDE.md's `## Documented deviations` rather
    -- than a silence -- the inventory reads it there and reports it once, as a skip.
    { name = "test_eol", dir = "tests/_kit/" },
    { name = "test_layout_cap", dir = "tests/_kit/" },
    { name = "test_diagnostics_contract", dir = "tests/_kit/" },
    { name = "test_lizard_sighted", dir = "tests/_kit/" },
    -- A library draws no addon's surfaces: `Kit.skinValues` stays unset, so that gate is its one
    -- declared skip here. Its cases run in tests/test_kit_skin_values.lua against fixture trees.
    { name = "test_skin_values", dir = "tests/_kit/" },
    { name = "test_skin_switch", dir = "tests/_kit/" },
    -- The missing-globals gate (kit revision 53): this repo scans its own tracked source, so the live
    -- run is a real one; the allowlist is tests/client_globals_allow.lua.
    { name = "test_client_globals", dir = "tests/_kit/" },
    -- The TOC-comment path gate (kit revision 68, LibKa0s#112): wired so the inventory sees it covered
    -- and its self-test runs; this repo has no root TOC, so its live case is a skip carrying that
    -- reason, and tests/test_kit_toc_paths.lua drives the check over fixtures.
    { name = "test_toc_paths", dir = "tests/_kit/" },
    -- The ForeverDB load gate (kit revision 78, LibKa0s#150): the live run reads this repo's payload, and
    -- LibKa0s/ForeverDB.lua's two loads, the gate itself, are its one row in tests/foreverdb_loads_allow.lua.
    { name = "test_foreverdb_loads", dir = "tests/_kit/" },
  },
}
