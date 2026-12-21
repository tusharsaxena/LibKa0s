-- tests/test_options_tabbed_switch.lua — LibKa0s-Options-1.0's kept tab bodies across every switch
-- (OptionsTabbed minor 5, Options minor 43, OptionsNav minor 8, OptionsScroll minor 15; LibKa0s#160,
-- IR-LK-160 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140). A kept body survives a rail,
-- section, profile, skin and unit switch, each re-shown body refreshed by its own refreshers (and
-- painted again after a skin change) rather than rebuilt; a body whose rows or probes moved, or that
-- read the skin itself, is built anew. Each case is red under OptionsTabbed minor 4 / Options 42,
-- where every structural refresh let every kept body go.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local lib = T.options

local bench = dofile("tests/fixture_widgets.lua")("SwitchBench").bench
local KEEP = { keep = true }
local ace = T.mocks.__libs["AceGUI-3.0"]

local function creates(fn)
  local n0 = #ace.__created
  fn()
  return #ace.__created - n0
end

local function tab(ctx, key)
  for _, b in ipairs(ctx.__tabKids or {}) do
    if b.__ka0sTabTipLabel == key then return b end
  end
  error("no tab " .. tostring(key))
end

local function click(ctx, key) tab(ctx, key):__fire("OnClick") end

local function widget(ctx, label)
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
    if w.labelText == label then return w end
  end
end

--- The scroll's own child (a Flow line) holding the widget labeled `label`: what a body is made of,
--- so what is kept and released.
local function line(ctx, label)
  for _, top in ipairs(ctx.scroll.children) do
    for _, w in ipairs(Fixture.flatten(top)) do
      if w.labelText == label then return top end
    end
  end
end

--- A page drawn through a renderer (ClearScroll + the tabbed page), shown. `opts` is the render's.
local function shownPage(opts, extra)
  local O, rec, ctx = bench(extra)
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, opts) end)
  ctx.panel:Show()
  ctx.panel:GetScript("OnShow")()
  return O, rec, ctx
end

-- ── the profile switch (a host's refresh, under O.ViewSwitch(nil, ...)) ─────────────────────

test("switch: a profile switch keeps the bodies, the one on screen re-shown with new values", function()
  local O, rec, ctx = shownPage(KEEP)
  click(ctx, "Beta"); click(ctx, "Alpha")
  local alpha = widget(ctx, "Alpha one")
  click(ctx, "Beta")
  local beta0 = widget(ctx, "Beta one")
  click(ctx, "Alpha")
  rec.store.tabAlpha, rec.store.tabBeta = true, true   -- the new profile's values
  local made = creates(function() O.ViewSwitch(nil, O.RefreshAllPanels) end)
  assertEqual(made, 0, "nothing built: the page re-rendered inside the switch")
  assertTrue(widget(ctx, "Alpha one") == alpha, "the body on screen is the same widgets")
  assertEqual(alpha.value, true, "its refresher read the new profile")
  assertEqual(creates(function() click(ctx, "Beta") end), 0, "Beta survived the switch, kept")
  assertTrue(widget(ctx, "Beta one") == beta0, "the same Beta")
  assertEqual(beta0.value, true, "refreshed on its re-show")
end)

test("switch: a hidden page flagged inside a switch draws as one on its next show", function()
  local O, rec, ctx = shownPage(KEEP)
  local alpha = widget(ctx, "Alpha one")
  ctx.panel:Hide()
  rec.store.tabAlpha = true
  O.ViewSwitch(O.RefreshAllPanels)   -- the ctx-less short form
  assertTrue(ctx._dirty, "flagged, not drawn")
  ctx.panel:Show()
  assertEqual(creates(function() ctx.panel:GetScript("OnShow")() end), 0, "its show re-shows the kept tab")
  assertTrue(widget(ctx, "Alpha one") == alpha)
  assertEqual(alpha.value, true)
end)

test("switch: a hidden page flagged outside a switch too draws hard, letting its bodies go", function()
  local O, _, ctx = shownPage(KEEP)
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")                   -- Alpha kept
  ctx.panel:Hide()
  O.ViewSwitch(nil, O.RefreshAllPanels)
  O.RefreshAllPanels()                 -- a shape change while hidden: the hard mark wins
  ctx.panel:Show()
  assertTrue(creates(function() ctx.panel:GetScript("OnShow")() end) > 0, "built anew")
  assertTrue(alpha.__released, "the kept body went back to AceGUI")
  ctx.panel:Hide()
  O.ViewSwitch(nil, O.RefreshAllPanels)
  ctx.panel:Show()
  assertEqual(creates(function() ctx.panel:GetScript("OnShow")() end), 0, "and the hard mark does not stick")
end)

test("switch: a structural refresh outside a switch still lets every kept body go", function()
  local O, _, ctx = shownPage(KEEP)
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  O.RefreshAllPanels()
  assertTrue(alpha.__released, "as at minor 4: a shape change rebuilds")
end)

-- ── the unit switch, and a host's own subject (opts.keepKey) ────────────────────────────────

test("switch: a unit switch keeps each unit's body, and switching back re-shows it", function()
  local O, _, ctx = shownPage(KEEP)
  local mine, holder = widget(ctx, "Alpha one"), line(ctx, "Alpha one")
  assertTrue(creates(function() O.ViewSwitch(nil, function() ctx.unit = "target"; O.RefreshAllPanels() end) end) > 0,
    "another unit's body is built")
  assertFalse(holder.__released and true or false, "the player's is kept")
  assertEqual(creates(function() O.ViewSwitch(nil, function() ctx.unit = nil; O.RefreshAllPanels() end) end), 0,
    "back to the player: re-shown")
  assertTrue(widget(ctx, "Alpha one") == mine)
end)

test("switch: opts.keepKey keys a body by the host's subject", function()
  local subject = "one"
  local opts = { keep = true, keepKey = function() return subject end }
  local O, _, ctx = shownPage(opts)
  local first = widget(ctx, "Alpha one")
  subject = "two"
  assertTrue(creates(function() O.ViewSwitch(ctx, function() O.RefreshPanel(ctx, true) end) end) > 0,
    "another subject builds its own body")
  subject = "one"
  assertEqual(creates(function() O.ViewSwitch(ctx, function() O.RefreshPanel(ctx, true) end) end), 0)
  assertTrue(widget(ctx, "Alpha one") == first, "the first subject's body comes back")
end)

test("switch: a page keeps at most KEPT_MAX bodies, the least recently left released first", function()
  -- red before IR-LK-REV: every subject's body stayed kept for the session, out of AceGUI's pool
  local MAX = 24
  local subject = 1
  local opts = { keep = true, keepKey = function() return subject end }
  local O, _, ctx = shownPage(opts)
  local first = line(ctx, "Alpha one")
  for i = 2, MAX + 6 do
    subject = i
    O.ViewSwitch(ctx, function() O.RefreshPanel(ctx, true) end)
  end
  local n = 0
  for _ in pairs(ctx.__kept or {}) do n = n + 1 end
  assertEqual(n, MAX, "the cache holds MAX bodies")
  assertTrue(first.__released, "the oldest subject's body went back to AceGUI")
  subject = MAX + 5
  assertEqual(creates(function() O.ViewSwitch(ctx, function() O.RefreshPanel(ctx, true) end) end), 0,
    "a recent subject is still re-shown")
end)

-- ── the rail and O.SelectTab (library switches) ─────────────────────────────────────────────

test("switch: a nav rail click is a view switch, so a section clicked back is re-shown", function()
  local O, _, ctx = bench()
  local section = "tabbed"
  O.SetRenderer(ctx, function(c)
    O.ClearScroll(c)
    O.NavRail(c, { entries = { { key = "tabbed", label = "Tabbed" }, { key = "solo", label = "Solo" } },
      value = section, onSelect = function(key) section = key; O.RefreshPanel(c, true) end })
    O.RenderTabbedSchema(c, section, nil, nil, KEEP)
  end)
  ctx.panel:Show(); ctx.panel:GetScript("OnShow")()
  local alpha, holder = widget(ctx, "Alpha one"), line(ctx, "Alpha one")
  ctx.__railKids[2]:GetScript("OnClick")()
  assertEqual(section, "solo")
  assertTrue(widget(ctx, "Solo one") ~= nil, "the other section drew")
  assertFalse(holder.__released and true or false, "the section left is kept")
  assertEqual(creates(function() ctx.__railKids[1]:GetScript("OnClick")() end), 0, "clicked back: re-shown")
  assertTrue(widget(ctx, "Alpha one") == alpha)
  assertNil(ctx.__viewSwitch, "the rail's switch does not outlive the click")
end)

test("switch: O.SelectTab keeps the tab it leaves", function()
  local O, _, ctx = shownPage(KEEP)
  ctx.pageKey = "tabbed"
  local alpha = line(ctx, "Alpha one")
  assertTrue(O.SelectTab("tabbed", "Beta"))
  assertFalse(alpha.__released and true or false, "Alpha kept")
  assertEqual(creates(function() O.SelectTab("tabbed", "Alpha") end), 0, "and re-shown")
end)

-- ── what makes a kept body stale ─────────────────────────────────────────────────────────────

test("switch: a body whose rows changed is built anew, the stale one released", function()
  local extra = {}
  local O, rec, ctx = shownPage(KEEP, extra)
  local alpha = line(ctx, "Alpha one")
  click(ctx, "Beta")
  rec.byPath.tabAlpha.label = "Alpha renamed"   -- what the next profile's schema draws
  assertTrue(creates(function() O.ViewSwitch(nil, O.RefreshAllPanels); click(ctx, "Alpha") end) > 0)
  assertTrue(alpha.__released, "the stale body went back")
  assertTrue(widget(ctx, "Alpha renamed") ~= nil)
end)

test("switch: a probe that answers otherwise rebuilds; the id list takes one of its own", function()
  local O, _, ctx = bench()
  local list = { { id = 1, enabled = true } }
  local idTab = { key = "Ids", label = "Ids", render = function(c)
    O.IdList(c, { kind = "item", entries = function() return list end, onAdd = function() end })
  end }
  local opts = { keep = true, tabs = { idTab } }
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, opts) end)
  ctx.panel:Show(); ctx.panel:GetScript("OnShow")()
  click(ctx, "Ids"); click(ctx, "Alpha")
  assertEqual(creates(function() click(ctx, "Ids") end), 0, "an unchanged list is re-shown")
  click(ctx, "Alpha")
  list[1].enabled = false                       -- another profile's toggle
  assertTrue(creates(function() O.ViewSwitch(nil, O.RefreshAllPanels); click(ctx, "Ids") end) > 0,
    "a list whose entries moved is drawn again")

  local O2, _, ctx2 = bench()
  local n = 1
  local host = { key = "Mine", label = "Mine", keep = true, render = function(c)
    O2.TextRow(c, "count " .. n)
    O2.KeepProbe(c, function() return n end)
  end }
  O2.RenderTabbedSchema(ctx2, "tabbed", nil, nil, { tabs = { host } })
  click(ctx2, "Mine"); click(ctx2, "Alpha")
  n = 2
  assertTrue(creates(function() click(ctx2, "Mine") end) > 0, "a host probe that moved rebuilds")
  O2.KeepProbe(ctx2, function() return 1 end)   -- outside a recorded draw: a no-op
  O2.KeepProbe(nil, nil)
end)

test("switch: after a skin change a kept body is painted again, unless it read the skin itself", function()
  local O, _, ctx = shownPage(KEEP)
  click(ctx, "Beta"); click(ctx, "Alpha")
  local Skin = T.mocks.LibStub("LibKa0s-Skin-1.0")
  local painted, real = 0, Skin.PaintAceTree
  Skin.PaintAceTree = function() painted = painted + 1; return 0 end
  ctx.__descriptorOwner = nil
  O.__skinGen = (O.__skinGen or 0) + 1          -- what OptionsScroll's OnLooksChanged counts
  local ok, err = pcall(function()
    assertEqual(creates(function() click(ctx, "Beta") end), 0, "re-shown after the change")
  end)
  Skin.PaintAceTree = real
  if not ok then error(err, 0) end
  -- The fixture host names no addonName, so the repaint has no owner to paint for: none asked.
  assertEqual(painted, 0, "no owner, no paint")

  local O2, _, ctx2 = bench()
  local reads = { key = "Reads", label = "Reads", keep = true, render = function(c)
    if O2.__chromeAway then O2.__chromeAway() end   -- a note's tint, an id list's marks
    O2.TextRow(c, "tinted")
  end }
  O2.RenderTabbedSchema(ctx2, "tabbed", nil, nil, { tabs = { reads } })
  click(ctx2, "Reads"); click(ctx2, "Alpha")
  assertEqual(creates(function() click(ctx2, "Reads") end), 0, "no skin change: re-shown")
  click(ctx2, "Alpha")
  O2.__skinGen = (O2.__skinGen or 0) + 1
  assertTrue(creates(function() click(ctx2, "Reads") end) > 0, "a body that read the skin is built anew")
end)

test("switch: a real skin change re-renders as a switch, kept rows painted in the new skin", function()
  -- Through LibKa0s-Skin-1.0 and SkinAce on the paint recorder: OptionsScroll's OnLooksChanged
  -- listener, its deferred re-render and the kept body's repaint, end to end.
  local A = dofile("tests/fixture_skin_ace.lua")
  local F = dofile("tests/fixture_skin_paint.lua")
  local m, Skin, olib = A.env()
  F.owner(Skin, A.OWNER, "ka0s")
  local store = {}
  local rows = {
    { path = "a1", page = "p", group = "A", type = "bool", label = "A one", default = false },
    { path = "b1", page = "p", group = "B", type = "number", label = "B one", default = 5, min = 0, max = 10, step = 1 },
  }
  local O = olib:New({
    parentTitle = "Switch Host", mainPanelName = "SwitchSkinMain", addonName = A.OWNER, print = function() end,
    get = function(path) return store[path] end, set = function(path, v) store[path] = v end,
    applyDefault = function() end, allRows = function() return rows end,
    rowsForPage = function() return rows end,
  })
  local ctx = O.CreatePanel("SwitchSkinPage", "Switch skin", {})
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "p", nil, nil, { keep = true }) end)
  ctx.panel:Show()
  ctx.panel:__fire("OnShow")
  local function find(label)
    for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
      if w.labelText == label then return w end
      local fs = w.type == "CheckBox" and w.text
      if fs and fs.GetText and fs:GetText() == label then return w end
    end
  end
  local function clickTab(key)
    for _, b in ipairs(ctx.__tabKids or {}) do
      if b.__ka0sTabTipLabel == key then return b:GetScript("OnClick")(b) end
    end
    error("no tab " .. key)
  end
  local a = find("A one")
  assertTrue(a ~= nil, "A drawn")
  clickTab("B"); clickTab("A")
  local created = m.__libs["AceGUI-3.0"].__created
  local n0 = created and #created or 0
  Skin:SetChoice(A.OWNER, "ka0s", "obsidian")
  m.__fireTimers()
  assertTrue(find("A one") == a, "the body on screen survived the skin change")
  clickTab("B")
  local b = find("B one")
  assertTrue(b ~= nil, "B re-shown")
  local tokens = Skin:ResolveSkin("obsidian")
  assertEqual(F.rgba({ b.slider:GetBackdropColor() }), F.rgba(tokens["slider.track"]), "the kept B row wears the new skin")
  local body = tokens["text.body"]
  assertEqual(F.rgba({ b.label:GetTextColor() }), F.rgba({ body[1], body[2], body[3], 1 }))
  if created then assertEqual(#created - n0, 0, "and nothing was built") end
end)

-- ── O.ViewSwitch with no ctx ────────────────────────────────────────────────────────────────

test("switch: O.ViewSwitch(nil, fn) holds for every page and clears, a raise included", function()
  local O, _, ctx = bench()
  local seen
  O.ViewSwitch(nil, function(...) seen = select("#", ...) end)
  assertEqual(seen, 0, "fn is called with no argument")
  assertNil(O.__viewSwitchAll, "the flag is gone after")
  local ok = pcall(O.ViewSwitch, nil, function() error("boom") end)
  assertFalse(ok, "a raise propagates")
  assertNil(O.__viewSwitchAll, "and still clears the flag")
  O.ViewSwitch(nil, function() O.ViewSwitch(nil, function() assertTrue(O.__inViewSwitch(ctx)) end) end)
  assertNil(O.__viewSwitchAll, "nested switches unwind")
  O.ViewSwitch(nil, nil)   -- nothing to run: a no-op
  O.ViewSwitch(42, function() error("not run") end)
end)

test("switch: minors", function()
  assertTrue(lib.MODULES.OptionsTabbed >= 5, "OptionsTabbed minor 5 keeps bodies across switches")
  assertTrue(lib.MINOR >= 43, "Options minor 43 draws a switch-flagged page as one")
  assertTrue(lib.MODULES.OptionsNav >= 8, "OptionsNav minor 8 runs a rail click as a switch")
  assertTrue(lib.MODULES.OptionsScroll >= 15, "OptionsScroll minor 15 runs a skin change as a switch")
end)
