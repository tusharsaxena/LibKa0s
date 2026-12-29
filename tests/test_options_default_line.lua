-- tests/test_options_default_line.lua — LibKa0s-Options-1.0's default sentence (OptionsDefaultLine
-- minor 1, LK-168 of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH, LibKa0s#168).
--
-- options-ui-§32 asks a setting's tooltip to say its default. A composer cannot type it: the host may
-- change `row.default` after composing, and the words would then lie. So a composer stamps its rows
-- (`defaultAfter`, the library's own words) and the sentence is worked out at the hover, put right
-- after those words and before whatever the host or the `needs` tail added. Three suites in one: the
-- formatter, the placement, and the library's own composed rows read through a real hover.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil
local bench = dofile("tests/fixture_widgets.lua")("DefaultLineBench").bench
local F = dofile("tests/fixture_callout.lua")

local lib = T.options

--- The tooltip body `row` shows on a hover, drawn by the real widget maker.
--- One bench for every hover: a bench each left 18 MB on the shared mocks, which the leak gate counts.
local shared
local function bodyOf(row)
  shared = shared or { bench() }
  local O, ctx = shared[1], shared[3]
  local w = O.RenderField(ctx, row, O.EnsureScroll(ctx))
  local tip, body = T.mocks.GameTooltip, nil
  local saved = rawget(tip, "AddLine")
  tip.AddLine = function(_, text) body = text end
  local ok, err = pcall(w.__fire, w, "OnEnter")
  tip.AddLine = saved
  assertTrue(ok, tostring(err))
  return body
end

local function byPath(rows)
  local out = {}
  for _, r in ipairs(rows) do out[r.path or r.field or r.key] = r end
  return out
end

local function count(s, needle)
  local n, at = 0, 1
  while true do
    local a, b = s:find(needle, at, true)
    if not a then return n end
    n, at = n + 1, b + 1
  end
end

-- ── the sentence ─────────────────────────────────────────────────────────────────────────────

test("default line: the version and the published words", function()
  assertEqual(lib.MODULES.OptionsDefaultLine, 1)
  assertEqual(lib.DEFAULT_WORDS.LINE, "Default: %s.")
  assertEqual(lib.DEFAULT_WORDS.ON .. "," .. lib.DEFAULT_WORDS.OFF .. "," .. lib.DEFAULT_WORDS.SKIN,
    "on,off,the skin's %s")
end)

local FLAGS = { ["@skin"] = "From skin", OUTLINE = "Outline", THICKOUTLINE = "Thick outline", [""] = "None" }
local CASES = {
  { "a true bool", { type = "bool", default = true }, "Default: on." },
  { "a false bool", { type = "bool", default = false }, "Default: off." },
  { "a full percent", { type = "number", isPercent = true, default = 1 }, "Default: 100%." },
  { "a percent", { type = "number", isPercent = true, default = 0.45 }, "Default: 45%." },
  { "a rounding percent", { type = "number", isPercent = true, default = 0.29 }, "Default: 29%." },
  { "px", { type = "number", default = 12, label = "Font size (px)" }, "Default: 12 px." },
  { "yards", { type = "number", default = 40, label = "Range (yards)" }, "Default: 40 yards." },
  { "degrees", { type = "number", default = 90, label = "Turn (degrees)" }, "Default: 90 degrees." },
  { "seconds with a note", { type = "number", default = 0.25,
    label = "Fade-out duration (seconds, 0 = no fade)" }, "Default: 0.25 seconds." },
  { "s", { type = "number", default = 0.2, label = "Fade-in duration (s)" }, "Default: 0.2 seconds." },
  { "sec, exactly one", { type = "number", default = 1, label = "Hold (sec)" }, "Default: 1 second." },
  { "the last parenthesis", { type = "number", default = 3, label = "Gap (inner) (px)" }, "Default: 3 px." },
  { "an unknown unit", { type = "number", default = 3, label = "Rows (each side)" }, "Default: 3." },
  { "no unit", { type = "number", default = 1, label = "Master scale" }, "Default: 1." },
  { "a negative", { type = "number", default = -1, label = "Y offset (px)" }, "Default: -1 px." },
  { "a key map's label", { type = "string", default = "THICKOUTLINE", values = FLAGS }, "Default: Thick outline." },
  { "the skin's flags", { type = "string", default = "@skin", values = FLAGS }, "Default: From skin." },
  { "an empty stored key", { type = "string", default = "", values = FLAGS }, "Default: None." },
  { "an ordered list's label", { type = "string", default = "b",
    values = { { value = "a", text = "Alpha" }, { value = "b", text = "Beta" } } }, "Default: Beta." },
  { "a list from a function", { type = "string", default = "b",
    values = function() return { b = "Beta" } end }, "Default: Beta." },
  { "a numeric enum", { type = "number", default = 7, label = "Keep (days)",
    values = { { value = 7, text = "7 days" } } }, "Default: 7 days." },
  { "a media key the client has not loaded", { type = "string", dialogControl = "Ka0sMedia_Font",
    default = "Ka0s Prototype", values = { Other = "Other" } }, "Default: Ka0s Prototype." },
  { "a fixed text", { type = "bool", defaultText = "off" }, "Default: off." },
  { "a swatch on the skin", { type = "color", default = { r = 1 },
    defaultSkin = function() return "color" end }, "Default: the skin's color." },
  { "a picker on the skin", { type = "string", default = "X",
    defaultSkin = function() return "font" end }, "Default: the skin's font." },
  { "a picker off the skin", { type = "string", default = "X",
    defaultSkin = function() return nil end }, "Default: X." },
}

test("default line: each kind of row reads as the control shows it", function()
  for _, c in ipairs(CASES) do assertEqual(lib.__defaultSentence(c[2]), c[3], c[1]) end
end)

test("default line: a row with no plain default says nothing", function()
  local none = {
    ["nil default"] = { type = "bool" },
    ["a map"] = { type = "map", default = {} },
    ["a color"] = { type = "color", default = { r = 1, g = 1, b = 1 } },
    ["a color off the skin"] = { type = "color", default = { 1, 1, 1 }, defaultSkin = function() end },
    ["an empty text box"] = { type = "string", dialogControl = "EditBox", default = "" },
    ["a key the list lacks"] = { type = "string", default = "gone", values = { a = "A" } },
    ["NaN"] = { type = "number", default = 0 / 0 },
  }
  for name, row in pairs(none) do assertNil(lib.__defaultSentence(row), name) end
end)

-- ── the placement ────────────────────────────────────────────────────────────────────────────

local function stamped(body, extra)
  local row = { path = "x", type = "bool", label = "X", default = true, tooltip = body, defaultAfter = "Words." }
  for k, v in pairs(extra or {}) do row[k] = v end
  return row
end

test("default line: it goes after the library's words and before any tail", function()
  assertEqual(bodyOf(stamped("Words.")), "Words. Default: on.")
  assertEqual(bodyOf(stamped("Words. Needs Enable flyout.")), "Words. Default: on. Needs Enable flyout.")
  assertEqual(bodyOf(stamped("Words. Multiplied by Master scale on General > Master controls.")),
    "Words. Default: on. Multiplied by Master scale on General > Master controls.")
end)

test("default line: a body that already says it, or that the host replaced, is unchanged", function()
  assertEqual(bodyOf(stamped("Words. Default: on, for most.")), "Words. Default: on, for most.")
  assertEqual(bodyOf(stamped("The host's own words.")), "The host's own words.")
  assertEqual(bodyOf(stamped(function() return "Words. Now." end)), "Words. Default: on. Now.",
    "a function body the host wrapped round the words")
  assertEqual(bodyOf({ path = "x", type = "bool", label = "X", default = true, tooltip = "Hand-written." }),
    "Hand-written.", "no stamp, no sentence")
end)

test("default line: the legacy desc field is read too", function()
  assertEqual(bodyOf({ path = "x", type = "bool", label = "X", default = false, desc = "Words.",
    defaultAfter = "Words." }), "Words. Default: off.")
end)

test("default line: a values function that raises costs the sentence, never the words", function()
  assertEqual(lib.__withDefault({ type = "string", default = "a", defaultAfter = "Words.",
    values = function() error("not loaded") end }, "Words."), "Words.")
end)

test("default line: a secret body is handed back without being read", function()
  local G = getfenv(lib.__withDefault)
  local saved = G.issecretvalue
  G.issecretvalue = function(v) return v == "Words. Secret." end
  local got = lib.__withDefault(stamped("x"), "Words. Secret.")
  G.issecretvalue = saved
  assertEqual(got, "Words. Secret.")
end)

-- ── the composed rows, read through a hover ──────────────────────────────────────────────────

local O = bench()

test("default line: a row changed after composing shows the new default at the next hover", function()
  local row = byPath(O.FontGroup({ page = "p", group = "g" })).fontSize
  assertEqual(bodyOf(row), "Height of the text, in points. Default: 12.")
  row.default = 14
  assertEqual(bodyOf(row), "Height of the text, in points. Default: 14.")
end)

test("default line: a row copied field by field still shows it", function()
  for _, row in ipairs(O.FontGroup({ page = "p", group = "g", needs = "Enable flyout" })) do
    local copy = {}
    for k, v in pairs(row) do copy[k] = v end
    local body = bodyOf(copy)
    assertEqual(body, bodyOf(row), row.path)
    assertEqual(count(body, "Default: "), 1, row.path)
    assertTrue(body:find("Default: .-%. Needs Enable flyout%.$") ~= nil, row.path .. ": " .. body)
  end
end)

test("default line: a picker and a swatch follow their companion's default", function()
  local rows = byPath(O.FontGroup({ page = "p", group = "g" }))
  assertEqual(bodyOf(rows.font), "The face this text is drawn in. Default: the skin's font.")
  assertTrue(bodyOf(rows.fontColor):find("always applies. Default: the skin's color.", 1, true) ~= nil)
  assertTrue(bodyOf(rows.fontFlags):find("Default: From skin.", 1, true) ~= nil)
  rows.fontFromSkin.default, rows.fontColorFromSkin.default = false, false
  assertEqual(bodyOf(rows.font), "The face this text is drawn in. Default: Ka0s Prototype.")
  assertNil(bodyOf(rows.fontColor):find("Default: ", 1, true), "a color that is a color has no sentence")
  local plain = byPath(O.FontGroup({ page = "p", group = "g", fromSkin = false }))
  assertNil(plain.font.defaultSkin, "no companion, no field")
  assertNil(plain.fontColor.defaultSkin)
  local border = byPath(O.BorderGroup({ page = "p", group = "g" }))
  assertEqual(bodyOf(border.borderStyle), "The border texture. Default: the skin's border.")
  assertEqual(bodyOf(border.borderSize), "Border edge width, in pixels. Default: 1 px.")
  assertEqual(bodyOf(byPath(O.BarGroup({ page = "p", group = "g" })).barTexture),
    "The bar's fill texture. Default: the skin's texture.")
end)

test("default line: a companion the host declares itself answers for the swatch", function()
  local mine = { path = "fontFromSkin", type = "bool", label = "Mine", default = false, tooltip = "Mine." }
  local rows = byPath(O.FontGroup({ page = "p", group = "g", extra = { mine } }))
  assertEqual(bodyOf(rows.font), "The face this text is drawn in. Default: Ka0s Prototype.")
  assertNil(rows.fontFromSkin.defaultAfter, "an extra row is the host's own and is not stamped")
  assertEqual(bodyOf(rows.fontFromSkin), "Mine.")
end)

test("default line: a tooltip function a host hands a composer is left alone and never raises", function()
  local row = byPath(O.FontGroup({ page = "p", group = "g",
    tooltips = { fontSize = function() return "Live." end } })).fontSize
  assertTrue(type(bodyOf(row)) == "string")
end)

test("default line: a bound row says its default like a stored one", function()
  local rec = { fontSize = 20 }
  local rows = byPath(O.FontGroup({ page = "p", group = "g",
    bind = { record = function() return rec end, set = function(f, v) rec[f] = v end } }))
  assertEqual(bodyOf(rows.fontSize), "Height of the text, in points. Default: 12.")
end)

test("default line: Master controls: the host's note counts as words, and each row says it once", function()
  local rows = byPath((O.MasterControls({ addonName = "Test Host", page = "general",
    notes = { scale = "Windows keep their size." }, minimapPath = "minimap", testModePath = "state.test",
    isSimMode = function() return false end, toggleSim = function() end })))
  assertEqual(bodyOf(rows.scale), "Scales the whole addon's display. Windows keep their size. Default: 1.")
  assertEqual(bodyOf(rows.alpha), "Opacity of the whole addon's display. Default: 100%.")
  assertEqual(bodyOf(rows.visibility), "When this addon's display is shown at all. Default: Always.")
  for path, row in pairs(rows) do assertEqual(count(bodyOf(row), "Default: "), 1, path) end
end)

test("default line: the debug console row says off and still has no default to write", function()
  local row = byPath((O.MasterControls({ addonName = "Test Host", page = "general" })))["state.debugConsole"]
  assertEqual(bodyOf(row), "Show this session's developer log window. Default: off.")
  assertNil(row.default, "Reset all settings would close the console the player is reading")
end)

test("default line: the Window tab's rows", function()
  local rows = byPath(O.FadeRows({ base = "window" }))
  local L = lib.WINDOW_STRINGS
  assertEqual(bodyOf(rows["window.fade"]), L.FADE_TIP .. " Default: on.")
  assertEqual(bodyOf(rows["window.fadeIn"]), L.FADE_IN_TIP .. " Default: 0.2 seconds.")
  assertEqual(bodyOf(rows["window.fadeOut"]), L.FADE_OUT_TIP .. " Default: 0.2 seconds.")
end)

-- ── the call-out, the waypoint arrow and the verdict ─────────────────────────────────────────

local function byKey(rows)
  local out = {}
  for _, r in ipairs(rows) do out[r.key] = r end
  return out
end

test("default line: the call-out's rows, path-less and as schema rows", function()
  local c = F.newCallout()
  for name, by in pairs({ ["path-less"] = byKey(c:SettingsRows()), schema = byKey(c:SchemaRows("co")) }) do
    local L = T.callout.SETTINGS_STRINGS
    local function same(key, want) assertEqual(bodyOf(by[key]), want, name .. " " .. key) end
    same("alpha", L.ALPHA_TIP .. " Default: 100%.")
    same("tagScale", L.TAG_SCALE_TIP .. " Default: 45%.")
    same("fade", L.FADE_TIP .. " Default: 0.25 seconds.")
    same("size", L.SIZE_TIP .. " Default: 96.")
    same("font", L.FONT_TIP .. " Default: Skin font.")
    same("outline", L.OUTLINE_TIP .. " Default: From skin.")
    same("glowThickness", L.GLOW_THICKNESS_TIP .. " Default: 1 px.")
    same("glowColor", L.GLOW_COLOR_TIP .. " Default: the skin's color.")
    same("colors.number", L.KIND_TIP .. " Default: the skin's color.")
    same("colors.go", L.KIND_TIP)
    same("shadow", L.SHADOW_TIP .. " Default: on.")
  end
end)

test("default line: no call-out or arrow word types its default", function()
  for _, words in ipairs({ T.callout.SETTINGS_STRINGS, T.arrow.SETTINGS_STRINGS, lib.WINDOW_STRINGS }) do
    for key, text in pairs(words) do assertNil(text:find("Default: ", 1, true), key) end
  end
end)

local ARROW_PATHS = { style = "w.style", useSkinColors = "w.skin", farColor = "w.far", nearColor = "w.near",
  scale = "w.scale", alpha = "w.alpha", font = "w.font", fontSize = "w.fontSize", fontColor = "w.fontColor",
  useClassColorFont = "w.class", fontFlags = "w.flags", fontShadow = "w.shadow", textPosition = "w.pos",
  showLabel = "w.label", distanceUnits = "w.units", x = "w.x", y = "w.y", lock = "w.lock" }

test("default line: the arrow's rows say it once, composed by an Options instance or built alone", function()
  local L = T.arrow.SETTINGS_STRINGS
  for name, options in pairs({ alone = false, composed = O }) do
    local by = byKey(T.arrow.SettingsRows({ paths = ARROW_PATHS, page = "p", group = "g", options = options or nil }))
    assertEqual(bodyOf(by.alpha), L.ALPHA_TIP .. " Default: 100%.", name)
    assertEqual(bodyOf(by.style), L.STYLE_TIP .. " Default: Raised.", name)
    assertEqual(bodyOf(by.farColor), L.FAR_TIP .. " Default: the skin's color.", name)
    assertEqual(bodyOf(by.lock), L.LOCK_TIP .. " Default: off.", name)
    assertTrue(bodyOf(by.font):find(" Default: the skin's font.", 1, true) ~= nil, name)
    assertTrue(bodyOf(by.fontColor):find(" Default: the skin's color.", 1, true) ~= nil, name)
    for key, row in pairs(by) do assertEqual(count(bodyOf(row), "Default: "), 1, name .. " " .. key) end
  end
end)

test("default line: the arrow's words in the host's language keep the sentence after them", function()
  local by = byKey(T.arrow.SettingsRows({ paths = ARROW_PATHS, page = "p", group = "g", options = O,
    L = { FONT_COLOR_TIP = "Couleur.", CLASS_COLOR_NOTE = "Note." } }))
  assertEqual(bodyOf(by.fontColor), "Couleur. Note. Default: the skin's color.")
end)

test("default line: the verdict's rows, and its two maps say nothing", function()
  local by = byKey(T.verdict.Settings.Rows({ root = "comparison" }))
  assertTrue(bodyOf(by.scorer):find(" Default: Automatic.", 1, true) ~= nil)
  assertTrue(bodyOf(by.sidegradeBand):find(" Default: 0.", 1, true) ~= nil)
  assertTrue(bodyOf(by.compareOwned):find(" Default: off.", 1, true) ~= nil)
  for _, key in ipairs({ "weights", "undesired" }) do
    assertEqual(lib.__withDefault(by[key], by[key].tooltip), by[key].tooltip, key)
  end
end)
