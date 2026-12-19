-- tests/perf.lua -- LibKa0s's offline perf scenarios (performance-§9, LibKa0s#147). OUTSIDE the green
-- gate: timings are for orientation within one run, never across machines. The kit's runner
-- (tests/_kit/run-automated-tests.sh) runs it as the `perf` suite whenever this file exists.
-- Run: lua tests/perf.lua [--out path.json] [--label text]
--
-- WHAT IT MEASURES. LibKa0s-ForeverDB-1.0's creature reverse indexes (LibKa0s/ForeverDBCreatures.lua):
-- the six builds PrepareIndexes() makes in one go, and the same builds PrepareIndexesStep() makes a
-- budget at a time, over a LARGE invented database generated in code (tests/fixture_fdb_large.lua:
-- 185,000 drop pairs, ForeverDB's base order of size; no row is ForeverDB's, which is GPL-3.0). These
-- are the library's own hot path: no host can bracket the builds from outside, and every consumer that
-- reads a creature lookup (Item Search's NPC Search, TradeCraft through LibKa0s#144) pays them once a
-- session.
--
-- THE TABLE. One row a scenario, the shape the kit's runner reads (a name, an iteration count, then
-- numbers only):
--   ms/iter     wall clock (os.clock) per iteration, the collector running;
--   rows/iter   the rows the build reports (IndexStatus), per iteration;
--   bytes/iter  bytes ONE iteration allocates, gross, measured once with the collector stopped, so
--               the collector's pace cannot move it: deterministic for one Lua and one fixture;
--   steps/iter  the steps a build took (1 for a build in one go);
--   maxstep_ms  the largest single step (for a build in one go, the build itself).
-- `index.<name>` rows are each index's own build, read off IndexStatus() after the gross run: its ms
-- (debugprofilestop, faked here on os.clock), its rows, its heap growth in bytes.
--
-- WHAT FAILS THE RUN (exit 1, after the table and the JSON are written):
--   * ROWS: any scenario or index whose rows differ from the generator's own count (an exact figure,
--     since the fixture is deterministic). A changed figure is a changed build, not noise.
--   * BYTES: any scenario or index over its ceiling in CEILINGS below.
--   * STEP: a stepped build whose largest step ran past twice the 5 ms step budget (the owner's frame
--     budget of 2026-12-19; the factor is Item Search's, `npcIndexStep`). Wall clock varies by
--     machine, so the factor is the slack; the ms is printed for orientation.
-- Raise a ceiling only with its reason in a comment beside it, never bare.

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local FDB        = dofile("tests/_kit/mock_foreverdb.lua")
local Large      = dofile("tests/fixture_fdb_large.lua")

local opts = { out = nil, label = "offline" }
do
  local i = 1
  while arg and arg[i] do
    if arg[i] == "--out" then opts.out = arg[i + 1]; i = i + 2
    elseif arg[i] == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
    else
      io.stderr:write("usage: lua tests/perf.lua [--out path] [--label text]\n")
      os.exit(2)
    end
  end
end

local mocks = buildMocks()
Loader.loadAll(Loader.xmlFiles("LibKa0s/LibKa0s.xml"), nil, mocks)
local lib = mocks.LibStub("LibKa0s-ForeverDB-1.0")

local STEP_BUDGET = 5      -- ms: one step of stepped work (owner's budgets, 2026-12-19)
local STEP_FACTOR = 2      -- a step past STEP_BUDGET * STEP_FACTOR fails the run
local INDEXES = { "drops", "skins", "vendors", "quests", "npcNames", "questTitles" }

local data, expect = Large.build(1)
local total = 0
for _, name in ipairs(INDEXES) do total = total + expect[name] end
FDB.install(mocks, { client = "forever", data = data, loaded = true })
mocks.debugprofilestop = function() return os.clock() * 1000 end

local function fail(msg) io.stderr:write("perf: " .. msg .. "\n"); os.exit(1) end

--- The bytes one call of `fn` allocates, gross, with the collector stopped.
local function grossOf(fn)
  collectgarbage("collect")
  collectgarbage("stop")
  local kb0 = collectgarbage("count")
  fn()
  local bytes = (collectgarbage("count") - kb0) * 1024
  collectgarbage("restart")
  collectgarbage("collect")
  return bytes
end

--- The sum of the rows IndexStatus() reports, every index built and current, or a failure.
local function builtRows()
  local s, overall = lib.IndexStatus()
  local n = 0
  for _, name in ipairs(INDEXES) do
    if not (s[name].built and s[name].current) then fail(name .. " was not built") end
    n = n + s[name].rows
  end
  if overall.pending then fail("an index is still pending after the build") end
  return n, s
end

-- One synchronous build, from nothing: the shell's session state and the creature indexes forgotten.
local function buildOnce()
  lib.__reset()
  local ok, reason = lib.PrepareIndexes()
  if not ok then fail("PrepareIndexes answered " .. tostring(reason)) end
end

-- One stepped build, from nothing: `steps, largest ms`.
local function stepOnce()
  lib.__reset()
  local steps, largest = 0, 0
  local done = false
  while not done do
    local t0 = os.clock()
    local reason
    done, reason = lib.PrepareIndexesStep(STEP_BUDGET)
    local ms = (os.clock() - t0) * 1000
    steps = steps + 1
    if ms > largest then largest = ms end
    if not done and reason ~= "pending" then fail("PrepareIndexesStep answered " .. tostring(reason)) end
    if steps > 1000000 then fail("the stepped build never finished") end
  end
  return steps, largest
end

local rows = {}

-- prepareIndexes: the six builds in one go.
do
  local iters = 3
  local bytes = grossOf(buildOnce)
  local _, status = builtRows()
  local t0, maxMs = os.clock(), 0
  for _ = 1, iters do
    collectgarbage("collect")
    local t1 = os.clock()
    buildOnce()
    local ms = (os.clock() - t1) * 1000
    if ms > maxMs then maxMs = ms end
  end
  local ms = (os.clock() - t0) * 1000 / iters
  rows[#rows + 1] = { name = "prepareIndexes", iters = iters, ms = ms, rows = builtRows(), bytes = bytes,
    steps = 1, maxstep = maxMs }
  for _, name in ipairs(INDEXES) do
    local e = status[name]
    rows[#rows + 1] = { name = "index." .. name, iters = 1, ms = e.ms or 0, rows = e.rows,
      bytes = (e.kb or 0) * 1024, steps = e.steps or 1, maxstep = e.ms or 0, expect = expect[name] }
  end
end

-- prepareIndexesStep: the same builds a STEP_BUDGET at a time, as a session makes them.
local largestStep
do
  local iters = 3
  local bytes = grossOf(function() stepOnce() end)
  local t0, steps, largest = os.clock(), 0, 0
  for _ = 1, iters do
    collectgarbage("collect")   -- each build from the heap a session has: one index set, not four
    local n, big = stepOnce()
    steps = steps + n
    if big > largest then largest = big end
  end
  local ms = (os.clock() - t0) * 1000 / iters
  largestStep = largest
  rows[#rows + 1] = { name = "prepareIndexesStep", iters = iters, ms = ms, rows = builtRows(), bytes = bytes,
    steps = steps / iters, maxstep = largest }
end

-- The ceilings, in bytes a build, gross with the collector stopped (see the header). Each is the
-- figure measured when it was set plus some 2%. Set by LibKa0s#147 (PL-LK-147, 2026-12-19), Lua 5.1,
-- over five runs: the one-go figures were the same to the byte in all five; the stepped build's moved
-- by some 5 KB (25,186,184 to 25,191,280), since where a step ends follows the clock and each
-- resume allocates a little.
--   prepareIndexes      26,479,104      index.drops        7,638,824    index.skins   1,596,968
--   index.vendors        4,630,808      index.quests       7,897,648    index.npcNames 2,533,280
--   index.questTitles    1,200,848      prepareIndexesStep 25,191,280 (the largest of five)
local CEILINGS = {
  prepareIndexes = 27000000,
  ["index.drops"] = 7800000, ["index.skins"] = 1630000, ["index.vendors"] = 4730000,
  ["index.quests"] = 8060000, ["index.npcNames"] = 2590000, ["index.questTitles"] = 1230000,
  prepareIndexesStep = 25700000,
}

print(("LibKa0s — offline perf  (label '%s'; fixture %d drop pairs, %d index rows)"):format(
  opts.label, expect.drops, total))
print("")
print(("%-22s %6s %12s %10s %14s %10s %11s"):format(
  "scenario", "iters", "ms/iter", "rows/iter", "bytes/iter", "steps/iter", "maxstep_ms"))
for _, r in ipairs(rows) do
  print(("%-22s %6d %12.3f %10d %14.1f %10.1f %11.3f"):format(
    r.name, r.iters, r.ms, r.rows, r.bytes, r.steps, r.maxstep))
end
print("")
print(("step budget %d ms; largest step %.3f ms (fails past %d ms)"):format(
  STEP_BUDGET, largestStep, STEP_BUDGET * STEP_FACTOR))
print("timings are for orientation only — compare scenarios within a run, never across machines")

if opts.out then
  local parts = {}
  for i, r in ipairs(rows) do
    parts[i] = ('{"scenario":"%s","iters":%d,"msPerIter":%.6f,"rowsPerIter":%d,"bytesPerIter":%.1f,'
      .. '"stepsPerIter":%.1f,"maxStepMs":%.6f}'):format(r.name, r.iters, r.ms, r.rows, r.bytes, r.steps, r.maxstep)
  end
  local f = assert(io.open(opts.out, "w"))
  f:write('{"label":"' .. opts.label .. '","stepBudgetMs":' .. STEP_BUDGET .. ',"scenarios":['
    .. table.concat(parts, ",") .. "]}\n")
  f:close()
end

local over = 0
local function breach(msg) over = over + 1; io.stderr:write("perf: " .. msg .. "\n") end
for _, r in ipairs(rows) do
  local want = r.expect or total
  if r.rows ~= want then breach(("%s built %d rows, the fixture has %d"):format(r.name, r.rows, want)) end
  local cap = CEILINGS[r.name]
  if not cap then
    breach(("%s has no byte ceiling"):format(r.name))
  elseif r.bytes > cap then
    breach(("%s allocated %.1f bytes/iter, over its %d-byte ceiling"):format(r.name, r.bytes, cap))
  end
end
if largestStep > STEP_BUDGET * STEP_FACTOR then
  breach(("a stepped index build ran a %.3f ms step, past %d times its %d ms budget"):format(
    largestStep, STEP_FACTOR, STEP_BUDGET))
end
if over > 0 then os.exit(1) end
