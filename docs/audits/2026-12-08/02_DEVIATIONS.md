# 02 — Deviations

**Standard:** v2.127.0 (2026-12-07).
**Prefix:** `LK-`, stable since 2026-08-05. New IDs start at `LK-43`.
**Rule set:** `library-stack-§7`'s applicability lists (see `01_CURRENT_STATE.md`). Sections on the *Does not apply* list produce no entries.

## Counts, with their basis

- **Headline tally (root deviations only): 16.**
- **Total including `derived from` dependents: 16.** There are no dependents, because each root has its own fix.
- **By impact grade:**

  | Grade | Roots | Including dependents |
  |---|---|---|
  | High | 0 | 0 |
  | Medium | 0 | 0 |
  | Low | 14 | 14 |
  | Info | 2 | 2 |

- **MUST failures: 15**, the same with or without dependents. `LK-45` is a SHOULD.
  - Two of the MUST failures are Info: `LK-40`, and `LK-56`, which is already tracked in the issue store.
- **No player can reach any of these.**
  - Each one is a record, a document, a lint config, a branch name or a folder name, so every grade is Low or Info.
  - Each entry still names the rule it fails.
- **Recorded (accepted) deviations: 8.** These are the register rows at `CLAUDE.md:73-80`, and both tallies exclude them.
- **Prior run (2026-10-07):** 7 roots, 7 including dependents (Low 6, Info 1).
  - **Closed since:** `LK-28`, `LK-29`, `LK-39`, `LK-41` and `LK-42` (E13).
  - **Recurring:** `LK-17d` and `LK-40`, with new members.
  - **New this run:** `LK-43` to `LK-56`.

---

## Root deviations

| ID | Section | Grade | MUST? | Deviation | Fix direction |
|---|---|---|---|---|---|
| **LK-17d** | `automated-tests-§4` (*MUST NOT carry an entry as accepted indefinitely*), anti-pattern #53 | **Low** | MUST | **Three band entries have read *Accepted* past three consecutive release runs.** None of them points at a tracked deviation with an ID and an owner. The three are `tests/test_media.lua` (`RESULTS.md:318`), `LibKa0s/Callout.lua` (`:305`) and `tests/test_verdict_kernel.lua` (`:319`). By the manifests' `release` fields, `test_media` has carried it across **41** release versions since v1.85.0, Callout across **20** since v1.109.0, and `test_verdict_kernel` across **10** since v1.119.0. `test_media`'s own trigger has also fired: it is 1117 lines against its trigger of 1100. Open issue #128 (*Peel or re-rule IconBrowser.lua and tests/test_media.lua past their size triggers*) is a tracker for it, but the cell does not point at it. **This recurs from 2026-10-07.** Those members went to register row 7 and are compliant now; the shape has come back for new files. | For each of the three, peel it on the seam its cell already names, or convert it into a tracker (a register row with an owner, or an issue) and rewrite the cell as *already tracked as …*. Point `test_media`'s cell at #128 now. |
| **LK-40** | `audit-review-history` (*Pending-audit decisions live in GitHub issues*) | **Info** | MUST | **Eight closed issues carry an open-only status label.** #44, #77, #97, #99 and #100 are `CLOSED` and labeled `state:triaged`. #94, #101 and #113 are `CLOSED` and labeled `state:untriaged`. A label query now disagrees with the issue state. **This recurs from 2026-10-07.** The issues named then (#32, #33, #37, #39) were relabeled, and new ones have taken their place. | Relabel each one `state:done`, or `state:will-not-do` where the close was a decline. Space the eight `gh issue edit` calls out. |
| **LK-43** | `documentation-§6` (an out-of-range reference is the MUST half) | **Low** | MUST | **The live Sim API document cites `compat-§1`.** `docs/api/Sim/version-6.3.11.4-docs.md:351` is the current Sim version's document. `compat` is one of the eleven section files with no numbered subsections, so any `compat-§N` is out of range by construction. The same string sits in 16 superseded Sim documents. Those are frozen and are not filed. | Write bare `compat` in the next Sim document. The current document is the live one, so it may also be corrected in place. Leave the superseded documents as they are. |
| **LK-44** | `audit-review-history` (*every evidence id the row cites is resolved*) | **Low** | MUST | **Three register rows cite evidence that no longer resolves.** **Row 3** (`CLAUDE.md:75`) points at `LibKa0s/Media.lua:309` for the path build and `Media.lua:293-299` for the cost. Today the path build is at `:446`, and `:293-299` is the underline-texture comment. **Row 5** (`:77`) points at `LibKa0s/Compat.lua:270` and `:289` for Compat's spec pair. Those functions now open at `:351` and `:370`. **Row 2** (`:74`) cites `WFP-LK-06` without naming its bundle. This repo's own `CHANGELOG.md` uses that id for two different things: *"The static missing-globals gate (`WFP-LK-06`, LibKa0s#77)"* at `:1257`, and *"`WFP-LK-06` (the icon alias for the `minimise` key) is deferred"* at `:1280`. Each row's reasoning still holds and no trigger here has fired, but the citations now lead somewhere else. | Cite by symbol (`lib.Icon`, `lib.GetSpecialization`, `lib.GetSpecializationInfo`), never by line. Qualify `WFP-LK-06` with its bundle (Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/`) or cite the commit. |
| **LK-45** | `documentation-§6` (*Citing the repo's own code*, *Citing another repo's code*) | **Low** | SHOULD | **51 bare `path:line` citations sit in six live docs, none pinned to a commit.** By file: `CLAUDE.md` 3, `DEPENDENCIES.md` 9, `docs/releasing.md` 18, `docs/adoption-prompt.md` 18, `docs/validate-seeds.md` 2 and `docs/automated-tests/README.md` 1. Seventeen point into this repo's code. The rest point into consumer repos with no `Repo@<sha>`. Some have already rotted. `DEPENDENCIES.md:37` cites `LibKa0s/ForeverDB.lua:23` for the `## OptionalDeps` statement, but that line is a comment about `SkinnedFrom`. The three in `CLAUDE.md` are `LK-44`'s, counted here as well. | Run one `/dev-copilot:sync-docs` pass that converts each in-repo citation to path plus symbol, and each cross-repo one to `Repo path` plus symbol (present tense) or `Repo@<sha>:path:line` (history). |
| **LK-46** | `localization-§5` | **Low** | MUST | **Two lines of authored prose in the shipped payload use *licence*.** They are `LibKa0s/media/fonts/FONTS.md:77` (*"the copyright notice and the licence"*) and `:91` (*"The licence grants no trademark rights"*). The proper name *Ubuntu Font Licence* is third-party and exempt; these two generic uses are not. The prose gate skips them. `tests/test_prose.lua:56-57` says the listing does not recurse because `media/` holds *"art, type and their upstream licenses, none of it this collection's prose"*. `FONTS.md` is this collection's record of each face, and it ships into every consumer. | Change both to *license* and keep the proper name verbatim. Bring `LibKa0s/media/**/*.md` into `tests/test_prose.lua`'s scan, with the proper-name exemption written as a `RATIFIED` entry, and correct the comment at `:56-57`. |
| **LK-47** | `audit-review-history` (*a trigger that has already fired ended the deviation*) | **Low** | MUST | **Register row 8's re-check trigger has fired for `LibKa0s/Skin.lua`.** The row (`CLAUDE.md:80`) gives Skin.lua a *"trigger: 1100 lines"* and says *"Any of the three reaches its trigger, and then that file peels on its named seam in the change that reaches it."* Skin.lua reached 1121 at minor 18 on 2026-11-08 (`b1702bb9`) and is still 1121. The census entry (`CLAUDE.md:285`) concedes that *"its 1100 trigger had already fired"*, yet the row still asserts that this is a live tracked deviation inside its terms. Thirty-five tags have shipped since. | Either peel Skin.lua on its named seam (the frame registry and the repaint, a secondary file paired on the Skin shell) in a release, or re-rule the row with a new trigger and a new Decided date. Do not leave the fired trigger standing. |
| **LK-48** | `automated-tests-§4` (each watch-list entry carries a disposition: *accepted and why*, *peel next* or *already tracked*) | **Low** | MUST | **Five band entries carry *On notice, unruled*, which is not a disposition, and four of their triggers have fired.** The five are ForeverDB (`RESULTS.md:306`), IconBrowser (`:307`), Sim (`:313`), WaypointArrow (`:316`) and `tests/test_feed_style.lua` (`:317`). Each has been carried across 1 to 27 tags since it entered (E5). **Fired:** IconBrowser, both halves (1205 against 1100, and minor 3). ForeverDB, the minor half (minor 5). WaypointArrow, the next-minor half (minor 3). `test_feed_style`, *"the next Feed minor's cases"*, since `9157ac70` (FeedModel 8 and FeedRow 7, plus 4 cases, 1294 lines), while its census entry still reads 1213. Open issue #128 covers IconBrowser, and no cell points at it. | Rule each of the five at the next release run: peel next, accepted and why with a new trigger, or already tracked (point IconBrowser at #128). |
| **LK-49** | `automated-tests-§4` (*The 1000–1500 band is dispositioned here and only here*; the band table and the cap census MUST agree) | **Low** | MUST | **The band has two authored homes, and they disagree.** Root `CLAUDE.md:108-560` keeps a band census in prose with its own rulings, and `RESULTS.md`'s cells defer to it (*"Accepted: `CLAUDE.md`'s band census"*). The disagreements: (a) OptionsTabs' seam. `RESULTS.md:311` says *"Seam now: `O.PageHeader` and `O.SubTabStrip`"*. Those peeled at minor 17 to `OptionsHeader.lua`, and register row 7 (`CLAUDE.md:79`) says *"seam now: the tab paint"*. (b) Sim and `test_verdict_kernel`. `RESULTS.md:313` and `:319` say they are *"not yet in `CLAUDE.md`'s band census"*, but `CLAUDE.md:298` and `:299` carry both. (c) *"the tenth row"*. `RESULTS.md:310`, `:314` and `:315` and `CLAUDE.md:267` and `:285` cite it, but the register has eight rows. (d) `test_feed_style`. The census says 1213 (`CLAUDE.md:300`) and the file is 1294. | Make `RESULTS.md`'s Disposition column the only band ruling. Cut `CLAUDE.md`'s band prose down to the over-cap census (which is empty) plus the register rows that track band files. Fix (a) to (d) in the same change, and name register rows by Rule and file rather than by ordinal. |
| **LK-50** | `automated-tests-§6` (*MUST produce a full four-suite bundle as part of every release, before the tag*) | **Low** | MUST | **Seven tags since v1.55.0 shipped with no release bundle,** so `automated-tests-§3`'s release gate was never evaluated for them. They are v1.73.0, v1.75.1, v1.75.2, v1.92.0, v1.93.0, v1.94.0 and v1.124.1. Three of the seven were cut from side-lane branches (`LK-51`). The v1.124.1 tag carries no bundle newer than v1.124.0's. | Record a release bundle as part of every release, patch releases included. Do not cut a tag from a branch that skipped `docs/releasing.md` step 7. Do not backfill the seven: the bundles would be measured on a different tree. Name the gap in the next release's `ANALYSIS.md`. |
| **LK-51** | `versioning-git` (*branch MUST be named `feat/<YYYY-MM-DD>-<topic>`*) | **Low** | MUST | **Five branches merged since 2026-10-07 are named outside the pattern.** They are `fix/2026-12-02-dragplace-secret-compare` (`2189d2e0`, v1.124.1), `fix/2026-10-23-sim-picker-step-delay` (`99fb6625`, v1.75.2), `fix/2026-10-23-sim-tooltips-pushed-loot` (`54e2bcbc`, v1.75.1), `chore/2026-10-28-skin-screenshots-vnn` (`c402acc6`) and `feat/drawer-widget` (`7a0c24e7`, v1.73.0). | Name every feature branch `feat/<YYYY-MM-DD>-<topic>`. Merged history is not rewritten. |
| **LK-52** | `lint` (*MUST NOT carry a top-level `ignore` at all*, v2.127.0) | **Low** | MUST | **`.luacheckrc:121` carries `ignore = { "212/self", "212/event", "432/self" }` at the top level.** The comment above it (`:112-120`) justifies `lib:New`'s unused `self` and the shadowing of methods inside `New`, but the ignore reaches every file in the tree, `tests/` included. Removing the line reports **212 warnings: 145 W212 and 67 W432** (E9). v2.127.0 made this a finding for any top-level `ignore`. | Replace the line with per-file stanzas for the files that need each code, keeping the comment beside each. Re-run until `luacheck .` is 0/0 with no top-level `ignore`. |
| **LK-53** | `library-stack-§7` (*Substitutes* 3: a README pointer naming the version the repo is written against), `documentation-§5` | **Low** | MUST | **The README's standards pointer was not moved at the v1.128.0 release.** `README.md:3` reads *"v2.125.0"*. Standard v2.126.0 merged on 2026-12-04 at 12:02 (`a390e6c`). v1.128.0 was tagged on 2026-12-07 at 14:39 with the README unchanged (`git show v1.128.0:README.md`), even though `docs/releasing.md` step 7 checks this pointer before the tag. The standard is now at v2.127.0. | At the next release, move the pointer to the standard current at that time, and read the v2.125.0 → current changelog entries for anything that binds the library. |
| **LK-54** | `documentation-§5` | **Low** | MUST | **Two live docs misdescribe the payload.** (a) `docs/releasing.md:28` (*"All one hundred and seven, by their exact constant names"*) and `:590` (*"the one hundred and seven `.lua` files"*). The payload has 110 files, and step 2's list omits `GatherNodes.lua`, `Recipes.lua` and `RecipesForever.lua`, all added on 2026-12-04 (`e96092c3`). (b) `README.md:220` says Options *"also carries the one registry fixup that has to be the library's"*, while `LibKa0s/Options.lua:290-292` says *"The library re-registers no such type today"*. | Add the three files and their minor constants to step 2 and fix both counts. Better still, name the set by rule ("every file `tests/majors.lua` lists") so the count cannot drift. Rewrite or delete the README's registry-fixup clause. |
| **LK-55** | `layout-§3` (*typed subfolders*), bound to the payload by `library-stack-§7`'s `layout` row | **Low** | MUST | **`LibKa0s/media/waypoint/` is named for a feature, not a type.** It holds 8 TGAs (the arrow fill, overlays, body and shadow), which are textures. `layout-§3`'s types are `logos/`, `screenshots/`, `fonts/`, `sounds/` and `textures/`. The library adds `icons/` (`library-stack-§8`). | Move the folder to `media/textures/waypoint/` in the next WaypointArrow minor, with the path constant moving in the same change. Alternatively, raise it upstream so that `library-stack-§8` names `waypoint/`. See U2. |
| **LK-56** | `documentation-§5` | **Info** | MUST | **Two live docs are stale, and the issue store already tracks both.** `docs/api/CONSUMERS.md` is stamped v1.109.0 against payload v1.128.0 (open #129). `docs/adoption-prompt.md` stops at v1.78.0 (open #130). Both issues are `state:untriaged`. | Triage both. Execute them through the issue store; this audit adds no second tracker. |

## Derived dependents

None this run.

## Recorded deviations (accepted; excluded from every tally)

| Register row | Rule | Covers | Decided | Trigger status | Evidence ids |
|---|---|---|---|---|---|
| `CLAUDE.md:73` | `localization-§5` | `.cancelled` / `IsCancelled` in three kit mocks and `tests/test_mock_ace.lua` | 2026-09-12; extended 2026-09-24 | Not fired: `tests/test_prose.lua` is green | `1f1790c` and `68072ed` resolve; `docs/api/testkit/version-17-docs.md` exists |
| `CLAUDE.md:74` | `localization-§5` | Four Blizzard names in `testkit/client_globals_live.lua` | 2026-11-07 | Not fired: the prose gate is green | `WFP-LK-06` is ambiguous (`LK-44`) |
| `CLAUDE.md:75` | `localization-§5` | The `minimise` icon key (#22, `state:will-not-do`) | 2026-09-07 | Not fired: `media/icons/` has only `minimise.tga`, and `lib.Icon` (`Media.lua:441-450`) has no alias map | `LK-06` resolves to `docs/audits/2026-09-07/`; the line citations do not (`LK-44`) |
| `CLAUDE.md:76` | `localization-§5` | Kit prose gate unwired; this repo's own gate runs | 2026-09-23 | Not fired: `testkit/test_prose.lua` has no non-ASCII or retired-section case, and its exclusions (`testkit/prose_lists.lua`) do not name `docs/api/` or `docs/adoption/` | Commits resolve |
| `CLAUDE.md:77` | `compat` | Perf's inline spec read | 2026-09-23 | Not fired: `NEEDS_CORE = 1` and `NEEDS_LIFECYCLE = 1` (`Perf.lua:23`, `:34`), unchanged since `22be9717` | `LK-31` resolves; the `Compat.lua:270`/`:289` citations do not (`LK-44`) |
| `CLAUDE.md:78` | `events-frames-taint-§1` | Three widget-owned raw `RegisterEvent` sites | 2026-09-24 | Not fired: still exactly three sites, all core events (E8) | `6eaa41f` and `d02a161` resolve |
| `CLAUDE.md:79` | `automated-tests-§4` | Four band files: OptionsWidgets, OptionsIdList, OptionsTabs, Options | 2026-10-07 | Not fired: 1164/1250, 1339/1350, 1187/1300 and 1283/1400 lines, with no member or maker added since (E6) | `LK-17d` resolves to `docs/audits/2026-10-07/` |
| `CLAUDE.md:80` | `automated-tests-§4` | Payload band files: OptionsSkinPicker, SkinPaint, Skin | 2026-10-31 | **Fired for Skin.lua** (`LK-47`). Not fired for OptionsSkinPicker (1399/1400) or SkinPaint (1048/1050; untouched since minor 20, 2026-11-20) | `FX-LK-SIZE` is qualified with its bundle |

**No row's cited rule has changed in a way that would end it.** `lint` changed at v2.127.0, but no row cites it.

**The inverse register rule:** satisfied.
- Of the ten `state:will-not-do` issues, only #22 declines a binding rule, and row 3 covers it.
- The other nine decline plan scope, a promotion or an API shape.

## Upstream observations (WowAddonStandards; not counted here)

- **U1.** `library-stack-§7` places `documentation-§3` two different ways.
  - Its *Does not apply* list names specific parts of `documentation-§3`: the trio, the five verification-and-record docs and the tier model.
  - Its `documentation-§4` row says *"The `documentation` sections that do **not** bind are `§1`, `§2` and `§3`."*
  - So the `docs/superpowers/` shape (`documentation-§3`, v2.127.0), and §3's frozen-store list, are placed both ways at once. `AUDIT.md` step 4(g) has no library carve-out.
  - This run reads §3 as not binding, and so files nothing for `docs/superpowers/`. Two files newer than the last audit would fail the shape if it bound: `plans/2026-11-13-callout.md` has no matching spec, and `specs/2026-11-28-verdict-read-seam.md` lacks the `-design` suffix.
- **U2.** `library-stack-§7` binds `layout-§3`'s typed-subfolder rule to the payload's `media/`. `library-stack-§8` and the WaypointArrow major (shipped v1.99.0) ship `media/waypoint/`. Either the payload moves (`LK-55`) or §8 names the folder.
- **U3.** `automated-tests-§4` says the band is dispositioned only in `RESULTS.md`. `library-stack-§7`'s `layout` row, describing this repo, says the band census in `CLAUDE.md` is *"the authored disposition over the over-cap band"* — that is, the over-cap band only. The two agree if they are read carefully, but this repo's practice shows the wording invites a second home for the band (`LK-49`). A sentence in §7 saying *"the 1000–1500 band is not part of the census"* would close it.

## Checked and not recorded as deviations

- **`layout-§1`.** Nothing is over the cap. The census says so (`CLAUDE.md:139`), the kit gate is wired, and the watch list reports 0 over the cap.
- **Line endings.** The body is byte-identical to the canonical client-bound body. Check (e) is 0 of 9,050 tracked files, and `test_eol` is green.
- **Lint scope.** Only `tests/_kit/` is excluded, and the harness global is in `files["tests/"]`. The `ignore` is `LK-52`.
- **Complexity.** 0 warnings and max CCN 15, the same today as at bundle `20261207-143532`, so there is no drift and no anti-pattern #51.
  - Kit revision 71 is at least 35. `test_lizard_sighted` is wired, and `blindFiles` and `crashedFiles` are both 0.
  - No refactor driven by the watch list since 2026-10-07 shows a `performance-§11` forbidden shape. The 2026-11-21 peels (Callout, OptionsCompose, SkinPaintControls) were pure moves, each recorded in `CLAUDE.md`.
- **Kit sync.** `diff -r testkit tests/_kit` is empty.
- **Inventory figures.** 30 majors and 110 files agree across `tests/majors.lua`, `LibKa0s.xml`, `library-stack-§7`, the README and the doc map. The exception is `docs/releasing.md` (`LK-54`). The README's figures of 5,837 icons, 17 textures and 35 faces match the tree.
- **Citations of the standard.** 1,111 in the live set, none out of range and no retired dotted forms. The out-of-range hit is in a live API document (`LK-43`).
- **`library-stack-§7` Substitutes.** All four are present. The pointer is stale (`LK-53`).
- **`library-stack-§9`.** There is no re-registration of a foreign type.
- **`compat`.** No dead rung remains. `LK-39` is closed.
- **`events-frames-taint-§9`, `§10`, `§11`.** No hook targets a named FrameXML global, no hook drives a Blizzard handler, and there is no chat sender.
- **`documentation-§4`.** There is no `TODO.md`.
- **`documentation-§9`.** The rule has no instance.
- **Frozen bundles.** Every bundle under `docs/audits/` and `docs/reviews/` has a single commit.
  - One automated-tests bundle (`20261103-195859`) received its `ANALYSIS.md` in a second commit the same day (`17d18aa7`). That was additive, not an edit.
- **Anti-patterns #45, #47, #48, #59, #60, #62 and #63.** None has an instance.
- **Adoption declines.** None of this run's findings is a consumer's adoption decline. As the owner asked, adoption declines are collated in `docs/adoption-report.md` rather than filed as issues.
