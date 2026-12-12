-- tests/test_sim_panel_close.lua — `d.panel.close` passes through to the step panel (Sim minor 7,
-- SimPanel minor 12, SimPanelRender minor 5; LIB-RNG-3 of Ka0sAddonsCommonTasks
-- docs/2026-12-08-COLLECTION_SWEEP/).
--
-- preview-mode: a host whose running session no window strip marks builds its step panel with no
-- close mark, `close = false`, so nothing the player clicks leaves a running session unmarked. The
-- renderer honored `close == false` since it was written, but Sim's `New` refused the field and the
-- renderer put the frame on UISpecialFrames whatever it said, so Escape still closed a pinned panel.
-- Ka0s Range Master reached into the frame's private `closeButton` and edited UISpecialFrames to pin
-- it (its review F-003; KickCD the same). Here the descriptor says it once.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_sim_panel.lua")

local bench = F.bench

local function onSpecial(m, name)
  for _, n in ipairs(m.UISpecialFrames) do if n == name then return true end end
  return false
end

test("sim panel close: SimPanelRender minor 5 or later", function()
  local b = bench()
  assertTrue(b.Sim.MODULES.SimPanelRender >= 5, "the UISpecialFrames skip arrived at SimPanelRender minor 5")
end)

test("sim panel close: close = false draws no close mark and keeps the panel off UISpecialFrames", function()
  -- red under: Sim minor 6's checkPanel refusing panel.close, then SimPanelRender 4's unconditional insert
  local b = bench(nil, false, { close = false })
  F.recording(b.m, function()
    local f = F.shown(b)
    assertNil(f.closeButton, "no close mark")
    assertTrue(f.settingsButton ~= nil, "the settings mark still drawn, in the corner")
    assertTrue(not onSpecial(b.m, "HostSimPanel"), "Escape does not close a pinned panel")
    assertTrue(b.sim:IsPanelShown())
  end)
end)

test("sim panel close: the default (absent, or true) keeps the close mark and the Escape close", function()
  for _, close in ipairs({ "absent", true }) do
    local b = bench(nil, false, close ~= "absent" and { close = close } or nil)
    F.recording(b.m, function()
      local f = F.shown(b)
      assertTrue(f.closeButton ~= nil, tostring(close) .. ": the close mark is drawn")
      assertTrue(onSpecial(b.m, "HostSimPanel"), tostring(close) .. ": Escape closes it")
    end)
  end
end)

test("sim panel close: a pinned panel still hides through HidePanel", function()
  local b = bench(nil, false, { close = false })
  F.recording(b.m, function()
    F.shown(b)
    b.sim:HidePanel()
    assertTrue(not b.sim:IsPanelShown(), "the host's own hide still works")
  end)
end)

test("sim panel close: close must be a boolean or \"session\"", function()
  local _, Sim = F.env()
  local seam = Sim:NewSeam({}, { name = "Bad" })
  local err = T.assertError(function()
    Sim:New({ name = "Bad", seam = seam, slash = "/bad sim", deliver = function() return 0 end,
      isStoodDown = function() return false end, scenarios = { names = {}, defs = {} },
      prepare = function() end, play = function() end, panel = { close = "no" } })
  end)
  assertTrue(tostring(err):find("panel.close", 1, true) ~= nil, "named: " .. tostring(err))
  assertEqual(type(err), "string")
end)

-- ── close = "session" (Sim minor 8, SimPanel minor 13, SimPanelRender minor 6; LG-02 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/, its G-21) ──────────────────────────────
--
-- `close = false` is fixed for the instance, so the idle panel stays pinned too. KickCD pinned its
-- panel only while a session ran by reaching the frame through its unpublished global name, hiding
-- the private closeButton and editing UISpecialFrames itself (its SIM-13). "session" says it in the
-- descriptor: pinned while IsActive(), the close mark and Escape back on the idle panel.

local function specialCount(m, name)
  local n = 0
  for _, v in ipairs(m.UISpecialFrames) do if v == name then n = n + 1 end end
  return n
end

local function closeShown(f) return f.closeButton ~= nil and f.closeButton:IsShown() and true or false end

test("sim panel close: Sim minor 8, SimPanel minor 13 and SimPanelRender minor 6 or later", function()
  local b = bench()
  assertTrue(b.Sim.MODULES.Sim >= 8, "close = \"session\" is accepted from Sim minor 8")
  assertTrue(b.Sim.MODULES.SimPanel >= 13, "SimPanel forwards \"session\" and syncs the pin from minor 13")
  assertTrue(b.Sim.MODULES.SimPanelRender >= 6, "the renderer's SetPinned arrived at SimPanelRender minor 6")
end)

test("sim panel close: close = \"session\" while idle keeps the close mark and the Escape close", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    assertTrue(closeShown(f), "the idle panel's close mark is shown")
    assertEqual(specialCount(b.m, "HostSimPanel"), 1, "on UISpecialFrames once")
  end)
end)

test("sim panel close: close = \"session\" pins at start, settings in the corner", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    local hb = f.headerButtons
    local idleSettings = hb.offsets.settings
    assertTrue(b.sim:Start({ scenario = "three" }), "Start")
    assertTrue(not closeShown(f), "no close mark while a session runs")
    assertEqual(specialCount(b.m, "HostSimPanel"), 0, "Escape does not close a running session's panel")
    assertNil(hb.offsets.close, "the hidden close mark takes no slot")
    assertTrue(hb.offsets.settings > idleSettings, "settings moves into the corner")
    assertTrue(b.sim:IsPanelShown())
  end)
end)

test("sim panel close: close = \"session\" unpins at stop, never duplicated on UISpecialFrames", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    local idleSettings = f.headerButtons.offsets.settings
    b.sim:Start({ scenario = "three" })
    b.sim:Stop()
    assertTrue(closeShown(f), "the close mark is back on the idle panel")
    assertEqual(specialCount(b.m, "HostSimPanel"), 1, "back on UISpecialFrames, once")
    assertEqual(f.headerButtons.offsets.settings, idleSettings, "settings back beside the close mark")
    assertTrue(f.headerButtons.offsets.close ~= nil, "the close mark has its slot again")
  end)
end)

--- Show and Hide as the client has them: a frame's visibility is its own, and `__shown` (the
--- HeaderButtons strip's slot flag) is left alone. The kit's mock keeps visibility in `__shown`, so
--- there the close mark's `Show()` at the unpin quietly gave it back its slot.
local function clientVisibility(btn)
  btn.__vis = btn:IsShown()
  function btn:Show() self.__vis = true; return self end
  function btn:Hide() self.__vis = false; return self end
  function btn:SetShown(v) self.__vis = not not v; return self end
  function btn:IsShown() return self.__vis end
end

test("sim panel close: close = \"session\" unpin gives the close mark its slot back (client Show)", function()
  -- red under SimPanelRender minor 6: `close.__shown = (not active) and nil or false` is always
  -- false, so after the first stop the strip laid settings in the corner, over the shown close mark
  -- (the owner's KickCD screenshot, 2026-12-12).
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    clientVisibility(f.closeButton)
    local idleSettings = f.headerButtons.offsets.settings
    b.sim:Start({ scenario = "three" })
    b.sim:Stop()
    assertTrue(closeShown(f), "the close mark is shown on the idle panel")
    assertTrue(f.closeButton:GetShownState(), "the strip counts the shown close mark")
    assertTrue(f.headerButtons.offsets.close ~= nil, "the close mark has its slot again")
    assertEqual(f.headerButtons.offsets.settings, idleSettings, "settings back beside the close mark")
  end)
end)

test("sim panel close: close = \"session\" pins again for a second session", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    b.sim:Start({ scenario = "three" })
    b.sim:Stop()
    b.sim:Start({ scenario = "three" })
    assertTrue(not closeShown(f), "pinned again")
    assertEqual(specialCount(b.m, "HostSimPanel"), 0, "off UISpecialFrames again")
    b.sim:Stop()
    assertEqual(specialCount(b.m, "HostSimPanel"), 1, "and back once")
  end)
end)

test("sim panel close: close = \"session\" panel first built by the start is built pinned", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    assertTrue(b.sim:Start({ scenario = "three" }), "the start builds and shows the panel")
    local f = b.m.__named["HostSimPanel"]
    assertTrue(f ~= nil and b.sim:IsPanelShown(), "built and shown by the start")
    assertTrue(not closeShown(f), "no close mark on a panel born into a session")
    assertEqual(specialCount(b.m, "HostSimPanel"), 0, "never on UISpecialFrames while it runs")
    b.sim:Stop()
    assertTrue(closeShown(f), "closable once idle")
    assertEqual(specialCount(b.m, "HostSimPanel"), 1)
  end)
end)

test("sim panel close: a stood-down stop under close = \"session\" hides the panel and unpins it", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    local f = F.shown(b)
    b.sim:Start({ scenario = "three" })
    b.stoodDown = true
    b.sim:Stop("standDown")
    assertTrue(not b.sim:IsPanelShown(), "the stand-down stop still hides it")
    assertTrue(closeShown(f), "unpinned for the next show")
    assertEqual(specialCount(b.m, "HostSimPanel"), 1)
  end)
end)

test("sim panel close: HidePanel still hides a pinned \"session\" panel", function()
  local b = bench(nil, false, { close = "session" })
  F.recording(b.m, function()
    F.shown(b)
    b.sim:Start({ scenario = "three" })
    b.sim:HidePanel()
    assertTrue(not b.sim:IsPanelShown(), "the host's own hide still works mid-session")
  end)
end)

test("sim panel close: close = false and true are unchanged by a session", function()
  for _, close in ipairs({ false, true }) do
    local b = bench(nil, false, { close = close })
    F.recording(b.m, function()
      local f = F.shown(b)
      b.sim:Start({ scenario = "three" })
      assertEqual(closeShown(f), close, tostring(close) .. ": the close mark as built, mid-session")
      assertEqual(specialCount(b.m, "HostSimPanel"), close and 1 or 0, tostring(close) .. ": Escape as built")
      b.sim:Stop()
      assertEqual(closeShown(f), close, tostring(close) .. ": the close mark as built, idle")
      assertEqual(specialCount(b.m, "HostSimPanel"), close and 1 or 0, tostring(close) .. ": Escape as built, idle")
    end)
  end
end)

test("sim panel close: any string other than \"session\" raises at New, naming panel.close", function()
  local _, Sim = F.env()
  local seam = Sim:NewSeam({}, { name = "Bad" })
  local err = T.assertError(function()
    Sim:New({ name = "Bad", seam = seam, slash = "/bad sim", deliver = function() return 0 end,
      isStoodDown = function() return false end, scenarios = { names = {}, defs = {} },
      prepare = function() end, play = function() end, panel = { close = "Session" } })
  end)
  assertTrue(tostring(err):find("panel.close", 1, true) ~= nil, "named: " .. tostring(err))
  assertTrue(tostring(err):find('"session"', 1, true) ~= nil, "says what it accepts: " .. tostring(err))
end)
