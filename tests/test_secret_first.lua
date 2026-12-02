-- tests/test_secret_first.lua -- every `finite` number reader in the payload asks `issecretvalue`
-- before it compares (v1.124.1, after the owner's v1.124.0 smoke).
--
-- WHY. In the client `type()` of a secret number answers "number" and any comparison of it raises
-- ("attempt to compare local 'v' (a secret number value)"). WidgetsDragPlace minor 1's `finite`
-- compared `v ~= v` first and raised on Aura Master's secret-anchored containers. The Feed files
-- and Callout.lua carried the same compare-first reader. The kit's simulator answers "table" for
-- `type()` of a secret and Lua 5.1 cannot trap a self-comparison (testkit/secrets.lua), so the
-- order is asserted explicitly: once over the source of every reader, once through FeedRowFit's
-- text-width read under the client's view of a secret.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertNil = T.test, T.assertEqual, T.assertTrue, T.assertNil
local Kit = dofile("tests/_kit/framework.lua")
local F = dofile("tests/fixture_feed.lua")

local function payloadFiles()
  local out = {}
  local p = io.popen('ls LibKa0s/*.lua')
  for line in p:lines() do out[#out + 1] = line end
  p:close()
  return out
end

--- The body of `local function finite(...)` in `src`, up to its closing `end`, or nil.
local function finiteBody(src)
  local a = src:find("local function finite%(")
  if not a then return nil end
  local one = src:match("^local function finite%b()[^\n]-end", a)
  if one then return one end
  local b = src:find("\nend", a, true)
  return b and src:sub(a, b + 3) or nil
end

test("secret first: every payload finite() asks issecretvalue before any comparison", function()
  local seen = 0
  for _, path in ipairs(payloadFiles()) do
    local fh = assert(io.open(path, "rb")); local src = fh:read("*a"); fh:close()
    local body = finiteBody(src)
    if body then
      seen = seen + 1
      local ask = body:find("issecretvalue", 1, true)
      local cmp = body:find("[=~<>]=") or body:find("[<>]")
      assertTrue(ask ~= nil, path .. ": finite() never asks issecretvalue")
      assertTrue(cmp == nil or ask < cmp, path .. ": finite() compares before it asks issecretvalue")
    end
  end
  -- WidgetsDragPlace, Callout and the six Feed files; a new reader is checked by the same rule.
  assertTrue(seen >= 8, "found " .. seen .. " finite() readers, expected at least 8")
end)

test("secret first: FeedRowFit's width read asks about a secret width before inspecting it", function()
  -- red under: FeedRowFit minor 1, whose finite compared the width first.
  local m, Feed = F.env()
  local Fit = Feed.__fit
  local s = Kit.secret(120)
  local fs = { GetStringWidth = function() return s end }
  local log, realType = {}, type
  m.type = function(v)
    if Kit.isSecret(v) then log[#log + 1] = "type"; return "number" end
    return realType(v)
  end
  m.issecretvalue = function(v)
    local sec = Kit.isSecret(v)
    if sec then log[#log + 1] = "issecretvalue" end
    return sec
  end
  local ok, w = pcall(Fit.WidthOf, fs)
  m.type, m.issecretvalue = nil, nil
  if not ok then error(w, 0) end
  assertNil(w, "a secret width is no width")
  assertEqual(log[1], "issecretvalue", "the secret test comes first")
end)
