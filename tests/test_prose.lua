-- tests/test_prose.lua — the prose gates over the two payloads this repo SHIPS: the library folder
-- and the test kit.
--
-- Both gates exist because the sweep alone regresses on the next feature. A one-off pass over 36
-- British spellings fixes today and nothing else; the case is what makes the 37th fail on the
-- commit that writes it.
--
-- And a consumer CANNOT fix either of these for itself. `libs/LibKa0s/` and `tests/_kit/` are
-- re-vendored whole-folder, so a local patch is reverted by the next re-vendor (anti-patterns #48)
-- — which is why WhatGroup's review counts 29 hits under its own `libs/LibKa0s/` as a finding
-- against WhatGroup. Both are fixed here, at the source, or not at all.

local T = _G.LK_TEST
local test, assertEqual, fail = T.test, T.assertEqual, T.fail

-- The directories whose BYTES SHIP. `tests/` is not here: its prose never leaves this repo, so the
-- ASCII and section-reference gates, which are about bytes a consumer receives, do not read it. The
-- US-English gate reads it all the same, through `authoredFiles()` below, in a case of its own.
local SHIPPED = { "LibKa0s", "testkit" }

--- List the plain files in a directory, as a sorted array of basenames.
---
--- Lua 5.1 has no directory API and this repo does not depend on LuaFileSystem, so the listing
--- shells out — the same two commands tests/test_kitsync.lua uses, for the same reason. If neither
--- yields anything the gate FAILS rather than passing on an empty set: a gate that goes quiet when
--- it cannot look is worse than no gate, because it reports success.
local function listDir(dir)
  local names = {}
  local function collect(cmd)
    local p = io.popen(cmd)
    if not p then return end
    for line in p:lines() do
      local name = line:gsub("[\r\n]+$", "")
      if name ~= "" and name ~= "." and name ~= ".." then names[#names + 1] = name end
    end
    p:close()
  end
  collect('ls -A "' .. dir .. '" 2>/dev/null')
  if #names == 0 then collect('dir /b "' .. dir:gsub("/", "\\") .. '" 2>NUL') end
  if #names == 0 then
    fail("prose gate: could not list " .. dir .. "/ — no `ls -A` and no `dir /b`; this gate cannot "
      .. "run, and must not be reported as passing", 2)
  end
  table.sort(names)
  return names
end

--- Every `<dir>/<file>` under the shipped directories, as a sorted array of paths.
---
--- DIRECTORIES ARE SKIPPED BY READING, NOT BY OPENING. This used to skip them on the strength of
--- `io.open` refusing a directory, which is true on Windows and false on Linux: there `io.open`
--- hands back a handle and the failure lands on the first read, as `Is a directory` — thrown from
--- inside the scan, where it read as a broken gate rather than as a directory. `LibKa0s/media/` is
--- the first subdirectory this library has ever shipped and the first to find that out.
---
--- The listing does not recurse, so this walk reads nothing under `media/`: it holds art, type and
--- their upstream licenses. A `.lua` added under there would go unscanned — put shipped code in the
--- payload root, where the two gates below can see it. The `.md` files under `media/` are another
--- matter: `fonts/FONTS.md` and the voices' `CREDITS.md` are written by this collection and ship in
--- every consumer's `libs/LibKa0s/media/`, so the British-spelling case reads them through
--- `mediaDocs()` below (`LKA-13`, `LK-46` of docs/audits/2026-12-08/). The upstream license texts
--- beside them are `.txt` and stay unread, as quoted external text.
--- The three shipped files this gate cannot scan, and the reason is the rule itself.
---
--- `testkit/test_prose.lua` IS a prose gate: it carries localization-§5's `BRITISH` list, which the
--- section requires it to copy WHOLE, and that list is ninety-two British spellings by
--- construction. Scanning it would redden on every entry the standard obliges it to hold, and the
--- only way to green would be to carry a subset -- which is the anti-pattern the whole-list rule
--- exists to forbid. Since kit revision 26 the lists themselves live beside the gate, in
--- `testkit/prose_lists.lua`, which it loads, so the same reason covers both files. Since kit
--- revision 29 its fixture-driven self-tests live beside it too, in `testkit/prose_selftests.lua`,
--- and their fixtures quote British spellings on purpose, as fixtures for a spelling gate must: the
--- same reason, a third time. The gate's narrowing machinery, `testkit/prose_coverage.lua`, quotes
--- none and is scanned.
--- localization-§5 names this case as the fourth of its four exclusions: "a document whose subject
--- is this rule and which therefore quotes a forbidden spelling in order to forbid it ... and the
--- gate's own copy of the lists".
---
--- Named as THREE files rather than as a pattern over `test_*`, so the exclusion cannot widen: every
--- other file under `testkit/` is scanned, including the README beside this one, which is why that
--- README describes the waived spellings instead of quoting them.
local SHIPPED_EXEMPT = {
  ["testkit/test_prose.lua"] = true,
  ["testkit/prose_lists.lua"] = true,
  ["testkit/prose_selftests.lua"] = true,
}

local function shippedFiles()
  local paths = {}
  for _, dir in ipairs(SHIPPED) do
    for _, name in ipairs(listDir(dir)) do
      local path = dir .. "/" .. name
      if SHIPPED_EXEMPT[path] then path = nil end
      if path then
      local f = io.open(path, "r")
      if f then
        -- The probe has to READ A BYTE and get one. A directory opens, and on Linux its first
        -- read answers nil rather than raising -- the raise comes later, from `lines()`, inside the
        -- scan. An empty file is skipped by the same test, which costs nothing: a file with no
        -- bytes has no prose.
        local ok, first = pcall(function() return f:read(1) end)
        f:close()
        if ok and first ~= nil then paths[#paths + 1] = path end
      end
      end
    end
  end
  return paths
end

--- Run `matcher(line, path)` over every line of every shipped file, and of every path in `extra`,
--- collecting `file:line — <what>` for each hit. One walk per gate, over one listing: reading the
--- payload's directory again per gate would multiply the shell-outs for nothing. An `extra` path
--- that cannot be opened is a hit, not a skip: it is named because it is expected to exist. `base`
--- replaces the shipped listing when given, which is how the authored-text case reuses the walk.
local function scan(matcher, extra, base)
  local hits, paths = {}, base or shippedFiles()
  for _, path in ipairs(extra or {}) do
    local probe = io.open(path, "r")
    if probe then probe:close() else hits[#hits + 1] = path .. " — cannot be opened" end
    paths[#paths + 1] = path
  end
  for _, path in ipairs(paths) do
    local f = io.open(path, "r")
    if f then
      local nline = 0
      for line in f:lines() do
        nline = nline + 1
        local what = matcher(line, path)
        if what then
          hits[#hits + 1] = ("%s:%d — %s"):format(path, nline, what)
        end
      end
      f:close()
    end
  end
  table.sort(hits)
  return hits
end

-- ── US English (localization-§5, anti-patterns #46) ─────────────────────────────
--
-- BOTH LISTS BELOW ARE COPIED WHOLE OUT OF `localization-§5`, and the section requires exactly
-- that: a gate MUST carry every published entry and MUST NOT carry one that is not published. This
-- gate used to hold six substrings of its own choosing, two of which were not in the section at
-- all, and it stayed green for months while `CANCELLED` shipped in the chat text Perf.lua writes.
-- A private list is a coverage claim nobody outside this repo can check — which is `testing-§12`'s
-- failure mode sitting inside the gate for `localization-§5`. If a sweep finds a British form
-- neither list knows about, it amends the section first and this copy syncs after; a private
-- addition here MUST NOT outlive the change that found it.
--
-- BRITISH is lowercase substrings, matched case-insensitively, so one entry covers a word's whole
-- family: `colour` catches *coloured* and *colours*, `normalis` catches *normalise* and
-- *normalised*. That economy is also the trap — *analysis* contains `analys`, *programmer*
-- contains `programme` — so ALLOWED names the correct US words that collide, and they are REMOVED
-- AS WHOLE WORDS before the substring scan runs. Whole words, not substrings: allowing `analyses`
-- as a substring would swallow *analysed* inside it and hide the very defect this gate exists to
-- find.
--
-- Two carve-outs, recorded here so a later sweep does not "fix" them back:
--   * a Blizzard symbol reproduced verbatim (SetColorTexture, SetBackdropBorderColor) stays as
--     Blizzard spells it — none of them is British, which is why no exemption is needed in code;
--   * released CHANGELOG.md entries are history and stay, which is why CHANGELOG.md is not under
--     either shipped directory and is not scanned.
local BRITISH = {
  -- -our → -or
  "colour", "behaviour", "favour", "honour", "neighbour", "armour", "flavour",
  "labour", "rumour", "humour", "endeavour", "rigour", "vigour", "saviour",
  -- -re → -er
  "centre", "centring", "metre", "fibre", "calibre", "theatre", "manoeuvre",
  -- -ce → -se
  "defence", "licence", "offence", "pretence", "practis",
  -- -ise / -isation → -ize / -ization, and the -yse verbs
  "initialis", "normalis", "generalis", "specialis", "optimis", "customis",
  "serialis", "summaris", "utilis", "organis", "authoris", "prioritis",
  "alphabetis", "categoris", "sanitis", "visualis", "minimis", "maximis",
  "itemis", "randomis", "tokenis", "capitalis", "localis", "modularis",
  "standardis", "memois", "recognis", "synchronis", "analys", "paralys",
  "synthesis", "emphasis",
  -- a doubled consonant before a suffix, where US English keeps one
  "cancelled", "cancelling", "cancellable", "labelled", "labelling",
  "travelled", "travelling", "modelled", "modelling", "signalled",
  "signalling", "levelled", "levelling", "fuelled", "fuelling", "totalled",
  "totalling", "fulfil",
  -- -ogue → -og
  "catalogue", "dialogue", "analogue",
  -- no family, just British
  "grey", "artefact", "whilst", "amongst", "learnt", "ageing", "enquir",
  "acknowledgement", "judgement", "sceptic", "mould", "sulphur", "programme",
}

local ALLOWED = {
  "analysis", "analyses", "analyst", "analysts",
  "organism", "organisms", "organist",
  "specialist", "specialists", "generalist", "generalists",
  "optimism", "optimist", "optimists", "optimistic", "optimistically",
  "paralysis", "paralyses", "synthesis", "syntheses", "emphasis", "emphases",
  "fulfill", "fulfills", "fulfilled", "fulfilling", "fulfillment",
  "programmer", "programmers", "programmed",
  "synchronism", "synchronisms", "synchronistic",
}

-- The whole-word index ALLOWED is consulted through. `%a+` matches a maximal run of letters, so a
-- lookup against it IS the "delimit on non-letters" the section mandates — there is no way for an
-- allowance to match half of a longer word.
local ALLOWED_WORDS = {}
for _, word in ipairs(ALLOWED) do ALLOWED_WORDS[word] = true end

-- TWO ratified exemptions, and the register rows are what ratify them. `localization-§5` names its
-- exclusions file by file rather than by pattern precisely so an exclusion list cannot quietly
-- grow, and this table is keyed the same way: a path, and the exact spelling that path is allowed
-- to carry. Nothing here is a pattern and nothing here is a directory.
--
-- `lib.ICONS`'s `minimise` key is a PATH FRAGMENT, not prose. `lib.Icon` builds
-- `base .. ICON_DIR .. "\\" .. name` from the key, and the file on disk is `minimise.tga`,
-- vendored into every consumer's `libs/LibKa0s/media/icons/`. Renaming the key alone points at a
-- texture that does not exist, and a texture that fails to load draws nothing and raises nothing —
-- the silent failure Media.lua:293-299 records. Changing it needs a second `.tga` or an alias map,
-- so until then the key stays and CLAUDE.md's `## Documented deviations` carries the row.
--
-- An entry that stops matching is itself a failure below. An exemption nobody can see expiring is
-- how a gate goes back to reading as coverage it does not provide.
--
-- The SECOND is a pair of third-party API identifiers the kit reproduces verbatim, not prose:
-- AceTimer-3.0's handle field `cancelled`, matched only as a member access (`.cancelled`), and the
-- `IsCancelled` method Blizzard's C_Timer handles carry. Renaming either in the fake is fidelity
-- rule 1's failure: a suite written against the real field would read nil and pass. Owner decision
-- 2026-09-12, recorded beside the first in CLAUDE.md's `## Documented deviations`.
--
-- Both spellings travel with the code that carries them: kit revision 22 peeled the timer queue and
-- the two handle kinds out to `testkit/mock_record.lua`, so `IsCancelled` moved with them and
-- `.cancelled` is now present in both files, and in `mock_ace.lua` from revision 47, which took the
-- AceTimer fake -- AceTimer's handle field is read in `mock_base.lua`'s
-- AceTimer fake and in the queue that drains it. A path-scoped exemption that follows the code is
-- the point of scoping it by path: the row expires the moment nothing matches it.
--
-- Two more rows are proper nouns, not deviations, so the register carries no row for them
-- (localization-§5, *Proper nouns already published* and *Quoted external text*): the Ubuntu font
-- license's own published name in the shipped font notes, and the published name of the University
-- of Edinburgh's speech technology research center in one voice's credits, each matched with the
-- words around it so a generic use of the same spelling in the same file still reddens.
local RATIFIED = {
  ["LibKa0s/Media.lua"] = { "minimise" },
  -- The same key, passed by the stock minimize mark (WidgetsHeader minor 5, LibKa0s#137) to `artOf`.
  ["LibKa0s/WidgetsHeader.lua"] = { "minimise" },
  ["LibKa0s/media/fonts/FONTS.md"] = { "ubuntu font licence" },
  ["LibKa0s/media/sounds/callout/female-bella/CREDITS.md"] = { "school of informatics, the centre" },
  ["testkit/client_globals_live.lua"] = { "ful" .. "fil", "lea" .. "rnt" },
  ["testkit/mock_ace.lua"] = { ".cancelled" },
  ["testkit/mock_base.lua"] = { ".cancelled" },
  ["testkit/mock_record.lua"] = { ".cancelled", "iscancelled" },
}
local NO_EXEMPTIONS = {}

-- The kit gate's scan-back (`SCAN_BACK` in `testkit/prose_lists.lua`, kit revision 26), applied
-- here to the two store-root files this repository has. The dated bundles beside them are frozen
-- records; these two are rewritten in place by every automated-test run, so they are authored text
-- a reader meets first. This library keeps no `docs/perf-analysis/` store, so the third file the
-- kit names has no instance here. Read by the British-spelling gate only: the ASCII gate is about
-- Lua a player's client draws, and the section-reference gate is about the bytes that ship.
local SCAN_BACK = { "docs/automated-tests/README.md", "docs/automated-tests/RESULTS.md" }

--- Replace every plain (non-pattern) occurrence of `needle` in `s` with a space. Returns the new
--- string and how many it replaced. Plain rather than `gsub` so an exemption is read as the literal
--- text it is, with no chance of a magic character in it quietly widening what it covers.
local function stripPlain(s, needle)
  local out, i, n = {}, 1, 0
  while true do
    local a, b = s:find(needle, i, true)
    if not a then break end
    out[#out + 1] = s:sub(i, a - 1)
    out[#out + 1] = " "
    i, n = b + 1, n + 1
  end
  out[#out + 1] = s:sub(i)
  return table.concat(out), n
end

--- The US-English matcher, for one exemption table. `used` collects `path word` for every
--- exemption that matched, so the caller can fail on one that has stopped matching.
local function britishMatcher(ratified, used)
  return function(line, path)
    -- ALLOWED first, as WHOLE WORDS: `%a+` matches a maximal run of letters, so a token that
    -- survives this lookup is a word and never a fragment of a longer one.
    local lower = line:lower():gsub("%a+", function(word)
      if ALLOWED_WORDS[word] then return " " end
      return word
    end)
    for _, word in ipairs(ratified[path] or NO_EXEMPTIONS) do
      local stripped, n = stripPlain(lower, word)
      if n > 0 then
        lower, used[path .. " " .. word] = stripped, true
      end
    end
    for _, word in ipairs(BRITISH) do
      if lower:find(word, 1, true) then return word end
    end
    return nil
  end
end

--- Wrap `matcher` so that, in a path `lists` names, the lines of a top-level `local BRITISH = {`
--- or `local ALLOWED = {` table are not read, up to and including the `}` that closes it at column
--- one. That is the gate's own copy of the lists, localization-§5's fourth exclusion, and it is ALL
--- the wrapper skips: the rest of the named file, its comments and its strings, is read like any
--- other, so a British spelling in the gate's own prose still reddens.
local function skipListTables(matcher, lists)
  local open = {}
  return function(line, path)
    if not lists[path] then return matcher(line, path) end
    if open[path] then
      if line:match("^}") then open[path] = nil end
      return nil
    end
    if line:match("^local BRITISH = {%s*$") or line:match("^local ALLOWED = {%s*$") then
      open[path] = true
      return nil
    end
    return matcher(line, path)
  end
end

--- Every British-spelling hit over `base` (nil: the shipped payload) plus `extra`, and every entry
--- of `ratified` that matched nothing, as one sorted list. `lists` names the files whose list
--- tables are skipped (`skipListTables`); nil skips none.
local function britishHits(ratified, extra, base, lists)
  local used = {}
  local matcher = skipListTables(britishMatcher(ratified, used), lists or NO_EXEMPTIONS)
  local hits = scan(matcher, extra, base)
  for path, words in pairs(ratified) do
    for _, word in ipairs(words) do
      if not used[path .. " " .. word] then
        hits[#hits + 1] = ("%s — ratified exemption `%s` matches nothing; drop it here and in "
          .. "CLAUDE.md's `## Documented deviations`"):format(path, word)
      end
    end
  end
  table.sort(hits)
  return hits
end

--- Every `.md` under `LibKa0s/media/`, at any depth, as a sorted array of paths. Fails rather than
--- answering an empty list: the payload ships `fonts/FONTS.md`, so an empty walk is a blind gate.
local function mediaDocs()
  local paths, p = {}, io.popen('find LibKa0s/media -type f -name "*.md" 2>/dev/null')
  if p then
    for line in p:lines() do
      local path = line:gsub("[\r\n]+$", "")
      if path ~= "" then paths[#paths + 1] = path end
    end
    p:close()
  end
  if #paths == 0 then
    fail("prose gate: found no .md under LibKa0s/media/ (no `find`?); this gate cannot run, and "
      .. "must not be reported as passing", 2)
  end
  table.sort(paths)
  return paths
end

-- red under: the v1.128.0 LibKa0s/media/fonts/FONTS.md, whose two generic uses of the British
-- spelling of "license" the walk above did not reach.
test("prose: no British spelling in the shipped library, the shipped kit or the store roots",
function()
  local extra = {}
  for _, path in ipairs(SCAN_BACK) do extra[#extra + 1] = path end
  for _, path in ipairs(mediaDocs()) do extra[#extra + 1] = path end
  local hits = britishHits(RATIFIED, extra)
  assertEqual(table.concat(hits, "\n          "), "",
    "localization-§5 mandates US English and anti-patterns #46 names comments explicitly; these "
    .. "spellings ship to every consumer and no consumer can fix them")
end)

-- ── US English over the text this repo writes and does not ship ────────────────────────────
--
-- The case above reads the payloads. This one reads everything else this repo AUTHORS and still
-- maintains: every `tests/*.lua` (not `tests/_kit/`, the vendored copy of `testkit/`, which the
-- case above already reads at its source), the live document of every major under `docs/api/`,
-- that folder's README and consumer census, `docs/releasing.md`, the root `README.md`,
-- `DEPENDENCIES.md` and `CLAUDE.md`, the adoption brief and its report template
-- (`docs/adoption-prompt.md`, `docs/adoption-report.md`), and the artwork tools under
-- `tools/artwork/`. It was the 2026-09-23 audit's `LibKa0s-A-07`: 210 lines across 33 of these
-- files, which no gate read. The two adoption pages joined from the 2026-10-07 audit's `LK-28`.
--
-- THE LIVE DOCUMENT ONLY. A superseded `docs/api/` document is a record of what an older copy did
-- and `docs/api/README.md` forbids editing it, so this case reads the highest version key in each
-- major's folder and nothing older. The key is compared numerically, component by component, so
-- `10.2` is newer than `9.2`. Released `CHANGELOG.md` entries stay out for the same reason, and so
-- do the frozen `docs/audits/`, `docs/reviews/`, `docs/adoption/` and `docs/superpowers/` stores.
local AUTHORED_FILES = {
  "docs/api/README.md", "docs/api/CONSUMERS.md", "docs/releasing.md", "README.md",
  "DEPENDENCIES.md", "CLAUDE.md", "docs/adoption-prompt.md", "docs/adoption-report.md",
  -- The measurement record `LKA-6` moved out of `CLAUDE.md`: a record, but authored here and read
  -- by every engineer who goes looking for a figure, so it is held to US English like its source.
  "docs/measurements.md",
}

-- `tests/test_prose.lua` is this gate: it copies localization-§5's lists whole, so every entry in
-- them is a hit by construction. That copy is localization-§5's fourth exclusion, and it is the
-- two list TABLES that are excluded, not the file: the rest of it is read like any other authored
-- file, and the words its comments quote in order to forbid them are named one by one in
-- `AUTHORED_RATIFIED` below. A whole-file waiver is the kind localization-§5 forbids, and the one
-- this used to carry hid a real hit in the file's own prose.
local AUTHORED_LISTS = { ["tests/test_prose.lua"] = true }

-- Identifiers, not prose, in the authored text. Each is an exemption the register already ratifies,
-- quoted where it is documented or modeled:
--   * `minimise`, the `lib.ICONS` key and texture name (register row 2): named in the live Media
--     document's icon table, in the register row itself, and as the source-to-target name map in
--     the tool that produced the texture;
--   * AceTimer's `.cancelled` handle field and C_Timer's `IsCancelled` (register row 1): the suite
--     that pins the kit's fakes reads them as the fakes spell them, the register row names them,
--     and the API index's row for kit revision 17, which added the `NewTimer` handle, names the
--     method;
-- And one document whose subject is this rule, localization-§5's fourth exclusion: this file,
-- whose comments quote the forbidden words in order to forbid them and whose tables spell out every
-- identifier above. Kit revision 26's API document, which records word by word the list entry that
-- revision added, had a row here while it was the live kit document; revision 27 superseded it, so
-- this case no longer reads it and the row went with it. Each word is named here as that
-- file quotes it, in backticks, asterisks or string quotes, so a stray use of the same spelling as
-- prose elsewhere in it still reddens.
local AUTHORED_RATIFIED = {
  ["docs/api/Media/version-14.1-docs.md"] = { "minimise" },
  ["tools/artwork/icon_cleaner.py"] = { "minimise" },
  -- The stock minimize mark's art key (WidgetsHeader minor 5): its live Widgets document and its suite.
  ["docs/api/Widgets/version-35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.3-docs.md"] = { "minimise" },
  -- The release order's host-declared icon list names the key the console's mark draws (LK-139).
  ["docs/releasing.md"] = { "minimise" },
  ["tests/test_header_minimize.lua"] = { "minimise" },
  ["CLAUDE.md"] = { "minimise", ".cancelled", "iscancelled" },
  ["tests/test_mock_ace.lua"] = { ".cancelled", "iscancelled" },
  ["docs/api/README.md"] = { "iscancelled" },
  ["tests/test_prose.lua"] = {
    '`cancelled`', '`colour`', '*coloured*', '*colours*', '`normalis`', '*normalise*',
    '*normalised*', '`analys`', '`programme`', '*analysed*', '`minimise`', '`minimise.tga`',
    '"minimise"', '`.cancelled`', '".cancelled"', '`iscancelled`', '"iscancelled"', '`synchronis`',
    '*synchronis-*', '`synchronisation`', '*synchronisation*', '*neighbours*',
    '"ubuntu font licence"', '"school of informatics, the centre"',
  },
}

--- The numeric components of a `version-<key>-docs.md` name, or nil for any other name.
local function versionKey(name)
  local key = name:match("^version%-([%d%.]+)%-docs%.md$")
  if not key then return nil end
  local parts = {}
  for n in key:gmatch("%d+") do parts[#parts + 1] = tonumber(n) end
  return parts
end

--- True when version key `a` is newer than `b`, component by component; a longer key wins a tie.
local function newerKey(a, b)
  for i = 1, math.max(#a, #b) do
    local x, y = a[i] or -1, b[i] or -1
    if x ~= y then return x > y end
  end
  return false
end

--- The live document of every major under `docs/api/`: the highest version key in each folder.
--- A major's folder is every entry without a dot in its name; the README beside them has one.
local function liveApiDocs()
  local docs = {}
  for _, major in ipairs(listDir("docs/api")) do
    if not major:find(".", 1, true) then
      local best, bestKey
      for _, name in ipairs(listDir("docs/api/" .. major)) do
        local key = versionKey(name)
        if key and (not bestKey or newerKey(key, bestKey)) then best, bestKey = name, key end
      end
      if best then docs[#docs + 1] = "docs/api/" .. major .. "/" .. best end
    end
  end
  return docs
end

--- Every authored path the case reads, but for the fixed list, which `scan` probes as `extra`.
local function authoredFiles()
  local paths = {}
  for _, name in ipairs(listDir("tests")) do
    local path = "tests/" .. name
    if name:match("%.lua$") then paths[#paths + 1] = path end
  end
  for _, name in ipairs(listDir("tools/artwork")) do
    if name:match("%.py$") then paths[#paths + 1] = "tools/artwork/" .. name end
  end
  for _, path in ipairs(liveApiDocs()) do paths[#paths + 1] = path end
  return paths
end

test("prose: the live API document of a major is its highest version key, compared numerically",
function()
  assertEqual(versionKey("members-3.json"), nil, "a manifest is not a document")
  T.assertTrue(newerKey(versionKey("version-10.2-docs.md"), versionKey("version-9.2-docs.md")),
    "10.2 is newer than 9.2, which a string comparison gets backwards")
  T.assertTrue(newerKey(versionKey("version-9.1-docs.md"), versionKey("version-9-docs.md")),
    "9.1 is newer than 9")
  -- Every document this picks must be one that names no successor: a pick that lands on a
  -- superseded record would have this case asking for an edit `docs/api/README.md` forbids.
  local docs = liveApiDocs()
  T.assertTrue(#docs > 0, "docs/api/ yields at least one live document")
  for _, path in ipairs(docs) do
    local f = assert(io.open(path, "r"))
    local body = f:read("*a")
    f:close()
    T.assertTrue(body:find("| Superseded by | \226\128\148 |", 1, true) ~= nil,
      path .. " is the live document, superseded by nothing")
  end
end)

test("prose: no British spelling in the tests, the live docs or the artwork tools", function()
  local hits = britishHits(AUTHORED_RATIFIED, AUTHORED_FILES, authoredFiles(), AUTHORED_LISTS)
  assertEqual(table.concat(hits, "\n          "), "",
    "localization-§5 mandates US English in everything this repo authors, not only in what ships")
end)

-- ── ASCII-only player-facing text (localization-§5, batch 7 G-1's font finding) ─────────────
--
-- The owner's font draws most non-ASCII glyphs as an empty box (screenshot, AuraMaster batch 7
-- T-1): a rightward arrow in a settings tooltip read as "General [box] Spell Categories".
--
-- SCOPED TO `LibKa0s/`, THE ONE PAYLOAD A PLAYER'S CLIENT LOADS. The other two gates in this file
-- read `testkit/` as well, because they are about prose consistency in everything vendored; this
-- one is about a glyph a player sees, and no kit string ever reaches a player. The kit runs under a
-- plain Lua interpreter and prints to a terminal, and its vendored copy lives in a consumer's
-- `tests/_kit/`, which never ships: every consumer's `.pkgmeta` ignores `tests`. So a kit string
-- is free to carry a section sign, and from kit revision 26 every section citation in one does,
-- spelled `<file>-§N` as documentation-§6 requires. The gate used to read `testkit/` too, and
-- the kit spelled its citations without the sign (`localization-5`) to stay green; those
-- spellings then printed into every consumer's run and generated `docs/test-cases.md`, where the
-- consumer could not correct them (the 2026-09-23 audit's `AbsorbTracker-A-17`,
-- `WHATGROUP-A-13`). Scoping the gate ended the workaround, and it also retired the long-bracket
-- exemption this gate carried for the kit's verbatim `.gitattributes` transcripts, which the
-- shipped library has no instance of.
--
-- THIS GATE OPERATES ON DECODED BYTES, NOT SOURCE TEXT, DELIBERATELY. A first version of this
-- gate matched the literal ASCII text of a decimal escape (`\226`, the six characters
-- backslash-2-2-6) and missed the exact mistake it existed to catch: a contributor who pastes a
-- literal `→` straight into a string writes raw UTF-8 bytes, no backslash anywhere, and that
-- version's text-pattern scan passed it in silence -- precisely how the arrow this batch removed
-- got in. A pasted glyph and a hand-written `\226\128\148` escape must fail identically, because
-- both decode to the same bytes a player's client actually draws -- so this gate DECODES each
-- line's escapes first (`decodeLuaEscapes`, below: only `\ddd` can produce a byte ≥ 128, every
-- other Lua 5.1 escape decodes under 128, so nothing else needs modeling) and scans the result,
-- the same shape AuraMaster's own `tests/test_locale.lua` (~line 139) scans its LOADED locale
-- VALUES for a byte in `[\128-\255]`. There is no single loaded "locale table" to walk here the
-- way that gate walks one -- this library carries no locale, and its player-facing text is
-- scattered across half a dozen files' local STRINGS-shaped tables and inline literals rather than
-- centralized -- so this gate reads the same decoded-byte shape off the shipped payload's SOURCE
-- instead of off a runtime table, which is the adaptation the difference in file layout actually
-- asks for.
--
-- SCOPED TO STRINGS, NOT COMMENTS, deliberately: `stripLineComment` below cuts each line's `--`
-- comment (quote-aware, so a `--` or a quote mark INSIDE a string literal cannot false-trigger it)
-- before decoding, because a comment is free to use a real UTF-8 glyph -- this file's own 480-odd
-- literal em dashes and 7000-odd box-drawing rules among them -- and none of those bytes ever
-- reach a tooltip. Catching them here would not make a player's screen any safer and would make
-- this gate impossible to keep green.
--
-- ONE blanket exemption, chosen to agree with AuraMaster's own gate for the same finding rather
-- than disagree about what is safe: the decoded em dash, bytes 226/128/148 (U+2014). It renders
-- correctly in the owner's own screenshots and both repos keep it on that basis.
--
-- Two ratified, path-scoped exemptions beyond that, in the same shape RATIFIED above uses. The first:
-- `LibKa0s/Core.lua`'s close-control fallback glyph, decoded bytes 195/151 (the multiplication
-- sign, U+00D7). It predates this gate, sits in Latin-1 Supplement rather than the Arrows block
-- the owner's screenshot actually broke on, and `Core.lua`'s own doc comment already argues at
-- length for keeping it ("not a legacy spelling to be migrated away from" — see `Core.lua` around
-- the close control). It is exempted rather than changed because G-1 never asked about it and
-- Core.lua's own comment is a real prior decision, not silently overridden here — flagged instead,
-- the same way a deviation is: confirm in-game whether it boxes too, and if it does this exemption
-- is the row to drop first.
--
-- A SECOND, from 2026-10-25: `LibKa0s/OptionsAppearance.lua`'s horizontal ellipsis, decoded bytes
-- 226/128/166 (U+2026), in the one label "Copy to every Ka0s addon...". It is not a choice this
-- file can decline: options-ui-§21 makes the ellipsis a MUST on a button that opens a confirmation,
-- skinning-§3 names this label with it, and AuraMaster's own locale gate already allows U+2026
-- beside the em dash (its tests/test_locale.lua T1_ALLOWED) on the owner's in-game check. Scoped to
-- the one file, so any other ellipsis in the payload still fails here (LK-10 of Ka0sAddonsCommonTasks
-- docs/2026-10-25-SKINNING/).
local ASCII_EM_DASH = string.char(226, 128, 148)   -- U+2014, decoded
local ASCII_RATIFIED = {
  ["LibKa0s/Core.lua"] = { string.char(195, 151) },  -- U+00D7 (×), decoded
  ["LibKa0s/OptionsAppearance.lua"] = { string.char(226, 128, 166) },  -- U+2026, decoded
}

--- Strip a `--` line comment, quote-aware: a `--` or a quote mark INSIDE a `"…"`/`'…'` string
--- literal does not end the string early or false-start a comment. Lua 5.1's long-bracket form
--- (`[[ ]]`, `[==[ ]==]`, `--[[ ]]`) is not modeled: a long bracket's content is read as though it
--- were code, which is the stricter reading, and the shipped library carries none today.
local function stripLineComment(line)
  local out, i, n, quote = {}, 1, #line, nil
  while i <= n do
    local c = line:sub(i, i)
    if quote then
      out[#out + 1] = c
      if c == "\\" and i < n then
        i = i + 1
        out[#out + 1] = line:sub(i, i)
      elseif c == quote then
        quote = nil
      end
    elseif c == '"' or c == "'" then
      quote = c
      out[#out + 1] = c
    elseif c == "-" and line:sub(i + 1, i + 1) == "-" then
      break
    else
      out[#out + 1] = c
    end
    i = i + 1
  end
  return table.concat(out)
end

--- Decode Lua's decimal byte escape (`\ddd`, 1-3 digits) to the real byte it names. Every OTHER
--- Lua 5.1 backslash escape (`\n`, `\"`, `\\`, a line continuation, ...) decodes to a byte under
--- 128, so passing an unrecognized escape's character through unchanged, rather than modeling each
--- one by name, cannot create or hide a byte ≥ 128 -- only `\ddd` can, and that is the one form
--- this decodes.
local function decodeLuaEscapes(text)
  local out, i, n = {}, 1, #text
  while i <= n do
    local c = text:sub(i, i)
    if c == "\\" then
      local digits = text:match("^%d%d?%d?", i + 1)
      if digits then
        out[#out + 1] = string.char(tonumber(digits) % 256)
        i = i + 1 + #digits
      elseif i < n then
        out[#out + 1] = text:sub(i + 1, i + 1)
        i = i + 2
      else
        i = i + 1
      end
    else
      out[#out + 1] = c
      i = i + 1
    end
  end
  return table.concat(out)
end

--- The ASCII gate's verdict on one line of one shipped file: what reached a player, or nil.
--- `used` collects the ratified exemptions that matched, so the case can fail on one that no longer
--- does.
local function asciiHit(line, path, used)
  -- `scan`'s SHIPPED walk includes every plain file under `LibKa0s/` and `testkit/`. Only
  -- `LibKa0s/` reaches a player (the section header above says why the kit does not), and only
  -- its `.lua` files: comment-stripping and escape-decoding are Lua syntax (`--` comments,
  -- `\ddd` escapes), and player-facing text lives only in Lua source.
  if not path:match("^LibKa0s/") or not path:match("%.lua$") then return nil end
  local decoded = decodeLuaEscapes(stripLineComment(line))
  local scrubbed = stripPlain(decoded, ASCII_EM_DASH)
  for _, glyph in ipairs(ASCII_RATIFIED[path] or NO_EXEMPTIONS) do
    local stripped, n = stripPlain(scrubbed, glyph)
    if n > 0 then scrubbed, used[path .. " " .. glyph] = stripped, true end
  end
  -- A Lua BYTE-RANGE PATTERN, `"[\128-\191]"` (this file's own `charCount` helper matches
  -- continuation bytes to count UTF-8 characters, not bytes), decodes to real bytes ≥ 128 same
  -- as a player-facing glyph would -- it is code, not text a player ever sees, so a high byte
  -- immediately inside `[...]` -- preceded by `[` or `-`, or immediately followed by `-` -- is a
  -- pattern boundary, not a string byte, and is excluded on that shape alone, general to any such
  -- pattern rather than naming the one file that has one today.
  for i = 1, #scrubbed do
    if scrubbed:byte(i) >= 128 then
      local before, after = scrubbed:sub(i - 1, i - 1), scrubbed:sub(i + 1, i + 1)
      local inCharClass = before == "[" or before == "-" or after == "-"
      if not inCharClass then
        return ("byte 0x%02X reaches a player"):format(scrubbed:byte(i))
      end
    end
  end
  return nil
end

test("prose: the ASCII gate scans LibKa0s/ and not testkit/", function()
  local line = 'fail("see line-endings-\194\167' .. '5 for the canonical body")'
  assertEqual(asciiHit(line, "testkit/test_eol.lua", {}), nil,
    "a kit string never reaches a player: the kit prints to a terminal and tests/ never ships")
  T.assertTrue(asciiHit(line, "LibKa0s/Core.lua", {}) ~= nil,
    "the same string in the shipped library is still a hit")
end)

test("prose: no non-ASCII byte reaches a player, the em dash excepted", function()
  local used = {}
  local hits = scan(function(line, path) return asciiHit(line, path, used) end)
  for path, glyphs in pairs(ASCII_RATIFIED) do
    for _, glyph in ipairs(glyphs) do
      if not used[path .. " " .. glyph] then
        hits[#hits + 1] = ("%s — ratified ASCII exemption matches nothing; drop it"):format(path)
      end
    end
  end
  table.sort(hits)
  assertEqual(table.concat(hits, "\n          "), "",
    "a player-facing string carries a non-ASCII byte outside the em dash; the owner's font draws "
    .. "it as an empty box")
end)

-- ── section references (§N.M is a retired notation) ─────────────────────────────────────────
--
-- The standard is filename-scoped now — `library-stack-§4`, `options-ui-§8` — and a bare dotted
-- global number names a numbering that no longer exists, so a reader cannot resolve it to anything.
-- (This comment deliberately never writes a literal dotted number, the same device
-- documentation-§6 uses on itself: the check below is a plain regex over the shipped payload, and
-- spelling out the form it forbids would redden a file describing the rule.)
--
-- Scoped to the shipped payload for a reason: `LibKa0s/Options.lua` is vendored BYTE-FOR-BYTE into
-- eleven addons, so a §N.M left here (or reintroduced later) can only be corrected by a re-vendor
-- that reddens every consumer's tests/test_vendor_sync.lua until they take it. The same notation in
-- this repo's own docs/ or tests/ costs nobody anything and is swept separately.
test("prose: no retired §N.M section reference in the shipped library or the shipped kit", function()
  local hits = scan(function(line)
    local ref = line:match("\194\167%d+%.%d")
    if ref then return "retired section notation " .. ref .. "; use `<filename>-§N`" end
    return nil
  end)
  assertEqual(table.concat(hits, "\n          "), "",
    "a §N.M reference resolves to nothing in the current standard, and these bytes are vendored "
    .. "into every consumer")
end)

-- ── No subsection reference into a section that has none (documentation-§6) ──────────────────

-- Eleven of the standard's section files carry no numbered subsections, so any `<file>-§N` against
-- one of them resolves to nothing by construction, whatever N is; a passage that matters is named
-- by its heading in words. The live Sim document cited `compat-§1` (`LKA-12`, `LK-43` of
-- docs/audits/2026-12-08/). The list is the standard's (WowAddonStandards `CLAUDE.md`, measured by
-- `grep -c '^### [0-9]'` returning 0), copied here because the sibling checkout is optional; if
-- one of the eleven gains numbered subsections it leaves this list in the same change upstream.
-- Read: the authored set the British-spelling case above reads (the live API documents included)
-- and the shipped library and kit.
-- red under: the v1.128.0 docs/api/Sim/version-6.3.11.4-docs.md (`compat-§1`).
local UNNUMBERED = {
  "anti-patterns", "audit-review-history", "compat", "lint", "naming-cheatsheet",
  "open-evolutions", "packaging", "preview-mode", "public-api", "standalone-windows",
  "versioning-git",
}

test("prose: no `<file>-§N` into one of the standard's eleven unnumbered sections", function()
  local paths = {}
  for _, path in ipairs(AUTHORED_FILES) do paths[#paths + 1] = path end
  for _, path in ipairs(authoredFiles()) do
    if path ~= "tests/test_prose.lua" then paths[#paths + 1] = path end
  end
  for _, root in ipairs(SHIPPED) do
    for _, name in ipairs(listDir(root)) do
      if name:match("%.lua$") then paths[#paths + 1] = root .. "/" .. name end
    end
  end
  local hits = {}
  for _, path in ipairs(paths) do
    local f = io.open(path, "r")
    if f then
      local n = 0
      for line in f:lines() do
        n = n + 1
        for _, name in ipairs(UNNUMBERED) do
          local pat = "%f[%w%-]" .. name:gsub("%-", "%%-") .. "%-\194\167%d"
          if line:find(pat) then hits[#hits + 1] = path .. ":" .. n .. ": " .. name .. "-\194\167N" end
        end
      end
      f:close()
    end
  end
  assertEqual(table.concat(hits, "\n          "), "",
    "these sections have no numbered subsections (documentation-\194\1676): cite the bare filename, "
    .. "and name a passage by its heading in words")
end)

-- ── A live doc cites code by symbol, or pins the line to a commit (documentation-§6) ──────────

-- *Citing the repo's own code* and *Citing another repo's code*: a present-tense citation names a
-- path and a symbol or heading, never a bare line, and a historical one pins the commit,
-- `Repo@<sha>:path:line`, whose line never moves. The live docs carried 51 bare `path:line`
-- citations and some already pointed at the wrong line (`LKA-11`, `LK-45` of
-- docs/audits/2026-12-08/; `DEPENDENCIES.md` cited `ForeverDB.lua:23` for a statement that had moved
-- five lines down). Read: the root and `docs/` pages `CLAUDE.md`'s Documentation map registers as
-- live prose. `docs/api/CONSUMERS.md` is not: it is a census stamped with the version it measured,
-- and its host `file:line` cells are that measurement. A token counts as a citation when it carries
-- `<name>.lua:`, `.py:`, `.sh:` or `.xml:` and a digit; it is pinned when it carries `@<sha>:`.
-- red under: the v1.128.0 `DEPENDENCIES.md`, `docs/releasing.md` and `docs/adoption-prompt.md`.
local LIVE_DOCS = {
  "CLAUDE.md", "README.md", "DEPENDENCIES.md", "docs/releasing.md", "docs/adoption-prompt.md",
  "docs/adoption-report.md", "docs/validate-seeds.md", "docs/record-schema.md",
  "docs/fast-gate-adoption-prompt.md", "docs/api/README.md", "docs/skins/README.md",
  "docs/automated-tests/README.md",
}

test("prose: no unpinned `path:line` citation in the live docs", function()
  local hits = {}
  for _, path in ipairs(LIVE_DOCS) do
    local f = io.open(path, "r")
    if not f then
      hits[#hits + 1] = path .. " — cannot be opened"
    else
      local n = 0
      for line in f:lines() do
        n = n + 1
        for token in line:gmatch("[^%s`()%[%],;*]+") do
          local cites = token:find("%.lua:%d") or token:find("%.py:%d") or token:find("%.sh:%d")
            or token:find("%.xml:%d")
          if cites and not token:find("@%x%x%x%x%x%x%x+:") then
            hits[#hits + 1] = path .. ":" .. n .. ": " .. token
          end
        end
      end
      f:close()
    end
  end
  assertEqual(table.concat(hits, "\n          "), "",
    "cite the repo's code by path and symbol, or pin a historical line as `Repo@<sha>:path:line` "
    .. "(documentation-\194\1676)")
end)
