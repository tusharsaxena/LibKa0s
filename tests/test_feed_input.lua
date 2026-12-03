-- tests/test_feed_input.lua -- LibKa0s-Feed-1.0 (Loot History #38): the pointer, the drag, the strip.
--
-- The bench is tests/fixture_feed.lua. A row's scripts are driven by firing them on its frame
-- (`OnEnter`, `OnLeave`, `OnMouseUp` with a button); the unlock cases load the real drag handle
-- (`{ widgets = true }`) and drive its OnDragStart / OnDragStop.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_feed.lua")
local push, settle = F.push, F.settle

local function hover(feed, title) F.row(feed, title):__fire("OnEnter") end
local function leave(feed, title) F.row(feed, title):__fire("OnLeave") end
local function click(feed, title, button) F.row(feed, title):__fire("OnMouseUp", button) end

--- The drag handle: the container's child carrying the handle's own ApplyWidth method.
local function handleOf(feed)
  for _, f in ipairs({ feed:Frame():GetChildren() }) do
    if type(rawget(f, "ApplyWidth")) == "function" then return f end
  end
  return nil
end

local function stripsOf(feed)
  local out = {}
  for _, f in ipairs({ feed:Frame():GetChildren() }) do
    if rawget(f, "kind") == "test" or rawget(f, "kind") == "sim" then out[rawget(f, "kind")] = f end
  end
  return out
end

-- == hover and the freeze =====================================================================

test("feed input: with pin, hovering any row freezes the feed: time, Y, queued pushes, merge in place", function()
  local feed, _, _, Feed = F.feed({ motion = { pin = true } })
  push(feed, "a"); push(feed, "b")
  settle(feed, Feed.ENTER_TIME + Feed.SLIDE_TIME + 0.1)
  local fa = F.row(feed, "a")
  local ya = fa.__point[5]
  hover(feed, "b")
  assertTrue(feed:Stats().frozen, "frozen while a row is hovered")
  assertEqual(push(feed, "a"), "merged", "a repeat inside the window still merges")
  assertEqual(table.concat(feed:Visible(), ","), "b,a", "in place, without moving")
  settle(feed, Feed.HOLD + Feed.FADE_TIME + 1)
  assertEqual(table.concat(feed:Visible(), ","), "b,a", "no row ran out")
  assertEqual(fa:GetAlpha(), 1, "and none faded: every row's time stopped")
  assertEqual(fa.__point[5], ya, "the merged row holds its Y")
  assertEqual(push(feed, "c"), "queued", "a new push waits")
  leave(feed, "b")
  assertFalse(feed:Stats().frozen, "leaving ends the freeze")
  assertEqual(feed:Stats().waiting, 0, "and drains the waiting list")
  assertEqual(table.concat(feed:Visible(), ","), "c,b,a", "the waiting row presents at the anchor")
  assertTrue(F.clock(feed) ~= nil, "the clock runs again")
end)

test("feed input: the freeze is derived, so dismissing the hovered row ends it", function()
  local feed, _, _, Feed = F.feed({ motion = { pin = true } })
  push(feed, "a"); push(feed, "b")
  settle(feed, Feed.ENTER_TIME + 0.05)
  hover(feed, "a")
  assertTrue(feed:Stats().frozen)
  push(feed, "c")
  assertTrue(feed:Dismiss("a"))
  assertFalse(feed:Stats().frozen, "no live row is hovered any more")
  assertEqual(feed:Stats().waiting, 0, "the end of the freeze drained")
  assertEqual(table.concat(feed:Visible(), ","), "c,b")
end)

--- Content that skips a payload carrying `skip`.
local function skipping(spec, payload)
  if payload.skip then return false end
  spec.title = payload.title
end

--- After a hovered row left the stack by `how`, the freeze is gone and nothing waits.
local function assertThawed(feed, how)
  assertFalse(feed:Stats().frozen, how .. ": no live row is hovered, so the freeze ends")
  assertEqual(feed:Stats().waiting, 0, how .. ": and the waiting list drained")
  assertEqual(push(feed, "next"), "new", how .. ": the next push presents")
end

test("feed input: a hovered row dropped by Update, Repaint or a merge's content skip ends the freeze", function()
  local cases = {
    { "Update", function(feed) assertTrue(feed:Update("a", { title = "a", skip = true })) end },
    { "Repaint", function(feed, payload) payload.skip = true; assertTrue(feed:Repaint("a")) end },
    { "a merge", function(feed) assertFalse(feed:Push("a", { title = "a", skip = true })) end },
  }
  for _, case in ipairs(cases) do
    local how, act = case[1], case[2]
    local feed, _, _, Feed = F.feed({ motion = { pin = true }, content = skipping })
    local payload = { title = "a" }
    feed:Push("a", payload); push(feed, "b")
    settle(feed, Feed.ENTER_TIME + 0.05)
    hover(feed, "a")
    assertTrue(feed:Stats().frozen, how)
    assertEqual(push(feed, "c"), "queued", how)
    act(feed, payload)
    assertThawed(feed, how)
    assertEqual(table.concat(feed:Visible(), ","), "next,c,b", how .. ": the stack closed up without it")
  end
end)

test("feed input: ClearPreview, or a Preview over a hovered preview row, ends the freeze it held", function()
  local feed, _, _, Feed = F.feed({ motion = { pin = true } })
  feed:Preview({ { "p1", { title = "p1" } }, { "p2", { title = "p2" } } })
  settle(feed, Feed.ENTER_TIME + 0.05)
  hover(feed, "p1")
  assertTrue(feed:Stats().frozen)
  feed:ClearPreview()
  assertEqual(feed:Stats().live, 0)
  assertThawed(feed, "ClearPreview")
  feed:Clear()
  feed:Preview({ { "p1", { title = "p1" } } })
  hover(feed, "p1")
  assertTrue(feed:Stats().frozen)
  assertEqual(feed:Preview({ { "q1", { title = "q1" } } }), 1)
  assertThawed(feed, "a new Preview")
end)

test("feed input: the shown cap dropping a hovered row ends the freeze, and so does Refresh turning pin off", function()
  local feed, _, _, Feed = F.feed({ motion = { pin = true }, layout = { shown = 1 } })
  push(feed, "a")
  settle(feed, Feed.ENTER_TIME + 0.05)
  hover(feed, "a")
  assertTrue(feed:Stats().frozen)
  feed:Preview({ { "p1", { title = "p1" } } })
  assertEqual(table.concat(feed:Visible(), ","), "p1", "a capped out")
  assertFalse(feed:Stats().frozen, "the cap dropped the hovered row")
  local motion = { pin = true }
  local feed2 = F.feed({ motion = function() return motion end })
  push(feed2, "a")
  hover(feed2, "a")
  assertEqual(push(feed2, "b"), "queued")
  motion = { pin = false }
  feed2:Refresh()
  assertFalse(feed2:Stats().frozen, "pin off: the freeze is derived again on Refresh")
  assertEqual(feed2:Stats().waiting, 0, "and the waiting list drained")
end)

test("feed input: onEnter and onLeave reach the host once each, a dropped hovered row included", function()
  local log = {}
  local feed, _, _, Feed = F.feed({ motion = { pin = false },
    onEnter = function(row, payload, key) log[#log + 1] = "enter:" .. key .. ":" .. payload.title .. ":" .. type(row) end,
    onLeave = function(_, _, key) log[#log + 1] = "leave:" .. key end })
  push(feed, "a")
  hover(feed, "a")
  hover(feed, "a")   -- a second enter without a leave is not a second hover
  leave(feed, "a")
  leave(feed, "a")
  assertEqual(table.concat(log, ","), "enter:a:a:table,leave:a")
  hover(feed, "a")
  feed:Dismiss("a")
  assertEqual(log[#log], "leave:a", "a hovered row that drops tells the host it left")
  settle(feed, Feed.DROP_FADE + 0.1)
  assertEqual(#log, 4)
end)

test("feed input: without pin only the hovered row pauses; the rest run on", function()
  local feed, _, _, Feed = F.feed({ motion = { pin = false } })
  push(feed, "a"); push(feed, "b")
  settle(feed, Feed.ENTER_TIME + 0.05)
  hover(feed, "a")
  assertFalse(feed:Stats().frozen, "pin off: the feed never freezes")
  assertEqual(push(feed, "c"), "new", "pushes still present")
  settle(feed, Feed.HOLD + Feed.FADE_TIME + Feed.DROP_FADE + 0.5)
  assertEqual(table.concat(feed:Visible(), ","), "a", "only the hovered row is still there")
  assertEqual(F.row(feed, "a"):GetAlpha(), 1)
  leave(feed, "a")
  assertTrue(F.clock(feed) ~= nil, "leaving wakes the clock for the paused row")
  settle(feed, Feed.HOLD + Feed.FADE_TIME + Feed.DROP_FADE + 0.5)
  assertEqual(feed:Stats().live, 0, "and it runs out after")
end)

-- == clicks ===================================================================================

test("feed input: a right-click dismisses with rightDismiss on and reaches onClick with it off", function()
  local clicks = {}
  local onClick = function(payload, button, key) clicks[#clicks + 1] = { payload, button, key } end
  local feed = F.feed({ onClick = onClick })
  push(feed, "a")
  click(feed, "a", "RightButton")
  assertEqual(#clicks, 0, "the dismiss is the library's")
  assertEqual(feed:Stats().live, 0)
  assertEqual(feed:Stats().dropping, 1, "the row drops")
  local feed2 = F.feed({ onClick = onClick, motion = { rightDismiss = false } })
  push(feed2, "b")
  click(feed2, "b", "RightButton")
  assertEqual(#clicks, 1)
  assertEqual(clicks[1][2], "RightButton")
  assertEqual(feed2:Stats().live, 1, "nothing dropped")
end)

test("feed input: onClick receives (payload, button, key) for every other click while locked", function()
  local clicks = {}
  local feed = F.feed({ onClick = function(payload, button, key) clicks[#clicks + 1] = { payload, button, key } end })
  push(feed, "a", "Alpha")
  click(feed, "Alpha", "LeftButton")
  click(feed, "Alpha", "MiddleButton")
  assertEqual(#clicks, 2)
  assertEqual(clicks[1][1].title, "Alpha", "the host's payload, untouched")
  assertEqual(clicks[1][2], "LeftButton")
  assertEqual(clicks[1][3], "a")
  assertEqual(clicks[2][2], "MiddleButton")
  local raising = F.feed({ onClick = function() error("host boom") end })
  local m = F.mocks(raising)
  push(raising, "x")
  click(raising, "x", "LeftButton")
  assertEqual(#m.__errors, 1, "a raising onClick reaches geterrorhandler and the feed runs on")
end)

test("feed input: a left click while unlocked is a drag's and never reaches onClick", function()
  local clicks = 0
  local feed = F.feed({ onClick = function() clicks = clicks + 1 end, strings = { HANDLE = "Move" } }, { widgets = true })
  push(feed, "a")
  assertFalse(feed:SetLocked(false))
  click(feed, "a", "LeftButton")
  assertEqual(clicks, 0, "unlocked: the left button is the drag's")
  click(feed, "a", "MiddleButton")
  assertEqual(clicks, 1, "another button still reaches the host")
  feed:SetLocked(true)
  click(feed, "a", "LeftButton")
  assertEqual(clicks, 2, "locked again: the left click is the host's")
end)

-- == click-through ============================================================================

test("feed input: SetClickThrough turns the mouse off on live and later rows, ends hover and freeze, drains", function()
  local left = 0
  local feed, _, _, Feed = F.feed({ motion = { pin = true }, onLeave = function() left = left + 1 end })
  push(feed, "a"); push(feed, "b")
  settle(feed, Feed.ENTER_TIME + 0.05)
  assertTrue(F.row(feed, "a"):IsMouseEnabled(), "rows take the mouse by default")
  hover(feed, "a")
  assertEqual(push(feed, "c"), "queued")
  feed:SetClickThrough(true)
  assertTrue(feed:Stats().clickThrough)
  assertFalse(feed:Stats().frozen, "the freeze ends: the client sends no OnLeave now")
  assertEqual(left, 1, "the host hears the hover end")
  assertEqual(feed:Stats().waiting, 0, "the waiting list drained")
  for _, title in ipairs({ "a", "b", "c" }) do
    assertFalse(F.row(feed, title):IsMouseEnabled(), title .. ": mouse off")
  end
  push(feed, "d")
  assertFalse(F.row(feed, "d"):IsMouseEnabled(), "a row acquired while on takes no mouse")
  feed:SetClickThrough(false)
  assertFalse(feed:Stats().clickThrough)
  assertTrue(F.row(feed, "d"):IsMouseEnabled(), "off again: the mouse comes back")
  local early = F.feed()
  early:SetClickThrough(true)
  push(early, "x")
  assertFalse(F.row(early, "x"):IsMouseEnabled(), "set before the build, it holds for the first row")
end)

-- == the drag handle ==========================================================================

test("feed input: SetLocked(false) docks a DragHandle with the host's label on the side the stack grows away from", function()
  local feed = F.feed({ strings = { HANDLE = "Move toasts", HANDLE_TIP = "Drag to move." }, layout = { grow = "UP" } },
    { widgets = true })
  assertFalse(feed:SetLocked(false), "unlocked")
  assertFalse(feed:IsLocked())
  assertFalse(feed:Stats().locked)
  assertTrue(feed:Stats().built, "an unlock builds the feed")
  local c = feed:Frame()
  assertTrue(c.__movable, "the container is movable")
  local h = handleOf(feed)
  assertTrue(h ~= nil, "a drag handle is a child of the container")
  assertTrue(h:IsShown())
  assertEqual(h.label:GetText(), "Move toasts", "the host's label")
  local p = h.__point
  -- FeedInput minor 2 (Loot History feedback F11): the handle sits where the stack does not grow.
  assertEqual(p[1], "TOP"); assertTrue(p[2] == c); assertEqual(p[3], "BOTTOM", "under the stack growing up")
  assertEqual(p[4], 0); assertEqual(p[5], -2, "CHROME_GAP clear of it")
  assertTrue(feed:SetLocked(true))
  assertFalse(h:IsShown(), "locked: the handle hides")
  assertFalse(c.__movable)
  local down = F.feed({ strings = { HANDLE = "Move" }, layout = { grow = "DOWN" } }, { widgets = true })
  down:SetLocked(false)
  local hp = handleOf(down).__point
  assertEqual(hp[1], "BOTTOM"); assertTrue(hp[2] == down:Frame()); assertEqual(hp[3], "TOP", "over the stack growing down")
  assertEqual(hp[4], 0); assertEqual(hp[5], 2, "CHROME_GAP clear of it")
end)

test("feed input: the drag handle is as wide as the toasts, and follows a width a Refresh changes", function()
  local layout = { width = 400 }
  local feed, _, _, Feed = F.feed({ strings = { HANDLE = "Move" }, layout = function() return layout end },
    { widgets = true })
  feed:SetLocked(false)
  local h = handleOf(feed)
  assertEqual(h.__w, 400, "the layout's width, through the handle's own ApplyWidth")
  assertEqual(rawget(h, "__fitFloor"), 400, "floored there, so a skin repaint re-fits to it")
  layout = { width = 250 }
  feed:Refresh()
  assertEqual(h.__w, 250, "a Refresh with a new width re-fits the handle")
  local plain = F.feed({ strings = { HANDLE = "Move" } }, { widgets = true })
  plain:SetLocked(false)
  assertEqual(handleOf(plain).__w, Feed.WIDTH, "the default toast width")
end)

test("feed input: onAnchorClick(button) answers the handle's right-click and its settings mark", function()
  local clicks = {}
  local feed, m = F.feed({ strings = { HANDLE = "Move" }, owner = "LootHistory",
    onAnchorClick = function(button) clicks[#clicks + 1] = button end }, { widgets = true })
  local opened = 0
  m.LibStub("LibKa0s-Core-1.0").OpenSettings = function() opened = opened + 1 end
  feed:SetLocked(false)
  local h = handleOf(feed)
  h:__fire("OnClick", "RightButton")
  assertEqual(table.concat(clicks, ","), "RightButton", "the strip's right-click")
  assertTrue(h.settings ~= nil, "the strip carries the settings mark")
  h.settings:__fire("OnClick", "LeftButton")
  h.settings:__fire("OnClick", "RightButton")
  assertEqual(table.concat(clicks, ","), "RightButton,LeftButton,RightButton", "and the settings mark's clicks")
  assertEqual(opened, 0, "the owner's registered opener is not called over the host's callback")
  local raising, rm = F.feed({ strings = { HANDLE = "Move" }, onAnchorClick = function() error("host boom") end },
    { widgets = true })
  raising:SetLocked(false)
  handleOf(raising):__fire("OnClick", "RightButton")
  assertEqual(#rm.__errors, 1, "a raising onAnchorClick reaches geterrorhandler")
  assertFalse(raising:IsLocked(), "and the feed runs on")
end)

test("feed input: without onAnchorClick the handle's clicks are the drag handle's own", function()
  local feed, m = F.feed({ strings = { HANDLE = "Move" }, owner = "LootHistory" }, { widgets = true })
  local opened = {}
  m.LibStub("LibKa0s-Core-1.0").OpenSettings = function(owner) opened[#opened + 1] = owner end
  feed:SetLocked(false)
  local h = handleOf(feed)
  h:__fire("OnClick", "RightButton")
  h.settings:__fire("OnClick", "LeftButton")
  assertEqual(table.concat(opened, ","), "LootHistory,LootHistory", "the owner's registered opener, as before")
end)

test("feed input: an unlock is refused in combat and answers true without Widgets", function()
  local feed, m = F.feed({ strings = { HANDLE = "Move" } }, { widgets = true })
  m.InCombatLockdown = function() return true end
  assertTrue(feed:SetLocked(false), "refused in combat")
  assertTrue(feed:IsLocked())
  m.InCombatLockdown = function() return false end
  assertFalse(feed:SetLocked(false))
  m.InCombatLockdown = function() return true end
  assertTrue(feed:SetLocked(true), "a lock is never refused")
  local bare = F.feed()
  assertTrue(bare:SetLocked(false), "no Widgets: stays locked")
  assertTrue(bare:IsLocked())
  assertTrue(bare:Stats().locked)
end)

--- Answer `rect` (container units) from the container and `scale` as its effective scale, over a
--- 1920 x 1080 UIParent at effective scale 1.
local function geometry(m, c, rect, scale)
  rawset(c, "GetLeft", function() return rect[1] end)
  rawset(c, "GetBottom", function() return rect[2] end)
  rawset(c, "GetRight", function() return rect[3] end)
  rawset(c, "GetTop", function() return rect[4] end)
  rawset(c, "GetEffectiveScale", function() return scale end)
  rawset(m.UIParent, "GetEffectiveScale", function() return 1 end)
  m.UIParent:__setGeom(1920, 1080)
end

test("feed input: a drag stop calls onMoved(x, y, slot) with the nudge for the nearest slot and re-anchors", function()
  local moves = {}
  local feed, m, _, Feed = F.feed({ strings = { HANDLE = "Move" },
    layout = { slot = "BOTTOMRIGHT", grow = "UP", scale = 2 },
    onMoved = function(x, y, slot) moves[#moves + 1] = { x, y, slot } end }, { widgets = true })
  push(feed, "a")
  feed:SetLocked(false)
  local c, h = feed:Frame(), handleOf(feed)
  -- In UIParent units the stack sits 1500..1820 across and 100..300 up: the rect, over the scale.
  geometry(m, c, { 750, 50, 910, 150 }, 2)
  h:__fire("OnDragStart")
  assertTrue(c.__moving, "the handle moves the container")
  h:__fire("OnDragStop")
  assertFalse(c.__moving)
  assertEqual(#moves, 1)
  local I = Feed.SLOT_INSET
  local x, y = 1820 - 1920 + I, 100 - 0 - I
  assertEqual(moves[1][1], x); assertEqual(moves[1][2], y)
  assertEqual(moves[1][3], "BOTTOMRIGHT", "a drop near the slot keeps it")
  local p = c.__point
  assertEqual(p[1], "BOTTOMRIGHT"); assertTrue(p[2] == m.UIParent); assertEqual(p[3], "BOTTOMRIGHT")
  assertEqual(p[4], (x - I) / 2, "re-anchored from the slot, the nudge over the scale")
  assertEqual(p[5], (y + I) / 2)
  -- The round trip: the slot offset of the nudge is the rect's own corner.
  local _, ox, oy = Feed.__model.SlotOffset("BOTTOMRIGHT", x, y)
  assertEqual(ox, 1820 - 1920); assertEqual(oy, 100)
  -- Locking while a drag is under way ends it and still saves it.
  h:__fire("OnDragStart")
  feed:SetLocked(true)
  assertFalse(c.__moving, "the lock stopped the move")
  assertEqual(#moves, 2, "and saved it")
  h:__fire("OnDragStart")
  assertFalse(c.__moving, "locked: the handle no longer drags")
end)

test("feed input: a drop far from the slot redraws where it was dropped, from the nearest slot (the snap-back)", function()
  local moves = {}
  local layout = { slot = "BOTTOMRIGHT", grow = "UP" }
  local feed, m = F.feed({ strings = { HANDLE = "Move" }, layout = function() return layout end,
    onMoved = function(x, y, slot)
      moves[#moves + 1] = { x, y, slot }
      layout = { slot = slot, x = x, y = y, grow = "UP" }   -- the host saves all three
    end }, { widgets = true })
  push(feed, "a")
  feed:SetLocked(false)
  local c, h = feed:Frame(), handleOf(feed)
  -- Dropped at the screen's left: 600+ units from BOTTOMRIGHT, which clamped the nudge to
  -- (-600, 280) and redrew the right edge at 1300.
  geometry(m, c, { 100, 300, 420, 348 }, 1)
  h:__fire("OnDragStart"); h:__fire("OnDragStop")
  assertEqual(#moves, 1)
  assertEqual(moves[1][3], "LEFT", "LEFT's anchor is nearer than BOTTOMLEFT's")
  assertEqual(moves[1][1], 80); assertEqual(moves[1][2], -240)
  local function assertRedrawn(tag)
    local p = c.__point
    assertEqual(p[1], "BOTTOMLEFT", tag); assertTrue(p[2] == m.UIParent, tag); assertEqual(p[3], "LEFT", tag)
    -- UIParent's LEFT is (0, 540): the redrawn rect is the dropped one.
    local left, bottom = 0 + p[4], 540 + p[5]
    assertEqual(left, 100, tag .. " left"); assertEqual(bottom, 300, tag .. " bottom")
    assertEqual(left + c.__w, 420, tag .. " right"); assertEqual(bottom + c.__h, 348, tag .. " top")
  end
  assertRedrawn("at the drop")
  feed:Refresh()
  assertRedrawn("after the host's saved layout is read back")
  -- A host that takes two arguments still works: the slot is a third, always passed.
  local two = {}
  local old = F.feed({ strings = { HANDLE = "Move" }, onMoved = function(x, y) two[#two + 1] = { x, y } end },
    { widgets = true })
  old:SetLocked(false)
  geometry(F.mocks(old), old:Frame(), { 1500, 100, 1820, 148 }, 1)
  handleOf(old):__fire("OnDragStart"); handleOf(old):__fire("OnDragStop")
  assertEqual(#two, 1); assertEqual(two[1][1], -80); assertEqual(two[1][2], 80)
end)

test("feed input: a drop 2600 units away on a wide UIParent saves where it was released (FeedModel 4, LK-120)", function()
  -- The owner's ruling Q7 and LibKa0s#120's residual risk: the nearest slot is never far on a 1920
  -- wide screen, but on a 4267 x 1200 UIParent (32:9 at a 0.64 UI scale) a feed at BOTTOMRIGHT dragged
  -- 2600 units left lands 646 units from BOTTOM, its nearest slot. Through FeedModel minor 3 the nudge
  -- clamped to -600, so the feed redrew 46 units off the drop, and the snapshot clamped a saved -646
  -- the same way on the next read. red under: FeedModel minor 3.
  local moves = {}
  local layout = { slot = "BOTTOMRIGHT", grow = "UP" }
  local feed, m = F.feed({ strings = { HANDLE = "Move" }, layout = function() return layout end,
    onMoved = function(x, y, slot)
      moves[#moves + 1] = { x, y, slot }
      layout = { slot = slot, x = x, y = y, grow = "UP" }   -- the host saves all three
    end }, { widgets = true })
  push(feed, "a")
  feed:SetLocked(false)
  local c, h = feed:Frame(), handleOf(feed)
  local W, H, I = 4267, 1200, 20
  -- BOTTOMRIGHT's own rect would have its right edge at W - I = 4247; this one is 2600 units left.
  local right = W - I - 2600
  geometry(m, c, { right - 320, I, right, I + 48 }, 1)
  m.UIParent:__setGeom(W, H)
  h:__fire("OnDragStart"); h:__fire("OnDragStop")
  assertEqual(#moves, 1)
  assertEqual(moves[1][3], "BOTTOM", "the nearest slot")
  assertEqual(moves[1][1], (right - 160) - W / 2, "the nudge past NUDGE_MAX, unclamped")
  assertTrue(math.abs(moves[1][1]) > 600, "the case is one the old clamp caught")
  assertEqual(moves[1][2], 0)
  local function assertRedrawn(tag)
    local p = c.__point
    assertEqual(p[1], "BOTTOM", tag); assertTrue(p[2] == m.UIParent, tag); assertEqual(p[3], "BOTTOM", tag)
    local center = W / 2 + p[4]
    assertEqual(center - c.__w / 2, right - 320, tag .. " left")
    assertEqual(center + c.__w / 2, right, tag .. " right")
    assertEqual(p[5], I, tag .. " bottom")
  end
  assertRedrawn("at the drop")
  feed:Refresh()
  assertRedrawn("after the host's saved layout is read back")
end)

-- == the strip ================================================================================

test("feed input: SetStrip docks the host's strip through Widgets' HUD docking, clear of the handle", function()
  local feed = F.feed({ strings = { HANDLE = "Move" } }, { widgets = true })
  feed:SetStrip("test", "Test mode")
  assertNil(feed:Frame(), "a strip set before the build waits for it")
  push(feed, "a")
  local s = stripsOf(feed)
  local tstrip = s.test
  assertTrue(tstrip ~= nil, "built with the feed")
  assertTrue(tstrip:IsShown())
  assertEqual(tstrip.text:GetText(), "Test mode", "the host's text")
  assertFalse(tstrip:IsMouseEnabled(), "the strip takes no mouse")
  assertTrue(type(rawget(tstrip, "Place")) == "function", "docked by the library, not by hand")
  local c = feed:Frame()
  assertEqual(tstrip.__point[1], "BOTTOMRIGHT"); assertTrue(tstrip.__point[2] == c); assertEqual(tstrip.__point[3], "TOPRIGHT")
  assertEqual(tstrip:GetFrameLevel(), c:GetFrameLevel() + 5, "in the display's chrome band")
  feed:SetLocked(false)
  assertTrue(tstrip:IsShown(), "it stays up while the drag handle shows")
  assertTrue(rawget(tstrip, "__dock").clear == handleOf(feed), "and stacks beyond the handle")
  feed:SetLocked(true)
  assertTrue(tstrip:IsShown())
  feed:SetStrip("sim", "Simulation")
  s = stripsOf(feed)
  assertTrue(s.sim ~= nil and s.sim:IsShown(), "the sim strip")
  assertFalse(tstrip:IsShown(), "one strip at a time")
  feed:SetStrip(nil)
  assertFalse(s.sim:IsShown(), "nil hides it")
  feed:SetStrip("test", "Again")
  assertEqual(tstrip.text:GetText(), "Again", "a kind's strip is reused with the new text")
  feed:Clear()
  assertFalse(tstrip:IsShown(), "Clear hides the strip")
  push(feed, "b")
  assertFalse(tstrip:IsShown(), "and forgets it")
  local bare = F.feed()
  bare:SetStrip("test", "x")
  push(bare, "a")
  assertEqual(next(stripsOf(bare)), nil, "no Widgets: no strip, and no error")
end)

test("feed input: the drag handle inherits the feed's strata and the strip copies it, HIGH or d.strata's", function()
  for _, case in ipairs({ { nil, "HIGH" }, { "DIALOG", "DIALOG" } }) do
    local feed = F.feed({ strata = case[1], strings = { HANDLE = "Move" } }, { widgets = true })
    feed:SetStrip("test", "Test mode")
    feed:SetLocked(false)
    assertEqual(feed:Frame():GetFrameStrata(), case[2], "the container")
    local h = handleOf(feed)
    assertTrue(h.__parent == feed:Frame(), "the handle is the container's child")
    assertNil(rawget(h, "__strata"), "and sets no strata of its own, so the client gives it the container's")
    assertEqual(stripsOf(feed).test:GetFrameStrata(), case[2], "the docked strip copies it too")
  end
end)

--- Answer `top` and `bottom` (UIParent units, effective scale 1) from frame `f`.
local function edges(f, top, bottom)
  rawset(f, "GetTop", function() return top end)
  rawset(f, "GetBottom", function() return bottom end)
  rawset(f, "GetEffectiveScale", function() return 1 end)
end

test("feed input: a strip never overlaps the drag handle, whichever way the stack grows", function()
  -- Growing down, the handle is over the stack: the strip on the top edge stacks beyond it.
  local down, m = F.feed({ layout = { grow = "DOWN" }, strings = { HANDLE = "Move" } }, { widgets = true })
  down:SetStrip("sim", "Simulation")
  push(down, "a")
  down:SetLocked(false)
  local c, h, strip = down:Frame(), handleOf(down), stripsOf(down).sim
  rawset(m.UIParent, "GetTop", function() return 1080 end)
  rawset(m.UIParent, "GetEffectiveScale", function() return 1 end)
  edges(c, 500, 452); edges(h, 520, 502)
  rawset(strip, "GetEffectiveScale", function() return 1 end)
  down:Refresh()
  assertEqual(strip.__point[1], "BOTTOMRIGHT"); assertEqual(strip.__point[3], "TOPRIGHT", "on the top edge")
  assertEqual(strip.__point[5], 2 + 20, "CHROME_GAP beyond the handle's reach over the top")
  assertTrue(500 + strip.__point[5] > 520, "the strip's bottom is above the handle's top")
  -- Growing up, the handle is under the stack: the top edge is clear, and a flip clears the handle.
  local up, m2 = F.feed({ layout = { grow = "UP" }, strings = { HANDLE = "Move" } }, { widgets = true })
  up:SetStrip("sim", "Simulation")
  push(up, "a")
  up:SetLocked(false)
  local c2, h2, strip2 = up:Frame(), handleOf(up), stripsOf(up).sim
  rawset(m2.UIParent, "GetTop", function() return 1080 end)
  rawset(m2.UIParent, "GetEffectiveScale", function() return 1 end)
  edges(c2, 500, 452); edges(h2, 450, 432)
  rawset(strip2, "GetEffectiveScale", function() return 1 end)
  rawset(strip2, "GetHeight", function() return 18 end)
  up:Refresh()
  assertEqual(strip2.__point[3], "TOPRIGHT", "on the top edge")
  assertEqual(strip2.__point[5], 2, "nothing to clear over the top")
  edges(c2, 1078, 1030); edges(h2, 1028, 1010)
  up:Refresh()
  assertTrue(strip2:IsFlipped(), "the top edge would leave the screen")
  assertEqual(strip2.__point[1], "TOPRIGHT"); assertEqual(strip2.__point[3], "BOTTOMRIGHT", "under the bottom edge")
  assertEqual(strip2.__point[5], -(2 + 20), "CHROME_GAP beyond the handle's reach under the bottom")
  assertTrue(1030 + strip2.__point[5] < 1010, "the strip's top is below the handle's bottom")
end)

test("feed input: a strip sits on the top edge growing down too, and flips under it near the screen's top", function()
  local feed, m = F.feed({ layout = { grow = "DOWN" } }, { widgets = true })
  feed:SetStrip("sim", "Simulation")
  push(feed, "a")
  local strip, c = stripsOf(feed).sim, feed:Frame()
  assertEqual(strip.__point[1], "BOTTOMRIGHT"); assertEqual(strip.__point[3], "TOPRIGHT",
    "on the top edge, whichever way the stack grows")
  rawset(m.UIParent, "GetTop", function() return 1080 end)
  rawset(m.UIParent, "GetEffectiveScale", function() return 1 end)
  rawset(c, "GetTop", function() return 1078 end)
  rawset(c, "GetEffectiveScale", function() return 1 end)
  rawset(strip, "GetHeight", function() return 18 end)
  feed:Refresh()   -- a re-anchor fires no script: the feed re-places the strip itself
  assertTrue(strip:IsFlipped(), "the top edge would leave the screen")
  assertEqual(strip.__point[1], "TOPRIGHT"); assertEqual(strip.__point[3], "BOTTOMRIGHT", "under the bottom edge")
end)
