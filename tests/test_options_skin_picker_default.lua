-- tests/test_options_skin_picker_default.lua -- a close with no choice leaves the client's default
-- skin applied and stored (OptionsSkinPicker.lua minor 13, OptionsSkinPickerQueue.lua minor 3;
-- PF-LK-04 of Ka0sAddonsCommonTasks docs/2026-12-10-PERF_FINDINGS_REMEDIATION, the owner's ruling
-- of 2026-12-10).
--
-- The ruling: on a new profile, a player who closes the skin picker without choosing still gets the
-- client's default skin applied, WoW Forever on the Forever client and Ka0s Default on Retail
-- (LibKa0s-Skin-1.0's DefaultSkin). What a close did before, read from the code: nothing was written,
-- and a pending preview was put back to the stored choice (spec.get), else the choice the window
-- opened with. Every Ka0s host's profile default reads DefaultSkin(), so its get answers it and the
-- close already wore it; a get that answers NO skin (nil, "") stored nothing, and a preview put back
-- to whatever the window opened with. Now every close the player makes (the close control, Escape,
-- Apply, the gear, Apply to all) and every queued picker Apply to all dismisses settles such a
-- profile on DefaultSkin(): the Skin major moves to it and the owner's write seam stores it. A
-- stored skin is never touched, nor is a key this copy does not know, nor a host's own close
-- (O.HideSkinPicker: a stand-down or a profile event).
--
-- Each client is faked as tests/test_skin.lua's per-client cases fake it: LibKa0s-Compat-1.0 loaded
-- beside the bench's Skin major, its project constants set to the client's.

local K = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil =
  K.test, K.assertEqual, K.assertTrue, K.assertNil
local Loader = K.loader or dofile("tests/_kit/loader.lua")

local Bench = dofile("tests/fixture_skin_picker.lua")
local OWNER, OTHER = Bench.OWNER, Bench.OTHER
local instance, specFor, pickRow, applied = Bench.instance, Bench.specFor, Bench.pickRow, Bench.applied

local RETAIL  = { WOW_PROJECT_ID = 1,  WOW_PROJECT_MAINLINE = 1, WOW_PROJECT_CAMELOT = nil }
local FOREVER = { WOW_PROJECT_ID = 18, WOW_PROJECT_MAINLINE = 1, WOW_PROJECT_CAMELOT = 18 }
local CLIENTS = { { "Retail", RETAIL, "ka0s" }, { "Forever", FOREVER, "forever" } }

--- The bench's fresh client, with Compat beside the Skin major and `consts` the client's.
local function clientEnv(consts)
  local m, Skin, lib = Bench.env()
  Loader.load("LibKa0s/Compat.lua", nil, m)
  for _, k in ipairs({ "WOW_PROJECT_ID", "WOW_PROJECT_MAINLINE", "WOW_PROJECT_CAMELOT" }) do m[k] = consts[k] end
  return m, Skin, lib
end

--- A new profile's store: a source and no skin, the way a host's get answers before anything is
--- stored. Registered as the bench registers, its setter recording `writes`.
local function newProfile(Skin, owner, skin)
  local store = { source = "ka0s", skin = skin }
  Skin:RegisterOwner(owner, {
    label = owner .. " Label",
    get = function() return { source = store.source, skin = store.skin } end,
    set = function(src, sk)
      store.writes = store.writes or {}
      store.writes[#store.writes + 1] = { src, sk }
      store.source, store.skin = src, sk
    end,
  })
  return store
end

for _, c in ipairs(CLIENTS) do
  local name, consts, default = c[1], c[2], c[3]

  test("skin picker default (" .. name .. "): the close control on a new profile stores " .. default,
  function()
    -- red under: OptionsSkinPicker minor 12, where a close wrote nothing and the store stayed empty.
    local _, Skin, lib = clientEnv(consts)
    assertEqual(Skin:DefaultSkin(), default, "the client's default")
    local store = newProfile(Skin, OWNER)
    local O = instance(lib, OWNER)
    local f = O.SkinPicker(specFor(store))
    f.close:__fire("OnClick")
    assertEqual(applied(Skin, OWNER), default, "the default is worn")
    assertEqual(store.skin, default, "and stored, through the owner's write seam")
    assertEqual(store.source, "ka0s", "the source kept")
    assertEqual(#store.calls, 1, "one write")
    assertEqual(store.closed, 1, "onClose ran, after the write")
  end)

  test("skin picker default (" .. name .. "): Escape after a preview undoes it and stores " .. default,
  function()
    -- red under: minor 12, where the put-back fell to the choice the window opened with and nothing
    -- was stored.
    local _, Skin, lib = clientEnv(consts)
    local store = newProfile(Skin, OWNER)
    local O = instance(lib, OWNER)
    Skin:SetChoice(OWNER, "ka0s", "glass")    -- worn when the window opens, never stored
    local f = O.SkinPicker(specFor(store))
    pickRow(f, "ember")
    assertEqual(applied(Skin, OWNER), "ember", "the preview is worn")
    f:Hide(); f:__fire("OnHide")              -- Escape: UISpecialFrames hides it
    assertEqual(applied(Skin, OWNER), default, "the default, not the preview or the opened skin")
    assertEqual(store.skin, default, "stored")
  end)

  test("skin picker default (" .. name .. "): Apply with no pick stores " .. default, function()
    -- red under: minor 12, where Apply with nothing pending wrote no skin.
    local _, Skin, lib = clientEnv(consts)
    local store = newProfile(Skin, OWNER)
    local O = instance(lib, OWNER)
    local f = O.SkinPicker(specFor(store))
    f.apply:__fire("OnClick")
    assertEqual(applied(Skin, OWNER), default)
    assertEqual(store.skin, default, "stored")
  end)

  test("skin picker default (" .. name .. "): a skin the player chose is never overridden", function()
    local _, Skin, lib = clientEnv(consts)
    local store = newProfile(Skin, OWNER, "obsidian")
    Skin:SetChoice(OWNER, "ka0s", "obsidian")
    local O = instance(lib, OWNER)
    local f = O.SkinPicker(specFor(store))   -- the `skin` verb on an older profile shows the same window
    f.close:__fire("OnClick")
    assertEqual(applied(Skin, OWNER), "obsidian", "the chosen skin stays worn")
    assertNil(store.calls, "nothing written")
    O.SkinPicker(specFor(store))
    pickRow(f, "ember")
    f.close:__fire("OnClick")
    assertEqual(applied(Skin, OWNER), "obsidian", "a preview goes back to it, as before")
    assertNil(store.calls)
    store.skin = "no-such-skin"               -- a key this copy does not know: a newer copy's skin
    O.SkinPicker(specFor(store))
    f.close:__fire("OnClick")
    assertEqual(store.skin, "no-such-skin", "left alone, never replaced by the default")
    assertNil(store.calls)
  end)

  test("skin picker default (" .. name .. "): the host's own close stores nothing, a later player's close does",
  function()
    local _, Skin, lib = clientEnv(consts)
    local store = newProfile(Skin, OWNER)
    local O = instance(lib, OWNER)
    local f = O.SkinPicker(specFor(store))
    O.HideSkinPicker()                        -- a stand-down or a profile event: not the player's
    assertNil(store.calls, "the host's close writes nothing")
    assertNil(store.skin, "the store left as it was")
    assertEqual(store.closed, 1, "onClose still runs, as for any close")
    O.SkinPicker(specFor(store))
    f:Hide(); f:__fire("OnHide")
    assertEqual(store.skin, default, "the host's close left no flag behind: Escape settles")
  end)

  test("skin picker default (" .. name .. "): Apply to all leaves every owner on " .. default, function()
    local _, Skin, lib = clientEnv(consts)
    local storeA = newProfile(Skin, OWNER)
    local storeB = newProfile(Skin, OTHER)
    local A, B = instance(lib, OWNER), instance(lib, OTHER)
    local a = A.SkinPicker(specFor(storeA))
    local _, why = B.SkinPicker(specFor(storeB))
    assertEqual(why, "queued", "the second owner waits")
    a.applyAll:__fire("OnClick")
    assertEqual(storeA.skin, default, "the owner shown")
    assertEqual(storeB.skin, default, "the owner dismissed unshown")
    assertEqual(applied(Skin, OTHER), default)
    assertEqual(storeB.closed, 1, "dismissed: onClose ran")
  end)
end

test("skin picker default: a queued picker dismissed with no copy seam still stores the default",
function()
  -- The dismissal settles each owner it dismisses itself, so it does not lean on Apply to all's copy
  -- (OptionsAppearance.lua's lib.__copySkinTo), which a copy without that file lacks.
  local _, Skin, lib = clientEnv(FOREVER)
  local storeA = newProfile(Skin, OWNER)
  local storeB = newProfile(Skin, OTHER)
  local A, B = instance(lib, OWNER), instance(lib, OTHER)
  A.SkinPicker(specFor(storeA))
  B.SkinPicker(specFor(storeB))
  lib.__pickerQueueKit.dismissWaiting()
  assertEqual(storeB.skin, "forever", "stored")
  assertEqual(applied(Skin, OTHER), "forever", "worn")
  assertEqual(storeB.closed, 1, "onClose ran after it")
  assertTrue(storeA.closed == nil, "the owner shown is untouched by the dismissal")
end)

test("skin picker default: a close in combat writes nothing until combat ends", function()
  -- The review of PF-LK-04: the close control and Escape are allowed in combat because their put-back
  -- is no write, so the settle waits on the end-of-combat park, re-reading the store when it runs.
  local m, Skin, lib = clientEnv(RETAIL)
  local store = newProfile(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  m.InCombatLockdown = function() return true end
  f.close:__fire("OnClick")
  assertNil(store.skin, "nothing stored in combat")
  assertNil(store.calls and store.calls[1], "the write seam not called in combat")
  assertEqual(store.closed, 1, "the window still closed")
  m.InCombatLockdown = function() return false end
  assertTrue(lib.__parkFrame ~= nil, "parked on the end-of-combat park")
  lib.__parkFrame:__fire("OnEvent", "PLAYER_REGEN_ENABLED")
  assertEqual(store.skin, "ka0s", "stored when combat ends")
  assertEqual(applied(Skin, OWNER), "ka0s", "and worn")
end)

test("skin picker default: a skin chosen during combat is kept when the parked settle runs", function()
  local m, Skin, lib = clientEnv(FOREVER)
  local store = newProfile(Skin, OWNER)
  local O = instance(lib, OWNER)
  local f = O.SkinPicker(specFor(store))
  m.InCombatLockdown = function() return true end
  f.close:__fire("OnClick")
  store.skin = "glass"                         -- the Skin tab, or a profile switch, stored one meanwhile
  m.InCombatLockdown = function() return false end
  lib.__parkFrame:__fire("OnEvent", "PLAYER_REGEN_ENABLED")
  assertEqual(store.skin, "glass", "the store re-read when the park runs: nothing overridden")
  assertNil(store.calls and store.calls[1], "no write")
end)
