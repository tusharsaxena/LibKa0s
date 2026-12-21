-- tests/test_skin_font_role.lua -- S.Font's role argument (SkinPaintExtras minor 20, SkinEUI minor 6;
-- LibKa0s#143 item 2, IR-LK-143 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, the
-- owner's ruling on #143).
--
-- No skin call gave a string the title role's face and size without the title color: S.Font painted
-- the body face, and S.Text(fs, "title") paints the title color too. Drop Watcher's folded mode word,
-- painted with S.Font, came out a point smaller than its title and in the lighter weight under a skin
-- whose title face or size differs from its body. `S.Font(fs, role[, r, g, b])` takes the role as a
-- string in the color's place: "title" or "body" (any other string draws as "body"), the color after
-- it when one is given, and a skin switch replays it.
--
-- Every case runs on a fresh environment (tests/fixture_skin_paint.lua).

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "FontRoleHost"
local LSM = { ["font:Ka0s Prototype"] = "Fonts\\Prototype.ttf",
              ["font:Ka0s Open Sans Semibold"] = "Fonts\\OpenSansSemibold.ttf",
              ["font:Ka0s Open Sans Bold"] = "Fonts\\OpenSansBold.ttf" }

--- A font string at the stock 12 point, with a known color, painted nowhere yet.
local function fontString(m)
  local fs = m.CreateFrame("Frame"):CreateFontString()
  fs:SetFont("Fonts\\FRIZQT__.TTF", 12, "")
  fs:SetTextColor(0.1, 0.2, 0.3, 1)
  return fs
end

--- The face and size `fs` draws with now (its font object's, as P.font sets one).
local function face(fs)
  local obj = fs:GetFontObject()
  local f = obj and obj.font or { fs:GetFont() }
  return f[1], f[2]
end

local function rgb(fs)
  local r, g, b = fs:GetTextColor()
  return ("%.2f,%.2f,%.2f"):format(r, g, b)
end

test("skin font role: S.Font(fs, \"title\") draws the title role's face and size, and keeps the color", function()
  -- red under: SkinPaintExtras minor 20 before IR-LK-143, which read the string as a red channel
  -- and painted the body face (Semibold under Azeroth, where its title is Bold, at the body's size)
  local m, Skin = F.env({ lsm = LSM })
  local S = F.owner(Skin, OWNER, "azeroth")
  local fs, body = fontString(m), fontString(m)
  S.Font(fs, "title")
  S.Font(body)
  local path, size = face(fs)
  assertEqual(path, "Fonts\\OpenSansBold.ttf", "the title face")
  local bpath, bsize = face(body)
  assertEqual(bpath, "Fonts\\OpenSansSemibold.ttf", "a bare Font is still the body face")
  local want = Skin:Token(OWNER, "font.titleSize") / Skin:ResolveSkin(Skin.DEFAULT)["font.titleSize"]
  assertEqual(("%.3f"):format(size), ("%.3f"):format(12 * want), "the title size, scaled from the string's own 12")
  assertTrue(size ~= bsize, "not the body's")
  assertEqual(rgb(fs), "0.10,0.20,0.30", "no color: the string keeps its own")
end)

test("skin font role: a color after the role is painted, and an unknown role draws the body", function()
  local m, Skin = F.env({ lsm = LSM })
  local S = F.owner(Skin, OWNER, "azeroth")
  local fs, odd = fontString(m), fontString(m)
  S.Font(fs, "title", 1, 0.5, 0)
  assertEqual(rgb(fs), "1.00,0.50,0.00")
  assertEqual((face(fs)), "Fonts\\OpenSansBold.ttf")
  S.Font(odd, "heading")
  assertEqual((face(odd)), "Fonts\\OpenSansSemibold.ttf", "only title and body are roles here")
  assertEqual(rgb(odd), "0.10,0.20,0.30")
  S.Font(odd, "body", 0, 1, 0)
  assertEqual(rgb(odd), "0.00,1.00,0.00", "body named outright, with a color")
end)

test("skin font role: a skin switch replays the role, and the color stays the host's", function()
  local m, Skin = F.env({ lsm = LSM })
  local S = F.owner(Skin, OWNER)
  local fs = fontString(m)
  S.Font(fs, "title")
  assertEqual((face(fs)), "Fonts\\Prototype.ttf", "Ka0s Default's title face")
  local _, before = face(fs)
  fs:SetTextColor(0.9, 0.8, 0.7, 1)   -- the host's own color, set after the paint
  Skin:SetChoice(OWNER, "ka0s", "azeroth")
  assertEqual((face(fs)), "Fonts\\OpenSansBold.ttf", "the new skin's title face")
  local _, after = face(fs)
  assertTrue(after ~= before, "and its title size")
  assertEqual(rgb(fs), "0.90,0.80,0.70", "a switch never paints a color the call did not name")
end)

test("skin font role: Font is still in the facade's vocabulary, and a nil string draws nothing", function()
  local _, Skin = F.env({ lsm = LSM })
  local S = F.owner(Skin, OWNER)
  local found = false
  for _, name in ipairs(Skin.VOCAB) do if name == "Font" then found = true end end
  assertTrue(found)
  assertNil(S.Font(nil, "title"))
end)
