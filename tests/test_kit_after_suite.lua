-- tests/test_kit_after_suite.lua -- the runner's per-suite hook, `Kit.run{ afterSuite = fn }` (kit revision 71).
--
-- WHAT IT PROVES. A host passes `afterSuite(suiteName)` to `Kit.run` to release what a finished suite
-- left behind, through a public seam rather than by wrapping `Kit.test` and reading the registry.
-- The cases pin the contract: the hook runs once per suite, in order, after the suite's last case
-- whether that case ran or was skipped; it runs BEFORE the leak gate measures the suite, the final
-- suite included, so a release in the hook lowers what the gate sees; an error in it fails the run
-- with a line naming the suite, and the run goes on; a hook that is not a function is refused; and a
-- case's body is dropped once it has run, so the registry does not hold a finished suite's locals.
--
-- DRIVEN ACROSS A PROCESS BOUNDARY. What is asserted -- the run's printed lines, its tally and its
-- exit code -- only exists once `Kit.run` has run and exited, and `Kit.run` exits the process. So
-- each case builds a throwaway runner and three suites in a temporary directory and runs it there,
-- loading this repo's own `tests/_kit/framework.lua` by absolute path, with KA0S_KIT_DEPTH=0 and no
-- cgroup, as tests/test_kit_limits.lua's guard cases do. The leak budget is 8 MB and each holding
-- suite keeps 16 MB of strings, so the gate fails unless the hook lets them go first.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertFalse = T.test, T.assertEqual, T.assertTrue, T.assertFalse

local function firstLine(cmd)
  local p = io.popen(cmd)
  local line = p and p:read("*l")
  if p then p:close() end
  return line and line:match("^%s*(.-)%s*$")
end

local function interpreter()
  local a = rawget(_G, "arg")
  return (a and a[-1]) or "lua"
end

-- Suite a holds 16 MB, suite c is declared skips only, suite b (the last) holds 16 MB.
local SUITE_A = [[
local Kit = ...
Kit.test("a1 holds", function()
  HOLD.a = {}
  for i = 1, 16 do HOLD.a[i] = string.rep("a", 1048576) .. i end
end)
Kit.test("a2 passes", function() end)
]]

local SUITE_C = [[
local Kit = ...
Kit.test("c1 declared skip", nil, "not here")
Kit.test("c2 declared skip", nil, "not here either")
]]

local SUITE_B = [[
local Kit = ...
Kit.test("b1 holds", function()
  HOLD.b = {}
  for i = 1, 16 do HOLD.b[i] = string.rep("b", 1048576) .. i end
end)
]]

-- FIXTURE_KIT names the kit (the guard re-launches with a marker argument, which loading the kit
-- strips, so `arg` is read after it), arg[1] the mode. The hook prints one line per call, and in "fns" mode whether any
-- case of the suite it is handed still holds its body.
local RUNNER = [[
local Kit = dofile(os.getenv("FIXTURE_KIT"))
local mode = arg[1]
HOLD = {}
local function hook(name)
  io.write("hook ", tostring(name), "\n")
  if mode == "release" or mode == "fns" then HOLD[name:sub(-1)] = nil end
  if mode == "keep-b" and name ~= "test_b" then HOLD[name:sub(-1)] = nil end
  if mode == "raise" then
    HOLD[name:sub(-1)] = nil
    if name == "test_c" then error("boom from the hook") end
  end
  if mode == "skip" then
    HOLD[name:sub(-1)] = nil
    if name == "test_c" then Kit.skip("nothing to release here") end
  end
  if mode == "fns" then
    local held = 0
    for _, t in ipairs(Kit.__tests()) do
      if t.suite == name and t.fn then held = held + 1 end
    end
    io.write("held ", tostring(name), " ", held, "\n")
  end
end
local after = hook
if mode == "none" then after = nil elseif mode == "bad" then after = 42 end
Kit.run({ dir = "suites/", suites = { "test_a", "test_c", "test_b" }, suiteInventory = false,
  afterSuite = after })
]]

--- Run the fixture runner in `mode`; answer its combined output and exit code.
local function run(mode)
  if not io.popen then T.skip("io.popen is unavailable, so no child process can be started") end
  local here = firstLine("pwd 2>/dev/null")
  if not here or here == "" then T.skip("no `pwd`, so the kit cannot be found by absolute path") end
  local root = firstLine("mktemp -d 2>/dev/null")
  if not root or root == "" then T.skip("no `mktemp -d` on this host") end
  local ok, out, rc = pcall(function()
    os.execute(('mkdir -p "%s/suites"'):format(root))
    for path, bytes in pairs({ ["runner.lua"] = RUNNER, ["suites/test_a.lua"] = SUITE_A,
        ["suites/test_c.lua"] = SUITE_C, ["suites/test_b.lua"] = SUITE_B }) do
      local f = assert(io.open(root .. "/" .. path, "wb"))
      f:write(bytes)
      f:close()
    end
    local cmd = ("cd '%s' && KA0S_KIT_DEPTH=0 KA0S_KIT_CGROUP=off KA0S_KIT_LEAK_MB=8 "
      .. "FIXTURE_KIT='%s/tests/_kit/framework.lua' %s runner.lua %s 2>&1; echo \"rc=$?\"")
      :format(root, here, interpreter(), mode)
    local p = io.popen(cmd)
    local text = p:read("*a") or ""
    p:close()
    return text, tonumber(text:match("rc=(%d+)%s*$"))
  end)
  os.execute(('rm -rf "%s"'):format(root))
  if not ok then error(out, 0) end
  return out, rc
end

--- The position of `needle` in `out`, asserted present.
local function at(out, needle)
  local i = out:find(needle, 1, true)
  assertTrue(i ~= nil, ("%q is in the output:\n%s"):format(needle, out))
  return i
end

test("kit afterSuite: called once per suite, in order, after its last case, a skipped one included", function()
  local out, rc = run("release")
  assertEqual(rc, 0, "every case passes and nothing leaks: " .. out)
  local hooks = {}
  for name in out:gmatch("hook (%S+)") do hooks[#hooks + 1] = name end
  assertEqual(table.concat(hooks, ","), "test_a,test_c,test_b", "one call per suite, in run order")
  assertTrue(at(out, "PASS  a2 passes") < at(out, "hook test_a"), "after suite a's last case")
  assertTrue(at(out, "hook test_a") < at(out, "SKIP  c1 declared skip"), "before suite c's first")
  assertTrue(at(out, "SKIP  c2 declared skip") < at(out, "hook test_c"),
    "a suite of declared skips is finished by its last skip")
  assertTrue(at(out, "PASS  b1 holds") < at(out, "hook test_b"), "the final suite is covered")
  assertTrue(at(out, "hook test_b") < at(out, "3 passed, 0 failed, 2 skipped"), "before the totals")
end)

test("kit afterSuite: the hook runs before the leak gate measures, so its release lowers what the gate sees", function()
  local kept, keptRc = run("keep")
  assertEqual(keptRc, 1, "a hook that keeps suite a's 16 MB leaves the gate over 8 MB: " .. kept)
  assertTrue(at(kept, "hook test_a") < at(kept, "FAIL  leak gate"), "the gate reads after the hook")
  at(kept, "after test_a.lua the live heap")
  local released, releasedRc = run("release")
  assertEqual(releasedRc, 0, "the same suites, released in the hook, pass the gate: " .. released)
  assertFalse(released:find("leak gate", 1, true) ~= nil, "no leak reported")
end)

test("kit afterSuite: the final suite is released before the run's last leak check", function()
  local out, rc = run("keep-b")
  assertEqual(rc, 1, "the last suite's 16 MB, not released, fails the gate: " .. out)
  at(out, "after test_b.lua the live heap")
  assertTrue(at(out, "hook test_b") < at(out, "FAIL  leak gate"), "the hook ran first")
  local _, releasedRc = run("release")
  assertEqual(releasedRc, 0, "released in the hook, the last check passes")
end)

test("kit afterSuite: an error in the hook, a Kit.skip included, fails the run, names the suite, and the run goes on", function()
  local out, rc = run("raise")
  assertEqual(rc, 1, "the run fails: " .. out)
  at(out, "FAIL  afterSuite test_c.lua")
  at(out, "boom from the hook")
  assertTrue(at(out, "FAIL  afterSuite test_c.lua") < at(out, "PASS  b1 holds"), "suite b still runs")
  at(out, "hook test_b")
  at(out, "3 passed, 1 failed, 2 skipped")
  local skipped, skippedRc = run("skip")
  assertEqual(skippedRc, 1, "a skip from the hook is a failure: " .. skipped)
  at(skipped, "FAIL  afterSuite test_c.lua")
  at(skipped, "called Kit.skip, which counts as a failure: nothing to release here")
  at(skipped, "3 passed, 1 failed, 2 skipped")
end)

test("kit afterSuite: no hook runs as before, and a hook that is not a function is refused", function()
  local out, rc = run("none")
  assertEqual(rc, 1, "without the hook suite a's hold is a leak, as it always was: " .. out)
  assertFalse(out:find("hook ", 1, true) ~= nil, "nothing called")
  local bad, badRc = run("bad")
  assertTrue(badRc ~= 0, "refused: " .. bad)
  at(bad, "opts.afterSuite must be a function or nil, got number")
end)

test("kit afterSuite: a finished suite's case bodies are dropped before the hook is called", function()
  local out, rc = run("fns")
  assertEqual(rc, 0, out)
  at(out, "held test_a 0")
  at(out, "held test_b 0")
end)
