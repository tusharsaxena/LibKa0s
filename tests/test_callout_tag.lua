-- tests/test_callout_tag.lua — LibKa0s-Callout-1.0 minor 8's tag line (LG-10, G-16 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/).
--
-- preview-mode (WowAddonStandards v2.129.0) has a test or simulated call-out carry the mode's tag in
-- its own text rather than a strip. `Show(what, { tag })`, `Countdown{ tag }` and a custom entry's
-- `tag` draw it as a smaller second line under the word, on the content frame the animations play
-- on, and the voice still says the stock line. The bench is tests/fixture_callout.lua; the tag line
-- is the content frame's ARTWORK FontString (the word is its OVERLAY one, the halo its BACKGROUND).

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_callout.lua")
local newCallout, parts, frameAt = F.newCallout, F.parts, F.frameAt

--- The tag line: the content frame's ARTWORK FontString, or nil (minor 7 builds none).
local function tagLine(c)
  local _, _, _, content = parts(c)
  if not content then return nil end
  for _, r in ipairs({ content:GetRegions() }) do
    if r.GetDrawLayer and r:GetDrawLayer() == "ARTWORK" then return r end
  end
  return nil
end

local function tagShown(c)
  local line = tagLine(c)
  if not (line and line:IsShown()) then return nil end
  return line:GetText()
end

local function lastFile(m)
  local f = m.__files[#m.__files]
  return f and f.file or ""
end

test("callout tag: the tag line ships in minor 8; the major loads at minor 9", function()
  local _, _, _, _, Callout = newCallout()
  assertEqual(Callout.MINOR, 9)
  assertEqual(Callout.MODULES.Callout, 9)
end)

test("callout tag: Show(key, { tag }) draws the tag under the word and keeps the stock voice line", function()
  local c, m = newCallout()
  assertTrue(c:Show("NEW_BEST", { tag = "TEST" }))
  local _, text = parts(c)
  assertEqual(text:GetText(), "NEW BEST", "the word is the stock text, untouched")
  assertEqual(tagShown(c), "TEST", "the tag line reads the tag and is shown")
  assertTrue(lastFile(m):find("new_best.ogg", 1, true) ~= nil, "the pack line is still new_best; got: " .. lastFile(m))
  local line = tagLine(c)
  local point = { line:GetPoint(1) }
  assertEqual(point[1], "TOP", "the tag hangs under the word")
  assertEqual(point[2], text, "anchored on the word")
  assertEqual(point[3], "BOTTOM")
end)

test("callout tag: the tag is drawn in the word's kind color, smaller than the word", function()
  local c = newCallout()
  c:Show("MOVE", { tag = "SIM" })
  local _, text = parts(c)
  local line = tagLine(c)
  local r, g, b = text:GetTextColor()
  local tr, tg, tb = line:GetTextColor()
  assertEqual(("%.2f %.2f %.2f"):format(tr, tg, tb), ("%.2f %.2f %.2f"):format(r, g, b))
  local _, wordSize = text:GetFont()
  local _, tagSize = line:GetFont()
  assertTrue(type(tagSize) == "number" and tagSize < wordSize, "the tag is smaller; got " .. tostring(tagSize))
end)

test("callout tag: a following Show with no tag hides the tag line", function()
  local c = newCallout()
  c:Show("NEW_BEST", { tag = "TEST" })
  assertTrue(c:Show("GO"))
  assertNil(tagShown(c), "no tag, no tag line")
  assertNil(c:Stats().tag)
end)

test("callout tag: Countdown{ tag } carries the tag on every number and on the finish", function()
  local c, m = newCallout()
  m.__now = 0
  assertTrue(c:Countdown({ endsAt = 3, from = 3, tag = "SIM" }))
  assertEqual(c:Stats().text, "3")
  assertEqual(tagShown(c), "SIM", "3 carries it")
  frameAt(m, 1)
  assertEqual(c:Stats().text, "2")
  assertEqual(tagShown(c), "SIM", "2 carries it")
  frameAt(m, 2)
  assertEqual(tagShown(c), "SIM", "1 carries it")
  frameAt(m, 3)
  assertEqual(c:Stats().key, "GO")
  assertEqual(tagShown(c), "SIM", "the closing word carries it")
  assertEqual(c:Stats().tag, "SIM")
end)

test("callout tag: a countdown without a tag draws none", function()
  local c, m = newCallout()
  m.__now = 0
  c:Countdown({ endsAt = 2, from = 2 })
  assertNil(tagShown(c))
  frameAt(m, 2)
  assertNil(tagShown(c))
end)

test("callout tag: a non-string or empty tag is ignored", function()
  local c = newCallout()
  assertTrue(c:Show("GO", { tag = 42 }))
  assertNil(tagShown(c))
  assertNil(c:Stats().tag)
  assertTrue(c:Show("GO", { tag = "" }))
  assertNil(tagShown(c))
  assertTrue(c:Show({ text = "Custom", tag = { "x" } }))
  assertNil(tagShown(c))
end)

test("callout tag: a custom entry's own tag is drawn, and opts.tag overrides it", function()
  local c = newCallout()
  assertTrue(c:Show({ text = "Boss in 5", kind = "warn", tag = "TEST" }))
  assertEqual(tagShown(c), "TEST")
  assertEqual(c:Stats().tag, "TEST")
  assertTrue(c:Show({ text = "Boss in 5", kind = "warn", tag = "TEST" }, { tag = "SIM" }))
  assertEqual(tagShown(c), "SIM")
end)

test("callout tag: Stats().tag reflects the current entry, and Hide and the fade clear it", function()
  local c, m = newCallout()
  assertNil(c:Stats().tag)
  c:Show("STOP", { tag = "TEST" })
  assertEqual(c:Stats().tag, "TEST")
  c:Hide()
  assertNil(c:Stats().tag)
  assertNil(tagShown(c), "Hide clears the tag line")
  c:Show("STOP", { tag = "TEST" })
  frameAt(m, 5)
  local fade = rawget(parts(c), "__groups")[1]
  fade:__finish()
  assertFalse(parts(c):IsShown())
  assertNil(tagShown(c), "the end of the fade clears it")
  assertNil(c:Stats().tag)
end)

test("callout tag: the unlocked sample draws no tag", function()
  local c = newCallout()
  c:Show("GO", { tag = "TEST" })
  c:SetLocked(false)
  assertEqual(c:Stats().key, "READY")
  assertNil(tagShown(c))
end)
