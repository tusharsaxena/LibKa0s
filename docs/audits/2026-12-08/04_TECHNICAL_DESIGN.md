# 04 — Technical design

This design is keyed to the IDs in `02_DEVIATIONS.md`, and it changes nothing by itself.

The fixes fall into four groups:
- **A** is records only.
- **B** is the band's single home.
- **C** touches the payload, and so needs a release.
- **D** is process.

None of them opens a GitHub issue for a consumer's adoption decline. The owner asked for adoption declines to be collated in documentation instead: `docs/adoption-report.md` already lists, per consumer, *"what each declined"*, so that page is the home.

---

## A. Records and documents (no payload change, no release)

### LK-44 — Register evidence that no longer resolves

- **Files:** `CLAUDE.md` rows 2, 3 and 5 (`:74`, `:75`, `:77`).
- **Shape:**
  - Replace `LibKa0s/Media.lua:309` with `lib.Icon` (`LibKa0s/Media.lua`).
  - Replace `Media.lua:293-299` with "the `lib.Icon` doc comment's load-failure note".
  - Replace `Compat.lua:270` / `:289` with `lib.GetSpecialization` / `lib.GetSpecializationInfo` (`LibKa0s/Compat.lua`).
  - Qualify `WFP-LK-06` as "Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/` item `WFP-LK-06`".
- **Risk:** none. These are wording changes to ratified rows. The Decided dates do not move, because the decisions themselves do not change.

### LK-45 — Bare `path:line` citations in live docs

- **Files:** `CLAUDE.md`, `DEPENDENCIES.md`, `docs/releasing.md`, `docs/adoption-prompt.md`, `docs/validate-seeds.md` and `docs/automated-tests/README.md`.
- **Shape:** run one `/dev-copilot:sync-docs` pass over the 51 hits.
  - **In-repo citations** become path plus symbol, for example `testkit/loader.lua`, `makeEnv` / `setfenv`.
  - **Cross-repo present-tense citations** become `Repo path` plus symbol.
  - **Historical cross-repo citations**, such as the dated release narratives in `docs/releasing.md`, are pinned as `Repo@<sha>:path:line`.
- **Rotted citation:** `DEPENDENCIES.md:37` currently cites a comment line. Re-derive what it should name (the `## OptionalDeps` statement in ForeverDB's header) before rewording it.
- **Overlap:** this pass absorbs LK-44's three citations if both land together.

### LK-53 — README standards pointer

- **File:** `README.md:3`.
- **Shape:** at the next release, step 7 moves the pointer to the standard current at that time (v2.127.0 or later).
- **Before moving it,** read the v2.126.0 and v2.127.0 entries for library-binding changes. The two known ones are lint's top-level-`ignore` ban (LK-52) and the `docs/superpowers/` shape (U1).

### LK-54 — Payload inventory in `docs/releasing.md` and the README

- **`docs/releasing.md:28` (step 2):** add `MINOR` in `Recipes.lua`, and the data and gather minor constants in `RecipesForever.lua` and `GatherNodes.lua`. Take their exact names from `tests/majors.lua:85-86`, which carries `__dataMinor` and `__gatherMinor` as the probe fields.
- **Both counts (`:28` and `:590`):** replace "one hundred and seven" with a rule — "every file `tests/majors.lua` lists". If a count is kept, date it.
- **`README.md:220`:** delete the clause *"It also carries the one registry fixup that has to be the library's …"*, or rewrite it to say what `Options.lua:290-292` says.

### LK-56 — Stale `CONSUMERS.md` and `adoption-prompt.md`

- **Shape:** triage #129 and #130, which are untriaged today.
- **No second tracker.** The re-run of the consumer census and the refresh of the adoption prompt go through those issues.

### LK-40 — Closed issues carrying an open-only label

- **Shape:** relabel #44, #77, #97, #99, #100, #94, #101 and #113 with `gh issue edit <n> --remove-label state:<x> --add-label state:done`. Use `state:will-not-do` wherever an issue's close comment records a decline.
- **Pacing:** space the calls out, to stay clear of the GitHub API's secondary rate limits.

---

## B. One home for the band (LK-17d, LK-47, LK-48, LK-49)

All four come from one practice: band rulings are authored in two places, `CLAUDE.md`'s band prose and `RESULTS.md`'s Disposition column, so neither home ever goes red when the other moves. They stay four roots because each one fails a different MUST and has its own fix. They should still land in **one change**, because the target state is a single one.

### Target state

- **Band dispositions.** `docs/automated-tests/RESULTS.md`'s Disposition column is the only band ruling (`automated-tests-§4`). Each cell is one of three things:
  - *peel next* (seam named);
  - *accepted, why, trigger*, carried at most three release runs;
  - *already tracked as `<register row Rule + file>` / `#NN`*.
- **The cap census.** `CLAUDE.md` `### Files over the 1500-line cap` keeps the census itself: its rules, the gate wiring and "Nothing is over the cap today", dated.
- **History.** The dated peel history (`CLAUDE.md:139-560`) is history. Shorten it to a pointer at the changelog and the release bundles, or leave it in place as a dated record that **no cell defers to**. Either way, no `RESULTS.md` cell may say *"ruled in `CLAUDE.md`'s band census"*.
- **Register references.** Register rows are named by their Rule and the file they track, never by an ordinal ("the tenth row").

### Per-ID changes

- **LK-49:**
  - Rewrite every `RESULTS.md` cell that defers to `CLAUDE.md`. Cells are authored, so editing them is the sanctioned boundary.
  - Fix OptionsTabs' seam to "the tab paint", Sim's and `test_verdict_kernel`'s "not yet in census" notes, and the three "tenth row" references (`RESULTS.md:310`, `:314`, `:315`; `CLAUDE.md:267`, `:285`).
  - Update or remove `test_feed_style`'s 1213.
- **LK-17d:**
  - **`test_media`:** "already tracked as #128".
  - **Callout:** its seam (the animations section) peels next, because the file is a payload file and a peel is a release. Otherwise convert it to a tracker: add it to the payload band row, register row 8, with its trigger.
  - **`test_verdict_kernel`:** it is a suite, so peeling it is not a release. Peel the WoW Forever list section to its own suite (the seam its cell names), or track it.
- **LK-48:** rule all five entries.
  - **IconBrowser:** "already tracked as #128".
  - **ForeverDB, WaypointArrow, Sim:** a peel or an accepted-with-new-trigger ruling each. All three are payload files, so a peel is a release.
  - **`test_feed_style`:** its trigger has fired, and it is a suite, so peel the #43 cases to their own suite (no release).
- **LK-47:** peel `Skin.lua` on its named seam (the frame registry and the repaint, to a secondary file paired on the Skin shell). Otherwise re-rule row 8 for Skin with a new trigger and a new Decided date, and record why. Doing neither leaves row 8 asserting a deviation whose own terms ended on 2026-11-08.

### Risk

- **Payload peels** (Skin, Callout, IconBrowser and the rest) each add a shipped file, a `LibKa0s.xml` row, a minor and a pairing guard. Each therefore triggers a re-vendor into every consumer, per *"A peel here is a release"*.
- **Batching:** put them in one release so consumers re-vendor once.
- **Suite peels** (`test_feed_style`, `test_verdict_kernel`, `test_media`) need no release.

---

## C. Payload changes (one release)

### LK-46 — *licence* in `FONTS.md`

- **Text:** in `LibKa0s/media/fonts/FONTS.md:77` and `:91`, change "the licence" to "the license". Keep "Ubuntu Font Licence 1.0" verbatim, because it is a proper name.
- **Gate:**
  - Extend `tests/test_prose.lua`'s scan to `LibKa0s/media/**/*.md`. Today the listing does not recurse.
  - Add a `RATIFIED` entry for `licence` scoped to the proper name in `FONTS.md`, and for `centre` in the voice packs' `CREDITS.md` ("The Centre for Speech Technology Research").
  - Correct the comment at `tests/test_prose.lua:56-57`.
- **Falsification:** the new case needs a `-- red under:` comment, per `testing-§12`.
- **Release impact:** no `.lua` minor moves for the text edit, but `media/` is in the payload, so the release notes name it.

### LK-52 — Top-level `ignore`

- **File:** `.luacheckrc:121`.
- **Shape:** delete the line, then add per-file stanzas for exactly the files that report W212 (`self`/`event`) or W432 (`self`). The comment at `:112-120` moves beside the first stanza that needs it.
- **Count:** 212 warnings are suppressed today (145 W212, 67 W432).
- **Scope check:** do not let the per-file stanzas grow into a list of every payload file. If the W212 `self` set is near-universal across the `lib:New` majors, that is the convention the comment describes, and the right fix may be the code itself (`lib.New(descriptor)` rather than `lib:New`). Do not change that without the owner's go-ahead, because it is a public calling convention.
- **Gate:** `luacheck .` must read 0/0 with no top-level `ignore`.

### LK-43 — `compat-§1` in the live Sim document

- **Shape:** in `docs/api/Sim/version-6.3.11.4-docs.md:351`, change `compat-§1` to bare `compat`. This is the live document for the current version, so the edit is permitted. The 16 superseded documents are not touched.
- **Release impact:** no minor bump is needed for a doc-only fix.

### LK-55 — `media/waypoint/`

- **Option 1:** move the 8 TGAs to `LibKa0s/media/textures/waypoint/` in the next WaypointArrow minor, along with the path constant and the README row (`README.md:212` lists `media/waypoint/`). Consumers receive it through the whole-folder re-vendor.
- **Option 2:** take U2 upstream so that `library-stack-§8` names `waypoint/`.
- **Choice:** the owner's.

---

## D. Process (LK-50, LK-51)

- **LK-50:**
  - **Never cut a tag without its release bundle.** For patch releases, the side-lane `fix/` merges must still run `docs/releasing.md` step 7: `tests/_kit/run-automated-tests.sh --release <X.Y.Z>`, then `ANALYSIS.md`, then the tag.
  - **No backfill.** Do not backfill bundles for the seven tags: the bundles would be measured on a different tree.
  - **Name the gap.** The next release's `ANALYSIS.md` names the seven missing tags.
- **LK-51:** name side-lane branches `feat/<YYYY-MM-DD>-<topic>`, patch releases included. History is not rewritten.

---

## Ordering constraints

1. **Group A goes first.** It is records only and has no dependencies. LK-44 and LK-45 land together.
2. **Group B goes next.** Its `RESULTS.md` and `CLAUDE.md` edits land in one commit, after any suite peels, so the figures they quote are the measured ones. Payload peels from B join group C's release.
3. **Group C is one release.** It moves the README pointer (LK-53), runs the release bundle, writes `ANALYSIS.md`, and only then cuts the tag (LK-50). It is cut from a `feat/<date>-<topic>` branch (LK-51).
