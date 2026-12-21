-- tests/test_skin_repaint_shown.lua -- LibKa0s-Skin-1.0 minor 20 (PL-LK-X3, X-3 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS/01_AUDIT.md): a repaint paints only the frames shown now. A
-- recorded frame that is not visible is marked pending and paints when it next comes into view,
-- through one watcher a frame: a library-owned child frame whose own OnShow fires as its parent shows
-- (PL-LK-R2: a host's SetScript("OnShow") on the frame cannot drop it, as it dropped a HookScript);
-- `PaintPending` paints the pending ones at once.
--
-- The bench is tests/fixture_skin_paint.lua (real primitives on the kit's paint recorder). The mock's
-- IsVisible answers the frame's own shown flag and its Show fires no script, so each case brings a
-- frame into view itself (`intoView`): OnShow on the frame, then on each of its shown children, as
-- the client fires them when the frame comes into view.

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

--- `f` comes into view: shown, its OnShow, then each shown child's, as the client fires them.
local function intoView(f)
  f:Show()
  f:__fire("OnShow")
  for _, kid in ipairs({ f:GetChildren() }) do
    if kid:IsShown() then kid:__fire("OnShow") end
  end
end

--- How many children `f` has (the watcher is one; a button of the fixture has none of its own).
local function kids(f) return select("#", f:GetChildren()) end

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
  intoView(hidden)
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

test("skin repaint shown: one watcher a frame, however many changes it misses", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local f = button(m)
  S.Button(f)
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  Skin:SetChoice(OWNER, "ka0s", "slate")
  intoView(f)
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(kids(f), 1, "one watcher")
  intoView(f)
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
  intoView(f)
  assertEqual(n, 2, "the first paint and the one on show")
  f:Hide(); intoView(f)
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
  intoView(f)
  assertEqual(#flags, 3, "f painted on show")
  assertTrue(flags[3], "as a repaint")
  assertFalse(Skin.__repainting == true, "the flag is down after it")
  Skin:Untrack(g)
  intoView(g)
  assertEqual(#flags, 3, "an untracked frame paints nothing on show")
end)

test("skin repaint shown: a target that cannot be hooked or answers no IsVisible paints at once", function()
  local m, Skin = F.env()
  Skin:RegisterOwner(OWNER)
  local n = 0
  Skin.prim.Shell = function(owner, f) n = n + 1; Skin:Track(owner, f, "Shell") end
  -- A region in the client: IsVisible, but no Frame (a Texture or a FontString takes no child frame).
  local region = { IsVisible = function() return false end }
  local plain = { name = "plain" }
  Skin.prim.Shell(OWNER, region); Skin.prim.Shell(OWNER, plain)
  n = 0
  assertEqual(Skin:Repaint(OWNER), 2, "both painted now")
  assertEqual(n, 2)
  assertNil(Skin.__pending[region], "nothing pending")
  -- A frame that takes no child (a forbidden frame: CreateFrame raises over it) paints at once too.
  local forbidden = m.CreateFrame("Frame")
  local make = m.CreateFrame
  m.CreateFrame = function(kind, name, parent, ...)
    if parent == forbidden then error("forbidden") end
    return make(kind, name, parent, ...)
  end
  Skin.prim.Shell(OWNER, forbidden)
  forbidden:Hide()
  n = 0
  local ok, err = pcall(Skin.Repaint, Skin, OWNER)
  m.CreateFrame = make
  assertTrue(ok, tostring(err))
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
  intoView(f)
  assertEqual(#seen, 0, "B's fresh paint cleared the mark")
end)

test("skin repaint shown: a host's SetScript(\"OnShow\") after the mark still paints the frame on show", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local f = button(m)
  S.Button(f)
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  local hostRan = 0
  f:SetScript("OnShow", function() hostRan = hostRan + 1 end)   -- the host's own, set late
  -- red under the HookScript watch: the host's SetScript dropped the hook and the frame kept the old skin
  intoView(f)
  assertEqual(hostRan, 1, "the host's OnShow ran")
  assertEqual(bg(m, f), F.tok(Skin, "obsidian", "btn.bg"), "and the frame wears the new skin")
  assertNil(Skin.__pending[f], "the mark is cleared")
end)

test("skin repaint shown: the watcher is the library's own, outside the host's scripts and fades", function()
  local m, Skin = F.env()
  local S = F.owner(Skin, OWNER)
  local f = button(m)
  S.Button(f)
  f:Hide()
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  local w = Skin.__showWatch[f]
  assertTrue(w ~= nil and select(1, f:GetChildren()) == w, "a child of the frame")
  assertTrue(Skin.__ours[w] == true, "marked as the library's, so no fade or region walk takes it")
  assertNil(f:GetScript("OnShow"), "the frame's own OnShow is untouched")
end)
