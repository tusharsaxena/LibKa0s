-- tests/test_options_skin_notice_arm.lua -- O.SkinNoticeArm (OptionsSkinPickerQueue.lua minor 2,
-- LIB-PCS-25 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP, PrettyChat's review U-1):
-- the one-time skin notice with its combat retry owned by the library.
--
-- O.SkinNotice answers nil, "combat" and leaves the retry to the host, and fourteen addons carried
-- the same hand-rolled NOTICE_RETRY block for it: a stood-down host records only, a combat answer
-- arms ONE cancelable 5 s timer that asks again, and the stand-down cancels it so nothing fires on a
-- disabled addon (slash-commands-§7). This is that block, once: SkinNoticeArm(spec, store, opts)
-- answers a handle whose Ask() is the host's MaybeShowSkinNotice and whose Cancel() is its
-- stand-down arm.

local K = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  K.test, K.assertEqual, K.assertTrue, K.assertFalse, K.assertNil
local Bench = dofile("tests/fixture_skin_picker.lua")
local OWNER = Bench.OWNER
local env, register, instance, specFor = Bench.env, Bench.register, Bench.instance, Bench.specFor

local function cell(v)
  local c = { v = v, writes = 0 }
  c.store = { get = function() return c.v end, set = function(x) c.v = x; c.writes = c.writes + 1 end }
  return c
end

--- A C_Timer that records its NewTimer handles, so a case can count the live ones and fire them.
local function installClock(m)
  local clk = { timers = {} }
  m.C_Timer = {
    After = function() end,
    NewTimer = function(delay, fn)
      local t = { delay = delay, fn = fn, off = false }
      function t.Cancel() t.off = true end
      clk.timers[#clk.timers + 1] = t
      return t
    end,
  }
  function clk.live()
    local n = 0
    for _, t in ipairs(clk.timers) do if not t.off then n = n + 1 end end
    return n
  end
  function clk.fire()
    local due, ran = clk.timers, 0
    clk.timers = {}
    for _, t in ipairs(due) do
      if not t.off then t.off = true; ran = ran + 1; t.fn() end
    end
    return ran
  end
  m.__clk = clk
  return clk
end

local function live(m) return m.__clk.live() end

local function bench()
  local m, Skin, lib = env()
  local a = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  installClock(m)
  return m, O, a, lib
end

test("skin notice arm: OptionsSkinPickerQueue is at minor 3 and every instance carries SkinNoticeArm", function()
  local _, O, _, lib = bench()
  assertEqual(lib.MODULES.OptionsSkinPickerQueue, 3)
  assertEqual(type(O.SkinNoticeArm), "function")
end)

test("skin notice arm: out of combat Ask shows the notice exactly as SkinNotice does, and arms nothing", function()
  local m, O, a, lib = bench()
  local c = cell(nil)
  local n = O.SkinNoticeArm(specFor(a), c.store)
  local f, why = n.Ask()
  assertTrue(f ~= nil and f:IsShown(), "the claimant shows it")
  assertNil(why)
  assertEqual(c.v, lib.SKIN_NOTICE_VERSION)
  assertEqual(live(m), 0)
  assertFalse(n.Pending())
end)

test("skin notice arm: in combat Ask arms ONE retry, and the retry after combat shows it", function()
  local m, O, a = bench()
  local c = cell(nil)
  local n = O.SkinNoticeArm(specFor(a), c.store)
  m.InCombatLockdown = function() return true end
  local f, why = n.Ask()
  assertNil(f)
  assertEqual(why, "combat")
  assertEqual(c.writes, 0, "nothing claimed or recorded in combat")
  n.Ask()
  n.Ask()
  assertEqual(live(m), 1, "one retry however often it is asked")
  assertTrue(n.Pending())
  assertEqual(m.__clk.timers[1].delay, 5, "the collection's NOTICE_RETRY")
  m.__clk.fire()                       -- still in combat: it asks again and re-arms
  assertEqual(live(m), 1, "a retry in combat arms the next one")
  assertEqual(c.writes, 0)
  m.InCombatLockdown = function() return false end
  m.__clk.fire()
  assertEqual(c.writes, 1, "shown and recorded once combat is over")
  assertEqual(live(m), 0)
  assertFalse(n.Pending())
end)

test("skin notice arm: Cancel puts the retry out, so nothing fires on a stood-down addon", function()
  local m, O, a = bench()
  local c = cell(nil)
  local n = O.SkinNoticeArm(specFor(a), c.store)
  m.InCombatLockdown = function() return true end
  n.Ask()
  n.Cancel()
  assertEqual(live(m), 0, "the stand-down leaves nothing armed (slash-commands-§7)")
  assertFalse(n.Pending())
  m.InCombatLockdown = function() return false end
  assertEqual(m.__clk.fire(), 0)
  assertEqual(c.writes, 0)
  n.Cancel()                             -- twice is harmless
  m.InCombatLockdown = function() return true end
  n.Ask()
  assertEqual(live(m), 1, "a stood-up host's next combat ask arms a fresh retry")
end)

test("skin notice arm: a stood-down host records only, and a retry that fires stood down does nothing", function()
  local m, O, a, lib = bench()
  local down = false
  local c = cell(nil)
  local n = O.SkinNoticeArm(specFor(a), c.store, { isStoodDown = function() return down end })
  m.InCombatLockdown = function() return true end
  n.Ask()
  assertEqual(live(m), 1)
  down = true
  -- the host forgot to Cancel: the fire still writes nothing and shows nothing
  m.InCombatLockdown = function() return false end
  m.__clk.fire()
  assertEqual(c.writes, 0, "no record from a timer on a stood-down addon")
  assertEqual(live(m), 0)
  local f, why = n.Ask()
  assertNil(f)
  assertEqual(why, "standdown")
  lib.__noticeClaimed = lib.SKIN_NOTICE_VERSION
  local _, why2 = n.Ask()
  assertEqual(why2, "standdown", "the host's answer while stood down, as its own block gave")
  assertEqual(c.v, lib.SKIN_NOTICE_VERSION, "and it still records a notice another addon claimed (SG-L3)")
end)

test("skin notice arm: a stand-down while a retry waits cancels it on the next ask", function()
  local m, O, a = bench()
  local down = false
  local n = O.SkinNoticeArm(specFor(a), cell(nil).store, { isStoodDown = function() return down end })
  m.InCombatLockdown = function() return true end
  n.Ask()
  down = true
  n.Ask()
  assertEqual(live(m), 0)
  assertFalse(n.Pending())
end)

test("skin notice arm: a spec function is built on every ask, the retry's included", function()
  local m, O, a = bench()
  local built = 0
  local n = O.SkinNoticeArm(function() built = built + 1; return specFor(a) end, cell(nil).store)
  m.InCombatLockdown = function() return true end
  n.Ask()
  assertEqual(built, 1)
  m.InCombatLockdown = function() return false end
  m.__clk.fire()
  assertEqual(built, 2)
end)

test("skin notice arm: the host's own scheduler and canceler are used when given", function()
  local m, O, a = bench()
  local queued, canceled = {}, {}
  local n = O.SkinNoticeArm(specFor(a), cell(nil).store, {
    retry = 3,
    schedule = function(delay, fn) local h = { delay = delay, fn = fn }; queued[#queued + 1] = h; return h end,
    cancel = function(h) canceled[#canceled + 1] = h end,
  })
  m.InCombatLockdown = function() return true end
  n.Ask()
  assertEqual(#queued, 1)
  assertEqual(queued[1].delay, 3)
  assertEqual(live(m), 0, "no C_Timer when the host schedules")
  n.Cancel()
  assertEqual(canceled[1], queued[1])
end)

test("skin notice arm: with no timer to arm, a combat ask answers combat and never recurses", function()
  local m, O, a = bench()
  local saved = m.C_Timer
  m.C_Timer = nil
  local n = O.SkinNoticeArm(specFor(a), cell(nil).store)
  m.InCombatLockdown = function() return true end
  local ok, f, why = pcall(n.Ask)
  m.C_Timer = saved
  assertTrue(ok, tostring(f))
  assertEqual(why, "combat")
  assertFalse(n.Pending())
end)

test("skin notice arm: a raising isStoodDown or spec builder costs the ask, not the host", function()
  local m, O, a = bench()
  local errs = {}
  local savedHandler = m.geterrorhandler
  m.geterrorhandler = function() return function(e) errs[#errs + 1] = e end end
  local n = O.SkinNoticeArm(function() error("no spec") end, cell(nil).store,
    { isStoodDown = function() error("no state") end })
  local ok, f, why = pcall(n.Ask)
  m.geterrorhandler = savedHandler
  assertTrue(ok, tostring(f))
  assertNil(f)
  assertEqual(why, "unavailable")
  assertTrue(#errs >= 1, "the raise is reported")
  assertEqual(live(m), 0)
  assertTrue(a ~= nil)
end)

test("skin notice arm: a scheduler that runs at once never recurses, and arms nothing", function()
  local m, O, a = bench()
  local runs = 0
  local n = O.SkinNoticeArm(specFor(a), cell(nil).store, {
    schedule = function(_, fn) runs = runs + 1; fn(); return nil end,
  })
  m.InCombatLockdown = function() return true end
  local ok, f, why = pcall(n.Ask)
  assertTrue(ok, tostring(f))
  assertEqual(why, "combat")
  assertEqual(runs, 1)
  assertFalse(n.Pending())
end)
