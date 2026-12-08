-- tests/test_core_pixel_watch.lua -- LibKa0s-Core-1.0's pixel watch and where it stops: CorePixel
-- minor 3's `__WatchPixels(frame, stopAt)`, `PixelStop(root)` and `RefreshPixels()` (LibKa0s#132,
-- ISS-LK132 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP, the owner's option 1).
--
-- THE GAP. The watch post-hooks `SetScale` on the watched frame and on every ancestor, and a
-- per-instance `hooksecurefunc` writes a `SetScale` key onto each one: Blizzard's frames and other
-- addons' frames included. A host that hangs a panel off a frame it does not own could not use a
-- pixel-true widget without writing onto that frame. A stop bounds the walk, inclusive, and the
-- default (no stop anywhere) walks exactly as before.
--
-- The bench: Core and CorePixel alone; a `hooksecurefunc` that post-hooks for real by writing the
-- wrapper onto the table, as the client's does, so "gains a key" is `rawget(f, "SetScale")`; frames
-- whose `SetScale` is the kit's shared method (no key until a hook writes one), and a `GetParent`
-- that answers the parent each was made under. `PF` stands in for a non-owned Blizzard frame under
-- UIParent (ProfessionsFrame), `win` for the host's window under it and `body` for its child.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

--- Answers m, Core and the chain { PF, win, body } under m.UIParent.
local function env()
  local m = F.env({ files = { "Core", "CorePixel" } })
  m.hooksecurefunc = function(t, name, fn)
    local orig = t[name]
    rawset(t, name, function(...) local r = orig(...); fn(...); return r end)
  end
  rawset(m.UIParent, "GetParent", function() return nil end)
  local make = m.CreateFrame
  m.CreateFrame = function(kind, name, parent, ...)
    local f = make(kind, name, parent, ...)
    rawset(f, "GetParent", function() return parent end)
    return f
  end
  local PF = m.CreateFrame("Frame", "ProfessionsFrame", m.UIParent)
  local win = m.CreateFrame("Frame", "HostWindow", PF)
  local body = m.CreateFrame("Frame", nil, win)
  return m, m.LibStub("LibKa0s-Core-1.0"), PF, win, body
end

local function keyed(f) return rawget(f, "SetScale") ~= nil end

--- The capitalized keys a frame carries, as one sorted string: the API surface a write would change.
local function capKeys(f)
  local out = {}
  for k in pairs(f) do if type(k) == "string" and k:match("^%u") then out[#out + 1] = k end end
  table.sort(out)
  return table.concat(out, ",")
end

local function screenHooks(m)
  local n = 0
  for _, row in ipairs(m.__hooks()) do
    if row.kind == "HookScript" and rawequal(row.target, m.UIParent) and row.name == "OnSizeChanged" then n = n + 1 end
  end
  return n
end

test("core pixel watch: with no stop the walk post-hooks the frame and every ancestor (unchanged)", function()
  local m, core, PF, win, body = env()
  core.__WatchPixels(body)
  for _, f in ipairs({ body, win, PF, m.UIParent }) do
    assertTrue(keyed(f), (f:GetName() or "a frame") .. " carries the SetScale post-hook")
  end
  assertEqual(screenHooks(m), 1, "the screen hook, once")
end)

test("core pixel watch: stopAt bounds the walk, inclusive; nothing above it gains a key", function()
  local m, core, PF, win, body = env()
  core.__WatchPixels(body, win)
  assertTrue(keyed(body), "the watched frame is hooked")
  assertTrue(keyed(win), "the stop itself is hooked (inclusive)")
  assertTrue(not keyed(PF), "the non-owned frame above the stop gains no key")
  assertTrue(not keyed(m.UIParent), "UIParent gains no SetScale key")
  assertNil(core.__pxScales[PF], "and is not recorded")
end)

test("core pixel watch: stopAt == frame hooks the frame alone", function()
  local m, core, PF, win, body = env()
  core.__WatchPixels(body, body)
  assertTrue(keyed(body))
  for _, f in ipairs({ win, PF, m.UIParent }) do assertTrue(not keyed(f), "nothing above the frame") end
end)

test("core pixel watch: a stopAt not on the chain fails closed: only the watched frame is hooked", function()
  local m, core, PF, win, body = env()
  local stranger = m.CreateFrame("Frame", nil, m.UIParent)
  core.__WatchPixels(body, stranger)
  assertTrue(keyed(body), "the watched frame is hooked")
  for _, f in ipairs({ win, PF, m.UIParent, stranger }) do assertTrue(not keyed(f), "nothing else is") end
  local m2, core2, PF2, win2, body2 = env()
  core2.__WatchPixels(body2, {})
  assertTrue(keyed(body2) and not keyed(win2) and not keyed(PF2) and not keyed(m2.UIParent), "a non-frame stop too")
end)

test("core pixel watch: PixelStop(root) bounds a later walk made with no stopAt (a widget, a skin repaint)", function()
  local m, core, PF, win, body = env()
  core.PixelStop(win)
  core.__WatchPixels(body)
  core.__PixelBackdrop(body)
  assertTrue(keyed(body) and keyed(win), "the frame and the stop are hooked")
  assertTrue(not keyed(PF) and not keyed(m.UIParent), "the registered stop bounds a walk that named none")
  assertTrue(core.__pxStops[win] == true, "recorded in the library's own weak table")
  assertTrue(rawget(win, "__pxStop") == nil and capKeys(win):find("PixelStop", 1, true) == nil, "nothing written on the root")
end)

test("core pixel watch: PixelStop answers the root, refuses a non-frame, and takes a colon call", function()
  local _, core, _, win, body = env()
  assertTrue(core.PixelStop(win) == win, "answers the root")
  assertNil(core.PixelStop({}), "a table that is not a frame: nil")
  assertNil(core.PixelStop(nil), "nil: nil")
  assertNil(core.PixelStop("HostWindow"), "a name: nil")
  assertTrue(core:PixelStop(body) == body, "Core:PixelStop(root) is Core.PixelStop(root)")
  assertTrue(core.__pxStops[body] == true, "the colon call recorded the root")
  assertEqual(core.MODULES.CorePixel, 3, "CorePixel reports minor 3")
end)

test("core pixel watch: a stop registered after a walk does not undo hooks already made", function()
  local m, core, PF, win, body = env()
  core.__WatchPixels(body)
  assertTrue(keyed(PF), "the default walk reached the non-owned frame")
  core.PixelStop(win)
  local other = m.CreateFrame("Frame", nil, win)
  core.__WatchPixels(other)
  assertTrue(keyed(PF) and keyed(m.UIParent), "a hook cannot be unmade: register the root before building")
  assertTrue(keyed(other), "a later walk still hooks below the stop")
end)

test("core pixel watch: the screen hook is made under a stop too, and writes no key on UIParent", function()
  local m, core, _, win, body = env()
  local before = capKeys(m.UIParent)
  core.__WatchPixels(body, win)
  assertEqual(screenHooks(m), 1, "UIParent's OnSizeChanged is hooked once")
  assertEqual(capKeys(m.UIParent), before, "HookScript writes no capitalized key on UIParent")
  assertTrue(not keyed(m.UIParent), "and no SetScale key")
end)

test("core pixel watch: a UI scale change (UIParent OnSizeChanged) still reaches the listeners under a stop", function()
  local m, core, _, win, body = env()
  local ran = 0
  core.__OnPixelScale("test", function() ran = ran + 1 end)
  core.PixelStop(win)
  core.__WatchPixels(body)
  assertEqual(m.__fireHooks({ kind = "HookScript", target = m.UIParent, name = "OnSizeChanged" }, 1280, 720), 1)
  assertEqual(ran, 1, "the listener ran on the screen change")
  win:SetScale(0.5)
  assertEqual(ran, 2, "the stop's own SetScale hook reaches it too")
end)

test("core pixel watch: RefreshPixels runs every listener once and routes a listener's error to geterrorhandler", function()
  local m, core = env()
  local a, b, caught = 0, 0, nil
  core.__OnPixelScale("a", function() a = a + 1 end)
  core.__OnPixelScale("boom", function() error("listener broke") end)
  core.__OnPixelScale("b", function() b = b + 1 end)
  m.geterrorhandler = function() return function(err) caught = err end end
  core.RefreshPixels()
  assertEqual(a, 1, "every listener ran once")
  assertEqual(b, 1, "a raising listener stops no other")
  assertTrue(type(caught) == "string" and caught:find("listener broke", 1, true) ~= nil, "the error reached the handler")
  core:RefreshPixels()
  assertEqual(a, 2, "a colon call runs them too")
end)
