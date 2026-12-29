# `LibKa0s-DebugLog-1.0` — version 28.19.2.7.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the DebugLog surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-DebugLog-1.0` |
| Files and minors | `DebugLog.lua` minor **28** · `DebugLogDiagnostics.lua` minor **19** · `DebugLogGates.lua` minor **2** · `DebugLogWindow.lua` minor **7** · `DebugLogTiming.lua` minor **1** |
| Shipped in | v1.148.0 |
| Status | **Current** |
| Supersedes | [version 27.19.2.6.1](./version-27.19.2.6.1-docs.md) (v1.138.0) — the console was at scale 1 whatever the player set |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`) and `LibKa0s-Widgets-1.0` minor ≥ 7 (`NEEDS_WIDGETS = 7`) |
| Confirm in-game | `LibStub("LibKa0s-DebugLog-1.0").MODULES` → `{ DebugLog = 28, DebugLogDiagnostics = 19, DebugLogGates = 2, DebugLogWindow = 7, DebugLogTiming = 1 }` |

## What changed at this version: the console takes the tool window scale (LibKa0s#167)

Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item `LK-167`. `DebugLogWindow.lua` 6 -> **7** builds the console at the player's *Tool window scale* (`LibKa0s-Widgets-1.0`'s `ApplyToolScale`, for the descriptor's `addonName`), its center 220 right of and 80 below the screen's at every scale; `DebugLog.lua` 27 -> **28** reads it again on each `D:Show`. A live change keeps the console's center. The fold needed nothing: it pins the title bar in the frame's own units. The console's copy window is Widgets', which scales itself. No member or string changes, and with no `toolScale` in the addon's fade settings nothing is scaled.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `DebugLog` 27 and `DebugLogWindow` 6 re-pins 28 and 7. A host that adopts the Tool window scale row follows the four steps in the Options document.

## What changed at version 27.19.2.6.1: the diagnostics report fills a step a frame (`IR-LK-154`, LibKa0s#154)

Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/` (`IR-LK-154`, the owner's ruling on #154). Since 26.18.2.6.1 `D:Report` steps its output on a console whose descriptor sets `stepReports = true`, but `D:RunDiagnostics` ignored the flag, so every `/<slash> diagnostics` still wrote its whole report in the verb's frame. TradeCraft, AbsorbTracker, MultiMeters, PanelMaster and ConsumableMaster each recorded that as a `docs/performance.md` deviation ("RunDiagnostics not stepped"). `DebugLogDiagnostics.lua` moves 18 -> **19** and `DebugLog.lua` 26 -> **27** (one string); no member is added.

- **Opt-in, as for `D:Report`.** Without `stepReports = true` the report is unchanged: a report still filling is written whole first, then every diagnostics line in the verb's frame, and the chat line is `DIAG_WRITTEN`.
- **On an opted-in console** the report goes through `D:Report`'s fill, each line under its own tag (`[Diag]` for the markers and the identity section, the host's tags for its sections). The same thresholds hold: a report of `REPORT_SYNC_LINES` (100) lines or fewer, with nothing queued, writes in the verb's frame; a longer one writes its begin marker in the verb's frame and the rest at most `REPORT_STEP_LINES` (50) lines a step and no more than the step's 5 ms of clock, through `LibKa0s-Stepper-1.0`.
- **Order.** A diagnostics report made while a report fills queues behind it (first in, first out), where 26.18.2.6.1 wrote the filling report whole first; either way the two never interleave. The `[Debug] logging enabled` line and the `[Init]` summary a run with logging off writes (`SetEnabled(true)`, **D2**) are trace lines, written in the verb's frame as any trace line is, so they still precede the report's begin marker.
- **The chat line.** While lines of this report are still to come it is the new string `DIAG_QUEUED`, *"Diagnostics: %d lines written, %d to come"*: the lines written in the verb's frame, then the lines still to come. Once all are written in the verb's frame it is `DIAG_WRITTEN`, as before. The return value is still the whole report's line count.
- **Copy, Clear, CancelReport** treat the diagnostics fill as any report's: Copy writes the rest first, `Clear` drops it silently, `D:CancelReport()` stops it with one line.
- **No timer.** With no Stepper loaded or no `C_Timer.NewTimer`, the report writes in the verb's frame.

`tests/test_debuglog_report_step.lua` carries the cases: a 300-line host section spans several frames, in order, each line under its own tag, with `DIAG_QUEUED` in chat; the same report without the opt-in writes in the verb's frame; a short report writes at once even when opted in; the enable line precedes the report; Copy during the fill carries it whole; and a diagnostics report queues behind a filling report (red under 26.18.2.6.1). Kit revision 81's diagnostics contract drains a stepped report before it reads the buffer, and this repo's fixture host opts in.

**What a consumer owes at its re-vendor:** a suite that pins `DebugLog 26` or `DebugLogDiagnostics 18` re-pins at 27 and 19. Nothing else moves without `stepReports`. **For a host that opted in:** a suite that reads the console straight after `RunDiagnostics` on a report of more than 100 lines lets the fill finish first (`D.__flushReport()`, `D:ShowCopy()`, or the timers a frame at a time), and one that pins the chat line of such a report expects `DIAG_QUEUED`. The `docs/performance.md` deviation "RunDiagnostics not stepped" is satisfied by opting in and is removed then.

## What changed at version 26.18.2.6.1: the open timer and the long-frame watch (`PL-LK-149`, LibKa0s#149)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-149`), the owner's budgets of 2026-12-19: a window's first open within 50 ms, a transition (a tab, a side tab, a sub-view, a fold, a filter or sort repaint, a history step) within 16 ms, no frame an addon causes over 16 ms after the first open, and one step of stepped work within 5 ms. What only the client shows is read in game: a TIMING line in the debug console for each timed open, as Ka0s Item Search's `core/DebugTiming.lua` wrote for NPC Search, made generic and put on every console.

A new paired file, `DebugLogTiming.lua`, arrives at minor **1** (`lib.__timingMinor`, `lib.__timingShellMinor`; load order: after `DebugLogWindow.lua`), so the version key gains a fifth number. `DebugLog.lua` moves 25 -> **26**: `lib:New` installs the file's members on each console when it loaded (`lib.__installTiming`), and `D:SetEnabled` moves the long-frame watch with the logging flag. `DebugLogDiagnostics.lua` moves 17 -> **18**: the identity header names `LibKa0s-Stepper-1.0` among the running majors, directly after Lifecycle, and (`PL-LK-150`, LibKa0s#150) once a host asked `LibKa0s-ForeverDB-1.0`'s load scheduler for a moment or a load was made, the ForeverDB line is followed by that major's `LoadLine()` (`ForeverDB load: moment=idle (1 host); base 512 ms +128.0 MB (idle); Full not loaded`), which loads nothing ([ForeverDB 8.1.1](../ForeverDB/version-8.1.1-docs.md)). `DebugLogGates.lua` and `DebugLogWindow.lua` stay. A payload without `DebugLogTiming.lua` gives a console none of the members below, which a host's degradation stub already answers.

### The timer: `D:OpenTimer(label, kind)` (Since `DebugLogTiming` 1)

Answers a timer `t` for one open or transition, started now.

- `t:Mark(part)` closes a named part: the ms since the last `Mark`, or since the start.
- `t:Done(extra)` writes **one** TIMING line through the gated sink (`D.Debug`), and answers the ms (nil with no clock):
  `<label>[ (first)]: <ms> ms (<part> <ms>, ...) heap <+MB> MB[ (over the <N> ms budget)][ <extra>]`.
  `(first)` marks the label's first `Done` this session. `heap` is how the Lua heap (`collectgarbage("count")`) moved between the start and `Done`. A second `Done` writes nothing and answers nil.
- `kind` `"open"` checks the ms against `FRAME_BUDGETS.OPEN` (50), `"transition"` against `FRAME_BUDGETS.TRANSITION` (16); nil checks none. Over its budget, the line says so.
- **The counts are kept whether logging is on or not** (a timer is a clock read and a heap read, and an open is rare): per label, how many, the first, the last and the largest ms. With logging off no line is written.
- **No clock.** Where `debugprofilestop` is missing, the line says `no clock`, the parts carry their names alone, and only the count is kept.

### `D:TimingNote(what)`, `D:Timings()`, `D.TimingSection` (Since `DebugLogTiming` 1)

- `D:TimingNote(what)` records the host's last work, which a long-frame line names. Every `Done` notes its label.
- `D:Timings()` answers the kept counts, one fresh table per label (`label`, `count`, `first`, `last`, `max`; the ms fields nil with no clock), sorted by label.
- `D.TimingSection` is a diagnostics section, `fn(out)`: a host lists `{ "timing", D.TimingSection }` among its `diagnostics()` sections, and the report prints `<label>: <n>x, first <ms> ms, last <ms> ms, largest <ms> ms` per label, or `no timed opens this session`.

### The long-frame watch: `D:WatchLongFrames(ms)` (Since `DebugLogTiming` 1)

Watches for frames longer than `ms` (`true`: `LONG_FRAME_MS`, 100). One `OnUpdate`, set **only while the watch is wanted and logging is on**: `D:SetEnabled` turns it on and off with the flag, so it costs nothing per frame while logging is off. Each long frame writes `long frame: <ms> ms (last work: <what>, <ms> ms before the frame ended, heap <+MB> MB)`, adding `: the collector ran` when the heap dropped `GC_DROP_MB` (1) or more across the frame, and `no work noted this session` before any note. A long frame whose noted work is small is someone else's. `false` (or nil) stops the watch.

### New lib-level members (Since `DebugLogTiming` 1)

`FRAME_BUDGETS` (`{ FRAME = 16, OPEN = 50, TRANSITION = 16, STEP = 5 }`, the owner's budgets in ms, read-only), `LONG_FRAME_MS` (100) and `GC_DROP_MB` (1).

`tests/test_debuglog_timing.lua` (new) carries the cases; `tests/test_debuglog_diagnostics.lua` and `tests/test_debuglog_report.lua` re-pin `DebugLogDiagnostics` 18.

**What a consumer owes at its re-vendor:** re-pin a suite that pins `DebugLog` 25 or `DebugLogDiagnostics` 17; a host test that asserts the exact running-minors header sees `Stepper 1` in it. **To adopt** (LibKa0s#149): bracket each window's open and each transition with `D:OpenTimer(label, "open" | "transition")` and `t:Done()`, add `{ "timing", D.TimingSection }` to the diagnostics sections, and call `D:WatchLongFrames(true)` once at setup; a host's own timing module (Ka0s Item Search's `core/DebugTiming.lua`) is replaced by these.

## Also at version 26.18.2.6.1: a long report fills a step a frame (`PL-LK-X9`, X-9)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X9`, X-9 of its `01_AUDIT.md`). PrettyChat's Test report wrote 394 lines to the console in the click's frame, estimated at 15-40 ms in the client against the owner's 16 ms frame budget. Collecting a report's body is cheap; the console's per-line append is the cost. Both files were already at their branch minors (`DebugLog.lua` 26, `DebugLogDiagnostics.lua` 18, neither released), so no minor moves and the key stays 26.18.2.6.1.

- **Opt-in: the descriptor field `stepReports = true`** (new, read at each report). Without it every report writes in the caller's frame, as before. On scratch copies of every consumer's suite on this library, a default-on fill moved PrettyChat's five Test report cases and MultiMeters' ring case: each reads the console straight after a long report. So a host adopts the fill with its suite.
- **A short report is unchanged.** A report of `REPORT_SYNC_LINES` (100) lines or fewer, header included, writes in the caller's frame, as before.
- **A longer report on an opted-in console fills a step at a time.**
  - Its header is written in the caller's frame. The rest goes on a per-console queue, written through `LibKa0s-Stepper-1.0`: at most `REPORT_STEP_LINES` (50) lines a step, and no more than the step's 5 ms of clock, with one repaint a step.
  - The caller's frame still reveals the console, prints the one pointer line and returns the whole count. The pointer says what is still to come (`PL-LK-R2`): the new string `REPORT_QUEUED`, `<title>: N lines going to the debug console, K still to write. Use Copy to share it.`, in place of `REPORT_WRITTEN`'s "N lines written" while K lines are still queued.
  - While it fills, the status line reads `<n> / <max> lines  writing <k> more...` (the new string `REPORT_FILLING`).
- **Order.** The queue is first in, first out. A report made while another fills, even a short one, waits behind it, so two reports never interleave. Trace lines (`Add`, `Debug`) are not queued: one landing mid-fill sits between two report lines.
- **Combat, holds.** The fill steps in combat too (`combat = "run"`): the console is not protected, and a report the player asked for should not wait for a fight. A Stepper hold or skipped frame (a large load's) puts a step off a frame.
- **`D:CancelReport() -> n`** (new). For the host's standDown: it cancels the pending step, drops the rest and writes one `<n> report line(s) not written: stopped` line under the report's tag. Returns the lines dropped; with nothing filling it writes nothing and returns 0.
- **`Clear`, Copy and the diagnostics report.** `D:Clear()` drops a fill silently. `D:ShowCopy()` and `D:RunDiagnostics()` write the rest first, so Copy carries the whole report and the diagnostics report lands after it.
- **No timer.** On an opted-in console with no Stepper loaded or no `C_Timer.NewTimer`, a long report writes in the caller's frame, as every report did before.
- **New lib-level members:** `REPORT_SYNC_LINES` (100) and `REPORT_STEP_LINES` (50). The instance's `__reportPending`, `__reportStep`, `__dropReport`, `__flushReport` and `__statusNote` are private seams between the two files and `tests/perf.lua`.

Offline (`tests/perf.lua`, a 394-line report, an append costing 0.05 ms of wall clock for the client's): the `D:Report` call went from 22.0-22.2 ms with all 394 lines in its frame to 0.4-0.8 ms with one, and the fill took 8 steps of 50 lines, the largest 3.0-3.1 ms (`debuglog.reportLong`, `debuglog.reportFill`). `tests/test_debuglog_report_step.lua` (new) carries the cases.

**What a consumer owes at its re-vendor:** a degradation stub for the console gains `CancelReport` (a no-op answering 0: the library-absent report goes to chat in one go). On the scratch copies that is the only case that moves without `stepReports`: the DebugLog stub-parity case of LibKa0sSkinTester, PremadeGroupsFilterExtension and WhatGroup (twelve other hosts' parity cases already fail on this version's timing members, and six move no case). **To adopt** (X-9, the rollout): pass `stepReports = true` to `lib:New` and call `D:CancelReport()` from the host's standDown. A suite that reads the console straight after a report of more than 100 lines then lets the fill finish first (run the timers a frame at a time, or `D:ShowCopy()`), and one that pins the pointer line of such a report expects `REPORT_QUEUED`.

## What changed at version 25.17.2.6: the console fades (`LK-FADE`, LibKa0s#98)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FADE`, LibKa0s#98, the lead's call C4: every library-built window and HUD display fades with the defaults). `DebugLog.lua` moves 24 -> **25**; the other three files stay. `D:Show()` and `D:Hide()` go through LibKa0s-Widgets-1.0's fader (its document's *The fade*, `WidgetsFade.lua` 1) for the descriptor's `addonName`, so the console fades in and out with the host's General > Window setting (the defaults when the host registered none). `D:IsShown()` answers the logical state, false from the moment a fade-out starts, and `D:Toggle()` reads it, so a second press during the fade-out reverses it. The close mark and Escape already called `D:Hide()`. Under a Widgets copy with no fader (before v1.134.0) every call behaves as before: the fader is resolved at call time.

## What changed at version 24.17.2.6: the console folds to its title bar (`LK-139`, LibKa0s#139)

`DebugLogWindow.lua` moves 5 -> **6**; `DebugLog.lua`, `DebugLogDiagnostics.lua` and `DebugLogGates.lua`
do not move. No lib-level or instance member is added, so no host's degradation stub has a member to
gain. Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`, ruling D9 of its `M6_MINIMIZE_ROLLOUT.md`:
the library's debug console takes the stock minimize mark; the sim step panel does not, and the copy
window is carved out with every copy box (D7).

- **The mark.** The title bar passes LibKa0s-Widgets-1.0's `HeaderButtons` a `spec.minimize`
  (`WidgetsHeader.lua` 5), so the stock mark sits inward of settings: left to right **Copy, Clear,
  minimize, settings, close**. It draws the minimize art (glyph `-`) and says "Minimize window"
  while expanded, the `expand` art (glyph `+`) and "Expand window" while folded. With Core's 18 px
  close, `f.titleBarOffsets` reads `{ close = -6, settings = -30, minimize = -54, clear = -78,
  copy = -102 }` with the art and `copy = -126` with the words. The minimum width reads the marks'
  reach, so it grows by the mark's 24 px where the marks are the wider side.
- **The fold.** One `W.Fold` per console. Folded, the window takes its title bar's height (the bar
  and the edge above and below it, measured off the bar where the frame can say, else 32: the 30 px
  bar inside the 1 px edges) and the log, the scrollbar, the footer and the resize grip hide. The
  window itself stays shown, so its title bar still drags it and the toggle, the Diagnostics link and
  every mark still work. An expand gives back the height the fold left, so a size the grip set
  survives; the width is never touched. The console has no secure children, so it folds in combat.
- **The state is the session's.** The console keeps no persistent state of its own (its size and
  position live on the frame for the session and are never saved), so the fold keeps its own: no
  `get` or `set`. A hide and a show keep it; every session opens expanded. A fold writes no size and
  no position anywhere.
- **The title bar stays put.** The console is anchored at `CENTER` when it is built, so a click on
  the mark first pins the window by its top-left where it already is (`TOPLEFT` on `UIParent`'s
  `BOTTOMLEFT`, from `GetLeft`/`GetTop`) and then folds or expands. Where the frame cannot say where
  it is, nothing is re-anchored and the fold still runs.
- **Two frame fields** (**W6**): `frame.fold` (the Fold controller: `IsFolded`, `Set`, `Toggle`,
  `Apply`) and `frame.minimizeButton` (the mark, `hb.minimize`), recorded beside `frame.settingsButton`.
  A host's test may drive `frame.fold:Set(true)`; a call there does not pin the top-left, which only
  the click does.
- **Guarded, not floored.** Resolved at call time: a Widgets without `Fold` (older than
  `WidgetsHeader.lua` 5) builds the console as at `DebugLogWindow.lua` 5, with no mark and no fold.
  `NEEDS_WIDGETS` stays 7.

The cases are in `tests/test_debuglog_fold.lua`.

**What a consumer owes at its re-vendor:** a suite that pins `titleBarOffsets` re-pins Clear and Copy
one slot further in (Ka0s Bank Ledger's and Ka0s Panel Master's `tests/test_libka0s.lua`: Clear -78,
Copy -102), a suite that pins the console's title-bar order or minimum width re-pins it, and a suite
that pins `MODULES.DebugLogWindow` 5 re-pins 6 (Ka0s Loot History's `tests/test_libka0s_releases.lua`).
Nothing to adopt: every console carries the mark from the re-vendor on.

## What changed at version 24.17.2.5: the change gate counts what it held back (`LIB-CM-17`)

`DebugLogGates.lua` moves 1 -> **2**; `DebugLog.lua` stays at **24** (already moved on this branch by
`LKA-7`, below), and reads one more descriptor field. One lib-level constant and one descriptor field
are added; no instance member moves, so no host's degradation stub has a member to gain.

- **Descriptor field `unchangedSuffix`** (optional boolean, **24**, read only when `DebugLogGates.lua`
  is loaded): `true` makes `D.DebugChanged` count, per key, each identical call it holds back, and
  the line that finally writes ends with the count: `[Scan] 4 items (after 2 unchanged passes)`,
  `(after 1 unchanged pass)` for one. The comparison is on the line **without** the suffix, so a
  repeat of the suffixed summary is still a repeat. A call while logging is off returns before
  anything, so it is not a pass and counts nothing. The count is re-armed with the gate: `Clear()`,
  turning logging on, and `DebugForget(key)`. `DebugOnce` is untouched. Absent (or anything but
  `true`), `DebugChanged` writes exactly as at `DebugLogGates.lua` 1.
- **`lib.UNCHANGED_SUFFIX_FORMAT`** (**G2**): `" (after %d unchanged pass%s)"`, the count and `"es"`
  unless it is one. A host suite pins it with `Kit.assertLibraryConstant`.
- **Why.** debug-logging-§9's change-gated pass summary sometimes wants to say how long nothing
  changed, and `DebugChanged` compares the whole line, so a line carrying its own count would differ
  every pass. ConsumableMaster kept a gate of its own for exactly that, `KCM.DebugQuiet` (its audit
  CM-101).
- **What a host owes.** Nothing unless it adopts: pass `unchangedSuffix = true` to `lib:New` and
  route its counted summaries through `DebugChanged(key, tag, fmt, ...)`. Every `DebugChanged` line
  of that instance then carries the suffix after held passes. A suite pinning
  `MODULES.DebugLogGates` at 1 re-pins 2.

The cases are in `tests/test_debuglog_unchanged.lua`.

## What changed at version 24.17.2.5, too: the identity header names Export (`ISS-LK122`)

**No member change.** `DebugLogDiagnostics.lua` is at minor **17** on this branch already (`LKA-7`), so it does not move again. The new `LibKa0s-Export-1.0` (`Export`, [its document](../Export/version-1.1-docs.md)), the shared export serializer and modal (LibKa0s#122), joins the report's `LibKa0s running:` line in `tests/majors.lua` order, directly after `Widgets`: `Core`, `Tooltip`, `TooltipBlock`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Recipes`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `Export`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Export major prints the line it printed. `tests/test_debuglog_diagnostics.lua`'s *the running-minors header covers every major tests/majors.lua ships* holds the list to the manifest.

## What changed at version 24.17.1.5: the identity header names Recipes (Ka0s TradeCraft)

**No member change.** `DebugLogDiagnostics.lua` moves to minor **16** (the other three files unchanged, so the key moves 23.15.1.5 → 23.16.1.5). The new `LibKa0s-Recipes-1.0` (`Recipes`, [its document](../Recipes/version-1.1.1-docs.md)), WoW Forever's recipe table and gathering nodes moved from Ka0s Item Search (Ka0s TradeCraft's plan, Task 0b), joins the report's `LibKa0s running:` line, in `tests/majors.lua` order, directly after `ForeverDB`: `Core`, `Tooltip`, `TooltipBlock`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Recipes`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Recipes major prints the line it printed.

## What changed at version 23.15.1.5: the identity header names TooltipBlock (LibKa0s#124)

**No member change.** `DebugLogDiagnostics.lua` moved to minor **15** (the other three files unchanged, so the key moved 23.14.1.5 → 23.15.1.5). The new `LibKa0s-TooltipBlock-1.0` (`TooltipBlock`, [its document](../TooltipBlock/version-1-docs.md)), content written into a tooltip someone else owns (LibKa0s#124 part 1, `LK-124B`), joins the report's `LibKa0s running:` line, in `tests/majors.lua` order, directly after `Tooltip`: `Core`, `Tooltip`, `TooltipBlock`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no TooltipBlock major prints the line it printed.

## What changed at version 23.14.1.5: the identity header names Feed (Loot History #38)

**No member change.** `DebugLogDiagnostics.lua` moved to minor **14** (the other three files unchanged, so the key moved 23.13.1.5 → 23.14.1.5). The new `LibKa0s-Feed-1.0` (`Feed`, [its document](../Feed/version-1.1.1.1-docs.md)), the toast feed built for Ka0s Loot History #38, joins the report's `LibKa0s running:` line, in `tests/majors.lua` order, directly after `Toast`: `Core`, `Tooltip`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Feed major prints the line it printed.

## What changed at version 23.13.1.5: the identity header names Verdict (DropWatcher#19)

**No member change.** `DebugLogDiagnostics.lua` moved to minor **13** (the other three files unchanged, so the key moved 23.12.1.5 → 23.13.1.5). The new `LibKa0s-Verdict-1.0` (`Verdict`, [its document](../Verdict/version-1.1.1.1.1-docs.md)), the upgrade verdict engine promoted from Ka0s Drop Watcher for it and Ka0s Item Search (DropWatcher#19), joins the report's `LibKa0s running:` line, in `tests/majors.lua` order, directly after `ForeverDB`: `Core`, `Tooltip`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Verdict`, `Glow`, `Toast`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Verdict major prints the line it printed.

## What changed at version 23.12.1.5: the identity header names ForeverDB and prints its line (LibKa0s#105)

**No member change.** `DebugLogDiagnostics.lua` moves to minor **12** (the other three files unchanged, so the key moves 23.11.1.5 → 23.12.1.5). `SF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/` adds the new `LibKa0s-ForeverDB-1.0` (`ForeverDB`, [its document](../ForeverDB/version-1-docs.md)), and the report changes in two ways:

- The `LibKa0s running:` line lists it, in `tests/majors.lua` order, directly after `Item`: `Core`, `Tooltip`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Glow`, `Toast`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped.
- When that major runs in the client, the identity section ends with **one ForeverDB line**, read from its `Status()`: `ForeverDB: present=yes|no loaded=yes|no`, then `version=<TOC Version>` when the client knows the addon, then `build=<meta.build> hash=<meta.hash>` when it is loaded. For example `ForeverDB: present=yes loaded=no version=2026.11.24.46`. `Status()` never loads the data addon and is not gated on the client, so the line is printed on either client, says what is installed and loaded there, and **the report never loads ForeverDB** (`tests/test_foreverdb.lua` pins all three shapes and the load count). A host whose winning copy has no ForeverDB major prints no such line.

## What changed at version 23.11.1.5: the report seam, plain-text Copy and the console footer (LibKa0s#79, #90)

`LK-79` of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/` (design §3.5, research note R3, decisions D1 to D9). `DebugLog.lua` moves to minor **23**, `DebugLogDiagnostics.lua` to **11** and `DebugLogWindow.lua` to **5** (`DebugLogGates.lua` unchanged, and re-paired on the new shell), so the key moves 22.10.1.4 → 23.11.1.5. It carries the owner's ruling of 2026-11-08: a **report**, any multi-line read-out a player asks for (a dump, a list), goes to the debug console whether or not trace logging is on, the console opens if it is hidden, chat gets exactly one pointer line, a refusal writes no report, and without the library the stub prints the report in chat with no pointer. Ka0s Consumable Master's addon-local `DL.Report` and `SlashDump.Serialize` (its commit `9d2b26e`) are the reference this lifts.

**Two instance members, one lib-level member, one string.**

- **`D:Report(tag, title, fn) -> n`** (D11). `fn(out)` writes the body; `out(line)` is a plain function taking one line (any value, through the console's `safeToString`), and every line is collected before anything is written.
  - A body that writes nothing writes **nothing**, prints nothing, opens nothing and returns `0`: that is how a refusal or a usage line inside a report verb stays in chat, said by the verb itself.
  - Otherwise the report is a header, `<slash> <title>` (the descriptor's `slash`; the title alone with none), then the body, each line under `tag` (`Report` when `tag` is not a string) through the **ungated** append, so it lands with logging off. It is capped at the diagnostics cap (`DIAG_MAX_LINES` or `MAX_BUFFER - 100`, whichever is smaller, 1200 today), header included: past it, as much of the body as fits and one `<title> truncated: N line(s) omitted` line.
  - Then one repaint, `D:Show()` if the console is hidden, and **one** line through the descriptor's `print`: `D:Text("REPORT_WRITTEN"):format(title, n)`, `<title>: N lines written to the debug console. Use Copy to share it.` N counts the header (D8). It returns N.
  - A body that **raises** is caught (D2): what it collected is written, then one `<title> failed: <err>` line (kept even past the cap), and the pointer is still printed, so a broken report is visible and copyable.
  - It never touches the logging flag, either way (D7, unlike `RunDiagnostics`), and never clears. Body lines are **not** stripped as they are written: the view keeps their colors, and the buffer keeps Copy plain (below).
- **`D:Serialize(value, opts) -> lines, truncated`** and **`lib.Serialize(value, opts)`** (D11, D6). A value as report lines, written nowhere, so it composes with `out`: `for _, l in ipairs(D:Serialize(t)) do out(l) end`. Ka0s Consumable Master's serializer, ported: keys sorted numbers, then strings, then any other key; identifier keys bare, every other key bracketed (`[1]`, `["two words"]`, `[true]`); strings `%q` with the newline escape kept on one line; nested tables two spaces further in, closed by `}` at their key's indent; `{}` for an empty table, `{...}` past the depth cap, `<cycle>` for a table already on the current path (a table shared by two branches renders under both), and `<function>`, `<userdata>`, `<thread>` and, for a key, `<table>`. Past the line cap one `<indent>... truncated at N lines` line follows and `truncated` is `true`. `opts`: `maxLines` (400), `maxDepth` (6), `indent` (the first level's prefix, two spaces) and `sort` (`false` walks a table in its own order). **Secret-safe, more strictly than the original:** a value, key or table the client calls secret (`issecretvalue`, asked under `pcall`; a probe that raises counts as secret) renders as `<secret>` and is never formatted, compared, matched or walked, and a secret key sorts after every readable one. Every other scalar renders through the stringifier: the console's `safeToString` on the instance, Core's `SafeToString` on the library. Tables are read rawly (`next`, `rawget`), so no `__pairs` or `__index` runs. The sort is under `pcall`, and so is the whole walk: a raise keeps the lines so far and adds one `<indent><serialize failed: <err>>` line.
- **`lib.STRINGS.REPORT_WRITTEN`** (minor 23), the pointer, `%s: %d lines written to the debug console. Use Copy to share it.`, overridable through the descriptor's `L` like every other string.

**Copy is plain text** (minor 23, D3 to D5). Through minor 22 the stamp and the tag were colored on the view and plain in `buffer`, but the **message** was one string in both, so a colored report line pasted out of Copy as raw `|cffxxxxxx...|r`. Now `Add` (and so the gated sink, the gates and every report) hands the view the message as given and stores it in `buffer` stripped: color (`|cAARRGGBB`, `|r`), texture (`|T...|t`), atlas (`|A...|a`) and key (`|K...|k`) escapes removed, a hyperlink unwrapped to its text (`|Hitem:...|h[Name]|h` → `[Name]`), and `|n` turned into a space. `||`, the escaped pipe, survives as `||`, and a raw newline is kept (D5), so what a perf dump pastes is unchanged. A message with no `|` is stored exactly as before. `CopyText`, `LastLine`, `FindLine` and the line counter all read the plain text. The diagnostics report already wrote stripped lines and is unchanged; its strip is now the shell's one (`lib.__stripEscapes`, internal).

**The view keeps its colors across a skin switch** (Window minor 5, D3). An owned console rebuilds its log from the buffer on each of its owner's skin switches, and the buffer is plain now, so the shell keeps a private `__view` beside it: the colored message of each line that had one, at the same index, compacted and cleared with the buffer. The rebuild takes a line's message from `__view` while it still matches the buffered text, and the buffered text otherwise. `__view` is private (`__`), so it is no member of the surface and no stub carries it. A host test pins a color through the view itself, a recorder on the message frame's `AddMessage`, with no new public reader (D4).

**The status line is a Widgets footer** (Window minor 5; LibKa0s#90, `LK-90` of the same bundle, design §3.5, research note R1). WowAddonStandards v2.110.0 (standalone-windows, *The footer*) says a window the library draws builds its footer with `LibKa0s-Widgets-1.0`'s `Footer`, in the same release. Through minor 4 the console drew its own 16 px status line: a rule 8 px in from each side and the counter 3 px off the bottom. Now:

- The footer is `W.Footer(f)` (Widgets minor 27), 24 px (`FOOTER.HEIGHT`) across the console's bottom edge, with a one-pixel hairline that runs to the window's edge. It is built with **no owner** and an **empty left line**: no new string.
- The counter is the footer's right line, centered in its 24 px. It keeps the descriptor's **mono face** (`font`, `fontSize`; debug-logging-§11), owned or not, across every skin switch. That is why the footer takes no owner: an owned footer's `S.Text` would put the skin's body face on it at each switch.
- The counter is drawn in **`text.muted`**, the footer's color (anti-pattern #118), where it drew `log.count`. Every skin but Ka0s Default already aliases `log.count` to `text.muted`, so the visible move is Ka0s Default and an unowned console, 0.60 to 0.70 gray. `log.count` stays defined as skin data and is no longer read by the console.
- An owned console hands the hairline to `S.Divider`, as it did the old rule. An unowned one draws Widgets' Ka0s Default `divider`.
- The resize grip is built **on the footer** (Core minor 10's `gripParent`, which is what the footer's own `opts.resize` does), in its corner, and the footer's grip inset (`FOOTER.GRIP`, 22, the inset the counter already had) keeps the counter clear of it. Without the grip (a Core with no `MakeResizable`) the counter sits `FOOTER.PAD` (8) from the corner.
- The window keeps its **700 × 344** default (debug-logging-§1) and its **four-line minimum**, now over 24 px of footer: `30 + 6 + 4 × (fontSize + 2) + 24 + 4`, 112 at the default font size (104 through minor 4). The log and the scrollbar end `FOOTER.HEIGHT + 4` above the bottom, so the visible log loses 8 px at any size.
- **The handles stay**: `f.lineCount` is the footer's right line (the shell's `UpdateStatus` writes it, unchanged), `f.statusDivider` is its hairline, and `f.footer` is the footer. Resolved at call time and guarded: a Widgets without `Footer` (a load failure, since every payload that carries this file carries Widgets 27) builds a console with no counter, which `UpdateStatus` already tolerates. Cases in `tests/test_debuglog_footer.lua`.

**The identity header names Tooltip** (Diagnostics minor 11, the same bump; LibKa0s#92, `LK-92A` of the same bundle). The new `LibKa0s-Tooltip-1.0` is added to the report's `LibKa0s running:` line, in `tests/majors.lua` order, directly after `Core`: `Core`, `Tooltip`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `Glow`, `Toast`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped. No member change.

**What a host owes at its re-vendor** (D9):

- **Its library-absent DebugLog stub gains `Report` and `Serialize`**, because `Kit.assertSurfaceParity` compares the stub against the instance by name: 14 hosts have that case (R9 C4). The stub streams the report to chat with no pointer, the ruling's library-absent arm, and answers a serialize with one line. Both are methods:

  ```lua
  Report = function(_, _, _, fn)    -- library absent: the report in chat, no pointer
    local n = 0
    if type(fn) == "function" then
      fn(function(line) n = n + 1; NS.Print(NS.SafeToString(line)) end)
    end
    return n
  end,
  Serialize = function(_, v) return { NS.SafeToString(type(v) == "table" and "<table>" or v) } end,
  ```

  (`NS.Print` and `NS.SafeToString` stand for the host's own tagged printer and stringifier.) This is the opposite of `RunDiagnostics`' library-absent arm, which writes nothing and prints one line, because a report is the read-out the player asked for by name, tens of lines, and chat is the only place left to show it.
- **A host suite that pinned a color code in a console line read from `buffer`** (`D.buffer`, `LastLine`, `FindLine`, `CopyText`) re-pins it on the plain text, and pins the color through the view. Ka0s Consumable Master's three cases in `tests/test_slash.lua` are the only ones measured (R3).
- **A host suite that pinned the console's counter color or its status-line geometry** (0.6 gray, `log.count`, the 16 px line, the 104 px minimum height) re-pins it on the footer's (`text.muted`, 24 px, 112). No sibling's suite or code reads `statusDivider` or `lineCount` outside `libs/` (R1).
- **Nothing else.** Moving a report verb onto `D:Report`, Consumable Master's one-line lift of its `DL.Report` among them, is adoption, owed by the standard's rule, not by the re-vendor.


## Also at version 23.11.1.5: the title bar's marks are Widgets' `HeaderButtons` (`LK-86`, LibKa0s#86)

Still `DebugLogWindow.lua` minor **5** and `DebugLog.lua` minor **23** (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7, R9 C2).

- **The marks.** The console's title bar is LibKa0s-Widgets-1.0's `HeaderButtons` (`WidgetsHeader.lua` 1): left to right **Copy, Clear, settings, close**, one size and one pitch (6 px), the art out of the host's copy where `addonName` answers it, else the COPY and CLEAR words and the settings glyph `*`. Settings sits beside the close, so `f.titleBarOffsets` reads `{ close = -6, settings = -30, clear = -54, copy = -78 }` with the art and `copy = -102` with the words (Core's 18 px close). `f.settingsButton` and `f.headerButtons` are recorded beside `f.closeButton`, `f.clearButton` and `f.copyButton`; an owned console's `S.Header` places the marks HeaderButtons laid.
- **A tooltip on every title-bar control** (smoke round 1's `SR-L2`, ruling 3 of `SR1_SMOKE_ROUND1.md` in the same bundle, superseding R9 C2's "no tooltips"): Copy, Clear, settings, the Debug toggle and the Diagnostics link show `COPY_TIP` ("Copy the log"), `CLEAR_TIP` ("Clear the log"), `SETTINGS_TIP` ("Open settings"), `TOGGLE_TIP` ("Turn debug logging on or off") and `DIAGNOSTICS_TIP` ("Write a diagnostics report to this console"), new `lib.STRINGS` read through `D:Text` on each hover, so the descriptor's `L` overrides each (rawget); the close shows LibKa0s-Tooltip-1.0's `CloseTip(addonName)`, "Close". Each is owned by its control at `ANCHOR_NONE`, in an owned console's `gtip.title`, and attached ABOVE the control (`SR-L1`), so it no longer sits on the log's first line, which was R9 C2's reason.
- **One paint path.** Every mark, the words included, paints `icon.tint` at rest and `text.link` under the pointer (Ka0s Default's 0.7 gray and orange with no owner; `icon.hot`, white, in the first cut, until smoke round 1's `SR-L3` below), where the console's own Copy and Clear drew `text.muted` and `text.accent`.
- **The Diagnostics link is a title-bar control like the marks** (`SR-L3`, ruling 4 of `SR1_SMOKE_ROUND1.md` in the same bundle): `icon.tint` at rest and `text.link` under the pointer, where it drew `text.link` at rest and `text.linkHot` hot (DebugLog 16's two oranges, `1, 0.5, 0` and `1, 0.72, 0.28`). The close rests in `icon.tint` too (every skin's `close.rest`) and keeps `close.hot`. The Debug ON/OFF toggle keeps `sem.on` / `sem.off` and its `text.accent` hover: its color carries its state. `text.linkHot` stays a schema token; the console no longer reads it.
- **What settings opens.** The descriptor's new optional **`onSettings`**, else the addon's registered opener, LibKa0s-Core-1.0 minor 18's `OpenSettings(addonName)`, which the launcher fills. The console stays open. The copy window's settings mark (Widgets' `CopyWindow` minor 6) is handed the same `onSettings`.
- **The minimum width** reads the marks' reach, so it grows by the settings mark's 24 px where the marks are the wider side.
- Without Widgets' `HeaderButtons`, the bar carries the close alone.

**What a consumer owes at its re-vendor:** a suite that pinned `titleBarOffsets`, the console's minimum width, Copy and Clear's colors or the Diagnostics link's (orange at rest) re-pins it, and one that pinned that hovering a console control shows nothing re-pins that; none is known outside this repo.

## What changed at version 22.10.1.4: the identity header names WaypointArrow

**No member change.** `DebugLogDiagnostics.lua` moves to minor **10** (the other three files unchanged, so the key moves 22.9.1.4 → 22.10.1.4). The new `LibKa0s-WaypointArrow-1.0` (`WaypointArrow`, `WaypointArrowSettings`) is added, and the report's `LibKa0s running:` line now lists it, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `Glow`, `Toast`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no arrow module prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked for this, as it did for Callout at version 22.9.1.4.

## What changed at version 22.9.1.4: the identity header names Callout

**No member change.** `DebugLogDiagnostics.lua` moves to minor **9** (D9; the other three files unchanged, so the key moves 22.8.1.4 → 22.9.1.4). v1.96.0 adds `LibKa0s-Callout-1.0` (`Callout`), and the report's `LibKa0s running:` line now lists it, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `Glow`, `Toast`, `Callout`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Callout module prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked for this, as it did for Role at version 22.8.1.4.

## What changed at version 22.8.1.4: the identity header names Role

**No member change.** `DebugLogDiagnostics.lua` moves to minor **8** (D8; the other three files unchanged, so the key moves 22.7.1.4 → 22.8.1.4). v1.95.0 adds `LibKa0s-Role-1.0` (`Role`), and the report's `LibKa0s running:` line now lists it, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `Glow`, `Toast`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Role module prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked for this, as it did for IconBrowser at version 22.7.1.4.

## What changed at version 22.7.1.4: the identity header names IconBrowser

**No member change.** `DebugLogDiagnostics.lua` moves to minor **7** (D7; the other three files unchanged, so the key moves 22.6.1.4 → 22.7.1.4). v1.86.0 adds `LibKa0s-IconBrowser-1.0` (`IconBrowserSources`), and the report's `LibKa0s running:` line now lists it, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `Glow`, `Toast`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no icon browser prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked for this, as it did for Charts at version 22.6.1.2.

## What changed at version 22.6.1.4: the console's header on the band (`R5-L3`)

`DebugLogWindow.lua` moves to minor **4** (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, feedback item 5 and the lead's call 6). No member moves. A console whose owner is a registered skin owner hands its header to the facade's `S.Header`: the drag bar takes the band's rect (`S.Band`), and the title, Copy, Clear, Close and the logging toggle are anchored to the band at y 0, at the offsets they were built at, so they sit on the band's middle under any edge and on EllesmereUI's 25 px bar. The title stays centered; the bar's two ends hold its controls. The frame records `f.closeButton` and `f.titleBar` beside `f.clearButton` and `f.copyButton`. A console with no skin owner, a host `skin` table or a host `applySkin` is as it was. The band itself shows on every owned console from SkinPaint minor 18.

## What changed at version 22.6.1.3: no line under the console's title (`R4-SEP`)

`R4-SEP` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/` (the owner's "no separator line below header", image 28). `DebugLogWindow.lua` minor **3** is not yet shipped, so no minor moves, and no member moves. The console no longer makes `frame.divider`, the 1px rule under its title bar: `frame.divider` is nil, and `Core.ApplySkin` hides any `frame.divider` it meets (Core minor 15). The status rule over the footer, `frame.statusDivider`, stays. **Hosts owe**: a host `applySkin` that tints `frame.divider` guards on it being there (BankLedger's and Loot History's do: `if f.divider then`); a host test that asserted the console's divider asserts its absence.

## What changed at an earlier step of this version: one title bar shape (`FS-L9`)

Cause L9 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, the library's half. **`DebugLogWindow.lua` moves to minor 3.** The title bar is 30 high, the skin's `title.height` and the band `S.Shell` paints, not 26, so the log and the minimum height move 4 px. The title stays centered under every skin: the bar's two ends hold its controls. No member moves.

`Since` in the tables below is the DebugLog minor in which the member first appeared; a `Since` of
**D1** is `DebugLogDiagnostics.lua` minor 1, the secondary file version 14.1 added, **D2** its
minor 2, **D3** its minor 3, **D4** its minor 4, **D5** its minor 5, **D6** its minor 6, **D7** its minor 7, **D8** its minor 8 and **D11** its minor 11; a `Since` of **G1** is `DebugLogGates.lua` minor 1, the secondary file version 18.2.1 added; **W1** is `DebugLogWindow.lua` minor 1, the secondary file version 22.4.1.1 added, **W2** its minor 2, **W5** its minor 5 and **W6** its minor 6.
Minors 1 and 2
were never tagged, so a `Since` of 1 or 2 means "present for as long as any consumer could have had
this major".

## What this major is

The on-screen debug console: a movable window with a color-coded log, a copy box, a plain-text
buffer, and the one seam that turns logging on and off.

It exists because the console is the most-duplicated thing in the collection — seven hand-transcribed
copies of a window the standard already specifies down to the hex codes, drifting one digit at a
time. What is genuinely per-addon is only the *content* of what gets logged, so everything else lives
here and the host supplies a descriptor.

Two decisions are worth stating up front, because both look like details and neither is:

- **The enable flag is not stored here.** The host owns it, and the library reads and writes it
  through the required `isEnabled`/`setEnabled` pair. A library keeping its own copy would leave two
  truths about whether logging is on, and the host's is the one its slash command and its settings
  panel read.
- **Every frame is per-instance**, and every frame global is derived from the descriptor's `name`. A
  lib-level singleton would give two addons one console — and, worse, one `UISpecialFrames`
  registration, so Esc would close whichever window registered last.

It depends on LibStub and on no addon framework. As of this version it depends on **two** sibling
majors rather than one — `LibKa0s-Core-1.0` and `LibKa0s-Widgets-1.0` — and returns before
`NewLibrary` if either is missing or below the minor it needs.

## What changed at version 24.17.2.6

**Lint only; the contract does not move.** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `DebugLog.lua` (minor 24) and `DebugLogDiagnostics.lua` (minor 17), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from the previous version's only in the minor.

## What changed at version 22.5.1.1

**No member change. The identity header names the new major** (`DebugLogDiagnostics.lua` minor
**5**, D5; the other three files unchanged, so the key moves 22.4.1.1 → 22.5.1.1). v1.79.0 adds
`LibKa0s-Toast-1.0` (`Toast`), and the report's `LibKa0s running:` line now lists it, in
`tests/majors.lua` order: `Core`, `Env`, `Compat`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`,
`Glow`, `Toast`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `Perf`,
`Sim`. A major absent from the client is still skipped, so a host whose winning copy has no Toast
prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked for
this, as it did for Skin at version 21.4.1.

**What a host must change: nothing.** A host suite that parses the line reads one more entry, in the
same `File minor` form, and a host suite that pins `DebugLogDiagnostics 4` re-pins it at 5.

## What changed at version 22.4.1.1

**No member change. The window peels to a fourth file, and it follows the console's skin owner**
(`DebugLog.lua` minor **22**, `DebugLogWindow.lua` minor **1**, W1; the key moves 21.4.1 → 22.4.1.1;
LK-09 of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`).

- **`DebugLogWindow.lua`, a new file.** `DebugLog.lua` entered `layout-§1`'s 1000-1500 band at minor
  21 (1008 lines), and its disposition named the seam and the trigger: the next minor that adds a
  window feature peels `EnsureFrame`, the drag bar and their chrome helpers. The skin owner is that
  feature, so the window moved first, unchanged, to a file paired on the shell's minor
  (`__windowMinor` / `__windowShellMinor`), and the owner was added there. The shell keeps the
  handle: the window file builds the frame through the internal `lib.__buildConsole(D, ctx)` and hands
  it over the moment it exists, so a raise later in the build still leaves a window that is hidden,
  Esc-wired and never built twice. A payload without the file has consoles that never build a window;
  logging still lands in the buffer. `DebugLog.lua` is 663 lines, `DebugLogWindow.lua` 575.
- **The skin owner.** The console's `addonName`, once that addon called LibKa0s-Skin-1.0's
  `RegisterOwner` (asked through Core's `__SkinFacade` when the window is built; no floor on the Skin
  major), and only when the host passed neither `skin` nor `applySkin`, which keep owning the whole
  skin job. An owned console's window is handed to the owner's facade (`Core.ApplySkin(f, nil,
  owner)`, so `S.Shell`: backdrop, edge, title; no divider since `R4-SEP`), its scrollbar to `S.ScrollBar` (the track and
  thumb it draws) and its status rule to `S.Divider`. Every other color it draws comes from one
  palette read from the owner's tokens: the Copy / Clear controls (`text.muted` or `icon.tint` at rest,
  `text.accent` under the pointer), the Diagnostics link (`text.link`, `text.linkHot`), the toggle
  (`sem.on`, `sem.off`, `text.accent` under the pointer), the line counter (`log.count`) and each log
  line: the stamp in `log.ts`, the tag in `log.tag`, the message in `log.text` (the message frame's
  `AddMessage` color). The buffer stays plain. On each of the owner's skin switches the palette is
  refilled and everything it drew is recolored, and the visible log is rebuilt from the buffer in the
  new colors (a message frame cannot recolor a line in place). The copy window is handed no
  `applySkin`, so `CopyWindow` paints it for the same owner (its scrollbar and its `win.bgDense`).
  Ka0s Default's tokens are the constants below (SkinDefs minor 4), so an owned console on Ka0s
  Default draws what an unowned one does.
- **Without an owner nothing moves.** An unregistered `addonName`, none, a host `skin` or `applySkin`,
  and a client without the Skin major build the console with the same paint calls as version 21.4.1,
  call for call (`tests/test_tool_windows_skin.lua`).

**What a host must change: nothing.** An adopter registers its owner (`Skin:RegisterOwner(addonName,
...)`) and passes the same name as `addonName`, which every Ka0s host already does.

## What changed at version 21.4.1

**No member change. The identity header names the new major** (`DebugLogDiagnostics.lua` minor
**4**, D4; `DebugLog.lua` and `DebugLogGates.lua` unchanged, so the key moves 21.3.1 → 21.4.1).
v1.78.0 adds `LibKa0s-Skin-1.0` (`Skin`, `SkinDefs`), and the report's `LibKa0s running:` line now
lists it, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Lifecycle`, `Bus`, `Schema`,
`Pool`, `Item`, `Glow`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`,
`Perf`, `Sim`. A major absent from the client is still skipped, so a host whose winning copy has no
Skin prints the same header as before. `tests/test_debuglog_diagnostics.lua` is the gate that asked
for this: it fails, naming the file, when a major `tests/majors.lua` ships is missing from the header.

**What a host must change: nothing.** A host suite that parses the line reads two more entries, in
the same `File minor` form.

## What changed at version 21.3.1

**No member change. The console is toplevel and re-raises a shown StaticPopup** (`DebugLog.lua`
minor **21**; `DebugLogDiagnostics.lua` and `DebugLogGates.lua` unchanged, so the key moves
20.3.1 → 21.3.1). Through the previous version the window was DIALOG but not toplevel, so a click on it did not bring it in front of a DIALOG peer such as the Settings panel the Test button opens it from, and a window shown after a Blizzard confirmation (a *Reset all settings* StaticPopup) could cover that confirmation (frame-layering-§1 T6 and §4; XS-06, XS-08; the 2026-10-24 strata review, STRATA_MODEL LK-01).

- **Toplevel.** `EnsureFrame` calls `frame:SetToplevel(true)` beside its `SetFrameStrata("DIALOG")`,
  so a click on the console raises it among its DIALOG peers, and a click on the peer raises that
  back. It is still clamped to the screen.
- **A shown confirmation stays on top.** The console's `OnShow` hook, which already refreshed the
  header and ran `onVisibilityChanged`, now also calls `LibKa0s-Core-1.0`'s `RaiseStaticPopups()`
  (Core minor 12), read at call time and only when it is a function. **No Core floor moves**
  (`NEEDS_CORE` stays 1): with an older vendored Core the console shows exactly as before and raises
  nothing.
- **The copy window is excluded.** `Widgets.CopyWindow`, the copy window the console opens, is **not** made toplevel and does not re-raise: it already sits one strata above its DIALOG opener (FULLSCREEN), and a toplevel FULLSCREEN window would rise over a host's own FULLSCREEN modal band on show (XS-12). Widgets does not move.

**What a host must change: nothing.** A host whose own surface sits at DIALOG or above records in
its LAYERS comment that the console can cover it (a click on the console now raises it over a
DIALOG peer).

## What changed at version 20.3.1

**No member change.** Two things move, and `DebugLogGates.lua` is unchanged.

**The identity header names the two new majors** (`DebugLogDiagnostics.lua` minor **3**, D3;
LibKa0s#54, LibKa0s#56). The report's `LibKa0s running:` line lists every file of every major on a
list written into the file, since LibStub cannot enumerate what it holds. v1.75.0 adds two majors,
`LibKa0s-Glow-1.0` (`Glow`) and `LibKa0s-Sim-1.0` (`Sim`, `SimTimeline`, `SimPanel`), and the list
now carries both, in `tests/majors.lua` order: `Core`, `Env`, `Compat`, `Lifecycle`, `Bus`,
`Schema`, `Pool`, `Item`, `Glow`, `Media`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`,
`Perf`, `Sim`. A major absent from the client is still skipped, so a host that loads neither prints
the same header as before. `tests/test_debuglog_diagnostics.lua` now fails, naming the file, when a
major `tests/majors.lua` ships is missing from the header, so the next major cannot be left out
silently. This version was briefly keyed 20.2.1 on the release branch; no release carried that key.

**Comment-only in `DebugLog.lua`** (LibKa0s#57). `DebugLog.lua` moves to minor **20**
so a corrected copy wins the LibStub race. `makeIconButton`'s docblock said the text buttons (the ×, CLEAR and COPY) are "what an
install missing the art gets". They are what a host that never passes `addonName` gets and what a
host without the Media module gets. A host that passes its name but whose copy lacks the art gets a
**blank** control, because `Media.Icon` answers a path from the catalog and never checks that the
file exists, so the text fallback never runs. `close`, `copy` and `clear` are the host's to declare
on its `LibKa0s icons:` line (`library-stack-§7`'s icon subset; the library-drawn table in
[docs/releasing.md](../../releasing.md)).

## What changed at version 18.2.1

**Change gates on the instance, re-armed by the console, and an `onClear` hook.** `DebugLog.lua`
moves to minor **18** and a third file joins the major, `DebugLogGates.lua` minor **1**, loaded after
`DebugLogDiagnostics.lua` (so the version key gains a component: 17.2 → 18.2.1). No floor moves. Gap
G2 of the 2026-09-30 debug-gaps run: five hosts had hand-rolled a "log once" or "log on change"
helper for timer-driven paths (MultiMeters' `NS.DebugSteady`, PanelMaster's `NS.DebugOnce`, KickCD's
list signatures, PartyFrameEnhanced's memos, ConsumableMaster's `KCM.DebugQuiet`), and none of them
was re-armed by the console's Clear, because Clear offered the host no hook. A cleared console
stayed silent until the next change, and a reader took "nothing written" for "nothing happening".

| | | Since |
|---|---|---|
| `DebugOnce(key, tag, fmt, ...)` | Writes the line the first time per `key` per arming, and answers `true`; every later call with that key writes nothing and answers `false`. | **G1** |
| `DebugChanged(key, tag, fmt, ...)` | Writes the line when it (tag and formatted text) differs from the last line written for `key`, and answers `true`; an identical line is held and answers `false`. Going back to an earlier value is a change. | **G1** |
| `DebugForget(key)` | Re-arms one key in both gates, so its next `DebugOnce` and its next `DebugChanged` both write. The others keep their memory. | **G1** |
| Gated as `Debug` is | Logging off, both gates return `false` at once, stringify nothing and **remember nothing**, so a key is never spent on a line nobody saw. Logging on, they format exactly as `Debug` does: every argument through the descriptor's `safeToString`, a `pcall`'d format and the same fallback line. | **G1** |
| Re-armed by the console | `Clear()` and turning logging on (`SetEnabled(true)`) wipe both gates' memory, so a fresh console or a fresh session hears every gated line again. Turning logging off does not; nothing is remembered while off anyway. | **18** |
| Plain functions | Like `Debug`, not methods: a host binds them bare (`NS.DebugOnce = D.DebugOnce`) and calls them with the key first. Calling one with a colon passes the instance as the key. | **G1** |
| Keys | Any value the host owns (a window id, a frame, a list name). A `nil` key is a key of its own rather than a raise. A key must not be a combat secret, since it indexes a table. | **G1** |
| `lib.GATE_MAX_KEYS` | **256**. Past this many keys in one gate, that gate is wiped before the next key is stored: the cost is a repeated line, never growth for a whole session. | **G1** |
| `onClear` | A new descriptor field, `function()`. `Clear()` calls it after the buffer and the gates are wiped, under `pcall`: a raise costs one `[Debug] onClear raised: <error>` line, not the Clear. Not called by `SetEnabled`. For a host that keeps a gate of its own. | **18** |

**The at-enable queue** (gap G4 of the same run). debug-logging-§8 asks for dependencies "once at
enable", and the flag is session-only and off at login by design, so a state line written from
`OnEnable` through `Debug` is gated off and never lands. The Launcher's LibDataBroker / LibDBIcon
lines were exactly that ([Launcher version 5](../Launcher/version-5-docs.md) now writes them here
through its `debugAtEnable` field).

| | | Since |
|---|---|---|
| `DebugAtEnable(tag, fmt, ...)` | Logging on: writes the line at once and answers `true`. Logging off: builds the line **now**, holds it and answers `false`; `SetEnabled(true)` writes every held line, in the order written, after its `[Debug] logging enabled` bracket and the host's `[Init]` summary. A plain function, bound bare like `Debug`. | **G1** |
| For state, not events | A dependency found or missing, a registration, a mode chosen at load. The line says what the state was when it was written; an event held this way would land out of time. It is the one member that stringifies with logging off, and it is meant for a handful of calls at enable, not a hot path. | **G1** |
| One-shot | A held line is written once, at the next enable edge; turning logging off and on again does not repeat it. A line identical (tag and text) to one already held is held once, so a `Register` retried at login is one line. `Clear()` neither drops nor flushes the queue. | **G1** |
| `lib.AT_ENABLE_MAX` | **32**. The first 32 held lines are kept; every later one is dropped and counted, and the flush ends with one `[Debug] at-enable queue full: <n> later line(s) dropped` line. The count goes with the flush. | **G1** |

**What a host must change: nothing, unless it adopts.** No existing member or behavior moves, and a
host that passes no `onClear` sees `Clear()` exactly as version 17.2 had it. The instance gains four
members, so **a host's library-absent DebugLog stub gains `DebugOnce`, `DebugChanged`,
`DebugForget` and `DebugAtEnable`** for its surface-parity case (each answering `false`, or nothing).
To adopt: replace the hand-rolled helper with the gates, or pass `onClear` to re-arm the one kept,
drop any host line that only re-armed on the enable edge, and route state lines written at enable
(the Launcher's `debugAtEnable` among them) through `DebugAtEnable`.

## What changed at version 17.2

**A report run turns debug logging on for the session.** `DebugLogDiagnostics.lua` moves to minor
**2** and `DebugLog.lua` to minor **17**, and the floors do not move. The owner's call of 2026-09-30,
made on the AuraMaster preview of the Diagnostics link, is that running the report (the
`diagnostics` word, either slash form, and the console's link) also turns `/<prefix> debug on` for
the session, so the player's next reproduction is traced; the Ka0s WoW Addon Standard v2.71.0
rewrites `debug-logging-§14` to match.

| | | Since |
|---|---|---|
| The run | `RunDiagnostics(spec?)`, when the host's flag reads off, first calls `D:SetEnabled(true)`, the flag's one seam, and then builds and writes the report. So the console holds, in order, the `[Debug] logging enabled` line, the descriptor's `[Init]` summary and the report, whose identity header prints `debug logging: on`; the chat carries `SetEnabled`'s color-coded ack before the report's own `DIAG_WRITTEN` line. The returned count is still the report's lines alone. | **D2** |
| Already on | Nothing is called: no second enable line, no second summary, no ack. | **D2** |
| Never off | A run never turns logging off, opted out or not. | **D2** |
| `diagnosticsEnablesLogging` | A new descriptor field. `false` opts the host out: the run writes the report through the ungated append with logging off and leaves it off, as version 16.1 did. Read at every run, not at `New`. Only `false` opts out; `nil`, `true` or anything else keeps the default. | **17** |
| `BuildDiagnostics(spec?)` and the sections | Unchanged: building the report writes nothing and never touches the flag, and a section reads state only. The enable belongs to the run. | D1 |
| The link and `DebugVerb("diagnostics")` | Both run `RunDiagnostics()` with no argument, so both turn logging on exactly as the slash word does. Neither changed code; the link's comment in `DebugLog.lua` and the descriptor's field list did, which is why `DebugLog.lua` moves to 17. | **17** |

**What a host must change: nothing in its code.** No instance member is added or removed, so no
degradation stub changes and the member manifest differs from 16.1's in its version key alone. A host
suite that asserts a report leaves logging off, or counts `#buffer` or the chat lines after a run with
logging off, re-pins: two more console lines and one more chat line. The kit's diagnostics contract
(kit revision 34) says the same through the host's own dispatcher; a host that opts out declares
`Kit.diagnostics.enablesLogging = false` to match its descriptor.

## What changed at version 16.1

**A Diagnostics link in the title bar.** `DebugLog.lua` moves to minor **16**; `DebugLogDiagnostics.lua`
stays at **1**, and the floors do not move. `/<prefix> diagnostics` is a must-have in every addon
(`debug-logging-§14`), so the console puts it one click away: an orange **Diagnostics** control beside
the Debug On/Off toggle, top left.

| | | Since |
|---|---|---|
| The link | Plain text, no button art: `GameFontNormalSmall`, orange at rest (`1, 0.5, 0`), `1, 0.72, 0.28` under the pointer, back to orange on leave. A click runs `D:RunDiagnostics()` with no argument, which is what the slash word runs: ungated, the report lands while logging is off, and at this version the flag is never read or written (from 17.2 the run turns logging on first; see *What changed at this version*). | **16** |
| Its anchor | `LEFT` to the `RIGHT` of the toggle's font string (`frame.debugToggle`), 10 px, not to the toggle's 80-wide button, so the gap after the word holds for both `Debug: ON` and `Debug: OFF`. It sits one frame level above the toggle's button, which runs on under it. | **16** |
| When it is drawn | Only when the instance has `RunDiagnostics`, which is when `DebugLogDiagnostics.lua` loaded and installed the report. Without it the title bar is version 15.1's. | **16** |
| `lib.STRINGS.DIAGNOSTICS` | `"Diagnostics"`, the link's label, overridable through the descriptor's `L` as `COPY` and `CLEAR` are. | **16** |
| `frame.diagnosticsButton` | The link, recorded on the console frame beside `frame.clearButton` and `frame.copyButton`, for a host's own tests; `nil` when it is not drawn. | **16** |

**The minimum width counts it.** The left control group was the toggle's slot (8 + 80); with the link
it runs to the link's right edge: 8, plus the wider of the two toggle words, plus the 10 px gap, plus
the link's own width, and never less than the 8 + 80 slot. Each width is the font string's when the
client can say and 7 px per byte otherwise, so headless it is 8 + 70 + 10 + 77 = 165, wider than
either right group (118 with the words, 72 with the icons), and the minimum is
`2 × (165 + 6) + title`. It is still never above 700.

**What a host must change: nothing.** No instance member moves, so no degradation stub does; the
member manifest gains nothing (`STRINGS` is one table). A host suite that pins the console's minimum
width, or counts the frames the title bar builds, re-pins with the link in.

## What changed at version 15.1

**The console is resizable.** `DebugLog.lua` moves to minor **15**; `DebugLogDiagnostics.lua` stays at
**1**, and the floors do not move (`NEEDS_CORE = 1`, `NEEDS_WIDGETS = 7`). No member, descriptor
field or string is added or removed, so the member manifest differs from 14.1's in its version key
alone. The console still opens at **700 × 344**, and a grip in its bottom-right corner, from
`LibKa0s-Core-1.0`'s `MakeResizable` (Core minor 9), sizes it on both axes. Its copy window resizes
too, as every `Widgets.CopyWindow` does from Widgets minor 11 (see that major's
[version 11.3](../Widgets/version-11.3-docs.md)).

- **The minimum width is the title bar's arithmetic**: the centered title and the wider of the two
  control groups, with `PAD` (6) between them, on both sides. The left group is the header toggle
  (8 + 80). The right group runs to Copy's left edge: 54 + 18 = 72 with the icon controls, 78 + 40 =
  118 with the text ones. The title's width is its font string's when the client can say, else 7px
  per byte. It is never above 700, so a long title cannot leave the window below its own minimum.
- **The minimum height** is the title bar, the status bar and four lines of the log:
  `26 + 6 + 4 × (fontSize + 2) + 16 + 4`, which is 100 at the default font size.
- **The maximum** is the size of `UIParent`, and `SetClampedToScreen` keeps the window on it.
- **On a resize** the message frame, the scrollbar and the status bar follow their anchors, and the
  title-bar controls stay where they are (they are anchored to the bar's right edge, the toggle to
  its left). What does not follow on its own is the scrollbar's range and the line counter, and a
  resize runs `UpdateScrollBar()` and `UpdateStatus()` for them. The buffer and the scroll position
  are not touched.
- **The line counter clears the grip.** The grip is 16 px square, 1 px in from the corner and ten
  levels above the console, so the counter's right inset moves from 10 to **22** px; at 10 its last
  digits were drawn under the grip's art. The inset is the same with or without the grip.
- **Guarded, not floored.** The console calls `MakeResizable` only when the Core it finds has it;
  on an older Core it is today's fixed window, and the rest of the console is unchanged.

**The size is session state and lives on the frame.** Each window is built once and kept, so a
size the player drags to survives a hide and a show: nothing stores it and nothing reapplies the
default on a later show. It is never written to SavedVariables (`debug-logging-§1` forbids a host to
save it either), and a `/reload` rebuilds the window at its default.

**The client's layout cache, and what was found about it.** The client keeps `layout-local.txt` for
frames the player moved or sized. `StartMoving` and `StartSizing` both mark a frame *user-placed*,
and a named user-placed frame has its anchor and its size written to that cache at logout and put
back when a frame of that name is created again. Every window here is named, and the drag each has
always had goes through `StartMoving` and never clears the flag, so a **dragged** window is
user-placed today. That is unchanged: position behaves exactly as it did. What the grip prevents is
a resize making a window user-placed that a drag had not, which is the one route by which a chosen
size could reach the next session: it reads `IsUserPlaced()` before `StartSizing` and puts that
answer back after `StopMovingOrSizing`. A window that was only resized stays out of the cache; one
that was dragged as well is in it exactly as it is today, and its builder sets the default size
after `CreateFrame` returns, so a size the cache put back at creation is replaced before the window
is shown. When the client applies the cache is not something a headless suite can observe, so the
in-game smoke check (resize, `/reload`, the default size is back, dragged and undragged) is the
confirmation.

**What a host must change: nothing.** No member moves, so no degradation stub does. A host that
saves window geometry must not save this one (`debug-logging-§1`).

## What changed at version 14.1

Three things: the diagnostics report, in a new secondary file (below); the buffer, which doubles to
**3000** lines with its slack doubled to **128** to match; and two lib-level members in `DebugLog.lua`
14 that change nothing a console does unless someone reaches for them. The first and the last are
additive. The buffer is the one change a console shows: it keeps twice the lines, and a host suite
that pins 1500 as a literal moves (see [Compatibility](#compatibility)).

### The diagnostics report (`DebugLogDiagnostics.lua` 1)

The Ka0s WoW Addon Standard v2.68.0 makes a diagnostics dump a MUST for every addon
(`debug-logging-§14`): `/<slash> diagnostics` and `/<slash> debug diagnostics` write one report
into the debug console, after whatever trace the player just reproduced, so one Copy carries both.
The report's content is per-addon; everything around it is here, and a host writes sections.

It is a **secondary file of this major**, not a major of its own, for the reason
`WidgetsDragHandle.lua` is one of Widgets: `DebugLog.lua` would otherwise have passed the 1000-line
band. It pairs on the shell's minor (`lib.__diagMinor` / `lib.__diagShellMinor`, the idiom
`WidgetsDragHandle.lua` uses), and `lib:New` installs its methods on each instance through
`lib.__installDiagnostics` when it has loaded. Without it an instance has no report methods, which
is the state a consumer's library-absent stub already answers for.

**One report, in order:**

1. `[Diag] ==== <brandName> diagnostics begin ====`. `brandName` is a new descriptor field and falls
   back to `title`.
2. **The identity header**, written by the library: the host's `initSummary()` line (pcall'd,
   `unreadable` if it raises, so the lines below still land), the client (`GetBuildInfo`:
   version, build, date, interface), the locale, the debug-logging flag, the two combat reads
   (`InCombatLockdown()`, `UnitAffectingCombat("player")`, each pcall'd and printed `unreadable`
   if it raises), and every file of every LibKa0s major **running** in the client, as
   `File minor` (`Glow` and `Sim` among the majors from D3, `Skin` from D4). Running, because under LibStub the winning copy may be another addon's vendor.
3. **The host's sections**, from the descriptor's `diagnostics()` (called at run time, so a module
   that loads after the console can still supply one) or from `spec.sections`. Each runs under its
   own pcall; a raise costs one line, `section <name> failed: <err>`, and the next section runs.
4. `truncated: N line(s) omitted, per-list caps hit=yes|no`, only when a cap bit.
5. `[Diag] ==== <brandName> diagnostics end: N line(s) ====`, N counting every report line, both
   markers included.

**The cap.** At most `min(lib.DIAG_MAX_LINES, lib.MAX_BUFFER - 100)` lines, markers included, so a
report never evicts itself and always leaves some trace above it. Two lines are kept free for the
truncated line and the end marker, so a capped report still ends properly. `spec.maxLines` may
lower the cap and cannot raise it past the clamp.

**What the report never does.** It never calls `Clear()`. It writes through the ungated append, so
it lands with logging off, and at version 14.1 it never reads or writes the flag beyond printing it
(from 17.2 a run turns logging on first, unless the descriptor opts out; the sections still only print it). It never reads
the host's enabled state: whether a disabled addon may run it is the dispatcher's question, which
Slash 16 answers by putting `diagnostics` on `LIVE_VERBS`. It calls no protected API.

`RunDiagnostics` writes the lines with one scrollbar and status repaint at the end rather than one
per line, shows the console if it was hidden, and prints one chat line through the descriptor's
`print`: `lib.STRINGS.DIAG_WRITTEN`, *"Diagnostic report written to the debug console: %d lines.
Use Copy to share it."*, overridable through `L`. The report body is English diagnostic text and
does not go through `L`, like every trace line.

**The writer a section is handed.** Each section is called as `fn(out)`:

| Member | Meaning |
|---|---|
| `out:add(tag, fmt, ...)` | One line. Every argument goes through the console's `safeToString` before the format sees it; the format is pcall'd, and one the stringified arguments cannot satisfy lands as the format followed by the arguments, space-joined, as the gated sink does. Escapes are stripped. Past the cap the line is dropped and counted, and `false` comes back. |
| `out:joined(tag, lead, parts, width?)` | `lead` then `parts`, comma-separated, wrapped at `width` (200) onto indented continuation lines. An empty list writes `lead -`. |
| `out:list(tag, lead, items, cap?)` | `joined` with a cap (`lib.DIAG_MAX_PER_LIST`, 40, by default): past it the rest become `(+N more)` and the per-list flag is set, which the truncated line reports. |
| `out:section(name, fn, ...)` | `fn(out, ...)` under a pcall of its own, for a part of a section that may raise on its own. |
| `out:str(v)` / `out:plain(s)` | A value, or text, as plain report text: `safeToString`, then stripped of color, texture, atlas and hyperlink escapes (a hyperlink keeps its display text). |
| `out:escape(s)` | `\|` doubled to `\|\|`, for a value whose escapes are the evidence (a chat format string). The doubled pipe survives the strip and pastes back into a `/<slash> set` unchanged. |
| `out:readable(v)` | True only for a number that can be compared and added: the client's `issecretvalue` is asked first where it exists, and the arithmetic is pcall'd either way. |
| `out:nonDefaults(rows, get, default?, format?, opts?)` | Every schema row whose value differs from its default, as `path = value (default)`. Skips `sessionOnly` rows and rows marked `hidden = true`. `get(row)` reads a value, `default(row)` a default (`row.default` when omitted), `format(row, v)` renders one (a one-line, key-sorted dump of a table when omitted); `opts.always` names paths printed whatever their value, `opts.tag` the tag (`Set`). Returns the number printed. |

`DebugVerb(rest)` is the standard's `debug` words from one place, for a host that wants them:
`diagnostics` runs the report (tested first, in any case), `on` and `off` set the flag, and
anything else answers `false` so the host keeps its own fallback: its window toggle, its usage
line, or its own topic words. It is optional; the standard requires the behavior, not the call. It
never recognizes `diag` or any other short name.

The library's cases are in `tests/test_debuglog_diagnostics.lua`. The dispatcher half of the rule,
both slash forms, while disabled, append, ungated, the markers and `diag` not running the report,
is the kit's shared case `testkit/test_diagnostics_contract.lua` (kit revision 27), which every
consumer runs against its own dispatcher and which this repo runs against the fixture host in
`tests/fixture_diagnostics.lua`.

### `DebugLog.lua` 14: the buffer is 3000 lines

`lib.MAX_BUFFER` moves **1500 → 3000**, and `lib.BUFFER_SLACK` **64 → 128**. The message frame's
`SetMaxLines` reads the same constant, so the visible log and the copied buffer still move together,
and the copy window, a view of the buffer, now holds up to 3000 lines too.

**Why it moved.** The diagnostics report is written into this buffer after the debug trace, so that
one Copy carries both. At 1500, a report at its 1200-line cap (`lib.DIAG_MAX_LINES`) would leave as
little as 300 lines of the trace it is meant to travel with. At 3000 the report's effective cap is
still 1200 (`min(1200, 3000 - 100)`), and at least 1800 lines of trace survive above a full report.

**Why 3000 and not 5000.** The owner measured the copy window in the live client on 2026-09-26 with
a throwaway, uncommitted copy bench addon (not `lib.TIME_COPY`, which only prints one `ShowCopy()`'s
figures). Each figure is the median of three runs of the Copy open (`SetText`, cursor, `Show`,
`SetFocus`, `HighlightText`) plus the next frame, with the empty-buffer baseline subtracted:

| Line width | 1500 lines | 3000 lines | 5000 lines | Limit |
|---|---|---|---|---|
| 120 columns | 112 ms | 246 ms | **378 ms** | 250 ms |
| 200 columns | 171 ms | 346 ms | 419 ms | 1000 ms |

At 5000 the 120-column case fails its limit, and by hand the copy box at 5000, though it captured
every line intact, was slow and sluggish. 3000 passes, only just (246 ms against 250 ms), so it is
the ceiling rather than a starting point: a later increase needs a new measurement first.

**Why the slack moved with it.** A compaction moves about `MAX_BUFFER / (BUFFER_SLACK + 1)` lines per
line written: 23 at 1500 and 64, and 23 again at 3000 and 128. The raw array may therefore reach
`MAX_BUFFER + BUFFER_SLACK` = **3128** entries between compactions, where version 13's reached 1564.

`tests/test_debuglog.lua` pins the cap as the literal 3000, deliberately, and reads the constants
back for the rest: the boundary set is `{cap - 1, cap, cap + 1, cap + 100}`, and the compaction case
runs `cap + S + 36` adds and asserts a peak of `cap + S`, the first kept line `L(S + 2)` and a final
length of `cap + 35`. `tests/test_debuglog_copytiming.lua` pins the slack as the literal 128.

### `DebugLog.lua` 14: two lib-level members

| | | Since |
|---|---|---|
| `lib.BUFFER_SLACK` | The compaction slack, **128**, published. It was a local of `DebugLog.lua` at version 13, at 64, with the same job; `Add` now reads it from the library at call time, as it already read `MAX_BUFFER`. | **14** |
| `lib.TIME_COPY` | A session-only switch, `false` at load. While it is `true`, every `ShowCopy()` prints one line through the descriptor's `print` naming what the copy cost. See [Timing the copy window](#timing-the-copy-window). | **14** |
| `lib.STRINGS.COPY_TIMING` | The text of that line, overridable through `L` like every other string. | **14** |

**Why the slack is published.** The slack and the cap move together: a compaction moves about
`MAX_BUFFER / (BUFFER_SLACK + 1)` lines per line written, 23 at 1500 and 64, and a larger buffer
needs a larger slack to keep that ratio. With the slack a private local, a suite that checked the
compaction had to write `64` as a literal next to a `MAX_BUFFER` it read back from the library, and
that literal would go stale the day the buffer moved. Now a suite reads both. The buffer moved in
this same version, and the slack with it, to 128 (above).

### Timing the copy window

`lib.TIME_COPY` exists to measure what the copy window costs at a given buffer size, in the live
client, before the buffer is made larger. Turn it on by hand:

```lua
/run LibStub("LibKa0s-DebugLog-1.0").TIME_COPY = true
```

Every `ShowCopy()` then reads `debugprofilestop` three times around the copy and once more on the
next frame (`C_Timer.After(0, ...)`), and on that next frame prints one line through the console's
chat printer, shaped like this (the figures are placeholders, not a measurement):

```text
copy timing: 3000 lines, 240000 bytes, concat 1.0ms, open+highlight 10.0ms, next frame 100.0ms
```

| Figure | What it covers |
|---|---|
| lines | `BufferSize()`: the kept lines, never the raw array's slack |
| bytes | the length of the text the window was handed |
| concat | `CopyText()`, the `table.concat` that builds that text |
| open+highlight | `CopyWindow`'s `Show`: `SetText`, the cursor, `Show`, `SetFocus`, `HighlightText` |
| next frame | from the end of the open to the next frame, where the client lays out the `EditBox` |

The line goes through the descriptor's `print`, **never through `Add`**, so a measurement does not
grow the buffer it measures. The switch is lib-level, not per console: it answers a question about
the library's window, and one `/run` covers every console loaded. It is never saved; a `/reload`
turns it off.

With no `debugprofilestop` or no `C_Timer.After` (a headless suite, say), a timed `ShowCopy()`
opens the window untimed and prints nothing. With the switch off, `ShowCopy()` reads no clock and
schedules nothing, exactly as at version 13.

The cases are in `tests/test_debuglog_copytiming.lua`, a suite of its own because
`tests/test_debuglog.lua` was 988 lines: the default and the string pinned as literals, the untimed
path reading no clock, one exact line on the next frame from a scripted clock, the line never
reaching the buffer, the timed and untimed paths handing the window the same text, the count being
the kept lines past the cap, both headless guards, the slack pinned at 128, and `Add` honoring a
changed slack at call time.

## What version 13 changed

**The buffer trim is batched.** Through version 12 every `Add` past the cap ran
`table.remove(buffer, 1)`: a shift of all 1500 slots for every line written, for as long as debug
logging stayed on (review finding `LibKa0s-R-10`). From version 13 the raw array is allowed to run
**64 lines** past `MAX_BUFFER`, and on the line that would take it to 1565 the newest `MAX_BUFFER`
lines are moved down to `1..MAX_BUFFER` in one pass and the tail is cleared. One compaction per
65 lines instead of one shift per line; `table.remove` is no longer called at all.

`buffer` stays a **plain ordered array**, not a ring. Host suites across the collection index it
directly — `#buffer`, `buffer[#buffer]`, `buffer[1]`, the four-argument `table.concat` — and a ring
with a head index would have broken every one of them. What moves is only its **length past the
cap**:

| | Version 12 | Version 13 |
|---|---|---|
| `#buffer` after N lines, N ≤ 1500 | N | N — unchanged |
| `#buffer` after N lines, N > 1500 | always 1500 | between 1500 and **1564**, depending on where the last compaction fell |
| `buffer[#buffer]` | the newest line | the newest line — unchanged |
| `buffer[1]` past the cap | the oldest kept line | the oldest line **held**, which may be up to 64 lines older than the oldest kept one |
| `BufferSize()` | `#buffer` | the newest `MAX_BUFFER` at most: `min(#buffer, MAX_BUFFER)` |
| `LastLine()` | the newest line | unchanged |
| `FindLine(substr)` | searches the whole array | searches the newest `MAX_BUFFER` lines only, so it never answers a line already evicted |
| `CopyText()` | the whole array | the newest `MAX_BUFFER` lines, oldest first |
| The status line (`UpdateStatus`) | `#buffer / MAX_BUFFER` | `BufferSize() / MAX_BUFFER` — never reads more than 1500 |

**Every public reader answers 1500.** Only a caller that reads `#buffer` (or `buffer[1]`) directly
past the cap can see the slack. Below the cap nothing is observable, and no member is added,
removed or repurposed: the member manifest differs from version 12's in the minor alone.
`MAX_BUFFER` stays **1500** — the standard's number, which the message frame's `SetMaxLines` still
matches — and the slack was a local of `DebugLog.lua` at version 13, not a member. Version 14
publishes it as `lib.BUFFER_SLACK` and raises the pair to 3000 and 128, so the figures in this
section (1500, 1564, the 1501st line) are version 13's.

The cases are in `tests/test_debuglog.lua`: characterization written before the change and green on
both sides of it (every reader at 1499, 1500, 1501 and 1600 lines, and the 1501st line dropping the
first), a case that counts `table.remove` calls over 1564 adds (64 through version 12, at most one
now), a case that pins the peak raw length at exactly 1564 and the compaction's order, and a case
that pins the status line at `1500 / 1500` while the raw array is past the cap.

## What version 12 changed

**The copy window is now drawn by `LibKa0s-Widgets-1.0`'s `CopyWindow`.** That is the whole change,
and everything else here follows from it: a new hard dependency floor, one descriptor fallback, one
behavior gained, and a list of the things that deliberately did not move.

No member was removed and no member was repurposed. A host needs a re-vendor of the **whole**
`LibKa0s/` folder and no code change.

| | | Since |
|---|---|---|
| `NEEDS_WIDGETS = 7` | A hard load-time floor. Absent or older, this module is **absent** rather than half-wired. See [Why the floor is hard](#why-the-floor-is-hard). | **12** |
| `addonName` falls back to `name` | Only for the copy window's descriptor, which requires one. The field itself is still optional here and still `Since` **9**. See [Why `addonName` gained a fallback](#why-addonname-gained-a-fallback). | fallback at **12** |
| The copy window re-anchors on every show | It lands over the console wherever the console has since been dragged, instead of wherever the copy window itself was last left. Behavior **gained**. | **12** |
| `_copyWindowForTest` / `_copyFrameForTest` | Test seams recorded on the instance by `ShowCopy()` — the handle and the frame it built. | **12** |

### Why the copy window moved out of this file

It was **the fifth copy of the same fifty-two lines** in the collection, and the last one living
outside Widgets. `Widgets.CopyWindow` arrived at Widgets minor 6 and took the other three; this one
did not go with them, and version 11 recorded why: it was wired to `escClose`, `applySkin` and
`dragBar`, which are locals of *this* file, and it named its scroll frame, which the shared member
had no way to express.

Widgets minor 7 closed that last gap. `scrollName` is the field it added, and it exists because of
this window: `UIPanelScrollFrameTemplate` derives its scrollbar children's names from its parent's,
so an anonymous scroll frame leaves them unnamed — invisible until somebody tries to skin or find
one. The debug console had always named it and the three other adopters never had.

The three locals turned out to be descriptor fields, and two of them are the *library's* rather than
this file's:

| What kept it here | Where it went |
|---|---|
| `applySkin` | The descriptor's `applySkin` field — already the host's-or-Core's seam, so it hands over unchanged and still covers both windows. |
| `escClose` | `CopyWindow` registers `UISpecialFrames` itself, for all four of its callers. |
| `dragBar` | Nothing to hand over: `CopyWindow` builds its own title bar, the same 26px one. |
| the named scroll frame | Widgets minor 7's `scrollName`. |

The handle is built lazily on first use and kept, because `CopyWindow` is itself lazy — nothing is
created until the first `Show`, which matters on a window most sessions never open.

### Why the floor is hard

`DebugLog.lua` now returns **before `NewLibrary`** if `LibKa0s-Widgets-1.0` is absent or below minor
7, exactly as it has always done for Core. There is no degraded mode and that is deliberate.

**A console whose Copy button silently does nothing is worse than no console.** The host's own
degradation stub — the one every Ka0s addon writes for the case where the library did not load — only
fires when the major is genuinely absent. Half-wire the module instead and the stub never runs, the
host reports a working console, and the user presses Copy on a perf capture and gets nothing, with
nowhere to look and nothing said. Absence is diagnosable; a dead button is not.

The floor also costs nothing a correct install could trip over. **Both files ship in one payload and
whole-folder vendoring is mandatory** — `DebugLog.lua` and `Widgets.lua` are never released
separately and are never meant to be copied separately. A host that trips this floor therefore has a
**broken** vendored copy rather than an unlucky one, and finding that out at load is the point.

### Why `addonName` gained a fallback

`CopyWindow` **refuses** a descriptor with no string `addonName` — it answers `nil` rather than a
handle, because it cannot resolve the collection's close art without knowing which addon folder the
vendored copy sits in. This library has always treated `addonName` as **optional**.

Left alone, those two facts collide: a host that never set `addonName` would have **lost its copy
window entirely** on this upgrade rather than gained a shared one, and lost it silently, since
`ShowCopy()` returns on a `nil` handle. So the descriptor handed to `CopyWindow` passes
`d.addonName or d.name`.

This is the same fallback `PerfPanel`'s own `CopyWindow` descriptor already uses, which is why it is
a convergence rather than a new idea.

What the fallback does **not** do is change what `addonName` means here. A host that omits it still
gets the version-8 windows down to the pixel: `d.name` reaches `CopyWindow` only as the string it
resolves close art from, and where that resolves to nothing, the close control falls back exactly as
it does anywhere else. The advice in [Why a name and not a boolean](#why-a-name-and-not-a-boolean)
is unchanged — a host that wants the collection's art passes its real folder name, and passing
`d.name` deliberately is still the wrong move.

### What the window gained

**It re-anchors to the console on every show.** The hand-rolled window anchored once, at build, to
`CENTER` — so on the second and every later open it appeared wherever it had last been dragged,
however far the console had since moved. `CopyWindow` consults its `anchorTo` on **every** `Show`, so
the popup lands over the window that spawned it. That is what its three other callers already do, and
it is the one respect in which this window behaves differently from version 11.

The console frame is handed over as `anchorTo = function() return frame end` — a function rather than
the frame, because the console frame is itself lazy and may not exist when the copy window's
descriptor is written.

One smaller visual difference comes with the shared member: `CopyWindow` paints its own denser
backdrop (`0.06, 0.06, 0.08, 0.95`) after the skin runs. It is a wall of small monospace text and the
world bleeding through costs legibility there in a way it does not on a frame showing four controls.

### What did not change, stated explicitly

These are the things a converged window is most likely to quietly lose, so each is named and each is
pinned by a test:

| | |
|---|---|
| `<name>DebugCopyWindow` | The global frame name is preserved, passed as `CopyWindow`'s `name`. It is what goes into `UISpecialFrames`, and a host test or a skinning addon may hold it. |
| `<name>DebugCopyScroll` | The scroll frame's global name is preserved, via `scrollName`. Its scrollbar children's names derive from it. |
| The `applySkin` seam | Still covers **both** windows. The same function object goes to `CopyWindow`, so a host that re-skins one re-skins both and the two cannot drift apart. |
| The `makeCloseButton` descriptor field | Still covers **both** windows, as it has since minor 4. It is forwarded to `CopyWindow`, which gained the field at Widgets minor 7 for exactly this reason — a hardcoded Core × upstream would have quietly narrowed a contract this library had already published. |
| 560 × 360 | The copy window is the same size. `CopyWindow`'s own default is 640 × 420; this caller passes its own. |
| `D:CopyText()` | Unchanged at version 12. It was still `table.concat(buffer, "\n")`, and it is still split out from `ShowCopy` because an `EditBox` is write-only through the frame API. Version 13 bounds it to the newest `MAX_BUFFER` lines — see [What changed at this version](#what-changed-at-version-1821). |

The `Show` order — width, then text, then cursor, then show, then focus, then highlight — is also
unchanged, but it is no longer spelled out here: it is `CopyWindow`'s, and it is load-bearing there
for the same reasons it was load-bearing here.

### The line cap: 1500 from version 11, 3000 from version 14

`lib.MAX_BUFFER` is **3000** at this version. It was 1500 from version 11 through version 13, and
[the buffer is 3000 lines](#debugloglua-14-the-buffer-is-3000-lines) says why it doubled here. The
1500 had a reason of its own, and it still holds:

The cap is not a display preference. **The perf capture workflow pastes out of this buffer**:
`perf report` prints its summary into the console and `perf dump` writes the whole JSON record as a
single line, so a capture is read by opening the copy window and pressing Ctrl+C. At 500 a long run
overflowed the buffer and lost its head — silently, because a buffer that has dropped its oldest
lines looks exactly like one that was started later.

**The copy window is a view of the buffer, not a second store.** `CopyText()` joins the buffer's
newest `MAX_BUFFER` lines and the window caps nothing of its own, so the buffer cap *is* the copy
cap — the slack version 13 introduced (`BUFFER_SLACK`, 128 lines here) lets the raw array run past
the cap, and the copy never reaches it. That is still true with the window drawn by Widgets: `ShowCopy()` hands `CopyText()` in as
text, and `CopyWindow` holds no buffer of its own.

What has to move with the cap is the message frame's own `SetMaxLines`: the cap and `SetMaxLines` are
one decision written in two places, and letting them drift makes the visible log and the copied
buffer disagree about what happened.

### What version 10 corrected, and why the forwarder carries every argument

Version 10 fixed two things version 9 shipped, and both still hold here.

`lib.MakeCloseButton` forwards onto `Core.MakeCloseButton`, and at version 9 it took **two**
arguments where Core's had grown a third — so a host that passed `addonName` got copy and clear as
icons beside a close button that was still a multiplication sign. A forwarder that loses an argument
is not a failure any layer can report: Core saw no addon name and did exactly what it does without
one, which is a perfectly good button. The forwarder exists so that a Core upgraded underneath an
unchanged `DebugLog.lua` is still the one that draws (see
[The empty `makeCloseButton`](#the-empty-makeclosebutton)), which means it has to carry **every**
argument Core takes or the upgrade arrives half-applied.

The icon controls also carried **no tooltip** from version 10 until version 23's `SR-L2` (*Also at this version* above), which gives every title-bar control one, above it. Version 9's anchored `ANCHOR_BOTTOM`, which put it on
top of the first line of the log — the thing the window exists to show — every time the pointer
crossed the title bar. The `label` argument is still passed and still used: it is what the
**text-button fallback** draws when there is no art.

### The `addonName` field and the icon controls, from versions 9 and 10

**One optional descriptor field, `addonName`.** Additive: a host that does not pass it gets the
version-8 windows down to the pixel, and every existing field behaves exactly as it did.

| | | Since |
|---|---|---|
| `addonName` | The host's own addon FOLDER name, from its first vararg. Given it, both windows draw the collection's own art — `close`, `copy` and `clear` out of `LibKa0s-Media-1.0` — instead of a multiplication sign and two words. | **9** |
| Icon title-bar controls | Copy and Clear become 18×18 icon buttons with 12px of art, matching the close control, so the three are one size and one pitch. **No tooltip** — see above; version 9 had one, and version 23 gives one back, above the control. | **9** |
| `frame.clearButton` / `frame.copyButton` | The two controls, recorded on the frame the way `titleBarOffsets` and `titleText` already are — the only handle a host's test has on which of the two shapes it got. | **9** |
| `frame.diagnosticsButton` | The Diagnostics link beside the toggle, recorded the same way; see [What changed at this version](#what-changed-at-version-1821). | **16** |
| `frame.minimizeButton` / `frame.fold` | The stock minimize mark and the console's Fold, recorded the same way; see [What changed at this version](#what-changed-at-this-version-the-console-folds-to-its-title-bar-lk-139-libka0s139). | **W6** |

These are the **console** window's controls, and this version does not touch them. The copy window
has only ever had a close control, and that one is `CopyWindow`'s now.

### Why a name and not a boolean

A texture path is absolute from `Interface\AddOns\` and this library is **vendored**: there is no
one path to it, and a copy cannot know which addon folder it was copied into. The host has that
string as its first vararg and nothing else does.

**Do not pass `d.name` blindly.** That field seeds the frame globals and only *happens* to equal the
folder name in most hosts; they are different questions and a host where they differ would get a
path into nowhere — which draws nothing and raises nothing. The minor-12 fallback does exactly that
substitution, and only where the alternative was no window at all: it buys a copy window that opens,
not the collection's art.

### The offsets move when the icons do

Copy and Clear were 42 and 40 wide as words and are 18 each as icons, so with `addonName` the
derived offsets tighten:

| | Words (no `addonName`) | Icons |
|---|---|---|
| `close` | `-6` | `-6` |
| `clear` | `-30` | `-30` |
| `copy` | `-78` | `-54` |

`frame.titleBarOffsets` still reports whichever it built, and a host close button wider than 18
still pushes both out of its way.

### What the marks do not say

Dropping a word for a mark costs the one thing the word was doing, and version 10 accepts that cost
rather than paying it with a tooltip over the log. A host that wants the words back omits
`addonName`; there is no third setting.

## Lib-level surface

| Name | Since | Meaning |
|---|---|---|
| `lib.FormatPlain(ts, tag, msg)` | 1 | `"<ts> \| [<tag>] <msg>"` — what the buffer holds and the copy window mirrors. Pure and lib-level, so a host's tests call it directly. |
| `lib.FormatColored(ts, tag, msg)` | 1 | The console view's line: timestamp muted steel-blue (`6f8faf`), `[tag]` muted tan/gold (`c9a66b`), separator and message default white. |
| `lib.MAX_BUFFER` | 1 | The line cap (**3000** as of minor 14; 1500 from minor 11 through 13; 500 through minor 10). Fixed by the standard rather than by the host: the cap and the message frame's own `SetMaxLines` must move together or the visible log and the copied buffer diverge. 1500 because the perf capture workflow pastes out of this buffer — `perf dump` writes a whole JSON record as one line — and 3000 so a diagnostics report and the trace it travels with fit in one Copy, measured as the most the copy window takes before it turns sluggish. The copy window is a *view* of the buffer rather than a second store, so this one number caps both. |
| `lib.BUFFER_SLACK` | **14** | How far the raw `buffer` may run past `MAX_BUFFER` before `Add` compacts it: **128**. Read by `Add` at call time. A private local through minor 13, at 64. |
| `lib.TIME_COPY` | **14** | `false` at load and never saved. While `true`, each `ShowCopy()` prints one `COPY_TIMING` line through the descriptor's `print` on the next frame. See [Timing the copy window](#timing-the-copy-window). |
| `lib.DIAG_MAX_LINES` | **D1** | **1200**. The most lines one diagnostics report writes, markers included; the effective cap is this or `MAX_BUFFER - 100`, whichever is smaller, so 1200 at this version's 3000. |
| `lib.DIAG_MAX_PER_LIST` | **D1** | **40**. The default cap of `out:list`. |
| `lib.REPORT_SYNC_LINES` | **D18** | **100**. A report this long or shorter, header included, writes in the caller's frame even on a `stepReports` console. |
| `lib.REPORT_STEP_LINES` | **D18** | **50**. The most lines one step of a report's fill writes; the step's 5 ms of clock may stop it sooner. |
| `lib.MakeCloseButton` | 1 | Re-exported from Core, so a host that draws a close button on its own windows gets it from **one** factory rather than growing a lookalike. Forwards through the `core` table at call time, not captured at load. |
| `lib.Serialize(value, opts)` | **D11** | A value as report lines, `lines, truncated`, written nowhere; values through Core's `SafeToString`. See [What changed at this version](#what-changed-at-this-version-the-report-seam-and-plain-text-copy-libka0s79). |
| `lib.STRINGS` | 1 (`DIAGNOSTICS`: **16**; `REPORT_WRITTEN`, `TOGGLE_TIP`, `DIAGNOSTICS_TIP`, `COPY_TIP`, `CLEAR_TIP`, `SETTINGS_TIP`: **23**; `REPORT_FILLING`, `REPORT_QUEUED`: **26**; `DIAG_QUEUED`: **27**) | Every user-visible string, keyed for the descriptor's `L` override. Tags (`[Debug]`, `[Init]`) are deliberately *not* here — log-scrapers and host tests read them, so they are structure rather than prose. |
| `lib.GATE_MAX_KEYS` | **G1** | **256**. The most keys one change gate remembers before it is wiped. |
| `lib.AT_ENABLE_MAX` | **G1** | **32**. The most lines the at-enable queue holds; later ones are dropped and counted. |
| `lib.UNCHANGED_SUFFIX_FORMAT` | **G2** | `" (after %d unchanged pass%s)"`. What `DebugChanged` appends, under the descriptor's `unchangedSuffix`, to a line written after held passes: the count, and `"es"` unless it is one. |
| `lib.MODULES` | 1 | `{ DebugLog = <minor>, DebugLogDiagnostics = <minor>, DebugLogGates = <minor>, DebugLogWindow = <minor> }` — the live minor of every file in this major (the second from D1, the third from G1, the fourth from W1). |
| `lib:New(descriptor)` | 1 | Build a console for one host. See below. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `lib.AT_ENABLE_MAX`: no consumer as of v1.67.0, kept because it names the at-enable queue's cap (32) so tests and documents cite the number rather than restating it.
- `lib.BUFFER_SLACK`: no consumer as of v1.67.0, kept because it names the compaction slack (128) that `Add` reads at call time.
- `lib.DIAG_MAX_LINES`: no consumer as of v1.67.0, kept because it names the diagnostics report's line cap (1200).
- `lib.DIAG_MAX_PER_LIST`: no consumer as of v1.67.0, kept because it names `out:list`'s default cap (40).
- `lib.GATE_MAX_KEYS`: no consumer as of v1.67.0, kept because it names the change gate's key cap (256).
- `lib.MAX_BUFFER`: no consumer as of v1.67.0, kept because the standard fixes the line cap (3000) and host suites read it to assert the cap; no host code needs it.
- `lib.MakeCloseButton`: no consumer as of v1.67.0, kept because it forwards to `Core.MakeCloseButton`, which every host calls directly; the forwarder is permanent under `-1.0`'s additive-only rule.
- `lib.STRINGS`: no consumer as of v1.67.0, kept because it is the English fallback for every console string; hosts override by key through the descriptor's `L`.
- `lib.TIME_COPY`: no consumer as of v1.67.0, kept because it is a session-only switch for timing the copy window, flipped by hand from the client.

## The console descriptor

Everything a host supplies to `lib:New(descriptor)`.

| Field | Type | Required | Since | Meaning |
|---|---|---|---|---|
| `name` | string | yes | 1 | Seeds the frame globals `<name>DebugWindow`, `<name>DebugCopyWindow` and `<name>DebugCopyScroll` — all three unchanged at minor 12, the last two now passed to `CopyWindow` as `name` and `scrollName`. Two hosts sharing a name would clobber each other's globals and each other's Esc handler. |
| `title` | string | yes | 1 | The human title; the library appends its own `" — Debug"`. |
| `font` | string | yes | 1 | Path to the monospace font the console renders in. Required rather than defaulted because a nil here raises inside `SetFont`, halfway through building a window that is then un-closable. |
| `fontSize` | number | no | 1 | Defaults to `10`. Applies to both windows, the copy window's via `CopyWindow`'s `fontSize`. |
| `isEnabled` | function | yes | 1 | Reads the host's logging flag. The library never stores it. |
| `setEnabled` | function | yes | 1 | Writes it. Always handed a real boolean. |
| `print` | function(line) | no | 1 | Where the chat acknowledgment goes. Defaults to the chat frame, untagged — a host that wants its own tag passes its printer, which is what every Ka0s addon does. |
| `safeToString` | function | no | 1 | Defaults to Core's. Every logged value goes through it, so a combat-protected value renders rather than raising downstream. |
| `initSummary` | function | no | 1 | Returns one line naming version/schema/profile. The library owns *when* it is emitted (on enable, as the `[Init]` line); only the host can know what it says. |
| `onVisibilityChanged` | function | no | 1 | Fired on both `OnShow` and `OnHide`, so a host can repaint a settings panel whose checkbox mirrors the console's visibility. |
| `slash` | string | no | 1 | Composes the checkbox tooltip's `"<slash> debug"` reference. |
| `brandName` | string | no | **D1** | The addon's plain-text brand, `Ka0s <Name>`, named in both diagnostics markers. Falls back to `title`. |
| `diagnostics` | function | no | **D1** | Returns the host's report sections, `{ { name, fn }, ... }`, each `fn(out)`. Called each time a report runs, never at `New`. |
| `onClear` | function | no | **18** | Called by `Clear()` after the buffer and the change gates are wiped, under `pcall` (a raise costs one `[Debug]` line). For a host that re-arms a change gate of its own. |
| `unchangedSuffix` | boolean | no | **24** (G2) | `true`: `DebugChanged` counts the identical calls it holds back per key, and the line that finally writes ends `lib.UNCHANGED_SUFFIX_FORMAT`; compared without the suffix; re-armed with the gate. Read only when `DebugLogGates.lua` is loaded. Absent: `DebugChanged` as at G1. |
| `stepReports` | boolean | no | **26** (D18, `PL-LK-X9`) | `true`: a `Report` longer than `REPORT_SYNC_LINES` writes its header in the caller's frame and the rest a step a frame through `LibKa0s-Stepper-1.0`. Read at each report. From **27** (D19, `IR-LK-154`) `RunDiagnostics` steps the same way, each line under its own tag. Anything else: every report in one go. See [a long report fills a step a frame](#also-at-version-2618261-a-long-report-fills-a-step-a-frame-pl-lk-x9-x-9) and [the diagnostics report fills a step a frame](#what-changed-at-this-version-the-diagnostics-report-fills-a-step-a-frame-ir-lk-154-libka0s154). |
| `diagnosticsEnablesLogging` | boolean | no | **17** (D2) | `false` keeps a report run from turning logging on; any other value, or none, lets a run with logging off turn it on through `SetEnabled(true)` first. Read at every run. |
| `L` | table | no | 1 | Locale override, keyed identically to `lib.STRINGS`. **Pass a PLAIN table holding only the keys you actually translate — never an addon-wide locale table.** See [The `L` trap](#the-l-trap). |
| `skin` | table | no | 1 | Overrides `Core.SKIN`. Handed straight to `Core.ApplySkin`, so a partial table (backdrop fields only, no `innerBorder`) degrades to a plain backdrop rather than raising. **As of minor 22 it also keeps the console out of its skin owner's skin** (see `addonName`). |
| `applySkin` | function | no | **4** | Owns the **whole** skin job, for the console and the copy window alike, replacing the library's own. Since minor 12 the copy window's half is served by handing this same function to `CopyWindow` as its `applySkin`, which runs it instead of `Core.ApplySkin` — so the two windows still cannot drift apart. As of Core minor 3 the library's own default already draws the full Ka0s edge, so this is for chrome that differs in SHAPE rather than color, or for a host that wants its console to track its own re-skin seam. Handed the fully-built frame — `frame.title` is already assigned (and `frame.divider` was, until `R4-SEP`: the console makes none now) — and run after the Hide and the Esc wiring, so a surprise inside it cannot strand a visible window nobody can close. |
| `addonName` | string | no | **9** (skin owner: **22**) | The host's own addon folder name. Given it, both windows draw this collection's art; omitted, they draw the version-8 glyph and words. **As of minor 22 it is also the console's skin owner** once that addon registered with `LibKa0s-Skin-1.0` and the host passed neither `skin` nor `applySkin`: both windows then wear and follow that owner's skin (see [What changed at this version](#what-changed-at-this-version)); an unregistered name draws as before. **As of minor 12 the copy window's descriptor falls back to `name` when this is absent**, because `CopyWindow` refuses a descriptor without one — see [Why `addonName` gained a fallback](#why-addonname-gained-a-fallback). The field itself is still optional and still means the same thing. |
| `makeCloseButton` | function | no | **4** | `function(parent, onClick)` → button or nil. Overrides Core's × on **both** windows — since minor 12 the copy window's half is served by forwarding it to `CopyWindow`, which gained the matching field at Widgets minor 7 so that this published contract would not narrow. May answer `nil`, exactly as Core's own does where `CreateFrame` is unavailable. The Copy/Clear title-bar offsets are derived from the returned button's width, so a button wider than Core's 18 pushes them out of its way rather than colliding. **Rarely the right field, and it has no consumer today** — these are the library's windows, so they wear the library's close glyph, and a host whose own main window closes with something else must not push that difference onto them (`standalone-windows`). Pass it only for a close control genuinely *different in kind*. See [The empty `makeCloseButton`](#the-empty-makeclosebutton). |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `diagnosticsEnablesLogging`: no consumer as of v1.67.0, kept because it is the opt-out for a host that must not let a report turn logging on; every host keeps the default.
- `makeCloseButton`: no consumer as of v1.67.0, kept because both former callers dropped it on purpose once the library's close became the collection's mark; the override stays for a close control different in kind.
- `skin`: no consumer as of v1.67.0, kept because every host takes Core's skin; the field is the override for chrome that differs in shape.

## The instance surface

Everything `lib:New(descriptor)` returns on the instance.

| Name | Since | Meaning |
|---|---|---|
| `buffer` | 1 (each message stripped of its escapes: **23**) | The plain-text lines, a dense array, newest last. **As of minor 23 each line's message is stored stripped of its color, texture, atlas, key and hyperlink escapes**, while the view shows it as given. **As of minor 13 it may hold up to `MAX_BUFFER + BUFFER_SLACK` raw entries between compactions (3128 as of minor 14; 1564 at minor 13)**; the newest `MAX_BUFFER` are the kept lines and anything older is already evicted. Read directly by host tests across the collection — it is part of the contract, not an internal — so a test that needs the kept count past the cap reads `BufferSize()`, not `#buffer`. |
| `FormatPlain` / `FormatColored` / `MakeCloseButton` | 1 | The lib-level members, mirrored onto the instance so a host holds one object. |
| `Text(key)` | 1 | Resolve one user-visible string, the descriptor's `L` first, then `lib.STRINGS`. |
| `Add(tag, msg)` | 1 (plain buffer: **23**) | Append one line. **Ungated on purpose**: the enable seam's own bracket lines and a host's perf output both have to land whatever the flag says. As of minor 23 the view gets `msg` as given and `buffer` gets it stripped (`||` kept, `|n` a space, a raw newline kept). |
| `Debug(tag, fmt, ...)` | 1 (raise-proof format: **7**) | The gated sink, and a plain function rather than a method — hosts bind it bare (`NS.Debug = D.Debug`) and call it from everywhere. Zero-allocation when off: it returns before building the argument table. Every vararg goes through `safeToString`, and **as of minor 7 the `string.format` itself is `pcall`’d**: a format the stringified arguments cannot satisfy (a secret reaching a `%d` slot) lands as the format string followed by those arguments, space-joined, instead of raising inside the sink. |
| `BufferSize()` | 1 | The number of kept lines: `#buffer`, capped at `MAX_BUFFER` as of minor 13. |
| `LastLine()` | 1 | The newest buffered line. |
| `FindLine(substr)` | 1 | The newest kept line containing `substr` — as of minor 13 it searches the newest `MAX_BUFFER` lines only, so it never answers an evicted line still in the slack. Plain search, not a pattern — callers are looking for a tag or a message fragment, neither of which is written as a Lua pattern. |
| `Clear()` | 1 (re-arms the gates and calls `onClear`: **18**) | Empty the log frame and the buffer, wipe the change gates' memory, call the descriptor's `onClear` under `pcall`, then repaint the scrollbar and the status line. |
| `UpdateScrollBar()` | 1 | Re-sync the slider with the message frame's scroll offset. The two run in opposite directions, so they are related by `maxOffset - value`. |
| `UpdateStatus()` | 1 | Repaint the `N / MAX` line counter. `N` is `BufferSize()` as of minor 13, so it never reads past `MAX`. |
| `CopyText()` | 1 | The kept lines as one newline-joined string, oldest first — as of minor 13 the newest `MAX_BUFFER` only, and as of minor 23 plain text. |
| `ShowCopy()` | 1 | Open the copy window over the console, filled with the buffer, focused and selected — Ctrl+C, then Esc. As of minor 12 the window is `LibKa0s-Widgets-1.0`'s `CopyWindow`, built lazily on the first call and kept; it re-anchors to the console on **every** call rather than staying where it was last dragged. As of minor 14, with `lib.TIME_COPY` on, it also prints the timing line described in [Timing the copy window](#timing-the-copy-window). |
| `_copyWindowForTest` | **12** | The `CopyWindow` handle, recorded on the instance by `ShowCopy()`. A test seam: the handle is otherwise a local, and this is what a suite reads to assert which window it got. |
| `_copyFrameForTest` | **12** | The frame that handle built, from `win:GetFrame()`. The copy window's `EditBox` is write-only through the frame API, which is why `CopyText()` exists — this is for the frame's own properties (its global name, its size, its named scroll child). |
| `Show()` / `Hide()` / `IsShown()` / `Toggle()` | 1 | Window visibility. `Hide` never builds a frame: a settings panel calls `IsShown` on every refresh, and a `Hide` that constructed a window would build one nobody asked for. |
| `IsEnabled()` | 1 | The host's flag, read through the descriptor and coerced to a boolean. |
| `RefreshHeader()` | 1 | Repaint the title-bar toggle — `Debug: ON` green, `Debug: OFF` red (as of minor 22, a skin owner's `sem.on` / `sem.off`). |
| `SetEnabled(on)` | 1 | The single seam for changing debug state: writes the host's flag, repaints the header, prints the color-coded chat ack, brackets the console with a `[Debug]` line, and on enable follows it with the descriptor's `[Init]` summary and (as of minor 18) wipes the change gates' memory and then writes the at-enable queue's held lines. The slash command and the header toggle both come through here, so the ack and the header label can never disagree. |
| `ConsoleCheckbox()` | 1 | The data contract below. |
| `RunDiagnostics(spec?)` | **D1** (turns logging on: **D2**) | With logging off, and unless the descriptor sets `diagnosticsEnablesLogging = false`, first turn logging on through `SetEnabled(true)`; then build the report and append it to the console, repaint once, show the console if hidden, print the one `DIAG_WRITTEN` chat line, and return the number of report lines written. On a `stepReports` console (**D19**) a report longer than `REPORT_SYNC_LINES`, or one made while a report fills, goes through the stepped fill, each line under its own tag, and the chat line is `DIAG_QUEUED` (lines written now, lines to come) while lines are still to come. Never clears and never turns logging off. `spec` may carry `sections`, `maxLines` and `maxPerList`. |
| `BuildDiagnostics(spec?)` | **D1** | The same report as data, `{ lines = { { tag, msg }, ... }, dropped = n, capped = bool, capsHit = bool }`, writing nothing anywhere. For tests. |
| `Report(tag, title, fn)` | **D11** | A report: the body `fn(out)` collected, then a `<slash> <title>` header and the body written ungated under `tag`, capped, one repaint, the console shown, one `REPORT_WRITTEN` pointer; nothing at all for a body that writes nothing; a raising body costs one line. Returns the lines written. Never touches the flag. See [What changed at this version](#what-changed-at-this-version-the-report-seam-and-plain-text-copy-libka0s79). |
| `CancelReport()` | **D18** (`PL-LK-X9`) | Stop a report still filling (a `stepReports` console), from the host's standDown: the pending step canceled, the rest dropped, one `<n> report line(s) not written: stopped` line. Returns the lines dropped; 0, writing nothing, when nothing was filling. |
| `Serialize(value, opts)` | **D11** | `lib.Serialize`, rendering through the console's `safeToString`. A method. |
| `DebugVerb(rest)` | **D1** | `diagnostics` runs the report (`RunDiagnostics()`, so it turns logging on as a run does), `on` / `off` set the flag, and each answers `true`; anything else answers `false` and does nothing. |
| `DebugOnce(key, tag, fmt, ...)` | **G1** | Gated like `Debug`; writes the first time per `key` per arming and answers `true`, otherwise `false`. See [What changed at this version](#what-changed-at-version-1821). |
| `DebugChanged(key, tag, fmt, ...)` | **G1** | Gated like `Debug`; writes when the line differs from the last one written for `key` and answers `true`, otherwise `false`. **From G2**, under the descriptor's `unchangedSuffix`, the written line ends `(after N unchanged passes)` when N identical calls were held before it. |
| `DebugForget(key)` | **G1** | Re-arm one key in both gates. |
| `DebugAtEnable(tag, fmt, ...)` | **G1** | A state line: written at once with logging on (`true`), held for the next `SetEnabled(true)` with logging off (`false`). See [What changed at this version](#what-changed-at-version-1821). |
| `_toggleClickForTest` / `_frameForTest` | 1 | Test seams. A headless mock's `Show`/`Hide` track visibility without firing `OnShow`/`OnHide`, and stub `GetScript`, so the click handler and the visibility callback are only reachable directly. |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `BufferSize`: no consumer as of v1.67.0, kept because host suites read it to assert the kept count past the cap.
- `BuildDiagnostics`: no consumer as of v1.67.0, kept because it is the diagnostics report as data, for tests; hosts run the report through `RunDiagnostics`/`DebugVerb`.
- `CopyText`: no consumer as of v1.67.0, kept because host suites read it because the copy window's EditBox is write-only through the frame API.
- `FindLine`: no consumer as of v1.67.0, kept because host suites use it to assert a logged line.
- `LastLine`: no consumer as of v1.67.0, kept because host suites use it to assert the newest logged line.
- `MakeCloseButton`: no consumer as of v1.67.0, kept because it mirrors the lib-level forwarder onto the instance so a host holds one object.
- `Text`: no consumer as of v1.67.0, kept because the console resolves its own strings through it; hosts resolve theirs through their own locale.
- `buffer`: no consumer as of v1.67.0, kept because host suites read it directly; the document calls it part of the contract.

## The `ConsoleCheckbox()` data contract

`ConsoleCheckbox()` returns a plain table, and that is the whole point:

```lua
{ label = "Debug console", tooltip = "…", get = function() … end, set = function(v) … end }
```

It is **data, not a widget** — a *data contract*, consumed by the Options module and rendered by it,
with the host assembling the two. Neither library ever reaches for the other: DebugLog does not know
an options library exists, and the options library never resolves `LibKa0s-DebugLog-1.0`. That is
deliberate, and it is what keeps a real dependency cycle from forming between two majors that would
otherwise each need the other at load time.

That is a different relationship from the one this version adds to Widgets, and the difference is
worth naming. DebugLog *does* resolve `LibKa0s-Widgets-1.0` directly, at load, and refuses to exist
without it. Widgets never resolves DebugLog, so there is no cycle to form — the dependency runs one
way, which is exactly the property the Options arrangement cannot have and therefore has to avoid
having at all.

The checkbox toggles the window's **visibility** only, never the logging flag. Those are separate
controls, and a user who closes the console does not expect logging to stop — which is exactly what
the tooltip says, composed from the descriptor's `slash`.

## The `L` trap

`L` must be a **plain table holding only the keys you actually translate** — never an addon-wide
locale table. Many locale tables carry a metatable whose `__index` answers the key itself, so a
missing `L["STEP_START"]` answers `"STEP_START"` rather than `nil`, and the library's own default
never gets a chance to resolve. From DebugLog minor 3 onward the resolver uses `rawget`, so a
metatable-backed table no longer poisons the lookup — but passing a scoped table is still the
contract, because it is the only form that is correct on every minor.

## The empty `makeCloseButton`

**No shipped consumer passes it, and that is a recorded decision rather than an oversight.** As of
v1.5.0 the hook is exercised by nothing outside this library's own suite. It arrived at minor 4
alongside `applySkin`, both defaulting to what minor 3 did, specifically so BankLedger and LootHistory
could adopt the module without losing the 24×24 class-colored × their consoles then wore. Both have
since dropped it deliberately: Core minor 3 made the Ka0s edge the library's own default, at which
point overriding the close button meant re-specifying what the library already drew. Each seam file
carries an explicit note where the field used to be — `../BankLedger/core/DebugLogSetup.lua:111-116`
and `../LootHistory/core/DebugLogSetup.lua:125-130` — and LootHistory records the drop as
`LIBKA0S-18`/`-19`. `applySkin`, its twin, went the other way: two consumers, both still passing it,
both for the reason it was added.

The hook is **retained on purpose**, and not merely because `-1.0` forbids removing it. What it is
for is a host whose console chrome is not Ka0s chrome at all — a close control different in *kind*,
not in color — and that host does not exist in this collection because every host in this collection
is a Ka0s addon. A surface with no consumer inside a fleet that shares one visual standard is not
evidence the surface is wrong; it is evidence the standard is doing its job, which is the same reason
`applySkin` covers the whole chrome job for every case a Ka0s host has actually had.

Minor 12 is the first time the zero cost something. Converging the copy window onto `CopyWindow`
meant handing a field with no consumer across a major boundary, and Widgets had to grow
`makeCloseButton` at its own minor 7 to receive it — a field with no consumer on that side either.
The alternative was a hardcoded Core × upstream, which would have quietly narrowed a contract this
document has published since minor 4. An unused published field is still a published field, and the
cheap thing to do with one is honor it, not discover later which host was relying on it.

What follows for a reader is where the guarantee stops. The hook's behavior on the console window is
pinned by `tests/test_debuglog.lua` — the factory being called once per window, the `onClick` it is
handed really hiding the console, a `nil` answer being survivable exactly as Core's own is, and the
Copy/Clear offsets deriving from the returned button's width in both the wider-button and
unmeasurable-width arms — and the no-hook default is pinned on both windows. So what is fixed here is
the library's side of the contract: what the factory is called with, what it may answer, and what the
title bar does with either. What is *not* fixed by any host is the shape — nothing outside these
cases has ever asked the library for a close button, so the field's ergonomics are pinned by the
library's own assumptions about what such a host would want rather than by one. A first host arriving
later should treat a misfit as a library gap on first contact, the same way `applySkin`'s second host
did.

Nothing needs doing about this. Pass nothing and both windows close with Core's ×; the zero is
written down because an unrecorded decision is indistinguishable from a mistake, and a documented,
tested, unused field otherwise reads as one to every reader who finds it.

## Compatibility

The API is **additive-only**: a member or descriptor field may be added in a later minor, never
removed or repurposed, so a host written against minor 1 keeps working unmodified here.

Version 27.19.2.6.1 adds one string (`DIAG_QUEUED`) and no member, and changes nothing a host
without `stepReports = true` can observe. On an opted-in console a long diagnostics report fills a
step a frame and queues behind a report that is filling. A host suite that pins `DebugLog 26` or
`DebugLogDiagnostics 18` re-pins them at 27 and 19.

Version 23.14.1.5 adds no member and changes one thing a host can observe: a report's
`LibKa0s running:` line also lists the four Feed files when that major runs in the client. A host
suite that pins `DebugLogDiagnostics 13` re-pins it at 14.

Version 23.13.1.5 adds no member and changes one thing a host can observe: a report's
`LibKa0s running:` line also lists the Verdict files when that major runs in the client. A host
suite that pins `DebugLogDiagnostics 12` re-pins it at 13.

Version 23.12.1.5 adds no member and changes one thing a host can observe: a report's
`LibKa0s running:` line also lists the ForeverDB file when that major runs in the client, and the
identity section ends with the ForeverDB line. A host suite that pins `DebugLogDiagnostics 11`
re-pins it at 12; one that asserts the identity section's last line reads the line before it.

Version 23.11.1.5 adds two instance members (`Report`, `Serialize`), one lib-level member
(`Serialize`) and one string (`REPORT_WRITTEN`), and changes one thing a host can observe: a buffered
line's message is plain text, its escapes stripped, where it carried them verbatim. A host's
library-absent stub gains `Report` and `Serialize` for its parity case; a host suite that read a
color code out of `buffer`, `LastLine`, `FindLine` or `CopyText` reads the plain text there and the
color through the view. A host suite that pins `DebugLog 22`, `DebugLogDiagnostics 10` or
`DebugLogWindow 4` re-pins them at 23, 11 and 5.

Version 22.8.1.4 changes one thing a host can observe: a report's `LibKa0s running:` line also lists
the Role file when that major runs in the client. A host suite that pins `DebugLogDiagnostics 7`
re-pins it at 8.

Version 22.7.1.4 changes one thing a host can observe: a report's `LibKa0s running:` line also lists
the IconBrowser file when that major runs in the client. A host suite that pins `DebugLogDiagnostics 6`
re-pins it at 7.

Version 22.5.1.1 changes one thing a host can observe: a report's `LibKa0s running:` line also lists
the Toast file when that major runs in the client. A host suite that pins `DebugLogDiagnostics 4`
re-pins it at 5.

Version 22.4.1.1 adds a file and changes nothing a host without a registered skin owner can observe:
the console is built by `DebugLogWindow.lua` with the same paint calls. A registered owner's console
wears and follows its skin. Re-vendor the whole folder, so the new file arrives with the shell.

Version 21.4.1 changes one thing a host can observe: a report's `LibKa0s running:` line also lists
the Skin and SkinDefs files when that major runs in the client.

Version 20.3.1 changes one thing a host can observe: a report's `LibKa0s running:` line also lists
the Glow and Sim files when those majors run in the client. A host that parses the line reads more
entries, in the same `File minor` form. Otherwise one comment is corrected, and `DebugLog.lua`'s
minor moves only so a copy at 20 wins over the 19 every v1.66.0 to v1.74.0 consumer carries. A host that passes
`addonName` declares `close, copy, clear` on its `LibKa0s icons:` line, or those controls draw blank.

Version 19.2.1 changes nothing a host can observe. `lib:New`'s descriptor reads (the required-field
refusals and every optional field's default) moved, unchanged, out of the instance's closure to
file-level helpers, because the sighted complexity gate (kit revision 35, WowAddonStandards#6)
measured the closure at CCN 27. A field of the wrong type still reads as absent, and a refusal is
still raised at the host's call. The minor moves only so a copy at 19 wins over the 18 every v1.65.0
consumer carries.

Version 18.2.1 adds one file, two lib-level members (`GATE_MAX_KEYS`, `AT_ENABLE_MAX`), one
descriptor field (`onClear`) and four instance members (`DebugOnce`, `DebugChanged`, `DebugForget`,
`DebugAtEnable`), and changes no existing behavior: `Clear()` and `SetEnabled(true)` additionally
wipe memory only the new members keep, and `SetEnabled(true)` writes lines only `DebugAtEnable`
holds. A host's library-absent stub gains the four members for its parity case.

Version 17.2 adds one descriptor field (`diagnosticsEnablesLogging`) and changes one behavior: a
report run with logging off turns it on for the session first, where every earlier version left the
flag alone. A host that wants the old behavior sets the field to `false`.

Version 16.1 adds one string (`DIAGNOSTICS`) and one control, and changes the console's minimum width
where the report is installed. Version 15.1 adds nothing to the surface.

Version 14.1 adds four lib-level members, two strings, two descriptor fields and three instance
members. The one existing behavior it changes is the buffer: **3000 kept lines where version 13 kept
1500**, and up to 3128 raw entries where it held 1564. A host suite that writes a literal 1500, or
1500 plus a margin, to push the console past its cap, or asserts the cap as 1500, re-pins at
re-vendor, preferably on `lib.MAX_BUFFER` and `lib.BUFFER_SLACK` rather than on a new literal.
Otherwise it changes nothing while `TIME_COPY` is off. **A host's library-absent
DebugLog stub is an instance surface, so it gains `RunDiagnostics`, `BuildDiagnostics` and
`DebugVerb`** for its parity case: the stub's `RunDiagnostics` prints the collection's placeholder
line, `"%s is unavailable: the LibKa0s library did not load."` with `/<slash> diagnostics`, writes
nothing and returns 0 (`debug-logging-§14`). A host suite that
hard-codes the slack as `64` reads `lib.BUFFER_SLACK` instead: it is 128 at this version.

The one observable change at version 13 is `#buffer` past the cap, which may read up to 1564 rather
than 1500. Every method answers as version 12 did. A host suite that writes more than 1500 lines and
asserts `#D.buffer` or `D.buffer[1]` reads the raw array rather than the kept lines, and moves to
`D:BufferSize()`, `D:CopyText()` or `D:FindLine()`. On the 2026-09-24 grep of the ten consumers'
`tests/`, one suite does: PrettyChat's `tests/test_debuglog.lua` ("the buffer is capped and drops
its oldest lines first", 1520 lines, then `#D.buffer == 1500` and `D.buffer[1]` holding line 21).

The one thing that was *not* additive at version 12 is the **load-time floor**, still in place here,, and it sits below
the API rather than in it. `NEEDS_WIDGETS = 7` can make this major absent on a copy where minor 11
would have loaded — but only on a copy where `LibKa0s/` was vendored piecemeal, which the collection
does not permit. Re-vendor the whole folder and the floor is unobservable.

**Consumer census, v1.83.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these, and each is kept:

- `applySkin`: no consumer as of v1.83.0, kept because it remains the whole-job hook for a host that draws the debug console its own way; every host left it at the skinning rollout for the skin owner path.
