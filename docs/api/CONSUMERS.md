# Who calls what: the LibKa0s consumer census

**Stamped v1.129.0** (tag `v1.129.0`, at `1e8cca11`; the run branch at `d0e4d093` carries the same payload), re-measured 2026-12-08 across the twenty-one addons in
`WowAddonStandards/standards/ADDONS.md`, each read at the tip of its run branch, `feat/2026-12-08-collection-sweep`,
not at `master`: every addon had re-vendored v1.129.0 and landed that run's adoptions there, and none had merged, so
`master` would have missed every adoption. Each branch was taken as a `git archive` into a scratch GIT root, at
AbsorbTracker `4d0ac330`, AuraMaster `37fe8015`, BankLedger `e3800cdb`, CharacterLedger `4bdcdaf3`, CombatTrail
`01493161`, ConsumableMaster `bab96cd7`, DropWatcher `34e715ac`, ItemSearch `b7cd4440`, KickCD `9423726e`,
LibKa0sSkinTester `f5cfec29`, LootHistory `8ec2a0c1`, MultiMeters `49ccb564`, OutfitterReborn `3684bb55`, PanelMaster
`97428523`, PartyFrameEnhanced `2f358d0d`, PremadeGroupsFilterExtension `9e6de566`, PrettyChat `35cb96e2`, QuickComms
`2d76a8d6`, RangeMaster `d5e6035e`, TradeCraft `b79282a5` and WhatGroup `d99c04ff` (LootHistory's branch has since moved to
`9361b814`, two documentation-only commits after the snapshot, `README.md`, `docs/browser.md` and `docs/module-map.md`, that change no measured file). That run is `ISS-LK129`
of `Ka0sAddonsCommonTasks/docs/2026-12-08-COLLECTION_SWEEP` ([#129](https://github.com/tusharsaxena/LibKa0s/issues/129)).
Ka0s Item Search and Ka0s TradeCraft are new to the census since v1.109.0. Skill Master was renamed Character Ledger, so
every carried host list says `CharacterLedger` where v1.109.0's said `SkillMaster`.

**Thirty-one majors, six of them measured for the first time.** `LibKa0s-Export-1.0`, `LibKa0s-Feed-1.0`,
`LibKa0s-ForeverDB-1.0`, `LibKa0s-Recipes-1.0`, `LibKa0s-TooltipBlock-1.0` and `LibKa0s-Verdict-1.0` are new since
v1.109.0, and 487 of the 1312 exports below are new rows.

**The tool changed, and part of every movement below is the tool's.** The scan ran the v1.83.0 copy with six changes
recorded in its header (Method has the detail): `INSTANCE` names the method tables of Callout, WaypointArrow, Toast,
Feed, Verdict, Charts, IconBrowser, TooltipBlock, Widgets and Export, so their instance members are enumerated and
resolved for the first time; a constructor is any `New*` (Sim's `NewSeam`, Pool's `NewKeyed`, TooltipBlock's
`NewBlock`), Export's `Window` and IconBrowser's `Lease`, not `New` alone; a per-major descriptor local (`spec`, `host`,
`desc`) and argument position (Charts' second) replace `d.<field>` and the first argument; and a host's own constructor
wrapper (`NS.NewCallout(d)`, `NS.NewToast(d)`) and no-argument getter (`engine()`, `blockLib()`, `NS.ExportLib()`) are
learned as receivers. So Callout's five descriptor fields and fourteen of Toast's, which earlier runs read by hand, are
now the scan's own calls (Toast's `stackGrow` is still read by hand, and the repair below read nine more again for Quick
Comms, whose `NS.NewToast{...}` the scan does not follow): 26 carried host lists the scan now sees in full were dropped, and three of them, Sim's `HidePanel`, `IsPanelShown` and `ResetPanelPosition`, were read again by hand
because the scan also counts Bank Ledger's library-absent stub as a call. A row that moved for that reason
moved because of the method, not because a host adopted anything.

**What the scan could not see, and the hand read that followed.** The first render left 261 exports `zero — UNREAD`
(most in Verdict, Feed, IconBrowser, Callout, Widgets and Export). Each was searched for by name in the twenty-one
snapshots (`libs/` and `tests/_kit/` excluded) and in this library's own files, and read at every hit. Each verdict is a
row of the run's `verdicts.tsv`, and both tables were rendered by the same `census-render.lua`, so no generated row was
edited by hand. **Seventy-one rows found consumers the scan cannot see** (68 at that read, three more at the repair
below), each marked *read by hand*, and the shapes
repeat: a feed or browser held in a table slot or a field (`feeds[fid]`, `cell.bar`, `self._autocomplete`), a spec handed
through a call (`NS.ChartsHost()`, `IB.Lease(spec())`), a forwarder by name (Quick Comms' `pass("SetTab")`), a facade
member forwarding here (Skin's `S.Escape`), or a reader handed on (Item Search's `IS.Reader()` into a view's `db`). **The
other 190 are zero**, and with the strip dock's `clear` (below) that makes 191: 136 are read inside the library only, 41 have no reader outside their own definition and the
library's suite, six are descriptor fields no host passes, five are library-internal descriptor fields (IconBrowser's
`width`, `height`, `header`, `pageName` and `onClose` belong to its private `lib.__window` Build spec, not to `lib.New`'s;
the third repair below), two are scan artifacts (Recipes' `build` and `rows` are `lib.__data`, not a descriptor), and one is a **host duplicate**: Loot History's `paletteMap`
(`modules/AnalyticsFormat.lua:146`) is the Charts context's `paletteMap`, recorded in that run's `DECLINES.md` under the
owner's 2026-12-08 ruling that a host duplicate is a decline, not an issue.

**The carried by-hand host lists were re-read mechanically.** A carried site still counts when its line names the export
(a key assignment for a descriptor field, a member access otherwise); 64 sites had moved and were relocated to the
nearest such line in the same file, 13 had no such line left and were dropped (most of them the strip dock's `clear` and
`gap`, which the hosts no longer pass), and the scan's own hosts were added to 24 lists it now partly sees. Against
the v1.109.0 page, besides the 487 new rows: 26 rows went from thin to consumed, most of them new hosts (TradeCraft,
Item Search and Character Ledger on WaypointArrow, Toast, IconBrowser and Sim), Combat Trail's toast fields, now
visible through its wrapper, and Toast's `stack`, which Quick Comms passes (read at the repair); ten went from zero to thin (WaypointArrow `lib.MapWorldPos` and `lib.PlayerWorldPos`,
Media `lib.Background`, Skin `lib.SCHEMA`, Widgets `lib.BarShade`, Options `CHROME_GAP`, Perf's `L` and `onChange`,
Sim's `Run` and `Unwrapped`); eight went from consumed to thin (Options `SkinNotice`, Widgets `lib.DRAG_HANDLE`, DebugLog's
`onClear`, and Widgets' `anchorTo`, `font`, `gap`, `width` and `height`); and two went to zero: Callout
`lib.MoveToSkin` (no host names it at the branch tips; v1.109.0 read Combat Trail's `core/Database.lua:104`) and the strip dock's `clear`.

**The repair: every thin and zero row read again.** The review of the first commit found the hand read had stopped at
the UNREAD rows, so a row the scan saw one or two hosts for kept the scan's blind spots: Recipes' `lib.Get` and
`lib.ByReagent` named Trade Craft alone, but Item Search calls both through the reader it hands on (`IS.PruneLearned`
calls `R.Get` with `R = shippedRecipes()`, `NS.Recipes`, at `modules/ItemSearch.lua:340`; `IS.CraftingRows` calls
`reader.ByReagent` on its context's `recipes` at `modules/ItemSearchModel.lua:474`). So every scan-thin and scan-zero row
of the six new majors and of the 487 new rows, 457 in all, was searched for by name in the twenty-one snapshots, each
host's holders of the major's instances were listed, and every member called through one was read at its line, whatever
its row's count. 59 verdict rows changed; the record, row by row, is `recheck-report.json` beside the data. The shapes:
a reader or instance handed on or held in a field (Item Search's recipe reader, and ForeverDB's `Spots` as
`me.spots = db.Spots`; Combat Trail's `self.ctx` and Loot History's `self.charts`, sixteen Charts context rows; Character
Ledger's `A.toast` and Quick Comms' `TH.toast`, eight Toast instance rows; the preview row Skin Tester keeps in
`body.toast` and Loot History builds through `NS.PreviewRow`, Feed's `Paint`, `Regions`, `Release` and `owner`; the lease
Loot History's `leaseOf()` and Quick Comms' `B.Lease()` hand back, IconBrowser's `Browser`, `Open`, `StandDown` and
`StandUp`; the arrows behind `WP.Instance()`, `(arrow or build())` and `NS.Waypoint:Arrow()`, WaypointArrow's
`ResetPosition`, `SetTarget` and `Target`); a getter or forwarder the scan does not learn (Character Ledger's
`C.TipBlock()` for TooltipBlock's `LineFont` and `Mark`, Trade Craft's `lib("LibKa0s-Core-1.0")` for Core's
`lib.PixelSize`, and its `NS.SkinEscape`, which calls the facade's `Escape`); a descriptor in call-with-table form (Quick
Comms' `NS.NewToast{...}`, nine Toast fields); and a test-strip spec. The strip dock's `dock`, `handle`, `titleBar`,
`window`, `target` and `onOffset` gained the new hosts' strips (Character Ledger, Item Search and Trade Craft, each on
the fields its spec passes), `handle` gained Absorb Tracker, and `dock` the host wrappers that set `opts.dock` (Combat Trail, Drop Watcher and Loot History, which the mechanical re-read had dropped as gone when
those lines moved); `target` lost Absorb Tracker's `modules/Bar.lua:383` and Aura Master's `modules/Anchors.lua:802`, a
unit table's key and a local the relocation had matched. Range Master's `gap`, Loot History's `titleBar`, and Absorb
Tracker's and Drop Watcher's `Skin.OnLooksChanged` (which pointed at their library-absent stubs) were moved to the right
line with no host change. Three zero rows found a consumer (Feed `Paint` and `Regions`, WaypointArrow `Target`) and 19
thin rows became consumed; nothing went to zero. Verdict and Export were read and left as they were: Drop Watcher's
`Sim:Cover` of the instance's reads answers them through its simulator, and no host line calls one; Loot History's
`formats` is its export view's field, not the window descriptor's.

**The second repair: the zero rows' library-internal evidence re-read.** The next review found that 40 zero rows cited
"read by another library file" at a line that only shared the export's name: a recipe string in `RecipesForever.lua` for
Export's `lib.Plain`, Verdict's own `C.SLOTS` for Feed's `lib.SLOTS`, a settings-label key for Feed's `lib.HOLD`, other
majors' frames and globals for Callout, WaypointArrow, Widgets and Verdict instance members. Every library-internal row
this run wrote, all 148 and Sim's `lib.SAMPLE`, was opened at its cited line and kept only where the line reads that
major's export through that major's own receiver (`lib`, `self`, an instance, `v.R`, or a file's own LibStub lookup of
the major); otherwise the export's own files were searched for the receiver-qualified name. 29 of the 40 have a real
reader in their own major (Feed's six constants in `FeedModel.lua` and `Feed.lua`, six Callout members in
`CalloutSettings.lua`, Verdict's `Debug` and four reads through `v.R`, IconBrowser's `lib.Resolve` in Options' icon
chooser), and twelve rows, eleven of the 40 and Options' `IconChooserLease` (whose cited line only aliases it for the
suite), have no reader but the library's suite, so the split is 136 and 41 where it was 148 and 29. Four Verdict reads
are read through `lib.Reads` rather than an instance's `v.R`, and say so; Verdict's `PawnIsReady` and `PawnItemData` now
cite their `v.R` reads. Sim's `lib.SAMPLE` no longer claims host-test readers (the Bank Ledger and Character Ledger
suites name it in comments only), and the strip dock's seven descriptor rows cite `dockOf` (`Widgets.lua:753-761`). No
host set moved: the every-export table re-renders byte for byte; the zero table's 48 evidence cells changed. The record
is `recheck-report.json`'s `recheck_2`.

**The third repair: every library line the census cites, checked by a script.** The next review found cited
LibKa0s lines the second repair had not opened. Eight of the eleven "descriptor fields no host passes" rows did not read
the export: IconBrowser's `width`, `height`, `header`, `pageName` and `onClose` cited the table IconBrowser fills for its
own private `lib.__window` Build (`IconBrowser.lua:793-795`, read at `IconBrowserWindow.lua:369-381`), which are not fields
of `lib.New`'s spec, so they are now library-internal descriptor fields, like Sim's renderer rows, and the split reads six
and five where it read eleven; `releasePicker` and `trackPicker` cited the local functions' definitions, not the
`b.spec` reads one line below; Export's `strings` cited `local strings = {}`, not the `d.strings` read. Rows carried from
v1.109.0 had drifted too, 40 of them in their evidence or their `kept_because`: 21 Callout constants, Sim's six
step-panel rows (still citing `SimPanel.lua:827`, though the renderer moved to `SimPanelRender.lua` at Sim minor 9), four
Widgets rows (`lib.OwnerWarnings`, `onSettings`, `lib.HEADER_STRINGS`, `lib.HeaderButton`), two each in Media,
IconBrowser, Tooltip (`lib.CLOSE_STRINGS`, `lib.GroupOf`) and Skin, and Core's `Hide`. So `check-evidence.py` (beside the data, with its output) opens every
`<File>.lua:<line>` that names a library file in the zero table's evidence, the every-export table's consumer cells and
`verdicts.tsv`'s `kept_because`, and passes a line only where its code, comments stripped, names the export through a
qualifying receiver (the major's own `lib` or `self`, or a local bound to that major's LibStub table, for a lib-level
export). Against the second repair's data it failed 58 of 445 citations; every failure was re-pinned in `verdicts.tsv`,
49 rows in all, and a carried row says "line re-pinned at v1.129.0" beside the new line (IconBrowser's `lib.Resolve` also
lost its second citation, the `IB()` getter's own definition, which names no `Resolve`). It now passes all 448. Its only by-name passes are
Verdict's `SpecName` and `TalentTreeNames` at `VerdictSettings.lua:437`, read through the strip's `read`, as their
evidence says. One host site moved as well: Export `lib.Window`'s Loot History call is `core/WidgetsSetup.lua:258`, not
the type guard on the line above it that the scan took, so the row is read by hand and thin rows read by hand number 104.
No verdict and no host set changed; the zero table's 31 evidence cells and that one every-export row did. The record is
`recheck-report.json`'s `recheck_3`.

| Verdict at v1.129.0 | Exports |
|---|---|
| consumed (three or more hosts) | 438 (52 read by hand) |
| thin (one or two hosts) | 390 (104 read by hand) |
| zero, a verdict carried from v1.109.0 | 293 (288 documented, 5 deliberate host copies) |
| zero, read at v1.129.0 | 191 (136 read inside the library only, 41 with no reader, 6 descriptor fields no host passes, 5 library-internal descriptor fields, 2 scan artifacts, 1 host duplicate) |
| **total** | **1312** (484 lib-level, 507 instance, 321 descriptor fields, across thirty-one majors) |

The run's data, `summary.tsv`, `hits.tsv.gz` (kept this time, gzipped: 36 MB unpacked), `verdicts.tsv`, `issues.tsv`,
both rendered tables, `doclines.tsv`, the two hand-read records, `hand-read-report.json` and the repairs'
`recheck-report.json`, and the third repair's `check-evidence.py` with its output, `check-evidence.out`, is in `Ka0sAddonsCommonTasks/docs/2026-12-08-COLLECTION_SWEEP/plan-data/census-v1.129.0/`, beside the
patched tool. Thirteen "no consumer" lines in the live API documents (Media, Options, Perf, Sim, Skin and Widgets) name
an export that now has a consumer, and each gained a note naming it. As at v1.109.0, the zero rows this run read are not written into the documents as
new lines; this page and `doclines.tsv` carry them. Everything from the v1.109.0 stamp below the next rule to *Method* is the earlier pages' text, kept as
those runs' record.

---

**Stamped v1.109.0** (the library at `feat/2026-11-21-sync-followups`, whose public surface is v1.108.0's: the v1.109.0 peels
move code between files and no member), re-measured 2026-11-21 across the nineteen addons in
`WowAddonStandards/standards/ADDONS.md`, each read at its `master` (a `git archive` of the branch, so an addon with a
feature branch checked out was measured as merged, not as in flight). That run is `FU-LK-CONSUMERS` of
`Ka0sAddonsCommonTasks/docs/2026-11-21-SYNC_FOLLOWUPS`, with the v1.83.0 copy of the tool unchanged. Ka0s Combat Trail,
Outfitter Reborn, Range Master and Character Ledger are new to the census since v1.83.0; DpsRace is gone from the roster, so
its hits are gone from every row, and the hand-read host lists carried from v1.83.0 have their DpsRace entries struck.

**What the scan could not do, and the hand read that followed.** The tables below are the scan's, with every verdict
v1.83.0 read by hand carried forward unchanged (its `kept because` reason and, for the 32 rows then marked *read by
hand*, its host list). The scan left 152 zero-consumer exports with no hand verdict, `zero — UNREAD` in its first render
(commit `5a77e534`): exports added since v1.83.0 (most of them `LibKa0s-WaypointArrow-1.0`'s 65 and
`LibKa0s-Callout-1.0`'s 39, then Widgets, IconBrowser, Charts and Tooltip) and the few whose last caller left. The tool
does not resolve those two majors' instances (its `INSTANCE` table predates them), and it counts a descriptor only where
it is a literal handed to `:New(` or `CopyWindow(`.

**The 152 were then read by hand** (the same item, `FU-LK-CONSUMERS`): each export searched for by name in the nineteen
addons' `master` (`libs/` and `tests/_kit/` excluded) and in this library's own files, then read at every hit. Each
verdict is a row of the run's `verdicts.tsv` (a reason for each zero, a `hand_hosts` list for each consumer found), and
both tables were rendered again by the same `census-render.lua`, so no generated row was edited by hand. **Fifteen have
consumers the scan cannot see**, each marked *read by hand*: descriptor fields a host hands through its own wrapper
(Callout's `name`, `db`, `path`, `set` and `colorEncode` through Combat Trail's `NS.NewCallout(d)`, and Toast's
`soundFile`, `stackGap` and `stackGrow` through `NS.NewToast(d)`), and the strip dock's fields, which hosts pass in
`TestStrip`'s options or `DockTestStrip`'s spec (Widgets' `dock` with 11 hosts, `titleBar` 7, `window` 6, `target` 5,
`clear` and `onOffset` 4 each, `gap` 3). **The other 137 are zero:** 109 are read inside the library only (a
validator's list, a layout constant, a pure helper published for a suite, an English fallback a host overrides by key);
20 are descriptor fields no host passes, each host keeping the default; one is a scan artifact (Core's `Hide` is
`d.Hide` on a divider texture, not a descriptor field); and **seven have no reader anywhere outside their own
definition and the library's suite**: Core `HasSettings`, Tooltip `SetCloseTip`, Callout `GLOWS` and `SETTINGS`,
WaypointArrow `IsStyle` and `MENU_ITEMS`, and Widgets `OwnerWarnings`, kept for the published surface because `-1.0` is
additive-only. The carried Toast rows read by hand at v1.83.0 (`build`, `name`, `width` and the rest, Drop Watcher alone)
predate Combat Trail's and Quick Comms' toasts, which pass the same fields through their own `NS.NewToast(d)`; those
rows were not read again here, so their counts are low. Everything from *The numbers* to *Method* below the next rule is
the v1.83.0 page's text, kept as that run's record.

| Verdict at v1.109.0 | Exports |
|---|---|
| consumed (three or more hosts) | 364 |
| thin (one or two hosts) | 158 |
| zero, a verdict carried from v1.83.0 | 166 (161 documented, 5 deliberate host copies) |
| zero, read by hand at v1.109.0 | 137 (109 read inside the library only, 20 descriptor fields no host passes, 7 with no reader, 1 scan artifact) |
| **total** | **825** (358 lib-level, 231 instance, 236 descriptor fields, across twenty-five majors) |

---

**Stamped v1.83.0** (tag `v1.83.0`, at `6c816fd`), re-measured 2026-10-31 across the sixteen addons
in `WowAddonStandards/standards/ADDONS.md`, each as checked out that day with v1.83.0 vendored: DpsRace on its own feature
branch, the others on or about to take `feat/2026-10-31-findings-remediation`. That run is `FX-LK-DOCS` of
`Ka0sAddonsCommonTasks/docs/2026-10-31-FINDINGS_REMEDIATION`. Ka0s DPS Race and Ka0s Skin Tester are new to the census
since v1.75.0, and v1.76.0 to v1.82.0 were never measured, so this run is also their first.

**DpsRace is retired and is not a consumer (2026-11-19).** Ka0s DPS Race was merged into Ka0s Combat Trail and left
the roster (`AF-DR-LK` of `Ka0sAddonsCommonTasks/docs/2026-11-19-ADOPTION_FEEDBACK`); its repository is kept as a checkout
and is out of every sweep. Every DpsRace name, hit and file:line on this page is the v1.83.0 measurement above, kept as
measured rather than rewritten by hand, because the host counts and hit totals beside each name are the scan's and a
count edited without a re-scan is measured nowhere. Read each row as if DpsRace were struck from it. The next re-run (see
[Re-running it](#re-running-it)) drops it from the roster and restamps the page; the verdicts it will move are known now:
three exports whose only measured caller was DpsRace go to zero and owe a hand verdict (Core `lib.RaiseStaticPopups`, Skin
`Untrack`, Toast `PREVIEW`), two consumed rows fall to thin (Widgets `width` and `height`, three hosts with it), and five
thin rows lose one of their two hosts (every row whose two names include DpsRace, `ResolveId` and `SessionCheckbox` among them).

The v1.75.0 run was taken on 2026-10-23 across fourteen addons (item `LK-23` of
`Ka0sAddonsCommonTasks/docs/2026-10-22-LIBKA0S_ISSUES_45_58`), the v1.71.0 run on 2026-10-07 across eleven, the v1.70.0
run earlier the same day and the v1.69.0 run on 2026-10-06. The v1.67.0 run was taken by item
`CA-LK-04` of `Ka0sAddonsCommonTasks/docs/2026-10-02-LIBKA0S_CENSUS_ADOPTION`, after the nine
issues the first run filed were fixed. The first run was taken at v1.66.0 for
[#9](https://github.com/tusharsaxena/LibKa0s/issues/9) by item `GI-LK-13` of
`Ka0sAddonsCommonTasks/docs/2026-10-01-GITHUB_ISSUE_PASS`.

This page answers one question per public export: **does any host call it, and if not, why is it
still here?** `-1.0` is frozen additive-only, so nothing below can be deleted. An export with no
consumer is permanent, and its shape is pinned only by this library's own suite. That makes "who
actually calls this" worth answering once, on purpose, instead of re-deriving it in every adoption
cycle. Three earlier records disagreed (`adoption-prompt.md`'s v1.5.0 list, the frozen
`adoption/2026-08-01-v2/03_DEVIATIONS.md`, and an ad hoc grep), and a `grep` count is what produced
the disagreement.

It is a census, so it goes stale. Re-run it (see [Re-running it](#re-running-it)) after any release
that adds a surface, and restamp the page.

## The numbers

590 public exports across nineteen majors: 186 lib-level members, 225 instance members and 179
descriptor fields, all of them measured at v1.83.0.

| Verdict | Exports | Meaning |
|---|---|---|
| consumed | 321 | Called, or passed, by three or more hosts |
| thin | 99 | One or two hosts. A misfit found by the next host is a library gap on first contact |
| **zero** | **170** | No host calls it. Each one is split below |

Thirty-three of the 590 verdicts were set by reading the code where the scan could not see, or saw
wrong; each is marked *read by hand* in its row and explained under [Method](#method), step 5.

The 170 zero-consumer exports:

| Split | Exports | What happens |
|---|---|---|
| host duplicate | 0 | None at v1.83.0. Widgets `lib.Autocomplete`, the one at the v1.70.0 tag, has been thin (2) since v1.71.0: LootHistory and BankLedger both adopted it, and LootHistory's Timeline no longer hand-rolls its own list. None of the eight from v1.66.0 is left either: seven were adopted, and Options `lib.LAYOUT` left the split when KickCD deleted its two header copies instead of reading them; it is now documented (see [What moved since v1.66.0](#what-moved-since-v1660)) |
| suspect shape | 0 | Both from v1.66.0 were settled at v1.67.0: Core 10 gave `MakeResizable` its lock gate ([#41](https://github.com/tusharsaxena/LibKa0s/issues/41)), and every host now passes the Options descriptor's `addonName` ([#42](https://github.com/tusharsaxena/LibKa0s/issues/42)) |
| deliberate host copy | 5 | A host keeps its own copy on purpose, with the reason recorded beside it. Listed, not re-opened |
| documented | 165 | No duplicate and no host waiting for it. Each gets a "no consumer as of vX, kept because ..." line in its major's live document, stamped with the census that first recorded it: v1.67.0 for the earlier ones, v1.69.0 for the line-chart exports, v1.70.0 for `lib.AUTOCOMPLETE`, v1.75.0 for the sixteen Sim exports |

Most of the 165 fall into four groups. The rows below give each export's own reason.

- **Reached through the library's own code, never by name.** Examples: the Perf instance methods
  that the `/x perf` verbs dispatch to through `OnCommand`, and the Sim step controls (`Run`,
  `Pause`, `Resume`, `Restart`) that the `/x sim` verbs dispatch to through `RunVerb`; the Media
  catalogs that `Font` / `Icon` / `Texture` read; `Lifecycle` `Hold` / `Release` behind `Set`;
  Options' `SetChromeHeight` behind the chrome makers; the six fields of the Sim-private step-panel
  renderer's descriptor, which only `SimPanel.lua`'s own adapter fills.
- **Read by host tests only.** For example DebugLog's `buffer`, `FindLine`, `LastLine`, `BufferSize`,
  `CopyText` and `BuildDiagnostics`, and Sim's `seam:Unwrapped()`, which every Sim host's suite
  asserts empty. Hundreds of test lines read them, and no production line does. The census does
  not count a test as a consumer.
- **Tuning constants published so the number is cited rather than restated.** For example
  `MAX_BUFFER`, `BUFFER_SLACK`, `DIAG_MAX_LINES` and `DEFAULT_RING`.
- **Opt-in overrides every host leaves at the default.** For example DebugLog's `skin` and
  `makeCloseButton`, Perf's `decorate`, `ring`, `onChange` and `L`, and Launcher's `L`.

## What moved since v1.66.0

**v1.142.0, not in the census (2026-12-24), settings coverage.** The library's first settings coverage pass (LibKa0s#164, `docs/settings-coverage/2026-12-24/`) adds members to four majors and no export of any other: Callout 9 (`ALPHA_MIN`, `ALPHA_MAX`, `TAG_SCALE_MIN`, `TAG_SCALE_MAX`, `FADE_MAX`, the settings `alpha`, `tagScale` and `fade`; [the document](Callout/version-9.1.1.8-docs.md)), WaypointArrow 6 (`ALPHA_MIN`, `ALPHA_MAX`, `ALPHA_STEP`, the setting `alpha`; [the document](WaypointArrow/version-6.4.1-docs.md)), Toast 6 (`ALPHA_MIN`, `ALPHA_MAX`, `CHANNELS`, `DEFAULT_CHANNEL`, the instance's `SetAlpha`, the descriptor's `alpha` and `channel`; [the document](Toast/version-6-docs.md)) and Feed 6 (`ALPHA_MIN`, `ALPHA_MAX`, the layout's `alpha`; [the document](Feed/version-6.10.9.3.4.4-docs.md)). Each default is the draw before it, so until a host adopts them every new member is zero-consumer. The hosts that draw each element, and so the planned consumers, are Combat Trail (the call-out); Character Ledger, Item Search and Trade Craft (the arrow); Character Ledger, Combat Trail, Drop Watcher, Quick Comms and Trade Craft (the toast); and Loot History and the Skin Tester (the feed). A settings row is the host's, so each adopts at its next re-vendor with a row, a default and a smoke row; the census counts them when it next runs.

**v1.141.0, not in the census (2026-12-24), toys.** `ForeverDB.lua` minor 11 adds `IsToy(itemID)`, whether ForeverDB's
`toy` table lists the item ([the document](ForeverDB/version-11.4.3.1-docs.md)), for Ka0s Item Search's Still need
(`IS-TOY-2` of Ka0sAddonsCommonTasks `docs/2026-12-24-IS_TOYS/`); until that lands it has no consumer. `WorldToMap` and
`Spots` move to a fourth file, `ForeverDBSpots.lua`, with their contracts unchanged, so no row moves: their callers
(Ka0s Item Search's spots, through the reader it holds) read the same members off the same table.

**v1.137.0, not in the census (2026-12-19), `vendorInfo`'s limit from `vlim`.** `ForeverDB.lua` minor 8 adds no member and
changes what `ItemSources`' and `ItemVendors`' `vendorInfo` mean: `limited`, `stock` and the new `restock` come from `vlim`
alone, and the purchase stack is the new `stack` (LibKa0s#146, [the document](ForeverDB/version-8.2.1-docs.md)). No row
moves here. That is a contract change under unchanged signatures for Ka0s TradeCraft, whose `modules/Classify.lua`
`unlimitedVendor` reads `limited`: a vendor that sells an item in stacks no longer counts as limited, so its re-vendor
re-checks the source categories (`PL-TC-146` of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/`). Ka0s Item
Search reads `ItemVendors` for its vendors and its stock cells from `VendorItems`, which is unchanged, so nothing it shows
moves.

**v1.127.0, not in the census (2026-12-04), a new major for the recipe table.** LibKa0s-Recipes-1.0 is new
(`Build`, `Get`, `ByReagent`, `ByMade`, `GatherNode`, `Count`; Task 0b of the Ka0s TradeCraft plan;
[the document](Recipes/version-1.1.1-docs.md)). No host calls it at the tag: Ka0s TradeCraft adopts it from its
scaffold, and Ka0s Item Search keeps `core/RecipeReagentsForever.lua` and `core/GatherNodes.lua` until it adopts
the major. DebugLogDiagnostics 16 names Recipes in the identity header and changes no member.

**v1.127.0, not in the census (2026-12-04), Full-aware source lookups and vendor stock.** `ForeverDB.lua` minor 5 adds
no member and changes four: `ItemSources`, `SkinnedFrom`, `VendorPrice` and `VendorPriceAt` read ForeverDB_Full's
uncapped rows while Full is loaded, `ItemSources` gains `origin` and `vendorInfo` (`vendx` stock, beside `vendors`), and
`Status()` gains `sources` (Task 0a of the Ka0s TradeCraft plan; [the document](ForeverDB/version-5-docs.md)). No row moves
here. Ka0s TradeCraft, new in that run, is the consumer it is cut for; Ka0s Item Search keeps indexing `vendors[i]` as
an id, which is why the vendor detail is the parallel `vendorInfo`. That is a contract change under unchanged
signatures for Item Search: once Full is loaded (by any addon), its `ItemSources`, `SkinnedFrom` and
`VendorPrice` / `VendorPriceAt` answers are Full's uncapped rows (the Ka0s TradeCraft spec's milestone M0a, §6.1), so more creatures and vendors
and possibly a lower price. Its re-vendor should check the detail card's and tooltip's row counts and its perf ceilings
with Full loaded.

**v1.123.0, the release re-sweep (2026-12-01), every major this release moved.** `REL-01` of Ka0sAddonsCommonTasks
`docs/2026-11-30-LIBKA0S_ISSUES_112_125`. The twenty roster addons in `WowAddonStandards/standards/ADDONS.md` were read at
their `master` (`git grep` on the branch, `*.lua`, `libs/` and `tests/_kit/` excluded, DpsRace left out) for each moved
major's new or changed members. The generated tables below are not re-rendered (no member left and no host's wiring moved);
this is the hand read the release owes:

| Major (key at v1.123.0) | New or changed at v1.123.0 | Hosts at `master`, 2026-12-01 |
|---|---|---|
| Core (20.2) | `PixelSize` (public; `__PixelSize` kept as its alias) | none call `PixelSize`; `__PixelSize` read by Item Search `modules/ItemSearchTip.lua:942` and Loot History `modules/HoldingsTipPaint.lua:84`, the two candidates. Combat Trail's `Compat.PixelSize` is its own. |
| DebugLog (23.15.1.5) | the report names TooltipBlock; no member | no host change; Loot History's `tests/test_libka0s_releases.lua:813` pins DebugLogDiagnostics 14 |
| Feed (2.4.3.2) | `d.onClose(row, reason, payload, key)`; a saved nudge kept up to `NUDGE_LIMIT` | Loot History alone (`core/FeedSetup.lua`); it passes no `onClose` yet, and its sliders keep `C.TOAST_NUDGE_MAX` = `NUDGE_MAX` (600). Every other `onClose` hit is the skin picker's or `DragHandle`'s field, not the Feed's. |
| IconBrowser (1.3.3) | `Resolve`, `ValidFileId`, `FALLBACK_ICON`, `Lease`, `spec.fileIdOnly` | none, as `LK-123`'s entry below records |
| Options (39.5.46.3.7.2.9.17.3.1.4.21.1.13.7.5.8.7.12.1.1.2.4.1) | `O.IconChooser` (and its stand-down and lease members); `shownWhen = { all = ... }` | none; Loot History `settings/PanelTooltip.lua:270` names Quick Comms' chooser in a comment only |
| Tooltip (2) | `PlaceOr`, `FollowGrowth`, `HideFor`, `ShowLines` | none; Quick Comms' `R.ShowLines` (`modules/Pad_Render.lua:329`) is its own helper, the candidate the issue names |
| TooltipBlock (1, new) | the whole major | none, as `LK-124B`'s entry below records |
| Widgets (31.4.7.18.3.8.8.7.3.2.1) | `HeaderButton` `SetBadge` / `SetArt` / `SetShownState` and an extra's `badge`, `texCoord`, `shown`; `DragHandle` `spec.place` and `spec.openSettings`, `dock = "anchor"`, `AnchorSide`, `DropRecord`, `ApplyDropRecord`, `SnapNearest`, `SnapRect`, `DRAG_PLACE` | none (the `openSettings` hits are the Launcher descriptor's field; Aura Master's `Anchors_SnapRect` is its own) |

**Verdict: zero, planned at v1.123.0** for every new member above, and no existing row's host list moves. They get rows at the
next census. Ka0s Loot History was on `feat/2026-11-30-feedback-round-2` at the sweep, already vendoring this branch; its
`master` is what is counted.

**v1.123.0, the IconBrowser census re-read by hand (2026-12-01), and the chooser row.** `LK-123` of
Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125` (LibKa0s#123). The generated IconBrowser rows below
predate Loot History's adoption, so the major was searched by name in the three sibling checkouts that reach it, each
read at its `master` (`git grep`, `libs/` and `tests/` excluded), on 2026-12-01. Every host reaches it through one seam
file that looks the major up (Quick Comms and Loot History `core/IconBrowserSetup.lua`, as `NS.IconBrowserLib` with a
degradation stub; Outfitter Reborn `modules/IconBrowserSetup.lua`):

| Member | Hosts at `master`, 2026-12-01 | Verdict |
|---|---|---|
| `New` | Quick Comms `settings/IconBrowser.lua:61`; Outfitter Reborn `modules/IconBrowserSetup.lua:138`; Loot History `settings/PanelTooltip.lua:193` | consumed (3) |
| `IsGlyph` | Quick Comms `modules/Library.lua:270`; Outfitter Reborn `modules/IconBrowserSetup.lua:49`; Loot History `modules/HoldingsTip.lua:147`, `settings/PanelTooltip.lua:119` | consumed (3) |
| `Tint` | Quick Comms `modules/Library.lua:298`; Outfitter Reborn `modules/IconBrowserSetup.lua:66`; Loot History `modules/HoldingsTip.lua:149`, `settings/PanelTooltip.lua:125` | consumed (3) |
| `ValidColor` | Quick Comms `modules/Library.lua:288`; Outfitter Reborn `modules/IconBrowserSetup.lua:59`, `:66`; Loot History `modules/HoldingsTip.lua:149` | consumed (3) |
| `ColorFrom` | Quick Comms `modules/Library.lua:305`; Loot History `settings/PanelTooltip.lua:400` | thin (2) |
| browser `Open`, `Cancel` | all three seams (Quick Comms passes every browser method through `settings/IconBrowser.lua`'s `pass`) | consumed (3), instance members |
| browser `StandDown`, `StandUp` | Outfitter Reborn `modules/IconBrowserSetup.lua`; Loot History `settings/PanelTooltip.lua:199`, `:230`, `:236` (Quick Comms cancels instead) | thin (2), instance members |
| browser `IsOpen`, `Choose`, `Revalidate` | Quick Comms (`pass`, and `Revalidate` on its library change); `IsOpen` also Outfitter Reborn | thin, instance members |
| `BUILTIN_TABS`, `GLYPH_LABELS`, `MacroIcons`, `SKIN_TOKENS`, `STRINGS`, `Sources`, `WOWHEAD_ICONS` | none | zero, kept as the rows below record |

**New at v1.123.0, no host yet:** `Lease`, `Resolve`, `ValidFileId`, `FALLBACK_ICON` and `New`'s `spec.fileIdOnly`
(IconBrowser 1.3.3), and the Options instance's `O.IconChooser` (OptionsIconChooser 1). Their verdict is *zero, planned at
v1.123.0*: the three seams above are what `Lease` replaces, Quick Comms' `Ed.IconChooser` and Loot History's Tooltip
page icon buttons what `O.IconChooser` replaces, Loot History's `C.TIP_ICON_FALLBACK` what `Resolve` replaces, and
Consumable Master's macro icons the `fileIdOnly` candidate. They get rows at the next census.

**v1.123.0, not in the census (2026-12-01), a new major for tooltip content.** `LibKa0s-TooltipBlock-1.0` is new
(LibKa0s#124 part 1 and #116, `LK-124B` of Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125`;
[the document](TooltipBlock/version-1-docs.md)): content in a tooltip someone else owns, one file. The lib-level reads
`HookType`, `UnhookType`, `ItemID`, `CurrencyID`, `Writable`, `IsComparison`, `ShownItemID`, `LeftLine`, `RightLine`,
`NumLines` and the `RULE_*` defaults, and `NewBlock` with its block methods (`Guard`, `Mark`, `Marked`, `Unmark`,
`AppendRows`, `Separator`, `Repaint`, `LineFont`, `RestoreFonts`, `Hang`, `MinWidth`, `ResetWidth`, `ReleaseAll`, `Color`
and the diagnostics `RuleOf`, `Held`, `Hung`). None of it gets a row here yet. **No host calls it at the tag:** the owner
re-vendors and adopts after the run. The candidates, from the issue: Ka0s Item Search and Ka0s Loot History for the
whole block (each retires its own copy), OutfitterReborn for `HookType`, `Writable` and the mark, and Character Ledger,
Multi Meters and Drop Watcher's tip grid for the font, hang and width helpers. `DebugLogDiagnostics.lua` minor 15 names
the major in the report, no member change. The next census reads the block instances, which its `INSTANCE` table does
not yet resolve.

**v1.120.0, not in the census (2026-11-28), the verdict's follow-ups.** No member leaves and no major is new. `LibKa0s-Verdict-1.0`
moves to key 3.1.1.1.1.1.1.1.1.2.2 ([the document](Verdict/version-3.1.1.1.1.1.1.1.1.2.2-docs.md)): `StandUp` takes
`{ lazy = true }`, `Settings` gains `WeightRange` and the weight slider's `WEIGHT_MIN` / `WEIGHT_MAX` move to -5..20, and
`v.R` becomes a forwarder per read. `LibKa0s-Sim-1.0` moves to 6.3.11.4 ([the document](Sim/version-6.3.11.4-docs.md)) with
`Sim:Cover`. Both Verdict hosts, Drop Watcher and Ka0s Item Search, adopt the lazy stand-up in the same run; Drop Watcher
alone calls `Sim:Cover`, over its instance's reads. `WeightRange` is reached through the library's own section, never by
name. The next census reads them.

**v1.119.0, not in the census (2026-11-27), a new major for the verdict.** `LibKa0s-Verdict-1.0` is new: Ka0s Drop
Watcher's verdict engine, promoted on the owner's ruling R4 (DropWatcher#19, tasks `IS-B1` to `IS-B4` of Drop Watcher's
`docs/superpowers/plans/2026-11-27-itemsearch-split.md`; [the document](Verdict/version-1.1.1.1.1.1.1.1.1.1.1-docs.md)),
eleven files, the lib-level kernel plus `New(host)` and its instance, and `Settings`, the Comparison section. None of
it gets a row here yet. **No host calls it at the tag:** its two consumers adopt it in the same run, Drop Watcher
(`core/VerdictSetup.lua`, which retires its own copies of the moved files) and Ka0s Item Search, new to the roster in
that run (its own `core/VerdictSetup.lua`, `client = "forever"`). `DebugLogDiagnostics.lua` minor 13 names the major
in the report, no member change. The next census reads both hosts' instances, which its `INSTANCE` table does not
yet resolve.

**v1.117.0, not in the census (2026-11-26), spots from world coordinates and Full, `vendx` prices.** `ForeverDB.lua`
minor 4 adds `WorldToMap`, `VendorPriceAt`, `FullStatus`, `LoadFull` and `FullCost`, and changes `Spots` (it also reads
ForeverDB_Full's `spz` and the base `spw`, and answers its origin second) and `VendorPrice` (the lowest across `vendx`
and `vp`) (`ISR3-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_ROUND3/`;
[the document](ForeverDB/version-4-docs.md)). None gets a row here yet. **Drop Watcher is still the only consumer**
(`core/ForeverDBSetup.lua`), and in the same run it adopts `LoadFull` (its own policy: on the Item Search window's
first open, never from the tooltip, deferred past combat), `VendorPriceAt` and `Spots`' origin. A host with a by-name
parity case for a library-absent stub of this major adds the five new members at its re-vendor.

**v1.116.0, not in the census (2026-11-25), objects with names; Drop Watcher the one consumer.** `ForeverDB.lua`
minor 3 adds `Object` (`ISF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-ITEM_SEARCH_FEEDBACK/`;
[the document](ForeverDB/version-3-docs.md)). It gets no row here yet. **No host calls it at the tag:** Drop Watcher
adopts it in the same run, to name its object sources (merging same-named objects and leaving out nameless ones).
**`LibKa0s-ForeverDB-1.0`'s only consumer is Drop Watcher** (`core/ForeverDBSetup.lua`) from that run: Character Ledger
and Outfitter Reborn remove their ForeverDB reads and their `## OptionalDeps` entry (that bundle's `03_SPEC.md` §8) and
stop looking the major up, keeping their vendored copies unchanged. A host with a by-name parity case for a
library-absent stub of this major adds `Object` at its re-vendor.

**v1.115.0, not in the census (2026-11-25), Item Search's lookups.** `ForeverDB.lua` minor 2 adds `SearchItems`,
`QuestsForItem`, `RewardFrom`, `StartsQuest` and `SkinnedFrom` (`IS-LK-01` of Ka0sAddonsCommonTasks
`docs/2026-11-25-ITEM_SEARCH/`; [the document](ForeverDB/version-2-docs.md)). None gets a row here yet. **No host calls
them at the tag:** Drop Watcher adopts all five for its Item Search in the same run. The major's runtime consumers become
Drop Watcher, Character Ledger and Outfitter Reborn; Loot History and Bank Ledger drop their ForeverDB features in that run
and stop looking the major up. A host with a by-name parity case for a library-absent stub of this major adds the five
members at its re-vendor.

**v1.114.0, not in the census (2026-11-25), the ForeverDB reader.** The new major `LibKa0s-ForeverDB-1.0`
(`ForeverDB.lua` minor 1: `Available`, `IsLoaded`, `Status`, `Meta`, `NPC`, `Item`, `Quest`, `ItemSources`,
`VendorPrice`, `Spots`, `TrainerSpells`; `SF-LK-01` of Ka0sAddonsCommonTasks `docs/2026-11-25-SEEDS_AND_FOREVERDB/`,
LibKa0s#105; [the document](ForeverDB/version-1-docs.md)). None gets a row here yet. **No host calls them at the
tag:** the library's own diagnostics report reads `Status` (DebugLogDiagnostics minor 12), and the five consumers the
owner named on 2026-11-25 (Drop Watcher, Loot History, Bank Ledger, Character Ledger, Outfitter Reborn) adopt the major in
the same run, each through its own feature; the next census re-run reads them. A host with a by-name parity case for a
library-absent stub of this major adds the eleven members at its adoption.

**v1.105.0, not in the census (2026-11-16).** DebugLog shell minor 23 and DebugLogDiagnostics minor 11
add the report seam (`LK-79`, LibKa0s#79): the instance's `Report` and `Serialize`, the lib-level `Serialize` and
the string `REPORT_WRITTEN` ([the document](DebugLog/version-23.11.1.5-docs.md)). None gets a row here yet. **No host
consumes them at the tag**: Ka0s Consumable Master's addon-local `DL.Report` and `SlashDump.Serialize` are the
reference they were lifted from, and its one-line lift onto `D:Report` is its adoption item, as is every other
host's report verb. Every host with a by-name DebugLog parity case (fourteen) adds `Report` and `Serialize` to its
library-absent stub at its re-vendor.

**v1.105.0, not in the census (2026-11-16), the header marks.** WidgetsHeader minor 1 (new) adds
`W.HeaderButtons`, `W.HeaderButton`, `W.HEADER` and `W.HEADER_STRINGS`, and Core minor 18 adds
`Core.RegisterSettingsOpener`, `Core.HasSettings` and `Core.OpenSettings` (`LK-86`, LibKa0s#86;
[the Widgets document](Widgets/version-27.2.7.14.1.7.8.6.1.1-docs.md), [the Core document](Core/version-18.1-docs.md)).
None gets a row here yet. **No host calls them at the tag:** the library's own windows use them, the launcher fills the
registry in every host from the re-vendor alone, and a host window's strip is its adoption item (LibKa0s#86).

**v1.105.0, not in the census (2026-11-16), the sample characters.** Sim minor 3 adds the lib-level
`Sim.SAMPLE` and `Sim.Sample` (`LK-87`, LibKa0s#87; [the Sim document](Sim/version-3.3.11.4-docs.md)). Neither gets a
row here yet. **No host reads them at the tag:** each host's own sample characters (Combat Trail's, DpsRace's, Bank
Ledger's, What Group's and the others research note R6 of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`
lists) move onto them at its adoption, in that run's phase [3].

**v1.105.0, not in the census (2026-11-16), the data bar.** WidgetsBar minor 1 (new) adds `W.Bar`,
`W.BarStyle`, `W.BarCompute`, `W.BarText`, `W.BarFormatTimer`, `W.BarShade`, `W.AcquireBar`, `W.ReleaseBars` and
`W.BAR` (`LK-80`, LibKa0s#80; [the Widgets document](Widgets/version-27.2.7.14.1.7.8.6.1.1-docs.md)). None gets a row here yet. **No
host calls them at the tag:** Ka0s Character Ledger, the one consumer by the owner's 2026-11-16 ruling, adopts them in
phase [3] of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/` and drops its `modules/Bar.lua`.

**v1.105.0, not in the census (2026-11-16), the tooltip placers and the launcher's own rows.** The new major
`LibKa0s-Tooltip-1.0` (`Tooltip.lua` minor 1: `TIP_GAP`, `Own`, `PlaceBeside`, `PlaceAttached`, `PlaceLauncher`,
`SetGroup`, `GroupOf`, `Replace`; `LK-92A`, LibKa0s#92; [the document](Tooltip/version-1-docs.md)), Charts minor 2's
`host.group` and `ctx:PlaceTip` ([the document](Charts/version-2.1-docs.md)), a drag handle's opt-in `spec.settings`
(WidgetsDragHandle minor 14) and Launcher minor 11's `extraEntries` descriptor field ([the document](Launcher/version-11-docs.md)).
None gets a row here yet. **No host calls them at the tag:** the library's own widgets are the Tooltip major's only callers,
each host's own tooltips move onto it at its adoption (LibKa0s#92), and `extraEntries` has one consumer by the owner's
2026-11-16 ruling, Ka0s Character Ledger, which adopts it in phase [3] of the same bundle.

**v1.105.0, not in the census (2026-11-17), smoke round 1's title-bar tooltips and colors.** `LibKa0s-Tooltip-1.0`
minor 1 also carries `AttachTitleTip`, `CLOSE_STRINGS`, `SetCloseTip` and `CloseTip` (`SR-L2` of
Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, its `SR1_SMOKE_ROUND1.md`; [the document](Tooltip/version-1-docs.md)),
WidgetsDragHandleTip minor 1 `W.DRAG_HANDLE_STRINGS` ([the document](Widgets/version-27.2.7.14.1.7.8.6.1.1-docs.md)), and DebugLog
minor 23 the strings `TOGGLE_TIP`, `DIAGNOSTICS_TIP`, `COPY_TIP`, `CLEAR_TIP` and `SETTINGS_TIP` ([the document](DebugLog/version-23.11.1.5-docs.md)).
None gets a row here yet. **No host calls them at the tag:** the library's own title-bar controls are their only
callers, and a host reaches them only through its `L` (the console's strings, a strip's `spec.L`) or a window's
`closeTip`. A host's own windows' title-bar tooltips and colors are its `SR-<ABBR>` item of the same bundle. The
smoke round's color and band changes (`SR-L3`: `close.rest` follows `icon.tint`, marks light in `text.link`; `SR-L4`:
`list.header.bg` in every skin) move token values, not members, so no census row moves for them either. Nor does smoke
round 2 (`SR2-L1`: `text.link` in Azeroth, Glass, WoW Midnight and WoW Forever; `SR2-L2`: 1px window edges and no
`win.inner` in WoW Midnight, Azeroth and Ember, of `SR2_SMOKE_ROUND2.md`): token values again, in `SkinDefsOthers.lua` minor 10.
`SR2-L3` (footer button hover: Azeroth's `btn.hover`, WoW Midnight's `btnPrimary.hover`, the sim panel's buttons on
`text.link`) moves values too, in SkinDefsOthers minor 10, SimPanel minor 11 and SimPanelRender minor 4, and no member.
`SR2-L4` (1px popup, menu and tooltip edges in Azeroth and WoW Midnight, WoW Default's declared tooltip edge) moves
values alone, in SkinDefsOthers minor 10.
`SR2-L5` (a primary button hovers by its fill) adds the tokens `btnPrimary.hoverBg`, `btnPrimary.hoverBgTop` and
`btnPrimary.hoverBgBottom` (SkinDefs minor 28, SkinDefsOthers minor 10) and moves `S.Button`'s primary hover in
SkinPaintControls minor 18 ([the document](Skin/version-18.1.28.10.19.19.1.1.18.4.9-docs.md)): tokens and a behavior,
no member, so no census row moves. **A host owes:** a suite that pins a primary's hovered label at `btnPrimary.hover`,
its fill unchanged under the pointer, or a list of the schema's names re-pins it (the CHANGELOG's re-pin list), and a
host skin that sets its own `btnPrimary.bg` declares a `btnPrimary.hoverBg` beside it, since an absent token resolves to
Ka0s Default's (its burnt orange).

**v1.99.0, not in the census (2026-11-14).** The release adds a major,
`LibKa0s-WaypointArrow-1.0` (its lib-level members in `docs/api/WaypointArrow/members-1.1.json`, the descriptor's
fields and the instance's members in [its document](WaypointArrow/version-1.1-docs.md)): the waypoint arrow with
its settings rows (`WaypointArrowSettings.lua`), moved out of Ka0s Character Ledger. None gets a row here yet. **Its
one consumer is Ka0s Character Ledger**, adopted on its round-8 plan row R8-5 (`modules/WaypointArrow.lua`, an
adapter that calls `New`, `ConfigureFrom`, `SetTarget`, `Clear`, `ShowSample` / `HideSample`, `SetPosition`, `IsShown`
and `Update` on the instance and `SettingsRows` on the lib, in place of its own arrow and art), so the major's verdict
is *one* when the census next counts it. The owner accepted the one-consumer promotion on 2026-11-14 (`CLAUDE.md`, *Documented
deviations*). DebugLogDiagnostics minor 10 names the major on the report's `LibKa0s running:` line and moves no
member.

**v1.96.0, not in the census (2026-11-13).** The release adds a major,
`LibKa0s-Callout-1.0` (its twenty-five lib-level members in `docs/api/Callout/members-1.1.json`, the
descriptor's eight fields and the instance's twenty-six members in [its document](Callout/version-1.1-docs.md)),
the center-screen call-out with its settings section (`CalloutSettings.lua`), built for Ka0s Combat
Trail's race countdown ([#85](https://github.com/tusharsaxena/LibKa0s/issues/85)). None gets a row
here yet. **No host has adopted it.** Combat Trail (its re-vendor replaces the race countdown, its cue
sounds and their settings with one instance) is its one planned consumer, **pending**, so the
major's verdict is *zero — planned at v1.96.0* until Combat Trail calls `Callout:New` (the owner's
rulings of 2026-11-13, `docs/superpowers/plans/2026-11-13-callout.md`).
DebugLogDiagnostics minor 9 names the major on the report's `LibKa0s running:` line and moves no
member.

**v1.88.0, not in the census (2026-11-05).** Toast minor 4 adds the stack: the optional descriptor
fields `stack`, `stackGrow` and `stackGap`, the lib-level `STACK_GAP` and the instance members `SetStack`, `Visible` and
`FrameFor` ([its document](Toast/version-4-docs.md)). Ka0s Drop Watcher is the one planned consumer (its issue #14: `stack`,
`stackGrow` and `SetStack` behind its settings rows); Ka0s DPS Race stays one toast at a time and passes none of them. They
get no rows until the next run, when Drop Watcher's re-vendor has landed.

**v1.87.0, not in the census (2026-11-05).** Widgets minor 23 adds `W.ContextMenu`'s cascading menus: the row options
`submenu`, `radio` and `selected` and the open's `opts.check` ([its document](Widgets/version-23.5.12.6.7.5-docs.md)). No lib-level
member moves, so `docs/api/Widgets/members-23.5.12.6.7.5.json` lists the same surface as minor 22's. **No host passes them yet.**
Outfitter Reborn is the intended consumer (`core/WidgetsSetup.lua`'s `NS.OpenMenu`, its outfit menu's Key binding, Title,
Bank and Automation levels; OutfitterReborn `docs/superpowers/plans/2026-11-05-smoke-round-2.md`, Task 3.1), so the
options' verdict is *zero — planned at v1.87.0* until it re-vendors. They get no rows until the next run.

**v1.86.0, not in the census (2026-11-04).** The release adds a major,
`LibKa0s-IconBrowser-1.0` (its twelve lib-level members in
`docs/api/IconBrowser/members-1.1.1.json`, the `spec` fields, the tab descriptor's fields and the
browser's members in [its document](IconBrowser/version-1.1.1-docs.md)), promoted from Ka0s Quick
Comms' icon browser for Quick Comms and Outfitter Reborn (OutfitterReborn
`docs/superpowers/plans/2026-11-04-sheet-window-feedback.md`, M1). None gets a row here yet. **No host
has adopted it.** Quick Comms (its re-vendor turns `settings/IconBrowser.lua` into the adapter that
calls `IB:New`) and Outfitter Reborn (its outfit icon picker) are its two intended consumers, both
**pending**, so the major's verdict is *zero — planned at v1.86.0* until both call `IB:New`.
DebugLogDiagnostics minor 7 names the major on the report's `LibKa0s running:` line and moves no
member.

**v1.85.0, not in the census (2026-11-01).** Launcher minor 6 adds the optional descriptor
field `owner`, which no host passes: the tooltip reads the skin through `name` on all sixteen, and
`owner` is for a host whose skin owner is not its folder name. It gets no row until the next run.

**v1.85.0, not in the census (2026-11-01).** The owner's rulings of the same day add the skin facade's `S.BarBorder` and `S.HoverArt` (SkinPaintExtras minor 16) and `W.ContextMenu` (Widgets minor 21), and optional arguments on `S.HudFont`, `S.HudShadow`, `S.Mark` and `S.IconBorder`. No host calls them yet, and no public member is retired. `O.__hoverArt` stays private: QuickComms' `settings/IconBrowser.lua:373` is the one host call, and it moves to `S.HoverArt`. They get no rows until the next run.

**v1.85.0, not in the census (2026-11-01).** Toast minor 2 adds the optional descriptor field
`soundFile`, the file alternative to `soundKit`, which no host passes yet. It gets no row until the next run.

**v1.84.0, not in the census (2026-10-31, unreleased).** The release adds a major,
`LibKa0s-Charts-1.0` (`Charts:New` and its nine lib-level members in
`docs/api/Charts/members-1.1.json`, and the context's members in
[its document](Charts/version-1.1-docs.md)), promoted under
[LibKa0s#66](https://github.com/tusharsaxena/LibKa0s/issues/66). None gets a row here yet. **No host
has adopted it.** Ka0s Loot History and Ka0s DPS Race are its two intended consumers and hold their
own copies until their re-vendor, so the major's verdict is *zero — planned at v1.84.0* until both
call `Charts:New`.

**v1.83.0 re-run (2026-10-31).** The first re-run since v1.75.0, with the roster at sixteen. Ninety-eight
exports are new to the table and none leaves. Sixty-four of them were zero to the scan, and eighteen of those are real
calls it cannot see, marked *read by hand*: a host reaches the Skin major's `Color`, `Resolve`, `Token` and
`OnLooksChanged` on the view `Skin:For(owner)` returns, Ka0s Skin Tester reaches `GetOutline` through a guarded local, and
a Toast descriptor goes through each host's `NS.NewToast` seam, so its literal is not beside `:New(`. The other forty-six
are documented. Among the older rows, `height` and `width` on Widgets, `BANNER_H` and `LSMValues` on Options and six
Sim members rose to consumed with their new hosts. `Options.RenderSchema` left the zero set with its first host call, in
Ka0s Skin Tester. `CountOffDefault` (Schema) fell to thin (1) and `PageBanner` (Options) to thin (2): the other hosts' hits
are stubs or comments. `applySkin` on Widgets and DebugLog fell to zero, because every host left it at the skinning
rollout for the skin owner path, so the two rows are documented rather than retired. The nine rows the page carried as
*planned at v1.77.0* are measured now, and the Sim `by-hand` rows carry KickCD's and MultiMeters' sites. The entries
below stay as the record of what each release added.

**v1.85.0, not in the census (2026-11-01).** The release adds the skin facade's `S.BarGloss` and `S.HudFont` (SkinPaintExtras minors 14 and 15) and `Skin.FollowOnce` (Skin minor 14), for the flips of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`. No host calls them yet, and no public member is retired. The stamp and its numbers stand until the next census re-run measures them.

**v1.83.0, first recorded (2026-10-31).** The release adds Options' `Ka0sMedia_*` AceGUI picker types
(`OptionsMedia.lua`, new at minor 1), an unregistered `LSM30_*` row's fall back to them (OptionsWidgets
minor 38; from minor 41, at v1.84.0, every `LSM30_*` row draws them, registered or not), thirteen more faces (Media minor 11) and `"hud"` as `Skin.OUTLINE_DEFAULT` (Skin minor 10). No
public member is retired. What each host owes on re-vendor is the CHANGELOG's v1.83.0 *What a consumer
owes* and each document's. The addons adopted them in Ka0sAddonsCommonTasks
`docs/2026-10-31-FONT_PICKERS_AND_SKIN_FACES/`'s M2, and the re-run above measures them.

**v1.82.0, not in the census (2026-10-30).** The release adds Skin's font outline mode
(`Skin:GetOutline`, `Skin:SetOutline`, `OUTLINE_MODES`, `OUTLINE_DEFAULT`; Skin minor 9) and the paint
helpers `S.FontFlags` and `S.HudFontSize` (SkinPaintExtras minor 7), Options' `O.SkinVerb` and `shownWhen`'s
`any` form (`OptionsSwitch.lua`, new at minor 1), Widgets' `DRAG_HANDLE.FIT_SLACK` and the drag
handle's `spec.onRefit` (WidgetsDragHandle minor 8), and the test kit's display-glyph guard
(`Kit.assertDisplayGlyphs`, revision 45). What each host owes on re-vendor is the CHANGELOG's
v1.82.0 *What a consumer owes* and each document's. None gets a row here yet, and the v1.75.0 stamp
and its numbers stand: the addons adopt them in Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/`'s M2, and the next census re-run measures them.

**v1.81.0, not in the census (2026-10-30).** The release adds Skin's `Skin:DrawsKey` (Skin minor 8),
the public form of v1.80.0's internal `__DrawsKey`, and `S.PageButton`'s `opts` (SkinPaintControls
minor 10). It retires v1.80.0's `opts.stockDefault` (SkinPaint minor 12): the key is ignored, so a
consumer that passes it (Ka0s Quick Comms, DpsRace's custom box in `modules/Hud_States.lua`, Ka0s Skin
Tester) paints the Ka0s look under Ka0s Default until it drops the key. What each host owes on
re-vendor is the Skin and Widgets documents' *What a consumer owes*: drop `stockDefault`, handle a nil
`hud.font` / `hud.outline` while fonts are ignored (Skin minor 8), name a `ResetToSkin` companion or
pass `{ companions = true }` before dropping a seeding workaround, and give a reorder list on a
window `panel = false` (WidgetsReorder minor 3). The skin picker (OptionsSkinPicker minor 2) titles its window
`SKIN_PICKER_STRINGS.TITLE`, "Choose a skin", where `TITLE_FOR` named the addon, and puts the
addon's label on its own line, `frame.ownerLabel`. `Core.MakeResizable` takes `opts.owner` (Core
minor 14), a registered skin owner whose `icon.grip` tints the grip; the library's own windows pass
theirs, and a host's own resizable window may. None gets a row here yet, and the v1.75.0 stamp and its numbers stand: the
addons adopt them in Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/`'s M2, and the
next census re-run measures them.

**v1.80.0, not in the census (2026-10-29).** The release adds Skin's `Skin:AliasAceType` (SkinAce
minor 4) and three opt-in surfaces with no member of their own: `RegisterOwner`'s `tokens` (owner
tokens, Skin minor 7, with `S.Text` given a token name, SkinPaintExtras minor 5), the primitives'
`opts.tokens` slot remap and `opts.stockDefault`, plus the icon border family's two tokens (SkinDefs
minor 15, drawn by `S.IconBorder`'s `fromSkin`) and `O.BorderGroup`'s `fromSkin = "icon"`
(OptionsCompose minor 13). None gets a row here yet, and the v1.75.0 stamp and its numbers stand: the
fourteen addons of Ka0sAddonsCommonTasks `docs/2026-10-29-SKINNING_ROLLOUT/` adopt them in its M2, and
the census re-run after that pass measures them with v1.78.0's and v1.79.0's exports.

**v1.79.0, not in the census (2026-10-28).** The skin half of the release adds Skin's
`Skin:GetOverride` and `Skin:SetOverride` with `Skin:WriteChoice`'s `media` (Skin minor 6), the facade
primitive `S.BarTexture` (SkinPaintExtras minor 4), the Options instance members `SkinPicker` and
`HideSkinPicker` with the lib-level `SKIN_PICKER_STRINGS` (OptionsSkinPicker minor 1),
`OpenOptionsPanel`'s `pageKey` (OptionsRegistry minor 4), seven `APPEARANCE_STRINGS` keys
(OptionsAppearance minor 3) and the Media catalog's Oxanium faces and eight generated bars (Media
minor 9). None gets a row here yet, and the v1.75.0 stamp and its numbers stand: LootHistory and
Ka0s Skin Tester adopt them (`LH-01` and `ST-01` of Ka0sAddonsCommonTasks
`docs/2026-10-28-SKIN_OVERRIDES_AND_PICKER/`), and the other consumers at the skinning adoption pass,
whose census re-run measures them all at once. The Toast half adds a major,
`LibKa0s-Toast-1.0` (`Toast:New` and seven lib-level constants in
`docs/api/Toast/members-1.json`, and the fifteen instance members of
[its document](Toast/version-1-docs.md)), promoted under
[LibKa0s#60](https://github.com/tusharsaxena/LibKa0s/issues/60). None gets a row here yet, and the
v1.75.0 stamp and its numbers stand. **No host has adopted it.** Its two intended consumers are
named so the re-run knows where to look: Ka0s DPS Race (its new-best toast, DpsRace#5, vendoring
`Toast.lua` alone beside its v1.77.0 copy until its next full re-vendor) and Ka0s Drop Watcher (its
upgrade toast, `modules/Toast.lua`, which keeps its content, qualification and combat hold). Ka0s
DPS Race is not on the roster this census measured, so its first measurement is also its first
appearance here. Both are `library-stack-§7`'s two consumers; until both call `Toast:New`, the
major's verdict is *zero — planned at v1.79.0*.

**v1.78.0, not in the census (2026-10-25).** The release adds a major, `LibKa0s-Skin-1.0`
(its members in `docs/api/Skin/members-5.13.10.3.8.1.3.json`), the Options instance members
`AppearanceTab` and `AppearanceRows` with the lib-level `APPEARANCE_STRINGS` (OptionsAppearance minor
1), Skin's `Skin:OwnerLabel` and `Skin:WriteChoice`, the Appearance tab's Scope pair `Skin:GetIgnore` and
`Skin:SetIgnore` (Skin minor 5, 2026-10-27), an `owner` option on every Widgets constructor,
`ApplySkin`'s `owner` (Core minor 13), the media pickers' `fromSkin` (OptionsCompose minor 12), the
`skinValue` row field (OptionsWidgets minor 35), `series[i].colorIndex` (WidgetsLineChart minor 4) and
the Media catalogs `BORDERS` / `BACKGROUNDS` with their readers (Media minor 6). None gets a row
here yet, and the v1.75.0 stamp and its numbers stand: in leg 1 of Ka0sAddonsCommonTasks
`docs/2026-10-25-SKINNING/` only LootHistory re-vendors and adopts (its `LH-*` items), and the other
consumers adopt at leg 2, whose census re-run measures them all at once.

**v1.77.0 rows, planned and not measured (2026-10-24).** Eight rows are added without a re-run, and
the v1.75.0 stamp stands: Options `KeybindingsTab`, `KeybindRows` and `KEYBINDS_UNCHANGED`
(OptionsKeybinds minor 2) and `StrataTooltip` (OptionsCompose minor 8), all instance members;
Core `lib.RaiseStaticPopups` (Core minor 12), which the library's own three tool windows call; and
the `DragHandle` spec fields `level` and `ignoreParentAlpha` with the handle method `ApplyLevel`
(WidgetsDragHandle minor 5). Their adopters are planned, not measured: each row's verdict is
*zero — planned at v1.77.0* until the adopting items of that run's M2 land and the census is
re-run, which sets the measured verdict. `lib.KEYBIND_STRINGS` (OptionsKeybinds minor 1), the one
other public name v1.77.0 adds, gets no row until that re-run, since no adopter reads it by name
(a host passes `spec.strings`).

**v1.77.0's settings-layout extension, planned and not measured (2026-10-24).** One row is added the
same way, Options `ResetAllTooltip` (OptionsCompose minor 11, an instance member), with its adopters
in M3 of Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`: the seven General pages
whose header Defaults is the global reset (BankLedger, DropWatcher, LootHistory,
PremadeGroupsFilterExtension, PrettyChat, QuickComms and WhatGroup). The row first named MultiMeters
as an eighth, but its General Defaults is a page reset and does not adopt it; the row was corrected
from each addon's master on 2026-10-24. The rest of that extension is new fields on
existing exports, so it amends rows rather than adding them: `MasterControls` gains `notes`,
`resetPositionTooltip` and `lockIsPreview` (OptionsCompose minor 9) with the *Master opacity* label
and the frameless packing, and `BarGroup`, `FontGroup`, `BorderGroup` and `ColorPair` gain
`tooltips` (minor 10). Each amended row keeps its v1.75.0 verdict, which counts calls of the export
and not of its fields.

**v1.75.0 re-run (2026-10-23).** Seventy exports are new and none leaves. `O.__releaseChrome`,
which OptionsTabs minor 9 stops exporting
([#45](https://github.com/tusharsaxena/LibKa0s/issues/45)), never had a row here: the scan
enumerates through `Kit.publicMembers`, which drops a `__` member, so its going changes no row. The
new rows, each read from the code:

- **`LibKa0s-Glow-1.0`** (new, [#56](https://github.com/tusharsaxena/LibKa0s/issues/56)):
  `lib.Start` and `lib.Stop` are consumed (3), by DropWatcher, KickCD and Quick Comms, each through
  its `NS.GlowLib` seam (`core/GlowSetup.lua`), drawing in `modules/Glow.lua` (DropWatcher, Quick
  Comms) and `modules/IconGrid_Render.lua` (KickCD).
- **`LibKa0s-Sim-1.0`** (new, [#54](https://github.com/tusharsaxena/LibKa0s/issues/54)): 61
  exports. `lib.NewSeam` and `lib.New` are consumed (3), by BankLedger, DropWatcher and LootHistory.
  Of the 30 instance members (the session's and the seam's), ten are consumed, eleven thin and nine
  zero; of the 28 descriptor fields, seventeen are consumed, five thin and six zero. Many thin
  instance counts are lower bounds in the way *Method* says: a host that drives a control through
  its `/x sim` verbs reaches it inside the library. Fourteen Sim rows are read by hand (see
  *Method*, step 5).
  **Planned at v1.76.0:** MultiMeters and KickCD become `LibKa0s-Sim-1.0` consumers in the v1.76.0
  run (its M3; MultiMeters#60, KickCD#38), each with its own seam (`Sim:NewSeam`) and session
  (`Sim:New`) lookups, which would make `lib.NewSeam` and `lib.New` consumed (5). The counts above
  stand until those adoptions land and the census is re-run for v1.76.0.
- **`LibKa0s-Widgets-1.0` minor 13**: `lib.SearchBox` is consumed (3), by BankLedger
  (`modules/Browser.lua`), DropWatcher and LootHistory (both through `core/WidgetsSetup.lua`)
  ([#52](https://github.com/tusharsaxena/LibKa0s/issues/52)). `lib.TestStrip` is consumed (4), by
  BankLedger (its browser and its session window), DropWatcher, LootHistory and MultiMeters
  (`modules/Window.lua`); `lib.TEST_STRIP` is consumed (3), by the same hosts but DropWatcher, which
  draws the strip and does not read the constant ([#48](https://github.com/tusharsaxena/LibKa0s/issues/48)).
  **Widgets minor 14** (v1.76.0) adds no member: `TestStrip` gains `opts.kind = "sim"` and the
  read-only `strip.kind`, which BankLedger, DropWatcher, LootHistory, MultiMeters and KickCD are to
  consume in the v1.76.0 run. The counts above stand until those adopters land and the census is
  re-run for v1.76.0.
- **`LibKa0s-Item-1.0` minor 3**: `lib.BonusIDsFromLink` is thin (2), BankLedger and LootHistory,
  the two hosts the promotion named ([#51](https://github.com/tusharsaxena/LibKa0s/issues/51)).
- **`W.StepPanel` has no row.** The release plan expected it to be an export with two in-library
  callers (Perf and Sim). LK-11's spike took outcome B
  ([#53](https://github.com/tusharsaxena/LibKa0s/issues/53)): the renderer is a file-local of
  `SimPanel.lua`, duplicated on purpose with `PerfPanel.lua`'s, and `lib.__StepPanel` is only its
  internal test seam, so there is no public member to count. Its descriptor's fields still appear
  under Sim, because the scan reads every `d.<field>` in a major's files: six are zero, documented,
  and `title` and `check` are consumed (3) by hand, as the host-facing `panel.title` and
  `panel.check`.
- **Never measured before, from v1.72.0 to v1.74.0**: Media's `lib.ICON_SETS` and `lib.IconAuthor`
  are thin (1), Quick Comms (`core/MediaSetup.lua`); Options' `Drawer` (instance) is thin (1) by
  hand, Quick Comms' When tab.

Verdicts moved on existing rows, most of them because the roster grew. `lib.ICONS` (Media) goes
from zero to thin (1): Quick Comms reads it in `core/MediaSetup.lua`. Ten go from thin to
consumed: Core `lib.RGBA` (Quick Comms) and `sink` (descriptor; DropWatcher, Premade Groups Filter
Extension and Quick Comms), Compat `lib.CanAccess` (DropWatcher) and `lib.IsSafeKey` (DropWatcher,
Quick Comms), Bus `NewTarget`, `StandDown` and `StandUp` (DropWatcher, Quick Comms), Item
`lib.LoadItem` (DropWatcher), DebugLog `DebugVerb` (DropWatcher, Premade Groups Filter Extension,
Quick Comms) and Options `RenderField` (Premade Groups Filter Extension). One goes down: Options
`SECTION_HEADING_H` (instance) goes from consumed (3) to thin (1), because BankLedger and
LootHistory stopped reading it when their settings landing pages moved onto the library's builder
(BankLedger `289ba5c`, LootHistory `10ad212`); PanelMaster still reads it. No consumed or thin
export lost its last host.

**v1.71.0 re-run (2026-10-07).** One verdict moved: `lib.Autocomplete` goes from zero (host
duplicate) to thin (2), through BankLedger's search-box seam in `modules/Browser.lua` and
LootHistory's `NS.MakeAutocomplete` seam in `core/WidgetsSetup.lua`. No export is new. The release
adds `ChartMath.ClipSegment`, but the scan counts `lib.ChartMath` as one lib-level export (still
zero, documented), and `Kit.secret` is a test-kit member, outside the census. Hit counts moved on
other rows because the hosts' code changed around them; no other host set changed.

**v1.70.0 re-run (2026-10-07).** One verdict moved: `lib.LINE_CHART` goes from zero to thin (1),
because LootHistory's `core/WidgetsSetup.lua` now reads it. Two exports are new, both from
`WidgetsAutocomplete.lua` minor 1. `lib.Autocomplete` is a **host duplicate** at the tag: the
library list was promoted from LootHistory's Timeline picker, which still hand-rolls it, and the two
named adopters (LootHistory on every tab, BankLedger on its search box) land after the tag on their
plan tasks B2 and C2. The next re-run should find it thin (2). `lib.AUTOCOMPLETE` has no host read
and is kept as the published constants; zero, documented. `WidgetsLineChart.lua` minor 2's
`opts.pxPerPoint` is read off the chart's stored options (`c.__opts.pxPerPoint`), not as
`d.<field>`, so the scan does not enumerate it, and the autocomplete's own `opts` fields are outside
it for the same reason (Method, step 1).

**v1.69.0 re-run (2026-10-06).** No verdict moved. Eleven exports are new, all from
`WidgetsLineChart.lua` minor 1: `lib.LineChart` has one consumer, LootHistory's `NS.MakeLineChart`
seam at `core/WidgetsSetup.lua`, which is the only chart host (thin, 1). `lib.ChartMath` and
`lib.LINE_CHART` have zero host calls and are published for hosts that align decorations to the
chart's mapping; kept. The eight new descriptor fields (`hoverXs`, `integer`, `markers`, `series`,
`xMax`, `xMin`, `yMax`, `yMin`) are read from the data a host hands the chart, which LootHistory
builds in `modules/TimelineModel.lua` and passes through the seam's table, so the scan sees no
literal pass; zero, documented. The v1.66.0 to v1.67.0 table below is unchanged.

Nine exports changed verdict, every one of them through the nine issues the v1.66.0 run filed. No
other verdict moved. Hit counts did move on other rows, because the hosts' code changed around
them.

| Major | Export | v1.66.0 | v1.67.0 | Consumers now | Through |
|---|---|---|---|---|---|
| Core | `lib.MakeResizable` | zero, host duplicate and suspect shape | consumed (3) | BankLedger, LootHistory, MultiMeters | BankLedger#21, LootHistory#33, MultiMeters#58; the lock gate is Core 10 (#41) |
| Core | `lib.SECRET` | zero, host duplicate | consumed (3) | AbsorbTracker, KickCD, MultiMeters | AbsorbTracker#33, KickCD#36, MultiMeters#58 |
| Slash | `lib.SplitVerb` | zero, host duplicate | consumed (3) | AbsorbTracker, ConsumableMaster, KickCD | AbsorbTracker#33, ConsumableMaster#44, KickCD#36 |
| Slash | `lib.FindCommand` | zero, host duplicate | thin (2) | ConsumableMaster, KickCD | ConsumableMaster#44, KickCD#36 |
| Slash | `lib.CommandRows` | zero, host duplicate | thin (2) | ConsumableMaster, KickCD | ConsumableMaster#44, KickCD#36 |
| Slash | `lib.ProfileNames` | zero, host duplicate | thin (1) | AbsorbTracker | AbsorbTracker#33 |
| Options | `PADDING_X` (instance) | zero, host duplicate | thin (1) | PanelMaster | PanelMaster#56 |
| Options | `addonName` (descriptor) | zero, suspect shape | consumed (11) | all 11 | #42 (OptionsIdList 3) |
| Options | `lib.LAYOUT` | zero, host duplicate | zero, kept, documented | none | KickCD#36 deleted its two copies of internal header keys rather than re-reading them, so no duplicate is left |

## Method

**The v1.129.0 run** used a copy of the v1.83.0 tool kept beside its output, in
`Ka0sAddonsCommonTasks/docs/2026-12-08-COLLECTION_SWEEP/plan-data/census-v1.129.0/`, with six changes recorded in its
header and nothing else:

- **Instance locals.** `INSTANCE` gains the method tables a major copies onto, or hands back as, its instance:
  `METHODS` for Callout, WaypointArrow and Toast, `METHODS` and `PREVIEW_METHODS` for Feed, `methods` and `R` for
  Verdict, `Ctx` for Charts, `Browser` and `Lease` for IconBrowser, `B` for TooltipBlock, `Methods` and `Handle` for
  Widgets (the bar and the autocomplete handle), and `win` for Export. Each list is read only in that major's own files,
  so TooltipBlock's `B` cannot collide with Bus's.
- **Constructor names.** Receiver learning and the descriptor-literal rule take any `New*` (Sim's `NewSeam`, Pool's
  `NewKeyed`, TooltipBlock's `NewBlock`), Export's `Window` and IconBrowser's `Lease`, not `:New(` alone. This closes
  the Sim seam blind spot step 5 describes.
- **Descriptor locals.** Each major names the locals whose fields count as its descriptor: `d` by default, `spec` for
  TooltipBlock and IconBrowser, `host` for Verdict and Charts, `d` and `desc` for Export.
- **Descriptor position.** Each major names which constructor argument is the descriptor: the first by default, the
  second for `Charts:New(content, host)`. Arguments are walked on the call's own line.
- **Host constructor wrappers.** A host function of one parameter whose body returns `<receiver>:New*(<that
  parameter>)` (Combat Trail's `NS.NewCallout(d)`, Drop Watcher's `NS.NewToast(d)`) is learned as a constructor of that
  major, so what it returns is an instance and the table literal handed to it is a descriptor literal.
- **Host getters.** A host function of no parameters whose body is `return <expr>`, where `<expr>` is a LibStub lookup
  or a known receiver (Drop Watcher's `engine()`, Character Ledger's `blockLib()`, Loot History's `NS.ExportLib()`), is
  learned as a receiver, so `engine():ScoreFor(` and `local X = NS.ExportLib()` resolve.

The roster read is unchanged; the run printed the twenty-one folders it read before scanning. The steps below are the
v1.83.0 method, as amended by these six changes. The blind spots that remain are the ones step 5 and the last paragraph
name, plus a holder the scan still does not learn: a table slot (`feeds[fid]`), a field (`cell.bar`,
`self._autocomplete`, `self.ctx`, `A.toast`), a function body longer than one `return` (`C.TipBlock()`,
`WP.Instance()`), a getter that takes an argument (`lib("LibKa0s-Core-1.0")`), a reader handed on as a parameter
(`R.Get`, `ctx.recipes`), a constructor called with a table and no parentheses (`NS.NewToast{...}`), and a descriptor
handed through a call (`NS.ChartsHost()`, `IB.Lease(spec())`) or set field by field on a wrapper's `opts`.

**The v1.83.0 run** used the v1.75.0 copy of the tool unchanged, with the sixteen-addon roster it reads from `ADDONS.md`,
and rendered with `census-render.lua table|zero|doclines . v1.83.0 16`. Its data, `summary.tsv`, `hits.tsv` and the carried
`verdicts.tsv`, is in `Ka0sAddonsCommonTasks/docs/2026-10-31-FINDINGS_REMEDIATION/plan-data/census-v1.83.0/`.

The tool is `Ka0sAddonsCommonTasks/docs/2026-10-02-LIBKA0S_CENSUS_ADOPTION/plan-data/census.lua`
(pure Lua 5.1), copied from the v1.66.0 run with its logic unchanged. **The v1.75.0 run** used a
copy of it kept beside its output, in
`Ka0sAddonsCommonTasks/docs/2026-10-22-LIBKA0S_ISSUES_45_58/plan-data/census-v1.75.0/` (the
2026-10-02 bundle is frozen, so nothing was written into it), with two changes recorded in its
header and nothing else: the roster fix the v1.71.0 run made in a scratch copy (below), and
`LibKa0s-Sim-1.0`'s two instance locals, `sim` (what `lib:New` returns) and `seam` (what
`lib:NewSeam` returns). Its raw output is `summary.tsv` and `hits.tsv` there; the hand-read
verdicts are `verdicts.tsv`, carried from v1.70.0 with the rows for every new zero and every
by-hand verdict added, and the issues the v1.66.0 run filed are `issues.tsv`. The tables on this
page are rendered from those files by the `census-render.lua` beside them, which differs from the
2026-10-02 renderer in two ways: the roster size is an argument (`all 14`, not `all 11`), and a
verdict row's `hand_hosts` column overrides the scan's host set (step 5). The v1.70.0 and v1.69.0
data stay in the 2026-10-02 bundle and the v1.66.0 data in
`docs/2026-10-01-GITHUB_ISSUE_PASS/plan-data/census/`.

**The v1.71.0 run** used the same tool with one fix to its roster read: WowAddonStandards v2.77.0
turned `ADDONS.md`'s Folder column from links into plain code text, and the tool's row pattern
required the link, so unpatched it searched no files at all. The patched pattern takes either form.
The fix was made to a scratch copy, so the tool beside the v1.70.0 data still carries the old
pattern; its raw output was not kept beside it, and the v1.70.0 `verdicts.tsv` carried forward
unchanged, as no hand-read verdict moved (the one moved verdict is mechanical: a zero-consumer
export gained hosts).

1. **What is enumerated.**
   - *lib*: every member of each major's live library table, loaded through this repo's mock
     exactly as `tools/gen-api-members.lua` does and filtered by the same `Kit.publicMembers` rule.
     These are the `members-*.json` entries.
   - *instance*: every public member a major's own files define on what `lib:New` returns, found
     statically as `function R.X(`, `function R:X(` or `R.X =`, where `R` is the major's instance
     local (`Sl`, `D`, `O`, `P`, `S`, `B`, `LC`, `Lb`, and Sim's two, `sim` and `seam`).
   - *descriptor*: every field a major's files read as `d.<field>`, outside comments.

   A field read through another name (Schema's `format` and `debug`, for example) is outside this
   definition and is not counted.
2. **What is searched.** Every git-tracked `.lua` file of the sixteen addons, excluding `libs/` and
   `tests/_kit/`: 2033 files at v1.83.0 (1575 across fourteen at v1.75.0, 1135 across eleven at v1.71.0).
3. **How a hit is classified.**
   - **call** is a member access `X.Name` / `X:Name` whose receiver `X` is known to hold that
     major's library table or one of its instances. Receivers are learned per addon from
     `LibStub("LibKa0s-<M>-1.0")` assignments, `<receiver>:New(` results and plain aliases of
     either. A one-line forwarder (`function DL.ShowCopy() D:ShowCopy() end`) counts as a call.
   - **name-only** is an access whose receiver does not resolve: `self:Stop()`, a parameter, or
     another table's member of the same name. It is listed for a reader and never counted.
   - **def** is a host definition of the same name.
   - **stub** is a hit inside a degradation block (`if not <libVar> then ... end`, or the `else`
     arm of `if <libVar> then`).
   - **test** is any hit under `tests/`.

   String literals and comments never count.
4. **Descriptor fields count only where passed.** A field counts when it is a top-level key of the
   table literal handed to `<receiver>:New(` (or `CopyWindow(`), or of the table that a named
   argument is assigned in the same file. A grep for a bare key finds locals: the 2026-08-02 audit
   counted `skin` as consumed on the strength of a local in BankLedger's session window.
5. **What was read by hand.** Every zero-consumer export, every name-only hit standing between an
   export and a zero verdict, and the thin descriptor fields. A **host duplicate** is a host
   implementation of the same behavior, whatever it is called. `lowerFirst` is `SplitVerb`, and a
   hand-built 16x16 size-grabber grip is `MakeResizable`. The tool cannot find those. They were
   found by reading each export's contract and searching the hosts for the behavior.

   **From v1.75.0 a hand-read verdict can override the scan's host set**, and thirty-three do, each
   marked *read by hand*; the raw class counts in the row stay as the scan measured them. Two scan
   blind spots surfaced with the Sim major. A host reaches the seam only through
   `NS.SimSeam = Sim:NewSeam(...)`, and the scan learns instances from `:New(` alone, so every seam
   call is name-only: `Live` and `SetProvider` are consumed (3) and `Keys` thin (2) by hand. The
   same blind spot covers Options' `Drawer`, which Quick Comms calls as `H().Drawer(ctx, ...)` on
   the Options instance `H()` returns, so it is thin (1) by hand. A field nested under a descriptor
   sub-table is not enumerated, so Sim's `title` and `check`, which every host passes as
   `panel.title` and `panel.check`, are consumed (3) by hand. The other way round, BankLedger's Sim
   degradation stubs (`core/SimSetup.lua:76-91`, host contract H9) are plain assignments the
   stub-block detector does not recognize, so they scored as calls: `Run`, `Pause`, `Resume`,
   `Restart`, `RefreshPanel` and `TogglePanel` are zero by hand, and `HidePanel`, `IsPanelShown`
   and `ResetPanelPosition` thin (1), DropWatcher's real calls alone.

Three limits, plus the two blind spots above. A host that reaches an instance only through a function parameter registers as
name-only, so a **thin** count is a lower bound. A name shared by several majors (`New`, `STRINGS`)
is resolved per receiver, not per name. A function's options table is not a descriptor, so
`MakeResizable`'s `opts` fields (`canResize`, `onResizeStop` and `gripParent` from Core 10) are not
counted on their own.

## The zero-consumer set

*Evidence* is the hand-read finding: where the duplicate lives, why nothing calls the export, or
where a deliberate copy records its reason. *Hits by class* is the tool's raw count.

| Major | Export | Evidence | Hits by class | Verdict |
|---|---|---|---|---|
| Core | `lib.HasSettings` | no host calls it; the library's own suite (tests/test_header_buttons.lua) is its only reader | call 0 | zero — kept, documented |
| Core | `lib.RegisterSettingsOpener` | internal only: called by Launcher:New for every host | call 0 | zero — kept, documented |
| Core | `Hide` (descriptor) | scan artifact; `d` there is a texture, not a descriptor | call 0 | zero — kept, documented |
| Tooltip | `lib.CLOSE_STRINGS` | internal only: read by `lib.CloseTip` (Tooltip.lua:686, line re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Tooltip | `lib.GroupOf` | internal only; DropWatcher's `RT.GroupOf` (modules/RowTooltip.lua:101) is its own resolver for its docked panels, handed to `PlaceBeside` as an explicit group, not a copy of this one | call 0 · name-only 3 · def 2 · test 16 | zero — kept, documented |
| Tooltip | `lib.SetCloseTip` | no host calls it; the library's own suite is its only caller | call 0 | zero — kept, documented |
| TooltipBlock | `lib.RULE_INSET` | internal only: read at `TooltipBlock.lua:648` | call 0 · name-only 1 · test 1 | zero — kept, documented |
| TooltipBlock | `lib.RULE_TEXTURE` | internal only: read at `TooltipBlock.lua:640` | call 0 · name-only 3 · test 1 | zero — kept, documented |
| TooltipBlock | `lib.RULE_TOKEN` | internal only: read at `TooltipBlock.lua:646` | call 0 | zero — kept, documented |
| TooltipBlock | `Color` (instance) | internal only: read at `TooltipBlock.lua:504` | call 0 · name-only 176 · def 7 · stub 22 · test 487 | zero — kept, documented |
| TooltipBlock | `Held` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 3 · def 2 · test 89 | zero — kept, documented |
| TooltipBlock | `Hung` (instance) | no host calls it; the library's own suite is its only reader | call 0 · test 9 | zero — kept, documented |
| TooltipBlock | `ResetWidth` (instance) | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| TooltipBlock | `RuleOf` (instance) | no host calls it; the library's own suite is its only reader | call 0 · test 20 | zero — kept, documented |
| TooltipBlock | `Unmark` (instance) | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| Role | `lib.TALENT_GROUP_ROLE` | internal only: read through its local alias | call 0 | zero — kept, documented |
| Lifecycle | `Hold` (instance) | stubs only (18 stub lines across 6 hosts) | call 0 · name-only 6 · def 6 · stub 38 · test 180 | zero — kept, documented |
| Lifecycle | `PrintHolds` (instance) | stubs only | call 0 · stub 19 · test 6 | zero — kept, documented |
| Lifecycle | `Release` (instance) | stubs only; the 7 name hits are other tables' `Release` | call 0 · name-only 26 · def 11 · stub 37 · test 240 | zero — kept, documented |
| Lifecycle | `name` (instance) | instance data field | call 0 · name-only 1367 · def 10 · stub 336 · test 16551 | zero — kept, documented |
| Schema | `lib.STRINGS` | no host reads the table by name | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| ForeverDB | `lib.TrainerSpells` | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| ForeverDB | `lib.VendorPrice` | no host calls it; the library's own suite is its only reader | call 0 · def 2 · test 1 | zero — kept, documented |
| ForeverDB | `lib.WorldToMap` | internal only: read at `ForeverDB.lua:747` | call 0 | zero — kept, documented |
| Recipes | `build` (descriptor) | scan artifact; `d` there is `lib.__data`, not a descriptor | call 0 | zero — kept, documented |
| Recipes | `rows` (descriptor) | scan artifact; `d` there is `lib.__data`, not a descriptor | call 0 | zero — kept, documented |
| Verdict | `lib.CLIENTS` | internal only: read at `Verdict.lua:181` | call 0 · test 11 | zero — kept, documented |
| Verdict | `lib.Reads` | internal only: read at `Verdict.lua:149` | call 0 · stub 1 · test 12 | zero — kept, documented |
| Verdict | `lib.VerdictModeFor` | internal only: read at `Verdict.lua:219` | call 0 · def 1 | zero — kept, documented |
| Verdict | `BagItemLevelQuality` (instance) | internal only: read at `VerdictFacts.lua:173` | call 0 · def 1 | zero — kept, documented |
| Verdict | `BagItemLink` (instance) | internal only: read at `VerdictGear.lua:189` | call 0 · name-only 4 · def 2 · test 3 | zero — kept, documented |
| Verdict | `BagSlotCount` (instance) | internal only: read at `VerdictGear.lua:188` | call 0 · name-only 4 · def 2 · test 3 | zero — kept, documented |
| Verdict | `CanRequestItemLoad` (instance) | internal only: read at `VerdictFacts.lua:436` | call 0 | zero — kept, documented |
| Verdict | `CanRequestSpellLoad` (instance) | internal only: read at `VerdictFacts.lua:339` | call 0 | zero — kept, documented |
| Verdict | `Changed` (instance) | internal only: read at `VerdictCollect.lua:270` | call 0 · name-only 59 · def 9 · test 54 | zero — kept, documented |
| Verdict | `Client` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 · test 45 | zero — kept, documented |
| Verdict | `CollectionsChanged` (instance) | internal only: read at `VerdictCollect.lua:276` | call 0 | zero — kept, documented |
| Verdict | `Config` (instance) | internal only: read at `VerdictGear.lua:447` | call 0 · name-only 83 · def 9 · test 87 | zero — kept, documented |
| Verdict | `Debug` (instance) | internal only: read at `Verdict.lua:234` | call 0 · name-only 1116 · stub 82 · test 706 | zero — kept, documented |
| Verdict | `DebugOnce` (instance) | internal only: read at `VerdictScore.lua:346` | call 0 · name-only 52 · def 3 · stub 35 · test 46 | zero — kept, documented |
| Verdict | `Events` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 5 · def 1 · test 42 | zero — kept, documented |
| Verdict | `GetDetailedItemLevel` (instance) | internal only: read at `VerdictFacts.lua:193` | call 0 · name-only 3 · def 1 · test 3 | zero — kept, documented |
| Verdict | `GetItemInfo` (instance) | internal only: read at `VerdictFacts.lua:191` | call 0 · name-only 47 · def 4 · test 172 | zero — kept, documented |
| Verdict | `GetItemSpecs` (instance) | internal only: read at `VerdictFacts.lua:279` | call 0 | zero — kept, documented |
| Verdict | `GetItemStats` (instance) | internal only: read at `VerdictFacts.lua:273` | call 0 · test 14 | zero — kept, documented |
| Verdict | `GetItemUniqueness` (instance) | internal only: read at `VerdictFacts.lua:238` | call 0 · test 1 | zero — kept, documented |
| Verdict | `GetItemUpgradeInfo` (instance) | internal only: read at `VerdictFacts.lua:228` | call 0 · def 1 · test 6 | zero — kept, documented |
| Verdict | `GlobalString` (instance) | internal only: read at `VerdictReads.lua:95`, through `lib.Reads` (the default reads' own `globalString`), not through an instance's `v.R` | call 0 · name-only 7 · def 1 · test 16 | zero — kept, documented |
| Verdict | `InventoryItemLevel` (instance) | internal only: read at `VerdictGear.lua:136` | call 0 · name-only 1 · def 2 · test 5 | zero — kept, documented |
| Verdict | `InventoryItemLink` (instance) | internal only: read at `VerdictGear.lua:129` | call 0 · name-only 11 · def 3 · test 25 | zero — kept, documented |
| Verdict | `IsCosmeticItem` (instance) | internal only: read at `VerdictCollect.lua:203` | call 0 · name-only 3 · def 1 · test 15 | zero — kept, documented |
| Verdict | `IsItemBindToAccount` (instance) | internal only: read at `VerdictFacts.lua:288` | call 0 · test 3 | zero — kept, documented |
| Verdict | `IsItemBindToAccountUntilEquip` (instance) | internal only: read at `VerdictFacts.lua:286` | call 0 · test 2 | zero — kept, documented |
| Verdict | `IsSecret` (instance) | internal only: read at `VerdictFacts.lua:223` | call 0 · name-only 276 · def 1 · test 137 | zero — kept, documented |
| Verdict | `IsStoodDown` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 433 · def 20 · stub 2 · test 303 | zero — kept, documented |
| Verdict | `IsToy` (instance) | internal only: read at `VerdictCollect.lua:210` | call 0 | zero — kept, documented |
| Verdict | `ItemClassRestriction` (instance) | internal only: read at `VerdictFacts.lua:258` | call 0 | zero — kept, documented |
| Verdict | `ItemEquipLoc` (instance) | internal only: read at `VerdictGear.lua:181` | call 0 · name-only 2 · def 1 · test 6 | zero — kept, documented |
| Verdict | `ItemIDFromLink` (instance) | internal only: read at `VerdictFacts.lua:224` | call 0 · name-only 20 · def 5 · test 36 | zero — kept, documented |
| Verdict | `ItemOpens` (instance) | internal only: read at `VerdictCollect.lua:211` | call 0 | zero — kept, documented |
| Verdict | `ItemPrimaryStats` (instance) | internal only: read at `VerdictFacts.lua:274` | call 0 | zero — kept, documented |
| Verdict | `ItemUseText` (instance) | internal only: read at `VerdictFacts.lua:253` | call 0 · def 1 · test 3 | zero — kept, documented |
| Verdict | `JudgeFacts` (instance) | internal only: read at `VerdictGear.lua:476` | call 0 · test 1 | zero — kept, documented |
| Verdict | `LoadItem` (instance) | internal only: read at `VerdictFacts.lua:419` | call 0 · name-only 7 · def 3 · test 26 | zero — kept, documented |
| Verdict | `MountCollected` (instance) | internal only: read at `VerdictCollect.lua:227` | call 0 | zero — kept, documented |
| Verdict | `MountFromItem` (instance) | internal only: read at `VerdictCollect.lua:206` | call 0 | zero — kept, documented |
| Verdict | `OnGearDeferEnd` (instance) | internal only: read at `VerdictGear.lua:532` | call 0 | zero — kept, documented |
| Verdict | `OnGearEvent` (instance) | internal only: read at `VerdictGear.lua:515` | call 0 | zero — kept, documented |
| Verdict | `PawnClassScales` (instance) | internal only: read at `VerdictScore.lua:266` | call 0 | zero — kept, documented |
| Verdict | `PawnCustomScale` (instance) | internal only: read at `VerdictScore.lua:282` | call 0 | zero — kept, documented |
| Verdict | `PawnIsReady` (instance) | internal only: read at `VerdictScore.lua:355` | call 0 · name-only 3 · def 1 · test 22 | zero — kept, documented |
| Verdict | `PawnItemData` (instance) | internal only: read at `VerdictScore.lua:264` | call 0 | zero — kept, documented |
| Verdict | `PawnItemValue` (instance) | internal only: read at `VerdictScore.lua:267` | call 0 · name-only 1 · def 1 · test 6 | zero — kept, documented |
| Verdict | `PawnScaleForSpec` (instance) | internal only: read at `VerdictScore.lua:243` | call 0 · name-only 1 · def 1 · test 12 | zero — kept, documented |
| Verdict | `PawnUpgradeInfo` (instance) | internal only: read at `VerdictScore.lua:229` | call 0 | zero — kept, documented |
| Verdict | `PawnVisibleScale` (instance) | internal only: read at `VerdictScore.lua:244` | call 0 · name-only 1 · def 1 · test 11 | zero — kept, documented |
| Verdict | `PerfNote` (instance) | internal only: read at `VerdictGear.lua:314` | call 0 · test 2 | zero — kept, documented |
| Verdict | `PerfStart` (instance) | internal only: read at `VerdictGear.lua:311` | call 0 · test 2 | zero — kept, documented |
| Verdict | `PetCollected` (instance) | internal only: read at `VerdictCollect.lua:231` | call 0 | zero — kept, documented |
| Verdict | `PetSpeciesFromItem` (instance) | internal only: read at `VerdictCollect.lua:208` | call 0 | zero — kept, documented |
| Verdict | `PlayerHasTransmog` (instance) | internal only: read at `VerdictFacts.lua:246` | call 0 · test 9 | zero — kept, documented |
| Verdict | `PlayerSpecID` (instance) | internal only: read at `VerdictGear.lua:158` | call 0 · name-only 14 · def 2 · test 41 | zero — kept, documented |
| Verdict | `PlayerTalentTree` (instance) | internal only: read at `VerdictGear.lua:159` | call 0 | zero — kept, documented |
| Verdict | `ProfessionSkillLines` (instance) | internal only: read at `VerdictCollect.lua:218` | call 0 | zero — kept, documented |
| Verdict | `QualityFromLink` (instance) | internal only: read at `VerdictFacts.lua:204` | call 0 · name-only 1 · def 3 · test 9 | zero — kept, documented |
| Verdict | `ReadGear` (instance) | internal only: read at `VerdictGear.lua:313` | call 0 | zero — kept, documented |
| Verdict | `ReadTooltipLine` (instance) | internal only: read at `VerdictReads.lua:227`, through `lib.Reads` (the default `InventoryItemLevel`), not through an instance's `v.R` | call 0 · name-only 2 · def 1 · test 1 | zero — kept, documented |
| Verdict | `RecipeKnown` (instance) | internal only: read at `VerdictCollect.lua:239` | call 0 | zero — kept, documented |
| Verdict | `RequestSpellLoad` (instance) | internal only: read at `VerdictFacts.lua:416` | call 0 | zero — kept, documented |
| Verdict | `ScheduleGear` (instance) | internal only: read at `VerdictGear.lua:123` | call 0 · test 1 | zero — kept, documented |
| Verdict | `SpecName` (instance) | internal only: read at `VerdictSettings.lua:437`, by name through the strip's `read` (a host's `spec.reads`, else `lib.Reads`), not through an instance's `v.R` | call 0 · name-only 9 · def 3 · test 7 | zero — kept, documented |
| Verdict | `TalentTreeNames` (instance) | internal only: read at `VerdictSettings.lua:437`, by name through the strip's `read` (a host's `spec.reads`, else `lib.Reads`), not through an instance's `v.R` | call 0 | zero — kept, documented |
| Verdict | `TierTokenSlot` (instance) | internal only: read at `VerdictFacts.lua:267` | call 0 · test 2 | zero — kept, documented |
| Verdict | `ToyCollected` (instance) | internal only: read at `VerdictCollect.lua:235` | call 0 | zero — kept, documented |
| Verdict | `UnitClass` (instance) | internal only: read at `VerdictGear.lua:151` | call 0 · name-only 24 · def 5 · stub 5 · test 110 | zero — kept, documented |
| Verdict | `UnitLevel` (instance) | internal only: read at `VerdictGear.lua:162` | call 0 · name-only 6 · def 3 · test 75 | zero — kept, documented |
| Toast | `lib.DURATION` | name-only hits are host constants of the same name | call 0 · name-only 5 · test 25 | zero — kept, documented |
| Toast | `lib.HEIGHT` | name-only hits are host constants of the same name | call 0 · name-only 41 · test 122 | zero — kept, documented |
| Toast | `lib.MAX_QUEUE` | name-only hits are host constants of the same name | call 0 · name-only 5 · test 7 | zero — kept, documented |
| Toast | `lib.POINT` | name-only hits are host constants of the same name | call 0 · name-only 4 · stub 6 · test 101 | zero — kept, documented |
| Toast | `lib.STRATA` | name-only hits are host constants of the same name | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Toast | `lib.WIDTH` | name-only hits are host constants of the same name | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Toast | `soundKit` (descriptor) | no host passes it | call 0 | zero — kept, documented |
| Feed | `lib.DROP_FADE` | internal only: read at `FeedModel.lua:414` | call 0 | zero — kept, documented |
| Feed | `lib.ENTER_TIME` | internal only: read at `FeedModel.lua:193` | call 0 | zero — kept, documented |
| Feed | `lib.FADE_TIME` | internal only: read at `FeedModel.lua:195` | call 0 | zero — kept, documented |
| Feed | `lib.GAP` | internal only: read at `FeedModel.lua:180` | call 0 · name-only 97 · test 296 | zero — kept, documented |
| Feed | `lib.HOLD` | internal only: read at `FeedModel.lua:194` | call 0 · name-only 21 · test 54 | zero — kept, documented |
| Feed | `lib.ICON_SIZE` | internal only: read at `FeedModel.lua:182` | call 0 · name-only 2 | zero — kept, documented |
| Feed | `lib.MAX_DT` | internal only: read at `Feed.lua:587` | call 0 | zero — kept, documented |
| Feed | `lib.MAX_QUEUE` | internal only: read at `FeedModel.lua:271` | call 0 · name-only 5 · test 7 | zero — kept, documented |
| Feed | `lib.MERGE_WINDOW` | internal only: read at `FeedModel.lua:198` | call 0 | zero — kept, documented |
| Feed | `lib.NUDGE_LIMIT` | internal only: read at `FeedModel.lua:171` | call 0 | zero — kept, documented |
| Feed | `lib.NUDGE_MAX` | internal only: read at `FeedModel.lua:171` | call 0 · test 2 | zero — kept, documented |
| Feed | `lib.PADDING` | internal only: read at `FeedModel.lua:179` | call 0 · test 1 | zero — kept, documented |
| Feed | `lib.PULSE_TIME` | internal only: read at `FeedModel.lua:493` | call 0 | zero — kept, documented |
| Feed | `lib.ROW_HEIGHT` | internal only: read at `FeedModel.lua:178` | call 0 · name-only 2 · test 4 | zero — kept, documented |
| Feed | `lib.SHOWN` | internal only: read at `FeedModel.lua:176` | call 0 · stub 1 · test 97 | zero — kept, documented |
| Feed | `lib.SHOWN_MAX` | internal only: read at `FeedModel.lua:176` | call 0 · test 3 | zero — kept, documented |
| Feed | `lib.SLIDE_TIME` | internal only: read at `Feed.lua:318` | call 0 | zero — kept, documented |
| Feed | `lib.SLOTS` | internal only: read at `FeedModel.lua:134` | call 0 · name-only 26 · test 54 | zero — kept, documented |
| Feed | `lib.SLOT_INSET` | internal only: read at `FeedModel.lua:292` | call 0 | zero — kept, documented |
| Feed | `lib.STRATA` | internal only: read at `Feed.lua:576` | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Feed | `lib.WIDTH` | internal only: read at `FeedModel.lua:177` | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Feed | `IsLocked` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 26 · def 9 · test 40 | zero — kept, documented |
| Feed | `Repaint` (instance) | no host or library file calls it; the library's own suite (`tests/test_feed.lua`) is its only reader | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Feed | `RepaintAll` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 | zero — kept, documented |
| Feed | `Update` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 46 · def 23 · test 236 | zero — kept, documented |
| Feed | `Visible` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 11 · def 13 · test 116 | zero — kept, documented |
| Callout | `lib.ANIMS` | internal only (Callout.lua:313, 841; lines re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.CHANNELS` | internal only (Callout.lua:314, line re-pinned at v1.129.0); the name hits are Combat Trail's own `Share.CHANNELS` and other addons' locals | call 0 · name-only 2 · test 2 | zero — kept, documented |
| Callout | `lib.DEFAULTS` | internal only; read by Combat Trail's tests (tests/test_countdown.lua) to hold its seeded profile to it | call 0 · name-only 6 · stub 1 · test 17 | zero — kept, documented |
| Callout | `lib.FOLLOW_FROM` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.FONT_DEFAULT` | internal only (Callout.lua:486, CalloutSettings.lua:253; lines re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.FONT_FACES` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.FONT_GAME` | internal only (Callout.lua:485, CalloutSettings.lua:282; lines re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.FONT_SKIN` | internal only; Skill Master's `FONT_SKIN` (settings/Trainers.lua:67) is a WaypointArrow settings word, not this | call 0 | zero — kept, documented |
| Callout | `lib.FROM_SKIN` | internal only; every host name hit is LibKa0s-Skin-1.0's `FROM_SKIN` or a host stub's copy of it | call 0 · name-only 17 · stub 65 · test 64 | zero — kept, documented |
| Callout | `lib.FollowKeys` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.GLOWS` | no reader at all, inside the library or out: kept for the published surface | call 0 | zero — kept, documented |
| Callout | `lib.KINDS` | internal only (Callout.lua:128, CalloutSettings.lua:484; line re-pinned at v1.129.0); read by Combat Trail's tests (tests/test_callout_settings.lua:55) to count the rows | call 0 · name-only 14 · test 41 | zero — kept, documented |
| Callout | `lib.LINES` | read by Combat Trail's tests only (tests/test_countdown.lua:156); the library builds it from `STOCK_ORDER` and `MAX_FROM` | call 0 · name-only 2 · stub 1 · test 20 | zero — kept, documented |
| Callout | `lib.MAX_FROM` | internal only; read by Combat Trail's tests (tests/test_countdown.lua:358) | call 0 · test 1 | zero — kept, documented |
| Callout | `lib.MEANING` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.MoveToSkin` | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| Callout | `lib.OFF` | internal only; the name hits are other tables' `OFF` | call 0 · name-only 10 · stub 10 · test 111 | zero — kept, documented |
| Callout | `lib.OUTLINES` | internal only (Callout.lua:308, line re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.PACKS` | internal only; read by Combat Trail's tests (tests/test_countdown.lua:152) to hold `NS.CALLOUT_PACKS` to it | call 0 · test 10 | zero — kept, documented |
| Callout | `lib.PLAY_COUNTDOWN` | internal only (CalloutSettings.lua:298, line re-pinned at v1.129.0); read by Combat Trail's tests (tests/test_countdown.lua:176) | call 0 · test 2 | zero — kept, documented |
| Callout | `lib.SETTINGS` | no reader outside its own definition (Callout.lua:320, line re-pinned at v1.129.0); the name hits are other majors' `SETTINGS` | call 0 · name-only 2 · stub 1 · test 17 | zero — kept, documented |
| Callout | `lib.SETTINGS_SIDE_TABS` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.SETTINGS_STRINGS` | internal only (CalloutSettings.lua:206, line re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.SETTINGS_TABS` | internal only | call 0 | zero — kept, documented |
| Callout | `lib.SIZE_MAX` | internal only (Callout.lua:308, CalloutSettings.lua:401; lines re-pinned at v1.129.0) | call 0 · name-only 4 | zero — kept, documented |
| Callout | `lib.SIZE_MIN` | internal only (Callout.lua:308, CalloutSettings.lua:401; lines re-pinned at v1.129.0) | call 0 · name-only 5 | zero — kept, documented |
| Callout | `lib.SOUND_EXT` | internal only; read by Combat Trail's tests (tests/test_countdown.lua:157) | call 0 · test 2 | zero — kept, documented |
| Callout | `lib.STOCK` | internal only (CalloutRoute.lua:73, CalloutSettings.lua:299; line re-pinned at v1.129.0) | call 0 · test 1 | zero — kept, documented |
| Callout | `lib.STOCK_ORDER` | internal only (Callout.lua:166, CalloutRoute.lua:130) | call 0 | zero — kept, documented |
| Callout | `lib.STRATA` | internal only; the name hits are other majors' and hosts' `STRATA` | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Callout | `lib.TTS` | internal only (Callout.lua:288, CalloutSettings.lua:449; lines re-pinned at v1.129.0) | call 0 | zero — kept, documented |
| Callout | `lib.WIDTH` | internal only; the name hits are other tables' `WIDTH` | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Callout | `BuildSettings` (instance) | internal only: read at `CalloutSettings.lua:744` | call 0 · def 1 · test 2 | zero — kept, documented |
| Callout | `Frame` (instance) | no host or library file calls it; the library's own suite (`tests/fixture_callout.lua`) is its only reader | call 0 · name-only 85 · def 38 · stub 3 · test 1453 | zero — kept, documented |
| Callout | `GetColor` (instance) | internal only: read at `CalloutSettings.lua:556` | call 0 · def 1 | zero — kept, documented |
| Callout | `GetGlowColor` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 · test 2 | zero — kept, documented |
| Callout | `Locked` (instance) | internal only: read at `CalloutSettings.lua:610` | call 0 · def 1 · test 355 | zero — kept, documented |
| Callout | `Look` (instance) | internal only: read at `CalloutSettings.lua:563` | call 0 · name-only 20 · def 5 · test 107 | zero — kept, documented |
| Callout | `Preview` (instance) | no host or library file calls it; the library's own suite (`tests/test_callout_settings.lua`) is its only reader | call 0 · name-only 178 · def 9 · test 1114 | zero — kept, documented |
| Callout | `ResetPosition` (instance) | internal only: read at `CalloutSettings.lua:671` | call 0 · name-only 21 · def 22 · test 35 | zero — kept, documented |
| Callout | `Set` (instance) | internal only: read at `CalloutSettings.lua:330` | call 0 · name-only 353 · def 36 · stub 47 · test 3824 | zero — kept, documented |
| Callout | `SetColor` (instance) | internal only: read at `CalloutSettings.lua:490` | call 0 · name-only 8 · def 4 · test 9 | zero — kept, documented |
| Callout | `SettingsRows` (instance) | internal only: read at `CalloutSettings.lua:905` | call 0 · name-only 6 · def 3 · test 1 | zero — kept, documented |
| Callout | `SettingsTabs` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 | zero — kept, documented |
| Callout | `Stats` (instance) | no host or library file calls it; the library's own suite (`tests/test_callout.lua`) is its only reader | call 0 · name-only 44 · def 17 · test 539 | zero — kept, documented |
| Callout | `Suspended` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 · test 6 | zero — kept, documented |
| Callout | `TestCountdown` (instance) | internal only: read at `CalloutSettings.lua:667` | call 0 · def 1 | zero — kept, documented |
| Callout | `TtsVoices` (instance) | internal only: read at `CalloutSettings.lua:428` | call 0 · def 1 | zero — kept, documented |
| Callout | `Voices` (instance) | internal only: read at `CalloutSettings.lua:421` | call 0 · def 1 · test 1 | zero — kept, documented |
| Callout | `label` (descriptor) | no descriptor passes it (CombatTrail modules/Countdown.lua:88 and core/CalloutSetup.lua:90-95 are the only fields set) | call 0 | zero — kept, documented |
| Callout | `soundsBase` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Callout | `vendorPath` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `lib.ARRIVE` | internal only; Skill Master keeps the default | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.ART` | internal only; Skill Master's `C.ART` (modules/Chrome.lua:114) is its own control-strip pitch | call 0 · name-only 4 · test 14 | zero — kept, documented |
| WaypointArrow | `lib.COMPACT_FROM` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULTS` | internal only; read by Skill Master's tests (tests/test_round8.lua:670, tests/test_round9.lua:81) to hold its seeded profile to it | call 0 · name-only 6 · stub 1 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULT_POINT` | internal only | call 0 · name-only 3 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULT_STYLE` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.DISTANCE_UNITS` | internal only (WaypointArrow.lua:201, WaypointArrowSettings.lua:137) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Distance` | internal only; Skill Master's `NS.Trainers.Distance` (modules/Trainers.lua:150) is its own trainer-popup measure | call 0 · name-only 5 · def 3 · test 10 | zero — kept, documented |
| WaypointArrow | `lib.DistanceUnitsValues` | internal only; Skill Master takes the row through `SettingsRows` | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FAR` | internal only (WaypointArrow.lua:237, 1264) | call 0 · test 11 | zero — kept, documented |
| WaypointArrow | `lib.FLAGS_FROM_SKIN` | internal only (WaypointArrow.lua:129, 663) | call 0 · name-only 3 | zero — kept, documented |
| WaypointArrow | `lib.FONT_DEFAULT` | internal only (WaypointArrow.lua:128, WaypointArrowSettings.lua:200) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FONT_FLAGS` | internal only (WaypointArrow.lua:195); Skill Master's `FONT_FLAGS` (settings/Trainers.lua:61) is a settings word it hands `SettingsRows` | call 0 · name-only 1 · stub 5 · test 21 | zero — kept, documented |
| WaypointArrow | `lib.FONT_SIZE_MAX` | internal only (WaypointArrow.lua:192, WaypointArrowSettings.lua:220) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FONT_SIZE_MIN` | internal only (WaypointArrow.lua:192, WaypointArrowSettings.lua:220) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Fade` | internal only | call 0 · test 15 | zero — kept, documented |
| WaypointArrow | `lib.FormatDistance` | internal only; Skill Master overrides its words through `d.strings` | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GROUND` | internal only (WaypointArrow.lua:257, 263) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GroundFrame` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GroundTexCoord` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.HIT_PAD` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.IsStyle` | no reader outside its own definition (WaypointArrow.lua:1269); the library's suite is its only caller: kept for the published surface | call 0 | zero — kept, documented |
| WaypointArrow | `lib.MEDIA_DIR` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.MENU_ITEMS` | no reader at all, inside the library or out (WaypointArrow.lua:154): kept for the published surface | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Mix` | internal only | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.NEAR` | internal only (WaypointArrow.lua:237, 1264) | call 0 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.POSITION_MAX` | internal only (WaypointArrow.lua:202) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.POSITION_MIN` | internal only (WaypointArrow.lua:202) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.PlayerFacing` | internal only, through the local | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Rotation` | internal only; read by Skill Master's tests (tests/test_round6.lua:1169) | call 0 · test 3 | zero — kept, documented |
| WaypointArrow | `lib.SAMPLE_ROTATION` | internal only; read by Skill Master's tests (tests/test_round6.lua:1363) | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.SAMPLE_YARDS` | internal only; read by Skill Master's tests (tests/test_round6.lua:1362) | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_MAX` | internal only (WaypointArrow.lua:189, WaypointArrowSettings.lua:172) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_MIN` | internal only (WaypointArrow.lua:189, WaypointArrowSettings.lua:172) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_STEP` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SETTINGS` | internal only; Skill Master reaches it through `ConfigureFrom` | call 0 · name-only 2 · stub 1 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.SETTINGS_STRINGS` | internal only (WaypointArrowSettings.lua:115) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHADOW_BOX` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHADOW_OFFSET` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHARE_LEAD` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SKIN_FAR` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SKIN_NEAR` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.STRATA` | internal only (WaypointArrow.lua:539); the name hits are other majors' and hosts' `STRATA` | call 0 · name-only 110 · test 133 | zero — kept, documented |
| WaypointArrow | `lib.STRINGS` | internal only (WaypointArrow.lua:277, 897) | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| WaypointArrow | `lib.STYLES` | internal only (WaypointArrow.lua:1269, WaypointArrowSettings.lua:126) | call 0 · name-only 7 · test 23 | zero — kept, documented |
| WaypointArrow | `lib.ShareText` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.StyleValues` | internal only; Skill Master takes the row through `SettingsRows` | call 0 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_GAP` | internal only | call 0 · name-only 7 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_POSITIONS` | internal only (WaypointArrow.lua:199, WaypointArrowSettings.lua:136) | call 0 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_ROOM` | internal only | call 0 | zero — kept, documented |
| WaypointArrow | `lib.TextPositionValues` | internal only; Skill Master takes the row through `SettingsRows` | call 0 | zero — kept, documented |
| WaypointArrow | `lib.UNITS` | internal only; Skill Master's `UNITS` (settings/Trainers.lua:75) is a settings word | call 0 · name-only 11 · test 62 | zero — kept, documented |
| WaypointArrow | `Apply` (instance) | internal only: read at `WaypointArrow.lua:1118` | call 0 · name-only 88 · def 39 · test 983 | zero — kept, documented |
| WaypointArrow | `Colors` (instance) | no host or library file calls it; the library's own suite (`tests/test_waypoint_arrow.lua`) is its only reader | call 0 · name-only 1 · def 1 · test 28 | zero — kept, documented |
| WaypointArrow | `Configure` (instance) | internal only: read at `WaypointArrow.lua:1130` | call 0 · def 1 · test 4 | zero — kept, documented |
| WaypointArrow | `Get` (instance) | no host or library file calls it; the library's own suite (`tests/test_waypoint_arrow.lua`) is its only reader | call 0 · name-only 627 · def 62 · stub 19 · test 2693 | zero — kept, documented |
| WaypointArrow | `GetPosition` (instance) | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| WaypointArrow | `MenuItems` (instance) | no host calls it; the library's own suite is its only reader | call 0 · test 3 | zero — kept, documented |
| WaypointArrow | `OpenMenu` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 11 · def 4 · test 38 | zero — kept, documented |
| WaypointArrow | `SampleShown` (instance) | no host calls it; the library's own suite is its only reader | call 0 | zero — kept, documented |
| WaypointArrow | `SetLocked` (instance) | internal only: read at `WaypointArrow.lua:1001` | call 0 · name-only 21 · def 13 · test 75 | zero — kept, documented |
| WaypointArrow | `SetPosition` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 7 · def 3 · test 27 | zero — kept, documented |
| WaypointArrow | `SetProvider` (instance) | no host or library file calls it; the library's own suite (`tests/test_waypoint_arrow.lua`) is its only reader | call 0 · name-only 9 · def 7 · test 20 | zero — kept, documented |
| WaypointArrow | `Stats` (instance) | no host or library file calls it; the library's own suite (`tests/test_waypoint_arrow.lua`) is its only reader | call 0 · name-only 44 · def 17 · test 539 | zero — kept, documented |
| WaypointArrow | `Suspended` (instance) | no host calls it; the library's own suite is its only reader | call 0 · def 1 · test 6 | zero — kept, documented |
| WaypointArrow | `arrive` (descriptor) | no descriptor passes it (Skill Master's one `Arrow:New`, modules/WaypointArrow.lua:209) | call 0 | zero — kept, documented |
| WaypointArrow | `canDrag` (descriptor) | no descriptor passes it; the omission is recorded at the call | call 0 | zero — kept, documented |
| WaypointArrow | `far` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `format` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `mediaBase` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `menu` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `near` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `onMoved` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `parent` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `point` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| WaypointArrow | `vendorPath` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Charts | `lib.RangeScale` | internal only | call 0 | zero — kept, documented |
| Charts | `lib.StripLabels` | internal only | call 0 | zero — kept, documented |
| Charts | `lib.StripSlots` | internal only | call 0 · name-only 1 · test 2 | zero — kept, documented |
| Charts | `lib.tipText` | internal only; DropWatcher's `tipText` (tests/run.lua:101) is its own test helper | call 0 · test 45 | zero — kept, documented |
| Charts | `Reskin` (instance) | internal only: read at `Charts.lua:456` | call 0 · name-only 21 · def 14 · test 138 | zero — kept, documented |
| Charts | `bindBarText` (instance) | internal only: read at `ChartsRender.lua:357` | call 0 | zero — kept, documented |
| Charts | `paletteMap` (instance) | host duplicate: LootHistory modules/AnalyticsFormat.lua:146-150, the same loop as `Ctx:paletteMap` (Charts.lua:537) | call 0 · def 1 | zero — host duplicate → DECLINES.md |
| Charts | `placeAxisLine` (instance) | internal only: read at `ChartsRender.lua:554` | call 0 | zero — kept, documented |
| Charts | `placeScale` (instance) | internal only: read at `ChartsRender.lua:461` | call 0 | zero — kept, documented |
| Media | `lib.BACKGROUNDS` | no host call | call 0 | zero — kept, documented |
| Media | `lib.BORDERS` | no host call | call 0 | zero — kept, documented |
| Media | `lib.Border` | no host call | call 0 · name-only 5 · def 3 · test 149 | zero — kept, documented |
| Media | `lib.FONTS` | no host reads the table by name | call 0 · test 37 | zero — kept, documented |
| Media | `lib.ICONS` | internal only; read by five hosts' tests (BankLedger, LibKa0sSkinTester, LootHistory, PrettyChat, RangeMaster tests/test_mediasetup.lua) to hold their pruned `media/icons/` to it | call 0 · test 43 | zero — kept, documented |
| Media | `lib.ICON_SETS` | internal only | call 0 | zero — kept, documented |
| Media | `lib.IconAuthor` | internal only, from another major | call 0 | zero — kept, documented |
| Media | `lib.TEXTURES` | no host reads the table by name | call 0 · test 5 | zero — kept, documented |
| Media | `lib.Texture` | ConsumableMaster's two `Texture` hits are its own `MacroDisplay.Texture` | call 0 · name-only 12 · def 2 · stub 2 · test 216 | zero — kept, documented |
| Media | `lib.VENDOR_PATH` | default value | call 0 · test 2 | zero — kept, documented |
| Skin | `lib.CLIENT_DEFAULTS` | internal only; read by host tests only | call 0 · test 6 | zero — kept, documented |
| Skin | `lib.GetOverride` | no host calls it; read by hand | call 0 · test 36 | zero — kept, documented |
| Skin | `lib.GetSkin` | no host calls it; read by hand | call 0 · test 14 | zero — kept, documented |
| Skin | `lib.IsFromSkin` | no host calls it; read by hand | call 0 | zero — kept, documented |
| Skin | `lib.OUTLINE_DEFAULT` | name-only hits are unrelated host tables | call 0 · test 23 | zero — kept, documented |
| Skin | `lib.OUTLINE_MODES` | name-only hits are unrelated host tables | call 0 · test 19 | zero — kept, documented |
| Skin | `lib.OnReloadRequest` | no host calls it; read by hand | call 0 · test 7 | zero — kept, documented |
| Skin | `lib.OwnerLabel` | no host calls it; read by hand | call 0 · test 16 | zero — kept, documented |
| Skin | `lib.Owners` | no host calls it; read by hand | call 0 | zero — kept, documented |
| Skin | `lib.RETIRED_FONTS` | internal only; fifteen hosts carry a local `RETIRED_FONTS` copy in `core/Database.lua` or `core/Database_Migrations.lua` (for example PartyFrameEnhanced core/Database.lua:147, WhatGroup core/Database.lua:30) | call 0 · name-only 12 | zero — kept, documented |
| Skin | `lib.RegisterSkin` | no host calls it; read by hand | call 0 · test 46 | zero — kept, documented |
| Skin | `lib.Repaint` | no host calls it; read by hand | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Skin | `lib.SOURCES` | name-only hits are unrelated host tables | call 0 · name-only 2 · test 17 | zero — kept, documented |
| Skin | `lib.Track` | name-only and def hits are QuickComms own `Slices.Track` | call 0 · name-only 2 · def 2 · test 63 | zero — kept, documented |
| Skin | `lib.VOCAB` | stub hits are comments naming it | call 0 · stub 19 · test 17 | zero — kept, documented |
| Skin | `lib.WriteChoice` | no host calls it; read by hand | call 0 · test 60 | zero — kept, documented |
| Skin | `lib.byOwner` | name-only and stub hits are unrelated host words | call 0 · test 2 | zero — kept, documented |
| Skin | `lib.euiFacade` | name-only and stub hits are unrelated host words | call 0 | zero — kept, documented |
| Skin | `lib.euiPainted` | name-only and stub hits are unrelated host words | call 0 | zero — kept, documented |
| Skin | `lib.euiRegistered` | name-only and stub hits are unrelated host words | call 0 | zero — kept, documented |
| Skin | `lib.facades` | name-only and stub hits are unrelated host words | call 0 · test 1 | zero — kept, documented |
| Skin | `lib.owners` | name-only and stub hits are unrelated host words | call 0 · test 108 | zero — kept, documented |
| Skin | `lib.painted` | name-only and stub hits are unrelated host words | call 0 · name-only 4 · stub 1 · test 889 | zero — kept, documented |
| Skin | `lib.prim` | name-only and stub hits are unrelated host words | call 0 · test 13 | zero — kept, documented |
| Skin | `lib.shared` | name-only and stub hits are unrelated host words | call 0 · name-only 4 · stub 31 · test 1048 | zero — kept, documented |
| Skin | `lib.skins` | name-only and stub hits are unrelated host words | call 0 · stub 4 · test 215 | zero — kept, documented |
| Skin | `addonName` (descriptor) | not a Skin descriptor field | call 0 | zero — kept, documented |
| Skin | `thirdPartySkinAddons` (descriptor) | not a descriptor field | call 0 | zero — kept, documented |
| Skin | `thirdPartySkinsOff` (descriptor) | not a descriptor field | call 0 | zero — kept, documented |
| Widgets | `lib.AUTOCOMPLETE` | no host reads it | call 0 | zero — kept, documented |
| Widgets | `lib.ApplyDropRecord` | internal only: read at `WidgetsDragPlace.lua:488` | call 0 | zero — kept, documented |
| Widgets | `lib.BAR` | internal only; Skill Master's degradation stub mirrors it (core/WidgetsSetup.lua:97) and its tests read it | call 0 · name-only 5 · stub 1 · test 55 | zero — kept, documented |
| Widgets | `lib.BarCompute` | internal only; read by host tests only | call 0 · test 6 | zero — kept, documented |
| Widgets | `lib.ChartMath` | no host calls it; LootHistory aligns its in/out strip through the chart instance's `XToPixel` instead | call 0 · test 2 | zero — kept, documented |
| Widgets | `lib.DRAG_HANDLE_STRINGS` | internal only | call 0 | zero — kept, documented |
| Widgets | `lib.DRAG_PLACE` | internal only: read at `WidgetsDragPlace.lua:214` | call 0 | zero — kept, documented |
| Widgets | `lib.DropRecord` | internal only: read at `WidgetsDragPlace.lua:486` | call 0 | zero — kept, documented |
| Widgets | `lib.HEADER_STRINGS` | internal only; read by WhatGroup's tests (tests/test_frame_header.lua:109) | call 0 · test 2 | zero — kept, documented |
| Widgets | `lib.HeaderButton` | internal only | call 0 · test 3 | zero — kept, documented |
| Widgets | `lib.OwnerWarnings` | no reader at all, inside the library or out (defined at Widgets.lua:219, line re-pinned at v1.129.0; Charts.lua names it only in a comment): kept for the published surface | call 0 | zero — kept, documented |
| Widgets | `lib.SnapNearest` | internal only: read at `WidgetsDragPlace.lua:406` | call 0 | zero — kept, documented |
| Widgets | `lib.SnapRect` | internal only: read at `WidgetsDragPlace.lua:480` | call 0 | zero — kept, documented |
| Widgets | `IsShown` (instance) | no host or library file calls it; the library's own suite (`tests/test_widgets_autocomplete.lua`) is its only reader | call 0 · name-only 584 · def 17 · stub 43 · test 4810 | zero — kept, documented |
| Widgets | `Layout` (instance) | internal only: read at `WidgetsBar.lua:477` | call 0 · name-only 86 · def 27 · stub 1 · test 490 | zero — kept, documented |
| Widgets | `LayoutMarks` (instance) | internal only: read at `WidgetsBar.lua:410` | call 0 | zero — kept, documented |
| Widgets | `LayoutSegments` (instance) | internal only: read at `WidgetsBar.lua:402` | call 0 | zero — kept, documented |
| Widgets | `PaintMarks` (instance) | internal only: read at `WidgetsBar.lua:476` | call 0 · name-only 1 · def 1 | zero — kept, documented |
| Widgets | `Park` (instance) | internal only: read at `WidgetsBar.lua:630` | call 0 · name-only 6 · def 3 · test 25 | zero — kept, documented |
| Widgets | `RedrawTimer` (instance) | internal only: read at `WidgetsBar.lua:484` | call 0 | zero — kept, documented |
| Widgets | `Refresh` (instance) | internal only: read at `WidgetsAutocomplete.lua:395` | call 0 · name-only 414 · def 85 · stub 1 · test 1199 | zero — kept, documented |
| Widgets | `Release` (instance) | internal only: read at `WidgetsAutocomplete.lua:486` | call 0 · name-only 26 · def 11 · stub 37 · test 240 | zero — kept, documented |
| Widgets | `Repaint` (instance) | internal only: read at `WidgetsBar.lua:524` | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Widgets | `SetEnabled` (instance) | no host or library file calls it; the library's own suite (`tests/test_widgets_autocomplete.lua`) is its only reader | call 0 · name-only 84 · def 8 · stub 45 · test 422 | zero — kept, documented |
| Widgets | `applySkin` (descriptor) | no host passes it since v1.80.0 | call 0 | zero — kept, documented |
| Widgets | `backdrop` (descriptor) | no `CopyWindow` descriptor passes it | call 0 | zero — kept, documented |
| Widgets | `clear` (descriptor) | no host passes it; every host keeps the default (`Widgets.lua:663`) | call 0 | zero — kept, documented |
| Widgets | `hoverXs` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `inset` (descriptor) | no `TestStrip` options or `DockTestStrip` spec passes it | call 0 | zero — kept, documented |
| Widgets | `integer` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `makeCloseButton` (descriptor) | no `CopyWindow` descriptor passes it | call 0 | zero — kept, documented |
| Widgets | `markers` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `onSettings` (descriptor) | no `CopyWindow` passes it; AbsorbTracker's `onSettings` (modules/Bar.lua:149) goes to `DragHandle`'s options table, an alias of its `settings` (WidgetsDragHandle.lua:559, line re-pinned at v1.129.0), outside this definition | call 0 | zero — kept, documented |
| Widgets | `scrollName` (descriptor) | library-internal caller only | call 0 | zero — kept, documented |
| Widgets | `series` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `xMax` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `xMin` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `yMax` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Widgets | `yMin` (descriptor) | hit scan sees no descriptor literal naming it | call 0 | zero — kept, documented |
| Export | `lib.Cell` | internal only: read at `Export.lua:156` | call 0 · name-only 5 · def 2 · test 24 | zero — kept, documented |
| Export | `lib.FORMATS` | internal only: read at `ExportWindow.lua:104` | call 0 · test 1 | zero — kept, documented |
| Export | `lib.FORMAT_LABEL` | internal only: read at `ExportWindow.lua:81` | call 0 | zero — kept, documented |
| Export | `lib.IsBook` | internal only: read at `Export.lua:387` | call 0 | zero — kept, documented |
| Export | `lib.Plain` | internal only: read at `Export.lua:111` | call 0 · name-only 3 · def 2 · stub 4 · test 91 | zero — kept, documented |
| Export | `lib.WINDOW` | internal only: read at `ExportWindow.lua:56` | call 0 · name-only 56 · stub 6 · test 121 | zero — kept, documented |
| Export | `lib.WINDOW_STRINGS` | internal only: read at `ExportWindow.lua:88` | call 0 | zero — kept, documented |
| Export | `Export` (instance) | internal only: read at `ExportWindow.lua:350` | call 0 · name-only 31 · def 2 · stub 1 · test 686 | zero — kept, documented |
| Export | `GetChoice` (instance) | no host or library file calls it; the library's own suite (`tests/test_export_window.lua`) is its only reader | call 0 · name-only 10 · test 147 | zero — kept, documented |
| Export | `formats` (descriptor) | no host passes it; every host keeps the default (`ExportWindow.lua:104`) | call 0 | zero — kept, documented |
| Export | `strings` (descriptor) | no host passes it; every host keeps the default (`ExportWindow.lua:89`) | call 0 | zero — kept, documented |
| DebugLog | `lib.AT_ENABLE_MAX` | tuning constant | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.BUFFER_SLACK` | tuning constant | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.DIAG_MAX_LINES` | tuning constant | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.DIAG_MAX_PER_LIST` | tuning constant | call 0 | zero — kept, documented |
| DebugLog | `lib.GATE_MAX_KEYS` | tuning constant | call 0 | zero — kept, documented |
| DebugLog | `lib.MAX_BUFFER` | read by host tests only | call 0 · test 8 | zero — kept, documented |
| DebugLog | `lib.MakeCloseButton` | the 21 name hits are `Core.MakeCloseButton` calls | call 0 · name-only 51 · def 21 · stub 41 · test 181 | zero — kept, documented |
| DebugLog | `lib.STRINGS` | no host reads the table by name | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| DebugLog | `lib.TIME_COPY` | diagnostic switch | call 0 | zero — kept, documented |
| DebugLog | `lib.UNCHANGED_SUFFIX_FORMAT` | internal only: read at `DebugLogGates.lua:172` | call 0 · test 1 | zero — kept, documented |
| DebugLog | `BufferSize` (instance) | read by host tests only (62 hits) | call 0 · stub 17 · test 72 | zero — kept, documented |
| DebugLog | `BuildDiagnostics` (instance) | read by host tests only | call 0 · stub 23 · test 54 | zero — kept, documented |
| DebugLog | `CopyText` (instance) | read by host tests only | call 0 · stub 7 · test 31 | zero — kept, documented |
| DebugLog | `FindLine` (instance) | read by host tests only (88 hits) | call 0 · stub 17 · test 120 | zero — kept, documented |
| DebugLog | `LastLine` (instance) | read by host tests only | call 0 · stub 17 · test 53 | zero — kept, documented |
| DebugLog | `MakeCloseButton` (instance) | mirror of the lib-level member | call 0 · name-only 51 · def 21 · stub 41 · test 181 | zero — kept, documented |
| DebugLog | `Text` (instance) | the 15 name hits are `Sl:Text` (LibKa0s-Slash-1.0) calls | call 0 · name-only 353 · def 8 · stub 56 · test 615 | zero — kept, documented |
| DebugLog | `buffer` (instance) | read by host tests only (478 hits) | call 0 · stub 23 · test 668 | zero — kept, documented |
| DebugLog | `applySkin` (descriptor) | no host passes it since v1.80.0 | call 0 | zero — kept, documented |
| DebugLog | `diagnosticsEnablesLogging` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| DebugLog | `makeCloseButton` (descriptor) | BankLedger core/DebugLogSetup.lua:146 and LootHistory core/DebugLogSetup.lua:163 record why | call 0 | zero — kept, documented |
| DebugLog | `onSettings` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| DebugLog | `skin` (descriptor) | no descriptor passes it (MultiMeters settings/Schema_Compose.lua:248 is a locale key) | call 0 | zero — kept, documented |
| Slash | `lib.PERF_HELD_LINE` | no host calls it; the library's own suite is its only reader | call 0 · stub 4 · test 15 | zero — kept, documented |
| Slash | `CliResetAll` (instance) | LootHistory settings/Slash.lua:433-435 and BankLedger settings/Slash.lua:478-479 record why | call 0 · name-only 6 · def 3 · stub 13 · test 64 | zero — deliberate host copy |
| Launcher | `lib.STRINGS` | no host reads the table by name | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Launcher | `Object` (instance) | read by host tests only (110 hits) | call 0 · name-only 5 · def 3 · stub 17 · test 168 | zero — kept, documented |
| Launcher | `L` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Launcher | `entryClients` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Launcher | `owner` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Options | `lib.APPEARANCE_STRINGS` | no host call | call 0 · stub 1 · test 1 | zero — kept, documented |
| Options | `lib.KEYBIND_STRINGS` | no host call | call 0 · test 9 | zero — kept, documented |
| Options | `lib.LAYOUT` | KickCD core/Constants.lua:109-116 records the deletion; no host reads the table by name | call 0 · name-only 7 · stub 2 · test 109 | zero — kept, documented |
| Options | `lib.PatchAlwaysShowScrollbar` | reached through `EnsureScroll` | call 0 · stub 18 · test 25 | zero — kept, documented |
| Options | `lib.SKIN_NOTICE_VERSION` | internal only; read by Combat Trail's test harness (tests/run.lua:72) | call 0 · test 24 | zero — kept, documented |
| Options | `lib.SKIN_PICKER_STRINGS` | no host call | call 0 · test 17 | zero — kept, documented |
| Options | `lib.STRINGS` | no host reads the table by name | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Options | `FONT_FLAGS` (instance) | MultiMeters settings/Schema_Compose.lua:165-184 records why | call 0 · name-only 1 · stub 5 · test 21 | zero — deliberate host copy |
| Options | `FONT_FLAGS_SORT` (instance) | MultiMeters settings/Schema_Compose.lua:184 | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `ID_NAME_HINT` (instance) | reached through `IdInput` | call 0 · stub 26 · test 4 | zero — kept, documented |
| Options | `IconChooserIsStoodDown` (instance) | no host calls it; the library's own suite is its only reader | call 0 · stub 11 · test 11 | zero — kept, documented |
| Options | `IconChooserLease` (instance) | no host or library file calls it (`OptionsIconChooser.lua:234` only aliases it as `O.__iconChooserLease`, the suite's name); the library's own suite (`tests/test_options_icon_chooser.lua`) is its only reader | call 0 · stub 11 · test 11 | zero — kept, documented |
| Options | `IconChooserStandDown` (instance) | no host calls it; the library's own suite is its only reader | call 0 · stub 8 · test 11 | zero — kept, documented |
| Options | `IconChooserStandUp` (instance) | no host calls it; the library's own suite is its only reader | call 0 · stub 8 · test 11 | zero — kept, documented |
| Options | `KeybindRows` (instance) | stubs only | call 0 · stub 33 · test 34 | zero — kept, documented |
| Options | `PatchAlwaysShowScrollbar` (instance) | reached through `EnsureScroll` | call 0 · stub 18 · test 25 | zero — kept, documented |
| Options | `RenderSchema` (instance) | superseded in practice | call 0 · stub 23 · test 25 | zero — kept, documented |
| Options | `SetChromeHeight` (instance) | reached through the chrome makers | call 0 · stub 22 · test 3 | zero — kept, documented |
| Options | `TAB_H` (instance) | no host measures its own strip today | call 0 · name-only 11 · stub 6 · test 39 | zero — kept, documented |
| Options | `UnnamedCandidates` (instance) | reached through `IdInput` | call 0 · stub 23 · test 2 | zero — kept, documented |
| Options | `VISIBILITY_SORT` (instance) | MultiMeters settings/Schema_Compose.lua:602-611 records why | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `VISIBILITY_VALUES` (instance) | MultiMeters settings/Schema_Compose.lua:602-611 records why | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `afterRestoreAll` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| IconBrowser | `lib.BUILTIN_TABS` | internal only | call 0 · test 3 | zero — kept, documented |
| IconBrowser | `lib.FALLBACK_ICON` | internal only: read at `IconBrowserLease.lua:67` | call 0 · name-only 5 · test 6 | zero — kept, documented |
| IconBrowser | `lib.GLYPH_LABELS` | internal only | call 0 · test 2 | zero — kept, documented |
| IconBrowser | `lib.MacroIcons` | internal only | call 0 · test 4 | zero — kept, documented |
| IconBrowser | `lib.Resolve` | internal only: read at `OptionsIconChooser.lua:115`, Options' icon chooser, through `LibStub("LibKa0s-IconBrowser-1.0")`, the file's `IB()` lookup | call 0 · name-only 129 · def 22 · stub 21 · test 409 | zero — kept, documented |
| IconBrowser | `lib.SKIN_TOKENS` | internal only; the name hits are each host's own `NS.SKIN_TOKENS` | call 0 · name-only 34 · stub 20 · test 61 | zero — kept, documented |
| IconBrowser | `lib.STRINGS` | no host reads the table by name; the name hits are other majors' `STRINGS` | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| IconBrowser | `lib.Sources` | internal only | call 0 · name-only 9 · def 2 · test 68 | zero — kept, documented |
| IconBrowser | `lib.WOWHEAD_ICONS` | internal only | call 0 · test 2 | zero — kept, documented |
| IconBrowser | `Built` (instance) | no host calls it; the library's own suite is its only reader | call 0 · name-only 1 · def 1 · test 57 | zero — kept, documented |
| IconBrowser | `fileIdOnly` (descriptor) | no host passes it; every host keeps the default (`IconBrowser.lua:838`) | call 0 | zero — kept, documented |
| IconBrowser | `header` (descriptor) | library-internal: a field of IconBrowser's private `lib.__window` Build spec, which `build` fills itself (`IconBrowser.lua:794`) and IconBrowserWindow's `Build` reads (`IconBrowserWindow.lua:375`); `lib.New`'s documented spec has no such field, so there is nothing for a host to pass | call 0 | zero — kept, documented |
| IconBrowser | `height` (descriptor) | library-internal: a field of IconBrowser's private `lib.__window` Build spec, which `build` fills itself (`IconBrowser.lua:794`) and IconBrowserWindow's `Build` reads (`IconBrowserWindow.lua:369`); `lib.New`'s documented spec has no such field, so there is nothing for a host to pass | call 0 | zero — kept, documented |
| IconBrowser | `onClose` (descriptor) | library-internal: a field of IconBrowser's private `lib.__window` Build spec, which `build` fills itself (`IconBrowser.lua:795`) and IconBrowserWindow's `Build` reads (`IconBrowserWindow.lua:381`); `lib.New`'s documented spec has no such field, so there is nothing for a host to pass | call 0 | zero — kept, documented |
| IconBrowser | `pageName` (descriptor) | library-internal: a field of IconBrowser's private `lib.__window` Build spec, which `build` fills itself (`IconBrowser.lua:793`) and IconBrowserWindow's `Build` reads (`IconBrowserWindow.lua:375`); `lib.New`'s documented spec has no such field, so there is nothing for a host to pass | call 0 | zero — kept, documented |
| IconBrowser | `releasePicker` (descriptor) | no host passes it; every host keeps the default (`IconBrowser.lua:236`) | call 0 | zero — kept, documented |
| IconBrowser | `trackPicker` (descriptor) | no host passes it; every host keeps the default (`IconBrowser.lua:244`) | call 0 | zero — kept, documented |
| IconBrowser | `width` (descriptor) | library-internal: a field of IconBrowser's private `lib.__window` Build spec, which `build` fills itself (`IconBrowser.lua:794`) and IconBrowserWindow's `Build` reads (`IconBrowserWindow.lua:369`); `lib.New`'s documented spec has no such field, so there is nothing for a host to pass | call 0 | zero — kept, documented |
| Perf | `lib.DEFAULT_RING` | default value | call 0 · test 2 | zero — kept, documented |
| Perf | `lib.SCHEMA` | read by host tests only | call 0 · name-only 1 · stub 1 · test 27 | zero — kept, documented |
| Perf | `lib.STRINGS` | no host reads the table by name | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Perf | `Announce` (instance) | reached through `OnCommand` | call 0 · name-only 4 · def 1 · test 31 | zero — kept, documented |
| Perf | `BuildRecord` (instance) | reached through `OnCommand` | call 0 · name-only 1 · def 1 · test 27 | zero — kept, documented |
| Perf | `Cancel` (instance) | reached through `OnCommand` | call 0 · name-only 163 · def 14 · stub 10 · test 177 | zero — kept, documented |
| Perf | `Close` (instance) | no host brackets with `Open`/`Close` | call 0 · name-only 56 · def 19 · stub 4 · test 242 | zero — kept, documented |
| Perf | `Context` (instance) | reached through `OnCommand` | call 0 · name-only 18 · def 6 · test 46 | zero — kept, documented |
| Perf | `ContextLines` (instance) | reached through `OnCommand` | call 0 | zero — kept, documented |
| Perf | `EXPERIMENTS` (instance) | library-internal table (not in the instance table) | call 0 | zero — kept, documented |
| Perf | `FormatReport` (instance) | reached through `OnCommand` | call 0 · test 3 | zero — kept, documented |
| Perf | `HidePanel` (instance) | reached through `OnCommand` and the panel | call 0 · name-only 18 · stub 1 · test 122 | zero — kept, documented |
| Perf | `IsPanelShown` (instance) | read by host tests only | call 0 · name-only 18 · stub 1 · test 155 | zero — kept, documented |
| Perf | `LABELS` (instance) | library-internal table (not in the instance table) | call 0 · name-only 10 · test 37 | zero — kept, documented |
| Perf | `Log` (instance) | reached through `OnCommand` | call 0 · name-only 30 · def 3 · test 125 | zero — kept, documented |
| Perf | `MarkReviewed` (instance) | reached through `OnCommand` | call 0 · test 1 | zero — kept, documented |
| Perf | `Measure` (instance) | reached through `OnCommand` | call 0 · name-only 8 · def 2 · test 40 | zero — kept, documented |
| Perf | `Open` (instance) | no host brackets with `Open`/`Close` | call 0 · name-only 98 · def 32 · stub 5 · test 994 | zero — kept, documented |
| Perf | `PanelIsActionable` (instance) | no `decorate` host | call 0 | zero — kept, documented |
| Perf | `PanelStateOf` (instance) | no `decorate` host | call 0 · test 2 | zero — kept, documented |
| Perf | `Progress` (instance) | reached through the panel | call 0 · name-only 8 · def 1 · test 93 | zero — kept, documented |
| Perf | `RefreshPanel` (instance) | reached through the library's own transitions | call 0 · name-only 60 · stub 15 · test 64 | zero — kept, documented |
| Perf | `Reset` (instance) | reached through `OnCommand` | call 0 · name-only 11 · def 16 · stub 18 · test 755 | zero — kept, documented |
| Perf | `Resume` (instance) | reached through `OnCommand` | call 0 · name-only 30 · def 58 · test 342 | zero — kept, documented |
| Perf | `SCHEMA` (instance) | read by host tests only | call 0 · name-only 1 · stub 1 · test 27 | zero — kept, documented |
| Perf | `STEPS` (instance) | reached through the panel | call 0 · name-only 2 · test 22 | zero — kept, documented |
| Perf | `Save` (instance) | reached through `OnCommand` | call 0 · name-only 8 · def 7 · test 245 | zero — kept, documented |
| Perf | `ShowPanel` (instance) | reached through `OnCommand` | call 0 · name-only 11 · test 101 | zero — kept, documented |
| Perf | `Start` (instance) | reached through `OnCommand` | call 0 · name-only 30 · def 23 · test 565 | zero — kept, documented |
| Perf | `StatusLines` (instance) | reached through `OnCommand` | call 0 · test 1 | zero — kept, documented |
| Perf | `Stop` (instance) | reached through `OnCommand` | call 0 · name-only 88 · def 17 · stub 1 · test 387 | zero — kept, documented |
| Perf | `Suspend` (instance) | reached through `OnCommand` | call 0 · name-only 16 · def 64 · test 250 | zero — kept, documented |
| Perf | `TogglePanel` (instance) | reached through `OnCommand` | call 0 · name-only 6 · test 1 | zero — kept, documented |
| Perf | `Usage` (instance) | reached through `OnCommand` | call 0 · name-only 29 · def 1 · test 192 | zero — kept, documented |
| Perf | `context` (instance) | instance data field (not in the instance table) | call 0 · name-only 3 · def 4 · test 276 | zero — kept, documented |
| Perf | `descriptor` (instance) | instance data field (not in the instance table) | call 0 · def 1 · stub 12 · test 1064 | zero — kept, documented |
| Perf | `name` (instance) | instance data field (not in the instance table) | call 0 · name-only 1367 · def 10 · stub 336 · test 16551 | zero — kept, documented |
| Perf | `ringMax` (instance) | instance data field (not in the instance table) | call 0 | zero — kept, documented |
| Perf | `slash` (instance) | instance data field (not in the instance table) | call 0 · name-only 3 · stub 121 · test 2103 | zero — kept, documented |
| Perf | `title` (instance) | instance data field (not in the instance table) | call 0 · name-only 507 · def 11 · stub 39 · test 2636 | zero — kept, documented |
| Perf | `decorate` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Perf | `onSettings` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Perf | `ring` (descriptor) | no descriptor passes it | call 0 | zero — kept, documented |
| Sim | `lib.SAMPLE` | internal only: read at `Sim.lua:432` (`Sample` copies from it); no host or host test reads it in code (Bank Ledger's and Character Ledger's suites name it in comments only) | call 0 · name-only 7 · test 16 | zero — kept, documented |
| Sim | `lib.STRINGS` | no host reads the table by name; LootHistory settings/Slash.lua:233 is LibKa0s-Slash-1.0's `lib.STRINGS` | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Sim | `PanelRows` (instance) | reached through the library's step panel; the host defs are library-absent stubs | call 0 · name-only 2 · def 6 · test 47 | zero — kept, documented |
| Sim | `Pause` (instance) | BankLedger's and MultiMeters' only "calls" are their library-absent stubs (core/SimSetup.lua:98-101 and :132-135, host contract H9), plain assignments the block detector misses; the other name hits are hosts' own stubs and other tables' members | call 2 · name-only 6 · def 4 · test 43 | zero — kept, documented (read by hand) |
| Sim | `RefreshPanel` (instance) | BankLedger's and MultiMeters' only "calls" are their library-absent stubs (core/SimSetup.lua:98-101 and :132-135, host contract H9), plain assignments the block detector misses; the other name hits are hosts' own stubs and other tables' members | call 2 · name-only 58 · stub 15 · test 64 | zero — kept, documented (read by hand) |
| Sim | `Restart` (instance) | BankLedger's and MultiMeters' only "calls" are their library-absent stubs (core/SimSetup.lua:98-101 and :132-135, host contract H9), plain assignments the block detector misses; the other name hits are hosts' own stubs and other tables' members | call 2 · name-only 4 · test 31 | zero — kept, documented (read by hand) |
| Sim | `Resume` (instance) | BankLedger's and MultiMeters' only "calls" are their library-absent stubs (core/SimSetup.lua:98-101 and :132-135, host contract H9), plain assignments the block detector misses; the other name hits are hosts' own stubs and other tables' members | call 2 · name-only 28 · def 58 · test 342 | zero — kept, documented (read by hand) |
| Sim | `Step` (instance) | AuraMaster's hits are `E.LuaCurveType.Step`; the host defs are library-absent stubs | call 0 · name-only 5 · def 7 · test 179 | zero — kept, documented |
| Sim | `TogglePanel` (instance) | BankLedger's and MultiMeters' only "calls" are their library-absent stubs (core/SimSetup.lua:98-101 and :132-135, host contract H9), plain assignments the block detector misses; the other name hits are hosts' own stubs and other tables' members | call 2 · name-only 4 · test 1 | zero — kept, documented (read by hand) |
| Sim | `addonName` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.addonName` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:183`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |
| Sim | `close` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.close` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:202`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |
| Sim | `footer` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.footer` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:136`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |
| Sim | `onClick` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.onClick` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:251`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |
| Sim | `rows` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.rows` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:123`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |
| Sim | `tooltip` (descriptor) | library-internal: SimPanelRender.lua's renderer (`StepPanel`, moved out of SimPanel.lua at Sim minor 9) reads `d.tooltip` off the table SimPanel.lua's adapter builds (`SimPanelRender.lua:234`, line re-pinned at v1.129.0), not off the host's descriptor | call 0 | zero — kept, documented |

## Every export

Consumers lists each calling host with its first production call when there are three or fewer,
and the host names otherwise. Every hit with its file and line is in a run's `hits.tsv` (the v1.129.0 run's is `census-v1.129.0/hits.tsv.gz` in the 2026-12-08 bundle, gzipped, the v1.83.0 run's is `census-v1.83.0/hits.tsv` in the 2026-10-31 bundle, the v1.75.0 run's `census-v1.75.0/hits.tsv` in the 2026-10-22 bundle; the v1.71.0 run's was not kept, see [Method](#method)). A row read by hand names the call site that reading found. Hits for an
export called by three or more hosts are capped there at five per host per class, and the counts
here are uncapped.

| Major | Export | Consumers (first production call per host) | Hits by class | Verdict |
|---|---|---|---|---|
| Core | `lib.ApplySkin` | 15: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 15 · name-only 39 · def 9 · stub 34 · test 117 | consumed (15) |
| Core | `lib.ClassColor` | 6: AuraMaster, CharacterLedger, CombatTrail, MultiMeters, PartyFrameEnhanced, RangeMaster | call 7 · name-only 53 · def 4 · stub 8 · test 51 | consumed (6) |
| Core | `lib.FollowColor` | 4: AbsorbTracker, ItemSearch, KickCD, TradeCraft | call 4 · name-only 3 · stub 5 · test 7 | consumed (4) |
| Core | `lib.HasSettings` | none | call 0 | zero — kept, documented |
| Core | `lib.IsConcatSafe` | 20: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 · name-only 13 · stub 41 · test 105 | consumed (20) |
| Core | `lib.MakeCloseButton` | 19: AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 19 · name-only 32 · def 21 · stub 41 · test 181 | consumed (19) |
| Core | `lib.MakeResizable` | 10: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, QuickComms | call 11 · name-only 18 · def 2 · stub 10 · test 55 | consumed (10) |
| Core | `lib.New` | all 21 | call 21 · name-only 281 · def 49 · stub 33 · test 1240 | consumed (21) |
| Core | `lib.OpenSettings` | AuraMaster `settings/PresetPicker.lua:488` | call 1 · name-only 26 · def 11 · test 65 | thin (1) |
| Core | `lib.PixelSize` | DropWatcher `modules/IconStyle.lua:149`; TradeCraft `modules/MatsBarSlot.lua:126` | call 1 · name-only 2 · def 1 · test 20 | thin (2, read by hand) |
| Core | `lib.PixelStop` | PremadeGroupsFilterExtension `core/CoreSetup.lua:105` | call 1 · name-only 1 · def 1 · stub 1 · test 2 | thin (1) |
| Core | `lib.RGBA` | ConsumableMaster `core/CoreSetup.lua:163`; MultiMeters `core/CoreSetup.lua:243`; QuickComms `settings/SchemaMembers.lua:447` | call 4 · name-only 7 · stub 2 · test 49 | consumed (3) |
| Core | `lib.RaiseStaticPopups` | 5: AuraMaster, CombatTrail, LootHistory, OutfitterReborn, RangeMaster | call 6 · name-only 4 · stub 2 · test 7 | consumed (5) |
| Core | `lib.RefreshPixels` | PremadeGroupsFilterExtension `core/CoreSetup.lua:110` | call 1 · name-only 1 · def 1 · stub 1 · test 3 | thin (1) |
| Core | `lib.RegisterSettingsOpener` | none | call 0 | zero — kept, documented |
| Core | `lib.ResolveColor` | 10: AbsorbTracker, AuraMaster, ConsumableMaster, DropWatcher, KickCD, OutfitterReborn, PanelMaster, PartyFrameEnhanced, QuickComms, RangeMaster | call 11 · name-only 27 · def 1 · stub 9 · test 20 | consumed (10) |
| Core | `lib.SECRET` | 4: AbsorbTracker, KickCD, MultiMeters, RangeMaster | call 4 · name-only 7 · stub 12 · test 351 | consumed (4) |
| Core | `lib.SKIN` | 13: AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 13 · name-only 9 · stub 31 · test 76 | consumed (13) |
| Core | `lib.SafeRegisterEvent` | all 21 | call 21 · name-only 108 · def 1 · stub 34 · test 74 | consumed (21) |
| Core | `lib.SafeRegisterEvents` | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 16 · name-only 6 · def 1 · stub 17 · test 13 | consumed (16) |
| Core | `lib.SafeRegisterUnitEvent` | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 16 · name-only 31 · def 1 · stub 17 · test 18 | consumed (16) |
| Core | `lib.SafeToString` | all 21 | call 21 · name-only 104 · stub 110 · test 195 | consumed (21) |
| Core | `Hide` (descriptor) | none | call 0 | zero — kept, documented |
| Core | `prefix` (descriptor) | all 21 | call 21 | consumed (21) |
| Core | `sep` (descriptor) | PrettyChat `core/CoreSetup.lua:176` | call 1 | thin (1) |
| Core | `sink` (descriptor) | 6: ConsumableMaster, DropWatcher, LibKa0sSkinTester, PremadeGroupsFilterExtension, QuickComms, WhatGroup | call 6 | consumed (6) |
| Tooltip | `lib.AttachTitleTip` | 4: BankLedger, CharacterLedger, CombatTrail, MultiMeters | call 8 · test 6 | consumed (4) |
| Tooltip | `lib.CLOSE_STRINGS` | none | call 0 | zero — kept, documented |
| Tooltip | `lib.CloseTip` | BankLedger `modules/Browser_Chrome.lua:82`; MultiMeters `modules/HeaderControls.lua:522` | call 3 | thin (2) |
| Tooltip | `lib.FollowGrowth` | 7: BankLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, LootHistory, WhatGroup | call 10 · name-only 3 · def 1 · test 34 | consumed (7) |
| Tooltip | `lib.GroupOf` | none | call 0 · name-only 3 · def 2 · test 16 | zero — kept, documented |
| Tooltip | `lib.HideFor` | 11: BankLedger, ConsumableMaster, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 21 · name-only 14 · def 2 · test 47 | consumed (11) |
| Tooltip | `lib.Own` | 6: BankLedger, CombatTrail, ConsumableMaster, MultiMeters, QuickComms, TradeCraft | call 7 · name-only 4 · def 3 · test 24 | consumed (6) |
| Tooltip | `lib.PlaceAttached` | 4: BankLedger, CharacterLedger, CombatTrail, DropWatcher | call 5 · name-only 4 · def 2 · test 82 | consumed (4) |
| Tooltip | `lib.PlaceBeside` | 7: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, MultiMeters, TradeCraft | call 14 · name-only 6 · def 1 · test 109 | consumed (7) |
| Tooltip | `lib.PlaceLauncher` | CharacterLedger `modules/Chrome.lua:299` | call 1 · name-only 1 · def 1 · test 5 | thin (1) |
| Tooltip | `lib.PlaceOr` | 11: BankLedger, ConsumableMaster, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, TradeCraft, WhatGroup | call 21 · name-only 2 · test 66 | consumed (11) |
| Tooltip | `lib.Replace` | OutfitterReborn `core/CoreSetup.lua:152`; TradeCraft `modules/RecipeList.lua:439` | call 2 · name-only 1 · def 1 · test 40 | thin (2) |
| Tooltip | `lib.SetCloseTip` | none | call 0 | zero — kept, documented |
| Tooltip | `lib.SetGroup` | ConsumableMaster `modules/MacroBar.lua:191`; LootHistory `modules/FarmPanel.lua:1006` | call 3 · name-only 5 · def 3 · test 12 | thin (2) |
| Tooltip | `lib.ShowLines` | 4: MultiMeters, QuickComms, RangeMaster, TradeCraft | call 33 · name-only 10 · def 2 · test 90 | consumed (4) |
| Tooltip | `lib.TIP_GAP` | 4: BankLedger, CombatTrail, MultiMeters, QuickComms | call 4 · name-only 9 · stub 1 · test 55 | consumed (4) |
| TooltipBlock | `lib.CurrencyID` | LootHistory `modules/HoldingsTip.lua:500` | call 1 · test 1 | thin (1) |
| TooltipBlock | `lib.HookType` | ItemSearch `modules/ItemSearchTip.lua:1267`; LootHistory `modules/HoldingsTip.lua:709`; TradeCraft `modules/Tooltip.lua:418` | call 5 · test 3 | consumed (3) |
| TooltipBlock | `lib.IsComparison` | ItemSearch `modules/ItemSearchTip.lua:1209`; LootHistory `modules/HoldingsTip.lua:509`; TradeCraft `modules/Tooltip.lua:243` | call 4 · test 1 | consumed (3) |
| TooltipBlock | `lib.ItemID` | ItemSearch `modules/ItemSearchTip.lua:1207`; LootHistory `modules/HoldingsTip.lua:499`; TradeCraft `modules/Tooltip.lua:371` | call 4 · name-only 2 · def 1 · test 1 | consumed (3) |
| TooltipBlock | `lib.LeftLine` | CharacterLedger `modules/Chrome.lua:239`; ItemSearch `modules/ItemSearchTip.lua:1121`; LootHistory `modules/HoldingsTip.lua:493` | call 4 · test 1 | consumed (3) |
| TooltipBlock | `lib.NewBlock` | 4: CharacterLedger, ItemSearch, LootHistory, TradeCraft | call 5 · test 1 | consumed (4) |
| TooltipBlock | `lib.NumLines` | CharacterLedger `modules/Chrome.lua:236` | call 1 · name-only 16 · test 58 | thin (1) |
| TooltipBlock | `lib.RULE_INSET` | none | call 0 · name-only 1 · test 1 | zero — kept, documented |
| TooltipBlock | `lib.RULE_TEXTURE` | none | call 0 · name-only 3 · test 1 | zero — kept, documented |
| TooltipBlock | `lib.RULE_TOKEN` | none | call 0 | zero — kept, documented |
| TooltipBlock | `lib.RightLine` | CharacterLedger `modules/Chrome.lua:240`; ItemSearch `modules/ItemSearchTip.lua:1122` | call 2 | thin (2) |
| TooltipBlock | `lib.ShownItemID` | ItemSearch `modules/ItemSearchKey.lua:53`; LootHistory `core/LauncherSetup.lua:138` | call 2 · test 7 | thin (2) |
| TooltipBlock | `lib.UnhookType` | ItemSearch `modules/ItemSearchTip.lua:1268` | call 2 | thin (1) |
| TooltipBlock | `lib.Writable` | ItemSearch `modules/ItemSearchTip.lua:1206`; LootHistory `modules/HoldingsTip.lua:508`; TradeCraft `modules/Tooltip.lua:243` | call 4 · test 1 | consumed (3) |
| TooltipBlock | `AppendRows` (instance) | ItemSearch `modules/ItemSearchTip.lua:1077`; LootHistory `modules/HoldingsTip.lua:517`; TradeCraft `modules/Tooltip.lua:318` | call 4 · test 4 | consumed (3) |
| TooltipBlock | `Color` (instance) | none | call 0 · name-only 176 · def 7 · stub 22 · test 487 | zero — kept, documented |
| TooltipBlock | `Guard` (instance) | ItemSearch `modules/ItemSearchTip.lua:1252`; LootHistory `modules/HoldingsTip.lua:530`; TradeCraft `modules/Tooltip.lua:372` | call 4 · test 31 | consumed (3) |
| TooltipBlock | `Hang` (instance) | ItemSearch `modules/ItemSearchTip.lua:1002` | call 2 | thin (1) |
| TooltipBlock | `Held` (instance) | none | call 0 · name-only 3 · def 2 · test 89 | zero — kept, documented |
| TooltipBlock | `Hung` (instance) | none | call 0 · test 9 | zero — kept, documented |
| TooltipBlock | `LineFont` (instance) | CharacterLedger `modules/Chrome.lua:239`; ItemSearch `modules/ItemSearchTip.lua:1107`; LootHistory `modules/HoldingsTip.lua:493` | call 4 · name-only 2 · test 4 | consumed (3, read by hand) |
| TooltipBlock | `Mark` (instance) | 4: CharacterLedger, ItemSearch, LootHistory, TradeCraft | call 3 · name-only 49 · def 5 · stub 20 · test 155 | consumed (4, read by hand) |
| TooltipBlock | `Marked` (instance) | ItemSearch `modules/ItemSearchTip.lua:1134`; LootHistory `modules/HoldingsTip.lua:513`; TradeCraft `modules/Tooltip.lua:313` | call 5 · name-only 2 · def 1 · test 4 | consumed (3) |
| TooltipBlock | `MinWidth` (instance) | CharacterLedger `modules/Chrome.lua:221` | call 0 · name-only 10 · def 5 · test 29 | thin (1, read by hand) |
| TooltipBlock | `ReleaseAll` (instance) | ItemSearch `modules/ItemSearchTip.lua:1277`; LootHistory `modules/HoldingsTip.lua:736`; TradeCraft `modules/Tooltip.lua:529` | call 3 · name-only 82 · def 14 · test 57 | consumed (3) |
| TooltipBlock | `Repaint` (instance) | ItemSearch `modules/ItemSearchTip.lua:199` | call 1 · name-only 12 · def 6 · test 17 | thin (1) |
| TooltipBlock | `ResetWidth` (instance) | none | call 0 | zero — kept, documented |
| TooltipBlock | `RestoreFonts` (instance) | CharacterLedger `modules/BrokerTooltip.lua:320` | call 0 · name-only 2 | thin (1, read by hand) |
| TooltipBlock | `RuleOf` (instance) | none | call 0 · test 20 | zero — kept, documented |
| TooltipBlock | `Separator` (instance) | ItemSearch `modules/ItemSearchTip.lua:1155`; LootHistory `modules/HoldingsTip.lua:491` | call 3 · test 12 | thin (2) |
| TooltipBlock | `Unmark` (instance) | none | call 0 | zero — kept, documented |
| TooltipBlock | `colorOf` (descriptor) | ItemSearch `modules/ItemSearchTip.lua:176`; LootHistory `modules/HoldingsTip.lua:66` | call 2 | thin (2) |
| TooltipBlock | `name` (descriptor) | 4: CharacterLedger, ItemSearch, LootHistory, TradeCraft | call 4 | consumed (4) |
| TooltipBlock | `onClear` (descriptor) | CharacterLedger `modules/Chrome.lua:181` | call 1 | thin (1) |
| TooltipBlock | `owner` (descriptor) | CharacterLedger `modules/Chrome.lua:181`; LootHistory `modules/HoldingsTip.lua:65`; TradeCraft `modules/Tooltip.lua:56` | call 3 | consumed (3) |
| TooltipBlock | `perf` (descriptor) | ItemSearch `modules/ItemSearchTip.lua:176`; LootHistory `modules/HoldingsTip.lua:65`; TradeCraft `modules/Tooltip.lua:56` | call 3 | consumed (3) |
| TooltipBlock | `perfKey` (descriptor) | LootHistory `modules/HoldingsTip.lua:65`; TradeCraft `modules/Tooltip.lua:57` | call 2 | thin (2) |
| Env | `lib.GetAddOnMetadata` | all 21 | call 21 · name-only 40 · def 1 · test 144 | consumed (21) |
| Env | `lib.GetPlayerMapID` | BankLedger `core/EnvSetup.lua:83`; LootHistory `core/Compat.lua:102` | call 2 · test 3 | thin (2) |
| Env | `lib.GetZone` | BankLedger `core/EnvSetup.lua:99`; LootHistory `core/Compat.lua:93` | call 2 · test 3 | thin (2) |
| Env | `lib.Version` | all 21 | call 21 · name-only 70 · def 26 · stub 33 · test 348 | consumed (21) |
| Compat | `lib.BankerKind` | LootHistory `core/CompatClient.lua:233`; OutfitterReborn `core/Compat.lua:855` | call 2 · name-only 1 · test 17 | thin (2) |
| Compat | `lib.CONTAINER_PATTERNS_BY_CLIENT` | BankLedger `core/Compat.lua:133`; LootHistory `core/CompatClient.lua:198` | call 2 · test 15 | thin (2) |
| Compat | `lib.CanAccess` | 6: AuraMaster, CombatTrail, DropWatcher, MultiMeters, OutfitterReborn, RangeMaster | call 6 · name-only 34 · test 75 | consumed (6) |
| Compat | `lib.CanViewCharacterBank` | BankLedger `core/Compat.lua:142`; LootHistory `core/CompatClient.lua:204` | call 2 · name-only 3 · def 1 · test 28 | thin (2) |
| Compat | `lib.CharacterKey` | 7: BankLedger, DropWatcher, LootHistory, MultiMeters, PremadeGroupsFilterExtension, QuickComms, WhatGroup | call 11 · name-only 6 · def 4 · test 34 | consumed (7) |
| Compat | `lib.ClientKey` | 10: AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LootHistory, OutfitterReborn, QuickComms, RangeMaster | call 10 · name-only 68 · def 4 · test 179 | consumed (10) |
| Compat | `lib.ContainerGroups` | BankLedger `core/Compat.lua:129`; LootHistory `core/CompatClient.lua:187`; OutfitterReborn `core/Compat.lua:848` | call 3 · name-only 2 · test 20 | consumed (3) |
| Compat | `lib.ForClient` | 9: AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LootHistory, OutfitterReborn, RangeMaster | call 9 · name-only 85 · def 3 · test 104 | consumed (9) |
| Compat | `lib.GetSpecialization` | 7: CombatTrail, ConsumableMaster, KickCD, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, RangeMaster | call 8 · name-only 17 · test 76 | consumed (7) |
| Compat | `lib.GetSpecializationInfo` | 7: CombatTrail, ConsumableMaster, KickCD, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, RangeMaster | call 8 · name-only 14 · def 1 · test 92 | consumed (7) |
| Compat | `lib.GetSpellCooldown` | KickCD `core/Compat.lua:101`; WhatGroup `core/Compat.lua:97` | call 2 · name-only 5 · def 1 · test 105 | thin (2) |
| Compat | `lib.GetSpellInfo` | 4: AuraMaster, KickCD, MultiMeters, RangeMaster | call 4 · name-only 37 · def 1 · test 161 | consumed (4) |
| Compat | `lib.GetSpellName` | ConsumableMaster `core/Compat.lua:124`; LootHistory `core/Compat.lua:186`; WhatGroup `core/Compat.lua:52` | call 3 · name-only 22 · test 136 | consumed (3) |
| Compat | `lib.GetSpellTexture` | KickCD `core/Compat.lua:160`; MultiMeters `core/Compat.lua:79`; WhatGroup `core/Compat.lua:60` | call 3 · name-only 16 · test 83 | consumed (3) |
| Compat | `lib.IsForever` | 7: AuraMaster, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, RangeMaster | call 7 · name-only 20 · def 3 · test 127 | consumed (7) |
| Compat | `lib.IsRetail` | 7: AuraMaster, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, RangeMaster | call 7 · name-only 1 · def 2 · test 59 | consumed (7) |
| Compat | `lib.IsSafeKey` | 7: AuraMaster, CombatTrail, DropWatcher, MultiMeters, OutfitterReborn, QuickComms, RangeMaster | call 7 · name-only 74 · test 60 | consumed (7) |
| Compat | `lib.IsSecret` | 16: AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 16 · name-only 260 · def 1 · test 137 | consumed (16) |
| Compat | `lib.NumPurchasedBankTabs` | LootHistory `core/CompatClient.lua:215` | call 1 · name-only 1 · test 21 | thin (1) |
| Compat | `lib.RealmKey` | 6: BankLedger, CombatTrail, LootHistory, MultiMeters, PremadeGroupsFilterExtension, WhatGroup | call 8 · name-only 3 · def 2 · test 22 | consumed (6) |
| Compat | `lib.RegionalNames` | 9: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, WhatGroup | call 9 · name-only 27 · def 1 · test 45 | consumed (9) |
| Compat | `lib.UnitCharacterName` | 11: BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, WhatGroup | call 12 · name-only 23 · def 6 · test 69 | consumed (11) |
| Compat | `lib.UnreadyBankContainers` | BankLedger `core/Compat.lua:148`; LootHistory `core/CompatClient.lua:256` | call 2 · name-only 3 · test 22 | thin (2) |
| Role | `lib.Groups` | QuickComms `core/Compat.lua:457` | call 2 · name-only 45 · def 5 · test 255 | thin (1) |
| Role | `lib.Resolve` | DropWatcher `core/CompatClient.lua:147`; QuickComms `core/Compat.lua:220` | call 3 · name-only 126 · def 22 · stub 21 · test 409 | thin (2) |
| Role | `lib.SetOverride` | DropWatcher `core/CompatClient.lua:170`; QuickComms `core/Compat.lua:257` | call 4 · name-only 42 · test 33 | thin (2) |
| Role | `lib.Spec` | QuickComms `core/Compat.lua:135` | call 2 · name-only 15 · def 2 · test 58 | thin (1) |
| Role | `lib.SpecsForClass` | QuickComms `core/Compat.lua:271` | call 2 · name-only 1 · def 1 · test 1 | thin (1) |
| Role | `lib.TALENT_GROUP_ROLE` | none | call 0 | zero — kept, documented |
| Lifecycle | `lib.HOLD_DISABLED` | all 21 | call 23 · name-only 50 · stub 16 · test 37 | consumed (21) |
| Lifecycle | `lib.HOLD_PERF` | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, OutfitterReborn, PanelMaster, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 16 · name-only 5 · stub 14 · test 150 | consumed (16) |
| Lifecycle | `lib.New` | 18: AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, TradeCraft, WhatGroup | call 18 · name-only 284 · def 49 · stub 33 · test 1240 | consumed (18) |
| Lifecycle | `Hold` (instance) | none | call 0 · name-only 6 · def 6 · stub 38 · test 180 | zero — kept, documented |
| Lifecycle | `Holds` (instance) | all 21 | call 32 · stub 23 · test 32 | consumed (21) |
| Lifecycle | `IsDown` (instance) | all 21 | call 46 · name-only 19 · def 1 · stub 19 · test 78 | consumed (21) |
| Lifecycle | `IsHeld` (instance) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 25 · stub 24 · test 41 | consumed (19) |
| Lifecycle | `PrintHolds` (instance) | none | call 0 · stub 19 · test 6 | zero — kept, documented |
| Lifecycle | `Reevaluate` (instance) | 13: AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, WhatGroup | call 13 · name-only 11 · def 2 · stub 20 · test 23 | consumed (13) |
| Lifecycle | `Release` (instance) | none | call 0 · name-only 26 · def 11 · stub 37 · test 240 | zero — kept, documented |
| Lifecycle | `Set` (instance) | all 21 | call 36 · name-only 317 · def 36 · stub 47 · test 3824 | consumed (21) |
| Lifecycle | `name` (instance) | none | call 0 · name-only 1367 · def 10 · stub 336 · test 16551 | zero — kept, documented |
| Lifecycle | `debug` (descriptor) | all 21 | call 21 | consumed (21) |
| Lifecycle | `name` (descriptor) | all 21 | call 21 | consumed (21) |
| Lifecycle | `print` (descriptor) | all 21 | call 21 | consumed (21) |
| Lifecycle | `standDown` (descriptor) | all 21 | call 21 | consumed (21) |
| Lifecycle | `standUp` (descriptor) | all 21 | call 21 | consumed (21) |
| Bus | `lib.Catalog` | 16: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 17 · name-only 6 · def 1 · stub 13 · test 67 | consumed (16) |
| Bus | `lib.New` | 12: AbsorbTracker, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 12 · name-only 290 · def 49 · stub 33 · test 1240 | consumed (12) |
| Bus | `NewTarget` (instance) | 6: CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms | call 32 · name-only 6 · stub 13 · test 51 | consumed (6) |
| Bus | `StandDown` (instance) | 6: CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms | call 6 · name-only 56 · def 44 · stub 32 · test 125 | consumed (6) |
| Bus | `StandUp` (instance) | 6: CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms | call 6 · name-only 43 · def 29 · stub 34 · test 96 | consumed (6) |
| Bus | `isDown` (descriptor) | 6: CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms | call 6 | consumed (6) |
| Bus | `name` (descriptor) | 6: CombatTrail, ConsumableMaster, DropWatcher, OutfitterReborn, PartyFrameEnhanced, QuickComms | call 6 | consumed (6) |
| Schema | `lib.New` | all 21 | call 22 · name-only 280 · def 49 · stub 33 · test 1240 | consumed (21) |
| Schema | `lib.Read` | 12: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster, TradeCraft | call 27 · name-only 41 · def 30 · stub 7 · test 203 | consumed (12) |
| Schema | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Schema | `lib.SameValue` | AuraMaster `settings/Schema.lua:600`; BankLedger `settings/Schema.lua:891` | call 2 · name-only 17 · def 16 · stub 4 · test 22 | thin (2) |
| Schema | `lib.SplitPath` | 8: AuraMaster, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, TradeCraft | call 8 · name-only 54 · def 20 · stub 6 · test 12 | consumed (8) |
| Schema | `lib.Write` | 7: AbsorbTracker, AuraMaster, CombatTrail, KickCD, PanelMaster, PartyFrameEnhanced, RangeMaster | call 9 · name-only 36 · def 21 · stub 4 · test 40 | consumed (7) |
| Schema | `AddRows` (instance) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 22 · name-only 21 · def 19 · stub 2 · test 18 | consumed (15) |
| Schema | `AllRows` (instance) | 5: AbsorbTracker, BankLedger, OutfitterReborn, PrettyChat, RangeMaster | call 9 · name-only 9 · def 18 · stub 4 · test 35 | consumed (5) |
| Schema | `ApplyDefault` (instance) | 12: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 18 · name-only 58 · def 20 · stub 21 · test 137 | consumed (12) |
| Schema | `BulkAdd` (instance) | AuraMaster `settings/Schema.lua:620`; PrettyChat `settings/Schema.lua:862` | call 2 · name-only 1 · def 16 · stub 2 · test 7 | thin (2) |
| Schema | `BulkBegin` (instance) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster, TradeCraft | call 25 · name-only 25 · def 18 · stub 9 · test 37 | consumed (13) |
| Schema | `BulkEnd` (instance) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster, TradeCraft | call 25 · name-only 25 · def 18 · stub 9 · test 44 | consumed (13) |
| Schema | `BulkRun` (instance) | 11: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster | call 15 · name-only 10 · def 18 · stub 9 · test 17 | consumed (11) |
| Schema | `ConsumeResetCount` (instance) | 4: AbsorbTracker, KickCD, PartyFrameEnhanced, RangeMaster | call 4 · name-only 15 · def 16 · stub 2 · test 10 | consumed (4) |
| Schema | `CountOffDefault` (instance) | PrettyChat `settings/Schema.lua:670` | call 1 · def 16 · stub 2 · test 6 | thin (1) |
| Schema | `Default` (instance) | BankLedger `settings/Schema.lua:916`; PanelMaster `settings/Schema.lua:929` | call 2 · name-only 10 · def 18 · stub 21 · test 2448 | thin (2) |
| Schema | `FindRow` (instance) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 48 · name-only 56 · def 18 · stub 12 · test 417 | consumed (15) |
| Schema | `Get` (instance) | 14: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 24 · name-only 603 · def 62 · stub 19 · test 2693 | consumed (14) |
| Schema | `InBulk` (instance) | AbsorbTracker `settings/Appearance.lua:268`; AuraMaster `settings/Schema.lua:582`; CharacterLedger `settings/OptionsSetup.lua:37` | call 5 · name-only 3 · def 16 · stub 2 · test 17 | consumed (3) |
| Schema | `Reindex` (instance) | AuraMaster `settings/Schema.lua:292` | call 1 · name-only 1 · def 17 · stub 2 · test 15 | thin (1) |
| Schema | `ResetCounted` (instance) | 7: AbsorbTracker, CharacterLedger, ItemSearch, KickCD, PartyFrameEnhanced, RangeMaster, TradeCraft | call 7 · name-only 7 · def 16 · stub 2 · test 6 | consumed (7) |
| Schema | `Set` (instance) | 14: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 36 · name-only 317 · def 36 · stub 47 · test 3824 | consumed (14) |
| Schema | `SetMany` (instance) | 5: CharacterLedger, ConsumableMaster, MultiMeters, OutfitterReborn, PanelMaster | call 6 · name-only 16 · def 18 · stub 5 · test 142 | consumed (5) |
| Schema | `Validate` (instance) | 12: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster, TradeCraft | call 13 · name-only 11 · def 21 · stub 2 · test 33 | consumed (12) |
| Schema | `L` (descriptor) | BankLedger `settings/Schema.lua:882`; MultiMeters `settings/Schema_Paths.lua:615`; PanelMaster `settings/Schema.lua:606` | call 3 | consumed (3) |
| Schema | `resetExempt` (descriptor) | 12: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PartyFrameEnhanced, RangeMaster, TradeCraft | call 12 | consumed (12) |
| Schema | `rows` (descriptor) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 16 | consumed (15) |
| Schema | `writeThrough` (descriptor) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Pool | `lib.Acquire` | 12: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, TradeCraft | call 62 · name-only 29 · def 18 · test 80 | consumed (12) |
| Pool | `lib.AcquireKeyed` | KickCD `modules/IconGrid.lua:215`; RangeMaster `modules/Container.lua:893` | call 3 · def 4 · test 8 | thin (2) |
| Pool | `lib.Counts` | LootHistory `modules/Diagnostics.lua:350`; TradeCraft `modules/MatsBar.lua:566` | call 4 · name-only 19 · def 17 · test 110 | thin (2) |
| Pool | `lib.CountsKeyed` | KickCD `modules/Diagnostics.lua:188`; RangeMaster `modules/Container.lua:1124` | call 3 · def 4 · test 7 | thin (2) |
| Pool | `lib.New` | 12: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, TradeCraft | call 51 · name-only 251 · def 49 · stub 33 · test 1240 | consumed (12) |
| Pool | `lib.NewKeyed` | KickCD `modules/IconGrid.lua:114`; RangeMaster `modules/Container.lua:145` | call 4 · def 4 · test 5 | thin (2) |
| Pool | `lib.ReleaseAll` | 12: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, TradeCraft | call 68 · name-only 17 · def 14 · test 57 | consumed (12) |
| Pool | `lib.ReleaseAllKeyed` | KickCD `modules/IconGrid.lua:232`; RangeMaster `modules/Container.lua:1072` | call 5 · def 4 · test 6 | thin (2) |
| Item | `lib.BonusIDsFromLink` | BankLedger `core/Util.lua:133`; LootHistory `modules/Export.lua:40`; OutfitterReborn `core/ItemSetup.lua:20` | call 4 · name-only 1 · def 3 · test 35 | consumed (3) |
| Item | `lib.ItemIDFromLink` | 5: BankLedger, ConsumableMaster, DropWatcher, LootHistory, OutfitterReborn | call 19 · name-only 1 · def 5 · test 36 | consumed (5) |
| Item | `lib.LoadItem` | 4: BankLedger, ConsumableMaster, DropWatcher, LootHistory | call 7 · def 3 · test 26 | consumed (4) |
| Item | `lib.QualityFromLink` | LootHistory `core/Compat.lua:254` | call 1 · def 3 · test 9 | thin (1) |
| Item | `lib.QualityLabel` | BankLedger `core/Constants.lua:268`; DropWatcher `modules/InsightsFilters.lua:327`; LootHistory `core/Constants.lua:526` | call 23 · def 3 · test 26 | consumed (3) |
| ForeverDB | `lib.Available` | ItemSearch `modules/ItemSearch.lua:169`; TradeCraft `modules/Classify.lua:46` | call 3 · name-only 15 · def 4 · test 25 | thin (2) |
| ForeverDB | `lib.FullCost` | ItemSearch `modules/Diagnostics.lua:56` | call 2 | thin (1) |
| ForeverDB | `lib.FullStatus` | ItemSearch `modules/Diagnostics.lua:62`; TradeCraft `modules/Diagnostics.lua:74` | call 7 · def 2 · test 3 | thin (2) |
| ForeverDB | `lib.IsLoaded` | TradeCraft `core/WaypointSetup.lua:47` | call 6 · def 2 · test 1 | thin (1) |
| ForeverDB | `lib.Item` | ItemSearch `modules/ItemSearchModel.lua:242`; TradeCraft `modules/Classify.lua:243` | call 1 · name-only 73 · def 4 · test 926 | thin (2, read by hand) |
| ForeverDB | `lib.ItemSources` | ItemSearch `modules/ItemSearchModel.lua:607`; TradeCraft `modules/Classify.lua:126` | call 2 · name-only 1 · def 1 · test 16 | thin (2, read by hand) |
| ForeverDB | `lib.LoadFull` | ItemSearch `modules/ItemSearch.lua:235`; TradeCraft `modules/TreeView.lua:86` | call 2 · def 2 · test 5 | thin (2) |
| ForeverDB | `lib.Meta` | ItemSearch `modules/ItemSearchWindow.lua:873` | call 0 · name-only 46 · def 24 · test 145 | thin (1, read by hand) |
| ForeverDB | `lib.NPC` | ItemSearch `modules/ItemSearchModel.lua:234`; TradeCraft `modules/Classify.lua:238` | call 3 · name-only 4 · def 1 · stub 2 · test 129 | thin (2, read by hand) |
| ForeverDB | `lib.Object` | ItemSearch `modules/ItemSearchModel.lua:224`; TradeCraft `modules/Classify.lua:96` | call 2 · name-only 3 · def 3 · stub 17 · test 168 | thin (2, read by hand) |
| ForeverDB | `lib.Quest` | ItemSearch `modules/ItemSearchModel.lua:418` | call 0 · name-only 2 · def 1 · test 32 | thin (1, read by hand) |
| ForeverDB | `lib.QuestsForItem` | ItemSearch `modules/ItemSearch.lua:154` | call 1 · name-only 1 · def 3 · test 3 | thin (1) |
| ForeverDB | `lib.RewardFrom` | ItemSearch `modules/ItemSearchModel.lua:613` | call 0 · name-only 1 · def 3 · test 3 | thin (1, read by hand) |
| ForeverDB | `lib.SearchItems` | ItemSearch `modules/ItemSearch.lua:155` | call 1 · name-only 2 · def 3 · test 7 | thin (1) |
| ForeverDB | `lib.SkinnedFrom` | ItemSearch `modules/ItemSearchModel.lua:546`; TradeCraft `modules/Classify.lua:108` | call 2 · name-only 1 · def 3 · test 3 | thin (2, read by hand) |
| ForeverDB | `lib.Spots` | ItemSearch `modules/ItemSearch.lua:384`; TradeCraft `core/WaypointSetup.lua:48` | call 2 · name-only 2 · def 1 · test 7 | thin (2, read by hand) |
| ForeverDB | `lib.StartsQuest` | ItemSearch `modules/ItemSearchModel.lua:614` | call 0 · name-only 1 · def 1 · test 2 | thin (1, read by hand) |
| ForeverDB | `lib.Status` | ItemSearch `modules/ItemSearch.lua:108`; TradeCraft `modules/Diagnostics.lua:71` | call 3 · name-only 27 · def 18 · test 221 | thin (2) |
| ForeverDB | `lib.TrainerSpells` | none | call 0 | zero — kept, documented |
| ForeverDB | `lib.VendorPrice` | none | call 0 · def 2 · test 1 | zero — kept, documented |
| ForeverDB | `lib.VendorPriceAt` | ItemSearch `modules/ItemSearchModel.lua:517` | call 0 · name-only 2 · def 3 · test 4 | thin (1, read by hand) |
| ForeverDB | `lib.WorldToMap` | none | call 0 | zero — kept, documented |
| Recipes | `lib.Build` | ItemSearch `modules/Diagnostics.lua:64`; TradeCraft `modules/Diagnostics.lua:78` | call 2 · name-only 81 · def 80 · test 511 | thin (2) |
| Recipes | `lib.ByMade` | TradeCraft `modules/Classify.lua:120` | call 2 · test 11 | thin (1) |
| Recipes | `lib.ByReagent` | ItemSearch `modules/ItemSearchModel.lua:474`; TradeCraft `modules/ReagentCard.lua:133` | call 3 · name-only 1 · test 18 | thin (2, read by hand) |
| Recipes | `lib.Count` | ItemSearch `modules/Diagnostics.lua:64`; TradeCraft `modules/Diagnostics.lua:78` | call 3 · name-only 38 · def 28 · test 487 | thin (2) |
| Recipes | `lib.GatherNode` | ItemSearch `modules/ItemSearchModel.lua:125`; TradeCraft `modules/Classify.lua:97` | call 3 · test 11 | thin (2) |
| Recipes | `lib.Get` | ItemSearch `modules/ItemSearch.lua:340`; TradeCraft `core/Compat.lua:698` | call 5 · name-only 622 · def 62 · stub 19 · test 2693 | thin (2, read by hand) |
| Recipes | `build` (descriptor) | none | call 0 | zero — kept, documented |
| Recipes | `rows` (descriptor) | none | call 0 | zero — kept, documented |
| Verdict | `lib.C` | ItemSearch `core/Constants.lua:230` | call 1 · name-only 50 · def 2 · test 3351 | thin (1) |
| Verdict | `lib.CLIENTS` | none | call 0 · test 11 | zero — kept, documented |
| Verdict | `lib.ClassData` | DropWatcher `core/VerdictViews.lua:36` | call 5 · name-only 10 · test 12 | thin (1) |
| Verdict | `lib.Collect` | DropWatcher `core/VerdictViews.lua:237` | call 1 · name-only 8 · def 6 · test 18 | thin (1) |
| Verdict | `lib.Equippability` | DropWatcher `core/VerdictViews.lua:98` | call 1 · def 1 · test 3 | thin (1) |
| Verdict | `lib.Evaluate` | DropWatcher `core/VerdictViews.lua:95` | call 1 · name-only 15 · def 4 · test 155 | thin (1) |
| Verdict | `lib.EventsFor` | DropWatcher `core/VerdictSetup.lua:139`; ItemSearch `core/VerdictSetup.lua:80` | call 2 · def 1 · test 7 | thin (2) |
| Verdict | `lib.Facts` | DropWatcher `core/VerdictViews.lua:157` | call 3 · name-only 6 · def 2 · test 1 | thin (1) |
| Verdict | `lib.Gear` | DropWatcher `core/VerdictViews.lua:183` | call 2 · name-only 20 · def 1 · test 91 | thin (1) |
| Verdict | `lib.ItemRead` | DropWatcher `core/VerdictViews.lua:136` | call 1 · name-only 13 · test 14 | thin (1) |
| Verdict | `lib.ItemVerdict` | DropWatcher `core/VerdictViews.lua:99` | call 1 · name-only 1 | thin (1) |
| Verdict | `lib.New` | DropWatcher `core/VerdictSetup.lua:193`; ItemSearch `core/VerdictSetup.lua:136` | call 2 · name-only 300 · def 49 · stub 33 · test 1240 | thin (2) |
| Verdict | `lib.OffSpec` | DropWatcher `core/VerdictViews.lua:106` | call 1 · name-only 31 · test 27 | thin (1) |
| Verdict | `lib.Reads` | none | call 0 · stub 1 · test 12 | zero — kept, documented |
| Verdict | `lib.Score` | DropWatcher `core/VerdictViews.lua:203` | call 1 · name-only 14 · def 4 · test 114 | thin (1) |
| Verdict | `lib.Settings` | DropWatcher `defaults/Profile.lua:159`; ItemSearch `defaults/Profile.lua:11` | call 5 · name-only 435 · def 7 · stub 23 · test 2000 | thin (2) |
| Verdict | `lib.SubClassKey` | DropWatcher `core/VerdictViews.lua:101` | call 1 · def 1 · test 1 | thin (1) |
| Verdict | `lib.TierTokens` | DropWatcher `core/VerdictViews.lua:121` | call 1 · name-only 2 · test 15 | thin (1) |
| Verdict | `lib.TrackDelta` | DropWatcher `core/VerdictViews.lua:100` | call 1 | thin (1) |
| Verdict | `lib.VerdictModeFor` | none | call 0 · def 1 | zero — kept, documented |
| Verdict | `BagItemLevelQuality` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Verdict | `BagItemLink` (instance) | none | call 0 · name-only 4 · def 2 · test 3 | zero — kept, documented |
| Verdict | `BagSlotCount` (instance) | none | call 0 · name-only 4 · def 2 · test 3 | zero — kept, documented |
| Verdict | `CanRequestItemLoad` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `CanRequestSpellLoad` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `Candidate` (instance) | DropWatcher `core/VerdictViews.lua:189` | call 1 · name-only 5 · def 3 · test 33 | thin (1) |
| Verdict | `Changed` (instance) | none | call 0 · name-only 59 · def 9 · test 54 | zero — kept, documented |
| Verdict | `ClassData` (instance) | DropWatcher `core/VerdictViews.lua:36` | call 5 · name-only 10 · test 12 | thin (1) |
| Verdict | `Client` (instance) | none | call 0 · def 1 · test 45 | zero — kept, documented |
| Verdict | `CollectionsChanged` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `Config` (instance) | none | call 0 · name-only 83 · def 9 · test 87 | zero — kept, documented |
| Verdict | `Debug` (instance) | none | call 0 · name-only 1116 · stub 82 · test 706 | zero — kept, documented |
| Verdict | `DebugOnce` (instance) | none | call 0 · name-only 52 · def 3 · stub 35 · test 46 | zero — kept, documented |
| Verdict | `EffectiveItemLevel` (instance) | DropWatcher `core/VerdictViews.lua:147` | call 1 · test 7 | thin (1) |
| Verdict | `Events` (instance) | none | call 0 · name-only 5 · def 1 · test 42 | zero — kept, documented |
| Verdict | `Facts` (instance) | DropWatcher `core/VerdictViews.lua:157` | call 3 · name-only 6 · def 2 · test 1 | thin (1) |
| Verdict | `FactsCounts` (instance) | DropWatcher `core/VerdictViews.lua:164` | call 1 | thin (1) |
| Verdict | `GearScheduled` (instance) | DropWatcher `core/VerdictViews.lua:198` | call 1 | thin (1) |
| Verdict | `GetDetailedItemLevel` (instance) | none | call 0 · name-only 3 · def 1 · test 3 | zero — kept, documented |
| Verdict | `GetItemInfo` (instance) | none | call 0 · name-only 47 · def 4 · test 172 | zero — kept, documented |
| Verdict | `GetItemSpecs` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `GetItemStats` (instance) | none | call 0 · test 14 | zero — kept, documented |
| Verdict | `GetItemUniqueness` (instance) | none | call 0 · test 1 | zero — kept, documented |
| Verdict | `GetItemUpgradeInfo` (instance) | none | call 0 · def 1 · test 6 | zero — kept, documented |
| Verdict | `GlobalString` (instance) | none | call 0 · name-only 7 · def 1 · test 16 | zero — kept, documented |
| Verdict | `InventoryItemLevel` (instance) | none | call 0 · name-only 1 · def 2 · test 5 | zero — kept, documented |
| Verdict | `InventoryItemLink` (instance) | none | call 0 · name-only 11 · def 3 · test 25 | zero — kept, documented |
| Verdict | `IsCosmeticItem` (instance) | none | call 0 · name-only 3 · def 1 · test 15 | zero — kept, documented |
| Verdict | `IsItemBindToAccount` (instance) | none | call 0 · test 3 | zero — kept, documented |
| Verdict | `IsItemBindToAccountUntilEquip` (instance) | none | call 0 · test 2 | zero — kept, documented |
| Verdict | `IsSecret` (instance) | none | call 0 · name-only 276 · def 1 · test 137 | zero — kept, documented |
| Verdict | `IsStoodDown` (instance) | none | call 0 · name-only 433 · def 20 · stub 2 · test 303 | zero — kept, documented |
| Verdict | `IsToy` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ItemClassRestriction` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ItemEquipLoc` (instance) | none | call 0 · name-only 2 · def 1 · test 6 | zero — kept, documented |
| Verdict | `ItemIDFromLink` (instance) | none | call 0 · name-only 20 · def 5 · test 36 | zero — kept, documented |
| Verdict | `ItemLevelAt` (instance) | DropWatcher `core/VerdictViews.lua:149` | call 1 · name-only 1 · test 4 | thin (1) |
| Verdict | `ItemOpens` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ItemPrimaryStats` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ItemUseText` (instance) | none | call 0 · def 1 · test 3 | zero — kept, documented |
| Verdict | `Judge` (instance) | ItemSearch `modules/ItemSearchVerdict.lua:798` | call 1 · def 1 · test 11 | thin (1) |
| Verdict | `JudgeFacts` (instance) | none | call 0 · test 1 | zero — kept, documented |
| Verdict | `LoadItem` (instance) | none | call 0 · name-only 7 · def 3 · test 26 | zero — kept, documented |
| Verdict | `MountCollected` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `MountFromItem` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `OffSpecGear` (instance) | DropWatcher `core/VerdictViews.lua:191` | call 1 · test 11 | thin (1) |
| Verdict | `OnGearDeferEnd` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `OnGearEvent` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PawnClassScales` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PawnCustomScale` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PawnIsReady` (instance) | none | call 0 · name-only 3 · def 1 · test 22 | zero — kept, documented |
| Verdict | `PawnItemData` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PawnItemValue` (instance) | none | call 0 · name-only 1 · def 1 · test 6 | zero — kept, documented |
| Verdict | `PawnScale` (instance) | DropWatcher `core/VerdictViews.lua:231` | call 0 · name-only 2 | thin (1, read by hand) |
| Verdict | `PawnScaleForSpec` (instance) | none | call 0 · name-only 1 · def 1 · test 12 | zero — kept, documented |
| Verdict | `PawnScorer` (instance) | DropWatcher `core/VerdictViews.lua:232` | call 0 · name-only 2 | thin (1, read by hand) |
| Verdict | `PawnUpgradeInfo` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PawnVisibleScale` (instance) | none | call 0 · name-only 1 · def 1 · test 11 | zero — kept, documented |
| Verdict | `PerfNote` (instance) | none | call 0 · test 2 | zero — kept, documented |
| Verdict | `PerfStart` (instance) | none | call 0 · test 2 | zero — kept, documented |
| Verdict | `PetCollected` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PetSpeciesFromItem` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `PlayerHasTransmog` (instance) | none | call 0 · test 9 | zero — kept, documented |
| Verdict | `PlayerRole` (instance) | DropWatcher `core/VerdictSetup.lua:165` | call 0 · name-only 3 · def 2 · test 15 | thin (1, read by hand) |
| Verdict | `PlayerSpecID` (instance) | none | call 0 · name-only 14 · def 2 · test 41 | zero — kept, documented |
| Verdict | `PlayerTalentTree` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ProfessionSkillLines` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `QualityAt` (instance) | DropWatcher `core/VerdictViews.lua:150` | call 1 · name-only 1 · test 4 | thin (1) |
| Verdict | `QualityFromLink` (instance) | none | call 0 · name-only 1 · def 3 · test 9 | zero — kept, documented |
| Verdict | `QualityOf` (instance) | DropWatcher `core/VerdictViews.lua:148` | call 1 · name-only 6 · test 6 | thin (1) |
| Verdict | `ReadFacts` (instance) | DropWatcher `core/VerdictViews.lua:159` | call 1 · test 2 | thin (1) |
| Verdict | `ReadGear` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `ReadTooltipLine` (instance) | none | call 0 · name-only 2 · def 1 · test 1 | zero — kept, documented |
| Verdict | `RecipeKnown` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `RefreshGear` (instance) | DropWatcher `core/VerdictViews.lua:194` | call 1 · test 2 | thin (1) |
| Verdict | `Request` (instance) | DropWatcher `core/VerdictViews.lua:162` | call 1 · name-only 58 · def 10 · test 223 | thin (1) |
| Verdict | `RequestSpellLoad` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `RereadCollections` (instance) | DropWatcher `core/VerdictViews.lua:166` | call 1 · name-only 1 · test 5 | thin (1) |
| Verdict | `ScheduleGear` (instance) | none | call 0 · test 1 | zero — kept, documented |
| Verdict | `ScoreFor` (instance) | DropWatcher `core/VerdictViews.lua:228` | call 1 · name-only 2 · test 4 | thin (1) |
| Verdict | `Scorer` (instance) | DropWatcher `core/VerdictViews.lua:226` | call 1 · name-only 1 · test 9 | thin (1) |
| Verdict | `ScorerInUse` (instance) | DropWatcher `core/VerdictViews.lua:224`; ItemSearch `modules/Diagnostics.lua:85` | call 2 · test 1 | thin (2) |
| Verdict | `Signature` (instance) | ItemSearch `modules/ItemSearchVerdict.lua:788` | call 1 · name-only 6 · def 3 · test 56 | thin (1) |
| Verdict | `Snapshot` (instance) | DropWatcher `core/VerdictSetup.lua:178` | call 2 · name-only 59 · def 20 · test 259 | thin (1) |
| Verdict | `SpecName` (instance) | none | call 0 · name-only 9 · def 3 · test 7 | zero — kept, documented |
| Verdict | `StandDown` (instance) | DropWatcher `core/VerdictSetup.lua:216`; ItemSearch `core/VerdictSetup.lua:141` | call 2 · name-only 60 · def 44 · stub 32 · test 125 | thin (2) |
| Verdict | `StandUp` (instance) | DropWatcher `core/VerdictSetup.lua:205`; ItemSearch `core/VerdictSetup.lua:140` | call 3 · name-only 46 · def 29 · stub 34 · test 96 | thin (2) |
| Verdict | `TalentTreeNames` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `TierTokenSlot` (instance) | none | call 0 · test 2 | zero — kept, documented |
| Verdict | `ToyCollected` (instance) | none | call 0 | zero — kept, documented |
| Verdict | `UnitClass` (instance) | none | call 0 · name-only 24 · def 5 · stub 5 · test 110 | zero — kept, documented |
| Verdict | `UnitLevel` (instance) | none | call 0 · name-only 6 · def 3 · test 75 | zero — kept, documented |
| Verdict | `L` (descriptor) | DropWatcher `core/VerdictSetup.lua:163`; ItemSearch `core/VerdictSetup.lua:110` | call 2 | thin (2) |
| Verdict | `client` (descriptor) | DropWatcher `core/VerdictSetup.lua:162`; ItemSearch `core/VerdictSetup.lua:109` | call 2 | thin (2) |
| Verdict | `config` (descriptor) | DropWatcher `core/VerdictSetup.lua:166`; ItemSearch `core/VerdictSetup.lua:111` | call 2 | thin (2) |
| Verdict | `debug` (descriptor) | DropWatcher `core/VerdictSetup.lua:167`; ItemSearch `core/VerdictSetup.lua:112` | call 2 | thin (2) |
| Verdict | `deferWhile` (descriptor) | DropWatcher `core/VerdictSetup.lua:168`; ItemSearch `core/VerdictSetup.lua:113` | call 2 | thin (2) |
| Verdict | `onChange` (descriptor) | DropWatcher `core/VerdictSetup.lua:176`; ItemSearch `core/VerdictSetup.lua:121` | call 2 | thin (2) |
| Verdict | `perf` (descriptor) | DropWatcher `core/VerdictSetup.lua:191`; ItemSearch `core/VerdictSetup.lua:130` | call 2 | thin (2) |
| Verdict | `reads` (descriptor) | DropWatcher `core/VerdictSetup.lua:165` | call 1 | thin (1) |
| Verdict | `registerEvent` (descriptor) | DropWatcher `core/VerdictSetup.lua:169`; ItemSearch `core/VerdictSetup.lua:114` | call 2 | thin (2) |
| Verdict | `unregisterEvent` (descriptor) | DropWatcher `core/VerdictSetup.lua:175`; ItemSearch `core/VerdictSetup.lua:120` | call 2 | thin (2) |
| Glow | `lib.Start` | DropWatcher `modules/Glow.lua:147`; KickCD `modules/IconGrid_Render.lua:612`; QuickComms `modules/Glow.lua:81` | call 4 · name-only 26 · def 23 · test 565 | consumed (3) |
| Glow | `lib.Stop` | DropWatcher `modules/Glow.lua:122`; KickCD `modules/IconGrid_Render.lua:521`; QuickComms `modules/Glow.lua:69` | call 4 · name-only 84 · def 17 · stub 1 · test 387 | consumed (3) |
| Toast | `lib.DURATION` | none | call 0 · name-only 5 · test 25 | zero — kept, documented |
| Toast | `lib.HEIGHT` | none | call 0 · name-only 41 · test 122 | zero — kept, documented |
| Toast | `lib.MAX_QUEUE` | none | call 0 · name-only 5 · test 7 | zero — kept, documented |
| Toast | `lib.New` | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 5 · name-only 297 · def 49 · stub 33 · test 1240 | consumed (5) |
| Toast | `lib.POINT` | none | call 0 · name-only 4 · stub 6 · test 101 | zero — kept, documented |
| Toast | `lib.PREVIEW` | CombatTrail `core/ToastSetup.lua:18`; QuickComms `core/ToastSetup.lua:17` | call 2 · test 21 | thin (2) |
| Toast | `lib.STACK_GAP` | DropWatcher `core/ToastSetup.lua:36` | call 1 | thin (1) |
| Toast | `lib.STRATA` | none | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Toast | `lib.WIDTH` | none | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Toast | `Attach` (instance) | DropWatcher `modules/Toast.lua:393`; QuickComms `modules/AutoThank_Toast.lua:95` | call 2 · name-only 29 · def 21 · test 87 | thin (2, read by hand) |
| Toast | `Clear` (instance) | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 4 · name-only 63 · def 28 · stub 21 · test 697 | consumed (5, read by hand) |
| Toast | `Current` (instance) | CombatTrail `modules/BestToast.lua:323`; DropWatcher `modules/Toast.lua:643` | call 2 · name-only 63 · def 13 · test 441 | thin (2) |
| Toast | `Dismiss` (instance) | DropWatcher `modules/Toast.lua:628` | call 1 · name-only 4 · def 5 · test 18 | thin (1) |
| Toast | `Frame` (instance) | DropWatcher `modules/Toast.lua:816` | call 1 · name-only 84 · def 38 · stub 3 · test 1453 | thin (1) |
| Toast | `FrameFor` (instance) | DropWatcher `modules/Toast.lua:290` | call 1 · name-only 13 · def 5 · test 221 | thin (1) |
| Toast | `Hold` (instance) | DropWatcher `modules/Toast.lua:580`; QuickComms `modules/AutoThank_Toast.lua:376` | call 2 · name-only 4 · def 6 · stub 38 · test 180 | thin (2, read by hand) |
| Toast | `Pause` (instance) | DropWatcher `modules/Toast.lua:633` | call 1 · name-only 7 · def 4 · test 43 | thin (1) |
| Toast | `Preview` (instance) | CombatTrail `modules/BestToast.lua:454`; QuickComms `modules/AutoThank_Toast.lua:357` | call 1 · name-only 177 · def 9 · test 1114 | thin (2, read by hand) |
| Toast | `Refresh` (instance) | CharacterLedger `modules/Alerts.lua:484`; CombatTrail `modules/BestToast.lua:475`; DropWatcher `modules/Toast.lua:762` | call 3 · name-only 411 · def 85 · stub 1 · test 1199 | consumed (3, read by hand) |
| Toast | `Release` (instance) | DropWatcher `modules/Toast.lua:580`; QuickComms `modules/AutoThank_Toast.lua:310` | call 2 · name-only 24 · def 11 · stub 37 · test 240 | thin (2, read by hand) |
| Toast | `Remove` (instance) | 4: CharacterLedger, CombatTrail, DropWatcher, QuickComms | call 7 · name-only 25 · def 15 · test 158 | consumed (4, read by hand) |
| Toast | `ResetPosition` (instance) | CombatTrail `modules/BestToast.lua:478`; DropWatcher `modules/Toast.lua:790` | call 2 · name-only 19 · def 22 · test 35 | thin (2) |
| Toast | `Resume` (instance) | DropWatcher `modules/Toast.lua:636` | call 1 · name-only 29 · def 58 · test 342 | thin (1) |
| Toast | `SetStack` (instance) | DropWatcher `modules/Toast.lua:777` | call 1 · def 4 | thin (1) |
| Toast | `Show` (instance) | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 5 · name-only 689 · def 31 · stub 24 · test 2460 | consumed (5, read by hand) |
| Toast | `Stats` (instance) | CombatTrail `modules/BestToast.lua:491`; DropWatcher `modules/Toast.lua:579` | call 7 · name-only 37 · def 17 · test 539 | thin (2) |
| Toast | `Visible` (instance) | DropWatcher `modules/Toast.lua:285` | call 1 · name-only 10 · def 13 · test 116 | thin (1) |
| Toast | `build` (descriptor) | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 4 | consumed (5, read by hand) |
| Toast | `debug` (descriptor) | CharacterLedger `modules/Alerts.lua:474`; CombatTrail `modules/BestToast.lua:370` | call 2 | thin (2) |
| Toast | `defaultPosition` (descriptor) | DropWatcher `modules/Toast.lua:562`; QuickComms `modules/AutoThank_Toast.lua:246` | call 1 | thin (2, read by hand) |
| Toast | `draggable` (descriptor) | 4: CharacterLedger, CombatTrail, DropWatcher, QuickComms | call 3 | consumed (4, read by hand) |
| Toast | `duration` (descriptor) | 4: CharacterLedger, CombatTrail, DropWatcher, QuickComms | call 3 | consumed (4, read by hand) |
| Toast | `getPosition` (descriptor) | 4: CharacterLedger, CombatTrail, DropWatcher, QuickComms | call 3 | consumed (4, read by hand) |
| Toast | `height` (descriptor) | CombatTrail `modules/BestToast.lua:362`; DropWatcher `modules/Toast.lua:552` | call 2 | thin (2) |
| Toast | `maxQueue` (descriptor) | DropWatcher `modules/Toast.lua:553`; QuickComms `modules/AutoThank_Toast.lua:238` | call 1 | thin (2, read by hand) |
| Toast | `name` (descriptor) | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 4 | consumed (5, read by hand) |
| Toast | `owner` (descriptor) | 5: CharacterLedger, CombatTrail, DropWatcher, QuickComms, TradeCraft | call 8 | consumed (5) |
| Toast | `scale` (descriptor) | CombatTrail `modules/BestToast.lua:364`; DropWatcher `modules/Toast.lua:564` | call 2 | thin (2) |
| Toast | `setPosition` (descriptor) | 4: CharacterLedger, CombatTrail, DropWatcher, QuickComms | call 3 | consumed (4, read by hand) |
| Toast | `sound` (descriptor) | CharacterLedger `modules/Alerts.lua:465`; CombatTrail `modules/BestToast.lua:365`; DropWatcher `modules/Toast.lua:565` | call 3 | consumed (3) |
| Toast | `soundFile` (descriptor) | CombatTrail `modules/BestToast.lua:366` | call 1 | thin (1) |
| Toast | `soundKit` (descriptor) | none | call 0 | zero — kept, documented |
| Toast | `stack` (descriptor) | CharacterLedger `modules/Alerts.lua:462`; DropWatcher `modules/Toast.lua:556`; QuickComms `modules/AutoThank_Toast.lua:236` | call 2 | consumed (3, read by hand) |
| Toast | `stackGap` (descriptor) | DropWatcher `modules/Toast.lua:559` | call 1 | thin (1) |
| Toast | `stackGrow` (descriptor) | DropWatcher `modules/Toast.lua:557`; QuickComms `modules/AutoThank_Toast.lua:237` | call 1 | thin (2, read by hand) |
| Toast | `width` (descriptor) | CharacterLedger `modules/Alerts.lua:462`; CombatTrail `modules/BestToast.lua:361`; DropWatcher `modules/Toast.lua:551` | call 3 | consumed (3) |
| Feed | `lib.DROP_FADE` | none | call 0 | zero — kept, documented |
| Feed | `lib.ENTER_TIME` | none | call 0 | zero — kept, documented |
| Feed | `lib.FADE_TIME` | none | call 0 | zero — kept, documented |
| Feed | `lib.GAP` | none | call 0 · name-only 97 · test 296 | zero — kept, documented |
| Feed | `lib.HOLD` | none | call 0 · name-only 21 · test 54 | zero — kept, documented |
| Feed | `lib.ICON_SIZE` | none | call 0 · name-only 2 | zero — kept, documented |
| Feed | `lib.MAX_DT` | none | call 0 | zero — kept, documented |
| Feed | `lib.MAX_QUEUE` | none | call 0 · name-only 5 · test 7 | zero — kept, documented |
| Feed | `lib.MERGE_WINDOW` | none | call 0 | zero — kept, documented |
| Feed | `lib.NUDGE_LIMIT` | none | call 0 | zero — kept, documented |
| Feed | `lib.NUDGE_MAX` | none | call 0 · test 2 | zero — kept, documented |
| Feed | `lib.New` | LootHistory `core/FeedSetup.lua:46` | call 1 · name-only 301 · def 49 · stub 33 · test 1240 | thin (1) |
| Feed | `lib.PADDING` | none | call 0 · test 1 | zero — kept, documented |
| Feed | `lib.PULSE_TIME` | none | call 0 | zero — kept, documented |
| Feed | `lib.PreviewRow` | LibKa0sSkinTester `modules/ShowroomWidgets.lua:56`; LootHistory `core/FeedSetup.lua:53` | call 4 · name-only 1 · def 1 · test 21 | thin (2) |
| Feed | `lib.ROW_HEIGHT` | none | call 0 · name-only 2 · test 4 | zero — kept, documented |
| Feed | `lib.SHOWN` | none | call 0 · stub 1 · test 97 | zero — kept, documented |
| Feed | `lib.SHOWN_MAX` | none | call 0 · test 3 | zero — kept, documented |
| Feed | `lib.SLIDE_TIME` | none | call 0 | zero — kept, documented |
| Feed | `lib.SLOTS` | none | call 0 · name-only 26 · test 54 | zero — kept, documented |
| Feed | `lib.SLOT_INSET` | none | call 0 | zero — kept, documented |
| Feed | `lib.STRATA` | none | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Feed | `lib.WIDTH` | none | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Feed | `Clear` (instance) | LootHistory `modules/ToastFeed.lua:533` | call 0 · name-only 67 · def 28 · stub 21 · test 697 | thin (1, read by hand) |
| Feed | `ClearPreview` (instance) | LootHistory `modules/ToastFeed.lua:195` | call 0 · name-only 6 · def 2 · test 27 | thin (1, read by hand) |
| Feed | `Dismiss` (instance) | LootHistory `modules/ToastFeed.lua:266` | call 0 · name-only 5 · def 5 · test 18 | thin (1, read by hand) |
| Feed | `Frame` (instance) | LootHistory `modules/HoldingsTip.lua:591` | call 0 · name-only 85 · def 38 · stub 3 · test 1453 | thin (1, read by hand) |
| Feed | `Get` (instance) | LootHistory `modules/ToastFeed.lua:264` | call 0 · name-only 627 · def 62 · stub 19 · test 2693 | thin (1, read by hand) |
| Feed | `Hold` (instance) | LootHistory `modules/ToastFeed.lua:428` | call 0 · name-only 6 · def 6 · stub 38 · test 180 | thin (1, read by hand) |
| Feed | `IsLocked` (instance) | none | call 0 · name-only 26 · def 9 · test 40 | zero — kept, documented |
| Feed | `Paint` (instance) | LibKa0sSkinTester `modules/ShowroomWidgets.lua:334`; LootHistory `settings/PanelToastLayout.lua:551` | call 0 · name-only 142 · def 26 · test 80 | thin (2, read by hand) |
| Feed | `Preview` (instance) | LootHistory `modules/ToastFeed.lua:193` | call 0 · name-only 178 · def 9 · test 1114 | thin (1, read by hand) |
| Feed | `Push` (instance) | LootHistory `modules/ToastFeed.lua:103` | call 0 · name-only 5 · def 2 · test 66 | thin (1, read by hand) |
| Feed | `Refresh` (instance) | LootHistory `modules/ToastFeed.lua:192` | call 0 · name-only 414 · def 85 · stub 1 · test 1199 | thin (1, read by hand) |
| Feed | `Regions` (instance) | LootHistory `settings/PanelToastLayout.lua:514` | call 0 · name-only 16 · test 68 | thin (1, read by hand) |
| Feed | `Release` (instance) | LibKa0sSkinTester `modules/ShowroomWidgets.lua:345`; LootHistory `modules/ToastFeed.lua:439` | call 0 · name-only 26 · def 11 · stub 37 · test 240 | thin (2, read by hand) |
| Feed | `Repaint` (instance) | none | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Feed | `RepaintAll` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Feed | `SetClickThrough` (instance) | LootHistory `modules/ToastFeed.lua:427` | call 0 · name-only 3 · def 1 · test 4 | thin (1, read by hand) |
| Feed | `SetLocked` (instance) | LootHistory `modules/ToastFeed.lua:166` | call 0 · name-only 21 · def 13 · test 75 | thin (1, read by hand) |
| Feed | `SetStrip` (instance) | LootHistory `modules/ToastFeed.lua:213` | call 0 · name-only 1 · def 1 · test 2 | thin (1, read by hand) |
| Feed | `Stats` (instance) | LootHistory `modules/HoldingsTip.lua:592` | call 0 · name-only 44 · def 17 · test 539 | thin (1, read by hand) |
| Feed | `Update` (instance) | none | call 0 · name-only 46 · def 23 · test 236 | zero — kept, documented |
| Feed | `Visible` (instance) | none | call 0 · name-only 11 · def 13 · test 116 | zero — kept, documented |
| Feed | `content` (descriptor) | LootHistory `modules/ToastFeed.lua:56` | call 0 | thin (1, read by hand) |
| Feed | `debug` (descriptor) | LootHistory `modules/ToastFeed.lua:69` | call 0 | thin (1, read by hand) |
| Feed | `merge` (descriptor) | LootHistory `modules/ToastFeed.lua:57` | call 0 | thin (1, read by hand) |
| Feed | `name` (descriptor) | LootHistory `modules/ToastFeed.lua:54` | call 0 | thin (1, read by hand) |
| Feed | `onAnchorClick` (descriptor) | LootHistory `modules/ToastFeed.lua:65` | call 0 | thin (1, read by hand) |
| Feed | `onClick` (descriptor) | LootHistory `modules/ToastFeed.lua:61` | call 0 | thin (1, read by hand) |
| Feed | `onClose` (descriptor) | LootHistory `modules/ToastFeed.lua:66` | call 0 | thin (1, read by hand) |
| Feed | `onEnter` (descriptor) | LootHistory `modules/ToastFeed.lua:62` | call 0 | thin (1, read by hand) |
| Feed | `onLeave` (descriptor) | LootHistory `modules/ToastFeed.lua:63` | call 0 | thin (1, read by hand) |
| Feed | `onMoved` (descriptor) | LootHistory `modules/ToastFeed.lua:64` | call 0 | thin (1, read by hand) |
| Feed | `owner` (descriptor) | LibKa0sSkinTester `modules/ShowroomWidgets.lua:340`; LootHistory `core/FeedSetup.lua:45` | call 4 | thin (2, read by hand) |
| Feed | `strata` (descriptor) | LootHistory `modules/ToastFeed.lua:55` | call 0 | thin (1, read by hand) |
| Feed | `strings` (descriptor) | LootHistory `modules/ToastFeed.lua:67` | call 0 | thin (1, read by hand) |
| Callout | `lib.ANIMS` | none | call 0 | zero — kept, documented |
| Callout | `lib.CHANNELS` | none | call 0 · name-only 2 · test 2 | zero — kept, documented |
| Callout | `lib.DEFAULTS` | none | call 0 · name-only 6 · stub 1 · test 17 | zero — kept, documented |
| Callout | `lib.FOLLOW_FROM` | none | call 0 | zero — kept, documented |
| Callout | `lib.FONT_DEFAULT` | none | call 0 | zero — kept, documented |
| Callout | `lib.FONT_FACES` | none | call 0 | zero — kept, documented |
| Callout | `lib.FONT_GAME` | none | call 0 | zero — kept, documented |
| Callout | `lib.FONT_SKIN` | none | call 0 | zero — kept, documented |
| Callout | `lib.FROM_SKIN` | none | call 0 · name-only 17 · stub 65 · test 64 | zero — kept, documented |
| Callout | `lib.FollowKeys` | none | call 0 | zero — kept, documented |
| Callout | `lib.GLOWS` | none | call 0 | zero — kept, documented |
| Callout | `lib.GLOW_LEGACY` | CombatTrail `core/Database.lua:65` | call 1 | thin (1) |
| Callout | `lib.KINDS` | none | call 0 · name-only 14 · test 41 | zero — kept, documented |
| Callout | `lib.LINES` | none | call 0 · name-only 2 · stub 1 · test 20 | zero — kept, documented |
| Callout | `lib.MAX_FROM` | none | call 0 · test 1 | zero — kept, documented |
| Callout | `lib.MEANING` | none | call 0 | zero — kept, documented |
| Callout | `lib.MigrateGlow` | CombatTrail `core/Database.lua:109` | call 1 | thin (1) |
| Callout | `lib.MoveToSkin` | none | call 0 | zero — kept, documented |
| Callout | `lib.New` | CombatTrail `core/CalloutSetup.lua:96` | call 1 · name-only 301 · def 49 · stub 33 · test 1240 | thin (1) |
| Callout | `lib.OFF` | none | call 0 · name-only 10 · stub 10 · test 111 | zero — kept, documented |
| Callout | `lib.OUTLINES` | none | call 0 | zero — kept, documented |
| Callout | `lib.PACKS` | none | call 0 · test 10 | zero — kept, documented |
| Callout | `lib.PLAY_COUNTDOWN` | none | call 0 · test 2 | zero — kept, documented |
| Callout | `lib.SETTINGS` | none | call 0 · name-only 2 · stub 1 · test 17 | zero — kept, documented |
| Callout | `lib.SETTINGS_SIDE_TABS` | none | call 0 | zero — kept, documented |
| Callout | `lib.SETTINGS_STRINGS` | none | call 0 | zero — kept, documented |
| Callout | `lib.SETTINGS_TABS` | none | call 0 | zero — kept, documented |
| Callout | `lib.SIZE_MAX` | none | call 0 · name-only 4 | zero — kept, documented |
| Callout | `lib.SIZE_MIN` | none | call 0 · name-only 5 | zero — kept, documented |
| Callout | `lib.SOUND_EXT` | none | call 0 · test 2 | zero — kept, documented |
| Callout | `lib.STOCK` | none | call 0 · test 1 | zero — kept, documented |
| Callout | `lib.STOCK_ORDER` | none | call 0 | zero — kept, documented |
| Callout | `lib.STRATA` | none | call 0 · name-only 110 · test 133 | zero — kept, documented |
| Callout | `lib.TTS` | none | call 0 | zero — kept, documented |
| Callout | `lib.WIDTH` | none | call 0 · name-only 56 · test 65 | zero — kept, documented |
| Callout | `Apply` (instance) | CombatTrail `modules/Countdown.lua:311` | call 1 · name-only 87 · def 39 · test 983 | thin (1) |
| Callout | `BuildSettings` (instance) | none | call 0 · def 1 · test 2 | zero — kept, documented |
| Callout | `Cancel` (instance) | CombatTrail `modules/Countdown.lua:133` | call 2 · name-only 161 · def 14 · stub 10 · test 177 | thin (1) |
| Callout | `Countdown` (instance) | CombatTrail `modules/Countdown.lua:169` | call 1 · name-only 16 · def 2 · test 45 | thin (1) |
| Callout | `Frame` (instance) | none | call 0 · name-only 85 · def 38 · stub 3 · test 1453 | zero — kept, documented |
| Callout | `Get` (instance) | CombatTrail `settings/Race.lua:224` | call 1 · name-only 626 · def 62 · stub 19 · test 2693 | thin (1) |
| Callout | `GetColor` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Callout | `GetGlowColor` (instance) | none | call 0 · def 1 · test 2 | zero — kept, documented |
| Callout | `Hide` (instance) | CombatTrail `modules/Countdown.lua:253` | call 1 · name-only 1130 · def 37 · stub 26 · test 1698 | thin (1) |
| Callout | `Locked` (instance) | none | call 0 · def 1 · test 355 | zero — kept, documented |
| Callout | `Look` (instance) | none | call 0 · name-only 20 · def 5 · test 107 | zero — kept, documented |
| Callout | `Preview` (instance) | none | call 0 · name-only 178 · def 9 · test 1114 | zero — kept, documented |
| Callout | `ResetPosition` (instance) | none | call 0 · name-only 21 · def 22 · test 35 | zero — kept, documented |
| Callout | `Resume` (instance) | CombatTrail `modules/Countdown.lua:283` | call 1 · name-only 29 · def 58 · test 342 | thin (1) |
| Callout | `Running` (instance) | CombatTrail `modules/Countdown.lua:159` | call 2 · name-only 1 · def 3 · stub 1 · test 25 | thin (1) |
| Callout | `SchemaRows` (instance) | CombatTrail `settings/Race.lua:214` | call 1 · name-only 1 · def 2 · test 13 | thin (1) |
| Callout | `Set` (instance) | none | call 0 · name-only 353 · def 36 · stub 47 · test 3824 | zero — kept, documented |
| Callout | `SetColor` (instance) | none | call 0 · name-only 8 · def 4 · test 9 | zero — kept, documented |
| Callout | `SetLocked` (instance) | CombatTrail `core/CalloutSetup.lua:67` | call 1 · name-only 20 · def 13 · test 75 | thin (1) |
| Callout | `SettingsRows` (instance) | none | call 0 · name-only 6 · def 3 · test 1 | zero — kept, documented |
| Callout | `SettingsTab` (instance) | CombatTrail `settings/Race.lua:315` | call 1 · def 1 · test 2 | thin (1) |
| Callout | `SettingsTabs` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Callout | `Show` (instance) | CombatTrail `modules/Countdown.lua:184` | call 2 · name-only 692 · def 31 · stub 24 · test 2460 | thin (1) |
| Callout | `Stats` (instance) | none | call 0 · name-only 44 · def 17 · test 539 | zero — kept, documented |
| Callout | `Suspend` (instance) | CombatTrail `modules/Countdown.lua:277` | call 1 · name-only 15 · def 64 · test 250 | thin (1) |
| Callout | `Suspended` (instance) | none | call 0 · def 1 · test 6 | zero — kept, documented |
| Callout | `TestCountdown` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Callout | `TtsVoices` (instance) | none | call 0 · def 1 | zero — kept, documented |
| Callout | `Voices` (instance) | none | call 0 · def 1 · test 1 | zero — kept, documented |
| Callout | `addon` (descriptor) | CombatTrail `core/CalloutSetup.lua:90` | call 2 | thin (1) |
| Callout | `colorEncode` (descriptor) | CombatTrail `modules/Countdown.lua:96` | call 1 | thin (1) |
| Callout | `db` (descriptor) | CombatTrail `modules/Countdown.lua:90` | call 1 | thin (1) |
| Callout | `debug` (descriptor) | CombatTrail `core/CalloutSetup.lua:93` | call 2 | thin (1) |
| Callout | `label` (descriptor) | none | call 0 | zero — kept, documented |
| Callout | `name` (descriptor) | CombatTrail `modules/Countdown.lua:89` | call 1 | thin (1) |
| Callout | `packs` (descriptor) | CombatTrail `core/CalloutSetup.lua:92` | call 2 | thin (1) |
| Callout | `path` (descriptor) | CombatTrail `modules/Countdown.lua:94` | call 1 | thin (1) |
| Callout | `set` (descriptor) | CombatTrail `modules/Countdown.lua:95` | call 1 | thin (1) |
| Callout | `skin` (descriptor) | CombatTrail `core/CalloutSetup.lua:91` | call 2 | thin (1) |
| Callout | `soundsBase` (descriptor) | none | call 0 | zero — kept, documented |
| Callout | `vendorPath` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.ARRIVE` | none | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.ART` | none | call 0 · name-only 4 · test 14 | zero — kept, documented |
| WaypointArrow | `lib.COMPACT_FROM` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULTS` | none | call 0 · name-only 6 · stub 1 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULT_POINT` | none | call 0 · name-only 3 | zero — kept, documented |
| WaypointArrow | `lib.DEFAULT_STYLE` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.DISTANCE_UNITS` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Distance` | none | call 0 · name-only 5 · def 3 · test 10 | zero — kept, documented |
| WaypointArrow | `lib.DistanceUnitsValues` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FAR` | none | call 0 · test 11 | zero — kept, documented |
| WaypointArrow | `lib.FLAGS_FROM_SKIN` | none | call 0 · name-only 3 | zero — kept, documented |
| WaypointArrow | `lib.FONT_DEFAULT` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FONT_FLAGS` | none | call 0 · name-only 1 · stub 5 · test 21 | zero — kept, documented |
| WaypointArrow | `lib.FONT_SIZE_MAX` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.FONT_SIZE_MIN` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.Fade` | none | call 0 · test 15 | zero — kept, documented |
| WaypointArrow | `lib.FormatDistance` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GROUND` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GroundFrame` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.GroundTexCoord` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.HIT_PAD` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.IsStyle` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.MEDIA_DIR` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.MENU_ITEMS` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.MapWorldPos` | TradeCraft `core/WaypointSetup.lua:32` | call 1 · name-only 4 · def 2 · test 4 | thin (1) |
| WaypointArrow | `lib.Mix` | none | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.NEAR` | none | call 0 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.New` | CharacterLedger `modules/WaypointArrow.lua:209`; ItemSearch `modules/ItemSearchWaypoint.lua:86`; TradeCraft `core/WaypointSetup.lua:96` | call 4 · name-only 298 · def 49 · stub 33 · test 1240 | consumed (3) |
| WaypointArrow | `lib.POSITION_MAX` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.POSITION_MIN` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.PlayerFacing` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.PlayerWorldPos` | TradeCraft `core/WaypointSetup.lua:33` | call 1 · name-only 1 · def 2 · test 4 | thin (1) |
| WaypointArrow | `lib.Rotation` | none | call 0 · test 3 | zero — kept, documented |
| WaypointArrow | `lib.SAMPLE_ROTATION` | none | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.SAMPLE_YARDS` | none | call 0 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_MAX` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_MIN` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SCALE_STEP` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SETTINGS` | none | call 0 · name-only 2 · stub 1 · test 17 | zero — kept, documented |
| WaypointArrow | `lib.SETTINGS_STRINGS` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHADOW_BOX` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHADOW_OFFSET` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SHARE_LEAD` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SKIN_FAR` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.SKIN_NEAR` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.STRATA` | none | call 0 · name-only 110 · test 133 | zero — kept, documented |
| WaypointArrow | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| WaypointArrow | `lib.STYLES` | none | call 0 · name-only 7 · test 23 | zero — kept, documented |
| WaypointArrow | `lib.SettingsRows` | CharacterLedger `modules/WaypointArrow.lua:403`; ItemSearch `modules/ItemSearchWaypoint.lua:238` | call 4 · name-only 2 · def 3 · test 1 | thin (2) |
| WaypointArrow | `lib.ShareText` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.StyleValues` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_GAP` | none | call 0 · name-only 7 · test 1 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_POSITIONS` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.TEXT_ROOM` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.THROTTLE` | CharacterLedger `modules/WaypointArrow.lua:40` | call 1 · name-only 9 · test 25 | thin (1) |
| WaypointArrow | `lib.TextPositionValues` | none | call 0 | zero — kept, documented |
| WaypointArrow | `lib.UNITS` | none | call 0 · name-only 11 · test 62 | zero — kept, documented |
| WaypointArrow | `Apply` (instance) | none | call 0 · name-only 88 · def 39 · test 983 | zero — kept, documented |
| WaypointArrow | `Clear` (instance) | CharacterLedger `modules/WaypointArrow.lua:281`; ItemSearch `modules/ItemSearchWaypoint.lua:184`; TradeCraft `core/WaypointSetup.lua:144` | call 4 · name-only 63 · def 28 · stub 21 · test 697 | consumed (3) |
| WaypointArrow | `Colors` (instance) | none | call 0 · name-only 1 · def 1 · test 28 | zero — kept, documented |
| WaypointArrow | `Configure` (instance) | none | call 0 · def 1 · test 4 | zero — kept, documented |
| WaypointArrow | `ConfigureFrom` (instance) | CharacterLedger `modules/WaypointArrow.lua:219`; ItemSearch `modules/ItemSearchWaypoint.lua:177` | call 4 · name-only 1 | thin (2) |
| WaypointArrow | `Frame` (instance) | CharacterLedger `modules/WaypointArrow.lua:226` | call 1 · name-only 84 · def 38 · stub 3 · test 1453 | thin (1) |
| WaypointArrow | `Get` (instance) | none | call 0 · name-only 627 · def 62 · stub 19 · test 2693 | zero — kept, documented |
| WaypointArrow | `GetPosition` (instance) | none | call 0 | zero — kept, documented |
| WaypointArrow | `HideSample` (instance) | CharacterLedger `modules/WaypointArrow.lua:337` | call 3 | thin (1) |
| WaypointArrow | `IsLocked` (instance) | CharacterLedger `modules/WaypointArrow.lua:135`; ItemSearch `modules/ItemSearchWaypoint.lua:134` | call 2 · name-only 24 · def 9 · test 40 | thin (2) |
| WaypointArrow | `IsShown` (instance) | CharacterLedger `modules/WaypointArrow.lua:229` | call 1 · name-only 583 · def 17 · stub 43 · test 4810 | thin (1) |
| WaypointArrow | `MenuItems` (instance) | none | call 0 · test 3 | zero — kept, documented |
| WaypointArrow | `OpenMenu` (instance) | none | call 0 · name-only 11 · def 4 · test 38 | zero — kept, documented |
| WaypointArrow | `ResetPosition` (instance) | CharacterLedger `modules/WaypointArrow.lua:371`; ItemSearch `modules/ItemSearchWaypoint.lua:243` | call 1 · name-only 20 · def 22 · test 35 | thin (2, read by hand) |
| WaypointArrow | `Resume` (instance) | TradeCraft `core/WaypointSetup.lua:157` | call 1 · name-only 29 · def 58 · test 342 | thin (1) |
| WaypointArrow | `SampleShown` (instance) | none | call 0 | zero — kept, documented |
| WaypointArrow | `SetLocked` (instance) | none | call 0 · name-only 21 · def 13 · test 75 | zero — kept, documented |
| WaypointArrow | `SetPosition` (instance) | none | call 0 · name-only 7 · def 3 · test 27 | zero — kept, documented |
| WaypointArrow | `SetProvider` (instance) | none | call 0 · name-only 9 · def 7 · test 20 | zero — kept, documented |
| WaypointArrow | `SetTarget` (instance) | CharacterLedger `modules/WaypointArrow.lua:274`; ItemSearch `modules/ItemSearchWaypoint.lua:222`; TradeCraft `core/WaypointSetup.lua:135` | call 1 · name-only 2 | consumed (3, read by hand) |
| WaypointArrow | `ShowSample` (instance) | CharacterLedger `modules/WaypointArrow.lua:328` | call 2 · name-only 2 · def 1 · test 7 | thin (1) |
| WaypointArrow | `Stats` (instance) | none | call 0 · name-only 44 · def 17 · test 539 | zero — kept, documented |
| WaypointArrow | `Suspend` (instance) | TradeCraft `core/WaypointSetup.lua:155` | call 1 · name-only 15 · def 64 · test 250 | thin (1) |
| WaypointArrow | `Suspended` (instance) | none | call 0 · def 1 · test 6 | zero — kept, documented |
| WaypointArrow | `Target` (instance) | TradeCraft `modules/Diagnostics.lua:127` | call 0 · name-only 8 · def 5 · test 328 | thin (1, read by hand) |
| WaypointArrow | `Update` (instance) | CharacterLedger `modules/WaypointArrow.lua:232` | call 1 · name-only 45 · def 23 · test 236 | thin (1) |
| WaypointArrow | `addon` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:210`; ItemSearch `modules/ItemSearchWaypoint.lua:170`; TradeCraft `core/WaypointSetup.lua:97` | call 3 | consumed (3) |
| WaypointArrow | `arrive` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `canDrag` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `debug` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:217`; ItemSearch `modules/ItemSearchWaypoint.lua:175`; TradeCraft `core/WaypointSetup.lua:102` | call 3 | consumed (3) |
| WaypointArrow | `far` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `format` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `mediaBase` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `menu` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `menuItems` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:216`; ItemSearch `modules/ItemSearchWaypoint.lua:174` | call 2 | thin (2) |
| WaypointArrow | `name` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:210`; ItemSearch `modules/ItemSearchWaypoint.lua:170`; TradeCraft `core/WaypointSetup.lua:97` | call 3 | consumed (3) |
| WaypointArrow | `near` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `onArrive` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:214`; ItemSearch `modules/ItemSearchWaypoint.lua:172`; TradeCraft `core/WaypointSetup.lua:99` | call 3 | consumed (3) |
| WaypointArrow | `onClear` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:215`; ItemSearch `modules/ItemSearchWaypoint.lua:173` | call 2 | thin (2) |
| WaypointArrow | `onClick` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:214` | call 1 | thin (1) |
| WaypointArrow | `onEnter` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:214`; ItemSearch `modules/ItemSearchWaypoint.lua:172` | call 2 | thin (2) |
| WaypointArrow | `onLeave` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:214`; ItemSearch `modules/ItemSearchWaypoint.lua:172` | call 2 | thin (2) |
| WaypointArrow | `onMoved` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `onSampleClear` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:215` | call 1 | thin (1) |
| WaypointArrow | `parent` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `paths` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:213`; ItemSearch `modules/ItemSearchWaypoint.lua:171` | call 2 | thin (2) |
| WaypointArrow | `point` (descriptor) | none | call 0 | zero — kept, documented |
| WaypointArrow | `set` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:213`; ItemSearch `modules/ItemSearchWaypoint.lua:171` | call 2 | thin (2) |
| WaypointArrow | `skin` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:210`; ItemSearch `modules/ItemSearchWaypoint.lua:170`; TradeCraft `core/WaypointSetup.lua:97` | call 3 | consumed (3) |
| WaypointArrow | `strata` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:210` | call 1 | thin (1) |
| WaypointArrow | `strings` (descriptor) | CharacterLedger `modules/WaypointArrow.lua:216`; ItemSearch `modules/ItemSearchWaypoint.lua:174`; TradeCraft `core/WaypointSetup.lua:98` | call 3 | consumed (3) |
| WaypointArrow | `vendorPath` (descriptor) | none | call 0 | zero — kept, documented |
| Charts | `lib.K` | CombatTrail `modules/Results_Insights.lua:415`; DropWatcher `modules/InsightsSections.lua:81`; LootHistory `modules/Analytics.lua:187` | call 12 · name-only 5 · test 746 | consumed (3) |
| Charts | `lib.New` | CombatTrail `modules/Results_Insights.lua:775`; DropWatcher `modules/WindowInsights.lua:161`; LootHistory `modules/AnalyticsCharts.lua:41` | call 3 · name-only 299 · def 49 · stub 33 · test 1240 | consumed (3) |
| Charts | `lib.OTHER` | LootHistory `modules/AnalyticsFormat.lua:179` | call 1 · name-only 14 · stub 1 · test 320 | thin (1) |
| Charts | `lib.RangeScale` | none | call 0 | zero — kept, documented |
| Charts | `lib.StackSegments` | LootHistory `modules/AnalyticsFormat.lua:171` | call 1 · name-only 2 · def 1 · test 14 | thin (1) |
| Charts | `lib.StripLabels` | none | call 0 | zero — kept, documented |
| Charts | `lib.StripSlots` | none | call 0 · name-only 1 · test 2 | zero — kept, documented |
| Charts | `lib.fitFontSize` | LootHistory `modules/Analytics.lua:187` | call 1 · test 2 | thin (1) |
| Charts | `lib.tipText` | none | call 0 · test 45 | zero — kept, documented |
| Charts | `lib.truncate` | CombatTrail `modules/Results_Insights.lua:490` | call 1 · test 5 | thin (1) |
| Charts | `PlaceTip` (instance) | CombatTrail `core/ChartsSetup.lua:28`; LootHistory `modules/AnalyticsCharts.lua:29` | call 0 · name-only 3 · test 14 | thin (2, read by hand) |
| Charts | `Pool` (instance) | CombatTrail `modules/Results_Insights.lua:411`; DropWatcher `modules/InsightsSections.lua:126`; LootHistory `modules/Analytics.lua:252` | call 7 · name-only 200 · test 181 | consumed (3, read by hand) |
| Charts | `ReleaseAll` (instance) | CombatTrail `modules/Results_Insights.lua:979`; DropWatcher `modules/WindowInsights.lua:304`; LootHistory `modules/Analytics.lua:634` | call 1 · name-only 84 · def 14 · test 57 | consumed (3, read by hand) |
| Charts | `Reskin` (instance) | none | call 0 · name-only 21 · def 14 · test 138 | zero — kept, documented |
| Charts | `acquire` (instance) | CombatTrail `modules/Results_Insights.lua:485`; DropWatcher `modules/InsightsSections.lua:126` | call 1 · name-only 3 · def 10 · test 21 | thin (2, read by hand) |
| Charts | `bindBarText` (instance) | none | call 0 | zero — kept, documented |
| Charts | `card` (instance) | CombatTrail `modules/Results_Insights.lua:778`; DropWatcher `modules/WindowInsights.lua:145`; LootHistory `modules/FarmInsightsView.lua:221` | call 2 · name-only 43 · def 2 · stub 5 · test 1068 | consumed (3, read by hand) |
| Charts | `listPanel` (instance) | CombatTrail `modules/Results_Insights.lua:787`; DropWatcher `modules/InsightsSections.lua:98`; LootHistory `modules/Analytics.lua:241` | call 2 · name-only 3 · def 1 | consumed (3, read by hand) |
| Charts | `paletteColor` (instance) | DropWatcher `modules/InsightsSections.lua:207` | call 1 · name-only 2 · def 1 · test 16 | thin (1) |
| Charts | `paletteMap` (instance) | none | call 0 · def 1 | zero — host duplicate → DECLINES.md |
| Charts | `placeAxisLine` (instance) | none | call 0 | zero — kept, documented |
| Charts | `placeHeader` (instance) | CombatTrail `modules/Results_Insights.lua:513`; DropWatcher `modules/InsightsSections.lua:150` | call 1 · name-only 1 · def 2 · stub 1 · test 1 | thin (2, read by hand) |
| Charts | `placeScale` (instance) | none | call 0 | zero — kept, documented |
| Charts | `renderBarSection` (instance) | CombatTrail `modules/Results_Insights.lua:434`; DropWatcher `modules/InsightsSections.lua:159`; LootHistory `modules/Analytics.lua:338` | call 1 · name-only 12 · test 1 | consumed (3, read by hand) |
| Charts | `renderLegend` (instance) | CombatTrail `modules/Results_Insights.lua:414`; DropWatcher `modules/InsightsSections.lua:167`; LootHistory `modules/Analytics.lua:545` | call 1 · name-only 5 | consumed (3, read by hand) |
| Charts | `renderListPanel` (instance) | CombatTrail `modules/Results_Insights.lua:590`; DropWatcher `modules/InsightsSections.lua:223`; LootHistory `modules/Analytics.lua:526` | call 1 · name-only 4 | consumed (3, read by hand) |
| Charts | `renderRangeSection` (instance) | CombatTrail `modules/Results_Insights.lua:448`; DropWatcher `modules/InsightsSections.lua:256` | call 1 · name-only 1 | thin (2, read by hand) |
| Charts | `renderStackedBarSection` (instance) | CombatTrail `modules/Results_Insights.lua:564`; DropWatcher `modules/InsightsSections.lua:166`; LootHistory `modules/Analytics.lua:567` | call 1 · name-only 4 | consumed (3, read by hand) |
| Charts | `renderStrip` (instance) | CombatTrail `modules/Results_Insights.lua:411`; DropWatcher `modules/InsightsSections.lua:267`; LootHistory `modules/Analytics.lua:461` | call 1 · name-only 7 | consumed (3, read by hand) |
| Charts | `sectionDivider` (instance) | DropWatcher `modules/InsightsSections.lua:97`; LootHistory `modules/AnalyticsCharts.lua:53` | call 1 · name-only 1 · test 1 | thin (2, read by hand) |
| Charts | `sectionHeader` (instance) | CombatTrail `modules/Results_Insights.lua:782`; DropWatcher `modules/InsightsSections.lua:96`; LootHistory `modules/Analytics.lua:214` | call 2 · name-only 7 · test 1 | consumed (3, read by hand) |
| Charts | `setCard` (instance) | CombatTrail `modules/Results_Insights.lua:967`; DropWatcher `modules/WindowInsights.lua:278`; LootHistory `modules/FarmInsightsView.lua:293` | call 1 · name-only 2 | consumed (3, read by hand) |
| Charts | `showTip` (instance) | CombatTrail `modules/Results_Insights.lua:466` | call 1 · def 5 · test 3 | thin (1) |
| Charts | `strip` (instance) | CombatTrail `modules/Results_Insights.lua:785`; DropWatcher `modules/InsightsSections.lua:99`; LootHistory `modules/Analytics.lua:238` | call 2 · name-only 85 · def 6 · stub 14 · test 3326 | consumed (3, read by hand) |
| Charts | `barFill` (descriptor) | CombatTrail `core/ChartsSetup.lua:66`; LootHistory `modules/AnalyticsCharts.lua:43` | call 1 | thin (2, read by hand) |
| Charts | `colors` (descriptor) | CombatTrail `core/ChartsSetup.lua:68` | call 0 | thin (1, read by hand) |
| Charts | `fill` (descriptor) | CombatTrail `core/ChartsSetup.lua:65` | call 0 | thin (1, read by hand) |
| Charts | `fonts` (descriptor) | CombatTrail `core/ChartsSetup.lua:73`; LootHistory `modules/AnalyticsCharts.lua:44` | call 1 | thin (2, read by hand) |
| Charts | `group` (descriptor) | DropWatcher `core/ChartsSetup.lua:28` | call 0 | thin (1, read by hand) |
| Charts | `hideTip` (descriptor) | CombatTrail `core/ChartsSetup.lua:62`; LootHistory `modules/AnalyticsCharts.lua:42` | call 1 | thin (2, read by hand) |
| Charts | `onReskin` (descriptor) | DropWatcher `core/ChartsSetup.lua:29`; LootHistory `modules/AnalyticsCharts.lua:45` | call 1 | thin (2, read by hand) |
| Charts | `owner` (descriptor) | CombatTrail `core/ChartsSetup.lua:58`; DropWatcher `core/ChartsSetup.lua:26`; LootHistory `modules/AnalyticsCharts.lua:42` | call 1 | consumed (3, read by hand) |
| Charts | `paint` (descriptor) | CombatTrail `core/ChartsSetup.lua:64` | call 0 | thin (1, read by hand) |
| Charts | `palette` (descriptor) | CombatTrail `core/ChartsSetup.lua:67` | call 0 | thin (1, read by hand) |
| Charts | `panel` (descriptor) | CombatTrail `core/ChartsSetup.lua:60` | call 0 | thin (1, read by hand) |
| Charts | `pool` (descriptor) | CombatTrail `core/ChartsSetup.lua:59`; DropWatcher `core/ChartsSetup.lua:27`; LootHistory `modules/AnalyticsCharts.lua:42` | call 1 | consumed (3, read by hand) |
| Charts | `text` (descriptor) | CombatTrail `core/ChartsSetup.lua:63` | call 0 | thin (1, read by hand) |
| Charts | `tip` (descriptor) | CombatTrail `core/ChartsSetup.lua:61`; LootHistory `modules/AnalyticsCharts.lua:42` | call 1 | thin (2, read by hand) |
| Media | `lib.BACKGROUNDS` | none | call 0 | zero — kept, documented |
| Media | `lib.BORDERS` | none | call 0 | zero — kept, documented |
| Media | `lib.Background` | ItemSearch `core/MediaSetup.lua:34` | call 2 · name-only 5 · def 1 · test 102 | thin (1) |
| Media | `lib.Border` | none | call 0 · name-only 5 · def 3 · test 149 | zero — kept, documented |
| Media | `lib.FONTS` | none | call 0 · test 37 | zero — kept, documented |
| Media | `lib.Font` | all 21 | call 21 · name-only 92 · def 3 · stub 22 · test 336 | consumed (21) |
| Media | `lib.ICONS` | none | call 0 · test 43 | zero — kept, documented |
| Media | `lib.ICON_SETS` | none | call 0 | zero — kept, documented |
| Media | `lib.Icon` | all 21 | call 21 · name-only 206 · def 24 · test 822 | consumed (21) |
| Media | `lib.IconAuthor` | none | call 0 | zero — kept, documented |
| Media | `lib.RegisterLSM` | all 21 | call 21 · test 14 | consumed (21) |
| Media | `lib.TEXTURES` | none | call 0 · test 5 | zero — kept, documented |
| Media | `lib.Texture` | none | call 0 · name-only 12 · def 2 · stub 2 · test 216 | zero — kept, documented |
| Media | `lib.VENDOR_PATH` | none | call 0 · test 2 | zero — kept, documented |
| Skin | `lib.AliasAceType` | AuraMaster `settings/OptionsSetup.lua:98` | call 1 · test 5 | thin (1) |
| Skin | `lib.CLIENT_DEFAULTS` | none | call 0 · test 6 | zero — kept, documented |
| Skin | `lib.Color` | 14: AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, WhatGroup | call 2 · name-only 174 · def 7 · stub 22 · test 487 | consumed (14, read by hand) |
| Skin | `lib.DEFAULT` | CombatTrail `core/SkinSetup.lua:166`; LootHistory `core/SkinSetup.lua:901` | call 2 · name-only 14 · stub 21 · test 59 | thin (2) |
| Skin | `lib.DefaultSkin` | all 21 | call 21 · test 44 | consumed (21) |
| Skin | `lib.DrawsKey` | PremadeGroupsFilterExtension `modules/Diagnostics.lua:103` | call 1 · test 5 | thin (1) |
| Skin | `lib.Escape` | 5: CombatTrail, PartyFrameEnhanced, RangeMaster, TradeCraft, WhatGroup | call 0 · name-only 10 · def 2 · stub 18 · test 308 | consumed (5, read by hand) |
| Skin | `lib.FROM_SKIN` | PartyFrameEnhanced `core/SkinSetup.lua:152` | call 1 · name-only 16 · stub 65 · test 64 | thin (1) |
| Skin | `lib.FollowOnce` | 8: AbsorbTracker, AuraMaster, ConsumableMaster, DropWatcher, KickCD, MultiMeters, PartyFrameEnhanced, QuickComms | call 16 · test 11 | consumed (8) |
| Skin | `lib.For` | all 21 | call 21 · name-only 26 · def 5 · test 240 | consumed (21) |
| Skin | `lib.GetChoice` | 6: CharacterLedger, ItemSearch, LibKa0sSkinTester, PremadeGroupsFilterExtension, QuickComms, TradeCraft | call 10 · test 147 | consumed (6) |
| Skin | `lib.GetEUIStatus` | PremadeGroupsFilterExtension `core/SkinSetup.lua:597`; QuickComms `core/SkinSetup.lua:851` | call 4 · test 6 | thin (2) |
| Skin | `lib.GetIgnore` | 14: AuraMaster, BankLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 27 · test 57 | consumed (14) |
| Skin | `lib.GetOutline` | LibKa0sSkinTester `modules/ShowroomFonts.lua:184` | call 1 · test 102 | thin (1) |
| Skin | `lib.GetOverride` | none | call 0 · test 36 | zero — kept, documented |
| Skin | `lib.GetSkin` | none | call 0 · test 14 | zero — kept, documented |
| Skin | `lib.IsFromSkin` | none | call 0 | zero — kept, documented |
| Skin | `lib.IsOwner` | LibKa0sSkinTester `modules/Diagnostics.lua:47` | call 1 · test 25 | thin (1) |
| Skin | `lib.OUTLINE_DEFAULT` | none | call 0 · test 23 | zero — kept, documented |
| Skin | `lib.OUTLINE_MODES` | none | call 0 · test 19 | zero — kept, documented |
| Skin | `lib.OnLooksChanged` | 15: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, WhatGroup | call 0 · name-only 71 · def 3 · stub 21 · test 101 | consumed (15, read by hand) |
| Skin | `lib.OnRelease` | 11: AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, PremadeGroupsFilterExtension, QuickComms, TradeCraft | call 22 · name-only 1 · def 1 · test 70 | consumed (11) |
| Skin | `lib.OnReloadRequest` | none | call 0 · test 7 | zero — kept, documented |
| Skin | `lib.OwnerLabel` | none | call 0 · test 16 | zero — kept, documented |
| Skin | `lib.Owners` | none | call 0 | zero — kept, documented |
| Skin | `lib.PaintAce` | 15: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, PanelMaster, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 30 · test 27 | consumed (15) |
| Skin | `lib.PaintAceTree` | all 21 | call 42 · test 22 | consumed (21) |
| Skin | `lib.PendingReload` | LibKa0sSkinTester `modules/Diagnostics.lua:48`; PremadeGroupsFilterExtension `core/SkinSetup.lua:607` | call 3 · test 1 | thin (2) |
| Skin | `lib.RETIRED_FONTS` | none | call 0 · name-only 12 | zero — kept, documented |
| Skin | `lib.RegisterOwner` | all 21 | call 21 · test 47 | consumed (21) |
| Skin | `lib.RegisterSkin` | none | call 0 · test 46 | zero — kept, documented |
| Skin | `lib.Repaint` | none | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Skin | `lib.ResetToSkin` | 8: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, MultiMeters, QuickComms | call 14 · test 22 | consumed (8) |
| Skin | `lib.Resolve` | 8: AbsorbTracker, AuraMaster, ConsumableMaster, DropWatcher, KickCD, MultiMeters, PartyFrameEnhanced, QuickComms | call 0 · name-only 129 · def 22 · stub 21 · test 409 | consumed (8, read by hand) |
| Skin | `lib.ResolveSkin` | 5: AuraMaster, CombatTrail, KickCD, LibKa0sSkinTester, LootHistory | call 12 · test 127 | consumed (5) |
| Skin | `lib.SCHEMA` | LibKa0sSkinTester `modules/ShowroomValues.lua:210` | call 1 · stub 1 · test 27 | thin (1) |
| Skin | `lib.SOURCES` | none | call 0 · name-only 2 · test 17 | zero — kept, documented |
| Skin | `lib.SetChoice` | all 21 | call 21 · test 458 | consumed (21) |
| Skin | `lib.SetIgnore` | all 21 | call 42 · test 132 | consumed (21) |
| Skin | `lib.SetOutline` | all 21 | call 42 · test 60 | consumed (21) |
| Skin | `lib.SetOverride` | all 21 | call 42 · name-only 4 · test 33 | consumed (21) |
| Skin | `lib.Skins` | all 21 | call 50 · name-only 1 · test 83 | consumed (21) |
| Skin | `lib.Token` | 8: AbsorbTracker, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, LootHistory, OutfitterReborn, QuickComms | call 6 · name-only 41 · stub 36 · test 249 | consumed (8, read by hand) |
| Skin | `lib.Track` | none | call 0 · name-only 2 · def 2 · test 63 | zero — kept, documented |
| Skin | `lib.Untrack` | 5: CombatTrail, ConsumableMaster, KickCD, MultiMeters, QuickComms | call 5 · name-only 1 · def 1 · test 7 | consumed (5) |
| Skin | `lib.VOCAB` | none | call 0 · stub 19 · test 17 | zero — kept, documented |
| Skin | `lib.WriteChoice` | none | call 0 · test 60 | zero — kept, documented |
| Skin | `lib.byOwner` | none | call 0 · test 2 | zero — kept, documented |
| Skin | `lib.euiFacade` | none | call 0 | zero — kept, documented |
| Skin | `lib.euiPainted` | none | call 0 | zero — kept, documented |
| Skin | `lib.euiRefused` | CombatTrail `core/SkinSetup.lua:727`; OutfitterReborn `core/SkinSetup.lua:556` | call 2 | thin (2) |
| Skin | `lib.euiRegistered` | none | call 0 | zero — kept, documented |
| Skin | `lib.facades` | none | call 0 · test 1 | zero — kept, documented |
| Skin | `lib.owners` | none | call 0 · test 108 | zero — kept, documented |
| Skin | `lib.painted` | none | call 0 · name-only 4 · stub 1 · test 889 | zero — kept, documented |
| Skin | `lib.prim` | none | call 0 · test 13 | zero — kept, documented |
| Skin | `lib.shared` | none | call 0 · name-only 4 · stub 31 · test 1048 | zero — kept, documented |
| Skin | `lib.skins` | none | call 0 · stub 4 · test 215 | zero — kept, documented |
| Skin | `addonName` (descriptor) | none | call 0 | zero — kept, documented |
| Skin | `thirdPartySkinAddons` (descriptor) | none | call 0 | zero — kept, documented |
| Skin | `thirdPartySkinsOff` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `lib.AUTOCOMPLETE` | none | call 0 | zero — kept, documented |
| Widgets | `lib.AcquireBar` | CharacterLedger `modules/BrokerTooltip.lua:41` | call 1 · def 1 · test 8 | thin (1) |
| Widgets | `lib.AnchorSide` | RangeMaster `modules/Anchors_Screen.lua:190` | call 1 · test 4 | thin (1) |
| Widgets | `lib.ApplyDropRecord` | none | call 0 | zero — kept, documented |
| Widgets | `lib.Autocomplete` | BankLedger `modules/Browser.lua:219`; LibKa0sSkinTester `modules/ShowroomWidgets.lua:124`; LootHistory `core/WidgetsSetup.lua:355` | call 6 · test 53 | consumed (3) |
| Widgets | `lib.BAR` | none | call 0 · name-only 5 · stub 1 · test 55 | zero — kept, documented |
| Widgets | `lib.Bar` | CharacterLedger `modules/Journal.lua:871`; RangeMaster `modules/Elements_Indicator.lua:57` | call 5 · name-only 21 · def 5 · stub 1 · test 731 | thin (2) |
| Widgets | `lib.BarCompute` | none | call 0 · test 6 | zero — kept, documented |
| Widgets | `lib.BarFormatTimer` | CharacterLedger `modules/RowTooltip.lua:53` | call 1 · def 1 · test 6 | thin (1) |
| Widgets | `lib.BarShade` | CharacterLedger `modules/BarStyle.lua:178` | call 1 · def 1 · test 7 | thin (1) |
| Widgets | `lib.BarStyle` | CharacterLedger `modules/BarStyle.lua:191`; RangeMaster `modules/Elements_Indicator.lua:58` | call 2 · name-only 20 · def 1 · stub 34 · test 55 | thin (2) |
| Widgets | `lib.BarText` | CharacterLedger `modules/Interact.lua:169` | call 4 · test 5 | thin (1) |
| Widgets | `lib.ChartMath` | none | call 0 · test 2 | zero — kept, documented |
| Widgets | `lib.CloseMenu` | 12: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, TradeCraft | call 18 · name-only 27 · def 11 · test 96 | consumed (12) |
| Widgets | `lib.ContextMenu` | 9: CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, MultiMeters, OutfitterReborn, QuickComms, TradeCraft | call 16 · name-only 6 · def 6 · test 118 | consumed (9) |
| Widgets | `lib.CopyWindow` | 5: BankLedger, LibKa0sSkinTester, LootHistory, MultiMeters, QuickComms | call 8 · name-only 1 · def 1 · test 19 | consumed (5) |
| Widgets | `lib.DRAG_HANDLE` | AbsorbTracker `modules/Display.lua:29`; AuraMaster `modules/Anchors.lua:466` | call 2 · test 49 | thin (2) |
| Widgets | `lib.DRAG_HANDLE_STRINGS` | none | call 0 | zero — kept, documented |
| Widgets | `lib.DRAG_PLACE` | none | call 0 | zero — kept, documented |
| Widgets | `lib.DockTestStrip` | AuraMaster `modules/Anchors.lua:1220`; RangeMaster `modules/Container.lua:707` | call 4 · name-only 2 · test 4 | thin (2) |
| Widgets | `lib.DragHandle` | 8: AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, LibKa0sSkinTester, QuickComms, RangeMaster, TradeCraft | call 15 · def 2 · test 92 | consumed (8) |
| Widgets | `lib.DropRecord` | none | call 0 | zero — kept, documented |
| Widgets | `lib.Dropdown` | 12: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster | call 18 · name-only 1 · stub 20 · test 357 | consumed (12) |
| Widgets | `lib.FOOTER` | 10: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, OutfitterReborn, RangeMaster, TradeCraft | call 15 · test 57 | consumed (10) |
| Widgets | `lib.Footer` | 11: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, OutfitterReborn, RangeMaster, TradeCraft | call 18 · name-only 2 · def 3 · stub 20 · test 83 | consumed (11) |
| Widgets | `lib.HEADER` | 7: CharacterLedger, CombatTrail, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, TradeCraft | call 7 · name-only 22 · test 68 | consumed (7) |
| Widgets | `lib.HEADER_STRINGS` | none | call 0 · test 2 | zero — kept, documented |
| Widgets | `lib.HeaderButton` | none | call 0 · test 3 | zero — kept, documented |
| Widgets | `lib.HeaderButtons` | 15: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 32 · name-only 8 · def 6 · test 121 | consumed (15) |
| Widgets | `lib.IconText` | OutfitterReborn `core/WidgetsSetup.lua:252` | call 2 · name-only 1 · def 1 · test 5 | thin (1) |
| Widgets | `lib.LINE_CHART` | LootHistory `core/WidgetsSetup.lua:337` | call 1 · test 1 | thin (1) |
| Widgets | `lib.LineChart` | LibKa0sSkinTester `modules/ShowroomWidgets.lua:135`; LootHistory `core/WidgetsSetup.lua:321` | call 5 · test 7 | thin (2) |
| Widgets | `lib.OwnerWarnings` | none | call 0 | zero — kept, documented |
| Widgets | `lib.ROW_BOX` | 6: CharacterLedger, ConsumableMaster, ItemSearch, KickCD, LootHistory, TradeCraft | call 8 · test 12 | consumed (6) |
| Widgets | `lib.ReleaseBars` | CharacterLedger `modules/BrokerTooltip.lua:326` | call 1 · def 1 · test 5 | thin (1) |
| Widgets | `lib.ReorderList` | 9: CharacterLedger, ConsumableMaster, ItemSearch, KickCD, LootHistory, MultiMeters, QuickComms, RangeMaster, TradeCraft | call 20 · name-only 2 · test 72 | consumed (9) |
| Widgets | `lib.SearchBox` | 5: BankLedger, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory | call 8 · name-only 1 · test 43 | consumed (5) |
| Widgets | `lib.SelectedColor` | ItemSearch `core/WidgetsSetup.lua:166` | call 1 · name-only 1 · def 1 · test 43 | thin (1) |
| Widgets | `lib.SnapNearest` | none | call 0 | zero — kept, documented |
| Widgets | `lib.SnapRect` | none | call 0 | zero — kept, documented |
| Widgets | `lib.TEST_STRIP` | 4: AbsorbTracker, DropWatcher, MultiMeters, OutfitterReborn | call 4 · test 31 | consumed (4) |
| Widgets | `lib.TestStrip` | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, RangeMaster, TradeCraft | call 28 · name-only 2 · def 4 · test 83 | consumed (13) |
| Widgets | `ApplyStyle` (instance) | CharacterLedger `modules/Journal.lua:159` | call 0 · name-only 9 · def 3 · test 66 | thin (1, read by hand) |
| Widgets | `Close` (instance) | BankLedger `modules/Browser.lua:122`; LootHistory `modules/BrowserViews.lua:45` | call 0 · name-only 56 · def 19 · stub 4 · test 242 | thin (2, read by hand) |
| Widgets | `IsShown` (instance) | none | call 0 · name-only 584 · def 17 · stub 43 · test 4810 | zero — kept, documented |
| Widgets | `Layout` (instance) | none | call 0 · name-only 86 · def 27 · stub 1 · test 490 | zero — kept, documented |
| Widgets | `LayoutMarks` (instance) | none | call 0 | zero — kept, documented |
| Widgets | `LayoutSegments` (instance) | none | call 0 | zero — kept, documented |
| Widgets | `PaintMarks` (instance) | none | call 0 · name-only 1 · def 1 | zero — kept, documented |
| Widgets | `Park` (instance) | none | call 0 · name-only 6 · def 3 · test 25 | zero — kept, documented |
| Widgets | `RedrawTimer` (instance) | none | call 0 | zero — kept, documented |
| Widgets | `Refresh` (instance) | none | call 0 · name-only 414 · def 85 · stub 1 · test 1199 | zero — kept, documented |
| Widgets | `Release` (instance) | none | call 0 · name-only 26 · def 11 · stub 37 · test 240 | zero — kept, documented |
| Widgets | `Repaint` (instance) | none | call 0 · name-only 13 · def 6 · test 17 | zero — kept, documented |
| Widgets | `SetEnabled` (instance) | none | call 0 · name-only 84 · def 8 · stub 45 · test 422 | zero — kept, documented |
| Widgets | `SetTimer` (instance) | CharacterLedger `modules/Rows.lua:332` | call 0 · name-only 6 · def 1 · test 8 | thin (1, read by hand) |
| Widgets | `SetValues` (instance) | CharacterLedger `modules/Journal.lua:160`; RangeMaster `modules/Elements_Indicator.lua:104` | call 0 · name-only 8 · def 1 · test 26 | thin (2, read by hand) |
| Widgets | `addonName` (descriptor) | 4: BankLedger, LibKa0sSkinTester, MultiMeters, QuickComms | call 4 | consumed (4) |
| Widgets | `anchorTo` (descriptor) | BankLedger `modules/Export.lua:292`; MultiMeters `modules/Export_Modal.lua:358` | call 2 | thin (2) |
| Widgets | `applySkin` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `backdrop` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `clear` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `dock` (descriptor) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, RangeMaster, TradeCraft | call 0 | consumed (13, read by hand) |
| Widgets | `editWidth` (descriptor) | MultiMeters `modules/Export_Modal.lua:350` | call 1 | thin (1) |
| Widgets | `font` (descriptor) | BankLedger `modules/Export.lua:285`; MultiMeters `modules/Export_Modal.lua:348` | call 2 | thin (2) |
| Widgets | `fontSize` (descriptor) | MultiMeters `modules/Export_Modal.lua:349` | call 1 | thin (1) |
| Widgets | `gap` (descriptor) | RangeMaster `modules/Container.lua:691` | call 0 | thin (1, read by hand) |
| Widgets | `handle` (descriptor) | 5: AbsorbTracker, AuraMaster, KickCD, RangeMaster, TradeCraft | call 0 | consumed (5, read by hand) |
| Widgets | `height` (descriptor) | LibKa0sSkinTester `modules/ShowroomWidgets.lua:222`; MultiMeters `modules/Export_Modal.lua:346` | call 2 | thin (2) |
| Widgets | `hoverXs` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `inset` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `integer` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `makeCloseButton` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `markers` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `name` (descriptor) | BankLedger `modules/Export.lua:283`; LibKa0sSkinTester `modules/ShowroomWidgets.lua:221`; MultiMeters `modules/Export_Modal.lua:344` | call 3 | consumed (3) |
| Widgets | `onOffset` (descriptor) | 6: BankLedger, DropWatcher, ItemSearch, LootHistory, MultiMeters, TradeCraft | call 0 | consumed (6, read by hand) |
| Widgets | `onSettings` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `scrollName` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `series` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `target` (descriptor) | 4: DropWatcher, KickCD, RangeMaster, TradeCraft | call 0 | consumed (4, read by hand) |
| Widgets | `title` (descriptor) | BankLedger `modules/Export.lua:284`; LibKa0sSkinTester `modules/ShowroomWidgets.lua:222`; MultiMeters `modules/Export_Modal.lua:347` | call 3 | consumed (3) |
| Widgets | `titleBar` (descriptor) | 9: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, TradeCraft | call 0 | consumed (9, read by hand) |
| Widgets | `width` (descriptor) | LibKa0sSkinTester `modules/ShowroomWidgets.lua:222`; MultiMeters `modules/Export_Modal.lua:345` | call 2 | thin (2) |
| Widgets | `window` (descriptor) | 8: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LootHistory, MultiMeters, TradeCraft | call 0 | consumed (8, read by hand) |
| Widgets | `xMax` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `xMin` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `yMax` (descriptor) | none | call 0 | zero — kept, documented |
| Widgets | `yMin` (descriptor) | none | call 0 | zero — kept, documented |
| Export | `lib.Cell` | none | call 0 · name-only 5 · def 2 · test 24 | zero — kept, documented |
| Export | `lib.FORMATS` | none | call 0 · test 1 | zero — kept, documented |
| Export | `lib.FORMAT_LABEL` | none | call 0 | zero — kept, documented |
| Export | `lib.IsBook` | none | call 0 | zero — kept, documented |
| Export | `lib.Plain` | none | call 0 · name-only 3 · def 2 · stub 4 · test 91 | zero — kept, documented |
| Export | `lib.Serialize` | LootHistory `modules/Export.lua:127` | call 1 · name-only 2 · stub 33 · test 23 | thin (1) |
| Export | `lib.WINDOW` | none | call 0 · name-only 56 · stub 6 · test 121 | zero — kept, documented |
| Export | `lib.WINDOW_STRINGS` | none | call 0 | zero — kept, documented |
| Export | `lib.Window` | LootHistory `core/WidgetsSetup.lua:258` | call 2 · name-only 210 · def 4 · stub 2 · test 981 | thin (1, read by hand) |
| Export | `Export` (instance) | none | call 0 · name-only 31 · def 2 · stub 1 · test 686 | zero — kept, documented |
| Export | `GetChoice` (instance) | none | call 0 · name-only 10 · test 147 | zero — kept, documented |
| Export | `GetCopyWindow` (instance) | LootHistory `modules/Export.lua:405` | call 0 · name-only 1 | thin (1, read by hand) |
| Export | `GetFrame` (instance) | LootHistory `modules/Export.lua:419` | call 0 · name-only 1 · test 13 | thin (1, read by hand) |
| Export | `Hide` (instance) | LootHistory `modules/Export.lua:415` | call 0 · name-only 1131 · def 37 · stub 26 · test 1698 | thin (1, read by hand) |
| Export | `Open` (instance) | LootHistory `modules/Export.lua:436` | call 0 · name-only 98 · def 32 · stub 5 · test 994 | thin (1, read by hand) |
| Export | `addonName` (descriptor) | LootHistory `core/WidgetsSetup.lua:259` | call 1 | thin (1) |
| Export | `anchorTo` (descriptor) | LootHistory `core/WidgetsSetup.lua:268` | call 1 | thin (1) |
| Export | `copyName` (descriptor) | LootHistory `core/WidgetsSetup.lua:261` | call 1 | thin (1) |
| Export | `copyTitle` (descriptor) | LootHistory `core/WidgetsSetup.lua:262` | call 1 | thin (1) |
| Export | `font` (descriptor) | LootHistory `core/WidgetsSetup.lua:263` | call 1 | thin (1) |
| Export | `fontSize` (descriptor) | LootHistory `core/WidgetsSetup.lua:264` | call 1 | thin (1) |
| Export | `formats` (descriptor) | none | call 0 | zero — kept, documented |
| Export | `isLocked` (descriptor) | LootHistory `core/WidgetsSetup.lua:270` | call 1 | thin (1) |
| Export | `makeButton` (descriptor) | LootHistory `core/WidgetsSetup.lua:271` | call 1 | thin (1) |
| Export | `name` (descriptor) | LootHistory `core/WidgetsSetup.lua:260` | call 1 | thin (1) |
| Export | `onExport` (descriptor) | LootHistory `core/WidgetsSetup.lua:295` | call 1 | thin (1) |
| Export | `onHide` (descriptor) | LootHistory `core/WidgetsSetup.lua:287` | call 1 | thin (1) |
| Export | `onShow` (descriptor) | LootHistory `core/WidgetsSetup.lua:276` | call 1 | thin (1) |
| Export | `strata` (descriptor) | LootHistory `core/WidgetsSetup.lua:267` | call 1 | thin (1) |
| Export | `strings` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `lib.AT_ENABLE_MAX` | none | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.BUFFER_SLACK` | none | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.DIAG_MAX_LINES` | none | call 0 · test 1 | zero — kept, documented |
| DebugLog | `lib.DIAG_MAX_PER_LIST` | none | call 0 | zero — kept, documented |
| DebugLog | `lib.FormatColored` | ConsumableMaster `core/DebugLogSetup.lua:361` | call 1 · stub 6 · test 64 | thin (1) |
| DebugLog | `lib.FormatPlain` | ConsumableMaster `core/DebugLogSetup.lua:361` | call 1 · stub 8 · test 81 | thin (1) |
| DebugLog | `lib.GATE_MAX_KEYS` | none | call 0 | zero — kept, documented |
| DebugLog | `lib.MAX_BUFFER` | none | call 0 · test 8 | zero — kept, documented |
| DebugLog | `lib.MakeCloseButton` | none | call 0 · name-only 51 · def 21 · stub 41 · test 181 | zero — kept, documented |
| DebugLog | `lib.New` | all 21 | call 21 · name-only 281 · def 49 · stub 33 · test 1240 | consumed (21) |
| DebugLog | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| DebugLog | `lib.Serialize` | ConsumableMaster `core/DebugLogSetup.lua:344` | call 1 · name-only 2 · stub 33 · test 23 | thin (1) |
| DebugLog | `lib.TIME_COPY` | none | call 0 | zero — kept, documented |
| DebugLog | `lib.UNCHANGED_SUFFIX_FORMAT` | none | call 0 · test 1 | zero — kept, documented |
| DebugLog | `Add` (instance) | 17: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 30 · name-only 99 · def 13 · stub 25 · test 610 | consumed (17) |
| DebugLog | `BufferSize` (instance) | none | call 0 · stub 17 · test 72 | zero — kept, documented |
| DebugLog | `BuildDiagnostics` (instance) | none | call 0 · stub 23 · test 54 | zero — kept, documented |
| DebugLog | `Clear` (instance) | ConsumableMaster `core/DebugLogSetup.lua:314` | call 1 · name-only 66 · def 28 · stub 21 · test 697 | thin (1) |
| DebugLog | `ConsoleCheckbox` (instance) | 14: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 17 · stub 18 · test 43 | consumed (14) |
| DebugLog | `CopyText` (instance) | none | call 0 · stub 7 · test 31 | zero — kept, documented |
| DebugLog | `Debug` (instance) | all 21 | call 21 · name-only 1095 · stub 82 · test 706 | consumed (21) |
| DebugLog | `DebugAtEnable` (instance) | all 21 | call 54 · name-only 34 · def 1 · stub 37 · test 22 | consumed (21) |
| DebugLog | `DebugChanged` (instance) | 18: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 28 · name-only 36 · def 1 · stub 33 · test 40 | consumed (18) |
| DebugLog | `DebugForget` (instance) | 8: AuraMaster, BankLedger, ConsumableMaster, KickCD, LootHistory, PartyFrameEnhanced, PremadeGroupsFilterExtension, WhatGroup | call 11 · name-only 10 · def 1 · stub 22 · test 4 | consumed (8) |
| DebugLog | `DebugOnce` (instance) | 18: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 24 · name-only 28 · def 3 · stub 35 · test 46 | consumed (18) |
| DebugLog | `DebugVerb` (instance) | 12: CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft | call 12 · stub 26 · test 44 | consumed (12) |
| DebugLog | `FindLine` (instance) | none | call 0 · stub 17 · test 120 | zero — kept, documented |
| DebugLog | `Hide` (instance) | 7: BankLedger, ConsumableMaster, KickCD, LootHistory, MultiMeters, PanelMaster, PrettyChat | call 9 · name-only 1122 · def 37 · stub 26 · test 1698 | consumed (7) |
| DebugLog | `IsEnabled` (instance) | 5: AuraMaster, CombatTrail, ConsumableMaster, PrettyChat, QuickComms | call 6 · name-only 42 · def 3 · stub 44 · test 252 | consumed (5) |
| DebugLog | `IsShown` (instance) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 27 · name-only 557 · def 17 · stub 43 · test 4810 | consumed (19) |
| DebugLog | `LastLine` (instance) | none | call 0 · stub 17 · test 53 | zero — kept, documented |
| DebugLog | `MakeCloseButton` (instance) | none | call 0 · name-only 51 · def 21 · stub 41 · test 181 | zero — kept, documented |
| DebugLog | `RefreshHeader` (instance) | ConsumableMaster `core/DebugLogSetup.lua:318` | call 1 · stub 19 · test 11 | thin (1) |
| DebugLog | `Report` (instance) | 16: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, QuickComms, TradeCraft | call 26 · name-only 12 · def 3 · stub 33 · test 109 | consumed (16) |
| DebugLog | `RunDiagnostics` (instance) | all 21 | call 26 · name-only 4 · stub 31 · test 90 | consumed (21) |
| DebugLog | `Serialize` (instance) | ConsumableMaster `core/DebugLogSetup.lua:344` | call 1 · name-only 2 · stub 33 · test 23 | thin (1) |
| DebugLog | `SetEnabled` (instance) | 9: AbsorbTracker, AuraMaster, BankLedger, CombatTrail, ConsumableMaster, LootHistory, MultiMeters, PrettyChat, WhatGroup | call 14 · name-only 70 · def 8 · stub 45 · test 422 | consumed (9) |
| DebugLog | `Show` (instance) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 31 · name-only 663 · def 31 · stub 24 · test 2460 | consumed (19) |
| DebugLog | `ShowCopy` (instance) | ConsumableMaster `core/DebugLogSetup.lua:317` | call 1 · def 1 · stub 19 · test 33 | thin (1) |
| DebugLog | `Text` (instance) | none | call 0 · name-only 353 · def 8 · stub 56 · test 615 | zero — kept, documented |
| DebugLog | `Toggle` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 22 · name-only 71 · def 34 · stub 22 · test 480 | consumed (20) |
| DebugLog | `UpdateScrollBar` (instance) | ConsumableMaster `core/DebugLogSetup.lua:319` | call 1 · stub 19 · test 23 | thin (1) |
| DebugLog | `UpdateStatus` (instance) | ConsumableMaster `core/DebugLogSetup.lua:320` | call 1 · stub 19 · test 18 | thin (1) |
| DebugLog | `buffer` (instance) | none | call 0 · stub 23 · test 668 | zero — kept, documented |
| DebugLog | `L` (descriptor) | 12: AbsorbTracker, AuraMaster, CharacterLedger, DropWatcher, ItemSearch, LibKa0sSkinTester, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 12 | consumed (12) |
| DebugLog | `addonName` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `applySkin` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `brandName` (descriptor) | 20: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| DebugLog | `diagnostics` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `diagnosticsEnablesLogging` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `font` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `fontSize` (descriptor) | ConsumableMaster `core/DebugLogSetup.lua:222` | call 1 | thin (1) |
| DebugLog | `initSummary` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `isEnabled` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `makeCloseButton` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `name` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `onClear` (descriptor) | AuraMaster `core/DebugLogSetup.lua:207`; MultiMeters `core/DebugLogSetup.lua:428` | call 2 | thin (2) |
| DebugLog | `onSettings` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `onVisibilityChanged` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `print` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `safeToString` (descriptor) | 18: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 18 | consumed (18) |
| DebugLog | `setEnabled` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `skin` (descriptor) | none | call 0 | zero — kept, documented |
| DebugLog | `slash` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `title` (descriptor) | all 21 | call 21 | consumed (21) |
| DebugLog | `unchangedSuffix` (descriptor) | ConsumableMaster `core/DebugLogSetup.lua:215` | call 1 | thin (1) |
| Slash | `lib.CommandRows` | ConsumableMaster `settings/Slash.lua:705`; KickCD `settings/Slash.lua:420` | call 2 · name-only 7 · stub 5 · test 13 | thin (2) |
| Slash | `lib.DISABLED_LINE_FORMAT` | LootHistory `settings/Slash.lua:229`; OutfitterReborn `core/LifecycleSetup.lua:150`; PanelMaster `settings/Slash.lua:792` | call 3 · stub 60 · test 74 | consumed (3) |
| Slash | `lib.FindCommand` | ConsumableMaster `settings/Slash.lua:704`; KickCD `settings/Slash.lua:419` | call 2 · name-only 7 · stub 3 · test 12 | thin (2) |
| Slash | `lib.FormatKV` | 11: AbsorbTracker, AuraMaster, DropWatcher, LibKa0sSkinTester, LootHistory, PanelMaster, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 11 · name-only 6 · stub 8 · test 47 | consumed (11) |
| Slash | `lib.FormatRow` | AbsorbTracker `settings/Slash.lua:43`; PartyFrameEnhanced `settings/Slash.lua:293` | call 2 · stub 8 · test 29 | thin (2) |
| Slash | `lib.FormatValue` | 16: AbsorbTracker, AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 18 · name-only 10 · def 4 · stub 4 · test 27 | consumed (16) |
| Slash | `lib.LIVE_VERBS` | 12: AbsorbTracker, AuraMaster, BankLedger, CombatTrail, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PrettyChat, RangeMaster, WhatGroup | call 12 · name-only 2 · stub 8 · test 51 | consumed (12) |
| Slash | `lib.New` | 14: AbsorbTracker, AuraMaster, BankLedger, CombatTrail, ConsumableMaster, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, WhatGroup | call 14 · name-only 288 · def 49 · stub 33 · test 1240 | consumed (14) |
| Slash | `lib.PERF_HELD_LINE` | none | call 0 · stub 4 · test 15 | zero — kept, documented |
| Slash | `lib.ParseBool` | ConsumableMaster `settings/Slash.lua:533`; MultiMeters `settings/Slash.lua:503` | call 2 · name-only 1 · def 1 · stub 1 · test 12 | thin (2) |
| Slash | `lib.ParseValue` | 5: AuraMaster, BankLedger, ConsumableMaster, KickCD, PanelMaster | call 5 · stub 8 · test 7 | consumed (5) |
| Slash | `lib.ProfileNames` | AbsorbTracker `settings/Slash.lua:556` | call 2 · test 2 | thin (1) |
| Slash | `lib.STRINGS` | LootHistory `settings/Slash.lua:247` | call 1 · stub 5 · test 196 | thin (1) |
| Slash | `lib.SplitVerb` | AbsorbTracker `settings/Slash.lua:398`; ConsumableMaster `settings/Slash.lua:703`; KickCD `settings/Slash.lua:418` | call 6 · name-only 10 · stub 5 · test 16 | consumed (3) |
| Slash | `BuildListLines` (instance) | BankLedger `settings/Slash.lua:499`; LootHistory `settings/Slash.lua:545`; PanelMaster `settings/Slash.lua:773` | call 3 · name-only 2 · def 1 · stub 12 · test 50 | consumed (3) |
| Slash | `CliGet` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, RangeMaster, TradeCraft, WhatGroup | call 28 · name-only 3 · stub 12 · test 40 | consumed (20) |
| Slash | `CliList` (instance) | all 21 | call 21 · name-only 3 · stub 12 · test 14 | consumed (21) |
| Slash | `CliProfile` (instance) | 16: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 20 · name-only 3 · def 1 · stub 17 · test 56 | consumed (16) |
| Slash | `CliReset` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, RangeMaster, TradeCraft, WhatGroup | call 20 · name-only 3 · stub 12 · test 40 | consumed (20) |
| Slash | `CliResetAll` (instance) | none | call 0 · name-only 6 · def 3 · stub 13 · test 64 | zero — deliberate host copy |
| Slash | `CliSet` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, RangeMaster, TradeCraft, WhatGroup | call 26 · name-only 11 · stub 18 · test 118 | consumed (20) |
| Slash | `CliVersion` (instance) | 15: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PremadeGroupsFilterExtension, PrettyChat, QuickComms, TradeCraft, WhatGroup | call 15 · name-only 3 · stub 16 · test 15 | consumed (15) |
| Slash | `DisabledLine` (instance) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 21 · name-only 12 · def 1 · stub 37 · test 153 | consumed (19) |
| Slash | `HelpHeader` (instance) | LootHistory `settings/Slash.lua:543` | call 1 · stub 10 · test 23 | thin (1) |
| Slash | `HelpRows` (instance) | LootHistory `settings/Slash.lua:544`; MultiMeters `settings/Slash.lua:967`; PanelMaster `settings/Slash.lua:771` | call 3 · stub 21 · test 28 | consumed (3) |
| Slash | `LandingRows` (instance) | all 21 | call 21 · name-only 12 · stub 29 · test 55 | consumed (21) |
| Slash | `OnSlash` (instance) | all 21 | call 21 · name-only 20 · def 2 · stub 25 · test 1109 | consumed (21) |
| Slash | `PerfHeldLine` (instance) | PartyFrameEnhanced `settings/Slash.lua:144`; TradeCraft `core/LifecycleSetup.lua:20` | call 3 · name-only 1 · def 1 · stub 11 · test 26 | thin (2) |
| Slash | `PrintHelp` (instance) | all 21 | call 24 · name-only 3 · stub 52 · test 34 | consumed (21) |
| Slash | `ProfileSwitch` (instance) | 6: AbsorbTracker, BankLedger, ConsumableMaster, LootHistory, PanelMaster, PartyFrameEnhanced | call 6 · def 1 · stub 22 · test 40 | consumed (6) |
| Slash | `SetRowAnnotator` (instance) | AbsorbTracker `settings/Slash.lua:829`; AuraMaster `settings/Slash.lua:655` | call 2 · stub 17 | thin (2) |
| Slash | `Text` (instance) | LootHistory `settings/Slash.lua:584`; PanelMaster `settings/Slash.lua:784`; PrettyChat `settings/Slash.lua:432` | call 3 · name-only 350 · def 8 · stub 56 · test 615 | consumed (3) |
| Slash | `L` (descriptor) | 5: ConsumableMaster, KickCD, LibKa0sSkinTester, PanelMaster, WhatGroup | call 5 | consumed (5) |
| Slash | `aliases` (descriptor) | 11: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, PartyFrameEnhanced, RangeMaster, TradeCraft | call 11 | consumed (11) |
| Slash | `allRows` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `applyDefault` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `brandName` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `bulkBegin` (descriptor) | 13: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Slash | `bulkEnd` (descriptor) | 13: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, QuickComms, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Slash | `colorDecode` (descriptor) | AuraMaster `settings/Slash.lua:648`; ConsumableMaster `settings/Slash.lua:684` | call 2 | thin (2) |
| Slash | `colorEncode` (descriptor) | AuraMaster `settings/Slash.lua:649`; ConsumableMaster `settings/Slash.lua:685` | call 2 | thin (2) |
| Slash | `commands` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `debug` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `findRow` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `format` (descriptor) | 10: AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, LootHistory, MultiMeters, OutfitterReborn, PrettyChat, QuickComms | call 10 | consumed (10) |
| Slash | `get` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `groupKey` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `isEnabled` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `isPerfHeld` (descriptor) | 8: AbsorbTracker, ConsumableMaster, ItemSearch, KickCD, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 8 | consumed (8) |
| Slash | `liveVerbs` (descriptor) | 18: AbsorbTracker, AuraMaster, BankLedger, CombatTrail, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 18 | consumed (18) |
| Slash | `parse` (descriptor) | 9: AuraMaster, BankLedger, ConsumableMaster, KickCD, LibKa0sSkinTester, PanelMaster, PrettyChat, QuickComms, WhatGroup | call 9 | consumed (9) |
| Slash | `print` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `profiles` (descriptor) | 16: AbsorbTracker, AuraMaster, BankLedger, ConsumableMaster, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 16 | consumed (16) |
| Slash | `set` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `slash` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `slashAliases` (descriptor) | all 21 | call 21 | consumed (21) |
| Slash | `version` (descriptor) | all 21 | call 21 | consumed (21) |
| Launcher | `lib.New` | all 21 | call 21 · name-only 281 · def 49 · stub 33 · test 1240 | consumed (21) |
| Launcher | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Launcher | `IsRegistered` (instance) | 9: AbsorbTracker, DropWatcher, ItemSearch, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 9 · name-only 1 · stub 17 · test 73 | consumed (9) |
| Launcher | `IsShown` (instance) | 11: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, ItemSearch, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 11 · name-only 573 · def 17 · stub 43 · test 4810 | consumed (11) |
| Launcher | `Object` (instance) | none | call 0 · name-only 5 · def 3 · stub 17 · test 168 | zero — kept, documented |
| Launcher | `Register` (instance) | all 21 | call 21 · name-only 58 · def 25 · stub 29 · test 475 | consumed (21) |
| Launcher | `SetShown` (instance) | all 21 | call 21 · name-only 509 · def 4 · stub 29 · test 117 | consumed (21) |
| Launcher | `L` (descriptor) | none | call 0 | zero — kept, documented |
| Launcher | `debug` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `debugAtEnable` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `entryClients` (descriptor) | none | call 0 | zero — kept, documented |
| Launcher | `extraEntries` (descriptor) | CharacterLedger `core/LauncherSetup.lua:71`; LootHistory `core/LauncherSetup.lua:291`; TradeCraft `core/LauncherSetup.lua:63` | call 3 | consumed (3) |
| Launcher | `icon` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `isEnabled` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `isLocked` (descriptor) | 17: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 17 | consumed (17) |
| Launcher | `isTestMode` (descriptor) | 13: AuraMaster, BankLedger, CharacterLedger, DropWatcher, ItemSearch, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 13 | consumed (13) |
| Launcher | `label` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `minimap` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `name` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `onTooltipShow` (descriptor) | BankLedger `core/LauncherSetup.lua:287`; LootHistory `core/LauncherSetup.lua:316`; OutfitterReborn `core/LauncherSetup.lua:169` | call 3 | consumed (3) |
| Launcher | `openSettings` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `openSkinPicker` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `owner` (descriptor) | none | call 0 | zero — kept, documented |
| Launcher | `print` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `setEnabled` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Launcher | `version` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Options | `lib.APPEARANCE_STRINGS` | none | call 0 · stub 1 · test 1 | zero — kept, documented |
| Options | `lib.CreateMediaPicker` | LibKa0sSkinTester `modules/ShowroomControls.lua:99`; PanelMaster `settings/OptionsSetup.lua:190` | call 2 · name-only 1 · def 1 · stub 1 · test 9 | thin (2) |
| Options | `lib.KEYBIND_STRINGS` | none | call 0 · test 9 | zero — kept, documented |
| Options | `lib.LAYOUT` | none | call 0 · name-only 7 · stub 2 · test 109 | zero — kept, documented |
| Options | `lib.New` | all 21 | call 21 · name-only 281 · def 49 · stub 33 · test 1240 | consumed (21) |
| Options | `lib.PatchAlwaysShowScrollbar` | none | call 0 · stub 18 · test 25 | zero — kept, documented |
| Options | `lib.SKIN_NOTICE_VERSION` | none | call 0 · test 24 | zero — kept, documented |
| Options | `lib.SKIN_PICKER_STRINGS` | none | call 0 · test 17 | zero — kept, documented |
| Options | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Options | `AceGUI` (instance) | 8: AuraMaster, BankLedger, DropWatcher, ItemSearch, PanelMaster, PremadeGroupsFilterExtension, QuickComms, WhatGroup | call 32 · name-only 65 · stub 29 · test 1089 | consumed (8) |
| Options | `AddSpacer` (instance) | 9: AuraMaster, BankLedger, CharacterLedger, DropWatcher, LootHistory, PremadeGroupsFilterExtension, PrettyChat, QuickComms, WhatGroup | call 38 · name-only 22 · stub 21 · test 22 | consumed (9) |
| Options | `AppearanceRows` (instance) | CombatTrail `settings/General.lua:228` | call 1 · def 1 · stub 33 · test 14 | thin (1) |
| Options | `AppearanceTab` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 · name-only 1 · def 1 · stub 25 · test 30 | consumed (20) |
| Options | `AttachTooltip` (instance) | 13: AbsorbTracker, AuraMaster, CharacterLedger, ConsumableMaster, DropWatcher, KickCD, MultiMeters, PanelMaster, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 52 · name-only 60 · def 2 · stub 20 · test 43 | consumed (13) |
| Options | `BANNER_H` (instance) | AbsorbTracker `settings/UnitPanel.lua:173`; PanelMaster `settings/PanelEditor.lua:520` | call 5 · stub 6 · test 33 | thin (2) |
| Options | `BUTTON_PAIR_REL` (instance) | 5: AuraMaster, DropWatcher, LootHistory, PanelMaster, QuickComms | call 13 · name-only 3 · stub 7 · test 40 | consumed (5) |
| Options | `BarGroup` (instance) | 8: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, KickCD, LootHistory, PanelMaster, PartyFrameEnhanced | call 11 · stub 18 · test 21 | consumed (8) |
| Options | `BorderGroup` (instance) | 11: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, OutfitterReborn, PanelMaster, PartyFrameEnhanced, RangeMaster | call 23 · name-only 5 · def 1 · stub 18 · test 23 | consumed (11) |
| Options | `BuildLandingPage` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 21 · name-only 1 · stub 5 · test 63 | consumed (20) |
| Options | `CHROME_GAP` (instance) | QuickComms `settings/CalloutPopup.lua:270` | call 2 · stub 7 · test 27 | thin (1) |
| Options | `CLASS_COLOR_NOTE` (instance) | AuraMaster `settings/Bars.lua:105`; PanelMaster `settings/PanelEditor.lua:395` | call 3 · name-only 1 · stub 4 · test 30 | thin (2) |
| Options | `ChoiceGrid` (instance) | AuraMaster `settings/Filters.lua:667` | call 2 · stub 23 · test 4 | thin (1) |
| Options | `ClearScroll` (instance) | all 21 | call 42 · stub 23 · test 66 | consumed (21) |
| Options | `ColorPair` (instance) | 9: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, KickCD, LootHistory, OutfitterReborn, PartyFrameEnhanced, RangeMaster | call 22 · name-only 13 · def 1 · stub 18 · test 17 | consumed (9) |
| Options | `CreateOptionsPanel` (instance) | all 21 | call 21 · name-only 11 · stub 35 · test 59 | consumed (21) |
| Options | `CreatePanel` (instance) | all 21 | call 72 · name-only 6 · def 1 · stub 22 · test 102 | consumed (21) |
| Options | `Drawer` (instance) | QuickComms `settings/Groups_When.lua:753` | call 1 · stub 40 · test 22 | thin (1) |
| Options | `EnsureDefaultsButton` (instance) | LibKa0sSkinTester `settings/OptionsSetup.lua:339`; WhatGroup `settings/OptionsSetup.lua:332` | call 2 · def 2 · stub 20 · test 22 | thin (2) |
| Options | `EnsureScroll` (instance) | 17: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, PanelMaster, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 44 · name-only 7 · def 1 · stub 33 · test 35 | consumed (17) |
| Options | `FONT_FLAGS` (instance) | none | call 0 · name-only 1 · stub 5 · test 21 | zero — deliberate host copy |
| Options | `FONT_FLAGS_SORT` (instance) | none | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `FontGroup` (instance) | 10: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, OutfitterReborn, PartyFrameEnhanced, RangeMaster | call 16 · name-only 5 · def 1 · stub 19 · test 18 | consumed (10) |
| Options | `HideSkinPicker` (instance) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 30 · name-only 73 · def 21 · stub 34 · test 267 | consumed (15) |
| Options | `ID_NAME_HINT` (instance) | none | call 0 · stub 26 · test 4 | zero — kept, documented |
| Options | `IconChooser` (instance) | LootHistory `settings/PanelToastLayout.lua:998`; OutfitterReborn `settings/OutfitWindow.lua:90`; QuickComms `settings/Editors.lua:300` | call 8 · name-only 4 · def 1 · stub 11 · test 39 | consumed (3) |
| Options | `IconChooserIsStoodDown` (instance) | none | call 0 · stub 11 · test 11 | zero — kept, documented |
| Options | `IconChooserLease` (instance) | none | call 0 · stub 11 · test 11 | zero — kept, documented |
| Options | `IconChooserStandDown` (instance) | none | call 0 · stub 8 · test 11 | zero — kept, documented |
| Options | `IconChooserStandUp` (instance) | none | call 0 · stub 8 · test 11 | zero — kept, documented |
| Options | `IdInput` (instance) | KickCD `settings/Spells_Header.lua:249` | call 1 · name-only 1 · stub 22 · test 21 | thin (1) |
| Options | `IdList` (instance) | 7: AuraMaster, BankLedger, CombatTrail, DropWatcher, LootHistory, QuickComms, TradeCraft | call 14 · stub 25 · test 114 | consumed (7) |
| Options | `InlineButtonPair` (instance) | 11: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, QuickComms, RangeMaster | call 41 · def 1 · stub 21 · test 23 | consumed (11) |
| Options | `KEYBINDS_UNCHANGED` (instance) | 12: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, QuickComms, TradeCraft, WhatGroup | call 15 · stub 27 · test 21 | consumed (12) |
| Options | `KeybindRows` (instance) | none | call 0 · stub 33 · test 34 | zero — kept, documented |
| Options | `KeybindingsTab` (instance) | 12: BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, QuickComms, TradeCraft, WhatGroup | call 12 · stub 34 · test 12 | consumed (12) |
| Options | `LSMValues` (instance) | 5: AbsorbTracker, CombatTrail, LootHistory, MultiMeters, RangeMaster | call 8 · name-only 1 · def 1 · stub 18 · test 59 | consumed (5) |
| Options | `LabelFont` (instance) | PanelMaster `settings/PanelEditor.lua:274`; RangeMaster `settings/BandSetDialogs.lua:195` | call 3 · name-only 8 · def 4 · stub 23 · test 16 | thin (2) |
| Options | `MASTER_GROUP` (instance) | 17: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 21 · name-only 4 · stub 14 · test 64 | consumed (17) |
| Options | `MasterControls` (instance) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 16 · name-only 6 · def 1 · stub 30 · test 76 | consumed (16) |
| Options | `NavRail` (instance) | 4: AuraMaster, KickCD, MultiMeters, RangeMaster | call 4 · stub 29 · test 20 | consumed (4) |
| Options | `OpenOptionsPanel` (instance) | 16: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 33 · name-only 51 · stub 28 · test 357 | consumed (16) |
| Options | `PADDING_X` (instance) | PanelMaster `settings/Panel.lua:490` | call 2 · stub 2 · test 34 | thin (1) |
| Options | `PageBanner` (instance) | 7: AuraMaster, CombatTrail, KickCD, LootHistory, MultiMeters, QuickComms, RangeMaster | call 9 · name-only 1 · stub 20 · test 52 | consumed (7) |
| Options | `PageHeader` (instance) | 6: AbsorbTracker, CharacterLedger, KickCD, PanelMaster, QuickComms, RangeMaster | call 7 · stub 22 · test 22 | consumed (6) |
| Options | `PatchAlwaysShowScrollbar` (instance) | none | call 0 · stub 18 · test 25 | zero — kept, documented |
| Options | `PositionBlock` (instance) | AbsorbTracker `settings/Appearance.lua:221`; CombatTrail `settings/Hud.lua:285`; QuickComms `settings/Editors.lua:216` | call 4 · def 1 · stub 21 · test 18 | consumed (3) |
| Options | `ROW_VSPACER` (instance) | 7: AuraMaster, BankLedger, DropWatcher, LootHistory, PrettyChat, QuickComms, WhatGroup | call 24 · name-only 8 · stub 8 · test 86 | consumed (7) |
| Options | `RefreshAllPanels` (instance) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, RangeMaster, TradeCraft | call 32 · name-only 14 · def 1 · stub 20 · test 166 | consumed (13) |
| Options | `RefreshPanel` (instance) | 16: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, PanelMaster, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, WhatGroup | call 52 · name-only 8 · stub 15 · test 64 | consumed (16) |
| Options | `RefreshScalars` (instance) | 17: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PremadeGroupsFilterExtension, PrettyChat, QuickComms, TradeCraft, WhatGroup | call 39 · name-only 4 · def 1 · stub 18 · test 98 | consumed (17) |
| Options | `RegisterOptionsPage` (instance) | all 21 | call 38 · name-only 54 · def 3 · stub 25 · test 35 | consumed (21) |
| Options | `RenderField` (instance) | 6: DropWatcher, LootHistory, PanelMaster, PremadeGroupsFilterExtension, PrettyChat, QuickComms | call 15 · def 1 · stub 20 · test 38 | consumed (6) |
| Options | `RenderGrid` (instance) | 8: AuraMaster, ConsumableMaster, DropWatcher, KickCD, MultiMeters, QuickComms, RangeMaster, TradeCraft | call 37 · stub 20 · test 22 | consumed (8) |
| Options | `RenderRows` (instance) | 7: AuraMaster, CombatTrail, KickCD, LootHistory, MultiMeters, QuickComms, RangeMaster | call 37 · name-only 1 · stub 20 · test 59 | consumed (7) |
| Options | `RenderSchema` (instance) | none | call 0 · stub 23 · test 25 | zero — kept, documented |
| Options | `RenderTabbedSchema` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 36 · name-only 2 · stub 38 · test 98 | consumed (20) |
| Options | `ResetAllTooltip` (instance) | 12: BankLedger, CharacterLedger, DropWatcher, ItemSearch, LibKa0sSkinTester, LootHistory, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 12 · stub 30 · test 25 | consumed (12) |
| Options | `ResolveId` (instance) | AuraMaster `settings/GeneralSpells.lua:720`; CombatTrail `modules/LaneIgnore.lua:89` | call 5 · name-only 1 · stub 24 · test 9 | thin (2) |
| Options | `RestoreAllDefaults` (instance) | 17: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 32 · name-only 7 · def 4 · stub 23 · test 217 | consumed (17) |
| Options | `RestoreDefaults` (instance) | 14: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 27 · name-only 5 · def 4 · stub 14 · test 198 | consumed (14) |
| Options | `SECTION_HEADING_H` (instance) | PanelMaster `settings/Panel.lua:57` | call 1 · name-only 1 · stub 7 · test 34 | thin (1) |
| Options | `Section` (instance) | 10: AuraMaster, CharacterLedger, ConsumableMaster, DropWatcher, LootHistory, MultiMeters, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft | call 37 · name-only 10 · def 4 · stub 20 · test 138 | consumed (10) |
| Options | `SelectTab` (instance) | 5: AuraMaster, CombatTrail, KickCD, MultiMeters, RangeMaster | call 6 · name-only 16 · def 9 · stub 29 · test 374 | consumed (5) |
| Options | `SessionCheckbox` (instance) | CombatTrail `settings/History.lua:359`; ConsumableMaster `settings/Panel.lua:704` | call 2 · stub 20 · test 21 | thin (2) |
| Options | `SetChromeHeight` (instance) | none | call 0 · stub 22 · test 3 | zero — kept, documented |
| Options | `SetRenderer` (instance) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 62 · name-only 6 · def 2 · stub 22 · test 47 | consumed (20) |
| Options | `SideTabs` (instance) | LootHistory `settings/PanelToastLayout.lua:1140`; RangeMaster `settings/BandSets.lua:490` | call 2 · stub 29 | thin (2) |
| Options | `SkinNotice` (instance) | AbsorbTracker `core/SkinSetup.lua:373`; RangeMaster `core/SkinSetup.lua:325` | call 6 · name-only 6 · def 1 · stub 23 · test 18 | thin (2) |
| Options | `SkinNoticeArm` (instance) | 9: AuraMaster, BankLedger, CombatTrail, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat | call 18 · name-only 8 · stub 10 · test 65 | consumed (9) |
| Options | `SkinPicker` (instance) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 30 · name-only 12 · def 1 · stub 33 · test 185 | consumed (15) |
| Options | `SkinVerb` (instance) | 15: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PrettyChat, RangeMaster, TradeCraft | call 24 · name-only 9 · def 1 · stub 29 · test 168 | consumed (15) |
| Options | `StrataTooltip` (instance) | 6: AuraMaster, CharacterLedger, CombatTrail, PanelMaster, PartyFrameEnhanced, RangeMaster | call 7 · name-only 3 · stub 29 · test 25 | consumed (6) |
| Options | `SubTabStrip` (instance) | BankLedger `settings/Panel.lua:484`; DropWatcher `settings/ListEditors.lua:116`; LootHistory `settings/Panel.lua:510` | call 3 · stub 14 · test 13 | consumed (3) |
| Options | `TAB_H` (instance) | none | call 0 · name-only 11 · stub 6 · test 39 | zero — kept, documented |
| Options | `TabStrip` (instance) | 5: KickCD, LootHistory, MultiMeters, PanelMaster, PrettyChat | call 8 · name-only 3 · stub 25 · test 76 | consumed (5) |
| Options | `TextRow` (instance) | 14: AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft | call 125 · stub 10 · test 56 | consumed (14) |
| Options | `UnnamedCandidates` (instance) | none | call 0 · stub 23 · test 2 | zero — kept, documented |
| Options | `VISIBILITY_SORT` (instance) | none | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `VISIBILITY_VALUES` (instance) | none | call 0 · stub 4 · test 18 | zero — deliberate host copy |
| Options | `addonName` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `afterRestoreAll` (descriptor) | none | call 0 | zero — kept, documented |
| Options | `allRows` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Options | `applyDefault` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Options | `buildMain` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `bulkBegin` (descriptor) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 19 | consumed (19) |
| Options | `bulkEnd` (descriptor) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 19 | consumed (19) |
| Options | `colorDecode` (descriptor) | 13: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Options | `colorEncode` (descriptor) | 13: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, ItemSearch, KickCD, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Options | `debug` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `get` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `getLSM` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `mainPanelName` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `onAceGUI` (descriptor) | 13: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, RangeMaster, TradeCraft | call 13 | consumed (13) |
| Options | `parentTitle` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `print` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `resetProfile` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `rowsForPage` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `scheduleTimer` (descriptor) | 17: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, DropWatcher, ItemSearch, KickCD, LootHistory, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft | call 17 | consumed (17) |
| Options | `set` (descriptor) | all 21 | call 21 | consumed (21) |
| Options | `skipRestoreAll` (descriptor) | 20: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, PremadeGroupsFilterExtension, PrettyChat, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 20 | consumed (20) |
| Options | `sliderCommit` (descriptor) | ConsumableMaster `settings/OptionsSetup.lua:232` | call 1 | thin (1) |
| Options | `validate` (descriptor) | 19: AbsorbTracker, AuraMaster, BankLedger, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, MultiMeters, OutfitterReborn, PanelMaster, PartyFrameEnhanced, PremadeGroupsFilterExtension, QuickComms, RangeMaster, TradeCraft, WhatGroup | call 19 | consumed (19) |
| IconBrowser | `lib.BUILTIN_TABS` | none | call 0 · test 3 | zero — kept, documented |
| IconBrowser | `lib.ColorFrom` | QuickComms `modules/Library.lua:305` | call 1 · def 2 · test 2 | thin (1) |
| IconBrowser | `lib.FALLBACK_ICON` | none | call 0 · name-only 5 · test 6 | zero — kept, documented |
| IconBrowser | `lib.GLYPH_LABELS` | none | call 0 · test 2 | zero — kept, documented |
| IconBrowser | `lib.IsGlyph` | LootHistory `modules/HoldingsTip.lua:166`; OutfitterReborn `modules/IconBrowserSetup.lua:58`; QuickComms `modules/Library.lua:270` | call 5 · name-only 14 · def 4 · test 22 | consumed (3) |
| IconBrowser | `lib.Lease` | LootHistory `settings/PanelTooltip.lua:232`; OutfitterReborn `modules/IconBrowserSetup.lua:176`; QuickComms `settings/IconBrowser.lua:64` | call 5 · name-only 4 · def 3 · test 20 | consumed (3) |
| IconBrowser | `lib.MacroIcons` | none | call 0 · test 4 | zero — kept, documented |
| IconBrowser | `lib.New` | LootHistory `settings/PanelTooltip.lua:412` | call 1 · name-only 301 · def 49 · stub 33 · test 1240 | thin (1) |
| IconBrowser | `lib.Resolve` | none | call 0 · name-only 129 · def 22 · stub 21 · test 409 | zero — kept, documented |
| IconBrowser | `lib.SKIN_TOKENS` | none | call 0 · name-only 34 · stub 20 · test 61 | zero — kept, documented |
| IconBrowser | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| IconBrowser | `lib.Sources` | none | call 0 · name-only 9 · def 2 · test 68 | zero — kept, documented |
| IconBrowser | `lib.Tint` | LootHistory `modules/HoldingsTip.lua:168`; OutfitterReborn `modules/IconBrowserSetup.lua:85`; QuickComms `modules/Library.lua:298` | call 3 · name-only 3 · def 4 · test 10 | consumed (3) |
| IconBrowser | `lib.ValidColor` | LootHistory `modules/HoldingsTip.lua:168`; OutfitterReborn `modules/IconBrowserSetup.lua:68`; QuickComms `modules/Library.lua:288` | call 4 · name-only 2 · def 1 · test 6 | consumed (3) |
| IconBrowser | `lib.ValidFileId` | OutfitterReborn `modules/IconBrowserSetup.lua:77` | call 1 · name-only 2 · def 1 · test 8 | thin (1) |
| IconBrowser | `lib.WOWHEAD_ICONS` | none | call 0 · test 2 | zero — kept, documented |
| IconBrowser | `Browser` (instance) | LootHistory `settings/PanelTooltip.lua:245`; OutfitterReborn `modules/IconBrowserSetup.lua:205`; QuickComms `settings/IconBrowser.lua:82` | call 1 · name-only 160 · def 3 · stub 9 · test 765 | consumed (3, read by hand) |
| IconBrowser | `Built` (instance) | none | call 0 · name-only 1 · def 1 · test 57 | zero — kept, documented |
| IconBrowser | `Cancel` (instance) | LootHistory `settings/PanelTooltip.lua:285`; OutfitterReborn `modules/IconBrowserSetup.lua:248`; QuickComms `settings/IconBrowser.lua:99` | call 3 · name-only 160 · def 14 · stub 10 · test 177 | consumed (3, read by hand) |
| IconBrowser | `Choose` (instance) | QuickComms `settings/IconBrowser.lua:98` | call 0 · test 118 | thin (1, read by hand) |
| IconBrowser | `IsOpen` (instance) | OutfitterReborn `modules/IconBrowserSetup.lua:251`; QuickComms `settings/IconBrowser.lua:100` | call 1 · name-only 12 · def 9 · test 183 | thin (2, read by hand) |
| IconBrowser | `IsStoodDown` (instance) | LootHistory `settings/PanelTooltip.lua:413` | call 1 · name-only 432 · def 20 · stub 2 · test 303 | thin (1) |
| IconBrowser | `LinkWindow` (instance) | QuickComms `settings/IconBrowser.lua:110` | call 0 · test 3 | thin (1, read by hand) |
| IconBrowser | `Open` (instance) | LootHistory `settings/PanelToastElement.lua:345`; OutfitterReborn `modules/IconBrowserSetup.lua:194`; QuickComms `settings/IconBrowser.lua:97` | call 1 · name-only 97 · def 32 · stub 5 · test 994 | consumed (3, read by hand) |
| IconBrowser | `ProfileChanged` (instance) | QuickComms `settings/IconBrowser.lua:127` | call 1 | thin (1) |
| IconBrowser | `Revalidate` (instance) | QuickComms `settings/IconBrowser.lua:126` | call 1 · test 1 | thin (1) |
| IconBrowser | `ScrollTo` (instance) | QuickComms `settings/IconBrowser.lua:107` | call 0 · name-only 5 · def 3 · test 8 | thin (1, read by hand) |
| IconBrowser | `Select` (instance) | QuickComms `settings/IconBrowser.lua:101` | call 0 · name-only 31 · def 8 · test 161 | thin (1, read by hand) |
| IconBrowser | `SetColor` (instance) | QuickComms `settings/IconBrowser.lua:106` | call 0 · name-only 8 · def 4 · test 9 | thin (1, read by hand) |
| IconBrowser | `SetFilter` (instance) | LootHistory `settings/PanelTooltip.lua:327`; QuickComms `settings/IconBrowser.lua:103` | call 0 · name-only 14 · def 8 · test 108 | thin (2, read by hand) |
| IconBrowser | `SetGlyphSet` (instance) | QuickComms `settings/IconBrowser.lua:104` | call 0 | thin (1, read by hand) |
| IconBrowser | `SetSearch` (instance) | QuickComms `settings/IconBrowser.lua:105` | call 0 · test 4 | thin (1, read by hand) |
| IconBrowser | `SetTab` (instance) | LootHistory `settings/PanelTooltip.lua:326`; QuickComms `settings/IconBrowser.lua:102` | call 0 · name-only 6 · def 1 · test 19 | thin (2, read by hand) |
| IconBrowser | `StandDown` (instance) | LootHistory `settings/PanelTooltip.lua:294`; OutfitterReborn `modules/IconBrowserSetup.lua:256` | call 1 · name-only 61 · def 44 · stub 32 · test 125 | thin (2, read by hand) |
| IconBrowser | `StandUp` (instance) | LootHistory `settings/PanelTooltip.lua:300`; OutfitterReborn `modules/IconBrowserSetup.lua:260` | call 1 · name-only 48 · def 29 · stub 34 · test 96 | thin (2, read by hand) |
| IconBrowser | `State` (instance) | LootHistory `settings/PanelTooltip.lua:324`; QuickComms `settings/IconBrowser.lua:108` | call 0 · name-only 896 · def 10 · stub 49 · test 2895 | thin (2, read by hand) |
| IconBrowser | `Widgets` (instance) | QuickComms `settings/IconBrowser.lua:109` | call 0 · name-only 59 · test 628 | thin (1, read by hand) |
| IconBrowser | `L` (descriptor) | QuickComms `settings/IconBrowser.lua:66` | call 1 | thin (1) |
| IconBrowser | `copyWindow` (descriptor) | LootHistory `settings/PanelTooltip.lua:237`; QuickComms `settings/IconBrowser.lua:73` | call 2 | thin (2) |
| IconBrowser | `db` (descriptor) | LootHistory `settings/PanelTooltip.lua:234` | call 1 | thin (1) |
| IconBrowser | `fileIdOnly` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `header` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `height` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `helpers` (descriptor) | LootHistory `settings/PanelTooltip.lua:235`; OutfitterReborn `modules/IconBrowserSetup.lua:163`; QuickComms `settings/IconBrowser.lua:68` | call 2 | consumed (3, read by hand) |
| IconBrowser | `hide` (descriptor) | OutfitterReborn `modules/IconBrowserSetup.lua:167` | call 0 | thin (1, read by hand) |
| IconBrowser | `inCombat` (descriptor) | OutfitterReborn `modules/IconBrowserSetup.lua:169`; QuickComms `settings/IconBrowser.lua:71` | call 1 | thin (2, read by hand) |
| IconBrowser | `layers` (descriptor) | LootHistory `settings/PanelTooltip.lua:238`; OutfitterReborn `modules/IconBrowserSetup.lua:164`; QuickComms `settings/IconBrowser.lua:69` | call 2 | consumed (3, read by hand) |
| IconBrowser | `name` (descriptor) | QuickComms `settings/IconBrowser.lua:66` | call 1 | thin (1) |
| IconBrowser | `onClose` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `owner` (descriptor) | LootHistory `settings/PanelTooltip.lua:234`; OutfitterReborn `modules/IconBrowserSetup.lua:162`; QuickComms `settings/IconBrowser.lua:66` | call 2 | consumed (3, read by hand) |
| IconBrowser | `pageName` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `print` (descriptor) | LootHistory `settings/PanelTooltip.lua:236`; OutfitterReborn `modules/IconBrowserSetup.lua:168`; QuickComms `settings/IconBrowser.lua:70` | call 2 | consumed (3, read by hand) |
| IconBrowser | `releasePicker` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `schedule` (descriptor) | LootHistory `settings/PanelTooltip.lua:237`; QuickComms `settings/IconBrowser.lua:72` | call 2 | thin (2) |
| IconBrowser | `settingsFrame` (descriptor) | OutfitterReborn `modules/IconBrowserSetup.lua:170` | call 0 | thin (1, read by hand) |
| IconBrowser | `tabs` (descriptor) | OutfitterReborn `modules/IconBrowserSetup.lua:165` | call 0 | thin (1, read by hand) |
| IconBrowser | `title` (descriptor) | LootHistory `settings/PanelTooltip.lua:234`; OutfitterReborn `modules/IconBrowserSetup.lua:162`; QuickComms `settings/IconBrowser.lua:66` | call 2 | consumed (3, read by hand) |
| IconBrowser | `trackPicker` (descriptor) | none | call 0 | zero — kept, documented |
| IconBrowser | `width` (descriptor) | none | call 0 | zero — kept, documented |
| Perf | `lib.DEFAULT_RING` | none | call 0 · test 2 | zero — kept, documented |
| Perf | `lib.EncodeJSON` | CharacterLedger `core/PerfSetup.lua:10` | call 1 · test 19 | thin (1) |
| Perf | `lib.New` | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 · name-only 286 · def 49 · stub 33 · test 1240 | consumed (16) |
| Perf | `lib.SCHEMA` | none | call 0 · name-only 1 · stub 1 · test 27 | zero — kept, documented |
| Perf | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Perf | `Announce` (instance) | none | call 0 · name-only 4 · def 1 · test 31 | zero — kept, documented |
| Perf | `BuildRecord` (instance) | none | call 0 · name-only 1 · def 1 · test 27 | zero — kept, documented |
| Perf | `Cancel` (instance) | none | call 0 · name-only 163 · def 14 · stub 10 · test 177 | zero — kept, documented |
| Perf | `Close` (instance) | none | call 0 · name-only 56 · def 19 · stub 4 · test 242 | zero — kept, documented |
| Perf | `Context` (instance) | none | call 0 · name-only 18 · def 6 · test 46 | zero — kept, documented |
| Perf | `ContextLines` (instance) | none | call 0 | zero — kept, documented |
| Perf | `EXPERIMENTS` (instance) | none | call 0 | zero — kept, documented |
| Perf | `EncodeJSON` (instance) | CharacterLedger `core/PerfSetup.lua:10` | call 1 · test 19 | thin (1) |
| Perf | `FormatReport` (instance) | none | call 0 · test 3 | zero — kept, documented |
| Perf | `HidePanel` (instance) | none | call 0 · name-only 18 · stub 1 · test 122 | zero — kept, documented |
| Perf | `IsPanelShown` (instance) | none | call 0 · name-only 18 · stub 1 · test 155 | zero — kept, documented |
| Perf | `LABELS` (instance) | none | call 0 · name-only 10 · test 37 | zero — kept, documented |
| Perf | `Log` (instance) | none | call 0 · name-only 30 · def 3 · test 125 | zero — kept, documented |
| Perf | `MarkReviewed` (instance) | none | call 0 · test 1 | zero — kept, documented |
| Perf | `Measure` (instance) | none | call 0 · name-only 8 · def 2 · test 40 | zero — kept, documented |
| Perf | `Note` (instance) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 141 · name-only 14 · def 6 · stub 17 · test 301 | consumed (16) |
| Perf | `OnCommand` (instance) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 18 · def 3 · stub 19 · test 45 | consumed (16) |
| Perf | `Open` (instance) | none | call 0 · name-only 98 · def 32 · stub 5 · test 994 | zero — kept, documented |
| Perf | `PanelIsActionable` (instance) | none | call 0 | zero — kept, documented |
| Perf | `PanelStateOf` (instance) | none | call 0 · test 2 | zero — kept, documented |
| Perf | `Progress` (instance) | none | call 0 · name-only 8 · def 1 · test 93 | zero — kept, documented |
| Perf | `RefreshPanel` (instance) | none | call 0 · name-only 60 · stub 15 · test 64 | zero — kept, documented |
| Perf | `Reset` (instance) | none | call 0 · name-only 11 · def 16 · stub 18 · test 755 | zero — kept, documented |
| Perf | `Resume` (instance) | none | call 0 · name-only 30 · def 58 · test 342 | zero — kept, documented |
| Perf | `SCHEMA` (instance) | none | call 0 · name-only 1 · stub 1 · test 27 | zero — kept, documented |
| Perf | `STEPS` (instance) | none | call 0 · name-only 2 · test 22 | zero — kept, documented |
| Perf | `Save` (instance) | none | call 0 · name-only 8 · def 7 · test 245 | zero — kept, documented |
| Perf | `ShowPanel` (instance) | none | call 0 · name-only 11 · test 101 | zero — kept, documented |
| Perf | `Start` (instance) | none | call 0 · name-only 30 · def 23 · test 565 | zero — kept, documented |
| Perf | `StatusLines` (instance) | none | call 0 · test 1 | zero — kept, documented |
| Perf | `Stop` (instance) | none | call 0 · name-only 88 · def 17 · stub 1 · test 387 | zero — kept, documented |
| Perf | `Suspend` (instance) | none | call 0 · name-only 16 · def 64 · test 250 | zero — kept, documented |
| Perf | `TogglePanel` (instance) | none | call 0 · name-only 6 · test 1 | zero — kept, documented |
| Perf | `Usage` (instance) | none | call 0 · name-only 29 · def 1 · test 192 | zero — kept, documented |
| Perf | `armed` (instance) | ConsumableMaster `core/Diagnostics.lua:137` | call 1 · name-only 7 · def 2 · stub 6 · test 964 | thin (1) |
| Perf | `context` (instance) | none | call 0 · name-only 3 · def 4 · test 276 | zero — kept, documented |
| Perf | `descriptor` (instance) | none | call 0 · def 1 · stub 12 · test 1064 | zero — kept, documented |
| Perf | `label` (instance) | ConsumableMaster `core/Diagnostics.lua:137` | call 1 · name-only 841 · def 11 · stub 54 · test 6119 | thin (1) |
| Perf | `name` (instance) | none | call 0 · name-only 1367 · def 10 · stub 336 · test 16551 | zero — kept, documented |
| Perf | `on` (instance) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 144 · name-only 55 · def 11 · stub 500 · test 20334 | consumed (16) |
| Perf | `recording` (instance) | ConsumableMaster `core/Diagnostics.lua:137` | call 1 · name-only 3 · stub 3 · test 255 | thin (1) |
| Perf | `ringMax` (instance) | none | call 0 | zero — kept, documented |
| Perf | `run` (instance) | ConsumableMaster `core/Diagnostics.lua:137` | call 1 · name-only 38 · def 72 · stub 30 · test 3124 | thin (1) |
| Perf | `slash` (instance) | none | call 0 · name-only 3 · stub 121 · test 2103 | zero — kept, documented |
| Perf | `title` (instance) | none | call 0 · name-only 507 · def 11 · stub 39 · test 2636 | zero — kept, documented |
| Perf | `L` (descriptor) | TradeCraft `core/PerfSetup.lua:59` | call 1 | thin (1) |
| Perf | `addonName` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `buckets` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `decorate` (descriptor) | none | call 0 | zero — kept, documented |
| Perf | `lifecycle` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `log` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `name` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `onChange` (descriptor) | ItemSearch `core/PerfSetup.lua:50` | call 1 | thin (1) |
| Perf | `onSettings` (descriptor) | none | call 0 | zero — kept, documented |
| Perf | `print` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `ring` (descriptor) | none | call 0 | zero — kept, documented |
| Perf | `showLog` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `slash` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `sv` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `title` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Perf | `version` (descriptor) | 16: AbsorbTracker, AuraMaster, CharacterLedger, CombatTrail, ConsumableMaster, DropWatcher, ItemSearch, KickCD, LibKa0sSkinTester, LootHistory, MultiMeters, OutfitterReborn, PartyFrameEnhanced, QuickComms, RangeMaster, TradeCraft | call 16 | consumed (16) |
| Sim | `lib.CROWD_MAX` | BankLedger `core/SimSetup.lua:175`; DropWatcher `modules/SimRoster.lua:54`; LootHistory `core/SimSeam.lua:145` | call 4 · test 7 | consumed (3) |
| Sim | `lib.Cover` | DropWatcher `core/VerdictSetup.lua:200` | call 1 · stub 20 · test 4 | thin (1) |
| Sim | `lib.New` | 9: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 10 · name-only 292 · def 49 · stub 33 · test 1240 | consumed (9) |
| Sim | `lib.NewSeam` | 9: AbsorbTracker, BankLedger, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 9 · test 8 | consumed (9) |
| Sim | `lib.SAMPLE` | none | call 0 · name-only 7 · test 16 | zero — kept, documented |
| Sim | `lib.STRINGS` | none | call 0 · name-only 1 · stub 5 · test 196 | zero — kept, documented |
| Sim | `lib.Sample` | 8: BankLedger, CharacterLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, WhatGroup | call 10 · name-only 5 · def 5 · test 263 | consumed (8) |
| Sim | `lib.SampleCrowd` | 6: BankLedger, CombatTrail, DropWatcher, LootHistory, MultiMeters, QuickComms | call 16 · name-only 1 · def 1 · test 64 | consumed (6) |
| Sim | `AddListener` (instance) | 8: AbsorbTracker, BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 14 · name-only 5 · test 6 | consumed (8) |
| Sim | `After` (instance) | 4: BankLedger, DropWatcher, KickCD, MultiMeters | call 12 · name-only 50 · def 8 · stub 1 · test 298 | consumed (4) |
| Sim | `DeliverForCleanup` (instance) | DropWatcher `modules/SimEvents.lua:806`; KickCD `modules/Sim.lua:513` | call 5 · def 6 · test 2 | thin (2) |
| Sim | `Fire` (instance) | 5: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 36 · name-only 15 · def 7 · test 191 | consumed (5) |
| Sim | `HidePanel` (instance) | 7: AbsorbTracker, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 12 · name-only 6 · stub 1 · test 122 | consumed (7, read by hand) |
| Sim | `IsActive` (instance) | 8: AbsorbTracker, BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 83 · name-only 47 · def 12 · stub 1 · test 433 | consumed (8) |
| Sim | `IsDelivering` (instance) | 5: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 8 · name-only 4 · test 14 | consumed (5) |
| Sim | `IsPanelShown` (instance) | 6: AbsorbTracker, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 12 · name-only 6 · stub 1 · test 155 | consumed (6, read by hand) |
| Sim | `Keys` (instance) | 4: BankLedger, CharacterLedger, LootHistory, MultiMeters | call 3 · name-only 3 · def 9 · test 60 | consumed (4, read by hand) |
| Sim | `Live` (instance) | 5: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 16 · name-only 36 · def 15 · test 86 | consumed (5) |
| Sim | `OnStop` (instance) | 8: AbsorbTracker, BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 18 · name-only 5 · test 7 | consumed (8) |
| Sim | `OnStopGuarded` (instance) | BankLedger `core/SimSetup.lua:93`; DropWatcher `modules/Sim.lua:325`; MultiMeters `core/SimSetup.lua:127` | call 4 · name-only 4 · test 1 | consumed (3) |
| Sim | `PanelRows` (instance) | none | call 0 · name-only 2 · def 6 · test 47 | zero — kept, documented |
| Sim | `Pause` (instance) | none | call 2 · name-only 6 · def 4 · test 43 | zero — kept, documented (read by hand) |
| Sim | `RefreshPanel` (instance) | none | call 2 · name-only 58 · stub 15 · test 64 | zero — kept, documented (read by hand) |
| Sim | `ResetPanelPosition` (instance) | DropWatcher `modules/Window.lua:844` | call 3 · name-only 4 · test 5 | thin (1, read by hand) |
| Sim | `Restart` (instance) | none | call 2 · name-only 4 · test 31 | zero — kept, documented (read by hand) |
| Sim | `Resume` (instance) | none | call 2 · name-only 28 · def 58 · test 342 | zero — kept, documented (read by hand) |
| Sim | `Run` (instance) | RangeMaster `modules/Sim.lua:156` | call 3 · name-only 30 · def 10 · stub 6 · test 579 | thin (1, read by hand) |
| Sim | `RunVerb` (instance) | 8: AbsorbTracker, BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 26 · name-only 26 · def 14 · stub 3 · test 103 | consumed (8) |
| Sim | `Session` (instance) | 5: BankLedger, CharacterLedger, DropWatcher, KickCD, MultiMeters | call 34 · name-only 10 · def 9 · test 110 | consumed (5) |
| Sim | `SetProvider` (instance) | 6: BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 9 · def 7 · test 20 | consumed (6) |
| Sim | `ShowPanel` (instance) | 5: BankLedger, DropWatcher, LootHistory, MultiMeters, RangeMaster | call 5 · name-only 6 · test 101 | consumed (5) |
| Sim | `Start` (instance) | DropWatcher `modules/SimScenario.lua:256`; RangeMaster `modules/Sim.lua:155` | call 2 · name-only 28 · def 23 · test 565 | thin (2) |
| Sim | `Status` (instance) | 6: BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 14 · name-only 16 · def 18 · test 221 | consumed (6) |
| Sim | `Step` (instance) | none | call 0 · name-only 5 · def 7 · test 179 | zero — kept, documented |
| Sim | `Steps` (instance) | BankLedger `modules/Sim.lua:200`; DropWatcher `modules/Diagnostics.lua:450`; LootHistory `modules/Sim.lua:351` | call 9 · def 7 · stub 1 · test 33 | consumed (3) |
| Sim | `Stop` (instance) | 8: AbsorbTracker, BankLedger, CharacterLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 25 · name-only 63 · def 17 · stub 1 · test 387 | consumed (8) |
| Sim | `TogglePanel` (instance) | none | call 2 · name-only 4 · test 1 | zero — kept, documented (read by hand) |
| Sim | `Unwrapped` (instance) | CharacterLedger `modules/Diagnostics.lua:190`; MultiMeters `core/Diagnostics_Runtime.lua:412` | call 2 · def 7 · test 31 | thin (2) |
| Sim | `L` (descriptor) | 5: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 5 | consumed (5) |
| Sim | `addonName` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `check` (descriptor) | 5: BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters | call 0 | consumed (5, read by hand) |
| Sim | `close` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `debug` (descriptor) | 7: AbsorbTracker, BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 7 | consumed (7) |
| Sim | `deliver` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `footer` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `gate` (descriptor) | 4: BankLedger, CombatTrail, LootHistory, MultiMeters | call 4 | consumed (4) |
| Sim | `isStoodDown` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `name` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `onClick` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `panel` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `play` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `prepare` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `print` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `refusal` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `rows` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `scenarios` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `seam` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `slash` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `statusLine` (descriptor) | DropWatcher `modules/Sim.lua:306`; MultiMeters `modules/Sim.lua:357` | call 2 | thin (2) |
| Sim | `stepDelay` (descriptor) | 8: AbsorbTracker, BankLedger, CombatTrail, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 8 | consumed (8) |
| Sim | `stopText` (descriptor) | 7: AbsorbTracker, BankLedger, DropWatcher, KickCD, LootHistory, MultiMeters, RangeMaster | call 7 | consumed (7) |
| Sim | `title` (descriptor) | 4: BankLedger, DropWatcher, LootHistory, MultiMeters | call 0 | consumed (4, read by hand) |
| Sim | `tooltip` (descriptor) | none | call 0 | zero — kept, documented |
| Sim | `usage` (descriptor) | CombatTrail `modules/Sim.lua:338`; DropWatcher `modules/Sim.lua:305`; LootHistory `modules/Sim.lua:402` | call 3 | consumed (3) |
| Sim | `verbs` (descriptor) | DropWatcher `modules/Sim.lua:303`; LootHistory `modules/Sim.lua:400` | call 2 | thin (2) |
| Sim | `why` (descriptor) | DropWatcher `modules/Sim.lua:304`; LootHistory `modules/Sim.lua:401` | call 2 | thin (2) |

## Re-running it

From this repo's root, against a scratch GIT root that holds a `git archive` of every roster addon at the branch being
measured, each with `git init` and `git add -A` so `ls-files` answers, and `WowAddonStandards/standards/ADDONS.md` from
the standard:

```sh
mkdir -p <scratch>/WowAddonStandards/standards
git -C ../WowAddonStandards show master:standards/ADDONS.md > <scratch>/WowAddonStandards/standards/ADDONS.md
for a in $(sed -n '/^## In-scope addons/,/^## /s#^|[^|]*| `\.\./\.\./\([A-Za-z0-9_]*\)/`.*#\1#p' <scratch>/WowAddonStandards/standards/ADDONS.md); do
    mkdir -p <scratch>/$a && git -C ../$a archive <branch> | tar -x -C <scratch>/$a
    git -C <scratch>/$a init -q && git -C <scratch>/$a add -A
done
KA0S_KIT_TIMEOUT_S=3600 /home/tushar/.claude/dev-copilot/bin/ka0s-bounded \
  lua <copy of census.lua> <scratch> <output folder>
```

At v1.129.0 the tool was the copy in
`../Ka0sAddonsCommonTasks/docs/2026-12-08-COLLECTION_SWEEP/plan-data/census-v1.129.0/`, `<branch>` was
`feat/2026-12-08-collection-sweep` and the output was a folder of its own, with the v1.109.0 `verdicts.tsv` and
`issues.tsv` copied beside it (`SkillMaster` renamed `CharacterLedger`). The scan took about 27 minutes under the
bounded runner, past its default 900-second limit, hence the raised `KA0S_KIT_TIMEOUT_S`. At v1.109.0 the v1.83.0 copy
ran the same way against each addon's `master`, in eight minutes. Copy the tool out of a frozen bundle before changing
it, and write a run's output to a folder of its own, never into a frozen bundle. Render from inside the output folder
with `lua census-render.lua table|zero|doclines . <stamp> <roster size>`; the renderer reads `hits.tsv`, so a kept run
whose hits are stored gzipped (`hits.tsv.gz`, v1.129.0) is unpacked into a scratch copy first.

Then read every export whose verdict moved, every new export, every thin or zero row of a new major or a new export
(not only the UNREAD ones: a host that hands a reader on or holds an instance in a field hides behind one scanned host
as well as behind none), and every call hit that sits in a host's degradation stub,
and update `verdicts.tsv` and this page together. A carried `hand_hosts` list is re-checked against the new snapshots:
a site still counts when its line names the export. The tool classifies hits, but only reading the code settles a
verdict.
