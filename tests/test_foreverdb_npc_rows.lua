-- tests/test_foreverdb_npc_rows.lua -- LibKa0s-ForeverDB-1.0's creature lookups that read one row
-- (ForeverDBCreatures.lua minor 1; NPC Search, ItemSearch#10): Services, Rare, Money, ItemPrice,
-- Trains, RecipeTaught (minor 6) and QuestInfo. The index-backed members are in tests/test_foreverdb_creatures.lua.
--
-- The same conventions: the kit's fake (kit revision 77) with the client it means, and the
-- adapter's session state reset before and after. Every row is INVENTED.

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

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

local function ids(rows)
  local out = {}
  for _, r in ipairs(rows) do out[#out + 1] = tostring(r.id) end
  return table.concat(out, ",")
end

local function list(...)
  local out = {}
  for _, n in ipairs({ ... }) do out[#out + 1] = tostring(n) end
  return table.concat(out, ",")
end

local ROW_MEMBERS = { "Services", "Rare", "Money", "Trains" }

--- Every one-row member answers nil for `npcID` (and ItemPrice and QuestInfo for theirs).
local function assertNone(label, npcID, itemID, questID)
  for _, name in ipairs(ROW_MEMBERS) do assertNil(fdbLib[name](npcID), label .. ": " .. name) end
  assertNil(fdbLib.ItemPrice(itemID), label .. ": ItemPrice")
  assertNil(fdbLib.QuestInfo(questID), label .. ": QuestInfo")
end

-- -- degradation --------------------------------------------------------------------------------

test("foreverdb npc rows: missing, loadfails, reshaped and Retail answer nil", function()
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" },
    { preset = "present", client = "retail" },
  }) do
    with(opts, function(fake)
      local label = opts.preset .. "/" .. (opts.client or "forever")
      assertNone(label, I.vendor, I.blade, I.errand)
      assertNone(label, I.mentor, I.pelt, I.hunt)
      if opts.client == "retail" then assertEqual(fake.loads, 0) end
    end)
  end
end)

test("foreverdb npc rows: absent or reshaped tables answer nil", function()
  local D = FDB.fixture()
  D.nsvc, D.rarenpc, D.gold, D.iprice, D.trainer, D.trn, D.quest = nil, nil, nil, nil, nil, nil, nil
  with({ data = D }, function() assertNone("tables absent", I.vendor, I.blade, I.errand) end)
  D = FDB.fixture()
  D.nsvc, D.rarenpc, D.gold, D.iprice, D.trainer, D.trn, D.quest = 1, "x", true, 2, 3, 4, 5
  with({ data = D }, function()
    assertNone("tables reshaped", I.vendor, I.blade, I.errand)
    assertNone("tables reshaped", I.stalker, I.pelt, I.hunt)
  end)
end)

test("foreverdb npc rows: a bad id is no answer, and nothing raises", function()
  with({}, function()
    for _, bad in ipairs({ "990003", -1, 0, {}, true }) do assertNone(tostring(bad), bad, bad, bad) end
    assertNone("nil", nil, nil, nil)
    assertNone("unknown ids", 990999, 990999, 990999)
  end)
end)

test("foreverdb npc rows: answers are fresh tables", function()
  with({}, function(fake)
    local a = fdbLib.Rare(I.stalker)
    a.zones[I.mapA], a.items[1] = 0, 0
    assertEqual(fdbLib.Rare(I.stalker).zones[I.mapA], 3)
    assertEqual(fdbLib.Rare(I.stalker).items[1], I.fang)
    local t = fdbLib.Trains(I.artisan)
    t.spells[1].cost = 1
    assertEqual(fdbLib.Trains(I.artisan).spells[1].cost, 500)
    local q = fdbLib.QuestInfo(I.errand)
    q.rewards.choice[1].id = 1
    assertEqual(fdbLib.QuestInfo(I.errand).rewards.choice[1].id, I.blade)
    assertTrue(fake.data.rarenpc[I.stalker].z[I.mapA] == 3, "the database itself is untouched")
  end)
end)

-- -- Services ---------------------------------------------------------------------------------------

test("foreverdb npc rows: Services reads nsvc's letters", function()
  with({}, function()
    local s = fdbLib.Services(I.vendor)
    assertEqual(s.letters, "vrq")
    assertTrue(s.vendor); assertTrue(s.repair); assertTrue(s.questgiver)
    for _, key in ipairs({ "innkeeper", "trainer", "banker", "auctioneer", "stable", "flight" }) do
      assertFalse(s[key], key)
    end
    s = fdbLib.Services(I.trainer)
    assertTrue(s.trainer); assertTrue(s.vendor); assertFalse(s.repair)
    assertNil(fdbLib.Services(I.kobold), "no row")
  end)
  local D = FDB.fixture()
  D.nsvc[I.kobold], D.nsvc[I.stalker] = 5, "z"
  with({ data = D }, function()
    assertNil(fdbLib.Services(I.kobold), "a row that is not a string")
    local s = fdbLib.Services(I.stalker)
    assertEqual(s.letters, "z", "an unknown letter is kept"); assertFalse(s.vendor)
  end)
end)

test("foreverdb npc rows: Services reads Full's row once Full is loaded", function()
  with({ full = "present" }, function()
    assertFalse(fdbLib.Services(I.vendor).banker)
    assertTrue(fdbLib.LoadFull())
    local s = fdbLib.Services(I.vendor)
    assertEqual(s.letters, "vrb"); assertTrue(s.banker); assertFalse(s.questgiver)
    assertEqual(fdbLib.Services(I.trainer).letters, "tv", "the base's where Full has none")
  end)
end)

-- -- Rare, Money and ItemPrice ----------------------------------------------------------------------

test("foreverdb npc rows: Rare reads rarenpc's row", function()
  with({}, function()
    local r = fdbLib.Rare(I.stalker)
    assertEqual(r.rank, 2); assertEqual(r.minLevel, 30); assertEqual(r.maxLevel, 31)
    assertEqual(r.zones[I.mapA], 3); assertEqual(r.zones[I.mapB], 1); assertEqual(r.spawns, 4)
    assertEqual(r.sightings, 4); assertEqual(r.gap, 3600)
    assertEqual(list(unpack(r.items)), list(I.fang, I.tonic))
    assertNil(fdbLib.Rare(I.gnoll), "not a rare")
  end)
  local D = FDB.fixture()
  D.rarenpc[I.kobold] = { r = "x", lv = 7, z = { [I.mapA] = "two", x = 1, [I.mapB] = -1, [I.mapCont] = 2 },
    i = { I.fang, "y", I.fang } }
  with({ data = D }, function()
    local r = fdbLib.Rare(I.kobold)
    assertNil(r.rank); assertNil(r.minLevel); assertNil(r.maxLevel); assertNil(r.sightings); assertNil(r.gap)
    assertNil(r.zones[I.mapA]); assertNil(r.zones[I.mapB]); assertEqual(r.zones[I.mapCont], 2)
    assertEqual(r.spawns, 2, "bad entries skipped")
    assertEqual(list(unpack(r.items)), list(I.fang), "once each, bad ids skipped")
  end)
end)

test("foreverdb npc rows: Money reads gold's row, Full's once loaded", function()
  with({ full = "present" }, function()
    local m = fdbLib.Money(I.gnoll)
    assertEqual(m.average, 150); assertEqual(m.smallest, 20); assertEqual(m.largest, 400); assertEqual(m.kills, 30)
    m = fdbLib.Money(I.stalker)
    assertEqual(m.average, 900); assertNil(m.smallest); assertNil(m.largest); assertEqual(m.kills, 2)
    m = fdbLib.Money(I.kobold)
    assertNil(m.average, "a string"); assertEqual(m.smallest, 1)
    assertNil(fdbLib.Money(I.vendor), "no row")
    assertTrue(fdbLib.LoadFull())
    m = fdbLib.Money(I.gnoll)
    assertEqual(m.average, 200); assertEqual(m.kills, 60)
  end)
  local D = FDB.fixture()
  D.gold[I.vendor] = { "x", -5, {}, nil }
  with({ data = D }, function() assertNil(fdbLib.Money(I.vendor), "no field reads") end)
end)

test("foreverdb npc rows: ItemPrice reads iprice's row, Full's once loaded", function()
  with({ full = "present" }, function()
    local p = fdbLib.ItemPrice(I.blade)
    assertEqual(p.buy, 2000); assertEqual(p.sell, 500)
    p = fdbLib.ItemPrice(I.fang)
    assertEqual(p.buy, 0, "0 is a price"); assertEqual(p.sell, 25)
    p = fdbLib.ItemPrice(I.tonic)
    assertNil(p.buy, "a negative price"); assertEqual(p.sell, 8)
    assertEqual(fdbLib.ItemPrice(I.pelt).buy, 120)
    assertNil(fdbLib.ItemPrice(I.pebble))
    assertTrue(fdbLib.LoadFull())
    p = fdbLib.ItemPrice(I.pelt)
    assertEqual(p.buy, 130); assertEqual(p.sell, 33)
    assertEqual(fdbLib.ItemPrice(I.blade).buy, 2000, "the base's where Full has none")
  end)
end)

-- -- Trains -----------------------------------------------------------------------------------------

test("foreverdb npc rows: Trains reads a class trainer's row", function()
  with({}, function()
    local t = fdbLib.Trains(I.mentor)
    assertEqual(t.kind, "class"); assertEqual(t.class, 1); assertNil(t.need); assertEqual(t.origin, "trainer")
    assertEqual(#t.spells, 1)
    local s = t.spells[1]
    assertEqual(s.id, I.strike); assertEqual(s.cost, 100); assertEqual(s.level, 4)
    assertNil(s.skillLine, "0 is none"); assertNil(s.skill); assertNil(s.makes); assertNil(s.name)
  end)
end)

test("foreverdb npc rows: Trains reads a profession trainer with its recipes", function()
  with({ full = "present" }, function()
    local t = fdbLib.Trains(I.artisan)
    assertEqual(t.kind, "professions"); assertNil(t.class); assertEqual(t.need, I.strike)
    assertEqual(ids(t.spells), list(I.brew, I.brewTwo), "by level, a bad spell entry skipped")
    local brew, two = t.spells[1], t.spells[2]
    assertEqual(brew.cost, 500); assertEqual(brew.skillLine, 990); assertEqual(brew.skill, 50)
    assertEqual(brew.level, 10); assertEqual(brew.makes, I.tonic)
    assertEqual(brew.name, "Invented Tonic", "no spell table in the base: the made item's name")
    assertNil(two.makes); assertNil(two.name)
    assertTrue(fdbLib.LoadFull())
    assertEqual(fdbLib.Trains(I.artisan).spells[1].name, "Invented Brewing", "Full's spell name")
  end)
end)

test("foreverdb npc rows: Trains falls back to trn when trainer has no row", function()
  with({}, function()
    local t = fdbLib.Trains(I.trainer)
    assertEqual(t.origin, "trn"); assertNil(t.kind)
    assertEqual(#t.spells, 2)
    assertEqual(t.spells[1].name, "Fixture Strike"); assertEqual(t.spells[1].cost, 100)
    assertEqual(t.spells[1].level, 10); assertNil(t.spells[1].id)
    assertEqual(t.spells[2].name, "Fixture Ward")
    assertNil(fdbLib.Trains(I.kobold), "neither table names it")
  end)
  local D = FDB.fixture()
  D.trainer[I.kobold] = { t = 9, cl = "x", s = "y" }
  with({ data = D }, function()
    local t = fdbLib.Trains(I.kobold)
    assertNil(t.kind, "an unknown kind"); assertNil(t.class); assertEqual(#t.spells, 0)
  end)
end)

-- -- RecipeTaught -----------------------------------------------------------------------------------
--
-- Minor 6 (LK-01, TradeCraft#8). red under: minor 5, which has no such member.

--- `spell`'s answer over the fixture with `recipe[I.brew]` replaced by `r`, and `edit(D)` applied.
local function withRecipe(r, fn, edit)
  local D = FDB.fixture()
  D.recipe[I.brew] = r
  if edit then edit(D) end
  with({ data = D }, function(fake) fn(fdbLib.RecipeTaught(I.brew), fake) end)
end

test("foreverdb npc rows: RecipeTaught names a recipe's trainers, in ForeverDB's order", function()
  withRecipe({ s = 990, l = 50, t = { I.trainer, I.artisan, I.vendor } }, function(r)
    assertEqual(r.skillLine, 990); assertEqual(r.skill, 50)
    assertEqual(ids(r.trainers), list(I.trainer, I.artisan, I.vendor))
    local a = r.trainers[2]
    assertEqual(a.name, "Fixture Artisan"); assertEqual(a.subname, "Invented Trade Trainer")
    assertNil(a.faction, "nfac names none")
    assertEqual(r.trainers[1].faction, "A"); assertEqual(r.trainers[3].faction, "AH")
    local keys = {}
    for k in pairs(r.trainers[1]) do keys[k] = true end
    for _, k in ipairs({ "id", "name", "subname", "faction" }) do keys[k] = nil end
    assertNil(next(keys), "a trainer row carries nothing else")
    assertEqual(#r.items, 0, "no item teaches it")
  end)
end)

test("foreverdb npc rows: RecipeTaught names the items that teach a recipe, once each", function()
  withRecipe({ s = 990, l = 0, i = { I.pattern, "x", I.blade, 0, I.pattern } }, function(r)
    assertEqual(#r.trainers, 0, "no trainer teaches it")
    assertEqual(#r.items, 2)
    assertEqual(r.items[1], I.pattern); assertEqual(r.items[2], I.blade)
    assertNil(r.skill, "a skill of 0 is none"); assertEqual(r.skillLine, 990)
  end)
end)

test("foreverdb npc rows: RecipeTaught answers both ways to learn a recipe, or two empty lists", function()
  with({}, function()
    local r = fdbLib.RecipeTaught(I.brew)
    assertEqual(ids(r.trainers), list(I.artisan))
    assertEqual(#r.items, 1); assertEqual(r.items[1], I.pattern)
  end)
  withRecipe({ s = 990, l = 50 }, function(r)
    assertEqual(#r.trainers, 0); assertEqual(#r.items, 0); assertEqual(r.skill, 50)
  end)
end)

test("foreverdb npc rows: RecipeTaught skips a repeat, a bad id and a creature with no name", function()
  withRecipe({ s = 990, l = 50, t = { I.artisan, 990999, I.artisan, -1, "990008", I.kobold, I.trainer } }, function(r)
    assertEqual(ids(r.trainers), list(I.artisan, I.trainer))
  end, function(D) D.npc[I.kobold] = { "", "Invented Nobody" } end)
end)

test("foreverdb npc rows: RecipeTaught reads a scalar as ForeverDB's own list() does, as no entry", function()
  withRecipe({ s = "x", l = "y", t = I.artisan, i = I.pattern }, function(r)
    assertEqual(#r.trainers, 0); assertEqual(#r.items, 0)
    assertNil(r.skillLine); assertNil(r.skill)
  end)
end)

test("foreverdb npc rows: RecipeTaught answers nil for a bad id, no row, and no ForeverDB", function()
  with({}, function(fake)
    for _, bad in ipairs({ "990601", -1, 0, {}, true }) do assertNil(fdbLib.RecipeTaught(bad), tostring(bad)) end
    assertNil(fdbLib.RecipeTaught(nil))
    assertEqual(fake.loads, 0, "a bad id loads nothing")
    assertNil(fdbLib.RecipeTaught(I.brewTwo), "no recipe row")
    assertEqual(fake.loads, 1, "the first lookup is the one load, as Trains'")
  end)
  for _, opts in ipairs({ { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" }, { client = "retail" } }) do
    with(opts, function() assertNil(fdbLib.RecipeTaught(I.brew), opts.preset or opts.client) end)
  end
  local D = FDB.fixture()
  D.recipe = nil
  with({ data = D }, function() assertNil(fdbLib.RecipeTaught(I.brew), "no recipe table") end)
end)

test("foreverdb npc rows: RecipeTaught answers a fresh table", function()
  with({}, function(fake)
    local r = fdbLib.RecipeTaught(I.brew)
    r.trainers[1].name, r.trainers[2], r.items[1] = "x", {}, 1
    local again = fdbLib.RecipeTaught(I.brew)
    assertTrue(again ~= r and again.trainers ~= r.trainers and again.items ~= r.items)
    assertEqual(again.trainers[1].name, "Fixture Artisan")
    assertEqual(#again.trainers, 1); assertEqual(again.items[1], I.pattern)
    assertEqual(fake.data.recipe[I.brew].i[1], I.pattern, "the database itself is untouched")
  end)
end)

-- -- QuestInfo ------------------------------------------------------------------------------------

test("foreverdb npc rows: QuestInfo reads the quest, its qx objectives and its qrw rewards", function()
  with({}, function()
    local q = fdbLib.QuestInfo(I.errand)
    assertEqual(q.id, I.errand); assertEqual(q.title, "Fixture Errand"); assertEqual(q.level, 12)
    assertEqual(#q.givers, 2); assertEqual(q.givers[1].id, I.gnoll); assertEqual(q.enders[1].id, I.vendor)
    assertEqual(q.races, 5); assertNil(q.classes); assertEqual(#q.preQuests, 0)
    assertFalse(q.flags.repeatable); assertFalse(q.flags.gone)
    assertEqual(#q.objectives.creatures, 0); assertEqual(#q.objectives.objects, 0)
    assertEqual(ids(q.objectives.items), list(I.leather, I.hide))
    assertEqual(q.objectives.items[1].name, "Fixture Leather")
    assertEqual(q.rewards.money, 500); assertEqual(q.rewards.xp, 1200)
    assertEqual(ids(q.rewards.choice), list(I.blade, I.cloak)); assertEqual(q.rewards.choice[2].name, "Fixture Bladeweave Cloak")
    assertEqual(ids(q.rewards.fixed), list(I.coffer))
  end)
end)

test("foreverdb npc rows: QuestInfo names creature and object objectives and skips bad entries", function()
  with({}, function()
    local q = fdbLib.QuestInfo(I.hunt)
    assertEqual(ids(q.objectives.creatures), list(I.kobold, I.stalker), "a repeat once, a bad id skipped")
    assertEqual(q.objectives.creatures[2].name, "Fixture Stalker")
    assertEqual(ids(q.objectives.objects), list(I.crate)); assertEqual(q.objectives.objects[1].name, "Fixture Crate")
    assertEqual(list(unpack(q.preQuests)), list(I.errand, I.summons))
    assertTrue(q.flags.breadcrumb)
    assertNil(q.rewards.money, "a string"); assertEqual(q.rewards.xp, 300)
    assertEqual(#q.rewards.choice, 0); assertEqual(ids(q.rewards.fixed), list(I.relic))
    q = fdbLib.QuestInfo(I.summons)
    assertNil(q.races); assertEqual(#q.objectives.items, 0); assertNil(q.rewards, "no qrw row")
    assertEqual(q.flags.letters, "", "a qflag that is not a string")
    assertTrue(fdbLib.QuestInfo(I.gone).flags.gone)
    assertTrue(fdbLib.QuestInfo(I.fangs).flags.allianceOnly)
  end)
end)

-- -- how many corpses a chance rests on (ForeverDB minor 12, LK-21, SearchMaster#21) ----------------

--- One row as `chance/seen/looted`, `-` where a field is nil.
local function sample(r)
  local function s(v) return v == nil and "-" or tostring(v) end
  return ("%s/%s/%s"):format(s(r.chance), s(r.seen), s(r.looted))
end

local function rowOf(rows, itemID)
  for _, r in ipairs(rows) do if r.id == itemID then return r end end
  error("no row for " .. tostring(itemID), 2)
end

test("foreverdb seen: a drop row carries its sample", function()
  with({}, function()
    local rows = fdbLib.DropsOf(I.gnoll)
    assertEqual(sample(rowOf(rows, I.blade)), "0.25/1/4")
    assertEqual(sample(rowOf(rows, I.ore)), "0.1/-/-", "0 seen is no sample")
    assertEqual(sample(rowOf(rows, I.fang)), "0.3/-/-", "no entry")
  end)
end)

test("foreverdb seen: seenq wins over seen", function()
  with({}, function()
    local rows = fdbLib.DropsOf(I.stalker)
    assertEqual(sample(rowOf(rows, I.fang)), "0.6/30/40")
    assertEqual(sample(rowOf(rows, I.tonic)), "0.6/-/-", "a malformed entry")
  end)
  local D = FDB.fixture()
  D.seenq["c" .. I.stalker][I.fang] = { 0, 40 }
  with({ data = D }, function()
    assertEqual(sample(rowOf(fdbLib.DropsOf(I.stalker), I.fang)), "0.6/120/200", "a bad seenq entry leaves seen's")
  end)
  D = FDB.fixture()
  D.seen = nil
  with({ data = D }, function()
    assertEqual(sample(rowOf(fdbLib.DropsOf(I.stalker), I.fang)), "0.6/30/40", "seenq alone")
    assertEqual(sample(rowOf(fdbLib.DropsOf(I.gnoll), I.blade)), "0.25/-/-")
  end)
end)

test("foreverdb seen: a bad entry gives no sample", function()
  for i, bad in ipairs({ "x", { 1 }, { 1, 0 }, { "1", 4 }, { 0 / 0, 4 }, { 4, 0 / 0 }, { -1, 4 }, {}, 7, true }) do
    local D = FDB.fixture()
    D.seen["c" .. I.gnoll][I.blade], D.seen["o" .. I.crate][I.blade] = bad, bad
    with({ data = D }, function()
      assertEqual(sample(rowOf(fdbLib.DropsOf(I.gnoll), I.blade)), "0.25/-/-", "drops, bad entry " .. i)
      assertEqual(sample(fdbLib.ItemSources(I.blade).objects[1]), "1/-/-", "sources, bad entry " .. i)
    end)
  end
  local D = FDB.fixture()
  D.seen["c" .. I.gnoll], D.seenq = "x", 5
  with({ data = D }, function()
    assertEqual(sample(rowOf(fdbLib.DropsOf(I.gnoll), I.blade)), "0.25/-/-", "a creature's row that is no table")
  end)
end)

test("foreverdb seen: SkinsInto never has them", function()
  local D = FDB.fixture()
  D.seen["c" .. I.gnoll][I.leather] = { 5, 10 }
  with({ data = D }, function()
    local rows = fdbLib.SkinsInto(I.gnoll)
    assertEqual(sample(rowOf(rows, I.leather)), "0.25/-/-")
    assertEqual(sample(rowOf(fdbLib.SkinnedFrom(I.leather), I.gnoll)), "0.25/-/-", "nor SkinnedFrom")
  end)
end)
