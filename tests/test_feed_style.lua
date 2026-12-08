-- tests/test_feed_style.lua -- LibKa0s-Feed-1.0's rows over the owner's skin (FeedRow.lua).
--
-- The skinned path runs on the real Skin major (tests/fixture_feed.lua's `skinned` bench): the fill
-- through S.Shell and its keepEdge override, the border's style and color order, every string
-- through S.HudFont, the text color order, the icon's crop and edge, the glow's color and blend,
-- and a skin switch repainting live rows. The degraded path (no Skin, an unregistered owner, no
-- Core facade) draws the plain look without a raise. The container's layering is here too.

--
-- The corner count, the icon's look and the bar's opacity (Loot History #43) are
-- tests/test_feed_style_43.lua's, and the helpers both suites read tests/fixture_feed_style.lua's
-- (LKA-4 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP).

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local FS = dofile("tests/fixture_feed_style.lua")
local F = FS.F
local OWNER, copyContent, skinned, row = FS.OWNER, FS.copyContent, FS.skinned, FS.row
local regions, rgba, stringTitled, spy = FS.regions, FS.rgba, FS.stringTitled, FS.spy
local barParts, barFeed, measured = FS.barParts, FS.barFeed, FS.measured

--- The row's own fill (BACKGROUND, sublevel -6).
local function fill(frame) return regions(frame, "Texture", "BACKGROUND", -6)[1] end

--- The row's edges (BORDER).
local function edgeColor(frame)
  local e = regions(frame, "Texture", "BORDER")[1]
  return e.__color and rgba(e.__color), e
end

-- == the container's layering =================================================================

test("feed style: the container is HIGH, not toplevel, clamped and mouse-off; rows sit above it", function()
  local feed = F.feed()
  feed:Push("a", { title = "A" })
  local c = feed:Frame()
  assertEqual(c.__strata, "HIGH")
  assertFalse(c.__toplevel, "never raised over a window the player clicks")
  assertTrue(c.__clamped)
  assertFalse(c.__mouse, "the container takes no mouse itself")
  local r = row(feed)
  assertTrue(r.__parent == c, "a row is the container's child")
  assertEqual(r:GetFrameLevel(), c:GetFrameLevel() + 1, "the first row's band starts one over the container")
  assertTrue(r.__mouse, "rows take the mouse unless click-through")
  local glow
  for _, child in ipairs({ r:GetChildren() }) do
    for _, t in ipairs({ child:GetRegions() }) do
      if t.GetBlendMode and t:GetBlendMode() == "ADD" then glow = child end
    end
  end
  assertTrue(glow ~= nil, "the glow holder is a child of the row")
  assertEqual(glow:GetFrameLevel(), r:GetFrameLevel() + 5, "at the top of the row's band")
end)

--- Every level a row's band holds: the row's own and each descendant frame's.
local function bandOf(r)
  local out = { r:GetFrameLevel() }
  local function walk(f)
    for _, child in ipairs({ f:GetChildren() }) do
      out[#out + 1] = child:GetFrameLevel()
      walk(child)
    end
  end
  walk(r)
  table.sort(out)
  return out
end

test("feed style: overlapping rows and peer feeds sit in distinct level bands (frame-layering-§3)", function()
  local feed, m, _, Feed = F.feed({ content = copyContent, motion = { smooth = false } })
  feed:Push("a", { title = "A", icon = 1 })
  feed:Push("b", { title = "B", icon = 1, highlight = true })
  local ra, rb = F.row(feed, "A"), F.row(feed, "B")
  local A, B = bandOf(ra), bandOf(rb)
  assertTrue(A[#A] < B[1] or B[#B] < A[1], "the two rows' bands do not overlap")
  for _, band in ipairs({ A, B }) do
    for i = 2, #band do assertTrue(band[i] > band[i - 1], "each frame of a row has a level of its own") end
  end
  -- A row dropped by Dismiss fades where it stood while the other slides into its place: its band
  -- is still its own.
  assertTrue(feed:Dismiss("b"))
  assertEqual(bandOf(rb)[1], B[1], "a dropping row keeps its band")
  local second = Feed:New({ content = copyContent })
  second:Push("x", { title = "X" })
  local c1, c2 = feed:Frame():GetFrameLevel(), second:Frame():GetFrameLevel()
  assertTrue(c2 - c1 >= 121, "the next feed's base clears the first feed's whole band")
  assertEqual(#m.__errors, 0)
end)

-- == the fill =================================================================================

test("feed style: from the skin the fill is S.Shell with noTopBar and noBands, recorded", function()
  local feed, _, Skin = skinned()
  feed:Push("a", { title = "A" })
  local r = row(feed)
  local rec = Skin.painted[r]
  assertTrue(rec ~= nil and rec.calls.Shell ~= nil, "the row is a Shell, recorded for a skin switch")
  local opts = rec.calls.Shell[1]
  assertTrue(opts.noTopBar, "no title band on a row")
  assertTrue(opts.noBands)
  assertNil(opts.keepEdge, "the skin's own fill")
  assertFalse(fill(r):IsShown(), "the row's own fill stays hidden")
  assertTrue(rec.regions.fill ~= nil and rec.regions.fill:IsShown(), "the skin's fill shows")
end)

test("feed style: each bgType override draws the row's own fill over a keepEdge Shell record", function()
  local lsm = { ["background:Marble"] = "path\\marble" }
  local cases = {
    { style = { bgColorFromSkin = false, bgType = "solid", bgColor = { 0.1, 0.2, 0.3, 0.4 } },
      check = function(t) assertEqual(rgba(t.__color), "0.10,0.20,0.30,0.40", "solid") end },
    { style = { bgColorFromSkin = false, bgType = "none" },
      check = function(t) assertFalse(t:IsShown(), "none") end },
    { style = { bgColorFromSkin = false, bgType = "gradient", bgColor = { 1, 0, 0, 1 }, bgColor2 = { 0, 0, 1, 1 } },
      check = function(t)
        assertEqual(t.__gradient.orientation, "HORIZONTAL", "gradient")
        assertEqual(t.__gradient.min.r, 1); assertEqual(t.__gradient.max.b, 1)
      end },
    { style = { bgColorFromSkin = false, bgType = "texture", bgTexture = "Marble", bgColor = { 1, 1, 1, 0.5 } },
      check = function(t) assertEqual(t.__texture, "path\\marble", "texture through LSM") end },
    { style = { bgColorFromSkin = false, bgType = "texture", bgTexture = "Absent", bgColor = { 0.5, 0.5, 0.5, 1 } },
      check = function(t) assertEqual(rgba(t.__color), "0.50,0.50,0.50,1.00", "an absent name is solid") end },
  }
  for i, c in ipairs(cases) do
    local feed, m, Skin = skinned({ style = c.style })
    local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    LSM.Fetch = function(_, kind, key) return lsm[kind .. ":" .. tostring(key)] end
    feed:Push("a", { title = "A" })
    local r = row(feed)
    c.check(fill(r))
    local opts = Skin.painted[r].calls.Shell[1]
    assertTrue(opts.keepEdge, "case " .. i .. ": a skin repaint leaves the host's fill alone")
    assertTrue(opts.noTopBar and opts.noBands, "case " .. i)
  end
end)

test("feed style: a Refresh from the skin's fill to an override hides the skin's fill", function()
  local style = {}
  local feed, _, Skin = skinned({ style = function() return style end })
  feed:Push("a", { title = "A" })
  local r = row(feed)
  assertTrue(Skin.painted[r].regions.fill:IsShown())
  style = { bgColorFromSkin = false, bgType = "none" }
  feed:Refresh()
  assertFalse(Skin.painted[r].regions.fill:IsShown(), "the skin's fill no longer draws under the host's")
  assertFalse(fill(r):IsShown())
end)

-- == the border ===============================================================================

test("feed style: BarBorder is called with the style's triple and its companion", function()
  local feed, _, _, S = skinned({ style = { borderStyle = "Solid", borderSize = 2, borderStyleFromSkin = false } })
  local calls = spy(S, "BarBorder")
  feed:Push("a", { title = "A" })
  assertTrue(#calls >= 1, "S.BarBorder asked")
  local a = calls[1]
  assertEqual(a[1], "Solid"); assertEqual(a[2], true); assertEqual(a[3], 2); assertEqual(a[4], false)
  local _, edge = edgeColor(row(feed))
  assertEqual(edge.__h, 2, "the edge drawn at the answered size")
end)

test("feed style: the border color is tint, then class, then the skin's, then the custom color", function()
  local tint = { 0.9, 0.1, 0.1, 1 }
  local function colorFor(style, payloadTint, classOn)
    local feed, m, Skin = skinned({ style = style })
    if classOn then m.LibStub("LibKa0s-Core-1.0").ClassColor = function() return 0.2, 0.4, 0.6 end end
    feed:Push("a", { title = "A", tint = payloadTint })
    return (edgeColor(row(feed))), Skin
  end
  assertEqual(colorFor({ borderTint = true, borderClass = true }, tint, true), "0.90,0.10,0.10,1.00",
    "the tint wins")
  assertEqual(colorFor({ borderTint = true, borderClass = true }, nil, true), "0.20,0.40,0.60,1.00",
    "no tint: the class color")
  local got, Skin = colorFor({}, tint, true)
  local want = Skin:Token(OWNER, "bar.border")
  assertEqual(got, rgba(want), "neither on: the skin's bar.border")
  assertEqual(colorFor({ borderColorFromSkin = false, borderColor = { 0.3, 0.6, 0.9, 1 } }, tint, true),
    "0.30,0.60,0.90,1.00", "off the skin: the custom color")
end)

-- == fonts and text colors ====================================================================

test("feed style: every string goes through S.HudFont and none through a bare SetFont", function()
  local feed, _, _, S = skinned()
  local calls = spy(S, "HudFont")
  feed:Push("a", { title = "A", prefix = "P", count = "x2", badge = "9", sub = "s",
    lines = { { left = "l1", right = "r1" } } })
  assertEqual(#calls, 11, "the title, prefix, count, sub, badge and three lines of two")
  local r = row(feed)
  local strings = regions(r, "FontString")
  for _, child in ipairs({ r:GetChildren() }) do
    for _, g in ipairs({ child:GetChildren() }) do
      for _, fs in ipairs({ g:GetRegions() }) do
        if fs:GetObjectType() == "FontString" then strings[#strings + 1] = fs end
      end
    end
  end
  assertEqual(#strings, 11)
  for _, fs in ipairs(strings) do
    assertNil(fs.__font, "no string has a SetFont of its own")
    assertTrue(fs.__fontObject ~= nil, "each wears a font object")
  end
  assertEqual(calls[1][1], stringTitled(r, "A"), "the title first")
  assertEqual(calls[1][2].size, S.HudFontSize(12, true), "the title at fontSize, through HudFontSize")
  assertEqual(calls[2][2].size, S.HudFontSize(10, true), "the rest at fontSize2")
end)

test("feed style: the text color is the spec's, then the class's, then the skin's, then the custom", function()
  local function titleColor(style, own, classOn)
    local feed, m, _, S = skinned({ style = style })
    if classOn then m.LibStub("LibKa0s-Core-1.0").ClassColor = function() return 0.2, 0.4, 0.6 end end
    feed:Push("a", { title = "A", titleColor = own, sub = "s" })
    local r = row(feed)
    return rgba({ stringTitled(r, "A"):GetTextColor() }), S, r
  end
  assertEqual(titleColor({ fontClass = true }, { 1, 0, 0, 1 }, true), "1.00,0.00,0.00,1.00", "the spec's own")
  assertEqual(titleColor({ fontClass = true }, nil, true), "0.20,0.40,0.60,1.00", "the class's")
  local got, S, r = titleColor({}, nil, true)
  assertEqual(got, rgba({ S.HudTextColor() }), "the skin's HUD text color for the title")
  assertEqual(rgba({ stringTitled(r, "s"):GetTextColor() }), rgba({ S.HudLabelColor() }),
    "the skin's HUD label color for the rest")
  assertEqual(titleColor({ fontColorFromSkin = false, fontColor = { 0.5, 0.5, 0.1, 1 } }, nil, false),
    "0.50,0.50,0.10,1.00", "off the skin: the custom color")
end)

-- == the icon and the glow ====================================================================

test("feed style: the icon is cropped at 0.07 through S.IconBorder with hud on", function()
  local feed, _, _, S = skinned()
  local calls = spy(S, "IconBorder")
  feed:Push("a", { title = "A", icon = 134400 })
  assertEqual(#calls, 1)
  assertTrue(calls[1][2].hud == true and calls[1][2].fromSkin == true, "the HUD's icon edge, from the skin")
  local icon = calls[1][2].icon
  assertEqual(icon.__texture, 134400)
  local c = { icon:GetTexCoord() }
  assertTrue(math.abs(c[1] - 0.07) < 1e-9 and math.abs(c[7] - 0.93) < 1e-9, "cropped at 0.07")
end)

test("feed style: the glow is the highlight's color, then the skin's glow, then the custom, in ADD", function()
  local function glowOf(style, highlight)
    local feed, _, _, S = skinned({ style = style })
    feed:Push("a", { title = "A", highlight = highlight })
    local r = row(feed)
    for _, child in ipairs({ r:GetChildren() }) do
      local t = ({ child:GetRegions() })[1]
      if t and t.GetBlendMode and t:GetBlendMode() == "ADD" then
        return rgba(t.__vertex or { 1, 1, 1, 1 }), child, S, feed, t
      end
    end
  end
  local got, holder, _, feed, strip = glowOf({}, { 0.1, 0.9, 0.2, 1 })
  assertEqual(got, "0.10,0.90,0.20,1.00", "a highlight color wins")
  assertTrue(holder:IsShown())
  assertEqual(strip.__texture, "Interface\\Buttons\\WHITE8X8")
  assertTrue(F.clock(feed) ~= nil, "a highlighted row keeps the clock for its breath")
  local skinGot, _, S = glowOf({}, true)
  assertEqual(skinGot, rgba({ S.GlowColor() }), "true: the skin's glow color")
  assertEqual((glowOf({ glowColorFromSkin = false, glowColor = { 0.3, 0.3, 0.9, 1 } }, true)),
    "0.30,0.30,0.90,1.00", "off the skin: the custom color")
  local _, off = glowOf({}, nil)
  assertFalse(off:IsShown(), "no highlight, no glow")
end)

--- The glow holder of `frame` (the child whose strips draw in ADD) and its four strips.
local function glowParts(frame)
  for _, child in ipairs({ frame:GetChildren() }) do
    local strips = { child:GetRegions() }
    if strips[1] and strips[1].GetBlendMode and strips[1]:GetBlendMode() == "ADD" then return child, strips end
  end
end

--- The strips' widths: the top and bottom strips' heights, the left and right strips' widths.
local function stripSizes(strips)
  local out = {}
  for i, s in ipairs(strips) do out[i] = tostring(i <= 2 and s.__h or s.__w) end
  return table.concat(out, ",")
end

--- A highlighted row on a feed whose style the case may swap, and the shell's Animate captured, so a
--- case draws the breath at a clock time of its own. Answers the feed, the box, the row record and
--- the unwrapped Animate.
local function glowFeed(style)
  local box = { style = style or {} }
  local feed, _, _, Feed = F.feed({ content = copyContent, style = function() return box.style end,
    motion = { smooth = false } })
  local animate, rec = Feed.__row.Animate, nil
  Feed.__row.Animate = function(R, ...) rec = rec or R; return animate(R, ...) end
  feed:Push("a", { title = "A", highlight = true })
  F.step(feed, 0.01)
  return feed, box, rec, animate
end

local function near(a, b, what) assertTrue(math.abs(a - b) < 1e-9, what .. ": " .. tostring(a) .. " ~= " .. tostring(b)) end

test("feed style: the glow's strips are 2 UI units and its breath runs 0.35 + 0.35 sin, untouched (minor 7)", function()
  local feed, _, R, animate = glowFeed({})
  local holder, strips = glowParts(row(feed))
  assertEqual(#strips, 4)
  assertEqual(stripSizes(strips), "2,2,2,2", "the old GLOW_SIZE on every edge")
  for _, t in ipairs({ 0, math.pi / 8, 0.3, 1.1, 2.5 }) do
    animate(R, 0, t)
    near(holder:GetAlpha(), 0.35 + 0.35 * math.sin(t * 4), "the old breath at " .. t)
  end
end)

test("feed style: glowThickness sizes the strips and glowIntensity is the breath's peak, half its midline", function()
  local feed, _, R, animate = glowFeed({ glowThickness = 1, glowIntensity = 0.4 })
  local holder, strips = glowParts(row(feed))
  assertEqual(stripSizes(strips), "1,1,1,1", "1 px on every edge")
  animate(R, 0, math.pi / 8)
  near(holder:GetAlpha(), 0.4, "the peak")
  animate(R, 0, 0)
  near(holder:GetAlpha(), 0.2, "the midline, half the peak")
  animate(R, 0, 3 * math.pi / 8)
  near(holder:GetAlpha(), 0, "the trough")
  local wide = glowFeed({ glowThickness = 9, glowIntensity = 5 })
  assertEqual(stripSizes(select(2, glowParts(row(wide)))), "4,4,4,4", "clamped to 4 units")
end)

test("feed style: a Refresh re-hangs the glow and re-reads its peak on the live row", function()
  local feed, box, R, animate = glowFeed({})
  local holder, strips = glowParts(row(feed))
  box.style = { glowThickness = 3, glowIntensity = 0.5 }
  feed:Refresh()
  assertEqual(stripSizes(strips), "3,3,3,3", "re-hung at 3 px")
  animate(R, 0, math.pi / 8)
  near(holder:GetAlpha(), 0.5, "the new peak")
  box.style = {}
  feed:Refresh()
  assertEqual(stripSizes(strips), "2,2,2,2", "back to the default")
  animate(R, 0, math.pi / 8)
  near(holder:GetAlpha(), 0.7, "and the default peak")
end)

test("feed style: a skin switch keeps the glow's thickness and peak", function()
  local feed, _, Skin = skinned({ style = { glowThickness = 1, glowIntensity = 0.4 } })
  feed:Push("a", { title = "A", highlight = true })
  local holder, strips = glowParts(row(feed))
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(stripSizes(strips), "1,1,1,1", "still 1 px")
  F.step(feed, 0.01)
  assertTrue(holder:GetAlpha() <= 0.4 + 1e-9, "the breath stays under the peak")
end)

-- == the skin switch ==========================================================================

test("feed style: a skin switch repaints the live rows through content", function()
  local n = 0
  local feed, _, Skin = skinned({ content = function(spec) n = n + 1; spec.title = "A" end })
  feed:Push("a", {}); feed:Push("b", {})
  local before = n
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(n, before + 2, "every live row's content re-ran")
end)

-- == the degraded look ========================================================================

local function assertDegraded(feed, m, why)
  assertEqual(feed:Push("a", { title = "A", icon = 1, tint = { 1, 0, 0, 1 }, sub = "s", highlight = true }), "new",
    why)
  local r = row(feed)
  assertEqual(rgba(fill(r).__color), "0.00,0.00,0.00,0.70", why .. ": the plain fill")
  assertEqual((edgeColor(r)), "0.30,0.30,0.30,1.00", why .. ": the plain edge")
  assertEqual(stringTitled(r, "A").__fontObject, "GameFontHighlight", why .. ": the client's title font")
  assertEqual(stringTitled(r, "s").__fontObject, "GameFontHighlightSmall", why .. ": and its small one")
  assertEqual(rgba({ stringTitled(r, "A"):GetTextColor() }), "1.00,1.00,1.00,1.00", why .. ": white text")
  assertEqual(#m.__errors, 0, why .. ": nothing raised")
  F.step(feed, 0.1)
end

test("feed style: the degraded look draws without Skin, an unregistered owner or a Core facade", function()
  local feed, m = F.feed({ owner = OWNER, content = copyContent, motion = { timerBar = true } })
  assertDegraded(feed, m, "no Skin major")
  local feed2, m2 = skinned({ motion = { timerBar = true } }, true)
  assertDegraded(feed2, m2, "an unregistered owner")
  local feed3, m3 = skinned({ motion = { timerBar = true } })
  m3.LibStub("LibKa0s-Core-1.0").__SkinFacade = nil
  assertDegraded(feed3, m3, "no Core facade")
  local icon = nil
  for _, child in ipairs({ row(feed):GetChildren() }) do
    for _, t in ipairs({ child:GetRegions() }) do
      if t:GetObjectType() == "Texture" and t.__texture == 1 then icon = t end
    end
  end
  assertTrue(icon ~= nil, "the icon drawn")
  local c = { icon:GetTexCoord() }
  assertTrue(math.abs(c[1] - 0.07) < 1e-9, "cropped at 0.07 without the skin too")
end)

test("feed style: the countdown bar follows the hold, flat white without a skin", function()
  local feed, _, _, Feed = F.feed({ content = copyContent, motion = { timerBar = true, smooth = false } })
  feed:Push("a", { title = "A" })
  for _ = 1, 10 do F.step(feed, Feed.ENTER_TIME / 10) end
  local bar
  for _, t in ipairs(regions(row(feed), "Texture", "ARTWORK")) do bar = bar or t end
  for _ = 1, 25 do F.step(feed, Feed.HOLD / 50) end
  assertTrue(bar:IsShown(), "the bar shows while holding")
  assertEqual(rgba(bar.__color), "1.00,1.00,1.00,1.00", "flat white")
  local full = Feed.WIDTH - 2
  assertTrue(math.abs(bar.__w - math.floor(full * 0.5 + 0.5)) <= 1, "half the hold left, half the width")
end)

-- == the countdown bar's look (Loot History feedback F25) ======================================


local function point(region)
  local p, rel, relPoint, x, y = region:GetPoint(1)
  return table.concat({ tostring(p), tostring(relPoint), tostring(x), tostring(y) }, " "), rel
end

local function inner(Feed) return Feed.WIDTH - 2 end

test("feed style: an untouched bar draws as before: the foot, from the left, 2 px, draining, no track", function()
  local feed, m, Feed = barFeed(nil, 0.6)
  local r = row(feed)
  local bar, track = barParts(r)
  local p, rel = point(bar)
  assertEqual(p, "BOTTOMLEFT BOTTOMLEFT 1 1", "anchored at the foot's edge inset")
  assertTrue(rel == r, "on the row")
  assertEqual(bar:GetNumPoints(), 1, "one point: the width is the bar's own")
  assertEqual(bar.__h, 2, "BAR_HEIGHT")
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.6 + 0.5), "0.6 of the hold left, drained")
  assertNil(track, "no track region is made for a host that asks for none")
  assertEqual(#m.__errors, 0)
end)

test("feed style: barPosition top runs the bar along the row's top inner edge, the row unmoved", function()
  local feedB = barFeed({})
  local feedT = barFeed({ barPosition = "top" })
  local bar = barParts(row(feedT))
  assertEqual((point(bar)), "TOPLEFT TOPLEFT 1 -1", "the top edge inset")
  assertEqual(row(feedT).__h, row(feedB).__h, "the row's height does not move with the bar")
  assertEqual(bar.__w, barParts(row(feedB)).__w, "the same width")
end)

test("feed style: barFrom right anchors the bar at the right edge, at the foot or the top", function()
  local bar = barParts(row(barFeed({ barFrom = "right" })))
  assertEqual((point(bar)), "BOTTOMRIGHT BOTTOMRIGHT -1 1")
  local top = barParts(row(barFeed({ barFrom = "right", barPosition = "top" })))
  assertEqual((point(top)), "TOPRIGHT TOPRIGHT -1 -1")
end)

test("feed style: barDirection fill draws 1 - frac, growing from empty over the hold", function()
  local feed, _, Feed = barFeed({ barDirection = "fill" }, 0.6)
  local bar = barParts(row(feed))
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.4 + 0.5), "0.6 left: 0.4 filled")
  F.settle(feed, Feed.HOLD * 0.4)
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.8 + 0.5), "0.2 left: 0.8 filled")
  assertTrue(bar:IsShown())
end)

test("feed style: barHeight sizes the bar, clamped to 1..12", function()
  assertEqual(barParts(row(barFeed({ barHeight = 6 }))).__h, 6)
  assertEqual(barParts(row(barFeed({ barHeight = 0 }))).__h, 1)
  assertEqual(barParts(row(barFeed({ barHeight = 99 }))).__h, 12)
  assertEqual(barParts(row(barFeed({ barHeight = "thick" }))).__h, 2)
end)

-- == the bar on the pixel grid (Loot History feedback round 2, F38) =============================
-- barHeight is UI units; the drawn height is max(1, round(barHeight * pixels per unit)) whole
-- physical pixels (the owner's ruling of 2026-12-01), so every bar of one height draws alike.

local FACTOR, SCALE = 768 / 1440, 0.9   -- PixelUtil's factor and the row's effective scale

--- A bar feed on a client with PixelUtil whose frames answer a fractional effective scale; `n`
--- rows pushed (one by default). Answers the feed, the mock and one physical pixel in UI units.
local function pixelBarFeed(style, factor, scale, n)
  factor, scale = factor or FACTOR, scale or SCALE
  local feed, m, _, Feed = F.feed({ content = copyContent, style = style,
    motion = { timerBar = true, smooth = false } }, { before = function(m)
      m.PixelUtil = { GetPixelToUIUnitFactor = function() return factor end }
      local create = m.CreateFrame
      m.CreateFrame = function(...)
        local f = create(...)
        rawset(f, "GetEffectiveScale", function() return scale end)
        return f
      end
    end })
  for i = 1, n or 1 do feed:Push("k" .. i, { title = "T" .. i }) end
  F.settle(feed, Feed.ENTER_TIME + Feed.HOLD * 0.4)
  return feed, m, factor / scale
end

--- `v` UI units as physical pixels of `px` units each, and whether that is a whole number.
local function pixels(v, px)
  local n = v / px
  return n, math.abs(n - math.floor(n + 0.5)) < 1e-9
end

--- Asserts `v` is exactly `want` whole physical pixels of `px` units.
local function assertPixels(v, px, want, what)
  local n, whole = pixels(v, px)
  assertTrue(whole and math.floor(n + 0.5) == want, what .. ": " .. want .. " px wanted, got " .. n)
end

test("feed style: barHeight 1 at 1.6875 px per unit rounds to 2 whole pixels, its offsets on the grid", function()
  for _, st in ipairs({ { barHeight = 1 }, { barHeight = 1, barPosition = "top", barFrom = "right" } }) do
    local feed, m, px = pixelBarFeed(st)
    local bar = barParts(row(feed))
    assertPixels(bar.__h, px, 2, "round(1.6875), not one pixel")
    local _, _, _, x, y = bar:GetPoint(1)
    local nx, wx = pixels(x, px)
    local ny, wy = pixels(y, px)
    assertTrue(wx and wy, "the anchor offsets are whole pixels: " .. nx .. ", " .. ny)
    assertEqual(math.abs(math.floor(nx + 0.5)), 2, "the 1-unit border inset: 1.69 px, to 2")
    assertEqual(#m.__errors, 0)
  end
end)

test("feed style: barHeight is UI units snapped to whole pixels, the track's height and offsets too", function()
  local feed, _, px = pixelBarFeed({ barHeight = 3, barTrack = true })
  local bar, track = barParts(row(feed))
  assertPixels(bar.__h, px, 5, "3 units at 1.6875 px each: round(5.0625)")
  assertPixels(track.__h, px, 5, "the track matches")
  for i = 1, track:GetNumPoints() do
    local _, _, _, x, y = track:GetPoint(i)
    local _, wx = pixels(x, px)
    local _, wy = pixels(y, px)
    assertTrue(wx and wy, "track point " .. i .. " on the grid")
  end
end)

test("feed style: at 2.8 px per unit barHeight 2 draws round(5.6) = 6 pixels, 6 / 2.8 units", function()
  local feed, m, px = pixelBarFeed({ barHeight = 2 }, 0.5, 1.4)
  local bar = barParts(row(feed))
  assertPixels(bar.__h, px, 6, "round(5.6)")
  assertTrue(math.abs(bar.__h - 6 / 2.8) < 1e-9, "SetHeight in UI units: 6 / 2.8, got " .. bar.__h)
  assertEqual(#m.__errors, 0)
end)

test("feed style: under one pixel per unit barHeight 1 still draws one whole pixel", function()
  for _, scale in ipairs({ 0.7, 0.4 }) do
    local feed, _, px = pixelBarFeed({ barHeight = 1 }, 1, scale)
    assertPixels(barParts(row(feed)).__h, px, 1, "max(1, round(" .. scale .. "))")
  end
end)

test("feed style: at one pixel per unit the default bar is the old 2 units", function()
  local feed, _, px = pixelBarFeed({}, 1, 1)
  assertEqual(px, 1)
  assertEqual(barParts(row(feed)).__h, 2, "BAR_HEIGHT, unchanged")
end)

test("feed style: rows at different fractional positions draw bars of equal whole-pixel height", function()
  local feed, _, px = pixelBarFeed({ barHeight = 1 }, 0.5, 1.4, 3)
  local rows = F.rows(feed)
  assertTrue(#rows >= 2, "several rows live, got " .. #rows)
  local h = barParts(rows[1]).__h
  for i, r in ipairs(rows) do
    assertPixels(barParts(r).__h, px, 3, "row " .. i .. ": round(2.8)")
    assertEqual(barParts(r).__h, h, "row " .. i .. " draws the first row's height")
  end
end)

test("feed style: barTrack draws a full-width track under the bar, shown and hidden with it", function()
  local feed, m, Feed = barFeed({ barTrack = true, barHeight = 4, barFrom = "right" }, 0.6)
  local r = row(feed)
  local bar, track = barParts(r)
  assertTrue(track ~= nil, "the track region")
  assertTrue(track:IsShown() and bar:IsShown(), "shown with the bar")
  assertEqual(track:GetNumPoints(), 2, "both inner edges: it spans the inner width")
  local p1 = { track:GetPoint(1) }
  local p2 = { track:GetPoint(2) }
  assertEqual(table.concat({ p1[1], p1[4], p1[5] }, " "), "BOTTOMLEFT 1 1")
  assertEqual(table.concat({ p2[1], p2[4], p2[5] }, " "), "BOTTOMRIGHT -1 1")
  assertEqual(track.__h, 4, "at the bar's height")
  assertEqual(rgba(track.__color), "0.00,0.00,0.00,0.50", "the default track color without a skin")
  F.settle(feed, Feed.HOLD * 0.6 + 0.5)   -- into the fade: no bar
  assertFalse(bar:IsShown(), "the fade draws no bar")
  assertFalse(track:IsShown(), "and no track")
  assertEqual(#m.__errors, 0)
  -- A stored color, off the skin; a top track.
  local feed2 = barFeed({ barTrack = true, barPosition = "top", barTrackColor = { 0.2, 0.4, 0.6, 1 } })
  local _, track2 = barParts(row(feed2))
  assertEqual(table.concat({ (track2:GetPoint(1)), (track2:GetPoint(2)) }, " "), "TOPLEFT TOPRIGHT")
  assertEqual(rgba(track2.__color), "0.20,0.40,0.60,1.00", "barTrackColor when the skin answers none")
end)

test("feed style: the track follows the skin's bar.bg unless its companion is off", function()
  local feed, _, Skin = skinned({ style = { barTrack = true }, motion = { timerBar = true, smooth = false } })
  feed:Push("a", { title = "A" })
  F.settle(feed, 1)
  local _, track = barParts(row(feed))
  assertEqual(rgba(track.__color), rgba(Skin:Token(OWNER, "bar.bg")), "the skin's bar.bg")
  local feed2 = skinned({ style = { barTrack = true, barTrackColorFromSkin = false, barTrackColor = { 1, 0, 0, 1 } },
    motion = { timerBar = true, smooth = false } })
  feed2:Push("a", { title = "A" })
  F.settle(feed2, 1)
  local _, track2 = barParts(row(feed2))
  assertEqual(rgba(track2.__color), "1.00,0.00,0.00,1.00", "the companion off: barTrackColor")
end)

test("feed style: a Refresh that only flips the bar's direction re-sizes it, the clock unmoved", function()
  local feed, _, Feed, box = barFeed({}, 0.6)
  local bar = barParts(row(feed))
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.6 + 0.5))
  box.style = { barDirection = "fill" }
  feed:Refresh()
  F.step(feed, 0)
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.4 + 0.5), "the same frac, drawn filled")
  box.style = { barDirection = "fill", barFrom = "right", barPosition = "top", barHeight = 7 }
  feed:Refresh()
  F.step(feed, 0)
  assertEqual((point(bar)), "TOPRIGHT TOPRIGHT -1 -1", "re-anchored")
  assertEqual(bar.__h, 7, "re-sized")
  box.style = { barTrack = true }
  feed:Refresh()
  F.step(feed, 0)
  local _, track = barParts(row(feed))
  assertTrue(track ~= nil and track:IsShown(), "a track turned on by a Refresh shows at once")
  assertEqual(bar.__w, math.floor(inner(Feed) * 0.6 + 0.5), "and the bar drains again")
  box.style = {}
  feed:Refresh()
  F.step(feed, 0)
  assertFalse(track:IsShown(), "a track turned off by a Refresh hides")
end)

test("feed style: a Refresh that turns timerBar off hides every live row's bar, a merge after included", function()
  local motion = { timerBar = true, smooth = false }
  local feed, _, _, Feed = F.feed({ content = copyContent, motion = function() return motion end })
  feed:Push("a", { title = "A" })
  F.settle(feed, Feed.ENTER_TIME + 1)
  local bar
  for _, t in ipairs(regions(row(feed), "Texture", "ARTWORK")) do bar = bar or t end
  assertTrue(bar:IsShown(), "on: the bar shows while holding")
  motion = { timerBar = false, smooth = false }
  feed:Refresh()
  F.step(feed, 0.05)
  assertFalse(bar:IsShown(), "off: the next tick hides it")
  assertEqual(feed:Push("a", { title = "A" }), "merged")
  F.step(feed, 0.05)
  assertFalse(bar:IsShown(), "and a merge's restarted hold draws none")
end)

test("feed style: a row's height and line steps count the size the skin draws, not the stored one", function()
  local feed, m, Skin, S = skinned({ style = { fontSize = 30, fontSize2 = 20 } })
  local Feed = m.LibStub(F.MAJOR)
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  feed:Push("a", { title = "A", sub = "s" })
  local r = row(feed)
  local big, small = S.HudFontSize(30, true), S.HudFontSize(20, true)
  assertTrue(big ~= 30, "the skin draws the stored 30 at another size")
  local pad = Feed.PADDING
  assertEqual(r.__h, math.max(Feed.ROW_HEIGHT, pad * 2 + big + 2 + small + 2), "the height as drawn")
  assertEqual(select(5, stringTitled(r, "s"):GetPoint()), -pad - (big + 2), "the sub steps under the title as drawn")
end)

test("feed style: the plain look draws the stored fill and edge and measures the client's fonts", function()
  local before = rawget(_G, "GameFontHighlight")
  _G.GameFontHighlight = { GetFont = function() return "Fonts\\x.ttf", 20, "" end }
  local ok, err = pcall(function()
    local feed, m, _, Feed = F.feed({ content = copyContent,
      style = { bgColor = { 0.2, 0.1, 0, 0.5 }, borderColor = { 0, 1, 0, 1 }, fontSize = 40 } })
    feed:Push("a", { title = "A", sub = "s" })
    local r = row(feed)
    assertEqual(rgba(fill(r).__color), "0.20,0.10,0.00,0.50", "the stored fill, the companion on")
    assertEqual((edgeColor(r)), "0.00,1.00,0.00,1.00", "the stored edge")
    local pad = Feed.PADDING
    assertEqual(select(5, stringTitled(r, "s"):GetPoint()), -pad - (20 + 2), "the template's size, not fontSize 40")
    assertEqual(#m.__errors, 0)
  end)
  _G.GameFontHighlight = before
  assertTrue(ok, tostring(err))
end)

test("feed style: the bar's texture and color follow the skin each on its own companion", function()
  local function barOf(style)
    local feed, m, _, S = skinned({ style = style, motion = { timerBar = true, smooth = false } })
    local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
    LSM.Fetch = function(_, kind, key) if kind == "statusbar" and key == "Mine" then return "path\\mine" end end
    local calls = spy(S, "BarTexture")
    feed:Push("a", { title = "A" })
    local bar
    for _, t in ipairs(regions(row(feed), "Texture", "ARTWORK")) do bar = bar or t end
    return bar, calls, S
  end
  local bar, calls, S = barOf({ barTextureFromSkin = false, barTexture = "Mine" })
  assertEqual(#calls, 0, "the texture off the skin")
  assertEqual(bar.__texture, "path\\mine")
  assertEqual(rgba(bar.__vertex), rgba({ S.BarFillColor() }), "while the color still follows it")
  local _, calls2 = barOf({ barColorFromSkin = false, barColor = { 0.1, 0.2, 0.3, 1 } })
  assertEqual(#calls2, 1, "the texture from the skin")
  assertEqual(rgba({ calls2[1][2], calls2[1][3], calls2[1][4], calls2[1][5] }), "0.10,0.20,0.30,1.00",
    "in the stored color")
end)

test("feed style: a gradient fill and an LSM border reuse their objects across repaints", function()
  local feed, m = F.feed({ content = copyContent,
    style = { bgType = "gradient", borderStyle = "Glow", borderSize = 3 } })
  local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
  LSM.Fetch = function(_, kind, key) if kind == "border" and key == "Glow" then return "path\\glow" end end
  local made, create = 0, m.CreateColor
  m.CreateColor = function(...) made = made + 1; return create(...) end
  feed:Push("a", { title = "A" })
  local r = row(feed)
  local edge
  for _, child in ipairs({ r:GetChildren() }) do
    if tostring(rawget(child, "__template") or ""):find("BackdropTemplate", 1, true) then edge = child end
  end
  local sets, setBackdrop = 0, edge.SetBackdrop
  rawset(edge, "SetBackdrop", function(self, t) sets = sets + 1; return setBackdrop(self, t) end)
  local first, backdrop = made, edge:GetBackdrop()
  assertEqual(backdrop.edgeFile, "path\\glow")
  for _ = 1, 5 do
    assertTrue(feed:Repaint("a"))
    assertEqual(feed:Push("a", { title = "A" }), "merged")
  end
  assertEqual(made, first, "no color object made after the first paint")
  assertEqual(sets, 0, "the backdrop is set again only when its edge changes")
  assertTrue(edge:GetBackdrop() == backdrop, "one backdrop table per row")
end)

test("feed style: every row string is built from a template, so the first paint's SetText has a font", function()
  -- The client raises `FontString:SetText(): Font not set` on a FontString created bare, and
  -- Row.Paint sets the text before Row.Restyle sets the font (Loot History #38, M3.3).
  for _, file in ipairs({ "LibKa0s/Feed.lua", "LibKa0s/FeedModel.lua", "LibKa0s/FeedRow.lua",
                          "LibKa0s/FeedInput.lua" }) do
    local f = assert(io.open(file, "r"))
    local src = f:read("*a")
    f:close()
    for call in src:gmatch("CreateFontString(%b())") do
      local args = {}
      for a in call:sub(2, -2):gmatch("[^,]+") do args[#args + 1] = a:match("^%s*(.-)%s*$") end
      assertTrue(#args >= 3 and args[3] ~= "nil",
        file .. ": CreateFontString" .. call .. " names no font template")
    end
  end
end)

-- == per-part text style (Loot History feedback F17) ===========================================

--- The font object `fs` wears.
local function objectOf(fs) return fs.__fontObject end

test("feed style: a part without a style wears the row's font object; a styled part its own", function()
  local feed, m = skinned()
  feed:Push("a", { title = "A", count = "x2", sub = "s" })
  feed:Push("b", { title = "B", count = "x3", sub = "t", subStyle = { size = 16 } })
  local ra, rb = F.row(feed, "A"), F.row(feed, "B")
  assertTrue(objectOf(stringTitled(rb, "B")) == objectOf(stringTitled(ra, "A")),
    "an unstyled title shares the row's object, byte for byte")
  assertTrue(objectOf(stringTitled(rb, "x3")) == objectOf(stringTitled(ra, "x2")), "so does an unstyled count")
  assertTrue(objectOf(stringTitled(rb, "t")) ~= objectOf(stringTitled(ra, "s")), "the styled sub wears another")
  assertTrue(objectOf(stringTitled(rb, "t")) ~= nil)
  assertNil(stringTitled(rb, "t").__font, "and still no SetFont of its own")
  assertEqual(select(2, objectOf(stringTitled(rb, "t")):GetFont()), 16, "at the style's size")
  assertEqual(#m.__errors, 0)
end)

test("feed style: two parts with one style share one cached font object, across repaints", function()
  local feed, m = skinned()
  local style = { size = 15, outline = "THICKOUTLINE" }
  feed:Push("a", { title = "A", titleStyle = style, sub = "s", subStyle = { size = 15, outline = "THICKOUTLINE" },
    count = "x2" })
  local r = row(feed)
  local title, sub, count = stringTitled(r, "A"), stringTitled(r, "s"), stringTitled(r, "x2")
  assertTrue(objectOf(title) == objectOf(sub), "one resolved look, one object")
  assertTrue(objectOf(title) ~= objectOf(count), "an unstyled part keeps the row's")
  local path, size, flags = objectOf(title):GetFont()
  assertTrue(path ~= nil)
  assertEqual(size, 15)
  assertEqual(flags, "THICKOUTLINE", "the style's outline")
  local made = #m.__fontsMade
  for _ = 1, 3 do assertTrue(feed:Repaint("a")) end
  assertEqual(#m.__fontsMade, made, "no font object made on a repaint")
end)

test("feed style: a part style's font, outline and shadow draw; garbage is ignored and the size clamps", function()
  local feed, m = skinned()
  local LSM = m.LibStub:NewLibrary("LibSharedMedia-3.0", 1)
  LSM.Fetch = function(_, kind, key) if kind == "font" and key == "Mono" then return "Fonts\\mono.ttf" end end
  feed:Push("a", { title = "A", titleStyle = { font = "Mono", outline = "NONE", shadow = false },
    count = "x2", countStyle = { size = 100 }, prefix = "p", prefixStyle = { size = 2 },
    sub = "s", subStyle = { size = "big", outline = "WAVY", shadow = "yes", font = 7 } })
  local r = row(feed)
  local path, _, flags = objectOf(stringTitled(r, "A")):GetFont()
  assertEqual(path, "Fonts\\mono.ttf", "the LSM face")
  assertEqual(flags, "", "NONE draws no outline")
  assertEqual(objectOf(stringTitled(r, "A")).shadow[1], 0, "shadow false: no offset")
  assertEqual(select(2, objectOf(stringTitled(r, "x2")):GetFont()), 24, "clamped to 24")
  assertEqual(select(2, objectOf(stringTitled(r, "p")):GetFont()), 8, "clamped to 8")
  feed:Push("b", { title = "B", sub = "t" })
  assertTrue(objectOf(stringTitled(r, "s")) == objectOf(stringTitled(F.row(feed, "B"), "t")),
    "a style of garbage is no style")
  assertEqual(#m.__errors, 0)
end)

test("feed style: a styled size moves the measured height and the line steps", function()
  local feed, m, _, S = skinned()
  local Feed = m.LibStub(F.MAJOR)
  feed:Push("a", { title = "A", sub = "s", lines = { { left = "l1" } } })
  local plain = row(feed).__h
  feed:Push("b", { title = "B", sub = "t", lines = { { left = "l2", leftStyle = { size = 20 } } },
    countStyle = { size = 24 }, count = "x2" })
  local r = F.row(feed, "B")
  local pad, big, small = Feed.PADDING, S.HudFontSize(12, true), S.HudFontSize(10, true)
  local count, left = S.HudFontSize(24, true), S.HudFontSize(20, true)
  assertTrue(r.__h > plain, "taller than the unstyled row")
  assertEqual(r.__h, math.max(Feed.ROW_HEIGHT, pad * 2 + math.max(big, count) + 2 + left + 2 + small + 2),
    "the title line at its largest string, the styled line at its size")
  assertEqual(select(5, stringTitled(r, "l2"):GetPoint()), -pad - (math.max(big, count) + 2),
    "the line steps under the taller title line")
  assertEqual(select(5, stringTitled(r, "t"):GetPoint()), -pad - (math.max(big, count) + 2) - (left + 2),
    "the sub steps under the taller line")
  assertEqual(plain, math.max(Feed.ROW_HEIGHT, pad * 2 + big + 2 + 2 * (small + 2)), "unstyled: as before")
end)

test("feed style: a part that loses its style on the next paint goes back to the row's font object", function()
  local box = { style = { size = 22 } }
  local feed, m = skinned({ content = function(spec)
    spec.title, spec.sub, spec.subStyle = "A", "s", box.style
  end })
  feed:Push("a", { })
  local r = row(feed)
  local styled, h1 = objectOf(stringTitled(r, "s")), r.__h
  box.style = nil
  assertTrue(feed:Repaint("a"))
  feed:Push("b", { })
  local rb = F.rows(feed)[1]
  assertTrue(rb ~= r, "the second row")
  assertTrue(objectOf(stringTitled(r, "s")) == objectOf(stringTitled(rb, "s")), "back to the row's object")
  assertTrue(objectOf(stringTitled(r, "s")) ~= styled, "the style is gone")
  local Feed = m.LibStub(F.MAJOR)
  local S = m.LibStub("LibKa0s-Skin-1.0"):For(OWNER)
  assertEqual(select(2, objectOf(stringTitled(r, "s")):GetFont()), S.HudFontSize(10, true), "fontSize2 again")
  assertTrue(r.__h < h1, "and the row's height back")
  assertEqual(r.__h, math.max(Feed.ROW_HEIGHT, Feed.PADDING * 2 + S.HudFontSize(12, true) + 2
    + S.HudFontSize(10, true) + 2))
end)

test("feed style: the plain look ignores part styles and does not raise", function()
  local feed, m, _, Feed = F.feed({ content = copyContent })
  feed:Push("a", { title = "A", titleStyle = { size = 24, font = "Mono", outline = "OUTLINE", shadow = true },
    sub = "s", subStyle = { size = 20 }, lines = { { left = "l", leftStyle = { size = 20 } } },
    badge = "9", badgeStyle = { size = 9 } })
  local r = row(feed)
  assertEqual(stringTitled(r, "A").__fontObject, "GameFontHighlight", "the client's template")
  assertEqual(stringTitled(r, "s").__fontObject, "GameFontHighlightSmall")
  assertNil(stringTitled(r, "A").__font, "no SetFont of its own")
  local model = Feed.__model
  local t, s = model.FONT_SIZE, model.FONT_SIZE2
  local function size(name, fallback)
    local o = rawget(_G, name)
    if type(o) == "table" and o.GetFont then return select(2, o:GetFont()) or fallback end
    return fallback
  end
  t, s = size("GameFontHighlight", t), size("GameFontHighlightSmall", s)
  assertEqual(r.__h, math.max(Feed.ROW_HEIGHT, Feed.PADDING * 2 + t + 2 + 2 * (s + 2)), "the templates' sizes")
  assertEqual(#m.__errors, 0)
end)

-- == overflow: drop pieces from the end (Loot History feedback F17) ============================

local A8, B8, C8 = ("a"):rep(8), ("b"):rep(8), ("c"):rep(8)
local A6, B6 = ("a"):rep(6), ("b"):rep(6)

--- A plain feed 200 px wide (188 inside, no icon); `payload` pushed under "a".
local function partsFeed(payload)
  local feed, m, _, Feed = F.feed({ content = copyContent, layout = { width = 200 }, motion = { smooth = false } })
  feed:Push("a", payload)
  return feed, m, Feed
end

test("feed style: parts compose with their separator; an unmeasurable width shows every piece", function()
  local feed, m = partsFeed({ titleParts = { A8, B8, C8 }, titleSep = "++", sub = "s",
    lines = { { leftParts = { "x", "y" }, leftSep = " / ", right = "r" } } })
  local r = row(feed)
  assertTrue(stringTitled(r, A8 .. "++" .. B8 .. "++" .. C8) ~= nil, "widths answer 0: everything fits")
  assertTrue(stringTitled(r, "x / y") ~= nil, "a line part composes too")
  assertEqual(#m.__errors, 0)
end)

test("feed style: pieces drop from the end until the text fits the width the line leaves it", function()
  local feed = partsFeed({ titleParts = { A8, B8, C8 }, titleSep = "++" })
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  local title = stringTitled(r, A8 .. "++" .. B8)
  assertTrue(title ~= nil, "280 px is over 188: the last piece drops, 180 fits")
  assertEqual(title.__w, nil, "a fitting text stays unbounded")
end)

test("feed style: the other strings on the line take their width first", function()
  local feed = partsFeed({ titleParts = { A8, B8, C8 }, titleSep = "++", count = "x2",
    lines = { { leftParts = { A6, B6 }, leftSep = "++", right = ("9"):rep(5) },
              { leftParts = { A6, B6 }, leftSep = "++", right = "9" } } })
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  assertTrue(stringTitled(r, A8) ~= nil, "188 - the count's 20 and its gap leaves 164 for 280: one piece")
  assertTrue(stringTitled(r, A6) ~= nil, "188 - a right part of 50 and its gap leaves 134 for 140: one piece")
  assertTrue(stringTitled(r, A6 .. "++" .. B6) ~= nil, "188 - a right part of 10 and its gap leaves 174: both")
end)

test("feed style: the first piece is never dropped, and an overflowing one is bounded to ellipsize", function()
  local long = ("w"):rep(30)
  local feed = partsFeed({ titleParts = { long, B8 }, titleSep = "++", subParts = { long, "z" } })
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  local title = stringTitled(r, long)
  assertTrue(title ~= nil, "the first piece stays")
  assertEqual(title.__w, 188, "bounded to the width it has, so the client truncates it")
  assertEqual(stringTitled(r, long .. "++" .. B8), nil)
end)

test("feed style: a pooled string bounded by one payload is unbounded for the next", function()
  local box = { p = { titleParts = { ("w"):rep(30), B8 } } }
  local feed = F.feed({ content = function(spec) copyContent(spec, box.p) end, layout = { width = 200 },
    motion = { smooth = false } })
  feed:Push("a", {})
  local r = row(feed)
  measured(r, 10)
  assertTrue(feed:Repaint("a"))
  local title = stringTitled(r, ("w"):rep(30))
  assertEqual(title.__w, 188)
  box.p = { title = "short" }
  assertTrue(feed:Repaint("a"))
  assertEqual(title:GetText(), "short")
  assertEqual(title.__w, 0, "the bound is let go")
end)
