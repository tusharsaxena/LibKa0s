-- tests/test_sim_panel_shown.lua — the step panel's show/hide notification (Sim minor 7, SimPanel
-- minor 12; LIB-ABT-13 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP/).
--
-- `d.panel.onShown(shown)` is called once each time the step window goes from hidden to shown or
-- from shown to hidden, whatever moved it: ShowPanel (bare verb, start, the box, the launcher),
-- HidePanel, the close mark and Escape (both hide the frame directly, never through HidePanel). The
-- session's listeners do not fire for a window-only show, so AbsorbTracker overwrote the instance's
-- ShowPanel and hooked the frame by its unpublished global name to learn it (its audit AT-98,
-- review F-011). The callback is the documented hook in place of both. The kit's Show and Hide fire
-- no script, so a case that stands for the client's Escape fires the frame's OnHide itself.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local F = dofile("tests/fixture_sim_panel.lua")

local bench = F.bench

--- A bench whose panel records every onShown call as "show" / "hide".
local function watched(over)
  local calls = {}
  local b = bench(over, false, {
    onShown = function(shown) calls[#calls + 1] = shown and "show" or "hide" end,
  })
  b.calls = calls
  return b
end

test("sim panel shown: Sim minor 7 and SimPanel minor 12 or later", function()
  local b = bench()
  assertTrue(b.Sim.MODULES.Sim >= 7, "panel.onShown arrived at Sim minor 7")
  assertTrue(b.Sim.MODULES.SimPanel >= 12, "and its hook at SimPanel minor 12")
end)

test("sim panel shown: ShowPanel and HidePanel each call onShown once", function()
  -- red under: Sim minor 6, whose checkPanel refuses panel.onShown, and SimPanel 11, which calls nothing
  local b = watched()
  F.recording(b.m, function()
    assertTrue(b.sim:ShowPanel())
    assertEqual(table.concat(b.calls, ","), "show", "one call on the first show")
    b.sim:ShowPanel()
    assertEqual(table.concat(b.calls, ","), "show", "a show of a shown window is no edge")
    b.sim:HidePanel()
    assertEqual(table.concat(b.calls, ","), "show,hide", "one call on the hide")
    b.sim:HidePanel()
    assertEqual(#b.calls, 2, "a hide of a hidden window is no edge")
  end)
end)

test("sim panel shown: Escape and the close mark (the frame hidden directly) call onShown", function()
  local b = watched()
  F.recording(b.m, function()
    local f = F.shown(b)
    f:Hide()
    f:__fire("OnHide")                              -- what CloseSpecialWindows' Hide fires in the client
    assertEqual(table.concat(b.calls, ","), "show,hide", "the window-only hide reached the host")
    assertTrue(not b.sim:IsPanelShown(), "and IsPanelShown agrees inside and after it")
  end)
end)

test("sim panel shown: a parent hide (OnHide while still shown) is no edge", function()
  local b = watched()
  F.recording(b.m, function()
    local f = F.shown(b)
    f:__fire("OnHide")                              -- UIParent hidden: the frame's own flag stays set
    assertEqual(table.concat(b.calls, ","), "show", "nothing changed for the window itself")
  end)
end)

test("sim panel shown: in the client's order (OnShow inside Show) the show is still one call", function()
  local b = watched()
  F.recording(b.m, function()
    local f = F.shown(b)
    b.sim:HidePanel()
    -- The client fires OnShow from inside Show; model it, and the post-Show check must not double it.
    local show = f.Show
    rawset(f, "Show", function(self) show(self); self:__fire("OnShow") end)
    b.sim:ShowPanel()
    assertEqual(table.concat(b.calls, ","), "show,hide,show")
  end)
end)

test("sim panel shown: every start shows the window through the same hook", function()
  local b = watched()
  F.recording(b.m, function()
    b.sim:Start({ scenario = "three" })
    assertEqual(table.concat(b.calls, ","), "show", "the start's show")
    b.sim:RunVerb("stop")
    assertEqual(#b.calls, 1, "a stop leaves the window up: no edge")
  end)
end)

test("sim panel shown: a raising onShown is a debug line, never a failed show", function()
  local lines = {}
  local b = bench({ debug = function(_, fmt, ...) lines[#lines + 1] = fmt:format(...) end }, false,
    { onShown = function() error("host boom") end })
  F.recording(b.m, function()
    assertTrue(b.sim:ShowPanel(), "the show answered true")
    assertTrue(b.sim:IsPanelShown())
  end)
  local found = false
  for _, l in ipairs(lines) do if l:find("onShown", 1, true) and l:find("host boom", 1, true) then found = true end end
  assertTrue(found, "one SIM debug line names onShown and the error")
end)

test("sim panel shown: the instance's ShowPanel is the library's own (no host wrapper needed)", function()
  local b = watched()
  local own = b.sim.ShowPanel
  F.recording(b.m, function() b.sim:ShowPanel() end)
  assertTrue(rawequal(b.sim.ShowPanel, own), "nothing replaced it")
  assertEqual(#b.calls, 1)
end)

test("sim panel shown: onShown must be a function", function()
  local m, Sim = F.env()
  local seam = Sim:NewSeam({}, { name = "Bad" })
  local err = T.assertError(function()
    Sim:New({ name = "Bad", seam = seam, slash = "/bad sim", deliver = function() return 0 end,
      isStoodDown = function() return false end, scenarios = { names = {}, defs = {} },
      prepare = function() end, play = function() end, panel = { onShown = true } })
  end)
  assertTrue(tostring(err):find("panel.onShown", 1, true) ~= nil, "named: " .. tostring(err))
  local _ = m
end)
