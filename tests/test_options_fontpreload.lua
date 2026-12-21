-- tests/test_options_fontpreload.lua — Options minor 17: every LibSharedMedia font is loaded before a
-- font dropdown can be opened. Since OptionsScroll minor 14 (PL-LK-X7 of Ka0sAddonsCommonTasks
-- docs/2026-12-19-PERF_LOADS_WINDOWS) that happens in idle time after login, a few faces a frame
-- through LibKa0s-Stepper-1.0, and a panel shown before then starts the stepped preload rather than
-- loading every face in its own frame.
--
-- THE BUG. A font picker builds its pull-out on open (it was found on AceGUI-3.0-SharedMediaWidgets'
-- `LSM30_Font`; `Ka0sMedia_Font` dresses its rows the same way): `SetFont(face); SetText(k)` for
-- every face. The client loads a font file on its first reference, and text set with a face that is
-- not loaded yet draws blank until something sets it again. So the first open of any font dropdown
-- in a session showed a blank row for every face nothing had used yet, and the second open was
-- fine. The fix is to have the files loaded before the list
-- can be opened: by the time a user can click a dropdown, a panel has been shown.
--
-- WHY A SUITE OF ITS OWN. `tests/test_options.lua` is in the 1000–1500 band CLAUDE.md keeps on
-- notice, and the preload's state is LIBRARY-level — shared by every host — which no other Options
-- suite has to reset between cases. Keeping the reset here keeps it out of every other case.
--
-- The kit's `CreateFontString` answers the frame itself (testkit/mock_base.lua's known divergence),
-- so a SetFont on it cannot be read back. Every case therefore spies `CreateFrame` and gives each
-- frame a font-string factory whose strings record what they were told, which is how the widget
-- suites spy on fonts too.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  T.test, T.assertEqual, T.assertTrue, T.assertFalse, T.assertNil
local mocks = T.mocks
local Fixture = dofile("tests/fixture_options.lua")

local lib = T.options
local S = T.stepper

--- A font string that records SetFont / SetText and no-ops every other capitalized method, the
--- way the kit's frames do. `log.raiseOn[path]` makes SetFont raise for that path, the way the
--- client can for a file it cannot open.
local function recordingFontString(owner, log)
  local fs = { __owner = owner }
  function fs:SetFont(path, size, flags)
    log.fonts[#log.fonts + 1] = { path = path, size = size, flags = flags, fs = self }
    if log.raiseOn[path] then error("cannot load " .. tostring(path)) end
    self.__font = path
    return true
  end
  function fs:SetText(text) self.__text = text end
  return setmetatable(fs, { __index = function(_, k)
    if type(k) == "string" and k:match("^%u") then return function(self) return self end end
  end })
end

--- Spy CreateFrame for one case. Returns the log and the restore; every case restores, pass or
--- fail, through `withSpy`.
local function spy()
  local log = { fonts = {}, frames = {}, raiseOn = {} }
  local saved = mocks.CreateFrame
  mocks.CreateFrame = function(...)
    local f = saved(...)
    log.frames[#log.frames + 1] = f
    rawset(f, "CreateFontString", function(self) return recordingFontString(self, log) end)
    -- Recorded rather than no-opped: an alpha-0 region is one the client may skip, so the preload
    -- has to SAY full alpha, and a test has to be able to see that it did.
    rawset(f, "SetAlpha", function(self, a) self.__alpha = a; return self end)
    return f
  end
  return log, function() mocks.CreateFrame = saved end
end

--- Run `body(log)` with a fresh library-level preload state and the spy installed, restoring both
--- whatever happens. The state is the LIBRARY's, which is the point of it, so every case starts by
--- forgetting what the case before it loaded.
local function forget()
  local st = lib.__fontPreload and lib.__fontPreload.stepper
  if st then st:Cancel() end
  S.__resetIdle()
end

local function withSpy(body)
  local savedState = lib.__fontPreload
  local saved = { now = mocks.__now, profile = mocks.__profileMs, combat = mocks.InCombatLockdown }
  mocks.__fireTimers()
  forget()
  lib.__fontPreload = nil
  local log, restore = spy()
  local ok, err = pcall(body, log)
  restore()
  forget()
  mocks.__fireTimers()
  mocks.__now, mocks.__profileMs, mocks.InCombatLockdown = saved.now, saved.profile, saved.combat
  lib.__fontPreload = savedState
  if not ok then error(err, 0) end
end

--- One frame: the clock moves on, then every handle armed before it runs.
local function frame()
  mocks.__now = mocks.__now + 0.016
  return mocks.__fireTimers()
end

--- Frames until the stepped preload is no longer under way. Answers how many it took.
local function settle()
  local n = 0
  while lib.__FontPreloadPending() do
    n = n + 1
    if n > 100 then error("the stepped font preload never finished") end
    frame()
  end
  return n
end

--- Fire `event` on the idle queue's event frame, as the client would.
local function fireIdle(event)
  local f = S.__idleFrame
  f:GetScript("OnEvent")(f, event)
end

--- A LibSharedMedia stand-in: HashTable, Register and CallbackHandler's dot-called
--- RegisterCallback(target, event, fn), firing `LibSharedMedia_Registered` as (event, type, key).
local function fakeLSM(fonts)
  local L = { media = { font = fonts or {}, statusbar = {} }, subscribers = {} }
  function L:HashTable(kind) return self.media[kind] or {} end
  L.RegisterCallback = function(target, event, fn)
    L.subscribers[event] = L.subscribers[event] or {}
    L.subscribers[event][target] = fn
  end
  function L:Register(kind, key, path)
    self.media[kind] = self.media[kind] or {}
    self.media[kind][key] = path
    for _, fn in pairs(self.subscribers.LibSharedMedia_Registered or {}) do
      fn("LibSharedMedia_Registered", kind, key)
    end
    return true
  end
  return L
end

local FONTS = {
  ["Friz Quadrata TT"] = "Fonts\\FRIZQT__.TTF",
  ["Expressway"]       = "Interface\\AddOns\\SharedMedia\\fonts\\Expressway.ttf",
  ["Roboto"]           = "Interface\\AddOns\\SharedMedia\\fonts\\Roboto.ttf",
  -- A second key on the same file: the preload is per PATH, so this must not load it twice.
  ["Roboto (alias)"]   = "Interface\\AddOns\\SharedMedia\\fonts\\Roboto.ttf",
}

local function distinctPaths(fonts)
  local seen, n = {}, 0
  for _, p in pairs(fonts) do
    if not seen[p] then seen[p] = true; n = n + 1 end
  end
  return n
end

--- How many times each path reached SetFont.
local function perPath(log)
  local out = {}
  for _, call in ipairs(log.fonts) do out[call.path] = (out[call.path] or 0) + 1 end
  return out
end

--- A host with a rendered page, not yet shown.
--- A host with a rendered page, not yet shown, opted into the idle slot (`fontPreload = "idle"`)
--- unless `plain`.
local function hostWithPage(lsm, name, plain)
  local O, rec = Fixture.new(not plain and { fontPreload = "idle" } or nil)
  rec.lsm = lsm
  local ctx = O.CreatePanel(name or "PreloadP", "Preload", { pageKey = "preload" })
  rec.drawn = 0
  O.SetRenderer(ctx, function() rec.drawn = rec.drawn + 1 end)
  return O, rec, ctx
end

local function show(ctx)
  ctx.panel:Show()
  ctx.panel:__fire("OnShow")
end

--- Every distinct path loaded exactly once, with a real size, no outline and text to lay out.
local function assertEachOnce(log, fonts)
  local n = 0
  for path, c in pairs(perPath(log)) do
    n = n + 1
    assertEqual(c, 1, path .. " was loaded once")
  end
  assertEqual(n, distinctPaths(fonts), "every distinct path, and an aliased path only once")
  for _, call in ipairs(log.fonts) do
    assertEqual(call.size, 12, "a real size")
    assertEqual(call.flags, "", "no outline")
    assertEqual(call.fs.__text, "Aa", "and the string is given text to lay out")
  end
end

--- `n` invented faces, one file each.
local function manyFaces(n)
  local out = {}
  for i = 1, n do out["Face " .. i] = "Interface\\AddOns\\Invented\\face" .. i .. ".ttf" end
  return out
end

-- ── the idle slot (PL-LK-X7) ──────────────────────────────────────────────────────────────

test("fontpreload: a host that does not opt in queues nothing; its first show starts the pass", function()
  -- Opt-in, because the library's idle timer and preload frame are visible to a host suite that
  -- fires PLAYER_ENTERING_WORLD and counts what is armed or shown (MultiMeters', OutfitterReborn's).
  withSpy(function(log)
    local _, _, ctx = hostWithPage(fakeLSM(FONTS), "Plain", true)
    assertNil(S.IdleState("LibKa0s-Options.fonts"), "nothing queued")
    assertNil(S.__idleFrame and S.__idle.frame and next(S.__idle.order), "an empty queue")
    show(ctx)
    assertEqual(#log.fonts, 0, "nothing in the show's frame")
    settle()
    assertEqual(#log.fonts, distinctPaths(FONTS))
  end)
end)

test("fontpreload: lib:New queues the preload on the idle queue and loads nothing", function()
  withSpy(function(log)
    local lsm = fakeLSM(FONTS)
    hostWithPage(lsm, "IdleA")
    assertEqual(S.IdleState("LibKa0s-Options.fonts"), "queued", "queued by the host's lib:New")
    hostWithPage(lsm, "IdleB")
    assertEqual(#S.__idle.order, 1, "a second host queues nothing more")
    frame(); frame()
    assertEqual(#log.fonts, 0, "nothing loads before the idle moment")
    assertNil(lsm.subscribers.LibSharedMedia_Registered, "and nothing subscribed")
  end)
end)

test("fontpreload: the idle moment loads every face, stepped, with no panel shown", function()
  withSpy(function(log)
    local _, rec = hostWithPage(fakeLSM(FONTS))
    fireIdle("PLAYER_ENTERING_WORLD")
    frame()   -- the idle timer: the job starts the stepper and loads nothing itself
    assertEqual(#log.fonts, 0, "the idle job's own frame only starts the stepper")
    assertTrue(lib.__FontPreloadPending())
    settle()
    assertEachOnce(log, FONTS)
    assertEqual(S.IdleState("LibKa0s-Options.fonts"), "done")
    assertEqual(rec.drawn, 0, "no page was drawn for it")
    assertTrue(lib.__fontPreload.ready, "the pass is done")
  end)
end)

test("fontpreload: a step spends about the stepper's budget, at least one face", function()
  -- Each SetFont moves the mock clock 2 ms: a 5 ms step loads three faces (it stops once 6 ms are
  -- spent), so twenty faces take seven steps and no frame loads more than three.
  withSpy(function(log)
    local fonts = manyFaces(20)
    hostWithPage(fakeLSM(fonts))
    local savedFont = mocks.CreateFrame
    mocks.CreateFrame = function(...)
      local f = savedFont(...)
      local make = f.CreateFontString
      rawset(f, "CreateFontString", function(self, ...)
        local fs = make(self, ...)
        local set = fs.SetFont
        fs.SetFont = function(...) mocks.__profileMs = mocks.__profileMs + 2; return set(...) end
        return fs
      end)
      return f
    end
    fireIdle("PLAYER_ENTERING_WORLD"); frame()
    local perFrame, last = {}, 0
    while lib.__FontPreloadPending() do
      frame()
      perFrame[#perFrame + 1] = #log.fonts - last
      last = #log.fonts
      assertTrue(#perFrame < 50, "the preload finishes")
    end
    mocks.CreateFrame = savedFont
    assertEqual(#log.fonts, 20)
    assertEqual(table.concat(perFrame, ","), "3,3,3,3,3,3,2", "three faces a 5 ms step")
  end)
end)

test("fontpreload: a step with no clock tries four faces", function()
  withSpy(function(log)
    local fonts = manyFaces(10)
    hostWithPage(fakeLSM(fonts))
    local savedClock = mocks.debugprofilestop
    mocks.debugprofilestop = nil
    lib.__KickFontPreload()
    local perFrame, last = {}, 0
    while lib.__FontPreloadPending() do
      frame()
      perFrame[#perFrame + 1] = #log.fonts - last
      last = #log.fonts
    end
    mocks.debugprofilestop = savedClock
    assertEqual(table.concat(perFrame, ","), "4,4,2")
  end)
end)

test("fontpreload: in combat the stepped preload waits for combat's end", function()
  withSpy(function(log)
    hostWithPage(fakeLSM(FONTS))
    fireIdle("PLAYER_ENTERING_WORLD"); frame()
    mocks.InCombatLockdown = function() return true end
    frame(); frame()
    assertEqual(#log.fonts, 0, "no face loads in combat")
    mocks.InCombatLockdown = function() return false end
    S.__resumeAll()
    settle()
    assertEqual(#log.fonts, distinctPaths(FONTS))
  end)
end)

-- ── the fallback: a show before the idle moment ───────────────────────────────────────────

test("fontpreload: a show before the idle moment loads nothing in its frame, then each path once", function()
  withSpy(function(log)
    local _, rec, ctx = hostWithPage(fakeLSM(FONTS))
    show(ctx)
    assertEqual(#log.fonts, 0, "the show's own frame loads no face")
    assertEqual(rec.drawn, 1, "and the page renders")
    assertTrue(lib.__FontPreloadPending(), "the stepped preload is under way")
    assertEqual(S.IdleState("LibKa0s-Options.fonts"), "done", "the idle job is spent: no second pass")
    settle()
    assertEachOnce(log, FONTS)
  end)
end)

test("fontpreload: a show while the idle pass runs starts nothing new and loads nothing", function()
  withSpy(function(log)
    local _, _, ctx = hostWithPage(fakeLSM(manyFaces(20)))
    lib.__KickFontPreload()
    frame()
    local before = #log.fonts
    show(ctx)
    assertEqual(#log.fonts, before, "nothing in the show's frame")
    settle()
    assertEqual(#log.fonts, 20, "and still each face once")
  end)
end)

test("fontpreload: once the pass is done a show walks in one go and loads only what is new", function()
  withSpy(function(log)
    local lsm = fakeLSM(FONTS)
    local _, _, ctx = hostWithPage(lsm)
    show(ctx); settle()
    local before = #log.fonts
    -- A face that arrived without LSM's callback (a table write), found by the next show at once.
    lsm.media.font["Quiet Face"] = "Interface\\AddOns\\Quiet\\quiet.ttf"
    ctx.panel:Hide(); show(ctx)
    assertFalse(lib.__FontPreloadPending(), "no stepper is started once the pass is done")
    assertEqual(#log.fonts, before + 1, "the new face, in the show's frame")
  end)
end)

-- ── what minor 17 pinned, through the stepped preload ──────────────────────────────────────

test("fontpreload: the strings live on one shown, full-alpha frame parented to UIParent", function()
  withSpy(function(log)
    local _, _, ctx = hostWithPage(fakeLSM(FONTS))
    show(ctx); settle()
    local f = lib.__fontPreload and lib.__fontPreload.frame
    assertTrue(f ~= nil, "the frame is kept on the library's state")
    assertTrue(#log.fonts > 0)
    for _, call in ipairs(log.fonts) do
      assertTrue(call.fs.__owner == f, "every string belongs to the preload frame")
    end
    assertTrue(f.__parent == mocks.UIParent, "parented to UIParent, so no page's hide can hide it")
    assertTrue(f:IsShown(), "shown: the client may skip work for a hidden region")
    assertEqual(f.__alpha, 1, "at full alpha, set rather than assumed")
  end)
end)

test("fontpreload: a second show, and a second host's panel, load nothing new", function()
  withSpy(function(log)
    local lsm = fakeLSM(FONTS)
    local _, _, ctxA = hostWithPage(lsm, "PreloadA")
    show(ctxA); settle()
    local after = #log.fonts
    local frame_ = lib.__fontPreload.frame

    ctxA.panel:Hide()
    show(ctxA)
    assertEqual(#log.fonts, after, "a second show of the same page loads nothing")

    -- Another Ka0s addon's instance: a different lib:New, the same library.
    local _, _, ctxB = hostWithPage(lsm, "PreloadB")
    show(ctxB); settle()
    assertEqual(#log.fonts, after, "nor does another host's first show")
    assertTrue(lib.__fontPreload.frame == frame_, "and there is still one preload frame")

    local subs = 0
    for _ in pairs(lsm.subscribers.LibSharedMedia_Registered or {}) do subs = subs + 1 end
    assertEqual(subs, 1, "one library-level subscription however many hosts showed a panel")
  end)
end)

test("fontpreload: a font registered after the preload is loaded when it registers", function()
  withSpy(function(log)
    local lsm = fakeLSM(FONTS)
    local _, _, ctx = hostWithPage(lsm)
    show(ctx); settle()
    local before = #log.fonts

    lsm:Register("font", "Late Face", "Interface\\AddOns\\Late\\late.ttf")
    assertEqual(#log.fonts, before + 1, "the late face is loaded on registration")
    assertEqual(log.fonts[#log.fonts].path, "Interface\\AddOns\\Late\\late.ttf")

    lsm:Register("statusbar", "Late Bar", "Interface\\AddOns\\Late\\bar.tga")
    assertEqual(#log.fonts, before + 1, "a statusbar registration loads no font")

    lsm:Register("font", "Late Alias", "Interface\\AddOns\\Late\\late.ttf")
    assertEqual(#log.fonts, before + 1, "a new key on a loaded path loads nothing")
  end)
end)

test("fontpreload: no LibSharedMedia is no error and creates nothing", function()
  withSpy(function(log)
    local _, rec, ctx = hostWithPage(nil)
    local framesBefore = #log.frames
    assertTrue(pcall(show, ctx), "the show survives")
    settle()
    assertEqual(#log.fonts, 0, "no face is loaded")
    assertEqual(#log.frames, framesBefore, "and no frame is created")
    assertEqual(rec.drawn, 1, "the page renders as it always did")

    -- The same for an LSM with no HashTable, and for a getLSM that raises.
    rec.lsm = {}
    ctx.panel:Hide(); assertTrue(pcall(show, ctx)); settle()
    rec.d.getLSM = function() error("no media library") end
    ctx.panel:Hide(); assertTrue(pcall(show, ctx)); settle()
    assertEqual(#log.fonts, 0)
    assertEqual(#log.frames, framesBefore)
    assertEqual(#rec.chat, 0, "and nothing is reported: an absent media library is not a fault")

    -- An LSM that turns up later is loaded by the next show: a pass with none was not the pass.
    rec.d.getLSM = function() return fakeLSM(FONTS) end
    ctx.panel:Hide(); show(ctx); settle()
    assertEqual(#log.fonts, distinctPaths(FONTS))
  end)
end)

test("fontpreload: no CreateFrame is no error, and the next show can still load", function()
  withSpy(function(log)
    local _, rec, ctx = hostWithPage(fakeLSM(FONTS))
    local spyFrame = mocks.CreateFrame
    mocks.CreateFrame = nil
    local ok = pcall(function() show(ctx); settle() end)
    mocks.CreateFrame = spyFrame
    assertTrue(ok, "the show survives")
    assertEqual(#log.fonts, 0)
    assertEqual(rec.drawn, 1)
    ctx.panel:Hide(); show(ctx); settle()
    assertEqual(#log.fonts, distinctPaths(FONTS), "nothing was marked loaded that was not")
  end)
end)

test("fontpreload: a SetFont that raises costs that face and nothing else", function()
  withSpy(function(log)
    local fonts = {}
    for k, v in pairs(FONTS) do fonts[k] = v end
    fonts["Broken"] = "Interface\\AddOns\\Nowhere\\broken.ttf"
    log.raiseOn["Interface\\AddOns\\Nowhere\\broken.ttf"] = true

    local _, rec, ctx = hostWithPage(fakeLSM(fonts))
    assertTrue(pcall(function() show(ctx); settle() end), "the show survives a raising SetFont")
    assertEqual(rec.drawn, 1, "and the page renders")
    assertEqual(#rec.chat, 0, "with nothing reported: a bad face is not the page's failure")
    assertEqual(#log.fonts, distinctPaths(fonts), "every other face was still loaded")

    ctx.panel:Hide(); show(ctx); settle()
    assertEqual(#log.fonts, distinctPaths(fonts), "and the bad one is not retried on every show")
  end)
end)

test("fontpreload: a show locked for combat starts nothing; the next show does", function()
  -- The page is covered (Options minor 22), so no dropdown can open on this show.
  withSpy(function(log)
    local _, rec, ctx = hostWithPage(fakeLSM(FONTS))
    mocks.InCombatLockdown = function() return true end
    local ok = pcall(show, ctx)
    mocks.InCombatLockdown = function() return false end
    assertTrue(ok)
    assertFalse(lib.__FontPreloadPending(), "no preload is started under lockdown")
    settle()
    assertEqual(#log.fonts, 0, "nothing loads under lockdown")
    assertEqual(rec.drawn, 0, "and nothing renders, as before")

    ctx.panel:Hide(); show(ctx); settle()
    assertEqual(#log.fonts, distinctPaths(FONTS), "the first show outside combat starts them")
  end)
end)

test("fontpreload: a page with no renderer starts the preload on its show too", function()
  -- A ctx that never went through SetRenderer is still a supported shape — the refresh tiers
  -- keep a migration seam for it — and RenderRows is public, so such a page can hold a font row.
  withSpy(function(log)
    local O, rec = Fixture.new()
    rec.lsm = fakeLSM(FONTS)
    local ctx = O.CreatePanel("BareP", "Bare", { pageKey = "bare" })
    assertEqual(#log.fonts, 0)
    show(ctx)
    assertTrue(lib.__FontPreloadPending())
    settle()
    assertEqual(#log.fonts, distinctPaths(FONTS))
  end)
end)

test("fontpreload: the main page starts it on its first show, with a buildMain and without", function()
  withSpy(function(log)
    local O, rec = Fixture.new{ buildMain = function() end }
    rec.lsm = fakeLSM(FONTS)
    O.CreateOptionsPanel()
    assertEqual(#log.fonts, 0, "nothing at registration")
    mocks.__mainPanel:Show(); mocks.__mainPanel:__fire("OnShow"); settle()
    assertEqual(#log.fonts, distinctPaths(FONTS), "a buildMain page loads through SetRenderer")
  end)
  withSpy(function(log)
    local O, rec = Fixture.new()
    rec.lsm = fakeLSM(FONTS)
    O.CreateOptionsPanel()
    mocks.__mainPanel:Show(); mocks.__mainPanel:__fire("OnShow"); settle()
    assertEqual(#log.fonts, distinctPaths(FONTS), "and a main page with no renderer loads too")
  end)
end)

test("fontpreload: with no stepper the show loads in one go, as minor 13 did", function()
  withSpy(function(log)
    local _, _, ctx = hostWithPage(fakeLSM(FONTS))
    local start = lib.__StartFontPreload
    lib.__StartFontPreload = function() return false end
    show(ctx)
    lib.__StartFontPreload = start
    assertEqual(#log.fonts, distinctPaths(FONTS), "every face in the show's frame")
  end)
end)

test("fontpreload: __LoadFace loads one face once, and the pass then skips it", function()
  withSpy(function(log)
    hostWithPage(fakeLSM(FONTS))
    assertTrue(lib.__LoadFace("Fonts\\FRIZQT__.TTF"))
    assertFalse(lib.__LoadFace("Fonts\\FRIZQT__.TTF"), "a face already tried")
    assertFalse(lib.__LoadFace(nil))
    assertEqual(#log.fonts, 1)
    lib.__KickFontPreload(); settle()
    assertEqual(perPath(log)["Fonts\\FRIZQT__.TTF"], 1, "the pass does not load it again")
    assertEqual(#log.fonts, distinctPaths(FONTS))
  end)
end)
