-- tests/test_options_header_layout.lua — OptionsHeader minor 2: `O.PageHeader{ layout = ... }`, the
-- page band's AceGUI container.
--
-- options-ui-§14 puts every page-wide control in the band O.PageHeader draws, and through minor 1 the
-- builder was handed a plain Frame, so a library row widget (O.IconChooser, a RenderGrid make), which
-- draws only into an AceGUI container, could not sit there without the host hand-building a
-- SimpleGroup, sizing it, re-flowing it and releasing it. Five hosts carried that bridge, two of them
-- with an in-game bug (AceGUI's pool hands back a hidden SimpleGroup that nothing re-shows). Minor 2
-- takes `spec.layout = "Flow" | "List" | "Fill"` and hands the builder a library-parented, shown,
-- sized, re-flowed SimpleGroup as a third argument, released one render late (G-36 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/, LG-06). A separate suite from
-- test_options_tabs.lua's PageHeader cases, which pin the band and stay as they are.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertNil, T.assertFalse
local Fixture = dofile("tests/fixture_options.lua")

local AceGUI = T.mocks.__libs["AceGUI-3.0"]
local seq = 0

local function bench()
  local O = Fixture.new()
  seq = seq + 1
  local ctx = O.CreatePanel("HeaderLayoutBench" .. seq, "Header layout " .. seq, {})
  return O, ctx
end

--- Run `fn` with every SimpleGroup AceGUI creates handed back HIDDEN, as the client's pool does with
--- a released one, and with its frame's SetParent and SetPoint recorded. The kit's factory never
--- reuses a widget and builds every frame shown, so without this the explicit Show is green against
--- nothing (testing-§12).
local function pooledHidden(fn)
  local create = AceGUI.Create
  AceGUI.Create = function(self, wtype)
    local w = create(self, wtype)
    if wtype == "SimpleGroup" then
      w.frame:Hide()
      local rec = { points = {} }
      w.__geo = rec
      rawset(w.frame, "SetParent", function(_, p) rec.parent = p end)
      rawset(w.frame, "SetPoint", function(_, ...) rec.points[#rec.points + 1] = { ... } end)
      rawset(w.frame, "ClearAllPoints", function() rec.points = {} end)
    end
    return w
  end
  local ok, err = pcall(fn)
  AceGUI.Create = create
  if not ok then error(err, 0) end
end

test("header layout: without layout the builder gets two arguments and no group is made", function()
  -- red under: a group made for every header, which would change every existing host's band.
  local O, ctx = bench()
  local before = #AceGUI.__created
  local n
  local frame, group = O.PageHeader(ctx, { height = 60, build = function(...) n = select("#", ...) end })
  assertTrue(frame ~= nil)
  assertEqual(n, 2, "build(ctx, frame), as at minor 1")
  assertNil(group)
  assertEqual(#AceGUI.__created, before, "no AceGUI widget acquired")
end)

test("header layout: Flow hands a parented, shown, laid-out SimpleGroup as the third argument", function()
  -- red under: OptionsHeader minor 1 (no third argument), or a group left hidden from the pool.
  local O, ctx = bench()
  pooledHidden(function()
    local got
    local frame, group = O.PageHeader(ctx, { height = 60, layout = "Flow",
      build = function(_, f, g) got = { f = f, g = g } end })
    assertTrue(group ~= nil, "the group is returned")
    assertEqual(got.g, group, "and handed to the builder")
    assertEqual(got.f, frame)
    assertEqual(group.type, "SimpleGroup")
    assertEqual(group.layout, "Flow")
    assertTrue(group.frame:IsShown(), "shown even though the pool handed it back hidden")
    assertEqual(group.__geo.parent, frame, "parented to the band's frame")
    assertEqual(#group.__geo.points, 2, "TOPLEFT and BOTTOMRIGHT")
    assertEqual(group.__geo.points[1][1], "TOPLEFT")
    assertEqual(group.__geo.points[2][1], "BOTTOMRIGHT")
    assertTrue((group.layoutCount or 0) >= 1, "laid out after the builder")
    assertEqual(ctx.__headerGroup, group)
  end)
end)

test("header layout: List and Fill are taken, anything else is no layout", function()
  -- red under: only Flow accepted, or a junk value building a group with a junk layout.
  local O, ctx = bench()
  local _, g = O.PageHeader(ctx, { height = 60, layout = "List", build = function() end })
  assertEqual(g.layout, "List")
  _, g = O.PageHeader(ctx, { height = 60, layout = "Fill", build = function() end })
  assertEqual(g.layout, "Fill")
  _, g = O.PageHeader(ctx, { height = 60, layout = "Grid", build = function() end })
  assertNil(g)
end)

test("header layout: the group takes the band frame's width", function()
  -- red under: the group left at no width, which a Flow layout reads as one item per line.
  local O, ctx = bench()
  local frame = O.PageHeader(ctx, { height = 60, build = function() end })
  frame:__setGeom(320, 60)
  local _, group = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  assertEqual(group.width, 320)
end)

test("header layout: an IconChooser drawn into the group lands in it", function()
  -- red under: no container to hand O.IconChooser, the gap this minor closes.
  local O, ctx = bench()
  local handle
  local _, group = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function(c, _, g)
    handle = O.IconChooser(c, { get = function() return nil end, choose = function() end,
      label = "Icon" }, g)
  end })
  assertTrue(handle ~= nil, "the chooser was built")
  assertEqual(group.children[1], handle.label, "its label")
  assertEqual(group.children[2], handle.row, "and its row, in the band's group")
end)

test("header layout: OnSizeChanged re-flows the live group and does nothing on a stale one", function()
  -- red under: no size hook (the band never re-flows), or a stale group's hook still laying out.
  local O, ctx = bench()
  local _, first = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  first.content = first.content or {}
  local n = first.layoutCount or 0
  first.frame:__fire("OnSizeChanged", 280, 60)
  assertEqual(first.layoutCount, n + 1, "re-flowed")
  assertEqual(first.content.width, 280, "the content takes the new width")
  local _, second = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  assertTrue(second ~= first)
  local m = first.layoutCount
  local hook = first.frame:GetScript("OnSizeChanged")
  if hook then hook(first.frame, 300, 60) end
  assertEqual(first.layoutCount, m, "a stale group does nothing")
end)

test("header layout: a re-render releases the previous group one render late, its hook cleared", function()
  -- red under: the group released on the render that replaced it (a widget whose callback started
  -- that render pooled mid-callback), never released, or released with its hook still set.
  local O, ctx = bench()
  local _, g1 = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  local _, g2 = O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  assertFalse(g1.__released == true, "not released by the render that replaced it")
  assertFalse(g1.frame:IsShown(), "but hidden")
  assertTrue(g2.frame:IsShown())
  local _, g3 = O.PageHeader(ctx, { height = 60, build = function() end })
  assertTrue(g1.__released == true, "released one render later")
  assertNil(g1.frame:GetScript("OnSizeChanged"), "its OnSizeChanged cleared")
  assertFalse(g2.__released == true, "the one just replaced waits its turn")
  assertNil(g3)
  O.PageHeader(ctx, { height = 60, build = function() end })
  assertTrue(g2.__released == true)
end)

test("header layout: the band and its divider are the same with or without layout", function()
  -- red under: the group changing the band height or the hairline.
  local O, ctx = bench()
  O.PageHeader(ctx, { height = 60, build = function() end })
  local band, kids = ctx.__bannerHeight, #ctx.__chromeKids
  O.PageHeader(ctx, { height = 60, layout = "Flow", build = function() end })
  assertEqual(ctx.__bannerHeight, band)
  assertEqual(#ctx.__chromeKids, kids)
  assertEqual(ctx.chromeHeight, O.__bannerBand(60))
end)

test("header layout: without AceGUI the band is drawn and the builder gets a nil group", function()
  -- red under: a raise, or no band at all, on a host with no AceGUI.
  local saved = T.mocks.__libs["AceGUI-3.0"]
  T.mocks.__libs["AceGUI-3.0"] = nil
  local ok, err = pcall(function()
    local O, ctx = bench()
    local called, third = false, "unset"
    local frame, group = O.PageHeader(ctx, { height = 60, layout = "Flow",
      build = function(_, _, g) called, third = true, g end })
    assertTrue(frame ~= nil)
    assertTrue(called)
    assertNil(third)
    assertNil(group)
  end)
  T.mocks.__libs["AceGUI-3.0"] = saved
  if not ok then error(err, 0) end
end)

test("header layout: OptionsHeader is at minor 2 or later", function()
  -- red under: the change landing without its bump; hosts feature-detect on this.
  assertTrue(T.options.MODULES.OptionsHeader >= 2)
end)
