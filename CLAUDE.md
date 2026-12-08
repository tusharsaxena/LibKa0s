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
| `localization-§5` | `lib.ICONS` keeps `minimise`, the one British spelling left in the shipped payload | The key is not prose. `lib.Icon` (`LibKa0s/Media.lua`) builds the texture path **from** the key — `base .. ICON_DIR .. "\\" .. name` — and the file on disk is `minimise.tga`, vendored into every consumer's `libs/LibKa0s/media/icons/`. Renaming the key alone points at a texture that does not exist, and `Media.lua` records what that costs, in its *WHY AN UNKNOWN NAME ANSWERS NIL* header and in `lib.Icon`'s own doc comment: a texture that fails to load draws nothing and raises nothing, so the icon simply disappears from every consumer's title bar with no error anywhere. Renaming it safely needs a second `.tga` or an alias map, which is a change to `Media.lua`'s surface, not a spelling fix. Filed as `LK-06` in `docs/audits/2026-09-07/`, which names the key as "a key consumers bind against" and asks for an alias rather than a rename. | 2026-09-07, executing `M1-LK-11` | A `minimize.tga` shipped beside the current file, or an alias map in `lib.Icon` — either ends this row, and the key moves in the same change as the eleven consumers' re-vendor. `tests/test_prose.lua` reddens on its own if the exemption ever stops matching, so a dead row cannot sit here unnoticed. |
| `localization-§5` | The kit ships a US-English gate (`tests/_kit/test_prose.lua`) and this repo leaves it unwired, running its own `tests/test_prose.lua` instead. `testing-§9` and `localization-§5` between them permit exactly that — wire the kit's copy, or wire your own and record why the kit's is unwired — and this row is the record. The suite inventory reads it and reports the kit's copy once, as a declared skip carrying this reason, so the decline appears in `docs/test-cases.md` and in every run's output rather than as a gate nobody knows is not running. | The kit's copy is the broader gate over the same rule and the narrower one over this repo. Broader: it reads the whole tracked set, where this repo's reads only the two folders whose bytes ship. Narrower: this repo's copy carries two cases the kit's has no equivalent for — no non-ASCII byte reaches a player from the shipped library, the em dash excepted, and no retired `§N.M` section reference survives in the shipped library or the shipped kit — and wiring the kit's copy alone would retire both over the payloads eleven consumers receive by copy and cannot fix for themselves. The ASCII case reads `LibKa0s/` only: the kit prints to a terminal and `tests/_kit/` never ships, so from kit revision 26 kit strings carry the section sign in their citations. What the extra breadth would cost was measured on 2026-09-23 at kit revision 25: the kit's copy reports **1121 lines across 147 files** here. **Twelve of them are in the shipped payload outside the gate's own source, and all twelve are the two rows above** — the gate this repo runs is already green over everything it ships. The other 1109 are records this repo must not rewrite or does not write at all: 560 in `docs/api/`'s frozen per-version documents, 150 under `tests/`, 118 under `docs/adoption/`, 107 under `docs/superpowers/`, 63 in `CHANGELOG.md`'s entries, 46 in the generated `docs/test-cases.md`, and 23 in `testkit/test_prose.lua` itself, which quotes every forbidden spelling in order to forbid it and gained six more with kit revision 25's carve-out fixtures. That 2026-09-23 figure also counted 21 lines in `docs/adoption-prompt.md`, which is a live page and not a record: it has since been swept to US English with `docs/adoption-report.md`, and `tests/test_prose.lua` gates both (`LK-08` of Ka0sAddonsCommonTasks `docs/2026-10-07-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`, resolving `LK-28` of this repo's `docs/audits/2026-10-07/`). The measurement itself is not recomputed. Re-measured 2026-09-23 after the revision-25 fix passes, with the kit's gate wired in a throwaway copy of this checkout; the figures before that re-measurement were 1115 / 143 / 17. The kit's exclusion list named five frozen-bundle folders at revision 25 and this repo has three more of its own. Revision 26 takes one of the three, `docs/superpowers/`, into the kit's list with `docs/investigations/` (which this repo does not have), so the 107 lines there leave the count, and reads the two `docs/automated-tests/` store-root files back in, which this repo's own gate now reads as well; closing the gap with per-file waivers is the whole-file waiver `localization-§5` forbids, and closing it with `skipDirs` would leave 150 real hits under `tests/`, which is a US-English sweep and not an integration. That sweep landed on 2026-09-24 (commit `68072ed`, `LK-29` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`, resolving `LK-28` of this repo's `docs/audits/2026-09-23/`): `tests/`, the live document of every major under `docs/api/` and that folder's README, `docs/releasing.md`, `README.md`, `DEPENDENCIES.md`, this file and `tools/artwork/` carry **0** prose hits (the two adoption pages joined them on 2026-10-07), and `tests/test_prose.lua` now gates them in a case of its own. | 2026-09-23, integrating kit revision 25 | The kit's copy grows the non-ASCII and retired-section cases, **or** `docs/api/`, `docs/adoption/`, `docs/superpowers/` and released changelog entries join the kit's own frozen-bundle exclusions and this repo's `tests/` prose is swept to US English. Either ends this row. The sweep half is done (0 prose hits under `tests/` and in the live docs since 2026-09-24), so what is left of the second is the kit's own frozen-bundle exclusions. |
| `compat` | `LibKa0s/Perf.lua` reads the specialization globals inline (`P.Context`'s `C_SpecializationInfo.GetSpecialization` / `GetSpecializationInfo` read in `LibKa0s/Perf.lua`, in the file-level `specName` P.Context's reader table calls since `GI-LK-11`, cited by function rather than line because Perf's line numbers move with every peel), duplicating `LibKa0s-Compat-1.0`'s spec pair (`lib.GetSpecialization` and `lib.GetSpecializationInfo`, both in `LibKa0s/Compat.lua`). The copies are close: since Perf minor 16 (`WFP-LK-04`) Perf ladders both readers, the namespaced rung then the global, as Compat does, and still reads them inline, with no dependency on Compat. | Raising Perf's floor to Compat is a vendoring break for eleven consumers (`ls -d ../*/libs/LibKa0s/Perf.lua \| wc -l` from this checkout, 11 on 2026-09-23) in a release declared additive: v1.55.0 moves no existing file's minor, and a new floor is the change to the vendoring `library-stack-§7` treats as breaking. Ruled as reading A of the Compat major's open question on this read; [the Compat document](docs/api/Compat/version-1-docs.md) states the same decision under *The library's own inline spec read*. This row supersedes `LK-31` in the frozen `docs/audits/2026-09-08/` bundle (`04_TECHNICAL_DESIGN.md`, `05_EXECUTION_PLAN.md` step 5), which asked for one owner of the spec reader and proposed `Core.lua`, with `Env.lua` as the alternative. Neither was taken; Compat now exists as that owner, and the only open question is when Perf floors on it. The bundle is not edited. | 2026-09-23 | The next Perf floor raise made for any other reason. |
| `events-frames-taint-§1` | Three widget-owned private frames call `RegisterEvent` raw, with no pcall'd per-event helper, no player-reachable rejected-name record and no AceEvent: `LibKa0s/OptionsCombat.lua`'s combat lock (`PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED` on `lib.__combatFrame`, in `lib.__syncCombatEvents` and `lib.__pageShown`; `LibKa0s/OptionsTabs.lua`'s until the 2026-09-26 automated-tests sweep moved it there, unchanged), `LibKa0s/WidgetsDropdown.lua`'s popup-menu dismiss (`GLOBAL_MOUSE_DOWN` on the shared dropdown menu, in the dropdown button's `OnClick`; `LibKa0s/Widgets.lua`'s until `FU-L2` moved it there, unchanged), and `LibKa0s/OptionsRegistry.lua`'s park frame (`PLAYER_REGEN_ENABLED` on `lib.__parkFrame`, in `lib.__parkRegistration`, from Options minor 24 and commit `d02a161` (`LK-25` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`); `LibKa0s/Options.lua`'s until the same sweep moved it there, unchanged). | The section is written against an addon's event traffic (`addon:RegisterEvent`, a module's disable path, the player-facing debug verb), and these frames carry one widget's UI state, not the host's. Its per-event isolation exists so that one retired or misspelled name cannot deafen a registration block; the names here are stable core client events, so that failure has no route in. This row is **not** justified by "the library cannot use AceEvent": `LibKa0s/Bus.lua` already resolves AceEvent-3.0 at call time, and `lib.SafeRegisterEvent` (`LibKa0s/Core.lua`) is the pcall'd helper the section asks for, available to any of these sites. Filed as `LK-37` by the 2026-09-23 audit (`docs/audits/2026-09-23/`), which chose a register row over that helper route: three minors and a re-vendor for no reachable benefit. `LibKa0s/OptionsKeybinds.lua`'s `UPDATE_BINDINGS` frame (`lib.__keybindEventFrame`, from OptionsKeybinds minor 3) registers through `lib.SafeRegisterEvent` on purpose, so it is not a fourth raw site and does not fire this row's trigger; neither is `LibKa0s/OptionsCombat.lua`'s pullout watcher (`GLOBAL_MOUSE_DOWN` on `lib.__pulloutWatch`, from OptionsCombat minor 4, `R4-L1` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND4/`), which registers the same way, nor `LibKa0s/OptionsSkinPicker.lua`'s open skin list (`GLOBAL_MOUSE_DOWN` on the list's own frame while it is open, from OptionsSkinPicker minor 10, `R5-L4` of Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`), which registers through `lib.SafeRegisterEvent` too. | 2026-09-24, executing `LK-30` of Ka0sAddonsCommonTasks `docs/2026-09-23-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/` (commit `6eaa41f`) | Any of these frames registers an event newer than the current expansion, or a fourth private registration site appears in `LibKa0s/`. Either reopens the choice between this row and routing every site through `lib.SafeRegisterEvent`. |
| `automated-tests-§4` | Five files in `layout-§1`'s 1000–1500 band, four since the v1.84.0 peels, have been carried as *accepted* past the watch list's three-run shelf life, and this row is their tracker. Measured 2026-10-07 with the command under *Files over the 1500-line cap*, each with its seam and its trigger: `LibKa0s/OptionsWidgets.lua` (1164 at minor 46, measured 2026-11-14, the slider box guard of Skill Master's round 9 (L0), no maker added; 1080 at minor 42, measured 2026-11-01; 1073 at minor 40, measured 2026-10-31, whose `note` dispatch adds no maker; 1066 at minor 39, after the flow engine peeled on its named seam to `LibKa0s/OptionsFlow.lua` (360); seam now: the choice grid, `O.ChoiceGrid` and its helpers; trigger: 1250 lines or the next maker added), `LibKa0s/OptionsIdList.lua` (1339 at minor 9, measured 2026-11-03; 1290, re-measured 2026-10-31 at minor 7; no seam inside it, since the list and its entry-line layout are one piece of machinery, so at the trigger a seam is named before the append; trigger: 1350 lines), `LibKa0s/OptionsTabs.lua` (1185 at minor 17, measured 2026-11-07, after `WFP-LK-08` peeled the header block and the sub-strip, `O.PageHeader` and `O.SubTabStrip`, to `LibKa0s/OptionsHeader.lua` (166); 1295 at minor 16, measured 2026-11-07, the `clients` gate's two one-line calls into `OptionsRegistry.lua`'s `lib.__GateTabSpec`, no member added and 5 lines under the trigger, the gate having first reached 1300 inline; 1291 at minor 14, measured 2026-11-01, no member added, and 9 lines under the trigger; 1289 at minor 13, measured 2026-10-31, whose `PageBanner{ acts }` adds no member; 1169 at minor 12, after the tabbed page peeled on its named seam to `LibKa0s/OptionsTabbed.lua` (253); the header block and the sub-strip peeled at minor 17; seam now: the tab paint; trigger: the next member added or 1300 lines) and `LibKa0s/Options.lua` (1340 at minor 35, measured 2026-10-31, no member added; 1335, re-measured 2026-10-31 at minor 34, no member added; 1332 at minor 33's one guarded `__AttachAppearance` line in `attachHalves` and its two header lines, no member added: the Appearance tab's members are `LibKa0s/OptionsAppearance.lua`'s, attached the way `OptionsKeybinds.lua`'s are; 1329 at minor 32's one `__AttachSkinAce` line in `attachHalves`, no member added (1325 at minor 31's two skin calls); seam: the reset walk, `runBulk`, `O.RestoreDefaults` and `O.RestoreAllDefaults`; trigger: the next member added or 1400 lines). Peeled for v1.84.0 (step 1 of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/M2_LIBRARY_RELEASE.md`, on these seams), and out of this row: `LibKa0s/OptionsIds.lua`. | No file is over the cap, three have a named seam and the fourth has its trigger, and a peel is a release with a re-vendor into every consumer (*A peel here is a release* below), so each is scheduled at its trigger rather than now. The section asks for a tracked deviation with an id and an owner once an *accepted* outlives three release runs. Three of the five cells cited issue #32, which is closed, and an item of the finished 2026-09-26 automated-tests sweep, and neither is a tracker. Filed as `LK-17d` by the 2026-10-07 audit (`docs/audits/2026-10-07/`), which asked for an open issue per file. That remediation run ruled out opening new issues, so the tracker is this row (item `LK-09` of Ka0sAddonsCommonTasks `docs/2026-10-07-REVIEW_AND_STANDARDS_AUDIT_REMEDIATION/`). | 2026-10-07, owner Tushar Saxena, under the owner's standing autonomy for that plan | Any of the four reaches its trigger, and then that file peels on its named seam in the change that reaches it. **Or** a GitHub issue is opened to track the band, and then this row is retired in favor of it. |
| `automated-tests-§4` | Six payload files in `layout-§1`'s 1000–1500 band, two since the v1.84.0 peels, had a fired re-check trigger, a spent three-run shelf life or no tracker, and this row is their tracker (id `FX-LK-SIZE`). Measured 2026-10-31, each with its seam and its trigger: `LibKa0s/OptionsSkinPicker.lua` (1399 at minor 12, measured 2026-11-16 at v1.105.0's close, `LK-REL`'s `buildMarks` split out of `buildChrome` (CCN 19 to the cap) and its minor 10 and 11 header notes condensed, 1 under the trigger; 1398 at minor 12, measured 2026-11-16, with LibKa0s#86's gear moved into the header through Widgets' `HeaderButtons`, 2 under the trigger; 1399 at minor 12, measured 2026-11-16, with LibKa0s#92's toolbar tips placed below their control and their header note, 1 under the trigger; 1396 at minor 12, measured 2026-11-16, after the queue's section left it for `LibKa0s/OptionsSkinPickerQueue.lua`, the peel of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`; 1264 at minor 6, measured 2026-11-01; 1256 at minor 5, after the rows' section left it for `LibKa0s/OptionsSkinPickerRows.lua`; seam: the queue, to a file of its own; trigger: 1400 lines) and `LibKa0s/SkinPaint.lua` (1048 at minor 19, measured 2026-11-06, no function added; 1023 at minor 17; seam: the window block, to `LibKa0s/SkinPaintExtras.lua`; trigger: 1050 lines or the next SkinPaint minor, which fired at minors 14, 15 and 16. **Disposition, 2026-11-01, not peeled at v1.85.0's close:** the block is some 160 lines that paint every window, its shared locals need handing over, and it would take `SkinPaintExtras.lua` from 793 to about 950, beside the band's floor, in a release close, where three small minors moved no window code. The trigger narrows to 1050 lines, or the next SkinPaint minor that adds a function, and that change peels first). `LibKa0s/WidgetsDragHandle.lua` (1022 at minor 13, measured 2026-11-06, seam: its tooltip half; trigger: 1100 lines) left this row at minor 14 (2026-11-16), 1022 -> 910, when that half peeled to `LibKa0s/WidgetsDragHandleTip.lua` (LibKa0s#92's run, Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`; the census below). Peeled for v1.84.0 (step 1 of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/M2_LIBRARY_RELEASE.md`, on these seams), and out of this row: `LibKa0s/Skin.lua` (which stays in the band at 1045, ruled in the census), `LibKa0s/SkinDefs.lua`, `LibKa0s/SimPanel.lua`, `testkit/mock_base.lua`. Rejoined at v1.85.0's re-cut (2026-11-01): `LibKa0s/Skin.lua` (1098 at minor 17, measured 2026-11-06; 1097 at minor 15, measured 2026-11-02; 1090 at minor 15; seam: the frame registry and the repaint, to a secondary file paired on the Skin shell; trigger: 1100 lines), because run `20261101-120315`'s watch list said one more carry as *accepted* owed a fix or a tracked deviation. | No file is over the cap. Each seam is a new shipped file or a kit file, so a peel is a release with a re-vendor into every consumer (*A peel here is a release* below). The remediation plan of 2026-10-31 ruled out editing the payload, and its M2 addendum then ruled the v1.84.0 release that took these peels. `Skin.lua`, `SkinDefs.lua` and `SimPanel.lua` had spent the shelf life as *accepted*; `testkit/mock_base.lua` sat *on notice* outside any tracker; `OptionsSkinPicker.lua` and `SkinPaint.lua` join so that every payload row in the band has one. | 2026-10-31, owner Tushar Saxena, `FX-LK-SIZE` of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/` | Any of the three reaches its trigger, and then that file peels on its named seam in the change that reaches it. **Or** a GitHub issue is opened to track the band, and then this row is retired in favor of it. |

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
(`docs/releasing.md`, the Role Consumers row). The seventh tracks four band files whose acceptance outlived its shelf life, each
with the seam it peels on and the trigger that peels it. The eighth does the same for payload files.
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
what `library-stack-§7`'s applicability list settles, and it is why the 2026-09-07 audit's Low grade
on both breaches below no longer stands. `testkit/` is **authored here** and capped like anything
else; `tests/_kit/` is this repo's own vendored copy of it and is not, on the same terms every
consumer's copy is exempt. The second carve-out, generated non-shipping data, has no instance here.

**The heading is nested, and the gate is the kit's.** From kit revision 25 the census's parent is
fixed at `## Documented deviations` in whichever document hosts it, so the level follows that
register rather than the host — a `##` register takes a `###` census beneath it, here and in the
consumer addons, which host theirs in `docs/ARCHITECTURE.md`. This repo owed that one-level move and this
is it. What reads the table is now `tests/_kit/test_layout_cap.lua`, wired as
`{ name = "test_layout_cap", dir = "tests/_kit/" }`; the hand-written copy this repo carried is
deleted, because a twelfth local copy of a gate the kit ships is the drift the kit gate exists to
end — five repos wrote their own and no two were byte-identical. The two facts the gate cannot
infer arrive through `Kit.layoutCap` in `tests/run.lua`: `hub = "CLAUDE.md"`, because this is where
a library repo keeps its engineer context, and no `exempt` set, because the generated-data
carve-out has no instance here.

A file over the cap has three terminal states, not one: peeled, an **open issue naming the seam** a
peel would follow, or a **ratified row** in the `## Documented deviations` register this heading
now nests under, carrying a re-check
trigger. What the rule refuses is a fourth state — a breach nothing anywhere remarks on, "the count
sitting in a bundle manifest that no document reads". This repo had precisely that: an `overCapFiles`
figure in the `docs/automated-tests/` manifests that no document read, and a RESULTS.md watch list
that denied it. This section is the remark, and it is why an audit **MUST NOT** re-file `layout-§1`
against a file in it.

**Nothing is over the cap today**, measured 2026-09-26 at the end of the automated-tests sweep's
suite split, with the command below. There were two rows at the start of that sweep, and both left
the census in it. `LibKa0s/OptionsWidgets.lua` (3852 on 2026-09-24, after `LK-28` moved
`RenderTabbedSchema` out to `LibKa0s/OptionsTabs.lua`) left when issue #32's id surface moved out to
`LibKa0s/OptionsIds.lua` and `LibKa0s/OptionsIdList.lua`, which took it to 1422. The id surface was
about 2460 lines, more than one file under the cap can hold, so it went to two files rather than the
one #32 named. `tests/test_options_widgets.lua` (4086) left in two steps under issue #33: its
`ResolveId` / `IdInput` / `IdList` cases (92 of them, 1834 lines) went with the module's id half, in
that file's commit, to `tests/test_options_ids.lua`, `tests/test_options_idlist.lua` and
`tests/test_options_idlist_layout.lua` with their benches in `tests/fixture_ids.lua` (4086 → 2257),
and the 2257 that were left split on the suite's own case seams, every case moved unchanged:
`tests/test_options_choicegrid.lua` (425, `O.ChoiceGrid`), `tests/test_options_flow.lua` (801, the
flow engine and the tabbed page) and `tests/test_options_landing.lua` (340, `O.TextRow` and
`O.BuildLandingPage`), with the makers staying behind (717) and the shared bench in
`tests/fixture_widgets.lua`. The rows were earlier measured 2026-09-23 at kit revision 25, at
v1.55.0 (`06b4051`) and at kit revision 26, with

```sh
git ls-files '*.lua' | grep -v '^tests/_kit/' | xargs wc -l | sort -rn
```

**v1.39.0 peeled the chrome, and the two Options rows survived it.** Issue [#16](https://github.com/tusharsaxena/LibKa0s/issues/16)
named one seam — the tab and page chrome — and that seam is now `LibKa0s/OptionsTabs.lua`, which
left v1.39.0 at 973 lines and reached **1493**, minor 22's combat lock, minor 23's dispatcher, minor 5's rail inset (`SR-LK-01`, v1.61.0) and,
on 2026-09-24, `RenderTabbedSchema` (`LK-28`) having landed in it since; its cases are in
`tests/test_options_tabs.lua` (1218; 842 before `LK-27` and `LK-28`; 954 after the 2026-09-26
sweep split the tabbed page's cases out to `tests/test_options_tabbed.lua`). On 2026-09-26 the
automated-tests sweep moved the combat lock's page chrome out to `LibKa0s/OptionsCombat.lua` (249),
which took it to **1293**.
Both issues are closed and both peels are done. What they did not do is clear the cap, and the
arithmetic says why rather than the effort: `OptionsWidgets.lua` was **1989** lines when #16 was
written and **3700** when it was executed, because Options minor 16's id surface landed in between;
it was 3922 with everything up to minor 30 in it, and is 3852 now that `RenderTabbedSchema` has
left it. A peel sized against the file of 2026-09-08 was never
going to fit the file of 2026-09-16. The rows were retargeted at what was left rather than
deleted, which is the whole point of a census a gate reads, until the 2026-09-26 sweep's id peel
and suite split took both under the cap (above).

**Both rows are issues, not register rows.** The sibling repository doing this same work gives
its *mirror suites* register rows rather than issues, on the argument that a suite has no seam of its
own. That argument holds here too and is written into #8 — the suite peels on the module's seam, in
the module's commit — but the row would have been a second record of a file that **already had an
open issue**, opened when the file was 1114 lines and carrying its own hard trigger, "crosses 1500 →
split". That trigger has fired. Rewriting the issue it fired on is one record; a register row beside
it would be two records free to disagree, which is the failure this section exists to prevent. The
deviation register above also stays deliberately near-empty (see its note), and a breach with a live
issue is not a deviation from the standard — it is one of the states the standard allows.

**`testkit/framework.lua` was a third row, and kit revision 26 peeled it rather than ratifying
it.** Kit revision 25's `resolveDir` / `adviceDir` pair, a fix two consumers needed before their
suites could run at all, took the file past the cap, and v1.55.0's complexity split left it at 1583.
Its row read "Ratified deviation row", but the `## Documented deviations` register above never held
one: a disposition naming a terminal state that did not exist, which the 2026-09-23 audit filed as
`LK-34`. Revision 26 moved the assertions and the surface-parity gate out to `testkit/asserts.lua`,
a seam that shares no state with the rest of the file, and that left `framework.lua` at 1381 with
nothing for the row to record, so the row is gone rather than repaired. The seam the row had named
for a peel, the suite inventory, was taken on 2026-09-26 by kit revision 28 (the automated-tests
sweep's `ATS-03`), which moved it and the path helpers it keys on, unchanged, to
`testkit/inventory.lua` (515) and left `framework.lua` at 920, out of the band.

**The line counts are dated, and nothing asserts them.** What `tests/_kit/test_layout_cap.lua`
asserts is
the *membership* of this table, in both directions: a file that crosses 1500 and is not listed here
turns the suite red, and so does a row for a file that has fallen back under the cap or been deleted,
so the census cannot become a graveyard. A figure in this column is a measurement, not a claim about
today — `OptionsWidgets.lua` was 1838 at the 2026-09-07 review and the suite 2287, then 1989 and
2398 on 2026-09-08, 2812 and 3285 on 2026-09-16, 3113 and 3541 earlier on 2026-09-20, 3922 and 4086 on 2026-09-22, and both moved
while nobody was watching, which is the whole argument for having a gate rather than a paragraph.

**A peel here is a release, and v1.39.0 is the worked example.** `LibKa0s/` is re-vendored
whole-folder into every consumer and every file in it carries its own LibStub minor, so a peel adds
a payload file, a `LibKa0s.xml` row, a minor, a row in `tests/majors.lua`, the multi-file pairing
guard on its own minor **and** the shell's (`lib.__tabsMinor` / `lib.__tabsShellMinor` in
`LibKa0s/OptionsTabs.lua`, following `lib.__widgetsShellMinor`), **a component on the major's version
key**, an API document and a regenerated manifest — a deliberate release, not a tidy-up. The
2026-09-07 remediation plan ruled out splitting any file (`03_SPEC.md` § C22 non-goals) and that
cycle's deliverable was the disposition; this cycle executed it.

**The 1000–1500 band is on notice, not in breach**, and every figure in it was re-measured with the
same command on **2026-09-26 at v1.62.0's release, kit revision 31**, after the automated-tests
sweep. It is prose rather than a second table on purpose: the gate above reads every
backticked-path table row under this heading as a census row, so a band table here would be ten
rows claiming to be breaches. Ten files at that write-out, three fewer than the thirteen of the
2026-09-24 write-out: the sweep took six out and its id peel brought three in. Six now:
`tests/test_options.lua`, `tests/test_schema.lua`, `LibKa0s/Widgets.lua` and `LibKa0s/Perf.lua`
left on 2026-10-01 (below), and `LibKa0s/Slash.lua` came in and left again the same day. Seven
at v1.76.0 (2026-10-23): `tests/test_sim_panel.lua` came in. Nine at v1.77.0 (2026-10-24): `LibKa0s/DebugLog.lua`
and `tests/test_options_compose.lua` came in. Eight on 2026-10-25 (`LK-09` of Ka0sAddonsCommonTasks
`docs/2026-10-25-SKINNING/`): `LibKa0s/DebugLog.lua` left on its named seam (below). Re-measured at
v1.78.0's close (2026-10-25): still eight, nothing over 1500, and every figure
below is current. Re-measured 2026-10-27 after the skin-feedback rounds (`SF-*` of
Ka0sAddonsCommonTasks `docs/2026-10-26-SKIN_FEEDBACK/`): still eight, none of them touched. Re-measured at v1.79.0's close
(2026-10-28, `SO-05` of Ka0sAddonsCommonTasks `docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER/`): still eight, nothing over
1500, every figure below current; the release's new files, `LibKa0s/OptionsSkinPicker.lua` (765),
`LibKa0s/Toast.lua` (460) and `tests/test_options_skin_picker.lua` (966), are out of the band. Re-measured at v1.80.0's
close (2026-10-29, the release close of Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/`): **nine**, nothing over
1500. `LibKa0s/Skin.lua` came in (below); the other eight are untouched since v1.79.0, so their figures stand. The
release's other grown files are out of the band: `LibKa0s/SkinPaint.lua` 994, `LibKa0s/SkinAce.lua` 917,
`LibKa0s/OptionsCompose.lua` 848, `LibKa0s/SkinPaintControls.lua` 752. Re-measured 2026-10-30 on the branch of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/` (the run that releases v1.81.0): **twelve**, nothing over
1500, no re-check trigger fired. Three came in: `LibKa0s/SkinDefs.lua` and `tests/test_options_skin_picker.lua` (below),
and `LibKa0s/SimPanel.lua` (1018, recorded with SimPanel's history further down). `LibKa0s/OptionsIds.lua`,
`LibKa0s/OptionsIdList.lua` and `LibKa0s/Skin.lua` grew and their figures below are re-measured; `LibKa0s/OptionsTabs.lua`
(1382, two comment lines of `LK-06c`) and `LibKa0s/OptionsWidgets.lua` (1447, unchanged) added no member or maker, and
`LibKa0s/Options.lua` is untouched (1335). The run's other grown payload files are out of the band:
`LibKa0s/SkinPaint.lua` 979 at minor 12. Re-measured at v1.81.0's close (2026-10-30, the release close of the same run): still
**twelve**, nothing over 1500, no re-check trigger fired, every figure below current (the font-height fix and the
consumer notes moved no band file). Re-measured 2026-10-30 on the branch of Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/` (the run that releases v1.82.0, `LK-13`): **fourteen**, nothing over 1500.
Two came in, `LibKa0s/SkinPaint.lua` (1002) and `tests/test_options_appearance.lua` (1231), both below;
`LibKa0s/OptionsWidgets.lua` peeled on its named seam to the new `LibKa0s/OptionsSwitch.lua` (163) at its trigger and
stays in the band at 1370; `LibKa0s/Skin.lua`, `LibKa0s/SkinDefs.lua` and `tests/test_options_skin_picker.lua` grew under
their triggers, re-measured below; the other band files are untouched. Re-measured at v1.82.0's close (2026-10-30,
the release close of the same run): still **fourteen**, nothing over 1500, no re-check trigger fired, every figure below current (the close's one
CCN split is in `LibKa0s/WidgetsDragHandle.lua`, 951, out of the band). Re-measured at v1.83.0's close (2026-10-31, the release close of
Ka0sAddonsCommonTasks `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`): still **fourteen**, nothing over 1500. Three re-check
triggers fired, `LibKa0s/Skin.lua`'s, `LibKa0s/SkinDefs.lua`'s and `tests/test_options_appearance.lua`'s, and each is re-ruled
below; a peel at the close would land after the release's independent review and, for the two payload files, move
the Skin key again. The new `LibKa0s/OptionsMedia.lua` (450) is out of the band. Re-measured 2026-10-31 after the picker-rows addendum of the same
run: **fifteen**, nothing over 1500. `LibKa0s/OptionsSkinPicker.lua` came in (below), and `LibKa0s/Skin.lua` grew (below). Re-measured at the pre-merge automated-test run (2026-10-31,
`docs/automated-tests/20261031-202020/`): still **fifteen**, nothing over 1500, no re-check trigger fired. Re-measured 2026-10-31 by
`FX-LK-SIZE` of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`: **eleven**, nothing over 1500. Four suites left
on their named seams (the paragraph after this list), and the six payload files whose rows had spent their shelf life moved
to the tenth register row, because that plan edits no payload. Re-measured 2026-10-31 after the v1.84.0 peels: **seven**, nothing over
1500, every figure below current. `testkit/mock_base.lua`, `LibKa0s/OptionsIds.lua`, `LibKa0s/SkinDefs.lua` and `LibKa0s/SimPanel.lua`
left (the list after this one); `LibKa0s/OptionsSkinPicker.lua`, `LibKa0s/OptionsTabs.lua`, `LibKa0s/OptionsWidgets.lua` and `LibKa0s/Skin.lua`
peeled too and stay in it, the last two within 70 lines of its floor. Re-measured 2026-10-31 after the Charts major (LibKa0s#66): still **seven**, nothing over
1500. The new major's two files are out of the band, `LibKa0s/Charts.lua` (474) and `LibKa0s/ChartsRender.lua` (589), because the port would have come in at 1032 as
one file. `library-stack-§7`'s bar 1 needs no register row for it: Loot History and DPS Race each already draw these shapes, and DPS Race's copy is the one that carries a deviation row until its adoption. Re-measured at v1.84.0's close (2026-10-31): still **seven**, nothing over 1500, no re-check trigger fired by the close itself. Re-measured 2026-11-01 at `FS-L6`: **eight**, nothing over 1500; `LibKa0s/WidgetsDragHandle.lua` came in (below). Re-measured at v1.85.0's close (2026-11-01): **nine**, nothing over 1500. `tests/test_launcher.lua` came in at 1108 with `FS-L1`'s skin cases, no re-check trigger of its own yet: **accepted**, seam: its *the tooltip follows the skin* section, to a suite of its own; trigger: 1200 lines. Re-measured 2026-11-01 after the owner's rulings (`FS-FIX`): still **nine**, nothing over 1500, no re-check trigger fired. `LibKa0s/Widgets.lua` (999 at minor 21, measured 2026-11-01 after the review's `FS-FIX`, its older header notes condensed to hold it there) stays out of the band, one line under its 1000 trigger, its search box the seam; `LibKa0s/SkinPaintExtras.lua` (997 at minor 16, its older header notes condensed), `LibKa0s/SkinPaintControls.lua` (982 at minor 15) and `LibKa0s/OptionsCompose.lua` (974 at minor 18) stay out of it too. Re-measured 2026-11-04 at v1.85.0's `R6-REL2` re-cut (automated-tests run `20261104-024106`): **fifteen**, twelve payload files and three suites, nothing over 1500. Since the `FS-FIX` count `LibKa0s/Widgets.lua` (1058 at minor 22, `R5-L5`'s `W.IconText`), `LibKa0s/SkinPaintExtras.lua`, `LibKa0s/SkinPaintControls.lua`, `LibKa0s/OptionsCompose.lua`, `tests/test_media.lua` and `tests/test_debuglog.lua` came in; `tests/test_launcher.lua` is at 1196, 4 under its 1200 trigger. `LibKa0s/Widgets.lua` has no row of its own below: it is unruled, as the run's RESULTS.md cell says, and its seam and trigger are the lead's call, not this record's. Re-measured 2026-11-04 on the branch of Ka0sAddonsCommonTasks `docs/2026-11-04-SMOKE_ROUND7/`: still **fifteen**, nothing over 1500. `tests/test_launcher.lua` is at 1218 with `R7-L1`'s window-host case, so **its 1200 re-check trigger has fired**; it is a suite, so the peel on its named seam (the *the tooltip follows the skin* section, to a suite of its own) is no release, and it is left to the lead. No other band file moved. Re-measured 2026-11-05 on `feat/2026-11-05-cascading-menus` (OutfitterReborn `docs/superpowers/plans/2026-11-05-smoke-round-2.md`, Task 1): still **fifteen**, nothing over 1500. `LibKa0s/Widgets.lua` grew to **1249** at minor 23 (the cascading menus, one pooled frame per depth), still unruled and 251 under the cap; its seam is still the search box, and the ruling is still the lead's. Re-measured 2026-11-06 on `feat/2026-11-06-revendor-libka0s-v1-89` (`SF1-L1` of Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/`, the pixel edges): **seventeen**, nothing over 1500. `LibKa0s/Core.lua` came in at **1080** (945 at minor 15) with minor 16's pixel edges section: **on notice, unruled**, its seam that section (`__PixelSize` through `__PixelBackdrop`, about 130 lines with its notes), and the ruling is the lead's. `LibKa0s/Widgets.lua` is at **1263** at minor 24, still unruled. `LibKa0s/SkinPaintExtras.lua` fell to **1217** at minor 18, the pixel watch having moved to Core, but the minor half of its re-check trigger fires again; the peel on its named seam is a new shipped file and stays the lead's and the owner's call, as at `R5-L3`. `LibKa0s/SkinPaint.lua` is at **1048** at minor 19, which adds no function, so the tenth row's trigger (1050 lines, or a minor that adds a function) does not fire. Then `SF1-L2`: `LibKa0s/Skin.lua` is at **1098** at minor 17 (`RegisterOwner`'s `keepScope`, its minor 11 header note condensed), 2 under its 1100 trigger, which does not fire. Then `SF2-L1` (the three remaining one-UI-unit lines): `LibKa0s/Widgets.lua` is at **1312** at minor 25 (`lib.__pixelLine`), still unruled, 188 under the cap; `LibKa0s/WidgetsDragHandle.lua` is at **1022** at minor 13, under its 1100 trigger, which does not fire; `LibKa0s/WidgetsReorder.lua` (802 at minor 6) stays out of the band. `tests/test_toast.lua` (1302) is in the band too, crossed with Toast minor 4's stack cases on 2026-11-05 and missed by the count above until the v1.90.0 sync-docs pass: **on notice, unruled**, a suite, so a peel is no release, and its seam and trigger are the lead's (the automated-tests record's row since run `20261106-142901`). Still **seventeen**, nothing over 1500. Then `FU-L2` of Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`, the owner's ruling on the four unruled or fired files: **fix**, each peeled below 1000 on its own seam (*The v1.91.0 peels*, below), so the band loses one file per peel. After `LibKa0s/Core.lua`'s: **sixteen**, nothing over 1500. After `LibKa0s/Widgets.lua`'s: **fifteen**, nothing over 1500. After `LibKa0s/SkinPaintExtras.lua`'s: **fourteen**, nothing over 1500. After `tests/test_toast.lua`'s: **thirteen**, nothing over 1500. Re-measured 2026-11-16 at v1.105.0's close (`LK-REL` of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`): **thirteen**, nothing over 1500. Since the v1.91.0 count `LibKa0s/Callout.lua` and `LibKa0s/WaypointArrow.lua` came in (their entries below) and `tests/test_launcher.lua` and `tests/test_debuglog.lua` were in the band until this release's suite peels; `LibKa0s/WidgetsDragHandle.lua` left on its payload peel (989 at minor 14) and `LibKa0s/IconBrowser.lua` came in at 1006 (its entry below). The other band files are at their entries' figures, `LibKa0s/OptionsSkinPicker.lua` 1399, `LibKa0s/Skin.lua` 1121 and `tests/test_media.lua` 1048. Re-measured 2026-11-17 at smoke round 1's re-close (`SR-REL` of the same bundle, after `SR-L1` to `SR-L4` and the kit's frame-hold fix): **fourteen**, nothing over 1500. `tests/test_skin_defs.lua` came in at 1058 (999 -> 1058 with `SR-L4`'s section-header floors; its entry below). Grown under 1000 and out of the band: `LibKa0s/WidgetsDragHandle.lua` 994 and `LibKa0s/Core.lua` 994 (`SR-L2`'s strip and close tooltips), `tests/test_debuglog.lua` 959. No band file moved and no re-check trigger fired: `LibKa0s/OptionsSkinPicker.lua` 1399 and `LibKa0s/IconBrowser.lua` 1006 took `SR-L1`'s anchors at no line cost. Re-measured 2026-11-17 at smoke round 2's `SR2-L1` (same bundle): **thirteen**, nothing over 1500. `tests/test_skin_defs.lua` reached 1183 with the title-bar hover floors, which fired its re-check trigger (the next contrast floor added), and peeled on its named seam the same change: its list-row contrast section moved, unchanged, to `tests/test_skin_row_contrast.lua` (262), leaving it at **980** and out of the band (its entry below). No other band file moved. Then `SR2-L3` (same bundle): still **thirteen**, nothing over 1500. `tests/test_skin_defs.lua` fell to **941** when its CIEDE2000 helper moved, unchanged, to `tests/fixture_de00.lua` (73), shared with the new `tests/test_footer_button_hover.lua` (229); no band file moved. Re-measured 2026-11-17 at smoke round 2's re-close (`SR2-REL`, after `SR2-L2`): still **thirteen**, nothing over 1500. `SR2-L2` moved no band file: `tests/test_skin_defs.lua` 980 -> 983, `tests/test_skin_paint.lua` 864, `tests/test_header_band.lua` 337 and `LibKa0s/SkinDefsOthers.lua` 847, all under 1000. Re-measured 2026-11-17 at the re-close's second pass (`SR2-REL`, after `SR2-L3`): still **thirteen**, nothing over 1500. `SR2-L3` moved no band file: `LibKa0s/SkinDefsOthers.lua` 857, `LibKa0s/SimPanel.lua` 694, `LibKa0s/SimPanelRender.lua` 421, `tests/test_skin_defs.lua` 941, `tests/test_skin.lua` 840, all under 1000. Re-measured 2026-11-17 at the re-close's third pass (`SR2-REL`, after `SR2-L4`): still **thirteen**, nothing over 1500. `SR2-L4` moved no band file: `LibKa0s/SkinDefsOthers.lua` 865, `tests/test_skin_defs.lua` 991, `tests/test_skin_paint.lua` 885, all under 1000. Re-measured 2026-11-17 at the re-close's fourth pass (`SR2-REL`, after `SR2-L5`): still **thirteen**, nothing over 1500. `SR2-L5` moved one band file, `LibKa0s/SkinPaintControls.lua` 1073 to 1092 at minor 18 (its row below; 8 under its 1100 trigger, the minor half fired, the peel the lead's and the owner's call); `LibKa0s/SkinDefs.lua` 553, `LibKa0s/SkinDefsOthers.lua` 893 and `tests/test_footer_button_hover.lua` 327 stay under 1000. Re-measured 2026-11-20 at v1.108.0's automated-test run (`docs/automated-tests/20261120-184818/`, `bandFiles` 13) and 2026-11-21 at the post-merge sync-docs pass: still **thirteen**, nothing over 1500. v1.108.0 grew `LibKa0s/Callout.lua` (1416), `LibKa0s/OptionsCompose.lua` (1217), `LibKa0s/SkinPaintControls.lua` (1114) and `LibKa0s/WaypointArrow.lua` (1273) and left `LibKa0s/SkinPaint.lua` at 1048 (their entries below); `LibKa0s/Options.lua` is at 1280 (its entry below). Then `FU-LK-CALLOUT` of Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`, the owner's ruling **fix** on the three payload files whose triggers had fired (*The v1.109.0 peels*, below): still **thirteen**, nothing over 1500. `LibKa0s/Callout.lua` is at **1113** at minor 6, both its named seams taken, and stays in the band, accepted with a new trigger (its entry below); the two new files, `LibKa0s/CalloutRoute.lua` (282) and `LibKa0s/CalloutSound.lua` (125), are out of it. Then `FU-LK-COMPOSE` (the same bundle): **twelve**, nothing over 1500. `LibKa0s/OptionsCompose.lua` left the band on its named seam, 1217 -> 883 at minor 21, and its entry below is removed; the new `LibKa0s/OptionsComposeMaster.lua` (393) is out of it. Then `FU-LK-PAINTCTL` (the same bundle): **eleven**, nothing over 1500. `LibKa0s/SkinPaintControls.lua` left the band, 1114 -> 920 at minor 20, on its named seam and the tabs section beside it, and its entry below is removed; the new `LibKa0s/SkinPaintNav.lua` (240) is out of it. Re-measured 2026-11-21 at v1.109.0's close (`FU-LK-REL` of the same bundle): still **eleven**, nothing over 1500, every figure below current, no re-check trigger fired by the close: `LibKa0s/OptionsSkinPicker.lua` 1399, `LibKa0s/OptionsIdList.lua` 1339, `LibKa0s/Options.lua` 1280, `LibKa0s/WaypointArrow.lua` 1273, `LibKa0s/OptionsTabs.lua` 1185, `LibKa0s/OptionsWidgets.lua` 1164, `LibKa0s/Skin.lua` 1121, `LibKa0s/Callout.lua` 1113, `LibKa0s/SkinPaint.lua` 1048, `tests/test_media.lua` 1048 and `LibKa0s/IconBrowser.lua` 1006. Re-measured 2026-12-02 on `feat/2026-12-01-revendor-libka0s-v1-124`, at the v1.124.0 tag's tree (`SD124-LK` of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`; the same fourteen as `docs/automated-tests/20261201-093231/`'s `bandFiles`): **fourteen**, nothing over 1500. Three came in since v1.109.0's close, each recorded in `docs/automated-tests/RESULTS.md` with its seam and trigger and entered below: `LibKa0s/ForeverDB.lua` (1050), `LibKa0s/Sim.lua` (1039) and `tests/test_verdict_kernel.lua` (1092). Four moved: `LibKa0s/IconBrowser.lua` 1006 -> 1205 at minor 3 (LibKa0s#123's `IB.Lease`, `IB.Resolve` and `fileIdOnly`, then `REL-01`'s CCN splits), which **fires its re-check trigger on both halves** (1100 lines, and the next IconBrowser minor); `tests/test_media.lua` 1048 -> 1117 (`R4-LK-01`'s `dash` icon cases), which **fires its 1100-line trigger**; `LibKa0s/Options.lua` 1280 -> 1283 at minor 39 (one attach line and its two header lines, no member added, so its trigger does not fire); and `LibKa0s/OptionsTabs.lua` 1185 -> 1187 at minor 18 (the banner's fourth act, no member added, so its trigger does not fire). The two fired triggers are a peel or a re-ruling, which is the lead's and, for the payload file, the owner's call; this pass records them and rules nothing. The other band files are at their figures above. Re-measured 2026-12-02 at v1.124.1 (Ka0sAddonsCommonTasks `docs/2026-12-02-LIBKA0S_V1_124_1_HOTFIX/`): still **fourteen**, nothing over 1500. `LibKa0s/Callout.lua` is at **1119** at minor 7 (its `finite` reader asks `issecretvalue` first; no function added, so its trigger does not fire); no other band file moved.
Largest first:

- `LibKa0s/OptionsWidgets.lua` (1164 at minor 46, measured 2026-11-14, the slider box guard (Skill Master round 9, L0), no member or maker added; 1116 at minor 44, measured 2026-11-01, the landing row's recolor, no member or maker added; 1091 at minor 43, measured 2026-11-01, `O.LabelFont`, one instance member and no maker; 1080 at minor 42, measured 2026-11-01, the tooltip body's color, no maker added; 1077 at minor 41, measured 2026-11-01, `dropdownType`, a local of the dropdown maker, no maker added; 1073 at minor 40, measured 2026-10-31, the `note` dispatch of LibKa0s#59, whose maker is in `LibKa0s/OptionsFlow.lua` (427), so no maker is added here; 1066 at minor 39: 1375 -> 1066 when the flow engine peeled to `LibKa0s/OptionsFlow.lua` (360), and the v1.84.0 list above records it; 1375 at minor 38, whose picker fallback added no maker; 1422 new to the band: it came down from the census's 3852 when the id surface left it), ruled below. Still in the band by 116 lines; the seam left is the choice grid.
- `LibKa0s/OptionsTabs.lua` (1187 at minor 18, measured 2026-12-02 at `SD124-LK`, Loot History feedback round 2's F32 (the banner's `MAX_BANNER_ACTS` three -> four), no member added; 1185 at minor 17, measured 2026-11-07, `WFP-LK-08`: 1295 -> 1185 when the header block and the secondary strip, `O.PageHeader` and `O.SubTabStrip`, peeled on the seam this row named to `LibKa0s/OptionsHeader.lua` (166), unchanged and with no member added or removed, which clears the 1300 trigger the `clients` gate's minor 16 had brought to 5 lines under it; the seam now is the tab paint; 1295 at minor 16, measured 2026-11-07, the `clients` gate's one tab-spec call, no member added; 1293 at minor 15, measured 2026-11-01, the tab paint names its glows, no member added and 7 lines under its 1300 trigger; 1291 at minor 14, measured 2026-11-01, the tab tooltip body's color, no member added and 9 lines under its 1300 trigger; 1289 at minor 13, measured 2026-10-31, `O.PageBanner`'s `acts` of LibKa0s#59, no member added and 11 lines under its 1300 trigger; 1169 at minor 12: 1382 -> 1169 when the tabbed page peeled to `LibKa0s/OptionsTabbed.lua` (253), the v1.84.0 list above; 1382 at minor 11, two comment lines of `LK-06c`, measured 2026-10-30; 1380 at minor 10's thin skin calls and their three file-local helpers (`LK-07` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), measured 2026-10-25, no member added and under its 1400 re-check trigger; 1350 at minor 9, which dropped the `O.__releaseChrome` export and added
  its header note, LibKa0s#45, measured 2026-10-22; 1349 with minor 8's three `RenderTabbedSchema` opts, AbsorbTracker#32,
  measured 2026-10-01, no member added and under its 1400 re-check trigger; 1294 at v1.65.0; 1293 after the sweep moved its combat half to
  `LibKa0s/OptionsCombat.lua`; 1493 with `SR-LK-01`'s rail inset, 1489 before it; 973 at v1.39.0's
  peel, and minor 22's combat lock, minor 23's dispatcher, `LK-27`'s page-chrome fix and `LK-28`'s
  `RenderTabbedSchema` took it the rest of the way), peeled then accepted, below.
- `LibKa0s/Options.lua` (1283 at minor 39, measured 2026-12-02 at `SD124-LK`, LibKa0s#123's one guarded `__AttachIconChooser` line in `attachHalves` and its two header lines, no member added: `O.IconChooser` and its lease members are `LibKa0s/OptionsIconChooser.lua`'s; 1280 at minor 38, measured 2026-11-21 at the v1.108.0 sync-docs pass: `WFP-LK-06`'s client gate on the two bulk resets (`lib.__GateClients` around `d.rowsForPage` and `d.allRows`) and its two-line note, of 2026-11-07, which this entry did not record, no member added; 1278 at minor 37, measured 2026-11-01, `__PatchLSM30Border` deleted, one member removed; 1286 at minor 36, measured 2026-11-01, that member retired to a no-op, no member added; 1340 at minor 35's two note and refresher lines and their header note, LibKa0s#59, measured 2026-10-31, no member added; 1335 with minor 34's one guarded `__AttachSkinPicker` line in `attachHalves` and its two header lines (`PK-01` of Ka0sAddonsCommonTasks `docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER/`), measured 2026-10-28, no member added, the picker's members in `LibKa0s/OptionsSkinPicker.lua`; 1332 with minor 33's one guarded `__AttachAppearance` line in `attachHalves` and its header lines (`LK-10` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), measured 2026-10-25, no member added, the attach-row exception `OptionsKeybinds.lua` set, and under its 1400 re-check trigger; `LibKa0s/OptionsAppearance.lua`, the new file the members live in, is 627 at minor 3's Font and texture section (re-measured 2026-10-28; 481 at minor 2, 409 at minor 1), out of the band; 1329 with minor 32's one `__AttachSkinAce` line in `attachHalves` (`LK-08` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), measured 2026-10-25, no member added and under its 1400 re-check trigger; 1325 with minor 31's two thin skin calls and the `addonName` docblock's skin-owner sentence (`LK-07` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), measured 2026-10-25, no member added and under its 1400 re-check trigger; 1320 with minor 30's guarded `OptionsKeybinds.lua` attach and the attach chain moved into a local `attachHalves` inside `lib:New` (the v1.77.0 release run measured `lib.New` at CCN 16), measured 2026-10-24, no member added and under its 1400 re-check trigger; 1316 before that split; 1288 with minor 28's `addonName` docblock, LibKa0s#42, measured 2026-10-02; 1282 with v1.65.0's combat-refusal lines and their one private member, `O.__combatRefused`, which fires the re-check trigger below and is re-ruled there; 1261 after the sweep moved its page registry to
  `LibKa0s/OptionsRegistry.lua`; 1462 before; 1312 at v1.40.0, 1460 at v1.46.0 with minor 22's
  combat lock, and `LK-24` to `LK-26` moved the font preload out and the park in), peeled then
  accepted, below.
- `LibKa0s/OptionsIdList.lua` (1339 at minor 9, measured 2026-11-03, `R5-L5`'s cropped and edged entry icon (`entryIconEdge`, `entryIconBack`) and its header note, no member added and 11 lines under its 1350 re-check trigger; 1304 at minor 8, measured 2026-11-01, the X's Ka0s icon, no member added and under its 1350 re-check trigger; 1290 with `LK-06d`'s tooltip lines and `LK-06c`'s shared id gray (Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`), measured 2026-10-30, under its 1350 re-check trigger; 1268 with minor 6's skinned help tints (`LK-07` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), measured 2026-10-25, under its 1350 re-check trigger; 1251 at v1.75.0's minor 5, the #57 help-mark comment, measured
  2026-10-22, under its 1350 re-check trigger; 1247 at v1.71.0's minor 4, measured 2026-10-07; 1246 with minor 3's loaded-addon check on `addonName`, LibKa0s#42, measured 2026-10-02;
  1197 at v1.65.0; 1193 new: the id peel), ruled below.
- `LibKa0s/OptionsSkinPicker.lua` (1399 at minor 12, measured 2026-11-16 at v1.105.0's close (`LK-REL` of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`), `buildMarks` split out of `buildChrome` to bring it from CCN 19 to the cap, held there by condensing its minor 10 and 11 header notes by three lines, no member added, 1 under its 1400 trigger; 1398 at minor 12, measured 2026-11-16, LibKa0s#86's gear moved into the header through Widgets' `HeaderButtons`; 1399 at minor 12, measured 2026-11-16, LibKa0s#92's toolbar tips attached below their control through LibKa0s-Tooltip-1.0 and their header note, no member added, 1 under its 1400 trigger, so the next change that adds a line peels first; 1396 at minor 12, measured 2026-11-16: 1493 -> 1396 when the queue's section (`queue` through `dropWaiting`, with `lib.__pickerSettle`, `lib.__pickerRebase` and `O.SkinPicker`'s routing as `admit`) and its two header notes peeled to `LibKa0s/OptionsSkinPickerQueue.lua` (170), read through `lib.__pickerQueueKit`, the peel of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, no member added; 1493 at minor 11, measured 2026-11-04 at v1.85.0's `R6-REL` re-cut, `paintEye` split into `eyeTip` to bring it from CCN 18 to the cap, 7 lines under the cap, and taken without the peel, which stays the lead's and the owner's call; 1490 at minor 11, measured 2026-11-04, `R6-L1`'s preview contract (`spec.preview`, THE PREVIEW), its notes and the review's live tooltip on an eye click, no member added: **its 1400 re-check trigger fired**, 10 lines under the cap. The peel on the named seam, the queue, is a new shipped file and a line in every host's pinned load list, so it is left to the lead and the owner, as `R4-L4`'s and `R5-L3`'s fired triggers were, on the round's call to peel only where the cap requires it; 1372 at minor 10, measured 2026-11-03, `R5-L4`'s outside-press close of the open list and its notes, no member added, 28 lines under its 1400 trigger; 1313 at minor 10, measured 2026-11-03, `R5-L3`'s header on the band and its header note, no member added; 1267 at minor 7, measured 2026-11-01, the reset and arrow marks, no member added; 1264 at minor 6, measured 2026-11-01, the tooltip's `gtip.title`, no member added; 1256 at minor 5, measured 2026-10-31: 1455 -> 1256 when the rows' section and its header notes peeled to `LibKa0s/OptionsSkinPickerRows.lua` (268); 1359, new to the band, measured 2026-10-31 at minor 4, the picker-rows addendum of Ka0sAddonsCommonTasks `docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`) -- **accepted.** Still in the band, because about 140 of its lines are header notes. The queue is peeled (2026-11-16); the seam left is the instance verbs at the attach's foot (`pickerTarget` through `O.SkinVerb`), to a file of its own with its own minor, paired on the shell. **Re-check trigger: 1400 lines.**
- `LibKa0s/Skin.lua` (1121 at minor 18, re-measured 2026-11-16 at v1.105.0's close and unchanged by it: **its 1100 trigger had already fired** on `master` before this release (minor 18's per-client default skin, `W1-LK-01` of 2026-11-08, which this entry did not record), and the peel on its named seam is a new shipped file, so it stays the lead's and the owner's call; 1098 at minor 17, measured 2026-11-06, `SF1-L2`'s `keepScope`, its minor 11 header note condensed, 2 under its 1100 trigger; 1096 at minor 16, measured 2026-11-03, `R5-L3`'s two VOCAB names and its header note, the minors 12 to 14 notes condensed, 4 under its 1100 trigger; 1097 at minor 15, measured 2026-11-02, `R3-L7`'s `fontKey` and its header note, minor not yet shipped, 3 under its 1100 trigger; 1090 at minor 15, measured 2026-11-01, two VOCAB names, the None deferral and `segKey`, 10 under its 1100 trigger; 1071 at minor 14, measured 2026-11-01, two VOCAB names and `FollowOnce`, 29 under its 1100 trigger; 1053 at minor 13, measured 2026-11-01, four VOCAB names and the header note; 1047 at minor 12, measured 2026-11-01, two VOCAB names; 1045 at minor 11, measured 2026-10-31: 1232 -> 1045 when the owner-token block peeled to `LibKa0s/SkinOwnerTokens.lua`) — **tracked in the tenth row since v1.85.0's re-cut, accepted until then.** The engine is one piece of state with one cache discipline. The seam left is the frame registry and the repaint, to a secondary file of its own, paired on the Skin shell. **Re-check trigger: 1100 lines.**
- `LibKa0s/SkinPaint.lua` (1048 at minor 20, measured 2026-11-20 at v1.108.0's close (`SD-LK-REL`), `S.Shell`'s fade, edge and bands for a window whose edge is not kept moved into the existing `shellBody` to bring `Shell` from CCN 18 to 15, no function added and no line, so the trigger does not fire; 1048 at minor 20, measured 2026-11-20 on `feat/2026-11-20-libka0s-94-97-99-100`, `SD-LK-97.16`'s `keepEdge` / `noBands` branch in `S.Shell` with its minors 4 to 8 header notes condensed by as many lines, no function added, so the trigger (1050 lines, or a minor that adds a function) does not fire; 1048 at minor 19, measured 2026-11-06, `SF1-L1`'s `P.pxEdge` in `P.box`, no function added, so the tenth row's trigger does not fire; 1045 at minor 18, measured 2026-11-03, `R5-L3`'s one call laying `S.Band`'s holder in `S.Shell`, no function added; 1042 at minor 18, measured 2026-11-03, `R5-L2`'s band sublevel over a backdrop's fill and a bare call keeping its opts, its minors 14 to 16 header notes condensed, no function added, so the tenth row's trigger does not fire; 1032 at minor 17, measured 2026-11-02, `R3-L3`'s texcoord restore in `restoreSaved`, no function added and the minor not yet shipped; 1028 at minor 17, measured 2026-11-02, `R3-DR-1L`'s face hold in `P.font` and `P.unfont` and its header note, no function added and the minor not yet shipped, so the tenth row's trigger does not fire; 1023 at minor 17, measured 2026-11-01, `regionBox`'s `noBg` and the header note, no function added, so the tenth row's trigger does not fire; 1018 at minor 16, measured 2026-11-01, `P.unpaint`'s loops hoisted to bring it under CCN 15, no member added; 1010 at minor 15, measured 2026-11-01, `P.unpaint` gives the step buttons back; 1007 at minor 14, measured 2026-11-01, `opts.glow` given back in `P.unpaint`; 1002, new to the band, measured 2026-10-30: 979 → 1002 with minor 13's mono-role
  outline (`LK-03`) and `P.color` (`LK-14`) of Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`) —
  **accepted.** Two lines over the band's floor, and about seventy of its lines are the minor-by-minor header notes
  the Skin document already records. The seam is the window block (the table `Shell` hands `Core.ApplySkin`, the
  inner rule and the edge holder), to `LibKa0s/SkinPaintExtras.lua` as Panel and Inset went at minor 11.
  **Re-check trigger: 1050 lines, or the next SkinPaint minor.**
- `tests/test_media.lua` (1117, measured 2026-12-02 at `SD124-LK`: 1048 -> 1117 with `R4-LK-01`'s `dash` icon cases of 2026-11-26, which this entry did not record, and **that change fired the 1100-line trigger**; the peel or a re-ruling is the lead's; 1048, re-measured 2026-11-16 at v1.105.0's close and unchanged by it: 1010 -> 1048 with `L2`'s Bebas Neue and Russo One cases of 2026-11-13, which this entry did not record, and **that change added two faces to `FONTS`, so its trigger fired then**; a suite, so the peel is no release and is left to the lead; 1010, measured 2026-11-02 at v1.85.0's `R3-REL` re-cut, new to the band: 990 -> 1010 with `R3-L6`'s Ubuntu license and inventory cases and `R3-L7`'s retirement cases of Ka0sAddonsCommonTasks `docs/2026-11-02-SMOKE_ROUND3/`) -- **accepted.** A suite, not payload, so a peel is no release. The seam is the font inventory and license section (the OFL, variable-cut, other-terms and minor 11 face tables from about line 552), to a suite of its own beside it. **Re-check trigger: 1100 lines, or the next face added to `FONTS`.**
- `LibKa0s/Callout.lua` (1113 at minor 6, measured 2026-11-21 on `feat/2026-11-21-sync-followups`, `FU-LK-CALLOUT` of Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`, the owner's ruling **fix**: 1416 -> 1113 when both seams this entry named peeled, unchanged, the write route with the setting verbs that are its only callers to `LibKa0s/CalloutRoute.lua` (282) and the sound section to `LibKa0s/CalloutSound.lua` (125), no member added or removed (*The v1.109.0 peels*, below); 1416 at minor 5, measured 2026-11-20 on `feat/2026-11-20-libka0s-94-97-99-100`, Batch C's review fixes (`MoveToSkin`, the one-time move that stores the Skin font as itself, and its notes), 84 under the 1500 cap, still unpeeled: **the lead owes an explicit ruling on the peel before the next change to this file**; 1403 at minor 5, measured 2026-11-20 on the same branch, `SD-LK-97` Batch C's skin-following look (the meaning and number colors, the face through the facade's HudFont, the outline's "@skin", `FollowKeys`, the `OnLooksChanged` repaint) and its header notes, minor 5 extended unreleased: **past the ~1300 split point** with no peel taken, 97 under the 1500 cap, so the peel is owed before the next change to this file and the ruling is the lead's; 1299 at minor 5, measured 2026-11-20, `SD-LK-100`'s `hostMark` (the descriptor's `onClose` and `onSettings` to the drag strip, LibKa0s#100) and its header notes, 1 under the ~1300 split point, so the next change to this file takes the peel first; 1283 at minor 4, measured 2026-11-14 on `feat/2026-11-14-callout-defaults`, plan row L17's new defaults and their header note, no function added, 17 under the ~1300 split point; 1277 at minor 3, measured 2026-11-14 on `feat/2026-11-14-callout-layout`, in the band since minor 2: 977 at minor 1 -> 1121 with plan row L11's write route, the host's seam and the leaf keys, and its header note, -> 1145 with the branch review's whole-table split and color reader, -> 1235 with plan row L15's glow settings, color resolver, legacy map and `MigrateGlow`, -> 1260 with plan row L16's six pack rows and `Set`'s old glow choice, -> 1277 with the branch review's `keepLegacyLook` (a `glow` write keeps a stored choice's look), kept under the ~1300 split point with no peel) — **accepted** (ruled 2026-11-21 with the peel). Both named seams are taken and the file stays in the band, because what is left is one piece: the settings reader, the font, the glow, the animations, the frame, the clock, the entries, the countdown and the instance, every section reading the others' locals, and about 100 of its lines are the minor-by-minor header notes the Callout document already records. The seam left is the animations section (`ANIM_STEPS` through `stopAnims`, about 70 lines), to a secondary paired on the Callout shell as `CalloutSound.lua` is. **Re-check trigger: 1250 lines, or the next Callout minor that adds a function.**
- `LibKa0s/WaypointArrow.lua` (1273 at minor 3, measured 2026-11-20 at v1.108.0's close (`SD-LK-REL`), `textColor`'s plain-number read split to `plainRGBA` to bring it from CCN 20 to 12, the file 27 under 1300; 1268 at minor 3, measured 2026-11-20 on `feat/2026-11-20-libka0s-94-97-99-100`, `SD-LK-97` Batch C's `fontColorFromSkin` and `fontShadowFromSkin` (97.13, 97.14) and the companion path rule, no function added: **the re-check trigger fired** (the next WaypointArrow minor), the file still 32 under 1300, the ruling the lead's; 1253 at minor 2, measured 2026-11-14 at v1.101.0, new to the band: 778 at minor 1 -> 1204 with Skill Master round 9's L1 to L4, then 1253 with the review's fixes: the units the art is measured in, the Text block's layout and font, the position settings and their write route, and the right-click menu, each with its header notes) — **on notice, unruled.** The seam is the right-click menu section (`word` through `lib.__mouseUp`, about 150 lines), or the text's font section (`skinFacade` through `applyFont`), to a secondary paired on the WaypointArrow shell as `WaypointArrowSettings.lua` is; a peel is a new shipped file, a third number on the version key, and so a release, and the ruling is the lead's. **Re-check trigger: 1300 lines, or the next WaypointArrow minor.**
- `tests/test_skin_defs.lua` -- **left the band at `SR2-L1` (2026-11-17)**: 1058 -> 1183 with the title-bar hover floors and the CIEDE2000 helper, firing the trigger below, then 980 when the list-row contrast section peeled to `tests/test_skin_row_contrast.lua` (262), the seam named here. The entry as it stood: (1058, measured 2026-11-17 at smoke round 1's re-close (`SR-REL` of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`), new to the band: 999 -> 1058 with `SR-L4`'s section-header band floors, `bandStops` and their header note) -- **accepted.** A suite, not payload, so a peel is no release. The seam is the list-row contrast section (`apart` and `lstar` through the band floors, from about line 691: LibKa0s#82 and #84's stripe, hover and selection floors and `SR-L4`'s band), to a suite of its own beside it. **Re-check trigger: 1100 lines, or the next contrast floor added to it.**
- `LibKa0s/IconBrowser.lua` (1205 at minor 3, measured 2026-12-02 at `SD124-LK`: 1006 -> 1199 with LibKa0s#123's `IB.Lease`, `IB.Resolve` and `fileIdOnly` (v1.123.0), then 1205 with `REL-01`'s CCN splits, which this entry did not record; **both halves of its re-check trigger have fired** (1100 lines, the next IconBrowser minor), and the peel on its named seam is a new shipped file, so it stays the lead's and the owner's call; 1006 at minor 2, measured 2026-11-16 at v1.105.0's close (`LK-REL` of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`), new to the band: 958 at minor 1 -> 1006 with LibKa0s#92's cell tooltips placed through LibKa0s-Tooltip-1.0 (`placeTip`, the tooltips section) and their header note, no member added) — **on notice, unruled.** The seam is the build half (`buildToolbar` through `buildHint`, about 140 lines), to a secondary paired on the IconBrowser shell as `IconBrowserWindow.lua` is; a peel is a new shipped file, a fourth number on the version key, and so a release, and the ruling is the lead's. **Re-check trigger: 1100 lines, or the next IconBrowser minor.**
- `LibKa0s/ForeverDB.lua` (1120 at minor 5, measured 2026-12-04 on `feat/2026-12-04-tradecraft-libs`, Task 0a of the Ka0s TradeCraft plan: the Full-aware row readers (`fullLoaded`, `sourceRow`, `vendorEntry`), `priceFrom`, `vendorsFor` and their header and doc lines, 80 under the 1200-line half; **the minor half of its re-check trigger fires** (the next ForeverDB minor), and the peel on its named seam is a new shipped file, so it stays the lead's and the owner's call, as `IconBrowser.lua`'s and `Skin.lua`'s fired triggers did; 1050 at minor 4, measured 2026-12-02 at `SD124-LK`, new to the band at minor 4: 687 -> 1050 with `ISR3-LK-01`'s world-to-map section (`UMAA_BOUNDS` through `worldSpots`, about 230 lines with its notes) and the ForeverDB_Full section, Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_ROUND3/`) — **on notice, unruled**, as `docs/automated-tests/RESULTS.md` records it. The seam is the world-to-map section, to a secondary paired on the ForeverDB shell; a peel is a new shipped file and so a release, and the ruling is the lead's. **Re-check trigger: 1200 lines, or the next ForeverDB minor.**
- `LibKa0s/Sim.lua` (1039 at minor 6, measured 2026-12-02 at `SD124-LK`, new to the band at minor 6: 973 -> 1039 with `L4`'s `Sim:Cover` and its header note, LibKa0s#111) — **on notice, unruled**, as `docs/automated-tests/RESULTS.md` records it. The seam is the sample people section (`lib.SAMPLE` through `lib.SampleCrowd`, about 230 lines), to a secondary paired on the Sim shell; a peel is a new shipped file and so a release, and the ruling is the lead's. **Re-check trigger: 1100 lines, or the next Sim minor.**
- `tests/test_verdict_kernel.lua` (1092, measured 2026-12-02 at `SD124-LK`, new to the band at `IS-B1` (DropWatcher#19): Drop Watcher's kernel suites, ported whole) — **accepted**, as `docs/automated-tests/RESULTS.md` records it: case count, not tangle, and a suite, so a peel is no release. The seam is the WoW Forever list section (from line 1014), to a suite of its own beside `tests/test_verdict_offspec.lua`. **Re-check trigger: 1250 lines.**
- `tests/test_feed_style.lua` (1213, measured 2026-12-03 on `feat/2026-12-03-lh-toast-feedback-43`, new to the band: 934 -> 1213 with Loot History #43's corner count, icon look and bar opacity cases, Feed minors 6 and 7, v1.125.0) — **on notice, unruled**: case count, not tangle, and a suite, so a peel is no release. The seam is the #43 cases (`countEdge` through `barAlpha`), to a suite of their own beside it. **Re-check trigger: 1300 lines, or the next Feed minor's cases.**

**The v1.109.0 peels, 2026-11-21.** Each file below peeled on the seam its census entry named, as a pure move with no logic edited (the owner's ruling **fix**, Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`), and the census above records its figure:

- `LibKa0s/Callout.lua` 1416 → 1113 at minor 6 (`FU-LK-CALLOUT`), in two moves, because the write route alone would have left it at about 1300: the write-route section (`prefixOf` through `write`) with the setting verbs that are its only callers (`Get`, `Set` and its legacy-glow pair, `GetColor`, `SetColor`, `ResetPosition`) and the private readers `CalloutSettings.lua` takes (`__validFor` through `__known`) to `LibKa0s/CalloutRoute.lua` (282), `ROUTE_MINOR` 1, and the sound section (`soundsBase` through `sound`) with `TtsVoices` to `LibKa0s/CalloutSound.lua` (125), `SOUND_MINOR` 1. Both load after `Callout.lua`, are paired on the Callout shell, read the shell's locals through `lib.__calloutKit`, and hand back `lib.__write` and `lib.__sound`, which the shell reads at call time. It stays in the band, accepted, above.
- `LibKa0s/OptionsCompose.lua` 1217 → 883 at minor 21 (`FU-LK-COMPOSE`), the Master controls block (the Lock frame and Sim mode words, `withNote`, `emitNoted`, THE SIM ROW's `simHooks`, `emitSim` and `armSimShow`, `masterTail`, `masterRows`, `masterButtons` and `O.MasterControls`) to `LibKa0s/OptionsComposeMaster.lua` (393), `MASTER_MINOR` 1, loaded after `OptionsCompose.lua`, paired on the Options shell, handed the composer's shared locals as `lib.__composeKit`, and attached by `lib.__AttachComposeMaster`, which `lib.__AttachCompose` calls last so `Options.lua`'s attach list does not move. Its *accepted* entry in the list above, whose 1150-line trigger had fired at minor 20, is removed: the file is out of the band.
- `LibKa0s/SkinPaintControls.lua` 1114 → 920 at minor 20 (`FU-LK-PAINTCTL`), in one move of two sections, because the seam its entry named left it at about 1020, in the band: the navigation, drawer and list-row section (`S.NavItem`, `S.Drawer`, `S.ListRow`, the named seam) and the tabs section (`S.Tab`, `S.SetTabSelection` and their helpers) to `LibKa0s/SkinPaintNav.lua` (240), `PAINTNAV_MINOR` 1, loaded after `SkinPaintControls.lua`, paired on the Skin shell, painting with SkinPaint.lua's helpers and handed `labelOf` as `lib.__controlsKit`. Its *accepted* entry in the list above, whose 1100-line trigger had fired at minor 19, is removed: the file is out of the band.

**The v1.105.0 payload peel, 2026-11-16.** `LibKa0s/WidgetsDragHandle.lua` 1022 → 910 at minor 14, its tooltip half (`dhEntry` through `dhHideTooltip`: the descriptor's bands, the owner, the `tooltipPlace` hook) to `LibKa0s/WidgetsDragHandleTip.lua` (158 at minor 1), read through `lib.__dragTipKit` at hover time and paired on the Widgets shell, on the seam its census entry named and as a pure move (LibKa0s#92's run, Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, ahead of LibKa0s#92's rewrite of that half). It leaves the band. LibKa0s#86's opt-in settings mark (`dhBuildSettings`, the same minor) then took it to 989, 11 under the band's floor. Minor 15 (`AF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/`: the marks' order, pitch and tints, the settings mark standard, LibKa0s#96) took it to 998, 2 under the floor; the next addition peels its marks (`dhMarkFrame` through `dhBuildHelp`) to a file of their own first. Minor 16 (`SD-LK-97.5` and `SD-LK-97.1` of LibKa0s#97 Batch D, 2026-11-20: a host's `spec.edge` re-called on a repaint, and the owner check) held it at 998 by condensing the file's opening minor-by-minor summary, which its notes above `DRAG_MINOR` repeat; the peel is still owed at the next addition, and the ruling on whether a condense counts as one is the lead's. The same batch held `LibKa0s/Widgets.lua` at 993 (the owner check, against its minors 18 to 30 notes condensed) and `LibKa0s/Core.lua` at 998 (`ApplySkin`'s `skinBands`, against its minors 12 to 18 notes), each under the band's floor.

**The v1.105.0 suite peels, 2026-11-16.** `tests/test_launcher.lua` 1235 → 963, past its 1200 trigger, as a pure move on the seam its census entry named (the suite peel of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`): the *the tooltip follows the skin* and *Open skin selector* sections to `tests/test_launcher_skin.lua` (194), and the bench the two share (the two broker fakes, `withoutLibs`, `nextName`, `fixture`, `said` and the menu mock with `rightClick`) to `tests/fixture_launcher.lua` (126), built once per process and kept on the LibDataBroker fake so both suites share its registries, its name counter and its menu mock. A suite, so no release; its *accepted* entry closes. The total stays at 4665 cases. Then `tests/test_debuglog.lua` 1002 → 939, on the seam its census entry named (the same bundle's second suite peel), ahead of the console cases its *next console case* trigger would have fired on: the *close-button factory across a Core upgrade* section (its notes, the loader and mock locals, `CORE_SRC`, `coreCopy`, `loadSkewed` and their two cases) to `tests/test_debuglog_coreskew.lua` (72), run directly after it. A suite, so no release; its *accepted* entry closes. The total stays at 4665 cases.

**The v1.91.0 peels, 2026-11-06.** Each file below left the band on its own seam, as a pure move with no logic edited (`FU-L2` of Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`), and the census above records its exit:

- `LibKa0s/Core.lua` 1080 → 949 at minor 17, the pixel edges section (`__PixelSize` through `__PixelBackdrop`, with `__RefreshPixelBackdrops` and the three state tables) to `LibKa0s/CorePixel.lua` (162), `PIXEL_MINOR` 1, loaded after `Core.lua` and paired on the Core shell, the first secondary file of `LibKa0s-Core-1.0`. Its *on notice, unruled* entry closes.
- `LibKa0s/Widgets.lua` 1312 → 559 at minor 26, the dropdown and the shared menu it drops (`MENU_PAL` through `lib.CloseMenu`: the cascade, its rows, `lib.Dropdown` and `lib.ContextMenu`, with the three menu art rungs and the row heights) to `LibKa0s/WidgetsDropdown.lua` (805), `DROPDOWN_MINOR` 1, loaded after `Widgets.lua`, paired on the Widgets shell with its `NEEDS_CORE = 1` floor, and handed the four locals the two share as `lib.__dropdownKit`. The search box, the census's earlier seam, stays: alone it would have left the file in the band. Its *still unruled* entry closes.
- `LibKa0s/SkinPaintExtras.lua` 1217 → 922 at minor 19, in two moves, because the seam its entry named left it at 1058, in the band: AceConfigDialog's confirmation box (`__AceConfirmArm` and the section around it, the named seam) to `LibKa0s/SkinAceConfirm.lua` (189), `CONFIRM_MINOR` 1, and the HUD's two shared looks (`S.BarGloss`, `S.HudFont` and their font-object registry) to `LibKa0s/SkinPaintHud.lua` (169), `HUD_MINOR` 1. Both load after `SkinPaintExtras.lua`, paired on the Skin shell, and attach only beside `SkinPaint.lua`'s helpers, as the extras do. Its *accepted* entry in the list above, whose 1100-line and next-minor trigger had fired since minor 17, is removed: the file is out of the band.
- `tests/test_toast.lua` 1302 → 760, the stack cases (Toast minor 4, *the stack*) to `tests/test_toast_stack.lua` (495), and the bench the two share (`instrument`, `env`, `newToast`, `lastTimer`, `live`) to `tests/fixture_toast.lua` (89), which loads through the runner's loader. A suite, so no release; its *on notice, unruled* entry closes. The total stays at 4214 cases.

**The v1.84.0 peels, 2026-10-31.** Each file below left the band on the seam its row named, as a pure move (step 1 of Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/M2_LIBRARY_RELEASE.md`), with no logic edited:

- `LibKa0s/Skin.lua` 1232 → 1045 at minor 11, the owner-token block to `LibKa0s/SkinOwnerTokens.lua` (233), `isSchemaName` through `takeTokens`, `__RemapName`, `ownValue`, `withOwnTokens` and `__Remap`, paired on the Skin shell. It stays in the band, below.
- `LibKa0s/SkinDefs.lua` 1104 → 455 at minor 19, the eight other skins to `LibKa0s/SkinDefsOthers.lua` (686), `FOLLOW`, `ICON_EDGE`, `HUD_FACE`, `register` and the eight `register(...)` blocks, paired on the Skin shell.
- `LibKa0s/SimPanel.lua` 1018 → 672 at minor 9, the renderer section to `LibKa0s/SimPanelRender.lua` (400), which loads after the adapter, reads the six locals the two share from `lib.__panelKit` and publishes `lib.__StepPanel`, paired on the Sim shell.
- `LibKa0s/OptionsSkinPicker.lua` 1455 → 1256 at minor 5, the rows' section, `onRow` through `syncControls`, and its header notes to `LibKa0s/OptionsSkinPickerRows.lua` (268), attached by `lib.__AttachSkinPickerRows`. It stays in the band, below.
- `LibKa0s/OptionsIds.lua` 1412 → 806 at minor 6, the module-scope suggestions-while-typing block and the dropdown members to `LibKa0s/OptionsIdSuggest.lua` (676), attached by `lib.__AttachIdSuggest`.
- `LibKa0s/OptionsWidgets.lua` 1375 → 1066 at minor 39, the flow engine (`gridGap`, `startGroup` through `endGroup`, `O.RenderGrid`, the switched sections' wiring, `flowRows`, `O.RenderRows`, `O.RenderSchema` and the untabbed `O.RenderTabbedSchema`) to `LibKa0s/OptionsFlow.lua` (360), attached by `lib.__AttachFlow`. It stays in the band, below.
- `LibKa0s/OptionsTabs.lua` 1382 → 1169 at minor 12, the tabbed page, `O.RenderTabbedSchema` and its helpers, to `LibKa0s/OptionsTabbed.lua` (253), attached by `lib.__AttachTabbed`. It stays in the band, below.
- `testkit/mock_base.lua` 1465 → 679 at kit revision 47, the Ace fakes, CallbackHandler through AceAddon, to `testkit/mock_ace.lua` (810), loaded from its own folder. AceGUI's fake stays behind, inside the builder, because it closes over the tracked frames.

Four suites left the band on 2026-10-31, each on the seam its row named and each move unchanged (`FX-LK-SIZE` of
Ka0sAddonsCommonTasks `docs/2026-10-31-FINDINGS_REMEDIATION/`). `tests/test_sim_panel.lua` went 1056 → 683, the *frame, the
picker and the controls* section to `tests/test_sim_panel_controls.lua` (292), its bench to `tests/fixture_sim_panel.lua`.
`tests/test_options_skin_picker.lua` went 1129 → 864, the *one window across addons* section to
`tests/test_options_skin_picker_shared.lua` (256). `tests/test_options_compose.lua` went 1012 → 726, the record-backed arm to
`tests/test_options_compose_arm.lua` (295). `tests/test_options_appearance.lua` went 1266 → 648, its minor-4 sections to
`tests/test_options_appearance_overrides.lua` (505), named for what they cover rather than the watch list's `_v4`, with the
bench in the new `tests/fixture_appearance.lua`. `tests/test_options_skin_picker_rows.lua` (843) stays out of the band.

`LibKa0s/Perf.lua` left the band on 2026-10-01, 1307 → 975, closing issue
[#7](https://github.com/tusharsaxena/LibKa0s/issues/7) in two peels at minor 14. The first moved the
command surface, unchanged, to `LibKa0s/PerfCommands.lua` (230): 1319 → 1170, then 22 lines for #12's
zero-count ancestors, 100 for #1's budgets and 15 for `GI-LK-11`'s `P.Context` reader table took it
back to 1307. The second (`GI-LK-07R`, the addendum's A2) moved the issue's own seam, the capture,
unchanged, to `LibKa0s/PerfSampler.lua` (418): the Shape B brackets and their free list, the
measurement windows and the FPS sampler, `P.Start` through `P.Cancel`, and `P.Suspend` / `P.Resume`,
paired on the probe's minor like the other two. The open depth went with the brackets, so the window
edges reset it in their own file and `P.Reset` zeroes it through the function the installer hands
back; the FPS arms and the completion pair are read through getters because `P.Reset` replaces
them. What is left is the probe, the record and the report. It is 997 with minor 15's top-level
observation in `Note` (F20 of DropWatcher's 2026-10-14 review), measured 2026-10-14, three under
the trigger. **Re-check trigger: 1000 lines**; the report sections (`addFpsLines` through `lib.__budgetOver`, file-level already) are the next seam.
`LibKa0s/Slash.lua` came into the band on 2026-10-01 and left it the same day, 1030 → 877: 999 at
v1.65.0, 1006 with minor 19's resolver (issue #40), 1030 with `GI-LK-11`'s file-level descriptor
helpers. `GI-LK-03R` (the addendum's A2) moved the seam its entry named, the parser block
(`lib.ParseBool` through `lib.ParseValue`, with `enumList` and `allowedText`), unchanged, to
`LibKa0s/SlashParse.lua` (195), a secondary file paired on the shell's minor; the cut
`tests/test_slash_parse.lua` had already made on the suite side. **Re-check trigger: 1000 lines**;
the profile verb (`lib.ProfileNames`, `Sl:ProfileSwitch`, `Sl:CliProfile`) is the next seam.
`LibKa0s/Widgets.lua` left the band on 2026-10-01, 1303 → 655, closing issue #36: `ReorderList`,
the row box and their machinery moved unchanged to `LibKa0s/WidgetsReorder.lua` (680) at Widgets
minor 12, a secondary file paired on the shell's minor as `LibKa0s/WidgetsDragHandle.lua` is. The
dropdown and the copy window stay; the copy window is the next seam if the file grows back.
It has grown back, out of the band: 853 at v1.76.0's minor 14 (the strip's `kind`, measured
2026-10-23), 834 at v1.75.0's minor 13 (measured 2026-10-22), 655 before
`W.SearchBox` (#52), the hoisted `SKIN` table and `W.TestStrip` (#48) with their header notes. The
copy window stayed the next seam, and the re-check trigger was 1000 lines. **It fired at Widgets
minor 16** (`LK-06` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`, the skin owner), which
took the file to 1010, so the copy window peeled before the commit, on that seam, to
`LibKa0s/WidgetsCopyWindow.lua` (293), a sixth Widgets file paired on the shell's minor
(`__copyMinor`), and the file is 758, measured 2026-10-25. The search box is the next seam; the
re-check trigger stays 1000 lines. `LibKa0s/DebugLog.lua` was
999 at v1.75.0's minor 20, re-measured 2026-10-22: the #57 comment correction added no line, so it
stayed one under the band until v1.77.0's minor 21 took it in (1008, measured 2026-10-24, accepted
with the console window as its seam and "1100 lines, or the next DebugLog minor that adds a window
feature" as its trigger). **That trigger fired at DebugLog minor 22** (`LK-09` of
Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`), whose window feature is the skin owner: the
window (`EnsureFrame`, the drag bar and their chrome helpers) peeled first, unchanged, on that seam,
to `LibKa0s/DebugLogWindow.lua` (575), a fourth DebugLog file paired on the shell's minor
(`__windowMinor`), and the owner was added there. `LibKa0s/DebugLog.lua` left the band, 1008 → 663,
measured 2026-10-25. The logging half (`append` through `CopyText`) is the next seam; the re-check
trigger is 1000 lines. `LibKa0s/Perf.lua` was not touched by the same item (still 997): PerfPanel
minor 10's skin owner is painted in `LibKa0s/PerfPanel.lua` (346). Of v1.75.0's new files `tests/test_sim_panel.lua` came into the band first
(1056 at v1.76.0) and left it on 2026-10-31 (above); `LibKa0s/SimPanel.lua`, the largest payload file among them, came
into the band at SimPanel minor 8 (1018, measured 2026-10-30: its tooltip palette, `LK-06d`, and its
skinned labels, owned dropdowns and grip owner, `LK-06b`, of Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`; the renderer section is the seam, to a file of its own,
when the next SimPanel minor grows it); 997
at SimPanel minor 7's skin owner (`LK-09` of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`,
measured 2026-10-25, three under the band: the renderer section is the seam if it grows, to a file
of its own), 956 at SimPanel minor 6's toplevel and popup re-raise (v1.77.0, measured 2026-10-24); 949 after SimPanel
minor 5 with the step-label bound (v1.76.0; 929 before it, 919 after minor 4).
`tests/test_options.lua` left the band on 2026-10-01, 1339 → 988, closing issue #35: the page
registry, its combat-refusing open and the two refresh tiers, 24 of 85 cases, moved unchanged to
`tests/test_options_render.lua` (373), the render/refresh seam the issue named plus the page-registry
section beside it and `RefreshAllPanels`' fan-out case, without which the suite would have sat at
1000, still on the band's edge. `tests/test_schema.lua` left the same day, 1335 → 705, closing
issue #38: the write stage onward (the write seam, defaults, the bulk bracket and the profile
reset's count), 41 of 73 cases, moved unchanged to `tests/test_schema_write.lua` (506), with the
fixture constructors both suites read in `tests/fixture_schema.lua` (179). The reference
degradation stub stays in `tests/test_schema.lua` beside the cases that pin it.

Six left the band in the sweep, each on a seam named below: `testkit/test_prose.lua` 1486 → 750
(issue #39, kit revision 29), `testkit/framework.lua` 1386 → 920 (kit revision 28; 984 at kit
revision 31, with the runner's `--layout-cap-exempt` answer; 994 at kit revision 35, whose
inventory renderer split into helpers, six under the band), and four
suites, `tests/test_widgets.lua` 1493 → 861 (issue #37), `tests/test_slash.lua` 1339 → 848,
`tests/test_options_tabs.lua` 1218 → 954 and `tests/test_options_idsuggest.lua` 1002 → 691. The
three that sat within fifteen lines of the cap, `testkit/test_prose.lua` and, at 1493,
`LibKa0s/OptionsTabs.lua` and `tests/test_widgets.lua`, are among them. They are named so a later
reader can tell the band was looked at rather than missed. Every file in it carries a disposition in
`docs/automated-tests/RESULTS.md` (see *The band's terminal states* below): an issue naming its
seam, or an acceptance with a re-check trigger, which past its shelf life is the
`automated-tests-§4` register row.
v1.32.0's
bulk-bracket cases went to their own suite, `tests/test_options_bulk.lua`, rather than into
`tests/test_options.lua`: they took it to 1544 lines, and they peel on a seam of their own. v1.33.0's
font-preload cases did the same, into `tests/test_options_fontpreload.lua`. **v1.48.0 is the band
paying for itself, twice in one release.** The drag handle written into `LibKa0s/Widgets.lua` took it
to **1540** and its cases appended to `tests/test_widgets.lua` would have taken that file past the
same line from seven under it, so both went to files of their own —
`LibKa0s/WidgetsDragHandle.lua` (507 then, 675 now) and `tests/test_widgets_draghandle.lua` (668
then, 813 now), neither of them in the band. At v1.68.0 that suite would have reached 1123 with
minor 4's placement-hook cases, so they went to `tests/test_widgets_draghandle_place.lua` (241)
and the bench to `tests/fixture_draghandle.lua` (122), the same exit taken again. That is a cut chosen while the seam was still obvious
rather than one sized against a file three releases older than the peel, which is what the two rows
above record going wrong.

**The id peel, 2026-09-26 (the automated-tests sweep), puts three source files into the band, and rules each.**
None was in it before: `LibKa0s/OptionsWidgets.lua` came down from the census, and the other two are
new.

- `LibKa0s/OptionsWidgets.lua` (1422) — **accepted.** The makers, the choice grid, the landing page
  and the flow engine, with the id surface gone. **Re-check trigger: 1450 lines, or the next maker
  added**; the flow engine (`flowRows`, the switched sections) is the seam at either. The switched
  sections took that seam on 2026-10-30 (`LibKa0s/OptionsSwitch.lua`, at the trigger, 1447 -> 1370);
  `flowRows` took the rest on 2026-10-31 (`LibKa0s/OptionsFlow.lua`, 1375 -> 1066).
  **Tracked 2026-10-07** by the `automated-tests-§4` row in `## Documented deviations` above, which
  carries its seam and trigger; this ruling is not renewed here.
- `LibKa0s/OptionsIds.lua` (1358) — **accepted**, then **peeled 2026-10-31** on the seam named here (the v1.84.0 peels, above), and the file is 806, out of the band.
- `LibKa0s/OptionsIdList.lua` (1193) — **accepted.** The list and its entry-line layout, one piece
  of machinery. **Re-check trigger: 1350 lines.**
  **Tracked 2026-10-07** by the `automated-tests-§4` row in `## Documented deviations` above, which
  carries its seam and trigger; this ruling is not renewed here.

The suites the id cases went to are out of the band: `tests/test_options_ids.lua` 724,
`tests/test_options_idlist.lua` 379, `tests/test_options_idlist_layout.lua` 665, and so are the
suites the rest of `tests/test_options_widgets.lua` split into: `tests/test_options_choicegrid.lua`
425, `tests/test_options_flow.lua` 801, `tests/test_options_landing.lua` 340, and the makers left
behind at 717.
`tests/test_options_idsuggest.lua` (1002), whose re-check trigger was "1200 lines, or #32's peel",
now pairs with `LibKa0s/OptionsIds.lua`, the module the peel gave it; it moved no case in that peel.

**The 2026-09-26 sweep's suite split takes four suites out of the band**, each on its
own case seams, every case moved unchanged and 1745 in all before and after:

- `tests/test_widgets.lua` 1493 → 861: the `ReorderList` and row-box cases, 24 of 81, went to
  `tests/test_widgets_reorderlist.lua` (527), with the geometry factory both use in
  `tests/fixture_geom.lua` (154). This is issue #37's split.
- `tests/test_slash.lua` 1339 → 848: `ParseBool` and the parser, 24 of 110, went to
  `tests/test_slash_parse.lua` (225), the seam its watch-list entry named, and the disabled gate, 16,
  to `tests/test_slash_disabled.lua` (298).
- `tests/test_options_tabs.lua` 1218 → 954: the tabbed page's `opts` and the banner's action, 13 of
  54, went to `tests/test_options_tabbed.lua` (291).
- `tests/test_options_idsuggest.lua` 1002 → 691: the dropdown's frames, 11 of 40, went to
  `tests/test_options_idsuggest_frames.lua` (254), with the bench both use in
  `tests/fixture_idsuggest.lua` (112).

None of the seven new files is in the band.

**The band's terminal states, ruled 2026-09-24.** `automated-tests-§4` refuses an "accepted" that
outlives three consecutive release runs and a newly crossed entry with no disposition, and the
2026-09-23 audit (`LK-17d` in `docs/audits/2026-09-23/`) found seven band files in one state or the other. Each now has one
of the two terminal states a band entry may carry, and `docs/automated-tests/RESULTS.md`'s
Disposition cells point here. The 2026-10-07 audit (`LK-17d` in `docs/audits/2026-10-07/`) found the
five *accepted* entries below past that shelf life again; they are now one tracked row in the
register above, and each entry points at it instead of re-arguing its acceptance:

- `tests/test_options.lua` (1339) — issue [#35](https://github.com/tusharsaxena/LibKa0s/issues/35):
  the render/refresh block peels to `tests/test_options_render.lua`. This is the "owed a tracked ID"
  the watch list carried with no ID. **Peeled 2026-10-01**: that block, the page-registry section
  beside it and `RefreshAllPanels`' fan-out case are `tests/test_options_render.lua`, and the file is
  988, out of the band.
- `LibKa0s/Widgets.lua` (1266) — issue [#36](https://github.com/tusharsaxena/LibKa0s/issues/36):
  per-widget files, `ReorderList` first. **Peeled 2026-10-01**: `ReorderList` is
  `LibKa0s/WidgetsReorder.lua`, and the file is 655, out of the band.
- `tests/test_widgets.lua` (1493) — issue [#37](https://github.com/tusharsaxena/LibKa0s/issues/37):
  split by widget family, the `ReorderList` and row-box cases first; its trigger is *any* new case.
  **Split 2026-09-26**: those cases are `tests/test_widgets_reorderlist.lua`, and the
  file is 861, out of the band.
- `tests/test_schema.lua` (1335) — issue [#38](https://github.com/tusharsaxena/LibKa0s/issues/38):
  split by pipeline stage, the write stage onward first. **Split 2026-10-01**: those cases are
  `tests/test_schema_write.lua`, the shared constructors `tests/fixture_schema.lua`, and the file is
  705, out of the band.
- `testkit/test_prose.lua` (1486, still in the band after `LK-01` / `LK-07`) — issue
  [#39](https://github.com/tusharsaxena/LibKa0s/issues/39): the narrowing and coverage machinery
  peels to a kit module of its own at the next kit revision that touches the file.
  **Peeled 2026-09-26** by kit revision 29 (the automated-tests sweep's `ATS-07`): the machinery is
  `testkit/prose_coverage.lua` (404) and the self-tests `testkit/prose_selftests.lua` (426), and
  the file is 750, out of the band.
- `LibKa0s/Options.lua` (1261, measured 2026-09-26 after its peel) — **peeled 2026-09-26, then
  accepted.** Re-ruled *accepted* at 1462 on 2026-09-24 (it had passed the old "re-check at 1350" at
  1476 with nobody re-ruling it; `LK-24` then took the font preload out to
  `LibKa0s/OptionsScroll.lua`, and `LK-25`'s park and `LK-26` came back in), and carried that way past
  `automated-tests-§4`'s shelf life (the 2026-09-26 sweep's `ATS-03`). That ruling read the park as
  combat handling a split would turn into a published-surface change. It is not: the park has one
  caller, `CreateOptionsPanel`, and the page registry around it (the page queue, the main category,
  `RegisterOptionsPage`, `CreateOptionsPanel`, `OpenOptionsPanel`) keeps state nothing else in the
  shell reads and reaches the instance only through members. The sweep moved both, unchanged, to
  `LibKa0s/OptionsRegistry.lua` (263, out of the band) at Options minor 26, attached where the
  members were defined, so no member moves on the instance. What is left is the layout and strings,
  the retired LSM30 member, the lock's predicate, and the instance: the panel factory, the scroll, the
  reset/refresh trio and the combat edges. **Re-check trigger: the next member added to
  `Options.lua`, or 1400 lines**; the reset walk (`runBulk`, `O.RestoreDefaults`,
  `O.RestoreAllDefaults`, about 140 lines, reached only through members and the descriptor) is the
  next seam.
  **Re-ruled 2026-10-01 at v1.65.0: accepted** (1282). The member the trigger caught is the private
  `O.__combatRefused`, the combat lock's refusal line (gap G3), which sits with the instance's
  combat edges that re-arm it rather than in the reset walk, so the seam and the trigger stand as written,
  counted from this release.
  **Tracked 2026-10-07** by the `automated-tests-§4` row in `## Documented deviations` above, which
  carries its seam and trigger; this ruling is not renewed here.
- `LibKa0s/OptionsTabs.lua` (1293, measured 2026-09-26 after its peel) — **peeled 2026-09-26,
  then accepted.** Re-ruled *accepted* at 1493 on 2026-09-24 as "the tabbed page's own machinery
  with no second seam inside it", and carried that way past `automated-tests-§4`'s shelf life (the
  2026-09-26 sweep's `ATS-03` / `ATS-06`). The ruling missed one: the combat lock's page chrome
  (minors 2 and 3 — the event frame, the page-scoped registration, the dispatcher, the cover and its
  level) reads no local of the strip and meets it only through `lib` fields. The sweep moved it,
  unchanged, to `LibKa0s/OptionsCombat.lua` (249, out of the band) at OptionsTabs minor 6. What is
  left is the strip, its art, the banner, the header block, the sub-strip and the tabbed page.
  **Re-check trigger: the next member added to `OptionsTabs.lua`, or 1400 lines**; the tabbed page
  (`O.RenderTabbedSchema` and its helpers, about 165 lines) is the next seam. **Peeled 2026-10-31** (`LibKa0s/OptionsTabbed.lua`, 1382 -> 1169).
  **Tracked 2026-10-07** by the `automated-tests-§4` row in `## Documented deviations` above, which
  carries its seam and trigger; this ruling is not renewed here.

The two re-rule triggers sit above the 1450 the plan wrote for them because both files were
already past 1450 when they were ruled: 1457 and 1489 as measured, not the "about 1416" the plan
projected for `Options.lua`. A trigger that has already fired on the day it is written is no
trigger.

**`testkit/framework.lua` left the band during kit revision 25 and came back at 26.** It was
never named in the band at all until that revision's write-out put it at 1484; the revision's two
fix passes took it to **1571**, which is a breach and not a notice, so the row moved up into the
table rather than staying in this paragraph, and kit revision 26's peel brought it back down. The previous write-out of this band said the figures
around it were re-measured at kit revision 25 and that only `testkit/framework.lua` had moved. That
was wrong on the day: the same revision took `testkit/test_prose.lua` from 335 to 1499, into the
band, and nothing named it. The re-measurement above is the correction.

**`tests/test_slash.lua` (1339 at v1.60.0's `DR-LK-04`) — re-ruled 2026-09-24: accepted**, by the review of `LK-33`. The
v1.56.0 release run (`docs/automated-tests/20260924-040553/`) left its Disposition cell as carried
from v1.34.0, "466 lines clear of the cap … Re-check at 1350", when the file already stood at 1327,
and that bundle's `ANALYSIS.md` says every Disposition cell was "ruled at
this run" and lists the row as *Carried: re-check at 1350*. Both are wrong for this row; the bundle
is frozen, so this paragraph and the row's `RESULTS.md` cell are the correction. The file is a flat
list of independent cases mirroring `LibKa0s/Slash.lua` (866), and the parser block (`ParseBool`
through `ParseValue`) is its peel seam, as `tests/test_slash_parse.lua`. **Re-check trigger: the
next Slash minor that adds parser cases, or 1400 lines**, whichever comes first; at either, the
parser block peels before the append. **Split 2026-09-26**: the parser block is
`tests/test_slash_parse.lua` and the disabled gate `tests/test_slash_disabled.lua`, and the file is
848, out of the band.

## Documentation map

`documentation-§3`'s tier model does not bind a library repo (see the applicability list above), so
there is no `ARCHITECTURE.md` and no Tier 1 set. What the tier model is *for* does still apply here:
a reader must be able to tell a doc that is missing from one that was never meant to exist, and no
page under `docs/` should be reachable only by listing the directory. So this section is the register,
in the place a library keeps its registers — this file.

**Every `.md` under `docs/` appears below.** Frozen and generated directories are named once each and
never enumerated per run: `docs/audits/`, `docs/reviews/`, `docs/automated-tests/`,
`docs/adoption/`, `docs/superpowers/`, `docs/seed-research/`.

| Doc | Covers |
|---|---|
| [`README.md`](README.md) | What each module is, how to install and re-vendor, the repo layout |
| [`docs/api/`](docs/api/) | **The source of truth for every public contract** — one document per shipped version, per major (`Core`, `Tooltip`, `TooltipBlock`, `Env`, `Compat`, `Role`, `Lifecycle`, `Bus`, `Schema`, `Pool`, `Item`, `ForeverDB`, `Recipes`, `Verdict`, `Glow`, `Toast`, `Feed`, `Callout`, `WaypointArrow`, `Charts`, `Media`, `Skin`, `Widgets`, `DebugLog`, `Slash`, `Launcher`, `Options`, `IconBrowser`, `Perf`, `Sim`, and `testkit`), and beside each one a generated `members-<version-key>.json` naming that version's public surface as data. A superseded document is never edited to describe new behavior; a manifest is never hand-edited at all — regenerate with `lua tools/gen-api-members.lua` |
| [`docs/api/CONSUMERS.md`](docs/api/CONSUMERS.md) | The consumer census: for every public export, which hosts call it (file:line), each textual hit classified as call / host duplicate / degradation stub, and a verdict on every zero-consumer export. Stamped with the version it measured; re-run with the tool it names after a release that adds a surface |
| [`docs/releasing.md`](docs/releasing.md) | The two version numbers (repo semver and the load-bearing per-file LibStub minor), the numbered release order, and the re-vendor rule |
| [`docs/validate-seeds.md`](docs/validate-seeds.md) | The seed-validation contract `/dev-copilot:validate-seeds LibKa0s <retail\|forever\|retail-classes\|forever-classes\|forever-recipes>` runs: the kit's client name sets and the payload's client assumptions re-checked against Ketho/BlizzardInterfaceResources (`tools/seeds/libseeds.py`), LibKa0s-Verdict-1.0's class lists (`VerdictClassData.lua`) against a pinned wago.tools build (`tools/seeds/classseeds.py`), and LibKa0s-Recipes-1.0's WoW Forever recipe table (`RecipesForever.lua`, generated whole by `tools/seeds/recipes.py`) and hand-curated gathering nodes (`GatherNodes.lua`), with its frozen bundles under `docs/seed-research/` |
| [`docs/record-schema.md`](docs/record-schema.md) | The in-game Perf capture record, field by field — the contract each consumer's `perf-analysis/README.md` points at rather than restating |
| [`docs/adoption-prompt.md`](docs/adoption-prompt.md) | The brief handed to a consumer repo adopting a major: what to wire, what to delete, and what must not be hand-rolled |
| [`docs/fast-gate-adoption-prompt.md`](docs/fast-gate-adoption-prompt.md) | The drop-in brief for adopting the fast test gate in a consumer repo — what to copy, and the measured before/after it replaced |
| [`docs/adoption-report.md`](docs/adoption-report.md) | The collection-wide adoption state — which consumer has taken which major, and what each declined |
| [`docs/skins/README.md`](docs/skins/README.md) | The skin mockups: a standalone browser page and its Design-canvas sources, kept as the design reference for the nine skins and the starting point for `LibKa0s/SkinDefs.lua`'s token tables |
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

That `luacheck` figure is **scoped by `.luacheckrc`'s `exclude_files`**, not repo-wide: everything
but `tests/_kit/` (the same scope `docs/releasing.md` step 1 gives). How many files that is, no
prose here says: luacheck prints it (`in N files`), and every run's
[`docs/automated-tests/RESULTS.md`](docs/automated-tests/RESULTS.md) *Lint* section carries it,
generated, with the exclusions named beside it. A hand-typed copy of that count is one more figure
to drift, and it did. 0/0 only means something if the files carrying the change are inside the
checked set.
