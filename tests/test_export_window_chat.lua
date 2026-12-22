-- tests/test_export_window_chat.lua -- LibKa0s-Export-1.0's export modal, minor 4 (FU-LK-163 of
-- Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS/, LibKa0s#163, the owner's C7): the host's rows,
-- the Channel and Whisper-to rows, Print to Chat, remembered choices, `available()` and a dataset's
-- refusal. Ka0s MultiMeters' modal cases (its tests/test_export_modal.lua: the selectors, the whisper
-- row's arithmetic, the refusals and the Say warning) moved onto the library's window. Every field
-- here is opt-in; tests/test_export_window_pin.lua holds a descriptor without them to minor 3's frame.
--
-- On the kit's fixture client, each frame given the readers these cases ask (as
-- tests/test_export_window.lua does); a timer is a `mocks.__fireTimers` pass.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local E, mocks = T.export, T.mocks
local FX = dofile("tests/fixture_export.lua")

local function decorate(f)
  local pts = {}
  rawset(f, "SetSize", function(self, w, h) rawset(self, "__xw", w); rawset(self, "__xh", h) end)
  rawset(f, "SetWidth", function(self, w) rawset(self, "__xw", w) end)
  rawset(f, "GetWidth", function(self) return rawget(self, "__xw") or 0 end)
  rawset(f, "SetHeight", function(self, h) rawset(self, "__xh", h) end)
  rawset(f, "GetHeight", function(self) return rawget(self, "__xh") or 0 end)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  rawset(f, "ClearAllPoints", function() for i = #pts, 1, -1 do pts[i] = nil end end)
  rawset(f, "GetPoint", function(_, i) return unpack(pts[i or 1] or {}) end)
  rawset(f, "GetNumPoints", function() return #pts end)
  rawset(f, "SetText", function(self, v) rawset(self, "__xtext", v) end)
  rawset(f, "GetText", function(self) return rawget(self, "__xtext") end)
  rawset(f, "SetEnabled", function(self, on) rawset(self, "__xenabled", on) end)
  rawset(f, "IsEnabled", function(self) return rawget(self, "__xenabled") ~= false end)
  return f
end

local function with(fn)
  local real = mocks.CreateFrame
  local saved = { exists = mocks.__unitExists.target, inInstance = mocks.__context.inInstance,
    isPlayer = rawget(mocks, "UnitIsPlayer"), getName = rawget(mocks, "GetUnitName") }
  mocks.CreateFrame = function(...) return decorate(real(...)) end
  mocks.__fireTimers()
  mocks.__context.inInstance = false
  mocks.__unitExists.target = false
  local ok, err = pcall(fn)
  mocks.CreateFrame = real
  mocks.__unitExists.target = saved.exists
  mocks.__context.inInstance = saved.inInstance
  rawset(mocks, "UnitIsPlayer", saved.isPlayer)
  rawset(mocks, "GetUnitName", saved.getName)
  mocks.__fireTimers()
  if not ok then error(err, 0) end
end

local function wtest(name, fn) test(name, function() with(fn) end) end

local seq = 0

local METRICS = { { value = "damage", label = "Damage" }, { value = "healing", label = "Healing" } }
local LINES = { { value = 3, label = "3" }, { value = 5, label = "5" }, { value = 10, label = "10" } }

--- A MultiMeters-shaped handle: CSV only with its Format row hidden, Metric and Lines rows, chat.
--- `h.sent`, `h.printed`, `h.built` (each chat.lines call's choices) and `h.store` (memory) record.
local function mmHandle(extra)
  seq = seq + 1
  local h = { sent = {}, printed = {}, built = {}, store = {}, sets = {} }
  local d = {
    addonName = "ExportChatHost" .. seq,
    hideSingleFormat = true,
    rows = {
      { key = "metric", label = "Metric: ", options = function() return METRICS end, default = "damage" },
      { key = "lines", label = "Lines: ", options = LINES, default = function() return 5 end },
    },
    memory = {
      get = function(key) return h.store[key] end,
      set = function(key, value)
        h.sets[#h.sets + 1] = key .. "=" .. tostring(value)
        if key == "format" then return nil end       -- refused: MultiMeters has no Format row
        h.store[key] = value
        return value
      end,
    },
    chat = {
      lines = function(_, choices)
        h.built[#h.built + 1] = choices
        local out = { "Header" }
        for i = 1, (choices.lines or 5) do out[#out + 1] = choices.metric .. " " .. i end
        return out
      end,
      print = function(line) h.printed[#h.printed + 1] = line end,
      sender = function()
        return function(msg, chatType, _, to) h.sent[#h.sent + 1] = { msg = msg, chatType = chatType, to = to } end
      end,
      headerLines = 1,
      noteSystem = false,
    },
  }
  for k, v in pairs(extra or {}) do d[k] = v end
  h.win = E.Window(d)
  h.d = d
  return h
end

local function view(extra)
  local v = { title = "Export", formats = { "csv" }, datasets = {
    { key = "segment", label = "Segment", get = function() return FX.moneyTable() end } } }
  for k, x in pairs(extra or {}) do v[k] = x end
  return v
end

local function top(region)
  local _, _, y = region:GetPoint(1)
  return y
end

-- -- layout O1 -----------------------------------------------------------------------------------

wtest("exportwindow chat: O1, the host rows then Channel then the two buttons; 86 + 32 per row", function()
  local h = mmHandle()
  assertTrue(h.win:Open(view()))
  local f = h.win:GetFrame()
  assertFalse(f.dataset:IsShown(), "one dataset")
  assertFalse(f.format:IsShown(), "one format and hideSingleFormat: no Format row")
  assertEqual(top(f.hostRows[1]), -40, "Metric")
  assertEqual(top(f.hostRows[2]), -72, "Lines")
  assertEqual(top(f.channel), -104, "Channel")
  assertFalse(f.whisper:IsShown(), "Self only: no Whisper-to row")
  local p, x, y = f.button:GetPoint(1)
  assertEqual(p, "TOPLEFT"); assertEqual(x, 16); assertEqual(y, -136)
  p, x, y = f.print:GetPoint(1)
  assertEqual(p, "TOPRIGHT"); assertEqual(x, -16); assertEqual(y, -136)
  assertEqual(f.button:GetWidth(), 166)
  assertEqual(f.print:GetWidth(), 166)
  assertEqual(f.print:GetText(), "Print to Chat")
  assertEqual(f:GetHeight(), 214)
  h.win:Hide()
end)

wtest("exportwindow chat: Whisper opens its row under Channel and the buttons move down one row", function()
  local h = mmHandle()
  assertTrue(h.win:Open(view()))
  local f = h.win:GetFrame()
  f.channel.onSelect("WHISPER")
  assertTrue(f.whisper:IsShown())
  assertEqual(top(f.whisper), -136)
  assertEqual(select(3, f.button:GetPoint(1)), -168)
  assertEqual(f:GetHeight(), 246)
  assertEqual(f.whisper.caption:GetText(), "Whisper to: ")
  f.channel.onSelect("TARGET")
  assertFalse(f.whisper:IsShown(), "Whisper my target names nobody")
  assertEqual(f:GetHeight(), 214)
  h.win:Hide()
end)

wtest("exportwindow chat: two datasets and four formats keep both rows above the host rows", function()
  local h = mmHandle({ hideSingleFormat = false })
  local v = view({ formats = nil, datasets = {
    { key = "a", label = "A", get = function() return FX.moneyTable() end },
    { key = "b", label = "B", get = function() return FX.moneyTable() end } } })
  assertTrue(h.win:Open(v))
  local f = h.win:GetFrame()
  assertEqual(top(f.dataset), -40)
  assertEqual(top(f.format), -72)
  assertEqual(top(f.hostRows[1]), -104)
  assertEqual(top(f.channel), -168)
  assertEqual(f:GetHeight(), 278)
  h.win:Hide()
end)

wtest("exportwindow chat: rows only, no chat: one full-width button and no channel", function()
  seq = seq + 1
  local win = E.Window({ addonName = "ExportRowsOnly" .. seq,
    rows = { { key = "k", label = "K: ", options = LINES } } })
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  assertNil(f.channel)
  assertNil(f.print)
  assertEqual(top(f.hostRows[1]), -72, "under the Format row")
  assertEqual(f.button:GetWidth(), 340)
  assertEqual(f:GetHeight(), 182)
  win:Hide()
end)

-- -- memory --------------------------------------------------------------------------------------

wtest("exportwindow chat: memory seeds the rows and the channel and takes every pick", function()
  local h = mmHandle()
  h.store.metric, h.store.lines, h.store.channel, h.store.whisperTo = "healing", 10, "WHISPER", "Bob"
  assertTrue(h.win:Open(view()))
  local f = h.win:GetFrame()
  assertEqual(f.hostRows[1]._value, "healing")
  assertEqual(f.hostRows[2]._value, 10)
  assertEqual(h.win:GetChannel(), "WHISPER")
  assertEqual(select(2, h.win:GetChannel()), "Bob")
  assertEqual(f.whisperBox:GetText(), "Bob")
  assertTrue(f.whisper:IsShown())
  assertEqual(#h.sets, 0, "an Open writes nothing")
  f.hostRows[1].onSelect("damage")
  f.channel.onSelect("RAID")
  assertEqual(h.store.metric, "damage")
  assertEqual(h.store.channel, "RAID")
  f.whisperBox:SetText("Alice")
  f.whisperBox:__fire("OnEnterPressed")
  assertEqual(h.store.whisperTo, "Alice", "Enter stores the name")
  f.whisperBox:SetText("Carol")
  f.whisperBox:__fire("OnEditFocusLost")
  assertEqual(h.store.whisperTo, "Carol", "and so does losing focus")
  h.win:Hide()
end)

wtest("exportwindow chat: a stored value the view does not offer falls back to the default, then the first", function()
  local h = mmHandle()
  h.store.metric, h.store.lines, h.store.channel = "absorbs", 7, "AUTO"
  assertTrue(h.win:Open(view()))
  local f = h.win:GetFrame()
  assertEqual(f.hostRows[1]._value, "damage", "the row's default")
  assertEqual(f.hostRows[2]._value, 5, "a function default")
  assertEqual(h.win:GetChannel(), "SELF", "a channel the list lacks is Self only")
  h.win:Hide()
end)

wtest("exportwindow chat: a refused set leaves the session's copy; format and dataset reach memory", function()
  seq = seq + 1
  local store, sets = {}, {}
  local win = E.Window({ addonName = "ExportMem" .. seq, memory = {
    get = function(k) return store[k] end,
    set = function(k, v) sets[#sets + 1] = k; if k ~= "format" then store[k] = v end end,
  } })
  local v = { title = "T", datasets = {
    { key = "a", label = "A", get = function() return FX.moneyTable() end },
    { key = "b", label = "B", get = function() return FX.moneyTable() end } } }
  assertTrue(win:Open(v))
  local f = win:GetFrame()
  f.format.onSelect("tsv")
  f.dataset.onSelect("b")
  assertEqual(table.concat(sets, ","), "format,dataset:T")
  assertEqual(store["dataset:T"], "b")
  win:Hide()
  assertTrue(win:Open(v))
  local fmt, key = win:GetChoice()
  assertEqual(fmt, "tsv", "the refused format comes from the session")
  assertEqual(key, "b")
  store.format = "markdown"
  store["dataset:T"] = "a"
  assertTrue(win:Open(v))
  fmt, key = win:GetChoice()
  assertEqual(fmt, "markdown", "the host's stored format wins")
  assertEqual(key, "a")
  win:Hide()
end)

-- -- print to chat -------------------------------------------------------------------------------

wtest("exportwindow chat: Print builds the host's lines from the choices and prints Self only", function()
  local h = mmHandle()
  h.store.metric, h.store.lines = "healing", 3
  assertTrue(h.win:Open(view()))
  local send = h.win:Print()
  assertEqual(send.mode, "self")
  local c = h.built[1]
  assertEqual(c.metric, "healing")
  assertEqual(c.rows.lines, 3)
  assertEqual(c.channel, "SELF")
  assertEqual(c.format, "csv")
  assertEqual(c.dataset, "segment")
  assertEqual(table.concat(h.printed, "|"), "Header|healing 1|healing 2|healing 3", "no confirmation on Self only")
  assertEqual(#h.sent, 0)
  h.win:Hide()
end)

wtest("exportwindow chat: a group send goes line 1 in the click, is confirmed, and survives a hide", function()
  local h = mmHandle()
  h.store.channel = "RAID"
  assertTrue(h.win:Open(view()))
  h.win:GetFrame().print:__fire("OnClick")
  assertEqual(#h.sent, 1, "line 1 inside the click")
  assertEqual(h.sent[1].chatType, "RAID")
  assertEqual(h.printed[#h.printed], "Exported 5 rows to chat.", "the header is not counted")
  assertTrue(h.win:IsSending())
  h.win:Hide()
  h.win:GetFrame():__fire("OnHide")
  assertTrue(h.win:IsSending(), "a hide does not cancel the send")
  mocks.__fireTimers()
  assertEqual(#h.sent, 6)
  assertFalse(h.win:IsSending())
end)

wtest("exportwindow chat: CancelSend and a second Print drop the queued tail", function()
  local h = mmHandle()
  h.store.channel = "PARTY"
  assertTrue(h.win:Open(view()))
  h.win:Print()
  assertTrue(h.win:CancelSend())
  assertFalse(h.win:CancelSend())
  mocks.__fireTimers()
  assertEqual(#h.sent, 1)
  h.win:Print()
  h.win:Print()
  mocks.__fireTimers()
  assertEqual(#h.sent, 1 + 1 + 6, "the first tail superseded by the second send")
  h.win:Hide()
end)

wtest("exportwindow chat: a blank whisper is refused before any line is built", function()
  local h = mmHandle()
  h.store.channel = "WHISPER"
  assertTrue(h.win:Open(view()))
  local send, why = h.win:Print()
  assertNil(send)
  assertEqual(why, "Enter a name to whisper to.")
  assertEqual(#h.built, 0, "the host's lines are never asked for")
  assertEqual(h.printed[1], why)
  h.win:Print("WHISPER", "Bob")
  assertEqual(h.sent[1].to, "Bob")
  h.win:CancelSend()
  h.win:Hide()
end)

wtest("exportwindow chat: Whisper my target refuses no target and a non-player, then sends to Name-Realm", function()
  local h = mmHandle({ strings = { notPlayer = "Kein Spieler." } })
  h.store.channel = "TARGET"
  assertTrue(h.win:Open(view()))
  local _, why = h.win:Print()
  assertEqual(why, "You have no target to whisper to.")
  mocks.__unitExists.target = true
  rawset(mocks, "UnitIsPlayer", function() return false end)
  _, why = h.win:Print()
  assertEqual(why, "Kein Spieler.", "the host's sentence")
  assertEqual(#h.built, 0)
  rawset(mocks, "UnitIsPlayer", function() return true end)
  rawset(mocks, "GetUnitName", function(_, realm) return realm and "Mock-Realm" or "Mock" end)
  h.win:Print()
  assertEqual(h.sent[1].to, "Mock-Realm")
  h.win:CancelSend()
  h.win:Hide()
end)

wtest("exportwindow chat: lines answering nil and a reason print the reason and send nothing", function()
  local h = mmHandle()
  h.d.chat.lines = function() return nil, "There is nothing to export." end
  h.store.channel = "RAID"
  assertTrue(h.win:Open(view()))
  local send, why = h.win:Print()
  assertNil(send)
  assertEqual(why, "There is nothing to export.")
  assertEqual(h.printed[1], why)
  assertEqual(#h.sent, 0)
  h.win:Hide()
end)

wtest("exportwindow chat: Say outdoors warns above five lines and sends them all in the click", function()
  local h = mmHandle()
  h.store.channel, h.store.lines = "SAY", 10
  assertTrue(h.win:Open(view()))
  h.win:Print()
  assertEqual(#h.sent, 11)
  assertEqual(h.printed[1], E.CHAT_STRINGS.burstWarn:format(11))
  h.win:Hide()
end)

wtest("exportwindow chat: NoteSystemMessage cancels a whisper's tail for a host that feeds it", function()
  local h = mmHandle()
  h.store.channel, h.store.whisperTo = "WHISPER", "Nobody"
  assertTrue(h.win:Open(view()))
  h.win:Print()
  local msg = ("No player named \"%s\" is currently playing."):format("Nobody")
  if type(rawget(mocks, "ERR_CHAT_PLAYER_NOT_FOUND_S")) == "string" then
    msg = mocks.ERR_CHAT_PLAYER_NOT_FOUND_S:format("Nobody")
  end
  assertTrue(h.win:NoteSystemMessage(msg))
  assertFalse(h.win:IsSending())
  assertEqual(h.printed[#h.printed], E.CHAT_STRINGS.notFound:format("Nobody"))
  h.win:Hide()
end)

wtest("exportwindow chat: the chat path is never stepped, even over a stepped dataset", function()
  local h = mmHandle()
  h.store.channel = "PARTY"
  local v = view({ datasets = { { key = "big", label = "Big", prepare = function() return true, FX.moneyTable() end } } })
  assertTrue(h.win:Open(v))
  h.win:Print()
  assertEqual(#h.sent, 1, "sent in the call")
  assertFalse(h.win:IsPreparing(), "no build was started for chat")
  h.win:CancelSend()
  h.win:Hide()
end)

-- -- availability and refusals -------------------------------------------------------------------

wtest("exportwindow chat: available() false disables both buttons and says why; Refresh restores", function()
  local ok, reason = false, "Export is not available while the game restricts combat data."
  local h = mmHandle({ available = function() return ok, reason end })
  assertTrue(h.win:Open(view()))
  local f = h.win:GetFrame()
  assertFalse(f.button:IsEnabled())
  assertFalse(f.print:IsEnabled())
  assertTrue(f.status:IsShown())
  assertEqual(f.status.text:GetText(), reason)
  assertEqual(top(f.status), -136, "the status line under the last row")
  assertEqual(select(3, f.button:GetPoint(1)), -160, "the buttons 24 lower")
  assertEqual(f:GetHeight(), 238)
  local send, why = h.win:Print()
  assertNil(send)
  assertEqual(why, reason)
  assertEqual(h.printed[#h.printed], reason)
  f.button:__fire("OnClick")
  assertNil(h.win:GetCopyWindow():GetText(), "the export is refused too")
  ok = true
  h.win:Refresh()
  assertTrue(f.button:IsEnabled())
  assertTrue(f.print:IsEnabled())
  assertFalse(f.status:IsShown())
  assertEqual(f:GetHeight(), 214)
  h.win:Hide()
end)

wtest("exportwindow chat: a dataset get answering false refuses: nothing exported, the reason said", function()
  local h = mmHandle()
  local v = view({ datasets = { { key = "none", label = "None",
    get = function() return false, "There is nothing to export." end } } })
  assertTrue(h.win:Open(v))
  local text, why = h.win:Export()
  assertNil(text)
  assertEqual(why, "There is nothing to export.")
  assertEqual(h.printed[1], why)
  local mode = h.win:Start()
  assertNil(mode)
  assertNil(h.win:GetCopyWindow():GetText(), "the copy window never showed")
  h.win:Hide()
  -- With no chat printer, the reason is the status line.
  seq = seq + 1
  local plain = E.Window({ addonName = "ExportRefuse" .. seq })
  assertTrue(plain:Open(v))
  plain:Export()
  local f = plain:GetFrame()
  assertEqual(f.status.text:GetText(), "There is nothing to export.")
  assertTrue(f.status:IsShown())
  assertTrue(plain:Open(view()))
  assertFalse(f.status:IsShown(), "cleared by the next Open")
  plain:Hide()
end)

wtest("exportwindow chat: a successful export clears a refusal's status line and its row (FU-LK-REV)", function()
  seq = seq + 1
  local plain = E.Window({ addonName = "ExportRefuseClear" .. seq })
  local v = view({ datasets = {
    { key = "none", label = "None", get = function() return false, "There is nothing to export." end },
    { key = "segment", label = "Segment", get = function() return FX.moneyTable() end } } })
  assertTrue(plain:Open(v))
  local f = plain:GetFrame()
  local h0 = f:GetHeight()
  assertNil(plain:Export("none"))
  assertTrue(f.status:IsShown(), "the refusal's line")
  assertEqual(f:GetHeight(), h0 + 24, "and its row")
  assertTrue(plain:Export("segment") ~= nil, "dataset B exports")
  assertFalse(f.status:IsShown(), "the refusal's line is gone with it")
  assertEqual(f:GetHeight(), h0, "and the frame is its height again")
  plain:Hide()
  -- With available(): a refusal cleared, the host's own reason (still false) stays.
  local ok = true
  seq = seq + 1
  local gated = E.Window({ addonName = "ExportRefuseGate" .. seq, available = function() return ok, "gated" end })
  assertTrue(gated:Open(v))
  f = gated:GetFrame()
  assertNil(gated:Export("none"))
  assertTrue(f.status:IsShown())
  assertTrue(gated:Export("segment") ~= nil)
  assertFalse(f.status:IsShown(), "cleared: the host still answers available")
  gated:Hide()
end)

test("exportwindow chat: a dataset refusal without ExportChat.lua does not raise and exports nothing (FU-LK-REV)", function()
  local SP = dofile("tests/fixture_skin_paint.lua")
  local files = {}
  for _, f in ipairs(SP.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader", "Export",
    "ExportWindow" }) do files[#files + 1] = f end
  local m = SP.env({ files = files })
  local X = m.LibStub("LibKa0s-Export-1.0")
  assertNil(X.__chatRows, "no chat kit in this payload")
  local win = X.Window({ addonName = "NoChatKit" })
  local v = view({ datasets = { { key = "none", label = "None",
    get = function() return false, "nope" end } } })
  assertTrue(win:Open(v))
  local h0 = win:GetFrame():GetHeight()
  local ok, text, why = pcall(win.Export, win)
  assertTrue(ok, "Export does not raise: " .. tostring(text))
  assertNil(text)
  assertEqual(why, "nope")
  ok = pcall(win.Start, win)
  assertTrue(ok, "Start does not raise")
  assertEqual(win:GetFrame():GetHeight(), h0, "minor 3's frame, unchanged")
  win:Hide()
end)

wtest("exportwindow chat: the descriptor's chevron reaches every dropdown it makes", function()
  local W = T.widgets
  local real, got = W.Dropdown, {}
  W.Dropdown = function(parent, width, opts)
    got[#got + 1] = tostring(opts and opts.chevron) .. ":" .. tostring(opts and opts.owner ~= nil)
    return real(parent, width, opts)
  end
  local ok, err = pcall(function()
    local h = mmHandle({ chevron = "Interface\\AddOns\\X\\chevron" })
    assertTrue(h.win:Open(view()))
    h.win:Hide()
  end)
  W.Dropdown = real
  if not ok then error(err, 0) end
  assertEqual(#got, 5, "Data set, Format, Metric, Lines and Channel")
  for _, g in ipairs(got) do assertEqual(g, "Interface\\AddOns\\X\\chevron:true") end
end)

wtest("exportwindow chat: a host makeButton is handed the chat mark for Print to Chat", function()
  local marks = {}
  local h = mmHandle({ makeButton = function(parent, text, w, hgt, onClick, mark)
    local b = mocks.CreateFrame("Button", nil, parent)
    b:SetSize(w, hgt)
    b:SetScript("OnClick", onClick)
    b:SetText(text)
    marks[#marks + 1] = mark .. ":" .. w
    return b
  end })
  assertTrue(h.win:Open(view()))
  assertEqual(table.concat(marks, ","), "spreadsheet:166,chat:166")
  h.win:Hide()
end)

-- -- the skin ------------------------------------------------------------------------------------

test("exportwindow chat: a skinned owner paints the whisper row, its caption, its box and the status line", function()
  local SP = dofile("tests/fixture_skin_paint.lua")
  local files = {}
  for _, f in ipairs(SP.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader", "Export", "ExportChat",
    "ExportWindow" }) do files[#files + 1] = f end
  local m, Skin = SP.env({ files = files })
  SP.owner(Skin, "MultiMeters", "obsidian")
  local win = m.LibStub("LibKa0s-Export-1.0").Window({ addonName = "MultiMeters",
    chat = { lines = function() return { "x" } end }, available = function() return false, "no" end,
    statusRole = "mm.warn" })
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  local function calls(region) local rec = Skin.painted[region]; return rec and rec.calls or {} end
  assertTrue(calls(f.whisper).Inset ~= nil, "the row is an inset")
  assertTrue(calls(f.whisper.caption).Text ~= nil, "its caption")
  assertTrue(calls(f.whisperBox).EditBox ~= nil, "its box")
  assertTrue(calls(f.status.text).Text ~= nil, "the status line")
  assertTrue(calls(f.print).Button ~= nil, "the library's Print to Chat button")
end)

wtest("exportwindow chat: a payload without ExportChat.lua keeps minor 3's modal whatever the host passes", function()
  local rowsKit, send = E.__chatRows, E.ChatSend
  E.__chatRows, E.ChatSend = nil, nil
  local ok, err = pcall(function()
    local h = mmHandle({ available = function() return false, "no" end })
    assertTrue(h.win:Open(view()))
    local f = h.win:GetFrame()
    assertNil(f.print, "no Print to Chat")
    assertNil(f.channel)
    assertNil(f.hostRows)
    assertNil(f.status)
    assertTrue(f.format:IsShown() ~= false, "the Format row stays")
    assertEqual(f.button:GetWidth(), 340)
    assertEqual(f:GetHeight(), 150)
    assertNil(h.win:Print(), "Print answers nothing")
    h.win:Hide()
  end)
  E.__chatRows, E.ChatSend = rowsKit, send
  if not ok then error(err, 0) end
end)
