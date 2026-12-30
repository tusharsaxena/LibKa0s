-- tests/test_options_savebox_host.lua — `O.SaveBox`, `O.SaveBoxState` and `O.DropSaveDrafts`
-- (OptionsSaveBox.lua, v1.151.0): the save box on an AceGUI EditBox a host made itself.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local B = dofile("tests/fixture_save_box_options.lua")
local X = B.X

--- A host box over `h.value`. Answers the widget and its opts.
local function box(h, opts)
  opts.stored = opts.stored or (not opts.add and function() return h.value end) or nil
  opts.onSave = opts.onSave or function(text) h.value = text end
  local w = h.O.AceGUI:Create("EditBox")
  assertEqual(h.O.SaveBox(w, opts), w)
  return w, opts
end

test("O.SaveBox: shows the stored text, stores it trimmed, and tells the host each state", function()
  local h, states = B.host({}), {}
  h.value = "old"
  local w = box(h, { onState = function(s) states[#states + 1] = s end })
  assertEqual(w:GetText(), "old")
  states = {}
  X.type(w.editbox, "  new ")
  X.press(w.editbox, "Enter")
  X.wait(h.m)
  assertEqual(h.value, "new"); assertEqual(w:GetText(), "new")
  assertEqual(table.concat(states, ","), "unsaved,justSaved,saved")
end)

test("O.SaveBox: called again on a refresh, it keeps unsaved text and moves the stored one", function()
  local h = B.host({})
  h.value = "old"
  local w, opts = box(h, {})
  X.type(w.editbox, "draft")
  h.O.SaveBox(w, opts)
  assertEqual(w:GetText(), "draft")
  X.press(w.editbox, "Escape")
  h.value = "moved"
  h.O.SaveBox(w, opts)
  assertEqual(w:GetText(), "moved")
  -- the opts of the last call are the ones that store
  h.O.SaveBox(w, { stored = opts.stored, onSave = function(text) h.value = text .. "!" end })
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), "new!")
end)

test("O.SaveBox: draftKey brings unsaved text back for that key alone; without one it is dropped", function()
  local h = B.host({})
  h.value = "old"
  local w = box(h, { draftKey = "tags:1" })
  X.type(w.editbox, "draft")
  h.O.AceGUI:Release(w)
  w = box(h, { draftKey = "tags:2" })
  assertEqual(w:GetText(), "old")
  h.O.AceGUI:Release(w)
  w = box(h, { draftKey = "tags:1" })
  assertEqual(w:GetText(), "draft")
  X.press(w.editbox, "Escape")
  h.O.AceGUI:Release(w)
  w = box(h, {})
  X.type(w.editbox, "loose")
  h.O.AceGUI:Release(w)
  assertEqual(box(h, {}):GetText(), "old")
end)

test("O.SaveBox: another draftKey on the same widget leaves the first one's text behind", function()
  local h = B.host({})
  h.value = "old"
  local w, opts = box(h, { draftKey = "1" })
  X.type(w.editbox, "draft")
  opts.draftKey = "2"
  h.O.SaveBox(w, opts)
  assertEqual(w:GetText(), "old")
end)

test("O.SaveBox: an add box empties when stored; one refused keeps its text", function()
  local h, added, ok = B.host({}), {}, true
  local w = box(h, { add = true, word = "Add", onSave = function(text)
    if not ok then return false end
    added[#added + 1] = text
  end })
  h.state(w, "empty")
  assertEqual(h.face(w).label:GetText(), "Add")
  X.type(w.editbox, "tag")
  h.click(w)
  assertEqual(added[1], "tag"); assertEqual(w:GetText(), "")
  h.state(w, "justSaved")
  ok = false
  X.type(w.editbox, "bad"); X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), "bad")
  h.state(w, "unsaved")
end)

test("O.SaveBox: the settings combat lock refuses; a box in the host's own window is not under it", function()
  local h = B.host({})
  h.value = "old"
  h.O.__combatRefused = function() return true end
  local w = box(h, {})
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  h.state(w, "unsaved")
  assertEqual(h.value, "old")
  local mine = box(h, { panel = false })
  X.type(mine.editbox, "new"); X.press(mine.editbox, "Enter")
  assertEqual(h.value, "new")
end)

test("O.SaveBox: a widget with no edit frame, a host's test fake, still stores on Enter", function()
  local h = B.host({})
  h.value = "old"
  local cb
  local fake = { SetText = function(self, t) self.text = t end,
                 SetCallback = function(_, _, fn) cb = fn end }
  assertEqual(h.O.SaveBox(fake, { onSave = function(t) h.value = t end, stored = function() return h.value end }), fake)
  assertEqual(fake.text, "old")
  cb(fake, "OnEnterPressed", " new ")
  assertEqual(h.value, "new"); assertEqual(fake.text, "new")
  assertNil(h.O.SaveBoxState(fake))
end)

test("O.SaveBox: nothing without a widget or an onSave", function()
  local h = B.host({})
  assertNil(h.O.SaveBox(nil, { onSave = function() end }))
  assertNil(h.O.SaveBox(h.ace:Create("EditBox"), {}))
end)

test("O.DropSaveDrafts: puts the stored text back on screen and forgets the rest", function()
  local h = B.host({})
  h.value = "old"
  local w = box(h, { draftKey = "gone" })
  X.type(w.editbox, "draft")
  h.O.AceGUI:Release(w)
  local shown = box(h, { draftKey = "shown" })
  X.type(shown.editbox, "draft")
  h.O.DropSaveDrafts()
  assertEqual(shown:GetText(), "old")
  h.O.AceGUI:Release(shown)
  assertEqual(box(h, { draftKey = "gone" }):GetText(), "old")
  assertTrue(h.O.SaveBoxState(shown) ~= "unsaved")
  assertFalse(h.face(shown).edge:IsShown())
end)

test("O.SaveBox: an add box whose save draws the page again is empty there, not holding what was added", function()
  local h, w, again = B.host({}), nil, nil
  local added = {}
  local opts = { add = true, draftKey = "add" }
  opts.onSave = function(text)
    added[#added + 1] = text
    h.O.AceGUI:Release(w)
    again = box(h, { add = true, draftKey = "add", onSave = function() end })
  end
  w = box(h, opts)
  X.type(w.editbox, "tag"); X.press(w.editbox, "Enter")
  assertEqual(#added, 1)
  assertEqual(again:GetText(), "")
  h.state(again, "justSaved")
end)

test("O.SaveBox: an onSave that leaves the stored text alone refused it, unless it answers true", function()
  local h, answer = B.host({}), nil
  h.value = "old"
  local w = box(h, { onSave = function() return answer end })
  X.type(w.editbox, "bad"); X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), "bad")
  h.state(w, "unsaved")
  answer = true
  X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), "old")
  h.state(w, "justSaved")
end)

test("O.SaveBox: text typed with no draftKey does not come back after a spell with one", function()
  local h = B.host({})
  h.value = "old"
  local w, opts = box(h, {})
  X.type(w.editbox, "loose")
  opts.draftKey = "1"
  h.O.SaveBox(w, opts)
  opts.draftKey = nil
  h.O.SaveBox(w, opts)
  assertEqual(w:GetText(), "old")
end)

-- ── v1.151.1 ─────────────────────────────────────────────────────────────────────────────────

test("O.SaveBox: a box made again on the frame after a save keeps the green, for its draftKey alone", function()
  local h = B.host({})
  h.value = "old"
  local w = box(h, { draftKey = "1" })
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  h.O.AceGUI:Release(w)
  local other = box(h, { draftKey = "2" })
  h.state(other, "saved")
  h.O.AceGUI:Release(other)
  w = box(h, { draftKey = "1" })
  h.state(w, "justSaved")
  X.wait(h.m)
  h.state(w, "saved")
end)

test("O.SaveBox: an add box made again on the frame after an add is empty and green", function()
  local h = B.host({})
  local function add() return box(h, { add = true, draftKey = "add", onSave = function() end }) end
  local w = add()
  X.type(w.editbox, "tag"); X.press(w.editbox, "Enter")
  h.O.AceGUI:Release(w)
  w = add()
  assertEqual(w:GetText(), "")
  h.state(w, "justSaved")
end)

test("O.SaveBox: a save that lets the box go and refuses by leaving the text alone keeps it", function()
  local h, w = B.host({}), nil
  h.value = "old"
  w = box(h, { draftKey = "1", onSave = function() h.O.AceGUI:Release(w) end })
  X.type(w.editbox, "bad"); X.press(w.editbox, "Enter")
  w = box(h, { draftKey = "1" })
  assertEqual(w:GetText(), "bad")
  h.state(w, "unsaved")
end)

test("O.SaveBox: called again with nothing changed it makes no garbage, saved, unsaved or on a fake", function()
  local h = B.host({})
  h.value = "stored"
  local kept
  local fake = { SetText = function(self, t) self.text = t end, SetCallback = function(_, _, fn) kept = fn end }
  for _, key in ipairs({ false, "key" }) do
    local w, opts = box(h, { draftKey = key or nil })
    local function again() h.O.SaveBox(w, opts) end
    assertEqual(X.garbage(again), 0, "saved")
    X.type(w.editbox, "draft ")
    assertEqual(X.garbage(again), 0, "unsaved")
  end
  local opts = { stored = function() return h.value end, onSave = function(t) h.value = t end }
  h.O.SaveBox(fake, opts)
  assertEqual(X.garbage(function() h.O.SaveBox(fake, opts) end), 0, "a widget with no edit frame")
  -- the opts of the last call are the ones that count
  h.O.SaveBox(fake, { onSave = function(t) h.other = t end })
  kept(fake, "OnEnterPressed", "x")
  assertEqual(h.other, "x"); assertEqual(h.value, "stored")
end)
