-- tests/test_options_fade_rows.lua — the Window tab's fade rows (OptionsWindowTab, LK-FADE of
-- Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, LibKa0s#98, calls C1 and C2).
--
-- Every addon's General page gains a Window tab with three rows: "Fade windows and displays",
-- "Fade-in duration (s)" and "Fade-out duration (s)", on, 0.2 and 0.2, the sliders 0 to 1 s in 0.05 s
-- steps. `Options.FadeRows(spec)` hands a host those rows on its own paths, the way the skin picker's
-- rows are the library's words on the host's paths; `Options.FadeDefaults()` the defaults its
-- `defaults/` table takes. The library reads the stored values back through Widgets' RegisterFade.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")

local O = T.options

test("fade rows: three rows on the host's base path, on the General page's Window tab", function()
  -- red under: OptionsAppearance minor 8, which has no FadeRows
  local rows = O.FadeRows({ base = "window" })
  assertEqual(#rows, 3)
  assertEqual(rows[1].path, "window.fade")
  assertEqual(rows[2].path, "window.fadeIn")
  assertEqual(rows[3].path, "window.fadeOut")
  for _, r in ipairs(rows) do
    assertEqual(r.page, "general")
    assertEqual(r.group, "Window")
  end
end)

test("fade rows: the owner's words, defaults and slider range (C1, C2)", function()
  local rows = O.FadeRows({ base = "ui.window" })
  local fade, fin, fout = rows[1], rows[2], rows[3]
  assertEqual(fade.type, "bool")
  assertEqual(fade.default, true)
  assertEqual(fade.label, "Fade windows and displays")
  assertTrue(type(fade.desc) == "string" and fade.desc ~= "")
  assertEqual(fin.type, "number")
  assertEqual(fin.label, "Fade-in duration (s)")
  assertEqual(fout.label, "Fade-out duration (s)")
  for _, r in ipairs({ fin, fout }) do
    assertEqual(r.default, 0.2)
    assertEqual(r.min, 0)
    assertEqual(r.max, 1)
    assertEqual(r.step, 0.05)
    assertTrue(type(r.desc) == "string" and r.desc:find("0 ", 1, true) ~= nil, "the tip says 0 is no fade")
  end
  local d = O.FadeDefaults()
  assertEqual(d.fade, true)
  assertEqual(d.fadeIn, 0.2)
  assertEqual(d.fadeOut, 0.2)
  assertTrue(O.FadeDefaults() ~= d, "a fresh table each call")
end)

test("fade rows: page, group, subgroup, strings and onChange come from the spec", function()
  local seen = {}
  local rows = O.FadeRows({ base = "w", page = "main", group = "Layout", subgroup = "Fade",
    strings = { FADE = "Fondu" }, onChange = function(key, v) seen[#seen + 1] = key .. "=" .. tostring(v) end })
  assertEqual(rows[1].page, "main")
  assertEqual(rows[2].group, "Layout")
  assertEqual(rows[3].subgroup, "Fade")
  assertEqual(rows[1].label, "Fondu")
  assertEqual(rows[2].label, "Fade-in duration (s)", "an override names only its key")
  rows[1].onChange(false)
  rows[3].onChange(0.5)
  assertEqual(table.concat(seen, ","), "fade=false,fadeOut=0.5")
  assertNil(O.FadeRows({ base = "w" })[1].onChange, "no onChange, none on the row")
end)

test("fade rows: with an owner the sliders are disabled while that owner's fade is off", function()
  local W = T.widgets
  local store = { fade = true, fadeIn = 0.2, fadeOut = 0.2 }
  W.RegisterFade("FadeRowsHost", function() return store end)
  local rows = O.FadeRows({ base = "window", owner = "FadeRowsHost" })
  assertNil(rows[1].disabledIf, "the switch itself is never disabled")
  assertFalse(rows[2].disabledIf(rows[2]))
  store.fade = false
  assertTrue(rows[2].disabledIf(rows[2]))
  assertTrue(rows[3].disabledIf(rows[3]))
  W.RegisterFade("FadeRowsHost", nil)
  assertNil(O.FadeRows({ base = "window" })[2].disabledIf, "no owner, no predicate")
end)

test("fade rows: no base, no rows; an instance's FadeRows defaults the owner to its addonName", function()
  assertEqual(#O.FadeRows({}), 0)
  assertEqual(#O.FadeRows(nil), 0)
  local inst = Fixture.new({ addonName = "FadeInst" })
  local rows = inst.FadeRows({ base = "window" })
  assertEqual(#rows, 3)
  assertTrue(type(rows[2].disabledIf) == "function", "the instance's addonName is the owner")
end)

test("fade rows: toolScale adds the Tool window scale row, and only when asked (LibKa0s#167)", function()
  assertEqual(#O.FadeRows({ base = "window" }), 3)
  local rows = O.FadeRows({ base = "window", owner = "FadeRowsHost", toolScale = true })
  assertEqual(#rows, 4)
  local r = rows[4]
  assertEqual(r.path, "window.toolScale")
  assertEqual(r.key, "toolScale")
  assertEqual(r.page, "general")
  assertEqual(r.group, "Window")
  assertEqual(r.type, "number")
  assertEqual(r.label, "Tool window scale")
  assertEqual(r.default, 1)
  assertEqual(r.min, 0.5)
  assertEqual(r.max, 2)
  assertEqual(r.step, 0.05)
  assertNil(r.disabledIf, "the fade switch has no say in it")
  assertEqual(O.__withDefault(r, r.desc), O.WINDOW_STRINGS.TOOL_SCALE_TIP .. " Default: 1.")
  assertEqual(O.FadeRows({ base = "w", toolScale = true, strings = { TOOL_SCALE = "Skala" } })[4].label, "Skala")
end)

test("fade rows: the row's range is the Widgets major's", function()
  local r, range = O.FadeRows({ base = "w", toolScale = true })[4], T.widgets.TOOL_SCALE
  assertEqual(r.min, range.MIN)
  assertEqual(r.max, range.MAX)
  assertEqual(r.step, range.STEP)
  assertEqual(r.default, range.DEFAULT)
end)

-- The scale row's tooltip for `toolScale`, with the host's own words `strings`.
local function scaleTip(toolScale, strings)
  local rows = O.FadeRows({ base = "w", toolScale = toolScale, strings = strings })
  assertEqual(#rows, 4)
  assertEqual(rows[4].defaultAfter, rows[4].desc, "the default sentence follows it")
  return rows[4].desc
end

local GENERIC = "Scales the tool windows this addon opens, such as its debug console."

test("fade rows: toolScale = true names no window a host may not have (LibKa0s#179)", function()
  -- red under: OptionsWindowTab 1, which named seven windows and Master scale to every host
  assertEqual(scaleTip(true), GENERIC)
end)

test("fade rows: the scale tooltip names the host's windows only, in the library's order", function()
  assertEqual(scaleTip({ windows = { "debugConsole" } }), "Scales this addon's debug console window.")
  assertEqual(scaleTip({ windows = { "copy", "debugConsole" } }), "Scales this addon's debug console and copy windows.")
  assertEqual(scaleTip({ windows = { "skinPicker", "simulator", "debugConsole", "copy", "copy" } }),
    "Scales this addon's debug console, copy, simulator and skin picker windows.")
  assertEqual(scaleTip({ windows = { "debugConsole", "copy", "export", "simulator", "performance", "icon", "skinPicker" },
    masterScale = true }), "Scales this addon's debug console, copy, export, simulator, performance, icon and " ..
    "skin picker windows. Separate from Master scale.")
end)

test("fade rows: Master scale is named only for a host that says it has one", function()
  assertEqual(scaleTip({ masterScale = true }), GENERIC .. " Separate from Master scale.")
  assertEqual(scaleTip({ masterScale = false }), GENERIC)
  assertEqual(scaleTip({ windows = { "copy" }, masterScale = 1 }), "Scales this addon's copy window.", "true, and nothing else")
end)

test("fade rows: a window key the library does not know is ignored, and the host's tables are only read", function()
  local windows = { "nope", 7, "export", false }
  local spec = { windows = windows }
  assertEqual(scaleTip(spec), "Scales this addon's export window.")
  assertEqual(scaleTip(spec), "Scales this addon's export window.")
  assertEqual(#windows, 4)
  assertEqual(scaleTip({ windows = { "nope" } }), GENERIC)
  assertEqual(scaleTip({ windows = "copy" }), GENERIC)
  assertEqual(scaleTip({}), GENERIC)
end)

test("fade rows: a host translates each word of the scale tooltip, and its own whole sentence wins", function()
  local de = { TOOL_SCALE_NAMED = "Skaliert %s dieses Addons (100%).", TOOL_SCALE_ONE = "Nur %s.",
    TOOL_SCALE_AND = " und ", TOOL_SCALE_COMMA = "; ", TOOL_SCALE_MASTER = "Nicht der Master.",
    TOOL_WINDOW_COPY = "Kopie%1", TOOL_WINDOW_EXPORT = "Export", TOOL_WINDOW_ICON = "Icon" }
  assertEqual(scaleTip({ windows = { "copy", "export", "icon" }, masterScale = true }, de),
    "Skaliert Kopie%1; Export und Icon dieses Addons (100%). Nicht der Master.")
  assertEqual(scaleTip({ windows = { "copy" } }, de), "Nur Kopie%1.")
  -- red under: a composed sentence that overrode the one a host already passes
  assertEqual(scaleTip({ windows = { "copy" }, masterScale = true }, { TOOL_SCALE_TIP = "Mine." }), "Mine.")
  assertEqual(scaleTip(true, { TOOL_SCALE_TIP = "Mine." }), "Mine.")
end)

test("fade rows: FadeDefaults carries toolScale only when asked", function()
  local n = 0
  for _ in pairs(O.FadeDefaults()) do n = n + 1 end
  assertEqual(n, 3)
  local d = O.FadeDefaults({ toolScale = true })
  assertEqual(d.toolScale, 1)
  assertEqual(O.FadeDefaults({ toolScale = { windows = { "copy" } } }).toolScale, 1)
  assertEqual(d.fade, true)
  assertEqual(d.fadeIn, 0.2)
end)

test("fade rows: writing the tool scale resizes an open window, then tells the host", function()
  -- red under: the host's onChange first, which would read the window at its old scale
  local W = T.widgets
  local store = { toolScale = 1 }
  W.RegisterFade("ToolScaleRowHost", store)
  local D = T.debuglog:New{ name = "ToolScaleRowHost", addonName = "ToolScaleRowHost", title = "Row Host",
    font = "Interface\\Fonts\\FRIZQT__.TTF", isEnabled = function() return false end,
    setEnabled = function() end, print = function() end }
  D:Show()
  local f, seen = D._frameForTest, {}
  rawset(f, "SetScale", function(_, s) seen[#seen + 1] = "scale=" .. s end)
  local inst = Fixture.new({ addonName = "ToolScaleRowHost" })
  local row = inst.FadeRows({ base = "window", toolScale = true,
    onChange = function(key, v) seen[#seen + 1] = key .. "=" .. v end })[4]
  store.toolScale = 1.5   -- the write, then the row's onChange
  row.onChange(1.5)
  assertEqual(table.concat(seen, ","), "scale=1.5,toolScale=1.5")
  local quiet = inst.FadeRows({ base = "window", toolScale = true })[4]
  store.toolScale = 2
  quiet.onChange(2)
  assertEqual(seen[3], "scale=2", "with no onChange of the host's own too")
  D:Hide()
end)

test("fade rows: WINDOW_STRINGS carries the tab's words, and OptionsAppearance is at minor 10", function()
  assertEqual(O.WINDOW_STRINGS.TAB, "Window")
  assertEqual(O.WINDOW_STRINGS.FADE_IN, "Fade-in duration (s)")
  assertEqual(O.MODULES.OptionsAppearance, 10)
  assertEqual(O.WINDOW_STRINGS.TOOL_SCALE, "Tool window scale")
  assertEqual(O.MODULES.OptionsWindowTab, 2, "the tab's rows have a file of their own")
end)
