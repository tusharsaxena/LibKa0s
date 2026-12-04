-- tests/test_header_buttons_state.lua — LibKa0s-Widgets-1.0's header mark state (WidgetsHeader minor
-- 3, LibKa0s#114, LK-114 of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125): the three
-- things Ka0s Character Ledger's host-built block-header marks carried that `HeaderButton` did not,
-- so those marks can become ordinary `HeaderButtons` extras (the owner's ruling of 2026-11-30: a badge
-- state, not host adoption).
--
--   * THE BADGE: `btn:SetBadge(on)` (and an extra's `badge`) draws a filled square under the mark in
--     the owner's `icon.tint` (or a token the host names), the mark on it in `win.bg`, the square
--     `text.link` under the pointer. It SURVIVES A SKIN SWITCH: the strip repaints every owned mark
--     after the switch, and that repaint reads the state rather than painting `icon.tint` over it.
--   * THE CROP: an extra's `texCoord = { left, right, top, bottom }` draws the art cropped to its ink
--     box, its longer side the strip's ART (BADGE_ART while badged).
--   * THE SHOWN FLAG: an extra's `shown = false` and `btn:SetShownState(on)`; a hidden extra takes no
--     slot, so the marks inward of it close the gap, and `hb.right` (the list S.Header replays on a
--     switch) is refilled in place.
--
-- The bench is tests/fixture_skin_paint.lua's recording client, so colors and coordinates are read
-- back off the regions.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "HBStateHost"

--- A fresh client with the Skin major, Media and the Widgets major; answers m, Skin, W.
local function env()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader" }) do
    files[#files + 1] = f
  end
  local m, Skin = F.env({ files = files })
  return m, Skin, m.LibStub("LibKa0s-Widgets-1.0")
end

local function bar(m)
  local frame = m.CreateFrame("Frame", nil, m.UIParent)
  return m.CreateFrame("Frame", nil, frame), frame
end

--- A color's first three components as "r,g,b,1" (a vertex or a fill, alpha aside).
local function rgb(r, g, b) return F.rgba({ r, g, b, 1 }) end
local function tokRGB(Skin, skin, name)
  local c = Skin:ResolveSkin(skin)[name]
  return F.rgba({ c[1], c[2], c[3], 1 })
end
--- The badge square (rawget: the recording client answers any unknown key).
local function sq(b) return rawget(b, "badge") end
local function fillRGB(tex)
  local c = rawget(tex, "__color")
  return c and rgb(c[1], c[2], c[3]) or "none"
end
local function vertexRGB(tex)
  local r, g, b = tex:GetVertexColor()
  return rgb(r, g, b)
end

--- Record `f`'s anchors in `f.__pts` (the base client's frames answer SetPoint with a stub).
local function spyPoints(f)
  local pts = {}
  rawset(f, "__pts", pts)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  rawset(f, "ClearAllPoints", function() for i = #pts, 1, -1 do pts[i] = nil end end)
  return pts
end

--- One owned strip with a filter extra; answers hb, the filter mark.
local function filterStrip(m, W, extra)
  local x = { key = "filter", icon = "ph:funnel", glyph = "Y", tip = "Filter" }
  for k, v in pairs(extra or {}) do x[k] = v end
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, extras = { x } })
  return hb, hb.extras.filter
end

-- ── the badge ────────────────────────────────────────────────────────────────────────────────

test("header state: SetBadge draws the square in icon.tint and the mark on it in win.bg", function()
  -- red under: WidgetsHeader minor 2, whose HeaderButton has no SetBadge
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  assertTrue(b.icon ~= nil, "the funnel draws its art")
  assertNil(sq(b), "no square until a badge is asked for")
  assertNil(b:GetBadge())
  b:SetBadge(true)
  assertEqual(b:GetBadge(), "icon.tint", "true is the mark's own rest color")
  assertTrue(sq(b) ~= nil and sq(b):IsShown(), "the square")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ka0s", "icon.tint"))
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "win.bg"), "the mark dark on it")
  local w, h = sq(b):GetSize()
  assertEqual(w, W.HEADER.BADGE)
  assertEqual(h, W.HEADER.BADGE)
  b:SetBadge(false)
  assertNil(b:GetBadge())
  assertTrue(not sq(b):IsShown(), "false takes the square off")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "icon.tint"), "the mark at rest again")
end)

test("header state: the badge survives a skin switch, and its absence does too", function()
  -- red under: the strip's repaint painting icon.tint over every owned mark (LibKa0s#114's case)
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  b:SetBadge(true)
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertTrue(sq(b):IsShown(), "still badged")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ember", "icon.tint"), "the square in the new skin's tint")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "win.bg"), "the mark in the new skin's win.bg")
  Skin:SetChoice(OWNER, "ka0s", "azeroth")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "azeroth", "icon.tint"))
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "azeroth", "win.bg"))
  b:SetBadge(false)
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertTrue(not sq(b):IsShown(), "an unbadged mark stays unbadged")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "icon.tint"), "at rest in the skin's tint")
end)

test("header state: a badged mark lights its square under the pointer and keeps the mark dark", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  b:SetBadge(true)
  b:__fire("OnEnter")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ka0s", "text.link"), "the square in text.link")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "win.bg"), "the mark stays readable on it")
  b:__fire("OnLeave")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ka0s", "icon.tint"))
  b:SetBadge(false)
  b:__fire("OnEnter")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "text.link"), "unbadged, the mark lights itself")
  b:__fire("OnLeave")
end)

test("header state: SetBadge takes a token name for the square, and an extra's badge builds it on", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W, { badge = true })
  assertEqual(b:GetBadge(), "icon.tint", "built badged")
  assertTrue(sq(b):IsShown())
  b:SetBadge("sem.good")
  assertEqual(b:GetBadge(), "sem.good")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ka0s", "sem.good"))
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ember", "sem.good"), "the named token follows the switch")
  b:SetBadge("")
  assertEqual(b:GetBadge(), "icon.tint", "an empty name is the default")
end)

test("header state: without a skin owner the badge paints in Ka0s Default's constants", function()
  local m, Skin, W = env()
  local hb = W.HeaderButtons(bar(m), { owner = "HBStateNoSkin", close = false,
    extras = { { key = "filter", icon = "ph:funnel", glyph = "Y" } } })
  local b = hb.extras.filter
  assertTrue(b.icon ~= nil, "art from the owner's copy, no skin needed")
  b:SetBadge(true)
  assertEqual(fillRGB(sq(b)), rgb(0.7, 0.7, 0.72), "Ka0s Default's icon.tint")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "win.bg"), "Ka0s Default's win.bg")
  b:__fire("OnEnter")
  assertEqual(fillRGB(sq(b)), rgb(1, 0.5, 0), "Ka0s Default's text.link")
  b:__fire("OnLeave")
end)

test("header state: a word mark wears the badge across its width, the word in win.bg", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false,
    extras = { { key = "all", label = "All", width = 30 } } })
  local b = hb.extras.all
  assertNil(b.icon)
  b:SetBadge(true)
  local w, h = sq(b):GetSize()
  assertEqual(w, 30 - (W.HEADER.SIZE - W.HEADER.BADGE), "the word's width less the slot's inset")
  assertEqual(h, W.HEADER.BADGE)
  local c = rawget(b.label, "__textColor")
  assertEqual(rgb(c[1], c[2], c[3]), tokRGB(Skin, "ka0s", "win.bg"))
  Skin:SetChoice(OWNER, "ka0s", "ember")
  c = rawget(b.label, "__textColor")
  assertEqual(rgb(c[1], c[2], c[3]), tokRGB(Skin, "ember", "win.bg"), "and after a switch")
end)

-- ── the crop ─────────────────────────────────────────────────────────────────────────────────

test("header state: texCoord crops the art to its ink box, its longer side ART", function()
  -- red under: minor 2, which drew every mark's whole square at ART
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W, { texCoord = { 0, 1, 8 / 64, 56 / 64 } })
  local w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART)
  assertEqual(h, W.HEADER.ART * 0.75, "48 of 64 tall")
  local ulx, uly, llx, lly = b.icon:GetTexCoord()
  assertEqual(ulx, 0)
  assertEqual(uly, 8 / 64)
  assertEqual(llx, 0)
  assertEqual(lly, 56 / 64)
  b:SetBadge(true)
  w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.BADGE_ART, "badged, the mark refits inside the square")
  assertEqual(h, W.HEADER.BADGE_ART * 0.75)
  b:SetBadge(false)
  w = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART)
end)

test("header state: a turned crop (left past right) keeps its size; a malformed one draws the whole art", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, turned = filterStrip(m, W, { texCoord = { 1, 0, 1, 0 } })
  local w, h = turned.icon:GetSize()
  assertEqual(w, W.HEADER.ART)
  assertEqual(h, W.HEADER.ART)
  local ulx = turned.icon:GetTexCoord()
  assertEqual(ulx, 1, "drawn turned")
  for _, bad in ipairs({ { 0, 1 }, { 0, 0, 0, 1 }, { "a", 1, 0, 1 }, { -1, 1, 0, 1 }, "x" }) do
    local _, b = filterStrip(m, W, { texCoord = bad })
    w, h = b.icon:GetSize()
    assertEqual(w, W.HEADER.ART, "malformed: the whole square")
    assertEqual(h, W.HEADER.ART)
    assertNil(rawget(b.icon, "__texCoord"), "and no coordinates set")
  end
end)

test("header state: SetArt swaps the art and its crop together, and a later SetBadge fits the new aspect", function()
  -- red under: the first cut of minor 3, which set the crop only at build (no setter), so a host that
  -- turned a chevron left __crop stale and SetBadge refitted the art to the old aspect
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, extras = {
    { key = "fold", icon = "ph:caret-down", glyph = "v", texCoord = { 0, 1, 16 / 64, 48 / 64 } } } })
  local b = hb.extras.fold
  assertEqual(b:GetArt(), "ph:caret-down")
  local w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART)
  assertEqual(h, W.HEADER.ART / 2, "a wide ink box")
  local Media = m.LibStub("LibKa0s-Media-1.0")
  assertTrue(b:SetArt("ph:caret-right", { 16 / 64, 48 / 64, 0, 1 }), "applied")
  assertEqual(b:GetArt(), "ph:caret-right")
  assertEqual(rawget(b.icon, "__texture"), Media.Icon(OWNER, "ph:caret-right"), "the new art")
  w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART / 2, "a tall ink box now")
  assertEqual(h, W.HEADER.ART)
  local ulx, uly = b.icon:GetTexCoord()
  assertEqual(ulx, 16 / 64)
  assertEqual(uly, 0)
  b:SetBadge(true)
  w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.BADGE_ART / 2, "badged, refitted to the NEW aspect")
  assertEqual(h, W.HEADER.BADGE_ART)
  -- a crop-only turn (nil keeps the art): the detach mark becomes the attach mark
  assertTrue(b:SetArt(nil, { 48 / 64, 16 / 64, 1, 0 }))
  assertEqual(b:GetArt(), "ph:caret-right", "art kept")
  ulx = b.icon:GetTexCoord()
  assertEqual(ulx, 48 / 64, "drawn turned")
  w = b.icon:GetSize()
  assertEqual(w, W.HEADER.BADGE_ART / 2, "still badged, same size")
  -- no crop: the whole square again, the coordinates reset
  b:SetBadge(false)
  assertTrue(b:SetArt(nil, nil))
  w, h = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART)
  assertEqual(h, W.HEADER.ART)
  local x1, y1, x2, y2, x3, y3, x4, y4 = b.icon:GetTexCoord()
  assertEqual(table.concat({ x1, y1, x2, y2, x3, y3, x4, y4 }, ","), "0,0,0,1,1,0,1,1", "reset to the whole art")
  -- an unknown art name changes nothing; a word mark has no art
  assertEqual(b:SetArt("ph:no-such-icon-anywhere", { 0, 1, 0, 0.5 }), false)
  assertEqual(b:GetArt(), "ph:caret-right")
  w = b.icon:GetSize()
  assertEqual(w, W.HEADER.ART, "unchanged")
  local word = W.HeaderButton(bar(m), { owner = OWNER, label = "All", width = 30 })
  assertEqual(word:SetArt("ph:funnel"), false)
  assertNil(word:GetArt())
end)

-- ── the shown flag ───────────────────────────────────────────────────────────────────────────

test("header state: a hidden extra takes no slot, and showing it re-lays the strip", function()
  -- red under: minor 2, which laid every extra whether it showed or not
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local laid = 0
  local hb
  hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, onLayout = function(got)
    laid = laid + 1
    assertTrue(got == hb, "onLayout hears the answer")
  end, extras = {
    { key = "restore", icon = "eye", glyph = "o", shown = false },
    { key = "sort", icon = "list", glyph = "=" },
  } })
  local restore, sort = hb.extras.restore, hb.extras.sort
  assertEqual(table.concat(hb.order, ","), "restore,sort,settings", "the order names every extra")
  assertTrue(not restore:IsShown(), "built hidden")
  assertEqual(restore:GetShownState(), false)
  assertNil(hb.offsets.restore, "a hidden extra has no offset")
  assertEqual(hb.offsets.sort, -30)
  assertEqual(#hb.right, 2, "settings and sort")
  local right = hb.right
  local pts = spyPoints(restore)
  restore:SetShownState(true)
  assertEqual(laid, 1)
  assertTrue(restore:IsShown())
  assertEqual(restore:GetShownState(), true)
  assertEqual(hb.offsets.restore, -54, "inward of sort")
  assertTrue(hb.right == right, "refilled in place, so S.Header's recorded spec replays it")
  assertEqual(#hb.right, 3)
  assertTrue(hb.right[3].frame == restore and hb.right[3].x == 54)
  assertEqual(#pts, 1, "the old anchor cleared, one new one")
  local point, rel, relPoint, x = pts[1][1], pts[1][2], pts[1][3], pts[1][4]
  assertEqual(point, "RIGHT")
  assertTrue(rel ~= nil and relPoint == "RIGHT" and x == -54, "anchored at its slot")
  sort:SetShownState(false)
  assertEqual(laid, 2)
  assertNil(hb.offsets.sort)
  assertEqual(hb.offsets.restore, -30, "the gap closes")
  assertEqual(#hb.right, 2)
  restore:SetShownState(true)
  assertEqual(laid, 2, "no change, no re-lay")
end)

test("header state: S.Header replays the collapsed strip on a skin switch", function()
  local m, Skin, W = env()
  local S = F.owner(Skin, OWNER)
  local b, frame = bar(m)
  local hb = W.HeaderButtons(b, { owner = OWNER, close = false, frame = frame, extras = {
    { key = "restore", icon = "eye", glyph = "o" },
    { key = "sort", icon = "list", glyph = "=" },
  } })
  S.Header(frame, { right = hb.right })
  hb.extras.sort:SetShownState(false)
  local pts = spyPoints(hb.extras.restore)
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertTrue(#pts >= 1, "the replay placed it")
  local x = pts[#pts][4]
  assertEqual(x, -30, "restore at sort's old slot after the replay")
end)

test("header state: a raising onLayout is reported, and a lone HeaderButton shows and hides", function()
  local m, Skin, W = env()
  local handled
  m.geterrorhandler = function() return function(e) handled = e end end
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, onLayout = function() error("boom") end,
    extras = { { key = "a", glyph = "a" } } })
  local ok = pcall(hb.extras.a.SetShownState, hb.extras.a, false)
  assertTrue(ok, "the raise never reaches the caller")
  assertTrue(type(handled) == "string" and handled:find("boom", 1, true) ~= nil)
  local lone = W.HeaderButton(bar(m), { glyph = "x", shown = false })
  assertTrue(not lone:IsShown())
  lone:SetShownState(true)
  assertTrue(lone:IsShown())
  assertNil(Skin.painted[lone], "no owner, nothing recorded")
end)

-- ── the tint (minor 4, Ka0s Loot History #45 F50) ────────────────────────────────────────────

test("header state: SetTint rests the art in the token through the facade, and clearing puts icon.tint back", function()
  -- red under: WidgetsHeader minor 3, whose HeaderButton has no SetTint
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  assertNil(b:GetTint())
  b:SetTint("sem.good")
  assertEqual(b:GetTint(), "sem.good")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "sem.good"), "the art at rest in the tint")
  b:SetTint(false)
  assertNil(b:GetTint())
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "icon.tint"), "false: icon.tint again")
  b:SetTint("sem.bad")
  b:SetTint(nil)
  assertNil(b:GetTint())
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "icon.tint"), "nil: icon.tint again")
  b:SetTint("")
  assertNil(b:GetTint(), "an empty name is no tint")
end)

test("header state: a tinted mark lights text.link under the pointer and rests in its tint after", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  b:SetTint("sem.good")
  b:__fire("OnEnter")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "text.link"), "lit as any mark")
  b:SetTint("sem.bad")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "text.link"), "a tint set under the pointer stays lit")
  b:__fire("OnLeave")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "sem.bad"), "hover-out restores the tint")
end)

test("header state: the tint survives a skin switch", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  b:SetTint("sem.good")
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "sem.good"), "the new skin's sem.good")
  Skin:SetChoice(OWNER, "ka0s", "azeroth")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "azeroth", "sem.good"))
  b:SetTint(false)
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "icon.tint"), "cleared, the switch rests it in icon.tint")
end)

test("header state: a badge wins over a tint while badged, and the tint returns with the badge off", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local _, b = filterStrip(m, W)
  b:SetTint("sem.good")
  b:SetBadge(true)
  assertEqual(fillRGB(sq(b)), tokRGB(Skin, "ka0s", "icon.tint"), "the square as before")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ka0s", "win.bg"), "the mark dark on it, not tinted")
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "win.bg"), "and after a switch")
  b:SetBadge(false)
  assertEqual(vertexRGB(b.icon), tokRGB(Skin, "ember", "sem.good"), "the tint back")
end)

test("header state: without a skin owner, or with a token the skin cannot answer, a tint rests in icon.tint", function()
  local m, Skin, W = env()
  local hb = W.HeaderButtons(bar(m), { owner = "HBStateNoSkin", close = false,
    extras = { { key = "filter", icon = "ph:funnel", glyph = "Y" } } })
  local b = hb.extras.filter
  b:SetTint("sem.good")
  assertEqual(b:GetTint(), "sem.good", "kept")
  assertEqual(vertexRGB(b.icon), rgb(0.7, 0.7, 0.72), "Ka0s Default's icon.tint")
  b:__fire("OnEnter")
  assertEqual(vertexRGB(b.icon), rgb(1, 0.5, 0), "Ka0s Default's text.link")
  b:__fire("OnLeave")
  assertEqual(vertexRGB(b.icon), rgb(0.7, 0.7, 0.72))
  F.owner(Skin, OWNER)
  local _, o = filterStrip(m, W)
  o:SetTint("no.such.token")
  assertEqual(vertexRGB(o.icon), tokRGB(Skin, "ka0s", "icon.tint"), "an unknown token rests in icon.tint")
end)

test("header state: a word mark's label rests in the tint", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false,
    extras = { { key = "all", label = "All", width = 30 } } })
  local b = hb.extras.all
  local function label()
    local c = rawget(b.label, "__textColor")
    return rgb(c[1], c[2], c[3])
  end
  b:SetTint("sem.good")
  assertEqual(label(), tokRGB(Skin, "ka0s", "sem.good"))
  b:__fire("OnEnter")
  assertEqual(label(), tokRGB(Skin, "ka0s", "text.link"))
  b:__fire("OnLeave")
  assertEqual(label(), tokRGB(Skin, "ka0s", "sem.good"))
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(label(), tokRGB(Skin, "ember", "sem.good"), "after a switch")
  b:SetTint(nil)
  assertEqual(label(), tokRGB(Skin, "ember", "icon.tint"))
end)

test("header state: WidgetsHeader is at minor 4", function()
  local _, _, W = env()
  assertEqual(W.MODULES.WidgetsHeader, 4)
end)
