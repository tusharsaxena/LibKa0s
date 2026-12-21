-- tests/test_kit_perf_budget.lua -- the kit's frame-budget helpers for an addon's tests/perf.lua
-- (testkit/perf_budget.lua, kit revision 78, LibKa0s#149).
--
-- WHAT IT PROVES. That the budgets are the owner's (open 50, transition and repaint 16, frame 16,
-- step 5); that wall clock is judged against the budget times the machine factor (2 by default,
-- `KA0S_PERF_FACTOR` or `factor` to widen it) and the largest iteration, never the mean; that bytes,
-- API calls, rows and steps are judged strictly against ceilings and exact figures; that a ceiling
-- naming an unmeasured figure, a raising scenario and stepped work that never ends raise; that each
-- check prints the one line the runner reads; and that `finish` exits 1 on a breach. The clock is
-- injected wherever ms matters, so no case depends on this machine's speed.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertErrorMatches = T.test, T.assertEqual, T.assertTrue, T.assertErrorMatches
local PB = dofile("tests/_kit/perf_budget.lua")

--- A budget run whose clock advances by the figures in `ticks`, one per clock read pair, and whose
--- printed lines are kept in `lines`.
local function scripted(ticks, opts)
  local now, reads, lines = 0, 0, {}
  opts = opts or {}
  opts.clock = function()
    reads = reads + 1
    if reads % 2 == 0 then now = now + (ticks[reads / 2] or 0) end
    return now
  end
  opts.print = function(s) lines[#lines + 1] = s end
  opts.getenv = opts.getenv or function() return nil end
  return PB.new(opts), lines
end

test("perf budget: the budgets are the owner's, and the default factor is 2", function()
  assertEqual(PB.BUDGETS.open, 50)
  assertEqual(PB.BUDGETS.transition, 16)
  assertEqual(PB.BUDGETS.repaint, 16)
  assertEqual(PB.BUDGETS.frame, 16)
  assertEqual(PB.BUDGETS.step, 5)
  assertEqual(PB.FACTOR, 2)
  assertEqual(PB.new{ getenv = function() return nil end }.factor, 2)
  assertEqual(PB.new{ getenv = function(k) return k == "KA0S_PERF_FACTOR" and "3" or nil end }.factor, 3,
    "KA0S_PERF_FACTOR widens it")
  assertEqual(PB.new{ factor = 4, getenv = function() return "3" end }.factor, 4, "an explicit factor wins")
  assertErrorMatches(function() PB.new{ factor = 0.5 } end, "at least 1")
end)

test("perf budget: an open within budget times the factor is ok, and prints one line", function()
  local B, lines = scripted({ 80 })
  local rec = B:open("mainOpen", function() end)
  assertTrue(rec.ok, "80 ms is under 50 x 2")
  assertEqual(rec.limit, 100)
  assertEqual(#lines, 1)
  assertTrue(lines[1]:find("^budget: mainOpen open ok ms=80%.000/100 bytes=") ~= nil, lines[1])
end)

test("perf budget: past the budget times the factor is OVER, and the line says which figure", function()
  local B, lines = scripted({ 33 })
  local rec = B:transition("tabGear", function() end)
  assertTrue(not rec.ok, "33 ms is past 16 x 2")
  assertEqual(table.concat(rec.over, ","), "ms")
  assertTrue(lines[1]:find("^budget: tabGear transition OVER ms=33%.000/32 ") ~= nil, lines[1])
  assertTrue(lines[1]:find(" over=ms$") ~= nil, lines[1])
end)

test("perf budget: ms is the largest iteration, never the mean", function()
  local B = scripted({ 1, 1, 40, 1 })
  local rec = B:repaint("sortRows", function() end, { iters = 4 })
  assertEqual(rec.ms, 40)
  assertTrue(not rec.ok, "one 40 ms repaint is a breach even though the mean is 10.75")
end)

test("perf budget: a host's budget overrides the kind's", function()
  local B = scripted({ 15 })
  local rec = B:frame("pulse", function() end, { budget = 5 })
  assertEqual(rec.limit, 10)
  assertTrue(not rec.ok)
end)

test("perf budget: bytes are gross with the collector stopped, judged strictly against a ceiling", function()
  local B, lines = scripted({})
  local calls = {}
  B.gc = function(what) calls[#calls + 1] = what; return collectgarbage(what) end
  local keep
  local rec = B:open("alloc", function() keep = {} for i = 1, 200 do keep[i] = { i } end end,
    { ceilings = { bytes = 1 } })
  assertEqual(table.concat(calls, ","), "collect,stop,restart", "a full cycle, stopped for the iteration")
  assertTrue(rec.figures.bytes > 1000, "two hundred tables: " .. rec.figures.bytes)
  assertTrue(not rec.ok)
  assertEqual(table.concat(rec.over, ","), "bytes")
  assertTrue(lines[1]:find(" bytes=%d+/1 ") ~= nil, lines[1])
  local fits = B:open("small", function() end, { ceilings = { bytes = 1e6 } })
  assertTrue(fits.ok)
  assertTrue(keep ~= nil)
end)

test("perf budget: countCalls counts the client's functions and C_ members, and restores them", function()
  local mocks = { GetTime = function() return 1 end, C_Item = { GetItemInfo = function() return "x" end },
    __private = function() end, LibStub = function() end, CreateFrame = function() return {} end }
  local orig = mocks.GetTime
  local api = PB.countCalls(mocks)
  mocks.GetTime(); mocks.C_Item.GetItemInfo(); mocks.__private(); mocks.LibStub()
  assertEqual(api.count(), 2, "__ members and LibStub are not the client's")
  local B = scripted({})
  local rec = B:repaint("paint", function() mocks.GetTime(); mocks.CreateFrame() end,
    { counters = { api = api.count }, ceilings = { api = 1 } })
  assertEqual(rec.figures.api, 2)
  assertTrue(not rec.ok)
  assertEqual(table.concat(rec.over, ","), "api")
  api.reset()
  assertEqual(api.count(), 0)
  api.restore()
  assertTrue(mocks.GetTime == orig, "restore puts the original function back")
end)

test("perf budget: rows come from a rows counter, else from the scenario's answer, and exact is exact", function()
  local B, lines = scripted({})
  local rec = B:open("list", function() return 25 end, { exact = { rows = 25 } })
  assertEqual(rec.figures.rows, 25)
  assertTrue(rec.ok)
  assertTrue(lines[1]:find(" rows=25/=25") ~= nil, lines[1])
  local built = 0
  local miss = B:open("list2", function() built = built + 24; return 99 end,
    { counters = { rows = function() return built end }, exact = { rows = 25 } })
  assertEqual(miss.figures.rows, 24, "the counter wins over the answer")
  assertTrue(not miss.ok)
end)

test("perf budget: a ceiling on a figure the check did not measure raises", function()
  local B = scripted({})
  assertErrorMatches(function() B:open("x", function() end, { ceilings = { api = 3 } }) end, "did not measure")
  assertErrorMatches(function() B:check("blink", "x", function() end) end, "no budget for kind")
  assertErrorMatches(function() B:open("boom", function() error("broke") end) end, "boom raised")
end)

test("perf budget: stepped work judges its largest step and counts its steps", function()
  local B, lines = scripted({ 2, 4, 11, 1 })
  local started, n, seen = false, 0, nil
  local rec = B:stepped("indexBuild", function(budget) seen = budget; n = n + 1; return n == 4 end,
    { start = function() started = true end, ceilings = { steps = 4 } })
  assertTrue(started)
  assertEqual(seen, 5, "each step is handed the step budget")
  assertEqual(rec.figures.steps, 4)
  assertEqual(rec.ms, 11)
  assertEqual(rec.totalMs, 18)
  assertEqual(rec.limit, 10)
  assertTrue(not rec.ok, "an 11 ms step is past 5 x 2")
  assertTrue(lines[1]:find("^budget: indexBuild step OVER ms=11%.000/10 bytes=[%d%.]+ steps=4/4 over=ms$") ~= nil, lines[1])
end)

test("perf budget: stepped work that never finishes raises, and finish counts the breaches", function()
  local B, lines = scripted({ 1 })
  assertErrorMatches(function() B:stepped("forever", function() return false end, { maxSteps = 3 }) end,
    "more than 3 steps")
  B:open("fine", function() end)
  assertEqual(B:finish(true), 0)
  assertEqual(lines[#lines], "budget: 1 checks, 0 over (factor 2)")
  local C, out = scripted({ 199 })
  C:open("slow", function() end)
  assertEqual(C:finish(true), 1)
  assertEqual(out[#out], "budget: 1 checks, 1 over (factor 2)")
  assertEqual(#C:results(), 1)
end)

test("perf budget: finish exits 1 on a breach and 0 without one", function()
  local function run(src)
    local path = os.tmpname()
    local f = assert(io.open(path, "wb"))
    f:write(src)
    f:close()
    local p = io.popen("lua '" .. path .. "' 2>/dev/null; echo \"EXIT=$?\"")
    local text = p and p:read("*a") or ""
    if p then p:close() end
    os.remove(path)
    return tonumber(text:match("EXIT=(%d+)")), text
  end
  local head = ("local PB = dofile(%q)\nlocal t = 0\nlocal B = PB.new{ getenv = function() end, "
    .. "clock = function() t = t + %%d; return t end }\nB:open('x', function() end)\nB:finish()\n")
    :format("tests/_kit/perf_budget.lua")
  local code, text = run(head:format(200))
  if code == nil then T.skip("no shell to run a child lua: " .. text) end
  assertEqual(code, 1, "a 200 ms open is a breach: " .. text)
  assertEqual((run(head:format(1))), 0)
end)
