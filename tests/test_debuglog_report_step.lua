-- tests/test_debuglog_report_step.lua — a long `D:Report` written a step at a time (PL-LK-X9 of
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/, X-9 of its 01_AUDIT.md; DebugLog 26,
-- DebugLogDiagnostics 18, both unreleased on this branch). From DebugLogDiagnostics 19 (IR-LK-154,
-- LibKa0s#154) the diagnostics report goes through the same fill on an opted-in console.
--
-- PrettyChat's Test report wrote 394 lines to the console in the click's frame (estimated 15-40 ms
-- in the client, over the owner's 16 ms frame budget). What is pinned here:
--   * without the descriptor's `stepReports = true` every report writes in the caller's frame, as
--     before (opt-in: host suites read the console straight after a long report);
--   * a report of REPORT_SYNC_LINES lines or fewer, header included, writes in the caller's frame,
--     exactly as before;
--   * a longer one writes its header in the caller's frame and the rest through
--     LibKa0s-Stepper-1.0, at most REPORT_STEP_LINES lines a step and no more than the step's
--     budget of clock, in order; the pointer, the count and the reveal are the caller's frame's;
--   * the console's status line says how many lines are still to come while it fills;
--   * a report made while another fills queues behind it, so reports never interleave;
--   * D:CancelReport() (a host's stand-down) stops the fill and writes one line saying so; Clear
--     drops it silently; Copy writes the rest first, and the diagnostics report, on an opted-in console,
--     goes through the same fill (DebugLogDiagnostics 19).
--
-- A "frame" here is one `__fireTimers` pass with `mocks.__now` moved first (tests/test_stepper.lua's).

local T = _G.LK_TEST
local debuglog, mocks, S = T.debuglog, T.mocks, T.stepper
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function clean()
  mocks.__fireTimers()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  for st in pairs(S.__waiting) do S.__waiting[st] = nil end
  S.__skipAt = nil
end

--- Run `fn` with no holds, no skip, out of combat and the clock still; everything put back after.
local function with(fn)
  local saved = { combat = mocks.InCombatLockdown, profile = mocks.__profileMs, timer = mocks.C_Timer }
  clean()
  local ok, err = pcall(fn)
  mocks.InCombatLockdown, mocks.__profileMs, mocks.C_Timer = saved.combat, saved.profile, saved.timer
  clean()
  if not ok then error(err, 0) end
end

local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

local function newLog(overrides)
  local rec = { chat = {} }
  local d = {
    name       = "StepTest",
    title      = "Step Test",
    font       = "Interface\\Fonts\\FRIZQT__.TTF",
    slash      = "/st",
    stepReports = true,
    isEnabled  = function() return false end,
    setEnabled = function() end,
    print      = function(line) rec.chat[#rec.chat + 1] = line end,
  }
  for k, v in pairs(overrides or {}) do d[k] = v end
  return debuglog:New(d), rec, d
end

--- The message of each buffered line: "<ts> | [<tag>] <msg>" -> "[<tag>] <msg>".
local function tail(D)
  local out = {}
  for i = 1, #D.buffer do out[#out + 1] = (D.buffer[i]:match("^.- | (.*)$")) end
  return out
end

local function body(n, prefix)
  return function(out) for i = 1, n do out((prefix or "line ") .. i) end end
end

--- Frames until nothing is pending (at most `limit`); answers how many ran a step.
local function drain(D, limit)
  local n = 0
  while D.__reportPending() > 0 do
    n = n + 1
    if n > (limit or 100) then error("the fill never finished") end
    frame()
  end
  return n
end

-- ── the numbers ────────────────────────────────────────────────────────────────────────────

test("report step: the sync and step line counts, and the fill's members", function()
  assertEqual(debuglog.REPORT_SYNC_LINES, 100)
  assertEqual(debuglog.REPORT_STEP_LINES, 50)
  local D = newLog()
  assertEqual(type(D.CancelReport), "function", "D:CancelReport")
  assertEqual(D.__reportPending(), 0)
  assertEqual(D:CancelReport(), 0, "nothing to cancel")
end)

-- ── a short report, or a host that did not opt in, is unchanged ───────────────────────────

test("report step: without stepReports a long report writes in the caller's frame", function()
  with(function()
    local D = newLog{ stepReports = false }
    local n = D:Report("Test", "test", body(393))
    assertEqual(D:BufferSize(), n, "every line now")
    assertEqual(D.__reportPending(), 0)
  end)
end)

test("report step: a report of REPORT_SYNC_LINES lines writes in the caller's frame", function()
  with(function()
    local D = newLog()
    local n = D:Report("Dump", "dump", body(debuglog.REPORT_SYNC_LINES - 1))
    assertEqual(n, debuglog.REPORT_SYNC_LINES)
    assertEqual(D:BufferSize(), n, "every line now")
    assertEqual(D.__reportPending(), 0)
    frame()
    assertEqual(D:BufferSize(), n, "and nothing more a frame later")
  end)
end)

-- ── a long report fills in steps ───────────────────────────────────────────────────────────

test("report step: a long report writes its header now and the rest a step a frame, in order", function()
  with(function()
    local D, rec = newLog()
    local n = D:Report("Test", "test", body(393))
    assertEqual(n, 394, "the count is the whole report's")
    assertEqual(D:BufferSize(), 1, "only the header in the caller's frame")
    assertEqual(tail(D)[1], "[Test] /st test")
    assertEqual(D.__reportPending(), 393)
    assertTrue(D:IsShown(), "revealed at once")
    assertEqual(#rec.chat, 1)
    -- red under PL-LK-X9's pointer, REPORT_WRITTEN's "394 lines written" while 393 were still queued
    assertEqual(rec.chat[1], debuglog.STRINGS.REPORT_QUEUED:format("test", 394, 393), "pointed at once, truthfully")
    frame()
    assertEqual(D:BufferSize(), 1 + debuglog.REPORT_STEP_LINES, "one step's lines")
    local steps = 1 + drain(D)
    assertEqual(steps, math.ceil(393 / debuglog.REPORT_STEP_LINES), "steps of REPORT_STEP_LINES")
    local t = tail(D)
    assertEqual(#t, 394)
    for i = 1, 393 do
      if t[i + 1] ~= "[Test] line " .. i then error(("line %d is %s"):format(i + 1, tostring(t[i + 1]))) end
    end
    assertEqual(#rec.chat, 1, "still one pointer")
    frame()
    assertEqual(D:BufferSize(), 394, "nothing more once it is done")
  end)
end)

test("report step: a step stops at its budget of clock", function()
  with(function()
    -- Each append moves the clock 1 ms (through the console's stringifier, which every line passes).
    local D = newLog{ safeToString = function(v)
      mocks.__profileMs = mocks.__profileMs + 1
      return tostring(v)
    end }
    D:Report("Test", "test", body(200))
    local before = D:BufferSize()
    frame()
    local wrote = D:BufferSize() - before
    assertTrue(wrote >= 1 and wrote <= S.BUDGET_MS + 1, "a 5 ms step at 1 ms a line wrote " .. wrote)
  end)
end)

test("report step: the status line says how many lines are still to come", function()
  with(function()
    local D = newLog()
    D:Show()
    local f = D._frameForTest
    local shown
    f.lineCount = { SetText = function(_, t) shown = t end }   -- the footer's counter, recorded
    D:Report("Test", "test", body(150))
    assertEqual(shown, D:Text("LINES"):format(1, debuglog.MAX_BUFFER) .. "  "
      .. debuglog.STRINGS.REPORT_FILLING:format(150), "the lines to come follow the count")
    drain(D)
    assertEqual(shown, D:Text("LINES"):format(151, debuglog.MAX_BUFFER), "back to the count alone")
    assertEqual(D.__statusNote(), nil)
  end)
end)

test("report step: a step that lands in combat still writes", function()
  with(function()
    local D = newLog()
    D:Report("Test", "test", body(150))
    mocks.InCombatLockdown = function() return true end
    frame()
    assertEqual(D:BufferSize(), 1 + debuglog.REPORT_STEP_LINES)
  end)
end)

test("report step: a step under a hold waits for the next frame", function()
  with(function()
    local D = newLog()
    D:Report("Test", "test", body(150))
    S.Hold("test")
    frame()
    assertEqual(D:BufferSize(), 1, "held")
    S.__holds.test = nil
    frame()
    assertEqual(D:BufferSize(), 1 + debuglog.REPORT_STEP_LINES)
  end)
end)

-- ── ordering ───────────────────────────────────────────────────────────────────────────────

test("report step: a report made while another fills waits behind it, even a short one", function()
  with(function()
    local D, rec = newLog()
    D:Report("A", "first", body(150, "a"))
    frame()
    D:Report("B", "second", body(2, "b"))
    assertEqual(#rec.chat, 2, "each points at once")
    drain(D)
    local t = tail(D)
    assertEqual(#t, 151 + 3)
    assertEqual(t[151], "[A] a150", "the first report ends")
    assertEqual(t[152], "[B] /st second", "before the second begins")
    assertEqual(t[154], "[B] b2")
  end)
end)

-- ── stopping, clearing, copying ────────────────────────────────────────────────────────────

test("report step: CancelReport (the stand-down) stops the fill and says so in one line", function()
  with(function()
    local D = newLog()
    D:Report("Test", "test", body(200))
    frame()
    local written = D:BufferSize()
    local dropped = D:CancelReport()
    assertEqual(dropped, 200 - debuglog.REPORT_STEP_LINES)
    assertEqual(D.__reportPending(), 0)
    assertEqual(tail(D)[written + 1], ("[Test] %d report line(s) not written: stopped"):format(dropped))
    for _ = 1, 10 do frame() end
    assertEqual(D:BufferSize(), written + 1, "nothing after the stop")
    assertEqual(D:CancelReport(), 0, "a second cancel has nothing to stop")
  end)
end)

test("report step: Clear drops the fill silently", function()
  with(function()
    local D = newLog()
    D:Report("Test", "test", body(200))
    D:Clear()
    assertEqual(D.__reportPending(), 0)
    for _ = 1, 10 do frame() end
    assertEqual(D:BufferSize(), 0, "the console stays clear")
  end)
end)

test("report step: Copy writes the rest first, so it carries the whole report", function()
  with(function()
    local D = newLog()
    D:Report("Test", "test", body(200))
    D:ShowCopy()
    assertEqual(D.__reportPending(), 0)
    local text = D:CopyText()
    assertTrue(text:find("[Test] line 200", 1, true) ~= nil, "the last line is in the copy")
    frame()
    assertEqual(D:BufferSize(), 201, "nothing more a frame later")
  end)
end)

test("report step: the diagnostics report queues behind a report that is filling", function()
  with(function()
    local D = newLog{ diagnosticsEnablesLogging = false }
    D:Report("Test", "test", body(200))
    D:RunDiagnostics()
    -- red under DebugLogDiagnostics 18, which wrote the filling report whole in the verb's frame
    assertEqual(D:BufferSize(), 1, "nothing more in the verb's frame: the diagnostics wait their turn")
    drain(D)
    local t = tail(D)
    assertEqual(t[201], "[Test] line 200", "the report is whole first")
    assertTrue(t[202]:find("^%[Diag%] ==== ") ~= nil, "then the diagnostics: " .. tostring(t[202]))
  end)
end)

test("report step: without stepReports the diagnostics report flushes a filling one first, as before", function()
  with(function()
    local D, rec, d = newLog{ diagnosticsEnablesLogging = false }
    D:Report("Test", "test", body(200))
    d.stepReports = false   -- read at each report: the host stopped opting in mid-fill
    local n = D:RunDiagnostics()
    assertEqual(D.__reportPending(), 0, "nothing left to fill")
    assertEqual(D:BufferSize(), 201 + n, "the report whole, then the diagnostics, in the verb's frame")
    local t = tail(D)
    assertEqual(t[201], "[Test] line 200")
    assertTrue(t[202]:find("^%[Diag%] ==== ") ~= nil, tostring(t[202]))
    assertEqual(rec.chat[#rec.chat], debuglog.STRINGS.DIAG_WRITTEN:format(n), "the one DIAG_WRITTEN line")
  end)
end)

-- ── the diagnostics report (IR-LK-154, LibKa0s#154) ───────────────────────────────────────

--- A host section of `n` lines under its own tag, so the report carries per-line tags.
local function bulk(n)
  return { { "bulk", function(out) for i = 1, n do out:add("Host", "bulk %d", i) end end } }
end

test("report step: a long diagnostics report writes its first line now and the rest over several frames", function()
  with(function()
    local D, rec = newLog{ diagnosticsEnablesLogging = false }
    local n = D:RunDiagnostics{ sections = bulk(300) }
    assertTrue(n > 300, "the whole report's count: " .. n)
    -- red under DebugLogDiagnostics 18, which wrote all of it in the verb's frame
    assertEqual(D:BufferSize(), 1, "only the begin marker in the verb's frame")
    assertTrue(tail(D)[1]:find("^%[Diag%] ==== Step Test diagnostics begin ====") ~= nil, tostring(tail(D)[1]))
    assertEqual(D.__reportPending(), n - 1)
    assertTrue(D:IsShown(), "revealed at once")
    assertEqual(#rec.chat, 1, "one chat line")
    assertEqual(rec.chat[1], debuglog.STRINGS.DIAG_QUEUED:format(1, n - 1), "written now, and to come")
    assertEqual(rec.chat[1], ("Diagnostics: %d lines written, %d to come"):format(1, n - 1), "the owner's words")
    local steps = drain(D)
    assertTrue(steps >= 2, "spans several frames: " .. steps)
    assertEqual(steps, math.ceil((n - 1) / debuglog.REPORT_STEP_LINES), "steps of REPORT_STEP_LINES")
    local t = tail(D)
    assertEqual(#t, n, "every line, once")
    local hosts, last = 0, 0
    for _, line in ipairs(t) do
      local k = line:match("^%[Host%] bulk (%d+)$")
      if k then
        hosts = hosts + 1
        assertEqual(tonumber(k), last + 1, "in order")
        last = tonumber(k)
      end
    end
    assertEqual(hosts, 300, "each line under its own tag")
    assertTrue(t[n]:find(("^%%[Diag%%] ==== Step Test diagnostics end: %d line%%(s%%) ====$"):format(n)) ~= nil, t[n])
    assertEqual(#rec.chat, 1, "still one chat line")
  end)
end)

test("report step: without stepReports a long diagnostics report writes in the verb's frame", function()
  with(function()
    local D, rec = newLog{ stepReports = false, diagnosticsEnablesLogging = false }
    local n = D:RunDiagnostics{ sections = bulk(300) }
    assertEqual(D:BufferSize(), n, "every line now")
    assertEqual(D.__reportPending(), 0)
    assertEqual(rec.chat[1], debuglog.STRINGS.DIAG_WRITTEN:format(n))
  end)
end)

test("report step: a short diagnostics report writes in the verb's frame even when opted in", function()
  with(function()
    local D, rec = newLog{ diagnosticsEnablesLogging = false }
    local n = D:RunDiagnostics{ sections = {} }
    assertTrue(n <= debuglog.REPORT_SYNC_LINES, "short: " .. n)
    assertEqual(D:BufferSize(), n, "every line now")
    assertEqual(D.__reportPending(), 0)
    assertEqual(rec.chat[1], debuglog.STRINGS.DIAG_WRITTEN:format(n))
  end)
end)

test("report step: a diagnostics run that turns logging on writes the enable line before the report", function()
  with(function()
    local on = false
    local D = newLog{ isEnabled = function() return on end, setEnabled = function(v) on = v end }
    local n = D:RunDiagnostics{ sections = bulk(300) }
    drain(D)
    local t = tail(D)
    local enable, begin
    for i, line in ipairs(t) do
      if not enable and line:find("logging enabled", 1, true) then enable = i end
      if not begin and line:find("diagnostics begin", 1, true) then begin = i end
    end
    assertTrue(enable ~= nil and begin ~= nil and enable < begin, "enable line first")
    assertEqual(#t - begin + 1, n, "then the whole report")
  end)
end)

test("report step: Copy during a diagnostics fill carries the whole report", function()
  with(function()
    local D = newLog{ diagnosticsEnablesLogging = false }
    local n = D:RunDiagnostics{ sections = bulk(300) }
    D:ShowCopy()
    assertEqual(D.__reportPending(), 0)
    assertEqual(D:BufferSize(), n)
    assertTrue(D:CopyText():find("diagnostics end:", 1, true) ~= nil, "the end marker is in the copy")
  end)
end)

test("report step: with no timer to step on, a long report writes in the caller's frame", function()
  with(function()
    mocks.C_Timer = nil
    local D = newLog()
    local n = D:Report("Test", "test", body(200))
    assertEqual(D:BufferSize(), n)
    assertEqual(D.__reportPending(), 0)
  end)
end)

test("report step: a refused report (no body) still writes nothing and queues nothing", function()
  with(function()
    local D = newLog()
    assertEqual(D:Report("Test", "test", function() end), 0)
    assertEqual(D.__reportPending(), 0)
    assertFalse(D:IsShown())
  end)
end)
