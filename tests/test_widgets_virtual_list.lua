-- tests/test_widgets_virtual_list.lua — LibKa0s-Widgets-1.0: the virtual list (WidgetsVirtualList
-- minor 1, PL-LK-X6 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/, X-6 of its
-- 01_AUDIT.md).
--
-- A list of any length draws through a fixed pool of row frames sized to its viewport, each row bound
-- to the data row it shows whenever the list scrolls. Pinned here: the pool stays the viewport's size
-- for 10,000 rows and after the count moves; a scroll (offset, wheel, the bar, ScrollTo) binds the
-- right indices and clamps at both ends; a taller viewport grows the pool and a shorter one hides the
-- spare rows without dropping them; a list shorter than its viewport hides the rows it has no data
-- for; the same offset binds nothing, Refresh binds again; a count read from a function; the gap; an
-- owned list's bar painted through the owner's ScrollBar.
--
-- The plain cases run under tests/fixture_geom.lua's frames (real heights and points); the skin case
-- on the kit's paint recorder (tests/fixture_skin_paint.lua), as tests/test_widgets_loading.lua's.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local F = dofile("tests/fixture_skin_paint.lua")
local test = Geom.test

local OWNER = "LootHistory"

--- A parent `h` px tall and a list over it of `count` rows `rowH` px tall, recording every bind.
local function build(h, count, rowH, extra)
  local parent = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  parent:SetSize(300, h)
  local binds, made = {}, 0
  local opts = {
    rowHeight = rowH or 20, count = count,
    create = function(row) made = made + 1; row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
    bind = function(row, index) binds[#binds + 1] = index; row.label:SetText("row " .. index) end,
  }
  for k, v in pairs(extra or {}) do opts[k] = v end
  local vl = W.VirtualList(parent, opts)
  return vl, parent, binds, function() return made end
end

--- The indexes the shown rows hold, top to bottom.
local function shown(vl)
  local out = {}
  for _, row in ipairs(vl.rows) do if row:IsShown() then out[#out + 1] = row.index end end
  return table.concat(out, ",")
end

local function range(a, b)
  local out = {}
  for i = a, b do out[#out + 1] = i end
  return table.concat(out, ",")
end

test("VirtualList: WidgetsVirtualList is at minor 1, paired on the shell", function()
  assertEqual(W.MODULES.WidgetsVirtualList, 1)
  assertEqual(W.__vlistMinor, 1)
  assertEqual(W.__vlistShellMinor, W.MINOR)
  assertEqual(W.VIRTUAL_LIST.WHEEL_ROWS, 3)
end)

test("VirtualList: 10,000 rows build a pool the viewport's size, bound to rows 1 to 10", function()
  local vl, _, binds, made = build(200, 10000)
  assertEqual(#vl.rows, 10, "200 px of 20 px rows: ten frames, not ten thousand")
  assertEqual(made(), 10, "create ran once a pooled row")
  assertEqual(shown(vl), range(1, 10))
  assertEqual(table.concat(binds, ","), range(1, 10), "only the visible rows are bound")
  assertEqual(vl.rows[3].label:GetText(), "row 3")
  local st = vl:Stats()
  assertEqual(st.built, 10); assertEqual(st.binds, 10); assertEqual(st.count, 10000)
  assertEqual(st.offset, 0); assertEqual(st.maxOffset, 9990)
  vl:SetCount(20000)
  assertEqual(#vl.rows, 10, "a longer list keeps the pool")
  assertEqual(made(), 10)
end)

test("VirtualList: rows sit one pitch apart under the top of the list", function()
  local vl = build(200, 50, 20, { gap = 2 })
  local _, rel, _, _, y1 = vl.rows[1]:GetPoint(1)
  local _, _, _, _, y3 = vl.rows[3]:GetPoint(1)
  assertEqual(rel, vl.content)
  assertEqual(y1, 0); assertEqual(y3, -44, "two pitches of 22")
  -- 200 px at a 22 px pitch: nine whole rows and a part of a tenth, which shows clipped.
  assertEqual(#vl.rows, 10)
  assertEqual(vl:Stats().maxOffset, 50 - 9, "the last row scrolls fully into view")
end)

test("VirtualList: a scroll binds the rows it brings into view, and clamps at both ends", function()
  local vl, _, binds = build(200, 1000)
  for i = #binds, 1, -1 do binds[i] = nil end
  vl:SetOffset(500)
  assertEqual(vl:GetOffset(), 500)
  assertEqual(shown(vl), range(501, 510))
  assertEqual(table.concat(binds, ","), range(501, 510))
  assertEqual(vl:RowFor(505), vl.rows[5]); assertEqual(vl:RowFor(499), nil)
  local first, last = vl:Visible()
  assertEqual(first, 501); assertEqual(last, 510)
  vl:SetOffset(5000)
  assertEqual(vl:GetOffset(), 990, "clamped at the last page")
  assertEqual(shown(vl), range(991, 1000))
  vl:SetOffset(-4)
  assertEqual(vl:GetOffset(), 0)
  assertEqual(shown(vl), range(1, 10))
end)

test("VirtualList: the wheel moves WHEEL_ROWS rows a notch, the bar sets the offset", function()
  local vl = build(200, 1000)
  vl.frame:__fire("OnMouseWheel", -1)
  assertEqual(vl:GetOffset(), 3, "down a notch")
  vl.frame:__fire("OnMouseWheel", 1)
  vl.frame:__fire("OnMouseWheel", 1)
  assertEqual(vl:GetOffset(), 0, "up past the top stops at the top")
  vl.bar:__fire("OnValueChanged", 41.6)
  assertEqual(vl:GetOffset(), 42, "the bar's value, to the nearest row")
  assertEqual(shown(vl), range(43, 52))
  vl.bar:__fire("OnMouseWheel", -2)
  assertEqual(vl:GetOffset(), 48, "the bar scrolls on the wheel too")
  local vl2 = build(200, 1000, 20, { wheel = 1 })
  vl2.frame:__fire("OnMouseWheel", -1)
  assertEqual(vl2:GetOffset(), 1, "opts.wheel")
end)

test("VirtualList: ScrollTo brings a row into view with the least move", function()
  local vl = build(200, 1000)
  vl:ScrollTo(5)
  assertEqual(vl:GetOffset(), 0, "already in view: no move")
  vl:ScrollTo(25)
  assertEqual(vl:GetOffset(), 15, "below: it becomes the last row")
  vl:ScrollTo(3)
  assertEqual(vl:GetOffset(), 2, "above: it becomes the first row")
  vl:ScrollTo(5000)
  assertEqual(vl:GetOffset(), 990)
end)

test("VirtualList: a taller viewport grows the pool, a shorter one hides the spare rows", function()
  local vl, parent, binds, made = build(200, 1000)
  vl:SetOffset(100)
  parent:SetHeight(400)
  vl.frame:__fire("OnSizeChanged", 300, 400)
  assertEqual(#vl.rows, 20, "grown to 400 px")
  assertEqual(made(), 20, "only the ten new rows were made")
  assertEqual(shown(vl), range(101, 120))
  local before = #binds
  parent:SetHeight(100)
  vl:Resize()
  assertEqual(#vl.rows, 20, "the pool never shrinks")
  assertEqual(shown(vl), range(101, 105), "five rows show, fifteen wait hidden")
  assertEqual(#binds - before, 5)
  assertFalse(vl.rows[6]:IsShown())
end)

test("VirtualList: a list shorter than its viewport hides the rows it has no data for", function()
  local vl = build(200, 4)
  assertEqual(#vl.rows, 10)
  assertEqual(shown(vl), "1,2,3,4")
  assertEqual(vl.rows[5].index, nil)
  assertEqual(vl:Stats().maxOffset, 0)
  vl:SetOffset(3)
  assertEqual(vl:GetOffset(), 0, "nothing to scroll")
  vl:SetCount(0)
  assertEqual(shown(vl), "")
  local first = vl:Visible()
  assertEqual(first, nil, "no visible rows")
  vl:SetCount(12)
  assertEqual(shown(vl), range(1, 10))
end)

test("VirtualList: the same offset binds nothing, Refresh binds the visible rows again", function()
  local vl, _, binds = build(200, 1000)
  vl:SetOffset(10)
  local n = #binds
  vl:SetOffset(10)
  assertEqual(#binds, n, "no move, no bind")
  vl:Refresh()
  assertEqual(#binds, n + 10)
end)

test("VirtualList: a shrinking count keeps the offset on the list", function()
  local vl = build(200, 1000)
  vl:SetOffset(800)
  vl:SetCount(50)
  assertEqual(vl:GetOffset(), 40)
  assertEqual(shown(vl), range(41, 50))
end)

test("VirtualList: a count function is read again on every Refresh", function()
  local n = 3
  local vl = build(200, function() return n end)
  assertEqual(shown(vl), "1,2,3")
  n = 7
  vl:Refresh()
  assertEqual(shown(vl), range(1, 7))
  assertEqual(vl:Stats().count, 7)
end)

test("VirtualList: the bar reads the range and the offset, and is idle with nothing to scroll", function()
  local vl = build(200, 1000)
  local values = {}
  vl.bar.SetValue = function(self, v) values[#values + 1] = v; return self end
  vl.bar.SetMinMaxValues = function(self, lo, hi) self.__mm = { lo, hi }; return self end
  vl:SetOffset(30)
  assertEqual(values[#values], 30, "the bar follows the list")
  vl:SetCount(500)
  assertEqual(vl.bar.__mm[1], 0); assertEqual(vl.bar.__mm[2], 490)
  vl.bar.SetEnabled = function(self, v) self.__on = v; return self end
  vl:SetCount(400)
  assertTrue(vl.bar.__on == true, "a list to scroll: the bar takes the mouse")
  vl:SetCount(5)
  assertEqual(vl.bar.__mm[2], 0)
  assertTrue(vl.bar.__on == false, "nothing to scroll: the bar is disabled, still shown")
end)

test("VirtualList: bar = false leaves the rows the whole width and builds no bar", function()
  local vl = build(200, 100, 20, { bar = false })
  assertEqual(vl.bar, nil)
  local _, _, _, x = vl.content:GetPoint(2)
  assertEqual(x, 0)
end)

test("VirtualList: rowHeight and bind are required", function()
  local parent = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  assertFalse(pcall(W.VirtualList, parent, { bind = function() end }))
  assertFalse(pcall(W.VirtualList, parent, { rowHeight = 20 }))
end)

T.test("VirtualList: an owned list's bar is painted through the owner's ScrollBar", function()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsVirtualList" }) do files[#files + 1] = f end
  local m, Skin = F.env({ files = files })
  local Wm = m.LibStub("LibKa0s-Widgets-1.0")
  F.owner(Skin, OWNER, "azeroth")
  local vl = Wm.VirtualList(m.UIParent, { owner = OWNER, rowHeight = 20, count = 10, bind = function() end })
  local rec = Skin.painted[vl.bar]
  assertTrue(rec ~= nil, "the bar is recorded for its owner")
  assertEqual(rec.owner, OWNER)
end)

test("VirtualList: a raising bind costs its row alone, reaches the error handler, and the bar still syncs", function()
  local errors, saved = {}, mocks.geterrorhandler
  mocks.geterrorhandler = function() return function(e) errors[#errors + 1] = tostring(e) end end
  local ok, err = pcall(function()
    -- red under minor 1 as built: the raise left draw at row 3, so rows 4 to 10 kept no binding,
    -- the bar was never synced, and the error escaped VirtualList itself
    local vl = build(200, 50, 20, { bind = function(row, index)
      if index == 3 then error("host bind boom") end
      row.label:SetText("row " .. index)
    end })
    assertEqual(#errors, 1, "one report")
    assertTrue(errors[1]:find("host bind boom", 1, true) ~= nil)
    assertEqual(shown(vl), range(1, 10), "every slot still holds its row")
    assertEqual(vl.rows[4].label:GetText(), "row 4", "the rows after it are bound")
    local mm
    vl.bar.SetMinMaxValues = function(self, lo, hi) mm = { lo, hi }; return self end
    vl:Refresh()
    assertEqual(mm and mm[2], 40, "the bar synced after the draw")
    assertEqual(#errors, 2, "the raising row reports again on the next draw")
  end)
  mocks.geterrorhandler = saved
  if not ok then error(err, 0) end
end)
