-- tests/test_stepper_index.lua -- LibKa0s-Stepper-1.0's `Stepper.Index` (StepperIndex.lua minor 1, LK-19A
-- of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH/, SearchMaster#19): an index rebuilt only when the
-- tables it is built from changed, a budget at a time, the old one answering until the new one is whole.
--
-- Most cases run with no clock, so a budget is a count of entries (200 a ms, at least one) and a step of
-- 0 is one tick: every step count below is exact.
--
-- red under: Stepper 3 without StepperIndex.lua (`S.Index` is nil)

local T = _G.LK_TEST
local S, mocks = T.stepper, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

--- Run `fn` out of combat with no clock; everything put back after.
local function with(fn)
  local saved = { now = mocks.__now, combat = mocks.InCombatLockdown, clock = mocks.debugprofilestop,
                  announce = S.Announce }
  mocks.debugprofilestop = nil
  mocks.InCombatLockdown = function() return false end
  local ok, err = pcall(fn)
  mocks.__now, mocks.InCombatLockdown, mocks.debugprofilestop = saved.now, saved.combat, saved.clock
  S.Announce = saved.announce
  if not ok then error(err, 0) end
end

--- A host over one table of numbers: `h.src` is the source, each entry's value doubled the data.
local function host(entries, extra)
  local h = { src = entries, builds = 0, reads = 0, stepped = {} }
  local d = {
    name = "test index",
    sources = function() h.reads = h.reads + 1; return { h.src or false } end,
    build = function(src, tick, stepped)
      h.builds = h.builds + 1
      h.stepped[#h.stepped + 1] = tostring(stepped)
      local out, n = {}, 0
      for i = 1, #src[1] do out[i] = src[1][i] * 2; n = n + 1; tick() end
      return out, n
    end,
  }
  for k, v in pairs(extra or {}) do d[k] = v end
  h.index = S.Index:New(d)
  return h
end

local function stepAll(index, budget)
  for calls = 1, 1000 do
    if index:Step(budget or 0) then return calls end
  end
  error("the index never finished")
end

--- SaveStep a tick at a time until nothing is left: the calls it took.
local function saveAll(index)
  for calls = 1, 1000 do
    if index:SaveStep(0) then return calls end
  end
  error("the save never finished")
end

local function list(t) return table.concat(t or { "nil" }, ",") end

test("stepper index: StepperIndex is at minor 1 and the major's key is 3.1", function()
  assertEqual(S.MODULES.StepperIndex, 1)
  assertEqual(S.MODULES.Stepper, 3)
  assertEqual(S.__indexMinor, 1)
  assertEqual(S.__indexShellMinor, S.MINOR)
end)

test("stepper index: New refuses a descriptor without name, sources or build", function()
  local function full()
    return { name = "x", sources = function() return {} end, build = function() end }
  end
  assertTrue(pcall(S.Index.New, S.Index, full()))
  assertFalse(pcall(S.Index.New, S.Index, nil), "no descriptor")
  for _, field in ipairs({ "name", "sources", "build" }) do
    local d = full()
    d[field] = nil
    local ok, err = pcall(S.Index.New, S.Index, d)
    assertFalse(ok, field)
    assertTrue(tostring(err):find("descriptor." .. field, 1, true) ~= nil, "names " .. field .. ": " .. tostring(err))
  end
  for _, field in ipairs({ "same", "extend" }) do
    local d = full()
    d[field] = true
    local ok, err = pcall(S.Index.New, S.Index, d)
    assertFalse(ok, field)
    assertTrue(tostring(err):find("descriptor." .. field, 1, true) ~= nil, "names " .. field)
  end
end)

test("stepper index: unchanged sources do no work", function()
  with(function()
    local h = host({ 1, 2, 3 })
    assertEqual(stepAll(h.index), 4, "one entry a step, and the step that finds the end")
    assertEqual(list((h.index:Get())), "2,4,6")
    local reads = h.reads
    for _ = 1, 3 do
      local done, reason = h.index:Step(0)
      assertTrue(done); assertNil(reason)
    end
    assertEqual(h.builds, 1)
    assertEqual(h.reads - reads, 3, "sources is read once a step")
  end)
end)

test("stepper index: a source that changes mid-build restarts the build", function()
  with(function()
    local h = host({ 1, 2, 3 })
    h.index:Step(0); h.index:Step(0)
    h.src = { 10, 20 }
    stepAll(h.index)
    assertEqual(h.builds, 2)
    assertEqual(list((h.index:Get())), "20,40", "table B from its first entry, none of A's rows")
    assertEqual(h.index:Status().steps, 3, "the restarted job counts its own steps")
  end)
end)

test("stepper index: the old index answers until the new one is complete", function()
  with(function()
    local h = host({ 1, 2, 3 })
    stepAll(h.index)
    local old, current = h.index:Get()
    assertTrue(current)
    h.src = { 7, 8 }
    assertEqual(select(2, h.index:Step(0)), "pending")
    local data
    data, current = h.index:Get()
    assertTrue(data == old, "the old table"); assertFalse(current)
    local ready, reason = h.index:Ready()
    assertFalse(ready); assertEqual(reason, "pending")
    stepAll(h.index)
    data, current = h.index:Get()
    assertEqual(list(data), "14,16"); assertTrue(current)
  end)
end)

test("stepper index: no step in combat", function()
  with(function()
    local h = host({ 1, 2, 3 })
    h.index:Step(0)
    mocks.InCombatLockdown = function() return true end
    for _ = 1, 3 do
      local done, reason = h.index:Step(0)
      assertFalse(done); assertEqual(reason, "combat")
    end
    assertTrue(h.index:Status().pending, "the job is kept")
    mocks.InCombatLockdown = function() return false end
    stepAll(h.index)
    assertEqual(h.index:Status().steps, 4, "combat took no step"); assertEqual(h.builds, 1)
    mocks.InCombatLockdown = function() return true end
    assertTrue((h.index:Step(0)), "a finished index has nothing to stop")
    local run = host({ 1, 2, 3 }, { combat = "run" })
    local done, reason = run.index:Step(0)
    assertFalse(done); assertEqual(reason, "pending")
  end)
end)

test("stepper index: same keeps the data and adopts the new sources", function()
  with(function()
    local seen
    local h = host({ 1, 2, 3 }, { same = function(old, new, tick)
      seen = { old[1], new[1] }
      tick()
      return true
    end })
    local a = h.src
    stepAll(h.index)
    local data = h.index:Get()
    h.src = { 1, 2, 3 }
    assertEqual(select(2, h.index:Step(0)), "pending", "the comparison ticks too")
    stepAll(h.index)
    assertTrue(seen[1] == a and seen[2] == h.src, "handed the old and the new sources")
    local now, current = h.index:Get()
    assertTrue(now == data, "the same table"); assertTrue(current)
    local s = h.index:Status()
    assertEqual(s.how, "kept"); assertEqual(s.rows, 3); assertEqual(h.builds, 1)
  end)
end)

test("stepper index: a same that says no builds", function()
  with(function()
    local h = host({ 1 }, { same = function() return false end })
    stepAll(h.index)
    h.src = { 5 }
    stepAll(h.index)
    assertEqual(h.index:Status().how, "built"); assertEqual(h.builds, 2)
    assertEqual(list((h.index:Get())), "10")
  end)
end)

test("stepper index: extend answers the new data, and nil falls back to a build", function()
  with(function()
    local h = host({ 1, 2 }, { extend = function(data, old, new, tick)
      if new[1][1] ~= old[1][1] then return nil end
      local out = {}
      for i = 1, #data do out[i] = data[i] end
      for i = #data + 1, #new[1] do out[i] = new[1][i] * 2; tick() end
      return out, #out
    end })
    stepAll(h.index)
    h.src = { 1, 2, 3 }
    stepAll(h.index)
    local s = h.index:Status()
    assertEqual(s.how, "extended"); assertEqual(s.rows, 3); assertEqual(h.builds, 1)
    assertEqual(list((h.index:Get())), "2,4,6")
    h.src = { 9 }
    stepAll(h.index)
    assertEqual(h.index:Status().how, "built"); assertEqual(list((h.index:Get())), "18")
  end)
end)

test("stepper index: with no source there is nothing to build", function()
  with(function()
    local h = host(nil)
    local ready, reason = h.index:Ready()
    assertTrue(ready); assertNil(reason)
    local done, why = h.index:Step(0)
    assertTrue(done); assertNil(why)
    local data, current = h.index:Get()
    assertNil(data); assertTrue(current)
    assertNil(h.index:Finish()); assertEqual(h.builds, 0)
    h.src = { 1, 2 }
    assertEqual(select(2, h.index:Ready()), "unbuilt")
    h.index:Step(0)
    h.src = nil
    assertTrue((h.index:Step(0)), "a source taken away drops the job")
    assertFalse(h.index:Status().pending)
  end)
end)

test("stepper index: Finish goes on from the steps; Finish(true) starts over", function()
  with(function()
    local h = host({ 1, 2, 3, 4, 5 })
    for _ = 1, 3 do h.index:Step(0) end
    assertEqual(list(h.index:Finish()), "2,4,6,8,10")
    assertEqual(h.index:Status().steps, 4); assertEqual(h.builds, 1)
    h = host({ 1, 2, 3, 4, 5 })
    for _ = 1, 3 do h.index:Step(0) end
    assertEqual(list(h.index:Finish(true)), "2,4,6,8,10")
    assertEqual(h.index:Status().steps, 1); assertEqual(h.builds, 2)
    assertEqual(list(h.stepped), "true,false", "build is told whether it may be stepped")
    h.index:Finish(true)
    assertEqual(h.builds, 2, "a current index is not built again")
    h.index:Reset()
    assertNil((h.index:Get())); assertNil(h.index:Status().how)
    mocks.InCombatLockdown = function() return true end
    assertEqual(#h.index:Finish(), 5, "Finish does not look at combat")
  end)
end)

test("stepper index: a build that raises clears the job and raises from the step", function()
  with(function()
    local h
    local broken = true
    h = host({ 1, 2 }, { build = function(src, tick)
      tick()
      if broken then error("invented failure", 0) end
      return { src[1][1] }, 1
    end })
    assertFalse((h.index:Step(0)))
    local ok, err = pcall(h.index.Step, h.index, 0)
    assertFalse(ok); assertEqual(err, "invented failure")
    assertFalse(h.index:Status().pending)
    broken = false
    assertEqual(stepAll(h.index), 2, "the next step starts afresh")
    assertEqual(list((h.index:Get())), "1")
  end)
end)

test("stepper index: one slice is shared by two indexes", function()
  with(function()
    local a, b = host({ 1, 2 }), host({ 5 })
    local function both()
      local slice = S.Index.Slice(0)
      assertFalse(slice:Spent(), "a fresh slice lets one index go forward")
      local doneA = a.index:Step(slice)
      if not doneA then assertTrue(slice:Spent()) end
      return doneA, (b.index:Step(slice))
    end
    local doneA, doneB = both()
    assertFalse(doneA); assertFalse(doneB); assertEqual(b.builds, 0, "nothing left for the second")
    both()
    assertEqual(b.builds, 0)
    doneA = both()
    assertTrue(doneA); assertEqual(b.builds, 1, "the first is done with the slice unspent")
    doneA, doneB = both()
    assertTrue(doneA); assertTrue(doneB)
  end)
end)

test("stepper index: with a clock, a step ends once its budget is spent, and true reads the clock at once", function()
  with(function()
    local now = 0
    mocks.debugprofilestop = function() now = now + 1; return now end
    local h = host({ 1 }, { build = function(_, tick)
      for _ = 1, 3 do tick(true) end
      return { "x" }, 1
    end })
    assertEqual(stepAll(h.index, 1), 4, "each heavy tick finds the budget spent")
    local s = h.index:Status()
    assertTrue(s.ms > 0); assertTrue(s.kb >= 0)
    h = host({ 1 }, { build = function(_, tick)
      for _ = 1, 100 do tick() end
      tick(64)
      return { "x" }, 1
    end })
    assertEqual(stepAll(h.index, 1), 3, "a look every 64 entries: at 64, and at 164 with the 64 added at once")
  end)
end)

test("stepper index: a tick outside a step does nothing, and nil is the owner's budget", function()
  with(function()
    local kept
    local h = host({ 1 }, { build = function(_, tick) kept = tick; return {}, 0 end })
    h.index:Finish()
    kept(); kept(true); kept(1000)
    local many = {}
    for i = 1, 1500 do many[i] = i end
    h = host(many)
    h.index:Step()
    assertTrue(h.index:Status().pending, "1,000 entries a step with no clock")
    assertTrue((h.index:Step()), "and the rest in the second")
  end)
end)

test("stepper index: the notice begins and ends once, and is dropped when a build raises", function()
  with(function()
    local log = {}
    S.Announce = {
      Active = function() return true end,
      Begin = function(_, hostKey, key) log[#log + 1] = ("begin %s %s"):format(tostring(hostKey), key); return true end,
      End = function(_, hostKey, key, info) log[#log + 1] = ("end %s %s %d"):format(tostring(hostKey), key, info.steps) end,
      Drop = function(_, hostKey, key) log[#log + 1] = ("drop %s %s"):format(tostring(hostKey), key) end,
    }
    local h = host({ 1, 2 }, { announce = "things", host = "TEST" })
    stepAll(h.index); h.index:Step(0)
    assertEqual(list(log), "begin TEST things,end TEST things 3")
    log = {}
    h.src = { 4 }
    h.index:Step(0)
    h.src = { 5, 6 }
    h.index:Ready()
    assertEqual(list(log), "begin TEST things,drop TEST things", "a job on other tables is dropped")
    log = {}
    h = host({ 1 }, { announce = "things", build = function() error("invented failure", 0) end })
    assertFalse(pcall(h.index.Step, h.index, 0))
    assertEqual(list(log), "begin nil things,drop nil things")
    log = {}
    S.Announce = { Active = function() return false end }
    h = host({ 1 }, { announce = "things" })
    stepAll(h.index)
    assertEqual(#log, 0, "no host registered: only Active is read")
  end)
end)

-- -- the store (LK-19D) --------------------------------------------------------------------------------
--
-- red under: the same file before LK-19D, which reads no `store` and has no SaveStep

--- A host whose index keeps its data in `h.saved` ({ data, rows, sources }), one tick an entry.
local function stored(entries, saved, extra)
  local h
  local log = {}
  local d = {
    store = {
      load = function(tick)
        log[#log + 1] = "load"
        tick()
        local s = h and h.saved or saved
        if s then return s.data, s.rows, s.sources end
      end,
      save = function(data, rows, sources, tick)
        for _ = 1, #data do tick() end
        log[#log + 1] = "save"
        h.saved = { data = data, rows = rows, sources = sources }
      end,
    },
  }
  for k, v in pairs(extra or {}) do d[k] = v end
  h = host(entries, d)
  h.log, h.saved = log, saved
  return h
end

test("stepper index: New refuses a store without load or save", function()
  local function nop() end
  for _, bad in ipairs({ true, {}, { load = nop }, { save = nop } }) do
    local ok, err = pcall(S.Index.New, S.Index,
      { name = "x", sources = function() return {} end, build = function() end, store = bad })
    assertFalse(ok)
    assertTrue(tostring(err):find("descriptor.store", 1, true) ~= nil, tostring(err))
  end
end)

test("stepper index: saved data built from today's sources is done and nothing is built", function()
  with(function()
    local src = { 1, 2 }
    local h = stored(src, { data = { 2, 4 }, rows = 2, sources = { src } })
    h.index:Step(0)
    local s = h.index:Status()
    assertFalse(s.built, "not before load has answered"); assertTrue(s.pending)
    stepAll(h.index)
    s = h.index:Status()
    assertEqual(h.builds, 0); assertEqual(s.how, "saved"); assertEqual(s.rows, 2); assertTrue(s.current)
    assertEqual(list((h.index:Get())), "2,4")
    assertTrue((h.index:SaveStep(0)))
    assertEqual(list(h.log), "load", "loaded data is never saved")
  end)
end)

test("stepper index: saved data from other sources answers while same or build works", function()
  with(function()
    local old = { 1, 2 }
    local h = stored({ 1, 2, 3 }, { data = { 2, 4 }, rows = 2, sources = { old } })
    h.index:Step(0); h.index:Step(0)
    local data, current = h.index:Get()
    assertEqual(list(data), "2,4", "the saved data answers meanwhile"); assertFalse(current)
    stepAll(h.index)
    assertEqual(list((h.index:Get())), "2,4,6"); assertEqual(h.index:Status().how, "built")
    h = stored({ 1, 2 }, { data = { 2, 4 }, rows = 2, sources = { old } },
      { same = function(a, b) return #a[1] == #b[1] end })
    stepAll(h.index)
    assertEqual(h.index:Status().how, "kept"); assertEqual(h.builds, 0)
    assertTrue((h.index:SaveStep(0))); assertEqual(list(h.log), "load", "kept from the saved copy")
  end)
end)

test("stepper index: a load that answers nil builds, and SaveStep saves that once", function()
  with(function()
    local h = stored({ 1, 2 })
    assertTrue((h.index:SaveStep(0)), "nothing to save before a build")
    stepAll(h.index)
    assertEqual(h.builds, 1); assertEqual(h.index:Status().how, "built")
    local done, reason = h.index:SaveStep(0)
    assertFalse(done); assertEqual(reason, "pending")
    assertEqual(saveAll(h.index), 2, "a tick a call")
    assertEqual(list(h.log), "load,save"); assertEqual(h.saved.sources[1], h.src)
    assertTrue((h.index:SaveStep(0))); assertEqual(list(h.log), "load,save", "once")
    h.src = { 7 }
    stepAll(h.index)
    assertEqual(list(h.log), "load,save", "a rebuild does not load: finished data is at hand")
    h.index:SaveStep(); assertEqual(list(h.saved.data), "14", "the new data is saved in its turn")
    h.index:Reset()
    assertTrue((h.index:SaveStep(0)), "nothing after a reset")
  end)
end)

test("stepper index: saving waits for combat and drops a half-saved index that was replaced", function()
  with(function()
    local h = stored({ 1, 2, 3 })
    stepAll(h.index)
    h.index:SaveStep(0)
    mocks.InCombatLockdown = function() return true end
    local done, reason = h.index:SaveStep(0)
    assertFalse(done); assertEqual(reason, "combat")
    mocks.InCombatLockdown = function() return false end
    h.src = { 9 }
    stepAll(h.index)
    saveAll(h.index)
    assertEqual(list(h.log), "load,save"); assertEqual(list(h.saved.data), "18")
  end)
end)

test("stepper index: a cycle that only loads begins no notice", function()
  with(function()
    local log = {}
    S.Announce = {
      Active = function() return true end,
      Begin = function(_, _, key) log[#log + 1] = "begin " .. key; return true end,
      End = function(_, _, key, info) log[#log + 1] = ("end %s %d"):format(key, info.steps) end,
      Drop = function(_, _, key) log[#log + 1] = "drop " .. key end,
    }
    local src = { 1 }
    stepAll(stored(src, { data = { 2 }, rows = 1, sources = { src } }, { announce = "things" }).index)
    assertEqual(#log, 0)
    stepAll(stored(src, nil, { announce = "things" }).index)
    assertEqual(list(log), "begin things,end things 3")
  end)
end)
