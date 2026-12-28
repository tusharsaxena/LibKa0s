-- tests/test_foreverdb_store.lua -- LibKa0s-ForeverDB-1.0's saved indexes (ForeverDBStore.lua minor 1,
-- LK-19D of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH/, SearchMaster#19): the creature indexes
-- kept in a table the host saves, read back by the next session, and thrown away when they are not
-- the loaded database's.
--
-- A session here is `with`: the kit's fake installed, no clock (a budget is a count of entries), the
-- library's state reset before and after. A reload is a second `with` handed `reload(store)`, a deep copy, as
-- the client's SavedVariables file makes. Every row is INVENTED (ForeverDB is GPL-3.0, this repo MIT).
--
-- red under: ForeverDB minor 11, which has no UseIndexStore

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local I   = FDB.IDS

local NAMES = { "itemNames", "drops", "skins", "vendors", "quests", "npcNames", "questTitles" }
local CREATURES = { I.gnoll, I.kobold, I.vendor, I.trainer, I.wanderer, I.stalker, I.mentor, I.artisan }

local function with(opts, fn)
  opts = opts or {}
  opts.client = "forever"
  if opts.loaded == nil then opts.loaded = true end
  local fake = FDB.install(mocks, opts)
  local clock = mocks.debugprofilestop
  mocks.debugprofilestop = nil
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

local function stepAll(budget)
  for calls = 1, 10000 do
    local done, reason = fdbLib.PrepareIndexesStep(budget or 0)
    if done then return calls end
    assertEqual(reason, "pending")
  end
  error("the stepped build never finished")
end

local function reload(v)
  if type(v) ~= "table" then return v end
  local out = {}
  for k, x in pairs(v) do out[k] = reload(x) end
  return out
end

--- A value as text, its keys in order: two tables are the same when their texts are.
local function dump(v)
  if type(v) ~= "table" then return type(v) .. ":" .. tostring(v) end
  local out = {}
  for k, x in pairs(v) do out[#out + 1] = tostring(k) .. "=" .. dump(x) end
  table.sort(out)
  return "{" .. table.concat(out, ";") .. "}"
end

--- Every index-backed answer as one string.
local function answers()
  local out = {}
  for _, npc in ipairs(CREATURES) do
    for _, name in ipairs({ "DropsOf", "SkinsInto", "VendorItems" }) do
      local rows, origin = fdbLib[name](npc)
      out[#out + 1] = name .. npc .. tostring(origin) .. dump(rows)
    end
    out[#out + 1] = "QuestsOf" .. npc .. dump(fdbLib.QuestsOf(npc))
  end
  for _, q in ipairs({ "fixture", "stalker", "fangs", "errand", "blade" }) do
    out[#out + 1] = q .. dump(fdbLib.SearchNPCs(q)) .. dump(fdbLib.SearchQuests(q)) .. dump(fdbLib.SearchItems(q))
  end
  for _, item in ipairs({ I.blade, I.ore, I.fang, I.tonic, I.leather }) do
    out[#out + 1] = item .. dump(fdbLib.QuestsForItem(item)) .. dump(fdbLib.QuestsSourcingItem(item))
  end
  return table.concat(out, "\n")
end

local function hows()
  local s, out = fdbLib.IndexStatus(), {}
  for _, name in ipairs(NAMES) do out[#out + 1] = name .. " " .. tostring(s[name].how) end
  return table.concat(out, ",")
end

local ALL_SAVED = "itemNames saved,drops saved,skins saved,vendors saved,quests saved,npcNames saved,questTitles saved"
local ALL_BUILT = ALL_SAVED:gsub("saved", "built")

--- A store one session filled, and what that session answered.
local function saved(opts)
  local store, text = {}, nil
  with(opts, function()
    fdbLib.UseIndexStore(store)
    stepAll(opts and opts.budget)
    text = answers()
  end)
  return reload(store), text
end

--- Run `fn` with every `pairs` the library makes over a table of `data` counted: `fn`, then the count.
local function countingWalks(data, fn)
  local own, walks = {}, 0
  for _, name in ipairs({ "drop", "skin", "vend", "qg", "qe", "qx", "npc", "quest", "item" }) do own[data[name]] = true end
  local real = rawget(mocks, "pairs")
  mocks.pairs = function(t) if own[t] then walks = walks + 1 end return pairs(t) end
  local ok, err = pcall(fn)
  mocks.pairs = real
  if not ok then error(err, 0) end
  return walks
end

test("foreverdb store: UseIndexStore is a member that answers nothing, loads nothing and takes anything", function()
  with({ loaded = false }, function(fake)
    assertEqual(select("#", fdbLib.UseIndexStore({})), 0)
    for _, v in ipairs({ 5, "x", true }) do fdbLib.UseIndexStore(v) end
    fdbLib.UseIndexStore(nil)
    assertEqual(fake.loads, 0)
  end)
end)

test("foreverdb store: a second session answers from the saved copy and builds nothing", function()
  local store, first = saved()
  assertEqual(store.format, 1); assertEqual(store.key.builder, "12.5.1"); assertEqual(store.key.version, FDB.VERSION)
  local data, second = FDB.fixture(), nil
  assertTrue(countingWalks(data, function() with({ data = data }, function() stepAll() end) end) > 0, "the counter counts")
  local walks = countingWalks(data, function()
    with({ data = data }, function()
      fdbLib.UseIndexStore(store)
      stepAll()
      assertEqual(hows(), ALL_SAVED)
      for _, name in ipairs(NAMES) do assertEqual(fdbLib.IndexStatus()[name].origin, "base", name) end
      second = answers()
      assertEqual(answers(), second, "a line split on its first use answers again")
    end)
  end)
  assertEqual(walks, 0, "no table of ForeverDB is walked")
  assertEqual(second, first)
end)

test("foreverdb store: PrepareIndexes and a lookup's own build read the copy too", function()
  local store, first = saved()
  with({}, function()
    fdbLib.UseIndexStore(store)
    assertTrue((fdbLib.PrepareIndexes()))
    assertEqual(hows(), ALL_SAVED); assertEqual(answers(), first)
  end)
  with({}, function()
    fdbLib.UseIndexStore(store)
    assertEqual(#fdbLib.DropsOf(I.gnoll), 3)
    assertEqual(fdbLib.IndexStatus().drops.how, "saved"); assertNil(fdbLib.IndexStatus().skins.how)
  end)
end)

test("foreverdb store: a saved index never answers before its key is checked", function()
  local store = saved()
  with({ loaded = false }, function(fake)
    fdbLib.UseIndexStore(store)
    assertFalse((fdbLib.PrepareIndexesStep(0)))
    local ready, reason = fdbLib.IndexReady("drops")
    assertFalse(ready); assertEqual(reason, "unloaded")
    assertFalse(fdbLib.IndexStatus().drops.built)
    assertEqual(fake.loads, 0)
  end)
  with({ preset = "missing", loaded = false }, function(fake)
    fdbLib.UseIndexStore(store)
    local rows, origin = fdbLib.DropsOf(I.gnoll)
    assertNil(next(rows)); assertNil(origin); assertEqual(fake.loads, 0)
  end)
end)

test("foreverdb store: another version, hash, builder or format discards the whole copy", function()
  local store = saved()
  local edits = {
    version = function(s) s.key.version = "0.0.0" end,
    hash = function(s) s.key.hash = "00" end,
    builder = function(s) s.key.builder = "11.4.0" end,
    format = function(s) s.format = 2 end,
  }
  for what, edit in pairs(edits) do
    local old = reload(store)
    edit(old)
    old.parts.drops[1] = "1:1"   -- a row that would show, were the copy used
    old.stray = true
    with({}, function()
      fdbLib.UseIndexStore(old)
      stepAll()
      assertEqual(hows(), ALL_BUILT, what)
      assertEqual(old.key.version, FDB.VERSION, what); assertEqual(old.key.builder, "12.5.1", what)
      assertEqual(old.format, 1, what); assertNil(old.stray, what)
      assertEqual(old.key.hash, store.key.hash, what)
    end)
    with({}, function()
      fdbLib.UseIndexStore(reload(old)); stepAll()
      assertEqual(hows(), ALL_SAVED, what .. ": the next session reads the new copy")
    end)
  end
end)

test("foreverdb store: no hash means no copy", function()
  local store = saved()
  local before = dump(store)
  local data = FDB.fixture()
  data.meta.hash = nil
  with({ data = data }, function()
    fdbLib.UseIndexStore(store)
    stepAll()
    assertEqual(hows(), ALL_BUILT); assertEqual(dump(store), before, "neither read nor written")
    local empty = {}
    fdbLib.__reset(); fdbLib.UseIndexStore(empty); stepAll()
    assertNil(next(empty))
  end)
end)

test("foreverdb store: one bad part is dropped and the others are used", function()
  local store, first = saved()
  local edits = {
    missing = function(p) p.drops = nil end,
    ["a number"] = function(p) p.drops = 7 end,
    ["a chunk that is a table"] = function(p) p.drops[1] = {} end,
    ["a chunk cut short"] = function(p) p.drops[1] = p.drops[1]:sub(1, -2) end,
    ["a letter in a chunk"] = function(p) p.drops[1] = "x" .. p.drops[1]:sub(2) end,
    ["another count of records"] = function(p) p.drops.keys = p.drops.keys + 1 end,
    ["rows that are no number"] = function(p) p.drops.rows = "many" end,
    ["a record with no colon"] = function(p) p.drops[1] = p.drops[1]:gsub(":", ",", 1) end,
  }
  for what, edit in pairs(edits) do
    local bad = reload(store)
    edit(bad.parts)
    with({}, function()
      fdbLib.UseIndexStore(bad)
      stepAll()
      assertEqual(hows(), (ALL_SAVED:gsub("drops saved", "drops built")), what)
      assertEqual(answers(), first, what)
      assertEqual(#bad.parts.drops[1], store.parts.drops.bytes, what .. ": saved again")
    end)
  end
  local others = {
    skins = function(p) p.skins = {} end,
    vendors = function(p) p.vendors[1] = nil end,
    quests = function(p) p.quests.ends = nil end,
    npcNames = function(p) p.npcNames[1] = p.npcNames[1]:gsub("^%d", "x") end,
    questTitles = function(p) p.questTitles.bytes = 0 end,
    itemNames = function(p)   -- two records in the wrong order: a name index is read by id
      local a, b, rest = p.itemNames[1]:match("^([^\n]+)\n([^\n]+)\n(.*)$")
      p.itemNames[1] = b .. "\n" .. a .. "\n" .. rest
    end,
  }
  for name, edit in pairs(others) do
    local bad = reload(store)
    edit(bad.parts)
    with({}, function()
      fdbLib.UseIndexStore(bad)
      stepAll()
      assertEqual(hows(), (ALL_SAVED:gsub(name .. " saved", name .. " built")), name)
      assertEqual(answers(), first, name)
    end)
  end
end)

test("foreverdb store: the item to quests index is saved with the others", function()
  local store, first = saved()
  assertTrue(store.parts.itemQuests.byItem.keys > 0)
  store.parts.itemQuests.bySource = nil
  with({}, function()
    fdbLib.UseIndexStore(store); stepAll()
    assertEqual(hows(), ALL_SAVED); assertEqual(answers(), first)
    assertEqual(type(store.parts.itemQuests.bySource), "table", "a bad one is built and saved again")
  end)
end)

test("foreverdb store: an empty table, a string key and a store of rubbish raise nothing", function()
  for what, make in pairs({
    empty = function() return {} end,
    ["string key"] = function() return { format = 1, key = "x", parts = "y" } end,
    rubbish = function() return { 1, 2, true, format = {}, key = 4, parts = { drops = "z" }, [2.5] = {} } end,
    ["parts gone"] = function() local s = saved(); s.parts = false; return s end,
    ["every part rubbish"] = function()
      local s = saved()
      for name in pairs(s.parts) do s.parts[name] = { rows = 1, keys = 1, bytes = 1, 5 } end
      return s
    end,
  }) do
    local store = make()
    with({}, function()
      fdbLib.UseIndexStore(store); stepAll()
      assertEqual(hows(), ALL_BUILT, what); assertEqual(type(store.parts.drops), "table", what)
    end)
  end
end)

--- Full holding the base's skins and vendors, and its own drops.
local function equalFull(base)
  local F = FDB.fullFixture()
  F.skin, F.vend = reload(base.skin), reload(base.vend)
  return F
end

test("foreverdb store: Full's drops are never saved", function()
  local store, base = saved(), nil
  local text = dump(store.parts.drops)
  local fresh = {}
  with({ full = "present" }, function()
    fdbLib.UseIndexStore(fresh)
    stepAll()
    assertTrue(fdbLib.LoadFull())
    stepAll()
    assertEqual(fdbLib.IndexStatus().drops.origin, "full")
    assertEqual(fresh.parts.drops.rows, store.parts.drops.rows)
  end)
  with({}, function()
    fdbLib.UseIndexStore(reload(fresh)); stepAll()
    assertEqual(fdbLib.IndexStatus().drops.how, "saved")
    base = dump(fdbLib.DropsOf(I.gnoll))
  end)
  with({}, function() stepAll(); assertEqual(dump(fdbLib.DropsOf(I.gnoll)), base, "still the base's rows") end)
  assertEqual(dump(store.parts.drops), text)
  local late = {}
  with({ full = "present", fullLoaded = true }, function()
    fdbLib.UseIndexStore(late)
    stepAll()
    assertNil(late.parts.drops, "Full before the first build: none to save")
    assertNil(late.parts.skins); assertNil(late.parts.vendors)
    assertEqual(type(late.parts.npcNames), "table", "the base's own indexes are")
  end)
end)

test("foreverdb store: Full arriving over a saved copy keeps skins and vendors", function()
  local store = saved()
  local base = FDB.fixture()
  local expected
  with({ data = base, full = "present", fullData = equalFull(base) }, function()
    fdbLib.LoadFull(); fdbLib.PrepareIndexes(); expected = answers()
  end)
  for _, fullLoaded in ipairs({ false, true }) do
    with({ data = base, full = "present", fullData = equalFull(base), fullLoaded = fullLoaded }, function()
      fdbLib.UseIndexStore(store)
      if not fullLoaded then stepAll(); assertTrue(fdbLib.LoadFull()) end
      stepAll()
      local s = fdbLib.IndexStatus()
      assertEqual(s.skins.how, "kept"); assertEqual(s.vendors.how, "kept"); assertEqual(s.drops.how, "built")
      assertEqual(s.skins.origin, "full"); assertEqual(answers(), expected)
    end)
  end
end)

test("foreverdb store: nothing the shell writes on an index reaches the store", function()
  local function clean(store)
    local text = dump(store)
    assertNil(text:find("lastQuery", 1, true)); assertNil(text:find("src=", 1, true))
  end
  local store = saved()
  clean(store)
  local before = dump(store)
  with({}, function()
    fdbLib.UseIndexStore(store)
    stepAll()
    fdbLib.SearchItems("fix"); fdbLib.SearchItems("fixture"); answers()
    stepAll()
    assertEqual(dump(store), before, "a session that only reads writes nothing")
  end)
  local fresh = {}
  with({}, function()
    fdbLib.UseIndexStore(fresh)
    fdbLib.SearchItems("fixture")   -- the shell's own index, built before the first step
    stepAll()
    clean(fresh)
    assertEqual(fresh.parts.itemNames.keys, store.parts.itemNames.keys)
  end)
end)

test("foreverdb store: saving is stepped and stops in combat", function()
  local bare
  with({}, function() bare = stepAll() end)
  with({}, function()
    local store = {}
    fdbLib.UseIndexStore(store)
    for _ = 1, 10000 do
      assertFalse((fdbLib.PrepareIndexesStep(0)))
      if fdbLib.IndexStatus().questTitles.current and not select(2, fdbLib.IndexStatus()).pending then break end
    end
    local done, reason = fdbLib.PrepareIndexesStep(0)
    assertFalse(done); assertEqual(reason, "pending", "every index is built and the copy is not")
    for _, name in ipairs(NAMES) do assertTrue((fdbLib.IndexReady(name)), name) end
    assertTrue(#fdbLib.DropsOf(I.gnoll) > 0)
    inCombat(function()
      local d, r = fdbLib.PrepareIndexesStep(0)
      assertFalse(d); assertEqual(r, "combat")
    end)
    for name, part in pairs(store.parts) do assertEqual(type(part.rows), "number", name .. ": whole parts only") end
    stepAll()
    local n = 0
    for _ in pairs(store.parts) do n = n + 1 end
    assertEqual(n, 8, "the seven indexes and the item to quests one")
    assertEqual(stepAll(), 1, "done stays done")
  end)
  with({}, function() fdbLib.UseIndexStore({}); assertTrue(stepAll() > bare, "the saving takes calls") end)
end)

test("foreverdb store: with no store the steps end where they do today", function()
  local calls
  with({}, function() calls = stepAll() end)
  with({}, function()
    fdbLib.UseIndexStore(nil)
    assertEqual(stepAll(), calls)
  end)
  local without, held = nil, fdbLib.__indexStore
  fdbLib.__indexStore = nil   -- a payload without ForeverDBStore.lua
  local ok, err = pcall(with, {}, function() without = stepAll() end)
  fdbLib.__indexStore = held
  if not ok then error(err, 0) end
  assertEqual(without, calls)
end)

test("foreverdb store: UseIndexStore(nil) stops writing, and a store handed over late is still filled", function()
  local old = {}
  with({ full = "present" }, function()
    fdbLib.UseIndexStore(old)
    stepAll()
    local before = dump(old)
    fdbLib.UseIndexStore(nil)
    fdbLib.LoadFull()
    stepAll()
    assertEqual(dump(old), before)
  end)
  with({}, function()
    stepAll()
    local late = {}
    fdbLib.UseIndexStore(late)
    stepAll()
    assertEqual(dump(late), dump(old), "what was built before it is written")
  end)
end)

test("foreverdb store: a copy read from one store is not written to the next in that session", function()
  -- the API page's words (*Saved indexes*): switched off and on again, the store stays empty until the
  -- next session, which builds and fills it; no answer changes
  local store, first = saved()
  with({}, function()
    fdbLib.UseIndexStore(store); stepAll()
    assertEqual(hows(), ALL_SAVED)
    fdbLib.UseIndexStore(nil)
    for k in pairs(store) do store[k] = nil end
    stepAll()
    fdbLib.UseIndexStore(store); stepAll()
    assertNil(next(store.parts or {}), "nothing written back")
    assertEqual(answers(), first)
  end)
  with({}, function()
    fdbLib.UseIndexStore(store); stepAll()
    assertEqual(hows(), ALL_BUILT)
    assertTrue(next(store.parts) ~= nil, "the next session fills it")
    assertEqual(answers(), first)
  end)
end)

test("foreverdb store: an index that cannot be written exactly is not saved", function()
  local data = FDB.fixture()
  data.drop[I.blade] = { I.gnoll, 2.5 }                       -- kept as a table, not a packed number
  data.npc[I.gnoll] = { "Two\nLines", nil, 1, 1, 0 }
  data.skin = { [I.pelt] = { I.stalker + 0.5, 10 } }          -- a creature id that is not whole
  local store
  with({ data = data }, function()
    store = {}
    fdbLib.UseIndexStore(store); stepAll()
    assertEqual(fdbLib.DropsOf(I.gnoll)[1].id ~= nil, true)
  end)
  assertNil(store.parts.drops); assertNil(store.parts.npcNames); assertNil(store.parts.skins)
  assertEqual(type(store.parts.vendors), "table")
end)

test("foreverdb store: a part longer than a chunk is split and read back whole", function()
  local data = FDB.fixture()
  for i = 1, 3000 do data.npc[990800000 + i] = { ("Invented Creature %05d"):format(i), nil, 1, 1, 0 } end
  for i = 1, 6000 do data.drop[990900000 + i] = { I.wanderer, i % 10000 } end
  local store, first = saved({ data = data, budget = 5 })
  assertTrue(#store.parts.npcNames >= 3, #store.parts.npcNames .. " chunks")
  for _, chunk in ipairs(store.parts.npcNames) do assertTrue(#chunk <= 32000) end
  local longest = 0
  for _, chunk in ipairs(store.parts.drops) do longest = math.max(longest, #chunk) end
  assertTrue(longest > 32000, "one creature's line is never cut: " .. longest)
  with({ data = data }, function()
    fdbLib.UseIndexStore(store); stepAll(5)
    assertEqual(hows(), ALL_SAVED)
    assertEqual(#fdbLib.DropsOf(I.wanderer), 6000); assertEqual(answers(), first)
  end)
end)
