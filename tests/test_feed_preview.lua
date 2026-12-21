-- tests/test_feed_preview.lua -- LibKa0s-Feed-1.0's stand-alone preview row (Loot History feedback
-- round 2, F34): `Feed.PreviewRow(parent, d)` and its handle.
--
-- The bench is tests/fixture_feed.lua. A preview row is a feed row drawn outside any feed: the same
-- FeedRow build, paint and placement, so these cases compare it with a live row for one spec, read
-- its Regions (every part's rect, filled or empty) and check it never touches a feed's machinery.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil, assertError =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil, T.assertError

local F = dofile("tests/fixture_feed.lua")

local OWNER = "FeedPreviewHost"

--- Content that copies the payload into the spec, `lines` into the spec's own three line tables.
local function copyContent(spec, payload)
  for k, v in pairs(payload) do
    if k == "lines" then
      for i, part in ipairs(v) do
        for pk, pv in pairs(part) do spec.lines[i][pk] = pv end
      end
    else
      spec[k] = v
    end
  end
end

local function regions(frame, kind)
  local out = {}
  for _, r in ipairs({ frame:GetRegions() }) do
    if r:GetObjectType() == kind then out[#out + 1] = r end
  end
  return out
end

--- Every string of `frame` answers `per` px for each byte of its text.
local function measured(frame, per)
  for _, fs in ipairs(regions(frame, "FontString")) do
    rawset(fs, "GetUnboundedStringWidth", function(self) return #(self:GetText() or "") * per end)
  end
end

--- A row's drawn state, region by region in build order: text, shown, and its point less the
--- relative object (a live row's and a preview's are different objects).
local function drawn(frame)
  local out = { "size " .. tostring(rawget(frame, "__w")) .. "x" .. tostring(rawget(frame, "__h")) }
  for i, r in ipairs({ frame:GetRegions() }) do
    local p, _, rp, x, y = r:GetPoint(1)
    local text = r:GetObjectType() == "FontString" and r:GetText() or ""
    out[#out + 1] = table.concat({ i, r:GetObjectType(), tostring(text), tostring(r:IsShown()), tostring(p),
      tostring(rp), tostring(x), tostring(y), tostring(rawget(r, "__h")) }, " ")
  end
  return table.concat(out, "\n")
end

local SPEC = { icon = 134400, title = "Linen Cloth", count = "x4", prefix = "+",
  lines = { { left = "Tailoring", right = "12s" }, {}, { left = "zone" } }, sub = "sold" }

-- == the handle ===============================================================================

test("feed preview: PreviewRow answers a handle whose frame sits under the parent, hidden until painted", function()
  local m, Feed = F.env()
  local parent = m.CreateFrame("Frame", nil, m.UIParent)
  local h = Feed.PreviewRow(parent, {})
  for _, name in ipairs({ "Paint", "Frame", "Regions", "Release" }) do
    assertEqual(type(h[name]), "function", name)
  end
  local f = h:Frame()
  assertTrue(f ~= nil and rawget(f, "__parent") == parent, "parented to the host's frame")
  assertFalse(f:IsShown(), "nothing drawn yet")
  local height = h:Paint(SPEC)
  assertTrue(f:IsShown(), "painted")
  assertEqual(height, rawget(f, "__h"), "Paint answers the row's height")
  assertEqual(rawget(f, "__w"), Feed.WIDTH)
  assertEqual(#m.__errors, 0)
end)

test("feed preview: PreviewRow raises without a parent frame, and a descriptor is optional", function()
  local m, Feed = F.env()
  local err = assertError(function() Feed.PreviewRow(nil, {}) end)
  assertTrue(err:find("parent", 1, true) ~= nil, "names the parent; got: " .. err)
  assertError(function() Feed.PreviewRow("frame") end)
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent))
  assertTrue(h:Paint({ title = "t" }) > 0, "no descriptor: the published defaults")
end)

test("feed preview: a preview row draws exactly what a live row draws for the same spec", function()
  local d = { content = copyContent, motion = { smooth = false, enter = "none" },
    layout = { width = 260, align = "right", iconSide = "right" }, style = { barHeight = 3, barPosition = "top" } }
  local feed, m, _, Feed = F.feed(d)
  feed:Push("a", SPEC)
  local live = F.rows(feed)[1]
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), d)
  h:Paint(SPEC)
  assertEqual(drawn(h:Frame()), drawn(live), "every region placed and filled alike")
  assertEqual(#m.__errors, 0)
end)

test("feed preview: on the skinned path a preview row wears the live row's font objects", function()
  local d = { owner = OWNER, content = copyContent, motion = { smooth = false } }
  local feed, m = F.feed(d, { skinned = true })
  m.LibStub("LibKa0s-Skin-1.0"):RegisterOwner(OWNER)
  feed:Push("a", SPEC)
  local live = F.rows(feed)[1]
  local h = m.LibStub(F.MAJOR).PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), d)
  h:Paint(SPEC)
  local function titleObject(frame)
    for _, fs in ipairs(regions(frame, "FontString")) do
      if fs:GetText() == "Linen Cloth" then return fs.__fontObject end
    end
  end
  assertTrue(titleObject(live) ~= nil, "the live title has a font object")
  assertTrue(titleObject(h:Frame()) == titleObject(live), "the same object: one per look")
  assertEqual(#m.__errors, 0)
end)

test("feed preview: Paint takes a copy of the spec, and a later paint draws only what it is given", function()
  local m, Feed = F.env()
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), {})
  local spec = { title = "one", lines = { { left = "L" } } }
  h:Paint(spec)
  spec.title = "changed"
  local f = h:Frame()
  local function has(text)
    for _, fs in ipairs(regions(f, "FontString")) do
      if fs:GetText() == text and fs:IsShown() then return true end
    end
    return false
  end
  assertTrue(has("one"), "the host's table is not kept")
  h:Paint({ title = "two" })
  assertTrue(has("two")); assertFalse(has("L"), "the line from the last paint is gone")
end)

test("feed preview: a static bar draws at the fraction given, and none without one", function()
  local m, Feed = F.env()
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { style = { barTrack = true } })
  h:Paint({ title = "t" }, 0.25)
  local bar, track
  for _, t in ipairs(regions(h:Frame(), "Texture")) do
    local layer, sub = t:GetDrawLayer()
    if layer == "ARTWORK" and sub == -1 then track = t elseif layer == "ARTWORK" then bar = bar or t end
  end
  assertTrue(bar:IsShown(), "the bar shows")
  assertEqual(rawget(bar, "__w"), math.floor((Feed.WIDTH - 2) * 0.25 + 0.5), "a quarter of the inner width")
  assertTrue(track ~= nil and track:IsShown(), "and its track")
  h:Paint({ title = "t" })
  assertFalse(bar:IsShown(), "no fraction: no bar")
  assertFalse(track:IsShown())
end)

-- == regions ==================================================================================

local function rect(r) return ("%g,%g,%g,%g,%s"):format(r.x, r.y, r.w, r.h, tostring(r.filled)) end

--- A preview 200 wide (padding 6, the icon 36 on the left, so the text runs 48..194, 146 wide),
--- its strings measuring 10 px a byte.
local function measuredPreview(spec, layout)
  local m, Feed = F.env()
  local L = { width = 200 }
  for k, v in pairs(layout or {}) do L[k] = v end
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { layout = L })
  h:Paint(spec)
  measured(h:Frame(), 10)
  h:Paint(spec, 0.5)
  return h, m, Feed
end

test("feed preview: Regions answers every part's rect in the row's own coordinates", function()
  local h = measuredPreview({ icon = 1, title = "abc", count = "x2", lines = { { left = "L1", right = "R1" } } })
  local R = h:Regions()
  local H = rawget(h:Frame(), "__h")
  assertEqual(R.width, 200); assertEqual(R.height, H)
  local tH, lH = R.title.h, R.lines[1].left.h
  assertEqual(rect(R.icon), ("6,%g,36,36,true"):format(-(H - 36) / 2), "the icon square, centered")
  assertEqual(rect(R.title), ("48,-6,30,%g,true"):format(tH), "the title at the text's left edge, as wide as drawn")
  assertEqual(rect(R.count), ("82,-6,20,%g,true"):format(tH), "the count after it and its 4 px gap")
  assertEqual(rect(R.lines[1].left), ("48,%g,20,%g,true"):format(-6 - tH, lH))
  assertEqual(rect(R.lines[1].right), ("174,%g,20,%g,true"):format(-6 - tH, lH), "right-aligned to the edge")
  assertEqual(rect(R.bar), ("1,%g,198,2,true"):format(-(H - 3)), "the bar at the foot inside the border")
  assertEqual(#R.lines, 3)
end)

test("feed preview: an empty part's rect is its slot, at the height it would draw", function()
  local h = measuredPreview({ title = "abc", lines = { { left = "L1" } } })
  local R = h:Regions()
  local tH, lH = R.title.h, R.lines[1].left.h
  local y2 = -6 - tH - lH
  -- No icon: the text runs 6..194, 188 wide.
  assertEqual(rect(R.prefix), ("6,-6,47,%g,false"):format(tH), "the title line's leading quarter")
  assertEqual(rect(R.count), ("147,-6,47,%g,false"):format(tH), "its trailing quarter")
  assertEqual(rect(R.lines[1].right), ("100,%g,94,%g,false"):format(-6 - tH, lH), "the line's right half")
  assertEqual(rect(R.lines[2].left), ("6,%g,94,%g,false"):format(y2, lH), "where line 2 would draw")
  assertEqual(rect(R.lines[2].right), ("100,%g,94,%g,false"):format(y2, lH))
  assertEqual(rect(R.lines[3].left), ("6,%g,94,%g,false"):format(y2, lH), "an empty line takes no height")
  assertEqual(rect(R.sub), ("6,%g,188,%g,false"):format(y2, lH), "the sub: the whole inner width")
  assertEqual(rect(R.icon), ("6,%g,36,36,false"):format(-(R.height - 36) / 2), "the icon square it would take")
  assertEqual(rect(R.badge), ("7,%g,18,%g,false"):format(-(R.height - 36) / 2 - 1, lH),
    "the badge: the icon's top-left corner")
end)

test("feed preview: under right alignment the parts and their empty slots swap sides", function()
  local h = measuredPreview({ title = "abc", prefix = "+", lines = { { left = "L1" } } }, { align = "right" })
  local R = h:Regions()
  local tH, lH = R.title.h, R.lines[1].left.h
  assertEqual(rect(R.title), ("164,-6,30,%g,true"):format(tH), "no count: the title at the right edge")
  assertEqual(rect(R.prefix), ("151,-6,10,%g,true"):format(tH), "the prefix left of it and its 3 px gap")
  assertEqual(rect(R.count), ("147,-6,47,%g,false"):format(tH), "the empty count's trailing quarter")
  assertEqual(rect(R.lines[1].left), ("174,%g,20,%g,true"):format(-6 - tH, lH), "the left part draws at the right")
  assertEqual(rect(R.lines[1].right), ("6,%g,94,%g,false"):format(-6 - tH, lH), "the empty right part's half")
end)

test("feed preview: under countEdge the count's rect sits at the corner, the title bounded before it", function()
  local h = measuredPreview({ icon = 1, title = ("w"):rep(30), count = "x2" }, { countEdge = true })
  local R = h:Regions()
  local tH = R.title.h
  assertEqual(rect(R.count), ("174,-6,20,%g,true"):format(tH), "at the text's top right")
  assertEqual(rect(R.title), ("48,-6,122,%g,true"):format(tH), "146 less the count and its 4 px gap")
  local r = measuredPreview({ icon = 1, title = "abc", count = "x2", prefix = "+" },
    { countEdge = true, align = "right" }):Regions()
  assertEqual(rect(r.count), ("48,-6,20,%g,true"):format(tH), "mirrored: the text's top left")
  assertEqual(rect(r.title), ("164,-6,30,%g,true"):format(tH), "the title at the right edge")
  assertEqual(rect(r.prefix), ("151,-6,10,%g,true"):format(tH), "the prefix leftward of it")
  local e = measuredPreview({ title = "abc" }, { countEdge = true }):Regions()
  assertEqual(rect(e.count), ("147,-6,47,%g,false"):format(tH), "an empty count keeps its trailing quarter")
end)

test("feed preview: a filled part whose width cannot be measured takes its slot", function()
  local m, Feed = F.env()
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { layout = { width = 200 } })
  h:Paint({ title = "abc", lines = { { right = "R" } } })
  local R = h:Regions()
  assertEqual(R.title.w, 188, "the title's slot: the inner width")
  assertTrue(R.title.filled)
  assertEqual(R.lines[1].right.x, 100); assertEqual(R.lines[1].right.w, 94)
  assertTrue(R.lines[1].right.filled)
  assertFalse(R.bar.filled, "no fraction painted")
  assertTrue(h:Regions() ~= R, "a new table per call")
end)

-- == release and isolation ======================================================================

test("feed preview: Release hides the row, retires the handle, and the parent's next preview reuses it", function()
  local m, Feed = F.env()
  local parent = m.CreateFrame("Frame", nil, m.UIParent)
  local h = Feed.PreviewRow(parent, {})
  h:Paint({ title = "t", highlight = true }, 0.5)
  local f = h:Frame()
  h:Release()
  assertFalse(f:IsShown(), "hidden")
  assertNil(h:Frame(), "a released handle answers nothing")
  assertNil(h:Paint({ title = "again" }), "and draws nothing")
  assertNil(h:Regions())
  h:Release()   -- twice is harmless
  local again = Feed.PreviewRow(parent, {})
  assertTrue(again:Frame() == f, "the released row is reused for the same parent")
  local other = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), {})
  assertTrue(other:Frame() ~= f, "never for another parent")
  assertEqual(#m.__errors, 0)
end)

test("feed preview: a preview row never touches a feed's machinery", function()
  local m, Feed = F.env()
  local before = #m.__made
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { motion = { timerBar = true } })
  h:Paint(SPEC, 0.5)
  assertNil(Feed.__feedsBuilt, "no feed container was built")
  for i = before + 1, #m.__made do
    local f = m.__made[i]
    assertNil(f:GetScript("OnUpdate"), "no clock")
    assertNil(f:GetScript("OnEnter"), "no hover")
    assertFalse(rawget(f, "__mouse") == true, "no mouse")
  end
  local feed = F.feed()
  assertEqual(feed:Stats().live, 0)
end)

-- == the snapshot (FeedPreview minor 4, PL-LK-X3) ===========================================

--- Count FeedModel's Snapshot calls on `Feed`'s model.
local function countSnapshots(Feed)
  local M = Feed.__model
  local real, n = M.Snapshot, { 0 }
  M.Snapshot = function(...) n[1] = n[1] + 1; return real(...) end
  return n, function() M.Snapshot = real end
end

test("feed preview: a repaint with the look unchanged takes no new snapshot, and a change takes one", function()
  -- red under: FeedPreview minor 3, where every Paint took a fresh snapshot of its descriptor.
  local m, Feed = F.env()
  local n, restore = countSnapshots(Feed)
  local style = { fontSize = 12, bgColor = { 0.1, 0.2, 0.3, 1 } }
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { layout = { width = 260 }, style = style })
  local h1 = h:Paint(SPEC, 0.5)
  assertEqual(h:Paint(SPEC, 0.5), h1, "the same row")
  h:Paint({ title = "other" })
  assertEqual(n[1], 1, "one snapshot for three paints of one look")
  style.fontSize = 14
  h:Paint(SPEC)
  assertEqual(n[1], 2, "a changed field re-snapshots")
  style.bgColor[2] = 0.9
  h:Paint(SPEC)
  assertEqual(n[1], 3, "a color changed in place re-snapshots")
  style.fontShadow = false
  h:Paint(SPEC)
  assertEqual(n[1], 4, "a field added re-snapshots")
  style.fontShadow = nil
  h:Paint(SPEC)
  assertEqual(n[1], 5, "a field removed re-snapshots")
  restore()
  assertEqual(#m.__errors, 0)
end)

test("feed preview: a getter is read at every paint, and only a new answer re-snapshots", function()
  local m, Feed = F.env()
  local n, restore = countSnapshots(Feed)
  local width, reads = 240, 0
  local h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), {
    layout = function() reads = reads + 1; return { width = width } end })
  h:Paint(SPEC); h:Paint(SPEC)
  assertEqual(reads, 2, "the getter is read at each paint")
  assertEqual(n[1], 1, "an equal answer reuses the snapshot")
  width = 300
  h:Paint(SPEC)
  assertEqual(n[1], 2, "a new answer re-snapshots")
  assertEqual(rawget(h:Frame(), "__w"), 300, "and draws at it")
  restore()
end)
