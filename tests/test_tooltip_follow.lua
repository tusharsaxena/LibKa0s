-- tests/test_tooltip_follow.lua — LibKa0s-Tooltip-1.0 minor 2's wrappers (LibKa0s#124 part 2,
-- LK-124A of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125): PlaceOr (place by
-- kind, never unplaced), FollowGrowth (Replace on growth while the element owns the tooltip, plus
-- one next-frame pass), HideFor (hide only for its owner) and ShowLines (own, fill, show, place).
-- The behavior is the one the addon wrappers the issue names agree on (ItemSearch RowTooltip,
-- LootHistory Compat, DpsRace Style, OutfitterReborn CoreSetup, KickCD IconGrid_Render, QuickComms
-- TooltipSetup): the fallback is BOTTOM on the element's TOP, 0, TIP_GAP, by a relative point.
--
-- Every case installs the kit's fake screen (tests/_kit/mock_screen.lua) and restores it.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue, assertNil, assertFalse =
  T.test, T.assertEqual, T.assertTrue, T.assertNil, T.assertFalse
local mocks = T.mocks

local Tip = mocks.LibStub("LibKa0s-Tooltip-1.0")
local installScreen = dofile("tests/_kit/mock_screen.lua")

local function test(name, fn)
  rawTest("tooltip follow: " .. name, function()
    local scr = installScreen(mocks, { width = 1920, height = 1080, scale = 1 })
    mocks.__fireTimers()
    local ok, err = pcall(fn, scr)
    mocks.__fireTimers()
    scr.restore()
    if not ok then error(err, 0) end
  end)
end

--- A window at (left, bottom) of `w` x `h`, with one row `rowTop` from its bottom.
local function window(scr, left, bottom, w, h, rowTop)
  local win = scr.frame{ left = left, bottom = bottom, width = w, height = h }
  local row = scr.frame{ left = left, bottom = bottom + rowTop - 20, width = w, height = 20, parent = win }
  return win, row
end

--- A recorder for the lines a tooltip is filled with: `tip.__lines`, each { op, ... }.
local function recordLines(tip)
  tip.__lines = {}
  rawset(tip, "SetText", function(self, text, r, g, b, a, wrap)
    self.__lines = { { op = "SetText", text = text, r = r, g = g, b = b, a = a, wrap = wrap } }
  end)
  rawset(tip, "AddLine", function(self, text, r, g, b, wrap)
    self.__lines[#self.__lines + 1] = { op = "AddLine", text = text, r = r, g = g, b = b, wrap = wrap }
  end)
  rawset(tip, "AddDoubleLine", function(self, l, rt, lr, lg, lb, rr, rg, rb)
    self.__lines[#self.__lines + 1] = { op = "AddDoubleLine", left = l, right = rt,
                                        lr = lr, lg = lg, lb = lb, rr = rr, rg = rg, rb = rb }
  end)
  return tip
end

--- The attach-above fallback's point: BOTTOM on `el`'s TOP, 0, 2.
local function assertAttached(tip, el, what)
  local p = tip.__point
  assertTrue(p ~= nil, what .. ": placed")
  assertEqual(p.point, "BOTTOM", what); assertTrue(p.rel == el, what .. ": relative to the element")
  assertEqual(p.relPoint, "TOP", what); assertEqual(p.x, 0, what); assertEqual(p.y, 2, what .. ": TIP_GAP")
end

-- ── PlaceOr ─────────────────────────────────────────────────────────────────────────────────

test("PlaceOr: a body element goes beside its group, as PlaceBeside would", function(scr)
  local win, row = window(scr, 400, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 250, height = 90 }
  assertEqual(Tip.PlaceOr(tip, row, nil, win), "right")
  assertEqual((scr.rectOf(tip)), 702, "the group's right edge plus TIP_GAP")
  assertEqual(Tip.PlaceOr(tip, row, "body", win), "right", "\"body\" is the same rule")
end)

test("PlaceOr: neither side fits, so a body tooltip attaches above (the library's own fallback)", function(scr)
  local win, row = window(scr, 100, 300, 1700, 400, 300)
  local tip = scr.tooltip{ width = 250, height = 90 }
  assertEqual(Tip.PlaceOr(tip, row, nil, win), "above")
  local _, b = scr.rectOf(tip)
  assertEqual(b, 602)
end)

test("PlaceOr: unreadable geometry falls back to BOTTOM on the element's TOP, never unplaced", function(scr)
  local win = scr.frame{ left = 400, bottom = 300, width = 300, height = 400 }
  local unplaced = scr.frame{ parent = win }
  local tip = scr.tooltip()
  assertEqual(Tip.PlaceOr(tip, unplaced, nil, win), "attached")
  assertAttached(tip, unplaced, "body")
  assertEqual(Tip.PlaceOr(tip, unplaced, "chrome"), "attached")
  assertAttached(tip, unplaced, "chrome")
  assertEqual(Tip.PlaceOr(tip, unplaced, "launcher"), "attached")
  assertAttached(tip, unplaced, "launcher")
  assertNil(Tip.PlaceOr(nil, unplaced), "a non-table tooltip answers nil")
end)

test("PlaceOr: chrome attaches centered above, launcher points toward the center", function(scr)
  local bar = scr.frame{ left = 900, bottom = 500, width = 100, height = 20 }
  local tip = scr.tooltip{ width = 200, height = 80 }
  assertEqual(Tip.PlaceOr(tip, bar, "chrome"), "above")
  local l, b, r = scr.rectOf(tip)
  assertEqual(b, 522); assertEqual((l + r) / 2, 950)
  local btn = scr.frame{ left = 1850, bottom = 1000, width = 32, height = 32 }
  assertEqual(Tip.PlaceOr(tip, btn, "launcher"), "TOPRIGHT")
  assertTrue(tip.__point.rel == btn)
end)

test("PlaceOr: a function kind places; when it answers nil the fallback attaches above", function(scr)
  local bar = scr.frame{ left = 900, bottom = 500, width = 100, height = 20 }
  local tip = scr.tooltip()
  local calls = 0
  local place = function(t, el)
    calls = calls + 1
    assertTrue(t == tip and el == bar, "called as place(tip, el)")
    return "host"
  end
  assertEqual(Tip.PlaceOr(tip, bar, place), "host")
  assertEqual(calls, 1)
  assertEqual(Tip.PlaceOr(tip, bar, function() return nil end), "attached")
  assertAttached(tip, bar, "a host placer that placed nothing")
end)

test("PlaceOr: remembered as one call, so Replace re-runs the whole chain", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  assertEqual(Tip.PlaceOr(tip, row, nil, win), "right")
  tip:__size(400, 90)
  assertEqual(Tip.Replace(tip), "left", "re-placed by the body rule")
  -- an element that cannot be read yet: the fallback first, the rule once it reads
  local late = scr.frame{ parent = win }
  assertEqual(Tip.PlaceOr(tip, late, nil, win), "attached")
  late:__place(1300, 580, 300, 20)
  tip:__size(200, 90)
  assertEqual(Tip.Replace(tip), "right", "Replace ran PlaceOr again, not the fallback's placer")
end)

-- ── FollowGrowth ────────────────────────────────────────────────────────────────────────────

test("FollowGrowth: a size change re-places the tooltip while the element owns it", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row)
  tip:Show()
  assertEqual(Tip.PlaceOr(tip, row, nil, win), "right")
  assertTrue(Tip.FollowGrowth(tip, row))
  tip:__size(400, 90)
  tip:__fire("OnSizeChanged")
  local _, _, r = scr.rectOf(tip)
  assertEqual(r, 1298, "grown past the right edge: moved to the left side")
end)

test("FollowGrowth: another owner's tooltip is never moved, and stops the follow", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local other = scr.frame{ left = 10, bottom = 10, width = 50, height = 20 }
  local tip = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row); tip:Show()
  Tip.PlaceOr(tip, row, nil, win)
  Tip.FollowGrowth(tip, row)
  mocks.__fireTimers()
  Tip.Own(tip, other)
  tip.__log = {}
  tip:__size(400, 90)
  tip:__fire("OnSizeChanged")
  assertEqual(scr.ops(tip), "", "nothing written for another owner")
  assertNil(Tip.__follow[tip], "and the follow ended")
  Tip.Own(tip, row)
  tip:__fire("OnSizeChanged")
  assertEqual(scr.ops(tip), "SetOwner", "the element owning it again is not enough: it was unfollowed")
end)

test("FollowGrowth: OnHide ends it; a hidden tooltip is never re-placed", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row); tip:Show()
  Tip.PlaceOr(tip, row, nil, win)
  Tip.FollowGrowth(tip, row)
  mocks.__fireTimers()
  tip:Hide(); tip:__fire("OnHide")
  assertNil(Tip.__follow[tip], "OnHide unfollows")
  Tip.FollowGrowth(tip, row)
  mocks.__fireTimers()
  tip.__log = {}
  tip.__shown = false
  tip:__fire("OnSizeChanged")
  assertEqual(scr.ops(tip), "", "hidden: nothing written")
end)

test("FollowGrowth: one next-frame pass re-places the tooltip that grew before any size event", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row); tip:Show()
  Tip.PlaceOr(tip, row, nil, win)
  Tip.FollowGrowth(tip, row)
  tip:__size(400, 90)
  assertEqual(mocks.__fireTimers(), 1, "one timer callback")
  local _, _, r = scr.rectOf(tip)
  assertEqual(r, 1298, "re-placed on the next frame")
end)

test("FollowGrowth: hooked once per tooltip; a repeat hover arms no second timer", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  local hooks = 0
  local hookScript = tip.HookScript
  rawset(tip, "HookScript", function(self, ...) hooks = hooks + 1; return hookScript(self, ...) end)
  local tip2 = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row); tip:Show(); Tip.Own(tip2, row); tip2:Show()
  Tip.PlaceOr(tip, row, nil, win); Tip.PlaceOr(tip2, row, nil, win)
  for _ = 1, 5 do Tip.FollowGrowth(tip, row) end
  Tip.FollowGrowth(tip2, row)
  assertEqual(hooks, 2, "OnSizeChanged and OnHide, once")
  assertEqual(#mocks.__timers, 1, "one shared callback for every tooltip owed the pass")
  assertEqual(mocks.__fireTimers(), 1)
  Tip.FollowGrowth(tip, row)
  assertEqual(#mocks.__timers, 1, "re-armed after it ran")
end)

test("FollowGrowth: a re-placement that resizes the tooltip does not re-enter", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip{ width = 200, height = 90 }
  Tip.Own(tip, row); tip:Show()
  Tip.PlaceOr(tip, row, nil, win)
  Tip.FollowGrowth(tip, row)
  mocks.__fireTimers()
  local setPoint, placed = tip.SetPoint, 0
  rawset(tip, "SetPoint", function(self, ...)
    placed = placed + 1
    setPoint(self, ...)
    self:__fire("OnSizeChanged")
  end)
  tip:__fire("OnSizeChanged")
  assertEqual(placed, 1, "one placement, the nested size event ignored")
end)

test("FollowGrowth: nil stops it; a non-table, forbidden or unhookable tooltip answers false", function(scr)
  local _, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = scr.tooltip()
  assertTrue(Tip.FollowGrowth(tip, row))
  assertFalse(Tip.FollowGrowth(tip, nil)); assertNil(Tip.__follow[tip])
  assertFalse(Tip.FollowGrowth(nil, row))
  local locked = scr.tooltip()
  rawset(locked, "IsForbidden", function() return true end)
  assertFalse(Tip.FollowGrowth(locked, row), "a forbidden tooltip is never hooked")
  assertFalse(Tip.FollowGrowth({}, row), "no HookScript")
end)

-- ── HideFor ─────────────────────────────────────────────────────────────────────────────────

test("HideFor: hides only while the owner still owns the tooltip", function(scr)
  local a = scr.frame{ left = 10, bottom = 10, width = 50, height = 20 }
  local b = scr.frame{ left = 100, bottom = 10, width = 50, height = 20 }
  local tip = scr.tooltip()
  Tip.Own(tip, a); tip:Show()
  assertFalse(Tip.HideFor(tip, b), "another element's")
  assertTrue(tip:IsShown())
  assertFalse(Tip.HideFor(tip, nil), "no owner")
  assertTrue(Tip.HideFor(tip, a))
  assertFalse(tip:IsShown())
  local locked = scr.tooltip()
  Tip.Own(locked, a); locked:Show()
  rawset(locked, "IsForbidden", function() return true end)
  assertFalse(Tip.HideFor(locked, a), "a forbidden tooltip is left alone")
end)

test("HideFor: with no GetOwner, IsOwned decides (a plain true only)", function(scr)
  local a = scr.frame{ left = 10, bottom = 10, width = 50, height = 20 }
  local tip = { shown = true }
  function tip.Hide(self) self.shown = false end
  function tip.IsOwned(_, f) return f == a end
  assertTrue(Tip.HideFor(tip, a)); assertFalse(tip.shown)
  local truthy = { shown = true }
  function truthy.Hide(self) self.shown = false end
  function truthy.IsOwned(self) return self end
  assertFalse(Tip.HideFor(truthy, a), "a non-boolean answer is not ownership")
end)

test("HideFor: the tooltip defaults to GameTooltip", function(scr)
  local a = scr.frame{ left = 10, bottom = 10, width = 50, height = 20 }
  local gt = mocks.GameTooltip
  local saved = { rawget(gt, "GetOwner"), gt.__shown }
  rawset(gt, "GetOwner", function() return a end)
  gt.__shown = true
  local ok, err = pcall(function()
    assertTrue(Tip.HideFor(nil, a))
    assertFalse(gt:IsShown())
  end)
  rawset(gt, "GetOwner", saved[1]); gt.__shown = saved[2]
  if not ok then error(err, 0) end
end)

-- ── ShowLines ───────────────────────────────────────────────────────────────────────────────

test("ShowLines: owns at ANCHOR_NONE, fills, shows, then places", function(scr)
  local win, row = window(scr, 400, 300, 300, 400, 300)
  local tip = recordLines(scr.tooltip{ width = 250, height = 90 })
  tip.__shown = false
  local side = Tip.ShowLines(row, "Title", {
    "a wrapped body line",
    { "Label", "Value" },
    { "lone left", wrap = false },
    { "Tinted", "9", color = { 1, 0, 0 }, rightColor = { 0, 1, 0 } },
  }, nil, { tip = tip, group = win })
  assertEqual(side, "right")
  assertTrue(tip.__owner == row); assertEqual(tip.__anchor, "ANCHOR_NONE")
  assertTrue(tip:IsShown(), "shown before it is placed")
  local L = tip.__lines
  assertEqual(#L, 5)
  assertEqual(L[1].op, "SetText"); assertEqual(L[1].text, "Title"); assertTrue(L[1].wrap == true)
  assertEqual(L[2].op, "AddLine"); assertEqual(L[2].text, "a wrapped body line"); assertTrue(L[2].wrap == true)
  assertEqual(L[3].op, "AddDoubleLine"); assertEqual(L[3].left, "Label"); assertEqual(L[3].right, "Value")
  assertEqual(L[4].op, "AddLine"); assertTrue(L[4].wrap == false, "wrap = false honored")
  assertEqual(L[5].lr, 1); assertEqual(L[5].lg, 0); assertEqual(L[5].rg, 1, "a pair's own colors")
  assertNil(L[2].r, "no skin owner: the tooltip's own color")
  local log = scr.ops(tip)
  assertTrue(log:find("^SetOwner") ~= nil and log:find("SetPoint$") ~= nil, log)
end)

test("ShowLines: a skin owner's gtip tokens color the title and lines", function(scr)
  local _, row = window(scr, 400, 300, 300, 400, 300)
  local core = mocks.LibStub("LibKa0s-Core-1.0")
  local saved = rawget(core, "__SkinFacade")
  local TOK = { ["gtip.title"] = { 0.9, 0.8, 0.1 }, ["gtip.body"] = { 0.7, 0.7, 0.7 },
                ["gtip.value"] = { 0.2, 0.9, 0.2 }, ["sem.loss"] = { 1, 0.1, 0.1 } }
  rawset(core, "__SkinFacade", function(owner)
    if owner ~= "Host" then return nil end
    return { Token = function(t) return TOK[t] end }
  end)
  local ok, err = pcall(function()
    local tip = recordLines(scr.tooltip())
    Tip.ShowLines(row, "T", { "body", { "L", "R" }, { "Loss", token = "sem.loss" } }, "chrome",
      { tip = tip, skin = "Host" })
    local L = tip.__lines
    assertEqual(L[1].r, 0.9, "gtip.title"); assertEqual(L[2].r, 0.7, "gtip.body")
    assertEqual(L[3].lr, 0.7); assertEqual(L[3].rr, 0.2, "the right column gtip.value")
    assertEqual(L[4].r, 1, "a named token")
  end)
  rawset(core, "__SkinFacade", saved)
  if not ok then error(err, 0) end
end)

test("ShowLines: nothing to show shows nothing; follow = true follows growth", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local tip = recordLines(scr.tooltip{ width = 200, height = 90 })
  assertNil(Tip.ShowLines(row, nil, {}, nil, { tip = tip }))
  assertNil(Tip.ShowLines(row, "", nil, nil, { tip = tip }))
  assertEqual(scr.ops(tip), "", "never owned")
  assertEqual(Tip.ShowLines(row, "Item", nil, nil, { tip = tip, group = win, follow = true }), "right")
  assertTrue(Tip.__follow[tip] == row, "following")
  tip:__size(400, 90)
  tip:__fire("OnSizeChanged")
  local _, _, r = scr.rectOf(tip)
  assertEqual(r, 1298)
  local locked = recordLines(scr.tooltip())
  rawset(locked, "IsForbidden", function() return true end)
  assertNil(Tip.ShowLines(row, "x", nil, nil, { tip = locked }), "a forbidden tooltip is never filled")
end)
test("ShowLines: follow with opts.owner follows the owner, and Replace still places for el", function(scr)
  local win, row = window(scr, 1300, 300, 300, 400, 300)
  local host = scr.frame{ left = 0, bottom = 0, width = 1920, height = 1080 }
  local tip = recordLines(scr.tooltip{ width = 200, height = 90 })
  assertEqual(Tip.ShowLines(row, "Item", nil, nil,
    { tip = tip, owner = host, group = win, follow = true }), "right")
  assertTrue(tip.__owner == host, "owned by opts.owner")
  assertTrue(Tip.__follow[tip] == host, "following the owner, not the element")
  assertEqual(mocks.__fireTimers(), 1, "the next-frame pass")
  assertTrue(Tip.__follow[tip] == host, "the next-frame pass kept the follow")
  tip:__size(400, 90)
  tip:__fire("OnSizeChanged")
  local _, _, r = scr.rectOf(tip)
  assertEqual(r, 1298, "re-placed for the row on growth")
  assertTrue(Tip.HideFor(tip, host), "HideFor by the same owner")
end)
