-- tests/test_kit_degradation.lua -- Kit.assertDegradation, what a host's stub of a Forever major answers
-- (kit revision 83, LK-144A, LibKa0s#144).
--
-- red under: kit revision 82, which has no such check.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertErrorMatches = T.test, T.assertEqual, T.assertTrue, T.assertErrorMatches

local Kit = dofile("tests/_kit/framework.lua")
local FDB = dofile("tests/_kit/mock_foreverdb.lua")

local FOREVERDB, RECIPES = "LibKa0s-ForeverDB-1.0", "LibKa0s-Recipes-1.0"

--- A stub that answers everything as documented, built from the data.
local function rightStub(major)
  local stub = {}
  for _, c in ipairs(Kit.DEGRADATION[major]) do
    if c.want then
      stub[c.member] = function() return unpack(c.want, 1, c.want.n) end
    else
      stub[c.member] = c.value
    end
  end
  if major == FOREVERDB then stub.LoadMoment = function(full) return full and "never" or "use" end end
  return stub
end

local function messageOf(stub, major, label)
  local ok, err = pcall(Kit.assertDegradation, stub, major, label)
  assertEqual(ok, false, "the check failed")
  return tostring(err)
end

local function assertHas(text, part) assertTrue(text:find(part, 1, true) ~= nil, part .. " in: " .. text) end

test("kit degradation: the check is on the kit table and published by Kit.expose", function()
  assertEqual(type(Kit.assertDegradation), "function")
  assertEqual(type(T.assertDegradation), "function")
end)

test("kit degradation: a right stub passes", function()
  T.assertDegradation(rightStub(FOREVERDB), FOREVERDB)
  T.assertDegradation(rightStub(RECIPES), RECIPES, "the host's Recipes stub")
  -- written by hand, as a host writes one: nothing returned is nil, and extra members are the host's own
  T.assertDegradation({
    VendorPrice = function() end, VendorPriceAt = function() return nil end, DropsOf = function() return {} end,
    Status = function() return { present = false, loaded = false } end, LOAD_DELAY = 5, HostHelper = function() return 1 end,
  }, FOREVERDB)
end)

test("kit degradation: a wrong value, a wrong second value and an extra key are all in one message", function()
  local stub = rightStub(FOREVERDB)
  stub.IsLoaded  = function() return true end
  stub.LoadFull  = function() return false, "client" end
  stub.Status    = function() return { present = false, loaded = false, sources = {} } end
  local msg = messageOf(stub, FOREVERDB, "MyAddon")
  assertHas(msg, "MyAddon: the stub does not answer as documented in 3 place(s)")
  assertHas(msg, "IsLoaded() answered true, not false")
  assertHas(msg, 'LoadFull() answered false, "client", not false, "missing"')
  assertHas(msg, "Status() answered { loaded = false, present = false, sources = {} }, not { loaded = false, present = false }")
end)

test("kit degradation: a missing key, an argument read, a raise, a non-function and a constant are named too", function()
  local msg = messageOf({
    DescribeSources = function() return {}, { unnamed = 0 } end,
    LoadMoment = function() return "use" end,
    Meta = function() error("boom") end,
    NPC = false,
    LOAD_DELAY = 6,
    ChanceText = function() return nil, 1 end,
  }, FOREVERDB)
  assertHas(msg, "in 6 place(s)")
  assertHas(msg, "DescribeSources() answered {}, { unnamed = 0 }, not {}, { test = 0, unnamed = 0 }")
  assertHas(msg, 'LoadMoment(true) answered "use", not "never"')
  assertHas(msg, "Meta() raised")
  assertHas(msg, "NPC is a boolean, not a function")
  assertHas(msg, "LOAD_DELAY is 6, not 5")
  assertHas(msg, "ChanceText() answered nil, 1, not nil")
end)

test("kit degradation: a missing member is not reported", function()
  Kit.assertDegradation({}, FOREVERDB)
  Kit.assertDegradation({ Count = function() return 0 end }, RECIPES)
end)

test("kit degradation: an unknown major and a stub that is no table raise", function()
  assertErrorMatches(function() Kit.assertDegradation({}, "LibKa0s-Nothing-1.0") end, "no documented answers")
  assertErrorMatches(function() Kit.assertDegradation({}, nil) end, "no documented answers")
  assertErrorMatches(function() Kit.assertDegradation(nil, RECIPES, "MyAddon") end, "MyAddon: the stub is a nil")
end)

test("kit degradation: every public member of the two live majors is in the data", function()
  for major, live in pairs({ [FOREVERDB] = T.foreverdb, [RECIPES] = T.recipes }) do
    local listed = {}
    for _, c in ipairs(Kit.DEGRADATION[major]) do listed[c.member] = true end
    local missing = {}
    for _, m in ipairs(T.publicMembers(live)) do
      if not listed[m.name] then missing[#missing + 1] = m.name end
    end
    assertEqual(table.concat(missing, ","), "", major .. ": add each to testkit/degradation.lua and the API document")
  end
end)

test("kit degradation: the live library with no ForeverDB answers the same for every plain read", function()
  -- The scheduler, the statuses and the index members say more live (hosts, seven indexes), and LoadFull
  -- names the base as what is missing, so those are the stub's alone.
  local STUB_ONLY = { ScheduleLoad = true, RequestLoad = true, WithdrawLoad = true, LoadStats = true, LoadLine = true,
    LoadMoment = true, IndexStatus = true, IndexReady = true, Status = true,
    LoadFull = true }
  local lib, live = T.foreverdb, {}
  for _, c in ipairs(Kit.DEGRADATION[FOREVERDB]) do
    if not STUB_ONLY[c.member] then live[c.member] = lib[c.member] end
  end
  local fake = FDB.install(T.mocks, { preset = "missing", client = "forever", full = "missing" })
  lib.__reset()
  local ok, err = pcall(Kit.assertDegradation, live, FOREVERDB, "live")
  fake.restore()
  lib.__reset()
  if not ok then error(err, 0) end
end)
