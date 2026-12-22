-- tests/test_export_window_step.lua -- LibKa0s-Export-1.0's export modal, stepped: ExportWindow.lua
-- minor 3 (IR-LK-159 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140/, LibKa0s#159). Ka0s
-- Bank Ledger's Preparing button (BankLedger modules/Export.lua, PL-R-BankLedger item 6), promoted:
-- an export over STEP_ROWS rows, or a dataset with a `prepare` provider, is built a step a frame
-- through LibKa0s-Stepper-1.0 while the button reads "Preparing... N%", and the copy window shows
-- when the text lands. Closing the modal, a second click and a new pick cancel the build.
--
-- On the kit's fixture client. A "frame" is one `__fireTimers` pass with `mocks.__now` moved first,
-- as in tests/test_stepper.lua; the shared client's Hide fires no OnHide, so a close fires it.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local E, S, mocks = T.export, T.stepper, T.mocks
local FX = dofile("tests/fixture_export.lua")

local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

--- Run `fn` with small slices, a still clock, no holds and out of combat; everything put back.
local function with(fn)
  local saved = { rows = E.JOB_ROWS, step = E.STEP_ROWS, now = mocks.__now, combat = mocks.InCombatLockdown }
  mocks.__fireTimers()
  for key in pairs(S.__holds) do S.__holds[key] = nil end
  S.__skipAt = nil
  E.JOB_ROWS, E.STEP_ROWS = 25, 100
  mocks.InCombatLockdown = function() return false end
  local ok, err = pcall(fn)
  E.JOB_ROWS, E.STEP_ROWS = saved.rows, saved.step
  mocks.__now, mocks.InCombatLockdown = saved.now, saved.combat
  mocks.__fireTimers()
  if not ok then error(err, 0) end
end

--- The shared client answers a getter it does not model with the frame itself, so each frame the
--- modal builds records its text and height from the setters (as tests/test_export_window.lua does).
local function decorate(f)
  rawset(f, "SetText", function(self, v) rawset(self, "__xtext", v) end)
  rawset(f, "GetText", function(self) return rawget(self, "__xtext") end)
  rawset(f, "SetHeight", function(self, h) rawset(self, "__xh", h) end)
  rawset(f, "GetHeight", function(self) return rawget(self, "__xh") or 0 end)
  return f
end

local function recording(fn)
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(...) return decorate(real(...)) end
  local ok, err = pcall(fn)
  mocks.CreateFrame = real
  if not ok then error(err, 0) end
end

local function stest(name, fn) test(name, function() with(function() recording(fn) end) end) end

local seq = 0
local function handle(extra)
  seq = seq + 1
  local d = { addonName = "ExportStepHost" .. seq }
  for k, v in pairs(extra or {}) do d[k] = v end
  return E.Window(d)
end

local function rowsOf(n)
  local t = FX.moneyTable()
  t.rows = {}
  for i = 1, n do t.rows[i] = { name = "Item " .. i, qty = i, copper = i * 100 } end
  return t
end

local function view(n, extra)
  local v = { title = "Export Big", datasets = {
    { key = "big", label = "Big", get = function() return rowsOf(n) end },
    { key = "small", label = "Small", get = function() return FX.moneyTable() end },
  } }
  for k, x in pairs(extra or {}) do v[k] = x end
  return v
end

local function label(win)
  local b = win:GetFrame().button
  if b.text and b.text.GetText then return b.text:GetText() end
  return b:GetText()
end

--- Frames until the build ends (at most `cap`), answering how many ran.
local function until_done(win, cap)
  local n = 0
  while win:IsPreparing() do
    n = n + 1
    assertTrue(n <= (cap or 1000), "the build ends")
    frame()
  end
  return n
end

local function close(win)
  win:Hide()
  win:GetFrame():__fire("OnHide")
  local c = win:GetCopyWindow()
  if c then c:Hide() end
end

-- -- the version and the words ------------------------------------------------------------------

test("exportwindow step: ExportWindow is at minor 4 (the build is minor 3's), with STEP_ROWS and the Preparing words", function()
  assertEqual(E.MODULES.ExportWindow, 4)
  assertEqual(E.STEP_ROWS, 1000)
  assertEqual(E.WINDOW_STRINGS.preparing, "Preparing... %d%% (click to cancel)")
end)

-- -- the stepped build ----------------------------------------------------------------------------

stest("exportwindow step: an export over STEP_ROWS rows is built a step a frame, then shown", function()
  local got
  local win = handle({ onExport = function(info) got = info end })
  assertTrue(win:Open(view(400)))
  local mode = win:Start("big", "csv")
  assertEqual(mode, "stepped")
  assertTrue(win:IsPreparing())
  assertEqual(label(win), "Preparing... 0% (click to cancel)")
  local copy = win:GetCopyWindow()
  assertTrue(not (copy:GetFrame() and copy:GetFrame():IsShown()), "nothing shown in the click's frame")
  frame()
  local pct = tonumber(label(win):match("(%d+)%%"))
  assertTrue(pct and pct > 0 and pct < 100, "the label carries the progress: " .. label(win))
  local frames = until_done(win)
  assertTrue(frames >= 10, "400 rows at 25 a step take frames: " .. frames)
  local want = E.Serialize(rowsOf(400), "csv")
  assertEqual(copy:GetText(), want, "the copy window holds the stepped text")
  assertTrue(copy:GetFrame():IsShown())
  assertEqual(label(win), "Export to CSV", "the button is itself again")
  assertEqual(got.chars, #want)
  assertEqual(got.rows, 400)
  assertTrue(got.stepped, "onExport says the build stepped")
  close(win)
end)

stest("exportwindow step: an export at or under STEP_ROWS is written in the click's frame", function()
  local win = handle()
  assertTrue(win:Open(view(100)))
  local mode, text = win:Start("big", "tsv")
  assertEqual(mode, "now")
  assertEqual(text, (E.Serialize(rowsOf(100), "tsv")))
  assertFalse(win:IsPreparing())
  assertEqual(win:GetCopyWindow():GetText(), text)
  close(win)
end)

stest("exportwindow step: the button starts the stepped build, and a second click cancels it", function()
  local win = handle()
  assertTrue(win:Open(view(400)))
  local f = win:GetFrame()
  f.dataset.onSelect("big")
  f.button:__fire("OnClick")
  assertTrue(win:IsPreparing())
  frame()
  f.button:__fire("OnClick")
  assertFalse(win:IsPreparing(), "the second click cancels")
  assertEqual(label(win), "Export to CSV")
  for _ = 1, 40 do frame() end
  local copy = win:GetCopyWindow()
  assertTrue(not (copy:GetFrame() and copy:GetFrame():IsShown()), "a canceled build shows nothing")
  close(win)
end)

stest("exportwindow step: closing the modal cancels the build", function()
  local win = handle()
  assertTrue(win:Open(view(400)))
  assertEqual(win:Start("big", "markdown"), "stepped")
  frame()
  win:Hide()
  win:GetFrame():__fire("OnHide")
  assertFalse(win:IsPreparing())
  for _ = 1, 40 do frame() end
  local copy = win:GetCopyWindow()
  assertTrue(not (copy:GetFrame() and copy:GetFrame():IsShown()), "nothing shows after the close")
  assertNil(win:Progress())
end)

stest("exportwindow step: the host's latch going down cancels the build, and a stand-up shows nothing", function()
  -- red before IR-LK-REV: the stepper stopped "down" with no word to the window, which kept the job
  -- and its pieces and read "Preparing... N%" until the player clicked
  local latch = { down = false }
  function latch.IsDown(self) return self.down end
  local win = handle({ lifecycle = latch })
  assertTrue(win:Open(view(400)))
  assertEqual(win:Start("big", "csv"), "stepped")
  frame()
  assertTrue(win:IsPreparing())
  latch.down = true
  frame()
  assertFalse(win:IsPreparing(), "the stand-down drops the build")
  assertNil(win:Progress())
  assertEqual(label(win), "Export to CSV", "the button is restored")
  latch.down = false
  for _ = 1, 40 do frame() end
  local copy = win:GetCopyWindow()
  assertTrue(not (copy and copy:GetFrame() and copy:GetFrame():IsShown()), "nothing shows after the stand-up")
  assertEqual(win:Start("big", "csv"), "stepped", "a new click starts afresh")
  until_done(win)
  assertEqual(win:GetCopyWindow():GetText(), (E.Serialize(rowsOf(400), "csv")))
  close(win)
end)

stest("exportwindow step: text that lands after the modal was hidden is not shown", function()
  local got
  local win = handle({ onExport = function(info) got = info end })
  assertTrue(win:Open(view(400)))
  assertEqual(win:Start("big", "csv"), "stepped")
  frame()
  -- Hidden with no OnHide yet (a fade-out runs before it): the build goes on, the text is dropped.
  win:GetFrame():Hide()
  until_done(win)
  local copy = win:GetCopyWindow()
  assertTrue(not (copy:GetFrame() and copy:GetFrame():IsShown()), "nothing shown for a hidden modal")
  assertNil(got, "and no onExport line")
  win:GetFrame():__fire("OnHide")
end)

stest("exportwindow step: a new format or dataset pick cancels the build", function()
  local win = handle()
  assertTrue(win:Open(view(400)))
  assertEqual(win:Start("big", "csv"), "stepped")
  win:GetFrame().format.onSelect("tsv")
  assertFalse(win:IsPreparing(), "a format pick cancels")
  assertEqual(label(win), "Export to TSV")
  assertEqual(win:Start("big", "tsv"), "stepped")
  win:GetFrame().dataset.onSelect("small")
  assertFalse(win:IsPreparing(), "a dataset pick cancels")
  assertTrue(win:Cancel() == false, "nothing left to cancel")
  close(win)
end)

stest("exportwindow step: a dataset's prepare provider is stepped first, then the serializer", function()
  local calls, budgets, states = 0, {}, {}
  local prep = { key = "prep", label = "Prepared", prepare = function(budget, state)
    calls = calls + 1
    budgets[#budgets + 1] = budget == nil and "none" or budget
    states[state] = true
    state.n = (state.n or 0) + 1
    if state.n < 3 then return false end
    return true, rowsOf(50)
  end }
  local win = handle()
  assertTrue(win:Open({ title = "Prepared", datasets = { prep } }))
  assertEqual(win:Start(), "stepped", "a prepare provider always steps, whatever its size")
  assertEqual(calls, 0, "nothing in the click's frame")
  until_done(win)
  assertEqual(calls, 3)
  assertEqual(budgets[1], S.BUDGET_MS, "each call gets the step's budget")
  local n = 0
  for _ in pairs(states) do n = n + 1 end
  assertEqual(n, 1, "one state table through the build")
  assertEqual(win:GetCopyWindow():GetText(), (E.Serialize(rowsOf(50), "csv")))
  -- The synchronous Export runs the provider to its end in the call, with no budget.
  calls = 0
  local text = win:Export("prep", "tsv")
  assertEqual(text, (E.Serialize(rowsOf(50), "tsv")))
  assertEqual(calls, 3)
  assertEqual(budgets[#budgets], "none", "no budget in the synchronous call")
  close(win)
end)

stest("exportwindow step: Export(key, format) stays synchronous over a large dataset", function()
  local win = handle()
  assertTrue(win:Open(view(400)))
  local text = win:Export("big", "text")
  assertEqual(text, (E.Serialize(rowsOf(400), "text")))
  assertFalse(win:IsPreparing())
  assertEqual(win:GetCopyWindow():GetText(), text)
  close(win)
end)

stest("exportwindow step: without the Stepper a large export is written at once", function()
  local libs = mocks.__libs
  local saved = libs["LibKa0s-Stepper-1.0"]
  libs["LibKa0s-Stepper-1.0"] = nil
  local ok, err = pcall(function()
    local win = handle()
    assertTrue(win:Open(view(400)))
    local mode, text = win:Start("big", "csv")
    assertEqual(mode, "now")
    assertEqual(text, (E.Serialize(rowsOf(400), "csv")))
    close(win)
  end)
  libs["LibKa0s-Stepper-1.0"] = saved
  if not ok then error(err, 0) end
end)

stest("exportwindow step: descriptor.stepRows moves the threshold, and the stepper runs in combat", function()
  mocks.InCombatLockdown = function() return true end
  local win = handle({ stepRows = 10 })
  assertTrue(win:Open(view(40)))
  assertEqual(win:Start("big", "csv"), "stepped")
  until_done(win, 50)
  assertEqual(win:GetCopyWindow():GetText(), (E.Serialize(rowsOf(40), "csv")), "built in combat")
  close(win)
end)

stest("exportwindow step: a raising column ends the build and restores the button", function()
  local win = handle()
  local bad = rowsOf(400)
  bad.columns[1].export = function(r) if r.qty == 300 then error("host bug") end return r.name end
  assertTrue(win:Open({ title = "Bad", datasets = { { key = "bad", get = function() return bad end } } }))
  assertEqual(win:Start("bad", "csv"), "stepped")
  local raised
  for _ = 1, 40 do
    local ok, err = pcall(frame)
    if not ok then raised = err; break end
  end
  assertTrue(raised and tostring(raised):find("host bug", 1, true) ~= nil, "the host's error surfaces")
  assertFalse(win:IsPreparing())
  assertEqual(label(win), "Export to CSV")
  close(win)
end)
