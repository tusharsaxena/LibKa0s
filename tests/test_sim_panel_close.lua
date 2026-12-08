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

test("sim panel close: close must be a boolean", function()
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
