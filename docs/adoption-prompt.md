# Adoption prompt — drop this into any Ka0s addon repo

Copy everything below the line into a fresh Claude Code session **in the addon's own repo**. It is
self-contained: it names what to read rather than restating rules that may have moved on.

Adopted: **AbsorbTracker** (consumer #1), **KickCD**, **ConsumableMaster** — all five modules each —
and **BankLedger**, which took Core, DebugLog, Slash and Options and **declines Perf** on structural
grounds (its capture engine never runs in combat and the probe's windows are combat-gated, so every
bucket would read 0.000 by construction; recorded at its `LIBKA0S-17`), and **PanelMaster**, which
took the same four and declines Perf for the same *kind* of reason arrived at independently
(`LIBKA0S-31`) — and **LootHistory**, which also took those four and declines Perf for two
independent reasons of its own (`LIBKA0S-17`) — and **PrettyChat**, which took those four and
declines Perf on the clearest structural grounds in the collection (`LIBKA0S-12`).

Remaining targets: **none.** `WhatGroup` completed on 2026-08-02 — Core, DebugLog, Options and
Slash, **declining Perf** on two independent structural grounds (`LIBKA0S-15`): it has no hot path
at all, and `suspend` would stop a CAPTURE addon capturing, so a measurement window would cost the
user the group notification they joined for. It is also the first adopter to drive a change to a
surface every host already used — see **DebugLog minor 7** below.
`WhoGotLoots` and `BuffTextNotifications` are out of scope until they are on the standard at all.

This roster records the 2026-08 adoption wave and is not kept current. Which host wires which major
today is `docs/releasing.md`'s Consumers table and the census in `docs/api/CONSUMERS.md`, and every
major the library ships is in *Every major, and when to reach for it* below.

Each adopter so far has surfaced a descriptor assumption that only held for the ones before it, which
is the point of the ordering rather than a sign it went badly: KickCD found the color-shape
divergence; ConsumableMaster found the ordered-array enum shape, the `hasAlpha` default, the missing
slider-commit hook, `row.desc` vs `row.tooltip`, and the absence of any caller-driven grid; and
BankLedger found all four of v1.2.0's gaps at once — a console it could not skin, a value type Slash
could not render, a numeric enum that drew as a slider, and a settings canvas half-wired to Blizzard.
Expect the fifth to find something too, and prefer fixing it upstream over working around it in the
setup file — the rule of thumb that has held is that one host's misfit is a setup-file concern and
two is a library gap.

**A caution that comes out of BankLedger specifically.** All four v1.2.0 surfaces were built for one
host, and three of them are still called by that host and nobody else. Inside a frozen `-1.0` major
there is no deprecation available, so an assumption baked in against a single shape can only ever be
worked around. If you are the second host to touch one of the surfaces listed under "Thinly-consumed
surfaces" below, treat a misfit as a library gap on first contact rather than second.

---

## Task: adopt LibKa0s — the five base majors, then what this addon needs from the rest

This addon needs the shared library the Ka0s WoW Addon Standard now points at. Every adoption
starts with five base majors: `LibKa0s-Core-1.0` (secret-safe stringification, the window skin, the prefixed chat printer),
`LibKa0s-DebugLog-1.0` (the on-screen console), `LibKa0s-Slash-1.0` (dispatcher, help, schema CLI),
`LibKa0s-Options-1.0` (settings-canvas shell, widget makers, flow engine, scrollbar patch) and
`LibKa0s-Perf-1.0` (the A/B capture). Plus `testkit/`, a shared headless harness vendored to
`tests/_kit/`. The procedure below walks those five. The library ships more majors than that, each
opt-in and each replacing something an addon would otherwise write itself. Every one, with what it
replaces, is in *Every major, and when to reach for it* near the end of this page: read it before
you plan, so you do not wire a host copy of something the library already owns.

### The one thing that makes this different from the perf work

Perf **added** a capability the addon did not have. A capability you add cannot regress: nothing was
deleted, no existing test could break, and the whole risk lived in code that did not exist yet.

The other four majors are different in kind. **They replace code this addon currently owns and
ships.** Adopting them means deleting real files — a 400-to-500-line `DebugLog.lua`, two-thirds of a
`Slash.lua`, a third to a half of a `Panel.lua` — and rewiring what survives onto a library seam
through an adapter you write. Every one of those deletions is a chance to change rendered output,
lose a behavior nobody wrote a test for, or silently drop a schema row.

That changes the sequencing and it changes what "done" means:

- **Recon is not optional and it is not fast.** You must know, with file:line evidence, what each
  file owns before you delete any of it. See "Before you write anything".
- **Sequence smallest-blast-radius first.** Core, then the module with the cleanest 1:1 mapping, then
  the ones with adapters, then Options, then Perf. Per-addon order is below.
- **A test that passed before and after proves nothing if the code path moved.** The library-vs-host
  question is "does this render the same bytes", not "does this still run".
- **Some divergences fail silently and only in-game.** Color codecs, EditBox-vs-Dropdown dispatch,
  `hasAlpha`, an unknown `row.type` dropping one row from a page, and **the `L` trap below**. Those
  are named per addon below. None of them raises. None of them shows up headless unless you write
  the assertion.

### Read these first, in this order. Do not work from memory or from this prompt's summaries.

1. **The standard** — <https://github.com/tusharsaxena/WowAddonStandards> — fetched with
   `curl -fsSL`, **not** WebFetch (its summarizer mangles verbatim content). The rewritten sections
   you need: `debug-logging`, `options-ui`, `slash-commands`, `testing`, `library-stack`,
   `performance`. Plus the anti-patterns index.
2. **`LibKa0s/docs/api/`** — the API reference, and **the source of truth for every public
   contract**: one document per shipped version of each major, carrying the descriptor table field by
   field, the full instance surface, the row fields, and the prose that goes with them ("What stays
   the host's", "Two divergences absorbed rather than decided", "`reset` takes a path, not a page",
   the `suspend`/`resume` host contract). Start at `docs/api/README.md` and open the document for the
   version this addon actually vendors — the minors in `lib.MODULES`, joined in load order, name the
   file. **This is authoritative over anything below, including `LibKa0s/README.md`**, which is now a
   map rather than a reference. Never invent a descriptor field; if a field you want is not in the
   document for your version, that copy of the library does not have it and that is a finding to
   report.
3. **`LibKa0s/docs/releasing.md`** and **`LibKa0s/docs/record-schema.md`**.
4. **The worked references, in sibling repo `../AbsorbTracker`** — `core/CoreSetup.lua`,
   `core/DebugLogSetup.lua`, `settings/Slash.lua`, `settings/OptionsSetup.lua`,
   `settings/UnitPanel.lua`, `core/PerfSetup.lua`, `settings/About.lua`. Read them as **shapes to
   follow, not text to copy** — every adapter in them is specific to what that addon does, and this
   addon's write seam, schema vocabulary and load order are almost certainly different.

The library repo is a sibling: `../LibKa0s` relative to this addon's repo root.

### The `L` trap — read this before you write a single descriptor

This one has already shipped a broken panel, in the first addon to adopt after AbsorbTracker, and it
is the cheapest mistake in the whole exercise to make.

Every module that takes an `L` override resolves the descriptor's table first and falls through to
its own `STRINGS` only when the override **is not a string**. Your addon's locale table answers
*every* key with a string, because the standard mandates the metatable fallback:

```lua
local L = setmetatable({}, { __index = function(_, k) return k end })   -- locales/enUS.lua
```

So `L = NS.L` in a descriptor means `L["STEP_START"]` returns `"STEP_START"`, the library's own
strings are never reached, and the addon renders **raw keys** in place of English. KickCD shipped a
perf panel reading `Ka0s KickCDPANEL_TITLE_SUFFIX` / `STEP_START` / `STEP_MEASURE_A` exactly this
way. It fails for every key at once and only in game.

- **Translating nothing? Omit `L`.** That is the common case and what AbsorbTracker does everywhere —
  which is precisely why AbsorbTracker never hit this and why copying its shape does not protect you.
- **Translating something?** Pass a **plain** table of only those keys. The values may come from your
  locale table; the table you pass must not be it.
- The README's per-module descriptor tables used to say *"hosts on the Ka0s standard pass their
  `NS.L`"*. That advice was wrong and has been corrected — see **The `L` trap** in
  `LibKa0s/README.md`, and the per-version restatement in each `LibKa0s/docs/api/` document.

#### Pinning it — four things, and three of them were learned the expensive way

**1. One rendered assertion per adopted module.** A rendered label **MUST NOT** match
`^[A-Z][A-Z0-9_]+$`. A resolved string is prose; an unresolved one is the key, and no English label
is SCREAMING_SNAKE_CASE. Assert on the string the library actually rendered, reached through a real
accessor — a case that guards on `if label then` passes vacuously when the accessor does not exist,
which is how the first attempt at this test proved nothing.

**2. Only three of the five majors can express the trap.** `DebugLog`, `Slash` and `Perf` take an
`L`. **Core ships no `STRINGS` and Options reads no descriptor `L`**, so a rendered assertion there
is a case that cannot fail — worse than no case, because it reads as coverage. Write a **tripwire on
the library** for those two instead. The two tripwires are not the same shape, because the two
modules are not in the same position:

- **Core** — assert `lib.STRINGS` is absent *and* that `Core.lua`'s source names neither `STRINGS`
  nor a `d.L` read. Both halves hold today. AbsorbTracker, KickCD, ConsumableMaster and BankLedger
  all carry this one; copy any of them.
- **Options** — `Options.lua` **does** ship a `STRINGS` table, so the `lib.STRINGS`-is-absent half
  does not transfer and asserting it would fail on a module that is behaving correctly. The Options
  tripwire is the source half alone: assert the module reads no descriptor `L`. It passes today and
  goes red the day Options grows one, which is the whole point — the settings panel is where a raw
  SCREAMING_SNAKE key is most visible.

**This tripwire is required, not optional, for every adopted major that cannot express the trap.**
The 2026-08-01 v2 adoption run found this paragraph claiming three consumers carried an Options
substitute when none did; all four carry both tripwires now. Mutation-verify yours rather than
trusting it: add a `d.L` read to a scratch copy of the module and confirm the case goes red. A
tripwire that survives that mutation is not a tripwire.

Where the module *does* render a real library string, a rendered assertion beats a tripwire and
should be written as well as one — AbsorbTracker reads `lib.STRINGS.DEFAULTS_LABEL` back off the
built Defaults button with an explicit non-vacuity coupling, which is stronger than any source check
and is the pattern to follow when a real string exists to assert on.

**3. A source guard must match on what the expression EVALUATES TO, not on one spelling.** Every
adopter also greps its seam files for a descriptor handed the locale table, because a descriptor
field is not observable after `lib:New` returns. The obvious pattern is wrong:

```lua
L = NS.L                     -- the table itself                        OFFENDER
L = NS.L or { ... }          -- NS.L is always truthy, so: the table    OFFENDER
L = NS.L and { ... } or nil  -- evaluates to the plain table            fine
```

An end-of-line-anchored `L = NS.L` misses the `or` spelling completely. It also never looks at the
third line — which is the *legitimate* form KickCD actually ships, one `and`→`or` typo away from
being the live trap. Flag any `L =` whose value starts with the locale table unless the next token
is `and`.

**4. Give the matcher its own case, driving it against all three spellings.** A matcher nothing
tests can be narrowed back to a single anchored form while still reporting green — which is exactly
how it got there. Then **mutation-verify every assertion you wrote**: hand the descriptor your
addon's locale table, run, confirm red *with the message you expect*, and restore from a `cp`
backup — never `git checkout`, your work is uncommitted.

Finally, add the in-game half to `docs/smoke-tests.md`: walk every settings page, the console and
the perf panel, and confirm not one SCREAMING_SNAKE string is on screen. The source guard and the
rendered assertions are both blind to whatever the client actually draws.

### Before you write anything: work out what this addon actually does

Establish, with file:line evidence in your report, before touching a line:

- **What each module would replace, per file, in lines.** Which files delete outright, which shrink
  and to roughly what, and which survive untouched. If a file only half-maps, say which half.
- **The write seam.** How does one setting get written today? Its **arity** is the single most
  common adapter. The library calls `set(path, value)`. If this addon's is
  `Set(path, section, value)`, or dispatches to a per-row `row.set`, you need a closure — and it has
  to resolve the extra argument from the row, at call time.
- **The schema-row vocabulary.** The library's widget makers and parser read a fixed set of row
  fields (`LibKa0s/docs/api/Options/`, "Row fields the flow engine reads", in the document for the
  version this addon vendors). List every field this addon's rows use and
  map each one. Watch for: `tooltip` where the library reads `desc`; a `widget` key held separately
  from `type`; `options` where the library reads `values`; `type = "boolean"` where the library
  dispatches on `"bool"`; dropdown `values` shaped as an ordered array of records where the library
  wants a keyed table. An unmapped field is not an error — it is a row that silently vanishes from a
  page, or a `set` that answers `ERR_TYPE`.
- **The printer seam and every load-time capture of it.** `grep -n "local print" ` and
  `grep -n "\.print\|\.Print"` across the repo. Ace3's `AceConsole-3.0` embeds its `:Print` onto
  whatever table you passed to `NewAddon` — if that is the namespace, it clobbers a same-named
  custom printer. Find where the clobber is handled today and do not break it. Then find every file
  that takes the printer as a **file-scope upvalue**: those pin where a `CoreSetup.lua` may sit in
  the TOC, and if you get it wrong the swap silently no-ops while appearing to work.
- **The sink.** Where does chat output actually go — `DEFAULT_CHAT_FRAME:AddMessage`, or the Lua
  global `print`? Core's default is the former. If this addon uses the latter and the test mock only
  captures the latter, every chat assertion in the suite goes silent without one explicit `sink`.
- **The prefix.** Does the tag carry a trailing space of its own? If so Core needs `sep = ""`. Is
  the prefix defined in a file that loads *after* the seam has to sit? Then pass the **function**
  form of `prefix`, which is re-read on every call.
- **The `reset` verb's current argument.** Path, page, or nothing at all? See "The two
  convergences".
- **The landing page's command-row formatter**, and whether it differs from the chat help
  formatter in the same repo. In most of these addons it does.
- **The test harness delta.** Assertion names, case signature, whether the runner collects-then-runs
  or executes at registration, whether the loader sandbox has a `__newindex`, and every mock member
  the suites drive that `testkit/mock_base.lua` does not provide. `mock_base.lua`'s own header
  states what it deliberately omits — read it.
- **The hot paths, the nesting, the show/act decision, the event surface** — for Perf. A path that
  runs twice a session is not a bucket; it reads `0.000` forever and adds a row that says nothing.
  "This addon has almost no hot path" is a legitimate finding.

### What is already known about this addon

Surveys were run against all seven repos. Use these as a starting point to **verify**, not as facts
to trust — they were read-only recon and every line number below can have moved.

**KickCD** — the riskiest of the seven, and the reason it goes first. Core is *not* a pure refactor
here: three correct `issecretvalue` guards exist (`core/Compat.lua`, `modules/DebugLog.lua`,
`modules/Cooldowns.lua`) but the shared printer at `core/Util.lua` is **unguarded**, two of the
guards emit a bare `"secret"` sentinel where `lib.SECRET` is `"<secret>"`, and the probe mechanism
changes from `issecretvalue` to `pcall(table.concat)` — which diverges in-game for a non-secret,
non-concatable value such as a table. Audit all 22 `NS.Util.print` call sites before flipping, and
publish to the existing `NS.Util.print` key, never `NS.Print`, because AceConsole's embed at
`core/KickCD.lua` runs after any seam file that could sit early enough. Options is the hard one:
1,687 lines across `settings/Panel.lua`, `Panel_Widgets.lua`, `Panel_Render.lua`, of which roughly
450 (`RenderUnitPanel`, `PartitionUnitRows`, `RerenderUnitPanel`, `RestoreUnitLinks`,
`ResetAllPositions`, `ResetIconPosition`, `SetAndRefresh`, `ValidateSchema`, `AnchorValues`,
`BuildMainContent`) have **no library equivalent** and must be re-homed by hand. Three divergences
fail silently and only in-game: colors stored as a positional `{r,g,b,a}` array against the
library's keyed default (every saved color reads white without `colorDecode`/`colorEncode`);
free-text `string` rows selected by the *absence* of `values` rather than by `dialogControl`; and
`hasAlpha` unconditionally true today but row-driven in the library. Plus a `tooltip`→`desc` rename
across ~94 rows, `panelKey`→`pageKey` across six builders, a 3-arg `Helpers.Set(path, section,
value)` write seam, `groupKey` on `row.panel`, and 14 `COMMANDS` handlers taking `(self, rest)` that
must become `(rest)` closures. DebugLog is the cleanest win in the repo — `modules/DebugLog.lua` is
518 lines with byte-identical formatters. `/kcd reset` takes a **page** and `/kcd reset spells`
rebuilds the spell database; converging removes five working commands and orphans that rebuild.

**ConsumableMaster** — riskiest for the harness, by a wide margin. Its suites use a `function(t)`
case signature with an assertion table (`t.eq`, `t.truthy`, `t.falsy`, `t.eqList`, `t.ne`,
`t.contains`, `t.near`) — the kit has none of that shape, and `eqList`/`contains`/`ne` have no kit
equivalent at all across ~73 call sites. `tests/wow_mock.lua` installs stubs directly into `_G`
rather than returning a builder table, so ~70 global assignments invert. And its suites depend on
**secret-value modeling** — `secretMeta`, `issecretvalue`, `M.secret()`,
`M.setCooldownsRestricted()` — which `mock_base.lua` does not provide at all. Treat the harness as a
multi-day rewrite, not a swap, and consider doing the four code modules against the existing harness
first. Elsewhere it is comfortable: the secret guard is already the `table.concat` probe with the
same sentinel, `COMMANDS` is already positional, and the chat help row already matches
`Sl:HelpRows()` including the indent. Watch `KCM.Say(fmt, ...)` — it is variadic-format, so the
alias onto `Print`/`Format` must handle both arms or ~1,000 call sites regress. `/cm reset` is a
confirm-gated global wipe; see the convergences.

**PrettyChat** — riskiest for Core, though not for the reason you would guess. The guard itself is
already the reference implementation, the AceConsole clobber is already reclaimed and cited by
anti-pattern number, and nothing captures the printer at file load. The risk is **placement**:
`settings/Schema.lua` calls `ns.Print` at *file load*, and the seam must also sit after
`core/PrettyChat.lua` (the clobber), which leaves exactly a one-file window. Get it wrong and either
the clobber wins or a load-time call hits a nil printer. Also `Const.PREFIX` already bakes a
trailing space, so Core needs `sep = ""` or every line double-spaces. Slash is the highest-risk
single item in either of its modules: `reset` takes a **page** with prefix matching, the library's
`ParseValue` rejects free-text strings and ~170 rows are free text, and `FormatValue`'s `|`→`||`
doubling has **no descriptor hook** — the realistic scope is adopting the dispatcher, help renderer
and landing-row formatter while keeping `list/get/set/reset` host-owned. Options is shell-only:
~233 of 725 lines delete cleanly, but the per-string editor is a documented 40/60 three-row block
against the library's fixed 50/50 grid, so the widget makers and flow engine go unused. (`RenderGrid`,
added in OptionsWidgets minor 4, is caller-driven and takes a bespoke `make` per cell — worth
re-checking that estimate against it before assuming the makers are unusable here.)

**WhatGroup** — the best Options return in the collection: ~568 of 822 lines of `settings/Panel.lua`
delete against identical layout constants and a byte-identical breadcrumb separator. **Gate it on
one check**: WhatGroup wraps both panel bodies in `C_Timer.After(0, …)` inside OnShow with an
explicit `ADDON_ACTION_FORBIDDEN` taint rationale. Confirm whether `O.RegisterOptionsPage` defers
the first build the same way; if it does not, adoption reintroduces a bug this repo already fixed.
Core is mechanical in-game but test-breaking: `core/WhatGroup.lua` captures `local p = NS.Util.print`
at file load so the seam must land before it, `NS.PREFIX` is defined *after* `core/Util.lua` so the
prefix must be the function form, and the mock has no `DEFAULT_CHAT_FRAME` so an explicit `sink` is
mandatory or ~1,100 lines of print-asserting suites go silent. `/wg reset` takes **no argument** —
it is a confirmed global reset that wipes `db.profile` to drop orphaned keys. `set <bool> toggle`
has no library grammar. Harness-wise it is cheap: assertion names already match the kit exactly.
Its mock, however, models distinct `CreateTexture`/`CreateFontString` objects, real `SetPoint`
overloads, recording `hooksecurefunc` and numeric `GetLeft/Right/Top/Bottom` — all of which
`mock_base.lua` either omits or deliberately declines. Keep the host mock as an extender.

**PanelMaster** — the harness is essentially the kit's ancestor; `Kit.expose(_G.PM_TEST)` is a
drop-in and suites need zero edits. Two mechanical blockers dominate Slash: `NS.COMMANDS` is
**keyed** (`{name=, desc=, fn=}`) and the library reads positional triples, so 18 entries plus
`OnSlash`, `PrintHelp`, the landing page and `tests/test_slash.lua` all move together; and schema
rows say `type = "boolean"` where the library dispatches on `"bool"`, which silently drops the row
from the page and `ERR_TYPE`s every `set`. Reset semantics are **already converged** — `/pm reset
<path>` and `/pm resetall` match — but preserve the "your panels are untouched" resetall wording via
the descriptor's `L`. Options is coupled: `settings/PanelEditor.lua` (814 lines) draws into
`settings/Panel.lua`'s scroll through a `P.__ui` export table, three of whose keys
(`trackDropdown`, `forgetDropdowns`, `makePairButton`) plus `safeRun` and `LSM_WIDGET` have no
library equivalent. The open-dropdown registry is PanelMaster's own invention, is tested, and stays.
Two DebugLog survivors need a new home: `NS.DebugBuild` (deferred-argument sink, no library
equivalent) and `D:Diagnose()`. Note the AceConsole reclaim already exists and is load-bearing;
five files capture `local print = NS.Print` at load.

**LootHistory** — BankLedger's architectural twin, and **BankLedger is the worked half**. This is the
most valuable thing that adoption produced for the next one: nearly every judgment below has already
been made once, in a repo you can read, against a codebase shaped like this one. Read
`../BankLedger/core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `settings/Slash.lua`,
`settings/OptionsSetup.lua` and `settings/Panel.lua` before deciding anything here, and read its
GitHub issues for the declines — the closed `state:will-not-do` ones carrying `LIBKA0S-01` through
`LIBKA0S-25` are the record of which misfits went upstream and which stayed local. A decline made
in an owner-directed run with a declines register (step 12) is a row in that register instead, so
read the run registers that name the host as well.

DebugLog is the standout: `modules/DebugLog.lua` (357 / 359 lines) deletes outright, both formatters
are byte-identical to the library's, and the frame globals the descriptor generates from `name` match
today's hardcoded names exactly. **The window chrome no longer forces a decline.** DebugLog minor 4
added `applySkin` and `makeCloseButton`, both defaulting to what minor 3 did, precisely so these two
addons could keep their flat 1px `WHITE8X8` double border with its synthesized inner border and gold
title tint and their 24×24 class-colored close button while still adopting the module. BankLedger
passed both, and so did LootHistory — but **both have since dropped `makeCloseButton`**, which today
has no consumer at all; see "Thinly-consumed surfaces". Take the printer and
`SafeToString` from Core; the guard half is a semantic no-op in both. The Core ordering trap is
sharp: five files per repo capture `local print = NS.Print` at load, and the AceConsole reclaim reads
`NS.Util.print`, so a seam that publishes only `NS.Print` is silently undone by that reclaim and the
whole change appears to work while doing nothing. Slash: `NS.COMMANDS` is keyed and must go
positional (15 / 13 entries, plus five test files iterating `cmd.name`/`cmd.desc`), rows say
`"boolean"`, and roughly a dozen exact-string assertions break on hex case and wording alone — and
where a value type the library cannot render is the blocker, Slash minor 5's `format` hook is the
supported answer rather than a host-side workaround.

Options carries the same schema-vocabulary mismatch. Of the two shapes this prompt used to say had no
maker, **one is now the library's**: a `type="number"` row carrying a `values` list renders as a
dropdown as of OptionsWidgets minor 5, so BankLedger's numeric dropdowns are no longer host-drawn and
LootHistory's should not be either. The `type="table", widget="MultiCheck"` inverted set picker is
still host-drawn and is a genuine gap. LootHistory remains the worse of the two for Options because
it has **no `tests/test_panel.lua`**, so a panel regression is invisible to the green gate — write
that file before you start Options, not after.

It is also the clearest remaining case for the landing-page convergence — BankLedger took it at
`BankLedger@cde66ffe:settings/Panel.lua:356` and recorded the cost at `LIBKA0S-11`, so the answer to "what does this look
like afterwards" is a screenshot away rather than a judgment call. See below.

### Suggested module order

**Core first, always.** DebugLog, Slash, Options and Perf all carry `local NEEDS_CORE = 1` and
`return` **before** `LibStub:NewLibrary` when Core is absent or too old — the major is simply never
registered. Nothing else works until Core does.

After that, order by blast radius and by what this addon actually has:

| Addon | Order | Why |
|---|---|---|
| KickCD | Core → DebugLog → Slash → Options → Perf | Core alone and first, then re-run `/kcd debug spells`, `/kcd debug interrupt` and `/kcd list` in combat before proceeding. DebugLog is the clean −450. Options last of the four; do not start it until the kit's fireable AceGUI mock is in place, because the current suite cannot drive a single widget. |
| ~~ConsumableMaster~~ | **done** — Core → DebugLog → Slash → Options → Perf | Adopted in full. Ran Slash *before* Options in the end, and the planned reason for the reverse (re-anchoring `/cm reset`'s confirm popup) never materialized — the popup is registered at file scope and reached through the global `StaticPopup_Show`, so the dispatcher swap never touched it. The schema-CLI half waited on the enum and color fixes rather than on the panel. Convergence #1 **is** taken: `/cm reset <path>` delegates to `Sl:CliReset` and a new `/cm resetall` inherits the confirm popup and the global wipe, matching AbsorbTracker and KickCD. It landed after the initial adoption rather than with it, which is why an earlier reading of this addon looked like a decline. Convergence #2 **is** taken too, as of the 2026-08-01 v2 report — but it was recorded as *not applicable* first, and how that happened is the useful part: the About panel reaches its command rows through `KCM.SlashCommands.GetCommandSummary()`, so a grep of `settings/` for `COMMANDS` returned nothing and the page looked absent. It was there the whole time, drawing its own format string while the chat half already went through `lib.FormatRow`. Now converged behind a `GetLandingRows()` delegating to `Sl:LandingRows()`, recorded at `LIBKA0S-13` with the spacing change in its CHANGELOG. Follow the render path, not the name. |
| ~~PrettyChat~~ | **done** — kit → Core → DebugLog → Options → Slash; **Perf declined** | Adopted in that order, and **taking the kit first was again what made the rest possible** — its LibStub is the only one with a real `NewLibrary`, so every seam written before it would have measured its own stub. Two leads in the entry above were wrong and one was stale. The Core "one-file window" is **not** one file: nothing in the repo takes the printer as a load-time upvalue (`grep -n "local print"` finds nothing) and the only load-time `NS.Print` call is guarded, so the window runs from `core/PrettyChat.lua` all the way to `settings/Schema.lua`. The `ParseValue`-rejects-free-text lead is **stale** — minor 5's `parseString` returns the value when the row declares no `values`; what it *actually* cannot do is hold a **space**, which is a different and unfixed gap (see releasing.md). And `FormatValue`'s `\|` doubling **does** have a descriptor hook now: minor 5's `format`, used here for the first time on a row type the library can already render. So Slash was adopted far deeper than "dispatcher, help renderer and landing rows" — `CliGet`/`CliSet`/`CliReset`/`CliList` all went too, with `list` keeping only its two reserved sub-keywords and its category filter and DELEGATING its no-argument form. Options was **not** shell-only either: the General page is drawn entirely through `RenderRows` + the `pairWith` seam + `InlineButtonPair`, and the category pages take `RenderField` for their Enable row; only the documented 40/60 per-string block stays host-drawn, re-checked against `RenderGrid` first. Both convergences taken. `core/DebugLog.lua` −424, `settings/Panel.lua` 725 → 423, host source 2813 → 2571; 220 → 255 cases. |
| ~~WhatGroup~~ | **done** — kit → Core → DebugLog → Options → Slash; **Perf declined** | Adopted in that order, and taking the kit first was again what made the rest possible. The `settings/Panel.lua` estimate held: 822 → 251. **The deferred-OnShow gate resolved the other way**: `SetRenderer` calls the renderer AND `EnsureDefaultsButton` synchronously inside its own `OnShow`, so adoption as-is would have dropped a taint fix this repo had shipped and four cases had pinned. Host-shaped, so it became an adapter — both members wrapped **on the instance**, because the library resolves them from `O` at call time, which is PanelMaster's finding again in a second place. Every other lead in this row was right except the ordering rationale for Slash: the reset story did need a decision, and the decision was the worked one (`resetall` inherits the popup). **Three findings.** (1) A real library defect: `D.Debug` pre-stringified its varargs and then formatted, so a secret reaching a `%d` slot RAISED inside the gated sink — the one place debug-logging-§4 exists to keep safe. Not adapter-able (the sink is bound bare, a MUST), so it went upstream as **DebugLog minor 7**; all eight consumers re-vendored, every suite unchanged. (2) `Helpers.RestoreDefaults` collides by NAME with the library's per-page reset while meaning the global one. Copying the host's members onto the instance only where the instance was nil silently handed four callers the library's row-by-row form; the host's now overrides, deliberately. (3) `lib.ParseValue` is lib-level, so a parse error answers with `lib.STRINGS.<KEY>` literally and the descriptor's `L` never reaches it — worked around in the `parse` adapter, recorded as a gap. `core/DebugLog.lua` −405, `core/WhatGroup.lua` −304, host source 2673 → 1858; 361 → 415 cases. |
| ~~PanelMaster~~ | **done** — kit → Core → DebugLog → Slash → Options; **Perf declined** | Adopted in that order, and the ordering advice held: the `COMMANDS` flip and the `"boolean"`→`"bool"` rename really were prerequisites for the widget makers. Two leads in the entry above were **wrong**, both in the same direction — the harness. `Kit.expose(_G.PM_TEST)` *is* a drop-in for the framework and the loader (assertion names and case signature already match exactly, and `Loader.tocFiles` deleted the runner's second copy of the load order), but `mock_base.lua` is **not**: it aliases `CreateTexture`/`CreateFontString` onto the frame itself, starts frames hidden, and models AceDB, UIParent and `UnitClass` differently. `tests/wow_mock.lua` became an **extender** over it — ten documented overrides — which is the shape to expect, not a swap. Taking the kit **first**, before any module, is what made the rest possible: `mock_base` is the only source of a `LibStub` with a real `NewLibrary`, without which every seam silently takes its degraded path while the suite stays green. The `P.__ui` coupling was a non-event: `settings/PanelEditor.lua` binds those ten members *lazily* inside its own rebuild, so it pins no TOC order and needed **zero** edits — six of the ten just became the library's. The one genuine friction is the open-dropdown registry: the library's makers know nothing about it, and the answer is to wrap `RenderField` **and** `EnsureScroll` **on the instance** (`RenderRows` resolves both from the instance table at call time, so a host-side helper beside them is bypassed by every page the flow engine draws — a test caught exactly that). Perf declined on structural grounds: every event it registers is `PLAYER_LOGIN`/`PLAYER_ENTERING_WORLD`/`PLAYER_REGEN_ENABLED`, none of which fires *during* combat, and every repaint needs the options panel open, which options-ui-§2 refuses. 564 → 605 cases; `modules/DebugLog.lua` −429, `settings/Panel.lua` 691 → 492. |
| ~~BankLedger~~ | **done** — Core (printer only) → DebugLog → Slash → Options | Adopted in that order, DebugLog immediately after Core: highest value, lowest risk, and it validated the seam. **Perf is declined**, not pending — the capture engine never runs in combat and the probe's windows are combat-gated, so every bucket would read 0.000 by construction (`LIBKA0S-17`). The adoption drove all four of v1.2.0's library changes. |
| ~~LootHistory~~ | **done** — Core → DebugLog → Slash → Options; **Perf declined** | Adopted in that order. `modules/DebugLog.lua` deleted outright; 19 recorded decisions at `LIBKA0S-01` … `-19`; 532 cases green. It is the **second host on three provisional surfaces**, which is what this run was worth: DebugLog minor 4's `applySkin`/`makeCloseButton` (`LIBKA0S-05` — and it later DROPPED both, at `-18`/`-19`, once Core minor 3 made the Ka0s edge the library's), and Slash minor 5's `format` hook (`LIBKA0S-08`), taken for the same set-valued row shape BankLedger drove it for. Three surfaces were declined with reasons rather than worked around: Core's `SKIN` against `modules/Browser.lua`'s own skin (`-02`, later superseded), and two `settings/Panel.lua` builders the flow engine cannot express (`-14`, `-15`). Perf declined twice over (`-17`): **there is no hot path** — eleven events, no `OnUpdate`, no ticker, no repaint loop, and a whole-repo sweep finds three one-shot `C_Timer.After` calls — **and `suspend` would destroy user data**, since making a loot COLLECTOR inert across a combat-gated window means the loot in that window is never recorded. That second reason is the more valuable one: it is the first case in the collection where the suspend contract itself, not the absence of a hot path, is the blocker. **A correction to an earlier reading of this row:** it was recorded here as having no provenance line at all, and that was wrong. `README.md` carries one under **Bundled libraries** — phrased mid-sentence (*"it bundles [LibKa0s](…) v1.4.0 (MIT)"*) rather than as the standalone `Bundles [LibKa0s] vX.Y.Z (MIT).` sentence `docs/releasing.md` templates, which is why a grep anchored to a capital `Bundles` returned nothing. "Which LibKa0s does it ship?" was answerable the whole time. The lesson is the grep, not the addon: the vendor gate now ships with `[Bb]undles`, because a pattern that silently matches nothing is a gate that passes by not looking. |

Perf is last everywhere. Nothing it adds can regress, so it is the safest to defer and the easiest
to land once the other four are green.

### Then do the work

1. **Vendor the library.** Copy the **whole** `../LibKa0s/LibKa0s/` folder into `libs/LibKa0s/`
   (`cp -r ../LibKa0s/LibKa0s/. libs/LibKa0s/`) — never a file at a time: four of the five majors
   sit on `LibKa0s-Core-1.0` and refuse to register against an older minor than they name, and
   `Options` and `Perf` are each split across multiple files with paired attach guards. Copy from
   the library repo's own ship folder — **never** from a sibling addon's `libs/`, which may have
   drifted. Do not edit anything under `libs/`: a library problem is a finding to report, not an
   edit to make here.
2. **Vendor the test kit** the same way: `cp -r ../LibKa0s/testkit/. tests/_kit/`. Confirm the
   packaging metadata already excludes `tests/` before assuming it does.
3. **TOC.** Add `libs\LibKa0s\LibKa0s.xml` to the `# Libraries` block **after** LibStub and after
   Ace3 (and, from v1.138.0, only for an addon that declares `LibKa0s forever: yes.` because it reads
   ForeverDB or Recipes, `libs\LibKa0s\LibKa0sForever.xml` on the line directly after it). Then place each setup file against the load-order facts you established, not against
   AbsorbTracker's positions. The constraints that actually bind: the Core seam must sit after the
   file defining the prefix (or use the function form), after the AceConsole embed if the printer is
   published on the addon table, and before every file taking the printer as a load-time upvalue;
   the Options seam must sit before any file taking the helpers table as a load-time upvalue; and
   moving the console out of `modules/` can invert a dependency where it currently borrows a skin or
   close button from another module. Add `<Addon>PerfDB` to `## SavedVariables:` as a second global
   when you get to Perf.
4. **Write the seam files.** One per module, shaped like AbsorbTracker's but adapted:
   `core/CoreSetup.lua`, `core/DebugLogSetup.lua`, `settings/Slash.lua` (or fold into the existing
   one), `settings/OptionsSetup.lua`, `core/PerfSetup.lua`. Each must **degrade, not error**, when
   its major is absent — build a stub carrying every member the addon actually calls, then grep the
   repo for that namespace key and make the stub answer all of it.

   **The wording of that degradation is standardized. Follow it; do not invent a sixth phrasing.**
   One shared cause clause, defined in `core/CoreSetup.lua` because that is the first of the seams
   the TOC loads, set *outside* the `if not lib` branch because the later seams read it on both
   paths:

   ```lua
   NS.LIBKA0S_MISSING = "The LibKa0s library is missing from this installation of <Addon Name> " ..
       "(expected in libs/LibKa0s)"
   ```

   Every seam then appends its own consequence and its own terminal punctuation —
   `NS.LIBKA0S_MISSING .. ", so the debug console window is unavailable."`,
   `", so the settings panel is unavailable."`, `", so performance measurement is unavailable."` —
   and the Core fallback printer announces once, on the first line the addon prints, with
   `NS.LIBKA0S_MISSING .. "; running on reduced built-in fallbacks."`. A degraded install therefore
   says the same thing about **why** at every site and a different thing about **what** at each one.

   This is AbsorbTracker's PLAN-04 pattern (six sites), which ConsumableMaster follows (five) and
   KickCD has converged onto. It is the standard because the alternative is a user with a broken
   install seeing a different sentence depending on which of these addons they happen to have open,
   which is exactly what a shared clause exists to prevent. Copy the constant and the append shape;
   the only thing that varies is the addon's own name and the `so <what> is unavailable` tail.
5. **Keep the host's existing keys alive.** Every one of these addons has dozens to a thousand call
   sites reading a printer, a `Debug` function or a helpers table by name. Republish through those
   names — `NS.Debug = D.Debug` (it is a plain bindable function, no `self`), a shim table
   re-exporting the helper names the page builders already use — rather than renaming call sites.
   The migration is large enough without touching every consumer.
6. **Delete what the library now owns**, file by file, and only after the seam is green. Report the
   line delta per file.
7. **`.luacheckrc`.** New globals and `debugprofilestop` for Perf, each with a comment.
8. **Tests.** Failing first, then the module, then the consumer. For each module: descriptor
   well-formed; the seam degrading correctly with the library **absent** (exercised by loading the
   addon without it, not by hand-stubbing); and — the part that matters here — an assertion on
   **rendered output** wherever a formatter changed hands, comparing bytes, not "did it run". For
   Options specifically, drive the schema→widget→write path through the kit's fireable AceGUI mock;
   in several of these addons that path has never been tested at all.
9. **Docs.** Update `docs/ARCHITECTURE.md`, the file index / module map, and `docs/testing.md`.
   Regenerate `docs/test-cases.md` and move the README `[tests]` badge **count** in the same change
   — the count only, never the version. The badge and the inventory drift the moment they are not
   moved together, and every one of these repos has a rule saying so that has been broken at least
   once.

   Three specific things the last audit found missing in docs that were otherwise current:
   - **The vendor gate, written down where a maintainer will look.** `docs/testing.md` documents the
     green gates, and none of them can see a stale vendored library — the library's suite passes
     against the library, and the addon's passes against a stale copy that still works. Put the four
     diffs from **The gate** below into `docs/testing.md`, with what each answer means.
   - **The shared cause clause, in the module map and ARCHITECTURE.** `core/CoreSetup.lua` publishing
     `NS.LIBKA0S_MISSING` is a cross-file contract four other seams depend on, not an implementation
     detail of one file.
   - **`docs/smoke-tests.md`**, in that file's existing format — see step 10.
10. **Smoke tests for what no headless suite can reach.** At minimum: the degraded install (rename
    `libs/LibKa0s` aside, `/reload`, confirm zero Lua errors, a **complete** `list` output, the
    notice said exactly **once**, and the cause clause matching the other adopters word for word);
    the `L` trap (walk every page, the console and the perf panel, confirm no SCREAMING_SNAKE on
    screen); any convergence whose destructive path carries a confirmation, on **both** entry points;
    and a parity check for any layout that changed hands, framed as "nothing moved" — anything that
    looks different is the finding. Rename the folder back before you finish.
11. **Provenance.** `LICENSE` ships inside the payload as of v1.1.1, so a whole-folder copy carries
    it — do not hand-copy it into `libs/`, which would make the vendored folder differ from the ship
    folder and break the gate for real. Add one line to the addon's root `CLAUDE.md` naming what it bundles (not
    `README.md`: the gate and `tools/prune-icons.lua` read `CLAUDE.md` only):

    ```
    Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.8.0 (MIT).
    ```

    The version there is **whatever is being released**, not a literal to copy — read it out of
    `../LibKa0s/CHANGELOG.md`'s top block and confirm `git -C ../LibKa0s tag` actually carries that
    ref, because a provenance line naming an untagged release answers with a string nobody can check
    out. Without the line at all there is no way to answer "which LibKa0s does this addon ship?"
    short of grepping minors out of vendored source — which is the question a re-vendor sweep needs
    answered fastest.
    Directly under that line, declare the icons the addon ships — `LibKa0s icons: none.`, the
    `lib.ICONS` names it draws (`LibKa0s icons: settings, close.`), or `LibKa0s icons: all (icon
    picker).` only when its UI lets the player choose among the catalog — and after the copy run
    `lua tools/prune-icons.lua <Addon>` from the LibKa0s checkout. `media/icons/` is the one
    carve-out from whole-folder vendoring (kit revision 40; `docs/releasing.md` → *Re-vendoring
    consumers*). Write both lines before running the prune. Declare the icons LibKa0s draws for the
    addon too: `close` (`Core.MakeCloseButton`, so the debug console, the perf panel and the Widgets
    copy window), `clear` and `copy` (the debug console) and `info` (the Options id list's help
    mark); a host that wires the debug console declares at least `close, copy, clear`, because a
    pruned icon draws blank rather than falling back to text.
12. **Record every decision as a GitHub issue on the host addon's repo as you go**, one issue per
    module, naming the upstream minor that unblocked anything that needed one. Carry each one's
    status as a **label** — `state:triaged` for real work accepted but not being done now (open),
    `state:will-not-do` for a decline (closed), `state:done` for an adoption that landed (closed) —
    plus a `severity:` label (`critical`/`high`/`medium`/`low`), the vocabulary
    `/dev-copilot:issue-audit` reads. Leave the **title** plain: the `[status]` title prefix that
    briefly held this is retired, as is `docs/pending/LEDGER.md` before it.
    ConsumableMaster's `LIBKA0S-01` … `-08` entries — superseded rows preserved rather than
    deleted — are the model, and the reason its adoption is auditable where the others' are only
    inspectable. Write the entry when you make the call, not at the end: the ones that get lost
    are the decisions that felt obvious at the time.

    **The issue is the default. A run register is the option, when the owner directs it.** A run
    that adopts across several hosts at once (a collection sweep, a re-vendor of every consumer)
    can be told by the owner to collate its declines in one page for a single review instead of
    filing one closed issue per decline per host. Only then, and only for that run, record each
    decline as a row in the register the run names (the 2026-12-08 collection sweep's is
    Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/DECLINES.md`, the model), written in
    the same change as the host commit that declines it: the addon, the library surface (major
    and member), why it was declined, the evidence (the host's `path` plus a symbol, or a pinned
    `Repo@<sha>:path:line`), and the run item. A decline that departs from a binding rule still
    takes its row in the host's own `## Documented deviations`; the register row points at it and
    does not replace it. Accepted work not done now (`state:triaged`) and landed adoptions
    (`state:done`) keep their issues either way, and the run's register does not move into the
    host. Without the owner's direction, file the issue.

### The two user-visible convergences — deliberate, do not "fix" them back

1. **`reset` takes a PATH, not a page.** `Sl:CliReset(rest)` resolves `rest` through `findRow` and
   applies one row's default. Page-scoped reset lives on the settings panel's **Defaults** button,
   which is where it belongs. This is a real removal for several addons: KickCD loses
   `/kcd reset general|icons|castbar|label` and must re-home `/kcd reset spells`'s database rebuild;
   PrettyChat loses `/pc reset <category>` including its prefix matching, and its `ResetCategory`
   clears a second dimension no single `applyDefault` reproduces; ConsumableMaster's `/cm reset` was
   a confirm-gated global wipe that becomes a one-row reset, and it is the worked example of the
   right answer — the popup was re-anchored to `/cm resetall`, so the destructive path kept its
   guard and the path-scoped verb still means what it means everywhere else; WhatGroup's
   `/wg reset` is a confirmed global reset that
   also wipes the profile table to drop orphaned keys, and the code exists precisely so the button
   and the slash share one body — naive adoption forks them. Decide the story **before** writing the
   descriptor, and ship it with a CHANGELOG breaking-change entry and a deprecation message, not
   silently.
2. **The landing page renders command rows through the one row formatter, in the help colors.**
   `Sl:LandingRows()` returns `lib.FormatRow(command, description)` un-indented; `Sl:HelpRows()`
   returns the same rows with a two-space indent. Most of these addons currently carry **two
   divergent formatters for the same data** — a chat one that already matches `FormatRow`, and a
   landing-page one with double spaces around the em dash, the dash explicitly white-wrapped and the
   description bare. Converging collapses the double spaces to single, drops the dash's color span
   and adds one to the description. BankLedger, LootHistory and PanelMaster all change here; so do
   KickCD, PrettyChat and WhatGroup. **That is the accepted cost** — it eliminates a silent drift
   between `settings/Panel.lua` and `settings/Slash.lua` that exists in every one of these repos.
   Only the panel changes; the chat help is already correct nearly everywhere. Where a
   header line's wording matters (an alias sentence, a reassurance about untouched data), preserve
   it through the descriptor's `L` table rather than reformatting the rows.

   **"Not applicable" is not "declined", and the two need different write-ups.** An addon with no
   landing page carrying command rows has nothing to converge — there is no divergent formatter to
   collapse, so there is no decision to record and nothing for a future reader to review. Do not
   build a landing page to satisfy a convergence. A **declined** convergence is different in kind:
   the thing existed, you chose not to converge it, and that choice must be written down — as a
   GitHub issue on the addon's repo, or in its CHANGELOG — or the next consistency sweep will read
   it as an oversight and "fix" it.

   **Prove "not applicable" by following the render path, never by grepping for a name.** There is no
   worked example of it here on purpose: all four consumers turned out to *have* a landing page. This
   paragraph used to name ConsumableMaster as the example, on the strength of a grep of `settings/`
   for `COMMANDS` that genuinely returns nothing — and it was wrong. Its landing page reaches its
   command rows through `KCM.SlashCommands.GetCommandSummary()`, one helper-function indirection away
   from any name a grep would match, and it was carrying its own formatter the whole time. Start from
   the frame the config command opens, find its renderer, and read what that renderer draws. A name
   that does not appear is evidence about the name, not about the page.

**For BOTH convergences, put this addon in exactly one of three states and say which in your
report: adopted, declined, or not applicable.** This is not bookkeeping. The 2026-08-01 adoption
report found ConsumableMaster's `reset` divergence with **zero** occurrences of the word "reset"
anywhere in its decision record — a deliberate, defensible choice that no artifact recorded, in a
repo whose record is otherwise the best in the collection. The next sweep would have read it as an
oversight and "fixed" a confirmation guard off a destructive path. An unrecorded decision is
indistinguishable from a mistake, and the cost lands on whoever finds it, not on you.

Where a convergence removes a destructive verb's confirmation, **re-anchor the popup before you
ship** — `/cm resetall` is the worked example — and add a smoke-test step proving the guard survived
on **both** entry points. A settings button and a slash verb that reach the same popup are two
paths, and a suite that only clicks the button proves nothing about the verb.

### The working method that survived twelve milestones

1. **Recon before code.** Read the target files end to end. Produce the file:line evidence above.
   Do not start from what a summary says the code does.
2. **Failing tests first**, and **confirm each fails for the stated reason** — read the actual
   failure message. A test that fails because the file does not exist yet is not testing what you
   think.
3. **Then the module, then the consumer.** Library seam green in isolation before the addon is
   rewired onto it.
4. **Adversarial verification, including mutation.** Break the implementation on purpose — invert a
   condition, return a constant, drop a field — and confirm the suite goes red. Any assertion that
   survives a mutation it should have caught is not an assertion; fix it or delete it.
5. **Fix, re-verify, regenerate the case list, record deviations.** Every place the library did not
   fit this addon's shape is the most valuable thing in your report — the contracts are still
   unfrozen.

### Standing hazards — each of these cost a milestone

- **`sed -i` with a `$` anchor never matches a CRLF line**, and reports success. This repo and every
  addon repo pin `* text=auto eol=crlf`. Use a real editor operation, or match `\r\?$`, and verify
  the edit landed by reading the file back.
- **A suite listed in a runner but missing from disk is SKIPPED, not failed.** A typo in the suite
  list is a silently green run. Cross-check the list against `ls tests/test_*.lua`.
- **Restore a mutated file from a `cp` backup, never `git checkout`** — the milestone is
  uncommitted, and `git checkout` takes the whole file back to the last commit, discarding work.
- **`and`/`or` is not a conditional when the value can be `false`.** `x and a or b` returns `b` when
  `a` is `false`. Every settings row in these addons is a boolean.
- **A test that cannot fail is worse than no test.** It reads as coverage and buys nothing. This is
  what step 4 above exists to catch.
- **Editing `libs/` to fix a library problem** creates a fork nobody knows about, and the next
  re-vendor silently reverts it.
- **Counting `tests/perf.lua`'s scenarios** in `docs/test-cases.md` or the `[tests]` badge. They are
  not test cases.

### When the library itself has to change

Expect this. AbsorbTracker is one addon, and every descriptor field was shaped against it — so the
first thing a second adopter does is find the assumptions. A gap here is the most valuable output of
the whole exercise, and it is **not** something to work around locally.

**Never edit `libs/`.** The next re-vendor reverts it silently and the revert reads as a regression
with no cause anywhere in this repo's history. A library problem is fixed in `../LibKa0s` and
re-vendored back. That is the whole rule, and it has no exceptions.

**First, decide whether it is actually a library problem.** Most misfits are host-shaped and belong
in the adapter you write in the setup file — a 3-arg write seam wrapped down to 2, a `groupKey` that
reads a differently-named row field, a color codec. Reach for a library change only when the
descriptor genuinely cannot express what the host needs. If you can write it as a closure in the
setup file, it is not a library change.

**The contract is additive-only within `-1.0`.** You may ADD an optional field with a default that
preserves today's behavior for every existing consumer. You may **not** remove a field, rename one,
change what one means, or make an optional field required — several addons have vendored copies and
you cannot know who holds what. If the change cannot be expressed additively, stop and report it
rather than doing it: that is a `-2.0` conversation, not a migration step.

When it is a real, additive library change, do it in this order and do not skip the middle:

1. **Write the failing test in `../LibKa0s` first**, in that module's own suite, and confirm it fails
   for the reason you expect — the individual message, not "the suite is red".
2. **Make the change.** Default the new field so an existing consumer that does not pass it behaves
   exactly as it does today.
3. **Bump that file's `MINOR`** — `MINOR` in `Core.lua` / `DebugLog.lua` / `Slash.lua` /
   `Options.lua` / `Perf.lua`, `WIDGETS_MINOR` in `OptionsWidgets.lua`, `SCROLL_MINOR` in
   `OptionsScroll.lua`, `PANEL_MINOR` in `PerfPanel.lua`. Only the files you touched.
4. **Update `../LibKa0s/CHANGELOG.md`.** The version block must contain the literal substring
   `<FileBasename> minor <N>` for every file, at its new number. `tests/test_versioning.lua` fails
   otherwise — this is enforced, not remembered.
5. **Document the new field** in the API document for that module's **new** version, under
   `../LibKa0s/docs/api/<Major>/`, with a `Since` naming the minor that introduced it — and mark the
   previous version's document `Superseded`. A field that exists and is undocumented is a field the
   next adopter re-invents; a field documented only in the current version is one the next adopter
   assumes their older copy has. See `../LibKa0s/docs/api/README.md` for the exact steps.
6. **Green the library**: `lua tests/run.lua` and `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` (0/0) in `../LibKa0s`.
7. **Re-vendor into EVERY consumer, not just this addon.** The consumer list is in
   `../LibKa0s/docs/releasing.md`. It starts at AbsorbTracker and grows by one every time an addon
   completes this migration — so check it, do not assume it is still just the one.
8. **Run each existing consumer's full suite** and confirm it is unchanged. This is the step that
   proves your "additive" change was additive. At the time of writing, each 0 failed:
   **AbsorbTracker 469**, **BankLedger 687**, **ConsumableMaster 561**, **KickCD 648**,
   **LootHistory 534**, **PanelMaster 609**, **PrettyChat 255**, **WhatGroup 415**. If any of those
   moves *while you are changing the library*, your change was not additive and you need to know
   before it ships rather than after.

   Regenerate that roll call rather than copying it forward. The list itself is the thing that goes
   stale — it named four suites for a long stretch during which the fleet grew to eight, which is a
   half-fleet run dressed as a full one:

   ```
   for a in AbsorbTracker BankLedger ConsumableMaster KickCD LootHistory PanelMaster PrettyChat WhatGroup; do
       printf '%-18s ' "$a"; (cd ../$a && lua tests/run.lua 2>&1 | tail -3 | tr -d '\n'); echo
   done
   ```

   **Run all eight, and know which one is load-bearing for what you touched.** A surface with a single
   consumer is proved additive by that consumer's suite and by nothing else — the other seven stay
   green through a regression in it, because they never call it. `sliderCommit` and `pairWith` are in
   that position today, held up by ConsumableMaster and PrettyChat respectively, which is why no
   total above is a formality. The same arithmetic is what condemned the four-suite list this step
   used to carry: `sep`, `pairWith` and the instance-member wrapping of `SetRenderer` /
   `EnsureDefaultsButton` / `RenderField` / `EnsureScroll` are exercised **entirely** outside those
   four suites; `applySkin` and the numeric-enum route have half their consumers there and the
   `format` hook one of its three — so a regression in any of them ran green. Check
   "Thinly-consumed surfaces" before deciding a partial run was enough.

   Read the CURRENT number from that addon's own `docs/test-cases.md` Totals table before you start,
   and compare against your own before/after — do not trust the eight above. They are a snapshot,
   they go stale every time an addon adds a test of its own for reasons that have nothing to do with
   you, and a stale figure here reads as a regression that is not one. (The 449 this line used to
   carry went stale exactly that way.)
9. **Commit the library change in `../LibKa0s` on its own**, then the re-vendor in each consumer as
   its own commit, so the sync is legible in history rather than buried in a feature diff.
10. **Add this addon to the Consumers table** in `../LibKa0s/docs/releasing.md`, per module, naming
    the file its wiring lives in.

**If you have to raise a `NEEDS_CORE` floor, stop and say so.** That is a breaking change to the
*vendoring* rather than to the API: every consumer whose `libs/` still holds the older `Core.lua`
loses the whole module until it is re-vendored. It is legitimate, but it is a decision, not a step.

**Report every library change you made, and every one you decided against.** The ones you rejected
are as useful as the ones you made — they are the record of where the contract held under pressure.

### The gate

Run in this addon's repo and paste the real output — do not summarize a run you did not do:

```
lua tests/run.lua                                              # all green
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .             # 0 warnings / 0 errors
diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s    # content — MUST be empty
diff -r ../LibKa0s/LibKa0s libs/LibKa0s                        # bytes  — SHOULD be empty
diff -r --strip-trailing-cr ../LibKa0s/testkit tests/_kit      # content — MUST be empty
diff -r ../LibKa0s/testkit tests/_kit                          # bytes  — SHOULD be empty
```

**The `luacheck` figure is scoped, not repo-wide**, and reading it as repo-wide is how a clean run
gets mistaken for a clean adoption. Every `.luacheckrc` here excludes `libs/` — correctly; vendored
code is not the host's to lint — and most exclude `tests/` as well. Before you quote 0/0, print what
was actually checked and confirm **every seam file you wrote is inside that set**:

```
cat .luacheckrc | grep -A5 exclude_files
~/.claude/dev-copilot/bin/ka0s-bounded luacheck . --formatter plain | tail -1        # and check the file count it reports
```

A warning inside a seam file is an adoption defect. A warning elsewhere is pre-existing host hygiene
and is not yours. Neither statement means anything if the lint never opened the file.

**Run both of each pair, and read the difference between them.** A non-empty *content* diff means a
copy has genuinely forked, and the fix is to re-vendor. But if the content diff is empty and only
the *byte* diff reports files, **nothing has forked** — the two checkouts merely disagree about line
endings. Every repo here pins `* text=auto eol=crlf` in `.gitattributes` while git stores the blobs
as LF, so a working tree holding either ending round-trips to the same blob and `git status` stays
clean on both sides; the state is invisible and self-perpetuating. The fix is to renormalize
whichever side drifted — `git add --renormalize .`, and if the working tree does not flip, delete
the affected paths and `git checkout -- .` to pull them back through the filter. It is **never** an
edit to `libs/`. Re-vendoring will not converge a line-ending divergence either; it just moves the
wrong endings downstream, and the step people reach for after a re-vendor that did not work is the
one this whole discipline forbids.

Then confirm, explicitly:

- the TOC load order satisfies every constraint you established in recon, and you say which file
  pins which;
- the degradation stub for each adopted major answers every member the addon calls, and every one of
  them explains the absence through the shared `NS.LIBKA0S_MISSING` cause clause rather than through
  wording of its own;
- every formatter that changed hands has a byte-level assertion, and you name the rendered strings
  that deliberately changed;
- no descriptor was handed an addon-wide locale table, and each adopted module has a case proving
  its user-visible strings resolve to prose rather than to their own keys — or, for Core and Options
  which cannot express the trap, the library tripwire that stands in for it;
- every one of those assertions was mutation-verified, and you name the failure message each
  produced;
- both convergences are in a stated state — adopted, declined or not applicable — and every
  *declined* one is written down where the next reader will find it;
- the `[tests]` badge, `docs/test-cases.md` and the suite all agree;
- the addon's README names the library version it bundles.

Follow this repo's own `CLAUDE.md` on committing and version bumps — **do not** bump the addon
version for this work, and do not push.

Report at the end: the line delta per file, the adapters you had to write and why, every place the
descriptor contract did not fit this addon's shape (the most valuable thing you can tell me), the
rendered-output changes a user will notice, and anything you left undone.

Finally: several of these changes are only observable **in-game** — color codecs, widget dispatch,
alpha, panel layout, the suspended arm. Tell me exactly what to run to verify it live: the commands,
in order, and what should appear if it is wired correctly.

### You will be audited — read the audit first

`../LibKa0s/docs/adoption-report.md` is a reusable report run across every adopter. It checks
version fidelity, byte fidelity (both halves), module coverage, adoption **depth** as opposed to
presence, convergence state, `L`-trap guard coverage counted as *guarded module-adoptions / total*,
the green gate with warnings **attributed** to adoption or to pre-existing host hygiene, and
provenance. Its output is a frozen dated bundle under `docs/adoption/<YYYY-MM-DD>/`.

Read it before you start and build so you would pass it. Two of its scoring rules are worth knowing
up front because they cut against the obvious instinct:

- **Depth is not measured by how much code you deleted.** A host that correctly declines half the
  library — the skin, a widget maker that does not fit — is a faithful adopter. A host that took
  everything and pinned none of it is not.
- **A surface with one consumer is a finding**, not a success. Its contract has been tested against
  exactly one shape, and every adopter so far has surfaced an assumption that only held for the ones
  before it.

### Known library gaps — check these before you plan around them

Open shortfalls, so you do not rediscover them mid-adoption or design a page around a surface that
cannot reach where you need it:

- **`RenderGrid` never calls `DoLayout()`**, by decision: it ends without the `scroll:DoLayout()`
  that `RenderRows` ends with, so a page rendered through `RenderGrid` **alone** must call it itself.
  Since OptionsWidgets minor 34 it takes a `parent` (draw into a container your addon owns) and
  `opts.gap` (`false` or `0` for no spacer between rows), which close
  the two other gaps <https://github.com/tusharsaxena/KickCD/issues/10> named.
- **`RenderGrid` offers two cell widths only** — `HALF` (0.5) or full-width via `wide = true`. A
  dense multi-column strip is not expressible today without changing its appearance.

- **Closed at Slash minor 10 (v1.34.0): a free-text `string` row could not hold a value containing a
  space.** Through minor 9, `lib.ParseValue` split the remainder on whitespace and a `string` row took
  the first token, so
  `/at set <path> Hello World` stored `"Hello"`. It stored it silently — nothing raised, and only the
  echo showed the truncation. From minor 10 a `string` row takes the whole remainder, trimmed at both
  ends with its interior spacing kept, and an enum is matched on the full string, so no descriptor
  `parse` is needed for this any more. It was never an exotic type: it is the
  ordinary free-text row the `dialogControl = "EditBox"` widget writes. Found by PrettyChat, where
  every stored value is a Blizzard format string and therefore contains spaces.

If you find another, add it here in the same shape: what the contract cannot express, the file:line
where it binds, and the issue tracking it.

### Every major, and when to reach for it

This is the whole library, one row per major `tests/majors.lua` registers. The five base majors
(Core, DebugLog, Slash, Options and Perf) are the procedure above. Every other major is opt-in: reach
for one when its *Reach for it when* describes this addon, and once it is vendored, delete or never
write what its *Do not hand-roll* names. The **Contract** link is the major's folder under
`docs/api/`. The live document is the one with the highest version key there, which is the version
`lib.MODULES` reports. Read that document, not this table, before you wire anything. **Since** is
the release that first shipped the major. Which hosts wire each one is `docs/releasing.md`'s
Consumers table and the census in [`api/CONSUMERS.md`](api/CONSUMERS.md). This table carries no
consumer counts, so it cannot go stale the way the stamped counts below did.

`tests/test_versioning.lua` holds this table to `tests/majors.lua`: a registered major with no row,
a row for no major, a Contract cell that is not the folder link and a Since that heads no
`CHANGELOG.md` block are each red. A new major is a new row in the same change (`docs/releasing.md`
step 3).

<!-- majors-index:start -->
| Major | Since | Contract | Reach for it when | Do not hand-roll | Clients |
|---|---|---|---|---|---|
| `LibKa0s-Core-1.0` | v1.0.0 | [`api/Core/`](api/Core/) | always: it is the base every other major reads | a `tostring` that can meet a secret, a prefixed chat printer, a class-color resolver, a one-pixel read (`Core.PixelSize`) | both |
| `LibKa0s-Tooltip-1.0` | v1.105.0 | [`api/Tooltip/`](api/Tooltip/) | a window, HUD display or launcher opens a tooltip | a place-beside, attach or launcher placement wrapper; a tooltip that follows the cursor | both |
| `LibKa0s-TooltipBlock-1.0` | v1.123.0 | [`api/TooltipBlock/`](api/TooltipBlock/) | the addon writes lines into an item or currency tooltip Blizzard owns | a `TooltipDataProcessor` post-call writer, its re-entry guard, its rule and fonts | both; inert where the client has no `TooltipDataProcessor` |
| `LibKa0s-Env-1.0` | v1.15.0 | [`api/Env/`](api/Env/) | the addon reads its TOC manifest, the player's map id or the zone labels | a private manifest, map or zone reader | both |
| `LibKa0s-Compat-1.0` | v1.55.0 | [`api/Compat/`](api/Compat/) | a client API differs by version or client, a value may be secret, or a character or bag key is needed | a spell or spec ladder, an `IsForever` test, a character or realm key, a container-group walk | both; the client helpers answer per client |
| `LibKa0s-Role-1.0` | v1.95.0 | [`api/Role/`](api/Role/) | the addon needs the player's specialization and the role it plays | a spec-to-role map, a talent-group count | both: the spec API on Retail, the talent groups on Forever |
| `LibKa0s-Lifecycle-1.0` | v1.40.0 | [`api/Lifecycle/`](api/Lifecycle/) | the addon stands down (disabled, a perf hold) and must come back cleanly | a stand-down latch or hold set | both |
| `LibKa0s-Stepper-1.0` | v1.137.0 | [`api/Stepper/`](api/Stepper/) | a build (an index, a sorted list, a SavedVariables walk) can run past 5 ms in one frame | a `C_Timer` step chain, its combat pause and stand-down cancel, a "never in a load's frame" check | both |
| `LibKa0s-Bus-1.0` | v1.55.0 | [`api/Bus/`](api/Bus/) | stand-down must take every event and message down and put back what is wanted | a hand-kept list of AceEvent registrations | both |
| `LibKa0s-Schema-1.0` | v1.55.0 | [`api/Schema/`](api/Schema/) | settings live in a dotted-path schema with one write seam | dotted-path read and write, a path index, a batch write | both |
| `LibKa0s-Pool-1.0` | v1.15.0 | [`api/Pool/`](api/Pool/) | frames or rows are reused across redraws | a free and active widget pool | both |
| `LibKa0s-Item-1.0` | v1.15.0 | [`api/Item/`](api/Item/) | the addon reads item links, bonus ids or quality names, or asks the client to cache an id | an itemString split, a bonus-id walk | both |
| `LibKa0s-ForeverDB-1.0` | v1.114.0 | [`api/ForeverDB/`](api/ForeverDB/) | the addon wants WoW Forever item, NPC, quest, object or vendor data | a private Forever data table, a second `LoadAddOn` of ForeverDB | Forever; `Available()` answers `false, "client"` elsewhere |
| `LibKa0s-Recipes-1.0` | v1.127.0 | [`api/Recipes/`](api/Recipes/) | the addon wants Forever recipe reagents, the items recipes make, or gathering nodes | a recipe-reagent table, a gathering-node list | Forever; `Build()` is nil elsewhere |
| `LibKa0s-Verdict-1.0` | v1.119.0 | [`api/Verdict/`](api/Verdict/) | the addon judges whether an item is an upgrade, equippable or worth collecting | an upgrade or equippability engine, class data, tier tokens | both, the client named per call |
| `LibKa0s-Glow-1.0` | v1.75.0 | [`api/Glow/`](api/Glow/) | a frame glows through LibCustomGlow-1.0 | a style-to-LibCustomGlow start and stop mapping | both |
| `LibKa0s-Toast-1.0` | v1.79.0 | [`api/Toast/`](api/Toast/) | the addon shows an alert toast, one at a time or stacked | a toast frame, its queue, its stack | both |
| `LibKa0s-Feed-1.0` | v1.121.0 | [`api/Feed/`](api/Feed/) | several short-lived rows show at once, merged in place on a repeat | a toast feed: its queue, merge, drag, glow or preview row | both |
| `LibKa0s-Callout-1.0` | v1.96.0 | [`api/Callout/`](api/Callout/) | the addon shows a center-screen countdown or call-out | a countdown frame, its voice packs, its settings tab | both |
| `LibKa0s-WaypointArrow-1.0` | v1.99.0 | [`api/WaypointArrow/`](api/WaypointArrow/) | the addon points the player at a map target | an arrow, its distance and facing math, its menu | both |
| `LibKa0s-Charts-1.0` | v1.84.0 | [`api/Charts/`](api/Charts/) | a window draws bars, stacked bars, strips, legends or stat cards | a chart renderer, a chart tooltip | both |
| `LibKa0s-Media-1.0` | v1.9.0 | [`api/Media/`](api/Media/) | the addon draws an icon, a statusbar texture or a bundled font | a private icon or texture set, a second registration of the collection's art | both |
| `LibKa0s-Skin-1.0` | v1.78.0 | [`api/Skin/`](api/Skin/) | any Ka0s window: its colors, fonts and textures follow the player's skin | a hand-typed color on a surface the skin owns, a skin picker, a color escape (`Skin.Escape`) | both |
| `LibKa0s-Widgets-1.0` | v1.11.0 | [`api/Widgets/`](api/Widgets/) | the addon needs a dropdown, search box, test strip, context menu, footer, header marks, drag handle or copy window | any of those, built by hand | both |
| `LibKa0s-Export-1.0` | v1.129.0 | [`api/Export/`](api/Export/) | a table view offers its rows as CSV, TSV, Markdown or plain text | a CSV quoter, a column serializer, an export modal | both |
| `LibKa0s-DebugLog-1.0` | v1.0.0 | [`api/DebugLog/`](api/DebugLog/) | always: the debug console and the diagnostics report | a debug console, a diagnostics dump, a log-once or log-on-change gate | both |
| `LibKa0s-Slash-1.0` | v1.0.0 | [`api/Slash/`](api/Slash/) | always: the slash surface | a dispatcher, help renderer, schema CLI or value parser | both |
| `LibKa0s-Launcher-1.0` | v1.39.0 | [`api/Launcher/`](api/Launcher/) | the addon has a minimap button or a broker plugin | a LibDBIcon and LibDataBroker launcher with its own click map | both |
| `LibKa0s-Options-1.0` | v1.0.0 | [`api/Options/`](api/Options/) | always: the settings panel | a canvas shell, page registry, widget maker, tab strip, schema composer, media picker or icon chooser | both |
| `LibKa0s-IconBrowser-1.0` | v1.86.0 | [`api/IconBrowser/`](api/IconBrowser/) | the player picks an icon | an icon picker window, a macro-icon list, a glyph table | both |
| `LibKa0s-Perf-1.0` | v1.0.0 | [`api/Perf/`](api/Perf/) | the addon has a hot path worth an A/B capture (performance) | a perf probe, a capture record, a step panel | both |
| `LibKa0s-Sim-1.0` | v1.75.0 | [`api/Sim/`](api/Sim/) | the addon has an in-client simulator | a simulator session, step machine or step panel | both |
<!-- majors-index:end -->

### The majors shipped after v1.78.0

One entry per major this page did not cover before v1.129.0. Each says what to wire, what to delete
and the caveat an adopting session tends to miss. The same three rules hold for every one:

- **One setup file per major**, `core/<Major>Setup.lua`, publishing the instance or the library as
  `NS.<Major>`, and a degradation stub for a missing library pinned to the live surface by
  `Kit.assertSurfaceParity`. The members a stub owes are the major's `members-<version-key>.json`
  beside its live document.
- **Declare every icon it draws for you** on the `LibKa0s icons:` line, then run
  `lua tools/prune-icons.lua <Addon>`. A pruned icon draws blank.
- **Read numbers that may be secret through the library.** Since v1.124.1 every library reader asks
  `issecretvalue` before it compares (`tests/test_secret_first.lua`), and v1.129.0 closed the last
  three (Toast, Core, the drag handle). A host that compares a size or a duration it read from the
  client must ask first too.

**`LibKa0s-Toast-1.0` (v1.79.0).** `Toast:New(d)` answers a toast that shows one payload at a time
and queues the rest, the oldest dropped past `maxQueue`. With `d.stack` it shows up to that many,
stacked `"DOWN"` or `"UP"` from the saved point, and `SetStack(n, grow)` serves a host's settings
rows (version 4, v1.88.0). The close mark is Core's, so declare `close`. A descriptor without
`stack` is the one-toast shell, unchanged.

**`LibKa0s-Charts-1.0` (v1.84.0).** `Charts:New(content, host)` answers a context whose pooled bars,
stacked bars, range bars, strips, heatmaps, list panels, legends, stat cards and dividers draw into `content`.
Bars are drawn through `host.barFill` and nothing else; with none, an owner's bar wears its skin's
bar texture and gloss (version 3). A host with its own `tip` gets the context as a fourth argument
and places the tooltip with `ctx:PlaceTip(tip, owner)`, the Tooltip major's placement. The line
chart stays in Widgets (`W.LineChart`).

**`LibKa0s-IconBrowser-1.0` (v1.86.0).** `IB:New(spec)` answers a browser window with Markers,
macro-icon and Glyphs tabs, a search, a footer preview and Choose and Cancel. A host adds tabs of
its own and hides built-in ones by descriptor. `IB.Lease` shares one browser between openers, and
`IB.Resolve` turns a stored pick back into art. On the settings side the row is Options'
`O.IconChooser` (v1.123.0), which owns the lease. From v1.129.0 a request may be FileDataID-only for
one opener (`req.fileIdOnly`), and `spec.onPickerOpen(swatch)` / `spec.onPickerClose(swatch)` tell a
host when the glyph swatch's color picker opens and hides. Never `HookScript` the swatch: AceGUI
pools its frame. A host whose UI lets the player choose among the catalog declares
`LibKa0s icons: all (icon picker).`

**`LibKa0s-Role-1.0` (v1.95.0).** A reader with no state of its own. `Spec()`, `SpecsForClass`,
`Groups()` and `Resolve(store)`, which answers `role, source, detail` and says which question
answered: the player's override, the group-assigned role, then the spec on Retail or the talent
group with the most points on Forever. The host passes its per-character table, and `SetOverride`
writes the override into it. Delete any per-client spec-to-role map.

**`LibKa0s-Callout-1.0` (v1.96.0).** `Callout:New(d)` answers a center-screen call-out that keeps
its settings in the host's `db`, written through the host's write route (v1.98.0). `Countdown{ endsAt,
from, finish, onTick, onDone }` counts down to a finish word, and the voice packs and text to speech
are the library's. `BuildSettings` draws the whole settings section on the host's Options instance
as one tab (v1.100.0), and `MigrateGlow` moves a stored glow from an earlier shape. Its look follows
the skin.

**`LibKa0s-WaypointArrow-1.0` (v1.99.0).** `WaypointArrow:New(d)` answers an arrow that owns no
settings. `SetTarget{ mapID, x, y }` (or world yards, or `SetProvider(fn)`) points it and `Clear`
hides it. `SettingsRows` hands the host the rows for size, text, position and the right-click menu
(v1.101.0) on the host's own paths, and a drag writes the offsets back through the host's `set`.
The art ships in the payload under `media/waypoint/` and is not part of the icon prune. Every client
read (facing, the map position) is presence-checked and wrapped in a `pcall`.

**`LibKa0s-Tooltip-1.0` (v1.105.0).** Where every tooltip of a Ka0s window, HUD display or launcher
opens (WowAddonStandards standalone-windows, *Tooltip placement*; anti-pattern #119 is a tooltip that
follows the cursor). `PlaceBeside` for a window's body, `PlaceAttached` for its chrome,
`PlaceLauncher` for a minimap button or broker, and from version 2 (v1.123.0) `PlaceOr`,
`FollowGrowth`, `HideFor` and `ShowLines`, which replaced the wrapper twelve addons each carried
(LibKa0s#124). A geometry read that answers a secret value counts as unreadable (`issecretvalue`,
read bare at call time), and `PlaceOr` never leaves a tooltip unplaced.

**`LibKa0s-ForeverDB-1.0` (v1.114.0).** The one reader of ForeverDB, WoW Forever's LoadOnDemand
data addon, which a host lists under `## OptionalDeps`, never `## Dependencies`. `Available()`
answers `ok, reason`: `"client"` off Forever, `"missing"`, the client's load reason, `"reshaped"`,
and from v1.129.0 `"combat"`, which means "ask again after combat", never "absent for the session".
The first call it does not refuse is the one `LoadAddOn` of the session. Lookups never call `LoadFull`, and
`Status().sources` says whether the base or the full data answered. From v1.137.0 a host asks the
load scheduler for the moment (`ScheduleLoad`, idle by default; `RequestLoad` from a hover, key or
window) rather than loading on first use. Delete any private copy of the Forever data.

**`LibKa0s-Verdict-1.0` (v1.119.0).** The upgrade verdict engine. The kernel is pure and names the
client per call: `Evaluate(facts, candidate, opts)`, beside `Equippability`, `ItemVerdict`, the
per-client `ClassData` and `TierTokens`, and the default client reads. `New(host)` answers an
instance bound to one client (`"retail"` or `"forever"`) with its own facts cache and gear snapshot
(`Judge(link)`, `StandUp`, `StandDown`); `host.reads` names only the reads the host answers itself.
`Settings` is the Comparison section a host drops into its Options panel, every write handed to the
host's `spec.set`. The off-spec pass runs on Forever only. A host keeps its own policy (when to
judge, what to show) and deletes its engine, class data and tier tokens.

**`LibKa0s-Feed-1.0` (v1.121.0).** `Feed:New(d)` answers a toast feed: up to ten rows on screen,
the newest at the anchor of one of nine slots, merged in place on a repeat, frozen under the
pointer, with one clock armed only while something moves. `PreviewRow` serves the host's settings
preview. It needs Core at minor 20 or later (`ClassColor`). Its glow thickness and intensity are
player settings (v1.128.0), and a zero intensity lets the clock sleep (v1.129.0).

**`LibKa0s-TooltipBlock-1.0` (v1.123.0).** Content in a tooltip someone else owns. `HookType`
installs one trampoline per tooltip data type, and `NewBlock` gives a block a re-entry guard, a
mark cleared on each fill, a rule and fonts. It reads only `data.id` and `data.hyperlink`, never a
line's text, and never compares a value that may be secret. `ItemID`, `CurrencyID`, `ShownItemID`,
`IsComparison` and `Writable` are the secret-safe reads a host's writer needs. Delete a hand-written
`TooltipDataProcessor` post-call and its guard.

**`LibKa0s-Recipes-1.0` (v1.127.0).** WoW Forever's recipe table and gathering nodes, generated
data loaded after ForeverDB. `Get(spell)` gives the reagents, the item made (`madeMin`, `madeMax`),
the skill ranks and the teaching item. `ByReagent(item)` and `ByMade(item)` are the reverse indexes,
`GatherNode(name, id)` the hand-curated nodes, ForeverDB's first when an object id is given (v1.149.0), and `Build()` the client build the data came from, nil
off Forever. From v1.129.0 an empty answer is a fresh table each call, so compare `#t == 0`, never
identity. From v1.138.0 `StartIndexing()` builds the indexes a step a frame and `IndexReady()` says
when a lookup no longer builds.

**`LibKa0s-Export-1.0` (v1.129.0).** One export surface for every table view. A view declares its
columns (`{ key, label, export, text, raw, rawLabel, align }`) and a row source.
`Serialize(data, format, opts)` writes `csv` (RFC 4180, CRLF), `tsv`, `markdown` or `text`, and
every cell goes through `Cell`, which asks whether a value is secret before any `tostring` (a
secret is an empty cell, counted in `info.secrets`). `Window(descriptor)` answers a lazy handle,
and `win:Open(view)` shows the Data set and Format dropdowns and one `Export to <format>` button,
ending in `Widgets.CopyWindow`. It refuses with `false, "widgets"` without the Widgets major. Delete
the host's own quoter, serializer and export modal. Declare `close` for the window. From v1.138.0
an export over `STEP_ROWS` (1000) rows is built a step a frame behind a "Preparing... N%" button
that a click, a pick or a close cancels, a dataset may hand a stepped `prepare(budgetMs, state)`
provider instead of `get`, and `Export.Job(data, format, opts)` is the stepped serializer for a host
that calls `Serialize` itself.

**`LibKa0s-Stepper-1.0` (v1.137.0).** A host's long build, one budgeted step a frame (5 ms, the
owner's budget). `Stepper:New{ name, step = function(budgetMs) ... return done end, lifecycle,
onDone, debug }` answers a stepper; `st:Start()` arms it for a later frame, never the caller's, and
`st:Cancel()` goes in the host's `standDown`. It waits out combat on one shared frame, and takes no
step under `Stepper.Hold(key)` or in a frame `Stepper.SkipFrame()` marked (a large load's).
`st:Stats()` and the `debug` lines give steps, ms and the largest step. Make the build resumable
first; show a Widgets `LoadingState` meanwhile and hide it in `onDone`'s repaint. Delete a host
stepper (Ka0s Search Master's `modules/NPCSearch.lua` chain) for it. Work wanted soon after login but
in no frame the player caused (a warm cache, a pre-built list) goes on the idle queue:
`Stepper.WhenIdle(key, fn)` runs it once a session, `IDLE_DELAY` (5) seconds after
`PLAYER_ENTERING_WORLD`, out of combat, one job a frame, and `Stepper.RunIdle(key)` runs it at once
where a window needs it first; never a host's own login timer for it.

### Members since v1.78.0 in majors you already wired

A host that took a major before v1.79.0 has new members it can wire without a new major. Each row
names the host code it replaces. The contract is the major's live document; the folder is in the
index above.

| Major | Member | Since | Replaces |
|---|---|---|---|
| Options | `OptionsSwitch`: a row's `shownWhen = { any = { { path, equals }, ... } }`, and the AND form | v1.82.0 (AND at v1.123.0) | a host `hidden` function over several stored values |
| Options | The `Ka0sMedia_*` pickers (`OptionsMedia`) | v1.83.0 | AceGUI-3.0-SharedMediaWidgets and its LibSharedMedia dependency |
| Options, Slash, Launcher | The `clients` gate on a page, tab, row, verb, menu entry or binding | v1.92.0 | a host test of the client around a row or a verb |
| Compat | `IsForever`, `IsRetail`, `ClientKey`, `ForClient` | v1.92.0 | a host read of `WOW_PROJECT_ID` |
| Compat | `RegionalNames`, `UnitCharacterName`, `CharacterKey`, `RealmKey` | v1.94.0 | a host character or realm key (wrong on Forever, where names are unique per region) |
| Compat | `ContainerGroups()`, `CanViewCharacterBank`, `NumPurchasedBankTabs`, `BankerKind`, `UnreadyBankContainers` | v1.110.0 | a host walk of `Enum.BagIndex` |
| Widgets | `W.ContextMenu` rows with `submenu`, `radio` and `selected` | v1.87.0 | a host cascading menu |
| Widgets | `W.Footer`, and a test strip docked to a window | v1.103.0 | a host footer row |
| Widgets | The header-mark strip (`WidgetsHeader`), with a settings mark; badge, crop and shown flag at v1.123.0 | v1.105.0 | host header buttons |
| Widgets | The drag strip's right-click opens what its gear opens | v1.111.0 | a host right-click on the strip |
| Widgets | `WidgetsDragPlace`'s place spec and unlock anchor | v1.123.0 | a host placement of a drag handle |
| Widgets | `place.width = n` or a function answering one: the floor `ApplyWidth` takes and the width docked strips get. Never compare a secret width; pass `place.width` | v1.129.0 | a host override of the extent's `GetWidth` |
| Widgets | `Footer(parent, { pixelStopAt = frame })` | v1.129.0 | a host-built edge where the footer grafts onto a frame the host does not own |
| Widgets | `HeaderButtons`' `spec.minimize = { fold = W.Fold(frame, spec) }`: the stock two-state minimize mark inward of settings, and a fold to the header that hides the body and grip, persists through the host's getter and setter and refuses in combat for secure children | v1.132.0 | a hand-rolled minimize control, its collapse and its grip handover (Multi Meters' `HeaderControls` minimize, `ApplyMinimized`) |
| Widgets | `FramePick(spec)`: point at a frame on screen and click it to name the frame a host attaches to (the nearest named ancestor; never forbidden, the screen or the host's own), with `FramePickTarget`, `MouseFocus`, `ResolveFrame` for a re-resolve by name, and `ANCHOR_POINTS` for the anchor dropdowns | v1.132.0 | a host frame picker (Aura Master's `modules/FramePicker.lua`, its `Compat.GetMouseFocus`) or a hand-typed list of the nine anchor points |
| Widgets | `W.Fold`'s `spec.marker = { mode, anchor, strips, word }` and `fold:RefreshMarker()`: a folded window's title bar says TEST MODE or SIM (or a flavor word) in the strip's color, and the docked strips stay hidden while folded | v1.134.0 | a hand-built folded mode word (a `modeBadge` FontString, a title suffix while folded) |
| Widgets | `W.RegisterFade(addonName, source)` and `W.FadeShow(frame, owner)` / `W.FadeHide(frame, owner)` / `W.FadeShown(frame)` (or `W.Fader(frame, { owner, alpha, secure })`): the host's own windows and HUD displays fade in on show and out on hide with the player's setting, a toggle reading the logical state | v1.134.0 | a host fade, alpha ramp or `UIFrameFadeIn` / `UIFrameFadeOut` on its own frames, or a plain `Show` / `Hide` of a window (LibKa0s#98) |
| Options | `O.FadeRows{ base = "<path>" }`: the three General > Window rows for the fade (`fade`, `fadeIn`, `fadeOut`), with `lib.FadeDefaults()` for `defaults/` | v1.134.0 | host-built fade rows, or no fade setting at all |
| Core | `Core.PixelSize(frame[, n])`: read the public name, not `__PixelSize` | v1.123.0 | a host one-pixel computation |
| Core | `Core.PixelStop(root)` and `RefreshPixels()`: the pixel watch stops at a frame the host owns | v1.129.0 | a host-built edge beside a Blizzard frame |
| Core | `Core.ICON_CROP` (0.08), `Core.IsIconArt(v)`, `Core.CropIcon(tex[, z[, coords]])`, `Core.SetIcon(tex, icon[, z])` and `Core.IconFloor(z)` (`CoreIcon` 1), with `W.IconText(icon, size[, width[, z]])` at exactly `8:92` of 100: every game icon art cropped 0.08 a side, a class atlas's piece inside its sub-rect, a player's zoom floored at the crop when it draws | v1.138.0 | a hand-written `SetTexCoord(0.07, ...)` or `0.08` on icon art, `\|T` markup at `5:59` or `4:60`, a host's own icon-art test |
| TooltipBlock | `block:Rule(tip, n, opts)` and `block:Band(tip, n, opts)` (several rules and heading bands per tooltip, kept and swept like the separator), the line-role table `TB.ROLES` / `TB.SIZES` (heading, group, row, subrow, rate, note, hint-key, hint-action) with `block:RoleColor`, `RoleText`, `RoleFont` and `AppendRoles` (`TooltipBlockRoles` 1) | v1.138.0 | a host rule or band pool hung through `Hang`, a host tone or size table for tooltip lines (Character Ledger's `RT.TONES` / `RT.SIZES`) |
| TooltipBlock | `block:Header(tip, title, right, opts)` and its defaults `TB.HEADER` (`TooltipBlockRoles` 3): a block's opening in a tooltip of the game's own, a spacer line with the separator on it, then the title in the title color two points over the tooltip's body size, with an optional right side; `opts.rule = false` for no line, `opts.step` 0 to 6 | v1.146.0 | a host's own spacer row, name row, `Separator` claim and title `LineFont` (Loot History's Holdings, Search Master's item and creature blocks, Better Who's unit block) |
| TooltipBlock | `block:Hint(tip, text, opts)`, `block:Gap(tip)` and `TB.GAP` (`TooltipBlockRoles` 4): a block's closing key hint in the `hint-action` role with the small gap over it, and that gap alone for a host's own places; `block:Header` writes it under the title (`opts.gap = false` for none) | v1.147.0 | a host's own blank line and key line (Loot History's half-line gap font, Search Master's and Better Who's hints) |
| Charts | `opts = { valueW = n }`, the last argument of `renderBarSection`, `renderStackedBarSection` and `renderRangeSection` (`ChartsRender` 5): a value column that may grow past 92 px, as far as its values need and while the track keeps `K.TRACK_MIN` (80) | v1.149.0 | a money value shortened by the host only to fit the column |
| Charts | `ctx:renderHeatmap(pool, header, grid, y, w, pad)`, with `Charts.HeatShade`, `HeatColor` and `HeatCellWidth` (`ChartsHeatmap` 1): shaded cells by row and column, weekday by hour in an Insights tab, with hovers, a legend and a repaint on a skin change | v1.148.0 | a host's own heatmap widget and its shade arithmetic |
| Widgets | `W.SearchBox`'s clear mark (`box.clear`, `WidgetsSearchBox` 1): an "x" inside the right edge while the box holds text, a click clears it through the box's own `OnTextChanged` and gives it the keys; none with `panel = true`; `clear = false` opts out | v1.137.0 | a host clear button or "x" beside or inside its search box (the owner's ruling: the mark replaces it) |
| Widgets | `W.SearchBox`'s typing debounce (`opts.debounce`, default `SEARCH_BOX.DEBOUNCE` 0.15 s; `0` for every key) and `W.SearchFlush(box)` (`WidgetsSearchBox` 1): typed text reaches `onChange` once a burst, Enter, the mark and `SetText` at once | v1.137.0 | a host timer behind its search box's `onChange` (BankLedger's `ScheduleApplyFilter`), or a list repainted on every key |
| Widgets | `W.LoadingState(parent, { owner, text, anchor })` with `ls:Show(text)` / `ls:Hide()`: a pane's or a list's "Loading..." line over the parent while the host waits on a load or a stepped build, hidden by the repaint that has the data | v1.137.0 | a host "Loading..." or "Reading ..." note, or an empty view while a load runs |
| Widgets | `W.VirtualList(parent, { rowHeight, bind = fn(row, index), count, create = fn(row), owner })` with `vl:SetCount(n)` / `vl:Refresh()` (`WidgetsVirtualList` 1): a list of any length drawn through a fixed pool of rows sized to its viewport, bound on scroll, the pool grown on a resize, the bar in the owner's `ScrollBar` | v1.137.0 | a host list that builds a frame per data row, or a hand-rolled offset-and-pool list |
| Widgets | `W.ReorderPool(parent, { stride, rowHeight, count, create = fn(row), bind = fn(row, index) -> spec, onMove, boundary, owner, ... })` with `rl:Refresh()` / `rl:SetCount(n)` (`WidgetsReorderPool` 1), and `list:IsDragging()` on both reorder lists (`WidgetsReorder` 8): a reorder list that owns its rows, made once with their handles and boxes and bound again on every repaint, the same drag as `ReorderList`; every `ReorderList` site moves to it by the Widgets document's *Migrating a `ReorderList` site to `ReorderPool`*, or stays with its reason recorded, and every `.dragging` read becomes `IsDragging()` | v1.138.0 | a `ReorderList` controller rebuilt with its rows on every render, and a read of `list.dragging` |
| Widgets | `W.VirtualBand(scroll, { kinds = { [name] = { height = n \| fn(item) \| measured = true \| spacer = true, bind = fn(frame, item, index, vb, y), make \| create, release, indent } }, content, kindOf, keyOf, hostOf, overscan })` with `vb:SetItems(items, top)` / `vb:Refresh()` / `vb:Redraw()` (`WidgetsVirtualBand` 1): the visible band of the host's own scroll frame drawn first over entries of several kinds and heights, an entry measured once it is painted, a pool a kind, redrawn on a scroll that leaves the band with no layout | v1.138.0 | a host band over its own scroll frame (Drop Watcher's `modules/WindowSpan.lua`, Character Ledger's `W.BindRows` and `slots`), or a table that draws a frame for every entry of every open group |
| Widgets | `W.TitleMarker(frame, { kind = "test" \| "sim", text, owner, titleBar })` (`WidgetsMarker` 1): the line under a window's title bar that says its rows are samples, answering 18 or 0 for the body to move by | v1.148.0 | a host's own sample-data line in a window whose rows leave the addon (a copy or share window) |
| Widgets | `copyWindow:Show(text, { kind = "test" \| "sim", text })` (`WidgetsCopyWindow` 10) where a host shows a copy window itself in test mode or a simulation; one opened by `Export.Window` with `marker` needs nothing | v1.148.0 | a sample-data note written into the copied text |
| Widgets | `W.ReorderPool(parent, { kinds = { [name] = { height = n \| fn(index, rl) \| measured = true, fixed = true, create, bind, release, restyle } }, kindOf = fn(index, rl), height, measured, gap, firstRows, step = true \| { lifecycle, budget }, stepRows, onStep, release, restyle })` with `rl:DataIndex(i)`, `rl:Step(budget)`, `rl:Release()`, `rl:Attach(parent)`, `rl:Park()`, `rl:Destroy()`, `rl:Restyle()` (`WidgetsReorderPool` 2), and `W.RowBox(parent, { owner, dimmed, inset })` / `W.ReleaseRowBox(box)` (`WidgetsReorder` 9): the pooled reorder list over rows of mixed or measured heights and kinds, fixed headings a drag cannot cross, `onMove` in data indexes, rows that hold the host's own widgets with a release path and a list that outlives its holder, and a stepped first build; the row box alone for a list that is never reordered | v1.139.0 | a site that stayed on `ReorderList` (rows of more than one height, a heading inside the list, rows that are AceGUI widgets, a host stepper over the rows), the `SetParent(attic())` dance around a pool's frame, or a `ReorderList` kept only for its row boxes |
| Options | The default sentence (`OptionsDefaultLine` 1): a composed row says `Default: <value>.` at the hover with nothing to pass; carry `defaultAfter`, `defaultSkin` and `defaultText` where a schema rebuilds rows field by field | v1.148.0 | a default typed into a composed row through `tooltips`, `notes` or a patched `row.tooltip` |
| Options | `O.FadeRows{ base, toolScale = { windows = { "debugConsole", "copy", ... }, masterScale = true } }` with `toolScale = 1` beside the fade defaults (`OptionsWindowTab` 2, `WidgetsToolScale` 1): one Tool window scale row for the debug console, copy, export, simulator, performance, icon and skin picker windows, its tooltip naming only the ones listed, and Master scale only where the host has one (from v1.149.0; `toolScale = true` names none); the `RegisterFade` source has to answer `toolScale` | v1.148.0 | a window of the library's that the player cannot resize, or a host's own `SetScale` on one |
| Export | `Export.Window` with `scale = function() return masterScale end` (`ExportWindow` 5), and `W.RefreshToolScale(addonName)` when Master scale changes | v1.148.0 | `frame:SetScale` in the export dialog's `onShow` |
| Options | `O.KeepOwn(ctx, { onDetach, onReshow = fn(ctx, skinChanged), onRelease })` and `local part, done = O.KeepDefer(ctx)` inside a kept host tab's `render` (`OptionsTabbed` 6): the tab's own objects (a reorder controller, a pooled list, a fill timer) live exactly as long as its kept body, released once when the body goes and before its widgets return to AceGUI; a fill that lands after `render` returns draws through `part(fn)` and ends with `done()`, and only then is the body kept | v1.139.0 | a page kept off `keep` because its tab hangs a controller on its rows or fills in steps (Quick Comms' Groups, Pad and Dial pages), or a host that cancels its controller before every `ClearScroll` |
| Export | `Export.Window` with `chat = { channels, lines = fn(view, choices), print, sender, noteSystem, headerLines }` for Print to Chat beside Export (`ExportWindow` 4, `ExportChat` 1: a Channel row, a Whisper-to row under it while the channel wants a name, the send paced and Say, Yell and Channel sent inside the click), `rows = { { key, label, options, default } }` for the host's own dropdowns, `memory = { get(key), set(key, value) }` for the player's choices in the host's store, `available = fn() -> ok, reason` for a gate that disables both buttons and says why (`win:Refresh()` when it changes), `hideSingleFormat` and `chevron`; a dataset `get` answering `false, reason` refuses. `Export.ChatSend(lines, spec)` where a host sends lines with no modal | v1.139.0 | a host export modal with its own chat send, whisper row, channel list, pacing, `SendDelay`, hardware-event rule or `NoteSystemMessage` (Ka0s MultiMeters' `Export_Modal.lua` and its `Export.Send`) |
| Export | `Export.Window` with `marker = function() return "test" \| "sim" \| nil, text end` (`ExportWindow` 5), and `win:Refresh()` when the mode starts or ends | v1.148.0 | an export dialog that opens in test mode or a simulation and says nothing |
| DebugLog | `D:OpenTimer(label, "open" \| "transition")` with `t:Mark(part)` and `t:Done()`, `D:WatchLongFrames(true)`, and `{ "timing", D.TimingSection }` among the diagnostics sections: one TIMING line per open or transition with its parts, heap and budget, the long frames with the host's last work, and the per-label counts in the report | v1.137.0 | a host timing module (Ka0s Search Master's `core/DebugTiming.lua`) or hand-written `debugprofilestop` brackets around a window open |
| DebugLog | `stepReports = true` in the `lib:New` descriptor and `D:CancelReport()` in the host's standDown (`DebugLogDiagnostics` 18): a `D:Report` longer than 100 lines writes its header at once and the rest about 5 ms a frame through `LibKa0s-Stepper-1.0`, in order; without it every report writes in one frame, as before | v1.137.0 | a host's own report split across timers, or a long report in the click's frame |
| DebugLog | `stepReports = true` now steps `D:RunDiagnostics()` too (`DebugLogDiagnostics` 19, `DebugLog` 27): a diagnostics report longer than 100 lines writes its begin marker at once and the rest through the same fill, each line under its own tag, with "Diagnostics: N lines written, M to come" in chat; nothing to add for a host already opted in, and a suite that reads the console straight after it drains first (`D.__flushReport()`) | v1.138.0 | a `docs/performance.md` deviation "RunDiagnostics not stepped" (TradeCraft, AbsorbTracker, MultiMeters, PanelMaster, ConsumableMaster) |
| ForeverDB | The load scheduler (`ForeverDBLoad.lua` 1): `F.ScheduleLoad{ host, moment = "idle" \| "use" \| "never", full, delay }` at `OnEnable` from the host's setting (idle, the default: a few seconds after login, out of combat, once a session across every host), `F.RequestLoad{ host, full, onDone }` where a hover, key or window finds the base (or Full) not loaded, and `F.LoadLine()` in the diagnostics (the library's report prints it already) | v1.137.0 | a host `C_AddOns.LoadAddOn` of ForeverDB or ForeverDB_Full, a host combat deferral or next-frame load, a load on a hover's or a window's first open, a host-measured load cost |
| ForeverDB | `F.WithdrawLoad(host)` where a host's feature stands down with a `RequestLoad` pending (`ForeverDBLoad.lua` 2): the host's waiters leave, the armed load is canceled when no waiter and no idle wish remain, and the host's `ScheduleLoad` wish stays; and `FullStatus()`'s `"failed"` (`ForeverDB.lua` 9) read as Full not loading this session | v1.138.0 | a host flag that ignores a load's `onDone` after its feature was turned off, a host retry of a failed Full load |
| ForeverDB | The item-name index stepped with the others (`ForeverDBCreatures.lua` 3): a host that steps `PrepareIndexesStep` gets `SearchItems`' index built a step at a time, first, and reads `F.IndexReady("itemNames")` (also `"npcNames"`, `"questTitles"`): `false, "pending"` shows "Indexing..." and the search runs again once it answers true; one search per group (`SearchItems`, `SearchNPCs`, `SearchQuests`), only the open group's on a keystroke | v1.138.0 | a host-built item-name index or a one-frame `SearchItems` warm-up, a search that shows "no matches" while the index builds |
| Verdict | The host field `debugEnabled = function() -> boolean` (`Verdict` 6), beside `debug`: no verdict debug line is built while the host's logging is off, and a line said once waits until it is on | v1.149.0 | a test of the logging switch inside the host's `debug` function |
| Verdict | The host field `questItems = true` (`Verdict` 5): an item of the Quest class that does not bind gets the category and verdict `questItem`, for a host with its own word for it; off, it stays `item`. `C.CATEGORIES` lists the key either way | v1.148.0 | a host's own test for a tradable quest item |
| Recipes | `R.GatherNode(name, id)` where the host has the object's id (`Recipes.lua` 6): the profession and skill from ForeverDB when it is loaded, the curated list for what it lacks; `skill` may be nil | v1.149.0 | a host's own node skills, or a call with a name alone |
| Recipes | `R.GatherKind(name, item)` for a gathering badge or a source grouped by profession (`Recipes.lua` 5): `"fishing"`, `"mining"`, `"herbalism"` or nil, and the node's skill | v1.148.0 | a host's own list of vein, deposit, pool and herb names |
| ForeverDB | `F.RecipeTaught(spellID)` where a host says how an unlearned recipe is learned (`ForeverDBCreatures.lua` 6): `trainers`, each with a name, a title and a faction, and `items`, the ids of the patterns that teach it. Which faction's trainers to show and which is nearest are the host's | v1.150.0 | a host inversion of `Trains` or of its own trainer table, or a host read of ForeverDB's `recipe` |
| Widgets | `W.SaveBox(parent, width, opts)` with `W.SaveBoxBind(box, key, stored)` on every paint (`WidgetsSaveBox` 1) for a one-line box whose text is stored: a Save button inside it, an orange edge until it is stored, `Saved` after, and unsaved text kept for the key it was typed for. Not for a search box or a dialog with its own button | v1.151.0 | a host's one-line edit box that stores on focus loss, or on Enter with nothing to say so |
| Options | `O.SaveBox(widget, { onSave, stored, add, draftKey })` (`OptionsSaveBox` 1) on an AceGUI EditBox a page makes itself; a `dialogControl = "EditBox"` row has it already. `O.DropSaveDrafts()` where the profile is changed, copied or reset | v1.151.0 | a page's own box with a hand-made Save or OK button |
| Options | `saveBox = false` on a `dialogControl = "EditBox"` row (`OptionsWidgets` 51) in a draft editor whose own Save stores everything, and nowhere else (options-ui-§36) | v1.151.1 | a plain EditBox made by hand because the row maker drew a save box |
| ForeverDB | `F.DescribeSources(itemOrSources, { reader, mergeObjects, dropTest })` for the rows a source list draws, `F.MergeNamedObjects(rows)`, `F.IsTestSource(name)`, `F.ChanceText(chance)` for every drop chance shown, and `F.Readable()` where a hover asks whether ForeverDB is there without loading it (`ForeverDBSources` 1; from 2, v1.149.0, a merged row pools its parts' samples): the host writes the words for a row whose `named` is false, and a waypoint on a merged row searches all its `ids` | v1.148.0 | a host's own source sort, name lookup, same-name merge, test-name filter or percent format |
| ForeverDB | `seen` and `looted` on `DropsOf`'s rows and on `ItemSources`' creature, object and container rows (`ForeverDB.lua` 12, `ForeverDBCreatures.lua` 5): how many corpses or opens a chance rests on, to mark or discount a thin one; both or neither, and `chance` need not equal `seen / looted` | v1.148.0 | a chance shown as if every one were as well known, or a host read of `seen` or `seenq` |
| ForeverDB | `F.UseIndexStore(store)` (`ForeverDBStore` 1) once at login, before the first `PrepareIndexesStep`, with an account-wide table of the host's SavedVariables: the base's creature and name indexes are read back next session and built only when ForeverDB changed; step until it answers `true`, which now includes the write | v1.148.0 | an index over ForeverDB saved by the host itself, or a rebuild every login |
| ForeverDB | `F.IsToy(itemID)` where a host must tell a toy from the rest of its item class (`ForeverDB.lua` 11): true when ForeverDB's `toy` table lists the item, never nil; whether the player has it stays the client's (`PlayerHasToy`, or LibKa0s-Verdict-1.0's collection part) | v1.141.0 | a host list of toy item ids, or a guess from the item class, which files a toy with lockboxes and junk |
| Callout | The settings `alpha`, `tagScale` and `fade` and their three Look rows (`Callout` 9, `CalloutSettings` 8): the call-out's opacity (10 to 100%), tag line size (20 to 100% of the size) and fade-out duration (0 to 2 seconds, 0 hides at once); each default is the draw before it, so a host adds them to its defaults and gets the rows from `SettingsRows` | v1.142.0 | nothing: the call-out drew at full opacity, a fixed 45% tag and a fixed 0.25 s fade |
| WaypointArrow | The setting `alpha` and its Arrow opacity row (`WaypointArrow` 6, `WaypointArrowSettings` 4): the arrow's and its distance's opacity, 10 to 100%, default 100%, applied through the fader so every fade-in ends at it; a host adds `alpha = 1` and a path | v1.142.0 | a host `SetAlpha` on `arrow:Frame()`, which the arrow's next fade-in overwrites |
| Toast | `d.alpha` and `toast:SetAlpha(a)`, and `d.channel` over `Toast.CHANNELS` (`Toast` 6): every toast's opacity (0.1 to 1, `SetAlpha` from the row, `Refresh` re-reads), and the alert's sound channel (Master, SFX, Dialog), both defaulting to the draw and the channel before them | v1.142.0 | a host `SetAlpha` on `toast:Frame()`, which reaches only the head, and a host's own `PlaySoundFile` to change the channel |
| Feed | `layout.alpha` (`Feed` 6, `FeedModel` 10): the whole feed's opacity, 0.1 to 1, default 1, set on the container on the build and every `Refresh` | v1.142.0 | a host `SetAlpha` on `feed:Frame()`, kept apart from the layout the host snapshots |
| ForeverDB | `F.ItemSourceCounts(id)` for every tab's count and `F.ItemSources(id, { kinds = { "creatures" } })` for the open tab's rows when it is first opened (`ForeverDB.lua` 10): a kind not asked is absent, the counts build no row | v1.138.0 | a whole `ItemSources` call per item show, or counts taken from the built arrays |
| Export | The modal's stepped build (`ExportWindow` 3): nothing to add for a dataset's `get` (an export over `Export.STEP_ROWS`, 1000, or the descriptor's `stepRows`, builds a step a frame while the button reads "Preparing... N% (click to cancel)"; the click, a format or dataset pick and every close cancel it); a dataset whose rows are themselves costly to gather hands `prepare = function(budgetMs, state) return done, data end` instead; `lifecycle` and `debug` in the descriptor pass to the Stepper; and `Export.Job(data, format, opts)` with `job:Step(budgetMs)` / `job:Result()` (`Export` 2) where a host serializes outside the modal | v1.138.0 | a host CSV job and Preparing button (Bank Ledger's `E:CSVJob`, `E.STEP_ROWS`, `startBuild`), a host's own "Preparing..." state around `Export.Window`, or a one-frame `Serialize` over thousands of rows |
| Options | `O.ViewSwitch(nil, O.RefreshAllPanels)` for a profile change, and `O.ViewSwitch` around a unit switch or a host's own section seam, on a page with `keep` (`OptionsTabbed` 5): kept bodies survive it, refreshed and not rebuilt; `opts.keepKey` names the subject where one page edits several, and `O.KeepProbe(ctx, fn)` covers a host tab whose shape no refresher redraws. A first visit draws above the fold and steps the rest with nothing to add | v1.138.0 | a profile change or unit switch that rebuilt every kept tab, and a first visit that drew every row in the click's frame |
| Recipes | `R.StartIndexing({ name, lifecycle, onDone })` where a host warms the recipe index ahead of its first lookup, `stepper:Cancel()` in its standDown, and `R.IndexReady()` before a lookup that must not build in its frame (`Recipes.lua` 3): the build runs a step a frame within the 5 ms step budget; a lookup before then still answers, finishing the build in its frame | v1.138.0 | a one-frame warm through `R.Count()` |
| Stepper | `Stepper.Index:New{ name, sources, build, same, extend, store }` with `Get`, `Step`, `Ready`, `Finish`, `SaveStep`, `Status` and `Reset`, and `Stepper.Index.Slice(ms)` (`StepperIndex` 1): an index over tables another addon owns, rebuilt a budget at a time only when they changed, the old one answering meanwhile | v1.148.0 | a host's own coroutine index builder over a data addon, or an index rebuilt on every open (an index over the addon's own player data stays) |
| Stepper | The load-time notice (`Stepper` 2; from `Stepper` 3, v1.140.1, one end line a host, `Indexing done: ...`, and no start line): a profile setting "Announce load-time indexing in chat", default on, and at `OnEnable` `Stepper.Announce:Host("<Addon>", { print, enabled, label, L, shared })` (`enabled` the setting AND not stood down AND not perf-held AND not test mode; `shared` the `ANNOUNCE_JOBS` the host wished: ForeverDB, creatures, recipes); a host's own load-time stepper passes `announce = "<jobKey>"` and `host = "<Addon>"` (or brackets its job with `Announce:Begin` / `Announce:End`); nothing for the ForeverDB load, the creature indexes or the recipe index, whose seams announce them once across hosts | v1.140.0 | a host's own "indexing..." chat print, or a load-time total timed on a debug-gated clock |
| Options | `fontPreload = "idle"` in the `lib:New` descriptor (`OptionsScroll` 14): the LibSharedMedia font preload runs on `LibKa0s-Stepper-1.0`'s idle queue a few seconds after login, once a session for every host, stepped; without it a page's first show starts the stepped pass | v1.137.0 | a host's own font preload, or a login timer that loads faces |
| Options | `skinPickerWarm = "idle"` in the `lib:New` descriptor (`OptionsSkinPickerQueue` 4), for a host that shows the first-run skin picker: every skin's body face loads on `LibKa0s-Stepper-1.0`'s idle queue a few seconds after login, once a session for every host, stepped, and a picker shown before then starts it; without it the picker's first show loads the faces itself, as before | v1.137.0 | a host's own pre-load of the skin faces, or a login timer that opens or builds the picker early |
| Options | `O.RenderTabbedSchema(ctx, pageKey, afterGroup, pairWith, { keep = true })` (or a host tab's `keep`), `O.ViewSwitch(ctx, fn)` around a host's own rail or section switch, and `O.ForgetTabs(ctx)` (`OptionsTabbed` 4): a tab click keeps the body it leaves and re-shows it on the click back, values refreshed and no widget made; any other `ClearScroll` lets them go | v1.137.0 | a tab or section switch that releases and rebuilds every widget of the tab, or a host cache of built tabs |
| Skin | `Skin:PaintPending(owner[, frame])` (`Skin` 20): a skin change paints only the frames shown now and a hidden one on its next `OnShow`; a host that measures a hidden frame's painted text in `OnLooksChanged`, or a suite that reads a hidden frame's paint, paints it first | v1.137.0 | a host layout pass reading a hidden frame's stale font, or a host repaint of its hidden windows |
| Skin | `S.Header`'s and a placed `S.TitleBar`'s title bounded against the controls on both sides (`SkinPaintTitle` 1, `SkinPaintExtras` 20): one line, a CENTER title centered while it fits and else LEFT with an ellipsis, laid again on a resize and a skin switch; `Skin:RelayTitle(fs[, tail])` after a host changes the title's text, and the fold's mode word keeps its room after it (`WidgetsHeader` 8) | v1.138.0 | a host-laid header title (Character Ledger's `layTitle`, R8-CL1), `SetWordWrap(false)` and a width on a header title, or a title re-anchored after every render |
| Skin | `S.Font(fs, "title")`: the title role's face and size without its color, recorded so a skin switch moves it (`SkinPaintExtras` 20, `SkinEUI` 6); the fold's mode word wears it under a skin owner (`WidgetsHeader` 8) | v1.138.0 | a title-sized word painted with a bare `S.Font` (the body face; Drop Watcher's folded mode word), or a string that copies a title's font once and keeps it through a skin switch |
| Core | `MakeResizable(frame, { isLocked = fn })` (or in `W.Footer`'s `opts.resize`), with `grip:Sync()` or `Core.SyncResizeGrips(owner)` from the lock's reaction: a locked window hides its resize grip and refuses a press; `W.Fold` keeps it hidden on expand and `W.Footer` closes its corner | v1.135.0 | host `SetShown` writers on the grip, a `gripShown` that mirrors the lock, a `canResize` used as the only lock |
| Core | A host `skin` table with `skinBands` in `ApplySkin` | v1.108.0 | a host repaint of a window's bands |
| Options | `O.IconChooser`, its lease and its stored pick | v1.123.0 | a host icon row and its browser wiring |
| Options | `O.TextRow(ctx, text, { gapBelow = true })` | v1.129.0 | a host spacer under a note that sits on a host-drawn control |
| Options | A row's `tooltip` (or `desc`) may be a function answering a string, evaluated on each hover under `pcall` | v1.129.0 | a tooltip string rebuilt on every refresh |
| Options | `lib.CreateMediaPicker(kind [, opts])` | v1.129.0 | a read of the private `__createLazyMedia` |
| Options | `O.SkinNoticeArm(spec, store, opts)`, the skin notice's combat retry | v1.129.0 | a host `NOTICE_RETRY` timer |
| Options | A group composer's `needs = { label, where }`: the options-ui-§21 dependent tail on every row it emits | v1.130.0 | a `tooltips` entry that restates the canonical words plus "Needs ...", or a patch of the returned rows |
| Options | `O.PageHeader{ layout = "Flow" }`: the band's AceGUI container, the builder's third argument | v1.130.0 | a hand-parented, hand-sized, hand-released `SimpleGroup` in the band frame |
| Options | `O.RefuseInCombat(kind, subject[, subject2])`: the combat refusal on a settings-page confirmation's press and `OnAccept` | v1.130.0 | an `InCombatLockdown()` check in a popup's `OnAccept` with the host's own combat sentence |
| Options | `O.Section(ctx, label, { parent = container })`: a heading drawn into a bespoke editor's own container | v1.130.0 | a host-built `Heading` copying `SECTION_HEADING_H` and the label font |
| Options | the flow engine reports a no-subgroup row after a subsection (options-ui-§7) | v1.130.0 | a row with no `subgroup` drawn under an earlier subsection's heading |
| Slash | The descriptor's `isPerfHeld`: the perf-hold refusal, with the disabled line winning | v1.129.0 | a host refusal line per verb during a perf run |
| Sim | `d.panel.onShown(shown)`, and `d.panel.close = false` for a pinned step panel | v1.129.0 | a host overwrite of `ShowPanel`, or a host close mark and `UISpecialFrames` patch |
| Callout | `Show(what, { tag })`, `Countdown{ tag }`: a test or simulated call-out's mode tag under the word (preview-mode) | v1.130.0 | a custom entry `{ text = word .. " · " .. tag }` that gives up the stock key's voice line |
| WaypointArrow | `WA.TomTomLoaded()` (by folder name), `WA.AddTomTomWaypoint(spec, from)`, `WA.Resolve(choice, tomtomLoaded, arrowAvailable)` over `WA.PROVIDERS` (auto, tomtom, arrow, chat), `WA.ProviderRow(opts)` / `ProviderValues` / `ProviderLabel`, `WA.SetLine(spec, providerLabel[, fmt])` and `WA.MigrateProvider(old, map)` with `WA.PROVIDER_MIGRATIONS` (`WaypointArrowProvider` 1) | v1.138.0 | a host `Compat.TomTom()` / `TomTomLoaded` / `AddTomTomWaypoint`, a host `Resolve` over its own provider list, a host "Waypoint set: ..." line (Character Ledger, Trade Craft, Search Master) |
| WaypointArrow | `d.sampleStrip`: the sample's own TestStrip while `ShowSample` is up, hidden by `HideSample` and `Suspend` | v1.130.0 | a host `TestStrip` on `arrow:Frame()` shown beside `ShowSample` and hidden by hand in its stand-down |
| Sim | `d.panel.close = "session"`: the step panel pinned only while a session runs, its close mark and Escape back once idle | v1.130.0 | a host that hides the panel's `closeButton` and edits `UISpecialFrames` around its start and stop |
| Sim | `SampleYou(client)` and `SampleYouAs(client, classFile, spec)`: the sample "you" (name and realm), with the player's real class and spec, swapped at the display edge and never in a self-detection key | v1.132.0 | a host read of `UnitName("player")` / `GetRealmName()` in test or sim data |
| ForeverDB | The creature lookups (`ForeverDBCreatures.lua`): `DropsOf`, `SkinsInto`, `VendorItems`, `QuestsOf`, `SearchNPCs`, `SearchQuests`, `Services`, `Rare`, `Money`, `ItemPrice`, `Trains`, `QuestInfo`, with the index builds stepped by `PrepareIndexesStep(budgetMs)` once a frame after the first lookup loaded ForeverDB (and again after `LoadFull()`), or `PrepareIndexes()` called out of combat before the first hover, and `IndexStatus()` in the diagnostics | v1.136.0 | a host scan of `drop`, `skin`, `vend`, `qg`, `qe` or `qx` by creature, or any host read of `ForeverDB` itself |
| DebugLog | The change gate's unchanged-pass suffix, opt-in by the descriptor's `unchangedSuffix` | v1.129.0 | a host count of skipped passes |
| Skin | `Skin.Escape(token, text, owner)` and the facade's `S.Escape` | v1.129.0 | a host color escape built from a token |
| IconBrowser | `req.fileIdOnly` on `Open`, and `spec.onPickerOpen` / `spec.onPickerClose` | v1.129.0 | a second browser for a FileDataID-only opener, or a `HookScript` on the pooled swatch |
| testkit | `Kit.run{ afterSuite = fn }` (revision 71), and `M.__hooks()` / `M.__fireHooks(...)` for one-way hooks (revision 72) | v1.128.0, v1.129.0 | a host's end-of-suite teardown, and a hand-written fire per hook |
| testkit | `Kit.installSecretValue(env)` on the mock table, `Kit.installSecretType(env)`, and the simulator published by `Kit.expose` (revision 73) | v1.130.0 | a `mocks.issecretvalue` nil dance, a hand-written `type` shadow on the mock, and `secret = Kit.secret` threaded through the runner |
| testkit | `Kit.assertNoRealName(M, fn)` and `Kit.guardRealName(M)`: a sentinel behind the player's name readers, red when it reaches a fixture's rendered text or chat (revision 75) | v1.132.0 | nothing: the mock's own stand-in name ("Testchar") is one no assertion flags |

### History: the per-release sections this page carried before v1.129.0

The three sections below are kept verbatim. The page was written per release until v1.129.0, and
the last pass was v1.78.0; the index above replaced that layer. Their "do not hand-roll" rules still
bind, but the version files they link are the documents current when each was written, not the
live ones. Read the live document from the index.

#### History: new since v1.78.0 — the Skin major and the media pickers

Two surfaces reached every addon after this page's last pass, and the checklist above does not walk
them. Each major's document under `docs/api/` is the contract; the table in `docs/releasing.md` shows
where each host wires it.

**`LibKa0s-Skin-1.0`.** `core/SkinSetup.lua` registers the addon with `Skin:RegisterOwner` and keeps
the view `Skin:For(owner)` answers as `NS.Skin`, with a degraded view for a missing library, held to
the live one by `Kit.assertSurfaceParity`. Read every color, font and texture through `NS.Skin`
(`Color`, `Token`, `Resolve`) and repaint from `OnLooksChanged`, so no hand-typed color survives on a
surface the skin owns. The settings side is the library's: `O.AppearanceTab` is the Skin tab, and
`O.SkinPicker` with `O.SkinVerb` is the first-run picker and the `/<slash> skin` verb. The owner's
write seam takes all four arguments: source, skin, ignore and media.

**The `Ka0sMedia_*` pickers (OptionsMedia, v1.83.0).** `Ka0sMedia_Font`, `Ka0sMedia_Statusbar`,
`Ka0sMedia_Border`, `Ka0sMedia_Background` and `Ka0sMedia_Sound` are AceGUI types that preview their
rows. They need neither AceGUI-3.0-SharedMediaWidgets nor LibSharedMedia. Nothing is owed: a
`dialogControl` naming an `LSM30_*` type draws the matching picker whether or not that type is
registered. A row may name `Ka0sMedia_*` directly, and a composer-built row needs no change. A page
that calls `AceGUI:Create("LSM30_*")` itself asks `lib.__MediaWidgetType(kind)` instead.

#### History: new at v1.75.0 — two new majors, three promotions, and what must no longer be hand-rolled

v1.75.0 adds `LibKa0s-Glow-1.0` and `LibKa0s-Sim-1.0`, promotes `W.SearchBox`, `W.TestStrip` and
`Item.BonusIDsFromLink` out of the hosts that each wrote their own, and ships test kit revision 41.
Adopting the two new majors is required of no addon; the named adopters adopt in this run. What
binds every host from this release on is the list of things it must not keep a private copy of.

**Wire it at the re-vendor, in one commit.** The kit (revision 41), the library folder, the
`LibKa0s icons:` line directly under the `CLAUDE.md` provenance line, and
`lua tools/prune-icons.lua <Addon>` run from the LibKa0s checkout. Declare every icon the library
draws for you (`close`, and `copy, clear` if you wire the debug console) and every icon you pass it
(`info` for a test strip, the mark you hand a search box, the check mark you hand a simulator's
panel). A pruned icon resolves to a path and draws blank; no gate catches the omission. Delete any
`O.__releaseChrome` mirror from your Options degradation stub, and add the new members to every
stub you pin with `Kit.assertSurfaceParity` (Widgets: `SearchBox`, `TestStrip`, `TEST_STRIP`; Item:
`BonusIDsFromLink`).

**Do not hand-roll these any more:**

- **A glow mapping.** Once v1.75.0 is vendored, a host START/STOP table over LibCustomGlow-1.0 (a
  style name mapped to `ButtonGlow_Start`, `PixelGlow_Start` and the rest, with the knob arguments
  laid out positionally) is a fork of `Glow.Start` and `Glow.Stop`. Route it through a
  `core/GlowSetup.lua` seam published as `NS.GlowLib`, and keep the gates (whether to glow, the
  burst, the triggers, stop-before-start) in the host. Keep vendoring LibCustomGlow-1.0 yourself:
  Glow resolves it at call time and never carries it.
  [`api/Glow/version-1-docs.md`](api/Glow/version-1-docs.md).
- **A simulator.** A new in-client simulator **must** build on `LibKa0s-Sim-1.0`: the Compat answer
  seam, the session with its two-phase stop, the step machine, the typed `sim` verbs and the docked
  step panel. Hosts own only what the host contract (H1-H10) gives them: the scenarios, the
  providers, `deliver`, the refusals and the marker. Host fields go on the host's own table (such
  as `NS.SimHost`), never on the library instance. Copy the reference degradation stub from
  [`tests/test_sim_stub.lua`](../tests/test_sim_stub.lua), pin it with its parity case, and
  assert `seam:Unwrapped()` is empty after load.
  [`api/Sim/version-2.3.5-docs.md`](api/Sim/version-2.3.5-docs.md), *Adopting it*.
- **A flat search box.** `W.SearchBox(parent, width, opts)` replaces a hand-built filter-bar
  `EditBox`: the dropdown's skin, the hint while empty and the gold focus line. Extend it with
  `HookScript`, never `SetScript` on the scripts the constructor set.
- **A test-mode strip.** `W.TestStrip(parent, opts)` replaces a hand-built amber band. Its text is
  your localized line, its mark is your own resolved `info` art, and the anchors and the gaps around
  it are your layout. Pass `kind = "sim"` for the cyan strip that marks a simulation; anything else
  is the amber test-mode strip, and `strip.kind` says which.
  [`api/Widgets/version-14.1.4.3.2-docs.md`](api/Widgets/version-14.1.4.3.2-docs.md).
- **A bonus-id walk.** `Item.BonusIDsFromLink(link)` replaces the itemString split a Wowhead link
  builder writes; if you carry a library-absent Item stub, give it the same walk.
  [`api/Item/version-3-docs.md`](api/Item/version-3-docs.md).

**The step panel is not a public widget.** It is library-internal to `LibKa0s-Sim-1.0`, a deliberate
duplicate of Perf's panel, and a host reaches it only through `ShowPanel`, `HidePanel` and
`PanelRows()`. Do not build a panel of your own on its internals.

#### History: new at v1.24.0 — the settings-revamp surfaces, and nobody has adopted them yet

Five majors moved together for the Ka0s settings revamp, and everything below has **zero consumers**
as of the release. That means every one of them is a first-contact surface: if it does not fit, that
is a library gap on contact rather than a thing to work around in a setup file.

- **The schema composers** (`OptionsCompose.lua`, new at minor 1). `H.ColorPair`, `H.FontGroup`,
  `H.BorderGroup`, `H.BarGroup` and `H.MasterControls` each expand one declaration into the canonical
  block of ordinary schema rows (`options-ui-§15`, `§16`, `§17`). They are **pure functions** — no
  widget, no AceGUI, no state, and nothing you hand in is written to — so what comes out splices into
  your existing schema and every seam you already have keeps working. **Pass `keys` and `defaults` to
  preserve your stored paths and stored values**: the composer must not change what is stored, and a
  silently renamed path orphans a player's setting.
- **The class-color resolver** (`Core` minor 7). `LibKa0s.ClassColor(unit)` and
  `LibKa0s.ResolveColor(stored, on, unit)`. **Delete your private copy** — three existed and two of
  them read a different API — unless it is a *darkened background palette*, which is a different set
  of hues rather than the class color times a constant, and stays. `nil` is an answer: an NPC or an
  unresolvable unit falls through to the stored swatch, never to a substitute hue. Which unit you
  pass is the unit the surface **describes**, never the unit whose settings table you read the value
  out of.
- **The reorder row box** (`Widgets` minor 9). `ReorderList` now draws each row's bounded box, with
  the values published as `W.ROW_BOX`, and `handleSize`'s default moves 24 → 30. **This changes how
  your list looks the moment you re-vendor**, so a host that draws a fill of its own must delete it
  in the same commit or the two will stack.
- **The mandatory tab strip** (`OptionsWidgets` minor 13). `RenderTabbedSchema` no longer falls back
  to `RenderSchema` for a one-group page — it draws a one-tab strip. Every one of your schema rows
  must carry a `group`, or the page is reported by name and rendered untabbed.
- **Three new row fields**: `subgroup` (a heading inside a tab), `wide` (full width, alone — which
  `solo` does **not** do), `startsLine` (flush before this row, so a declared pair cannot be split).
- **Two new chrome members**: `H.PageHeader` (a host-drawn block in the banner's band, for controls
  that apply to every tab) and `H.SubTabStrip` (a secondary strip inside the scroll).

The full contracts are in [`api/Options/version-14.13.1.3-docs.md`](api/Options/version-14.13.1.3-docs.md),
[`api/Core/version-7-docs.md`](api/Core/version-7-docs.md) and
[`api/Widgets/version-9-docs.md`](api/Widgets/version-9-docs.md). Read those rather than this summary.

### Thinly-consumed surfaces — how many hosts stand behind each, and what is still unsettled

**The counts in this section are history, not a live claim.** They were measured at v1.67.0, and
the zero-consumer figures at v1.75.0, and nothing has re-stamped them since. The live census is
[`api/CONSUMERS.md`](api/CONSUMERS.md), re-run after a release that adds a surface (LibKa0s#129
re-runs it over the twenty-one roster addons). Read a count here as the state on that date and the
census for today. What each entry says about a contract's shape still holds.

A gap is a contract that cannot express what a host needs. These are the opposite failure: contracts
that **can** express what one or two hosts needed, because one or two hosts are all that have ever
used them. Every surface v1.2.0 added was driven by BankLedger. `-1.0` is frozen additive-only, so
there is no deprecation available inside it — an assumption baked in here can be worked around later
but never renamed. Every entry below carries its consumer count **as of v1.67.0**, measured across
all eleven hosts by the census in [`api/CONSUMERS.md`](api/CONSUMERS.md), so that the next drift
shows up as a wrong number rather than as a heading nobody re-reads. The counts were stamped v1.5.0
until v1.66.0, and four of the seven had drifted by then. None of the seven moved between v1.66.0
and v1.67.0. If you are about to become the second host on a
one-consumer surface — or the first on a zero-consumer one — treat a misfit as a library gap on
first contact.

**The zero-consumer set is in the census, not here.** At v1.75.0, 123 of 492 public exports have no
host consumer (108 of 422 at v1.71.0: the new Sim major adds sixteen, and Media's `lib.ICONS` leaves
the set now that Quick Comms reads it), and none of them has a host duplicate or an unsettled contract behind it. At v1.66.0
there were 106, and the eight host duplicates and two suspect shapes among them were cleared by the
issues that census filed: `Core.MakeResizable` (its lock gate is Core 10, LibKa0s#41) and
`Core.SECRET` now have three hosts each; Slash's `SplitVerb` has three, `FindCommand` and
`CommandRows` two, and `ProfileNames` one; `O.PADDING_X` has one; every host passes the Options
descriptor's `addonName` (LibKa0s#42); and KickCD deleted its copies of `lib.LAYOUT`'s internal
header keys rather than re-reading them (KickCD#36). Five are deliberate host copies with the reason
recorded beside them. Each of the rest carries a "no consumer as of vX, kept because ..." line
in its major's live document, stamped with the census that first recorded it. If you are about to hand-roll something, look there first.

- **`applySkin` (DebugLog minor 4) — two consumers: BankLedger, LootHistory**
  (`BankLedger@f8a4a76c:core/DebugLogSetup.lua:142`, `LootHistory@4ab3dbb9:core/DebugLogSetup.lua:159`). The
  count has not moved since v1.5.0. The contract is that you are handed a **fully built** frame with
  `frame.title` and `frame.divider` already assigned. That it tolerates a missing divider is an
  accident of BankLedger's helper, not a promise. If your chrome helper needs anything else on the
  frame, say so rather than reaching for a global. The second-host instruction has already been
  **discharged**: LootHistory *was* the second host, and it asserted the derived title-bar offsets
  rather than assuming them, which turned this from one host's arrangement into a contract. The
  same function name on `Widgets.CopyWindow`'s descriptor is a separate contract with three
  consumers (BankLedger, LootHistory and MultiMeters, each from its export window). Do not count the
  two together.
- **`makeCloseButton` (DebugLog minor 4) — zero consumers.** It shipped in the same minor as
  `applySkin` and for the same hosts, and it has had a different history. Both hosts that once
  passed it **dropped it deliberately**, because the console and the copy window are the library's
  windows and wear the library's close. The reasoning is written where the key used to be
  (`BankLedger@f8a4a76c:core/DebugLogSetup.lua:146-151`, `LootHistory@4ab3dbb9:core/DebugLogSetup.lua:163-169`).
  Its forward onto `CopyWindow`'s matching field (Widgets minor 7) has no consumer either. The
  override path is still live code in a frozen major and is exercised by the library's own suite.
  Its *shape*, though, is pinned only by the library's assumptions about what a host would want. If
  yours is the host with a close control different in kind, you are the first one, and a misfit is
  a library gap on contact.
- **`skin` (DebugLog) — ZERO consumers**, the same state as `makeCloseButton`, reached the same way.
  `DebugLog.lua`'s `lib.New` reads `field(d.skin, "table", core.SKIN)`, so a host that passes nothing gets
  Core's table, and every host passes nothing. The 2026-08-02 audit recorded this as one consumer on
  the strength of a grep that matched a file-local in BankLedger's session window (on 2026-10-02
  `BankLedger@cb234238:modules/SessionWindow.lua:484`). That local is
  `local skin = (NS.Browser and NS.Browser.SKIN) or …`, which reads BankLedger's *own* skin table,
  not the library's descriptor field. The census found the same trap a second time: MultiMeters'
  `skin = L["Ka0s skin"]` is a locale key. A grep for a bare key name finds locals. Only reading the
  descriptor tells you who passes one.
- **`sliderCommit` (OptionsWidgets minor 4) — one consumer: ConsumableMaster**, at
  `ConsumableMaster@aaabf349:settings/OptionsSetup.lua:271`. The surface exists so the Macro Bar page keeps
  its live drag.
- **`pairWith` (OptionsWidgets) — one consumer: AuraMaster**. The consumer has changed.
  `AuraMaster@9f679b5d:settings/Filters.lua:751` and `AuraMaster@9f679b5d:settings/Layout.lua:636` declare
  pairs, which `AuraMaster@cca6a88c:settings/OptionsSetup.lua:521` routes into `RenderTabbedSchema`.
  PrettyChat, the consumer this entry named at v1.5.0, now draws its General page through
  `RenderTabbedSchema` with `nil` in that argument (`PrettyChat@7acf9c03:settings/Panel.lua:141`). The
  surface has had exactly one host at every count, so the second host is still the one that turns
  it into a contract.
- **The Slash `format` hook (Slash minor 5) — six consumers: AuraMaster, BankLedger,
  ConsumableMaster, LootHistory, MultiMeters, PrettyChat.** The precedence over `colorDecode` was
  unexercised at v1.5.0. It is exercised now. The hosts that pass the color codecs to Slash are
  AuraMaster and ConsumableMaster, and **both also pass `format`**, so the old claim that the two
  sets were disjoint is out of date. Both `format` hooks decode a color row themselves before
  delegating to `lib.FormatValue` (`ConsumableMaster@a13229f6:settings/Slash.lua:519-521`,
  `AuraMaster@9f679b5d:settings/Slash.lua:510`). That is the shape the documented ordering expects, and
  `tests/test_slash.lua` ("the format hook takes precedence over the color codec") pins it.
  AbsorbTracker and KickCD, the other two former codec hosts, no longer pass a codec to Slash at
  all. `lib.FormatValue` reads their named-key colors directly. If a host passes both and the
  output surprises it, that is a finding about the ordering, not about the host.
- **The numeric-enum dropdown (OptionsWidgets minor 5) — three consumers: AuraMaster, BankLedger,
  LootHistory** (`AuraMaster@9f679b5d:settings/Layout.lua:337-339`,
  `BankLedger@f8a4a76c:settings/Schema.lua:53,127`, `LootHistory@4ab3dbb9:settings/Schema.lua:279,393`). The
  route is **inferred** from a `values` list on a `type="number"` row (the number arm of
  `O.RenderField`, in `LibKa0s/OptionsWidgets.lua`), not opted into. Any number row that grows a
  `values` key silently reclassifies from slider to dropdown, with no code change and no test that
  would see it. That warning stands. What has changed is that the inference is now exercised by a
  host. BankLedger and LootHistory spell a `widget = "Dropdown"` key beside `values`, which the
  library does not read. AuraMaster's parent-container row carries `values` and **no** widget key,
  so it is the first host to reach the route the way an unsuspecting number row would.

The fourth v1.2.0 addition, `CreatePanel` stamping `OnCommit`/`OnRefresh`/`OnDefault`, is **not** in
this list, for the opposite reason: it is not opt-in, so every consumer gained it at once, and all
eleven take Options. It is guarded in the library's own suite and in eight of the eleven hosts'
suites. AuraMaster, PartyFrameEnhanced and WhatGroup name none of the three callbacks anywhere
under `tests/`. Know that before you assume a change to that stamp would be caught across the whole
fleet.
