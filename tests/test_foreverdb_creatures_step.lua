-- tests/test_foreverdb_creatures_step.lua -- LibKa0s-ForeverDB-1.0's stepped index build
-- (ForeverDBCreatures.lua minor 1, NS-FIX-2 of Ka0sAddonsCommonTasks docs/2026-12-18-NPC_SEARCH/):
-- PrepareIndexesStep advances every creature index a budget at a time and never loads ForeverDB;
-- once a host has stepped, no lookup builds; IndexStatus says what is current and what is pending;
-- and the drops and skins indexes keep one packed number per entry with every answer unchanged.
--
-- The conventions of tests/test_foreverdb_creatures.lua: the kit's fake (tests/_kit/mock_foreverdb.lua)
-- with the client it means, the adapter's session state reset before and after. Every row is
-- INVENTED (ForeverDB is GPL-3.0 and this repo is MIT); the extreme ids below are invented too.

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local I   = FDB.IDS

--- `fn(fake)` with the fake installed and no clock, so a step's budget is a count of entries and
--- every case is deterministic; everything put back after.
local function with(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local fake = FDB.install(mocks, opts)
  local clock = mocks.debugprofilestop
  if not opts.clock then mocks.debugprofilestop = nil end
  fdbLib.__reset()
  local ok, err = pcall(fn, fake)
  mocks.debugprofilestop = clock
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

local function inCombat(fn)
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(fn)
  mocks.InCombatLockdown = saved
  if not ok then error(err, 0) end
end

--- Step with `budget` until done: the number of calls it took. Raises on any reason but pending.
local function stepAll(budget, cap)
  for calls = 1, cap or 10000 do
    local done, reason = fdbLib.PrepareIndexesStep(budget)
    if done then
      assertNil(reason, "done answers no reason")
      return calls
    end
    assertEqual(reason, "pending", "only pending while work remains")
  end
  error("the stepped build never finished")
end

--- Step one entry at a time until `drops` is mid-build (minor 3 builds `itemNames` first).
local function stepIntoDrops()
  for _ = 1, 1000 do
    assertEqual(select(2, fdbLib.PrepareIndexesStep(0)), "pending")
    if fdbLib.IndexStatus().drops.pending then return end
  end
  error("drops never started")
end

local CREATURES = { I.gnoll, I.kobold, I.vendor, I.trainer, I.wanderer, I.stalker, I.mentor, I.artisan }

--- Every index-backed answer, as one string: rows in order with their chance, name and origin.
local function answers()
  local out = {}
  for _, npc in ipairs(CREATURES) do
    for _, name in ipairs({ "DropsOf", "SkinsInto", "VendorItems" }) do
      local rows, origin = fdbLib[name](npc)
      local parts = { name, npc, tostring(origin) }
      for _, r in ipairs(rows) do
        parts[#parts + 1] = table.concat({ r.id, tostring(r.chance), tostring(r.name), tostring(r.price) }, ":")
      end
      out[#out + 1] = table.concat(parts, " ")
    end
    for _, r in ipairs(fdbLib.QuestsOf(npc)) do
      local items = {}
      for _, it in ipairs(r.items) do items[#items + 1] = it.id .. "@" .. tostring(it.chance) end
      out[#out + 1] = table.concat({ "Q", npc, r.id, r.relation, table.concat(items, ",") }, " ")
    end
  end
  for _, q in ipairs({ "fixture", "stalker", "fangs", "errand" }) do
    local n, t = {}, {}
    for _, r in ipairs(fdbLib.SearchNPCs(q)) do n[#n + 1] = r.id end
    for _, r in ipairs(fdbLib.SearchQuests(q)) do t[#t + 1] = r.id end
    out[#out + 1] = q .. " " .. table.concat(n, ",") .. " / " .. table.concat(t, ",")
  end
  return table.concat(out, "\n")
end

--- The DropsOf and SkinsInto lines of an answers() string: the two answers read off a pair index
--- alone (VendorItems and QuestsOf also read rows at answer time, which Full changes).
local function pairLines(text)
  local out = {}
  for line in text:gmatch("[^\n]+") do
    if line:find("^DropsOf") or line:find("^SkinsInto") then out[#out + 1] = line end
  end
  return table.concat(out, "\n")
end

-- -- the stepped build ---------------------------------------------------------------------------

test("foreverdb step: PrepareIndexesStep is a member, and a step of one entry finishes over many calls", function()
  assertEqual(type(fdbLib.PrepareIndexesStep), "function")
  with({ loaded = true }, function()
    local calls = stepAll(0)
    assertTrue(calls > #CREATURES, "a budget of 0 is one entry a call: " .. calls .. " calls")
    local s, overall = fdbLib.IndexStatus()
    for name, e in pairs(s) do
      assertTrue(e.built, name); assertTrue(e.current, name); assertFalse(e.pending, name)
      assertTrue(e.steps > 1 or e.rows <= 1, name .. " was built over several steps")
    end
    assertFalse(overall.pending); assertTrue(overall.stepping)
    assertEqual(select("#", fdbLib.PrepareIndexesStep(0)), 2, "exactly two values")
    assertTrue((fdbLib.PrepareIndexesStep(0)), "done stays done")
  end)
end)

test("foreverdb step: the stepped answers are exactly the synchronous ones, base and Full", function()
  local sync, syncFull, stepped, steppedFull
  with({ full = "present" }, function()
    fdbLib.PrepareIndexes(); sync = answers()
    fdbLib.LoadFull(); fdbLib.PrepareIndexes(); syncFull = answers()
  end)
  with({ full = "present", loaded = true }, function()
    stepAll(0); stepped = answers()
    fdbLib.LoadFull(); stepAll(0); steppedFull = answers()
    assertEqual(fdbLib.IndexStatus().drops.origin, "full")
  end)
  assertEqual(stepped, sync, "over the base")
  assertEqual(steppedFull, syncFull, "over Full")
  assertTrue(sync ~= syncFull, "the fixture's Full changes an answer")
end)

test("foreverdb step: with a clock, a step stops once its budget is spent and the costs are measured", function()
  with({ loaded = true, clock = true }, function()
    local now = 0
    mocks.debugprofilestop = function() now = now + 10; return now end
    local calls = stepAll(1)
    assertTrue(calls > 1, "a clock past the budget ends the step: " .. calls .. " calls")
    local d = fdbLib.IndexStatus().drops
    assertTrue(type(d.ms) == "number" and d.ms > 0, "measured with debugprofilestop")
    assertTrue(d.kb >= 0); assertEqual(d.rows, 6); assertEqual(d.origin, "base")
  end)
  with({ loaded = true, clock = true }, function()
    assertEqual(stepAll(1000), 1, "a frozen clock never spends the budget: one call builds the six"
      .. " and the item -> quests index, stepped too (PL-LK-R), not a step of its own")
  end)
end)

test("foreverdb step: a combat lockdown advances nothing and keeps the progress", function()
  local straight
  with({ loaded = true }, function()
    stepAll(0)
    straight = fdbLib.IndexStatus().drops.steps
  end)
  with({ loaded = true }, function()
    stepIntoDrops()
    assertTrue(fdbLib.IndexStatus().drops.pending, "drops is mid-build")
    inCombat(function()
      for _ = 1, 3 do
        local done, reason = fdbLib.PrepareIndexesStep(0)
        assertFalse(done); assertEqual(reason, "combat")
      end
      assertTrue(fdbLib.IndexStatus().drops.pending, "the build is kept in combat")
      assertFalse(fdbLib.IndexStatus().drops.built)
    end)
    stepAll(0)
    assertEqual(fdbLib.IndexStatus().drops.steps, straight, "resumed where it stopped, not restarted")
  end)
end)

test("foreverdb step: loading Full mid-build restarts that build on Full's tables", function()
  with({ full = "present", loaded = true }, function()
    stepIntoDrops()
    assertTrue(fdbLib.IndexStatus().drops.pending)
    assertTrue(fdbLib.LoadFull())
    stepAll(0)
    local s = fdbLib.IndexStatus()
    assertEqual(s.drops.origin, "full"); assertEqual(s.skins.origin, "full"); assertEqual(s.vendors.origin, "full")
    local rows, origin = fdbLib.DropsOf(I.wanderer)
    assertEqual(#rows, 1); assertEqual(rows[1].id, I.ore); assertEqual(origin, "full")
  end)
end)

-- -- the lookups once a host steps ---------------------------------------------------------------

test("foreverdb step: once a host steps, a lookup before any build answers unavailable and builds nothing", function()
  with({ loaded = true }, function()
    assertEqual(select(2, fdbLib.PrepareIndexesStep(0)), "pending")
    local rows, origin = fdbLib.DropsOf(I.gnoll)
    assertNil(next(rows)); assertNil(origin, "cannot say now")
    assertNil(next((fdbLib.VendorItems(I.vendor)))); assertNil(next(fdbLib.QuestsOf(I.gnoll)))
    assertNil(next(fdbLib.SearchNPCs("fixture"))); assertNil(next(fdbLib.SearchQuests("fixture")))
    assertEqual(fdbLib.SearchNPCs(tostring(I.stalker))[1].id, I.stalker, "the id row still answers")
    for name, e in pairs(fdbLib.IndexStatus()) do assertFalse(e.built, name .. " built by a lookup") end
    stepAll(0)
    assertEqual(#(fdbLib.DropsOf(I.gnoll)), 3, "answers once the steps built it")
  end)
end)

test("foreverdb step: while Full's rebuild steps, the lookups answer from the base's index", function()
  with({ full = "present", loaded = true }, function()
    stepAll(0)
    local before = answers()
    assertTrue(fdbLib.LoadFull())
    assertEqual(select(2, fdbLib.PrepareIndexesStep(0)), "pending")
    local s, overall = fdbLib.IndexStatus()
    assertTrue(s.drops.built); assertFalse(s.drops.current); assertTrue(s.drops.pending)
    assertTrue(s.quests.current, "quests reads no Full table"); assertTrue(overall.pending)
    local rows, origin = fdbLib.DropsOf(I.kobold)
    assertEqual(#rows, 1); assertEqual(rows[1].id, I.blade); assertEqual(origin, "base", "the base's index")
    assertNil(next((fdbLib.DropsOf(I.wanderer))), "Full's row is not seen yet")
    assertEqual(pairLines(answers()), pairLines(before), "every drop and skin answer is the base index's")
    assertTrue(fdbLib.IndexStatus().drops.pending, "no lookup finished or replaced the build")
    stepAll(0)
    rows, origin = fdbLib.DropsOf(I.kobold)
    assertEqual(rows[1].id, I.ore); assertEqual(rows[2].id, I.blade); assertEqual(origin, "full")
    s, overall = fdbLib.IndexStatus()
    assertTrue(s.drops.current); assertFalse(s.drops.pending); assertFalse(overall.pending)
  end)
end)

test("foreverdb step: once a host steps, a swapped table is not rebuilt by a lookup", function()
  with({ loaded = true }, function(fake)
    stepAll(0)
    local swapped = {}
    for k, v in pairs(fake.data.drop) do swapped[k] = v end
    swapped[I.pebble] = { I.kobold, 5000 }
    fake.data.drop = swapped
    assertEqual(#(fdbLib.DropsOf(I.kobold)), 1, "the index built before the swap answers")
    assertFalse(fdbLib.IndexStatus().drops.current)
    stepAll(0)
    assertEqual(fdbLib.DropsOf(I.kobold)[1].id, I.pebble, "the steps rebuild it")
  end)
end)

test("foreverdb step: PrepareIndexes still builds in one go after a host stepped", function()
  with({ loaded = true }, function()
    stepIntoDrops()
    assertTrue((fdbLib.PrepareIndexes()))
    local s, overall = fdbLib.IndexStatus()
    for name, e in pairs(s) do
      assertTrue(e.current, name); assertFalse(e.pending, name)
      -- itemNames builds first (minor 3), so the steps finished it before drops began
      if name == "itemNames" then assertTrue(e.steps > 1, name) else assertEqual(e.steps, 1, name) end
    end
    assertFalse(overall.pending)
    assertTrue((fdbLib.PrepareIndexesStep(0)), "nothing left to step")
  end)
end)

test("foreverdb step: a host that never steps keeps the build-on-first-use behavior", function()
  with({ loaded = true }, function()
    assertEqual(#(fdbLib.DropsOf(I.gnoll)), 3)
    local s, overall = fdbLib.IndexStatus()
    assertTrue(s.drops.built); assertTrue(s.drops.current); assertEqual(s.drops.steps, 1)
    assertFalse(s.vendors.built); assertTrue(overall.pending); assertFalse(overall.stepping)
  end)
end)

-- -- the never-load guarantee --------------------------------------------------------------------

test("foreverdb step: PrepareIndexesStep never loads ForeverDB", function()
  with({}, function(fake)
    local done, reason = fdbLib.PrepareIndexesStep(1000)
    assertFalse(done); assertEqual(reason, "unloaded"); assertEqual(fake.loads, 0)
    local s, overall = fdbLib.IndexStatus()
    assertFalse(s.drops.current); assertFalse(overall.pending, "nothing can be pending unloaded")
    assertEqual(fake.loads, 0, "IndexStatus loads nothing")
    fake.loadNow()
    assertEqual(stepAll(1000), 1, "another addon loaded it: the steps run")
    assertEqual(fake.loads, 0)
  end)
  for _, opts in ipairs({ { preset = "missing" }, { preset = "present", client = "retail" } }) do
    with(opts, function(fake)
      local done, reason = fdbLib.PrepareIndexesStep(1000)
      assertFalse(done); assertEqual(reason, opts.client == "retail" and "client" or "missing")
      assertEqual(fake.loads, 0)
    end)
  end
  with({ preset = "reshaped" }, function(fake)
    fdbLib.Available()
    assertEqual(fake.loads, 1)
    assertEqual(select(2, fdbLib.PrepareIndexesStep(1000)), "reshaped", "Available()'s kept reason")
  end)
end)

test("foreverdb step: an unloaded ForeverDB answers before a combat lockdown, and combat before work", function()
  with({}, function()
    inCombat(function() assertEqual(select(2, fdbLib.PrepareIndexesStep(1000)), "unloaded") end)
  end)
  with({ loaded = true }, function()
    inCombat(function() assertEqual(select(2, fdbLib.PrepareIndexesStep(1000)), "combat") end)
    for name, e in pairs(fdbLib.IndexStatus()) do assertFalse(e.pending, name .. " started in combat") end
  end)
end)

-- -- Full over the same skins and vendors (minor 5, LK-19C) -------------------------------------------
--
-- ForeverDB_Full's `skin` and `vend` tables are new tables holding the base's rows, in the installed data;
-- the kit's own Full fixture has other rows there, so an equal Full is made here by copying the base's.
-- red under: minor 4, which rebuilt both.

local function copyRows(t)
  local out = {}
  for k, r in pairs(t) do
    if type(r) == "table" then
      local row = {}
      for i = 1, #r do row[i] = r[i] end
      out[k] = row
    else
      out[k] = r
    end
  end
  return out
end

--- A Full whose `drop` is its own and whose `skin` and `vend` are the base's rows, edited by `edit`.
local function equalFull(base, edit)
  local F = FDB.fullFixture()
  F.skin, F.vend = copyRows(base.skin), copyRows(base.vend)
  if edit then edit(F, base) end
  return F
end

--- Step over the base, load an equal Full, step again, then `fn(status, fake)`.
local function overEqualFull(edit, fn, opts)
  local base = FDB.fixture()
  opts = opts or {}
  opts.data, opts.full, opts.fullData, opts.loaded = base, "present", equalFull(base, edit), true
  with(opts, function(fake)
    stepAll(0)
    if opts.before then opts.before() end
    assertTrue(fdbLib.LoadFull())
    if opts.between then opts.between() end
    local calls = stepAll(0)
    fn(fdbLib.IndexStatus(), fake, calls)
  end)
end

test("foreverdb step: Full with the same skins and vendors keeps both indexes", function()
  overEqualFull(nil, function(s)
    assertEqual(s.skins.how, "kept"); assertEqual(s.vendors.how, "kept"); assertEqual(s.drops.how, "built")
    for _, name in ipairs({ "drops", "skins", "vendors" }) do
      assertEqual(s[name].origin, "full", name); assertTrue(s[name].current, name)
    end
    assertEqual(s.skins.rows, 4); assertEqual(s.vendors.rows, 3, "a kept index keeps its rows")
    assertEqual(s.quests.how, "built")
  end)
end)

test("foreverdb step: a kept index answers origin full, as a rebuilt one does", function()
  local before, mid, stepped
  overEqualFull(nil, function()
    stepped = answers()
    assertEqual(select(2, fdbLib.SkinsInto(I.gnoll)), "full")
    local rows, origin = fdbLib.SkinsInto(I.wanderer)
    assertNil(next(rows)); assertEqual(origin, "base", "no skin rows, no Full row among them")
  end, {
    before = function()
      before = select(2, fdbLib.SkinsInto(I.gnoll))
      local rows, origin = fdbLib.SkinsInto(I.wanderer)
      assertNil(next(rows)); assertEqual(origin, "base")
    end,
    between = function()
      for _ = 1, 1000 do
        if fdbLib.IndexStatus().skins.pending then break end
        fdbLib.PrepareIndexesStep(0)
      end
      assertTrue(fdbLib.IndexStatus().skins.pending, "mid-compare")
      mid = select(2, fdbLib.SkinsInto(I.gnoll))
    end,
  })
  assertEqual(before, "base"); assertEqual(mid, "base")
  local base = FDB.fixture()
  with({ data = base, full = "present", fullData = equalFull(base), loaded = true }, function()
    assertTrue(fdbLib.LoadFull())
    assertTrue((fdbLib.PrepareIndexes()))
    assertEqual(fdbLib.IndexStatus().skins.how, "built")
    assertEqual(stepped, answers(), "every answer is a fresh library's over Full")
  end)
end)

test("foreverdb step: one changed cell rebuilds", function()
  local cases = {
    ["a chance differs"] = function(F) F.skin[I.leather][2] = 2501 end,
    ["an extra pair in a row"] = function(F)
      F.skin[I.pelt][3], F.skin[I.pelt][4] = I.gnoll, 5
    end,
    ["a row only Full has"] = function(F) F.skin[I.ore] = { I.gnoll, 10 } end,
    ["a row only the base has"] = function(F) F.skin[I.pelt] = nil end,
  }
  for name, edit in pairs(cases) do
    overEqualFull(edit, function(s)
      assertEqual(s.skins.how, "built", name); assertEqual(s.vendors.how, "kept", name .. ": vendors")
    end)
  end
  overEqualFull(function(F) F.vend[I.blade][2] = I.mentor end, function(s)
    assertEqual(s.vendors.how, "built"); assertEqual(s.skins.how, "kept")
  end)
end)

test("foreverdb step: the same version with other rows still rebuilds", function()
  overEqualFull(function(F, base)
    F.meta = { build = base.meta.build, hash = base.meta.hash, counts = base.meta.counts }
    F.skin[I.hide][2] = 1
  end, function(s) assertEqual(s.skins.how, "built", "no version text is read") end)
end)

test("foreverdb step: the comparison is stepped", function()
  local calls = 0
  overEqualFull(nil, function(s)
    assertEqual(s.skins.how, "kept"); assertTrue(s.skins.steps > 1, "over several steps: " .. s.skins.steps)
  end, { between = function()
    for _ = 1, 1000 do
      if fdbLib.IndexStatus().skins.pending then calls = calls + 1 elseif calls > 0 then break end
      fdbLib.PrepareIndexesStep(0)
    end
  end })
  assertTrue(calls > 1, calls .. " calls found it pending")
end)

test("foreverdb step: the item to quests index is built once and is not listed", function()
  with({ loaded = true }, function()
    stepAll(0)
    local names = {}
    for name in pairs((fdbLib.IndexStatus())) do names[#names + 1] = name end
    table.sort(names)
    assertEqual(table.concat(names, ","), "drops,itemNames,npcNames,questTitles,quests,skins,vendors")
    local index = fdbLib.__fdbKit.questIndexFor(true)
    assertTrue(index ~= nil, "the steps built the shell's")
    stepAll(0)
    assertTrue(fdbLib.__fdbKit.questIndexFor(true) == index, "and never again")
  end)
end)

-- A reversed pair list longer than one look of the clock, and rates packed one by one (LK-19C's loop):
-- every pair is there once, in order, whatever step it was read in.
test("foreverdb step: a long item list is read whole and ticks inside itself", function()
  local D = FDB.fixture()
  local long = {}
  for i = 1, 200 do long[#long + 1] = 990700000 + i; long[#long + 1] = i * 50 end
  long[7], long[8] = 990700004, 2.5
  D.drop = { [I.blade] = long }
  with({ data = D, loaded = true }, function()
    stepAll(0)
    local s = fdbLib.IndexStatus().drops
    assertEqual(s.rows, 200); assertTrue(s.steps >= 4, "steps inside the one list: " .. s.steps)
    for _, i in ipairs({ 1, 63, 64, 65, 128, 129, 200 }) do
      local rows = fdbLib.DropsOf(990700000 + i)
      assertEqual(#rows, 1, "pair " .. i); assertEqual(rows[1].chance, i * 50 / 10000, "pair " .. i)
    end
    assertEqual(fdbLib.DropsOf(990700004)[1].chance, 0.00025, "a fractional rate stays exact")
  end)
end)

-- -- the packed entries --------------------------------------------------------------------------

local BIG    = 2 ^ 37 - 1   -- the largest item id packed as a number
local HUGE   = 2 ^ 37       -- the first kept as a table
local ODD    = 990150.5     -- a fractional id, kept as a table

test("foreverdb step: a packed entry gives back the item, the rate and its origin exactly", function()
  local D = FDB.fixture()
  D.drop[BIG]  = { I.mentor, 10000 }
  D.drop[HUGE] = { I.mentor, 1 }
  D.drop[ODD]  = { I.mentor, 2.5 }
  D.drop[990151] = { I.mentor, 0, I.artisan, 10001, I.artisan, -3 }
  D.drop[990152] = { I.artisan, 9999 }
  local F = { drop = { [990152] = { I.mentor, 7 } } }
  for _, mode in ipairs({ "sync", "step" }) do
    with({ data = D, full = "present", fullData = F, loaded = true }, function()
      assertTrue(fdbLib.LoadFull())
      if mode == "step" then stepAll(0) else fdbLib.PrepareIndexes() end
      local rows, origin = fdbLib.DropsOf(I.mentor)
      local got = {}
      for _, r in ipairs(rows) do got[#got + 1] = string.format("%.17g", r.id) .. "@" .. tostring(r.chance) end
      assertEqual(table.concat(got, " "), table.concat({
        string.format("%.17g", BIG) .. "@1", "990152@0.0007", string.format("%.17g", ODD) .. "@0.00025",
        string.format("%.17g", HUGE) .. "@0.0001", "990151@nil",
      }, " "), mode .. ": every value exact, ordered by chance")
      assertEqual(origin, "full", mode .. ": the Full row's origin")
      rows, origin = fdbLib.DropsOf(I.artisan)
      assertEqual(#rows, 2, mode .. ": the base's 990152 row is replaced by Full's")
      assertNil(rows[1].chance); assertNil(rows[2].chance, mode .. ": 10001 and -3 are unknown rates")
      assertEqual(origin, "base", mode .. ": base rows only")
    end)
  end
end)

-- -- the item-name index (LibKa0s#156) -------------------------------------------------------------
--
-- ForeverDBCreatures.lua minor 3: `itemNames` joins the stepped builds, SearchItems reads it once a
-- host has stepped, and IndexReady(name) says whether a lookup over an index answers from a full one
-- now, so a host shows "Indexing..." and runs the search again when it is ready.

--- The ids a SearchItems answer names, in order, as one string.
local function itemIds(query)
  local out = {}
  for _, r in ipairs(fdbLib.SearchItems(query)) do out[#out + 1] = r.id end
  return table.concat(out, ",")
end

local ITEM_QUERIES = { "fixture", "blade", "invented", "ore", "relic", "zz" }

local function itemAnswers()
  local out = {}
  for _, q in ipairs(ITEM_QUERIES) do out[#out + 1] = q .. " " .. itemIds(q) end
  return table.concat(out, "\n")
end

test("foreverdb step: itemNames is a stepped index, and IndexReady is a member", function()
  -- red under minor 2: no itemNames entry in IndexStatus, no IndexReady
  assertEqual(type(fdbLib.IndexReady), "function")
  with({ loaded = true }, function()
    local s = fdbLib.IndexStatus()
    assertTrue(s.itemNames ~= nil, "IndexStatus names itemNames")
    assertFalse(s.itemNames.built)
    stepAll(0)
    s = fdbLib.IndexStatus()
    assertTrue(s.itemNames.built); assertTrue(s.itemNames.current)
    assertEqual(s.itemNames.rows, 14, "every fixture item with a name")
    assertTrue(s.itemNames.steps > 1, "built over several steps")
  end)
end)

test("foreverdb step: once a host steps, SearchItems waits for the stepped index; the id row answers", function()
  local sync
  with({ loaded = true }, function() sync = itemAnswers() end)
  with({ loaded = true }, function()
    assertEqual(select(2, fdbLib.PrepareIndexesStep(0)), "pending")
    local ready, reason = fdbLib.IndexReady("itemNames")
    assertFalse(ready); assertEqual(reason, "pending")
    assertEqual(select("#", fdbLib.IndexReady("itemNames")), 2, "exactly two values")
    assertEqual(itemIds("fixture"), "", "no lookup builds the index once a host steps")
    assertEqual(itemIds(tostring(I.blade)), tostring(I.blade), "the digits query's id row still answers")
    assertFalse(fdbLib.IndexStatus().itemNames.built, "SearchItems built nothing")
    stepAll(0)
    ready, reason = fdbLib.IndexReady("itemNames")
    assertTrue(ready); assertNil(reason)
    assertEqual(itemAnswers(), sync, "the stepped answers are exactly the synchronous ones")
  end)
end)

test("foreverdb step: a host that never steps keeps SearchItems' build on first use, in combat too", function()
  with({ loaded = true }, function()
    local ready, reason = fdbLib.IndexReady("itemNames")
    assertFalse(ready); assertEqual(reason, "unbuilt")
    inCombat(function()
      assertEqual(itemIds("invented"), table.concat({ I.ore, I.fang, I.pelt, I.tonic, I.pattern }, ","),
        "built on first use, as before minor 3")
    end)
    assertTrue((fdbLib.IndexReady("itemNames")), "the shell's build answers")
    assertFalse(select(2, fdbLib.IndexStatus()).stepping)
  end)
end)

test("foreverdb step: PrepareIndexes builds itemNames, which SearchItems then reads, and the reverse", function()
  with({ loaded = true }, function(fake)
    assertTrue((fdbLib.PrepareIndexes()))
    assertTrue((fdbLib.IndexReady("itemNames")))
    local rows = fdbLib.IndexStatus().itemNames.rows
    assertEqual(rows, 14)
    -- drop the item table's rows behind the index's back: an answer from the built index still
    -- finds the ids (and passes over the gone rows), one from a fresh build would find none
    local saved = fake.data.item[I.ore]
    fake.data.item[I.ore] = { "Renamed Thing", 1 }
    assertEqual(itemIds("invented ore"), tostring(I.ore), "SearchItems read PrepareIndexes' index")
    fake.data.item[I.ore] = saved
  end)
  with({ loaded = true }, function()
    assertEqual(itemIds("ore"), tostring(I.ore))
    assertTrue((fdbLib.PrepareIndexes()))
    assertEqual(fdbLib.IndexStatus().itemNames.rows, 14, "PrepareIndexes took over SearchItems' index")
  end)
end)

test("foreverdb step: once a host steps, a swapped item table answers from the last index until rebuilt", function()
  with({ loaded = true }, function(fake)
    stepAll(0)
    local swapped = {}
    for k, v in pairs(fake.data.item) do swapped[k] = v end
    swapped[990199] = { "Fixture Newcomer", 1 }
    fake.data.item = swapped
    assertTrue((fdbLib.IndexReady("itemNames")), "the last index answers")
    assertFalse(fdbLib.IndexStatus().itemNames.current)
    assertEqual(itemIds("newcomer"), "", "not seen until the steps rebuild it")
    stepAll(0)
    assertEqual(itemIds("newcomer"), "990199")
  end)
end)

test("foreverdb step: IndexReady never loads, and names its reasons", function()
  with({}, function(fake)
    local ready, reason = fdbLib.IndexReady("itemNames")
    assertFalse(ready); assertEqual(reason, "unloaded"); assertEqual(fake.loads, 0)
  end)
  with({ preset = "present", client = "retail" }, function(fake)
    assertEqual(select(2, fdbLib.IndexReady("itemNames")), "client"); assertEqual(fake.loads, 0)
  end)
  with({ loaded = true }, function()
    assertEqual(select(2, fdbLib.IndexReady("nope")), "unknown")
    assertEqual(select(2, fdbLib.IndexReady(nil)), "unknown")
    for _, name in ipairs({ "drops", "skins", "vendors", "quests", "npcNames", "questTitles" }) do
      assertEqual(select(2, fdbLib.IndexReady(name)), "unbuilt", name)
    end
    stepAll(0)
    for _, name in ipairs({ "drops", "skins", "vendors", "quests", "npcNames", "questTitles", "itemNames" }) do
      assertTrue((fdbLib.IndexReady(name)), name)
    end
  end)
  with({ loaded = true }, function(fake)
    fake.data.item = nil
    assertTrue((fdbLib.IndexReady("itemNames")), "no table to index: nothing to wait for")
  end)
end)
