-- tests/test_widgets_draghandle_anchor.lua — LibKa0s-Widgets-1.0: the unlock anchor (LibKa0s#120,
-- LK-120 of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125, the owner's 2026-12-01
-- rulings): WidgetsDragHandle minor 18's `spec.place` and `spec.openSettings`, Widgets minor 31's
-- `dock = "anchor"` and WidgetsDragPlace minor 1 (the side, the width, the stack and its flip, the
-- strip's right-click, the free drop and the opt-in snap).
--
-- Every case runs on tests/fixture_draghandle.lua's geometry bench. Edges (GetLeft, GetBottom,
-- GetRight, GetTop) and the effective scale are given per frame by `at`, in UI units; the bench's
-- catch-all answers any other capitalized key with the frame itself, which the library's guarded
-- reads take for "does not read". UIParent stands in as a 1920 x 1080 screen at scale 1 unless a case
-- says otherwise.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local assertNil   = T.assertNil
local mocks       = T.mocks
local W           = T.widgets

local Bench        = dofile("tests/fixture_draghandle.lua")
local test         = Bench.test
local geomFrame    = Bench.geomFrame
local stubMeasurer = Bench.stubMeasurer

local D = W.DRAG_HANDLE

--- Give `f` a rect (UI units) and an effective scale; answers `f`.
local function at(f, left, bottom, right, top, scale)
  rawset(f, "GetLeft", function() return left end)
  rawset(f, "GetBottom", function() return bottom end)
  rawset(f, "GetRight", function() return right end)
  rawset(f, "GetTop", function() return top end)
  rawset(f, "GetEffectiveScale", function() return scale or 1 end)
  f.__w, f.__h = right - left, top - bottom
  return f
end

--- The stand-in UIParent as a `w` x `h` screen at scale 1.
local function screen(w, h)
  at(mocks.UIParent, 0, 0, w or 1920, h or 1080, 1)
end

--- The mouse and the strata, recorded rather than swallowed by the catch-all.
local function record(f)
  rawset(f, "EnableMouse", function(self, v) self.__mouse = v and true or false end)
  rawset(f, "SetFrameLevel", function(self, v) self.__level = v end)
  rawset(f, "GetFrameLevel", function(self) return self.__level end)
  return f
end

--- A display (the extent) at `rect` and a handle placed on it by `place` (merged over the defaults).
local function anchor(place, over, rect)
  screen()
  stubMeasurer()
  local ext = record(at(geomFrame(), unpack(rect or { 800, 400, 1100, 600 })))
  local p = { extent = ext, grow = "DOWN" }
  for k, v in pairs(place or {}) do p[k] = v end
  local spec = { label = "Bar", moveFrame = ext, place = p }
  for k, v in pairs(over or {}) do spec[k] = v end
  local h = W.DragHandle(mocks.UIParent, spec)
  return h, ext, spec
end

local function pt(f, i)
  local p, rel, rp, x, y = f:GetPoint(i or 1)
  return { p = p, rel = rel, rp = rp, x = x, y = y }
end

local function assertAt(f, p, rel, rp, y, label)
  local got = pt(f)
  assertEqual(got.p, p, label)
  assertTrue(got.rel == rel, (label or "") .. ": the relative frame")
  assertEqual(got.rp, rp, label)
  assertEqual(got.x, 0, label)
  assertEqual(got.y, y, label)
end

--- A test strip docked to `h` (`dock = "anchor"`), its mouse recorded from the start.
local function strip(h)
  local s = record(W.TestStrip(mocks.UIParent, { kind = "test", text = "TEST MODE" }))
  return W.DockTestStrip(s, { dock = "anchor", handle = h })
end

-- ── the versions ─────────────────────────────────────────────────────────────────────────────

test("anchor: WidgetsDragPlace is at minor 3, WidgetsDragHandle 19, Widgets 32", function()
  assertEqual(W.MODULES.WidgetsDragPlace, 3)
  assertEqual(W.MODULES.WidgetsDragHandle, 19)
  assertEqual(W.MODULES.Widgets, 32)
  assertEqual(W.__placeShellMinor, W.MINOR, "paired on the live shell")
end)

-- ── the side ─────────────────────────────────────────────────────────────────────────────────

test("anchor: AnchorSide puts the anchor under a display growing up and on top of every other", function()
  assertEqual(W.AnchorSide("UP"), "BOTTOM")
  assertEqual(W.AnchorSide("DOWN"), "TOP")
  for _, g in ipairs({ "LEFT", "RIGHT", "CENTER", "center", "", 42 }) do
    assertEqual(W.AnchorSide(g), "TOP", tostring(g))
  end
  assertEqual(W.AnchorSide(nil), "TOP", "no growth: on top")
end)

test("anchor: a compound direction decides by its vertical part", function()
  for _, g in ipairs({ "right_up", "rightUp", "UP_LEFT", "leftUp", "upright" }) do
    assertEqual(W.AnchorSide(g), "BOTTOM", g)
  end
  for _, g in ipairs({ "right_down", "rightDown", "DOWN_LEFT", "leftdown" }) do
    assertEqual(W.AnchorSide(g), "TOP", g)
  end
end)

test("anchor: an explicit side wins, and a getter growth is read", function()
  assertEqual(W.AnchorSide("UP", "TOP"), "TOP")
  assertEqual(W.AnchorSide("DOWN", "bottom"), "BOTTOM")
  assertEqual(W.AnchorSide("UP", "LEFT"), "BOTTOM", "a side that is not TOP or BOTTOM is ignored")
  assertEqual(W.AnchorSide(function() return "UP" end), "BOTTOM")
  assertEqual(W.AnchorSide(function() error("boom") end), "TOP", "a raising getter reads as no growth")
end)

test("anchor: Place sits on the side the display grows away from, GAP clear, centered", function()
  local h, ext = anchor({ grow = "DOWN" })
  assertEqual(h:Place(), "TOP")
  assertAt(h, "BOTTOM", ext, "TOP", D.GAP, "growing down: on top")
  assertEqual(h:Side(), "TOP")
  local up, ext2 = anchor({ grow = "UP" })
  assertEqual(up:Place(), "BOTTOM")
  assertAt(up, "TOP", ext2, "BOTTOM", -D.GAP, "growing up: underneath")
  assertFalse(up:IsFlipped())
  assertTrue(up:Extent() == ext2)
end)

test("anchor: the growth is read again on every placement", function()
  local grow = "DOWN"
  local h, ext = anchor({ grow = function() return grow end })
  h:Place()
  assertAt(h, "BOTTOM", ext, "TOP", D.GAP)
  grow = "rightUp"
  h:Place()
  assertAt(h, "TOP", ext, "BOTTOM", -D.GAP, "the host's setting changed")
end)

test("anchor: the look is today's: 18px tall, the label the host's name, unchanged", function()
  local h = anchor()
  assertEqual(h:GetHeight(), 18)
  assertEqual(D.GAP, 2)
  assertEqual(h.label:GetText(), "Bar", "no grow words appended (ruling Q2)")
end)

-- ── the width ────────────────────────────────────────────────────────────────────────────────

test("anchor: the width is the extent's where it is wider than the label", function()
  local h = anchor(nil, nil, { 800, 400, 1100, 600 })
  h:Place()
  assertEqual(h:GetWidth(), 300)
end)

test("anchor: the width is the label's where the extent is narrower (max rule)", function()
  local h = anchor(nil, nil, { 800, 400, 840, 600 })
  h:Place()
  assertEqual(h:GetWidth(), h:Measure(), "never narrower than its own label and marks")
  assertTrue(h:Measure() > 40)
end)

test("anchor: an extent whose width does not read gives the natural width", function()
  local h, ext = anchor()
  rawset(ext, "GetWidth", function() error("Can't measure restricted regions") end)
  h:Place()
  assertEqual(h:GetWidth(), h:Measure())
end)

--- Run `fn` with the client's view of a secret number: `type()` answers "number" for a Kit.secret
--- wrapper (the simulator answers "table", stated in testkit/secrets.lua) and `issecretvalue` knows
--- it. Every inspection of a wrapper is logged in order. Restores both globals, raising or not.
local Kit = dofile("tests/_kit/framework.lua")
local function asClient(fn)
  local realType, before = type, rawget(_G, "issecretvalue")
  local log = {}
  rawset(_G, "type", function(v)
    if Kit.isSecret(v) then log[#log + 1] = "type"; return "number" end
    return realType(v)
  end)
  rawset(_G, "issecretvalue", function(v)
    local s = Kit.isSecret(v)
    if s then log[#log + 1] = "issecretvalue" end
    return s
  end)
  local ok, err = pcall(fn)
  rawset(_G, "type", realType)
  rawset(_G, "issecretvalue", before)
  if not ok then error(err, 0) end
  return log
end

test("anchor: a secret extent width is asked about before anything inspects it (secret anchor)", function()
  -- In the client `type()` of a secret number is "number" and any comparison of it raises, so the
  -- secret test must come before `v ~= v`. red under: WidgetsDragPlace minor 1, whose `finite`
  -- compared first ("attempt to compare local 'v' (a secret number value)", Aura Master's preset
  -- picker and `/am unlock`, 2026-12-02). The Lua 5.1 simulator cannot trap a self-comparison, so
  -- the order is asserted explicitly, as testkit/secrets.lua asks.
  local h, ext = anchor()
  local s = Kit.secret(300)
  rawset(ext, "GetWidth", function() return s end)
  local log = asClient(function() h:Place() end)
  assertTrue(#log > 0, "the secret width was read")
  assertEqual(log[1], "issecretvalue", "the first inspection of the secret is the secret test")
  for i = 1, #log do assertEqual(log[i], "issecretvalue", "never type() first, read " .. i) end
  assertEqual(h:GetWidth(), h:Measure(), "a secret width is a width that does not read: the natural width")
end)

test("anchor: a secret top edge where the stack would clip means no flip, and no raise", function()
  -- The geometry of the off-the-top flip case below, whose plain edges flip; a secret top reads as
  -- "does not read", which is no flip. red under: minor 1, which compared the secret top first.
  local h, ext = anchor({ grow = "DOWN" }, nil, { 800, 900, 1100, 1070 })
  h:Show()
  rawset(ext, "GetTop", function() return Kit.secret(1070) end)
  local side
  local log = asClient(function() side = h:Place() end)
  assertTrue(#log > 0, "the secret top was read")
  assertEqual(log[1], "issecretvalue", "the secret top is asked about first")
  assertEqual(side, "TOP", "the wanted side")
  assertFalse(h:IsFlipped(), "unflipped")
end)

test("anchor: an extent getter names the frame measured", function()
  screen(); stubMeasurer()
  local mover = at(geomFrame(), 800, 400, 820, 420)
  local block = at(geomFrame(), 800, 400, 1200, 700)
  local h = W.DragHandle(mocks.UIParent, { label = "Bar", moveFrame = mover,
    place = { extent = function() return block end, grow = "DOWN" } })
  h:Place()
  assertEqual(h:GetWidth(), 400, "the whole block, not the one-element anchor")
  assertAt(h, "BOTTOM", block, "TOP", D.GAP)
end)

test("anchor: a frame extent re-places on its size change, without a width re-fit in combat", function()
  local h, ext = anchor()
  h:Place()
  ext.__w = 500
  ext:__fire("OnSizeChanged")
  assertEqual(h:GetWidth(), 500)
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  ext.__w = 700
  ext:__fire("OnSizeChanged")
  mocks.InCombatLockdown = saved
  assertEqual(h:GetWidth(), 500, "combat: anchored, not re-measured")
end)

-- ── place.width (WidgetsDragPlace minor 3, LibKa0s#131) ─────────────────────────────────────────
--
-- The host states the width: `place.width`, a number or a getter in the handle's UI units, read on
-- every placement. It REPLACES the extent read for the floor (ApplyWidth's max rule still holds), and
-- a docked strip sizes to the engine's read of the handle, else the width the library last gave the
-- handle, else `place.width`, else the extent. On a secret anchor (Aura Master's containers on an
-- engine frame) every read is secret: a `Kit.secret` wrapper is a table here, which `finite` rejects
-- as the client's `issecretvalue` does.

--- Make `f`'s width read secret.
local function secretWidth(f) rawset(f, "GetWidth", function() return Kit.secret(999) end) end

test("anchor: place.width floors the width where the extent is narrower", function()
  local h = anchor({ width = 300 }, nil, { 800, 400, 840, 600 })
  h:Place()
  assertEqual(h:GetWidth(), 300)
end)

test("anchor: place.width never makes the handle narrower than its label (max rule)", function()
  local h = anchor({ width = 10 })
  h:Place()
  assertEqual(h:GetWidth(), h:Measure())
end)

test("anchor: place.width replaces the extent read, which is never called", function()
  local h, ext = anchor({ width = 260 })
  local calls = 0
  rawset(ext, "GetWidth", function() calls = calls + 1; return 300 end)
  h:Place()
  assertEqual(calls, 0, "the extent's width is not read for the floor")
  assertEqual(h:GetWidth(), math.max(260, h:Measure()))
end)

test("anchor: place.width as a getter is read on every placement", function()
  local v = 200
  local h = anchor({ width = function() return v end }, nil, { 800, 400, 840, 600 })
  h:Place()
  assertEqual(h:GetWidth(), 200)
  v = 320
  h:Place()
  assertEqual(h:GetWidth(), 320, "a configuration change follows without a rebuild")
end)

test("anchor: a place.width getter that raises falls back to the extent", function()
  local h = anchor({ width = function() error("no config yet") end })
  h:Place()
  assertEqual(h:GetWidth(), 300, "the extent's width, as without width")
end)

test("anchor: a secret place.width is asked about before anything inspects it", function()
  local s = Kit.secret(500)
  local h = anchor({ width = function() return s end })
  local log = asClient(function() h:Place() end)
  assertTrue(#log > 0, "the secret width was read")
  for i = 1, #log do assertEqual(log[i], "issecretvalue", "never type() first, read " .. i) end
  assertEqual(h:GetWidth(), 300, "a rejected width counts as none: the extent's")
end)

test("anchor: a negative or non-finite place.width is ignored", function()
  for _, v in ipairs({ -1, 0 / 0, math.huge, -math.huge, "300" }) do
    local h = anchor({ width = v })
    h:Place()
    assertEqual(h:GetWidth(), 300, tostring(v) .. ": the extent's width")
  end
end)

test("anchor: on a secret anchor the docked strip takes the width the handle was given", function()
  local h, ext = anchor({ width = 300 })
  local s = strip(h)
  h:Show(); s:Show()
  secretWidth(ext); secretWidth(h)
  h:Place()
  assertEqual(h.__w, 300, "the handle was given the host's width")
  assertEqual(s:GetWidth(), 300, "and the strip matches it, never zero")
end)

test("anchor: on a secret anchor a handle that overhangs gives the strip its own width", function()
  local h, ext = anchor({ width = 20 })
  local s = strip(h)
  h:Show(); s:Show()
  secretWidth(ext); secretWidth(h)
  h:Place()
  assertTrue(h:Measure() > 20, "the label is wider than the block")
  assertEqual(s:GetWidth(), h:Measure(), "the test strip matches the drag strip, not the block")
end)

test("anchor: a strip whose handle was never fitted takes place.width, never zero", function()
  local h, ext = anchor({ width = 300 })
  h:Hide()
  local s = strip(h)
  secretWidth(ext); secretWidth(h)
  s:Show()
  s:Place()
  assertNil(h.__appliedWidth, "the handle was never fitted")
  assertEqual(s:GetWidth(), 300, "the host's width")
end)

test("anchor: a host's own SetWidth after a fit drops the remembered width", function()
  local v = 300
  local h, ext = anchor({ width = function() return v end })
  local s = strip(h)
  h:Show(); s:Show()
  h:Place()
  assertEqual(h.__appliedWidth, 300, "the fit is remembered")
  h:SetWidth(77)
  assertNil(h.__appliedWidth, "the host's own width drops it")
  v = 250
  secretWidth(ext); secretWidth(h)
  s:Place()
  assertEqual(s:GetWidth(), 250, "secret reads fall through to place.width, not a stale fit")
end)

test("anchor: in combat a placement keeps the last applied width for the strip", function()
  local v = 300
  local h, ext = anchor({ width = function() return v end })
  local s = strip(h)
  h:Show(); s:Show()
  h:Place()
  v = 250
  secretWidth(h)
  local saved = mocks.InCombatLockdown
  mocks.InCombatLockdown = function() return true end
  local ok, err = pcall(function() ext:__fire("OnSizeChanged") end)
  mocks.InCombatLockdown = saved
  if not ok then error(err, 0) end
  assertEqual(h.__w, 300, "combat: no re-fit")
  assertEqual(s:GetWidth(), 300, "the strip keeps the handle's last applied width")
end)

test("anchor: without place.width plain geometry is unchanged", function()
  local h = anchor()
  local s = strip(h)
  h:Show(); s:Show()
  h:Place()
  assertEqual(h:GetWidth(), 300, "the extent's width")
  assertEqual(s:GetWidth(), h:GetWidth(), "the strip reads the handle")
  assertEqual(h.__appliedWidth, 300, "the fit is remembered, read only when the handle's width does not")
end)

-- ── the strip and the flip ───────────────────────────────────────────────────────────────────

test("anchor: the strip stacks beyond the handle on the same side, as wide as it", function()
  local h, ext = anchor({ grow = "UP" })
  local s = strip(h)
  h:Show(); s:Show()
  h:Place()
  assertAt(h, "TOP", ext, "BOTTOM", -D.GAP, "the handle under the display")
  assertAt(s, "TOP", ext, "BOTTOM", -(D.GAP + D.HEIGHT + D.GAP), "the strip under the handle")
  assertEqual(s:GetWidth(), h:GetWidth())
  assertFalse(s:IsFlipped())
  local h2, ext2 = anchor({ grow = "DOWN" })
  local s2 = strip(h2)
  h2:Show(); s2:Show(); h2:Place()
  assertAt(s2, "BOTTOM", ext2, "TOP", D.GAP + D.HEIGHT + D.GAP, "growing down: above the handle")
end)

test("anchor: with the handle hidden (locked) the strip takes the handle's slot", function()
  local h, ext = anchor({ grow = "UP" })
  local s = strip(h)
  s:Show(); h:Hide()
  h:Place()
  assertAt(s, "TOP", ext, "BOTTOM", -D.GAP, "the handle's own slot")
  h:Show(); h:__fire("OnShow")
  assertAt(s, "TOP", ext, "BOTTOM", -(D.GAP + D.HEIGHT + D.GAP), "the handle's show re-places it")
  h:Hide(); h:__fire("OnHide")
  assertAt(s, "TOP", ext, "BOTTOM", -D.GAP, "and its hide")
end)

test("anchor: the strip never covers the display", function()
  for _, grow in ipairs({ "UP", "DOWN" }) do
    local h, ext = anchor({ grow = grow })
    local s = strip(h)
    h:Show(); s:Show(); h:Place()
    local got = pt(s)
    if grow == "UP" then
      assertTrue(got.rp == "BOTTOM" and got.y < 0, grow)
    else
      assertTrue(got.rp == "TOP" and got.y > 0, grow)
    end
    assertTrue(got.rel == ext)
  end
end)

test("anchor: the handle and the strip flip together off the top of the screen", function()
  -- Growing down at the screen's top: 1070 + 2 + 18 + 2 + 18 reaches past 1080.
  local h, ext = anchor({ grow = "DOWN" }, nil, { 800, 900, 1100, 1070 })
  local s = strip(h)
  h:Show(); s:Show()
  assertEqual(h:Place(), "BOTTOM")
  assertTrue(h:IsFlipped()); assertTrue(s:IsFlipped())
  assertAt(h, "TOP", ext, "BOTTOM", -D.GAP, "the handle flipped under")
  assertAt(s, "TOP", ext, "BOTTOM", -(D.GAP + D.HEIGHT + D.GAP), "the strip with it, still beyond it")
end)

test("anchor: the handle and the strip flip together off the bottom of the screen", function()
  local h, ext = anchor({ grow = "UP" }, nil, { 800, 10, 1100, 200 })
  local s = strip(h)
  h:Show(); s:Show()
  assertEqual(h:Place(), "TOP")
  assertTrue(h:IsFlipped()); assertTrue(s:IsFlipped())
  assertAt(h, "BOTTOM", ext, "TOP", D.GAP)
  assertAt(s, "BOTTOM", ext, "TOP", D.GAP + D.HEIGHT + D.GAP)
end)

test("anchor: the flip counts what shows: the handle alone fits where handle and strip do not", function()
  -- 1050 + 2 + 18 = 1070 fits; + 2 + 18 = 1090 does not.
  local h = anchor({ grow = "DOWN" }, nil, { 800, 900, 1100, 1050 })
  local s = strip(h)
  h:Show(); s:Hide()
  assertEqual(h:Place(), "TOP", "the handle alone fits")
  s:Show()
  assertEqual(h:Place(), "BOTTOM", "with the strip the stack flips")
end)

test("anchor: a screen edge that does not read means no flip", function()
  local h = anchor({ grow = "DOWN" }, nil, { 800, 900, 1100, 1070 })
  rawset(mocks.UIParent, "GetTop", function() error("restricted") end)
  h:Show()
  assertEqual(h:Place(), "TOP")
  assertFalse(h:IsFlipped())
end)

test("anchor: the strip takes the handle's strata band and the display's chrome level", function()
  local h, ext = anchor()
  rawset(ext, "GetFrameLevel", function() return 10 end)
  local s = strip(h)
  h:Place()
  assertEqual(s.__level, 15)
end)

-- ── the right-click ──────────────────────────────────────────────────────────────────────────

test("anchor: one openSettings drives the gear, the handle's right-click and the strip's", function()
  local seen = {}
  local h = anchor(nil, { openSettings = function(button) seen[#seen + 1] = button end })
  local s = strip(h)
  h:Show(); h:Place()
  h.settings:__fire("OnClick", "LeftButton")
  h:__fire("OnClick", "RightButton")
  s:__fire("OnMouseUp", "RightButton")
  s:__fire("OnMouseUp", "LeftButton")
  assertEqual(table.concat(seen, ","), "LeftButton,RightButton,RightButton", "the same function, three ways")
end)

test("anchor: openSettings wins over onRightClick, onSettings and a settings function", function()
  local seen = {}
  local h = anchor(nil, {
    openSettings = function() seen[#seen + 1] = "open" end,
    onRightClick = function() seen[#seen + 1] = "right" end,
    onSettings = function() seen[#seen + 1] = "settings" end,
  })
  h:__fire("OnClick", "RightButton")
  h.settings:__fire("OnClick", "LeftButton")
  assertEqual(table.concat(seen, ","), "open,open")
end)

test("anchor: the strip takes the mouse only while the handle shows (unlocked)", function()
  local opened = 0
  local h = anchor(nil, { openSettings = function() opened = opened + 1 end })
  local s = strip(h)
  h:Hide(); s:Show(); h:Place()
  assertFalse(s.__mouse, "locked: no mouse")
  s:__fire("OnMouseUp", "RightButton")
  assertEqual(opened, 0, "and no click")
  h:Show(); h:Place()
  assertTrue(s.__mouse, "unlocked: the mouse")
  s:__fire("OnMouseUp", "RightButton")
  assertEqual(opened, 1)
end)

test("anchor: a raising openSettings is reported, not raised", function()
  local reported = 0
  local saved = mocks.geterrorhandler
  mocks.geterrorhandler = function() return function() reported = reported + 1 end end
  local h = anchor(nil, { openSettings = function() error("boom") end })
  h:__fire("OnClick", "RightButton")
  mocks.geterrorhandler = saved
  assertEqual(reported, 1)
end)

test("anchor: an anchor strip wires no test-mode menu of its own", function()
  local s = W.TestStrip(mocks.UIParent, { dock = "anchor", handle = anchor(), onEnd = function() end })
  assertTrue(s.IsFlipped ~= nil, "docked")
  s:__fire("OnMouseUp", "RightButton")   -- the handle is hidden: nothing, and no ContextMenu
end)

-- ── the close mark ───────────────────────────────────────────────────────────────────────────

test("anchor: the X is optional on a HUD anchor (ruling Q5)", function()
  local h = anchor()
  assertNil(h.close, "no onClose: no X")
  assertTrue(h.settings ~= nil, "the gear stays")
  local closed = 0
  local h2 = anchor(nil, { onClose = function() closed = closed + 1 end })
  assertTrue(h2.close ~= nil, "a host that passes one gets its X")
  h2.close:__fire("OnClick", "LeftButton")
  assertEqual(closed, 1)
end)

-- ── the free drop ────────────────────────────────────────────────────────────────────────────

test("anchor: DropRecord keeps the grow origin as the saved point", function()
  local r = W.DropRecord(100, 200, 400, 300, 1920, 1080, "UP")
  assertEqual(r.point, "BOTTOM"); assertEqual(r.relPoint, "BOTTOM")
  assertEqual(r.x, 250 - 960); assertEqual(r.y, 200)
  r = W.DropRecord(100, 200, 400, 300, 1920, 1080, "DOWN")
  assertEqual(r.point, "TOP"); assertEqual(r.x, 250 - 960); assertEqual(r.y, 300 - 1080)
  r = W.DropRecord(100, 200, 400, 300, 1920, 1080, "right_down")
  assertEqual(r.point, "TOPLEFT"); assertEqual(r.x, 100); assertEqual(r.y, 300 - 1080)
  r = W.DropRecord(100, 200, 400, 300, 1920, 1080, "leftUp")
  assertEqual(r.point, "BOTTOMRIGHT"); assertEqual(r.x, 400 - 1920); assertEqual(r.y, 200)
  r = W.DropRecord(100, 200, 400, 300, 1920, 1080, nil)
  assertEqual(r.point, "TOP", "no growth: the top center")
end)

test("anchor: DropRecord clamps only to the screen", function()
  local r = W.DropRecord(1800, -50, 2100, 50, 1920, 1080, "UP")
  assertEqual(r.point, "BOTTOM")
  assertEqual(r.x, (1620 + 1920) / 2 - 960, "shifted back onto the right edge")
  assertEqual(r.y, 0, "and onto the bottom")
  r = W.DropRecord(2600, 100, 2900, 200, 4000, 1080, "UP")
  assertEqual(r.x, 2750 - 2000, "a wide UIParent keeps a drop 2600 units out")
  assertNil(W.DropRecord(0 / 0, 0, 1, 1, 1920, 1080), "a NaN reads nothing")
  assertNil(W.DropRecord(0, 0, 1, 1, nil, 1080))
end)

test("anchor: a drag stop records the drop, re-anchors the frame to it and tells onDrop first", function()
  local got, order = {}, {}
  local h, ext, spec = anchor({ grow = "UP", onDrop = function(rec, hit)
    got.rec, got.hit = rec, hit
    order[#order + 1] = "drop"
  end }, { onDragStop = function() order[#order + 1] = "stop" end })
  at(ext, 300, 500, 600, 700)
  h:__fire("OnDragStart")
  assertTrue(ext.__moving)
  h:__fire("OnDragStop")
  assertEqual(table.concat(order, ","), "drop,stop")
  assertEqual(got.rec.point, "BOTTOM"); assertEqual(got.rec.x, 450 - 960); assertEqual(got.rec.y, 500)
  assertNil(got.hit, "no snap: no hit")
  local p = pt(ext)
  assertEqual(p.p, "BOTTOM"); assertTrue(p.rel == mocks.UIParent); assertEqual(p.rp, "BOTTOM")
  assertEqual(p.x, 450 - 960); assertEqual(p.y, 500, "saved exactly where it was released")
  assertTrue(spec ~= nil)
end)

test("anchor: a frame at another scale is anchored in its own units", function()
  local got
  local h, ext = anchor({ grow = "UP", onDrop = function(rec) got = rec end })
  at(ext, 150, 250, 300, 350, 2)   -- 300..600 across, 500..700 up, in UIParent units
  h:__fire("OnDragStart"); h:__fire("OnDragStop")
  assertEqual(got.x, 450 - 960); assertEqual(got.y, 500)
  local p = pt(ext)
  assertEqual(p.x, (450 - 960) / 2); assertEqual(p.y, 250)
end)

test("anchor: without onDrop a drag stop records nothing and leaves the frame to the host", function()
  local stops = 0
  local h, ext = anchor(nil, { onDragStop = function() stops = stops + 1 end })
  ext:ClearAllPoints()
  h:__fire("OnDragStart"); h:__fire("OnDragStop")
  assertEqual(stops, 1)
  assertNil(ext:GetPoint(1), "the host's frame is not anchored by the library")
end)

test("anchor: a drop beside another frame stays where it was released without snap", function()
  local got
  local h, ext = anchor({ grow = "DOWN", onDrop = function(rec, hit) got = { rec = rec, hit = hit } end })
  at(ext, 300, 500, 600, 700)
  h:__fire("OnDragStart"); h:__fire("OnDragStop")
  assertEqual(got.rec.y, 700 - 1080); assertNil(got.hit)
end)

-- ── the snap ─────────────────────────────────────────────────────────────────────────────────

local function rect(l, b, r, t) return { left = l, bottom = b, right = r, top = t } end

test("anchor: SnapNearest picks the nearest side within the radius, overlapping on the other axis", function()
  local target = { key = "A", rect = rect(100, 100, 300, 300) }
  local hit = W.SnapNearest(rect(120, 310, 280, 400), { target })
  assertEqual(hit.key, "A"); assertEqual(hit.side, "top"); assertEqual(hit.dist, 10)
  hit = W.SnapNearest(rect(310, 150, 400, 250), { target })
  assertEqual(hit.side, "right")
  assertNil(W.SnapNearest(rect(120, 330, 280, 400), { target }), "past the 24-unit radius")
  assertNil(W.SnapNearest(rect(400, 310, 500, 400), { target }), "no overlap across")
  hit = W.SnapNearest(rect(120, 330, 280, 400), { target }, 40)
  assertEqual(hit.side, "top", "a host radius")
end)

test("anchor: SnapNearest breaks ties by target order, honors exclude and ignores bad rects", function()
  local a = { key = "A", rect = rect(100, 100, 300, 300) }
  local b = { key = "B", rect = rect(100, 100, 300, 300) }
  assertEqual(W.SnapNearest(rect(120, 310, 280, 400), { a, b }).key, "A")
  assertEqual(W.SnapNearest(rect(120, 310, 280, 400), { a, b }, nil, "A").key, "B")
  assertNil(W.SnapNearest(rect(120, 310, 280, 400), { a, b }, nil, { A = true, B = true }))
  assertNil(W.SnapNearest(rect(120, 310, 280, 400), { { key = "C", rect = { left = 1 } } }))
  assertNil(W.SnapNearest(nil, { a }))
end)

test("anchor: SnapRect moves a rect flush to the hit side, keeping the other axis", function()
  local t = rect(100, 100, 300, 300)
  local r = W.SnapRect(rect(120, 310, 280, 400), { side = "top", rect = t })
  assertEqual(r.bottom, 300); assertEqual(r.top, 390); assertEqual(r.left, 120)
  r = W.SnapRect(rect(310, 150, 400, 250), { side = "right", rect = t })
  assertEqual(r.left, 300); assertEqual(r.right, 390); assertEqual(r.bottom, 150)
  r = W.SnapRect(rect(20, 150, 90, 250), { side = "left", rect = t })
  assertEqual(r.right, 100)
  r = W.SnapRect(rect(120, 20, 280, 95), { side = "bottom", rect = t })
  assertEqual(r.top, 100)
end)

test("anchor: snap measures on the extent, never on the wider anchor", function()
  -- The extent's top is 30 units under the target (out of reach); the anchor on top of it, 2 + 18
  -- tall, comes within 10. Measured on the anchor this would snap; on the extent it does not.
  local other = at(geomFrame(), 800, 630, 1100, 800)
  local h = anchor({ grow = "DOWN", onDrop = function() end,
    snap = { targets = function() return { { key = "other", frame = other } } end } },
    nil, { 800, 400, 1100, 600 })
  h:Show(); h:Place()
  assertNil(W.__dragPlaceKit.tick(h), "30 units on the extent: no hit")
  local near = at(geomFrame(), 800, 610, 1100, 800)
  h.__place.snap.targets = function() return { { key = "near", frame = near } } end
  local hit = W.__dragPlaceKit.tick(h)
  assertEqual(hit and hit.key, "near", "10 units on the extent: a hit")
end)

test("anchor: a snap drag highlights the target and the drop lands flush, hit passed on", function()
  local got
  local h, ext = anchor({ grow = "DOWN", onDrop = function(rec, hit) got = { rec = rec, hit = hit } end,
    snap = { targets = function() return { { key = "T", rect = rect(800, 620, 1100, 800) } } end } })
  h:__fire("OnDragStart")
  local hit = W.__dragPlaceKit.tick(h)
  assertEqual(hit.side, "bottom", "the extent's top 20 under the target's bottom")
  assertTrue(h.__snapHit == hit)
  h:__fire("OnDragStop")
  assertEqual(got.hit.key, "T")
  assertEqual(got.rec.point, "TOP")
  assertEqual(got.rec.y, 620 - 1080, "the extent's top moved flush to the target's bottom")
  assertEqual(pt(ext).y, 620 - 1080)
end)

test("anchor: snap without onDrop is never read", function()
  local h = anchor({ snap = { targets = function() error("never read") end } })
  assertNil(W.__dragPlaceKit.tick(h))
end)

-- ── a handle that did not opt in ─────────────────────────────────────────────────────────────

test("anchor: a DragHandle without spec.place is unchanged: no Place, nothing anchored at build", function()
  screen(); stubMeasurer()
  local h = W.DragHandle(mocks.UIParent, { label = "Bar", moveFrame = geomFrame() })
  assertNil(rawget(h, "Place"))
  assertNil(h:GetPoint(1), "the host owns every SetPoint")
  assertEqual(h:GetWidth(), 0, "and the width")
end)

test("anchor: an anchor strip on a handle without a place spec sits directly above it", function()
  screen(); stubMeasurer()
  local h = W.DragHandle(mocks.UIParent, { label = "Bar", moveFrame = geomFrame() })
  local s = strip(h)
  local p1, p2 = pt(s, 1), pt(s, 2)
  assertEqual(p1.p, "BOTTOMLEFT"); assertTrue(p1.rel == h); assertEqual(p1.y, D.GAP)
  assertEqual(p2.p, "BOTTOMRIGHT")
end)

-- ── review fixes: the stack closes up, and the mouse follows the handle ────────────────────────

test("anchor: hiding the inner of two docked strips closes the stack up", function()
  local h, ext = anchor({ grow = "UP" })
  local inner, outer = strip(h), strip(h)
  h:Show(); inner:Show(); outer:Show(); h:Place()
  local slot = -(D.GAP + D.HEIGHT + D.GAP)
  assertAt(inner, "TOP", ext, "BOTTOM", slot, "the inner strip next to the handle")
  inner:Hide(); inner:__fire("OnHide")
  assertAt(outer, "TOP", ext, "BOTTOM", slot, "the outer strip takes the hidden one's slot")
end)

test("anchor: a strip's hide refreshes the flip the stack decides", function()
  -- 1050 + 2 + 18 = 1070 fits; with a strip, 1090 does not.
  local h = anchor({ grow = "DOWN" }, nil, { 800, 900, 1100, 1050 })
  local s = strip(h)
  h:Show(); s:Show()
  assertEqual(h:Place(), "BOTTOM", "handle and strip flip")
  s:Hide(); s:__fire("OnHide")
  assertEqual(h:Side(), "TOP", "the handle alone fits again, without a host Place")
  assertFalse(h:IsFlipped())
end)

test("anchor: without a place spec the strip's mouse follows the handle's show and hide", function()
  screen(); stubMeasurer()
  local opened = 0
  local h = W.DragHandle(mocks.UIParent, { label = "Bar", moveFrame = geomFrame(),
                                           openSettings = function() opened = opened + 1 end })
  h:Hide()
  local s = strip(h)
  s:Show()
  assertFalse(s.__mouse, "docked while locked: no mouse")
  h:Show(); h:__fire("OnShow")
  assertTrue(s.__mouse, "the unlock turns the mouse on")
  s:__fire("OnMouseUp", "RightButton")
  assertEqual(opened, 1, "and the right-click reaches openSettings")
  h:Hide(); h:__fire("OnHide")
  assertFalse(s.__mouse, "the lock turns it off again")
end)

test("anchor: a strip re-docked to another handle no longer follows the first", function()
  screen(); stubMeasurer()
  local h1 = W.DragHandle(mocks.UIParent, { label = "A", moveFrame = geomFrame() })
  local h2 = W.DragHandle(mocks.UIParent, { label = "B", moveFrame = geomFrame() })
  local s = strip(h1)
  h2:Hide()
  W.DockTestStrip(s, { dock = "anchor", handle = h2 })
  assertFalse(s.__mouse)
  h1:Show(); h1:__fire("OnShow")
  assertFalse(s.__mouse, "the old handle's show leaves it alone")
  local a, extA = anchor({ grow = "UP" })
  local b = anchor({ grow = "UP" })
  local moved, kept = strip(a), strip(a)
  W.DockTestStrip(moved, { dock = "anchor", handle = b })
  a:Show(); moved:Show(); kept:Show(); a:Place()
  assertAt(kept, "TOP", extA, "BOTTOM", -(D.GAP + D.HEIGHT + D.GAP), "the old stack closes up without it")
end)
