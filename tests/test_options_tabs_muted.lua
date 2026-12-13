-- tests/test_options_tabs_muted.lua — a muted tab (OptionsTabs minor 19, LK-TABS of
-- Ka0sAddonsCommonTasks docs/2026-12-13-ISSUE_BATCH, for PrettyChat#21).
--
-- A tab spec may carry `muted = true`: the tab is drawn, selectable and clickable as ever, and its
-- label is grayed, so a host can show at a glance which of its sections is switched off. Four
-- promises, each pinned below:
--
--   * THE WIDTH IS THE PLAIN LABEL'S. The muted state is applied after the label is measured, so the
--     wrap and the band cannot move when a section is switched on or off (options-ui-§13). A color
--     escape in the label would be the host-side route, and the one this field replaces.
--   * A MUTED UNSELECTED TAB is gray (the client's disabled small font) and dimmed; a MUTED SELECTED
--     tab keeps the selected font, dimmed, so it still reads as the selected one.
--   * A POOLED BUTTON FORGETS IT. The strip re-dresses buttons from a pool, so the next dress of a
--     tab that is not muted puts the font and the full alpha back.
--   * SKINS STILL PAINT THE LABEL. A skin owner's tab roles (`tab.text`, `tab.onText`) color the
--     label as before; the dim is the label's own alpha, which no paint touches, so it holds across a
--     skin switch.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local Fixture = dofile("tests/fixture_options.lua")
local F = dofile("tests/fixture_skin_paint.lua")

local FONTS = { "GameFontNormalSmall", "GameFontHighlightSmall", "GameFontDisableSmall" }
-- What the instrumented label measures under each font. Different on purpose: a muted font applied
-- BEFORE the measurement would then hand back a different width, and the width case would see it.
local WIDTH_UNDER = { GameFontNormalSmall = 40, GameFontHighlightSmall = 40, GameFontDisableSmall = 90 }

local panelSeq = 0
local function bench()
  local O = Fixture.new()
  panelSeq = panelSeq + 1
  local ctx = O.CreatePanel("MutedBench" .. panelSeq, "Muted " .. panelSeq, {})
  return O, ctx
end

--- Run `fn` with every Button given a recorded label: its normal font object, its alpha, and a
--- string width that depends on the font it is measured under. Answers the button records, in
--- creation order: { button, label, widths = { every SetWidth } }.
local function withLabels(fn)
  local saved, realCreateFrame = {}, T.mocks.CreateFrame
  for _, n in ipairs(FONTS) do
    saved[n] = rawget(_G, n)
    rawset(_G, n, { __name = n })
  end
  local recs = {}
  T.mocks.CreateFrame = function(kind, ...)
    local f = realCreateFrame(kind, ...)
    if kind ~= "Button" then return f end
    local rec = { button = f, widths = {} }
    local fs = { alpha = 1 }
    rec.label = fs
    function fs.SetPoint(_) end
    function fs.ClearAllPoints(_) end
    function fs.SetAlpha(_, a) fs.alpha = a end
    function fs.GetStringWidth(_)
      return WIDTH_UNDER[rec.normal and rec.normal.__name or "GameFontNormalSmall"] or 40
    end
    function f.CreateFontString(_) return fs end
    function f.SetFontString(_) end
    function f.GetFontString(_) return fs end
    function f.SetNormalFontObject(_, o) rec.normal = o end
    function f.SetWidth(_, w) rec.widths[#rec.widths + 1] = w end
    recs[#recs + 1] = rec
    return f
  end
  local ok, err = pcall(fn)
  T.mocks.CreateFrame = realCreateFrame
  for _, n in ipairs(FONTS) do rawset(_G, n, saved[n]) end
  if not ok then error(err) end
  return recs
end

local function strip(muted, value)
  return {
    tabs = {
      { key = "a", label = "Alpha", muted = muted.a },
      { key = "b", label = "Beta",  muted = muted.b },
      { key = "c", label = "Gamma", muted = muted.c },
    },
    value = value, onSelect = function() end,
  }
end

test("tabs muted: a muted tab is measured as a plain one, so the strip's geometry never moves",
function()
  -- red under: applying the muted font in setTabLabel, before labelWidth reads the string.
  local function widths(muted)
    local O, ctx = bench()
    local recs = withLabels(function() O.TabStrip(ctx, strip(muted, "b")) end)
    local out = {}
    for i, rec in ipairs(recs) do out[i] = tostring(rec.widths[#rec.widths]) end
    return table.concat(out, ","), ctx.chromeHeight
  end
  local plain, plainBand = widths({})
  local muted, mutedBand = widths({ a = true, b = true, c = true })
  assertEqual(muted, plain, "a muted tab's width is its plain label's")
  assertEqual(mutedBand, plainBand, "and the band the strip reserves")
end)

test("tabs muted: an unselected muted tab is gray and dim; a selected one keeps its font, dimmed",
function()
  -- red under: a muted state that ignores the selection (the selected tab drawn gray, reading as
  -- unselected: PrettyChat#21's own review note), or one that only changes the font.
  local O, ctx = bench()
  local recs = withLabels(function() O.TabStrip(ctx, strip({ a = true, b = true }, "b")) end)
  local off, on, plain = recs[1], recs[2], recs[3]

  assertEqual(off.normal.__name, "GameFontDisableSmall", "the unselected muted tab takes the gray font")
  assertTrue(off.label.alpha < 1, "and is dimmed")
  assertEqual(on.normal.__name, "GameFontHighlightSmall", "the selected muted tab keeps the selected font")
  assertEqual(on.label.alpha, off.label.alpha, "dimmed by the same amount")
  assertEqual(plain.normal.__name, "GameFontNormalSmall", "an unmuted tab is untouched")
  assertEqual(plain.label.alpha, 1, "at full alpha")
  assertTrue(on.button.IsEnabled and not on.button:IsEnabled(), "a muted selected tab is still the selected one")
  assertTrue(off.button:IsEnabled(), "and a muted tab is still clickable")
end)

test("tabs muted: a pooled button forgets the muted state at its next dress", function()
  -- The strip re-dresses the same pooled buttons on every render, so a host that switches a section
  -- back on redraws the strip with `muted` gone and must get a plain tab back.
  -- red under: setting the alpha only when muted, or the gray font with no reset.
  local O, ctx = bench()
  local recs = withLabels(function()
    O.TabStrip(ctx, strip({ a = true }, "b"))
    O.TabStrip(ctx, strip({}, "b"))
  end)
  assertEqual(#recs, 3, "the second render reused the pool")
  assertEqual(recs[1].normal.__name, "GameFontNormalSmall", "the plain font is back")
  assertEqual(recs[1].label.alpha, 1, "and the full alpha")
end)

test("tabs muted: a secondary strip honors `muted` too", function()
  -- red under: reading `muted` in TabStrip rather than in the dress both strips share.
  local O, ctx = bench()
  local parent = T.mocks.CreateFrame("Frame", nil, T.mocks.UIParent)
  local recs = withLabels(function() O.SubTabStrip(ctx, parent, strip({ c = true }, "a")) end)
  assertEqual(recs[3].normal.__name, "GameFontDisableSmall")
  assertTrue(recs[3].label.alpha < 1)
  assertEqual(recs[1].label.alpha, 1)
end)

-- ── under a skin ─────────────────────────────────────────────────────────────────────────────

local OWNER = "PrettyChat"
local OPTIONS = { "Options", "OptionsRegistry", "OptionsWidgets", "OptionsFlow", "OptionsIds", "OptionsIdSuggest",
                  "OptionsIdList", "OptionsTabs", "OptionsTabbed", "OptionsHeader", "OptionsCombat", "OptionsCompose",
                  "OptionsComposeMaster", "OptionsScroll", "OptionsNav", "OptionsDrawer", "OptionsKeybinds" }

local function skinned(skin)
  local files = {}
  for _, f in ipairs(F.FILES) do files[#files + 1] = f end
  files[#files + 1] = "Pool"
  for _, f in ipairs(OPTIONS) do files[#files + 1] = f end
  local m, Skin = F.env({ files = files })
  F.owner(Skin, OWNER, skin)
  local O = m.LibStub("LibKa0s-Options-1.0"):New({
    parentTitle = "Muted Host", mainPanelName = "MutedHostMain", addonName = OWNER,
    print = function() end, get = function() end, set = function() end,
    applyDefault = function() end, rowsForPage = function() return {} end, allRows = function() return {} end,
  })
  local ctx = O.CreatePanel("MutedSkinPage", "Muted skin page", {})
  local buttons = O.TabStrip(ctx, strip({ a = true, b = true }, "b"))
  return m, Skin, buttons
end

local function rgb(c) return F.rgba({ c[1], c[2], c[3], 1 }) end

test("tabs muted: a skin still paints a muted label in the tab roles, and the dim survives a switch",
function()
  -- red under: dimming through the text color (a skin's tint would put it back), or a muted state
  -- that skips the skin's paint.
  local m, Skin, buttons = skinned("obsidian")
  local off, on, plain = buttons[1], buttons[2], buttons[3]
  local function look(b) return m.__paint(b.__ka0sTabLabel) end
  local O = Skin:ResolveSkin("obsidian")
  assertEqual(F.rgba(look(off).textColor), rgb(O["tab.text"]), "the unselected muted tab wears tab.text")
  assertEqual(F.rgba(look(on).textColor), rgb(O["tab.onText"]), "the selected muted tab wears tab.onText")
  assertTrue(look(off).alpha < 1 and look(on).alpha < 1, "both dimmed")
  assertEqual(look(plain).alpha, 1, "an unmuted tab is not")

  Skin:SetChoice(OWNER, "ka0s", "contrast")
  local C = Skin:ResolveSkin("contrast")
  assertEqual(F.rgba(look(off).textColor), rgb(C["tab.text"]), "the switch repaints the muted tab")
  assertTrue(look(off).alpha < 1 and look(on).alpha < 1, "and keeps it dimmed")
end)
