# 01 — Current state

**Repository:** LibKa0s, branch `feat/2026-12-08-collection-sweep`, HEAD `e61a8c7c` (clean tree), payload v1.128.0.
**Audited against:** Ka0s WoW Addon Standard **v2.127.0 (2026-12-07)**.
**Standard source:** sibling checkout `../WowAddonStandards` at `969d90b85ff0d81d1f0e1d3cd3eb2d8ef96cd27f`.
All three sibling checks passed:
- `git status --porcelain` printed nothing.
- `rev-parse HEAD` equals `ls-remote origin refs/heads/master` (`969d90b…`).
- No network copy was fetched, so there was nothing to `diff -rq` against.

The playbook (`AUDIT.md`), the index (`standards/STANDARDS.md`) and all 32 section files under
`standards/standards/` were read from that tree.

**Repo kind:** **Ka0s-owned library repo.**
- `dev-copilot-profile` reported `profile=wow kind=library`.
- `standards/ADDONS.md` lists LibKa0s in the library table.
- The repo has no root `.toc`, and it ships a client-bound Lua payload (`LibKa0s/`) that addons vendor into `libs/`. That matches `AUDIT.md` step 1's discriminator.
- The detector and the table agree.

**Rule set:** `library-stack-§7`'s three applicability lists (*Applies, unchanged*; *Does not
apply*; *Applies, read for a library repo*), plus its *Substitutes*. Sections on *Does not apply*
produce no entries here:
- `documentation-§1`/`§2`/`§3`;
- `toc-file`, `options-ui`, `slash-commands`, `preview-mode`, `launcher`, `savedvariables` and `packaging`.

Subsections that no list names apply unchanged. That covers `testing-§2`–`§8` and `§12`–`§15`,
`localization-§1`–`§4`, `§6` and `§7`, and `documentation-§9`.

**Prior run:** `docs/audits/2026-10-07/`, against v2.76.1. **Prefix:** `LK-` (stable since 2026-08-05).

---

## Layout (`layout`, read for a library)

- **Ship payload:** `LibKa0s/`, which holds 110 `.lua` files, `LibKa0s.xml`, `LICENSE` and `media/`.
- **The rest of the repo:**
  - `testkit/` is the harness. It is vendored here into `tests/_kit/` and into every consumer's `tests/_kit/`.
  - `tests/` holds the suite. `tools/` holds the generators.
  - `docs/` and the root `media/` (`logos/`, `screenshots/`).
- **Authored Lua:** 457 tracked `.lua` files outside `libs/` and `tests/_kit/`.
- **Over the 1500 cap:** none.
- **In the 1000–1500 band:** 15 files (E3).
- **Generators:** `tools/` holds `artwork/*.py`, `seeds/*.py`, `gen-api-members.lua`, `prune-icons.lua`, `glyph_safe_set.py` and `skin_gallery.py`. None of them is in the payload.
- **`media/` folders:**
  - The payload's `LibKa0s/media/` has `fonts/` (52 files), `icons/` (5,842), `sounds/` (362), `textures/` (17) and `waypoint/` (8). `waypoint/` is named for its feature rather than its asset type (LK-55).
  - The root `media/` has `logos/` and `screenshots/`.

## Library stack (`library-stack`)

- **Majors:** thirty LibStub majors across 110 files.
  - `tests/majors.lua` resolves to `30 110`.
  - `LibKa0s.xml` lists 110 scripts.
  - `library-stack-§7` at v2.127.0 states *"thirty LibStub majors across one hundred and ten files"*.
  - The README says *"There are thirty LibStub majors"*.
  - All four agree (E12).
- **Core floor:** 27 of the 30 majors floor on Core (`NEEDS_CORE`). The three without a floor are Core, Tooltip and TooltipBlock, which matches `library-stack-§7`'s inter-module paragraph.
- **API documents:** every major has its API document and member manifest for its live version. `docs/api/` holds one folder per major, 30 in all, plus `testkit`. The versioning suite gates this (E2).
- **`library-stack-§9`:** the payload registers only types it defines itself (`Ka0sMedia_*` in `OptionsMedia.lua`, behind a version check). `Options.lua:290-292` states that the library re-registers no type someone else defined. The rule therefore has no instance.
- **`library-stack-§5`/`§6`:** no fork of an Ace library is in the payload. EllesmereUI is read only in `SkinEUI.lua`, scoped to that one file by `.luacheckrc`.

## Testing (`testing-§1`, `§9`, `§10`, `§11`)

- **Headless suite:** `lua tests/run.lua` (through `ka0s-bounded`) gave **5993 passed, 0 failed, 4 skipped, 5997 total**, exit 0. The same figures came back under `KA0S_KIT_CLIENT=forever`.
- **Kit:** revision **71** (`tests/_kit/framework.lua:20`).
- **Kit sync:** `diff -r testkit tests/_kit` is empty. `tests/test_kitsync.lua` gates the copy.
- **Kit gates wired:** `test_eol`, `test_layout_cap`, `test_lizard_sighted` and `test_toc_paths` (`tests/run.lua:131-145`). The last one is a declared skip, because the repo has no root `.toc`.
- **Prose gate:** the kit's `test_prose` is declined in favor of this repo's own copy. That decline is register row 4, and the inventory reports it as a skip.
- **Seed tools:** `python3 -m pytest -q tools/seeds` passed 64 (E2).

## Lint (`lint`)

- `luacheck .` reports **0 warnings / 0 errors in 457 files**.
- `exclude_files = { "tests/_kit/" }` (`.luacheckrc:4`), the only exclusion.
- The harness global sits in `files["tests/"]` (`.luacheckrc:132-134`).
- **A top-level `ignore = { "212/self", "212/event", "432/self" }` is at `.luacheckrc:121`.** v2.127.0 forbids any top-level `ignore`. Without it the tree reports 212 warnings: 145 W212 and 67 W432 (LK-52).

## Automated tests (`automated-tests`)

- **Runner:** vendored at `tests/_kit/run-automated-tests.sh`.
- **Store:** `docs/automated-tests/` holds 218 run bundles, `README.md` and `RESULTS.md`.
- **Newest bundle:** `20261207-143532`, the v1.128.0 release.
  - Commit `f97e370`, clean tree. HEAD is 2 commits past it, and both commits are docs-only release-record commits (E4).
  - lint pass, tests pass, perf `skip` (no `tests/perf.lua`), complexity pass.
  - Complexity figures: 0 warnings, max CCN 15, 19,429 functions, `blindFiles` 0, `crashedFiles` 0, 15 band files, 0 over the cap.
- **Re-measured today:** the complexity suite, run with `--no-bundle`, reproduces the same figures exactly. There is no drift.
- **Watch list:** 15 band rows.
  - 7 are *Tracked* by register rows 7 and 8.
  - 3 are *Accepted*: Callout, `tests/test_media.lua` and `tests/test_verdict_kernel.lua`. All three are past the three-release shelf life (LK-17d).
  - 5 are *On notice, unruled*: ForeverDB, IconBrowser, Sim, WaypointArrow and `tests/test_feed_style.lua` (LK-48).
- **Second disposition home:** a band census in prose sits in root `CLAUDE.md` (`:108-560`). It disagrees with `RESULTS.md` in several places (LK-49).
- **Release bundles:** 7 tags since v1.55.0 have no release bundle (LK-50). Every release bundle from v1.56.0 on carries an `ANALYSIS.md`.

## Line endings (`line-endings`)

`.gitattributes` is present.
- **Pin:** `* text=auto eol=crlf`, at `:26`.
- **Carve-outs:** `*.sh text eol=lf` and `*.py text eol=lf`, at `:36-37`.
- **Binary rules:** 20 lines marked `binary`.
- **Body:** the 84-line body is byte-identical to `line-endings-§5`'s client-bound canonical body (with CR stripped). There is no tail and no appendix.
- **Working tree:** check (e) reports **0** of the 9,050 tracked files disagreeing with the pin.
- **Gate:** the `test_eol` kit gate is wired and green.

## Versioning and git (`versioning-git`)

- **Tags:** 155 tags. 138 are annotated; the 17 lightweight tags are all from v1.74.0 or earlier.
- **File minors:** they run on their own axis. `tests/test_versioning.lua` checks the changelog version block.
- **Branch names:** 5 branches merged since the last audit are not named `feat/<YYYY-MM-DD>-<topic>` (LK-51).

## Root documents (the library's *Substitutes*)

- **`CLAUDE.md`** (614 lines):
  - `## Standards compliance (read first)` at `:41`.
  - `## Documented deviations` at `:69`, eight rows at `:73-80`, with the nested `### Files over the 1500-line cap` at `:108`.
  - `## Documentation map` at `:561`.
  - `## The green gate` at `:595`.
- **`README.md`:** points at the standard at **v2.125.0** (`README.md:3`), two versions behind the current v2.127.0 (LK-53).
- **`DEPENDENCIES.md`:** present. It names lua5.1, luacheck, ka0s-bounded, lizard, git, the POSIX tools, Python 3, pytest, Pillow, NumPy, fontTools, resvg-py and the GitHub CLI.
- **`CHANGELOG.md`:** present, as a library root requires.
- **No `TODO.md`** (`documentation-§4`).

## The documentation map (Substitute 4)

- **Live docs:** 10 `.md` files sit under `docs/` outside the frozen and generated stores. Each has a row, and every row resolves.
- **Frozen and generated stores**, named once each: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`, `docs/adoption/`, `docs/superpowers/` and `docs/seed-research/`.
- **`docs/api/`:** it has a directory row, and `docs/api/CONSUMERS.md` has its own row.
- **Stale pages, tracked by open issues:** `docs/api/CONSUMERS.md` (stamped v1.109.0, #129) and `docs/adoption-prompt.md` (stops at v1.78.0, #130). See LK-56.

## Deviation register and issue store (`audit-review-history`)

**Register:** eight rows, `CLAUDE.md:73-80`.
- 4 rows on `localization-§5`.
- 1 on `compat`.
- 1 on `events-frames-taint-§1`.
- 2 on `automated-tests-§4`, the band trackers.

**Each row was evaluated against the tree** (E7):
- Row 8's trigger has fired for `Skin.lua` (LK-47).
- Rows 3 and 5 cite `file:line` evidence that has rotted, and row 2 cites an unqualified id that this repo's own changelog uses for two different items (LK-44).
- Rows 1, 4 and 6 hold, as do row 7 and row 8's other two files.

**Issue store:** 131 issues, read with `gh issue list --state all --limit 200 --json …`.
- 93 closed with `state:done`.
- 10 closed with `state:will-not-do`.
- 20 open: 11 `state:triaged` and 9 `state:untriaged`.
- 8 closed issues still carry an open-only label (LK-40).
- No `[status]` title prefix, and no `docs/pending/LEDGER.md`.

**`will-not-do` issues:** none declines a binding MUST or SHOULD without a register row. #22, the `minimise` key, is covered by row 3.

## Other sections that bind, in brief

- **`compat`:** the 2026-10-07 dead rungs are gone.
  - `Env.lua:62-63` now reads `C_AddOns.GetAddOnMetadata`.
  - `OptionsIdList.lua:502` now reads `C_AddOns.IsAddOnLoaded`.
  - The only bare version-variant spell reads are in `Compat.lua`.
- **`events-frames-taint`:**
  - Raw `RegisterEvent` calls are still the three sites register row 6 names: `OptionsCombat.lua:96-97` and `:135-136`, `OptionsRegistry.lua:140`, `WidgetsDropdown.lua:716`. Everything else goes through `Core.SafeRegisterEvent`.
  - No `SendChatMessage` and no `macrotext` (`§11`).
  - The 12 `hooksecurefunc` calls all hook a method on a frame, a widget or AceGUI, and none hooks a named FrameXML global (`§9`).
- **`architecture`:** no `Ka0s_` bus message literal appears in the payload.
- **`localization-§5`:** this repo's prose gate is green. Two lines of authored prose in the shipped `LibKa0s/media/fonts/FONTS.md` sit outside the gate's scan and use *licence* (LK-46).
- **`localization-§7`:** the glyph guard and the payload's non-ASCII case (`tests/test_prose.lua`) are green.
- **`documentation-§6`:**
  - The live set holds 1,111 `filename-§N` citations, none out of range.
  - The live Sim API document cites `compat-§1`, and `compat` has no numbered subsections (LK-43).
  - The live docs hold 51 bare `path:line` citations (LK-45).
- **`documentation-§9`:** the library has no source-folder Lua, so the rule has no instance.
