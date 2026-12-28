-- tests/test_forever_aggregate.lua -- the WoW Forever data opt-in (LibKa0s#153, owner ruling R13 of
-- Ka0sAddonsCommonTasks docs/2026-12-21-IS_REDESIGN_LK140/, IR-LK-153).
--
-- From v1.138.0 the files only Forever consumers read load from a second aggregate,
-- `LibKa0s/LibKa0sForever.xml`, which only an addon declaring `LibKa0s forever: yes.` keeps and
-- lists in its TOC, directly after `LibKa0s.xml`. Every other addon's re-vendor prunes it, so
-- `LibKa0s.xml` must load cleanly without it and nothing it lists may need a Forever major.
--
-- WHAT IT PROVES. The two aggregates partition the payload's Lua (each file in exactly one), the
-- Forever aggregate is exactly the two Forever majors' files, a fresh mock set loads `LibKa0s.xml`
-- alone with no error and no Forever major, and loading `LibKa0sForever.xml` after it registers both;
-- no file outside the Forever aggregate asks LibStub for a Forever major without `silent`; and the
-- kit's `Loader.libKa0sFiles` reads the second aggregate exactly when it is there.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local Loader = T.loader or dofile("tests/_kit/loader.lua")
local buildMocks = dofile("tests/wow_mock.lua")

-- The Forever majors and their files, in load order: what `LibKa0sForever.xml` must list.
local FOREVER_MAJORS = { "LibKa0s-ForeverDB-1.0", "LibKa0s-Recipes-1.0" }
local FOREVER_FILES = {
  "ForeverDB.lua", "ForeverDBCreatures.lua", "ForeverDBLoad.lua", "ForeverDBSpots.lua", "ForeverDBStore.lua",
  "ForeverDBSources.lua",
  "Recipes.lua", "RecipesForever.lua", "GatherNodes.lua",
}

local function base(paths)
  local out = {}
  for i, p in ipairs(paths) do out[i] = p:match("([^/]+)$") end
  return out
end

local function sh(cmd)
  local p = io.popen(cmd .. " 2>/dev/null")
  local out = p and p:read("*a") or ""
  if p then p:close() end
  return out
end

test("forever aggregate: LibKa0sForever.xml lists exactly the Forever majors' files, in order", function()
  -- red under v1.137.0: there was no second aggregate, and LibKa0s.xml listed all six
  assertEqual(table.concat(base(Loader.xmlFiles("LibKa0s/LibKa0sForever.xml")), ","),
    table.concat(FOREVER_FILES, ","))
end)

test("forever aggregate: the two aggregates partition the payload's Lua", function()
  local main = base(Loader.xmlFiles("LibKa0s/LibKa0s.xml"))
  local forever = base(Loader.xmlFiles("LibKa0s/LibKa0sForever.xml"))
  local seen, twice = {}, {}
  for _, f in ipairs(main) do seen[f] = "main" end
  for _, f in ipairs(forever) do
    if seen[f] then twice[#twice + 1] = f end
    seen[f] = "forever"
  end
  assertEqual(table.concat(twice, ","), "", "no file is listed by both aggregates")
  local onDisk, unlisted = 0, {}
  for line in sh('cd LibKa0s && ls *.lua'):gmatch("[^\r\n]+") do
    onDisk = onDisk + 1
    if not seen[line] then unlisted[#unlisted + 1] = line end
  end
  assertTrue(onDisk > 0, "ls answered the payload's Lua files")
  assertEqual(table.concat(unlisted, ","), "", "every payload .lua is in one aggregate")
  assertEqual(#main + #forever, onDisk, "and no aggregate names a file that is not there")
end)

test("forever aggregate: LibKa0s.xml alone loads cleanly and registers no Forever major", function()
  local m = buildMocks()
  local ok, err = pcall(Loader.loadAll, Loader.xmlFiles("LibKa0s/LibKa0s.xml"), nil, m)
  assertTrue(ok, "a `LibKa0s forever: no.` copy loads: " .. tostring(err))
  for _, major in ipairs(FOREVER_MAJORS) do
    assertTrue(m.LibStub(major, true) == nil, major .. " is not registered without the second aggregate")
  end
  assertTrue(m.LibStub("LibKa0s-Core-1.0", true) ~= nil, "the main aggregate registered Core")
  assertTrue(m.LibStub("LibKa0s-Verdict-1.0", true) ~= nil, "and Verdict, which reads no Forever major")
  -- The diagnostics header skips a missing major rather than raising (DebugLogDiagnostics MAJORS).
  Loader.loadAll(Loader.xmlFiles("LibKa0s/LibKa0sForever.xml"), nil, m)
  for _, major in ipairs(FOREVER_MAJORS) do
    assertTrue(m.LibStub(major, true) ~= nil, major .. " registers once the second aggregate loads")
  end
end)

test("forever aggregate: no file outside it asks LibStub for a Forever major without `silent`", function()
  local forever = {}
  for _, f in ipairs(base(Loader.xmlFiles("LibKa0s/LibKa0sForever.xml"))) do forever[f] = true end
  local hard = {}
  for _, path in ipairs(Loader.xmlFiles("LibKa0s/LibKa0s.xml")) do
    local src = Loader.readFile(path)
    for _, major in ipairs(FOREVER_MAJORS) do
      local quoted = '"' .. major .. '"'
      local at = 1
      while true do
        local s, e = src:find("LibStub%s*%(%s*" .. quoted:gsub("%p", "%%%0") .. "%s*%)", at)
        if not s then break end
        hard[#hard + 1] = path .. ": " .. src:sub(s, e)
        at = e + 1
      end
    end
    assertTrue(not forever[path:match("([^/]+)$")], path .. " is in the main aggregate only")
  end
  assertEqual(table.concat(hard, "; "), "",
    "a hard LibStub read of a Forever major raises in every `forever: no` addon")
end)

test("forever aggregate: Loader.libKa0sFiles reads the second aggregate exactly when it is there", function()
  local all = base(Loader.libKa0sFiles("LibKa0s"))
  local main = base(Loader.xmlFiles("LibKa0s/LibKa0s.xml"))
  assertEqual(table.concat(all, ","),
    table.concat(main, ",") .. "," .. table.concat(FOREVER_FILES, ","),
    "LibKa0s.xml first, then LibKa0sForever.xml")
  local tmp = (sh("mktemp -d"):match("^%s*(.-)%s*$"))
  if tmp == "" or not tmp:match("^/") then T.skip("no `mktemp -d` on this host") end
  local function write(path, body)
    local f = assert(io.open(path, "wb"))
    f:write(body)
    f:close()
  end
  local ok, err = pcall(function()
    write(tmp .. "/LibKa0s.xml", '<Ui>\r\n\t<Script file="Core.lua"/>\r\n</Ui>\r\n')
    assertEqual(table.concat(Loader.libKa0sFiles(tmp .. "/"), ","), tmp .. "/Core.lua",
      "a pruned copy answers LibKa0s.xml alone")
    write(tmp .. "/LibKa0sForever.xml", '<Ui>\r\n\t<Script file="ForeverDB.lua"/>\r\n</Ui>\r\n')
    assertEqual(table.concat(Loader.libKa0sFiles(tmp), ","),
      tmp .. "/Core.lua," .. tmp .. "/ForeverDB.lua", "a kept copy answers both")
    local raised = not pcall(Loader.libKa0sFiles, tmp .. "/absent")
    assertTrue(raised, "a missing LibKa0s.xml still raises, as xmlFiles does")
  end)
  sh(('rm -rf "%s"'):format(tmp))
  if not ok then error(err, 0) end
end)
