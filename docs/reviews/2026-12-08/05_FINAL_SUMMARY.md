# Final summary — 2026-12-08 review of LibKa0s v1.128.0

*Written as if every change in `02_PROPOSED_CHANGES.md` has landed and every check in
`03_SMOKE_TESTS.md` has passed. It is a template for the PR and the changelog, not a record of work
already done.*

## Headline

This cycle moves the collection's adoption declines out of scattered GitHub issues and into one page
the owner can review. It brings the library's own records back to the present: the band census, the
fired re-check triggers, the standards pointer and the consumer census. It also closes four small
library defects: a "read-only" empty list that was not, a combat policy that applied to one of
ForeverDB's two loads, a glow ring that drew its corners twice, and three number readers that compared
before asking whether a value was secret. Nothing a player could see was broken. What changes is that
the record says what is true, and that the declines can be read in one place.

## Counts

Critical fixed: 0, High fixed: 0, Medium fixed: 3, Low fixed: 7.

Deferred: **F-008** (Feed instance binding across shell minors). No consumer reaches it, so C-10
records the condition for building it (the first second `Feed:New` host) and builds nothing now.
**F-011** lands only in files that the release already bumps.

## Changes by theme

### T1 — Adoption declines collated, not filed (F-001; C-01)

- **What changed:** a new `docs/adoption-declines.md` holds every consumer's declines in one table with
  a *Reviewed* column. The adoption brief's step 12 and the adoption report's §5 now record and read
  declines there instead of in `state:will-not-do` issues.
- **Why it mattered:** the owner directed that declines be reviewable in one place. They were spread
  across closed issues in about ten repos.
- **Files:** `docs/adoption-declines.md`, `docs/adoption-prompt.md`, `docs/adoption-report.md`,
  `CLAUDE.md`, `tests/test_prose.lua`.

### T2 — The band register, current and readable (F-002, F-003; C-02, C-03)

- **What changed:** two suites peeled on their named seams. The three payload files with fired triggers
  carry dated owner rulings. `CLAUDE.md`'s census became one current line per band file, with the
  history left to the frozen bundles and git.
- **Why it mattered:** five triggers had fired with no ruling, and a 114 KB context file hid them.
- **Files:** `tests/test_media.lua`, `tests/test_media_fonts.lua`, `tests/test_feed_style.lua`,
  `tests/test_feed_style_43.lua`, `tests/run.lua`, `CLAUDE.md`, `docs/automated-tests/RESULTS.md`
  (Disposition cells), `docs/test-cases.md`.

### T3 — Contract and record fixes (F-004 … F-007, F-009 … F-011; C-04 … C-09, C-11)

- **What changed:** the README names v2.127.0, and the consumer census is re-stamped at v1.128.0 over
  21 addons. Recipes hands out an empty list that no host write can poison. ForeverDB refuses its base
  load in combat without caching the refusal. The Feed glow ring tiles without overlap. Feed's
  allocation claim has cases. The remaining number readers ask `issecretvalue` first.
- **Files:** `README.md`, `docs/api/CONSUMERS.md`, `LibKa0s/Recipes.lua`, `LibKa0s/ForeverDB.lua`,
  `LibKa0s/FeedRow.lua`, `LibKa0s/Toast.lua`, `LibKa0s/Core.lua`, `LibKa0s/WidgetsDragHandle.lua`
  (as bumped), `tests/test_recipes.lua`, `tests/test_foreverdb.lua`, `tests/test_feed_alloc.lua`, and
  the API documents and manifests of each touched major.

## API / behavior changes

- `LibKa0s-Recipes-1.0` minor 2: an empty `ByReagent`/`ByMade` answer is a fresh table (C-05 option 1),
  no longer one shared table.
- `LibKa0s-ForeverDB-1.0` minor 6: `Available()` may answer `false, "combat"`, which is not cached.
- `LibKa0s-Feed-1.0` FeedRow minor 8: the glow's side edges are inset by the thickness. No member
  changes.
- Toast, Core and WidgetsDragHandle (where bumped): a secret measurement reads as "no answer" rather
  than raising.

## Migration notes

None. There is no SavedVariables here, and no stored shape changes.

## Dependency changes

None.

## Performance impact

Omitted. No perf-tagged change claims a speed-up. C-09 adds evidence rather than an optimization, and
its figures are recorded by the case itself.

## Test movement

From 5997 cases (5993 passed, 4 skipped), the change adds Recipes +1 and Feed allocation +3; C-08's
glow case adds +1; the suite peels move cases without changing the total. `docs/test-cases.md` moves
in each change that moves the count. RESULTS.md's band table is expected to drop from 15 files to 13,
which the next release's run confirms rather than this note.

## Known follow-ups

- F-008: build the Feed `__Stale` re-run pattern when a second `Feed:New` host appears.
- F-011: the readers not already bumped land with their files' next release.
- The `Skin.lua`, `IconBrowser.lua` and `ForeverDB.lua` peels, if the owner rules "peel" at
  Checkpoint A, are releases of their own.
- The consumer re-vendor sweep (M3) runs in each consumer's repo.

## Verification evidence

The completed `docs/reviews/2026-12-08/03_SMOKE_TESTS.md` sign-off table, plus the commit range of the
feature branch that carries `RV-01` … `RV-10`.

## Suggested commit message / PR description

```
Review 2026-12-08: declines collated, records current, four small library fixes

- Adoption declines go to docs/adoption-declines.md, not GitHub issues (F-001)
- Fired band triggers ruled; two suites peeled; CLAUDE.md census current (F-002, F-003)
- README standards pointer v2.127.0; consumer census re-stamped v1.128.0 (F-004, F-005)
- Recipes 2: empty answers no host write can poison (F-006)
- ForeverDB 6: base load refused in combat, uncached (F-007)
- FeedRow 8: glow ring without doubled corners (F-010)
- Feed allocation cases (F-009); secret-safe readers by shape (F-011)

Deferred: F-008 (no consumer reaches it).
```
