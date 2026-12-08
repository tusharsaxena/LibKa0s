-- tests/test_skin_escape.lua — LibKa0s-Skin-1.0's `Escape(token, text, owner)` and the facade's
-- `S.Escape(token, text)` (Skin minor 19, LIB-TC-35 of Ka0sAddonsCommonTasks
-- docs/2026-12-08-COLLECTION_SWEEP/, from Ka0s TradeCraft's review F-008): `text` wrapped in a color
-- token's inline escape, as the skin draws the token now. Ported from TradeCraft's NS.SkinEscape
-- (core/SkinSetup.lua), whose behavior these cases pin: each channel clamped to [0, 1] and rounded,
-- alpha dropped, the text written with tostring, and the text alone for a token the skin leaves alone.
--
-- red under: Skin minor 19 before LIB-TC-35 (no Escape member, no facade entry)

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER, OTHER = "TradeCraft", "ItemSearch"

local function register(Skin, owner, toks)
  return Skin:RegisterOwner(owner, {
    get = function() return "ka0s", "ka0s" end,
    log = function() end,
    tokens = toks,
  })
end

local TOKENS = {
  ["tc.hot"] = { default = { 1.2, -0.1, 0.784, 1 } },
  ["tc.half"] = { default = { 0.5, 0.5, 0.5, 0.25 } },
  ["tc.gold"] = { default = { 1, 0.82, 0, 1 } },
}

test("skin escape: the member and the facade entry exist", function()
  local _, Skin = F.env()
  assertEqual(type(Skin.Escape), "function", "LibKa0s-Skin-1.0 publishes Escape")
  local S = register(Skin, OWNER, TOKENS)
  assertEqual(type(S.Escape), "function", "the owner's facade carries Escape")
end)

test("skin escape: a channel past 1 is ff, below 0 is 00, and each rounds to the nearest step", function()
  local _, Skin = F.env()
  register(Skin, OWNER, TOKENS)
  assertEqual(Skin:Escape("tc.hot", "x", OWNER), "|cffff00c8x|r", "1.2 -> ff, -0.1 -> 00, 0.784 -> c8")
  assertEqual(Skin:Escape("tc.gold", "Gold", OWNER), "|cffffd100Gold|r", "0.82 rounds to d1")
end)

test("skin escape: alpha is dropped and a number is written as text", function()
  local _, Skin = F.env()
  register(Skin, OWNER, TOKENS)
  assertEqual(Skin:Escape("tc.half", 3, OWNER), "|cff8080803|r", "alpha 0.25 dropped; 3 written as text")
end)

test("skin escape: a token the skin leaves alone answers the text alone, through tostring", function()
  local _, Skin = F.env()
  register(Skin, OWNER, TOKENS)
  assertEqual(Skin:Escape("tc.none", "plain", OWNER), "plain", "an unknown token")
  assertEqual(Skin:Escape("font.body", 7, OWNER), "7", "a token that is not a color")
  assertEqual(Skin:Escape("tc.none", nil, OWNER), "nil", "tostring of nil, as the port wrote it")
end)

test("skin escape: the facade binds the owner, a dot call works, and one owner's token stays its own", function()
  local _, Skin = F.env()
  local S = register(Skin, OWNER, TOKENS)
  register(Skin, OTHER, {})
  assertEqual(S.Escape("tc.hot", "x"), "|cffff00c8x|r", "the facade")
  assertEqual(Skin.Escape("tc.hot", "x", OWNER), "|cffff00c8x|r", "a dot call")
  assertEqual(Skin:Escape("tc.hot", "x", OTHER), "x", "another owner has no tc.hot")
  local r, g, b = Skin:Color(OTHER, "text.accent")
  assertTrue(r ~= nil, "a library token resolves for any owner")
  local want = ("|cff%02x%02x%02xy|r"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5),
    math.floor(b * 255 + 0.5))
  assertEqual(Skin:Escape("text.accent", "y", OTHER), want, "a library token, as the skin draws it now")
end)

test("skin escape: it follows a skin switch, so a caller that caches the string rebuilds it", function()
  local _, Skin = F.env()
  register(Skin, OTHER, {})
  local before = Skin:Escape("text.accent", "z", OTHER)
  Skin:SetChoice(OTHER, "ka0s", "obsidian")
  local r, g, b = Skin:Color(OTHER, "text.accent")
  local want = ("|cff%02x%02x%02xz|r"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5),
    math.floor(b * 255 + 0.5))
  assertEqual(Skin:Escape("text.accent", "z", OTHER), want, "obsidian's accent")
  assertTrue(before ~= want, "the two skins draw text.accent differently")
end)
