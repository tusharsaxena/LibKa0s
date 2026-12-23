-- tests/test_stepper.lua -- LibKa0s-Stepper-1.0 (minor 1, PL-LK-149 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS/, LibKa0s#149): a host's build run one budgeted step a frame
-- through cancelable next-frame timers, paused in combat, stopped by the stand-down, never in a
-- skipped frame or under a hold, and its counts.
--
-- A "frame" here is one `__fireTimers` pass with `mocks.__now` moved first: the stepper reads a
-- frame as GetTime()'s value, which the client keeps for a frame.

local T = _G.LK_TEST
local S, LC, mocks = T.stepper, T.lifecycle, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

--- Run `fn` with a clean queue, no holds, no skip, out of combat, and a clock moved by the step
--- itself; everything put back after.
local function with(fn)
  local saved = { now = mocks.__now, combat = mocks.InCombatLockdown, clock = mocks.debugprofilestop,
                  profile = mocks.__profileMs }
  mocks.__fireTimers()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  for st in pairs(S.__waiting) do S.__waiting[st] = nil end
  S.__skipAt = nil
  local ok, err = pcall(fn)
  mocks.__now, mocks.InCombatLockdown, mocks.debugprofilestop = saved.now, saved.combat, saved.clock
  mocks.__profileMs = saved.profile
  mocks.__fireTimers()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  for st in pairs(S.__waiting) do S.__waiting[st] = nil end
  S.__skipAt = nil
  if not ok then error(err, 0) end
end

--- One frame: the clock moves on, then every handle armed before it runs. Answers how many ran.
local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

--- A host whose work is `n` steps of `ms` each (the mock clock moved by the step).
local function host(n, ms, extra)
  local h = { calls = 0, budgets = {}, done = {}, lines = {} }
  local d = {
    name = "test build",
    step = function(budget)
      h.calls = h.calls + 1
      h.budgets[#h.budgets + 1] = budget
      mocks.__profileMs = mocks.__profileMs + (type(ms) == "table" and ms[h.calls] or ms or 1)
      return h.calls >= n
    end,
    onDone = function(stats) h.done[#h.done + 1] = stats end,
    debug = function(tag, msg) h.lines[#h.lines + 1] = tag .. "|" .. msg end,
  }
  for k, v in pairs(extra or {}) do d[k] = v end
  h.st = S:New(d)
  return h
end

-- ── the version and the descriptor ───────────────────────────────────────────────────────────

test("stepper: Stepper is at minor 3, with the owner's 5 ms budget", function()
  assertEqual(S.MINOR, 3)
  assertEqual(S.MODULES.Stepper, 3)
  assertEqual(S.BUDGET_MS, 5)
  assertEqual(S.OVER_FACTOR, 2)
end)

test("stepper: New refuses a descriptor with no name or no step", function()
  assertFalse(pcall(S.New, S, nil), "no descriptor")
  assertFalse(pcall(S.New, S, { step = function() return true end }), "no name")
  assertFalse(pcall(S.New, S, { name = "x" }), "no step")
end)

-- ── one step a frame ─────────────────────────────────────────────────────────────────────────

test("stepper: Start never steps in the caller's frame, then one step a frame until done", function()
  with(function()
    local h = host(3, 2)
    assertTrue(h.st:Start())
    assertEqual(h.calls, 0, "nothing inside Start")
    assertEqual(h.st:State(), "armed")
    assertTrue(h.st:IsRunning())
    frame(); assertEqual(h.calls, 1)
    frame(); assertEqual(h.calls, 2)
    frame(); assertEqual(h.calls, 3)
    assertEqual(h.st:State(), "done")
    assertFalse(h.st:IsRunning())
    assertEqual(frame(), 0, "nothing left armed")
    assertEqual(#h.done, 1, "onDone once")
    assertEqual(h.budgets[1], 5, "the default budget reaches the step")
  end)
end)

test("stepper: a second Start while armed keeps the one run", function()
  with(function()
    local h = host(2, 1)
    h.st:Start(); h.st:Start()
    assertEqual(frame(), 1, "one handle, not two")
    assertEqual(h.calls, 1)
  end)
end)

test("stepper: the descriptor's budget reaches the step", function()
  with(function()
    local h = host(1, 1, { budget = 3 })
    h.st:Start(); frame()
    assertEqual(h.budgets[1], 3)
  end)
end)

-- ── the counts ───────────────────────────────────────────────────────────────────────────────

test("stepper: Stats counts steps, ms, the largest step and the steps over twice the budget", function()
  with(function()
    local h = host(3, { 2, 11, 4 })
    h.st:Start(); frame(); frame(); frame()
    local s = h.st:Stats()
    assertEqual(s.steps, 3)
    assertEqual(s.ms, 17)
    assertEqual(s.largest, 11)
    assertEqual(s.over, 1, "11 ms is over 2 x 5")
    assertEqual(s.runs, 1)
    assertEqual(s.state, "done")
    assertEqual(h.done[1].largest, 11, "onDone gets the same counts")
  end)
end)

test("stepper: the debug sink gets one line for a step over budget and one when the run ends", function()
  with(function()
    local h = host(2, { 12, 3 })
    h.st:Start(); frame(); frame()
    assertEqual(table.concat(h.lines, " || "),
      "TIMING|test build step 1: 12.0 ms (over the 5 ms budget) || "
      .. "TIMING|test build: 2 steps, 15.0 ms of steps in all, largest step 12.0 ms")
  end)
end)

test("stepper: with no debugprofilestop it still steps and counts, the ms fields nil", function()
  with(function()
    mocks.debugprofilestop = nil
    local h = host(2, 1)
    h.st:Start(); frame(); frame()
    local s = h.st:Stats()
    assertEqual(s.steps, 2)
    assertNil(s.ms); assertNil(s.largest)
    assertEqual(h.lines[#h.lines], "TIMING|test build: 2 steps (no clock)")
  end)
end)

test("stepper: a new Start after a finished run counts afresh, and runs adds up", function()
  with(function()
    local h = host(1, 1)
    h.st:Start(); frame()
    h.calls = 0
    h.st:Start(); frame()
    local s = h.st:Stats()
    assertEqual(s.steps, 1, "a fresh run's count")
    assertEqual(s.runs, 2)
  end)
end)

test("stepper: a step that raises arms nothing, and Start arms it again", function()
  with(function()
    local calls = 0
    local st = S:New{ name = "raising", step = function()
      calls = calls + 1
      if calls == 1 then error("boom") end
      return true
    end }
    st:Start()
    mocks.__now = mocks.__now + 0.016
    assertFalse(pcall(mocks.__fireTimers), "the raise reaches the client's handler")
    assertEqual(st:State(), "idle", "not stuck armed with no handle")
    assertEqual(frame(), 0, "a broken step does not raise every frame")
    assertTrue(st:Start())
    frame()
    assertEqual(st:State(), "done")
  end)
end)

-- ── never in a load's frame ──────────────────────────────────────────────────────────────────

test("stepper: a step landing in a skipped frame takes no step and goes on the next frame", function()
  with(function()
    local h = host(2, 1)
    h.st:Start()
    mocks.__now = mocks.__now + 0.016
    S.SkipFrame()                    -- a load ran in this frame, before the step's handle
    mocks.__fireTimers()
    assertEqual(h.calls, 0, "no step in the load's frame")
    assertEqual(h.st:Stats().skipped, 1)
    frame()
    assertEqual(h.calls, 1, "the next frame steps")
  end)
end)

test("stepper: a hold keeps every stepper off until its release, and the release's frame is skipped", function()
  with(function()
    local h = host(1, 1)
    assertTrue(S.Hold("load"))
    assertFalse(S.Hold("load"), "a held key is a no-op")
    h.st:Start()
    frame(); frame()
    assertEqual(h.calls, 0, "no step while held")
    assertEqual(table.concat(S.Holds(), ","), "load")
    mocks.__now = mocks.__now + 0.016
    assertTrue(S.Release("load"))
    assertFalse(S.Release("load"), "a key not held is a no-op")
    mocks.__fireTimers()
    assertEqual(h.calls, 0, "no step in the frame the load ended in")
    frame()
    assertEqual(h.calls, 1)
  end)
end)

test("stepper: FrameFree answers false under a hold or in a skipped frame", function()
  with(function()
    assertTrue(S.FrameFree())
    S.SkipFrame()
    assertFalse(S.FrameFree(), "this frame is skipped")
    mocks.__now = mocks.__now + 0.016
    assertTrue(S.FrameFree(), "the next one is not")
    S.Hold("x")
    assertFalse(S.FrameFree())
  end)
end)

-- ── combat ───────────────────────────────────────────────────────────────────────────────────

test("stepper: in combat it takes no step and waits for PLAYER_REGEN_ENABLED, then goes on", function()
  with(function()
    local h = host(2, 1)
    h.st:Start()
    mocks.InCombatLockdown = function() return true end
    frame()
    assertEqual(h.calls, 0, "no step in combat")
    assertEqual(h.st:State(), "combat")
    assertTrue(h.st:IsRunning())
    assertEqual(frame(), 0, "nothing armed while it waits")
    local f = S.__combatFrame
    assertTrue(f ~= nil and f:IsEventRegistered("PLAYER_REGEN_ENABLED"), "one shared frame hears combat's end")
    mocks.InCombatLockdown = function() return false end
    f:GetScript("OnEvent")(f, "PLAYER_REGEN_ENABLED")
    assertEqual(h.calls, 0, "the resume arms, it does not step in the event")
    frame()
    assertEqual(h.calls, 1)
  end)
end)

test("stepper: combat = run steps in combat", function()
  with(function()
    local h = host(1, 1, { combat = "run" })
    h.st:Start()
    mocks.InCombatLockdown = function() return true end
    frame()
    assertEqual(h.calls, 1)
  end)
end)

-- ── the stand-down ───────────────────────────────────────────────────────────────────────────

test("stepper: Cancel leaves nothing armed and a later Start goes on", function()
  with(function()
    local h = host(3, 1)
    h.st:Start(); frame()
    assertTrue(h.st:Cancel(), "a pending handle was canceled")
    assertEqual(h.st:State(), "idle")
    assertEqual(frame(), 0, "the canceled handle never runs")
    assertFalse(h.st:Cancel(), "nothing pending now")
    h.st:Start(); frame(); frame()
    assertEqual(h.calls, 3, "the host's progress is its own")
  end)
end)

test("stepper: Cancel ends a combat wait, so combat's end arms nothing", function()
  with(function()
    local h = host(1, 1)
    h.st:Start()
    mocks.InCombatLockdown = function() return true end
    frame()
    assertTrue(h.st:Cancel())
    mocks.InCombatLockdown = function() return false end
    local f = S.__combatFrame
    f:GetScript("OnEvent")(f, "PLAYER_REGEN_ENABLED")
    assertEqual(frame(), 0)
    assertEqual(h.calls, 0)
  end)
end)

test("stepper: a latch that is down stops a step and refuses Start", function()
  with(function()
    local lc = LC:New{ name = "TestHost", standDown = function() end, standUp = function() end }
    local h = host(2, 1, { lifecycle = lc })
    h.st:Start()
    lc:Hold("disabled")
    frame()
    assertEqual(h.calls, 0, "no step while stood down")
    assertEqual(h.st:State(), "down")
    assertFalse(h.st:Start(), "Start refuses while down")
    assertEqual(frame(), 0)
    lc:Release("disabled")
    assertTrue(h.st:Start())
    frame()
    assertEqual(h.calls, 1)
  end)
end)

test("stepper: with no C_Timer.NewTimer, Start arms nothing and answers false", function()
  with(function()
    local saved = mocks.C_Timer
    mocks.C_Timer = {}
    local ok, err = pcall(function()
      local h = host(1, 1)
      assertFalse(h.st:Start())
      assertEqual(h.st:State(), "idle")
    end)
    mocks.C_Timer = saved
    if not ok then error(err, 0) end
  end)
end)
