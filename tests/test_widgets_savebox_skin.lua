-- tests/test_widgets_savebox_skin.lua — how the save box looks (WidgetsSaveBox.lua, v1.151.0): its state
-- edge, its button and check mark in Ka0s Default and in an owner's skin, and the room the text keeps.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse
local F = dofile("tests/fixture_skin_paint.lua")
local X = dofile("tests/fixture_save_box.lua")

local OWNER = "LootHistory"

local function make(opts, noSkin, skin)
  local files = {}
  for _, f in ipairs(noSkin and { "Core", "CorePixel" } or F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Widgets", "WidgetsDropdown", "WidgetsSaveBox" }) do files[#files + 1] = f end
  local m, Skin = F.env({ files = files })
  X.install(m)
  if skin then F.owner(Skin, OWNER, skin) end
  local W = m.LibStub("LibKa0s-Widgets-1.0")
  return W.SaveBox(m.UIParent, 200, opts or {}), W, m, Skin
end

local function vertex(t) return F.rgba({ t:GetVertexColor() }) end
local function edgeOf(box) return box.__saveFace.edge:IsShown() and vertex(box.__saveFace.lines[1]) or nil end
local function assertEdge(box, want, why) assertEqual(edgeOf(box), want and F.rgba(want) or nil, why) end

local WARN, GOOD = { 1, 0.5, 0, 1 }, { 0.35, 0.8, 0.45, 1 }

test("save box look: orange unsaved with and without the keys, green for the seconds, plain after", function()
  local box, _, m = make(nil, true)
  assertEdge(box, nil)
  X.type(box, "hi")
  assertEdge(box, WARN)
  box:ClearFocus()
  assertEdge(box, WARN, "without the keys")
  box:SetFocus()
  assertEdge(box, WARN, "and with them again")
  X.press(box, "Enter")
  assertEdge(box, GOOD)
  X.wait(m)
  assertEdge(box, nil)
end)

test("save box look: Save muted when empty, lit when unsaved, a check mark and Saved when stored", function()
  local box, _, m = make(nil, true)
  local face = box.__saveFace
  assertEqual(face.label:GetText(), "Save")
  assertFalse(face.fill:IsShown()); assertFalse(face.check:IsShown())
  assertTrue(box.save:IsShown(), "the button is always shown")
  X.type(box, "hi")
  assertTrue(face.fill:IsShown()); assertEqual(face.label:GetText(), "Save")
  X.press(box, "Enter")
  assertTrue(face.check:IsShown()); assertEqual(face.label:GetText(), "Saved")
  X.wait(m)
  assertTrue(face.check:IsShown(), "it stays"); assertFalse(face.fill:IsShown())
end)

test("save box look: the host's own words", function()
  local box = make({ add = true, word = "Add", savedWord = "Added" }, true)
  assertEqual(box.__saveFace.label:GetText(), "Add")
  X.type(box, "x"); X.press(box, "Enter")
  assertEqual(box.__saveFace.label:GetText(), "Added")
end)

test("save box look: an owner's tokens, and the state outlives focus, blur and a skin switch", function()
  local box, _, _, Skin = make({ owner = OWNER }, false, "obsidian")
  X.type(box, "hi")
  assertEdge(box, F.tok(Skin, "obsidian", "sem.warn"))
  box:ClearFocus()
  assertEdge(box, F.tok(Skin, "obsidian", "sem.warn"))
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
  assertEdge(box, F.tok(Skin, "ka0s", "sem.warn"))
  assertEqual(box.__sbInsets[2], box.__insetRight, "the skin's own insets did not stay")
end)

test("save box look: a settings page its owner leaves unskinned draws Ka0s Default", function()
  local box, _, _, Skin = make({ owner = OWNER, panel = true }, false, "obsidian")
  Skin:SetIgnore(OWNER, true, nil)
  X.type(box, "hi")
  assertEdge(box, WARN)
end)

test("save box look: the hint shows over an empty box alone", function()
  local box, W = make({ hint = "Add a note" }, true)
  assertTrue(box.hint:IsShown())
  X.type(box, "h")
  assertFalse(box.hint:IsShown())
  W.SaveBoxRevert(box)
  assertTrue(box.hint:IsShown())
end)

test("save box look: the text clears the button and a tail, which moves the insets once", function()
  local m0 = select(3, make(nil, true))
  local tail = m0.CreateFrame("Frame", nil, m0.UIParent)
  local w, shown, hooks = 30, true, {}
  rawset(tail, "GetWidth", function() return w end)
  rawset(tail, "IsShown", function() return shown end)
  rawset(tail, "HookScript", function(_, name, fn) hooks[name] = fn end)
  local W = m0.LibStub("LibKa0s-Widgets-1.0")
  local box = W.SaveBox(m0.UIParent, 200, { tail = tail })
  local bare = W.SaveBox(m0.UIParent, 200, {})
  assertEqual(box.tail, tail)
  assertEqual(box.__sbInsets[2] - bare.__sbInsets[2], 30)
  local calls = box.__sbInsetCalls
  hooks.OnSizeChanged(tail)
  assertEqual(box.__sbInsetCalls, calls, "nothing moved")
  shown = false
  hooks.OnHide(tail)
  assertEqual(box.__sbInsets[2], bare.__sbInsets[2])
end)
