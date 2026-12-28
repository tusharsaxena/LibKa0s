-- tests/test_widgets_tool_scale.lua — LibKa0s-Widgets-1.0's tool window scale (WidgetsToolScale.lua,
-- LibKa0s#167, LK-167 of Ka0sAddonsCommonTasks docs/2026-12-28-ISSUE_BATCH): one player setting for
-- the windows the library draws, read from the table the host already gives RegisterFade.
--
-- Two promises carry the rest: an addon that never opted in never sees a SetScale call, and a window
-- whose scale changes grows around its own center.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local W, mocks = T.widgets, T.mocks

local seq = 0
local function owner(source)
  seq = seq + 1
  local name = "ToolScaleHost" .. seq
  if source ~= nil then W.RegisterFade(name, source) end
  return name
end

--- Run `fn(scr)` on the kit's fake screen (1920 x 1080 at scale 1), restored after.
local function onScreen(fn, opts)
  local scr = dofile("tests/_kit/mock_screen.lua")(mocks, opts)
  local ok, err = pcall(fn, scr)
  scr.restore()
  if not ok then error(err, 0) end
end

--- `n` as the client answers a scale: a 32-bit float, so 1.2 reads back as 1.2000000477.
local function float32(n)
  local m, e = math.frexp(n)
  return math.ldexp(math.floor(m * 2 ^ 24 + 0.5) / 2 ^ 24, e)
end

--- A tracked frame whose scale moves its effective scale, as the client's does, and whose SetScale
--- calls and points are recorded. `scr.frame`'s own figures stay the frame's own units.
local function window(scr, spec)
  local f = scr.frame(spec)
  local parent = mocks.UIParent:GetEffectiveScale()
  f.scale, f.calls, f.pts = spec.scale or 1, 0, {}
  rawset(f, "GetScale", function(self) return float32(self.scale) end)
  rawset(f, "GetEffectiveScale", function(self) return self.scale * parent end)
  rawset(f, "SetScale", function(self, s) self.scale, self.calls = s, self.calls + 1 end)
  rawset(f, "ClearAllPoints", function(self) self.pts = {} end)
  rawset(f, "SetPoint", function(self, ...) self.pts[#self.pts + 1] = { ... } end)
  return f
end

local function near(got, want, msg)
  assertTrue(type(got) == "number" and math.abs(got - want) < 1e-6, (msg or "") .. ": " .. tostring(got))
end

test("tool scale: the published range, and the file's minor", function()
  assertEqual(W.TOOL_SCALE.MIN, 0.5)
  assertEqual(W.TOOL_SCALE.MAX, 2)
  assertEqual(W.TOOL_SCALE.STEP, 0.05)
  assertEqual(W.TOOL_SCALE.DEFAULT, 1)
  assertEqual(W.MODULES.WidgetsToolScale, 1)
end)

test("tool scale: no source, a nil key and an unusable value all read 1", function()
  assertEqual(W.ToolScale(owner()), 1, "no source")
  assertEqual(W.ToolScale(nil), 1, "no owner")
  assertEqual(W.ToolScale(owner({})), 1, "a nil key")
  assertEqual(W.ToolScale(owner({ toolScale = "2" })), 1, "a string")
  assertEqual(W.ToolScale(owner({ toolScale = 0 / 0 })), 1, "NaN")
  assertEqual(W.ToolScale(owner(function() return nil end)), 1, "a source with nothing to say")
  local value, kind = T.installSecretValue(mocks), T.installSecretType(mocks)
  local ok, got = pcall(W.ToolScale, owner({ toolScale = T.secret(2) }))
  kind(); value()
  assertTrue(ok, "a secret is never inspected")
  assertEqual(got, 1, "a secret")
end)

test("tool scale: the value is clamped to 0.5 and 2", function()
  assertEqual(W.ToolScale(owner({ toolScale = 0.1 })), 0.5)
  assertEqual(W.ToolScale(owner({ toolScale = 9 })), 2)
  assertEqual(W.ToolScale(owner({ toolScale = 1.35 })), 1.35)
end)

test("tool scale: a function source is read on every call", function()
  local store = { toolScale = 1.5 }
  local o = owner(function() return store end)
  assertEqual(W.ToolScale(o), 1.5)
  store = { toolScale = 0.75 }   -- a profile switch
  assertEqual(W.ToolScale(o), 0.75)
end)

test("tool scale: an addon that has not opted in never sees SetScale", function()
  -- red under: SetScale(1) on every apply
  onScreen(function(scr)
    for _, o in ipairs({ owner(), owner({ fade = true }) }) do
      local f = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
      f:SetPoint("CENTER", 5, 6)
      assertEqual(W.ApplyToolScale(f, o), 1)
      assertEqual(W.RefreshToolScale(o), 1, "the window is known")
      assertEqual(f.calls, 0, "no SetScale")
      assertEqual(#f.pts, 1, "and its point is its own")
    end
  end)
end)

test("tool scale: an addon that has not opted in keeps a scale it set itself", function()
  -- red under: 1 applied over the scale a host's onShow gave its window the time before
  onScreen(function(scr)
    local f = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
    f.scale = 1.2
    W.ApplyToolScale(f, owner())
    assertEqual(f.calls, 0)
    assertEqual(f.scale, 1.2)
  end)
end)

test("tool scale: a refreshed window keeps its center, anchored to UIParent's BOTTOMLEFT", function()
  -- red under: a bare SetScale, which moves a window anchored by an offset
  onScreen(function(scr)
    local store = { toolScale = 1 }
    local o = owner(store)
    local f = window(scr, { left = 860, bottom = 440, width = 200, height = 200 })
    W.ApplyToolScale(f, o)
    store.toolScale = 2
    assertEqual(W.RefreshToolScale(o), 1)
    assertEqual(f.scale, 2)
    assertEqual(#f.pts, 1)
    local p = f.pts[1]
    assertEqual(p[1], "CENTER")
    assertTrue(p[2] == mocks.UIParent)
    assertEqual(p[3], "BOTTOMLEFT")
    near(p[4], 480, "x")
    near(p[5], 270, "y")
    W.RefreshToolScale(o)
    assertEqual(f.calls, 1, "a scale that already matches is left alone")
  end)
end)

test("tool scale: the center holds under a UI scale that is not 1", function()
  onScreen(function(scr)
    local store = { toolScale = 2 }
    local o = owner(store)
    local f = window(scr, { left = 860, bottom = 440, width = 200, height = 200 })
    W.ApplyToolScale(f, o)
    near(f.pts[1][4], 480, "x")
    near(f.pts[1][5], 270, "y")
  end, { scale = 0.64 })
end)

test("tool scale: a window that cannot say where it is changes scale and keeps its points", function()
  onScreen(function(scr)
    local o = owner({ toolScale = 2 })
    local f = window(scr, {})
    f:SetPoint("CENTER", 5, 6)
    W.ApplyToolScale(f, o)
    assertEqual(f.scale, 2)
    assertEqual(f.pts[1][2], 5)
  end)
end)

test("tool scale: a second apply at the same scale moves nothing, at every step", function()
  -- red under: an exact compare with GetScale, which answers a 32-bit float
  onScreen(function(scr)
    for n = 10, 40 do
      local s = n / 20
      local store = { toolScale = s }
      local o = owner(store)
      local f = window(scr, { left = 100, bottom = 100, width = 400, height = 300 })
      W.ApplyToolScale(f, o)
      local calls = f.calls
      f:ClearAllPoints()
      f:SetPoint("TOPLEFT", mocks.UIParent, "TOPLEFT", 10, -10)
      W.ApplyToolScale(f, o)
      W.RefreshToolScale(o)
      assertEqual(f.calls, calls, "SetScale at " .. s)
      assertEqual(#f.pts, 1)
      assertEqual(f.pts[1][1], "TOPLEFT", "its point at " .. s)
      store.toolScale = s > 1 and s - 0.05 or s + 0.05
      W.RefreshToolScale(o)
      assertEqual(f.calls, calls + 1, "one step is a change, from " .. s)
    end
  end)
end)

test("tool scale: a refresh of one addon leaves another's windows alone", function()
  onScreen(function(scr)
    local sa, sb = { toolScale = 1 }, { toolScale = 1 }
    local a, b = owner(sa), owner(sb)
    local fa = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
    W.ApplyToolScale(fa, a)
    sa.toolScale, sb.toolScale = 2, 2
    assertEqual(W.RefreshToolScale(b), 0)
    assertEqual(fa.scale, 1)
  end)
end)

test("tool scale: a factor multiplies, is read again on a refresh, and is ignored when unusable", function()
  onScreen(function(scr)
    local master = 1.5
    local o = owner({ toolScale = 2 })
    local f = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
    assertEqual(W.ApplyToolScale(f, o, function() return master end), 3)
    assertEqual(f.scale, 3)
    master = 1
    W.RefreshToolScale(o)
    assertEqual(f.scale, 2)
    for _, bad in ipairs({ 0, -1, "x", 0 / 0 }) do
      assertEqual(W.ApplyToolScale(f, o, function() return bad end), 2, tostring(bad))
    end
  end)
end)

test("tool scale: going back to 1 is applied to a window that was scaled", function()
  onScreen(function(scr)
    local store = { toolScale = 2 }
    local o = owner(store)
    local f = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
    W.ApplyToolScale(f, o)
    store.toolScale = 1
    W.RefreshToolScale(o)
    assertEqual(f.scale, 1)
  end)
end)

test("tool scale: a refresh tells a window that asked, once its scale moved", function()
  onScreen(function(scr)
    local store = { toolScale = 1 }
    local o = owner(store)
    local f = window(scr, { left = 0, bottom = 0, width = 100, height = 100 })
    local heard = {}
    rawset(f, "__onToolScale", function(_, s) heard[#heard + 1] = s end)
    W.ApplyToolScale(f, o)
    W.RefreshToolScale(o)
    assertEqual(#heard, 0, "nothing moved")
    store.toolScale = 1.5
    W.RefreshToolScale(o)
    assertEqual(heard[1], 1.5)
    assertEqual(#heard, 1)
  end)
end)

test("tool scale: no frame answers the scale and records nothing", function()
  assertEqual(W.ApplyToolScale(nil, owner({ toolScale = 2 })), 2)
  assertEqual(W.RefreshToolScale(nil), 0)
end)
