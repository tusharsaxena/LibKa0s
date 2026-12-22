-- tests/test_widgets_reorder_pool_ext.lua — LibKa0s-Widgets-1.0: the extended pooled reorder list
-- (WidgetsReorderPool minor 2) and the drag engine's own drop geometry and clamp with the row box on
-- its own (WidgetsReorder minor 9), FU-LK-POOL of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS
-- (the owner's C6, option A; 03_SPEC.md 1.2, E1 and E2 a-d).
--
-- Pinned here: E1, the engine drags by a list's `__dropAt` and clamps by its `__clamp` when it
-- carries them and by the stride and boundary when it does not, and `RowBox` / `ReleaseRowBox`;
-- E2 (a) rows of mixed heights at cumulative tops, a measured row, the hit test by tops; (b) kinds
-- with their own pools, a fixed heading with no handle or box that splits the list into sections a
-- drag cannot leave, `onMove` and `DataIndex` in data indices; (c) `release`, `Release`, `Attach`,
-- `Park`, `Destroy` and `restyle`; (d) the stepped first build through LibKa0s-Stepper-1.0, its
-- clamp to the rows built, its stop on a hide and a Cancel and its resumption. A list that asks for
-- none of it is minor 1's list: tests/test_widgets_reorder_pool.lua pins that, unchanged.
--
-- The drag is driven the way tests/test_widgets_reorder_pool.lua drives it.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local test = Geom.test

local HEAD, ROW = 12, 28

--- A fresh parent frame.
local function holder()
  local p = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  p:SetSize(300, 600)
  return p
end

--- A list over `entries` (a list of "h" for a heading and anything else for a data row), with a
--- heading kind and a row kind; `extra` merges into the options. Answers rl, log.
local function sections(entries, extra)
  local log = { moved = {}, made = { head = 0, row = 0 }, binds = {}, released = 0, restyled = 0 }
  local opts = {
    stride = 32, rowHeight = ROW, count = function() return #entries end,
    kindOf = function(i) return entries[i] == "h" and "head" or "row" end,
    kinds = {
      head = { fixed = true, height = HEAD,
        create = function() log.made.head = log.made.head + 1 end,
        bind = function(_, i) log.binds[#log.binds + 1] = "h" .. i end },
      row = { height = ROW,
        create = function(row) log.made.row = log.made.row + 1; row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
        bind = function(row, i, rl)
          log.binds[#log.binds + 1] = "r" .. i
          row.label:SetText(entries[i])
          return { ghostText = entries[i], draggable = rl:DataIndex(i) ~= 99 }
        end },
    },
    onMove = function(from, to) log.moved[#log.moved + 1] = { from, to } end,
    release = function() log.released = log.released + 1 end,
  }
  for k, v in pairs(extra or {}) do opts[k] = v end
  return W.ReorderPool(holder(), opts), log
end

--- Grab list index `from` by its handle and move the cursor `dy` px DOWN; release unless `hold`.
local function dragBy(rl, from, dy, hold)
  local handle = rl:RowFor(from).handle
  mocks.setMouseDown("LeftButton", true)
  mocks.setCursor(0, 1000)
  handle:__fire("OnMouseDown")
  mocks.setCursor(0, 1000 - dy)
  W.__DragGhost:__fire("OnUpdate", 0.1)
  if hold then return end
  mocks.setMouseDown("LeftButton", false)
  W.__DragGhost:__fire("OnUpdate", 0.1)
end

local function tops(rl)
  local out = {}
  for i = 1, rl:Stats().laid do out[#out + 1] = tostring(-rl:RowFor(i).__points[1].y) end
  return table.concat(out, ",")
end

--- Every pending timer run until none is left (a list an earlier case left stepping finishes), so a
--- case's frames count its own list's steps alone.
local function drain()
  for _ = 1, 100 do
    if mocks.__fireTimers() == 0 then return end
  end
end

--- `n` frames: the clock moved on, then every handle armed before it run. The profile clock stands
--- still, so a step stops at `stepRows`, never at the time budget. Answers how many ran.
local function frames(n)
  local ran = 0
  for _ = 1, n do
    mocks.__now = (mocks.__now or 0) + 0.016
    ran = ran + mocks.__fireTimers()
  end
  return ran
end

-- ── the minors ───────────────────────────────────────────────────────────────────────────────

test("ReorderPool ext: WidgetsReorder is at minor 9, WidgetsReorderPool at 2, and the band shares its search", function()
  assertEqual(W.MODULES.WidgetsReorder, 9)
  assertEqual(W.__reorderMinor, 9)
  assertEqual(W.MODULES.WidgetsReorderPool, 2)
  assertEqual(type(W.__bandTops), "function", "the band's binary search over tops, published")
  assertEqual(W.__bandTops({ 0, 20, 60 }, { 20, 40, 20 }, 3, 59), 2)
  assertEqual(W.__bandTops({ 0, 20, 60 }, { 20, 40, 20 }, 3, 60), 3)
  assertEqual(W.__bandTops({ 0, 20, 60 }, { 20, 40, 20 }, 3, 500), 3, "past the end: the last")
end)

-- ── E1: the engine's seams ───────────────────────────────────────────────────────────────────

test("ReorderPool ext: a list that asks for nothing extended carries neither seam (minor 1's drag)", function()
  local rl = W.ReorderPool(holder(), { count = 3, bind = function() end })
  assertNil(rl.__dropAt)
  assertNil(rl.__clamp)
  assertNil(rl:Stats().laid, "minor 1's Stats")
  local list = W.ReorderList({ stride = 30 })
  assertNil(list.__dropAt)
  assertNil(list.__clamp)
end)

test("ReorderPool ext: the engine drops where a list's __dropAt says, clamped by its __clamp", function()
  local moved = {}
  local list = W.ReorderList({ stride = 30, onMove = function(f, t) moved[#moved + 1] = f .. ">" .. t end })
  local handles = {}
  for i = 1, 5 do
    local f = Geom.geomFrame(); f:SetSize(200, 30)
    handles[i] = list:AddRow(f, {})
  end
  list:Finish(Geom.geomFrame())
  local seen
  list.__dropAt = function(row, dy) seen = dy; return row.index + 3 end
  mocks.setMouseDown("LeftButton", true)
  mocks.setCursor(0, 1000)
  handles[1]:__fire("OnMouseDown")
  mocks.setCursor(0, 990)
  W.__DragGhost:__fire("OnUpdate", 0.1)
  handles[1]:__fire("OnMouseUp")
  assertEqual(seen, 10, "dy is the px the cursor moved down")
  assertEqual(moved[1], "1>4", "the stride (10 px is no row) gave way to the list's geometry")
  list.__clamp = function(_, to) return math.min(to, 2) end
  handles[1]:__fire("OnMouseDown")
  W.__DragGhost:__fire("OnUpdate", 0.1)
  handles[1]:__fire("OnMouseUp")
  assertEqual(moved[2], "1>2", "the list's clamp, not the boundary")
  mocks.setMouseDown("LeftButton", false)
end)

test("ReorderPool ext: RowBox puts a box one level below its parent; ReleaseRowBox takes it back once", function()
  local parent = Geom.geomFrame()
  local box = W.RowBox(parent, { inset = 2 })
  assertTrue(box:GetParent() == parent, "on the parent")
  assertTrue(box:IsShown())
  assertTrue(box.fill.__colorTexture[4] == W.ROW_BOX.FILL[4], "the plain fill")
  assertEqual(box.__points[1].x, 2, "inset")
  local dim = W.RowBox(Geom.geomFrame(), { dimmed = true })
  assertTrue(dim.fill.__colorTexture[4] == W.ROW_BOX.FILL_DIM[4], "the muted fill")
  assertTrue(W.ReleaseRowBox(box))
  assertFalse(box:IsShown())
  assertTrue(box:GetParent() ~= parent, "off the host's frame")
  assertFalse(W.ReleaseRowBox(box), "idempotent")
  assertFalse(W.ReleaseRowBox({}), "not a RowBox box")
  local again = W.RowBox(Geom.geomFrame(), {})
  assertTrue(again == box, "the free list hands it out again")
  W.ReleaseRowBox(again); W.ReleaseRowBox(dim)
end)

-- ── E2 (a): heights ──────────────────────────────────────────────────────────────────────────

test("ReorderPool ext: rows of a height function sit at cumulative tops, and Height is the last bottom", function()
  local hs = { 20, 40, 20, 30 }
  local rl = W.ReorderPool(holder(), { count = 4, gap = 0, bind = function() end,
    height = function(i) return hs[i] end })
  assertEqual(tops(rl), "0,20,60,80")
  assertEqual(rl:Height(), 110)
  assertEqual(rl.frame:GetHeight(), 110)
  assertEqual(rl:RowFor(2):GetHeight(), 40)
  assertEqual(rl:RowFor(2).handle:GetHeight(), 40, "the handle is the row's height")
end)

test("ReorderPool ext: the gap defaults to stride - rowHeight, so one height lays minor 1's tops", function()
  local rl = W.ReorderPool(holder(), { stride = 32, rowHeight = 28, height = 28, count = 3, bind = function() end })
  assertEqual(tops(rl), "0,32,64")
  assertEqual(rl:Height(), 2 * 32 + 28, "(count - 1) * stride + rowHeight, as minor 1's")
  local g = W.ReorderPool(holder(), { stride = 32, rowHeight = 28, height = 28, gap = 10, count = 3, bind = function() end })
  assertEqual(tops(g), "0,38,76", "opts.gap wins")
end)

test("ReorderPool ext: a drag over mixed heights lands by tops, not by the stride", function()
  local hs = { 20, 60, 20, 20 }
  local moved = {}
  local rl = W.ReorderPool(holder(), { count = 4, gap = 0, bind = function() end,
    height = function(i) return hs[i] end, onMove = function(f, t) moved[#moved + 1] = f .. ">" .. t end })
  dragBy(rl, 1, 45)   -- the carried row's middle: 10 + 45 = 55, inside row 2 (20..80)
  assertEqual(moved[1], "1>2", "the stride (30) would have said row 3")
  dragBy(rl, 1, 75)   -- 85: row 3 (80..100)
  assertEqual(moved[2], "1>3")
  dragBy(rl, 4, -45)  -- 110 - 45 = 65: row 2
  assertEqual(moved[3], "4>2")
end)

test("ReorderPool ext: a measured row is as tall as its bind answers, and the rows under it follow", function()
  local tall = { 30, 50, 30 }
  local rl = W.ReorderPool(holder(), { count = 3, gap = 0, measured = true,
    bind = function(_, i) return { height = tall[i] } end })
  assertEqual(tops(rl), "0,30,80")
  assertEqual(rl:Height(), 110)
  tall[2] = 70
  rl:Refresh()
  assertEqual(tops(rl), "0,30,100", "measured again on every Refresh")
end)

test("ReorderPool ext: a measured row that answers nothing is its frame's height, else rowHeight", function()
  local rl = W.ReorderPool(holder(), { count = 2, gap = 0, rowHeight = 24, measured = true,
    bind = function(row, i) if i == 1 then row:SetHeight(44) end end })
  assertEqual(tops(rl), "0,44")
  assertEqual(rl:Height(), 44 + 24)
end)

-- ── E2 (b): kinds and headings ───────────────────────────────────────────────────────────────

test("ReorderPool ext: each kind has its own pool and create; a heading has no handle and no box", function()
  local rl, log = sections({ "h", "a", "b", "h", "c" })
  assertEqual(log.made.head, 2)
  assertEqual(log.made.row, 3)
  assertEqual(rl:Stats().builtBy.head, 2)
  assertEqual(rl:Stats().builtBy.row, 3)
  assertEqual(rl:Stats().data, 3, "three data rows among five")
  local head, row = rl:RowFor(1), rl:RowFor(2)
  assertNil(head.handle, "a heading is never picked up")
  assertNil(head.box, "nor boxed")
  assertTrue(row.handle:IsShown() and row.box:IsShown())
  assertEqual(tops(rl), "0,16,48,80,96", "a 12 px heading, 28 px rows, the 4 px gap under each")
  assertEqual(rl:Height(), 96 + ROW)
end)

test("ReorderPool ext: DataIndex maps a list index to its data row; headings take none", function()
  local rl = sections({ "h", "a", "b", "h", "c" })
  assertNil(rl:DataIndex(1))
  assertEqual(rl:DataIndex(2), 1)
  assertEqual(rl:DataIndex(3), 2)
  assertNil(rl:DataIndex(4))
  assertEqual(rl:DataIndex(5), 3)
  assertEqual(rl:RowFor(5).dataIndex, 3, "the row carries it too")
  assertNil(rl:DataIndex(6))
end)

test("ReorderPool ext: a drag never leaves its section, either way", function()
  local rl, log = sections({ "h", "a", "b", "h", "c", "d" })
  dragBy(rl, 2, 500)
  assertEqual(log.moved[1][2], 2, "down: stops at its section's last row (data 2), never on the heading")
  dragBy(rl, 5, -500)
  assertEqual(#log.moved, 1, "up past the heading: it stays first in its section, which is no move")
  dragBy(rl, 6, -40)
  assertEqual(log.moved[2][1], 4)
  assertEqual(log.moved[2][2], 3, "inside its own section it moves")
end)

test("ReorderPool ext: onMove reports data indices, headings left out", function()
  local rl, log = sections({ "h", "a", "b", "c" })
  dragBy(rl, 2, 64)   -- list 2 -> list 4
  assertEqual(log.moved[1][1], 1)
  assertEqual(log.moved[1][2], 3)
end)

test("ReorderPool ext: the insertion line is drawn on a row, never on a heading", function()
  local rl = sections({ "a", "h", "b" })
  dragBy(rl, 1, 300, true)
  local line = rl.line
  assertTrue(line ~= nil and line:IsShown(), "a line while dragging")
  assertTrue(line.__points[1].relativeTo == rl:RowFor(1), "clamped to the row's own place")
  rl:Cancel()
  mocks.setMouseDown("LeftButton", false)
end)

test("ReorderPool ext: boundary splits a section once more (list indexes)", function()
  local rl, log = sections({ "a", "b", "c", "d" }, { boundary = 2 })
  dragBy(rl, 1, 500)
  assertEqual(log.moved[1][2], 2)
  dragBy(rl, 4, -500)
  assertEqual(log.moved[2][2], 3)
end)

test("ReorderPool ext: a repaint with the same kinds makes no frame; a heading moving reuses each pool", function()
  local entries = { "h", "a", "b", "h", "c" }
  local rl, log = sections(entries)
  local made = 0
  local create = mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  rl:Refresh()
  entries[1], entries[2] = "a", "h"
  rl:Refresh()
  mocks.CreateFrame = create
  assertEqual(made, 0)
  assertEqual(log.made.row + log.made.head, 5)
  assertNil(rl:RowFor(2).handle, "list index 2 is a heading now")
  assertTrue(rl:RowFor(1).handle:IsShown())
end)

test("ReorderPool ext: a kind that is named by no index costs nothing; an unknown kind reaches the error handler", function()
  local errors = 0
  local handler = mocks.geterrorhandler
  mocks.geterrorhandler = function() return function() errors = errors + 1 end end
  local rl = W.ReorderPool(holder(), { count = 2, kindOf = function(i) return i == 2 and "nope" or "a" end,
    kinds = { a = { height = 20 }, unused = { height = 10 } }, bind = function() end })
  mocks.geterrorhandler = handler
  assertEqual(errors, 1)
  assertEqual(rl:Stats().laid, 2, "the row is drawn as the first kind")
  assertNil(rl:Stats().builtBy.unused)
end)

test("ReorderPool ext: the kinds are checked", function()
  local p = holder()
  assertFalse(pcall(W.ReorderPool, p, { kinds = {} }), "no kind")
  assertFalse(pcall(W.ReorderPool, p, { kinds = { a = { height = 10 } } }), "no bind")
  assertFalse(pcall(W.ReorderPool, p, { kinds = { a = { height = 10, bind = print }, b = { bind = print } } }),
    "two kinds and no kindOf")
  assertFalse(pcall(W.ReorderPool, p, { kinds = { a = { height = -1, bind = print } } }), "a negative height")
  assertFalse(pcall(W.ReorderPool, p, { height = "tall", bind = print }), "a height that is not a number")
  assertTrue(pcall(W.ReorderPool, p, { kinds = { a = { bind = function() end } } }),
    "one kind, no kindOf, no height: rowHeight")
end)

test("ReorderPool ext: a raising bind costs its own row; the rows under it still lay out", function()
  local errors = 0
  local handler = mocks.geterrorhandler
  mocks.geterrorhandler = function() return function() errors = errors + 1 end end
  local rl = W.ReorderPool(holder(), { count = 3, height = 20, gap = 0,
    bind = function(_, i) if i == 2 then error("boom") end end })
  mocks.geterrorhandler = handler
  assertEqual(errors, 1)
  assertEqual(tops(rl), "0,20,40")
end)

-- ── E2 (c): the host's own widgets ───────────────────────────────────────────────────────────

test("ReorderPool ext: Release gives every row's widgets back; the next Refresh dresses each again", function()
  local rl, log = sections({ "h", "a", "b" })
  rl:Release()
  assertEqual(log.released, 3, "release once a row")
  assertEqual(rl:Height(), 0)
  assertNil(rl:RowFor(1))
  assertFalse(rl.frames[1] ~= nil, "no row shown")
  rl:Release()
  assertEqual(log.released, 3, "a released row is not released twice")
  rl:Refresh()
  assertEqual(log.made.row, 4, "create ran again on the two rows (and they were made once: 2 + 2)")
  assertEqual(log.made.head, 2)
  assertEqual(rl:Stats().built, 3, "no frame made")
  assertTrue(rl:RowFor(2):IsShown())
end)

test("ReorderPool ext: Release works on minor 1's list too: release told, create again on Refresh", function()
  local made, released = 0, 0
  local rl = W.ReorderPool(holder(), { count = 2, bind = function() end,
    create = function() made = made + 1 end, release = function() released = released + 1 end })
  rl:Release()
  assertEqual(released, 2)
  assertEqual(rl:Height(), 0)
  rl:Refresh()
  assertEqual(made, 4, "the same two rows dressed again by create")
  assertEqual(rl:Stats().built, 2, "no frame made")
end)

test("ReorderPool ext: Park takes the list off its holder; Attach puts it on another", function()
  local rl = sections({ "a", "b" })
  local first = rl.frame:GetParent()
  dragBy(rl, 1, 10, true)
  rl:Park()
  assertFalse(rl:IsDragging(), "a drag ends")
  mocks.setMouseDown("LeftButton", false)
  assertTrue(rl.frame:GetParent() ~= first, "off the holder")
  assertNil(rl.parent)
  local second = holder()
  rl:Attach(second)
  assertTrue(rl.frame:GetParent() == second)
  assertTrue(rl.frame.__points[1].relativeTo == second)
  assertEqual(rl.frame.__points[1].point, "TOPLEFT")
  assertTrue(rl.frame:IsShown())
  assertTrue(rl:RowFor(1):IsShown(), "the rows came along")
end)

test("ReorderPool ext: Destroy releases and parks; the list is spent after it", function()
  local rl, log = sections({ "a", "b" })
  rl:Destroy()
  assertEqual(log.released, 2)
  local binds = #log.binds
  rl:Refresh()
  rl:Attach(holder())
  assertEqual(#log.binds, binds, "no bind after Destroy")
  rl:Destroy()
  assertEqual(log.released, 2, "idempotent")
end)

test("ReorderPool ext: restyle runs on every row on Restyle(), and not on a Refresh that moved nothing", function()
  local styled = 0
  local rl = sections({ "h", "a", "b" }, { restyle = function() styled = styled + 1 end })
  rl:Refresh()
  assertEqual(styled, 0, "nothing moved")
  rl:Restyle()
  assertEqual(styled, 3)
end)

test("ReorderPool ext: a Refresh after the panel's colors move restyles every row", function()
  local styled = 0
  local rl = sections({ "a", "b" }, { restyle = function() styled = styled + 1 end })
  local real, mark = W.__skinOf, W.__ownedMark
  W.__skinOf = function()
    return { Token = function(_, _, name) return name == "list.box" and { 0, 0, 0, 1 } or nil end,
      GetIgnore = function() return false end }
  end
  W.__ownedMark = function() return nil end
  rl.opts.owner = "SomeOwner"
  local ok, err = pcall(rl.Refresh, rl)
  W.__skinOf, W.__ownedMark = real, mark
  rl.opts.owner = nil
  if not ok then error(err, 0) end
  assertEqual(styled, 2, "once a row")
end)

-- ── E2 (d): the stepped first build ──────────────────────────────────────────────────────────

local function many(n)
  local e = {}
  for i = 1, n do e[i] = "row " .. i end
  return e
end

test("ReorderPool ext: firstRows builds K rows now and the rest a step a frame", function()
  drain()
  local steps = {}
  local rl, log = sections(many(20), { firstRows = 6, stepRows = 5,
    onStep = function(_, laid, count) steps[#steps + 1] = laid .. "/" .. count end })
  assertEqual(rl:Stats().laid, 6)
  assertEqual(log.made.row, 6, "only the first rows made")
  assertEqual(rl:Height(), 5 * 32 + ROW, "the list is as tall as its rows built")
  frames(1)
  assertEqual(rl:Stats().laid, 11)
  frames(5)
  assertEqual(rl:Stats().laid, 20)
  assertEqual(table.concat(steps, " "), "11/20 16/20 20/20")
  assertEqual(rl:Height(), 19 * 32 + ROW)
  assertEqual(frames(3), 0, "nothing armed once built")
  rl:Refresh()
  assertEqual(rl:Stats().laid, 20, "a later repaint binds every row at once")
end)

test("ReorderPool ext: a drag during the build lands only on rows built", function()
  drain()
  local rl, log = sections(many(20), { firstRows = 4, stepRows = 4 })
  dragBy(rl, 1, 2000)
  assertEqual(log.moved[1][2], 4)
  drain()
end)

test("ReorderPool ext: a hide stops the build; the next Refresh goes on from the rows built", function()
  drain()
  local rl = sections(many(20), { firstRows = 4, stepRows = 4 })
  frames(1)
  assertEqual(rl:Stats().laid, 8)
  rl.frame:__fire("OnHide")
  assertEqual(frames(3), 0, "the pending step is canceled")
  assertEqual(rl:Stats().laid, 8)
  rl:Refresh()
  assertEqual(rl:Stats().laid, 8, "the progress kept, not firstRows again")
  frames(5)
  assertEqual(rl:Stats().laid, 20)
end)

test("ReorderPool ext: a show takes the build up again; Cancel (the stand-down) stops it", function()
  drain()
  local rl = sections(many(12), { firstRows = 4, stepRows = 4 })
  rl:Cancel()
  assertEqual(frames(2), 0)
  rl.frame:__fire("OnShow")
  frames(3)
  assertEqual(rl:Stats().laid, 12)
end)

test("ReorderPool ext: a stand-down latch in step stops the build", function()
  drain()
  local down = false
  local rl = sections(many(12), { firstRows = 4, stepRows = 4,
    step = { lifecycle = { IsDown = function() return down end } } })
  down = true
  frames(3)
  assertEqual(rl:Stats().laid, 4, "no step while the latch is down")
end)

test("ReorderPool ext: Step(nil, true) builds every row now; step = true alone defaults firstRows", function()
  drain()
  local rl = sections(many(30), { step = true, stepRows = 3 })
  assertEqual(rl:Stats().laid, W.REORDER_POOL.FIRST_ROWS)
  assertTrue(rl:Step(nil, true))
  assertEqual(rl:Stats().laid, 30)
  drain()
end)

test("ReorderPool ext: a list shorter than firstRows is built at once and arms nothing", function()
  drain()
  local rl = sections(many(3), { firstRows = 8 })
  assertEqual(rl:Stats().laid, 3)
  assertEqual(frames(2), 0)
end)

test("ReorderPool ext: a Release after a stepped build steps the next build again (FU-LK-REV)", function()
  drain()
  local rl, log = sections(many(20), { firstRows = 6, stepRows = 5 })
  frames(5)
  assertEqual(rl:Stats().laid, 20, "the first build finished")
  rl:Release()
  local made = log.made.row
  rl:Refresh()
  assertEqual(rl:Stats().laid, 6, "the next build lays firstRows in its frame, not every row")
  assertEqual(log.made.row - made, 6, "create again for those rows only")
  frames(5)
  assertEqual(rl:Stats().laid, 20, "and steps the rest")
end)

test("ReorderPool ext: a step's budget takes off what the host's onStep cost the step before (FU-LK-REV)", function()
  drain()
  local saved = mocks.__profileMs
  local entries = many(40)
  local rl = W.ReorderPool(holder(), { stride = 32, rowHeight = ROW, count = #entries, firstRows = 2,
    create = function(row) row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
    bind = function(row, i) mocks.__profileMs = mocks.__profileMs + 1; row.label:SetText(entries[i]) end,
    onStep = function() mocks.__profileMs = mocks.__profileMs + 3 end })
  rl:Cancel()
  local function timed()
    local t0 = mocks.__profileMs
    rl:Step(5)
    return mocks.__profileMs - t0
  end
  timed()                      -- the first step cannot know the host's cost yet
  local second, third = timed(), timed()
  mocks.__profileMs = saved
  assertTrue(second <= 5, "the second step, onStep and all, fits the 5 ms budget (" .. second .. ")")
  assertTrue(third <= 5, "and so does the third (" .. third .. ")")
end)
