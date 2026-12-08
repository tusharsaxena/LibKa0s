# Smoke tests — 2026-12-08 review of LibKa0s v1.128.0

LibKa0s has no TOC and is never installed by itself. Every in-client step below runs **in a consumer**
that has re-vendored the release carrying the change: Loot History for Feed, TradeCraft or Item Search
for ForeverDB and Recipes, Ka0s Skin Tester for the showroom row. The headless half (lint, both client
suites, the inventory, seeds and complexity) ran in Step 0. It appears here only as the one pre-flight
line to re-run after the changes land.

## Pre-flight

1. Headless, from the LibKa0s root, after the changes:
   `~/.claude/dev-copilot/bin/ka0s-bounded luacheck . && ~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua && KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua5.1 tests/run.lua && python3 -m pytest -q tools/seeds`
   must all report 0 failed.
2. Re-vendor the release into the consumer under test (`/dev-copilot:wow-revendor-libka0s`), then run
   that consumer's own `lua tests/run.lua`.
3. Clients: Retail at interface 120105 for Feed and the glow, and WoW Forever at interface 16001 for
   ForeverDB and Recipes. Run `/console scriptErrors 1` once per client, and open `/etrace` only where
   a step says so.
4. Steps marked **(docs)** need no client.

## Per-change tests

### C-01 — the collated decline register (docs)

- **Change covered:** C-01, adoption declines collated in `docs/adoption-declines.md`, not filed as
  issues.
- **Setup:** none.
- **Steps:**
  1. Open `docs/adoption-declines.md`. Confirm it has the table header and one row for every Perf
     decline named in `docs/adoption-prompt.md:7-16`.
  2. `grep -n 'state:will-not-do' docs/adoption-prompt.md`: confirm no line instructs filing a decline
     as an issue. A historical reference ("for decisions before 2026-12-08") is allowed.
  3. `grep -n 'adoption-declines' CLAUDE.md`: confirm a Documentation map row.
  4. `lua5.1 tests/run.lua 2>&1 | grep -i prose`: confirm the prose case is green with the new page in
     its list.
- **Expected:** steps 1–4 hold.
- **Pass / Fail:** pass only if the page exists with seeded rows, no instruction routes a decline to an
  issue, the map row exists and the prose gate covers the page.

### C-02 — fired triggers ruled; two suites peeled (docs plus headless)

- **Change covered:** C-02.
- **Steps:**
  1. `git ls-files '*.lua' | grep -vE '^tests/_kit/' | tr '\n' '\0' | xargs -0 wc -l | awk '$2!="total" && $1>1000 && $1<=1500'`
  2. Read each remaining band row in RESULTS.md (after the next recorded run) and in `CLAUDE.md`.
- **Expected:** `tests/test_media.lua` and `tests/test_feed_style.lua` are absent from the list. The
  total cases are unchanged at 5997, unless C-05/C-08/C-09 land in the same run. Each of `Skin.lua`,
  `IconBrowser.lua` and `ForeverDB.lua` carries a dated owner ruling, or has peeled.
- **Pass / Fail:** pass only if no band file sits past its trigger without a dated ruling.

### C-03 — `CLAUDE.md` current-state only (docs plus headless)

- **Steps:** `wc -c CLAUDE.md`; `awk '{ if (length($0)>m) m=length($0) } END{print m}' CLAUDE.md`;
  `lua5.1 tests/run.lua 2>&1 | grep -i 'layout cap'`.
- **Expected:** under 40000 bytes, the longest line under 400 characters, and the layout-cap cases
  green.
- **Pass / Fail:** all three hold.

### C-04 — README standards pointer (docs)

- **Steps:** `head -1 ../WowAddonStandards/standards/STANDARDS.md` and `grep -n 'v2\.' README.md | head -1`.
- **Expected:** both read the same version.
- **Pass / Fail:** equal.

### C-05 — Recipes empty list (WoW Forever, TradeCraft)

- **Change covered:** C-05, an empty answer that a host's `table.insert` cannot poison.
- **Setup:** WoW Forever client with TradeCraft re-vendored, logged in on any character.
- **Steps:**
  1. `/run local R=LibStub("LibKa0s-Recipes-1.0"); local e=R.ByMade(1); table.insert(e, 99); print(#R.ByMade(2))`
  2. Open TradeCraft's tree on an item that no recipe makes (any quest item).
- **Expected:** step 1 prints `0`. Step 2 shows the item as not crafted, with no phantom recipe row,
  and no Lua error appears.
- **Pass / Fail:** pass only if `0` is printed and no recipe row appears.

### C-07 — ForeverDB base load refused in combat (WoW Forever, Item Search or TradeCraft)

- **Setup:** a fresh `/reload` (ForeverDB not yet loaded: `/run print(C_AddOns.IsAddOnLoaded("ForeverDB"))`
  prints `false`). A target dummy nearby.
- **Steps:**
  1. Attack the dummy to enter combat.
  2. `/run print(LibStub("LibKa0s-ForeverDB-1.0").Available())`
  3. Leave combat, wait for the regen, and repeat step 2.
- **Expected:** step 2 prints `false combat`, and `IsAddOnLoaded("ForeverDB")` is still `false`.
  Step 3 prints `true nil` (the combat refusal was not cached).
- **Pass / Fail:** pass only if both lines read as stated.

### C-08 — glow corners (Retail, Loot History)

- **Setup:** Loot History re-vendored. Set the toast glow thickness to 4 in Loot History's toast
  settings, and keep its glow intensity at the default.
- **Steps:**
  1. Open Loot History's toast preview (its settings page's preview control) so a highlighted row
     shows.
  2. Zoom a screenshot to each of the row's four corners.
- **Expected:** the glow ring has an even intensity at the corners, with no brighter square at any
  corner.
- **Pass / Fail:** pass only if all four corners match the edge brightness.

### C-09 — Feed allocation (headless only)

- Covered by the new `tests/test_feed_alloc.lua` in pre-flight step 1. No client step.

### C-11 — secret-safe readers (Retail, a toast host)

- **Setup:** Retail, in combat against a target dummy, with Combat Trail re-vendored (it uses
  LibKa0s-Toast-1.0).
- **Steps:** trigger Combat Trail's best toast while in combat (its preview verb, if available).
- **Expected:** the toast shows and no `attempt to compare … secret` error appears.
- **Pass / Fail:** pass only if there is no error.

## Regression suite

1. In each re-vendored consumer: `/reload` cleanly, with no Lua error on login.
2. Loot History: loot an item and confirm a toast enters, holds, fades and merges on a repeat loot.
   Hover it and confirm the feed freezes, then unfreezes on leave.
3. Loot History: unlock the feed, drag it to another screen edge, `/reload`, and confirm it comes back
   where it was dropped.
4. TradeCraft (Forever): open the tree for a crafted item, then load the full database from the tree's
   own control out of combat, and confirm `FullStatus()` reads `loaded`.
5. Enter and leave combat with every consumer's UI shown, and confirm no `Interface action failed
   because of an AddOn` line appears.
6. **Cross-addon (in-client half of the Step 0 pass):** with all 21 roster addons loaded, type each
   addon's root slash command and confirm it reaches its own addon. Then open Settings → AddOns and
   confirm each addon appears exactly once, and each multi-page addon's pages appear once each.

## Performance spot-check (F-009)

In Loot History on Retail, with a highlighted preview row shown:

1. `/run collectgarbage("collect"); C=collectgarbage("count")`, wait 30 s, then
   `/run print(collectgarbage("count")-C)`.
2. Repeat with the preview cleared.

Report both deltas. This is orientation only; the headless C-09 case is the evidence. If the harness
is wired for Loot History, record the capture with `/dev-copilot:wow-perf-analysis` and read the
bucket figures, not the frame-time delta.

## Sign-off

| ID | Tested? | Pass/Fail | Notes |
|---|---|---|---|
| C-01 | | | |
| C-02 | | | |
| C-03 | | | |
| C-04 | | | |
| C-05 | | | |
| C-06 | | | (docs: census stamp reads v1.128.0, 21 addons) |
| C-07 | | | |
| C-08 | | | |
| C-09 | | | |
| C-10 | | | (no change; Feed API doc note present) |
| C-11 | | | |
