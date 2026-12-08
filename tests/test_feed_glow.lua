-- tests/test_feed_glow.lua -- LibKa0s-Feed-1.0's row glow ring (FeedRow.lua): its four ADD strips
-- tile the ring with no overlap, so no corner draws twice.
--
-- LKA-24 (F-010 of docs/reviews/2026-12-08/): through FeedRow minor 7 the glow hung its strips as
-- every other border does, top and bottom across the full width and left and right down the full
-- height, so each corner square was covered by two strips. The glow draws in ADD, where a second
-- strip doubles the light, so each corner was a bright dot, visible at v1.128.0's thicker glow. From
-- FeedRow minor 8 the side strips are inset by the thickness top and bottom; the alpha-blended
-- borders (the row's edges, the icon's) keep their full-length strips.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local FS = dofile("tests/fixture_feed_style.lua")
local F = FS.F
local copyContent, row = FS.copyContent, FS.row

--- The glow holder of `frame` (the child whose strips draw in ADD) and its four strips.
local function glowParts(frame)
  for _, child in ipairs({ frame:GetChildren() }) do
    local strips = { child:GetRegions() }
    if strips[1] and strips[1].GetBlendMode and strips[1]:GetBlendMode() == "ADD" then return child, strips end
  end
end

local function glowFeed(style)
  local box = { style = style or {} }
  local feed = F.feed({ content = copyContent, style = function() return box.style end,
    motion = { smooth = false } })
  feed:Push("a", { title = "A", highlight = true })
  F.step(feed, 0.01)
  return feed, box
end

--- A strip's points as "POINT:x,y" joined by spaces, in the order they were set.
local function points(strip)
  local out = {}
  for i = 1, strip:GetNumPoints() do
    local p, _, _, x, y = strip:GetPoint(i)
    out[i] = ("%s:%s,%s"):format(p, tostring(x), tostring(y))
  end
  return table.concat(out, " ")
end

-- red under: FeedRow minor 7 (left and right hung TOPLEFT 0,0 / BOTTOMLEFT 0,0, full height)
test("feed glow: at thickness 4 the side strips are inset by 4 top and bottom, so no corner is drawn twice", function()
  local feed = glowFeed({ glowThickness = 4 })
  local _, strips = glowParts(row(feed))
  assertEqual(#strips, 4)
  assertEqual(points(strips[1]), "TOPLEFT:0,0 TOPRIGHT:0,0", "the top strip spans the whole width")
  assertEqual(points(strips[2]), "BOTTOMLEFT:0,0 BOTTOMRIGHT:0,0", "the bottom strip too")
  assertEqual(points(strips[3]), "TOPLEFT:0,-4 BOTTOMLEFT:0,4", "the left strip starts under the top")
  assertEqual(points(strips[4]), "TOPRIGHT:0,-4 BOTTOMRIGHT:0,4", "the right strip too")
end)

test("feed glow: a Refresh to a new thickness re-insets the side strips", function()
  local feed, box = glowFeed({})
  local _, strips = glowParts(row(feed))
  assertEqual(points(strips[3]), "TOPLEFT:0,-2 BOTTOMLEFT:0,2", "the default 2 units")
  box.style = { glowThickness = 3 }
  feed:Refresh()
  assertEqual(points(strips[3]), "TOPLEFT:0,-3 BOTTOMLEFT:0,3", "re-hung at 3")
  assertEqual(points(strips[4]), "TOPRIGHT:0,-3 BOTTOMRIGHT:0,3")
end)

test("feed glow: the row's own alpha-blended border keeps its full-length strips", function()
  local feed = glowFeed({ glowThickness = 4 })
  local r = row(feed)
  local edges = FS.regions(r, "Texture", "BORDER")
  assertTrue(#edges >= 4, "the row's four edges")
  assertEqual(points(edges[3]), "TOPLEFT:0,0 BOTTOMLEFT:0,0", "the left edge runs the full height")
  assertEqual(points(edges[4]), "TOPRIGHT:0,0 BOTTOMRIGHT:0,0", "the right edge too")
end)

-- LKA-23 (F-009 of docs/reviews/2026-12-08/): a glowing row keeps the clock for its breath, but at
-- glowIntensity 0 the breath peaks at alpha 0 and draws nothing, so the clock ran every frame for an
-- invisible glow. From FeedRow minor 8 a zero peak is no glow: the holder hides and a sticky row lets
-- the clock sleep. A breathing glow still keeps it (tests/test_feed_alloc.lua measures that tick).
-- red under: FeedRow minor 8 before LKA-23 (the holder shown and the clock armed at peak 0)
test("feed glow: at glowIntensity 0 the glow is off, and a sticky highlighted row lets the clock sleep", function()
  local feed = F.feed({ content = copyContent, style = function() return { glowIntensity = 0 } end,
    motion = { smooth = false } })
  feed:Push("s", { title = "S", highlight = true }, { sticky = true })
  F.settle(feed, 2)
  local holder = glowParts(row(feed))
  assertTrue(not holder:IsShown(), "a zero peak shows no glow")
  assertTrue(not feed:Stats().awake, "nothing left to animate: the clock sleeps")
  local lit = F.feed({ content = copyContent, motion = { smooth = false } })
  lit:Push("s", { title = "S", highlight = true }, { sticky = true })
  F.settle(lit, 2)
  assertTrue(lit:Stats().awake, "a breathing glow keeps the clock")
end)
