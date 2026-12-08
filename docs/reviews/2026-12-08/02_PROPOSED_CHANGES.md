# Proposed changes — 2026-12-08 review of LibKa0s v1.128.0

Standard resolved: **v2.127.0 (2026-12-07)**, read from the sibling checkout `../WowAddonStandards` at
`969d90b`. The checkout is clean, and that hash equals `git ls-remote origin refs/heads/master`.

No change here files a GitHub issue. On the owner's direction of 2026-12-08, an adoption decline goes
into a collated document (C-01). The two register rows whose re-check clause offers "a GitHub issue is
opened to track the band" are left as written: that is the owner's tracker choice, not a decline.

## HLD — themes

### T1. Adoption declines collated in one document, not filed as issues (F-001)

**Rationale.** The owner reviews declines in one place, later. The library already owns the adoption
process (`docs/adoption-prompt.md`, `docs/adoption-report.md`), so the collation belongs beside it, in
this repo, rather than in eleven host repos.

**Shape.** A new live page, `docs/adoption-declines.md`, holds one table row per decline: host, major or
convergence, what was declined, why, date, where the reasoning lives (a bundle id, a host doc, or an
existing closed issue for the historical ones), the host's `## Documented deviations` row when the
decline departs from a binding rule, and a **Reviewed** column the owner fills in. The brief's step 12
records declines there. Accepted work may still be tracked as the host prefers, and that is outside
this change. The report's §5 reads declines from this page first.

**Alternatives rejected.**
- A section inside `docs/adoption-report.md`: that page is a procedure for producing frozen bundles,
  and mixing a living register into it would blur "how to run" with "what was decided".
- One page per host (`docs/declines.md` in each addon): this reintroduces the scatter the owner wants
  gone, and a host repo cannot be edited from this one.
- Keeping issues and adding a page that mirrors them: two homes for one fact, which drift.

**Trade-off.** The historical declines (`LIBKA0S-*` closed issues in the hosts) are seeded into the
page once, by reading them. They are not migrated or closed, and the old issues stay as the historical
reasoning.

### T2. Rule on the fired triggers, then make the register state machine-checkable (F-002, F-003)

**Rationale.** Five triggers have fired without a ruling, and the record that should show it is too
large to read. The fix splits into an owner decision and a mechanical change.

- **Owner ruling, per file, recorded where the file is tracked.** For each fired trigger the choice is
  peel on the named seam (a release for payload files; none for suites) or re-rule with a new trigger.
  The two suites are pure moves with no release, so the default proposal is to peel them now.
  `tests/test_media.lua` peels its "font inventory and license" section, and
  `tests/test_feed_style.lua` its "#43 cases (`countEdge` through `barAlpha`)" section, each on the
  seam its census entry already names. The three payload files (`Skin.lua`, `IconBrowser.lua`,
  `ForeverDB.lua`) wait for the owner, because each peel is a release plus a re-vendor into 21
  consumers.
- **Census out of prose.** Move the band census from `CLAUDE.md` into a generated or tabular form. The
  automated-tests runner already writes the band table into `docs/automated-tests/RESULTS.md` on every
  run, with a Disposition column that is the one authored cell. Make that table the single current
  record. In `CLAUDE.md`, keep only the cap rule, the gate wiring and the two register rows, each
  quoting its file's current LOC and trigger. Move the dated re-measurement history to the frozen
  bundles and the git log, where it already lives.

**Alternatives rejected.**
- A suite that reddens when a band file crosses its trigger: that would gate commits on complexity
  and size, which `automated-tests-§3` and the CLAUDE.md *two checkpoints* rule forbid. A threshold on
  every commit gets routed around with `--no-verify`.
- Rewriting the census paragraphs in place to be shorter but still prose: the next ten releases would
  regrow them. The structure is the defect, not the length.

**Standards.** `automated-tests-§4` (the Disposition column is the one authored cell; an *accepted*
entry past its shelf life needs a tracker), `documentation-§3` (a re-check trigger is stated so that a
reader can tell whether it has fired) and `layout-§1` (the cap; the band is on notice, not in breach).

### T3. Small contract and record fixes (F-004 … F-011)

Each is a local change on its own seam. They are grouped only for scheduling.

## Upstream change-set

None. This repository is the upstream. Every payload change below (C-05, C-07, C-08) is a library
change with its own minor bump, and every consumer then needs a re-vendor commit
(`/dev-copilot:wow-revendor-libka0s`). Nothing here targets a consumer's `libs/` or `tests/_kit/`.

## LLD — change-set

### C-01 — `docs/adoption-declines.md`, the collated decline register (F-001)

- **New file** `docs/adoption-declines.md`:
  ```markdown
  # Adoption declines — the collated register

  Every decision by a consumer NOT to adopt a LibKa0s major, member or convergence, collected here
  for the owner's review (owner direction, 2026-12-08). An adoption that landed, and work accepted
  for later, are not recorded here.

  | Host | Surface | Declined | Why | Decided | Reasoning | Deviation row | Reviewed |
  |---|---|---|---|---|---|---|---|
  | BankLedger | LibKa0s-Perf-1.0 | the whole major | <reason, one line> | <date> | BankLedger#<n> (historical) | — | |
  ```
  Seed it from the declines already recorded. The brief names them (`docs/adoption-prompt.md:7-16`,
  `:360-365`), and the hosts' closed `state:will-not-do` issues hold the rest. Read those with
  `gh issue list --state closed --label "state:will-not-do"` per host, but do not edit or reopen them.
- **`docs/adoption-prompt.md` step 12 (`:479-488`):** "Record every decision as a GitHub issue" becomes:
  record every **decline** as a row in `../LibKa0s/docs/adoption-declines.md` (this repo's page), in
  the same change as the host commit that makes the call. A decline that departs from a binding rule
  also takes its row in the host's `## Documented deviations`, and the decline row cites it. Drop the
  `state:will-not-do` instruction for declines. Change `:317` the same way, pointing the next adopter
  at the page.
- **`docs/adoption-report.md` §5 (`:126-128`):** "A declined convergence is only a finding if the
  decision is not written down. Check `docs/adoption-declines.md`, then the host's release notes, and
  for decisions before 2026-12-08 its closed `state:will-not-do` issues."
- **`CLAUDE.md` → `## Documentation map`:** add the row
  `| docs/adoption-declines.md | Every consumer's adoption declines, collated for the owner's review |`
  in the same change (`CLAUDE.md:591`: "Adding a page under `docs/` means adding a row here in the
  same change").
- **Prose gate.** `tests/test_prose.lua` gates the two adoption pages for US English. Add the new page
  to the same case so it is held to `localization-§5` from birth.
- **Risk.** The prose case's file list moves, but the case count does not, unless the gate counts
  per file. If it does, `docs/test-cases.md` moves in the same change.
- **Standards.** `documentation-§3` makes the issue a MAY for reasoning, so no deviation is introduced.
  A ratified deviation still needs its register row, which the new step keeps.

### C-02 — Rule on the fired triggers; peel the two suites (F-002)

- `tests/test_media.lua` (1117): move the font inventory and license section, unchanged, to
  `tests/test_media_fonts.lua`, and add it to `tests/run.lua`'s suite list right after
  `test_media`. Pure move, total unchanged.
- `tests/test_feed_style.lua` (1294): move the #43 cases (`countEdge` through `barAlpha`), unchanged, to
  `tests/test_feed_style_43.lua`, add it after `test_feed_style`, and share the bench through a
  `tests/fixture_feed_style.lua` if both need it (the `fixture_toast.lua` precedent). Total unchanged.
- **`Skin.lua`, `IconBrowser.lua`, `ForeverDB.lua`: owner decision.** For each, either peel on its named
  seam as a release, or write a new trigger with a date into its census entry, and for `Skin.lua` into
  the `FX-LK-SIZE` row (`CLAUDE.md:80`) as well. That row's clause "peels … in the change that reaches
  it" was broken by `b1702bb9`, so a re-rule also restates the clause.
- Update RESULTS.md's Disposition cells for `Sim.lua` (`:313`) and `test_verdict_kernel.lua` (`:319`)
  to cite `CLAUDE.md:298` / `:299`. The Disposition column is the one authored cell, so this is a
  permitted edit (`automated-tests-§4`).
- **Expected movement:** two files leave the band (15 -> 13), and `docs/test-cases.md` regenerates
  with the new suite headers at an unchanged total of 5997. The next release's run should show
  `bandFiles` 13.

### C-03 — Shrink `CLAUDE.md` to current state (F-003)

- Replace `### Files over the 1500-line cap`'s dated paragraphs (`:139-560`) with three things: the
  current list, one line per band file (path, LOC, seam, trigger, ruling), generated from or checked
  against RESULTS.md's band table; a pointer to the frozen bundles for the history; and the gate
  wiring text (`:118-128`). This is not a deletion of evidence, because every removed figure is
  already in a `docs/automated-tests/<run>/manifest.json` and in `git log -p CLAUDE.md`.
- **Target:** under 40 KB and no line over 400 characters. Re-check with `wc -c CLAUDE.md` and the
  longest-line `awk`.
- **Risk.** `tests/_kit/test_layout_cap.lua` reads the over-cap table under this heading (`hub =
  "CLAUDE.md"`). Keep the heading, its parent `## Documented deviations` and the (empty) table shape
  exactly. Run the suite before and after.
- **Standards.** `layout-§1` (a file over the cap has three terminal states; none is over today),
  `documentation-§3` (the register's single home stays this file for a library), and CLAUDE.md's own
  rule that the census heading nests under `## Documented deviations`.

### C-04 — README standards pointer (F-004)

- `README.md:3`: `v2.125.0` -> `v2.127.0`, after reading the v2.126.0 and v2.127.0 changelog entries
  for anything that binds `library-stack-§7`'s list (`docs/releasing.md:141-144`: "read what changed
  in the standard between the two").
- Optional hardening, with no gate: have `docs/releasing.md` step 7 print the sibling's
  `git -C ../WowAddonStandards log -1 --format=%h` next to the version, so a stale sibling is visible.

### C-05 — Recipes: a read-only empty list that is actually read-only (F-006)

- `LibKa0s/Recipes.lua`: two compatible options.
  1. Return a **fresh** empty table for every empty answer. That costs one allocation per empty
     lookup, and the contract changes from "shared" to "yours" for empties only.
  2. Keep the shared table and make the stated guarantee true for the forms that bypass `__newindex`.
     Plain Lua cannot stop `rawset` or `table.insert`, so instead correct the header (rule 3) to say
     "an assignment raises; `table.insert`/`rawset` do not, and MUST NOT be used", and add a cheap
     self-check: `listFrom` returns `EMPTY` only while `rawget(EMPTY, 1) == nil`, and otherwise
     restores it (`EMPTY[1] = nil` through `rawset`) and logs once.
  Recommended: option 1. Empties are the uncommon answer for a lookup, and it removes the shared
  mutable state entirely.
- **Minor bump:** `LibKa0s-Recipes-1.0` 1 -> 2, version key component moves, a new API document and
  manifest (`lua tools/gen-api-members.lua`), a CHANGELOG entry and re-vendors.
- **Tests:** add a case to `tests/test_recipes.lua`: "an empty answer survives a host's
  `table.insert`", with `-- red under:` naming the current shared table. Option 1 changes the
  "one shared table" case (`:66-73`). Its assertion `assertEqual(a, b, …)` would then be wrong, and
  rewriting it is a contract change, so the case is replaced in the same change and named in the
  CHANGELOG, not weakened silently. Inventory and count move by +1, in the same change.

### C-06 — Consumer census re-run (F-005)

- Re-run the census tool `docs/api/CONSUMERS.md` names over the 21 roster addons at their `master`,
  and fold the hand notes (`:125` and siblings) into measured rows. Stamp it v1.128.0.

### C-07 — ForeverDB: one combat policy for both loads (F-007)

- `LibKa0s/ForeverDB.lua` `evaluate()` (`:145-152`): before `A.LoadAddOn(ADDON)`, refuse in combat
  **without caching**, exactly as `LoadFull` does (`:1100-1101`):
  ```lua
  local combat = InCombatLockdown
  if type(combat) == "function" and combat() then return false, "combat" end   -- not cached
  ```
  `lib.Available()` must then skip caching a `"combat"` answer (`if reason ~= "combat" then cached =
  … end`).
- **Contract change:** `Available()` gains the reason `"combat"`. That is additive to the reason list,
  but a host that treats any false as "absent for the session" would misread it. Both current hosts
  already guard combat themselves, so the change is behavior-neutral for them. Document it in the
  ForeverDB API document.
- **Minor bump:** ForeverDB 5 -> 6. This also fires the census entry's "next ForeverDB minor" half
  again, so C-02's owner ruling on `ForeverDB.lua` should come first.

### C-08 — Glow corners drawn once (F-010)

- `LibKa0s/FeedRow.lua` `hangEdges` for the glow only: inset the left and right edges vertically by
  `size` (`TOPLEFT … 0, -size` / `BOTTOMLEFT … 0, size`), so the four rectangles tile the ring with no
  overlap. The other edge sets (alpha-blended borders) do not need it. Use a flag argument only if
  shared, or a `hangRing` sibling to keep `hangEdges` unchanged for the rest.
- **Minor bump:** FeedRow 7 -> 8 (shell unchanged).
- **Test:** a case in `tests/test_feed_style.lua` (or the C-02 split-out) asserting that the glow's
  side edges are anchored inset by the thickness, at thickness 4, with `-- red under:` naming the
  full-height anchors.

### C-09 — Feed: allocation evidence (F-009)

- Add `tests/test_feed_alloc.lua`, modeled on `tests/test_tooltip_block_paint.lua:371`. Warm the
  pools, then assert `collectgarbage("count")` is flat across (a) a `Push` of a new key, (b) a merge
  and (c) 100 `__Step` ticks with one glowing sticky row. If (a) or (b) allocate, the header claim at
  `Feed.lua:48` is corrected rather than the test weakened. Count +3, inventory regenerates in the same
  change.
- No payload change, so no release.

### C-10 — Feed instance binding across shell minors (F-008)

- No code now: no consumer reaches it. Record it in the Feed API document's design notes as the
  condition for adopting Verdict's `__Stale`/`__Ran` re-run pattern, namely the first second
  `Feed:New` host. If built later: keep `STATE` on `lib` (`lib.__feedState = lib.__feedState or
  setmetatable({}, {__mode="k"})`) and have instances call through `lib.__methods` at call time, not
  through copies.

### C-11 — Secret-safe number readers, by shape (F-011)

- In the next release that touches each file, make the three readers ask first, as the `finite`
  copies do:
  `LibKa0s/Toast.lua:100` and `LibKa0s/Core.lua:683` get `local s = issecretvalue; if s and s(v) then
  return nil end` ahead of the comparison. `LibKa0s/WidgetsDragHandle.lua:333-336`'s fallback becomes
  `if issecretvalue and issecretvalue(v) then return fallback end; return tonumber(v) or fallback`.
- Each is a minor bump on its file: Toast, Core (a Core bump moves every major's floor read, but not
  their floors) and WidgetsDragHandle. Fold each into the next release that already bumps that file.
  None justifies a release of its own (reachability: none known).
- **Tests:** one case per reader with the kit's secret fake, asserting no raise and the fallback.

## Standards conformance (per change)

| Change | Introduces a deviation? | Rule that shaped it |
|---|---|---|
| C-01 | No. Issues are a MAY for reasoning, and a ratified deviation still takes its register row | `documentation-§3` ("This is the single home", MAY reason in an issue) |
| C-02 | No. Suite peels need no release, and payload peels follow *A peel here is a release* | `layout-§1`, `automated-tests-§4` |
| C-03 | No. The census heading keeps its parent, so `test_layout_cap` still finds it | `layout-§1`; CLAUDE.md *Files over the 1500-line cap* |
| C-04 | No | `library-stack-§7` *Substitutes* (README pointer) |
| C-05, C-07, C-08, C-11 | No. Each is a minor bump with a re-vendor, never a consumer-side patch | `library-stack-§5`, `versioning-git` |
| C-06 | No | — |
| C-09 | No. The case asserts deterministic allocation, not wall-clock time | `testing-§12` (falsifiable, `-- red under:`), anti-pattern of wall-clock assertions |
| C-10 | No change | — |

Rejected because the standard forbids it: gating commits on band-file triggers (C-02's alternative) is
the anti-pattern `automated-tests-§3` names. And no proposal edits a frozen bundle: the
`docs/automated-tests/<run>/`, `docs/audits/` and `docs/reviews/` stores are left exactly as they are.
