-- tests/test_fade_windows.lua — every window and display the library builds fades through the fader
-- (LK-FADE of Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, LibKa0s#98: "every
-- library-built window and HUD fades with the defaults").
--
-- Each case runs the fade LIVE (the kit's mock runs it instant) and asserts the two halves the issue
-- names: a show starts a fade-in, a hide leaves the window on screen, logically hidden, until the
-- fade-out ends and the real Hide runs. Covered: the debug console (DebugLog 25), the copy window
-- (WidgetsCopyWindow 9), the export modal (ExportWindow 2), the perf panel (PerfPanel 15), the sim
-- step panel (SimPanelRender 8) and the waypoint arrow (WaypointArrow 5), fading both ways; the icon
-- browser (IconBrowser 5) and the skin picker (OptionsSkinPicker 14), fading in only, their close a
-- teardown that stays immediate. Toast and Callout keep their own animations and are not routed.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local W, mocks, Loader = T.widgets, T.mocks, T.loader

--- Run `fn` with the shared client's fades live, restoring the kit's mode after, pass or fail.
local function live(fn)
  W.FadeMode("live")
  local ok, err = pcall(fn)
  W.FadeFinish()
  W.FadeMode(nil)
  if not ok then error(err, 0) end
end

--- The two halves on `f`: hidden by `hide`, it stays on screen fading out until the step ends it.
local function assertFadesOut(f, hide, isShown, label)
  hide()
  assertTrue(f:IsShown(), label .. ": still on screen while it fades out")
  assertEqual(W.FadeIsFading(f), "out", label)
  if isShown then assertFalse(isShown(), label .. ": logically hidden") end
  W.FadeStep(1)
  assertFalse(f:IsShown(), label .. ": the real Hide after the fade")
end

test("fade windows: the debug console fades in on Show and out on Hide, and IsShown is logical", function()
  -- red under: DebugLog minor 24, whose Show and Hide call the frame's own
  live(function()
    local D = T.debuglog:New({ name = "FadeConsole", title = "Fade", font = "Interface\\Fonts\\FRIZQT__.TTF",
      addonName = "FadeConsoleHost", isEnabled = function() return false end, setEnabled = function() end,
      print = function() end })
    D:Show()
    local f = D._frameForTest
    assertEqual(W.FadeIsFading(f), "in")
    W.FadeStep(1)
    assertFadesOut(f, function() D:Hide() end, function() return D:IsShown() end, "console")
    D:Toggle()                     -- shows: fading in
    D:Toggle()                     -- a press during the fade-in reverses it (C5)
    assertEqual(W.FadeIsFading(f), "out")
    D:Toggle()
    assertEqual(W.FadeIsFading(f), "in", "a toggle during a fade-out reverses it")
  end)
end)

test("fade windows: the copy window fades in on Show and out on its handle's Hide", function()
  -- red under: WidgetsCopyWindow minor 8
  live(function()
    local win = W.CopyWindow({ addonName = "FadeCopyHost", name = "FadeCopyWindow", title = "Copy" })
    local f = win:Show("text")
    assertEqual(W.FadeIsFading(f), "in")
    W.FadeStep(1)
    assertFadesOut(f, function() win:Hide() end, nil, "copy window")
  end)
end)

test("fade windows: the export modal fades in on Open and out on Hide", function()
  -- red under: ExportWindow minor 1
  live(function()
    local win = T.export.Window({ addonName = "FadeExportHost" })
    local rows = { columns = { { key = "name", label = "Name" } }, rows = { { name = "Silk" } } }
    assertTrue(win:Open({ title = "Export", default = "all",
      datasets = { { key = "all", label = "All", get = function() return rows end } } }))
    local f = win:GetFrame()
    assertEqual(W.FadeIsFading(f), "in")
    W.FadeStep(1)
    assertFadesOut(f, function() win:Hide() end, nil, "export modal")
  end)
end)

test("fade windows: the perf panel fades in and out, and IsPanelShown is logical", function()
  -- red under: PerfPanel minor 14
  live(function()
    local p = dofile("tests/fixture.lua").new({ addonName = "FadePerfHost" })
    p.ShowPanel()
    local f = p._panelFrameForTest or p.PanelFrame and p.PanelFrame()
    if not f then
      for fd in pairs(W.__fading) do f = fd.frame end
    end
    assertTrue(f ~= nil, "the panel frame")
    assertEqual(W.FadeIsFading(f), "in")
    W.FadeStep(1)
    assertFadesOut(f, function() p.HidePanel() end, function() return p.IsPanelShown() end, "perf panel")
  end)
end)

test("fade windows: the sim step panel fades in and out through its handle", function()
  -- red under: SimPanelRender minor 7
  local F = dofile("tests/fixture_sim_panel.lua")
  local b = F.bench()
  Loader.load("LibKa0s/WidgetsFade.lua", nil, b.m)
  local SW = b.m.LibStub("LibKa0s-Widgets-1.0")
  SW.FadeMode("live")
  local panel = b.Sim.__StepPanel({ name = "FadeStepPanel", addonName = "FadeSimHost", title = "Sim",
    rows = function() return {} end, onClick = function() end })
  panel.Show()
  local f = panel.Frame()
  assertEqual(SW.FadeIsFading(f), "in")
  SW.FadeStep(1)
  panel.Hide()
  assertTrue(f:IsShown(), "still on screen")
  assertFalse(panel.IsShown(), "logically hidden")
  SW.FadeStep(1)
  assertFalse(f:IsShown())
end)

test("fade windows: the waypoint arrow, a HUD display, fades in when it comes up and out when taken down", function()
  -- red under: WaypointArrow minor 4
  local AF = dofile("tests/fixture_waypoint_arrow.lua")
  local a, m = AF.newArrow()
  Loader.load("LibKa0s/Widgets.lua", nil, m)
  Loader.load("LibKa0s/WidgetsFade.lua", nil, m)
  m.LIBKA0S_FADE_MODE = "live"
  local AW = m.LibStub("LibKa0s-Widgets-1.0")
  m.__player = { 7, 0, 0 }
  m.__facing = 0
  assertTrue(a:SetTarget({ instance = 7, wx = 0, wy = 50, label = "West" }))
  local f = a:Frame()
  assertEqual(AW.FadeIsFading(f), "in")
  AW.FadeStep(1)
  a:Clear()
  assertTrue(f:IsShown(), "still on screen")
  assertFalse(a:IsShown(), "logically hidden")
  AW.FadeStep(1)
  assertFalse(f:IsShown())
end)

test("fade windows: the icon browser fades in on Open and its close stays immediate", function()
  -- red under: IconBrowser minor 4
  local IBF = dofile("tests/fixture_icon_browser.lua")
  local m, IB, helpers = IBF.env()
  Loader.load("LibKa0s/WidgetsFade.lua", nil, m)
  m.LIBKA0S_FADE_MODE = "live"
  local BW = m.LibStub("LibKa0s-Widgets-1.0")
  local B = IBF.browserOf(m, IB, helpers)
  IBF.openOn(B, nil)
  assertEqual(BW.FadeIsFading(B.frame), "in")
  B:Cancel()
  assertFalse(B.frame:IsShown(), "a close is a teardown: hidden at once")
end)

test("fade windows: the skin picker fades in when it opens", function()
  -- red under: OptionsSkinPicker minor 13
  local SPF = dofile("tests/fixture_skin_picker.lua")
  local m, Skin, lib = SPF.env()
  Loader.load("LibKa0s/WidgetsFade.lua", nil, m)
  m.LIBKA0S_FADE_MODE = "live"
  local PW = m.LibStub("LibKa0s-Widgets-1.0")
  local store = SPF.register(Skin, SPF.OWNER)
  local O = SPF.instance(lib, SPF.OWNER)
  local f = O.SkinPicker(SPF.specFor(store))
  assertTrue(f ~= nil and f:IsShown())
  assertEqual(PW.FadeIsFading(f), "in")
end)

test("fade windows: with the kit's instant mode a routed hide is done in the call", function()
  assertEqual(W.FadeMode(), "instant")
  local win = W.CopyWindow({ addonName = "FadeInstantHost", name = "FadeInstantCopy", title = "Copy" })
  local f = win:Show("x")
  win:Hide()
  assertFalse(f:IsShown())
  assertEqual(mocks.LIBKA0S_FADE_MODE, "instant")
end)
