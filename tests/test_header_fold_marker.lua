-- tests/test_header_fold_marker.lua — the fold's mode marker (WidgetsHeader minor 6, LK-FOLD of
-- Ka0sAddonsCommonTasks docs/2026-12-15-FADE_AND_FOLDED_MARKER, call C6).
--
-- A folded window hides its body, and the docked test or sim strip hides with it, so until minor 6
-- each host hand-built a word in its title bar (Bank Ledger's and Loot History's `modeBadge`, Multi
-- Meters', Character Ledger's, Combat Trail's, Item Search's and TradeCraft's title suffix) to keep
-- preview-mode's *A minimized window keeps a marker*. `spec.marker` moves that word into the fold:
--
--   * folded and the host's `mode(host)` answers "test" or "sim": the word (TEST MODE / SIM, or the
--     host's flavor word) after `anchor` in the title bar, amber or cyan through the owner's skin;
--   * the host's `strips` are kept hidden while folded; expanded the word hides and the strips are
--     the host's again (the fold never shows one);
--   * `fold:RefreshMarker()` re-reads the mode after a host's mode change.
--
-- The bench is tests/fixture_skin_paint.lua's recording client, as tests/test_header_minimize.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "FoldMarkHost"

local function env()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader" }) do
    files[#files + 1] = f
  end
  local m, Skin = F.env({ files = files })
  return m, Skin, m.LibStub("LibKa0s-Widgets-1.0")
end

--- A window with a title bar, a title string, a body and a docked test strip; answers win, parts.
local function window(m)
  local win = m.CreateFrame("Frame", nil, m.UIParent)
  local bar = m.CreateFrame("Frame", nil, win)
  local title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetText("Host")
  local p = { mode = nil, word = nil, body = m.CreateFrame("Frame", nil, win),
    strip = m.CreateFrame("Frame", nil, win), sim = m.CreateFrame("Frame", nil, win), db = { folded = false } }
  p.strip:Hide()
  p.sim:Hide()
  return win, bar, title, p
end

local function fold(W, win, title, p, extra)
  local marker = { anchor = title, mode = function(host) return host.mode end, strips = { p.strip, p.sim } }
  for k, v in pairs(extra or {}) do marker[k] = v end
  return W.Fold(win, { header = 24, body = p.body, host = p, owner = marker.owner, marker = marker,
    get = function(host) return host.db.folded end, set = function(host, v) host.db.folded = v end })
end

local function rgb(fs)
  local r, g, b = fs:GetTextColor()
  return ("%.2f,%.2f,%.2f"):format(r, g, b)
end

test("fold marker: folded in test mode the title bar says TEST MODE after the anchor, and expanded it hides", function()
  -- red under: WidgetsHeader minor 5, whose Fold has no marker (fold:Marker is nil)
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p)
  p.mode = "test"
  f:Set(true)
  local fs = f:Marker()
  assertTrue(fs ~= nil, "the fold built its word")
  assertEqual(fs:GetText(), "TEST MODE")
  assertTrue(fs:IsShown(), "shown while folded and live")
  assertTrue(f:MarkerShown())
  local point, rel, relPoint, x = fs:GetPoint(1)
  assertEqual(point, "LEFT")
  assertTrue(rel == title, "after the anchor")
  assertEqual(relPoint, "RIGHT")
  assertEqual(x, 8, "the default gap")
  f:Set(false)
  assertFalse(fs:IsShown(), "expanded: the strip is the marker")
  assertFalse(f:MarkerShown())
end)

test("fold marker: no live mode, no word; a fold without spec.marker builds none", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p)
  f:Set(true)
  local fs = f:Marker()
  assertTrue(fs == nil or not fs:IsShown(), "no mode, nothing shown")
  assertFalse(f:MarkerShown())
  local plain = W.Fold(m.CreateFrame("Frame", nil, m.UIParent), { header = 20 })
  plain:Set(true)
  assertNil(plain:Marker(), "opt-in only")
end)

test("fold marker: SIM in cyan, TEST MODE in amber, without a skin owner (the strips' own colors)", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p)
  p.mode = "sim"
  f:Set(true)
  assertEqual(f:Marker():GetText(), "SIM")
  assertEqual(rgb(f:Marker()), "0.35,0.80,1.00")
  p.mode = "test"
  f:RefreshMarker()
  assertEqual(f:Marker():GetText(), "TEST MODE")
  assertEqual(rgb(f:Marker()), "1.00,0.65,0.15")
end)

test("fold marker: a registered owner's word takes its skin's strip color at full strength", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p, { owner = OWNER })
  p.mode = "sim"
  f:Set(true)
  local c = Skin:Token(OWNER, "strip.sim")
  assertEqual(rgb(f:Marker()), ("%.2f,%.2f,%.2f"):format(c[1], c[2], c[3]))
  local _, _, _, a = f:Marker():GetTextColor()
  assertEqual(a, 1, "the wash's alpha is not the word's")
end)

test("fold marker: a host flavor word (SAMPLE) and spec.L override the defaults", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p, { word = function(_, kind) return kind == "test" and "SAMPLE" or nil end })
  p.mode = "test"
  f:Set(true)
  assertEqual(f:Marker():GetText(), "SAMPLE")
  p.mode = "sim"
  f:RefreshMarker()
  assertEqual(f:Marker():GetText(), "SIM", "nil from word: the default")
  local win2, _, title2, p2 = window(m)
  local f2 = W.Fold(win2, { header = 24, body = p2.body, host = p2, L = { MODE_SIM = "SIMULATION" },
    marker = { anchor = title2, mode = function() return "sim" end } })
  f2:Set(true)
  assertEqual(f2:Marker():GetText(), "SIMULATION")
end)

test("fold marker: folded, the host's docked strips are kept hidden; expanded the fold never shows one", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p)
  p.mode = "test"
  p.strip:Show()
  f:Set(true)
  assertFalse(p.strip:IsShown(), "folded: the strip hides")
  p.strip:Show()                    -- the host's own show logic ran while folded
  f:RefreshMarker()
  assertFalse(p.strip:IsShown(), "the refresh hides it again")
  f:Set(false)
  assertFalse(p.strip:IsShown(), "expanded: the host's show logic owns the strip")
end)

test("fold marker: RefreshMarker follows a mode change while folded, and a mode ending hides the word", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local f = fold(W, win, title, p)
  f:Set(true)
  assertFalse(f:MarkerShown())
  p.mode = "test"
  f:RefreshMarker()
  assertTrue(f:MarkerShown())
  p.mode = nil
  f:RefreshMarker()
  assertFalse(f:MarkerShown())
  assertFalse(f:Marker():IsShown())
end)

test("fold marker: a mode or word that raises or is secret reads as no mode or the default word", function()
  local m, _, W = env()
  local win, _, title, p = window(m)
  local errs = {}
  m.geterrorhandler = function() return function(e) errs[#errs + 1] = e end end
  local f = fold(W, win, title, p, { mode = function() error("boom") end })
  f:Set(true)
  assertFalse(f:MarkerShown(), "a raising mode is no mode")
  local restore = T.installSecretValue(m)
  local g = fold(W, win, title, p, { mode = function() return T.secret("test") end })
  g:Set(true)
  assertFalse(g:MarkerShown(), "a secret mode is no mode")
  local w = fold(W, win, title, p, { mode = function() return "test" end, word = function() return T.secret("X") end })
  w:Set(true)
  assertEqual(w:Marker():GetText(), "TEST MODE", "a secret word: the default")
  restore()
  local h = fold(W, win, title, p, { mode = function() return "sim" end, word = function() return 42 end })
  h:Set(true)
  assertEqual(h:Marker():GetText(), "SIM", "a word that is no string: the default")
end)

test("fold marker: a host place(fs, host) replaces the default anchoring", function()
  local m, _, W = env()
  local win, bar, title, p = window(m)
  local placed
  local f = fold(W, win, title, p, { place = function(fs, host) placed = host; fs:SetPoint("CENTER", bar, "CENTER", 0, 0) end })
  p.mode = "test"
  f:Set(true)
  assertTrue(placed == p, "place(fs, host)")
  local point, rel = f:Marker():GetPoint(1)
  assertEqual(point, "CENTER")
  assertTrue(rel == bar)
end)

test("fold marker: HEADER_STRINGS carries the two default words", function()
  local _, _, W = env()
  assertEqual(W.HEADER_STRINGS.MODE_TEST, "TEST MODE")
  assertEqual(W.HEADER_STRINGS.MODE_SIM, "SIM")
end)

test("fold marker: WidgetsHeader is at minor 8", function()
  local _, _, W = env()
  assertEqual(W.MODULES.WidgetsHeader, 8)
end)

test("fold marker: a registered owner's word wears the skin's title face and size, through a skin switch", function()
  -- red under: WidgetsHeader minor 8 before IR-LK-143 (LibKa0s#143 item 2), which copied the
  -- anchor's font once at build, so after a switch the word kept the old skin's face and size
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader" }) do
    files[#files + 1] = f
  end
  local m, Skin = F.env({ files = files, lsm = { ["font:Ka0s Prototype"] = "Fonts\\Prototype.ttf",
    ["font:Ka0s Open Sans Semibold"] = "Fonts\\OpenSansSemibold.ttf",
    ["font:Ka0s Open Sans Bold"] = "Fonts\\OpenSansBold.ttf" } })
  local W = m.LibStub("LibKa0s-Widgets-1.0")
  local S = F.owner(Skin, OWNER)
  local win, _, title, p = window(m)
  S.Font(title, "title")   -- the host's title, in the title role (as S.Header paints one)
  local f = fold(W, win, title, p, { owner = OWNER })
  p.mode = "test"
  f:Set(true)
  local function face(fs)
    local obj = fs:GetFontObject()
    local t = obj and obj.font or { fs:GetFont() }
    return ("%s@%.2f"):format(tostring(t[1]), tonumber(t[2]) or 0)
  end
  assertEqual(face(f:Marker()), face(title), "the word wears the title's face and size")
  Skin:SetChoice(OWNER, "ka0s", "azeroth")
  assertEqual(face(title):sub(1, 22), "Fonts\\OpenSansBold.ttf", "the title moved to Azeroth's title face")
  assertEqual(face(f:Marker()), face(title), "and the word moved with it")
  local c = Skin:Token(OWNER, "strip.test")
  assertEqual(rgb(f:Marker()), ("%.2f,%.2f,%.2f"):format(c[1], c[2], c[3]), "in the new skin's strip color")
end)
