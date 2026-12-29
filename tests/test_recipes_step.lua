-- tests/test_recipes_step.lua -- LibKa0s-Recipes-1.0 minor 3 (LibKa0s#158, IR-LK-158 of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140/): the stepped index build. IndexStep
-- builds the indexes a budget at a time, IndexReady says whether a lookup answers without building,
-- StartIndexing runs the steps one a frame through LibKa0s-Stepper-1.0, and a lookup before the
-- steps finished is the sync fallback: it finishes the build in its own frame, from where it was.
--
-- Every case installs the kit's fake (tests/_kit/mock_recipes.lua) and runs with no clock, so a
-- step's budget is a count of entries (200 a ms) and the step counts are deterministic. The large
-- case reads tests/fixture_recipes_large.lua, invented in code.
--
-- red under: Recipes minor 2 (no IndexStep, IndexReady or StartIndexing; every build in one go)

local T = _G.LK_TEST
local mocks = T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local MR = dofile("tests/_kit/mock_recipes.lua")
local Large = dofile("tests/fixture_recipes_large.lua")
local I = MR.IDS

local TINY = 0.005   -- ms: one entry a step with no clock (200 entries a ms, at least one)

local function R() return mocks.LibStub("LibKa0s-Recipes-1.0", true) end

local function with(opts, fn)
  local fake = MR.install(mocks, opts)
  local clock = mocks.debugprofilestop
  mocks.debugprofilestop = nil
  local ok, err = pcall(fn, R(), fake)
  mocks.debugprofilestop = clock
  fake.restore()
  R().__job = nil
  mocks.__fireTimers()
  if not ok then error(err, 0) end
end

local function list(t)
  local out = {}
  for _, v in ipairs(t) do out[#out + 1] = tostring(v) end
  return table.concat(out, ",")
end

--- Every answer the indexes give over `recipes`, as one string (spell order, then every item).
local function answers(lib, recipes)
  local spells, items = {}, {}
  for spell, rec in pairs(recipes) do
    spells[#spells + 1] = spell
    for item in pairs(rec.reagents or {}) do items[item] = true end
    if rec.made then items[rec.made] = true end
  end
  table.sort(spells)
  local ids = {}
  for item in pairs(items) do ids[#ids + 1] = item end
  table.sort(ids)
  local out = { "count=" .. lib.Count() }
  for _, item in ipairs(ids) do
    out[#out + 1] = item .. ":" .. list(lib.ByReagent(item)) .. "|" .. list(lib.ByMade(item))
  end
  return table.concat(out, ";")
end

test("Recipes step: Recipes is at minor 6 with IndexStep, IndexReady and StartIndexing", function()
  local lib = R()
  assertEqual(lib.MINOR, 6)
  assertEqual(lib.MODULES.Recipes, 6)
  assertEqual(type(lib.IndexStep), "function")
  assertEqual(type(lib.IndexReady), "function")
  assertEqual(type(lib.StartIndexing), "function")
end)

-- red under: Recipes minor 4, which carried its own slice, tick and job.
local Loader = T.loader
local buildMocks = dofile("tests/wow_mock.lua")

--- A fresh mock with `files` of the payload loaded; `spy` gets the Stepper once its Index is there.
local function freshRecipes(files, spy)
  local M = buildMocks()
  Loader.makeEnv(M)
  for _, name in ipairs(files) do
    Loader.loadSource(Loader.readFile("LibKa0s/" .. name .. ".lua"), "@LibKa0s/" .. name .. ".lua", nil, M)
    if name == "StepperIndex" and spy then spy(M.LibStub("LibKa0s-Stepper-1.0")) end
  end
  return M
end

test("Recipes step: the build runs on Stepper.Index", function()
  local made = {}
  freshRecipes({ "Core", "Compat", "Stepper", "StepperIndex", "Recipes" }, function(S)
    local new = S.Index.New
    S.Index.New = function(self, d) made[#made + 1] = d; return new(self, d) end
  end)
  assertEqual(#made, 1, "one index")
  assertEqual(made[1].name, "LibKa0s-Recipes index")
  assertEqual(made[1].announce, "recipes")
  assertEqual(made[1].combat, "run")
end)

test("Recipes step: a payload whose Stepper has no Index registers no Recipes", function()
  local M = freshRecipes({ "Core", "Compat", "Stepper", "Recipes" })
  assertTrue(M.LibStub("LibKa0s-Stepper-1.0", true) ~= nil)
  assertNil(M.LibStub("LibKa0s-Recipes-1.0", true))
end)

test("Recipes step: a step in combat still advances", function()
  with(nil, function(lib, fake)
    local combat = mocks.InCombatLockdown
    mocks.InCombatLockdown = function() return true end
    local ok, done, why = pcall(lib.IndexStep, TINY)
    local counted = lib.Count()
    mocks.InCombatLockdown = combat
    assertTrue(ok); assertFalse(done); assertEqual(why, "pending", "pausing is the Stepper's")
    assertEqual(fake.builds, 1); assertEqual(counted, 7, "and a lookup in combat finishes it")
  end)
end)

test("Recipes step: clearing __built or __job from outside starts over", function()
  with(nil, function(lib)
    lib.IndexStep(TINY)
    assertTrue(lib.__job ~= nil, "a job runs")
    local steps = 1
    while not lib.IndexStep(TINY) do steps = steps + 1 end
    assertNil(lib.__job); assertEqual(lib.__built.steps, steps + 1)
    local fake2 = MR.install(mocks)
    lib.IndexStep(TINY)
    lib.__job = nil
    MR.install(mocks)
    while not lib.IndexStep(TINY) do end
    assertEqual(lib.__built.steps, steps + 1, "a whole build of its own")
    fake2.restore()
  end)
end)

test("Recipes step: IndexReady reads unbuilt, pending, then ready, and builds nothing", function()
  with(nil, function(lib, fake)
    local ready, reason = lib.IndexReady()
    assertFalse(ready); assertEqual(reason, "unbuilt", "before any build")
    assertEqual(fake.builds, 0, "IndexReady never builds")
    local done, why = lib.IndexStep(TINY)
    assertFalse(done); assertEqual(why, "pending", "one entry a step leaves work")
    assertEqual(fake.builds, 1, "the first step runs the builder")
    ready, reason = lib.IndexReady()
    assertFalse(ready); assertEqual(reason, "pending", "a stepped build under way")
    local steps = 1
    repeat done = lib.IndexStep(TINY); steps = steps + 1 until done or steps > 500
    assertTrue(done, "the steps finish")
    assertTrue(steps > 5, "in several steps: " .. steps)
    ready, reason = lib.IndexReady()
    assertTrue(ready); assertNil(reason)
    assertEqual(fake.builds, 1, "the builder ran once")
    assertNil(R().__data.rows, "and is let go")
    done, why = lib.IndexStep(TINY)
    assertTrue(done); assertNil(why, "a step after the build answers done at once")
  end)
end)

test("Recipes step: a stepped build answers exactly what a build in one go does", function()
  local stepped, oneGo
  with(nil, function(lib, fake)
    while not lib.IndexStep(TINY) do end
    stepped = answers(lib, fake.recipes)
  end)
  with(nil, function(lib, fake)
    oneGo = answers(lib, fake.recipes)
  end)
  assertEqual(stepped, oneGo)
  with(nil, function(lib)
    while not lib.IndexStep(TINY) do end
    assertEqual(list(lib.ByMade(I.bar)), list({ I.smelt, I.smeltAlt }), "ascending spell order")
    assertEqual(list(lib.ByReagent(I.herb)), list({ I.potion, I.dagger }), "the herb's two")
    assertEqual(lib.Count(), 7)
  end)
end)

test("Recipes step: a lookup mid-build is the sync fallback and goes on from where the steps were", function()
  with(nil, function(lib, fake)
    lib.IndexStep(TINY); lib.IndexStep(TINY); lib.IndexStep(TINY)
    assertEqual(select(2, lib.IndexReady()), "pending")
    assertEqual(list(lib.ByMade(I.bar)), list({ I.smelt, I.smeltAlt }), "the right answer now")
    assertEqual(lib.Count(), 7, "every recipe")
    assertEqual(fake.builds, 1, "the builder is not run again")
    assertTrue(lib.IndexReady(), "built by the lookup")
    assertTrue(lib.IndexStep(TINY), "and a later step has nothing to do")
  end)
end)

test("Recipes step: with no data file every step is done and the index reads ready", function()
  with({ none = true }, function(lib)
    local done, why = lib.IndexStep(TINY)
    assertTrue(done); assertNil(why)
    local ready, reason = lib.IndexReady()
    assertTrue(ready); assertNil(reason)
    assertNil(lib.StartIndexing(), "nothing to start")
    assertEqual(lib.Count(), 0)
  end)
end)

test("Recipes step: a data table swapped in mid-build drops the old build", function()
  with(nil, function(lib)
    lib.IndexStep(TINY); lib.IndexStep(TINY)
    local fake2 = MR.install(mocks, { recipes = { [990901] = { skillLine = 171, min = 1, yellow = 1, gray = 2,
      made = 990902, madeMin = 1, madeMax = 1, reagents = { [990903] = 1 } } } })
    assertEqual(select(2, lib.IndexReady()), "unbuilt", "the old job is not this data's")
    while not lib.IndexStep(TINY) do end
    assertEqual(lib.Count(), 1, "the new table's one recipe")
    assertEqual(fake2.builds, 1)
    assertEqual(list(lib.ByMade(990902)), "990901")
    fake2.restore()
  end)
end)

test("Recipes step: a builder that raises clears the build and raises from the step", function()
  with(nil, function(lib)
    lib.__data = { build = MR.BUILD, rows = function() error("invented failure", 0) end }
    local ok, err = pcall(lib.IndexStep, TINY)
    assertFalse(ok); assertEqual(err, "invented failure")
    assertNil(lib.__job, "no half-built job is kept")
  end)
end)

test("Recipes step: colon calls answer the same", function()
  with(nil, function(lib)
    local done, why = lib:IndexStep(TINY)
    assertFalse(done); assertEqual(why, "pending")
    assertEqual(select(2, lib:IndexReady()), "pending")
    while not lib:IndexStep(TINY) do end
    assertTrue(lib:IndexReady())
  end)
end)

test("Recipes step: StartIndexing steps the build one a frame through Stepper", function()
  with(nil, function(lib, fake)
    local doneStats
    local st = lib.StartIndexing({ budget = TINY, onDone = function(s) doneStats = s end })
    assertTrue(st ~= nil, "a stepper")
    assertEqual(st.name, "LibKa0s-Recipes index", "named by default")
    assertEqual(fake.builds, 0, "no step inside the caller")
    assertEqual(select(2, lib.IndexReady()), "unbuilt")
    local frames = 0
    while not doneStats and frames < 500 do
      mocks.__now = mocks.__now + 0.016
      mocks.__fireTimers()
      frames = frames + 1
    end
    assertTrue(doneStats ~= nil, "the run finished")
    assertTrue(frames > 5, "over several frames: " .. frames)
    assertEqual(doneStats.steps, frames, "one step a frame")
    assertTrue(lib.IndexReady(), "ready")
    assertEqual(fake.builds, 1)
    assertNil(lib.StartIndexing(), "ready already: no stepper")
  end)
end)

test("Recipes step: StartIndexing passes the host's name and lifecycle to the stepper", function()
  with(nil, function(lib)
    local down = true
    local latch = { IsDown = function() return down end }
    local st = lib.StartIndexing({ name = "host recipes", lifecycle = latch })
    assertEqual(st.name, "host recipes")
    assertEqual(st:State(), "down", "a stood-down host starts nothing")
    down = false
    assertTrue(st:Start(), "starts after the stand-up")
    assertTrue(st:Cancel(), "and the host's standDown cancels it")
  end)
end)

test("Recipes step: the large invented table, stepped, answers what one go does", function()
  local recipes = Large.recipes(600)
  local stepped, oneGo, steps = nil, nil, 0
  with({ recipes = recipes }, function(lib)
    while not lib.IndexStep(1) do steps = steps + 1 end
    stepped = answers(lib, recipes)
  end)
  with({ recipes = recipes }, function(lib)
    oneGo = answers(lib, recipes)
  end)
  assertEqual(stepped, oneGo)
  assertTrue(steps > 3, "200 entries a step takes several: " .. steps)
end)

-- The generator writes the builder in parts from RecipesForever.lua's DATA_MINOR 2: the whole builder
-- measured over the 5 ms step budget offline (IR-LK-158), so a stepped build runs a part a step.
test("Recipes step: a builder in parts is run a part a step, and answers what its one call does", function()
  local seam = Large.seam(600, 100)
  assertEqual(seam.parts, 7, "six parts of recipes and the tail")
  local ran, part = {}, seam.part
  seam.part = function(i, t) ran[#ran + 1] = i; return part(i, t) end
  local stepped, oneGo
  with(nil, function(lib)
    lib.__data, lib.__built = seam, nil
    local steps = 0
    while not lib.IndexStep(TINY) do
      steps = steps + 1
      if steps == 1 then assertEqual(#ran, 1, "one entry a step: the first step ran one part") end
    end
    assertEqual(#ran, 7, "every part ran once")
    assertNil(seam.part, "the parts are let go"); assertNil(seam.rows, "and the one call")
    stepped = answers(lib, Large.recipes(600))
  end)
  with(nil, function(lib)
    lib.__data, lib.__built = Large.seam(600, 100), nil
    oneGo = answers(lib, Large.recipes(600))
  end)
  assertEqual(stepped, oneGo)
end)

test("Recipes step: a seam with its one call alone still builds", function()
  with(nil, function(lib)
    lib.__data, lib.__built = { build = MR.BUILD, rows = Large.builder(300) }, nil
    assertEqual(select(2, lib.IndexReady()), "unbuilt")
    while not lib.IndexStep(TINY) do end
    assertEqual(lib.Count(), 300)
  end)
end)
