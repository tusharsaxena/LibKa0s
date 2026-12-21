-- tests/perf.lua -- LibKa0s's offline perf scenarios (performance-§9, LibKa0s#147). OUTSIDE the green
-- gate: timings are for orientation within one run, never across machines. The kit's runner
-- (tests/_kit/run-automated-tests.sh) runs it as the `perf` suite whenever this file exists.
-- Run: lua tests/perf.lua [--out path.json] [--label text]
--
-- WHAT IT MEASURES. LibKa0s-ForeverDB-1.0's creature reverse indexes (LibKa0s/ForeverDBCreatures.lua):
-- the seven builds PrepareIndexes() makes in one go (the item-name index among them from LibKa0s#156),
-- and the same builds PrepareIndexesStep() makes a budget at a time, and the item-name index alone
-- rebuilt a step at a time (`itemNamesStep`, LibKa0s#156), over a LARGE invented database generated in code (tests/fixture_fdb_large.lua:
-- 185,000 drop pairs, ForeverDB's base order of size; no row is ForeverDB's, which is GPL-3.0). These
-- are the library's own hot path: no host can bracket the builds from outside, and every consumer that
-- reads a creature lookup (Item Search's NPC Search, TradeCraft through LibKa0s#144) pays them once a
-- session. And LibKa0s-Verdict-1.0's gear judge through the Pawn adapter (LibKa0s#152), whose rows
-- and failures are described where they are built, below. And LibKa0s-IconBrowser-1.0's browser over
-- a large invented icon list (X-10 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS,
-- PL-LK-X2): its first open, the Game icons tab, and a burst of keys in its search box, as `budget:`
-- lines through the kit's perf_budget.lua (described where they run, below). And LibKa0s-Options-1.0's
-- tab switch over a large invented page, built and re-shown (PL-LK-X1, X-1), as `budget:` lines too.
-- And LibKa0s-Skin-1.0's repaint over a large recorded set, shown and hidden, and the Feed preview
-- row's repaint (PL-LK-X3, X-3), as `budget:` lines. And LibKa0s-Widgets-1.0's virtual list over
-- 10,000 invented rows, opened, scrolled and resized (PL-LK-X6, X-6), as `budget:` lines. And
-- LibKa0s-Options-1.0's font preload, a first show and the stepped pass (PL-LK-X7, X-7), the same.
-- And the skin picker's first open, its warm, its list's first open and a later show (PL-LK-X8, X-8).
-- And LibKa0s-DebugLog-1.0's long report, its call and its stepped fill (PL-LK-X9, X-9).
-- And LibKa0s-Options-1.0's structural sweep, a page on screen and a hidden one (PL-LK-X13).
-- And LibKa0s-ForeverDB-1.0's ItemSources of a 300-source item, whole, one kind and counted
-- (LibKa0s#157, IR-LK-157), as `budget:` lines.
-- And LibKa0s-Recipes-1.0's index build over invented recipes: the data file's builder alone,
-- the build in one go and the stepped build (LibKa0s#158, IR-LK-158), as `budget:` lines.
-- And LibKa0s-Export-1.0's stepped export job over 20,000 invented rows: the job made, csv and plain
-- text run to the end (LibKa0s#159, IR-LK-159), as `budget:` lines.
-- And LibKa0s-Options-1.0's kept bodies across a profile and a rail switch, and a first visit drawn
-- above the fold with the rest stepped (LibKa0s#160, IR-LK-160), as `budget:` lines.
--
-- THE TABLE. One row a scenario, the shape the kit's runner reads (a name, an iteration count, then
-- numbers only):
--   ms/iter     wall clock (os.clock) per iteration, the collector running;
--   rows/iter   the rows the build reports (IndexStatus), per iteration;
--   bytes/iter  bytes ONE iteration allocates, gross, measured once with the collector stopped, so
--               the collector's pace cannot move it: deterministic for one Lua and one fixture;
--   steps/iter  the steps a build took (1 for a build in one go);
--   maxstep_ms  the largest single step (for a build in one go, the build itself).
-- `index.<name>` rows are each index's own build, read off IndexStatus() after the gross run: its ms
-- (debugprofilestop, faked here on os.clock), its rows, its heap growth in bytes.
--
-- WHAT FAILS THE RUN (exit 1, after the table and the JSON are written):
--   * ROWS: any scenario or index whose rows differ from the generator's own count (an exact figure,
--     since the fixture is deterministic). A changed figure is a changed build, not noise.
--   * BYTES: any scenario or index over its ceiling in CEILINGS below.
--   * STEP: a stepped build whose largest step ran past twice the 5 ms step budget (the owner's frame
--     budget of 2026-12-19; the factor is Item Search's, `npcIndexStep`). Wall clock varies by
--     machine, so the factor is the slack; the ms is printed for orientation.
--   * BUDGET: an IconBrowser, Options, skin picker, Skin, Feed, virtual list, item sources, recipes, export or report `budget:` check over its ms (at the
--     kit's factor), its bytes, or its exact search, widget, primitive, row, bind, frame, face or line count
--     (perf_budget.lua's lines, below the table).
-- Raise a ceiling only with its reason in a comment beside it, never bare.

local Loader     = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local FDB        = dofile("tests/_kit/mock_foreverdb.lua")
local Large      = dofile("tests/fixture_fdb_large.lua")

local opts = { out = nil, label = "offline" }
do
  local i = 1
  while arg and arg[i] do
    if arg[i] == "--out" then opts.out = arg[i + 1]; i = i + 2
    elseif arg[i] == "--label" then opts.label = arg[i + 1] or opts.label; i = i + 2
    else
      io.stderr:write("usage: lua tests/perf.lua [--out path] [--label text]\n")
      os.exit(2)
    end
  end
end

local mocks = buildMocks()
Loader.loadAll(Loader.libKa0sFiles("LibKa0s"), nil, mocks)
local lib = mocks.LibStub("LibKa0s-ForeverDB-1.0")

local STEP_BUDGET = 5      -- ms: one step of stepped work (owner's budgets, 2026-12-19)
local STEP_FACTOR = 2      -- a step past STEP_BUDGET * STEP_FACTOR fails the run
local INDEXES = { "itemNames", "drops", "skins", "vendors", "quests", "npcNames", "questTitles" }

local data, expect = Large.build(1)
local total = 0
for _, name in ipairs(INDEXES) do total = total + expect[name] end
FDB.install(mocks, { client = "forever", data = data, loaded = true })
mocks.debugprofilestop = function() return os.clock() * 1000 end

local function fail(msg) io.stderr:write("perf: " .. msg .. "\n"); os.exit(1) end

--- The bytes one call of `fn` allocates, gross, with the collector stopped.
local function grossOf(fn)
  collectgarbage("collect")
  collectgarbage("stop")
  local kb0 = collectgarbage("count")
  fn()
  local bytes = (collectgarbage("count") - kb0) * 1024
  collectgarbage("restart")
  collectgarbage("collect")
  return bytes
end

--- The sum of the rows IndexStatus() reports, every index built and current, or a failure.
local function builtRows()
  local s, overall = lib.IndexStatus()
  local n = 0
  for _, name in ipairs(INDEXES) do
    if not (s[name].built and s[name].current) then fail(name .. " was not built") end
    n = n + s[name].rows
  end
  if overall.pending then fail("an index is still pending after the build") end
  return n, s
end

-- One synchronous build, from nothing: the shell's session state and the creature indexes forgotten.
local function buildOnce()
  lib.__reset()
  local ok, reason = lib.PrepareIndexes()
  if not ok then fail("PrepareIndexes answered " .. tostring(reason)) end
end

-- One stepped build, from nothing: `steps, largest ms`.
local function stepOnce()
  lib.__reset()
  local steps, largest = 0, 0
  local done = false
  while not done do
    local t0 = os.clock()
    local reason
    done, reason = lib.PrepareIndexesStep(STEP_BUDGET)
    local ms = (os.clock() - t0) * 1000
    steps = steps + 1
    if ms > largest then largest = ms end
    if not done and reason ~= "pending" then fail("PrepareIndexesStep answered " .. tostring(reason)) end
    if steps > 1000000 then fail("the stepped build never finished") end
  end
  return steps, largest
end

local rows = {}

-- prepareIndexes: the seven builds in one go.
do
  local iters = 3
  local bytes = grossOf(buildOnce)
  local _, status = builtRows()
  local t0, maxMs = os.clock(), 0
  for _ = 1, iters do
    collectgarbage("collect")
    local t1 = os.clock()
    buildOnce()
    local ms = (os.clock() - t1) * 1000
    if ms > maxMs then maxMs = ms end
  end
  local ms = (os.clock() - t0) * 1000 / iters
  rows[#rows + 1] = { name = "prepareIndexes", iters = iters, ms = ms, rows = builtRows(), bytes = bytes,
    steps = 1, maxstep = maxMs }
  for _, name in ipairs(INDEXES) do
    local e = status[name]
    rows[#rows + 1] = { name = "index." .. name, iters = 1, ms = e.ms or 0, rows = e.rows,
      bytes = (e.kb or 0) * 1024, steps = e.steps or 1, maxstep = e.ms or 0, expect = expect[name] }
  end
end

-- prepareIndexesStep: the same builds a STEP_BUDGET at a time, as a session makes them.
local largestStep
do
  local iters = 3
  local bytes = grossOf(function() stepOnce() end)
  local t0, steps, largest = os.clock(), 0, 0
  for _ = 1, iters do
    collectgarbage("collect")   -- each build from the heap a session has: one index set, not four
    local n, big = stepOnce()
    steps = steps + n
    if big > largest then largest = big end
  end
  local ms = (os.clock() - t0) * 1000 / iters
  largestStep = largest
  rows[#rows + 1] = { name = "prepareIndexesStep", iters = iters, ms = ms, rows = builtRows(), bytes = bytes,
    steps = steps / iters, maxstep = largest }
end

-- itemNamesStep (LibKa0s#156): the item-name index alone, a STEP_BUDGET at a time, the way a host's
-- stepper rebuilds it once the `item` table is swapped: every other index built first, then a fresh
-- copy of `item` makes `itemNames` the only stale index. Item Search's own build of it was some 45 ms in
-- one frame; its largest step joins the STEP check below.
local itemNamesLargest
do
  local iters = 3
  local function restep()
    lib.__reset()
    local ok, reason = lib.PrepareIndexes()
    if not ok then fail("PrepareIndexes answered " .. tostring(reason)) end
    local fresh = {}
    for k, v in pairs(data.item) do fresh[k] = v end
    data.item = fresh
    if lib.IndexReady("itemNames") then fail("itemNames still reads as built after the swap") end
  end
  local function stepItems()
    local steps, largest, done = 0, 0, false
    while not done do
      local t0 = os.clock()
      local reason
      done, reason = lib.PrepareIndexesStep(STEP_BUDGET)
      local ms = (os.clock() - t0) * 1000
      steps = steps + 1
      if ms > largest then largest = ms end
      if not done and reason ~= "pending" then fail("PrepareIndexesStep answered " .. tostring(reason)) end
      if steps > 1000000 then fail("the stepped item-name build never finished") end
    end
    if not lib.IndexStatus().itemNames.current then fail("itemNames is not current after its steps") end
    return steps, largest
  end
  restep()
  local bytes = grossOf(function() stepItems() end)
  local t0, steps, largest = 0, 0, 0
  for _ = 1, iters do
    restep()
    collectgarbage("collect")
    local t1 = os.clock()
    local n, big = stepItems()
    t0 = t0 + (os.clock() - t1)
    steps = steps + n
    if big > largest then largest = big end
  end
  itemNamesLargest = largest
  if largest > largestStep then largestStep = largest end
  rows[#rows + 1] = { name = "itemNamesStep", iters = iters, ms = t0 * 1000 / iters,
    rows = lib.IndexStatus().itemNames.rows, bytes = bytes, steps = steps / iters, maxstep = largest,
    expect = expect.itemNames }
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Verdict-1.0's gear judge through the Pawn adapter (LibKa0s#152)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES. v:JudgeFacts over VERDICT_DROPS invented gear drops for a WoW Forever Hunter
-- wearing a full set, scored through the Pawn adapter, the way Item Search's creature window
-- judges a loot table's badges (one snapshot, one drop after another, no host memo). Pawn is a
-- stand-in whose PawnGetItemData, PawnGetSingleValueFromItem and PawnIsItemAnUpgrade each burn a
-- fixed amount of work (PAWN_COST loop turns) and count their calls, split by whether the link is
-- one you wear or own (the baseline) or the drop. Every pass reads a fresh snapshot first
-- (RefreshGear), so a pass starts as a creature window does after any gear change.
--
-- THE ROWS (the table's columns, read for these rows):
--   iters       judged items (VERDICT_DROPS a pass, VERDICT_PASSES passes);
--   ms/iter     wall clock per judged item;
--   rows/iter   verdicts per judged item that were not "unknown" (1: every drop is judged);
--   bytes/iter  bytes one judged item allocates, gross, the collector stopped (one pass / drops);
--   steps/iter  Pawn calls per judged item (all three functions, drop and baseline together);
--   maxstep_ms  the largest single judgment.
-- `verdict.judgeGear` is your top talent tree's scale; `verdict.judgeGear.noTree` is a tie in the
-- trees, where each drop is valued on every class scale and the best kept (bestOfClass).
-- Below the table, the `evaluate` perf note's split per judged item (the host's perf.Note keys),
-- and the baseline's Pawn calls per judged item after the first.
--
-- WHAT FAILS THE RUN: a verdict other than the reference's; a byte ceiling; and BASELINE CALLS: the
-- Pawn calls made for worn or owned items, per judged item after a pass's first, over
-- VERDICT_WORN_CEILING (scores of what you wear are kept per snapshot and scale, LibKa0s#152).

_G.LK_TEST = _G.LK_TEST or { loader = Loader }
local FC = dofile("tests/fixture_verdict_client.lua")

local VERDICT_DROPS, VERDICT_PASSES = 50, 4
-- Baseline Pawn calls per judged item after a pass's first. Measured by LibKa0s#152 (2026-12-19):
-- 2.000 before (every drop valued its slot's worn item again), 0.531 after (each of the 13 worn or
-- owned items a pass compares with is valued once, on the first drop for its slot: 26 calls over 49
-- items). A longer list tends to 0; a figure near 2 is the per-drop re-scoring back.
local VERDICT_WORN_CEILING = 0.75
local PAWN_COST = 20000            -- loop turns a stand-in Pawn call burns (orientation only)
local AGI = "ITEM_MOD_AGILITY_SHORT"

-- The worn set: { slot, equipLoc, classID, subClassID }. Mail is the Hunter's armor from 40.
local WORN = {
  { 1, "INVTYPE_HEAD", 4, 3 }, { 2, "INVTYPE_NECK", 4, 0 }, { 3, "INVTYPE_SHOULDER", 4, 3 },
  { 5, "INVTYPE_CHEST", 4, 3 }, { 6, "INVTYPE_WAIST", 4, 3 }, { 7, "INVTYPE_LEGS", 4, 3 },
  { 8, "INVTYPE_FEET", 4, 3 }, { 9, "INVTYPE_WRIST", 4, 3 }, { 10, "INVTYPE_HAND", 4, 3 },
  { 11, "INVTYPE_FINGER", 4, 0 }, { 12, "INVTYPE_FINGER", 4, 0 }, { 13, "INVTYPE_TRINKET", 4, 0 },
  { 14, "INVTYPE_TRINKET", 4, 0 }, { 15, "INVTYPE_CLOAK", 4, 1 }, { 16, "INVTYPE_2HWEAPON", 2, 6 },
  { 18, "INVTYPE_RANGED", 2, 2 },
}

local function burn()
  local x = 0
  for i = 1, PAWN_COST do x = x + i % 7 end
  return x
end

-- A world: the Hunter, the worn set (ids 9500001+), a few bag items, the drops (ids 9510001+), and
-- the costed Pawn. `tie` seeds equal trees (no top tree).
local function verdictWorld(tie)
  local count = { drop = 0, base = 0 }
  local baseLinks, drops = {}, {}
  local W = FC.new{ client = "forever", host = { perf = { on = true } }, seed = function(m)
    m.__context.class, m.__context.classToken, m.__context.level = "Hunter", "HUNTER", 60
    m.seedTalents(1485, tie and { { name = "Beast Mastery", spent = 10 }, { name = "Marksmanship", spent = 10 },
      { name = "Survival", spent = 0 } } or { { name = "Beast Mastery", spent = 5 },
      { name = "Marksmanship", spent = 31 }, { name = "Survival", spent = 15 } })
    for i, w in ipairs(WORN) do
      local link = m.addItem(FC.link(9500000 + i), FC.def(w[2], 60, w[3], w[4], { stats = { [AGI] = 20 + i } }))
      m.inventory.player[w[1]] = link
      baseLinks[link] = true
    end
    m.bags[0] = { size = 16 }
    for i = 1, 4 do
      local w = WORN[i * 3]
      local link = m.addItem(FC.link(9505000 + i), FC.def(w[2], 58, w[3], w[4], { stats = { [AGI] = 30 } }))
      m.bags[0][i] = link
      baseLinks[link] = true
    end
    for i = 1, VERDICT_DROPS do
      local w = WORN[(i - 1) % #WORN + 1]
      drops[i] = m.addItem(FC.link(9510000 + i), FC.def(w[2], 55 + (i * 7) % 12, w[3], w[4],
        { stats = { [AGI] = 10 + (i * 13) % 40 } }))
    end
    local scales = {}
    for i = 1, 3 do scales["HUNTER" .. i] = { ClassID = 3, SpecID = i, Provider = "Classic", ProviderActive = true } end
    local function tally(link)
      burn()
      if baseLinks[link] then count.base = count.base + 1 else count.drop = count.drop + 1 end
    end
    m.PawnIsReady = function() return true end
    m.PawnCommon = { Scales = scales }
    m.PawnIsScaleVisible = function(name) return scales[name] ~= nil end
    m.PawnGetItemData = function(link) tally(link); return { link = link } end
    m.PawnIsItemAnUpgrade = function(item) tally(item.link); return {} end
    m.PawnFindScaleForSpec = function(classID, specID)
      for name, s in pairs(scales) do
        if s.ClassID == classID and s.SpecID == specID then return name end
      end
    end
    m.PawnGetSingleValueFromItem = function(item, scale)
      tally(item.link)
      local id = tonumber(item.link:match("item:(%d+)")) or 0
      return 50 + (id * 31 + #scale * 17) % 97
    end
  end }
  W.config = { scorer = "pawn", compareOwned = true }
  local notes = {}
  W.host.perf.Note = function(key, ms) notes[key] = (notes[key] or 0) + ms end
  W.m.debugprofilestop = function() return os.clock() * 1000 end
  local facts = {}
  for i, link in ipairs(drops) do facts[i] = W.v:Facts(link) end
  return { W = W, facts = facts, count = count, notes = notes }
end

-- One pass over the drops on a fresh snapshot: the verdicts, and per item its ms and base calls.
local function judgePass(world)
  world.W.v:RefreshGear("perf", true)
  local out, ms, base = {}, {}, {}
  for i, f in ipairs(world.facts) do
    local b0, t0 = world.count.base, os.clock()
    local me = world.W.v:JudgeFacts(f)
    ms[i] = (os.clock() - t0) * 1000
    base[i] = world.count.base - b0
    out[i] = me.verdict .. ":" .. tostring(me.scoreDelta)
  end
  return out, ms, base
end

local verdictSplit, verdictWorn = {}, {}
local function verdictScenario(name, tie)
  local world = verdictWorld(tie)
  local reference = judgePass(world)          -- warms the facts; its verdicts are the reference
  local bytes = grossOf(function() judgePass(world) end) / VERDICT_DROPS
  for k in pairs(world.notes) do world.notes[k] = nil end
  local c0 = world.count.drop + world.count.base
  local sumMs, maxMs, known, after, afterN = 0, 0, 0, 0, 0
  for _ = 1, VERDICT_PASSES do
    collectgarbage("collect")
    local verdicts, ms, base = judgePass(world)
    for i = 1, VERDICT_DROPS do
      if verdicts[i] ~= reference[i] then fail(("%s: drop %d judged %s, then %s"):format(name, i, reference[i], verdicts[i])) end
      if not verdicts[i]:match("^unknown") then known = known + 1 end
      sumMs = sumMs + ms[i]
      if ms[i] > maxMs then maxMs = ms[i] end
      if i > 1 then after, afterN = after + base[i], afterN + 1 end
    end
  end
  local n = VERDICT_DROPS * VERDICT_PASSES
  rows[#rows + 1] = { name = name, iters = n, ms = sumMs / n, rows = known / n, bytes = bytes,
    steps = (world.count.drop + world.count.base - c0) / n, maxstep = maxMs, expect = 1 }
  local split = {}
  for k, v in pairs(world.notes) do split[#split + 1] = { k, v / n } end
  table.sort(split, function(a, b) return a[1] < b[1] end)
  verdictSplit[#verdictSplit + 1] = { name = name, split = split }
  verdictWorn[#verdictWorn + 1] = { name = name, perItem = after / afterN }
end

verdictScenario("verdict.judgeGear", false)
verdictScenario("verdict.judgeGear.noTree", true)

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-IconBrowser-1.0's browser (PL-LK-X2, X-10 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, through the kit's frame-budget helper (testkit/perf_budget.lua), one `budget:`
-- line a check, over a fresh browser on tests/fixture_icon_browser.lua's bench with ICON_COUNT
-- invented game icon ids (the client's macro lists hold tens of thousands; none of these is one):
--   iconBrowser.firstOpen    the first Open after a build: the window, the toolbar, the search box,
--                            the grid, on the first tab (an `open`, 50 ms). `frames` counts the
--                            frames CreateFrame made.
--   iconBrowser.gameTab      the Game icons tab shown the first time: its list read and drawn, and
--                            the search text warm armed, not run (a `transition`, 16 ms).
--   iconBrowser.searchWarm   the search text warm the tab arms (Sources.WarmSearch), run a 5 ms step
--                            at a time to the end, as LibKa0s-Stepper-1.0 runs it (a `step`).
--   iconBrowser.searchBurst  SEARCH_KEYS keys typed into the search box once the warm is done, then
--                            the box's debounce runs out (a `repaint`, 16 ms). `searches` is
--                            Sources.Search's calls: one for the burst, exactly.
--   iconBrowser.searchPerKey the same keys applied one SetSearch a key, what minor 5's box did, for
--                            the before figure (a `repaint`; its `searches` is one a key).
-- The ms is wall clock on a mock client, judged at the kit's factor; the frame, step and search
-- counts are exact. Byte ceilings: PL-LK-X2's figures (2026-12-19, the same to the byte over three
-- runs) plus some 10%; the warm's steps, 6 or 7 at 5 ms (where a step ends follows the clock), 12.
-- Measured at PL-LK-X2 on the same bench before the warm (one run, orientation): the first search's
-- burst built every icon's text in its own frame, 32-34 ms and 3.9 MB, and minor 5's box, a search a
-- key, 42-45 ms and 5.7 MB for the four keys.

local PB = dofile("tests/_kit/perf_budget.lua")
local FIB = dofile("tests/fixture_icon_browser.lua")
local ICON_COUNT, ICON_ITEMS, SEARCH_KEYS = 40000, 10000, { "7", "71", "712", "7123" }
local IB_CEILINGS = {
  firstOpen = 1670000, gameTab = 8270000, searchWarm = 4300000, searchBurst = 18100, searchPerKey = 1970000,
}

--- A fresh client and an unopened browser with ICON_COUNT game icons, and the counters' reads.
local function iconBench()
  local m, IB, helpers = FIB.env()
  -- Both kinds answer, as both do in the client: a kind that answers none leaves the merged list
  -- unkept, so every fill would build it again and every search would start cold.
  FIB.spells(m, FIB.range(7000000, ICON_COUNT - ICON_ITEMS), FIB.range(8000000, ICON_ITEMS))
  m.debugprofilestop = function() return os.clock() * 1000 end
  local made, create = 0, m.CreateFrame
  m.CreateFrame = function(...) made = made + 1; return create(...) end
  local Src = IB.Sources
  local searches, search = 0, Src.Search
  Src.Search = function(...) searches = searches + 1; return search(...) end
  local B = FIB.browserOf(m, IB, helpers)
  local req = { owner = "perf", onChoose = function() end }
  return { m = m, B = B, Src = Src, req = req, frames = function() return made end,
    searches = function() return searches end }
end

local IBB = PB.new()   -- every `budget:` check in this file, the icon browser's and the settings tabs'
do
  local bench
  local function count(name) return function() return bench and bench[name]() or 0 end end
  local function onGame()
    bench = iconBench()
    bench.B:Open(bench.req)
    bench.B:SetTab("game")
  end
  local function warmed()
    onGame()
    local B = bench.B
    local n = 0
    while not bench.Src.WarmSearch(B.all, B.byKey.game, 5) do
      n = n + 1
      if n > 10000 then fail("the search text warm never finished") end
    end
  end
  IBB:open("iconBrowser.firstOpen", function() bench.B:Open(bench.req) end, {
    iters = 3, setup = function() bench = iconBench() end, counters = { frames = count("frames") },
    ceilings = { bytes = IB_CEILINGS.firstOpen } })
  IBB:transition("iconBrowser.gameTab", function() bench.B:SetTab("game") end, {
    iters = 3, setup = function() bench = iconBench(); bench.B:Open(bench.req) end,
    ceilings = { bytes = IB_CEILINGS.gameTab } })
  IBB:stepped("iconBrowser.searchWarm", function(budget)
    return bench.Src.WarmSearch(bench.B.all, bench.B.byKey.game, budget)
  end, { start = onGame, ceilings = { bytes = IB_CEILINGS.searchWarm, steps = 12 } })
  IBB:repaint("iconBrowser.searchBurst", function()
    local box = bench.B:Widgets().search
    for _, t in ipairs(SEARCH_KEYS) do FIB.typeIn(box, t) end
    bench.m.__fireTimers()
    if bench.B:State().search ~= SEARCH_KEYS[#SEARCH_KEYS] then fail("the burst's search did not land") end
  end, { iters = 3, setup = warmed, counters = { searches = count("searches") },
    exact = { searches = 1 }, ceilings = { bytes = IB_CEILINGS.searchBurst } })
  IBB:repaint("iconBrowser.searchPerKey", function()
    for _, t in ipairs(SEARCH_KEYS) do bench.B:SetSearch(t) end
  end, { iters = 3, setup = warmed, counters = { searches = count("searches") },
    exact = { searches = #SEARCH_KEYS }, ceilings = { bytes = IB_CEILINGS.searchPerKey } })
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Options-1.0's tab switch (PL-LK-X1, X-1 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines (transitions, 16 ms), over an invented tabbed page with the
-- audit's largest tab: OPT_ROWS rows in "Bar" (AuraMaster's Spell categories tab drew 192 widgets,
-- AbsorbTracker's Bar tab some 538 KB a switch), and smaller "Size" and "Text" tabs. Rows cycle
-- through a checkbox, a slider, a dropdown and a color swatch, a subsection every twelve rows.
--   options.tabBuild      a click onto Bar with no keep: ClearScroll and the full render, what
--                         minor 3 did on every click (the before figure). `widgets` counts AceGUI
--                         Create calls.
--   options.tabBuildKeep  the same first visit with `opts.keep`: the build plus its record.
--   options.tabReshow     with `opts.keep`, a click back onto the kept Bar: no widget made
--                         (exactly 0), its refreshers run once, one DoLayout.
-- Mock AceGUI widgets cost a fraction of the client's (the audit's S-5), so the widget count is the
-- figure to read: the client pays per widget built, and a re-show builds none.
-- Measured at PL-LK-X1 (2026-12-20, one machine; the bytes and widgets the same over four runs):
--   tabBuild      4.9-5.3 ms   4,094,551 bytes   428 widgets
--   tabBuildKeep  5.3-6.5 ms   4,267,480 bytes   428 widgets   (the record: the body's lists, and
--                                                               the Size body kept on the way)
--   tabReshow     0.75-0.9 ms    100,624 bytes     0 widgets
-- The byte ceilings are those figures plus some 10%; the widget counts are exact.

local OPT_ROWS = 190
local OPT_WIDGETS = 428   -- what the flow engine builds for Bar's OPT_ROWS rows; a change is a changed build
local OPT_CEILINGS = { tabBuild = 4510000, tabBuildKeep = 4700000, tabReshow = 111000 }

local function optionsBench()
  local Opt = mocks.LibStub("LibKa0s-Options-1.0")
  local ace = mocks.__libs["AceGUI-3.0"]
  local schema, store = {}, {}
  local kinds = { "bool", "number", "string", "color" }
  local function add(group, n)
    for i = 1, n do
      local kind = kinds[(i - 1) % 4 + 1]
      local row = { path = group .. i, page = "big", group = group, order = i, type = kind,
        label = group .. " row " .. i, subgroup = "Block " .. math.floor((i - 1) / 12 + 1) }
      if kind == "number" then row.min, row.max, row.step, row.default = 0, 100, 1, 50
      elseif kind == "string" then row.values, row.default = { A = "A", B = "B", C = "C" }, "A"
      elseif kind == "color" then row.default = { r = 1, g = 1, b = 1, a = 1 }
      else row.default = false end
      schema[#schema + 1] = row
      store[row.path] = row.default
    end
  end
  add("Size", 30); add("Bar", OPT_ROWS); add("Text", 60)
  local O = Opt:New({
    parentTitle = "Perf", mainPanelName = "PerfOptionsMain", print = function() end,
    get = function(path) return store[path] end, set = function(path, v) store[path] = v end,
    applyDefault = function(row) store[row.path] = row.default end,
    findRow = function() return nil end, allRows = function() return schema end,
    rowsForPage = function(pageKey)
      local out = {}
      for _, r in ipairs(schema) do if r.page == pageKey then out[#out + 1] = r end end
      return out
    end,
  })
  local seq = 0
  local function page(keep)
    seq = seq + 1
    local ctx = O.CreatePanel("PerfOptionsPage" .. seq, "Page " .. seq, {})
    O.RenderTabbedSchema(ctx, "big", nil, nil, { keep = keep })
    return ctx
  end
  local function click(ctx, key)
    for _, b in ipairs(ctx.__tabKids) do
      if b.__ka0sTabTipLabel == key then return b:__fire("OnClick") end
    end
    fail("the settings bench drew no tab " .. key)
  end
  return { O = O, page = page, click = click, created = function() return #ace.__created end,
    next = function() seq = seq + 1; return seq end }
end

do
  local ob = optionsBench()
  local ctx
  local widgets = { widgets = ob.created }
  IBB:transition("options.tabBuild", function() ob.click(ctx, "Bar") end, {
    iters = 5, setup = function() ctx = ob.page(false) end, counters = widgets,
    exact = { widgets = OPT_WIDGETS }, ceilings = { bytes = OPT_CEILINGS.tabBuild } })
  IBB:transition("options.tabBuildKeep", function() ob.click(ctx, "Bar") end, {
    iters = 5, setup = function() ctx = ob.page(true) end, counters = widgets,
    exact = { widgets = OPT_WIDGETS }, ceilings = { bytes = OPT_CEILINGS.tabBuildKeep } })
  IBB:transition("options.tabReshow", function() ob.click(ctx, "Bar") end, {
    iters = 5, setup = function() ctx = ob.page(true); ob.click(ctx, "Bar"); ob.click(ctx, "Size") end,
    counters = widgets, exact = { widgets = 0 }, ceilings = { bytes = OPT_CEILINGS.tabReshow } })
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Options-1.0's structural sweep and the page that is not on screen (PL-LK-X13, X-13)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines (repaints, 16 ms), over the same invented page on its Bar
-- tab, drawn through a renderer (ClearScroll + RenderTabbedSchema), one O.RefreshAllPanels():
--   options.sweepShown    the page on screen: it re-renders, the whole Bar tab built again.
--   options.sweepHidden   the page hidden (another page selected): flagged dirty, nothing built
--                         (exactly 0 widgets). This holds the contract the audit asked about: a
--                         sweep costs the page on screen, never the registry.
-- Measured at PL-LK-X13 (2026-12-20, one machine, under load; the bytes and widgets the same each run):
--   sweepShown    7.5-11.3 ms   4,814,608 bytes   428 widgets
--   sweepHidden   0.01-0.02 ms          0 bytes     0 widgets
-- The byte ceilings are those figures plus some 10%; the widget counts are exact.

local SWEEP_CEILINGS = { sweepShown = 5300000, sweepHidden = 2000 }

do
  local ob = optionsBench()
  local O = ob.O
  local ctx, last
  local function page()
    if last then last.panel:Hide() end   -- one page on screen at a time, as the settings window has
    ctx = O.CreatePanel("PerfSweepPage" .. ob.next(), "Sweep", {})
    O.SetRenderer(ctx, function(c)
      O.ClearScroll(c); O.RenderTabbedSchema(c, "big", nil, nil, {})
    end)
    ctx.panel:Show(); ctx.panel:GetScript("OnShow")()
    ob.click(ctx, "Bar")
    last = ctx
  end
  local widgets = { widgets = ob.created }
  IBB:repaint("options.sweepShown", function() O.RefreshAllPanels() end, {
    iters = 5, setup = page, counters = widgets,
    exact = { widgets = OPT_WIDGETS }, ceilings = { bytes = SWEEP_CEILINGS.sweepShown } })
  IBB:repaint("options.sweepHidden", function() O.RefreshAllPanels() end, {
    iters = 5, setup = function() page(); ctx.panel:Hide() end,
    counters = widgets, exact = { widgets = 0 }, ceilings = { bytes = SWEEP_CEILINGS.sweepHidden } })
  if not ctx._dirty then fail("options.sweepHidden: the hidden page was not flagged dirty") end
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Options-1.0's kept bodies across switches and the stepped first visit (LibKa0s#160)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over the same invented page, its scroll given a viewport of
-- OPT_VIEW px (the kit's frames read 0 high, so a suite that gives none draws whole, as above):
--   options.tabFirstFold   a first click onto Bar: the rows above the fold only, in the click's
--                          frame (a transition). `widgets` is exact: what the fold holds.
--   options.tabFirstSteps  the rest of Bar, a step at a time (a step budget): its largest step, and
--                          `widgets`, the rest of the 428, exact.
--   options.profileSwitch  a page on screen on its kept Bar, Size kept too, under
--                          O.ViewSwitch(nil, RefreshAllPanels), what a host's profile change runs: the
--                          page re-renders and re-shows Bar (a repaint), exactly 0 widgets.
--   options.railBack       a rail switch back to a section whose body was kept, O.ViewSwitch(ctx)
--                          around a RefreshPanel: 0 widgets (a transition).
-- Measured at IR-LK-160 (2026-12-22, one machine; the bytes and widgets the same over three runs):
--   tabFirstFold    1.2-1.3 ms     465,712 bytes    46 widgets  (tabBuild, the whole first visit
--                                                                in one frame: 5.2 ms, 428 widgets)
--   tabFirstSteps   2 steps, largest 5.0 ms   3,569,568 bytes   382 widgets
--   profileSwitch   1.1-1.2 ms     103,864 bytes     0 widgets  (sweepShown, the same refresh
--                                                                outside a switch: 428 widgets)
--   railBack        0.9-1.0 ms      99,664 bytes     0 widgets
-- The byte ceilings are those figures plus some 10%; the widget counts are exact. The fold's count
-- follows OPT_VIEW and OptionsTabbed's per-child estimate (24 px a child where the kit measures none).

local OPT_VIEW = 600
local OPT_FOLD, OPT_REST = 46, 382   -- Bar's widgets above the fold, and the rest; 428 in all
local TAB160_CEILINGS = { tabFirstFold = 512000, tabFirstSteps = 3930000, profileSwitch = 115000,
  railBack = 110000 }

do
  local ob = optionsBench()
  local O = ob.O
  local widgets = { widgets = ob.created }
  local ctx
  local function fresh()
    ctx = ob.page(false)
    O.EnsureScroll(ctx).frame.GetHeight = function() return OPT_VIEW end
  end
  IBB:transition("options.tabFirstFold", function() ob.click(ctx, "Bar") end, {
    iters = 5, setup = fresh, counters = widgets,
    exact = { widgets = OPT_FOLD }, ceilings = { bytes = TAB160_CEILINGS.tabFirstFold } })
  IBB:stepped("options.tabFirstSteps", function(budget) return O.__tabStep(ctx, budget) end, {
    start = function() fresh(); ob.click(ctx, "Bar") end, counters = widgets,
    exact = { widgets = OPT_REST }, ceilings = { bytes = TAB160_CEILINGS.tabFirstSteps } })

end

do
  -- A bench of its own: a sweep reaches every page an instance registered, and the pages above
  -- carry no renderer, so their refreshers would ride on every switch measured here.
  local ob = optionsBench()
  local O = ob.O
  local widgets = { widgets = ob.created }
  local ctx, last
  local page = "big"
  local function shown()
    if last then last.panel:Hide() end   -- one page on screen at a time, as the settings window has
    ctx = O.CreatePanel("PerfSwitchPage" .. ob.next(), "Switch", {})
    last = ctx
    O.SetRenderer(ctx, function(c)
      O.ClearScroll(c); O.RenderTabbedSchema(c, page, nil, nil, { keep = true })
    end)
    ctx.panel:Show(); ctx.panel:GetScript("OnShow")()
    ob.click(ctx, "Bar")
  end
  IBB:repaint("options.profileSwitch", function() O.ViewSwitch(nil, O.RefreshAllPanels) end, {
    iters = 5, setup = function() shown(); ob.click(ctx, "Size"); ob.click(ctx, "Bar") end,
    counters = widgets, exact = { widgets = 0 }, ceilings = { bytes = TAB160_CEILINGS.profileSwitch } })
  IBB:transition("options.railBack", function()
    O.ViewSwitch(ctx, function() page = "big"; O.RefreshPanel(ctx, true) end)
  end, {
    iters = 5, setup = function()
      page = "big"; shown()
      O.ViewSwitch(ctx, function() page = "other"; O.RefreshPanel(ctx, true) end)
    end,
    counters = widgets, exact = { widgets = 0 }, ceilings = { bytes = TAB160_CEILINGS.railBack } })
  if ctx.panel then ctx.panel:Hide() end
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Skin-1.0's repaint (PL-LK-X3, X-3 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over the SkinTester showroom's shape (some 340 recorded
-- targets in twelve sections): SKIN_SECTIONS invented sections, each a Shell window with 20 Buttons,
-- 6 EditBoxes and 4 Text strings, all painted for one owner, then one skin change (SetChoice). The
-- real primitives run on the kit's paint recorder (tests/fixture_skin_paint.lua). `prims` counts the
-- primitive calls the timed work made, exactly.
--   skin.repaintAll      every section shown: every target repaints (372 calls), which is what
--                        minor 19 did on every change, shown or not (the before figure).
--   skin.repaintShown    one section shown, eleven hidden (other tabs, closed windows): the shown
--                        section's 31 targets and the hidden ones' Text strings (a region cannot
--                        wait for an OnShow, so it paints at once), 75 calls. The rest wait, each
--                        hidden frame taking its watcher, one child frame, made once (PL-LK-R2).
--   skin.repaintAgain    a second change over the same bench: the same 75 calls, no watcher made.
--   skin.showPending     after that change, a hidden section comes into view: its 27 frames paint
--                        on their watchers' OnShow (a transition).
--   feed.previewRepaint  a Feed.PreviewRow painted again with its look unchanged, what a host's
--                        OnLooksChanged does on a skin change: no new snapshot (FeedPreview minor 4).
-- Measured at PL-LK-X3 (2026-12-20, one machine; the bytes and calls the same over three runs), and
-- on an export of the commit before it (Skin minor 19, FeedPreview minor 3) for the before figures:
--   minor 19, one section shown of twelve: 372 calls, 2,144,556 bytes, 19-20 ms (all of them)
--   skin.repaintAll    372 calls   2,160,148 bytes   19-21 ms  (the visibility check on the mock's
--                                                                method stubs: +15.6 KB)
--   skin.repaintShown   75 calls     452,172 bytes   4.7-6 ms
--   skin.showPending    27 calls     176,260 bytes   1.8-1.9 ms
-- Re-measured at PL-LK-R2 (2026-12-20), the watcher a child frame (it was a HookScript): the first
-- change makes 297 watchers, on the mock's paint recorder some 5.3 KB a frame, which the client's bare
-- frame is not; a later change makes none (the same runs read skin.repaintAll at 24-29 ms, so the
-- machine was slower than at PL-LK-X3):
--   skin.repaintShown   75 calls   2,032,140 bytes   8-11 ms  (297 watchers made)
--   skin.repaintAgain   75 calls     224,564 bytes   7-9.5 ms
--   feed.previewRepaint  FeedPreview minor 3: 11,088 bytes; minor 4: 5,776 bytes
-- The byte ceilings are those figures plus some 10%; the call counts are exact.

local SKIN_SECTIONS = 12
local SKIN_CEILINGS = { repaintAll = 2380000, repaintShown = 2240000, repaintAgain = 248000,
  showPending = 194000, previewRepaint = 6400 }
local SkinBench = dofile("tests/fixture_skin_paint.lua")

--- A fresh owner with SKIN_SECTIONS painted sections, the first `shown` of them shown, and a
--- counter of primitive calls.
local function skinBench(shown)
  local m, Skin = SkinBench.env()
  local S = SkinBench.owner(Skin, "PerfSkin")
  local secs = {}
  for n = 1, SKIN_SECTIONS do
    local win = m.CreateFrame("Frame", nil, m.UIParent, "BackdropTemplate")
    S.Shell(win)
    local list = { win }
    for _ = 1, 20 do
      local b = m.CreateFrame("Button", nil, win, "BackdropTemplate")
      b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
      S.Button(b)
      list[#list + 1] = b
    end
    for _ = 1, 6 do
      local eb = m.CreateFrame("EditBox", nil, win, "BackdropTemplate")
      S.EditBox(eb)
      list[#list + 1] = eb
    end
    for _ = 1, 4 do S.Text(win:CreateFontString(nil, "OVERLAY"), "body") end
    if n > shown then for _, f in ipairs(list) do f:Hide() end end
    secs[n] = list
  end
  local calls = 0
  for _, name in ipairs({ "Shell", "Button", "EditBox", "Text" }) do
    local real = Skin.prim[name]
    Skin.prim[name] = function(...) calls = calls + 1; return real(...) end
  end
  return { Skin = Skin, secs = secs, calls = function() return calls end }
end

do
  local sb
  local prims = { prims = function() return sb and sb.calls() or 0 end }
  local function change() sb.Skin:SetChoice("PerfSkin", "ka0s", "obsidian") end
  IBB:repaint("skin.repaintAll", change, { iters = 3, setup = function() sb = skinBench(SKIN_SECTIONS) end,
    counters = prims, exact = { prims = 372 }, ceilings = { bytes = SKIN_CEILINGS.repaintAll } })
  IBB:repaint("skin.repaintShown", change, { iters = 3, setup = function() sb = skinBench(1) end,
    counters = prims, exact = { prims = 75 }, ceilings = { bytes = SKIN_CEILINGS.repaintShown } })
  IBB:repaint("skin.repaintAgain", function() sb.Skin:SetChoice("PerfSkin", "ka0s", "slate") end, { iters = 3,
    setup = function() sb = skinBench(1); change() end,
    counters = prims, exact = { prims = 75 }, ceilings = { bytes = SKIN_CEILINGS.repaintAgain } })
  IBB:transition("skin.showPending", function()
    for _, f in ipairs(sb.secs[2]) do   -- as the client fires them: the frame's OnShow, then its watcher's
      f:Show(); f:__fire("OnShow")
      local w = sb.Skin.__showWatch[f]
      if w then w:__fire("OnShow") end
    end
  end, { iters = 3, setup = function() sb = skinBench(1); change() end,
    counters = prims, exact = { prims = 27 }, ceilings = { bytes = SKIN_CEILINGS.showPending } })
  if not sb.Skin.painted[sb.secs[2][2]] or sb.Skin.__pending[sb.secs[2][2]] then
    fail("a hidden section's button did not paint on its show")
  end
end

do
  local FeedBench = dofile("tests/fixture_feed.lua")
  local spec = { icon = 134400, title = "Linen Cloth", count = "x4", prefix = "+",
    lines = { { left = "Tailoring", right = "12s" }, {}, { left = "zone" } }, sub = "sold" }
  local h
  IBB:repaint("feed.previewRepaint", function() h:Paint(spec, 0.5) end, { iters = 3,
    setup = function()
      local m, Feed = FeedBench.env({ skinned = true })
      h = Feed.PreviewRow(m.CreateFrame("Frame", nil, m.UIParent), { owner = "PerfFeed",
        layout = { width = 260 }, style = { fontSize = 12, bgColor = { 0.1, 0.1, 0.1, 0.8 } } })
      h:Paint(spec, 0.5)
    end, ceilings = { bytes = SKIN_CEILINGS.previewRepaint } })
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-ForeverDB-1.0's name searches (PL-LK-X5, X-5 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines (repaints, 16 ms): one search call, the way Item Search's
-- search box calls it once its debounce runs out, answering the default 50 rows.
--   fdbSearch.npcsFirst    SearchNPCs("cr") over the LARGE fixture's 20,000 creatures, every one a
--                          hit ("Invented Creature nnnnn"): a fresh query, every name scanned.
--   fdbSearch.npcsTyping   SearchNPCs("cre") straight after "cr": a query holding the last one, so
--                          only the last one's hits are scanned.
--   fdbSearch.itemsFirst   SearchItems("ro") over SEARCH_ITEMS invented item names (syllables picked
--                          by arithmetic; never a ForeverDB row), a fresh query.
--   fdbSearch.itemsTyping  SearchItems("ron") straight after "ro".
-- `finds` counts string.find calls in the search: the names scanned, plus two (the digits check and
-- the does-it-hold-the-last-query check). Exact, since what is scanned is the point. `rows` is exact
-- at the default 50.
-- Measured at PL-LK-X5 (2026-12-20, one machine, Lua 5.1, three runs; bytes the same in all three).
-- Before is ForeverDB minor 8 as it stood: every name scanned and every hit sorted.
--                 before ms    before bytes  before finds   after ms   after bytes  after finds
--   npcsFirst     23.7-26.3     1,069,208       20,001      6.6-7.8      547,248      20,002
--   npcsTyping    19.5-20.2     1,069,208       20,001      3.5-3.7      547,248      20,002
--   itemsFirst    32.3-35.9     1,396,808       40,001      4.9-5.1      678,176      40,002
--   itemsTyping   20.7-22.9       938,072       40,001      3.6-3.9      285,024      23,279
-- (npcsTyping scans as many names as npcsFirst only because every creature holds "cr".) The byte
-- ceilings are the after figures plus some 10%.

local SEARCH_ITEMS = 40000
local SEARCH_SYL = { "ka", "ro", "el", "mi", "ta", "ve", "on", "ru" }
local FDB_SEARCH_CEILINGS = { npcsFirst = 602000, npcsTyping = 602000, itemsFirst = 746000, itemsTyping = 314000 }

--- An invented item name for `n` (tests/test_foreverdb_search_topk.lua's generator).
local function searchItemName(n)
  local parts, k = {}, n
  for _ = 1, 2 + n % 4 do
    parts[#parts + 1] = SEARCH_SYL[k % #SEARCH_SYL + 1]
    k = math.floor(k / #SEARCH_SYL) + n % 5
  end
  local word = table.concat(parts)
  word = word:sub(1, 1):upper() .. word:sub(2)
  if n % 3 == 0 then word = word .. " " .. SEARCH_SYL[n % 7 + 1] .. "ron" end
  return word
end

do
  lib.__reset()   -- a host that never stepped: SearchItems builds and reads its own index (LibKa0s#156)
  local items, saved = {}, data.item
  for n = 0, SEARCH_ITEMS - 1 do items[9800000 + n] = { searchItemName(n), n % 5, n % 60, 1, 0, 0, 0, 9990000 } end
  data.item = items
  local find, finds = string.find, 0
  local function counting(...) finds = finds + 1; return find(...) end
  local counters = { finds = function() return finds end }
  local function run(fn, q)
    return function()
      string.find = counting   -- luacheck: ignore 122
      local ok, out = pcall(fn, q)
      string.find = find   -- luacheck: ignore 122
      if not ok then error(out, 0) end
      return #out
    end
  end
  local function after(fn, q) return function() fn("zz"); if q then fn(q) end end end
  local hitsCr, hitsRo = 0, 0
  for _, r in pairs(data.npc) do if r[1]:lower():find("cr", 1, true) then hitsCr = hitsCr + 1 end end
  for _, r in pairs(items) do if r[1]:lower():find("ro", 1, true) then hitsRo = hitsRo + 1 end end
  lib.SearchItems("zz")   -- the item name index built outside the checks
  IBB:repaint("fdbSearch.npcsFirst", run(lib.SearchNPCs, "cr"), { iters = 3, setup = after(lib.SearchNPCs),
    counters = counters, exact = { rows = 50, finds = Large.FULL.npcs + 2 }, ceilings = { bytes = FDB_SEARCH_CEILINGS.npcsFirst } })
  IBB:repaint("fdbSearch.npcsTyping", run(lib.SearchNPCs, "cre"), { iters = 3, setup = after(lib.SearchNPCs, "cr"),
    counters = counters, exact = { rows = 50, finds = hitsCr + 2 }, ceilings = { bytes = FDB_SEARCH_CEILINGS.npcsTyping } })
  IBB:repaint("fdbSearch.itemsFirst", run(lib.SearchItems, "ro"), { iters = 3, setup = after(lib.SearchItems),
    counters = counters, exact = { rows = 50, finds = SEARCH_ITEMS + 2 },
    ceilings = { bytes = FDB_SEARCH_CEILINGS.itemsFirst } })
  IBB:repaint("fdbSearch.itemsTyping", run(lib.SearchItems, "ron"), { iters = 3,
    setup = after(lib.SearchItems, "ro"), counters = counters, exact = { rows = 50, finds = hitsRo + 2 },
    ceilings = { bytes = FDB_SEARCH_CEILINGS.itemsTyping } })
  data.item = saved
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-ForeverDB-1.0's item sources, whole, one kind and counted (LibKa0s#157, IR-LK-157)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines (frames, 16 ms): one call for an INVENTED item with 300
-- sources (SRC_CREATURES creatures in `drop`, SRC_OTHERS objects in `odrop`, SRC_OTHERS containers in
-- `idrop` and SRC_OTHERS vendors in `vend`, each vendor with a `vp` price), the way Item Search shows
-- an item. ItemSources keeps nothing between calls, so every call is a cold one.
--   fdbSources.whole    ItemSources(id): every kind built and sorted, as before LibKa0s#157.
--   fdbSources.oneKind  ItemSources(id, { kinds = { "creatures" } }): the open tab's rows alone.
--   fdbSources.counts   ItemSourceCounts(id): every tab's count, no row built and nothing sorted.
-- `rows` counts the row tables in the answer (a source's `{ id, chance }` and a vendorInfo entry; a
-- vendor id is not a table), exact: 300 whole, SRC_CREATURES for one kind, 0 for the counts.
-- Measured at IR-LK-157 (2026-12-21, one machine, Lua 5.1, three runs; bytes the same in all three):
--                 ms          bytes
--   whole         0.89-1.04   64,360
--   oneKind       0.21-0.24   26,360
--   counts        0.07           384
-- The byte ceilings are those figures plus some 10%. The library's share of Item Search's cold show
-- (13 to 22 ms there, ItemSearch's `itemShowColdMany`) is the whole call's millisecond; the rest is
-- the host's rows, which #157's kinds and counts let it build for the open tab alone.

local SRC_ITEM, SRC_CREATURES, SRC_OTHERS = 9890000, 150, 50
local FDB_SOURCE_CEILINGS = { whole = 70800, oneKind = 29000, counts = 430 }

do
  lib.__reset()
  local drop, odrop, idrop, vend = {}, {}, {}, {}
  for n = 0, SRC_CREATURES - 1 do
    drop[#drop + 1], drop[#drop + 2] = 9100000 + n * 3, (n * 37) % 10001
  end
  local saved = { drop = data.drop[SRC_ITEM], odrop = data.odrop[SRC_ITEM], idrop = data.idrop[SRC_ITEM],
    vend = data.vend[SRC_ITEM] }
  for n = 0, SRC_OTHERS - 1 do
    odrop[#odrop + 1], odrop[#odrop + 2] = 9400000 + n, (n * 53) % 10001
    idrop[#idrop + 1], idrop[#idrop + 2] = 9200000 + n, (n * 71) % 10001
    local npc = 9100000 + n * 5
    vend[#vend + 1] = npc
    data.vp[npc] = data.vp[npc] or {}
    data.vp[npc][SRC_ITEM] = { 100 + n, 1 + n % 5 }
  end
  data.drop[SRC_ITEM], data.odrop[SRC_ITEM], data.idrop[SRC_ITEM], data.vend[SRC_ITEM] = drop, odrop, idrop, vend
  local function rowsIn(t)
    local n = 0
    for _, v in pairs(t or {}) do
      if type(v) == "table" then
        for _, r in ipairs(v) do if type(r) == "table" then n = n + 1 end end
      end
    end
    return n
  end
  local srcTotal = SRC_CREATURES + SRC_OTHERS * 3
  local n = lib.ItemSourceCounts(SRC_ITEM)
  if n.creatures + n.objects + n.items + n.vendors ~= srcTotal then
    fail(("fdbSources: the invented item has %d sources, not %d"):format(
      n.creatures + n.objects + n.items + n.vendors, srcTotal))
  end
  IBB:frame("fdbSources.whole", function() return rowsIn(lib.ItemSources(SRC_ITEM)) end,
    { iters = 5, exact = { rows = srcTotal }, ceilings = { bytes = FDB_SOURCE_CEILINGS.whole } })
  IBB:frame("fdbSources.oneKind", function() return rowsIn(lib.ItemSources(SRC_ITEM, { kinds = { "creatures" } })) end,
    { iters = 5, exact = { rows = SRC_CREATURES }, ceilings = { bytes = FDB_SOURCE_CEILINGS.oneKind } })
  IBB:frame("fdbSources.counts", function() return rowsIn(lib.ItemSourceCounts(SRC_ITEM)) end,
    { iters = 5, exact = { rows = 0 }, ceilings = { bytes = FDB_SOURCE_CEILINGS.counts } })
  for name, v in pairs(saved) do data[name][SRC_ITEM] = v end
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Recipes-1.0's stepped index build (LibKa0s#158, IR-LK-158)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over invented recipes (tests/fixture_recipes_large.lua) in a
-- builder compiled the way tools/seeds/recipes.py writes RecipesForever.lua's:
--   recipes.rows       the data file's builder alone over RECIPES_SHIPPED recipes, the shipped table's
--                      size (a `step`, 5 ms). It is one call and cannot yield, so the stepped build's
--                      first step holds it whole. The owner's ruling (#158): the generator emits chunked
--                      builders only if this measures over 5 ms.
--   recipes.rows2x     the same over RECIPES_LARGE, twice the shipped table: the headroom, judged as
--                      the frame a first lookup would cost (a `frame`, 16 ms).
--   recipes.indexOneGo the whole build over RECIPES_LARGE in one go, the way a first lookup (Count)
--                      builds it and Ka0s TradeCraft's idle warm did before #158 (a `frame`, 16 ms).
--   recipes.indexStep  IndexStep over RECIPES_LARGE run to the end (a `step`, 5 ms): the builder, the
--                      walk into the two indexes and the lists' sorts, a budget at a time.
-- `rows` is the recipe count, exact. Measured at IR-LK-158 (2026-12-21, one machine, Lua 5.1), the
-- builder alone, ms min / median / max:
--                                  a fresh process        this file, after the ForeverDB benches
--   the shipped table (2,494)      1.59 / 1.64 / 3.06     --
--   2,494 invented                 1.27 / 1.31 / 1.54     2.28 - 2.31
--   5,000 invented                 2.43 / 2.52 / 2.79     4.6 - 8.7
--   10,000 invented                4.97 / 5.17 / 5.81     --
-- The same builder runs slower here once the ForeverDB benches have worn the heap (a 40 to 225 MB heap
-- of live data alone does not slow it: 2.5-2.7 ms at 5,000). recipes.rows measured 4.2-5.1 ms here
-- over the shipped size (the largest of five calls, five runs), over the 5 ms budget, so under the
-- ruling the generator writes the builder in parts of at most 250 recipes (tools/seeds/recipes.py
-- PART_SIZE; RecipesForever.lua DATA_MINOR 2) and the stepped build runs a part at a time, reading
-- the clock after each part. recipes.rows and rows2x keep timing the builder in one call: that is the
-- ruling's figure, and the first lookup's (the sync fallback runs every part in one go).
-- recipes.indexOneGo measured 14.3-18.7 ms in one frame here. recipes.indexStep, over the builder in
-- parts (LargeRecipes.seam), took 3 or 4 steps, the largest 5.0-5.2 ms (one part past the budget at most);
-- before the parts it took 3, the largest the whole builder's (6.7-9.2 ms).
-- The byte ceilings are the figures measured then plus some 10% (the same to the byte over every run);
-- the steps a ceiling.

local RECIPES_SHIPPED, RECIPES_LARGE = 2494, 5000
local RECIPES_CEILINGS = { rows = 2600000, rows2x = 5200000, indexOneGo = 6620000, indexStep = 6620000,
  steps = 8 }

do
  local Recipes = mocks.LibStub("LibKa0s-Recipes-1.0")
  local LargeRecipes = dofile("tests/fixture_recipes_large.lua")
  local saved = { data = Recipes.__data, built = Recipes.__built, job = Recipes.__job }
  local builder
  local function install()
    Recipes.__data = LargeRecipes.seam(RECIPES_LARGE)
    Recipes.__built, Recipes.__job = nil, nil
  end
  for _, c in ipairs({ { "recipes.rows", RECIPES_SHIPPED, "step" }, { "recipes.rows2x", RECIPES_LARGE, "frame" } }) do
    local name, n, kind = c[1], c[2], c[3]
    IBB:check(kind, name, function()
      local count = 0
      for _ in pairs(builder()) do count = count + 1 end
      return count
    end, { iters = 5, setup = function() builder = LargeRecipes.builder(n) end,
      exact = { rows = n }, ceilings = { bytes = RECIPES_CEILINGS[name:sub(9)] } })
  end
  IBB:frame("recipes.indexOneGo", function() return Recipes.Count() end, {
    iters = 3, setup = install, exact = { rows = RECIPES_LARGE },
    ceilings = { bytes = RECIPES_CEILINGS.indexOneGo } })
  IBB:stepped("recipes.indexStep", function(budget) return Recipes.IndexStep(budget) end, {
    start = install, counters = { rows = function() return Recipes.__built and Recipes.__built.count or 0 end },
    exact = { rows = RECIPES_LARGE },
    ceilings = { bytes = RECIPES_CEILINGS.indexStep, steps = RECIPES_CEILINGS.steps } })
  Recipes.__data, Recipes.__built, Recipes.__job = saved.data, saved.built, saved.job
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Export-1.0's stepped export job (LibKa0s#159, IR-LK-159)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over EXPORT_ROWS invented ledger rows (Ka0s Bank Ledger's
-- shape: a time, a character, an action, an item link the export strips, a count, a money column with
-- its raw copper sibling, a zone and a note; no row is any addon's saved data):
--   export.start      the export button's own frame: the Job made over the rows (a `frame`, 16 ms).
--   export.csvStep    the csv job run to the end (a `step`, 5 ms): one pass, then the join.
--   export.textStep   the plain-text job (a `step`, 5 ms): the widths pass, the lines pass, the join.
-- `rows` is the job's info.rows, exact. Not measured, and not measurable offline: the copy window's
-- one EditBox:SetText of the finished text, the one frame the job cannot cut (the lead's call on
-- #159). Measured at IR-LK-159 (2026-12-22, one machine, Lua 5.1, the last seven runs), and for the before
-- figure the same rows through Serialize in one call in a fresh process (scratch, not kept as a
-- scenario: one frame of it is what #159 removes):
--   before: Serialize, csv, one call    1 frame                 336-345 ms     1,948,931 chars
--   before: Serialize, text, one call   1 frame                 383-398 ms     1,746,857 chars
--   export.start                        the Job made            0.4-0.7 ms         6,345 bytes
--   export.csvStep                      70-78 steps             largest 5.3-6.4 ms   37,862,565 bytes
--   export.textStep                     84-92 steps             largest 5.3-5.9 ms   30,056,632 bytes
-- The bytes moved by under 2 KB between runs (where a step ends follows the clock). The byte
-- ceilings are those figures plus some 10%; the steps a ceiling with room for a slower machine.

local EXPORT_ROWS = 20000
local EXPORT_CEILINGS = { start = 7000, csvStep = 41700000, textStep = 33100000, csvSteps = 160, textSteps = 180 }

do
  local Export = mocks.LibStub("LibKa0s-Export-1.0")
  local ACTIONS = { "Deposit", "Withdraw", "Move", "Repair" }
  local ZONES = { "Stormwind City", "Orgrimmar", "Valdrakken", "Dornogal" }
  local function ledger(n)
    local list = {}
    for i = 1, n do
      list[i] = { t = 1766300000 + i * 37, who = "Invented" .. (i % 17), action = ACTIONS[i % 4 + 1],
        item = ("|cffa335ee|Hitem:%d::::::::80:::::|h[Invented Item %d]|h|r"):format(100000 + i, i),
        qty = i % 200 + 1, copper = i * 1234, zone = ZONES[i % 4 + 1],
        note = (i % 9 == 0) and 'a note, with "quotes"' or "" }
    end
    local function money(r)
      local c = r.copper
      return ("%dg %ds %dc"):format(math.floor(c / 10000), math.floor(c / 100) % 100, c % 100)
    end
    return { title = "Ledger", rows = list, columns = {
      { key = "t", label = "Time", export = function(r)   -- day and time on an invented calendar
          return ("day %d %02d:%02d"):format(math.floor(r.t / 86400), math.floor(r.t / 3600) % 24, math.floor(r.t / 60) % 60)
        end,
        raw = function(r) return r.t end },
      { key = "who", label = "Character" },
      { key = "action", label = "Action" },
      { key = "item", label = "Item" },
      { key = "qty", label = "Qty", align = "RIGHT" },
      { key = "value", label = "Value", align = "RIGHT", export = money, raw = function(r) return r.copper end },
      { key = "zone", label = "Zone" },
      { key = "note", label = "Note" },
    } }
  end
  local ledgerRows = ledger(EXPORT_ROWS)
  local job
  -- Lua 5.1 interns every string in one table and, when it fills, doubles it and rehashes every
  -- string in it, inside whichever call made the string that filled it. Over this process's millions
  -- of fixture strings that is a pause of 4.5-5.5 ms, and a 20,000-row export makes some 300,000 new
  -- strings, enough to land it in one of the job's steps (measured at IR-LK-159: one row's write
  -- taking 5-6.5 ms, the step 8-12 ms; strings alone reproduce it, 254 ms at 6 million). It is the
  -- VM's cost, not the job's, and it lands on any code; so the table is grown before the stepped
  -- runs (untimed, the collector stopped): strings are made, and kept, until one of them takes over
  -- 2 ms, the rehash (here the 71,133rd, the same in every run), which leaves the table half empty,
  -- room for every string the runs make.
  local headroom = {}   -- luacheck: ignore 241 (held, never read: it keeps the table grown)
  local function grow()   -- the collector stopped, so a pause is the rehash and not a collector step
    collectgarbage("stop")
    for i = 1, 8000000 do
      local t0 = os.clock()
      headroom[i] = "export headroom " .. i
      if (os.clock() - t0) * 1000 > 2 then break end
    end
    collectgarbage("restart")
  end
  IBB:frame("export.start", function() job = Export.Job(ledgerRows, "csv"); return 0 end, {
    iters = 3, ceilings = { bytes = EXPORT_CEILINGS.start } })
  grow()
  for _, c in ipairs({ { "export.csvStep", "csv", "csv" }, { "export.textStep", "text", "text" } }) do
    local name, format, key = c[1], c[2], c[3]
    IBB:stepped(name, function(budget) return job:Step(budget) end, {
      start = function() job = Export.Job(ledgerRows, format) end,
      counters = { rows = function() return job and job.info.rows or 0 end },
      exact = { rows = EXPORT_ROWS },
      ceilings = { bytes = EXPORT_CEILINGS[key .. "Step"], steps = EXPORT_CEILINGS[key .. "Steps"] } })
  end
  job, headroom = nil, nil
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Widgets-1.0's virtual list (PL-LK-X6, X-6 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over VL_COUNT invented data rows in a VL_HEIGHT px viewport
-- of VL_ROW px rows (a host's bind sets one text a row, as a list's label would):
--   virtualList.open     the list built and drawn the first time (an `open`, 50 ms): `rows` is the
--                        pool built, exactly the viewport's VL_HEIGHT / VL_ROW rows and never the data's
--                        count; `binds` the rows bound, the same; `frames` CreateFrame's calls, the pool
--                        plus the list's frame, content and bar.
--   virtualList.scroll   one page down (a `repaint`): no frame made, exactly a pool's binds.
--   virtualList.resize   the viewport doubled (a `transition`): only the new rows are made.
-- Measured at PL-LK-X6 (2026-12-20, one machine; bytes the same over three runs), and for the before
-- figure a list built the way the audit found seven addons building theirs, a frame a data row bound
-- once (scratch, not kept as a scenario: it is what no host should ship):
--   a frame per data row  10,000 frames         35-62 ms   49,840,052 bytes  (the mock's frames;
--                                                                          the client's cost more)
--   virtualList.open          23 frames, 20 binds  0.26-0.27 ms  119,072 bytes
--   virtualList.scroll         0 frames, 20 binds  0.03-0.04 ms    1,056 bytes
--   virtualList.resize        20 frames, 40 binds  0.28-0.38 ms  102,208 bytes
-- The byte ceilings are the after figures plus some 10%; the row, bind and frame counts are exact.

local VL_COUNT, VL_HEIGHT, VL_ROW = 10000, 400, 20
local VL_POOL = VL_HEIGHT / VL_ROW
local VL_CEILINGS = { open = 131000, scroll = 1170, resize = 112500 }

do
  local W = mocks.LibStub("LibKa0s-Widgets-1.0")
  local vl, parent
  local made, create = 0, mocks.CreateFrame
  mocks.CreateFrame = function(...) made = made + 1; return create(...) end
  local function newParent()
    parent = create("Frame", nil, mocks.UIParent)
    parent:__setGeom(300, VL_HEIGHT)
    vl = nil
  end
  local function build()
    vl = W.VirtualList(parent, { rowHeight = VL_ROW, count = VL_COUNT,
      create = function(row) row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight") end,
      bind = function(row, index) row.label:SetText(index) end })
  end
  local counters = {
    rows = function() return vl and vl.built or 0 end,
    binds = function() return vl and vl.binds or 0 end,
    frames = function() return made end,
  }
  IBB:open("virtualList.open", build, { iters = 5, setup = newParent, counters = counters,
    exact = { rows = VL_POOL, binds = VL_POOL, frames = VL_POOL + 3 }, ceilings = { bytes = VL_CEILINGS.open } })
  IBB:repaint("virtualList.scroll", function() vl:SetOffset(vl:GetOffset() + VL_POOL) end, { iters = 5,
    setup = function() newParent(); build() end, counters = counters,
    exact = { rows = 0, binds = VL_POOL, frames = 0 }, ceilings = { bytes = VL_CEILINGS.scroll } })
  IBB:transition("virtualList.resize", function()
    parent:__setGeom(300, VL_HEIGHT * 2)
    vl:Resize()
  end, { iters = 5, setup = function() newParent(); build() end, counters = counters,
    exact = { rows = VL_POOL, binds = VL_POOL * 2, frames = VL_POOL }, ceilings = { bytes = VL_CEILINGS.resize } })
  mocks.CreateFrame = create
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Options-1.0's font preload (PL-LK-X7, X-7 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over FONT_COUNT invented LibSharedMedia faces (no path is a
-- real file), each SetFont burning FONT_MS of wall clock for the cost of the client's first
-- reference to a font file (PanelMaster's audit put the whole walk at 20-150 ms in the client):
--   options.fontShow     a settings page's first show before the idle moment (a `transition`): the
--                        show starts the stepped preload and loads no face in its frame. `faces` counts
--                        SetFont calls, exactly 0.
--   options.fontPreload  the stepped preload run to the end (a `step`, 5 ms): every face once.
-- Measured at PL-LK-X7 (2026-12-20, one machine; bytes the same over four runs), for the before
-- figure the one-go walk the show ran until OptionsScroll minor 13 (lib.__PreloadFonts over the same
-- faces in one frame, scratch, not kept as a scenario):
--   minor 13's show       60 faces in its frame   30.1 ms
--   options.fontShow       0 faces                0.04-0.13 ms      4,152 bytes
--   options.fontPreload   60 faces, 6 steps       largest step 5.06-5.09 ms   32,480 bytes
-- The byte ceilings are those figures plus some 10%; the face counts are exact, the steps a ceiling
-- (where a step ends follows the clock).

local FONT_COUNT, FONT_MS = 60, 0.5
local FONT_CEILINGS = { fontShow = 4600, fontPreload = 36000, steps = 9 }

do
  local Opt = mocks.LibStub("LibKa0s-Options-1.0")
  local Stepper = mocks.LibStub("LibKa0s-Stepper-1.0")
  local faces = 0
  local fonts = {}
  for i = 1, FONT_COUNT do fonts["Invented " .. i] = "Interface\\AddOns\\Invented\\face" .. i .. ".ttf" end
  local LSM = { HashTable = function() return fonts end }
  local function burnFace()
    local t = os.clock() + FONT_MS / 1000
    while os.clock() < t do end   -- luacheck: ignore 542
  end
  -- The preload's frame: a string whose SetFont costs FONT_MS and is counted.
  local fontFrame = { CreateFontString = function()
    local fs = {}
    function fs.SetPoint() end
    function fs.SetFont() faces = faces + 1; burnFace() end
    function fs.SetText() end
    return fs
  end }
  local function fresh()
    local st = Opt.__fontPreload and Opt.__fontPreload.stepper
    if st then st:Cancel() end
    Stepper.__resetIdle()
    Opt.__fontPreload = { paths = {}, frame = fontFrame, subscribed = true }
  end
  local O = Opt:New({ parentTitle = "Fonts", mainPanelName = "PerfFontsMain", print = function() end,
    get = function() end, set = function() end, applyDefault = function() end,
    findRow = function() return nil end, allRows = function() return {} end,
    rowsForPage = function() return {} end, getLSM = function() return LSM end })
  local seq, ctx = 0, nil
  local function page()
    fresh()
    Opt.__QueueFontPreload(function() return LSM end)
    seq = seq + 1
    ctx = O.CreatePanel("PerfFontsPage" .. seq, "Fonts " .. seq, {})
    O.SetRenderer(ctx, function() end)
    ctx.panel:Show()
  end
  local counters = { faces = function() return faces end }
  IBB:transition("options.fontShow", function() ctx.panel:__fire("OnShow") end, {
    iters = 3, setup = page, counters = counters, exact = { faces = 0 },
    ceilings = { bytes = FONT_CEILINGS.fontShow } })
  IBB:stepped("options.fontPreload", function(budget) return Opt.__fontPreloadStep(budget) end, {
    start = page, counters = counters, exact = { faces = FONT_COUNT },
    ceilings = { bytes = FONT_CEILINGS.fontPreload, steps = FONT_CEILINGS.steps } })
  fresh()
  mocks.__fireTimers()
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-Options-1.0's skin picker (PL-LK-X8, X-8 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over tests/fixture_skin_picker.lua's bench (its nine skins,
-- two owners, so Apply to all shows; LibKa0s-Stepper-1.0 loaded, as LibKa0s.xml loads it; the host
-- opted into the warm with `skinPickerWarm = "idle"`, as the rollout adopts it). A font
-- file's first reference costs PICK_FACE_MS of wall clock, the client's load of it (a face already
-- referenced costs nothing more); `faces` counts those first references, `frames` CreateFrame's calls.
--   skinPicker.firstOpen  O.SkinPicker's first show (an `open`, 50 ms): the window, its controls and
--                         rows of the Skin tab, the owner's worn and own faces; no list row, and no
--                         other skin's face (the warm takes them, a step at a time).
--   skinPicker.warm       that warm run to the end (a `step`, 5 ms): every other skin's face once.
--   skinPicker.listOpen   the list's first open, the warm done (a `transition`): one row a skin.
--   skinPicker.reopen     a later show, the list built before (an `open`): nothing made, no face.
-- Measured at PL-LK-X8 (2026-12-20, one machine, three runs each in a process of its own, the bytes
-- and counts the same in all three), and for the before figure OptionsSkinPicker minor 14 and
-- OptionsSkinPickerQueue minor 3 on the same bench (scratch, the commit before):
--                          frames  faces  ms           bytes
--   minor 14's first show      23      9  10.5-10.6    690,490   (its list's open then made nothing)
--   minor 15, no host opted in 14      9  10.3         539,477   (scratch: the rows wait, the faces not)
--   skinPicker.firstOpen       14      1  2.0          362,505
--   skinPicker.warm             0      8  2 steps, the largest 5.3 ms, 180,668 bytes in all
--   skinPicker.listOpen         9      0  0.31-0.41    156,251
--   skinPicker.reopen           0      0  0.23 (minor 14: 0.24-0.26, 65,184 bytes)
-- In this file's process the same checks read some 1 ms more (its heap holds the large fixtures) and
-- the bytes move by a few hundred. The byte ceilings are the figures plus some 10%; the frame and face
-- counts are exact, the warm's steps a ceiling (where a step ends follows the clock).

local PICK_FACE_MS = 1
local PICK_CEILINGS = { firstOpen = 400000, warm = 199000, listOpen = 172000, reopen = 71500 }

do
  local PickBench = dofile("tests/fixture_skin_picker.lua")
  local bench
  --- A fresh client with the picker's host, its counters, and the face cost armed.
  local function pickerBench()
    local m, Skin, Opt = PickBench.env({ media = true })
    Loader.load("LibKa0s/Stepper.lua", nil, m)
    m.debugprofilestop = function() return os.clock() * 1000 end
    m.LibStub("LibSharedMedia-3.0", true).Fetch = function(_, _, key) return "Fonts\\" .. key .. ".ttf" end
    local b = { m = m, Skin = Skin, Opt = Opt, frames = 0, faces = 0, refs = {} }
    local create = m.CreateFrame
    m.CreateFrame = function(...)
      b.frames = b.frames + 1
      local f = create(...)
      local mk = f.CreateFontString
      rawset(f, "CreateFontString", function(self, ...)
        local fs = mk(self, ...)
        local setFont = fs.SetFont
        rawset(fs, "SetFont", function(x, path, ...)
          if type(path) == "string" and not b.refs[path] then
            b.refs[path], b.faces = true, b.faces + 1
            local t = os.clock() + PICK_FACE_MS / 1000
            while os.clock() < t do end   -- luacheck: ignore 542
          end
          return setFont(x, path, ...)
        end)
        return fs
      end)
      return f
    end
    local store = PickBench.register(Skin, PickBench.OWNER)
    PickBench.register(Skin, PickBench.OTHER)
    b.O = PickBench.instance(Opt, PickBench.OWNER, { skinPickerWarm = "idle" })   -- the adopted host
    b.spec = PickBench.specFor(store)
    return b
  end
  local function warmed()
    bench = pickerBench()
    bench.f = bench.O.SkinPicker(bench.spec)
    for _ = 1, 50 do if bench.m.__fireTimers() == 0 then break end end   -- the warm, through its stepper
    if not bench.Opt.__pickerWarmState.ready then fail("the skin picker's warm never finished") end
  end
  local counters = {
    frames = function() return bench and bench.frames or 0 end,
    faces = function() return bench and bench.faces or 0 end,
  }
  local skins = #pickerBench().Skin:Skins()
  IBB:open("skinPicker.firstOpen", function() bench.f = bench.O.SkinPicker(bench.spec) end, {
    iters = 3, setup = function() bench = pickerBench() end, counters = counters,
    exact = { frames = 14, faces = 1 }, ceilings = { bytes = PICK_CEILINGS.firstOpen } })
  IBB:stepped("skinPicker.warm", function(budget) return bench.Opt.__pickerWarmStep(budget) end, {
    start = function() bench = pickerBench(); bench.f = bench.O.SkinPicker(bench.spec) end,
    counters = counters, exact = { faces = 8 }, ceilings = { bytes = PICK_CEILINGS.warm, steps = 3 } })
  IBB:transition("skinPicker.listOpen", function() bench.f.dd:__fire("OnClick") end, {
    iters = 3, setup = warmed, counters = counters, exact = { frames = skins, faces = 0 },
    ceilings = { bytes = PICK_CEILINGS.listOpen } })
  IBB:open("skinPicker.reopen", function() bench.O.SkinPicker(bench.spec) end, {
    iters = 3, setup = function()
      warmed()
      bench.f.dd:__fire("OnClick")
      bench.f.dd:__fire("OnClick")
      bench.O.HideSkinPicker()
    end, counters = counters, exact = { frames = 0, faces = 0 }, ceilings = { bytes = PICK_CEILINGS.reopen } })
end

-- ---------------------------------------------------------------------------------------------
-- LibKa0s-DebugLog-1.0's long report (PL-LK-X9, X-9 of the perf bundle's 01_AUDIT.md)
-- ---------------------------------------------------------------------------------------------
--
-- WHAT IT MEASURES, as `budget:` lines, over a report of REPORT_LINES invented lines (PrettyChat's
-- Test report wrote 394) on a console that opted in (`stepReports = true`), with the console's AddMessage burning REPORT_LINE_MS of wall clock a line
-- for the client's append and layout (the audit estimated 15-40 ms for the 394 lines, so some
-- 0.04-0.1 ms a line). `lines` counts AddMessage calls.
--   debuglog.reportLong  the D:Report call (a `frame`, 16 ms): collects the body, writes the header,
--                        queues the rest and arms the fill; one line in its frame, exactly.
--   debuglog.reportFill  the fill run to the end (a `step`, 5 ms): the other lines, in order.
-- Measured at PL-LK-X9 (2026-12-20, one machine), for the before figure the same report with
-- REPORT_SYNC_LINES raised past it, so it wrote in one frame (scratch, not kept as a scenario):
--   before: the D:Report call   394 lines in its frame   22.0-22.2 ms
--   debuglog.reportLong            1 line                 0.4-0.8 ms        98,078 bytes
--   debuglog.reportFill          393 lines, 8 steps       largest step 3.0-3.1 ms (50 lines a step)
--                                                                           113,208 bytes
-- The bytes were the same over three runs. The byte ceilings are those figures plus some 10%; the
-- line counts are exact, the steps a ceiling.

local REPORT_LINES, REPORT_LINE_MS = 394, 0.05
local REPORT_CEILINGS = { reportLong = 108000, reportFill = 125000, steps = 8 }

do
  local DL = mocks.LibStub("LibKa0s-DebugLog-1.0")
  local appended = 0
  local function burnLine()
    local t = os.clock() + REPORT_LINE_MS / 1000
    while os.clock() < t do end   -- luacheck: ignore 542
  end
  local seq, D = 0, nil
  local function console()
    seq = seq + 1
    D = DL:New({ name = "PerfReport" .. seq, title = "Perf Report", font = "Interface\\Fonts\\FRIZQT__.TTF",
      slash = "/pr", stepReports = true, isEnabled = function() return false end, setEnabled = function() end,
      print = function() end })
    D:Show()
    local log = D._frameForTest.log
    local add = log.AddMessage
    log.AddMessage = function(...) appended = appended + 1; burnLine(); return add(...) end
  end
  local function report()
    return D:Report("Test", "test", function(out)
      for i = 1, REPORT_LINES - 1 do out("invented sample line " .. i) end
    end)
  end
  local counters = { lines = function() return appended end }
  IBB:frame("debuglog.reportLong", report, {
    iters = 3, setup = console, counters = counters, exact = { lines = 1 },
    ceilings = { bytes = REPORT_CEILINGS.reportLong } })
  IBB:stepped("debuglog.reportFill", function(budget) return D.__reportStep(budget) end, {
    start = function() console(); report() end, counters = counters, exact = { lines = REPORT_LINES - 1 },
    ceilings = { bytes = REPORT_CEILINGS.reportFill, steps = REPORT_CEILINGS.steps } })
  if D then D:CancelReport() end
  mocks.__fireTimers()
end

-- The ceilings, in bytes a build, gross with the collector stopped (see the header). Each is the
-- figure measured when it was set plus some 2%. Set by LibKa0s#147 (PL-LK-147, 2026-12-19), Lua 5.1,
-- over five runs: the one-go figures were the same to the byte in all five; the stepped build's moved
-- by some 5 KB (25,186,184 to 25,191,280), since where a step ends follows the clock and each
-- resume allocates a little.
--   prepareIndexes      26,479,104      index.drops        7,638,824    index.skins   1,596,968
--   index.vendors        4,630,808      index.quests       7,897,648    index.npcNames 2,533,280
--   index.questTitles    1,200,848      prepareIndexesStep 25,191,280 (the largest of five)
-- PL-LK-R (2026-12-19) moved the stepped build to 25,996,448 (the largest of five, 25,990,144 to
-- 25,996,448): the name indexes' stepped sort keeps one run buffer and a merge buffer as long as the
-- list, so no step holds a sort of every id, and the shell's item -> quests index runs as a coroutine.
-- LibKa0s#156 (IR-LK-156, 2026-12-21) added the fixture's 40,000 invented item names and the
-- `itemNames` index over them, so the two whole-set figures grew by that index: prepareIndexes
-- 27,000,000 -> 32,800,000 (measured 32,147,808, the same to the byte over three runs) and
-- prepareIndexesStep 26,520,000 -> 30,540,000 (measured 29,935,712 to 29,937,456). index.itemNames was
-- measured at 5,954,720 and itemNamesStep, the item-name index alone rebuilt a step at a time, at
-- 4,220,360 to 4,221,664; each ceiling is its figure plus some 2%, as above.
local CEILINGS = {
  prepareIndexes = 32800000,
  ["index.drops"] = 7800000, ["index.skins"] = 1630000, ["index.vendors"] = 4730000,
  ["index.quests"] = 8060000, ["index.npcNames"] = 2590000, ["index.questTitles"] = 1230000,
  ["index.itemNames"] = 6080000,
  prepareIndexesStep = 30540000, itemNamesStep = 4310000,
  -- Per judged item (LibKa0s#152, 2026-12-19, the same to the byte over five runs): 7,781.9 and
  -- 8,840.1 bytes. Before the judge kept its scorer they were 8,813.7 and 9,822.4.
  ["verdict.judgeGear"] = 7950, ["verdict.judgeGear.noTree"] = 9030,
}

print(("LibKa0s — offline perf  (label '%s'; fixture %d drop pairs, %d index rows)"):format(
  opts.label, expect.drops, total))
print("")
print(("%-26s %6s %12s %10s %14s %10s %11s"):format(
  "scenario", "iters", "ms/iter", "rows/iter", "bytes/iter", "steps/iter", "maxstep_ms"))
for _, r in ipairs(rows) do
  print(("%-26s %6d %12.3f %10d %14.1f %10.1f %11.3f"):format(
    r.name, r.iters, r.ms, r.rows, r.bytes, r.steps, r.maxstep))
end
print("")
print(("step budget %d ms; largest step %.3f ms, the item-name index's alone %.3f ms (fails past %d ms)"):format(
  STEP_BUDGET, largestStep, itemNamesLargest, STEP_BUDGET * STEP_FACTOR))
for _, v in ipairs(verdictSplit) do
  local parts = {}
  for _, e in ipairs(v.split) do parts[#parts + 1] = ("%s %.3f"):format(e[1], e[2]) end
  print(("%s: ms per judged item by perf note: %s"):format(v.name, table.concat(parts, ", ")))
end
for _, v in ipairs(verdictWorn) do
  print(("%s: baseline Pawn calls per judged item after the first %.3f (fails past %.3f)"):format(
    v.name, v.perItem, VERDICT_WORN_CEILING))
end
print("timings are for orientation only — compare scenarios within a run, never across machines")

if opts.out then
  local parts = {}
  for i, r in ipairs(rows) do
    parts[i] = ('{"scenario":"%s","iters":%d,"msPerIter":%.6f,"rowsPerIter":%d,"bytesPerIter":%.1f,'
      .. '"stepsPerIter":%.1f,"maxStepMs":%.6f}'):format(r.name, r.iters, r.ms, r.rows, r.bytes, r.steps, r.maxstep)
  end
  local f = assert(io.open(opts.out, "w"))
  f:write('{"label":"' .. opts.label .. '","stepBudgetMs":' .. STEP_BUDGET .. ',"scenarios":['
    .. table.concat(parts, ",") .. "]}\n")
  f:close()
end

local over = 0
local function breach(msg) over = over + 1; io.stderr:write("perf: " .. msg .. "\n") end
for _, r in ipairs(rows) do
  local want = r.expect or total
  if r.rows ~= want then breach(("%s built %d rows, the fixture has %d"):format(r.name, r.rows, want)) end
  local cap = CEILINGS[r.name]
  if not cap then
    breach(("%s has no byte ceiling"):format(r.name))
  elseif r.bytes > cap then
    breach(("%s allocated %.1f bytes/iter, over its %d-byte ceiling"):format(r.name, r.bytes, cap))
  end
end
for _, v in ipairs(verdictWorn) do
  if v.perItem > VERDICT_WORN_CEILING then
    breach(("%s made %.3f baseline Pawn calls per judged item after the first, over its %.3f ceiling"):format(
      v.name, v.perItem, VERDICT_WORN_CEILING))
  end
end
over = over + IBB:finish(true)
if largestStep > STEP_BUDGET * STEP_FACTOR then
  breach(("a stepped index build ran a %.3f ms step, past %d times its %d ms budget"):format(
    largestStep, STEP_FACTOR, STEP_BUDGET))
end
if over > 0 then os.exit(1) end
