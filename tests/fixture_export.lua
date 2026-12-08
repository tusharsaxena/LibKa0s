-- tests/fixture_export.lua -- what tests/test_export.lua and tests/test_export_window.lua share for
-- LibKa0s-Export-1.0 (ISS-LK122, LibKa0s#122).
--
-- THE REFERENCE QUOTER. Ka0s Loot History's `csvField` (LootHistory modules/Export.lua, the RFC-4180
-- quoter its golden CSV files pin) and its serializer, copied verbatim, so the library's csv is held
-- byte for byte to the bytes players' spreadsheets already read. Its own copy is deleted when Loot
-- History adopts this major; this one stays as the reference.
--
-- THE CORPUS. The cells that have broken a hand-rolled quoter somewhere: a comma, a quote, both, a
-- lone CR, a lone LF, CRLF, a leading and a trailing quote, an empty string, spaces, a number, money
-- text, a UTF-8 name, a semicolon (not a separator here) and a tab (not quoted in csv).
--
-- Returns the fixture table; loaded with `dofile`.

local F = {}

--- Loot History's quoter, verbatim.
function F.csvField(v)
  if v == nil then return "" end
  local s = tostring(v)
  if s:find('[,"\r\n]') then s = '"' .. s:gsub('"', '""') .. '"' end
  return s
end

--- Loot History's serializer shape: the header unquoted, each row's cells quoted, CRLF after each.
function F.referenceCSV(header, rows)
  local lines = { table.concat(header, ",") }
  for _, r in ipairs(rows) do
    local cells = {}
    for i, v in ipairs(r) do cells[i] = F.csvField(v) end
    lines[#lines + 1] = table.concat(cells, ",")
  end
  return table.concat(lines, "\r\n") .. "\r\n"
end

F.CORPUS = {
  "plain", "a,b", 'say "hi"', '"quoted"', 'a,"b",c', "line\rbreak", "line\nbreak", "line\r\nbreak",
  '"', '""', "", "  spaced  ", "12", "16g 53s 56c", "Ka\195\175ros", "semi;colon", "tab\there",
  "trailing,", ",leading",
}

--- The corpus as rows of a two-column table: the cell, and its index.
function F.corpusTable()
  local rows = {}
  for i, s in ipairs(F.CORPUS) do rows[i] = { cell = s, n = i } end
  return {
    columns = { { key = "cell", label = "Cell" }, { key = "n", label = "N" } },
    rows = rows,
  }
end

--- The same corpus as the reference serializer's rows.
function F.corpusRows()
  local rows = {}
  for i, s in ipairs(F.CORPUS) do rows[i] = { s, i } end
  return rows
end

--- A small table with a money column (export plain, raw copper) and a RIGHT column.
function F.moneyTable()
  return {
    title = "Items",
    columns = {
      { key = "name", label = "Name" },
      { key = "qty", label = "Qty", align = "RIGHT" },
      { key = "value", label = "Value", align = "RIGHT",
        export = function(r) return ("%dg"):format(math.floor(r.copper / 10000)) end,
        raw = function(r) return r.copper end },
    },
    rows = {
      { name = "Linen Cloth", qty = 20, copper = 120000 },
      { name = "Peacebloom", qty = 3, copper = 30000 },
    },
  }
end

--- Run `fn` with the secret globals set on `m` as `globals` says ({ issecretvalue = fn|false,
--- canaccessvalue = fn|false }; false clears one), and LibKa0s-Compat-1.0 hidden from LibStub when
--- `noCompat`; everything is put back, a raise included.
function F.withGlobals(m, globals, noCompat, fn)
  local saved = { issecretvalue = rawget(m, "issecretvalue"), canaccessvalue = rawget(m, "canaccessvalue") }
  for k, v in pairs(globals) do
    if v == false then rawset(m, k, nil) else rawset(m, k, v) end
  end
  local compat, libs
  if noCompat then
    libs = m.__libs
    compat = libs["LibKa0s-Compat-1.0"]
    libs["LibKa0s-Compat-1.0"] = nil
  end
  local ok, err = pcall(fn)
  -- By name: a saved nil is no key in `saved`, so a pairs walk would leave the stub installed.
  rawset(m, "issecretvalue", saved.issecretvalue)
  rawset(m, "canaccessvalue", saved.canaccessvalue)
  if noCompat then libs["LibKa0s-Compat-1.0"] = compat end
  if not ok then error(err, 0) end
end

return F
