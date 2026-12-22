-- tests/test_widgets_reorder_pool.lua — LibKa0s-Widgets-1.0: the pooled reorder list
-- (WidgetsReorderPool minor 1) and `IsDragging()` on both reorder lists (WidgetsReorder minor 8),
-- IR-LK-161 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, LibKa0s#161.
--
-- `ReorderPool(parent, opts)` owns its rows: each is made once (`create`) with its handle and its row
-- box, and a repaint binds the rows again (`bind`) without making a frame. Pinned here: the pool, its
-- handles and boxes, and its height; a repaint binds and builds nothing; a longer count grows the pool
-- and a shorter one hides the spare rows and keeps them; the drag through the real scripts (press,
-- move, release) reports `onMove(from, to)` as ReorderList's does, a boundary clamps it, a drag that
-- lands where it started says nothing; `bind`'s spec (draggable, dimmed, the ghost's text); a raising
-- bind costs its own row; a repaint or a hide during a drag ends it with no move; `onMove` may
-- repaint the list in place; the required fields. And `IsDragging()` on both lists, with
-- `list.dragging` kept as its internal alias.
--
-- The drag is driven the way tests/test_widgets_reorderlist.lua drives it, for the reason given there.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local test = Geom.test

local STRIDE = 30

--- A pool of `count` rows over a fresh parent, recording binds, creates and moves. `extra` merges
--- into the options; `data` is the host's list, rewritten by a move when `extra.reorder` is set.
local function build(count, extra)
  local parent = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  parent:SetSize(300, 600)
  local log = { binds = {}, made = 0, moved = {}, said = {} }
  local data = {}
  for i = 1, count do data[i] = "item " .. i end
  local opts = {
    stride = STRIDE, count = count,
    create = function(row) log.made = log.made + 1; row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
    bind = function(row, index) log.binds[#log.binds + 1] = index; row.label:SetText(data[index]); return { ghostText = data[index] } end,
    onMove = function(from, to) log.moved[#log.moved + 1] = { from, to } end,
    debug = function(fmt, ...) log.said[#log.said + 1] = fmt:format(...) end,
  }
  for k, v in pairs(extra or {}) do opts[k] = v end
  local rl = W.ReorderPool(parent, opts)
  return rl, log, data, parent
end

--- Grab data row `from` by its handle and move `n` rows DOWN; release unless `hold`.
local function drag(rl, from, n, hold)
  local handle = rl:RowFor(from).handle
  mocks.setMouseDown("LeftButton", true)
  mocks.setCursor(0, 1000)
  handle:__fire("OnMouseDown")
  mocks.setCursor(0, 1000 - n * rl.stride)
  W.__DragGhost:__fire("OnUpdate", 0.1)
  if hold then return end
  mocks.setMouseDown("LeftButton", false)
  W.__DragGhost:__fire("OnUpdate", 0.1)
end

local function shown(rl)
  local out = {}
  for _, row in ipairs(rl.frames) do if row:IsShown() then out[#out + 1] = row.index end end
  return table.concat(out, ",")
end

-- ── the minors ───────────────────────────────────────────────────────────────────────────────

-- The minor pin moves with the file (minor 2 and 9 at FU-LK-POOL; their own cases are in
-- tests/test_widgets_reorder_pool_ext.lua). Every other case here is minor 1's, unchanged.
test("ReorderPool: WidgetsReorderPool is at minor 2 and WidgetsReorder at 9, both paired on the shell", function()
  assertEqual(W.MODULES.WidgetsReorderPool, 2)
  assertEqual(W.__reorderPoolMinor, 2)
  assertEqual(W.__reorderPoolShellMinor, W.MINOR)
  assertEqual(W.MODULES.WidgetsReorder, 9)
  assertEqual(W.__reorderMinor, 9)
end)

-- ── IsDragging on ReorderList (WidgetsReorder 8) ─────────────────────────────────────────────

test("ReorderList: IsDragging answers false, then true and the row while a drag is in flight, then false", function()
  local list = W.ReorderList({ stride = STRIDE, onMove = function() end })
  local handles = {}
  for i = 1, 4 do
    local f = Geom.geomFrame(); f:SetSize(200, STRIDE)
    handles[i] = list:AddRow(f, { ghostText = "row " .. i })
  end
  list:Finish(Geom.geomFrame())
  assertFalse(list:IsDragging(), "nothing carried before a press")
  mocks.setMouseDown("LeftButton", true)
  mocks.setCursor(0, 1000)
  handles[3]:__fire("OnMouseDown")
  local on, index = list:IsDragging()
  assertTrue(on, "a press on a handle starts the drag")
  assertEqual(index, 3, "the carried row's index")
  assertEqual(list.dragging.index, 3, "list.dragging stays, the internal alias")
  handles[3]:__fire("OnMouseUp")
  assertFalse(list:IsDragging(), "the drop ends it")
  assertNil(list.dragging)
end)

test("ReorderList: Cancel ends a drag in flight, and IsDragging says so", function()
  local list = W.ReorderList({ stride = STRIDE })
  local f = Geom.geomFrame(); f:SetSize(200, STRIDE)
  local h = list:AddRow(f, {})
  list:AddRow(Geom.geomFrame(), {})
  list:Finish(Geom.geomFrame())
  mocks.setCursor(0, 1000)
  h:__fire("OnMouseDown")
  assertTrue((list:IsDragging()))
  list:Cancel()
  assertFalse(list:IsDragging())
  assertFalse(W.__DragGhost:IsShown(), "the ghost is down")
end)

-- ── the pool ─────────────────────────────────────────────────────────────────────────────────

test("ReorderPool: a row, a handle and a box per data row, each made once, bound in order", function()
  local rl, log = build(5)
  assertEqual(#rl.frames, 5)
  assertEqual(log.made, 5, "create once per row")
  assertEqual(table.concat(log.binds, ","), "1,2,3,4,5")
  for i, row in ipairs(rl.frames) do
    assertEqual(row.index, i)
    assertTrue(row.handle ~= nil and row.handle:IsShown(), "row " .. i .. " has a shown handle")
    assertTrue(row.box ~= nil and row.box:IsShown(), "row " .. i .. " has a shown box")
  end
  assertEqual(rl:Height(), 5 * STRIDE)
  assertEqual(rl.frame:GetHeight(), 5 * STRIDE, "the list's frame is the rows' height")
  assertEqual(rl:Stats().built, 5)
  assertEqual(rl:Stats().count, 5)
end)

test("ReorderPool: a repaint binds every row again and makes no frame, handle or box", function()
  local rl, log = build(25)
  local handle1, box1 = rl.frames[1].handle, rl.frames[1].box
  local made = 0
  local create = mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  log.binds = {}
  rl:Refresh()
  mocks.CreateFrame = create
  assertEqual(made, 0, "no frame made by a repaint")
  assertEqual(#log.binds, 25)
  assertEqual(log.made, 25, "create is not called again")
  assertTrue(rl.frames[1].handle == handle1 and rl.frames[1].box == box1, "the row keeps its handle and box")
end)

test("ReorderPool: a longer count grows the pool; a shorter one hides the spare rows and keeps them", function()
  local rl, log = build(3)
  rl:SetCount(6)
  assertEqual(#rl.frames, 6)
  assertEqual(log.made, 6)
  assertEqual(shown(rl), "1,2,3,4,5,6")
  rl:SetCount(2)
  assertEqual(#rl.frames, 6, "the pool never shrinks")
  assertEqual(shown(rl), "1,2")
  assertNil(rl.frames[4].index, "a hidden row holds no data row")
  assertEqual(#rl.rows, 2, "only the shown rows take part in a drag")
  assertEqual(rl:Height(), 2 * STRIDE)
  assertNil(rl:RowFor(3))
  rl:SetCount(4)
  assertEqual(log.made, 6, "growing back reuses the kept rows")
end)

test("ReorderPool: a count function is read on every Refresh", function()
  local n = 2
  local rl = build(0, { count = function() return n end })
  assertEqual(shown(rl), "1,2")
  n = 4
  rl:Refresh()
  assertEqual(shown(rl), "1,2,3,4")
end)

test("ReorderPool: rows sit a stride apart, rowHeight tall", function()
  local rl = build(3, { rowHeight = 24 })
  local row = rl.frames[3]
  assertEqual(row:GetHeight(), 24)
  local p = row.__points[1]
  assertEqual(p.point, "TOPLEFT")
  assertEqual(p.relativeTo, rl.frame)
  assertEqual(p.y, -2 * STRIDE)
  assertEqual(rl:Height(), 2 * STRIDE + 24, "the last row ends the list")
end)

-- ── the drag ─────────────────────────────────────────────────────────────────────────────────

test("ReorderPool: a drag reports where it landed, and IsDragging covers it", function()
  local rl, log = build(5)
  drag(rl, 1, 2, true)
  local on, index = rl:IsDragging()
  assertTrue(on)
  assertEqual(index, 1)
  assertTrue(W.__DragGhost:IsShown(), "the ghost follows the cursor")
  assertEqual(W.__DragGhost.text:GetText(), "item 1", "the ghost reads bind's ghostText")
  mocks.setMouseDown("LeftButton", false)
  W.__DragGhost:__fire("OnUpdate", 0.1)
  assertFalse(rl:IsDragging())
  assertEqual(#log.moved, 1)
  assertEqual(log.moved[1][1], 1)
  assertEqual(log.moved[1][2], 3)
end)

test("ReorderPool: a drag that lands where it started says nothing; a flat list clamps at its ends", function()
  local rl, log = build(5)
  drag(rl, 2, 0)
  assertEqual(#log.moved, 0)
  drag(rl, 4, 9)
  assertEqual(log.moved[1][2], 5)
end)

test("ReorderPool: a boundary (a number or a function) keeps a drag inside its group", function()
  local rl, log = build(5, { boundary = 3 })
  drag(rl, 1, 4)
  assertEqual(log.moved[1][2], 3)
  local rl2, log2 = build(5, { boundary = function() return 2 end })
  drag(rl2, 4, -3)
  assertEqual(log2.moved[1][2], 3)
end)

test("ReorderPool: onMove may rewrite the data and repaint the list in place", function()
  local rl, log, data
  rl, log, data = build(4, { onMove = function(from, to)
    local v = table.remove(data, from)
    table.insert(data, to, v)
    rl:Refresh()
  end })
  drag(rl, 1, 3)
  assertEqual(rl.frames[4].label:GetText(), "item 1", "the moved row is bound in its new place")
  assertEqual(rl.frames[1].label:GetText(), "item 2")
  assertEqual(rl.frames[1]:GetAlpha(), 1, "the picked-up row is back at full alpha")
  assertFalse(rl:IsDragging())
  drag(rl, 2, 1)
  assertEqual(rl.frames[3].label:GetText(), "item 3", "a second drag works on the repainted rows")
  assertTrue(#log.binds >= 12)
end)

test("ReorderPool: a repaint during a drag ends it with no move", function()
  local rl, log = build(5)
  drag(rl, 2, 2, true)
  rl:Refresh()
  assertFalse(rl:IsDragging())
  assertFalse(W.__DragGhost:IsShown())
  assertEqual(rl.frames[2]:GetAlpha(), 1)
  mocks.setMouseDown("LeftButton", false)
  rl.frames[2].handle:__fire("OnMouseUp")
  assertEqual(#log.moved, 0, "the release after the repaint moves nothing")
end)

test("ReorderPool: hiding the list during a drag ends it; Cancel is safe and keeps the rows", function()
  local rl, log = build(5)
  drag(rl, 3, 1, true)
  rl.frame:__fire("OnHide")
  assertFalse(rl:IsDragging())
  assertFalse(W.__DragGhost:IsShown())
  rl:Cancel(); rl:Cancel()
  assertEqual(shown(rl), "1,2,3,4,5", "Cancel gives no row back")
  drag(rl, 1, 1)
  assertEqual(#log.moved, 1, "the list still drags after a Cancel")
end)

-- ── bind's spec ──────────────────────────────────────────────────────────────────────────────

test("ReorderPool: bind's spec hides a row's handle (draggable = false) and dims its box", function()
  local fills = {}
  local rl = build(3, { bind = function(_, index)
    if index == 3 then return { draggable = false, dimmed = true } end
  end })
  assertTrue(rl.frames[1].handle:IsShown())
  assertFalse(rl.frames[3].handle:IsShown(), "no handle on a row that cannot be picked up")
  assertTrue(rl.frames[3].box:IsShown(), "it is still one of the list's blocks")
  fills[1] = rl.frames[1].box.__fillColor
  fills[3] = rl.frames[3].box.__fillColor
  assertTrue(fills[1] == W.ROW_BOX.FILL, "a plain row's fill")
  assertTrue(fills[3] == W.ROW_BOX.FILL_DIM, "a dimmed row's fill")
end)

test("ReorderPool: rowBox = false draws no box", function()
  local rl = build(2, { rowBox = false })
  assertNil(rl.frames[1].box)
end)

test("ReorderPool: a raising bind costs its own row; the others still bind", function()
  local seen = {}
  local handler = mocks.geterrorhandler
  local errors = 0
  mocks.geterrorhandler = function() return function() errors = errors + 1 end end
  local rl = build(3, { bind = function(_, index)
    if index == 2 then error("boom") end
    seen[#seen + 1] = index
  end })
  mocks.geterrorhandler = handler
  assertEqual(table.concat(seen, ","), "1,3")
  assertEqual(errors, 1)
  assertEqual(shown(rl), "1,2,3")
end)

test("ReorderPool: bind is required, and a stride must be a positive number", function()
  local parent = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  assertFalse(pcall(W.ReorderPool, parent, { stride = 20 }), "no bind")
  assertFalse(pcall(W.ReorderPool, parent, { stride = 0, bind = function() end }), "a zero stride")
  assertTrue(pcall(W.ReorderPool, parent, { bind = function() end }), "the stride defaults to 30")
end)
