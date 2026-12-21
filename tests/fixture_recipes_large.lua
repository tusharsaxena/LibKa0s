-- tests/fixture_recipes_large.lua -- a LARGE invented recipe table for LibKa0s-Recipes-1.0's stepped
-- index build (LibKa0s#158, IR-LK-158): tests/test_recipes_step.lua reads the table, and
-- tests/perf.lua times the data file's builder and the stepped build over it.
--
-- THE DATA IS INVENTED, every row: spells from 9,000,000, items from 8,000,000, names "Invented
-- Recipe <n>". Nothing is copied from the client's tables or from any database addon. What is copied
-- is the SHAPE only: Large.builder(n) compiles a builder written the way tools/seeds/recipes.py
-- writes LibKa0s/RecipesForever.lua's (the same r / yields / shared / teachers helpers, the same call
-- per recipe), so timing it times what the generated file's builder does with n recipes.
--
--   Large.recipes(n)   a fresh table of n recipes, the shape the builder answers.
--   Large.source(n)    the builder's Lua source text, in one function (the generator's shape before
--                      LibKa0s#158).
--   Large.builder(n)   the compiled builder: a function answering a fresh table of n recipes.
--   Large.seam(n, size) the data seam the generator writes from LibKa0s#158: `{ build, rows, parts,
--                      part }`, the builder in parts of at most `size` recipes (default 250) and one
--                      part for the yields / shared / teachers rows, compiled fresh.
--
-- Per recipe i (0-based): skill line LINES[i % 12 + 1]; 1 to 4 reagents out of 3,000 invented items;
-- every ninth makes no item; every twentieth that makes one yields 2 to 4; every fifth is a
-- trainer's, the rest taught by an item, every fiftieth of those by two; every 300th is shared by
-- two professions.

local Large = {}

local LINES = { 171, 164, 185, 333, 202, 129, 165, 197, 182, 186, 356, 393 }

local function reagentsOf(i)
  local out = {}
  for j = 0, i % 4 do out[8000000 + (i * 7 + j * 13) % 3000] = 1 + j end
  return out
end

local function madeOf(i) if i % 9 ~= 0 then return 8500000 + i end end

--- The fields recipe `i` has, in the builder's terms.
local function fields(i)
  local made = madeOf(i)
  local lo, hi
  if made then
    if i % 20 == 0 then lo, hi = 2, 4 else lo, hi = 1, 1 end
  end
  local taught = i % 5 ~= 0 and 8900000 + i or nil
  local taughtBy = (taught and i % 50 == 0) and { taught, 8950000 + i } or nil
  local line = LINES[i % #LINES + 1]
  local lines = i % 300 == 0 and { line, LINES[(i + 1) % #LINES + 1] } or nil
  return line, lines, made, lo, hi, taught, taughtBy
end

function Large.recipes(n)
  local out = {}
  for i = 0, n - 1 do
    local line, lines, made, lo, hi, taught, taughtBy = fields(i)
    out[9000000 + i] = { skillLine = line, skillLines = lines, min = 1, yellow = i % 300,
      gray = i % 300 + 40, made = made, madeMin = lo, madeMax = hi, name = "Invented Recipe " .. i,
      taught = taught, taughtBy = taughtBy, reagents = reagentsOf(i) }
  end
  return out
end

local HELPERS = [[
    local function r(spell, skillLine, min, yellow, gray, made, name, taught, ...)
        local reagents = {}
        for i = 1, select("#", ...), 2 do
            local item, count = select(i, ...)
            reagents[item] = count
        end
        local one = made and 1 or nil
        recipes[spell] = { skillLine = skillLine, min = min, yellow = yellow, gray = gray, made = made,
            madeMin = one, madeMax = one, name = name, taught = taught, reagents = reagents }
    end
    local function yields(spell, lo, hi)
        recipes[spell].madeMin, recipes[spell].madeMax = lo, hi
    end
    local function shared(spell, ...)
        recipes[spell].skillLines = { ... }
    end
    local function teachers(spell, ...)
        recipes[spell].taughtBy = { ... }
    end
]]

--- The r() lines of n recipes and the tail rows (yields, shared, teachers), each one line.
local function callLines(n)
  local calls, tail = {}, {}
  for i = 0, n - 1 do
    local spell = 9000000 + i
    local line, lines, made, lo, hi, taught, taughtBy = fields(i)
    local parts = { spell, line, 1, i % 300, i % 300 + 40, made or "nil", ('"Invented Recipe %d"'):format(i),
      taught or "nil" }
    local rg, items = reagentsOf(i), {}
    for item in pairs(rg) do items[#items + 1] = item end
    table.sort(items)
    for _, item in ipairs(items) do parts[#parts + 1] = item; parts[#parts + 1] = rg[item] end
    for k, v in ipairs(parts) do parts[k] = tostring(v) end
    calls[#calls + 1] = "    r(" .. table.concat(parts, ", ") .. ")\n"
    if made and (lo ~= 1 or hi ~= 1) then tail[#tail + 1] = ("    yields(%d, %d, %d)\n"):format(spell, lo, hi) end
    if lines then tail[#tail + 1] = ("    shared(%d, %d, %d)\n"):format(spell, lines[1], lines[2]) end
    if taughtBy then tail[#tail + 1] = ("    teachers(%d, %d, %d)\n"):format(spell, taughtBy[1], taughtBy[2]) end
  end
  return calls, tail
end

function Large.source(n)
  local calls, tail = callLines(n)
  return "return function()\n    local recipes = {}\n" .. HELPERS .. table.concat(calls) .. table.concat(tail)
    .. "    return recipes\nend\n"
end

function Large.seam(n, size)
  size = size or 250
  local calls, tail = callLines(n)
  local out = { "local recipes\n", HELPERS, "local parts = {\n" }
  for i = 1, #calls, size do
    out[#out + 1] = "function()\n" .. table.concat(calls, "", i, math.min(i + size - 1, #calls)) .. "end,\n"
  end
  if #tail > 0 then out[#out + 1] = "function()\n" .. table.concat(tail) .. "end,\n" end
  out[#out + 1] = [[
}
local function part(i, t) recipes = t; parts[i]() end
local rows = function()
    local t = {}
    for i = 1, #parts do part(i, t) end
    return t
end
return { build = "9.9.9.99999", rows = rows, parts = #parts, part = part }
]]
  local chunk = assert((loadstring or load)(table.concat(out), "=fixture_recipes_large"))
  return chunk()
end

function Large.builder(n)
  local chunk = assert((loadstring or load)(Large.source(n), "=fixture_recipes_large"))
  return chunk()
end

return Large
