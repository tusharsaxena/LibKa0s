-- tests/test_options_compose_skin.lua — the group composers follow the skin on request
-- (OptionsCompose minor 12, OptionsWidgets minor 35, Skin minor 3; LK-07 of Ka0sAddonsCommonTasks
-- docs/2026-10-25-SKINNING, the plan review's resolution of the owner's ruling R3).
--
-- A suite of its own: tests/test_options_compose.lua was in the band when these were written, and
-- has since peeled its record-backed arm to tests/test_options_compose_arm.lua.
--
-- What is pinned:
--
--   * WITH `fromSkin = false`, FontGroup / BorderGroup / BarGroup emit the rows minor 11 emitted, the
--     picker defaults aside (Ka0s Default's since minor 17). Through minor 19 that was the block with
--     no `fromSkin`; since minor 20 (LibKa0s#97) no `fromSkin` is `fromSkin = true`, and the color and
--     shadow companions that come with it are tests/test_options_compose_follow.lua's.
--   * WITH IT, one companion bool `<key>FromSkin` follows the canonical rows (default true since minor 17, on a
--     line of its own); the picker is disabled while it is set and shows the skin's value, and the
--     companion writes and clears through the host's seam like any row.
--   * NO SENTINEL REACHES A LIST: the picker's values (the CLI's allowed values) are unchanged.
--   * Skin.ResetToSkin sets a companion to true rather than writing the sentinel into a pick.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local Skin = T.skin

local OWNER = "ComposeSkinHost"

local function paths(rows)
  local out = {}
  for i, r in ipairs(rows) do out[i] = r.path or r.field end
  return table.concat(out, ",")
end

local function rowAt(rows, path)
  for _, r in ipairs(rows) do if (r.path or r.field) == path then return r end end
  return nil
end

--- An instance whose descriptor names `owner`, over a plain store.
local function host(owner)
  local O, rec = Fixture.new({ addonName = owner })
  return O, rec
end

--- Every field of a row but its closures, as one comparable string.
local function shape(rows)
  local out = {}
  for _, r in ipairs(rows) do
    local keys = {}
    for k, v in pairs(r) do
      if type(v) ~= "function" and type(v) ~= "table" then keys[#keys + 1] = k .. "=" .. tostring(v) end
    end
    table.sort(keys)
    out[#out + 1] = table.concat(keys, ";")
  end
  return table.concat(out, "\n")
end

test("compose skin: the font and texture companions say where the skin is set; the border's does not", function()
  -- red under: compose minor 21, whose companions never said where the skin override lives (LG-05,
  -- G-47 of Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/). The Skin tab has no border
  -- override to point at, so Use the skin's border keeps its words.
  local O = Fixture.new({ addonName = OWNER })
  local function tipOf(rows, path)
    for _, r in ipairs(rows) do if r.path == path then return r.tooltip end end
  end
  assertEqual(tipOf(O.FontGroup({ prefix = "t." }), "t.fontFromSkin"),
    "Draw this text in the skin's font. The font picker is not read while this is on. The skin and its "
    .. "font are set on the General page > Skin.")
  assertEqual(tipOf(O.BarGroup({ prefix = "b." }), "b.barTextureFromSkin"),
    "Draw this bar in the skin's texture. The texture picker is not read while this is on. The skin and "
    .. "its texture are set on the General page > Skin.")
  local border = tipOf(O.BorderGroup({ prefix = "b." }), "b.borderStyleFromSkin")
  assertTrue(border ~= nil, "the border companion was emitted")
  assertNil(border:find("General page", 1, true), "borderStyle unchanged")
end)

test("compose skin: OptionsCompose is at minor 12 or later, and OptionsWidgets at 35 or later", function()
  assertTrue(T.options.MODULES.OptionsCompose >= 12)
  assertTrue(T.options.MODULES.OptionsWidgets >= 35)
end)

test("compose skin: fromSkin = false emits exactly the rows the three groups did", function()
  local O = host(OWNER)
  local function spec(prefix) return { prefix = prefix, fromSkin = false } end
  assertEqual(paths(O.FontGroup(spec("t."))),
    "t.font,t.fontSize,t.fontColor,t.useClassColorFont,t.fontFlags,t.fontShadow")
  assertEqual(paths(O.BorderGroup(spec("b."))), "b.borderStyle,b.borderSize,b.borderColor,b.useClassColorBorder")
  assertEqual(paths(O.BarGroup(spec("r."))), "r.barTexture,r.barAlpha,r.barColor,r.useClassColorBar")
  for _, r in ipairs(O.FontGroup(spec("t."))) do
    assertNil(r.disabledIf, (r.path or "?") .. " carries no disabledIf")
    assertNil(r.skinValue, (r.path or "?") .. " carries no skinValue")
  end
  assertEqual(shape(O.FontGroup({ prefix = "t.", fromSkin = true })), shape(O.FontGroup({ prefix = "t." })),
    "since compose minor 20 no fromSkin is fromSkin = true")
end)

test("compose skin: fromSkin appends one companion per picker, after the canonical rows", function()
  local O = host(OWNER)
  local font = O.FontGroup({ prefix = "t.", fromSkin = true })
  assertEqual(paths(font),
    "t.font,t.fontSize,t.fontColor,t.useClassColorFont,t.fontFlags,t.fontShadow,t.fontFromSkin,"
      .. "t.fontColorFromSkin,t.fontShadowFromSkin", "the picker's first, then the color's and the shadow's (minor 20)")
  local c = rowAt(font, "t.fontFromSkin")
  assertEqual(c.type, "bool")
  assertEqual(c.label, "Use the skin's font")
  assertEqual(c.default, true, "FS-D1: it starts on")
  assertTrue(c.startsLine, "on a line of its own")
  assertEqual(rowAt(font, "t.font").disabledIf, "t.fontFromSkin", "the picker follows its companion")
  assertEqual(paths(O.BorderGroup({ prefix = "b.", fromSkin = true })),
    "b.borderStyle,b.borderSize,b.borderColor,b.useClassColorBorder,b.borderStyleFromSkin,b.borderColorFromSkin")
  assertEqual(rowAt(O.BorderGroup({ prefix = "b.", fromSkin = true }), "b.borderStyleFromSkin").label,
    "Use the skin's border")
  assertEqual(paths(O.BarGroup({ prefix = "r.", fromSkin = true })),
    "r.barTexture,r.barAlpha,r.barColor,r.useClassColorBar,r.barTextureFromSkin,r.barColorFromSkin")
  assertEqual(rowAt(O.BarGroup({ prefix = "r.", fromSkin = true }), "r.barTextureFromSkin").label,
    "Use the skin's texture")
end)

test("compose skin: the canonical rows are unchanged beside the companion, and so is every list", function()
  local O = host(OWNER)
  local plain = O.FontGroup({ prefix = "t." })
  local skinned = O.FontGroup({ prefix = "t.", fromSkin = true })
  for i, r in ipairs(plain) do
    local s = skinned[i]
    assertEqual(s.path, r.path)
    assertEqual(s.label, r.label)
    assertEqual(s.default, r.default)
    assertEqual(type(s.values), type(r.values))
  end
  local picker = rowAt(skinned, "t.font")
  local list = type(picker.values) == "function" and picker.values() or picker.values
  for k, v in pairs(list or {}) do
    assertTrue(k ~= Skin.FROM_SKIN and v ~= Skin.FROM_SKIN, "no sentinel in the media list")
  end
end)

test("compose skin: omit and keys reach the companion like any canonical leaf", function()
  local O = host(OWNER)
  local rows = O.FontGroup({ prefix = "t.", fromSkin = true, omit = { fontFromSkin = true } })
  assertNil(rowAt(rows, "t.fontFromSkin"), "omitted")
  assertNil(rowAt(rows, "t.font").disabledIf, "and then the picker is not governed by it")
  local renamed = O.FontGroup({ prefix = "t.", fromSkin = true, keys = { font = "face" } })
  assertTrue(rowAt(renamed, "t.faceFromSkin") ~= nil, "the companion takes the picker's renamed key")
  assertEqual(rowAt(renamed, "t.face").disabledIf, "t.faceFromSkin")
end)

--- The widget labeled `label` anywhere under `w`.
local function widget(w, label)
  if type(w) ~= "table" then return nil end
  if w.labelText == label then return w end
  for _, c in ipairs(w.children or {}) do
    local found = widget(c, label)
    if found then return found end
  end
  return nil
end

local seq = 0

test("compose skin: the picker shows the skin's value while its companion is set, its own otherwise",
  function()
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local O, rec = host(OWNER)
  local picker = rowAt(O.FontGroup({ prefix = "t.", fromSkin = true }), "t.font")
  rec.store["t.font"] = "Ka0s Expressway"
  assertNil(picker.skinValue(picker), "companion unset: the stored pick shows")
  rec.store["t.fontFromSkin"] = true
  assertEqual(picker.skinValue(picker), Skin:Token(OWNER, "hud.font"), "companion set: the skin's font")
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(picker.skinValue(picker), Skin:ResolveSkin("obsidian")["hud.font"], "read at call time")
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
end)

test("compose skin: while the owner ignores fonts the font picker shows the stored face (R-1)",
  function()
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local O, rec = host(OWNER)
  local store = rec.store
  local rows = O.FontGroup({ prefix = "i.", fromSkin = true, page = "general", group = "Text" })
  local picker = rowAt(rows, "i.font")
  store["i.font"], store["i.fontFromSkin"] = "Ka0s Expressway", true
  Skin:SetIgnore(OWNER, nil, true)
  assertNil(picker.skinValue(picker), "ignored: no skin value, so the stored pick shows")
  seq = seq + 1
  local ctx = O.CreatePanel("ComposeSkin" .. seq, "Compose skin", {})
  O.RenderRows(ctx, rows)
  local w = widget(ctx.scroll, picker.label)
  assertTrue(w ~= nil, "rendered")
  assertEqual(w.value, "Ka0s Expressway", "showing the stored face")
  assertTrue(w.disabled, "still disabled while the companion is set (D-09)")
  Skin:SetIgnore(OWNER, nil, false)
  assertEqual(picker.skinValue(picker), Skin:Token(OWNER, "hud.font"), "off again: the skin's face")
end)

test("compose skin: a rendered picker is disabled while the companion is set and the companion writes",
  function()
  local O, rec = host(OWNER)
  local store = rec.store
  local rows = O.BarGroup({ prefix = "r.", fromSkin = true, page = "general", group = "Bar" })
  seq = seq + 1
  local ctx = O.CreatePanel("ComposeSkin" .. seq, "Compose skin", {})
  store["r.barTexture"] = "Smooth"
  O.RenderRows(ctx, rows)
  local picker = widget(ctx.scroll, "Bar texture")
  local companion = widget(ctx.scroll, "Use the skin's texture")
  assertTrue(picker ~= nil and companion ~= nil, "both rendered")
  assertFalse(picker.disabled == true, "companion unset: the picker is live")
  assertEqual(picker.value, "Smooth", "showing the stored pick")
  companion:__fire("OnValueChanged", true)
  assertEqual(store["r.barTextureFromSkin"], true, "the companion writes through the host's seam")
  assertTrue(picker.disabled, "and the picker is disabled")
  assertEqual(picker.value, Skin:Token(OWNER, "bar.texture"), "showing the skin's texture")
  assertEqual(store["r.barTexture"], "Smooth", "the stored pick is untouched")
  companion:__fire("OnValueChanged", false)
  assertEqual(store["r.barTextureFromSkin"], false, "and clears")
  assertFalse(picker.disabled)
  assertEqual(picker.value, "Smooth")
end)

test("compose skin: a record-backed group reads its companion from the record", function()
  local rec = { barTexture = "Smooth" }
  local O = host(OWNER)
  local rows = O.BarGroup({ fromSkin = true, bind = {
    record = function() return rec end, set = function(field, value) rec[field] = value end } })
  local picker, companion = rowAt(rows, "barTexture"), rowAt(rows, "barTextureFromSkin")
  assertTrue(companion ~= nil and companion.path == nil, "the companion is a record field")
  assertNil(picker.skinValue(picker))
  companion.set(true)
  assertEqual(rec.barTextureFromSkin, true)
  assertEqual(picker.skinValue(picker), Skin:Token(OWNER, "bar.texture"))
end)

test("compose skin: ResetToSkin sets companions to true and never writes the sentinel into a pick",
  function()
  local profile = { t = { font = "Ka0s Expressway", fontFromSkin = false, color = { 1, 0, 0, 1 } },
                    b = { borderStyleFromSkin = false }, size = 12 }
  local n = Skin.ResetToSkin(profile, { "t.font", "b.borderStyleFromSkin", "t.color", "size" })
  assertEqual(n, 4)
  assertEqual(profile.t.font, "Ka0s Expressway", "the pick is kept")
  assertEqual(profile.t.fontFromSkin, true, "its companion is set")
  assertEqual(profile.b.borderStyleFromSkin, true, "a companion named directly is set to true")
  assertEqual(profile.t.colorFromSkin, true, "a color still takes its companion")
  assertEqual(profile.size, Skin.FROM_SKIN, "a key with no companion still takes the sentinel")
end)

test("compose skin: Skin is at minor 3 or later", function()
  assertTrue(Skin.MINOR >= 3)
end)

-- ── the icon family (OptionsCompose minor 13, LK-04 of Ka0sAddonsCommonTasks
-- docs/2026-10-29-SKINNING_ROLLOUT, gap DW-G14) ──────────────────────────────────────────────

test("compose skin: OptionsCompose is at minor 13 or later", function()
  assertTrue(T.options.MODULES.OptionsCompose >= 13)
end)

test("compose skin: BorderGroup fromSkin = 'icon' emits the same rows as fromSkin = true", function()
  local O = host(OWNER)
  local bar = O.BorderGroup({ prefix = "b.", fromSkin = true })
  local icon = O.BorderGroup({ prefix = "b.", fromSkin = "icon" })
  assertEqual(paths(icon), paths(bar), "one companion, after the canonical four")
  assertEqual(rowAt(icon, "b.borderStyleFromSkin").label, "Use the skin's border")
  assertEqual(rowAt(icon, "b.borderStyleFromSkin").default, true)
  assertEqual(rowAt(icon, "b.borderStyle").disabledIf, "b.borderStyleFromSkin")
  assertTrue(rowAt(icon, "b.borderStyleFromSkin").tooltip:find("thickness", 1, true) ~= nil,
    "the icon companion says it governs the thickness too")
end)

test("compose skin: the bar family is unchanged; the icon family also governs the thickness", function()
  local O = host(OWNER)
  local bar = O.BorderGroup({ prefix = "b.", fromSkin = true })
  assertNil(rowAt(bar, "b.borderSize").disabledIf, "fromSkin = true leaves the thickness the player's")
  assertNil(rowAt(bar, "b.borderSize").skinValue)
  assertEqual(rowAt(bar, "b.borderStyleFromSkin").tooltip,
    "Draw this border in the skin's border style. A skin with no border style of its own "
      .. "leaves it to the border picker and Show border.",
    "minor 18's words: None defers")
  local icon = O.BorderGroup({ prefix = "b.", fromSkin = "icon" })
  assertEqual(rowAt(icon, "b.borderSize").disabledIf, "b.borderStyleFromSkin", "the thickness follows too")
  assertTrue(type(rowAt(icon, "b.borderSize").skinValue) == "function")
end)

test("compose skin: the icon family's pickers show the skin's icon border while the companion is set",
  function()
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local O, rec = host(OWNER)
  local rows = O.BorderGroup({ prefix = "i.", fromSkin = "icon" })
  local style, size = rowAt(rows, "i.borderStyle"), rowAt(rows, "i.borderSize")
  rec.store["i.borderStyle"], rec.store["i.borderSize"] = "Blizzard Tooltip", 6
  assertNil(style.skinValue(style), "companion unset: the stored style shows")
  assertNil(size.skinValue(size), "and the stored size")
  rec.store["i.borderStyleFromSkin"] = true
  assertEqual(style.skinValue(style), Skin:Token(OWNER, "icon.borderStyle"), "the skin's icon border style")
  assertEqual(style.skinValue(style), "Solid", "Ka0s Default's")
  assertEqual(size.skinValue(size), 1, "Ka0s Default's 1px (R3-FIX)")
  Skin:SetChoice(OWNER, "ka0s", "obsidian")
  assertEqual(size.skinValue(size), Skin:ResolveSkin("obsidian")["icon.borderSize"], "read at call time")
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
  local bar = rowAt(O.BorderGroup({ prefix = "i.", fromSkin = true }), "i.borderStyle")
  Skin:SetChoice(OWNER, "ka0s", "wow")
  assertEqual(bar.skinValue(bar), Skin:Token(OWNER, "bar.borderStyle"), "fromSkin = true still reads the bar's")
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
end)

test("compose skin: a rendered icon-family thickness slider is disabled with the style picker", function()
  local O, rec = host(OWNER)
  local store = rec.store
  local rows = O.BorderGroup({ prefix = "i.", fromSkin = "icon", page = "general", group = "Icons" })
  seq = seq + 1
  local ctx = O.CreatePanel("ComposeSkinIcon" .. seq, "Compose skin icon", {})
  store["i.borderSize"] = 6
  O.RenderRows(ctx, rows)
  local slider = widget(ctx.scroll, "Border thickness (px)")
  local companion = widget(ctx.scroll, "Use the skin's border")
  assertTrue(slider ~= nil and companion ~= nil, "both rendered")
  assertFalse(slider.disabled == true, "companion unset: the slider is live")
  companion:__fire("OnValueChanged", true)
  assertTrue(slider.disabled, "the slider is disabled")
  assertEqual(slider.value, Skin:Token(OWNER, "icon.borderSize"), "showing the skin's thickness")
  assertEqual(store["i.borderSize"], 6, "the stored thickness is untouched")
end)

-- ── starting on the skin (OptionsCompose minor 17, FS-D1 of Ka0sAddonsCommonTasks
-- docs/2026-11-01-FULL_SKINNING, cause D1) ───────────────────────────────────────────────────

test("compose skin: OptionsCompose is at minor 17 or later", function()
  assertTrue(T.options.MODULES.OptionsCompose >= 17)
end)

test("compose skin: every family's companion starts on", function()
  local O = host(OWNER)
  assertEqual(rowAt(O.FontGroup({ prefix = "t.", fromSkin = true }), "t.fontFromSkin").default, true)
  assertEqual(rowAt(O.BorderGroup({ prefix = "b.", fromSkin = true }), "b.borderStyleFromSkin").default, true)
  assertEqual(rowAt(O.BorderGroup({ prefix = "b.", fromSkin = "bar" }), "b.borderStyleFromSkin").default, true)
  assertEqual(rowAt(O.BorderGroup({ prefix = "b.", fromSkin = "icon" }), "b.borderStyleFromSkin").default, true)
  assertEqual(rowAt(O.BarGroup({ prefix = "r.", fromSkin = true }), "r.barTextureFromSkin").default, true)
end)

test("compose skin: a host's own default still wins, which is how a row stays put until its addon moves",
  function()
  local O = host(OWNER)
  local rows = O.FontGroup({ prefix = "t.", fromSkin = true,
    defaults = { fontFromSkin = false, font = "Ka0s Expressway" } })
  assertEqual(rowAt(rows, "t.fontFromSkin").default, false)
  assertEqual(rowAt(rows, "t.font").default, "Ka0s Expressway")
  assertEqual(rowAt(rows, "t.font").disabledIf, "t.fontFromSkin", "still governed")
end)

test("compose skin: the pickers start on Ka0s Default's own values, with or without a companion", function()
  local O = host(OWNER)
  local ka0s = Skin:ResolveSkin("ka0s")
  for _, fromSkin in ipairs({ false, true }) do
    local spec = function(prefix) return { prefix = prefix, fromSkin = fromSkin } end
    assertEqual(rowAt(O.FontGroup(spec("t.")), "t.font").default, ka0s["hud.font"])
    assertEqual(rowAt(O.BorderGroup(spec("b.")), "b.borderStyle").default, ka0s["bar.borderStyle"])
    assertEqual(rowAt(O.BarGroup(spec("r.")), "r.barTexture").default, ka0s["bar.texture"])
    assertEqual(rowAt(O.FontGroup(spec("t.")), "t.fontSize").default, ka0s["hud.fontSize"])
    assertEqual(rowAt(O.BorderGroup(spec("b.")), "b.borderSize").default, ka0s["bar.borderSize"])
    -- Font flags: typed under the opt-out, From skin with the block (compose minor 20); From skin
    -- resolves to the skin's own outline through S.FontFlags.
    assertEqual(rowAt(O.FontGroup(spec("t.")), "t.fontFlags").default, fromSkin and Skin.FROM_SKIN or ka0s["hud.outline"])
  end
end)

test("compose skin: a skin's None leaves the bar's rows live, showing the player's", function()
  -- red under: a disabled row showing None over a stored style that draws.
  local O, rec = host(OWNER)
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local rows = O.BorderGroup({ prefix = "n.", fromSkin = "bar", show = true })
  local style, size, show = rowAt(rows, "n.borderStyle"), rowAt(rows, "n.borderSize"), rowAt(rows, "n.borderShow")
  rec.store["n.borderStyleFromSkin"] = true
  assertEqual(Skin:Token(OWNER, "bar.borderStyle"), "None")
  assertFalse(style.disabledIf(style), "the picker is live")
  assertFalse(size.disabledIf(size), "the thickness too")
  assertFalse(show.disabledIf(show), "and Show border")
  assertNil(style.skinValue(style), "the stored style shows")
  assertNil(size.skinValue(size), "the stored size")
  assertNil(show.skinValue(show), "the stored toggle")
end)

test("compose skin: a real style disables the bar's rows and Show border reads true", function()
  -- red under: Show border offered while the skin's style draws whatever it says.
  local O, rec = host(OWNER)
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local rows = O.BorderGroup({ prefix = "n.", fromSkin = "bar", show = true })
  local style, show = rowAt(rows, "n.borderStyle"), rowAt(rows, "n.borderShow")
  rec.store["n.borderStyleFromSkin"] = true
  Skin:SetChoice(OWNER, "ka0s", "contrast")
  local realDisabled, realShown = show.disabledIf(show), show.skinValue(show)
  local styleOff = style.disabledIf(style)
  rec.store["n.borderStyleFromSkin"] = false
  local offDisabled = show.disabledIf(show)
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
  assertTrue(realDisabled, "Show border is not read")
  assertTrue(realShown, "and reads true")
  assertTrue(styleOff, "the picker is disabled")
  assertFalse(offDisabled, "a companion off leaves them the player's")
end)

test("compose skin: the icon family keeps its plain companion path", function()
  -- red under: the None deferral reaching a family it was not ruled for.
  local O = host(OWNER)
  local rows = O.BorderGroup({ prefix = "i.", fromSkin = "icon", show = true })
  assertEqual(rowAt(rows, "i.borderStyle").disabledIf, "i.borderStyleFromSkin")
  assertNil(rowAt(rows, "i.borderShow").disabledIf)
end)

test("compose skin: the bar family governs the thickness, and fromSkin = true still does not", function()
  local O, rec = host(OWNER)
  if not Skin:IsOwner(OWNER) then Skin:RegisterOwner(OWNER) end
  local rows = O.BorderGroup({ prefix = "b.", fromSkin = "bar" })
  assertEqual(paths(rows), paths(O.BorderGroup({ prefix = "b.", fromSkin = true })), "the same rows")
  local style, size = rowAt(rows, "b.borderStyle"), rowAt(rows, "b.borderSize")
  assertTrue(rowAt(rows, "b.borderStyleFromSkin").tooltip:find("thickness", 1, true) ~= nil,
    "the companion says it governs the thickness too")
  rec.store["b.borderStyle"], rec.store["b.borderSize"] = "Blizzard Tooltip", 6
  assertNil(size.skinValue(size), "companion unset: the stored size shows")
  rec.store["b.borderStyleFromSkin"] = true
  Skin:SetChoice(OWNER, "ka0s", "wow")
  assertEqual(style.skinValue(style), Skin:Token(OWNER, "bar.borderStyle"))
  assertEqual(size.skinValue(size), Skin:Token(OWNER, "bar.borderSize"))
  assertTrue(size.disabledIf(size), "a real style governs the thickness")
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
  assertEqual(rec.store["b.borderSize"], 6, "the stored thickness is untouched")
  assertEqual(rowAt(O.FontGroup({ prefix = "t.", fromSkin = "bar" }), "t.fontFromSkin").label, "Use the skin's font",
    "a family that names no font leaf is the plain one")
end)

test("compose skin: flagsFromSkin = false leaves Font flags typed, for a host not drawing through S.FontFlags",
  function()
  -- Through minor 19 `fromSkin` alone left the flags typed; minor 20 (SD-LK-97.7, skinning-§6: From
  -- skin is the default for every element) puts them on the skin unless the host opts out.
  local O = host(OWNER)
  local row = rowAt(O.FontGroup({ prefix = "t.", fromSkin = true, flagsFromSkin = false }), "t.fontFlags")
  assertEqual(row.default, "OUTLINE")
  assertNil(row.values["@skin"])
  assertEqual(rowAt(O.FontGroup({ prefix = "t.", fromSkin = true }), "t.fontFlags").default, "@skin")
end)
