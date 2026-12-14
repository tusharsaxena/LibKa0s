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
local debuglog, mocks = T.debuglog, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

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

--- A shown console whose frame records every SetHeight (and answers the last through GetHeight).
local function shownConsole(name, extra)
  local D = newConsole(name, extra)
  D:Show()
  local f = D._frameForTest
  f:__setGeom(700, 344)
  local heights = {}
  rawset(f, "heights", heights)
  rawset(f, "SetHeight", function(self, v) heights[#heights + 1] = v; self.__geomH = v end)
  return D, f
end

local function joined(list) return table.concat(list, ",") end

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

-- ── the mark ──────────────────────────────────────────────────────────────────────────────────

test("console fold: the minimize mark sits inward of settings, Copy | Clear | minimize | settings | close", function()
  -- red under: DebugLogWindow minor 5, whose title bar passes HeaderButtons no `minimize`
  local D = newConsole("FoldOrder")
  D:Show()
  local f = D._frameForTest
  local hb = f.headerButtons
  assertTrue(hb.minimize ~= nil, "the stock mark")
  assertTrue(f.minimizeButton == hb.minimize, "recorded as the other marks are")
  assertEqual(joined(hb.order), "copy,clear,minimize,settings,close")
  assertEqual(f.titleBarOffsets.minimize, -54, "-30 - 18 - 6, inward of settings")
  assertEqual(hb.minimize:GetMinimized(), false, "a new console opens expanded")
  assertEqual(hb.minimize.__tip, "Minimize window")
end)

-- ── the fold ──────────────────────────────────────────────────────────────────────────────────

test("console fold: a click folds the console to its title bar and hides the log, scrollbar, footer and grip", function()
  -- red under: a fold with no `body` or no `grip`, or no `header` height
  local _, f = shownConsole("FoldDown")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(f.fold:IsFolded(), "folded")
  assertEqual(f.heights[#f.heights], 32, "the 30 px title bar inside its 1 px edges")
  assertTrue(f:IsShown(), "the window itself stays, so its title bar still drags it")
  assertTrue(not f.log:IsShown(), "the log")
  assertTrue(not f.scrollBar:IsShown(), "the scrollbar")
  assertTrue(not f.footer:IsShown(), "the footer")
  assertTrue(not f.resizeGrip:IsShown(), "the grip hides while folded")
  assertEqual(f.minimizeButton:GetMinimized(), true, "the mark shows expand")
  assertEqual(f.minimizeButton.__tip, "Expand window")
end)

test("console fold: an expand gives back the height the fold left and shows everything again", function()
  local _, f = shownConsole("FoldUp")
  f:__setGeom(900, 500)   -- the size a grip drag left
  f.minimizeButton:__fire("OnClick", "LeftButton")
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertTrue(not f.fold:IsFolded(), "expanded")
  assertEqual(f.heights[#f.heights], 500, "the dragged height, never the default")
  assertEqual(f:GetWidth(), 900, "the width is never touched")
  assertTrue(f.log:IsShown() and f.scrollBar:IsShown() and f.footer:IsShown(), "the body is back")
  assertTrue(f.resizeGrip:IsShown(), "and the grip")
  assertEqual(f.minimizeButton:GetMinimized(), false)
end)

test("console fold: a fold never writes the size it does not own (no SetSize, no saved size)", function()
  -- The console has never saved its size (debug-logging-§1: the default every session starts at),
  -- so the fold has nothing to write but the frame's own height and gives that back on expand.
  local _, f = shownConsole("FoldNoSize")
  local sizes = 0
  rawset(f, "SetSize", function() sizes = sizes + 1 end)
  rawset(f, "SetWidth", function() sizes = sizes + 1 end)
  f.fold:Toggle(); f.fold:Toggle()
  assertEqual(sizes, 0, "no SetSize or SetWidth")
  assertEqual(f.heights[#f.heights], 344)
end)

test("console fold: the folded state is the session's, kept across a hide and a show", function()
  -- The console keeps no persistent state (its size and position live on the frame for the
  -- session), so the fold keeps its own: no get/set, nothing written to a profile.
  local D, f = shownConsole("FoldSession")
  assertNil(f.fold.spec.get, "no profile reader")
  assertNil(f.fold.spec.set, "no profile writer")
  f.fold:Set(true)
  D:Hide(); D:Show()
  assertTrue(f.fold:IsFolded(), "still folded after a hide and a show")
  assertTrue(not f.log:IsShown(), "and the log still hidden")
  assertEqual(f.minimizeButton:GetMinimized(), true)
end)

test("console fold: a fold keeps the title bar where it is, pinning the window by its top-left", function()
  -- The console is anchored at CENTER when it is built, and a height change on a centered frame
  -- would move the title bar. The click pins the window's top-left where it already is first.
  local _, f = shownConsole("FoldPin")
  rawset(f, "GetLeft", function() return 300 end)
  rawset(f, "GetTop", function() return 700 end)
  local pts = {}
  rawset(f, "ClearAllPoints", function() pts = {} end)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertEqual(#pts, 1, "one anchor")
  assertEqual(pts[1][1], "TOPLEFT")
  assertTrue(pts[1][2] == mocks.UIParent, "on UIParent")
  assertEqual(pts[1][3], "BOTTOMLEFT")
  assertEqual(pts[1][4], 300); assertEqual(pts[1][5], 700)
end)

test("console fold: with no readable position the click still folds and anchors nothing", function()
  local _, f = shownConsole("FoldNoPos")
  local cleared = 0
  rawset(f, "ClearAllPoints", function() cleared = cleared + 1 end)
  f.minimizeButton:__fire("OnClick", "LeftButton")
  assertEqual(cleared, 0, "the mock answers no number, so nothing is re-anchored")
  assertTrue(f.fold:IsFolded())
end)

test("console fold: it folds in combat, since the console has no secure children", function()
  local _, f = shownConsole("FoldCombat")
  local real = _G.InCombatLockdown
  _G.InCombatLockdown = function() return true end
  local ok = f.fold:Set(true)
  _G.InCombatLockdown = real
  assertTrue(ok, "not refused")
  assertTrue(f.fold:IsFolded())
end)

test("console fold: without Widgets' Fold the console is today's window, with no mark", function()
  -- red under: an unguarded W.Fold call. A payload carrying a Widgets older than WidgetsHeader 5.
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local realFold = W.Fold
  W.Fold = nil
  local ok, err = pcall(function()
    local D = newConsole("FoldAbsent")
    D:Show()
    local f = D._frameForTest
    assertNil(f.fold, "no fold")
    assertNil(f.headerButtons.minimize, "no mark")
    assertEqual(joined(f.headerButtons.order), "copy,clear,settings,close")
  end)
  W.Fold = realFold
  if not ok then error(err, 0) end
end)
