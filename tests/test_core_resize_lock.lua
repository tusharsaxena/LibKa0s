-- tests/test_core_resize_lock.lua — Core.MakeResizable's `isLocked` (Core minor 22, R8B-LK1 of
-- Ka0sAddonsCommonTasks docs/2026-12-15-OWNER_FEEDBACK_ROUND8/, the owner's ruling of 2026-12-16:
-- "Hide the resize drag handle when the window is locked"), and the two widgets that read it: W.Fold
-- (WidgetsHeader minor 7), which keeps a locked grip hidden on expand, and W.Footer (Widgets minor
-- 33), whose right inset follows the grip. tests/test_core_resize.lua pins the grip without a lock;
-- this suite pins what the lock adds, and that a grip built without one is minor 21's.

local T = _G.LK_TEST
local core, mocks, W = T.core, T.mocks, T.widgets
local test, assertEqual, assertTrue, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function newWindow()
  return mocks.CreateFrame("Frame", "ResizeLockCase", mocks.UIParent, "BackdropTemplate")
end

--- A window, a lock the case flips, and the grip built with `isLocked` reading it.
local function lockedWindow(locked, extra)
  local state = { locked = locked }
  local f = newWindow()
  local opts = { minWidth = 200, minHeight = 100, isLocked = function() return state.locked end }
  for k, v in pairs(extra or {}) do opts[k] = v end
  local grip = core.MakeResizable(f, opts)
  return f, grip, state
end

local function press(grip)
  grip:__fire("OnMouseDown", "LeftButton")
  grip:__fire("OnMouseUp", "LeftButton")
end

-- ── the grip ────────────────────────────────────────────────────────────────────────────────

test("resize lock: Core is at minor 22", function()
  assertEqual(core.MODULES.Core, 22)
end)

test("resize lock: a grip built locked is hidden, and one built unlocked is shown", function()
  -- red under: Core minor 21, whose grip is shown at build whatever the host's lock
  local _, grip = lockedWindow(true)
  assertFalse(grip:IsShown(), "locked at build: hidden")
  assertTrue(grip:IsLocked(), "and says so")
  local _, open = lockedWindow(false)
  assertTrue(open:IsShown(), "unlocked at build: shown")
  assertFalse(open:IsLocked())
end)

test("resize lock: a mouse-down while locked is refused, before canResize is asked", function()
  -- red under: drop the isLocked check from wireGrip's OnMouseDown
  local asked = 0
  local f, grip, state = lockedWindow(true, { canResize = function() asked = asked + 1; return true end })
  press(grip)
  assertEqual(f.__sizingCount, 0, "no sizing started")
  assertEqual(f.__stopCount, 0, "and the mouse-up was inert")
  assertEqual(asked, 0, "canResize is not asked while locked")
  state.locked = false
  press(grip)
  assertEqual(f.__sizingCount, 1, "unlocked, the press sizes")
  assertEqual(asked, 1, "and canResize was asked")
end)

test("resize lock: unlocked, canResize still refuses (the two gates are AND-ed)", function()
  local f, grip = lockedWindow(false, { canResize = function() return false end })
  press(grip)
  assertEqual(f.__sizingCount, 0)
  assertTrue(grip:IsShown(), "visibility never reads canResize")
end)

test("resize lock: visibility reads isLocked alone, never canResize", function()
  -- red under: a Sync that consults canResize (a host's canResize may have side effects)
  local asked = 0
  local f, grip = lockedWindow(false, { canResize = function() asked = asked + 1; return false end })
  grip:Sync()
  f:__fire("OnShow")
  core.SyncResizeGrips()
  assertEqual(asked, 0)
  assertTrue(grip:IsShown())
end)

test("resize lock: grip:Sync() re-reads the lock either way", function()
  -- red under: a grip whose visibility is decided once, at build
  local _, grip, state = lockedWindow(false)
  state.locked = true
  assertTrue(grip:IsShown(), "nothing changes until the host syncs (there is no lock bus)")
  grip:Sync()
  assertFalse(grip:IsShown(), "locked: hidden")
  state.locked = false
  grip:Sync()
  assertTrue(grip:IsShown(), "unlocked: shown")
end)

test("resize lock: SyncResizeGrips(owner) syncs that owner's grips; no owner syncs every one", function()
  -- red under: a SyncResizeGrips that ignores its owner, or a registry the grip never joins
  local _, mine, a = lockedWindow(false, { owner = "LockHostA" })
  local _, theirs, b = lockedWindow(false, { owner = "LockHostB" })
  a.locked, b.locked = true, true
  core.SyncResizeGrips("LockHostA")
  assertFalse(mine:IsShown(), "the named owner's grip follows its lock")
  assertTrue(theirs:IsShown(), "another owner's is not touched")
  core:SyncResizeGrips("LockHostB")
  assertFalse(theirs:IsShown(), "a colon call names the owner too")
  a.locked, b.locked = false, false
  core.SyncResizeGrips()
  assertTrue(mine:IsShown() and theirs:IsShown(), "no owner: every lock-aware grip")
end)

test("resize lock: the sized frame's OnShow re-reads the lock", function()
  -- red under: drop the OnShow hook lockGrip installs on the sized frame
  local f, grip, state = lockedWindow(false)
  state.locked = true
  f:__fire("OnShow")
  assertFalse(grip:IsShown(), "a window opened after a lock change shows no grip")
  state.locked = false
  f:__fire("OnShow")
  assertTrue(grip:IsShown())
end)

test("resize lock: without isLocked the grip is minor 21's: shown, pressable, and never synced", function()
  -- red under: a library that hides or registers a grip the host gave no lock
  local f = newWindow()
  local grip = core.MakeResizable(f, { minWidth = 200, minHeight = 100 })
  assertTrue(grip:IsShown())
  assertFalse(grip:IsLocked(), "IsLocked answers false")
  press(grip)
  assertEqual(f.__sizingCount, 1, "the press sizes")
  grip:Hide()
  grip:Sync()
  core.SyncResizeGrips()
  f:__fire("OnShow")
  assertFalse(grip:IsShown(), "a grip the host hid stays the host's: Sync is a no-op")
  grip:Show()
  core.SyncResizeGrips()
  assertTrue(grip:IsShown())
end)

test("resize lock: a non-function isLocked is ignored", function()
  local f = newWindow()
  local grip = core.MakeResizable(f, { minWidth = 200, minHeight = 100, isLocked = true })
  assertTrue(grip:IsShown())
  press(grip)
  assertEqual(f.__sizingCount, 1)
end)

-- ── W.Fold (WidgetsHeader minor 7) ──────────────────────────────────────────────────────────────

--- A fold over a locked-grip window, with no gripShown unless `extra` passes one.
local function foldOver(locked, extra)
  local f, grip, state = lockedWindow(locked)
  local db = { minimized = false }
  local spec = { header = 24, grip = grip,
    get = function() return db.minimized end, set = function(_, v) db.minimized = v end }
  for k, v in pairs(extra or {}) do spec[k] = v end
  return W.Fold(f, spec), grip, state, f
end

test("resize lock: expanding a locked window keeps its grip hidden with no gripShown", function()
  -- red under: WidgetsHeader minor 6, whose lay() shows the grip on every expand
  local fold, grip = foldOver(true)
  fold:Set(true)
  assertFalse(grip:IsShown(), "folded: hidden")
  fold:Set(false)
  assertFalse(grip:IsShown(), "expanded but locked: still hidden")
end)

test("resize lock: folded, a Sync or an OnShow never shows the grip; expanded and unlocked it shows", function()
  -- red under: a Sync that does not read grip.__folded
  local fold, grip, state, f = foldOver(true)
  fold:Set(true)
  state.locked = false
  grip:Sync()
  f:__fire("OnShow")
  core.SyncResizeGrips()
  assertFalse(grip:IsShown(), "folded wins over unlocked")
  fold:Set(false)
  assertTrue(grip:IsShown(), "expanded and unlocked: shown")
  state.locked = true
  grip:Sync()
  assertFalse(grip:IsShown(), "and the lock hides it again")
end)

test("resize lock: a host's gripShown still decides the expanded grip", function()
  local fold, grip = foldOver(true, { gripShown = function() return true end })
  fold:Set(true)
  fold:Set(false)
  assertTrue(grip:IsShown(), "the host's answer wins over the grip's own lock")
end)

test("resize lock: a host grip with no IsLocked of its own shows on expand, as at minor 6", function()
  local f = newWindow()
  local grip = mocks.CreateFrame("Frame", nil, f)
  local fold = W.Fold(f, { header = 24, grip = grip, get = function() return false end, set = function() end })
  fold:Set(true)
  assertFalse(grip:IsShown())
  fold:Set(false)
  assertTrue(grip:IsShown())
end)
