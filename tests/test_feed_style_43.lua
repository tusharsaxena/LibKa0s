-- tests/test_feed_style_43.lua -- LibKa0s-Feed-1.0's corner count, the icon's look and the bar's
-- opacity (Loot History #43, its feedback F45, F47 and F48; Feed minors 6 and 7): `layout.countEdge`,
-- `style.iconZoom`, `style.iconAlpha`, the icon border off the skin and `style.barAlpha`. Peeled
-- unchanged out of tests/test_feed_style.lua on layout-§1's size band (LKA-4 of Ka0sAddonsCommonTasks
-- docs/2026-12-08-COLLECTION_SWEEP); the bench is tests/fixture_feed_style.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local FS = dofile("tests/fixture_feed_style.lua")
local F = FS.F
local OWNER, copyContent, skinned, row = FS.OWNER, FS.copyContent, FS.skinned, FS.row
local regions, rgba, stringTitled, spy = FS.regions, FS.rgba, FS.stringTitled, FS.spy
local barParts, barFeed, measured = FS.barParts, FS.barFeed, FS.measured

-- == the corner count, the icon's look and the bar's opacity (Loot History #43, F45, F47, F48) ====

--- Every frame under `f`, depth first.
local function descendants(f, out)
  out = out or {}
  for _, child in ipairs({ f:GetChildren() }) do
    out[#out + 1] = child
    descendants(child, out)
  end
  return out
end

--- The row's icon texture (the one drawing `id`), or nil.
local function iconOf(r, id)
  for _, child in ipairs(descendants(r)) do
    for _, t in ipairs({ child:GetRegions() }) do
      if t:GetObjectType() == "Texture" and t.__texture == id then return t end
    end
  end
  return nil
end

--- The frame over the icon that holds the badge, and its BORDER textures (the style's icon edge).
local function iconEdges(r)
  for _, child in ipairs(descendants(r)) do
    if #regions(child, "FontString") > 0 then return regions(child, "Texture", "BORDER"), child end
  end
  return {}, nil
end

local function coords(icon)
  local c = { icon:GetTexCoord() }
  return ("%.2f,%.2f,%.2f,%.2f"):format(c[1], c[7], c[2], c[8])
end

test("feed style: defaults draw as before: the count after the title, the 0.08 crop, the skin's icon edge", function()
  local feed, m, _, S = skinned({ layout = { width = 200 } })
  local calls = spy(S, "IconBorder")
  feed:Push("a", { title = "A", count = "x2", icon = 134400 })
  local r = row(feed)
  local count, title = stringTitled(r, "x2"), stringTitled(r, "A")
  local p, rel, rp, x, y = count:GetPoint(1)
  assertEqual(table.concat({ p, rp, x, y }, " "), "TOPLEFT TOPRIGHT 4 0", "the count after the title's gap")
  assertTrue(rel == title)
  assertEqual(#calls, 1, "the skin draws the icon's edge")
  local icon = iconOf(r, 134400)
  assertEqual(coords(icon), "0.08,0.92,0.08,0.92")
  assertEqual(icon:GetAlpha(), 1)
  local edges = iconEdges(r)
  for _, e in ipairs(edges) do assertFalse(e:IsShown(), "no style edge on the icon") end
  local cfg = m.LibStub(F.MAJOR).__model.Snapshot({})
  assertFalse(cfg.layout.countEdge)
  assertEqual(cfg.style.iconZoom, 0.08); assertEqual(cfg.style.iconAlpha, 1); assertEqual(cfg.style.barAlpha, 1)
  assertTrue(cfg.style.iconBorderFromSkin)
  assertEqual(#m.__errors, 0)
end)

test("feed style: countEdge anchors the count at the right edge, the title ellipsizing before it", function()
  local long = ("w"):rep(30)
  local feed, m = F.feed({ content = copyContent, layout = { width = 200, countEdge = true },
    motion = { smooth = false } })
  feed:Push("a", { title = long, count = "x2" })
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  local count, title = stringTitled(r, "x2"), stringTitled(r, long)
  local p, rel, rp, x, y = count:GetPoint(1)
  assertEqual(table.concat({ p, rp, x, y }, " "), "TOPRIGHT TOPRIGHT -6 -6", "at the text box's top right")
  assertTrue(rel == r, "on the row")
  local tp, trel, trp, tx = title:GetPoint(1)
  assertEqual(table.concat({ tp, trp, tx }, " "), "TOPLEFT TOPLEFT 6")
  assertTrue(trel == r)
  assertEqual(title.__w, 188 - 20 - 4, "an unparted title bounded before the count and its gap")
  assertTrue(6 + title.__w < 200 - 6 - 20, "the title's right is left of the count")
  assertEqual(#m.__errors, 0)
end)

--- A 200 px countEdge feed (188 inside) with `payload` pushed, its strings 10 px a character.
local function edgeRow(payload)
  local feed, m = F.feed({ content = copyContent, layout = { width = 200, countEdge = true },
    motion = { smooth = false } })
  feed:Push("a", payload)
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  return r, m
end

test("feed style: countEdge bounds a parted title before a plain count, at the same corner", function()
  local long = ("w"):rep(30)
  local r, m = edgeRow({ titleParts = { long, "zz" }, count = "x3" })
  local count, title = stringTitled(r, "x3"), stringTitled(r, long)
  local p, rel, rp, x, y = count:GetPoint(1)
  assertEqual(table.concat({ p, rp, x, y }, " "), "TOPRIGHT TOPRIGHT -6 -6", "at the text box's top right")
  assertTrue(rel == r, "on the row")
  assertTrue(title ~= nil, "the title down to its first piece")
  assertEqual(title.__w, 188 - 20 - 4, "the parted title bounded before the count and its gap")
  assertEqual(#m.__errors, 0)
end)

test("feed style: countEdge keeps a parted count whole, a long parted title ellipsizing before it", function()
  local long = ("w"):rep(30)
  local r, m = edgeRow({ titleParts = { long, "q" }, countParts = { "x2", "5g" } })
  local count, title = stringTitled(r, "x2 5g"), stringTitled(r, long)
  assertTrue(count ~= nil, "both count pieces fit 188")
  assertEqual(count.__w or 0, 0, "the count unbounded, at its full width")
  assertTrue(title ~= nil, "the title down to its first piece")
  assertEqual(title.__w, 188 - 50 - 4, "the title bounded to what the count and its gap leave")
  assertEqual(#m.__errors, 0)
end)

test("feed style: countEdge keeps a parted count's first piece at full width before the title's", function()
  local long = ("w"):rep(30)
  local r, m = edgeRow({ prefix = "+", titleParts = { long, "q" }, countParts = { ("x"):rep(15), ("y"):rep(10) } })
  local count, title = stringTitled(r, ("x"):rep(15)), stringTitled(r, long)
  assertTrue(count ~= nil, "the count keeps its first piece, its second dropped")
  assertEqual(count.__w or 0, 0, "at its full width")
  assertEqual(title.__w, 188 - (10 + 3) - (150 + 4), "the title takes what the prefix and the count leave")
  assertEqual(#m.__errors, 0)
end)

test("feed style: countEdge mirrors under right alignment: the count at the left text edge", function()
  local feed = F.feed({ content = copyContent, layout = { width = 200, countEdge = true, align = "right" },
    motion = { smooth = false } })
  feed:Push("a", { title = "A", count = "x2", prefix = "+" })
  local r = row(feed)
  local count, title, prefix = stringTitled(r, "x2"), stringTitled(r, "A"), stringTitled(r, "+")
  local p, rel, rp, x, y = count:GetPoint(1)
  assertEqual(table.concat({ p, rp, x, y }, " "), "TOPLEFT TOPLEFT 6 -6")
  assertTrue(rel == r)
  local tp, trel, trp, tx = title:GetPoint(1)
  assertEqual(table.concat({ tp, trp, tx }, " "), "TOPRIGHT TOPRIGHT -6", "the title at the right edge")
  assertTrue(trel == r)
  local pp, prel = prefix:GetPoint(1)
  assertEqual(pp, "TOPRIGHT"); assertTrue(prel == title, "the prefix leftward of the title")
  -- Without a count the title line is today's.
  feed:Push("b", { title = "B" })
  local tb = stringTitled(r, "B") or stringTitled(F.rows(feed)[1], "B")
  assertEqual((tb:GetPoint(1)), "TOPRIGHT")
end)

test("feed style: iconZoom crops the texcoord, plain and skinned, loosening on a Refresh", function()
  local box = { style = { iconZoom = 0 } }
  local feed = F.feed({ content = copyContent, style = function() return box.style end })
  feed:Push("a", { title = "A", icon = 7 })
  local icon = iconOf(row(feed), 7)
  -- red under FeedRow minor 8: zoom 0 drew game icon art whole, its bevel showing (the owner's R11).
  assertEqual(coords(icon), "0.08,0.92,0.08,0.92", "zoom 0 on game icon art: floored at the crop")
  box.style = { iconZoom = 0.2 }
  feed:Refresh()
  assertEqual(coords(icon), "0.20,0.80,0.20,0.80")
  box.style = { iconZoom = 0.9 }
  feed:Refresh()
  assertEqual(coords(icon), "0.30,0.70,0.30,0.70", "clamped to 0.3")
  local sbox = { style = { iconZoom = 0.2 } }
  local sfeed, _, _, S = skinned({ style = function() return sbox.style end })
  local calls = spy(S, "IconBorder")
  sfeed:Push("a", { title = "A", icon = 8 })
  local sicon = iconOf(row(sfeed), 8)
  assertEqual(coords(sicon), "0.20,0.80,0.20,0.80", "through the skin's edge")
  assertEqual(calls[#calls][2].zoom, 0.2, "the zoom handed to the skin")
  sbox.style = { iconZoom = 0.1 }
  sfeed:Refresh()
  assertEqual(coords(sicon), "0.10,0.90,0.10,0.90", "a looser zoom loosens, the skin's tighten-only rule aside")
  sbox.style = { iconZoom = 0.05 }
  sfeed:Refresh()
  assertEqual(coords(sicon), "0.08,0.92,0.08,0.92", "down to the crop on game icon art, a stored 0.05 included")
end)

test("feed style: the crop's floor is for game icon art only; other art takes its iconZoom", function()
  -- R11 floors game icon art (a file id or an Interface\Icons\ path) at Core's ICON_CROP; a glyph or
  -- other art is the host's, so iconZoom 0 still draws it whole.
  local box = { style = { iconZoom = 0 } }
  local feed = F.feed({ content = copyContent, style = function() return box.style end })
  local glyph = "Interface\\AddOns\\Host\\libs\\LibKa0s\\media\\icons\\star"
  feed:Push("a", { title = "A", icon = glyph })
  assertEqual(coords(iconOf(row(feed), glyph)), "0.00,1.00,0.00,1.00", "zoom 0 on a glyph: whole")
  local path = "Interface\\Icons\\INV_Misc_QuestionMark"
  local feed2 = F.feed({ content = copyContent, style = function() return box.style end })
  feed2:Push("b", { title = "B", icon = path })
  assertEqual(coords(iconOf(row(feed2), path)), "0.08,0.92,0.08,0.92", "an Interface\\Icons path: floored")
end)

test("feed style: iconAlpha sets the icon texture's alpha", function()
  local feed = F.feed({ content = copyContent, style = { iconAlpha = 0.4 } })
  feed:Push("a", { title = "A", icon = 9 })
  assertEqual(iconOf(row(feed), 9):GetAlpha(), 0.4)
  local sfeed = skinned({ style = { iconAlpha = 0.25 } })
  sfeed:Push("a", { title = "A", icon = 9 })
  assertEqual(iconOf(row(sfeed), 9):GetAlpha(), 0.25)
end)

test("feed style: an icon border not from the skin draws the style's edge, the skin's hidden", function()
  local box = { style = {} }
  local feed, m, Skin, S = skinned({ style = function() return box.style end })
  local calls = spy(S, "IconBorder")
  feed:Push("a", { title = "A", icon = 10 })
  assertEqual(#calls, 1)
  local skinFrame = Skin.painted[calls[1][1]].regions.holder
  assertTrue(skinFrame:IsShown(), "the skin's edge drawn")
  box.style = { iconBorderFromSkin = false, iconBorderColor = { 1, 0, 0, 1 }, iconBorderSize = 2 }
  feed:Refresh()
  assertEqual(#calls, 1, "no S.IconBorder call off the skin")
  assertFalse(skinFrame:IsShown(), "the skin's edge put away")
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertFalse(skinFrame:IsShown(), "a skin switch's replay is put away again by the feed's repaint")
  local edges = iconEdges(row(feed))
  assertEqual(#edges, 4)
  for _, e in ipairs(edges) do
    assertTrue(e:IsShown())
    assertEqual(rgba(e.__color), "1.00,0.00,0.00,1.00")
  end
  assertEqual(edges[1].__h, 2, "iconBorderSize thick")
  assertEqual(coords(iconOf(row(feed), 10)), "0.08,0.92,0.08,0.92", "the crop without the skin's call")
  box.style = { iconBorderFromSkin = false, iconBorderStyle = "none" }
  feed:Refresh()
  for _, e in ipairs(edges) do assertFalse(e:IsShown(), "none: no edge") end
  box.style = {}
  feed:Refresh()
  assertTrue(skinFrame:IsShown(), "back on the skin")
  for _, e in ipairs(edges) do assertFalse(e:IsShown()) end
  assertEqual(#m.__errors, 0)
end)

test("feed style: an icon border off the skin takes an LSM style on a backdrop, and draws without a skin", function()
  local feed, m = F.feed({ content = copyContent,
    style = { iconBorderFromSkin = false, iconBorderStyle = "Glow", iconBorderSize = 3,
      iconBorderColor = { 0, 0, 1, 1 } } })
  local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
  LSM.Fetch = function(_, kind, key) if kind == "border" and key == "Glow" then return "path\\glow" end end
  feed:Push("a", { title = "A", icon = 11 })
  local r = row(feed)
  local edge
  for _, child in ipairs(descendants(r)) do
    local bd = child.GetBackdrop and child:GetBackdrop()
    if child ~= r and bd and bd.edgeFile == "path\\glow" then edge = child end
  end
  assertTrue(edge ~= nil, "the icon's LSM edge")
  assertEqual(edge:GetBackdrop().edgeSize, 3)
  assertEqual(rgba({ edge:GetBackdropBorderColor() }), "0.00,0.00,1.00,1.00")
  for _, e in ipairs(iconEdges(r)) do assertFalse(e:IsShown(), "no flat edge under the LSM one") end
  local plain = F.feed({ content = copyContent, style = { iconBorderFromSkin = false } })
  plain:Push("a", { title = "A", icon = 12 })
  local edges = iconEdges(row(plain))
  assertEqual(rgba(edges[1].__color), "0.00,0.00,0.00,1.00", "the default icon edge color, black")
  assertEqual(#m.__errors, 0)
end)

test("feed style: a spec's iconBorderColor wins over the style's", function()
  local feed = skinned({ style = { iconBorderFromSkin = false, iconBorderColor = { 1, 0, 0, 1 } } })
  feed:Push("a", { title = "A", icon = 13, iconBorderColor = { 0, 1, 0, 1 } })
  local edges = iconEdges(row(feed))
  assertEqual(rgba(edges[1].__color), "0.00,1.00,0.00,1.00")
end)

test("feed style: off the skin a spec.tint draws no ring over the icon's own edge", function()
  local purple = { 0.64, 0.21, 0.93, 1 }
  local box = { style = { iconBorderFromSkin = false, iconBorderColor = { 0, 0, 0, 1 } } }
  local feed, m = skinned({ style = function() return box.style end })
  feed:Push("a", { title = "A", icon = 14, tint = purple })
  local edges, over = iconEdges(row(feed))
  local tint = regions(over, "Texture", "OVERLAY")
  assertEqual(#tint, 4)
  for _, t in ipairs(tint) do assertFalse(t:IsShown(), "no tint ring over the own edge") end
  for _, e in ipairs(edges) do
    assertTrue(e:IsShown())
    assertEqual(rgba(e.__color), "0.00,0.00,0.00,1.00", "the own edge in the own color")
  end
  box.style = {}
  feed:Refresh()
  for _, t in ipairs(tint) do assertTrue(t:IsShown(), "on the skin the tint ring is back") end
  local byQuality = skinned({ style = { iconBorderFromSkin = false, iconBorderColor = { 0, 0, 0, 1 } } })
  byQuality:Push("b", { title = "B", icon = 15, tint = purple, iconBorderColor = purple })
  local own = iconEdges(row(byQuality))
  assertEqual(rgba(own[1].__color), "0.64,0.21,0.93,1.00", "the host's quality color on the own edge")
  assertEqual(#m.__errors, 0)
end)

test("feed style: barAlpha applies under barColorFromSkin", function()
  local feed, _, _, S = skinned({ style = { barAlpha = 0.2 }, motion = { timerBar = true, smooth = false } })
  local calls = spy(S, "BarTexture")
  feed:Push("a", { title = "A" })
  local a = select(4, S.BarFillColor()) or 1
  assertTrue(math.abs(calls[1][5] - a * 0.2) < 1e-9, "the skin's alpha times barAlpha")
  local plain = skinned({ style = { barAlpha = 0.5, barTextureFromSkin = false },
    motion = { timerBar = true, smooth = false } })
  plain:Push("a", { title = "A" })
  local bar = barParts(row(plain))
  assertTrue(math.abs(bar.__color[4] - a * 0.5) < 1e-9, "flat, in the skin's color, at barAlpha")
end)

test("feed style: barAlpha applies to the swatch", function()
  local feed = barFeed({ barAlpha = 0.5, barColor = { 1, 0, 0, 0.8 } })
  local bar = barParts(row(feed))
  assertEqual(rgba(bar.__color), "1.00,0.00,0.00,0.40")
end)
