# 05 — Execution plan

This plan follows the technical design (`04_TECHNICAL_DESIGN.md`) step by step. Every step is tied to IDs in `02_DEVIATIONS.md`.

The figures quoted below are the ones in `02_DEVIATIONS.md` and `03_EVIDENCE.md`: 16 roots, 15 MUST failures, 212 suppressed lint warnings, 51 bare citations, 7 tags with no release bundle, and 8 mislabeled issues.

**Three rules hold for every step:**
- **No new issues for adoption declines.** No step opens a GitHub issue for a consumer's adoption decline. Any adoption decline found while executing is added to `docs/adoption-report.md`, the collated list the owner reviews.
- **Green gate.** `lua tests/run.lua` (bounded) and `ka0s-bounded luacheck .` must both pass before each commit.
- **Frozen bundles.** Frozen bundles are never edited.

---

## Sprint 1 — Records (no release)

- [ ] **1.1 (LK-44).** In `CLAUDE.md` rows 2, 3 and 5:
  - Cite `lib.Icon` and `lib.GetSpecialization` / `lib.GetSpecializationInfo` by symbol.
  - Qualify `WFP-LK-06` with Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/`.
  - Leave every Decided date unchanged.
- [ ] **1.2 (LK-45).** Run `/dev-copilot:sync-docs` over the 51 bare `path:line` hits in the six live docs.
  - In-repo citations become path plus symbol. Cross-repo citations become `Repo path` plus symbol, or `Repo@<sha>:path:line` for history.
  - Re-derive `DEPENDENCIES.md:37` before rewording it.
  - **Check:** re-run E15's grep. It must return 0 for unpinned in-repo hits.
- [ ] **1.3 (LK-54).** In `docs/releasing.md` step 2, add `Recipes.lua`, `RecipesForever.lua` and `GatherNodes.lua` with their minor constants.
  - Replace "one hundred and seven" at `:28` and `:590` with a rule.
  - Delete or rewrite the registry-fixup clause at `README.md:220`.
  - **Check:** re-run E12's `comm`. It must print nothing.
- [ ] **1.4 (LK-43).** Change `compat-§1` to `compat` in `docs/api/Sim/version-6.3.11.4-docs.md:351`.
  - **Check:** E14's range check over the live documents must report 0 hits.
- [ ] **1.5 (LK-40).** Relabel #44, #77, #97, #99, #100, #94, #101 and #113 with `gh issue edit` (to `state:done`, or `state:will-not-do` where the close was a decline), spacing the calls out.
  - **Check:** `gh issue list --state closed --label state:triaged` and the same query for `state:untriaged` must both be empty.
- [ ] **1.6 (LK-56).** Triage #129 and #130. Add no other tracker.

## Sprint 2 — One home for the band (no release for suite peels)

- [ ] **2.1 (LK-48, LK-17d).** Peel the suites whose triggers fired or whose acceptance is spent, each as a pure move:
  - `tests/test_feed_style.lua`: the #43 cases to a suite of their own.
  - `tests/test_verdict_kernel.lua`: the WoW Forever list section to a suite of its own.
  - Optionally, `tests/test_media.lua`: the font inventory and license section.
  - **Check:** the case total is unchanged, and the gate is green.
- [ ] **2.2 (LK-49, LK-17d, LK-48).** Rewrite the Disposition cells in `docs/automated-tests/RESULTS.md`:
  - No cell defers to `CLAUDE.md`'s band census.
  - Point IconBrowser and `test_media` at #128.
  - Fix OptionsTabs' seam (the tab paint).
  - Drop the "not yet in census" notes (`:313`, `:319`).
  - Replace each "the tenth row" (`:310`, `:314`, `:315`) with the Rule and the file.
  - Rule ForeverDB, Sim and WaypointArrow: peel next, or accepted with a new trigger.
- [ ] **2.3 (LK-49).** In `CLAUDE.md`, fix "the tenth register row" / "the tenth row" (`:267`, `:285`).
  - Keep `### Files over the 1500-line cap` as the census, with a dated "nothing over the cap".
  - Reduce the band prose (`:139-560`) to dated history that no cell defers to.
- [ ] **2.4 (LK-47).** Decide what happens to `LibKa0s/Skin.lua`.
  - **Peel:** schedule it in Sprint 3's release.
  - **Re-rule:** edit register row 8 with a new trigger and a new Decided date, and record the reason.
- [ ] **2.5 (LK-17d).** Decide what happens to Callout.
  - **Peel:** the animations section, in Sprint 3.
  - **Track:** add it to register row 8 with its trigger.

## Sprint 3 — One payload release, on `feat/<YYYY-MM-DD>-<topic>`

- [ ] **3.1 (LK-52).** Delete `.luacheckrc:121` and add per-file `ignore` stanzas for the files that report W212 or W432.
  - Move the justification comment beside the first stanza that needs it.
  - **Check:** `luacheck .` is 0/0 and `grep -n '^ignore' .luacheckrc` is empty.
- [ ] **3.2 (LK-46).** Change "the licence" to "the license" at `LibKa0s/media/fonts/FONTS.md:77` and `:91`.
  - Extend `tests/test_prose.lua` to scan `LibKa0s/media/**/*.md`, with `RATIFIED` entries for the two proper names.
  - Correct the comment at `:56-57`, and add a `-- red under:` comment to the new case.
- [ ] **3.3 (LK-55).** Either move `LibKa0s/media/waypoint/` to `media/textures/waypoint/` (WaypointArrow minor, path constant, `README.md:212`), or file U2 upstream and record the choice.
- [ ] **3.4 (LK-47, LK-17d, LK-48).** Make whichever payload peels Sprint 2 decided: Skin, Callout, and any of ForeverDB, IconBrowser, WaypointArrow or Sim.
  - Each peel brings its new file, `LibKa0s.xml` row, minor, pairing guard, `tests/majors.lua` row, API document and regenerated manifest.
- [ ] **3.5 (LK-53).** Run `docs/releasing.md` step 7.
  - Move `README.md:3` to the current standard (v2.127.0 or later), after reading the v2.126.0 and v2.127.0 changelog entries.
- [ ] **3.6 (LK-50, LK-51).** Finish the release in order:
  - With the tree clean, run `tests/_kit/run-automated-tests.sh --release <X.Y.Z>`.
  - Write `ANALYSIS.md`, naming the seven tags with no release bundle (v1.73.0, v1.75.1, v1.75.2, v1.92.0, v1.93.0, v1.94.0 and v1.124.1).
  - Then the tag, on the owner's go-ahead.
  - Merge into `master` with `--no-ff`.
  - Re-vendor the consumers per step 8.

## Standing process (LK-50, LK-51)

- [ ] **4.1** No tag without its release bundle. This holds for patch releases too.
- [ ] **4.2** Every feature branch is named `feat/<YYYY-MM-DD>-<topic>`.

## Done when

- **Re-audit:** a re-audit against the then-current standard files none of LK-17d or LK-40 to LK-56.
- **Watch list:** every band cell carries one of the three dispositions.
- **Register:** no register row has a fired trigger or a citation that fails to resolve.
- **Lint:** `luacheck .` is 0/0 with no top-level `ignore`.
