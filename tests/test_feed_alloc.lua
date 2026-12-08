-- tests/test_feed_alloc.lua -- LibKa0s-Feed-1.0's allocation claims, measured (LKA-23, F-009 of
-- docs/reviews/2026-12-08/). Feed.lua's header says "a push allocates nothing once the pools are
-- warm", and a glowing sticky row keeps the clock armed every frame for its breath; neither was
-- measured. Modeled on tests/test_tooltip_block_paint.lua's "a repeat hover allocates nothing".
--
-- What is measured is the library's own allocation. The bench's recorders allocate on their own
-- (the paint recorder stores each SetPoint's arguments in a new table, the fixture's content
-- records each call), so after the warm-up every made frame and region has its setters replaced by
-- one shared no-op, and the feed's content and payloads are made before the count starts. A getter
-- still answers what was recorded during the warm-up.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local F = dofile("tests/fixture_feed.lua")

local NOOP = function() end

-- The paint recorder's setters (testkit/mock_paint.lua), every one a region or frame may answer.
-- A region's index is a function that raises on an unmodeled name, so each is probed under pcall.
local SETTERS = { "ClearAllPoints", "SetAllPoints", "SetAlpha", "SetAtlas", "SetBlendMode",
  "SetColorTexture", "SetDesaturated", "SetDesaturation", "SetDrawLayer", "SetFont", "SetFontObject",
  "SetFormattedText", "SetGradient", "SetHeight", "SetHorizTile", "SetIgnoreParentAlpha",
  "SetIndentedWordWrap", "SetJustifyH", "SetJustifyV", "SetMaxLines", "SetNonSpaceWrap", "SetPoint",
  "SetRotation", "SetScale", "SetShadowColor", "SetShadowOffset", "SetShown", "SetSize",
  "SetSnapToPixelGrid", "SetSpacing", "SetTexCoord", "SetTexelSnappingBias", "SetText", "SetTextColor",
  "SetTextScale", "SetTexture", "SetTextureSliceMargins", "SetTextureSliceMode", "SetVertTile",
  "SetVertexColor", "SetWidth", "SetWordWrap", "SetBackdrop", "SetBackdropColor",
  "SetBackdropBorderColor", "SetStatusBarColor", "SetStatusBarTexture", "SetMinMaxValues", "SetValue" }

--- Every recorder setter of `obj`, and of its regions, replaced by NOOP on the object itself.
local function quiet(obj, seen)
  if type(obj) ~= "table" or seen[obj] then return end
  seen[obj] = true
  for _, k in ipairs(SETTERS) do
    local ok, v = pcall(function() return obj[k] end)
    if ok and type(v) == "function" then rawset(obj, k, NOOP) end
  end
  local has, regions = pcall(function() return obj.GetRegions end)   -- a region's strict index raises
  if has and type(regions) == "function" then
    for _, r in ipairs({ obj:GetRegions() }) do quiet(r, seen) end
  end
end

--- The kit's universal frame answers a method it does not model with a NEW closure per lookup
--- (tests/_kit/mock_base.lua). Each made frame's own index is wrapped to keep the first closure per
--- name, so a repeat lookup answers the same function and the count reads the library alone.
local function cacheIndex(f)
  local mt = getmetatable(f)
  local idx = type(mt) == "table" and mt.__index or nil
  if type(idx) ~= "function" then return end
  local kept = {}
  mt.__index = function(t, k)
    local v = kept[k]
    if v == nil then
      v = idx(t, k)
      if type(v) == "function" then kept[k] = v end
    end
    return v
  end
end

--- Quiet every frame the feed's environment made, then run `prime()` once, unmeasured, so each
--- cached index holds every name the measured path reads.
local function quietAll(feed, prime)
  local seen = {}
  for _, f in ipairs(F.mocks(feed).__made) do
    quiet(f, seen)
    cacheIndex(f)
  end
  if prime then prime() end
end

local function content(spec, payload) spec.title, spec.highlight = payload.title, payload.highlight end

--- A feed whose pools are warm: `n` rows pushed, shown and expired, every row and entry back in its
--- pool. `style` as the descriptor takes it.
local function warmFeed(n, style)
  local feed = F.feed({ content = content, motion = { smooth = false }, style = style })
  for i = 1, n do feed:Push("warm" .. i, { title = "Warm " .. i }) end
  F.settle(feed, 60)
  feed:Push("warm1", { title = "again" })
  F.settle(feed, 60)
  assertEqual(feed:Stats().live, 0, "the warm-up rows expired")
  return feed
end

--- KB allocated by `fn()`, with the collector stopped around it.
local function grown(fn)
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  fn()
  local after = collectgarbage("count")
  collectgarbage("restart")
  return after - before
end

local function kb(x) return string.format("%.3f KB", x) end

test("feed alloc: a push of a new key allocates nothing once the pools are warm", function()
  local feed = warmFeed(5)
  local keys, payloads = {}, {}
  for i = 1, 40 do keys[i] = "new" .. i; payloads[i] = { title = "New " .. i } end
  quietAll(feed, function() feed:Push("prime", { title = "Prime" }); F.settle(feed, 60) end)
  local total = 0
  for i = 1, 40 do
    total = total + grown(function() assertEqual(feed:Push(keys[i], payloads[i]), "new") end)
    F.settle(feed, 60)
  end
  assertTrue(total < 0.01, "40 warm pushes allocated " .. kb(total))
end)

test("feed alloc: a merge into a live row allocates nothing once the pools are warm", function()
  local feed = warmFeed(5)
  local payloads = {}
  for i = 1, 40 do payloads[i] = { title = "Merged " .. i } end
  feed:Push("m", { title = "first" })
  quietAll(feed, function() feed:Push("m", { title = "prime" }) end)
  local total = 0
  for i = 1, 40 do
    total = total + grown(function() assertEqual(feed:Push("m", payloads[i]), "merged") end)
  end
  assertTrue(total < 0.01, "40 merges allocated " .. kb(total))
end)

test("feed alloc: 100 ticks with one glowing sticky row allocate nothing", function()
  local feed = warmFeed(3)
  assertEqual(feed:Push("s", { title = "Sticky", highlight = true }, { sticky = true }), "new")
  feed:__Step(1)   -- through the enter
  assertTrue(feed:Stats().awake, "a glowing row keeps the clock for its breath")
  quietAll(feed, function() feed:__Step(0.016) end)
  local total = grown(function()
    for _ = 1, 100 do feed:__Step(0.016) end
  end)
  assertEqual(feed:Stats().live, 1, "the sticky row stays")
  assertTrue(total < 0.01, "100 ticks allocated " .. kb(total))
end)
