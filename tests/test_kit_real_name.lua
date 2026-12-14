-- tests/test_kit_real_name.lua -- Kit.guardRealName and Kit.assertNoRealName, the real-name check
-- (kit revision 75, LibKa0s#138).
--
-- WHAT IT PROVES. That the guard puts a sentinel identity behind every player-name reader the mock
-- has (Forever's surname included), leaves other units and absent readers alone, and puts it all
-- back; that the sentinel is reported wherever it was rendered (a frame's text, a font string, a
-- tooltip line, a paint region, chat, a noted sink), naming where and which part leaked; that a
-- fixture drawing LibKa0s-Sim-1.0's sample "you" is clean while one drawing UnitName("player") is
-- red; and that an error inside the fixture restores before it propagates.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Loader = (_G.LK_TEST and _G.LK_TEST.loader) or dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local MockClient = dofile("tests/_kit/mock_client.lua")
local installPaint = dofile("tests/_kit/mock_paint.lua")

local S = T.REAL_NAME

--- A fresh mock set with Core, Compat and Sim loaded, on `profile`.
local function env(profile)
  local M = buildMocks()
  Loader.load("LibKa0s/Core.lua", nil, M)
  Loader.load("LibKa0s/Compat.lua", nil, M)
  Loader.load("LibKa0s/Sim.lua", nil, M)
  MockClient.apply(M, profile or "retail")
  return M, M.LibStub("LibKa0s-Sim-1.0")
end

local function wheres(leaks)
  local out = {}
  for i, l in ipairs(leaks) do out[i] = l.where .. ":" .. l.found end
  return table.concat(out, ",")
end

test("real name: the kit publishes the check and its sentinel", function()
  assertEqual(type(T.guardRealName), "function")
  assertEqual(type(T.assertNoRealName), "function")
  assertEqual(type(S), "table")
  for _, k in ipairs({ "name", "surname", "realm" }) do assertEqual(type(S[k]), "string", k) end
end)

test("real name: the player's readers answer the sentinel, other units the reader they replaced", function()
  local M = env("retail")
  M.UnitFullName = function(unit) return "Other", "Elsewhere", unit end
  local g = T.guardRealName(M)
  local name, second = M.UnitName("player")
  assertEqual(name, S.name); assertNil(second, "Retail answers no surname")
  assertEqual(select(1, M.UnitFullName("player")), S.name)
  assertEqual(select(2, M.UnitFullName("player")), S.realm)
  assertEqual(M.UnitFullName("target"), "Other", "another unit reaches the reader it replaced")
  assertEqual(M.GetRealmName(), S.realm)
  assertEqual(M.__context.name, S.name)
  g:restore()
  assertEqual(M.UnitName("player"), "Testchar", "restored")
  assertEqual(M.GetRealmName(), "Testrealm", "restored")
  assertEqual(M.UnitFullName("player"), "Other", "restored")
end)

test("real name: on WoW Forever the player's name comes with the sentinel surname", function()
  local M = env("forever")
  local g = T.guardRealName(M)
  local name, surname = M.UnitName("player")
  assertEqual(name, S.name); assertEqual(surname, S.surname)
  g:restore()
end)

test("real name: a reader the mock does not have is not added", function()
  local M = env("retail")
  assertNil(M.GetNormalizedRealmName, "precondition: the base has none")
  local g = T.guardRealName(M)
  assertNil(M.GetNormalizedRealmName, "the guard leaves the code path a missing reader takes")
  g:restore()
end)

test("real name: the sentinel on a frame, a font string, a tooltip and in chat is reported, by where and part", function()
  -- red under: revision 74, where no member of this surface existed
  local M = env("retail")
  local g = T.guardRealName(M)
  local f = M.CreateFrame("Frame", "HostWindow")
  f:CreateFontString():SetText("Looter: " .. M.UnitName("player"))
  f:SetFormattedText("%s - %s", "x", M.GetRealmName())
  M.GameTooltip:AddLine("Fine line")
  M.GameTooltip:AddDoubleLine("You", M.UnitName("player"))
  M.DEFAULT_CHAT_FRAME:AddMessage("hello " .. M.UnitName("player"))
  g:note("host console", "nobody here")
  local leaks = g:leaks()
  g:restore()
  assertEqual(wheres(leaks), "HostWindow:name,HostWindow:realm,GameTooltip:name,chat:name")
end)

test("real name: the surname is reported as the surname, not the name", function()
  local M = env("forever")
  local g = T.guardRealName(M)
  local name, surname = M.UnitName("player")
  M.CreateFrame("Frame", "W"):SetText(name .. " " .. surname)
  M.CreateFrame("Frame", "V"):SetText("Mr " .. surname)
  local leaks = g:leaks()
  g:restore()
  assertEqual(wheres(leaks), "W:name,V:surname")
end)

test("real name: a fixture that draws the sample you is clean, one that draws the player is red", function()
  local M, Sim = env("retail")
  T.assertNoRealName(M, function()
    local you = Sim.SampleYouAs(nil, select(2, M.UnitClass("player")), 63)
    M.CreateFrame("Frame", "Header"):SetText("Zul'Gurub - " .. you.fullName)
  end)
  local ok, err = pcall(T.assertNoRealName, M, function()
    M.CreateFrame("Frame", "Header"):SetText("Zul'Gurub - " .. M.UnitName("player"))
  end)
  assertFalse(ok, "the real name reached a frame")
  assertTrue(tostring(err):find("Header (name): Zul'Gurub - " .. S.name, 1, true) ~= nil, tostring(err))
  assertTrue(tostring(err):find("SampleYou", 1, true) ~= nil, "the failure names the fix")
end)

test("real name: a frame's own text method still runs, and in-place frames are put back", function()
  local M = env("retail")
  local f = M.CreateFrame("Frame", "Own")
  local got
  rawset(f, "SetText", function(_, v) got = v; return "own" end)
  local g = T.guardRealName(M)
  g:watch(f)
  assertEqual(f:SetText(S.name), "own", "the frame's own SetText answered")
  assertEqual(got, S.name)
  local plain = M.CreateFrame("Frame")
  assertTrue(plain:SetText("x") == plain, "a frame with no SetText of its own answers itself")
  assertEqual(#g:leaks(), 1)
  g:restore()
  assertNil(rawget(M.GameTooltip, "AddLine"), "the tooltip's methods are the base's again")
  assertEqual(f:SetText("y"), "own", "the watched frame keeps its own method")
  assertNil(rawget(f, "__realNameGuard"))
end)

test("real name: a frame whose text method comes through its metatable still reaches it", function()
  -- red under: kit revision 75 as first written (LK-REV), which called only a RAW method and
  -- otherwise answered the frame, so a host mock keeping its methods on a metatable lost every line
  local M = env("retail")
  local lines = {}
  local tip = setmetatable({ __name = "HostTip" }, { __index = {
    AddLine = function(_, v) lines[#lines + 1] = v; return "added" end,
  } })
  local g = T.guardRealName(M)
  g:watch(tip)
  assertEqual(tip:AddLine(S.name), "added", "the metatable's AddLine answered")
  assertEqual(lines[1], S.name, "and kept the line")
  assertEqual(wheres(g:leaks()), "HostTip:name")
  g:restore()
  assertNil(rawget(tip, "AddLine"), "restore leaves the metatable's method in charge again")
  tip:AddLine("z")
  assertEqual(lines[2], "z")
end)

test("real name: a frame built before install is not watched until handed to watch()", function()
  local M = env("retail")
  local early = M.CreateFrame("Frame", "Early")
  local g = T.guardRealName(M)
  early:SetText(S.name)
  assertEqual(#g:leaks(), 0, "nothing recorded an unwatched frame")
  g:watch(early)
  early:SetText(S.name)
  assertEqual(wheres(g:leaks()), "Early:name")
  g:restore()
end)

test("real name: a paint region's text is read, and chat can be left out", function()
  local M = env("retail")
  installPaint(M)
  local g = T.guardRealName(M, { chat = false })
  local f = M.CreateFrame("Frame", "Painted")
  f:CreateFontString():SetText("by " .. S.name)
  M.DEFAULT_CHAT_FRAME:AddMessage(S.name)
  local leaks = g:leaks()
  g:restore()
  assertEqual(wheres(leaks), "Painted region:name")
end)

test("real name: an error inside the fixture restores the readers before it propagates", function()
  local M = env("retail")
  local ok, err = pcall(T.assertNoRealName, M, function() error("fixture broke", 0) end)
  assertFalse(ok)
  assertEqual(err, "fixture broke")
  assertEqual(M.UnitName("player"), "Testchar")
end)

test("real name: guardRealName and assertNoRealName refuse a bad argument", function()
  assertFalse(pcall(T.guardRealName, nil), "no mock set")
  assertFalse(pcall(T.assertNoRealName, {}, nil), "no fixture")
end)
