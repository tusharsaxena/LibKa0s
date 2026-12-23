-- tests/test_stepper_announce.lua -- LibKa0s-Stepper-1.0's load-time announcer (minor 2, LN-LK-01 of
-- Ka0sAddonsCommonTasks docs/2026-12-23-LOAD_NOTICES/, the owner's request of 2026-12-23): whatever
-- indexing runs at load says so in chat, one end line per host with each job's time on an ungated
-- clock, a shared job printed once across hosts, nothing from a disabled host, and the stepper's
-- `announce` field. From minor 3 (LN-LK-02, the owner's ruling of 2026-12-23: "change the indexing
-- message to just the done message to reduce clutter and spam") there is no start line at all.
--
-- A "frame" here moves `mocks.__now` and fires the handles armed with no delay; `linger()` fires the
-- rest too (the summary's ANNOUNCE_LINGER handle), as the kit's queue would at its next pass. The
-- wall clock is the kit's debugprofilestop (`mocks.__profileMs`), moved by hand.
--
-- red under: Stepper minor 1 (no Announce, no `announce` field); Stepper minor 2 (a start line,
-- "Indexing: a, b...", the frame after a host's first Begin, and ANNOUNCE_STRINGS.ANNOUNCE_START)

local T = _G.LK_TEST
local S, mocks = T.stepper, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local A = S.Announce or {}

local function clear()
  if S.__resetAnnounce then S.__resetAnnounce() end
  mocks.__fireTimers()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  for st in pairs(S.__waiting) do S.__waiting[st] = nil end
  S.__skipAt = nil
end

--- Run `fn` with no host, an empty queue, out of combat; everything put back after.
local function with(fn)
  local saved = { now = mocks.__now, combat = mocks.InCombatLockdown, clock = mocks.debugprofilestop,
                  profile = mocks.__profileMs }
  mocks.InCombatLockdown = function() return false end
  clear()
  local ok, err = pcall(fn)
  mocks.__now, mocks.InCombatLockdown, mocks.debugprofilestop = saved.now, saved.combat, saved.clock
  mocks.__profileMs = saved.profile
  clear()
  if not ok then error(err, 0) end
end

--- One frame: the handles armed with no delay run; a delayed one stays queued.
local function frame()
  mocks.__now = mocks.__now + 0.016
  local queue, kept = mocks.__timers, {}
  for i = #queue, 1, -1 do
    if (queue[i].delay or 0) > 0 then table.insert(kept, 1, table.remove(queue, i)) end
  end
  local ran = mocks.__fireTimers()
  for _, t in ipairs(kept) do mocks.__timers[#mocks.__timers + 1] = t end
  return ran
end

--- Every armed handle runs, the summary's linger among them.
local function linger()
  mocks.__now = mocks.__now + 3
  return mocks.__fireTimers()
end

local function ms(n) mocks.__profileMs = mocks.__profileMs + n end

--- A host whose lines are collected; `opts` adds to (or overrides) its Announce options.
local function host(key, opts)
  local h = { lines = {}, on = true }
  local o = {
    print = function(text) h.lines[#h.lines + 1] = text end,
    enabled = function() return h.on end,
    shared = { "foreverdb", "creatures", "creaturesRebuild", "recipes", "foreverdbFull" },
  }
  for k, v in pairs(opts or {}) do o[k] = v end
  A:Host(key, o)
  return h
end

-- -- the version and the registration ------------------------------------------------------------

test("announce: Stepper is at minor 3 with Announce, its strings, its job keys and a 3 s linger", function()
  assertEqual(S.MINOR, 3)
  assertEqual(S.MODULES.Stepper, 3)
  assertEqual(type(S.Announce), "table")
  for _, name in ipairs({ "Host", "Unhost", "Active", "Begin", "End", "Drop" }) do
    assertEqual(type(S.Announce[name]), "function", name)
  end
  assertEqual(S.ANNOUNCE_LINGER, 3)
  assertEqual(S.ANNOUNCE_JOBS.FOREVERDB, "foreverdb")
  assertEqual(S.ANNOUNCE_JOBS.CREATURES, "creatures")
  assertEqual(S.ANNOUNCE_JOBS.CREATURES_REBUILD, "creaturesRebuild")
  assertEqual(S.ANNOUNCE_JOBS.RECIPES, "recipes")
  assertEqual(S.ANNOUNCE_JOBS.FOREVERDB_FULL, "foreverdbFull")
  assertNil(S.ANNOUNCE_STRINGS.ANNOUNCE_START, "minor 3: no start line, so no start string")
  assertEqual(S.ANNOUNCE_STRINGS.ANNOUNCE_DONE, "Indexing done: %s")
end)

test("announce: Host refuses a missing key or print, and Active says whether any host is registered", function()
  with(function()
    assertFalse(A:Active(), "no host")
    assertFalse(pcall(A.Host, A, nil, { print = print }), "no key")
    assertFalse(pcall(A.Host, A, "X", {}), "no print")
    host("X")
    assertTrue(A:Active())
    assertTrue(A:Unhost("X"))
    assertFalse(A:Unhost("X"), "not registered any more")
    assertFalse(A:Active())
  end)
end)

-- -- one end line per host, and never a start line -----------------------------------------------

test("announce: one end line with each job's time once all ended, and no start line", function()
  with(function()
    local h = host("IS", { label = function(k) return ({ warm = "history" })[k] end })
    assertTrue(A:Begin("IS", "warm"))
    assertEqual(#h.lines, 0, "nothing inside Begin")
    frame()
    assertEqual(#h.lines, 0, "no start line the frame after")
    assertTrue(A:Begin(nil, "creatures"), "a later job joins the summary")
    ms(1940)
    assertTrue(A:End(nil, "creatures", { steps = 374 }))
    frame()
    assertEqual(#h.lines, 0, "no end line while a job runs")
    ms(60)
    assertTrue(A:End("IS", "warm", { steps = 1 }))
    frame()
    assertEqual(#h.lines, 0, "the end line waits out the linger")
    linger()
    assertEqual(h.lines[1], "Indexing done: history 2.00 s, creatures 1.94 s (374 steps)")
    assertEqual(#h.lines, 1)
    linger()
    assertEqual(#h.lines, 1, "the summary closed")
  end)
end)

test("announce: a job running for many frames prints nothing until its end line", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "creatures")
    for _ = 1, 60 do frame() end
    assertEqual(#h.lines, 0, "no start line, however long the job runs")
    assertEqual(#mocks.__timers(), 0, "and no handle armed for one")
    ms(940); A:End(nil, "creatures", { steps = 60 })
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: creatures 0.94 s (60 steps)")
  end)
end)

test("announce: a job beginning and ending in one frame prints its end line alone", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "foreverdb")
    ms(520)
    A:End(nil, "foreverdb")
    frame()
    assertEqual(#h.lines, 0, "nothing before the linger")
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: ForeverDB 0.52 s")
  end)
end)

test("announce: a job chaining on a done one within the linger joins its end line", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "foreverdb"); ms(500); A:End(nil, "foreverdb")
    frame()
    assertEqual(#h.lines, 0)
    A:Begin(nil, "creatures")
    frame()
    assertEqual(#h.lines, 0, "no start line for the chained job")
    ms(1000); A:End(nil, "creatures", { steps = 60 })
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: ForeverDB 0.50 s, creatures 1.00 s (60 steps)")
  end)
end)

test("announce: a job beginning after the summary closed opens a new one", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "recipes"); ms(30); A:End(nil, "recipes")
    linger()
    A:Begin(nil, "creaturesRebuild"); frame(); ms(250); A:End(nil, "creaturesRebuild", { steps = 9 })
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: recipes 0.03 s | "
      .. "Indexing done: creature rebuild 0.25 s (9 steps)")
  end)
end)

test("announce: the linger handle is ANNOUNCE_LINGER seconds, and a Begin within it cancels it", function()
  with(function()
    host("IS")
    A:Begin(nil, "foreverdb"); A:End(nil, "foreverdb")
    local delays = {}
    for _, t in ipairs(mocks.__timers()) do delays[#delays + 1] = tostring(t.delay) end
    table.sort(delays)
    assertEqual(table.concat(delays, ","), "3", "the linger alone: no next-frame handle for a start line")
    A:Begin(nil, "creatures")
    local live = 0
    for _, t in ipairs(mocks.__timers()) do if t.delay == 3 then live = live + 1 end end
    assertEqual(live, 0, "the linger is canceled while a job runs")
  end)
end)

-- -- shared jobs -----------------------------------------------------------------------------------

test("announce: a shared job prints once with two hosts, from the first registered that takes part", function()
  with(function()
    local is, tc = host("IS"), host("TC")
    assertTrue(A:Begin(nil, "foreverdb"))
    assertFalse(A:Begin("TC", "foreverdb"), "a host cannot double a shared job")
    ms(500); A:End(nil, "foreverdb")
    assertTrue(A:Begin("TC", "recipes"), "a host key given for a shared job is ignored")
    ms(20); A:End("TC", "recipes")
    linger()
    assertEqual(table.concat(is.lines, " | "), "Indexing done: ForeverDB 0.50 s, recipes 0.02 s")
    assertEqual(#tc.lines, 0, "the second host prints nothing about either")
  end)
end)

test("announce: a host is attributed only the shared jobs its `shared` lists", function()
  with(function()
    local lh = host("LH", { shared = {} })
    local tc = host("TC", { shared = { recipes = true } })
    assertFalse(A:Begin(nil, "foreverdb"), "no host takes part in the ForeverDB load")
    assertTrue(A:Begin(nil, "recipes"))
    A:End(nil, "recipes")
    linger()
    assertEqual(#lh.lines, 0)
    assertEqual(tc.lines[1], "Indexing done: recipes 0.00 s")
  end)
end)

test("announce: a disabled host is silent, and the other host takes the shared job", function()
  with(function()
    local is, tc = host("IS"), host("TC")
    is.on = false
    assertFalse(A:Begin("IS", "warm"), "a disabled host's own job is not recorded")
    assertTrue(A:Begin(nil, "foreverdb"))
    A:End(nil, "foreverdb")
    linger()
    assertEqual(#is.lines, 0)
    assertEqual(tc.lines[1], "Indexing done: ForeverDB 0.00 s")
    tc.on = false
    assertFalse(A:Begin(nil, "recipes"), "no enabled host: nothing recorded, nothing prints")
    linger()
    assertEqual(#tc.lines, 1)
  end)
end)

test("announce: a host turned off before a line is due drops its summary unprinted", function()
  with(function()
    local h = host("IS")
    A:Begin("IS", "warm")
    h.on = false
    A:End("IS", "warm")
    linger()
    assertEqual(#h.lines, 0, "no end line once off")
    assertTrue(next(S.__announce.sums) == nil, "the summary is dropped")
    h.on = true
    A:Begin("IS", "warm"); frame()
    A:End("IS", "warm")
    h.on = false
    linger()
    assertEqual(#h.lines, 0, "turned off during the linger: still no end line")
  end)
end)

test("announce: a raising enabled() reads off and reaches the error handler", function()
  with(function()
    local errs = {}
    local savedHandler = mocks.geterrorhandler
    mocks.geterrorhandler = function() return function(e) errs[#errs + 1] = tostring(e) end end
    local ok, err = pcall(function()
      local h = host("IS", { enabled = function() error("bad setting") end })
      assertFalse(A:Begin(nil, "recipes"))
      assertEqual(#h.lines, 0)
      assertEqual(#errs, 1)
    end)
    mocks.geterrorhandler = savedHandler
    if not ok then error(err, 0) end
  end)
end)

-- -- timing, combat, localization -------------------------------------------------------------------

test("announce: the time is wall time on debugprofilestop, read with no debug gate", function()
  with(function()
    local h = host("IS")
    A:Begin("IS", "warm"); frame()
    ms(1234)
    A:End("IS", "warm", { steps = 3 })
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: warm 1.23 s (3 steps)")
  end)
end)

test("announce: without debugprofilestop the time is GetTime's", function()
  with(function()
    mocks.debugprofilestop = nil
    local h = host("IS")
    A:Begin("IS", "warm"); frame()
    mocks.__now = mocks.__now + 2
    A:End("IS", "warm")
    linger()
    assertEqual(#h.lines, 1)
    assertTrue(h.lines[1]:find("^Indexing done: warm 2%.0%d s$") ~= nil, h.lines[1])
  end)
end)

test("announce: combat starting while a job runs notes it paused; End's paused says the same", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "creatures"); A:Begin("IS", "warm"); frame()
    local f = S.__announce.frame
    assertTrue(f ~= nil and f:IsEventRegistered("PLAYER_REGEN_DISABLED"), "combat's start heard while a job runs")
    f:GetScript("OnEvent")(f, "PLAYER_REGEN_DISABLED")
    A:End(nil, "creatures", { steps = 4 })
    A:End("IS", "warm")
    assertFalse(f:IsEventRegistered("PLAYER_REGEN_DISABLED"), "and only then")
    linger()
    assertEqual(h.lines[1], "Indexing done: creatures 0.00 s (4 steps, paused for combat), warm 0.00 s (paused for combat)")
    A:Begin("IS", "warm"); A:End("IS", "warm", { paused = true }); linger()
    assertEqual(h.lines[2], "Indexing done: warm 0.00 s (paused for combat)")
    assertEqual(#h.lines, 2)
  end)
end)

test("announce: nothing begins in combat", function()
  with(function()
    local h = host("IS")
    mocks.InCombatLockdown = function() return true end
    assertFalse(A:Begin(nil, "recipes"))
    assertFalse(A:Begin("IS", "warm"))
    linger()
    assertEqual(#h.lines, 0)
  end)
end)

test("announce: the host's L and label replace the library's words, and an ANNOUNCE_START it carries is never read", function()
  with(function()
    local L = setmetatable({ ANNOUNCE_START = "Indexation : %s...", ANNOUNCE_DONE = "Indexation finie : %s",
      ANNOUNCE_SECONDS = "%.2f s", ANNOUNCE_STEPS = "%d pas", ANNOUNCE_JOB_FOREVERDB = "Base" },
      { __index = function(_, k) return k end })   -- an AceLocale table answers its key on a miss
    local h = host("IS", { L = L, label = function(k) if k == "warm" then return "historique" end end })
    A:Begin(nil, "foreverdb"); A:Begin("IS", "warm"); A:Begin(nil, "recipes"); frame()
    assertEqual(#h.lines, 0, "the host's start string prints nothing")
    A:End(nil, "foreverdb"); A:End("IS", "warm", { steps = 2 }); A:End(nil, "recipes")
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexation finie : Base 0.00 s, historique 0.00 s (2 pas), recipes 0.00 s",
      "a key the host has not got reads English")
  end)
end)

test("announce: Drop forgets a job unprinted; a summary left empty closes silently", function()
  with(function()
    local h = host("IS")
    A:Begin("IS", "warm")
    assertTrue(A:Drop("IS", "warm"))
    assertFalse(A:Drop("IS", "warm"), "not running")
    linger()
    assertEqual(#h.lines, 0)
    A:Begin("IS", "warm"); A:Begin(nil, "recipes"); frame()
    A:End("IS", "warm"); A:Drop(nil, "recipes")
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: warm 0.00 s", "the dropped job is left out")
  end)
end)

test("announce: a host's print that raises reaches the error handler and costs nothing else", function()
  with(function()
    local errs = {}
    local savedHandler = mocks.geterrorhandler
    mocks.geterrorhandler = function() return function(e) errs[#errs + 1] = tostring(e) end end
    local ok, err = pcall(function()
      host("IS", { print = function() error("chat gone") end })
      local tc = host("TC", { shared = {} })
      A:Begin(nil, "recipes"); A:End(nil, "recipes"); A:Begin("TC", "own"); A:End("TC", "own")
      linger()
      assertEqual(#errs, 1)
      assertEqual(tc.lines[1], "Indexing done: own 0.00 s")
    end)
    mocks.geterrorhandler = savedHandler
    if not ok then error(err, 0) end
  end)
end)

-- -- silence and cost with no host -------------------------------------------------------------------

test("announce: with no host every call is false, prints nothing, arms nothing and allocates nothing", function()
  with(function()
    assertFalse(A:Begin(nil, "foreverdb"))
    assertFalse(A:End(nil, "foreverdb"))
    assertFalse(A:Drop("IS", "warm"))
    assertEqual(#mocks.__timers(), 0, "no handle armed")
    collectgarbage("collect")
    collectgarbage("stop")
    local before = collectgarbage("count")
    for _ = 1, 10000 do
      A:Active(); A:Begin(nil, "recipes"); A:End(nil, "recipes", nil); A:Drop(nil, "recipes")
    end
    local grown = collectgarbage("count") - before
    collectgarbage("restart")
    assertEqual(grown, 0, "40,000 guarded calls allocate nothing")
  end)
end)

-- -- the stepper's announce field ---------------------------------------------------------------------

local function stepHost(n, extra)
  local h = { calls = 0 }
  local d = { name = "test warm", step = function()
    h.calls = h.calls + 1
    ms(10)
    return h.calls >= n
  end }
  for k, v in pairs(extra or {}) do d[k] = v end
  h.st = S:New(d)
  return h
end

test("announce: New refuses an announce or host that is not a non-empty string", function()
  assertFalse(pcall(S.New, S, { name = "x", step = function() return true end, announce = 3 }))
  assertFalse(pcall(S.New, S, { name = "x", step = function() return true end, announce = "" }))
  assertFalse(pcall(S.New, S, { name = "x", step = function() return true end, announce = "a", host = {} }))
end)

test("announce: a stepper with announce begins at its first real step and ends with its steps", function()
  with(function()
    local h = host("LH")
    local s = stepHost(3, { announce = "warm", host = "LH" })
    s.st:Start()
    assertEqual(#h.lines, 0)
    assertNil(S.__announce.sums.LH, "nothing begins inside Start")
    frame()                                     -- step 1, and the job begins
    frame()                                     -- step 2: no start line
    assertEqual(#h.lines, 0)
    assertTrue(S.__announce.sums.LH ~= nil, "the job is running")
    frame()                                     -- step 3: done
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: warm 0.03 s (3 steps)")
  end)
end)

test("announce: a stepper's combat wait is noted paused, and Stats says so", function()
  with(function()
    local h = host("LH")
    local s = stepHost(2, { announce = "warm", host = "LH" })
    s.st:Start(); frame()
    mocks.InCombatLockdown = function() return true end
    frame()
    assertEqual(s.st:State(), "combat")
    mocks.InCombatLockdown = function() return false end
    S.__combatFrame:GetScript("OnEvent")(S.__combatFrame, "PLAYER_REGEN_ENABLED")
    frame()
    assertTrue(s.st:Stats().paused)
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: warm 0.02 s (2 steps, paused for combat)")
  end)
end)

test("announce: a canceled stepper's job is dropped unprinted, and a stepper without announce says nothing", function()
  with(function()
    local h = host("LH")
    local s = stepHost(5, { announce = "warm", host = "LH" })
    s.st:Start(); frame(); frame()
    s.st:Cancel()
    linger()
    assertEqual(#h.lines, 0, "no line at all for a canceled run")
    local quiet = stepHost(1)
    quiet.st:Start(); frame(); linger()
    assertEqual(#h.lines, 0)
  end)
end)

test("announce: a stepper whose shared job key another seam runs does not double it", function()
  with(function()
    local h = host("IS")
    A:Begin(nil, "recipes")
    local s = stepHost(1, { announce = "recipes" })
    s.st:Start(); frame()
    A:End(nil, "recipes", { steps = 7 })
    linger()
    assertEqual(table.concat(h.lines, " | "), "Indexing done: recipes 0.01 s (7 steps)")
  end)
end)
