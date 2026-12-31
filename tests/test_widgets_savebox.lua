-- tests/test_widgets_savebox.lua — LibKa0s-Widgets-1.0's save box (WidgetsSaveBox.lua, v1.151.0):
-- `W.SaveBox`, SaveBoxBind, SaveBoxState, SaveBoxSubmit and SaveBoxRevert, and the one state machine
-- under them, against the rule in Ka0sAddonsCommonTasks docs/2026-12-31-SAVE_BOXES/00_SPEC.md.
-- What it looks like is tests/test_widgets_savebox_skin.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")
local X = dofile("tests/fixture_save_box.lua")

local FILES = { "Core", "CorePixel", "Widgets", "WidgetsDropdown", "WidgetsSaveBox" }

--- A box over a one-value store. Answers box, W, m and a record of what the host heard.
local function make(opts, stored, key)
  local m = X.install((F.env({ files = FILES })))
  local W = m.LibStub("LibKa0s-Widgets-1.0")
  local rec = { saved = {}, states = {}, escapes = 0 }
  opts = opts or {}
  opts.onSave = opts.onSave or function(text) rec.saved[#rec.saved + 1] = text end
  opts.onState = function(state) rec.states[#rec.states + 1] = state end
  local box = W.SaveBox(m.UIParent, 200, opts)
  if stored ~= nil or key ~= nil then W.SaveBoxBind(box, key, stored) end
  rec.states = {}
  return box, W, m, rec
end

local function state(W, box, want, why) assertEqual(W.SaveBoxState(box), want, why) end

test("save box: the four states, each heard once", function()
  local box, W, m, rec = make()
  state(W, box, "empty")
  X.type(box, "h"); X.type(box, "hi")
  state(W, box, "unsaved")
  X.press(box, "Enter")
  state(W, box, "justSaved")
  X.wait(m)
  state(W, box, "saved", "the green seconds end")
  assertEqual(table.concat(rec.states, ","), "unsaved,justSaved,saved")
  assertEqual(table.concat(rec.saved, ","), "hi")
end)

test("save box: a bound stored text is saved, and none is empty", function()
  local box, W = make(nil, "old", "ann")
  state(W, box, "saved")
  assertEqual(box:GetText(), "old")
  W.SaveBoxBind(box, "bob", nil)
  state(W, box, "empty")
  assertEqual(box:GetText(), "")
end)

test("save box: a click on the button stores, and the text is trimmed", function()
  local box, W, _, rec = make()
  X.type(box, "  hi  ")
  box.save:GetScript("OnClick")(box.save)
  assertEqual(rec.saved[1], "hi")
  assertEqual(box:GetText(), "hi")
  state(W, box, "justSaved")
  assertFalse(box:HasFocus(), "and lets go of the keys")
end)

test("save box: letting go of the keys, hiding and repainting store nothing and keep the text", function()
  local box, W, _, rec = make(nil, "old", "ann")
  X.type(box, "new")
  box:ClearFocus()
  box:Hide(); box:Show()
  W.SaveBoxBind(box, "ann", "old")
  assertEqual(box:GetText(), "new")
  state(W, box, "unsaved")
  assertEqual(#rec.saved, 0)
end)

test("save box: a repaint never strips the space being typed", function()
  local box, W = make(nil, "old", "ann")
  X.type(box, "old ")
  W.SaveBoxBind(box, "ann", "old")
  assertEqual(box:GetText(), "old ")
  state(W, box, "saved", "spaces around it are no change")
end)

test("save box: another key never shows or stores the old key's draft, and brings its own back", function()
  local box, W, _, rec = make({ drafts = {} }, "a", "ann")
  X.type(box, "ann draft")
  W.SaveBoxBind(box, "bob", "b")
  assertEqual(box:GetText(), "b")
  state(W, box, "saved")
  assertFalse(W.SaveBoxSubmit(box))
  assertEqual(#rec.saved, 0)
  W.SaveBoxBind(box, "ann", "a")
  assertEqual(box:GetText(), "ann draft")
  state(W, box, "unsaved")
end)

test("save box: a draft with no key, and one typed for a key, never cross to an unkeyed box", function()
  local box, W = make({ drafts = {} })
  X.type(box, "loose")
  W.SaveBoxBind(box, "ann", "")
  assertEqual(box:GetText(), "")
  X.type(box, "for ann")
  W.SaveBoxBind(box, nil, "")
  assertEqual(box:GetText(), "", "neither ann's nor the older loose one")
  state(W, box, "empty")
end)

test("save box: two boxes on one drafts table share a key's unsaved text", function()
  local drafts = {}
  local box, W, m = make({ drafts = drafts }, "a", "ann")
  X.type(box, "typed here")
  local other = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  W.SaveBoxBind(other, "ann", "a")
  assertEqual(other:GetText(), "typed here")
  assertTrue(W.SaveBoxSubmit(other))
  assertNil(drafts.ann)
  W.SaveBoxBind(box, "ann", "typed here")
  state(W, box, "saved")
end)

test("save box: the stored value moving under a draft leaves the draft; meeting it saves it", function()
  local box, W = make({ drafts = {} }, "a", "ann")
  X.type(box, "b")
  W.SaveBoxBind(box, "ann", "c")
  assertEqual(box:GetText(), "b")
  state(W, box, "unsaved")
  W.SaveBoxBind(box, "ann", "b")
  state(W, box, "saved")
  W.SaveBoxBind(box, "ann", "d")
  assertEqual(box:GetText(), "d", "no draft left, so the stored text follows")
end)

test("save box: a refused save stays, unsaved, with the keys", function()
  local box, W = make({ onSave = function() return false end }, "old", "ann")
  X.type(box, "bad")
  X.press(box, "Enter")
  assertEqual(box:GetText(), "bad")
  state(W, box, "unsaved")
  assertTrue(box:HasFocus())
  assertFalse(W.SaveBoxSubmit(box))
end)

test("save box: a save that raises stays unsaved, and the error is not swallowed", function()
  local box, W = make({ onSave = function() error("host broke", 0) end })
  X.type(box, "x")
  local ok, err = pcall(W.SaveBoxSubmit, box)
  assertFalse(ok)
  assertEqual(err, "host broke")
  state(W, box, "unsaved")
end)

test("save box: Escape puts the stored text back and lets go; Revert keeps the keys", function()
  local heard
  local box, W = make({ drafts = {}, onEscape = function(b) heard = b:GetText() end }, "old", "ann")
  X.type(box, "new")
  W.SaveBoxRevert(box)
  assertEqual(box:GetText(), "old")
  assertTrue(box:HasFocus())
  X.type(box, "new")
  X.press(box, "Escape")
  assertEqual(heard, "old", "heard after the text is back")
  assertFalse(box:HasFocus())
  W.SaveBoxBind(box, "ann", "old")
  state(W, box, "saved", "and no draft comes back")
end)

test("save box: emptying a stored text is a change, and saves as empty", function()
  local box, W, m, rec = make(nil, "old", "ann")
  X.type(box, "")
  state(W, box, "unsaved")
  X.press(box, "Enter")
  assertEqual(rec.saved[1], "")
  state(W, box, "justSaved")
  X.wait(m)
  state(W, box, "empty")
end)

test("save box: Enter with nothing to save stores nothing and lets go", function()
  local box, W, _, rec = make(nil, "old", "ann")
  box:SetFocus()
  X.press(box, "Enter")
  assertEqual(#rec.saved, 0)
  assertFalse(box:HasFocus())
  assertFalse(W.SaveBoxSubmit(box))
end)

test("save box: typing in the green seconds is unsaved at once, and the old timer changes nothing", function()
  local box, W, m = make()
  X.type(box, "one"); X.press(box, "Enter")
  X.type(box, "one more")
  state(W, box, "unsaved")
  X.press(box, "Enter")
  state(W, box, "justSaved")
  X.type(box, "x")
  X.wait(m)
  state(W, box, "unsaved")
end)

test("save box: typed away and back in the green seconds is saved, not green again", function()
  local box, W = make()
  X.type(box, "one"); X.press(box, "Enter")
  X.type(box, "one more"); X.type(box, "one")
  state(W, box, "saved")
end)

test("save box: the client's re-fire of the same text changes no state and sets no insets", function()
  local box, W, _, rec = make()
  X.type(box, "hi"); X.press(box, "Enter")
  rec.states = {}
  local calls = box.__sbInsetCalls
  box:__refire()
  X.fire(box, "OnTextChanged", false)
  state(W, box, "justSaved")
  assertEqual(#rec.states, 0)
  assertEqual(box.__sbInsetCalls, calls)
end)

test("save box: an add box is lit while it holds text, empties when stored, then is empty", function()
  local box, W, m, rec = make({ add = true, word = "Add" })
  state(W, box, "empty")
  X.type(box, "   ")
  state(W, box, "empty", "spaces are nothing to add")
  X.type(box, "tag")
  state(W, box, "unsaved")
  X.press(box, "Enter")
  assertEqual(rec.saved[1], "tag")
  assertEqual(box:GetText(), "")
  state(W, box, "justSaved")
  X.type(box, "next")
  state(W, box, "unsaved")
  X.press(box, "Enter")
  X.wait(m)
  state(W, box, "empty")
end)

test("save box: a host that repaints and tidies the text while it stores is shown what is stored", function()
  local box, W
  box, W = make({ onSave = function(text) W.SaveBoxBind(box, "ann", text:upper()) end }, "old", "ann")
  X.type(box, "new")
  assertTrue(W.SaveBoxSubmit(box))
  assertEqual(box:GetText(), "NEW")
  state(W, box, "justSaved")
end)

test("save box: a host that moves the box on while it stores leaves the next key alone", function()
  local box, W
  box, W = make({ drafts = {}, onSave = function() W.SaveBoxBind(box, "bob", "b") end }, "a", "ann")
  X.type(box, "new")
  assertTrue(W.SaveBoxSubmit(box))
  assertEqual(box:GetText(), "b")
  state(W, box, "saved")
  W.SaveBoxBind(box, "ann", "new")
  state(W, box, "justSaved", "ann's draft went with the save, and hers is the green")
end)

test("save box: a stored text longer than the box's letters is not a change", function()
  local box, W = make({ maxLetters = 3 }, "abcdef", "ann")
  assertEqual(box:GetText(), "abc")
  state(W, box, "saved")
  W.SaveBoxBind(box, "ann", "abcdef")
  state(W, box, "saved")
end)

test("save box: a secret text is never compared or stored, and a secret stored text reads as none", function()
  local box, W, m, rec = make({ drafts = {} }, "old", "ann")
  local secret = "s3cret"
  m.issecretvalue = function(v) return v == secret end
  X.type(box, secret)
  state(W, box, "empty")
  X.press(box, "Enter")
  assertEqual(#rec.saved, 0)
  W.SaveBoxBind(box, "ann", secret)
  assertEqual(box:GetText(), "")
end)

test("save box: a client with no timer goes straight to saved", function()
  local box, W, m = make()
  m.C_Timer = nil
  X.type(box, "hi")
  X.press(box, "Enter")
  state(W, box, "saved")
end)

test("save box: the calls answer nothing for a frame that is no save box", function()
  local _, W = make()
  assertNil(W.SaveBoxState({}))
  assertNil(W.SaveBoxState(nil))
  assertFalse(W.SaveBoxSubmit({}))
  W.SaveBoxBind(nil, "a", "b")
  W.SaveBoxRevert(nil)
end)

-- ── what the client and a busy host do (SB-LK-03) ────────────────────────────────────────────

test("save box: text whose OnTextChanged has not come yet is not lost to a repaint or another key", function()
  local box, W = make({ drafts = {} }, "a", "ann")
  X.type(box, "ab")
  box.__sbText = "abc"   -- the client fires OnTextChanged later
  W.SaveBoxBind(box, "ann", "a")
  assertEqual(box:GetText(), "abc")
  box.__sbText = "abcd"
  W.SaveBoxBind(box, "bob", "b")
  assertEqual(box:GetText(), "b")
  W.SaveBoxBind(box, "ann", "a")
  assertEqual(box:GetText(), "abcd")
end)

test("save box: a late re-fire of old text never overwrites a newer draft another box holds", function()
  local drafts = {}
  local box, W, m = make({ drafts = drafts }, "a", "ann")
  local other = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  X.type(box, "one")
  W.SaveBoxBind(other, "ann", "a")
  X.type(box, "one two")
  X.fire(other, "OnTextChanged", false)
  assertEqual(drafts.ann, "one two")
end)

test("save box: a repaint in place writes nothing over a draft the box had to cut", function()
  local drafts = {}
  local box, W, m = make({ drafts = drafts }, "a", "ann")
  X.type(box, "a long one")
  local short = W.SaveBox(m.UIParent, 100, { drafts = drafts, maxLetters = 3 })
  W.SaveBoxBind(short, "ann", "a")
  assertEqual(short:GetText(), "a l")
  local writes, set = 0, short.SetText
  rawset(short, "SetText", function(...) writes = writes + 1; return set(...) end)
  X.fire(short, "OnTextChanged", false)
  W.SaveBoxBind(short, "ann", "a")
  assertEqual(writes, 0, "the caret would jump on every paint")
  assertEqual(drafts.ann, "a long one")
end)

test("save box: a cut stored text gives way to a draft typed in another box", function()
  local drafts = {}
  local box, W, m = make({ drafts = drafts, maxLetters = 3 }, "abcdef", "ann")
  local other = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  W.SaveBoxBind(other, "ann", "abcdef")
  X.type(other, "xyz")
  W.SaveBoxBind(box, "ann", "abcdef")
  assertEqual(box:GetText(), "xyz")
end)

test("save box: a box painted while the host stores a tidied text never shows the draft again", function()
  local drafts, W, other = {}, nil, nil
  local box, w, m = make({ drafts = drafts, onSave = function(text)
    W.SaveBoxBind(other, "ann", text:upper())
  end }, "old", "ann")
  W = w
  other = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  W.SaveBoxBind(other, "ann", "old")
  X.type(box, "new")
  assertTrue(W.SaveBoxSubmit(box))
  assertEqual(other:GetText(), "NEW")
  state(W, other, "saved")
end)

test("save box: a host that paints the old text back while it saves refused it, unless it answers true", function()
  local box, W, answer
  box, W = make({ drafts = {}, onSave = function()
    W.SaveBoxBind(box, "ann", "old")
    return answer
  end }, "old", "ann")
  X.type(box, "bad!")
  assertFalse(W.SaveBoxSubmit(box))
  assertEqual(box:GetText(), "bad!")
  state(W, box, "unsaved")
  W.SaveBoxBind(box, "ann", "old")
  assertEqual(box:GetText(), "bad!", "and a repaint keeps it")
  answer = true
  assertTrue(W.SaveBoxSubmit(box), "tidied to what was stored")
  assertEqual(box:GetText(), "old")
  state(W, box, "justSaved")
end)

test("save box: an add box a host repaints while it adds still empties", function()
  local box, W
  box, W = make({ add = true, onSave = function() W.SaveBoxBind(box, "ann", nil) end }, nil, "ann")
  X.type(box, "tag")
  assertTrue(W.SaveBoxSubmit(box))
  assertEqual(box:GetText(), "")
end)

test("save box: text typed for one unreadable key never shows for another", function()
  local box, W, m = make({ drafts = {} })
  m.issecretvalue = function(v) return v == "hidden one" or v == "hidden two" end
  W.SaveBoxBind(box, "hidden one", "")
  X.type(box, "for one")
  W.SaveBoxBind(box, "hidden two", "")
  assertEqual(box:GetText(), "")
end)

test("save box: a paint of the same key makes no table", function()
  local box, W = make({ drafts = {} }, "a", "ann")
  X.type(box, "draft")
  collectgarbage(); collectgarbage("stop")
  W.SaveBoxBind(box, "ann", "a")
  local before = collectgarbage("count")
  for _ = 1, 200 do W.SaveBoxBind(box, "ann", "a") end
  local grew = collectgarbage("count") - before
  collectgarbage("restart")
  assertTrue(grew < 2, "200 paints left " .. grew .. " KB")
end)

test("save box: a box moved to another key lets go of the keys, so typing never runs on into it", function()
  local box, W = make({ drafts = {} }, "a", "ann")
  X.type(box, "ab")
  W.SaveBoxBind(box, "ann", "a")
  assertTrue(box:HasFocus(), "a repaint keeps them")
  W.SaveBoxBind(box, "bob", "b")
  assertFalse(box:HasFocus())
  box, W = make({ onSave = function() W.SaveBoxBind(box, "bob", "b") end }, "a", "ann")
  X.type(box, "new")
  X.press(box, "Enter")
  assertFalse(box:HasFocus(), "nor after a save that moved it")
end)

-- ── v1.151.1 ─────────────────────────────────────────────────────────────────────────────────

test("save box: a window that builds its box again after a save shows the rest of the green, for that key", function()
  local drafts = {}
  local box, W, m = make({ drafts = drafts }, "old", "ann")
  X.type(box, "new"); X.press(box, "Enter")
  local again = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  W.SaveBoxBind(again, "bob", "new")
  state(W, again, "saved", "another key of the same text")
  W.SaveBoxBind(again, "ann", "new")
  state(W, again, "justSaved")
  assertEqual(#m.__timers, 1, "one save, one two seconds")
  X.wait(m)
  state(W, again, "saved"); state(W, box, "saved")
  local third = W.SaveBox(m.UIParent, 100, { drafts = drafts })
  W.SaveBoxBind(third, "ann", "new")
  state(W, third, "saved")
end)

test("save box: a box built inside the save it is for is green, or holds the refused text", function()
  for _, refuse in ipairs({ false, true }) do
    local drafts, made, W, m = {}, nil, nil, nil
    local box
    box, W, m = make({ drafts = drafts, onSave = function(text)
      made = W.SaveBox(m.UIParent, 100, { drafts = drafts })
      W.SaveBoxBind(made, "ann", refuse and "old" or text)
      if refuse then return false end
    end }, "old", "ann")
    X.type(box, "new"); X.press(box, "Enter")
    assertEqual(made:GetText(), "new")
    state(W, made, refuse and "unsaved" or "justSaved")
    X.wait(m)
    state(W, made, refuse and "unsaved" or "saved")
  end
end)

test("save box: a key left and come back to inside the green seconds is still green; other text is not", function()
  local box, W, m = make({ drafts = {} }, "old", "ann")
  X.type(box, "new"); X.press(box, "Enter")
  W.SaveBoxBind(box, "bob", "b")
  state(W, box, "saved")
  W.SaveBoxBind(box, "ann", "new")
  state(W, box, "justSaved")
  W.SaveBoxBind(box, "bob", "b")
  W.SaveBoxBind(box, "ann", "moved elsewhere")
  state(W, box, "saved")
  X.wait(m)
  state(W, box, "saved")
end)

test("save box: a second save starts its own two seconds, and the first one's end does not cut it", function()
  local box, W, m = make({ drafts = {} }, "old", "ann")
  X.type(box, "one"); X.press(box, "Enter")
  local first = table.remove(m.__timers, 1)
  X.type(box, "two"); X.press(box, "Enter")
  first.fn()
  state(W, box, "justSaved")
  X.wait(m)
  state(W, box, "saved")
end)

test("save box: a repaint that changes nothing makes no garbage, saved or unsaved, with a key or none", function()
  for _, key in ipairs({ false, "ann" }) do
    local box, W = make({ drafts = {} }, " old ", key or nil)
    local function paint() W.SaveBoxBind(box, key or nil, " old ") end
    assertEqual(X.garbage(paint), 0, "saved")
    X.type(box, "a draft ")
    assertEqual(X.garbage(paint), 0, "unsaved")
  end
end)

-- ── v1.151.2 ─────────────────────────────────────────────────────────────────────────────────

--- `m`'s edit boxes answer the height laid on them; the fakes answer 0.
local function measured(m)
  local real = m.CreateFrame
  m.CreateFrame = function(kind, ...)
    local f = real(kind, ...)
    if kind == "EditBox" then
      local set, h = f.SetHeight, 0
      rawset(f, "SetHeight", function(self, v) h = v; return set(self, v) end)
      rawset(f, "GetHeight", function() return h end)
    end
    return f
  end
  return m
end

--- A box under a window whose pixel is `px` UI units; `setPx` moves the scale and tells the library.
local function scaled(px)
  local m = measured(X.install((F.env({ files = FILES }))))
  m.PixelUtil = { GetPixelToUIUnitFactor = function() return px end }
  local W, core = m.LibStub("LibKa0s-Widgets-1.0"), m.LibStub("LibKa0s-Core-1.0")
  local box = W.SaveBox(m.UIParent, 200, {})
  rawset(box, "GetEffectiveScale", function() return 1 end)
  core.RefreshPixels()
  return box, function(v) px = v; core.RefreshPixels() end
end

test("save box: its height is whole pixels and a quarter, so its bottom line never rounds away", function()
  -- red under: 20 units, 23.99999 pixels at the owner's scale of 0.64, whose bottom line the client dropped
  for _, px in ipairs({ 1 / 1.2, 1 / 1.19999997, 1, 1 / 1.3125, 1 / 0.9875, 1 / 1.6 }) do
    local box = scaled(px)
    local pixels = box:GetHeight() / px
    assertTrue(math.abs(pixels % 1 - 0.25) < 1e-6, "a quarter over at " .. px .. ": " .. pixels)
    assertTrue(math.abs(pixels - 20 / px) <= 0.75, "and still about 20 units tall: " .. pixels)
  end
end)

test("save box: a new scale lays the height again, a height the host set stays", function()
  local box, setPx = scaled(1)
  assertEqual(box:GetHeight(), 20.25)
  setPx(0.5)
  assertEqual(box:GetHeight(), 20.125)
  box:SetHeight(30)
  setPx(1)
  box:Hide(); box:Show()
  assertEqual(box:GetHeight(), 30)
end)

test("save box: a client without PixelUtil keeps the plain height", function()
  local m = measured(X.install((F.env({ files = FILES }))))
  assertEqual(m.LibStub("LibKa0s-Widgets-1.0").SaveBox(m.UIParent, 200, {}):GetHeight(), 20)
end)
