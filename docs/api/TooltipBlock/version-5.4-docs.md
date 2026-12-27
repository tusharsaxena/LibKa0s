# `LibKa0s-TooltipBlock-1.0` — version 5.4

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the TooltipBlock surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-TooltipBlock-1.0` |
| Files and minors | `TooltipBlock.lua` minor **5** · `TooltipBlockRoles.lua` minor **4** (paired on `TooltipBlock.lua`'s minor) |
| Shipped in | v1.147.0 |
| Status | **Current** |
| Supersedes | [version 5.3](./version-5.3-docs.md) (v1.146.0) — no gap under the header, and each block closed with a key hint of its own, spaced its own way |
| Superseded by | — |
| Requires | LibStub only. No `NEEDS_*` floor: `LibKa0s-Core-1.0` (`PixelSize`, else `__PixelSize`) and `LibKa0s-Skin-1.0` (`Color`, `IsOwner`, `OnLooksChanged`) are looked up at call time, each optional. Client globals (`TooltipDataProcessor`, `Enum.TooltipDataType`, `C_Timer`, `CreateFont`, `issecretvalue`, `geterrorhandler`, `debugprofilestop`) are existence-checked at call time |
| Confirm in-game | `LibStub("LibKa0s-TooltipBlock-1.0").MODULES` → `{ TooltipBlock = 5, TooltipBlockRoles = 4 }` |

## What changed at this version: one small gap, and a shared key hint (the owner, 2026-12-27)

`TooltipBlockRoles.lua` moves 3 -> **4**; `TooltipBlock.lua` stays at 5. The owner, on Loot History's and
Search Master's blocks: a small gap under the main header, the same as the one Search Master leaves under
its section headings, a small gap over the key hint, and *"make both of these standards upstream for all
addons that modify the tooltip like this"*.

- **`GAP`** (**Roles 4**): 1, the size in points a gap line is drawn in, about 3 px with the client's own
  line spacing.
- **`block:Gap(tip)`** (**Roles 4**): one gap line, for a host's own places (around a section heading).
- **`block:Header`** (**Roles 4**) writes a gap under its title. `opts.gap = false` leaves it out, for a
  title with nothing under it. Its two answers do not move: the first line it took and the title's line.
- **`block:Hint(tip, text, opts)`** (**Roles 4**): the closing key hint, the gap and then the line in the
  `hint-action` role. See *The gap and the key hint* below.

**What a consumer owes at its re-vendor:** a block that calls `Header` gains one line, so the rows start
two lines after the title (`at + 2`), which `AppendRows` and `AppendRoles` answer as they always did; a
host or a suite that counted from `at` counts one more, and a host with a gap of its own right under the
header drops it. A suite pinning `TooltipBlockRoles` 3 or the `MODULES` table re-pins to 4, and a
TooltipBlock stub answering `Kit.assertSurfaceParity` adds `GAP`.

**To adopt** (Loot History, Search Master and Better Who): close the block with `Hint` in place of a key
line and a blank line of its own.

## What changed at version 5.3: one header for every block (the owner, 2026-12-27)

`TooltipBlockRoles.lua` moves 2 -> **3**; `TooltipBlock.lua` stays at 5. Three addons add a block to the
game's own tooltips, and each opened it its own way: Loot History's in the title color two points up with
a separator over it, Search Master's in a muted gold at a fixed size, Better Who's in the title color at
the body size with a gold line. The owner ruled that all three look like Loot History's Holdings header,
and then: *"Make this a standard or reusable thing in LibKa0s"*.

- **`block:Header(tip, title, right, opts)`** (**Roles 3**): the spacer line with the separator on it,
  the title in its color and size, and an optional right side at the line's own size. See *The header*
  below.
- **`HEADER`** (**Roles 3**): its defaults, `{ token = "gtip.title", step = 2, stepMin = 0, stepMax = 6,
  font = "headerTitle" }`, for a host's settings to read.
- Nothing else moves. It is drawn by `Separator` and `LineFont`, so it is one more way to claim the
  block's one separator, and the clear, the sweep, the repaint, the show reassert and `ReleaseAll` treat
  it as they treat those.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `TooltipBlockRoles` 2 or the
`MODULES` table re-pins to 3; a TooltipBlock stub answering `Kit.assertSurfaceParity` adds `HEADER`.

**To adopt** (Loot History, Search Master and Better Who): call `Header` where the block writes its
spacer and its name, and append the rows after it.

## What changed at version 5.2: a role font survives another addon's show (`FU-LK-TIPFONT`)

`TooltipBlock.lua` moves 4 -> **5** and `TooltipBlockRoles.lua` 1 -> **2** (Ka0sAddonsCommonTasks
`docs/2026-12-22-IR_FOLLOWUPS/FU_ADDENDUM_TIPFONT.md`). In fights, the owner's Item Search creature
tooltip header and its section headings switched between two sizes. EllesmereUI's tooltip skin hooks
`OnShow` and points every line of the tooltip at its own body font object (`SetFontObject`), the
strings a block had just put in its role fonts among them; a data refresh (`TOOLTIP_DATA_UPDATE`,
frequent in combat) refills the tooltip in place with no new show, the block's sizes come back, and
the next show takes them away again. Every TooltipBlock host (Item Search, Trade Craft, Character
Ledger, Drop Watcher, Loot History) met it under any addon that re-fonts tooltips on show.

- **The show reassert** (**5**, **Roles 2**): whenever the block watches a tooltip it also hooks that
  tooltip's `OnShow`, once per tooltip across every block and minor (`lib.__showWatched`, apart from
  the clear's `lib.__watched` so a tooltip an older minor watched takes it too). `LineFont` keeps the
  role object it gave each held string. On a show, every string any block holds on that tooltip since
  its last clear, and that someone else has since pointed at another font object, goes back on its role
  object; if one moved, the tooltip is laid out again once (`pcall(tip.Show)`, under a per-tooltip
  re-entry guard, the way EllesmereUI lays it out). One more check runs on the next frame
  (`C_Timer.After(0)`), for a skin whose hook runs after the library's.
- Nothing happens on a tooltip no block holds a string on, nor when no string moved (no `Show`). A
  string the clear or `RestoreFonts` put back is no longer held, so it is never reasserted. A forbidden
  tooltip is left alone. A show allocates nothing: the per-tooltip state and its next-frame closure are
  made once.
- **The ruling** (the lead's, the owner may overrule): the block's role sizes win, because they are the
  host's own settings; the other skin's face carries through, because a role font copies the face of
  the string's own object, which that skin set.
- Internal only: `lib.__onTipShow` (the hook every watched tooltip's `OnShow` runs, kept across minors),
  `lib.__showTip(tip)` and `lib.__showState`. No public member moves.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `TooltipBlock` 4,
`TooltipBlockRoles` 1 or the `MODULES` table re-pins to 5 and 2. A host suite whose fake tooltip counts
`HookScript` calls sees one more, for `OnShow`, on the first tooltip a block touches.

## What changed at version 4.1: several rules, the role table and the heading band (`IR-LK-142`)

`TooltipBlock.lua` moves 3 -> **4** and the new `TooltipBlockRoles.lua` arrives at **1**, paired on the
shell's minor (`__rolesMinor`, `__rolesShellMinor`), as `CorePixel.lua` is on Core's. LibKa0s#142
(Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the owner's R16): `Separator` draws one
rule per block per tooltip, and Character Ledger's row tooltip (round 8, `R8-CL2`) needed one per
divider and a band behind each heading, which it hung itself through `Hang`; and each tooltip addon kept
its own line tones and sizes. The roles and their steps are Character Ledger's (`modules/RowTooltip.lua`,
`RT.TONES` and `RT.SIZES`). The new surface is a file of its own because `TooltipBlock.lua` stood at 946
lines, under the 1000-line band.

- **`block:Rule`, `block:Band`** (**Roles 1**): as many rules and bands per tooltip as there are lines
  asked for, each kept like the separator (see *Several rules, and the heading band* below).
- **`ROLES`, `SIZES`, `RoleColor`, `RoleText`, `RoleFont`, `AppendRoles`** (**Roles 1**): the line-role
  table and the calls that draw by it (see *The line roles* below).
- **`DropRules`, `DropBands`, `Rules`, `RuleAt`, `Bands`, `BandAt`** (**Roles 1**), and the band's
  defaults `BAND_TOKEN`, `BAND_INSET`, `BAND_PAD`.
- **`block:Color`** (**4**): Ka0s Default's values for the role tokens (`gtip.subtle`, `gtip.footer`,
  `gtip.emphasis`, `sem.info`, `list.header.bg`) join the skin-less fallback.
- **The clear, `Repaint` and `ReleaseAll`** (**4**) reach the new file's rules and bands through
  `lib.__ext`; the shell's private helpers reach the new file as `lib.__parts`. Both internal.

**What a consumer owes at its re-vendor:** nothing in code. A harness that loads library files by name
adds `TooltipBlockRoles.lua` after `TooltipBlock.lua`; a suite pinning `TooltipBlock` 3 or the
`MODULES` table re-pins; a TooltipBlock stub answering `Kit.assertSurfaceParity` adds `ROLES`, `SIZES`,
`BAND_TOKEN`, `BAND_INSET` and `BAND_PAD`.

**To adopt** (the owner's R16: Character Ledger, Item Search, Loot History and Trade Craft): draw the
tooltip's lines by role (`AppendRoles`, or `RoleColor` and `RoleFont` beside a host's own writer); move a
host rule or band pool hung through `Hang` (Character Ledger's `decor.rule`, `decor.band`) onto `Rule` and
`Band`; read `ROLES` and `SIZES` in place of a host table for the roles they share. The Ka0s WoW Addon
Standard gains a SHOULD: a tooltip built on TooltipBlock uses the roles.

## What changed at version 3: `Guard` states where it ran (`PF-LK-02`)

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
`__blocks`, `__watched`, `__blockMeta`, `__parts` and `__ext` (**4**), `__rolesMinor` and `__rolesShellMinor`, and `__PlainFont(fs)` (a string's or object's face, size and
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
| `block:Mark(tip, key) -> boolean` | Marks `tip` with `key` (an item id, a negative currency id) until it hides or clears. The first mark (or any painter) installs the clear hooks on that tooltip: `OnHide`, and `OnTooltipCleared` where `HasScript` says it has one, **once per tooltip across every block and minor**; and (**5**) `OnShow`, once per tooltip, for the show reassert. False for a forbidden tooltip or a nil key. |
| `block:Marked(tip, key) -> boolean` | True while `tip` carries this block's mark `key`. The cheap "already written for this item" test a post call runs before any work. |
| `block:Unmark(tip)` | Drops the mark now; `onClear` is not called. |
| `block:ReleaseAll()` | The stand-down: every separator, rule, band and hung region down now, every font put back, every width reset, every mark dropped (`onClear` not called). |

**The clear.** When a watched tooltip hides or clears, for every block: the mark goes, its line fonts
are put back, its width and line spacing are reset when the block set a width, its separator and
hung regions are marked stale (the next frame's sweep hides what no refill claimed), then the block's
`onClear` runs if it had marked that tooltip. A forbidden tooltip is skipped.

**The show** (**5**, **Roles 2**). When a watched tooltip shows, every string any block holds on it
since its last clear that someone else re-pointed at another font object goes back on the role object
`LineFont` gave it, and the tooltip is laid out again once when one moved (`pcall(tip.Show)`, re-entry
guarded); the same check runs once more on the next frame. See *What changed at version 5.2*.

### Painters

| Method | Does |
|---|---|
| `block:AppendRows(tip, rows, colorOf, n) -> index \| true \| false` | Appends `rows` to a tooltip the block does not own: `rows[i] = { left, right, lt, lr, lg, lb, rt, rr, rg, rb, wrap }`. No `right` is `AddLine(left, r, g, b, wrap)`, else `AddDoubleLine`. A side's color is the meaning color the caller read (`lr/lg/lb`, `rr/rg/rb`), else token `lt` / `rt` (default `gtip.body` / `gtip.value`) through the call's `colorOf`, else the block's `Color`. A row whose `left` is nil is skipped (a spacer switched off). `n`: only the first `n` entries (a reused scratch array). **Never `SetOwner`, never a placement, never `Show`**: inside a post call the client shows the tooltip once every post call has run (showing mid-fill sized it before later post calls added theirs, Item Search R4-DW-06); outside one, the caller shows it. Answers the line index the first row took (`NumLines() + 1` before), `true` when written but `NumLines` was not a plain number (no index is guessed), `false` for a forbidden tooltip or no rows. |
| `block:Separator(tip, n, opts) -> boolean` | Claims the block's separator on `tip` for line `n` (its spacer line): a hairline **one physical pixel** tall (`Core.PixelSize(tip, 1)`, 1 without Core), `opts.inset` (`RULE_INSET`) in from each edge, the texture `opts.texture` (`RULE_TEXTURE`) tinted token `opts.token` (`RULE_TOKEN`), pixel snapped. It hangs from two invisible textures anchored from the tooltip's top corners to the line's left font string, so the client places it in the line's layout pass and nothing is measured. Each part is set again only when it moved: **pass one constant `opts` table**. One separator per block per tooltip. A clear marks it stale; a refill's claim keeps it; the next frame's sweep hides it otherwise. `n` not a positive number drops it now (the host's separator switched off). False for a forbidden, unnamed or textureless tooltip. |
| `block:Repaint()` | Paints every separator of the block, and (**4**) every rule and band, again in its token now. A skin owner's looks change runs it; a host with its own listener (or a `colorOf` palette) can call it. |
| `block:LineFont(tip, fs, role, size) -> boolean` | Draws font string `fs` (a line the block wrote: `LeftLine` / `RightLine`) in the block's font object for `role` (default `"body"`), at `size` points: a number, or `fn(ownSize) -> size` of the size of the object the string came in (a header `s + 2`, a half-line gap `s * 0.5`). The role's object is made once with `CreateFont("LibKa0sTipBlock<name><role>Font")` and takes the string object's face, flags, shadow and justification; it is painted again only when one moved. **Never `SetFont` on the string.** The string's own object is recorded on its first touch since the clear and put back by the clear or `RestoreFonts`; (**5**) the role object it was given is kept beside it, and a show puts the string back on it where another addon re-pointed it. Left alone (false): a string already at the size, one with no plain font (or a secret one), no font object, or a font that is not its object's (someone else's explicit font), and every string on a client without `CreateFont`. One size per role at a time: the role's object is shared by every tooltip. |
| `block:RestoreFonts(tip)` | Points every font string the block drew on `tip` since its last clear back at its own object. The clear does it on its own. |
| `block:Hang(tip, n, region, opts) -> boolean` | Hangs `region` (a texture, font string or frame of the host's own) on line `n`: its `opts.point` (`"LEFT"`) on the line's left font string's `opts.relPoint` (the same point), offset `opts.x`, `opts.y`; `opts.side = "right"` hangs it from the right font string. Re-anchored only when the line, point or offset moved; shown; kept like the separator (a clear unclaims it, a refill's `Hang` claims it again, the sweep hides the unclaimed). |
| `block:MinWidth(tip, width) -> boolean` | `tip:SetMinimumWidth(width)` where the client has it, for hung content wider than the lines; the clear resets it. |
| `block:ResetWidth(tip)` | `SetMinimumWidth(0)` and `SetCustomLineSpacing(0)` on the shared tooltip, each where the client has the method: a value left there makes the next owner's tooltip wide or spaced for no reason it can find. |
| `block:Color(token) -> r, g, b, a` | The block's color: its `colorOf`, else `Skin:Color(owner, token)`, else Ka0s Default's values for `gtip.title`, `gtip.body`, `gtip.value`, `gtip.muted`, `gtip.line`, `divider` and (**4**) the role tokens `gtip.subtle`, `gtip.footer`, `gtip.emphasis`, `sem.info` and `list.header.bg`; nil otherwise. |

### Diagnostics (and the hooks a host's suite reads)

| Method | Answers |
|---|---|
| `block:RuleOf(tip)` | The separator's texture on `tip`, or nil before its first claim (Loot History's `P.RuleOf`, Item Search's `IST.RuleOf`). |
| `block:Held(tip)` | How many of `tip`'s font strings the block holds changed now (both hosts' `Held`). |
| `block:Hung(tip)` | How many regions the block has hung on `tip` since its last clear. |

A host suite that reached internals (`P._RepaintRules`, `P._PlainFont`) reaches `block:Repaint()`
and `lib.__PlainFont` instead.

## The header

The opening of a block in a tooltip of the game's own, the same in every Ka0s addon: a spacer line with
the block's separator across it, then the addon's name for the block in the title color, two points over
the tooltip's own body size. Under it, from Roles 4, the small gap (*The gap and the key hint*, below). The block's rows follow
through `AppendRows` or `AppendRoles`.

| Member | Does |
|---|---|
| `block:Header(tip, title[, right[, opts]]) -> first, at` | Writes a `" "` spacer line and claims the block's `Separator` on it, then writes `title` in `HEADER.token` and draws it in the block's `HEADER.font` role at the line's own size plus the step (`LineFont`, so in the tooltip's own face). `right` (nil: none) goes on the title's right side at the size the line came in. Never `SetOwner`, never a placement, never `Show`. Answers `first`, the first line it took, as `AppendRows` does, and `at`, the title's line, where a host hangs a region of its own. With a line count that is not a plain number it writes the lines, decorates none and answers `true, nil`; `false, nil` for a forbidden tooltip or a nil title. |
| `HEADER` | `token` (`gtip.title`), `step` (2, `SIZES.title`), `stepMin` and `stepMax` (0 and 6: the range a host's slider offers), `font` (`"headerTitle"`, the `LineFont` role). The line's defaults are the separator's own: `RULE_TOKEN`, `RULE_INSET`, `RULE_TEXTURE`. Read only. |

`opts`, one constant table or one the host refills from its settings (a table made per call is garbage
on the hot path):

| Field | Meaning |
|---|---|
| `rule` | A `Separator` opts table (`token`, `inset`, `texture`), for a host with a rule token of its own that follows `divider`; `false` for no line, and then no spacer either (`first` and `at` are the same line, and a separator the block had there comes down at once). Default: the separator's defaults. |
| `step` | The title's points over the line's own size: rounded to whole points and held between `HEADER.stepMin` and `HEADER.stepMax`; `HEADER.step` for anything that is not a number. At 0 the title keeps the line's size. |
| `gap` | `false` for no gap under the title, for a title with nothing under it (**Roles 4**). |
| `rt` | The right side's token, `gtip.value` by default. A right side with colors of its own carries them as escapes. |

- **One per block per tooltip.** It claims the block's one `Separator`, so a host that calls `Header`
  does not call `Separator` on the same tooltip. Dividers further down are `Rule`s.
- **The size is relative** to the font object the line came in, so it follows the client's and another
  skin's tooltip font. The tooltip's first line is the client's larger heading, so a block with no line
  above it draws its title two points over that.
- **A size changed while the tooltip is up.** The title of every tooltip is drawn in one font object per
  block. Draw it again with `block:LineFont(tip, TB.LeftLine(tip, at), TB.HEADER.font, size)`, where
  `size` is a number or `fn(ownSize) -> size`, or let the next fill take the new step.

```lua
local HEADER = { rule = { token = "lh.tipRule" }, step = TB.HEADER.step }   -- refilled from the settings

local first, at = block:Header(tip, L["Loot History: Holdings"], nil, HEADER)
if not first then return false end
local body = block:AppendRows(tip, rows, nil, n)   -- body == at + 2, or true with no plain line count
```

## The gap and the key hint

From Roles 4. A tooltip line has no padding, so a gap is a line of its own, `" "` drawn at `GAP` points
through `LineFont`; the clear puts the line's font back as it does any held string's.

| Member | Does |
|---|---|
| `GAP` | 1, the gap line's size in points. The one gap of a Ka0s block: under its header, around a section heading, over its key hint. A host that sizes its own lines draws its gaps at it. Read only. |
| `block:Gap(tip) -> line \| false` | Writes one gap line. `false`, with nothing written, for a forbidden tooltip and while `NumLines` is not a plain number: a gap that cannot be sized would be a whole blank line. |
| `block:Hint(tip, text[, opts]) -> line \| true \| false` | Closes the block: the gap, then `text` in the `hint-action` role's color and size. The words are the host's, each key wrapped with `RoleText("hint-key", key)`. `opts.base` is the body size the role's step counts from (as `RoleFont`'s), `opts.gap = false` leaves the gap out. `true` when the line was written with no plain line count (no gap, no size); `false` for a forbidden tooltip or no text. A repeat hover allocates nothing. |

- **One gap, never two.** Two gaps in a row read as a blank line. A title with only a hint under it passes
  `Header` `gap = false` and lets `Hint` write the one between them.
- **Last in the block.** A hint closes it; nothing of the block's follows.

```lua
block:Header(tip, L["Loot History: Holdings"], nil, HEADER)
block:AppendRows(tip, rows, nil, n)
if key then block:Hint(tip, hintText) end   -- built when the binding moves, not per hover
```

## Several rules, and the heading band

`TooltipBlockRoles.lua`. A block keeps, per tooltip, a pool of rules and a pool of bands. A rule or a
band belongs to the line it was last hung on: a refill that asks for the same line takes the same
texture back and sets nothing (no point, no height, no color), so a repeat hover allocates nothing. A
line not seen before takes a pooled texture that is down, else a new one. The tooltip's clear unclaims
every one and arms the next frame's sweep, which takes down what no refill claimed again (no one-frame
blink); a skin change repaints them, as it does the separator, for a block whose owner is a skin
owner; `ReleaseAll` takes them all down now. Each hangs from two invisible edges pinned from the
tooltip's top corners to the line's left font string, so it is anchored, never measured. The
separator is apart: a block may claim its one `Separator` and any number of rules on the same tooltip.

| Member | Does |
|---|---|
| `block:Rule(tip, n, opts) -> boolean` | A rule on line `n` (a spacer line the host wrote, `" "`): one physical pixel tall (`Core.PixelSize(tip, 1)`), `opts.inset` (`RULE_INSET`) in from each edge, the texture `opts.texture` (`RULE_TEXTURE`) tinted token `opts.token` (`RULE_TOKEN`), on the ARTWORK layer, pixel snapped. **Pass one constant `opts` table.** False for a forbidden, unnamed or textureless tooltip, a line the tooltip lacks, or `n` not a positive number. |
| `block:Band(tip, n, opts) -> boolean` | A tinted band behind line `n` (a section heading): `opts.inset` (`BAND_INSET`, 4) in from each edge, `opts.height` tall, else the line's font size (read, not measured) plus `BAND_PAD` (2), its middle on the line's middle, on the BORDER layer under the line's text, in token `opts.token` (`BAND_TOKEN`, `list.header.bg`) over `opts.texture` (`RULE_TEXTURE`). Several per tooltip. The same falses as `Rule`. |
| `block:DropRules(tip)` | Every rule on `tip` down now (the separator and the bands stay). |
| `block:DropBands(tip)` | Every band on `tip` down now. |
| `block:Rules(tip) -> number`, `block:Bands(tip) -> number` | How many rules (bands) the block holds on `tip` since its last clear (tests and diagnostics). |
| `block:RuleAt(tip, n)`, `block:BandAt(tip, n)` | The texture claimed on line `n`, or nil (tests and diagnostics). |
| `BAND_TOKEN`, `BAND_INSET`, `BAND_PAD` | The band's defaults: `"list.header.bg"` (Character Ledger's `cl.headerBg` follows it), `4`, `2`. Read only. |

## The line roles

One hierarchy for every Ka0s tooltip, from Character Ledger's row tooltip. A role names a line's left
color (`token`), its right color (`value`) and its size step from the body size (`size`). Read only:
copy a role into a host table to vary it, never write into `ROLES`.

| Role | `token` (left) | `value` (right) | `size` | What it is |
|---|---|---|---|---|
| `heading` | `gtip.title` | `gtip.title` | +1 (`SIZES.heading`) | A section heading; `band = true`, so `AppendRoles` with `opts.band` draws a band behind it |
| `group` | `sem.info` | `sem.info` | 0 | A group's sub-heading inside a section |
| `row` | `gtip.body` | `gtip.value` | 0 | A label and its value (the default role) |
| `subrow` | `gtip.subtle` | `gtip.body` | 0 | An indented row under a group (the host writes the indent) |
| `rate` | `gtip.muted` | `gtip.value` | 0 | A derived figure (per hour, per kill): its label muted, its number in the value color |
| `note` | `gtip.footer` | `gtip.footer` | -1 (`SIZES.small`) | A footnote at the foot |
| `hint-key` | `gtip.emphasis` | `gtip.muted` | -1 | A click hint: the key left, what it does right |
| `hint-action` | `gtip.muted` | `gtip.muted` | -1 | A hint's action alone, or the line a one-line hint is written in |

`SIZES = { title = 2, heading = 1, body = 0, small = -1 }`: the steps in points (a host's item name or
window-title line two up, which no role draws because the client's first line is the item's own; the
block's own title is `Header`'s, two up too).
A meaning color (good, warn, bad) is not a role: the caller reads it and passes it as `lr/lg/lb` or
`rr/rg/rb`, as `AppendRows` takes it.

| Member | Does |
|---|---|
| `block:RoleColor(role[, side]) -> r, g, b, a` | The role's `value` color for side `"right"`, else its `token` color, through `block:Color` (so `colorOf`, then the skin as the block's owner, then Ka0s Default). An unknown role reads `row`. |
| `block:RoleText(role, text[, side]) -> string` | `text` in the role's color escape, `"\|cffRRGGBB<text>\|r"`, each channel rounded; `text` alone when the role has no color. For a line that mixes roles: a one-line hint writes each key through `RoleText("hint-key", key)` inside a `hint-action` line. |
| `block:RoleFont(tip, n, role[, base]) -> boolean` | Both font strings of line `n` at the role's step through `block:LineFont`: `base + step` when `base` is a number (the host's body size; the steady choice), else the string's own size plus the step. A step of 0 with no `base` is left alone (false). The fonts go back on the clear. One size per role and side at a time: each is one font object shared by every tooltip, so pass `base` when lines of one role can come in different own sizes. |
| `block:AppendRoles(tip, lines[, opts[, n]]) -> index \| true \| false` | Writes `lines` and decorates them. `lines[i]` is `{ role, left, right, lt, lr, lg, lb, rt, rr, rg, rb, wrap }`, a line in its role's colors (`lt` / `rt` a token in place of the role's; `lr/lg/lb` / `rr/rg/rb` a meaning color, which wins; no `right` is `AddLine`, else `AddDoubleLine`; a nil `left` is skipped), or `{ rule = true }`, a `" "` spacer line with a `Rule` on it. `opts`: `base` (`RoleFont`'s), `fonts = false` (no role sizes), `band` (`true` or a `Band` opts table: a band behind every role whose `band` is set), `rule` (the `Rule` opts table). `n`: only the first `n` entries. Never `SetOwner`, never a placement, never `Show`. Answers as `AppendRows` does; with a line count that is not a plain number it writes the lines and decorates none. |

## A tooltip drawn by role, end to end

Item Search's creature tooltip, three sections with a rule between each, a heading band on each
section, notes and a click hint at the foot. The rows table is the addon's own, rebuilt only when the
creature changes; the opts tables are constants, so a repeat hover sets nothing and allocates nothing.

```lua
local TB = LibStub("LibKa0s-TooltipBlock-1.0")
local block = TB.NewBlock({ name = "ItemSearch.Creature", owner = addonName })
local RULE = { token = "gtip.line" }
local OPTS = { base = 12, band = true, rule = RULE }

-- rows, built once per creature by the addon's own builder:
-- { role = "heading", left = "Drops" },
-- { role = "row", left = "Linen Cloth", right = "45%" },
-- { role = "row", left = "Worth per kill", right = "12s", rr = 0.1, rg = 1, rb = 0.1 },  -- a meaning color
-- { rule = true },
-- { role = "heading", left = "Quests" },
-- { role = "group", left = "In your log" },
-- { role = "subrow", left = "    The Defias Brotherhood", right = "loot 3/10" },
-- { rule = true },
-- { role = "note", left = "World drops hidden" },
-- { role = "hint-key", left = "Shift-click", right = "pin" },

local function onTooltip(tip, data)
  if not TB.Writable(tip) or TB.IsComparison(tip) then return false end
  local id = creatureOf(data)                     -- the addon's own read
  if not id or block:Marked(tip, id) then return false end
  local rows, n = rowsFor(id)
  block:AppendRoles(tip, rows, OPTS, n)
  block:Mark(tip, id)
  return true
end

TB.HookType("Unit", function(tip, data) block:Guard(onTooltip, tip, data) end)
```

A host with its own writer keeps it and reads the table beside it: the left color from
`block:RoleColor(role)` and the right from `block:RoleColor(role, "right")`, then
`block:RoleFont(tip, n, role, 12)` for the size, `block:Band(tip, n)` behind a heading and
`block:Rule(tip, n, RULE)` on each spacer line, once each per fill. A one-line hint: `tip:AddLine(block:RoleText("hint-key", "Shift-click")
.. " pin", block:RoleColor("hint-action"))`.

## A block, end to end

```lua
local TB = LibStub("LibKa0s-TooltipBlock-1.0")
local block = TB.NewBlock({ name = "LootHistory.Holdings", owner = addonName, perf = NS.Perf })
local RULE = { token = "lh.tipRule" }
local HEADER = {}                                -- one opts table, refilled when a setting moves
local function applySettings()
  HEADER.rule = cfg.separator and RULE or false
  HEADER.step = cfg.headerSize
end

local function onTooltip(tip, data)
  if NS.IsStoodDown() or not TB.Writable(tip) or TB.IsComparison(tip) then return false end
  local id = TB.ItemID(data)
  if not id or block:Marked(tip, id) then return false end
  local rows, n = linesFor(id)                     -- the addon's own builder
  block:Header(tip, L["Loot History: Holdings"], nil, HEADER)
  block:AppendRows(tip, rows, nil, n)
  block:Mark(tip, id)
  return true
end

TB.HookType("Item", function(tip, data) block:Guard(onTooltip, tip, data) end)
```

## Testing a host's block

The library suites model a client tooltip in `tests/fixture_tooltip_block.lua` (named lines whose
font strings are globals, reused across fills; textures with points; `HookScript` / `HasScript` with
`OnHide` and `OnTooltipCleared` fired by `Hide` and `ClearLines`, and `OnShow` fired by a `Show` of a hidden tooltip with every `Show` counted; `CreateFont`,
`TooltipDataProcessor` and `Enum.TooltipDataType` installed in the loader's mock table and restored).
It is a library test fixture, not part of the kit. A host suite fires its own post calls with the
data it wants and asserts through `RuleOf`, `Held`, `Hung` and its fake tooltip's lines.

## Compatibility

Versions 2, 3, 4.1, 5.2 and 5.3 move nothing a host calls: see *Moving to version 2* in [version 1](./version-1-docs.md), *Moving to version 3* in [version 2](./version-2-docs.md), *Moving to version 4.1* in [version 3](./version-3-docs.md), *Moving to version 5.2* in [version 4.1](./version-4.1-docs.md) and *Moving to version 5.3* in [version 5.2](./version-5.2-docs.md).
New at v1.123.0, so there is nothing to move from before that. **No consumer yet**: the candidates
(`CONSUMERS.md`) are Ka0s Item Search and Ka0s Loot History for the whole block, OutfitterReborn for
`HookType`, `Writable` and the mark, and Character Ledger, Multi Meters and Drop Watcher's tip grid for
the font, hang and width helpers. A host feature-detects with
`LibStub("LibKa0s-TooltipBlock-1.0", true)` while an older copy without the major can still win
LibStub.
