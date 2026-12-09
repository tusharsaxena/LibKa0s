-- tests/test_api_page_integrity.lua -- every docs/api version page still carries the surface its
-- members json records (LG-06's review fix, v1.130.0).
--
-- docs/api is the source of truth for a consumer still on an older copy, and a superseded page is
-- never edited beyond its Status, its Superseded by row and the appended Moving to section. During
-- v1.130.0 one edit to the v1.129.0 Options page (40.5.47...21.1...) cut it from 4761 lines to 189:
-- its whole member reference went, and test_versioning stayed green, because it checks the CURRENT
-- page per major and that every members json matches the live surface, never that an older page
-- still describes the surface its own json records. These cases close that gap: for every
-- docs/api/<Major>/members-<key>.json, the page version-<key>-docs.md exists, names every member
-- the json lists, and a Version key row written as `... = `<key>`` states its own key.

local T = _G.LK_TEST
local test, assertTrue, fail = T.test, T.assertTrue, T.fail

local function readFile(path)
  local f = io.open(path, "rb")
  if not f then return nil end
  local s = f:read("*a")
  f:close()
  return s
end

-- Lua 5.1 has no directory API; list the members json the way test_prose lists a directory, and
-- fail rather than pass on an empty set.
local function membersFiles()
  local out = {}
  local function collect(cmd)
    local p = io.popen(cmd)
    if not p then return end
    for line in p:lines() do
      local path = line:gsub("[\r\n]+$", ""):gsub("\\", "/")
      if path:match("/members%-.+%.json$") then out[#out + 1] = path end
    end
    p:close()
  end
  collect('find docs/api -name "members-*.json" -type f 2>/dev/null')
  if #out == 0 then collect('dir /s /b docs\\api\\members-*.json 2>NUL') end
  if #out == 0 then
    fail("api page integrity: no docs/api/*/members-*.json found; this gate cannot run, and must not "
      .. "be reported as passing", 2)
  end
  table.sort(out)
  return out
end

local function pageFor(jsonPath)
  local dir, key = jsonPath:match("^(.*)/members%-(.+)%.json$")
  return dir .. "/version-" .. key .. "-docs.md", key
end

-- Pages shipped with a Version key row that already named an earlier key. Each is a superseded page
-- frozen as tagged, so the row is left as it shipped; a new mismatch is a defect.
local KEY_ROW_AS_SHIPPED = {
  ["docs/api/Options/version-36.4.41.2.6.1.7.13.2.3.16.10.4.3.6.5.5.1.1.2-docs.md"] = true,
  ["docs/api/Options/version-37.4.41.2.6.1.7.13.2.3.16.10.4.4.6.5.5.1.1.3-docs.md"] = true,
  ["docs/api/Options/version-37.4.42.2.6.1.7.14.2.3.16.11.5.5.7.5.6.1.1.3-docs.md"] = true,
  ["docs/api/Options/version-37.4.42.2.6.1.7.15.2.3.16.12.5.5.7.5.6.1.1.3-docs.md"] = true,
  ["docs/api/Options/version-37.4.43.2.6.1.7.15.2.3.16.12.5.5.7.5.6.1.1.3-docs.md"] = true,
  ["docs/api/Options/version-37.4.44.2.7.1.7.15.2.3.16.12.5.5.7.5.6.1.1.3-docs.md"] = true,
  ["docs/api/Options/version-37.4.44.2.7.1.8.15.2.3.16.13.5.5.7.6.7.1.1.4-docs.md"] = true,
  ["docs/api/Options/version-37.4.44.2.7.1.8.15.2.3.18.13.5.5.7.6.8.1.1.4-docs.md"] = true,
  ["docs/api/Options/version-37.4.44.2.7.1.8.15.2.3.18.13.5.5.7.6.9.1.1.4-docs.md"] = true,
  ["docs/api/Options/version-37.5.45.3.7.2.9.17.3.1.4.19.13.5.5.8.7.11.1.1.4-docs.md"] = true,
}

test("api page integrity: every members json has its version page, and the page names every member", function()
  local problems = {}
  for _, json in ipairs(membersFiles()) do
    local page = pageFor(json)
    local text = readFile(page)
    if not text then
      problems[#problems + 1] = page .. " is missing"
    else
      local missing = {}
      for name in readFile(json):gmatch('"name"%s*:%s*"([^"]+)"') do
        if not text:find(name, 1, true) then missing[#missing + 1] = name end
      end
      if #missing > 0 then
        problems[#problems + 1] = ("%s no longer names %d member(s) its json lists, first %s")
          :format(page, #missing, missing[1])
      end
    end
  end
  assertTrue(#problems == 0, table.concat(problems, "; "))
end)

test("api page integrity: every composite Version key row states its own page's key", function()
  local problems = {}
  for _, json in ipairs(membersFiles()) do
    local page, key = pageFor(json)
    local text = readFile(page)
    if text and not KEY_ROW_AS_SHIPPED[page] then
      local stated = text:match("\n| Version key |[^\n]-= `([^`]+)`")
      -- Only a row in the composite form `<A>.<B>... = `key`` states a key; a single-file page's
      -- row (or no row) has nothing to compare.
      if stated and stated ~= key then
        problems[#problems + 1] = ("%s states %s"):format(page, tostring(stated))
      end
    end
  end
  assertTrue(#problems == 0, table.concat(problems, "; "))
end)
