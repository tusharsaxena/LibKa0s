-- tests/test_perf_client.lua -- the capture's client and, on WoW Forever, its full identity.
--
-- LibKa0s#136 (LK-136 of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH/). A capture said which
-- client it was taken on only through `interface` (16001 against 120107), and on Forever it recorded
-- the character as its first name with an empty realm, so the report read `who: Traxex-, level 48`.
-- From Perf minor 19 the record's `context` carries `client` ("retail" | "forever"), additive within
-- schema 2, and on Forever with regional names the character is Compat's CharacterKey ("Traxex
-- Silentshot") and the realm its RealmKey (the ruleset, "PvP"). Without LibKa0s-Compat-1.0 the probe
-- answers "retail" and reads the name as it always did: Perf takes no floor on Compat.

local T = _G.LK_TEST
local lib, mocks = T.lib, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local Fixture = dofile("tests/fixture.lua")

--- Installs nil for a key in `with`: "this client does not have that API".
local ABSENT = setmetatable({}, { __tostring = function() return "ABSENT" end })

--- Run `fn` with each key of `fixture` installed in the mock environment (ABSENT removes it), then
--- restore every key and re-raise. A removed key is cleared from the real global table too, because
--- the loader falls back there.
local function with(fixture, fn)
  local saved, savedG = {}, {}
  for key, value in pairs(fixture) do
    saved[key], savedG[key] = mocks[key], rawget(_G, key)
    if rawequal(value, ABSENT) then
      mocks[key] = nil
      rawset(_G, key, nil)
    else
      mocks[key] = value
    end
  end
  local ok, err = pcall(fn)
  for key in pairs(fixture) do
    mocks[key] = saved[key]
    rawset(_G, key, savedG[key])
  end
  if not ok then error(err, 0) end
end

local RULES = { HardcoreRuleset = 1, RPRuleset = 2, PvPRuleset = 3 }
local function names(first, second)
  return function(unit) if unit == "player" then return first, second end end
end

-- The shape the owner's probe measured on 2026-11-08 (Ka0sAddonsCommonTasks
-- docs/2026-11-07-WOW_FOREVER_PORT_STEP5/W1_FOREVER_NAME_PROBE.md), as tests/test_compat.lua has it.
local function forever(extra)
  local f = {
    WOW_PROJECT_ID = 18, WOW_PROJECT_MAINLINE = 1, WOW_PROJECT_CAMELOT = 18,
    GetBuildInfo = function() return "1.60.1", "70790", "Nov  3 2026", 16001 end,
    RegionalUniqueNamesEnabled = function() return true end,
    UnitName = names("Traxex", "Silentshot"),
    UnitNameUnmodified = names("Traxex", "Silentshot"),
    GetRealmName = function() return "CAMWOW AU1 Realm 2 PvP" end,
    Enum = { GameRule = RULES },
    C_GameRules = { IsGameRuleActive = function(rule) return rule == 3 end },
  }
  for k, v in pairs(extra or {}) do f[k] = v end
  return f
end

local function retail(extra)
  local f = {
    WOW_PROJECT_ID = 1, WOW_PROJECT_MAINLINE = 1, WOW_PROJECT_CAMELOT = ABSENT,
    GetBuildInfo = function() return "12.1.7", "71000", "Dec  1 2026", 120107 end,
    RegionalUniqueNamesEnabled = function() return false end,
  }
  for k, v in pairs(extra or {}) do f[k] = v end
  return f
end

--- A LibStub that answers every major but `hidden` (nil, as a payload without that file would).
local function libStubWithout(hidden, shape)
  local real = mocks.LibStub
  return setmetatable({}, {
    __index = real,
    __call = function(_, name, silent)
      if name == hidden then
        if shape then return shape end
        if silent then return nil end
        error("no " .. name, 2)
      end
      return real(name, silent)
    end,
  })
end

local function whoLine(lines)
  for _, line in ipairs(lines) do if line:find("^who:") then return line end end
end
local function clientLine(lines)
  for _, line in ipairs(lines) do if line:find("^client:") then return line end end
end

test("perf client: this is Perf minor 19", function()
  assertEqual(lib.MODULES.Perf, 19, "minor")
  assertEqual(lib.SCHEMA, 2, "additive within schema 2: no schema bump, so no ring is discarded")
end)

test("perf client: Retail records client = retail and keeps Name-Realm", function()
  with(retail(), function()
    local ctx = Fixture.new().Context()
    assertEqual(ctx.client, "retail", "client")
    assertEqual(ctx.character, "Testchar", "character, UnitName's first return as before")
    assertEqual(ctx.realm, "Testrealm", "realm, GetRealmName as before")
    local lines = Fixture.new().ContextLines(ctx)
    assertEqual(clientLine(lines), "client:    Retail (120107)", "the client line")
    assertEqual(lines[1], "client:    Retail (120107)", "and it leads the context lines")
    assertTrue(whoLine(lines):find("^who:       Testchar%-Testrealm, level 80 ") ~= nil,
      "who keeps Name-Realm on Retail: " .. tostring(whoLine(lines)))
  end)
end)

test("perf client: Forever records client = forever, the full name and the ruleset realm", function()
  -- red under minor 18: no client field, character "Traxex", realm "CAMWOW AU1 Realm 2 PvP".
  with(forever(), function()
    local p = Fixture.new()
    local ctx = p.Context()
    assertEqual(ctx.client, "forever", "client")
    assertEqual(ctx.character, "Traxex Silentshot", "Compat's CharacterKey: first name and surname")
    assertEqual(ctx.realm, "PvP", "Compat's RealmKey: the ruleset, not the long realm label")
    local lines = p.ContextLines(ctx)
    assertEqual(clientLine(lines), "client:    WoW Forever (16001)", "the client line")
    assertTrue(whoLine(lines):find("^who:       Traxex Silentshot %(PvP%), level 80 ") ~= nil,
      "who reads Name Surname (Ruleset) on Forever: " .. tostring(whoLine(lines)))
  end)
end)

test("perf client: Forever with no surname or ruleset yet degrades without a dangling separator", function()
  with(forever({ UnitName = names("Traxex"), UnitNameUnmodified = names("Traxex"), C_GameRules = ABSENT,
                 GetRealmName = function() return "" end }), function()
    local p = Fixture.new()
    local ctx = p.Context()
    assertEqual(ctx.character, "Traxex", "the first name alone")
    assertEqual(ctx.realm, "", "no ruleset and an empty realm name: today's read stands")
    local who = whoLine(p.ContextLines(ctx))
    assertTrue(who:find("^who:       Traxex, level 80 ") ~= nil, "no '(?)' and no hyphen: " .. who)
  end)
end)

test("perf client: Forever without regional names keeps today's reads", function()
  -- CharacterKey answers "Name - Realm" when regional names are off, which is not a character field.
  with(forever({ RegionalUniqueNamesEnabled = function() return false end }), function()
    local ctx = Fixture.new().Context()
    assertEqual(ctx.client, "forever", "still the Forever client")
    assertEqual(ctx.character, "Traxex", "UnitName's first return")
    assertEqual(ctx.realm, "CAMWOW AU1 Realm 2 PvP", "GetRealmName")
  end)
end)

test("perf client: without LibKa0s-Compat-1.0 the probe answers retail and today's reads", function()
  with(forever({ LibStub = libStubWithout("LibKa0s-Compat-1.0") }), function()
    local p = Fixture.new()
    local ctx = p.Context()
    assertEqual(ctx.client, "retail", "no Compat: the spec's fallback")
    assertEqual(ctx.character, "Traxex", "UnitName's first return")
    assertEqual(ctx.realm, "CAMWOW AU1 Realm 2 PvP", "GetRealmName")
    assertTrue(whoLine(p.ContextLines(ctx)):find("^who:       Traxex%-CAMWOW") ~= nil, "Name-Realm")
  end)
end)

test("perf client: a Compat with none of the readers is the same as no Compat", function()
  with(forever({ LibStub = libStubWithout("LibKa0s-Compat-1.0", { MINOR = 1 }) }), function()
    local ctx = Fixture.new().Context()
    assertEqual(ctx.client, "retail", "client")
    assertEqual(ctx.character, "Traxex", "character")
  end)
end)

test("perf client: a raising Compat reader never breaks the capture", function()
  local boom = function() error("boom") end
  local shape = { ClientKey = function() return "forever" end, RegionalNames = function() return true end,
                  CharacterKey = boom, RealmKey = boom }
  with(forever({ LibStub = libStubWithout("LibKa0s-Compat-1.0", shape) }), function()
    local ctx = Fixture.new().Context()
    assertEqual(ctx.client, "forever", "client")
    assertEqual(ctx.character, "Traxex", "the reader raised: today's read stands")
    assertEqual(ctx.realm, "CAMWOW AU1 Realm 2 PvP", "and the realm's")
  end)
end)

test("perf client: the record carries context.client and the dump encodes it", function()
  with(forever(), function()
    local p = Fixture.new()
    p.context = p.Context()
    local record = p.BuildRecord("cap")
    assertEqual(record.schema, 2, "schema")
    assertEqual(record.context.client, "forever", "client")
    local json = lib.EncodeJSON(record)
    assertTrue(json:find('"client":"forever"', 1, true) ~= nil, "in the dump: " .. json)
    assertTrue(json:find('"character":"Traxex Silentshot"', 1, true) ~= nil, "the full name")
    assertTrue(json:find('"realm":"PvP"', 1, true) ~= nil, "the ruleset")
  end)
end)

test("perf client: the report prints the record's own interface, not the live client's", function()
  local p = Fixture.new()
  local record = p.BuildRecord("cap")
  record.interface = 16001
  record.context = { character = "Traxex Silentshot", realm = "PvP", class = "Hunter", spec = "Hunter",
                     level = 48, zone = "Z", subZone = "", group = "solo", client = "forever" }
  local lines = p.FormatReport(record)
  assertEqual(lines[2], "client:    WoW Forever (16001)", "under the capture line")
  assertEqual(lines[3], "who:       Traxex Silentshot (PvP), level 48 Hunter Hunter", "who")
end)

test("perf client: a record written before minor 19 reads as it always did", function()
  -- No `client` key: no client line, and the who line keeps its old shape, Forever's dangling hyphen
  -- included, since nothing in the record says which client it was.
  local p = Fixture.new()
  local lines = p.ContextLines({ character = "Traxex", realm = "", class = "Hunter", spec = "Hunter",
                                 level = 48, zone = "Z", subZone = "", group = "solo" }, 16001)
  assertEqual(clientLine(lines), nil, "no client line")
  assertEqual(#lines, 3, "who, where, group")
  assertEqual(lines[1], "who:       Traxex-, level 48 Hunter Hunter", "the old line, byte for byte")
end)

test("perf client: an unknown client key prints as itself, and no interface prints no number", function()
  local p = Fixture.new()
  local ctx = { character = "X", realm = "Y", class = "C", spec = "S", level = 1, zone = "Z", subZone = "",
                group = "solo", client = "classic" }
  assertEqual(clientLine(p.ContextLines(ctx, 0)), "client:    classic", "the raw key, no '(0)'")
end)
