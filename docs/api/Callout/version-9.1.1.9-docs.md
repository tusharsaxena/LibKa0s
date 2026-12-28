# `LibKa0s-Callout-1.0` — version 9.1.1.9

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Callout surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Callout-1.0` |
| Files and minors | `Callout.lua` minor **9** · `CalloutRoute.lua` minor **1** · `CalloutSound.lua` minor **1** · `CalloutSettings.lua` minor **9** (each paired on `Callout.lua`'s minor; `CalloutSettings.lua` minor 3 needs the shell at 2, minors 4 to 7 at 3, minor 8 at 9, and reads the private readers `CalloutRoute.lua` carries) |
| Shipped in | v1.148.0 |
| Status | **Current** |
| Supersedes | [version 9.1.1.8](./version-9.1.1.8-docs.md) (v1.142.0 – v1.147.0) — three rows typed their default and the rest said none |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, no member called) |
| Optional at call time | the host's write seam and prefix (`d.set`, `d.path`, from 2), the host's `LibKa0s-Options-1.0` instance, handed to `BuildSettings` (`EnsureScroll`, `TextRow`, `InlineButtonPair`, `RenderRows`, all four checked before anything is drawn, and the `Ka0sMedia_Font` picker through its row; from 4, for the side layout, `Section` and `SideTabs` (Options' OptionsNav minor 7), each presence-checked), `LibKa0s-Media-1.0` (`Font`, `FONTS`, the bundled faces), `LibKa0s-Skin-1.0` (`IsOwner`, `For(owner).GetFont`, the "Skin font" choice), `LibKa0s-Widgets-1.0` (`DragHandle`, the strip over an unlocked frame; from 5 its `onClose` and `onSettings`, which minor 15 of its `WidgetsDragHandle.lua` reads), from `Callout.lua` 3 the skin facade's `GlowColor` (Use the skin's color) and `LibKa0s-Core-1.0`'s `ClassColor` (Use class color, `RAID_CLASS_COLORS`), `LibSharedMedia-3.0` (`Fetch`, `List`), `PlaySoundFile`, `C_VoiceChat.GetTtsVoices` and `C_VoiceChat.SpeakText`, each presence-checked |
| Confirm in-game | `LibStub("LibKa0s-Callout-1.0").MODULES` → `{ Callout = 9, CalloutRoute = 1, CalloutSound = 1, CalloutSettings = 9 }` |

## What changed at this version: every row says its default (LibKa0s#168)

`CalloutSettings.lua` 8 -> **9**, item `LK-168` of Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`. The rows are stamped (`defaultAfter`, and `defaultSkin` on the Numbers swatch and the glow's Color) and the host's Options instance adds `Default: <value>.` at the hover, as it does for a composed row. `ALPHA_TIP`, `TAG_SCALE_TIP` and `FADE_TIP` no longer type theirs; on screen the three read the same. A path-less row (`SettingsRows`) now carries `default` too. No setting, default or member changes. The plain build draws no tooltips, as before.

**What a consumer owes at its re-vendor:** nothing in code. A host whose `L` translates one of the three tips drops the default typed there. A suite pinning `MODULES.CalloutSettings` 8 re-pins 9.

## What changed at version 9.1.1.8: opacity, tag line size and fade-out duration (SC-4, SC-5, SC-6)

`Callout.lua` moves 8 -> **9** and `CalloutSettings.lua` 7 -> **8**; `CalloutRoute.lua` and `CalloutSound.lua` stay at 1 and re-attach on the shell's minor. These are the library's settings coverage items SC-4, SC-5 and SC-6 (`docs/settings-coverage/2026-12-24/`), which the owner ruled **build** on 2026-12-24 (options-ui-§25 to options-ui-§28, WowAddonStandards v2.138.0). Each default is minor 8's literal, so nothing a player sees changes until a host stores a value (options-ui-§26).

| Setting | Default | Valid | What it does |
|---|---|---|---|
| `alpha` | `1` | `ALPHA_MIN` – `ALPHA_MAX` (0.1 – 1) | The call-out's opacity at its peak: the word, its tag line and its glow. A present shows at it (minor 8 set 1), and the end fade runs from it to 0. A write reaches a shown call-out at once; a running end fade keeps its own |
| `tagScale` | `0.45` | `TAG_SCALE_MIN` – `TAG_SCALE_MAX` (0.2 – 1) | The tag line's size as a share of the word's, rounded to a whole size, at least 1 (minor 8's private `TAG_SCALE`) |
| `fade` | `0.25` | 0 – `FADE_MAX` (2) seconds | The end fade's length (minor 8's private `FADE`). Its from and length are set each time it starts. **0** is no fade: at the hold's end the call-out hides at once and is done, as a finished fade leaves it |

A stored value outside its range reads as the default and is never rewritten, and `Set` refuses it, as for every setting. The three are in `SETTINGS` and in `DEFAULTS`, so `SchemaRows` answers a row for each and a host seeding its profile from `DEFAULTS` gets them. `Look()` answers `alpha`, `tagScale` and `fade` too.

**The rows (CalloutSettings 8).** Look's main section gains three sliders, worded from options-ui-§33's glossary, each tooltip ending with its default (options-ui-§32):

- **Opacity** (`alpha`), 10 – 100% in 5% steps (`isPercent`), and **Tag line scale** (`tagScale`), 20 – 100% in 5% steps (`isPercent`), its tooltip "Scales the smaller line under a call-out's word, as a share of the word's size. Default: 45%." (options-ui-§33's Scale pattern; PBR-LK-5 of the v1.142.0 review renamed it from *Tag line size (%)* before the tag), on a line of their own after Size.
- **Fade-out duration (seconds, 0 = no fade)** (`fade`), 0 – 2 in 0.05 s steps, after Hold, opening its line.

Look's main section is then 12 rows, options-ui-§34's soft ceiling, so no row moves and the section is not split (`docs/settings-coverage/2026-12-24/06_PLAN.md`). The Glow and Colors subsections are unchanged.

Members: `ALPHA_MIN`, `ALPHA_MAX`, `TAG_SCALE_MIN`, `TAG_SCALE_MAX` and `FADE_MAX` are new (`members-9.1.1.8.json`); no method is added or removed.

Cases: `tests/test_callout_coverage.lua` (new, 16 cases; the three that pin today's draw pass under minor 8, the rest are red there). `tests/test_callout.lua` and `tests/test_callout_tag.lua` pin `Callout` 9, and `tests/test_callout_settings.lua` and `tests/test_callout_layout.lua` pin `CalloutSettings` 8.

**What a consumer owes at its re-vendor:** a host that seeds its call-out profile from `Callout.DEFAULTS` and registers `SchemaRows` gets the three rows and their defaults with no code change; a host with its own defaults table adds `alpha = 1`, `tagScale = 0.45` and `fade = 0.25` beside its other call-out keys (no migration: the keys are new). Each owes a smoke row per setting with a blank Result (options-ui-§28). A suite pinning `MODULES.Callout` 8 or `CalloutSettings` 7 re-pins 9 and 8, and a suite that counts Look's rows counts 12. Combat Trail is the one consumer.

## What changed at version 8.1.1.7: the tag line (LG-10, G-16)

`Callout.lua` moved 7 -> **8**. Every other file stayed at its minor, and its pairing reads the shell's minor, so each one re-attaches. No member is added: `tag` is a field of `Show`'s `opts`, of `Countdown`'s `spec` and of a custom entry, and `Stats()` gains a field, so `members-8.1.1.7.json` lists the same names as version 7.1.1.7.

preview-mode (WowAddonStandards v2.129.0, *Where the strip sits*, the toast and call-out bullet) rules that a call-out drawn from test or simulated data carries no strip: a word that fades within seconds cannot carry a band. It **MUST** show the mode's localized tag (`TEST`, or `SIM` in a simulation) in its own visible text instead. Through minor 7 a host could do that only with a custom entry, `{ text = <word> .. " · " .. <tag>, kind, sound }`, which gives up a stock key's voice-pack line, because `Show(what, opts)` merged only `hold`, `anim` and `voice` (G-16 of Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/`).

- `Show(what, { tag = "TEST" })` draws the tag as a second, smaller line directly under the word: the word's face, flags, shadow and kind color, at 0.45 of the word's size, on the same content frame, so it slams, pulses, holds and fades with the word. The word is unchanged and the voice still says the stock line (`NEW_BEST` still plays `new_best.ogg`).
- `Countdown{ ..., tag = "SIM" }` carries the tag onto every number and onto the closing word. A custom finish that carries its own `tag` keeps it.
- A custom entry `{ text, kind, sound, tag }` takes `tag` the same way; `opts.tag` overrides it.
- `tag` is a non-empty string; anything else (a number, a table, `""`) is ignored, and the call shows as at minor 7.
- Every present without a tag hides the tag line, so a following `Show("GO")` draws none, and `Hide`, `Cancel`, `Suspend` and the end of the fade clear it. The unlocked sample (`READY`) draws none.
- `Stats().tag` is the current entry's tag, or nil.

Without a tag nothing differs from minor 7: the tag line is built hidden and stays hidden. A real call-out that fires while test mode is on carries no tag; which call-outs are test data is the host's call.

Cases: `tests/test_callout_tag.lua` (new, ten cases, six red under minor 7); `tests/test_callout.lua`'s minor case pins 8.

**What a consumer owes at its re-vendor:** nothing unless it adopts. A host whose test mode or simulation says a sample word passes `tag` (its localized `TEST` or `SIM`) to `Show` or `Countdown`, and retires a custom entry built only to carry the tag. CombatTrail's `Countdown.SampleSay` is the known adopter. A suite pinning `MODULES.Callout` 7 re-pins 8.

## What changed at version 7.1.1.7: a gap under the sample line (`ISS-LK127`, LibKa0s#127)

`CalloutSettings.lua` moves 6 -> **7**. No member, field, word or default changes.

The preview block's sample line (`5  GO!  STOP`, in the builds that draw it: the three-tab build and the build with no tab) asks the host's `LibKa0s-Options-1.0` instance for `O.TextRow(ctx, text, { justify = "CENTER", gapBelow = true })`, so one `O.ROW_VSPACER` spacer (8) sits between it and the **Test countdown** / **Play** pair under it, where it sat flush (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item `ISS-LK127`). `gapBelow` is Options' `OptionsWidgets.lua` minor 47; under an older Options copy the option is ignored and the line draws flush, as before. The one tab's layout draws no sample line, so it does not move.

Cases: `tests/test_callout_layout.lua`, *the sample line is followed by one ROW_VSPACER gap, not flush on its buttons (LibKa0s#127)*; the two minor cases pin 7.

## What changed at version 7.1.1.6: the number reader asks about a secret first (v1.124.1)

`Callout.lua` moves 6 -> **7**. Every other file stays at its minor, and its pairing reads the shell's minor, so each one re-attaches. No member, field or default changes.

`Callout.lua`'s private `finite` reader (behind the color, point, scale and voice validators) compared `v ~= v` and `v == math.huge` before anything asked whether the value was secret. In the client `type()` of a secret number answers `"number"` and comparing one raises: WidgetsDragPlace minor 1 raised this way in the owner's v1.124.0 smoke. The reader now asks `issecretvalue` first, so a secret reads as "not a number". The inputs here are settings values, so a secret is unlikely. The change keeps every payload reader under one rule, which `tests/test_secret_first.lua` asserts over the source.

**What a consumer owes at its re-vendor:** nothing.

## What changed at version 6.1.1.6: the write route and the sound peel (`FU-LK-CALLOUT`)

A pure move, on the two seams `CLAUDE.md`'s census entry named for `Callout.lua` (`FU-LK-CALLOUT` of Ka0sAddonsCommonTasks `docs/2026-11-21-SYNC_FOLLOWUPS/`, the owner's ruling *fix* on the band files): no public member, no instance member and no behavior changes (the private lib fields the peel needs, `__calloutKit`, `__write`, `__sound` and the two files' pairing minors, are described below), so `members-6.1.1.6.json` lists the same names as version 5.6. `Callout.lua` 1416 -> 1113 lines at **minor 6**.

- **`CalloutRoute.lua` minor 1** (new, loaded after `Callout.lua`) carries the write-route section (`prefixOf` through `write`: the host's prefix, `encodeColor`, the leaf keys, `validFor`, `defaultOf`, `writeWhole`), the setting verbs that are its only callers (`Get`, `Set` with its minor-2 glow choice and `keepLegacyLook`, `GetColor`, `SetColor`, `ResetPosition`) and the private readers `CalloutSettings.lua`'s schema rows take off an instance (`__validFor`, `__defaultFor`, `__colorFor`, `__glowColorFor`, `__prefixOf`, `__known`), unchanged.
- **`CalloutSound.lua` minor 1** (new, loaded after `CalloutRoute.lua`) carries the sound section (`soundsBase` through `sound`: the pack lines, the client's text to speech) and `TtsVoices`, unchanged.

Both are paired on the shell's minor (`__routeMinor` / `__routeShellMinor`, `__soundMinor` / `__soundShellMinor`), as `CalloutSettings.lua` is. The shell hands them the locals they read as `lib.__calloutKit` (private), and reads back `lib.__write` (the drag's saved point) and `lib.__sound` (what `present` plays) at call time. A payload without `CalloutRoute.lua` builds call-outs that show and count down with no setting verbs, no saved drag point and no settings section; one without `CalloutSound.lua` shows them silently, with no `TtsVoices`. The whole-folder copy brings both, and `LibKa0s.xml` loads them, so a host's TOC does not change; a host whose tests load library files by name adds both after `Callout.lua`.

## What changed at version 5.6: the look follows the skin (`SD-LK-97` Batch C, LibKa0s#97)

Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/` (`SD-LK-97`, items 97.10 to 97.12, the
owner's R-2, U-1, U-2 and U-3; the audit is `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/`). `Callout.lua`
stays at **5** (unreleased, extended); `CalloutSettings.lua` moves 5 -> **6**. Five members are
added (`FROM_SKIN`, `MEANING`, `FOLLOW_FROM`, `FollowKeys`, `MoveToSkin`) and two settings
(`fontShadowFromSkin`, `numberColorFromSkin`). **A consumer-visible change of defaults**: under any
skin every part of the look takes the skin's value until the player picks one (skinning-§6), and the
owner's U-1 rules that R-2 supersedes the L17 settings of version 4.5.

| Key | 4.5 default | 5.6 default |
|---|---|---|
| `font` | `"Ka0s Oxanium SemiBold"` | `"Skin font"` (`FONT_SKIN`): the skin's HUD face (`hud.font`, the facade's `BarStyle().font`); owner-less, or while the owner ignores fonts, the bundled `FONT_DEFAULT`, then the game's. A stored `"@skin"` (what `Skin.ResetToSkin` would write; `MoveToSkin` writes `"Skin font"` itself) draws the same, `Get("font")` answers `"Skin font"` for it and the font row shows it as `"Skin font"` |
| `outline` | `"THICKOUTLINE"` | `"@skin"` (`FROM_SKIN`, new in `OUTLINES`, first): the facade's `FontFlags("@skin")`, the skin's HUD outline through the owner's Font outline; owner-less `"OUTLINE"`. `Look().flags` answers the resolved flags |
| `glowColorFromSkin` | `false` | `true`: the halo in the skin's `glow.color`; owner-less it answers nothing and the black swatch draws, as before |
| `fontShadowFromSkin` | (none) | `true`, new: the skin's HUD text shadow (`S.HudShadow`, through `S.HudFont`); off, the stored `shadow`, `shadowX`, `shadowY` in black. Owner-less the stored shadow draws directly, as before |
| `numberColorFromSkin` | (none) | `true`, new (97.11): numbers in the skin's `hud.text` (`S.HudTextColor()`); off, the Numbers swatch. Owner-less, the swatch |
| `colors` | `info` (0.35, 0.75, 1), `go` (0.3, 1, 0.45), `stop` (1, 0.35, 0.3), `warn` (1, 0.78, 0.2), `error` (1, 0.2, 0.25) | Ka0s Default's `sem.*` values: `info` (0.3, 0.8, 1), `go` (0.35, 0.8, 0.45), `stop` and `error` (1, 0.33, 0.33), `warn` (1, 0.5, 0); `number` white, unchanged |

**Meaning colors (U-2).** `info`, `go`, `stop`, `warn` and `error` are meaning colors with no
companion (skinning-§6, options-ui-§16): while a kind's stored color is its default (nothing stored,
or a stored copy of this version's default or of 4.5's) it draws its owner's token, `MEANING[kind]`
(`sem.info`, `sem.good`, `sem.bad`, `sem.warn`, `sem.bad`), read through the facade's `Color`; a
color the player picks wins under every skin. Owner-less, the default draws. `GetColor` answers the
color drawn; a color row's reader (`get`, and the plain build's swatch) answers the **stored** color
(or default), so a reset count reads a default as one and the swatch opens on what the player set.

**The text through HudFont (97.12).** With a registered owner whose facade carries `HudFont`, the
text and its halo are given their face, size, flags and shadow through `S.HudFont` (the only shadow a
12.0.7 client draws: a font object's), the Skin font's size through `S.HudFontSize(size, true)` (a
picked face keeps its stored size), the halo `THICKOUTLINE` and shadowless at the text's drawn size
plus the glow's thickness on each side. The instance listens to the owner's `OnLooksChanged`, so a
skin switch repaints the look with no `Apply`. Owner-less (or a facade without `HudFont`), the
strings are set directly, as at 4.5.

**The one-time move (U-1).** A host that stored the 4.5 values itself moves the ones still at them,
once, from a step under its own per-profile record: `Callout:MoveToSkin(t)` writes the skin's value
for each key `Callout:FollowKeys(t, prefix)` names (below). See
[Adopting it](#moving-onto-the-skin-once). A picked value is never listed or moved.

**The settings rows (`CalloutSettings.lua` 6).** Outline leads with **From skin** (`"@skin"`,
`OUTLINE_SKIN`). Look gains **Use the skin's shadow** (`fontShadowFromSkin`, `SHADOW_SKIN`) after
Shadow; Shadow, Shadow X offset and Shadow Y offset are disabled while it is on (the offsets also
with no shadow). Colors gains **Use the skin's color** (`numberColorFromSkin`, `NUMBER_SKIN`) beside
the Numbers swatch, which stays live (options-ui-§17), so Information opens the next line. The
font row's `skinValue` answers a stored `"@skin"` as `"Skin font"`, so the picker shows it (a path
row is read through the host's descriptor, and `skinValue` is the seam the Options engine honors
there).
`KIND_TIP` says a kind left at its default is the skin's matching color.

**The plain build is exempt (U-3).** `BuildSettings` with no `opts.options` draws stock client
templates (`UIPanelButtonTemplate`, `UICheckButtonTemplate`) that nothing paints. It is the fallback
for a host with no LibKa0s-Options-1.0 instance, exempt from skinning, and **no Ka0s host may use
it**: a Ka0s host passes its Options instance, whose rows are its skinned panel's own.

## What changed at version 5.6, too: the drag strip's close and settings marks (`SD-LK-100`, LibKa0s#100)

Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/` (`SD-LK-100`). `Callout.lua` moves
4 -> **5**; `CalloutSettings.lua` stays at 5. No member is added or removed.

The standard's strip mark rule (v2.115.0, the owner's ruling of 2026-11-19) puts [?][settings][close]
on every drag strip, with close hiding or disabling the display. Through minor 4 the call-out built
its strip with neither field, so the strip had no X and its settings mark could open only the `skin`
owner's registered opener. Two descriptor fields now reach `Widgets.DragHandle`:

| Field | Meaning |
|---|---|
| `onClose` | A function. The strip builds its close mark (the X, in the corner) and a left click on it calls this. Only the host knows what closing its call-out means: turn its enable setting off, or hide it |
| `onSettings` | A function. What the strip's settings mark opens: the host's own page. Without it the mark opens LibKa0s-Core-1.0's `OpenSettings(skin)`, as at minor 4 |

Each is read when the frame is built and called under pcall, as every host callback here is: a raise
reaches the error handler and a `CALLOUT` debug line, and the strip runs on. A field that is not a
function is ignored. A descriptor without them builds minor 4's strip: no X, and the settings mark
(standard on every strip from `WidgetsDragHandle.lua` 15) opens the owner's registered opener. The
settings mark's opt-out, `settings = false`, is not passed through: every strip carries it.

## What changed at version 4.5: the owner's Look defaults, and no sample line in the one tab (plan row L17)

Two changes the owner asked for on 2026-11-14. Neither adds or removes a member, and no call a
host makes changes its answer, so it is not an API break; but a host that never stored these
values **draws differently after re-vendoring**.

**The Look defaults (`Callout.lua` minor 4)** are the owner's own in-game settings. `DEFAULTS` and
every row `SchemaRows` answers carry them:

| Key | 3.4 default | 4.5 default |
|---|---|---|
| `font` (`FONT_DEFAULT`) | `"Ka0s Oxanium Bold"` | `"Ka0s Oxanium SemiBold"` |
| `shadowX`, `shadowY` | `2`, `-2` | `1`, `1` |
| `glowIntensity` | `0.35` | `1` (100%) |
| `glowThickness` | `2` | `1` |
| `glowX`, `glowY` | `0`, `0` | `1`, `-1` |
| `glowCustom` | `false` | `true` |
| `glowColor` | `{ 1, 1, 1 }` | `{ 0, 0, 0 }` (black) |

Unchanged: `size` 96, `outline` `"THICKOUTLINE"`, `shadow` true, `glow` true, `useClassColorGlow`
and `glowColorFromSkin` false, `anim` `"slam"`, `hold` 1.5. Every new value is inside its row's
range (intensity 0.05 – 1, thickness 1 – 6, offsets −20 – 20). `FONT_DEFAULT` itself moves, so the
face a name nothing resolves falls back to is SemiBold too, and `FONT_FACES` (`CalloutSettings.lua`
minor 5) leads with it, then Oxanium Bold, then Bebas Neue and Russo One: the font row still
offers the old default whenever it is listed. SemiBold is a LibKa0s-Media-1.0 face on both clients,
with the same western-only langmask as Bold.

**`GLOW_LEGACY` is unchanged**, so a stored minor-2 `"soft"` or `"strong"` still reads as its
intensity and thickness. Its rows name no color, though, so such a host now draws that look in the
new default color, the black swatch (`glowCustom` true), where at 3.4 it drew each word's kind
color. A host that wants the kind color back stores `glowCustom = false`.

**No sample line in the one tab (`CalloutSettings.lua` minor 5).** `BuildSettings` with
`layout = "side"`, in either build, no longer draws the `5  GO!  STOP` line: the Preview heading,
Test countdown and Play, Text to play, Unlock to move and Reset position stay, and the real
call-out is where the look shows. The view's `preview` (and the Options build's `repaint`) is nil
in that layout; the plain build's `refresh` paints only its controls. The three-tab build
(`SettingsTabs`, or no `opts.layout`) keeps its line unchanged.

## What changed at version 3.4: eight voice packs, a new default voice, and one contract change (plan row L16)

The owner chose six more voices on 2026-11-14, shipped beside v1.96.0's two, so `PACKS` has eight
rows. The arena announcer is the **default voice**, and `PACKS` is in the Voice row's order: the
announcer, then the female voices, then the male. v1.96.0's two packs keep their keys (`female`,
`male`), so a stored choice still reads; each new pack is keyed by its folder. All of it folds into
`Callout.lua` minor 3 (unreleased), so no minor moves for it:

| `voice` key | Folder | Name in the Voice row |
|---|---|---|
| `male-arena-john` | `male-arena-john` | Arena announcer (John): the default |
| `female` | `female-kathleen` | Female (Kathleen) |
| `female-kristin` | `female-kristin` | Female (Kristin) |
| `female-cori` | `female-cori` | Female (Cori) |
| `female-bella` | `female-bella` | Female (Bella) |
| `male` | `male-joe` | Male (Joe) |
| `male-john` | `male-john` | Male (John) |
| `male-norman` | `male-norman` | Male (Norman) |

**The default where the announcer is not shipped.** `DEFAULTS.voice` is `"male-arena-john"`. A host
whose `d.packs` leaves it out reads the first pack it does ship, in `PACKS` order, as before: a
v1.96.0 consumer declaring `callout/female-kathleen, callout/male-joe` keeps `female` as its voice
with no change of its own, **when it passes `d.packs`**. Without `d.packs` every `PACKS` row is
offered, so the default is the announcer whether or not the copy carries it, and a pack the copy does
not carry plays as silence (see *The packs a host ships*). A v1.98.0 host that pruned its copy to
kathleen and joe and never passed `d.packs` is silent by default after re-vendoring v1.100.0: it
passes `d.packs` (its `LibKa0s sounds:` folders) to keep a voice that plays, or ships the announcer.

**The spoken words match the packs.** Text to speech says what the packs say: `PAUSE` says "Pause"
(it said "Paused") and `LAST_TEN` "Ten seconds" (it said "Last ten seconds"). The words shown are
unchanged.

**Contract change: `glow` reads as a boolean.** `Get("glow")` and `Look().glow` answer `true` or
`false` from 3.4, where 2.3 answered `"off"`, `"soft"` or `"strong"`. A v1.98.0 caller comparing the
answer to a string has to compare to the boolean. This is the one change at 3.4 that a caller
cannot keep working through. **`Set("glow", choice)` still takes the old choice**: `"off"`,
`"soft"` or `"strong"` is written as the keys of its `GLOW_LEGACY` row, `glow` first (`"strong"`
writes `glow = true`, `glowIntensity = 0.7`, `glowThickness = 5`; `"off"` writes `glow = false` alone),
on the host's route as one write per key, and answers false when any write is refused. Unlike
`MigrateGlow`, which keeps a valid stored intensity or thickness, `Set` overwrites them: it is the
player's choice, made now.

## What changed at version 3.4: the glow behind the text (plan row L15)

The owner's request of 2026-11-14: the glow works as AuraMaster's text glow does. `Callout.lua`
moves to **minor 3**; `CalloutSettings.lua` stays at **minor 4** (unreleased, so the Glow rows fold
into it) and now needs the shell at 3. The Off / Soft / Strong choice becomes an on/off toggle with
its own intensity, thickness, offsets and color:

| Key | Default | Valid | What it does |
|---|---|---|---|
| `glow` | `true` | a boolean (it was a `GLOWS` value) | The glow behind the text, on or off |
| `glowIntensity` | `0.35` | 0.05 – 1 (5 – 100%) | The halo's alpha |
| `glowThickness` | `2` | 1 – 6 px | How far the halo reaches past the text on every side: its font size is the text's plus twice this, rounded |
| `glowX`, `glowY` | `0`, `0` | −20 – 20 px | The halo's offset from the text's center |
| `glowCustom` | `false` | a boolean | **Glow color**: the halo takes `glowColor`. Off, it takes each word's kind color, as before |
| `glowColor` | `{ 1, 1, 1 }` | a color in either shape | The swatch. `Set` stores it in the instance's shape (`d.colorEncode`'s, the named shape on the route, an array in `d.db`), as `SetColor` does |
| `useClassColorGlow` | `false` | a boolean | **Use class color**: the player's class color (`LibKa0s-Core-1.0`'s `ClassColor`, `RAID_CLASS_COLORS`) |
| `glowColorFromSkin` | `false` | a boolean | **Use the skin's color**: the skin's glow color (`d.skin`'s facade `GlowColor`, the `glow.color` token AuraMaster's glow follows) |

**The color**, AuraMaster's precedence (its `Style.Followed` and `Style.Color`): the class color when
Use class color is on, else the skin's when Use the skin's color is on, else the swatch when Glow
color is on, else the word's kind color. A class the client does not answer for (or no Core
`ClassColor`), or a skin with no owner or no glow color, falls through to the next. The text keeps
its kind's color whatever the glow takes. **The drawing** is the halo this major has always drawn:
one FontString behind the text in the text's face with a thick outline, so no texture, no OnUpdate,
and the `glow` animation still flashes it; each setting is applied by `Apply` and each call-out's
paint.

**The old choice, mapped.** Minor 2's halo was the text's size × 1.04 at alpha 0.35 (`soft`) or
× 1.1 at 0.7 (`strong`), and alpha 0 (`off`). `GLOW_LEGACY` maps each to the new keys:
`off` → `glow = false`; `soft` → `glow = true`, intensity 0.35, thickness 2; `strong` → `glow = true`,
intensity 0.7, thickness 5. At the default size 96 that is the same halo to the pixel (100 and 106
points); at another size the halo is the same number of pixels out rather than the same ratio (at
50, strong drew 55 and draws 60). The instance **reads** a stored `glow` string through the map,
without rewriting it, and a key stored on its own wins over the map. **A `glow` write over a stored
string keeps its look**: before `Set("glow", true | false | nil)` replaces the string, the intensity
and thickness the choice implied are stored where no valid one is (`MigrateGlow`'s rule, through the
same write route), so a player who unticks and reticks the glow over a stored `"strong"` still reads
70% and 5, not the defaults. `Callout:MigrateGlow(t)`
rewrites it in a host's own migration: `t.glow` becomes the boolean and the intensity and thickness
the choice implied are stored where no valid one is; it answers whether it changed `t`. A host on
the route calls it on its stored call-out table before its Schema's boot check, so the `glow` row
does not read a string.

| | | Since |
|---|---|---|
| The nine settings above | In `SETTINGS`, `DEFAULTS`, `Get` / `Set`, and `SchemaRows` | **`Callout.lua` 3** |
| `GLOW_LEGACY` | `{ off = { glow = false }, soft = { glow = true, glowIntensity = 0.35, glowThickness = 2 }, strong = { glow = true, glowIntensity = 0.7, glowThickness = 5 } }`. Never mutate it | **`Callout.lua` 3** |
| `MigrateGlow(t)` | `Callout:MigrateGlow(t)`, above | **`Callout.lua` 3** |
| `GetGlowColor(kind)` | Instance: `r, g, b`, the glow's color for a call-out of `kind` (`"info"` when not a kind) | **`Callout.lua` 3** |
| `Look()` | `glow` is a boolean, and the table gains `glowIntensity`, `glowThickness`, `glowX`, `glowY` | **`Callout.lua` 3** |
| The Glow rows | Look's "Glow" subgroup, right before "Colors" in the one tab (after Hold in the three-tab Look): see [The schema rows](#the-schema-rows) | **`CalloutSettings.lua` 4** |

`GLOWS` stays, as the retired choice's values (`GLOW_LEGACY`'s keys), so no lib-level member is
removed; the glow rows' words are new `SETTINGS_STRINGS` keys (`GLOW_ON`, `GLOW_CUSTOM`,
`GLOW_COLOR`, `GLOW_CLASS`, `GLOW_SKIN`, `GLOW_INTENSITY`, `GLOW_THICKNESS`, `GLOW_X`, `GLOW_Y`, each
with its `_TIP`), and `GLOW_TIP`, `GLOW_OFF`, `GLOW_SOFT` and `GLOW_STRONG` are gone (`GLOW` is the
subgroup's heading).

**What a host owes.** Nothing to keep working: a stored choice reads as its look. A host on the
route that registered 2.3's rows registers the new ones (the `glow` row is now a `bool`) and calls
`Callout:MigrateGlow` on its stored table; a degradation stub of the instance gains `GetGlowColor`.

## What changed at version 2.4 (unreleased, folded here): the section as one tab (plan row L13)

The owner's redesign of 2026-11-14, from Ka0s Combat Trail's three tabs (Call-out look, Call-out
sound, Call-out texts): **one** "Callout" tab, a **Preview** block at its top, then **side tabs**,
Look and Sound, a list on the left and the selected tab's rows on the right. The Colors move to
Look. The stock texts' words and mutes leave the section: the owner's ruling is that the words are
the addon's to control. The instance's API is unchanged, but on the write route a leaf write
reaches storage only through a row the host registered: with `SchemaRows(prefix, { texts = false })`
the host's seam refuses `Set("texts.<KEY>", ...)` and `Set("muted.<KEY>", ...)` (`NOT_FOUND`) and
nothing is stored. A host that wants its own words registers `SchemaRows(prefix)` without
`texts = false` (the rows stay undrawn, see [The one tab](#the-one-tab)), or passes them per call
through `Show` with a custom text. Text to play gains
"Countdown 10 to 1". `CalloutSettings.lua` moves to **minor 4**; `Callout.lua` does not move. Every
change is additive: `SettingsTabs`, the three-tab build and `SchemaRows` with no `texts` option are
as at 2.3. No lib-level member is removed; two constants are added (`members-3.4.json`).

| | | Since |
|---|---|---|
| `SettingsTab(opts)` | The section as **one** host tab for `RenderTabbedSchema` (`opts.tabs`) or a host-drawn strip: `{ key, label, tooltip, before, render }`, keyed `opts.key` (`"callout"` by default), labeled "Callout" (`SETTINGS_STRINGS.TAB_CALLOUT`), `render(ctx)` calling `BuildSettings(ctx, { options, layout = "side", L, prefix })`. **The documented shape for a host on the route** (see [The one tab](#the-one-tab)) | **4** |
| `BuildSettings`' `opts.layout = "side"` | The one tab: a "Preview" heading, the preview block under it, then the Options instance's `O.SideTabs` with Look (the face rows, then the six colors under "Colors") and Sound; no stock texts. `opts.tab` is not read with a layout; an unknown layout answers nil | **4** |
| `SchemaRows(prefix, { texts = false })` | Leaves out the 46 stock-text rows (`texts.<KEY>`, `muted.<KEY>`) and puts the colors on `tab = "look"`: the rows the one tab draws, for the host to register | **4** |
| `SettingsRows({ texts = false })` | The same shape, path-less | **4** |
| "Countdown 10 to 1" in Text to play | The first choice of the Play list (`PLAY_COUNTDOWN`, `"countdown10"`): with it Play runs `Countdown{ endsAt = GetTime() + 10, from = 10, finish = false }` on the real call-out, numbers only, each spoken as Speak numbers from allows. The `play` session row's `validate` accepts it | **4** |
| `SETTINGS_SIDE_TABS`, `PLAY_COUNTDOWN` | `{ "look", "sound" }`; `"countdown10"` | **4** |

**What a host owes.** Nothing to keep working. To take the one tab: pass `SettingsTab(opts)` where it
passed `SettingsTabs(opts)`, register `SchemaRows(prefix, { texts = false })` (dropping the text and
mute rows it registered, and their stored values if it wants them gone), and group every row under
the one tab's key. A degradation stub of the instance gains `SettingsTab`.

## What changed at version 2.3: the settings on a Ka0s host's write route (plan row L11)

Found while adopting the call-out in Ka0s Combat Trail: at 1.2 the settings section drew **path-less**
rows whose `set` called the instance, and the instance wrote the host's `profile.callout` itself. A
Ka0s host's `architecture-§5` wants the opposite: every value a control chooses is a preference with
a **schema row**, every write goes through the host's **one helper** (`NS.SetByPath`), and the host's
`/<slash> get|set|reset` reaches every setting. The owner chose a library fix over a deviation row.
`Callout.lua` moves to **minor 2** and `CalloutSettings.lua` to **minor 3**; every change is
additive, and a host that passes neither new descriptor field sees 1.2's behavior. No lib-level
member moves (`members-2.3.json` differs from `members-1.2.json` in its key and minors alone); the
instance gains `SchemaRows` and the descriptor three fields.

| | | Since |
|---|---|---|
| `d.path`, `d.set` | The host's prefix for the call-out's rows (`"callout."`; a missing trailing dot is added) and its write seam, `set(path, value)`. With both, **every** write the instance makes is `d.set(d.path .. key, value)`: `Set`, `SetColor`, the drag's saved point, `ResetPosition`, the settings section's rows. The instance then only reads `d.db`. `New` raises for a `d.set` with no `d.path` | **2** |
| `d.colorEncode` | `colorEncode(r, g, b, a) -> stored`, the host's Options codec. The shape the instance writes a color in, and a color row's default. Without it the named-key shape (`{ r, g, b, a = 1 }`, the Options default) for a host that gives `d.path`, else the array `{ r, g, b }` | **2** |
| leaf keys | `Get` and `Set` take `texts.<KEY>` (a stock key's own text, `""` for none), `muted.<KEY>` (a boolean) and `colors.<kind>` (a color in either shape; `Get` answers `{ r, g, b, r =, g =, b = }`) beside the keys of `SETTINGS` | **2** |
| a color read in either shape | a stored color with named keys or an array is read; anything else is the kind's default | **2** |
| `SchemaRows(prefix, opts)` | The settings as schema rows (below) for the host to register in its own schema, and, second, the named non-setting state beside them, `{ prefix .. "point" }` | **3** |
| the Options build on the host's route | With `opts.prefix`, or the descriptor's `path`, `BuildSettings` (and through it `SettingsTabs`, which passes `opts.prefix` on) draws rows that carry their paths, read and written through the host's Options instance's own `get` / `set` | **3** |

**Why the route is opt-in, and what the old one now is.** A host that passes neither `d.path` nor
`d.set` keeps 1.2's route: the instance writes `d.db` itself and the section's rows are path-less. That
still works and is not changing, but it is **not conforming for a Ka0s host**: its settings have no
rows (so `/<slash> get|set|reset` cannot reach them and `architecture-§5`'s boot check cannot see
them), and its writes go around the helper. A Ka0s host takes the route below.

## What changed at version 1.2: the call-out's faces lead the font row (`CalloutSettings.lua` 2, plan row L2)

`LibKa0s-Media-1.0` 13.1 ships the two display faces the owner chose for the call-out on 2026-11-13,
`Ka0s Bebas Neue` and `Ka0s Russo One`, beside the default, `Ka0s Oxanium Bold` (Orbitron, also
planned, does not ship). `CalloutSettings.lua` moves to **minor 2**; `Callout.lua` does not move.

| | | Since |
|---|---|---|
| `FONT_FACES` | `{ "Ka0s Oxanium Bold", "Ka0s Bebas Neue", "Ka0s Russo One" }`: the call-out's display faces, in the order the font row offers them, `FONT_DEFAULT` first. Never mutate it | **1.2** |

- **The font row** offers "Skin font", "Game default", then `FONT_FACES`, then every other face,
  sorted. The default is offered always, as before; each other face only when it is listed: by
  LibSharedMedia when it lists any face, else by the winning `LibKa0s-Media-1.0` copy's `FONTS`.
  So a host whose Media copy predates 13 offers neither, and a face Media's `RegisterLSM` refused
  for the client's locale (its `langmask`: Bebas Neue is western only, Russo One western and ruRU)
  is not offered where LibSharedMedia is loaded, though the file ships, because drawn from the raw
  file it renders the player's text as boxes. No face is listed twice.
- **What a consumer owes:** nothing. A face reaches LibSharedMedia's list once the host's
  `Media.RegisterLSM` runs, and a new font file needs a **full client restart** to load.

## What changed at version 1.1: the settings section (`CalloutSettings.lua` 1, plan row L4)

The version is new with its major (v1.96.0 ships 1.1, never 1 alone). `CalloutSettings.lua` adds
the settings section to every instance: `BuildSettings`, `SettingsRows`, `SettingsTabs`, `Preview`
and `TestCountdown`, with the words in `SETTINGS_STRINGS` and the tab keys in `SETTINGS_TABS`.
`Callout.lua` gains, at its minor 1 and before any release, the `muted` setting (a stock key shown
without its voice, the Texts tab's per-key mute) and `Look()`, the look the frame draws, which the
preview reads. See [The settings section](#the-settings-section).

## What changed at version 1: the major is new

The owner's decisions of 2026-11-13 (`docs/superpowers/plans/2026-11-13-callout.md`, adoption issue
[LibKa0s#85](https://github.com/tusharsaxena/LibKa0s/issues/85)): a big center-screen call-out for
countdowns of up to 20 seconds and for stock and custom texts, with a customizable look, AnimationGroup
animations, bundled voice packs or the client's text to speech. Ka0s Combat Trail's race countdown is
its first consumer and is replaced by it whole.

## What this major is

**One frame in the middle of the screen that says one thing loudly.** A countdown's numbers, a "GO!",
a "MOVE", a host's own text. The instance owns the frame, its font, color, glow and animation, its
saved position and its voice; the host owns when it speaks and what a custom text says. Settings
live in the host's own profile table, never in SavedVariables of the library's.

### Promoted with one consumer, on the owner's ruling

`LibKa0s-Callout-1.0` entered the library at v1.96.0 with one consumer, Ka0s Combat Trail's race
countdown (`core/CalloutSetup.lua`, adopted on its `feat/2026-11-13-callout` branch and merged to
its `main` on 2026-11-15, vendoring v1.102.0). The owner ruled on 2026-11-13, in the Combat Trail
session (`docs/superpowers/plans/2026-11-13-callout.md`, *Owner decisions*; adoption issue
LibKa0s#85), to build it as a suite-wide LibKa0s component rather than inside Combat Trail: a
countdown read off one `endsAt`, a big center-screen text, its look, its animations and its voice
packs are what every Ka0s addon that wants a "3, 2, 1, GO" or a "MOVE" would otherwise write again.
On 2026-11-14 the owner kept it here three times: when v1.97.0 named no second consumer, when
v1.100.0's `glow` change broke its contract (accepted, Combat Trail adopting it on its unmerged
branch), and when v1.101.0 named none either. The third time the owner relaxed the standard instead:
`library-stack-§7`'s bar 1 is a SHOULD from WowAddonStandards v2.109.0, and a module the owner rules
a suite-wide component records its ruling in its API document and takes no deviation-register row.
Until v1.104.0 the ruling was a row in `CLAUDE.md`'s *Documented deviations*. No second consumer is
known.

### Timing

`Countdown{ endsAt = <a GetTime() value> }` shows `math.ceil(endsAt - GetTime())`, read in an
OnUpdate while the countdown runs. The number flips on the frame the true remaining time crosses the
integer, so a host that draws its own clock off the same `endsAt` always agrees with it. There is no
timer chain and nothing to drift. The OnUpdate sits on a clock frame with no parent (a hidden UI does
not stop a countdown's `onDone`) and is armed only while a countdown runs or a call-out waits out its
hold; it is cleared the moment neither is true. Animations are AnimationGroups the client runs.

### Sound

The `voice` setting is a key of `PACKS` (a folder of `LINES` under `media/sounds/callout/`), `"tts"`
or `"off"`. A pack line plays with `PlaySoundFile(path, channel)`; a file the consumer pruned away
(`PlaySoundFile` answers false) is silence, reported once per path through `d.debug`. Text to speech
is `C_VoiceChat.SpeakText(voiceID, text, rate, volume, true)` with the player's `ttsVoice` when the
client still lists it in `C_VoiceChat.GetTtsVoices()`, else the client's first voice. Both calls have
the same signature on Retail and WoW Forever (Blizzard's generated API documentation, `live` and
`forever` branches, read 2026-11-13), so no Compat ladder is involved. Numbers above `speakFrom` are
not spoken. `voice = "off"` silences every call-out, a custom sound file included.

## Members

Read straight off the LibStub table.

| Name | Since | Meaning |
|---|---|---|
| `MAJOR`, `MINOR` | 1 | `"LibKa0s-Callout-1.0"`, `8` (from 8.1.1.7; `7` at 7.1.1.6 and 7.1.1.7, `6` at 6.1.1.6, `5` at 5.6, `4` at 4.5) |
| `MODULES` | 1 | `{ Callout = 9, CalloutRoute = 1, CalloutSound = 1, CalloutSettings = 9 }` (`CalloutSettings` from 1.1, at 2 from 1.2, both moving at 2.3, at 3 and 4 from 3.4, at 4 and 5 from 4.5, at 5 and 6 from 5.6; `CalloutRoute` and `CalloutSound` from 6.1.1.6; `Callout` 7 from 7.1.1.6, `CalloutSettings` 7 from 7.1.1.7, `Callout` 8 from 8.1.1.7, `Callout` 9 and `CalloutSettings` 8 from 9.1.1.8) |
| `FollowKeys(t, prefix)` | 5.6 | The paths a host's one-time step moves onto the skin: each `FOLLOW_FROM` key `t` still holds at its 4.5 default, as `prefix .. key` (one dot added; none for none), in the order `font`, `outline`, `glowColorFromSkin`. A fresh list, empty for a `t` that is not a table. See [Moving onto the skin, once](#moving-onto-the-skin-once) |
| `MoveToSkin(t)` | 5.6 | The one-time move: each key `FollowKeys(t)` names takes the skin's value in `t`, `font` `FONT_SKIN` (`"Skin font"`, never `"@skin"`, so the font picker and the host's own `get` read a value the picker offers), `outline` `FROM_SKIN`, `glowColorFromSkin` `true`. Answers how many it moved; 0 for a `t` that is not a table. Not once-guarded: the host runs it under its own per-profile record. See [Moving onto the skin, once](#moving-onto-the-skin-once) |
| `FOLLOW_FROM` | 5.6 | `{ font = "Ka0s Oxanium SemiBold", outline = "THICKOUTLINE", glowColorFromSkin = false }`: what `FollowKeys` compares against. Never mutate it |
| `MEANING` | 5.6 | Kind → its semantic token: `info` `sem.info`, `go` `sem.good`, `stop` `sem.bad`, `warn` `sem.warn`, `error` `sem.bad`. Never mutate it |
| `FROM_SKIN` | 5.6 | `"@skin"`, the Skin major's sentinel: the `outline` value that follows the skin, and a `font` value read as `"Skin font"` |
| `MigrateGlow(t)` | 3.4 | Rewrites a stored minor-2 `glow` choice in `t` as the minor-3 keys; answers whether it changed `t` (see [What changed at version 3.4](#what-changed-at-version-34-the-glow-behind-the-text-plan-row-l15)) |
| `GLOW_LEGACY` | 3.4 | The retired choice → the keys it reads as. Never mutate it |
| `New(d)` | 1 | A new instance (below). Raises without `d.db` |
| `DEFAULTS` | 1 | The settings' defaults (below), and the table a host **off the write route** seeds its profile with. A host on the route (`d.path`, from 2) seeds from `SchemaRows`' defaults instead: `DEFAULTS.texts` and `muted` are `{}` where the rows are one leaf per stock key, and `DEFAULTS.colors` are arrays where the rows' defaults are the host's shape (see [Adopting it](#adopting-it)). Never mutate it |
| `SETTINGS` | 1 | The setting keys `Get`/`Set` take, sorted |
| `PACKS` | 1 | `{ { key, folder, name }, ... }`: the bundled voice packs, in settings order: `male-arena-john` (the default), `female` (folder `female-kathleen`), `female-kristin`, `female-cori`, `female-bella`, `male` (folder `male-joe`), `male-john`, `male-norman` (eight from 3.4; two before), each with its `CREDITS.md` and license texts |
| `TTS`, `OFF` | 1 | `"tts"`, `"off"`: the two `voice` values that are not a pack |
| `KINDS` | 1 | `number`, `info`, `go`, `stop`, `warn`, `error` |
| `STOCK` | 1 | key → `{ text, kind, say }` for the 23 stock call-outs |
| `STOCK_ORDER` | 1 | The stock keys in display order |
| `LINES` | 1 | Every file a pack carries, without the extension: each stock key lower-cased, then `1` .. `20` (43) |
| `SOUND_EXT` | 1 | `".ogg"` |
| `MAX_FROM` | 1 | `20`: the longest countdown |
| `FONT_SKIN`, `FONT_GAME`, `FONT_DEFAULT` | 1 | `"Skin font"` (the `font` default from 5.6), `"Game default"`, `"Ka0s Oxanium SemiBold"` (**`Callout.lua` 4**; `"Ka0s Oxanium Bold"` to 3): from 5.6 not the default but the bundled face a Skin font draws with no owner, or while the owner ignores fonts |
| `FONT_FACES` | 1.2 | `{ "Ka0s Oxanium SemiBold", "Ka0s Oxanium Bold", "Ka0s Bebas Neue", "Ka0s Russo One" }` (**`CalloutSettings.lua` 5**; to 4 without SemiBold, Bold first): the faces the font row leads with, after the skin's and the game's |
| `OUTLINES` | 1 | `@skin` (from 5.6, first), `NONE`, `OUTLINE`, `THICKOUTLINE`, `MONOCHROME` |
| `GLOWS` | 1 | `off`, `soft`, `strong`: from 3.4 the retired choice's values, `GLOW_LEGACY`'s keys; no setting takes them |
| `ANIMS` | 1 | `slam`, `pulse`, `glow`, `blink`, `shake`, `none` |
| `CHANNELS` | 1 | `Master`, `SFX`, `Dialog` |
| `SIZE_MIN`, `SIZE_MAX` | 1 | `32`, `200` |
| `ALPHA_MIN`, `ALPHA_MAX` | 9.1.1.8 | `0.1`, `1`: the `alpha` setting's range |
| `TAG_SCALE_MIN`, `TAG_SCALE_MAX` | 9.1.1.8 | `0.2`, `1`: the `tagScale` setting's range |
| `FADE_MAX` | 9.1.1.8 | `2`: the longest end fade, in seconds (`fade`; 0 is no fade) |
| `STRATA` | 1 | `"FULLSCREEN"`: frame-layering-§1's T5 non-interactive screen alert (`SCREEN_ALERT`), mouse-transparent while locked, so it draws over the Blizzard Settings panel (`HIGH`) it is unlocked and tested from |
| `WIDTH` | 1 | `900`: the frame's width; its height is 1.5 × the size |
| `SETTINGS_STRINGS` | 1.1 | Every word the settings section shows, US English, keyed; a host overrides any through `opts.L` |
| `SETTINGS_TABS` | 1.1 | `look`, `sound`, `texts`: the three-tab shape's tabs, in order |
| `SETTINGS_SIDE_TABS` | 3.4 | `look`, `sound`: the one tab's side tabs, in order |
| `PLAY_COUNTDOWN` | 3.4 | `"countdown10"`: the Play list's "Countdown 10 to 1" choice, a value no stock key takes |

The stock keys: `READY`, `GO`, `START`, `STOP`, `WARNING`, `ERROR`, `DONE`, `FINISH`, `NEW_BEST`,
`PAUSE`, `RESUME`, `CANCELED`, `PULL`, `INTERRUPT`, `MOVE`, `DEFENSIVE`, `REBUFF`, `EXPIRING`,
`UPGRADE`, `TIME_UP`, `VICTORY`, `FAILED`, `LAST_TEN`.

### The stock texts

Each key's pack line is its lower-case name plus `SOUND_EXT`. `texts[key]` replaces what is shown,
never what is said; `muted[key]` silences it.

| Key | Shown | Kind | Said (text to speech) | Pack line |
|---|---|---|---|---|
| `READY` | READY | info | Ready | `ready.ogg` |
| `GO` | GO! | go | Go | `go.ogg` |
| `START` | START | go | Start | `start.ogg` |
| `STOP` | STOP | stop | Stop | `stop.ogg` |
| `WARNING` | WARNING | warn | Warning | `warning.ogg` |
| `ERROR` | ERROR | error | Error | `error.ogg` |
| `DONE` | DONE | info | Done | `done.ogg` |
| `FINISH` | FINISH | go | Finish | `finish.ogg` |
| `NEW_BEST` | NEW BEST | go | New best | `new_best.ogg` |
| `PAUSE` | PAUSED | warn | Pause (from 3.4; Paused before) | `pause.ogg` |
| `RESUME` | RESUME | info | Resume | `resume.ogg` |
| `CANCELED` | CANCELED | stop | Canceled | `canceled.ogg` |
| `PULL` | PULL | warn | Pull | `pull.ogg` |
| `INTERRUPT` | INTERRUPT | warn | Interrupt | `interrupt.ogg` |
| `MOVE` | MOVE | warn | Move | `move.ogg` |
| `DEFENSIVE` | DEFENSIVE | warn | Defensive | `defensive.ogg` |
| `REBUFF` | REBUFF | info | Rebuff | `rebuff.ogg` |
| `EXPIRING` | EXPIRING | warn | Expiring | `expiring.ogg` |
| `UPGRADE` | UPGRADE | go | Upgrade | `upgrade.ogg` |
| `TIME_UP` | TIME UP | stop | Time up | `time_up.ogg` |
| `VICTORY` | VICTORY | go | Victory | `victory.ogg` |
| `FAILED` | FAILED | error | Failed | `failed.ogg` |
| `LAST_TEN` | LAST TEN | warn | Ten seconds (from 3.4; Last ten seconds before) | `last_ten.ogg` |
| `1` .. `20` | the number | number | the number | `1.ogg` .. `20.ogg` |

### What is spoken

In this order, the first that applies: a `voice = false` (the spec's or `opts`') is silence; a stock
key in `muted` is silence; `voice = "off"` is silence; a custom spec's `sound` is played **exactly as
given** (a path or a FileDataID, on the player's channel, never joined to `soundsBase`); a number
above `speakFrom` is silence; `voice = "tts"` speaks the line's words (a stock key's *Said* column, a
number, a custom text's `text`); a pack plays the line's file. A custom text with no `sound` is
therefore spoken by text to speech and silent on a pack. With no `C_VoiceChat.SpeakText`, or no voice
in `GetTtsVoices()`, text to speech is silence, reported once; nothing stands in for it.

## The descriptor

| Field | Required | Meaning |
|---|---|---|
| `db` | yes | The host's settings table for this instance, or a getter answering it (read at every call, so a profile switch is followed; call `Apply` after one) |
| `name` | no | The frame's global name |
| `addon` | no | The consumer's addon folder name: where the voice packs and the bundled fonts are found |
| `vendorPath` | no | Where the payload sits inside the addon; `libs\LibKa0s` by default |
| `soundsBase` | no | The folder holding the packs, overriding the one `addon` implies |
| `skin` | no | A registered skin owner: the "Skin font" face and the drag strip's colors; from 5.6 every skin-following part of the look (the outline, shadow, glow and kind colors) and the text drawn through its `HudFont` |
| `label` | no | The drag strip's text; `"Call-out"` by default |
| `onClose` | no | From 5: a function. The drag strip's close mark (an X) is built and calls it, under pcall; the host hides or disables its call-out there and keeps its settings. Without it the strip has no X |
| `onSettings` | no | From 5: a function. What the drag strip's settings mark opens, under pcall. Without it the mark opens `OpenSettings(skin)`, the opener the host's launcher registered |
| `packs` | no | The pack folders the host ships, as its `LibKa0s sounds:` line names them (`{ "callout/male-joe" }`; the bare folder works too, and `{}` is none). `Voices()` offers only those, `Set("voice", …)` refuses any other pack, and a stored or default pack the host does not ship reads as the first pack it does, else `"off"`. Nil offers every `PACKS` row |
| `debug` | no | `debug(tag, msg)`, called under pcall with tag `"CALLOUT"` |
| `path` | no | From 2: the prefix the host registered `SchemaRows` under (`"callout."`). The default prefix for `SchemaRows` and `BuildSettings`; with `set`, the prefix every write is sent to |
| `set` | no | From 2: the host's write seam, `set(path, value) -> ok`. Needs `path`. A seam answering `false` is a refused write (`Set` and `SetColor` answer false and nothing applies); one that raises raises out of `Set`, and out of a drag only to the error handler |
| `colorEncode` | no | From 2: `colorEncode(r, g, b, a) -> stored`, the shape a color is written in and a color row's default is given in (above) |

## The settings

`Get(key)` answers the stored value, or the default when none is stored or the stored one is not
valid; an invalid stored value is never rewritten. `Set(key, value)` validates, writes and applies;
nil clears back to the default. From 2 both take the leaf keys `texts.<KEY>`, `muted.<KEY>` and
`colors.<kind>`. **Where the write lands** is the descriptor's choice: with `d.path` and `d.set` it is
`d.set(d.path .. key, value)`, a nil sent as the default (`""` for a text, `false` for a mute, the
kind's color in the host's shape, `DEFAULTS`' value otherwise), and the instance never writes
`d.db`; without them it is `d.db` itself, as at 1.2, a nil removing the key. On the route a whole
`texts` or `muted` table (1.2's form) is written as its leaves, since only they have rows: one
`d.set(d.path .. "texts." .. KEY, v)` per stock key, in `STOCK_ORDER`, a key the table leaves out
(or a nil table) sent as its default, so `Set("texts", t)` replaces the whole table exactly as off
the route. Every leaf is sent, and `Set` answers false when the seam refused any of them.

| Key | Default | Valid |
|---|---|---|
| `font` | `"Skin font"` (from 5.6; `"Ka0s Oxanium SemiBold"` at 4.5, `"Ka0s Oxanium Bold"` to 3.4) | any non-empty name: a LibSharedMedia face, a LibKa0s-Media-1.0 face, `"Skin font"` (or `"@skin"`, read as it) or `"Game default"`; a name nothing resolves falls back to `FONT_DEFAULT`, then the game's |
| `size` | `96` | 32 – 200 |
| `outline` | `"@skin"` (from 5.6; `"THICKOUTLINE"` before) | `OUTLINES` |
| `shadow`, `shadowX`, `shadowY` | `true`, `1`, `1` (from 4.5; `2`, `-2` to 3.4) | a boolean; −20 – 20: the stored shadow, drawn while `fontShadowFromSkin` is off (or with no owner) |
| `fontShadowFromSkin` | `true` (from 5.6) | a boolean: the skin's HUD text shadow |
| `numberColorFromSkin` | `true` (from 5.6) | a boolean: numbers in the skin's HUD text color, the Numbers swatch while off |
| `colors` | per kind (below) | through `GetColor` / `SetColor`, or the leaf `colors.<kind>` (from 2); a stored color is read with named keys or as an array |
| `glow` | `true` | a boolean (from 3.4; a stored `GLOWS` value reads through `GLOW_LEGACY`, and `Set` still takes one, written as its keys; `Get` answers the boolean): the halo behind the text |
| `glowIntensity`, `glowThickness` | `1`, `1` (from 4.5; `0.35`, `2` at 3.4) | 0.05 – 1, the halo's alpha; 1 – 6 px past the text on every side (from 3.4) |
| `glowX`, `glowY` | `1`, `-1` (from 4.5; `0`, `0` at 3.4) | −20 – 20 px, the halo's offset (from 3.4) |
| `glowCustom`, `glowColor` | `true`, `{ 0, 0, 0 }` (from 4.5; `false`, `{ 1, 1, 1 }` at 3.4) | a boolean; a color in either shape: the halo takes the swatch while on, else the kind's color (from 3.4) |
| `useClassColorGlow`, `glowColorFromSkin` | `false`, `true` (from 5.6; `false` before) | booleans: the player's class color, then the skin's glow color, win over the swatch (from 3.4) |
| `anim` | `"slam"` | `ANIMS` |
| `hold` | `1.5` | 0.2 – 10 seconds before a call-out fades |
| `alpha` | `1` (from 9.1.1.8) | 0.1 – 1: the call-out's opacity at its peak; the end fade runs from it |
| `tagScale` | `0.45` (from 9.1.1.8) | 0.2 – 1: the tag line's size over the word's |
| `fade` | `0.25` (from 9.1.1.8) | 0 – 2 seconds: the end fade's length; 0 hides the call-out at its hold's end |
| `point` | `{ "CENTER", "CENTER", 0, 180 }` | `{ point, relativePoint, x, y }` in UIParent's units, both anchors one of the nine region points; written by a drag (through `d.set` on the host's route, from 2) |
| `voice` | `"male-arena-john"` (from 3.4; `"female"` before) | a `PACKS` key, `"tts"` or `"off"`; a pack outside `d.packs` reads as the first pack in it, else `"off"` |
| `channel` | `"Master"` | `CHANNELS` |
| `speakFrom` | `5` | an integer 1 – 20: higher numbers are shown, not spoken |
| `ttsVoice` | `false` | false (the client's first voice) or a `voiceID` |
| `ttsRate`, `ttsVolume` | `0`, `100` | −10 – 10; 0 – 100 |
| `texts` | `{}` | stock key → the player's own text for it |
| `muted` | `{}` | stock key → `true`: that key shows without its voice (from 1.1) |

Default colors (from 5.6, Ka0s Default's `sem.*`): `number` white, `info` (0.3, 0.8, 1), `go`
(0.35, 0.8, 0.45), `stop` and `error` (1, 0.33, 0.33), `warn` (1, 0.5, 0). A meaning kind at its
default draws its owner's `MEANING` token; see [What changed at this version](#what-changed-at-this-version-the-look-follows-the-skin-sd-lk-97-batch-c-libka0s97).

## The instance

| Method | Meaning |
|---|---|
| `Countdown(spec)` | `spec = { endsAt, from, finish, onTick, onDone, tag }`. `from` is clamped to 1 – 20 (20 when nil); nothing shows while `ceil(endsAt - now)` is above it. At zero `finish` shows (a stock key, a number, a custom spec, or `false` for none; `"GO"` when nil) and `onDone()` is called once. `onTick(n)` is called as each number shows. Both run under pcall. A running countdown is replaced. A call-out already held on screen keeps its hold: it fades on its own schedule through a lead-in (`endsAt` more than `from` away), and the first number replaces it. Answers false while suspended or for a non-number `endsAt`. From 8.1.1.7 `tag` (a non-empty string) is drawn under every number and under the finish; a custom finish's own `tag` wins |
| `Cancel()` | Stops the countdown with no finish and no `onDone`, takes the call-out down. Answers whether one ran |
| `Running()` | `running, n`: whether a countdown runs and the number it shows (nil before its first) |
| `Show(what, opts)` | `what` is a stock key, a number 1 – 20 (or its string) or a custom `{ text, kind, sound, voice = false, hold, anim, key, tag }`. `opts` may carry `hold`, `anim`, `voice = false` and, from 8.1.1.7, `tag`: a non-empty string drawn as a smaller second line under the word, in its face and kind color, holding and fading with it, while a stock key keeps its voice line (preview-mode's toast and call-out bullet, WowAddonStandards v2.129.0). `opts.tag` overrides a custom entry's; anything that is not a non-empty string is ignored, and a present without a tag hides the line. It fades after its hold. Over a running countdown it shows until the next number, which replaces it and takes its hold with it: a Show never fades a number. Answers false for nothing to show, or while suspended |
| `Hide()` | Takes the call-out down now; a running countdown shows its next number |
| `Suspend()` / `Resume()` / `Suspended()` | The stand-down: cancels, hides, locks, and refuses Show and Countdown until Resume |
| `Get(key)` / `Set(key, value)` | The settings, above; the leaf keys from 2 |
| `GetColor(kind)` / `SetColor(kind, r, g, b)` | A kind's color as drawn (from 5.6 the skin's for numbers and for a meaning kind at its default); `SetColor(kind)` with no color clears it. From 2 the write is `colors.<kind>`'s, in the host's shape |
| `GetGlowColor(kind)` | From `Callout.lua` 3: `r, g, b`, the glow's color for a call-out of `kind`: class, skin, swatch or the kind's, as above |
| `Apply()` | Re-reads every setting onto the frame |
| `SetLocked(locked)` / `Locked()` | Unlocked, the frame takes the mouse, shows a sample (`READY`, silent) and the drag strip, and a drag writes `point`. Locked (the default, and not saved) it is mouse-transparent; a lock (or a `Suspend`) during a drag ends the move and writes `point`. The animations play on an inner content frame, so the frame and its strip never scale, shake or blink, and the strip ignores the frame's alpha |
| `ResetPosition()` | Clears `point` (on the host's route, writes the default point through `d.set`, from 2) |
| `Voices()` | The `voice` choices: `{ key, name }` for each pack the host ships (`d.packs`), then `tts`, then `off` |
| `TtsVoices()` | The client's voices, `{ voiceID, name }` each; empty without `C_VoiceChat` |
| `Frame()` | The frame, built on first use |
| `Stats()` | `built`, `shown`, `running`, `number`, `endsAt`, `key`, `text`, `kind`, `tag` (from 8.1.1.7: the current entry's tag, or nil), `awake` (the OnUpdate is armed), `suspended`, `locked`, `logged` |
| `Look()` | From 1.1: `{ font, size, flags, shadow, shadowX, shadowY, glow }`, the look the frame draws, the font resolved to a file path; from `Callout.lua` 3 `glow` is a boolean (it was the `GLOWS` string: a contract change) and `glowIntensity`, `glowThickness`, `glowX`, `glowY` join it; from 9.1.1.8 `alpha`, `tagScale` and `fade`. A fresh table |
| `Preview(what)` | From 1.1: `Show(what, { voice = false })`, `READY` by default: the look on the real call-out, silent |
| `TestCountdown(from)` | From 1.1: `Countdown{ endsAt = GetTime() + from, from = from }`, `from` 5 by default |
| `SettingsRows(opts)` | From 1.1: the section's path-less rows (below); `opts.tab` one tab's, `opts.L` the words, `opts.plain` without the text boxes |
| `SchemaRows(prefix, opts)` | From 3: the settings as schema rows under `prefix` (the descriptor's `path` when nil; raises with neither), and the named state's paths. `opts.L` the words, `opts.page` every row's `page`. See [The schema rows](#the-schema-rows) |
| `SettingsTabs(opts)` | From 1.1: three host tab entries for `RenderTabbedSchema`'s `opts.tabs` (below); `opts.prefix` (from 3) handed to each tab's build |
| `BuildSettings(parent, opts)` | From 1.1: builds the section into `parent` and answers its view (below); `opts.prefix` (from 3) |

## The settings section

`CalloutSettings.lua`, from 1.1. A consumer drops it into its own panel; it owns no page and no
SavedVariables. On the host's write route (from 3: `opts.prefix`, or the descriptor's `path`) every
row it draws carries its path and is written through the host's Options instance, so through the
host's seam; off it, every write is the instance's `Set` / `SetColor`, which reach the host's seam
too when the descriptor gives `set`, and the host's `db` otherwise.

### The one tab

From 4 the documented shape is **one host tab**, `SettingsTab(opts)`, beside
`SchemaRows(prefix, { texts = false })` in the host's schema. Drawn with the host's Options
instance (`BuildSettings(ctx, { options, layout = "side" })`), top to bottom:

1. **Preview**, an `O.Section` heading, over the preview block: Test countdown and Play, Text to
   play and Unlock to move, Reset position (as described under the three-tab shape below). From 4.5
   the block draws **no sample line**: the real call-out shows the look.
2. **The side tabs**, `O.SideTabs` (the host's Options at OptionsNav minor 7): a list on the left,
   **Look** and **Sound** (`SETTINGS_SIDE_TABS`, labeled `TAB_LOOK` and `TAB_SOUND`), and the
   selected tab's rows on the right, drawn by `O.RenderRows` with no tab heading. Look is the face
   rows, then "Glow" (a subgroup heading, from 3.4) and its rows, then "Colors" (a subgroup heading)
   and one swatch per kind; Sound is the Sound rows of the
   table below. The selected tab is session state per instance (Look until another is picked, never
   saved), and a click re-renders the page through its renderer, refused in combat.

No stock text is drawn: the words and mutes are the host's. An Options copy without `O.SideTabs`
(before OptionsNav minor 7) draws Look and Sound one under the other, each under its heading. The
plain build (no `opts.options`) draws the preview block's buttons and rows (from 4.5 with no sample
line), then Look (its colors in it) and Sound, each under its heading. The view adds
`layout = "side"`, `side` (the selected tab's key) and `sideTabs` (the list's entry buttons), and
`rows` is the selected tab's; from 4.5 its `preview` is nil.

On the host's route every row carries its path, as below. With `texts = false` the stock texts'
rows are not in the host's schema, so the instance's `Set("texts.<KEY>", ...)` and
`Set("muted.<KEY>", ...)` are refused by the host's seam and store nothing: the words are the
defaults, and a host's own words go per call through `Show` with a custom text. A host registering
`SchemaRows(prefix)` without `texts = false` may still draw the one tab: the text and mute rows are
then registered, settable through the instance's `Set` and reachable by `/<slash> set`, but not
drawn.

### The schema rows

`SchemaRows(prefix, opts)`, from 3, answers the settings as **schema rows** shaped for
`LibKa0s-Schema-1.0` and `LibKa0s-Options-1.0`, for the host to register in its own schema
(`NS.Schema`, its `AddRows`) under the prefix it chooses, so its AceDB defaults, its panel, its
`/<slash> get|set|list|reset` and its boot check all cover them (`architecture-§5`):

| Field | What it holds |
|---|---|
| `path` | `prefix .. key`: `callout.size`, `callout.colors.go`, `callout.texts.READY`, `callout.muted.STOP` |
| `key` | The instance's key (`size`, `colors.go`), which `Get` and `Set` take |
| `type` | `bool`, `number`, `string` or `color`, the four Options widget types `Validate` accepts by default |
| `default` | What the instance reads with nothing stored: `DEFAULTS`' value for every scalar; `""` for a stock key's text and `false` for its mute (what `DEFAULTS`' empty `texts` and `muted` read as); a kind's `DEFAULTS` color in the host's shape (`d.colorEncode`'s, else `{ r, g, b, a = 1 }`); the voice's, the first pack the host ships when `DEFAULTS.voice` is not among them, else `"off"` |
| `validate(v)` | The instance's own rule for the key (the same one `Set` applies), a pack outside `d.packs` refused |
| `normalize(v)` | A stock key's text only: trimmed |
| `onChange()` | The instance's `Apply()`, so a write by path, from the panel, the slash command or a reset, reaches the frame |
| `min`, `max`, `step` / `values` | A number row's bounds, or a list's `{ value, text }` choices. The voice's and the text to speech voice's are functions, read when drawn: the packs the host ships, then `tts` and `off`; the client's voices, led (when it lists any) by `{ value = false, text = "Default (<first voice>)" }` (`SETTINGS_STRINGS.TTS_VOICE_DEFAULT`), so the stored default names the voice it speaks. The font row's is the `Ka0sMedia_Font` picker's list, a function as before |
| `get` | A color row's; no row has a `set`. (The font row shows a stored `"@skin"` as `"Skin font"` through `skinValue`, from 5.6, not a `get`: the Options engine reads a path row through the descriptor and honors only `skinValue` over it.) A color row's is the kind's stored color (from 5.6 never the skin's it may draw in), either stored shape, answered in the host's shape (`d.colorEncode`'s, else `{ r, g, b, a = 1 }`). `Schema.Get` answers through it, so a color a 1.2 instance stored as an array still reaches the host's swatch as its own color and a default color reads as the default; a write still stores through the host's seam |
| `label`, `tooltip`, `group`, `subgroup`, `tab`, `startsLine`, `disabledIf`, `dialogControl`, `hasAlpha` | The panel's: `group` is the tab's word (Look, Sound, Texts), `subgroup` the Texts tab's two (Colors, Stock texts), `disabledIf` a predicate |
| `page` | `opts.page`, when given |

Every setting a control chooses has one: the twenty-three settings of `SETTINGS` other than `point`,
`texts` and `muted` (from 3.4 the glow's eight new keys among them, `glowColor` a color row whose
`get` and `default` are in the host's shape, as a kind's), the six kinds' colors and, per stock key,
its text and its mute (23 each).
With `opts.texts = false` (from 4) the text and mute rows are left out and the color rows carry
`tab = "look"` (their `group` the Look word): the one tab's shape. The
text to speech rows are among them whatever the client lists. Last come the preview block's two
**session rows**, `prefix .. "play"` (the text Play shows, default `GO`; from 4 also `PLAY_COUNTDOWN`) and `prefix .. "unlocked"`
(Unlock to move, default `false`): `sessionOnly`, each storing through its own `get` / `set` (the
session pick, `SetLocked`), never in the profile, marked `preview = true`.

**The second answer, `{ prefix .. "point" }`,** is the call-out's **named non-setting state**
(`architecture-§5`): the drag's saved position, which only a drag determines and Reset position puts
back (a reset chooses nothing). No control sets it, so it has no row; the instance writes it through
`d.set` like everything else, and the host either lists it in its Schema's `writeThrough` (stored
raw, logged and announced) or stores it in its own seam, and names it in its Settings Schema with
its owner and its two writers, the drag-stop and `ResetPosition`.


**With the host's Options instance** (`opts.options`), `parent` is a page ctx (what `CreatePanel`
answers, or the ctx a host tab's `render` is handed). **On the host's route** (from 3) the rows are
the schema rows above, each carrying its path: the Options instance reads each with its descriptor's
`get(path)` and writes it with `set(path, v)`, so the host's helper validates, stores, runs the row's
`onChange` (the instance's `Apply`) and announces, and the panel refresh that follows repaints the
preview. The rows drawn are the ones `SchemaRows` answers, so the host must have registered them; a
text to speech row is drawn only while the client lists a voice, as before. **Off it** the rows are
ordinary **path-less schema rows** (Options' W15 arm: each is read with `row.get()` and written with
`row.set(v)`, which call the instance). Either way they are drawn by `O.RenderRows`, so every control is the panel's own dropdown, slider, checkbox,
edit box or color swatch, in the host's skin and under its combat lock. The font row is the one media
picker, `Ka0sMedia_Font` (options-ui-§23), offering "Skin font", "Game default", then `FONT_FACES`
(the default always, Bebas Neue and Russo One when LibSharedMedia lists them, or without it when
the Media copy ships them; from 1.2), then every other LibSharedMedia face (every LibKa0s-Media-1.0 face without it),
sorted. **Off the route** a color swatch's `get` answers both
color shapes, `{ r, g, b, a, [1], [2], [3], [4] }`, and its `set` reads either, so the host's
`colorDecode` / `colorEncode` pair does not matter there. **On the route** the swatch is the host's:
it reads through the descriptor's `get(path)` (the color row's `get`, in the host's shape) and decodes
with the host's `colorDecode`, and it writes what the host's `colorEncode` makes through the seam. So
there the codec does matter: `colorDecode` must read the shape `d.colorEncode` writes (the named
shape when it is not given), and the host passes its Options codec's encoder as `d.colorEncode`.

`opts.tab` (`"look"`, `"sound"` or `"texts"`) draws one tab with no heading of its own, in either build; without it
the three draw one under another, each under its heading. Options-ui-§13 puts sections on tabs, so a
host normally passes `SettingsTabs(opts)` to `RenderTabbedSchema` as host tabs: `{ key, label,
tooltip, before, render }` each, keyed `opts.keyPrefix .. tab` (`"callout."` by default), `before`
copied from `opts.before`, `render(ctx)` calling `BuildSettings(ctx, { options, tab, L })`.

**Without one**, `parent` is a frame and the section is built of plain frames, one line each: a
check button for a toggle, a value between - and + buttons for a number, a button stepping through
the choices for a list, a swatch opening the client's `ColorPickerFrame` (when it has
`SetupColorPickerAndShow`) for a color. The per-key text boxes are the Options build's alone. From
5.6 the plain build is documented as **exempt** from skinning (the owner's U-3): stock templates
nothing paints, a fallback for a host with no Options instance, which no Ka0s host may use.

**Over each tab**, in either build: the **preview**, a sample line (`5  GO!  STOP`, each word in its
kind's color) in the chosen face, outline and shadow at the chosen size up to 64, repainted on every
write (a refresher in the page's `refreshers`), which the one tab's layout does not draw (from 4.5),
with one `O.ROW_VSPACER` gap under it in the Options build (from 7.1.1.7);
**Test countdown** (`TestCountdown()`, 5 to GO! on the
real call-out); **Play**, which shows the stock text picked in **Text to play** (session state, `GO`
until another is picked, never saved) with its voice, or, with "Countdown 10 to 1" picked (the list's
first choice, from 4), counts the real call-out down from 10 to 1 with no finish; **Unlock to move** (`SetLocked`, never saved);
and **Reset position** (`ResetPosition`).

| Tab | Rows |
|---|---|
| Look | Font, Size, Opacity and Tag line scale (from 9.1.1.8, a line of their own, each a percent), Outline (led by From skin from 5.6), Shadow, Use the skin's shadow (from 5.6; Shadow and its offsets are disabled while it is on), Shadow X offset, Shadow Y offset (disabled with no shadow), Animation, Hold, Fade-out duration (seconds, 0 = no fade) (from 9.1.1.8, opening its line); then (from 3.4, where 2.3 had a Glow choice after Outline) the **Glow** subgroup in AuraMaster's two columns: Glow behind the text and Glow color; Color (the swatch) and Use class color, options-ui-§17's adjacent pair, neither ever dimmed; Use the skin's color; Intensity (a percent) and Thickness (px); X offset and Y offset. Every Glow row but the toggle and the pair is disabled while the glow is off. The plain build shows Intensity as a percent |
| Sound | Voice, Sound channel, Speak numbers from; with a client that lists a text to speech voice, Text to speech voice, Speech rate, Speech volume (disabled unless the voice is text to speech, and absent with no voice listed) |
| Texts | Colors: one swatch per kind, from 5.6 Use the skin's color beside Numbers. Stock texts: per key, a text box for the player's own words (empty is the stock text) and **Mute** (the `muted` setting) |

**The view** `BuildSettings` answers: `kind` (`"options"` or `"plain"`), `rows`, `preview` (the
Label or FontString; nil in the one tab's layout from 4.5, which draws no sample line), `prefix` (the Options build's, nil off the host's route; from 3), and for the plain build `controls` (`{ row, control, sync }` each), `refresh`
and `height`. It answers nil with no `parent` to build into (a plain build needs a frame), for an
unknown `opts.tab` or (from 4) `opts.layout`, or, with `opts.options`, when the instance lacks one of `EnsureScroll`, `TextRow`,
`InlineButtonPair` and `RenderRows` or its `EnsureScroll` answers no scroll for `parent`.

**Words.** `SETTINGS_STRINGS`, overridden key by key through `opts.L`, read with rawget (a Ka0s
locale table answers an unknown key with the key). A stock key's own word is its `STOCK` text.

## The voice packs and the sound declaration

The packs ship in the payload at `media/sounds/callout/<folder>/`, each folder holding exactly
`LINES` as `.ogg` (43 files) beside its own `CREDITS.md` and license texts:

| `voice` key | Folder | Voice | Licenses in the folder |
|---|---|---|---|
| `male-arena-john` | `male-arena-john` | Piper `en_US-john-medium`, US English, processed into an arena-announcer sound (pitch, EQ, compression, reverb) | `LICENSE-PUBLIC-DOMAIN.txt` (LibriVox source) |
| `female` | `female-kathleen` | Piper `en_US-kathleen-medium`, US English | `LICENSE-CC0-1.0.txt`, `LICENSE-CC-BY-4.0.txt` (the base model's Hi-Fi TTS data, credited in `CREDITS.md`) |
| `female-kristin` | `female-kristin` | Piper `en_US-kristin-medium`, US English | `LICENSE-PUBLIC-DOMAIN.txt` (LibriVox source) |
| `female-cori` | `female-cori` | Piper `en_GB-cori-high`, British English | `LICENSE-PUBLIC-DOMAIN.txt` (LibriVox source) |
| `female-bella` | `female-bella` | Kokoro-82M v1.0 `af_bella`, US English | `LICENSE-Apache-2.0.txt` (the model), `LICENSE-CC-BY-4.0.txt` (SIWIS in its training data; Koniwa, CC BY 3.0, credited by its license's URI in `CREDITS.md`) |
| `male` | `male-joe` | Piper `en_US-joe-medium`, US English | `LICENSE-CC0-1.0.txt` |
| `male-john` | `male-john` | Piper `en_US-john-medium`, US English | `LICENSE-PUBLIC-DOMAIN.txt` (LibriVox source) |
| `male-norman` | `male-norman` | Piper `en_US-norman-medium`, US English | `LICENSE-PUBLIC-DOMAIN.txt` (LibriVox source) |

A `LICENSE-<id>.txt` is a license's own text. A public-domain source has no license text to carry,
so its pack carries `LICENSE-PUBLIC-DOMAIN.txt` in that place instead: a status note naming the
source, why it is in the public domain, and where its author says so. `female-bella`'s
`CREDITS.md` records the owner's acceptance (2026-11-14) of its training-data caveat.

`media/sounds/` is the second carve-out from whole-folder vendoring (`library-stack-§7`, *The sound
subset*; kit revision 55). A consumer declares the packs it ships in one line of its root
`CLAUDE.md`, **directly under its `LibKa0s icons:` line**, in one of three forms:

```text
LibKa0s sounds: none.
LibKa0s sounds: all.
LibKa0s sounds: callout/female-kathleen, callout/male-joe.
```

The eight pack names a list may carry, from v1.100.0: `callout/male-arena-john`,
`callout/female-kathleen`, `callout/female-kristin`, `callout/female-cori`, `callout/female-bella`,
`callout/male-joe`, `callout/male-john`, `callout/male-norman`.

**No line means none.** A consumer that keeps only some packs offers only those by passing the same
folders as `d.packs`: `Voices()`, and through it the settings section's Voice row, then lists only
those, and a pack outside them is never played. Without `d.packs` every `PACKS` row is offered, and
a pack the copy does not carry is silence, reported once per file through `d.debug`. `tools/prune-icons.lua` prunes `media/sounds/` to the line after the icons, and
`testkit/vendor_sync.lua` holds the consumer's copy to it, credits and licenses included. A pack
under a license that makes attribution a condition is credited in the consumer's README as its
`CREDITS.md` states.

## Adopting it

A host keeps when to speak, its custom texts and every string; the instance keeps the frame, the
look, the voice and the settings rows. A sketch, Ka0s Combat Trail's race countdown:

```lua
local _, NS = ...
-- modules/RaceCountdown.lua: the race countdown on LibKa0s-Callout-1.0 (library-stack-§7).
local Callout = LibStub and LibStub("LibKa0s-Callout-1.0", true)
-- NS.CalloutStub (the degradation stub below) is defined before this file runs.

NS.Callout = Callout and Callout:New({
    name = "CombatTrailCallout", addon = "CombatTrail", skin = "CombatTrail",
    packs = { "callout/male-joe" },   -- its CLAUDE.md line: LibKa0s sounds: callout/male-joe.
    db = function() return NS.addon.db.profile.callout end,
    -- The write route (from 2): every write, the drag's point included, is NS.SetByPath("callout." .. key, v).
    path = "callout.", set = function(path, value) return NS.SetByPath(path, value) end,
    colorEncode = function(r, g, b, a) return { r = r, g = g, b = b, a = a or 1 } end,   -- the Options codec's
    debug = function(tag, msg) NS.Debug(tag, msg) end,
}) or NS.CalloutStub   -- defined first: nil here would leave NS.Callout nil

-- settings/Schema.lua: the rows join the host's schema, so its panel, its /ct get|set|list|reset
-- and its boot check all cover them. The drag's point joins the Schema descriptor's writeThrough
-- and is named in docs/schema.md as non-setting state. `writeThrough` is read once, at the
-- Schema's :New, so its list names "callout.point" there: the second answer below, which a suite
-- holds the host's list to.
local rows, named = NS.Callout:SchemaRows("callout.", { page = "race", texts = false })
NS.RegisterSchemaRows(rows)

-- defaults/Profile.lua: the AceDB defaults for profile.callout come from the ROWS, before
-- AceDB:New, never from Callout.DEFAULTS (the off-route seed): its texts and muted are {} where the
-- rows are one leaf per stock key, and its colors arrays where the rows' are the host's shape.
-- Seeded from DEFAULTS, Validate's defaultsRoot reports the 46 text and mute paths missing and
-- the reset count reads the six colors as changed. The point is seeded from DEFAULTS.point.
for _, r in ipairs(rows) do
    if not r.sessionOnly then LibStub("LibKa0s-Schema-1.0").Write(NS.defaults.profile, r.path, r.default) end
end
LibStub("LibKa0s-Schema-1.0").Write(NS.defaults.profile, named[1], Callout.DEFAULTS.point)

-- The race clock and the call-out read the same endsAt, so they never disagree.
local endsAt = GetTime() + 10
NS.Callout:Countdown{ endsAt = endsAt, from = 10, finish = "GO", onDone = NS.StartRace }
```

The settings page passes `NS.Callout:SettingsTab({ options = O, prefix = "callout." })` to
`RenderTabbedSchema` (`opts.tabs = { tab }`, from 4) beside `SchemaRows("callout.", { texts = false })`
above, and groups every row under the tab's key (`"callout"`); the three tabs of
`SettingsTabs({ options = O })` (or `BuildSettings(ctx, { options = O, tab = "look" })` from a tab's
own render) still work; with the descriptor's
`path`, every row it draws is one of the registered rows above, written through `NS.SetByPath`.
A host that adopted 1.2's route (no `path`, no `set`) keeps working unchanged, and is not conforming
until it takes this one: its settings have no rows and its writes go around its helper. The host's stand-down
calls `Suspend()` and its return `Resume()`; its profile change calls `Apply()`. The `addon` field is
what finds the packs and the bundled faces under `Interface\AddOns\<addon>\libs\LibKa0s\`.

### Moving onto the skin, once

From 5.6 the defaults follow the skin, and a profile that never stored a look value follows with no
step: AceDB stores no value equal to its default, and a host seeding from the rows gets the new
defaults. Only a value a host wrote into profiles at a 4.5 default (a migration step, a copied
table) stays behind, and moves **once**, from a step under the host's own per-profile record (not
`skin.fullSkinReset`, already true wherever the v1.85.0 step ran, so `Skin.FollowOnce` with it
moves nothing):

```lua
-- Combat Trail's step (core/Database.lua), once per profile, from Database:Init and OnProfileChanged.
-- The library table, not the host's degraded stub: guard on it (nil without LibKa0s).
local Callout = LibStub and LibStub("LibKa0s-Callout-1.0", true)
if Callout and type(profile.callout) == "table" then Callout:MoveToSkin(profile.callout) end
```

`Callout:FollowKeys(profile.callout, "callout.")` names the same keys as paths (e.g.
`{ "callout.font", "callout.outline" }`), for a host that logs or checks the move first. Do not hand
that list to `Skin.ResetToSkin`: it would store `"@skin"` for the face, which draws as the Skin font
and shows as it in the font row, but which the picker does not offer and a host's own `get` answers
verbatim.

The list, in order, each named only while `t` holds its `FOLLOW_FROM` value: **`font`** at
`"Ka0s Oxanium SemiBold"` (written `"Skin font"`, `FONT_SKIN`), **`outline`** at
`"THICKOUTLINE"` (written `"@skin"`), **`glowColorFromSkin`** at `false` (written `true`). Nothing
else moves: the shadow and number companions are new keys no profile stored, a meaning kind's stored
4.5 default already reads as following, and a value the player picked stays.

### The degradation stub

A host that degrades without the library (anti-pattern #47) stubs the **instance**, in a file that
loads before the one calling `New` (the `or NS.CalloutStub` above reads it there):

```lua
NS.CalloutStub = {
    Countdown = function() return false end, Cancel = function() return false end,
    Running = function() return false, nil end, Show = function() return false end,
    Hide = function() end, Suspend = function() end, Resume = function() end,
    Suspended = function() return false end, Get = function() return nil end,
    Set = function() return false end, GetColor = function() return 1, 1, 1 end,
    GetGlowColor = function() return 1, 1, 1 end,
    SetColor = function() return false end, Apply = function() end, SetLocked = function() end,
    Locked = function() return true end, ResetPosition = function() end,
    Voices = function() return {} end, TtsVoices = function() return {} end,
    Frame = function() return nil end, Look = function() return {} end,
    Preview = function() return false end, TestCountdown = function() return false end,
    SettingsRows = function() return {} end, SchemaRows = function() return {}, {} end,
    SettingsTabs = function() return {} end, SettingsTab = function() return nil end,
    BuildSettings = function() return nil end,
    Stats = function() return { built = false, shown = false, running = false, awake = false,
        suspended = false, locked = true, logged = 0 } end,
}
```

From 3 the instance has `SchemaRows`, so a stub written against 1.2 gains it; from 4 it has
`SettingsTab` too, and from `Callout.lua` 3 `GetGlowColor`. Pin it with
`T.assertSurfaceParity(liveInstance, NS.CalloutStub, "Callout instance")`;
`members-5.6.json` lists the lib-level surface, which a host reads through `Callout:New` and the
constants above.

## What is not here

- **No queue.** A Show replaces what is on screen.
- **No per-call channel or volume.** One channel per instance, the player's.

## Vendoring

Whole-folder, exactly as every other major in this payload, then the declaration-driven prune:

```sh
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
lua tools/prune-icons.lua <Addon>        # media/icons/ and media/sounds/ to the CLAUDE.md lines
```

`Callout.lua`, `CalloutRoute.lua`, `CalloutSound.lua` and `CalloutSettings.lua` are entries in
`LibKa0s.xml`, after `Toast.lua`, in that order, so the whole-folder copy brings them in with no
load-list change in the host.

**Consumer census.** Not measured: the major is new at v1.96.0, after the v1.83.0 stamp of
[`CONSUMERS.md`](../CONSUMERS.md). Ka0s Combat Trail is its one planned consumer (LibKa0s#85); every
export's verdict is *zero — planned at v1.96.0* until the next re-run.
