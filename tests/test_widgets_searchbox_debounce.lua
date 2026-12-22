-- tests/test_widgets_searchbox_debounce.lua — LibKa0s-Widgets-1.0: the search box's typing debounce
-- (`opts.debounce`, WidgetsSearchBox minor 1; X-2 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md, PL-LK-X2).
--
-- The audit measured hosts repainting their whole list on every keystroke (DropWatcher 13-69 ms a
-- key, LootHistory 23-37 ms), and BankLedger rolling its own 0.2 s debounce. The box now coalesces
-- typing: `opts.onChange` runs once, `W.SEARCH_BOX.DEBOUNCE` (0.15 s) after the last keystroke, with
-- the text the box holds then. Pinned here:
--
--   * typed text (OnTextChanged with userInput) waits; the hint and the clear mark do not;
--   * Enter, the clear mark and a host's SetText (userInput false) fire at once and drop a pending
--     change, so nothing runs twice and nothing stale runs later;
--   * `opts.debounce = 0` is immediate (minor 1's per-keystroke box); a number sets the delay;
--   * `W.SearchFlush(box)` runs a pending change now, and so does the box letting go of the keys;
--   * no C_Timer in the client is immediate;
--   * `opts.clear = true` keeps the mark on a `panel` box (a companion window over a settings page);
--   * the Autocomplete under the box asks its provider once a burst, not once a key.
--
-- The cases run under tests/fixture_geom.lua's frames, with the recorders
-- tests/test_widgets_searchbox.lua's header explains.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local test = Geom.test

local function flush()
  local ran = 0
  for _ = 1, 20 do
    local n = mocks.__fireTimers()
    if n == 0 then return ran end
    ran = ran + n
  end
  return ran
end

local function recording(fn)
  local saved = mocks.CreateFrame
  mocks.CreateFrame = function(...)
    local f = saved(...)
    rawset(f, "SetTextInsets", function(self, ...) self.__insets = { ... } end)
    rawset(f, "SetFocus", function(self) self.__focused = (self.__focused or 0) + 1 end)
    rawset(f, "ClearFocus", function(self) self.__cleared = (self.__cleared or 0) + 1 end)
    rawset(f, "HookScript", function(self, name, hook)
      local prev = self.__scripts[name]
      self.__scripts[name] = function(...)
        if prev then prev(...) end
        return hook(...)
      end
    end)
    return f
  end
  flush()
  local ok, err = pcall(fn)
  mocks.CreateFrame = saved
  flush()
  if not ok then error(err, 0) end
end

--- The player typing: the box's text becomes `t`, and the client fires OnTextChanged(true).
local function typeText(box, t)
  box.__text = t
  box:__fire("OnTextChanged", true)
end

--- A box whose onChange calls are recorded in the answered list.
local function recorded(opts)
  local calls = {}
  opts = opts or {}
  opts.onChange = function(text, b) calls[#calls + 1] = { text, b } end
  return W.SearchBox(mocks.UIParent, 160, opts), calls
end

-- ── the default ──────────────────────────────────────────────────────────────────────────────

test("SearchBox debounce: typing waits SEARCH_BOX.DEBOUNCE, then runs onChange once with the text then", function()
  recording(function()
    assertEqual(W.SEARCH_BOX.DEBOUNCE, 0.15)
    local box, calls = recorded()
    typeText(box, "o"); typeText(box, "or"); typeText(box, "ore")
    -- red under minor 1 as built for PL-LK-148: onChange ran per keystroke
    assertEqual(#calls, 0, "nothing while the player is still typing")
    local due = mocks.__timers[#mocks.__timers]
    assertEqual(due and due.delay, 0.15, "armed for the default delay")
    flush()
    assertEqual(#calls, 1, "one change for the burst")
    assertEqual(calls[1][1], "ore")
    assertTrue(calls[1][2] == box, "the box itself is passed")
  end)
end)

test("SearchBox debounce: the hint and the clear mark follow each keystroke at once", function()
  recording(function()
    local box = recorded({ hint = "Search..." })
    typeText(box, "o")
    assertFalse(box.hint:IsShown(), "the hint hides on the key")
    assertTrue(box.clear:IsShown(), "the mark shows on the key")
    typeText(box, "")
    assertTrue(box.hint:IsShown())
    assertFalse(box.clear:IsShown())
  end)
end)

-- ── what fires at once ───────────────────────────────────────────────────────────────────────

test("SearchBox debounce: Enter runs the pending change at once, before the box lets go of the keys", function()
  recording(function()
    local order = {}
    local box = W.SearchBox(mocks.UIParent, 160, { onChange = function(t) order[#order + 1] = "change:" .. t end })
    rawset(box, "ClearFocus", function() order[#order + 1] = "clear" end)
    typeText(box, "linen")
    box:__fire("OnEnterPressed")
    assertEqual(order[1], "change:linen")
    assertEqual(order[2], "clear")
    flush()
    assertEqual(#order, 2, "the dropped timer runs nothing later")
    box:__fire("OnEnterPressed")
    assertEqual(#order, 3, "Enter with nothing pending only lets go of the keys")
    assertEqual(order[3], "clear")
  end)
end)

test("SearchBox debounce: letting go of the keys (Escape, a click away, a close) applies the pending change then", function()
  recording(function()
    local box, calls = recorded()
    typeText(box, "lin"); typeText(box, "linen")
    -- red under PL-LK-X2's box: the change waited out its timer, and ran on a window already closed
    box:__fire("OnEscapePressed")      -- ClearFocus; the client fires OnEditFocusLost
    box:__fire("OnEditFocusLost")
    assertEqual(#calls, 1, "applied as the box lets go of the keys")
    assertEqual(calls[1][1], "linen", "with every key typed")
    flush()
    assertEqual(#calls, 1, "the dropped timer runs nothing later")
    box:__fire("OnEditFocusLost")
    assertEqual(#calls, 1, "a focus loss with nothing pending runs nothing")
  end)
end)

test("SearchBox debounce: the clear mark fires \"\" at once and drops the typed change", function()
  recording(function()
    local box, calls = recorded()
    typeText(box, "ore")
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(#calls, 1, "the clear, at once")
    assertEqual(calls[1][1], "")
    flush()
    assertEqual(#calls, 1, "the stale \"ore\" never arrives")
  end)
end)

test("SearchBox debounce: a host's SetText (userInput false) fires at once and drops a pending change", function()
  recording(function()
    local box, calls = recorded()
    typeText(box, "ore")
    box.__text = "linen"; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 1)
    assertEqual(calls[1][1], "linen")
    flush()
    assertEqual(#calls, 1)
    -- A script call with no userInput argument at all (a host's own fire) is not typing either.
    box.__text = "silk"; box:__fire("OnTextChanged")
    assertEqual(#calls, 2)
    assertEqual(calls[2][1], "silk")
  end)
end)

-- ── the host's choice ────────────────────────────────────────────────────────────────────────

test("SearchBox debounce: opts.debounce = 0 runs onChange on every keystroke, no timer armed", function()
  recording(function()
    local box, calls = recorded({ debounce = 0 })
    local before = #mocks.__timers
    typeText(box, "o"); typeText(box, "or")
    assertEqual(#calls, 2)
    assertEqual(calls[2][1], "or")
    assertEqual(#mocks.__timers, before, "no timer")
  end)
end)

test("SearchBox debounce: a number sets the delay; a negative or non-number one reads as its rule", function()
  recording(function()
    local box = recorded({ debounce = 0.3 })
    typeText(box, "o")
    assertEqual(mocks.__timers[#mocks.__timers].delay, 0.3)
    flush()
    local neg, negCalls = recorded({ debounce = -1 })
    typeText(neg, "o")
    assertEqual(#negCalls, 1, "negative is immediate")
    local junk, junkCalls = recorded({ debounce = "soon" })
    typeText(junk, "o")
    assertEqual(#junkCalls, 0, "not a number: the default")
    assertEqual(mocks.__timers[#mocks.__timers].delay, 0.15)
  end)
end)

test("SearchBox debounce: W.SearchFlush runs a pending change now and answers whether one ran", function()
  recording(function()
    local box, calls = recorded()
    assertFalse(W.SearchFlush(box), "nothing pending")
    typeText(box, "ore")
    assertTrue(W.SearchFlush(box))
    assertEqual(#calls, 1)
    assertEqual(calls[1][1], "ore")
    flush()
    assertEqual(#calls, 1, "the flushed change does not run again")
    assertFalse(W.SearchFlush(box))
    assertFalse(W.SearchFlush(nil), "not a box")
    assertFalse(W.SearchFlush({}), "not a search box")
  end)
end)

test("SearchBox debounce: a client with no C_Timer runs onChange at once", function()
  recording(function()
    local saved = mocks.C_Timer
    mocks.C_Timer = nil
    local ok, err = pcall(function()
      local box, calls = recorded()
      typeText(box, "o")
      assertEqual(#calls, 1)
    end)
    mocks.C_Timer = saved
    if not ok then error(err, 0) end
  end)
end)

-- ── the mark on a panel-scoped box ───────────────────────────────────────────────────────────

test("SearchBox debounce: clear = true keeps the mark on a panel-scoped box", function()
  recording(function()
    local box = W.SearchBox(mocks.UIParent, 160, { panel = true, clear = true })
    assertTrue(box.clear ~= nil, "a companion window over a settings page asks for it")
    local plain = W.SearchBox(mocks.UIParent, 160, { panel = true })
    assertEqual(plain.clear, nil, "panel alone still draws none")
  end)
end)

-- ── the Autocomplete under it ────────────────────────────────────────────────────────────────

test("SearchBox debounce: the Autocomplete under the box asks its provider once a burst", function()
  recording(function()
    local asked = {}
    local box, calls = recorded()
    local h = W.Autocomplete(box, { provider = function(text) asked[#asked + 1] = text; return {} end })
    typeText(box, "l"); typeText(box, "li"); typeText(box, "lin")
    assertEqual(#asked, 0, "not per key")
    flush()
    assertEqual(#asked, 1, "once for the burst")
    assertEqual(asked[1], "lin")
    assertEqual(#calls, 1, "and the box's own change once")
    h:Release()
  end)
end)

-- ── the client's own re-fire (FU-LK-SBLOOP) ──────────────────────────────────────────────────
--
-- The owner's debug log of 2026-12-22 (WoW Forever 1.60.1, Ka0sAddonsCommonTasks
-- docs/2026-12-22-IR_FOLLOWUPS/): Item Search's box handed onChange the same text once a frame, for as
-- long as the window was up, so the host's type-ahead timer was re-armed every frame and never ran, and
-- no caret blinked in any library box. In the client SetTextInsets re-lays the edit text and fires
-- OnTextChanged (userInput false) again, and minor 1's handler set the insets on every change, so the
-- box re-fired itself forever. These boxes model that client: SetTextInsets fires OnTextChanged at once
-- (re-entrant) or on the next frame, which `pump` runs.

--- A recorder whose boxes re-fire OnTextChanged(false) from SetTextInsets: `deferred` true queues it
--- for the next `pump()`, else it runs inside the call (depth-capped, so minor 1's loop is a count
--- and not a stack overflow). Answers the recorder's state: `insets` (calls), `queue`, `overflow`.
local function refiring(deferred, fn)
  local st = { insets = 0, queue = {}, depth = 0, overflow = false }
  function st.pump()
    local q = st.queue
    st.queue = {}
    for _, f in ipairs(q) do f:__fire("OnTextChanged", false) end
    return #q
  end
  local saved = mocks.CreateFrame
  mocks.CreateFrame = function(...)
    local f = saved(...)
    rawset(f, "SetTextInsets", function(self, ...)
      self.__insets = { ... }
      st.insets = st.insets + 1
      if deferred then st.queue[#st.queue + 1] = self; return end
      if st.depth >= 20 then st.overflow = true; return end
      st.depth = st.depth + 1
      self:__fire("OnTextChanged", false)
      st.depth = st.depth - 1
    end)
    rawset(f, "SetFocus", function(self) self.__focused = (self.__focused or 0) + 1 end)
    return f
  end
  flush()
  local ok, err = pcall(fn, st)
  mocks.CreateFrame = saved
  flush()
  if not ok then error(err, 0) end
end

test("SearchBox re-fire: the insets move only when the clear mark appears or disappears", function()
  refiring(true, function(st)
    local box = recorded()
    assertEqual(st.insets, 1, "the constructor's")
    typeText(box, "f"); typeText(box, "fr"); typeText(box, "fro")
    -- red under minor 1: SetTextInsets ran on every change with the same value
    assertEqual(st.insets, 2, "once, as the mark appeared")
    typeText(box, "")
    assertEqual(st.insets, 3, "once, as it went")
    box:__fire("OnTextChanged", false)
    assertEqual(st.insets, 3, "an unchanged empty box sets nothing")
  end)
end)

test("SearchBox re-fire: a re-fire on the next frame never loops, and the typed change still runs once", function()
  refiring(true, function(st)
    local box, calls = recorded()
    for _ = 1, 10 do st.pump() end
    -- red under minor 1: the empty box handed onChange "" on every frame (the owner's log, before typing)
    assertTrue(#calls <= 1, "the empty box at most once, not once a frame")
    assertEqual(#st.queue, 0, "nothing left re-firing")
    local before = #calls
    for _, t in ipairs({ "f", "fr", "fro", "fros", "frost" }) do typeText(box, t); st.pump() end
    assertEqual(#calls, before, "the re-fire leaves the typed change pending")
    flush()
    assertEqual(#calls, before + 1, "the debounce ran it once")
    assertEqual(calls[#calls][1], "frost")
    for _ = 1, 10 do st.pump() end
    -- red under minor 1: "frost" again on every frame (the owner's log, after typing)
    assertEqual(#calls, before + 1, "no frame with no key hands onChange anything")
    assertEqual(#st.queue, 0)
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(#calls, before + 2, "the clear, once")
    assertEqual(calls[#calls][1], "")
    for _ = 1, 10 do st.pump() end
    assertEqual(#calls, before + 2, "and nothing after it")
  end)
end)

test("SearchBox re-fire: a re-fire inside SetTextInsets never recurses, nor runs the typed change early", function()
  refiring(false, function(st)
    local box, calls = recorded()
    typeText(box, "f")
    -- red under minor 1: OnTextChanged -> SetTextInsets -> OnTextChanged ... to the depth cap
    assertFalse(st.overflow, "no recursion")
    assertEqual(#calls, 0, "the first key still waits for the debounce")
    flush()
    assertEqual(#calls, 1)
    assertEqual(calls[1][1], "f")
    box.clear:__fire("OnClick", "LeftButton")
    assertFalse(st.overflow)
    assertEqual(#calls, 2, "the clear, once")
    assertEqual(calls[2][1], "")
  end)
end)

test("SearchBox re-fire: a host's SetText of the text onChange last had is inert; other text runs at once", function()
  refiring(true, function()
    local box, calls = recorded()
    box.__text = ""; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 1, "a host's first SetText(\"\") still runs: onChange has had nothing yet")
    box.__text = ""; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 1, "the same empty text again: inert")
    box.__text = "linen"; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 2, "different text, at once")
    box.__text = "linen"; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 2, "the same again: inert")
    typeText(box, "linens")
    box.__text = "linen"; box:__fire("OnTextChanged", false)
    assertEqual(#calls, 3, "back to the handed text over a pending key: at once, the key dropped")
    assertEqual(calls[3][1], "linen")
    flush()
    assertEqual(#calls, 3, "nothing stale later")
    box.__text = ""; box:__fire("OnTextChanged", false)
    box.clear:__fire("OnClick", "LeftButton")
    assertEqual(#calls, 5, "the mark's click on an empty box still runs the path once")
    assertEqual(calls[5][1], "")
  end)
end)
