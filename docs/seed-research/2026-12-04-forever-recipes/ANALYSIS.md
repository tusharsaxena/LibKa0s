# Analysis — LibKa0s-Recipes-1.0 recipe table, 2026-12-04 (WoW Forever)

The first LibKa0s run of the `forever-recipes` flavor (`docs/validate-seeds.md`, "The recipe table"), Task 0b
of the Ka0s TradeCraft plan. The table moved here from Ka0s Item Search, whose last bundle
(`docs/seed-research/2026-11-26-forever-recipes-gathering/`, 1.60.1.70938) stays there as the record of the
table before the move.

## What the build says

`wowf` 1.60.1.71139, the seven tables `SOURCES.md` lists. Eleven of the twelve classic skill lines are
present. Jewelcrafting 755 is absent, which the coverage gate allows. 2,665 spells sit on the eleven lines,
and 2,494 of them have a `SpellReagents` row; the other 171 are left out.

The plan named `SpellEffect`'s `EffectBasePoints` and `EffectDieSides` for the yield. The wowf DB2 has
neither column. A `CREATE_ITEM` (effect 24) row carries `EffectBasePointsF` and `Variance` instead, and the
tool reads those. A build without them is refused with a SystemExit naming the spell, never guessed.

## The yield

`EffectBasePointsF` is read as the mean count and `Variance` as the spread around it, as a fraction of the
mean:

- `madeMin = round(base * (1 - Variance / 2))`
- `madeMax = round(base * (1 + Variance / 2))`
- each at least 1. A base of 0 (94 recipes, the enchanting oils and wands among them) creates one item.

The reading reproduces the three classic ranged yields exactly:

| Recipe | base | Variance | Range |
| --- | --- | --- | --- |
| Coarse Dynamite | 2 | 1 | 1 to 3 |
| Heavy Dynamite (3946) | 3 | 1.33 | 1 to 5 |
| Large Copper Bomb | 3 | 0.67 | 2 to 4 |

Fixed yields come back unchanged (Smelt Bronze 2 to 2). 105 recipes make more than one item or a
range. The reading is inferred from those fits, not from a published schema, and the generator's drift
gate cannot catch a wrong reading, so it is tied to an in-game check: Ka0s TradeCraft's smoke row
`PROBE-YIELD` (Heavy Dynamite, expect 1 to 5).

## The ForeverDB cross-check

Dev time only, counts and spell ids, never a value (ForeverDB is GPL-3.0). Run on 2026-12-04 against this
bundle and ForeverDB `v2026.11.27.57` (dev-copilot's `foreverdb.json` cache):

```
recipes 2494, in sla 2494, yellow+gray agree 2494, min agrees 2494, no row for the line 0, disagree 0
```

Item Search's record for 1.60.1.70938 was 2,493 of 2,493; the one recipe more on 1.60.1.71139 agrees too.

## What a later run re-checks

- **Variance.** Re-read the three classic ranges above after any build that changes `SpellEffect`, and
  read `PROBE-YIELD`'s recorded result once TradeCraft has one. If the in-game count falls outside the
  range, the formula is wrong for every one of the 105 ranged recipes.
- **The base-0 recipes** (94 here). They ship as 1 to 1. A build where their count moves, or where a
  base-0 recipe is seen making more than one item, means the reading of 0 is wrong.
- **The spells with no reagent row** (171 here). A change in that count means a recipe appeared or was
  dropped. Look at the new ones before accepting the build.
- **Jewelcrafting 755.** The day it appears, the coverage gate takes it in. Check its recipes join like
  the others.
