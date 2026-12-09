-- tests/test_options_icon_chooser.lua -- LibKa0s-Options-1.0's OptionsIconChooser.lua (minor 1, LK-123,
-- LibKa0s#123): O.IconChooser(ctx, spec[, parent]), the icon chooser row promoted from Quick Comms'
-- Ed.IconChooser. The preview (the stored pick or the default, resolved by IB.Resolve), Choose
-- icon... over the instance's lease, the clear back to the default, the glyph swatch live only for a
-- glyph, the words through spec.L, the combat refusal, the row with the browser major absent, the
-- FileDataID-only row, and nothing built or loaded before the first open. Red under Options minor 38,
-- which had no chooser. The bench is tests/fixture_icon_browser.lua.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_icon_browser.lua")
local SKULL = F.SKULL
local env, glyph, spells = F.env, F.glyph, F.spells

local DEFAULT = 132724

local function spyReaders(m)
  local calls = { n = 0 }
  for _, name in ipairs({ "GetLooseMacroIcons", "GetMacroIcons", "GetLooseMacroItemIcons", "GetMacroItemIcons" }) do
    m[name] = function(t)
      calls.n = calls.n + 1
      if name == "GetMacroIcons" then t[#t + 1] = 136243 end
    end
  end
  return calls
end

-- A store the row writes through, and a spec over it; `extra` laid over the spec.
local function store(icon, color)
  local s = { icon = icon, color = color, writes = {}, colors = {} }
  s.spec = {
    get = function() return s.icon, s.color end,
    choose = function(i, c)
      s.writes[#s.writes + 1] = { i, c }
      s.icon, s.color = i, c
    end,
    default = DEFAULT,
  }
  return s
end

-- Draw the row into a fresh SimpleGroup: the handle, the parent and the ctx.
local function draw(O, spec, extra)
  for k, v in pairs(extra or {}) do spec[k] = v end
  local ctx = { refreshers = {} }
  local parent = O.AceGUI:Create("SimpleGroup")
  local h = O.IconChooser(ctx, spec, parent)
  return h, parent, ctx
end

-- ── the minor ───────────────────────────────────────────────────────────────────────────────

test("icon chooser: the Options major gains OptionsIconChooser (minor 2) and O.IconChooser", function()
  local m, _, O = env()
  local lib = m.LibStub("LibKa0s-Options-1.0")
  assertTrue(lib.MINOR >= 39, "Options.lua attaches the file (from minor 39; 41 at LG-07)")
  assertEqual(lib.MODULES.OptionsIconChooser, 2)
  assertEqual(type(O.IconChooser), "function")
  assertEqual(lib.STRINGS.ICON_CHOOSER_CHOOSE, "Choose icon...")
  assertEqual(lib.STRINGS.ICON_CHOOSER_LABEL, "Icon")
end)

-- ── the row ─────────────────────────────────────────────────────────────────────────────────

test("icon chooser: the label over one row of preview, gap, Choose icon..., clear and swatch", function()
  local _, _, O = env()
  local s = store(136243)
  local h, parent, ctx = draw(O, s.spec)
  assertTrue(rawequal(parent.children[1], h.label))
  assertTrue(rawequal(parent.children[2], h.row))
  assertEqual(h.label.text, "Icon")
  local kids = h.row.children
  assertEqual(#kids, 5)
  assertTrue(rawequal(kids[1], h.preview))
  assertTrue(rawequal(kids[3], h.choose))
  assertTrue(rawequal(kids[4], h.clear))
  assertTrue(rawequal(kids[5], h.swatch))
  assertEqual(h.choose.text, "Choose icon...")
  assertEqual(h.preview.image[1], 136243, "the stored pick")
  assertEqual(#h.preview.image, 5, "a game icon is cropped")
  assertEqual(#ctx.refreshers, 1, "the row repaints on a refresh")
  assertTrue(rawequal(h.row.__iconChooser, h))
  assertTrue(h.clear.__iconChooserArt ~= nil, "the clear wears the Ka0s close icon or the client's remove atlas")
end)

test("icon chooser: no pick draws the default, and there is nothing to clear", function()
  local _, _, O = env()
  local s = store(nil)
  local h = draw(O, s.spec)
  assertEqual(h.preview.image[1], DEFAULT)
  assertTrue(h.fellBack)
  assertTrue(h.clear.disabled, "nothing to clear")
  assertFalse(h.choose.disabled)
  assertTrue(h.swatch.disabled, "no glyph, no color")
  local s2 = store(DEFAULT)
  assertTrue(draw(O, s2.spec).clear.disabled, "the default itself is nothing to clear either")
  local s3 = store(nil)
  assertEqual(draw(O, s3.spec, { default = function() return SKULL end }).preview.image[1], SKULL, "a default function")
end)

test("icon chooser: a glyph is drawn whole and its swatch is live in its color", function()
  local m, _, O = env({ catalog = true })
  local s = store(glyph(m, "star"), "ff0000")
  local h = draw(O, s.spec)
  assertEqual(h.preview.image[1], glyph(m, "star"))
  assertEqual(#h.preview.image, 1, "a glyph is not cropped")
  assertTrue(h.glyph)
  assertFalse(h.swatch.disabled)
  assertEqual(h.swatch.color.r, 1)
  assertEqual(h.swatch.color.g, 0)
  local plain = draw(O, store(SKULL, "ff0000").spec)
  assertTrue(plain.swatch.disabled, "a marker takes no color")
  assertEqual(#plain.preview.image, 1, "a marker is drawn whole")
end)

test("icon chooser: drawing the row builds no browser and loads no game icon list", function()
  local m, _, O = env()
  local calls = spyReaders(m)
  local s = store(136243)
  local _, _, ctx = draw(O, s.spec)
  ctx.refreshers[1]()
  assertEqual(calls.n, 0, "the client's icon lists are never asked")
  assertNil(O.__iconChooserLease(), "no lease until the first open")
end)

-- ── choosing ────────────────────────────────────────────────────────────────────────────────

test("icon chooser: Choose icon... opens the browser on the stored pick; Choose writes and repaints", function()
  local m, _, O = env()
  spells(m, { 136243, 136244 })
  local s = store(136243)
  local h = draw(O, s.spec)
  h.choose:__fire("OnClick")
  local lease = O.__iconChooserLease()
  assertTrue(lease ~= nil and lease:IsOpen(), "opened through the instance's lease")
  local B = lease:Browser()
  assertEqual(B:State().selected, 136243, "on the stored pick")
  assertEqual(B.owner, "TestHost", "the descriptor's addonName owns it")
  B:Select(136244)
  assertTrue((B:Choose()))
  assertEqual(s.writes[1][1], 136244)
  assertNil(s.writes[1][2])
  assertEqual(h.preview.image[1], 136244, "the row repaints")
  h.preview:__fire("OnClick")
  assertTrue(lease:IsOpen(), "the preview opens it too")
  assertTrue(rawequal(O.__iconChooserLease(), lease), "one lease per key")
end)

test("icon chooser: the clear goes back to the default through choose(nil, nil)", function()
  local _, _, O = env()
  local s = store(136243)
  local h = draw(O, s.spec)
  h.clear:__fire("OnClick")
  assertEqual(#s.writes, 1)
  assertNil(s.writes[1][1])
  assertNil(s.writes[1][2])
  assertEqual(h.preview.image[1], DEFAULT)
  assertTrue(h.clear.disabled)
  assertFalse(h.Clear(), "nothing left to clear")
  assertEqual(#s.writes, 1)
end)

test("icon chooser: the swatch writes a glyph's color, white as none, only when it changed", function()
  local m, _, O = env({ catalog = true })
  local s = store(glyph(m, "star"), "ff0000")
  local h = draw(O, s.spec)
  h.swatch:__fire("OnValueChanged", 1, 0, 0)
  assertEqual(#s.writes, 0, "unchanged")
  h.swatch:__fire("OnValueChanged", 0, 1, 0)
  assertEqual(s.writes[1][1], glyph(m, "star"), "choose(icon, color) without setColor")
  assertEqual(s.writes[1][2], "00ff00")
  h.swatch:__fire("OnValueConfirmed", 1, 1, 1)
  assertNil(s.writes[2][2], "white is none")
  local s2 = store(glyph(m, "star"), nil)
  local set = {}
  local h2 = draw(O, s2.spec, { setColor = function(c) set[#set + 1] = c; s2.color = c end })
  h2.swatch:__fire("OnValueChanged", 0, 0, 1)
  assertEqual(set[1], "0000ff", "through setColor when given")
  assertEqual(#s2.writes, 0)
  local s3 = store(136243)
  local h3 = draw(O, s3.spec)
  assertFalse(h3.SetColor(1, 0, 0), "no color on a game icon")
  assertEqual(#s3.writes, 0)
end)

test("icon chooser: the swatch hides the color picker it opened when it is released", function()
  local m, _, O = env({ catalog = true })
  local lib = m.LibStub("LibKa0s-Options-1.0")
  m.ColorPickerFrame = m.CreateFrame("Frame")
  m.ColorPickerFrame:Show()
  local h = draw(O, store(glyph(m, "star")).spec)
  h.swatch.frame:__fire("OnClick")
  assertTrue(rawequal(lib.__iconChooserPickerOwner(), h.swatch))
  O.AceGUI:Release(h.swatch)
  assertFalse(m.ColorPickerFrame:IsShown(), "the picker goes with its swatch")
  assertNil(lib.__iconChooserPickerOwner())
end)

test("icon chooser: the swatch's picker tracking leaves nothing on the frame AceGUI pools", function()
  local m, _, O = env({ catalog = true })
  local lib = m.LibStub("LibKa0s-Options-1.0")
  m.ColorPickerFrame = m.CreateFrame("Frame")
  local own = F.colorPickerType(m)
  local h = draw(O, store(glyph(m, "star")).spec)
  local frame = h.swatch.frame
  -- red under: OptionsIconChooser minor 1, a HookScript on the pooled frame (LIB-QCS-15, options-ui-§19)
  assertNil(rawget(frame, "__kitHooks"), "no one-way hook on a pooled frame")
  frame:__fire("OnClick")
  assertTrue(rawequal(lib.__iconChooserPickerOwner(), h.swatch), "the click is still noted")
  O.AceGUI:Release(h.swatch)
  assertFalse(m.ColorPickerFrame:IsShown())
  assertTrue(rawequal(frame:GetScript("OnClick"), own), "the release puts the widget's OnClick back")
  frame:__fire("OnClick")
  assertNil(lib.__iconChooserPickerOwner(), "the frame's next owner's click is not the row's")
end)

-- ── refusals ────────────────────────────────────────────────────────────────────────────────

test("icon chooser: in combat nothing opens and nothing is written", function()
  local m, _, O = env({ catalog = true })
  local s = store(glyph(m, "star"), "ff0000")
  local h = draw(O, s.spec)
  m.InCombatLockdown = function() return true end
  assertFalse(h.Open())
  h.choose:__fire("OnClick")
  assertNil(O.__iconChooserLease(), "no browser opened")
  assertFalse(h.Clear())
  h.swatch:__fire("OnValueChanged", 0, 1, 0)
  assertEqual(#s.writes, 0)
  m.InCombatLockdown = function() return false end
  assertTrue(h.Open())
end)

test("icon chooser: a combat that starts while the browser is open refuses its Choose", function()
  local m, _, O = env()
  spells(m, { 136243, 136244 })
  local s = store(136243)
  local h = draw(O, s.spec)
  assertTrue(h.Open())
  local B = O.__iconChooserLease():Browser()
  B:Select(136244)
  m.InCombatLockdown = function() return true end
  local ok, why = B:Choose()
  assertFalse(ok)
  assertEqual(why, "combat", "the lease hands the browser the instance's combat lock")
  assertEqual(#s.writes, 0)
end)

test("icon chooser: with the browser major absent the row is drawn disabled and says why", function()
  local _, IB, O = env({ files = {} })
  assertNil(IB)
  local s = store(136243)
  local h = draw(O, s.spec)
  assertEqual(h.preview.image[1], 136243, "the stored pick is still shown")
  assertTrue(h.preview.disabled)
  assertTrue(h.choose.disabled)
  assertTrue(h.clear.disabled)
  assertTrue(h.swatch.disabled)
  assertEqual(h.reason, "The icon browser is not loaded (LibKa0s-IconBrowser-1.0 is missing or too old), so this icon cannot be changed.")
  assertFalse(h.Open())
  assertFalse(h.Clear())
  assertEqual(#s.writes, 0)
  local none = draw(O, store(nil).spec)
  assertEqual(none.preview.image[1], DEFAULT, "the default without Resolve")
end)

test("icon chooser: a page drawn disabled draws the row disabled", function()
  local _, _, O = env()
  local s = store(136243)
  local ctx = { refreshers = {}, __renderDisabled = true }
  local h = O.IconChooser(ctx, s.spec, O.AceGUI:Create("SimpleGroup"))
  assertTrue(h.choose.disabled)
  assertFalse(h.Open())
end)

-- ── the spec ────────────────────────────────────────────────────────────────────────────────

test("icon chooser: a FileDataID-only row has no swatch, a game-icons browser and takes ids only", function()
  local m, _, O = env()
  spells(m, { 136243 })
  local s = store(136243, "ff0000")
  local h = draw(O, s.spec, { fileIdOnly = true, browserKey = "macro" })
  assertNil(h.swatch)
  assertEqual(#h.row.children, 4)
  assertTrue(h.Open())
  local B = O.__iconChooserLease("macro"):Browser()
  assertEqual(#B.tabs, 1)
  assertEqual(B.tabs[1].key, "game")
  B.request.onChoose(SKULL, nil)
  assertEqual(#s.writes, 0, "a path is never written")
  B.request.onChoose(136244, "ff0000")
  assertEqual(s.writes[1][1], 136244)
  assertNil(s.writes[1][2], "and never a color")
end)

test("icon chooser: the host's own lease is opened with the stored pick and the opener's fields", function()
  local _, _, O = env()
  local opened = {}
  local lease = { Open = function(_, req) opened[#opened + 1] = req; return true end }
  local valid = function() return true end
  local s = store(136243, nil)
  local h = draw(O, s.spec, { lease = lease, owner = "popup", lift = { "Win" }, valid = valid })
  assertTrue(h.Open())
  assertEqual(opened[1].icon, 136243)
  assertEqual(opened[1].owner, "popup")
  assertEqual(opened[1].lift[1], "Win")
  assertTrue(rawequal(opened[1].valid, valid))
  assertNil(O.__iconChooserLease(), "the instance builds none")
  opened[1].onChoose(136250, nil)
  assertEqual(s.writes[1][1], 136250)
end)

test("icon chooser: the host's stand-down closes the instance's lease and refuses opens until stand-up", function()
  local m, _, O = env()
  spells(m, { 136243 })
  local s = store(136243)
  -- Stood down before any lease exists: the lease built on the first click starts down.
  O.IconChooserStandDown()
  assertTrue(O.IconChooserIsStoodDown())
  local h = draw(O, s.spec)
  assertFalse(h.Open(), "refused while stood down")
  local lease = O.IconChooserLease()
  assertTrue(lease ~= nil and lease:IsStoodDown(), "a lease built later starts down")
  assertFalse(lease:Built(), "and builds no browser")
  O.IconChooserStandUp()
  assertTrue(h.Open(), "opens after stand-up")
  assertTrue(lease:IsOpen())
  -- Stood down while open: the browser closes and the row refuses again.
  O.IconChooserStandDown()
  assertFalse(lease:IsOpen(), "the open browser closes")
  assertFalse(h.Open())
  O.IconChooserStandUp()
  assertTrue(h.Open())
  assertTrue(rawequal(O.__iconChooserLease(), O.IconChooserLease()), "the tests' name answers the same lease")
end)

test("icon chooser: a FileDataID-only row hands fileIdOnly to the host's own lease in the request", function()
  local _, _, O = env()
  local opened = {}
  local lease = { Open = function(_, req) opened[#opened + 1] = req; return true end }
  local h = draw(O, store(136243, "ff0000").spec, { lease = lease, fileIdOnly = true })
  assertTrue(h.Open())
  -- red under: OptionsIconChooser minor 1, which passed no fileIdOnly in the request (LIB-ORB-17)
  assertTrue(opened[1].fileIdOnly == true, "the shared browser is FileDataID-only for this open")
  assertNil(opened[1].color, "and is handed no color")
  local plain = draw(O, store(136243).spec, { lease = lease })
  assertTrue(plain.Open())
  assertNil(opened[2].fileIdOnly, "a plain row asks for nothing")
end)

test("icon chooser: the instance's stand-down leaves a host's own lease alone", function()
  local _, _, O = env()
  local opened = 0
  local lease = { Open = function() opened = opened + 1; return true end }
  local h = draw(O, store(136243).spec, { lease = lease })
  O.IconChooserStandDown()
  assertTrue(h.Open(), "the host's lease is the host's to stand down")
  assertEqual(opened, 1)
end)

test("icon chooser: the words come from spec.L by key, read with rawget, and spec.label", function()
  local _, _, O = env()
  local L = setmetatable({ CHOOSE = "Pick an icon...", CLEAR = 7 }, { __index = function(_, k) return k end })
  local h = draw(O, store(136243).spec, { L = L, label = "Macro icon" })
  assertEqual(h.choose.text, "Pick an icon...")
  assertEqual(h.label.text, "Macro icon")
end)

test("icon chooser: a refresh repaints from the store; a released row stops painting", function()
  local _, _, O = env()
  local s = store(136243)
  local h, _, ctx = draw(O, s.spec)
  s.icon = 136299
  ctx.refreshers[1]()
  assertEqual(h.preview.image[1], 136299)
  O.AceGUI:Release(h.row)
  s.icon = 136300
  ctx.refreshers[1]()
  assertEqual(h.preview.image[1], 136299, "released: left alone")
end)

test("icon chooser: a raising get draws the default and reports, without costing the page", function()
  local m, _, O = env()
  local reported = {}
  m.geterrorhandler = function() return function(e) reported[#reported + 1] = e end end
  local h = draw(O, { get = function() error("boom") end, choose = function() end, default = DEFAULT })
  assertEqual(h.preview.image[1], DEFAULT)
  assertEqual(#reported, 1)
end)
