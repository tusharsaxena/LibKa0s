-- tests/test_widgets_marker.lua — LibKa0s-Widgets-1.0's `W.TitleMarker` (WidgetsMarker.lua,
-- LibKa0s#171), and the copy window that shows it (WidgetsCopyWindow minor 10): the test or simulation strip under a window's title bar, made on first need and
-- answered as the height the window's body moves by.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local W, mocks = T.widgets, T.mocks

--- Run `fn(made)` with every frame CreateFrame builds counted in `made` and keeping its own text.
local function recording(fn)
  local real, made = mocks.CreateFrame, {}
  mocks.CreateFrame = function(...)
    local f = real(...)
    made[#made + 1] = f
    rawset(f, "SetText", function(self, v) rawset(self, "__xtext", v) end)
    rawset(f, "GetText", function(self) return rawget(self, "__xtext") end)
    return f
  end
  local ok, err = pcall(fn, made)
  mocks.CreateFrame = real
  if not ok then error(err, 0) end
end

local function mtest(name, fn)
  test(name, function()
    recording(function(made)
      local win = mocks.CreateFrame("Frame", nil, mocks.UIParent)
      win.titleBar = mocks.CreateFrame("Frame", nil, win)
      local before = #made
      local function mark(kind, text)
        return W.TitleMarker(win, { kind = kind, text = text, titleBar = win.titleBar })
      end
      fn(win, mark, function() return #made - before end)
    end)
  end)
end

test("widgets marker: the file is paired on the shell", function()
  assertEqual(W.MODULES.WidgetsMarker, 1)
  assertEqual(W.__markerMinor, 1)
  assertEqual(W.__markerShellMinor, W.MINOR)
end)

mtest("widgets marker: no kind answers 0 and creates no frame", function(win, mark, built)
  assertEqual(mark(nil, "ignored"), 0)
  assertEqual(W.TitleMarker(win), 0, "and no spec at all")
  assertEqual(built(), 0)
  assertNil(win.__markers)
end)

mtest("widgets marker: 'test' answers the strip's height with the text shown", function(win, mark, built)
  assertEqual(mark("test", "Samples."), 18)
  assertEqual(built(), 1)
  local s = win.__markers.test
  assertTrue(s:IsShown())
  assertEqual(s.kind, "test")
  assertEqual(s.text:GetText(), "Samples.")
end)

mtest("widgets marker: a change of kind hides the one strip and shows the other, two frames ever",
  function(win, mark, built)
    mark("test", "A")
    assertEqual(mark("sim", "B"), 18)
    local m = win.__markers
    assertFalse(m.test:IsShown())
    assertTrue(m.sim:IsShown())
    assertEqual(m.sim.kind, "sim")
    assertEqual(m.sim.text:GetText(), "B")
    local first = m.test
    mark("test", "C")
    assertEqual(m.test, first, "the first strip again")
    assertTrue(m.test:IsShown())
    assertFalse(m.sim:IsShown())
    assertEqual(built(), 2)
  end)

mtest("widgets marker: the kind gone hides the strip and answers 0", function(win, mark)
  mark("sim", "B")
  assertEqual(mark(nil), 0)
  assertFalse(win.__markers.sim:IsShown())
end)

mtest("widgets marker: any other kind is no kind", function(_, mark, built)
  for _, kind in ipairs({ "Test", "preview", true, 1 }) do
    assertEqual(mark(kind, "x"), 0, tostring(kind))
  end
  assertEqual(built(), 0)
end)

mtest("widgets marker: the text of a shown strip can change, and a text that is none is empty",
  function(win, mark)
    mark("test", "A")
    mark("test", "B")
    assertEqual(win.__markers.test.text:GetText(), "B")
    mark("test", nil)
    assertEqual(win.__markers.test.text:GetText(), "")
  end)

mtest("widgets marker: the strip has no menu, so it takes no mouse", function(win, mark)
  mark("test", "A")
  assertNil(win.__markers.test:GetScript("OnMouseUp"))
end)

-- -- the copy window: win:Show(text, marker) -------------------------------------------------------

local copies = 0

--- Run `fn(win, log)` on a fresh copy window; `log` is each call its scroll frame and edit box took,
--- and `log.top` the scroll frame's last top inset.
local function ctest(name, fn)
  test(name, function()
    recording(function()
      local build = mocks.CreateFrame
      local log = {}
      mocks.CreateFrame = function(kind, ...)
        local f = build(kind, ...)
        if kind == "ScrollFrame" then
          rawset(f, "SetPoint", function(_, point, x, y)
            log[#log + 1] = point
            log[point] = { x, y }
          end)
        elseif kind == "EditBox" then
          local set = f.SetText
          rawset(f, "SetText", function(self, v) log[#log + 1] = "text"; return set(self, v) end)
          rawset(f, "HighlightText", function() log[#log + 1] = "highlight" end)
        end
        return f
      end
      copies = copies + 1
      fn(W.CopyWindow({ addonName = "MarkerCopyHost" .. copies }), log)
    end)
  end)
end

test("widgets marker: WidgetsCopyWindow is at minor 10", function()
  assertEqual(W.MODULES.WidgetsCopyWindow, 10)
end)

ctest("widgets marker: a copy window shown with no marker is the window it was", function(win, log)
  local f = win:Show("x")
  assertEqual(log.TOPLEFT[2], -34)
  assertNil(f.__markers)
  assertEqual(#log, 4, "the scroll frame's two points at the build, the text and its highlight")
end)

ctest("widgets marker: a copy window's marker strip moves the text's top down, before the text is set",
  function(win, log)
    local f = win:Show("x", { kind = "test", text = "Samples." })
    assertTrue(f.__markers.test:IsShown())
    assertEqual(f.__markers.test.text:GetText(), "Samples.")
    assertEqual(log.TOPLEFT[1], 8)
    assertEqual(log.TOPLEFT[2], -52)
    assertEqual(log.BOTTOMRIGHT[1], -28)
    assertEqual(log.BOTTOMRIGHT[2], 18)
    assertEqual(log[#log - 1], "text")
    assertEqual(log[#log], "highlight")
    assertEqual(win:GetText(), "x", "the text exactly as given")
  end)

ctest("widgets marker: a copy window shown again with none hides the strip and moves back", function(win, log)
  win:Show("x", { kind = "sim", text = "S" })
  local f = win:Show("y")
  assertFalse(f.__markers.sim:IsShown())
  assertEqual(log.TOPLEFT[2], -34)
  assertEqual(win:GetText(), "y")
end)

ctest("widgets marker: a copy window under a payload with no TitleMarker shows its text alone", function(win, log)
  local real = W.TitleMarker
  W.TitleMarker = nil
  local ok, err = pcall(win.Show, win, "x", { kind = "test", text = "S" })
  W.TitleMarker = real
  if not ok then error(err, 0) end
  assertEqual(log.TOPLEFT[2], -34)
  assertEqual(win:GetText(), "x")
end)
