-- tests/test_core_pixel_size.lua -- LibKa0s-Core-1.0's public pixel size: `PixelSize(frame[, n])`,
-- CorePixel minor 2 (LibKa0s#117, LK-117 of Ka0sAddonsCommonTasks docs/2026-11-30-LIBKA0S_ISSUES_112_125).
--
-- THE GAP. Core had no public pixel-size read, so Ka0s Loot History's tooltip separator and Item
-- Search reached through LibStub for the double-underscore `__PixelSize`, an internal. CorePixel
-- minor 2 publishes the same function as `PixelSize` and keeps `__PixelSize` as an alias of it, so
-- every reader of the old name (Widgets, the Skin major, those hosts) answers exactly as before.
--
-- Every case runs where a pixel is not a UI unit: PixelUtil's factor 0.75 over an effective scale of
-- 1.5, so one physical pixel is 0.5 UI units.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local F = dofile("tests/fixture_skin_paint.lua")

--- Core and CorePixel alone, PixelUtil's factor 0.75, and one frame at effective scale 1.5.
--- Answers m, Core, the frame.
local function env()
  local m = F.env({ files = { "Core", "CorePixel" } })
  m.PixelUtil = { GetPixelToUIUnitFactor = function() return 0.75 end }
  local frame = m.CreateFrame("Frame", nil, m.UIParent)
  rawset(frame, "GetEffectiveScale", function() return 1.5 end)
  return m, m.LibStub("LibKa0s-Core-1.0"), frame
end

test("core pixel size: PixelSize is public and __PixelSize is the same function", function()
  -- red under: CorePixel minor 1, which had `__PixelSize` alone.
  local _, core = env()
  assertEqual(type(core.PixelSize), "function", "Core answers a public PixelSize")
  assertTrue(core.__PixelSize == core.PixelSize, "__PixelSize stays, as an alias of PixelSize")
  assertTrue(core.MODULES.CorePixel >= 2, "CorePixel minor 2 or later (minor 3 pins itself in test_core_pixel_watch)")
end)

test("core pixel size: n physical pixels in the frame's UI units, 1 by default", function()
  local _, core, frame = env()
  assertEqual(core.PixelSize(frame), 0.5, "one pixel is 0.75 / 1.5 UI units")
  assertEqual(core.PixelSize(frame, 3), 1.5, "three pixels are three times that")
  assertEqual(core.PixelSize(frame, 2), core.__PixelSize(frame, 2), "the alias answers the same value")
end)

test("core pixel size: a colon call answers what a dot call does", function()
  local _, core, frame = env()
  assertEqual(core:PixelSize(frame), 0.5, "Core:PixelSize(frame) is Core.PixelSize(frame)")
  assertEqual(core:PixelSize(frame, 4), 2, "Core:PixelSize(frame, 4) is Core.PixelSize(frame, 4)")
end)

test("core pixel size: n itself where the client or the frame cannot say", function()
  local m, core, frame = env()
  assertEqual(core.PixelSize(nil, 2), 2, "no frame: n as given")
  assertEqual(core.PixelSize({}, 2), 2, "not a frame: n as given")
  rawset(frame, "GetEffectiveScale", function() return 0 end)
  assertEqual(core.PixelSize(frame, 2), 2, "a scale of 0: n as given")
  rawset(frame, "GetEffectiveScale", function() return 1.5 end)
  m.PixelUtil = nil
  assertEqual(core.PixelSize(frame), 1, "no PixelUtil: one UI unit")
  assertEqual(core.PixelSize(frame, "x"), 1, "a non-number n is 1")
end)
