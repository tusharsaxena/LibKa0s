-- tests/test_waypoint_arrow_sample_strip.lua — LibKa0s-WaypointArrow-1.0 minor 4: the sample's own
-- TestStrip (LG-11, G-20 of Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/).
--
-- preview-mode's *Where the strip sits* has every HUD display drawing test data carry a docked
-- TestStrip (anti-pattern #97). With the descriptor's `sampleStrip` set, ShowSample docks one on the
-- arrow's frame (`kind = "test"`, `dock = "hud"`, `target` the frame) and the library hides it at every
-- moment the sample ends: HideSample, Suspend and a take-down with no sample. The Widgets major is a
-- stand-in recording each TestStrip call and answering a plain frame parented to the arrow's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_waypoint_arrow.lua")

local TARGET = { mapID = 1, x = 10, y = 10, label = "Master Smith" }

--- An arrow with a Widgets stand-in carrying TestStrip (unless `noWidgets`): answers the arrow, the
--- mocks, the major and the record (`strips`, each `{ parent, opts, frame }`).
local function stripArrow(d, noWidgets)
  local rec = { strips = {} }
  local a, m, Arrow = F.newArrow(d, function(mm)
    if noWidgets then return end
    local W = mm.LibStub:NewLibrary("LibKa0s-Widgets-1.0", 1)
    function W.TestStrip(parent, opts)
      local s = mm.CreateFrame("Frame", nil, parent)
      s:Hide()   -- born hidden, as the real one is
      rec.strips[#rec.strips + 1] = { parent = parent, opts = opts, frame = s }
      return s
    end
  end)
  return a, m, Arrow, rec
end

local function stripShown(rec)
  local s = rec.strips[1]
  return s ~= nil and s.frame:IsShown() == true
end

test("arrow strip: the sample strip ships in minor 4; the major loads at minor 6", function()
  local _, _, Arrow = stripArrow()
  assertEqual(Arrow.MINOR, 6)
  assertEqual(Arrow.MODULES.WaypointArrow, 6)
  assertEqual(Arrow.STRINGS.SAMPLE_STRIP, "Test mode: the waypoint arrow shows a sample")
end)

test("arrow strip: with sampleStrip unset, ShowSample builds no strip (existing hosts unchanged)", function()
  local a, _, _, rec = stripArrow()
  assertTrue(a:ShowSample())
  assertEqual(#rec.strips, 0)
  assertNil(a:SampleStrip())
  assertFalse(a:Stats().sampleStrip)
end)

test("arrow strip: sampleStrip = true docks one hud test strip on the frame, with the default text", function()
  local a, _, _, rec = stripArrow({ sampleStrip = true, skin = "TestAddon" })
  assertTrue(a:ShowSample())
  assertEqual(#rec.strips, 1)
  local s = rec.strips[1]
  assertEqual(s.parent, a:Frame(), "parented to the arrow's frame")
  assertEqual(s.opts.kind, "test")
  assertEqual(s.opts.dock, "hud")
  assertEqual(s.opts.target, a:Frame())
  assertEqual(s.opts.owner, "TestAddon", "in the host's skin")
  assertEqual(s.opts.text, "Test mode: the waypoint arrow shows a sample")
  assertTrue(stripShown(rec), "shown with the sample")
  assertEqual(a:SampleStrip(), s.frame)
  assertTrue(a:Stats().sampleStrip)
  assertTrue(a:ShowSample())
  assertEqual(#rec.strips, 1, "a repeat ShowSample reuses it")
  assertTrue(stripShown(rec))
end)

test("arrow strip: a string is the strip's text, and d.strings.SAMPLE_STRIP wins over the default", function()
  local a, _, _, rec = stripArrow({ sampleStrip = "Sample arrow" })
  a:ShowSample()
  assertEqual(rec.strips[1].opts.text, "Sample arrow")
  local b, _, _, rec2 = stripArrow({ sampleStrip = true, strings = { SAMPLE_STRIP = "Localized line" } })
  b:ShowSample()
  assertEqual(rec2.strips[1].opts.text, "Localized line")
end)

test("arrow strip: a table passes text and icon through; without text it falls back", function()
  local a, _, _, rec = stripArrow({ sampleStrip = { text = "Own line", icon = "Interface\\Icons\\info" } })
  a:ShowSample()
  assertEqual(rec.strips[1].opts.text, "Own line")
  assertEqual(rec.strips[1].opts.icon, "Interface\\Icons\\info")
  local b, _, _, rec2 = stripArrow({ sampleStrip = { icon = 42 } })
  b:ShowSample()
  assertEqual(rec2.strips[1].opts.text, "Test mode: the waypoint arrow shows a sample")
  assertEqual(rec2.strips[1].opts.icon, 42)
end)

test("arrow strip: HideSample with a waiting target hides the strip and keeps the arrow shown", function()
  local a, m, _, rec = stripArrow({ sampleStrip = true })
  m.__player = { 0, 0, 0 }
  m.__facing = 0
  a:SetTarget(TARGET)
  a:ShowSample()
  assertTrue(stripShown(rec))
  a:HideSample()
  assertFalse(stripShown(rec), "never over a real target")
  assertTrue(a:IsShown(), "the arrow points at the waiting target")
  assertFalse(a:Stats().sampleStrip)
end)

test("arrow strip: HideSample with no target hides the strip and the arrow", function()
  local a, _, _, rec = stripArrow({ sampleStrip = true })
  a:ShowSample()
  a:HideSample()
  assertFalse(stripShown(rec))
  assertFalse(a:IsShown())
end)

test("arrow strip: Suspend hides the strip, and a later sample shows it again", function()
  local a, _, _, rec = stripArrow({ sampleStrip = true })
  a:ShowSample()
  a:Suspend()
  assertFalse(stripShown(rec))
  assertFalse(a:Stats().sampleStrip)
  a:Resume()
  a:ShowSample()
  assertTrue(stripShown(rec))
  assertEqual(#rec.strips, 1)
end)

test("arrow strip: no Widgets major is no strip and no error; ShowSample still answers true", function()
  local a, m = stripArrow({ sampleStrip = true }, true)
  assertTrue(a:ShowSample())
  assertNil(a:SampleStrip())
  assertFalse(a:Stats().sampleStrip)
  assertEqual(#m.__errors, 0)
end)
