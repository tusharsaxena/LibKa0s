-- tests/test_export_window.lua -- LibKa0s-Export-1.0's export modal, ExportWindow.lua minor 1
-- (ISS-LK122, LibKa0s#122; design note Ka0sAddonsCommonTasks
-- docs/2026-12-08-COLLECTION_SWEEP/inputs/issue-LK-122.md, cases 25 to 38). On the kit's fixture
-- client: the shared environment for the behavior cases, a fresh one with the paint recorder for the
-- skin case (tests/fixture_skin_paint.lua). Case 39, the versioning row and the pairing assertion,
-- is tests/test_versioning.lua's, which iterates tests/majors.lua.

local T = _G.LK_TEST
local assertEqual, assertTrue, assertNil = T.assertEqual, T.assertTrue, T.assertNil
local E, W, mocks = T.export, T.widgets, T.mocks
local FX = dofile("tests/fixture_export.lua")
local SP = dofile("tests/fixture_skin_paint.lua")

--- The shared client answers a getter it does not model with the frame itself, so each frame the
--- modal builds is given the few readers these cases ask: its height, strata, points, text and name,
--- each recorded from the setter the library called.
local function decorate(f, name)
  local pts = {}
  rawset(f, "SetSize", function(self, _, h) rawset(self, "__xh", h) end)
  rawset(f, "SetHeight", function(self, h) rawset(self, "__xh", h) end)
  rawset(f, "GetHeight", function(self) return rawget(self, "__xh") or 0 end)
  rawset(f, "SetFrameStrata", function(self, v) rawset(self, "__xstrata", v) end)
  rawset(f, "GetFrameStrata", function(self) return rawget(self, "__xstrata") end)
  rawset(f, "SetPoint", function(_, ...) pts[#pts + 1] = { ... } end)
  rawset(f, "ClearAllPoints", function() for i = #pts, 1, -1 do pts[i] = nil end end)
  rawset(f, "GetPoint", function(_, i) return unpack(pts[i or 1] or {}) end)
  rawset(f, "SetText", function(self, v) rawset(self, "__xtext", v) end)
  rawset(f, "GetText", function(self) return rawget(self, "__xtext") end)
  rawset(f, "GetName", function() return name end)
  return f
end

--- Run `fn` with every frame the shared client builds decorated; CreateFrame is put back after.
local function recording(fn)
  local real = mocks.CreateFrame
  mocks.CreateFrame = function(kind, name, ...) return decorate(real(kind, name, ...), name) end
  local ok, err = pcall(fn)
  mocks.CreateFrame = real
  if not ok then error(err, 0) end
end

local function test(name, fn) T.test(name, function() recording(fn) end) end

local seq = 0
local function nextName()
  seq = seq + 1
  return "ExportHost" .. seq
end

local function twoSets()
  return {
    { key = "currentView", label = "Current View", get = function() return FX.moneyTable() end },
    { key = "allData", label = "All Data", get = function()
      local t = FX.moneyTable()
      t.rows[#t.rows + 1] = { name = "Silk", qty = 1, copper = 10000 }
      return t
    end },
  }
end

local function view(extra)
  local v = { title = "Export Items", datasets = twoSets(), default = "currentView" }
  for k, x in pairs(extra or {}) do v[k] = x end
  return v
end

--- A handle for a fresh addon name, with `extra` descriptor fields.
local function handle(extra)
  local d = { addonName = nextName() }
  for k, v in pairs(extra or {}) do d[k] = v end
  return E.Window(d), d
end

--- Run `fn(count)` with CreateFrame counted: count() answers how many frames were made, and `named`
--- collects each global name handed in.
local function counting(fn)
  local real, n, named = mocks.CreateFrame, 0, {}
  mocks.CreateFrame = function(kind, name, ...)
    n = n + 1
    if name then named[#named + 1] = name end
    return real(kind, name, ...)
  end
  local ok, err = pcall(fn, function() return n end, named)
  mocks.CreateFrame = real
  if not ok then error(err, 0) end
end

local function buttonLabel(btn)
  if btn.text and btn.text.GetText then return btn.text:GetText() end
  return btn:GetText()
end

local function values(dd)
  local out = {}
  for i, o in ipairs(dd._options or {}) do out[i] = tostring(o.value) end
  return table.concat(out, ",")
end

-- -- the handle ----------------------------------------------------------------------------------

test("exportwindow: Window answers nil without addonName or without CreateFrame", function()
  assertNil(E.Window(nil))
  assertNil(E.Window({}))
  assertNil(E.Window({ addonName = "" }))
  local real = rawget(mocks, "CreateFrame")
  rawset(mocks, "CreateFrame", nil)
  local ok, got = pcall(E.Window, { addonName = "NoClient" })
  rawset(mocks, "CreateFrame", real)
  assertTrue(ok)
  assertNil(got, "no client, no handle")
  local win = E.Window({ addonName = nextName() })
  assertTrue(type(win) == "table", "a handle")
  assertNil(win:GetFrame(), "and no frame before the first Open")
end)

test("exportwindow: Open builds nothing and answers false,\"widgets\" without Dropdown or CopyWindow", function()
  for _, member in ipairs({ "Dropdown", "CopyWindow" }) do
    local win = handle()
    local saved = W[member]
    W[member] = nil
    local ok, reason
    counting(function(count)
      ok, reason = win:Open(view())
      assertEqual(count(), 0, "no frame was created without " .. member)
    end)
    W[member] = saved
    assertEqual(ok, false)
    assertEqual(reason, "widgets")
    assertNil(win:GetFrame(), "a refused build leaves nothing behind")
  end
  local win = handle()
  local ok, reason = win:Open({ title = "x", datasets = {} })
  assertEqual(ok, false)
  assertEqual(reason, "view", "a view with no dataset is refused")
end)

test("exportwindow: the frame is built once under its global name and registered in UISpecialFrames", function()
  local win, d = handle()
  local name = d.addonName .. "ExportWindow"
  counting(function(_, named)
    assertTrue(win:Open(view()))
    local f = win:GetFrame()
    assertTrue(win:Open(view()))
    assertTrue(win:GetFrame() == f, "the same frame on the second Open")
    local made = 0
    for _, n in ipairs(named) do if n == name then made = made + 1 end end
    assertEqual(made, 1, "one frame carries the name")
  end)
  local hits = 0
  for _, n in ipairs(mocks.UISpecialFrames) do if n == name then hits = hits + 1 end end
  assertEqual(hits, 1, "registered once, by name")
  assertEqual(win:GetFrame():GetFrameStrata(), "DIALOG")
  local named = handle({ name = "MyExport", copyName = "MyExportCopy" })
  assertTrue(named:Open(view()))
  assertEqual(named:GetFrame():GetName(), "MyExport", "descriptor.name wins")
  win:Hide()
  named:Hide()
end)

test("exportwindow: one dataset hides the Data set row and shortens the frame", function()
  local win = handle()
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  assertTrue(f.dataset:IsShown(), "two datasets: the row shows")
  assertEqual(f:GetHeight(), E.WINDOW.HEIGHT)
  assertTrue(win:Open(view({ datasets = { twoSets()[1] } })))
  assertTrue(not f.dataset:IsShown(), "one dataset: the row is not drawn")
  assertEqual(f:GetHeight(), E.WINDOW.SHORT)
  assertEqual(E.WINDOW.HEIGHT, 182)
  assertEqual(E.WINDOW.SHORT, 150)
  win:Hide()
end)

test("exportwindow: the button label follows the chosen format", function()
  local win = handle()
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  assertEqual(buttonLabel(f.button), "Export to CSV")
  f.format.onSelect("tsv")
  assertEqual(buttonLabel(f.button), "Export to TSV")
  f.format.onSelect("markdown")
  assertEqual(buttonLabel(f.button), "Export to Markdown")
  f.format.onSelect("text")
  assertEqual(buttonLabel(f.button), "Export to Plain text")
  -- A host button: its `icon` mark shows for csv and tsv only.
  local icon
  local hosted = handle({ makeButton = function(parent, text, w, h, onClick, mark)
    local b = mocks.CreateFrame("Button", nil, parent)
    b:SetSize(w, h)
    b:SetScript("OnClick", onClick)
    b.text = mocks.CreateFrame("Frame", nil, b)   -- stands for the label FontString
    b.text:SetText(text)
    icon = mocks.CreateFrame("Frame", nil, b)     -- stands for the mark's Texture
    b.icon, b.mark = icon, mark
    return b
  end })
  assertTrue(hosted:Open(view()))
  local hb = hosted:GetFrame().button
  assertEqual(hb.mark, "spreadsheet", "the host is handed the spreadsheet mark")
  assertEqual(buttonLabel(hb), "Export to CSV")
  assertTrue(icon:IsShown())
  hosted:GetFrame().format.onSelect("markdown")
  assertTrue(not icon:IsShown(), "no mark for Markdown")
  assertEqual(buttonLabel(hb), "Export to Markdown")
  win:Hide()
  hosted:Hide()
end)

test("exportwindow: Export(key, format) serializes the dataset and shows it in the copy window", function()
  local win = handle()
  assertTrue(win:Open(view()))
  local text = win:Export("allData", "tsv")
  assertEqual(text, (E.Serialize(twoSets()[2].get(), "tsv")))
  local copy = win:GetCopyWindow()
  assertEqual(copy:GetText(), text, "the copy window holds the text")
  assertTrue(copy:GetFrame():IsShown())
  win:GetFrame().format.onSelect("csv")
  win:GetFrame().dataset.onSelect("currentView")
  win:GetFrame().button:__fire("OnClick")
  assertEqual(copy:GetText(), (E.Serialize(FX.moneyTable(), "csv")), "the button exports the current choice")
  assertNil(win:Export("nope", "csv"), "an unknown dataset exports nothing")
  copy:Hide()
  win:Hide()
end)

test("exportwindow: the last format is remembered across opens; a missing dataset key falls back to default", function()
  local win = handle()
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  f.format.onSelect("markdown")
  f.dataset.onSelect("allData")
  win:Hide()
  assertTrue(win:Open(view({ title = "Another view" })))
  local fmt, key = win:GetChoice()
  assertEqual(fmt, "markdown", "the format follows the handle")
  assertEqual(key, "currentView", "another title starts at its default")
  win:Hide()
  assertTrue(win:Open(view()))
  fmt, key = win:GetChoice()
  assertEqual(key, "allData", "the same title remembers its dataset")
  assertEqual(fmt, "markdown")
  win:Hide()
  local other = { { key = "byHolder", label = "Per character", get = function() return FX.moneyTable() end },
    { key = "currentView", label = "Current View", get = function() return FX.moneyTable() end } }
  assertTrue(win:Open(view({ datasets = other, default = "currentView" })))
  fmt, key = win:GetChoice()
  assertEqual(key, "currentView", "a remembered key the view lacks falls back to view.default")
  assertEqual(fmt, "markdown")
  assertTrue(win:Open(view({ datasets = other, default = "missing", title = "Third" })))
  fmt, key = win:GetChoice()
  assertEqual(key, "byHolder", "and with no usable default, to the first dataset")
  assertEqual(fmt, "markdown")
  assertTrue(win:Open(view({ formats = { "csv", "tsv" }, title = "Narrow" })))
  fmt = win:GetChoice()
  assertEqual(fmt, "csv", "a remembered format the view does not offer falls back to its first")
  win:Hide()
end)

test("exportwindow: view.formats restricts and orders the Format menu", function()
  local win = handle()
  assertTrue(win:Open(view({ formats = { "tsv", "csv", "xlsx" } })))
  local f = win:GetFrame()
  assertEqual(values(f.format), "tsv,csv", "unknown formats dropped, the view's order kept")
  assertEqual((win:GetChoice()), "tsv")
  assertTrue(win:Open(view({ title = "All" })))
  assertEqual(values(f.format), "csv,tsv,markdown,text", "no view.formats: the descriptor's set")
  local narrow = handle({ formats = { "text" } })
  assertTrue(narrow:Open(view()))
  assertEqual(values(narrow:GetFrame().format), "text", "descriptor.formats is the handle's default set")
  win:Hide()
  narrow:Hide()
end)

test("exportwindow: OnHide closes the shared menu, then calls descriptor.onHide", function()
  local order = {}
  local win = handle({ onHide = function(frame) order[#order + 1] = frame and "onHide" or "onHide:nil" end })
  assertTrue(win:Open(view()))
  local real = W.CloseMenu
  W.CloseMenu = function() order[#order + 1] = "CloseMenu" end
  -- Every close path (the close mark, Escape through UISpecialFrames, win:Hide()) is a Hide, and the
  -- client fires OnHide for each; the shared client's Hide fires nothing, so the script is fired.
  local ok, err = pcall(function() win:Hide(); win:GetFrame():__fire("OnHide") end)
  W.CloseMenu = real
  if not ok then error(err, 0) end
  assertEqual(table.concat(order, ","), "CloseMenu,onHide")
end)

test("exportwindow: onExport receives format, dataset, chars and counts but never the text", function()
  local got
  local win = handle({ onExport = function(info) got = info end })
  assertTrue(win:Open(view()))
  local text = win:Export("allData", "csv")
  assertEqual(got.format, "csv")
  assertEqual(got.dataset, "allData")
  assertEqual(got.chars, #text)
  assertEqual(got.tables, 1)
  assertEqual(got.rows, 3)
  assertEqual(got.cells, 12)
  assertEqual(got.secrets, 0)
  for k, v in pairs(got) do
    assertTrue(v ~= text, "no field carries the text: " .. tostring(k))
  end
  win:GetCopyWindow():Hide()
  win:Hide()
end)

test("exportwindow: isLocked() true blocks the title-bar drag", function()
  local locked = true
  local win = handle({ isLocked = function() return locked end })
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  local moved = 0
  rawset(f, "StartMoving", function() moved = moved + 1 end)
  f.titleBar:__fire("OnDragStart")
  assertEqual(moved, 0, "locked: no drag")
  locked = false
  f.titleBar:__fire("OnDragStart")
  assertEqual(moved, 1, "unlocked: the drag starts")
  win:Hide()
end)

test("exportwindow: view.anchorTo overrides descriptor.anchorTo for the copy window", function()
  local own = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  local per = mocks.CreateFrame("Frame", nil, mocks.UIParent)
  own:Show(); per:Show()
  local win = handle({ anchorTo = function() return own end })
  assertTrue(win:Open(view({ anchorTo = function() return per end })))
  win:Export("currentView", "csv")
  local _, rel = win:GetCopyWindow():GetFrame():GetPoint(1)
  assertTrue(rel == per, "the view's anchor")
  local _, mrel = win:GetFrame():GetPoint(1)
  assertTrue(mrel == per, "and the modal's")
  assertTrue(win:Open(view()))
  win:Export("currentView", "csv")
  _, rel = win:GetCopyWindow():GetFrame():GetPoint(1)
  assertTrue(rel == own, "no view anchor: the descriptor's")
  win:GetCopyWindow():Hide()
  win:Hide()
end)

test("exportwindow: the header is a companion (close alone)", function()
  local win = handle()
  assertTrue(win:Open(view()))
  local f = win:GetFrame()
  local hb = f.headerButtons
  assertTrue(type(hb) == "table", "the strip is recorded on the frame")
  assertEqual(hb.companion, true)
  assertNil(hb.settings, "no settings mark on a companion")
  assertTrue(hb.close ~= nil and hb.close == f.closeButton, "the close is the one mark")
  hb.close:__fire("OnClick")
  assertTrue(not f:IsShown(), "and it closes the modal")
end)

-- -- the skin ------------------------------------------------------------------------------------

local SKIN_FILES = { "Widgets", "WidgetsDropdown", "WidgetsCopyWindow", "WidgetsHeader", "Export", "ExportWindow" }

local function skinEnv(noSkin)
  local files = {}
  for _, f in ipairs(noSkin and { "Core", "CorePixel" } or SP.FILES) do files[#files + 1] = f end
  for _, f in ipairs(SKIN_FILES) do files[#files + 1] = f end
  return SP.env({ files = files })
end

local function openIn(m, owner)
  local win = m.LibStub("LibKa0s-Export-1.0").Window({ addonName = owner })
  assertTrue(win:Open(view()))
  return win:GetFrame()
end

test("exportwindow: a skinned owner paints the shell and the button; an unregistered owner uses Core's skin", function()
  local m, Skin = skinEnv()
  SP.owner(Skin, "LootHistory", "obsidian")
  local f = openIn(m, "LootHistory")
  local rec = Skin.painted[f]
  assertTrue(rec ~= nil and rec.calls.Shell ~= nil, "the window's Shell")
  assertTrue(rec.calls.Header ~= nil, "and its header band")
  local brec = Skin.painted[f.button]
  assertTrue(brec ~= nil and brec.calls.Button ~= nil, "the button")
  assertEqual(SP.rgba(m.__paint(f).backdropColor), SP.tok(Skin, "obsidian", "win.bg"))

  local m2, Skin2 = skinEnv()
  local g = openIn(m2, "Unregistered")
  assertNil(Skin2.painted[g], "an unregistered owner is not painted by the skin")
  assertNil(Skin2.painted[g.button])
  local m3 = skinEnv(true)
  local h = openIn(m3, "Unregistered")
  assertEqual(SP.rgba(m2.__paint(g).backdropColor), SP.rgba(m3.__paint(h).backdropColor),
    "Core's skin, as on a client with no Skin major")
end)
