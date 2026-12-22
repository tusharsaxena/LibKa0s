-- tests/perf_widgets.lua -- the LibKa0s-Widgets-1.0 list scenarios of tests/perf.lua, which runs this
-- chunk with its budget table and its mocks: `dofile("tests/perf_widgets.lua")(IBB, mocks)`. Peeled out
-- of tests/perf.lua at IR-LK-161 (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, LibKa0s#161),
-- when the pooled reorder list's block took that file past `layout-§1`'s 1500-line cap; the virtual
-- list's block moved unchanged; the virtual band's block joined at IR-LK-162 (LibKa0s#162), the extended reorder list's at FU-LK-POOL. Not a suite: the runner never loads it, perf.lua does. What fails the run
-- is perf.lua's header (BUDGET).

return function(IBB, mocks)

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Widgets-1.0's virtual list (PL-LK-X6, X-6 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over VL_COUNT invented data rows in a VL_HEIGHT px viewport
-- of VL_ROW px rows (a host's bind sets one text a row, as a list's label would):
--   virtualList.open     the list built and drawn the first time (an `open`, 50 ms): `rows` is the
--                        pool built, exactly the viewport's VL_HEIGHT / VL_ROW rows and never the data's
--                        count; `binds` the rows bound, the same; `frames` CreateFrame's calls, the pool
--                        plus the list's frame, content and bar.
--   virtualList.scroll   one page down (a `repaint`): no frame made, exactly a pool's binds.
--   virtualList.resize   the viewport doubled (a `transition`): only the new rows are made.
-- Measured at PL-LK-X6 (2026-12-20, one machine; bytes the same over three runs), and for the before
-- figure a list built the way the audit found seven addons building theirs, a frame a data row bound
-- once (scratch, not kept as a scenario: it is what no host should ship):
--   a frame per data row  10,000 frames         35-62 ms   49,840,052 bytes  (the mock's frames;
--                                                                          the client's cost more)
--   virtualList.open          23 frames, 20 binds  0.26-0.27 ms  119,072 bytes
--   virtualList.scroll         0 frames, 20 binds  0.03-0.04 ms    1,056 bytes
--   virtualList.resize        20 frames, 40 binds  0.28-0.38 ms  102,208 bytes
-- The byte ceilings are the after figures plus some 10%; the row, bind and frame counts are exact.

local VL_COUNT, VL_HEIGHT, VL_ROW = 10000, 400, 20
local VL_POOL = VL_HEIGHT / VL_ROW
local VL_CEILINGS = { open = 131000, scroll = 1170, resize = 112500 }

do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local vl, parent
  local made, create = 0, mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  local function newParent()
    parent = create("Frame", nil, mocks.UIParent)
    parent:__setGeom(300, VL_HEIGHT)
    vl = nil
  end
  local function build()
    vl = W.VirtualList(parent, { rowHeight = VL_ROW, count = VL_COUNT,
      create = function(row) row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
      bind = function(row, index) row.label:SetText(index) end })
  end
  local counters = {
    rows = function() return vl and vl.built or 0 end,
    binds = function() return vl and vl.binds or 0 end,
    frames = function() return made end,
  }
  IBB:open("virtualList.open", build, { iters = 5, setup = newParent, counters = counters,
    exact = { rows = VL_POOL, binds = VL_POOL, frames = VL_POOL + 3 }, ceilings = { bytes = VL_CEILINGS.open } })
  IBB:repaint("virtualList.scroll", function() vl:SetOffset(vl:GetOffset() + VL_POOL) end, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = VL_POOL, frames = 0 }, ceilings = { bytes = VL_CEILINGS.scroll } })
  IBB:transition("virtualList.resize", function()
    parent:__setGeom(300, VL_HEIGHT * 2)
    vl:Resize()
  end, { iters = 5, setup = function() newParent(); build() end, counters = counters,
    exact = { rows = VL_POOL, binds = VL_POOL * 2, frames = VL_POOL }, ceilings = { bytes = VL_CEILINGS.resize } })
  mocks.CreateFrame = create
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Widgets-1.0's pooled reorder list (IR-LK-161, LibKa0s#161)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over RP_COUNT invented rows (the 25-row list KickCD's spell
-- page measured at about 18 ms a change offline with ReorderList, nearly all of it its own rebuild);
-- a host's create gives a row a label and a mark, its bind sets the label's text and answers the
-- ghost's text, as a list's row would:
--   reorderPool.open     the list built and bound the first time (an `open`, 50 ms): `rows` the rows
--                        built, `binds` the binds, `frames` CreateFrame's calls (the list's frame and
--                        each row's frame, handle and box).
--   reorderPool.repaint  a Refresh, the host's repaint after its data changed (a `repaint`, 16 ms):
--                        no frame made, exactly one bind a row.
--   reorderPool.move     a drag of the first row four rows down through the handle's own scripts,
--                        whose drop calls the host's onMove, which moves its data and repaints (a
--                        `repaint`): the same binds, no frame (the ghost and the line are warm).
-- Measured at IR-LK-161 (2026-12-22, one machine; bytes the same over three runs), and for the before
-- figure ReorderList the way its consumers render it, Cancel, a new controller and 25 host frames each
-- with a label, AddRow taking a handle and a box from the free lists and painting the box (scratch, not
-- kept as a scenario; it leaves out the host's own widgets, most of KickCD's 18 ms):
--   ReorderList, a render     25 host frames, 0 binds  4.6-6.2 ms    1,124,679 bytes
--   reorderPool.open          76 frames, 25 binds     13.6-17.0 ms   2,416,472 bytes
--   reorderPool.repaint        0 frames, 25 binds     0.12-0.13 ms       3,848 bytes
--   reorderPool.move           0 frames, 25 binds     0.15-0.16 ms       5,032 bytes
-- Most of the open and of the before render is the row box's four pixel-exact edges on the mock (about
-- 45 KB a new box); a repaint paints a box only when its colors moved, so it pays none of it. The
-- repaint's bytes are the host's: its bind answers a new spec table a row. The byte ceilings are the
-- after figures plus some 10%; the row, bind and frame counts are exact.

local RP_COUNT = 25
local RP_CEILINGS = { open = 2660000, repaint = 4250, move = 5550 }

do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local rl, parent, data
  local made, create = 0, mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  local function newParent()
    parent = create("Frame", nil, mocks.UIParent)
    parent:__setGeom(300, 800)
    rl, data = nil, {}
    for i = 1, RP_COUNT do data[i] = "row " .. i end
  end
  local function build()
    rl = W.ReorderPool(parent, { stride = 30, count = RP_COUNT,
      create = function(row)
        row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        row.mark = row:CreateTexture(nil, "ARTWORK")
      end,
      bind = function(row, index) row.label:SetText(data[index]); return { ghostText = data[index] } end,
      onMove = function(from, to)
        local v = table.remove(data, from)
        table.insert(data, to, v)
        rl:Refresh()
      end })
  end
  local function moveOnce()
    local h = rl:RowFor(1).handle
    mocks.setMouseDown("LeftButton", true)
    mocks.setCursor(0, 1000)
    h:GetScript("OnMouseDown")(h)
    mocks.setCursor(0, 1000 - 4 * 30)
    W.__DragGhost:GetScript("OnUpdate")(W.__DragGhost, 0.01)
    mocks.setMouseDown("LeftButton", false)
    h:GetScript("OnMouseUp")(h)
  end
  -- Warm the process-wide pieces once (the handles' attic, the ghost, a drop line), so each scenario
  -- counts the list's own frames and nothing a first drag in the session makes.
  newParent(); build(); moveOnce()
  local counters = {
    rows = function() return rl and rl.built or 0 end,
    binds = function() return rl and rl.binds or 0 end,
    frames = function() return made end,
  }
  IBB:open("reorderPool.open", build, { iters = 5, setup = newParent, counters = counters,
    exact = { rows = RP_COUNT, binds = RP_COUNT, frames = 1 + 3 * RP_COUNT }, ceilings = { bytes = RP_CEILINGS.open } })
  IBB:repaint("reorderPool.repaint", function() rl:Refresh() end, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = RP_COUNT, frames = 0 }, ceilings = { bytes = RP_CEILINGS.repaint } })
  IBB:repaint("reorderPool.move", moveOnce, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = RP_COUNT, frames = 0 }, ceilings = { bytes = RP_CEILINGS.move } })
  mocks.CreateFrame = create
end


-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Widgets-1.0's extended pooled reorder list (FU-LK-POOL, WidgetsReorderPool 2)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over RX_COUNT invented entries: a 12 px heading every
-- RX_SECTION entries (a fixed kind, no handle and no box) and rows between, every third one 44 px
-- and the rest 28 px (a host's create gives a row a label and a mark, its bind sets the label and
-- answers the ghost's text), and over RX_STEPPED invented rows built a step at a time:
--   reorderPool.mixedOpen     the mixed list built and bound the first time (an `open`): `rows` the
--                             rows built, `binds` the binds, `frames` CreateFrame's calls (the list's
--                             frame, each row's frame, and each data row's handle and box).
--   reorderPool.mixedRepaint  a Refresh (a `repaint`): no frame made, one bind an entry.
--   reorderPool.sectionMove   a drag of a section's first row down past the section's end through the
--                             handle's own scripts, clamped at the heading; its drop calls the host's
--                             onMove, which moves its data and repaints (a `repaint`).
--   reorderPool.stepFirst     a RX_STEPPED-row list with `firstRows` 8 built (a `frame`, 16 ms): the
--                             rows drawn in the frame the page opens in, and no more.
--   reorderPool.stepRest      the rest of that build, a step at a time (a `step`, 5 ms), each step as
--                             many rows as fit the budget.
-- Measured at FU-LK-POOL (2026-12-22, one machine; bytes the same over three runs):
--   reorderPool.mixedOpen     66 frames, 25 binds   10.7-12.9 ms   2,004,005 bytes
--   reorderPool.mixedRepaint   0 frames, 25 binds    3.3-3.7 ms       3,328 bytes
--   reorderPool.sectionMove    0 frames, 25 binds    2.1-2.8 ms       5,152 bytes
--   reorderPool.stepFirst     25 frames,  8 binds    4.9-5.2 ms     785,894 bytes
--   reorderPool.stepRest     120 frames, 40 binds    4 steps, the largest 4.8-5.0 ms, 3,841,472 bytes
-- The open makes no handle or box for a heading (66 frames for 25 entries, 76 for minor 1's 25
-- rows). The repaint's and the move's ms are the largest of five iterations, each the first Refresh
-- after a full collection on perf.lua's large heap; the same Refresh in a warm loop runs 0.06-0.14 ms,
-- as minor 1's does. A timed step stops before the row that would take it past the budget. The
-- byte ceilings are the after figures plus some 10%; the row, bind and frame counts are exact, and
-- the step count is a ceiling (a step's rows are timed).

local RX_COUNT, RX_SECTION, RX_STEPPED, RX_FIRST = 25, 6, 48, 8
local RX_CEILINGS = { mixedOpen = 2205000, mixedRepaint = 3700, sectionMove = 5700, stepFirst = 865000,
  stepRest = 4230000, steps = 6 }

do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local rl, parent, data
  local made, create = 0, mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  local heads = 0
  for i = 1, RX_COUNT do if (i - 1) % RX_SECTION == 0 then heads = heads + 1 end end
  local rows = RX_COUNT - heads
  -- The headings' titles made once: a bind that made a string would time the client's string table
  -- growing again after the collector shrank it (Lua 5.1 rehashes it whole), not the list.
  local titles = {}
  for i = 1, RX_COUNT do titles[i] = "section " .. i end
  local function newParent()
    parent = create("Frame", nil, mocks.UIParent)
    parent:__setGeom(300, 1200)
    rl, data = nil, {}
    for i = 1, RX_STEPPED do data[i] = "row " .. i end
  end
  local function dress(row)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.mark = row:CreateTexture(nil, "ARTWORK")
  end
  local function build()
    rl = W.ReorderPool(parent, { stride = 32, rowHeight = 28, count = RX_COUNT,
      kindOf = function(i) return (i - 1) % RX_SECTION == 0 and "head" or "row" end,
      kinds = {
        head = { fixed = true, height = 12, create = dress,
          bind = function(row, i) row.label:SetText(titles[i]) end },
        row = { height = function(i) return i % 3 == 0 and 44 or 28 end, create = dress,
          bind = function(row, i) row.label:SetText(data[i]); return { ghostText = data[i] } end },
      },
      onMove = function(from, to)
        local v = table.remove(data, from)
        table.insert(data, to, v)
        rl:Refresh()
      end })
  end
  local function moveOnce()
    local h = rl:RowFor(2).handle
    mocks.setMouseDown("LeftButton", true)
    mocks.setCursor(0, 1000)
    h:GetScript("OnMouseDown")(h)
    mocks.setCursor(0, 1000 - 400)
    W.__DragGhost:GetScript("OnUpdate")(W.__DragGhost, 0.01)
    mocks.setMouseDown("LeftButton", false)
    h:GetScript("OnMouseUp")(h)
  end
  local function buildStepped()
    rl = W.ReorderPool(parent, { stride = 32, rowHeight = 28, count = RX_STEPPED, firstRows = RX_FIRST,
      create = dress, bind = function(row, i) row.label:SetText(data[i]); return { ghostText = data[i] } end })
  end
  newParent(); build(); moveOnce()
  local counters = {
    rows = function() return rl and rl.built or 0 end,
    binds = function() return rl and rl.binds or 0 end,
    frames = function() return made end,
  }
  IBB:open("reorderPool.mixedOpen", build, { iters = 5, setup = newParent, counters = counters,
    exact = { rows = RX_COUNT, binds = RX_COUNT, frames = 1 + RX_COUNT + 2 * rows },
    ceilings = { bytes = RX_CEILINGS.mixedOpen } })
  IBB:repaint("reorderPool.mixedRepaint", function() rl:Refresh() end, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = RX_COUNT, frames = 0 }, ceilings = { bytes = RX_CEILINGS.mixedRepaint } })
  IBB:repaint("reorderPool.sectionMove", moveOnce, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = RX_COUNT, frames = 0 }, ceilings = { bytes = RX_CEILINGS.sectionMove } })
  IBB:frame("reorderPool.stepFirst", buildStepped, { iters = 5,
    setup = function() mocks.__fireTimers(); newParent() end, counters = counters,
    exact = { rows = RX_FIRST, binds = RX_FIRST, frames = 1 + 3 * RX_FIRST },
    ceilings = { bytes = RX_CEILINGS.stepFirst } })
  IBB:stepped("reorderPool.stepRest", function(budget) return rl:Step(budget) end, {
    start = function() mocks.__fireTimers(); newParent(); buildStepped(); rl.stepper:Cancel() end,
    counters = counters, exact = { rows = RX_STEPPED - RX_FIRST, binds = RX_STEPPED - RX_FIRST },
    ceilings = { bytes = RX_CEILINGS.stepRest, steps = RX_CEILINGS.steps } })
  mocks.__fireTimers()
  mocks.CreateFrame = create
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Widgets-1.0's virtual band (IR-LK-162, LibKa0s#162)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over VB_COUNT invented entries in a VB_HEIGHT px viewport of
-- the host's own scroll frame: a header (VB_HEAD px) every tenth entry, rows (VB_ROW px) between, and
-- one open detail card (measured: its bind answers VB_CARD px) under the first row, Drop Watcher's
-- table at a long feed; a host's binds set one text an entry:
--   virtualBand.open     the band built and SetItems' first pass (an `open`, 50 ms): every entry laid
--                        out, `rows` the frames made (the band's, the card's), `binds` the entries
--                        painted, `frames` CreateFrame's calls, the same; `measures` the card, once.
--   virtualBand.scroll   a scroll of twenty ten-entry periods from the middle of the list (a
--                        `repaint`, 16 ms): the hooked OnVerticalScroll draws the new band from the
--                        pools, no frame made, no layout.
--   virtualBand.refresh  Refresh(), the host's repaint after its data changed (a `repaint`): the
--                        whole layout again and the band painted, the card measured afresh, no frame.
-- Measured at IR-LK-162 (2026-12-22, one machine; bytes the same over three runs), and for the before
-- figure the same entries painted whole, a frame an entry, as Drop Watcher's tables drew before its
-- WindowSpan (scratch, not kept as a scenario: it is what no host should ship):
--   every entry painted      5,001 frames, 5,023 binds  35.3-38.6 ms  26,082,488 bytes
--   virtualBand.open            22 frames,    22 binds   4.5-5.8 ms     513,328 bytes
--   virtualBand.scroll           0 frames,    36 binds   0.8-1.2 ms      11,264 bytes
--   virtualBand.refresh          0 frames,    22 binds   2.9-3.4 ms       6,552 bytes
-- At IR-LK-REV (2026-12-22) a draw empties its frame map in place rather than making a new one, and a
-- measured entry outside the band goes back to its pool once read: open 513,264 bytes, scroll 8,640
-- (0.2-0.8 ms), refresh 5,976, the counts unchanged; the scroll and refresh ceilings re-set to those
-- figures plus some 10%, so a draw that allocates a table again fails the run.
-- At FU-LK-VB (2026-12-22, WidgetsVirtualBand 2) every public layout or draw runs as a guarded pass
-- (one pcall, no table unless something waited): refresh 5,976 bytes, unchanged; open 513,960 and
-- scroll 9,280, each 640-700 bytes over IR-LK-REV, a one-time growth of the harness coroutine's
-- call-info array under the deeper call (the same with the pcall removed); counts unchanged, ceilings
-- kept.
-- The open and the refresh lay all 5,001 entries out (arithmetic, about 0.5 microseconds an entry on
-- the mock); the scroll lays nothing out and finds the band's first entry by a binary search. The byte
-- ceilings are the after figures plus some 10%; the row, bind, measure and frame counts are exact.

local VB_COUNT, VB_HEIGHT, VB_HEAD, VB_ROW, VB_CARD = 5000, 400, 24, 18, 140
local VB_PERIOD = VB_HEAD + 9 * VB_ROW   -- one header and its nine rows, px
local VB_CEILINGS = { open = 565000, scroll = 9500, refresh = 6600 }

do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local vb, scroll, items
  local made, create = 0, mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  local function newScroll()
    scroll = create("ScrollFrame", nil, mocks.UIParent)
    scroll:__setGeom(300, VB_HEIGHT)
    local child = create("Frame", nil, scroll)
    local offset = 0
    rawset(scroll, "GetScrollChild", function() return child end)
    rawset(scroll, "GetVerticalScroll", function() return offset end)
    rawset(scroll, "SetVerticalScroll", function(self, v) offset = v; self:__fire("OnVerticalScroll", v) end)
    vb = nil
    items = {}
    for i = 1, VB_COUNT do items[i] = { kind = (i % 10 == 1) and "header" or "row", id = i } end
    table.insert(items, 3, { kind = "card", id = "card" })
  end
  local text = function(f) f.label = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end
  local function build()
    vb = W.VirtualBand(scroll, { kinds = {
      header = { height = VB_HEAD, create = text, bind = function(f, item) f.label:SetText(item.id) end },
      row = { height = VB_ROW, create = text, bind = function(f, item) f.label:SetText(item.id) end },
      card = { measured = true, create = text, bind = function(f) f.label:SetText("card"); return VB_CARD end },
    } })
    vb:SetItems(items)
  end
  local counters = {
    rows = function() return vb and vb.built or 0 end,
    binds = function() return vb and vb.binds or 0 end,
    measures = function() return vb and vb.measures or 0 end,
    frames = function() return made end,
  }
  local MID = VB_PERIOD * 200
  IBB:open("virtualBand.open", build, { iters = 5, setup = newScroll, counters = counters,
    exact = { rows = 22, binds = 22, measures = 1, frames = 22 }, ceilings = { bytes = VB_CEILINGS.open } })
  IBB:repaint("virtualBand.scroll", function() scroll:SetVerticalScroll(MID + VB_PERIOD * 20) end, { iters = 5,
    setup = function() newScroll(); build(); scroll:SetVerticalScroll(MID) end, counters = counters,
    exact = { rows = 0, binds = 36, measures = 0, frames = 0 }, ceilings = { bytes = VB_CEILINGS.scroll } })
  IBB:repaint("virtualBand.refresh", function() vb:Refresh() end, { iters = 5,
    setup = function() newScroll(); build() end, counters = counters,
    exact = { rows = 0, binds = 22, measures = 1, frames = 0 }, ceilings = { bytes = VB_CEILINGS.refresh } })
  mocks.CreateFrame = create
end

end
