-- tests/test_options_skin_picker_warm.lua -- the skin picker's first open (OptionsSkinPicker.lua minor 15,
-- PL-LK-X8 of Ka0sAddonsCommonTasks docs/2026-12-19-PERF_LOADS_WINDOWS, the audit's X-8: estimated near or
-- over the 50 ms first-open budget in the client).
--
-- What it pins:
--   * the skin list's rows are made on the list's first open, not in the window's first show, and kept
--     for every later open; a skin registered since gains its row at the next open;
--   * lib.__pickerFaces, every skin's body face in Skin:Skins() order, kept until a skin registers;
--   * the warm: a host's `skinPickerWarm = "idle"` queues it on LibKa0s-Stepper-1.0's idle queue once a
--     session; its step loads skin faces until its budget is spent, at least one a step;
--   * a show before the warm finished, a host opted in, starts it and loads no skin face in its own
--     frame; with no host opted in, or without a stepper, the show loads them itself and arms nothing,
--     as minor 14 did (tests/test_options_skin_picker_faces.lua).

local K = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse, assertNil =
  K.test, K.assertEqual, K.assertTrue, K.assertFalse, K.assertNil

local Bench = dofile("tests/fixture_skin_picker.lua")
local Loader = K.loader or dofile("tests/_kit/loader.lua")
local OWNER = Bench.OWNER
local IDLE_KEY = "LibKa0s-Options.skinPicker"

local function faceOf(key) return "Fonts\\" .. key .. ".ttf" end

--- A fresh client whose LSM answers every face; `stepper` loads LibKa0s-Stepper-1.0 too, and `extra`
--- is laid over the host's descriptor. Answers m, Skin, lib, O, store, Stepper.
local function bench(stepper, extra)
  local m, Skin, lib = Bench.env()
  m.LibStub("LibSharedMedia-3.0", true).Fetch = function(_, _, key) return faceOf(key) end
  local S
  if stepper then
    Loader.load("LibKa0s/Stepper.lua", nil, m)
    S = m.LibStub("LibKa0s-Stepper-1.0")
    S.__resetIdle()
  end
  lib.__pickerWarmState = nil
  local store = Bench.register(Skin, OWNER)
  local O = Bench.instance(lib, OWNER, extra)
  return m, Skin, lib, O, store, S
end

local function rowsOf(f)
  local rows = {}
  for _, row in ipairs({ f.list:GetChildren() }) do
    if row.key then rows[#rows + 1] = row end
  end
  return rows
end

--- Count the frames CreateFrame makes from here on.
--- Counts the frames made from now: `made()` those that are not Skin's show watchers (a hidden
--- painted frame's one child, made the first time a repaint passes it over), `made(true)` all.
local function frameCounter(m)
  local list, create = {}, m.CreateFrame
  m.CreateFrame = function(...) local f = create(...); list[#list + 1] = f; return f end
  return function(all)
    local n = 0
    for _, f in ipairs(list) do
      if all or rawget(f, "__lkSkinFrame") == nil then n = n + 1 end
    end
    return n
  end
end

local function loaded(lib, path) return lib.__fontPreload.paths[path] == true end

--- Every skin face that is not the owner's own (the show loads that one for the closed rows).
local function otherFaces(Skin)
  local own = Skin:ResolveSkin(Skin.DEFAULT)["font.body"]
  local out, seen = {}, {}
  for _, def in ipairs(Skin:Skins()) do
    local key = Skin:ResolveSkin(def.key)["font.body"]
    if key ~= own and not seen[key] then seen[key] = true; out[#out + 1] = faceOf(key) end
  end
  return out
end

-- ── the rows, made on the list's first open ──────────────────────────────────────────────────

test("skin picker warm: the skin list's rows are made on the list's first open, not in the show", function()
  local m, Skin, _, O, store = bench()
  local f = O.SkinPicker(Bench.specFor(store))
  assertEqual(#rowsOf(f), 0, "the window's first show makes no row of the list")
  local made = frameCounter(m)
  f.dd:__fire("OnClick")
  assertEqual(#rowsOf(f), #Skin:Skins(), "the first open makes one row a skin")
  assertEqual(made(), #Skin:Skins(), "one frame a row, and no other")
  assertTrue(f.list:IsShown())
  f.dd:__fire("OnClick")
  f.dd:__fire("OnClick")
  assertEqual(made(), #Skin:Skins(), "a later open makes none: the rows are kept")
end)

test("skin picker warm: a row made on the open wears the state the dropdown shows", function()
  local _, _, _, O, store = bench()
  local f = O.SkinPicker(Bench.specFor(store))
  f.dd:__fire("OnClick")
  for i, row in ipairs(rowsOf(f)) do
    local want = row.key == store.skin and "selected" or (i % 2 == 0 and "stripe" or "normal")
    assertEqual(row.state, want, row.key)
  end
end)

test("skin picker warm: a later show makes no row, and a pick from a kept row still previews", function()
  local m, Skin, lib, O, store = bench()
  local spec = Bench.specFor(store)
  local f = O.SkinPicker(spec)
  f.dd:__fire("OnClick")
  O.HideSkinPicker()
  local made = frameCounter(m)
  f = O.SkinPicker(spec)
  assertEqual(made(), 0, "a second show builds nothing")
  Bench.pickRow(f, "obsidian")
  assertEqual(Bench.applied(Skin, OWNER), "obsidian")
  assertEqual(made(), 0, "no row either")
  local watchers = made(true)
  Bench.pickRow(f, "slate")
  assertEqual(made(true), watchers, "a hidden frame's watcher is made once, never again")
  assertTrue(lib.__pickerFaces ~= nil)
end)

test("skin picker warm: a skin registered after the list was built gains its row at the next open", function()
  local _, Skin, _, O, store = bench()
  local f = O.SkinPicker(Bench.specFor(store))
  f.dd:__fire("OnClick")
  local n = #rowsOf(f)
  f.dd:__fire("OnClick")
  Skin:RegisterSkin({ key = "late", label = "Late", swatches = { "#112233" }, tokens = {} })
  assertEqual(#rowsOf(f), n, "nothing is made until the list opens")
  f.dd:__fire("OnClick")
  assertEqual(#rowsOf(f), n + 1)
  assertEqual(rowsOf(f)[n + 1].key, "late")
end)

-- ── the face cache ───────────────────────────────────────────────────────────────────────────

test("skin picker warm: lib.__pickerFaces lists every skin's body face, kept until a skin registers", function()
  local _, Skin, lib = bench()
  local faces = lib.__pickerFaces(Skin)
  assertEqual(#faces, #Skin:Skins())
  for i, def in ipairs(Skin:Skins()) do
    assertEqual(faces[i].key, def.key)
    assertEqual(faces[i].path, faceOf(Skin:ResolveSkin(def.key)["font.body"]))
    assertEqual(faces[i].size, Skin:ResolveSkin(def.key)["font.bodySize"] or 12)
    assertTrue(faces.byKey[def.key] == faces[i])
  end
  assertTrue(lib.__pickerFaces(Skin) == faces, "the same list while nothing registers")
  Skin:RegisterSkin({ key = "late", label = "Late", tokens = {} })
  local again = lib.__pickerFaces(Skin)
  assertFalse(again == faces, "a registration makes a new list")
  assertEqual(again[#again].key, "late")
end)

test("skin picker warm: a face LibSharedMedia cannot fetch yet is not kept", function()
  local m, Skin, lib = bench()
  local LSM = m.LibStub("LibSharedMedia-3.0", true)
  LSM.Fetch = function() return nil end
  local faces = lib.__pickerFaces(Skin)
  assertNil(faces[1].path)
  LSM.Fetch = function(_, _, key) return faceOf(key) end
  assertEqual(lib.__pickerFaces(Skin)[1].path, faceOf(Skin:ResolveSkin(faces[1].key)["font.body"]),
    "the next read fetches again")
end)

test("skin picker warm: with LSM's registrations watched, a list missing a face is kept until a font registers", function()
  local m, Skin, lib = bench()
  local LSM = m.LibStub("LibSharedMedia-3.0", true)
  local subs = {}
  LSM.RegisterCallback = function(target, event, fn) subs[#subs + 1] = { target = target, event = event, fn = fn } end
  LSM.Fetch = function() return nil end
  lib.__pickerFaceCache, lib.__pickerFontWatch = nil, nil
  local resolves, resolve = 0, Skin.ResolveSkin
  Skin.ResolveSkin = function(...) resolves = resolves + 1; return resolve(...) end
  local faces = lib.__pickerFaces(Skin)
  local n = resolves
  -- red under minor 4 as built: a list with a face LSM could not fetch was rebuilt on every read
  assertTrue(lib.__pickerFaces(Skin) == faces, "kept")
  assertEqual(resolves, n, "no skin resolved again")
  assertEqual(#subs, 1, "one watch on LSM's registrations")
  assertEqual(subs[1].event, "LibSharedMedia_Registered")
  lib.__pickerFaces(Skin)
  assertEqual(#subs, 1, "watched once")
  subs[1].fn("LibSharedMedia_Registered", "statusbar", "Bar")
  assertTrue(lib.__pickerFaces(Skin) == faces, "a texture registered keeps it")
  LSM.Fetch = function(_, _, key) return faceOf(key) end
  subs[1].fn("LibSharedMedia_Registered", "font", "Late Face")
  local again = lib.__pickerFaces(Skin)
  assertTrue(again ~= faces, "a font registered drops it")
  assertEqual(again[1].path, faceOf(Skin:ResolveSkin(again[1].key)["font.body"]), "and the next read fetches again")
  Skin.ResolveSkin = resolve
  lib.__pickerFaceCache, lib.__pickerFontWatch = nil, nil
end)

-- ── the warm ─────────────────────────────────────────────────────────────────────────────────

test("skin picker warm: skinPickerWarm = \"idle\" queues the warm once a session; a host without it queues none", function()
  local _, _, lib, _, _, S = bench(true)
  assertNil(S.IdleState(IDLE_KEY), "a host without the field queues nothing")
  lib:New({ parentTitle = "Warm", mainPanelName = "WarmMain", addonName = OWNER, print = function() end,
    get = function() end, set = function() end, applyDefault = function() end,
    rowsForPage = function() return {} end, allRows = function() return {} end, skinPickerWarm = "idle" })
  assertEqual(S.IdleState(IDLE_KEY), "queued")
end)

test("skin picker warm: the warm's step loads skin faces until its budget is spent, at least one a step", function()
  local m, Skin, lib = bench()
  local now = 0
  m.debugprofilestop = function() now = now + 3; return now end   -- every face costs 3 ms
  local want = {}
  for _, face in ipairs(lib.__pickerFaces(Skin)) do want[face.path] = true end
  local distinct = 0
  for _ in pairs(want) do distinct = distinct + 1 end
  local steps = 0
  repeat
    steps = steps + 1
    local before = 0
    for _ in pairs(lib.__fontPreload.paths) do before = before + 1 end
    local done = lib.__pickerWarmStep(5)
    local after = 0
    for _ in pairs(lib.__fontPreload.paths) do after = after + 1 end
    assertTrue(after - before <= 2, "a 5 ms step at 3 ms a face loads at most two")
    assertTrue(done or after > before, "a step that is not the last loads one at least")
  until done or steps > 50
  assertEqual(steps, math.ceil(distinct / 2), "two faces a step")
  for path in pairs(want) do assertTrue(loaded(lib, path), path) end
  assertTrue(lib.__pickerWarmStep(5), "a finished warm has nothing left")
end)

test("skin picker warm: a show before the warm ran starts it and loads no other skin's face in its frame", function()
  local m, Skin, lib, O, store, S = bench(true, { skinPickerWarm = "idle" })
  local others = otherFaces(Skin)
  assertTrue(#others > 0, "the bench has skins whose face is not the owner's")
  m.__timers = {}
  O.SkinPicker(Bench.specFor(store))
  for _, path in ipairs(others) do assertFalse(loaded(lib, path), path .. " loaded in the show's frame") end
  assertEqual(S.IdleState(IDLE_KEY), "done", "the show spent the queued job")
  local frames = 0
  while #m.__timers > 0 and frames < 50 do
    frames = frames + 1
    m.__fireTimers()
  end
  for _, path in ipairs(others) do assertTrue(loaded(lib, path), path .. " loaded by the warm") end
  assertTrue(lib.__pickerWarmState.ready, "the warm is done")
end)

test("skin picker warm: with no host opted in a show loads the faces itself, as minor 14 did, and arms nothing", function()
  -- red under a show that started the warm for every host: KickCD's and PrettyChat's suites count the
  -- timers a picker's show armed, and found the warm's.
  local m, Skin, lib, O, store, S = bench(true)
  m.__timers = {}
  O.SkinPicker(Bench.specFor(store))
  for _, path in ipairs(otherFaces(Skin)) do assertTrue(loaded(lib, path), path) end
  assertNil(S.IdleState(IDLE_KEY))
  assertNil(lib.__pickerWarmState and lib.__pickerWarmState.stepper, "no warm was made")
  assertEqual(m.__fireTimers(), 0, "no timer armed by the show")
end)

test("skin picker warm: a show after the warm finished loads nothing new and starts nothing", function()
  local m, _, lib, O, store = bench(true, { skinPickerWarm = "idle" })
  repeat until lib.__pickerWarmStep(5)
  lib.__pickerWarmState = { ready = true }
  local before = 0
  for _ in pairs(lib.__fontPreload.paths) do before = before + 1 end
  m.__timers = {}
  O.SkinPicker(Bench.specFor(store))
  local after = 0
  for _ in pairs(lib.__fontPreload.paths) do after = after + 1 end
  assertEqual(after, before, "every face was loaded already")
end)

test("skin picker warm: without a stepper the show loads every skin's face itself", function()
  local _, Skin, lib, O, store = bench()
  O.SkinPicker(Bench.specFor(store))
  for _, path in ipairs(otherFaces(Skin)) do assertTrue(loaded(lib, path), path) end
end)
