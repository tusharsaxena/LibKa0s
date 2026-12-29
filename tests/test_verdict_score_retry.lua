-- tests/test_verdict_score_retry.lua -- LibKa0s-Verdict-1.0's pending scores (VerdictScore.lua's
-- Pawn adapter, VerdictGear.lua's retry), from the owner's WoW Forever log of 2026-12-19 (NS-FIX-7 of
-- Ka0sAddonsCommonTasks docs/2026-12-18-NPC_SEARCH/): a gear item Pawn reads no stats on (a random-
-- suffix item's base link, a trinket with only a use or equip effect) answered "pending" for ever,
-- and each retry pass judged every such link in one frame, 130-200 ms there.
--
-- What is pinned: an item the client has read with no stats, that Pawn has no data on, settles at
-- once with no score (on both clients, as the drop and as the worn baseline); a retry pass judges at
-- most SCORE_PER_TICK links, and fewer once its SCORE_BUDGET_MS is spent, resuming next tick; a link
-- Pawn still has no data on is not judged again; a link that settles is told once; a link given up
-- on is not queued again until your gear moves. The items are invented.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse
local FC = dofile("tests/fixture_verdict_client.lua")

local AGI = "ITEM_MOD_AGILITY_SHORT"
local HEAD = 1

local function hasReason(me, key)
  for _, r in ipairs(me and me.reasons or {}) do
    if r.key == key then return true end
  end
  return false
end

-- A world whose Pawn values every item on scale "Dps" unless pawn.data[link] == false (no data).
local function world(client, seed)
  local pawn = { data = {}, values = { Dps = {} }, upgrades = {} }
  local W = FC.new{ client = client, seed = function(m)
    FC.installPawn(m, pawn)
    m.PawnFindScaleForSpec = function() return "Dps" end
    m.PawnCommon = { Scales = { Dps = { ClassID = 4, SpecID = 1, Provider = "P", ProviderActive = true } } }
    m.PawnIsScaleVisible = function(name) return name == "Dps" end
    seed(m, pawn)
  end }
  W.config = { scorer = "pawn" }
  return W, pawn
end

local function helm(m, id, ilvl, stats)
  m.addItem(FC.link(id), FC.def("INVTYPE_HEAD", ilvl, 4, 2, { stats = stats }))
end

for _, client in ipairs({ "retail", "forever" }) do
  test("verdict score retry: a drop Pawn reads nothing on and the client shows no stat for settles at once ("
    .. client .. ")", function()
    local W = world(client, function(m, pawn)
      helm(m, 3000, 60, { [AGI] = 80 })
      m.inventory.player[HEAD] = FC.link(3000)
      helm(m, 3002, 65, {})                       -- a random-suffix item's base link: no stat
      pawn.data[FC.link(3002)] = false
      pawn.values.Dps[FC.link(3000)] = 100
    end)
    local me, pending = W.v:Judge(FC.link(3002))
    -- red under: a scorer that answers "pending" for every link Pawn has no data on
    assertFalse(pending, "nothing will ever arrive: settled")
    assertFalse(hasReason(me, "scorePending"))
    assertEqual(me.scoreDelta, nil, "no score: item level decides")
    assertEqual(W.timers(), 0, "no retry armed")
    if client == "forever" then assertTrue(hasReason(me, "noScore"), "Forever says it had no score") end
  end)

  test("verdict score retry: a worn item Pawn reads nothing on, with no stat, settles the drop at once ("
    .. client .. ")", function()
    local W = world(client, function(m, pawn)
      helm(m, 3000, 60, {})                       -- a worn piece with only an equip effect
      m.inventory.player[HEAD] = FC.link(3000)
      pawn.data[FC.link(3000)] = false
      helm(m, 3001, 65, { [AGI] = 50 })
      pawn.values.Dps[FC.link(3001)] = 90
    end)
    local me, pending = W.v:Judge(FC.link(3001))
    assertFalse(pending)
    assertFalse(hasReason(me, "scorePending"))
    assertEqual(W.timers(), 0)
  end)
end

test("verdict score retry: the no-stat line is said once logging is on, though the scorer had already settled the item", function()
  local W = world("forever", function(m, pawn)
    helm(m, 3000, 60, { [AGI] = 80 })
    m.inventory.player[HEAD] = FC.link(3000)
    pawn.values.Dps[FC.link(3000)] = 100
    helm(m, 3002, 65, {})
    pawn.data[FC.link(3002)] = false
  end)
  local on, lines = false, {}
  W.host.debug = function(_, msg) lines[#lines + 1] = msg end
  W.host.debugEnabled = function() return on end
  local function said()
    local n = 0
    for _, msg in ipairs(lines) do
      if msg:find("Pawn reads no stat on", 1, true) then n = n + 1 end
    end
    return n
  end
  W.v:Judge(FC.link(3002))
  assertEqual(said(), 0)
  on = true
  -- red under: VerdictScore 3, which reported a link only at the read that settled it
  W.v:Judge(FC.link(3002))
  assertEqual(said(), 1)
  W.v:Judge(FC.link(3002))
  W.v:StandDown()
  W.v:StandUp{ lazy = true }
  W.v:Judge(FC.link(3002))
  assertEqual(said(), 1, "once per link for the instance's life")
end)

test("verdict score retry: a drop with stats Pawn has not read yet still waits (Retail's late tooltip)", function()
  local W = world("retail", function(m, pawn)
    helm(m, 3000, 60, { [AGI] = 80 })
    m.inventory.player[HEAD] = FC.link(3000)
    helm(m, 3001, 65, { [AGI] = 50 })
    pawn.data[FC.link(3001)] = false
  end)
  local _, pending = W.v:Judge(FC.link(3001))
  assertTrue(pending, "the client shows stats, so Pawn may read them yet")
end)

-- Twenty drops whose worn baseline Pawn has not read: each judgment waits on its score.
local N = 20
local function crowd()
  local W, pawn = world("retail", function(m, pawn)
    helm(m, 3000, 60, { [AGI] = 80 })
    m.inventory.player[HEAD] = FC.link(3000)
    pawn.data[FC.link(3000)] = false
    for i = 1, N do
      helm(m, 3100 + i, 65, { [AGI] = 50 + i })
      pawn.values.Dps[FC.link(3100 + i)] = 200
    end
  end)
  for i = 1, N do
    local _, pending = W.v:Judge(FC.link(3100 + i))
    assertTrue(pending)
  end
  local judged = 0
  local real = W.v.JudgeFacts
  W.v.JudgeFacts = function(self, ...)
    judged = judged + 1
    if W.onJudge then W.onJudge() end
    return real(self, ...)
  end
  return W, pawn, function() local n = judged; judged = 0; return n end
end

test("verdict score retry: a pass judges at most SCORE_PER_TICK links and resumes next tick", function()
  local W, _, judged = crowd()
  local G = W.V.Gear
  assertTrue(G.SCORE_PER_TICK >= 1 and G.SCORE_PER_TICK < N)
  local ticks, total = 0, 0
  -- red under: a retry pass that judges every pending link in one frame
  while W.timers() > 0 do
    local n = judged()
    assertTrue(n <= G.SCORE_PER_TICK, "tick " .. ticks .. " judged " .. n)
    total, ticks = total + n, ticks + 1
  end
  assertEqual(total, N * G.SCORE_TRIES, "every link still had its tries")
  assertEqual(W.count("score"), 0)
end)

test("verdict score retry: a pass stops once its time budget is spent, one link at least", function()
  local W, _, judged = crowd()
  local G = W.V.Gear
  W.onJudge = function() W.m.__profileMs = W.m.__profileMs + G.SCORE_BUDGET_MS end
  W.timers()
  assertEqual(judged(), 1, "the first judgment spent the budget")
  W.onJudge = nil
  W.timers()
  assertEqual(judged(), G.SCORE_PER_TICK, "with time to spare, the count caps it")
end)

test("verdict score retry: links that settle are told once each; the rest keep their tries", function()
  local W, pawn = crowd()
  pawn.data[FC.link(3000)] = nil
  pawn.values.Dps[FC.link(3000)] = 100
  local guard = 0
  while W.timers() > 0 do guard = guard + 1; assertTrue(guard < 100) end
  assertEqual(W.count("score"), N, "each settled link told the host")
  local seen = {}
  for _, c in ipairs(W.changes) do
    assertFalse(seen[c] == true, "told twice: " .. c)
    seen[c] = true
  end
end)

test("verdict score retry: a link Pawn still has no data on is not judged again", function()
  local W = world("retail", function(m, pawn)
    helm(m, 3000, 60, { [AGI] = 80 })
    m.inventory.player[HEAD] = FC.link(3000)
    pawn.values.Dps[FC.link(3000)] = 100
    helm(m, 3001, 65, { [AGI] = 50 })
    pawn.data[FC.link(3001)] = false
  end)
  local _, pending = W.v:Judge(FC.link(3001))
  assertTrue(pending)
  local judged = 0
  local real = W.v.JudgeFacts
  W.v.JudgeFacts = function(self, ...) judged = judged + 1; return real(self, ...) end
  while W.timers() > 0 do end
  assertEqual(judged, 0, "Pawn never read it: nothing to judge again")
end)

test("verdict score retry: a link given up on is not queued again until your gear moves", function()
  local W, pawn = world("retail", function(m, pawn)
    helm(m, 3000, 60, { [AGI] = 80 })
    m.inventory.player[HEAD] = FC.link(3000)
    pawn.data[FC.link(3000)] = false
    helm(m, 3001, 65, { [AGI] = 50 })
    pawn.values.Dps[FC.link(3001)] = 90
  end)
  W.v:Judge(FC.link(3001))
  while W.timers() > 0 do end
  local _, pending = W.v:Judge(FC.link(3001))
  -- red under: a judge that re-queues every pending link on every ask (one batch per window paint)
  assertTrue(pending, "still waiting on its score")
  assertEqual(W.timers(), 0, "given up: no new retry")
  -- Your gear moves: the link is asked again.
  helm(W.m, 3003, 62, { [AGI] = 90 })
  W.m.inventory.player[HEAD] = FC.link(3003)
  pawn.data[FC.link(3003)] = false
  W.v:RefreshGear("test")
  _, pending = W.v:Judge(FC.link(3001))
  assertTrue(pending)
  assertTrue(W.timers() > 0, "a new snapshot: retried again")
end)
