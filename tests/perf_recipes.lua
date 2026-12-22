-- tests/perf_recipes.lua -- the LibKa0s-Recipes-1.0 index build scenarios of tests/perf.lua, which runs this chunk
-- with its budget table and its mocks: `dofile("tests/perf_recipes.lua")(IBB, mocks)`. Peeled out of
-- tests/perf.lua unchanged at IR-LK-REV (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140),
-- where IR-LK-158 had put it, against the band ruling that a new surface's checks go in a file
-- of their own (docs/automated-tests/RESULTS.md, `tests/perf.lua`). Not a suite: the runner never
-- loads it, perf.lua does, in the same place in the run. What fails the run is perf.lua's header
-- (BUDGET).

return function(IBB, mocks)

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Recipes-1.0's stepped index build (LibKa0s#158, IR-LK-158)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over invented recipes (tests/fixture_recipes_large.lua) in a
-- builder compiled the way tools/seeds/recipes.py writes RecipesForever.lua's:
--   recipes.rows       the data file's builder alone over RECIPES_SHIPPED recipes, the shipped table's
--                      size (a `step`, 5 ms). It is one call and cannot yield, so the stepped build's
--                      first step holds it whole. The owner's ruling (#158): the generator emits chunked
--                      builders only if this measures over 5 ms.
--   recipes.rows2x     the same over RECIPES_LARGE, twice the shipped table: the headroom, judged as
--                      the frame a first lookup would cost (a `frame`, 16 ms).
--   recipes.indexOneGo the whole build over RECIPES_LARGE in one go, the way a first lookup (Count)
--                      builds it and Ka0s TradeCraft's idle warm did before #158 (a `frame`, 16 ms).
--   recipes.indexStep  IndexStep over RECIPES_LARGE run to the end (a `step`, 5 ms): the builder, the
--                      walk into the two indexes and the lists' sorts, a budget at a time.
-- `rows` is the recipe count, exact. Measured at IR-LK-158 (2026-12-21, one machine, Lua 5.1), the
-- builder alone, ms min / median / max:
--                                  a fresh process        this file, after the ForeverDB benches
--   the shipped table (2,494)      1.59 / 1.64 / 3.06     --
--   2,494 invented                 1.27 / 1.31 / 1.54     2.28 - 2.31
--   5,000 invented                 2.43 / 2.52 / 2.79     4.6 - 8.7
--   10,000 invented                4.97 / 5.17 / 5.81     --
-- The same builder runs slower here once the ForeverDB benches have worn the heap (a 40 to 225 MB heap
-- of live data alone does not slow it: 2.5-2.7 ms at 5,000). recipes.rows measured 4.2-5.1 ms here
-- over the shipped size (the largest of five calls, five runs), over the 5 ms budget, so under the
-- ruling the generator writes the builder in parts of at most 250 recipes (tools/seeds/recipes.py
-- PART_SIZE; RecipesForever.lua DATA_MINOR 2) and the stepped build runs a part at a time, reading
-- the clock after each part. recipes.rows and rows2x keep timing the builder in one call: that is the
-- ruling's figure, and the first lookup's (the sync fallback runs every part in one go).
-- recipes.indexOneGo measured 14.3-18.7 ms in one frame here. recipes.indexStep, over the builder in
-- parts (LargeRecipes.seam), took 3 or 4 steps, the largest 5.0-5.2 ms (one part past the budget at most);
-- before the parts it took 3, the largest the whole builder's (6.7-9.2 ms).
-- The byte ceilings are the figures measured then plus some 10% (the same to the byte over every run);
-- the steps a ceiling.

local RECIPES_SHIPPED, RECIPES_LARGE = 2494, 5000
local RECIPES_CEILINGS = { rows = 2600000, rows2x = 5200000, indexOneGo = 6620000, indexStep = 6620000,
  steps = 8 }

do
  local Recipes = mocks.LibStub("LibKa0s-Recipes-1.0")
  local LargeRecipes = dofile("tests/fixture_recipes_large.lua")
  local saved = { data = Recipes.__data, built = Recipes.__built, job = Recipes.__job }
  local builder
  local function install()
    Recipes.__data = LargeRecipes.seam(RECIPES_LARGE)
    Recipes.__built, Recipes.__job = nil, nil
  end
  for _, c in ipairs({ { "recipes.rows", RECIPES_SHIPPED, "step" }, { "recipes.rows2x", RECIPES_LARGE, "frame" } }) do
    local name, n, kind = c[1], c[2], c[3]
    IBB:check(kind, name, function()
      local count = 0
      for _ in pairs(builder()) do count = count + 1 end
      return count
    end, { iters = 5, setup = function() builder = LargeRecipes.builder(n) end,
      exact = { rows = n }, ceilings = { bytes = RECIPES_CEILINGS[name:sub(9)] } })
  end
  IBB:frame("recipes.indexOneGo", function() return Recipes.Count() end, {
    iters = 3, setup = install, exact = { rows = RECIPES_LARGE },
    ceilings = { bytes = RECIPES_CEILINGS.indexOneGo } })
  IBB:stepped("recipes.indexStep", function(budget) return Recipes.IndexStep(budget) end, {
    start = install, counters = { rows = function() return Recipes.__built and Recipes.__built.count or 0 end },
    exact = { rows = RECIPES_LARGE },
    ceilings = { bytes = RECIPES_CEILINGS.indexStep, steps = RECIPES_CEILINGS.steps } })
  Recipes.__data, Recipes.__built, Recipes.__job = saved.data, saved.built, saved.job
end

end
