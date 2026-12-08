-- tests/fixture_verdict_kernel.lua -- what the two LibKa0s-Verdict-1.0 kernel suites share
-- (tests/test_verdict_kernel.lua and tests/test_verdict_forever.lua): the kernel per client, the
-- Retail constants, item builders, a full set of equipped gear, a candidate and the reason reader.
-- Moved out of tests/test_verdict_kernel.lua unchanged when its WoW Forever list section peeled to a
-- suite of its own (LKA-4 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP, layout-§1's
-- size band).
--
-- Loaded as `dofile("tests/fixture_verdict_kernel.lua")`; answers the table K.

local F = dofile("tests/fixture_verdict.lua")

local function load() return F.kernel("retail") end
local function loadForever() return F.kernel("forever") end

local _, C0 = load()
local S, A, W, IC = C0.SLOT, C0.ARMOR_SUBCLASS, C0.WEAPON_SUBCLASS, C0.ITEM_CLASS
local SF = F.V.C.SlotsFor("forever")   -- with WoW Forever's ranged slot
local STR, AGI, INT = "ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_SHORT", "ITEM_MOD_INTELLECT_SHORT"

-- An item's facts; `over` replaces or adds fields.
local function item(ilvl, equipLoc, classID, subClassID, over)
  local f = { itemID = 1000, ilvl = ilvl, equipLoc = equipLoc, classID = classID, subClassID = subClassID }
  for k, v in pairs(over or {}) do f[k] = v end
  return f
end

local function weapon(ilvl, equipLoc, sub, over) return item(ilvl, equipLoc, IC.WEAPON, sub, over) end
local function armor(ilvl, equipLoc, sub, over) return item(ilvl, equipLoc, IC.ARMOR, sub, over) end

-- A full set of equipped gear: each slot at 600 + its slot id, a one-hand sword in each hand. WoW
-- Forever's slots, the ranged slot among them (Drop Watcher's Forever profile; no Retail plan reads
-- slot 18).
local function fullGear()
  local g = {}
  for _, slot in pairs(SF) do g[slot] = armor(600 + slot, "INVTYPE_HEAD", A.PLATE) end
  g[S.SHIRT], g[S.TABARD] = nil, nil
  g[S.MAINHAND] = weapon(600 + S.MAINHAND, "INVTYPE_WEAPON", W.SWORD_1H)
  g[S.OFFHAND] = weapon(600 + S.OFFHAND, "INVTYPE_WEAPON", W.SWORD_1H)
  return g
end

local function who(classFile, specID, over)
  local c = { classFile = classFile, specID = specID, gear = fullGear() }
  for k, v in pairs(over or {}) do c[k] = v end
  return c
end

local function hasReason(res, key)
  for _, r in ipairs(res.reasons or {}) do
    if r.key == key then return true end
  end
  return false
end

return {
  F = F, load = load, loadForever = loadForever,
  S = S, A = A, W = W, IC = IC, SF = SF, STR = STR, AGI = AGI, INT = INT,
  item = item, weapon = weapon, armor = armor, fullGear = fullGear, who = who, hasReason = hasReason,
}
