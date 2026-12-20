-- tests/test_foreverdb_search_topk.lua -- the name searches' bounded top-K and typing reuse
-- (PL-LK-X5, X-5 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md):
-- SearchItems (ForeverDB.lua) and SearchNPCs / SearchQuests (ForeverDBCreatures.lua, through the
-- shell's `matches`) keep only the `limit` best hits rather than sorting every hit, and a query that
-- holds the previous one (typing on) scans only the previous query's hits.
--
-- Every answer is pinned against a reference written here: every name scanned, every hit sorted by
-- the documented order (prefix matches first, then shorter names, then id), the first `limit` kept.
-- Every name is INVENTED by arithmetic (ForeverDB is GPL-3.0 and this repo is MIT).

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local FDB = dofile("tests/_kit/mock_foreverdb.lua")

local ITEM_BASE, NPC_BASE = 9600000, 9700000
local SYL = { "ka", "ro", "el", "mi", "ta", "ve", "on", "ru" }

--- An invented name for `n`: syllables picked by arithmetic, so names share prefixes and inner
--- runs and differ in length (2 to 5 syllables, a second word every third name).
local function inventedName(n)
  local parts, k = {}, n
  for _ = 1, 2 + n % 4 do
    parts[#parts + 1] = SYL[k % #SYL + 1]
    k = math.floor(k / #SYL) + n % 5
  end
  local word = table.concat(parts)
  word = word:sub(1, 1):upper() .. word:sub(2)
  if n % 3 == 0 then word = word .. " " .. SYL[n % 7 + 1] .. "ron" end
  return word
end

--- The kit fixture with `count` invented items and creatures replacing its own.
local function dataOf(count)
  local D = FDB.fixture()
  D.item, D.npc = {}, {}
  for n = 0, count - 1 do
    D.item[ITEM_BASE + n] = { inventedName(n), n % 5, n % 60, 1, 0, 0, 0, 9990000 + n }
    D.npc[NPC_BASE + n] = { inventedName(n + 7), nil, 1, 2, 0 }
  end
  return D
end

local function with(D, fn)
  local fake = FDB.install(mocks, { client = "forever", data = D, loaded = true })
  fdbLib.__reset()
  local ok, err = pcall(fn, fake)
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

--- The reference answer: every row of `rows` (id -> name) whose lower-cased name holds `q` (trimmed),
--- ordered prefix first, then shorter, then id; the first `limit` ids, comma-joined.
local function reference(rows, q, limit)
  q = q:match("^%s*(.-)%s*$"):lower()
  local hits = {}
  for rowID, r in pairs(rows) do
    local at = r[1]:lower():find(q, 1, true)
    if at then hits[#hits + 1] = { id = rowID, prefix = at == 1, len = #r[1] } end
  end
  table.sort(hits, function(a, b)
    if a.prefix ~= b.prefix then return a.prefix end
    if a.len ~= b.len then return a.len < b.len end
    return a.id < b.id
  end)
  local out = {}
  for i = 1, math.min(limit, #hits) do out[i] = tostring(hits[i].id) end
  return table.concat(out, ","), #hits
end

local function ids(rows)
  local out = {}
  for i, r in ipairs(rows) do out[i] = tostring(r.id) end
  return table.concat(out, ",")
end

-- A typing run, a backspace, a fresh word and a query holding the last at its front, not its end.
local QUERIES = { "ro", "ron", "ronk", "ro", "el", "elm", "kael", "vel", "ve", "mi ", "ta" }

test("foreverdb search: SearchItems answers the reference's top rows at every limit, typing on and back", function()
  local D = dataOf(900)
  with(D, function()
    for _, limit in ipairs({ 1, 7, 50 }) do
      for _, q in ipairs(QUERIES) do
        local want, total = reference(D.item, q, limit)
        assertEqual(ids(fdbLib.SearchItems(q, limit)), want, ("%q at limit %d (%d hits)"):format(q, limit, total))
      end
    end
  end)
end)

test("foreverdb search: SearchNPCs answers the reference's top rows, typing on and back", function()
  local D = dataOf(900)
  with(D, function()
    for _, limit in ipairs({ 3, 50 }) do
      for _, q in ipairs(QUERIES) do
        local want = reference(D.npc, q, limit)
        assertEqual(ids(fdbLib.SearchNPCs(q, limit)), want, ("%q at limit %d"):format(q, limit))
      end
    end
  end)
end)

test("foreverdb search: math.huge as the limit answers every match, in order", function()
  local D = dataOf(400)
  with(D, function()
    local want, total = reference(D.item, "ro", math.huge)
    assertTrue(total > 50, "more hits than the default limit")
    local got = fdbLib.SearchItems("ro", math.huge)
    assertEqual(#got, total)
    assertEqual(ids(got), want)
    assertEqual(#fdbLib.SearchItems("ro"), 50, "the default limit is still 50")
  end)
end)

test("foreverdb search: a query holding the last one scans only the last one's hits", function()
  local D = dataOf(2000)
  with(D, function()
    local find, calls = string.find, 0
    local function counting(...) calls = calls + 1; return find(...) end
    local function scanned(q)
      calls = 0
      string.find = counting   -- luacheck: ignore 122
      local ok, rows = pcall(fdbLib.SearchItems, q, 10)
      string.find = find   -- luacheck: ignore 122
      if not ok then error(rows, 0) end
      return calls, rows
    end
    fdbLib.SearchItems("zz")                          -- the name index built outside the count
    local first = scanned("ro")
    assertTrue(first >= 2000, "a fresh query scans every name (" .. first .. ")")
    local _, hits = reference(D.item, "ro", 1)
    local typed = scanned("ron")
    assertTrue(typed <= hits + 4, ("typing on scans the last hits: %d calls, %d hits"):format(typed, hits))
    local back = scanned("ro")
    assertTrue(back >= 2000, "a shorter query scans every name again (" .. back .. ")")
  end)
end)

test("foreverdb search: a swapped database forgets the last query's hits", function()
  local A, B = dataOf(300), dataOf(300)
  for n = 0, 299 do B.item[ITEM_BASE + n][1] = "Ronk " .. inventedName(n + 11) end
  with(A, function()
    fdbLib.SearchItems("ro")
    mocks.ForeverDB = B
    assertEqual(ids(fdbLib.SearchItems("ronk", 20)), (reference(B.item, "ronk", 20)), "B's answer, not a filter of A's hits")
  end)
end)

--- Remove the rows of the first `n` ids of `rows`' top answer for `q` (the table the index was built
--- over keeps the index, so the removed ids stay in it and answer no row).
local function dropTop(rows, q, n)
  local top = reference(rows, q, n)
  for idText in top:gmatch("%d+") do rows[tonumber(idText)] = nil end
end

test("foreverdb search: a kept hit whose row is gone is refilled from the next hits (PL-LK-R2)", function()
  local D = dataOf(900)
  with(D, function()
    fdbLib.SearchItems("ro", 5)                       -- the name index built over D.item
    dropTop(D.item, "ro", 3)
    -- red under PL-LK-X5's top-K alone: the 5 kept hits held the 3 gone rows, so it answered 2
    local got = fdbLib.SearchItems("ro", 5)
    assertEqual(#got, 5, "five rows, though three of the five best are gone")
    assertEqual(ids(got), (reference(D.item, "ro", 5)))
    fdbLib.SearchNPCs("ro", 5)
    dropTop(D.npc, "ro", 3)
    got = fdbLib.SearchNPCs("ro", 5)
    assertEqual(#got, 5, "SearchNPCs refills too")
    assertEqual(ids(got), (reference(D.npc, "ro", 5)))
  end)
end)
