-- tests/test_perf_core.lua — buckets, JSON encoding, record assembly, persistence, reporting.

local T = _G.LK_TEST
local lib = T.lib
local test, assertEqual = T.test, T.assertEqual

test("lib: registers under its major with a schema and a default ring", function()
  assertEqual(lib.MAJOR, "LibKa0s-Perf-1.0", "major")
  assertEqual(lib.SCHEMA, 2, "schema")
  assertEqual(lib.DEFAULT_RING, 10, "default ring")
end)

local Fixture = dofile("tests/fixture.lua")

--- A throwaway latch. Since Perf minor 12 the probe reaches the host's inert state through
--- LibKa0s-Lifecycle-1.0 rather than through a `suspend`/`resume` pair on its own descriptor, so
--- every descriptor below carries one of these where it used to carry two closures.
local function latch()
  return T.lifecycle:New{ name = "X", standDown = function() end, standUp = function() end }
end

test("lib: New requires a name, an sv global and a lifecycle latch", function()
  -- Each arm asserts the library's own words, not merely that something raised. `New` goes on to
  -- use every one of these fields, so a descriptor short of one raises again further down whether
  -- or not the guard is there — the `name` arm most of all. A bare assertFalse therefore passes on
  -- the strength of that later raise, and would keep passing if the guard were deleted, which is no
  -- gate at all. The adjacent bucket-key case already asserts on the message; these now match it.
  -- The `lifecycle` arm is not a formality either: an instance with no latch has no way to make
  -- the host inert, so Experiment B would measure a fully live addon and report a delta of about
  -- zero — a wrong answer that looks exactly like a good one.
  local function missing(field, wanted, descriptor)
    local ok, err = pcall(function() lib:New(descriptor) end)
    T.assertFalse(ok, "missing " .. field .. " must error")
    local want = ("LibKa0s-Perf: descriptor.%s must be a %s"):format(field, wanted)
    T.assertTrue(tostring(err):find(want, 1, true) ~= nil,
      "missing " .. field .. " must be refused as \"" .. want .. "\", got: " .. tostring(err))
  end
  missing("name",      "string", { sv = "X", lifecycle = latch() })
  missing("sv",        "string", { name = "X", lifecycle = latch() })
  missing("lifecycle", "table",  { name = "X", sv = "XDB" })
end)

test("lib: New rejects a bucket entry with no key, in the library's own words", function()
  -- Without this the loop raised a raw "table index is nil" from inside Perf.lua, which names
  -- neither the descriptor nor the offending entry.
  local function withBuckets(buckets)
    return function()
      lib:New({ name = "X", sv = "XDB", buckets = buckets,
        lifecycle = latch() })
    end
  end
  local ok, err = pcall(withBuckets({ { within = "outer" } }))
  T.assertFalse(ok, "a bucket with no key must error")
  T.assertTrue(tostring(err):find("descriptor.buckets[1].key must be a string", 1, true) ~= nil,
    "framed like every other descriptor error, got: " .. tostring(err))
  T.assertFalse(pcall(withBuckets({ {} })), "and a bare entry must not vanish silently")
  T.assertFalse(pcall(withBuckets({ "outer" })), "nor must a bare string")
end)

test("lib: a ring of zero is clamped to one, not left to empty itself", function()
  -- ring = 0 trimmed the record away on the very Save that wrote it, while `finish` still announced
  -- the capture as saved.
  local p = Fixture.new({ ring = 0 })
  assertEqual(p.ringMax, 1, "clamped")
  p.Save(p.BuildRecord("kept"))
  assertEqual(#_G.TestHostPerfDB.runs, 1, "the record survives its own Save")
  assertEqual(_G.TestHostPerfDB.runs[1].label, "kept", "and it is the one just written")
end)

test("lib: a negative ring is clamped too", function()
  assertEqual(Fixture.new({ ring = -5 }).ringMax, 1)
end)

test("lib: two instances share no state", function()
  local a = Fixture.new({ name = "HostA", sv = "HostAPerfDB" })
  local b = Fixture.new({ name = "HostB", sv = "HostBPerfDB" })
  a.Note("outer", 5)
  assertEqual(a.__buckets().outer.calls, 1, "A recorded")
  assertEqual(b.__buckets().outer, nil, "B untouched")
end)

test("lib: bucket order and nesting come from the descriptor", function()
  local p = Fixture.new()
  assertEqual(p.BUCKET_ORDER[1], "outer", "first bucket")
  assertEqual(p.BUCKET_ORDER[2], "inner", "second bucket")
  assertEqual(p.BUCKET_WITHIN.inner, "outer", "declared nesting")
  assertEqual(p.BUCKET_WITHIN.outer, nil, "top-level bucket has no parent")
end)

test("lib: the capture gate starts off", function()
  local p = Fixture.new()
  T.assertFalse(p.on, "on")
  T.assertFalse(p.run, "run")
  T.assertFalse(p.suspended, "suspended")
end)

-- ── bucket accounting ───────────────────────────────────────────────────────────────────────

test("lib: Note accumulates calls, total and max", function()
  local p = Fixture.new()
  p.Note("outer", 2)
  p.Note("outer", 5)
  p.Note("outer", 1)
  local b = p.__buckets().outer
  assertEqual(b.calls, 3, "calls")
  assertEqual(b.totalMs, 8, "totalMs")
  assertEqual(b.maxMs, 5, "maxMs is the peak, not the last")
end)

test("lib: Note tracks unrelated buckets independently", function()
  local p = Fixture.new()
  p.Note("outer", 2)
  p.Note("inner", 7)
  assertEqual(p.__buckets().outer.calls, 1, "outer")
  assertEqual(p.__buckets().inner.totalMs, 7, "inner")
end)

test("lib: Note takes the observed parent, and defaults to claiming nothing", function()
  -- performance-§3. The third argument is what makes a declared `within` verifiable, and omitting
  -- it must leave the record saying nothing was observed rather than echoing the declaration back
  -- as though the capture had confirmed it.
  local p = Fixture.new()
  p.Note("inner", 1)
  assertEqual(p.__buckets().inner.observedWithin, nil,
    "no parent supplied, so nothing is observed — the descriptor's claim stays a claim")
  p.Note("inner", 1, "outer")
  assertEqual(p.__buckets().inner.observedWithin, "outer", "supplied, so observed")
end)

test("lib: two different observed parents for one bucket are flagged, not overwritten", function()
  -- Keeping the last one would report whichever call site happened to run last as though it were
  -- the only one — the same class of silent false claim the observed field exists to end.
  local p = Fixture.new()
  p.Note("inner", 1, "outer")
  p.Note("inner", 1, "outer")
  T.assertTrue(p.__buckets().inner.observedMixed == nil, "the same parent twice is not a conflict")
  p.Note("inner", 1, "elsewhere")
  T.assertTrue(p.__buckets().inner.observedMixed == true, "two parents is a fact about the call sites")
  assertEqual(p.__buckets().inner.observedWithin, "outer", "and the first observation still stands")
end)

test("lib: Note with no key names the caller instead of raising a table-index error", function()
  local p = Fixture.new()
  local ok, err = pcall(p.Note, nil, 5)
  T.assertFalse(ok, "a keyless Note must error")
  T.assertTrue(tostring(err):find("Perf.Note requires a bucket key", 1, true) ~= nil,
    "framed in the library's own words, got: " .. tostring(err))
end)

test("lib: Reset clears every bucket and both fps arms", function()
  local p = Fixture.new()
  p.Note("outer", 2)
  p.__fpsArms().active.frames = 99
  p.Reset()
  assertEqual(next(p.__buckets()), nil, "buckets emptied")
  assertEqual(p.__fpsArms().active.frames, 0, "active arm zeroed")
  assertEqual(p.__fpsArms().suspended.frames, 0, "suspended arm zeroed")
end)

-- ── the Open/Close bracket ──────────────────────────────────────────────────────────────────

test("lib: Open records nothing while the probe is off", function()
  -- The whole contract of an idle probe. Open takes no reading, opens no slot, and the matching
  -- Close then has nothing to find — so an idle bracket cannot invent a bucket.
  local p = Fixture.new()
  T.assertFalse(p.on, "the gate starts off")
  p.Open("outer")
  p.Close("outer")
  assertEqual(next(p.__buckets()), nil, "no bucket was created")
end)

test("lib: Close with no matching open slot is a silent no-op", function()
  -- This is what lets a multi-exit function write one unconditional P.Close per exit. It must not
  -- raise, and it must not invent a bucket out of a bracket nobody opened.
  local p = Fixture.new()
  p.on = true
  p.Close("outer")
  assertEqual(next(p.__buckets()), nil, "no bucket was created")
end)

test("lib: Open with no key names the caller instead of raising a table-index error", function()
  local p = Fixture.new()
  p.on = true
  local ok, err = pcall(p.Open)
  T.assertFalse(ok, "a keyless Open must error")
  T.assertTrue(tostring(err):find("Perf.Open requires a bucket key", 1, true) ~= nil,
    "framed in the library's own words, got: " .. tostring(err))
end)

test("lib: a real bracket records its elapsed ms to the named bucket", function()
  local p = Fixture.new()
  p.on = true
  T.mocks.__profileMs = 100
  p.Open("outer")
  T.mocks.__profileMs = 112.5
  p.Close("outer")
  local b = p.__buckets().outer
  assertEqual(b.calls, 1, "calls")
  assertEqual(b.totalMs, 12.5, "the elapsed span, not the clock reading")
  assertEqual(p.__buckets().inner, nil, "and only the bucket it was handed")
end)

test("lib: Open/Close feed the same buckets P.Note does", function()
  -- The key set is untouched by the pair, which is what keeps a host's declared-bucket test honest
  -- when it converts some call sites to brackets and leaves others on Note.
  local p = Fixture.new()
  p.Note("outer", 5)
  p.on = true
  T.mocks.__profileMs = 0
  p.Open("outer")
  T.mocks.__profileMs = 3
  p.Close("outer")
  local b = p.__buckets().outer
  assertEqual(b.calls, 2, "one bucket, both spellings")
  assertEqual(b.totalMs, 8, "totalMs")
  assertEqual(b.maxMs, 5, "maxMs is still the peak")
end)

test("lib: a bracket opened inside another records the enclosing key as its observed parent",
function()
  -- The whole reason Open takes a key: a slot with no identity cannot name a parent for the
  -- bracket opened inside it, so containment stayed unknowable from the pair.
  local p = Fixture.new()
  p.on = true
  T.mocks.__profileMs = 0
  p.Open("outer")
  T.mocks.__profileMs = 1
  p.Open("inner")
  T.mocks.__profileMs = 3
  p.Close("inner")
  T.mocks.__profileMs = 10
  p.Close("outer")
  assertEqual(p.__buckets().inner.observedWithin, "outer", "inner ran inside outer, and was seen to")
  assertEqual(p.__buckets().outer.observedWithin, nil, "the outermost bracket has no parent")
end)

test("lib: an exit that forgot its Close is discarded, not credited with a later bracket's time",
function()
  -- Crediting the leaked slot at whatever stop time it eventually reached would put a fabricated
  -- number in the report, which is worse than the missing one.
  local p = Fixture.new()
  p.on = true
  T.mocks.__profileMs = 0
  p.Open("outer")
  p.Open("inner")          -- and the exit forgot P.Close("inner")
  T.mocks.__profileMs = 50
  p.Close("outer")
  assertEqual(p.__buckets().inner, nil, "the leaked bracket records nothing")
  assertEqual(p.__buckets().outer.totalMs, 50, "and its parent is unaffected")
end)

test("lib: a leaked Open in window A does not parent a bracket in window B", function()
  -- A host error between Open and Close leaves the slot open. Before Perf minor 13 only Reset
  -- (from Start) dropped the depth, so every nested Close for the rest of the run named the leaked
  -- key as its observed parent, even in a later window. The window edges now reset it.
  local p = Fixture.new()
  local function tick(combat)
    T.mocks.__inCombat = combat
    p.__sampler():__fire("OnUpdate", 0.5)
  end
  p.Start("leak")
  p.Measure("a")
  tick(true)                 -- window A opens
  T.mocks.__profileMs = 0
  p.Open("leaked")           -- and the host raised before its Close
  tick(false)                -- window A closes
  p.Measure("b")
  tick(true)                 -- window B opens
  p.Open("inner")
  T.mocks.__profileMs = 2
  p.Close("inner")
  tick(false)
  assertEqual(p.__buckets().inner.observedWithin, nil,
    "the leaked window-A slot must not be named as window B's parent")
  p.Stop()
  if p.suspended then p.Resume() end
end)

-- ── JSON encoding ───────────────────────────────────────────────────────────────────────────

test("lib: EncodeJSON emits object keys in sorted order", function()
  -- Sorted output is what makes two captures diffable; pairs() order is unspecified.
  assertEqual(lib.EncodeJSON({ b = 1, a = 2, c = 3 }), '{"a":2,"b":1,"c":3}')
end)

test("lib: EncodeJSON renders integral numbers without a decimal point", function()
  assertEqual(lib.EncodeJSON({ n = 42 }), '{"n":42}')
end)

test("lib: EncodeJSON renders fractional numbers to four places", function()
  assertEqual(lib.EncodeJSON({ n = 1.5 }), '{"n":1.5000}')
end)

test("lib: EncodeJSON escapes quotes, backslashes and control characters", function()
  assertEqual(lib.EncodeJSON('a"b\\c\nd'), '"a\\"b\\\\c\\nd"')
end)

test("lib: EncodeJSON emits arrays for sequence tables", function()
  assertEqual(lib.EncodeJSON({ 1, 2, 3 }), "[1,2,3]")
end)

test("lib: EncodeJSON emits an empty table as an object", function()
  assertEqual(lib.EncodeJSON({}), "{}")
end)

test("lib: EncodeJSON coerces non-finite numbers rather than emitting invalid JSON", function()
  -- inf/NaN have no JSON representation; emitting them raw would produce a file no parser reads.
  assertEqual(lib.EncodeJSON({ n = math.huge }), '{"n":0}')
end)

test("lib: EncodeJSON encodes a whole record, not just its buckets", function()
  -- `dump` encodes BuildRecord()'s output, so that is what has to survive the encoder — nested
  -- arms, a context table and all. Encoding the bucket table alone exercised none of it.
  local p = Fixture.new()
  p.Start("json run")
  p.Note("outer", 1.25)
  local arms = p.__fpsArms()
  arms.active.seconds, arms.active.frames = 10, 800
  arms.suspended.seconds, arms.suspended.frames = 10, 1000
  local json = lib.EncodeJSON(p.BuildRecord("json run"))
  for _, key in ipairs({ "schema", "addon", "source", "version", "interface", "timestamp",
                         "label", "buckets", "fps", "context" }) do
    T.assertTrue(json:find('"' .. key .. '":', 1, true) ~= nil, "record carries " .. key)
  end
  T.assertTrue(json:find('"outer":{"calls":1', 1, true) ~= nil, "with the bucket inside it")
  T.assertTrue(json:find('"deltaMsPerFrame":2.5000', 1, true) ~= nil, "and the computed delta")
  p.Stop()
end)

-- ── record assembly ─────────────────────────────────────────────────────────────────────────

test("lib: BuildRecord carries schema, source and label", function()
  local p = Fixture.new()
  local r = p.BuildRecord("dummy run")
  assertEqual(r.schema, p.SCHEMA, "schema")
  assertEqual(r.source, "ingame", "source")
  assertEqual(r.label, "dummy run", "label")
end)

test("lib: BuildRecord derives avgFps and msPerFrame from the arms", function()
  local p = Fixture.new()
  local a = p.__fpsArms().active
  a.seconds, a.frames = 10, 800
  local r = p.BuildRecord()
  assertEqual(r.fps.active.avgFps, 80, "800 frames over 10s is 80 fps")
  assertEqual(r.fps.active.msPerFrame, 12.5, "and 12.5 ms per frame")
end)

test("lib: BuildRecord reports zero delta when only one arm was sampled", function()
  -- With no B arm, suspended.msPerFrame is 0 and a naive subtraction would report the ENTIRE
  -- frame time as the addon's cost — a number that reads as a catastrophic finding.
  local p = Fixture.new()
  local a = p.__fpsArms().active
  a.seconds, a.frames = 10, 800
  assertEqual(p.BuildRecord().fps.deltaMsPerFrame, 0, "no delta without both arms")
end)

test("lib: BuildRecord computes the delta when both arms were sampled", function()
  local p = Fixture.new()
  local arms = p.__fpsArms()
  arms.active.seconds, arms.active.frames = 10, 800        -- 12.5 ms/frame
  arms.suspended.seconds, arms.suspended.frames = 10, 1000 -- 10.0 ms/frame
  assertEqual(p.BuildRecord().fps.deltaMsPerFrame, 2.5, "active costs 2.5 ms/frame more")
end)

test("lib: BuildRecord snapshots buckets rather than aliasing them", function()
  local p = Fixture.new()
  p.Note("outer", 3)
  local r = p.BuildRecord()
  p.Note("outer", 3)
  assertEqual(r.buckets.outer.calls, 1, "the record is a snapshot, not a live view")
end)

test("lib: a record names the addon that produced it", function()
  local p = Fixture.new()
  local r = p.BuildRecord("cap")
  assertEqual(r.addon, "TestHost", "addon")
  assertEqual(r.schema, 2, "schema")
  assertEqual(r.version, "1.2.3", "host version")
end)

test("lib: a nested bucket carries its parent into the record", function()
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1)
  local r = p.BuildRecord("cap")
  assertEqual(r.buckets.inner.within, "outer", "declared nesting travels with the record")
  assertEqual(r.buckets.outer.within, nil, "a top-level bucket carries none")
end)

-- ── a `within` never dangles (issue #12) ──────────────────────────────────────────────────────
--
-- Buckets are created lazily, on the first Note, so a declared parent that recorded no calls used
-- to be absent from the record while its child's `within` named it. In-process readers fell back to
-- the live descriptor; a reader of dump.json had nothing to fall back to. Every ancestor a recorded
-- bucket names is now emitted, with zero counts when it never fired.

local function nestedHost()
  return Fixture.new({ buckets = {
    { key = "appearance" },
    { key = "visibility", within = "appearance" },
    { key = "repaint", within = "visibility" },
    { key = "idle" },
  } })
end

test("lib: a declared parent that never fired is emitted with zero counts when its child fired", function()
  -- red under: BuildRecord emitting only the buckets Note created
  local p = nestedHost()
  p.Note("visibility", 2)
  local r = p.BuildRecord("cap")
  T.assertTrue(r.buckets.appearance ~= nil, "the parent the child names is in the record")
  assertEqual(r.buckets.appearance.calls, 0, "with zero calls")
  assertEqual(r.buckets.appearance.totalMs, 0, "zero total")
  assertEqual(r.buckets.appearance.maxMs, 0, "and zero max")
  assertEqual(r.buckets.appearance.within, nil, "a top-level parent carries no within")
  assertEqual(r.buckets.appearance.observedWithin, nil, "and claims no observation")
  assertEqual(r.buckets.visibility.within, "appearance", "the child still names it")
end)

test("lib: every ancestor of a fired leaf is emitted, and an unrelated idle bucket is not", function()
  -- red under: BuildRecord emitting only the buckets Note created
  local p = nestedHost()
  p.Note("repaint", 1)
  local r = p.BuildRecord("cap")
  assertEqual(r.buckets.visibility.calls, 0, "the middle of the chain")
  assertEqual(r.buckets.visibility.within, "appearance", "carrying its own declared parent")
  assertEqual(r.buckets.appearance.calls, 0, "and the top")
  assertEqual(r.buckets.idle, nil, "a declared bucket with no fired descendant stays absent")
  for key, b in pairs(r.buckets) do
    if b.within then
      T.assertTrue(r.buckets[b.within] ~= nil, key .. "'s within names a key in the record")
    end
  end
end)

test("lib: the zero-count parent travels into the JSON and prints as a zero row", function()
  -- red under: BuildRecord emitting only the buckets Note created
  local p = nestedHost()
  p.Note("visibility", 2)
  local r = p.BuildRecord("cap")
  T.assertTrue(lib.EncodeJSON(r):find('"appearance":{"calls":0,"maxMs":0,"totalMs":0}', 1, true)
    ~= nil, "the parent key is in the encoded record")
  local lines = table.concat(p.FormatReport(r), "\n")
  T.assertTrue(lines:find("\nappearance%s+0%s") ~= nil, "a zero row for the parent")
  T.assertTrue(lines:find("\n  visibility", 1, true) ~= nil, "with the child indented under it")
end)

test("lib: a record stamps the host's interface version and the capture time", function()
  -- Both are read off the client through existence-checked accessors, so both have a degraded path
  -- that nothing was pinning: an `interface` silently stuck at 0 makes every archived capture
  -- unattributable to a game build.
  local p = Fixture.new()
  local r = p.BuildRecord("cap")
  local _, _, _, interface = T.mocks.GetBuildInfo()   -- the active client profile's
  assertEqual(r.interface, interface, "from the host's own TOC metadata")
  T.assertTrue(type(r.timestamp) == "number" and r.timestamp > 0, "epoch seconds")
end)

test("lib: the record's context names the character's class", function()
  local p = Fixture.new()
  p.Start("ctx")
  local r = p.BuildRecord("ctx")
  assertEqual(r.context.class, "Death Knight", "UnitClass's localized name, not the token")
  assertEqual(r.context.character, "Testchar", "and the rest of the snapshot travels with it")
  p.Stop()
end)

test("lib: a canceled run takes its context stamp with it", function()
  -- Cancel cleared run, armed, recording and label and reset the counters, but left P.context
  -- standing — so a `perf report` after a cancel printed empty buckets wearing the discarded run's
  -- character, realm and zone: a record that reads like a capture of somewhere nobody measured.
  local p = Fixture.new()
  p.Start("doomed")
  T.assertTrue(p.context ~= nil, "a started run stamps its context")
  p.Cancel()
  assertEqual(p.context, nil, "and canceling discards it with everything else")
  local r = p.BuildRecord()
  assertEqual(r.context, nil, "so a report built after the cancel carries no stamp")
end)

test("lib: a record built before Start has no context at all", function()
  -- `report` and `dump` are reachable on a fresh instance, and the context is only snapshotted by
  -- Start() — so the key is genuinely absent rather than an empty table. Documented as optional in
  -- docs/record-schema.md; pinned here so it cannot quietly become an error instead.
  local p = Fixture.new()
  local r = p.BuildRecord("no run yet")
  assertEqual(r.context, nil, "absent, not empty")
  T.assertTrue(lib.EncodeJSON(r):find('"context"', 1, true) == nil, "and absent from the JSON")
  local lines = table.concat(p.FormatReport(r), "\n")
  assertEqual(lines:find("who:", 1, true), nil, "the report simply prints no context lines")
  T.assertTrue(lines:find("capture:", 1, true) ~= nil, "and everything else still renders")
end)

test("lib: a Note key the descriptor never declared still lands in the record", function()
  -- Membership in descriptor.buckets controls PRESENTATION only. A bracket added in a hurry, or one
  -- in a code path the descriptor's author forgot, must never silently drop its measurement.
  local p = Fixture.new()
  p.Note("undeclared", 3)
  p.Note("outer", 1)
  local r = p.BuildRecord("cap")
  assertEqual(r.buckets.undeclared.calls, 1, "recorded")
  assertEqual(r.buckets.undeclared.totalMs, 3, "with its total")
  local lines = table.concat(p.FormatReport(r), "\n")
  assertEqual(lines:find("undeclared", 1, true), nil, "but it is not in the report")
  T.assertTrue(lines:find("outer", 1, true) ~= nil, "which still prints the declared ones")
end)

-- ── the SavedVariables ring ─────────────────────────────────────────────────────────────────

test("lib: Save creates the perf global and appends the run", function()
  local p = Fixture.new()
  p.Save(p.BuildRecord("first"))
  local db = _G.TestHostPerfDB
  assertEqual(type(db), "table", "global created")
  assertEqual(#db.runs, 1, "one run stored")
  assertEqual(db.runs[1].label, "first", "the run we saved")
end)

test("lib: Save stamps the schema on the store", function()
  local p = Fixture.new()
  p.Save(p.BuildRecord())
  assertEqual(_G.TestHostPerfDB.schema, p.SCHEMA, "store is self-describing")
end)

test("lib: Save trims the ring to ringMax, dropping the oldest", function()
  local p = Fixture.new({ ring = 3 })
  for i = 1, 3 + 3 do p.Save(p.BuildRecord("run" .. i)) end
  local runs = _G.TestHostPerfDB.runs
  assertEqual(#runs, 3, "capped at ringMax")
  assertEqual(runs[1].label, "run4", "oldest three dropped")
  assertEqual(runs[#runs].label, "run" .. 6, "newest kept")
end)

test("lib: Save traces a retention prune to the host log, and only when it prunes", function()
  -- debug-logging-§8: a retention prune is a main flow and MUST be traced. Two consumers found
  -- the ring trimming silently.
  local p, rec = Fixture.new({ ring = 2 })
  p.Save(p.BuildRecord("a")); p.Save(p.BuildRecord("b"))
  for _, line in ipairs(rec.log) do
    T.assertTrue(not line:find("oldest", 1, true), "nothing is traced while the ring is under its cap")
  end
  p.Save(p.BuildRecord("c"))
  local traced
  for _, line in ipairs(rec.log) do
    if line:find("dropped 1 oldest", 1, true) then traced = line end
  end
  T.assertTrue(traced ~= nil, "the prune named how many records it dropped")
  T.assertTrue(traced:find("2", 1, true) ~= nil, "and the cap it pruned to")
end)

test("lib: a ring written under another schema is discarded, not converted", function()
  local p = Fixture.new()
  _G.TestHostPerfDB = { schema = 1, runs = { { schema = 1 }, { schema = 1 } } }
  p.Save(p.BuildRecord("cap"))
  assertEqual(_G.TestHostPerfDB.schema, 2, "stamped with the current schema")
  assertEqual(#_G.TestHostPerfDB.runs, 1, "the v1 records are gone, not migrated")
end)

-- ── report formatting ───────────────────────────────────────────────────────────────────────

test("lib: FormatReport emits its sections in reading order", function()
  -- The report is assembled by three separate section builders, so their order is a call site
  -- rather than the reading order of one body — and every other case here searches the WHOLE
  -- report for a substring, which passes however the sections are shuffled. The order is the
  -- document's argument: the headline FPS delta the harness exists to produce, then the bucket
  -- table that explains it, then the caveat about how to read that table. A nesting warning printed
  -- above the buckets it warns about is advice with nothing yet to apply it to.
  local p = Fixture.new()
  local arms = p.__fpsArms()
  arms.active.seconds, arms.active.frames = 10, 800
  arms.suspended.seconds, arms.suspended.frames = 10, 1000
  p.Note("outer", 4)
  p.Note("inner", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")

  local fps     = lines:find("active:", 1, true)
  local delta   = lines:find("delta:", 1, true)
  local buckets = lines:find("total ms", 1, true)     -- the bucket table's column header
  local nesting = lines:find("do not sum", 1, true)

  T.assertTrue(fps and delta and buckets and nesting, "all four landmarks are present")
  T.assertTrue(fps < delta, "the arms come before the delta between them")
  T.assertTrue(delta < buckets, "the FPS headline comes before the bucket table")
  T.assertTrue(buckets < nesting, "and the nesting caveat comes after the table it qualifies")
end)

test("lib: FormatReport marks an unsampled arm rather than printing zeros", function()
  local p = Fixture.new()
  local lines = table.concat(p.FormatReport(p.BuildRecord()), "\n")
  T.assertTrue(lines:find("(not sampled)", 1, true) ~= nil, "says so explicitly")
end)

test("lib: FormatReport prints both arms and the delta when both ran", function()
  local p = Fixture.new()
  local arms = p.__fpsArms()
  arms.active.seconds, arms.active.frames = 10, 800
  arms.suspended.seconds, arms.suspended.frames = 10, 1000
  local lines = table.concat(p.FormatReport(p.BuildRecord()), "\n")
  T.assertTrue(lines:find("active:", 1, true) ~= nil, "active arm")
  T.assertTrue(lines:find("suspended:", 1, true) ~= nil, "suspended arm")
  T.assertTrue(lines:find("+2.50 ms/frame", 1, true) ~= nil, "signed delta")
end)

test("lib: FormatReport derives ms/s from the active seconds only", function()
  local p = Fixture.new()
  local arms = p.__fpsArms()
  arms.active.seconds, arms.active.frames = 10, 800
  arms.suspended.seconds, arms.suspended.frames = 90, 9000  -- must not dilute the rate
  p.Note("outer", 20)
  local lines = table.concat(p.FormatReport(p.BuildRecord()), "\n")
  T.assertTrue(lines:find("2.000", 1, true) ~= nil, "20ms over 10 active seconds is 2 ms/s")
end)

test("lib: FormatReport warns that buckets nest", function()
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord()), "\n")
  T.assertTrue(lines:find("do not sum", 1, true) ~= nil, "totals must not be added naively")
end)

test("lib: FormatReport omits buckets that never fired", function()
  local p = Fixture.new()
  p.Note("outer", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord()), "\n")
  T.assertTrue(lines:find("outer", 1, true) ~= nil, "fired bucket present")
  assertEqual(lines:find("inner", 1, true), nil, "unfired bucket absent")
end)

test("lib: FormatReport says (no bucket fired) under the header when the record has no bucket",
function()
  -- PF-LK-01: a bare column header with nothing under it read as a paste cut off mid-table (Item
  -- Search 20261210-122253, PremadeGroupsFilterExtension 20261210-121508). The line sits directly
  -- under the header, so the table itself says it is empty.
  local p = Fixture.new()
  local lines = p.FormatReport(p.BuildRecord("cap"))
  local header
  for i, line in ipairs(lines) do
    if line:find("total ms", 1, true) then header = i end
  end
  T.assertTrue(header ~= nil, "the bucket table's header is still printed")
  assertEqual(lines[header + 1], "(no bucket fired)", "and the next line says the table is empty")
end)

test("lib: FormatReport prints no (no bucket fired) line once any bucket fired", function()
  local p = Fixture.new()
  p.Note("outer", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  assertEqual(lines:find("no bucket fired", 1, true), nil, "a table with a row needs no such line")
end)

test("lib: FormatReport indents a nested bucket under its parent", function()
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  T.assertTrue(lines:find("\n  inner", 1, true) ~= nil, "inner is indented two spaces")
  T.assertTrue(lines:find("inner declares itself within outer", 1, true) ~= nil,
    "the nesting is spelled out")
end)

test("lib: a declared parent nobody supplied is reported as declared, NOT as observed", function()
  -- The defect this replaced: AbsorbTracker's descriptor declared two buckets inside a repaintPass
  -- neither ever ran in, and every capture — the archived ones included — printed the containment
  -- as fact because nothing ever checked it.
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  T.assertTrue(lines:find("not observed", 1, true) ~= nil,
    "an unconfirmed declaration must say so")
  assertEqual(lines:find("inner observed inside", 1, true), nil,
    "and must not be stated as observed containment")
end)

test("lib: a supplied parent is reported as observed", function()
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1, "outer")
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  T.assertTrue(lines:find("inner observed inside outer", 1, true) ~= nil, "confirmed by the capture")
  assertEqual(lines:find("not observed", 1, true), nil, "so nothing is left unconfirmed")
end)

test("lib: a parent observed somewhere other than the declared one is reported as the defect it is",
function()
  local p = Fixture.new()
  p.Note("outer", 4)
  p.Note("inner", 1, "somewhereElse")
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  T.assertTrue(lines:find("inner declares itself within outer but was observed inside somewhereElse",
    1, true) ~= nil, "the descriptor and the call site disagree, and the report says which is which")
end)

test("lib: observed containment travels into the record beside the declared value", function()
  local p = Fixture.new()
  p.Note("inner", 1, "outer")
  local r = p.BuildRecord("cap")
  assertEqual(r.buckets.inner.within, "outer", "declared")
  assertEqual(r.buckets.inner.observedWithin, "outer", "and observed")
end)

test("lib: a flat bucket set gets no nesting footer", function()
  local p = Fixture.new({ buckets = { { key = "solo" } } })
  p.Note("solo", 1)
  local lines = table.concat(p.FormatReport(p.BuildRecord("cap")), "\n")
  T.assertTrue(lines:find("do not sum", 1, true) == nil, "nothing nests, so say nothing")
end)

-- ── capture context ─────────────────────────────────────────────────────────────────────────
--
-- A saved record is read weeks later, and "119 fps" means nothing without knowing it was a Blood DK
-- soloing a dummy rather than a healer in a 20-man.

test("lib: Context captures character, spec, zone and group", function()
  local p = Fixture.new()
  local ctx = p.Context()
  assertEqual(ctx.character, "Testchar", "character")
  assertEqual(ctx.realm, "Testrealm", "realm")
  assertEqual(ctx.level, 80, "level")
  -- Forever has neither spec global, and the headless mock offers no namespace either, so the field
  -- keeps its default ("?") there instead of raising. Where the mock provides a reader, bare or
  -- namespaced, the real name is recorded.
  local ns = T.mocks.C_SpecializationInfo
  local provided = T.mocks.GetSpecializationInfo or (ns and ns.GetSpecializationInfo)
  assertEqual(ctx.spec, provided and "Blood" or "?", "spec")
  assertEqual(ctx.zone, "Silvermoon City", "zone")
  assertEqual(ctx.subZone, "Falconwing Square", "sub-zone")
end)

test("lib: Context reports solo when ungrouped", function()
  local p = Fixture.new()
  assertEqual(p.Context().group, "solo")
end)

test("lib: Context takes the namespaced spec reader before the bare global", function()
  -- Env.lua models the shape for C_AddOns: the namespaced rung wherever it exists, the deprecated
  -- global where it does not. The spec reader moved the same way and this file carried only the
  -- global, so on a client that has finished retiring it every saved record would name the spec
  -- "?" -- and a record is read weeks later, by which point nobody can go back and look.
  -- red under: calling the bare GetSpecialization at all while the namespace answers.
  local savedNS   = T.mocks.C_SpecializationInfo
  local savedInfo = T.mocks.GetSpecializationInfo
  T.mocks.C_SpecializationInfo = { GetSpecialization = function() return 3 end }
  T.mocks.GetSpecializationInfo = function(index)
    return 250, index == 3 and "Frost" or "Blood"
  end
  local p = Fixture.new()
  local spec = p.Context().spec
  T.mocks.C_SpecializationInfo  = savedNS
  T.mocks.GetSpecializationInfo = savedInfo

  assertEqual(spec, "Frost", "the namespaced rung is the one that answered")
end)

test("lib: Context reads the namespaced spec name where the bare global is gone (Forever shape)", function()
  -- WFP-LK-04. C_SpecializationInfo.GetSpecializationInfo is the namespaced twin of the bare global,
  -- and a client that has no global (Forever) answers only the namespace.
  -- red under: a reader that asks the bare global for the name, which answers "?" here.
  local savedNS   = T.mocks.C_SpecializationInfo
  local savedBare = { T.mocks.GetSpecialization, T.mocks.GetSpecializationInfo }
  T.mocks.GetSpecialization, T.mocks.GetSpecializationInfo = nil, nil
  T.mocks.C_SpecializationInfo = {
    GetSpecialization = function() return 2 end,
    GetSpecializationInfo = function(index) return 251, index == 2 and "Unholy" or "?" end,
  }
  local p = Fixture.new()
  local spec = p.Context().spec
  T.mocks.C_SpecializationInfo = savedNS
  T.mocks.GetSpecialization, T.mocks.GetSpecializationInfo = savedBare[1], savedBare[2]

  assertEqual(spec, "Unholy", "the namespaced name answered")
end)

test("lib: Context reports party size and instance type", function()
  local p = Fixture.new()
  local saved = T.mocks.__context
  T.mocks.__context = {
    name = "X", realm = "Y", level = 80, spec = "Blood", zone = "Nexus-Point Xenas", subZone = "",
    inInstance = true, instanceType = "party", inGroup = true, inRaid = false, groupSize = 5,
  }
  local g = p.Context().group
  T.mocks.__context = saved
  assertEqual(g, "party (5) / party", "names both the group and where it is")
end)

test("lib: Context reports raid size", function()
  local p = Fixture.new()
  local saved = T.mocks.__context
  T.mocks.__context = {
    name = "X", realm = "Y", level = 80, spec = "Blood", zone = "Z", subZone = "",
    inInstance = true, instanceType = "raid", inGroup = true, inRaid = true, groupSize = 20,
  }
  local g = p.Context().group
  T.mocks.__context = saved
  assertEqual(g, "raid (20) / raid")
end)

test("lib: ContextLines folds the sub-zone into the location", function()
  local p = Fixture.new()
  local lines = table.concat(p.ContextLines(p.Context()), "\n")
  T.assertTrue(lines:find("Silvermoon City", 1, true) ~= nil, "zone: " .. lines)
  T.assertTrue(lines:find("Falconwing Square", 1, true) ~= nil, "and sub-zone")
end)

test("lib: ContextLines omits an empty sub-zone cleanly", function()
  local p = Fixture.new()
  local lines = table.concat(p.ContextLines({
    character = "X", realm = "Y", level = 80, spec = "Blood", class = "Death Knight",
    zone = "Orgrimmar", subZone = "", group = "solo",
  }), "\n")
  T.assertTrue(lines:find("Orgrimmar", 1, true) ~= nil, "zone present")
  assertEqual(lines:find("\226\128\148 \n", 1, true), nil, "no dangling separator")
end)

test("lib: ContextLines tolerates a record with no context", function()
  local p = Fixture.new()
  assertEqual(#p.ContextLines(nil), 0, "returns nothing rather than erroring")
end)

-- ── the minimal descriptor ──────────────────────────────────────────────────────────────────
--
-- Everything except name/sv/suspend/resume is optional, and the README promises each omission
-- degrades rather than errors. Nothing pinned that: every other fixture passes a full descriptor,
-- so an accidental dereference of an optional field would have sailed through the whole suite.

test("lib: a host passing only the three required fields gets working defaults", function()
  local printed = {}
  local realPrint = _G.print
  _G.print = function(line) printed[#printed + 1] = line end
  _G.MinPerfDB = nil

  local ok, err = pcall(function()
    local p = lib:New({
      name = "Min", sv = "MinPerfDB",
      lifecycle = latch(),
    })

    assertEqual(p.slash, "/min", "slash defaults to the lowercased name")
    assertEqual(p.title, "Min", "title defaults to the name")
    assertEqual(p.ringMax, lib.DEFAULT_RING, "ring defaults to the library's")
    assertEqual(#p.BUCKET_ORDER, 0, "no declared buckets")

    -- Both sinks fall back to print, so nothing below may raise for want of a host callback.
    p.OnCommand("start")
    p.Note("anything", 2)
    p.OnCommand("measure a")
    T.mocks.__inCombat = true
    p.__sampler():__fire("OnUpdate", 0.5)
    T.mocks.__inCombat = false
    p.__sampler():__fire("OnUpdate", 0.5)
    p.OnCommand("finish")
    p.OnCommand("report")
    p.OnCommand("dump")           -- showLog defaults to a no-op, so this must not reach for one
    p.ShowPanel()
    T.assertTrue(p.IsPanelShown(), "and it still gets a panel")
    p.HidePanel()

    assertEqual(#_G.MinPerfDB.runs, 1, "the run was saved under the host's own global")
    assertEqual(_G.MinPerfDB.runs[1].version, "?", "an unstated version records as unknown")
    assertEqual(_G.MinPerfDB.runs[1].buckets.anything.calls, 1, "undeclared bucket still captured")
  end)

  _G.print = realPrint
  T.assertTrue(ok, "a minimal host must degrade, not error: " .. tostring(err))
  T.assertTrue(#printed > 0, "both sinks fell back to print")
  T.assertTrue(table.concat(printed, "\n"):find("capture:", 1, true) ~= nil,
    "including the report, which has nowhere else to go")
end)

-- ── the `L` trap ────────────────────────────────────────────────────────────
--
-- This is the one that actually shipped broken: KickCD's perf panel rendered
-- "Ka0s KickCDPANEL_TITLE_SUFFIX" and seven STEP_* keys in place of its labels,
-- because it passed its addon-wide locale table as `L` and that table answers
-- every key with the key. PerfPanel receives `tr` from Perf.lua, so fixing the
-- resolver here fixes the panel too.

local function fallbackLocale()
  return setmetatable({}, { __index = function(_, k) return k end })
end

test("perf: an L whose metatable synthesizes every key does NOT mask the module's strings", function()
  -- red under: reverting tr() to `L[key] or lib.STRINGS[key]`
  local P = Fixture.new({ L = fallbackLocale() })
  for _, step in ipairs(P.STEPS) do
    assertEqual(step.label, lib.STRINGS[step.string],
      "step '" .. step.key .. "' must resolve to the module's own string")
  end
end)

test("perf: a step label is never its own SCREAMING_SNAKE_CASE key", function()
  -- The shape a host can cheaply assert, stated here so the library owns it too.
  local P = Fixture.new({ L = fallbackLocale() })
  for _, step in ipairs(P.STEPS) do
    assertEqual(step.label:match("^[A-Z][A-Z0-9_]+$"), nil,
      "step '" .. step.key .. "' rendered its raw key: " .. step.label)
  end
end)

test("perf: a REAL entry in an L that also has a fallback still overrides", function()
  local L = fallbackLocale()
  rawset(L, "STEP_START", "Demarrer")
  local P = Fixture.new({ L = L })
  for _, step in ipairs(P.STEPS) do
    if step.string == "STEP_START" then
      assertEqual(step.label, "Demarrer", "a real entry must still win")
    else
      assertEqual(step.label, lib.STRINGS[step.string], "neighbors must fall through")
    end
  end
end)

-- ── Context's fallbacks (characterization, GI-LK-11) ─────────────────────────────────────────
--
-- Pinned before P.Context's guarded reads became a table of readers (the sighted complexity gate
-- measured it at CCN 19): every field keeps its default when its client reader is absent, and when
-- the reader answers nil.

local CONTEXT_READERS = { "UnitName", "GetRealmName", "UnitClass", "UnitLevel", "GetZoneText",
  "GetSubZoneText", "GetSpecialization", "GetSpecializationInfo", "C_SpecializationInfo" }

local function contextWith(replace)
  local saved = {}
  for _, name in ipairs(CONTEXT_READERS) do saved[name] = T.mocks[name] end
  for name, v in pairs(replace) do
    if v == false then T.mocks[name] = nil else T.mocks[name] = v end
  end
  local ok, ctx = pcall(function() return Fixture.new().Context() end)
  for _, name in ipairs(CONTEXT_READERS) do T.mocks[name] = saved[name] end
  if not ok then error(ctx, 0) end
  return ctx
end

local DEFAULTS = { character = "?", realm = "?", class = "?", spec = "?", level = 0, zone = "?", subZone = "" }

test("lib: Context captures the class name, not the token", function()
  local fixture = T.mocks.__context
  T.assertTrue(fixture.class ~= fixture.classToken, "the fixture's two strings differ, or this proves nothing")
  assertEqual(Fixture.new().Context().class, fixture.class)
end)

test("lib: Context keeps every field's default where its client reader is absent", function()
  local absent = {}
  for _, name in ipairs(CONTEXT_READERS) do absent[name] = false end
  local ctx = contextWith(absent)
  for field, want in pairs(DEFAULTS) do assertEqual(ctx[field], want, field) end
  assertEqual(ctx.group, "solo", "the group reader is not one of them")
end)

test("lib: Context keeps every field's default where its client reader answers nil", function()
  local function none() return nil end
  local ctx = contextWith({ UnitName = none, GetRealmName = none, UnitClass = none, UnitLevel = none,
    GetZoneText = none, GetSubZoneText = none, C_SpecializationInfo = false,
    GetSpecialization = function() return 2 end, GetSpecializationInfo = function() return 250, nil end })
  for field, want in pairs(DEFAULTS) do assertEqual(ctx[field], want, field) end
end)

test("lib: Context's spec is '?' with no spec index, and with an index reader but no info reader", function()
  assertEqual(contextWith({ C_SpecializationInfo = false, GetSpecialization = function() return nil end }).spec,
    "?", "no index yet (a fresh character, or a loading screen)")
  assertEqual(contextWith({ GetSpecializationInfo = false }).spec, "?", "no info reader")
end)
