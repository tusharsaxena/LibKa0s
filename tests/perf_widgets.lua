-- tests/perf_widgets.lua -- the LibKa0s-Widgets-1.0 list scenarios of tests/perf.lua, which runs this
-- chunk with its budget table and its mocks: `dofile("tests/perf_widgets.lua")(IBB, mocks)`. Peeled out
-- of tests/perf.lua at IR-LK-161 (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, LibKa0s#161),
-- when the pooled reorder list's block took that file past `layout-§1`'s 1500-line cap; the virtual
-- list's block moved unchanged. Not a suite: the runner never loads it, perf.lua does. What fails the run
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

end
