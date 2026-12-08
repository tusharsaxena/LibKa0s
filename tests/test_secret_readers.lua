-- tests/test_secret_readers.lua -- the `positive` and `dhNumber` number readers ask `issecretvalue`
-- before they compare (LKA-25, F-011 of docs/reviews/2026-12-08/).
--
-- WHY. v1.124.1's sweep (tests/test_secret_first.lua) found the compare-first readers by their name,
-- `finite`, and left three that compare under other names: Toast.lua's `positive` (a builder's
-- returned width and height), Core.lua's `positive` (readSize, on a frame's GetWidth / GetHeight)
-- and WidgetsDragHandle.lua's `dhNumber` (a host without its own guard falls back to `tonumber`, and
-- the answer is compared `> 0`). In the client `type()` of a secret number answers "number" and
-- `tonumber` hands it back, and any comparison raises. The kit's simulator answers "table" for both
-- (testkit/secrets.lua), so each case puts the client's view of a secret on the environment the
-- file reads (`type`, `tonumber`, `issecretvalue`) and asserts no raise and the fallback.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local Kit = dofile("tests/_kit/framework.lua")
local Loader = dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")
local FT = dofile("tests/fixture_toast.lua")
local Bench = dofile("tests/fixture_draghandle.lua")

--- Put the client's view of a secret on `m`: `type` answers "number", `tonumber` hands it back,
--- `issecretvalue` knows it, and every `issecretvalue` call before a raise is logged. Answers the
--- log and a restore.
local function clientSecrets(m)
  local saved = { type = rawget(m, "type"), tonumber = rawget(m, "tonumber"),
                  issecretvalue = rawget(m, "issecretvalue") }
  local realType, realNumber = type, tonumber
  local log = {}
  m.type = function(v)
    if Kit.isSecret(v) then return "number" end
    return realType(v)
  end
  m.tonumber = function(v, ...)
    if Kit.isSecret(v) then return v end
    return realNumber(v, ...)
  end
  m.issecretvalue = function(v)
    local s = Kit.isSecret(v)
    if s then log[#log + 1] = "asked" end
    return s
  end
  return log, function()
    for _, k in ipairs({ "type", "tonumber", "issecretvalue" }) do rawset(m, k, saved[k]) end
  end
end

local function run(m, fn)
  local log, restore = clientSecrets(m)
  local ok, err = pcall(fn)
  restore()
  if not ok then error(err, 0) end
  return log
end

-- red under: Toast minor 4 ("attempt to compare table with number" in positive)
test("secret readers: Toast takes a builder's secret width and height as no size, with no raise", function()
  local frame
  local t, m = FT.newToast({ build = function(f) frame = f; return Kit.secret(300), Kit.secret(80) end })
  local Toast = m.LibStub(FT.MAJOR)
  local log = run(m, function() t:Show({ title = "x" }) end)
  assertTrue(#log >= 1, "the reader asked issecretvalue")
  local f = frame
  assertTrue(f ~= nil, "the builder ran")
  assertEqual(f.__w, Toast.WIDTH, "the frame keeps the default width")
  assertEqual(f.__h, Toast.HEIGHT, "and the default height")
end)

-- red under: Core minor 21 before LKA-25 (readSize compared the frame's secret width)
test("secret readers: Core's MakeResizable reads a frame's secret size as none, with no raise", function()
  local m = buildMocks()
  Loader.load("LibKa0s/Core.lua", nil, m)
  local core = m.LibStub("LibKa0s-Core-1.0")
  local f = m.CreateFrame("Frame")
  local bounds
  f.SetResizable = function() end
  f.StartSizing = function() end
  f.GetWidth = function() return Kit.secret(500) end
  f.GetHeight = function() return Kit.secret(300) end
  f.SetResizeBounds = function(_, a, b, c, d) bounds = { a, b, c, d } end
  local log = run(m, function() core.MakeResizable(f, {}) end)
  assertTrue(#log >= 1, "the reader asked issecretvalue")
  assertEqual(bounds[1], 0, "no plain width: the minimum width falls back to 0")
  assertEqual(bounds[2], 0, "and the minimum height")
end)

-- red under: WidgetsDragHandle minor 19 before LKA-25 (dhNumber handed the secret scale to `> 0`)
Bench.test("secret readers: a drag handle with no host guard reads a secret scale as the fallback", function()
  local W, mocks = T.widgets, T.mocks
  local fs, host = Bench.geomFrame(), Bench.geomFrame()
  local scale
  host.SetScale = function(_, s) scale = s end
  W.__DragHandleMeasurer = function() return fs, host end
  local h = W.DragHandle(mocks.UIParent, Bench.baseSpec())
  h.GetEffectiveScale = function() return Kit.secret(0.9) end
  local log = run(mocks, function() h:Measure() end)
  assertTrue(#log >= 1, "the reader asked issecretvalue")
  assertEqual(scale, 1, "a secret scale is no scale: the measurer is left at 1")
end)

--- The body of `local function <name>(...)` in `src`, up to its closing `end`, or nil.
local function body(src, name)
  local a = src:find("local function " .. name .. "%(")
  if not a then return nil end
  local b = src:find("\nend", a, true)
  return b and src:sub(a, b + 3) or nil
end

test("secret readers: each of the three asks issecretvalue before any comparison", function()
  for _, it in ipairs({ { "LibKa0s/Toast.lua", "positive" }, { "LibKa0s/Core.lua", "positive" },
                        { "LibKa0s/WidgetsDragHandle.lua", "dhNumber" } }) do
    local fh = assert(io.open(it[1], "rb")); local src = fh:read("*a"); fh:close()
    local b = body(src, it[2])
    assertTrue(b ~= nil, it[1] .. ": " .. it[2] .. " is where it was")
    local ask = b:find("issecretvalue", 1, true)
    local cmp = b:find("[=~<>]=") or b:find("[<>]") or b:find("tonumber", 1, true)
    assertTrue(ask ~= nil, it[1] .. ": " .. it[2] .. " never asks issecretvalue")
    assertTrue(cmp == nil or ask < cmp, it[1] .. ": " .. it[2] .. " compares before it asks")
  end
end)
