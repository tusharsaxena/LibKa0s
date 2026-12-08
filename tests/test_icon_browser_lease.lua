-- tests/test_icon_browser_lease.lua -- LibKa0s-IconBrowser-1.0's IconBrowser.lua minor 3 (LK-123,
-- LibKa0s#123): IB.ValidFileId, IB.Resolve (a stored pick to its texture, tint and whether it fell
-- back), a FileDataID-only browser (`spec.fileIdOnly`) and IB.Lease (built on the first ask, closed on
-- a stand-down, a profile change and the settings window hiding). Every case is red under
-- IconBrowser minor 2, which had none of the four. Since LK-128 (LibKa0s#128) the stored pick and the
-- lease live in IconBrowserLease.lua (minor 1), ValidFileId and fileIdOnly stay in IconBrowser.lua
-- (minor 4). The bench is tests/fixture_icon_browser.lua.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local F = dofile("tests/fixture_icon_browser.lua")
local OWNER, SKULL = F.OWNER, F.SKULL
local env, browserOf, glyph, spells = F.env, F.browserOf, F.glyph, F.spells

-- Count every call of the client's four macro icon readers: the game list loading.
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

local function keys(tabs)
  local out = {}
  for _, t in ipairs(tabs) do out[#out + 1] = t.key end
  return table.concat(out, ",")
end

-- ── the minor ───────────────────────────────────────────────────────────────────────────────

test("icon browser lease: IconBrowser.lua is at minor 4 and IconBrowserLease.lua at minor 1, with ValidFileId, Resolve and Lease", function()
  local _, IB = env()
  -- red under: the v1.128.0 tree (IconBrowser minor 3, the lease inside it, no IconBrowserLease)
  assertEqual(IB.MODULES.IconBrowser, 4)
  assertEqual(IB.MODULES.IconBrowserLease, 1)
  assertEqual(IB.__leaseMinor, 1)
  assertEqual(IB.__leaseShellMinor, IB.MINOR, "paired on the shell's minor")
  assertEqual(type(IB.ValidFileId), "function")
  assertEqual(type(IB.Resolve), "function")
  assertEqual(type(IB.Lease), "function")
  assertEqual(IB.FALLBACK_ICON, 134400)
end)

test("icon browser lease: the stored pick and the lease live in IconBrowserLease.lua, read at call time", function()
  local _, IB = env({ files = { "IconBrowserSources", "IconBrowserWindow", "IconBrowser", "IconBrowserLease" } })
  -- red under: IconBrowser minor 3, where both were defined in IconBrowser.lua (LK-128, LibKa0s#128)
  local function file(fn) return (debug.getinfo(fn, "S").source:match("([%w_]+%.lua)$")) end
  assertEqual(file(IB.Resolve), "IconBrowserLease.lua")
  assertEqual(file(IB.Lease), "IconBrowserLease.lua")
  assertEqual(file(IB.ValidFileId), "IconBrowser.lua", "the browser keeps what Choose calls")
  assertEqual(file(IB.New), "IconBrowser.lua")
  -- The lease builds through the browser's New at call time.
  local helpers = function() return nil end
  local l = IB.Lease({ owner = OWNER, helpers = helpers })
  assertNil(l:Browser(), "no helpers yet: nothing to build, and no raise")
end)

-- ── ValidFileId ─────────────────────────────────────────────────────────────────────────────

test("icon browser lease: ValidFileId takes a positive whole number and nothing else", function()
  local _, IB = env()
  assertTrue(IB.ValidFileId(134400))
  assertTrue(IB.ValidFileId(1))
  for _, v in ipairs({ 0, -5, 1.5, math.huge, "134400", SKULL, true, {} }) do
    assertFalse(IB.ValidFileId(v), "refused: " .. tostring(v))
  end
  assertFalse(IB.ValidFileId(0 / 0), "NaN")
  assertFalse(IB.ValidFileId(nil))
end)

-- ── Resolve ─────────────────────────────────────────────────────────────────────────────────

test("icon browser lease: Resolve answers a usable pick as it is, untinted", function()
  local _, IB = env()
  local tex, tint, fell = IB.Resolve(136243, 134400)
  assertEqual(tex, 136243)
  assertNil(tint)
  assertFalse(fell)
  tex, tint, fell = IB.Resolve(SKULL, 134400, "ff0000")
  assertEqual(tex, SKULL, "a path is drawn as stored")
  assertNil(tint, "a marker takes no color, whatever is stored")
  assertFalse(fell)
end)

test("icon browser lease: Resolve falls back to the default on every unusable pick", function()
  local _, IB = env()
  for _, v in ipairs({ "", "   ", 0, -1, 2.5, true, {} }) do
    local tex, tint, fell = IB.Resolve(v, 132724)
    assertEqual(tex, 132724, "fell back from " .. tostring(v))
    assertNil(tint)
    assertTrue(fell)
  end
  local tex, _, fell = IB.Resolve(nil, "Interface\\Icons\\INV_Misc_Bag_08")
  assertEqual(tex, "Interface\\Icons\\INV_Misc_Bag_08")
  assertTrue(fell)
end)

test("icon browser lease: an unusable default falls back to the question mark", function()
  local _, IB = env()
  local tex, tint, fell = IB.Resolve(nil, nil)
  assertEqual(tex, 134400)
  assertNil(tint)
  assertTrue(fell)
  assertEqual((IB.Resolve("", 0)), 134400)
end)

test("icon browser lease: Resolve tints a glyph by its color, white for none, one table per color", function()
  local m, IB = env({ catalog = true })
  local g = glyph(m, "star")
  local tex, tint, fell = IB.Resolve(g, 134400, "ff8000")
  assertEqual(tex, g)
  assertFalse(fell)
  assertEqual(("%.3f,%.3f,%.3f"):format(tint[1], tint[2], tint[3]), "1.000,0.502,0.000")
  local _, again = IB.Resolve(g, 134400, "ff8000")
  assertTrue(rawequal(tint, again), "the same table for the same color")
  local _, white = IB.Resolve(g, 134400, nil)
  assertEqual(table.concat(white, ","), "1,1,1", "no color is white")
  local _, bad = IB.Resolve(g, 134400, "FF8000")
  assertEqual(table.concat(bad, ","), "1,1,1", "a malformed color is white")
  local _, fellTint, fellBack = IB.Resolve(nil, g, "ff8000")
  assertTrue(fellBack)
  assertEqual(table.concat(fellTint, ","), "1,1,1", "a default glyph is drawn white, never in the stored color")
end)

test("icon browser lease: Resolve never asks the client for its icon lists", function()
  local m, IB = env({ catalog = true })
  local calls = spyReaders(m)
  IB.Resolve(136243, 134400)
  IB.Resolve(nil, 134400)
  IB.Resolve(glyph(m, "star"), 134400, "ff0000")
  assertEqual(calls.n, 0)
end)

-- ── fileIdOnly ──────────────────────────────────────────────────────────────────────────────

test("icon browser lease: a FileDataID-only browser offers no Markers and no Glyphs", function()
  local m, IB, helpers = env()
  local B = browserOf(m, IB, helpers, { fileIdOnly = true })
  assertEqual(keys(B.tabs), "game")
  local hidden = browserOf(m, IB, helpers, { fileIdOnly = true, hide = { game = true },
    tabs = { { key = "mine", label = "Mine", list = function() return { 136243 } end } } })
  assertEqual(keys(hidden.tabs), "mine", "the host's own hide still holds")
  local plain = browserOf(m, IB, helpers)
  assertEqual(keys(plain.tabs), "markers,game,glyphs", "without it nothing changes")
end)

test("icon browser lease: a FileDataID-only browser hands out a FileDataID and refuses anything else", function()
  local m, IB, helpers = env()
  spells(m, { 136243 })
  local B = browserOf(m, IB, helpers, { fileIdOnly = true,
    tabs = { { key = "mine", label = "Mine", list = function() return { SKULL, 136243 } end,
      owns = function(v) return v == SKULL or v == 136243 end } } })
  local chosen = {}
  assertTrue(B:Open({ icon = SKULL, color = "ff0000", onChoose = function(i, c) chosen[#chosen + 1] = { i, c } end }))
  local ok, why = B:Choose()
  assertFalse(ok)
  assertEqual(why, "notFileId", "a path is refused")
  assertTrue(B:IsOpen(), "and the browser stays open")
  B:Select(136243)
  assertTrue((B:Choose()))
  assertEqual(chosen[1][1], 136243)
  assertNil(chosen[1][2], "no color")
end)

-- ── a FileDataID-only request (req.fileIdOnly, IconBrowser minor 4, LIB-ORB-17) ─────────────

test("icon browser lease: one browser is full for one opener and FileDataID-only for the next", function()
  local m, IB, helpers = env()
  spells(m, { 136243 })
  -- red under: fileIdOnly read from the spec alone, at New (Outfitter Reborn's ORB-1, review U-002)
  local B = browserOf(m, IB, helpers, {
    tabs = { { key = "mine", label = "Mine", list = function() return { SKULL, 136243 } end,
      owns = function(v) return v == SKULL or v == 136243 end } } })
  assertTrue(B:Open({ onChoose = function() end }))
  assertEqual(keys(B.tabs), "mine,markers,game,glyphs", "a plain request offers every tab")
  B:Cancel()
  local chosen = {}
  assertTrue(B:Open({ icon = SKULL, color = "ff0000", fileIdOnly = true,
    onChoose = function(i, c) chosen[#chosen + 1] = { i, c } end }))
  assertEqual(keys(B.tabs), "mine,game", "this request hides Markers and Glyphs")
  B:SetTab("glyphs")
  assertEqual(B:State().tab, "mine", "a hidden tab is refused for the request")
  assertTrue(B:State().fileIdOnly, "State says so")
  local ok, why = B:Choose()
  assertFalse(ok)
  assertEqual(why, "notFileId", "a path is refused for this request")
  B:Select(136243)
  assertTrue((B:Choose()))
  assertEqual(chosen[1][1], 136243)
  assertNil(chosen[1][2], "and never a color")
  assertTrue(B:Open({ onChoose = function() end }))
  assertEqual(keys(B.tabs), "mine,markers,game,glyphs", "the next plain request has every tab back")
  assertFalse(B:State().fileIdOnly)
  B:Select(SKULL)
  assertTrue((B:Choose()), "and takes a path again")
end)

test("icon browser lease: a browser built FileDataID-only stays so whatever the request says", function()
  local m, IB, helpers = env()
  local B = browserOf(m, IB, helpers, { fileIdOnly = true })
  assertTrue(B:Open({ fileIdOnly = false, onChoose = function() end }))
  assertEqual(keys(B.tabs), "game")
end)

test("icon browser lease: a FileDataID-only request with no tab left to show is refused", function()
  local m, IB, helpers = env()
  local B = browserOf(m, IB, helpers, { hide = { game = true } })
  assertFalse(B:Open({ fileIdOnly = true, onChoose = function() end }))
  assertFalse(B:IsOpen())
  assertTrue(B:Open({ onChoose = function() end }), "a plain request still opens")
end)

test("icon browser lease: a lease hands the request's fileIdOnly to its browser", function()
  local m, IB, helpers = env()
  local l = IB.Lease({ owner = OWNER, title = "Ka0s Test Host", helpers = helpers,
    schedule = function(_, fn) m.timers[#m.timers + 1] = fn end })
  assertTrue(l:Open({ fileIdOnly = true, onChoose = function() end }))
  assertEqual(keys(l:Browser().tabs), "game")
end)

-- ── the lease ───────────────────────────────────────────────────────────────────────────────

local function leaseOf(m, IB, helpers, extra)
  local spec = { owner = OWNER, title = "Ka0s Test Host", helpers = helpers,
    schedule = function(_, fn) m.timers[#m.timers + 1] = fn end }
  for k, v in pairs(extra or {}) do spec[k] = v end
  return IB.Lease(spec)
end

test("icon browser lease: Lease needs the host's folder", function()
  local _, IB, helpers = env()
  assertFalse((pcall(IB.Lease, { helpers = helpers })))
  assertFalse((pcall(IB.Lease, "TestHost")))
  assertTrue(IB.Lease({ owner = OWNER }) ~= nil, "helpers may come later")
end)

test("icon browser lease: nothing is built until the first ask, and only once", function()
  local m, IB, helpers = env()
  local calls = spyReaders(m)
  local l = leaseOf(m, IB, helpers)
  assertFalse(l:Built())
  assertFalse(l:IsOpen())
  l:Cancel()
  l:Revalidate()
  assertFalse(l:Built(), "closing an unbuilt lease builds nothing")
  assertEqual(calls.n, 0)
  local b = l:Browser()
  assertTrue(l:Built())
  assertTrue(rawequal(l:Browser(), b), "one browser per lease")
  assertNil(b.ctx, "the window waits for the first Open")
end)

test("icon browser lease: a helpers function is read at the first build; nil asks again later", function()
  local m, IB, helpers = env()
  local ready
  local l = leaseOf(m, IB, nil, { helpers = function() return ready end })
  assertNil(l:Browser())
  assertFalse(l:Open({ icon = SKULL }))
  ready = helpers
  assertTrue(l:Open({ icon = SKULL }))
  assertTrue(l:IsOpen())
  assertTrue(rawequal(l:Browser().helpers, helpers))
end)

test("icon browser lease: a stand-down closes the browser and refuses an Open until the stand-up", function()
  local m, IB, helpers = env()
  local l = leaseOf(m, IB, helpers)
  l:StandDown()
  assertTrue(l:IsStoodDown())
  assertFalse(l:Open({ icon = SKULL }), "refused before the first build")
  assertFalse(l:Built())
  l:StandUp()
  assertTrue(l:Open({ icon = SKULL }))
  l:StandDown()
  assertFalse(l:IsOpen(), "closed by the stand-down")
  assertFalse(l:Open({ icon = SKULL }))
  assertFalse(l:Browser():Open({ icon = SKULL }), "the browser itself is down too")
  l:StandUp()
  assertTrue(l:Open({ icon = SKULL }))
end)

test("icon browser lease: a profile change, copy or reset on the db closes the browser", function()
  local m, IB, helpers = env()
  local handlers = {}
  local db = { RegisterCallback = function(target, event, fn) handlers[event] = { target, fn } end }
  local l = leaseOf(m, IB, helpers, { db = db })
  assertTrue(rawequal(handlers.OnProfileChanged[1], l), "registered on the lease")
  for _, event in ipairs({ "OnProfileChanged", "OnProfileCopied", "OnProfileReset" }) do
    assertTrue(l:Open({ icon = SKULL }))
    handlers[event][2](event, db)
    assertFalse(l:IsOpen(), event .. " closes it")
  end
  assertFalse(l:Browser().spec.db ~= nil, "the browser's own spec carries no db")
  l:Open({ icon = SKULL })
  l:ProfileChanged()
  assertFalse(l:IsOpen(), "ProfileChanged, for a host with its own bus")
end)

test("icon browser lease: a db without callbacks, or whose RegisterCallback raises, is skipped", function()
  local m, IB, helpers = env()
  assertTrue(leaseOf(m, IB, helpers, { db = {} }) ~= nil)
  local l = leaseOf(m, IB, helpers, { db = { RegisterCallback = function() error("no") end } })
  assertTrue(l:Open({ icon = SKULL }))
end)

test("icon browser lease: the settings window hiding closes it, hooked once on the first build", function()
  local m, IB, helpers = env()
  local l = leaseOf(m, IB, helpers)
  assertNil(m.SettingsPanel:GetScript("OnHide"), "nothing hooked before the build")
  assertTrue(l:Open({ icon = SKULL }))
  m.SettingsPanel:__fire("OnHide")
  assertFalse(l:IsOpen())
  local own = m.CreateFrame("Frame")
  local l2 = leaseOf(m, IB, helpers, { settingsFrame = own })
  assertTrue(l2:Open({ icon = SKULL }))
  own:__fire("OnHide")
  assertFalse(l2:IsOpen(), "a host's own frame")
  local l3 = leaseOf(m, IB, helpers, { settingsFrame = false })
  local before = m.SettingsPanel:GetScript("OnHide")
  assertTrue(l3:Open({ icon = SKULL }))
  assertTrue(rawequal(m.SettingsPanel:GetScript("OnHide"), before), "false hooks nothing")
end)

test("icon browser lease: Cancel with an owner closes only that opener's request", function()
  local m, IB, helpers = env()
  local l = leaseOf(m, IB, helpers)
  assertTrue(l:Open({ icon = SKULL, owner = "a" }))
  l:Cancel("b")
  assertTrue(l:IsOpen())
  l:Cancel("a")
  assertFalse(l:IsOpen())
end)

test("icon browser lease: building the lease's browser does not load the game icon list", function()
  local m, IB, helpers = env()
  local calls = spyReaders(m)
  local l = leaseOf(m, IB, helpers)
  l:Browser()
  assertEqual(calls.n, 0, "New reads no list")
  assertTrue(l:Open({ icon = SKULL }))
  assertEqual(calls.n, 0, "a marker opens on Markers: still no list")
end)
