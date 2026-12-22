-- tests/test_export_chat.lua -- LibKa0s-Export-1.0's chat send, ExportChat.lua minor 1 (FU-LK-163 of
-- Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS/, LibKa0s#163, the owner's C7). Ka0s MultiMeters'
-- Print to Chat send (its modules/Export.lua `Send`, `SendDelay`, `NeedsHardwareEvent`, `TargetName`,
-- `ResolveChannel` and `NoteSystemMessage`, and their cases in its tests/test_export.lua), promoted.
--
-- Headless on the kit's client: a "timer" is a `mocks.__fireTimers` pass, the sender is the `sender`
-- seam, and the unit and instance reads are the mock's, set and put back by each case.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local E, mocks = T.export, T.mocks

--- Run `fn(sent, printed, sender)` with a recording sender and printer, out of any instance, with no
--- target; the unit reads, the instance read and the timer queue are put back after.
local function with(fn)
  local saved = {
    exists = mocks.__unitExists.target, inInstance = mocks.__context.inInstance,
    isPlayer = rawget(mocks, "UnitIsPlayer"), getName = rawget(mocks, "GetUnitName"),
    unitName = mocks.UnitName, err = rawget(mocks, "ERR_CHAT_PLAYER_NOT_FOUND_S"),
  }
  mocks.__fireTimers()
  mocks.__context.inInstance = false
  mocks.__unitExists.target = false
  local sent, printed = {}, {}
  local sender = function()
    return function(msg, chatType, lang, to) sent[#sent + 1] = { msg = msg, chatType = chatType, lang = lang, to = to } end
  end
  local ok, err = pcall(fn, sent, printed, sender)
  mocks.__unitExists.target = saved.exists
  mocks.__context.inInstance = saved.inInstance
  rawset(mocks, "UnitIsPlayer", saved.isPlayer)
  rawset(mocks, "GetUnitName", saved.getName)
  mocks.UnitName = saved.unitName
  rawset(mocks, "ERR_CHAT_PLAYER_NOT_FOUND_S", saved.err)
  mocks.__fireTimers()
  if not ok then error(err, 0) end
end

local function ctest(name, fn) test(name, function() with(fn) end) end

local function lines(n)
  local out = {}
  for i = 1, n do out[i] = "line " .. i end
  return out
end

local function spec(printed, sender, extra)
  local s = { print = function(line) printed[#printed + 1] = line end, sender = sender }
  for k, v in pairs(extra or {}) do s[k] = v end
  return s
end

--- A target the mock answers as a player, `name` from GetUnitName("target", true).
local function playerTarget(name)
  mocks.__unitExists.target = true
  rawset(mocks, "UnitIsPlayer", function(unit) return unit == "target" end)
  rawset(mocks, "GetUnitName", function(unit, realm)
    if unit == "target" and realm == true then return name end
    return nil
  end)
end

-- -- the surface ---------------------------------------------------------------------------------

test("export chat: ExportChat is at minor 1, paired on the shell; the constants are MultiMeters'", function()
  assertEqual(E.MODULES.ExportChat, 1)
  assertEqual(E.__chatMinor, 1)
  assertEqual(E.__chatShellMinor, E.MINOR)
  assertEqual(E.CHAT_STAGGER, 0.3)
  assertEqual(E.CHAT_BATCH, 5)
  assertEqual(E.CHAT_BATCH_GAP, 1.0)
  assertEqual(E.CHAT_MAX_BYTES, 255)
  assertTrue(E.CHAT_HW.SAY and E.CHAT_HW.YELL and E.CHAT_HW.CHANNEL, "the three hardware-event types")
  assertNil(E.CHAT_HW.PARTY)
  local keys = {}
  for i, row in ipairs(E.CHAT_CHANNELS) do keys[i] = row.key end
  assertEqual(table.concat(keys, ","), "SAY,PARTY,RAID,INSTANCE_CHAT,GUILD,WHISPER,TARGET,SELF")
  assertTrue(E.ChatChannel("WHISPER").needsName)
  assertTrue(E.ChatChannel("TARGET").usesTarget)
  assertEqual(E.ChatChannel("TARGET").chatType, "WHISPER")
  assertTrue(E.ChatChannel("SELF").selfOnly)
  assertNil(E.ChatChannel("SELF").chatType)
  assertNil(E.ChatChannel("AUTO"), "a key the list does not hold")
  for _, key in ipairs({ "noName", "noTarget", "notPlayer", "burstWarn", "sent", "notFound", "noSender" }) do
    assertEqual(type(E.CHAT_STRINGS[key]), "string", key)
  end
end)

test("export chat: ChatDelay staggers 0.3 s and adds 1 s after every 5 lines; 41 lines take 20 s", function()
  assertEqual(E.ChatDelay(1), 0)
  assertEqual(E.ChatDelay(0), 0)
  assertEqual(E.ChatDelay(nil), 0)
  assertTrue(math.abs(E.ChatDelay(2) - 0.3) < 1e-9)
  assertTrue(math.abs(E.ChatDelay(5) - 1.2) < 1e-9)
  assertTrue(math.abs(E.ChatDelay(6) - 2.5) < 1e-9, "the first batch gap")
  assertTrue(math.abs(E.ChatDelay(41) - 20) < 1e-9)
end)

ctest("export chat: ChatNeedsHardware is CHANNEL always, SAY and YELL outdoors, nothing else", function()
  assertTrue(E.ChatNeedsHardware("SAY"))
  assertTrue(E.ChatNeedsHardware("YELL"))
  assertTrue(E.ChatNeedsHardware("CHANNEL"))
  assertFalse(E.ChatNeedsHardware("PARTY"))
  assertFalse(E.ChatNeedsHardware("WHISPER"))
  mocks.__context.inInstance = true
  assertFalse(E.ChatNeedsHardware("SAY"), "SAY is exempt in an instance")
  assertFalse(E.ChatNeedsHardware("YELL"))
  assertTrue(E.ChatNeedsHardware("CHANNEL"), "CHANNEL never is")
end)

test("export chat: ChatCut keeps a short line and cuts a long one to 255 bytes on a character boundary", function()
  assertEqual(E.ChatCut("short"), "short")
  local exact = string.rep("a", 255)
  assertEqual(E.ChatCut(exact), exact)
  local cut = E.ChatCut(string.rep("a", 300))
  assertEqual(#cut, 255)
  assertEqual(cut:sub(-3), "...")
  -- An em dash (3 bytes) straddling byte 252: the whole character goes.
  local long = string.rep("a", 251) .. "\226\128\148" .. string.rep("b", 20)
  local c2 = E.ChatCut(long)
  assertTrue(#c2 <= 255)
  assertEqual(c2, string.rep("a", 251) .. "...", "no half character is sent")
  assertEqual(E.ChatCut(12), "12")
end)

-- -- the recipient --------------------------------------------------------------------------------

ctest("export chat: ChatRecipient refuses a blank whisper name and trims a real one", function()
  local row = E.ChatChannel("WHISPER")
  local ct, to, why = E.ChatRecipient(row, "   ")
  assertNil(ct)
  assertNil(to)
  assertEqual(why, "Enter a name to whisper to.")
  ct, to, why = E.ChatRecipient(row, "  Mockflame-Mockrealm ")
  assertEqual(ct, "WHISPER")
  assertEqual(to, "Mockflame-Mockrealm")
  assertNil(why)
  local _, _, mine = E.ChatRecipient(row, nil, { noName = "Name, please." })
  assertEqual(mine, "Name, please.", "the host's sentence")
  ct, to, why = E.ChatRecipient(E.ChatChannel("SELF"), "x")
  assertNil(ct); assertNil(to); assertNil(why)
  ct = E.ChatRecipient(E.ChatChannel("RAID"))
  assertEqual(ct, "RAID")
end)

ctest("export chat: Whisper my target reads the target at the send: none, not a player, Name-Realm", function()
  local row = E.ChatChannel("TARGET")
  local _, _, why = E.ChatRecipient(row)
  assertEqual(why, "You have no target to whisper to.")
  mocks.__unitExists.target = true
  rawset(mocks, "UnitIsPlayer", function() return false end)
  _, _, why = E.ChatRecipient(row)
  assertEqual(why, "Your target is not a player.")
  playerTarget("Mockflame-Otherrealm")
  local ct, to = E.ChatRecipient(row)
  assertEqual(ct, "WHISPER")
  assertEqual(to, "Mockflame-Otherrealm", "GetUnitName with the realm")
  rawset(mocks, "GetUnitName", function() return nil end)
  mocks.UnitName = function(unit) return unit == "target" and "Plainname" or "Testchar" end
  ct, to = E.ChatRecipient(row)
  assertEqual(ct, "WHISPER")
  assertEqual(to, "Plainname", "UnitName when GetUnitName answers nothing")
end)

-- -- the send ------------------------------------------------------------------------------------

ctest("export chat: Self only prints every line through `print` and sends nothing", function(sent, printed, sender)
  local send = E.ChatSend(lines(3), spec(printed, sender, { channel = "SELF" }))
  assertEqual(send.mode, "self")
  assertEqual(#sent, 0)
  assertEqual(table.concat(printed, "|"), "line 1|line 2|line 3")
  assertFalse(send:IsSending())
  local other = E.ChatSend(lines(1), spec(printed, sender, { channel = "AUTO" }))
  assertEqual(other.mode, "self", "a key the list does not hold is Self only")
  assertEqual(#sent, 0)
  local none, why = E.ChatSend({}, spec(printed, sender, { channel = "RAID" }))
  assertNil(none); assertNil(why)
end)

ctest("export chat: no sender prints locally after one notice; Self only says nothing extra", function(sent, printed)
  local send = E.ChatSend(lines(2), spec(printed, function() return nil end, { channel = "RAID" }))
  assertEqual(send.mode, "local")
  assertEqual(#sent, 0)
  assertEqual(printed[1], E.CHAT_STRINGS.noSender)
  assertEqual(printed[2], "line 1")
  assertEqual(#printed, 3)
end)

ctest("export chat: a party send goes line 1 in the call and the rest on the stagger", function(sent, printed, sender)
  local send = E.ChatSend(lines(7), spec(printed, sender, { channel = "PARTY" }))
  assertEqual(send.mode, "staggered")
  assertEqual(#sent, 1, "line 1 inside the call")
  assertEqual(sent[1].msg, "line 1")
  assertEqual(sent[1].chatType, "PARTY")
  assertTrue(send:IsSending())
  local delays = {}
  for i, t in ipairs(mocks.__timers) do delays[i] = t.delay end
  assertEqual(#delays, 6)
  assertTrue(math.abs(delays[1] - 0.3) < 1e-9)
  assertTrue(math.abs(delays[5] - 2.5) < 1e-9, "line 6 after the batch gap")
  mocks.__fireTimers()
  assertEqual(#sent, 7)
  assertEqual(sent[7].msg, "line 7")
  assertFalse(send:IsSending(), "the tail is out")
  assertEqual(#printed, 0, "nothing printed for a group send")
end)

ctest("export chat: Say outdoors goes all at once inside the call, warned above five lines", function(sent, printed, sender)
  local send = E.ChatSend(lines(5), spec(printed, sender, { channel = "SAY" }))
  assertEqual(send.mode, "burst")
  assertEqual(#sent, 5)
  assertEqual(#printed, 0, "five lines: no warning")
  assertEqual(#mocks.__timers, 0, "nothing queued")
  sent[#sent] = nil
  for i = #sent, 1, -1 do sent[i] = nil end
  E.ChatSend(lines(6), spec(printed, sender, { channel = "SAY" }))
  assertEqual(#sent, 6)
  assertEqual(printed[1], E.CHAT_STRINGS.burstWarn:format(6), "the warning comes first")
  mocks.__context.inInstance = true
  for i = #sent, 1, -1 do sent[i] = nil end
  local inside = E.ChatSend(lines(6), spec(printed, sender, { channel = "SAY" }))
  assertEqual(inside.mode, "staggered", "in an instance Say staggers")
  assertEqual(#sent, 1)
end)

ctest("export chat: a client with no C_Timer sends every line at once", function(sent, printed, sender)
  local saved = mocks.C_Timer
  mocks.C_Timer = nil
  local ok, err = pcall(function()
    local send = E.ChatSend(lines(4), spec(printed, sender, { channel = "GUILD" }))
    assertEqual(send.mode, "burst")
    assertEqual(#sent, 4)
    assertEqual(#printed, 0, "no warning: GUILD is no hardware-event type")
  end)
  mocks.C_Timer = saved
  if not ok then error(err, 0) end
end)

ctest("export chat: a whisper with no name is refused through print and sends nothing", function(sent, printed, sender)
  local send, why = E.ChatSend(lines(2), spec(printed, sender, { channel = "WHISPER", target = " " }))
  assertNil(send)
  assertEqual(why, E.CHAT_STRINGS.noName)
  assertEqual(table.concat(printed, "|"), E.CHAT_STRINGS.noName)
  assertEqual(#sent, 0)
  local ok = E.ChatSend(lines(1), spec(printed, sender, { channel = "WHISPER", target = " Bob " }))
  assertEqual(ok.target, "Bob")
  assertEqual(sent[1].to, "Bob")
  assertEqual(sent[1].chatType, "WHISPER")
end)

ctest("export chat: Whisper my target sends to the target's Name-Realm, refusing no target", function(sent, printed, sender)
  local none, why = E.ChatSend(lines(1), spec(printed, sender, { channel = "TARGET" }))
  assertNil(none)
  assertEqual(why, E.CHAT_STRINGS.noTarget)
  playerTarget("Mockflame-Otherrealm")
  local send = E.ChatSend(lines(1), spec(printed, sender, { channel = "TARGET" }))
  assertEqual(send.chatType, "WHISPER")
  assertEqual(sent[1].to, "Mockflame-Otherrealm")
end)

ctest("export chat: each line sent is cut to 255 bytes; a printed line is not", function(sent, printed, sender)
  local long = string.rep("x", 400)
  E.ChatSend({ long }, spec(printed, sender, { channel = "PARTY" }))
  assertEqual(#sent[1].msg, 255)
  E.ChatSend({ long }, spec(printed, sender, { channel = "SELF" }))
  assertEqual(#printed[1], 400)
end)

ctest("export chat: a new send handed the last one as supersede cancels its queued tail", function(sent, printed, sender)
  local first = E.ChatSend(lines(6), spec(printed, sender, { channel = "RAID" }))
  assertTrue(first:IsSending())
  local second = E.ChatSend(lines(2), spec(printed, sender, { channel = "PARTY", supersede = first }))
  assertFalse(first:IsSending(), "the first tail is dropped")
  mocks.__fireTimers()
  local raid = 0
  for _, s in ipairs(sent) do if s.chatType == "RAID" then raid = raid + 1 end end
  assertEqual(raid, 1, "only the first send's line 1 reached the raid")
  assertFalse(second:IsSending())
  assertEqual(#sent, 3)
end)

ctest("export chat: Cancel drops the tail and says whether there was one; the latch drops it too", function(sent, printed, sender)
  local send = E.ChatSend(lines(4), spec(printed, sender, { channel = "RAID" }))
  assertTrue(send:Cancel("test"))
  assertFalse(send:Cancel("again"), "nothing left to drop")
  mocks.__fireTimers()
  assertEqual(#sent, 1)
  local down = false
  local latch = { IsDown = function() return down end }
  local s2 = E.ChatSend(lines(4), spec(printed, sender, { channel = "RAID", lifecycle = latch }))
  down = true
  mocks.__fireTimers()
  assertEqual(#sent, 2, "the stand-down sends nothing more")
  assertFalse(s2:IsSending())
end)

ctest("export chat: the server's no-such-player line cancels a whisper's tail and says so once", function(sent, printed, sender)
  rawset(mocks, "ERR_CHAT_PLAYER_NOT_FOUND_S", "Kein Spieler namens '%s' ist online.")
  local send = E.ChatSend(lines(5), spec(printed, sender, { channel = "WHISPER", target = "Nobody",
    noteSystem = false }))
  assertFalse(send:NoteSystemMessage("Kein Spieler namens 'Somebody' ist"), "another line")
  assertFalse(send:NoteSystemMessage(42))
  assertTrue(send:NoteSystemMessage("Kein Spieler namens 'Nobody' ist online."), "the localized line")
  assertEqual(printed[#printed], E.CHAT_STRINGS.notFound:format("Nobody"))
  assertFalse(send:IsSending())
  mocks.__fireTimers()
  assertEqual(#sent, 1, "the tail never went")
  assertFalse(send:NoteSystemMessage("Kein Spieler namens 'Nobody' ist online."), "once")
  local party = E.ChatSend(lines(3), spec(printed, sender, { channel = "PARTY" }))
  assertFalse(party:NoteSystemMessage("Kein Spieler namens 'Nobody' ist online."), "not a whisper")
end)

ctest("export chat: noteSystem auto listens for CHAT_MSG_SYSTEM only while a whisper tail is queued", function(_, printed, sender)
  local send = E.ChatSend(lines(4), spec(printed, sender, { channel = "WHISPER", target = "Ghost" }))
  local f = E.__chatListener
  assertTrue(f ~= nil, "the library's listener")
  assertTrue(f:IsEventRegistered("CHAT_MSG_SYSTEM"), "armed with the tail")
  local msg = (mocks.ERR_CHAT_PLAYER_NOT_FOUND_S or "No player named \"%s\" is currently playing."):format("Ghost")
  f:__fire("OnEvent", "CHAT_MSG_SYSTEM", msg)
  assertFalse(send:IsSending(), "the listener canceled it")
  assertFalse(f:IsEventRegistered("CHAT_MSG_SYSTEM"), "and let go")
  assertEqual(printed[#printed], E.CHAT_STRINGS.notFound:format("Ghost"))
  local done = E.ChatSend(lines(2), spec(printed, sender, { channel = "WHISPER", target = "Real" }))
  assertTrue(f:IsEventRegistered("CHAT_MSG_SYSTEM"))
  mocks.__fireTimers()
  assertFalse(done:IsSending())
  assertFalse(f:IsEventRegistered("CHAT_MSG_SYSTEM"), "a finished tail lets go")
  E.ChatSend(lines(1), spec(printed, sender, { channel = "WHISPER", target = "Real" }))
  assertFalse(f:IsEventRegistered("CHAT_MSG_SYSTEM"), "one line queues nothing to watch")
end)

test("export chat: a later copy's ExportChat keeps the listener's sends: the event still reaches them", function()
  -- Two vendored copies: Export.lua at a higher minor re-runs ExportChat.lua, whose file-local state
  -- is new; the listener frame is the library's and was made by the first copy's send (FU-LK-REV).
  local Loader = T.loader
  local m = dofile("tests/wow_mock.lua")()
  for _, f in ipairs({ "Core", "Export", "ExportChat" }) do Loader.load("LibKa0s/" .. f .. ".lua", nil, m) end
  -- The first copy sends a whisper dump before the later copy loads (a load-on-demand addon), so the
  -- listener frame is made by, and its handler closed over, the first copy.
  local first = m.LibStub("LibKa0s-Export-1.0").ChatSend({ "x", "y" }, { channel = "WHISPER", target = "Real",
    sender = function() return function() end end })
  assertTrue(first:IsSending())
  m.__fireTimers()
  assertFalse(first:IsSending())
  local src, hits = Loader.readFile("LibKa0s/Export.lua"):gsub(
    'local MAJOR, MINOR = "LibKa0s%-Export%-1%.0", (%d+)',
    function(n) return ('local MAJOR, MINOR = "LibKa0s-Export-1.0", %d'):format(tonumber(n) + 1) end)
  assertEqual(hits, 1, "Export.lua's minor line moved")
  Loader.loadSource(src, "Export.lua+1", nil, m)
  Loader.load("LibKa0s/ExportChat.lua", nil, m)
  local X = m.LibStub("LibKa0s-Export-1.0")
  assertEqual(X.__chatShellMinor, X.MINOR, "ExportChat re-ran on the newer shell")
  local printed, sent = {}, {}
  local send = X.ChatSend({ "a", "b", "c" }, { channel = "WHISPER", target = "Ghost",
    print = function(line) printed[#printed + 1] = line end,
    sender = function() return function(msg) sent[#sent + 1] = msg end end })
  local f = X.__chatListener
  assertTrue(f:IsEventRegistered("CHAT_MSG_SYSTEM"), "armed with the tail")
  local template = rawget(m, "ERR_CHAT_PLAYER_NOT_FOUND_S") or "No player named \"%s\" is currently playing."
  f:__fire("OnEvent", "CHAT_MSG_SYSTEM", template:format("Ghost"))
  assertFalse(send:IsSending(), "the listener reached the later copy's send and canceled its tail")
  assertEqual(printed[#printed], X.CHAT_STRINGS.notFound:format("Ghost"))
  m.__fireTimers()
  assertEqual(#sent, 1, "the tail never went")
end)

ctest("export chat: the host's strings and its debug sink", function(sent, printed, sender)
  local traced = {}
  E.ChatSend(lines(3), spec(printed, sender, { channel = "RAID",
    debug = function(tag, message) traced[#traced + 1] = tag .. ":" .. message end }))
  assertEqual(traced[1], "Export:sent line 1 of 3 to RAID, the rest queued")
  mocks.__fireTimers()
  assertEqual(traced[2], "Export:sent the queued rest of a dump (2 lines) to RAID")
  local _, why = E.ChatSend(lines(1), spec(printed, sender, { channel = "WHISPER",
    strings = { noName = "Wem?" } }))
  assertEqual(why, "Wem?")
  assertEqual(#sent, 3)
end)

ctest("export chat: the client's sender is C_ChatInfo.SendChatMessage, else the global", function(_, printed)
  local got = {}
  local savedC, savedG = rawget(mocks, "C_ChatInfo"), rawget(mocks, "SendChatMessage")
  local ok, err = pcall(function()
    rawset(mocks, "C_ChatInfo", { SendChatMessage = function(msg, ct) got[#got + 1] = "C:" .. ct .. ":" .. msg end })
    rawset(mocks, "SendChatMessage", function(msg, ct) got[#got + 1] = "G:" .. ct .. ":" .. msg end)
    E.ChatSend({ "a" }, { channel = "PARTY", print = function(l) printed[#printed + 1] = l end })
    rawset(mocks, "C_ChatInfo", nil)
    E.ChatSend({ "b" }, { channel = "PARTY" })
  end)
  rawset(mocks, "C_ChatInfo", savedC)
  rawset(mocks, "SendChatMessage", savedG)
  if not ok then error(err, 0) end
  assertEqual(table.concat(got, ","), "C:PARTY:a,G:PARTY:b")
end)
