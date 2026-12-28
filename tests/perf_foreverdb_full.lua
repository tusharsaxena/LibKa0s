-- tests/perf_foreverdb_full.lua -- the scenarios of tests/perf.lua where ForeverDB_Full arrives over indexes
-- the base already built, which runs this chunk with its budget table and its mocks:
-- `dofile("tests/perf_foreverdb_full.lua")(IBB, mocks)`. A file of its own, as every new surface's checks
-- are (docs/automated-tests/RESULTS.md, `tests/perf.lua`). Not a suite: the runner never loads it,
-- perf.lua does. What fails the run is perf.lua's header (BUDGET).

return function(IBB, mocks)

local FDB   = dofile("tests/_kit/mock_foreverdb.lua")
local Large = dofile("tests/fixture_fdb_large.lua")
local lib   = mocks.LibStub("LibKa0s-ForeverDB-1.0")

-- ---------------------------------------------------------------------------------------------
-- Full over the base's own skins and vendors (LK-19C of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH/)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as a `budget:` line, over the LARGE invented database (tests/fixture_fdb_large.lua)
-- and an invented Full of it: `skin` and `vend` hold the base's rows in tables of their own, as
-- ForeverDB_Full's do, and `drop` twice its pairs.
--   fdbFull.arrive   PrepareIndexesStep from the moment Full has loaded to the step that answers done
--                    (a `step`, 5 ms): `skins` and `vendors` compared and kept, `drops` rebuilt.
-- `kept` counts the indexes kept (IndexStatus's `how`), exactly 2, and `keptBytes` is what the two
-- comparisons allocated: a table per comparison and coroutine, whatever the tables' size.
-- Measured at LK-19C (2026-12-28, one machine, Lua 5.1; bytes the same over three runs):
--   steps 36 to 54, the largest 5.0 to 9.2 ms; some 12,800,000 bytes, 1,672 of them the comparisons'
-- (minor 4, which rebuilt both, allocated the two indexes again: some 6.2 MB more).
-- The byte ceilings are those figures plus some 2%.

local FULL_SOURCES = 10
local CEILINGS = { bytes = 13060000, keptBytes = 1710 }

local function fail(msg) io.stderr:write("perf: fdbFull: " .. msg .. "\n"); os.exit(1) end

local function copyRows(t)
  local out = {}
  for k, r in pairs(t) do
    local row = {}
    for i = 1, #r do row[i] = r[i] end
    out[k] = row
  end
  return out
end

--- An invented Full of `data`: its `skin` and `vend` row for row, and each `drop` row with FULL_SOURCES
--- sources where the base has five.
local function fullOf(data)
  local F = FDB.fullFixture()
  F.skin, F.vend = copyRows(data.skin), copyRows(data.vend)
  F.drop = copyRows(data.drop)
  local npcs = Large.FULL.npcs
  for itemID, row in pairs(F.drop) do
    local first = row[1] - 9100000
    for j = #row / 2, FULL_SOURCES - 1 do
      row[#row + 1] = 9100000 + (first + j * 13) % npcs
      row[#row + 1] = 1 + (itemID + j) % 10000
    end
  end
  return F
end

--- PrepareIndexesStep to the end, a budget at a time.
local function stepAll()
  for _ = 1, 1000000 do
    local done, reason = lib.PrepareIndexesStep(5)
    if done then return end
    if reason ~= "pending" then fail("PrepareIndexesStep answered " .. tostring(reason)) end
  end
  fail("the stepped build never finished")
end

local function kept()
  local n, bytes = 0, 0
  for _, e in pairs((lib.IndexStatus())) do
    if e.how == "kept" then n, bytes = n + 1, bytes + (e.kb or 0) * 1024 end
  end
  return n, bytes
end

local data, expect = Large.build(1)
lib.__reset()
local fake = FDB.install(mocks, { client = "forever", data = data, loaded = true, full = "present",
  fullData = fullOf(data) })

IBB:stepped("fdbFull.arrive", function(budget) return (lib.PrepareIndexesStep(budget)) end, {
  start = function()
    stepAll()
    if not lib.LoadFull() then fail("LoadFull refused") end
  end,
  counters = { kept = function() return (kept()) end, keptBytes = function() return select(2, kept()) end },
  exact = { kept = 2 },
  ceilings = CEILINGS,
})

local s, overall = lib.IndexStatus()
if overall.pending then fail("an index is still pending") end
if s.drops.how ~= "built" or s.drops.rows ~= expect.drops / 5 * FULL_SOURCES then
  fail("drops: " .. tostring(s.drops.how) .. ", " .. tostring(s.drops.rows) .. " rows")
end
if s.skins.rows ~= expect.skins or s.vendors.rows ~= expect.vendors then fail("a kept index changed its rows") end

fake.restore()
lib.__reset()

end
