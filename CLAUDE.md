# CLAUDE.md — LibKa0s

LibKa0s adheres to the **Ka0s WoW Addon Standard** —
<https://github.com/tusharsaxena/WowAddonStandards>. This file names no version of it on purpose:
`documentation-§6` asks for none here, and the one pointer that carries a version is the README's,
which `library-stack-§7`'s *Substitutes* list requires and `docs/releasing.md` step 7 checks.

**Read this first: LibKa0s is a library repo, not an addon.** It is in scope for the standard and it
is audited, but against **`library-stack-§7`'s applicability list**, not the addon rule set
(`standards/ADDONS.md` → *Ka0s-owned library repos*). There is no TOC, no player-facing README, no
settings canvas, no slash surface, no SavedVariables file and no CurseForge package here — every one
of those binds the **consumer** that wires a module in, and is audited there. Auditing this repo
against the addon sections manufactures findings the standard never meant.

What that leaves, concretely:

- **Applies unchanged:** `testing-§1`, `testing-§9`, `testing-§10`, `testing-§11` (the headless
  suite, the derived-and-pinned load lists, the versioning suite and the kit-sync gate — `§10` names
  this repo as the reference implementation for that family of gates); `lint`; `automated-tests`;
  `versioning-git`; `line-endings` (the library ships Lua into every consumer's client-bound
  `libs/`, so it takes the CRLF pin — named explicitly upstream because a library repo has no `.toc`
  and `line-endings-§2`'s discriminator would otherwise read it as non-client); `localization-§5`
  (US English in authored text — a British spelling here is vendored into every consumer and
  becomes one finding per consumer); `documentation-§5`; `documentation-§7`.
- **Does not apply:** `documentation-§1`'s player-facing README structure and badge row;
  `documentation-§2`'s addon `CLAUDE.md` stub as written (this file is the substitute);
  `documentation-§3`'s `docs/` trio (`ARCHITECTURE.md`, `testing.md`, `smoke-tests.md`), its five
  verification-and-record docs (`test-cases.md`, `performance.md`, `perf-analysis/README.md`,
  `automated-tests/README.md`, `automated-tests/RESULTS.md`) **and its whole topic-detail tier
  model** (Tier 1's `scope.md`, `module-map.md`, `schema.md`, `settings-panel.md`,
  `data-flow.md`, `common-tasks.md`; Tier 2; the `## Documentation map` section of an
  `ARCHITECTURE.md` that does not exist here) — a library has no settings canvas, no SavedVariables
  and no in-game pipeline, so four of the six Tier 1 docs have no subject; `toc-file`, `options-ui`,
  `slash-commands`, `preview-mode`, `launcher`, `savedvariables`, `packaging`.
- **Substitutes this repo must carry:** this `CLAUDE.md` with the section below, a root
  [`DEPENDENCIES.md`](DEPENDENCIES.md), and a README pointer to the standard. A root
  [`CHANGELOG.md`](CHANGELOG.md) is **required** here — and forbidden at an addon root — because
  `tests/test_versioning.lua` asserts the changelog accounts for the version every file is at, and
  has nowhere else to look.

## Standards compliance (read first)

This repo is built to the **Ka0s WoW Addon Standard**
(https://github.com/tusharsaxena/WowAddonStandards). All development here — features, refactors,
doc changes — MUST conform to it, as scoped by `library-stack-§7`'s applicability list above.

**If a change would deviate from the standard, STOP and flag the deviation explicitly.** Do not
silently deviate and do not silently "fix" to match. Surface it and let the user decide which of
two things it is:

1. **An accepted deviation** — this repo intentionally differs. Record it as a row in
   `## Documented deviations` below, shaped
   `| Rule | What differs | Why | Decided | Re-check trigger |`, where Rule is the `filename-§N`
   reference. The register lives in this file rather than in `docs/ARCHITECTURE.md`, because
   `documentation-§3`'s `docs/` trio, `docs/ARCHITECTURE.md` among it, does not bind a library repo
   (`library-stack-§7`) and a register with no file is a
   register nobody writes to. The reasoning may live in an audit or review bundle and the row cites
   it, but a deviation not in the register is not ratified.
2. **A change to the standard itself** — the standard's definition should evolve; the update belongs
   upstream in the WowAddonStandards repo, after which this repo follows the new rule.

When in doubt, treat standard conformance as a hard requirement and ask.

**One extra rule this repo carries, because it is upstream of every consumer addon.** Everything in
`LibKa0s/` and `testkit/` is **vendored** — into `<Addon>/libs/LibKa0s/` and `<Addon>/tests/_kit/`
respectively. A defect shipped from here reappears in every consumer, and a fix is only real once it
is re-vendored. Never patch a vendored copy downstream; fix it here and copy across.

## Documented deviations

| Rule | What differs | Why | Decided | Re-check trigger |
|---|---|---|---|---|
| `localization-§5` | `testkit/mock_ace.lua`, `testkit/mock_base.lua` and `testkit/mock_record.lua` reproduce AceTimer-3.0's handle field, read as a member access (`.cancelled`), and the `IsCancelled` method of Blizzard's `C_Timer` handles, verbatim; `tests/test_mock_ace.lua`, the suite that pins those fakes, reads both as the fakes spell them | Third-party API identifiers, not prose. The kit's AceTimer fake hands out AceTimer's own handle table, and a suite written against the real field reads `handle.cancelled`; a kit that renamed it would answer nil there and pass, which is fidelity rule 1's failure (`testkit/mock_base.lua`'s header). The same for `IsCancelled`, which a `C_Timer.NewTimer` handle answers in the client. `tests/test_prose.lua`'s `RATIFIED` carries exactly these spellings for exactly these three files, matched as `.cancelled` and `iscancelled`, and its `AUTHORED_RATIFIED` the same two for `tests/test_mock_ace.lua` and for this register, which names them, so prose in the same files is still held to US English. Kit revision 47 moved the AceTimer fake to `testkit/mock_ace.lua`, which joined `RATIFIED` with the move. Filed by the v1.31.0 review (commit `1f1790c`, recorded in `docs/api/testkit/version-17-docs.md`); the second path arrived with kit revision 22, which peeled the timer queue and both handle kinds out to `testkit/mock_record.lua`, and the suite's path with the US-English sweep of `tests/` (commit `68072ed`, `LK-29` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`). | 2026-09-12, owner decision on the v1.31.0 review; extended to `tests/test_mock_ace.lua` 2026-09-24, executing that plan's `LK-29` | AceTimer renames the field, or the kit stops modeling the handle (and `C_Timer` renames `IsCancelled`, or the kit stops modeling `NewTimer` handles). `tests/test_prose.lua` reddens on its own if any of these exemptions stops matching. |
| `localization-§5` | `testkit/client_globals_live.lua` carries four Blizzard function names (one crafting-order call, one transmog-set call and the two talent-learning calls) whose spellings match the British-spelling list as substrings; `tests/test_prose.lua`'s `RATIFIED` exempts exactly those two spellings in exactly that one file, written there as concatenations so the authored-text gate does not read them | Third-party API identifiers, not prose: the file is the generated name set (`tools/client_globals_data.lua`, from Ketho/BlizzardInterfaceResources) that the missing-globals gate compares calls against, and a renamed entry would flag a real call as missing. The forever file, stored as a difference from live, carries no such name. | 2026-11-07, `WFP-LK-06` of Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT/` (commit `92319d82`, kit revision 53, LibKa0s#77) | Blizzard renames those functions, or a regeneration of the data drops all four names. `tests/test_prose.lua` reddens on its own if an exemption stops matching. |
| `localization-§5` | `lib.ICONS` keeps `minimise`, the one British spelling left in the shipped payload | The key is not prose. `lib.Icon` (`LibKa0s/Media.lua`) builds the texture path **from** the key — `base .. ICON_DIR .. "\\" .. name` — and the file on disk is `minimise.tga`, vendored into every consumer's `libs/LibKa0s/media/icons/`. Renaming the key alone points at a texture that does not exist, and `Media.lua` records what that costs, in its *WHY AN UNKNOWN NAME ANSWERS NIL* header and in `lib.Icon`'s own doc comment: a texture that fails to load draws nothing and raises nothing, so the icon simply disappears from every consumer's title bar with no error anywhere. Renaming it safely needs a second `.tga` or an alias map, which is a change to `Media.lua`'s surface, not a spelling fix. From WidgetsHeader minor 5 (LibKa0s#137) the stock minimize mark in `LibKa0s/WidgetsHeader.lua` passes the same key to `Media.Icon`, so `tests/test_prose.lua` ratifies it there too (and in that mark's suite and live Widgets document, and from v1.133.0 in `docs/releasing.md`'s host-declared icon list, which names the key the console's mark draws); the alias that ends this row moves that file with it. Filed as `LK-06` in `docs/audits/2026-09-07/`, which names the key as "a key consumers bind against" and asks for an alias rather than a rename. | 2026-09-07, executing `M1-LK-11` | A `minimize.tga` shipped beside the current file, or an alias map in `lib.Icon` — either ends this row, and the key moves in the same change as the eleven consumers' re-vendor. `tests/test_prose.lua` reddens on its own if the exemption ever stops matching, so a dead row cannot sit here unnoticed. |
| `localization-§5` | The kit ships a US-English gate (`tests/_kit/test_prose.lua`) and this repo leaves it unwired, running its own `tests/test_prose.lua` instead. `testing-§9` and `localization-§5` between them permit exactly that — wire the kit's copy, or wire your own and record why the kit's is unwired — and this row is the record. The suite inventory reads it and reports the kit's copy once, as a declared skip carrying this reason, so the decline appears in `docs/test-cases.md` and in every run's output rather than as a gate nobody knows is not running. | The kit's copy is the broader gate over the same rule and the narrower one over this repo. Broader: it reads the whole tracked set, where this repo's reads only the two folders whose bytes ship. Narrower: this repo's copy carries two cases the kit's has no equivalent for — no non-ASCII byte reaches a player from the shipped library, the em dash excepted (read over `LibKa0s/` only, since the kit prints to a terminal and `tests/_kit/` never ships), and no retired `§N.M` section reference survives in the shipped library or the shipped kit — and wiring the kit's copy alone would retire both over the payloads eleven consumers receive by copy and cannot fix for themselves. Measured on 2026-09-23 at kit revision 25, the kit's copy reported 1121 lines across 147 files here; twelve were in the shipped payload, all twelve the two rows above, and the rest are records this repo must not rewrite or does not write (frozen `docs/api/` documents, `docs/adoption/`, `docs/superpowers/`, released `CHANGELOG.md` entries, the generated `docs/test-cases.md`, and the kit gate's own quoted lists). Closing that gap with per-file waivers is the whole-file waiver `localization-§5` forbids. `tests/`, the live docs and this file carry 0 prose hits since 2026-09-24 (commit `68072ed`, `LK-29` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`, resolving `LK-28` of this repo's `docs/audits/2026-09-23/`), and `tests/test_prose.lua` gates them. The full measurement, its breakdown and its revisions: [`docs/measurements.md`](docs/measurements.md). | 2026-09-23, integrating kit revision 25 | The kit's copy grows the non-ASCII and retired-section cases, **or** `docs/api/`, `docs/adoption/`, `docs/superpowers/` and released changelog entries join the kit's own frozen-bundle exclusions and this repo's `tests/` prose is swept to US English. Either ends this row. The sweep half is done (0 prose hits under `tests/` and in the live docs since 2026-09-24), so what is left of the second is the kit's own frozen-bundle exclusions. |
| `compat` | `LibKa0s/Perf.lua` reads the specialization globals inline (`P.Context`'s `C_SpecializationInfo.GetSpecialization` / `GetSpecializationInfo` read in `LibKa0s/Perf.lua`, in the file-level `specName` P.Context's reader table calls since `GI-LK-11`, cited by function rather than line because Perf's line numbers move with every peel), duplicating `LibKa0s-Compat-1.0`'s spec pair (`lib.GetSpecialization` and `lib.GetSpecializationInfo`, both in `LibKa0s/Compat.lua`). The copies are close: since Perf minor 16 (`WFP-LK-04`) Perf ladders both readers, the namespaced rung then the global, as Compat does, and still reads them inline. From Perf minor 19 (LibKa0s#136, item 136 of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`) Perf reads Compat for the client and the Forever identity (`ClientKey`, `RegionalNames`, `CharacterKey`, `RealmKey`), resolved at call time with `LibStub(..., true)` and under pcall, so it still takes no floor on Compat: without it the client reads `"retail"` and the name reads stay inline. The spec pair was left inline in that change, because moving it is a behavior change on its own and not what LibKa0s#136 asked. | Raising Perf's floor to Compat is a vendoring break for eleven consumers (`ls -d ../*/libs/LibKa0s/Perf.lua \| wc -l` from this checkout, 11 on 2026-09-23) in a release declared additive: v1.55.0 moves no existing file's minor, and a new floor is the change to the vendoring `library-stack-§7` treats as breaking. Ruled as reading A of the Compat major's open question on this read; [the Compat document](docs/api/Compat/version-1-docs.md) states the same decision under *The library's own inline spec read*. This row supersedes `LK-31` in the frozen `docs/audits/2026-09-08/` bundle (`04_TECHNICAL_DESIGN.md`, `05_EXECUTION_PLAN.md` step 5), which asked for one owner of the spec reader and proposed `Core.lua`, with `Env.lua` as the alternative. Neither was taken; Compat now exists as that owner, and the only open question is when Perf floors on it. The bundle is not edited. | 2026-09-23 | The next Perf floor raise made for any other reason. |
| `events-frames-taint-§1` | Three widget-owned private frames call `RegisterEvent` raw, with no pcall'd per-event helper, no player-reachable rejected-name record and no AceEvent: `LibKa0s/OptionsCombat.lua`'s combat lock (`PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` on `lib.__combatFrame`, in `lib.__syncCombatEvents` and `lib.__pageShown`; `LibKa0s/OptionsTabs.lua`'s until the 2026-09-26 automated-tests sweep moved it there, unchanged), `LibKa0s/WidgetsDropdown.lua`'s popup-menu dismiss (`GLOBAL_MOUSE_DOWN` on the shared dropdown menu, in the dropdown button's `OnClick`; `LibKa0s/Widgets.lua`'s until `FU-L2` moved it there, unchanged), and `LibKa0s/OptionsRegistry.lua`'s park frame (`PLAYER_REGEN_ENABLED` on `lib.__parkFrame`, in `lib.__parkRegistration`, from Options minor 24 and commit `d02a161` (`LK-25` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`); `LibKa0s/Options.lua`'s until the same sweep moved it there, unchanged). | The section is written against an addon's event traffic (`addon:RegisterEvent`, a module's disable path, the player-facing debug verb), and these frames carry one widget's UI state, not the host's. Its per-event isolation exists so that one retired or misspelled name cannot deafen a registration block; the names here are stable core client events, so that failure has no route in. This row is **not** justified by "the library cannot use AceEvent": `LibKa0s/Bus.lua` already resolves AceEvent-3.0 at call time, and `lib.SafeRegisterEvent` (`LibKa0s/Core.lua`) is the pcall'd helper the section asks for, available to any of these sites. Filed as `LK-37` by the 2026-09-23 audit (`docs/audits/2026-09-23/`), which chose a register row over that helper route: three minors and a re-vendor for no reachable benefit. `LibKa0s/OptionsKeybinds.lua`'s `UPDATE_BINDINGS` frame (`lib.__keybindEventFrame`, from OptionsKeybinds minor 3) registers through `lib.SafeRegisterEvent` on purpose, so it is not a fourth raw site and does not fire this row's trigger; neither is `LibKa0s/OptionsCombat.lua`'s pullout watcher (`GLOBAL_MOUSE_DOWN` on `lib.__pulloutWatch`, from OptionsCombat minor 4, `R4-L1` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`), which registers the same way, nor `LibKa0s/OptionsSkinPicker.lua`'s open skin list (`GLOBAL_MOUSE_DOWN` on the list's own frame while it is open, from OptionsSkinPicker minor 10, `R5-L4` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`), which registers through `lib.SafeRegisterEvent` too. | 2026-09-24, executing `LK-30` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/` (commit `6eaa41f`) | Any of these frames registers an event newer than the current expansion, or a fourth private registration site appears in `LibKa0s/`. Either reopens the choice between this row and routing every site through `lib.SafeRegisterEvent`. |
| `automated-tests-§4` | Four files in `layout-§1`'s 1000–1500 band have been carried as *accepted* past the watch list's three-run shelf life, and this row is their tracker: `LibKa0s/OptionsWidgets.lua`, `LibKa0s/OptionsIdList.lua`, `LibKa0s/OptionsTabs.lua` and `LibKa0s/Options.lua`. Each file's seam, trigger and measured size are its Disposition cell in [`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md)'s band table, the one place the band is ruled (`automated-tests-§4`); this row names the members and nothing else about them. `LibKa0s/OptionsIds.lua` left the row when it peeled for v1.84.0. Every earlier figure is in [`docs/measurements.md`](docs/measurements.md). | No file is over the cap, and a peel is a release with a re-vendor into every consumer (*A peel here is a release* below), so each is scheduled at its trigger rather than now. The section asks for a tracked deviation with an id and an owner once an *accepted* outlives three release runs. Filed as `LK-17d` by the 2026-10-07 audit (`docs/audits/2026-10-07/`), which asked for an open issue per file. That remediation run ruled out opening new issues, so the tracker is this row (item `LK-09` of Ka0sAddonsCommonTasks `docs/2026-10-07-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`). | 2026-10-07, owner Tushar Saxena, under the owner's standing autonomy for that plan; seams and triggers moved to `RESULTS.md` 2026-12-08 (`LKA-5` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`) | A member reaches the trigger its Disposition cell names, and then the change that reaches it either peels that file on its named seam or re-rules the cell with a new trigger and date; never neither. **Or** a GitHub issue is opened to track the band, and then this row is retired in favor of it. |
| `automated-tests-§4` | Four payload files in `layout-§1`'s 1000–1500 band had a fired re-check trigger, a spent three-run shelf life or no tracker, and this row is their tracker (id `FX-LK-SIZE`): `LibKa0s/OptionsSkinPicker.lua`, `LibKa0s/SkinPaint.lua`, `LibKa0s/Skin.lua` and, from 2026-12-08, `LibKa0s/Callout.lua` (*accepted* since 2026-11-21, past three release runs; `LKA-3`). Each file's seam, trigger and measured size are its Disposition cell in [`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md)'s band table, the one place the band is ruled (`automated-tests-§4`); this row names the members and nothing else about them. `Skin.lua`'s 1100-line trigger fired on 2026-11-08 (1098 -> 1121 at minor 18) and that change neither peeled nor re-ruled; re-ruled 2026-12-08 at 1121 (`LKA-2`), under the 1300 lines the owner's ruling set for a peel, with a 1200-line trigger. Out of this row: `LibKa0s/SkinDefs.lua`, `LibKa0s/SimPanel.lua` and `testkit/mock_base.lua`, peeled for v1.84.0, and `LibKa0s/WidgetsDragHandle.lua`, peeled at minor 14 (2026-11-16). Every earlier figure is in [`docs/measurements.md`](docs/measurements.md). | No file is over the cap. Each seam is a new shipped file, so a peel is a release with a re-vendor into every consumer (*A peel here is a release* below). The remediation plan of 2026-10-31 ruled out editing the payload, and its M2 addendum then ruled the v1.84.0 release that took the first peels. `Skin.lua` had spent the shelf life as *accepted*; `OptionsSkinPicker.lua` and `SkinPaint.lua` joined so that every payload row in the band has one, and `Callout.lua` joined when its acceptance outlived three release runs. | 2026-10-31, owner Tushar Saxena, `FX-LK-SIZE` of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`; re-ruled 2026-12-08 (`LKA-2`, `LKA-3` and `LKA-5` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`): `Skin.lua`'s trigger restated, `Callout.lua` added, seams and triggers moved to `RESULTS.md` | A member reaches the trigger its Disposition cell names, and then the change that reaches it either peels that file on its named seam or re-rules the cell with a new trigger and date; never neither. **Or** a GitHub issue is opened to track the band, and then this row is retired in favor of it. |

**Eight rows.** The first three are not prose at all — two sets of third-party API identifiers and a path fragment. The
row for the third-party add-on folder name `tools/artwork/fonts.py` spelled is retired: its trigger
fired on 2026-11-02, when the Friz Quadrata it copied left the payload (`R3-L7` of
Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`) and the path went with it. The fourth declines a
kit gate in favor of this repo's own, which is a state `testing-§9` names and the suite inventory
reads. The fifth keeps one duplicated client read out of a release that promised to change no
existing file. The sixth keeps three widget-owned UI frames on raw core-event registration, outside a
rule written for addon event traffic. The line chart's one-consumer row is retired (`SF-L8`). The
three one-consumer promotions made on the owner's rulings, the Options drawer (2026-10-18),
`LibKa0s-Callout-1.0` (2026-11-13) and `LibKa0s-WaypointArrow-1.0` (2026-11-14), are retired at
v1.104.0: WowAddonStandards v2.109.0 makes `library-stack-§7`'s bar 1 a SHOULD, so a promotion the
owner rules a suite-wide component is conformant and takes no row, and each ruling now lives in its
major's API document (the Options document's *The drawer*, the Callout and WaypointArrow documents'
*What this major is*). The Role module's one-consumer row is retired at v1.96.0: its trigger fired
when that
release's step 9 sweep found Drop Watcher reading `LibKa0s-Role-1.0` beside Quick Comms
(`docs/releasing.md`, the Role Consumers row). The seventh tracks four band files whose acceptance outlived its shelf life. The eighth
does the same for four payload files. Both name their members only; each member's seam and trigger is
its Disposition cell in `docs/automated-tests/RESULTS.md`.
The table is otherwise empty on purpose:
the alternative is a register that gets created in the same breath as the first deviation, by whoever
is already arguing for it.

`library-stack-§7`'s "does not apply" list is **not** a deviation register — those sections do not
bind this repo at all, so there is nothing to ratify. A row belongs here only when a section that
*does* bind is knowingly not followed.

### Files over the 1500-line cap

`layout-§1` caps every **authored** `.lua` file this repository tracks at 1500 lines. Two things are
worth stating explicitly here, because this repo was one of the four that read the old, silent text
differently: the cap binds `tests/`, and it binds a Ka0s-owned library's own payload folder — that is
what `library-stack-§7`'s applicability list settles. `testkit/` is **authored here** and capped like
anything else; `tests/_kit/` is this repo's own vendored copy of it and is not, on the same terms
every consumer's copy is exempt. The second carve-out, generated non-shipping data, has no instance
here.

**The heading is nested, and the gate is the kit's.** From kit revision 25 the census's parent is
fixed at `## Documented deviations` in whichever document hosts it, so the level follows that
register rather than the host — a `##` register takes a `###` census beneath it, here and in the
consumer addons, which host theirs in `docs/ARCHITECTURE.md`. What reads the table is
`tests/_kit/test_layout_cap.lua`, wired as `{ name = "test_layout_cap", dir = "tests/_kit/" }`; this
repo carries no hand-written copy, because a local copy of a gate the kit ships is the drift the kit
gate exists to end. The two facts the gate cannot infer arrive through `Kit.layoutCap` in
`tests/run.lua`: `hub = "CLAUDE.md"`, because this is where a library repo keeps its engineer
context, and no `exempt` set, because the generated-data carve-out has no instance here.

A file over the cap has three terminal states, not one: peeled, an **open issue naming the seam** a
peel would follow, or a **ratified row** in the `## Documented deviations` register this heading
nests under, carrying a re-check trigger. What the rule refuses is a fourth state — a breach nothing
anywhere remarks on, "the count sitting in a bundle manifest that no document reads". This section
is the remark, and it is why an audit **MUST NOT** re-file `layout-§1` against a file in it. A
breach that already has an open issue naming its seam takes no register row beside it: two records
of one breach are two records free to disagree, and a breach with a live issue is one of the states
the standard allows, not a deviation from it.

**Nothing is over the cap today**, measured 2026-12-08 with

```sh
git ls-files '*.lua' | grep -v '^tests/_kit/' | xargs wc -l | sort -rn
```

**The gate reads membership, not figures.** `tests/_kit/test_layout_cap.lua` asserts the
*membership* of this census in both directions: a file that crosses 1500 and is not listed here
turns the suite red, and so does a row for a file that has fallen back under the cap or been deleted,
so the census cannot become a graveyard. It reads every backticked-path table row under this heading
as a census row, which is why the band below is prose and never a table. A line count here is a
dated measurement, not a claim about today.

**A peel here is a release.** `LibKa0s/` is re-vendored whole-folder into every consumer and every
file in it carries its own LibStub minor, so a peel adds a payload file, a `LibKa0s.xml` row, a
minor, a row in `tests/majors.lua`, the multi-file pairing guard on its own minor **and** the shell's
(`lib.__tabsMinor` / `lib.__tabsShellMinor` in `LibKa0s/OptionsTabs.lua`, following
`lib.__widgetsShellMinor`), **a component on the major's version key**, an API document and a
regenerated manifest — a deliberate release, not a tidy-up. v1.39.0 is the worked example. A suite
peel is not a release: it is a pure move between files under `tests/`, registered in `tests/run.lua`
beside its parent.

**Size a peel against the file it lands on.** `OptionsWidgets.lua` was 1989 lines when issue #16
named its seam and 3700 when the peel was executed, so a cut sized against the older file never
fitted. Cut while the seam is still obvious, and when a change would carry a file across a line, put
the new code or the new cases in a file of their own in that change (v1.48.0's drag handle and its
suite are the example).

**The 1000–1500 band is on notice, not in breach, and it is ruled in one place.** Every band file
carries one of the dispositions `automated-tests-§4` allows a band entry (*accepted and why*, *peel
next*, or *already tracked as `<id>`*) in its Disposition cell in
[`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md)'s *Files by `layout-§1` band*
table, which carries its seam and its re-check trigger too. That cell is the band's only ruling: this
file keeps no band list, and the two register rows above name their members and defer the rest to it.
An *accepted* that outlives three consecutive release runs is no longer an acceptance and joins one of
those rows. A re-check trigger that has already fired on the day it is written is no trigger, and a
fired trigger is acted on in the change that fires it: the file peels on its named seam, or the cell is
re-ruled with a new trigger and date. Every earlier figure, ruling and peel is in
[`docs/measurements.md`](docs/measurements.md), which is where history goes rather than here.

Measured 2026-12-08, the band holds twelve payload files and no suite: `LibKa0s/OptionsSkinPicker.lua`,
`LibKa0s/OptionsIdList.lua`, `LibKa0s/Options.lua`, `LibKa0s/WaypointArrow.lua`,
`LibKa0s/OptionsTabs.lua`, `LibKa0s/OptionsWidgets.lua`, `LibKa0s/Skin.lua`, `LibKa0s/ForeverDB.lua`,
`LibKa0s/Callout.lua`, `LibKa0s/IconBrowser.lua`, `LibKa0s/SkinPaint.lua` and `LibKa0s/Sim.lua`.

**Out of the band, with a standing trigger.** Four payload files left the band on a named seam and
carry a trigger should they grow back: `LibKa0s/Perf.lua` (999; trigger 1000 lines; next seam the
report sections, `addFpsLines` through `lib.__budgetOver`), `LibKa0s/Widgets.lua` (893 since
the search box peeled to `WidgetsSearchBox.lua` at minor 34, LibKa0s#148; trigger 1000 lines; next seam the mode
strip, `STRIP_FILL` through `lib.TestStrip`), `LibKa0s/Slash.lua` (970; trigger 1000 lines; next seam the profile
verb, `lib.ProfileNames`, `Sl:ProfileSwitch` and `Sl:CliProfile`) and `LibKa0s/DebugLog.lua` (732;
trigger 1000 lines; next seam the logging half, `append` through `CopyText`). `Perf.lua` is one
line under its.

## Documentation map

`documentation-§3`'s tier model does not bind a library repo (see the applicability list above), so
there is no `ARCHITECTURE.md` and no Tier 1 set. What the tier model is *for* does still apply here:
a reader must be able to tell a doc that is missing from one that was never meant to exist, and no
page under `docs/` should be reachable only by listing the directory. So this section is the register,
in the place a library keeps its registers — this file.

**Every `.md` under `docs/` appears below.** Frozen and generated directories are named once each and
never enumerated per run: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`,
`docs/adoption/`, `docs/superpowers/`, `docs/seed-research/`, `docs/settings-coverage/`.

| Doc | Covers |
|---|---|
| [`README.md`](README.md) | What each module is, how to install and re-vendor, the repo layout |
| [`docs/api/`](docs/api/) | **The source of truth for every public contract** — one document per shipped version, per major (`Core`, `Tooltip`, `TooltipBlock`, `Env`, `Compat`, `Role`, `Lifecycle`, `Stepper`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Recipes`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `Export`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`, and `testkit`), and beside each one a generated `members-<version-key>.json` naming that version's public surface as data. A superseded document is never edited to describe new behavior; a manifest is never hand-edited at all — regenerate with `lua tools/gen-api-members.lua` |
| [`docs/api/CONSUMERS.md`](docs/api/CONSUMERS.md) | The consumer census: for every public export, which hosts call it (file:line), each textual hit classified as call / host duplicate / degradation stub, and a verdict on every zero-consumer export. Stamped with the version it measured; re-run with the tool it names after a release that adds a surface |
| [`docs/releasing.md`](docs/releasing.md) | The two version numbers (repo semver and the load-bearing per-file LibStub minor), the numbered release order, and the re-vendor rule |
| [`docs/validate-seeds.md`](docs/validate-seeds.md) | The seed-validation contract `/dev-copilot:validate-seeds LibKa0s <retail\|forever\|retail-classes\|forever-classes\|forever-recipes>` runs: the kit's client name sets and the payload's client assumptions re-checked against Ketho/BlizzardInterfaceResources (`tools/seeds/libseeds.py`), LibKa0s-Verdict-1.0's class lists (`VerdictClassData.lua`) against a pinned wago.tools build (`tools/seeds/classseeds.py`), and LibKa0s-Recipes-1.0's WoW Forever recipe table (`RecipesForever.lua`, generated whole by `tools/seeds/recipes.py`) and hand-curated gathering nodes (`GatherNodes.lua`), with its frozen bundles under `docs/seed-research/` |
| [`docs/record-schema.md`](docs/record-schema.md) | The in-game Perf capture record, field by field — the contract each consumer's `perf-analysis/README.md` points at rather than restating |
| [`docs/adoption-prompt.md`](docs/adoption-prompt.md) | The brief handed to a consumer repo adopting a major: what to wire, what to delete, and what must not be hand-rolled, with the index of every major (held to `tests/majors.lua` by `tests/test_versioning.lua`) and the members added since v1.78.0 |
| [`docs/fast-gate-adoption-prompt.md`](docs/fast-gate-adoption-prompt.md) | The drop-in brief for adopting the fast test gate in a consumer repo — what to copy, and the measured before/after it replaced |
| [`docs/adoption-report.md`](docs/adoption-report.md) | The collection-wide adoption state — which consumer has taken which major, and what each declined |
| [`docs/skins/README.md`](docs/skins/README.md) | The skin mockups: a standalone browser page and its Design-canvas sources, kept as the design reference for the nine skins and the starting point for `LibKa0s/SkinDefs.lua`'s token tables |
| [`docs/measurements.md`](docs/measurements.md) | The record of `layout-§1`'s line-count measurements, peels and band re-rulings through v1.128.0, and the full text of the register rows `LKA-6` reduced; history, never a ruling (the live census is *Files over the 1500-line cap* above) |
| [`docs/fixed-by-design.md`](docs/fixed-by-design.md) | The living fixed-by-design register (options-ui-§27): every element the library draws and every knob it decides that no host can pass, with its reason and the trigger that would reopen it. Edited in place; the frozen `docs/settings-coverage/<date>/` bundles hold the rulings that fed it |
| [`docs/test-cases.md`](docs/test-cases.md) | The generated case inventory; regenerate with `lua tests/run.lua --list`, never by hand |
| [`docs/automated-tests/README.md`](docs/automated-tests/README.md) | The four out-of-game suites, what each gates at which checkpoint, and where the frozen bundles live |
| [`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md) | One row per run; generated, never hand-edited |
| [`CHANGELOG.md`](CHANGELOG.md) | Required at a library root (`library-stack-§7`) — `testing-§10`'s versioning suite reads it |
| [`DEPENDENCIES.md`](DEPENDENCIES.md) | What to install before any of the above will run |

Adding a page under `docs/` means adding a row here in the same change. A page reachable only by `ls`
is the failure this table exists to prevent — `docs/adoption-prompt.md`, `docs/adoption-report.md`
and `docs/adoption/` were each in exactly that state before this section was written.

## The green gate

No commit without all of these clean, from the repo root:

```sh
lua tests/run.lua   # 0 failed  — `lua` MUST be 5.1; see DEPENDENCIES.md for why
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .  # 0 warnings / 0 errors; luacheck loads no kit, so it runs bounded (testing-§15)
python3 -m pytest -q tools/seeds   # the seed tool's cases; without pytest: python3 -m unittest discover -s tools/seeds
```

The third line is the seed contract's own gate ([`docs/validate-seeds.md`](docs/validate-seeds.md)
`## Gate`, LibKa0s#93), which also runs the suite under `KA0S_KIT_CLIENT=forever`.

Beside the gate, not in it: `lua tests/perf.lua` (from v1.137.0, LibKa0s#147) measures the creature
index builds over a large invented database, the Verdict gear judge through the Pawn adapter
(LibKa0s#152), the icon browser's first open, Game icons tab, search text warm and search
typing (PL-LK-X2), a settings tab click built and re-shown over a large page (PL-LK-X1), and a
skin change over a large recorded set, shown and hidden, with the Feed preview row's repaint
(PL-LK-X3), and the ForeverDB name searches, a fresh query and typing on, over 20,000 creatures and
40,000 invented items (PL-LK-X5), and the virtual list over 10,000 invented rows, opened, scrolled and
resized (PL-LK-X6), and the settings panel's font preload, a first show and the stepped pass over
invented faces (PL-LK-X7), and the skin picker's first open, its face warm, its list's first open and a
later show (PL-LK-X8), and a long debug-console report's call and its stepped fill (PL-LK-X9), and the ForeverDB item sources of an invented 300-source item, whole,
one kind and counted (LibKa0s#157), and the Recipes builder and index build over invented recipes, in
one go and stepped (LibKa0s#158), and the stepped export job over 20,000 invented rows, made, csv
and plain text (LibKa0s#159), and a settings tab's first visit above the fold and its stepped rest, and a profile and a rail switch
back onto kept tab bodies (LibKa0s#160), and the pooled reorder list over 25 invented rows, opened,
repainted and a drag dropped (LibKa0s#161), and its extended list over mixed heights and headings,
opened, repainted and a drag clamped at a heading, with a 48-row stepped first build (FU-LK-POOL), and the virtual band over 5,000 invented entries and a
measured card, opened, scrolled and refreshed (LibKa0s#162; all the
kit's `budget:` lines), and exits 1 on a row, byte-ceiling,
step-budget, worn-item-call, widget-count, primitive-count, names-scanned, row/bind/frame/face/line-count or
frame-budget breach. A
change to `LibKa0s/ForeverDBCreatures.lua`, `ForeverDBStore.lua`, the shell's readers and name search, `VerdictScore.lua`, `VerdictGear.lua`, the
`IconBrowser*.lua` files, `WidgetsSearchBox.lua`, `OptionsTabbed.lua`, the flow engine
(`OptionsFlow.lua`), `Skin.lua`'s repaint, `FeedPreview.lua`, `WidgetsVirtualList.lua`, the reorder lists (`WidgetsReorder.lua`,
`WidgetsReorderPool.lua`), `WidgetsVirtualBand.lua`, the font preload
(`OptionsScroll.lua`), the skin picker (`OptionsSkinPicker.lua`, `OptionsSkinPickerQueue.lua`), the
report's fill (`DebugLogDiagnostics.lua`), `Stepper.lua`'s idle queue, `StepperIndex.lua`, the Recipes index build (`Recipes.lua`) or the export job (`Export.lua`) runs it before its commit, and a
ceiling moves only with its reason beside it in that file.

That `luacheck` figure is **scoped by `.luacheckrc`'s `exclude_files`**, not repo-wide: everything
but `tests/_kit/` (the same scope `docs/releasing.md` step 1 gives). How many files that is, no
prose here says: luacheck prints it (`in N files`), and every run's
[`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md) *Lint* section carries it,
generated, with the exclusions named beside it. A hand-typed copy of that count is one more figure
to drift, and it did. 0/0 only means something if the files carrying the change are inside the
checked set.
