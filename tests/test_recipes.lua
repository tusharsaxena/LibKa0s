-- tests/test_recipes.lua -- LibKa0s-Recipes-1.0 minor 1 (Ka0s TradeCraft's plan, Task 0b): the recipe
-- table and the gathering nodes moved from Ka0s Item Search, with the lazy accessors Get, ByReagent,
-- ByMade, GatherNode, Count and Build.
--
-- Every case but the last two installs the kit's fake (tests/_kit/mock_recipes.lua, kit revision
-- 70), so it reads the same six invented recipes under both kit profiles and counts the builder's
-- runs. The last two read the shipped table: RecipesForever.lua and GatherNodes.lua register on WoW
-- Forever alone, so the case loads both files again with the Forever project constants set.

local T = _G.LK_TEST
local mocks = T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local MR = dofile("tests/_kit/mock_recipes.lua")
local I = MR.IDS

local function R() return mocks.LibStub("LibKa0s-Recipes-1.0", true) end

local function with(opts, fn)
  assertTrue(R() ~= nil, "LibKa0s-Recipes-1.0 is registered")
  local fake = MR.install(mocks, opts)
  local ok, err = pcall(fn, R(), fake)
  fake.restore()
  if not ok then error(err, 0) end
end

local function list(t)
  local out = {}
  for _, v in ipairs(t) do out[#out + 1] = tostring(v) end
  return table.concat(out, ",")
end

test("Recipes: Get returns reagents and madeMin/madeMax", function()
  with(nil, function(lib)
    local rec = lib.Get(I.potion)
    assertEqual(rec.skillLine, 171, "skill line")
    assertEqual(rec.made, I.potionItem, "made")
    assertEqual(rec.madeMin, 2, "madeMin")
    assertEqual(rec.madeMax, 3, "madeMax")
    assertEqual(rec.reagents[I.herb], 2, "herb count")
    assertEqual(rec.reagents[I.vial], 1, "vial count")
    assertEqual(rec.taught, I.scroll, "taught")
    assertNil(lib.Get(990999), "an unknown spell")
    assertNil(lib.Get("990303"), "a string is no id")
    assertEqual(lib:Get(I.potion), rec, "the colon call answers the same record")
  end)
end)

test("Recipes: ByMade reverse index", function()
  with(nil, function(lib)
    assertEqual(list(lib.ByMade(I.bar)), list({ I.smelt, I.smeltAlt }), "both bar recipes, ascending")
    assertEqual(list(lib.ByMade(I.daggerItem)), tostring(I.dagger), "the dagger")
    assertEqual(#lib.ByMade(I.ore), 0, "nothing makes the ore")
    assertEqual(list(lib:ByMade(I.bar)), list({ I.smelt, I.smeltAlt }), "colon call")
  end)
end)

test("Recipes: ByReagent", function()
  with(nil, function(lib)
    assertEqual(list(lib.ByReagent(I.herb)), list({ I.potion, I.dagger }), "the herb's two recipes")
    assertEqual(list(lib.ByReagent(I.ore)), list({ I.smelt, I.smeltAlt }), "the ore's")
    assertEqual(#lib.ByReagent(I.daggerItem), 0, "the dagger is no reagent")
  end)
end)

-- LKA-20 (F-006 of docs/reviews/2026-12-08/): minor 1's shared empty answer raised on `t[k] = v`
-- only, and table.insert / rawset wrote straight through it, so the next host's empty answer was not
-- empty. From minor 2 each empty answer is a fresh table: a host may keep or fill it, and no other
-- caller sees the write.
-- red under: Recipes minor 1 (one shared table; table.insert lands in every later empty answer)
test("Recipes: an empty answer survives a host's table.insert, rawset and assignment", function()
  with(nil, function(lib)
    local a = lib.ByReagent(990998)
    assertEqual(type(a), "table"); assertEqual(#a, 0, "empty")
    table.insert(a, 7)
    rawset(a, 2, 8)
    a[3] = 9
    assertEqual(#lib.ByReagent(990998), 0, "the next empty answer is still empty")
    assertEqual(#lib.ByMade(990998), 0, "ByMade's too")
    assertEqual(#lib.ByMade(nil), 0, "nil asks for nothing")
    assertEqual(next(lib.ByReagent("x")), nil, "a non-number id: an empty table, nothing in it")
    assertTrue(lib.ByReagent(990998) ~= lib.ByReagent(990998), "a fresh table each call")
  end)
end)

test("Recipes: GatherNode by name", function()
  with(nil, function(lib)
    local n = lib.GatherNode("Fixture Vein")
    assertEqual(n.prof, "mining", "prof")
    assertEqual(n.skill, 65, "skill")
    assertEqual(lib.GatherNode("Fixture Bloom").prof, "herbalism", "a herb")
    assertNil(lib.GatherNode("Nowhere Vein"), "an unknown name")
    assertNil(lib.GatherNode(42), "a number is no name")
  end)
end)

-- -- GatherNode by object id (LK-176, LibKa0s#176) ----------------------------------------------------
--
-- ForeverDB's own API answers GetGatherNode(id); the stand-in here answers invented rows.

local LIVE = {
  [990701] = { kind = "m", skill = 77 },    -- both fields
  [990702] = { kind = "m" },                -- no skill known
  [990703] = { kind = "h" },
  [990704] = { kind = "f" },                -- a fishing pool
  [990705] = { skill = 88 },                -- no kind
  [990706] = { kind = "z", skill = "x" },   -- neither reads
  [990707] = { kind = "m", skill = 0 },
  [990708] = "x",
}

--- `fn(lib)` with ForeverDB as `opts` says (mock_foreverdb.lua's options) and `api` as its public API.
local function withLive(opts, api, fn)
  local FDB = dofile("tests/_kit/mock_foreverdb.lua")
  local fake, saved = FDB.install(mocks, opts), mocks.ForeverDBAPI
  T.foreverdb.__reset()
  mocks.ForeverDBAPI = api
  local ok, err = pcall(with, nil, fn)
  mocks.ForeverDBAPI = saved
  fake.restore()
  T.foreverdb.__reset()
  if not ok then error(err, 0) end
end

local LOADED = { client = "forever", loaded = true }
local function liveAPI() return { GetGatherNode = function(id) return LIVE[id] end } end
local function node(n) return n and tostring(n.prof) .. "/" .. tostring(n.skill) or "nil" end

-- red under: Recipes minor 5 (the id was not read)
test("Recipes: GatherNode by object id asks ForeverDB first", function()
  withLive(LOADED, liveAPI(), function(lib)
    assertEqual(node(lib.GatherNode("Fixture Vein", 990701)), "mining/77", "ForeverDB's skill, not the list's 65")
    assertEqual(node(lib.GatherNode("Nowhere Vein", 990701)), "mining/77", "a name the list lacks")
    assertEqual(node(lib.GatherNode(nil, 990701)), "mining/77", "no name")
    assertEqual(node(lib:GatherNode("Nowhere Vein", 990701)), "mining/77", "a colon call")
    assertEqual(node(lib.GatherNode("Fixture Vein")), "mining/65", "no id: the list")
    assertEqual(node(lib.GatherNode("Fixture Vein", 990799)), "mining/65", "an id ForeverDB lacks")
    assertEqual(node(lib.GatherNode("Fixture Vein", "990701")), "mining/65", "a string is no id")
    assertEqual(node(lib.GatherNode("Fixture Vein", 990708)), "mining/65", "an answer that is no table")
    assertNil(lib.GatherNode("Nowhere Vein", 990799))
  end)
end)

test("Recipes: GatherNode fills what ForeverDB lacks from the list, field by field", function()
  withLive(LOADED, liveAPI(), function(lib)
    assertEqual(node(lib.GatherNode("Fixture Vein", 990702)), "mining/65", "the skill is the list's")
    assertEqual(node(lib.GatherNode("Nowhere Vein", 990702)), "mining/nil", "a kind and no skill anywhere")
    assertEqual(node(lib.GatherNode("Fixture Vein", 990703)), "herbalism/nil", "a vein's skill is no herb's")
    assertEqual(node(lib.GatherNode("Fixture Bloom", 990705)), "herbalism/88", "the kind is the list's")
    assertNil(lib.GatherNode("Nowhere Vein", 990705), "a skill of no known kind")
    assertEqual(node(lib.GatherNode("Fixture Vein", 990706)), "mining/65")
    assertEqual(node(lib.GatherNode("Nowhere Vein", 990707)), "mining/nil", "0 is no skill")
    assertNil(lib.GatherNode("Invented School", 990704), "a fishing pool answers as its name does")
    assertEqual(node(lib.GatherNode("Fixture Vein", 990704)), "mining/65")
    assertEqual(node(lib.GatherNode("Fixture Vein")), "mining/65", "the list itself is not written")
  end)
end)

test("Recipes: GatherNode with an id answers by name when ForeverDB cannot be asked, and never loads it", function()
  local cases = {
    { "not loaded", { client = "forever" }, liveAPI() }, { "missing", { client = "forever", preset = "missing" }, liveAPI() },
    { "reshaped", { client = "forever", preset = "reshaped", loaded = true }, liveAPI() },
    { "Retail", { client = "retail", loaded = true }, liveAPI() },
    { "no API", LOADED, nil }, { "older than GetGatherNode", LOADED, {} }, { "a reshaped API", LOADED, "x" },
  }
  for _, c in ipairs(cases) do
    withLive(c[2], c[3], function(lib)
      assertEqual(node(lib.GatherNode("Fixture Vein", 990701)), "mining/65", c[1])
      assertNil(lib.GatherNode("Nowhere Vein", 990701), c[1])
      assertEqual(T.foreverdb.IsLoaded(), c[2].loaded == true, c[1])
    end)
  end
end)

--- GatherKind's two answers as text, and that there are exactly two.
local function kind(...)
  assertEqual(select("#", ...), 2, "two values")
  local prof, skill = ...
  return tostring(prof) .. "/" .. tostring(skill)
end

test("Recipes gather: the name says fishing or mining, the node says herbalism and the skill", function()
  with(nil, function(lib)
    for _, name in ipairs({ "Invented School", "Floating Wreckage", "Floating Debris", "Oil Spill",
        "Patch of Elemental Water" }) do
      assertEqual(kind(lib.GatherKind(name)), "fishing/nil", name)
    end
    for _, name in ipairs({ "Invented Vein", "Invented Deposit", "Obsidian Chunk" }) do
      assertEqual(kind(lib.GatherKind(name)), "mining/nil", name)
    end
    assertEqual(kind(lib.GatherKind("Fixture Vein")), "mining/65", "a curated vein")
    assertEqual(kind(lib.GatherKind("Fixture Bloom")), "herbalism/1", "a curated herb")
    assertEqual(kind(lib.GatherKind("Invented Chest")), "nil/nil", "any other object")
    for _, bad in ipairs({ "", 5, {}, true }) do assertEqual(kind(lib.GatherKind(bad)), "nil/nil", tostring(bad)) end
    assertEqual(kind(lib.GatherKind(nil)), "nil/nil")
  end)
end)

test("Recipes gather: the item tells a pool from a quest's and a herb by its own name", function()
  with(nil, function(lib)
    assertEqual(kind(lib.GatherKind("Invented Pool")), "fishing/nil", "no item")
    assertEqual(kind(lib.GatherKind("Invented Pool", { classID = 7 })), "fishing/nil")
    assertEqual(kind(lib.GatherKind("Invented Pool", { classID = 12 })), "nil/nil", "a quest item's pool")
    assertEqual(kind(lib.GatherKind("Invented School", { classID = 12 })), "fishing/nil", "a school is one either way")
    local herb = { classID = 7, subclassID = 9, name = "Invented Bloom" }
    assertEqual(kind(lib.GatherKind("Invented Bloom", herb)), "herbalism/nil")
    herb.name = "Another Bloom"
    assertEqual(kind(lib.GatherKind("Invented Bloom", herb)), "nil/nil", "another name")
    assertEqual(kind(lib.GatherKind("Invented Bloom", { classID = 7, subclassID = 5, name = "Invented Bloom" })), "nil/nil")
    assertEqual(kind(lib.GatherKind("Invented Bloom", "Invented Bloom")), "nil/nil", "an item that is no table")
  end)
end)

test("Recipes gather: a node of another profession lends neither its kind nor its skill", function()
  local nodes = { ["Odd Rock"] = { prof = "mining", skill = 9 }, ["Odd Vein"] = { prof = "herbalism", skill = 9 },
    ["Bloom School"] = { prof = "herbalism", skill = 9 }, ["Bad Vein"] = { prof = "mining", skill = "x" } }
  with({ nodes = nodes }, function(lib)
    assertEqual(kind(lib.GatherKind("Odd Rock")), "nil/nil", "a mining node with none of the words, as in Search Master")
    assertEqual(kind(lib.GatherKind("Odd Vein")), "mining/nil")
    assertEqual(kind(lib.GatherKind("Bloom School")), "fishing/nil")
    assertEqual(kind(lib.GatherKind("Bad Vein")), "mining/nil", "a skill that is no number")
  end)
end)

test("Recipes gather: a colon call answers the same", function()
  with(nil, function(lib)
    assertEqual(kind(lib:GatherKind("Fixture Vein")), "mining/65")
    assertEqual(kind(lib:GatherKind("Invented Pool", { classID = 12 })), "nil/nil", "the item comes through")
    assertEqual(kind(lib:GatherKind()), "nil/nil")
  end)
end)

test("Recipes gather: with no data file the name rules still answer, with no skill", function()
  with({ none = true }, function(lib)
    assertEqual(kind(lib.GatherKind("Fixture Vein")), "mining/nil")
    assertEqual(kind(lib.GatherKind("Invented School")), "fishing/nil")
    assertEqual(kind(lib.GatherKind("Fixture Bloom")), "nil/nil", "the herb list is the data file's")
    assertEqual(kind(lib.GatherKind("Fixture Bloom", { classID = 7, subclassID = 9, name = "Fixture Bloom" })),
      "herbalism/nil", "a herb by its item")
  end)
end)

test("Recipes: lazy: nothing built before first call", function()
  with(nil, function(lib, fake)
    assertEqual(fake.builds, 0, "installing builds nothing")
    assertEqual(fake.gatherBuilds, 0, "nor the nodes")
    assertEqual(lib.Build(), MR.BUILD, "Build reads the source's build")
    assertEqual(fake.builds, 0, "and builds nothing either")
    lib.Get(I.smelt); lib.ByMade(I.bar); lib.ByReagent(I.ore); lib.Count()
    assertEqual(fake.builds, 1, "the first lookup builds, once")
    assertEqual(fake.gatherBuilds, 0, "the nodes stay unbuilt until asked")
    lib.GatherNode("Fixture Vein"); lib.GatherNode("Fixture Bloom")
    assertEqual(fake.gatherBuilds, 1, "the nodes build once")
    assertNil(R().__data.rows, "the builder is let go")
  end)
end)

test("Recipes: Enchanting recipe with no made is absent from ByMade", function()
  with(nil, function(lib)
    local rec = lib.Get(I.enchant)
    assertNil(rec.made, "an enchantment makes nothing")
    assertNil(rec.madeMin, "and has no yield")
    for _, item in pairs(I) do
      for _, spell in ipairs(lib.ByMade(item)) do
        assertTrue(spell ~= I.enchant, "the enchantment is in no ByMade list")
      end
    end
    assertEqual(list(lib.ByReagent(I.potionItem)), tostring(I.enchant), "it is still a reagent's user")
  end)
end)

test("Recipes: Count and the cycle are plain data", function()
  with(nil, function(lib)
    assertEqual(lib.Count(), 7, "seven recipes")
    assertEqual(list(lib.ByMade(I.dustA)), tostring(I.cycleA), "dust A")
    assertEqual(list(lib.ByReagent(I.dustA)), tostring(I.cycleB), "dust A feeds dust B")
  end)
end)

test("Recipes: with no source every lookup answers empty", function()
  with({ none = true }, function(lib)
    assertNil(lib.Build(), "Build")
    assertNil(lib.Get(I.smelt), "Get")
    assertEqual(lib.Count(), 0, "Count")
    assertEqual(#lib.ByMade(I.bar), 0, "ByMade")
    assertEqual(#lib.ByReagent(I.ore), 0, "ByReagent")
    assertNil(lib.GatherNode("Fixture Vein"), "GatherNode")
  end)
end)

-- The shipped files, loaded again under the Forever project constants. The paired guards are
-- cleared so the reload runs, and the major's fields are put back afterwards.
local PROJECT = { "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE", "WOW_PROJECT_CAMELOT" }
local GUARDS = { "__data", "__built", "__job", "__gather", "__gatherBuilt", "__dataMinor", "__dataShellMinor",
  "__gatherMinor", "__gatherShellMinor" }

local function withShipped(client, fn)
  local lib = R()
  local savedP, savedG = {}, {}
  for _, k in ipairs(PROJECT) do savedP[k] = mocks[k] end
  for _, k in ipairs(GUARDS) do savedG[k] = lib[k] end
  mocks.WOW_PROJECT_MAINLINE = 1
  mocks.WOW_PROJECT_ID = client == "forever" and 18 or 1
  mocks.WOW_PROJECT_CAMELOT = client == "forever" and 18 or nil
  for _, k in ipairs(GUARDS) do lib[k] = nil end
  T.loader.load("LibKa0s/RecipesForever.lua", nil, mocks)
  T.loader.load("LibKa0s/GatherNodes.lua", nil, mocks)
  local ok, err = pcall(fn, lib)
  for _, k in ipairs(PROJECT) do mocks[k] = savedP[k] end
  for _, k in ipairs(GUARDS) do lib[k] = savedG[k] end
  if not ok then error(err, 0) end
end

test("Recipes: the shipped table registers on WoW Forever and reads as recipes", function()
  withShipped("forever", function(lib)
    assertTrue(lib.Build():match("^1%.") ~= nil, "a WoW Forever build")
    assertTrue(lib.Count() > 2000, "some 2,500 recipes")
    -- Smelt Bronze makes two bars; Coarse Dynamite one to three (the build's Variance).
    local bronze = lib.Get(2659)
    assertEqual(bronze.madeMin, 2, "Smelt Bronze madeMin")
    assertEqual(bronze.madeMax, 2, "Smelt Bronze madeMax")
    local dyn = lib.Get(3931)
    assertEqual(dyn.madeMin, 1, "Coarse Dynamite madeMin")
    assertEqual(dyn.madeMax, 3, "Coarse Dynamite madeMax")
    local bad = 0
    for _, spell in ipairs(lib.ByMade(2841)) do
      if lib.Get(spell).made ~= 2841 then bad = bad + 1 end
    end
    assertEqual(bad, 0, "every ByMade entry makes the item")
    assertTrue(#lib.ByMade(2841) >= 1, "something makes Bronze Bar")
    assertTrue(#lib.ByReagent(2840) >= 1, "Copper Bar is a reagent")
    assertEqual(lib.GatherNode("Copper Vein").prof, "mining", "a vein")
    assertEqual(lib.GatherNode("Peacebloom").prof, "herbalism", "a herb")
  end)
end)

-- LibKa0s#158 (IR-LK-158): the shipped builder is in parts (DATA_MINOR 2), and the stepped build
-- over it answers what a build in one go does.
-- red under: RecipesForever DATA_MINOR 1 (one builder, no parts) and Recipes minor 2 (no IndexStep)
test("Recipes: the shipped table is in parts, and stepping it answers what one go does", function()
  local function snapshot(lib)
    local out = { lib.Count() }
    for _, item in ipairs({ 2840, 2841, 2842, 765, 2447, 3371, 4470 }) do
      out[#out + 1] = table.concat(lib.ByReagent(item), ",") .. "|" .. table.concat(lib.ByMade(item), ",")
    end
    return table.concat(out, ";")
  end
  local stepped, oneGo
  withShipped("forever", function(lib)
    assertEqual(lib.MODULES.RecipesForever, 2, "DATA_MINOR 2")
    assertTrue(type(lib.__data.parts) == "number" and lib.__data.parts >= 10, "some ten parts")
    local saved = mocks.debugprofilestop
    mocks.debugprofilestop = nil
    local steps = 0
    while not lib.IndexStep(0.005) do steps = steps + 1 end
    mocks.debugprofilestop = saved
    assertTrue(steps > lib.Count(), "one entry a step")
    stepped = snapshot(lib)
  end)
  withShipped("forever", function(lib) oneGo = snapshot(lib) end)
  assertEqual(stepped, oneGo)
end)

test("Recipes: the shipped table does not register off WoW Forever", function()
  withShipped("retail", function(lib)
    assertNil(lib.Build(), "no build")
    assertEqual(lib.Count(), 0, "no recipes")
    assertNil(lib.GatherNode("Copper Vein"), "no nodes")
    assertTrue(lib.MODULES.RecipesForever ~= nil and lib.MODULES.GatherNodes ~= nil,
      "both files still register their minors")
  end)
end)
