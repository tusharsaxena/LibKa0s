-- tests/test_options_savebox.lua — a `dialogControl = "EditBox"` row is a save box (OptionsSaveBox.lua,
-- OptionsWidgets minor 50, v1.151.0; Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES/00_SPEC.md):
-- its states, what a refresh and a redraw do to unsaved text, where that text may come back, and what
-- a release leaves on AceGUI's pooled widget. `O.SaveBox` is tests/test_options_savebox_host.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local B = dofile("tests/fixture_save_box_options.lua")
local X = B.X

local NAME = { path = "container.name", type = "string", dialogControl = "EditBox", label = "Name" }

--- `row` with `more` over it.
local function with(row, more)
  local out = {}
  for k, v in pairs(row) do out[k] = v end
  for k, v in pairs(more) do out[k] = v end
  return out
end

test("save box row: Enter and the Save button store, and nothing else does", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  h.state(w, "saved")
  X.type(w.editbox, "new")
  h.state(w, "unsaved")
  w.editbox:ClearFocus()
  h.refresh()
  assertEqual(h.db.container.name, "old")
  X.press(w.editbox, "Enter")
  assertEqual(h.db.container.name, "new")
  h.state(w, "justSaved")
  X.wait(h.m)
  h.state(w, "saved")
  X.type(w.editbox, "newer")
  h.click(w)
  assertEqual(h.db.container.name, "newer")
end)

test("save box row: a refresh keeps unsaved text, and moves the stored one", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "draft")
  h.db.container.name = "changed elsewhere"
  h.refresh()
  assertEqual(w:GetText(), "draft")
  X.press(w.editbox, "Escape")
  h.refresh()
  assertEqual(w:GetText(), "changed elsewhere")
  h.state(w, "saved")
end)

test("save box row: unsaved text comes back on a redraw, and only for the instance it was typed for", function()
  local h = B.host({ container = { name = "one" } })
  local one, two = h.db.container, { name = "two" }
  X.type(h.draw(NAME).editbox, "draft")
  local w = h.redraw(NAME)
  assertEqual(w:GetText(), "draft")
  h.state(w, "unsaved")
  h.db.container = two
  h.refresh()
  assertEqual(w:GetText(), "two", "a refresh onto another container")
  h.state(w, "saved")
  w = h.redraw(NAME)
  assertEqual(w:GetText(), "two", "and a redraw on it")
  h.db.container = one
  assertEqual(h.redraw(NAME):GetText(), "draft")
end)

test("save box row: where the instance cannot be told, a redraw drops the text", function()
  local h = B.host({ top = "one" })
  local row = { path = "top", type = "string", dialogControl = "EditBox", label = "Top" }
  local w = h.draw(row)
  X.type(w.editbox, "draft")
  h.refresh()
  assertEqual(w:GetText(), "draft", "a refresh keeps it")
  assertEqual(h.redraw(row):GetText(), "one")
end)

test("save box row: draftKey says what a path-less row is for", function()
  local h, band = B.host({}), "a"
  local values = { a = "A", b = "B" }
  local row = { type = "string", dialogControl = "EditBox", label = "Label",
    draftKey = function() return band end,
    get = function() return values[band] end, set = function(v) values[band] = v end }
  X.type(h.draw(row).editbox, "draft")
  band = "b"
  assertEqual(h.redraw(row):GetText(), "B")
  band = "a"
  local w = h.redraw(row)
  assertEqual(w:GetText(), "draft")
  X.press(w.editbox, "Enter")
  assertEqual(values.a, "draft"); assertEqual(values.b, "B")
end)

test("save box row: a path-less row whose stored value moved drops its text", function()
  local h, value = B.host({}), "a"
  local w = h.draw({ type = "string", dialogControl = "EditBox", label = "Label",
    get = function() return value end, set = function(v) value = v end })
  X.type(w.editbox, "draft")
  value = "b"
  h.refresh()
  assertEqual(w:GetText(), "b")
end)

test("save box row: a write the host refuses, or the combat lock does, stays unsaved", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  h.veto = true
  X.type(w.editbox, "bad")
  X.press(w.editbox, "Enter")
  h.state(w, "unsaved")
  assertEqual(w:GetText(), "bad")
  h.veto = false
  h.O.__combatRefused = function() return true end
  X.press(w.editbox, "Enter")
  h.state(w, "unsaved")
  assertEqual(h.db.container.name, "old")
end)

test("save box row: a value the host tidies is shown as stored, and text goes to it untrimmed", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  local got
  h.tidy = function(v) got = v; return v:upper() end
  X.type(w.editbox, " new ")
  X.press(w.editbox, "Enter")
  assertEqual(got, " new ")
  assertEqual(w:GetText(), " NEW ")
  h.state(w, "justSaved")
end)

test("save box row: a save that redraws the page shows the green on the new box, and no draft", function()
  local h = B.host({ container = { name = "old" } })
  local w, again = h.draw(NAME)
  h.tidy = function(v)
    h.after = function() again = h.redraw(NAME) end
    return v .. "!"
  end
  X.type(w.editbox, "new")
  X.press(w.editbox, "Enter")
  assertEqual(again:GetText(), "new!")
  h.state(again, "justSaved")
  X.wait(h.m)
  h.state(again, "saved")
end)

test("save box row: Escape puts the stored text back", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "new")
  X.press(w.editbox, "Escape")
  assertEqual(w:GetText(), "old")
  assertFalse(w.editbox:HasFocus())
  h.state(w, "saved")
end)

test("save box row: a name dropped on the box is typed, not stored", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  h.m.GetCursorInfo = function() return "item", 1, "Linen Cloth" end
  X.fire(w.editbox, "OnReceiveDrag")
  assertEqual(h.db.container.name, "old")
  assertEqual(w:GetText(), "Linen Cloth")
  h.state(w, "unsaved")
  h.m.GetCursorInfo = function() end
  X.press(w.editbox, "Enter")
  assertEqual(h.db.container.name, "Linen Cloth")
end)

test("save box row: our insets stand after each thing AceGUI resets them on", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  local want = w.editbox.__sbInsets[2]
  assertTrue(want > 20)
  w:SetText("host"); assertEqual(w.editbox.__sbInsets[2], want)
  X.press(w.editbox, "Enter"); assertEqual(w.editbox.__sbInsets[2], want)
  X.type(w.editbox, "x"); assertEqual(w.editbox.__sbInsets[2], want)
  assertFalse(w.button:IsShown(), "AceGUI's Okay button stays away")
  h.state(w, "unsaved")
  w.editbox:__refire()
  h.state(w, "unsaved")
  assertFalse(w.editbox:__refire(), "a re-fire sets no insets of its own")
end)

test("save box row: a disabled row's button is off", function()
  local h = B.host({ container = { name = "old", off = true } })
  local row = { path = NAME.path, type = "string", dialogControl = "EditBox", label = "Name",
                disabledIf = "container.off" }
  local w = h.draw(row)
  local face = h.face(w)
  assertTrue(face.disabled)
  X.type(w.editbox, "new")
  h.click(w)
  assertEqual(h.db.container.name, "old")
  h.db.container.off = false
  h.refresh()
  assertNil(face.disabled)
  h.click(w)
  assertEqual(h.db.container.name, "new")
end)

test("save box row: the button works on a widget whose last use was disabled", function()
  local h = B.host({ container = { name = "old", off = true } })
  local w = h.draw(with(NAME, { disabledIf = "container.off" }))
  local mouse
  rawset(h.face(w).save, "EnableMouse", function(_, on) mouse = on end)
  assertEqual(h.redraw(NAME), w, "the pooled widget")
  assertTrue(mouse)
end)

test("save box row: a release takes everything off, and the next owner's widget is AceGUI's", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "draft")
  local face = h.face(w)
  h.release()
  assertFalse(face.save:IsShown()); assertFalse(face.edge:IsShown())
  assertFalse(w.disablebutton)
  assertEqual(w.editbox.__sbInsets[2], 0, "AceGUI's own insets")
  local other = h.ace:Create("EditBox")
  assertEqual(other, w, "the pooled widget")
  local fired
  other:SetCallback("OnEnterPressed", function(_, _, v) fired = v end)
  X.type(other.editbox, "theirs")
  assertTrue(other.button:IsShown(), "their Okay button works")
  assertEqual(other.editbox.__sbInsets[2], 20)
  X.press(other.editbox, "Escape")
  assertEqual(other:GetText(), "theirs", "and Escape reverts nothing")
  X.press(other.editbox, "Enter")
  assertEqual(fired, "theirs")
  assertNil(h.O.SaveBoxState(other))
  assertFalse(face.edge:IsShown())
  assertEqual(h.db.container.name, "old")
end)

test("save box row: the page's Defaults and the full reset forget unsaved text", function()
  local h = B.host({ container = { name = "old" } })
  local row = with(NAME, { default = "old" })
  local w = h.draw(row)
  X.type(w.editbox, "draft")
  h.rows = { row }
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(w:GetText(), "old")
  X.type(w.editbox, "draft")
  h.release()
  h.O.RestoreAllDefaults()
  assertEqual(h.draw(row):GetText(), "old")
end)

test("save box row: the state edge wins over the skin's focus paint and outlives a skin switch", function()
  local h = B.host({ container = { name = "old" } }, "obsidian")
  local w = h.draw(NAME)
  local face = h.face(w)
  X.type(w.editbox, "draft")
  assertTrue(face.edge:IsShown())
  w.editbox:ClearFocus()
  assertTrue(face.edge:IsShown())
  h.Skin:SetChoice(B.OWNER, "ka0s", "ka0s")
  assertTrue(face.edge:IsShown())
  assertEqual(B.F.rgba({ face.lines[1]:GetVertexColor() }), B.F.rgba(B.F.tok(h.Skin, "ka0s", "sem.warn")))
end)

test("save box row: without the Widgets major a row stores on Enter as it did", function()
  local h = B.host({ container = { name = "old" } }, nil, true)
  local w = h.draw(NAME)
  X.type(w.editbox, "new")
  assertNil(h.O.SaveBoxState(w))
  X.press(w.editbox, "Enter")
  assertEqual(h.db.container.name, "new")
end)

test("save box row: a write tidied to what was stored is saved when the host's set says it took", function()
  local h = B.host({ container = { name = "12, 13" } })
  local w = h.draw(NAME)
  h.tidy = function() return "12, 13" end
  X.type(w.editbox, "12,13,")
  X.press(w.editbox, "Enter")
  h.state(w, "unsaved", "a host that answers nothing: the value never moved")
  h.answer = true
  X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), "12, 13")
  h.state(w, "justSaved")
end)

test("save box row: a change of spaces alone the combat lock or the host refuses is kept", function()
  local h = B.host({ container = { name = "-" } })
  local w = h.draw(NAME)
  h.O.__combatRefused = function() return true end
  X.type(w.editbox, " - ")
  X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), " - ")
  h.state(w, "unsaved")
  h.O.__combatRefused = nil
  h.veto, h.answer = true, false
  X.press(w.editbox, "Enter")
  assertEqual(w:GetText(), " - ")
  h.state(w, "unsaved")
end)

test("save box row: a refused write that draws the page again keeps the text in the new box", function()
  local h = B.host({ container = { name = "old" } })
  local w, again = h.draw(NAME)
  h.tidy = function()
    again = h.redraw(NAME)
    return "old"
  end
  X.type(w.editbox, "bad")
  X.press(w.editbox, "Enter")
  assertEqual(again:GetText(), "bad")
  h.state(again, "unsaved")
end)

test("save box row: text typed just before the page is drawn again comes back", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "ne")
  w.editbox.__sbText = "new"   -- the client fires OnTextChanged later
  assertEqual(h.redraw(NAME):GetText(), "new")
end)

test("save box row: Defaults forgets the text of a row the host rebuilds on each ask", function()
  local h = B.host({ top = "old" })
  local function build()
    return { path = "top", type = "string", dialogControl = "EditBox", label = "Top", default = "old" }
  end
  local w = h.draw(build())
  X.type(w.editbox, "draft")
  h.rows = { build() }
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(w:GetText(), "old")
end)

test("save box row: a number, false, nil and a text cut by the box's letters all open as stored", function()
  local row = { path = "container.name", type = "string", dialogControl = "EditBox", label = "Name", maxLetters = 4 }
  for _, case in ipairs({ { 12, "12", "saved" }, { false, "", "empty" }, { nil, "", "empty" },
                          { "longer", "long", "saved" }, { "a  ", "a  ", "saved" } }) do
    local h = B.host({ container = { name = case[1] } })
    local w = h.draw(row)
    X.fire(w.editbox, "OnTextChanged", false)
    h.refresh()
    assertEqual(w:GetText(), case[2])
    h.state(w, case[3])
    X.press(w.editbox, "Enter")
    assertEqual(h.db.container.name, case[1], "and Enter writes nothing")
  end
end)

test("save box row: the green seconds ending after a release touch nothing on the next owner's widget", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  h.release()
  local other = h.ace:Create("EditBox")
  assertEqual(other, w)
  X.type(other.editbox, "theirs")
  X.wait(h.m)
  X.fire(other.editbox, "OnTextChanged", false)
  assertEqual(other:GetText(), "theirs")
  assertFalse(h.face(w).edge:IsShown()); assertFalse(h.face(w).save:IsShown())
end)

test("save box row: refreshing a page repaints no box that did not change", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "draft")
  local paints, label = 0, h.face(w).label
  local set = label.SetText
  rawset(label, "SetText", function(...) paints = paints + 1; return set(...) end)
  h.refresh(); h.refresh()
  assertEqual(paints, 0)
end)

-- ── v1.151.1 ─────────────────────────────────────────────────────────────────────────────────

test("save box row: a page drawn again on the frame after a save keeps the green for the time left", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  w = h.redraw(NAME)
  h.state(w, "justSaved")
  assertTrue(h.face(w).edge:IsShown())
  w = h.redraw(NAME)
  h.state(w, "justSaved", "and once more")
  assertEqual(#h.m.__timers, 1, "the save's own two seconds, not two more")
  X.wait(h.m)
  h.state(w, "saved")
  assertFalse(h.face(w).edge:IsShown())
  h.state(h.redraw(NAME), "saved", "and a later draw is not green")
end)

test("save box row: the green goes to no other subject, and to no other text", function()
  local h = B.host({ container = { name = "old" } })
  local one = h.db.container
  local w = h.draw(NAME)
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  h.db.container = { name = "new" }
  w = h.redraw(NAME)
  h.state(w, "saved", "another container of the same name")
  h.db.container = one
  h.refresh()
  h.state(w, "justSaved", "back on the one that was saved")
  one.name = "changed elsewhere"
  h.state(h.redraw(NAME), "saved", "a text nobody just saved")
end)

test("save box row: draftKey carries the green of a path-less row; with no place it goes", function()
  for _, case in ipairs({ { "band", "justSaved" }, { nil, "saved" } }) do
    local h, value = B.host({}), "a"
    local row = { type = "string", dialogControl = "EditBox", label = "Label", draftKey = case[1],
      get = function() return value end, set = function(v) value = v end }
    local w = h.draw(row)
    X.type(w.editbox, "b"); X.press(w.editbox, "Enter")
    h.state(h.redraw(row), case[2])
  end
end)

test("save box row: text typed or taken back after the save ends the green on the next draw too", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  X.type(w.editbox, "new"); X.press(w.editbox, "Enter")
  X.type(w.editbox, "newer")
  w = h.redraw(NAME)
  h.state(w, "unsaved")
  X.press(w.editbox, "Escape")
  h.state(h.redraw(NAME), "saved")
  w = h.widget
  X.type(w.editbox, "again"); X.press(w.editbox, "Enter")
  X.type(w.editbox, "agai"); X.type(w.editbox, "again")
  h.state(h.redraw(NAME), "saved", "typed away and back")
  w = h.widget
  X.type(w.editbox, "last"); X.press(w.editbox, "Enter")
  X.press(w.editbox, "Escape")
  h.state(h.redraw(NAME), "saved", "Escape on a green box")
end)

--- Two containers' name rows, each on a page of its own and both alive (a kept tab body).
local function twoPads(row)
  local h = B.host({ container = { name = "one" } })
  local one, two = h.db.container, { name = "two" }
  local first = h.draw(row)
  X.type(first.editbox, "first draft")
  h.db.container = two
  local second = h.draw(row)
  X.type(second.editbox, "second draft")
  h.rows = { row }
  return h, first, second, one
end

test("save box row: Defaults forgets a row's text for the subject it reset and no other", function()
  local row = with(NAME, { default = "Name" })
  local h, first, second, one = twoPads(row)
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(second:GetText(), "Name")
  h.state(second, "saved")
  assertEqual(first:GetText(), "first draft")
  h.state(first, "unsaved")
  h.db.container = one
  assertEqual(h.redraw(row):GetText(), "first draft")
  h.release()
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(h.draw(row):GetText(), "Name", "its box off the screen")
end)

test("save box row: Defaults keeps the text of a row it did not write", function()
  -- no default and nothing moved; a host that answers false; one that answers true wrote it
  local h, _, second = twoPads(NAME)
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(second:GetText(), "second draft")
  h.state(second, "unsaved")
  h.rows = { with(NAME, { default = "Name" }) }
  h.resets = function() return false end
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(second:GetText(), "second draft")
  h.rows = { NAME }
  h.resets = function() return true end
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(second:GetText(), "two")
end)

test("save box row: Defaults over a table the reset replaces forgets what was typed on the old one", function()
  local row = with(NAME, { default = "Name" })
  local h = B.host({ container = { name = "old" } })
  local w, old = h.draw(row), h.db.container
  X.type(w.editbox, "draft")
  h.rows = { row }
  h.resets = function() h.db.container = { name = "Name" } end
  h.O.RestoreDefaults("page", h.ctx)
  assertEqual(w:GetText(), "Name")
  h.db.container = old
  assertEqual(h.redraw(row):GetText(), "old")
end)

test("O.DropSaveDrafts: with rows, only what was typed for the subject on screen; with none, everything", function()
  local h, first, second, one = twoPads(NAME)
  h.O.DropSaveDrafts({ NAME })
  assertEqual(second:GetText(), "two")
  assertEqual(first:GetText(), "first draft")
  h.O.DropSaveDrafts()
  assertEqual(first:GetText(), "one")
  h.db.container = one
  assertEqual(h.redraw(NAME):GetText(), "one")
end)

test("O.DropSaveDrafts: text typed after it is kept through the next refresh, and a green is forgotten", function()
  local h = B.host({ container = { name = "old" } })
  local w = h.draw(NAME)
  h.O.DropSaveDrafts()
  X.type(w.editbox, "draft")
  h.refresh()
  assertEqual(w:GetText(), "draft")
  X.press(w.editbox, "Enter")
  h.release()
  h.O.DropSaveDrafts()
  h.state(h.draw(NAME), "saved")
end)

test("save box row: `saveBox = false` is AceGUI's plain box", function()
  local h = B.host({ container = { name = "old" } })
  local row = with(NAME, { saveBox = false })
  local w = h.draw(row)
  assertNil(h.O.SaveBoxState(w))
  assertNil(rawget(w.editbox, "__lkSaveBox"))
  X.type(w.editbox, "new")
  assertTrue(w.button:IsShown(), "AceGUI's own Okay button")
  assertEqual(h.db.container.name, "old")
  X.press(w.editbox, "Enter")
  assertEqual(h.db.container.name, "new")
  h.db.container.name = "moved"
  h.refresh()
  assertEqual(w:GetText(), "moved")
  X.type(w.editbox, "typed")
  h.refresh()
  assertEqual(w:GetText(), "moved", "a refresh reads the draft editor's value again, as it always did")
end)

test("save box row: a refresh that changes nothing makes no garbage, saved or unsaved", function()
  local h = B.host({ container = { name = " old " } })
  local container = h.db.container
  h.get = function(path) if path == "container" then return container end return container.name end
  for _, row in ipairs({ NAME, { type = "string", dialogControl = "EditBox", label = "Label", draftKey = "band",
                                 get = function() return "stored" end, set = function() end } }) do
    local w = h.draw(row)
    assertEqual(X.garbage(h.refresh), 0, "saved")
    X.type(w.editbox, "a draft ")
    assertEqual(X.garbage(h.refresh), 0, "unsaved")
    h.release()
  end
end)
