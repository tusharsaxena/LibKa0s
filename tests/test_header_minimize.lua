-- tests/test_header_minimize.lua — LibKa0s-Widgets-1.0's stock minimize mark and fold helper
-- (WidgetsHeader minor 5, LibKa0s#137, LK-137 of Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH):
-- the control Multi Meters drew by hand (modules/HeaderControls.lua, Window_Header.lua's
-- ApplyMinimized, the grip handover in Window_Frame.lua's ApplyLock), moved into the library.
--
--   * THE MARK: `HeaderButtons(bar, { minimize = {...} })` builds an extra keyed "minimize", inward of
--     settings, whose face is its state: the `minimise` art (glyph "-") expanded, the `expand` art
--     (glyph "+") folded, and a tip saying what a click does. It is an ordinary owned mark, so the
--     skin repaints it and S.Header replays it.
--   * THE FOLD: `Fold(frame, spec)` collapses a window to its header: the expanded height stored, the
--     header's height set, the body and grip hidden, the state written through the host's setter and
--     `onFold(host, folded, changed)` told. A window with secure children refuses in combat.
--
-- The bench is tests/fixture_skin_paint.lua's recording client, as tests/test_header_buttons_state.lua's.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "HBMinHost"

--- A fresh client with the Skin major, Media and the Widgets major; answers m, Skin, W.
local function env()
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  for _, f in ipairs({ "Media", "MediaIcons", "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader" }) do
    files[#files + 1] = f
  end
  local m, Skin = F.env({ files = files })
  return m, Skin, m.LibStub("LibKa0s-Widgets-1.0")
end

local function bar(m)
  local frame = m.CreateFrame("Frame", nil, m.UIParent)
  return m.CreateFrame("Frame", nil, frame), frame
end

local function joined(list) return table.concat(list, ",") end

--- The art a mark draws: the last path segment of its texture.
local function artName(b)
  local path = b.icon and b.icon:GetTexture()
  return type(path) == "string" and path:match("([^\\/]+)$") or nil
end

--- A window whose height is recorded: `win.heights` lists every SetHeight, GetHeight answers the last.
local function window(m, h)
  local win = m.CreateFrame("Frame", nil, m.UIParent)
  win:__setGeom(200, h or 300)
  local heights = {}
  rawset(win, "heights", heights)
  rawset(win, "SetHeight", function(self, v) heights[#heights + 1] = v; self.__geomH = v end)
  rawset(win, "hides", 0)
  rawset(win, "Hide", function(self) self.hides = self.hides + 1; self.__shown = false end)
  return win
end

--- A host profile and a fold over `win` with a body, a column strip and a grip; answers fold, parts.
local function folded(m, W, win, extra)
  local p = { db = { minimized = false }, body = m.CreateFrame("Frame", nil, win),
    strip = m.CreateFrame("Frame", nil, win), grip = m.CreateFrame("Frame", nil, win), seen = {} }
  local spec = { header = 24, body = { p.body, p.strip }, grip = p.grip, host = p,
    get = function(host) return host.db.minimized end,
    set = function(host, v) host.db.minimized = v end,
    onFold = function(host, down, changed) host.seen[#host.seen + 1] = { down, changed } end }
  for k, v in pairs(extra or {}) do spec[k] = v end
  return W.Fold(win, spec), p
end

-- ── the mark ─────────────────────────────────────────────────────────────────────────────────

test("header minimize: the mark sits inward of settings, keyed minimize, only when asked for", function()
  -- red under: WidgetsHeader minor 4, whose HeaderButtons has no minimize mark
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, settings = function() end,
    minimize = { get = function() return false end },
    extras = { { key = "lock", icon = "lock", glyph = "#" } } })
  assertTrue(hb.minimize ~= nil, "hb.minimize")
  assertEqual(joined(hb.order), "lock,minimize,settings,close", "Multi Meters' order")
  assertEqual(hb.offsets.minimize, -(W.HEADER.PAD + 2 * (W.HEADER.SIZE + W.HEADER.GAP)), "third from the corner")
  assertTrue(hb.right[3].frame == hb.minimize, "in the list S.Header replays")
  assertNil(hb.extras.minimize, "the stock mark, not an extra")
  local plain = W.HeaderButtons(bar(m), { owner = OWNER, settings = function() end,
    extras = { { key = "lock", icon = "lock", glyph = "#" } } })
  assertNil(plain.minimize)
  assertEqual(joined(plain.order), "lock,settings,close", "no mark unless asked for")
end)

test("header minimize: two faces, the minimise art expanded and the expand art folded, each with its tip", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, settings = function() end,
    minimize = { get = function() return false end } })
  local b = hb.minimize
  assertEqual(artName(b), "minimise")
  assertEqual(b:GetMinimized(), false)
  assertEqual(b.__tip, "Minimize window")
  b:SetMinimized(true)
  assertEqual(artName(b), "expand")
  assertEqual(b:GetArt(), "expand")
  assertEqual(b.__tip, "Expand window")
  assertEqual(b:GetMinimized(), true)
  b:SetMinimized(false)
  assertEqual(artName(b), "minimise")
  assertEqual(b.__tip, "Minimize window")
  local down = W.HeaderButtons(bar(m), { owner = OWNER, close = false, settings = function() end,
    minimize = { get = function() return true end } })
  assertEqual(artName(down.minimize), "expand", "the first face reads get()")
end)

test("header minimize: without the art the mark draws - and +, and the words follow spec.L and the spec", function()
  local m, _, W = env()
  local hb = W.HeaderButtons(bar(m), { close = false, settings = function() end,
    L = { MINIMIZE_TIP = "Fold", EXPAND_TIP = "Unfold" }, minimize = { get = function() return false end } })
  local b = hb.minimize
  assertNil(b.icon, "no owner, no art")
  assertEqual(b.label:GetText(), "-")
  assertEqual(b.__tip, "Fold")
  b:SetMinimized(true)
  assertEqual(b.label:GetText(), "+")
  assertEqual(b.__tip, "Unfold")
  local own = W.HeaderButtons(bar(m), { close = false, settings = function() end,
    minimize = { tip = "Collapse", expandTip = "Open up" } })
  assertEqual(own.minimize.__tip, "Collapse", "the spec's own words win")
  own.minimize:SetMinimized(true)
  assertEqual(own.minimize.__tip, "Open up")
end)

test("header minimize: the mark is painted as every owned mark and keeps its face over a skin switch", function()
  local m, Skin, W = env()
  local S = F.owner(Skin, OWNER)
  local b0, frame = bar(m)
  local hb = W.HeaderButtons(b0, { owner = OWNER, close = false, frame = frame, settings = function() end,
    minimize = { get = function() return true end } })
  S.Header(frame, { right = hb.right })
  local function rgb(tex) local r, g, b = tex:GetVertexColor(); return F.rgba({ r, g, b, 1 }) end
  local function tok(skin, name) local c = Skin:ResolveSkin(skin)[name]; return F.rgba({ c[1], c[2], c[3], 1 }) end
  local mark = hb.minimize
  assertEqual(rgb(mark.icon), tok("ka0s", "icon.tint"), "at rest in icon.tint")
  mark:__fire("OnEnter")
  assertEqual(rgb(mark.icon), tok("ka0s", "text.link"), "lit in text.link")
  mark:__fire("OnLeave")
  Skin:SetChoice(OWNER, "ka0s", "ember")
  assertEqual(rgb(mark.icon), tok("ember", "icon.tint"), "repainted by the switch")
  assertEqual(artName(mark), "expand", "the switch keeps the folded face")
end)

test("header minimize: shown = false builds the mark hidden and the strip closes the gap", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, settings = function() end,
    minimize = { shown = false }, extras = { { key = "lock", glyph = "#" } } })
  assertTrue(not hb.minimize:IsShown())
  assertNil(hb.offsets.minimize)
  assertEqual(hb.offsets.lock, -(W.HEADER.PAD + 2 * (W.HEADER.SIZE + W.HEADER.GAP)), "lock takes its slot")
  hb.minimize:SetShownState(true)
  assertEqual(hb.offsets.minimize, -(W.HEADER.PAD + 2 * (W.HEADER.SIZE + W.HEADER.GAP)), "re-laid in its slot")
end)

-- ── the fold ─────────────────────────────────────────────────────────────────────────────────

test("header minimize: Fold collapses to the header, hides the body and grip, writes the state, and expands back", function()
  -- red under: WidgetsHeader minor 4, which has no Fold
  local m, _, W = env()
  local win = window(m, 300)
  local fold, p = folded(m, W, win)
  assertTrue(fold ~= nil, "a fold")
  assertTrue(fold:Apply(), "an expanded window applies")
  assertEqual(#win.heights, 0, "expanded from the start: the height is the host's")
  assertTrue(p.body:IsShown() and p.grip:IsShown())
  assertTrue(fold:Set(true))
  assertEqual(p.db.minimized, true, "written through set")
  assertEqual(win.heights[#win.heights], 24, "the header's height")
  assertEqual(fold:ExpandedHeight(), 300, "the height it left")
  assertTrue(not p.body:IsShown() and not p.strip:IsShown(), "the body list hidden")
  assertTrue(not p.grip:IsShown(), "the grip hidden")
  assertTrue(win:IsShown() and win.hides == 0, "the window itself is never hidden, so its header still drags")
  assertTrue(fold:IsFolded())
  assertTrue(fold:Set(false))
  assertEqual(p.db.minimized, false)
  assertEqual(win.heights[#win.heights], 300, "the stored height back")
  assertTrue(p.body:IsShown() and p.strip:IsShown() and p.grip:IsShown())
  assertEqual(#p.seen, 3)
  assertTrue(p.seen[1][1] == false and p.seen[1][2] == true, "the first apply is a change")
  assertTrue(p.seen[2][1] == true and p.seen[2][2] == true, "onFold(host, true, changed)")
  assertTrue(p.seen[3][1] == false and p.seen[3][2] == true)
end)

test("header minimize: Apply lays a persisted fold out, and a second Apply keeps the expanded height", function()
  local m, _, W = env()
  local win = window(m, 260)
  local fold, p = folded(m, W, win, { header = function(host, frame) return host and frame and 30 end })
  p.db.minimized = true
  assertTrue(fold:IsFolded(), "the host's state")
  fold:Apply()
  assertEqual(win.heights[#win.heights], 30, "header as a function of host and frame")
  fold:Apply()
  assertEqual(fold:ExpandedHeight(), 260, "a re-apply while folded does not store the header's height")
  assertTrue(p.seen[2][2] == false, "the second apply is no change")
  fold:Toggle()
  assertEqual(win.heights[#win.heights], 260)
  assertEqual(p.db.minimized, false)
end)

test("header minimize: the grip's other author, gripShown, keeps it hidden on expand", function()
  local m, _, W = env()
  local locked = true
  local fold, p = folded(m, W, window(m), { gripShown = function() return not locked end })
  fold:Set(true)
  fold:Set(false)
  assertTrue(not p.grip:IsShown(), "a locked window's grip stays hidden after an expand")
  locked = false
  fold:Apply()
  assertTrue(p.grip:IsShown(), "and shows once the lock agrees")
end)

test("header minimize: resize = false sets no height and leaves the geometry to onFold", function()
  local m, _, W = env()
  local win = window(m)
  local fold, p = folded(m, W, win, { resize = false })
  fold:Set(true)
  assertEqual(#win.heights, 0)
  assertTrue(not p.body:IsShown(), "the body still hides")
  assertTrue(p.seen[1][1] == true)
end)

test("header minimize: a window with secure children refuses in combat with one line; any other folds", function()
  local m, _, W = env()
  m.InCombatLockdown = function() return true end
  local said = {}
  local fold, p = folded(m, W, window(m), { secure = true,
    onRefuse = function(host, words) said[#said + 1] = { host, words } end })
  assertEqual(fold:Set(true), false, "refused")
  assertEqual(p.db.minimized, false, "nothing written")
  assertTrue(p.body:IsShown(), "nothing laid")
  assertEqual(#said, 1)
  assertTrue(said[1][1] == p and said[1][2] == W.HEADER_STRINGS.FOLD_COMBAT, "the host says the line")
  assertEqual(fold:Apply(), false, "an apply waits too, silently")
  assertEqual(#said, 1)
  local errs = {}
  m.UIErrorsFrame = { AddMessage = function(_, words) errs[#errs + 1] = words end }
  local quiet = folded(m, W, window(m), { secure = function() return true end })
  assertEqual(quiet:Toggle(), false)
  assertEqual(errs[1], W.HEADER_STRINGS.FOLD_COMBAT, "without onRefuse, the client's error line")
  local plain, q = folded(m, W, window(m))
  assertTrue(plain:Set(true), "no secure children: folds in combat")
  assertEqual(q.db.minimized, true)
  m.InCombatLockdown = function() return false end
  assertTrue(fold:Set(true), "out of combat the secure window folds")
end)

test("header minimize: the mark toggles its fold and the fold keeps the mark's face", function()
  local m, Skin, W = env()
  F.owner(Skin, OWNER)
  local win = window(m)
  local fold, p = folded(m, W, win)
  local hb = W.HeaderButtons(bar(m), { owner = OWNER, close = false, settings = function() end,
    minimize = { fold = fold } })
  local mark = hb.minimize
  assertTrue(fold.mark == mark, "attached")
  mark:__fire("OnClick", "LeftButton")
  assertEqual(p.db.minimized, true)
  assertEqual(artName(mark), "expand")
  assertEqual(mark.__tip, "Expand window")
  p.db.minimized = false
  fold:Apply()
  assertEqual(artName(mark), "minimise", "an apply from the host's state turns the face too")
  local clicked
  local own = W.HeaderButtons(bar(m), { owner = OWNER, close = false, settings = function() end,
    minimize = { fold = fold, onClick = function(btn, button) clicked = { btn, button } end } })
  own.minimize:__fire("OnClick", "LeftButton")
  assertTrue(clicked and clicked[1] == own.minimize and clicked[2] == "LeftButton", "onClick replaces the toggle")
  assertEqual(p.db.minimized, false)
end)

test("header minimize: raising host callbacks are reported, never raised, and a bad frame answers nil", function()
  local m, _, W = env()
  local handled = {}
  m.geterrorhandler = function() return function(e) handled[#handled + 1] = e end end
  local fold = W.Fold(window(m), { header = 20, get = function() error("get") end,
    set = function() error("set") end, onFold = function() error("fold") end })
  assertTrue(pcall(fold.Set, fold, true), "Set survives")
  assertEqual(fold:IsFolded(), false, "a raising get reads as expanded")
  assertTrue(#handled >= 3)
  assertNil(W.Fold(nil, {}))
  local own = W.Fold(window(m), { header = 20 })
  own:Toggle()
  assertTrue(own:IsFolded(), "with no get, the fold keeps its own state")
  local h = window(m)
  local f2 = W.Fold(h, {})
  assertTrue(f2:Set(true))
  assertEqual(#h.heights, 0, "no header height, no resize")
end)

test("header minimize: a secret height is never stored", function()
  local m, _, W = env()
  local secret = {}
  m.issecretvalue = function(v) return v == secret end
  local win = window(m)
  rawset(win, "GetHeight", function() return secret end)
  local fold = W.Fold(win, { header = 22 })
  fold:Set(true)
  assertNil(fold:ExpandedHeight(), "nothing compared, nothing stored")
  assertEqual(win.heights[#win.heights], 22)
  fold:Set(false)
  assertEqual(#win.heights, 1, "no stored height, no restore")
end)

test("header minimize: WidgetsHeader is at minor 7", function()
  local _, _, W = env()
  assertEqual(W.MODULES.WidgetsHeader, 7)
end)
