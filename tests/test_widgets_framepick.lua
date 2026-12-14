-- tests/test_widgets_framepick.lua — LibKa0s-Widgets-1.0's frame picker (WidgetsFramePick minor 1,
-- LK-FP of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH): Aura Master's modules/FramePicker.lua
-- peeled into the library for AbsorbTracker#6 and PanelMaster#13.
--
--   * THE WALK: `FramePickTarget(f, spec)` answers the nearest named ancestor a pick may take; a
--     forbidden frame ends it, the screen, the picker's own frames, the owner's prefix and the host's
--     `reject` are skipped.
--   * THE PICK: `FramePick(spec)` arms once both buttons are up, takes a left-click on a named frame,
--     cancels on a right-click, Escape or combat, refuses to start in combat, and one pick at a time.
--   * THE READS: `MouseFocus`, `ResolveFrame`, `ANCHOR_POINTS`.
--
-- The bench is tests/fixture_skin_paint.lua's recording client, so textures and strings are distinct
-- regions that remember their paint.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "FPHost"

--- A fresh client with the Skin major and the Widgets major; answers m, Skin, W.
local function env()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Widgets", "WidgetsDropdown", "WidgetsFramePick" }) do files[#files + 1] = f end
  local m, Skin = F.env({ files = files })
  return m, Skin, m.LibStub("LibKa0s-Widgets-1.0")
end

--- A frame named `name` (nil: unnamed) under `parent`.
local function plant(m, name, parent)
  local f = m.CreateFrame("Frame", nil, parent or m.UIParent)
  rawset(f, "GetName", function() return name end)
  rawset(f, "GetParent", function() return parent end)
  return f
end

--- The screen: UIParent answering its name and no parent.
local function screen(m)
  rawset(m.UIParent, "GetName", function() return "UIParent" end)
  rawset(m.UIParent, "GetParent", function() return nil end)
  return m.UIParent
end

--- Put `f` under the cursor.
local function hover(m, f) m.GetMouseFoci = function() return { f } end end

--- Run one frame of the pick.
local function tick(W) W.__framePick.overlay:__fire("OnUpdate", 0.016) end

--- Start a pick that records into `state`; answers state, started.
local function pick(W, extra)
  local state = { picked = nil, frame = nil, canceled = 0 }
  local spec = {
    onPick = function(name, f) state.picked, state.frame = name, f end,
    onCancel = function() state.canceled = state.canceled + 1 end,
  }
  for k, v in pairs(extra or {}) do spec[k] = v end
  return state, W.FramePick(spec)
end

-- ── the surface ──────────────────────────────────────────────────────────────────────────────

test("frame pick: the file is minor 1, paired on the shell, with its members", function()
  -- red under: Widgets without WidgetsFramePick.lua, which has no frame picker
  local _, _, W = env()
  assertEqual(W.MODULES.WidgetsFramePick, 1)
  assertEqual(W.__framePickShellMinor, W.MINOR)
  for _, k in ipairs({ "FramePick", "FramePickStop", "FramePickActive", "FramePickTarget", "MouseFocus", "ResolveFrame" }) do
    assertEqual(type(W[k]), "function", k)
  end
  assertEqual(#W.ANCHOR_POINTS, 9)
  for _, p in ipairs(W.ANCHOR_POINTS) do assertEqual(type(W.ANCHOR_POINT_LABELS[p]), "string", p) end
  assertEqual(W.ANCHOR_POINTS[1] .. W.ANCHOR_POINTS[5] .. W.ANCHOR_POINTS[9], "TOPLEFTCENTERBOTTOMRIGHT")
end)

-- ── the walk ─────────────────────────────────────────────────────────────────────────────────

test("frame pick: the walk reaches the nearest named ancestor and never the screen", function()
  local m, _, W = env()
  local ui = screen(m)
  local named = plant(m, "PlayerFrame", ui)
  local child = plant(m, nil, named)
  local f, name = W.FramePickTarget(child)
  assertTrue(f == named, "the named parent")
  assertEqual(name, "PlayerFrame")
  assertTrue(W.FramePickTarget(named) == named, "a named frame is its own target")
  assertNil(W.FramePickTarget(plant(m, nil, ui)), "a child of the screen")
  assertNil(W.FramePickTarget(ui), "the screen")
  assertNil(W.FramePickTarget(plant(m, "WorldFrame")), "the world frame")
  assertNil(W.FramePickTarget(nil), "nothing under the cursor")
end)

test("frame pick: a forbidden frame ends the walk before any other call", function()
  local m, _, W = env()
  local named = plant(m, "Somewhere", screen(m))
  local stub = setmetatable({}, { __index = function(_, k)
    if k == "IsForbidden" then return function() return true end end
    return function() error("a forbidden frame was asked " .. tostring(k)) end
  end })
  local ok, f = pcall(W.FramePickTarget, stub)
  assertTrue(ok, "no raise")
  assertNil(f)
  local child = plant(m, nil, named)
  rawset(child, "IsForbidden", function() return true end)
  assertNil(W.FramePickTarget(child), "not walked past to its parent")
end)

test("frame pick: the owner's frames, a rejectPrefix list and reject() hand the pick to the parent", function()
  local m, _, W = env()
  local ui = screen(m)
  local unit = plant(m, "ElvUF_Player", ui)
  local ours = plant(m, "FPHostBar1", unit)
  local f, name = W.FramePickTarget(ours, { owner = OWNER })
  assertTrue(f == unit and name == "ElvUF_Player", "the owner's own frame is skipped")
  assertTrue(W.FramePickTarget(ours) == ours, "no spec: only the fixed set is rejected")
  assertTrue(W.FramePickTarget(ours, { owner = OWNER, rejectPrefix = "Other" }) == ours,
    "an explicit rejectPrefix replaces the owner default")
  assertTrue(W.FramePickTarget(ours, { rejectPrefix = { "Nope", "FPHost" } }) == unit, "a list")
  local seen = {}
  local spec = { reject = function(fr, n) seen[#seen + 1] = n; return fr == unit end }
  assertNil(W.FramePickTarget(unit, spec), "reject() skips it, and its parent is the screen")
  assertEqual(seen[1], "ElvUF_Player", "reject() is handed the frame and its name")
  local raising = { reject = function() error("host bug") end }
  assertTrue(W.FramePickTarget(unit, raising) == unit, "a raising reject() rejects nothing")
end)

test("frame pick: a frame that is its own parent, or a chain past HOPS, ends the walk", function()
  local m, _, W = env()
  local loop = m.CreateFrame("Frame")
  rawset(loop, "GetName", function() return nil end)
  rawset(loop, "GetParent", function(self) return self end)
  assertNil(W.FramePickTarget(loop))
  local top = plant(m, "FarAway", screen(m))
  local f = top
  for _ = 1, W.FRAME_PICK.HOPS do f = plant(m, nil, f) end
  assertNil(W.FramePickTarget(f), "too deep")
end)

-- ── the pick ─────────────────────────────────────────────────────────────────────────────────

test("frame pick: it arms only once both buttons are up, then a left-click takes the frame", function()
  local m, _, W = env()
  local target = plant(m, "TargetFrame", screen(m))
  hover(m, plant(m, nil, target))
  m.setMouseDown("LeftButton", true)   -- the click on the host's button that started it
  local state, started = pick(W)
  assertTrue(started)
  assertTrue(W.FramePickActive())
  tick(W)
  assertNil(state.picked, "not armed while the starting click is still down")
  m.setMouseDown("LeftButton", false)
  tick(W)   -- this frame arms
  tick(W)
  assertNil(state.picked, "armed, nothing clicked")
  assertTrue(W.__framePick.outline:IsShown(), "the target is outlined")
  assertTrue(W.__framePick.label:GetText():find("^TargetFrame") ~= nil, "its name beside the cursor")
  m.setMouseDown("LeftButton", true)
  tick(W)
  assertEqual(state.picked, "TargetFrame")
  assertTrue(state.frame == target, "the frame rides along")
  assertFalse(W.FramePickActive())
  assertNil(W.__framePick.overlay:GetScript("OnUpdate"), "the per-frame update is gone")
  assertEqual(state.canceled, 0)
end)

test("frame pick: a left-click with no named frame under the cursor picks nothing", function()
  local m, _, W = env()
  hover(m, plant(m, nil, screen(m)))
  local state = pick(W)
  tick(W)
  m.setMouseDown("LeftButton", true)
  tick(W)
  assertNil(state.picked)
  assertTrue(W.FramePickActive(), "still picking")
  assertFalse(W.__framePick.outline:IsShown())
  assertEqual(W.__framePick.label:GetText():match("Point at a named frame") ~= nil, true, "the hint")
  W.FramePickStop()
end)

test("frame pick: right-click, Escape and combat cancel", function()
  local m, _, W = env()
  hover(m, plant(m, "TargetFrame", screen(m)))
  local state = pick(W)
  tick(W)
  m.setMouseDown("RightButton", true)
  tick(W)
  assertEqual(state.canceled, 1, "right-click")
  assertNil(state.picked)
  assertFalse(W.FramePickActive())
  m.setMouseDown("RightButton", false)

  state = pick(W)
  local props = {}
  rawset(W.__framePick.overlay, "SetPropagateKeyboardInput", function(_, v) props[#props + 1] = v end)
  W.__framePick.overlay:__fire("OnKeyDown", "A")
  assertTrue(W.FramePickActive(), "another key passes")
  W.__framePick.overlay:__fire("OnKeyDown", "ESCAPE")
  assertEqual(state.canceled, 1, "Escape")
  assertFalse(props[1], "the Escape is swallowed")
  assertFalse(W.FramePickActive())

  state = pick(W)
  tick(W)
  m.InCombatLockdown = function() return true end
  tick(W)
  assertEqual(state.canceled, 1, "combat")
  assertFalse(W.FramePickActive())
  m.InCombatLockdown = function() return false end
end)

test("frame pick: a pick hands the keyboard on, even when an Escape's deferred hand-back never ran", function()
  -- red under: WidgetsFramePick minor 1 as first written (LK-REV), which set propagation once, at
  -- build, so a hand-back lost to combat left the next pick's overlay swallowing every key
  local m, _, W = env()
  hover(m, plant(m, "TargetFrame", screen(m)))
  local state = pick(W)
  local props = {}
  rawset(W.__framePick.overlay, "SetPropagateKeyboardInput", function(_, v) props[#props + 1] = v end)
  local after = m.C_Timer and m.C_Timer.After
  m.C_Timer = m.C_Timer or {}
  m.C_Timer.After = function() end   -- the deferred hand-back is lost
  W.__framePick.overlay:__fire("OnKeyDown", "ESCAPE")
  m.C_Timer.After = after
  assertEqual(state.canceled, 1)
  assertEqual(props[#props], false, "the Escape left the keyboard swallowed")
  pick(W)
  assertEqual(props[#props], true, "the next pick hands the keyboard on again")
end)

test("frame pick: it refuses to start in combat, through onRefuse or the client's error line", function()
  local m, _, W = env()
  m.InCombatLockdown = function() return true end
  local said = {}
  local _, started = pick(W, { onRefuse = function(words) said[#said + 1] = words end })
  assertFalse(started)
  assertFalse(W.FramePickActive())
  assertEqual(said[1], W.FRAME_PICK_STRINGS.COMBAT)
  local errs = {}
  m.UIErrorsFrame = { AddMessage = function(_, words) errs[#errs + 1] = words end }
  _, started = pick(W, { L = { COMBAT = "Nope." } })
  assertFalse(started)
  assertEqual(errs[1], "Nope.", "the host's word, on the client's error line")
  m.InCombatLockdown = function() return false end
  assertFalse(W.FramePick({}), "no onPick: nothing starts")
  assertFalse(W.FramePick(nil))
end)

test("frame pick: one pick at a time; a second cancels the first, and Stop runs no callback", function()
  local m, _, W = env()
  hover(m, plant(m, "TargetFrame", screen(m)))
  local first = pick(W)
  local second = pick(W)
  assertEqual(first.canceled, 1, "the first is canceled")
  assertTrue(W.FramePickActive())
  W.FramePickStop()
  assertEqual(second.canceled, 0, "a stop says nothing")
  assertFalse(W.FramePickActive())
  assertNil(W.__framePick.overlay:GetScript("OnUpdate"))
end)

test("frame pick: a raising onPick reaches the error handler and the pick still ends", function()
  local m, _, W = env()
  hover(m, plant(m, "TargetFrame", screen(m)))
  local errs = {}
  m.geterrorhandler = function() return function(e) errs[#errs + 1] = e end end
  W.FramePick({ onPick = function() error("host bug") end })
  tick(W)
  m.setMouseDown("LeftButton", true)
  tick(W)
  m.setMouseDown("LeftButton", false)
  assertEqual(#errs, 1)
  assertFalse(W.FramePickActive())
end)

-- ── the paint ────────────────────────────────────────────────────────────────────────────────

test("frame pick: owner-less paints Ka0s Default; an owner's pick paints its skin's tokens", function()
  local m, Skin, W = env()
  hover(m, plant(m, "TargetFrame", screen(m)))
  pick(W)
  local P = W.__framePick
  assertEqual(#P.strips, 4)
  local c = P.strips[1].__color
  assertEqual(c[1] .. "," .. c[2] .. "," .. c[3], "0.3,0.8,1", "sem.info's Ka0s Default value")
  W.FramePickStop()
  F.owner(Skin, OWNER, "obsidian")
  pick(W, { owner = OWNER })
  local want = Skin:Token(OWNER, "sem.info")
  c = P.strips[4].__color
  assertEqual(c[1] .. "," .. c[2] .. "," .. c[3], want[1] .. "," .. want[2] .. "," .. want[3], "the owner's sem.info")
  local accent = Skin:Token(OWNER, "text.accent")
  local r = P.label:GetTextColor()
  assertEqual(r, accent[1], "the name in text.accent")
  W.FramePickStop()
  pick(W, { owner = OWNER, edge = "text.accent", L = { PICK = "Click to anchor" } })
  c = P.strips[2].__color
  assertEqual(c[1], accent[1], "spec.edge names the edge token")
  tick(W)
  tick(W)
  assertTrue(P.label:GetText():find("Click to anchor", 1, true) ~= nil, "spec.L words")
  W.FramePickStop()
end)

-- ── the reads ────────────────────────────────────────────────────────────────────────────────

test("frame pick: MouseFocus answers the topmost focus, or nil", function()
  local m, _, W = env()
  local a, b = m.CreateFrame("Frame"), m.CreateFrame("Frame")
  m.GetMouseFoci = function() return { a, b } end
  assertTrue(W.MouseFocus() == a)
  m.GetMouseFoci = function() return {} end
  assertNil(W.MouseFocus())
  m.GetMouseFoci = function() error("refused") end
  assertNil(W.MouseFocus())
  m.GetMouseFoci = nil
  assertNil(W.MouseFocus())
end)

test("frame pick: ResolveFrame answers a live, unforbidden frame by its global name", function()
  local m, _, W = env()
  local f = m.CreateFrame("Frame")
  rawset(f, "GetObjectType", function() return "Frame" end)
  _G.LKFramePickProbe = f
  _G.LKFramePickString = "not a frame"
  local ok, err = pcall(function()
    assertTrue(W.ResolveFrame("LKFramePickProbe") == f)
    assertNil(W.ResolveFrame("LKFramePickString"), "not a frame")
    assertNil(W.ResolveFrame("LKFramePickMissing"), "not loaded yet")
    assertNil(W.ResolveFrame(""))
    assertNil(W.ResolveFrame(nil))
    rawset(f, "IsForbidden", function() return true end)
    assertNil(W.ResolveFrame("LKFramePickProbe"), "forbidden")
  end)
  _G.LKFramePickProbe, _G.LKFramePickString = nil, nil
  if not ok then error(err, 0) end
end)
