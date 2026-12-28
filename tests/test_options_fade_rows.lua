-- tests/test_options_fade_rows.lua — the Window tab's fade rows (OptionsAppearance minor 9, LK-FADE of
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

test("fade rows: WINDOW_STRINGS carries the tab's words, and OptionsAppearance is at minor 10", function()
  assertEqual(O.WINDOW_STRINGS.TAB, "Window")
  assertEqual(O.WINDOW_STRINGS.FADE_IN, "Fade-in duration (s)")
  assertEqual(O.MODULES.OptionsAppearance, 10)
end)
