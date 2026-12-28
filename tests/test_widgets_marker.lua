-- tests/test_widgets_marker.lua — LibKa0s-Widgets-1.0's `W.TitleMarker` (WidgetsMarker.lua,
-- LibKa0s#171): the test or simulation strip under a window's title bar, made on first need and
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
