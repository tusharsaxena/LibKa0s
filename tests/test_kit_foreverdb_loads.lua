-- tests/test_kit_foreverdb_loads.lua -- the ForeverDB load check (testkit/foreverdb_loads.lua) and the
-- kit suite that runs it (testkit/test_foreverdb_loads.lua), kit revision 78, LibKa0s#150.
--
-- WHAT IT PROVES. That a LoadAddOn call on ForeverDB, ForeverDB_Full, ForeverDB_Locales or any
-- ForeverDB_<Part> is found in every spelling an addon writes it (bare, C_AddOns., a local alias of
-- the namespace or of the function, UIParentLoadAddOn, passed to pcall); that a computed name counts
-- only in a file that names ForeverDB; that comments, other addons, definitions and string mentions
-- are left alone; and that the allowlist excuses by path, refuses a row with no reason and reports a
-- row that excuses nothing. This repo's own live run reads LibKa0s/ForeverDB.lua, the gate, through
-- tests/foreverdb_loads_allow.lua.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local FL = dofile("tests/_kit/foreverdb_loads.lua")

--- The findings in one fixture file, each "line:call(arg)", comma-joined.
local function hits(src)
  local out = {}
  for _, hit in ipairs(FL.scanFile("f.lua", src)) do out[#out + 1] = hit.line .. ":" .. hit.call .. "(" .. hit.arg .. ")" end
  return table.concat(out, ",")
end

test("foreverdb loads: the large addons are ForeverDB and every ForeverDB_<Part>", function()
  assertTrue(FL.isLarge("ForeverDB"))
  assertTrue(FL.isLarge("ForeverDB_Full"))
  assertTrue(FL.isLarge("ForeverDB_Locales"))
  assertTrue(FL.isLarge("ForeverDB_Maps"), "a part ForeverDB adds later is covered")
  assertTrue(not FL.isLarge("ForeverDBX"))
  assertTrue(not FL.isLarge("Blizzard_AuraContainer"))
end)

test("foreverdb loads: every spelling of a load with a literal name is found", function()
  assertEqual(hits('C_AddOns.LoadAddOn("ForeverDB")'), '1:C_AddOns.LoadAddOn("ForeverDB")')
  assertEqual(hits("LoadAddOn('ForeverDB_Full')"), "1:LoadAddOn('ForeverDB_Full')")
  assertEqual(hits('local A = C_AddOns\nlocal ok = A.LoadAddOn( "ForeverDB_Locales" )'),
    '2:A.LoadAddOn("ForeverDB_Locales")')
  assertEqual(hits('UIParentLoadAddOn("ForeverDB")'), '1:UIParentLoadAddOn("ForeverDB")')
  assertEqual(hits('local ok = pcall(C_AddOns.LoadAddOn, "ForeverDB_Full")'),
    '1:C_AddOns.LoadAddOn("ForeverDB_Full")', "passed by reference, the next argument is the name")
  assertEqual(hits('local load = C_AddOns.LoadAddOn\n\nload("ForeverDB")'), '3:load("ForeverDB")',
    "a local alias of the function")
end)

test("foreverdb loads: a computed name counts only in a file that names ForeverDB", function()
  assertEqual(hits('local FULL = "ForeverDB_Full"\nC_AddOns.LoadAddOn(FULL)'), "2:C_AddOns.LoadAddOn(FULL)")
  assertEqual(hits('local PART = "ForeverDB" .. "_Full"\nC_AddOns.LoadAddOn(PART)'), "2:C_AddOns.LoadAddOn(PART)")
  assertEqual(hits('local name = "Blizzard_AuraContainer"\npcall(ca.LoadAddOn, name)'), "",
    "AuraMaster's Compat shape: another addon, no ForeverDB literal")
end)

test("foreverdb loads: comments, other addons, definitions and mentions are not loads", function()
  assertEqual(hits('-- C_AddOns.LoadAddOn("ForeverDB")\n--[[ LoadAddOn("ForeverDB_Full") ]]'), "")
  assertEqual(hits('C_AddOns.LoadAddOn("Blizzard_Collections")'), "")
  assertEqual(hits('local db = "ForeverDB"\nfunction M.LoadAddOn(name) return name end'), "",
    "a definition is not a call")
  assertEqual(hits('local db = "ForeverDB"\nlocal ok = C_AddOns.IsAddOnLoaded(db)\nprint("LoadAddOn(ForeverDB)")'), "")
  assertEqual(hits('local db = "ForeverDB"\nlocal loaded, why = C_AddOns.LoadAddOn("Blizzard_X")'), "",
    "the answer of a call is not an alias")
end)

test("foreverdb loads: a finding prints its file, line, call and reason", function()
  local found = FL.scan({ { "core/Load.lua", '\nlocal FULL = "ForeverDB_Full"\nC_AddOns.LoadAddOn(FULL)' } })
  assertEqual(#found, 1)
  assertEqual(FL.format(found[1]), "core/Load.lua:3: C_AddOns.LoadAddOn(FULL) -- a computed name in a file that names ForeverDB")
end)

test("foreverdb loads: the allowlist excuses by path and reports bad and stale rows", function()
  local found = FL.scan({ { "core/A.lua", 'LoadAddOn("ForeverDB")' }, { "modules/sub/B.lua", 'LoadAddOn("ForeverDB_Full")' } })
  local bad = FL.judge(found, {})
  assertEqual(#bad, 2, "nothing excused without rows")
  local problems, stale
  bad, problems, stale = FL.judge(found, {
    { path = "core/A.lua", reason = "the owner's probe" },
    { path = "modules/", reason = "a folder row" },
    { path = "core/Gone.lua", reason = "stale" },
    { path = "core/B.lua" },
    { reason = "no path" },
  })
  assertEqual(#bad, 0)
  assertEqual(table.concat(problems, ";"), 'allowlist row "core/B.lua" gives no reason;allowlist row 5 names no path')
  assertEqual(table.concat(stale, ";"), 'allowlist row "core/Gone.lua" excuses no load')
  bad = FL.judge(found, { { path = "core/", reason = "x" }, { path = "core/A", reason = "a prefix that is no folder" } })
  assertEqual(bad[1], 'modules/sub/B.lua:1: LoadAddOn("ForeverDB_Full") -- loads ForeverDB_Full')
end)

test("foreverdb loads: this repo's only loads are the gate's own, recorded in the allowlist", function()
  local found = FL.scan(FL.collect(".", { "testkit/", "tools/" }))
  local files = {}
  for _, hit in ipairs(found) do files[hit.file] = true end
  assertTrue(files["LibKa0s/ForeverDB.lua"], "Available() and LoadFull() are the two call sites")
  for file in pairs(files) do assertEqual(file, "LibKa0s/ForeverDB.lua") end
  local bad, problems, stale = FL.judge(found, FL.allowlist("tests/foreverdb_loads_allow.lua"))
  assertEqual(#bad + #problems + #stale, 0)
end)
