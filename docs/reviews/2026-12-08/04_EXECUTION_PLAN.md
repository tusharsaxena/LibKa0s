# Execution plan — 2026-12-08 review of LibKa0s v1.128.0

The findings and changes are `01_FINDINGS.md` F-001 … F-011 and `02_PROPOSED_CHANGES.md` C-01 … C-11.
Work lands on a feature branch (`feat/<YYYY-MM-DD>-review-fixes`), per `versioning-git`, and merges on
the owner's go-ahead.

## Milestones

### M1 — Records and process (no release)

Done when C-01, C-02's suite half, C-03, C-04 and C-06 are committed, the green gate is clean on both
clients, and `docs/test-cases.md` matches a fresh `--list`.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| M1-T1 | docs-author | F-001 / C-01 | `docs/adoption-declines.md` (new), `docs/adoption-prompt.md`, `docs/adoption-report.md`, `CLAUDE.md` (Documentation map row), `tests/test_prose.lua` |
| M1-T2 | test-refactorer | F-002 / C-02 (suites) | `tests/test_media.lua`, `tests/test_media_fonts.lua` (new), `tests/test_feed_style.lua`, `tests/test_feed_style_43.lua` (new), `tests/fixture_feed_style.lua` (new, if needed), `tests/run.lua`, `docs/test-cases.md` |
| M1-T3 | docs-author | F-002 / C-02 (dispositions), F-003 / C-03 | `CLAUDE.md` (census section and `FX-LK-SIZE` row), `docs/automated-tests/RESULTS.md` (Disposition cells only) |
| M1-T4 | docs-author | F-004 / C-04 | `README.md` |
| M1-T5 | census-runner | F-005 / C-06 | `docs/api/CONSUMERS.md` |

### Checkpoint A — owner ruling on the three payload band files

Before M2: the owner rules on `Skin.lua`, `IconBrowser.lua` and `ForeverDB.lua` (peel on the named seam,
or re-rule with a dated trigger), and reviews the seeded rows of `docs/adoption-declines.md`. M1-T3
writes the rulings.

### M2 — Library release (one minor per touched file, one re-vendor)

Done when C-05, C-07, C-08, C-09 and C-11 (only the files this release already touches) are committed
with their minors, API documents and manifests regenerated (`lua tools/gen-api-members.lua`), the
CHANGELOG entry written, `docs/releasing.md`'s numbered order run through step 7 (the standards pointer
included), and the release run recorded (`/dev-copilot:bump-version`) with lint and tests at `pass` and
CCN warnings at 0.

| Task | Owner role | Implements | Files |
|---|---|---|---|
| M2-T1 | lua-fixer | F-006 / C-05 | `LibKa0s/Recipes.lua`, `tests/test_recipes.lua`, `docs/api/Recipes/` |
| M2-T2 | lua-fixer | F-007 / C-07 | `LibKa0s/ForeverDB.lua`, `tests/test_foreverdb.lua`, `docs/api/ForeverDB/` |
| M2-T3 | lua-fixer | F-010 / C-08 | `LibKa0s/FeedRow.lua`, `tests/test_feed_style.lua` or its M1-T2 split, `docs/api/Feed/` |
| M2-T4 | test-author | F-009 / C-09 | `tests/test_feed_alloc.lua` (new), `tests/run.lua`, `docs/test-cases.md` |
| M2-T5 | lua-fixer | F-011 / C-11 (opportunistic) | `LibKa0s/Toast.lua`, `LibKa0s/Core.lua`, `LibKa0s/WidgetsDragHandle.lua` (only those already bumped this release), their tests |
| M2-T6 | release-captain | the release | `CHANGELOG.md`, `README.md` version lines, `docs/releasing.md` Consumers row, `docs/api/*/members-*.json`, `docs/automated-tests/` (runner-written) |

C-10 is a note in the Feed API document, written by M2-T3 in the same Feed document change.

### M3 — Consumer re-vendor (cross-repo handoff)

Done when every consumer has a re-vendor commit to the new tag, made in its own repo with
`/dev-copilot:wow-revendor-libka0s` (one commit per consumer), and the cross-addon pass shows one
provenance tag and a single class 2 line. This plan does not edit any consumer: the handoff is the new
tag plus this plan's M3 line in each consumer's sweep.

## Critical path and concurrency map

- **`CLAUDE.md`** is touched by M1-T1 (map row) and M1-T3 (census and row): **serialize**, T1 first.
- **`tests/run.lua` and `docs/test-cases.md`** are touched by M1-T2 and M2-T4: **serialize**, in
  milestone order.
- **`tests/test_feed_style.lua`** is touched by M1-T2 (split) and M2-T3 (new case): **serialize**,
  T2 first, so T3 adds its case to whichever file holds the glow cases after the split.
- **`docs/api/Feed/`** is touched by M2-T3 only (C-10's note rides along).
- **Parallelizable:** M1-T4 and M1-T5 with everything else. Within M2, M2-T1, M2-T2 and M2-T3 have
  disjoint payload files, so they run in parallel, but each bumps the version key and writes the
  CHANGELOG, so **M2-T6 merges them last**.
- **ForeverDB:** M2-T2 fires the census entry's "next ForeverDB minor" again, so it waits for
  Checkpoint A's ruling on `ForeverDB.lua`.

## Checkpoints

1. **After M1:** the green gate is clean on both clients, the inventory matches, and `wc -c CLAUDE.md`
   is under 40 KB.
2. **Checkpoint A** (above): the owner's rulings, and the owner's first look at the declines register.
3. **After M2, before the tag:** the release run's `manifest.json` shows all gating suites at `pass`
   and 0 CCN warnings, and `docs/releasing.md` step 7's pointer check prints matching versions.
4. **After M3:** the cross-addon pass has a single provenance tag, a single class 2 line and no
   class 3 output.

## Commit strategy

One commit per task. Suggested messages, in this repo's `<id>: <what>` style:

- `RV-01: adoption declines collated in docs/adoption-declines.md, not filed as issues (F-001)`
- `RV-02: peel test_media fonts and test_feed_style #43 cases on their named seams (F-002)`
- `RV-03: CLAUDE.md census to current state; fired triggers ruled; RESULTS dispositions current (F-002, F-003)`
- `RV-04: README standards pointer v2.127.0 (F-004)`
- `RV-05: consumer census re-stamped at v1.128.0 across 21 addons (F-005)`
- `RV-06: Recipes 2, an empty answer no host write can poison (F-006)`
- `RV-07: ForeverDB 6, the base load refused in combat, uncached (F-007)`
- `RV-08: FeedRow 8, the glow ring tiles without overlapping corners (F-010)`
- `RV-09: Feed allocation cases (F-009)`
- `RV-10: vX.Y.0 release record`

Every commit ends with the session's attribution lines.
