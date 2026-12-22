-- tests/test_tooltip_block_show.lua — LibKa0s-TooltipBlock-1.0's show reassert (FU-LK-TIPFONT of
-- Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS, the owner's tooltip header that changed size
-- mid-fight). EllesmereUI's tooltip skin hooks OnShow and points every line of the tooltip at its
-- own font object, the lines a block had just put in its role fonts among them; a data refresh
-- (TOOLTIP_DATA_UPDATE) refills the tooltip with no new show, the block's sizes come back, and the
-- line flips between the two sizes. The block now hooks the tooltip's OnShow too and puts every
-- string it holds back on the role font it gave it, re-laying the tooltip out once when one moved,
-- and checks once more on the next frame for a skin whose hook runs after the library's.
--
-- The fake tooltip is tests/fixture_tooltip_block.lua's; "the other addon" is a plain OnShow hook.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local mocks = T.mocks

local TB = mocks.LibStub("LibKa0s-TooltipBlock-1.0")
local F = dofile("tests/fixture_tooltip_block.lua")

local seq = 0
local function block(spec)
  seq = seq + 1
  spec = spec or {}
  spec.name = spec.name or ("TestShowBlock" .. seq)
  return TB.NewBlock(spec)
end

local tips = {}
local function tip(opts)
  opts = opts or {}
  if opts.hidden == nil then opts.hidden = true end
  local t = F.tip(opts)
  tips[#tips + 1] = t
  return t
end

local function test(name, fn, opts)
  rawTest("tooltip block show: " .. name, function()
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

-- The other addon's body font (EllesmereUI's family at its body size).
local function otherFont() return F.font("Fonts\\Other.ttf", 11, "") end

-- An OnShow hook of the other addon's: every line's strings pointed at `font`, as
-- EllesmereUI.SetFontFamily does with SetFontObject.
local function repointer(font)
  return function(t)
    for k = 1, t:NumLines() do
      t:Left(k):SetFontObject(font)
      t:Right(k):SetFontObject(font)
    end
  end
end

-- Two lines, the first drawn at 14 in the block's "header" role and the second at 13 in "body".
local function fill(blk, t)
  t:AddLine("Item Search"); t:AddDoubleLine("Level 55-56", "30 spawns")
  assertTrue(blk:LineFont(t, t:Left(1), "header", 14))
  assertTrue(blk:LineFont(t, t:Right(2), "body", 13))
  return t:Left(1):GetFontObject(), t:Right(2):GetFontObject()
end

-- How many Shows a show of the hidden tooltip took: its own, and any re-layout.
local function show(t)
  local before = t.__showCalls
  t.__shown = false
  t:Show()
  return t.__showCalls - before
end

test("TooltipBlock is at minor 5 and TooltipBlockRoles at 2, paired", function()
  assertEqual(TB.MINOR, 5)
  assertEqual(TB.MODULES.TooltipBlock, 5)
  assertEqual(TB.MODULES.TooltipBlockRoles, 2)
  assertEqual(TB.__rolesShellMinor, 5)
  assertEqual(type(TB.__showTip), "function")
end)

test("another addon's OnShow repoint is put back on the role fonts, with one re-layout", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))   -- hooked at load, before the block's
  local blk = block()
  local head, body = fill(blk, t)
  assertEqual(show(t), 2, "the show and one re-layout")
  assertTrue(t:Left(1):GetFontObject() == head, "the header back on its role font")
  assertTrue(t:Right(2):GetFontObject() == body, "the right string back on its role font")
  assertTrue(t:Left(2):GetFontObject() == other, "a string the block never held is the other addon's")
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 2, "the next frame finds nothing moved and re-lays nothing out")
  assertEqual(t:Left(1):GetFontObject():GetFont(), "Fonts\\FRIZQT__.TTF")
end)

test("no repoint, no re-layout", function()
  local t = tip()
  local blk = block()
  local head = fill(blk, t)
  assertEqual(show(t), 1, "the show alone")
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 1, "no re-layout on the next frame either")
  assertTrue(t:Left(1):GetFontObject() == head)
end)

test("the re-layout's own show is not reasserted again (re-entry guard)", function()
  local t = tip({ showFires = true })
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  local head = fill(blk, t)
  -- The re-layout's Show fires OnShow again here: the other addon repoints once more, and the
  -- guard keeps the block from answering it inside its own show.
  assertEqual(show(t), 2, "the show and exactly one re-layout")
  assertTrue(t:Left(1):GetFontObject() == other, "the nested show's repoint stands until the next frame")
  assertTrue(head ~= other)
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 3, "the next frame's check re-lays out once, and never recurses")
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 3, "and runs once per show")
end)

test("after the clear nothing is reasserted", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  fill(blk, t)
  t:ClearLines()
  t:AddLine("Someone else's line")
  assertEqual(show(t), 1, "no re-layout")
  assertTrue(t:Left(1):GetFontObject() == other, "the other addon's font stands")
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 1)
  assertEqual(blk:Held(t), 0)
end)

test("a skin whose hook runs after the library's is put back on the next frame", function()
  local t = tip()
  local other = otherFont()
  local blk = block()
  local head, body = fill(blk, t)       -- the block hooks OnShow first
  t:HookScript("OnShow", repointer(other))
  assertEqual(show(t), 1, "nothing had moved when the block's hook ran")
  assertTrue(t:Left(1):GetFontObject() == other)
  mocks.__fireTimers()
  assertTrue(t:Left(1):GetFontObject() == head, "the next frame's check puts the header back")
  assertTrue(t:Right(2):GetFontObject() == body)
  assertEqual(t.__showCalls, 2, "and re-lays the tooltip out once")
  mocks.__fireTimers()
  assertEqual(t.__showCalls, 2, "the check runs once per show")
end)

test("a string the host put back itself through RestoreFonts is not reasserted", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  local own = t:Left(1):GetFontObject()
  fill(blk, t)
  blk:RestoreFonts(t)
  assertTrue(t:Left(1):GetFontObject() == own)
  assertEqual(show(t), 1, "no re-layout")
  mocks.__fireTimers()
  assertTrue(t:Left(1):GetFontObject() == other, "the other addon's font stands")
  assertEqual(t.__showCalls, 1)
end)

test("a role line drawn by AppendRoles is reasserted too", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  assertEqual(blk:AppendRoles(t, { { role = "heading", left = "Drops" }, { left = "Linen", right = "3" } },
    { base = 12 }), 1)
  local head = t:Left(1):GetFontObject()
  assertTrue(head ~= other)
  assertEqual(show(t), 2)
  assertTrue(t:Left(1):GetFontObject() == head)
end)

test("OnShow is hooked once per tooltip, by every block, and never on one no block touched", function()
  local t = tip()
  fill(block(), t)
  assertTrue(block():LineFont(t, t:Left(2), "header", 15))
  block():Mark(t, 1)
  assertEqual(#t.__hooks.OnShow, 1)
  local untouched = tip()
  block()
  assertEqual(untouched.__hooks.OnShow, nil)
  assertEqual(show(untouched), 1)
end)

test("every block's held strings on the tooltip are put back", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local a, b = block(), block()
  t:AddLine("A"); t:AddLine("B")
  assertTrue(a:LineFont(t, t:Left(1), "header", 14))
  assertTrue(b:LineFont(t, t:Left(2), "header", 15))
  local fa, fb = t:Left(1):GetFontObject(), t:Left(2):GetFontObject()
  assertEqual(show(t), 2, "one re-layout for both blocks")
  assertTrue(t:Left(1):GetFontObject() == fa)
  assertTrue(t:Left(2):GetFontObject() == fb)
end)

test("a forbidden tooltip is left alone on show", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  fill(blk, t)
  t.forbidden = true
  assertEqual(show(t), 1)
  mocks.__fireTimers()
  assertTrue(t:Left(1):GetFontObject() == other)
  t.forbidden = false
end)

test("a raising re-layout is swallowed and the guard released", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  local head = fill(blk, t)
  local realShow = t.Show
  local raised = 0
  t.__shown = false
  realShow(t)                                   -- shown, the block's reassert ran with the real Show
  t:Left(1):SetFontObject(other)
  t.Show = function() raised = raised + 1; error("re-layout failed") end
  TB.__showTip(t)
  assertEqual(raised, 1)
  assertTrue(t:Left(1):GetFontObject() == head)
  t.Show = realShow
  t:Left(1):SetFontObject(other)
  mocks.__fireTimers()                          -- the guard is down: the next-frame check runs
  assertTrue(t:Left(1):GetFontObject() == head)
end)

test("a warm show allocates nothing", function()
  local t = tip()
  local other = otherFont()
  t:HookScript("OnShow", repointer(other))
  local blk = block()
  fill(blk, t)
  show(t); mocks.__fireTimers()
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  for _ = 1, 500 do
    t.__shown = false
    t:Show()
  end
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  mocks.__fireTimers()
  assertTrue(grown < 1, "grew " .. string.format("%.2f", grown) .. " KB over 500 shows")
end)
