-- tests/test_widgets_virtual_band.lua — LibKa0s-Widgets-1.0: the virtual band (WidgetsVirtualBand
-- minor 1, LibKa0s#162, IR-LK-162 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140/;
-- minor 2, FU-LK-VB of docs/2026-12-22-IR_FOLLOWUPS/: a pass is never re-entered).
--
-- The visible band of a host's own scroll frame, drawn first over entries of several kinds and
-- heights, promoted from Drop Watcher's WindowSpan. Pinned here: the arguments it refuses; a long
-- mixed list lays every entry out and paints only the band, each kind from its own pool, each frame
-- at its entry's top; no viewport height paints everything; a scroll inside the band paints nothing,
-- one past it paints the new band from the pools with no layout; a measured entry painted where it
-- sits to learn its height, kept across scrolls and painted afresh by Refresh and Remeasure, and a
-- height that changed in a band draw moving the entries under it; a spacer; the host's top, make,
-- place, indent and hostOf; the overscan as a function (Character Ledger's half a view); a raising
-- bind costing its own entry; release hooks, Release and the readers (Place, IndexAt, FrameFor,
-- ScrollTo, Pool, Stats); `watch = false`.
--
-- The cases run under tests/fixture_geom.lua's frames (real heights and points), with a scroll frame
-- that answers an offset a case moves and fires its hooked OnVerticalScroll, as the client's does.

local T = _G.LK_TEST
local assertEqual = T.assertEqual
local assertTrue  = T.assertTrue
local assertFalse = T.assertFalse
local mocks       = T.mocks
local W = T.widgets

local Geom = dofile("tests/fixture_geom.lua")
local test = Geom.test

local HEAD_H, ROW_H = 24, 18

--- A scroll frame `h` px tall (0: not laid out) with its scroll child, an offset a case moves through
--- SetVerticalScroll (firing OnVerticalScroll), and HookScript chaining as the client's.
local function newScroll(h)
  local scroll = mocks.CreateFrame("ScrollFrame", nil, mocks.UIParent)
  scroll:SetSize(300, h or 0)
  local child = mocks.CreateFrame("Frame", nil, scroll)
  child:SetSize(300, 1)
  local offset = 0
  rawset(scroll, "GetScrollChild", function() return child end)
  rawset(scroll, "GetVerticalScroll", function() return offset end)
  rawset(scroll, "SetVerticalScroll", function(self, v)
    offset = v
    self:__fire("OnVerticalScroll", v)
  end)
  rawset(scroll, "HookScript", function(self, name, fn)
    local prev = self.__scripts[name]
    self.__scripts[name] = function(...)
      if prev then prev(...) end
      return fn(...)
    end
    self.__hooked = (self.__hooked or 0) + 1
  end)
  return scroll, child
end

--- `n` entries: a header every tenth (the first included), rows between.
local function entries(n)
  local out = {}
  for i = 1, n do
    out[i] = { kind = (i % 10 == 1) and "header" or "row", id = i }
  end
  return out
end

--- Where entry `i` of `entries(n)` sits, from `top`.
local function topOf(i, top)
  local y = top or 0
  for j = 1, i - 1 do y = y + ((j % 10 == 1) and HEAD_H or ROW_H) end
  return y
end

--- The kinds a case builds on, recording every bind as "kind:id".
local function kinds(log, extra)
  local k = {
    header = { height = HEAD_H, bind = function(_, item) log[#log + 1] = "h:" .. item.id end },
    row = { height = ROW_H, bind = function(f, item) f.id = item.id; log[#log + 1] = "r:" .. item.id end },
  }
  for name, kind in pairs(extra or {}) do k[name] = kind end
  return k
end

local function yOf(f) return -select(5, f:GetPoint(1)) end

test("VirtualBand: WidgetsVirtualBand is at minor 2, paired on the shell", function()
  assertEqual(W.MODULES.WidgetsVirtualBand, 2)
  assertEqual(W.__vbandMinor, 2)
  assertEqual(W.__vbandShellMinor, W.MINOR)
  assertEqual(W.VIRTUAL_BAND.OVERSCAN, 120)
end)

test("VirtualBand: refuses a missing scroll, no kinds, a kind with no bind or no height", function()
  local scroll = newScroll(300)
  local bind = function() end
  assertFalse(pcall(W.VirtualBand, nil, { kinds = { row = { height = 1, bind = bind } } }), "no scroll")
  assertFalse(pcall(W.VirtualBand, scroll, {}), "no kinds")
  assertFalse(pcall(W.VirtualBand, scroll, { kinds = {} }), "an empty kinds table")
  assertFalse(pcall(W.VirtualBand, scroll, { kinds = { row = { height = 18 } } }), "no bind")
  assertFalse(pcall(W.VirtualBand, scroll, { kinds = { row = { bind = bind } } }), "no height")
  assertFalse(pcall(W.VirtualBand, scroll, { kinds = { row = { measured = true, spacer = true, bind = bind } } }))
  assertTrue(pcall(W.VirtualBand, scroll, { kinds = { gap = { spacer = true, height = 8 } } }), "a spacer needs no bind")
  assertTrue(pcall(W.VirtualBand, scroll, { kinds = { card = { measured = true, bind = bind } } }))
  assertTrue(pcall(W.VirtualBand, scroll, { kinds = { row = { height = function() return 5 end, bind = bind } } }))
end)

test("VirtualBand: 5,000 mixed entries lay out whole and paint only the band, a pool a kind", function()
  local scroll, child = newScroll(300)
  local log = {}
  local vb = W.VirtualBand(scroll, { kinds = kinds(log) })
  local list = entries(5000)
  local total = vb:SetItems(list)
  assertEqual(total, topOf(5001), "every entry laid out")
  assertEqual(vb:Height(), total)
  assertEqual(child:GetHeight(), total, "the scroll child takes the height")
  assertEqual(vb:Count(), 5000)
  -- The band: -120 .. 420 px. Entries 1..23 reach it (entry 23 starts at 24 + 9*18 + 24 + 11*18 = 408).
  local lo, hi = vb:Band()
  assertEqual(lo, -120); assertEqual(hi, 420)
  local last = 1
  while topOf(last + 1) < 420 do last = last + 1 end
  assertEqual(#log, last, "one bind an entry in the band, none past it")
  assertEqual(vb:Stats().built, last, "frames for the band alone")
  assertEqual(vb:Stats().builtBy.header, 3); assertEqual(vb:Stats().builtBy.row, last - 3)
  assertEqual(#vb:Pool("header").active, 3)
  for i = 1, last do
    local f = vb:FrameFor(i)
    assertTrue(f ~= nil, "entry " .. i .. " painted")
    assertEqual(yOf(f), topOf(i), "entry " .. i .. " at its top")
    assertEqual(select(2, f:GetPoint(1)), child)
    assertEqual(f:GetHeight(), (i % 10 == 1) and HEAD_H or ROW_H)
  end
  assertEqual(vb:FrameFor(last + 1), nil)
  local y, h = vb:Place(11)
  assertEqual(y, topOf(11)); assertEqual(h, HEAD_H)
end)

test("VirtualBand: with no viewport height every entry paints (a frame not laid out yet)", function()
  local scroll = newScroll(0)
  local log = {}
  local vb = W.VirtualBand(scroll, { kinds = kinds(log) })
  vb:SetItems(entries(40))
  assertEqual(#log, 40)
  local lo, hi = vb:Band()
  assertEqual(lo, nil); assertEqual(hi, nil)
  scroll:SetVerticalScroll(200)
  assertEqual(#log, 40, "a nil band covers every scroll")
end)

test("VirtualBand: a scroll inside the band paints nothing; past it, the new band from the pools", function()
  local scroll = newScroll(300)
  local log = {}
  local vb = W.VirtualBand(scroll, { kinds = kinds(log) })
  vb:SetItems(entries(5000))
  local binds, built, layouts = #log, vb:Stats().built, vb:Stats().layouts
  scroll:SetVerticalScroll(100)
  assertEqual(#log, binds, "the band still covers 100..400")
  assertEqual(vb:Redraw(), nil, "and Redraw says so")
  scroll:SetVerticalScroll(50000)
  assertTrue(#log > binds, "the band past it painted")
  assertEqual(vb:Stats().layouts, layouts, "with no layout")
  local lo, hi = vb:Band()
  assertEqual(lo, 50000 - 120); assertEqual(hi, 50000 + 300 + 120)
  for _, f in ipairs(vb:Pool("row").active) do
    local y = yOf(f)
    assertTrue(y + ROW_H > lo and y < hi, "every painted row crosses the band")
    assertEqual(y, topOf(f.bandIndex))
  end
  local first = vb:IndexAt(lo)
  assertEqual(vb:FrameFor(first) ~= nil, true, "the first entry crossing the band is painted")
  assertEqual(vb:FrameFor(first - 1), nil)
  local grown = vb:Stats().built
  assertTrue(grown > built, "a full band below the top needs more frames than the top's")
  scroll:SetVerticalScroll(60000)
  assertTrue(vb:Stats().built <= grown + 2, "the next band reuses the pools, grown by a part entry at most")
  assertTrue(vb:Redraw(true) > 0, "force paints the same band again")
end)

test("VirtualBand: a measured entry is painted where it sits, its height kept until Refresh", function()
  local scroll = newScroll(300)
  local log, cardH, cardBinds = {}, 140, 0
  local vb = W.VirtualBand(scroll, { kinds = kinds(log, {
    card = { measured = true, bind = function() cardBinds = cardBinds + 1; return cardH end },
  }) })
  local list = entries(400)
  table.insert(list, 300, { kind = "card", id = "card" })   -- far below the band
  vb:SetItems(list)
  assertEqual(cardBinds, 1, "painted out of the band to learn its height")
  local cy, ch = vb:Place(300)
  assertEqual(ch, 140)
  local ny = vb:Place(301)
  assertEqual(ny, cy + 140, "the entry under it moves by its height")
  assertEqual(vb:Height(), topOf(401) + 140)
  scroll:SetVerticalScroll(1000)
  assertEqual(cardBinds, 1, "a scroll elsewhere keeps the height and paints no card")
  assertEqual(#vb:Pool("card").active, 0)
  scroll:SetVerticalScroll(cy - 50)
  assertEqual(cardBinds, 2, "in the band it paints again")
  assertTrue(vb:FrameFor(300) ~= nil)
  cardH = 60
  vb:Refresh()
  assertEqual(select(2, vb:Place(300)), 60, "Refresh paints measured entries afresh")
  assertEqual(vb:Place(301), cy + 60)
end)

test("VirtualBand: a measured entry outside the band goes back to its pool once its height is read", function()
  -- red before IR-LK-REV: every measured entry stayed painted and shown wherever it sat, one frame
  -- an entry, so the card pool grew to the data and SetItems left 50 cards shown off the band
  local scroll = newScroll(300)
  local released = 0
  local vb = W.VirtualBand(scroll, { kinds = kinds({}, {
    card = { measured = true, bind = function() return 40 end,
      release = function(f) released = released + 1; assertFalse(f:IsShown()) end },
  }) })
  local list = entries(100)
  table.insert(list, 2, { kind = "card", id = "in-band" })
  for i = 1, 50 do list[#list + 1] = { kind = "card", id = "far" .. i } end
  vb:SetItems(list)
  assertEqual(vb:Stats().measures, 51, "every card measured once")
  assertEqual(vb:Stats().builtBy.card, 2, "the in-band card's frame and one reused for the rest")
  assertEqual(released, 50, "each off-band card released right after its height was read")
  assertEqual(#vb:Pool("card").active, 1, "only the in-band card stays painted")
  assertTrue(vb:FrameFor(2) ~= nil and vb:FrameFor(2):IsShown(), "the in-band card is shown")
  assertEqual(vb:FrameFor(102), nil, "an off-band card holds no frame")
  assertEqual(vb:Stats().painted, #vb:Pool("card").active + #vb:Pool("row").active + #vb:Pool("header").active)
  assertEqual(select(2, vb:Place(150)), 40, "its height is kept")
end)

test("VirtualBand: a measured height that moved in a band draw lays the entries under it again", function()
  local scroll = newScroll(300)
  local cardH = 100
  local vb = W.VirtualBand(scroll, { kinds = kinds({}, {
    card = { measured = true, bind = function() return cardH end },
  }) })
  local list = entries(200)
  table.insert(list, 2, { kind = "card", id = "card" })
  vb:SetItems(list)
  assertEqual(vb:Place(3), HEAD_H + 100)
  cardH = 150
  vb:Redraw(true)
  assertEqual(vb:Place(3), HEAD_H + 150, "the rows under the card follow its new height")
  assertEqual(yOf(vb:FrameFor(3)), HEAD_H + 150)
end)

test("VirtualBand: a measured entry with no answer is read from its frame; Remeasure drops one", function()
  local scroll = newScroll(300)
  local h, keyed = 70, {}
  local vb = W.VirtualBand(scroll, {
    kinds = kinds({}, { card = { measured = true, bind = function(f) f:SetHeight(h) end } }),
    keyOf = function(item) keyed[#keyed + 1] = item.id; return item.id end,
  })
  local card = { kind = "card", id = "c1" }
  local list = { { kind = "header", id = 1 }, card, { kind = "row", id = 2 } }
  vb:SetItems(list)
  assertEqual(select(2, vb:Place(2)), 70, "the frame's height after bind")
  assertTrue(#keyed > 0, "the host's key kept it")
  h = 90
  vb:Redraw(true)
  assertEqual(select(2, vb:Place(2)), 90)
  h = 30
  vb:Remeasure(card)
  assertEqual(select(2, vb:Place(2)), 30)
  assertEqual(vb:Place(3), HEAD_H + 30)
end)

test("VirtualBand: a spacer takes its height and paints nothing", function()
  local scroll = newScroll(300)
  local vb = W.VirtualBand(scroll, { kinds = kinds({}, { gap = { spacer = true, height = 8 } }) })
  vb:SetItems({ { kind = "header", id = 1 }, { kind = "gap" }, { kind = "row", id = 2 } })
  assertEqual(vb:Place(3), HEAD_H + 8)
  assertEqual(vb:FrameFor(2), nil)
  assertEqual(vb:Stats().built, 2)
end)

test("VirtualBand: the host's top, a height function, make, place, indent and hostOf", function()
  local scroll, child = newScroll(300)
  local col2 = mocks.CreateFrame("Frame", nil, child)
  local made, placed = 0, {}
  local vb = W.VirtualBand(scroll, {
    kinds = {
      header = { height = HEAD_H, indent = 6, bind = function() end },
      row = { height = function(item) return item.tall and 40 or ROW_H end, bind = function() end,
        make = function(content) made = made + 1; return mocks.CreateFrame("Button", nil, content) end },
      note = { height = 12, bind = function() end,
        place = function(f, item, y, h) placed[#placed + 1] = { f = f, id = item.id, y = y, h = h } end },
    },
    hostOf = function(item) return item.col == 2 and col2 or nil end,
  })
  vb:SetItems({ { kind = "header", id = 1 }, { kind = "row", id = 2, tall = true },
    { kind = "row", id = 3, col = 2 }, { kind = "note", id = 4 } }, 50)
  local h1 = vb:FrameFor(1)
  local p, rel, _, x, y = h1:GetPoint(1)
  assertEqual(p, "TOPLEFT"); assertEqual(rel, child); assertEqual(x, 6); assertEqual(y, -50, "from the host's top")
  assertEqual(vb:Place(3), 50 + HEAD_H + 40, "a height function per entry")
  assertEqual(made, 2, "make built the rows")
  assertEqual(select(2, vb:FrameFor(3):GetPoint(1)), col2, "hostOf anchors to the host's column")
  assertEqual(#placed, 1)
  assertEqual(placed[1].id, 4); assertEqual(placed[1].y, 50 + HEAD_H + 40 + ROW_H); assertEqual(placed[1].h, 12)
  assertEqual(vb:Height(), 50 + HEAD_H + 40 + ROW_H + 12)
end)

test("VirtualBand: the overscan as a function of the view (Character Ledger's half a view)", function()
  local scroll = newScroll(200)
  local vb = W.VirtualBand(scroll, { kinds = kinds({}), overscan = function(h) return h * 0.5 end })
  vb:SetItems(entries(500))
  local lo, hi = vb:Band()
  assertEqual(lo, -100); assertEqual(hi, 300)
  local vb2 = W.VirtualBand(newScroll(200), { kinds = kinds({}), overscan = 0 })
  vb2:SetItems(entries(500))
  assertEqual(select(2, vb2:Band()), 200)
end)

test("VirtualBand: a raising bind costs its own entry; the others paint", function()
  local scroll = newScroll(300)
  local handler, errors = mocks.geterrorhandler, 0
  mocks.geterrorhandler = function() return function() errors = errors + 1 end end
  local log = {}
  local k = kinds(log)
  local rowBind = k.row.bind
  k.row.bind = function(f, item, ...) if item.id == 3 then error("boom") end return rowBind(f, item, ...) end
  local vb = W.VirtualBand(scroll, { kinds = k })
  local ok = pcall(vb.SetItems, vb, entries(10))
  local unknown = pcall(vb.SetItems, vb, { { kind = "nope" }, { kind = "row", id = 9 } })
  mocks.geterrorhandler = handler
  assertTrue(ok, "the raise stays inside its entry")
  assertEqual(errors, 2, "one for the raising bind, one for the entry naming no kind")
  assertTrue(unknown)
  assertEqual(vb:Place(2), 0, "an entry naming no kind takes no height")
end)

test("VirtualBand: frames go back to their pool hidden, release told; Release hides them all", function()
  local scroll = newScroll(300)
  local released = 0
  local vb = W.VirtualBand(scroll, { kinds = kinds({}, nil) })
  vb.kinds.row.release = function(f) released = released + 1; assertFalse(f:IsShown()) end
  vb:SetItems(entries(100))
  local active = #vb:Pool("row").active
  vb:Redraw(true)
  assertEqual(released, active, "every active row released before the draw")
  assertEqual(#vb:Pool("row").active + #vb:Pool("row").free, vb:Stats().builtBy.row)
  vb:Release()
  assertEqual(#vb:Pool("row").active, 0)
  for _, f in ipairs(vb:Pool("row").free) do assertFalse(f:IsShown()) end
  assertEqual(vb:FrameFor(1), nil)
  assertTrue((vb:Redraw() or 0) > 0, "released: the next Redraw paints")
end)

test("VirtualBand: ScrollTo moves the least, IndexAt finds the entry at a pixel", function()
  local scroll = newScroll(300)
  local vb = W.VirtualBand(scroll, { kinds = kinds({}) })
  vb:SetItems(entries(1000))
  vb:ScrollTo(5)
  assertEqual(scroll:GetVerticalScroll(), 0, "already in view")
  vb:ScrollTo(500)
  local y, h = vb:Place(500)
  assertEqual(scroll:GetVerticalScroll(), y + h - 300, "brought up to the bottom edge")
  assertTrue(vb:FrameFor(500) ~= nil)
  vb:ScrollTo(100)
  assertEqual(scroll:GetVerticalScroll(), (vb:Place(100)), "brought down to the top edge")
  assertEqual(vb:IndexAt(0), 1); assertEqual(vb:IndexAt(HEAD_H), 2); assertEqual(vb:IndexAt(HEAD_H - 1), 1)
  assertEqual(vb:IndexAt(-1), nil); assertEqual(vb:IndexAt(vb:Height()), nil)
end)

test("VirtualBand: a taller view paints the band it shows; watch = false hooks nothing", function()
  local scroll = newScroll(100)
  local log = {}
  local vb = W.VirtualBand(scroll, { kinds = kinds(log) })
  vb:SetItems(entries(1000))
  local before = #log
  scroll:SetHeight(900)
  scroll:__fire("OnSizeChanged", 300, 900)
  assertTrue(#log > before, "the taller view left the band: painted again")
  assertEqual(select(2, vb:Band()), 900 + 120)
  local quiet = newScroll(300)
  W.VirtualBand(quiet, { kinds = kinds({}), watch = false })
  assertEqual(quiet.__hooked, nil)
  assertEqual(scroll.__hooked, 2, "OnVerticalScroll and OnSizeChanged, hooked")
  local st = vb:Stats()
  assertEqual(st.count, 1000); assertTrue(st.draws >= 2); assertEqual(st.layouts, 1)
end)

-- ── Re-entry (FU-LK-VB of Ka0sAddonsCommonTasks docs/2026-12-22-IR_FOLLOWUPS/, minor 2) ───────────
--
-- The owner's Lua error (2026-12-22, Drop Watcher, looting a skinned item):
-- `WidgetsVirtualBand.lua:272: attempt to perform arithmetic on field '?' (a nil value)`. SetItems
-- read the viewport's height; the client resolved the scroll frame's size in that read and fired
-- OnSizeChanged there and then; Drop Watcher's hook redrew the band, and Redraw painted from tops
-- and heights the running pass had not laid out yet. The scroll below does what the client did: a
-- size change armed with `arm()` fires OnSizeChanged from inside the next GetHeight.

--- A scroll whose GetHeight fires OnSizeChanged once `arm()` is called, as a client resolving a
--- frame's layout during the read does; `hook(fn)` adds a host hook to OnSizeChanged.
local function sizeScroll(h)
  local scroll, child = newScroll(h)
  local armed = false
  local getHeight = scroll.GetHeight
  rawset(scroll, "GetHeight", function(self)
    if armed then
      armed = false
      self:__fire("OnSizeChanged", 300, self.__h)
    end
    return getHeight(self)
  end)
  return scroll, child, function() armed = true end
end

--- `n` rows of ids 1..n, the kind the re-entry cases draw.
local function rows(n)
  local out = {}
  for i = 1, n do out[i] = { kind = "row", id = i } end
  return out
end

test("VirtualBand: a host redraw fired by the size read inside SetItems waits for the pass (owner's error)", function()
  -- red under minor 1: `attempt to perform arithmetic on field '?' (a nil value)` in firstFrom
  for _, watch in ipairs({ false, true }) do
    local scroll, _, arm = sizeScroll(300)
    local log, answers = {}, {}
    local vb = W.VirtualBand(scroll, { kinds = kinds(log), watch = watch })
    scroll:HookScript("OnSizeChanged", function() answers[#answers + 1] = vb:Redraw() or "nil" end)
    arm()
    local ok, err = pcall(vb.SetItems, vb, rows(2))
    assertTrue(ok, "no error (watch " .. tostring(watch) .. "): " .. tostring(err))
    assertEqual(#answers, 1, "the host's hook ran inside the pass")
    assertEqual(answers[1], "nil", "and its Redraw drew nothing: the pass draws the band")
    assertEqual(table.concat(log, ","), "r:1,r:2", "each row bound once")
    assertEqual(vb:Stats().draws, 1, "the band drawn once")
    assertEqual(yOf(vb:FrameFor(2)), ROW_H, "at its top")
    assertEqual(#vb:Pool("row").active, 2)
  end
end)

test("VirtualBand: the same during Refresh, and a redraw from inside a bind waits too", function()
  local scroll, _, arm = sizeScroll(300)
  local log = {}
  local vb
  local k = kinds(log)
  local nested
  local rowBind = k.row.bind
  k.row.bind = function(f, item, ...)
    if item.id == 3 and nested == nil then nested = vb:Redraw(true) or "nil" end
    return rowBind(f, item, ...)
  end
  vb = W.VirtualBand(scroll, { kinds = k, watch = false })
  scroll:HookScript("OnSizeChanged", function() vb:Redraw() end)
  vb:SetItems(rows(40))
  assertEqual(nested, "nil", "a forced Redraw from a bind waits for the draw it is in")
  local draws = vb:Stats().draws
  arm()
  local ok, err = pcall(vb.Refresh, vb)
  assertTrue(ok, tostring(err))
  assertEqual(vb:Stats().draws, draws + 1, "Refresh drew once")
  for i = 1, 23 do
    local f = vb:FrameFor(i)
    assertTrue(f ~= nil and f.bandIndex == i, "row " .. i .. " painted")
    assertEqual(yOf(f), (i - 1) * ROW_H)
  end
  assertEqual(vb:Stats().painted, #vb:Pool("row").active, "no frame painted twice")
end)

test("VirtualBand: Redraw before the first layout of the current entries lays them out first", function()
  local scroll = newScroll(300)
  local log = {}
  local vb = W.VirtualBand(scroll, { kinds = kinds(log), watch = false })
  assertEqual(vb:Redraw(), 0, "no entries: nothing to paint")
  local list = rows(3)
  vb:SetItems(list)
  for i = 4, 30 do list[i] = { kind = "row", id = i } end   -- the host's kept list grew
  local ok, err = pcall(vb.Redraw, vb)
  assertTrue(ok, "red under minor 1: " .. tostring(err))
  assertEqual(vb:Stats().layouts, 2, "laid out again")
  assertEqual(vb:Height(), 30 * ROW_H)
  assertTrue(vb:FrameFor(10) ~= nil)
  assertEqual(vb:IndexAt(ROW_H * 5), 6)
end)

test("VirtualBand: a redraw that waited runs once after the pass, only when the view moved", function()
  local scroll, _, arm = sizeScroll(300)
  local vb
  local k = kinds({})
  local move = false
  local rowBind = k.row.bind
  k.row.bind = function(f, item, ...)
    if move and item.id == 1 then
      move = false
      rawset(scroll, "GetVerticalScroll", function() return 2000 end)   -- the view moves mid-draw
      vb:Redraw()
    end
    return rowBind(f, item, ...)
  end
  vb = W.VirtualBand(scroll, { kinds = k, watch = false })
  scroll:HookScript("OnSizeChanged", function() vb:Redraw() end)
  arm()
  vb:SetItems(rows(500))
  assertEqual(vb:Stats().draws, 1, "the view did not move: no second draw")
  move = true
  vb:Refresh()
  assertEqual(vb:Stats().layouts, 2, "the waiting redraw lays nothing out")
  local lo = vb:Band()
  assertEqual(lo, 2000 - 120, "it drew the band the view shows now")
  assertTrue(vb:FrameFor(math.floor(2000 / ROW_H) + 1) ~= nil)
  assertEqual(vb:FrameFor(1), nil, "and only that band")
end)

test("VirtualBand: SetItems, Refresh or Release called inside a pass run after it", function()
  local scroll, _, arm = sizeScroll(300)
  local vb
  local nextList = rows(5)
  local what
  vb = W.VirtualBand(scroll, { kinds = kinds({}), watch = false })
  scroll:HookScript("OnSizeChanged", function()
    if what == "set" then vb:SetItems(nextList, 10)
    elseif what == "release" then vb:Release()
    else vb:Refresh() end
  end)
  what = "set"
  arm()
  local ok, err = pcall(vb.SetItems, vb, rows(50))
  assertTrue(ok, tostring(err))
  assertEqual(vb:Count(), 5, "the list given inside the pass wins")
  assertEqual(vb:Height(), 10 + 5 * ROW_H)
  assertEqual(vb:Stats().layouts, 2)
  what = "refresh"
  arm()
  assertTrue(pcall(vb.Refresh, vb))
  assertEqual(vb:Stats().layouts, 4)
  what = "release"
  arm()
  assertTrue(pcall(vb.Refresh, vb))
  assertEqual(#vb:Pool("row").active, 0, "the Release asked for inside the pass ran after it")
end)

test("VirtualBand: a pass that raises leaves the band usable", function()
  local scroll = newScroll(300)
  local fail = true
  local vb = W.VirtualBand(scroll, { kinds = { row = { height = ROW_H, bind = function() end,
    make = function(content)
      if fail then error("make failed") end
      return mocks.CreateFrame("Frame", nil, content)
    end } }, watch = false })
  assertFalse(pcall(vb.SetItems, vb, rows(5)), "the host's raise reaches the caller")
  fail = false
  assertEqual(vb:SetItems(rows(5)), 5 * ROW_H)
  assertTrue((vb:Redraw(true) or 0) > 0, "Redraw is not left waiting on a pass that ended")
end)
