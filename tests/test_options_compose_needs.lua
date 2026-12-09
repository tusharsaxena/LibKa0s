-- tests/test_options_compose_needs.lua — OptionsCompose minor 22: `needs`, the dependent-row tail on
-- the group composers.
--
-- options-ui-§21 *Dependent rows* asks a row that does nothing unless another is on to end its
-- tooltip "Needs <label>.", and a composed row keeps the composer's words, so through minor 21 a
-- FontGroup or ColorPair under a host switch had no legal way to carry that tail (options-ui-§16
-- allows `tooltips` only where the canonical words misdescribe the wiring; anti-pattern #106). Minor
-- 22 takes `spec.needs = { label = "<exact parent label>", where = "<Page> > <Tab>" }`, or the
-- shorthand `needs = "<label>"`, and appends " Needs <label>." (or " Needs <label> (<where>).") to
-- every row the composer emits, after the class-color sentence on a swatch and after a `tooltips`
-- override. `extra` rows are the host's and are not touched; no `disabledIf` is set (G-29 of
-- Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/, LG-04). A NO MOCK suite like
-- test_options_compose_tooltips.lua.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local Golden  = dofile("tests/fixture_compose_golden.lua")

local O = Fixture.new()
local NOTE = O.CLASS_COLOR_NOTE
local TAIL = " Needs Enable flyout."

--- A spec on page "p", group "g", with `extra`'s fields laid over it.
local function spec(extra)
  local out = { page = "p", group = "g" }
  for k, v in pairs(extra or {}) do out[k] = v end
  return out
end

--- The row carrying `path`, or nil.
local function rowAt(rows, path)
  for _, row in ipairs(rows) do
    if row.path == path then return row end
  end
end

--- True when `s` ends with `tail`.
local function endsWith(s, tail)
  return type(s) == "string" and s:sub(-#tail) == tail
end

local GROUPS = {
  { name = "ColorPair", make = function(s) return O.ColorPair(s) end },
  { name = "FontGroup", make = function(s) return O.FontGroup(s) end },
  { name = "BorderGroup", make = function(s) return O.BorderGroup(s) end },
  { name = "BorderGroup/show", make = function(s) s.show = true; return O.BorderGroup(s) end },
  { name = "BarGroup", make = function(s) return O.BarGroup(s) end },
  { name = "PositionBlock", make = function(s) return (O.PositionBlock(s)) end },
}

test("compose needs: every row each group composer emits ends with the tail, companions included", function()
  -- red under: compose minor 21, which reads no `needs`.
  for _, g in ipairs(GROUPS) do
    local plain = g.make(spec())
    local rows = g.make(spec{ needs = { label = "Enable flyout" } })
    assertEqual(#rows, #plain, g.name .. ": the same rows")
    for i, row in ipairs(rows) do
      assertEqual(row.tooltip, plain[i].tooltip .. TAIL, g.name .. " " .. tostring(row.path))
    end
  end
end)

test("compose needs: the string shorthand is the label", function()
  -- red under: only the table form read.
  local a = Golden.serialize(O.FontGroup(spec{ needs = "Enable flyout" }))
  assertEqual(a, Golden.serialize(O.FontGroup(spec{ needs = { label = "Enable flyout" } })))
  assertTrue(endsWith(rowAt(O.FontGroup(spec{ needs = "Enable flyout" }), "fontSize").tooltip, TAIL))
end)

test("compose needs: on a swatch the tail follows the class-color sentence", function()
  -- red under: the tail placed before CLASS_COLOR_NOTE, which splits options-ui-§17's sentence off.
  local rows = O.ColorPair(spec{ needs = "Enable flyout" })
  assertEqual(rowAt(rows, "color").tooltip, "The color. " .. NOTE .. TAIL)
  local font = O.FontGroup(spec{ needs = "Enable flyout" })
  assertEqual(rowAt(font, "fontColor").tooltip, "The color the text is drawn in. " .. NOTE .. TAIL)
end)

test("compose needs: a tooltips override comes first, then the tail", function()
  -- red under: the tail lost under the override, or written before it.
  local rows = O.BarGroup(spec{ needs = "Enable bars",
    tooltips = { barAlpha = "How opaque the whole frame is.", barColor = "The frame's color." } })
  assertEqual(rowAt(rows, "barAlpha").tooltip, "How opaque the whole frame is. Needs Enable bars.")
  assertEqual(rowAt(rows, "barColor").tooltip, "The frame's color. " .. NOTE .. " Needs Enable bars.")
end)

test("compose needs: `where` names the parent's place in parentheses", function()
  -- red under: the location dropped, or written outside the sentence.
  local rows = O.FontGroup(spec{ needs = { label = "Enable flyout", where = "Macros > Flyout" } })
  assertEqual(rowAt(rows, "fontSize").tooltip,
    "Height of the text, in points. Needs Enable flyout (Macros > Flyout).")
  -- An empty or non-string `where` is no location.
  rows = O.FontGroup(spec{ needs = { label = "Enable flyout", where = "" } })
  assertTrue(endsWith(rowAt(rows, "fontSize").tooltip, TAIL))
end)

test("compose needs: nil, empty or non-string labels emit byte-identical rows", function()
  -- red under: a tail of " Needs ." or " Needs nil.", or a field written onto the rows.
  local plain = Golden.serialize(O.FontGroup(spec()))
  for _, bad in ipairs({ "", 7, true, { label = "" }, { label = 7 }, {} }) do
    assertEqual(Golden.serialize(O.FontGroup(spec{ needs = bad })), plain, tostring(bad))
  end
end)

test("compose needs: extra rows are the host's and are left alone", function()
  -- red under: the tail reaching a hand-written row, whose words the host writes.
  local rows = O.BorderGroup(spec{ needs = "Enable flyout",
    extra = { { path = "borderOffset", type = "number", label = "Border offset", tooltip = "Inset." } } })
  assertEqual(rowAt(rows, "borderOffset").tooltip, "Inset.")
end)

test("compose needs: the tail sets no disabledIf; it is wording only", function()
  -- red under: `needs` disabling rows, which options-ui-§21 keeps a separate act.
  local plain = O.FontGroup(spec())
  local rows = O.FontGroup(spec{ needs = "Enable flyout" })
  for i, row in ipairs(rows) do
    assertEqual(row.disabledIf, plain[i].disabledIf, tostring(row.path))
  end
end)

test("compose needs: MasterControls ignores it", function()
  -- red under: the tail reaching the Master controls block, which has no parent switch.
  local base = { page = "general", addonName = "X" }
  local plain = Golden.serialize(O.MasterControls(base))
  base.needs = "Enable X"
  assertEqual(Golden.serialize(O.MasterControls(base)), plain)
end)

test("compose needs: the spec is never written", function()
  -- red under: the composer normalizing `needs` onto the host's table.
  local s = spec{ needs = { label = "Enable flyout" } }
  O.FontGroup(s)
  assertEqual(s.needs.label, "Enable flyout")
  assertNil(s.needs.where)
end)

test("compose needs: OptionsCompose is at minor 22 or later", function()
  -- red under: the change landing without its bump, which no vendored copy would pick up.
  assertTrue(T.options.MODULES.OptionsCompose >= 22)
end)
