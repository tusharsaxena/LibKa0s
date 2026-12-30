-- tests/test_foreverdb_creatures.lua -- LibKa0s-ForeverDB-1.0's creature lookups
-- (ForeverDBCreatures.lua minor 1, on the shell's minor 7; NPC Search, ItemSearch#10): the members
-- that read a reverse index (DropsOf, SkinsInto, VendorItems, QuestsOf, SearchNPCs, SearchQuests),
-- the indexes themselves (built once, refused in combat, rebuilt when a table is swapped or
-- ForeverDB_Full loads) and PrepareIndexes / IndexStatus. The one-row members (Services, Rare,
-- Money, ItemPrice, Trains, QuestInfo) are in tests/test_foreverdb_npc_rows.lua.
--
-- The conventions of tests/test_foreverdb_lookups.lua: every case installs the kit's fake
-- (tests/_kit/mock_foreverdb.lua, kit revision 77, whose stalker, mentor, artisan, fang, pelt, tonic,
-- fangs and lost errand rows these cases read) with the client it means, and resets the adapter's
-- session state before and after. Every row is INVENTED (ForeverDB is GPL-3.0 and this repo is MIT).

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local FDB        = dofile("tests/_kit/mock_foreverdb.lua")
local I          = FDB.IDS

local function with(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local fake = FDB.install(mocks, opts)
  fdbLib.__reset()
  local ok, err = pcall(fn, fake)
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

--- `fn()` with InCombatLockdown answering true, put back after.
local function inCombat(fn)
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(fn)
  mocks.InCombatLockdown = saved
  if not ok then error(err, 0) end
end

local function ids(rows)
  local out = {}
  for _, r in ipairs(rows) do out[#out + 1] = tostring(r.id) end
  return table.concat(out, ",")
end

local function list(...)
  local out = {}
  for _, n in ipairs({ ... }) do out[#out + 1] = tostring(n) end
  return table.concat(out, ",")
end

--- `id:relation` for each QuestsOf row.
local function relations(rows)
  local out = {}
  for _, r in ipairs(rows) do out[#out + 1] = r.id .. ":" .. r.relation end
  return table.concat(out, ",")
end

local LIST_MEMBERS = { "DropsOf", "SkinsInto", "VendorItems" }

--- Every index-backed member answers its empty answer: `{}` (and origin nil for the three that give one).
local function assertEmpty(label, npcID)
  npcID = npcID or I.gnoll
  for _, name in ipairs(LIST_MEMBERS) do
    local rows, origin = fdbLib[name](npcID)
    assertEqual(type(rows), "table", label .. ": " .. name .. " is a table")
    assertNil(next(rows), label .. ": " .. name .. " is empty")
    assertNil(origin, label .. ": " .. name .. "'s origin is nil")
  end
  assertNil(next(fdbLib.QuestsOf(npcID)), label .. ": QuestsOf is empty")
  assertNil(next(fdbLib.SearchNPCs("fixture")), label .. ": SearchNPCs is empty")
  assertNil(next(fdbLib.SearchQuests("fixture")), label .. ": SearchQuests is empty")
end

-- -- registration -------------------------------------------------------------------------------

test("foreverdb creatures: minor 6 pairs on the shell's minor and registers its members", function()
  assertEqual(fdbLib.MODULES.ForeverDBCreatures, 6)
  assertEqual(fdbLib.__creaturesMinor, 6)
  assertEqual(fdbLib.__creaturesShellMinor, fdbLib.MINOR, "built against the live shell")
  for _, name in ipairs({ "DropsOf", "QuestsOf", "SearchNPCs", "SearchQuests", "VendorItems", "Services",
    "Rare", "Money", "ItemPrice", "Trains", "RecipeTaught", "SkinsInto", "QuestInfo", "PrepareIndexes", "PrepareIndexesStep", "IndexStatus", "IndexReady" }) do
    assertEqual(type(fdbLib[name]), "function", name)
  end
end)

test("foreverdb creatures: a shell without the seam gets no creature members", function()
  local M = buildMocks()
  Loader.makeEnv(M)
  local old = M.LibStub:NewLibrary("LibKa0s-ForeverDB-1.0", 6)
  old.MINOR, old.MODULES = 6, { ForeverDB = 6 }
  Loader.loadSource(Loader.readFile("LibKa0s/ForeverDBCreatures.lua"), "@LibKa0s/ForeverDBCreatures.lua", nil, M)
  assertNil(old.DropsOf, "a minor-6 shell publishes no __fdbKit, so the file stands down")
  assertNil(old.MODULES.ForeverDBCreatures)
end)

test("foreverdb creatures: a payload whose Stepper has no Index gets no creature members", function()
  -- red under minor 4, whose stepped build was the file's own
  local M = buildMocks()
  Loader.makeEnv(M)
  for _, name in ipairs({ "Core", "Compat", "Stepper", "ForeverDB", "ForeverDBCreatures" }) do
    Loader.loadSource(Loader.readFile("LibKa0s/" .. name .. ".lua"), "@LibKa0s/" .. name .. ".lua", nil, M)
  end
  local bare = M.LibStub("LibKa0s-ForeverDB-1.0", true)
  assertTrue(bare ~= nil and bare.ItemSources ~= nil, "the shell stands")
  assertNil(bare.DropsOf); assertNil(bare.MODULES.ForeverDBCreatures)
end)

test("foreverdb creatures: the file reads no ForeverDB global and never loads an addon", function()
  local src = {}
  for line in Loader.readFile("LibKa0s/ForeverDBCreatures.lua"):gmatch("[^\n]+") do
    src[#src + 1] = line:gsub("%-%-.*$", "")
  end
  src = table.concat(src, "\n")
  assertFalse(src:find("ForeverDB%s*%[") ~= nil or src:find("ForeverDB%.") ~= nil, "reads ForeverDB itself")
  assertFalse(src:find("ForeverDBFull", 1, true) ~= nil, "reads ForeverDBFull itself")
  assertFalse(src:find("LoadAddOn", 1, true) ~= nil, "calls LoadAddOn")
  assertFalse(src:find("pcall", 1, true) ~= nil, "uses pcall")
  assertFalse(src:find("_G", 1, true) ~= nil, "reads a global through _G")
end)

-- -- degradation --------------------------------------------------------------------------------

test("foreverdb creatures: missing, loadfails, reshaped and Retail answer empty", function()
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" },
    { preset = "present", client = "retail" },
  }) do
    with(opts, function(fake)
      local label = opts.preset .. "/" .. (opts.client or "forever")
      assertEmpty(label)
      assertEqual(fdbLib.PrepareIndexes(), false, label .. ": PrepareIndexes")
      if opts.client == "retail" then assertEqual(fake.loads, 0, "Retail never loads it") end
    end)
  end
end)

test("foreverdb creatures: absent or reshaped tables answer empty, and build nothing", function()
  local D = FDB.fixture()
  D.drop, D.skin, D.vend, D.qg, D.qe, D.qx, D.npc, D.quest = nil, nil, nil, nil, nil, nil, nil, nil
  D.vp, D.vendx, D.vlim, D.item = nil, nil, nil, nil   -- item: the itemNames index's table (minor 3)
  with({ data = D }, function()
    assertEmpty("tables absent")
    local ok = fdbLib.PrepareIndexes()
    assertTrue(ok, "nothing to build is not a failure")
    for name, s in pairs(fdbLib.IndexStatus()) do assertFalse(s.built, name .. " is not built") end
  end)
  D = FDB.fixture()
  D.drop, D.skin, D.vend, D.qg, D.qe, D.qx, D.npc, D.quest = 1, "x", true, 2, 3, 4, 5, 6
  D.vp, D.vendx, D.vlim = 1, 2, 3
  with({ data = D }, function() assertEmpty("tables reshaped") end)
end)

test("foreverdb creatures: a bad id is no answer, and nothing raises", function()
  with({}, function()
    for _, bad in ipairs({ "990001", -1, 0, {}, true, false }) do
      for _, name in ipairs(LIST_MEMBERS) do
        local rows, origin = fdbLib[name](bad)
        assertNil(next(rows), name .. " of a bad id"); assertNil(origin)
      end
      assertNil(next(fdbLib.QuestsOf(bad)), "QuestsOf of a bad id")
    end
    assertNil(next((fdbLib.DropsOf(nil))))
    local rows, origin = fdbLib.DropsOf(990999)
    assertNil(next(rows), "an unknown creature drops nothing"); assertEqual(origin, "base")
    for _, q in ipairs({ 1, {}, true }) do
      assertNil(next(fdbLib.SearchNPCs(q))); assertNil(next(fdbLib.SearchQuests(q)))
    end
  end)
end)

test("foreverdb creatures: a bad id loads nothing", function()
  -- red under: a DropsOf that made its sample reader, which reads ForeverDB, before it looked at the id
  with({}, function(fake)
    for _, name in ipairs(LIST_MEMBERS) do
      fdbLib[name](nil)
      for _, bad in ipairs({ "990001", 0 / 0, -1, 0 }) do fdbLib[name](bad) end
      assertEqual(fake.loads, 0, name .. " of a bad id")
    end
    fdbLib.DropsOf(990001)
    assertEqual(fake.loads, 1, "a real id still does")
  end)
end)

-- -- DropsOf and SkinsInto ----------------------------------------------------------------------

test("foreverdb creatures: DropsOf maps the reversed drop table, most likely first", function()
  with({}, function()
    local rows, origin = fdbLib.DropsOf(I.gnoll)
    assertEqual(ids(rows), list(I.fang, I.blade, I.ore), "by chance")
    assertEqual(origin, "base")
    assertEqual(rows[1].chance, 0.3); assertEqual(rows[2].chance, 0.25); assertEqual(rows[3].chance, 0.1)
    assertEqual(rows[1].name, "Invented Fang"); assertEqual(rows[1].quality, 1)
    assertEqual(rows[2].name, "Fixture Blade"); assertEqual(rows[2].quality, 2)
    rows = fdbLib.DropsOf(I.stalker)
    assertEqual(ids(rows), list(I.fang, I.tonic), "a tie by item id; the bad pair is skipped")
    rows = fdbLib.DropsOf(I.kobold)
    assertEqual(ids(rows), list(I.blade)); assertNil(rows[1].chance, "0 is an unknown rate")
  end)
end)

test("foreverdb creatures: SkinsInto maps the reversed skin table", function()
  with({}, function()
    local rows, origin = fdbLib.SkinsInto(I.gnoll)
    assertEqual(ids(rows), list(I.leather, I.hide)); assertEqual(origin, "base")
    assertEqual(rows[1].chance, 0.25); assertNil(rows[2].chance, "an unknown rate last")
    assertEqual(rows[1].name, "Fixture Leather")
    rows = fdbLib.SkinsInto(I.stalker)
    assertEqual(ids(rows), list(I.pelt)); assertEqual(rows[1].chance, 0.9)
    assertNil(next((fdbLib.SkinsInto(I.vendor))), "skinned into nothing")
  end)
end)

test("foreverdb creatures: answers are fresh tables", function()
  with({}, function(fake)
    local a = fdbLib.DropsOf(I.gnoll)
    a[1].chance, a[1].id, a[2] = 99, 1, nil
    local b = fdbLib.DropsOf(I.gnoll)
    assertTrue(a ~= b and a[1] ~= b[1], "new tables each call")
    assertEqual(ids(b), list(I.fang, I.blade, I.ore)); assertEqual(b[1].chance, 0.3)
    local q = fdbLib.QuestsOf(I.gnoll)
    q[1].flags.gone, q[1].preQuests[1] = "x", 5
    assertEqual(fdbLib.QuestsOf(I.gnoll)[1].flags.gone, false)
    local v = fdbLib.VendorItems(I.vendor)
    v[1].price = 1
    assertEqual(fdbLib.VendorItems(I.vendor)[1].price, 1400)
    assertEqual(fake.data.drop[I.fang][1], I.stalker, "the database itself is untouched")
  end)
end)

-- -- the indexes: built once, keyed to the tables, refused in combat ---------------------------

test("foreverdb creatures: an index is kept with its table and rebuilt when the table is swapped", function()
  with({}, function(fake)
    assertEqual(ids((fdbLib.DropsOf(I.kobold))), list(I.blade))
    fake.data.drop[I.pebble] = { I.kobold, 5000 }
    assertEqual(ids((fdbLib.DropsOf(I.kobold))), list(I.blade), "the same table: the index is kept")
    local swapped = {}
    for k, v in pairs(fake.data.drop) do swapped[k] = v end
    fake.data.drop = swapped
    assertEqual(ids((fdbLib.DropsOf(I.kobold))), list(I.pebble, I.blade), "a new table: rebuilt")
  end)
end)

test("foreverdb creatures: no index is built in combat; the call answers empty and the next builds", function()
  with({ loaded = true }, function()
    inCombat(function()
      assertEmpty("in combat, nothing built")
      assertEqual(select(2, fdbLib.PrepareIndexes()), "combat")
      for name, s in pairs(fdbLib.IndexStatus()) do assertFalse(s.built, name .. " built in combat") end
    end)
    assertEqual(ids((fdbLib.DropsOf(I.gnoll))), list(I.fang, I.blade, I.ore), "out of combat it builds")
    assertTrue(fdbLib.IndexStatus().drops.built)
    assertFalse(fdbLib.IndexStatus().vendors.built, "only the index asked for")
    inCombat(function()
      assertEqual(ids((fdbLib.DropsOf(I.gnoll))), list(I.fang, I.blade, I.ore), "a built index answers")
      assertNil(next((fdbLib.VendorItems(I.vendor))), "an unbuilt one does not")
      assertNil(next(fdbLib.QuestsOf(I.gnoll)), "QuestsOf needs its indexes built")
    end)
  end)
end)

test("foreverdb creatures: after PrepareIndexes every member answers in combat", function()
  with({ loaded = true }, function()
    assertEqual(list(fdbLib.PrepareIndexes()), "true")
    inCombat(function()
      assertEqual(relations(fdbLib.QuestsOf(I.stalker)), I.hunt .. ":kill," .. I.fangs .. ":drop")
      assertEqual(ids((fdbLib.VendorItems(I.vendor))), list(I.blade, I.ore))
      assertEqual(ids((fdbLib.SkinsInto(I.stalker))), list(I.pelt))
      assertEqual(ids(fdbLib.SearchNPCs("stalker")), list(I.stalker))
      assertEqual(ids(fdbLib.SearchQuests("fangs")), list(I.fangs))
    end)
  end)
end)

test("foreverdb creatures: a lookup in combat before the first load loads nothing", function()
  with({}, function(fake)
    inCombat(function()
      assertEmpty("not loaded, in combat")
      assertEqual(fake.loads, 0)
    end)
    assertEqual(#(fdbLib.DropsOf(I.gnoll)), 3)
    assertEqual(fake.loads, 1, "the first call out of combat loads")
  end)
end)

test("foreverdb creatures: IndexStatus names every index, its cost and its origin", function()
  with({}, function()
    local s = fdbLib.IndexStatus()
    local names = {}
    for name, e in pairs(s) do
      names[#names + 1] = name
      assertFalse(e.built); assertNil(e.ms); assertNil(e.kb); assertNil(e.rows); assertNil(e.origin)
    end
    table.sort(names)
    assertEqual(table.concat(names, ","), "drops,itemNames,npcNames,questTitles,quests,skins,vendors")
    mocks.__profileMs = 100
    fdbLib.PrepareIndexes()
    s = fdbLib.IndexStatus()
    for name, e in pairs(s) do
      assertTrue(e.built, name); assertEqual(e.origin, "base", name)
      assertEqual(e.ms, 0, name .. ": measured with debugprofilestop"); assertTrue(e.kb >= 0, name)
    end
    assertEqual(s.drops.rows, 6, "six creature-item pairs in drop; the bad pair skipped")
    assertEqual(s.skins.rows, 4); assertEqual(s.vendors.rows, 3)
    assertEqual(s.npcNames.rows, 8); assertEqual(s.questTitles.rows, 5)
    assertEqual(s.itemNames.rows, 14, "every fixture item with a name (minor 3)")
    assertEqual(s.quests.rows, 8, "gives 3, ends 2 (one repeat), kill 3 (a repeat, a bad id)")
    s.drops.built = false
    assertTrue(fdbLib.IndexStatus().drops.built, "a fresh table")
  end)
end)

test("foreverdb creatures: without debugprofilestop a build keeps its KB and rows alone", function()
  with({}, function()
    local saved = mocks.debugprofilestop
    mocks.debugprofilestop = nil
    local ok, err = pcall(fdbLib.DropsOf, I.gnoll)
    mocks.debugprofilestop = saved
    assertTrue(ok, tostring(err))
    local e = fdbLib.IndexStatus().drops
    assertTrue(e.built); assertNil(e.ms); assertEqual(e.rows, 6)
  end)
end)

-- -- ForeverDB_Full -------------------------------------------------------------------------------

test("foreverdb creatures: loading ForeverDB_Full rebuilds the source indexes from Full's rows", function()
  with({ full = "present" }, function()
    assertNil(next((fdbLib.DropsOf(I.wanderer))), "the base names no drop for the wanderer")
    assertEqual(ids((fdbLib.SkinsInto(I.wanderer))), "")
    assertEqual(ids((fdbLib.VendorItems(I.trainer))), list(I.blade))
    assertTrue(fdbLib.LoadFull())
    local rows, origin = fdbLib.DropsOf(I.wanderer)
    assertEqual(ids(rows), list(I.ore)); assertNil(rows[1].chance); assertEqual(origin, "full")
    rows, origin = fdbLib.DropsOf(I.kobold)
    assertEqual(ids(rows), list(I.ore, I.blade), "Full's ore row; the base's blade row")
    assertEqual(origin, "full")
    rows, origin = fdbLib.DropsOf(I.stalker)
    assertEqual(ids(rows), list(I.fang, I.tonic)); assertEqual(origin, "base", "no row of it from Full")
    rows, origin = fdbLib.SkinsInto(I.wanderer)
    assertEqual(ids(rows), list(I.leather)); assertEqual(rows[1].chance, 0.1); assertEqual(origin, "full")
    rows, origin = fdbLib.VendorItems(I.trainer)
    assertEqual(ids(rows), list(I.blade, I.ore)); assertEqual(origin, "full")
    assertEqual(rows[2].price, 45); assertEqual(rows[2].priceOrigin, "vendx"); assertEqual(rows[2].stack, 3)
    local s = fdbLib.IndexStatus()
    assertEqual(s.drops.origin, "full"); assertEqual(s.skins.origin, "full"); assertEqual(s.vendors.origin, "full")
  end)
end)

test("foreverdb creatures: Full loaded by another addon is read too", function()
  with({ full = "present", fullLoaded = true }, function()
    assertEqual(select(2, fdbLib.DropsOf(I.wanderer)), "full")
  end)
end)

-- -- VendorItems ----------------------------------------------------------------------------------

test("foreverdb creatures: VendorItems reads vend, prices, stacks and limits", function()
  with({}, function()
    local rows, origin = fdbLib.VendorItems(I.vendor)
    assertEqual(ids(rows), list(I.blade, I.ore), "by item id"); assertEqual(origin, "base")
    local blade, ore = rows[1], rows[2]
    assertEqual(blade.name, "Fixture Blade"); assertEqual(blade.quality, 2)
    assertEqual(blade.price, 1400); assertEqual(blade.priceOrigin, "vendx"); assertEqual(blade.stack, 5)
    assertTrue(blade.limited); assertEqual(blade.stock, 2); assertEqual(blade.restock, 3600)
    assertEqual(ore.price, 60); assertEqual(ore.priceOrigin, "vp"); assertEqual(ore.stack, 2)
    assertFalse(ore.limited); assertNil(ore.stock); assertNil(ore.restock)
    rows = fdbLib.VendorItems(I.trainer)
    assertEqual(ids(rows), list(I.blade)); assertEqual(rows[1].price, 1200); assertEqual(rows[1].stack, 1)
    assertNil(next((fdbLib.VendorItems(I.kobold))), "sells nothing")
  end)
end)

test("foreverdb creatures: VendorItems falls back to iprice and adds the vendor's own price rows", function()
  local D = FDB.fixture()
  D.vend[I.fang] = { I.kobold }
  D.vp[I.kobold] = { [I.pelt] = { 70, 0 } }
  D.vlim[I.kobold] = { [I.tonic] = { 0, 60 }, x = { 1, 1 } }
  with({ data = D }, function()
    local rows = fdbLib.VendorItems(I.kobold)
    assertEqual(ids(rows), list(I.fang, I.pelt, I.tonic), "vend, vp and vlim, a bad key skipped")
    assertEqual(rows[1].price, 0); assertEqual(rows[1].priceOrigin, "iprice", "a 0 buy price is a price")
    assertNil(rows[1].stack)
    assertEqual(rows[2].price, 70); assertNil(rows[2].stack, "a stack of 0 is none")
    assertNil(rows[3].price, "iprice's -1 is no price"); assertNil(rows[3].priceOrigin)
    assertFalse(rows[3].limited, "a count of 0 is no limit"); assertNil(rows[3].restock)
  end)
end)

test("foreverdb creatures: Full's vlim row replaces the base's", function()
  with({ full = "present", fullLoaded = true }, function()
    local blade = fdbLib.VendorItems(I.vendor)[1]
    assertEqual(blade.stock, 4); assertEqual(blade.restock, 1800)
  end)
end)

-- ForeverDB's `vendx[npc][item].s` is the purchase stack, not a stock limit: the shipped data has
-- `s = 200` on arrows and `s = 5` on water, and the collector records `{ price, stack, limit }` from
-- GetMerchantItemInfo. Only `vlim` limits an item, so a `vendx` row with no `vlim` row is unlimited.
test("foreverdb creatures: a vendx row with no vlim row is a stack, never a limit", function()
  with({ full = "present", fullLoaded = true }, function()
    local rows = fdbLib.VendorItems(I.trainer)
    local ore
    for _, r in ipairs(rows) do if r.id == I.ore then ore = r end end
    assertTrue(ore ~= nil, "Full's vend names the trainer for the ore")
    assertEqual(ore.price, 45); assertEqual(ore.priceOrigin, "vendx"); assertEqual(ore.stack, 3)
    assertFalse(ore.limited, "vendx's s is no stock"); assertNil(ore.stock); assertNil(ore.restock)
  end)
end)

-- -- QuestsOf -------------------------------------------------------------------------------------

test("foreverdb creatures: QuestsOf gives, ends, kill and drop, by quest then relation", function()
  with({}, function()
    local rows = fdbLib.QuestsOf(I.gnoll)
    assertEqual(relations(rows), I.errand .. ":gives," .. I.fangs .. ":drop," .. I.gone .. ":gives,"
      .. I.gone .. ":kill")
    local errand, fangs, gone = rows[1], rows[2], rows[3]
    assertEqual(errand.title, "Fixture Errand"); assertEqual(errand.level, 12); assertEqual(errand.minLevel, 8)
    assertEqual(errand.races, 5); assertNil(errand.classes); assertNil(next(errand.items))
    assertEqual(fangs.races, 3); assertEqual(#fangs.items, 1)
    assertEqual(fangs.items[1].id, I.fang); assertEqual(fangs.items[1].chance, 0.3)
    assertTrue(fangs.flags.repeatable); assertTrue(fangs.flags.allianceOnly); assertFalse(fangs.flags.hordeOnly)
    assertEqual(fangs.flags.letters, "pA"); assertFalse(fangs.flags.gone)
    assertTrue(gone.flags.gone); assertEqual(gone.flags.letters, "")
    assertEqual(relations(fdbLib.QuestsOf(I.vendor)), I.errand .. ":ends," .. I.fangs .. ":gives,"
      .. I.fangs .. ":ends", "a repeated qe entry answered once")
  end)
end)

test("foreverdb creatures: QuestsOf reads qx's creature objectives and its drop relation", function()
  with({}, function()
    local rows = fdbLib.QuestsOf(I.stalker)
    assertEqual(relations(rows), I.hunt .. ":kill," .. I.fangs .. ":drop")
    local hunt = rows[1]
    assertTrue(hunt.flags.breadcrumb); assertEqual(hunt.flags.letters, "b?", "an unknown letter is kept")
    assertEqual(hunt.classes, 9); assertNil(hunt.races, "a 0 mask is any")
    assertEqual(list(unpack(hunt.preQuests)), list(I.errand, I.summons))
    assertEqual(rows[2].items[1].chance, 0.6)
    assertEqual(relations(fdbLib.QuestsOf(I.kobold)), I.hunt .. ":kill", "a repeat in position 8 once")
    assertNil(next(fdbLib.QuestsOf(I.mentor)), "no quest")
  end)
end)

test("foreverdb creatures: a quest with no quest row is still answered, its title nil", function()
  local D = FDB.fixture()
  D.quest[I.fangs] = nil
  D.qflag[I.fangs] = 5
  with({ data = D }, function()
    local rows = fdbLib.QuestsOf(I.stalker)
    assertEqual(relations(rows), I.hunt .. ":kill," .. I.fangs .. ":drop")
    assertNil(rows[2].title); assertNil(rows[2].level); assertEqual(rows[2].flags.letters, "", "a number is no letters")
  end)
end)

-- -- search ---------------------------------------------------------------------------------------

test("foreverdb creatures: SearchNPCs orders prefix, then length, then id, and honors the limit", function()
  with({}, function()
    local rows = fdbLib.SearchNPCs("FIXTURE")
    assertEqual(ids(rows), list(I.gnoll, I.kobold, I.vendor, I.mentor, I.trainer, I.stalker, I.artisan,
      I.wanderer))
    assertEqual(ids(fdbLib.SearchNPCs("fixture", 3)), list(I.gnoll, I.kobold, I.vendor))
    local s = fdbLib.SearchNPCs("  stalker ")[1]
    assertEqual(s.id, I.stalker); assertEqual(s.name, "Fixture Stalker"); assertEqual(s.subname, "Invented Rare")
    assertEqual(s.minLevel, 30); assertEqual(s.maxLevel, 31); assertEqual(s.rank, 2)
    assertNil(fdbLib.SearchNPCs("kobold")[1].subname)
    assertNil(next(fdbLib.SearchNPCs("s")), "one character")
    assertNil(next(fdbLib.SearchNPCs("st%")), "plain, not a pattern")
  end)
end)

test("foreverdb creatures: a query of digits matches that id first, even before the index", function()
  with({ loaded = true }, function()
    inCombat(function()
      assertEqual(ids(fdbLib.SearchNPCs(tostring(I.stalker))), list(I.stalker), "the id row in combat")
      assertFalse(fdbLib.IndexStatus().npcNames.built, "and no index built for it")
      assertEqual(ids(fdbLib.SearchQuests(tostring(I.hunt))), list(I.hunt))
    end)
    assertEqual(ids(fdbLib.SearchNPCs(tostring(I.kobold), 1)), list(I.kobold))
    assertNil(next(fdbLib.SearchNPCs("990999")), "an unknown id")
  end)
end)

test("foreverdb creatures: SearchQuests searches quest titles", function()
  with({}, function()
    assertEqual(ids(fdbLib.SearchQuests("fixture")), list(I.hunt, I.fangs, I.errand, I.summons, I.gone))
    assertEqual(ids(fdbLib.SearchQuests("errand")), list(I.errand, I.gone))
    local r = fdbLib.SearchQuests("fangs")[1]
    assertEqual(r.title, "Fixture Fangs"); assertEqual(r.level, 30); assertEqual(r.minLevel, 25)
  end)
end)

test("foreverdb creatures: a search too short to answer loads nothing", function()
  with({}, function(fake)
    fdbLib.SearchNPCs("x"); fdbLib.SearchQuests(" y ")
    assertEqual(fake.loads, 0)
    fdbLib.SearchNPCs("fixture")
    assertEqual(fake.loads, 1)
  end)
end)
