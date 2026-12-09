-- tests/test_options_section_parent.lua — OptionsWidgets minor 48: `O.Section(ctx, label, { parent })`.
--
-- options-ui-§7 (U-05e) has a bespoke editor draw "one Heading per subject through the library's
-- Section", and through minor 47 O.Section always drew into the page's scroll (O.EnsureScroll), so an
-- editor emitting into its own releasable container could not use it: PanelMaster rebuilt Section by
-- hand as `editorHeading`, copying the Heading, SECTION_HEADING_H and the label font. Minor 48 takes
-- `opts.parent`, an AceGUI container: the gap, the Heading and the bottom spacer go into it, the
-- page scroll is never touched, and the top gap is drawn only with `gapAbove`, because ctx.lastGroup
-- tracks the page, not the container (G-38 of Ka0sAddonsCommonTasks docs/2026-12-09-ADDON_POLISH/,
-- LG-08). Beside test_options_landing.lua's Section cases, which pin the page path.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertNil
local Golden = dofile("tests/fixture_compose_golden.lua")
local bench = dofile("tests/fixture_widgets.lua")("SectionParentBench").bench

local function container(O)
  local g = O.AceGUI:Create("SimpleGroup")
  g:SetLayout("List")
  return g
end

--- A widget's recorded fields, without its frame, callbacks or children.
local function shape(w)
  local out = {}
  for k, v in pairs(w) do
    if type(v) ~= "table" and type(v) ~= "function" then out[k] = v end
  end
  return Golden.serialize(out)
end

test("section parent: the heading and its spacers land in the parent, and the page scroll is never made", function()
  -- red under: OptionsWidgets minor 47, which calls EnsureScroll and draws into ctx.scroll.
  local O, _, ctx = bench()
  local g = container(O)
  local h = O.Section(ctx, "Layout", { parent = g })
  assertNil(ctx.scroll, "EnsureScroll never ran")
  assertEqual(#g.children, 2, "the heading and the bottom spacer (no gap without gapAbove)")
  assertEqual(g.children[1], h, "the Heading is returned and drawn first")
  assertEqual(h.type, "Heading")
  assertEqual(h.text, "Layout")
  assertTrue(O.__isSpacer(g.children[2]), "the bottom spacer goes through AddSpacer, recorded")
  assertEqual(g.children[2].height, 6)
end)

test("section parent: the top gap is drawn only with gapAbove, whatever ctx.lastGroup holds", function()
  -- red under: the page's lastGroup reaching a container it does not track.
  local O, _, ctx = bench()
  ctx.lastGroup = "Earlier page section"
  local g = container(O)
  O.Section(ctx, "First", { parent = g })
  assertEqual(g.children[1].type, "Heading", "no gap from the page's tracker")
  local g2 = container(O)
  ctx.lastGroup = nil
  O.Section(ctx, "Second", { parent = g2, gapAbove = true })
  assertEqual(#g2.children, 3)
  assertEqual(g2.children[1].height, 10, "SECTION_TOP_SPACER")
  assertTrue(O.__isSpacer(g2.children[1]))
  assertEqual(g2.children[2].type, "Heading")
  ctx.lastGroup = "x"
  local g3 = container(O)
  O.Section(ctx, "Third", { parent = g3, gapAbove = true })
  assertEqual(#g3.children, 3, "one gap, never two")
end)

test("section parent: the heading is the page heading's twin, height and font", function()
  -- red under: a parent-mode heading built with other constants than the page's.
  local O, _, ctx = bench()
  local g = container(O)
  local inParent = O.Section(ctx, "Same", { parent = g })
  local onPage = O.Section(ctx, "Same")
  assertEqual(inParent.height, 26, "SECTION_HEADING_H")
  assertEqual(shape(inParent), shape(onPage))
end)

test("section parent: without a parent nothing changes, with or without gapAbove", function()
  -- red under: the page path moved by the new option.
  local O, _, ctx = bench()
  ctx.lastGroup = nil
  O.Section(ctx, "A")
  assertEqual(ctx.scroll.children[1].type, "Heading")
  O.Section(ctx, "B", { gapAbove = true })
  local kids = ctx.scroll.children
  assertEqual(#kids, 5)
  assertEqual(kids[3].height, 10)
  assertEqual(kids[4].type, "Heading")
end)

test("section parent: a parent with no AddChild falls back to the page scroll", function()
  -- red under: a raise on a bad parent, or a heading drawn nowhere.
  local O, _, ctx = bench()
  local h = O.Section(ctx, "Fallback", { parent = { notAContainer = true } })
  assertTrue(ctx.scroll ~= nil, "the page scroll took it")
  assertEqual(ctx.scroll.children[1], h)
  local h2 = O.Section(ctx, "Junk", { parent = "nope" })
  assertTrue(h2 ~= nil)
end)

test("section parent: OptionsWidgets is at minor 48 or later", function()
  -- red under: the option landing without its bump, which no vendored copy would pick up.
  assertTrue(T.options.MODULES.OptionsWidgets >= 48)
end)
