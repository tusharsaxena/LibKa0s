# `LibKa0s-Toast-1.0` — version 6

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Toast surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Toast-1.0` |
| File | `Toast.lua` minor **6** |
| Shipped in | v1.142.0 |
| Status | **Current** |
| Supersedes | [version 5](./version-5-docs.md) (v1.129.0 – v1.141.0) — every toast drew fully opaque and every alert played on the `"Master"` channel, with no field to change either |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` ≥ 1 (`NEEDS_CORE = 1`) |
| Optional at call time | Core's `ApplySkin` and `MakeCloseButton`, each presence-checked; through them, `LibKa0s-Media-1.0` (the close icon) and `LibKa0s-Skin-1.0` (the owner's skin), neither read by this file |
| Confirm in-game | `LibStub("LibKa0s-Toast-1.0").MODULES` → `{ Toast = 6 }` |

## What changed at this version: the toast's opacity and its sound channel (SC-2, SC-50)

`Toast.lua` moves 5 -> **6**. These are the library's settings coverage items SC-2 and SC-50
(`docs/settings-coverage/2026-12-24/`), ruled **build** by the owner on 2026-12-24 (options-ui-§25 to
options-ui-§28, WowAddonStandards v2.138.0). Without either new field a toast draws and sounds exactly
as at version 5 (options-ui-§26).

- **`d.alpha`** (*value or getter*, **6**): every toast's opacity, clamped to `ALPHA_MIN` .. `ALPHA_MAX`
  (0.1 .. 1); anything that is no plain number (a secret is asked about first) is `1`, today's draw.
  It is set on each toast's frame as it shows. The close mark ignores it (`SetIgnoreParentAlpha(true)`,
  presence-checked) and stays at full opacity, since it is the one way to dismiss a sticky toast
  (frame-layering-§2; PBR-LK-4 of the v1.142.0 review).
- **`SetAlpha(a)`** (instance, **6**): the opacity at runtime, for a host's settings row. `a` replaces
  `d.alpha` until the next `Refresh`, clamped the same way, and reaches every toast on screen at once;
  `nil` goes back to `d.alpha`. Answers the opacity now in force. **`Refresh()`** drops it and re-reads
  `d.alpha` onto every toast on screen, as it does for `SetStack`.
- **`d.channel`** (*value or getter*, **6**): the game sound channel the alert plays on, read as each
  toast shows, for the file path and the kit path alike: one of `CHANNELS` (`"Master"`, `"SFX"`,
  `"Dialog"`, the call-out's list); anything else is `DEFAULT_CHANNEL`, `"Master"`, today's channel.
- **Lib-level members** (**6**): `ALPHA_MIN`, `ALPHA_MAX`, `CHANNELS`, `DEFAULT_CHANNEL`
  (`members-6.json`). A settings row for the channel reads `CHANNELS` for its choices; its tooltip in
  options-ui-§33's glossary words is "The game's volume slider the sound follows."

Cases: `tests/test_toast_coverage.lua` (new, ten cases: the defaults reproduce version 5, each field
as a value and a getter, the clamp, `SetAlpha` on each of a stack of three and on the next to show,
`Refresh` ending it, the close mark at full opacity under `d.alpha` 0.1, and an unknown channel on
Master; every reach case red under version 5).
`tests/test_toast.lua` pins `Toast` 6.

**What a consumer owes at its re-vendor:** nothing unless it adopts. A host that exposes the rows passes
`alpha` and `channel` as getters of its profile, calls `SetAlpha` from its opacity row's `onChange`
(or `Refresh`), adds the two defaults (`1`, `"Master"`; new keys, no migration) and smoke rows with blank
Results (options-ui-§28). A degradation stub gains `SetAlpha` (answering `1`). A suite pinning `Toast` 5
re-pins 6. The consumers are Character Ledger, Combat Trail, Drop Watcher, Quick Comms and Trade Craft
(each through its own toast setup).

## What changed at version 5: the size readers ask about a secret first (`LKA-25`)

``Toast.lua` moves 4 -> **5**.` A value that may be secret is asked about with `issecretvalue` (read bare, at call time) before
anything compares it, as v1.124.1 did for every reader named `finite` (`F-011` of the library's
2026-12-08 review, `LKA-25` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`). In the
client `type()` of a secret number answers `"number"` and any comparison of it raises. No member,
argument or answer moves for a plain number; no reaching path was known.

- **Every positive-number read** (**5**): the builder's returned width and height, and the
  descriptor's `width`, `height`, `scale`, `duration` and `maxQueue` (`scale` and `duration` may be functions),
  read through one helper. A secret is no value there: a secret width or height leaves the frame at
  its size (the descriptor's, else `WIDTH` x `HEIGHT`), and a secret descriptor field takes its
  default, where version 4 raised "attempt to compare" out of `Show`.

## What changed at version 4: the stack (`LK-T1`)

Drop Watcher's issue #14 asks for several upgrade toasts on screen at once, stacked, with the stack's size and direction as player settings. Version 4 adds that as an opt-in, and **a descriptor without `stack` (or with `stack = 1`) is the version 3 toast**: one frame, one toast at a time, every member answering what it answered.

- **Descriptor.** `stack` (*value or getter*: how many toasts show at once, floored, anything but a number of at least 1 is 1), `stackGrow` (*value or getter*: `"DOWN"`, the default, or `"UP"`) and `stackGap` (*value or getter*: the space between two toasts, in the toast's own units so it scales with them; anything but a number of at least 0 is `STACK_GAP`).
- **One lib-level member.** `STACK_GAP`, `6`.
- **Three instance members.** `SetStack(n, grow)` changes the stack's size and direction at runtime (a host's settings rows); `Visible()` lists the keys on screen, head first; `FrameFor(key)` answers the frame carrying the toast on screen under `key`. `Stats()` keeps every field it had and adds `visible`, `visibleKeys`, `stack` and `grow`.
- **The stack's shape.** Each toast on screen has its own frame, from a pool the instance builds as it needs them and reuses, with its own countdown, hover pause, close mark and right-click. The first toast on screen, the **head**, sits at the saved point; each toast after it hangs off the one before (below it for `"DOWN"`, above it for `"UP"`), on the saved point's side, so a stack placed at a left or right corner keeps that edge whatever each toast's width. A toast that closes, for any reason, closes the gap: the rest re-flow onto the head, and the next waiting payload comes up at the tail.
- **The members that already existed, in a stack.** `Show` queues as before and shows while the stack has room; `maxQueue` still bounds only what waits, and a `Show` past it still drops the oldest waiting payload. **One queue rule moves, for every host:** a toast sent back from the screen to wait (`Hold()`, a smaller stack, `Preview` on a full stack) goes to the head of the queue and drops nothing, where version 3 trimmed the newest waiting payload to make room for it; the queue may then hold up to the stack's size over `maxQueue` until the next `Show` trims the oldest. A hold never costs a payload. `Dismiss` closes the head. `Remove(key)` closes every toast on screen under `key` and drops every waiting one, counting both. `Hold()` puts every toast on screen back at the head of the queue in its order; `Hold(true)` keeps them up. `Pause` and `Resume` stop and restart every countdown on screen. `Preview` shows its payload at the head, and a full stack sends its tail back to the head of the queue. `Current()` answers the head, so a version 3 caller reads the oldest toast on screen. `Frame()` answers the head's frame (with nothing on screen, the first frame built). `Attach(widget)` called from the builder wires the control to the toast being drawn; called elsewhere, to the toast whose frame is among the control's parents, else the head, else the first frame, which an `Attach` before the first `Show` builds (hidden), so a control wired at any time works as it did at version 3. `Refresh()` re-reads `stack`, `stackGrow` and `stackGap` with the scale and the position, and an earlier `SetStack` lasts only until it, so a host whose `stack` and `stackGrow` are getters calls `SetStack` from its rows and `Refresh` after a profile switch.
- **Drag.** A drag on any toast in the stack moves the head, and the rest follow it, because each is anchored to the one before. The saved point is the head's, as it was the one frame's. While a drag runs it holds every countdown on screen (a hover pauses only the toast under the pointer, and the head it moves may be another), a toast shown mid-drag starts counting when it ends, and a re-flow anchors only the toasts after the head the pointer has. A drag cut short (its toast closes, is removed or held, or a preview takes the head) saves the point it reached, as a drag that ends does.
- **Frames' names.** The first frame takes `d.name`; a pooled frame after it takes the name and its place (`<name>2`, `<name>3`, ...).

**Consumers owe** nothing: a host that does not pass `stack` keeps the version 3 toast. Drop Watcher takes the stack (issue #14) with `stack`, `stackGrow` and `SetStack` behind its settings rows; DpsRace's personal-best toast stays one at a time.

One consumer passes `stack` at this version. It is a layout field (how many of the same alert show at once, and which way they grow), not a flag that changes what a toast does, and every member keeps its version 3 meaning for the head; whether that reading of `library-stack-§7`'s bar 2 holds is the owner's to confirm.

## What changed at version 3: no title band on a toast (`R5-L2`)

One behavior moves, and no member or descriptor field (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, the lead's call 3). A toast has no title bar. After `Core.ApplySkin(f, nil, d.owner)`, an owned toast now asks its owner's skin facade (Core's `__SkinFacade`, read at call time) for `Shell(f, { noTopBar = true })`, so the Skin major's top band, which from SkinPaint minor 18 draws above a backdrop window's fill, never shows on it, in any skin and through every switch. The skin's fill, edge and close mark are unchanged. A toast whose owner is not a registered skin owner, or a Core without `__SkinFacade`, paints exactly as at version 2. The minor moves although v1.85.0 is only a local cut, because minor 2 copies already sit in vendored trees. **Consumers owe** nothing in code: DpsRace's personal-best toast and Drop Watcher's toasts take it with the copy.

## What changed at version 2: `soundFile`

One field is added to the descriptor, and nothing else moves. `d.soundFile` is a value or a getter like `soundKit`. When `sound` answers `true` and `soundFile` answers a non-empty string or a number, the toast plays `PlaySoundFile(it, "Master")` and nothing else: `soundKit` and the defaults are not read, and a client without `PlaySoundFile` is silent rather than playing the default alert in the file's place. Any other answer takes the kit path as before. A host that does not pass it plays what it played at version 1.

## What this major is

**The alert-toast shell.** A small frame near the top of the screen that shows one alert at a time (or, from version 4, a stack of up to `stack` at once),
queues the rest, closes itself after a while, and can be placed by the player in the host's test
mode. The library owns that shell; the host owns what the toast says.

It is promoted from Ka0s Drop Watcher's upgrade toast (its `modules/Toast.lua`) under
[LibKa0s#60](https://github.com/tusharsaxena/LibKa0s/issues/60), approved by the owner on
2026-10-25, with Ka0s DPS Race's new-best toast (DpsRace#5) as the second consumer.
`library-stack-§7`'s three bars, as the issue recorded them:

1. **Two consumers, same semantics.** The queue, the lifetime, the drag, the scale and the sound
   behave the same for both.
2. **No per-consumer escape hatches.** The content builder is the one presentation argument. There
   is no combat flag and no queue-or-replace flag: a host that holds toasts in combat does not call
   `Show` in combat (or calls `Hold` and `Release`), and a host that wants a toast to replace
   another calls `Remove` first.
3. **A stable abstraction.** A queued, timed, dismissable alert frame is a long-lived shape.

Depends on LibStub and `LibKa0s-Core-1.0` (minor 1 or newer), and on no addon framework.

### It runs beside the v1.77.0 payload

Toast reads nothing from Core beyond `ApplySkin(frame, skin)` and `MakeCloseButton(parent, onClick,
addonName)`, both present in v1.77.0 (Core minor 12) and both checked with `type(...) ==
"function"` at call time. It reads no other major. A consumer may therefore vendor `Toast.lua` alone
beside an older whole-folder copy (Ka0s DPS Race does this ahead of its next full re-vendor, loading
the file from its own TOC after `LibKa0s.xml`), and the only difference is the skin owner:

| Core in the client | The toast's skin | The close mark |
|---|---|---|
| minor 13 or newer, `LibKa0s-Skin-1.0` present, `d.owner` a registered skin owner | the owner's skin, repainted with it (`ApplySkin(frame, nil, owner)` hands the frame to the owner's facade) | the owner's close colors |
| minor 13 or newer, any other case | Core's `SKIN` | Core's mark, the `close` icon when `d.owner` is passed and declared |
| minor 12 (v1.77.0) or older | Core's `SKIN` (the extra argument is ignored) | Core's mark, as above |
| no `ApplySkin` / no `MakeCloseButton` | none: an undecorated frame | none; a right-click still closes |

## Members

Read straight off the LibStub table.

| Name | Since | Meaning |
|---|---|---|
| `Toast:New(d)` | 1 | A new toast instance for descriptor `d` (below). Raises when `d` is not a table or `d.build` is not a function. Builds no frame: the frame is made on the first toast shown. |
| `DURATION` | 1 | `8`: the seconds a toast stays when `d.duration` answers nothing usable. |
| `MAX_QUEUE` | 1 | `5`: payloads that may wait when `d.maxQueue` is absent. |
| `WIDTH` · `HEIGHT` | 1 | `320` · `64`: the frame's size until `d.width` / `d.height` or the builder sets one. |
| `POINT` | 1 | `{ "TOP", "TOP", 0, -160 }`: where a toast sits with no saved and no default position, in UIParent's units. |
| `STRATA` | 1 | `"HIGH"`: frame-layering's T5 alert tier. |
| `PREVIEW` | 1 | `"LibKa0s-Toast-preview"`: the key `Preview` queues under, so `Remove(Toast.PREVIEW)` ends a preview. |
| `STACK_GAP` | 4 | `6`: the space between two stacked toasts when `d.stackGap` answers nothing usable, in the toast's own units. |
| `ALPHA_MIN` · `ALPHA_MAX` | 6 | `0.1` · `1`: the range `d.alpha` and `SetAlpha` clamp to. |
| `CHANNELS` | 6 | `{ "Master", "SFX", "Dialog" }`: the sound channels `d.channel` may name, in a settings row's order. Never mutate it. |
| `DEFAULT_CHANNEL` | 6 | `"Master"`: the alert's channel when `d.channel` names none of `CHANNELS`. |
| `MAJOR` · `MINOR` | 1 | `"LibKa0s-Toast-1.0"` and the live minor. |
| `MODULES` | 1 | `{ Toast = <minor> }`. |

## The descriptor

Every field but `build` is optional. A field marked *value or getter* may be a plain value or a
function answering it; a getter is called each time the value is needed (at each show, drag or
`Refresh`), so it reads the host's profile live and a profile switch needs only a `Refresh`.

| Field | Since | Meaning |
|---|---|---|
| `build(frame, payload)` | 1 | **Required, and the one presentation argument.** Draws `payload` on the toast's frame and answers `width, height` (either may be nil to keep the current one), or `false` to skip this payload (the next waiting one is tried). Called each time a payload comes to the screen, so a builder creates its rows once (on its first call, stashed on the frame) and fills them on every call. Runs under `pcall`: a raise is handed to `geterrorhandler()`, costs that payload, and the next one still shows. Anchor rows clear of `frame.close` (top-right, 18 px, 4 px in) when it exists. |
| `owner` | 1 | The host's addon folder name: passed to `ApplySkin` and `MakeCloseButton` (see the table above). |
| `name` | 1 | The frame's global name; nil for an anonymous frame. |
| `width` · `height` | 1 | The frame's size before the builder sets one; `WIDTH` / `HEIGHT` when absent. |
| `duration` | 1 | *Value or getter.* Seconds on screen; anything but a positive number is `DURATION`. |
| `scale` | 1 | *Value or getter.* The frame's own scale; anything but a positive number is `1`. |
| `sound` | 1 | *Value or getter.* `true` plays an alert as each toast shows; anything else is silent. |
| `soundKit` | 1 | *Value or getter.* The `PlaySound` id, played on the `"Master"` channel (from version 6, on `d.channel`'s). Absent: `SOUNDKIT.UI_EPICLOOT_TOAST`, else `SOUNDKIT.RAID_WARNING`. |
| `soundFile` | 2 | *Value or getter.* A non-empty path or a file data id, played with `PlaySoundFile` on the `"Master"` channel (from version 6, on `d.channel`'s) when `sound` answers `true`. It replaces the kit path, `soundKit` included, and a client without `PlaySoundFile` plays nothing. Any other answer leaves the kit path. |
| `channel` | 6 | *Value or getter.* The game sound channel the alert plays on, file and kit path alike, read as each toast shows: one of `CHANNELS`; anything else is `DEFAULT_CHANNEL`, `"Master"`. |
| `alpha` | 6 | *Value or getter.* Every toast's opacity, set as each shows, clamped to `ALPHA_MIN` .. `ALPHA_MAX`; anything that is no plain number is `1`. `SetAlpha` overrides it until the next `Refresh`. |
| `draggable` | 1 | *Value or getter.* The toast moves with the left button only while this is `true` (the host's test mode). |
| `getPosition()` · `setPosition(point)` | 1 | The saved position, in the host's profile. `point` is `{ point, relativePoint, x, y }` in **UIParent's units**; `setPosition(nil)` is `ResetPosition`. A drag hands the new point to `setPosition`; the shell never stores one itself. |
| `defaultPosition` | 1 | A point table used when `getPosition` answers none; `POINT` when absent. |
| `maxQueue` | 1 | Payloads that may wait; `MAX_QUEUE` when absent. A `Show` past it drops the oldest waiting payload. From version 4 a toast sent back from the screen to wait (`Hold`, a smaller stack, a preview's full stack) is never dropped for it, so the queue may run up to the stack's size over until the next `Show`. |
| `stack` | 4 | *Value or getter.* How many toasts show at once, floored; anything but a number of at least 1 is `1`, the version 3 toast. `SetStack` overrides it until the next `Refresh`. |
| `stackGrow` | 4 | *Value or getter.* `"UP"` stacks each toast above the one before; anything else is `"DOWN"`, below it. `SetStack` overrides it until the next `Refresh`. |
| `stackGap` | 4 | *Value or getter.* The space between two stacked toasts, in the toast's own units; anything but a number of at least 0 is `STACK_GAP`. |
| `debug(tag, fmt, ...)` | 1 | A debug sink, called under `pcall` with the tag `"TOAST"`: queued, shown, expired, builder failures. |

## The instance

Colon-called (`toast:Show(...)`). The members are copied onto each instance, so a host's degradation
stub mirrors them by name.

| Member | Since | Meaning |
|---|---|---|
| `Show(payload, opts)` | 1 | Queue `payload`; it shows now when the stack has room (with no `stack`, when nothing is on screen) and the toast is not held. `opts.key` names it for `Remove`; `opts.sticky = true` gives it no countdown. Answers `true`. |
| `Dismiss()` | 1 | Close the toast on screen (in a stack, the head); the next waiting one shows. |
| `Remove(key)` | 1 | Drop every waiting payload queued under `key`, and close every toast on screen that is `key`'s (the rest re-flow and the next one shows). Answers how many went; `0` for a nil key. |
| `Clear()` | 1 | **The stand-down hook.** Every toast on screen goes, nothing waits, the countdown is canceled and a hold is released, with nothing shown. Builds nothing when nothing was built. |
| `Hold(keepShown)` | 1 | Stop showing: every toast on screen goes back to the head of the queue, in its order (each gets its full duration again when it returns), and `Show` only queues until `Release`. With `keepShown` true the toast on screen stays up and runs its course, and only what would show after it waits (a host whose hold is set while a toast is already up, such as Drop Watcher's "show in combat" turned off mid-combat). For a host that holds alerts in combat. |
| `Release()` | 1 | Undo `Hold`: what waits shows, the held toast first. |
| `Preview(payload)` | 1 | Test mode's helper: show `payload` now, sticky, under the key `PREVIEW`, at the head. A toast on screen goes back to the head of the queue (in a stack, the tail's, and only when the stack is full), a previous preview is replaced, and it shows past a `Hold` without releasing it: closing it shows nothing more until `Release`. It closes like any toast, or with `Remove(Toast.PREVIEW)`. |
| `Pause()` · `Resume()` | 1 | Stop every countdown on screen keeping the time left, and resume it with that time (never less than one second). Each frame's `OnEnter` / `OnLeave` pause and resume its own toast; `OnLeave` resumes only when the pointer is not still over the frame, and otherwise checks every 0.2 seconds until it is, so the resume never depends on a child control's own `OnLeave` (a skin repaint may set the close mark's scripts again). No-ops on a sticky toast. |
| `Attach(widget)` | 1 | Wire a control the builder made: hovering it pauses, leaving it resumes, a right-click on it closes its toast (from version 4: the toast being drawn when called from the builder, else the one whose frame is among its parents, else the head, else the first frame, built hidden by an `Attach` before the first `Show`). Uses `HookScript`, so the control's own scripts stay. A non-widget is ignored. |
| `Refresh()` | 1 | Re-read `scale` and the position and re-anchor a built frame (after the host's scale row, or a profile switch). From version 4 it re-reads `stack`, `stackGrow` and `stackGap` too, dropping an earlier `SetStack`, so the descriptor answers again; from version 6 `alpha` too, dropping an earlier `SetAlpha`, onto every toast on screen. |
| `SetStack(n, grow)` | 4 | The stack's size and direction at runtime: `n` replaces `stack` and `grow` replaces `stackGrow` until the next `Refresh` (a nil argument leaves that half as it is). A smaller stack sends its tail back to the head of the queue, in order; a larger one fills from the queue; the stack re-anchors. Answers the size and the direction now in force. |
| `SetAlpha(a)` | 6 | Every toast's opacity at runtime: `a` replaces `d.alpha` until the next `Refresh`, clamped to `ALPHA_MIN` .. `ALPHA_MAX` (no plain number is `1`), on every toast on screen at once and on each toast that shows after; `nil` goes back to `d.alpha`. Answers the opacity now in force. |
| `ResetPosition()` | 1 | `setPosition(nil)`, then re-anchor: the toast goes back to `defaultPosition` or `POINT`. |
| `Current()` | 1 | The payload on screen and its key, or nil. In a stack, the head's. |
| `Visible()` | 4 | A fresh list of the keys on screen, head first, `false` for a toast shown without one. |
| `FrameFor(key)` | 4 | The frame carrying the toast on screen under `key`, or nil (a waiting toast, or a nil key). |
| `Stats()` | 1 | `{ built, shown, waiting, held, paused, sticky, key, keys }`, and from version 4 `visible` (how many are on screen), `visibleKeys` (`Visible()`'s list), `stack` and `grow` (in force), for a host's diagnostics report and suites. `key` is the toast on screen's; `keys` is a fresh list of the waiting payloads' keys, oldest first, `false` for a payload queued without one, so a host names what waits (Drop Watcher's diagnostics list the waiting drops) without keeping a copy of the queue. In a stack `shown`, `paused`, `sticky` and `key` are the head's. |
| `Frame()` | 1 | The frame, or nil before the first toast. In a stack, the head's frame, or the first frame built when nothing is on screen. Its `close` field is the close mark, when there is one. |

## The frame

Made on the first toast shown, once per instance: `CreateFrame("Frame", d.name, UIParent,
"BackdropTemplate")`, hidden until a payload is drawn. A stack builds one more each time it needs a
toast on screen and has no free frame, named `<d.name><place>` from the second, and reuses them.

- **The T5 alert tier** (frame-layering): `HIGH` strata, toplevel, mouse-enabled, clamped to the
  screen. Nothing on it is protected, so it shows and hides in combat.
- **Lifetime.** A toast closes when its countdown ends, on its close mark, or on a right-click
  anywhere on it or on an attached control. A left-click does nothing (the builder's controls keep
  their own clicks, and test mode's drag uses the left button).
- **Placement.** The scale is applied first and the saved point second, divided by the scale; a drag
  stores the frame's point times its scale. In a stack the saved point is the head's, each toast after
  it is anchored to the one before, and a drag on any of them moves the head. So the point is always in UIParent's units, and a scale
  change grows or shrinks the toast about the anchor the player placed without rewriting it (Drop
  Watcher's behavior, kept).

## Adopting it

A host keeps the content, the decision to toast, the settings rows (enable, duration, sound, scale,
the preview) and every string. A sketch, Ka0s DPS Race's shape:

```lua
local _, NS = ...
-- modules/BestToast.lua: the new-best toast on LibKa0s-Toast-1.0 (library-stack-§7).
local Toast = LibStub and LibStub("LibKa0s-Toast-1.0", true)
local function setting(k) return NS.Setting("toast." .. k) end

local function build(frame, best)
    if not frame.line then
        frame.line = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        frame.line:SetPoint("TOPLEFT", 10, -10)
    end
    frame.line:SetText(best.text)
    return math.max(240, frame.line:GetStringWidth() + 40), 40
end

NS.BestToast = Toast and Toast:New({
    owner = "DpsRace", name = "DpsRaceBestToast", build = build,
    duration = function() return setting("duration") end,
    scale = function() return setting("scale") end,
    sound = function() return setting("sound") end,
    draggable = function() return NS.State.testMode == true end,
    getPosition = function() return NS.addon.db.profile.toast.point end,
    setPosition = function(pt) NS.addon.db.profile.toast.point = pt end,
}) or NS.ToastStub   -- the degradation stub below
```

The host's stand-down calls `Clear()`; its profile reload calls `Refresh()`; its test mode calls
`Preview(sample)` on, and `Remove(Toast.PREVIEW)` off. Drop Watcher's combat hold becomes `Hold()` on
`PLAYER_REGEN_DISABLED` and `Release()` on `PLAYER_REGEN_ENABLED`, and its "the drop left the feed"
path becomes `Remove(dropId)`.

### A test toast carries the mode's tag in its own text

*A note added with LibKa0s v1.130.0 (LG-10, G-16 of Ka0sAddonsCommonTasks
`docs/2026-12-09-ADDON_POLISH/`); docs only, the Toast minor does not move.* preview-mode
(WowAddonStandards v2.129.0, *Where the strip sits*, the toast and call-out bullet) rules that a toast
or a toast stack drawn from test or simulated data carries no `TestStrip`: the head's frame changes as
toasts come and go (`Frame()` answers the head, and followers hang off it), so a docked strip ends up
on the wrong toast or over a follower. Each such toast **MUST** show the mode's localized tag (`TEST`,
or `SIM` in a simulation) in its own visible text instead, in every layout it shows in. This major
needs no member for that: the host already draws every toast's text in `build`, so the builder draws
the tag in the toast's title or label line, off a flag the host puts on the payload (the sample it
hands `Preview`, or the payload its simulation shows). A real toast that fires while test mode is on
carries no tag. The stack's drag handle does not replace the tag, because the handle hides while the
toasts still show.

### The degradation stub

A host that degrades without the library (anti-pattern #47) carries a stub of the **instance**,
since that is what it calls. Each member is a no-op answering what an empty toast answers:

```lua
NS.ToastStub = {
    Show = function() return false end, Dismiss = function() end, Remove = function() return 0 end,
    Clear = function() end, Hold = function() end, Release = function() end,
    Preview = function() end, Pause = function() end, Resume = function() end,
    Attach = function() end, Refresh = function() end, ResetPosition = function() end,
    SetStack = function() return 1, "DOWN" end, SetAlpha = function() return 1 end,
    Visible = function() return {} end,
    FrameFor = function() return nil end,
    Current = function() return nil end, Frame = function() return nil end,
    Stats = function() return { built = false, shown = false, waiting = 0, held = false,
        paused = false, sticky = false, keys = {}, visible = 0, visibleKeys = {},
        stack = 1, grow = "DOWN" } end,
}
```

Pin it with a parity case against a live instance (`T.assertSurfaceParity(liveInstance, NS.ToastStub,
"Toast instance")`), the form a Slash or Options instance stub uses; `members-1.json` lists the
lib-level surface, which a host reads through `Toast:New` only. A stub written against version 3
lacks `SetStack`, `Visible` and `FrameFor`, and one written against version 5 lacks `SetAlpha`; its
parity case reddens on the re-vendor until it gains them.

## What is not here

| Not in Toast-1.0 | Stays in | Re-check trigger |
|---|---|---|
| The content (rows, icons, buttons, tooltips) | each host's builder | — (the one presentation argument) |
| When to toast (qualifying, once per item, after combat) | each host | — |
| A combat flag | the host: it does not call `Show` in combat, or calls `Hold` / `Release` | a design review finds a behavior only the library can express; that would be a reason to reject the promotion (LibKa0s#60 bar 2) |
| Queue-or-replace policy | the host: `Remove(key)` before `Show` | the same |
| A close-reason callback (expired, closed, removed) | — | a host needs to tell a player's close from an expiry |
| Settings rows and strings | each host's schema and locale | an `O.ToastGroup` composer once two hosts' rows converge |
| Fade-in or fade-out animation | — | both hosts ask for one |
| A per-toast position (a toast placed apart from the stack) | — | a host asks for one |

## Vendoring

Whole-folder, exactly as every other major in this payload:

```sh
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
diff -r --strip-trailing-cr LibKa0s <Addon>/libs/LibKa0s   # content — MUST be empty
diff -r LibKa0s <Addon>/libs/LibKa0s                       # bytes  — SHOULD be empty
```

`Toast.lua` is an entry in `LibKa0s.xml`, after `Glow.lua`, so the whole-folder copy brings it in
with no load-list change in the host. A host vendoring the file alone ahead of a full re-vendor
(above) lists it in its TOC after `LibKa0s.xml` and records that as a temporary deviation.

**Consumer census, v1.83.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these, and each is kept:

- `lib.DURATION`: no consumer as of v1.83.0, kept because a host passes `duration` as a function of its own setting.
- `lib.HEIGHT`: no consumer as of v1.83.0, kept because it is the default a host overrides with `height`.
- `lib.MAX_QUEUE`: no consumer as of v1.83.0, kept because it is the default behind `maxQueue`.
- `lib.POINT`: no consumer as of v1.83.0, kept because it is the default behind `defaultPosition`.
- `lib.STRATA`: no consumer as of v1.83.0, kept because it is the alert tier the shell draws at.
- `lib.WIDTH`: no consumer as of v1.83.0, kept because it is the default a host overrides with `width`.
- `soundKit`: no consumer as of v1.83.0, kept because it is the numeric alternative to `sound` for a host that plays a sound kit id.
