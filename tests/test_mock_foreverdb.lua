-- tests/test_mock_foreverdb.lua -- the kit's opt-in fake of the ForeverDB data addon (revision 61,
-- testkit/mock_foreverdb.lua).
--
-- What a consumer's suite leans on: each preset's C_AddOns answers, the global handed over AT the
-- load and never before it, the load count, the consumer's own C_AddOns members kept, the client
-- constants, and a restore that puts everything back. Every case builds a fresh mock, for the
-- reason `tests/test_mock_record.lua` gives.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil = T.test, T.assertEqual, T.assertTrue,
  T.assertFalse, T.assertNil
local assertErrorMatches = T.assertErrorMatches

local buildMocks = dofile("tests/wow_mock.lua")
local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local I = FDB.IDS

test("foreverdb mock: present hands the database over at the load, and counts it", function()
  local M = buildMocks()
  local fake = FDB.install(M)
  assertEqual(fake.preset, "present")
  assertTrue(M.C_AddOns.DoesAddOnExist("ForeverDB"))
  assertFalse((M.C_AddOns.IsAddOnLoaded("ForeverDB")))
  assertNil(M.ForeverDB, "a LoadOnDemand global does not exist before its load")
  assertEqual(M.C_AddOns.GetAddOnMetadata("ForeverDB", "Version"), FDB.VERSION, "readable unloaded")
  local ok, reason = M.C_AddOns.LoadAddOn("ForeverDB")
  assertTrue(ok); assertNil(reason)
  assertEqual(fake.loads, 1)
  assertTrue(M.ForeverDB == fake.data, "the database is the global now")
  assertTrue((M.C_AddOns.IsAddOnLoaded("ForeverDB")))
  fake.restore()
end)

test("foreverdb mock: missing, loadfails and reshaped answer as the client does", function()
  local M = buildMocks()
  local fake = FDB.install(M, { preset = "missing" })
  assertFalse(M.C_AddOns.DoesAddOnExist("ForeverDB"))
  assertEqual(select(5, M.C_AddOns.GetAddOnInfo("ForeverDB")), "MISSING")
  assertEqual(select(2, M.C_AddOns.LoadAddOn("ForeverDB")), "MISSING")
  assertNil(M.ForeverDB); assertNil(fake.data)
  fake.restore()

  fake = FDB.install(M, { preset = "loadfails" })
  assertTrue(M.C_AddOns.DoesAddOnExist("ForeverDB"))
  assertEqual(select(5, M.C_AddOns.GetAddOnInfo("ForeverDB")), "DISABLED")
  local ok, reason = M.C_AddOns.LoadAddOn("ForeverDB")
  assertFalse(ok); assertEqual(reason, "DISABLED"); assertEqual(fake.loads, 1)
  assertNil(M.ForeverDB)
  fake.restore()

  fake = FDB.install(M, { preset = "reshaped" })
  assertTrue((M.C_AddOns.LoadAddOn("ForeverDB")))
  assertEqual(M.ForeverDB, "ForeverDB", "loaded, and not a table")
  fake.restore()
  assertErrorMatches(function() FDB.install(M, { preset = "absent" }) end, "unknown preset")
end)

test("foreverdb mock: the consumer's own C_AddOns members survive, and restore puts them back", function()
  local M = buildMocks()
  local before = M.C_AddOns
  local fake = FDB.install(M, { preset = "present" })
  assertEqual(M.C_AddOns.GetAddOnMetadata("Host", "Version"), "1.2.3", "the mock's own answer")
  assertFalse(M.C_AddOns.DoesAddOnExist("SomethingElse"))
  assertEqual(select(2, M.C_AddOns.LoadAddOn("SomethingElse")), "MISSING")
  assertEqual(fake.loads, 0, "only ForeverDB's loads count")
  fake.restore()
  assertTrue(M.C_AddOns == before, "the mock's table again")
  assertNil(M.ForeverDB)
end)

test("foreverdb mock: loaded and loadNow model another addon's load", function()
  local M = buildMocks()
  local fake = FDB.install(M, { loaded = true })
  assertTrue((M.C_AddOns.IsAddOnLoaded("ForeverDB")))
  assertTrue(M.ForeverDB == fake.data); assertEqual(fake.loads, 0)
  fake.restore()
  fake = FDB.install(M)
  fake.loadNow()
  assertTrue(M.ForeverDB == fake.data); assertEqual(fake.loads, 0, "not this addon's load")
  fake.restore()
end)

test("foreverdb mock: client sets the project constants and restore puts them back", function()
  local M = buildMocks()
  M.WOW_PROJECT_ID, M.WOW_PROJECT_CAMELOT = 7, 8
  local fake = FDB.install(M, { client = "forever" })
  assertEqual(M.WOW_PROJECT_ID, 18); assertEqual(M.WOW_PROJECT_CAMELOT, 18)
  fake.restore()
  assertEqual(M.WOW_PROJECT_ID, 7); assertEqual(M.WOW_PROJECT_CAMELOT, 8)
  fake = FDB.install(M, { client = "retail" })
  assertEqual(M.WOW_PROJECT_ID, 1); assertNil(M.WOW_PROJECT_CAMELOT)
  fake.restore()
  assertErrorMatches(function() FDB.install(M, { client = "classic" }) end, "unknown client")
end)

test("foreverdb mock: the fixture is fresh per call, invented, and in ForeverDB's shape", function()
  local a, b = FDB.fixture(), FDB.fixture()
  assertTrue(a ~= b and a.npc ~= b.npc, "a fresh copy each time")
  for role, n in pairs(I) do
    if role:sub(1, 3) == "map" then
      assertTrue(n >= 9901 and n <= 9909, role .. " is in the invented map range")
    elseif role == "continent" then
      assertEqual(n, 99, "the one invented continent number (revision 65)")
    else
      assertTrue(n >= 990000 and n <= 990999, role .. " is in the invented id range")
    end
  end
  for key in pairs(a.umaa) do assertTrue(key >= 990000 and key <= 990999, "umaa keys are invented") end
  assertEqual(type(a.npc[I.gnoll][1]), "string", "rows are positional")
  assertEqual(#a.drop[I.blade] % 2, 0, "drop lists are flat pairs")
  assertTrue(a.spm["c" .. I.gnoll] ~= nil and a.spm["o" .. I.crate] ~= nil, "c<id> and o<id> keys")
  assertEqual(a.qg[I.errand][1], "c" .. I.gnoll)
  assertEqual(#a.umaa[990402], 13, "umaa rows carry thirteen positions")
  assertEqual(a.spw["c" .. I.wanderer][1][1], I.continent, "an spw run starts with its continent")
  assertTrue(a.spm["c" .. I.wanderer] == nil, "the wanderer has world coordinates alone")
  assertEqual(a.vendx[I.vendor][I.blade].p, 1400, "vendx prices are keyed p")
  local f1, f2 = FDB.fullFixture(), FDB.fullFixture()
  assertTrue(f1 ~= f2 and f1.spz ~= f2.spz, "the Full database is fresh per call too")
  assertTrue(f1.spz["c" .. I.gnoll][I.mapB] ~= nil and a.spm["c" .. I.gnoll][I.mapB] == nil,
    "the gnoll's spz row differs from its spm row")
end)

test("foreverdb mock: the ForeverDB_Full fake answers per preset and is counted apart (revision 65)", function()
  local M = buildMocks()
  local fake = FDB.install(M)
  assertFalse(M.C_AddOns.DoesAddOnExist("ForeverDB_Full"), "no opts.full: the name is the mock's own")
  assertEqual(fake.fullLoads, 0)
  fake.restore()

  local loads = 0
  fake = FDB.install(M, { full = "present", onFullLoad = function() loads = loads + 1 end })
  assertTrue(M.C_AddOns.DoesAddOnExist("ForeverDB_Full"))
  local _, _, _, loadable, reason = M.C_AddOns.GetAddOnInfo("ForeverDB_Full")
  assertTrue(loadable); assertEqual(reason, "DEMAND_LOADED", "LoadOnDemand, as the client says it")
  assertNil(M.ForeverDBFull, "nothing before the load")
  assertTrue((M.C_AddOns.LoadAddOn("ForeverDB_Full")))
  assertEqual(fake.fullLoads, 1); assertEqual(fake.loads, 0, "counted apart from the base")
  assertEqual(loads, 1, "onFullLoad ran inside the load")
  assertTrue(M.ForeverDBFull == fake.fullData)
  assertTrue((M.C_AddOns.IsAddOnLoaded("ForeverDB_Full")))
  fake.restore()
  assertNil(M.ForeverDBFull, "restore puts the global back")

  fake = FDB.install(M, { full = "disabled" })
  local _, _, _, dl, dr = M.C_AddOns.GetAddOnInfo("ForeverDB_Full")
  assertFalse(dl); assertEqual(dr, "DISABLED")
  assertEqual(select(2, M.C_AddOns.LoadAddOn("ForeverDB_Full")), "DISABLED")
  fake.restore()

  fake = FDB.install(M, { full = "loadfails", fullReason = "INTERFACE_VERSION" })
  assertEqual(select(2, M.C_AddOns.LoadAddOn("ForeverDB_Full")), "INTERFACE_VERSION")
  assertNil(M.ForeverDBFull)
  fake.restore()

  fake = FDB.install(M, { full = "reshaped" })
  M.C_AddOns.LoadAddOn("ForeverDB_Full")
  assertEqual(M.ForeverDBFull, "ForeverDBFull", "loaded, and not a table")
  fake.restore()

  fake = FDB.install(M, { full = "present", fullLoaded = true })
  assertTrue(M.ForeverDBFull == fake.fullData, "another addon loaded it")
  assertEqual(fake.fullLoads, 0)
  fake.restore()
  assertErrorMatches(function() FDB.install(M, { full = "absent" }) end, "unknown full preset")
end)

test("foreverdb mock: Full's source rows outnumber the base's for the ore, every id invented (revision 69)", function()
  local a, f = FDB.fixture(), FDB.fullFixture()
  assertEqual(a.item[I.ore][1], "Invented Ore")
  assertEqual(#a.drop[I.ore], 2, "the base names one creature")
  assertEqual(#f.drop[I.ore], 6, "Full names three")
  assertTrue(a.odrop[I.ore] == nil and f.odrop[I.ore] ~= nil, "only Full names an object")
  assertEqual(#a.vend[I.ore], 1); assertEqual(#f.vend[I.ore], 2)
  assertEqual(f.vendx[I.trainer][I.ore].s, 3, "Full's vendx entry carries a stock")
  assertEqual(#f.skin[I.leather], #a.skin[I.leather] + 2, "a third creature skins the leather")
  assertTrue(f.drop[I.blade] == nil, "Full has no blade row")
  for _, name in ipairs({ "drop", "odrop", "vend", "skin" }) do
    for itemID, list in pairs(f[name]) do
      assertTrue(itemID >= 990000 and itemID <= 990999, name .. ": invented item id")
      for _, v in ipairs(list) do
        assertTrue(v == 0 or v <= 10000 or (v >= 990000 and v <= 990999), name .. ": invented value")
      end
    end
  end
end)

test("foreverdb mock: the creature lookups' tables are invented and in ForeverDB's shape (revision 77)", function()
  local a, f = FDB.fixture(), FDB.fullFixture()
  local function invented(n) return type(n) == "number" and n >= 990000 and n <= 990999 end
  for _, name in ipairs({ "nsvc", "gold", "rarenpc", "trainer", "vlim", "qflag", "qgone", "qrw", "iprice", "recipe" }) do
    assertEqual(type(a[name]), "table", name .. " is in the base")
    for key in pairs(a[name]) do assertTrue(invented(key), name .. ": invented key") end
  end
  for _, name in ipairs({ "spell", "iprice", "gold", "nsvc", "vlim" }) do
    for key in pairs(f[name]) do assertTrue(invented(key), "Full " .. name .. ": invented key") end
  end
  assertTrue(a.spell == nil and f.spell[I.brew].n ~= nil, "spell names are Full's alone, as in ForeverDB")
  assertEqual(a.nsvc[I.vendor], "vrq", "nsvc rows are letters")
  assertEqual(#a.gold[I.gnoll], 4, "gold rows carry four positions")
  assertEqual(a.rarenpc[I.stalker].r, 2, "rarenpc rows are keyed")
  assertEqual(a.trainer[I.artisan].t, 2); assertEqual(#a.trainer[I.artisan].s[I.brew], 4)
  assertEqual(a.recipe[I.brew].m, I.tonic)
  assertEqual(a.qx[I.hunt][8][2], I.stalker, "qx position 8 holds creature objectives")
  assertEqual(a.qx[I.hunt][9][1], I.crate, "qx position 9 holds object objectives")
  assertEqual(a.vlim[I.vendor][I.blade][2], 3600, "vlim entries are { count, restock seconds }")
  assertTrue(f.nsvc[I.vendor] ~= a.nsvc[I.vendor] and f.iprice[I.pelt][1] ~= a.iprice[I.pelt][1],
    "Full's rows differ from the base's")
  for _, word in ipairs({ "blade", "fixture", "cop" }) do
    for _, itemID in ipairs({ I.fang, I.pelt, I.tonic, I.pattern }) do
      assertTrue(not a.item[itemID][1]:lower():find(word, 1, true), "a new item name holds " .. word)
    end
  end
end)
