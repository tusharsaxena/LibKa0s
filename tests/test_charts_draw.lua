-- tests/test_charts_draw.lua — LibKa0s-Charts-1.0: what each renderer draws, and that a second pass
-- builds no frame.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue,
  T.assertFalse, T.assertNil
local F = dofile("tests/fixture_charts.lua")

local RED, BLUE = { 1, 0, 0 }, { 0, 0, 1 }

-- The column a widest string of `n` glyphs takes: the fixture measures 6 a glyph.
local function col(K, n) return n * 6 + K.COLUMN_SLACK end

-- The track a section 500 wide with a pad of 8 has left beside its two columns.
local function trackOf(K, labelW, valueW) return 500 - 16 - labelW - valueW - 2 * K.TRACK_GAP end

local function bench(host)
  local m, C = F.env()
  local content = F.content(m)
  local ctx = C:New(content, host or {})
  return ctx, m, C, ctx:sectionHeader(nil, "Heading")
end

test("draw: a bar section scales to its longest row, leaves the rows alone, and moves the cursor", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local rows = { { label = "One", frac = 0.5, color = RED, value = "10" },
                 { label = "Two", frac = 0.25, color = BLUE, value = "5" } }
  local pool = ctx:Pool("bars")
  local y = ctx:renderBarSection(pool, header, rows, -10, 500, 8)
  assertEqual(y, -10 - K.HEADER_H - 2 * (K.BAR_H + K.BAR_GAP) - K.SECTION_GAP)
  assertEqual(rows[1].frac, 0.5, "the caller's table is not written")
  local a, b = pool.active[1], pool.active[2]
  local trackW = trackOf(K, col(K, 3), col(K, 2))
  assertEqual(a.fill.__w, trackW, "the longest fills the track")
  assertEqual(b.fill.__w, trackW / 2)
  assertEqual(a.label.__text, "One")
  assertEqual(a.value.__text, "10")
  assertEqual(a.label.__color[1], 1, "a label takes its bar's color")
  assertEqual(a._tip, "One:  10", "the hover states the value")
end)

test("draw: an empty section hides its heading and leaves the cursor", function()
  local ctx, _, _, header = bench()
  assertEqual(ctx:renderBarSection(ctx:Pool("b"), header, {}, -10, 500, 8), -10)
  assertFalse(header:IsShown())
  assertEqual(ctx:renderStackedBarSection(ctx:Pool("s"), header, {}, -11, 500, 8), -11)
  assertEqual(ctx:renderRangeSection(ctx:Pool("r"), header, {}, -12, 500, 8), -12)
  assertEqual(ctx:renderLegend(ctx:Pool("l"), {}, -13, 500, 8), -13)
end)

test("draw: all-zero rows draw a one-pixel fill, and a row with no color takes the bar color", function()
  local ctx, _, _, header = bench()
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "None", value = "0" } }, 0, 500, 8)
  assertEqual(pool.active[1].fill.__w, 1)
  assertEqual(pool.active[1].fill.__color[1], ctx.colors.bar[1])
end)

test("draw: a sublabel grows every row and hides again on a row without one", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local pool = ctx:Pool("bars")
  local rows = { { label = "A", sublabel = "under", frac = 1, color = RED, value = "1" },
                 { label = "B", frac = 1, color = RED, value = "1" } }
  ctx:renderBarSection(pool, header, rows, 0, 500, 8)
  assertEqual(pool.active[1].__h, K.BAR_H2)
  assertEqual(pool.active[2].__h, K.BAR_H2, "the section's rows stay even")
  assertEqual(pool.active[1].sub.__text, "under")
  assertFalse(pool.active[2].sub:IsShown())
  ctx:ReleaseAll()
  ctx:renderBarSection(pool, header, { { label = "C", frac = 1, color = RED, value = "1" } }, 0, 500, 8)
  assertEqual(pool.active[1].__h, K.BAR_H, "a reused row shrinks back")
  assertFalse(pool.active[1].sub:IsShown())
end)

test("draw: a second pass reuses every frame", function()
  local ctx, m, _, header = bench()
  local pool, legend = ctx:Pool("bars"), ctx:Pool("legend")
  local rows = { { label = "A", frac = 1, color = RED, value = "1" } }
  ctx:renderBarSection(pool, header, rows, 0, 500, 8, legend)
  local made = #m.__frames
  ctx:ReleaseAll()
  ctx:renderBarSection(pool, header, rows, 0, 500, 8, legend)
  assertEqual(#m.__frames, made)
end)

test("draw: stacked bars lay their segments end to end and hide the unused ones", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local pool = ctx:Pool("stack")
  local rows = { { label = "S", value = "9", segments = {
    { frac = 0.5, color = RED, tip = "red" }, { frac = 0.25, color = BLUE, tip = "blue" }, { frac = 0 } } } }
  ctx:renderStackedBarSection(pool, header, rows, 0, 500, 8)
  local bar = pool.active[1]
  local trackW = trackOf(K, col(K, 1), col(K, 1))
  assertEqual(bar.segs[1].__w, trackW / 2)
  assertEqual(F.xy(bar.segs[2]), trackW / 2, "the second starts where the first ends")
  assertEqual(bar.segs[2]._tip, "blue")
  assertFalse(bar.segs[3]:IsShown(), "a zero segment")
  assertFalse(bar.segs[K.MAX_STACK_SEGS]:IsShown())
  assertEqual(bar.label.__color[1], ctx.colors.body[1], "no labelColor reads body")
end)

test("draw: a range bar spans lo to hi on the rows' scale, with its mark and scale line", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local pool, scale = ctx:Pool("range"), ctx:Pool("scale")
  local rows = { { label = "A", lo = 100, hi = 200, mark = 150, color = RED, value = "x" },
                 { label = "B", lo = 150, hi = 150, color = BLUE, value = "y" } }
  local y = ctx:renderRangeSection(pool, header, rows, 0, 500, 8, scale, function(v) return "v" .. v end)
  local trackW = trackOf(K, col(K, 1), col(K, 1))
  local a, b = pool.active[1], pool.active[2]
  assertEqual(a.fill.__w, trackW)
  assertEqual(F.xy(a.fill), 0)
  assertEqual(F.xy(a.mark), trackW / 2)
  assertTrue(a.mark:IsShown())
  assertEqual(b.fill.__w, K.RANGE_MIN_W, "alike runs still draw")
  assertFalse(b.mark:IsShown(), "no mark")
  assertEqual(scale.active[1].lo.__text, "v100")
  assertEqual(scale.active[1].hi.__text, "v200")
  assertEqual(y, -K.HEADER_H - 2 * (K.BAR_H + K.BAR_GAP) - K.RANGE_SCALE_H - K.SECTION_GAP)
end)

test("draw: a legend wraps, and the first chip on a narrow line stays on it", function()
  local ctx, _, C = bench()
  local K = C.K
  local pool = ctx:Pool("legend")
  local rows = { { label = "A", color = RED }, { label = "B", color = BLUE }, { label = "C long enough to cut", color = RED, value = "7" } }
  local y = ctx:renderLegend(pool, rows, 0, 2 * K.CHIP_W + 40, 8, 8)
  assertEqual(select(2, F.xy(pool.active[1])), 0)
  assertEqual(select(2, F.xy(pool.active[3])), -K.LEGEND_ROW_H, "the third wraps")
  assertEqual(y, -2 * K.LEGEND_ROW_H - K.SECTION_GAP)
  assertEqual(pool.active[3]._tip, "C long enough to cut:  7", "the hover keeps it whole")
  ctx:ReleaseAll()
  local narrow = ctx:renderLegend(pool, { { label = "A", color = RED } }, 0, 50, 8)
  assertEqual(select(2, F.xy(pool.active[1])), 0, "no empty line above a chip that cannot fit")
  assertEqual(narrow, -K.LEGEND_ROW_H - K.SECTION_GAP)
end)

test("draw: a strip's columns scale to the tallest, a zero column is a faint stub", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local pool, strip = ctx:Pool("strip"), ctx:strip()
  local buckets = { { count = 4, label = "1/1", info = "four" }, { count = 0, info = "none" }, { count = 2, color = RED } }
  local y = ctx:renderStrip(pool, header, strip, buckets, 0, 400, 8)
  assertEqual(y, -K.HEADER_H - K.DAYSTRIP_H - K.STRIP_LABEL_H - K.SECTION_GAP)
  local a, b, c = pool.active[1], pool.active[2], pool.active[3]
  assertEqual(a.fill.__h, K.DAYSTRIP_H - 2)
  assertEqual(b.fill.__h, 1)
  assertEqual(b.fill.__set.SetAlpha[1], 0.12)
  assertEqual(c.fill.__h, (K.DAYSTRIP_H - 2) / 2)
  assertEqual(c.fill.__color[1], 1, "a bucket's own color")
  assertEqual(a.axis.__text, "1/1")
  assertFalse(b.axis:IsShown(), "no label")
  assertEqual(a._tip, "four")
  assertEqual(strip.axisLine.__w, K.STRIP_SLOT_MAX * 3)
end)

test("draw: a strip takes a fixed top, and a top of nothing falls back to the tallest", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local pool, strip = ctx:Pool("strip"), ctx:strip()
  ctx:renderStrip(pool, header, strip, { { count = 5 } }, 0, 400, 8, 10)
  assertEqual(pool.active[1].fill.__h, (K.DAYSTRIP_H - 2) / 2)
  ctx:ReleaseAll()
  ctx:renderStrip(pool, header, strip, { { count = 5 } }, 0, 400, 8, 0)
  assertEqual(pool.active[1].fill.__h, K.DAYSTRIP_H - 2, "never a division by zero")
end)

test("draw: an empty strip hides itself and its heading", function()
  local ctx, _, _, header = bench()
  local strip = ctx:strip()
  assertEqual(ctx:renderStrip(ctx:Pool("strip"), header, strip, {}, -4, 400, 8), -4)
  assertFalse(strip:IsShown())
  assertFalse(header:IsShown())
end)

test("draw: a list panel caps its rows, sizes itself, and a reused row forgets its click", function()
  local ctx, _, C = bench()
  local K = C.K
  local pool, panel = ctx:Pool("list"), ctx:listPanel(nil, "Top")
  local rows, clicked = {}, 0
  for i = 1, K.LIST_MAX + 2 do rows[i] = { name = "n" .. i, right = "r" .. i } end
  rows[1].onClick = function() clicked = clicked + 1 end
  local h = ctx:renderListPanel(pool, panel, rows, 0, 300, 8)
  assertEqual(h, K.LIST_TITLE_H + K.LIST_MAX * K.LIST_ROW_H + 4)
  assertEqual(#pool.active, K.LIST_MAX)
  local first = pool.active[1]
  first:GetScript("OnMouseUp")(first, "LeftButton")
  assertEqual(clicked, 1)
  assertEqual(first._tip, "n1:  r1")
  ctx:ReleaseAll()
  ctx:renderListPanel(pool, panel, { { name = "x", right = "y" } }, 0, 300, 8)
  local reused = pool.active[1]
  reused:GetScript("OnMouseUp")(reused, "LeftButton")
  assertEqual(clicked, 1, "the last row's click is gone")
end)

test("draw: an empty list panel still holds one row's height", function()
  local ctx, _, C = bench()
  local K = C.K
  assertEqual(ctx:renderListPanel(ctx:Pool("list"), ctx:listPanel(nil, "Top"), {}, 0, 300, 8),
    K.LIST_TITLE_H + K.LIST_ROW_H + 4)
end)

test("draw: a card states its figure and hover, and a later bind undoes a shrink", function()
  local ctx = bench()
  local card = ctx:card(nil, "Total")
  ctx:setCard(card, "12,345")
  assertEqual(card.value.__text, "12,345")
  assertEqual(card.frame._tip, "Total:  12,345")
  assertEqual(card.value.__color[3], 1, "the figure in white, never the heading's gold")
  assertEqual(card.label.__color[1], ctx.colors.muted[1], "the caption muted")
  card.value.__stringWidth = 400
  ctx:setCard(card, "a long figure", "tip", 200, RED)
  assertEqual(card.value.__fontSize, 12, "half the width, half the size")
  assertEqual(card.value.__color[2], 0, "the caller's color")
  assertEqual(card.frame._tip, "tip")
  card.value.__stringWidth = 10
  ctx:setCard(card, "1", nil, 200)
  assertNil(card.value.__fontSize, "back on the font object")
end)

-- The one point `fs` holds named `name`, and how many points it holds.
local function pointOf(fs, name)
  for _, p in ipairs(fs.__points) do
    if p[1] == name then return p, #fs.__points end
  end
end

-- red under ChartsRender 2, which stood the figure on top of its caption
test("draw: a card's caption stands first, the figure under it, and the card keeps its height", function()
  local ctx, _, C = bench()
  local card = ctx:card(nil, "Total")
  assertEqual(card.frame.__h, C.K.CARD_H)
  assertEqual(C.K.CARD_H, 52, "the look moves inside the card, not its size")
  for _, side in ipairs({ "LEFT", "RIGHT" }) do
    local top, n = pointOf(card.label, "TOP" .. side)
    assertTrue(top ~= nil and top[3] == "TOP" .. side, "the caption hangs from the card's top")
    assertEqual(n, 2)
    local bottom, m = pointOf(card.value, "BOTTOM" .. side)
    assertTrue(bottom ~= nil and bottom[3] == "BOTTOM" .. side, "the figure stands on the card's bottom")
    assertEqual(m, 2)
  end
end)

-- red under ChartsRender 2. Better Who wraps a long caption: it anchors card.label itself, where the
-- caption stood through 2 (at the card's bottom), and calls setCard next.
test("draw: setCard puts a caption its host moved back over the figure, and leaves its wrap alone", function()
  local ctx = bench()
  local card = ctx:card(nil, "Total")
  card.label:SetWordWrap(true)
  card.label:ClearAllPoints()
  card.label:SetPoint("TOPLEFT", card.frame, "TOPLEFT", 4, -35)
  card.label:SetPoint("TOPRIGHT", card.frame, "TOPRIGHT", -4, -35)
  ctx:setCard(card, "1")
  local left, n = pointOf(card.label, "TOPLEFT")
  assertEqual(left[5], -7, "not where the figure now stands")
  assertEqual(n, 2, "no point left over")
  assertTrue(card.label.__set.SetWordWrap[1], "a caption the host wraps stays wrapped")
end)

-- ── the two text columns fit their text (Charts 6, ChartsRender 4) ───────────────────────────

local LONG = "Sixteen glyphs!!"   -- K.LABEL_MAXCHARS of them, 96 px in the fixture

-- A bar's track stands a gap from both of its text columns, which are `labelW` and `valueW` wide.
local function assertColumns(K, bar, labelW, valueW)
  assertEqual(bar.label.__w, labelW, "the label column")
  assertEqual(bar.value.__w, valueW, "the value column")
  assertEqual(F.xy(bar.track), labelW + K.TRACK_GAP, "the track starts a gap after the labels")
  assertEqual(bar.track.__w, trackOf(K, labelW, valueW), "and ends a gap before the values")
end

-- red under: ChartsRender 3, whose columns were 108 and 92 whatever they held, so a value of one
-- digit stood some 80 px from its bar.
test("columns: a section's columns are as wide as its widest label and value, on every bar", function()
  local ctx, _, C, header = bench()
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = "7" },
                                       { label = "Bertrand", frac = 1, value = "1,234" } }, 0, 500, 8)
  for i = 1, 2 do assertColumns(C.K, pool.active[i], col(C.K, 8), col(C.K, 5)) end
end)

-- red under: ChartsRender 3 (fixed columns); a measure that skipped the sublabel would cut it.
test("columns: a sublabel counts in the label column", function()
  local ctx, _, C, header = bench()
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "Ann", sublabel = "Stormwind", frac = 1, value = "7" },
                                       { label = "Bo", frac = 1, value = "7" } }, 0, 500, 8)
  for i = 1, 2 do assertColumns(C.K, pool.active[i], col(C.K, 9), col(C.K, 1)) end
  assertEqual(pool.active[1].sub.__w, col(C.K, 9))
end)

-- red under: a column with no cap, which a wide face or a long value would push over the bar's room.
test("columns: neither grows past its old fixed width", function()
  local ctx, _, C, header = bench()
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "A", frac = 1, value = LONG .. LONG } }, 0, 500, 8)
  assertColumns(C.K, pool.active[1], col(C.K, 1), C.K.VALW)
  local wide = bench({ text = function(parent)
    local fs = parent:CreateFontString()
    fs.__stringWidth = 300
    return fs
  end })
  local widePool = wide:Pool("bars")
  wide:renderBarSection(widePool, wide:sectionHeader(nil, "H"), { { label = "A", frac = 1, value = "1" } }, 0, 500, 8)
  assertColumns(C.K, widePool.active[1], C.K.LABELW, C.K.VALW)
end)

-- A value of `n` glyphs, as a large sum of gold with its coins is.
local function digits(n) return ("9"):rep(n) end

-- red under: ChartsRender 4, which cut every value at K.VALW
test("columns: a section that names a wider value column gets as much of it as its values need (LibKa0s#178)", function()
  local ctx, _, C, header = bench()
  local pool = ctx:Pool("bars")
  local function draw(n, opts)
    ctx:ReleaseAll()
    ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = digits(n) },
                                         { label = "Bo", frac = 1, value = "7" } }, 0, 500, 8, nil, opts)
    return pool.active
  end
  for i = 1, 2 do assertColumns(C.K, draw(20, { valueW = 160 })[i], col(C.K, 3), col(C.K, 20)) end
  assertColumns(C.K, draw(40, { valueW = 160 })[1], col(C.K, 3), 160)
  assertColumns(C.K, draw(1, { valueW = 160 })[1], col(C.K, 3), col(C.K, 1))
  assertColumns(C.K, draw(40)[1], col(C.K, 3), C.K.VALW)
end)

test("columns: a value column that is no wider width is the default one", function()
  local ctx, m, C, header = bench()
  m.issecretvalue = function(v) return v == 200 end
  local pool = ctx:Pool("bars")
  for _, valueW in ipairs({ 40, 0, -5, math.huge, 0 / 0, "160", 200 }) do
    ctx:ReleaseAll()
    ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = digits(40) } }, 0, 500, 8, nil, { valueW = valueW })
    assertColumns(C.K, pool.active[1], col(C.K, 3), C.K.VALW)
  end
end)

-- red under: a wide column taken whole, which left the track of a narrow window one pixel
test("columns: a wide value column leaves the track K.TRACK_MIN, and is never narrower than the default", function()
  local ctx, _, C, header = bench()
  local K, pool = C.K, ctx:Pool("bars")
  local function draw(w, opts)
    ctx:ReleaseAll()
    ctx:renderBarSection(pool, header, { { label = LONG, frac = 1, value = digits(60) } }, 0, w, 8, nil, opts)
    return pool.active[1]
  end
  local rest = 16 + col(K, #LONG) + 2 * K.TRACK_GAP + K.TRACK_MIN   -- all but the value column
  local bar = draw(rest + 120.5, { valueW = 300 })
  assertEqual(bar.value.__w, 120, "the room there is, in whole units")
  assertTrue(bar.track.__w >= K.TRACK_MIN)
  for _, w in ipairs({ rest + 30, 200, 60 }) do
    local plain = draw(w)
    local valueW, trackW = plain.value.__w, plain.track.__w
    local wide = draw(w, { valueW = 300 })
    assertEqual(wide.value.__w, valueW, "as with no option at " .. w)
    assertEqual(wide.track.__w, trackW)
  end
end)

test("columns: the stacked and range sections take a wide value column, and the scale and the legend follow it", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local stack, range, scale, bars, legend = ctx:Pool("stack"), ctx:Pool("range"), ctx:Pool("scale"), ctx:Pool("bars"),
    ctx:Pool("legend")
  local opts, wide, labels = { valueW = 200 }, digits(30), col(K, 3)
  ctx:renderStackedBarSection(stack, header, { { label = "Ann", value = wide, segments = { { frac = 1, color = RED } } } },
    0, 500, 8, opts)
  assertColumns(K, stack.active[1], labels, col(K, 30))
  assertEqual(stack.active[1].segs[1].__w, stack.active[1].track.__w)
  ctx:renderRangeSection(range, header, { { label = "Ann", lo = 1, hi = 2, value = wide } }, 0, 500, 8, scale, tostring, opts)
  assertColumns(K, range.active[1], labels, col(K, 30))
  assertEqual(F.xy(scale.active[1]), 8 + labels + K.TRACK_GAP)
  assertEqual(scale.active[1].__w, range.active[1].track.__w, "the scale is as long as the track")
  ctx:renderBarSection(bars, header, { { label = "Ann", frac = 1, value = wide } }, 0, 500, 8, legend, opts)
  assertEqual(F.xy(legend.active[1]), 8 + labels + K.TRACK_GAP, "the legend starts at the track")
  assertEqual(opts.valueW, 200, "the host's table is only read")
end)

-- A context whose strings all measure `answer`, through the getter called `getter`.
local function measuring(getter, answer)
  return bench({ text = function(parent)
    local fs = parent:CreateFontString()
    fs[getter] = function() return answer end
    return fs
  end })
end

-- red under: a measure trusted as given: 0 closed both columns and drew the bar over its label.
test("columns: a string the client cannot measure takes the old fixed width", function()
  for _, answer in ipairs({ 0, -1, math.huge, 0 / 0, "no", {} }) do
    local ctx, _, C, header = measuring("GetStringWidth", answer)
    local pool = ctx:Pool("bars")
    ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = "7" } }, 0, 500, 8)
    assertColumns(C.K, pool.active[1], C.K.LABELW, C.K.VALW)
  end
end)

-- red under: a measure with no question asked: on Retail a string holding a secret has a secret width,
-- and comparing one raises. `42` stands for it: marked secret, it must not size a column.
test("columns: a secret text's width is never read, and takes the old fixed width", function()
  local ctx, m, C, header = measuring("GetStringWidth", 42)
  local secret = {}
  m.issecretvalue = function(v) return v == 42 or rawequal(v, secret) end
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = secret, tip = "Ann" } }, 0, 500, 8)
  assertColumns(C.K, pool.active[1], C.K.LABELW, C.K.VALW)
end)

-- red under: GetStringWidth alone, which answers a bounded string's bound and not its text.
test("columns: the unbounded width is read where the client answers one", function()
  local ctx, _, C, header = measuring("GetUnboundedStringWidth", 40.2)
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1, value = "7" } }, 0, 500, 8)
  assertColumns(C.K, pool.active[1], 41 + C.K.COLUMN_SLACK, 41 + C.K.COLUMN_SLACK)
end)

-- red under: a missing value read as unmeasurable, which kept the whole 92 px empty.
test("columns: a section with no values keeps no room for them", function()
  local ctx, _, C, header = bench()
  local pool = ctx:Pool("bars")
  ctx:renderBarSection(pool, header, { { label = "Ann", frac = 1 }, { label = "Bo", frac = 1, value = "" } }, 0, 500, 8)
  assertColumns(C.K, pool.active[1], col(C.K, 3), 1)
end)

-- red under: columns measured on a reused row still bound to the last section's narrow ones, and a
-- column kept from a wider section.
test("columns: a reused row is measured afresh, wider and narrower", function()
  -- A client with no unbounded getter: a bounded string answers its bound at most.
  local ctx, _, C, header = bench({ text = function(parent)
    local fs = parent:CreateFontString()
    fs.GetStringWidth = function(self) return math.min(self.__w or math.huge, #tostring(self.__text or "") * 6) end
    return fs
  end })
  local pool = ctx:Pool("bars")
  for _, case in ipairs({ { "Bo", "7" }, { LONG, "123,456" }, { "Bo", "7" } }) do
    ctx:ReleaseAll()
    ctx:renderBarSection(pool, header, { { label = case[1], frac = 1, value = case[2] } }, 0, 500, 8)
    assertColumns(C.K, pool.active[1], col(C.K, #case[1]), col(C.K, #case[2]))
  end
end)

-- red under: ChartsRender 3 in the stacked and the range rows and the scale line.
test("columns: stacked and range sections, and a range's scale line, follow their own text", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local stack, range, scale = ctx:Pool("stack"), ctx:Pool("range"), ctx:Pool("scale")
  ctx:renderStackedBarSection(stack, header, { { label = "Ann", value = "12", segments = { { frac = 1, color = RED } } } },
    0, 500, 8)
  assertColumns(K, stack.active[1], col(K, 3), col(K, 2))
  assertEqual(stack.active[1].segs[1].__w, stack.active[1].track.__w)
  ctx:renderRangeSection(range, header, { { label = "Bertrand", lo = 1, hi = 2, value = "50%" } }, 0, 500, 8, scale, tostring)
  assertColumns(K, range.active[1], col(K, 8), col(K, 3))
  assertEqual(F.xy(scale.active[1]), 8 + col(K, 8) + K.TRACK_GAP, "the scale starts with the track")
  assertEqual(scale.active[1].__w, range.active[1].track.__w, "and is as long")
end)

-- red under: ChartsRender 3's legend, 114 px in whatever the labels were; and, for the second half, a
-- legend that kept the columns of a section it does not stand under.
test("columns: a legend starts at the track of the section it follows, else at the old fixed column", function()
  local ctx, _, C, header = bench()
  local K = C.K
  local bars, legend, strip = ctx:Pool("bars"), ctx:Pool("legend"), ctx:strip()
  local rows, chips = { { label = "Ann", frac = 1, value = "7" } }, { { label = "A", color = RED } }
  local function legendX()
    ctx:renderLegend(legend, chips, 0, 500, 8)
    return (F.xy(legend.active[#legend.active]))
  end
  local fixed, fitted = 8 + K.LABELW + K.TRACK_GAP, 8 + col(K, 3) + K.TRACK_GAP
  local function section() ctx:renderBarSection(bars, header, rows, 0, 500, 8) end
  assertEqual(legendX(), fixed, "under nothing")
  ctx:renderBarSection(bars, header, rows, 0, 500, 8, legend)
  assertEqual(F.xy(legend.active[#legend.active]), fitted, "the section's own legend")
  assertEqual(legendX(), fitted, "a host's legend after it")
  for name, other in pairs({
    ["a strip"] = function() ctx:renderStrip(ctx:Pool("strip"), header, strip, { { count = 1 } }, 0, 400, 8) end,
    ["an empty strip"] = function() ctx:renderStrip(ctx:Pool("strip"), header, strip, {}, 0, 400, 8) end,
    ["an empty section"] = function() ctx:renderStackedBarSection(ctx:Pool("s"), header, {}, 0, 500, 8) end,
    ["a list panel"] = function() ctx:renderListPanel(ctx:Pool("l"), ctx:listPanel(nil, "T"), {}, 0, 300, 8) end,
    ["a new pass"] = function() ctx:ReleaseAll() end,
  }) do
    section()
    other()
    assertEqual(legendX(), fixed, "after " .. name)
  end
end)

test("draw: a divider's rules flank its title", function()
  local ctx = bench()
  local d = ctx:sectionDivider(nil, "Section")
  assertEqual(d.fs.__text, "Section")
  assertEqual(#d.rules, 2)
  assertEqual(d.rules[1].__color[4], ctx.colors.rule[4])
end)
