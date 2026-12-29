-- tests/test_foreverdb_lookups.lua -- LibKa0s-ForeverDB-1.0 minor 2, the lookups Drop Watcher's
-- Item Search makes: SearchItems, QuestsForItem, RewardFrom, StartsQuest and SkinnedFrom; and minor
-- 5's Full-aware ItemSources, SkinnedFrom and VendorPrice with vendor stock (TradeCraft), its limit
-- read from `vlim` and its purchase stack exposed from minor 8 (LibKa0s#146); and minor 10's
-- ItemSources kinds and ItemSourceCounts (LibKa0s#157).
--
-- The same conventions as tests/test_foreverdb.lua: every case installs the kit's fake
-- (tests/_kit/mock_foreverdb.lua, kit revision 69, whose ore and Full rows the minor 5 cases read) with the client it means, so a case reads the
-- same under both kit profiles, and resets the adapter's session state before and after. Every row
-- is INVENTED (ForeverDB is GPL-3.0 and this repo is MIT).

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

--- Every minor-2 lookup with a known id, each answer collected.
local function everyLookup()
  return {
    SearchItems = fdbLib.SearchItems("blade"), QuestsForItem = fdbLib.QuestsForItem(I.leather),
    RewardFrom = fdbLib.RewardFrom(I.cloak), StartsQuest = fdbLib.StartsQuest(I.letter),
    SkinnedFrom = fdbLib.SkinnedFrom(I.leather),
  }
end

--- The degraded answers: `{}` for the four list lookups, nil for StartsQuest.
local function assertDegraded(label)
  local got = everyLookup()
  for name, v in pairs(got) do
    if name == "StartsQuest" then
      assertNil(v, label .. ": StartsQuest")
    else
      assertEqual(type(v), "table", label .. ": " .. name .. " is a table")
      assertEqual(#v, 0, label .. ": " .. name .. " is empty")
      assertNil(next(v), label .. ": " .. name .. " has no keys")
    end
  end
end

-- -- registration -------------------------------------------------------------------------------

test("foreverdb lookups: minor 2 and later register the five Item Search members", function()
  assertTrue(fdbLib.MINOR >= 2, "minor 2 or later (minor 3 adds Object, minor 4 the spots and Full)")
  assertEqual(fdbLib.MODULES.ForeverDB, fdbLib.MINOR)
  for _, name in ipairs({ "SearchItems", "QuestsForItem", "RewardFrom", "StartsQuest", "SkinnedFrom" }) do
    assertEqual(type(fdbLib[name]), "function", name)
  end
end)

-- -- degradation --------------------------------------------------------------------------------

test("foreverdb lookups: missing, loadfails, reshaped and Retail answer {} or nil", function()
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" },
    { preset = "present", client = "retail" },
  }) do
    with(opts, function(fake)
      local label = opts.preset .. "/" .. (opts.client or "forever")
      assertDegraded(label)
      if opts.client == "retail" then assertEqual(fake.loads, 0, "Retail never loads it") end
    end)
  end
end)

test("foreverdb lookups: a database without the tables answers {} or nil", function()
  local D = FDB.fixture()
  D.item, D.qx, D.rew, D.start, D.skin = nil, nil, nil, nil, nil
  with({ data = D }, function() assertDegraded("tables absent") end)
  D = FDB.fixture()
  D.item, D.qx, D.rew, D.start, D.skin = 1, "x", true, 2, "y"
  with({ data = D }, function() assertDegraded("tables reshaped") end)
end)

test("foreverdb lookups: a bad id is no answer, and nothing raises", function()
  with({}, function()
    for _, bad in ipairs({ "990104", -1, 0, {}, true }) do
      assertEqual(#fdbLib.QuestsForItem(bad), 0)
      assertEqual(#fdbLib.RewardFrom(bad), 0)
      assertNil(fdbLib.StartsQuest(bad))
      assertEqual(#fdbLib.SkinnedFrom(bad), 0)
    end
    assertEqual(#fdbLib.QuestsForItem(nil), 0); assertNil(fdbLib.StartsQuest(nil))
    assertEqual(#fdbLib.QuestsForItem(990999), 0, "an unknown item")
    assertEqual(#fdbLib.SkinnedFrom(I.blade), 0, "not skinned from anything")
    assertNil(fdbLib.StartsQuest(I.blade), "starts nothing")
  end)
end)

test("foreverdb lookups: the first lookup is the load, and there is only one", function()
  with({}, function(fake)
    assertEqual(fake.loads, 0)
    fdbLib.SearchItems("x")
    assertEqual(fake.loads, 0, "a query too short to search looks nothing up")
    fdbLib.SearchItems("fixture")
    assertEqual(fake.loads, 1, "the first search loads")
    fdbLib.QuestsForItem(I.leather); fdbLib.RewardFrom(I.blade)
    fdbLib.StartsQuest(I.letter); fdbLib.SkinnedFrom(I.leather)
    assertEqual(fake.loads, 1, "and nothing loads again")
  end)
end)

-- -- SearchItems ---------------------------------------------------------------------------------

test("foreverdb lookups: SearchItems orders prefix matches, then shorter names, then id", function()
  with({}, function()
    local got = fdbLib.SearchItems("blade")
    assertEqual(ids(got), list(I.shard, I.blade, I.cloak), "prefix, then 13 before 24 characters")
    local r = got[2]
    assertEqual(r.name, "Fixture Blade", "the name as the database spells it")
    assertEqual(r.quality, 2); assertEqual(r.icon, 9990001); assertEqual(r.requiredLevel, 10)
    assertEqual(ids(fdbLib.SearchItems("Fixture Hide")), list(I.hide))
    assertEqual(ids(fdbLib.SearchItems("FIXTURE")),
      list(I.hide, I.blade, I.pebble, I.coffer, I.letter, I.leather, I.cloak, I.shard),
      "case-insensitive; equal lengths (14) break on id; the one non-prefix match last")
  end)
end)

test("foreverdb lookups: SearchItems is plain, trimmed, limited, and silent under two characters", function()
  with({}, function()
    assertEqual(#fdbLib.SearchItems("b"), 0, "one character")
    assertEqual(#fdbLib.SearchItems("  b  "), 0, "one character once trimmed")
    assertEqual(#fdbLib.SearchItems(""), 0)
    assertEqual(#fdbLib.SearchItems(nil), 0); assertEqual(#fdbLib.SearchItems(42), 0)
    assertEqual(#fdbLib.SearchItems("%a+"), 0, "no pattern: nothing is literally named %a+")
    assertEqual(#fdbLib.SearchItems("fix.ure"), 0, "a dot is a dot")
    assertEqual(ids(fdbLib.SearchItems("  blade ")), list(I.shard, I.blade, I.cloak), "trimmed")
    assertEqual(#fdbLib.SearchItems("fixture"), 8, "every item, under the default limit")
    assertEqual(#fdbLib.SearchItems("fixture", 3), 3)
    assertEqual(#fdbLib.SearchItems("fixture", 2.7), 2, "a fractional limit is floored")
    assertEqual(#fdbLib.SearchItems("fixture", 0), 8, "a limit under 1 is the default")
    assertEqual(#fdbLib.SearchItems("fixture", "3"), 8, "a limit that is not a number is the default")
    assertEqual(#fdbLib.SearchItems("no such thing"), 0)
  end)
end)

test("foreverdb lookups: a query of digits matches that id first", function()
  with({}, function()
    local got = fdbLib.SearchItems(tostring(I.cloak))
    assertEqual(#got, 1); assertEqual(got[1].id, I.cloak)
    assertEqual(got[1].name, "Fixture Bladeweave Cloak")
    assertEqual(#fdbLib.SearchItems("990999"), 0, "no such item")
  end)
  local D = FDB.fixture()
  D.item[I.pebble] = { "Fixture " .. I.cloak, 0, 0, nil, 15, 0, 0, 9990002 }
  with({ data = D }, function()
    assertEqual(ids(fdbLib.SearchItems(tostring(I.cloak))), list(I.cloak, I.pebble),
      "the id first, then a name holding the digits, never the id twice")
    assertEqual(#fdbLib.SearchItems(tostring(I.cloak), 1), 1, "the id counts toward the limit")
  end)
end)

test("foreverdb lookups: SearchItems answers fresh rows and skips rows with no name", function()
  local D = FDB.fixture()
  D.item[990150] = { 42 }
  D.item[990151] = "not a row"
  D.item.key = { "Fixture Key" }
  with({ data = D }, function(fake)
    local got = fdbLib.SearchItems("fixture")
    assertEqual(#got, 8, "only well-formed rows with numeric ids")
    got[1].name = "Edited"
    assertEqual(fdbLib.SearchItems("bladed")[1].name, "Bladed Fixture Shard", "an edit reaches nothing")
    assertEqual(fake.data.item[I.shard][1], "Bladed Fixture Shard")
  end)
end)

test("foreverdb lookups: the name index is built once and follows a swapped item table", function()
  with({}, function(fake)
    assertEqual(#fdbLib.SearchItems("fixture"), 8)
    fake.data.item[990160] = { "Fixture Late Arrival", 1, 0, 1, 15, 0, 0, 9990010 }
    assertEqual(#fdbLib.SearchItems("late arrival"), 0, "the index is the session's, not rebuilt per call")
    local items = {}
    for k, v in pairs(fake.data.item) do items[k] = v end
    fake.data.item = items
    assertEqual(ids(fdbLib.SearchItems("late arrival")), list(990160), "a new item table is indexed afresh")
    fake.data.item = FDB.fixture().item
    fdbLib.__reset()
    assertEqual(#fdbLib.SearchItems("late arrival"), 0, "__reset forgets the index")
  end)
end)

-- -- QuestsForItem -------------------------------------------------------------------------------

test("foreverdb lookups: QuestsForItem maps qx and quest, by quest id", function()
  with({}, function()
    local got = fdbLib.QuestsForItem(I.leather)
    assertEqual(ids(got), list(I.errand, I.hunt))
    local e, h = got[1], got[2]
    assertEqual(e.title, "Fixture Errand"); assertEqual(e.level, 12); assertEqual(e.minLevel, 8)
    assertEqual(e.races, 5); assertNil(e.classes, "a nil mask is any")
    assertEqual(#e.preQuests, 0, "no prequests is an empty array")
    assertEqual(h.title, "Fixture Hunt"); assertEqual(h.level, 14); assertEqual(h.minLevel, 10)
    assertNil(h.races, "a 0 mask is any"); assertEqual(h.classes, 9)
    assertEqual(list(unpack(h.preQuests)), list(I.errand, I.summons), "fields 3 and 4 merged, no repeats")
    assertEqual(ids(fdbLib.QuestsForItem(I.hide)), list(I.errand))
  end)
end)

test("foreverdb lookups: QuestsForItem skips bad entries and keeps a quest with no quest row", function()
  local D = FDB.fixture()
  D.qx[990250] = { 0, 0, "x", { "y", I.hunt, -2 }, nil, nil, nil, nil, nil, { I.leather, I.leather, "z" } }
  D.qx[990251] = "not a row"
  D.qx[990252] = { 0, 0, nil, nil, nil, nil, nil, nil, nil, "not a list" }
  D.qx.bad = { 0, 0, nil, nil, nil, nil, nil, nil, nil, { I.leather } }
  with({ data = D }, function()
    local got = fdbLib.QuestsForItem(I.leather)
    assertEqual(ids(got), list(I.errand, I.hunt, 990250), "an item listed twice counts once")
    local q = got[3]
    assertNil(q.title); assertNil(q.level); assertNil(q.minLevel)
    assertEqual(list(unpack(q.preQuests)), list(I.hunt), "only the numeric prequest")
  end)
end)

test("foreverdb lookups: QuestsForItem reads prequest field 4 when field 3 is absent", function()
  local D = FDB.fixture()
  D.qx[990255] = { 0, 0, nil, { I.errand, I.hunt }, nil, nil, nil, nil, nil, { I.hide } }
  with({ data = D }, function()
    local got = fdbLib.QuestsForItem(I.hide)
    assertEqual(ids(got), list(I.errand, 990255))
    assertEqual(list(unpack(got[2].preQuests)), list(I.errand, I.hunt), "field 4 alone (NS-FIX-5)")
  end)
end)

test("foreverdb lookups: QuestsForItem answers fresh rows and builds its index once", function()
  with({}, function(fake)
    local got = fdbLib.QuestsForItem(I.leather)
    got[1].preQuests[1] = 1; got[2] = nil
    assertEqual(#fdbLib.QuestsForItem(I.leather), 2, "an edit reaches nothing")
    fake.data.qx[990260] = { 0, 0, nil, nil, nil, nil, nil, nil, nil, { I.leather } }
    assertEqual(#fdbLib.QuestsForItem(I.leather), 2, "the session's index")
    fdbLib.__reset()
    assertEqual(#fdbLib.QuestsForItem(I.leather), 3, "__reset forgets it")
  end)
end)

-- -- QuestsSourcingItem (minor 7, NS-FIX-5): qx position 18, the item the quest provides ---------

--- The kit's fixture with invented source items (`qx` position 18): the letter is the errand's
--- source, the fang is the fangs' source AND objective, and the hunt's position 18 is a list.
local function sourcingFixture()
  local D = FDB.fixture()
  D.qx[I.errand][18] = I.letter
  D.qx[I.fangs][18] = I.fang
  D.qx[I.hunt][18] = { I.pebble, "x", I.pebble, -3 }
  return D
end

test("foreverdb lookups: QuestsSourcingItem maps qx position 18 as QuestsForItem maps position 10", function()
  with({ data = sourcingFixture() }, function()
    local got = fdbLib.QuestsSourcingItem(I.letter)
    assertEqual(ids(got), list(I.errand))
    local e = got[1]
    assertEqual(e.title, "Fixture Errand"); assertEqual(e.level, 12); assertEqual(e.minLevel, 8)
    assertEqual(e.races, 5); assertNil(e.classes, "a nil mask is any")
    assertEqual(#e.preQuests, 0, "no prequests is an empty array")
    local h = fdbLib.QuestsSourcingItem(I.pebble)
    assertEqual(ids(h), list(I.hunt), "a list in position 18: ids only, once each")
    assertNil(h[1].races, "a 0 mask is any"); assertEqual(h[1].classes, 9)
    assertEqual(list(unpack(h[1].preQuests)), list(I.errand, I.summons), "fields 3 and 4 merged")
    assertEqual(#fdbLib.QuestsForItem(I.letter), 0, "a source item is no objective")
    assertEqual(#fdbLib.QuestsForItem(I.pebble), 0)
    assertEqual(#fdbLib.QuestsSourcingItem(I.leather), 0, "an objective is no source item")
  end)
end)

test("foreverdb lookups: an item both objective and source of a quest is in both members", function()
  with({ data = sourcingFixture() }, function()
    assertEqual(ids(fdbLib.QuestsForItem(I.fang)), list(I.fangs))
    local got = fdbLib.QuestsSourcingItem(I.fang)
    assertEqual(ids(got), list(I.fangs))
    assertEqual(got[1].title, "Fixture Fangs"); assertEqual(got[1].races, 3)
  end)
end)

test("foreverdb lookups: QuestsSourcingItem orders by quest id and keeps a quest with no quest row", function()
  local D = sourcingFixture()
  D.qx[990270] = { 0, 0, nil, { I.errand }, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, I.letter }
  D.qx[990271] = "not a row"
  D.qx[990272] = { 0, 0, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, "not an id" }
  D.qx.bad = { 0, 0, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, I.letter }
  with({ data = D }, function()
    local got = fdbLib.QuestsSourcingItem(I.letter)
    assertEqual(ids(got), list(I.errand, 990270), "a non-numeric quest key is skipped")
    local q = got[2]
    assertNil(q.title); assertNil(q.level); assertNil(q.minLevel)
    assertEqual(list(unpack(q.preQuests)), list(I.errand))
  end)
end)

test("foreverdb lookups: QuestsSourcingItem degrades as QuestsForItem does, and shares its index", function()
  for _, opts in ipairs({ { preset = "missing" }, { preset = "reshaped" }, { preset = "present", client = "retail" } }) do
    with(opts, function() assertEqual(#fdbLib.QuestsSourcingItem(I.letter), 0, opts.preset) end)
  end
  local D = sourcingFixture()
  D.qx = nil
  with({ data = D }, function() assertEqual(#fdbLib.QuestsSourcingItem(I.letter), 0, "no qx table") end)
  with({ data = sourcingFixture() }, function(fake)
    for _, bad in ipairs({ "990108", -1, 0, {}, true }) do assertEqual(#fdbLib.QuestsSourcingItem(bad), 0) end
    assertEqual(#fdbLib.QuestsSourcingItem(nil), 0)
    local got = fdbLib.QuestsSourcingItem(I.letter)
    got[1].preQuests[1] = 1; got[1] = nil
    assertEqual(#fdbLib.QuestsSourcingItem(I.letter), 1, "an edit reaches nothing")
    fake.data.qx[990280] = { 0, 0, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, I.letter }
    assertEqual(#fdbLib.QuestsSourcingItem(I.letter), 1, "the session's index")
    assertTrue(fdbLib.__fdbKit.questIndexFor(true) ~= nil, "one index: QuestsForItem's build covers it")
    fdbLib.__reset()
    assertEqual(#fdbLib.QuestsSourcingItem(I.letter), 2, "__reset forgets it")
  end)
end)

-- -- RewardFrom, StartsQuest, SkinnedFrom ---------------------------------------------------------

test("foreverdb lookups: RewardFrom answers rew's quests, in order, once each", function()
  local D = FDB.fixture()
  D.rew[I.cloak] = { I.hunt, I.errand, I.hunt, "x", 990299 }
  with({ data = D }, function()
    local got = fdbLib.RewardFrom(I.cloak)
    assertEqual(ids(got), list(I.hunt, I.errand, 990299))
    assertEqual(got[1].title, "Fixture Hunt"); assertEqual(got[1].level, 14)
    assertNil(got[1].minLevel, "{ id, title, level } only")
    assertNil(got[3].title, "a quest with no quest row keeps its id")
    assertEqual(ids(fdbLib.RewardFrom(I.blade)), list(I.errand))
    assertEqual(#fdbLib.RewardFrom(I.pebble), 0)
  end)
end)

test("foreverdb lookups: StartsQuest answers start's quest", function()
  local D = FDB.fixture()
  D.start[I.pebble] = "x"
  D.start[I.hide] = 990299
  with({ data = D }, function(fake)
    local q = fdbLib.StartsQuest(I.letter)
    assertEqual(q.id, I.summons); assertEqual(q.title, "Fixture Summons"); assertEqual(q.level, 15)
    assertTrue(q ~= fake.data.quest[I.summons], "a fresh table")
    assertNil(fdbLib.StartsQuest(I.pebble), "a value that is not an id")
    local orphan = fdbLib.StartsQuest(I.hide)
    assertEqual(orphan.id, 990299); assertNil(orphan.title)
  end)
end)

test("foreverdb lookups: SkinnedFrom names and sorts the creatures, chances on 0..1", function()
  with({}, function()
    local got = fdbLib.SkinnedFrom(I.leather)
    assertEqual(ids(got), list(I.kobold, I.gnoll), "most likely first")
    assertEqual(got[1].name, "Fixture Kobold"); assertEqual(got[1].chance, 0.75)
    assertEqual(got[2].name, "Fixture Gnoll"); assertEqual(got[2].chance, 0.25)
    local hide = fdbLib.SkinnedFrom(I.hide)
    assertEqual(#hide, 1); assertNil(hide[1].chance, "0 = the rate unknown")
  end)
  local D = FDB.fixture()
  D.skin[I.leather] = { I.gnoll, 20000, "x", 100, 990099, 0, I.kobold, 100 }
  with({ data = D }, function()
    local got = fdbLib.SkinnedFrom(I.leather)
    assertEqual(ids(got), list(I.kobold, I.gnoll, 990099), "known rates first, unknown by id")
    assertNil(got[2].chance, "out of range reads as unknown")
    assertNil(got[3].name, "a creature with no npc row")
  end)
end)

-- -- minor 5: Full-aware lookups and vendor stock (TradeCraft) ----------------------------------
--
-- Kit revision 69 gives the fixture an ore (base: one creature drops it, one vendor sells it) and
-- Full rows for it (three creatures, an object, two vendors, one with a vendx stack), and a Full
-- skin row for the leather with a third creature. Every row is invented.

--- Run `fn(fake)` with ForeverDB_Full loaded through LoadFull().
local function withFull(opts, fn)
  opts = opts or {}
  opts.full = opts.full or "present"
  with(opts, function(fake)
    assertTrue(fdbLib.LoadFull(), "Full loads")
    fn(fake)
  end)
end

test("foreverdb lookups: ItemSources prefers Full rows when Full loaded", function()
  withFull({}, function()
    local s = fdbLib.ItemSources(I.ore)
    assertEqual(s.origin, "full")
    assertEqual(#s.creatures, 3, "Full's uncapped drop row, not base's one")
    assertEqual(ids(s.creatures), list(I.gnoll, I.kobold, I.wanderer), "most likely first, unknown last")
    assertEqual(ids(s.objects), list(I.crate), "Full's odrop row")
    assertEqual(table.concat(s.vendors, ","), list(I.vendor, I.trainer), "Full's vend row")
  end)
  with({ full = "present", fullLoaded = true }, function()
    assertEqual(fdbLib.ItemSources(I.ore).origin, "full", "another addon's load counts")
  end)
end)

test("foreverdb lookups: ItemSources falls back to base when Full not loaded", function()
  for _, opts in ipairs({ {}, { full = "present" }, { full = "missing" } }) do
    with(opts, function(fake)
      local s = fdbLib.ItemSources(I.ore)
      assertEqual(s.origin, "base")
      assertEqual(ids(s.creatures), list(I.gnoll), "base's one creature")
      assertEqual(#s.objects, 0)
      assertEqual(table.concat(s.vendors, ","), list(I.vendor))
      assertEqual(fake.fullLoads, 0, "a lookup never loads Full")
    end)
  end
end)

test("foreverdb lookups: Full loaded with no row for the item answers base, origin base", function()
  withFull({}, function()
    local s = fdbLib.ItemSources(I.blade)
    assertEqual(s.origin, "base", "Full has no blade rows")
    assertEqual(#s.creatures, 2)
  end)
  local F = FDB.fullFixture()
  F.drop, F.vend = "reshaped", nil
  F.odrop[I.ore] = "not a row"
  withFull({ fullData = F }, function()
    local s = fdbLib.ItemSources(I.ore)
    assertEqual(s.origin, "base", "a reshaped Full table or row reads as absent")
    assertEqual(ids(s.creatures), list(I.gnoll))
    assertEqual(table.concat(s.vendors, ","), list(I.vendor))
  end)
end)

-- LibKa0s#146 (ForeverDB minor 8): `vendx[npc][item].s` and `vp[npc][item][2]` are the purchase
-- stack, how many one purchase gives, and only `vlim[npc][item] = { count, restockSeconds }` limits
-- an item. vendorInfo reads the limit from vlim and exposes the stack as `stack`.

test("foreverdb lookups: vendorInfo's limit comes from vlim alone", function()
  with({}, function()
    local s = fdbLib.ItemSources(I.blade)
    assertEqual(table.concat(s.vendors, ","), list(I.vendor, I.trainer), "vendors stays an id array")
    assertEqual(#s.vendorInfo, 2, "vendorInfo alongside, in vendors' order")
    local v, t = s.vendorInfo[1], s.vendorInfo[2]
    assertEqual(v.id, I.vendor); assertEqual(v.limited, true, "the vendor has a vlim row")
    assertEqual(v.stock, 2, "vlim's count, not vendx's stack"); assertEqual(v.restock, 3600)
    assertEqual(v.price, 1400, "VendorPriceAt's price")
    assertEqual(t.id, I.trainer); assertEqual(t.limited, false); assertNil(t.stock); assertNil(t.restock)
    assertEqual(t.price, 1200)
  end)
  withFull({}, function()
    local v = fdbLib.ItemSources(I.blade).vendorInfo[1]
    assertEqual(v.stock, 4, "Full's vlim row first"); assertEqual(v.restock, 1800)
  end)
  local D = FDB.fixture()
  D.vlim[I.vendor][I.blade] = { 0, 60 }
  with({ data = D }, function()
    local v = fdbLib.ItemSources(I.blade).vendorInfo[1]
    assertEqual(v.limited, false, "a count under 1 is no limit"); assertNil(v.stock); assertNil(v.restock)
  end)
  D = FDB.fixture()
  D.vlim = "reshaped"
  with({ data = D }, function()
    local v = fdbLib.ItemSources(I.blade).vendorInfo[1]
    assertEqual(v.limited, false, "a reshaped vlim reads as no limit"); assertNil(v.stock)
    assertEqual(v.stack, 5, "the stack still reads")
  end)
end)

test("foreverdb lookups: a stacked vendor row is not limited", function()
  withFull({}, function()
    local s = fdbLib.ItemSources(I.ore)
    local v, t = s.vendorInfo[1], s.vendorInfo[2]
    assertEqual(t.id, I.trainer); assertEqual(t.stack, 3, "Full's vendx s is the stack")
    assertEqual(t.limited, false, "a stack is no limit"); assertNil(t.stock); assertNil(t.restock)
    assertEqual(t.price, 45)
    assertEqual(v.id, I.vendor); assertEqual(v.stack, 2, "no vendx entry: vp's second field")
    assertEqual(v.limited, false); assertNil(v.stock)
  end)
  with({}, function()
    local s = fdbLib.ItemSources(I.blade)
    assertEqual(s.vendorInfo[1].stack, 5, "vendx s before vp's second field")
    assertEqual(s.vendorInfo[2].stack, 1, "vp's second field")
  end)
  local D = FDB.fixture()
  D.vendx[I.vendor][I.blade].s = 0
  D.vp[I.vendor][I.blade] = { 1500, 0 }
  with({ data = D }, function()
    local v = fdbLib.ItemSources(I.blade).vendorInfo[1]
    assertNil(v.stack, "a stack under 1 is no stack"); assertEqual(v.limited, true, "vlim still limits")
  end)
end)

test("foreverdb lookups: SkinnedFrom reads Full", function()
  with({ full = "present" }, function()
    assertEqual(#fdbLib.SkinnedFrom(I.leather), 2, "base before Full loads")
  end)
  withFull({}, function()
    local got = fdbLib.SkinnedFrom(I.leather)
    assertEqual(ids(got), list(I.kobold, I.gnoll, I.wanderer), "Full's row, most likely first")
    assertEqual(got[3].name, "Fixture Wanderer"); assertEqual(got[3].chance, 0.1)
    assertEqual(#fdbLib.SkinnedFrom(I.hide), 1, "no Full row: base's")
  end)
end)

test("foreverdb lookups: VendorPrice and VendorPriceAt read Full", function()
  with({ full = "present" }, function()
    local price, npc = fdbLib.VendorPrice(I.ore)
    assertEqual(price, 60); assertEqual(npc, I.vendor)
  end)
  withFull({}, function()
    local price, npc = fdbLib.VendorPrice(I.ore)
    assertEqual(price, 45, "the trainer Full adds sells it cheaper"); assertEqual(npc, I.trainer)
    local p, origin = fdbLib.VendorPriceAt(I.trainer, I.ore)
    assertEqual(p, 45); assertEqual(origin, "vendx")
  end)
end)

test("foreverdb lookups: Full never answers while Available() is false", function()
  with({ preset = "reshaped", full = "present", fullLoaded = true }, function()
    assertEqual(fdbLib.Available(), false, "the base is reshaped")
    local price, npc = fdbLib.VendorPrice(I.ore)
    assertNil(price, "VendorPrice"); assertNil(npc)
    assertNil((fdbLib.VendorPriceAt(I.trainer, I.ore)), "VendorPriceAt")
    assertEqual(#fdbLib.SkinnedFrom(I.leather), 0, "SkinnedFrom")
    assertNil(fdbLib.ItemSources(I.ore), "ItemSources")
  end)
end)

test("foreverdb lookups: Status().sources says which database answers, and never loads", function()
  with({ full = "present" }, function(fake)
    assertEqual(fdbLib.Status().sources, "base")
    assertEqual(fake.fullLoads, 0)
    fdbLib.LoadFull()
    assertEqual(fdbLib.Status().sources, "full")
  end)
  with({ preset = "missing", client = "retail" }, function()
    assertEqual(fdbLib.Status().sources, "base")
  end)
end)

-- -- ItemVendors (minor 7, NS-FIX-11, LibKa0s#151): an item's vendors alone -------------------------
--
-- A host that reads only an item's vendors (Item Search's drop badges) skips ItemSources' drop,
-- odrop and idrop rows and their sort. The answer's vendors and vendorInfo are ItemSources' own.

--- The vendor half of an answer, as one string: the ids, then each vendorInfo entry.
local function vendorText(t)
  local out = { table.concat(t.vendors, ",") }
  for _, v in ipairs(t.vendorInfo) do
    out[#out + 1] = table.concat({ tostring(v.id), tostring(v.limited), tostring(v.stock),
      tostring(v.restock), tostring(v.stack), tostring(v.price) }, "/")
  end
  return table.concat(out, ";")
end

--- `D` with its drop, odrop, idrop and world tables taken out and every read of those names
--- counted in `reads` (the answer is nil, so a reader would see no row).
local function poisoned(D, reads)
  local kept = {}
  for _, name in ipairs({ "drop", "odrop", "idrop", "world" }) do kept[name], D[name] = D[name], nil end
  return setmetatable(D, { __index = function(_, k)
    if kept[k] ~= nil then reads[k] = (reads[k] or 0) + 1 end
    return nil
  end })
end

test("foreverdb lookups: ItemVendors answers ItemSources' vendors and vendorInfo, base and Full", function()
  with({ full = "present" }, function()
    for _, item in ipairs({ I.blade, I.ore }) do
      local v, s = fdbLib.ItemVendors(item), fdbLib.ItemSources(item)
      assertEqual(vendorText(v), vendorText(s), "Full not loaded: " .. item)
      assertEqual(v.origin, "base")
    end
    assertEqual(vendorText(fdbLib.ItemVendors(I.blade)), list(I.vendor, I.trainer)
      .. ";" .. I.vendor .. "/true/2/3600/5/1400;" .. I.trainer .. "/false/nil/nil/1/1200",
      "the blade's two vendors")
  end)
  withFull({}, function()
    local v, s = fdbLib.ItemVendors(I.ore), fdbLib.ItemSources(I.ore)
    assertEqual(vendorText(v), vendorText(s), "Full loaded")
    assertEqual(table.concat(v.vendors, ","), list(I.vendor, I.trainer), "Full's vend row")
    assertEqual(v.origin, "full", "the vend row was Full's")
    local b = fdbLib.ItemVendors(I.blade)
    assertEqual(vendorText(b), vendorText(fdbLib.ItemSources(I.blade)), "Full has no blade row")
    assertEqual(b.origin, "base", "Full loaded, but the vend row was the base's")
  end)
end)

test("foreverdb lookups: ItemVendors is nil with no vendor, a bad id or no database", function()
  with({}, function()
    assertTrue(#fdbLib.ItemSources(I.fang).creatures > 0, "the fang drops")
    assertNil(fdbLib.ItemVendors(I.fang), "drops but no vendor")
    assertNil(fdbLib.ItemVendors(I.pebble), "no source at all")
    for _, bad in ipairs({ "990101", -1, 0, {}, true }) do assertNil(fdbLib.ItemVendors(bad)) end
    assertNil(fdbLib.ItemVendors(nil))
  end)
  local D = FDB.fixture()
  D.vend[I.blade] = { "x", {} }
  with({ data = D }, function() assertNil(fdbLib.ItemVendors(I.blade), "no entry is an id") end)
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" },
    { preset = "present", client = "retail" },
    { preset = "reshaped", full = "present", fullLoaded = true },
  }) do
    with(opts, function() assertNil(fdbLib.ItemVendors(I.blade), opts.preset) end)
  end
end)

test("foreverdb lookups: ItemVendors never reads drop, odrop, idrop or world", function()
  local reads, fullReads = {}, {}
  local D, F = poisoned(FDB.fixture(), reads), poisoned(FDB.fullFixture(), fullReads)
  withFull({ data = D, fullData = F }, function()
    assertEqual(table.concat(fdbLib.ItemVendors(I.ore).vendors, ","), list(I.vendor, I.trainer))
    assertEqual(table.concat(fdbLib.ItemVendors(I.blade).vendors, ","), list(I.vendor, I.trainer))
    assertNil(fdbLib.ItemVendors(I.fang))
    assertNil(next(reads), "no base drop table read")
    assertNil(next(fullReads), "no Full drop table read")
    fdbLib.ItemSources(I.ore)
    assertTrue((reads.drop or 0) > 0 and (fullReads.drop or 0) > 0, "the poison counts: ItemSources reads them")
  end)
end)

test("foreverdb lookups: ItemVendors answers a fresh table each call", function()
  with({}, function()
    local a = fdbLib.ItemVendors(I.blade)
    local b = fdbLib.ItemVendors(I.blade)
    assertTrue(a ~= b and a.vendors ~= b.vendors and a.vendorInfo ~= b.vendorInfo, "fresh tables")
    assertTrue(a.vendorInfo[1] ~= b.vendorInfo[1], "fresh entries")
    a.vendors[1], a.vendorInfo[1].price = 1, 1
    local c = fdbLib.ItemVendors(I.blade)
    assertEqual(c.vendors[1], I.vendor, "an edit reaches nothing"); assertEqual(c.vendorInfo[1].price, 1400)
    assertEqual(#fdbLib.ItemSources(I.blade).vendors, 2, "ItemSources unchanged")
  end)
end)

-- -- ItemSources' kinds and ItemSourceCounts (minor 10, LibKa0s#157) ------------------------------
--
-- Item Search builds an item's tabs one at a time: the open tab's rows through ItemSources(id,
-- { kinds = {...} }), which builds only the kinds asked, and every other tab's label count through
-- ItemSourceCounts(id), which counts each kind's usable entries and builds no row and sorts nothing.

local KINDS = { "creatures", "objects", "items", "vendors", "vendorInfo" }

--- One kind of an answer as a string: ids and chances, or a vendorInfo entry's fields.
local function kindText(t, kind)
  local rows = t[kind]
  if rows == nil then return "absent" end
  local out = {}
  for _, r in ipairs(rows) do
    if type(r) ~= "table" then
      out[#out + 1] = tostring(r)
    else
      out[#out + 1] = table.concat({ tostring(r.id), tostring(r.chance), tostring(r.limited),
        tostring(r.stock), tostring(r.restock), tostring(r.stack), tostring(r.price) }, "/")
    end
  end
  return "[" .. table.concat(out, ";") .. "]"
end

local SOURCE_ITEMS = { I.blade, I.ore, I.fang, I.tonic, I.relic, I.pebble, I.leather }

--- Each item's whole answer and its answer for each single kind and a pair, compared field by field.
local function assertKindsMatch(label)
  for _, item in ipairs(SOURCE_ITEMS) do
    local whole = fdbLib.ItemSources(item)
    for _, asked in ipairs({ { "creatures" }, { "objects" }, { "items" }, { "vendors" }, { "vendorInfo" },
        { "creatures", "vendorInfo" }, { "objects", "items", "vendors" } }) do
      local want = {}
      for _, k in ipairs(asked) do want[k] = true end
      local part = fdbLib.ItemSources(item, { kinds = asked })
      local tag = label .. " " .. item .. " " .. table.concat(asked, "+")
      local anyRow = false
      for _, k in ipairs(asked) do anyRow = anyRow or (whole and #whole[k] > 0) or false end
      if not whole or not (anyRow or whole.worldMinLevel) then
        assertNil(part, tag .. ": nothing of the asked kinds is nil")
      else
        for _, k in ipairs(KINDS) do
          assertEqual(kindText(part, k), want[k] and kindText(whole, k) or "absent", tag .. ": " .. k)
        end
        assertEqual(part.worldMinLevel, whole.worldMinLevel, tag .. ": worldMinLevel")
      end
    end
  end
end

test("foreverdb lookups: ItemSources builds only the asked kinds, each as the whole answer's", function()
  with({ full = "present" }, function() assertKindsMatch("base") end)
  withFull({}, function() assertKindsMatch("full") end)
end)

test("foreverdb lookups: ItemSources with no kinds is the whole answer, unchanged", function()
  withFull({}, function()
    for _, item in ipairs({ I.blade, I.ore }) do
      local whole = fdbLib.ItemSources(item)
      for _, opts in ipairs({ {}, { kinds = "creatures" }, { kinds = 7 }, "x", 5, true }) do
        local got = fdbLib.ItemSources(item, opts)
        for _, k in ipairs(KINDS) do assertEqual(kindText(got, k), kindText(whole, k), tostring(opts) .. " " .. k) end
        assertEqual(got.origin, whole.origin); assertEqual(got.worldMinLevel, whole.worldMinLevel)
      end
    end
  end)
end)

test("foreverdb lookups: ItemSources' kinds take a set, skip unknown names, and an empty list builds none", function()
  with({}, function()
    local set = fdbLib.ItemSources(I.blade, { kinds = { vendors = true, objects = true, items = false } })
    assertEqual(kindText(set, "vendors"), "[" .. I.vendor .. ";" .. I.trainer .. "]")
    assertEqual(kindText(set, "objects"), "[" .. I.crate .. "/1/nil/nil/nil/nil/nil]")
    assertEqual(kindText(set, "items"), "absent", "a false entry is not asked")
    local odd = fdbLib.ItemSources(I.blade, { kinds = { "creatures", "drops", 3, "creatures" } })
    assertEqual(#odd.creatures, 2, "an unknown name and a repeat change nothing")
    for _, k in ipairs({ "objects", "items", "vendors", "vendorInfo" }) do assertNil(odd[k], k) end
    local none = fdbLib.ItemSources(I.blade, { kinds = {} })
    for _, k in ipairs(KINDS) do assertNil(none[k], "empty: " .. k) end
    assertEqual(none.worldMinLevel, 8, "the world drop is always read")
    assertEqual(none.origin, "base")
    assertNil(fdbLib.ItemSources(I.fang, { kinds = {} }), "no kind asked and no world drop")
    assertNil(fdbLib.ItemSources(I.fang, { kinds = { "vendors", "objects" } }), "none of the asked kinds")
  end)
end)

test("foreverdb lookups: ItemSources' origin reads the asked kinds alone", function()
  withFull({}, function()
    assertEqual(fdbLib.ItemSources(I.ore, { kinds = { "vendors" } }).origin, "full", "Full's vend row")
    assertEqual(fdbLib.ItemSources(I.ore, { kinds = { "creatures" } }).origin, "full", "Full's drop row")
    local items = fdbLib.ItemSources(I.ore, { kinds = { "items", "creatures" } })
    assertEqual(items.origin, "full")
    assertEqual(fdbLib.ItemSources(I.blade, { kinds = { "creatures" } }).origin, "base", "Full has no blade row")
  end)
end)

--- `D` with the tables `names` taken out and every read of those names counted in `reads`.
local function hidden(D, names, reads)
  local kept = {}
  for _, name in ipairs(names) do kept[name], D[name] = D[name], nil end
  return setmetatable(D, { __index = function(_, k)
    if kept[k] ~= nil then reads[k] = (reads[k] or 0) + 1 end
    return nil
  end })
end

test("foreverdb lookups: ItemSources reads only the tables its asked kinds need", function()
  local ALL = { "drop", "odrop", "idrop", "vend", "vendx", "vp", "vlim" }
  local cases = {
    { kinds = { "creatures" }, reads = "drop" },
    { kinds = { "objects" }, reads = "odrop" },
    { kinds = { "items" }, reads = "idrop" },
    { kinds = { "vendors" }, reads = "vend" },
  }
  for _, c in ipairs(cases) do
    local reads, fullReads = {}, {}
    local D, F = hidden(FDB.fixture(), ALL, reads), hidden(FDB.fullFixture(), ALL, fullReads)
    withFull({ data = D, fullData = F }, function()
      fdbLib.ItemSources(I.blade, { kinds = c.kinds })
      fdbLib.ItemSources(I.ore, { kinds = c.kinds })
      for _, name in ipairs(ALL) do
        if name ~= c.reads then
          assertNil(reads[name], c.kinds[1] .. " reads no base " .. name)
          assertNil(fullReads[name], c.kinds[1] .. " reads no Full " .. name)
        end
      end
      assertTrue((reads[c.reads] or 0) > 0, c.kinds[1] .. " reads " .. c.reads)
    end)
  end
  local reads = {}
  with({ data = hidden(FDB.fixture(), { "drop", "odrop", "idrop" }, reads) }, function()
    local s = fdbLib.ItemSources(I.blade, { kinds = { "vendorInfo" } })
    assertEqual(#s.vendorInfo, 2, "vendorInfo alone"); assertNil(s.vendors, "vendors not asked")
    assertEqual(s.vendorInfo[1].stock, 2, "the vlim entry read")
    assertNil(next(reads), "vendorInfo reads no drop, odrop or idrop")
  end)
end)

--- Each kind's count against the whole answer's array length, for every fixture item.
local function assertCountsMatch(label)
  for _, item in ipairs(SOURCE_ITEMS) do
    local whole, n = fdbLib.ItemSources(item), fdbLib.ItemSourceCounts(item)
    if not whole then
      assertNil(n, label .. " " .. item .. ": nil exactly when ItemSources is")
    else
      for _, k in ipairs(KINDS) do assertEqual(n[k], #whole[k], label .. " " .. item .. ": " .. k) end
      assertEqual(n.worldMinLevel, whole.worldMinLevel, label .. " " .. item .. ": worldMinLevel")
      assertEqual(n.origin, whole.origin, label .. " " .. item .. ": origin")
    end
  end
end

test("foreverdb lookups: ItemSourceCounts counts each kind as ItemSources builds it", function()
  with({ full = "present" }, function() assertCountsMatch("base") end)
  withFull({}, function() assertCountsMatch("full") end)
  local D = FDB.fixture()
  D.drop[I.blade] = { I.gnoll, "high", "x", 100, I.kobold, 0, 0, 5, I.vendor }   -- bad ids, an odd tail
  D.vend[I.blade] = { I.vendor, "x", {}, I.trainer }
  with({ data = D }, function()
    assertCountsMatch("reshaped")
    local n = fdbLib.ItemSourceCounts(I.blade)
    assertEqual(n.creatures, 2, "the pairs with a bad id and the odd tail are not counted")
    assertEqual(n.vendors, 2); assertEqual(n.vendorInfo, 2)
  end)
end)

test("foreverdb lookups: ItemSourceCounts is nil with no source, a bad id or no database", function()
  with({}, function()
    assertNil(fdbLib.ItemSourceCounts(I.pebble), "no source at all")
    for _, bad in ipairs({ "990101", -1, 0, {}, true }) do assertNil(fdbLib.ItemSourceCounts(bad)) end
    assertNil(fdbLib.ItemSourceCounts(nil))
  end)
  for _, opts in ipairs({
    { preset = "missing" }, { preset = "loadfails" }, { preset = "reshaped" },
    { preset = "present", client = "retail" },
    { preset = "reshaped", full = "present", fullLoaded = true },
  }) do
    with(opts, function() assertNil(fdbLib.ItemSourceCounts(I.blade), tostring(opts.preset)) end)
  end
end)

test("foreverdb lookups: ItemSourceCounts builds no row, sorts nothing and reads no vendor entry", function()
  local reads = {}
  local D = hidden(FDB.fixture(), { "vendx", "vp", "vlim" }, reads)
  withFull({ data = D }, function()
    local sort, sorts = table.sort, 0
    table.sort = function(...) sorts = sorts + 1; return sort(...) end   -- luacheck: ignore 122
    local ok, err = pcall(function()
      for _, item in ipairs(SOURCE_ITEMS) do
        local n = fdbLib.ItemSourceCounts(item)
        for k, v in pairs(n or {}) do assertTrue(type(v) ~= "table", "no row table: " .. k) end
      end
    end)
    table.sort = sort   -- luacheck: ignore 122
    if not ok then error(err, 0) end
    assertEqual(sorts, 0, "no sort")
    assertNil(next(reads), "no vendx, vp or vlim read")
  end)
end)

-- -- how many corpses or opens a chance rests on (minor 12, LK-21, SearchMaster#21) ----------------

--- Every source row of `s` as `kind:id=chance/seen/looted`, `-` where a field is nil, and any key past
--- those named.
local function samples(s)
  local out = {}
  local function text(v) return v == nil and "-" or tostring(v) end
  for _, kind in ipairs({ "creatures", "objects", "items" }) do
    for _, r in ipairs(s[kind]) do
      local extra = ""
      for k in pairs(r) do
        if k ~= "id" and k ~= "chance" and k ~= "seen" and k ~= "looted" then extra = extra .. "+" .. k end
      end
      out[#out + 1] = ("%s:%d=%s/%s/%s%s"):format(kind, r.id, text(r.chance), text(r.seen), text(r.looted), extra)
    end
  end
  return table.concat(out, " ")
end

local function bladeSamples(gnoll, crate, coffer)
  return ("creatures:%d=0.25/%s creatures:%d=-/-/- objects:%d=1/%s items:%d=0.05/%s"):format(
    I.gnoll, gnoll, I.kobold, I.crate, crate, I.coffer, coffer)
end

test("foreverdb seen: ItemSources carries it on creatures, objects and items", function()
  with({}, function()
    local s = fdbLib.ItemSources(I.blade)
    assertEqual(samples(s), bladeSamples("1/4", "3/3", "1/20"))
    for _, v in ipairs(s.vendorInfo) do
      assertNil(v.seen, "a vendor row has no sample"); assertNil(v.looted)
    end
    local part = fdbLib.ItemSources(I.blade, { kinds = { "objects" } })
    assertEqual(part.objects[1].seen, 3); assertEqual(part.objects[1].looted, 3)
  end)
end)

test("foreverdb seen: Full's rows still read the base's sample", function()
  local F = FDB.fullFixture()
  F.drop[I.blade] = { I.gnoll, 5000, I.wanderer, 100 }
  with({ full = "present", fullLoaded = true, fullData = F }, function()
    local s = fdbLib.ItemSources(I.blade)
    assertEqual(s.origin, "full")
    assertEqual(s.creatures[1].chance, 0.5, "the chance is Full's own")
    assertEqual(s.creatures[1].seen, 1); assertEqual(s.creatures[1].looted, 4)
    assertNil(s.creatures[2].seen, "a creature only Full names has no sample")
    local rows, origin = fdbLib.DropsOf(I.gnoll)
    assertEqual(origin, "full")
    assertEqual(rows[1].id, I.blade); assertEqual(rows[1].seen, 1); assertEqual(rows[1].looted, 4)
  end)
end)

test("foreverdb seen: without either table no row has the keys", function()
  local D = FDB.fixture()
  D.seen, D.seenq = nil, nil
  with({ data = D }, function()
    assertEqual(samples(fdbLib.ItemSources(I.blade)), bladeSamples("-/-", "-/-", "-/-"))
    local rows, origin = fdbLib.DropsOf(I.gnoll)
    assertEqual(origin, "base")
    local want = {
      { id = I.fang, chance = 0.3, name = "Invented Fang", quality = 1 },
      { id = I.blade, chance = 0.25, name = "Fixture Blade", quality = 2 },
      { id = I.ore, chance = 0.1, name = "Invented Ore", quality = 1 },
    }
    assertEqual(#rows, #want)
    for i, w in ipairs(want) do
      for k, v in pairs(w) do assertEqual(rows[i][k], v, "row " .. i .. ": " .. k) end
      for k in pairs(rows[i]) do assertTrue(w[k] ~= nil, "row " .. i .. " has no " .. k) end
    end
  end)
end)
