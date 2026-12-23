-- tests/test_announce_seams.lua -- the library's own seams into LibKa0s-Stepper-1.0's
-- load-time announcer (from minor 3 the end line alone, LN-LK-02) (LN-LK-01 of Ka0sAddonsCommonTasks docs/2026-12-23-LOAD_NOTICES/): the ForeverDB
-- load frame (ForeverDBLoad minor 3), the recipe index job (Recipes minor 4) and the stepped creature
-- index build (ForeverDBCreatures minor 4) each announce their shared job once, however many hosts
-- wished it or stepped it, and a host's chat sees one summary.
--
-- The kit's fakes (tests/_kit/mock_foreverdb.lua, tests/_kit/mock_recipes.lua) with invented data; a
-- "frame" fires the handles armed with no delay, `later()` every handle (an idle timer, the summary's
-- linger), as tests/test_stepper_announce.lua has it.
--
-- red under: ForeverDBLoad minor 2, Recipes minor 3 and ForeverDBCreatures minor 3 (no seam), and
-- Stepper minor 1 (no Announce); Stepper minor 2 (a start line before each stepped job's end line)

local T = _G.LK_TEST
local S, fdbLib, mocks = T.stepper, T.foreverdb, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local MR  = dofile("tests/_kit/mock_recipes.lua")

local A = S.Announce or {}
local ALL = { "foreverdb", "foreverdbFull", "creatures", "creaturesRebuild", "recipes" }

local function R() return mocks.LibStub("LibKa0s-Recipes-1.0", true) end

local function clear()
  if S.__resetAnnounce then S.__resetAnnounce() end
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  S.__skipAt = nil
end

local function frame()
  mocks.__now = mocks.__now + 0.016
  local queue, kept = mocks.__timers, {}
  for i = #queue, 1, -1 do
    if (queue[i].delay or 0) > 0 then table.insert(kept, 1, table.remove(queue, i)) end
  end
  local ran = mocks.__fireTimers()
  for _, t in ipairs(kept) do mocks.__timers[#mocks.__timers + 1] = t end
  return ran
end

local function later()
  mocks.__now = mocks.__now + 5
  return mocks.__fireTimers()
end

local function host(key, shared)
  local h = { lines = {} }
  A:Host(key, { print = function(text) h.lines[#h.lines + 1] = text end, shared = shared or ALL })
  return h
end

--- `fn(fake)` with the ForeverDB fake installed (Forever), out of combat, no host and no timers.
local function withFdb(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local saved = { combat = mocks.InCombatLockdown, now = mocks.__now, profile = mocks.__profileMs,
                  clock = mocks.debugprofilestop }
  mocks.InCombatLockdown = function() return false end
  local fake = FDB.install(mocks, opts)
  fdbLib.__reset()
  mocks.__fireTimers()
  clear()
  local ok, err = pcall(fn, fake)
  fake.restore()
  mocks.InCombatLockdown, mocks.__now, mocks.__profileMs = saved.combat, saved.now, saved.profile
  mocks.debugprofilestop = saved.clock
  fdbLib.__reset()
  mocks.__fireTimers()
  clear()
  if not ok then error(err, 0) end
end

--- The base load costs `baseMs` on the kit's clock.
local function slowBase(baseMs)
  local Add = mocks.C_AddOns
  local load = Add.LoadAddOn
  Add.LoadAddOn = function(name)
    if name == "ForeverDB" then mocks.__profileMs = mocks.__profileMs + baseMs end
    return load(name)
  end
  return function() Add.LoadAddOn = load end
end

local function fireLoadEvent(event)
  local f = fdbLib.__loadFrame
  f:GetScript("OnEvent")(f, event)
end

-- -- ForeverDBLoad ---------------------------------------------------------------------------------

test("announce seams: ForeverDBLoad is minor 3, and the idle base and Full loads print one end line", function()
  assertEqual(fdbLib.MODULES.ForeverDBLoad, 3)
  withFdb({ preset = "present", full = "present",
            onFullLoad = function() mocks.__profileMs = mocks.__profileMs + 850 end }, function(fake)
    local undo = slowBase(520)
    local ok, err = pcall(function()
      local is, tc = host("IS"), host("TC")
      fdbLib.ScheduleLoad{ host = "IS", full = "idle" }
      fdbLib.ScheduleLoad{ host = "TC" }
      fireLoadEvent("PLAYER_ENTERING_WORLD")
      later()                       -- the idle timer arms the load's frame
      frame()                       -- the base loads
      assertEqual(fake.loads, 1)
      frame()                       -- Full loads, a frame later
      assertEqual(fake.fullLoads, 1)
      later()
      assertEqual(table.concat(is.lines, " | "), "Indexing done: ForeverDB 0.52 s, ForeverDB_Full 0.85 s",
        "both loads in their own frames: no start line, one end line")
      assertEqual(#tc.lines, 0, "the second host that wished the load prints nothing")
    end)
    undo()
    if not ok then error(err, 0) end
  end)
end)

test("announce seams: a Full asked for by a window's open is not load-time work and says nothing", function()
  withFdb({ preset = "present", full = "present" }, function(fake)
    local is = host("IS")
    fdbLib.ScheduleLoad{ host = "IS", moment = "use", full = "use" }
    fdbLib.RequestLoad{ host = "IS", full = true }
    frame(); frame(); frame()
    assertEqual(fake.loads, 1); assertEqual(fake.fullLoads, 1)
    later()
    assertEqual(table.concat(is.lines, " | "), "Indexing done: ForeverDB 0.00 s", "the base only")
  end)
end)

test("announce seams: a base another addon loaded first is not announced, and no host means no line", function()
  withFdb({ preset = "present" }, function()
    local is = host("IS")
    fdbLib.ScheduleLoad{ host = "IS", moment = "use" }
    fdbLib.RequestLoad{ host = "IS" }
    assertTrue(fdbLib.Available())    -- a lookup loads it in its own call, before the scheduler's frame
    frame(); later()
    assertEqual(#is.lines, 0)
  end)
  withFdb({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "IS", moment = "use" }
    fdbLib.RequestLoad{ host = "IS" }
    frame(); later()
    assertEqual(fake.loads, 1, "the load is unchanged with no host")
    assertTrue(S.__announce == nil or next(S.__announce.sums) == nil, "no summary")
  end)
end)

-- -- Recipes -----------------------------------------------------------------------------------------

local TINY = 0.005

local function withRecipes(fn)
  local saved = { now = mocks.__now, clock = mocks.debugprofilestop, combat = mocks.InCombatLockdown }
  mocks.InCombatLockdown = function() return false end
  local fake = MR.install(mocks)
  mocks.debugprofilestop = nil      -- a step's budget is a count of entries: deterministic steps
  mocks.__fireTimers()
  clear()
  local ok, err = pcall(fn, R(), fake)
  mocks.debugprofilestop, mocks.__now, mocks.InCombatLockdown = saved.clock, saved.now, saved.combat
  fake.restore()
  R().__job = nil
  mocks.__fireTimers()
  clear()
  if not ok then error(err, 0) end
end

test("announce seams: Recipes is minor 4, and two hosts' steppers on the one job announce it once", function()
  assertEqual(R().MODULES.Recipes, 4)
  withRecipes(function(lib)
    local is, tc = host("IS"), host("TC")
    local a = lib.StartIndexing({ budget = TINY, name = "IS recipes" })
    local b = lib.StartIndexing({ budget = TINY, name = "TC recipes" })
    assertTrue(a ~= nil and b ~= nil)
    for _ = 1, 500 do
      frame()
      if lib.IndexReady() and not a:IsRunning() and not b:IsRunning() then break end
    end
    assertTrue(lib.IndexReady())
    later()
    assertTrue(is.lines[1]:find("^Indexing done: recipes %d+%.%d%d s %(%d+ steps%)$") ~= nil, tostring(is.lines[1]))
    assertEqual(#is.lines, 1, "the end line alone, no start line")
    assertEqual(#tc.lines, 0)
  end)
end)

test("announce seams: the sync fallback announces the build it finishes, folded into one line", function()
  withRecipes(function(lib)
    local is = host("IS")
    assertTrue(lib.Count() > 0)
    later()
    assertEqual(table.concat(is.lines, " | "), "Indexing done: recipes 0.00 s")
  end)
end)

test("announce seams: a recipe job dropped for swapped data, or raising, prints nothing", function()
  withRecipes(function(lib)
    local is = host("IS")
    lib.IndexStep(TINY)
    local fake2 = MR.install(mocks, { recipes = { [990901] = { skillLine = 171, min = 1, yellow = 1, gray = 2,
      made = 990902, madeMin = 1, madeMax = 1, reagents = { [990903] = 1 } } } })
    lib.IndexReady()                  -- reads the old job as no longer this data's, and drops it
    later()
    assertEqual(#is.lines, 0, "the dropped job is never printed")
    fake2.restore()
  end)
  withRecipes(function(lib)
    local is = host("IS")
    lib.__data = { build = MR.BUILD, rows = function() error("invented failure", 0) end }
    assertTrue(not pcall(lib.IndexStep, TINY))
    later()
    assertEqual(#is.lines, 0)
    assertTrue(next(S.__announce.sums) == nil, "no summary left open")
  end)
end)

-- -- ForeverDBCreatures ------------------------------------------------------------------------------

--- Step a frame at a time until done: the number of calls it took.
local function stepAll()
  for calls = 1, 20000 do
    if fdbLib.PrepareIndexesStep(0) then return calls end
    frame()
  end
  error("the stepped build never finished")
end

test("announce seams: ForeverDBCreatures is minor 4; the stepped build is one job with its steps", function()
  assertEqual(fdbLib.MODULES.ForeverDBCreatures, 4)
  withFdb({ loaded = true, full = "present" }, function()
    mocks.debugprofilestop = nil
    local is, tc = host("IS"), host("TC")
    local calls = stepAll()
    later()
    local steps = tonumber(is.lines[1]:match("^Indexing done: creatures %d+%.%d%d s %((%d+) steps%)$"))
    assertEqual(steps, calls, "every step that did work, the last one included; no start line before it")
    assertEqual(#tc.lines, 0)
    fdbLib.PrepareIndexesStep(0); later()
    assertEqual(#is.lines, 1, "a step with nothing to build announces nothing")
    assertTrue(fdbLib.LoadFull())
    stepAll(); later()
    assertTrue(is.lines[2]:find("^Indexing done: creature rebuild ") ~= nil, tostring(is.lines[2]))
    assertEqual(#is.lines, 2)
  end)
end)

test("announce seams: combat during the stepped build is noted paused for combat", function()
  withFdb({ loaded = true }, function()
    mocks.debugprofilestop = nil
    local is = host("IS")
    fdbLib.PrepareIndexesStep(0)
    frame()
    local f = S.__announce.frame
    f:GetScript("OnEvent")(f, "PLAYER_REGEN_DISABLED")
    stepAll(); later()
    assertEqual(#is.lines, 1)
    assertTrue(is.lines[1]:find("paused for combat%)$") ~= nil, tostring(is.lines[1]))
  end)
end)

test("announce seams: with no host the stepped build reads no stale list beyond its own", function()
  withFdb({ loaded = true }, function()
    mocks.debugprofilestop = nil
    stepAll(); later()
    assertTrue(S.__announce == nil or next(S.__announce.sums) == nil, "no summary")
  end)
end)
