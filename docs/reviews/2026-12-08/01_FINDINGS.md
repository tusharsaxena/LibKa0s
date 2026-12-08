# Review findings — LibKa0s v1.128.0, whole repository (branch `feat/2026-12-08-collection-sweep`)

**Verdict: minor issues.** No Critical or High finding. Every gate is green on both clients. The three
Medium findings are about process and the record, not about shipped behavior. One of them follows the
owner's direction given today: an adoption decline is collated in a document, not filed as an issue.
The eight Low findings include one proven contract hole (`Recipes`' read-only empty list) and a few
latent design and evidence gaps.

**Resolved scope:** `all`: the whole repository at HEAD `e61a8c7c` (tag `v1.128.0`, clean tree). That
covers the shipped payload `LibKa0s/` (110 tracked `.lua` files, 66,424 lines), the authored kit
`testkit/` (15,706 lines), `tests/` (104,288 lines) and `tools/`, plus the live documents: `README.md`,
`CLAUDE.md`, `DEPENDENCIES.md`, `CHANGELOG.md`'s current entry, `docs/releasing.md`, the adoption pages,
`docs/api/CONSUMERS.md` and the generated records. These were read as evidence and not reviewed:
`docs/audits/`, `docs/reviews/`, `docs/automated-tests/<run>/`, `docs/adoption/`, `docs/superpowers/`,
`docs/seed-research/` and the superseded per-version API documents. Reading went deepest on what no
earlier review has covered: `LibKa0s-Feed-1.0` (six files, v1.121.0–v1.128.0), `LibKa0s-Recipes-1.0`,
ForeverDB minor 5, kit revisions 66–71 and the v1.124.1 secret-reader hotfix. The rest of the payload
was covered by pattern sweeps (events, globals, hooks, strata, deprecated APIs, `OnUpdate` drivers,
secret readers) plus spot reads.

Profile: `profile=wow kind=library` (`dev-copilot-profile`, reason `name:LibKa0s`). Standards
cross-check: v2.127.0 (2026-12-07), read from the sibling checkout `../WowAddonStandards` at
`969d90b`. It is clean, and that hash equals `git ls-remote origin refs/heads/master`.

## Measurement run (2026-12-08, HEAD `e61a8c7c`, from the repo root)

| Suite | Result | Command |
|---|---|---|
| luacheck | **pass**: 0 warnings / 0 errors in 457 files (scope: everything but `tests/_kit/`, per `.luacheckrc` `exclude_files`) | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` |
| Headless suite, Retail | **pass**: 5993 passed, 0 failed, 4 skipped, 5997 total, exit 0 | `~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua` |
| Headless suite, WoW Forever | **pass**: 5993 / 0 / 4, 5997 total, exit 0 | `KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua` |
| Test-case inventory | **pass**: fresh `--list` to scratch, **0 diff lines** against the committed `docs/test-cases.md` (CR-stripped) | `~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua --list > <scratch>` |
| Seed contract (green-gate line 3) | **pass**: 64 passed, both default and `KA0S_KIT_CLIENT=forever` | `timeout 600 python3 -m pytest -q tools/seeds` (twice) |
| Offline perf runner | **not applicable**: the repo has no `tests/perf.lua` (RESULTS.md records `perf` as a permanent skip) | — |
| Complexity (sighted, kit revision 71) | **pass**: 0 warnings, max CCN 15, 19429 functions, 137912 NLOC, avg CCN 2.2. No blind or crashed file reported | `~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle` |
| `make test` | **not applicable**: no root `Makefile` | — |
| Vendor sync, kit | **pass**: `diff -r testkit tests/_kit` is empty | as shown |
| Cross-addon roster | 21 addons, derived from `WowAddonStandards/standards/ADDONS.md`'s *In-scope addons* table | the overlay's `set --` derivation |
| Provenance tags | **split, sweep in flight**: 19 consumers at v1.124.1, TradeCraft at v1.127.0, LootHistory at v1.128.0 | `grep -oE 'Bundles \[LibKa0s\]…' <A>/CLAUDE.md` |
| Library rows at `v1.128.0` | 30 majors (`tests/majors.lua`); kit revision 71; 6393 payload files (189 outside `media/icons` and `media/sounds`) | the overlay's baseline table commands |
| Class 1, slash tokens | **clean**: 40 roots, no duplicate, no raw `SLASH_*` in any TOC load list | the two-pass loop |
| Class 2, vendored minors | **2 lines**. Nineteen copies agree at v1.124.1. LootHistory and TradeCraft agree on every MAJOR minor (`Feed:5 ForeverDB:5 Recipes:1 …`) | the minors loop |
| Class 3, payload bytes | **clean against tags**. Every non-media difference follows the tag split. Each consumer is byte-identical (CR-normalized, media carve-out excluded) to the tag its provenance line names: AbsorbTracker = v1.124.1, TradeCraft = v1.127.0, LootHistory = v1.128.0. Reference addon: AbsorbTracker | `diff -rq --strip-trailing-cr <tag archive>/LibKa0s <A>/libs/LibKa0s` |
| Class 4, `## Interface:` | **clean**: one Retail value (120105) and one Forever value (16001) | the Interface loop |

The class 2 split is worth reading once, because it is the "same MAJOR minor, different bytes" case.
LootHistory and TradeCraft both ship Feed shell minor 5, but `FeedRow.lua` and `FeedModel.lua` differ:
per-file `ROW_MINOR` is 7 against 6, and `MODEL_MINOR` is 8 against 7. The hazard stays **latent**,
because each secondary guards on its own per-file minor and re-runs only when that minor is higher
(`lib.__rowMinor >= ROW_MINOR and lib.__rowShellMinor == lib.MINOR`, `LibKa0s/FeedRow.lua:97`), so the
higher copy wins whatever the load order. This is a measured non-finding.

**Committed artifacts against today's run.** The newest bundle is `docs/automated-tests/20261207-143532/`
(`f97e3704`, two commits behind HEAD; the two commits are the release record and the merge). It records
lint 0/0 in 457 files, tests 5993/4/5997, complexity 0 warnings over 19429 functions and 15 band files.
Today's run matches every figure. The band census (`git ls-files '*.lua' | grep -vE '^tests/_kit/' |
tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000 && $1<=1500' | wc -l`, scope: authored Lua
including `tests/`, excluding the vendored kit copy) prints **15**, and the same command over `$1>1500`
prints **0**. `docs/test-cases.md` is current. RESULTS.md's watch list and `CLAUDE.md`'s band census
are **not** current. See F-002.

## Medium

### F-001 `[docs]` `[process]` The adoption brief files every decline as a GitHub issue, and no document collates the declines

- **Where:** `docs/adoption-prompt.md:479`: "12. **Record every decision as a GitHub issue on the host
  addon's repo as you go**", with `:482`: "`state:will-not-do` for a decline (closed)".
  `docs/adoption-prompt.md:317` sends the next adopter to "GitHub issues for the declines — the closed
  `state:will-not-do` ones". `docs/adoption-report.md:126-128` makes the report's decline check a
  `gh issue list --state closed --label "state:will-not-do"` per host.
- **Problem:** today the owner directed that an adoption decline is not filed as an issue. Instead,
  every decline is collated in one document the owner can review later. The library's two adoption
  pages do the opposite. The brief mandates one issue per decision, declines included, and the report
  reads declines back out of closed issues in each host repo. The collection's declines are therefore
  spread across closed issues in about ten repos, plus prose summaries in the brief's own table
  (`docs/adoption-prompt.md:360-365`, "Perf declined"). No single place lists them.
- **Impact:** the next adoption run follows the brief and keeps filing declines as issues, against the
  direction. Reviewing all declines also takes a `gh` query per repo instead of reading one page.
- **Reachability:** every agent or maintainer who runs an adoption or an adoption report from these two
  pages, on every adoption.
- **Standards note:** this needs no deviation. `documentation-§3` (WowAddonStandards
  `standards/standards/documentation.md:209-214`) says a decision **MAY** be reasoned in a GitHub issue
  or a bundle. The rule with teeth is that a *ratified deviation* still needs its row in the host's
  `## Documented deviations`, and a collated decline list does not replace that row.

### F-002 `[design]` `[docs]` Five fired re-check triggers on band files are unruled, and the register and watch list that track them are stale

- **Where and what fired** (LOC from `wc -l` today):
  - `LibKa0s/Skin.lua`, **1121** at minor 18. Its trigger is "1100 lines", in the
    `## Documented deviations` row `FX-LK-SIZE` (`CLAUDE.md:80`). That row's own re-check clause reads
    "Any of the three reaches its trigger, and then that file peels on its named seam **in the change
    that reaches it**". The trigger fired on 2026-11-08 at `b1702bb9` (W1-LK-01, 1098 -> 1121), and no
    peel followed. The row still quotes "1098 at minor 17". The census entry (`CLAUDE.md:285`) records
    that the trigger fired and leaves it "the lead's and the owner's call", a month on.
  - `LibKa0s/IconBrowser.lua`, **1205** at minor 3. Its trigger is "1100 lines, or the next
    IconBrowser minor" (RESULTS.md:307). Both halves fired on 2026-12-02 and remain unruled.
  - `tests/test_media.lua`, **1117**. Its trigger is "1100 lines" (RESULTS.md:318). It fired, and the
    file is a suite, so the peel needs no release.
  - `tests/test_feed_style.lua`, **1294**. Its trigger is "1300 lines, or the next Feed minor's cases"
    (RESULTS.md:317, `CLAUDE.md:300`). The case half fired at v1.126.0 and again at v1.128.0 (`9157ac70`
    added 81 lines of cases for FeedModel minor 8 and FeedRow minor 7). The census still says
    "(1213, measured 2026-12-03 …)".
  - `LibKa0s/ForeverDB.lua`, **1120**. The minor half of "1200 lines, or the next ForeverDB minor"
    fired at minor 5 (`CLAUDE.md:297`, RESULTS.md:306).
- **Also stale:** RESULTS.md:313 (`Sim.lua`) and :319 (`test_verdict_kernel.lua`) both say "not yet in
  `CLAUDE.md`'s band census", but `CLAUDE.md:298` and `:299` have carried both entries since
  2026-12-02. That Disposition column is the one authored cell in the file.
- **Problem:** the register's whole purpose is "a reader can tell whether [the trigger] has already
  fired" (`documentation-§3`). Here a fired trigger reads as a sentence in a long paragraph, while a
  ratified row still promises a peel that the change which fired it did not make. Each release since
  v1.124.0 has added a fired trigger and no ruling.
- **Impact:** the band now holds 15 files. Four of the payload files are 1100–1400 lines, and three
  more are one maker or one member away from their own triggers (`OptionsSkinPicker.lua` 1399/1400,
  `OptionsIdList.lua` 1339/1350, `SkinPaint.lua` 1048/1050). Every peel is a release plus a re-vendor
  into 21 consumers (`CLAUDE.md`, *A peel here is a release*), so a backlog left to grow comes due as
  several releases at once.
- **Reachability:** maintainers and agents planning a release. No player-visible effect. A
  maintainability hazard, so Medium.

### F-003 `[docs]` `CLAUDE.md` has become a 114 KB append-only measurement log, loaded into every session

- **Where:** `CLAUDE.md` is 614 lines and **114,083 bytes** (`wc -lc CLAUDE.md`). Line 267 alone is
  **12,088 characters** (the `awk` longest-line probe), and it is one paragraph of dated re-measurements
  ("Re-measured 2026-11-04 … Re-measured 2026-11-05 … Re-measured 2026-12-02 …"). The
  `### Files over the 1500-line cap` section runs from `:108` to `:560`. The neighbors are the same
  shape: `docs/releasing.md` is 243,493 bytes and `CHANGELOG.md` 1,365,696 bytes.
- **Problem:** this file is the repo's engineering context (`library-stack-§7`'s substitute for the
  addon `CLAUDE.md` stub), and the agent harness loads it whole at the start of every session. More
  than half of it is history: superseded measurements that the frozen bundles and the git history
  already hold. Current state gets lost in it. The stale numbers in F-002 sit inside these paragraphs,
  next to newer ones that contradict them.
- **Impact:** every session pays roughly 30k tokens before any work starts, and a reader cannot find
  the current figure for a band file without parsing a 12k-character line. That is exactly why F-002's
  fired triggers went unnoticed.
- **Reachability:** every maintainer or agent session opened in this repository.

## Low

### F-004 `[docs]` The README's standards pointer is two versions behind, and v1.128.0 was cut with it already stale

- **Where:** `README.md:3`: "…WowAddonStandards)**, v2.125.0,". The live standard is v2.127.0
  (`head -1 ../WowAddonStandards/standards/STANDARDS.md`: "(v2.127.0, 2026-12-07)").
- **Problem:** `docs/releasing.md` step 7 (`:128-137`) requires the pointer to match the sibling at
  every release. v2.126.0 landed on master at 2026-12-04 12:02 (`a390e6c`). v1.128.0's tree (`f97e3704`)
  was committed at 2026-12-07 14:23 and still reads v2.125.0 (`git show v1.128.0:README.md`), so step 7
  was skipped or compared against a stale sibling. v2.127.0 then landed at 22:56 the same day.
- **Reachability:** a comment-class defect, with no runtime effect. It misleads readers and the next
  audit about which rules the library was checked against.

### F-005 `[docs]` The consumer census is 19 releases old

- **Where:** `docs/api/CONSUMERS.md:3`: "**Stamped v1.109.0** … re-measured 2026-11-21 across the
  nineteen addons". The roster is 21 addons today, and the library is at v1.128.0.
- **Problem:** the documentation map (`CLAUDE.md:577`) says the census is "re-run with the tool it names
  after a release that adds a surface". Releases v1.110.0–v1.128.0 added the Verdict, Feed and Recipes
  majors and many members. These are carried as hand-written notes ("v1.127.0, not in the census",
  `:125`), not measured rows.
- **Impact:** the census's zero-consumer verdicts, which feed removal and deprecation calls, describe a
  surface that no longer exists.
- **Reachability:** maintainers making a removal or narrowing decision. No runtime effect.

### F-006 `[correctness]` Recipes' shared empty list is not read-only: `table.insert` and `rawset` write straight through it

- **Where:** `LibKa0s/Recipes.lua:52-55` (`local EMPTY = setmetatable({}, { __newindex = function()
  error(…) end, __metatable = false })`). The rule it implements is stated at `:23-25` ("An empty answer
  is one shared table **whose writes raise**"). The case `tests/test_recipes.lua:66-73` asserts only
  `a[1] = 5`.
- **Problem:** in Lua 5.1, `table.insert` uses `lua_rawseti` and skips `__newindex`. Proven in scratch:
  after `table.insert(EMPTY, 7)`, `#EMPTY == 1` and `EMPTY[1] == 7`, with no error. The header's
  guarantee holds only for one write form.
- **Impact:** one host appending to an empty `ByReagent`/`ByMade` answer would make every later "no
  recipes" answer, in every addon sharing the library in that session, report a phantom recipe.
- **Reachability:** nobody today. TradeCraft and Item Search only read the lists
  (`TradeCraft/modules/Classify.lua:120`, `TradeCraft/modules/ReagentCard.lua:133`). The defect waits
  for the first host that breaks the stated MUST NOT, and the guard meant to catch that host will not.

### F-007 `[design]` ForeverDB refuses the 20 MB Full load in combat but not the 12 MB base load, so every host re-implements that guard

- **Where:** `LibKa0s/ForeverDB.lua:1101` (`if type(combat) == "function" and combat() then return false,
  "combat" end`, in `LoadFull`) against `:145-152` (`evaluate`, which `Available()` and every first
  lookup reach and which calls `A.LoadAddOn(ADDON)` with no combat check).
- **Problem:** the policy "a multi-MB load is never taken in combat" lives in the library for one of the
  two loads, and in each host for the other. TradeCraft carries its own copy:
  `TradeCraft/modules/Classify.lua:49-54` ("Refused in combat (the load is a 12 MB hitch)"). Item Search
  defers its first call to its window opening.
- **Reachability:** no player path known today, because both hosts guard it themselves. The cost is the
  duplicated policy and the next host that does not copy it.

### F-008 `[design]` A Feed instance is bound to the shell copy that built it, while its secondaries swap under it

- **Where:** `LibKa0s/Feed.lua:138` (`local STATE = setmetatable({}, { __mode = "k" })`, file-local),
  `:832` (`for name, fn in pairs(METHODS) do inst[name] = fn end`, methods copied at `New`) and `:843`
  (`lib.__shell = { … }`, republished by each shell that runs).
- **Problem:** when a higher Feed shell loads after an instance exists, that instance keeps the old
  file's closures and the old `STATE`. The secondaries it calls (`lib.__model`, `lib.__row`,
  `lib.__input`) and the `lib.__shell` steps that FeedInput calls back into are the new copy's, applied
  to an `S` the old shell built. This is the same class of hazard the 2026-11-28 review raised for
  Verdict (F-001 there, fixed with `lib.__Stale`).
- **Reachability:** nobody today. Loot History is the only `Feed:New` caller. Ka0s Skin Tester loads
  first alphabetically with an older shell (v1.124.1, Feed minor 4), but it calls only
  `Feed.PreviewRow` (`LibKa0sSkinTester/modules/ShowroomWidgets.lua:55`). It becomes reachable when a
  second host that loads before Loot History calls `Feed:New` from an older vendored copy.

### F-009 `[perf]` `[tests]` Feed's zero-allocation claim is unmeasured, and a glowing sticky row keeps its clock armed for as long as it shows (**unverified**)

- **Where:** `LibKa0s/Feed.lua:48` ("a push allocates nothing once the pools are warm") and `:469`
  (`busy`: `… or (e.row and e.row.glowOn) then return true end`).
- **Problem:** the TooltipBlock hot path has its claim pinned ("a repeat hover allocates nothing",
  `tests/test_tooltip_block_paint.lua:371`). No `tests/test_feed*.lua` measures `collectgarbage` around
  a warm `Push` or a tick. And because `busy` answers true for any glowing row, a sticky row with a
  highlight (every preview row is sticky) runs the `OnUpdate` every frame until it is dismissed. That
  is by design, for the breath, but nothing measures what it costs.
- **Reachability:** any Loot History player with a highlighted toast or an open preview. The per-frame
  cost is small. Marked unverified because no measurement exists either way.

### F-010 `[ux]` The glow's corners are drawn twice under additive blending, which v1.128.0's thicker glow makes visible

- **Where:** `LibKa0s/FeedRow.lua:234-245` (`hangEdges`: top and bottom span the full width, left and
  right the full height), `:300` (`R.glow[i]:SetBlendMode("ADD")`) and `:898` (minor 7 re-hangs at
  `glowThickness`, up to `GLOW_THICKNESS_MAX` 4).
- **Problem:** each corner square, `size` by `size`, is covered by two ADD-blended edges, so it draws at
  double intensity. At the old 2 UI units that was a speck. At 3–4 it is a bright dot on each corner.
- **Reachability:** any Loot History player who raises the glow thickness and gets a highlighted toast.
  Cosmetic only.

### F-011 `[correctness]` The v1.124.1 secret-compare sweep covered readers by name, and three number readers still compare before asking

- **Where:** `LibKa0s/Toast.lua:100-103` (`positive`: `type(v) == "number" and v == v and v > 0`, applied
  to a host builder's returned width and height at `:430-431`), `LibKa0s/Core.lua:683-686` (`positive`,
  applied to `frame:GetWidth()`/`GetHeight()` in `readSize`, `:688-692`) and
  `LibKa0s/WidgetsDragHandle.lua:333-336` (`dhNumber`, whose fallback is `tonumber(v) or fallback`, then
  compared at `:389`).
- **Problem:** the hotfix (`2189d2e0`) made the eight files' `finite` readers ask `issecretvalue` first,
  because "type() of a secret number answers 'number' and any comparison of it raises". These three
  readers have the same shape and were not named `finite`, so they were not swept.
- **Reachability:** no known path today. Core's reader measures tool windows anchored to UIParent, the
  DragHandle path is guarded when the host passes `spec.number`, and the Toast hosts do their own
  arithmetic on measurements before returning. Recorded so the next secret-reader sweep is
  shape-based.

## Upstream findings

None. Everything this repository vendors (`tests/_kit/`) is byte-identical to its authored source
(`testkit/`), and no third-party code is vendored here.

## Non-findings worth recording

- The 2026-11-28 review's open item F-010 is closed. The weight slider now spans
  `St.WEIGHT_MIN, St.WEIGHT_MAX = -5, 20` (`LibKa0s/VerdictSettings.lua:279`), with ends that stretch to
  a stored value outside them.
- Raw `RegisterEvent` sites (`git ls-files 'LibKa0s/*.lua'`, `:RegisterEvent(`) are exactly the three
  frames that the `events-frames-taint-§1` register row names: `OptionsCombat.lua:96-97/135-136`,
  `OptionsRegistry.lua:140` and `WidgetsDropdown.lua:716`. The row's "fourth site" trigger has not
  fired.
- There is no named `CreateFrame` with a literal global name in the payload, no `loadstring` or
  `RunScript`, and no `setmetatable` on a widget. The only deprecated-global reads are Compat's
  intended fallback rungs (`Compat.lua:251`, `:287`).
- The Feed engine (`Feed.lua`, `FeedModel.lua`) was read in full. Its freeze-derivation, drop, merge
  and drain paths keep `byKey`, hover and the clock consistent on every member that can drop or free a
  row (`flushFreeze` at each exit).
- The kit's revision-71 `afterSuite` hook is falsifiable as written. `tests/test_kit_after_suite.lua`
  drives it across a process boundary and asserts order, leak-gate interplay and failure accounting.
- Line endings: the `.gitattributes` CRLF pin is present, and all 110 payload files read `w/crlf`
  (`git ls-files --eol 'LibKa0s/*.lua'`). This is an observation. The authoritative check belongs to
  the standards audit.
