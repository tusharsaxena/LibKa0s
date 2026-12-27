-- tests/test_tooltip_block_header.lua — LibKa0s-TooltipBlock-1.0's block:Header and lib.HEADER
-- (TooltipBlockRoles minor 3): the opening every Ka0s block in the game's own tooltips shares, taken
-- from Ka0s Loot History's Holdings block. A spacer line with the block's separator on it, the title in
-- the title color two points over the tooltip's own body size, and an optional right side at the size
-- the line came in; no line and another size step where a host has a setting for either. From minor 4
-- the small gap under it (lib.GAP, block:Gap) and the closing key hint with the same gap over it
-- (block:Hint).
--
-- The fake tooltip is tests/fixture_tooltip_block.lua's.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local mocks = T.mocks

local TB = mocks.LibStub("LibKa0s-TooltipBlock-1.0")
local F = dofile("tests/fixture_tooltip_block.lua")

local COLORS = { ["gtip.body"] = { 0.1, 0.2, 0.3 }, ["gtip.value"] = { 0.4, 0.5, 0.6 },
                 ["gtip.title"] = { 0.7, 0.8, 0.9 }, ["gtip.muted"] = { 0.3, 0.3, 0.3 },
                 ["divider"] = { 0.2, 0.2, 0.2, 0.8 }, ["t.rule"] = { 0.2, 0.3, 0.4, 0.5 } }
local function colorOf(token)
  local c = COLORS[token] or { 0.5, 0.5, 0.5, 1 }
  return c[1], c[2], c[3], c[4]
end

local seq = 0
local function block()
  seq = seq + 1
  return TB.NewBlock({ name = "TestHeaderBlock" .. seq, colorOf = colorOf })
end

-- A tooltip already carrying the owner's two lines, as every hovered one does.
local tips = {}
local function tip(opts)
  local t = F.tip(opts)
  tips[#tips + 1] = t
  if not t.forbidden then t:AddLine("Linen Cloth"); t:AddLine("Crafting Reagent") end
  return t
end

local function test(name, fn, opts)
  rawTest("tooltip block header: " .. name, function()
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

local function sizeOf(fs)
  local _, size = fs:GetFont()
  return size
end

local function assertColor(want, r, g, b, msg)
  assertEqual(r, want[1], msg); assertEqual(g, want[2], msg); assertEqual(b, want[3], msg)
end

-- ── the defaults ────────────────────────────────────────────────────────────────────────────

test("the defaults are published, the step is the shared title step", function()
  local H = TB.HEADER
  assertEqual(H.token, "gtip.title")
  assertEqual(H.step, 2)
  assertEqual(H.step, TB.SIZES.title)
  assertEqual(H.stepMin, 0)
  assertEqual(H.stepMax, 6)
  assertEqual(H.font, "headerTitle")
end)

-- ── what it draws ───────────────────────────────────────────────────────────────────────────

test("a title: the spacer with the separator on it, the title in its color two points up", function()
  local t, blk = tip(), block()
  local first, at = blk:Header(t, "Loot History: Holdings")
  assertEqual(first, 3, "the first line it took, as AppendRows answers")
  assertEqual(at, 4, "the title's line")
  assertEqual(t:NumLines(), 5, "the gap under it, and nothing after")
  assertEqual(t.__lines[3].text, " ")
  local l = t.__lines[4]
  assertEqual(l.text, "Loot History: Holdings")
  assertNil(l.right, "no right side is AddLine")
  assertColor(COLORS["gtip.title"], l.r, l.g, l.b)
  assertEqual(sizeOf(t:Left(4)), 14)
  assertEqual(sizeOf(t:Left(3)), 12, "the spacer keeps its font")
  assertEqual(sizeOf(t:Left(2)), 12, "the owner's line keeps its font")
  local rule = blk:RuleOf(t)
  assertTrue(rule:IsShown())
  assertEqual(rule.__points[1].x, 8)
  assertEqual(rule.__points[2].x, -8)
  assertColor(COLORS["divider"], rule.__color[1], rule.__color[2], rule.__color[3])
  assertTrue(t.__textures[1].__points[2].rel == t:Left(3), "hung from the spacer line")
end)

test("a right side stays at the line's own size, in the value color or the token asked for", function()
  local t, blk = tip(), block()
  local _, at = blk:Header(t, "Better Who", "*****")
  local l = t.__lines[at]
  assertEqual(l.right, "*****")
  assertColor(COLORS["gtip.title"], l.r, l.g, l.b)
  assertColor(COLORS["gtip.value"], l.rr, l.rg, l.rb)
  assertEqual(sizeOf(t:Left(at)), 14)
  assertEqual(sizeOf(t:Right(at)), 12)
  _, at = block():Header(t, "Search Master", "Level 55-56", { rt = "gtip.muted" })
  l = t.__lines[at]
  assertColor(COLORS["gtip.muted"], l.rr, l.rg, l.rb)
end)

test("rule is a Separator opts table, or false: no line and no spacer", function()
  local t, blk = tip(), block()
  blk:Header(t, "A", nil, { rule = { token = "t.rule", inset = 6 } })
  local rule = blk:RuleOf(t)
  assertEqual(rule.__points[1].x, 6)
  assertColor(COLORS["t.rule"], rule.__color[1], rule.__color[2], rule.__color[3])

  local t2, off = tip(), block()
  local first, at = off:Header(t2, "A", nil, { rule = false })
  assertEqual(first, 3); assertEqual(at, 3)
  assertEqual(t2.__lines[3].text, "A")
  assertEqual(sizeOf(t2:Left(3)), 14)
  assertNil(off:RuleOf(t2), "no texture is made for a line switched off")
end)

test("the separator switched off comes down at once, a plain line count or not", function()
  local opts = {}
  local t, blk = tip(opts), block()
  blk:Header(t, "A")
  assertTrue(blk:RuleOf(t):IsShown())
  blk:Header(t, "A", nil, { rule = false })
  assertFalse(blk:RuleOf(t):IsShown())
  blk:Header(t, "A")
  assertTrue(blk:RuleOf(t):IsShown())
  opts.secretLines = "secret"
  blk:Header(t, "A", nil, { rule = false })
  assertFalse(blk:RuleOf(t):IsShown())
end)

test("a step from 0 to 6: whole points, held in the range, the default when it is no number", function()
  local cases = { { 0, 12 }, { 1, 13 }, { 6, 18 }, { 9, 18 }, { -3, 12 }, { 2.4, 14 }, { "3", 15 }, { "x", 14 } }
  for _, c in ipairs(cases) do
    local t = tip()
    local _, at = block():Header(t, "A", nil, { step = c[1] })
    assertEqual(sizeOf(t:Left(at)), c[2], "step " .. tostring(c[1]))
  end
end)

test("the step is over the size of the font the string came in, not a fixed 14", function()
  local t = tip({ font = F.font("Fonts\\ARIALN.TTF", 16, "OUTLINE") })
  local _, at = block():Header(t, "A")
  local face, size, flags = t:Left(at):GetFont()
  assertEqual(face, "Fonts\\ARIALN.TTF"); assertEqual(size, 18); assertEqual(flags, "OUTLINE")
end)

test("a step moved to 0 on a tooltip not cleared since draws the title at its own size", function()
  local t, blk = tip(), block()
  local _, at = blk:Header(t, "A")
  assertEqual(sizeOf(t:Left(at)), 14)
  t.__n = 2   -- the same lines written again with no clear between
  blk:Header(t, "A", nil, { step = 0 })
  assertEqual(sizeOf(t:Left(at)), 12)
end)

-- ── the gaps (minor 4) ───────────────────────────────────────────────────────────────────────

test("a small gap under the title: a line of its own at GAP points, or none for a title alone", function()
  assertEqual(TB.GAP, 1)
  local t, blk = tip(), block()
  local _, at = blk:Header(t, "Search Master")
  assertEqual(t.__lines[at + 1].text, " ")
  -- red under: the first row flush under the title, or a whole blank line
  assertEqual(sizeOf(t:Left(at + 1)), TB.GAP)
  assertEqual(sizeOf(t:Left(at)), 14, "the title keeps its own size")
  t:ClearLines()
  assertEqual(sizeOf(t:Left(at + 1)), 12, "the clear puts the line's font back")
  local t2 = tip()
  local _, at2 = block():Header(t2, "Better Who", "*****", { gap = false })
  assertEqual(t2:NumLines(), at2, "nothing under a title that stands alone")
end)

test("Gap writes one gap line and answers it; nothing where it cannot be sized or written", function()
  local t, blk = tip(), block()
  assertEqual(blk:Gap(t), 3)
  assertEqual(t:NumLines(), 3); assertEqual(sizeOf(t:Left(3)), 1)
  assertFalse(blk:Gap(tip({ secretLines = "secret" })))
  assertFalse(blk:Gap(tip({ forbidden = true })))
end)

test("Hint closes the block: the same gap, then the key line in the hint role's color and size", function()
  local t, blk = tip(), block()
  blk:Header(t, "Search Master")
  blk:AppendRows(t, { { left = "Drops", right = "1" } })
  local n = t:NumLines()
  local at = blk:Hint(t, blk:RoleText("hint-key", "Ctrl-Alt-S") .. ": open in Search Master")
  -- red under: the key line flush under the last row
  assertEqual(at, n + 2); assertEqual(t:NumLines(), at)
  assertEqual(t.__lines[n + 1].text, " "); assertEqual(sizeOf(t:Left(n + 1)), TB.GAP)
  local l = t.__lines[at]
  assertTrue(l.text:find(": open in Search Master", 1, true) ~= nil)
  assertColor(COLORS["gtip.muted"], l.r, l.g, l.b)
  assertEqual(sizeOf(t:Left(at)), 11, "one point under the line's own size")
  assertEqual(sizeOf(t:Left(n)), 12, "the row above keeps its size")
end)

test("Hint: a base size, no gap when told, no text, a forbidden tooltip and no plain line count", function()
  local t, blk = tip(), block()
  assertEqual(blk:Hint(t, "Shift: more", { gap = false, base = 15 }), 3)
  assertEqual(sizeOf(t:Left(3)), 14)
  assertFalse(blk:Hint(t, nil)); assertEqual(t:NumLines(), 3)
  assertFalse(blk:Hint(tip({ forbidden = true }), "x"))
  local s = tip({ secretLines = "secret" })
  assertEqual(blk:Hint(s, "x"), true)
  assertEqual(s.__lines[3].text, "x"); assertNil(s.__lines[4], "the hint alone, no whole blank line")
end)

test("a repeat fill with a gap and a hint allocates nothing", function()
  local t, blk = tip(), block()
  t.AddLine = function(s) s.__n = s.__n + 1 end
  local function fill()
    t.__n = 2
    TB.__clearTip(t)
    blk:Header(t, "A")
    blk:Hint(t, "K: open")
  end
  for k = 3, 7 do t:Left(k); t:Right(k) end
  fill(); mocks.__fireTimers(); fill()
  collectgarbage("collect"); collectgarbage("stop")
  local before = collectgarbage("count")
  for _ = 1, 500 do fill() end
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  assertTrue(grown < 1, "grew " .. string.format("%.2f", grown) .. " KB over 500 warm fills")
end)

-- ── beside AppendRows ───────────────────────────────────────────────────────────────────────

test("AppendRows goes on under it, its own first line the one after the title", function()
  local t, blk = tip(), block()
  local rows = { { left = "Bags", right = "12" }, { left = nil }, { left = "Total", right = "12" } }
  local _, at = blk:Header(t, "Loot History: Holdings")
  local first = blk:AppendRows(t, rows, nil, 3)
  assertEqual(first, at + 2, "after the title and its gap")
  assertEqual(t.__lines[first].text, "Bags")
  assertEqual(t:NumLines(), first + 1)
  assertEqual(sizeOf(t:Left(first)), 12)
  assertEqual(blk:Held(t), 2, "the title and the gap are held")
end)

test("two blocks on one tooltip each draw their own header the same", function()
  local t = tip()
  local a, b = block(), block()
  local _, atA = a:Header(t, "Search Master", "Level 55")
  local _, atB = b:Header(t, "Loot History: Holdings")
  assertEqual(sizeOf(t:Left(atA)), sizeOf(t:Left(atB)))
  assertTrue(a:RuleOf(t) ~= b:RuleOf(t))
  assertTrue(a:RuleOf(t):IsShown() and b:RuleOf(t):IsShown())
end)

test("a live size change: LineFont with HEADER.font moves every title of the block", function()
  local t, blk = tip(), block()
  local _, at = blk:Header(t, "A")
  assertTrue(blk:LineFont(t, TB.LeftLine(t, at), TB.HEADER.font, function(own) return own + 5 end))
  assertEqual(sizeOf(t:Left(at)), 17)
end)

-- ── what it will not write ──────────────────────────────────────────────────────────────────

test("no plain line count: the lines are written, nothing is decorated, no index is guessed", function()
  local t, blk = tip({ secretLines = "secret" }), block()
  local first, at = blk:Header(t, "A", "b")
  assertEqual(first, true); assertNil(at)
  assertEqual(t.__lines[3].text, " "); assertEqual(t.__lines[4].text, "A"); assertEqual(t.__lines[4].right, "b")
  assertNil(t.__lines[5], "no gap that could not be sized: it would be a whole blank line")
  assertEqual(sizeOf(t:Left(4)), 12)
  assertEqual(blk:Held(t), 0); assertNil(blk:RuleOf(t))
end)

test("a forbidden tooltip or no title writes nothing", function()
  local blk = block()
  local bad = tip({ forbidden = true })
  local first, at = blk:Header(bad, "A")
  assertEqual(first, false); assertNil(at); assertEqual(bad.__n, 0)
  local t = tip()
  assertEqual((blk:Header(t, nil, "b")), false)
  assertEqual(t:NumLines(), 2)
end)

test("without CreateFont the title keeps the line's own size and the rest stands", function()
  local t, blk = tip(), block()
  local first, at = blk:Header(t, "A")
  assertEqual(first, 3); assertEqual(at, 4)
  assertEqual(sizeOf(t:Left(at)), 12)
  assertTrue(blk:RuleOf(t):IsShown())
end, { noFonts = true })

-- ── the clear, the show, the stand-down ─────────────────────────────────────────────────────

test("the clear puts the font back; the line waits for the sweep, and a refill keeps it", function()
  local t, blk = tip(), block()
  local _, at = blk:Header(t, "A")
  t:ClearLines()
  assertEqual(sizeOf(t:Left(at)), 12)
  assertTrue(blk:RuleOf(t):IsShown(), "no one-frame blink")
  t:AddLine("x"); t:AddLine("y")
  blk:Header(t, "A")
  mocks.__fireTimers()
  assertTrue(blk:RuleOf(t):IsShown(), "claimed again")
  assertEqual(sizeOf(t:Left(at)), 14)
  t:ClearLines()
  mocks.__fireTimers()
  assertFalse(blk:RuleOf(t):IsShown(), "swept with no refill")
end)

test("another addon's font on the show is put back on the title, and ReleaseAll takes all of it down", function()
  local t, blk = tip({ hidden = true }), block()
  local other = F.font("Fonts\\Other.ttf", 11, "")
  t:HookScript("OnShow", function(s) for k = 1, s.__n do s:Left(k):SetFontObject(other) end end)
  local _, at = blk:Header(t, "A")
  t:Show()
  assertEqual(sizeOf(t:Left(at)), 14)
  blk:ReleaseAll()
  assertEqual(sizeOf(t:Left(at)), 12)
  assertFalse(blk:RuleOf(t):IsShown())
end)

-- ── the hot path ────────────────────────────────────────────────────────────────────────────

test("a repeat fill allocates nothing and sets no region again", function()
  local t, blk = tip(), block()
  -- the fixture's own writers make a table per line; these only count, as the client's do
  t.AddLine = function(s) s.__n = s.__n + 1 end
  t.AddDoubleLine = t.AddLine
  local OPTS = { rule = { token = "t.rule" }, step = 3, rt = "gtip.muted" }
  local function fill()
    t.__n = 2
    TB.__clearTip(t)
    blk:Header(t, "A", "b", OPTS)
  end
  t:Left(3); t:Left(4); t:Right(4); t:Left(5)
  fill()
  mocks.__fireTimers()
  fill()
  local sets = blk:RuleOf(t).__sets
  assertEqual(sizeOf(t:Left(4)), 15)
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  for _ = 1, 500 do fill() end
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  assertTrue(grown < 1, "grew " .. string.format("%.2f", grown) .. " KB over 500 warm fills")
  assertEqual(blk:RuleOf(t).__sets, sets)
end)
