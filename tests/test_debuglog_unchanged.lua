-- tests/test_debuglog_unchanged.lua — the change gate's unchanged-pass suffix (DebugLogGates minor 2,
-- descriptor `unchangedSuffix`, DebugLog minor 24; LIB-CM-17 of Ka0sAddonsCommonTasks
-- docs/2026-12-08-COLLECTION_SWEEP/).
--
-- debug-logging-§9 asks a repeating path to log on change of its own summary. ConsumableMaster's
-- pass summaries also say how many identical passes were held back before the change, `(after N
-- unchanged passes)`, and `D.DebugChanged` could not: it compares the whole line, and a line that
-- carried its own count would differ every time. So the host kept a gate of its own,
-- `KCM.DebugQuiet` (its audit CM-101). With `unchangedSuffix = true` on the descriptor the console
-- counts the held passes per key and puts the suffix on the line that finally writes, comparing the
-- line without it. Absent, `DebugChanged` is minor 1's, byte for byte.

local T = _G.LK_TEST
local debuglog = T.debuglog
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function newLog(overrides)
  local rec = { enabled = true }
  local d = {
    name = "QuietTest", title = "Quiet Test", font = "Interface\\Fonts\\FRIZQT__.TTF",
    isEnabled = function() return rec.enabled end,
    setEnabled = function(v) rec.enabled = v end,
    print = function() end,
  }
  for k, v in pairs(overrides or {}) do d[k] = v end
  return debuglog:New(d), rec
end

--- The last buffer line, or "".
local function last(D) return D.buffer[#D.buffer] or "" end

local function endsWith(s, tail) return s:sub(-#tail) == tail end

test("unchanged: DebugLogGates minor 2 and the suffix format exported", function()
  assertTrue(debuglog.MODULES.DebugLogGates >= 2, "the suffix arrived at DebugLogGates minor 2")
  assertEqual(debuglog.UNCHANGED_SUFFIX_FORMAT, " (after %d unchanged pass%s)")
end)

test("unchanged: the line after held passes carries the count, and compares without it", function()
  -- red under: DebugLogGates minor 1, which carries no count
  local D = newLog({ unchangedSuffix = true })
  assertTrue(D.DebugChanged("scan", "Scan", "%d items", 3), "the first summary writes")
  assertTrue(endsWith(last(D), "3 items"), "with nothing held before it, no suffix: " .. last(D))
  assertFalse(D.DebugChanged("scan", "Scan", "%d items", 3))
  assertFalse(D.DebugChanged("scan", "Scan", "%d items", 3))
  assertTrue(D.DebugChanged("scan", "Scan", "%d items", 4), "a change writes")
  assertTrue(endsWith(last(D), "4 items (after 2 unchanged passes)"), last(D))
  assertFalse(D.DebugChanged("scan", "Scan", "%d items", 4), "compared without the suffix: still the same")
  assertTrue(D.DebugChanged("scan", "Scan", "%d items", 3), "going back is a change")
  assertTrue(endsWith(last(D), "3 items (after 1 unchanged pass)"), "one pass, singular: " .. last(D))
end)

test("unchanged: counts are per key", function()
  local D = newLog({ unchangedSuffix = true })
  D.DebugChanged("a", "T", "x"); D.DebugChanged("a", "T", "x")
  D.DebugChanged("b", "T", "y")
  D.DebugChanged("b", "T", "z")
  assertTrue(endsWith(last(D), "z"), "b held nothing: " .. last(D))
  D.DebugChanged("a", "T", "w")
  assertTrue(endsWith(last(D), "w (after 1 unchanged pass)"), last(D))
end)

test("unchanged: Clear, turning logging on and DebugForget start the count again", function()
  local D, rec = newLog({ unchangedSuffix = true })
  D.DebugChanged("k", "T", "same"); D.DebugChanged("k", "T", "same")
  D:Clear()
  assertTrue(D.DebugChanged("k", "T", "same"), "re-armed by Clear")
  assertTrue(endsWith(last(D), "same"), "and the count went with it: " .. last(D))
  D.DebugChanged("k", "T", "same")
  D:SetEnabled(false); D:SetEnabled(true)
  assertTrue(D.DebugChanged("k", "T", "same"), "re-armed by the enable edge")
  assertTrue(endsWith(last(D), "same"), last(D))
  D.DebugChanged("k", "T", "same")
  D.DebugForget("k")
  assertTrue(D.DebugChanged("k", "T", "same"))
  assertTrue(endsWith(last(D), "same"), "forgotten with its key: " .. last(D))
  local _ = rec
end)

test("unchanged: logging off counts nothing and builds nothing", function()
  local D, rec = newLog({ unchangedSuffix = true })
  D.DebugChanged("k", "T", "v")
  rec.enabled = false
  local built = 0
  local probe = setmetatable({}, { __tostring = function() built = built + 1; return "v" end })
  for _ = 1, 5 do assertFalse(D.DebugChanged("k", "T", "%s", probe)) end
  assertEqual(built, 0, "not one stringification while off")
  rec.enabled = true
  D.DebugChanged("k", "T", "v")
  D.DebugChanged("k", "T", "w")
  assertTrue(endsWith(last(D), "w (after 1 unchanged pass)"), "the off calls were not passes: " .. last(D))
end)

test("unchanged: absent, DebugChanged writes exactly as at minor 1", function()
  local D = newLog()
  D.DebugChanged("k", "T", "same"); D.DebugChanged("k", "T", "same"); D.DebugChanged("k", "T", "same")
  D.DebugChanged("k", "T", "other")
  assertTrue(endsWith(last(D), "other"), "no suffix without the option: " .. last(D))
end)

test("unchanged: DebugOnce is untouched by the option", function()
  local D = newLog({ unchangedSuffix = true })
  D.DebugOnce("o", "T", "once"); D.DebugOnce("o", "T", "once")
  D.DebugForget("o")
  D.DebugOnce("o", "T", "once")
  assertTrue(endsWith(last(D), "once"), last(D))
end)
