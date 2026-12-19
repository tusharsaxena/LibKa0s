-- tests/test_skin_repaint_shown.lua -- LibKa0s-Skin-1.0 minor 20 (PL-LK-X3, X-3 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md): a repaint paints only the frames shown now. A
-- recorded frame that is not visible is marked pending and paints on its next OnShow, through one
-- OnShow hook a frame; `PaintPending` paints the pending ones at once.
--
-- The bench is tests/fixture_skin_paint.lua (real primitives on the kit's paint recorder). The mock's
-- IsVisible answers the frame's own shown flag and its Show fires no script, so each case hides and
-- shows a frame and fires OnShow itself, as the client does when the frame comes into view.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_skin_paint.lua")

local OWNER = "LootHistory"

local function button(m)
  local b = m.CreateFrame("Button", nil, m.UIParent, "BackdropTemplate")
  b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  return b
end

local function bg(m, f) return F.rgba(m.__paint(f).backdropColor) end

--- How many OnShow hooks `f` carries (the kit records each HookScript on the frame).
local function showHooks(f)
  local n = 0
  for _, h in ipairs(rawget(f, "__kitHooks") or {}) do
    if h.kind == "HookScript" and h.name == "OnShow" then n = n + 1 end
  end
  return n
end

test("skin repaint shown: a shown frame repaints at once, a hidden one waits for its OnShow", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local shown, hidden = button(m), button(m)
  S.Button(shown); S.Button(hidden)
  local was = bg(m, hidden)
  hidden:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  local want = F.tok(Skin, "obsidian", "btn.bg")
  assertEqual(bg(m, shown), want, "the shown frame wears the new skin")
  assertEqual(bg(m, hidden), was, "the hidden one is left as it was")
  assertTrue(Skin.__pending[hidden] == true, "and marked pending")
  hidden:Show()
  hidden:__fire("OnShow")
  assertEqual(bg(m, hidden), want, "its OnShow paints it in the new skin")
  assertNil(Skin.__pending[hidden], "and clears the mark")
end)

test("skin repaint shown: Repaint counts only the calls it made now", function()
  local m, Skin = F.env()
  Skin:RegisterOwner(OWNER)
  local calls = {}
  Skin.prim.Shell = function(owner, f) calls[#calls + 1] = f; Skin:Track(owner, f, "Shell") end
  local a, b, c = m.CreateFrame("Frame"), m.CreateFrame("Frame"), m.CreateFrame("Frame")
  for _, f in ipairs({ a, b, c }) do Skin.prim.Shell(OWNER, f) end
  b:Hide()
  calls = {}
  assertEqual(Skin:Repaint(OWNER), 2, "two shown frames, one call each")
  assertEqual(#calls, 2)
  assertTrue(calls[1] == a and calls[2] == c, "the shown ones, in first-paint order")
end)

test("skin repaint shown: one OnShow hook a frame, however many changes it misses", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local f = button(m)
  S.Button(f)
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  Skin:SetChoice(OWNER, "ka0s", "slate")
  f:Show(); f:__fire("OnShow")
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(showHooks(f), 1, "hooked once")
  f:Show(); f:__fire("OnShow")
  assertEqual(bg(m, f), F.tok(Skin, "obsidian", "btn.bg"), "painted in the latest skin")
end)

test("skin repaint shown: an OnShow with nothing pending paints nothing", function()
  local m, Skin = F.env()
  Skin:RegisterOwner(OWNER)
  local n = 0
  Skin.prim.Shell = function(owner, f) n = n + 1; Skin:Track(owner, f, "Shell") end
  local f = m.CreateFrame("Frame")
  Skin.prim.Shell(OWNER, f)
  f:Hide()
  Skin:Repaint(OWNER)
  f:Show(); f:__fire("OnShow")
  assertEqual(n, 2, "the first paint and the one on show")
  f:Hide(); f:Show(); f:__fire("OnShow")
  assertEqual(n, 2, "a later show with no change paints nothing")
end)

test("skin repaint shown: the paint on show runs as a repaint, and a forgotten frame paints nothing", function()
  local m, Skin = F.env()
  Skin:RegisterOwner(OWNER)
  local flags = {}
  Skin.prim.Shell = function(owner, f)
    flags[#flags + 1] = Skin.__repainting == true
    Skin:Track(owner, f, "Shell")
  end
  local f, g = m.CreateFrame("Frame"), m.CreateFrame("Frame")
  Skin.prim.Shell(OWNER, f); Skin.prim.Shell(OWNER, g)
  f:Hide(); g:Hide()
  Skin:Repaint(OWNER)
  f:Show(); f:__fire("OnShow")
  assertEqual(#flags, 3, "f painted on show")
  assertTrue(flags[3], "as a repaint")
  assertFalse(Skin.__repainting == true, "the flag is down after it")
  Skin:Untrack(g)
  g:Show(); g:__fire("OnShow")
  assertEqual(#flags, 3, "an untracked frame paints nothing on show")
end)

test("skin repaint shown: a target that cannot be hooked or answers no IsVisible paints at once", function()
  local m, Skin = F.env()
  Skin:RegisterOwner(OWNER)
  local n = 0
  Skin.prim.Shell = function(owner, f) n = n + 1; Skin:Track(owner, f, "Shell") end
  -- A region in the client: IsVisible, but no HookScript (a Texture or a FontString has no scripts).
  local region = { IsVisible = function() return false end }
  local plain = { name = "plain" }
  Skin.prim.Shell(OWNER, region); Skin.prim.Shell(OWNER, plain)
  n = 0
  assertEqual(Skin:Repaint(OWNER), 2, "both painted now")
  assertEqual(n, 2)
  assertNil(Skin.__pending[region], "nothing pending")
  -- A frame whose hook raises (a forbidden frame) paints at once too.
  local forbidden = m.CreateFrame("Frame")
  rawset(forbidden, "HookScript", function() error("forbidden") end)
  Skin.prim.Shell(OWNER, forbidden)
  forbidden:Hide()
  n = 0
  Skin:Repaint(OWNER)
  assertEqual(n, 3, "the forbidden frame painted now as well")
  assertNil(Skin.__pending[forbidden])
end)

test("skin repaint shown: PaintPending paints the owner's pending frames, or one, at once", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local f, g = button(m), button(m)
  S.Button(f); S.Button(g)
  f:Hide(); g:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  local want = F.tok(Skin, "obsidian", "btn.bg")
  assertTrue(Skin:PaintPending(OWNER, f) > 0, "one frame's calls")
  assertEqual(bg(m, f), want, "f painted while hidden")
  assertTrue(Skin.__pending[g] == true, "g still waits")
  assertTrue(Skin:PaintPending(OWNER) > 0, "the rest")
  assertEqual(bg(m, g), want, "g painted")
  assertEqual(Skin:PaintPending(OWNER), 0, "nothing left")
  assertEqual(Skin:PaintPending("Nobody"), 0, "an owner with nothing pending")
end)

test("skin repaint shown: a pending frame another owner paints is no longer the first owner's", function()
  local m, Skin = F.env()
  Skin:RegisterOwner("A"); Skin:RegisterOwner("B")
  local seen = {}
  Skin.prim.Shell = function(owner, f) seen[#seen + 1] = owner; Skin:Track(owner, f, "Shell") end
  local f = m.CreateFrame("Frame")
  Skin.prim.Shell("A", f)
  f:Hide()
  Skin:Repaint("A")
  Skin.prim.Shell("B", f)   -- pooled and handed to B while hidden: B painted it in B's skin
  seen = {}
  assertEqual(Skin:PaintPending("A"), 0, "A has nothing pending any more")
  f:Show(); f:__fire("OnShow")
  assertEqual(#seen, 0, "B's fresh paint cleared the mark")
end)
