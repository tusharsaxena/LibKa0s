-- tests/test_options_tooltip_fn.lua — LibKa0s-Options-1.0's function tooltips (OptionsWidgets
-- minor 47, LibKa0s#133, ISS-LK133 of Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP).
--
-- A settings row's tooltip body was a fixed string, so a row whose words depend on state the panel
-- cannot show (which data addon is counting, which method Automatic picked) went stale or named
-- every possibility. From minor 47 a row's `tooltip` (and the legacy `desc`), O.AttachTooltip's
-- third argument, SessionCheckbox's and InlineButtonPair's `spec.tooltip` and a ChoiceGrid cell's
-- `tooltip` may be a function answering a string. It is called on every hover and never at build,
-- under pcall (a raise draws the label alone and is reported once per row through the descriptor's
-- debug sink), and its answer is asked whether it is secret before anything compares it.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil
local bench = dofile("tests/fixture_widgets.lua")("TipFnBench").bench
local Kit = dofile("tests/_kit/framework.lua")

--- Fire `fire` with GameTooltip's SetText and AddLine recorded, in order, as { kind, text, r, g, b,
--- wrap }. Spied on the mock's own methods: the chunk env reads mocks first.
local function hover(fire)
  local tip, seen = T.mocks.GameTooltip, {}
  local saved = { SetText = rawget(tip, "SetText"), AddLine = rawget(tip, "AddLine") }
  tip.SetText = function(_, text, r, g, b) seen[#seen + 1] = { kind = "text", text = text, r = r, g = g, b = b } end
  tip.AddLine = function(_, text, r, g, b, wrap)
    seen[#seen + 1] = { kind = "line", text = text, r = r, g = g, b = b, wrap = wrap }
  end
  local ok, err = pcall(fire)
  tip.SetText, tip.AddLine = saved.SetText, saved.AddLine
  assertTrue(ok, tostring(err))
  return seen
end

local function enter(w) return function() w:__fire("OnEnter") end end

--- A plain AceGUI Label carrying O.AttachTooltip(label, tooltip).
local function attached(O, label, tooltip)
  local w = O.AceGUI:Create("Label")
  O.AttachTooltip(w, label, tooltip)
  return w
end

local function bodyOf(seen)
  for _, s in ipairs(seen) do if s.kind == "line" then return s.text end end
  return nil
end

test("options tooltip fn: a string tooltip draws exactly as before", function()
  local O = bench()
  local seen = hover(enter(attached(O, "Row", "Row tip.")))
  assertEqual(#seen, 2, "the label line and the body line")
  assertEqual(seen[1].kind .. "|" .. seen[1].text, "text|Row")
  assertEqual(seen[2].kind .. "|" .. seen[2].text, "line|Row tip.")
  assertEqual(seen[2].wrap, true, "the body wraps")
end)

test("options tooltip fn: a function tooltip is not called at build", function()
  local O = bench()
  local calls = 0
  attached(O, "Row", function() calls = calls + 1; return "x" end)
  assertEqual(calls, 0)
end)

test("options tooltip fn: a function tooltip is called on every hover, and its answer can change", function()
  local O = bench()
  local calls, word = 0, "first"
  local w = attached(O, "Row", function() calls = calls + 1; return word end)
  assertEqual(bodyOf(hover(enter(w))), "first")
  word = "second"
  assertEqual(bodyOf(hover(enter(w))), "second", "no rebuild between the hovers")
  assertEqual(calls, 2)
end)

test("options tooltip fn: nil, empty or a non-string answer draws the label alone", function()
  local O = bench()
  for _, v in ipairs({ "nil", "", 42, true, {} }) do
    local answer = v
    if v == "nil" then answer = nil end
    local seen = hover(enter(attached(O, "Row", function() return answer end)))
    assertEqual(#seen, 1, "only the label for " .. tostring(v))
    assertEqual(seen[1].text, "Row")
  end
end)

test("options tooltip fn: a raising function draws the label alone and debugs once per row", function()
  local lines = {}
  local O, _, ctx = bench({ debug = function(cat, msg) lines[#lines + 1] = cat .. ":" .. tostring(msg) end })
  local row = { path = "list.elsewhere", type = "bool", label = "Count the bank",
                tooltip = function() error("boom") end }
  local cb = O.RenderField(ctx, row, O.EnsureScroll(ctx))
  for _ = 1, 3 do
    local seen = hover(enter(cb))
    assertEqual(#seen, 1, "the label alone")
    assertEqual(seen[1].text, "Count the bank")
  end
  assertEqual(#lines, 1, "one debug line, not one per hover")
  assertTrue(lines[1]:find("^Cfg:") ~= nil and lines[1]:find("list.elsewhere", 1, true) ~= nil
    and lines[1]:find("boom", 1, true) ~= nil, lines[1])
end)

test("options tooltip fn: a raising function with no debug sink raises nothing", function()
  local O = bench()
  local seen = hover(enter(attached(O, "Row", function() error("boom") end)))
  assertEqual(#seen, 1)
end)

test("options tooltip fn: a row's function receives its row, and a function desc reads the same", function()
  local O, _, ctx = bench()
  local got
  local row = { path = "a", type = "bool", label = "A", tooltip = function(r) got = r; return "for " .. r.path end }
  assertEqual(bodyOf(hover(enter(O.RenderField(ctx, row, O.EnsureScroll(ctx))))), "for a")
  assertEqual(got, row)
  local legacy = { path = "b", type = "bool", label = "B", desc = function(r) return "desc " .. r.path end }
  assertEqual(bodyOf(hover(enter(O.RenderField(ctx, legacy, O.EnsureScroll(ctx))))), "desc b")
end)

test("options tooltip fn: every row maker takes a function", function()
  local O, _, ctx = bench()
  local scroll = O.EnsureScroll(ctx)
  local rows = {
    { path = "locked", type = "bool", label = "Bool" },
    { path = "barWidth", type = "number", label = "Number", min = 1, max = 10, step = 1 },
    { path = "barTexture", type = "string", label = "Dropdown", values = { a = "A", b = "B" } },
    { path = "profileName", type = "string", label = "Edit", dialogControl = "EditBox" },
    { path = "barColor", type = "color", label = "Color" },
  }
  for _, row in ipairs(rows) do
    row.tooltip = function(r) return "live " .. r.label end
    local w = O.RenderField(ctx, row, scroll)
    assertTrue(w ~= nil, row.label .. " drew")
    assertEqual(bodyOf(hover(enter(w))), "live " .. row.label, row.label)
  end
end)

test("options tooltip fn: SessionCheckbox and a button pair take a function", function()
  local O, _, ctx = bench()
  local scroll = O.EnsureScroll(ctx)
  local cb = O.SessionCheckbox(ctx, scroll, 1, { label = "Session", get = function() return false end,
    set = function() end, tooltip = function() return "session now" end })
  assertEqual(bodyOf(hover(enter(cb))), "session now")
  local before = #scroll.children
  O.InlineButtonPair(ctx, { text = "Left", onClick = function() end, tooltip = function() return "left now" end },
    { text = "Right", onClick = function() end, tooltip = "right fixed" })
  local group = scroll.children[before + 1]
  local buttons = {}
  for _, w in ipairs(T.flatten and T.flatten(group) or group.children or {}) do
    if w.type == "Button" then buttons[#buttons + 1] = w end
  end
  if #buttons == 0 then
    local function walk(w)
      if type(w) ~= "table" then return end
      if w.type == "Button" then buttons[#buttons + 1] = w end
      for _, c in ipairs(w.children or {}) do walk(c) end
    end
    walk(group)
  end
  assertEqual(#buttons, 2)
  assertEqual(bodyOf(hover(enter(buttons[1]))), "left now")
  assertEqual(bodyOf(hover(enter(buttons[2]))), "right fixed")
end)

test("options tooltip fn: a plain frame through HookScript resolves per hover too", function()
  local O = bench()
  -- A frame with HookScript and no SetCallback: the plain-frame branch of O.AttachTooltip.
  local scripts = {}
  local f = { HookScript = function(_, name, fn) scripts[name] = fn end }
  local n = 0
  O.AttachTooltip(f, "Frame", function() n = n + 1; return "hover " .. n end)
  assertEqual(bodyOf(hover(function() scripts.OnEnter(f) end)), "hover 1")
  assertEqual(bodyOf(hover(function() scripts.OnEnter(f) end)), "hover 2")
end)

test("options tooltip fn: a secret answer is asked about first, and never compared or drawn", function()
  local O = bench()
  local secret = Kit.secret("words")
  local realType, before = type, rawget(_G, "issecretvalue")
  local log = {}
  rawset(_G, "type", function(v)
    if Kit.isSecret(v) then log[#log + 1] = "type"; return "string" end
    return realType(v)
  end)
  rawset(_G, "issecretvalue", function(v)
    local s = Kit.isSecret(v)
    if s then log[#log + 1] = "issecretvalue" end
    return s
  end)
  local ok, seen = pcall(hover, enter(attached(O, "Row", function() return secret end)))
  rawset(_G, "type", realType)
  rawset(_G, "issecretvalue", before)
  assertTrue(ok, tostring(seen))
  assertEqual(#seen, 1, "the label alone")
  assertEqual(log[1], "issecretvalue", "asked whether it is secret before anything inspected it")
  assertNil(log[2], "and nothing inspected it after")
end)
