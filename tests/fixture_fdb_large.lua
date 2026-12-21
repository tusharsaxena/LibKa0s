-- tests/fixture_fdb_large.lua -- a LARGE invented ForeverDB, generated in code, for the creature
-- index builds' offline perf scenarios (tests/perf.lua, LibKa0s#147) and the suite that pins the
-- generator (tests/test_fdb_large_fixture.lua).
--
-- WHY GENERATED. The kit's fake (tests/_kit/mock_foreverdb.lua) is a handful of rows, so a build over
-- it measures the shape of the cost and not its size. ForeverDB's base `drop` table holds some 185,000
-- pairs, and the creature lookups' reverse indexes (LibKa0s/ForeverDBCreatures.lua) scan it whole.
-- ForeverDB is GPL-3.0 and this repo is MIT, so not one row is copied: every id, name and rate below
-- is INVENTED by arithmetic, in id ranges no client uses (9,1xx,xxx creatures, 9,2xx,xxx items,
-- 9,3xx,xxx quests, 9,4xx,xxx objects). The generator is deterministic: the same scale gives the same
-- tables, row for row, on every machine, so the rows each index builds are an exact figure.
--
-- Usage:
--   local Large = dofile("tests/fixture_fdb_large.lua")
--   local data, expect = Large.build(scale)   -- scale 1 (the default) is the full size
--   FDB.install(mocks, { client = "forever", data = data })
--
-- `data` is the kit fixture (FDB.fixture()) with the nine tables the indexes read replaced whole:
-- `drop`, `skin`, `vend`, `qg`, `qe`, `qx`, `npc`, `quest` and, from LibKa0s#156, `item`. `expect` is
-- `{ [index] = rows }`, the `rows` IndexStatus() must report for each of the seven indexes, counted
-- here from what was emitted.

local Large = {}

local NPC_BASE, ITEM_BASE, QUEST_BASE, OBJ_BASE = 9100000, 9200000, 9300000, 9400000

-- The full size, per table. DROP_ITEMS * DROP_SOURCES is the drop index's pair count: 185,000.
Large.FULL = {
  npcs = 20000,
  dropItems = 37000, dropSources = 5,
  skinItems = 3000, skinSources = 4,
  vendItems = 6000, vendSources = 3,
  quests = 9000,
  items = 40000,   -- the item-name index's rows (LibKa0s#156); ids from ITEM_BASE, so every drop is named
}

-- Per-source strides: source j of item i is creature (i * 7 + j * STRIDE) mod npcs. Each stride
-- times the source count stays under the smallest creature count a scale may give (65), so the
-- sources of one item are distinct creatures and every pair is one row.
local DROP_STRIDE, SKIN_STRIDE, VEND_STRIDE = 13, 11, 17
local MIN_NPCS = 65

local function scaled(n, scale, floor)
  local v = math.floor(n * scale + 0.5)
  if v < (floor or 1) then v = floor or 1 end
  return v
end

--- `data, expect` for `scale` (default 1). See the header.
function Large.build(scale)
  scale = scale or 1
  local F = Large.FULL
  local npcs = scaled(F.npcs, scale, MIN_NPCS)
  local dropItems, skinItems = scaled(F.dropItems, scale), scaled(F.skinItems, scale)
  local vendItems, quests = scaled(F.vendItems, scale), scaled(F.quests, scale)
  local itemCount = scaled(F.items, scale)

  local FDB = dofile("tests/_kit/mock_foreverdb.lua")
  local D = FDB.fixture()
  local function npcOf(i, j, stride) return NPC_BASE + (i * 7 + j * stride) % npcs end

  D.npc = {}
  for n = 0, npcs - 1 do
    D.npc[NPC_BASE + n] = { ("Invented Creature %05d"):format(n), nil, 1 + n % 60, 1 + n % 60, n % 3 }
  end

  -- item: { name, quality, reqLevel, itemLevel, class, subclass, inventoryType, icon }.
  D.item = {}
  for n = 0, itemCount - 1 do
    D.item[ITEM_BASE + n] = { ("Invented Item %05d"):format(n), n % 5, n % 60, 1 + n % 60, 15, 0, 0, 9990000 }
  end

  -- drop / skin: flat pairs { npc, chancePer10000, ... }; every 17th rate is 0 (unknown).
  local function pairs_(items, sources, stride, base)
    local t = {}
    for i = 0, items - 1 do
      local list = {}
      for j = 0, sources - 1 do
        local k = i * sources + j
        list[#list + 1] = npcOf(i, j, stride)
        list[#list + 1] = (k % 17 == 0) and 0 or 1 + (k * 37) % 10000
      end
      t[base + i] = list
    end
    return t
  end
  D.drop = pairs_(dropItems, F.dropSources, DROP_STRIDE, ITEM_BASE)
  D.skin = pairs_(skinItems, F.skinSources, SKIN_STRIDE, ITEM_BASE + 500000)

  -- vend: { npc, ... } per item.
  D.vend = {}
  for i = 0, vendItems - 1 do
    local list = {}
    for j = 0, F.vendSources - 1 do list[#list + 1] = npcOf(i, j, VEND_STRIDE) end
    D.vend[ITEM_BASE + 700000 + i] = list
  end

  -- Quests: one giver and one ender each (every 5th giver an object as well, which the creature
  -- index skips), creature objectives on every 3rd, an item objective on every 2nd.
  D.quest, D.qg, D.qe, D.qx = {}, {}, {}, {}
  local kills = 0
  for q = 0, quests - 1 do
    local questID = QUEST_BASE + q
    D.quest[questID] = { ("Invented Errand %05d"):format(q), 1 + q % 60, q % 60 }
    local giver = NPC_BASE + (q * 5) % npcs
    local ender = NPC_BASE + (q * 5 + 1) % npcs
    D.qg[questID] = (q % 5 == 0) and { "c" .. giver, "o" .. (OBJ_BASE + q) } or { "c" .. giver }
    D.qe[questID] = { "c" .. ender }
    local r = { 0 }
    if q % 3 == 0 then
      local a = NPC_BASE + (q * 3) % npcs
      local b = NPC_BASE + (q * 3 + math.floor(npcs / 2)) % npcs
      r[8] = { a, b }
      kills = kills + 2
    end
    if q % 2 == 0 then r[10] = { ITEM_BASE + q % dropItems } end
    D.qx[questID] = r
  end

  local expect = {
    drops = dropItems * F.dropSources,
    skins = skinItems * F.skinSources,
    vendors = vendItems * F.vendSources,
    quests = quests * 2 + kills,
    npcNames = npcs,
    questTitles = quests,
    itemNames = itemCount,
  }
  return D, expect
end

return Large
