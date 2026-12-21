-- tests/test_stepper_idle.lua -- LibKa0s-Stepper-1.0's idle queue (minor 1, PL-LK-X7 of
-- Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/): work no frame the player caused
-- should pay for, run once a session, IDLE_DELAY seconds after PLAYER_ENTERING_WORLD, out of
-- combat, never in a skipped frame or under a hold, one job a frame.
--
-- A "frame" here is one `__fireTimers` pass with `mocks.__now` moved first, as in
-- tests/test_stepper.lua.

local T = _G.LK_TEST
local S, mocks = T.stepper, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

--- Run `fn` with a fresh idle queue, no holds, no skip, out of combat; everything put back after.
local function with(fn)
  local saved = { now = mocks.__now, combat = mocks.InCombatLockdown, loggedIn = mocks.IsLoggedIn }
  mocks.__fireTimers()
  S.__resetIdle()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  S.__skipAt = nil
  mocks.InCombatLockdown = function() return false end
  local ok, err = pcall(fn)
  mocks.__now, mocks.InCombatLockdown, mocks.IsLoggedIn = saved.now, saved.combat, saved.loggedIn
  mocks.__fireTimers()
  S.__resetIdle()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  S.__skipAt = nil
  if not ok then error(err, 0) end
end

local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

--- Fire `event` on the idle queue's one event frame, as the client would.
local function fire(event)
  local f = S.__idleFrame
  assertTrue(f ~= nil, "the idle queue's event frame exists")
  f:GetScript("OnEvent")(f, event)
end

--- The armed handles' delays, in order (canceled ones left out).
local function delays()
  local out = {}
  for _, t in ipairs(mocks.__timers()) do
    if type(t) == "table" and t.delay ~= nil and type(t.fn) == "function" then out[#out + 1] = t.delay end
  end
  return out
end

test("stepper idle: the idle delay is a few seconds, the members are there", function()
  assertEqual(S.IDLE_DELAY, 5)
  assertEqual(type(S.WhenIdle), "function")
  assertEqual(type(S.RunIdle), "function")
  assertEqual(type(S.IdleState), "function")
end)

test("stepper idle: a job runs IDLE_DELAY after PLAYER_ENTERING_WORLD, never before, once", function()
  with(function()
    local runs = 0
    assertTrue(S.WhenIdle("t.a", function() runs = runs + 1 end))
    assertEqual(S.IdleState("t.a"), "queued")
    assertEqual(#delays(), 0, "nothing is armed before the world is entered")
    frame()
    assertEqual(runs, 0)

    fire("PLAYER_ENTERING_WORLD")
    assertEqual(table.concat(delays(), ","), "5", "one handle at the idle delay")
    assertEqual(runs, 0, "nothing inside the event")
    frame()
    assertEqual(runs, 1, "the job ran in the timer's frame")
    assertEqual(S.IdleState("t.a"), "done")
    assertEqual(frame(), 0, "nothing left armed")
    assertFalse(S.WhenIdle("t.a", function() runs = runs + 1 end), "once a session: the key is spent")
    frame()
    assertEqual(runs, 1)
  end)
end)

test("stepper idle: a key queued twice is one job; the first fn is the one kept", function()
  with(function()
    local seen = {}
    assertTrue(S.WhenIdle("t.k", function() seen[#seen + 1] = "first" end))
    assertFalse(S.WhenIdle("t.k", function() seen[#seen + 1] = "second" end))
    fire("PLAYER_ENTERING_WORLD"); frame()
    assertEqual(table.concat(seen, ","), "first")
  end)
end)

test("stepper idle: one job a frame, in the order queued", function()
  with(function()
    local seen = {}
    S.WhenIdle("t.1", function() seen[#seen + 1] = 1 end)
    S.WhenIdle("t.2", function() seen[#seen + 1] = 2 end)
    S.WhenIdle("t.3", function() seen[#seen + 1] = 3 end)
    fire("PLAYER_ENTERING_WORLD")
    frame(); assertEqual(table.concat(seen, ","), "1")
    frame(); assertEqual(table.concat(seen, ","), "1,2")
    frame(); assertEqual(table.concat(seen, ","), "1,2,3")
    assertEqual(frame(), 0)
  end)
end)

test("stepper idle: a job queued after the idle moment runs on the next free frame", function()
  with(function()
    S.WhenIdle("t.early", function() end)
    fire("PLAYER_ENTERING_WORLD"); frame()
    local runs = 0
    S.WhenIdle("t.late", function() runs = runs + 1 end)
    assertEqual(table.concat(delays(), ","), "0", "no second wait of IDLE_DELAY")
    assertEqual(runs, 0, "never inside the caller")
    frame()
    assertEqual(runs, 1)
  end)
end)

test("stepper idle: a later loading screen arms nothing again", function()
  with(function()
    S.WhenIdle("t.once", function() end)
    fire("PLAYER_ENTERING_WORLD"); frame()
    assertFalse(S.__idleFrame:IsEventRegistered("PLAYER_ENTERING_WORLD"), "the world's entry is heard once")
  end)
end)

test("stepper idle: only PLAYER_ENTERING_WORLD anchors the moment, IsLoggedIn arms nothing", function()
  -- A harness (KickCD's) answers IsLoggedIn true at load: reading it would arm a timer in every
  -- host's lib:New and every suite that counts armed timers would see it.
  with(function()
    mocks.IsLoggedIn = function() return true end
    local runs = 0
    S.WhenIdle("t.lod", function() runs = runs + 1 end)
    assertEqual(#delays(), 0, "nothing armed before the world is entered")
    frame()
    assertEqual(runs, 0)
    fire("PLAYER_ENTERING_WORLD"); frame()
    assertEqual(runs, 1)
  end)
end)

test("stepper idle: in combat it waits for PLAYER_REGEN_ENABLED, then runs on a later frame", function()
  with(function()
    local runs = 0
    S.WhenIdle("t.c", function() runs = runs + 1 end)
    fire("PLAYER_ENTERING_WORLD")
    mocks.InCombatLockdown = function() return true end
    frame()
    assertEqual(runs, 0, "no job in combat")
    assertEqual(#delays(), 0, "nothing armed while it waits")
    assertTrue(S.__idleFrame:IsEventRegistered("PLAYER_REGEN_ENABLED"), "it waits for combat's end")
    mocks.InCombatLockdown = function() return false end
    fire("PLAYER_REGEN_ENABLED")
    assertEqual(runs, 0, "never inside the event")
    assertFalse(S.__idleFrame:IsEventRegistered("PLAYER_REGEN_ENABLED"))
    frame()
    assertEqual(runs, 1)
  end)
end)

test("stepper idle: a skipped frame or a hold puts the job off a frame", function()
  with(function()
    local runs = 0
    S.WhenIdle("t.h", function() runs = runs + 1 end)
    fire("PLAYER_ENTERING_WORLD")
    S.Hold("t.load")
    frame(); frame()
    assertEqual(runs, 0, "no job under a hold")
    S.Release("t.load")     -- the release's frame is skipped too
    mocks.__fireTimers()    -- the same frame: GetTime has not moved
    assertEqual(runs, 0, "nor in the frame the load ended in")
    frame()
    assertEqual(runs, 1)
  end)
end)

test("stepper idle: RunIdle runs a queued job now and the idle moment skips it", function()
  with(function()
    local seen = {}
    S.WhenIdle("t.now", function() seen[#seen + 1] = "now" end)
    S.WhenIdle("t.next", function() seen[#seen + 1] = "next" end)
    assertTrue(S.RunIdle("t.now"))
    assertEqual(table.concat(seen, ","), "now", "in the caller's frame")
    assertEqual(S.IdleState("t.now"), "done")
    assertFalse(S.RunIdle("t.now"), "a spent key")
    assertFalse(S.RunIdle("t.never"), "an unknown key")
    fire("PLAYER_ENTERING_WORLD"); frame(); frame()
    assertEqual(table.concat(seen, ","), "now,next")
  end)
end)

test("stepper idle: a job that raises reaches the error handler and costs no other job", function()
  with(function()
    local savedHandler, caught = mocks.geterrorhandler, {}
    mocks.geterrorhandler = function() return function(err) caught[#caught + 1] = err end end
    local runs = 0
    S.WhenIdle("t.bad", function() error("boom") end)
    S.WhenIdle("t.good", function() runs = runs + 1 end)
    fire("PLAYER_ENTERING_WORLD")
    local ok = pcall(frame)
    frame()
    mocks.geterrorhandler = savedHandler
    assertTrue(ok, "the timer's frame does not raise")
    assertEqual(#caught, 1)
    assertTrue(tostring(caught[1]):find("boom", 1, true) ~= nil)
    assertEqual(runs, 1, "the next job still ran")
  end)
end)

test("stepper idle: WhenIdle refuses an empty key or a missing fn", function()
  with(function()
    assertFalse(pcall(S.WhenIdle, "", function() end))
    assertFalse(pcall(S.WhenIdle, "t.x", nil))
    assertNil(S.IdleState("t.x"))
  end)
end)
