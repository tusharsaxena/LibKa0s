-- tests/test_core_icon.lua -- LibKa0s-Core-1.0's icon crop: CoreIcon minor 1 (IR-LK-ICON of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, the owner's R10 and R11 of 2026-12-21).
--
-- THE GAP. The library cropped game icon art at 0.07 through eight private constants, `S.SquareIcon`
-- at a hard-coded 0.08 and `W.IconText` at 5..59 of 64 (0.078), and every host wrote its own number.
-- The owner ruled one crop, 0.08 a side, through one interface. CoreIcon publishes it: `ICON_CROP`,
-- `IsIconArt`, `CropIcon` (with a sub-rect for a class atlas), `SetIcon` and `IconFloor`, and every
-- crop the library draws reads it (tests/test_icon_rule.lua pins those sites).

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse
local F = dofile("tests/fixture_skin_paint.lua")

local function env(files)
  local m = F.env({ files = files or { "Core", "CorePixel", "CoreIcon" } })
  return m, m.LibStub("LibKa0s-Core-1.0")
end

local function survey(m, t) return m.__paint(t) end
--- A Texture's coords as the client answers them, the corners UL, LL, UR, LR, to two places.
local function coords(m, t)
  local out = {}
  for i, v in ipairs(survey(m, t).texCoord or {}) do out[i] = ("%.2f"):format(v) end
  return table.concat(out, ",")
end
local function inset(l, r, t, b)
  return table.concat({ ("%.2f"):format(l), ("%.2f"):format(t), ("%.2f"):format(l), ("%.2f"):format(b),
    ("%.2f"):format(r), ("%.2f"):format(t), ("%.2f"):format(r), ("%.2f"):format(b) }, ",")
end

local function texture(m) return m.CreateFrame("Frame", nil, m.UIParent):CreateTexture() end

test("core icon: CoreIcon minor 1 is paired on the shell and publishes the crop at 0.08", function()
  -- red under: no CoreIcon.lua (v1.137.0), where nothing published a crop and each site wrote 0.07.
  local _, core = env()
  assertEqual(core.MODULES.CoreIcon, 1)
  assertEqual(core.__iconMinor, 1)
  assertEqual(core.__iconShellMinor, core.MINOR, "attached to the live shell")
  assertEqual(core.ICON_CROP, 0.08, "the owner's R10")
  for _, name in ipairs({ "IsIconArt", "CropIcon", "SetIcon", "IconFloor" }) do
    assertEqual(type(core[name]), "function", name)
  end
end)

test("core icon: without the shell the file loads to nothing", function()
  local m = F.env({ files = { "CoreIcon" } })
  assertTrue(m.LibStub("LibKa0s-Core-1.0", true) == nil, "no Core, no icon members")
end)

test("core icon: IsIconArt is a file id or an Interface\\Icons path, and nothing else", function()
  local _, core = env()
  assertTrue(core.IsIconArt(135987), "a file id")
  assertTrue(core.IsIconArt("Interface\\Icons\\INV_Misc_QuestionMark"), "an Icons path")
  assertTrue(core.IsIconArt("interface\\ICONS\\spell_holy_wordfortitude"), "in any case")
  assertTrue(core.IsIconArt("Interface/Icons/Ability_Hunter_FocusedAim"), "with either slash")
  assertFalse(core.IsIconArt("Interface\\AddOns\\Host\\libs\\LibKa0s\\media\\icons\\star"), "a Ka0s glyph")
  assertFalse(core.IsIconArt("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"), "a raid marker")
  assertFalse(core.IsIconArt("Professions-Icon-Quality-Tier1-Small"), "an atlas name")
  assertFalse(core.IsIconArt("Interface\\Buttons\\WHITE8X8"), "a swatch")
  assertFalse(core.IsIconArt("Interface\\IconsFoo\\x"), "a folder that only starts like Icons")
  assertFalse(core.IsIconArt(nil)); assertFalse(core.IsIconArt(false)); assertFalse(core.IsIconArt({}))
  assertFalse(core.IsIconArt(0 / 0), "NaN is no file id")
  assertTrue(core:IsIconArt(135987), "a colon call reads the same")
end)

test("core icon: IsIconArt answers false for a secret value, asking before it reads one", function()
  local m, core = env()
  local secret = "Interface\\Icons\\Secret"
  m.issecretvalue = function(v) return v == secret end
  local ok, art = pcall(core.IsIconArt, secret)
  assertTrue(ok, "no raise")
  assertFalse(art)
end)

test("core icon: CropIcon insets ICON_CROP a side, or z, and leaves what is not a Texture", function()
  local m, core = env()
  local t = texture(m)
  assertTrue(core.CropIcon(t))
  assertEqual(coords(m, t), inset(0.08, 0.92, 0.08, 0.92), "the default crop")
  core.CropIcon(t, 0.1)
  assertEqual(coords(m, t), inset(0.1, 0.9, 0.1, 0.9), "z sets another inset")
  core.CropIcon(t, 0)
  assertEqual(coords(m, t), inset(0, 1, 0, 1), "z 0 is the whole art")
  core.CropIcon(t, 0 / 0)
  assertEqual(coords(m, t), inset(0.08, 0.92, 0.08, 0.92), "a z that is not a finite number is the crop")
  core.CropIcon(t, 0.9)
  assertEqual(coords(m, t), inset(0.49, 0.51, 0.49, 0.51), "an inset never crosses the middle")
  core:CropIcon(t, 0.1)
  assertEqual(coords(m, t), inset(0.1, 0.9, 0.1, 0.9), "a colon call")
  assertFalse(core.CropIcon(nil)); assertFalse(core.CropIcon({})); assertFalse(core.CropIcon("x"))
end)

test("core icon: CropIcon with coords insets inside the sub-rect, a share of its own size", function()
  -- A class atlas's piece (CLASS_ICON_TCOORDS-shaped, invented): the crop is the piece's, never the sheet's.
  local m, core = env()
  local t = texture(m)
  core.CropIcon(t, nil, { 0.25, 0.5, 0, 0.25 })
  assertEqual(coords(m, t), inset(0.27, 0.48, 0.02, 0.23), "0.08 of a quarter-sheet piece a side")
  core.CropIcon(t, 0, { 0.5, 0.75, 0.25, 0.5 })
  assertEqual(coords(m, t), inset(0.5, 0.75, 0.25, 0.5), "z 0: the piece itself")
  core.CropIcon(t, nil, { 0.25, "x", 0, 0.25 })
  assertEqual(coords(m, t), inset(0.08, 0.92, 0.08, 0.92), "coords that are not four numbers: the whole texture")
end)

test("core icon: SetIcon sets the texture, crops icon art and draws anything else whole", function()
  local m, core = env()
  local t = texture(m)
  assertTrue(core.SetIcon(t, 135987), "icon art is cropped")
  assertEqual(survey(m, t).texture, 135987)
  assertEqual(coords(m, t), inset(0.08, 0.92, 0.08, 0.92))
  local glyph = "Interface\\AddOns\\Host\\libs\\LibKa0s\\media\\icons\\star"
  assertFalse(core.SetIcon(t, glyph), "a glyph is not")
  assertEqual(survey(m, t).texture, glyph)
  assertEqual(coords(m, t), inset(0, 1, 0, 1), "a pooled Texture that drew art draws the glyph whole")
  core.SetIcon(t, "Interface\\Icons\\INV_Misc_QuestionMark", 0.1)
  assertEqual(coords(m, t), inset(0.1, 0.9, 0.1, 0.9), "z reaches the crop")
  core:SetIcon(t, 135987)
  assertEqual(coords(m, t), inset(0.08, 0.92, 0.08, 0.92), "a colon call")
  assertFalse(core.SetIcon(nil, 135987)); assertFalse(core.SetIcon({}, 135987))
end)

test("core icon: IconFloor raises a zoom below the crop to it and keeps one above (R11)", function()
  local _, core = env()
  assertEqual(core.IconFloor(0), 0.08, "QuickComms' 0")
  assertEqual(core.IconFloor(0.07), 0.08, "the old 0.07")
  assertEqual(core.IconFloor(0.08), 0.08)
  assertEqual(core.IconFloor(0.1), 0.1, "Drop Watcher's and Kick CD's 0.10 stays")
  assertEqual(core.IconFloor(nil), 0.08); assertEqual(core.IconFloor("x"), 0.08); assertEqual(core.IconFloor(0 / 0), 0.08)
  assertEqual(core:IconFloor(0.05), 0.08, "a colon call")
end)

test("core icon: the library's readers fall back to 0.08 under a Core without CoreIcon", function()
  -- An older vendored Core wins the shell with no icon file: every reader still crops at the ruling.
  local m = F.env({ files = { "Core", "CorePixel", "Skin", "SkinOwnerTokens", "SkinDefs", "SkinDefsOthers",
    "SkinPaint", "SkinPaintExtras", "SkinPaintHud", "SkinAceConfirm", "SkinPaintControls", "SkinPaintNav",
    "Widgets" } })
  local core = m.LibStub("LibKa0s-Core-1.0")
  assertTrue(core.ICON_CROP == nil, "no icon members")
  local W = m.LibStub("LibKa0s-Widgets-1.0")
  assertEqual(W.IconText(135987, 14), "|T135987:14:14:0:0:100:100:8:92:8:92|t", "IconText at 8..92")
  local Skin = m.LibStub("LibKa0s-Skin-1.0")
  local S = F.owner(Skin, "LootHistory")
  local f = m.CreateFrame("Frame", nil, m.UIParent)
  f.icon = f:CreateTexture()
  S.IconBorder(f, { fromSkin = true })
  assertEqual(coords(m, f.icon), inset(0.08, 0.92, 0.08, 0.92), "IconBorder at 0.08")
end)
