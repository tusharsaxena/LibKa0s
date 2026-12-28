-- tests/test_export_window_marker.lua -- LibKa0s-Export-1.0's export modal, minor 5 (LibKa0s#171): the
-- descriptor's `marker`, which says that the rows a host exports are a test mode's samples or a
-- simulation's. The strip sits under the title bar and every row moves down by its height; the
-- exported text carries nothing. tests/test_export_window_pin.lua holds a descriptor without
-- `marker` to the frame it had.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local E, W, mocks = T.export, T.widgets, T.mocks
local FX = dofile("tests/fixture_export.lua")

local function decorate(f)
  local pts = {}
  rawset(f, "SetSize", function(self, w, h) rawset(self, "__xw", w); rawset(self, "__xh", h) end)
  rawset(f, "SetHeight", function(self, h) rawset(self, "__xh", h) end)
  rawset(f, "GetHeight", function(self) return rawget(self, "__xh") or 0 end)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  rawset(f, "ClearAllPoints", function() for i = #pts, 1, -1 do pts[i] = nil end end)
  rawset(f, "GetPoint", function(_, i) return unpack(pts[i or 1] or {}) end)
  rawset(f, "SetText", function(self, v) rawset(self, "__xtext", v) end)
  rawset(f, "GetText", function(self) return rawget(self, "__xtext") end)
  return f
end

local function with(fn)
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(...) return decorate(real(...)) end
  local ok, err = pcall(fn)
  mocks.CreateFrame = real
  mocks.__fireTimers()
  if not ok then error(err, 0) end
end

local function wtest(name, fn) test(name, function() with(fn) end) end

local seq = 0

--- A handle whose marker answers `h.kind, h.text` (or that has none, with `none`).
local function handle(kind, text, extra)
  seq = seq + 1
  local h = { kind = kind, text = text }
  local d = { addonName = "ExportMarkerHost" .. seq }
  if kind ~= "none" then d.marker = function() return h.kind, h.text end end
  for k, v in pairs(extra or {}) do d[k] = v end
  h.win = E.Window(d)
  return h
end

local function view(n, get)
  local v = { title = "Export", datasets = {} }
  for i = 1, n or 2 do
    v.datasets[i] = { key = "d" .. i, label = "D" .. i, get = get or function() return FX.moneyTable() end }
  end
  return v
end

local function top(region)
  local _, _, y = region:GetPoint(1)
  return y
end

--- The strip on show under the modal's title bar, or nil.
local function strip(f)
  for _, s in pairs(f.__markers or {}) do if s:IsShown() then return s end end
  return nil
end

-- -- the dialog -----------------------------------------------------------------------------------

test("exportwindow marker: ExportWindow is at minor 5, with the library's two sentences", function()
  assertEqual(E.MODULES.ExportWindow, 5)
  assertEqual(E.WINDOW_STRINGS.markerTest, "Test mode: these rows are samples.")
  assertEqual(E.WINDOW_STRINGS.markerSim, "Simulation: these rows are not real.")
end)

wtest("exportwindow marker: a descriptor with none never asks for a strip, and keeps its height", function()
  local real, calls = W.TitleMarker, 0
  W.TitleMarker = function(...) calls = calls + 1; return real(...) end
  local ok, err = pcall(function()
    local h = handle("none")
    h.win:Open(view(2))
    assertEqual(h.win:GetFrame():GetHeight(), 182)
    h.win:Export("d1", "csv")
    h.win:Open(view(1))
    assertEqual(h.win:GetFrame():GetHeight(), 150)
    h.win:Refresh()
  end)
  W.TitleMarker = real
  if not ok then error(err, 0) end
  assertEqual(calls, 0)
end)

wtest("exportwindow marker: 'test' puts the strip under the title and every row 18 lower", function()
  local h = handle("test", "Samples only.")
  h.win:Open(view(2))
  local f = h.win:GetFrame()
  assertEqual(f:GetHeight(), 200)
  assertEqual(top(f.dataset), -58)
  assertEqual(top(f.format), -90)
  assertEqual(top(f.button), -122)
  local s = strip(f)
  assertEqual(s.kind, "test")
  assertEqual(s.text:GetText(), "Samples only.")
  h.win:Open(view(1))
  assertEqual(f:GetHeight(), 168)
  assertEqual(top(f.format), -58)
end)

wtest("exportwindow marker: a marker answering nil, or any other kind, leaves the dialog as it was", function()
  for _, kind in ipairs({ false, "preview" }) do
    local h = handle(kind or nil)
    h.win:Open(view(2))
    assertEqual(h.win:GetFrame():GetHeight(), 182)
    assertEqual(top(h.win:GetFrame().dataset), -40)
    assertNil(strip(h.win:GetFrame()))
  end
end)

wtest("exportwindow marker: with no words of the host's, the library's sentence for the kind", function()
  for _, text in ipairs({ false, "" }) do
    local h = handle("test", text or nil)
    h.win:Open(view(2))
    assertEqual(strip(h.win:GetFrame()).text:GetText(), "Test mode: these rows are samples.")
    h.kind = "sim"
    h.win:Refresh()
    assertEqual(strip(h.win:GetFrame()).text:GetText(), "Simulation: these rows are not real.")
  end
  local h = handle("test", nil, { strings = { markerTest = "Echantillons." } })
  h.win:Open(view(2))
  assertEqual(strip(h.win:GetFrame()).text:GetText(), "Echantillons.", "a descriptor's strings win")
end)

wtest("exportwindow marker: the mode ended, Refresh hides the strip and takes the height back", function()
  local h = handle("test", "T")
  h.win:Open(view(2))
  h.kind = nil
  h.win:Refresh()
  local f = h.win:GetFrame()
  assertNil(strip(f))
  assertEqual(f:GetHeight(), 182)
  assertEqual(top(f.dataset), -40)
end)

wtest("exportwindow marker: Start and Export read the marker again", function()
  for _, verb in ipairs({ "Start", "Export" }) do
    local h = handle("test", "T")
    h.win:Open(view(2))
    h.kind, h.text = "sim", "S"
    h.win[verb](h.win, "d1", "csv")
    local f = h.win:GetFrame()
    assertEqual(strip(f).kind, "sim", verb)
    assertEqual(strip(f).text:GetText(), "S", verb)
    h.kind = nil
    h.win[verb](h.win, "d1", "csv")
    assertNil(strip(f), verb)
    assertEqual(f:GetHeight(), 182, verb)
  end
end)

wtest("exportwindow marker: the chat rows, the whisper row, the status line and both buttons move too", function()
  local function chat(kind)
    local h = handle(kind, "T", {
      chat = { lines = function() return { "x" } end },
      rows = { { key = "m", label = "M: ", options = { { value = 1, label = "One" } } } },
      memory = { get = function(key) return key == "channel" and "WHISPER" or nil end, set = function() end },
      available = function() return false, "Not now." end,
    })
    h.win:Open(view(2))
    return h.win:GetFrame()
  end
  local plain, marked = chat("none"), chat("test")
  assertTrue(marked.whisper:IsShown() and marked.status:IsShown(), "the whisper row and the status line are on show")
  for _, name in ipairs({ "dataset", "format", "channel", "whisper", "status", "button", "print" }) do
    assertEqual(top(marked[name]), top(plain[name]) - 18, name)
  end
  assertEqual(top(marked.hostRows[1]), top(plain.hostRows[1]) - 18, "the host's row")
  assertEqual(marked:GetHeight(), plain:GetHeight() + 18)
end)

wtest("exportwindow marker: the exported text is the same with and without a marker", function()
  local plain, marked = handle("none"), handle("test", "T")
  plain.win:Open(view(2))
  marked.win:Open(view(2))
  for _, format in ipairs(E.FORMATS) do
    assertEqual(marked.win:Export("d1", format), plain.win:Export("d1", format), format)
  end
end)

wtest("exportwindow marker: a Widgets with no TitleMarker draws the dialog as it was, with no error", function()
  local real = W.TitleMarker
  W.TitleMarker = nil
  local ok, err = pcall(function()
    local h = handle("test", "T")
    h.win:Open(view(2))
    assertEqual(h.win:GetFrame():GetHeight(), 182)
    assertTrue(h.win:Export("d1", "csv") ~= nil)
  end)
  W.TitleMarker = real
  if not ok then error(err, 0) end
end)

wtest("exportwindow marker: a dataset that is not there leaves the dialog alone", function()
  local h = handle("test", "T")
  h.win:Open(view(2))
  h.kind = nil
  assertNil(h.win:Start("nope", "csv"))
  assertFalse(strip(h.win:GetFrame()) == nil, "nothing was read again")
end)

-- -- the copy window -------------------------------------------------------------------------------

--- Run `fn(shown)` with every copy window's Show recorded as { n = its argument count, text, marker }.
local function copying(fn)
  local real, shown = W.CopyWindow, {}
  W.CopyWindow = function(d)
    local c = real(d)
    local show = c.Show
    c.Show = function(self, ...)
      local text, marker = ...
      shown[#shown + 1] = { n = select("#", ...), text = text, marker = marker, frame = show(self, ...) }
      return shown[#shown].frame
    end
    return c
  end
  local ok, err = pcall(fn, shown)
  W.CopyWindow = real
  if not ok then error(err, 0) end
end

local function cwtest(name, fn) wtest(name, function() copying(fn) end) end

cwtest("exportwindow marker: an export hands its marker to the copy window, and none when the rows are real",
  function(shown)
    local h = handle("sim", nil)
    h.win:Open(view(2))
    local text = h.win:Export("d1", "csv")
    assertEqual(shown[1].text, text)
    assertEqual(shown[1].marker.kind, "sim")
    assertEqual(shown[1].marker.text, "Simulation: these rows are not real.")
    assertEqual(strip(shown[1].frame).kind, "sim")
    h.kind = nil
    h.win:Export("d1", "csv")
    assertEqual(shown[2].n, 1, "the one argument it always had")
    assertNil(strip(shown[2].frame))
    local plain = handle("none")
    plain.win:Open(view(2))
    plain.win:Export("d1", "csv")
    assertEqual(shown[3].n, 1)
  end)

cwtest("exportwindow marker: a stepped export keeps the marker it was started under", function(shown)
  local step, rows, combat, now = E.STEP_ROWS, E.JOB_ROWS, mocks.InCombatLockdown, mocks.__now
  E.STEP_ROWS, E.JOB_ROWS = 2, 1
  mocks.InCombatLockdown = function() return false end
  local ok, err = pcall(function()
    local h = handle("test", "T")
    local many = { columns = FX.moneyTable().columns, rows = {} }
    for i = 1, 6 do many.rows[i] = FX.moneyTable().rows[1] end
    h.win:Open(view(1, function() return many end))
    assertEqual(h.win:Start("d1", "csv"), "stepped")
    h.kind = nil
    h.win:Refresh()
    assertNil(strip(h.win:GetFrame()), "the dialog follows the mode")
    for _ = 1, 50 do
      if #shown > 0 then break end
      mocks.__now = mocks.__now + 0.016
      mocks.__fireTimers()
    end
    assertEqual(#shown, 1)
    assertEqual(shown[1].marker.kind, "test")
    assertEqual(shown[1].marker.text, "T")
  end)
  E.STEP_ROWS, E.JOB_ROWS, mocks.InCombatLockdown, mocks.__now = step, rows, combat, now
  if not ok then error(err, 0) end
end)

cwtest("exportwindow marker: Refresh after an export changes the dialog and leaves the copy window", function(shown)
  local h = handle("test", "T")
  h.win:Open(view(2))
  h.win:Export("d1", "csv")
  h.kind = nil
  h.win:Refresh()
  assertNil(strip(h.win:GetFrame()))
  assertEqual(strip(shown[1].frame).kind, "test")
  assertEqual(#shown, 1)
end)
