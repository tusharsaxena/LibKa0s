-- tests/test_register.lua — the deviation register's citations are checkable, so they are checked.
--
-- `documentation-§3` gives a ratified deviation exactly one home, `CLAUDE.md`'s
-- `## Documented deviations`, and `audit-review-history` says what a row owes: a rule citation that
-- resolves against the current standard, a re-check trigger a reader can evaluate, and an evidence
-- id that resolves. The first is a human's to read and the second is prose. The third is not, and
-- this suite is the third.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue

local function readFile(path)
  local f = io.open(path, "r")
  assertTrue(f ~= nil, "cannot open " .. path .. " (tests run from the repo root)")
  local body = f:read("*a")
  f:close()
  return body
end

--- Shell glob -> list of paths. `ls` is enough: the suite already runs from a POSIX shell.
local function glob(pattern)
  local out, p = {}, io.popen("ls -1 " .. pattern .. " 2>/dev/null")
  if not p then return out end
  for line in p:lines() do
    if line ~= "" then out[#out + 1] = line end
  end
  p:close()
  return out
end

-- ── The deviation register's own citations resolve ─────────────────────────────

-- `audit-review-history`'s third MUST: an id a register row cites in **Why** has to resolve -- a
-- deviation id into `docs/audits/`, a finding id into `docs/reviews/`, an issue number onto this
-- repo. An id that resolves to nothing is worse than no citation at all, because it reads as
-- evidence and leads to none, and it survives every re-read by a maintainer who knows the shape of
-- an id and never goes looking for what it names.
--
-- The check is deliberately NOT "the string appears somewhere under `docs/audits/`". A bundle that
-- REPORTS a dead citation quotes the dead id while doing so, so a substring search goes green on
-- the very defect it was written for -- `testing-§12`'s failure mode, sitting inside the gate for
-- it. What counts is the id being ASSIGNED: standing at the head of a markdown table cell, a
-- heading or a bullet, which is where every bundle in this repo puts a row's own id, and where
-- prose that merely mentions one never puts it.
--
-- Scope is the **deviation** id -- this repo's own audit-bundle prefix, which is what
-- `documentation-§3` puts in a row's Why cell and what a bundle under `docs/audits/` assigns.

local DEVIATION_ID = { "%f[%w]LK%-[%u%-]*%d+" }

--- Every `.md` under a dated bundle directory.
local function bundleFiles()
  return glob("docs/audits/*/*.md")
end

--- Does `id` head a table cell, a heading or a bullet anywhere in `files`?
local function isAssigned(id, files)
  local function heads(s)
    return s:sub(1, #id) == id and not s:sub(#id + 1, #id + 1):match("[%w%-]")
  end
  for _, path in ipairs(files) do
    for line in (readFile(path) .. "\n"):gmatch("([^\n]*)\n") do
      local trimmed = line:gsub("^%s+", "")
      local lead = trimmed:match("^#+%s*(.*)$") or trimmed:match("^[%-%*]%s+(.*)$")
      if lead and heads((lead:gsub("^[%s%*`%[]+", ""))) then return true end
      if trimmed:sub(1, 1) == "|" then
        for field in (trimmed .. "|"):gmatch("([^|]*)|") do
          if heads((field:gsub("^[%s%*`%[]+", ""))) then return true end
        end
      end
    end
  end
  return false
end

test("every deviation id the register cites is assigned by a bundle in docs/audits/", function()
  -- The sentinel is what lets the register be the file's LAST `##` section without the slice
  -- silently coming back nil and the case passing on an empty string.
  local body = readFile("CLAUDE.md") .. "\n## \n"
  local section = body:match("\n## Documented deviations\r?\n(.-)\r?\n## ")
  assertTrue(section ~= nil,
    "CLAUDE.md has no `## Documented deviations` section to read")

  local files = bundleFiles()
  assertTrue(#files > 0, "no bundle files under docs/audits/ -- nothing to resolve against")

  local seen, cited, offenders = {}, 0, {}
  for _, pattern in ipairs(DEVIATION_ID) do
    for pos, id in section:gmatch("()(" .. pattern .. ")") do
      -- A hyphen in front means this is the tail of a longer id (a work-item `M1-LK-11`), not a
      -- citation of a bundle row.
      if section:sub(pos - 1, pos - 1) ~= "-" and not id:find("%-R%-") and not seen[id] then
        seen[id] = true
        cited = cited + 1
        if not isAssigned(id, files) then offenders[#offenders + 1] = id end
      end
    end
  end

  assertTrue(cited > 0,
    "the register cites no deviation id at all -- either the rows changed or DEVIATION_ID did")
  assertEqual(#offenders, 0,
    "cited by a register row and assigned by no bundle under docs/audits/: "
      .. table.concat(offenders, ", "))
end)

-- ── The register's own row count is the table's ────────────────────────────────

-- The prose under the table opens with the count in words (`**Eleven rows.**`) and then walks the
-- rows by ordinal. A row added or retired without touching that sentence leaves every ordinal after
-- it pointing at the wrong row, and nothing else reads the sentence: the off-by-one this case was
-- written for was carried forward once (`Nine rows` over ten, then `Ten rows` over eleven).

local COUNT_WORDS = {
  "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
  "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen",
  "nineteen", "twenty",
}

test("the register's prose gives the table's own row count", function()
  local body = readFile("CLAUDE.md") .. "\n## \n"
  local section = body:match("\n## Documented deviations\r?\n(.-)\r?\n## ")
  assertTrue(section ~= nil, "CLAUDE.md has no `## Documented deviations` section to read")

  local rows = 0
  for line in (section .. "\n"):gmatch("([^\n]*)\n") do
    if line:match("^| `[^`]+` |") then rows = rows + 1 end
  end
  assertTrue(rows > 0, "the register's table has no rows to count")

  local word = section:match("%*%*(%a+) rows?%.%*%*")
  assertTrue(word ~= nil, "the register's prose has no `**N rows.**` count to check")
  local said
  for n, w in ipairs(COUNT_WORDS) do
    if w == word:lower() then said = n end
  end
  assertTrue(said ~= nil, "the count word `" .. word .. "` is not one this case can read")
  assertEqual(said, rows, "the prose says " .. word:lower() .. " rows and the table has " .. rows)
end)

-- ── A row cites code by symbol, never by line ──────────────────────────────────

-- `documentation-§6` (*Citing the repo's own code*): a live doc names a file and a symbol, because
-- a line number moves with every edit above it and nothing re-reads the row when it does. Three
-- rows here cited `Media.lua:309`, `Media.lua:293-299` and `Compat.lua:270` / `:289`, and every
-- one had moved (`LKA-10`, `LK-44` of docs/audits/2026-12-08/): the evidence a ratified
-- deviation stands on led to the wrong lines. Only the table rows are read; the prose under them
-- quotes measurements, not citations.
-- red under: the v1.128.0 register, rows 3 and 5.
test("no register row cites the repo's code by line number", function()
  local body = readFile("CLAUDE.md") .. "\n## \n"
  local section = body:match("\n## Documented deviations\r?\n(.-)\r?\n## ")
  assertTrue(section ~= nil, "CLAUDE.md has no `## Documented deviations` section to read")
  local offenders = {}
  for line in (section .. "\n"):gmatch("([^\n]*)\n") do
    if line:match("^| `[^`]+` |") then
      for cite in line:gmatch("[%w_/]+%.lua:%d[%d%-]*") do offenders[#offenders + 1] = cite end
      for cite in line:gmatch("`(:%d[%d%-]*)`") do offenders[#offenders + 1] = cite end
    end
  end
  assertEqual(table.concat(offenders, ", "), "",
    "cite these by file and symbol (documentation-§6); a line number goes stale with the next edit")
end)

-- ── CLAUDE.md is a working brief, not a measurement log ────────────────────────

-- `CLAUDE.md` is loaded into every agent session. By v1.128.0 it had grown to 114 KB, one line of
-- it 12,088 characters, because every re-measurement of the 1000-1500 band was appended to it as a
-- dated paragraph; that log is what let a fired trigger sit unread (`LKA-6`, `F-003` of
-- docs/reviews/2026-12-08/). The history lives in `docs/measurements.md`, a record linked from the
-- brief. Table rows are not held to the line bound (a register row is one line by construction).
-- red under: the v1.128.0 `CLAUDE.md` (114,243 bytes, a 12,088-character prose line, no link).
local BRIEF_BYTES, BRIEF_LINE = 40000, 400

test("CLAUDE.md stays a working brief: under 40 KB, no long prose line, history in docs/measurements.md", function()
  local body = readFile("CLAUDE.md")
  assertTrue(#body < BRIEF_BYTES, ("CLAUDE.md is %d bytes; move measurement history to "
    .. "docs/measurements.md rather than appending it here"):format(#body))
  local n, long = 0, {}
  for line in (body .. "\n"):gmatch("([^\n]*)\n") do
    n = n + 1
    local text = line:gsub("\r$", "")
    if text:sub(1, 1) ~= "|" and #text > BRIEF_LINE then
      long[#long + 1] = ("%d (%d)"):format(n, #text)
    end
  end
  assertEqual(table.concat(long, ", "), "", "prose lines over " .. BRIEF_LINE .. " characters")
  assertTrue(body:find("(docs/measurements.md)", 1, true) ~= nil,
    "CLAUDE.md links docs/measurements.md, where the census history lives")
  local record = io.open("docs/measurements.md", "r")
  assertTrue(record ~= nil, "docs/measurements.md exists")
  if record then record:close() end
end)
