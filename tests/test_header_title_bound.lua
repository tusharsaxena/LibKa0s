-- tests/test_header_title_bound.lua — a header title bounded against the controls on its bar
-- (SkinPaintTitle minor 1, SkinPaintExtras minor 20, WidgetsHeader minor 8; LibKa0s#140, IR-LK-140 of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140, the owner's R15 and the lead's calls).
--
-- Until those minors S.Header and S.TitleBar's `opts.place` gave a title one point and no width, so a
-- long title ran under the far side's marks and a CENTER title ignored the controls. Now:
--   * LEFT / RIGHT: a second anchor at the far side's controls;
--   * CENTER: symmetric bounds at max(left, right) while the text fits, else LEFT, truncated;
--   * word wrap off on every lay;
--   * re-laid on a skin switch's replay, on the bar's OnSizeChanged and at Skin:RelayTitle;
--   * with a tail (the fold's mode word) the title is one point sized to its text, the word after it.
--
-- Widths are armed by hand: the band through the kit's `__setGeom`, the title's text width by a
-- per-instance GetUnboundedStringWidth. Unarmed (a bar with no width) the title keeps its one point.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "TitleBoundHost"

local function env(extra)
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs(extra or {}) do files[#files + 1] = f end
  return F.env({ files = files })
end

--- The title's text answers `w` px wide.
local function textWidth(fs, w)
  rawset(fs, "GetUnboundedStringWidth", function() return w end)
end

--- Every anchor of `fs` as "POINT@x" strings, in order.
local function points(fs)
  local out = {}
  for i = 1, fs:GetNumPoints() do
    local p, _, _, x = fs:GetPoint(i)
    out[#out + 1] = ("%s@%s"):format(p, tostring(x))
  end
  return table.concat(out, " ")
end

--- A skin that aligns titles to `align`, worn by OWNER; answers the facade.
local function owner(Skin, align)
  local key = "bound" .. (align or "CENTER")
  Skin:RegisterSkin({ key = key, label = key, tokens = { ["title.align"] = align or "CENTER" } })
  return F.owner(Skin, OWNER, key)
end

--- A window 400 wide with two 18 px right marks (pad 6, gap 4: they reach 46, so the title stays
--- 50 px from the right edge) and its title `tw` px wide. Answers f, band.
local function headed(m, S, tw, spec)
  local f = F.window(m)
  S.Shell(f)
  local close, gear = m.CreateFrame("Button", nil, f), m.CreateFrame("Button", nil, f)
  local band = S.Band(f)
  band:__setGeom(400, 30)
  textWidth(f.title, tw)
  local h = { title = f.title, right = { close, gear } }
  for k, v in pairs(spec or {}) do h[k] = v end
  S.Header(f, h)
  return f, band
end

test("title bound: a CENTER title that fits stays centered between symmetric bounds, one line", function()
  -- red under SkinPaintExtras 19: one CENTER point and word wrap untouched
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local f = headed(m, S, 100)
  assertEqual(points(f.title), "LEFT@50 RIGHT@-50", "max(left, right) on both sides")
  assertEqual(f.title:GetJustifyH(), "CENTER")
  assertFalse(f.title:CanWordWrap(), "word wrap off")
  assertEqual(Skin:RelayTitle(f.title), "center")
end)

test("title bound: a CENTER title too long to center slides LEFT and stops before the marks", function()
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local f = headed(m, S, 320)   -- (400 + 320) / 2 = 360 > 400 - 50
  assertEqual(points(f.title), "LEFT@8 RIGHT@-50", "from the left inset to the leftmost mark")
  assertEqual(f.title:GetJustifyH(), "LEFT")
  assertEqual(Skin:RelayTitle(f.title), "left")
end)

test("title bound: LEFT and RIGHT titles take a second anchor at the far side", function()
  local m, Skin = env()
  local S = owner(Skin, "LEFT")
  local f = headed(m, S, 500)
  assertEqual(points(f.title), "LEFT@8 RIGHT@-50")
  assertEqual(f.title:GetJustifyH(), "LEFT")
  local g = headed(m, S, 50, { align = "RIGHT", right = {}, left = { m.CreateFrame("Button", nil, m.UIParent) } })
  assertEqual(points(g.title), "LEFT@28 RIGHT@-8", "a left mark (6 + 18 + 4) bounds a RIGHT title")
  assertEqual(g.title:GetJustifyH(), "RIGHT")
end)

test("title bound: a resize lays the title again, and a skin switch's replay keeps the bound", function()
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local f, band = headed(m, S, 200)
  assertEqual(Skin:RelayTitle(f.title), "center")
  band:__setGeom(260, 30)
  band:__fire("OnSizeChanged", 260, 30)
  assertEqual(points(f.title), "LEFT@8 RIGHT@-50", "narrowed: (260 + 200) / 2 > 260 - 50, so it slid left")
  band:__setGeom(400, 30)
  Skin:RegisterSkin({ key = "other", label = "other", tokens = { ["title.align"] = "CENTER" } })
  Skin:SetChoice(OWNER, "ka0s", "other")
  if Skin.PaintPending then Skin:PaintPending(OWNER) end
  assertEqual(points(f.title), "LEFT@50 RIGHT@-50", "the replay laid it again, centered at the wider band")
  assertFalse(f.title:CanWordWrap())
end)

test("title bound: with a tail the title is one point sized to its text, the tail kept clear", function()
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local f = headed(m, S, 100)
  assertEqual(Skin:RelayTitle(f.title, 60), "center", "(400 + 100) / 2 + 60 fits in 350")
  assertEqual(points(f.title), "CENTER@0")
  assertEqual(f.title:GetWidth(), 100, "sized to its text, so the word follows it")
  textWidth(f.title, 250)
  assertEqual(Skin:RelayTitle(f.title), "left", "the tail is kept: 325 + 60 > 350")
  assertEqual(points(f.title), "LEFT@8")
  assertEqual(f.title:GetWidth(), 250)
  textWidth(f.title, 320)
  Skin:RelayTitle(f.title, function() return 60 end)
  assertEqual(f.title:GetWidth(), 400 - 8 - 50 - 60, "at most the room left before the tail")
  assertEqual(Skin:RelayTitle(f.title, false), "left")
  assertEqual(points(f.title), "LEFT@8 RIGHT@-50", "false clears the tail")
end)

test("title bound: before the bar has a width the title keeps its one point; an unknown title is nil", function()
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local f = F.window(m)
  S.Shell(f)
  S.Header(f, { title = f.title, right = { m.CreateFrame("Button", nil, f) } })
  assertEqual(points(f.title), "CENTER@0")
  assertEqual(Skin:RelayTitle(f.title), "point")
  assertNil(Skin:RelayTitle(f:CreateFontString(nil, "OVERLAY")), "never laid")
end)

test("title bound: S.TitleBar's opts.place bounds its title by the reserve on both sides", function()
  local m, Skin = env()
  local S = owner(Skin, "CENTER")
  local bar = m.CreateFrame("Frame", nil, m.UIParent)
  bar.title = bar:CreateFontString(nil, "OVERLAY")
  bar:__setGeom(300, 24)
  textWidth(bar.title, 120)
  S.TitleBar(bar, { place = { left = 10, right = 40 } })
  assertEqual(points(bar.title), "LEFT@40 RIGHT@-40", "centered between symmetric bounds")
  textWidth(bar.title, 240)
  assertEqual(Skin:RelayTitle(bar.title), "left")
  assertEqual(points(bar.title), "LEFT@10 RIGHT@-40")
  assertEqual(bar.title:GetJustifyH(), "LEFT")
end)

test("title bound: a folded window's mode word follows the title text, clear of the marks", function()
  -- red under WidgetsHeader 7: the word took no room, so the title stayed bounded at the marks
  local m, Skin = env({ "Media", "MediaIcons", "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader" })
  local W = m.LibStub("LibKa0s-Widgets-1.0")
  local S = owner(Skin, "CENTER")
  local f = headed(m, S, 320)
  local host = { mode = "test", db = { folded = false } }
  local fold = W.Fold(f, { header = 24, body = m.CreateFrame("Frame", nil, f), host = host,
    marker = { anchor = f.title, mode = function(h) return h.mode end },
    get = function(h) return h.db.folded end, set = function(h, v) h.db.folded = v end })
  fold:Set(true)
  local word = fold:Marker()
  assertTrue(word ~= nil and fold:MarkerShown(), "the word shows")
  textWidth(word, 70)
  assertEqual(Skin:RelayTitle(f.title), "left")
  assertEqual(points(f.title), "LEFT@8")
  assertEqual(f.title:GetWidth(), 400 - 8 - 50 - (8 + 70), "the gap and the word kept before the marks")
  fold:Set(false)
  assertEqual(points(f.title), "LEFT@8 RIGHT@-50", "expanded: no word, bounded at the marks again")
end)
