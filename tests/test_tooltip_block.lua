-- tests/test_tooltip_block.lua — LibKa0s-TooltipBlock-1.0's reads and block lifecycle (LibKa0s#124
-- part 1, LK-124B of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125): HookType's one
-- trampoline per data type and its swappable hook list, the secret-safe reads, NewBlock, Guard's
-- per-block re-entry guard, and the mark cleared by OnHide and OnTooltipCleared. The behavior is the
-- one Item Search (core/CompatSearch.lua, modules/ItemSearchTip.lua) and Loot History
-- (core/CompatTooltip.lua, modules/HoldingsTip.lua) agree on.
--
-- The painters are tests/test_tooltip_block_paint.lua's. The fake tooltip is
-- tests/fixture_tooltip_block.lua's.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue, assertNil, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertNil, T.assertFalse
local mocks = T.mocks

local TB = mocks.LibStub("LibKa0s-TooltipBlock-1.0")
local F = dofile("tests/fixture_tooltip_block.lua")
local Kit = dofile("tests/_kit/framework.lua")

local seq = 0
local function blockName() seq = seq + 1; return "TestBlock" .. seq end

local function test(name, fn, opts)
  rawTest("tooltip block: " .. name, function()
    local savedTramp, savedHooks = TB.__trampolines, TB.__hooks
    TB.__trampolines, TB.__hooks = {}, {}
    local restore = F.install(mocks, opts or { tdp = true })
    local ok, err = pcall(fn)
    mocks.__fireTimers()
    restore()
    TB.__trampolines, TB.__hooks = savedTramp, savedHooks
    if not ok then error(err, 0) end
  end)
end

-- ── the major ───────────────────────────────────────────────────────────────────────────────

test("the major is published at minor 3 with its module row", function()
  assertTrue(TB ~= nil, "LibKa0s-TooltipBlock-1.0 loads")
  assertEqual(TB.MINOR, 3)
  assertEqual(TB.MODULES.TooltipBlock, 3)
  assertEqual(TB.RULE_TEXTURE, "Interface\\Buttons\\WHITE8X8")
  assertEqual(TB.RULE_INSET, 8)
  assertEqual(TB.RULE_TOKEN, "divider")
end)

-- ── HookType ────────────────────────────────────────────────────────────────────────────────

test("HookType registers one client post call per data type, resolved by name", function()
  local seen = {}
  local function a(_, data) seen[#seen + 1] = "a:" .. tostring(data.id) end
  local function b(_, data) seen[#seen + 1] = "b:" .. tostring(data.id) end
  assertTrue(TB.HookType("Item", a))
  assertTrue(TB.HookType("Item", b))
  assertTrue(TB.HookType("Item", a), "a second hook of the same fn keeps one entry")
  assertEqual(#F.postCalls, 1, "one trampoline for Item, ever")
  assertEqual(F.postCalls[1].kind, 0, "Enum.TooltipDataType.Item")
  F.post(0, {}, { id = 7 })
  assertEqual(table.concat(seen, ","), "b:7,a:7", "each hook once, in registration order (a re-registered last)")
  assertTrue(TB.HookType("Currency", a))
  assertEqual(#F.postCalls, 2, "Currency has its own trampoline")
  assertEqual(F.postCalls[2].kind, 21)
end)

test("UnhookType swaps the list: the trampoline stays and calls nothing for the removed fn", function()
  local n = 0
  local function a() n = n + 1 end
  local function b() TB.UnhookType("Item", b) end   -- unhooks itself mid-dispatch
  TB.HookType("Item", b)
  TB.HookType("Item", a)
  F.post(0, {}, {})
  assertEqual(n, 1, "a still ran after b removed itself in the same dispatch")
  assertFalse(TB.UnhookType("Item", b), "b is gone")
  assertTrue(TB.UnhookType("Item", a))
  F.post(0, {}, {})
  assertEqual(n, 1, "nothing runs now")
  assertEqual(#F.postCalls, 1, "the client's post call is never removed")
end)

test("one hook's error reaches the error handler and the next hook still runs", function()
  local caught, ran = nil, false
  local savedHandler = mocks.geterrorhandler
  mocks.geterrorhandler = function() return function(e) caught = e end end
  local ok, err = pcall(function()
    TB.HookType("Item", function() error("boom", 0) end)
    TB.HookType("Item", function() ran = true end)
    F.post(0, {}, {})
  end)
  mocks.geterrorhandler = savedHandler
  if not ok then error(err, 0) end
  assertEqual(caught, "boom")
  assertTrue(ran, "the second host's hook ran")
end)

test("the trampoline reaches a newer dispatcher at call time (a minor upgrade)", function()
  local saved = TB.__dispatch
  local hits = 0
  TB.HookType("Item", function() end)
  TB.__dispatch = function(typeName) if typeName == "Item" then hits = hits + 1 end end
  local ok, err = pcall(F.post, 0, {}, {})
  TB.__dispatch = saved
  if not ok then error(err, 0) end
  assertEqual(hits, 1)
end)

test("HookType answers false without TooltipDataProcessor, without the type, or without a function", function()
  assertFalse(TB.HookType("Item", "not a function"))
  assertFalse(TB.HookType("Toy", function() end), "no such type in the enum")
  assertEqual(#F.postCalls, 0)
end)

test("HookType answers false on a client without TooltipDataProcessor", function()
  assertFalse(TB.HookType("Item", function() end))
  assertNil(TB.__hooks.Item, "nothing kept")
end, { tdp = false })

test("HookType answers false where the enum lacks Currency (a client without it)", function()
  assertFalse(TB.HookType("Currency", function() end))
  assertTrue(TB.HookType("Item", function() end))
end, { tdp = true, types = { Item = 0 } })

-- ── the reads ───────────────────────────────────────────────────────────────────────────────

test("ItemID and CurrencyID read data.id, else the hyperlink, and nothing else", function()
  assertEqual(TB.ItemID({ id = 19019 }), 19019)
  assertEqual(TB.ItemID({ hyperlink = "|cffa335ee|Hitem:19019::::|h[Thunderfury]|h|r" }), 19019)
  assertNil(TB.ItemID({ id = 0 }), "a non-positive id")
  assertNil(TB.ItemID({ lines = { { leftText = "item:5" } } }), "a line's text is never read")
  assertNil(TB.ItemID(nil)); assertNil(TB.ItemID("item:5"))
  assertEqual(TB.CurrencyID({ id = 1792 }), 1792)
  assertEqual(TB.CurrencyID({ hyperlink = "|Hcurrency:2245:0|h[Flightstones]|h" }), 2245)
  assertNil(TB.CurrencyID({ hyperlink = "|Hitem:5|h" }))
end)

test("a secret id, hyperlink or data table answers nil and is never compared", function()
  local restore = Kit.installSecretValue()
  local ok, err = pcall(function()
    assertNil(TB.ItemID({ id = Kit.secret(5) }))
    assertNil(TB.ItemID({ hyperlink = Kit.secret("item:5") }))
    assertNil(TB.ItemID(Kit.secret({ id = 5 })))
    assertNil(TB.CurrencyID({ id = Kit.secret(5) }))
  end)
  restore()
  if not ok then error(err, 0) end
end)

test("Writable needs AddLine and AddDoubleLine and refuses a forbidden tooltip", function()
  assertTrue(TB.Writable(F.tip()))
  assertFalse(TB.Writable(F.tip({ forbidden = true })))
  assertFalse(TB.Writable({ AddLine = function() end }))
  assertFalse(TB.Writable(nil))
end)

test("IsComparison matches ShoppingTooltip%d$ by name", function()
  assertTrue(TB.IsComparison(F.tip({ name = "ShoppingTooltip1" })))
  assertTrue(TB.IsComparison(F.tip({ name = "ItemRefShoppingTooltip2" })))
  assertFalse(TB.IsComparison(F.tip({ name = "GameTooltipX" })))
  assertFalse(TB.IsComparison(F.tip({ unnamed = true })))
end)

test("ShownItemID reads a shown tooltip's GetItem link, or its own Item data", function()
  local tip = F.tip()
  tip.__link = "|Hitem:6948::|h[Hearthstone]|h"
  assertEqual(TB.ShownItemID(tip), 6948)
  tip.__shown = false
  assertNil(TB.ShownItemID(tip), "hidden")
  local data = F.tip()
  function data.GetTooltipData(_) return { type = 0, id = 2589 } end
  assertEqual(TB.ShownItemID(data), 2589)
  function data.GetTooltipData(_) return { type = 1, id = 133 } end
  assertNil(TB.ShownItemID(data), "a spell tooltip's id is a spell id")
  assertNil(TB.ShownItemID(F.tip({ forbidden = true })))
end)

test("LeftLine, RightLine and NumLines read the named lines; a secret count answers nil", function()
  local tip = F.tip()
  tip:AddDoubleLine("a", "b")
  assertTrue(TB.LeftLine(tip, 1) == tip:Left(1))
  assertTrue(TB.RightLine(tip, 1) == tip:Right(1))
  assertNil(TB.LeftLine(tip, 0)); assertNil(TB.LeftLine(F.tip({ unnamed = true }), 1))
  assertEqual(TB.NumLines(tip), 1)
  local restore = Kit.installSecretValue()
  local secret = F.tip({ secretLines = Kit.secret(4) })
  local ok, err = pcall(function()
    assertNil(TB.NumLines(secret))
    assertNil(TB.LeftLine(F.tip({ secretName = Kit.secret("X") }), 1))
  end)
  restore()
  tip:Dispose(); secret:Dispose()
  if not ok then error(err, 0) end
end)

-- ── NewBlock and Guard ──────────────────────────────────────────────────────────────────────

test("NewBlock needs a name and answers the same block for the same name", function()
  local ok = pcall(TB.NewBlock, {})
  assertFalse(ok, "no name raises")
  local name = blockName()
  local a = TB.NewBlock({ name = name })
  local cleared = 0
  local b = TB.NewBlock({ name = name, onClear = function() cleared = cleared + 1 end })
  assertTrue(a == b, "one block per name")
  assertTrue(type(b.onClear) == "function", "the later spec's fields are taken over")
end)

test("Guard is per block: a re-entry of the same block writes nothing, another block runs", function()
  local a = TB.NewBlock({ name = blockName() })
  local b = TB.NewBlock({ name = blockName() })
  local inner, other
  local res = a:Guard(function()
    inner = a:Guard(function() return "nested" end)
    other = b:Guard(function() return "other" end)
    return "outer"
  end)
  assertEqual(res, "outer")
  assertFalse(inner, "the same block re-entered answers false")
  assertEqual(other, "other", "a different block is not blocked")
end)

test("Guard releases the busy flag before raising again", function()
  local a = TB.NewBlock({ name = blockName() })
  local ok, err = pcall(a.Guard, a, function() error("bad", 0) end)
  assertFalse(ok); assertEqual(err, "bad")
  assertEqual(a:Guard(function() return 1 end), 1, "not stuck busy")
end)

test("Guard brackets the call into perf.Note while perf.on", function()
  local notes = {}
  local perf = { on = true, Note = function(key, ms) notes[#notes + 1] = { key, ms } end }
  local a = TB.NewBlock({ name = blockName(), perf = perf })
  a:Guard(function() mocks.__profileMs = (mocks.__profileMs or 0) + 3 end)
  assertEqual(#notes, 1); assertEqual(notes[1][1], "tooltipBlock")
  perf.on = false
  a:Guard(function() end)
  assertEqual(#notes, 1, "no bracket while perf is off")
  local b = TB.NewBlock({ name = blockName(), perf = { on = true, Note = perf.Note }, perfKey = "holdings" })
  b:Guard(function() end)
  assertEqual(notes[2][1], "holdings")
end)

-- PF-LK-02: the bracket states where it ran, so the capture observes the tooltip bucket's placement
-- (Trade Craft 20261210-122656 A3, Item Search 20261210-122253). Perf's Note takes a third argument:
-- a parent key observed inside it, `false` observed at top level, nil nothing stated.
test("Guard passes perf.Note false, observed at top level, when the spec names no parent", function()
  local notes = {}
  local perf = { on = true, Note = function(...) notes[#notes + 1] = { n = select("#", ...), ... } end }
  TB.NewBlock({ name = blockName(), perf = perf }):Guard(function() end)
  assertEqual(notes[1].n, 3, "three arguments")
  assertEqual(notes[1][3], false, "false: observed at top level, never nil (not stated)")
end)

test("Guard passes the spec's perfParent as the observed parent", function()
  local notes = {}
  local perf = { on = true, Note = function(key, ms, parent) notes[#notes + 1] = { key, ms, parent } end }
  local blk = TB.NewBlock({ name = blockName(), perf = perf, perfKey = "tooltip", perfParent = "bagScan" })
  blk:Guard(function() end)
  assertEqual(notes[1][1], "tooltip"); assertEqual(notes[1][3], "bagScan")
  assertEqual(blk.perfParent, "bagScan", "held on the block")
end)

test("Guard still records through a host facade whose Note takes two arguments", function()
  local notes = {}
  local perf = { on = true, Note = function(key, ms) notes[#notes + 1] = { key, ms } end }
  local blk = TB.NewBlock({ name = blockName(), perf = perf, perfParent = "outer" })
  assertEqual(blk:Guard(function() return "done" end), "done", "the call's answer is unchanged")
  assertEqual(#notes, 1); assertEqual(notes[1][1], "tooltipBlock")
  assertEqual(type(notes[1][2]), "number", "the elapsed ms still lands")
end)

test("Guard's placement reaches a real Perf capture as an observation", function()
  local Perf = mocks.LibStub("LibKa0s-Perf-1.0")
  local latch = T.lifecycle:New{ name = "TBPerf", standDown = function() end, standUp = function() end }
  local P = Perf:New({ name = "TBPerf", sv = "TBPerfDB", lifecycle = latch, log = function() end,
    print = function() end, buckets = { { key = "outer" }, { key = "tooltipBlock" }, { key = "tip" } } })
  P.on = true
  TB.NewBlock({ name = blockName(), perf = P }):Guard(function() end)
  TB.NewBlock({ name = blockName(), perf = P, perfKey = "tip", perfParent = "outer" }):Guard(function() end)
  local r = P.BuildRecord("cap")
  assertEqual(r.buckets.tooltipBlock.observedWithin, false, "observed at top level")
  assertEqual(r.buckets.tip.observedWithin, "outer", "observed inside the named parent")
  _G.TBPerfDB = nil
end)

test("NewBlock refuses a perfParent that is neither a bucket key nor false", function()
  local ok, err = pcall(TB.NewBlock, { name = blockName(), perfParent = 7 })
  assertFalse(ok)
  assertTrue(tostring(err):find("perfParent", 1, true) ~= nil, "names the field: " .. tostring(err))
end)

-- ── Mark and the clear ──────────────────────────────────────────────────────────────────────

test("Mark holds until the tooltip clears or hides, hooking each script once (HasScript checked)", function()
  local cleared = {}
  local blk = TB.NewBlock({ name = blockName(), onClear = function(tip) cleared[#cleared + 1] = tip end })
  local tip = F.tip()
  assertTrue(blk:Mark(tip, 42))
  assertTrue(blk:Marked(tip, 42)); assertFalse(blk:Marked(tip, 43))
  blk:Mark(tip, 42)
  assertEqual(#tip.__hooks.OnHide, 1, "OnHide hooked once")
  assertEqual(#tip.__hooks.OnTooltipCleared, 1, "OnTooltipCleared hooked once")
  tip:ClearLines()
  assertFalse(blk:Marked(tip, 42), "the clear drops the mark")
  assertEqual(#cleared, 1, "onClear ran for the marked tooltip")
  tip:ClearLines()
  assertEqual(#cleared, 1, "not again for a tooltip the block no longer marks")
  blk:Mark(tip, 7); tip:Hide()
  assertFalse(blk:Marked(tip, 7), "the hide drops it too")
  local noCleared = F.tip({ noCleared = true })
  blk:Mark(noCleared, 1)
  assertNil(noCleared.__hooks.OnTooltipCleared, "no OnTooltipCleared hook where HasScript says none")
  assertEqual(#noCleared.__hooks.OnHide, 1)
  tip:Dispose(); noCleared:Dispose()
end)

test("one watch per tooltip across blocks; each block clears only its own mark", function()
  local a = TB.NewBlock({ name = blockName() })
  local b = TB.NewBlock({ name = blockName() })
  local tip = F.tip()
  a:Mark(tip, 1); b:Mark(tip, 2)
  assertEqual(#tip.__hooks.OnHide, 1, "the library hooks a tooltip once, for every block")
  b:Unmark(tip)
  assertFalse(b:Marked(tip, 2)); assertTrue(a:Marked(tip, 1))
  tip:Dispose()
end)

test("Mark refuses a forbidden tooltip and a nil key", function()
  local blk = TB.NewBlock({ name = blockName() })
  local tip = F.tip({ forbidden = true })
  assertFalse(blk:Mark(tip, 1))
  assertNil(tip.__hooks.OnHide, "a forbidden tooltip is never hooked")
  assertFalse(blk:Mark(F.tip(), nil))
end)

test("a raising onClear reaches the error handler and the other blocks still clear", function()
  local caught
  local savedHandler = mocks.geterrorhandler
  mocks.geterrorhandler = function() return function(e) caught = e end end
  local a = TB.NewBlock({ name = blockName(), onClear = function() error("clear failed", 0) end })
  local b = TB.NewBlock({ name = blockName() })
  local tip = F.tip()
  local ok, err = pcall(function()
    a:Mark(tip, 1); b:Mark(tip, 2)
    tip:ClearLines()
  end)
  mocks.geterrorhandler = savedHandler
  tip:Dispose()
  if not ok then error(err, 0) end
  assertEqual(caught, "clear failed")
  assertFalse(b:Marked(tip, 2))
end)

test("a block made by an older minor takes this minor's methods (one shared metatable)", function()
  local blk = TB.NewBlock({ name = blockName() })
  assertTrue(getmetatable(blk) == TB.__blockMeta)
  assertTrue(type(TB.__blockMeta.__index.Separator) == "function")
end)
