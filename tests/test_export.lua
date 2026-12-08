-- tests/test_export.lua -- LibKa0s-Export-1.0's serializer, Export.lua minor 1 (ISS-LK122,
-- LibKa0s#122; design note Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP/inputs/issue-LK-122.md,
-- cases 1 to 24). Headless: the serializer calls no client API.
--
-- The csv cases hold the library to Ka0s Loot History's quoter byte for byte
-- (tests/fixture_export.lua carries it verbatim), because those bytes are a published contract
-- players' spreadsheets read. The secret cases put the client's globals on the mock environment the
-- library reads (`issecretvalue`, `canaccessvalue`) with the kit's secret wrappers, and once with
-- LibKa0s-Compat-1.0 hidden, so the call-time fallback ladder is exercised rung by rung.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local Kit = dofile("tests/_kit/framework.lua")
local E, mocks = T.export, T.mocks
local F = dofile("tests/fixture_export.lua")

local function raises(fn)
  local ok, err = pcall(fn)
  return not ok, tostring(err)
end

local function lines(s)
  local out = {}
  for l in s:gmatch("([^\n]*)\n") do out[#out + 1] = l end
  return out
end

local function one(cell, format)
  return (E.Serialize({ columns = { { key = "v", label = "V" } }, rows = { { v = cell } } }, format or "csv",
    { header = false }))
end

-- -- csv ------------------------------------------------------------------------------------------

test("export: csv quotes comma, quote, CR and LF and doubles embedded quotes", function()
  assertEqual(one("a,b"), '"a,b"\r\n')
  assertEqual(one('say "hi"'), '"say ""hi"""\r\n')
  assertEqual(one("a\rb"), '"a\rb"\r\n')
  assertEqual(one("a\nb"), '"a\nb"\r\n')
  assertEqual(one("plain"), "plain\r\n", "a plain cell is never quoted")
  assertEqual(one("tab\there"), "tab\there\r\n", "a tab is not a csv separator")
end)

test("export: csv is byte-identical to the RFC-4180 reference (LootHistory csvField corpus)", function()
  local got = E.Serialize(F.corpusTable(), "csv")
  assertEqual(got, F.referenceCSV({ "Cell", "N" }, F.corpusRows()))
end)

test("export: csv ends every line, the last included, with CRLF", function()
  local got = E.Serialize(F.moneyTable(), "csv")
  assertEqual(got:sub(-2), "\r\n", "the last line")
  local bare = got:gsub("\r\n", "")
  assertTrue(not bare:find("[\r\n]"), "no lone CR or LF between lines")
  local _, n = got:gsub("\r\n", "")
  assertEqual(n, 3, "header and two rows, each CRLF-terminated")
  assertEqual(E.Serialize({ columns = { { key = "a", label = "A" } }, rows = {} }, "csv"), "A\r\n",
    "an empty table is its header, terminated")
end)

-- -- tsv, markdown, text --------------------------------------------------------------------------

test("export: tsv replaces tab, CR and LF in a cell with one space", function()
  assertEqual(one("a\tb", "tsv"), "a b\n")
  assertEqual(one("a\rb\nc", "tsv"), "a b c\n")
  local got = E.Serialize({ columns = { { key = "a", label = "A" }, { key = "b", label = "B" } },
    rows = { { a = "x,y", b = '"q"' } } }, "tsv")
  assertEqual(got, 'A\tB\nx,y\t"q"\n', "no quoting in tsv")
end)

test("export: markdown escapes pipe and right-aligns RIGHT columns with ---:", function()
  local got = E.Serialize({ columns = { { key = "a", label = "Name" }, { key = "b", label = "Qty", align = "RIGHT" } },
    rows = { { a = "x|y", b = 3 }, { a = "two\nlines", b = 4 } } }, "markdown")
  local l = lines(got)
  assertEqual(l[1], "| Name | Qty |")
  assertEqual(l[2], "| --- | ---: |")
  assertEqual(l[3], "| x\\|y | 3 |")
  assertEqual(l[4], "| two lines | 4 |")
end)

test("export: text pads to the widest cell by UTF-8 character, not byte", function()
  local got = E.Serialize({ columns = { { key = "a", label = "A" }, { key = "b", label = "B" } },
    rows = { { a = "Ka\195\175ros", b = "x" }, { a = "Bob", b = "y" } } }, "text")
  local l = lines(got)
  assertEqual(l[1], "A       B", "six characters wide, though seven bytes")
  assertEqual(l[2], "------  -")
  assertEqual(l[3], "Ka\195\175ros  x")
  assertEqual(l[4], "Bob     y")
end)

test("export: text caps a column at maxWidth with an ellipsis", function()
  local got = E.Serialize({ columns = { { key = "a", label = "A" }, { key = "b", label = "B", align = "RIGHT" } },
    rows = { { a = "abcdefghij", b = 1 } } }, "text", { maxWidth = 5 })
  local l = lines(got)
  assertEqual(l[3], "ab...  1", "two characters and the ellipsis: three ASCII dots, never U+2026")
  assertEqual(l[2], "-----  -")
  local wide = E.Serialize({ columns = { { key = "a", label = "A" } }, rows = { { a = ("\195\175"):rep(8) } } },
    "text", { maxWidth = 4, header = false })
  assertEqual(wide, "\195\175...\n", "a multi-byte character is never split")
end)

-- -- cells ----------------------------------------------------------------------------------------

test("export: nil is an empty cell; NaN and infinity are empty cells", function()
  assertEqual((E.Cell(nil)), "")
  assertEqual((E.Cell(0 / 0)), "")
  assertEqual((E.Cell(math.huge)), "")
  assertEqual((E.Cell(-math.huge)), "")
  assertEqual(one(nil), "\r\n")
end)

test("export: numbers and booleans print as tostring", function()
  assertEqual((E.Cell(12)), "12")
  assertEqual((E.Cell(1.5)), tostring(1.5))
  assertEqual((E.Cell(-3)), "-3")
  assertEqual((E.Cell(true)), "true")
  assertEqual((E.Cell(false)), "false")
end)

test("export: a table or function cell is empty, never table: 0x", function()
  assertEqual((E.Cell({})), "")
  assertEqual((E.Cell(print)), "")
  local got = E.Serialize({ columns = { { key = "a", label = "A" } }, rows = { { a = {} } } }, "csv")
  assertTrue(not got:find("table:", 1, true), got)
end)

test("export: Plain strips |c|r, |T|t, |A|a and keeps a link's [name]", function()
  assertEqual(E.Plain("|cffff0000Red|r text"), "Red text")
  assertEqual(E.Plain("12|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t 34"), "12 34")
  assertEqual(E.Plain("|A:raid-icon:16:16|astar"), "star")
  assertEqual(E.Plain("|cff0070dd|Hitem:2589::::::::|h[Linen Cloth]|h|r"), "[Linen Cloth]")
  assertEqual(E.Plain("|cnPURE_GREEN_COLOR:ok|r"), "ok", "a named color")
  assertEqual(E.Plain("a|nb"), "a b")
  assertEqual(E.Plain("plain"), "plain")
end)

test("export: Plain drops |K protected strings and turns || into |", function()
  assertEqual(E.Plain("friend |Kq12|k here"), "friend  here")
  assertEqual(E.Plain("a || b"), "a | b")
  assertEqual(E.Plain("||cffnot a color"), "|cffnot a color", "an escaped pipe never starts a code")
end)

-- -- secrets --------------------------------------------------------------------------------------

test("export: a secret cell is empty and counted in info.secrets", function()
  local s = Kit.secret(42)
  F.withGlobals(mocks, { issecretvalue = function(v) return Kit.isSecret(v) end, canaccessvalue = false }, false,
    function()
      local text, secret = E.Cell(s)
      assertEqual(text, "")
      assertEqual(secret, true)
      local out, info = E.Serialize({ columns = { { key = "a", label = "A" }, { key = "b", label = "B" } },
        rows = { { a = s, b = 1 }, { a = 2, b = s } } }, "csv")
      assertEqual(out, "A,B\r\n,1\r\n2,\r\n")
      assertEqual(info.secrets, 2)
    end)
  F.withGlobals(mocks, { issecretvalue = false, canaccessvalue = function(v) return not Kit.isSecret(v) end }, false,
    function()
      assertEqual(select(2, E.Cell(s)), true, "canaccessvalue alone decides too")
    end)
end)

test("export: the secret guard runs before tostring", function()
  local reached = false
  local trap = setmetatable({}, { __tostring = function() reached = true; error("tostring reached") end })
  local function secretTrap(v) return v == trap end
  F.withGlobals(mocks, { issecretvalue = secretTrap, canaccessvalue = false }, false, function()
    assertEqual((E.Cell(trap)), "")
  end)
  F.withGlobals(mocks, { issecretvalue = secretTrap, canaccessvalue = false }, true, function()
    assertEqual((E.Cell(trap)), "", "with no Compat the global is asked first, too")
  end)
  assertEqual(reached, false)
end)

test("export: with no canaccessvalue or issecretvalue every value is accessible", function()
  F.withGlobals(mocks, { issecretvalue = false, canaccessvalue = false }, true, function()
    local text, secret = E.Cell("x")
    assertEqual(text, "x")
    assertEqual(secret, false)
    local _, info = E.Serialize(F.moneyTable(), "csv")
    assertEqual(info.secrets, 0)
  end)
end)

-- -- columns, raw, books --------------------------------------------------------------------------

test("export: column precedence is export, then text (stripped), then row[key]", function()
  local cols = {
    { key = "a", label = "A", export = function() return "E" end, text = function() return "T" end },
    { key = "b", label = "B", text = function() return "|cffff0000T|r" end },
    { key = "c", label = "C" },
  }
  local got = E.Serialize({ columns = cols, rows = { { a = "ra", b = "rb", c = "rc" } } }, "csv", { header = false })
  assertEqual(got, "E,T,rc\r\n")
  local scalar = E.Serialize({ columns = { { key = "x" } }, rows = { 5 } }, "csv", { header = false })
  assertEqual(scalar, "\r\n", "a row that is not a table is never indexed")
end)

test("export: raw sibling follows its column in csv/tsv and is absent in markdown/text by default", function()
  local csv = E.Serialize(F.moneyTable(), "csv")
  assertEqual(csv, "Name,Qty,Value,ValueRaw\r\nLinen Cloth,20,12g,120000\r\nPeacebloom,3,3g,30000\r\n")
  local tsv = lines(E.Serialize(F.moneyTable(), "tsv"))
  assertEqual(tsv[1], "Name\tQty\tValue\tValueRaw")
  assertEqual(lines(E.Serialize(F.moneyTable(), "markdown"))[1], "| Name | Qty | Value |")
  assertEqual(lines(E.Serialize(F.moneyTable(), "text"))[1]:find("Raw", 1, true), nil)
  assertEqual(lines(E.Serialize(F.moneyTable(), "markdown", { raw = true }))[1], "| Name | Qty | Value | ValueRaw |",
    "opts.raw turns it on")
  assertEqual(E.Serialize(F.moneyTable(), "csv", { raw = false }):find("Raw", 1, true), nil, "and off")
end)

test("export: rawLabel defaults to label..Raw", function()
  local t = F.moneyTable()
  t.columns[3].rawLabel = "Copper"
  assertEqual(lines(E.Serialize(t, "tsv"))[1], "Name\tQty\tValue\tCopper")
  t.columns[3].rawLabel = nil
  assertEqual(lines(E.Serialize(t, "tsv"))[1], "Name\tQty\tValue\tValueRaw")
end)

local function book()
  local a, b = F.moneyTable(), F.moneyTable()
  a.title, b.title = "Bags", "Bank"
  b.rows = { { name = "Silk", qty = 1, copper = 10000 } }
  return { title = "Holdings", tables = { a, b } }
end

test("export: a book in blocks layout heads each table and separates with one empty line, per format", function()
  assertTrue(E.IsBook(book()))
  assertTrue(not E.IsBook(F.moneyTable()))
  local csv = E.Serialize(book(), "csv", { raw = false })
  assertEqual(csv, "Bags\r\nName,Qty,Value\r\nLinen Cloth,20,12g\r\nPeacebloom,3,3g\r\n\r\n"
    .. "Bank\r\nName,Qty,Value\r\nSilk,1,1g\r\n")
  local tsv = lines(E.Serialize(book(), "tsv"))
  assertEqual(tsv[1], "Bags")
  assertEqual(tsv[5], "", "one empty line between tables")
  assertEqual(tsv[6], "Bank")
  local md = lines(E.Serialize(book(), "markdown"))
  assertEqual(md[1], "### Bags")
  assertEqual(md[6], "")
  assertEqual(md[7], "### Bank")
  local text = lines(E.Serialize(book(), "text"))
  assertEqual(text[1], "Bags")
  assertEqual(text[2], "====")
end)

test("export: a book in sections layout prepends Section; mismatched column keys raise", function()
  local got = E.Serialize(book(), "csv", { layout = "sections", raw = false })
  assertEqual(got, "Section,Name,Qty,Value\r\nBags,Linen Cloth,20,12g\r\nBags,Peacebloom,3,3g\r\nBank,Silk,1,1g\r\n")
  local named = lines(E.Serialize(book(), "tsv", { layout = "sections", sectionLabel = "Where", raw = false }))
  assertEqual(named[1], "Where\tName\tQty\tValue")
  local bad = book()
  bad.tables[2].columns = { { key = "other", label = "Other" } }
  local raised, err = raises(function() E.Serialize(bad, "csv", { layout = "sections" }) end)
  assertTrue(raised, "a mismatched column set raises")
  assertTrue(err:find("sections", 1, true) ~= nil, err)
end)

test("export: header = false omits the header row", function()
  assertEqual(E.Serialize(F.moneyTable(), "csv", { header = false, raw = false }), "Linen Cloth,20,12g\r\nPeacebloom,3,3g\r\n")
  assertEqual(lines(E.Serialize(F.moneyTable(), "tsv", { header = false }))[1], "Linen Cloth\t20\t12g\t120000")
  assertEqual(lines(E.Serialize(F.moneyTable(), "text", { header = false }))[1]:sub(1, 11), "Linen Cloth")
  assertEqual(lines(E.Serialize(F.moneyTable(), "markdown", { header = false }))[1], "| Name | Qty | Value |",
    "a markdown table keeps its header: it is not a table without one")
end)

test("export: an unknown format raises at the call", function()
  local raised, err = raises(function() E.Serialize(F.moneyTable(), "xlsx") end)
  assertTrue(raised)
  assertTrue(err:find("unknown format", 1, true) ~= nil, err)
  assertTrue(raises(function() E.Serialize({ rows = {} }, "csv") end), "data that is neither shape raises too")
  assertEqual(table.concat(E.FORMATS, ","), "csv,tsv,markdown,text")
  assertEqual(E.FORMAT_LABEL.text, "Plain text")
end)

test("export: info counts tables, rows and cells", function()
  local _, info = E.Serialize(F.moneyTable(), "csv")
  assertEqual(info.tables, 1)
  assertEqual(info.rows, 2)
  assertEqual(info.cells, 8, "two rows of four, the raw sibling counted")
  local _, binfo = E.Serialize(book(), "markdown")
  assertEqual(binfo.tables, 2)
  assertEqual(binfo.rows, 3)
  assertEqual(binfo.cells, 9)
  assertEqual(binfo.secrets, 0)
end)

test("export: a FarmList-shaped column table serializes unchanged", function()
  -- Loot History's FarmList column spec: { key, label, align, text, sort, tip }; `text` may carry markup.
  local cols = {
    { key = "zone", label = "Zone", align = "LEFT", text = function(e) return e.zone end, sort = function() return 0 end,
      tip = "The zone." },
    { key = "star", label = "", align = "LEFT", text = function(e) return e.best and "|TInterface\\star:0|t" or "" end },
  }
  local rows = { { zone = "Elwynn", best = true }, { zone = "Duskwood" } }
  assertEqual(E.Serialize({ columns = cols, rows = rows }, "csv"), "Zone,\r\nElwynn,\r\nDuskwood,\r\n")
end)
