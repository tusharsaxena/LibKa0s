-- tests/test_widgets_loading.lua — LibKa0s-Widgets-1.0: the loading state of a pane or a list
-- (WidgetsLoading minor 1, PL-LK-149 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/,
-- LibKa0s#149).
--
-- A view that waits on a load or a stepped build says so rather than showing empty: one line over
-- the parent, hidden when built, shown by the host while it waits and hidden by the repaint that has
-- the data. Pinned here: hidden at build; Show with the default words or the host's; SetText; Hide;
-- centered for a pane and under the top edge for a list; above the parent; the owner-less gray; an
-- owned state's line in the owner's `text.muted`, followed on a skin switch.
--
-- The plain cases run under tests/fixture_geom.lua's frames; the skin case on the kit's paint
-- recorder (tests/fixture_skin_paint.lua), as tests/test_widgets_searchbox_clear.lua's do.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local F = dofile("tests/fixture_skin_paint.lua")
local test = Geom.test

local OWNER = "LootHistory"

test("LoadingState: WidgetsLoading is at minor 1, paired on the shell", function()
  assertEqual(W.MODULES.WidgetsLoading, 1)
  assertEqual(W.__loadingMinor, 1)
  assertEqual(W.__loadingShellMinor, W.MINOR)
  assertEqual(W.LOADING_STRINGS.LOADING, "Loading...")
end)

test("LoadingState: built hidden over its parent, its line saying Loading...", function()
  local pane = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  local ls = W.LoadingState(pane)
  assertFalse(ls:IsShown(), "hidden until the host waits")
  assertEqual(ls.frame.__parent, pane)
  assertEqual(ls.label:GetText(), "Loading...")
  local point, rel = ls.label:GetPoint(1)
  assertEqual(point, "CENTER", "a pane's line is centered")
  assertEqual(rel, ls.frame)
end)

test("LoadingState: Show with the default words, the host's words, SetText and Hide", function()
  local ls = W.LoadingState(mocks.UIParent, { text = "Reading ForeverDB..." })
  ls:Show()
  assertTrue(ls:IsShown())
  assertEqual(ls.label:GetText(), "Reading ForeverDB...", "the descriptor's words are the default")
  ls:Show("Building the index...")
  assertEqual(ls.label:GetText(), "Building the index...")
  ls:SetText("Building the index (3 of 6)...")
  assertEqual(ls.label:GetText(), "Building the index (3 of 6)...")
  ls:SetText(nil)
  assertEqual(ls.label:GetText(), "Reading ForeverDB...", "no words: the default again")
  ls:Hide()
  assertFalse(ls:IsShown(), "the repaint that has the data hides it")
end)

test("LoadingState: anchor TOP puts a list's line under the top edge", function()
  local ls = W.LoadingState(mocks.UIParent, { anchor = "TOP" })
  local point, rel, relPoint, x, y = ls.label:GetPoint(1)
  assertEqual(point, "TOP"); assertEqual(rel, ls.frame); assertEqual(relPoint, "TOP")
  assertEqual(x, 0); assertEqual(y, -W.LOADING_STATE.TOP_Y)
  local ls2 = W.LoadingState(mocks.UIParent, { anchor = "TOP", y = 30 })
  local _, _, _, _, y2 = ls2.label:GetPoint(1)
  assertEqual(y2, -30)
end)

test("LoadingState: an owner-less line is the gray, ASCII words", function()
  local ls = W.LoadingState(mocks.UIParent)
  local c = ls.label.__textColor
  assertEqual(c[1], 0.6); assertEqual(c[2], 0.6); assertEqual(c[3], 0.62)
  assertTrue(not ls.label:GetText():find("[\128-\255]"), "ASCII only")
end)

T.test("LoadingState: it sits above its parent, a few levels up", function()
  local restore = dofile("tests/_kit/mock_layers.lua")(mocks)
  local ok, err = pcall(function()
    local parent = mocks.CreateFrame("Frame", nil, mocks.UIParent)
    parent:SetFrameLevel(7)
    local ls = W.LoadingState(parent)
    assertEqual(ls.frame:GetFrameLevel(), 7 + W.LOADING_STATE.LEVELS)
  end)
  restore()
  if not ok then error(err, 0) end
end)

T.test("LoadingState: an owned line wears the owner's text.muted and follows the skin", function()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsLoading" }) do files[#files + 1] = f end
  local m, Skin = F.env({ files = files })
  local Wm = m.LibStub("LibKa0s-Widgets-1.0")
  F.owner(Skin, OWNER, "azeroth")
  local ls = Wm.LoadingState(m.UIParent, { owner = OWNER })
  local function color()
    local c = m.__paint(ls.label).textColor
    return F.rgba({ c[1], c[2], c[3] })
  end
  assertEqual(color(), F.rgba({ Skin:Color(OWNER, "text.muted") }))
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(color(), F.rgba({ Skin:Color(OWNER, "text.muted") }), "repainted on a switch")
end)
