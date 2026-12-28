-- tests/test_callout_coverage.lua — LibKa0s-Callout-1.0 minor 9 and CalloutSettings minor 8: the three
-- settings the owner ruled in on 2026-12-24 (settings coverage SC-4, SC-5 and SC-6 of
-- docs/settings-coverage/2026-12-24/, item PIL-BLD-LK of Ka0sAddonsCommonTasks
-- docs/2026-12-24-SETTINGS_RELEASE/).
--
-- `alpha` (the call-out's opacity at its peak, 0.1 to 1, default 1), `tagScale` (the tag line's size
-- over the word's, 0.2 to 1, default 0.45, the old TAG_SCALE) and `fade` (the end fade's seconds, 0 to
-- 2, default 0.25, the old FADE; 0 hides at the hold's end). Each default draws exactly what minor 8
-- drew (options-ui-§26), which the first cases pin. The bench is tests/fixture_callout.lua: the frame's
-- first AnimationGroup is the end fade, its one Alpha animation recording its from and duration.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil

local F = dofile("tests/fixture_callout.lua")
local newCallout, parts, frameAt = F.newCallout, F.parts, F.frameAt

local function near(a, b, msg)
  assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (msg or "") .. ": got " .. tostring(a) .. ", want " .. b)
end

--- The end fade: the frame's own (first) AnimationGroup and its Alpha animation.
local function fadeOf(c)
  local g = rawget(parts(c), "__groups")[1]
  return g, g.__anims[1]
end

--- The tag line: the content frame's ARTWORK FontString.
local function tagLine(c)
  local _, _, _, content = parts(c)
  for _, r in ipairs({ content:GetRegions() }) do
    if r.GetDrawLayer and r:GetDrawLayer() == "ARTWORK" then return r end
  end
  return nil
end

local function rowsByKey(rows)
  local out = {}
  for _, r in ipairs(rows) do out[r.key] = r end
  return out
end

-- ── the version ──────────────────────────────────────────────────────────────────────────────

test("callout coverage: Callout is at minor 9 and CalloutSettings at minor 9", function()
  local _, _, _, _, Callout = newCallout()
  assertEqual(Callout.MINOR, 9)
  assertEqual(Callout.MODULES.Callout, 9)
  assertEqual(Callout.MODULES.CalloutSettings, 9)
end)

test("callout coverage: the three defaults are minor 8's literals", function()
  local _, _, _, _, Callout = newCallout()
  -- red under: minor 8 (no such defaults)
  assertEqual(Callout.DEFAULTS.alpha, 1)
  assertEqual(Callout.DEFAULTS.tagScale, 0.45)
  assertEqual(Callout.DEFAULTS.fade, 0.25)
  for _, key in ipairs({ "alpha", "tagScale", "fade" }) do
    local listed = false
    for _, k in ipairs(Callout.SETTINGS) do listed = listed or k == key end
    assertTrue(listed, key .. " is a setting")
  end
end)

-- ── SC-4: opacity ────────────────────────────────────────────────────────────────────────────

test("callout coverage: with nothing stored the call-out shows at full opacity and fades from 1", function()
  local c, m = newCallout()
  c:Show("MOVE")
  assertEqual(parts(c):GetAlpha(), 1, "today's draw")
  frameAt(m, 1.5)
  local g, a = fadeOf(c)
  assertEqual(g.__plays, 1, "the fade starts at the hold")
  assertEqual(a.__fromAlpha, 1)
  assertEqual(a.__toAlpha, 0)
end)

test("callout coverage: a stored opacity shows at it, and the end fade runs from it to 0", function()
  local c, m, db = newCallout()
  db.alpha = 0.6
  c:Show("MOVE")
  near(parts(c):GetAlpha(), 0.6, "the call-out's opacity")
  frameAt(m, 1.5)
  local g, a = fadeOf(c)
  assertEqual(g.__plays, 1)
  -- red under: the fade still built from 1 (it would jump up before fading)
  near(a.__fromAlpha, 0.6, "the fade starts where the call-out stands")
  assertEqual(a.__toAlpha, 0)
  g:__finish()
  assertFalse(parts(c):IsShown(), "faded out and hidden")
end)

test("callout coverage: an opacity below 10% or above 100% reads as the default", function()
  local c, _, db = newCallout()
  db.alpha = 0.05
  assertEqual(c:Get("alpha"), 1)
  assertFalse(c:Set("alpha", 0.05), "Set refuses it")
  assertFalse(c:Set("alpha", 1.5))
  assertEqual(db.alpha, 0.05, "and stores nothing")
  assertTrue(c:Set("alpha", 0.1), "10% is the floor, inside the range")
  assertEqual(db.alpha, 0.1)
end)

test("callout coverage: an opacity change reaches a shown call-out at once", function()
  local c = newCallout()
  c:Show("MOVE")
  assertTrue(c:Set("alpha", 0.5))
  -- red under: Apply leaving the shown frame's alpha alone
  near(parts(c):GetAlpha(), 0.5, "live apply")
end)

test("callout coverage: the unlocked sample shows at the stored opacity", function()
  local c, _, db = newCallout()
  db.alpha = 0.4
  c:SetLocked(false)
  near(parts(c):GetAlpha(), 0.4)
end)

-- ── SC-5: the tag line's size ────────────────────────────────────────────────────────────────

test("callout coverage: with nothing stored the tag line is 0.45 of the word, rounded", function()
  local c = newCallout()
  c:Show("NEW_BEST", { tag = "TEST" })
  local _, tagSize = tagLine(c):GetFont()
  assertEqual(tagSize, math.floor(96 * 0.45 + 0.5), "minor 8's size at the default 96")
end)

test("callout coverage: a stored tag line size draws the tag at that share of the word", function()
  local c, _, db = newCallout()
  db.tagScale = 0.8
  db.size = 100
  c:Show("NEW_BEST", { tag = "TEST" })
  local _, tagSize = tagLine(c):GetFont()
  -- red under: TAG_SCALE still read (45 at size 100)
  assertEqual(tagSize, 80)
  assertTrue(c:Set("tagScale", 0.2))
  _, tagSize = tagLine(c):GetFont()
  assertEqual(tagSize, 20, "and a write reaches it at once")
  assertFalse(c:Set("tagScale", 0.1), "under 20% is refused")
end)

-- ── SC-6: the fade-out duration ──────────────────────────────────────────────────────────────

test("callout coverage: with nothing stored the end fade takes 0.25 seconds", function()
  local c, m = newCallout()
  c:Show("GO")
  frameAt(m, 1.5)
  local _, a = fadeOf(c)
  near(a.__duration, 0.25, "minor 8's FADE")
end)

test("callout coverage: a stored fade-out duration is the end fade's length", function()
  local c, m, db = newCallout()
  db.fade = 1
  c:Show("GO")
  frameAt(m, 1.5)
  local g, a = fadeOf(c)
  assertEqual(g.__plays, 1)
  -- red under: FADE still read
  near(a.__duration, 1, "the fade lingers")
  assertFalse(c:Set("fade", 2.5), "over 2 seconds is refused")
end)

test("callout coverage: a fade-out of 0 hides the call-out at the hold's end, with no fade", function()
  local c, m, db = newCallout()
  db.fade = 0
  c:Show("GO")
  assertTrue(parts(c):IsShown())
  frameAt(m, 1.5)
  local g = fadeOf(c)
  -- red under: a zero-length fade played (the client would still run a frame of it)
  assertEqual(g.__plays, 0, "nothing fades")
  assertFalse(parts(c):IsShown(), "hidden at once")
  assertNil(c:Stats().text, "and the call-out is done")
end)

test("callout coverage: Look answers the three settings", function()
  local c, _, db = newCallout()
  db.alpha, db.tagScale, db.fade = 0.7, 0.5, 1.5
  local look = c:Look()
  assertEqual(look.alpha, 0.7)
  assertEqual(look.tagScale, 0.5)
  assertEqual(look.fade, 1.5)
end)

-- ── the rows ─────────────────────────────────────────────────────────────────────────────────

test("callout coverage: the three rows carry their bounds, step, readout and default sentence", function()
  local c = newCallout()
  local by = rowsByKey(c:SettingsRows())
  local want = {
    alpha = { 0.1, 1, 0.05, true, "Opacity", "Default: 100%." },
    tagScale = { 0.2, 1, 0.05, true, "Tag line scale", "Default: 45%." },   -- options-ui-§33 (PBR-LK-5)
    fade = { 0, 2, 0.05, nil, "Fade-out duration (seconds, 0 = no fade)", "Default: 0.25 seconds." },
  }
  for key, w in pairs(want) do
    local r = by[key]
    assertTrue(r ~= nil, key .. " has a row")
    assertEqual(r.type, "number", key .. " is a slider")
    assertEqual(r.min .. "," .. r.max .. "," .. r.step, w[1] .. "," .. w[2] .. "," .. w[3], key .. "'s bounds")
    assertEqual(r.isPercent, w[4], key .. "'s readout")
    assertEqual(r.label, w[5], key .. "'s label")
    -- From minor 9 the sentence is the Options major's, read at the hover; the text is the same.
    local shown = T.options.__withDefault(r, r.tooltip)
    assertEqual(shown:sub(-#w[6]), w[6], key .. "'s tooltip ends with its default")
  end
  -- options-ui-§33's Scale pattern: the tooltip opens 'Scales <the object>.'
  assertEqual(by.tagScale.tooltip:sub(1, #"Scales the smaller line"), "Scales the smaller line", "tagScale's tooltip pattern")
end)

test("callout coverage: Look's main section is 12 rows, Opacity and Tag line scale after Size, Fade-out after Hold", function()
  local c = newCallout()
  local keys = {}
  for _, r in ipairs(c:SettingsRows()) do
    if r.tab == "look" and r.subgroup == nil then keys[#keys + 1] = r.key end
  end
  -- red under: minor 7's nine rows
  assertEqual(table.concat(keys, ","), "font,size,alpha,tagScale,outline,shadow,fontShadowFromSkin,shadowX,"
    .. "shadowY,anim,hold,fade")
  assertEqual(#keys, 12, "at options-ui-§34's ceiling, so no split (06_PLAN.md)")
  local by = rowsByKey(c:SettingsRows())
  assertTrue(by.alpha.startsLine, "Opacity opens its own line")
  assertTrue(by.fade.startsLine, "Fade-out opens its own line")
end)

test("callout coverage: the schema rows default to minor 8's values and validate the ranges", function()
  local c = newCallout()
  local by = rowsByKey(c:SchemaRows("co"))
  assertEqual(by.alpha.default, 1)
  assertEqual(by.tagScale.default, 0.45)
  assertEqual(by.fade.default, 0.25)
  assertEqual(by.fade.path, "co.fade")
  assertTrue(by.alpha.validate(0.5))
  assertFalse(by.alpha.validate(0))
  assertTrue(by.fade.validate(0), "0 is no fade, inside the range")
  assertFalse(by.tagScale.validate(1.2))
end)
