# `LibKa0s-Stepper-1.0` — version 1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Stepper surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Stepper-1.0` |
| Files and minors | `Stepper.lua` minor **1** |
| Shipped in | v1.137.0 (unreleased) |
| Status | Superseded |
| Supersedes | — (the first version of this major) |
| Superseded by | [version 2](./version-2-docs.md) (v1.140.0) — the load-time announcer (`Announce`, `ANNOUNCE_*`) and the descriptor's `announce` and `host` fields |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); a `LibKa0s-Lifecycle-1.0` latch is optional and read through its `IsDown` |
| Confirm in-game | `LibStub("LibKa0s-Stepper-1.0").MODULES` → `{ Stepper = 1 }` |

## What changed at this version: the major is new (`PL-LK-149`, LibKa0s#149)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-149`). Ka0s Item Search's NPC
Search froze the client for 5-7 s on its first open (2026-12-18): a 0.9 s index build in one frame,
stacked on a ForeverDB_Full load. The fix was a stepper in Item Search's `modules/NPCSearch.lua`:
one budgeted step a frame, paused in combat, canceled at the stand-down, never in the frame a large
load ran in. LibKa0s#149 asks for that loop as a reusable piece, so any host that builds something
big writes only its step. The owner's step budget of 2026-12-19 is 5 ms.

## What this major is

**A loop around the host's step.** The host keeps its own progress (a cursor, a queue, a coroutine)
and hands the stepper a function that does about `budget` ms of the work and answers whether it is
done. The stepper decides *when* a step runs: one a frame, in a later frame than the caller's, never
in a skipped frame or under a hold, never in combat unless asked, never while the host is stood down.

## Lib-level surface

| Member | Kind | What it is |
|---|---|---|
| `New(descriptor)` | function | Creates a stepper (below). Called `Stepper:New{...}` |
| `SkipFrame()` | function | Take no step in this frame: a large load ran in it. Every stepper whose step lands in the same frame (the same `GetTime()`) re-arms for the next |
| `Hold(key)` | function | Hold every stepper off while `key` is held (a load pending). A key already held is a no-op; answers true when this call took it |
| `Release(key)` | function | Release `key`, and skip the frame it is released in. A key not held is a no-op; answers true when this call released it |
| `FrameFree()` | function | Whether a step may run in this frame: no hold taken and the frame not skipped |
| `Holds()` | function | The held keys, sorted, in a fresh table |
| `BUDGET_MS` | number | 5: one step's budget in ms, the owner's ruling |
| `OVER_FACTOR` | number | 2: a step over `OVER_FACTOR` x its budget is counted and logged as over |
| `WhenIdle(key, fn)` | function | The idle queue (below): queue `fn` to run once this session at the idle moment. Answers true when this call queued it |
| `RunIdle(key)` | function | Run `key`'s queued job now, in the caller's frame, and take it off the queue. Answers true when it ran |
| `IdleState(key)` | function | `"queued"`, `"done"` (ran this session) or nil |
| `IDLE_DELAY` | number | 5: seconds after `PLAYER_ENTERING_WORLD` before the first idle job |

The holds and the skipped frame are shared by every stepper in the client and by every vendored copy
of this major (the newest minor's table is the one copy LibStub keeps). LibKa0s#150's ForeverDB load
scheduler raises them; a host's own large load raises them the same way:
`Stepper.Hold("myload")` while it is pending, then `Stepper.Release("myload")` in the frame it ran.

## The stepper: `Stepper:New(descriptor)`

| Field | Kind | |
|---|---|---|
| `name` | string | Required. Names the stepper in its debug lines |
| `step` | function | Required. `step(budgetMs, stepper)`: about `budgetMs` ms of the host's work; answers true when the work is done, anything else for "more" |
| `budget` | number | Optional. ms a step; `BUDGET_MS` (5) by default |
| `combat` | string | Optional. `"pause"` (the default): no step in combat, resume at `PLAYER_REGEN_ENABLED`. `"run"`: step in combat too |
| `lifecycle` | table | Optional. A `LibKa0s-Lifecycle-1.0` latch: no step while its `IsDown()` |
| `onDone` | function | Optional. `onDone(stats)` when a run finishes |
| `debug` | function | Optional. `debug(tag, message)`, the host's gated sink (`D.Debug` of a LibKa0s-DebugLog-1.0 console fits): one `TIMING` line when a run finishes and one for each step over `OVER_FACTOR` x the budget |

`New` raises on a missing descriptor, name or step. It answers a stepper with:

| Member | What it does |
|---|---|
| `st:Start()` | Arms the stepper: a `C_Timer.NewTimer(0)` handle, so the first step runs in a later frame, never inside the caller. A run already armed or waiting for combat's end is left as it is (true). A finished, canceled or idle stepper starts a new run with fresh counts. Answers false, arming nothing, while the lifecycle latch is down or where the client has no `C_Timer.NewTimer` |
| `st:Cancel()` | Cancels the pending handle and any combat wait. The host's progress is its own: a later `Start` goes on from it. Answers true when something was pending |
| `st:State()` | `"idle"`, `"armed"`, `"combat"` (waiting for its end), `"down"` (the latch stopped it) or `"done"` |
| `st:IsRunning()` | Whether a run is under way: armed or waiting for combat's end |
| `st:Stats()` | The current or last run's counts, in a fresh table: `steps`, `ms` (the ms of steps in all), `largest`, `over` (steps over `OVER_FACTOR` x the budget), `skipped` (frames a hold or a skip cost), `runs` (finished this session) and `state` |
| `st.name`, `st.budget` | The descriptor's name and the budget in use |

## One frame of a running stepper

When its handle fires, in this order:

1. **The latch.** With a `lifecycle` latch that is down, no step: the state is `"down"` and nothing is armed.
2. **The frame.** Under a hold or in a skipped frame (`FrameFree()` false), no step: `skipped` counts it and the next frame's handle is armed.
3. **Combat.** In combat (`InCombatLockdown()`) with `combat` not `"run"`, no step: the state is `"combat"` and the stepper waits on the one shared `PLAYER_REGEN_ENABLED` frame, which arms its next handle (it never steps in the event itself).
4. **The step.** `step(budget, stepper)` runs, timed with `debugprofilestop`. A true answer ends the run (`"done"`, `runs` + 1, the finished line, `onDone(stats)`); anything else arms the next frame's handle. A step that raises arms nothing, so a broken step stops rather than raising every frame.

The lines, through `debug` when given:

- `<name> step <n>: <ms> ms (over the <budget> ms budget)` for a step over `OVER_FACTOR` x the budget;
- `<name>: <n> steps, <ms> ms of steps in all, largest step <ms> ms` when a run finishes;
- `<name>: <n> steps (no clock)` when it finishes where `debugprofilestop` is missing: the stepper still steps and counts, and the ms fields are nil.

## The idle queue

Added at this version, before its release (`PL-LK-X7`, the perf audit's X-7: the settings panel's
font preload ran in a tab's first frame). Some work no frame the player caused should pay for: it
is wanted soon after login, not at a moment the player chose. The owner's ruling of 2026-12-19
puts it in the idle slot, once a session across hosts. `WhenIdle(key, fn)` queues it:

- **When.** `IDLE_DELAY` (5) seconds after `PLAYER_ENTERING_WORLD`, the same few seconds as
  `LibKa0s-ForeverDB-1.0`'s idle load. One job a frame, in the order queued; the job's own frame is
  a timer's, never the caller's. A job queued after the idle moment runs on the next free frame. The
  moment is anchored on `PLAYER_ENTERING_WORLD` alone (a host's `lib:New` runs at `ADDON_LOADED` or
  `PLAYER_LOGIN`, both before it); `IsLoggedIn` is not read, so a harness answering it true arms no
  timer at load. A copy whose first job comes after the world was entered (a load-on-demand addon)
  waits for the next loading screen, which the host's `RunIdle` fallback covers; a later loading
  screen arms nothing again once the moment came.
- **Never in combat, a skipped frame or under a hold.** In combat the queue waits for
  `PLAYER_REGEN_ENABLED` and runs on a later frame; under a hold or in a frame `SkipFrame` marked, it
  tries the next frame.
- **Once a session, across hosts.** A key is spent once it ran: a second `WhenIdle` for it, from any
  host or vendored copy, is a no-op (the first `fn` is kept). The state is on the library table
  (`Stepper.__idle`), the event frame (`Stepper.__idleFrame`, made on the first job, so a client with
  no job pays for no frame) is one for every copy, and both it and each timer resolve the live copy
  at call time.
- **A job that is long** starts a stepper from its `fn`; the queue decides only when it begins.
- **The fallback.** `RunIdle(key)` runs a queued job now, for a host that needs the work before the
  idle moment came (the settings panel's first show does this for the font preload, and the skin
  picker's first show for its face warm, `PL-LK-X8`); the idle moment then skips it.
- **A job that raises** reaches `geterrorhandler()` and costs no other job.

`WhenIdle` raises on an empty key or a missing `fn`. `Stepper.__resetIdle()` forgets every job for
tests; a host never calls it.

## The stand-down

The host's `standDown` calls `st:Cancel()`, so a stood-down host has nothing left to wake: no
handle in the queue and no combat wait. The `lifecycle` field is the belt to that: a handle that
fires while the latch is down takes no step, and `Start` refuses while it is down. After the
stand-up the host calls `Start` again, and the next step goes on from its own progress.

## What a headless harness answers

The kit's `C_Timer.NewTimer` queues the handle and honors `Cancel`; `__fireTimers()` is one frame
when `__now` (the `GetTime()` answer) is moved before it. `InCombatLockdown` and `debugprofilestop`
are settable. The shared combat frame is `Stepper.__combatFrame`; firing its `OnEvent` with
`PLAYER_REGEN_ENABLED` is combat's end. `tests/test_stepper.lua` is the worked example. For the idle
queue, fire `PLAYER_ENTERING_WORLD` (and `PLAYER_REGEN_ENABLED`) through `Stepper.__idleFrame`'s
`OnEvent`, then run frames; `tests/test_stepper_idle.lua` is its example, and
`tests/test_options_fontpreload.lua` a consumer's.

## Adopting it

A host with a build that can run past the step budget in one frame (an index, a sorted list, a
SavedVariables walk):

1. Make the build resumable: keep a cursor, and do about `budget` ms of work per call.
2. `local st = Stepper:New{ name = "...", step = fn, lifecycle = lc, onDone = repaint, debug = D.Debug }`.
3. `st:Start()` where the build is wanted; show a LibKa0s-Widgets-1.0 `LoadingState` meanwhile, and
   hide it in `onDone`'s repaint.
4. `st:Cancel()` in the host's `standDown`.
5. A large load of the host's own holds `Stepper.Hold(key)` while pending and `Release`s it in its
   frame.

## What is not here

- **No coroutine.** A coroutine per host would hide the progress the host must keep anyway, and
  would make a step's cost the yield's, not the host's.
- **No budget enforcement.** The stepper cannot stop a step that runs long; it measures, counts and
  says so. The offline perf scenarios (`tests/perf.lua`) hold the largest step to its ceiling.
- **No load.** Loading data is LibKa0s#150's scheduler's job; the stepper only keeps out of its frame.
