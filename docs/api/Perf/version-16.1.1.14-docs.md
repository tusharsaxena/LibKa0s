# `LibKa0s-Perf-1.0` — version 16.1.1.14

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Perf surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Perf-1.0` |
| Files and minors | `Perf.lua` **16** · `PerfSampler.lua` **1** · `PerfCommands.lua` **1** · `PerfPanel.lua` **14** |
| Version key | `<Perf>.<PerfSampler>.<PerfCommands>.<PerfPanel>`, in load order — the same four numbers `lib.MODULES` reports |
| Shipped in | v1.105.0 |
| Status | Superseded |
| Supersedes | [version 16.1.1.13](./version-16.1.1.13-docs.md) (v1.92.0 – v1.104.0) — the panel's title band carried the close mark alone. |
| Superseded by | [version 17.1.1.14](./version-17.1.1.14-docs.md) |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`) and `LibKa0s-Lifecycle-1.0` minor ≥ 1 (`NEEDS_LIFECYCLE = 1`) |
| Record schema | 2 — see [`docs/record-schema.md`](../../record-schema.md) |
| Confirm in-game | `LibStub("LibKa0s-Perf-1.0").MODULES` → `{ Perf = 16, PerfSampler = 1, PerfCommands = 1, PerfPanel = 14 }` |

## What changed at this version: the panel's header marks (`LK-86`, LibKa0s#86)

`PerfPanel.lua` moves 13 -> **14** (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7). No member is added or removed.

- **The marks.** With no `decorate`, the title band's marks are LibKa0s-Widgets-1.0's `HeaderButtons` (resolved at build): left to right settings, close, one size and one pitch, on the band's middle, and an owned panel's `S.Header` places both. The settings mark opens the descriptor's new optional **`onSettings`**, else the addon's registered opener (LibKa0s-Core-1.0 minor 18's `OpenSettings`, by `addonName` else `name`, which the launcher fills). Its tooltip is *Open settings*, attached above it (`SR-L1`). `frame.settingsButton` and `frame.headerButtons` are recorded beside `frame.closeButton`.
- **`decorate`.** A host drawing its own chrome keeps it; the helper table it is handed gains `HeaderButtons` (Widgets' function, or nil) so its own strip can be the same one.
- **Without Widgets' `HeaderButtons`**, the close alone, as at 13.

**What a consumer owes at its re-vendor:** nothing. A suite that counted the panel's title-band frames counts one more.

## What changed at version 16.1.1.13: the spec name's namespaced rung (`WFP-LK-04`)

`Perf.lua` moves 15 -> **16** (Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/`). No member, record field or floor changes.

- **`specName`** (the reader `P.Context` calls for the record's `spec` field) asks `C_SpecializationInfo.GetSpecializationInfo` ahead of the bare `GetSpecializationInfo` global, guarded as the index reader already was. A client with no bare global (Forever) now records the real specialization name instead of `"?"`. It reads the globals inline and has no dependency on `LibKa0s-Compat-1.0` (the `compat` row of `CLAUDE.md`'s deviation register).

Pinned by `tests/test_perf_core.lua`.

## What changed at this version: the panel's header on the band (`R5-L3`)

`PerfPanel.lua` moves to minor **13** (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, feedback item 5 and the lead's call 6). No member moves. An owned panel hands its title (by `title.align`) and, when the host passed no `decorate`, its close mark to the facade's `S.Header`, anchored to the band at y 0. A host `decorate` still places its own controls; only the title moves onto the band. A panel with no skin owner is as it was.

## What changed at version 15.1.1.12: one title bar shape (`FS-L9`)

Cause L9 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, the library's half. **`PerfPanel.lua` moves to minor 12.** The title band is 30 high, the skin's `title.height` and what `S.Shell` paints, not 24, with the title and the close mark on its middle. The panel grows by 6 px and `decorate`'s `TITLE_H` answers 30. No member moves. No host passes `decorate`.

`Since` names the file and minor a member first appeared in — `P15` for `Perf.lua` minor 15, `P13` for `Perf.lua` minor 13, `PP5`
for `PerfPanel.lua` minor 5, `PC1` for `PerfCommands.lua` minor 1, `PS1` for `PerfSampler.lua` minor 1. It is `1` for nearly everything: this major did not move at all between
the first tag and minor 6, so every adopter before that version is on the same one.

Adopters today: **AbsorbTracker** (`core/PerfSetup.lua`), **KickCD** (`core/PerfSetup.lua`),
**ConsumableMaster** (`modules/PerfSetup.lua`).

## What this major is

A repeatable A/B performance capture for one host addon: the probe, the guided run, the record
it writes, and the clickable step panel that drives it.

Four files, one major — `Perf.lua` (the probe, the record and the report), `PerfSampler.lua` (the
capture: the Shape B brackets, the combat-gated windows, the FPS sampler and the perf hold),
`PerfCommands.lua` (the command surface a host wires into its slash table) and `PerfPanel.lua` (the
step panel). One major for the same reason Options is one: a probe and its capture, its commands or
its panel from different vendored copies is not a state LibStub can detect. **This is why the
version key above has four components.**

## What changed at this version

**`PerfPanel.lua` minor 11: an owned panel obeys *Ignore fonts*, and its resize grip wears its
skin.** `PerfPanel.lua` moves 10 → 11 and the version key with it, 15.1.1.10 → 15.1.1.12; `Perf.lua`,
`PerfSampler.lua` and `PerfCommands.lua` are untouched and no floor moves. **No member or descriptor
field is added or removed** (LK-06b of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`,
ruling R-5, decisions D-01 and D-13).

- **An owned panel's step and command columns in its skin's body face**, painted through the
  owner's facade (`S.Font`), a recorded paint: a skin switch reaches them and the owner's *Ignore
  fonts* gives each its template (`GameFontNormalSmall`) back, live. Under Ka0s Default that face is
  Oxanium where the template drew Friz Quadrata (decision D-13). The colors are the palette's, as
  before; the title is the window's, painted by `S.Shell`.
- **The resize grip wears the panel's skin**: the panel passes its owner to `LibKa0s-Core-1.0`'s
  `MakeResizable` as `opts.owner` (Core minor 14), so the grip's art takes the owner's `icon.grip`.
- **A window, not the settings panel** (D-01): *Ignore settings panel* leaves it skinned. A panel
  without a registered owner is 15.1.1.10's, call for call.

**What a host must change: nothing.**

### Previously, at 15.1.1.10

**`PerfPanel.lua` minor 10: the step panel follows its skin owner.** `PerfPanel.lua` moves 9 → 10 and
the version key with it, 15.1.1.9 → 15.1.1.10; `Perf.lua` (997 lines, under its 1000-line band
trigger), `PerfSampler.lua` and `PerfCommands.lua` are untouched and no floor moves. **No member or
descriptor field is added or removed** (LK-09 of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`).

- **The owner is the descriptor's `addonName`, else `name`**: the folder the close mark is already
  built from, once that addon called LibKa0s-Skin-1.0's `RegisterOwner` (asked through Core's
  `__SkinFacade` when the panel is built; no floor on the Skin major).
- **An owned panel** hands its window to the owner's facade (`Core.ApplySkin(frame, nil, owner)`, so
  `S.Shell`: backdrop, edge and title), and reads every row color from the owner's tokens: done and
  used `sem.on`, ready `sem.stepReady`, busy `sem.stepBusy`, locked `sem.stepLocked` (the dot at 0.35
  alpha, as before), cancel `sem.stepCancel`; under the pointer `text.accent`, or `sem.stepCancelHot`
  on cancel; the command column `text.faint`. On each of the owner's skin switches the colors are
  read again, the command column recolored and every row repainted (`RefreshPanel`).
- **Any other panel draws the constants**, call for call: an unregistered name and a client without
  the Skin major build the panel exactly as 15.1.1.9 did (`tests/test_tool_windows_skin.lua`), and
  Ka0s Default's tokens are the same constants (SkinDefs minor 4).

**What a host must change: nothing.** An adopter registers its owner under the same folder name.

### Previously, at 15.1.1.9

**`PerfPanel.lua` minor 9: the step panel is toplevel and re-raises a shown StaticPopup.**
`PerfPanel.lua` moves 8 → 9 and the version key with it, 15.1.1.8 → 15.1.1.9; `Perf.lua`,
`PerfSampler.lua` and `PerfCommands.lua` stay where they were and no floor moves. **No member or
descriptor field is added or removed.** Through the previous version the window was DIALOG but not toplevel, so a click on it did not bring it in front of a DIALOG peer such as the Settings panel the Test button opens it from, and a window shown after a Blizzard confirmation (a *Reset all settings* StaticPopup) could cover that confirmation (frame-layering-§1 T6 and §4; XS-06, XS-08; the 2026-10-24 strata review, STRATA_MODEL LK-01).

- **Toplevel.** `EnsureFrame` calls `frame:SetToplevel(true)` beside its `SetFrameStrata("DIALOG")`;
  the panel stays clamped.
- **A shown confirmation stays on top.** The panel hooks `OnShow` to call `LibKa0s-Core-1.0`'s
  `RaiseStaticPopups()` (Core minor 12), read at call time and only when it is a function, so an
  older vendored Core raises nothing and the panel shows as before.

**What a host must change: nothing.**

### Previously, at 15.1.1.8

**`PerfPanel.lua` minor 8: a step label stops at the command column.** `PerfPanel.lua` moves 7 → 8
and the version key with it, 15.1.1.7 → 15.1.1.8; `Perf.lua`, `PerfSampler.lua` and
`PerfCommands.lua` stay where they were and no floor moves. **No member or descriptor field is added
or removed.** Each row's label was anchored on its left only, so a label long enough (a locale's, or
a narrow panel's) ran under the right-hand command and the two overlapped; `LibKa0s-Sim-1.0`'s
private copy of this renderer did exactly that on BankLedger's panel (the owner's report,
2026-10-23, LK-91 of Ka0sAddonsCommonTasks `docs/2026-10-23-SIM_PREVIEW_MODE_STRIPS/`), and the
same fix lands in both copies at the same geometry.

- **Row layout.** The dot at x 8, the label from x 26, and the command right-aligned 10 in from the
  row's right edge at its natural width. The label is now one line (word wrap off) and bounded on
  the right 8 short of the command's left edge, so a label too long for its row ends in an ellipsis
  instead of running under the command. Every Perf step has a command, so that is always its bound.
  The bound is anchors, not a width, so widening the panel (`PerfPanel.lua` minor 6's grip) shows
  more of the label.
- **No tooltip is added.** The built-in labels fit the default 360 row; the panel has never drawn a
  tooltip, and the typed command on the right names the step either way.

**What a host must change: nothing.**

### Previously, at 15.1.1.7


**Comment-only; no member or behavior change** (LibKa0s#53). `PerfPanel.lua` moves to minor **7**
and the version key with it, 15.1.1.6 → 15.1.1.7; `Perf.lua`, `PerfSampler.lua` and `PerfCommands.lua`
stay where they were and no floor moves. The minor moves only so that two different files never sit
under one minor (the LibKa0s#57 precedent): a single header line now says the duplication is
deliberate, because `LibKa0s-Sim-1.0`'s `SimPanel.lua` keeps a library-private copy of this
renderer. The step panel was briefly offered as a public `W.StepPanel` in `LibKa0s-Widgets-1.0` and
withdrawn before any release carried it: rebuilding this panel on it would have needed edits to the
Perf suites (`PerfPanel.lua` loaded without Widgets, and an unguarded `Core.MakeResizable` call), so
Perf keeps its own renderer, takes no dependency on Widgets, and nothing visible changes.

**What a host must change: nothing.**

### Previously, at 15.1.1.6

**`Perf.lua` minor 15 — `Note` can record that a call ran at top level.** One file moves, 14 → 15,
and the version key with it, 14.1.1.6 → 15.1.1.6. `PerfSampler.lua`, `PerfCommands.lua` and
`PerfPanel.lua` stay where they were and the floors do not move. From DropWatcher's 2026-10-14
review (F20).

- **`parentKey = false` means "observed at top level".** Through minor 14 `Note`'s third argument
  had two states: nil (*not stated*) and a bucket key (*observed inside that bucket*). A bucket that
  runs inside a parent on one path and outside every bucket on another could not be recorded
  truthfully: passing the parent on one path and nil on the other made the record claim a
  containment the capture saw only part of the time. `false` is the third state. It takes part in
  first-wins and in the mix exactly as a key does, so a bucket seen inside `feed.add` and at top
  level is `observedMixed`.
- **The record keeps `false` as the boolean.** `observedWithin` is a string **or `false`**, and a
  new field, **`observedSecond`**, carries the first observation that differed from it (a key or
  `false`), present only beside `observedMixed`. Both are additive within schema 2; see
  [`docs/record-schema.md`](../../record-schema.md). `lib.EncodeJSON` writes `false` and the field
  is not dropped.
- **The nesting footer says it in words.** A top-level observation reads *top level*, never the
  sentinel:
  - `X observed at top level` — nothing declared;
  - `X declares itself within P but was observed at top level` — the declaration is contradicted;
  - `X observed inside P and at top level` — mixed, one side top level;
  - `X observed inside more than one parent (first: P, then: Q)` — mixed between two keys (through
    minor 14 this named the first only).

  Before, a top-level-only bucket that declared a parent printed *declares itself within P — not
  observed*, which is wrong, and a mix printed *first: false*. An undeclared bucket seen only at top
  level is listed when the footer prints, but does not by itself make a flat bucket set print one.
- **nil keeps its meaning.** Every call site that passes nothing, or a key, records and reports
  exactly what it did at 14.1.1.6. **Shape B is unchanged:** `P.Close` still passes nil for the
  outermost open bracket (`PerfSampler.lua` minor 1), so a Shape B capture does not yet say *top
  level* for it.
- **No lib-level or instance member is added, removed or resignatured.** The member manifest differs
  from 14.1.1.6's in its version key alone.

**What a host must change: nothing.** A host with a bucket that is sometimes nested can now pass
`false` where it runs outside every bucket.

### Previously, at 14.1.1.6

**`Perf.lua` minor 14 and the new `PerfSampler.lua` minor 1 and `PerfCommands.lua` minor 1 — the
capture and the command surface moved to files of their own** (issue
[#7](https://github.com/tusharsaxena/LibKa0s/issues/7)), **a `within` in the
record never dangles** (issue [#12](https://github.com/tusharsaxena/LibKa0s/issues/12)), and
**report-only per-bucket budgets** (issue [#1](https://github.com/tusharsaxena/LibKa0s/issues/1)).
`PerfPanel.lua` stays 6 and the floors do not move. The version key gains two components, 13.6 → 14.1.1.6, because the key
is every file's minor in load order.

- **`Usage`, the sub-verb handlers, `StatusLines` and `OnCommand` moved unchanged** from `Perf.lua`
  to `LibKa0s/PerfCommands.lua`, loaded by `LibKa0s.xml` after `Perf.lua` and before
  `PerfPanel.lua`. `lib:New` calls `lib.__installCommands(P, ctx)` where the block used to be, with
  the descriptor and the host's `showLog` sink, the two closure values the block read. The issue
  named the sampler as the seam; the command surface, which reads two closure values, moved first.
- **The capture moved unchanged too**, to `LibKa0s/PerfSampler.lua`, loaded by `LibKa0s.xml` after
  `Perf.lua` and before `PerfCommands.lua`: `Open` and `Close` with their free list, the
  measurement windows and the FPS sampler, `Start`, `Measure`, `Stop` and `Cancel`, and `Suspend`
  and `Resume`. `lib:New` calls `lib.__installSampler(P, ctx)`, which hands back what `P.Reset`
  calls to zero the open depth; the FPS arms and the completion pair, which `P.Reset` replaces, are
  read through getters, so every read sees the live table as it did inside the closure. It records
  `lib.__samplerMinor` and `lib.__samplerShellMinor`. `Perf.lua` is 975 lines, out of
  `layout-§1`'s 1000–1500 band.
- **A payload without `PerfSampler.lua`** still builds instances: `Open` and `Close` are inert,
  every command answers one line naming the missing file, `Start` logs that line and runs nothing,
  `Measure` answers `nil, "no experiment"`, `Stop` hands back an empty record, and `Cancel`,
  `Suspend` and `Resume` answer `false`.
- **The same multi-file idiom as `PerfPanel.lua`.** The file attaches to the live probe and records
  `lib.__commandsMinor` and `lib.__commandsShellMinor`, so a command surface from one vendored copy
  never pairs with a probe from another without saying so; `tests/test_versioning.lua`'s pairing
  guard reads both through `tests/majors.lua`.
- **A payload without `PerfCommands.lua`** still builds instances. `OnCommand`, `Usage` and
  `StatusLines` each answer one line naming the missing file, `OnCommand` still never answers nil,
  and a panel click prints that line. A consumer re-vendors the whole folder and its load list
  derives from `LibKa0s.xml`, so this arises only from a hand-trimmed copy.
- **The descriptor's four optional sinks are resolved at file level** (`resolveHooks`), so their
  presence tests no longer count against `lib:New`'s complexity. What each defaults to is unchanged.
- **A `within` in the record never dangles** (issue
  [#12](https://github.com/tusharsaxena/LibKa0s/issues/12)). `BuildRecord` emits every declared
  ancestor of a recorded bucket, with `calls`, `totalMs` and `maxMs` at `0` where it never fired,
  its own declared `within` and no `observedWithin`; a declared bucket with no recorded descendant
  stays absent. The report prints such a parent as a zero row, in declared order, with its children
  indented under it. Additive within schema 2: see
  [`docs/record-schema.md`](../../record-schema.md).
- **Report-only budgets** (issue [#1](https://github.com/tusharsaxena/LibKa0s/issues/1)). A
  `buckets` entry may carry `budget = { msPerSec = <n>, maxMs = <n> }`, either key optional but not
  both. `lib:New` refuses a budget that is not a table, a ceiling that is not a positive number,
  and a budget naming neither, in the library's own words (`descriptor.buckets[N].budget...`).
  `BuildRecord` copies it onto that bucket as `budget`. `FormatReport` ends with a
  `budget (report-only)` section, one row per budgeted bucket in declared order: `ok` or `OVER`
  with observed / ceiling for each declared axis (ms/s over the active seconds, and max ms), or
  `not exercised` for a bucket with no calls. The record's own budget is read first, so a capture
  off the ring is judged against the ceiling it was built with. `finish` adds one line,
  `N bucket(s) over budget`. **Nothing gates**: no refusal, no error, no exit code. A host that
  declares no budget gets the report and the finish acknowledgment it always got, byte for byte.
  The ceilings are each host's to set from its own captures; the library supplies no default.
- **No lib-level or instance member is added, removed or resignatured.** The member manifest lists
  13.6's surface; `lib.MODULES` gains `PerfSampler` and `PerfCommands`. The instance gains the data field
  `BUCKET_BUDGET` (key → the validated budget), beside `BUCKET_ORDER` and `BUCKET_WITHIN`.

**What a host must change: nothing.** No member moves, so no degradation stub does.

### Previously, at 13.6

**`PerfPanel.lua` minor 6 — the step panel is resizable, width only.** One file moved, 5 → 6.
Nothing was added, removed or resignatured. The panel opens at its computed size and a grip in its
bottom-right corner, from `LibKa0s-Core-1.0`'s `MakeResizable`, widens it; the height is pinned and
the size is session state on the frame, never saved. See [version 13.6](./version-13.6-docs.md).

### Previously, at 13.5

**`Perf.lua` minor 13 — the sampler's state fields stay raw, and the open depth resets at window
edges.** One file moves, 12 → 13. Nothing is added, removed or resignatured, and the member manifest
differs from 12.5's in its version key alone. `PerfPanel.lua` stays 5 and the floors do not move.

### `armed`, `recording` and `label` hold `false`, never nil

Through minor 12 `P.armed` and `P.recording` were initialized to `nil` and set back to `nil` whenever
a window opened or closed, and `P.label` went back to `nil` on `Cancel`. Assigning nil removes a raw
key, so every later read fell through to the instance's `__index` closure, and the sampler reads
`recording` and `armed` on every frame of a run. The closure exists only for
[`suspended`](#the-instance-surface); the old comment claiming the instance had "no metatable" was
stale from minor 12.

From 13 all three start as `false` and every write that used to be nil writes `false`: `openWindow`
(`armed`), `closeWindow` (`recording`), `Start`, `Stop` and `Cancel`. `Start(label)` stores
`label or false`, so a label-less `Start()` keeps the key too. `P.on` was already a raw boolean and
is unchanged.

**What a host can observe.** A read of `P.armed`, `P.recording` or `P.label` answers `false` where it
answered `nil`. Every reader in this library tests truthiness or compares against a window name, so
nothing here changes. A host suite that asserts `P.recording == nil` (or `assertEqual(p.recording,
nil)`) after a window closes now reads `false` and must assert falsiness instead; this library's own
`tests/test_perf_run.lua` had three such asserts. No consumer asserts nil on the 2026-09-24 grep.
AbsorbTracker's perf suites reset the fields to nil by hand between cases, which still works: the
reads then fall through to `__index` and answer nil, as they did at 12.5.

### A leaked `Open` no longer parents a bracket in a later window

`Close` finds its slot by scanning down from the open depth, and a host error between `Open` and
`Close` leaves that slot open. Through minor 12 only `P.Reset` (from `Start`) dropped the depth, so
for the rest of the run every nested `Close` named the leaked key as its **observed** parent
(`observedWithin`), even in a later window. From 13 the window edges, `openWindow` and
`closeWindow`, reset the depth to zero. Inside one window a leaked slot is still discarded, not
credited ([Bracketing a multi-exit function](#bracketing-a-multi-exit-function)). The free list
itself is kept, so the steady state still allocates nothing.

### Previously, at 12.5

**`Perf.lua` minor 12 — suspend and resume become two holds on one latch, and the floor rises.** The
floor `NEEDS_LIFECYCLE = 1` is unchanged at 13.

#### The floor is a re-vendor trigger

This file now returns before `NewLibrary` unless `LibKa0s-Lifecycle-1.0` is present at minor 1 or
newer, exactly as it already did for Core. **A floor bump is a re-vendor trigger**: a vendored copy
of `Perf.lua` that arrives beside a payload with no `Lifecycle.lua` in it does not register at all,
so a host that copied half the folder loses its perf probe outright rather than finding out mid-run.
Re-vendoring is whole-folder, so this is a loud failure in the one case it can happen — a partial
copy — and no failure at all otherwise.

#### `descriptor.lifecycle`, and what it replaces

`lifecycle` is **required**. `suspend` and `resume` are no longer required and are **no longer
called**; a host that has adopted the latch passes the very same two functions to
`LibKa0s-Lifecycle-1.0` as `standDown` and `standUp`, where the *disabled* arm reaches them too.
Leaving them on this descriptor as well is harmless and is what an un-migrated host will do, but
nothing here reads them.

Keeping them required would have forced every host to carry two live copies of its own teardown, and
two copies is exactly how the perf arm and the disable arm drift apart — which is the state this
change exists to make unreachable. An instance with no latch has no way to make the host inert at
all, so Experiment B would measure a fully live addon and report a delta of about zero: a wrong
answer that looks exactly like a good one.

#### `P.Suspend()` takes a named hold; `P.Resume()` gives it back

`P.Suspend()` takes `lifecycle.HOLD_PERF` (`"perf"`), and it is the latch that runs the host's
teardown — and only if this is the first hold. An addon the player has already disabled is already
inert, so Experiment B measures exactly what it means to measure and nothing is torn down twice.

`P.Resume()` **releases that one hold and nothing else**. Whether the addon actually comes back is
the latch's decision, not this module's, and the latch says no while `disabled` is still taken.
**Releasing one hold must not resurrect an addon the other is still holding down** — with a boolean,
a perf run that finished after the player disabled the addon mid-capture brought it back to life.

The log line follows the answer rather than announcing a restore that did not happen: a player
reading "events and frames restored" over an addon that is still off has been told the opposite of
what occurred and will go looking for the bug in the wrong addon.

#### `P.suspended` is now a view, not a copy

The field keeps its name and its meaning — it is still what the host contract tells a show-decision
to consult — but it **reads the latch** rather than holding a second boolean beside it. This module
keeps no `suspended` state of its own; `lifecycle:IsHeld("perf")` is the answer.

**Assigning to `P.suspended` raises.** A raw write would create a shadowing field that wins forever
after, and from that moment the module would have two answers to "is this addon inert" — which is
the exact bug this change removes, arriving silently through the back door.

#### "Resume before saving or reporting" becomes "release the hold before saving or reporting"

`perf finish` still releases before `Save` and `FormatReport`, and the guarantee is unchanged in
substance: a raise inside persistence or formatting **must not** be able to strand the hold for the
rest of the session. Ordering is what delivers that, not a `pcall` — by the time anything below can
fail, the hold is already gone and the latch has already decided whether the addon stands up. The
line `finish` prints now says which of the two happened.

`performance-§6`'s restore-from-current-state rule applies in full: standing up rebuilds
registrations from the enabled set **as it is now**, not from a snapshot taken on the way down.

### Previously, at 11.5

**`Save` traces its retention prune.** One file moves, 10 → 11, and nothing is
added, removed, renamed or resignatured; the member manifest differs from 10.5's in its version key
alone.

`P.Save(record)` appends to the host's SavedVariables ring and trims the oldest records past the
ring's size (`ring`, default `lib.DEFAULT_RING`). The trim was silent. `debug-logging-§8` requires a
retention prune to be traced, and two consumers found this one could not be seen in their logs. From
P11 a `Save` that prunes writes one line through `P.Log` — the host's `log`, the same console-only
path the schema-discard line already used:

```
perf ring at its cap of <ring> — dropped <n> oldest record(s)
```

One line per prune, never one per record (`debug-logging-§9`), and nothing at all while the ring is
under its cap. What `Save` stores and returns is unchanged.

### Previously, at 10.5

**Nothing on the surface moves.** No member is added, removed or re-signatured, and every call site
in every adopter keeps working untouched on the re-vendor alone. Two internals change, and both are
the same kind of defect: a claim the file made about itself that was not true.

1. **`P.Open`/`P.Close` reuse their slots instead of allocating one per bracket.** The open-slot
   store is a **high-water free list** now: one table per nesting depth, built the first time any
   capture in the session goes that deep, reused by every bracket afterwards. What stood there
   allocated a fresh `{ key = key, t0 = ... }` on every `Open` while the probe was on, which is one
   table per bracketed call for the length of a window — garbage the collector then has to walk
   during the very capture that exists to hold everything else still and read somebody else's frame
   cost. Measured over 10,000 active pairs at depth one: **0.0 KB, against 1406.2 KB** before.

   The behavior is identical in every other respect. A leaked bracket — an exit that forgot its
   `Close` — is still **discarded** rather than credited; it is simply left above the open depth,
   where nothing reads it and the next `Open` at that depth overwrites both its fields. `P.Reset`
   zeroes the depth and deliberately **keeps** the list, because emptying it would make the first
   brackets of every run allocate again, which is the one cost this shape exists to pay once.

2. **`P.Context` takes `C_SpecializationInfo.GetSpecialization` before the bare global.** `Env.lua`
   has modeled this two-rung shape for `C_AddOns` since it was written: the namespaced reader
   wherever it exists, the deprecated global where it does not. The spec reader moved the same way
   and this file had only the global, which is exactly why it was easy to miss — the global still
   answers on today's client. The day it stops, every saved record names the spec `"?"`, and a
   record is read weeks later, when there is nothing left to go and look at.

   `GetSpecializationInfo` keeps its own guard on the global rather than being paired with a
   namespaced rung here. The reader that is known to have moved is the **index** one, and a shim
   claiming more than it has checked is the thing this change is fixing.

**And the docstring on `P.Open` now states the active arm's cost.** It was honest about the arm
nobody pays for — two real Lua calls plus a boolean test when the probe is off — and said nothing
at all about the arm a capture actually runs. That half is written down now, with the measured
figure, in the same place.

## Why it exists

WoW's built-in Addon Profiler attributes a shared frame's CPU to whichever addon created it, so
enabling or disabling addons to isolate a cost just moves the blame around rather than answering the
question. The only trustworthy answer to "is this cost even mine?" is two combat-gated measurement
windows over the same fight, differing only in whether the host addon is inert, with load order and
shared-frame ownership held fixed throughout.

**Both measurement windows are combat-gated at this version**: `Measure("a")` arms a window that
starts the moment combat does and ends when combat ends, and nothing between is measured. An
out-of-combat variant is proposed but not built — see
[LibKa0s#5](https://github.com/tusharsaxena/LibKa0s/issues/5). That is why BankLedger, LootHistory
and PanelMaster vendor this major without wiring a Perf module: they do no meaningful in-combat work,
so there is nothing here for them to measure yet.

## Lib-level surface

| Name | Since | Meaning |
|---|---|---|
| `lib.EncodeJSON(value)` | 1 | The hand-rolled JSON encoder. Mirrored onto every instance. |
| `lib.SCHEMA` | 1 | The record schema version this build emits — **2** here. See [`docs/record-schema.md`](../../record-schema.md). |
| `lib.DEFAULT_RING` | 1 | Default depth of the SavedVariables capture ring (**10**), used when the descriptor omits `ring`. |
| `lib.STRINGS` | 1 | Every user-visible string, keyed for the descriptor's `L` override. |
| `lib.MODULES` | 1 | `{ Perf = <minor>, PerfSampler = <minor>, PerfCommands = <minor>, PerfPanel = <minor> }` — the live minor of every file in this major (`PerfSampler` and `PerfCommands` from **P14**). |
| `lib:New(descriptor)` | 1 | Build a probe for one host. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `lib.DEFAULT_RING`: no consumer as of v1.67.0, kept because it is the capture ring's depth (10) when the descriptor omits `ring`, which every host does.
- `lib.EncodeJSON`: no consumer as of v1.67.0, kept because `dump` encodes through it; host suites call it to assert a record round-trips.
- `lib.SCHEMA`: no consumer as of v1.67.0, kept because it stamps every record and is what `docs/record-schema.md` versions; host suites assert it.
- `lib.STRINGS`: no consumer as of v1.67.0, kept because it is the English fallback for every perf string.

## The descriptor

Everything a host supplies to `lib:New(descriptor)`. Within `LibKa0s-Perf-1.0` the contract is
**additive-only**: a field may be added in a later minor, never removed or repurposed — a host
written against minor 1 keeps working unmodified against any later minor.

| Field | Type | Required | Since | Meaning |
|---|---|---|---|---|
| `name` | string | yes | 1 | Host identifier. Seeds the default `slash`, the sampler and panel frame names, and `BuildRecord`'s `addon` field. |
| `addonName` | string | no | PP4 (skin owner: PP10) | The host's own addon **folder** name, from its first vararg — what `Core.MakeCloseButton` builds the `close` icon's texture path from on the no-`decorate` path. Defaults to `name`, which is what every host in the collection already passes, so this is an escape hatch rather than a step. The library is vendored and cannot infer a folder, which is why it has to be told. **As of `PerfPanel.lua` minor 10 the same name (or `name`) is the panel's skin owner** once that addon registered with `LibKa0s-Skin-1.0`: the panel then wears and follows its skin (see [What changed at this version](#what-changed-at-this-version)). |
| `sv` | string | yes | 1 | The global SavedVariables table name the capture ring is persisted to. Must be declared in the host's TOC. |
| `lifecycle` | instance | yes | **12** | The host's `LibKa0s-Lifecycle-1.0` latch. `Suspend`/`Resume` take and release the `perf` hold on it; the host's teardown and rebuild are the latch's `standDown` and `standUp`. |
| `suspend` | function | no | 1, **ignored from 12** | Made the host inert without a `/reload`. Accepted and unread from minor 12: it moves to the latch's `standDown`. See [the host contract](#the-host-contract-for-suspendresume). |
| `resume` | function | no | 1, **ignored from 12** | Restored everything `suspend` took away. Accepted and unread from minor 12: it moves to the latch's `standUp`. |
| `log` | function(line) | no | 1 | Console-only sink. Defaults to `print`. |
| `print` | function(line) | no | 1 | Chat-and-console sink, for what the user must see while looking at the game. Defaults to `print`. |
| `showLog` | function | no | 1 | Reveals the host's own log/console window. Defaults to a no-op. The lib owns no console frame of its own, so this is how `start`, `report` and `dump` bring the log into view. |
| `onChange` | function | no | 1 | Called after every state transition, once the panel has already repainted. Lets the host republish on its own message bus. Defaults to a no-op. |
| `L` | table | no | 1 | Locale override, keyed identically to `lib.STRINGS`. **Pass a PLAIN table holding only the keys you actually translate — never an addon-wide locale table.** See [The `L` trap](#the-l-trap). Unlocalized hosts pass nothing and get the built-in English strings. |
| `slash` | string | no | 1 | The command prefix shown in the panel's command column and in `Usage()`/`StatusLines()`. Defaults to `"/" .. name:lower()`. |
| `title` | string | no | 1 | Panel title (before the `— Perf Run` suffix). Defaults to `name`. |
| `ring` | number | no | 1 | Depth of the SavedVariables capture ring. Defaults to `lib.DEFAULT_RING` (10). |
| `buckets` | array of `{ key, within, budget }` | no | 1 · `budget` **P14** | Declares report order and nesting for `Note()` buckets, and from **P14** an optional report-only `budget = { msPerSec, maxMs }` per bucket (see [Previously, at 14.1.1.6](#previously-at-14116)). `within` names the parent bucket key for buckets that nest (e.g. `paintBar` runs inside `repaintPass`). A bracket calling `Note()` with an undeclared key still records, it just doesn't appear in the report. **`within` is a claim, and from `Perf.lua` minor 7 the record says whether the capture confirmed it** — see [Verifiable containment](#verifiable-containment). |
| `version` | string | no | 1 | Host addon version, stamped into `BuildRecord`. Defaults to `"?"`. |
| `decorate` | function(frame, api) | no | 1 | Panel chrome hook, called once at frame creation with the frame and `{ Show, Hide, Toggle, TITLE_H, PAD, ROW_W }`. Takes precedence over the lib's own chrome: a host that supplies it draws its own close button and divider, and a host that omits it gets `Core.MakeCloseButton` on the title bar rather than nothing — drawn with `addonName or name`, so it wears the collection's mark rather than the fallback glyph (`PerfPanel.lua` minor 4). The two paths are exclusive — running both would stack two close controls on the same corner. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `L`: no consumer as of v1.67.0, kept because no host localizes the perf strings yet; it is the only route for one that does.
- `decorate`: no consumer as of v1.67.0, kept because every host takes the library's panel chrome; the hook is for a host that draws its own.
- `onChange`: no consumer as of v1.67.0, kept because it is the hook for a host that republishes perf state on its own bus; none does.
- `ring`: no consumer as of v1.67.0, kept because every host takes the default depth of 10.

`slash`, `title` and `showLog` exist specifically because this library serves more than one host.
The addon this was extracted from hardcoded `/at perf` into its usage text, `"AbsorbTracker"` into
the panel title, and a direct call to its own console frame's `:Show()` — none of which a second
consumer could reuse. All three are now descriptor fields the lib reads through instead of literals
it owns.

## A worked integration example

The first real consumer, AbsorbTracker's `core/PerfSetup.lua`, verbatim. Read the
`suspend`/`resume` contract below before writing your own pair — those two are the only part of a
descriptor that can make a capture silently lie rather than fail:

```lua
local addonName, NS = ...

local lib = LibStub and LibStub("LibKa0s-Perf-1.0", true)
if not lib then
    -- A missing vendored lib must degrade, not error at load: the addon's own function is unaffected
    -- by the absence of a diagnostics harness. The stub therefore has to cover EVERY member the
    -- addon calls, not just the bracket idiom (`on`/`Note`) and the instance's `suspended` view (a
    -- host whose show ladder reads it needs it; AT's ladder asks the lifecycle latch, NS.IsStoodDown,
    -- instead) — `/at perf` is registered unconditionally, so OnCommand has to answer too, and
    -- an honest "it is not installed" beats a Lua error in exactly the install this branch exists
    -- for.
    NS.Perf = {
        on        = false,
        suspended = false,
        Note      = function() end,
        OnCommand = function()
            return { "Performance measurement is unavailable: the LibKa0s library is missing from " ..
                "this installation of Absorb Tracker (expected in libs/LibKa0s)." }
        end,
    }
    return
end

NS.Perf = lib:New({
    name    = addonName,
    title   = "Absorb Tracker",
    slash   = "/at",
    version = NS.version,
    sv      = "AbsorbTrackerPerfDB",

    -- Ordered for the report, and the nesting is DECLARED rather than left as prose: repaintPass
    -- contains the three per-bar buckets, so their totals must never be summed as if disjoint.
    buckets = {
        { key = "absorbEvent" },                        -- addon:OnAbsorbChanged
        { key = "repaintPass" },                        -- doRepaint, one coalesced pass over every unit
        { key = "paintBar",    within = "repaintPass" },-- NS.UpdateAbsorbBar, per bar
        { key = "appearance",  within = "repaintPass" },-- NS.UpdateBarAppearance, per bar
        { key = "visibility",  within = "repaintPass" },-- NS.ApplyVisibility, per bar
    },

    --- Make the addon inert without a /reload.
    ---
    --- Visibility is NOT enforced by hiding frames here. NS.ShouldShowBar's step 0 asks the lifecycle
    --- latch (NS.IsStoodDown), which is down while the perf hold is taken, so publishing VISIBILITY
    --- is enough and nothing — a combat transition, a target swap, a settings change — can re-show
    --- a bar behind suspend's back.
    suspend = function()
        local addon = NS.addon
        if addon then
            local frames = addon.__unitEventFrames
            if frames then
                for _, f in pairs(frames) do f:UnregisterAllEvents() end
            end
            if addon.UnregisterEvent then
                for _, event in ipairs({
                    "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
                    "PLAYER_TARGET_CHANGED", "PLAYER_FOCUS_CHANGED",
                }) do
                    addon:UnregisterEvent(event)
                end
            end
        end
        if NS.CancelPendingRepaint then NS.CancelPendingRepaint() end
        if NS.bus then NS.bus:SendMessage(NS.MSG.VISIBILITY) end
    end,

    --- Restore everything suspend took away. SyncUnitEventFrames rebuilds the per-unit registrations
    --- from the CURRENT enabled set, so a unit toggled while suspended comes back correctly.
    resume = function()
        local addon = NS.addon
        if addon then
            if addon.RegisterLifecycleEvents then addon:RegisterLifecycleEvents() end
            if addon.SyncUnitEventFrames then addon:SyncUnitEventFrames() end
        end
        if NS.bus then
            NS.bus:SendMessage(NS.MSG.VISIBILITY)
            NS.bus:SendMessage(NS.MSG.APPEARANCE)
            NS.bus:SendMessage(NS.MSG.REPAINT)
        end
    end,

    -- Perf output is deliberately NOT gated on NS.State.debug, unlike NS.Debug. That gate keeps the
    -- addon free when idle, and a perf run is explicit user action — none of it executes unless
    -- someone typed `/at perf start`. Gating it meant a user who started a run without first
    -- enabling debug logging watched a console that stayed empty while a capture was plainly running.
    log = function(line)
        if NS.DebugLog and NS.DebugLog.Add then
            NS.DebugLog:Add("Perf", line)
        else
            NS.Print(line)
        end
    end,

    print = function(line) NS.Print(line) end,

    -- `start`, `report` and `dump` want the console in front of the user. Everything else must not
    -- pop it open — a lifecycle line mid-combat is the last moment to throw a window on screen.
    showLog = function()
        if NS.DebugLog and NS.DebugLog.Show and not NS.DebugLog:IsShown() then
            NS.DebugLog:Show()
        end
    end,

    -- OPTIONAL FROM PerfPanel MINOR 4, and most hosts should now omit it: the library's own path
    -- draws the same mark from the same factory. It is kept here because it is the shape a host
    -- with real chrome of its own needs.
    --
    -- Built by the addon's OWN close-button factory rather than a lookalike, so the perf panel and
    -- the debug console cannot drift apart. NS.MakeCloseButton is the host's one-line wrapper over
    -- Core's, and it is the single place that says which addon folder the mark's texture path is
    -- built from. CALLING THE FACTORY DIRECTLY WITH TWO ARGUMENTS IS THE BUG THIS MINOR FIXED --
    -- the dropped third argument is the addon name, and a texture path that is never built draws
    -- nothing and raises nothing, so the panel quietly wears × while every suite stays green.
    decorate = function(frame, api)
        if NS.MakeCloseButton then
            local close = NS.MakeCloseButton(frame, api.Hide)
            -- The factory answers nil where CreateFrame is unavailable — a close button is worth
            -- degrading over, not erroring over.
            if close then
                close:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -6, -(1 + (api.TITLE_H - 18) / 2))
                frame.closeButton = close
            end
        end
    end,
})
```

Every hot-path call site then reads the frozen idiom straight off the instance:

```lua
local t0 = NS.Perf.on and debugprofilestop()
-- ... work ...
if t0 then NS.Perf.Note("paintBar", debugprofilestop() - t0) end
```


## The host contract for `suspend`/`resume`

**From minor 12 these two are the LATCH's `standDown` and `standUp`**, and this module reaches them
only by taking and releasing the `perf` hold. The contract is otherwise word for word what it was,
because it was never about who calls the function — it was about what the function has to do. The lib
owns only when the hold is taken; the host owns what "inert" means. Get either of these wrong and a
capture doesn't error — it silently lies:

1. **`suspend` MUST make the host inert without a `/reload`.** Reloading, or disabling the addon
   through the AddOns list, shifts shared-frame ownership — which is the exact confound that makes
   the built-in Addon Profiler untrustworthy for this question in the first place. `suspend` and
   `resume` must flip the host's behavior in place, live, mid-session.
2. **Visibility MUST be enforced at the source**, i.e. as a check the host's own show-decision makes
   (`if perf.suspended then return end` inside whatever function decides to show a frame) — never by
   having `suspend` reach in and imperatively hide frames itself. Imperative hiding is a snapshot: the
   next combat transition, target swap, or settings change re-shows the frame behind suspend's back,
   because nothing is stopping it from being shown again. A check at the source holds for the whole
   suspended window, not just the instant `suspend` ran. A host that keeps a lifecycle latch may ask
   its latch instead of `perf.suspended` (AbsorbTracker's `NS.IsStoodDown()`): the latch is down
   whenever the `perf` hold is taken, which is exactly when `perf.suspended` reads `true`.

## The instance surface

Everything `lib:New(descriptor)` returns on the instance.

| Name | Since | Meaning |
|---|---|---|
| `Note(key, ms, parentKey)` | 1 · `parentKey` **P7** · `false` **P15** | Record one bracketed measurement into bucket `key`. `parentKey` is optional and names the bucket this work actually ran inside — the **observed** containment. Omitted (nil), nothing is observed and the report says so. `false` (from **P15**) is observed **at top level**, inside no bucket. Raises, naming the caller, on a nil `key`. |
| `Open(key)` | **P7** (`Open()` was P6) | Open a Shape B measurement bracket on `key`. No-op while the probe is off. Allocates nothing in the steady state as of **P8** — slots come from a high-water free list. See [Bracketing a multi-exit function](#bracketing-a-multi-exit-function). |
| `Close(key)` | **P7** (`Close(t0, key)` was P6) | Close the bracket `Open(key)` opened, recording its elapsed ms under `key` and the enclosing bracket's key as the observed parent. A `Close` with no matching open slot is a **silent no-op**. |
| `Reset()` | 1 | Zero every counter — buckets, completion/review flags, FPS arms. |
| `Log(fmt, ...)` | 1 | Console-only line, color-stripped. |
| `Announce(fmt, ...)` | 1 | Chat-and-console line, for what the user must see mid-fight. |
| `MarkReviewed(key)` | 1 | Mark a review action (`report`/`dump`) used, without disabling it. |
| `Progress()` | 1 | The run as a table of step states (`ready`/`busy`/`done`/`locked`/`used`/`cancel`), for a panel to render. |
| `Context()` | 1 | Who / where / what, snapshotted once at `Start()`. Reads the spec through `C_SpecializationInfo.GetSpecialization` first, the deprecated global second, as of **P8**. |
| `ContextLines(ctx)` | 1 | `Context()` rendered as display lines, shared by the chat ack and the report. |
| `BuildRecord(label)` | 1 · **14** | Assemble the current capture into the record schema (`docs/record-schema.md`). From **P14** every declared ancestor of a recorded bucket is in the record, at zero counts if it never fired. |
| `Save(record)` | 1 (prune trace: **P11**) | Append a record to the host's SavedVariables ring, trimming past `ring`. A save that trims logs one line through `P.Log` naming the cap and how many records it dropped. |
| `FormatReport(record)` | 1 · **14** | Render a record as plain lines, for `Log`/testing. From **P14** it ends with the `budget (report-only)` section when any bucket declares a budget. |
| `Start(label)` | 1 | Begin an experiment. Samples nothing until a window is armed. In `PerfSampler.lua` from **P14**, like `Open`, `Close` and everything down to `Resume`. |
| `Measure(token)` | 1 | Arm window `"a"` or `"b"`; sets suspend state as the independent variable. |
| `Stop()` | 1 | End the experiment, detach the sampler, return the record. **Does not resume.** If Experiment B ran, the host is still inert when `Stop()` returns and stays that way until something calls `Resume()` — a host driving this API directly owns that call. The asymmetry is deliberate: `OnCommand("finish")` resumes *before* it saves, so that an error in `Save` or `FormatReport` cannot strand the addon dead for the session, and it can only order it that way because `Stop()` leaves the suspend state alone. |
| `Cancel()` | 1 | Abandon a run in flight; discards everything, restores the host if suspended. |
| `Suspend()` | 1 · **12** | Take the `perf` hold. From 12 the host's teardown runs through the latch, and only if this is the first hold taken. Answers `false` when the hold is already held. |
| `Resume()` | 1 · **12** | Release the `perf` hold. From 12 that is all it does: the latch decides whether the addon stands up, and says no while another hold is still taken. Answers `false` when the hold is not held. |
| `Usage()` | 1 | Help text lines for the host to print. In `PerfCommands.lua` from **P14**, like the next two. |
| `OnCommand(args)` | 1 | Run one perf sub-command; returns the chat lines to print. |
| `StatusLines()` | 1 | Phase summary plus `Usage()`, for a bare `perf` with no sub-verb. |
| `ShowPanel()` / `HidePanel()` / `TogglePanel()` | 1 | Show, hide, or toggle the step panel. |
| `RefreshPanel()` | 1 | Repaint every panel row from `Progress()`. |
| `IsPanelShown()` | 1 | Whether the panel frame is currently shown. |
| `STEPS` | 1 | The panel's rows in workflow order, each `{ key, string, label, command }`. `key` indexes `Progress()`, `string` is the `STRINGS`/`L` key, `label` is the resolved text (re-resolved on every repaint, so a locale table filled in after `New()` still lands), and `command` is the sub-verb a click dispatches. |
| `PanelStateOf(key)` | 1 | The current state of one `STEPS` row, straight from `Progress()`. Nil-safe: `"locked"` before there is anything to render. |
| `PanelIsActionable(key)` | 1 | Whether that row may be clicked — `ready`, `cancel` or `used`. A host drawing its own chrome in `decorate` reads these two rather than reaching into `Progress()` itself. |
| `EncodeJSON(value)` | 1 | The lib's hand-rolled JSON encoder, mirrored onto every instance. |
| `SCHEMA` | 1 | The record schema version this build of the lib emits. |
| `on` | 1 | Plain boolean field — read directly by every hot-path bracket. |
| `armed` / `recording` | 1 · **13** | The window armed and waiting for combat, and the window recording now (`"active"` or `"suspended"`). **From 13 `false` when there is none, never nil**, so both stay raw keys the sampler reads without reaching the metatable. |
| `label` | 1 · **13** | The run's capture label, as `Start(label)` stored it. **From 13 `false` before a `Start`, after a `Cancel`, and after a label-less `Start()`**, never nil. |
| `suspended` | 1 · **12** | The one the host contract above tells a show-decision to consult. **From 12 it is a VIEW of the latch** (`lifecycle:IsHeld("perf")`), not a stored boolean, and **assigning to it raises** — take or release the hold instead. `Stop()` still leaves the hold alone. |
| `__buckets()` / `__fpsArms()` / `__completed()` / `__reviewed()` / `__sampler()` / `__panel()` | 1 | Test seams over state that is otherwise private. A host suite asserting that a declared bucket was actually reached has no other handle on it. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `Announce`: no consumer as of v1.67.0, kept because the perf verbs announce through it; hosts announce through their own printer.
- `BuildRecord`: no consumer as of v1.67.0, kept because `finish` and `dump` build the record through it; host suites call it.
- `Cancel`: no consumer as of v1.67.0, kept because the `cancel` verb runs it.
- `Close`: no consumer as of v1.67.0, kept because Shape B's bracket close; every host instruments with `Note` (Shape A) instead.
- `Context`: no consumer as of v1.67.0, kept because `start` snapshots it and `report` prints it.
- `ContextLines`: no consumer as of v1.67.0, kept because the chat ack and the report render `Context()` through it.
- `EXPERIMENTS`: no consumer as of v1.67.0, kept because `Measure` maps `a`/`b` to an arm through it.
- `EncodeJSON`: no consumer as of v1.67.0, kept because the instance mirror of `lib.EncodeJSON`.
- `FormatReport`: no consumer as of v1.67.0, kept because `report` renders through it; host suites call it.
- `HidePanel`: no consumer as of v1.67.0, kept because the panel's own close and the perf verbs hide through it.
- `IsPanelShown`: no consumer as of v1.67.0, kept because the perf verbs read it; host suites assert it.
- `LABELS`: no consumer as of v1.67.0, kept because the sampler prints an arm's letter through it.
- `Log`: no consumer as of v1.67.0, kept because the perf verbs log through it.
- `MarkReviewed`: no consumer as of v1.67.0, kept because `report` and `dump` mark themselves through it.
- `Measure`: no consumer as of v1.67.0, kept because the `a`/`b` verbs arm a window through it.
- `Open`: no consumer as of v1.67.0, kept because Shape B's bracket open; every host instruments with `Note` (Shape A) instead.
- `PanelIsActionable`: no consumer as of v1.67.0, kept because published for a host drawing its own chrome in `decorate`; no host does.
- `PanelStateOf`: no consumer as of v1.67.0, kept because published for a host drawing its own chrome in `decorate`; no host does.
- `Progress`: no consumer as of v1.67.0, kept because the panel renders it.
- `RefreshPanel`: no consumer as of v1.67.0, kept because every state change repaints through it.
- `Reset`: no consumer as of v1.67.0, kept because the `reset` verb runs it.
- `Resume`: no consumer as of v1.67.0, kept because `finish` and `cancel` release the `perf` hold through it.
- `SCHEMA`: no consumer as of v1.67.0, kept because the instance mirror of `lib.SCHEMA`.
- `STEPS`: no consumer as of v1.67.0, kept because the panel's rows; published for a `decorate` host.
- `Save`: no consumer as of v1.67.0, kept because `finish` saves through it.
- `ShowPanel`: no consumer as of v1.67.0, kept because the `panel` verb and `start` show it.
- `Start`: no consumer as of v1.67.0, kept because the `start` verb runs it.
- `StatusLines`: no consumer as of v1.67.0, kept because a bare `perf` prints it.
- `Stop`: no consumer as of v1.67.0, kept because `finish` runs it.
- `Suspend`: no consumer as of v1.67.0, kept because the `b` arm takes the `perf` hold through it.
- `TogglePanel`: no consumer as of v1.67.0, kept because the `panel` verb toggles through it.
- `Usage`: no consumer as of v1.67.0, kept because `StatusLines` and the help verb print it.
- `context`: no consumer as of v1.67.0, kept because the snapshot `Start` took, read by `report` and `BuildRecord`.
- `descriptor`: no consumer as of v1.67.0, kept because the descriptor the probe was built from, read by the sibling files of the major.
- `name`: no consumer as of v1.67.0, kept because the descriptor's `name`, read by the sibling files of the major.
- `ringMax`: no consumer as of v1.67.0, kept because `Save` trims the ring to it.
- `slash`: no consumer as of v1.67.0, kept because the panel and `Usage` print commands with it.
- `title`: no consumer as of v1.67.0, kept because the panel title.

## Verifiable containment

`buckets = { { key = "paintBar", within = "repaintPass" } }` is a **claim about where the work
runs**, written once and read months later beside the numbers it is supposed to explain. Through
minor 6 nothing checked it: `within` was copied into every record and printed as a flat containment
sentence, so a wrong declaration was indistinguishable from a right one. One adopter's descriptor
declares two buckets inside a pass neither ever runs in, and every capture it has archived asserts
that containment as fact. **A wrong `within` is worse than none** — a reader who trusts it subtracts
the wrong parent's time.

From minor 7 containment is **supplied at the recording call** and the record carries both values:

```lua
-- Shape A: pass the parent explicitly. The bucket really does run inside `appearance`.
local t0 = Perf.on and debugprofilestop()
NS.ApplyVisibility(bar)
if t0 then Perf.Note("visibility", debugprofilestop() - t0, "appearance") end
```

| Record field | Meaning |
|---|---|
| `within` | what the **descriptor declared** |
| `observedWithin` | the parent a **call site actually passed** — absent when none did; `false` (from **P15**) when the first call site passed `false`, *observed at top level* |
| `observedMixed` | `true` only where one bucket was observed under two *different* parents (top level counts as one) |
| `observedSecond` | **P15**: the first observation that differed from `observedWithin`, a key or `false`; present only beside `observedMixed` |

and the report says which of the three states it is in:

```
(buckets nest: paintBar observed inside repaintPass,
               appearance declares itself within repaintPass — not observed,
               visibility declares itself within repaintPass but was observed inside appearance
               — do not sum)
```

From **P15** a call site that runs outside every bucket passes `false`, and the report says *top
level*: `X declares itself within P but was observed at top level`, or, for a bucket seen in both
places, `X observed inside P and at top level`. A sometimes-nested bucket passes the real parent
where it has one and `false` where it has none:

```lua
if t0 then Perf.Note("evaluate", debugprofilestop() - t0, receiving > 0 and "feed.add" or false) end
```

**Why the parent is taken at the recording call rather than inferred from a bracket stack.** The
inline Shape A form — `local t0 = Perf.on and debugprofilestop()` … `Perf.Note(key, …)` — is what
every wired host in the collection actually uses; a stack maintained by `Open`/`Close` would have
observed nothing at all, because there were no `Open`/`Close` call sites to maintain it. Taking the
parent here also keeps adoption **per call site**: a host passes it where it knows the answer, and
gets an honest "declared, not observed" everywhere else.

## Bracketing a multi-exit function

`P.Open(key)` / `P.Close(key)` — Shape B in performance-§2. `P.Note` is unchanged, so a host on the
inline Shape A form keeps working untouched.

```lua
P.Open("pollSpell")
if not pollable(id) then P.Close("pollSpell") return nil end
if cached[id] then P.Close("pollSpell") return cached[id] end
...
P.Close("pollSpell")
return state
```

Both calls are no-ops while `P.on` is false, and a `Close` with no matching open slot is a no-op
too — which is what collapses **every exit to one unconditional statement** instead of its own
`if __t0 then P.Note(...) end`.

**State the cost honestly.** This pair is **not** free when capture is off: it is **two real Lua
calls plus the boolean test inside each**, against the inline form's **none**. Minor 6's docstring
claimed it cost "one boolean test and nothing else, and allocates nothing on either path", which was
simply false. Shape A is therefore the default, and is **mandatory** on anything running per frame
or per combat-log event; where a multi-exit region is also a hot path, restructure it to one exit
rather than paying two calls a frame.

**And state the active arm's cost too.** With `P.on` **true** the pair is two calls, one table index
into the free list, two field writes, a linear scan back through the open slots to find the match,
and a `P.Note`. It **allocates nothing** in the steady state as of **P8**: slots are reused from a
high-water free list and `P.Note` allocates one bucket per *key*, not per call. Measured over 10,000
active pairs at depth one: **0.0 KB**, against **1406.2 KB** for the per-`Open` table this replaced.
The scan is O(open depth), which is two in every descriptor this collection ships; a host nesting
brackets dozens deep on a per-frame path is outside what Shape B is for and wants Shape A.

**`Open` takes the key** (it did not, through minor 6). A slot with no identity cannot be matched to
its `Close` and cannot name a parent for a bracket opened inside it — so a bracket nested in another
now records its containment **observed**, which is precisely what minor 6's shape could not do.

**An exit that forgot its `Close` is discarded, not credited.** The leaked slot is dropped when an
enclosing bracket closes rather than being recorded at a stop time it never reached: crediting it
with whatever ran afterwards would put a fabricated number in the report, and a fabricated number is
worse than a missing one.

**Why this is in the library rather than in each host.** One adopter's four-exit spell poll paid
that branch per exit, and its own comment records that the instrumentation was originally *omitted*
for exactly that reason — an omission that then cost 73.9 ms of unattributed time in the first live
capture. A measurement seam whose ergonomics discourage instrumenting the multi-exit functions that
most need measuring is a seam with a hole in it.

**Deliberately not a closure-returning `Bracket(key)`.** A closure per bracket allocates on a path
whose entire contract is costing nothing when the probe is off — which is also why `P.on` stays a
plain boolean field on a plain table that every call site reads directly.

The bucket **key set is untouched**, so a host suite pinning "the declared bucket list and the
bracketed call sites agree exactly" keeps passing across the migration from `Note` to the pair.

## The `L` trap

`L` must be a **plain table holding only the keys you actually translate** — never an addon-wide
locale table. Many locale tables carry a metatable whose `__index` answers the key itself, so a
missing `L["STEP_START"]` answers `"STEP_START"` rather than `nil` and the library's own default
never resolves. From `Perf` minor 4 the resolver uses `rawget`, so a metatable-backed table no
longer poisons the lookup — but passing a scoped table is still the contract, because it is the only
form that is correct on every minor.

## Compatibility

The API is **additive-only**: a member or descriptor field may be added in a later minor, never
removed or repurposed, so a host written against minor 1 keeps working unmodified here — **with one
exception, in this version, stated rather than buried.**

**`Open` and `Close` changed signature at `Perf.lua` minor 7.** `Open()` → `t0` / `Close(t0, key)`
became `Open(key)` / `Close(key)`. That is a repurposing, not an addition, and it is the only one in
this major's history. It was taken rather than deprecated because a grep of the entire collection —
all eight consumers — finds **zero** `Open` / `Close` call sites: every wired host uses the inline
`Note` form. Carrying a second spelling forever to preserve compatibility with no caller would have
been surface the library keeps for nothing (library-stack-§7, anti-patterns #55). A host that *did*
hold the old spelling gets a Lua error at the call site rather than a silent miscount — `Close(t0,
key)` now reads `t0` as the bucket key and finds no matching slot, so it records nothing.

`Note` is untouched: the third argument is optional, and every two-argument call site keeps its
exact old meaning. `false` as the third argument is new at **P15**; through minor 14 it was stored
but reported as though nothing had been observed.

The **record schema is not**, and that is the deliberate difference. `lib.SCHEMA` is a data contract
rather than an API contract: schema 2 took a clean break from schema 1 with no migration, and old
records are discarded rather than converted. See [`docs/record-schema.md`](../../record-schema.md).

`PerfPanel.lua` minor 4 is additive in both directions: `addonName` is a new optional field, and a
host that passes nothing gets a better-looking button from the same call it always made.

The four files move as one. A consumer holding `Perf.lua` from one vendored copy and
`PerfSampler.lua`, `PerfCommands.lua` or `PerfPanel.lua` from another is not a supported state; each secondary file is
paired on the probe's minor so a mismatch re-attaches rather than persisting silently, which is why
`docs/releasing.md` mandates whole-folder re-vendoring.

## Moving to version 17.1.1.14

**Take it; nothing to change.** Only the minor moves: the functions whose implicit `self` went unread now name it `_`, and every call a host makes, with a colon, lands as before. A suite pinning `Perf` 16 re-pins it. See [version 17.1.1.14](./version-17.1.1.14-docs.md).
