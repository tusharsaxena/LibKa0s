-- tests/test_export_job.lua -- LibKa0s-Export-1.0's stepped export job, Export.lua minor 2
-- (IR-LK-159 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140/, LibKa0s#159). Ka0s Bank
-- Ledger's CSVJob (BankLedger modules/Export.lua, PL-R-BankLedger item 6), promoted: `Job(data,
-- format, opts)` writes what `Serialize` writes, a slice of rows a step, the text format in two
-- passes (the widths, then the lines), and the join a step of its own. Headless: the clock is the
-- mock's `debugprofilestop`, moved by the cases themselves.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local E, mocks = T.export, T.mocks
local F = dofile("tests/fixture_export.lua")

--- Run `fn` with the job's knobs and the clock put back after, a raise included.
local function with(fn)
  local saved = { rows = E.JOB_ROWS, check = E.JOB_CHECK, join = E.JOB_JOIN,
                  clock = mocks.debugprofilestop, ms = mocks.__profileMs }
  local ok, err = pcall(fn)
  E.JOB_ROWS, E.JOB_CHECK, E.JOB_JOIN = saved.rows, saved.check, saved.join
  mocks.debugprofilestop, mocks.__profileMs = saved.clock, saved.ms
  if not ok then error(err, 0) end
end

local function jtest(name, fn) test(name, function() with(fn) end) end

--- `n` invented rows over the corpus' tricky cells, a money column with its raw sibling, a RIGHT
--- column and a UTF-8 name, so every format's escaping and the text format's widths are exercised.
local function bigTable(n, calls)
  local rows = {}
  for i = 1, n do
    rows[i] = { name = F.CORPUS[(i - 1) % #F.CORPUS + 1], qty = i, copper = i * 1234 }
  end
  local function count() if calls then calls.n = calls.n + 1 end end
  return {
    title = "Big",
    columns = {
      { key = "name", label = "Name", export = function(r) count(); return r.name end },
      { key = "qty", label = "Qty", align = "RIGHT" },
      { key = "value", label = "Value", align = "RIGHT",
        export = function(r) return ("%dg"):format(math.floor(r.copper / 10000)) end,
        raw = function(r) return r.copper end },
    },
    rows = rows,
  }
end

local function bigBook(n)
  local a, b, c = bigTable(n), bigTable(n + 3), bigTable(0)
  a.title, b.title, c.title = "First", "Second, with a comma", "Empty"
  return { title = "Book", tables = { a, b, c } }
end

--- Run `job` to its end with `budget`, answering the steps taken.
local function drain(job, budget, cap)
  local steps = 0
  repeat
    steps = steps + 1
    assertTrue(steps <= (cap or 100000), "the job ends")
  until job:Step(budget)
  return steps
end

local function sameInfo(a, b, label)
  for _, k in ipairs({ "tables", "rows", "cells", "secrets" }) do
    assertEqual(a[k], b[k], (label or "") .. " info." .. k)
  end
end

-- -- the version ----------------------------------------------------------------------------------

test("export job: Export is at minor 2 and ExportWindow at 4; the job's knobs are published", function()
  assertEqual(E.MINOR, 2)
  assertEqual(E.MODULES.Export, 2)
  assertEqual(E.MODULES.ExportWindow, 4)
  assertEqual(type(E.Job), "function")
  assertEqual(E.JOB_ROWS, 1000)
  assertEqual(E.JOB_CHECK, 16)
  assertEqual(E.JOB_JOIN, 2000)
end)

-- -- byte for byte --------------------------------------------------------------------------------

jtest("export job: stepped text is byte for byte Serialize's, every format, table and book layouts", function()
  E.JOB_ROWS, E.JOB_JOIN = 7, 11
  for _, format in ipairs(E.FORMATS) do
    for _, case in ipairs({
      { name = "table", data = bigTable(60), opts = nil },
      { name = "headless", data = bigTable(25), opts = { header = false, maxWidth = 6 } },
      { name = "blocks", data = bigBook(20), opts = nil },
      { name = "sections", data = bigBook(20), opts = { layout = "sections", sectionLabel = "Part" } },
      { name = "empty", data = { columns = { { key = "a" } }, rows = {} }, opts = { header = false } },
      { name = "no tables", data = { tables = {} }, opts = nil },
    }) do
      local want, wantInfo = E.Serialize(case.data, format, case.opts)
      local job = E.Job(case.data, format, case.opts)
      local steps = drain(job, 5)
      local text, info = job:Result()
      local label = format .. " " .. case.name
      assertEqual(text, want, label .. ": the same bytes")
      assertEqual(job.text, want, label .. ": job.text")
      sameInfo(info, wantInfo, label)
      if case.name == "table" then assertTrue(steps > 8, label .. ": in several steps, took " .. steps) end
    end
  end
end)

jtest("export job: Step with no budget runs to the end in one call", function()
  local job = E.Job(bigTable(3000), "csv")
  assertTrue(job:Step(), "done in one call")
  assertEqual(job.text, (E.Serialize(bigTable(3000), "csv")))
  assertTrue(job:Step(5), "a finished job stays done")
end)

-- -- the slices -----------------------------------------------------------------------------------

jtest("export job: a step writes at most JOB_ROWS rows when the clock stands still", function()
  E.JOB_ROWS = 50
  local calls = { n = 0 }
  local job = E.Job(bigTable(500, calls), "csv")
  local per = {}
  repeat
    local before = calls.n
    local done = job:Step(5)
    per[#per + 1] = calls.n - before
  until done
  for i, n in ipairs(per) do assertTrue(n <= 50, "step " .. i .. " wrote " .. n .. " rows") end
  assertEqual(calls.n, 500, "each row read once")
end)

jtest("export job: a step stops once the clock passes its budget", function()
  E.JOB_ROWS, E.JOB_CHECK = 100000, 4
  mocks.__profileMs = 0
  local calls = { n = 0 }
  local data = bigTable(400, calls)
  local name = data.columns[1].export
  data.columns[1].export = function(r) mocks.__profileMs = mocks.__profileMs + 0.5; return name(r) end
  local job = E.Job(data, "tsv")
  local before = calls.n
  assertFalse(job:Step(5), "more to come")
  local wrote = calls.n - before
  -- 0.5 ms a row and the clock read every 4 rows: the step ends at the first read past 5 ms.
  assertEqual(wrote, 12, "the rows a 5 ms step wrote")
  drain(job, 5)
  assertEqual(job.text, (E.Serialize(bigTable(400), "tsv")))
end)

jtest("export job: without debugprofilestop the job still steps, on JOB_ROWS alone", function()
  E.JOB_ROWS = 40
  mocks.debugprofilestop = nil
  local job = E.Job(bigTable(200), "markdown")
  assertTrue(drain(job, 5) >= 5, "five slices at least")
  assertEqual(job.text, (E.Serialize(bigTable(200), "markdown")))
end)

jtest("export job: the text format reads each cell once and widens a column from its last row", function()
  E.JOB_ROWS = 10
  local calls = { n = 0 }
  local data = bigTable(30, calls)
  data.rows[30].name = string.rep("w", 40)   -- the widest cell is in the last slice
  local job = E.Job(data, "text")
  drain(job, 5)
  assertEqual(calls.n, 30, "the second pass writes from the cells the first read")
  local first = job.text:match("^([^\n]*)\n")
  assertTrue(first:find("^Name" .. string.rep(" ", 36) .. "  ") ~= nil, "the header is padded to the last row's width")
  assertEqual(job.text, (E.Serialize(data, "text")))
end)

jtest("export job: lines are joined into pieces as written, and the last join is a step of its own", function()
  E.JOB_ROWS, E.JOB_JOIN = 100000, 30
  mocks.debugprofilestop = nil
  local job = E.Job(bigTable(300), "csv")
  assertTrue(#job.lines <= 30)
  assertFalse(job:Step(5), "every row in one step; the last join is to come")
  assertTrue(#job.lines < 30, "never more than a piece's lines held: " .. #job.lines)
  assertEqual(#job.pieces, 10, "301 lines: ten pieces of 30, one line still to join")
  assertTrue(job:Step(5), "the last join, alone")
  assertEqual(job.text, (E.Serialize(bigTable(300), "csv")))
  assertNil(job.lines, "the pieces and lines are let go")
end)

-- -- progress, cancel, raise ---------------------------------------------------------------------

jtest("export job: Progress climbs from 0 to 1 and never falls", function()
  E.JOB_ROWS, E.JOB_JOIN = 20, 25
  local job = E.Job(bigTable(200), "text")
  assertEqual(job:Progress(), 0)
  local last, seen = 0, 0
  repeat
    local done = job:Step(5)
    local p = job:Progress()
    assertTrue(p >= last, "progress never falls")
    assertTrue(p >= 0 and p <= 1)
    if p > 0 and p < 1 then seen = seen + 1 end
    last = p
  until done
  assertEqual(job:Progress(), 1)
  assertTrue(seen >= 5, "some steps report a fraction in between")
  assertTrue(job:IsDone())
end)

jtest("export job: Cancel ends the job with no text", function()
  E.JOB_ROWS = 10
  local job = E.Job(bigTable(100), "csv")
  assertFalse(job:Step(5))
  job:Cancel()
  assertTrue(job:Step(5), "a canceled job answers done")
  assertTrue(job:IsDone())
  assertTrue(job:IsCanceled())
  assertNil(job.text)
  assertNil((job:Result()))
end)

test("export job: Job raises at the call on an unknown format, a bad shape or a sections mismatch", function()
  local function raises(fn)
    local ok, err = pcall(fn)
    return not ok, tostring(err)
  end
  local bad, err = raises(function() E.Job(bigTable(1), "xlsx") end)
  assertTrue(bad and err:find("unknown format", 1, true) ~= nil, err)
  bad, err = raises(function() E.Job({ rows = {} }, "csv") end)
  assertTrue(bad and err:find("wants a table", 1, true) ~= nil, err)
  local book = { tables = { bigTable(1), { columns = { { key = "other" } }, rows = {} } } }
  bad, err = raises(function() E.Job(book, "csv", { layout = "sections" }) end)
  assertTrue(bad and err:find("one column set", 1, true) ~= nil, err)
  assertTrue(err:find("test_export_job", 1, true) ~= nil, "raised at the caller's line: " .. err)
  bad, err = raises(function() E.Serialize(book, "csv", { layout = "sections" }) end)
  assertTrue(bad and err:find("test_export_job", 1, true) ~= nil, "Serialize still raises at its caller: " .. err)
end)

jtest("export job: secrets are withheld and counted, stepped as in one go", function()
  E.JOB_ROWS = 3
  local secret = {}
  F.withGlobals(mocks, { issecretvalue = function(v) return v == secret end, canaccessvalue = false }, true, function()
    local data = { columns = { { key = "v", label = "V" } }, rows = {} }
    for i = 1, 10 do data.rows[i] = { v = (i % 3 == 0) and secret or i } end
    local want, wantInfo = E.Serialize(data, "csv")
    local job = E.Job(data, "csv")
    drain(job, 5)
    local text, info = job:Result()
    assertEqual(text, want)
    assertEqual(info.secrets, 3)
    sameInfo(info, wantInfo)
  end)
end)
