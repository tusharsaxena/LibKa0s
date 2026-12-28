-- tests/test_waypoint_arrow_opacity.lua — LibKa0s-WaypointArrow-1.0 minor 6 and WaypointArrowSettings
-- minor 4: the arrow's opacity, settings coverage SC-1 of docs/settings-coverage/2026-12-24/, which the
-- owner ruled in on 2026-12-24 (item PIL-BLD-LK of Ka0sAddonsCommonTasks docs/2026-12-24-SETTINGS_RELEASE/).
--
-- `alpha` (0.1 to 1, default 1) is the arrow's and its text's opacity. The arrow shows and hides through
-- LibKa0s-Widgets-1.0's fader, whose fade-in ends at the fader's resting alpha, so a plain SetAlpha
-- would be overwritten by the next show: the arrow hands its opacity to the fader's display-opacity
-- hook instead (`W.Fader(frame, { alpha = fn })` and `SetRestingAlpha`). Without a Widgets major it
-- sets the frame's alpha directly. The bench is tests/fixture_waypoint_arrow.lua; the fader cases load
-- the Widgets shell and WidgetsFade.lua beside it.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil

local Loader = (_G.LK_TEST and _G.LK_TEST.loader) or dofile("tests/_kit/loader.lua")
local F = dofile("tests/fixture_waypoint_arrow.lua")

local function near(a, b, msg)
  assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (msg or "") .. ": got " .. tostring(a) .. ", want " .. b)
end

--- An arrow with the Widgets shell and its fader loaded: the arrow, the mocks, the major and W.
local function fadedArrow()
  local arrow, m, Arrow = F.newArrow()
  Loader.load("LibKa0s/Widgets.lua", nil, m)
  Loader.load("LibKa0s/WidgetsFade.lua", nil, m)
  return arrow, m, Arrow, m.LibStub("LibKa0s-Widgets-1.0")
end

local function byKey(rows)
  local out = {}
  for _, r in ipairs(rows) do out[r.key] = r end
  return out
end

-- ── the version and the setting ──────────────────────────────────────────────────────────────

test("arrow opacity: WaypointArrow is at minor 6 and WaypointArrowSettings at minor 5", function()
  local _, _, Arrow = F.newArrow()
  assertEqual(Arrow.MINOR, 6)
  assertEqual(Arrow.MODULES.WaypointArrow, 6)
  assertEqual(Arrow.MODULES.WaypointArrowSettings, 5)
end)

test("arrow opacity: alpha defaults to 1, today's draw, and is the setting after scale", function()
  local arrow, _, Arrow = F.newArrow()
  -- red under: minor 5 (no such setting)
  assertEqual(Arrow.DEFAULTS.alpha, 1)
  assertEqual(arrow:Get("alpha"), 1)
  local at
  for i, key in ipairs(Arrow.SETTINGS) do if key == "alpha" then at = i end end
  assertTrue(at ~= nil and Arrow.SETTINGS[at - 1] == "scale", "alpha follows scale in SETTINGS")
  assertEqual(Arrow.ALPHA_MIN, 0.1)
  assertEqual(Arrow.ALPHA_MAX, 1)
end)

test("arrow opacity: an opacity under 10% or over 100% reads as the default", function()
  local arrow = F.newArrow()
  arrow:Configure({ alpha = 0.05 })
  assertEqual(arrow:Get("alpha"), 1)
  arrow:Configure({ alpha = 1.5 })
  assertEqual(arrow:Get("alpha"), 1)
  arrow:Configure({ alpha = 0.1 })
  assertEqual(arrow:Get("alpha"), 0.1, "10% is the floor, inside the range")
end)

-- ── without a Widgets major ──────────────────────────────────────────────────────────────────

test("arrow opacity: with no stored value the shown arrow is fully opaque", function()
  local arrow = F.newArrow()
  assertTrue(arrow:ShowSample())
  assertEqual(arrow:Frame():GetAlpha(), 1)
end)

test("arrow opacity: with no Widgets major a stored opacity sets the frame's alpha, live", function()
  local arrow = F.newArrow()
  assertTrue(arrow:ShowSample())
  arrow:Configure({ alpha = 0.5 })
  -- red under: Apply leaving the frame's alpha alone
  near(arrow:Frame():GetAlpha(), 0.5, "the shown arrow takes it at once")
end)

-- ── through the fader ────────────────────────────────────────────────────────────────────────

test("arrow opacity: through the fader a stored opacity is the resting alpha a fade-in ends at", function()
  local arrow, _, _, W = fadedArrow()
  arrow:Configure({ alpha = 0.4 })
  assertTrue(arrow:ShowSample())
  W.FadeFinish()
  local f = arrow:Frame()
  near(W.FaderOf(f):RestingAlpha(), 0.4, "the fader's resting alpha")
  near(f:GetAlpha(), 0.4, "the fade-in ended at it, not at 1")
end)

test("arrow opacity: a live change through the fader reaches the shown arrow and the next fade-in", function()
  local arrow, _, _, W = fadedArrow()
  assertTrue(arrow:ShowSample())
  W.FadeFinish()
  local f = arrow:Frame()
  assertEqual(f:GetAlpha(), 1, "today's draw")
  arrow:Configure({ alpha = 0.5 })
  near(f:GetAlpha(), 0.5, "a shown arrow takes it at once")
  arrow:HideSample()
  W.FadeFinish()
  assertTrue(arrow:ShowSample())
  W.FadeFinish()
  -- red under: a plain SetAlpha in Apply, which the fader's next fade-in ends at 1
  near(f:GetAlpha(), 0.5, "the next fade-in ends at the opacity")
end)

-- ── the row ──────────────────────────────────────────────────────────────────────────────────

test("arrow opacity: the Arrow opacity row follows Arrow scale, a percent 10 to 100 defaulting to 100", function()
  local arrow, _, Arrow = F.newArrow()
  local rows = Arrow.SettingsRows({ arrow = arrow, page = "P", group = "Waypoints", subgroup = "Arrow",
    paths = { scale = "w.scale", alpha = "w.alpha", style = "w.style" } })
  local keys = {}
  for i, r in ipairs(rows) do keys[i] = r.key end
  assertEqual(table.concat(keys, ","), "style,scale,alpha")
  local r = byKey(rows).alpha
  assertEqual(r.path, "w.alpha")
  assertEqual(r.type, "number")
  assertEqual(r.min .. "," .. r.max .. "," .. r.step, "0.1,1,0.05")
  assertTrue(r.isPercent, "a percent readout")
  assertEqual(r.default, 1)
  assertEqual(r.label, "Arrow opacity")
  -- From WaypointArrowSettings minor 5 the sentence is the Options major's, read at the hover.
  local shown = T.options.__withDefault(r, r.desc)
  assertEqual(shown, "Opacity of the arrow and its distance. Default: 100%.", "the tooltip ends with its default")
  assertEqual(r.subgroup, "Arrow", "the look rows' own subgroup")
  r.onChange(0.6)
  assertEqual(arrow:Get("alpha"), 0.6, "the row's change configures the arrow")
end)

test("arrow opacity: a host with no alpha path draws no opacity row", function()
  local _, _, Arrow = F.newArrow()
  local rows = Arrow.SettingsRows({ paths = { scale = "w.scale" } })
  assertNil(byKey(rows).alpha)
end)

-- ── the sample strip keeps full opacity (PBR-LK-3) ───────────────────────────────────────────

test("arrow opacity: at 10% the sample strip ignores the arrow's alpha", function()
  local strips = {}
  local arrow = F.newArrow({ sampleStrip = true }, function(mm)
    local W = mm.LibStub:NewLibrary("LibKa0s-Widgets-1.0", 1)
    function W.TestStrip(parent)
      local s = mm.CreateFrame("Frame", nil, parent)
      s.SetIgnoreParentAlpha = function(self, b) self.__ignoreParentAlpha = b and true or false end
      s:Hide()
      strips[#strips + 1] = s
      return s
    end
  end)
  arrow:Configure({ alpha = 0.1 })
  assertTrue(arrow:ShowSample())
  near(arrow:Frame():GetAlpha(), 0.1, "the arrow itself is at 10%")
  local s = arrow:SampleStrip()
  assertTrue(s ~= nil and s == strips[1], "the sample strip is built")
  -- red under: WaypointArrow minor 6 as first written (the strip inherits the arrow's opacity, so
  -- the line that marks the sample is close to unreadable; preview-mode)
  assertEqual(rawget(s, "__ignoreParentAlpha"), true, "the strip draws at full opacity")
  assertTrue(s:IsShown(), "and still shows with the sample")
  arrow:HideSample()
  assertTrue(not s:IsShown(), "and hides with it")
end)
