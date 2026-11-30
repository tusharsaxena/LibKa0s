-- tests/test_kit_toc_paths.lua -- the TOC-comment path check (testkit/toc_paths.lua) and the kit
-- suite that runs it (testkit/test_toc_paths.lua), kit revision 68, LibKa0s#112.
--
-- WHAT IT PROVES. That a comment line's core/modules/settings path is found in either slash
-- direction, with trailing punctuation and placeholders handled; that a file line, a bare folder and
-- a path under another folder are left alone; that a stale path fails while a live file, a live
-- folder, a case-only difference and a matching glob pass; that a tracked file gone from disk is
-- stale; that only the root TOCs are read; and that the live gate skips in a repository with no TOC.
-- LibKa0s has no TOC, so the gate's live case is a skip here and these fixtures carry the weight.

local T = _G.LK_TEST
local test, assertEqual, assertTrue, assertError = T.test, T.assertEqual, T.assertTrue, T.assertError
local TP = dofile("tests/_kit/toc_paths.lua")

--- "line:path" of every checked path in `text`, comma-joined.
local function found(text)
  local out = {}
  for _, hit in ipairs(TP.commentPaths(text)) do out[#out + 1] = hit.line .. ":" .. hit.path end
  return table.concat(out, ",")
end

--- The stale lines of one root TOC `text` over the tracked set `tracked`, comma-joined.
local function stale(text, tracked, exists)
  return table.concat(TP.stale({ { path = "Fix.toc", text = text } }, TP.index(tracked), exists), ",")
end

local TRACKED = { "Fix.toc", "core/Constants.lua", "core/CoreSetup.lua", "modules/Bar.lua",
  "modules/Anchors_Ring.lua", "settings/Panel.lua", "settings/sub/Page.lua" }

test("toc paths: a comment's paths are found in both slash directions, in order", function()
  assertEqual(found("# read by core\\Constants.lua and modules/Bar.lua at load\r\n"),
    "1:core\\Constants.lua,1:modules/Bar.lua")
  assertEqual(found("## Title: X\n\n# first\n#   settings\\Panel.lua below\n"), "4:settings\\Panel.lua")
end)

test("toc paths: trailing dots and punctuation are not part of the path", function()
  assertEqual(found("# after core\\CoreSetup.lua.\n# modules/Bar.lua's frame, core/Constants.lua; (settings\\Panel.lua)"),
    "1:core\\CoreSetup.lua,2:modules/Bar.lua,2:core/Constants.lua,2:settings\\Panel.lua")
end)

test("toc paths: file lines, bare folders, placeholders and other folders are not checked", function()
  assertEqual(found("core\\Gone.lua\nmodules\\Gone.lua"), "", "a file line is the loader's, not a comment")
  assertEqual(found("# every settings\\ file, anything in core/., the modules/ folder"), "")
  assertEqual(found("# modules\\<Feature>.lua and settings\\..."), "", "a placeholder is a bare folder")
  assertEqual(found("# libs\\Foo\\core\\x.lua, Interface\\AddOns\\X\\core\\y.tga, locales\\enUS.lua"), "")
  assertEqual(found("# Core\\Thing.lua"), "", "the folders are lower case, as layout-1 spells them")
  assertEqual(found("\239\187\191# core\\Constants.lua"), "1:core\\Constants.lua", "a BOM is not the line's start")
end)

test("toc paths: the Drop Watcher shape, a deleted module named in comments, fails on each line", function()
  local toc = "# Modules\nmodules\\Bar.lua\n# after modules\\Gear.lua (load order)\n# modules\\Gear.lua again\n"
  assertEqual(stale(toc, TRACKED), "Fix.toc:3: modules\\Gear.lua,Fix.toc:4: modules\\Gear.lua")
end)

test("toc paths: a live file, a live folder, a case-only difference and a matching glob pass", function()
  assertEqual(stale("# core\\Constants.lua, settings/sub/, settings\\sub\\Page.lua", TRACKED), "")
  assertEqual(stale("# core\\constants.LUA", TRACKED), "", "the client's file systems ignore case")
  assertEqual(stale("# before every modules\\Anchors_*.lua file", TRACKED), "")
  assertEqual(stale("# every settings\\Containers_*.lua file", TRACKED),
    "Fix.toc:1: settings\\Containers_*.lua", "a glob nothing matches is stale")
  assertEqual(stale("# settings/gone/", TRACKED), "Fix.toc:1: settings/gone/", "a folder no file sits in is stale")
end)

test("toc paths: a tracked file the disk no longer has is stale", function()
  local onDisk = function(path) return path ~= "modules/Bar.lua" end
  assertEqual(stale("# modules/Bar.lua and core/Constants.lua", TRACKED, onDisk), "Fix.toc:1: modules/Bar.lua")
end)

test("toc paths: only the root TOCs are read", function()
  assertEqual(table.concat(TP.tocsOf({ "A.toc", "A_Mists.TOC", "libs/Lib/Lib.toc", "tests/fx/F.toc", "README.md" }), ","),
    "A.toc,A_Mists.TOC")
end)

test("toc paths: the disk probe and the reader see this checkout", function()
  local probe = TP.diskProbe(".")
  assertTrue(probe("tests/run.lua"), "a file on disk opens")
  assertTrue(not probe("tests/no_such_file.lua"), "a missing one does not")
  assertTrue(TP.read(".", "tests/run.lua"):find("Kit.run", 1, true) ~= nil)
  assertError(function() TP.read(".", "tests/no_such_file.lua") end, "a TOC that cannot be read is a failure")
end)

test("toc paths: this repository is tracked and has no root TOC, so the live gate is a skip here", function()
  local tracked = TP.collect(".")
  assertTrue(#tracked > 0, "git answers")
  assertEqual(#TP.tocsOf(tracked), 0, "a library repo has no TOC")
  assertError(function() TP.collect("tests/no_such_dir") end, "an empty answer is a failure, never a pass")
end)
