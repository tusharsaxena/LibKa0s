-- tests/test_feed_close.lua -- LibKa0s-Feed-1.0 (LibKa0s#118): the host's `d.onClose(row, reason,
-- payload, key)`, fired exactly once when a shown row is freed, with the reason naming the path
-- that freed it: "fade" (its life ran out), "drop" (the shown cap or a content skip took it),
-- "dismiss" (Dismiss or the right-click) or "clear" (Clear or ClearPreview).
--
-- The bench is tests/fixture_feed.lua.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local F = dofile("tests/fixture_feed.lua")
local push, settle = F.push, F.settle

--- A feed whose onClose (and onLeave) calls land in `log` as "close:<key>:<reason>".
local function closing(d, opts)
  local log = {}
  d = d or {}
  d.onClose = function(row, reason, payload, key)
    log[#log + 1] = "close:" .. tostring(key) .. ":" .. tostring(reason)
    log.rows = log.rows or {}
    log.rows[#log.rows + 1] = { row = row, payload = payload, shown = row and row:IsShown() }
  end
  d.onLeave = function(_, _, key) log[#log + 1] = "leave:" .. tostring(key) end
  local feed, m, calls, Feed = F.feed(d, opts)
  return feed, log, Feed, m, calls
end

local function life(Feed) return Feed.ENTER_TIME + Feed.HOLD + Feed.FADE_TIME + 0.2 end

test("feed close: a row whose life runs out closes once with \"fade\", its frame and payload in hand", function()
  local feed, log, Feed = closing()
  push(feed, "a")
  local frame = F.row(feed, "a")
  settle(feed, Feed.ENTER_TIME + Feed.HOLD)
  assertEqual(#log, 0, "nothing closes while the row is still there")
  settle(feed, Feed.FADE_TIME + 0.2)
  assertEqual(table.concat(log, ","), "close:a:fade")
  assertTrue(log.rows[1].row == frame, "the row's frame, the one onEnter is given")
  assertEqual(log.rows[1].payload.title, "a", "the payload rides along")
  assertTrue(log.rows[1].shown, "fired before the row is released")
  settle(feed, life(Feed))
  assertEqual(#log, 1, "exactly once")
end)

test("feed close: the shown cap's drop closes with \"drop\" when its fade ends, not when it starts", function()
  local feed, log, Feed = closing({ layout = { shown = 1 } })
  push(feed, "a")
  push(feed, "b")
  assertEqual(#log, 0, "the dropped row is still fading out")
  settle(feed, Feed.DROP_FADE + 0.05)
  assertEqual(table.concat(log, ","), "close:a:drop")
  settle(feed, life(Feed))
  assertEqual(table.concat(log, ","), "close:a:drop,close:b:fade", "each row once")
end)

test("feed close: a row whose content now skips it drops and closes with \"drop\"", function()
  local feed, log, Feed = closing({ content = function(spec, payload)
    if payload.skip then return false end
    spec.title = payload.title
  end })
  push(feed, "a")
  push(feed, "b")
  feed:Update("a", { title = "a", skip = true })
  feed:Repaint("b")
  push(feed, "c")
  feed:Update("c", { title = "c", skip = true })
  settle(feed, Feed.DROP_FADE + 0.05)
  assertEqual(table.concat(log, ","), "close:a:drop,close:c:drop")
end)

test("feed close: Dismiss and the right-click close with \"dismiss\"", function()
  local feed, log, Feed = closing({ motion = { rightDismiss = true, pin = false } })
  push(feed, "a")
  push(feed, "b")
  feed:Dismiss("a")
  F.row(feed, "b"):__fire("OnMouseUp", "RightButton")
  assertEqual(#log, 0, "both rows are still fading out")
  settle(feed, Feed.DROP_FADE + 0.05)
  table.sort(log)
  assertEqual(table.concat(log, ","), "close:a:dismiss,close:b:dismiss")
end)

test("feed close: Clear closes live and leaving rows with \"clear\"; ClearPreview too", function()
  local feed, log = closing({ layout = { shown = 2 } })
  push(feed, "a")
  push(feed, "b")
  push(feed, "c")   -- a is leaving
  feed:Clear()
  table.sort(log)
  assertEqual(table.concat(log, ","), "close:a:clear,close:b:clear,close:c:clear")
  local feed2, log2 = closing()
  feed2:Preview({ { "p1", { title = "p1" } }, { "p2", { title = "p2" } } })
  feed2:ClearPreview()
  table.sort(log2)
  assertEqual(table.concat(log2, ","), "close:p1:clear,close:p2:clear")
  feed2:Clear()
  assertEqual(#log2, 2, "a freed row never closes twice")
end)

test("feed close: a hovered row's onLeave comes first, then its onClose", function()
  local feed, log, Feed = closing({ motion = { pin = false } })
  push(feed, "a")
  F.row(feed, "a"):__fire("OnEnter")
  feed:Dismiss("a")
  settle(feed, Feed.DROP_FADE + 0.05)
  assertEqual(table.concat(log, ","), "leave:a,close:a:dismiss")
end)

test("feed close: a payload never shown closes nothing (content skip, waiting list, held drain)", function()
  local feed, log, Feed = closing({ maxQueue = 1, content = function(spec, payload)
    if payload.skip then return false end
    spec.title = payload.title
  end })
  feed:Push("s", { title = "s", skip = true })
  feed:Hold()
  push(feed, "w1")
  push(feed, "w2")   -- w1 dropped off the waiting list
  feed:Dismiss("w2")
  push(feed, "w3")
  feed:Clear()
  assertEqual(#log, 0, "no row was ever shown")
  feed:Release()
  push(feed, "a")
  settle(feed, life(Feed))
  assertEqual(table.concat(log, ","), "close:a:fade")
end)

test("feed close: a raising onClose reaches geterrorhandler and the feed runs on", function()
  local feed, m, _, Feed = F.feed({ onClose = function() error("close boom") end })
  push(feed, "a")
  feed:Dismiss("a")
  settle(feed, Feed.DROP_FADE + 0.05)
  assertEqual(#m.__errors, 1)
  assertTrue(tostring(m.__errors[1]):find("close boom", 1, true) ~= nil)
  assertEqual(feed:Stats().dropping, 0, "the row was still released")
  assertEqual(push(feed, "b"), "new", "and the feed takes the next push")
end)

test("feed close: without onClose every path runs as before", function()
  local feed, m, _, Feed = F.feed({ onClose = "not a function" })
  push(feed, "a")
  push(feed, "b")
  feed:Dismiss("a")
  settle(feed, life(Feed))
  feed:Clear()
  assertEqual(#m.__errors, 0)
end)

-- F31 on top of LibKa0s#118 (FeedModel 5 beside Feed's onClose): an exit animation changes how a
-- row leaves, never how often or why it closes.
test("feed close: a slide exit closes once with its reason, when the exit ends (FeedModel 5)", function()
  local feed, log, Feed = closing({ motion = { enter = "none", hold = 1, exit = "left", exitTime = 0.5 } })
  push(feed, "a")
  settle(feed, 1.25)
  assertEqual(#log, 0, "mid-exit: the row is still sliding out")
  settle(feed, 0.4)
  assertEqual(table.concat(log, ","), "close:a:fade")
  push(feed, "b")
  F.step(feed, 0.05)
  assertTrue(feed:Dismiss("b"))
  F.step(feed, Feed.DROP_FADE / 2)
  assertEqual(table.concat(log, ","), "close:a:fade", "a dismissed row slides out before it closes")
  settle(feed, Feed.DROP_FADE)
  assertEqual(table.concat(log, ","), "close:a:fade,close:b:dismiss")
  settle(feed, 3)
  assertEqual(#log, 2, "each row once")
end)

test("feed close: exit none closes with \"fade\" at the hold's end, and a capped drop with \"drop\" at once", function()
  local feed, log = closing({ layout = { shown = 1 }, motion = { enter = "none", hold = 1, exit = "none" } })
  push(feed, "a")
  push(feed, "b")
  F.step(feed, 0.01)
  assertEqual(table.concat(log, ","), "close:a:drop", "no drop fade under exit none")
  settle(feed, 1.1)
  assertEqual(table.concat(log, ","), "close:a:drop,close:b:fade")
end)
