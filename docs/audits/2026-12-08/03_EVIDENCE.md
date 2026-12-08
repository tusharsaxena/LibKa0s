# 03 — Evidence

## Conventions for this file

- Every command ran from the repository root, `/mnt/d/Profile/Users/Tushar/Documents/GIT/LibKa0s`, at HEAD `e61a8c7c`.
- Every `file:line` below was re-read before it was written, and its text is quoted next to it.
- Each count gives the command that produced it and the scope that command covered.

**Scopes used:**

- **Default census**, `layout-§1`'s scope:
  ```sh
  git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)'
  ```
  This covers 457 files: the payload, `testkit/`, `tests/` and `tools/`.
- **Whole tracked set:** `git ls-files`, 9,050 files. This scope is used for line endings only.
- **Live docs:** `README.md`, `CLAUDE.md`, `DEPENDENCIES.md`, `docs/releasing.md`, `docs/validate-seeds.md`, `docs/record-schema.md`, `docs/adoption-prompt.md`, `docs/adoption-report.md`, `docs/fast-gate-adoption-prompt.md`, `docs/skins/README.md`, `docs/api/README.md` and `docs/automated-tests/README.md`.
  - **Excluded as frozen or generated:** `docs/audits/`, `docs/reviews/`, `docs/adoption/`, `docs/superpowers/`, `docs/seed-research/`, `docs/automated-tests/<run>/`, superseded `docs/api/*/version-*-docs.md` and `CHANGELOG.md`.

---

## E1 — Standard source and repo kind

```
$ dev-copilot-profile
profile=wow  kind=library  name=LibKa0s  reason=name:LibKa0s
$ git -C ../WowAddonStandards status --porcelain          # (empty)
$ git -C ../WowAddonStandards rev-parse HEAD
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f
$ git -C ../WowAddonStandards ls-remote origin refs/heads/master
969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f	refs/heads/master
$ head -1 ../WowAddonStandards/standards/STANDARDS.md
# Ka0s WoW Addon Standard (v2.127.0, 2026-12-07)
```

There is no root `.toc` (`find . -maxdepth 1 -name '*.toc'` returns nothing). The client-bound payload is `LibKa0s/`.

## E2 — Gates, re-run today

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
5993 passed, 0 failed, 4 skipped, 5997 total            (exit 0)
$ KA0S_KIT_CLIENT=forever ~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua
5993 passed, 0 failed, 4 skipped, 5997 total            (exit 0)
$ ~/.claude/dev-copilot/bin/ka0s-bounded luacheck .
Total: 0 warnings / 0 errors in 457 files               (exit 0)
$ python3 -m pytest -q tools/seeds -p no:cacheprovider
64 passed in 0.83s
$ diff -r testkit tests/_kit && echo "kit diff empty"
kit diff empty
```

**Skips in the suite** include two declared ones:
- `toc paths`: *"no .toc at the repository root (a library repo)"*.
- `suite inventory: tests/_kit/test_prose.lua is declined, and the decline is recorded`, which is register row 4.

**Versioning cases** (excerpt):

```
PASS  versioning: every major's live version has its API document on disk
PASS  versioning: every major's published member manifest matches its live surface
PASS  versioning: the changelog accounts for the version every file is at
```

**Kit:**
- `tests/_kit/framework.lua:20`: `Kit.VERSION = 71`.
- `tests/run.lua:131`: `{ name = "test_eol", dir = "tests/_kit/" },`
- `:132`: `{ name = "test_layout_cap", dir = "tests/_kit/" },`
- `:134`: `{ name = "test_lizard_sighted", dir = "tests/_kit/" },`
- `:145`: `{ name = "test_toc_paths", dir = "tests/_kit/" },`
- `tests/run.lua:88`: `Kit.layoutCap = { hub = "CLAUDE.md" }`.

## E3 — Over-cap and band census (default scope)

```
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | wc -l
457
$ git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -rn | awk '$1>=1000'
 192205 total
   1399 LibKa0s/OptionsSkinPicker.lua      1339 LibKa0s/OptionsIdList.lua
   1294 tests/test_feed_style.lua          1283 LibKa0s/Options.lua
   1273 LibKa0s/WaypointArrow.lua          1205 LibKa0s/IconBrowser.lua
   1187 LibKa0s/OptionsTabs.lua            1164 LibKa0s/OptionsWidgets.lua
   1121 LibKa0s/Skin.lua                   1120 LibKa0s/ForeverDB.lua
   1119 LibKa0s/Callout.lua                1117 tests/test_media.lua
   1092 tests/test_verdict_kernel.lua      1048 LibKa0s/SkinPaint.lua
   1039 LibKa0s/Sim.lua
```

The result is 15 files in the band and none over 1500. It matches the manifest (`"bandFiles": 15, "overCapFiles": 0`).
- `CLAUDE.md:139` reads *"**Nothing is over the cap today**"*.
- There is no generated-data exemption to subtract: `tests/run.lua:88` declares no `exempt`.

## E4 — Complexity, measured with the vendored runner

```
$ ~/.claude/dev-copilot/bin/ka0s-bounded bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle
  complexity  pass  — 0 warnings (fun rate 0.00), 137912 NLOC / 19429 funcs, avg NLOC 6.9, avg CCN 2.2 (max 15) ...
  record:  newest bundle 20261207-143532 measured f97e370, 2 commit(s) behind HEAD
$ git diff --stat f97e370 HEAD | tail -1
 8 files changed, 33592 insertions(+), 7 deletions(-)   # all under docs/automated-tests/ (the release record)
```

`docs/automated-tests/20261207-143532/manifest.json`:

```
"release": "1.128.0", "git": { "sha": "f97e370…", "dirty": false }
"complexity": { "status": "pass", "warnings": 0, "maxCcn": 15, ... "bandFiles": 15, "overCapFiles": 0, "blindFiles": 0, "crashedFiles": 0 }
```

The figures are identical, so there is no drift.

## E5 — Watch list dispositions (LK-17d, LK-48, LK-49)

`docs/automated-tests/RESULTS.md` (band table, `:305-319`). Each cell's opening is quoted:

- `:305` Callout, 1119: *"**Accepted: `CLAUDE.md`'s band census (ruled 2026-11-21 with the peel, `FU-LK-CALLOUT`).**"*
- `:306` ForeverDB, 1120: *"… **On notice, unruled: `CLAUDE.md`'s band census.**"*
- `:307` IconBrowser, 1205: *"**Newly crossed at minor 2 … On notice, unruled: `CLAUDE.md`'s band census (2026-11-16, v1.105.0's close).**"*
- `:310` OptionsSkinPicker: *"**Tracked: `CLAUDE.md` § *Documented deviations*, the tenth row, …**"*
- `:311` OptionsTabs: *"… Seam now: `O.PageHeader` and `O.SubTabStrip`."*
- `:313` Sim, 1039: *"**… On notice, unruled; not yet in `CLAUDE.md`'s band census.**"*
- `:314` Skin, 1121: *"**Tracked: `CLAUDE.md` § *Documented deviations*, the tenth row, …**"*. `:315` (SkinPaint) carries the same *"the tenth row"*.
- `:316` WaypointArrow, 1273: *"**On notice, unruled: `CLAUDE.md`'s band census (2026-11-14, …)**"*
- `:317` `test_feed_style`, 1294: *"… On notice, unruled: `CLAUDE.md`'s band census (2026-12-03).** … **Re-check trigger: 1300 lines, or the next Feed minor's cases.**"*
- `:318` `test_media`, 1117: *"**Newly crossed with `R3-L6` and `R3-L7`. Accepted, ruled in `CLAUDE.md`'s band census at v1.85.0's `R3-REL` re-cut.**"*
- `:319` `test_verdict_kernel`, 1092: *"**… Accepted — case count, not tangle; … not yet in `CLAUDE.md`'s band census.**"*

**How long each *Accepted* entry has stood.** The command counts the release versions that have a bundle, read from the manifests' `release` fields:

```
$ for v in 1.85.0 1.109.0 1.119.0; do …count manifests with release >= v… ; done
since v1.85.0 (inclusive): 41 release versions with bundles     # test_media
since v1.109.0 (inclusive): 20 release versions with bundles    # Callout, ruled 2026-11-21 (245dc3c9)
since v1.119.0 (inclusive): 10 release versions with bundles    # test_verdict_kernel, first in RESULTS 110e02be 2026-11-27
```

**When each *unruled* entry first appeared.** Found with `git log -S'<path>` |' -- docs/automated-tests/RESULTS.md | tail -1`, then counted against the tags created after that date:

| Entry | First in RESULTS.md | Tags after |
|---|---|---|
| WaypointArrow | `8c506bfa` 2026-11-14 | 27 |
| IconBrowser | `79b1d9c4` 2026-11-16 | 25 |
| ForeverDB | `966a08cd` 2026-11-26 | 11 |
| Sim | `05f424ee` 2026-11-28 | 9 |
| `test_feed_style` | `29e52327` 2026-12-04 | 1 |

**Triggers that have fired** (`CLAUDE.md` band census):
- `:296` IconBrowser: *"**both halves of its re-check trigger have fired** (1100 lines, the next IconBrowser minor)"*.
- `:297` ForeverDB: *"**the minor half of its re-check trigger fires**"*.
- `:294` WaypointArrow: *"no function added: **the re-check trigger fired** (the next WaypointArrow minor)"*.
- `test_feed_style`: commit `9157ac70` (2026-12-07) says *"FeedModel 8 / FeedRow 7 … Tests: … test_feed_style +4"*. `CLAUDE.md:300` still reads *"`tests/test_feed_style.lua` (1213, measured 2026-12-03 …"*, and the file has 1294 lines (E3).

**OptionsTabs' seam** (LK-49 a):
- `CLAUDE.md:79` reads *"… after `WFP-LK-08` peeled the header block and the sub-strip, `O.PageHeader` and `O.SubTabStrip`, to `LibKa0s/OptionsHeader.lua` (166) … seam now: the tab paint"*.
- `RESULTS.md:311` still names the peeled pair (above).

**Census entries that `RESULTS.md` says are missing** (LK-49 b):
- `CLAUDE.md:298` begins *"- `LibKa0s/Sim.lua` (1039 at minor 6, measured 2026-12-02 …"*.
- `:299` begins *"- `tests/test_verdict_kernel.lua` (1092, measured 2026-12-02 …"*.

**"The tenth row"** (LK-49 c):
- `CLAUDE.md:285` has *"**tracked in the tenth row since v1.85.0's re-cut, accepted until then.**"*
- `:267` has *"… moved to the tenth register row, because that plan edits no payload"*.
- The register has eight rows (`CLAUDE.md:73-80`), and `:82` reads *"**Eight rows.**"*

**The tracker that no cell names:**

```
$ gh issue list … | grep '^128'
128	OPEN	enhancement,state:untriaged,severity:medium	Peel or re-rule IconBrowser.lua and tests/test_media.lua past their size triggers
```

**The rule:**
- `automated-tests.md:423-424`: *"**MUST NOT** carry an entry as *accepted* indefinitely … an entry accepted across **three consecutive release runs** is either fixed or converted into a tracked deviation with an ID and an owner"*.
- `automated-tests.md` (§4): *"The **1000–1500 band is dispositioned here and only here**, since `layout-§1` keeps no heading for it."*

## E6 — Register rows 7 and 8: measurements against their triggers

```
$ for f in OptionsWidgets Options OptionsTabs OptionsIdList OptionsSkinPicker SkinPaint Skin; do git log -1 … -- LibKa0s/$f.lua; grep MINOR …; done
OptionsWidgets: 37a98447 2026-11-14 MINOR = 46      (1164 / trigger 1250 or next maker)
Options:        ee9dba00 2026-12-01 MINOR = 39      (1283 / trigger 1400 or next member)
OptionsTabs:    0885f353 2026-12-01 MINOR = 18      (1187 / trigger 1300 or next member)
OptionsIdList:  d1ac6fd4 2026-11-03 MINOR = 9       (1339 / trigger 1350)
OptionsSkinPicker: 8d290dba 2026-11-16 MINOR = 12   (1399 / trigger 1400)
SkinPaint:      59c1f0a0 2026-11-20 MINOR = 20      (1048 / trigger 1050 or next minor adding a function)
Skin:           b1702bb9 2026-11-08 MINOR = 18      (1121 / trigger 1100)  <-- FIRED
```

- **Row 8:** `CLAUDE.md:80` says *"`LibKa0s/Skin.lua` (… trigger: 1100 lines)"*, and its trigger column says *"Any of the three reaches its trigger, and then that file peels on its named seam in the change that reaches it."*
- **The census admits it:** `CLAUDE.md:285` says *"`LibKa0s/Skin.lua` (1121 at minor 18 … **its 1100 trigger had already fired** on `master` before this release (minor 18's per-client default skin, `W1-LK-01` of 2026-11-08 …)"*.
- **Tags since:** `git for-each-ref … | awk '$1>"2026-11-08"' | wc -l` gives **35**.

## E7 — Register rows: evidence resolution (LK-44)

**Row 3** (`CLAUDE.md:75`) reads *"`lib.Icon` (`LibKa0s/Media.lua:309`) builds the texture path … and `Media.lua:293-299` records what that costs"*. The cited lines today:

```
$ sed -n 309p LibKa0s/Media.lua
Satin (WoW Midnight) and Ka0s Classic (WoW Forever), from the same tool on the same canvas. WoW
$ sed -n 293,294p LibKa0s/Media.lua
-- WHY THE KEYS LOOK LIKE LABELS AND THE FILES LOOK LIKE CODE. A dropdown reads "Ka0s Underline 2";
-- a path reads `underline-2`. ...
$ grep -n '^function lib.Icon\|ICON_DIR .. "\\\\" .. name' LibKa0s/Media.lua
441:function lib.Icon(addonName, name, vendorPath)
446:  if not prefix then return base .. ICON_DIR .. "\\" .. name end
```

The cost statement now lives at `Media.lua:429`: *"not load draws nothing and raises nothing"*.

**Row 5** (`CLAUDE.md:77`) reads *"(`lib.GetSpecialization`, `LibKa0s/Compat.lua:270`, and `lib.GetSpecializationInfo`, `:289`)"*. The cited lines today:

```
$ sed -n 270p LibKa0s/Compat.lua
--- falls through to the next. This is the one reader where fall-through is right: every rung reads
$ grep -n '^function lib.GetSpecialization' LibKa0s/Compat.lua
351:function lib.GetSpecialization()
370:function lib.GetSpecializationInfo(index)
```

**Row 2** (`CLAUDE.md:74`) cites *"2026-11-07, `WFP-LK-06` (kit revision 53)"*, with no bundle named. This repo's own `CHANGELOG.md` uses that id twice:
- `:1257` reads *"### The static missing-globals gate (`WFP-LK-06`, LibKa0s#77)"*.
- `:1280` reads *"**`WFP-LK-06` (the icon alias for the `minimise` key) is deferred to [LibKa0s#77](…)**"*.

The id belongs to Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/`, which the row does not name.

**Ids that resolve:**
- Commits `1f1790c`, `68072ed`, `6eaa41f` and `d02a161`: `git cat-file -t` returns `commit` for each.
- `docs/api/testkit/version-17-docs.md` exists.
- `LK-06` resolves in `docs/audits/2026-09-07/`.
- `LK-17d` resolves in `docs/audits/2026-10-07/`.

**Triggers that have not fired:**
- Row 3: `ls LibKa0s/media/icons | grep -i minimi` prints `minimise.tga` only. `lib.Icon` (`Media.lua:441-450`) has no alias table.
- Row 4: `testkit/test_prose.lua` has no ASCII or retired-section case. The kit's exclusion list (`testkit/prose_lists.lua:80-82`) reads `"docs/audits/", "docs/automated-tests/", "docs/perf-analysis/", "docs/reviews/", "docs/revendor/", "docs/superpowers/", "docs/investigations/"` and does not include `docs/api/`.
- Row 5: `LibKa0s/Perf.lua:23` reads `local NEEDS_CORE = 1`, and `:34` reads `local NEEDS_LIFECYCLE = 1`. `git log -S'NEEDS_' -- LibKa0s/Perf.lua` shows the last change at `22be9717` (2026-09-16).

## E8 — Raw event registrations in the payload (register row 6)

```
$ grep -nE 'RegisterEvent|RegisterUnitEvent' LibKa0s/*.lua | grep -vE 'SafeRegister|Unregister|:\s*--'
LibKa0s/OptionsCombat.lua:96:      f:RegisterEvent("PLAYER_REGEN_DISABLED")
LibKa0s/OptionsCombat.lua:97:      f:RegisterEvent("PLAYER_REGEN_ENABLED")
LibKa0s/OptionsCombat.lua:135:    f:RegisterEvent("PLAYER_REGEN_DISABLED")
LibKa0s/OptionsCombat.lua:136:    f:RegisterEvent("PLAYER_REGEN_ENABLED")
LibKa0s/OptionsRegistry.lua:140:  f:RegisterEvent("PLAYER_REGEN_ENABLED")
LibKa0s/WidgetsDropdown.lua:716:  m:RegisterEvent("GLOBAL_MOUSE_DOWN")
LibKa0s/Core.lua:563/613/621/630   (inside SafeRegisterEvent's own pcall'd helper)
```

These are the three sites the row names, and none is a fourth.

## E9 — Lint config (LK-52)

`.luacheckrc`:
- `:4`: `exclude_files = { "tests/_kit/" }`
- `:112`: *"-- `lib:New(descriptor)` keeps the colon form because that is how every host calls it, but its body"*
- `:121`: `ignore = { "212/self", "212/event", "432/self" }`
- `:132`: `files["tests/"] = {`

What the ignore suppresses: the same config with line 121 removed, written to the scratchpad and never to the repo:

```
$ sed '121d' .luacheckrc > <scratch>/luacheckrc.noignore
$ ka0s-bounded luacheck --config <scratch>/luacheckrc.noignore --codes . | grep -oE '\(W(212|432)\)' | sort | uniq -c
    145 (W212)
     67 (W432)
Total: 212 warnings / 0 errors in 457 files
```

The rule is `lint.md`: *"**MUST NOT** carry a top-level `ignore` at all (v2.127.0). **A top-level `ignore` is a blanket whatever codes it names**, because it reaches every file, `212/self` and `212/event` included"*.

## E10 — Line endings

```
$ tr -d '\r' < .gitattributes | grep -n '^\* text=auto eol=\(crlf\|lf\)$'
26:* text=auto eol=crlf
$ tr -d '\r' < .gitattributes | grep -nE '^\*\.(sh|py) text eol=lf$'
36:*.sh text eol=lf
37:*.py text eol=lf
$ tr -d '\r' < .gitattributes | grep -c ' binary$'
20
$ tr -d '\r' < .gitattributes | head -84 | diff - <canonical client body from line-endings.md:164-247> && echo "body identical"
body identical
$ tr -d '\r' < .gitattributes | tail -n +85 | wc -l
0
$ git ls-files -z | xargs -0 sh -c '<the prompt's byte-counting loop>' sh | tr -cd "\0" | wc -c
0
$ git ls-files | wc -l
9050
```

## E11 — Issue store (LK-40, LK-56)

```
$ gh issue list --state all --limit 200 --json number,title,state,labels   (131 issues)
  93 CLOSED state:done   10 CLOSED state:will-not-do   11 OPEN state:triaged   9 OPEN state:untriaged
   5 CLOSED state:triaged   3 CLOSED state:untriaged
```

**Closed with an open-only label:**

```
113	CLOSED	state:untriaged	DebugLogDiagnostics minor 13 exists in two versions (Verdict vs Feed): …
101	CLOSED	enhancement,state:untriaged	Compat: a shared container-group reader …
100	CLOSED	enhancement,state:triaged	Callout: pass onClose and onSettings through to the call-out's drag strip
 99	CLOSED	enhancement,state:triaged	DragHandleTip: a fallback placement for a strip whose rect reads secret
 97	CLOSED	enhancement,state:triaged	Skin: audit that every skin element applies by default …
 94	CLOSED	enhancement,state:untriaged	Footer: lay out only the shown marks …
 77	CLOSED	enhancement,state:triaged	Test kit: static check for globals missing on Retail or Forever …
 44	CLOSED	enhancement,state:triaged	WoW:F client support (collection-wide)
```

**Stale live docs, tracked:**

```
130	OPEN	state:untriaged	docs/adoption-prompt.md stops at v1.78.0
129	OPEN	state:untriaged	Re-run the consumer census: docs/api/CONSUMERS.md is stamped v1.109.0
```

**`will-not-do` issues:**
- #10, #21, #22, #23, #24, #25, #26, #49, #50 and #70.
- Only #22, *"Rename the minimise icon key"*, declines a rule (`localization-§5`), and register row 3 records it.
- No issue title carries a `[status]` prefix, and `docs/pending/` does not exist.

## E12 — Inventory

```
$ git ls-files 'LibKa0s/*.lua' | wc -l                    -> 110
$ grep -c '<Script' LibKa0s/LibKa0s.xml                     -> 110
$ grep -lE 'local MAJOR, MINOR = "LibKa0s-' LibKa0s/*.lua | wc -l   -> 30
$ lua5.1 -e '…dofile("tests/majors.lua")… count majors, files'      -> 30	110
$ (majors without NEEDS_CORE)  "LibKa0s-Core-1.0" "LibKa0s-Tooltip-1.0" "LibKa0s-TooltipBlock-1.0"
$ git ls-files 'LibKa0s/media/icons/*.tga' | wc -l          -> 5837
$ git ls-files 'LibKa0s/media/textures/*' | wc -l           -> 17
$ git ls-files 'LibKa0s/media/fonts/*' | grep -ciE '\.(ttf|otf)$'   -> 35
```

**`docs/releasing.md` against the tree** (LK-54 a). The script reads the step-2 paragraph's file list and compares it with the payload:

```
$ awk 'NR>=26 && NR<=60' docs/releasing.md | … | grep -oE '`[A-Za-z]+\.lua`' | sort -u | wc -l
107
$ ls LibKa0s/*.lua | xargs -n1 basename | sort | comm -23 - <that list>
GatherNodes.lua
Recipes.lua
RecipesForever.lua
$ git log --format='%h %ad %s' --date=short -- LibKa0s/Recipes.lua | tail -1
e96092c3 2026-12-04 feat(Recipes): LibKa0s-Recipes-1.0, recipe table and gather nodes moved from Item Search
```

- `docs/releasing.md:28` reads *"one hundred and seven, by their exact constant names: `MINOR` in `Core.lua`, …"*.
- `:590` reads *"**The library** is the inner `LibKa0s/` folder and nothing else — the one hundred and seven `.lua` files, the"*.

**README against `Options.lua`** (LK-54 b):
- `README.md:220` reads *"It also carries the one registry fixup that has to be the library's, because AceGUI's widget table is shared by every addon in the client."*
- `LibKa0s/Options.lua:291-292` reads *"The library re-registers no such type today: its media pickers are types of its own (OptionsMedia.lua)."*

## E13 — Prior findings closed

- **LK-28** (British spellings in the two adoption pages): the grep over `docs/adoption-prompt.md` and `docs/adoption-report.md` for *colour, grey, behaviour, centre, cancelled, judgement, licence, artefact, modelling, summarise, standardised* finds nothing.
- **LK-29** (*"44 lines"* headroom): `grep -n "44 lines\|42 lines" CLAUDE.md docs/automated-tests/RESULTS.md` finds nothing.
- **LK-39** (dead rungs):
  - `LibKa0s/Env.lua:62-63` reads `if C_AddOns and C_AddOns.GetAddOnMetadata then` / `return C_AddOns.GetAddOnMetadata(addonName, field)`.
  - `OptionsIdList.lua:502` reads *"`C_AddOns.IsAddOnLoaded`, and from minor 4"*.
  - No bare `IsAddOnLoaded(` or `GetAddOnMetadata(` call is left outside a member access.
- **LK-41** (`slash-commands.md:34`): `grep -rn 'slash-commands.md:34' LibKa0s/` finds nothing.
- **LK-42** (`LibKa0s-A-NN` ids): `grep -n 'LibKa0s-A-' CLAUDE.md` finds nothing.

## E14 — Citations of the standard (LK-43)

```
$ <live set, see scopes> | xargs -0 grep -noE '\b[a-z][a-z-]+-§[0-9]+' | wc -l
1111          (0 out of range against each section file's highest "### N." heading)
$ git ls-files 'docs/api/*' | grep /version- | xargs grep -noE '…' | <range check>
17 hits, all `compat-§1`, all in docs/api/Sim/ (compat has no numbered subsection)
$ ls docs/api/Sim/ | grep docs | sort -V | tail -1
version-6.3.11.4-docs.md
```

The live hit is `docs/api/Sim/version-6.3.11.4-docs.md:351`: *"through its own Compat table (compat-§1), so the simulator's whole reach into the host is one"*.

The section ranges come from `grep -oE '^### [0-9]+' standards/standards/<file>.md | sort -n | tail -1`, run in the sibling standard. `compat` has no such heading.

## E15 — Bare `path:line` citations in live docs (LK-45)

```
$ grep -noE '((LibKa0s|testkit|tests|tools)/[A-Za-z0-9_/.-]+|[A-Z][A-Za-z]+)\.(lua|py|sh|xml):[0-9]+' <live docs> | wc -l
51
      3 CLAUDE.md        9 DEPENDENCIES.md     18 docs/adoption-prompt.md
      1 docs/automated-tests/README.md        18 docs/releasing.md   2 docs/validate-seeds.md
(0 of them carry an @sha or <sha>: pin)
```

**Scope:** the live docs listed at the top of this file. `docs/api/CONSUMERS.md` is excluded: it is a census stamped with the version it measured, and it holds 427 host `file:line` cells.

**Seventeen of the 51 point into this repo:**
- `CLAUDE.md`: 3.
- `DEPENDENCIES.md`: 9.
- `docs/validate-seeds.md`: 2 (`Compat.lua:394`, `LibKa0s/VerdictClassData.lua:106-108`).
- `docs/automated-tests/README.md:76`: 1.
- `docs/adoption-prompt.md:972`: 1 (`LibKa0s/OptionsWidgets.lua:922`).
- `docs/releasing.md:889`: 1 (`LibKa0s/Media.lua:48`).

**One that has rotted:**
- `DEPENDENCIES.md:37` reads *"`## OptionalDeps` (`LibKa0s/ForeverDB.lua:23`), the major loads it on its first lookup"*.
- `LibKa0s/ForeverDB.lua:23` reads *"-- SkinnedFrom, VendorPrice and VendorPriceAt take Full's `drop`, `odrop`, `idrop`, `vend`, `skin`,"*.

## E16 — Shipped prose outside the prose gate (LK-46)

```
$ git ls-files 'LibKa0s/media' | grep -E '\.md$' | xargs grep -niF -f <testkit/prose_lists.lua BRITISH list> | grep -viE 'Ubuntu Font Licence|FONT LICENCE'
LibKa0s/media/fonts/FONTS.md:77:bundled and embedded, provided each copy carries the copyright notice and the licence.
LibKa0s/media/fonts/FONTS.md:91:Ltd." The licence grants no trademark rights; the face ships unchanged under its own name, and
LibKa0s/media/sounds/callout/female-bella/CREDITS.md:29: … The Centre   (a proper name: The Centre for Speech Technology Research; exempt)
```

`tests/test_prose.lua:56-57`: *"The listing does not recurse, so nothing under `media/` is scanned: it holds art, type and their upstream licenses, none of it this collection's prose."*

## E17 — README standards pointer (LK-53)

```
$ sed -n 3p README.md
Built to the **[Ka0s WoW Addon Standard](https://github.com/tusharsaxena/WowAddonStandards)**, v2.125.0,
$ git -C ../WowAddonStandards log -1 --format='%h %cd' --date=iso a390e6c
a390e6c 2026-12-04 12:02:35 +0530        # Merge …: standard v2.126.0
$ git log -1 --format=%ad --date=iso v1.128.0
2026-12-07 14:39:49 +0530
$ git show v1.128.0:README.md | sed -n 3p
… v2.125.0,
```

`docs/releasing.md` step 7 reads: *"**The standards pointer**, in `README.md`. … Check the README against the source, here, rather than leaving it to the next audit"*.

## E18 — Release bundles and branch names (LK-50, LK-51)

```
$ (manifest "release" fields) | sort -uV > a ; git tag | sort -V > b ; comm -23 b a | awk -F. '$2+0>=55'
v1.73.0 v1.75.1 v1.75.2 v1.92.0 v1.93.0 v1.94.0 v1.124.1
$ git log --merges --since=2026-10-07 --format='%h %ad %s' | grep -E 'Merge (branch )?.?(fix/|chore/|feat/drawer)'
2189d2e0 2026-12-02 Merge fix/2026-12-02-dragplace-secret-compare: v1.124.1, secret-safe number readers
c402acc6 2026-10-28 Merge chore/2026-10-28-skin-screenshots-vnn: skin screenshots in vN folders
99fb6625 2026-10-23 Merge branch 'fix/2026-10-23-sim-picker-step-delay' (LibKa0s v1.75.2: SimPanel minor 4)
54e2bcbc 2026-10-23 Merge branch 'fix/2026-10-23-sim-tooltips-pushed-loot' (LibKa0s v1.75.1: SimPanel minor 3)
7a0c24e7 2026-10-18 Merge feat/drawer-widget: v1.73.0, OptionsDrawer minor 1 (the drawer) and Options minor 29 …
$ git ls-tree -r --name-only v1.124.1 docs/automated-tests | grep manifest | tail -1
docs/automated-tests/20261201-093231/manifest.json         # v1.124.0's era; nothing newer at the v1.124.1 tag
$ git for-each-ref --format='%(objecttype)' refs/tags | sort | uniq -c
     17 commit
    138 tag            # the 17 lightweight tags are all v1.74.0 or older
```

## E19 — Media folder types (LK-55)

```
$ git ls-files LibKa0s/media | cut -d/ -f3 | sort | uniq -c
     52 fonts   5842 icons   362 sounds   17 textures   8 waypoint
$ git ls-files LibKa0s/media/waypoint
arrow-fill.tga faceted-overlay.tga flat-overlay.tga ground-body.tga ground-overlay.tga raised-overlay.tga raised-shadow.tga ridge-overlay.tga
```

- `layout.md` §3 reads *"Shipped media **MUST** live in **typed subfolders** under `media/`"*. It lists `media/logos/`, `media/screenshots/`, `media/fonts/`, `media/sounds/` and `media/textures/`.
- `library-stack-§7`'s `layout` row says *"`layout-§3`'s typed subfolder rule binds both `media/` folders it has"*.

## E20 — The `docs/superpowers/` store (U1; not filed)

```
$ ls docs/superpowers/plans docs/superpowers/specs
plans: … 2026-11-13-callout.md
specs: … 2026-11-27-libka0s-feed-design.md  2026-11-28-verdict-read-seam.md
```

The files newer than the previous audit (2026-10-07) are the three above. This run does not file them; see U1 in `02_DEVIATIONS.md`.
