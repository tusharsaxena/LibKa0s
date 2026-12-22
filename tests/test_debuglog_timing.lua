-- tests/test_debuglog_timing.lua — LibKa0s-DebugLog-1.0's open and transition timer and its
-- long-frame watch (DebugLogTiming.lua minor 1, DebugLog minor 26; PL-LK-149 of
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/, LibKa0s#149).
--
-- Pinned here: the file pairs on the shell; a timer's one TIMING line (its parts, the heap, the first
-- of the session, the budget for an open and a transition, the host's extra); nothing written while
-- logging is off but the counts kept; a second Done; no clock; the kept counts and the diagnostics
-- section; and the long-frame watch, which runs only while it is wanted and logging is on and names
-- the host's last work and a collector run.

local T = _G.LK_TEST
local debuglog, mocks = T.debuglog, T.mocks
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil

local function newLog(enabled)
  local rec = { enabled = enabled ~= false, chat = {} }
  local D = debuglog:New{
    name       = "TimingTest",
    title      = "Timing Test",
    font       = "Interface\\Fonts\\FRIZQT__.TTF",
    isEnabled  = function() return rec.enabled end,
    setEnabled = function(v) rec.enabled = v end,
    print      = function(line) rec.chat[#rec.chat + 1] = line end,
  }
  return D, rec
end

--- The TIMING lines in `D`'s buffer, each stripped to its message.
local function timing(D)
  local out = {}
  for _, line in ipairs(D.buffer) do
    local msg = line:match("%[TIMING%]%s*(.*)$")
    if msg then out[#out + 1] = msg end
  end
  return out
end

--- Run `fn` with a settable clock and heap; both put back after.
local function with(fn)
  local saved = { clock = mocks.debugprofilestop, gc = mocks.collectgarbage }
  local env = { ms = 1000, kb = 2048 }
  mocks.debugprofilestop = function() return env.ms end
  mocks.collectgarbage = function(what) if what == "count" then return env.kb end return 0 end
  local ok, err = pcall(fn, env)
  mocks.debugprofilestop, mocks.collectgarbage = saved.clock, saved.gc
  if not ok then error(err, 0) end
end

-- ── registration ─────────────────────────────────────────────────────────────────────────────

test("timing: the file registers under the major, paired on the live shell, with the owner's budgets", function()
  assertEqual(debuglog.MINOR, 27)
  assertEqual(debuglog.MODULES.DebugLogTiming, 1)
  assertEqual(debuglog.__timingShellMinor, debuglog.MINOR, "paired on the live shell")
  local B = debuglog.FRAME_BUDGETS
  assertEqual(B.FRAME, 16); assertEqual(B.OPEN, 50); assertEqual(B.TRANSITION, 16); assertEqual(B.STEP, 5)
  assertEqual(debuglog.LONG_FRAME_MS, 100)
  local D = newLog()
  for _, name in ipairs({ "OpenTimer", "TimingNote", "WatchLongFrames", "Timings", "TimingSection" }) do
    assertEqual(type(D[name]), "function", name .. " is on the instance")
  end
end)

-- ── the timer ────────────────────────────────────────────────────────────────────────────────

test("timing: one line with the parts, the heap and (first) on the label's first open", function()
  with(function(env)
    local D = newLog()
    local t = D:OpenTimer("window open")
    env.ms = env.ms + 4; t:Mark("build")
    env.ms = env.ms + 8.5; env.kb = env.kb + 512; t:Mark("paint")
    assertEqual(t:Done(), 12.5)
    assertEqual(timing(D)[1], "window open (first): 12.5 ms (build 4.0, paint 8.5) heap +0.5 MB")
    local t2 = D:OpenTimer("window open")
    env.ms = env.ms + 3
    t2:Done("rows=40")
    assertEqual(timing(D)[2], "window open: 3.0 ms heap +0.0 MB rows=40", "no (first) the second time")
  end)
end)

test("timing: an open or a transition over its budget says so", function()
  with(function(env)
    local D = newLog()
    local t = D:OpenTimer("first open", "open")
    env.ms = env.ms + 60
    t:Done()
    local t2 = D:OpenTimer("tab switch", "transition")
    env.ms = env.ms + 10
    t2:Done()
    local t3 = D:OpenTimer("tab switch", "transition")
    env.ms = env.ms + 20
    t3:Done()
    local lines = timing(D)
    assertEqual(lines[1], "first open (first): 60.0 ms heap +0.0 MB (over the 50 ms budget)")
    assertEqual(lines[2], "tab switch (first): 10.0 ms heap +0.0 MB", "under the 16 ms budget")
    assertEqual(lines[3], "tab switch: 20.0 ms heap +0.0 MB (over the 16 ms budget)")
  end)
end)

test("timing: a second Done writes nothing and answers nil", function()
  with(function(env)
    local D = newLog()
    local t = D:OpenTimer("x")
    env.ms = env.ms + 1
    t:Done()
    assertNil(t:Done())
    assertEqual(#timing(D), 1)
    assertEqual(D:Timings()[1].count, 1)
  end)
end)

test("timing: logging off writes no line but the counts are kept", function()
  with(function(env)
    local D = newLog(false)
    local t = D:OpenTimer("window open")
    env.ms = env.ms + 7
    t:Done()
    assertEqual(#timing(D), 0)
    local k = D:Timings()[1]
    assertEqual(k.label, "window open"); assertEqual(k.count, 1); assertEqual(k.first, 7)
  end)
end)

test("timing: with no debugprofilestop the line says no clock and only the count is kept", function()
  with(function()
    mocks.debugprofilestop = nil
    local D = newLog()
    local t = D:OpenTimer("window open")
    t:Mark("build")
    assertNil(t:Done())
    assertEqual(timing(D)[1], "window open (first): no clock (build) heap +0.0 MB")
    local k = D:Timings()[1]
    assertEqual(k.count, 1); assertNil(k.first); assertNil(k.max)
  end)
end)

test("timing: Timings keeps first, last, largest and the count per label, sorted by label", function()
  with(function(env)
    local D = newLog()
    for _, ms in ipairs({ 40, 5, 9 }) do
      local t = D:OpenTimer("window"); env.ms = env.ms + ms; t:Done()
    end
    local t = D:OpenTimer("a tab"); env.ms = env.ms + 2; t:Done()
    local list = D:Timings()
    assertEqual(#list, 2)
    assertEqual(list[1].label, "a tab")
    local w = list[2]
    assertEqual(w.count, 3); assertEqual(w.first, 40); assertEqual(w.last, 9); assertEqual(w.max, 40)
  end)
end)

test("timing: TimingSection writes one report line per label, or says there were none", function()
  with(function(env)
    local D = newLog()
    local lines = {}
    local out = { add = function(_, tag, fmt, ...) lines[#lines + 1] = tag .. "|" .. fmt:format(...) end }
    D.TimingSection(out)
    assertEqual(lines[1], "TIMING|no timed opens this session")
    lines = {}
    local t = D:OpenTimer("window"); env.ms = env.ms + 40; t:Done()
    t = D:OpenTimer("window"); env.ms = env.ms + 8; t:Done()
    D.TimingSection(out)
    assertEqual(lines[1], "TIMING|window: 2x, first 40.0 ms, last 8.0 ms, largest 40.0 ms")
  end)
end)

-- ── the long-frame watch ─────────────────────────────────────────────────────────────────────

test("timing: the watch runs only while wanted and logging is on, following SetEnabled", function()
  with(function()
    local D, rec = newLog(false)
    D:WatchLongFrames(true)
    local f = D:__longFrameWatcher()
    assertTrue(f == nil or f:GetScript("OnUpdate") == nil, "no OnUpdate while logging is off")
    D:SetEnabled(true)
    f = D:__longFrameWatcher()
    assertTrue(f ~= nil and f:GetScript("OnUpdate") ~= nil, "logging on: the watch runs")
    D:SetEnabled(false)
    assertNil(f:GetScript("OnUpdate"), "logging off: nothing per frame")
    D:SetEnabled(true)
    D:WatchLongFrames(false)
    assertNil(f:GetScript("OnUpdate"), "unwanted: nothing per frame")
    assertTrue(rec.enabled)
  end)
end)

test("timing: a long frame names the host's last work and a collector run", function()
  with(function(env)
    local D = newLog()
    D:WatchLongFrames(50)
    local f = D:__longFrameWatcher()
    local tick = f:GetScript("OnUpdate")
    tick(f, 0.016)                         -- the first read of the heap
    tick(f, 0.040)                         -- under 50 ms: nothing
    assertEqual(#timing(D), 0)
    tick(f, 0.120)
    assertEqual(timing(D)[1], "long frame: 120 ms (no work noted this session, heap +0.0 MB)")
    D:TimingNote("index step 3")
    env.ms = env.ms + 30
    env.kb = env.kb - 4096
    tick(f, 0.200)
    assertEqual(timing(D)[2],
      "long frame: 200 ms (last work: index step 3, 30 ms before the frame ended, heap -4.0 MB: the collector ran)")
  end)
end)

test("timing: a Done is noted as the host's last work", function()
  with(function(env)
    local D = newLog()
    D:WatchLongFrames(50)
    local f = D:__longFrameWatcher()
    local tick = f:GetScript("OnUpdate")
    local t = D:OpenTimer("window open"); env.ms = env.ms + 5; t:Done()
    tick(f, 0.016)
    tick(f, 0.090)
    local lines = timing(D)
    assertTrue(lines[#lines]:find("last work: window open, 0 ms before", 1, true) ~= nil, lines[#lines])
  end)
end)
