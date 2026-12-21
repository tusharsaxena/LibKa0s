-- tests/test_widgets_searchbox_clear.lua — LibKa0s-Widgets-1.0: the search box's clear mark
-- (WidgetsSearchBox minor 1, LibKa0s#148; PL-LK-148 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS/).
--
-- The owner's ruling: every search box in an addon window carries an "x" at its right edge while it
-- holds text, and a click clears it; never on a settings page. `lib.SearchBox` draws it, so it
-- arrives in every host on re-vendor. Pinned here:
--
--   * shown only while the text is non-empty, and the text's right inset grows while it shows;
--   * a click empties the box, runs the box's own OnTextChanged path (the hint, `opts.onChange`)
--     exactly once, and gives the box the keys;
--   * its tooltip says "Clear" (`W.SEARCH_STRINGS.CLEAR_TIP`, or `opts.clearTip`);
--   * absent with `opts.panel = true` (a settings box) and with `opts.clear = false`;
--   * an owned box draws the library's `close` art out of the owner's copy, in `icon.tint` at rest
--     and `icon.hot` under the pointer, and follows the owner's skin switches; an owner-less box
--     draws an ASCII "x" in the gray its magnifier wears.
--
-- The plain cases run under tests/fixture_geom.lua's frames with the recorders
-- tests/test_widgets_searchbox.lua's header explains; the skin cases on the kit's paint recorder
-- (tests/fixture_skin_paint.lua), as tests/test_widgets_skin.lua's do.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local TitleTips = dofile("tests/fixture_title_tips.lua")
local F = dofile("tests/fixture_skin_paint.lua")
local test = Geom.test

local OWNER = "LootHistory"

local function flush()
  for _ = 1, 20 do
    if mocks.__fireTimers() == 0 then return end
  end
end

--- Run `fn()` with every frame CreateFrame builds carrying recorders for what the box paints and
--- the focus calls the clear mark makes.
local function recording(fn)
  local saved = mocks.CreateFrame
  mocks.CreateFrame = function(...)
    local f = saved(...)
    rawset(f, "SetTextInsets", function(self, ...) self.__insets = { ... } end)
    rawset(f, "SetFocus", function(self) self.__focused = (self.__focused or 0) + 1 end)
    rawset(f, "HookScript", function(self, name, hook)
      local prev = self.__scripts[name]
      self.__scripts[name] = function(...)
        if prev then prev(...) end
        return hook(...)
      end
    end)
    return f
  end
  local ok, err = pcall(fn)
  mocks.CreateFrame = saved
  flush()
  if not ok then error(err, 0) end
end

--- The player typing: the box's text becomes `t`, and the client fires OnTextChanged.
local function typeText(box, t)
  box.__text = t
  box:__fire("OnTextChanged", true)
end

-- ── shown by the text ────────────────────────────────────────────────────────────────────────

test("SearchBox clear: built hidden, shown while the box holds text, hidden again when empty", function()
  -- red under Widgets minor 33: no `box.clear` at all
  recording(function()
    local box = W.SearchBox(mocks.UIParent, 160, { hint = "Search..." })
    assertTrue(type(box.clear) == "table", "box.clear is built")
    assertEqual(box.clear.__frameType, "Button")
    assertFalse(box.clear:IsShown(), "hidden while empty")
    typeText(box, "ore")
    assertTrue(box.clear:IsShown(), "shown with text")
    typeText(box, "")
    assertFalse(box.clear:IsShown(), "hidden again")
    typeText(box, nil)
    assertFalse(box.clear:IsShown(), "a nil GetText counts as empty")
  end)
end)

test("SearchBox clear: sits inside the right edge, and the text inset grows only while it shows", function()
  recording(function()
    local box = W.SearchBox(mocks.UIParent, 160, { icon = "Interface\\Icons\\search" })
    local point, rel, relPoint, x = box.clear:GetPoint(1)
    assertEqual(point, "RIGHT"); assertTrue(rel == box, "anchored to the box"); assertEqual(relPoint, "RIGHT")
    assertEqual(x, -W.SEARCH_BOX.CLEAR_X)
    assertEqual(box.clear:GetWidth(), W.SEARCH_BOX.CLEAR_SIZE)
    assertEqual(box.__insets[1], 21); assertEqual(box.__insets[2], 6)
    typeText(box, "ore")
    assertEqual(box.__insets[1], 21, "the left inset is the icon's still")
    assertEqual(box.__insets[2], W.SEARCH_BOX.INSET_CLEAR)
    assertTrue(W.SEARCH_BOX.INSET_CLEAR >= W.SEARCH_BOX.CLEAR_X + W.SEARCH_BOX.CLEAR_SIZE,
      "the text never runs under the mark")
    typeText(box, "")
    assertEqual(box.__insets[2], 6)
  end)
end)

test("SearchBox clear: a host's SetText shows and hides it too", function()
  -- In the client SetText fires OnTextChanged; the geometry frame does not, so fire it as the client does.
  recording(function()
    local box = W.SearchBox(mocks.UIParent, 160)
    box:SetText("linen"); box:__fire("OnTextChanged", false)
    assertTrue(box.clear:IsShown())
  end)
end)

-- ── the click ────────────────────────────────────────────────────────────────────────────────

test("SearchBox clear: a click empties the box, runs onChange once with \"\", and gives it the keys", function()
  recording(function()
    local calls = {}
    local box = W.SearchBox(mocks.UIParent, 160, { hint = "Search...",
      onChange = function(text, b) calls[#calls + 1] = { text, b } end })
    typeText(box, "ore")
    flush()   -- the typed change lands after the debounce (tests/test_widgets_searchbox_debounce.lua)
    assertEqual(#calls, 1)
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(box:GetText(), "")
    assertEqual(#calls, 2, "onChange ran exactly once for the clear")
    assertEqual(calls[2][1], "")
    assertTrue(calls[2][2] == box, "the box itself is passed")
    assertTrue(box.hint:IsShown(), "the hint is back")
    assertFalse(box.clear:IsShown(), "the mark hides")
    assertEqual(box.__focused, 1, "the box has the keys")
  end)
end)

test("SearchBox clear: where SetText fires OnTextChanged (the client), onChange still runs once", function()
  recording(function()
    local calls = 0
    local box = W.SearchBox(mocks.UIParent, 160, { onChange = function() calls = calls + 1 end })
    rawset(box, "SetText", function(self, t) self.__text = t; self:__fire("OnTextChanged", false) end)
    typeText(box, "ore")
    flush()
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(calls, 2, "the type and the clear, nothing doubled")
    assertFalse(box.clear:IsShown())
  end)
end)

test("SearchBox clear: a host hook on OnTextChanged hears the clear", function()
  recording(function()
    local heard = {}
    local box = W.SearchBox(mocks.UIParent, 160)
    box:HookScript("OnTextChanged", function(self) heard[#heard + 1] = self:GetText() end)
    typeText(box, "ore")
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(#heard, 2)
    assertEqual(heard[2], "")
  end)
end)

-- ── the tooltip ──────────────────────────────────────────────────────────────────────────────

test("SearchBox clear: its tooltip says Clear, and opts.clearTip says something else", function()
  recording(function()
    assertEqual(W.SEARCH_STRINGS.CLEAR_TIP, "Clear")
    local box = W.SearchBox(mocks.UIParent, 160)
    local said = TitleTips.check({ { "clear", box.clear } }, "SearchBox")
    assertEqual(said.clear, "Clear")
    local other = W.SearchBox(mocks.UIParent, 160, { clearTip = "Effacer" })
    said = TitleTips.check({ { "clear", other.clear } }, "SearchBox")
    assertEqual(said.clear, "Effacer")
  end)
end)

-- ── where it is absent ───────────────────────────────────────────────────────────────────────

test("SearchBox clear: absent on a settings box (panel = true) and with clear = false", function()
  recording(function()
    for _, opts in ipairs({ { panel = true }, { clear = false } }) do
      local box = W.SearchBox(mocks.UIParent, 160, opts)
      assertEqual(box.clear, nil)
      typeText(box, "ore")
      assertEqual(box.__insets[2], 6, "the right inset never grows")
    end
  end)
end)

-- ── its look ─────────────────────────────────────────────────────────────────────────────────

test("SearchBox clear: an owner-less box draws an ASCII x in the magnifier's gray", function()
  recording(function()
    local box = W.SearchBox(mocks.UIParent, 160)
    assertEqual(box.clear.icon, nil)
    assertEqual(box.clear.label:GetText(), "x")
    local c = box.clear.label.__textColor
    assertEqual(c[1], 0.7); assertEqual(c[2], 0.7); assertEqual(c[3], 0.72)
    box.clear:__fire("OnEnter")
    c = box.clear.label.__textColor
    assertEqual(c[1], 1); assertEqual(c[2], 1); assertEqual(c[3], 1)
    box.clear:__fire("OnLeave")
    assertEqual(box.clear.label.__textColor[1], 0.7)
  end)
end)

--- A fresh paint-recorder client with Media, the Skin major and the Widgets files a box needs.
local function skinEnv()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Tooltip", "Widgets", "WidgetsDropdown", "WidgetsSearchBox" }) do
    files[#files + 1] = f
  end
  local m, Skin = F.env({ files = files })
  return m, Skin, m.LibStub("LibKa0s-Widgets-1.0")
end

local function vertexOf(m, tex)
  local v = m.__paint(tex).vertex
  return F.rgba({ v[1], v[2], v[3] })
end

T.test("SearchBox clear: an owned box draws the close art in icon.tint, icon.hot under the pointer, and follows the skin", function()
  local m, Skin, Wm = skinEnv()
  F.owner(Skin, OWNER, "azeroth")
  local box = Wm.SearchBox(m.UIParent, 100, { hint = "Search", owner = OWNER })
  local media = m.LibStub("LibKa0s-Media-1.0")
  assertTrue(box.clear.icon ~= nil, "the art, not the glyph")
  assertEqual(m.__paint(box.clear.icon).texture, media.Icon(OWNER, "close"))
  assertEqual(vertexOf(m, box.clear.icon), F.rgba({ Skin:Color(OWNER, "icon.tint") }))
  box.clear:__fire("OnEnter")
  assertEqual(vertexOf(m, box.clear.icon), F.rgba({ Skin:Color(OWNER, "icon.hot") }))
  box.clear:__fire("OnLeave")
  assertEqual(vertexOf(m, box.clear.icon), F.rgba({ Skin:Color(OWNER, "icon.tint") }))
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(vertexOf(m, box.clear.icon), F.rgba({ Skin:Color(OWNER, "icon.tint") }), "repainted on a switch")
end)

T.test("SearchBox clear: an unregistered owner draws what no owner draws", function()
  local m, _, Wm = skinEnv()
  local box = Wm.SearchBox(m.UIParent, 100, { owner = "NotRegistered" })
  assertEqual(box.clear.icon, nil)
  assertEqual(box.clear.label:GetText(), "x")
end)
