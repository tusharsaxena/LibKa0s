# `testkit` — version 75

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 73](version-73-docs.md) lists, and `real_name.lua` (new at 75) |
| Version | **75** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.132.0 |
| Status | Superseded |
| Supersedes | [version 74](version-74-docs.md) — no check could tell a test or sim fixture that drew the player's real character name from one that drew a sample, because the mock's own stand-in name ("Testchar") is one no assertion flags |
| Superseded by | [version 76](version-76-docs.md) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `75` |

Everything revision 74 describes is unchanged here except what follows. One file is added,
`real_name.lua`, and one kit suite of this repo is added, `tests/test_kit_real_name.lua`.
`framework.lua` loads the new file and `Kit.expose` publishes three new members. No existing member
moves. `Kit.VERSION` is 75.

## What changed

### The real-name check (`real_name.lua`, LibKa0s#138)

Test and sim modes exist to stage clean screenshots, and through LibKa0s v1.131.1 they drew the
player's own character under its real name (Drop Watcher's group headers and `[YOU]` rows, Party
Frame Enhanced's solo stand-in, Multi Meters' sim group). `LibKa0s-Sim-1.0` minor 9 gives the
stand-in, `Sim.SampleYou(client)` and `Sim.SampleYouAs(client, classFile, spec)`
([the Sim document](../Sim/version-9.3.13.7-docs.md)); this check is what makes forgetting it red.
The headless mock answers a stand-in name of its own, `"Testchar"`, which nothing would flag, so the
check swaps in a **sentinel** identity and fails when the sentinel reaches anything the fixture
rendered.

Three members on the kit table, each published by `Kit.expose` (`t.REAL_NAME`, `t.guardRealName`,
`t.assertNoRealName`):

| Member | Meaning |
|---|---|
| `Kit.REAL_NAME` | `{ name = "Realnamesentinel", surname = "Realsurnamesentinel", realm = "Realrealmsentinel" }`: the sentinel identity. |
| `Kit.guardRealName(M [, opts]) -> guard` | Installs the sentinel and the recorder on the mock set `M`, below. Raises when `M` is not a table. |
| `Kit.assertNoRealName(M, fn [, opts]) -> guard` | Installs a guard, runs `fn(guard)`, restores (on an error too, which then propagates unchanged), and fails at the caller's line naming every leak and pointing at `SampleYou` / `SampleYouAs`. Raises when `fn` is not a function. |

**The sentinel identity.** While a guard is installed, `UnitName("player")` and
`UnitNameUnmodified("player")` answer the sentinel name, plus the sentinel surname on WoW Forever
(`M.WOW_PROJECT_ID == M.WOW_PROJECT_CAMELOT`, read at call time, so a suite that switches profile
with `MockClient.apply` is followed); `UnitFullName("player")` answers the name and realm;
`GetUnitName("player", ...)` the name; `GetRealmName()` and `GetNormalizedRealmName()` the realm.
Each reader is replaced **only where `M` already has it**, so a missing reader keeps the code path it
had; any unit other than `"player"` goes to the reader it replaced. `M.__context.name` and
`M.__context.realm` take the sentinel too.

**The recorder.** Every frame `M.CreateFrame` and `M.__stubFrame` build while the guard is
installed, `M.GameTooltip`, `M.UIParent`, and any frame handed to `guard:watch(frame)` record each
string told `SetText`, `SetFormattedText` (formatted), `AddLine`, `AddDoubleLine` and `AddMessage`,
then call the frame's own method, whether it is raw or reached through the frame's metatable (a
host mock's tooltip keeps its lines), else answer the frame; `restore()` puts back only the raw
value, so a metatable method is in charge again. The base mock's `CreateFontString` answers the frame itself, so a font string's text is
recorded on its frame; a `mock_paint.lua` region's current text (`__text`) is read when the leaks are
asked for. Every line `M.__printed()` gains while installed is read too, unless `opts.chat == false`.
The record is a history: a string set and then overwritten while installed is still reported.

**The guard.**

| Member | Meaning |
|---|---|
| `guard:leaks() -> list` | Every recorded string carrying a sentinel: `{ where, text, found }`, `where` the frame's recorded name, else its recorded type, `"GameTooltip"`, `"UIParent"`, `"<frame> region"`, `"chat"` or a noted source; `found` the first of `"name"`, `"surname"`, `"realm"` the string carries. An empty list is clean. |
| `guard:note(where, text)` | Records a string from a sink the recorder cannot see: a host's own console, a data row a fixture renders by hand. |
| `guard:watch(frame) -> frame` | Records a frame built before the guard was installed; `restore()` puts its methods back. |
| `guard:restore()` | Puts back every reader, `M.__context`'s two fields, `M.CreateFrame`, `M.__stubFrame` and the methods of the in-place frames. Frames built while installed keep recording, into a guard nobody reads. |

**Install before loading** when the code under test caches `local UnitName = UnitName` or
`local CreateFrame = CreateFrame` at file load, as `mock_paint.lua` documents for the same reason.
Real reads stay real outside test and sim mode, so a host's suite wraps only the span that has test
or sim mode on:

```lua
T.assertNoRealName(M, function()
  NS.SimHost:Start("raid")          -- or the host's test mode, drawn
end)
```

Kit cases: `tests/test_kit_real_name.lua`, twelve cases, each red under revision 74, where no member
of this surface existed: the published surface; the player's readers answer the sentinel, other units
the reader they replaced, and restore puts them back; Forever's surname; a reader the mock lacks is
not added; the sentinel on a frame, a font string, a tooltip and in chat is reported by where and
part; a surname is reported as the surname; a fixture drawing `Sim.SampleYouAs` is clean and one
drawing `UnitName("player")` is red, naming the fix; a frame's own text method still runs and the
in-place frames are put back; a frame built before install is unwatched until `watch()`; a paint
region's text is read and chat can be left out; an error inside the fixture restores before it
propagates; a bad argument raises. `tests/test_kit_inventory.lua` pins revision 75.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision. A suite that pins `KIT_VERSION` at 74
re-pins it at 75. Nothing else is owed at the re-vendor. A host whose test or sim mode would name the
player adopts the check with its `SampleYou` / `SampleYouAs` adoption (the Sim document's *The sample
"you"*): one case per such fixture, wrapped in `T.assertNoRealName`. No `NEEDS_*` floor rises.

## Moving to revision 76

Copy the whole folder again. Revision 76 changes one file, `mock_base.lua`, which sets
`M.LIBKA0S_FADE_MODE = "instant"`: LibKa0s-Widgets-1.0's fader (`WidgetsFade.lua`, v1.134.0) reads
it, so every fade completes inside its show or hide call headless and a suite that asserts a routed
hide's end state holds unchanged. A suite pinning `KIT_VERSION` at 75 re-pins it at 76; nothing else
moves. See [version 76](version-76-docs.md).
