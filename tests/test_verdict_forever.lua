-- tests/test_verdict_forever.lua -- LibKa0s-Verdict-1.0's kernel (VerdictEvaluate.lua) on WoW
-- Forever's list: the armor a class may wear by level, and the class-wide spec ID with its talent
-- tree. Peeled unchanged out of tests/test_verdict_kernel.lua (its "WoW Forever's list" section) on
-- layout-§1's size band (LKA-4 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP); the
-- helpers are tests/fixture_verdict_kernel.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local K = dofile("tests/fixture_verdict_kernel.lua")
local load, loadForever = K.load, K.loadForever
local A, W = K.A, K.W
local STR, AGI, INT = K.STR, K.AGI, K.INT
local weapon, armor, who, hasReason = K.weapon, K.armor, K.who, K.hasReason

-- ---------------------------------------------------------------------------------------------
-- WoW Forever's list (Forever port design §4.2, §4.5; Review Focus 5)
-- ---------------------------------------------------------------------------------------------

-- A Forever Hunter at `level`: the class-wide spec ID (1485) and a talent tree.
local function hunter(level, over)
  local c = who("HUNTER", 1485, { tree = 1, level = level })
  for k, v in pairs(over or {}) do c[k] = v end
  return c
end

test("verdict kernel: on Forever a mail drop for a level 30 Hunter is cantUse with reason armorLevel", function()
  local E = loadForever()
  local mail = armor(650, "INVTYPE_CHEST", A.MAIL, { stats = { [AGI] = 20 } })
  local res = E.Evaluate(mail, hunter(30))
  -- red under: the level-blind armor table, which reads mail as a hunter's at any level (Need: upgrade)
  assertEqual(res.verdict, "cantUse")
  assertEqual(res.equip, "cant")
  assertTrue(hasReason(res, "armorLevel"), "can't use yet")
  assertEqual(E.Evaluate(mail, hunter(40)).verdict, "upgrade", "from 40 it is the hunter's")
  local leather = armor(650, "INVTYPE_CHEST", A.LEATHER)
  assertEqual(E.Evaluate(leather, hunter(30)).verdict, "upgrade", "leather is fine below 40")
  assertEqual(E.Evaluate(leather, hunter(60)).equip, "ok", "a lighter type stays wearable")
  local res60 = E.Evaluate(armor(650, "INVTYPE_CHEST", A.PLATE), hunter(60))
  assertEqual(res60.verdict, "cantUse"); assertTrue(hasReason(res60, "armorType"), "plate is never a hunter's")
  assertEqual(E.Evaluate(mail, hunter(nil)).equip, "ok", "an unknown level is the cap's type")
end)

test("verdict kernel: on Forever the item's spec list does not lift the armor level rule", function()
  local E = loadForever()
  -- The client's spec list names the Hunter's class-wide spec (1485) for any mail piece: it knows
  -- the class, not the level (Review Focus 5).
  local mail = armor(650, "INVTYPE_CHEST", A.MAIL, { specs = { [1485] = true }, specsClass = "HUNTER" })
  local res = E.Evaluate(mail, hunter(30))
  -- red under: the spec-list path answering "ok" before the armor table is read (Need: upgrade)
  assertEqual(res.verdict, "cantUse")
  assertTrue(hasReason(res, "armorLevel"), "can't use yet")
  assertEqual(E.Evaluate(mail, hunter(40)).verdict, "upgrade", "from 40 the list's answer stands")
  local cloak = armor(650, "INVTYPE_CLOAK", A.CLOTH, { specs = { [1485] = true }, specsClass = "HUNTER" })
  assertEqual(E.Evaluate(cloak, hunter(30)).equip, "ok", "a cloak has no armor level")
end)

test("verdict kernel: on Forever a relic is its class's alone: libram, idol, totem", function()
  local E = loadForever()
  local relic = function(sub) return armor(650, "INVTYPE_RELIC", sub) end
  local function equip(sub, classFile) return E.Equippability(relic(sub), who(classFile, nil, { level = 60 })) end
  -- red under: no relic rule, so every relic is unknown (notGear) for every class
  assertEqual(equip(A.LIBRAM, "PALADIN"), "ok"); assertEqual(equip(A.IDOL, "DRUID"), "ok")
  assertEqual(equip(A.TOTEM, "SHAMAN"), "ok")
  local status, why = equip(A.LIBRAM, "DRUID")
  assertEqual(status, "cant"); assertEqual(why, "relic")
  assertEqual(equip(A.TOTEM, "WARRIOR"), "cant", "a class with no relic")
  assertEqual(equip(A.IDOL, nil), "unknown", "no class yet")
end)

-- Retail's class list has no relics (CD.RELIC is nil): a relic stays not gear there, never the
-- Forever-only "relic" reason, which would read "a relic for another class" (DW-FP06 review).
test("verdict kernel: on Retail's class list a relic is not gear, never the relic reason", function()
  local E = load()
  local status, why = E.Equippability(armor(650, "INVTYPE_RELIC", A.LIBRAM), who("PALADIN", 65))
  assertEqual(status, "unknown"); assertEqual(why, "notGear")
end)

test("verdict kernel: on Forever an item with Strength for a Hunter is not cantUse by stat", function()
  local E = loadForever()
  local helm = armor(650, "INVTYPE_HEAD", A.LEATHER, { stats = { [STR] = 15, [INT] = 10 } })
  local res = E.Evaluate(helm, hunter(30))
  -- red under: the hard gate, where an Agility hunter's Strength helm is "can't use: primary stat"
  assertEqual(res.equip, "ok")
  assertTrue(res.verdict ~= "cantUse", res.verdict)
  assertTrue(not hasReason(res, "primaryStat"))
  local hood = armor(650, "INVTYPE_HEAD", A.CLOTH, { stats = { [STR] = 15 } })
  assertEqual(E.Evaluate(hood, who("MAGE", nil, { level = 30 })).equip, "ok", "no tree, no spec")
  -- armor, weapon type and the class list still refuse
  local axe = weapon(650, "INVTYPE_WEAPON", W.AXE_1H, { stats = { [STR] = 15 } })
  assertEqual(E.Evaluate(axe, who("MAGE", nil, { level = 30 })).equip, "cant", "a mage's axe")
  local robe = E.Evaluate(helm, hunter(30, { classFile = "PRIEST" }))
  assertEqual(robe.equip, "cant", "leather is heavier than a priest's cloth"); assertTrue(hasReason(robe, "armorType"))
end)
