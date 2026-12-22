# `LibKa0s-TooltipBlock-1.0` — version 3

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the TooltipBlock surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-TooltipBlock-1.0` |
| Files and minors | `TooltipBlock.lua` minor **3** |
| Shipped in | v1.131.0 |
| Status | Superseded |
| Supersedes | [version 2](./version-2-docs.md) (v1.129.0 to v1.130.1) — the same surface, with `Guard` bracketing into `perf.Note(perfKey, ms)` and no parent, so the tooltip bucket's placement was never observed |
| Superseded by | [version 4.1](./version-4.1-docs.md) (v1.138.0, unreleased) — TooltipBlockRoles.lua: several rules per tooltip (`Rule`), the heading band (`Band`) and the line-role table (`ROLES`, `SIZES`, `RoleColor`, `RoleText`, `RoleFont`, `AppendRoles`) |
| Requires | LibStub only. No `NEEDS_*` floor: `LibKa0s-Core-1.0` (`PixelSize`, else `__PixelSize`) and `LibKa0s-Skin-1.0` (`Color`, `IsOwner`, `OnLooksChanged`) are looked up at call time, each optional. Client globals (`TooltipDataProcessor`, `Enum.TooltipDataType`, `C_Timer`, `CreateFont`, `issecretvalue`, `geterrorhandler`, `debugprofilestop`) are existence-checked at call time |
| Confirm in-game | `LibStub("LibKa0s-TooltipBlock-1.0").MODULES` → `{ TooltipBlock = 3 }` |

## What changed at this version: `Guard` states where it ran (`PF-LK-02`)

`TooltipBlock.lua` moves 2 -> **3** (Ka0sAddonsCommonTasks `docs/2026-12-10-PERF_FINDINGS_REMEDIATION/`,
from Trade Craft's 20261210-122656 capture, finding A3, and Item Search's 20261210-122253). No member
moves; `NewBlock` takes one new optional spec field.

`block:Guard` bracketed its call into `perf.Note(perfKey, ms)` with no third argument. To
LibKa0s-Perf-1.0 a missing parent is *not stated*, so every capture's tooltip bucket was reported as
unobserved, and its placement (inside a host bucket, or at top level) could never be confirmed.

- **`spec.perfParent`** (**3**): the bucket the guarded call runs inside, a string, or `false`.
  Anything else raises at `NewBlock`, naming the field. A second `NewBlock` of the same name takes
  the new value over, as every other spec field is.
- **`block:Guard`** (**3**): brackets into `perf.Note(perfKey, ms, perfParent)`, with `perfParent`
  `false` when the spec named none: Perf's third-argument contract (minor 15 and later), where a key
  is *observed inside it* and `false` is *observed at top level*. A block made by an older minor and
  taken over by this one's methods passes `false` too. A host facade whose `Note` takes two
  arguments ignores the third and records as before.

**What a consumer owes at its re-vendor:** nothing in code. A host whose tooltip block runs inside one
of its own buckets passes `perfParent = "<that bucket>"`; otherwise its next capture reports the
tooltip bucket as observed at top level.

**The `false` default is a claim the library cannot check.** `Guard` cannot see the host's brackets,
so a spec that names no parent states *observed at top level* whether or not that is true. A host
whose `Guard` can be reached from inside one of its own buckets (for example a hidden scan tooltip
filled inside a bag-scan bucket, the usual route on WoW Forever, which lacks `C_TooltipInfo`) **must**
name `perfParent`, or its record reads *declares itself within X but was observed at top level*. Every
host at v1.131.0 (Item Search, Loot History, Trade Craft) fires the block from the client's tooltip
post-calls at top level, so the default is true for each of them; check Loot History's Forever scan
path at its re-vendor. A host suite that captured `Note`'s arguments sees a third.

## What changed at version 2: `LineFont` reads each font once (`LIB-IS-43`)

`TooltipBlock.lua` moves 1 -> **2**. No member, descriptor field or return value changes; the
change is to the cost of one member on the hot path.

Ka0s Item Search's 2026-12-08 review (`F-007`, carried into the library as `LIB-IS-43` of
Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`) placed the warm item tooltip's added
cost in `block:LineFont`, whose minor 1 read the same font several times per call: on a string's
first touch since the clear it read the string's font object twice, the string's font twice and
that object's font three times; on a warm refill it read the object's font twice. Each is a client
call, and a hovered item tooltip rebuilds about five times a second.

- **`block:LineFont`** (**2**): a first touch reads the string's font object once, the string's
  font once and that object's font once, and hands each answer on rather than reading it again; a
  warm refill (a string already held since the clear) reads the held object's font once and the
  string's font object once, and never reads the string's font. What it draws, what it leaves alone
  and what the clear puts back are unchanged.
- The cost is pinned in the green gate, not in a `tests/perf.lua` this repo deliberately does not
  ship (`docs/automated-tests/README.md`, *Why that skip is permanent*): *LineFont reads each font
  once per call, on a first touch and on a warm refill* counts every read on a fake string and its
  object, red under minor 1. The existing *a repeat hover allocates nothing* case still holds.

The time this saves in a host is measured in that host, warm minus fill-only within one run of its
own `tests/perf.lua` (Item Search's `itemSearchTipWarm` against `tooltipFillOnly`), after it
re-vendors this version.

## What this major is

**Content in a tooltip someone else owns.** The client fills an item tooltip, then runs every
registered post call for its data type; a block appends its lines there, claims a separator on its
spacer line, draws a header in a larger font, hangs a badge on a line. The client rebuilds a hovered
tooltip about five times a second (clear, sometimes a hide, refill), so everything a block puts on a
tooltip is **kept**: made once per tooltip, claimed again by each refill, and taken down only by the
next frame's sweep when no refill claimed it. Hiding on every clear blinked for one frame (Item Search
R4-DW-06); measuring from half-finished layouts drew a ghost line. Nothing here owns, places or shows
the tooltip.

What **stays in each addon**: its content builders (rows, section order, caches), its own stand-down
gate inside its hook, the modifier gate, and anything particular to it (Item Search's badge pill and
crafting columns, Loot History's holdings tally and replay memo, OutfitterReborn's line replacement).
The row-tooltip group resolver Drop Watcher and Item Search share stays theirs (`CONSUMERS.md`).

## The rules every member obeys

1. **`AddTooltipPostCall` cannot be removed.** A library upgrade could never replace a callback an
   older copy registered, so `HookType` registers **one trampoline per data type, ever**, kept in
   `lib.__trampolines` across minors, and the trampoline dispatches through `lib.__dispatch` at call
   time to the hook list this minor keeps (`lib.__hooks[typeName]`). A hook is added or removed by
   swapping that list (copy on write); the client is never touched again. Each hook runs under `pcall`,
   its error goes to `geterrorhandler()`, and the next host's hook still runs.
2. **Re-entry is guarded per block.** Pawn's scan tooltip re-enters item post calls (it overflowed the
   C stack inside Item Search, R5-DW-00). `block:Guard` refuses a call that arrives while the same
   block runs; another block is not blocked.
3. **The hot path allocates nothing on a repeat hover.** Records are made on a tooltip's (or font
   string's) first touch and refilled in place; regions are anchored once and set again only when
   their line, point or size moved. The suite pins it: 500 warm hovers of a separator, a line font, a
   hung region, a mark and the guard grow the heap by less than 1 KB.
4. **Secrets.** Only `data.id` and `data.hyperlink` are read from post-call data, never a line's text.
   A value that may be secret (`issecretvalue`, read bare at call time) is never compared,
   concatenated or indexed; a secret read answers nil. Separators are anchored, never measured.
5. **Shared strings.** A line's font strings (`<name>TextLeft<n>`) are the client's, reused by every
   later tooltip. `LineFont` never calls `SetFont` on them (a font set that way beats the string's
   font object for good, so CharacterLedger's raw `SetFont` stuck until reload); it points the string
   at a font object of the block's and puts the string's own object back on the clear. A width or line
   spacing set on the shared tooltip is reset on the clear.
6. **Never a forbidden tooltip.** Every entry that writes asks `Writable` first.
7. **Both clients.** `HookType` answers false without `TooltipDataProcessor`, without
   `Enum.TooltipDataType`, or without the named type on this client (Currency where the enum lacks
   it). Without `C_Timer.After` the sweep runs at once; without `CreateFont` no line font is drawn;
   `SetMinimumWidth`, `SetCustomLineSpacing` and `HasScript` are each checked. Retail and WoW Forever
   run the same code.

## Lib-level surface: the reads

All dot calls, pure apart from `HookType` / `UnhookType`.

| Member | Answers |
|---|---|
| `HookType(typeName, fn) -> boolean` | Calls `fn(tip, data)` for every tooltip of `Enum.TooltipDataType[typeName]` (`"Item"`, `"Currency"`; resolved **by name**). The first hook of a type registers the trampoline; a second hook of the same `fn` keeps one entry. False without `TooltipDataProcessor.AddTooltipPostCall`, without the type, or for an `fn` that is not a function. Gate your own body: the call outlives your stand-down. |
| `UnhookType(typeName, fn) -> boolean` | Removes `fn` from the type's list (true when it was there). The trampoline stays registered with the client and simply no longer calls `fn`. Safe from inside a dispatch: the running dispatch keeps the list it started with. |
| `ItemID(data) -> number\|nil` | `data.id`, else the id in `data.hyperlink` (`item:(%d+)`). nil for a secret, a non-table, or a missing or non-positive id. |
| `CurrencyID(data) -> number\|nil` | `data.id`, else the id in `data.hyperlink` (`currency:(%d+)`), the same guards. |
| `Writable(tip) -> boolean` | A plain table with `AddLine` and `AddDoubleLine` whose `IsForbidden()` is not true. |
| `IsComparison(tip) -> boolean` | The frame name matches `ShoppingTooltip%d$` (ShoppingTooltip1/2, ItemRefShoppingTooltip1/2); false unnamed or secret-named. |
| `ShownItemID([tip]) -> number\|nil` | The item on a shown, readable tooltip: its `GetItem` link, else its own `GetTooltipData()` when that data's type is Item. With no `tip`, the first of `GameTooltip`, `ItemRefTooltip`, `ShoppingTooltip1`, `ShoppingTooltip2` that names one (globals read at call time). |
| `LeftLine(tip, n)`, `RightLine(tip, n)` | The client's `<name>TextLeft<n>` / `<name>TextRight<n>` font string, read at call time; nil for an unnamed, secret-named or forbidden tooltip, a non-positive `n`, or a line the tooltip lacks. |
| `NumLines(tip) -> number\|nil` | `tip:NumLines()` as a plain number; nil when secret, missing, or forbidden. |
| `RULE_TEXTURE`, `RULE_INSET`, `RULE_TOKEN` | The separator's defaults: `"Interface\\Buttons\\WHITE8X8"`, `8` units from each edge, the skin's `divider` (both hosts' own rule tokens follow it). Read only; the painters take `opts` for anything else. |

Internal, not contract: `__dispatch`, `__clearTip`, `__onTipClear`, `__trampolines`, `__hooks`,
`__blocks`, `__watched`, `__blockMeta`, and `__PlainFont(fs)` (a string's or object's face, size and
flags when plain; the suites read it).

## Blocks: `NewBlock(spec) -> block`

One block per `spec.name`: a second `NewBlock` of the same name answers the **same** block with the
spec's other fields taken over, so a reload of the host file or a second minor keeps one set of state.

| Field | Meaning |
|---|---|
| `name` | **Required** string. The block's key and part of its font objects' global names (non-alphanumerics dropped). Name it after the addon (`"LootHistory.Holdings"`); two addons sharing one name share one block. A missing name raises. |
| `owner` | The skin owner the block reads tokens as (`Skin:Color(owner, token)`). An unregistered owner, or none, reads Ka0s Default. When the owner is a registered skin owner, the block's first separator registers one `OnLooksChanged` listener that repaints every separator of the block. |
| `onClear` | `fn(tip)`, called once when a tooltip the block **marked** hides or clears, after the block's own state on it was put back. Under `pcall`. |
| `colorOf` | `fn(token) -> r, g, b, a`: the block's colors in place of the skin's (for a host with its own palette or its own skin facade). |
| `perf`, `perfKey`, `perfParent` | A table with `.on` and `.Note(key, ms, parentKey)` (a host's Perf facade): `Guard` brackets its call into `perf.Note(perfKey, ms, perfParent)` while `perf.on` is true. `perfKey` defaults to `"tooltipBlock"`. `perfParent` (**3**) is the bucket the call runs inside, or `false` (the default): observed at top level, LibKa0s-Perf-1.0's third-argument contract. Any other `perfParent` raises at `NewBlock`. A two-argument facade `Note` ignores it. |

Every block, whatever minor made it, shares one metatable (`lib.__blockMeta`) whose `__index` the
newest minor points at its methods, so an old block takes new methods.

### Lifecycle methods

| Method | Does |
|---|---|
| `block:Guard(fn, ...) -> res \| false` | Runs `fn(...)` unless this block is already running a guarded call; answers `fn`'s first result, or `false` for a call refused as a re-entry. The busy flag is released before an error is raised again (`error(err, 0)`). |
| `block:Mark(tip, key) -> boolean` | Marks `tip` with `key` (an item id, a negative currency id) until it hides or clears. The first mark (or any painter) installs the clear hooks on that tooltip: `OnHide`, and `OnTooltipCleared` where `HasScript` says it has one, **once per tooltip across every block and minor**. False for a forbidden tooltip or a nil key. |
| `block:Marked(tip, key) -> boolean` | True while `tip` carries this block's mark `key`. The cheap "already written for this item" test a post call runs before any work. |
| `block:Unmark(tip)` | Drops the mark now; `onClear` is not called. |
| `block:ReleaseAll()` | The stand-down: every separator and hung region down now, every font put back, every width reset, every mark dropped (`onClear` not called). |

**The clear.** When a watched tooltip hides or clears, for every block: the mark goes, its line fonts
are put back, its width and line spacing are reset when the block set a width, its separator and
hung regions are marked stale (the next frame's sweep hides what no refill claimed), then the block's
`onClear` runs if it had marked that tooltip. A forbidden tooltip is skipped.

### Painters

| Method | Does |
|---|---|
| `block:AppendRows(tip, rows, colorOf, n) -> index \| true \| false` | Appends `rows` to a tooltip the block does not own: `rows[i] = { left, right, lt, lr, lg, lb, rt, rr, rg, rb, wrap }`. No `right` is `AddLine(left, r, g, b, wrap)`, else `AddDoubleLine`. A side's color is the meaning color the caller read (`lr/lg/lb`, `rr/rg/rb`), else token `lt` / `rt` (default `gtip.body` / `gtip.value`) through the call's `colorOf`, else the block's `Color`. A row whose `left` is nil is skipped (a spacer switched off). `n`: only the first `n` entries (a reused scratch array). **Never `SetOwner`, never a placement, never `Show`**: inside a post call the client shows the tooltip once every post call has run (showing mid-fill sized it before later post calls added theirs, Item Search R4-DW-06); outside one, the caller shows it. Answers the line index the first row took (`NumLines() + 1` before), `true` when written but `NumLines` was not a plain number (no index is guessed), `false` for a forbidden tooltip or no rows. |
| `block:Separator(tip, n, opts) -> boolean` | Claims the block's separator on `tip` for line `n` (its spacer line): a hairline **one physical pixel** tall (`Core.PixelSize(tip, 1)`, 1 without Core), `opts.inset` (`RULE_INSET`) in from each edge, the texture `opts.texture` (`RULE_TEXTURE`) tinted token `opts.token` (`RULE_TOKEN`), pixel snapped. It hangs from two invisible textures anchored from the tooltip's top corners to the line's left font string, so the client places it in the line's layout pass and nothing is measured. Each part is set again only when it moved: **pass one constant `opts` table**. One separator per block per tooltip. A clear marks it stale; a refill's claim keeps it; the next frame's sweep hides it otherwise. `n` not a positive number drops it now (the host's separator switched off). False for a forbidden, unnamed or textureless tooltip. |
| `block:Repaint()` | Paints every separator of the block again in its token now. A skin owner's looks change runs it; a host with its own listener (or a `colorOf` palette) can call it. |
| `block:LineFont(tip, fs, role, size) -> boolean` | Draws font string `fs` (a line the block wrote: `LeftLine` / `RightLine`) in the block's font object for `role` (default `"body"`), at `size` points: a number, or `fn(ownSize) -> size` of the size of the object the string came in (a header `s + 2`, a half-line gap `s * 0.5`). The role's object is made once with `CreateFont("LibKa0sTipBlock<name><role>Font")` and takes the string object's face, flags, shadow and justification; it is painted again only when one moved. **Never `SetFont` on the string.** The string's own object is recorded on its first touch since the clear and put back by the clear or `RestoreFonts`. Left alone (false): a string already at the size, one with no plain font (or a secret one), no font object, or a font that is not its object's (someone else's explicit font), and every string on a client without `CreateFont`. One size per role at a time: the role's object is shared by every tooltip. |
| `block:RestoreFonts(tip)` | Points every font string the block drew on `tip` since its last clear back at its own object. The clear does it on its own. |
| `block:Hang(tip, n, region, opts) -> boolean` | Hangs `region` (a texture, font string or frame of the host's own) on line `n`: its `opts.point` (`"LEFT"`) on the line's left font string's `opts.relPoint` (the same point), offset `opts.x`, `opts.y`; `opts.side = "right"` hangs it from the right font string. Re-anchored only when the line, point or offset moved; shown; kept like the separator (a clear unclaims it, a refill's `Hang` claims it again, the sweep hides the unclaimed). |
| `block:MinWidth(tip, width) -> boolean` | `tip:SetMinimumWidth(width)` where the client has it, for hung content wider than the lines; the clear resets it. |
| `block:ResetWidth(tip)` | `SetMinimumWidth(0)` and `SetCustomLineSpacing(0)` on the shared tooltip, each where the client has the method: a value left there makes the next owner's tooltip wide or spaced for no reason it can find. |
| `block:Color(token) -> r, g, b, a` | The block's color: its `colorOf`, else `Skin:Color(owner, token)`, else Ka0s Default's values for `gtip.title`, `gtip.body`, `gtip.value`, `gtip.muted`, `gtip.line` and `divider`; nil otherwise. |

### Diagnostics (and the hooks a host's suite reads)

| Method | Answers |
|---|---|
| `block:RuleOf(tip)` | The separator's texture on `tip`, or nil before its first claim (Loot History's `P.RuleOf`, Item Search's `IST.RuleOf`). |
| `block:Held(tip)` | How many of `tip`'s font strings the block holds changed now (both hosts' `Held`). |
| `block:Hung(tip)` | How many regions the block has hung on `tip` since its last clear. |

A host suite that reached internals (`P._RepaintRules`, `P._PlainFont`) reaches `block:Repaint()`
and `lib.__PlainFont` instead.

## A block, end to end

```lua
local TB = LibStub("LibKa0s-TooltipBlock-1.0")
local block = TB.NewBlock({ name = "LootHistory.Holdings", owner = addonName, perf = NS.Perf })
local RULE = { token = "lh.tipRule" }            -- one constant opts table
local function header(s) return s + cfg.headerSize end

local function onTooltip(tip, data)
  if NS.IsStoodDown() or not TB.Writable(tip) or TB.IsComparison(tip) then return false end
  local id = TB.ItemID(data)
  if not id or block:Marked(tip, id) then return false end
  local rows, n = linesFor(id)                     -- the addon's own builder
  local first = block:AppendRows(tip, rows, nil, n)
  if type(first) == "number" then
    block:Separator(tip, cfg.separator and first or nil, RULE)
    block:LineFont(tip, TB.LeftLine(tip, cfg.separator and first + 1 or first), "header", header)
  end
  block:Mark(tip, id)
  return true
end

TB.HookType("Item", function(tip, data) block:Guard(onTooltip, tip, data) end)
```

## Testing a host's block

The library suites model a client tooltip in `tests/fixture_tooltip_block.lua` (named lines whose
font strings are globals, reused across fills; textures with points; `HookScript` / `HasScript` with
`OnHide` and `OnTooltipCleared` fired by `Hide` and `ClearLines`; `CreateFont`,
`TooltipDataProcessor` and `Enum.TooltipDataType` installed in the loader's mock table and restored).
It is a library test fixture, not part of the kit. A host suite fires its own post calls with the
data it wants and asserts through `RuleOf`, `Held`, `Hung` and its fake tooltip's lines.

## Compatibility

Versions 2 and 3 move nothing a host calls: see *Moving to version 2* in [version 1](./version-1-docs.md) and *Moving to version 3* in [version 2](./version-2-docs.md).
New at v1.123.0, so there is nothing to move from before that. **No consumer yet**: the candidates
(`CONSUMERS.md`) are Ka0s Item Search and Ka0s Loot History for the whole block, OutfitterReborn for
`HookType`, `Writable` and the mark, and Character Ledger, Multi Meters and Drop Watcher's tip grid for
the font, hang and width helpers. A host feature-detects with
`LibStub("LibKa0s-TooltipBlock-1.0", true)` while an older copy without the major can still win
LibStub.

## Moving to version 4.1

**Take it; nothing to change.** `TooltipBlockRoles.lua` 1 adds several rules per tooltip (`Rule`), the
heading band (`Band`) and the line-role table (`ROLES`, `SIZES`, `RoleColor`, `RoleText`, `RoleFont`,
`AppendRoles`); `TooltipBlock.lua` 4 lets the clear, `Repaint` and `ReleaseAll` reach them. A harness
that loads library files by name adds `TooltipBlockRoles.lua` after `TooltipBlock.lua`, and a suite
pinning `TooltipBlock` 3 or the `MODULES` table re-pins. To follow the owner's R16, draw tooltip lines
by role. See [version 4.1](./version-4.1-docs.md).
