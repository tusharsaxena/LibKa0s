-- tests/test_foreverdb_load.lua -- the ForeverDB load scheduler (ForeverDBLoad.lua minor 1 on
-- LibKa0s-ForeverDB-1.0, PL-LK-150 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/,
-- LibKa0s#150): when the 12 MB base loads (idle a few seconds after PLAYER_ENTERING_WORLD, out of
-- combat, once a session across every host; or on use, on the next safe frame; or never for a host
-- that says so), ForeverDB_Full through the same gate a frame after the base, the stepper's frame
-- skip, and what each load cost.
--
-- A "frame" here is one `__fireTimers` pass with `mocks.__now` moved first, as tests/test_stepper.lua
-- has it. The kit's timer queue records each handle's delay and fires every handle at the next pass,
-- so "after the delay" is read off the handle the scheduler armed. Every case installs the kit's fake
-- (invented data in ForeverDB's shape) and starts and ends with `__reset()`.

local T = _G.LK_TEST
local fdbLib, S, mocks, debuglog = T.foreverdb, T.stepper, T.mocks, T.debuglog
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local FDB        = dofile("tests/_kit/mock_foreverdb.lua")
local I          = FDB.IDS

local function clearStepper()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  S.__skipAt = nil
end

--- Run `fn(fake)` with the fake installed (client "forever" and preset "present" unless given),
--- out of combat, with an empty timer queue and no stepper holds; everything put back after.
local function with(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local saved = { combat = mocks.InCombatLockdown, now = mocks.__now, profile = mocks.__profileMs }
  mocks.InCombatLockdown = function() return false end
  local fake = FDB.install(mocks, opts)
  fdbLib.__reset()
  mocks.__fireTimers()
  clearStepper()
  local ok, err = pcall(fn, fake)
  fake.restore()
  mocks.InCombatLockdown, mocks.__now, mocks.__profileMs = saved.combat, saved.now, saved.profile
  fdbLib.__reset()
  mocks.__fireTimers()
  clearStepper()
  if not ok then error(err, 0) end
end

--- One frame: the clock moves on, then every handle armed before it runs. Answers how many ran.
local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

--- Fire `event` on the scheduler's one event frame, as the client would.
local function fire(event)
  local f = fdbLib.__loadFrame
  assertTrue(f ~= nil, "the scheduler's event frame exists")
  f:GetScript("OnEvent")(f, event)
end

--- The timer handles still armed: the queue called (`mocks.__timers()`) answers the live set, with
--- every canceled handle left out; a frame with an OnUpdate in that set has no `fn`.
local function pending()
  local out = {}
  for _, t in ipairs(mocks.__timers()) do
    if type(t) == "table" and type(t.fn) == "function" and t.delay ~= nil then out[#out + 1] = t end
  end
  return out
end

local function combat(on)
  mocks.InCombatLockdown = function() return on end
end

-- -- registration ---------------------------------------------------------------------------------

test("foreverdb load: ForeverDBLoad is minor 1, paired on the shell's minor, and loads nothing itself", function()
  assertEqual(fdbLib.MODULES.ForeverDBLoad, 1)
  assertEqual(fdbLib.__loadMinor, 1)
  assertEqual(fdbLib.__loadShellMinor, fdbLib.MINOR)
  assertEqual(fdbLib.LOAD_DELAY, 5, "the owner's few seconds")
  local src = Loader.readFile("LibKa0s/ForeverDBLoad.lua")
  assertFalse(src:find("LoadAddOn(", 1, true), "the shell's gate is the only LoadAddOn caller")
  assertFalse(src:find("_G.", 1, true), "globals read bare")
  assertFalse(src:find("_G[", 1, true), "globals read bare")
end)

test("foreverdb load: file load arms no timer and loads nothing; its frame hears only the world", function()
  local M = buildMocks()
  Loader.makeEnv(M)
  local fake = FDB.install(M, { preset = "present", client = "forever" })
  for _, file in ipairs({ "Core", "Compat", "Stepper", "ForeverDB", "ForeverDBLoad" }) do
    Loader.loadSource(Loader.readFile("LibKa0s/" .. file .. ".lua"), "@LibKa0s/" .. file .. ".lua", nil, M)
  end
  local lib = M.LibStub("LibKa0s-ForeverDB-1.0")
  assertEqual(fake.loads, 0, "no load at file load")
  assertEqual(#M.__timers, 0, "no timer at file load")
  local f = lib.__loadFrame
  assertTrue(f ~= nil and f:IsEventRegistered("PLAYER_ENTERING_WORLD"), "the world's entry is heard")
  assertFalse(f:IsEventRegistered("PLAYER_REGEN_ENABLED"), "combat's end only while a load waits")
  fake.restore()
end)

test("foreverdb load: without the load file the shell's members are unchanged", function()
  local M = buildMocks()
  Loader.makeEnv(M)
  for _, file in ipairs({ "Core", "Compat", "ForeverDB" }) do
    Loader.loadSource(Loader.readFile("LibKa0s/" .. file .. ".lua"), "@LibKa0s/" .. file .. ".lua", nil, M)
  end
  local lib = M.LibStub("LibKa0s-ForeverDB-1.0")
  assertNil(lib.ScheduleLoad); assertNil(lib.RequestLoad); assertNil(lib.LoadStats)
  assertTrue(type(lib.Available) == "function")
end)

test("foreverdb load: ScheduleLoad and RequestLoad refuse a descriptor with no host or a bad moment", function()
  assertFalse(pcall(fdbLib.ScheduleLoad, nil), "no descriptor")
  assertFalse(pcall(fdbLib.ScheduleLoad, {}), "no host")
  assertFalse(pcall(fdbLib.ScheduleLoad, { host = "A", moment = "soon" }), "an unknown moment")
  assertFalse(pcall(fdbLib.ScheduleLoad, { host = "A", full = "always" }), "an unknown Full moment")
  assertFalse(pcall(fdbLib.ScheduleLoad, { host = "A", delay = -1 }), "a negative delay")
  assertFalse(pcall(fdbLib.RequestLoad, {}), "no host")
end)

-- -- idle -------------------------------------------------------------------------------------------

test("foreverdb load: idle loads once, the delay after PLAYER_ENTERING_WORLD, never in the timer's frame", function()
  with({ preset = "present" }, function(fake)
    local ok, reason = fdbLib.ScheduleLoad{ host = "A" }
    assertTrue(ok); assertNil(reason)
    assertEqual(fdbLib.LoadMoment(), "idle", "idle is the default")
    assertEqual(#pending(), 0, "nothing armed before the world is entered")
    fire("PLAYER_ENTERING_WORLD")
    local p = pending()
    assertEqual(#p, 1, "one idle timer")
    assertEqual(p[1].delay, 5, "LOAD_DELAY seconds")
    assertEqual(fake.loads, 0, "nothing yet")
    frame()   -- the idle timer: arms the load's own frame and holds the stepper off
    assertEqual(fake.loads, 0, "never in the idle timer's frame")
    assertEqual(table.concat(S.Holds(), ","), "ForeverDB", "the stepper is held while the load is pending")
    frame()   -- the load's frame
    assertEqual(fake.loads, 1, "loaded")
    assertEqual(#S.Holds(), 0, "the hold is released")
    assertFalse(S.FrameFree(), "and no stepped work in the load's frame")
    assertEqual(fdbLib.LoadStats().base.via, "idle")
    frame(); frame()
    assertEqual(fake.loads, 1, "once")
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0, "a later loading screen arms nothing")
  end)
end)

test("foreverdb load: a host's delay is used, and the shortest of several hosts' wins", function()
  with({ preset = "present" }, function()
    fdbLib.ScheduleLoad{ host = "A", delay = 8 }
    fdbLib.ScheduleLoad{ host = "B", delay = 3 }
    fire("PLAYER_ENTERING_WORLD")
    local p = pending()
    assertEqual(#p, 1); assertEqual(p[1].delay, 3)
  end)
end)

test("foreverdb load: a host asking after the world is entered arms the idle load from then", function()
  with({ preset = "present" }, function(fake)
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0, "no host asked yet")
    fdbLib.ScheduleLoad{ host = "A" }
    assertEqual(#pending(), 1, "armed at the ask")
    frame(); frame()
    assertEqual(fake.loads, 1)
  end)
end)

test("foreverdb load: idle waits out combat, then loads on a frame after combat's end", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    fire("PLAYER_ENTERING_WORLD")
    combat(true)
    frame()   -- the idle timer lands in combat
    assertEqual(fake.loads, 0, "no load in combat")
    assertEqual(#S.Holds(), 0, "no hold while waiting for combat's end")
    assertTrue(fdbLib.__loadFrame:IsEventRegistered("PLAYER_REGEN_ENABLED"), "waits for combat's end")
    frame(); frame()
    assertEqual(fake.loads, 0, "still none")
    combat(false)
    fire("PLAYER_REGEN_ENABLED")
    assertFalse(fdbLib.__loadFrame:IsEventRegistered("PLAYER_REGEN_ENABLED"), "heard once")
    assertEqual(fake.loads, 0, "never in the event's own frame")
    frame()
    assertEqual(fake.loads, 1, "loaded after combat")
    assertEqual(fdbLib.LoadStats().combatWaits, 1)
  end)
end)

test("foreverdb load: combat starting between the arm and the load frame waits too", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    fire("PLAYER_ENTERING_WORLD")
    frame()
    combat(true)
    frame()
    assertEqual(fake.loads, 0)
    assertEqual(#S.Holds(), 0, "the hold is let go while combat lasts")
    combat(false)
    fire("PLAYER_REGEN_ENABLED")
    frame()
    assertEqual(fake.loads, 1)
  end)
end)

test("foreverdb load: a second host never loads twice; the strongest moment wins", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A", moment = "never" }
    assertEqual(fdbLib.LoadMoment(), "never")
    fdbLib.ScheduleLoad{ host = "B", moment = "use" }
    assertEqual(fdbLib.LoadMoment(), "use")
    fdbLib.ScheduleLoad{ host = "C" }
    fdbLib.ScheduleLoad{ host = "D" }
    assertEqual(fdbLib.LoadMoment(), "idle")
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 1, "one idle timer for every host")
    frame(); frame(); frame()
    assertEqual(fake.loads, 1, "one load")
    fdbLib.ScheduleLoad{ host = "E" }
    assertEqual(#pending(), 0, "a host asking after the load arms nothing")
    local r = fdbLib.LoadStats().requests
    assertEqual(r.A, "never"); assertEqual(r.B, "use"); assertEqual(r.C, "idle")
  end)
end)

test("foreverdb load: a host asking again replaces its own moment", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    fdbLib.ScheduleLoad{ host = "A", moment = "never" }
    assertEqual(fdbLib.LoadMoment(), "never")
    fire("PLAYER_ENTERING_WORLD")
    frame(); frame()
    assertEqual(fake.loads, 0)
  end)
end)

test("foreverdb load: an idle timer already armed is canceled when no host wants idle any more", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    fire("PLAYER_ENTERING_WORLD")
    fdbLib.ScheduleLoad{ host = "A", moment = "use" }
    assertEqual(#pending(), 0, "the idle timer is canceled")
    frame(); frame()
    assertEqual(fake.loads, 0)
  end)
end)

-- -- never ------------------------------------------------------------------------------------------

test("foreverdb load: never fires for a host set to never, and its own requests refuse", function()
  with({ preset = "present" }, function(fake)
    assertTrue((fdbLib.ScheduleLoad{ host = "A", moment = "never" }))
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0, "no idle timer")
    local ok, reason = fdbLib.RequestLoad{ host = "A" }
    assertFalse(ok); assertEqual(reason, "never")
    frame(); frame()
    assertEqual(fake.loads, 0, "nothing loaded")
    ok = fdbLib.RequestLoad{ host = "B" }
    assertTrue(ok, "another host may still ask")
    frame()
    assertEqual(fake.loads, 1)
  end)
end)

-- -- use --------------------------------------------------------------------------------------------

test("foreverdb load: use arms nothing at login; a lookup still loads in its own call", function()
  with({ preset = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A", moment = "use" }
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0, "nothing at login")
    assertEqual(fdbLib.NPC(I.gnoll).name, "Fixture Gnoll", "today's lookup")
    assertEqual(fake.loads, 1, "loaded by the lookup, as before")
    assertFalse(S.FrameFree(), "a lookup's load skips the stepper's frame too")
    assertEqual(fdbLib.LoadStats().base.via, "lookup")
  end)
end)

test("foreverdb load: RequestLoad loads on the next safe frame and answers a frame after the load", function()
  with({ preset = "present" }, function(fake)
    local heard = {}
    local ok, how = fdbLib.RequestLoad{ host = "A", onDone = function(a, b) heard[#heard + 1] = { a, b } end }
    assertTrue(ok); assertEqual(how, "pending")
    assertEqual(fake.loads, 0, "never in the caller's frame (a hover's, a key's)")
    local ok2, how2 = fdbLib.RequestLoad{ host = "B", onDone = function(a) heard[#heard + 1] = { a } end }
    assertTrue(ok2); assertEqual(how2, "pending", "joins the pending load")
    assertEqual(#pending(), 1, "one load frame armed")
    frame()
    assertEqual(fake.loads, 1)
    assertEqual(#heard, 0, "never told in the load's own frame")
    frame()
    assertEqual(#heard, 2, "both told")
    assertTrue(heard[1][1]); assertNil(heard[1][2])
    ok, how = fdbLib.RequestLoad{ host = "A", onDone = function() error("not called") end }
    assertTrue(ok); assertEqual(how, "loaded", "already readable: answered now, no callback")
    assertEqual(fdbLib.LoadStats().base.via, "use")
  end)
end)

test("foreverdb load: RequestLoad in combat waits for combat's end", function()
  with({ preset = "present" }, function(fake)
    combat(true)
    local ok, how = fdbLib.RequestLoad{ host = "A" }
    assertTrue(ok); assertEqual(how, "combat")
    frame()
    assertEqual(fake.loads, 0)
    combat(false)
    fire("PLAYER_REGEN_ENABLED")
    frame()
    assertEqual(fake.loads, 1)
  end)
end)

test("foreverdb load: a raising callback costs neither the load nor the other callbacks", function()
  with({ preset = "present" }, function(fake)
    local savedHandler, caught = mocks.geterrorhandler, nil
    mocks.geterrorhandler = function() return function(e) caught = e end end
    local told = false
    fdbLib.RequestLoad{ host = "A", onDone = function() error("host bug") end }
    fdbLib.RequestLoad{ host = "B", onDone = function() told = true end }
    frame(); frame()
    mocks.geterrorhandler = savedHandler
    assertEqual(fake.loads, 1)
    assertTrue(told, "the second host is told")
    assertTrue(caught ~= nil and tostring(caught):find("host bug", 1, true) ~= nil, "the raise reaches the handler")
  end)
end)

-- -- refusals -----------------------------------------------------------------------------------

test("foreverdb load: off Forever, or with ForeverDB missing, nothing is armed", function()
  with({ preset = "present", client = "retail" }, function(fake)
    local ok, reason = fdbLib.ScheduleLoad{ host = "A" }
    assertFalse(ok); assertEqual(reason, "client")
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0)
    ok, reason = fdbLib.RequestLoad{ host = "A" }
    assertFalse(ok); assertEqual(reason, "client")
    assertEqual(fake.loads, 0)
  end)
  with({ preset = "missing" }, function(fake)
    local ok, reason = fdbLib.ScheduleLoad{ host = "A" }
    assertFalse(ok); assertEqual(reason, "missing")
    fire("PLAYER_ENTERING_WORLD")
    assertEqual(#pending(), 0)
    assertEqual(fake.loads, 0)
  end)
end)

-- -- Full -------------------------------------------------------------------------------------------

test("foreverdb load: Full through the same gate, the base in one frame and Full in a later one", function()
  with({ preset = "present", full = "present" }, function(fake)
    local told
    local ok, how = fdbLib.RequestLoad{ host = "A", full = true, onDone = function(a) told = a end }
    assertTrue(ok); assertEqual(how, "pending")
    assertEqual(fake.loads + fake.fullLoads, 0, "nothing in the caller's frame")
    frame()
    assertEqual(fake.loads, 1, "the base first")
    assertEqual(fake.fullLoads, 0, "never both in one frame")
    frame()
    assertEqual(fake.fullLoads, 1, "then Full")
    assertNil(told, "not told in Full's own frame")
    frame()
    assertTrue(told)
    assertEqual(fdbLib.LoadStats().full.via, "use")
    ok, how = fdbLib.RequestLoad{ host = "A", full = true }
    assertTrue(ok); assertEqual(how, "loaded")
  end)
end)

test("foreverdb load: a base and a Full asked in one frame still load in two frames", function()
  -- red under: loadFrame("full") read only ready("base"), so the base's timer and Full's, armed in
  -- one frame, both ran in the next one and Full loaded in the base's frame (PL-LK-R)
  with({ preset = "present", full = "present" }, function(fake)
    assertEqual(select(2, fdbLib.RequestLoad{ host = "A" }), "pending")
    local told
    assertEqual(select(2, fdbLib.RequestLoad{ host = "B", full = true, onDone = function(a) told = a end }), "pending")
    frame()
    assertEqual(fake.loads, 1, "the base in the next frame")
    assertEqual(fake.fullLoads, 0, "never Full in the base's frame")
    assertTrue(fdbLib.LoadStats().pending.full, "Full re-armed for a later frame")
    frame()
    assertEqual(fake.fullLoads, 1, "then Full, in a frame of its own")
    frame()
    assertTrue(told)
  end)
  with({ preset = "present", full = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    fire("PLAYER_ENTERING_WORLD")
    frame()   -- the idle timer arms the base
    fdbLib.RequestLoad{ host = "B", full = true }
    frame()
    assertEqual(fake.loads, 1); assertEqual(fake.fullLoads, 0, "the idle base alone in its frame")
    frame()
    assertEqual(fake.fullLoads, 1)
  end)
end)

test("foreverdb load: a host's Full moment of idle loads Full on a frame after the idle base", function()
  with({ preset = "present", full = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A", full = "idle" }
    assertEqual(fdbLib.LoadMoment(true), "idle")
    fire("PLAYER_ENTERING_WORLD")
    frame()
    frame()
    assertEqual(fake.loads, 1); assertEqual(fake.fullLoads, 0, "the base alone in its frame")
    frame()
    assertEqual(fake.fullLoads, 1, "Full a frame later")
    assertEqual(fdbLib.LoadStats().full.via, "idle")
  end)
  with({ preset = "present", full = "present" }, function(fake)
    fdbLib.ScheduleLoad{ host = "A" }
    assertEqual(fdbLib.LoadMoment(true), "never", "Full is the host's choice, never by default")
    fire("PLAYER_ENTERING_WORLD")
    frame(); frame(); frame(); frame()
    assertEqual(fake.loads, 1); assertEqual(fake.fullLoads, 0)
  end)
end)

-- -- what each load cost --------------------------------------------------------------------------

test("foreverdb load: each load's ms and MB are kept, and the diagnostics line says them", function()
  with({ preset = "present", full = "present", onFullLoad = function() mocks.__profileMs = mocks.__profileMs + 850 end },
    function()
      assertEqual(fdbLib.LoadLine(), "ForeverDB load: nothing asked, nothing loaded")
      local A = mocks.C_AddOns
      local base = A.LoadAddOn
      A.LoadAddOn = function(name)
        if name == "ForeverDB" then mocks.__profileMs = mocks.__profileMs + 500 end
        return base(name)
      end
      fdbLib.ScheduleLoad{ host = "A" }
      fdbLib.ScheduleLoad{ host = "B", moment = "use" }
      fire("PLAYER_ENTERING_WORLD")
      frame(); frame()
      fdbLib.RequestLoad{ host = "B", full = true }
      frame()
      local s = fdbLib.LoadStats()
      assertEqual(s.base.ms, 500); assertEqual(s.full.ms, 850)
      assertTrue(type(s.base.mb) == "number" and s.base.mb >= 0, "the base's heap in MB")
      assertTrue(type(s.full.mb) == "number" and s.full.mb >= 0, "Full's heap in MB")
      assertEqual(s.moment, "idle")
      s.base.ms = 1
      assertEqual(fdbLib.LoadStats().base.ms, 500, "a fresh table each call")
      local line = fdbLib.LoadLine()
      assertTrue(line:find("^ForeverDB load: moment=idle %(2 hosts%)") ~= nil, line)
      assertTrue(line:find("base 500 ms +", 1, true) ~= nil, line)
      assertTrue(line:find(" MB (idle)", 1, true) ~= nil, line)
      assertTrue(line:find("Full 850 ms +", 1, true) ~= nil, line)
      assertTrue(line:find(" MB (use)", 1, true) ~= nil, line)
    end)
end)

test("foreverdb load: a base another addon loaded reads as such, with no cost", function()
  with({ preset = "present", loaded = true }, function()
    fdbLib.ScheduleLoad{ host = "A", moment = "use" }
    assertNil(fdbLib.LoadStats().base)
    assertTrue(fdbLib.LoadLine():find("base loaded by another addon", 1, true) ~= nil, fdbLib.LoadLine())
  end)
end)

local function reportLines()
  local D = debuglog:New{
    name = "FdbLoadDiag", title = "Fdb Load Diag", font = "Interface\\Fonts\\FRIZQT__.TTF",
    isEnabled = function() return true end, setEnabled = function() end, print = function() end,
  }
  local out = {}
  for _, line in ipairs(D:BuildDiagnostics().lines) do out[#out + 1] = line[2] end
  return out
end

local function lineWith(lines, needle)
  for _, s in ipairs(lines) do
    if s:find(needle, 1, true) then return s end
  end
  return nil
end

test("foreverdb load: the diagnostics report prints the load line once a host asked", function()
  with({ preset = "present" }, function(fake)
    assertNil(lineWith(reportLines(), "ForeverDB load:"), "no line while nothing was asked")
    fdbLib.ScheduleLoad{ host = "A" }
    assertEqual(lineWith(reportLines(), "ForeverDB load:"), fdbLib.LoadLine())
    assertEqual(fake.loads, 0, "the report loads nothing")
  end)
end)
