-- tests/test_toast_coverage.lua — LibKa0s-Toast-1.0 minor 6: the toast's opacity and its sound channel,
-- settings coverage SC-2 and SC-50 of docs/settings-coverage/2026-12-24/, which the owner ruled in on
-- 2026-12-24 (item PIL-BLD-LK of Ka0sAddonsCommonTasks docs/2026-12-24-SETTINGS_RELEASE/).
--
-- `d.alpha` (a value or a getter, clamped to 0.1 .. 1, default 1) is every toast's opacity, applied as
-- each shows and to every toast on screen by `SetAlpha(a)` and `Refresh()`. `d.channel` (a value or a
-- getter, one of `CHANNELS`, default "Master") is the game sound channel the alert plays on, for the
-- file and the kit path alike. Each default is what minor 5 did (options-ui-§26). The bench is
-- tests/fixture_toast.lua, which records every PlaySound and PlaySoundFile call with its channel;
-- each frame here records its alpha too.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local F = dofile("tests/fixture_toast.lua")

--- F.newToast, with each frame recording its alpha: the kit's universal frame answers GetAlpha with
--- the frame itself, which would make every opacity assertion vacuous.
local function newToast(d)
  local t, m, built, Toast = F.newToast(d)
  local create = m.CreateFrame
  m.CreateFrame = function(...)
    local f = create(...)
    f.SetAlpha = function(self, a) self.__alpha = a end
    f.GetAlpha = function(self) return self.__alpha or 1 end
    f.SetIgnoreParentAlpha = function(self, b) self.__ignoreParentAlpha = b and true or false end
    return f
  end
  return t, m, built, Toast
end

local function near(a, b, msg)
  assertTrue(type(a) == "number" and math.abs(a - b) < 1e-6, (msg or "") .. ": got " .. tostring(a) .. ", want " .. b)
end

-- ── the version ──────────────────────────────────────────────────────────────────────────────

test("toast coverage: Toast is at minor 6 and publishes the sound channels", function()
  local _, _, _, Toast = newToast()
  assertEqual(Toast.MINOR, 6)
  assertEqual(Toast.MODULES.Toast, 6)
  -- red under: minor 5 (no CHANNELS)
  assertEqual(table.concat(Toast.CHANNELS, ","), "Master,SFX,Dialog")
  assertEqual(Toast.DEFAULT_CHANNEL, "Master")
  assertEqual(Toast.ALPHA_MIN, 0.1)
end)

-- ── SC-2: opacity ────────────────────────────────────────────────────────────────────────────

test("toast coverage: with no d.alpha a toast shows fully opaque", function()
  local t = newToast()
  t:Show("a")
  assertEqual(t:Frame():GetAlpha(), 1, "today's draw")
end)

test("toast coverage: d.alpha, a value or a getter, is the toast's opacity as it shows", function()
  local t = newToast({ alpha = 0.5 })
  t:Show("a")
  -- red under: minor 5 (no alpha applied)
  near(t:Frame():GetAlpha(), 0.5, "a value")
  local a = 0.7
  local t2 = newToast({ alpha = function() return a end })
  t2:Show("b")
  near(t2:Frame():GetAlpha(), 0.7, "a getter, read as the toast shows")
end)

test("toast coverage: SetAlpha applies to each of a stack of three", function()
  local t = newToast({ stack = 3 })
  t:Show("a", { key = "a" }); t:Show("b", { key = "b" }); t:Show("c", { key = "c" })
  near(t:SetAlpha(0.4), 0.4, "answers the opacity in force")
  for _, key in ipairs({ "a", "b", "c" }) do
    -- red under: an apply that reaches the head alone
    near(t:FrameFor(key):GetAlpha(), 0.4, key)
  end
  t:Remove("a")
  t:Show("d", { key = "d" })
  near(t:FrameFor("d"):GetAlpha(), 0.4, "a toast shown after SetAlpha takes it")
end)

test("toast coverage: d.alpha clamps to 10% .. 100%, and anything that is no number reads as 1", function()
  local t = newToast({ alpha = 0 })
  t:Show("a")
  near(t:Frame():GetAlpha(), 0.1, "0 clamps to the floor")
  local t2 = newToast({ alpha = 5 })
  t2:Show("a")
  near(t2:Frame():GetAlpha(), 1, "5 clamps to 1")
  local t3 = newToast({ alpha = "half" })
  t3:Show("a")
  assertEqual(t3:Frame():GetAlpha(), 1, "not a number: the default")
end)

test("toast coverage: Refresh re-reads d.alpha and ends an earlier SetAlpha", function()
  local a = 0.6
  local t = newToast({ alpha = function() return a end, stack = 2 })
  t:Show("a", { key = "a" }); t:Show("b", { key = "b" })
  t:SetAlpha(0.2)
  near(t:FrameFor("b"):GetAlpha(), 0.2)
  a = 0.9
  t:Refresh()
  near(t:FrameFor("a"):GetAlpha(), 0.9, "the descriptor answers again")
  near(t:FrameFor("b"):GetAlpha(), 0.9)
end)

test("toast coverage: at 10% the close mark ignores the toast's alpha", function()
  local t = newToast({ alpha = 0.1 })
  t:Show("a")
  local f = t:Frame()
  near(f:GetAlpha(), 0.1, "the toast itself is at 10%")
  assertTrue(f.close ~= nil, "the close mark is built")
  -- red under: Toast minor 6 as first written (the close mark inherits the toast's opacity,
  -- frame-layering-§2; PBR-LK-4)
  assertEqual(rawget(f.close, "__ignoreParentAlpha"), true, "the close mark draws at full opacity")
end)

-- ── SC-50: the sound channel ─────────────────────────────────────────────────────────────────

test("toast coverage: with no d.channel the alert plays on Master, file and kit alike", function()
  local t, m = newToast({ sound = true })
  t:Show("a")
  assertEqual(m.__sounds[1].channel, "Master", "the kit path, today's channel")
  local t2, m2 = newToast({ sound = true, soundFile = "Interface\\Host\\Ding.ogg" })
  t2:Show("a")
  assertEqual(m2.__files[1].channel, "Master", "the file, today's channel")
end)

test("toast coverage: d.channel, a value or a getter, is the channel both paths play on", function()
  local ch = "SFX"
  local t, m = newToast({ sound = true, channel = function() return ch end })
  t:Show("a")
  -- red under: the literal "Master" still passed
  assertEqual(m.__sounds[1].channel, "SFX")
  ch = "Dialog"
  t:Dismiss()
  t:Show("b")
  assertEqual(m.__sounds[#m.__sounds].channel, "Dialog", "read as each toast shows")
  local t2, m2 = newToast({ sound = true, soundFile = 567890, channel = "SFX" })
  t2:Show("a")
  assertEqual(m2.__files[1].channel, "SFX", "the file path too")
end)

test("toast coverage: a channel outside the list plays on Master", function()
  local t, m = newToast({ sound = true, channel = "Bogus" })
  t:Show("a")
  assertEqual(m.__sounds[1].channel, "Master")
  local t2, m2 = newToast({ sound = true, channel = 3 })
  t2:Show("a")
  assertEqual(m2.__sounds[1].channel, "Master")
end)
