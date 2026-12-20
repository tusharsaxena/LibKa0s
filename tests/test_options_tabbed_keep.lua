-- tests/test_options_tabbed_keep.lua — LibKa0s-Options-1.0's kept tabs (OptionsTabbed minor 4,
-- Options minor 42; PL-LK-X1, X-1 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS):
-- opted into with `opts.keep`, a tab click keeps the body it leaves and re-shows a body it kept,
-- refreshing values only, and every other ClearScroll lets the kept bodies go.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local lib = T.options

local bench = dofile("tests/fixture_widgets.lua")("KeepBench").bench
local KEEP = { keep = true }
local ace = T.mocks.__libs["AceGUI-3.0"]

--- AceGUI:Create calls `fn` makes.
local function creates(fn)
  local n0 = #ace.__created
  fn()
  return #ace.__created - n0
end

--- The tab button keyed `key` on ctx's strip.
local function tab(ctx, key)
  for _, b in ipairs(ctx.__tabKids or {}) do
    if b.__ka0sTabTipLabel == key then return b end
  end
  error("no tab " .. tostring(key))
end

local function click(ctx, key) tab(ctx, key):__fire("OnClick") end

--- The widget whose label is `label` in ctx's scroll, or nil.
local function widget(ctx, label)
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
    if w.labelText == label then return w end
  end
end

--- The scroll's own child (a Flow line) that holds the widget labeled `label`: what a tab's body
--- is made of, so what is hidden, kept and released.
local function line(ctx, label)
  for _, top in ipairs(ctx.scroll.children) do
    for _, w in ipairs(Fixture.flatten(top)) do
      if w.labelText == label then return top end
    end
  end
end

test("keep: a schema tab clicked away and back is re-shown, not rebuilt, its values re-read",
function()
  -- red under: OptionsTabbed minor 3, whose click is ClearScroll and a full render.
  local O, rec, ctx = bench()
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, KEEP)
  local alpha, holder = widget(ctx, "Alpha one"), line(ctx, "Alpha one")
  assertEqual(alpha.value, false)

  click(ctx, "Beta")
  assertNil(widget(ctx, "Alpha one"), "the left tab is off the scroll")
  assertFalse(holder.__released and true or false, "and kept, not released")
  assertFalse(holder.frame:IsShown() and true or false, "its frames hidden")

  rec.store.tabAlpha = true    -- a value moved while the tab was away
  ctx.scroll.localstatus.offset = 120   -- and Beta was scrolled
  local made = creates(function() click(ctx, "Alpha") end)
  assertEqual(made, 0, "no widget made on the way back")
  assertTrue(widget(ctx, "Alpha one") == alpha, "the same widget, re-shown")
  assertTrue(holder.frame:IsShown() and true or false, "its frame shown again")
  assertEqual(alpha.value, true, "its value re-read on the way back")
  assertNil(widget(ctx, "Beta one"), "Beta left the scroll in turn")
  assertEqual(ctx.scroll.localstatus.offset, 0, "a re-shown tab starts at the top, as a built one does")
end)

test("keep: the refreshers a re-shown tab brings are the page's again, once", function()
  local O, rec, ctx = bench()
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, KEEP)
  local base = #ctx.refreshers
  for _ = 1, 5 do click(ctx, "Beta"); click(ctx, "Alpha") end
  assertEqual(#ctx.refreshers, base, "no refresher piles up across switches")
  rec.store.tabAlphaTwo = false
  O.RefreshScalars()
  assertEqual(widget(ctx, "Alpha two").value, false, "a scalar refresh reaches the re-shown tab")
end)

test("keep: a ClearScroll outside a tab click releases every kept body", function()
  local O, _, ctx = bench()
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, KEEP)
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  O.ClearScroll(ctx)
  assertTrue(alpha.__released, "the kept Alpha body went back to AceGUI")
  assertNil(ctx.__kept and next(ctx.__kept), "nothing left kept")
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, KEEP)
  local made = creates(function() click(ctx, "Alpha") end)
  assertTrue(made > 0, "Alpha is built again")
end)

test("keep: a structural refresh of a page on screen lets its kept bodies go", function()
  local O, _, ctx = bench()
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, KEEP) end)
  ctx.panel:Show()
  ctx.panel:GetScript("OnShow")()
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  O.RefreshAllPanels()
  assertTrue(alpha.__released, "RefreshAllPanels re-rendered and the kept body was released")
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0, "and Alpha builds afresh")
end)

test("keep: a hidden page a sweep flags keeps its bodies until its next show, which lets them go",
function()
  -- PL-LK-X13: RefreshAllPanels does no work on a hidden page, kept bodies included; the render
  -- its next show owes is a ClearScroll outside a view switch, so nothing kept outlives the sweep.
  local O, _, ctx = bench()
  local drew = 0
  O.SetRenderer(ctx, function(c)
    drew = drew + 1
    O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, KEEP)
  end)
  ctx.panel:Show()
  ctx.panel:GetScript("OnShow")()
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  ctx.panel:Hide()
  O.RefreshAllPanels()
  assertEqual(drew, 1, "the hidden page was not rendered")
  assertFalse(alpha.__released and true or false, "nor its kept body released by the sweep")
  assertTrue(ctx._dirty, "it is flagged")
  ctx.panel:Show()
  ctx.panel:GetScript("OnShow")()
  assertEqual(drew, 2, "its next show renders it once")
  assertTrue(alpha.__released, "and that render let the kept body go")
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0, "so Alpha builds afresh")
end)

test("keep: O.ForgetTabs releases the kept bodies of one page", function()
  local O, _, ctx = bench()
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, KEEP)
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  O.ForgetTabs(ctx)
  assertTrue(alpha.__released)
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0)
  O.ForgetTabs({})   -- a ctx with nothing kept is a no-op
end)

test("keep: off by default, and with opts.keep = false: a click rebuilds, as at minor 3", function()
  local O0, _, ctx0 = bench()
  O0.RenderTabbedSchema(ctx0, "tabbed")
  click(ctx0, "Beta")
  assertNil(ctx0.__kept and next(ctx0.__kept), "nothing kept with no keep")
  assertTrue(creates(function() click(ctx0, "Alpha") end) > 0)

  local O, _, ctx = bench()
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, { keep = false })
  click(ctx, "Beta")
  assertNil(ctx.__kept and next(ctx.__kept), "nothing kept, as at minor 3")
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0)
end)

test("keep: a host tab is not kept unless it, or the render, says keep", function()
  local O, _, ctx = bench()
  local renders = 0
  local custom = { key = "Custom", label = "Custom",
                   render = function(c) renders = renders + 1; O.TextRow(c, "bespoke") end }
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, { tabs = { custom } })
  click(ctx, "Custom"); click(ctx, "Alpha"); click(ctx, "Custom")
  assertEqual(renders, 2, "a host tab renders on every visit by default")

  custom.keep = true
  click(ctx, "Alpha"); click(ctx, "Custom"); click(ctx, "Alpha"); click(ctx, "Custom")
  assertEqual(renders, 3, "keep = true on the tab: built once more, then re-shown")

  local O2, _, ctx2 = bench()
  local n = 0
  local other = { key = "Other", label = "Other", render = function(c) n = n + 1; O2.TextRow(c, "x") end }
  O2.RenderTabbedSchema(ctx2, "tabbed", nil, nil, { tabs = { other }, keep = true })
  click(ctx2, "Other"); click(ctx2, "Alpha"); click(ctx2, "Other")
  assertEqual(n, 1, "opts.keep = true keeps a host tab")
end)

test("keep: with keep, a group's host hooks are drawn once and re-shown with it", function()
  local O, _, ctx = bench()
  local hooked = 0
  local after = { Alpha = function(c) hooked = hooked + 1; O.TextRow(c, "after alpha") end }
  O.RenderTabbedSchema(ctx, "tabbed", after, nil, KEEP)
  click(ctx, "Beta"); click(ctx, "Alpha")
  assertEqual(hooked, 1, "the host vouched: the hook's line came back with the body")
  local texts = {}
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
    if w.type == "Label" then texts[#texts + 1] = tostring(w.text) end
  end
  assertTrue(table.concat(texts, "|"):find("after alpha", 1, true) ~= nil, "and is on the scroll again")
end)

test("keep: a body is rebuilt when the unit, the disable or the width moved", function()
  local O, _, ctx = bench()
  local off = false
  local opts = { keep = true, disabledFor = function() return off end }
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, opts)
  click(ctx, "Beta")
  off = true
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0, "a page now disabled builds anew")
  assertTrue(widget(ctx, "Alpha one").disabled, "drawn disabled")

  click(ctx, "Beta")
  ctx.unit = "target"
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0, "another unit builds anew")
  local alpha = line(ctx, "Alpha one")

  click(ctx, "Beta")
  local f = ctx.scroll.frame
  f.__geomLive, f.__geomW = true, 640
  assertTrue(creates(function() click(ctx, "Alpha") end) > 0, "another width builds anew")
  assertTrue(alpha.__released, "a body that cannot be re-shown is released, not leaked")
end)

test("keep: a host rerender on a tab click keeps too, and O.ViewSwitch keeps a host's own switch",
function()
  local O, _, ctx = bench()
  local opts = { keep = true }
  opts.rerender = function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, opts) end
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, opts)
  click(ctx, "Beta")
  assertEqual(creates(function() click(ctx, "Alpha") end), 0, "the rerender's render re-showed Alpha")

  -- A rail between two pages that share a tab, switched by the host through ViewSwitch.
  local page = "tabbed"
  local O2, _, ctx2 = bench()
  O2.ClearScroll(ctx2); O2.RenderTabbedSchema(ctx2, page, nil, nil, KEEP)
  O2.ViewSwitch(ctx2, function() page = "solo"; O2.ClearScroll(ctx2); O2.RenderTabbedSchema(ctx2, page, nil, nil, KEEP) end)
  assertNil(widget(ctx2, "Alpha one"))
  local made = creates(function()
    O2.ViewSwitch(ctx2, function() page = "tabbed"; O2.ClearScroll(ctx2); O2.RenderTabbedSchema(ctx2, page, nil, nil, KEEP) end)
  end)
  assertEqual(made, 0, "the switch back re-showed the kept Alpha body")
  assertEqual(ctx2.__viewSwitch, nil, "the switch flag does not outlive the switch")
  local ok = pcall(O2.ViewSwitch, ctx2, function() error("boom") end)
  assertFalse(ok, "a raise propagates")
  assertEqual(ctx2.__viewSwitch, nil, "and still clears the flag")
end)

test("keep: a body that drew a secondary strip is not kept", function()
  local O, _, ctx = bench()
  local sub = { key = "Sub", label = "Sub", keep = true, render = function(c)
    local holder = O.AceGUI:Create("SimpleGroup")
    O.EnsureScroll(c):AddChild(holder)
    c.__subTabKids = c.__subTabKids or {}
    c.__subTabKids[#c.__subTabKids + 1] = T.mocks.CreateFrame("Button")
  end }
  O.RenderTabbedSchema(ctx, "tabbed", nil, nil, { tabs = { sub } })
  click(ctx, "Sub"); click(ctx, "Alpha")
  assertTrue(creates(function() click(ctx, "Sub") end) > 0, "a sub-strip's buttons cannot outlive the click")
end)

test("keep: minors", function()
  assertTrue(lib.MODULES.OptionsTabbed >= 4, "OptionsTabbed minor 4 keeps tabs")
  assertTrue(lib.MINOR >= 42, "Options minor 42 asks the tabbed page on ClearScroll")
end)
