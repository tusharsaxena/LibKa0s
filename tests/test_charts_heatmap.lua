-- tests/test_charts_heatmap.lua — LibKa0s-Charts-1.0's heatmap (ChartsHeatmap.lua, LibKa0s#169): the
-- pure helpers, the grid as it is drawn, its hovers, its legend and its repaint.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_charts.lua")

local Charts = T.charts

local GREEN, YELLOW, RED = { 0, 1, 0 }, { 1, 1, 0 }, { 1, 0, 0 }
local DAYS = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" }

local function rgb(c) return c and ("%.3f,%.3f,%.3f"):format(c[1], c[2], c[3]) or nil end

--- A week of 24 hours whose one busy cell is row 2, column 3 (10) and whose quiet one is row 1,
--- column 1 (1). `over` replaces fields.
local function grid(over)
  local g = {
    rows = DAYS, cols = 24, max = 10,
    count = function(r, c)
      if r == 2 and c == 3 then return 10 end
      return r == 1 and c == 1 and 1 or 0
    end,
    ramp = function() return { GREEN, YELLOW, RED } end,
  }
  for k, v in pairs(over or {}) do g[k] = v end
  return g
end

--- A context over a recorder, with the last fill of every bar kept by its texture.
local function bench(host)
  local m, C = F.env()
  local fills = {}
  host = host or {}
  host.barFill = function(tex, c, a) fills[tex] = { c[1], c[2], c[3], a or c[4] } end
  local ctx = C:New(F.content(m), host)
  return { m = m, C = C, ctx = ctx, fills = fills, header = ctx:sectionHeader(nil, "When") }
end

local function draw(b, g, y, w, pad)
  return b.ctx:renderHeatmap("heat", b.header, g, y or 0, w or 558, pad or 10)
end

local function shown(b, name)
  local n = 0
  for _, f in ipairs(b.ctx:Pool(name).active) do if f:IsShown() then n = n + 1 end end
  return n
end

-- ── the pure helpers ─────────────────────────────────────────────────────────────────────────

test("charts heatmap: the file is paired on the shell and publishes its constants", function()
  assertEqual(Charts.MODULES.ChartsHeatmap, 1)
  assertEqual(Charts.__heatmapMinor, 1)
  assertEqual(Charts.__heatmapShellMinor, Charts.MINOR)
  local K = Charts.K
  assertEqual(table.concat({ K.HEAT_STEPS, K.HEAT_CELL_H, K.HEAT_CELL_GAP, K.HEAT_LABEL_W, K.HEAT_AXIS_H,
    K.HEAT_ALPHA, K.HEAT_LEGEND_CELL, K.HEAT_LEGEND_H, K.HEAT_LEGEND_LABEL }, " "), "9 15 2 34 14 0.95 14 10 60")
end)

test("charts heatmap: HeatShade puts any count above zero at step 1 or more, the largest at the top", function()
  assertEqual(Charts.HeatShade(0, 10), 0)
  assertEqual(Charts.HeatShade(1, 1000), 1)
  assertEqual(Charts.HeatShade(10, 10), 9)
  assertEqual(Charts.HeatShade(5, 10), 5)
  assertEqual(Charts.HeatShade(nil, 10), 0)
  assertEqual(Charts.HeatShade(5, 0), 0)
  assertEqual(Charts.HeatShade(5, 10, 3), 2, "over another number of steps")
end)

test("charts heatmap: HeatColor runs the ramp from its low color to its high one", function()
  local ramp = { GREEN, YELLOW, RED }
  assertEqual(rgb(Charts.HeatColor(1, ramp)), rgb(GREEN))
  assertEqual(rgb(Charts.HeatColor(5, ramp)), rgb(YELLOW))
  assertEqual(rgb(Charts.HeatColor(9, ramp)), rgb(RED))
  assertEqual(rgb(Charts.HeatColor(3, ramp)), "0.500,1.000,0.000", "halfway to the middle")
  assertNil(Charts.HeatColor(0, ramp), "an empty cell has no color")
end)

test("charts heatmap: HeatCellWidth shares the width under the row labels' column, never under 3", function()
  assertEqual(Charts.HeatCellWidth(538, 24), 19)
  assertEqual(Charts.HeatCellWidth(40, 24), 3)
end)

-- ── the grid ─────────────────────────────────────────────────────────────────────────────────

test("charts heatmap: seven rows by 24 columns, evenly pitched, and the cursor under the axis", function()
  local b = bench()
  local y, cells = draw(b, grid(), -20)
  assertEqual(#cells, 168)
  local x1, y1 = F.xy(cells[1])
  local x2, y2 = F.xy(cells[2])
  local x25, y25 = F.xy(cells[25])
  assertEqual(x1, 10 + 34, "after the row labels' column")
  assertEqual(y1, -20 - Charts.K.HEADER_H, "under the heading")
  assertEqual(x2 - x1, 19 + 2, "a cell and its gap")
  assertEqual(y2, y1)
  assertEqual(x25, x1)
  assertEqual(y1 - y25, 17, "rows 17 apart")
  assertEqual(cells[1].__w, 19)
  assertEqual(cells[1].__h, 15)
  assertEqual(y, y1 - 7 * 17 - 14 - Charts.K.SECTION_GAP, "the axis line, less its labels and the gap")
end)

test("charts heatmap: an empty cell keeps the track, the largest takes the ramp's high color", function()
  local b = bench()
  local _, cells = draw(b, grid())
  local track, high, low = b.fills[cells[2].fill], b.fills[cells[24 + 3].fill], b.fills[cells[1].fill]
  assertEqual(rgb(track), rgb(b.ctx.colors.track))
  assertEqual(track[4], b.ctx.colors.track[4], "at the track's own alpha")
  assertEqual(rgb(high), rgb(RED))
  assertEqual(high[4], 0.95)
  assertEqual(rgb(low), rgb(GREEN), "the quietest hour is still a color")
end)

test("charts heatmap: no rows or no columns hides the heading and leaves the cursor", function()
  for _, over in ipairs({ { rows = {} }, { cols = 0 } }) do
    local b = bench()
    b.header:Show()
    local y, cells = draw(b, grid(over), -33)
    assertEqual(y, -33)
    assertEqual(#cells, 0)
    assertEqual(b.header:IsShown(), false)
  end
end)

test("charts heatmap: a largest count of 0 still draws the grid, every cell in the track color", function()
  local b = bench()
  local _, cells = draw(b, grid({ max = 0, count = function() return 0 end }))
  assertEqual(#cells, 168)
  for i, cell in ipairs(cells) do
    if rgb(b.fills[cell.fill]) ~= rgb(b.ctx.colors.track) then error("cell " .. i .. " is not the track color") end
  end
end)

test("charts heatmap: with no ramp the colors run through the palette, green to yellow to red", function()
  local b = bench()
  local g = grid()
  g.ramp = nil
  local _, cells = draw(b, g)
  assertEqual(rgb(b.fills[cells[24 + 3].fill]), rgb(b.ctx:paletteColor(1)), "the busiest")
  assertEqual(rgb(b.fills[cells[1].fill]), rgb(b.ctx:paletteColor(4)), "the quietest")
end)

test("charts heatmap: a reskin repaints the cells with the new ramp, with no new render", function()
  local b = bench()
  local high = RED
  local _, cells = draw(b, grid({ ramp = function() return { GREEN, YELLOW, high } end }))
  local n = #b.m.__frames
  high = { 0, 0, 1 }
  b.ctx:Reskin()
  assertEqual(rgb(b.fills[cells[24 + 3].fill]), "0.000,0.000,1.000")
  assertEqual(rgb(b.fills[cells[2].fill]), rgb(b.ctx.colors.track), "an empty cell stays the track")
  assertEqual(#b.m.__frames, n, "no frame built")

  -- and a map on the default ramp follows the host's palette
  local palette = { RED, GREEN, YELLOW, GREEN }
  local d = bench({ palette = function() return palette end })
  local g = grid()
  g.ramp = nil
  local _, dcells = draw(d, g)
  palette = { { 0, 0, 1 }, GREEN, YELLOW, GREEN }
  d.ctx:Reskin()
  assertEqual(rgb(d.fills[dcells[24 + 3].fill]), "0.000,0.000,1.000")
end)

test("charts heatmap: a smaller second render leaves no cell of the first shown, and builds none", function()
  local b = bench()
  draw(b, grid())
  local n = #b.m.__frames
  b.ctx:ReleaseAll()
  local _, cells = draw(b, grid({ cols = 12 }))
  assertEqual(#cells, 84)
  assertEqual(shown(b, "heat"), 84)
  assertEqual(#b.m.__frames, n, "every cell came from the pool")
end)

test("charts heatmap: the caller's grid is only read", function()
  local b = bench()
  local g = grid()
  local before = {}
  for k, v in pairs(g) do before[k] = v end
  draw(b, g)
  assertNil(g.shades)
  for k, v in pairs(g) do assertEqual(v, before[k], "field " .. tostring(k)) end
end)

test("charts heatmap: it forgets the last bar section's columns, drawn or not", function()
  local b = bench()
  b.ctx.__labelW, b.ctx.__valueW = 40, 30
  draw(b, grid({ rows = {} }))
  assertNil(b.ctx.__labelW)
  b.ctx.__labelW, b.ctx.__valueW = 40, 30
  draw(b, grid())
  assertNil(b.ctx.__valueW)
end)

-- ── the words ────────────────────────────────────────────────────────────────────────────────

test("charts heatmap: a cell asks info once, with its row, column and count, and shows the answer", function()
  local b = bench()
  local calls = {}
  local _, cells = draw(b, grid({ info = function(r, c, n)
    calls[#calls + 1] = r .. ":" .. c .. ":" .. n
    return { "Tue 02:00", n .. " drops" }
  end }))
  local cell = cells[24 + 3]
  cell:GetScript("OnEnter")(cell)
  local tip = b.m.GameTooltip
  assertEqual(tip.__set.SetText and tip.__set.SetText[1] or tip.__text, "Tue 02:00")
  assertEqual(tip.__lines[1], "10 drops")
  local mine = 0
  for _, k in ipairs(calls) do if k == "2:3:10" then mine = mine + 1 end end
  assertEqual(mine, 1)
  assertEqual(#calls, 168)
end)

test("charts heatmap: with no info a cell's hover is its count", function()
  local b = bench()
  local _, cells = draw(b, grid())
  assertEqual(cells[24 + 3]._tip, "10")
end)

test("charts heatmap: a row label and a column label carry their own hover, read when pointed at", function()
  local b = bench()
  local asked = {}
  draw(b, grid({
    colLabel = function(c) return (c - 1) % 6 == 0 and ("%02d"):format(c - 1) or nil end,
    rowTip = function(r) asked[#asked + 1] = "r" .. r; return "Monday" end,
    colTip = function(c) asked[#asked + 1] = "c" .. c; return "Six o'clock" end,
  }))
  assertEqual(#asked, 0, "nothing asked while drawing")
  local labels = b.ctx:Pool("heatLabels").active
  assertEqual(#labels, 7 + 4, "seven days and four hours")
  local byText = {}
  for _, f in ipairs(labels) do byText[f.text:GetText()] = f end
  byText.Mon:GetScript("OnEnter")(byText.Mon)
  local tip = b.m.GameTooltip
  assertEqual(tip.__text, "Monday")
  byText["06"]:GetScript("OnEnter")(byText["06"])
  assertEqual(tip.__text, "Six o'clock")
  assertEqual(table.concat(asked, " "), "r1 c7")
end)

test("charts heatmap: row labels take rowColor, and the muted color without it", function()
  local painted = {}
  local b = bench({ paint = function(fs, c) painted[fs] = c end })
  draw(b, grid({ rowColor = function() return { 0.1, 0.2, 0.3 } end, colLabel = function(c) return c == 1 and "00" or nil end }))
  for _, f in ipairs(b.ctx:Pool("heatLabels").active) do
    local want = f.text:GetText() == "00" and b.ctx.colors.muted or { 0.1, 0.2, 0.3 }
    assertEqual(rgb(painted[f.text]), rgb(want), f.text:GetText())
  end
end)

test("charts heatmap: the legend stands at the right end of the heading's line, and only when asked for", function()
  local b = bench()
  draw(b, grid())
  assertEqual(#b.ctx:Pool("heatLegend").active, 0, "no legend asked for")
  b.ctx:ReleaseAll()
  draw(b, grid({ legend = { few = "Fewer", many = "More", tip = "Drops in an hour" } }), -5)
  local steps = b.ctx:Pool("heatLegend").active
  assertEqual(#steps, 9)
  assertEqual(rgb(b.fills[steps[1].fill]), rgb(GREEN))
  assertEqual(rgb(b.fills[steps[9].fill]), rgb(RED))
  local x, y = F.xy(steps[1])
  assertEqual(x, 558 - 10 - 60 - 9 * 14)
  assertEqual(y, -5 - 2)
  assertEqual(steps[1]._tip, "Drops in an hour")
  local words = {}
  for _, f in ipairs(b.ctx:Pool("heatLabels").active) do words[f.text:GetText()] = true end
  assertTrue(words.Fewer and words.More, "the words for few and many")
end)
