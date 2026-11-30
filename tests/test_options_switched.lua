-- tests/test_options_switched.lua — LibKa0s-Options-1.0's switched sections (OptionsWidgets minor
-- 22): a row carrying `shownWhen = { path, equals }` is drawn only while its selector holds that
-- value (or one of a list), its subsection heading with it, and the page re-renders once, on the next
-- frame, when the selector changes; a row list with no `shownWhen` renders exactly as before. From
-- OptionsSwitch minor 1 (the switched sections peeled out of OptionsWidgets.lua at its minor 37, LK-10
-- of Ka0sAddonsCommonTasks docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK, decision D-17), the OR form:
-- `shownWhen = { any = { { path, equals }, ... } }`, drawn while any clause holds. From OptionsSwitch
-- minor 2 (LibKa0s#125), the AND form `shownWhen = { all = { ... } }`, and any/all nesting.
--
-- Its own suite rather than more cases in tests/test_options_widgets.lua, which was over layout-§1's
-- cap when this was written (issue #33, since split): new cases on a seam of their own go to a file
-- of their own, as v1.44.0's removeStyle cases did.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local Fixture = dofile("tests/fixture_options.lua")
local mocks = T.mocks

local panelSeq = 0

--- A selector and three switched subsections, the Layout -> Anchor shape: A for "a", B for "b",
--- C for "b" or "c". `extra` rows are appended as given.
local function anchorRows(extra)
  local rows = {
    { path = "mode", group = "Anchor", type = "string", label = "Attach to",
      values = { a = "A", b = "B", c = "C" }, sorting = { "a", "b", "c" } },
    { path = "a1", group = "Anchor", subgroup = "Section A", type = "bool", label = "A one",
      shownWhen = { path = "mode", equals = "a" } },
    { path = "a2", group = "Anchor", subgroup = "Section A", type = "bool", label = "A two",
      shownWhen = { path = "mode", equals = "a" } },
    { path = "b1", group = "Anchor", subgroup = "Section B", type = "bool", label = "B one",
      shownWhen = { path = "mode", equals = "b" } },
    { path = "c1", group = "Anchor", subgroup = "Section C", type = "bool", label = "C one",
      shownWhen = { path = "mode", equals = { "b", "c" } } },
  }
  for _, row in ipairs(extra or {}) do
    local n = #rows
    rows[n + 1] = row
  end
  return rows
end

--- A host and a throwaway page, its store holding `mode`.
local function bench(mode)
  local O, rec = Fixture.new()
  panelSeq = panelSeq + 1
  local ctx = O.CreatePanel("SwitchedBench" .. panelSeq, "Bench " .. panelSeq, {})
  rec.store.mode = mode
  return O, rec, ctx
end

--- The labels and heading texts one render drew, in order.
local function drawn(O, ctx)
  local out = {}
  for _, w in ipairs(Fixture.flatten(O.EnsureScroll(ctx))) do
    local t = w.labelText or (w.type == "Heading" and w.text) or nil
    if t then
      local n = #out
      out[n + 1] = t
    end
  end
  return table.concat(out, ",")
end

test("switched: only the subsection the selector names is drawn, its heading with it", function()
  local O, _, ctx = bench("a")
  O.RenderRows(ctx, anchorRows())
  -- red under: flowRows ignoring shownWhen (every section drawn), or skipping the rows but still
  -- emitting the hidden sections' headings (startSubgroup runs before the skip)
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section A,A one,A two")
end)

test("switched: equals may list several values; the row shows for any of them", function()
  local O, _, ctx = bench("c")
  O.RenderRows(ctx, anchorRows())
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section C,C one")
  O, _, ctx = bench("b")
  O.RenderRows(ctx, anchorRows())
  -- red under: a list compared as a whole (a table never equals the stored string)
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section B,B one,Section C,C one")
end)

test("switched: a group's afterGroup hook fires after its last DRAWN row, once", function()
  local O, _, ctx = bench("a")
  local fired = 0
  -- The group's last declared row (C one) is hidden under "a".
  O.RenderRows(ctx, anchorRows(), { Anchor = function() fired = fired + 1 end })
  -- red under: endGroup looking past the drawn rows (the hook waits for a row that never comes)
  assertEqual(fired, 1)
end)

test("switched: changing the selector re-renders the page once, on the next frame", function()
  local O, _, ctx = bench("a")
  local rows = anchorRows()
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  assertEqual(renders, 1)
  local dd
  for _, w in ipairs(Fixture.flatten(O.EnsureScroll(ctx))) do
    if w.labelText == "Attach to" then dd = w end
  end
  dd:__fire("OnValueChanged", "b")
  -- red under: the re-render run inside the dropdown's own callback (it would release the dropdown)
  assertEqual(renders, 1, "not inside the callback")
  mocks.__fireTimers()
  -- red under: no refresher watching the selector (the page keeps drawing section A)
  assertEqual(renders, 2, "one re-render")
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section B,B one,Section C,C one")
  mocks.__fireTimers()
  assertEqual(renders, 2, "and only one")
end)

test("switched: a write from anywhere (a slash set, a reset) re-renders too, once per change", function()
  local O, rec, ctx = bench("a")
  local rows = anchorRows()
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  rec.store.mode = "c"
  O.RefreshScalars()
  O.RefreshScalars()
  mocks.__fireTimers()
  assertEqual(renders, 2, "two scalar sweeps over one change: one re-render")
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section C,C one")
  O.RefreshScalars()
  mocks.__fireTimers()
  -- red under: the watcher re-rendering on every refresh rather than on a change
  assertEqual(renders, 2, "no change, no re-render")
end)

test("switched: a selector that cannot be read shows its rows rather than losing them", function()
  local O, rec, ctx = bench("a")
  local get = rec.d.get
  rec.d.get = function(path)
    if path == "mode" then error("selector unreadable") end
    return get(path)
  end
  local ok = pcall(O.RenderRows, ctx, anchorRows())
  rec.d.get = get
  assertTrue(ok, "the render survived")
  -- red under: shownNow calling the read unguarded (the whole render raises)
  assertTrue(drawn(O, ctx):find("B one", 1, true) ~= nil, "a raising read reads as shown")
end)

test("switched: rows without shownWhen render as before, and no selector watcher is added", function()
  local O, rec, ctx = bench("a")
  local rows = rec.d.rowsForPage("bar")
  O.RenderRows(ctx, rows)
  local widgets = 0
  for _, w in ipairs(Fixture.flatten(O.EnsureScroll(ctx))) do
    if w.labelText and w.type ~= "SimpleGroup" then widgets = widgets + 1 end
  end
  -- red under: a watcher added for every row when nothing opted in. (Whether the list is copied is
  -- not observable through the surface -- no hook receives the row list; a re-order is caught by the
  -- drawing cases' order assertions above.)
  assertEqual(#ctx.refreshers, widgets, "one refresher per drawn widget, as before minor 22")
  assertNil(ctx.__switchQueued)
  assertFalse(drawn(O, ctx) == "", "the page drew")
end)

test("switched: a bound (path-less) selector reads and is watched through its record", function()
  local O, _, ctx = bench("a")
  -- OptionsCompose's spec.bind shape: no path, a record field, get(key) reading that record.
  local record = { mode = "a", a1 = true, b1 = true }
  local function bound(field, extra)
    local row = { field = field, group = "Anchor", type = "bool",
      get = function(key) return record[key or field] end,
      set = function(v) record[field] = v end }
    for k, v in pairs(extra) do row[k] = v end
    return row
  end
  local rows = {
    bound("mode", { type = "string", label = "Attach to",
      values = { a = "A", b = "B" }, sorting = { "a", "b" } }),
    bound("a1", { subgroup = "Section A", label = "A one", shownWhen = { path = "mode", equals = "a" } }),
    bound("b1", { subgroup = "Section B", label = "B one", shownWhen = { path = "mode", equals = "b" } }),
  }
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section A,A one")
  record.mode = "b"
  O.RefreshScalars()
  mocks.__fireTimers()
  -- red under: the watcher keyed on row.path alone (a bound selector has none, so it is never watched)
  assertEqual(renders, 2, "one re-render")
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section B,B one")
end)

test("switched: two selectors changing in one frame cost one re-render", function()
  local O, rec, ctx = bench("a")
  rec.store.side = "l"
  local rows = anchorRows({
    { path = "side", group = "Anchor", type = "string", label = "Side",
      values = { l = "L", r = "R" }, sorting = { "l", "r" } },
    { path = "r1", group = "Anchor", subgroup = "Section R", type = "bool", label = "R one",
      shownWhen = { path = "side", equals = "r" } },
  })
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  rec.store.mode = "b"
  rec.store.side = "r"
  O.RefreshScalars()
  mocks.__fireTimers()
  -- red under: requestSwitch not coalescing per ctx (each watcher queues its own re-render: 3)
  assertEqual(renders, 2, "both changes, one re-render")
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section B,B one,Section C,C one,Side,Section R,R one")
end)

-- ── the OR form: shownWhen = { any = { ... } } (OptionsSwitch minor 1) ─────────────────────────

--- DropWatcher's Upgrade glow shape: two style dropdowns (main, off-spec) and one section per style,
--- each row of a main | off-spec pair carrying the same OR across both selectors.
local function glowRows()
  local function either(style)
    return { any = { { path = "main", equals = style }, { path = "off", equals = { style } } } }
  end
  local styles = { values = { pixel = "Pixel", proc = "Proc", button = "Button" },
                   sorting = { "pixel", "proc", "button" } }
  return {
    { path = "main", group = "Glow", type = "string", label = "Main style",
      values = styles.values, sorting = styles.sorting },
    { path = "off", group = "Glow", type = "string", label = "Off-spec style",
      values = styles.values, sorting = styles.sorting },
    { path = "px.main", group = "Glow", subgroup = "Pixel border", type = "bool", label = "Pixel main",
      shownWhen = either("pixel") },
    { path = "px.off", group = "Glow", subgroup = "Pixel border", type = "bool", label = "Pixel off",
      shownWhen = either("pixel") },
    { path = "pr.main", group = "Glow", subgroup = "Proc", type = "bool", label = "Proc main",
      shownWhen = either("proc") },
    { path = "pr.off", group = "Glow", subgroup = "Proc", type = "bool", label = "Proc off",
      shownWhen = either("proc") },
  }
end

local function glowBench(main, off)
  local O, rec, ctx = bench("a")
  rec.store.main, rec.store.off = main, off
  return O, rec, ctx
end

local HEAD = "Glow,Main style,Off-spec style"

test("switched any: a section shows while either selector chooses it, both when both differ", function()
  -- red under: shownNow reading `path` alone (an `any` row has none, so it always shows) or only
  -- the first clause (Proc/Pixel would lose the Pixel section)
  local O, _, ctx = glowBench("proc", "proc")
  O.RenderRows(ctx, glowRows())
  assertEqual(drawn(O, ctx), HEAD .. ",Proc,Proc main,Proc off", "Proc/Proc: Pixel border dropped")
  O, _, ctx = glowBench("proc", "pixel")
  O.RenderRows(ctx, glowRows())
  assertEqual(drawn(O, ctx), HEAD .. ",Pixel border,Pixel main,Pixel off,Proc,Proc main,Proc off",
    "one style each: both sections, both columns")
  O, _, ctx = glowBench("button", "button")
  O.RenderRows(ctx, glowRows())
  assertEqual(drawn(O, ctx), HEAD, "neither chosen: neither section, nor its heading")
end)

test("switched any: a change to either selector re-renders once, on the next frame", function()
  -- red under: switchedRows registering no selector for an `any` row (no watcher, no re-render)
  local O, rec, ctx = glowBench("proc", "proc")
  local rows = glowRows()
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  rec.store.off = "pixel"
  O.RefreshScalars()
  assertEqual(renders, 1, "not inside the sweep")
  mocks.__fireTimers()
  assertEqual(renders, 2, "the second clause's selector is watched")
  assertEqual(drawn(O, ctx), HEAD .. ",Pixel border,Pixel main,Pixel off,Proc,Proc main,Proc off")
  rec.store.main, rec.store.off = "pixel", "button"
  O.RefreshScalars()
  mocks.__fireTimers()
  assertEqual(renders, 3, "both selectors in one frame: one re-render")
  assertEqual(drawn(O, ctx), HEAD .. ",Pixel border,Pixel main,Pixel off")
end)

test("switched any: a clause whose read raises reads as shown; a malformed clause is skipped", function()
  local O, rec, ctx = glowBench("button", "button")
  local get = rec.d.get
  rec.d.get = function(path)
    if path == "off" then error("selector unreadable") end
    return get(path)
  end
  local ok = pcall(O.RenderRows, ctx, glowRows())
  rec.d.get = get
  assertTrue(ok, "the render survived")
  assertTrue(drawn(O, ctx):find("Pixel main", 1, true) ~= nil, "a raising clause reads as shown")
  -- A clause that is not a table, or names no path, holds for nothing and is never watched.
  local O2, _, ctx2 = glowBench("proc", "proc")
  O2.RenderRows(ctx2, {
    { path = "main", group = "Glow", type = "string", label = "Main style",
      values = { proc = "Proc" }, sorting = { "proc" } },
    { path = "x", group = "Glow", subgroup = "Odd", type = "bool", label = "Odd one",
      shownWhen = { any = { "main", { equals = "proc" }, { path = "main", equals = "pixel" } } } },
  })
  assertEqual(drawn(O2, ctx2), "Glow,Main style", "no clause holds: dropped")
end)

test("switched any: an any with no well-formed clause, or an empty any, switches nothing", function()
  -- red under: shownNow reading an `any` with no usable clause as "no clause holds" (the row is lost)
  local O, _, ctx = glowBench("proc", "proc")
  O.RenderRows(ctx, {
    { path = "main", group = "Glow", type = "string", label = "Main style",
      values = { proc = "Proc" }, sorting = { "proc" } },
    { path = "e", group = "Glow", subgroup = "Empty", type = "bool", label = "Empty any",
      shownWhen = { any = {} } },
    { path = "m", group = "Glow", subgroup = "Odd", type = "bool", label = "All malformed",
      shownWhen = { any = { "main", { equals = "proc" }, 7 } } },
  })
  assertEqual(drawn(O, ctx), "Glow,Main style,Empty,Empty any,Odd,All malformed", "both drawn")
  assertNil(ctx.__switchQueued)
end)

test("switched: a copy without OptionsSwitch.lua draws every row and adds no watcher", function()
  -- OptionsWidgets.lua's fallback when lib.__AttachSwitch is absent (an older vendored copy).
  -- red under: flowRows calling switchedRows unguarded, or a fallback that drops switched rows
  local lib = T.options
  local attach = lib.__AttachSwitch
  lib.__AttachSwitch = nil
  local ok, O, rec, ctx = pcall(bench, "a")
  lib.__AttachSwitch = attach
  assertTrue(ok, "an instance without the file")
  O.RenderRows(ctx, anchorRows())
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section A,A one,A two,Section B,B one,Section C,C one",
    "every row, the ones the selector would hide included")
  local widgets = 0
  for _, w in ipairs(Fixture.flatten(O.EnsureScroll(ctx))) do
    if w.labelText and w.type ~= "SimpleGroup" then widgets = widgets + 1 end
  end
  assertEqual(#ctx.refreshers, widgets, "one refresher per drawn widget, no selector watcher")
  rec.store.mode = "b"
  O.RefreshScalars()
  mocks.__fireTimers()
  assertNil(ctx.__switchQueued, "nothing re-renders")
end)

test("switched any: the single-path form is unchanged beside it", function()
  local O, _, ctx = bench("b")
  O.RenderRows(ctx, anchorRows({
    { path = "z1", group = "Anchor", subgroup = "Section Z", type = "bool", label = "Z one",
      shownWhen = { any = { { path = "mode", equals = "a" }, { path = "mode", equals = "c" } } } },
  }))
  assertEqual(drawn(O, ctx), "Anchor,Attach to,Section B,B one,Section C,C one", "b: Z is dropped")
end)

test("switched: OptionsSwitch.lua is its own file of the major, paired on the shell's minor", function()
  -- red under: the switched sections left in OptionsWidgets.lua (no OptionsSwitch minor), which
  -- took that file past its 1450-line re-check trigger (CLAUDE.md's band census)
  local lib = T.options
  assertEqual(lib.MODULES.OptionsSwitch, lib.__switchMinor)
  assertTrue(lib.__switchMinor >= 1)
  assertEqual(lib.__switchShellMinor, lib.MINOR, "attached to the shell that is live")
  assertEqual(type(lib.__AttachSwitch), "function")
end)

-- ── the AND form: shownWhen = { all = { ... } } (OptionsSwitch minor 2, LibKa0s#125) ─────────

--- Ka0s Character Ledger's LDB-tooltip tab (LibKa0s#125): the Custom text box shows only while the
--- preset is Custom AND the style is Window (the Classic style draws no text template).
local PRESET, STYLE = "tooltips.ldb.preset", "tooltips.ldb.style"
local function ledgerRows()
  return {
    { path = PRESET, group = "Tooltip", type = "string", label = "Preset",
      values = { compact = "Compact", custom = "Custom" }, sorting = { "compact", "custom" } },
    { path = STYLE, group = "Tooltip", type = "string", label = "Style",
      values = { window = "Window", classic = "Classic" }, sorting = { "window", "classic" } },
    { path = "tooltips.ldb.text", group = "Tooltip", type = "string", label = "Custom text",
      shownWhen = { all = { { path = PRESET, equals = "custom" }, { path = STYLE, equals = "window" } } } },
  }
end

local function ledgerBench(preset, style)
  local O, rec, ctx = bench("a")
  rec.store[PRESET], rec.store[STYLE] = preset, style
  return O, rec, ctx
end

local LEDGER = "Tooltip,Preset,Style"

test("switched all: the Character Ledger case -- drawn only while every clause holds", function()
  -- red under: `all` read as no switch (always drawn) or as `any` (drawn when either holds)
  local cases = {
    { "custom", "window", LEDGER .. ",Custom text" },
    { "custom", "classic", LEDGER },
    { "compact", "window", LEDGER },
    { "compact", "classic", LEDGER },
  }
  for _, c in ipairs(cases) do
    local O, _, ctx = ledgerBench(c[1], c[2])
    O.RenderRows(ctx, ledgerRows())
    assertEqual(drawn(O, ctx), c[3], c[1] .. "/" .. c[2])
  end
end)

test("switched all: a change to either selector re-renders once, on the next frame", function()
  -- red under: switchedRows collecting no selector for an `all` row (no watcher, no re-render)
  local O, rec, ctx = ledgerBench("custom", "classic")
  local rows = ledgerRows()
  local renders = 0
  O.SetRenderer(ctx, function(c)
    renders = renders + 1
    O.ClearScroll(c)
    O.RenderRows(c, rows)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  rec.store[STYLE] = "window"
  O.RefreshScalars()
  assertEqual(renders, 1, "not inside the sweep")
  mocks.__fireTimers()
  assertEqual(renders, 2, "the second clause's selector is watched")
  assertEqual(drawn(O, ctx), LEDGER .. ",Custom text")
  rec.store[PRESET] = "compact"
  O.RefreshScalars()
  mocks.__fireTimers()
  assertEqual(renders, 3, "the first clause's selector is watched")
  assertEqual(drawn(O, ctx), LEDGER)
end)

test("switched all: any and all nest either way, and every nested path is a selector", function()
  -- red under: a nested node read as a malformed clause (no path), or its paths left unwatched
  local function rows()
    return {
      { path = "main", group = "Glow", type = "string", label = "Main style",
        values = { pixel = "Pixel", proc = "Proc" }, sorting = { "pixel", "proc" } },
      { path = "off", group = "Glow", type = "string", label = "Off-spec style",
        values = { pixel = "Pixel", proc = "Proc" }, sorting = { "pixel", "proc" } },
      { path = "mode", group = "Glow", type = "string", label = "Mode",
        values = { a = "A", b = "B" }, sorting = { "a", "b" } },
      -- mode is a AND (main OR off is pixel)
      { path = "n1", group = "Glow", subgroup = "Nested all", type = "bool", label = "All of any",
        shownWhen = { all = { { path = "mode", equals = "a" },
          { any = { { path = "main", equals = "pixel" }, { path = "off", equals = "pixel" } } } } } },
      -- mode is b OR (main AND off are proc)
      { path = "n2", group = "Glow", subgroup = "Nested any", type = "bool", label = "Any of all",
        shownWhen = { any = { { path = "mode", equals = "b" },
          { all = { { path = "main", equals = "proc" }, { path = "off", equals = "proc" } } } } } },
    }
  end
  local HEADS = "Glow,Main style,Off-spec style,Mode"
  local cases = {
    { "a", "proc", "pixel", HEADS .. ",Nested all,All of any" },
    { "a", "proc", "proc", HEADS .. ",Nested any,Any of all" },
    { "b", "pixel", "proc", HEADS .. ",Nested any,Any of all" },
    { "b", "proc", "proc", HEADS .. ",Nested any,Any of all" },
    { "a", "pixel", "pixel", HEADS .. ",Nested all,All of any" },
  }
  for _, c in ipairs(cases) do
    local O, rec, ctx = bench(c[1])
    rec.store.main, rec.store.off = c[2], c[3]
    O.RenderRows(ctx, rows())
    assertEqual(drawn(O, ctx), c[4], table.concat(c, "/", 1, 3))
  end
  -- A nested selector re-renders the page.
  local O, rec, ctx = bench("a")
  rec.store.main, rec.store.off = "proc", "proc"
  local rs = rows()
  local renders = 0
  O.SetRenderer(ctx, function(cx)
    renders = renders + 1
    O.ClearScroll(cx)
    O.RenderRows(cx, rs)
  end)
  ctx.panel:Show(); ctx.panel:__fire("OnShow")
  rec.store.off = "pixel"
  O.RefreshScalars()
  mocks.__fireTimers()
  assertEqual(renders, 2, "a path two levels down is watched")
  assertEqual(drawn(O, ctx), "Glow,Main style,Off-spec style,Mode,Nested all,All of any")
end)

test("switched all: malformed clauses are skipped; an all with none well-formed switches nothing", function()
  -- red under: a malformed clause failing the whole `all` (row lost), or an empty `all` hiding it
  local O, _, ctx = ledgerBench("custom", "window")
  O.RenderRows(ctx, {
    { path = PRESET, group = "Tooltip", type = "string", label = "Preset",
      values = { custom = "Custom" }, sorting = { "custom" } },
    { path = "e", group = "Tooltip", subgroup = "Empty", type = "bool", label = "Empty all",
      shownWhen = { all = {} } },
    { path = "m", group = "Tooltip", subgroup = "Odd", type = "bool", label = "All malformed",
      shownWhen = { all = { "x", { equals = "custom" }, 7, { any = {} } } } },
    { path = "k", group = "Tooltip", subgroup = "Kept", type = "bool", label = "One formed",
      shownWhen = { all = { "x", { path = PRESET, equals = "custom" } } } },
    { path = "h", group = "Tooltip", subgroup = "Hidden", type = "bool", label = "One fails",
      shownWhen = { all = { 7, { path = PRESET, equals = "compact" } } } },
  })
  assertEqual(drawn(O, ctx),
    "Tooltip,Preset,Empty,Empty all,Odd,All malformed,Kept,One formed", "the formed clauses decide")
end)

test("switched all: a clause whose read raises reads as holding; the others still decide", function()
  local O, rec, ctx = ledgerBench("custom", "window")
  local get = rec.d.get
  rec.d.get = function(path)
    if path == STYLE then error("selector unreadable") end
    return get(path)
  end
  local ok = pcall(O.RenderRows, ctx, ledgerRows())
  assertTrue(ok, "the render survived")
  assertTrue(drawn(O, ctx):find("Custom text", 1, true) ~= nil, "a raising clause holds")
  rec.store[PRESET] = "compact"
  local O2, rec2, ctx2 = ledgerBench("compact", "window")
  rec2.d.get = function(path)
    if path == STYLE then error("selector unreadable") end
    return get(path)
  end
  ok = pcall(O2.RenderRows, ctx2, ledgerRows())
  rec.d.get = get
  assertTrue(ok, "the second render survived")
  assertFalse(drawn(O2, ctx2):find("Custom text", 1, true) ~= nil, "the formed clause still hides it")
end)

test("switched all: a cyclic shownWhen neither hangs nor loses its row", function()
  -- red under: an unbounded walk (stack overflow) over a node that contains itself
  local O, _, ctx = ledgerBench("custom", "window")
  local loop = { all = {} }
  loop.all[1] = loop
  local ok = pcall(O.RenderRows, ctx, {
    { path = PRESET, group = "Tooltip", type = "string", label = "Preset",
      values = { custom = "Custom" }, sorting = { "custom" } },
    { path = "c", group = "Tooltip", subgroup = "Loop", type = "bool", label = "Cyclic", shownWhen = loop },
  })
  assertTrue(ok, "the render survived")
  assertEqual(drawn(O, ctx), "Tooltip,Preset,Loop,Cyclic", "too deep reads as no switch")
end)

test("switched all: the part past the depth cap is left out, its formed siblings still decide", function()
  -- the documented cap rule: a cyclic clause beside a formed one is skipped like a malformed clause
  local loop = { all = {} }
  loop.all[1] = loop
  local function rows()
    return {
      { path = PRESET, group = "Tooltip", type = "string", label = "Preset",
        values = { custom = "Custom", compact = "Compact" }, sorting = { "custom", "compact" } },
      { path = "c", group = "Tooltip", subgroup = "Loop", type = "bool", label = "Cyclic",
        shownWhen = { all = { { path = PRESET, equals = "compact" }, loop } } },
    }
  end
  local O, _, ctx = ledgerBench("custom", "window")
  assertTrue(pcall(O.RenderRows, ctx, rows()), "the render survived")
  assertEqual(drawn(O, ctx), "Tooltip,Preset", "the formed sibling fails: dropped")
  O, _, ctx = ledgerBench("compact", "window")
  assertTrue(pcall(O.RenderRows, ctx, rows()), "the second render survived")
  assertEqual(drawn(O, ctx), "Tooltip,Preset,Loop,Cyclic", "the formed sibling holds: drawn")
end)

test("switched all: with both any and all on one node, both must hold", function()
  -- the documented rule for a node that carries both lists (minor 2): they AND together
  local O, _, ctx = ledgerBench("custom", "classic")
  local rows = ledgerRows()
  rows[3].shownWhen = { any = { { path = PRESET, equals = "custom" } },
                        all = { { path = STYLE, equals = "window" } } }
  O.RenderRows(ctx, rows)
  assertEqual(drawn(O, ctx), LEDGER, "any holds, all fails: dropped")
  O, _, ctx = ledgerBench("custom", "window")
  O.RenderRows(ctx, rows)
  assertEqual(drawn(O, ctx), LEDGER .. ",Custom text", "both hold: drawn")
end)

test("switched all: OptionsSwitch minor 2 carries the AND form", function()
  assertTrue(T.options.__switchMinor >= 2, "the `all` form ships at OptionsSwitch minor 2")
end)
