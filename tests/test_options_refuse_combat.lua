-- tests/test_options_refuse_combat.lua — Options minor 41: `O.RefuseInCombat(kind, subject[, subject2])`,
-- the library's combat refusal published for a host-owned act.
--
-- options-ui-§2 makes the combat lock the library's and forbids a host's second lock, but a host's
-- own StaticPopup sits at DIALOG above the page's cover and can be accepted after combat starts; the
-- library's write seam never sees that accept. Its refusal, `O.__combatRefused` (one gray notice per
-- combat, one `Cfg` line per refused text), was `__`-private, so ConsumableMaster, AuraMaster and
-- CharacterLedger each wrote their own check in their own words. Minor 41 publishes the same function
-- as `O.RefuseInCombat`, an alias, so every internal caller and feature probe is unchanged (G-37 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/, LG-07). Its own suite beside
-- test_options_combat_debug.lua, which pins what the lock tells the log for the library's own acts.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse
local mocks = T.mocks
local Fixture = dofile("tests/fixture_options.lua")

local lib = T.options

local function fire(event) lib.__combatFrame:__fire("OnEvent", event) end

local function enterCombat()
  fire("PLAYER_REGEN_DISABLED")
  mocks.InCombatLockdown = function() return true end
end

local function leaveCombat()
  mocks.InCombatLockdown = function() return false end
  fire("PLAYER_REGEN_ENABLED")
end

--- A case with the library's process-lived combat state put back however it ends.
local function lockCase(name, fn)
  test(name, function()
    local saved = mocks.InCombatLockdown
    local ok, err = pcall(fn)
    mocks.InCombatLockdown = function() return false end
    lib.__combatLocked = false
    mocks.InCombatLockdown = saved
    if not ok then error(err, 0) end
  end)
end

--- A host whose `debug` records `tag|message`, with its page on screen, as a settings-page
--- confirmation's is: the library hears the combat edges only while one of its pages is shown.
local seq = 0
local function host()
  local logs = {}
  local O, rec = Fixture.new({ debug = function(tag, msg) logs[#logs + 1] = tag .. "|" .. msg end })
  seq = seq + 1
  local ctx = O.CreatePanel("RefuseCombatPage" .. seq, "Refuse Combat " .. seq, { pageKey = "general" })
  O.SetRenderer(ctx, function(c) O.ClearScroll(c); O.RenderSchema(c, "general") end)
  ctx.panel:Show()
  ctx.panel:__fire("OnShow")
  return O, rec, logs
end

local function notices(rec)
  local n = 0
  for _, line in ipairs(rec.chat) do
    if line == lib.STRINGS.COMBAT_LOCKED_NOTICE then n = n + 1 end
  end
  return n
end

test("refuse combat: O.RefuseInCombat is the library's own refusal, published", function()
  -- red under: Options minor 40, which has no public name for it.
  local O = host()
  assertEqual(type(O.RefuseInCombat), "function")
  assertTrue(O.RefuseInCombat == O.__combatRefused, "an alias, so internal callers are unchanged")
end)

lockCase("refuse combat: out of combat it answers false, prints nothing and logs nothing", function()
  -- red under: a refusal that writes while unlocked, or answers true.
  local O, rec, logs = host()
  leaveCombat()
  assertFalse(O.RefuseInCombat("defaults", "macros"))
  assertEqual(#rec.chat, 0)
  assertEqual(#logs, 0)
end)

lockCase("refuse combat: in combat it answers true, one notice, one Cfg line per distinct act", function()
  -- red under: a notice per call, or a log line per call.
  local O, rec, logs = host()
  enterCombat()
  assertTrue(O.RefuseInCombat("defaults", "macros"))
  assertTrue(O.RefuseInCombat("defaults", "macros"))
  assertTrue(O.RefuseInCombat("delete", "container", "Buffs"))
  assertEqual(notices(rec), 1, "the gray notice once per combat")
  assertEqual(#logs, 2, "one line per distinct text")
  assertEqual(logs[1], "Cfg|defaults macros refused (in combat)")
  assertEqual(logs[2], "Cfg|delete container/Buffs refused (in combat)")
  leaveCombat()
end)

lockCase("refuse combat: the notice and the lines re-arm at the end of combat", function()
  -- red under: a notice or a line remembered across combats.
  local O, rec, logs = host()
  enterCombat()
  O.RefuseInCombat("defaults", "macros")
  leaveCombat()
  enterCombat()
  O.RefuseInCombat("defaults", "macros")
  assertEqual(notices(rec), 2, "a notice in each combat")
  assertEqual(#logs, 2, "the same line once in each combat")
  leaveCombat()
end)

test("refuse combat: Options is at minor 41 or later", function()
  -- red under: the alias landing without its bump, which no vendored copy would pick up.
  assertTrue(lib.MODULES.Options >= 41)
end)
