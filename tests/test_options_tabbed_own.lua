-- tests/test_options_tabbed_own.lua — LibKa0s-Options-1.0's kept bodies that hold a host's own
-- objects (OptionsTabbed minor 6; FU-LK-KEEP of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS,
-- the owner's C6 for Quick Comms' Groups, Pad and Dial pages).
--
-- `O.KeepOwn(ctx, { onDetach, onReshow, onRelease })` rides with the body being drawn: a switch that
-- takes the body off calls onDetach, a re-show calls onReshow, and every path that lets the body go
-- calls onRelease, once. `O.KeepDefer(ctx)` holds the record open for a host's own later fill:
-- `part(fn)` records what fn adds into the body, `done()` finishes it, and only then is it keepable;
-- a ClearScroll before `done()` lets it go. Each case is red under minor 5, which had neither.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local lib = T.options
local mocks = T.mocks
local W = T.widgets

local bench = dofile("tests/fixture_widgets.lua")("OwnBench").bench
local ace = mocks.__libs["AceGUI-3.0"]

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

--- The labels of the TextRows on the scroll, in order, joined.
local function texts(ctx)
  local out = {}
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
    local t = w.type == "Label" and w.text
    if type(t) == "string" and t:find("^row ") then out[#out + 1] = t end
  end
  return table.concat(out, ",")
end

--- A host tab "Mine" over the bench's Alpha and Beta, drawn through a renderer and shown. `render`
--- is the host tab's; `opts` merges into the render's.
local function page(render, opts)
  local O, rec, ctx = bench()
  local o = { keep = true, tabs = { { key = "Mine", label = "Mine", render = function(c, rows) return render(O, c, rows) end } } }
  for k, v in pairs(opts or {}) do o[k] = v end
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "tabbed", nil, nil, o) end)
  ctx.panel:Show()
  ctx.panel:GetScript("OnShow")()
  return O, rec, ctx
end

--- Hooks that count, under `log[name]`.
local function counting(log)
  log.detach, log.reshow, log.release = log.detach or 0, log.reshow or 0, log.release or 0
  return {
    onDetach  = function() log.detach = log.detach + 1 end,
    onReshow  = function(_, skinChanged) log.reshow = log.reshow + 1; log.skin = skinChanged end,
    onRelease = function() log.release = log.release + 1 end,
  }
end

-- ── the minors ───────────────────────────────────────────────────────────────────────────────

test("own: OptionsTabbed is at minor 6, paired on the shell, with KeepOwn and KeepDefer", function()
  assertEqual(lib.MODULES.OptionsTabbed, 6)
  assertEqual(lib.__tabbedMinor, 6)
  local O = bench()
  assertEqual(type(O.KeepOwn), "function")
  assertEqual(type(O.KeepDefer), "function")
end)

-- ── O.KeepOwn ────────────────────────────────────────────────────────────────────────────────

test("own: outside a recorded draw KeepOwn records nothing and KeepDefer runs parts at once", function()
  local O, _, ctx = bench()
  assertFalse(O.KeepOwn(ctx, { onRelease = function() error("never") end }), "nothing to ride with")
  assertFalse(O.KeepOwn(nil, {}))
  local part, done, recorded = O.KeepDefer(ctx)
  assertFalse(recorded, "no body is being drawn")
  local ran = false
  assertTrue(part(function() ran = true end), "a part runs now")
  assertTrue(ran)
  done(); done()   -- a no-op, twice
end)

test("own: a tab switch detaches, the click back re-shows, and neither releases", function()
  local log = {}
  local seen
  local _, _, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    seen = O.KeepOwn(c, counting(log))
  end)
  click(ctx, "Mine")
  assertTrue(seen, "recorded with the body")
  click(ctx, "Alpha")
  assertEqual(log.detach, 1, "the switch took the body off")
  assertEqual(log.release, 0, "kept, not released")
  assertEqual(creates(function() click(ctx, "Mine") end), 0, "re-shown")
  assertEqual(log.reshow, 1)
  assertFalse(log.skin, "no skin change since it was drawn")
  assertEqual(log.release, 0)
end)

test("own: a re-show after a skin change says so", function()
  local log = {}
  local O, _, ctx = page(function(O, c) O.TextRow(c, "row 1"); O.KeepOwn(c, counting(log)) end)
  click(ctx, "Mine"); click(ctx, "Alpha")
  O.__skinGen = (O.__skinGen or 0) + 1
  click(ctx, "Mine")
  assertEqual(log.reshow, 1)
  assertTrue(log.skin, "onReshow's second argument: the skin changed")
end)

test("own: every path that lets a body go calls onRelease, once", function()
  -- a structural refresh outside a switch: the kept body and the one on screen
  local kept, onScreen = {}, {}
  local which = kept
  local O, _, ctx = page(function(O, c) O.TextRow(c, "row 1"); O.KeepOwn(c, counting(which)) end)
  click(ctx, "Mine"); click(ctx, "Alpha")
  which = onScreen
  click(ctx, "Beta"); click(ctx, "Mine")      -- re-shown: the kept log rides again
  click(ctx, "Alpha")
  O.RefreshAllPanels()
  assertEqual(kept.release, 1, "the kept body let go")
  O.RefreshAllPanels()
  assertEqual(kept.release, 1, "and only once")

  -- the body on screen, cleared outside a switch
  local log = {}
  local O2, _, ctx2 = page(function(O2, c) O2.TextRow(c, "row 1"); O2.KeepOwn(c, counting(log)) end)
  click(ctx2, "Mine")
  O2.RefreshAllPanels()
  assertEqual(log.release, 1, "the shown body went with the clear")

  -- O.ForgetTabs, then a probe that moved
  local log3, n = {}, 1
  local O3, _, ctx3 = page(function(O3, c)
    O3.TextRow(c, "row " .. n); O3.KeepOwn(c, counting(log3)); O3.KeepProbe(c, function() return n end)
  end)
  click(ctx3, "Mine"); click(ctx3, "Alpha")
  O3.ForgetTabs(ctx3)
  assertEqual(log3.release, 1, "ForgetTabs")
  click(ctx3, "Mine"); click(ctx3, "Alpha")
  n = 2
  click(ctx3, "Mine")
  assertEqual(log3.release, 2, "a stale body is released before the tab is drawn anew")
end)

test("own: a body evicted past KEPT_MAX is released", function()
  local subject = 1
  local released = {}
  local O, _, ctx = page(function(O, c)
    local me = subject
    O.TextRow(c, "row " .. me)
    O.KeepOwn(c, { onRelease = function() released[me] = (released[me] or 0) + 1 end })
  end, { keepKey = function() return subject end })
  click(ctx, "Mine")
  for i = 2, 26 do
    subject = i
    O.ViewSwitch(ctx, function() O.RefreshPanel(ctx, true) end)
  end
  assertEqual(released[1], 1, "the oldest subject's objects released with its body")
  assertNil(released[3], "a body still kept is not")
end)

test("own: a body that is not kept (a secondary strip) still releases its objects on the clear", function()
  local log = {}
  local _, _, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    O.KeepOwn(c, counting(log))
    c.__subTabKids = c.__subTabKids or {}
    c.__subTabKids[#c.__subTabKids + 1] = mocks.CreateFrame("Button")
  end)
  click(ctx, "Mine")
  click(ctx, "Alpha")
  assertEqual(log.detach, 0, "never kept")
  assertEqual(log.release, 1, "released with its widgets")
end)

test("own: a raising hook is reported and the others still run", function()
  local log = {}
  local _, rec, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    O.KeepOwn(c, { onDetach = function() error("boom") end })
    O.KeepOwn(c, counting(log))
  end)
  click(ctx, "Mine")
  local n0 = #rec.chat
  click(ctx, "Alpha")
  assertEqual(log.detach, 1, "the second hook ran")
  assertEqual(#rec.chat, n0 + 1, "the raise was reported once")
  assertTrue(rec.chat[#rec.chat]:find("boom", 1, true) ~= nil)
end)

-- ── O.KeepDefer ──────────────────────────────────────────────────────────────────────────────

test("own: a deferred body is kept only after done(), with every part's rows", function()
  local part, done
  local O, _, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    part, done = O.KeepDefer(c)
  end)
  click(ctx, "Mine")
  part(function() O.TextRow(ctx, "row 2") end)
  part(function() O.TextRow(ctx, "row 3") end)
  done()
  click(ctx, "Alpha")
  assertEqual(creates(function() click(ctx, "Mine") end), 0, "re-shown, nothing built")
  assertEqual(texts(ctx), "row 1,row 2,row 3", "the late rows came back with it, in order")
end)

test("own: a part lands under the body, above what the host put on the scroll after the render", function()
  local part, done
  local O, _, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    part, done = O.KeepDefer(c)
  end)
  click(ctx, "Mine")
  O.TextRow(ctx, "row tail")                 -- a host's own line, after the render returned
  part(function() O.TextRow(ctx, "row 2") end)
  assertEqual(texts(ctx), "row 1,row 2,row tail")
  done()
  click(ctx, "Alpha")
  click(ctx, "Mine")
  assertEqual(texts(ctx), "row 1,row 2", "the tail was never the body's")
end)

test("own: a ClearScroll before done() lets the body go; a later part draws nothing", function()
  local part, done
  local log = {}
  local O, _, ctx = page(function(O, c)
    O.TextRow(c, "row 1")
    O.KeepOwn(c, counting(log))
    part, done = O.KeepDefer(c)
  end)
  click(ctx, "Mine")
  part(function() O.TextRow(ctx, "row 2") end)
  click(ctx, "Alpha")                         -- a switch while the fill is still running
  assertEqual(log.release, 1, "not kept: released")
  assertEqual(log.detach, 0)
  assertFalse(part(function() O.TextRow(ctx, "row 3") end), "a part after the clear refuses")
  done()
  assertTrue(creates(function() click(ctx, "Mine") end) > 0, "drawn anew")
end)

test("own: parts and done() inside the draw itself record once and finish at the render's end", function()
  local _, _, ctx = page(function(O, c)
    local part, done, recorded = O.KeepDefer(c)
    assertTrue(recorded)
    O.TextRow(c, "row 1")
    part(function() O.TextRow(c, "row 2") end)
    done()
  end)
  click(ctx, "Mine")
  click(ctx, "Alpha")
  assertEqual(creates(function() click(ctx, "Mine") end), 0)
  assertEqual(texts(ctx), "row 1,row 2", "no row twice")
end)

test("own: a raising part puts the tail back and propagates", function()
  local part, done
  local O, _, ctx = page(function(O, c) O.TextRow(c, "row 1"); part, done = O.KeepDefer(c) end)
  click(ctx, "Mine")
  O.TextRow(ctx, "row tail")
  local ok = pcall(part, function() O.TextRow(ctx, "row 2"); error("boom") end)
  assertFalse(ok)
  assertEqual(texts(ctx), "row 1,row 2,row tail", "the tail is still last")
  done()
end)

-- ── the whole case: a reorder controller and a stepped fill ──────────────────────────────────

--- Quick Comms' Groups page, as it moves onto kept bodies: a pooled reorder list on an AceGUI
--- holder (made at draw, destroyed when the body is let go), and its other rows drawn later in
--- parts by the host's own timer.
local function groupsPage(data, log)
  local list
  local O, rec, ctx = page(function(O, c)
    local holder = O.AceGUI:Create("SimpleGroup")
    O.EnsureScroll(c):AddChild(holder)
    local rl = W.ReorderPool(holder.frame, {
      stride = 30, count = function() return #data end,
      create = function(row) row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
      bind = function(row, i) row.label:SetText(data[i]); return { ghostText = data[i] } end,
      onMove = function(from, to)
        local v = table.remove(data, from); table.insert(data, to, v)
        log.moves = log.moves + 1
      end,
    })
    list = rl
    log.lists = log.lists + 1
    O.KeepOwn(c, {
      onReshow = function(_, skinChanged) if skinChanged then rl:Restyle() end; rl:Refresh() end,
      onRelease = function() rl:Destroy(); log.destroyed = log.destroyed + 1 end,
    })
    local part, done = O.KeepDefer(c)
    O.TextRow(c, "row 1")
    mocks.C_Timer.After(0, function()
      part(function() O.TextRow(c, "row 2") end)
      mocks.C_Timer.After(0, function() part(function() O.TextRow(c, "row 3") end); done() end)
    end)
  end, { keepKey = function() return "groups" end })
  return O, rec, ctx, function() return list end
end

local function drain()
  for _ = 1, 20 do if mocks.__fireTimers() == 0 then return end end
end

local function dragDown(rl, from, n)
  local handle = rl:RowFor(from).handle
  mocks.setMouseDown("LeftButton", true)
  mocks.setCursor(0, 1000)
  handle:__fire("OnMouseDown")
  mocks.setCursor(0, 1000 - n * 30)
  W.__DragGhost:__fire("OnUpdate", 0.1)
  mocks.setMouseDown("LeftButton", false)
  W.__DragGhost:__fire("OnUpdate", 0.1)
end

test("own: a page with a reorder list and a stepped fill survives a tab, skin and profile switch", function()
  local data = { "a", "b", "c" }
  local log = { moves = 0, lists = 0, destroyed = 0 }
  local O, _, ctx, list = groupsPage(data, log)
  click(ctx, "Mine")
  drain()
  local rl = list()
  assertEqual(texts(ctx), "row 1,row 2,row 3", "the fill landed")

  click(ctx, "Alpha")
  assertEqual(creates(function() click(ctx, "Mine") end), 0, "a tab switch: re-shown")
  assertTrue(list() == rl, "the same list, not a second")
  assertEqual(texts(ctx), "row 1,row 2,row 3")

  click(ctx, "Alpha")
  O.__skinGen = (O.__skinGen or 0) + 1
  assertEqual(creates(function() click(ctx, "Mine") end), 0, "a skin switch: re-shown")

  assertEqual(creates(function() O.ViewSwitch(nil, O.RefreshAllPanels) end), 0, "a profile change: re-shown")
  assertEqual(log.lists, 1, "one list for the whole session")
  assertEqual(log.destroyed, 0)

  dragDown(rl, 1, 2)
  assertEqual(log.moves, 1, "its handles still drag after the re-shows")
  assertEqual(table.concat(data, ","), "b,c,a")

  O.RefreshAllPanels()                      -- a structural refresh: the body goes
  assertEqual(log.destroyed, 1, "the list destroyed with its body, once")
  drain()
end)
