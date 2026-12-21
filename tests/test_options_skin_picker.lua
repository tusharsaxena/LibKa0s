-- tests/test_options_skin_picker.lua -- LibKa0s-Options-1.0's skin picker (OptionsSkinPicker.lua
-- minor 2, Options minor 34; LibKa0s#64, PK-01, PK-02 and PK-03 of Ka0sAddonsCommonTasks
-- docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER, and LK-11 of docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS):
-- O.SkinPicker, O.HideSkinPicker,
-- lib.SKIN_PICKER_STRINGS and the library-level queue, lib.__pickerQueue.
--
-- What it pins: the attach and the file's pairing; the window (shown, one per owner, about 308
-- wide, DIALOG, toplevel, clamped, movable, its center 75% of the way up UIParent on every show,
-- titled "Choose a skin", the addon's label on its own line above the dropdown, never cut off: the
-- window widens to it, on every show and skin change); the dropdown button naming the skin worn now
-- with its three swatches; the list of every skin, each row three swatches and the skin's name in
-- that skin's own body face and size; a pick previewing (the Skin major moves, the window repaints,
-- no write and no popup), closing the list and not the window; Apply saving through the owner's
-- write seam, the one reload popup a pick asked for, then the close; the close control and Escape
-- putting the preview back with no write; "Apply to all Ka0s addons" (hidden alone; the whole of
-- the Skin tab's copy; one popup; every queued picker dismissed); combat refusing a pick, Apply,
-- Apply to all and the gear; the eye (absent without onPreview, working while a preview is pending,
-- the picker raised after it over the HIGH window it opens) and the gear (saves, then onSettings,
-- or the panel opened at spec.page and its Skin tab, then the close); onClose once per showing, by
-- every route; a dismissal putting back the owner's stored choice as it reads at the close;
-- a shown StaticPopup re-raised on show; the icons through LibKa0s-Media-1.0 and their glyphs
-- without it; spec.strings; and the degraded paths. Cases whose behavior PK-02 or PK-03 changed
-- carry a "red under" line naming the behavior they replaced.
--
-- One window across two Options instances sharing one library table (a second owner queued,
-- answered nil, "queued", shown when the first closes, taken out by its own HideSkinPicker; waiting
-- out combat) is tests/test_options_skin_picker_shared.lua's.
--
-- Every case runs on a fresh client (the paint and layer recorders, Core, the whole Skin major,
-- Pool and every Options file), so the owners one case registers never reach another, and neither
-- does the library's queue.

local K = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  K.test, K.assertEqual, K.assertTrue, K.assertFalse, K.assertNil
local F = dofile("tests/fixture_skin_paint.lua")
local Loader = dofile("tests/_kit/loader.lua")

--- The fresh client, the owners, an instance and a spec: tests/fixture_skin_picker.lua, shared with
--- tests/test_options_skin_verb.lua.
local Bench = dofile("tests/fixture_skin_picker.lua")
local OWNER, OTHER, THIRD = Bench.OWNER, Bench.OTHER, Bench.THIRD
local env, register, instance, specFor = Bench.env, Bench.register, Bench.instance, Bench.specFor
local LSM = Bench.LSM

local function hex3(def, i)
  local r, g, b = tostring(def.swatches[i]):match("^#?(%x%x)(%x%x)(%x%x)")
  return F.rgba({ tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255, 1 })
end

local function swatchesOf(m, list)
  local out = {}
  for i, t in ipairs(list) do out[i] = F.rgba(m.__paint(t).color) end
  return out
end

local applied = Bench.applied

local pickRow = Bench.pickRow

-- ── the attach ───────────────────────────────────────────────────────────────────────────────

test("skin picker: OptionsSkinPicker is minor 15, paired on the shell, and attaches three members", function()
  local _, _, lib = env()
  assertEqual(lib.MODULES.OptionsSkinPicker, 15)
  assertEqual(lib.__pickerMinor, 15)
  assertTrue(lib.SKIN_PICKER_STRINGS.APPLY_ALL_TIP:find("skin source, skin, scope, font, texture and font outline", 1, true) ~= nil,
    "the tooltip words it as the Skin tab's copy does")
  assertEqual(lib.__pickerShellMinor, lib.MINOR, "paired on the shell's minor")
  assertTrue(lib.MINOR >= 34, "Options minor 34 attaches it")
  assertEqual(type(lib.SKIN_PICKER_STRINGS), "table")
  assertEqual(lib.SKIN_PICKER_STRINGS.TITLE, "Choose a skin")
  assertNil(lib.SKIN_PICKER_STRINGS.TITLE_FOR, "retired: the addon's name has its own line (R-11)")
  assertEqual(lib.SKIN_PICKER_STRINGS.APPLY, "Apply")
  assertEqual(lib.SKIN_PICKER_STRINGS.APPLY_ALL, "Apply to all Ka0s addons")
  assertEqual(type(lib.__pickerQueue), "table", "the library-level queue")
  assertEqual(type(lib.__pickerQueue.waiting), "table")
  assertEqual(lib.MODULES.OptionsSkinPickerQueue, 4, "the queue, peeled at picker minor 12 (LK-P1), SkinNoticeArm at its minor 2, settleDefault at 3, the warm at 4")
  assertEqual(lib.__pickerQueueMinor, 4)
  assertEqual(lib.__pickerQueueShellMinor, lib.MINOR, "the queue paired on the shell's minor")
  local O = instance(lib, OWNER)
  assertEqual(type(O.SkinPicker), "function")
  assertEqual(type(O.HideSkinPicker), "function")
  assertEqual(type(O.SkinVerb), "function", "the /xx skin act (LK-11)")
end)

test("skin picker: a newer attach of the file adopts the queue already on the library table", function()
  -- red under: a queue created per file load (a second copy's picker would not see the first's).
  -- The queue lives in OptionsSkinPickerQueue.lua since picker minor 12 (LK-P1), so both files run
  -- again, as a newer copy of each would.
  local m, _, lib = env()
  local q = lib.__pickerQueue
  q.waiting[1] = { owner = "Kept" }
  lib.__pickerMinor = nil   -- as a newer minor would find it: the guard lets the file run again
  lib.__pickerQueueMinor = nil
  Loader.load("LibKa0s/OptionsSkinPicker.lua", nil, m)
  Loader.load("LibKa0s/OptionsSkinPickerQueue.lua", nil, m)
  assertTrue(lib.__pickerQueue == q, "the same table")
  assertEqual(q.waiting[1].owner, "Kept", "with what it held")
  lib.__pickerQueue = { current = false }
  lib.__pickerMinor = nil
  lib.__pickerQueueMinor = nil
  Loader.load("LibKa0s/OptionsSkinPicker.lua", nil, m)
  Loader.load("LibKa0s/OptionsSkinPickerQueue.lua", nil, m)
  assertEqual(type(lib.__pickerQueue.waiting), "table", "a queue missing its list gains one")
end)

-- ── the window ───────────────────────────────────────────────────────────────────────────────

test("skin picker: shows one small DIALOG, toplevel, clamped window naming the addon and the skin worn now",
function()
  -- red under: TITLE_FOR, which put the addon in the title, where a long label was cut off (R-11);
  -- and HIGH (PK-03).
  local m, Skin, lib = env()
  local store = register(Skin, OWNER, "obsidian")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertTrue(f ~= nil and f:IsShown(), "shown")
  local layers = m.__layers(f)
  assertEqual(layers.strata, "DIALOG", "frame-layering T6: a dialog the player answers")
  assertTrue(layers.toplevel, "toplevel (frame-layering §4)")
  assertTrue(layers.clamped, "clamped")
  assertEqual(f:GetWidth(), 308)
  assertEqual(f.title:GetText(), "Choose a skin", "the title")
  assertEqual(f.ownerLabel:GetText(), OWNER .. " Label", "the addon's label on its own line")
  local def = Skin:GetSkin("obsidian")
  assertEqual(f.dd.text:GetText(), def.label, "the dropdown names the skin worn now")
  local sw = swatchesOf(m, f.dd.swatches)
  assertEqual(#sw, 3, "three swatches")
  for i = 1, 3 do assertEqual(sw[i], hex3(def, i), "swatch " .. i) end
  assertTrue(O.SkinPicker(specFor(store)) == f, "one window per owner")
  assertTrue(Skin.painted[f] ~= nil and Skin.painted[f].owner == OWNER, "painted for the owner")
end)

test("skin picker: the window's center sits 75% of the way up UIParent, re-anchored on every show", function()
  -- red under: SetPoint("CENTER") once at build (the window over the main window the eye opens).
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  local pts = rawget(f, "__pts")
  assertEqual(#pts, 1, "one anchor")
  assertEqual(pts[1][1], "CENTER")
  assertTrue(pts[1][2] == m.UIParent, "on UIParent")
  assertEqual(pts[1][3], "BOTTOM")
  assertEqual(pts[1][4], 0)
  assertEqual(pts[1][5], 768 * 0.75, "75% of UIParent's height")
  assertEqual(rawget(f, "__movable"), true, "movable")
  O.HideSkinPicker()
  m.uiHeight = 1080
  O.SkinPicker(specFor(store))
  pts = rawget(f, "__pts")
  assertEqual(#pts, 1, "the old anchor cleared")
  assertEqual(pts[1][5], 1080 * 0.75, "read again on the next show")
end)

test("skin picker: the list holds every skin, three swatches each and its name in its own face", function()
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertFalse(f.list:IsShown(), "the list starts closed")
  local closedH = f:GetHeight()
  f.dd:__fire("OnClick")
  assertTrue(f.list:IsShown(), "a click opens it")
  assertEqual(f:GetHeight(), closedH, "the list lays over the window (T8, LK-A3), it grows nothing")
  local skins = Skin:Skins()
  local rows = {}
  for _, row in ipairs({ f.list:GetChildren() }) do if row.key then rows[#rows + 1] = row end end
  assertEqual(#rows, #skins, "a row per skin")
  for i, def in ipairs(skins) do
    local row = rows[i]
    assertEqual(row.key, def.key, "in Skin:Skins() order")
    assertEqual(row.text:GetText(), def.label)
    local sw = swatchesOf(m, row.swatches)
    assertEqual(#sw, 3, def.key .. ": three swatches")
    for j = 1, 3 do assertEqual(sw[j], hex3(def, j), def.key .. " swatch " .. j) end
    local T = Skin:ResolveSkin(def.key)
    local face = LSM["font:" .. tostring(T["font.body"])]
    local path, size = row.text:GetFont()
    if face then
      assertEqual(path, face, def.key .. ": its own body face")
      assertEqual(size, T["font.bodySize"], def.key .. ": its own body size")
    else
      assertNil(path, def.key .. ": a face LSM lacks leaves the row's normal font")
    end
  end
  f.dd:__fire("OnClick")
  assertFalse(f.list:IsShown(), "a second click closes it")
end)

test("skin picker: the addon's label sits on its own line above the dropdown, as a heading", function()
  -- red under: TITLE_FOR, "Choose a skin for <label>" in the title, cut off past 224 px (R-11).
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  local fs = f.ownerLabel
  assertTrue(fs ~= nil, "frame.ownerLabel")
  assertEqual(fs:GetText(), OWNER .. " Label", "Skin:OwnerLabel(owner)")
  assertEqual(rawget(fs, "__wordWrap"), false, "one line")
  assertEqual(rawget(fs, "__justifyH"), "LEFT")
  local function topY(frame)
    for _, pt in ipairs(rawget(frame, "__pts") or rawget(frame, "__points") or {}) do
      if pt[1] == "TOPLEFT" then return pt[5] end
    end
  end
  local labelY, ddY = topY(fs), topY(f.dd)
  assertTrue(labelY ~= nil and ddY ~= nil, "both anchored by their top left")
  assertTrue(labelY > ddY, "the label above the dropdown")
  assertTrue(labelY < -8, "and below the title")
  assertEqual(Skin.painted[fs] and Skin.painted[fs].owner, OWNER, "painted for the owner")
  assertEqual(F.rgba(m.__paint(fs).textColor), F.tok(Skin, "ka0s", "text.heading"), "the heading role")
  register(Skin, OTHER)
  local B = instance(lib, OTHER)
  O.HideSkinPicker()
  local g = B.SkinPicker(specFor(store))
  assertEqual(g.ownerLabel:GetText(), OTHER .. " Label", "each owner's own label")
end)

test("skin picker: a long label widens the window to its unbounded width, never cutting it off", function()
  -- red under: a fixed 280 wide window whose one-line title truncated the longest roster label.
  local m, Skin, lib = env()
  local long = "Ka0s Premade Groups Filter Extension"
  local store = { source = "ka0s", skin = "ka0s" }
  Skin:RegisterOwner("PremadeGroupsFilterExtension", {
    label = long,
    get = function() return { source = store.source, skin = store.skin } end,
    set = function(src, sk) store.source, store.skin = src, sk end,
  })
  local width = 300
  local create = m.CreateFrame
  m.CreateFrame = function(...)
    local fr = create(...)
    local mk = fr.CreateFontString
    rawset(fr, "CreateFontString", function(self, ...)
      local fs = mk(self, ...)
      rawset(fs, "GetUnboundedStringWidth", function(s2)
        return s2:GetText() == long and width or 0
      end)
      return fs
    end)
    return fr
  end
  local O = instance(lib, "PremadeGroupsFilterExtension")
  local f = O.SkinPicker(specFor(store, { owner = "PremadeGroupsFilterExtension" }))
  assertEqual(f.ownerLabel:GetText(), long)
  assertEqual(f:GetWidth(), 300 + 2 * 12, "the label's width plus the side padding")
  assertEqual(f.title:GetText(), "Choose a skin", "the title is unchanged")
  width = 250.4
  O.HideSkinPicker()
  O.SkinPicker(specFor(store, { owner = "PremadeGroupsFilterExtension" }))
  assertEqual(f:GetWidth(), 308, "never narrower than 308: refit on every show")
end)

test("skin picker: a skin change that moves the label's width refits the window", function()
  -- red under: a width set once at build.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local width = 0
  local create = m.CreateFrame
  m.CreateFrame = function(...)
    local fr = create(...)
    local mk = fr.CreateFontString
    rawset(fr, "CreateFontString", function(self, ...)
      local fs = mk(self, ...)
      rawset(fs, "GetUnboundedStringWidth", function() return width end)
      return fs
    end)
    return fr
  end
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertEqual(f:GetWidth(), 308)
  width = 290.2
  pickRow(f, "ember")
  assertEqual(f:GetWidth(), 291 + 2 * 12, "refit on the owner's looks changing, rounded up")
  width = 10
  Skin:SetChoice(OWNER, "ka0s", "ka0s")
  assertEqual(f:GetWidth(), 308, "and back")
end)

-- ── preview, Apply, dismiss ──────────────────────────────────────────────────────────────────

test("skin picker: a pick previews: the Skin major moves live, nothing is written, the window stays", function()
  -- red under: minor 1's pick, which called spec.set(source, key) at once.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  assertEqual(applied(Skin, OWNER), "ember", "the Skin major moved")
  assertNil(store.calls, "the owner's write seam was not called")
  assertEqual(store.skin, "ka0s", "the profile still holds the skin it had")
  assertFalse(f.list:IsShown(), "the list closes")
  assertTrue(f:IsShown(), "the window stays")
  assertEqual(f.dd.text:GetText(), Skin:GetSkin("ember").label, "the dropdown names the pending pick")
  assertEqual(F.rgba(m.__paint(f.title).textColor), F.tok(Skin, "ember", "title.text"), "the window repainted live")
  assertEqual(#m.popups, 0, "no popup")
  assertNil(store.closed, "a pick does not close the window")
end)

test("skin picker: Apply saves the pending pick through the owner's seam, then closes", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertTrue(f.apply:IsShown(), "the Apply button")
  assertEqual(f.apply.text:GetText(), "Apply")
  assertTrue(Skin.painted[f.apply] ~= nil and Skin.painted[f.apply].regions.primary == true,
    "painted through the owner's facade as a primary button")
  pickRow(f, "glass")
  pickRow(f, "ember")
  f.apply:__fire("OnClick")
  assertEqual(#store.calls, 1, "one write, the last pick")
  assertEqual(store.calls[1][1], "ka0s", "the stored source kept")
  assertEqual(store.calls[1][2], "ember")
  assertEqual(applied(Skin, OWNER), "ember", "the Skin major stays on it")
  assertFalse(f:IsShown(), "the window closes")
  assertEqual(store.closed, 1, "onClose once: the host marks the picker seen")
  local g = O.SkinPicker(specFor(store))
  g.apply:__fire("OnClick")
  assertEqual(#store.calls, 1, "Apply with nothing picked writes nothing")
  assertEqual(store.closed, 2, "and closes")
end)

test("skin picker: a pick that asks for a reload raises the one popup at Apply, not at the pick", function()
  -- red under: minor 1, which raised the popup on the pick itself.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  local setChoice = Skin.SetChoice
  Skin.SetChoice = function(self, owner, src, key)
    setChoice(self, owner, src, key)
    return true, key == "glass"
  end
  pickRow(f, "glass")
  pickRow(f, "ember")
  assertEqual(#m.popups, 0, "no popup while previewing")
  f.apply:__fire("OnClick")
  assertEqual(#m.popups, 1, "one popup: a pick in this showing asked for it")
  assertEqual(m.popups[1].which, "LIBKA0S_SKIN_RELOAD")
  assertEqual(m.popups[1].a1, OWNER .. " Label")
  assertEqual(store.calls[1][2], "ember")
end)

test("skin picker: the close control and Escape put the preview back and write nothing", function()
  -- red under: minor 1, where a pick had already written and a close kept it.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER, "obsidian")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f.close:__fire("OnClick")
  assertEqual(applied(Skin, OWNER), "obsidian", "back to the choice the window opened with")
  assertNil(store.calls, "no write")
  assertEqual(store.closed, 1, "onClose ran: the dismissal still counts as seen")
  -- Skin minor 20 (PL-LK-X3): the closed window is hidden, so the revert's repaint waits for its next show.
  assertTrue(Skin.__pending[f] == true, "the hidden window waits for its next show")
  O.SkinPicker(specFor(store))
  -- The client fires the window's OnShow, then its watcher's, as the window comes back into view.
  f:__fire("OnShow"); Skin.__showWatch[f]:__fire("OnShow")
  assertEqual(F.rgba(m.__paint(f.title).textColor), F.tok(Skin, "obsidian", "title.text"), "repainted back")
  pickRow(f, "glass")
  f:Hide(); f:__fire("OnHide")   -- Escape: UISpecialFrames hides it
  assertEqual(applied(Skin, OWNER), "obsidian", "Escape puts it back too")
  assertNil(store.calls)
  assertEqual(store.closed, 2)
  assertEqual(#m.popups, 0)
end)

test("skin picker: a close puts back the owner's stored choice now, not the one the window opened with",
function()
  -- red under: revert() to the choice the window opened with, which clobbered a skin the Skin tab
  -- or a profile change stored while the picker was up (PK-03).
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  Skin:SetChoice(OWNER, "ka0s", "obsidian")    -- the owner's seam (the Skin tab) wrote obsidian
  store.source, store.skin = "ka0s", "obsidian"
  f.close:__fire("OnClick")
  assertEqual(applied(Skin, OWNER), "obsidian", "the stored choice is worn")
  assertNil(store.calls, "the picker wrote nothing")
  assertNil(store.writes, "nor did the Skin major's setter run")
  assertEqual(store.skin, "obsidian")
  O.SkinPicker(specFor(store))
  pickRow(f, "glass")
  store.skin = "ember"                         -- a profile change: the store moved alone
  O.HideSkinPicker()
  assertEqual(applied(Skin, OWNER), "ember", "the profile's choice, read through spec.get")
  assertNil(store.calls)
end)

test("skin picker: a close with no usable spec.get puts back the choice the window opened with",
function()
  -- red under: revert() falling back to Skin:GetChoice, which by then answers the preview, so a
  -- host with no get, a get that raises or a get naming an unknown skin kept the unsaved preview
  -- worn after the close (PK-03).
  local m, Skin, lib = env()
  local errs = 0
  m.geterrorhandler = function() return function() errs = errs + 1 end end
  local store = register(Skin, OWNER, "obsidian")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store, { get = false }))
  pickRow(f, "ember")
  assertEqual(applied(Skin, OWNER), "ember", "the preview is worn")
  f.close:__fire("OnClick")
  assertEqual(applied(Skin, OWNER), "obsidian", "no spec.get: the opened choice is back")
  assertNil(store.calls, "no write")
  O.SkinPicker(specFor(store, { get = function() error("get broke") end }))
  pickRow(f, "glass")
  local before = errs
  O.HideSkinPicker()
  assertEqual(applied(Skin, OWNER), "obsidian", "a raising spec.get: the opened choice is back")
  assertTrue(errs > before, "the error is reported")
  O.SkinPicker(specFor(store, { get = function() return { source = "ka0s", skin = "no-such-skin" } end }))
  pickRow(f, "ember")
  f:Hide(); f:__fire("OnHide")
  assertEqual(applied(Skin, OWNER), "obsidian", "an unknown skin key: the opened choice is back")
  assertNil(store.calls)
end)

test("skin picker: the eye keeps working while a preview is pending, and keeps the preview", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local previews = 0
  local f = O.SkinPicker(specFor(store, { onPreview = function() previews = previews + 1 end }))
  pickRow(f, "ember")
  f.preview:__fire("OnClick")
  assertEqual(previews, 1)
  assertTrue(f:IsShown(), "the eye does not close the window")
  assertEqual(applied(Skin, OWNER), "ember", "the preview stays on")
  f.apply:__fire("OnClick")
  assertEqual(store.calls[1][2], "ember", "and Apply still saves it")
end)

test("skin picker: the window the eye opens, HIGH and toplevel, does not cover the picker", function()
  -- red under: the picker at HIGH, the strata of the addon's own window, and no raise after
  -- onPreview, so the toplevel main window the eye showed came up over it (PK-03).
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local main
  local f = O.SkinPicker(specFor(store, { onPreview = function()
    main = main or m.CreateFrame("Frame", "PickerHostMain", m.UIParent)
    main:SetFrameStrata("HIGH")
    main:SetToplevel(true)
    main:Show()
  end }))
  local order = {}
  local raise = rawget(f, "Raise")
  rawset(f, "Raise", function(self)
    order[#order + 1] = main and main:IsShown() and "after" or "before"
    return raise(self)
  end)
  f.preview:__fire("OnClick")
  assertTrue(main ~= nil and main:IsShown(), "the eye opened the addon's window")
  local strata = { HIGH = 4, DIALOG = 5 }
  assertTrue((strata[m.__layers(f).strata] or 0) > strata[m.__layers(main).strata],
    "the picker's strata is above the HIGH window's")
  assertEqual(order[#order], "after", "and it is raised after onPreview returns")
  local raised = m.__layers(f).raised
  O.SkinPicker(specFor(store, { onPreview = function() error("host failed") end }))
  local errs = 0
  m.geterrorhandler = function() return function() errs = errs + 1 end end
  f.preview:__fire("OnClick")
  assertEqual(errs, 1, "a raising onPreview is reported")
  assertEqual(m.__layers(f).raised, raised + 1, "and the picker is still raised")
end)

test("skin picker: showing re-raises a shown StaticPopup, so a reload popup stays above the next picker",
function()
  -- red under: a picker that did not re-raise (frame-layering-§4, a DIALOG window; PK-03).
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local popup = m.CreateFrame("Frame", "StaticPopup1", m.UIParent)
  popup:Show()
  local saved = rawget(_G, "StaticPopup1")
  _G.StaticPopup1 = popup
  local ok, err = pcall(function()
    O.SkinPicker(specFor(store))
    assertEqual(m.__layers(popup).raised, 1, "the shown popup raised once")
  end)
  _G.StaticPopup1 = saved
  if not ok then error(err, 0) end
end)

test("skin picker: in combat a pick, Apply and Apply to all write nothing and leave the window up", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local other = register(Skin, OTHER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "glass")
  lib.__combatLocked = true
  pickRow(f, "ember")
  assertEqual(applied(Skin, OWNER), "glass", "the pick in combat moved nothing")
  f.apply:__fire("OnClick")
  f.applyAll:__fire("OnClick")
  lib.__combatLocked = false
  assertNil(store.calls, "the seam was not called")
  assertNil(other.writes, "no other owner written")
  assertEqual(applied(Skin, OTHER), "ka0s")
  assertTrue(f:IsShown(), "the window stays")
  assertNil(store.closed, "not marked seen")
  f.apply:__fire("OnClick")
  assertEqual(store.calls[1][2], "glass", "out of combat Apply saves the preview made before")
end)

test("skin picker: in combat the close control still closes, putting a pending preview back unwritten",
function()
  -- Pinned as intended: the put-back is no write, so combat does not refuse it (the header's rule).
  local _, Skin, lib = env()
  local store = register(Skin, OWNER, "obsidian")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  lib.__combatLocked = true
  f.close:__fire("OnClick")
  lib.__combatLocked = false
  assertFalse(f:IsShown(), "the window closes")
  assertEqual(applied(Skin, OWNER), "obsidian", "back to the choice the window opened with")
  assertNil(store.calls, "no write")
  assertEqual(store.closed, 1, "onClose once")
end)

-- ── Apply to all Ka0s addons ─────────────────────────────────────────────────────────────────

test("skin picker: Apply to all is hidden while no other skin owner is registered", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertFalse(f.applyAll:IsShown(), "alone, no button")
  O.HideSkinPicker()
  register(Skin, OTHER)
  O.SkinPicker(specFor(store))
  assertTrue(f.applyAll:IsShown(), "another owner registered: shown on the next show")
  assertEqual(f.applyAll.text:GetText(), "Apply to all Ka0s addons")
end)

test("skin picker: Apply to all saves here and gives every other owner what the Skin tab's copy gives", function()
  -- red under: the skin half alone (minors 1 to 3 and until LK-A3 of the font run): the picker now
  -- shows the scope, font, texture and outline, so its copy carries them, by lib.__copySettings.
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local other = register(Skin, OTHER)
  local third = register(Skin, THIRD, "glass")
  Skin:SetIgnore(OTHER, true, false)
  Skin:SetOverride(OTHER, "Ka0s Expressway", nil)
  Skin:SetOutline(OTHER, "off")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f.applyAll:__fire("OnClick")
  assertEqual(store.calls[1][2], "ember", "this owner saved, as Apply does")
  for _, row in ipairs({ { OTHER, other }, { THIRD, third } }) do
    local name, st = row[1], row[2]
    assertEqual(applied(Skin, name), "ember", name .. ": the Skin major moved")
    local w = st.writes[#st.writes]
    assertEqual(w[1], "ka0s", name .. ": the source")
    assertEqual(w[2], "ember", name .. ": the skin, through its own registered setter")
    assertEqual(w[3].panel, false, name .. ": this owner's scope")
    assertEqual(w[4].font, false, name .. ": this owner's font")
    assertEqual(w[4].texture, false, name .. ": this owner's texture")
    assertEqual(Skin:GetOutline(name), "hud", name .. ": the mode this owner wears")
  end
  assertEqual(Skin:GetOutline(OWNER), "hud", "this owner never set an outline")
  assertEqual(Skin:GetOutline(OTHER), "hud", "the other owner takes it")
  assertEqual(select(1, Skin:GetIgnore(OTHER)), false, "and the scope")
  assertNil((Skin:GetOverride(OTHER)), "and the font")
  assertFalse(f:IsShown(), "the window closes")
  assertEqual(store.closed, 1)
end)

test("skin picker: Apply to all raises one reload popup naming every addon that needs it", function()
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  register(Skin, OTHER)
  register(Skin, THIRD)
  local setChoice = Skin.SetChoice
  Skin.SetChoice = function(self, owner, src, key)
    setChoice(self, owner, src, key)
    return true, owner ~= OTHER
  end
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f.applyAll:__fire("OnClick")
  assertEqual(#m.popups, 1, "one popup")
  assertEqual(m.popups[1].a1, OWNER .. " Label, " .. THIRD .. " Label", "this addon, then the others that need it")
end)

test("skin picker: Apply to all dismisses every queued picker, each onClose run, none shown", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local other = register(Skin, OTHER)
  local third = register(Skin, THIRD)
  local A, B, C = instance(lib, OWNER), instance(lib, OTHER), instance(lib, THIRD)
  local f = A.SkinPicker(specFor(store))
  assertNil(B.SkinPicker(specFor(other)), "queued")
  assertNil(C.SkinPicker(specFor(third)), "queued")
  f.applyAll:__fire("OnClick")
  assertEqual(other.closed, 1, "the queued picker counts as seen")
  assertEqual(third.closed, 1)
  assertEqual(#lib.__pickerQueue.waiting, 0, "the queue is empty")
  assertNil(lib.__pickerQueue.current, "and nothing is up")
  assertEqual(applied(Skin, OTHER), "ka0s", "they got the skin this window wore: no pick, Ka0s Default")
end)

-- ── the gear ─────────────────────────────────────────────────────────────────────────────────

test("skin picker: the gear saves, opens the page itself, then the Skin tab, then closes", function()
  -- red under: O.OpenOptionsPanel() with no page (the landing page), and a gear that saved nothing.
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local calls = {}
  O.OpenOptionsPanel = function(page) calls[#calls + 1] = "open:" .. tostring(page) end
  O.SelectTab = function(page, tab) calls[#calls + 1] = "tab:" .. tostring(page) .. "/" .. tostring(tab) end
  local f = O.SkinPicker(specFor(store, { page = "general" }))
  assertEqual(f.settings.__tip, "Keep these choices and open the Skin settings")
  pickRow(f, "ember")
  f.settings:__fire("OnClick")
  assertEqual(store.calls[1][2], "ember", "the pending pick saved first")
  assertEqual(table.concat(calls, ","), "open:general,tab:general/Appearance", "the page, then the Skin tab")
  assertFalse(f:IsShown(), "and the window closes")
  assertEqual(store.closed, 1, "onClose once")
  assertEqual(applied(Skin, OWNER), "ember", "the saved pick is not put back")
  calls = {}
  O.SkinPicker(specFor(store, { page = "general", tab = "Look" }))
  f.settings:__fire("OnClick")
  assertEqual(calls[2], "tab:general/Look", "spec.tab names another key")
  local own = 0
  O.SkinPicker(specFor(store, { onSettings = function() own = own + 1 end }))
  calls = {}
  f.settings:__fire("OnClick")
  assertEqual(own, 1, "spec.onSettings replaces the default")
  assertEqual(#calls, 0)
end)

test("skin picker: in combat the gear opens nothing and the window stays up, not marked seen", function()
  -- red under: hide() after a refused OpenOptionsPanel (onClose set pickerSeen with nothing opened).
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local own = 0
  local f = O.SkinPicker(specFor(store, { onSettings = function() own = own + 1 end }))
  pickRow(f, "ember")
  lib.__combatLocked = true
  f.settings:__fire("OnClick")
  lib.__combatLocked = false
  assertEqual(own, 0, "spec.onSettings not called in combat")
  assertNil(store.calls, "nothing saved")
  assertTrue(f:IsShown(), "the window stays")
  assertNil(store.closed, "onClose did not run")
  O.SkinPicker(specFor(store))
  O.OpenOptionsPanel = function() return false end
  f.settings:__fire("OnClick")
  assertTrue(f:IsShown(), "a panel that refused to open leaves the window up")
  assertNil(store.closed)
end)

-- ── icons, strings, degradation ──────────────────────────────────────────────────────────────

test("skin picker: the reset buttons and the arrow are Media's, and client art without it", function()
  local m, Skin, lib = env({ media = true })
  local store = register(Skin, OWNER)
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { onPreview = function() end }))
  local Media = m.LibStub("LibKa0s-Media-1.0")
  assertEqual(m.__paint(f.reset.font.icon).texture, Media.Icon(OWNER, "reset"))
  assertEqual(m.__paint(f.dd.arrow).texture, Media.Icon(OWNER, "chevron-down"))
  local m2, Skin2, lib2 = env()
  local store2 = register(Skin2, OWNER)
  local f2 = instance(lib2, OWNER).SkinPicker(specFor(store2, { onPreview = function() end }))
  assertEqual(m2.__paint(f2.reset.font.icon).texture, "Interface\\Buttons\\UI-RefreshButton")
  assertEqual(m2.__paint(f2.dd.arrow).texture, "Interface\\ChatFrame\\ChatFrameExpandArrow")
end)

test("skin picker: the icons come from LibKa0s-Media-1.0, and are glyphs without it", function()
  local m, Skin, lib = env({ media = true })
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store, { onPreview = function() end }))
  local Media = m.LibStub("LibKa0s-Media-1.0")
  assertTrue(Media.Icon(OWNER, "eye") ~= nil and Media.Icon(OWNER, "settings") ~= nil, "both names are Media's")
  assertEqual(m.__paint(f.preview.icon).texture, Media.Icon(OWNER, "eye"))
  assertEqual(m.__paint(f.settings.icon).texture, Media.Icon(OWNER, "settings"))
  local m2, Skin2, lib2 = env()
  local store2 = register(Skin2, OWNER)
  local f2 = instance(lib2, OWNER).SkinPicker(specFor(store2, { onPreview = function() end }))
  assertNil(f2.preview.icon, "no Media, no icon")
  assertEqual(f2.preview.text:GetText(), lib2.SKIN_PICKER_STRINGS.PREVIEW_GLYPH)
  -- The gear is a header mark from OptionsSkinPicker minor 12 (LibKa0s#86): its glyph is the strip's.
  assertEqual(f2.settings.label:GetText(), m2.LibStub("LibKa0s-Widgets-1.0").HEADER_STRINGS.SETTINGS_GLYPH)
end)

test("skin picker: the eye shows only with onPreview, and calls it", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  assertFalse(f.preview:IsShown(), "no onPreview, no eye")
  local previews = 0
  O.SkinPicker(specFor(store, { onPreview = function() previews = previews + 1 end }))
  assertTrue(f.preview:IsShown(), "the eye")
  assertEqual(f.preview.__tip, "Preview: open test mode")
  f.preview:__fire("OnClick")
  assertEqual(previews, 1)
  assertTrue(f:IsShown(), "the eye does not close the window")
  assertNil(store.closed)
end)

test("skin picker: spec.strings translates the title, the buttons, the tips and a skin's name", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  register(Skin, OTHER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store, { strings = {
    TITLE = "Skin waehlen", SETTINGS_TIP = "Einstellungen", SKIN_ka0s = "Ka0s (de)",
    APPLY = "Anwenden", APPLY_ALL = "Allen geben", APPLY_TIP = "Behalten" } }))
  assertEqual(f.title:GetText(), "Skin waehlen")
  assertEqual(f.ownerLabel:GetText(), OWNER .. " Label", "the label is the owner's, not a word")
  assertEqual(f.settings.__tip, "Einstellungen")
  assertEqual(f.dd.text:GetText(), "Ka0s (de)")
  assertEqual(f.apply.text:GetText(), "Anwenden")
  assertEqual(f.apply.__tip, "Behalten")
  assertEqual(f.applyAll.text:GetText(), "Allen geben")
  assertEqual(lib.SKIN_PICKER_STRINGS.TITLE, "Choose a skin", "the library's words are not written through")
  O.HideSkinPicker()
  O.SkinPicker(specFor(store, { strings = { TITLE = "100% %d" } }))
  assertEqual(f.title:GetText(), "100% %d", "a title is shown verbatim, never formatted")
end)

test("skin picker: nil with no Skin major, or for an owner that never registered", function()
  local _, _, lib = env({ noSkin = true })
  assertNil(instance(lib, OWNER).SkinPicker({}), "no Skin major")
  local _, Skin2, lib2 = env()
  assertNil(instance(lib2, OWNER).SkinPicker({}), "not registered")
  register(Skin2, "Other")
  assertTrue(instance(lib2, OWNER).SkinPicker({ owner = "Other" }) ~= nil, "spec.owner names the owner")
  instance(lib2, OWNER).HideSkinPicker()   -- nothing shown on this instance: a no-op
  assertEqual(lib2.__pickerQueue.current.owner, "Other", "the other instance's window stays up")
end)

-- ── a skin change resets the overrides (minor 3: LK-07, the owner's item 1, D-10) ─────────────

test("skin picker: a pick to another skin previews with the overrides cleared, and writes nothing", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", "Ka0s Flat")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  local font, texture = Skin:GetOverride(OWNER)
  assertNil(font); assertNil(texture, "the preview wears the new skin's own font and texture")
  assertNil(store.calls, "no write")
  pickRow(f, "ka0s")
  font, texture = Skin:GetOverride(OWNER)
  assertEqual(font, "Ka0s Expressway", "back to the skin the window opened with: its overrides back")
  assertEqual(texture, "Ka0s Flat")
  assertNil(store.calls, "still no write")
end)

test("skin picker: a close or Escape puts back the overrides the window opened with", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", nil)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "glass")
  f.close:__fire("OnClick")
  assertEqual(applied(Skin, OWNER), "ka0s")
  assertEqual((Skin:GetOverride(OWNER)), "Ka0s Expressway", "the close restores the font")
  O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f:Hide(); f:__fire("OnHide")
  assertEqual((Skin:GetOverride(OWNER)), "Ka0s Expressway", "Escape too")
  assertNil(store.calls, "no write")
end)

test("skin picker: Apply writes the cleared overrides only when the saved skin's look changed", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", "Ka0s Flat")
  Skin:SetOutline(OWNER, "off")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  pickRow(f, "ka0s")
  f.apply:__fire("OnClick")
  assertEqual(#store.calls, 1, "back on the opened skin: the skin write alone")
  assertEqual((Skin:GetOverride(OWNER)), "Ka0s Expressway", "and the overrides stay")
  store.calls = nil
  local g = O.SkinPicker(specFor(store))
  pickRow(g, "obsidian")
  g.apply:__fire("OnClick")
  assertEqual(#store.calls, 2, "the skin write, then the media write")
  assertEqual(store.calls[1][2], "obsidian")
  local media = store.calls[2][4]
  assertNil(store.calls[2][1]); assertNil(store.calls[2][2])
  assertEqual(media.font, false); assertEqual(media.texture, false, "both the skin's own")
  assertEqual(media.outline, "off", "every media half, the outline as it is")
  assertNil((Skin:GetOverride(OWNER)), "and the Skin major keeps them cleared after the close")
end)

test("skin picker: with no overrides a pick and Apply write no media half", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f.apply:__fire("OnClick")
  assertEqual(#store.calls, 1, "the skin write alone")
  assertNil(store.calls[1][4])
end)

test("skin picker: a close keeps overrides something else set while a clearing preview was up", function()
  -- red under: restoreMedia putting back the overrides the window opened with over a Skin-tab write.
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", nil)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  Skin:SetOverride(OWNER, nil, "Ka0s Flat")   -- the Skin tab sets a texture meanwhile
  f.close:__fire("OnClick")
  local font, texture = Skin:GetOverride(OWNER)
  assertNil(font, "the opened font is not put back over the tab's write")
  assertEqual(texture, "Ka0s Flat", "the tab's texture stays")
  O.SkinPicker(specFor(store))
  Skin:SetOverride(OWNER, "Ka0s Expressway", nil)
  pickRow(f, "ember")
  store.skin = "glass"                         -- the Skin tab picks glass, resetting the overrides
  Skin:SetChoice(OWNER, "ka0s", "glass")
  Skin:SetOverride(OWNER, false, false)
  f.close:__fire("OnClick")
  assertEqual(applied(Skin, OWNER), "glass", "the tab's stored skin stays")
  assertNil((Skin:GetOverride(OWNER)), "and so does its reset")
  assertNil(store.calls, "no write")
end)

test("skin picker: a fallback preview under a painting EllesmereUI keeps the overrides", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin.DrawsKey = function() return "eui" end
  Skin:SetOverride(OWNER, "Ka0s Expressway", "Ka0s Flat")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  assertEqual((Skin:GetOverride(OWNER)), "Ka0s Expressway", "the look drawn did not change")
  f.apply:__fire("OnClick")
  assertEqual(#store.calls, 1, "the skin write alone")
  assertNil(store.calls[1][4])
end)

test("skin picker: the gear after a clearing preview writes the skin, then every media half", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", nil)
  Skin:SetOutline(OWNER, "off")
  local O = instance(lib, OWNER)
  O.OpenOptionsPanel = function() end
  O.SelectTab = function() end
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  f.settings:__fire("OnClick")
  assertEqual(#store.calls, 2, "the skin write, then the media write")
  local media = store.calls[2][4]
  assertEqual(media.font, false); assertEqual(media.texture, false)
  assertEqual(media.outline, "off")
end)

test("skin picker: two clearing previews, then Apply, write the media once", function()
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  Skin:SetOverride(OWNER, "Ka0s Expressway", "Ka0s Flat")
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  pickRow(f, "ember")
  pickRow(f, "glass")
  assertNil((Skin:GetOverride(OWNER)), "still cleared on the second look")
  f.apply:__fire("OnClick")
  assertEqual(#store.calls, 2, "one skin write, one media write")
  assertEqual(store.calls[1][2], "glass")
  assertEqual(store.calls[2][4].font, false)
end)

-- ── the tooltips (OptionsSkinPicker minor 6, cause L2) ───────────────────────────────────────

--- Hover `btn`: what SetText received, its text and color (the color "nil" when it named none).
local function tipOf(m, btn)
  local tip, text, color = m.GameTooltip, nil, nil
  local saved = { SetOwner = rawget(tip, "SetOwner"), SetText = rawget(tip, "SetText"), Show = rawget(tip, "Show") }
  rawset(tip, "SetOwner", function() end)
  rawset(tip, "Show", function() end)
  rawset(tip, "SetText", function(_, t, r, g, b)
    text, color = t, r == nil and "nil" or F.rgba({ r, g, b })
  end)
  local ok, err = pcall(btn.__fire, btn, "OnEnter")
  for k, v in pairs(saved) do rawset(tip, k, v) end
  assertTrue(ok, tostring(err))
  return text, color
end

local function rgb3(c) return F.rgba({ c[1], c[2], c[3] }) end

test("skin picker: a tooltip title takes gtip.title, read at hover, Ignore settings panel or not", function()
  -- red under: SetText with no color, a color captured at build, or a window that stands down.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER, "azeroth")
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { page = "general" }))
  local text, color = tipOf(m, f.settings)
  assertEqual(text, "Keep these choices and open the Skin settings")
  assertEqual(color, rgb3(Skin:ResolveSkin("azeroth")["gtip.title"]))
  assertEqual(select(2, tipOf(m, f.apply)), color, "a text button")
  assertEqual(select(2, tipOf(m, f.dd)), color, "the dropdown")
  Skin:SetIgnore(OWNER, true, nil)
  assertEqual(select(2, tipOf(m, f.settings)), color, "a window keeps its skin")
  Skin:SetIgnore(OWNER, false, nil)
  pickRow(f, "ember")
  assertEqual(select(2, tipOf(m, f.settings)), rgb3(Skin:ResolveSkin("ember")["gtip.title"]), "a preview reaches the next hover")
end)

test("skin picker: a long tooltip wraps", function()
  -- SF-L1. red under: SetText with no wrap argument, so the Apply to all sentence draws as one
  -- line as wide as the screen.
  local m, Skin, lib = env()
  local store = register(Skin, OWNER, "azeroth")
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { page = "general" }))
  local tip, wrap = m.GameTooltip, nil
  local saved = { SetOwner = rawget(tip, "SetOwner"), SetText = rawget(tip, "SetText"), Show = rawget(tip, "Show") }
  rawset(tip, "SetOwner", function() end)
  rawset(tip, "Show", function() end)
  rawset(tip, "SetText", function(_, _, _, _, _, _, w) wrap = w end)
  local ok, err = pcall(f.applyAll.__fire, f.applyAll, "OnEnter")
  for k, v in pairs(saved) do rawset(tip, k, v) end
  assertTrue(ok, tostring(err))
  assertEqual(wrap, true, "SetText's wrap argument")
end)

test("skin picker: under Ka0s Default a tooltip title is the client's gold, written out", function()
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { page = "general" }))
  assertEqual(select(2, tipOf(m, f.settings)), "1,0.820,0,1")
end)

-- ── the header marks (OptionsSkinPicker minor 12, LibKa0s#86) ──────────────────────────────

test("skin picker: the header reads settings, close, the gear moved into it from the dropdown row", function()
  -- red under: minor 12's first cut, the gear on the dropdown row (tests/test_header_buttons.lua has the strip)
  local _, Skin, lib = env()
  local store = register(Skin, OWNER)
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { page = "general" }))
  local hb = f.headerButtons
  assertTrue(type(hb) == "table", "the picker records its header marks")
  assertEqual(table.concat(hb.order, ","), "settings,close")
  assertTrue(f.settings == hb.settings and f.close == hb.close, "the gear and the close are the header's")
end)

test("skin picker: every header control shows a tooltip on enter and hides it on leave", function()
  -- red under: the picker's close with no tooltip (smoke round 1, ruling 3; SR-L2)
  local m, Skin, lib = env()
  local store = register(Skin, OWNER)
  local f = instance(lib, OWNER).SkinPicker(specFor(store, { page = "general" }))
  dofile("tests/fixture_title_tips.lua").check({ { "settings", f.settings }, { "close", f.close } }, "skin picker",
    m.GameTooltip)
end)
