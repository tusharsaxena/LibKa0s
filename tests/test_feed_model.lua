-- tests/test_feed_model.lua -- LibKa0s-Feed-1.0's pure half (FeedModel.lua, `lib.__model`).
--
-- No frames: every case calls the model on plain tables. The snapshot's defaults and its reads,
-- the slot and nudge math (and their round trip), row heights and the stack's layout, the phase
-- machine, merge and drain.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_feed.lua")

local function model()
  local _, Feed = F.env()
  return Feed.__model, Feed
end

local function near(a, b, eps) return type(a) == "number" and math.abs(a - b) <= (eps or 1e-9) end

local function assertNear(a, b, msg, eps)
  assertTrue(near(a, b, eps), (msg or "") .. ": expected " .. tostring(b) .. ", got " .. tostring(a))
end

-- == the snapshot =============================================================================

test("feed model: an empty descriptor snapshots every published default", function()
  local M, Feed = model()
  local cfg = M.Snapshot({})
  local L, m, s = cfg.layout, cfg.motion, cfg.style
  assertEqual(L.slot, "BOTTOMRIGHT")
  assertEqual(L.x, 0); assertEqual(L.y, 0)
  assertEqual(L.grow, "UP")
  assertEqual(L.shown, Feed.SHOWN)
  assertEqual(L.width, Feed.WIDTH)
  assertEqual(L.rowHeight, Feed.ROW_HEIGHT)
  assertEqual(L.iconSize, Feed.ICON_SIZE)
  assertEqual(L.padding, Feed.PADDING)
  assertEqual(L.gap, Feed.GAP)
  assertEqual(L.align, "left"); assertEqual(L.iconSide, "left")
  assertEqual(L.scale, 1)
  assertEqual(m.enter, "fade")
  assertEqual(m.enterTime, Feed.ENTER_TIME)
  assertEqual(m.hold, Feed.HOLD)
  assertEqual(m.fadeTime, Feed.FADE_TIME)
  assertEqual(m.mergeWindow, Feed.MERGE_WINDOW)
  assertTrue(m.pulse); assertFalse(m.timerBar); assertTrue(m.smooth); assertTrue(m.pin)
  assertTrue(m.rightDismiss)
  assertEqual(m.settle, 0)
  for _, k in ipairs({ "bgColorFromSkin", "borderStyleFromSkin", "borderColorFromSkin", "fontFromSkin",
    "fontSizeFromSkin", "fontShadowFromSkin", "fontColorFromSkin", "barTextureFromSkin", "barColorFromSkin",
    "glowColorFromSkin" }) do
    assertTrue(s[k] == true, k .. " defaults to the skin")
  end
  assertFalse(s.borderTint); assertFalse(s.borderClass); assertFalse(s.fontClass)
  assertEqual(cfg.maxQueue, Feed.MAX_QUEUE)
  -- Nothing at all, too.
  assertEqual(M.Snapshot(nil).layout.slot, "BOTTOMRIGHT")
end)

test("feed model: garbage values fall back to the defaults, and unknown keys are ignored", function()
  local M, Feed = model()
  local cfg = M.Snapshot({
    layout = { slot = "MIDDLE", x = "far", y = 0 / 0, grow = "SIDEWAYS", shown = -3, width = -1,
      rowHeight = math.huge, padding = -2, gap = "x", align = 1, iconSide = true, scale = 0, bogus = 1 },
    motion = { enter = "spin", enterTime = -1, hold = "long", fadeTime = 0 / 0, mergeWindow = -5,
      pulse = "yes", timerBar = 1, smooth = {}, pin = 0, rightDismiss = "no", settle = -1 },
    style = { bgColorFromSkin = "no", bgType = "plaid", bgColor = { "r" }, borderSize = -1, fontSize = 0 },
    maxQueue = 0,
  })
  local L, m, s = cfg.layout, cfg.motion, cfg.style
  assertEqual(L.slot, "BOTTOMRIGHT"); assertEqual(L.x, 0); assertEqual(L.y, 0)
  assertEqual(L.grow, "UP"); assertEqual(L.shown, 1, "a shown under 1 clamps to 1")
  assertEqual(L.width, Feed.WIDTH); assertEqual(L.rowHeight, Feed.ROW_HEIGHT)
  assertEqual(L.padding, Feed.PADDING); assertEqual(L.gap, Feed.GAP)
  assertEqual(L.align, "left"); assertEqual(L.iconSide, "left"); assertEqual(L.scale, 1)
  assertNil(L.bogus, "an unknown key is not carried")
  assertEqual(m.enter, "fade"); assertEqual(m.enterTime, Feed.ENTER_TIME); assertEqual(m.hold, Feed.HOLD)
  assertEqual(m.fadeTime, Feed.FADE_TIME); assertEqual(m.mergeWindow, Feed.MERGE_WINDOW)
  assertTrue(m.pulse); assertFalse(m.timerBar); assertTrue(m.smooth); assertTrue(m.pin)
  assertTrue(m.rightDismiss); assertEqual(m.settle, 0)
  assertTrue(s.bgColorFromSkin); assertEqual(s.bgType, "solid")
  assertEqual(table.concat(s.bgColor, ","), table.concat(M.BG_COLOR, ","))
  assertEqual(s.borderSize, 1); assertEqual(s.fontSize, M.FONT_SIZE)
  assertEqual(cfg.maxQueue, Feed.MAX_QUEUE)
end)

test("feed model: good values are kept, clamped where the contract clamps", function()
  local M, Feed = model()
  local cfg = M.Snapshot({
    layout = { slot = "TOPLEFT", x = 900, y = -900, grow = "DOWN", shown = 40, width = 280,
      rowHeight = 40, iconSize = 60, padding = 4, gap = 0, align = "right", iconSide = "right", scale = 1.5 },
    motion = { enter = "left", enterTime = 0.5, hold = 2, fadeTime = 0, mergeWindow = 0, pulse = false,
      timerBar = true, smooth = false, pin = false, rightDismiss = false, settle = 1.5 },
    style = { bgColorFromSkin = false, bgType = "gradient", bgColor = { r = 1, g = 0, b = 0 },
      borderColor = { 0, 1, 0, 0.5 }, borderTint = true, fontFlags = "OUTLINE" },
    maxQueue = 3.7,
  })
  local L, m, s = cfg.layout, cfg.motion, cfg.style
  assertEqual(L.slot, "TOPLEFT")
  -- FeedModel minor 4 (LK-120): a stored nudge past NUDGE_MAX (a drop's) is kept, up to NUDGE_LIMIT.
  assertEqual(L.x, 900); assertEqual(L.y, -900)
  assertEqual(L.grow, "DOWN"); assertEqual(L.shown, Feed.SHOWN_MAX)
  assertEqual(L.width, 280); assertEqual(L.rowHeight, 40); assertEqual(L.padding, 4); assertEqual(L.gap, 0)
  assertEqual(L.iconSize, 32, "clamped to the row's inner height, 40 - 2 * 4")
  assertEqual(L.align, "right"); assertEqual(L.iconSide, "right"); assertEqual(L.scale, 1.5)
  assertEqual(m.enter, "left"); assertEqual(m.enterTime, 0.5); assertEqual(m.hold, 2)
  assertEqual(m.fadeTime, 0); assertEqual(m.mergeWindow, 0)
  assertFalse(m.pulse); assertTrue(m.timerBar); assertFalse(m.smooth); assertFalse(m.pin)
  assertFalse(m.rightDismiss); assertEqual(m.settle, 1.5)
  assertFalse(s.bgColorFromSkin); assertEqual(s.bgType, "gradient")
  assertEqual(table.concat(s.bgColor, ","), "1,0,0,1", "r/g/b keys read, alpha 1")
  assertEqual(table.concat(s.borderColor, ","), "0,1,0,0.5")
  assertTrue(s.borderTint); assertEqual(s.fontFlags, "OUTLINE")
  assertEqual(cfg.maxQueue, 3, "floored")
  -- "none" forces a zero enter whatever enterTime says.
  assertEqual(M.Snapshot({ motion = { enter = "none", enterTime = 2 } }).motion.enterTime, 0)
end)

test("feed model: the countdown bar's look keys default to the old look, clamp and fall back (F25)", function()
  local M = model()
  local s = M.Snapshot({}).style
  assertEqual(s.barHeight, 2, "the old BAR_HEIGHT")
  assertEqual(s.barPosition, "bottom"); assertEqual(s.barDirection, "drain"); assertEqual(s.barFrom, "left")
  assertFalse(s.barTrack); assertTrue(s.barTrackColorFromSkin == true, "the track follows the skin")
  assertEqual(table.concat(s.barTrackColor, ","), table.concat(M.BAR_TRACK_COLOR, ","))
  assertEqual(table.concat(M.BAR_TRACK_COLOR, ","), "0,0,0,0.5", "a dim neutral, the skins' own bar.bg")
  local function h(v) return M.Snapshot({ style = { barHeight = v } }).style.barHeight end
  assertEqual(h(0), 1, "0 clamps to 1"); assertEqual(h(99), 12, "99 clamps to 12")
  assertEqual(h("tall"), 2, "garbage is the default"); assertEqual(h(0 / 0), 2); assertEqual(h(math.huge), 2)
  assertEqual(h(5), 5)
  local g = M.Snapshot({ style = { barPosition = "middle", barDirection = 1, barFrom = "up", barTrack = "yes",
    barTrackColor = { "x" }, barTrackColorFromSkin = 0 } }).style
  assertEqual(g.barPosition, "bottom"); assertEqual(g.barDirection, "drain"); assertEqual(g.barFrom, "left")
  assertFalse(g.barTrack); assertTrue(g.barTrackColorFromSkin)
  assertEqual(table.concat(g.barTrackColor, ","), "0,0,0,0.5")
  local k = M.Snapshot({ style = { barPosition = "top", barDirection = "fill", barFrom = "right", barTrack = true,
    barTrackColor = { 0.1, 0.2, 0.3, 0.4 }, barTrackColorFromSkin = false } }).style
  assertEqual(k.barPosition, "top"); assertEqual(k.barDirection, "fill"); assertEqual(k.barFrom, "right")
  assertTrue(k.barTrack); assertFalse(k.barTrackColorFromSkin)
  assertEqual(table.concat(k.barTrackColor, ","), "0.1,0.2,0.3,0.4")
end)

test("feed model: glowThickness and glowIntensity default to the old glow, clamp and fall back (minor 8)", function()
  local M = model()
  local s = M.Snapshot({}).style
  assertEqual(s.glowThickness, 2, "the old GLOW_SIZE"); assertEqual(M.GLOW_THICKNESS, 2)
  assertEqual(s.glowIntensity, 0.7, "the old breath's peak"); assertEqual(M.GLOW_INTENSITY, 0.7)
  assertEqual(M.GLOW_THICKNESS_MIN, 1); assertEqual(M.GLOW_THICKNESS_MAX, 4)
  local function st(k, v) return M.Snapshot({ style = { [k] = v } }).style[k] end
  for _, bad in ipairs({ "3", 0 / 0, math.huge, -math.huge, true, {} }) do
    assertEqual(st("glowThickness", bad), 2, "garbage thickness: " .. tostring(bad))
    assertEqual(st("glowIntensity", bad), 0.7, "garbage intensity: " .. tostring(bad))
  end
  assertEqual(st("glowThickness", 0), 1, "clamped up to 1"); assertEqual(st("glowThickness", 9), 4, "down to 4")
  assertEqual(st("glowThickness", 1), 1); assertEqual(st("glowThickness", 3), 3)
  assertEqual(st("glowThickness", 2.6), 3, "whole UI units"); assertEqual(st("glowThickness", 1.4), 1)
  assertEqual(st("glowIntensity", -1), 0); assertEqual(st("glowIntensity", 2), 1)
  assertEqual(st("glowIntensity", 0.4), 0.4)
  local g = M.Snapshot({ style = function() return { glowThickness = 1, glowIntensity = 0.4 } end }).style
  assertEqual(g.glowThickness, 1, "read through a getter"); assertEqual(g.glowIntensity, 0.4)
end)

test("feed model: the corner count, the icon's look and the bar's opacity default, clamp and fall back (#43)", function()
  local M = model()
  local cfg = M.Snapshot({})
  local L, s = cfg.layout, cfg.style
  assertFalse(L.countEdge, "the count after the title, as before")
  assertEqual(s.iconZoom, 0.08, "the icon crop, Core's ICON_CROP (FeedModel minor 9)"); assertEqual(s.iconAlpha, 1); assertEqual(s.barAlpha, 1)
  assertTrue(s.iconBorderFromSkin == true, "the skin's icon edge")
  assertNil(s.iconBorderStyle); assertEqual(s.iconBorderSize, 1)
  assertEqual(table.concat(s.iconBorderColor, ","), table.concat(M.ICON_BORDER_COLOR, ","))
  assertEqual(table.concat(M.ICON_BORDER_COLOR, ","), "0,0,0,1", "a black edge, the HUD's")
  local g = M.Snapshot({ layout = { countEdge = "yes" }, style = { iconZoom = "x", iconAlpha = 0 / 0,
    barAlpha = math.huge, iconBorderFromSkin = 1, iconBorderStyle = "", iconBorderSize = -2,
    iconBorderColor = { "r" } } })
  assertFalse(g.layout.countEdge)
  local gs = g.style
  assertEqual(gs.iconZoom, 0.08); assertEqual(gs.iconAlpha, 1); assertEqual(gs.barAlpha, 1)
  assertTrue(gs.iconBorderFromSkin); assertNil(gs.iconBorderStyle); assertEqual(gs.iconBorderSize, 1)
  assertEqual(table.concat(gs.iconBorderColor, ","), "0,0,0,1")
  local function st(k, v) return M.Snapshot({ style = { [k] = v } }).style[k] end
  assertEqual(st("iconZoom", -1), 0); assertEqual(st("iconZoom", 0.5), 0.3); assertEqual(st("iconZoom", 0.12), 0.12)
  assertEqual(st("iconAlpha", -1), 0); assertEqual(st("iconAlpha", 2), 1); assertEqual(st("iconAlpha", 0.4), 0.4)
  assertEqual(st("barAlpha", -1), 0); assertEqual(st("barAlpha", 2), 1); assertEqual(st("barAlpha", 0.2), 0.2)
  local k = M.Snapshot({ layout = { countEdge = true }, style = { iconBorderFromSkin = false,
    iconBorderStyle = "none", iconBorderSize = 3, iconBorderColor = { 1, 0, 0, 0.5 } } })
  assertTrue(k.layout.countEdge)
  assertFalse(k.style.iconBorderFromSkin); assertEqual(k.style.iconBorderStyle, "none")
  assertEqual(k.style.iconBorderSize, 3); assertEqual(table.concat(k.style.iconBorderColor, ","), "1,0,0,0.5")
end)

test("feed model: each group is a value or a getter, and a getter that raises answers nothing", function()
  local M = model()
  local n = 0
  local cfg = M.Snapshot({
    layout = function() n = n + 1; return { slot = "TOP" } end,
    motion = function() n = n + 1; return { hold = 9 } end,
    style = function() error("boom") end,
    maxQueue = function() return 4 end,
  })
  assertEqual(n, 2, "each getter read once")
  assertEqual(cfg.layout.slot, "TOP")
  assertEqual(cfg.motion.hold, 9)
  assertTrue(cfg.style.bgColorFromSkin, "the raising getter reads as an empty table")
  assertEqual(cfg.maxQueue, 4)
  -- A getter answering something other than a table is an empty table, too.
  assertEqual(M.Snapshot({ layout = function() return 7 end }).layout.slot, "BOTTOMRIGHT")
end)

-- == the slot and the nudge ===================================================================

test("feed model: SlotOffset adds each slot's inset, inward from the screen edge", function()
  local M, Feed = model()
  local I = Feed.SLOT_INSET
  local want = {
    TOPLEFT = { I, -I }, TOP = { 0, -I }, TOPRIGHT = { -I, -I },
    LEFT = { I, 0 }, CENTER = { 0, 0 }, RIGHT = { -I, 0 },
    BOTTOMLEFT = { I, I }, BOTTOM = { 0, I }, BOTTOMRIGHT = { -I, I },
  }
  for _, slot in ipairs(Feed.SLOTS) do
    local s, ox, oy = M.SlotOffset(slot, 10, -7)
    assertEqual(s, slot)
    assertEqual(ox, 10 + want[slot][1], slot .. " x")
    assertEqual(oy, -7 + want[slot][2], slot .. " y")
  end
  assertEqual(M.Origin("TOPLEFT", "UP"), "BOTTOMLEFT")
  assertEqual(M.Origin("TOP", "DOWN"), "TOP")
  assertEqual(M.Origin("RIGHT", "DOWN"), "TOPRIGHT")
  assertEqual(M.Origin("CENTER", "UP"), "BOTTOM")
end)

--- The rect, in UIParent units, of a container w by h (already scaled) anchored by its origin
--- at `slot` with offsets ox, oy on a W by H screen.
local function rectFor(slot, grow, ox, oy, w, h, W, H)
  local slotX = slot:find("LEFT") and 0 or slot:find("RIGHT") and W or W / 2
  local slotY = slot:find("BOTTOM") and 0 or slot:find("TOP") and H or H / 2
  local originX, originY = slotX + ox, slotY + oy
  local left
  if slot:find("LEFT") then left = originX
  elseif slot:find("RIGHT") then left = originX - w
  else left = originX - w / 2 end
  local bottom = grow == "UP" and originY or originY - h
  return left, bottom, left + w, bottom + h
end

test("feed model: NudgeFromRect round-trips SlotOffset for every slot, both grows and two scales", function()
  local M, Feed = model()
  local W, H = 1920, 1080
  for _, slot in ipairs(Feed.SLOTS) do
    for _, grow in ipairs({ "UP", "DOWN" }) do
      for _, scale in ipairs({ 1, 1.5 }) do
        local x, y = 37, -52
        local _, ox, oy = M.SlotOffset(slot, x, y)
        local l, b, r, t = rectFor(slot, grow, ox, oy, 320 * scale, 160 * scale, W, H)
        local nx, ny = M.NudgeFromRect(slot, grow, l, b, r, t, W, H)
        local tag = slot .. "/" .. grow .. "/" .. scale
        assertNear(nx, x, tag .. " x")
        assertNear(ny, y, tag .. " y")
      end
    end
  end
end)

test("feed model: NudgeFromRect clamps only to the screen, never to NUDGE_MAX (minor 4, LK-120)", function()
  -- red under: FeedModel minor 3, which answered (600, 600) and (-600, -600).
  local M, Feed = model()
  local I = Feed.SLOT_INSET
  local x, y = M.NudgeFromRect("BOTTOMLEFT", "UP", 1500, 1000, 1820, 1100, 1920, 1080)
  assertEqual(x, 1500 - I); assertEqual(y, 1000 - I)
  -- A rect far off the screen's bottom-left: the nudge is held to the screen's own span.
  x, y = M.NudgeFromRect("TOPRIGHT", "DOWN", -900, -900, -580, -700, 1920, 1080)
  assertEqual(x, -1920); assertEqual(y, -1080)
end)

test("feed model: the snapshot keeps a nudge up to NUDGE_LIMIT and clamps past it (minor 4)", function()
  local M, Feed = model()
  local L = M.Snapshot({ layout = { x = 2000, y = -1500 } }).layout
  assertEqual(L.x, 2000); assertEqual(L.y, -1500)
  L = M.Snapshot({ layout = { x = 1e9, y = -1e9 } }).layout
  assertEqual(L.x, Feed.NUDGE_LIMIT); assertEqual(L.y, -Feed.NUDGE_LIMIT)
end)

-- PlaceFromRect (FeedModel minor 2, Loot History feedback F10): the slot a dropped rect is nearest.

test("feed model: PlaceFromRect takes a drop far from the slot to the nearest slot, unclamped (the snap-back)", function()
  local M, Feed = model()
  -- The repro: a feed at BOTTOMRIGHT dropped at the screen's left. From its own slot the nudge
  -- clamps to (-600, 280) and the feed redraws with its right edge at 1300, not at 420.
  -- From minor 4 the old path no longer clamps either: the nudge from BOTTOMRIGHT is the rect's own.
  local cx = M.NudgeFromRect("BOTTOMRIGHT", "UP", 100, 300, 420, 348, 1920, 1080)
  assertEqual(cx, 420 - 1920 + Feed.SLOT_INSET, "the old path keeps the drop")
  local slot, x, y = M.PlaceFromRect("UP", 100, 300, 420, 348, 1920, 1080)
  -- BOTTOMLEFT's anchor (20, 20) is 80, 280 from the rect's grow origin (100, 300); LEFT's (20, 540)
  -- is 80, 240 away, so LEFT is nearest.
  assertEqual(slot, "LEFT")
  assertEqual(x, 80); assertEqual(y, -240)
  local _, ox, oy = M.SlotOffset(slot, x, y)
  local l, b, r, t = rectFor(slot, "UP", ox, oy, 320, 48, 1920, 1080)
  assertEqual(l, 100); assertEqual(b, 300); assertEqual(r, 420); assertEqual(t, 348)
end)

test("feed model: PlaceFromRect keeps a rect at its slot for every slot and both grows", function()
  local M, Feed = model()
  for _, slot in ipairs(Feed.SLOTS) do
    for _, grow in ipairs({ "UP", "DOWN" }) do
      local _, ox, oy = M.SlotOffset(slot, 0, 0)
      local l, b, r, t = rectFor(slot, grow, ox, oy, 320, 160, 1920, 1080)
      local s, x, y = M.PlaceFromRect(grow, l, b, r, t, 1920, 1080)
      local tag = slot .. "/" .. grow
      assertEqual(s, slot, tag)
      assertNear(x, 0, tag .. " x"); assertNear(y, 0, tag .. " y")
    end
  end
end)

test("feed model: PlaceFromRect redraws every drop on a 1920 x 1080 screen where it was dropped", function()
  local M = model()
  local W, H, w, h = 1920, 1080, 320, 160
  for _, grow in ipairs({ "UP", "DOWN" }) do
    for l = 0, W - w, 80 do
      for b = 0, H - h, 60 do
        local slot, x, y = M.PlaceFromRect(grow, l, b, l + w, b + h, W, H)
        local _, ox, oy = M.SlotOffset(slot, x, y)
        local rl, rb, rr, rt = rectFor(slot, grow, ox, oy, w, h, W, H)
        local tag = grow .. " " .. l .. "," .. b .. " -> " .. slot
        assertNear(rl, l, tag .. " left"); assertNear(rb, b, tag .. " bottom")
        assertNear(rr, l + w, tag .. " right"); assertNear(rt, b + h, tag .. " top")
      end
    end
  end
end)

test("feed model: PlaceFromRect breaks a tie in SLOTS order", function()
  local M = model()
  -- Growing up, a rect whose bottom-left is (20, 280) is 260 from both BOTTOMLEFT (20, 20) and
  -- LEFT (20, 540); LEFT comes first in lib.SLOTS.
  local slot, x, y = M.PlaceFromRect("UP", 20, 280, 340, 328, 1920, 1080)
  assertEqual(slot, "LEFT")
  assertEqual(x, 0); assertEqual(y, -260)
  -- Growing down, a rect whose top-left is (20, 800) is 260 from LEFT (20, 540) and TOPLEFT
  -- (20, 1060); TOPLEFT comes first.
  slot, x, y = M.PlaceFromRect("DOWN", 20, 752, 340, 800, 1920, 1080)
  assertEqual(slot, "TOPLEFT")
  assertEqual(x, 0); assertEqual(y, -260)
end)

-- F40 (the owner's ruling): minor 2's nearest-slot re-slot and minor 4's unclamped nudge together.
-- On screens wider than 1920 the nearest slot can sit more than NUDGE_MAX from the drop, which is
-- the residual LibKa0s#120 named; the drop must still land exactly, from the nearest slot.

--- The slot nearest a rect's grow origin, by brute force over lib.SLOTS (first wins a tie). Each
--- slot's column and row read from its name, as fractions of the screen: 0, a half or 1.
local COL = { LEFT = 0, RIGHT = 1 }
local ROW = { BOTTOM = 0, TOP = 1 }
local function part(slot, map)
  for word, f in pairs(map) do
    if slot:find(word) then return f end
  end
  return 0.5
end

local function nearestSlot(Feed, grow, l, b, r, t, W, H)
  local I, best, bestD = Feed.SLOT_INSET
  local oy = grow == "DOWN" and t or b
  for _, slot in ipairs(Feed.SLOTS) do
    local cx, ry = part(slot, COL), part(slot, ROW)
    local ax = cx * W + (cx == 0 and I or cx == 1 and -I or 0)
    local ay = ry * H + (ry == 0 and I or ry == 1 and -I or 0)
    local ox = l + cx * (r - l)
    local d = (ox - ax) ^ 2 + (oy - ay) ^ 2
    if not bestD or d < bestD then best, bestD = slot, d end
  end
  return best
end

test("feed model: on ultrawide screens a drop re-slots to the nearest slot and lands exactly (F40)", function()
  local M, Feed = model()
  local w, h, past = 320, 160, 0
  for _, screen in ipairs({ { 3440, 1440 }, { 4267, 1200 }, { 5120, 1440 }, { 7680, 1440 } }) do
    local W, H = screen[1], screen[2]
    for _, grow in ipairs({ "UP", "DOWN" }) do
      for l = 0, W - w, 160 do
        for b = 0, H - h, 120 do
          local slot, x, y = M.PlaceFromRect(grow, l, b, l + w, b + h, W, H)
          local tag = W .. "x" .. H .. " " .. grow .. " " .. l .. "," .. b .. " -> " .. slot
          assertEqual(slot, nearestSlot(Feed, grow, l, b, l + w, b + h, W, H), tag .. " nearest")
          local _, ox, oy = M.SlotOffset(slot, x, y)
          local rl, rb, rr, rt = rectFor(slot, grow, ox, oy, w, h, W, H)
          assertNear(rl, l, tag .. " left"); assertNear(rb, b, tag .. " bottom")
          assertNear(rr, l + w, tag .. " right"); assertNear(rt, b + h, tag .. " top")
          -- The snapshot keeps the saved nudge, so the host's read-back lands there too.
          local L = M.Snapshot({ layout = { slot = slot, x = x, y = y, grow = grow } }).layout
          assertEqual(L.x, x, tag .. " saved x"); assertEqual(L.y, y, tag .. " saved y")
          if math.abs(x) > Feed.NUDGE_MAX then past = past + 1 end
        end
      end
    end
  end
  assertTrue(past > 0, "the sweep reaches drops NUDGE_MAX would have clamped")
end)

test("feed model: the 32:9 residual drop LibKa0s#120 named lands exactly from BOTTOM (F40)", function()
  -- 4267 x 1200 (32:9 at a 0.64 UI scale): BOTTOMRIGHT's rect moved 2600 units left. Through
  -- FeedModel 3 the nudge from BOTTOM clamped to -600, 46 units off the drop.
  local M, Feed = model()
  local W, H, I = 4267, 1200, Feed.SLOT_INSET
  local right = W - I - 2600
  local slot, x, y = M.PlaceFromRect("UP", right - 320, I, right, I + 48, W, H)
  assertEqual(slot, "BOTTOM")
  assertEqual(x, (right - 160) - W / 2); assertEqual(y, 0)
  assertTrue(x < -Feed.NUDGE_MAX, "past the sliders' range")
  local _, ox, oy = M.SlotOffset(slot, x, y)
  local l, b, r = rectFor(slot, "UP", ox, oy, 320, 48, W, H)
  assertEqual(l, right - 320); assertEqual(r, right); assertEqual(b, I)
end)

-- == heights and layout =======================================================================

test("feed model: RowHeight never goes under rowHeight, and sums the filled lines", function()
  local M = model()
  local layout = { rowHeight = 48, padding = 6 }
  assertEqual(M.RowHeight({ title = "x", lines = { {}, {}, {} } }, layout, 12, 10), 48, "the floor")
  -- 6*2 + 14 + 3 lines of 12 + sub 12 = 74
  local spec = { title = "x", sub = "s",
    lines = { { left = "a" }, { right = "b" }, { left = "", right = "" } } }
  assertEqual(M.RowHeight(spec, layout, 12, 10), 6 * 2 + 14 + 3 * 12, "two lines and the sub")
  spec.lines[3].left = "c"
  assertEqual(M.RowHeight(spec, layout, 12, 10), 6 * 2 + 14 + 4 * 12, "three lines and the sub")
  assertEqual(M.RowHeight(spec, { rowHeight = 100, padding = 6 }, 12, 10), 100, "a tall floor wins")
end)

test("feed model: Layout stacks mixed heights with the gap, newest at 0", function()
  local M = model()
  local entries = { { h = 48 }, { h = 74 }, { h = 50 } }
  local height = M.Layout(entries, { gap = 5 })
  assertEqual(entries[1].targetY, 0)
  assertEqual(entries[2].targetY, 53)
  assertEqual(entries[3].targetY, 53 + 74 + 5)
  assertEqual(height, 53 + 74 + 5 + 50)
  assertEqual(M.Layout({}, { gap = 5 }), 1, "an empty stack is 1 high")
end)

-- == the phase machine ========================================================================

local function motion(over)
  local M = model()
  local m = M.Snapshot({ motion = over or {} }).motion
  return M, m
end

test("feed model: the fade enter eases out over enterTime", function()
  local M, m = motion({ enter = "fade", enterTime = 0.25 })
  local e = { t = 0, h = 48 }
  local a, dx, dy, bar, done = M.Advance(e, m, 0.125, false)
  assertNear(a, 1 - 0.5 * 0.5, "half way is 0.75")
  assertEqual(dx, 0); assertEqual(dy, 0); assertEqual(bar, 1); assertFalse(done)
  assertEqual(e.phase, "enter")
end)

test("feed model: the four slides start a full width or height away, at full alpha", function()
  local M, m = motion({ enter = "left", enterTime = 0.2 })
  local cases = { left = { -300, 0 }, right = { 300, 0 }, up = { 0, 50 }, down = { 0, -50 } }
  for dir, want in pairs(cases) do
    m.enter = dir
    local e = { t = 0, h = 50 }
    local a, dx, dy = M.Advance(e, m, 0, false, 300)
    assertEqual(a, 1, dir .. " alpha")
    assertNear(dx, want[1], dir .. " dx"); assertNear(dy, want[2], dir .. " dy")
    -- Half way: (1 - k) of the distance, k = 0.75.
    local _, hx, hy = M.Advance(e, m, 0.1, false, 300)
    assertNear(hx, want[1] * 0.25, dir .. " dx half"); assertNear(hy, want[2] * 0.25, dir .. " dy half")
  end
end)

test("feed model: an enter of none is no enter at all", function()
  local M, m = motion({ enter = "none", enterTime = 1 })
  local e = { t = 0, h = 48 }
  local a, dx, dy, bar = M.Advance(e, m, 0, false)
  assertEqual(a, 1); assertEqual(dx, 0); assertEqual(dy, 0); assertEqual(bar, 1)
  assertEqual(e.phase, "hold")
end)

test("feed model: hold draws the exact bar, then the fade, then done", function()
  local M, m = motion({ enterTime = 0.25, hold = 4, fadeTime = 1 })
  local e = { t = 0.25, h = 48 }
  local a, _, _, bar = M.Advance(e, m, 1, false)
  assertEqual(a, 1); assertEqual(e.phase, "hold")
  assertNear(bar, 1 - (1.25 - 0.25) / 4, "bar = 1 - (t - enter) / hold")
  a, _, _, bar = M.Advance(e, m, 3.5, false)   -- t = 4.75, half the fade
  assertEqual(e.phase, "fade")
  assertNear(a, 0.5, "half faded"); assertEqual(bar, 0)
  local done
  a, _, _, _, done = M.Advance(e, m, 0.5, false)
  assertTrue(done, "past the fade"); assertEqual(a, 0)
  -- fadeTime 0 vanishes at the end of the hold.
  local M2, m2 = motion({ enterTime = 0, hold = 1, fadeTime = 0 })
  local e2 = { t = 0, h = 48 }
  local _, _, _, _, d2 = M2.Advance(e2, m2, 1, false)
  assertTrue(d2, "no fade, gone")
end)

test("feed model: a drop fades from the alpha it had over DROP_FADE, whatever pauses", function()
  local M, m = motion()
  local e = { t = 0, phase = "drop", a0 = 0.6, h = 48 }
  local a, _, _, bar, done = M.Advance(e, m, 0.1, true)
  assertNear(a, 0.6 * 0.5, "half the drop, from 0.6")
  assertEqual(bar, 0); assertFalse(done)
  _, _, _, _, done = M.Advance(e, m, 0.1, true)
  assertTrue(done, "released at DROP_FADE")
end)

test("feed model: a sticky entry stops at the end of its enter and draws no bar", function()
  local M, m = motion({ enterTime = 0.25, hold = 1, fadeTime = 1 })
  local e = { t = 0, sticky = true, h = 48 }
  local a, _, _, bar, done = M.Advance(e, m, 60, false)
  assertEqual(e.t, 0.25, "t clamped at enterTime")
  assertEqual(a, 1); assertNil(bar, "no bar"); assertFalse(done)
  assertEqual(e.phase, "hold")
end)

test("feed model: paused stops t, but not the pulse", function()
  local M, m = motion({ enterTime = 0.25, hold = 4 })
  local e = { t = 1, pulse = 0.6, h = 48 }
  M.Advance(e, m, 0.1, true)
  assertEqual(e.t, 1, "t held")
  assertNear(e.pulse, 0.5, "the pulse ran")
  M.Advance(e, m, 0.1, false)
  assertNear(e.t, 1.1, "t moves once unpaused")
  M.Advance(e, m, 5, true)
  assertEqual(e.pulse, 0, "the pulse never goes under 0")
end)

-- == merge and drain ==========================================================================

test("feed model: a merge inside the window restarts the hold without replaying the enter", function()
  local M, m = motion({ enterTime = 0.25, hold = 4, fadeTime = 1, mergeWindow = 3 })
  local e = { t = 4.6, phase = "fade", alpha = 0.3, payload = { n = 1 }, lastAt = 10, h = 48 }
  local seen
  local ok, err = M.Merge(e, { n = 2 }, "k", m, 12, function(old, new, key)
    seen = key
    return { n = old.n + new.n }
  end)
  assertTrue(ok); assertNil(err)
  assertEqual(seen, "k")
  assertEqual(e.payload.n, 3, "the reducer's answer")
  assertEqual(e.lastAt, 12)
  assertEqual(e.t, 0.25, "back to the start of the hold")
  assertEqual(e.phase, "hold"); assertEqual(e.alpha, 1, "a fading row snaps back")
  assertEqual(e.pulse, 0.6, "PULSE_TIME")
  -- While entering, the enter keeps running.
  local e2 = { t = 0.1, phase = "enter", payload = 1, lastAt = 0, h = 48 }
  M.Merge(e2, 2, nil, m, 1, nil)
  assertEqual(e2.t, 0.1, "the enter is kept"); assertEqual(e2.phase, "enter")
  assertEqual(e2.payload, 2, "no reducer: the newer payload replaces")
end)

test("feed model: no merge outside the window, with mergeWindow 0, or into a dropping entry", function()
  local M, m = motion({ mergeWindow = 3 })
  local e = { t = 1, phase = "hold", payload = 1, lastAt = 0, h = 48 }
  assertFalse(M.Merge(e, 2, "k", m, 3.5, nil), "outside the window")
  assertEqual(e.payload, 1)
  local drop = { t = 0, phase = "drop", payload = 1, lastAt = 0, h = 48 }
  assertFalse(M.Merge(drop, 2, "k", m, 0.5, nil), "a dropping entry never merges")
  local _, m0 = motion({ mergeWindow = 0 })
  assertFalse(M.Merge(e, 2, "k", m0, 0, nil), "a zero window never merges")
end)

test("feed model: a merge into a waiting entry takes only the payload and the time", function()
  local M, m = motion({ mergeWindow = 3 })
  local e = { phase = "wait", payload = 1, lastAt = 0 }
  assertTrue(M.Merge(e, 2, "k", m, 1, nil))
  assertEqual(e.payload, 2); assertEqual(e.lastAt, 1)
  assertNil(e.t, "no clock started"); assertNil(e.pulse, "no pulse")
end)

test("feed model: a raising reducer keeps the newer payload and hands back its error", function()
  local M, m = motion()
  local e = { t = 1, phase = "hold", payload = 1, lastAt = 0, h = 48 }
  local ok, err = M.Merge(e, 2, "k", m, 1, function() error("bad merge") end)
  assertTrue(ok)
  assertTrue(tostring(err):find("bad merge", 1, true) ~= nil, "the error")
  assertEqual(e.payload, 2)
end)

test("feed model: a reducer answering nil keeps the newer payload", function()
  local M, m = motion()
  local e = { t = 1, phase = "hold", payload = 1, lastAt = 0, h = 48 }
  local ok, err = M.Merge(e, 2, "k", m, 1, function() return nil end)
  assertTrue(ok); assertNil(err)
  assertEqual(e.payload, 2, "merge(old, new, key) or new")
end)

test("feed model: Drain presents only the newest n, oldest first, and frees the rest", function()
  local M = model()
  local waiting = { { key = 1 }, { key = 2 }, { key = 3 }, { key = 4 } }
  local present, freed = {}, {}
  assertEqual(M.Drain(waiting, 3, present, freed), 3)
  assertEqual(#waiting, 0, "emptied")
  assertEqual(present[1].key, 2); assertEqual(present[2].key, 3); assertEqual(present[3].key, 4)
  assertEqual(#freed, 1); assertEqual(freed[1].key, 1)
  local p2, f2 = {}, {}
  assertEqual(M.Drain({ { key = "a" } }, 5, p2, f2), 1, "fewer waiting than n")
  assertEqual(#f2, 0)
end)

-- == the exit (Loot History feedback round 2, F31) ============================================

test("feed model: exit defaults to fade over exitTime, which follows fadeTime", function()
  local M, Feed = model()
  local m = M.Snapshot({}).motion
  assertEqual(m.exit, "fade", "an untouched host keeps the fade")
  assertEqual(m.exitTime, Feed.FADE_TIME, "exitTime defaults to fadeTime")
  assertEqual(M.Snapshot({ motion = { fadeTime = 2.5 } }).motion.exitTime, 2.5, "it follows a host's fadeTime")
  local own = M.Snapshot({ motion = { fadeTime = 2.5, exitTime = 0.4 } }).motion
  assertEqual(own.exitTime, 0.4, "an exitTime of the host's own wins")
  assertEqual(own.fadeTime, 2.5, "fadeTime is still read")
  for _, bad in ipairs({ "sideways", 7, true }) do
    assertEqual(M.Snapshot({ motion = { exit = bad } }).motion.exit, "fade", "garbage exit is the fade")
  end
  assertEqual(M.Snapshot({ motion = { exitTime = -1 } }).motion.exitTime, Feed.FADE_TIME, "garbage exitTime")
  for _, dir in ipairs({ "left", "right", "up", "down" }) do
    assertEqual(M.Snapshot({ motion = { exit = dir } }).motion.exit, dir)
  end
  local none = M.Snapshot({ motion = { exit = "none", exitTime = 3 } }).motion
  assertEqual(none.exit, "none"); assertEqual(none.exitTime, 0, "none takes no time")
end)

test("feed model: the default exit is the old fade, frame for frame", function()
  local M, m = motion({ enterTime = 0.25, hold = 4, fadeTime = 1 })
  local e = { t = 4.25, h = 48 }
  for _, step in ipairs({ 0.1, 0.2, 0.3, 0.25 }) do
    local before = e.t
    local a, dx, dy, bar, done = M.Advance(e, m, step, false, 300)
    assertEqual(e.phase, "fade")
    assertNear(a, 1 - (before + step - 4.25) / 1, "alpha falls linearly over fadeTime")
    assertEqual(dx, 0); assertEqual(dy, 0); assertEqual(bar, 0); assertFalse(done)
  end
end)

test("feed model: each slide exit leaves toward its side by a width or a height, fading as it goes", function()
  local M, m = motion({ enterTime = 0, hold = 1, exitTime = 0.4 })
  local cases = { left = { -300, 0 }, right = { 300, 0 }, up = { 0, 50 }, down = { 0, -50 } }
  for dir, want in pairs(cases) do
    m.exit = dir
    local e = { t = 0, h = 50 }
    local a, dx, dy = M.Advance(e, m, 1, false, 300)   -- the hold's last instant: the exit's start
    assertEqual(e.phase, "fade", dir .. " is in its exit")
    assertEqual(a, 1, dir .. " starts opaque"); assertNear(dx, 0, dir); assertNear(dy, 0, dir)
    a, dx, dy = M.Advance(e, m, 0.2, false, 300)       -- half the exit: eased in, u * u
    assertNear(a, 0.5, dir .. " half faded")
    assertNear(dx, want[1] * 0.25, dir .. " dx half"); assertNear(dy, want[2] * 0.25, dir .. " dy half")
    a, dx, dy = M.Advance(e, m, 0.1, false, 300)
    assertNear(a, 0.25, dir .. " three quarters")
    assertNear(dx, want[1] * 0.5625, dir .. " dx"); assertNear(dy, want[2] * 0.5625, dir .. " dy")
    local _, _, _, _, done = M.Advance(e, m, 0.1, false, 300)
    assertTrue(done, dir .. " gone at exitTime")
  end
end)

test("feed model: exitTime, not fadeTime, times the exit; exit none ends at the hold's end", function()
  local M, m = motion({ enterTime = 0, hold = 1, fadeTime = 4, exitTime = 0.5 })
  local e = { t = 0, h = 48 }
  local a = M.Advance(e, m, 1.25, false)
  assertNear(a, 0.5, "half of the 0.5 s exit, not of the 4 s fadeTime")
  local _, _, _, _, done = M.Advance(e, m, 0.25, false)
  assertTrue(done)
  local M2, m2 = motion({ enterTime = 0, hold = 1, exit = "none", fadeTime = 4 })
  local e2 = { t = 0, h = 48 }
  local a2, _, _, _, d2 = M2.Advance(e2, m2, 0.99, false)
  assertEqual(a2, 1); assertFalse(d2, "holding")
  _, _, _, _, d2 = M2.Advance(e2, m2, 0.02, false)
  assertTrue(d2, "none: gone the moment the hold ends")
  -- An older shell's hand-built motion with no exit keys still runs the fade over fadeTime.
  local e3 = { t = 1.5, h = 48 }
  local a3 = M.Advance(e3, { enterTime = 0, hold = 1, fadeTime = 1 }, 0, false)
  assertNear(a3, 0.5, "no exitTime: fadeTime")
end)

test("feed model: a drop leaves the way the exit does, over DROP_FADE, from where the row stood", function()
  local M, m = motion({ exit = "right" })
  local e = { t = 0, phase = "drop", a0 = 0.8, h = 48, dx = -30, dy = 0 }
  local a, dx, dy, bar, done = M.Advance(e, m, 0.1, true, 300)
  assertNear(a, 0.4, "half the drop, from 0.8, whatever pauses")
  assertNear(dx, -30 + 300 * 0.25, "from its own offset, eased in toward the right")
  assertEqual(dy, 0); assertEqual(bar, 0); assertFalse(done)
  done = select(5, M.Advance(e, m, 0.1, true, 300))
  assertTrue(done, "released at DROP_FADE")
  -- The fade drop is the old one: offsets 0 whatever the row had.
  local Mf, mf = motion()
  local ef = { t = 0, phase = "drop", a0 = 1, h = 48, dx = -30, dy = 4 }
  local _, fx, fy = Mf.Advance(ef, mf, 0.1, true, 300)
  assertEqual(fx, 0); assertEqual(fy, 0)
  -- none: gone on the drop's first tick.
  local Mn, mn = motion({ exit = "none" })
  local _, _, _, _, dn = Mn.Advance({ t = 0, phase = "drop", a0 = 1, h = 48 }, mn, 0.01, false, 300)
  assertTrue(dn, "none drops at once")
end)
