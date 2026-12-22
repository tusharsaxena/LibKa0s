-- tests/test_fdb_large_fixture.lua -- the large invented ForeverDB that tests/perf.lua measures the
-- creature index builds over (tests/fixture_fdb_large.lua, LibKa0s#147). Its rows are the perf
-- runner's exact ceilings, so the suite pins, at a small scale, that the generator's own count of
-- what it emitted is what each index build reports, stepped or in one go, and that the full size is
-- the order of ForeverDB's base `drop` table. Every row is INVENTED (ForeverDB is GPL-3.0).

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local Large = dofile("tests/fixture_fdb_large.lua")

local INDEXES = { "drops", "skins", "vendors", "quests", "npcNames", "questTitles", "itemNames" }

--- `fn()` with the large fixture at `scale` installed and loaded, no clock; everything put back after.
local function with(scale, fn)
  local data, expect = Large.build(scale)
  local fake = FDB.install(mocks, { client = "forever", data = data, loaded = true })
  local clock = mocks.debugprofilestop
  mocks.debugprofilestop = nil
  fdbLib.__reset()
  local ok, err = pcall(fn, expect, data)
  mocks.debugprofilestop = clock
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

test("fdb large fixture: the full size is ForeverDB's order, 185,000 drop pairs", function()
  local F = Large.FULL
  assertEqual(F.dropItems * F.dropSources, 185000)
end)

test("fdb large fixture: the same scale generates the same tables", function()
  local a, ea = Large.build(0.01)
  local b, eb = Large.build(0.01)
  for _, name in ipairs(INDEXES) do assertEqual(ea[name], eb[name], name) end
  local function sig(t)
    local n, sum = 0, 0
    for k, v in pairs(t) do
      n = n + 1; sum = sum + k
      if type(v) == "table" then for _, x in ipairs(v) do sum = sum + (tonumber(x) or #x) end end
    end
    return n .. ":" .. sum
  end
  for _, name in ipairs({ "drop", "skin", "vend", "qg", "qe", "npc", "quest", "item" }) do
    assertEqual(sig(a[name]), sig(b[name]), name)
  end
end)

test("fdb large fixture: PrepareIndexes reports exactly the rows the generator emitted", function()
  with(0.01, function(expect)
    assertTrue((fdbLib.PrepareIndexes()))
    local s = fdbLib.IndexStatus()
    for _, name in ipairs(INDEXES) do
      assertTrue(expect[name] > 0, name .. " has rows")
      assertEqual(s[name].rows, expect[name], name)
    end
  end)
end)

test("fdb large fixture: the stepped build reports the same rows", function()
  with(0.01, function(expect)
    local done, calls = false, 0
    while not done do
      calls = calls + 1
      assertTrue(calls < 100000, "the stepped build finishes")
      done = fdbLib.PrepareIndexesStep(1)
    end
    local s = fdbLib.IndexStatus()
    for _, name in ipairs(INDEXES) do assertEqual(s[name].rows, expect[name], name) end
  end)
end)

-- The owner's 5 ms a step (PL-LK-R): two builds once ran whole inside one step, some 7 ms each over
-- the full fixture: the name indexes' sort of every id, and the shell's item -> quests index.

test("fdb large fixture: a stepped build sorts no long list in one call", function()
  -- red under: nameIndex's one table.sort over every creature id inside a step
  with(0.1, function()
    local sort, longest, inStep = table.sort, 0, false
    rawset(table, "sort", function(t, cmp)
      if inStep and #t > longest then longest = #t end
      return sort(t, cmp)
    end)
    local ok, err = pcall(function()
      local done = false
      while not done do
        inStep = true
        done = fdbLib.PrepareIndexesStep(1)
        inStep = false
      end
    end)
    rawset(table, "sort", sort)
    if not ok then error(err, 0) end
    assertTrue(longest > 0, "the build sorts")
    assertTrue(longest <= 256, "the longest list one step sorted was " .. longest)
    assertTrue((fdbLib.PrepareIndexes()), "and the index set is current")
  end)
end)

test("fdb large fixture: the shell's item -> quests index is built over several steps", function()
  -- red under: runStep's one kit.questIndexFor() call, a whole build in a step of its own
  with(0.1, function()
    local s, overall
    local after = 0
    repeat
      local done = fdbLib.PrepareIndexesStep(0.005)
      s, overall = fdbLib.IndexStatus()
      local all = true
      for _, name in ipairs(INDEXES) do all = all and s[name].built and s[name].current end
      if all and (after > 0 or not done) then after = after + 1 end
    until done
    assertTrue(after > 2, "the quest index took " .. after .. " steps")
    assertTrue(not overall.pending)
    assertTrue(#fdbLib.QuestsForItem(9200000) > 0, "and it answers")
  end)
end)

test("fdb large fixture: a generated creature answers its drops from the index", function()
  with(0.01, function()
    local rows = fdbLib.DropsOf(9100000)
    assertTrue(#rows > 0, "creature 0 drops something")
    for _, r in ipairs(rows) do assertTrue(r.id >= 9200000 and r.id < 9300000, "an invented item") end
  end)
end)
