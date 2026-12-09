-- tests/test_sim_doc_contract.lua -- the current LibKa0s-Sim-1.0 document's host contract agrees
-- with the standard's preview-mode (LG-01 of Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/,
-- its G-02).
--
-- Through v1.129.0 the Sim document still called the simulator slash-only with no launcher entry
-- (H7, the C.11 ruling, a "Not in Sim-1.0" row), forbade a schema row for the step delay, gave the
-- v2.86.0 marker ("the title or a W.TestStrip label"), left each host to say which world rules its
-- refusal covers, and told a library-absent host to degrade to a copy of the sample rows. preview-mode
-- overtook all five (v2.99.0 three surfaces, options-ui-§21's step-delay row, v2.110.0 docked strip,
-- the refusal bullet, Sample characters after rule 6). A host following the library document shipped
-- a non-compliant simulator. These cases keep the stale contract from coming back: they read the
-- document the live `lib.MODULES` names, the one test_versioning derives, and SimTimeline.lua's
-- comments, which repeated two of the phrases.

local T = _G.LK_TEST
local test, assertTrue = T.test, T.assertTrue

local function readFile(path)
  local f = assert(io.open(path, "rb"), "cannot open " .. path)
  local s = f:read("*a")
  f:close()
  return s
end

local function currentDocPath()
  local sim = T.sim
  local M = sim.MODULES
  local key = table.concat({ M.Sim, M.SimTimeline, M.SimPanel, M.SimPanelRender }, ".")
  return "docs/api/Sim/version-" .. key .. "-docs.md"
end

-- Phrases of the overtaken contract, each matched case-insensitively and plain.
local STALE = {
  "no launcher entry",
  "never a schema row",
  "with no schema row",
  "the title or a",
  "a copy of the rows above",
  "the world rules that apply",
  "slash-only",
}

local function staleHits(text)
  local low, hits = text:lower(), {}
  for _, phrase in ipairs(STALE) do
    if low:find(phrase, 1, true) then hits[#hits + 1] = phrase end
  end
  return hits
end

test("sim doc contract: the current Sim document carries none of the overtaken host-contract phrases", function()
  local path = currentDocPath()
  local hits = staleHits(readFile(path))
  assertTrue(#hits == 0, path .. " still says: " .. table.concat(hits, "; "))
end)

test("sim doc contract: the current Sim document names the three surfaces and the docked cyan strip", function()
  local text = readFile(currentDocPath())
  assertTrue(text:find("Three surfaces onto one handler", 1, true) ~= nil, "H7 names the three surfaces")
  assertTrue(text:find("Unsaved (C.11, narrowed)", 1, true) ~= nil, "the C.11 ruling is the narrowed one")
  assertTrue(text:find('`kind = "sim"`', 1, true) ~= nil, "H8 names the cyan TestStrip flavor")
  assertTrue(text:find("draws no named sample person", 1, true) ~= nil,
    "What a consumer owes says a library-absent load draws no named sample person")
end)

test("sim doc contract: SimTimeline.lua's comments carry no slash-only or never-a-schema-row wording", function()
  local low = readFile("LibKa0s/SimTimeline.lua"):lower()
  assertTrue(not low:find("slash only", 1, true), "SimTimeline.lua says 'Slash only'")
  assertTrue(not low:find("slash-only", 1, true), "SimTimeline.lua says 'slash-only'")
  assertTrue(not low:find("never a schema row", 1, true), "SimTimeline.lua says 'never a schema row'")
  assertTrue(not low:find("no launcher entry", 1, true), "SimTimeline.lua says 'no launcher entry'")
end)
