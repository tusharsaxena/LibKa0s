-- tests/test_slash_perfheld.lua — LibKa0s-Slash-1.0's perf-hold refusal (Slash minor 24,
-- LIB-ABT-6 + LIB-PCS-10 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP/).
--
-- slash-commands, *Which refusal, by hold*: an addon that refuses its feature verbs while disabled
-- refuses them under the `perf` hold alone too, with the collection's one line
-- `Not available during a performance capture.`, never the disabled line, and the disabled line
-- wins when both holds are taken. Until minor 24 the dispatcher's gate read `isEnabled` alone, so
-- under the perf hold a feature verb ran and wrote (AbsorbTracker's review F-007, PrettyChat's
-- audit PC-111). `isPerfHeld` is the descriptor field that closes that, and `PERF_HELD_LINE` the
-- constant a host's suite pins with `Kit.assertLibraryConstant`.

local T = _G.LK_TEST
local slash = T.slash
local test, assertEqual = T.test, T.assertEqual

local F = dofile("tests/fixture_slash.lua")
local plain = F.plain

local PERF_LINE = "Not available during a performance capture."

--- A host with both holds as plain flags, one feature verb (`lock`) that writes through the write
--- seam, and a debug sink. `holds.disabled` / `holds.perf` are read at dispatch time.
local function host(extra)
  local holds = { disabled = false, perf = false }
  local logs = {}
  local o = {
    isEnabled = function() return not holds.disabled end,
    isPerfHeld = function() return holds.perf end,
    brandName = "Ka0s Test Host",
    debug = function(tag, message) logs[#logs + 1] = tostring(tag) .. "|" .. tostring(message) end,
  }
  for k, v in pairs(extra or {}) do o[k] = v end
  local Sl, rec = F.new(o)
  rec.holds, rec.logs = holds, logs
  rec.commands[#rec.commands + 1] = { "lock", "Lock the frames", function()
    rec.store.showOnlyInCombat = true
    rec.refreshed = rec.refreshed + 1
    rec.chat[#rec.chat + 1] = "locked"
  end }
  return Sl, rec
end

local DISABLED = slash.DISABLED_LINE_FORMAT:format("Ka0s Test Host", "/th enable")

test("sl perf: Slash is at minor 24 or later and exports PERF_HELD_LINE verbatim", function()
  T.assertTrue(slash.MINOR >= 24, "isPerfHeld arrived at minor 24")
  assertEqual(slash.MODULES.Slash, slash.MINOR)
  assertEqual(slash.PERF_HELD_LINE, PERF_LINE, "the collection's wording, with its trailing period")
  assertEqual(slash.STRINGS.PERF_HELD, PERF_LINE, "and the locale key a host's L may carry")
  T.assertLibraryConstant(PERF_LINE, "LibKa0s-Slash-1.0", "PERF_HELD_LINE")
end)

test("sl perf: a feature verb under the perf hold alone prints exactly the perf line and writes nothing", function()
  -- red under: Slash minor 23, whose gate read isEnabled alone (the verb ran and wrote)
  local Sl, rec = host()
  rec.holds.perf = true
  Sl:OnSlash("lock")
  assertEqual(#rec.chat, 1, "exactly one line: " .. table.concat(rec.chat, " || "))
  assertEqual(rec.chat[1], PERF_LINE, "the perf line")
  T.assertTrue(rec.chat[1] ~= DISABLED, "and not the disabled line")
  T.assertTrue(not plain(rec.chat[1]):find("enable", 1, true), "it names no command")
  assertEqual(rec.refreshed, 0, "no write seam reached")
  assertEqual(rec.store.showOnlyInCombat, false, "nothing stored")
  assertEqual(rec.logs[#rec.logs], "Cmd|refused lock: perf", "one Cmd line names the guard")
  assertEqual(Sl:PerfHeldLine(), PERF_LINE, "the instance answers the line too")
end)

test("sl perf: both holds taken, the disabled line wins", function()
  local Sl, rec = host()
  rec.holds.perf, rec.holds.disabled = true, true
  Sl:OnSlash("lock")
  assertEqual(#rec.chat, 1, "exactly one line")
  assertEqual(rec.chat[1], DISABLED, "the disabled line, since /<slash> enable is still a step to take")
  assertEqual(rec.refreshed, 0, "no write seam reached")
end)

test("sl perf: the live verbs and the schema CLI answer normally under the perf hold", function()
  local Sl, rec = host()
  rec.holds.perf = true
  Sl:OnSlash("config")
  assertEqual(rec.chat[1], "opened", "config opens the panel")
  rec.chat = {}
  Sl:OnSlash("version")
  assertEqual(plain(rec.chat[1]), "v1.2.3", "version prints")
  rec.chat = {}
  Sl:OnSlash("set showOnlyInCombat true")
  assertEqual(rec.store.showOnlyInCombat, true, "set writes: the schema CLI is not a feature verb")
  rec.chat = {}
  Sl:OnSlash("")
  assertEqual(rec.chat[1], "opened", "the bare command still opens the panel")
  rec.chat = {}
  Sl:OnSlash("nosuchverb")
  assertEqual(plain(rec.chat[1]), "unknown command 'nosuchverb'", "a typo is still a typo")
end)

test("sl perf: a host that widens liveVerbs to its feature verb keeps it live under the perf hold", function()
  local verbs = {}
  for i, v in ipairs(slash.LIVE_VERBS) do verbs[i] = v end
  verbs[#verbs + 1] = "lock"
  local Sl, rec = host({ liveVerbs = verbs })
  rec.holds.perf = true
  Sl:OnSlash("lock")
  assertEqual(rec.chat[1], "locked", "the host declined the SHOULD, so the verb acts")
end)

test("sl perf: the perf hold released, the feature verb acts again (asked at dispatch, never cached)", function()
  local Sl, rec = host()
  rec.holds.perf = true
  Sl:OnSlash("lock")
  rec.holds.perf = false
  rec.chat = {}
  Sl:OnSlash("lock")
  assertEqual(rec.chat[1], "locked")
  assertEqual(rec.refreshed, 1)
end)

test("sl perf: an absent isPerfHeld leaves the dispatcher as it was at minor 23", function()
  local Sl, rec = host({ isPerfHeld = false })
  rec.holds.perf = true
  Sl:OnSlash("lock")
  assertEqual(rec.chat[1], "locked", "no field, no perf gate")
end)

test("sl perf: isPerfHeld works without isEnabled, and needs no brandName", function()
  local held = true
  local Sl, rec = F.new({ isPerfHeld = function() return held end })
  rec.commands[#rec.commands + 1] = { "lock", "Lock", function() rec.chat[#rec.chat + 1] = "locked" end }
  Sl:OnSlash("lock")
  assertEqual(rec.chat[1], PERF_LINE)
end)

test("sl perf: a host locale's PERF_HELD reaches the line, as every other Slash string", function()
  local Sl, rec = host({ L = { PERF_HELD = "Pendant une capture : indisponible." } })
  rec.holds.perf = true
  Sl:OnSlash("lock")
  assertEqual(rec.chat[1], "Pendant une capture : indisponible.")
end)
