-- tests/test_kit_flush_notes.lua — Kit.flushNotes, the flush-note check (kit revision 72,
-- LibKa0s#127).
--
-- WHAT IT PROVES. That the check reports a line of text whose next sibling is a control the host
-- drew (a button row's holder), naming its index, text and the next widget's type; that text on
-- text, text on a heading, text on a library spacer and a trailing line are clean; that the allow
-- set suppresses a ruled caption; that a host holder shaped exactly like a spacer is NOT taken for
-- one (only O.AddSpacer's record is); and that with no spacer predicate every gap reads as missing,
-- so the check can never pass silently.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

-- The published copy, as a host's suite reads it: Kit.expose hands it the harness's LibStub, which
-- is where the default spacer predicate is found.
local Kit = { flushNotes = T.flushNotes }
local bench = dofile("tests/fixture_widgets.lua")("FlushNotesBench").bench

--- A host holder with a spacer's exact shape: a SimpleGroup, no layout, a fixed height.
local function holder(O, scroll)
  local g = O.AceGUI:Create("SimpleGroup")
  g:SetLayout(nil)
  g:SetFullWidth(true)
  g:SetHeight(24)
  scroll:AddChild(g)
  return g
end

test("flushNotes: a Label then a host-drawn holder is reported (index, text, next type)", function()
  local O, _, ctx = bench()
  O.TextRow(ctx, "Drag a section by its handle.")
  holder(O, O.EnsureScroll(ctx))
  local flush = Kit.flushNotes(O.EnsureScroll(ctx))
  assertEqual(#flush, 1)
  assertEqual(flush[1].index, 1)
  assertEqual(flush[1].text, "Drag a section by its handle.")
  assertEqual(flush[1].next, "SimpleGroup")
  assertEqual(type(T.flushNotes), "function", "published by Kit.expose")
end)

test("flushNotes: Label then Label, Label then Heading, and Label then a library spacer are clean", function()
  local O, _, ctx = bench()
  O.TextRow(ctx, "one")
  O.TextRow(ctx, "two")
  ctx.lastGroup = nil
  O.Section(ctx, "Heading")
  O.TextRow(ctx, "three", { gapBelow = true })
  holder(O, O.EnsureScroll(ctx))
  assertEqual(#Kit.flushNotes(O.EnsureScroll(ctx)), 0)
end)

test("flushNotes: the allow set suppresses a listed text and only that one", function()
  local O, _, ctx = bench()
  O.TextRow(ctx, "a caption on purpose")
  holder(O, O.EnsureScroll(ctx))
  O.TextRow(ctx, "a forgotten note")
  holder(O, O.EnsureScroll(ctx))
  local flush = Kit.flushNotes(O.EnsureScroll(ctx), { ["a caption on purpose"] = true })
  assertEqual(#flush, 1)
  assertEqual(flush[1].text, "a forgotten note")
end)

test("flushNotes: an empty container, a non-table and a trailing Label are clean", function()
  local O, _, ctx = bench()
  assertEqual(#Kit.flushNotes(O.EnsureScroll(ctx)), 0)
  assertEqual(#Kit.flushNotes(nil), 0)
  assertEqual(#Kit.flushNotes({}), 0)
  holder(O, O.EnsureScroll(ctx))
  O.TextRow(ctx, "last line")
  assertEqual(#Kit.flushNotes(O.EnsureScroll(ctx)), 0)
end)

test("flushNotes: a holder shaped like a spacer is not one, and no predicate means every gap is missing", function()
  local O, _, ctx = bench()
  O.TextRow(ctx, "note")
  local sp = O.AddSpacer(O.EnsureScroll(ctx), 8)
  holder(O, O.EnsureScroll(ctx))
  assertEqual(#Kit.flushNotes(O.EnsureScroll(ctx)), 0, "the library's spacer is known")
  local never = Kit.flushNotes(O.EnsureScroll(ctx), nil, function() return false end)
  assertEqual(#never, 1, "with nothing recognized as a spacer the note reads as flush")
  assertEqual(never[1].next, "SimpleGroup")
  assertTrue(O.__isSpacer(sp))
end)
