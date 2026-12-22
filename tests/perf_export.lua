-- tests/perf_export.lua -- the LibKa0s-Export-1.0 export job scenarios of tests/perf.lua, which runs this chunk
-- with its budget table and its mocks: `dofile("tests/perf_export.lua")(IBB, mocks)`. Peeled out of
-- tests/perf.lua at IR-LK-REV (Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140),
-- where IR-LK-159 had put it, against the band ruling that a new surface's checks go in a file
-- of their own (docs/automated-tests/RESULTS.md, `tests/perf.lua`). Not a suite: the runner never
-- loads it, perf.lua does, in the same place in the run. What fails the run is perf.lua's header
-- (BUDGET). The one change in the move: export.start holds exact counts beside its bytes.

return function(IBB, mocks)

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Export-1.0's stepped export job (LibKa0s#159, IR-LK-159)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over EXPORT_ROWS invented ledger rows (Ka0s Bank Ledger's
-- shape: a time, a character, an action, an item link the export strips, a count, a money column with
-- its raw copper sibling, a zone and a note; no row is any addon's saved data):
--   export.start      the export button's own frame: the Job made over the rows (a `frame`, 16 ms).
--   export.csvStep    the csv job run to the end (a `step`, 5 ms): one pass, then the join.
--   export.textStep   the plain-text job (a `step`, 5 ms): the widths pass, the lines pass, the join.
-- `rows` is the job's info.rows, exact; export.start also holds `calls`, its columns' functions
-- called in the click's frame, exact at 0 (IR-LK-REV). Not measured, and not measurable offline: the copy window's
-- one EditBox:SetText of the finished text, the one frame the job cannot cut (the lead's call on
-- #159). Measured at IR-LK-159 (2026-12-22, one machine, Lua 5.1, the last seven runs), and for the before
-- figure the same rows through Serialize in one call in a fresh process (scratch, not kept as a
-- scenario: one frame of it is what #159 removes):
--   before: Serialize, csv, one call    1 frame                 336-345 ms     1,948,931 chars
--   before: Serialize, text, one call   1 frame                 383-398 ms     1,746,857 chars
--   export.start                        the Job made            0.4-0.7 ms         6,345 bytes
--   export.csvStep                      70-78 steps             largest 5.3-6.4 ms   37,862,565 bytes
--   export.textStep                     84-92 steps             largest 5.3-5.9 ms   30,056,632 bytes
-- The bytes moved by under 2 KB between runs (where a step ends follows the clock). The byte
-- ceilings are those figures plus some 10%; the steps a ceiling with room for a slower machine.

local EXPORT_ROWS = 20000
-- start: 7000 -> 7700 at IR-LK-REV. The peel into this chunk moved export.start's figure 6,345 ->
-- 6,985 bytes, the same in every run and with or without the `calls` wrappers (the Job made is
-- unchanged; the heap it lands on is not), so the ceiling is that figure plus some 10% again.
local EXPORT_CEILINGS = { start = 7700, csvStep = 41700000, textStep = 33100000, csvSteps = 160, textSteps = 180 }

do
  local Export = mocks.LibStub("LibKa0s-Export-1.0")
  local ACTIONS = { "Deposit", "Withdraw", "Move", "Repair" }
  local ZONES = { "Stormwind City", "Orgrimmar", "Valdrakken", "Dornogal" }
  local function ledger(n)
    local list = {}
    for i = 1, n do
      list[i] = { t = 1766300000 + i * 37, who = "Invented" .. (i % 17), action = ACTIONS[i % 4 + 1],
        item = ("|cffa335ee|Hitem:%d::::::::80:::::|h[Invented Item %d]|h|r"):format(100000 + i, i),
        qty = i % 200 + 1, copper = i * 1234, zone = ZONES[i % 4 + 1],
        note = (i % 9 == 0) and 'a note, with "quotes"' or "" }
    end
    local function money(r)
      local c = r.copper
      return ("%dg %ds %dc"):format(math.floor(c / 10000), math.floor(c / 100) % 100, c % 100)
    end
    return { title = "Ledger", rows = list, columns = {
      { key = "t", label = "Time", export = function(r)   -- day and time on an invented calendar
          return ("day %d %02d:%02d"):format(math.floor(r.t / 86400), math.floor(r.t / 3600) % 24, math.floor(r.t / 60) % 60)
        end,
        raw = function(r) return r.t end },
      { key = "who", label = "Character" },
      { key = "action", label = "Action" },
      { key = "item", label = "Item" },
      { key = "qty", label = "Qty", align = "RIGHT" },
      { key = "value", label = "Value", align = "RIGHT", export = money, raw = function(r) return r.copper end },
      { key = "zone", label = "Zone" },
      { key = "note", label = "Note" },
    } }
  end
  local ledgerRows = ledger(EXPORT_ROWS)
  local job
  -- Lua 5.1 interns every string in one table and, when it fills, doubles it and rehashes every
  -- string in it, inside whichever call made the string that filled it. Over this process's millions
  -- of fixture strings that is a pause of 4.5-5.5 ms, and a 20,000-row export makes some 300,000 new
  -- strings, enough to land it in one of the job's steps (measured at IR-LK-159: one row's write
  -- taking 5-6.5 ms, the step 8-12 ms; strings alone reproduce it, 254 ms at 6 million). It is the
  -- VM's cost, not the job's, and it lands on any code; so the table is grown before the stepped
  -- runs (untimed, the collector stopped): strings are made, and kept, until one of them takes over
  -- 2 ms, the rehash (here the 71,133rd, the same in every run), which leaves the table half empty,
  -- room for every string the runs make.
  local headroom = {}   -- luacheck: ignore 241 (held, never read: it keeps the table grown)
  local function grow()   -- the collector stopped, so a pause is the rehash and not a collector step
    collectgarbage("stop")
    for i = 1, 8000000 do
      local t0 = os.clock()
      headroom[i] = "export headroom " .. i
      if (os.clock() - t0) * 1000 > 2 then break end
    end
    collectgarbage("restart")
  end
  -- What the click's frame did beyond making the Job, exact: `rows`, the rows the job wrote (its
  -- info.rows), and `calls`, its columns' export and raw functions called; 0 both, since a Job made
  -- reads no row until its first Step (IR-LK-REV: the scenario had held bytes alone).
  local calls = 0
  for _, col in ipairs(ledgerRows.columns) do
    for _, field in ipairs({ "export", "raw" }) do
      local fn = col[field]
      if fn then col[field] = function(...) calls = calls + 1; return fn(...) end end
    end
  end
  IBB:frame("export.start", function()
    job = Export.Job(ledgerRows, "csv")
    return job.info.rows
  end, { iters = 3, counters = { calls = function() return calls end },
    exact = { rows = 0, calls = 0 }, ceilings = { bytes = EXPORT_CEILINGS.start } })
  grow()
  for _, c in ipairs({ { "export.csvStep", "csv", "csv" }, { "export.textStep", "text", "text" } }) do
    local name, format, key = c[1], c[2], c[3]
    IBB:stepped(name, function(budget) return job:Step(budget) end, {
      start = function() job = Export.Job(ledgerRows, format) end,
      counters = { rows = function() return job and job.info.rows or 0 end },
      exact = { rows = EXPORT_ROWS },
      ceilings = { bytes = EXPORT_CEILINGS[key .. "Step"], steps = EXPORT_CEILINGS[key .. "Steps"] } })
  end
  job, headroom = nil, nil
end

end
