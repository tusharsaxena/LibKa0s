-- tests/test_feed_opacity.lua -- LibKa0s-Feed-1.0 shell minor 6 and FeedModel minor 10: the feed's
-- opacity, settings coverage SC-3 of docs/settings-coverage/2026-12-24/, which the owner ruled in on
-- 2026-12-24 (item PIL-BLD-LK of Ka0sAddonsCommonTasks docs/2026-12-24-SETTINGS_RELEASE/).
--
-- `layout.alpha` (clamped to ALPHA_MIN .. ALPHA_MAX, 1 when it is no finite number) is the whole
-- feed's opacity, set on the container when it anchors: on the build and on every Refresh. The rows'
-- own enter, fade and drop alphas run inside it, so it never touches a row. The default is today's
-- draw (options-ui-§26). The bench is tests/fixture_feed.lua, whose frames record their alpha.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local F = dofile("tests/fixture_feed.lua")

local function near(a, b, msg)
  assertTrue(type(a) == "number" and math.abs(a - b) < 1e-9, (msg or "") .. ": got " .. tostring(a) .. ", want " .. b)
end

test("feed opacity: the shell is at minor 6 and the model at minor 10, with the range published", function()
  local _, Feed = F.env()
  -- red under: shell minor 5, model minor 9
  assertEqual(Feed.MINOR, 6)
  assertEqual(Feed.MODULES.FeedModel, 10)
  assertEqual(Feed.ALPHA_MIN, 0.1)
  assertEqual(Feed.ALPHA_MAX, 1)
end)

test("feed opacity: an empty layout snapshots alpha 1, today's draw", function()
  local _, Feed = F.env()
  assertEqual(Feed.__model.Snapshot({}).layout.alpha, 1)
end)

test("feed opacity: layout.alpha clamps to 10% .. 100%, and anything that is no finite number is 1", function()
  local _, Feed = F.env()
  local M = Feed.__model
  local function snap(a) return M.Snapshot({ layout = { alpha = a } }).layout.alpha end
  near(snap(0.5), 0.5, "in range")
  near(snap(0), 0.1, "under the floor")
  near(snap(3), 1, "over the ceiling")
  assertEqual(snap("half"), 1)
  assertEqual(snap(0 / 0), 1, "NaN")
  assertEqual(snap(math.huge), 1)
end)

test("feed opacity: with no layout.alpha the container is fully opaque", function()
  local feed = F.feed()
  F.push(feed, "a")
  assertEqual(feed:Frame():GetAlpha(), 1)
end)

test("feed opacity: layout.alpha reaches the container on the build, and a Refresh re-reads it", function()
  local L = { alpha = 0.6 }
  local feed = F.feed({ layout = function() return L end })
  F.push(feed, "a")
  local c = feed:Frame()
  -- red under: Feed shell minor 5 (the container never takes an alpha)
  near(c:GetAlpha(), 0.6, "on the build")
  L = { alpha = 0.3 }
  feed:Refresh()
  near(c:GetAlpha(), 0.3, "after Refresh")
  L = {}
  feed:Refresh()
  assertEqual(c:GetAlpha(), 1, "back to the default")
end)

test("feed opacity: the rows' own alphas are untouched by the feed's", function()
  local feed = F.feed({ layout = { alpha = 0.4 } })
  F.push(feed, "a")
  F.settle(feed, 0.5)
  local row = F.row(feed, "a")
  near(row:GetAlpha(), 1, "a held row is at its full alpha inside the container's")
end)

-- == the edit chrome keeps full opacity (PBR-LK-2, FeedInput minor 4) ===========================

--- The container's children: its drag handle (the child with ApplyWidth) and its strips, by kind.
local function chromeOf(feed)
  local handle, strips = nil, {}
  for _, f in ipairs({ feed:Frame():GetChildren() }) do
    if type(rawget(f, "ApplyWidth")) == "function" then handle = f end
    local kind = rawget(f, "kind")
    if kind == "test" or kind == "sim" then strips[kind] = f end
  end
  return handle, strips
end

test("feed opacity: FeedInput is at minor 4", function()
  local _, Feed = F.env()
  -- red under: FeedInput minor 3
  assertEqual(Feed.MODULES.FeedInput, 4)
end)

test("feed opacity: at 10% the drag handle and the test and sim strips ignore the container's alpha", function()
  -- Each frame records the flag itself: the universal frame answers IsIgnoringParentAlpha with
  -- itself, which would make the assertions vacuous.
  local function before(m)
    local create = m.CreateFrame
    m.CreateFrame = function(...)
      local f = create(...)
      rawset(f, "SetIgnoreParentAlpha", function(self, b) rawset(self, "__ignoreParentAlpha", b and true or false) end)
      return f
    end
  end
  local feed = F.feed({ strings = { HANDLE = "Move" }, layout = { alpha = 0.1 } }, { widgets = true, before = before })
  feed:SetStrip("test", "Test mode")
  F.push(feed, "a")
  feed:SetStrip("sim", "Simulation")
  feed:SetLocked(false)
  near(feed:Frame():GetAlpha(), 0.1, "the feed itself is at 10%")
  local handle, strips = chromeOf(feed)
  assertTrue(handle ~= nil and strips.test ~= nil and strips.sim ~= nil, "the handle and both strips are built")
  -- red under: FeedInput minor 3 (the chrome inherits the feed's opacity, frame-layering-§2)
  assertTrue(rawget(handle, "__ignoreParentAlpha") == true, "the drag handle draws at full opacity")
  assertTrue(rawget(strips.test, "__ignoreParentAlpha") == true, "the test strip draws at full opacity")
  assertTrue(rawget(strips.sim, "__ignoreParentAlpha") == true, "the sim strip draws at full opacity")
end)
