-- tests/test_tool_scale_windows.lua — each tool window the library draws takes the player's Tool
-- window scale (LibKa0s#167, LK-167 of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH), and opens
-- where it opens at scale 1: an offset given in screen units is divided by the window's scale.
--
-- At scale 1, or for an addon that registered no scale, every point is what it was and SetScale is
-- never called. The helper's own cases are tests/test_widgets_tool_scale.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local W, mocks = T.widgets, T.mocks
local Loader = T.loader or dofile("tests/_kit/loader.lua")
local Fixture = dofile("tests/fixture.lua")
local SimF = dofile("tests/fixture_sim_panel.lua")
local BrowserF = dofile("tests/fixture_icon_browser.lua")
local PickerF = dofile("tests/fixture_skin_picker.lua")

--- `n` as the client answers a scale: a 32-bit float, so 1.2 reads back as 1.2000000477.
local function float32(n)
  local m, e = math.frexp(n)
  return math.ldexp(math.floor(m * 2 ^ 24 + 0.5) / 2 ^ 24, e)
end

--- Scale and points recorded on `f`; `f.center` is what GetCenter answers (nil: nothing, as a frame
--- that was never laid out).
local function track(f)
  local pts = {}
  rawset(f, "scale", 1)
  rawset(f, "scaled", 0)
  rawset(f, "GetScale", function(self) return float32(self.scale) end)
  rawset(f, "SetScale", function(self, s) rawset(self, "scale", s); rawset(self, "scaled", self.scaled + 1) end)
  rawset(f, "GetEffectiveScale", function(self) return self.scale end)
  rawset(f, "GetCenter", function(self)
    local c = rawget(self, "center")
    if c then return c[1], c[2] end
  end)
  rawset(f, "ClearAllPoints", function() for i = #pts, 1, -1 do pts[i] = nil end end)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  rawset(f, "GetPoint", function(_, i) return unpack(pts[i or 1] or {}) end)
  rawset(f, "pts", pts)
  return f
end

--- Run `fn(named)` with every frame `m` makes tracked; `named` holds the ones with a global name.
local function tracked(m, fn)
  local real, named = m.CreateFrame, {}
  m.CreateFrame = function(kind, name, ...)
    local f = track(real(kind, name, ...))
    if name then named[name] = f end
    return f
  end
  local ok, err = pcall(fn, named)
  m.CreateFrame = real
  if not ok then error(err, 0) end
end

local function near(got, want, msg)
  assertTrue(type(got) == "number" and math.abs(got - want) < 1e-6,
    (msg or "") .. ": " .. tostring(got) .. ", not " .. tostring(want))
end

local seq = 0
--- A fresh addon name whose registered store answers `scale` (nil: no such key).
local function host(prefix, scale)
  seq = seq + 1
  local name, store = prefix .. seq, { toolScale = scale }
  W.RegisterFade(name, store)
  return name, store
end

-- ── the debug console ─────────────────────────────────────────────────────────────────────────

local function console(name)
  local D = T.debuglog:New{
    name = name, addonName = name, title = "Scale Host", font = "Interface\\Fonts\\FRIZQT__.TTF",
    isEnabled = function() return false end, setEnabled = function() end, print = function() end,
  }
  D:Show()
  return D._frameForTest, D
end

test("tool windows scale: the console opens where it did, at 1, 2 and 0.5", function()
  for _, c in ipairs({ { nil, 220, -80 }, { 1, 220, -80 }, { 2, 110, -40 }, { 0.5, 440, -160 } }) do
    tracked(mocks, function()
      local f = console((host("ScaleConsole", c[1])))
      assertEqual(f.scale, c[1] or 1)
      local p = f.pts[1]
      assertEqual(p[1], "CENTER")
      near(p[2], c[2], "x"); near(p[3], c[3], "y")
      if (c[1] or 1) == 1 then assertEqual(f.scaled, 0, "no SetScale at scale 1") end
    end)
  end
end)

test("tool windows scale: a console shown again takes a scale changed with no refresh", function()
  tracked(mocks, function()
    local name, store = host("ScaleConsole", 1)
    local f, D = console(name)
    D:Hide()
    store.toolScale = 1.5   -- a profile switch sends no change
    D:Show()
    assertEqual(f.scale, 1.5)
  end)
end)

test("tool windows scale: a console folded at 1.5 pins its top-left in its own units", function()
  -- red under: a pin that multiplied by the scale, which would move the title bar
  tracked(mocks, function()
    local f = console((host("ScaleConsole", 1.5)))
    f:__setGeom(700, 344)
    rawset(f, "GetLeft", function() return 200 end)
    rawset(f, "GetTop", function() return 600 end)
    f.minimizeButton:__fire("OnClick", "LeftButton")
    local p = f.pts[1]
    assertEqual(#f.pts, 1)
    assertEqual(p[1], "TOPLEFT"); assertEqual(p[3], "BOTTOMLEFT")
    assertEqual(p[4], 200); assertEqual(p[5], 600)
    assertEqual(f.scale, 1.5)
  end)
end)

-- ── the copy window ───────────────────────────────────────────────────────────────────────────

test("tool windows scale: the copy window is scaled and stays centered on its opener", function()
  for _, s in ipairs({ 2, 0.5 }) do
    tracked(mocks, function()
      local opener = mocks.CreateFrame("Frame")
      opener:Show()
      local win = W.CopyWindow({ addonName = (host("ScaleCopy", s)), anchorTo = function() return opener end })
      local f = win:Show("text")
      assertEqual(f.scale, s)
      local p = f.pts[1]
      assertEqual(#f.pts, 1)
      assertEqual(p[1], "CENTER"); assertTrue(p[2] == opener); assertEqual(p[4], 0); assertEqual(p[5], 0)
    end)
  end
end)

-- ── the export dialog ─────────────────────────────────────────────────────────────────────────

local function export(name, extra)
  local d = { addonName = name }
  for k, v in pairs(extra or {}) do d[k] = v end
  local win = T.export.Window(d)
  assertTrue(win:Open({ title = "Export", datasets = {
    { key = "a", label = "A", get = function() return { columns = {}, rows = {} } end } } }))
  return win:GetFrame(), win
end

test("tool windows scale: the export dialog multiplies the host's scale by the tool scale", function()
  -- red under: an apply before onShow, which the host's SetScale then replaced
  tracked(mocks, function()
    local f = export((host("ScaleExport", 1.5)), {
      scale = function() return 1.2 end, onShow = function(frame) frame:SetScale(1.2) end })
    near(f.scale, 1.8, "both")
    assertEqual(f.pts[1][1], "CENTER"); assertEqual(f.pts[1][4], 0); assertEqual(f.pts[1][5], 0)
  end)
end)

test("tool windows scale: the export dialog with no host scale leaves onShow the last word", function()
  tracked(mocks, function()
    local name = host("ScaleExport", 1.5)
    assertEqual(export(name).scale, 1.5)
    local f = export((host("ScaleExport", 1.5)), { onShow = function(frame) frame:SetScale(1.2) end })
    assertEqual(f.scale, 1.2, "the host's own SetScale still wins")
    assertEqual(export((host("ScaleExport"))).scaled, 0, "not opted in: no SetScale")
  end)
end)

test("tool windows scale: the export dialog stays anchored to its opener", function()
  -- red under: an exact compare in the second apply, which at 1.2 found a change and moved the window to
  -- UIParent
  for _, s in ipairs({ 1.5, 1.2, 1.05 }) do
    tracked(mocks, function()
      local opener = mocks.CreateFrame("Frame")
      opener:Show()
      local name = host("ScaleExport", s)
      local f, win = export(name, { scale = function() return 1 end, anchorTo = function() return opener end })
      for _ = 1, 2 do
        assertEqual(#f.pts, 1)
        assertTrue(f.pts[1][2] == opener, "on its opener at " .. s)
        assertEqual(f.scaled, 1, "one SetScale at " .. s)
        rawset(f, "center", { 500, 400 })
        win:Hide()
        win:Open({ title = "Export", datasets = {
          { key = "a", label = "A", get = function() return { columns = {}, rows = {} } end } } })
      end
    end)
  end
end)

-- ── the performance panel ─────────────────────────────────────────────────────────────────────

test("tool windows scale: the performance panel opens where it did", function()
  for _, c in ipairs({ { nil, -320 }, { 1, -320 }, { 2, -160 }, { 0.5, -640 } }) do
    tracked(mocks, function()
      local name, store = host("ScalePerf", c[1])
      local p = Fixture.new({ addonName = name })
      p.ShowPanel()
      local f = p.__panel()
      assertEqual(f.scale, c[1] or 1)
      near(f.pts[1][2], c[2], "x"); near(f.pts[1][3], 0, "y")
      p.HidePanel()
      store.toolScale = 1.25
      p.ShowPanel()
      assertEqual(f.scale, 1.25, "applied again on the next show")
      p.HidePanel()
    end)
  end
end)

-- ── the sim panel ─────────────────────────────────────────────────────────────────────────────

--- A sim bench whose own Widgets major carries the fader and the scale, and whose host's store
--- answers `scale`. Runs `fn(b, store, w)`.
local function simBench(scale, fn)
  local b = SimF.bench()
  for _, file in ipairs({ "WidgetsFade", "WidgetsToolScale" }) do Loader.load("LibKa0s/" .. file .. ".lua", nil, b.m) end
  local w, store = b.m.LibStub("LibKa0s-Widgets-1.0"), { toolScale = scale }
  w.RegisterFade("Host", store)
  b.m.UIParent:__setGeom(1920, 1080)
  rawset(b.m.UIParent, "GetEffectiveScale", function() return 1 end)
  tracked(b.m, function(named)
    b.named = named
    fn(b, store, w)
  end)
end

local function simShown(b)
  assertTrue(b.sim:ShowPanel(), "ShowPanel")
  return b.named.HostSimPanel
end

--- An anchor at `left`..`right` in its own units, at scale `s`.
local function anchorAt(b, left, right, s)
  local a = b.m.CreateFrame("Frame")
  rawset(a, "GetLeft", function() return left end)
  rawset(a, "GetRight", function() return right end)
  rawset(a, "GetEffectiveScale", function() return s or 1 end)
  b.anchor = a
  return a
end

test("tool windows scale: the step panel's first build and its float are the same place", function()
  for _, c in ipairs({ { 1, 420, -320 }, { 2, 210, -160 }, { 0.5, 840, -640 } }) do
    simBench(c[1], function(b)
      local f = simShown(b)
      assertEqual(f.scale, c[1])
      assertEqual(f.__dock, "float")
      near(f.pts[1][4], c[2], "float x")
    end)
    -- The renderer alone, which nothing re-places.
    simBench(c[1], function(b)
      local panel = b.Sim.__StepPanel({ name = "Bare", addonName = "Host", rows = function() return {} end,
        onClick = function() end })
      panel.Show()
      near(b.named.Bare.pts[1][2], c[3], "build x")
      assertEqual(b.named.Bare.scale, c[1])
    end)
  end
end)

test("tool windows scale: a docked step panel keeps the 8 px gap", function()
  for _, c in ipairs({ { 1, 8 }, { 2, 4 }, { 0.5, 16 } }) do
    simBench(c[1], function(b)
      local a = anchorAt(b, 100, 700)
      local f = simShown(b)
      assertEqual(f.__dock, "right")
      assertTrue(f.pts[1][2] == a)
      near(f.pts[1][4], c[2], "gap")
    end)
  end
end)

test("tool windows scale: a docked step panel stays on its anchor at a scale no float holds", function()
  -- red under: an exact compare, by which the renderer's own apply, after the dock, took the panel off
  -- its anchor and left __dock saying "right"
  for _, s in ipairs({ 1.5, 1.2, 1.05 }) do
    simBench(s, function(b, _, w)
      local a = anchorAt(b, 100, 700)
      local f = simShown(b)
      b.sim:HidePanel()
      rawset(f, "center", { 500, 400 })
      b.sim:ShowPanel()
      assertEqual(f.__dock, "right")
      assertTrue(f.pts[1][2] == a, "docked at " .. s)
      assertEqual(f.scaled, 1, "one SetScale at " .. s)
      w.RefreshToolScale("Host")
      assertTrue(f.pts[1][2] == a, "a refresh that changes nothing leaves it docked at " .. s)
    end)
  end
end)

test("tool windows scale: the dock side is worked out in UIParent units", function()
  -- red under: the anchor's own edges against the panel's own width. 900..1000 at 1.5 is 1350..1500,
  -- and a 376 wide panel at 2 is 752: no room on the right of 1920, room on the left.
  simBench(2, function(b)
    local a = anchorAt(b, 900, 1000, 1.5)
    local f = simShown(b)
    assertEqual(f.__dock, "left")
    assertEqual(f.pts[1][1], "TOPRIGHT"); assertTrue(f.pts[1][2] == a)
    near(f.pts[1][4], -4, "gap")
  end)
end)

test("tool windows scale: a step panel dragged at 1 and shown at 2 is where it was dropped", function()
  simBench(1, function(b, store)
    local f = simShown(b)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", b.m.UIParent, "BOTTOMLEFT", 60, 500)
    f:__fire("OnDragStop")
    b.sim:HidePanel()
    store.toolScale = 2
    b.sim:ShowPanel()
    assertEqual(f.__dock, "dragged")
    assertEqual(f.pts[1][1], "TOPLEFT")
    near(f.pts[1][4], 30, "x"); near(f.pts[1][5], 250, "y")
    b.sim:HidePanel()
    b.sim:ShowPanel()
    near(f.pts[1][4], 30, "the next show does not halve it again")
  end)
end)

test("tool windows scale: a dragged step panel remembers where a live change left it", function()
  simBench(1, function(b, store, w)
    local f = simShown(b)
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", b.m.UIParent, "BOTTOMLEFT", 60, 500)
    f:__fire("OnDragStop")
    rawset(f, "center", { 248, 400 })
    store.toolScale = 2
    assertEqual(w.RefreshToolScale("Host"), 1)
    near(f.pts[1][4], 124, "it grew around its center")
    b.sim:HidePanel()
    b.sim:ShowPanel()
    assertEqual(f.pts[1][1], "CENTER"); assertEqual(f.pts[1][3], "BOTTOMLEFT")
    near(f.pts[1][4], 124, "x"); near(f.pts[1][5], 200, "y")
  end)
end)

test("tool windows scale: a live change to a docked step panel stores no point", function()
  simBench(1, function(b, store, w)
    anchorAt(b, 100, 700)
    local f = simShown(b)
    store.toolScale = 2
    w.RefreshToolScale("Host")
    b.sim:HidePanel()
    b.sim:ShowPanel()
    assertEqual(f.__dock, "right", "it docks again on its next show")
    near(f.pts[1][4], 4, "gap")
  end)
end)

-- ── the icon browser ──────────────────────────────────────────────────────────────────────────

test("tool windows scale: the icon browser is scaled, and its full-screen catcher is not", function()
  for _, s in ipairs({ 2, 0.5, 1 }) do
    local m, IB, helpers = BrowserF.env()
    for _, file in ipairs({ "WidgetsFade", "WidgetsToolScale" }) do Loader.load("LibKa0s/" .. file .. ".lua", nil, m) end
    m.LibStub("LibKa0s-Widgets-1.0").RegisterFade("TestHost", { toolScale = s })
    tracked(m, function()
      local B = BrowserF.browserOf(m, IB, helpers)
      assertTrue(B:Open({ onChoose = function() end }))
      assertEqual(B.frame.scale, s)
      assertEqual(B.frame.pts[1][1], "CENTER"); assertEqual(B.frame.pts[1][4], 0); assertEqual(B.frame.pts[1][5], 0)
      assertEqual(B.catcher.scaled, 0)
      if s == 1 then assertEqual(B.frame.scaled, 0) end
    end)
  end
end)

-- ── the skin picker ───────────────────────────────────────────────────────────────────────────

test("tool windows scale: the skin picker's center stays 75% of the way up the screen", function()
  for _, s in ipairs({ 1, 2, 0.5 }) do
    local m, Skin, lib = PickerF.env()
    for _, file in ipairs({ "WidgetsFade", "WidgetsToolScale" }) do Loader.load("LibKa0s/" .. file .. ".lua", nil, m) end
    m.LibStub("LibKa0s-Widgets-1.0").RegisterFade(PickerF.OWNER, { toolScale = s })
    local store = PickerF.register(Skin, PickerF.OWNER)
    local O = PickerF.instance(lib, PickerF.OWNER)
    tracked(m, function()
      local f = O.SkinPicker(PickerF.specFor(store))
      assertEqual(f.scale, s)
      assertEqual(#f.pts, 1)
      assertEqual(f.pts[1][3], "BOTTOM")
      near(f.pts[1][5], 768 * 0.75 / s, "y")
    end)
  end
end)

-- ── an older Widgets major ────────────────────────────────────────────────────────────────────

test("tool windows scale: windows over a Widgets without the helper open as they did", function()
  -- red under: an unguarded call
  local real = W.ApplyToolScale
  W.ApplyToolScale = nil
  local ok, err = pcall(tracked, mocks, function()
    local f = console((host("ScaleConsole", 2)))
    assertEqual(f.scaled, 0); assertEqual(f.pts[1][2], 220)
    assertEqual(export((host("ScaleExport", 2)), { scale = function() return 2 end }).scaled, 0)
    local p = Fixture.new({ addonName = (host("ScalePerf", 2)) })
    p.ShowPanel()
    assertEqual(p.__panel().pts[1][2], -320)
    p.HidePanel()
    assertEqual(W.CopyWindow({ addonName = (host("ScaleCopy", 2)) }):Show("x").scaled, 0)
  end)
  W.ApplyToolScale = real
  if not ok then error(err, 0) end
  local b = SimF.bench()   -- its Widgets carries neither the fader nor the scale
  tracked(b.m, function(named)
    b.named = named
    local f = simShown(b)
    assertEqual(f.scaled, 0); assertEqual(f.pts[1][4], 420)
  end)
end)
