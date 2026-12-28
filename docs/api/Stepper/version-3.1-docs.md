# `LibKa0s-Stepper-1.0` — version 3.1

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Stepper surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Stepper-1.0` |
| Files and minors | `Stepper.lua` minor **3** · `StepperIndex.lua` minor **1** |
| Shipped in | v1.148.0 |
| Status | **Current** |
| Supersedes | [version 3](./version-3-docs.md) (v1.140.1) — the same surface without `Stepper.Index` |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called); a `LibKa0s-Lifecycle-1.0` latch is optional and read through its `IsDown` |
| Confirm in-game | `LibStub("LibKa0s-Stepper-1.0").MODULES` → `{ Stepper = 3, StepperIndex = 1 }` |

## What changed at this version: `Stepper.Index` (`LK-19A`)

`StepperIndex.lua` is new, minor **1**, paired on the shell's minor; `Stepper.lua` does not move. Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item `LK-19A`, for SearchMaster#19: an index should be rebuilt when the data under it changed and at no other time.

- **`Stepper.Index:New(descriptor)`** answers an index that reads its sources on every call, does no work while they are the same tables, rebuilds a budget at a time when they are not, and answers from the last finished data meanwhile ([below](#an-index-over-somebody-elses-data-stepperindex)).
- **`Stepper.Index.Slice(budgetMs)`** answers one step's budget for several indexes to share.
- **`store` and `index:SaveStep(budget)`** (`LK-19D`): finished data kept in a saved copy of the host's, read before anything is built and written a step at a time.
- Tests first: `tests/test_stepper_index.lua`, new, red without the file.

**What a consumer owes:** nothing in code. A suite pinning the `MODULES` table adds `StepperIndex = 1`; a harness that loads library files by name adds `StepperIndex.lua` after `Stepper.lua`.

## What changed at version 3: the end line alone (`LN-LK-02`)

`Stepper.lua` moves 2 -> **3**. Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`, item `LN-LK-02`.
The owner's ruling of 2026-12-23, after the first in-game look at version 2: "change the indexing
message to just the done message to reduce clutter and spam". A host's summary now prints **one
line**, its end line ("Indexing done: ForeverDB 0.52 s, creatures 1.94 s (374 steps), recipes
0.03 s"), and never the start line ("Indexing: ..."). Everything else is as version 2 had it: one
summary per host, a shared job once across hosts, the `ANNOUNCE_LINGER` wait, "paused for combat",
and a disabled host's summary dropped unprinted.

- **Removed: `ANNOUNCE_STRINGS.ANNOUNCE_START`** (was `"Indexing: %s..."`). No line reads it. This is
  a contract change to a member's contents, not a member: the member list (`members-3.json`) is the
  same as version 2's. A host `L` that carries an `ANNOUNCE_START` translation is never read; a host
  that reads `Stepper.ANNOUNCE_STRINGS.ANNOUNCE_START` itself now gets nil. No released host reads it
  (the four adopters of version 2 carry it only in comments and test strings, on unmerged branches).
- **Removed: the start line's next-frame handle.** A `Begin` arms no `C_Timer.NewTimer(0)` handle; the
  summary's only timer is the linger. `Stepper.__announceFlush`, the private member that handle
  called, is gone. A host test that counted the handles a `Begin` arms counts one fewer.
- **Unchanged:** every `Announce` member's signature and answer, the descriptor's `announce` and
  `host`, `Stats().paused`, `ANNOUNCE_LINGER`, `ANNOUNCE_JOBS`, the end line's words and form, and
  the library's seams.

A host test that asserted the start line (`"Indexing: <job>..."` as the first line, or two lines
where there is now one) expects the end line alone: line 1 is the end line.

## What changed at version 2: the load-time announcer (`LN-LK-01`)

`Stepper.lua` moved 1 -> 2. Ka0sAddonsCommonTasks `docs/2026-12-23-LOAD_NOTICES/`, item `LN-LK-01`.
The owner's request of 2026-12-23: "whatever indexing is going on at load, give a start and end
notification in the chat frame that this activity is happening (also time taken for the activity at
the end step) - do this for all addons where this activity is happening". The rulings: **one summary
per addon** (one start line naming the jobs it runs, one end line with each job's time once all of
them are done, two to four lines a login across the collection) and a **per-addon setting**,
"Announce load-time indexing in chat", default on, which the host passes as its `enabled()`.

- **`Announce`** (2), a table of six members: `Host`, `Unhost`, `Active`, `Begin`, `End`,
  `Drop` (*The load-time announcer* below).
- **`ANNOUNCE_LINGER`** (2): 3, the seconds a summary whose jobs have all ended waits for another.
- **`ANNOUNCE_JOBS`** (2): the shared library job keys, `foreverdb`, `foreverdbFull`,
  `creatures`, `creaturesRebuild` and `recipes`.
- **`ANNOUNCE_STRINGS`** (2): the announcer's English words, keyed for a host's `L`.
- **The descriptor's `announce` and `host`** (2): a stepper whose run is load-time work announces
  itself, Begin at its first real step and End when it finishes, with its step count.
- **`st:Stats()`'s `paused`** (2): whether the run waited for combat's end after its first step.
- The library's own seams call it: LibKa0s-ForeverDB-1.0's load frame (`ForeverDBLoad.lua` 3) and
  stepped creature build (`ForeverDBCreatures.lua` 4), and LibKa0s-Recipes-1.0's index job
  (`Recipes.lua` 4). Their documents say what each announces.

Nothing changes for a host that registers no Announce host: every call returns at once and
allocates nothing (measured: 40,000 guarded calls, 0 KB, `tests/test_stepper_announce.lua`).

## What changed at version 1: the major is new (`PL-LK-149`, LibKa0s#149)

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
| `Index` | table | An index over somebody else's data (below, since 3.1): `New`, called `Stepper.Index:New{...}`, and `Slice(budgetMs)` |
| `Announce` | table | The load-time announcer (below, since 2): `Host`, `Unhost`, `Active`, `Begin`, `End`, `Drop` |
| `ANNOUNCE_LINGER` | number | 3: seconds a summary whose jobs have all ended waits for another before its end line (since 2) |
| `ANNOUNCE_JOBS` | table | The shared library job keys (since 2): `FOREVERDB = "foreverdb"`, `FOREVERDB_FULL = "foreverdbFull"`, `CREATURES = "creatures"`, `CREATURES_REBUILD = "creaturesRebuild"`, `RECIPES = "recipes"` |
| `ANNOUNCE_STRINGS` | table | The announcer's English words, keyed for a host's `L` (since 2; below; `ANNOUNCE_START` removed at 3) |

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
| `announce` | string | Optional (since 2). A job key: the run is load-time work, announced through `Announce`: `Begin(host, announce)` at its first real step (never inside `Start`, never in a frame it took no step in), `End(host, announce, { steps, paused })` when it finishes. A canceled run, or one a raising step left before a new `Start`, is dropped unprinted |
| `host` | string | Optional (since 2). The host's `Announce:Host` key the job belongs to; a shared library job key needs none |

`New` raises on a missing descriptor, name or step, and from minor 2 on an `announce` or `host` that
is not a non-empty string. It answers a stepper with:

| Member | What it does |
|---|---|
| `st:Start()` | Arms the stepper: a `C_Timer.NewTimer(0)` handle, so the first step runs in a later frame, never inside the caller. A run already armed or waiting for combat's end is left as it is (true). A finished, canceled or idle stepper starts a new run with fresh counts. Answers false, arming nothing, while the lifecycle latch is down or where the client has no `C_Timer.NewTimer` |
| `st:Cancel()` | Cancels the pending handle and any combat wait. The host's progress is its own: a later `Start` goes on from it. Answers true when something was pending |
| `st:State()` | `"idle"`, `"armed"`, `"combat"` (waiting for its end), `"down"` (the latch stopped it) or `"done"` |
| `st:IsRunning()` | Whether a run is under way: armed or waiting for combat's end |
| `st:Stats()` | The current or last run's counts, in a fresh table: `steps`, `ms` (the ms of steps in all), `largest`, `over` (steps over `OVER_FACTOR` x the budget), `skipped` (frames a hold or a skip cost), `runs` (finished this session), `state` and, since 2, `paused` (the run waited for combat's end after its first step) |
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

## The load-time announcer

Added at minor 2 (`LN-LK-01`). Whatever indexing a host runs at load says so in chat: one end line
with each job's time, once all of them are done. From minor 3 (`LN-LK-02`) there is no start line. `Stepper.Announce` carries it; every member takes
a colon call (`A:Begin(...)`) or a dot call (`A.Begin(...)`).

| Member | What it does |
|---|---|
| `Announce:Host(hostKey, opts)` | Registers a host, or re-registers it in its place. Raises on an empty `hostKey` or a missing `opts.print` |
| `Announce:Unhost(hostKey)` | Forgets a host: its summary closes unprinted and a shared job attributed to it is forgotten (the seam's later `End` is a no-op). Answers whether it was registered |
| `Announce:Active()` | Whether any host is registered: the seams' guard, so a hot path allocates nothing without one |
| `Announce:Begin(hostKey, jobKey)` | A job begins now. `hostKey` nil for a shared library job. Answers true when recorded; false with no host, a disabled or unregistered host, no host for a shared job, in combat, or while the same job runs |
| `Announce:End(hostKey, jobKey, opts)` | A job ends now. `opts` (optional): `steps` (the frames it took; named when more than one) and `paused` (true when it waited for combat's end). Answers true when a running job was ended |
| `Announce:Drop(hostKey, jobKey)` | Forgets a running job unprinted (canceled, or its build raised). Answers true when one was running |

**The host's options.**

| Field | Kind | |
|---|---|---|
| `print` | function | Required. `print(text)`: the host's chat print, which adds its own chat prefix |
| `enabled` | function | Optional. `enabled() -> boolean`: the host's "Announce load-time indexing in chat" setting AND not stood down AND not perf-held AND not in test mode. Read at each `Begin` and again when each line is due; only `true` reads on, and a raise reads off and reaches `geterrorhandler()`. Absent: always on |
| `label` | function | Optional. `label(jobKey) -> string`: the job's localized name. nil or `""` falls back to the host's `L` for a shared job (else English), and to the job key for a host's own job |
| `L` | table | Optional. The host's locale table, read with `rawget` for `ANNOUNCE_STRINGS`' keys, so an AceLocale table that answers its key on a miss reads English for a key it has not got |
| `shared` | table | Optional. The shared jobs (`ANNOUNCE_JOBS` values) the host takes part in, as a list or a set. A host is attributed only the shared jobs it lists; a host with none gets none |

**Jobs.** A host's own job is `Begin(hostKey, jobKey)` / `End(hostKey, jobKey, opts)`, or a stepper's
`announce` field. A shared library job (`ANNOUNCE_JOBS`) is begun by the library's own seam with
`hostKey` nil, and a host key passed for one is ignored, so a host cannot double one: the job is
attributed at `Begin` to **one** host, the first registered whose `shared` lists it and whose
`enabled()` answers true. Every other host that wished it prints nothing about it (no "shared with"
note: the owner asked for two to four lines a login). With no such host nothing is recorded and
nothing prints. A job begun again while it runs is a no-op; `End` and `Drop` on a job not running are
no-ops. **Nothing begins in combat**: every library job already pauses or waits in combat.

**The clock.** Wall time from `Begin` to `End`, read off `debugprofilestop` (ms), or `GetTime() x 1000`
where it is missing. Never a debug-gated clock: a host's own timing helper that answers nil with its
debug log off (Item Search's `Timing.Clock`) is why the request's step totals read wrong.

**The summary, and how long its window is.** A host's summary opens at its first `Begin` and prints
nothing while a job runs (minor 3; minor 2 printed a start line the frame after).

1. **A job beginning later joins the summary**: it is named in the end line.
2. **The end line** is due once every job the summary holds has ended. It waits `ANNOUNCE_LINGER`
   (3) seconds for a job that chains on the last (the creature indexes start a frame after the
   ForeverDB load); a `Begin` within it cancels the wait and joins. Then the end line prints and the
   summary closes.
3. **A job beginning after that opens a new summary.**

With no `C_Timer.NewTimer`, the end line prints at the last `End`.

**Combat.** A job running when combat starts (`PLAYER_REGEN_DISABLED`, heard on one frame,
`Stepper.__announce.frame`, made at the first job and registered only while a job runs) is noted
"paused for combat" in the end line; `End`'s `paused` says the same from the host's side.

**Silent.** No host registered: every call returns false at once and allocates nothing. A disabled
host's job is never recorded, and a summary whose host reads disabled when a line is due is dropped
unprinted. A host's `print` that raises reaches `geterrorhandler()` and costs no other line.

**The lines** (English; each `%s` is the host's label or the library's job name):

```text
Indexing done: ForeverDB 0.52 s, creatures 1.94 s (374 steps), recipes 0.03 s
Indexing done: creatures 1.94 s (374 steps, paused for combat)
```

A job's steps are named when more than one; its time is omitted where no clock answers. The words are
`ANNOUNCE_STRINGS`' keys, each overridable through the host's `L`:

| Key | English |
|---|---|
| `ANNOUNCE_DONE` | `Indexing done: %s` (each job's part joined by `", "`) |
| `ANNOUNCE_SECONDS` | `%.2f s` |
| `ANNOUNCE_STEPS` | `%d steps` |
| `ANNOUNCE_PAUSED` | `paused for combat` |
| `ANNOUNCE_JOB_FOREVERDB` | `ForeverDB` (the base load) |
| `ANNOUNCE_JOB_FOREVERDB_FULL` | `ForeverDB_Full` (an idle Full load) |
| `ANNOUNCE_JOB_CREATURES` | `creatures` (the creature indexes' first build) |
| `ANNOUNCE_JOB_CREATURES_REBUILD` | `creature rebuild` (their rebuild, after ForeverDB_Full came in) |
| `ANNOUNCE_JOB_RECIPES` | `recipes` (the recipe index) |

**The library's seams** (each its major's document has the detail):

| Job key | Seam | When |
|---|---|---|
| `foreverdb` | LibKa0s-ForeverDB-1.0's load frame (`ForeverDBLoad.lua` 3) | The scheduler loads the base, at the idle moment or on a host's `RequestLoad`; a base already loaded by another addon or a lookup is not announced |
| `foreverdbFull` | The same frame | ForeverDB_Full loaded **at the idle moment**; a Full asked for by a window's open is not load-time work and says nothing |
| `creatures`, `creaturesRebuild` | `PrepareIndexesStep` (`ForeverDBCreatures.lua` 4; 5) | The first step in which an index is built begins it (from 5; the first that finds work at 4) (`creaturesRebuild` when some index was already built), the step that answers done ends it with the steps that did work |
| `recipes` | The recipe index job (`Recipes.lua` 4) | The job's creation begins it, `lib.__built` ends it, whichever stepper or lookup advanced it; a job dropped for swapped data, or raising, is dropped |

The state lives on `Stepper.__announce`, shared by every vendored copy as the holds are; its timers and
event frame resolve the live copy at call time. `Stepper.__resetAnnounce()` forgets every host and
summary for tests; a host never calls it.

## An index over somebody else's data: `Stepper.Index`

For data another addon or a data file owns, which the client can swap for another table: rebuilt when
that happened, and at no other time. `LibKa0s-ForeverDB-1.0`'s creature indexes and
`LibKa0s-Recipes-1.0`'s recipe indexes run on it. **An addon that indexes only its own player data
(a loot history, a ledger) need not move**: it knows what it just wrote and can keep its index in step.

| `Stepper.Index:New{...}` field | Kind | |
|---|---|---|
| `name` | string | Required. Names the index |
| `sources` | function | Required. `function() -> { table\|false, ... }`: the tables it is built from, `false` for one that is not there, always in the same order. Called once by every method, so it only looks up tables |
| `build` | function | Required. `function(sources, tick, stepped) -> data, rows` |
| `same` | function | Optional. `function(oldSources, newSources, tick) -> boolean`: whether the finished data is right for the new sources as it stands |
| `extend` | function | Optional. `function(data, oldSources, newSources, tick) -> data, rows`, or nil to build. It makes new data and never edits the old, which still answers |
| `store` | table | Optional. `{ load = function(tick) -> data, rows, sources \| nil, save = function(data, rows, sources, tick) }`: a saved copy. `sources` is the list the saved data stands for, in `sources`' own order |
| `announce`, `host` | string | Optional. The `Announce` job key, and the host's key (a shared library job needs none) |
| `combat` | string | Optional. `"pause"` (the default): no step in combat. `"run"`: step in combat too |

`New` raises, naming the field, on a missing `name`, `sources` or `build`, a `same` or `extend` that
is not a function, or a `store` without `load` and `save`.

| Method | What it answers |
|---|---|
| `index:Get()` | `data, current`: the last finished data, and whether it is built from the sources read now. `nil, false` before a first build; `nil, true` when no source is there. Never builds |
| `index:Step(budget)` | `done, reason`: `true, nil`; `false, "pending"`; or `false, "combat"`, with nothing done. `budget` is ms, a slice, or nil for `BUDGET_MS` |
| `index:Ready()` | `ready, reason`: `true, nil` when the finished data is current or no source is there; `false, "pending"` while a job runs; `false, "unbuilt"` with none |
| `index:Finish(fresh)` | The data, finished in this frame: on from where the steps were, or with `fresh` true from the start in one step. Does nothing when the data is current. **It does not look at combat**: a caller that must not build there asks first |
| `index:Status()` | A new table: `built`, `current`, `pending`, and of the last finished job `ms` (nil with no clock), `kb`, `rows`, `steps` and `how` (`"built"`, `"kept"`, `"extended"` or `"saved"`; nil before one) |
| `index:SaveStep(budget)` | `done, reason`, as `Step`: hands `store.save` what the last job built, a step at a time. `true, nil` when nothing waits (no store, nothing built, or loaded data). The host calls it once `Step` is done |
| `index:Reset()` | Forgets the data, the job and what waits to be saved. The store is not touched |

**The rules.**

- **Sources are compared by identity**, entry by entry. A version text or a row count is never read: the same version can hold other rows.
- **A finished index is replaced only by a finished one.** Until then `Get` answers the old data with `current` false.
- **A source that changes during a build** drops the job, and its notice, and the next step starts on the tables there now.
- **With finished data**, a job asks `same`, then `extend`, then `build`. With none it builds.
- **With a `store` and no finished data**, a job calls `store.load` first. Data built from the sources read now is finished as it stands (`"saved"`); data from others answers meanwhile, with `current` false, and goes on to `same`, `extend` or `build`. Nil builds. No notice begins for a job that only loads.
- **`SaveStep` saves what was built or extended, once**, and never what was loaded. Whether a copy is still right is for `load` to say: nothing here reads a version. A half-saved index that is replaced is dropped, so `save` must put its result in place only at its end.
- **`tick()`** is called once an entry, `tick(n)` for `n` entries at once, `tick(true)` after something heavy, which reads the clock there and then. It yields when the step's budget is spent and does nothing in a build in one go. It must not be called inside `table.sort` or across any other C function.
- **`stepped`** is false only under `Finish(true)`, where the build cannot yield and may sort a long list in one call.
- **A build that raises** loses its job and drops its notice; the error comes out of `Step` or `Finish` with its own text, and the next call starts afresh.
- **With no `debugprofilestop`** a budget counts entries, 200 for each ms and at least one.

**Several indexes in one step.** `Index.Slice(ms)` is handed to each `Step` in turn. `slice:Spent()` is
false until some index has worked under it, so even the smallest slice moves one of them; once it is
spent, a further `Step` answers `false, "pending"` and does nothing.

```lua
local byNode = Stepper.Index:New{
  name = "My nodes",
  sources = function() return { type(NodeDB) == "table" and NodeDB.rows or false } end,
  build = function(sources, tick)
    local out, n = {}, 0
    for id, row in pairs(sources[1]) do
      out[row.name] = id
      n = n + 1
      tick()
    end
    return out, n
  end,
}
local st = Stepper:New{ name = "My nodes", step = function(ms) return byNode:Step(ms) end, lifecycle = lc }
st:Start()
local names, current = byNode:Get()   -- nil until the first build is done
```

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
`tests/test_options_fontpreload.lua` a consumer's. For the announcer, register a host whose `print`
collects lines, move `__profileMs` (the `debugprofilestop` answer) between `Begin` and `End`, fire the
handles armed with no delay for a frame and every handle for the linger;
`tests/test_stepper_announce.lua` and `tests/test_announce_seams.lua` are the examples.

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

**The load-time notice** (minor 2; the end line alone from minor 3). A host that runs indexing at load:

1. Adds a profile setting "Announce load-time indexing in chat", default on.
2. At `OnEnable`, when `Stepper.Announce` exists (an older winning copy has none; guard on it):
   `Stepper.Announce:Host("<Addon>", { print = <its chat print>, enabled = <the setting AND not stood
   down AND not perf-held AND not test mode>, label = <its localized job names>, L = <its locale>,
   shared = { <the ANNOUNCE_JOBS it wished> } })`.
3. Gives each of its own load-time steppers `announce = "<jobKey>"` and `host = "<Addon>"`, or brackets
   its own job with `Begin` and `End`.
4. Calls nothing for the shared jobs: the library's seams announce them.

## What is not here

- **No coroutine in `Stepper:New`.** `Stepper.Index` runs one, over a build that owns its whole progress. A coroutine per host would hide the progress the host must keep anyway, and
  would make a step's cost the yield's, not the host's.
- **No budget enforcement.** The stepper cannot stop a step that runs long; it measures, counts and
  says so. The offline perf scenarios (`tests/perf.lua`) hold the largest step to its ceiling.
- **No load.** Loading data is LibKa0s#150's scheduler's job; the stepper only keeps out of its frame.
