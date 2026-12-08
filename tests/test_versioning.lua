-- tests/test_versioning.lua — the versioning contract, across every major this library ships.
--
-- LibStub picks a winner between vendored copies by comparing MINOR integers, so a released change
-- that does not bump its file's minor is invisible: every host that already carries the old copy
-- keeps running it, and the fix silently does not ship. Nothing in Lua can notice that on its own,
-- which is why the discipline is pinned here — the one part of it a test CAN enforce is that code and
-- changelog agree about what version each file is at.
--
-- Every case iterates LK_TEST.majors (declared in tests/run.lua) rather than naming files inline.
-- Before the multi-module extraction this suite hard-coded Perf's two filenames, which would have
-- meant four more near-identical copies of each case as the library grew.
--
-- See docs/releasing.md for the order of operations these tests exist to protect.

local T = _G.LK_TEST
local test, assertEqual, assertTrue = T.test, T.assertEqual, T.assertTrue
local majors, mocks = T.majors, T.mocks

local function readFile(path)
  local f = io.open(path, "r")
  assertTrue(f ~= nil, "cannot open " .. path .. " (tests run from the repo root)")
  local body = f:read("*a")
  f:close()
  return body
end

--- The registered library table for a major, or nil. Silent, because a major declared in run.lua's
--- MAJORS but never registered is a failure this suite should REPORT, not raise on.
local function libFor(major)
  return mocks.LibStub(major, true)
end

test("versioning: every declared major is actually registered", function()
  local missing = {}
  for _, m in ipairs(majors) do
    if not libFor(m.major) then missing[#missing + 1] = m.major end
  end
  table.sort(missing)
  assertEqual(table.concat(missing, ", "), "",
    "these majors are declared in tests/run.lua but never called NewLibrary")
end)

test("versioning: every file in every major registers its live version", function()
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib then
      assertTrue(type(lib.MODULES) == "table", m.major .. ": lib.MODULES exists")
      -- Named explicitly rather than counted: a new file added to a major without a MODULES entry
      -- makes version skew unanswerable from in-game.
      for _, file in ipairs(m.files) do
        assertTrue(lib.MODULES[file] ~= nil, m.major .. ": " .. file .. " registers")
      end
      assertEqual(lib.MODULES[m.primary], lib.MINOR,
        m.major .. ": the primary file's entry is the major's own minor")
    end
  end
end)

test("versioning: no file registers under a major it does not belong to", function()
  -- MODULES is per-major, so a stray entry means one file wrote into another's registry — which
  -- would make "what am I running?" answer with a number from the wrong module.
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib and type(lib.MODULES) == "table" then
      local declared = {}
      for _, file in ipairs(m.files) do declared[file] = true end
      for name in pairs(lib.MODULES) do
        assertTrue(declared[name] == true,
          m.major .. ": unexpected MODULES entry '" .. tostring(name) ..
          "' — either that file belongs to another major, or tests/run.lua's MAJORS is stale")
      end
    end
  end
end)

test("versioning: every registered version is a positive integer", function()
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib and type(lib.MODULES) == "table" then
      for name, minor in pairs(lib.MODULES) do
        assertTrue(type(minor) == "number", name .. " minor is a number")
        assertEqual(minor, math.floor(minor),
          name .. " minor is an integer — LibStub compares integers")
        assertTrue(minor >= 1, name .. " minor is at least 1")
      end
    end
  end
end)

test("versioning: file basenames are unique across every major", function()
  -- The changelog needle below is `"<FileBasename> minor <N>"`, plain-searched in one shared
  -- CHANGELOG.md, so two majors owning a file of the same name would satisfy each other's
  -- assertion. This is why the Options module ships OptionsWidgets.lua and OptionsScroll.lua rather
  -- than Widgets.lua and ScrollPatch.lua — those bare names are exactly what a future window module
  -- would want, and the collision would be silent.
  local seen = {}
  for _, m in ipairs(majors) do
    for _, file in ipairs(m.files) do
      assertTrue(seen[file] == nil,
        "file basename '" .. file .. "' is claimed by both " .. tostring(seen[file]) ..
        " and " .. m.major .. " — the changelog check cannot tell them apart")
      seen[file] = m.major
    end
  end
end)

test("versioning: the changelog accounts for the version every file is at", function()
  local changelog = readFile("CHANGELOG.md")
  -- Every miss is collected before failing. Asserting inside the loop would abort on the first
  -- missing entry and leave the rest unchecked — which is exactly how this test's own first run
  -- reported one gap while hiding a second.
  local missing = {}
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib and type(lib.MODULES) == "table" then
      for name, minor in pairs(lib.MODULES) do
        -- Loose about wording, strict about the pair: any line may carry it, but the file's name and
        -- its current number must both appear. This is what fails when someone bumps a minor and
        -- forgets the entry, or writes an entry for a bump they did not make.
        local needle = ("%s minor %d"):format(name, minor)
        if not changelog:find(needle, 1, true) then missing[#missing + 1] = needle end
      end
    end
  end
  table.sort(missing)
  assertEqual(table.concat(missing, ", "), "",
    "CHANGELOG.md is missing these — a bump and its changelog entry must move together")
end)

-- docs/releasing.md step 2 names every payload file's minor constant, by its exact name, so a
-- releaser bumps the right local. It is a hand-typed list, and it drifted: v1.127.0 added the
-- three Recipes files and the list never named them, while its "one hundred and seven" stayed
-- behind at 107 of 110 (`LKA-9`, `LK-54` of docs/audits/2026-12-08/). So the list is held to the
-- manifest both ways, and each constant it names is held to the file's own source.
-- red under: the v1.128.0 docs/releasing.md, which names no `Recipes.lua`, `RecipesForever.lua`
-- or `GatherNodes.lua`.
test("versioning: releasing.md step 2 names every payload file's minor constant, and only those", function()
  local doc = readFile("docs/releasing.md")
  local a = doc:find("2. **Bump the minor of every file you changed**", 1, true)
  local b = a and doc:find("3. **A new module is also a new row", a, true)
  assertTrue(a ~= nil and b ~= nil, "docs/releasing.md has lost its step 2 or step 3 heading")
  local step = doc:sub(a, b - 1)
  local named = {}
  for const, file in step:gmatch("`([%w_]*MINOR)`%s+in%s+`([%w]+)%.lua`") do named[file] = const end
  local missing, extra, wrong = {}, {}, {}
  local declared = {}
  for _, m in ipairs(majors) do
    for _, file in ipairs(m.files) do
      declared[file] = true
      local const = named[file]
      if not const then
        missing[#missing + 1] = file
      else
        local src = readFile("LibKa0s/" .. file .. ".lua")
        local defined = src:find("\nlocal " .. const .. " = %d")
          or src:find("\nlocal MAJOR, " .. const .. " = ")
        if not defined then wrong[#wrong + 1] = const .. " in " .. file .. ".lua" end
      end
    end
  end
  for file in pairs(named) do
    if not declared[file] then extra[#extra + 1] = file end
  end
  table.sort(missing); table.sort(extra); table.sort(wrong)
  assertEqual(table.concat(missing, ", "), "",
    "docs/releasing.md step 2 does not name these tests/majors.lua files")
  assertEqual(table.concat(extra, ", "), "",
    "docs/releasing.md step 2 names these files, which no tests/majors.lua row lists")
  assertEqual(table.concat(wrong, ", "), "",
    "docs/releasing.md step 2 names a constant these files do not declare")
end)

test("versioning: every paired secondary file records which primary it attached to", function()
  -- The pairing guard's own state. Asserted because a secondary silently attached to a primary from
  -- a different vendored copy is the failure the single-major layout is supposed to make impossible,
  -- and the two-copy simulations in tests/test_perf_isolation.lua depend on these fields being
  -- maintained.
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib then
      for _, p in ipairs(m.paired or {}) do
        assertEqual(lib[p.probeField], lib.MINOR,
          m.major .. ": " .. p.file .. " was built against the live primary")
        assertEqual(lib[p.minorField], lib.MODULES[p.file],
          m.major .. ": " .. p.file .. " reports its own version consistently")
      end
    end
  end
end)

--- The `docs/api/` folder for a major: `LibKa0s-Options-1.0` keeps its documents under
--- `docs/api/Options/`. Derived rather than declared, so a new major needs no second table.
local function apiFolder(major)
  return (tostring(major):gsub("^LibKa0s%-", ""):gsub("%-%d+%.%d+$", ""))
end

--- The version key of a major's current document: every file's minor, joined with `.` in load
--- order — which is `m.files`, which is `LibKa0s.xml` order, which is what `docs/releasing.md`
--- step 5 means by "the minors joined in load order exactly as `lib.MODULES` reports them".
--- Iterating `m.files` rather than `pairs(lib.MODULES)` is deliberate: `pairs` has no order, and a
--- gate whose expected path depends on hash iteration is a gate that fails on someone else's Lua.
local function versionKey(m, lib)
  local parts = {}
  for _, file in ipairs(m.files) do parts[#parts + 1] = tostring(lib.MODULES[file]) end
  return table.concat(parts, ".")
end

test("versioning: every major's live version has its API document on disk", function()
  -- docs/releasing.md said `test_versioning.lua` struck the same bargain for the library's minors
  -- that `test_kitsync.lua` strikes for the kit revision. It did not: this suite checked
  -- CHANGELOG.md and nothing else, so step 5's "a minor bump is not released until its document
  -- exists" was a rule nothing enforced, in the one repo that is the reference implementation for
  -- these gates. The sentence is now true rather than deleted, because the risk it describes is
  -- real — docs/api/ is the source of truth for every public contract, adopters run different
  -- versions at once, and a bumped minor with no document leaves whoever adopted it reading the
  -- previous version's promises.
  --
  -- Every miss is collected before failing, for the same reason the changelog case collects: a
  -- release that moved four majors should be told about all four documents, not the first.
  local missing = {}
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib and type(lib.MODULES) == "table" then
      local path = ("docs/api/%s/version-%s-docs.md"):format(apiFolder(m.major), versionKey(m, lib))
      local f = io.open(path, "r")
      if f then f:close() else missing[#missing + 1] = m.major .. " -> " .. path end
    end
  end
  table.sort(missing)
  assertEqual(table.concat(missing, ", "), "",
    "a minor bump is not released until its API document exists (docs/releasing.md step 5); "
    .. "copy the current document to the new version key and index it in docs/api/README.md")
end)

-- docs/adoption-prompt.md is the brief a session reads when it adopts LibKa0s in an addon. Its
-- "what is new" layer was written per release and nothing checked it, so it stopped at v1.78.0
-- while thirteen majors shipped after it (`ISS-LK130`, LibKa0s#130; `LKA-17` of
-- Ka0sAddonsCommonTasks docs/2026-12-08-COLLECTION_SWEEP/). It now carries one index row per
-- registered major, between two HTML comment markers so these cases parse the table and not its
-- wording, and the three cases below hold that table to tests/majors.lua: every major has a row and
-- every row is a major, each row links its major's api folder (never a version file, so a minor
-- bump never forces a prompt edit), and each row's Since is a release this changelog heads.
-- red under: the v1.128.0 docs/adoption-prompt.md, which has no majors index.
local function adoptionIndexRows()
  local doc = readFile("docs/adoption-prompt.md"):gsub("\r\n", "\n")
  local a = doc:find("<!-- majors-index:start -->", 1, true)
  local b = a and doc:find("<!-- majors-index:end -->", a, true)
  assertTrue(a ~= nil and b ~= nil,
    "docs/adoption-prompt.md has lost its `<!-- majors-index:start -->` / `:end -->` markers")
  local rows = {}
  for line in doc:sub(a, b - 1):gmatch("[^\n]+") do
    local major = line:match("^|%s*`(LibKa0s%-[%w]+%-1%.0)`%s*|")
    if major then
      local cells = {}
      for cell in line:gmatch("|([^|]*)") do cells[#cells + 1] = cell:match("^%s*(.-)%s*$") end
      rows[#rows + 1] = { major = major, since = cells[2], contract = cells[3] }
    end
  end
  return rows
end

test("versioning: the adoption prompt's majors index names every registered major", function()
  local indexed, missing, extra, twice = {}, {}, {}, {}
  for _, row in ipairs(adoptionIndexRows()) do
    if indexed[row.major] then twice[#twice + 1] = row.major end
    indexed[row.major] = true
  end
  local registered = {}
  for _, m in ipairs(majors) do
    registered[m.major] = true
    if not indexed[m.major] then missing[#missing + 1] = m.major end
  end
  for major in pairs(indexed) do
    if not registered[major] then extra[#extra + 1] = major end
  end
  table.sort(missing); table.sort(extra); table.sort(twice)
  assertEqual(table.concat(missing, ", "), "",
    "docs/adoption-prompt.md's majors index has no row for these tests/majors.lua majors "
    .. "(docs/releasing.md step 3: a new major is a new index row)")
  assertEqual(table.concat(extra, ", "), "",
    "docs/adoption-prompt.md's majors index has rows for majors tests/majors.lua does not register")
  assertEqual(table.concat(twice, ", "), "",
    "docs/adoption-prompt.md's majors index lists these majors twice")
end)

test("versioning: every adoption-prompt index row links its major's api folder", function()
  local wrong = {}
  local byMajor = {}
  for _, m in ipairs(majors) do byMajor[m.major] = m end
  for _, row in ipairs(adoptionIndexRows()) do
    local folder = apiFolder(row.major)
    local want = ("[`api/%s/`](api/%s/)"):format(folder, folder)
    local m, lib = byMajor[row.major], libFor(row.major)
    if row.contract ~= want then
      wrong[#wrong + 1] = row.major .. " links " .. tostring(row.contract) .. ", want " .. want
    elseif m and lib and type(lib.MODULES) == "table" then
      -- The folder is real when the live version's document is in it.
      local path = ("docs/api/%s/version-%s-docs.md"):format(folder, versionKey(m, lib))
      local f = io.open(path, "r")
      if f then f:close() else wrong[#wrong + 1] = row.major .. ": " .. path .. " is not on disk" end
    end
  end
  table.sort(wrong)
  assertEqual(table.concat(wrong, "\n          "), "",
    "an index row's Contract cell links the api folder, never a version file, which goes stale "
    .. "at the major's next minor")
end)

test("versioning: every adoption-prompt index row's Since is a release the changelog heads", function()
  local changelog = readFile("CHANGELOG.md")
  local wrong = {}
  for _, row in ipairs(adoptionIndexRows()) do
    local since = tostring(row.since)
    if not since:match("^v%d+%.%d+%.%d+$") then
      wrong[#wrong + 1] = row.major .. ": Since `" .. since .. "` is not a vX.Y.Z tag"
    elseif not changelog:find("\n## " .. since .. " — ", 1, true) then
      wrong[#wrong + 1] = row.major .. ": Since " .. since .. " heads no CHANGELOG.md block"
    end
  end
  table.sort(wrong)
  assertEqual(table.concat(wrong, "\n          "), "",
    "an index row's Since is the release that first shipped the major, as CHANGELOG.md heads it")
end)

test("versioning: every major's published member manifest matches its live surface", function()
  -- docs/api/ is the source of truth for every public contract, and until now it said so only in
  -- prose. Nine addons hand-write a degradation stub of a LibKa0s surface, and the only way a stub
  -- author could answer "what am I obliged to carry?" was to read the library's source — which is
  -- how AbsorbTracker's stub came to omit SetRenderer with every suite in that repo green.
  -- `docs/api/<Major>/members-<versionKey>.json` is that answer as data, generated from the live
  -- surface rather than transcribed from it, and this case is what keeps it true.
  --
  -- It regenerates and compares, exactly as the standing check on docs/test-cases.md does. That
  -- means a bug in the renderer is invisible here — both sides come from one function — and the
  -- thing it actually catches is the one that has happened: a member added or removed and the
  -- published list left behind. Byte comparison, CR-normalized on both sides, because the file is
  -- pinned CRLF by .gitattributes and the renderer emits LF.
  local render = dofile("tools/gen-api-members.lua")
  local problems = {}
  for _, m in ipairs(majors) do
    local lib = libFor(m.major)
    if lib and type(lib.MODULES) == "table" then
      local path = ("docs/api/%s/members-%s.json"):format(apiFolder(m.major), versionKey(m, lib))
      local f = io.open(path, "rb")
      if not f then
        problems[#problems + 1] = m.major .. " -> " .. path .. " is not on disk"
      else
        local onDisk = f:read("*a"):gsub("\r\n", "\n")
        f:close()
        if onDisk ~= render.manifest(m, lib) then
          problems[#problems + 1] = m.major .. " -> " .. path .. " no longer matches the live surface"
        end
      end
    end
  end
  table.sort(problems)
  assertEqual(table.concat(problems, ", "), "",
    "regenerate with `lua tools/gen-api-members.lua` and commit the result; a published member "
    .. "list that has fallen behind the surface is what a stub author copies")
end)

test("versioning: a dated changelog heading moves releasing.md's two version pointers with it", function()
  -- docs/releasing.md step 7 moves two hand-maintained pointers before the tag: the repo semver in
  -- its table and the consumer provenance template under "Re-vendoring consumers". Nothing read
  -- either, which is how the template sat at v1.4.0 through the v1.5.0 release. A heading that still
  -- reads "unreleased" is work in progress and owes nothing yet; a dated one is a release, and from
  -- then on both pointers must name it.
  local changelog = readFile("CHANGELOG.md")
  local version, rest = changelog:match("\n## v(%d+%.%d+%.%d+) — ([^\r\n]*)")
  assertTrue(version ~= nil, "CHANGELOG.md has no '## vX.Y.Z — ' heading")
  if rest:find("unreleased", 1, true) then return end
  local releasing = readFile("docs/releasing.md")
  local semver = releasing:match("| Repo semver %(`v(%d+%.%d+%.%d+)`%)")
  local template = releasing:match("> Bundles %[LibKa0s%]%(https://github%.com/tusharsaxena/LibKa0s%) v(%d+%.%d+%.%d+) %(MIT%)%.")
  assertEqual(semver, version, "docs/releasing.md's Repo semver row must name the newest dated release")
  assertEqual(template, version, "docs/releasing.md's provenance template must name the newest dated release")
end)
