-- tests/test_foreverdb_toys.lua -- LibKa0s-ForeverDB-1.0 minor 11: IsToy(itemID), whether
-- ForeverDB's `toy` table lists the item (LK-TOY-1 of Ka0sAddonsCommonTasks docs/2026-12-24-IS_TOYS/).
--
-- ForeverDB's `toy` table is keyed by item id, each value 1, in the base addon and in ForeverDB_Full
-- alike. Item Search's Still need asks it, because the item class alone files a toy with lockboxes and
-- junk. Every case installs the kit's fake (tests/_kit/mock_foreverdb.lua) with the client it means
-- and adds a `toy` table of its own: the ids below are INVENTED, outside every range the fake's own
-- rows use (990000..990999) and every range a real ForeverDB row uses, because ForeverDB is GPL-3.0
-- and this repo is MIT. The kit's fixture carries no `toy` table, so no earlier case changes.
--
-- red under: ForeverDB minor 10, which has no IsToy.

local T = _G.LK_TEST
local fdbLib, mocks = T.foreverdb, T.mocks
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local FDB = dofile("tests/_kit/mock_foreverdb.lua")
local I   = FDB.IDS

local WHISTLE = 991001   -- invented: listed by the base's `toy`
local KITE    = 991002   -- invented: listed by ForeverDB_Full's `toy` alone
local ODD     = 991003   -- invented: listed with a value that is neither a number nor true

--- The kit's fixture with a `toy` table (or none, `toy` false).
local function data(toy)
  local D = FDB.fixture()
  if toy ~= false then D.toy = toy or { [WHISTLE] = 1, [ODD] = "yes" } end
  return D
end

local function fullData(toy)
  local F = FDB.fullFixture()
  F.toy = toy or { [WHISTLE] = 1, [KITE] = 1 }
  return F
end

--- Run `fn(fake)` with the fake installed (client "forever" unless given), then restore and reset.
local function with(opts, fn)
  opts = opts or {}
  if opts.client == nil then opts.client = "forever" end
  local fake = FDB.install(mocks, opts)
  fdbLib.__reset()
  local ok, err = pcall(fn, fake)
  fake.restore()
  fdbLib.__reset()
  if not ok then error(err, 0) end
end

test("foreverdb toys: IsToy is a minor 11 member", function()
  assertEqual(type(fdbLib.IsToy), "function")
  assertTrue(fdbLib.MODULES.ForeverDB >= 11)
end)

test("foreverdb toys: an item the base's toy table lists is a toy; any other item is not", function()
  with({ data = data() }, function(fake)
    assertEqual(fdbLib.IsToy(WHISTLE), true)
    assertEqual(fdbLib.IsToy(I.blade), false, "an item the table does not list")
    assertEqual(fdbLib.IsToy(KITE), false, "Full's toy is not read while the base has a table")
    assertEqual(fake.loads, 1, "the first lookup is the load, as for every lookup")
  end)
end)

test("foreverdb toys: a value that is neither a number nor true is not a listing", function()
  with({ data = data() }, function()
    assertEqual(fdbLib.IsToy(ODD), false)
  end)
  with({ data = data({ [WHISTLE] = true, [KITE] = 0 }) }, function()
    assertEqual(fdbLib.IsToy(WHISTLE), true, "true lists")
    assertEqual(fdbLib.IsToy(KITE), true, "any number lists")
  end)
end)

test("foreverdb toys: a bad id answers false, never nil, and nothing raises", function()
  with({ data = data() }, function(fake)
    for _, bad in ipairs({ 0, -WHISTLE, "991001", 0 / 0, true, {} }) do
      assertEqual(fdbLib.IsToy(bad), false, tostring(bad))
    end
    assertEqual(fdbLib.IsToy(nil), false, "nil")
    assertEqual(fake.loads, 0, "a bad id loads nothing")
  end)
end)

test("foreverdb toys: without ForeverDB, off Forever or reshaped, IsToy answers false", function()
  with({ preset = "missing", data = data() }, function() assertEqual(fdbLib.IsToy(WHISTLE), false, "missing") end)
  with({ preset = "loadfails", data = data() }, function() assertEqual(fdbLib.IsToy(WHISTLE), false, "loadfails") end)
  with({ preset = "reshaped" }, function() assertEqual(fdbLib.IsToy(WHISTLE), false, "reshaped") end)
  with({ client = "retail", data = data() }, function(fake)
    assertEqual(fdbLib.IsToy(WHISTLE), false, "retail")
    assertEqual(fake.loads, 0, "nothing loads off Forever")
  end)
end)

test("foreverdb toys: a base with no toy table answers false until ForeverDB_Full is loaded", function()
  with({ data = data(false), full = "present", fullData = fullData() }, function()
    assertEqual(fdbLib.IsToy(KITE), false, "Full not loaded: no answer from it")
    assertTrue(fdbLib.LoadFull())
    assertEqual(fdbLib.IsToy(KITE), true, "Full's toy table answers when the base has none")
    assertEqual(fdbLib.IsToy(WHISTLE), true)
    assertEqual(fdbLib.IsToy(I.blade), false)
  end)
  with({ data = data(false), full = "present", fullData = fullData(), fullLoaded = true }, function()
    assertEqual(fdbLib.IsToy(KITE), true, "Full another addon loaded answers too")
  end)
end)

test("foreverdb toys: a toy table that is not a table is no table", function()
  with({ data = data("toys"), full = "present", fullData = fullData(), fullLoaded = true }, function()
    assertEqual(fdbLib.IsToy(KITE), true, "the base's toy is not a table, so it has none and Full's answers")
  end)
  with({ data = data("toys") }, function()
    assertEqual(fdbLib.IsToy(WHISTLE), false, "and without Full nothing answers")
  end)
  with({ data = data(false), full = "present", fullData = fullData("toys"), fullLoaded = true }, function()
    assertEqual(fdbLib.IsToy(WHISTLE), false, "neither is a table")
  end)
end)
