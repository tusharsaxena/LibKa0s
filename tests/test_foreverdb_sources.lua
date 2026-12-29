-- tests/test_foreverdb_sources.lua -- LibKa0s-ForeverDB-1.0's ForeverDBSources.lua (minor 2: LK-144A,
-- LibKa0s#144; LK-177, LibKa0s#177): ChanceText, IsTestSource, DescribeSources, MergeNamedObjects and Readable, the source
-- rules Ka0s Search Master and Ka0s TradeCraft share.
--
-- Every case that reads the database installs the kit's fake (tests/_kit/mock_foreverdb.lua) with the
-- client it means and resets the library's session state before and after. Every row is INVENTED
-- (ForeverDB is GPL-3.0 and this repo is MIT).
--
-- red under: a payload without ForeverDBSources.lua.

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local I   = FDB.IDS

local function with(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local fake = FDB.install(mocks, opts)
  fdbLib.__reset()
  local ok, err = pcall(fn, fake)
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

--- `kind:id` of every row, in order.
local function order(rows)
  local out = {}
  for _, r in ipairs(rows) do out[#out + 1] = r.kind .. ":" .. tostring(r.id) end
  return table.concat(out, " ")
end

--- Any value as text, a table's keys sorted, so two tables compare by what they hold.
local function text(v)
  if type(v) ~= "table" then return tostring(v) end
  local keys, out = {}, {}
  for k in pairs(v) do keys[#keys + 1] = k end
  table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
  for i, k in ipairs(keys) do out[i] = tostring(k) .. "=" .. text(v[k]) end
  return "{" .. table.concat(out, ",") .. "}"
end

local function assertDropped(dropped, unnamed, testRows, label)
  assertEqual(text(dropped), ("{test=%d,unnamed=%d}"):format(testRows, unnamed), label)
end

-- -- ChanceText and IsTestSource ------------------------------------------------------------------

test("foreverdb sources: ChanceText writes one decimal from 1% and two below it", function()
  for _, c in ipairs({
    { 1, "100%" }, { 0.333333, "33.3%" }, { 0.25, "25%" }, { 0.126, "12.6%" }, { 0.05, "5%" },
    { 0.1, "10%" }, { 0.9999, "100%" }, { 0.01, "1%" }, { 0.00999, "1%" }, { 0.005, "0.5%" },
    { 0.0025, "0.25%" }, { 0.0002, "0.02%" }, { 0.0001, "0.01%" }, { 0.00004, "<0.01%" },
  }) do
    assertEqual(fdbLib.ChanceText(c[1]), c[2], tostring(c[1]))
  end
  assertEqual(select("#", fdbLib.ChanceText(0.25)), 1, "one value, not gsub's two")
  assertNil(fdbLib.ChanceText(nil))
  for _, bad in ipairs({ 0, -1, 0 / 0, "0.5", {}, true }) do assertNil(fdbLib.ChanceText(bad), tostring(bad)) end
end)

test("foreverdb sources: IsTestSource knows the whole word and the three marks", function()
  for _, name in ipairs({ "Test Dummy", "a TEST b", "test", "Boss (DND)", "UNUSED Crate", "[PH] Chest" }) do
    assertEqual(fdbLib.IsTestSource(name), true, name)
  end
  for _, name in ipairs({ "Contest", "Testament", "Attest", "unused crate", "" }) do
    assertEqual(fdbLib.IsTestSource(name), false, "'" .. name .. "'")
  end
  assertEqual(fdbLib.IsTestSource(nil), false)
  assertEqual(fdbLib.IsTestSource(5), false)
end)

-- -- DescribeSources --------------------------------------------------------------------------------

test("foreverdb sources: rows come most likely first, unknown last, then creature, object, container, then id", function()
  local D = FDB.fixture()
  D.drop[I.pebble]  = { I.kobold, 0, I.stalker, 1000, I.gnoll, 1000 }
  D.odrop[I.pebble] = { I.crate, 1000, I.boxA, 0 }
  D.idrop[I.pebble] = { I.coffer, 1000, I.letter, 5000, I.pelt, 0 }
  with({ data = D }, function()
    local rows, dropped = fdbLib.DescribeSources(I.pebble)
    assertEqual(order(rows), order({
      { kind = "item", id = I.letter }, { kind = "npc", id = I.gnoll }, { kind = "npc", id = I.stalker },
      { kind = "object", id = I.crate }, { kind = "item", id = I.coffer }, { kind = "npc", id = I.kobold },
      { kind = "object", id = I.boxA }, { kind = "item", id = I.pelt },
    }))
    assertDropped(dropped, 0, 0)
    assertEqual(order(fdbLib.DescribeSources(fdbLib.ItemSources(I.pebble))), order(rows), "an answer in its place")
  end)
end)

test("foreverdb sources: a creature carries level and rank; an unnamed one stays with named false and no name", function()
  local D = FDB.fixture()
  D.npc[I.kobold], D.item[I.coffer] = nil, nil
  with({ data = D }, function()
    local rows = fdbLib.DescribeSources(I.blade)
    assertEqual(order(rows), ("object:%d npc:%d item:%d npc:%d"):format(I.crate, I.gnoll, I.coffer, I.kobold))
    assertEqual(text(rows[1]), text({ kind = "object", id = I.crate, name = "Fixture Crate", named = true,
      chance = 1, seen = 3, looted = 3 }))
    assertEqual(text(rows[2]), text({ kind = "npc", id = I.gnoll, name = "Fixture Gnoll", named = true,
      chance = 0.25, minLevel = 10, maxLevel = 12, rank = 1, seen = 1, looted = 4 }))
    assertEqual(text(rows[3]), text({ kind = "item", id = I.coffer, named = false, chance = 0.05, seen = 1, looted = 20 }))
    assertEqual(text(rows[4]), text({ kind = "npc", id = I.kobold, named = false }))
  end)
end)

test("foreverdb sources: a nameless object is dropped and counted", function()
  with({}, function()
    local rows, dropped = fdbLib.DescribeSources({ objects = { { id = I.husk, chance = 0.9 }, { id = I.crate } } })
    assertEqual(order(rows), "object:" .. I.crate)
    assertDropped(dropped, 1, 0)
    rows, dropped = fdbLib.DescribeSources(I.relic)
    assertEqual(order(rows), ("object:%d object:%d"):format(I.boxB, I.boxA), "not merged unless asked")
    assertDropped(dropped, 2, 0, "the husk, and the scrap whose row is no table")
  end)
end)

test("foreverdb sources: dropTest leaves out test creatures and objects, never a container", function()
  local D = FDB.fixture()
  D.npc[I.gnoll][1], D.obj[I.crate][1], D.item[I.coffer][1] = "Test Gnoll", "UNUSED Crate", "Test Coffer"
  with({ data = D }, function()
    local rows, dropped = fdbLib.DescribeSources(I.blade, { dropTest = true })
    assertEqual(order(rows), ("item:%d npc:%d"):format(I.coffer, I.kobold))
    assertDropped(dropped, 0, 2)
    rows, dropped = fdbLib.DescribeSources(I.blade)
    assertEqual(#rows, 4)
    assertDropped(dropped, 0, 0, "without dropTest nothing is counted")
  end)
end)

test("foreverdb sources: a canned reader is asked and the library is not", function()
  with({}, function(fake)
    local saved, asked = {}, {}
    for _, name in ipairs({ "NPC", "Item", "Object", "ItemSources", "Available" }) do
      saved[name] = fdbLib[name]
      fdbLib[name] = function() error("the library's " .. name .. " was read") end
    end
    local reader = {
      ItemSources = function(id)
        asked[#asked + 1] = id
        return { creatures = { { id = 7, chance = 0.5 } }, objects = { { id = 8 } }, items = { { id = 9, chance = 0.1 } } }
      end,
      NPC = function(id) return { name = "Canned " .. id, minLevel = 3, maxLevel = 4, rank = 2 } end,
      Object = function() return { name = "Canned Crate" } end,
      -- no Item: a container then has no name, and nothing raises
    }
    local ok, err = pcall(function()
      local rows, dropped = fdbLib.DescribeSources(41, { reader = reader, mergeObjects = true, dropTest = true })
      assertEqual(order(rows), "npc:7 item:9 object:8")
      assertEqual(rows[1].name, "Canned 7"); assertEqual(rows[1].rank, 2)
      assertEqual(rows[2].named, false); assertEqual(rows[3].name, "Canned Crate")
      assertDropped(dropped, 0, 0)
      assertEqual(table.concat(asked, ","), "41")
      assertEqual(#fdbLib.DescribeSources(41, { reader = {} }), 0, "a reader with no ItemSources")
    end)
    for name, fn in pairs(saved) do fdbLib[name] = fn end
    if not ok then error(err, 0) end
    assertEqual(fake.loads, 0)
  end)
end)

test("foreverdb sources: nil, a bad id and an unreadable ForeverDB answer {}, { unnamed = 0, test = 0 }", function()
  local function none(v, label)
    local rows, dropped = fdbLib.DescribeSources(v)
    assertEqual(text(rows), "{}", label)
    assertDropped(dropped, 0, 0, label)
  end
  with({}, function()
    none(nil, "nil")
    for _, bad in ipairs({ "990101", -1, 0, 0 / 0, true, {}, { creatures = "x", objects = { 5, { id = "y" } } } }) do
      none(bad, text(bad))
    end
    none(I.pebble, "an item with no source")
  end)
  for _, opts in ipairs({ { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" }, { client = "retail" } }) do
    with(opts, function() none(I.blade, tostring(opts.preset or opts.client)) end)
  end
end)

test("foreverdb sources: every row is new, never ItemSources' own", function()
  with({}, function()
    local src = fdbLib.ItemSources(I.blade)
    local before = text(src)
    for _, r in ipairs(fdbLib.DescribeSources(src, { mergeObjects = true })) do r.chance, r.id = 9, 9 end
    assertEqual(text(src), before)
  end)
end)

-- -- MergeNamedObjects ------------------------------------------------------------------------------

test("foreverdb sources: same-named objects become one row", function()
  with({}, function()
    local rows, dropped = fdbLib.DescribeSources(I.relic, { mergeObjects = true })
    assertEqual(#rows, 1)
    assertEqual(text(rows[1]), text({ kind = "object", id = I.boxB, ids = { I.boxB, I.boxA }, chance = 0.6,
      name = "Fixture Strongbox", named = true }))
    assertDropped(dropped, 2, 0)
    for _, r in ipairs(fdbLib.DescribeSources(I.blade, { mergeObjects = true })) do
      assertNil(r.ids, "a source no other shares a name with has no ids")
    end
  end)
end)

--- The one row same-named crates make, each given as { chance, seen, looted }, as `chance seen/looted`
--- in ChanceText's own words.
local function pooled(...)
  local rows = {}
  for i, p in ipairs({ ... }) do
    rows[i] = { kind = "object", id = i, name = "Crate", chance = p[1], seen = p[2], looted = p[3] }
  end
  rows = fdbLib.MergeNamedObjects(rows)
  assertEqual(#rows, 1); assertEqual(#rows[1].ids, select("#", ...), "every id")
  local r = rows[1]
  return ("%s %s/%s"):format(tostring(fdbLib.ChanceText(r.chance)), tostring(r.seen), tostring(r.looted)), r
end

-- red under: minor 1, where the highest chance stood with its own sample.
test("foreverdb sources: same-named objects pool their samples", function()
  assertEqual(pooled({ 0.9, 9, 10 }, { 0.1, 19, 190 }), "14% 28/200", "a thin sample does not speak for a full one")
  assertEqual(pooled({ 0.1, 19, 190 }, { 0.9, 9, 10 }), "14% 28/200", "in either order")
  assertEqual(pooled({ 0.5, 1, 2 }, { 0.25, 1, 4 }, { 0.75, 3, 4 }), "50% 5/10", "three parts")
  assertEqual(pooled({ 0.7, 2, 10 }, { 0.3, 9, 30 }), "40% 11/40", "the chances are weighted, not seen over looted")
end)

test("foreverdb sources: a part without a sample counts only when no part has one", function()
  assertEqual(pooled({ 0.2, 2, 10 }, { 0.9 }), "20% 2/10", "a bare chance gives way to a sample")
  assertEqual(pooled({ 0.9 }, { 0.2, 2, 10 }), "20% 2/10")
  assertEqual(pooled({ 0.2, 2, 10 }, { 0.6, 6, 10 }, { nil, 5, 5 }), "40% 8/20", "a sample with no chance is left out")
  assertEqual(pooled({ 0.2, 2, 10 }, { 0, 5, 5 }), "20% 2/10", "0 is an unknown rate, as ChanceText reads it")
  assertEqual(pooled({ 0.2 }, { 0.9 }, { 0.5 }), "90% nil/nil", "no sample at all: the highest chance")
  assertEqual(pooled({ nil }, { 0.5 }), "50% nil/nil")
  assertEqual(pooled({ nil }, { nil }), "nil nil/nil", "every rate unknown")
  assertEqual(pooled({ 0.2, 2, 0 }, { 0.9, "x", 10 }), "90% x/10", "neither reads as a sample: the highest chance as it is")
end)

test("foreverdb sources: a pooled chance stays inside its parts' range", function()
  local _, r = pooled({ 1, 3, 3 }, { 1, 7, 7 }, { 1, 11, 11 })
  assertEqual(r.chance, 1); assertEqual(r.seen, 21); assertEqual(r.looted, 21)
  _, r = pooled({ 0.1, 1, 7 }, { 0.1, 1, 13 }, { 0.1, 1, 3 })
  assertEqual(r.chance, 0.1, "equal chances stay exact, so the order does not move")
end)

test("foreverdb sources: a pooled row takes the place its new chance gives it, and merges again", function()
  local rows = fdbLib.MergeNamedObjects({
    { kind = "object", id = 1, name = "Crate", chance = 0.9, seen = 9, looted = 10 },
    { kind = "npc", id = 5, name = "Gnoll", chance = 0.5 },
    { kind = "object", id = 2, name = "Crate", chance = 0.1, seen = 9, looted = 90 },
  })
  assertEqual(order(rows), "npc:5 object:1")
  rows[#rows + 1] = { kind = "object", id = 3, name = "Crate", chance = 0.6, seen = 60, looted = 100 }
  local r = fdbLib.MergeNamedObjects(rows)[2]
  assertEqual(table.concat(r.ids, ","), "1,2,3")
  assertEqual(fdbLib.ChanceText(r.chance), "39%"); assertEqual(r.seen, 78); assertEqual(r.looted, 200)
end)

test("foreverdb sources: MergeNamedObjects merges objects alone, joins ids and sorts again", function()
  local rows = fdbLib.MergeNamedObjects({
    { kind = "npc", id = 5, name = "Crate", chance = 0.5 }, { kind = "npc", id = 6, name = "Crate", chance = 0.4 },
    { kind = "object", id = 1, name = "Crate", ids = { 1, 11 }, chance = 0.1 },
    { kind = "object", id = 8 }, { kind = "object", id = 7 }, { kind = "item", id = 9, name = "Crate" },
    { kind = "object", id = 2, name = "Crate", ids = { 2, 12 }, chance = 0.8 },
  })
  assertEqual(order(rows), "object:1 npc:5 npc:6 object:7 object:8 item:9")
  assertEqual(table.concat(rows[1].ids, ","), "1,11,2,12")
  assertEqual(#fdbLib.MergeNamedObjects(nil), 0)
end)

test("foreverdb sources: MergeNamedObjects changes none of its input", function()
  local input = {
    { kind = "object", id = 1, name = "Crate", ids = { 1, 11 }, chance = 0.1 },
    { kind = "object", id = 2, name = "Crate", chance = 0.8, seen = 4, looted = 5 },
    { kind = "npc", id = 3, name = "Gnoll", chance = 0.9 },
  }
  local before = text(input)
  local rows = fdbLib.MergeNamedObjects(input)
  for _, r in ipairs(rows) do
    for _, s in ipairs(input) do assertTrue(r ~= s, "a new row"); assertTrue(r.ids == nil or r.ids ~= s.ids, "new ids") end
    r.name = "changed"
  end
  assertEqual(text(input), before)
end)

-- -- Readable ---------------------------------------------------------------------------------------

test("foreverdb sources: Readable says whether ForeverDB is loaded and readable, and never loads it", function()
  with({}, function(fake)
    assertEqual(fdbLib.Readable(), false, "not loaded yet")
    assertEqual(fake.loads, 0)
    fake.loadNow()
    assertEqual(fdbLib.Readable(), true, "another addon loaded it")
    assertEqual(fake.loads, 0)
  end)
  with({}, function()
    fdbLib.NPC(I.gnoll)
    assertEqual(fdbLib.Readable(), true, "a lookup loaded it")
  end)
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "reshaped", loaded = true }, { client = "retail", loaded = true },
  }) do
    with(opts, function(fake)
      assertEqual(fdbLib.Readable(), false, tostring(opts.preset or opts.client))
      assertEqual(fake.loads, 0)
    end)
  end
end)
