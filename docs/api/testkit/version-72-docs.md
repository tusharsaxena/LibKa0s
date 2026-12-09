# `testkit` — version 72

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 70](version-70-docs.md) lists, and `flush_notes.lua` (new at 72) |
| Version | **72** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.129.0 |
| Status | Superseded |
| Supersedes | [version 71](version-71-docs.md) — five fake methods naming an unread receiver `_`, an `M.__fire` whose allocation no longer tracks unrelated registrations, two new members, `M.__hooks()` and `M.__fireHooks(filter, ...)`, and `Kit.flushNotes` in a new file |
| Superseded by | [version 73](version-73-docs.md) (v1.130.0) — the secret installers reach the mock env, `Kit.installSecretType`, `Kit.expose` carries the simulator, and the prose gate skips three more frozen stores |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `72` |

Everything revision 71 describes is unchanged here except what follows. One file is added,
`flush_notes.lua`, which `framework.lua` loads beside `glyphs.lua`; none is removed, and no kit suite
is added, removed or renamed. Three public members are added, `M.__hooks()`,
`M.__fireHooks(filter, ...)` and `Kit.flushNotes(container [, allow [, isSpacer]])` (published by
`Kit.expose`), all **Since 72**; none is removed or renamed. `Kit.VERSION` is 72.

## What changed

### Lint only: an unread receiver is named `_`

LibKa0s's `.luacheckrc` dropped its top-level `ignore = { "212/self", "212/event", "432/self" }`,
which the standard's lint section forbids from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks
`docs/2026-12-08-COLLECTION_SWEEP/`). `testkit/` is linted there as source, and five fake methods
declared an implicit `self` they never read: `mock_base.lua`'s frame `GetName` and
`SettingsPanel:Close`, and `mock_paint.lua`'s font string `GetStringWidth`, `GetStringHeight` and
`GetUnboundedStringWidth`. Each now names that receiver `_` (`function f.GetName(_)`), so a suite's
colon call lands exactly as before and answers what it answered. `tests/test_kit_inventory.lua`
pins revision 72.

### `M.__fire` walks the fired event's registrations (`LIB-ORB-3`)

Through revision 71 `M.__fire(event, ...)` looped over `M.__registrations()`, which builds a fresh,
sorted row for every live registration of every event (and, through `mock_events.lua`'s wrap, every
`EventRegistry` callback) on each call. One fired event therefore allocated in proportion to the
whole subscriber count: OutfitterReborn measured about 896 bytes a registration a step, so its
offline perf ceilings (`equipPlan`, `triggerFanout`) tracked how many unrelated frames were
registered rather than what the scenario did (`U-001` of OutfitterReborn's `docs/reviews/2026-12-08/`,
`LIB-ORB-3` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`).

`M.__fire` now reads the live tables directly (the AceBucket handles and each frame's raw and
per-unit registrations) and keeps only the matches, so a fire's allocation is independent of
registrations for other events. The contract is otherwise unchanged:

- the AceEvent targets registered for the event run first, through the CallbackHandler fake;
- every bucket watching the event queues once, and every registered frame with an `OnEvent` runs
  once, a frame registered both raw and per unit included;
- they run ordered by target as the survey orders targets, a bucket ahead of a frame on a shared
  target, the same order on every call;
- a frame's `OnEvent` is read at dispatch, so one an earlier handler in the same fire cleared does
  not run and is not counted;
- the answer is how many handlers ran.

`M.__registrations()` keeps its shape and order for the suites that assert on it.
`tests/test_mock_record.lua` proves the independence: one fire over a build carrying 1600 unrelated
registrations (raw, per-unit, AceEvent and bucket) allocates within 1 KB of the same fire over an
empty build, where revision 71 allocated about 346 KB more.

### One-way registrations are recorded and fireable (`LIB-DW-18`)

slash-commands-§7 step 6 asks a disabled suite to fire the addon's one-way registrations too, the
`hooksecurefunc` and `HookScript` installs no stand-down can remove, and assert zero writes, prints
and shows. Through revision 71 `M.hooksecurefunc` was a no-op that recorded nothing and `HookScript`
chained without a record, so each hook needed a hand-written fire (`DRW-20` and its upstream note
`U-2` of DropWatcher's `docs/audits/2026-12-08/`).

- `M.hooksecurefunc` records both client forms, `hooksecurefunc("Global", fn)` and
  `hooksecurefunc(t, "key", fn)`. It still does **not** call through: the hooked function is left
  untouched, so a suite that relied on the no-op is unaffected.
- A frame's `HookScript(name, fn)` records the install and still chains as before.
- The record keeps nothing alive the client would not: a frame's installs live on the frame, another
  table's in a weak-keyed map, and a collected target's hooks leave the record with it.

| Member | Since | Contract |
|---|---|---|
| `M.__hooks()` | 72 | Every recorded install, as `{ kind, target, name, fn }` in install order. `kind` is `"hooksecurefunc"` or `"HookScript"`; `target` is the hooked table or frame, nil for the global form; `name` the hooked key or script; `fn` the hook. A copy. |
| `M.__fireHooks(filter, ...)` | 72 | Fires the matching hooks alone, never the function or script they were installed on, and answers how many ran. `filter` is nil (every hook), a string (the hooked name), or a table whose given `target` / `name` / `kind` must all match. A `HookScript` hook is called `fn(frame, ...)`; a `hooksecurefunc` hook `fn(...)`, the hooked call's arguments verbatim, so a method hook's receiver is the caller's to pass. In install order, over a snapshot; a raising hook is not caught. |

Step 6's one-way half, for an addon that hooks `NotifyInspect` and a roll popup's `OnShow`:

```lua
assertEqual(m.__fireHooks("NotifyInspect", "party1"), 1, "the inspect hook was reached")
assertEqual(m.__fireHooks({ target = m.GroupLootFrame1, name = "OnShow" }), 1, "and the popup hook")
assertEqual(#m.__svWrites(), 0, "no SavedVariables write")
assertEqual(#m.prints, 0, "no chat output")
assertEqual(#m.__shownFrames(), shownBefore, "no frame shown")
```

Assert the count, as with `M.__fireUnconditional`: a 0 means nothing was hooked under that filter, not
that the addon is quiet. A suite that installs its own `m.hooksecurefunc` replaces the recorder, and
its hooks are then not in `M.__hooks()`.

## Moving to revision 72

Copy the whole folder again. A suite that pins `KIT_VERSION` at 71 re-pins it at 72. A suite whose
offline perf ceiling was measured over `M.__fire` may re-pin it downward after re-measuring; nothing
else moves unless a suite adopts `M.__fireHooks`.

### `Kit.flushNotes`: a note flush on the control below it (`ISS-LK127`, LibKa0s#127)

`flush_notes.lua` (new) adds `Kit.flushNotes(container [, allow [, isSpacer]])`, published by
`Kit.expose` as `T.flushNotes`. It walks `container.children` in order and answers a list of every text
child (AceGUI type `"Label"` or `"InteractiveLabel"`) whose next sibling is not text, not a `"Heading"`
and not a library spacer, each `{ index = i, text = <its text>, next = <the next child's type> }`; an
empty list is a clean page, and a trailing line or an empty container is clean. `allow` is an optional
set of texts a host has ruled may sit flush. `isSpacer` is an optional predicate; by default it is
LibKa0s-Options-1.0's internal `lib.__isSpacer` (OptionsWidgets minor 47), found through the LibStub
`Kit.expose` was handed, which answers true for a widget `O.AddSpacer` made. With no such copy loaded
nothing is a spacer, so every gap reads as missing: the check fails rather than passing silently. Only
the children of `container` are walked; a note in a nested group is checked by passing that group.

```lua
assertEqual(#T.flushNotes(ctx.scroll), 0, "a note sits flush on the control below it")
```

It is what keeps `O.TextRow(ctx, text, { gapBelow = true })` from being forgotten: each adopting addon
writes one such case per settings page it fixes, red before the fix. `tests/test_kit_flush_notes.lua`
(five cases) pins it here.

## Moving to revision 73

Copy the whole folder again. Revision 73 is additive and opt-in: `Kit.installSecretValue(env)` also
installs on the mock table the loader reads, the new `Kit.installSecretType(env)` answers a wrapper's
underlying type inside the env, and `Kit.expose` carries the simulator's six members without
overwriting a runner's own. The prose gate also skips `docs/seed-research/`, `docs/test-sim/` and
`docs/settings-rework/`, so a repository `skipDirs` entry naming one of them is now disclosed as
suppressing nothing and may be deleted. A suite that pins `KIT_VERSION` at 72 re-pins it at 73. See
[version 73](version-73-docs.md).
