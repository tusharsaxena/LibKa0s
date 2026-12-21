-- tests/test_tooltip_block_roles.lua — LibKa0s-TooltipBlock-1.0's TooltipBlockRoles (LibKa0s#142,
-- IR-LK-142 of Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140): several rules per tooltip,
-- each at its own line, pooled per tooltip and swept on the clear; the optional heading band; the
-- line-role table (heading, group, row, subrow, rate, note, hint-key, hint-action) with its tokens and
-- size steps, taken from Character Ledger's row tooltip (modules/RowTooltip.lua, RT.TONES and
-- RT.SIZES); RoleColor, RoleText, RoleFont and AppendRoles; and the hot path that allocates nothing.
--
-- The fake tooltip is tests/fixture_tooltip_block.lua's.

local T = _G.LK_TEST
local rawTest, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local mocks = T.mocks

local TB = mocks.LibStub("LibKa0s-TooltipBlock-1.0")
local Core = mocks.LibStub("LibKa0s-Core-1.0")
local Skin = mocks.LibStub("LibKa0s-Skin-1.0")
local F = dofile("tests/fixture_tooltip_block.lua")

local seq = 0
local function block(spec)
  seq = seq + 1
  spec = spec or {}
  spec.name = spec.name or ("TestRolesBlock" .. seq)
  return TB.NewBlock(spec)
end

local tips = {}
local function tip(opts)
  local t = F.tip(opts)
  tips[#tips + 1] = t
  return t
end

local function test(name, fn, opts)
  rawTest("tooltip block roles: " .. name, function()
    local restore = F.install(mocks, opts)
    mocks.__fireTimers()
    local ok, err = pcall(fn)
    mocks.__fireTimers()
    restore()
    for _, t in ipairs(tips) do t:Dispose() end
    tips = {}
    if not ok then error(err, 0) end
  end)
end

-- A colorOf answering one color per token, for assertions; any other token reads gray.
local COLORS = { ["gtip.body"] = { 0.1, 0.2, 0.3 }, ["gtip.value"] = { 0.4, 0.5, 0.6 },
                 ["gtip.title"] = { 0.7, 0.8, 0.9 }, ["t.rule"] = { 0.2, 0.3, 0.4, 0.5 },
                 ["sem.info"] = { 0.3, 0.8, 1 }, ["gtip.emphasis"] = { 1, 1, 0 },
                 ["list.header.bg"] = { 0, 0, 0, 0.35 } }
local function colorOf(token)
  local c = COLORS[token] or { 0.5, 0.5, 0.5, 1 }
  return c[1], c[2], c[3], c[4]
end

local RULE = { token = "t.rule", inset = 6 }

-- A tooltip with `n` lines, each a plain " ".
local function lines(n, opts)
  local t = tip(opts)
  for _ = 1, n do t:AddLine(" ") end
  return t
end

-- ── the file ────────────────────────────────────────────────────────────────────────────────

test("TooltipBlockRoles is published at minor 1, paired on the shell's minor 4", function()
  assertEqual(TB.MINOR, 4)
  assertEqual(TB.MODULES.TooltipBlock, 4)
  assertEqual(TB.MODULES.TooltipBlockRoles, 1)
  assertEqual(TB.__rolesMinor, 1)
  assertEqual(TB.__rolesShellMinor, TB.MINOR, "attached to the live shell")
  assertEqual(TB.BAND_TOKEN, "list.header.bg")
  assertEqual(TB.BAND_INSET, 4)
  assertEqual(TB.BAND_PAD, 2)
end)

-- ── several rules ───────────────────────────────────────────────────────────────────────────

test("Rule draws one hairline per line asked, each hung from its own line", function()
  local t = lines(8)
  t.__scale = 0.8
  local blk = block({ colorOf = colorOf })
  assertTrue(blk:Rule(t, 2, RULE))
  assertTrue(blk:Rule(t, 5, RULE))
  assertTrue(blk:Rule(t, 8, RULE))
  assertEqual(blk:Rules(t), 3, "three rules on one tooltip")
  local a, b, c = blk:RuleAt(t, 2), blk:RuleAt(t, 5), blk:RuleAt(t, 8)
  assertTrue(a and b and c and a ~= b and b ~= c, "three textures")
  assertNil(blk:RuleAt(t, 3), "no rule at a line not asked")
  for _, tex in ipairs({ a, b, c }) do
    assertTrue(tex.__shown, "shown")
    assertTrue(tex.__snap, "pixel snapped")
    assertEqual(tex.__height, Core.PixelSize(t, 1), "one physical pixel")
    assertEqual(tex.__color[4], 0.5, "the token's color")
    assertEqual(tex.__points[1].x, 6); assertEqual(tex.__points[2].x, -6, "inset from each edge")
  end
  -- Each rule's left edge hangs from its own line's left font string.
  local function edgeOf(tex) return tex.__points[1].rel end
  assertTrue(edgeOf(a).__points[2].rel == t:Left(2))
  assertTrue(edgeOf(b).__points[2].rel == t:Left(5))
  assertTrue(edgeOf(c).__points[2].rel == t:Left(8))
  assertNil(blk:RuleOf(t), "the separator is apart: no Separator was claimed")
end)

test("Rule beside the separator: both kept, neither takes the other's texture", function()
  local t = lines(4)
  local blk = block({ colorOf = colorOf })
  blk:Separator(t, 1, RULE)
  blk:Rule(t, 3, RULE)
  assertTrue(blk:RuleOf(t) ~= blk:RuleAt(t, 3))
  assertTrue(blk:RuleOf(t).__shown and blk:RuleAt(t, 3).__shown)
end)

test("Rule defaults to the divider token, the white square and an 8 unit inset", function()
  local t = lines(2)
  local blk = block()
  blk:Rule(t, 2)
  local tex = blk:RuleAt(t, 2)
  local r, _, _, a = Skin:Color("LibKa0s-TooltipBlock-1.0", "divider")
  assertEqual(tex.__texture, TB.RULE_TEXTURE)
  assertEqual(tex.__color[1], r); assertEqual(tex.__color[4], a)
  assertEqual(tex.__points[1].x, 8)
end)

test("a refill at the same lines reuses every texture and sets nothing", function()
  local t = lines(6)
  local blk = block({ colorOf = colorOf })
  blk:Rule(t, 2, RULE); blk:Rule(t, 5, RULE)
  local made = #t.__textures
  local a, b = blk:RuleAt(t, 2), blk:RuleAt(t, 5)
  local sa, sb = a.__sets, b.__sets
  t:ClearLines()
  assertTrue(a.__shown and b.__shown, "the clear does not hide them (no one-frame blink)")
  for _ = 1, 6 do t:AddLine(" ") end
  blk:Rule(t, 2, RULE); blk:Rule(t, 5, RULE)
  mocks.__fireTimers()
  assertEqual(#t.__textures, made, "no texture made on a refill")
  assertTrue(blk:RuleAt(t, 2) == a and blk:RuleAt(t, 5) == b, "each line keeps its texture")
  assertEqual(a.__sets, sa); assertEqual(b.__sets, sb, "a warm claim sets no point or height")
  assertTrue(a.__shown and b.__shown, "claimed again before the sweep")
end)

test("the sweep hides the rules a refill did not claim, and a later fill reuses them", function()
  local t = lines(6)
  local blk = block({ colorOf = colorOf })
  blk:Rule(t, 2, RULE); blk:Rule(t, 4, RULE); blk:Rule(t, 6, RULE)
  local made = #t.__textures
  local first = blk:RuleAt(t, 2)
  local six = blk:RuleAt(t, 6)
  t:ClearLines()
  for _ = 1, 6 do t:AddLine(" ") end
  blk:Rule(t, 2, RULE)
  mocks.__fireTimers()
  assertTrue(first.__shown, "claimed again")
  assertFalse(six.__shown, "unclaimed, so the sweep took it down")
  assertEqual(blk:Rules(t), 1)
  blk:Rule(t, 3, RULE); blk:Rule(t, 5, RULE)
  assertEqual(#t.__textures, made, "the hidden rules are pooled and taken again")
  assertEqual(blk:Rules(t), 3)
end)

test("a hide sweeps every rule; a clear with no refill sweeps them too", function()
  local t = lines(3)
  local blk = block({ colorOf = colorOf })
  blk:Rule(t, 1, RULE); blk:Rule(t, 3, RULE)
  t:Hide()
  mocks.__fireTimers()
  assertFalse(blk:RuleAt(t, 1) ~= nil, "no rule claimed after the hide")
  assertEqual(blk:Rules(t), 0)
  for _, tex in ipairs(t.__textures) do
    if tex.__layer == "ARTWORK" then assertFalse(tex.__shown, "every rule down") end
  end
end)

test("Rule answers false for a forbidden, unnamed or textureless tooltip, a missing line or no line", function()
  local blk = block()
  assertFalse(blk:Rule(tip({ forbidden = true }), 1))
  local unnamed = tip({ unnamed = true })
  unnamed:AddLine(" ")
  assertFalse(blk:Rule(unnamed, 1))
  assertFalse(blk:Rule(tip({ noCreateTexture = true }), 1))
  local t = lines(1)
  assertFalse(blk:Rule(t, nil))
  assertFalse(blk:Rule(t, 0))
  assertEqual(blk:Rules(t), 0)
end)

test("DropRules takes every rule down now; ReleaseAll takes rules and bands down", function()
  local t = lines(4)
  local blk = block({ colorOf = colorOf })
  blk:Rule(t, 1); blk:Rule(t, 3); blk:Band(t, 2)
  local r1, band = blk:RuleAt(t, 1), blk:BandAt(t, 2)
  blk:DropRules(t)
  assertFalse(r1.__shown, "dropped at once")
  assertEqual(blk:Rules(t), 0)
  assertTrue(band.__shown, "DropRules leaves the bands")
  blk:Rule(t, 3)
  blk:DropBands(t)
  assertFalse(band.__shown); assertEqual(blk:Bands(t), 0)
  blk:Band(t, 2)
  blk:ReleaseAll()
  assertEqual(blk:Rules(t), 0); assertEqual(blk:Bands(t), 0)
  for _, tex in ipairs(t.__textures) do
    if tex.__layer ~= "BACKGROUND" then assertFalse(tex.__shown, "every rule and band down") end
  end
end)

test("Repaint paints every rule and band again from the block's colors now", function()
  local c = { 1, 0, 0, 1 }
  local blk = block({ colorOf = function() return c[1], c[2], c[3], c[4] end })
  local t = lines(3)
  blk:Rule(t, 1); blk:Rule(t, 3); blk:Band(t, 2)
  c = { 0, 1, 0, 1 }
  blk:Repaint()
  assertEqual(blk:RuleAt(t, 1).__color[2], 1)
  assertEqual(blk:RuleAt(t, 3).__color[2], 1)
  assertEqual(blk:BandAt(t, 2).__color[2], 1)
end)

test("a skin change repaints the rules of a block whose owner is a skin owner", function()
  local owner = "TestTipRolesOwner"
  Skin:RegisterOwner(owner, { tokens = { ["tbr.rule"] = { default = { 0.3, 0.3, 0.3, 1 }, follow = "divider" } } })
  local t = lines(2)
  local blk = block({ owner = owner })
  blk:Rule(t, 2, { token = "tbr.rule" })
  local tex = blk:RuleAt(t, 2)
  tex.__color = nil
  Skin:__NotifyLooks(owner)
  assertTrue(tex.__color ~= nil, "repainted on the owner's looks change")
  Skin.owners[owner] = nil
end)

-- ── the heading band ────────────────────────────────────────────────────────────────────────

test("Band tints a strip behind a line: inset, centered on it, its font's size plus the pad", function()
  local t = lines(3)
  local blk = block({ colorOf = colorOf })
  assertTrue(blk:Band(t, 2))
  local tex = blk:BandAt(t, 2)
  assertTrue(tex ~= nil and tex.__shown)
  assertEqual(tex.__layer, "BORDER", "under the line's text")
  assertEqual(tex.__texture, TB.RULE_TEXTURE)
  assertEqual(tex.__color[4], 0.35, "list.header.bg by default")
  local h = 12 + TB.BAND_PAD
  assertEqual(tex.__height, h, "the line's font size plus the pad")
  assertEqual(tex.__points[1].x, 4); assertEqual(tex.__points[2].x, -4, "BAND_INSET from each edge")
  assertEqual(tex.__points[1].y, h / 2, "its middle on the line's middle")
  assertTrue(tex.__points[1].rel.__points[2].rel == t:Left(2), "hung from line 2")
  assertEqual(blk:Bands(t), 1)
  assertNil(blk:RuleAt(t, 2), "a band is not a rule")
end)

test("Band takes a token, an inset and a height; several bands on one tooltip", function()
  local t = lines(5)
  local blk = block({ colorOf = colorOf })
  blk:Band(t, 1, { token = "t.rule", inset = 2, height = 20 })
  blk:Band(t, 4, { token = "t.rule", inset = 2, height = 20 })
  local a = blk:BandAt(t, 1)
  assertEqual(a.__height, 20); assertEqual(a.__points[1].x, 2); assertEqual(a.__color[4], 0.5)
  assertEqual(blk:Bands(t), 2)
  t:ClearLines()
  mocks.__fireTimers()
  assertEqual(blk:Bands(t), 0, "swept with the tooltip's clear")
  assertFalse(a.__shown)
end)

-- ── the role table ──────────────────────────────────────────────────────────────────────────

test("the role table: Character Ledger's tokens and size steps", function()
  local S = TB.SIZES
  assertEqual(S.title, 2); assertEqual(S.heading, 1); assertEqual(S.body, 0); assertEqual(S.small, -1)
  local R = TB.ROLES
  local want = {
    heading = { "gtip.title", "gtip.title", 1, true },
    group = { "sem.info", "sem.info", 0 },
    row = { "gtip.body", "gtip.value", 0 },
    subrow = { "gtip.subtle", "gtip.body", 0 },
    rate = { "gtip.muted", "gtip.value", 0 },
    note = { "gtip.footer", "gtip.footer", -1 },
    ["hint-key"] = { "gtip.emphasis", "gtip.muted", -1 },
    ["hint-action"] = { "gtip.muted", "gtip.muted", -1 },
  }
  local n = 0
  for name, spec in pairs(R) do
    n = n + 1
    local w = want[name]
    assertTrue(w ~= nil, "an unexpected role " .. name)
    assertEqual(spec.token, w[1], name .. " token")
    assertEqual(spec.value, w[2], name .. " value")
    assertEqual(spec.size, w[3], name .. " size")
    assertEqual(spec.band == true, w[4] == true, name .. " band")
  end
  assertEqual(n, 8, "eight roles")
end)

test("every role token resolves to a color through the block (Ka0s Default unregistered)", function()
  local blk = block()
  for name, spec in pairs(TB.ROLES) do
    local r = blk:Color(spec.token)
    assertTrue(type(r) == "number", name .. "'s token " .. spec.token)
    local v = blk:Color(spec.value)
    assertTrue(type(v) == "number", name .. "'s value " .. spec.value)
  end
  assertTrue(type(blk:Color(TB.BAND_TOKEN)) == "number", "the band token")
end)

test("RoleColor reads the role's side; an unknown role reads row", function()
  local blk = block({ colorOf = colorOf })
  local r, g, b = blk:RoleColor("group")
  assertEqual(r, 0.3); assertEqual(g, 0.8); assertEqual(b, 1)
  r = blk:RoleColor("row", "right")
  assertEqual(r, 0.4, "row's value side is gtip.value")
  r = blk:RoleColor("nope")
  assertEqual(r, 0.1, "an unknown role reads row (gtip.body)")
end)

test("RoleText wraps text in the role's color escape", function()
  local blk = block({ colorOf = colorOf })
  assertEqual(blk:RoleText("hint-key", "Click"), "|cffffff00Click|r")
  assertEqual(blk:RoleText("row", "x", "right"), "|cff668099x|r")
  local none = block({ colorOf = function() return nil end })
  assertEqual(none:RoleText("row", "plain"), "plain", "no color, the text alone")
end)

test("RoleFont draws a line in its role's size: from a base, or the string's own size", function()
  local t = tip()
  t:AddDoubleLine("Heading", "x"); t:AddLine("note")
  local blk = block()
  assertTrue(blk:RoleFont(t, 1, "heading", 12))
  local _, size = t:Left(1):GetFont()
  assertEqual(size, 13, "base 12, heading one up")
  _, size = t:Right(1):GetFont()
  assertEqual(size, 13, "both sides")
  assertTrue(blk:RoleFont(t, 2, "note"))
  _, size = t:Left(2):GetFont()
  assertEqual(size, 11, "no base: the string's own 12, one down")
  assertFalse(blk:RoleFont(t, 2, "row"), "a step of 0 with no base leaves it alone")
  t:ClearLines()
  _, size = t:Left(1):GetFont()
  assertEqual(size, 12, "the clear puts the font back")
end)

-- ── AppendRoles ─────────────────────────────────────────────────────────────────────────────

test("AppendRoles writes each line in its role's colors, sizes, rules and bands", function()
  local t = tip()
  t:AddLine("the client's own line")
  local blk = block({ colorOf = colorOf })
  local first = blk:AppendRoles(t, {
    { role = "heading", left = "Drops" },
    { role = "row", left = "Linen Cloth", right = "45%" },
    { role = "subrow", left = "    quest", right = "3/10" },
    { rule = true },
    { role = "group", left = "Quests" },
    { role = "row", left = "Meaning", right = "bad", rr = 1, rg = 0, rb = 0 },
    { role = "hint-key", left = "Shift", right = "pin" },
    { left = nil, right = "skipped" },
  }, { base = 12, band = true, rule = RULE })
  assertEqual(first, 2, "NumLines + 1 before the first add")
  assertEqual(t.__n, 8, "seven lines written, the nil-left one skipped")
  local l = t.__lines
  assertEqual(l[2].r, 0.7, "heading in gtip.title")
  assertEqual(l[3].r, 0.1); assertEqual(l[3].rr, 0.4, "row: body and value")
  assertEqual(l[5].text, " ", "a rule's line is a spacer")
  assertTrue(blk:RuleAt(t, 5) ~= nil, "the rule on its spacer")
  assertEqual(l[6].r, 0.3, "group in sem.info")
  assertEqual(l[7].rr, 1, "a meaning color the caller read wins")
  assertEqual(l[8].r, 1); assertEqual(l[8].rr, 0.5, "hint-key: emphasis, muted")
  local _, size = t:Left(2):GetFont()
  assertEqual(size, 13, "heading one up from the base")
  _, size = t:Left(8):GetFont()
  assertEqual(size, 11, "hint one down")
  assertTrue(blk:BandAt(t, 2) ~= nil, "the heading's band")
  assertNil(blk:BandAt(t, 6), "no band on a group")
  assertEqual(blk:Bands(t), 1)
end)

test("AppendRoles without band draws none; with fonts = false sizes nothing; n paints the first n", function()
  local t = tip()
  local blk = block({ colorOf = colorOf })
  local rows = { { role = "heading", left = "A" }, { role = "note", left = "b" }, { role = "row", left = "c" } }
  blk:AppendRoles(t, rows, { fonts = false }, 2)
  assertEqual(t.__n, 2, "only the first two")
  assertEqual(blk:Bands(t), 0)
  local _, size = t:Left(1):GetFont()
  assertEqual(size, 12, "no font drawn")
end)

test("AppendRoles answers true for a secret line count and decorates nothing, false when forbidden", function()
  local blk = block({ colorOf = colorOf })
  local secret = tip({ secretLines = "secret" })
  assertEqual(blk:AppendRoles(secret, { { role = "heading", left = "x" }, { rule = true } }, { band = true }), true)
  assertEqual(blk:Rules(secret), 0); assertEqual(blk:Bands(secret), 0)
  assertFalse(blk:AppendRoles(tip({ forbidden = true }), { { left = "x" } }))
  assertFalse(blk:AppendRoles(tip(), nil))
end)

-- ── the hot path ────────────────────────────────────────────────────────────────────────────

test("a repeat fill allocates nothing (rules, bands, role fonts and colors)", function()
  local t = tip()
  t:AddDoubleLine("Drops", "x"); t:AddLine(" "); t:AddDoubleLine("a", "1"); t:AddLine(" ")
  local blk = block({ colorOf = colorOf })
  local BAND = { inset = 4 }
  local function fill()
    TB.__clearTip(t)   -- the client's clear, without the fixture's own line tables
    blk:RoleFont(t, 1, "heading", 12)
    blk:Band(t, 1, BAND)
    blk:Rule(t, 2, RULE)
    blk:RoleFont(t, 3, "note", 12)
    blk:Rule(t, 4, RULE)
    blk:RoleColor("row", "right")
  end
  fill()
  mocks.__fireTimers()
  fill()
  collectgarbage("collect")
  collectgarbage("stop")
  local before = collectgarbage("count")
  for _ = 1, 500 do fill() end
  local grown = collectgarbage("count") - before
  collectgarbage("restart")
  assertTrue(grown < 1, "grew " .. string.format("%.2f", grown) .. " KB over 500 warm fills")
  assertEqual(blk:Rules(t), 2); assertEqual(blk:Bands(t), 1)
end)
