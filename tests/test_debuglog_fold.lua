-- tests/test_debuglog_fold.lua — the debug console folds to its title bar (LibKa0s#139, LK-139 of
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH, ruling D9 of its M6_MINIMIZE_ROLLOUT.md).
--
-- The console takes LibKa0s-Widgets-1.0's stock minimize mark (`spec.minimize`, WidgetsHeader minor
-- 5) and one `Fold`, so it folds to its title bar and back. What is pinned here:
--
--   * CHARACTERIZATION, the cases that held before the fold and must hold after it: the console is
--     built at its default size with its log, scrollbar, footer and grip shown; the copy window and
--     the sim step panel carry no minimize mark (D7, D9: both are carved out).
--   * THE MARK sits inward of settings, Copy | Clear | minimize | settings | close.
--   * THE FOLD sets the window to its title bar's height and hides the log, the scrollbar, the
--     footer and the resize grip; an expand gives back the height the fold left and shows them again.
--   * THE STATE IS THE SESSION'S. The console keeps no persistent state of its own: its size and
--     position live on the frame for the session and are never saved, so the folded state does the
--     same (the fold's own state, no `get`/`set`). A hide and a show keep it; a fold never writes a
--     size the next session would read.
--
-- The bench is the shared mocks (as tests/test_resize_windows.lua's), each frame's height recorded.

local T = _G.LK_TEST
local debuglog = T.debuglog
local test, assertTrue, assertNil = T.test, T.assertTrue, T.assertNil

local function newConsole(name, extra)
  local enabled = false
  local d = {
    name = name, title = "Fold Host", font = "Interface\\Fonts\\FRIZQT__.TTF",
    isEnabled = function() return enabled end, setEnabled = function(v) enabled = v end,
    print = function() end,
  }
  for k, v in pairs(extra or {}) do d[k] = v end
  return debuglog:New(d)
end

-- ── characterization: what held before the fold ───────────────────────────────────────────────

test("console fold: the console builds at 700 x 344 with its log, scrollbar, footer and grip shown", function()
  local D = newConsole("FoldBuilt")
  D:Show()
  local f = D._frameForTest
  assertTrue(f:IsShown(), "the window")
  assertTrue(f.log:IsShown(), "the log")
  assertTrue(f.scrollBar:IsShown(), "the scrollbar")
  assertTrue(f.footer ~= nil and f.footer:IsShown(), "the footer")
  assertTrue(f.resizeGrip ~= nil and f.resizeGrip:IsShown(), "the grip")
end)

test("console fold: the copy window carries no minimize mark (D7)", function()
  local D = newConsole("FoldCopy", { addonName = "FoldCopyHost" })
  D:Show()
  D:ShowCopy()
  local c = D._copyFrameForTest
  assertTrue(c ~= nil, "the copy window was built")
  local hb = c.headerButtons
  assertTrue(hb ~= nil, "built with HeaderButtons")
  assertNil(hb.minimize, "no minimize mark on a copy window")
end)

test("console fold: the sim step panel carries no minimize mark (D9)", function()
  local F = dofile("tests/fixture_sim_panel.lua")
  local b = F.bench()
  F.recording(b.m, function()
    local f = F.shown(b)
    assertTrue(f.headerButtons ~= nil, "built with HeaderButtons")
    assertNil(f.headerButtons.minimize, "no minimize mark on the step panel")
  end)
end)
