-- tests/test_verdict_judge_cache.lua -- LibKa0s-Verdict-1.0's judge keeps its scorer and your
-- candidate per gear snapshot and config (VerdictGear.lua minor 4, VerdictScore.lua minor 3,
-- LibKa0s#152). On WoW Forever with Pawn, v:JudgeFacts cost 19-22 ms a gear item: it built a fresh
-- scorer every call, so the items you wear were valued again for every drop.
--
-- What is pinned: a second judgment on the same snapshot does not value your worn items again; a
-- gear change, a talent tree change and a config change do; a "pending" value is never kept; your
-- candidate is built once a snapshot while a host's undesired list is read each call; the verdicts
-- are the ones a fresh scorer answers; the `evaluate` perf note is split into the scorer's time on
-- the drop, on your worn items and the kernel's; a stand-down drops the cache; the Pawn scorer's
-- memo starts afresh past MEMO_CAP. The items are invented.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil
local FC = dofile("tests/fixture_verdict_client.lua")

local AGI = "ITEM_MOD_AGILITY_SHORT"
local HEAD, CHEST = 1, 5
local WORN_HEAD, WORN_CHEST = FC.link(7000), FC.link(7001)

-- A Retail rogue wearing a helm and a chest piece, Pawn valuing on scale "Dps"; three helm drops
-- and a chest drop. `calls[link]` counts Pawn's value reads per link.
local function world(client, seed)
  local pawn = { data = {}, values = { Dps = {} }, upgrades = {} }
  local calls = {}
  local W = FC.new{ client = client, seed = function(m)
    FC.installPawn(m, pawn)
    local real = m.PawnGetSingleValueFromItem
    m.PawnGetSingleValueFromItem = function(data, scale)
      calls[data.link] = (calls[data.link] or 0) + 1
      return real(data, scale)
    end
    m.PawnFindScaleForSpec = function() return "Dps" end
    m.PawnCommon = { Scales = { Dps = { ClassID = 4, SpecID = 1, Provider = "P", ProviderActive = true } } }
    m.PawnIsScaleVisible = function(name) return name == "Dps" end
    m.addItem(WORN_HEAD, FC.def("INVTYPE_HEAD", 60, 4, 2, { stats = { [AGI] = 40 } }))
    m.inventory.player[HEAD] = WORN_HEAD
    m.addItem(WORN_CHEST, FC.def("INVTYPE_CHEST", 60, 4, 2, { stats = { [AGI] = 40 } }))
    m.inventory.player[CHEST] = WORN_CHEST
    for i = 1, 3 do m.addItem(FC.link(7100 + i), FC.def("INVTYPE_HEAD", 58 + i, 4, 2, { stats = { [AGI] = 30 + i } })) end
    m.addItem(FC.link(7200), FC.def("INVTYPE_CHEST", 62, 4, 2, { stats = { [AGI] = 50 } }))
    pawn.values.Dps[WORN_HEAD], pawn.values.Dps[WORN_CHEST] = 100, 100
    for i = 1, 3 do pawn.values.Dps[FC.link(7100 + i)] = 90 + i * 5 end
    pawn.values.Dps[FC.link(7200)] = 120
    if seed then seed(m, pawn) end
  end }
  W.config = { scorer = "pawn" }
  return W, pawn, calls
end

local function judge(W, id) return W.v:JudgeFacts(W.v:Facts(FC.link(id))) end

test("verdict judge cache: a second judgment on the same snapshot does not value your worn items again", function()
  local W, _, calls = world()
  local first = judge(W, 7101)
  assertEqual(calls[WORN_HEAD], 1)
  judge(W, 7102); judge(W, 7103); judge(W, 7101)
  -- red under: a judge that builds a fresh scorer every call (VerdictGear minor 3)
  assertEqual(calls[WORN_HEAD], 1, "the worn helm is valued once a snapshot")
  local again = judge(W, 7101)
  assertEqual(again.verdict, first.verdict); assertEqual(again.scoreDelta, first.scoreDelta)
  judge(W, 7200)
  assertEqual(calls[WORN_CHEST], 1, "each worn item once")
  assertEqual(calls[FC.link(7101)], 1, "a drop's own value is kept too")
end)

test("verdict judge cache: a gear change values your worn items again", function()
  local W, pawn, calls = world()
  judge(W, 7101)
  W.v:RefreshGear("test")
  judge(W, 7102)
  assertEqual(calls[WORN_HEAD], 2, "a rebuilt snapshot starts the cache afresh")
  local NEW_HEAD = FC.link(7002)
  W.m.addItem(NEW_HEAD, FC.def("INVTYPE_HEAD", 61, 4, 2, { stats = { [AGI] = 45 } }))
  pawn.values.Dps[NEW_HEAD] = 110
  W.m.inventory.player[HEAD] = NEW_HEAD
  W.v:RefreshGear("test")
  local me = judge(W, 7103)
  assertEqual(calls[NEW_HEAD], 1, "the new helm is valued")
  assertEqual(me.scoreDelta, 105 - 110, "against the helm worn now")
end)

test("verdict judge cache: a config change starts the scorer afresh", function()
  local W, _, calls = world()
  judge(W, 7101)
  W.config = { scorer = "weights", weights = { [260] = { [AGI] = 1 } } }
  local me = judge(W, 7101)
  assertEqual(me.scoreDelta, 31 - 40, "the weights scorer, at once")
  W.config.weights = { [260] = { [AGI] = 2 } }
  assertEqual(judge(W, 7101).scoreDelta, 2 * (31 - 40), "another weights table, at once")
  W.config = { scorer = "pawn" }
  judge(W, 7102)
  assertEqual(calls[WORN_HEAD], 2, "back on Pawn: a fresh scorer values the helm again")
end)

test("verdict judge cache: Pawn becoming ready starts the scorer afresh", function()
  local W, pawn = world()
  pawn.ready = false
  W.config = { scorer = "auto" }
  assertNil(judge(W, 7101).scoreDelta, "no Pawn: item level alone")
  pawn.ready = true
  assertEqual(judge(W, 7101).scoreDelta, 95 - 100, "Pawn is used the moment it is ready")
end)

test("verdict judge cache: a pending value is never kept as final", function()
  local W, pawn, calls = world()
  pawn.values.Dps[WORN_HEAD] = nil
  local me = judge(W, 7101)
  assertNil(me.scoreDelta)
  assertTrue(W.V.Gear.ScorePending(me), "the worn helm is not valued yet")
  pawn.values.Dps[WORN_HEAD] = 100
  me = judge(W, 7101)
  assertEqual(me.scoreDelta, -5, "valued on the next judgment, with no snapshot change")
  assertEqual(calls[WORN_HEAD], 2)
  judge(W, 7102)
  assertEqual(calls[WORN_HEAD], 2, "and kept from then on")
end)

test("verdict judge cache: your candidate is built once a snapshot; the undesired list is read each call", function()
  local W = world()
  local built, real = 0, W.v.Candidate
  W.v.Candidate = function(self) built = built + 1; return real(self) end
  judge(W, 7101); judge(W, 7102)
  assertEqual(built, 1)
  W.config.undesired = { [260] = { ["4:2"] = true } }
  assertEqual(judge(W, 7103).verdict, "doesntWant", "a host's undesired edit takes effect at once")
  W.config.undesired = nil
  assertTrue(judge(W, 7103).verdict ~= "doesntWant", "and its removal")
  W.v:RefreshGear("test")
  judge(W, 7101)
  assertEqual(built, 2, "a new snapshot, a new candidate")
end)

test("verdict judge cache: another player's candidate is judged on the same kept scorer", function()
  local W = world()
  local looter = { isPlayer = false, classFile = "ROGUE", specID = 260, level = 80,
    gear = { [HEAD] = W.v:Facts(WORN_HEAD) } }
  local fresh = judge(W, 7101)
  local theirs = W.v:JudgeFacts(W.v:Facts(FC.link(7101)), { candidate = looter })
  assertEqual(theirs.verdict, fresh.verdict)
  assertEqual(judge(W, 7101).scoreDelta, fresh.scoreDelta, "your own judgment is unchanged after theirs")
end)

test("verdict judge cache: on Forever a talent tree change values your worn items on the new scale", function()
  local W, pawn, calls = world("forever", function(m)
    m.__context.class, m.__context.classToken, m.__context.level = "Rogue", "ROGUE", 60
    m.seedTalents(1484, { { name = "Assassination", spent = 31 }, { name = "Combat", spent = 5 },
      { name = "Subtlety", spent = 0 } })
    m.PawnFindScaleForSpec = function(_, index) return "Tree" .. index end
    m.PawnCommon = { Scales = {} }
  end)
  pawn.values.Tree1 = { [WORN_HEAD] = 100, [FC.link(7101)] = 120 }
  pawn.values.Tree2 = { [WORN_HEAD] = 100, [FC.link(7101)] = 80, [FC.link(7102)] = 90 }
  assertEqual(judge(W, 7101).scoreDelta, 20)
  W.m.talents[2].spent = 40
  W.v:RefreshGear("test")
  assertEqual(judge(W, 7102).scoreDelta, -10, "the second tree's scale")
  assertEqual(calls[WORN_HEAD], 2, "once a scale")
end)

test("verdict judge cache: the evaluate perf note is split into drop, worn and kernel", function()
  local notes, clock = {}, 0
  local W = world(nil, function(m)
    m.debugprofilestop = function() clock = clock + 1; return clock end
  end)
  W.host.perf = { on = true, Note = function(key, ms) notes[key] = (notes[key] or 0) + ms end }
  judge(W, 7101)
  assertTrue(notes.evaluate ~= nil and notes["evaluate.scorer.drop"] ~= nil)
  assertTrue(notes["evaluate.scorer.worn"] ~= nil and notes["evaluate.kernel"] ~= nil)
  assertEqual(notes["evaluate.scorer.drop"] + notes["evaluate.scorer.worn"] + notes["evaluate.kernel"],
    notes.evaluate, "the three parts add up to the whole")
  W.config = { scorer = "none" }
  notes = {}
  judge(W, 7102)
  assertNil(notes["evaluate.scorer.drop"], "no scorer: no scorer parts")
  assertEqual(notes["evaluate.kernel"], notes.evaluate)
end)

test("verdict judge cache: a Pawn scale edited in Pawn's window is read once the cache's lifetime ends", function()
  -- red under: a cache that lived for the whole snapshot, so an edit in Pawn's own window was not
  -- read until a bag, gear or talent event rebuilt it (PL-LK-R)
  local W, pawn, calls = world()
  W.m.__now = 100
  assertEqual(judge(W, 7101).scoreDelta, 95 - 100)
  pawn.values.Dps[WORN_HEAD] = 80
  W.m.__now = 100 + W.V.Gear.SCORER_TTL - 1
  assertEqual(judge(W, 7101).scoreDelta, 95 - 100, "inside the lifetime the kept values answer")
  assertEqual(calls[WORN_HEAD], 1)
  W.m.__now = 100 + W.V.Gear.SCORER_TTL
  assertEqual(judge(W, 7101).scoreDelta, 95 - 80, "past it, the edited scale is read")
  assertEqual(calls[WORN_HEAD], 2)
  judge(W, 7102)
  assertEqual(calls[WORN_HEAD], 2, "and kept again from then on")
end)

test("verdict judge cache: a stand-down drops the cache", function()
  local W, _, calls = world()
  W.v:StandUp()
  judge(W, 7101)
  W.v:StandDown()
  assertNil(W.v.__judge)
  W.v:StandUp()
  judge(W, 7102)
  assertEqual(calls[WORN_HEAD], 2)
end)

test("verdict judge cache: the Pawn scorer's memo starts afresh past MEMO_CAP and still answers", function()
  local W, _, calls = world()
  local S, cap = W.V.Score, W.V.Score.MEMO_CAP
  S.MEMO_CAP = 3
  local first = judge(W, 7101)
  for _ = 1, 3 do judge(W, 7102); judge(W, 7103) end
  local again = judge(W, 7101)
  S.MEMO_CAP = cap
  assertEqual(again.scoreDelta, first.scoreDelta)
  assertTrue(calls[WORN_HEAD] > 1, "the memo was started afresh")
end)
