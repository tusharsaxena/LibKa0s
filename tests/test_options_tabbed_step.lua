-- tests/test_options_tabbed_step.lua — LibKa0s-Options-1.0's first visit to a tab, drawn above the
-- fold and the rest stepped (OptionsTabbed minor 5, OptionsFlow minor 5; LibKa0s#160, IR-LK-160 of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140). The rows that fill the viewport land in the
-- click's frame; the rest a step a frame, each step first to the viewport under the scroll position;
-- a part ends only at a line boundary, so the page drawn in steps is the page drawn whole; any clear
-- stops it, and a body still stepping is never kept. Red under OptionsTabbed minor 4, which drew a
-- first visit whole in the click's frame.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local lib = T.options
local ace = T.mocks.__libs["AceGUI-3.0"]

local BIG = 80      -- rows on the big tab, ten to a subsection
local VIEW = 240    -- the viewport's height in the cases that give one
local CHILD = 24    -- OptionsTabbed's per-child estimate where the client measures nothing

--- A host whose page "big" has a Big tab of BIG checkboxes and a Small tab of two.
local seq = 0
local function bench(extraRows)
  local rows, store = {}, {}
  for i = 1, BIG do
    rows[#rows + 1] = { path = "big" .. i, page = "big", group = "Big", type = "bool",
      label = "Big " .. i, default = false, subgroup = "Block " .. math.floor((i - 1) / 10 + 1) }
  end
  rows[#rows + 1] = { path = "small1", page = "big", group = "Small", type = "bool", label = "Small 1", default = false }
  rows[#rows + 1] = { path = "small2", page = "big", group = "Small", type = "bool", label = "Small 2", default = false }
  for _, r in ipairs(extraRows or {}) do rows[#rows + 1] = r end
  for _, r in ipairs(rows) do store[r.path] = r.default end
  local O, rec = Fixture.new({
    get = function(path) return store[path] end, set = function(path, v) store[path] = v end,
    allRows = function() return rows end,
    rowsForPage = function(pageKey)
      local out = {}
      for _, r in ipairs(rows) do if r.page == pageKey then out[#out + 1] = r end end
      return out
    end,
  })
  seq = seq + 1
  local ctx = O.CreatePanel("StepBench" .. seq, "Step " .. seq, {})
  return O, rec, ctx, store
end

--- Give ctx's scroll a viewport of `h` px (the client's always has one; the kit's reads 0).
local function viewport(O, ctx, h)
  local f = O.EnsureScroll(ctx).frame
  f.GetHeight = function() return h end
end

local function labels(ctx)
  local out = {}
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do
    if w.type == "CheckBox" and w.labelText then out[#out + 1] = w.labelText end
  end
  return out
end

local function count(ctx, prefix)
  local n = 0
  for _, l in ipairs(labels(ctx)) do if l:sub(1, #prefix) == prefix then n = n + 1 end end
  return n
end

--- Each Flow line's labels, joined: the page's shape, line by line.
local function shape(ctx)
  local out = {}
  for _, row in ipairs(Fixture.flowRows(ctx.scroll)) do
    local names = {}
    for _, w in ipairs(row.children) do names[#names + 1] = tostring(w.labelText or w.text or w.type) end
    out[#out + 1] = table.concat(names, "+")
  end
  return table.concat(out, " | ")
end

local function finish(O, ctx)
  for _ = 1, 100 do if O.__tabStep(ctx, 5) then return end end
  error("the first visit never finished")
end

local function tab(ctx, key)
  for _, b in ipairs(ctx.__tabKids or {}) do
    if b.__ka0sTabTipLabel == key then return b end
  end
  error("no tab " .. tostring(key))
end
local function click(ctx, key) tab(ctx, key):__fire("OnClick") end

local function creates(fn)
  local n0 = #ace.__created
  fn()
  return #ace.__created - n0
end

-- ── above the fold, then the rest ───────────────────────────────────────────────────────────

test("step: with no viewport height the tab is drawn whole, as at minor 4", function()
  local O, _, ctx = bench()
  O.RenderTabbedSchema(ctx, "big")
  assertEqual(count(ctx, "Big "), BIG, "every row in the call")
  assertNil(ctx.__tabJob, "nothing left to step")
end)

test("step: a first visit draws above the fold in its frame and steps the rest, in order", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  local after = 0
  O.RenderTabbedSchema(ctx, "big", { Big = function(c) after = after + 1; O.TextRow(c, "after big") end })
  local first = count(ctx, "Big ")
  assertTrue(first > 0 and first < BIG, "only the rows above the fold (" .. first .. ")")
  assertTrue(#ctx.scroll.children * CHILD >= VIEW, "and they fill the viewport")
  assertTrue(ctx.__tabJob ~= nil, "the rest is pending")
  assertEqual(after, 0, "the group's afterGroup line waits for its last row")
  finish(O, ctx)
  assertEqual(count(ctx, "Big "), BIG, "every row landed")
  local want = {}
  for i = 1, BIG do want[i] = "Big " .. i end
  assertEqual(table.concat(labels(ctx), ","), table.concat(want, ","), "in declaration order")
  assertEqual(after, 1, "the afterGroup hook ran once, with the last row")
  local last = ctx.scroll.children[#ctx.scroll.children]
  assertEqual(last.text, "after big", "and its line is last")
  assertNil(ctx.__tabJob)
end)

test("step: the stepper draws the rest a frame at a time on its own", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big")
  assertTrue(count(ctx, "Big ") < BIG)
  for _ = 1, 50 do if T.mocks.__fireTimers() == 0 then break end end
  assertEqual(count(ctx, "Big "), BIG, "the timers drew every row")
  assertEqual(ctx.__tabStepper:State(), "done")
end)

test("step: a page drawn in steps is the page drawn whole, line for line", function()
  local extra = {
    { path = "x1", page = "big", group = "Big", subgroup = "Block 4", type = "bool", label = "Solo", solo = true, default = false },
    { path = "x2", page = "big", group = "Big", subgroup = "Block 4", type = "bool", label = "Wide", wide = true, default = false },
    { path = "x3", page = "big", group = "Big", subgroup = "Block 4", type = "bool", label = "Odd", default = false },
  }
  local O1, _, whole = bench(extra)
  O1.RenderTabbedSchema(whole, "big", nil, nil, { step = false })
  for _, h in ipairs({ 60, VIEW, 500 }) do
    local O2, _, stepped = bench(extra)
    viewport(O2, stepped, h)
    O2.RenderTabbedSchema(stepped, "big")
    finish(O2, stepped)
    assertEqual(shape(stepped), shape(whole), "viewport " .. h .. ": the same lines, no pair split")
  end
end)

test("step: opts.step = false draws a first visit whole", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big", nil, nil, { step = false })
  assertEqual(count(ctx, "Big "), BIG)
  assertNil(ctx.__tabJob)
end)

test("step: a host tab draws itself whole", function()
  local O, _, ctx = bench()
  viewport(O, ctx, 30)
  local host = { key = "Host", label = "Host", render = function(c)
    for i = 1, 30 do O.TextRow(c, "host " .. i) end
  end }
  O.RenderTabbedSchema(ctx, "big", nil, nil, { tabs = { host } })
  click(ctx, "Host")
  local n = 0
  for _, w in ipairs(Fixture.flatten(ctx.scroll)) do if tostring(w.text):find("^host ") then n = n + 1 end end
  assertEqual(n, 30)
  assertNil(ctx.__tabJob)
end)

-- ── the scroll position ──────────────────────────────────────────────────────────────────────

test("step: a player who scrolls before the rows land has the rows under the view drawn first", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  local m = T.mocks
  local real, t = m.debugprofilestop, 0
  m.debugprofilestop = function() t = t + 1; return t end   -- every read a millisecond on
  local ok, err = pcall(function()
    O.RenderTabbedSchema(ctx, "big")
    local before = #ctx.scroll.children
    O.__tabStep(ctx, 5)
    local plain = #ctx.scroll.children - before
    assertTrue(plain > 0, "a step on the clock draws something")
    ctx.scroll.localstatus.offset = 700        -- scrolled down before the rest landed
    local done = O.__tabStep(ctx, 5)
    assertTrue(#ctx.scroll.children * CHILD >= 700 + VIEW, "drawn down to the view, past the clock")
    assertFalse(done, "and no further than the clock allows past it")
  end)
  m.debugprofilestop = real
  if not ok then error(err, 0) end
  finish(O, ctx)
  assertEqual(count(ctx, "Big "), BIG)
end)

test("step: a structural refresh draws down to the scroll it carries before it steps", function()
  local O, _, ctx = bench()
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderTabbedSchema(c, "big") end)
  viewport(O, ctx, VIEW)
  ctx.panel:Show(); ctx.panel:GetScript("OnShow")()
  finish(O, ctx)
  ctx.scroll.localstatus.offset = 600
  O.RefreshPanel(ctx, true)
  assertTrue(#ctx.scroll.children * CHILD >= 600 + VIEW, "the rows under the carried scroll are there")
  assertNil(ctx.__carryOffset, "the carry does not outlive the refresh")
  finish(O, ctx)
end)

-- ── what stops it ────────────────────────────────────────────────────────────────────────────

test("step: a clear stops the first visit; no row lands on the page after it", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big")
  O.ClearScroll(ctx)
  assertNil(ctx.__tabJob, "stopped")
  assertTrue(O.__tabStep(ctx, 5), "nothing to step")
  assertEqual(#ctx.scroll.children, 0, "no row drawn onto the cleared page")
  for _ = 1, 5 do T.mocks.__fireTimers() end
  assertEqual(#ctx.scroll.children, 0, "nor by a timer still armed")
end)

test("step: a tab switch while stepping keeps nothing half drawn; a finished body is kept", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big", nil, nil, { keep = true })
  assertTrue(ctx.__tabJob ~= nil)
  click(ctx, "Small")
  for key in pairs(ctx.__kept or {}) do
    assertFalse(key:find("Big", 1, true) ~= nil, "the half-drawn Big body is not kept")
  end
  local built = creates(function() click(ctx, "Big") end)
  assertTrue(built > 0, "the half-drawn Big was not kept: built again")
  finish(O, ctx)
  assertEqual(count(ctx, "Big "), BIG)
  click(ctx, "Small")
  assertEqual(creates(function() click(ctx, "Big") end), 0, "once finished, kept and re-shown")
  assertEqual(count(ctx, "Big "), BIG, "whole")
end)

test("step: rows a step draws go above what the host put on the scroll after the render", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big")
  O.TextRow(ctx, "host footer")
  finish(O, ctx)
  local kids = ctx.scroll.children
  local tail = kids[#kids]
  local found = false
  for _, w in ipairs(Fixture.flatten(tail)) do if w.text == "host footer" then found = true end end
  found = found or tail.text == "host footer"
  assertTrue(found, "the host's footer is still last")
  assertEqual(count(ctx, "Big "), BIG)
end)

test("step: a body moved off the scroll by its host stops the steps", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  O.RenderTabbedSchema(ctx, "big")
  ctx.scroll:ReleaseChildren()   -- not through ClearScroll
  assertTrue(O.__tabStep(ctx, 5), "nothing left: the body is gone")
  assertEqual(#ctx.scroll.children, 0)
  assertFalse(ctx.__tabJob ~= nil)
end)

test("step: a host fill held open from a stepped first visit lands between steps and is kept (FU-LK-REV)", function()
  local O, _, ctx = bench()
  viewport(O, ctx, VIEW)
  local part, done
  O.RenderTabbedSchema(ctx, "big", nil, nil, { keep = true,
    beforeGroup = { Big = function(c) part, done = O.KeepDefer(c) end } })
  assertTrue(ctx.__tabJob ~= nil, "the first visit is stepping")
  assertTrue(part ~= nil, "the hook took the deferral in the click's frame")
  local landed = part(function() O.TextRow(ctx, "late fill") end)
  assertTrue(landed, "a part between steps draws into the body")
  local function late()
    for _, w in ipairs(Fixture.flatten(ctx.scroll)) do if w.text == "late fill" then return true end end
    return false
  end
  assertTrue(late(), "its row is on the scroll")
  done()
  finish(O, ctx)
  assertEqual(count(ctx, "Big "), BIG, "every row still landed")
  local want = {}
  for i = 1, BIG do want[i] = "Big " .. i end
  assertEqual(table.concat(labels(ctx), ","), table.concat(want, ","), "in declaration order")
  click(ctx, "Small")
  assertEqual(creates(function() click(ctx, "Big") end), 0, "kept and re-shown")
  assertTrue(late(), "with the late fill")
  assertEqual(count(ctx, "Big "), BIG)
end)

test("step: minors", function()
  assertTrue(lib.MODULES.OptionsTabbed >= 5, "OptionsTabbed minor 5 steps a first visit")
  assertTrue(lib.MODULES.OptionsFlow >= 5, "OptionsFlow minor 5 draws through a cursor")
end)
