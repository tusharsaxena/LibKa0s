# Perf record schema

The shape `BuildRecord` emits and `Save` persists, for `LibKa0s-Perf-1.0`. `schema` is the version
stamp — this document covers **schema 2**.

> **Not the automated-test manifest.** This repo emits two records with a `schema` field and they
> are unrelated. The one described here is the **in-game perf capture** written by `Perf.Save` into
> the host's SavedVariables. The other is `docs/automated-tests/<stamp>/manifest.json`, written by
> `testkit/run-automated-tests.sh` and documented in
> [`api/testkit/version-8-docs.md`](api/testkit/version-8-docs.md).
>
> One thing about that other record is worth stating where a reader looking for "the schema" will
> land: its `suites.<name>.gating` boolean and its `suites.<name>.gates` object are **descriptive
> only**. `/dev-copilot:bump-version` evaluates the release gate from `suites.<name>.status` and
> `suites.complexity.warnings`, and reads neither field. Nothing should be built on them.

## Schema 2 vs. schema 1

Schema 1 was AbsorbTracker's own, addon-local format, documented in
`AbsorbTracker/docs/perf-analysis/README.md`. Extracting the probe into a shared library that any host
can adopt added two fields schema 1 didn't need:

- **`addon`**, top level — schema 1 had exactly one possible host, so the record didn't need to say
  which addon produced it. A shared library's SavedVariables ring can in principle hold captures
  from more than one consumer's history, so every record now names its host.
- **`within`**, per bucket — schema 1's bucket nesting (`repaintPass` contains `paintBar`) was
  implicit, hardcoded into `FormatReport`'s printing order and known only by reading the source.
  Nesting is now a property of the descriptor's `buckets` declaration, carried onto each bucket in
  the record so a reader can reconstruct the nesting without the addon's source in hand.

## Clean break, no migration

`Save` stamps every write with `lib.SCHEMA` (currently `2`). If the ring under the host's `sv` global
is found stamped with any *other* schema — including no schema at all — it is **discarded**, not
migrated: `db.runs` is dropped, then rebuilt fresh under the new schema. These are diagnostic
snapshots read by hand, not user data, and a half-converted record (old shape, new stamp) is worse
than an absent one — it would fail silently wherever a reader trusts the stamp.

This means a schema-1 ring predating the extraction is never read by `LibKa0s-Perf-1.0`. The
schema-1 capture already committed to AbsorbTracker's `docs/perf-analysis/` stays there as history; it
is not re-read or re-migrated by the addon after adopting the library.

## Fields

```jsonc
{
  "schema": 2,
  "addon": "AbsorbTracker",             // NEW in schema 2 — which host produced this record
  "source": "ingame",
  "version": "1.9.0",                    // host addon version
  "interface": 120007,                    // client interface (GetBuildInfo); 0 if unresolvable
  "timestamp": 1785110400,                // epoch seconds; 0 if the client has no time()
  "label": "2026-07-30 14:02 dummy-blooddk",

  // OPTIONAL — see the field note below. Who / where / what, captured once at Start().
  // Existence-checked field by field, so a headless harness (or a client missing one of these
  // globals) degrades to "?" rather than erroring.
  "context": {
    "client": "retail",                   // "retail" | "forever", additive within schema 2 (Perf minor 19)
    "character": "Kaosdk", "realm": "Silvermoon", "level": 80,
    "class": "Death Knight", "spec": "Blood",
    "zone": "Nexus-Point Xenas", "subZone": "The Approach",
    "group": "party (5) / party"
  },

  // Per-bucket totals, keyed by the Note() bracket key. THESE MAY NEST — see `within`. Never sum a
  // parent and its children as if they were disjoint.
  "buckets": {
    "repaintPass": { "calls": 118, "totalMs": 42.6, "maxMs": 1.8 },
    // `within` is what the DESCRIPTOR declared; `observedWithin` is what the capture actually saw.
    "paintBar":    { "calls": 1869, "totalMs": 98.1, "maxMs": 0.92,
                     "within": "repaintPass", "observedWithin": "repaintPass" },
    // A bucket seen inside a parent on one path and at top level (`false`) on another.
    "evaluate":    { "calls": 412, "totalMs": 6.3, "maxMs": 0.21,
                     "observedWithin": "feed.add", "observedMixed": true, "observedSecond": false },
    // `budget` is the descriptor's report-only ceiling, present only on a budgeted bucket.
    "spellPoll":   { "calls": 9120, "totalMs": 402.7, "maxMs": 9.64,
                     "budget": { "msPerSec": 13, "maxMs": 20 } }
  },

  // Frame sampling, one arm per suspend state.
  "fps": {
    "active":    { "seconds": 62.3, "frames": 4821, "avgFps": 77.4, "msPerFrame": 12.92 },
    "suspended": { "seconds": 60.1, "frames": 5903, "avgFps": 98.2, "msPerFrame": 10.18 },
    "deltaMsPerFrame": 2.74
  }
}
```

Object keys are emitted in sorted order (`lib.EncodeJSON`'s `sortedKeys`) so two records diff
cleanly. Empty tables — an empty `buckets`, or a `context` that never resolved — encode as `{}`
either way: Lua has a single table type, so an empty list and an empty map are indistinguishable to
the encoder.

## Field notes

- **`addon`** is `descriptor.name`, exactly as passed to `lib:New`. It is what makes it safe, in
  principle, for one SavedVariables ring to outlive a rename or hold captures across more than one
  consumer's lifetime.
- **`buckets[*].within`** is present only for a bucket the descriptor declared with a `within`
  parent (see the descriptor's `buckets` field in [`api/Perf/version-7.3-docs.md`](api/Perf/version-7.3-docs.md)). A bucket recorded via `Note()` that the
  descriptor never declared still appears here, just without a `within` key — membership in
  `buckets` (the descriptor field) controls only *presentation order and nesting*, never whether a
  measurement is captured.
- **Every `within` names a key present in `buckets`** (from `Perf.lua` minor 14, issue #12). Buckets
  are created on their first `Note()`, so through minor 13 a declared parent that recorded no calls
  was absent while its child's `within` named it, and an offline reader had nothing to resolve the
  name against. `BuildRecord` now emits every declared **ancestor** of a recorded bucket, walking
  the descriptor's `within` chain, with `calls`, `totalMs` and `maxMs` all `0` where it never
  fired, its own declared `within`, and no `observedWithin`. So **a zero-call bucket may appear**,
  and it appears only as some recorded bucket's ancestor: a declared bucket with no recorded
  descendant stays absent. Zero rows add nothing to a sum, so totals are unchanged; the rule
  against summing a parent with its children still holds. Additive within schema 2; records
  written before minor 14 may still carry a dangling `within`, and are read unchanged.
- **`buckets[*].observedWithin`** and **`buckets[*].observedMixed`** are **additive within schema 2**,
  new at `Perf.lua` minor 7. `within` is a **claim** the descriptor makes; `observedWithin` is the
  parent a call site actually **passed** — `Perf.Note(key, ms, parentKey)`, or the enclosing
  `Perf.Open(key)` bracket. Nothing defaults it: a bucket no call site supplied a parent for has no
  `observedWithin` key at all, and the report then says the parent is *declared, not observed* rather
  than stating the containment as fact (performance-§3). `observedMixed` is `true` only where one
  bucket was observed under two *different* parents, in which case `observedWithin` holds the first.
  Records written before minor 7 carry neither key and are read unchanged — which is why this did not
  cost a schema bump and did not discard anyone's ring.
- **`buckets[*].observedWithin` is a string or `false`**, and **`buckets[*].observedSecond`** is new,
  both from `Perf.lua` minor 15 and both **additive within schema 2**. `Perf.Note(key, ms, false)`
  says the call ran **at top level**, inside no bucket; `false` is an observation, written to the
  dump as the JSON boolean, and the report reads it as *top level*. It takes part in first-wins and
  in the mix exactly as a parent key does, so a bucket seen both inside `feed.add` and at top level
  is `observedMixed`. `observedSecond` is the first observation that differed from
  `observedWithin` — a key or `false` — and is present only beside `observedMixed`, so a reader can
  say *where else* the bucket ran rather than only that it did. A Shape B bracket still passes no
  parent for the outermost open bracket (`PerfSampler.lua` minor 1). Records written before minor
  15 carry no `observedSecond`; one written by a minor-14 probe whose call site passed `false`
  carries `"observedWithin": false` too, and means the same.
- **`buckets[*].budget`** is **additive within schema 2**, new at `Perf.lua` minor 14 (issue #1):
  `{ "msPerSec": <n>, "maxMs": <n> }`, either key absent when the descriptor declared only the
  other, copied from the descriptor's bucket entry so a reader of `dump.json` can judge the capture
  without the addon's source. It is **report-only**: `msPerSec` is compared with the bucket's
  `totalMs` over the **active** arm's `fps.active.seconds`, `maxMs` with its `maxMs`, and the report
  prints `ok`, `OVER` or `not exercised` (no calls). Nothing gates on it. An unbudgeted bucket
  carries no `budget` key, and a zero-count ancestor carries its own declared budget, if any.
- **`context`** is the one **optional** top-level field, and it is absent entirely rather than
  empty when it is missing. It is snapshotted by `Start()`, so a record built before any run — which
  `report` and `dump` will happily do on a fresh instance — carries no `"context"` key at all, and
  the report simply prints no who/where/group lines. Every record from a real capture has it.
- **`context.client`** is **additive within schema 2**, new at `Perf.lua` minor 19 (LibKa0s#136):
  `"retail"` or `"forever"`, from `LibKa0s-Compat-1.0`'s `ClientKey()`. Perf takes no floor on Compat,
  so a payload without it (or a Compat with no `ClientKey`) records `"retail"`. The report prints it
  as the first context line, `client:    Retail (120107)` or `client:    WoW Forever (16001)`, with
  the record's own `interface`. Records written before minor 19 carry no `client` and print no client
  line; `interface` (16001 against 12xxxx) is then the only clue to the client.
- **`context.character`** and **`context.realm`** on **WoW Forever** (from `Perf.lua` minor 19): with
  regional names, the character is Compat's `CharacterKey()`, the first name and surname together
  (`"Traxex Silentshot"`, the only unique form, forever-quirks-§4), and the realm its `RealmKey()`,
  the ruleset (`"PvP"`, `"PvE"`, `"RP"`, `"RP-PvP"` or `"Hardcore"`), not the long realm label. The
  report's `who:` line reads `Traxex Silentshot (PvP), level 48 Hunter Hunter`; Retail keeps
  `Name-Realm`. A Forever record written before minor 19 carries the first name alone and
  `"realm": ""` (its report read `Traxex-, level 48 …`), and a reader comparing captures across
  versions must tolerate both forms.
- **`fps.deltaMsPerFrame`** is `0` unless *both* arms were sampled — with one arm empty, subtracting
  would report the whole frame time as the host's cost, which is worse than reporting nothing.
- **`interface`** is the **client's** interface version — `GetBuildInfo()`'s fourth return. `0` on a
  client without `GetBuildInfo`. It is deliberately not read from the host's TOC: Blizzard does not
  serve `Interface` through `GetAddOnMetadata` (that API serves `Title`, `Notes`, `Author`,
  `Version` and `X-*`), so the earlier lookup answered nil and every record stamped `0`. For a
  current addon the two agree; when they disagree the client's is the one that explains the
  capture.
- **`timestamp`** is `0` if the client has no global `time()` — true of the headless test harness,
  never true in a live client.

## Reading captures off disk

A schema-2 ring persists to whatever global the host passed as `descriptor.sv` — e.g.
`AbsorbTrackerPerfDB` — inside that addon's SavedVariables file:

```
_retail_/WTF/Account/<ACCOUNT>/SavedVariables/<Addon>.lua
```

WoW names the file after the addon, not after the individual SavedVariables globals it declares, so
a host with both a settings DB and a perf ring finds both tables in the same file.

The ring is a top-level global, deliberately outside any AceDB profile tree `Save` might otherwise
have used — see the rationale on `Save` in `LibKa0s/Perf.lua`. It is never copied by "copy profile",
wiped by "reset profile", or swapped out by a profile switch.

## Committing a capture

A capture is committed to the **host addon's** repo as a frozen dated bundle,
`docs/perf-analysis/<YYYYMMDD-HHMMSS>/`, holding exactly three artifacts:

- **`report.md`** — the human-readable report the client printed, plus the run's lifecycle log lines.
- **`dump.json`** — the schema-2 record described above, committed **verbatim**: one line, byte for
  byte as emitted.
- **`ANALYSIS.md`** — the write-up.

The directory stamp is **local time taken from the record's own `timestamp` field** — when the
capture happened, not when it was written up. Each store carries a standing
`docs/perf-analysis/README.md` which points at *this* document for the field-by-field contract
rather than restating it. This repo is a library and keeps no store of its own: every capture lives
in the consumer repo whose client produced it.
