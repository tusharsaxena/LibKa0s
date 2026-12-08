-- tests/test_tooltip_block_paint.lua — LibKa0s-TooltipBlock-1.0's painters (LibKa0s#124 part 1 and
-- LibKa0s#116, LK-124B of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125): AppendRows,
-- the anchored separator with its claim / mark-stale / next-frame sweep and skin repaint, LineFont
-- and RestoreFonts (font objects swapped, never SetFont on the client's strings), Hang, MinWidth and
-- ResetWidth, ReleaseAll, and the hot path that allocates nothing on a repeat hover. Ported from Item
-- Search (modules/ItemSearchTip.lua, ItemSearchTipFonts.lua) and Loot History
-- (modules/HoldingsTipPaint.lua), whose behavior these cases pin.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse
local mocks = T.mocks

local TB = mocks.LibStub("LibKa0s-TooltipBlock-1.0")
local Core = mocks.LibStub("LibKa0s-Core-1.0")
local Skin = mocks.LibStub("LibKa0s-Skin-1.0")
local F = dofile("tests/fixture_tooltip_block.lua")
local Kit = dofile("tests/_kit/framework.lua")

local seq = 0
local function block(spec)
  seq = seq + 1
  spec = spec or {}
  spec.name = spec.name or ("TestPaintBlock" .. seq)
  return TB.NewBlock(spec)
end

local tips = {}
local function tip(opts)
  local t = F.tip(opts)
  tips[#tips + 1] = t
  return t
end

local function test(name, fn, opts)
  rawTest("tooltip block paint: " .. name, function()
    local restore = F.install(mocks, opts)
    mocks.__fireTimers()
    local ok, err = pcall(fn)
    mocks.__fireTimers()
    restore()
    for _, t in ipairs(tips) do t:Dispose() end
    tips = {}
    if not ok then error(err, 0) end
  end)
end

-- A colorOf answering one color per token, for assertions.
local COLORS = { ["gtip.body"] = { 0.1, 0.2, 0.3 }, ["gtip.value"] = { 0.4, 0.5, 0.6 },
                 ["gtip.title"] = { 0.7, 0.8, 0.9 }, ["t.rule"] = { 0.2, 0.3, 0.4, 0.5 } }
local function colorOf(token)
  local c = COLORS[token]
  if c then return c[1], c[2], c[3], c[4] end
end

-- ── AppendRows ──────────────────────────────────────────────────────────────────────────────

test("AppendRows writes single and double lines in their tokens and answers the first index", function()
  local t = tip()
  t:AddLine("the client's own line")
  local blk = block({ colorOf = colorOf })
  local first = blk:AppendRows(t, {
    { left = " " },
    { left = "Holdings", lt = "gtip.title" },
    { left = "Bank", right = "12" },
    { left = "Meaning", lr = 1, lg = 0, lb = 0, right = "x", rr = 0, rg = 1, rb = 0 },
    { left = nil, right = "skipped" },
  })
  assertEqual(first, 2, "NumLines + 1 before the first add")
  assertEqual(t.__n, 5, "four rows written, the nil-left row skipped")
  local l = t.__lines
  assertEqual(l[2].r, 0.1, "a plain row in gtip.body")
  assertEqual(l[3].g, 0.8, "lt = gtip.title")
  assertEqual(l[4].right, "12"); assertEqual(l[4].rr, 0.4, "the right side in gtip.value")
  assertEqual(l[5].r, 1, "a meaning color the caller read"); assertEqual(l[5].rg, 1)
  assertTrue(t.__shown, "never hidden")
end)

test("AppendRows paints only the first n of a reused array, and uses the call's colorOf first", function()
  local t = tip()
  local blk = block()
  local first = blk:AppendRows(t, { { left = "a" }, { left = "b" }, { left = "stale" } }, function() return 0, 0, 1 end, 2)
  assertEqual(first, 1)
  assertEqual(t.__n, 2)
  assertEqual(t.__lines[1].b, 1, "the call's colorOf")
end)

test("AppendRows without colorOf reads the skin as the block's owner (Ka0s Default unregistered)", function()
  local t = tip()
  block():AppendRows(t, { { left = "a" } })
  local r, g, b = Skin:Color("LibKa0s-TooltipBlock-1.0", "gtip.body")
  assertEqual(t.__lines[1].r, r); assertEqual(t.__lines[1].g, g); assertEqual(t.__lines[1].b, b)
end)

test("AppendRows answers true for a secret line count, false for a forbidden tooltip", function()
  local restore = Kit.installSecretValue()
  local ok, err = pcall(function()
    local t = tip({ secretLines = Kit.secret(3) })
    assertEqual(block():AppendRows(t, { { left = "a" } }), true, "written, no index guessed")
  end)
  restore()
  if not ok then error(err, 0) end
  assertFalse(block():AppendRows(tip({ forbidden = true }), { { left = "a" } }))
end)

-- ── the separator ───────────────────────────────────────────────────────────────────────────

local RULE = { token = "t.rule", inset = 6 }

test("Separator hangs a one-pixel rule from the spacer line by anchors, inset and tinted", function()
  local t = tip()
  t.__scale = 0.8
  t:AddLine(" ")
  local blk = block({ colorOf = colorOf })
  assertTrue(blk:Separator(t, 1, RULE))
  local tex = blk:RuleOf(t)
  assertTrue(tex ~= nil and tex.__shown, "shown")
  assertEqual(#t.__textures, 3, "the rule and its two invisible edges")
  assertEqual(t.__textures[1].__alpha, 0, "an edge carries an anchor only")
  assertEqual(tex.__texture, TB.RULE_TEXTURE)
  assertTrue(tex.__snap, "pixel snapped")
  assertEqual(tex.__height, Core.PixelSize(t, 1), "one physical pixel (Core.PixelSize)")
  assertEqual(tex.__color[4], 0.5, "the token's color")
  assertEqual(tex.__points[1].x, 6); assertEqual(tex.__points[2].x, -6, "inset from each edge")
  local edgeL = t.__textures[1]
  assertTrue(edgeL.__points[2].rel == t:Left(1), "the left edge hangs from the line's left font string")
  assertEqual(edgeL.__points[2].relPoint, "LEFT")
end)

test("a repeat claim sets nothing; a clear leaves it shown until the next frame's sweep", function()
  local t = tip()
  t:AddLine(" ")
  local blk = block({ colorOf = colorOf })
  blk:Separator(t, 1, RULE)
  local tex = blk:RuleOf(t)
  local sets = tex.__sets
  blk:Separator(t, 1, RULE)
  assertEqual(tex.__sets, sets, "a warm claim sets no point or height")
  t:ClearLines()
  assertTrue(tex.__shown, "the clear does not hide it (no one-frame blink)")
  t:AddLine(" ")
  blk:Separator(t, 1, RULE)
  mocks.__fireTimers()
  assertTrue(tex.__shown, "the refill claimed it before the sweep")
  t:ClearLines()
  mocks.__fireTimers()
  assertFalse(tex.__shown, "unclaimed, so the sweep took it down")
end)

test("Separator with no line drops it now; a moved line re-anchors it", function()
  local t = tip()
  t:AddLine("x"); t:AddLine(" ")
  local blk = block()
  blk:Separator(t, 1)
  local tex = blk:RuleOf(t)
  blk:Separator(t, 2)
  local edgeL = t.__textures[1]
  assertTrue(edgeL.__points[2].rel == t:Left(2), "re-anchored to the new line")
  assertFalse(blk:Separator(t, nil))
  assertFalse(tex.__shown, "dropped at once")
end)

test("Separator answers false for a forbidden, unnamed or textureless tooltip", function()
  local blk = block()
  assertFalse(blk:Separator(tip({ forbidden = true }), 1))
  local unnamed = tip({ unnamed = true })
  unnamed:AddLine(" ")
  assertFalse(blk:Separator(unnamed, 1))
  assertFalse(blk:Separator(tip({ noCreateTexture = true }), 1))
end)

test("Separator defaults to the divider token, the white square and an 8 unit inset", function()
  local t = tip()
  t:AddLine(" ")
  local blk = block()
  blk:Separator(t, 1)
  local tex = blk:RuleOf(t)
  local r, g, b, a = Skin:Color("LibKa0s-TooltipBlock-1.0", "divider")
  assertEqual(tex.__color[1], r); assertEqual(tex.__color[4], a)
  assertEqual(tex.__points[1].x, 8)
  local _ = g and b
end)

test("a skin change repaints the separator of a block whose owner is a skin owner", function()
  local owner = "TestTipBlockOwner"
  Skin:RegisterOwner(owner, { tokens = { ["tbt.rule"] = { default = { 0.3, 0.3, 0.3, 1 }, follow = "divider" } } })
  local t = tip()
  t:AddLine(" ")
  local blk = block({ owner = owner })
  blk:Separator(t, 1, { token = "tbt.rule" })
  local tex = blk:RuleOf(t)
  tex.__color = nil
  Skin:__NotifyLooks(owner)
  assertTrue(tex.__color ~= nil, "repainted on the owner's looks change")
  local listeners = #Skin.owners[owner].listeners
  local t2 = tip()
  t2:AddLine(" ")
  blk:Separator(t2, 1, { token = "tbt.rule" })
  assertEqual(#Skin.owners[owner].listeners, listeners, "one listener per block")
  Skin.owners[owner] = nil
end)

test("Repaint paints every separator again from the block's colors now", function()
  local c = { 1, 0, 0, 1 }
  local blk = block({ colorOf = function() return c[1], c[2], c[3], c[4] end })
  local t = tip()
  t:AddLine(" ")
  blk:Separator(t, 1)
  c = { 0, 1, 0, 1 }
  blk:Repaint()
  assertEqual(blk:RuleOf(t).__color[2], 1)
end)

-- ── line fonts ──────────────────────────────────────────────────────────────────────────────

test("LineFont points the string at the block's role font, never SetFont, and the clear puts it back", function()
  local t = tip()
  t:AddLine("Header")
  local fs = t:Left(1)
  local own = fs:GetFontObject()
  local blk = block({ name = "Loot History.Holdings" })
  assertTrue(blk:LineFont(t, fs, "header", 14))
  local obj = fs:GetFontObject()
  assertTrue(obj ~= own, "drawn in the role font")
  assertEqual(F.created[1].__name, "LibKa0sTipBlockLootHistoryHoldingsheaderFont", "a sanitized global name")
  local face, size, flags = obj:GetFont()
  assertEqual(face, "Fonts\\FRIZQT__.TTF"); assertEqual(size, 14); assertEqual(flags, "")
  assertEqual(obj.__shadowY, -1, "the shadow copied from the string's own object")
  assertEqual(fs.__setFonts, 0, "never SetFont on the client's string")
  assertEqual(blk:Held(t), 1)
  local sets = obj.__sets
  blk:LineFont(t, fs, "header", 14)
  assertEqual(obj.__sets, sets, "a warm repeat sets no font")
  assertEqual(F.counter.fonts, 1, "one font object per role")
  t:ClearLines()
  assertTrue(fs:GetFontObject() == own, "the clear restored the string's own object")
  assertEqual(blk:Held(t), 0)
end)

-- LIB-IS-43 (Item Search's review F-007 placed the warm hover's added cost in LineFont): a call reads
-- the string's font object once, the string's font once and its own object's font once, where
-- minor 1 read them two, two and three times on a first touch.
-- red under: TooltipBlock minor 1 (cold reads fs 2, own 3, object 2; warm own 2)
test("LineFont reads each font once per call, on a first touch and on a warm refill", function()
  local t = tip()
  t:AddLine("Header")
  local fs = t:Left(1)
  local own = fs:GetFontObject()
  local reads = { fs = 0, own = 0, obj = 0 }
  local viaString = false
  local fsGet, ownGet, fsObj = fs.GetFont, own.GetFont, fs.GetFontObject
  fs.GetFont = function(self)
    reads.fs = reads.fs + 1
    viaString = true
    local a, b, c = fsGet(self)
    viaString = false
    return a, b, c
  end
  own.GetFont = function(self)
    if not viaString then reads.own = reads.own + 1 end
    return ownGet(self)
  end
  fs.GetFontObject = function(self) reads.obj = reads.obj + 1; return fsObj(self) end
  local blk = block()
  local function plus2(s) return s + 2 end
  assertTrue(blk:LineFont(t, fs, "header", plus2))
  assertEqual(reads.fs, 1, "a first touch reads the string's font once")
  assertEqual(reads.own, 1, "a first touch reads its own object's font once")
  assertEqual(reads.obj, 1, "a first touch reads the string's font object once")
  reads.fs, reads.own, reads.obj = 0, 0, 0
  assertTrue(blk:LineFont(t, fs, "header", plus2))
  assertEqual(reads.fs, 0, "a warm refill does not read the string's font")
  assertEqual(reads.own, 1, "a warm refill reads its own object's font once")
  assertEqual(reads.obj, 1, "a warm refill reads the string's font object once")
  local _, size = fs:GetFont()
  assertEqual(size, 14, "drawn at the size function's answer")
end)

test("LineFont takes a size function of the string's own size (a header offset, a half gap)", function()
  local t = tip()
  t:AddLine("a"); t:AddLine("")
  local blk = block()
  blk:LineFont(t, t:Left(1), "header", function(s) return s + 3 end)
  blk:LineFont(t, t:Left(2), "gap", function(s) return math.floor(s * 0.5 + 0.5) end)
  local _, h = t:Left(1):GetFont()
  local _, g = t:Left(2):GetFont()
  assertEqual(h, 15); assertEqual(g, 6)
  assertEqual(F.counter.fonts, 2)
  blk:RestoreFonts(t)
  assertEqual(blk:Held(t), 0)
  local _, back = t:Left(1):GetFont()
  assertEqual(back, 12)
end)

test("LineFont leaves alone a string at the size, an explicit font, a secret font and no CreateFont", function()
  local t = tip()
  t:AddLine("a"); t:AddLine("b"); t:AddLine("c")
  local blk = block()
  assertFalse(blk:LineFont(t, t:Left(1), "body", 12), "already 12")
  t:Left(2):SetFont("Fonts\\ARIALN.TTF", 10, "")
  assertFalse(blk:LineFont(t, t:Left(2), "body", 14), "someone else's explicit font")
  local restore = Kit.installSecretValue()
  local secretFont = { GetFont = function() return Kit.secret("x"), 12, "" end }
  local ok, err = pcall(function()
    local fs = t:Left(3)
    fs.__obj = secretFont
    assertFalse(blk:LineFont(t, fs, "body", 14), "a secret face")
  end)
  restore()
  if not ok then error(err, 0) end
  assertEqual(blk:Held(t), 0)
  assertFalse(blk:LineFont(tip({ forbidden = true }), t:Left(1), "body", 14))
end)

test("LineFont draws nothing on a client without CreateFont", function()
  local t = tip()
  t:AddLine("a")
  local own = t:Left(1):GetFontObject()
  assertFalse(block():LineFont(t, t:Left(1), "body", 14))
  assertTrue(t:Left(1):GetFontObject() == own)
end, { noFonts = true })

-- ── hung regions and the width ──────────────────────────────────────────────────────────────

test("Hang anchors a region on a line, re-anchors only on a move, and sweeps the unclaimed", function()
  local t = tip()
  t:AddDoubleLine("a", "b"); t:AddDoubleLine("c", "d")
  local blk = block()
  local badge, column = F.region(), F.region()
  assertTrue(blk:Hang(t, 1, badge, { side = "right", point = "RIGHT" }))
  assertTrue(blk:Hang(t, 2, column))
  assertTrue(badge.__points[1].rel == t:Right(1)); assertEqual(badge.__points[1].point, "RIGHT")
  assertTrue(column.__points[1].rel == t:Left(2)); assertEqual(column.__points[1].relPoint, "LEFT")
  assertEqual(blk:Hung(t), 2)
  local sets = badge.__sets
  blk:Hang(t, 1, badge, { side = "right", point = "RIGHT" })
  assertEqual(badge.__sets, sets, "a warm hang sets no point")
  t:ClearLines()
  assertTrue(badge.__shown and column.__shown, "still shown after the clear")
  t:AddDoubleLine("a", "b")
  blk:Hang(t, 1, badge, { side = "right", point = "RIGHT" })
  mocks.__fireTimers()
  assertTrue(badge.__shown, "claimed again by the refill")
  assertFalse(column.__shown, "not claimed, so swept")
  assertEqual(blk:Hung(t), 1)
end)

test("Hang: a region claimed again by a refill is still swept after a later clear with no refill", function()
  local t = tip()
  t:AddDoubleLine("a", "b")
  local blk = block()
  local badge = F.region()
  assertTrue(blk:Hang(t, 1, badge))
  t:ClearLines()
  t:AddDoubleLine("a", "b")
  blk:Hang(t, 1, badge)              -- the client's rebuild: clear, then the refill hangs again
  mocks.__fireTimers()
  assertTrue(badge.__shown, "claimed again by the refill")
  assertEqual(blk:Hung(t), 1)
  t:ClearLines()                     -- the user hovers an item the host does not hang on
  t:AddLine("other")
  mocks.__fireTimers()
  assertFalse(badge.__shown, "swept: nothing claimed it after this clear")
  assertEqual(blk:Hung(t), 0)
end)

test("Hang answers false for a forbidden tooltip, a missing line or no region", function()
  local blk = block()
  assertFalse(blk:Hang(tip({ forbidden = true }), 1, F.region()))
  assertFalse(blk:Hang(tip({ unnamed = true }), 1, F.region()))
  assertFalse(blk:Hang(tip(), 1, nil))
end)

test("MinWidth widens the shared tooltip and the clear resets width and line spacing", function()
  local t = tip()
  local blk = block()
  assertTrue(blk:MinWidth(t, 240))
  assertEqual(t.__minWidth, 240)
  t.__spacing = 3
  t:ClearLines()
  assertEqual(t.__minWidth, 0); assertEqual(t.__spacing, 0)
  local bare = tip()
  bare.SetMinimumWidth, bare.SetCustomLineSpacing = nil, nil
  assertFalse(blk:MinWidth(bare, 100), "a client without SetMinimumWidth")
  blk:ResetWidth(bare)   -- guarded: nothing to call
  blk:ResetWidth(t)
  assertEqual(t.__minWidth, 0)
end)

-- ── the stand-down ──────────────────────────────────────────────────────────────────────────

test("ReleaseAll takes everything down now: separator, hung regions, fonts, width and marks", function()
  local t = tip()
  t:AddLine(" "); t:AddLine("Header")
  local blk = block({ colorOf = colorOf })
  local own = t:Left(2):GetFontObject()
  local region = F.region()
  blk:Separator(t, 1); blk:LineFont(t, t:Left(2), "header", 15); blk:Hang(t, 2, region)
  blk:MinWidth(t, 200); blk:Mark(t, 5)
  blk:ReleaseAll()
  assertFalse(blk:RuleOf(t).__shown)
  assertFalse(region.__shown)
  assertTrue(t:Left(2):GetFontObject() == own)
  assertEqual(t.__minWidth, 0)
  assertFalse(blk:Marked(t, 5))
end)

-- ── the hot path ────────────────────────────────────────────────────────────────────────────

test("a repeat hover allocates nothing (separator, font, hang, mark, guard)", function()
  local t = tip()
  t:AddLine(" "); t:AddDoubleLine("Header", "x")
  local blk = block({ colorOf = colorOf })
  local region = F.region()
  local fs = t:Left(2)
  local opts = { side = "right", point = "RIGHT" }
  local function hover()
    if blk:Marked(t, 9) then return false end
    blk:Separator(t, 1, RULE)
    blk:LineFont(t, fs, "header", 14)
    blk:Hang(t, 2, region, opts)
    blk:Mark(t, 9)
    return true
  end
  blk:Guard(hover)   -- the first hover makes the records
  blk:Unmark(t)
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  for _ = 1, 500 do
    blk:Guard(hover)
    blk:Unmark(t)
  end
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  assertTrue(grown < 1, "grew " .. string.format("%.2f", grown) .. " KB over 500 warm hovers")
end)
