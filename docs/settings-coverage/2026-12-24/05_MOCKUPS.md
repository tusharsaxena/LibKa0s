# Settings coverage, LibKa0s: 05 mockups

These are text sketches for the owner's rulings. New rows are marked `[NEW]`. Every default draws exactly
what the display draws today (options-ui-§26), so each "at default" sketch matches the live client.

## The call-out's composed *Look* tab (SC-4, SC-5, SC-6)

This is the main section as CalloutSettings composes it today (10 rows), with the three proposals, on the two-column
grid. Glow keeps its own subsection below, unchanged (9 rows).

```
 Look
 ─────────────────────────────────────────────────────────────────────────
  Font                       [Ka0s Oxanium SemiBold  v]
  Size                       [=========o-----]  96
  Opacity (%)      [NEW]     [==============o] 100        SC-4
  Tag line size (%)[NEW]     [=====o---------]  45        SC-5
  Outline                    [From skin        v]
  Font shadow                [x]     Use the skin's shadow  [x]
  Shadow X offset            [----o----]  1   Shadow Y offset  [----o----]  1
  Animation                  [Slam             v]
  Hold (seconds)             [==o------------]  1.5
  Fade-out duration          [o--------------]  0.25      SC-6  (13th row: rework)
    (seconds, 0 = no fade)
 ─────────────────────────────────────────────────────────────────────────
  Glow  (subsection, unchanged)
```

Rows in the main section: 10 today, 12 with SC-4 and SC-5 (the options-ui-§34 soft ceiling), and 13 with
SC-6. The rework's proposal is to split the section into **Text** (font through shadow offsets, 9 rows)
and **Animation** (animation, hold and fade-out, 3 rows). Both are under the ceiling, and no stored path
moves.

### The call-out at its default and at each end

```
 Opacity 100% (default)        Opacity 10%
   ███  3  ███                   ░░░  3  ░░░      word, tag and glow all see-through
     STARTING                      starting

 Tag line 45% (default)        Tag line 20%          Tag line 100%
        3                          3                    3
     STARTING                   starting             STARTING      (tag as tall as the word)

 Fade-out 0.25 s (default)     Fade-out 0 s          Fade-out 2 s
 hold ─┐ fade                  hold ─┐               hold ─┐ fade ─────────┐
 1.5 s └─ 0.25 ─ gone          1.5 s └ gone at once  1.5 s └─ 2.0 s ───── gone
```

## The waypoint arrow's look rows, as a consumer draws them (SC-1)

The order follows `lib.SETTINGS` (WaypointArrow.lua:144). Each consumer (CharacterLedger, ItemSearch,
TradeCraft) composes them into its own tab.

```
 Waypoint arrow
 ─────────────────────────────────────────────────────────────────────────
  Arrow style                [Raised           v]
  Use the skin's colors      [x]
  Far color   [■]            Near color   [■]
  Arrow scale                [=====o---------]  1.00
  Arrow opacity (%) [NEW]    [==============o] 100        SC-1
  Font, size, color, flags, shadow   (FontGroup, unchanged)
  Text position              [Below            v]
  Show label                 [ ]     Distance units  [Yards  v]
```

```
 Opacity 100% (default)      Opacity 40%            Opacity 10% (floor)
        ▲                          ▲ (faint)              ▲ (barely there)
      312 yd                     312 yd                 312 yd
```

The floor of 10% keeps a placed arrow findable. 0 would hide it, and *Clear waypoint* already does that.
The opacity is the fader's resting alpha, so the arrow's fade-in ends at it: a new waypoint fades in to
40%, never to full and then down.

## Toast opacity, toast sound channel and feed opacity, as host rows (SC-2, SC-50, SC-3)

These are spec fields. A host that adopts one draws it beside its existing toast or feed size rows:

```
 Toasts
  Toast scale                [=====o---------]  1.00      (existing in the host)
  Toast opacity (%)  [NEW]   [==============o] 100        SC-2 -> d.alpha
  Toast sound                [x]                          (the host's own d.sound row)
  Sound channel      [NEW]   [Master           v]         SC-50 -> d.channel (Master, SFX, Dialog)

 Loot feed: Size and position
  Width (px)                 [====o----------]  320       (existing in the host)
  Feed opacity (%)   [NEW]   [==============o] 100        SC-3 -> layout.alpha
```

```
 Toast at 100% (default)       Toast at 50%
 ┌──────────────────────┐      ┌┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┐
 │ [icon] Upgrade!   x  │      ┆ [icon] Upgrade!   x  ┆   the world shows through
 │ +12 ilvl  Helm       │      ┆ +12 ilvl  Helm       ┆
 └──────────────────────┘      └┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┘

 Feed at 100% (default)        Feed at 50%: every row half see-through; a row's enter and fade
                               still animate under it (the row's life alpha multiplies)
```

## Nothing else gains a row

The 45 *fixed* recommendations add nothing to any page. SC-7 (*later*) adds nothing until its design
exists.
