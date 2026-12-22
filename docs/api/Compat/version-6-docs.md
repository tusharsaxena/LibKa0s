# `LibKa0s-Compat-1.0` — version 6

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Compat surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Compat-1.0` |
| Files and minors | `Compat.lua` minor **6** |
| Shipped in | v1.110.0 |
| Status | **Current** |
| Supersedes | [version 5](./version-5-docs.md) (v1.109.0) — seventeen members, with no container groups and no bank readers. |
| Superseded by | — |
| Confirm in-game | `LibStub("LibKa0s-Compat-1.0").MODULES` → `{ Compat = 6 }` |

## What changed at this version: the container groups and bank readiness (`K101-LK-01`)

`Compat.lua` moves 5 -> **6** and gains five functions and one table, [LibKa0s#101](https://github.com/tusharsaxena/LibKa0s/issues/101) (Ka0sAddonsCommonTasks `docs/2026-11-22-LIBKA0S_101_CONTAINER_READER/`). BankLedger, LootHistory and OutfitterReborn each carried their own copy of the container groups and the bank-readiness reads, and the copies had drifted. This version is the one copy; [The container groups and the bank (minor 6)](#the-container-groups-and-the-bank-minor-6) is the whole contract.

- **`ContainerGroups()`**: `{ bags, bank, accountBank }`, sorted, de-duplicated ids matched by anchored, case-sensitive `Enum.BagIndex` member names, never numbers. The row is a per-client declaration picked by `ClientKey()`: the keyring is in the bags on WoW Forever only, and the account bank is declared on Retail only. With no `Enum.BagIndex` the bags are `{ 0, 1, 2, 3, 4, 5 }`.
- **`CONTAINER_PATTERNS_BY_CLIENT`**: the pattern table, published so a consumer's suite can pin it. A copy: writing to it changes no answer.
- **`CanViewCharacterBank()`**: three-valued, nil when the build cannot tell.
- **`NumPurchasedBankTabs(bankTypeName)`** and **`BankerKind(interactionType)`**: their enums read by name.
- **`UnreadyBankContainers(shape, memory, purchased)`**: pure. The ids that read 0 after reporting slots, or, with no memory, the marker `{ short = true, answering = n, purchased = p }` when fewer containers answer than tabs were bought.
- **What a host owes.** Nothing, until it adopts. A suite that pins `Compat.MINOR` or `MODULES.Compat` at 5 re-pins it at 6. A host whose gate calls `Kit.assertSurfaceParity(NS.Compat, "LibKa0s-Compat-1.0", ignore)` fails parity on the six new members until it wires them or adds them to `ignore` ([the gate](#how-a-host-wires-it)); that is the intended pressure. A host degradation stub that mirrors this major owes the six functions at their absent values ([The absent table](#the-absent-table)).

## What changed at version 5: one citation (`FU-LK-REL`)

**Comment-only; no member or behavior change.** `Compat.lua` moves 4 -> **5** so a corrected copy wins the LibStub race. WowAddonStandards v2.117.0 split its quirks catalog per client and moved the WoW Forever two-word names entry out of client-quirks-§5 into **forever-quirks-§4** (*Names and realms*); the character-identity section's comment cited the old place and now cites the new one. The seventeen members, their ladders and their absent values are version 4's exactly.

- **What a host owes.** Nothing. A suite that pins `Compat.MINOR` or `MODULES.Compat` at 4 re-pins it at 5.

## What changed at version 4: character identity (`W1-LK-02`)

`Compat.lua` moves 3 -> **4** and gains four members, the owner's ruling of 2026-11-08 (Ka0sAddonsCommonTasks `docs/2026-11-07-WOW_FOREVER_PORT_STEP5/W1_FOREVER_NAME_PROBE.md`; standard forever-quirks-§4, client-quirks-§5 until v2.117.0). Where names are unique per region (WoW Forever, `RegionalUniqueNamesEnabled()` true), `UnitName` answers the **surname** as its second value, where Retail answers the realm. A character there is its first name and surname together, and its realm is its ruleset. The four mirror AceDB-3.0 minor 40's key block exactly, so an addon's own keys agree with its profile keys. Each decides by feature detection, never by client (clients-§3).

- **`RegionalNames()`**: whether `RegionalUniqueNamesEnabled()` exists and answers true.
- **`UnitCharacterName(unit)`**: with regional names, `"First Surname"` and a nil realm (the name alone for a unit with no surname). Otherwise `UnitName`'s own two returns. A secret part is never concatenated: the name comes back untouched, with a nil realm.
- **`CharacterKey()`**: AceDB 40's `db.keys.char`. That is `"First Surname"` with regional names, else `"Name - Realm"`, read through `UnitNameUnmodified` (or `UnitName` where it is absent).
- **`RealmKey()`**: AceDB 40's `db.keys.realm`. With regional names it is the ruleset from `C_GameRules`, in AceDB's order (`Hardcore`, `RP-PvP`, `RP`, `PvP`, `PvE`), else `GetRealmName()`.
- **What a host owes.** A host's degradation stub that mirrors this major owes the four, at their absent values (*Moving to version 4* in the version 3 document).

## What changed at version 3: `{ "both" }` (`WFP-RV2-LK`, final-review M-1)

`Compat.lua` moves 2 -> **3**. No member is added or removed.

- **`ForClient({ "both" })`** answers true on every client, as the bare string `"both"` and nil do. `"both"` is a valid token inside an array (`{ "retail", "both" }` is also true everywhere), so a host that follows `clients-§4`'s wording, "retail, forever or both", no longer breaks its own registration. An unknown token still raises, from any client and before any match.
- **What a host owes.** Nothing.

## What this major is

**The version-variant client readers that two or more Ka0s addons wrote the same way, plus the
secret-value seam every guard has to ask before it compares.** Twenty-two stateless functions
and one published table: four client helpers (minor 2), six readers over APIs Blizzard has already
moved once (`C_Spell` in 11.0, `C_SpecializationInfo` in 12.0), three guards over 12.0's own secret
tests (`issecretvalue`, `canaccessvalue`), four character-identity readers (minor 4), and the
container groups, four bank readers and their pattern table (minor 6). No state, no frames, no
events, no addon framework.

Nine addons carry a `core/Compat.lua`, and AuraMaster and MultiMeters also carry a
`core/Secrets.lua`. Most of those files are honestly addon-specific. The shapes here were written two
to four times each, and the copies had drifted. Two addons read the deprecated `GetSpellInfo`
global's rank as the icon. One compared a possibly-secret spell name with `""`, which raises in
combat. One read a legacy `isEnabled` of `0` as enabled. This major is the one copy, with each of
those resolved in writing below.

**It is deliberately narrow.** The wide extraction (the union of the nine files) was measured and
rejected, and `LibKa0s/Env.lua`'s header still says so; that record stays true. A member is here only
when two or more addons have a production caller for it and every copy agrees on what the right
answer is (`library-stack-§7`). What was considered and left out is under
[What is not here](#what-is-not-here).

Depends on LibStub and `LibKa0s-Core-1.0` (minor 1 or newer), and on no addon framework. **No Core
member is called.** The gate is there so that a host holding a partial payload gets every module
absent rather than a working half.

## Lib-level surface

Read straight off the LibStub table. Every function is stateless; `CONTAINER_PATTERNS_BY_CLIENT` is the one data member.

| # | Name | Since | Returns (arity) | Ladder | All rungs absent | Bad input |
|---|---|---|---|---|---|---|
| 1 | `IsSecret(v)` | 1 | `boolean` (exactly 1) | `issecretvalue(v)`, normalized to a boolean | `false` | none; any value, `nil` included |
| 2 | `CanAccess(v)` | 1 | `boolean` (exactly 1) | `canaccessvalue(v)`, normalized; else `not IsSecret(v)` | `true` | none |
| 3 | `IsSafeKey(v)` | 1 | `boolean` (exactly 1) | `false` for a secret (IsSecret, **not** CanAccess); else `v ~= nil` | `v ~= nil` | none |
| 4 | `GetSpellInfo(id)` | 1 | hit: `name, iconID, castTime, minRange, maxRange, spellID` (exactly 6); miss: `nil` (exactly 1) | `C_Spell.GetSpellInfo(id)` flattened, authoritative; else the global `GetSpellInfo(id)` **remapped** from its real shape `name, rank, icon, castTime, minRange, maxRange, spellID` (rank dropped) | `nil` | not a number or string → `nil`, no rung called |
| 5 | `GetSpellName(id)` | 1 | `string` or `nil` (exactly 1; may be a secret string) | `C_Spell.GetSpellName(id)` → `C_Spell.GetSpellInfo(id).name` → the global `GetSpellInfo(id)`'s first return. **The first rung that answers wins**: a secret (returned untouched) or a plain non-empty string answers; `nil` or plain `""` falls through | `nil` | not a number or string → `nil`, no rung called |
| 6 | `GetSpellTexture(id)` | 1 | file id or `nil` (exactly 1; the client's second return, `originalIconID`, is dropped) | `C_Spell.GetSpellTexture(id)`, authoritative; else the global `GetSpellTexture(id)` | `nil` | not a number or string → `nil`, no rung called |
| 7 | `GetSpellCooldown(id)` | 1 | `startTime, duration, isEnabled, modRate, isActive` (**always** exactly 5) | Modern: `C_Spell.GetSpellCooldown(id)`; a `nil` info is the inert tuple; else `startTime or 0, duration or 0, isEnabled ~= false, modRate or 1, isActive == true`. Legacy: `s, d, e, m = GetSpellCooldown(id)` → `s or 0, d or 0, (e ~= false and e ~= 0), m or 1, active`, where `active` is `d > 0` asked only when `d` is a plain, non-secret number | `0, 0, false, 1, false` | not a number or string → the inert tuple, no rung called |
| 8 | `GetSpecialization()` | 1 | `number` or `nil` (exactly 1) | `C_SpecializationInfo.GetSpecialization()`, authoritative; else the global `GetSpecialization()` | `nil` | — |
| 9 | `GetSpecializationInfo(index)` | 1 | the rung's **own returns, unmodified and variable in count** (client: `specID, name, description, icon, role, primaryStat, ...`); `nil` (exactly 1) on no answer | `C_SpecializationInfo.GetSpecializationInfo(index)`, authoritative; else the global `GetSpecializationInfo(index)` | `nil` | `nil` or `false` index → `nil`, no rung called |
| 10 | `IsForever()` | 2 | `boolean` (exactly 1) | `WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT`, both read bare at call time | `false` | none |
| 11 | `IsRetail()` | 2 | `boolean` (exactly 1) | `WOW_PROJECT_MAINLINE ~= nil and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE and not IsForever()` | `false` | none |
| 12 | `ClientKey()` | 2 | `"retail"`, `"forever"` or `nil` (exactly 1) | `"forever"` if `IsForever()`, else `"retail"` if `IsRetail()` | `nil` | none |
| 13 | `ForClient(clients)` | 2 | `boolean` (exactly 1) | `clients` is `nil` (both), `"both"`, or an array of `"retail"` / `"forever"`: true when `ClientKey()` is listed; with no client, true only for `nil` or `"both"` | `true` for `nil` | an unknown token raises `ForClient: unknown client "<x>"`, from any client, before a match is looked for |
| 14 | `RegionalNames()` | 4 | `boolean` (exactly 1) | `RegionalUniqueNamesEnabled() == true`, read bare at call time | `false` | none |
| 15 | `UnitCharacterName(unit)` | 4 | `name, realm` (exactly 2) | regional names: `UnitName(unit)`'s two returns joined by a space, realm `nil`; else `UnitName(unit)`'s two returns | `nil, nil` | a nil unit: `nil, nil` |
| 16 | `CharacterKey()` | 4 | `string` or `nil` (exactly 1) | regional names: `UnitNameUnmodified("player")` joined by a space; else `name .. " - " .. GetRealmName()` | `nil` | none |
| 17 | `RealmKey()` | 4 | `string` or `nil` (exactly 1) | regional names: the `C_GameRules` ruleset; else (or without `C_GameRules`) `GetRealmName()` | `nil` | none |
| 18 | `ContainerGroups()` | 6 | `{ bags = {...}, bank = {...}, accountBank = {...} }` (exactly 1; fresh tables every call) | the client's row of the pattern table (Retail's bags and bank, no account bank, on a client that is neither), matched against `Enum.BagIndex` member names; ids sorted and de-duplicated; `bags` falls back to `{ 0, 1, 2, 3, 4, 5 }` when nothing matched | `{ bags = { 0, 1, 2, 3, 4, 5 }, bank = {}, accountBank = {} }` | none |
| 19 | `CanViewCharacterBank()` | 6 | `true`, `false` or `nil` (exactly 1) | `C_Bank.CanViewBank(Enum.BankType.Character)`, normalized to a boolean; a secret answer is `nil` | `nil` | none |
| 20 | `NumPurchasedBankTabs(bankTypeName)` | 6 | `number` or `nil` (exactly 1) | `C_Bank.FetchNumPurchasedBankTabs(Enum.BankType[bankTypeName])` when it answers a plain number | `nil` | not a string → `nil`, no rung called; a name the enum lacks → `nil` |
| 21 | `BankerKind(interactionType)` | 6 | `"character"`, `"account"` or `nil` (exactly 1) | `Enum.PlayerInteractionType` read by name: `Banker` and `CharacterBanker` → `"character"`, `AccountBanker` → `"account"` | `nil` | not a plain number (a secret included) → `nil`, nothing compared |
| 22 | `UnreadyBankContainers(shape, memory, purchased)` | 6 | sorted id array, the marker table, or `nil` (exactly 1) | pure, no client read: see [the readiness helper](#the-readiness-helper) | — | a `shape` that is not a table reads as `{}` |
| 23 | `CONTAINER_PATTERNS_BY_CLIENT` | 6 | table: `{ retail = { bags, bank, accountBank }, forever = { ... } }`, each an array of anchored Lua patterns | a copy of the library's own file-local table, made at load | | |
| — | `MAJOR` · `MINOR` | 1 | `"LibKa0s-Compat-1.0"` and the live minor | | | |
| — | `MODULES` | 1 | `{ Compat = <minor> }`, the live minor and the value that picks this document | | | |

### The rules every member obeys

1. **Globals are read bare and at call time**, never through an explicit global-table lookup and
   never captured into an upvalue at load. The headless kit resolves a bare name through its mock
   first, so a suite can remove a rung after load and watch the ladder move. An explicit
   global-table lookup steps around the mock, and a degraded case written against it tests a client
   nobody runs. `tests/test_compat.lua` pins this on the source text.
2. **Namespaced rung first, deprecated global second, the no-answer value last.** "Absent" is the
   presence test `ns and ns.fn`.
3. **Authority.** For every reader but `GetSpellName`, the first rung that **exists** is
   authoritative: a `nil` from it is the answer and the next rung is not consulted. For
   `GetSpellName` the first rung that **answers** wins. Every rung reads the same spell data, so they
   can disagree only about whether the data is there yet, and falling through cannot hide a real
   disagreement the way it would for a boolean like "is this spell known".
4. **A value that may be secret is returned untouched.** Spell names, cooldown timings and modRate
   are never compared, formatted or used in arithmetic here. The operations performed on client
   values are: `type()` (legal on a secret); `x or default` on a timing or modRate (truthiness of a
   secret number is legal; only a secret *boolean* may not be tested); `n ~= ""` only after
   `IsSecret(n)` is false; `d > 0` only after `type(d) == "number"` and `not IsSecret(d)`; and
   `info.isEnabled ~= false` / `info.isActive == true` on the modern cooldown table. `isActive` is
   the plain boolean Blizzard provides for in-combat gating. That `isEnabled` is plain is the shipped
   behavior of both copies this member replaces, **not a recorded in-game measurement**.
5. **Identifier domain.** Spell members accept a `number` or a `string`, because the client's
   `spellIdentifier` accepts an id, a name or a link, and KickCD resolves typed names through
   `GetSpellInfo`. Any other type, `nil` included, answers the member's no-answer value without
   calling any rung. `type()` on a secret is legal, so the guard is secret-safe. A host that wants a
   narrower domain (AuraMaster takes numbers only) keeps a one-line guard in front of the call; a
   domain flag here would be the per-consumer switch `library-stack-§7` forbids.
6. **No `pcall`** around a client call. A client defect raises where it happens instead of reading
   as silence.
7. **Arity is exact** everywhere but `GetSpecializationInfo`, so a caller spreading a result into the
   last argument of a C call (`SetTexture`, `SetCooldown`) never forwards a stray value.
8. **Internal calls go through file locals, never back through the LibStub table.** The table is
   shared by every addon that loaded this copy; one host replacing `IsSecret` on it must not change
   what another host's `GetSpellName` answers.

### Notes on specific members

- **`GetSpellInfo`'s legacy remap is a correction, not a preference.** The deprecated global's second
  return is the rank. Two of the three copies passed it through raw and their fixtures encoded the
  wrong shape; AuraMaster remapped it and pinned that. The branch is reachable only in a harness or on
  a client that still carries the global.
- **`GetSpellName`'s secret handling is new and deliberate.** ConsumableMaster compared every rung's
  answer with `""`; a secret name there raises in combat. This member asks `IsSecret` first and
  returns a secret untouched, and a secret ends the ladder even where its plain spelling would be
  `""`. The middle rung (`C_Spell.GetSpellInfo(id).name`) is ConsumableMaster's; it can only turn a
  `nil` into a name, and it is the rung the kit's `mock_ids` answers.
- **`GetSpellCooldown`'s legacy `isEnabled`.** The legacy global historically answered `1`/`0`.
  WhatGroup read `0` as disabled; KickCD's `e ~= false` read it as enabled. This major takes
  WhatGroup's reading. `nil` reads enabled in every copy and here.
- **`IsSafeKey` asks IsSecret, not CanAccess.** The key restriction is about the value being secret
  at all, not about whether this context may read it, and a value can be secret yet accessible. The
  secret test runs first so no secret ever meets a comparison, even with `nil`; the answer is
  identical on every input to the copies' `v == nil`-first ordering.
- **`GetSpecializationInfo` keeps the passthrough.** Every copy passed the multi-return through
  untouched and the callers read positions one and two; fixing an arity here would invent a contract
  nobody asked for. ConsumableMaster's `nil`-index guard is taken for everyone: a `nil` index answers
  `nil` rather than calling the client with it.

## The container groups and the bank (minor 6)

Three addons each carried the same two things, and the copies had drifted
([LibKa0s#101](https://github.com/tusharsaxena/LibKa0s/issues/101)):

| Shape | BankLedger | LootHistory | OutfitterReborn | This version |
|---|---|---|---|---|
| How ids are found | anchored member-name patterns | the same patterns, copied | numbered series (`CharacterBankTab_1..`, else `Bank` + `BankBag_1..`) | anchored member-name patterns |
| No `Enum.BagIndex` | bags `{ 0..5 }` | every group empty | `{}` | bags `{ 0..5 }`, bank groups empty (the lead's call 2) |
| `CanViewCharacterBank` when the build cannot tell | `nil` | `true` | — | `nil` (the lead's call 3) |
| Banker types | — | `Banker`, `CharacterBanker`, and `AccountBanker` on Retail | `Banker` or `CharacterBanker` | `BankerKind`: the kind on every client; what it arms is the consumer's |
| Deadline and memory | 6 s, per record key | 5 s, per holder | — | stay in the consumers (the lead's call 4) |

### `ContainerGroups()` and the pattern table

**By member name, never by number.** Blizzard renumbers `Enum.BagIndex` between builds, and a
numeric guess lands on an unrelated container: BankLedger once assumed `AccountBankTab_1 = 13`, which
on 12.0.7 put warband tab 1 inside the character bank group and double-counted every stack. The
patterns are **anchored and case-sensitive**, because the enum also carries the type constants
`Characterbanktab = -2` and `Accountbanktab = -3` beside the real `CharacterBankTab_N` and
`AccountBankTab_N`, and a loose match would scan a container that does not exist.

| Group | Retail row | WoW Forever row |
|---|---|---|
| `bags` | `^Backpack$`, `^Bag_%d+$`, `^ReagentBag$` | the same, then `^Keyring$` |
| `bank` | `^Bank$`, `^BankBag_%d+$`, `^CharacterBankTab_%d+$` | the same |
| `accountBank` | `^AccountBankTab_%d+$` | none |

- **Per client by declaration** (`clients-§5`): the row is picked by `ClientKey()` at call time, never
  by detecting a feature. A client that is neither reads Retail's `bags` and `bank` and **no**
  `accountBank`: the account bank is declared, never assumed. That is what both consumers answered,
  through a Retail fallback row and a `ForClient({ "retail" })` feature flag.
- **The keyring** (`Keyring`, -1) is in the bags on WoW Forever only (the Forever port's ruling R5).
  Retail's enum names -1 too, but -1 was the legacy bank container before 11.2 and nothing has shown
  what it answers today, so Retail never takes it into a group (probe P3).
- **The account bank** is Retail's alone (ruling R1). WoW Forever numbers `AccountBankTab_1..9`
  (15..23) in its enum, but the bank is not there, so its row declares none.
- **Socketed bank bags** (-2 on Forever) are in no group (ruling R6) until the probes settle them.
- **The fallback.** With no `Enum.BagIndex`, or one that names no bag, `bags` is
  `{ 0, 1, 2, 3, 4, 5 }`: the backpack is id 0 on every build and predates the enum. `bank` and
  `accountBank` are what matched, so both are empty without the enum.
- **Both bank series are matched.** A build that carries the pre-tab `Bank` / `BankBag_N` and the
  `CharacterBankTab_N` series at once answers the union. OutfitterReborn's copy took the tab series
  alone where it existed; its adoption decides whether that difference is live.
- **Fresh tables every call**, read at call time, so a caller may keep or change the answer and a
  suite may flip the client after load. A consumer that wants the groups once reads them once.
- **The published table is a copy.** The library matches against its own file-local table, so a host
  writing to `CONTAINER_PATTERNS_BY_CLIENT` changes no other host's answer (rule 8).

Measured shapes, as the two consumers' mocks build them from each client's
`BagIndexConstantsDocumentation.lua` (`tests/test_compat_containers.lua` plants both):

| Client | `bags` | `bank` | `accountBank` |
|---|---|---|---|
| Retail 12.1.5 (20 members) | `0..5` | `6..11` | `12..16` |
| WoW Forever 1.60.1 (27 members) | `-1, 0..5` | `6..14` | none (15..23 are in the enum) |

### The bank readers

- **`CanViewCharacterBank()`** is three-valued, BankLedger's answer: `true` or `false` from
  `C_Bank.CanViewBank(Enum.BankType.Character)`, the bank type read by name, and `nil` when the build
  cannot tell (no `C_Bank.CanViewBank`, no `Enum.BankType.Character`, or a secret answer, which is
  never tested). A caller reads `nil` as readable. LootHistory's copy answered `true` there, so its
  adoption maps `nil` to readable at the call site and its behavior does not change. A present API's
  own answer is normalized to a boolean, BankLedger's rule: a `nil` answer from it reads `false`,
  where LootHistory's copy (`fn(t) ~= false`) read it as viewable. No client and no kit profile
  answers `nil` there, so the two copies agree on every answer a build gives. A warband-only
  banker answers `false`: the bank frame opens on the Warband Bank alone.
- **`NumPurchasedBankTabs(bankTypeName)`** takes the `Enum.BankType` member name (`"Character"`,
  `"Account"`), so a caller never passes a number. `nil` when the name is not a string (no rung is
  called), the API or the member is absent, or the answer is not a plain number. Whether WoW Forever
  has `FetchNumPurchasedBankTabs` is probe P2; where it does not, the answer is `nil` and a first
  visit is not guarded, which is LootHistory's behavior today.
- **`BankerKind(interactionType)`** maps the three interaction types the bank frame opens for, read
  by name from `Enum.PlayerInteractionType`: `Banker` and `CharacterBanker` → `"character"`,
  `AccountBanker` → `"account"`. Any other type, a non-number, a secret (asked before any comparison)
  or a build without the enum answers `nil`; a member the build lacks matches nothing. The kind is a
  fact on every client. What each kind arms is the consumer's call: LootHistory arms
  `AccountBanker` on Retail only.

### The readiness helper

The bank frame can open before every bank container has loaded: the documented case on WoW Forever,
and it can also happen after a `/reload` on Retail (ruling R8, both clients). A container that read
slots last time and reads 0 now is not ready.

`UnreadyBankContainers(shape, memory, purchased)` is **pure**: no client read, no state, no clock.
`shape` maps container id to its slot count now, `memory` maps id to its slot count at the last
ready read, and `purchased` is the number of tabs bought (`NumPurchasedBankTabs`) or `nil`.

| Input | Answer |
|---|---|
| `memory` remembers any id with slots, and some id reads `0` in `shape` after reporting slots in `memory` | those ids, a sorted array |
| `memory` remembers any id with slots, and none reads `0` | `nil` (ready) |
| no memory (`nil`, or no id remembered with slots), `purchased` a number, and fewer ids answer slots in `shape` than `purchased` | **the marker** |
| no memory, otherwise | `nil` (a first visit takes its read as it finds it) |

- **The marker** is a fresh table `{ short = true, answering = <n>, purchased = <p> }` with no array
  part (`#marker == 0`). A caller's `if missing then` waits on it exactly as it waits on an id list,
  an id loop over it prints nothing, and `missing.short` tells the two apart. It is a table rather
  than a second return or a string so the one return keeps one type.
- **Only remembered containers block.** An id that never had slots (an unbought tab) never blocks,
  and an id `shape` does not carry is not judged: the caller decides what it read. With a memory,
  `purchased` is not consulted.
- **An empty memory is no memory.** A stored `{}` or an all-zero memory takes the first-visit row,
  so with a number `purchased` it waits on the marker. LootHistory's copy took the per-container
  path for any stored table and answered ready at once; an adopter that keeps that rule passes
  `purchased` only when it has no stored memory at all.
- **A tab answering fewer slots is loaded**, not loading: only `0` after slots counts.
- **The caller keeps the memory and the deadline** (the lead's call 4): BankLedger diffs within one
  visit and keeps 6 s, LootHistory diffs against stored history and keeps 5 s. Unifying them waits
  for probe P1. What "the bags have no guard" means is the caller's too: it passes only the bank
  containers it wants judged.

## The client helpers (minor 2)

Four members answer the one question every addon in the collection asks: which client is this. They
are the only place that question is answered (`clients-§3`): never an interface number, and never
`== WOW_PROJECT_MAINLINE` alone, because Forever reports `WOW_PROJECT_MAINLINE` too.

| Client | `WOW_PROJECT_ID` | `WOW_PROJECT_MAINLINE` | `WOW_PROJECT_CAMELOT` | `ClientKey()` |
|---|---|---|---|---|
| Retail (live) | 1 | 1 | **nil**: the constant does not exist | `"retail"` |
| WoW Forever | 18 | 1 | 18 | `"forever"` |
| A harness that defines neither constant | nil | nil | nil | `nil` |

- **The nil guard on `IsForever` is the point.** On Retail `WOW_PROJECT_CAMELOT` is nil, and on a
  harness with no constants `WOW_PROJECT_ID` is nil too, so a bare `WOW_PROJECT_ID == WOW_PROJECT_CAMELOT`
  would be `nil == nil`: true. A bare Lua test environment must never read as Forever, and
  `tests/test_compat.lua` pins that case (`IsForever` false, `IsRetail` false, `ClientKey` nil).
- **Read at call time** (rule 1): `tests/test_compat.lua` flips the mock after load and watches the
  answer change.
- **`ForClient` validates before it matches.** A misspelled token (`"retial"`) raises on every
  client, including one that would not have matched it, so a typo cannot hide behind the client that
  does not list it. A bare string other than `"both"` raises as well: the accepted shapes are `nil`,
  `"both"` and an array.
- **The kit selects the client** with `KA0S_KIT_CLIENT=retail|forever` (test kit revision 52); the
  default, `retail`, leaves `WOW_PROJECT_CAMELOT` nil, which is the live Retail shape.

## Gating a host's own registrations (`WFP-LK-03`, `WFP-LK-04`)

The library gates what it builds from a descriptor: a `clients` field on an Options page, tab, row or
landing section, on a Slash `commands` entry, on a Launcher entry (`entryClients`) and on a
Keybindings row or tab. **Lifecycle and Bus take no such field**, because they take no feature
descriptors: an event or message registration is host code. A host gates its own with `ForClient`,
at the one place it registers:

```lua
if Compat.ForClient({ "retail" }) then
  addon:RegisterEvent("GROUP_ROSTER_UPDATE", "OnRoster")
end
```

The gate is the registration, not a check inside the handler, so a handler for an event the client
never fires is never made. Reading the client at registration time is safe, because `ForClient` reads
the project constants at call time.

## The spec readers on Forever (`WFP-LK-05`)

**Checked, no code change.** The Gethe/wow-ui-source mirror's `forever` branch, whose head was
**1.60.1 (70862)** on 2026-11-07 (the client the port targets is 1.60.1, build 70790; the mirror had
moved to 70862), documents `C_SpecializationInfo` in
`Interface/AddOns/Blizzard_APIDocumentationGenerated/SpecializationInfoDocumentation.lua`:

- `C_SpecializationInfo.GetSpecialization(isInspect, isPet, specGroupIndex)` exists and returns one
  `specializationIndex`.
- `C_SpecializationInfo.GetSpecializationInfo(specializationIndex, isInspect, isPet, inspectTarget, sex,
  groupIndex, classID)` exists and returns `specId, name, description, icon, role, primaryStat,
  pointsSpent, background, previewPointsSpent, isUnlocked`: the same leading six as Retail, with four
  more after them, which the passthrough forwards unmodified.
- `Interface/AddOns/Blizzard_Deprecated/Mainline/Deprecated_12_0_1.lua`, `Deprecated_12_0_5.lua` and
  `Shared/Deprecated_12_1_0.lua` on that branch carry no `GetSpecialization` shim. The legacy globals
  are therefore not relied on there, and the test kit's `forever` profile removes them.

`GetSpecialization` and `GetSpecializationInfo` take the namespaced rung first, so on Forever they
answer from it, and where the namespace is absent they answer `nil` without raising. Both are pinned by
`test_compat_spec_forever` and its absent-namespace twin in `tests/test_compat.lua`. One consumer-side
consequence: `LibKa0s-Perf-1.0`'s inline reader (the `compat` row in `CLAUDE.md`) still asks the
global `GetSpecializationInfo`, so a Perf capture on Forever records the spec as `?`. That is the
documented behavior of that row, not a Compat defect. The owner's in-game check is SM-F1 in the port
bundle's `03_SMOKE_TESTS.md`.

## What a headless harness answers

The consumer kit (`testkit/mock_base.lua`) carries **no** `C_Spell`, no `C_SpecializationInfo`, no
`issecretvalue`/`canaccessvalue`, but **does** carry the legacy globals `GetSpecialization → 1` and
`GetSpecializationInfo → 250, <spec name>`. `testkit/mock_ids.lua`, where a repo opts in, adds
`C_Spell.GetSpellInfo`.

| Member | On a bare kit harness | With `mock_ids` installed |
|---|---|---|
| `IsSecret` / `CanAccess` / `IsSafeKey` | `false` / `true` / `v ~= nil` | same |
| `GetSpellInfo` | `nil` | the six values for a seeded id (modern rung) |
| `GetSpellName` | `nil` | the seeded name, through the `C_Spell.GetSpellInfo` middle rung |
| `GetSpellTexture` | `nil` | `nil` |
| `GetSpellCooldown` | `0, 0, false, 1, false` | same |
| `GetSpecialization` | `1` (legacy rung) | same |
| `GetSpecializationInfo(1)` | `250, <spec name>` (legacy rung) | same |
| `ContainerGroups()` | the profile's client (kit revision 60): under `retail` bags `0..5`, bank `6..11`, accountBank `12..16`; under `forever` bags `-1, 0..5`, bank `6..14`, accountBank empty. Through revision 59, which carried no `Enum.BagIndex`, the fallback: bags `0..5`, both bank groups empty | same |
| `CanViewCharacterBank` / `NumPurchasedBankTabs` / `BankerKind` | `true` / `nil` / `nil` under both profiles (kit revision 60 carries `Enum.BankType` and `C_Bank.CanViewBank` only; no `FetchNumPurchasedBankTabs`, no `Enum.PlayerInteractionType`). Through revision 59: `nil` / `nil` / `nil` | same |

## Degradation

A host resolves the major with `LibStub("LibKa0s-Compat-1.0", true)` and falls back to a stub when it
is absent. The library cannot publish its own stand-in: a stand-in would live in the payload that is
absent by definition. **The two kinds of member take two different stub rules, and the difference is
the design.**

### The absent table

With every rung removed at once, each member answers exactly this. `tests/test_compat.lua` holds the
same table as a literal (`ABSENT_ANSWERS`) and asserts every member against it, value and arity.

| Call | Answer |
|---|---|
| `IsSecret(300)` | `false` |
| `CanAccess(300)` | `true` |
| `IsSafeKey(300)` | `true` |
| `IsSafeKey(nil)` | `false` |
| `GetSpellInfo(774)` | `nil` |
| `GetSpellName(774)` | `nil` |
| `GetSpellTexture(774)` | `nil` |
| `GetSpellCooldown(774)` | `0, 0, false, 1, false` |
| `GetSpecialization()` | `nil` |
| `GetSpecializationInfo(1)` | `nil` |
| `IsForever()` | `false` |
| `IsRetail()` | `false` |
| `ClientKey()` | `nil` |
| `ForClient(nil)` | `true` |
| `RegionalNames()` | `false` |
| `UnitCharacterName("player")` | `nil, nil` |
| `CharacterKey()` | `nil` |
| `RealmKey()` | `nil` |
| `ContainerGroups()` | `{ bags = { 0, 1, 2, 3, 4, 5 }, bank = {}, accountBank = {} }` |
| `CanViewCharacterBank()` | `nil` |
| `NumPurchasedBankTabs("Character")` | `nil` |
| `BankerKind(8)` | `nil` |
| `UnreadyBankContainers({}, nil, nil)` | `nil` |

### Readers: the stub answers the absent value

Members 4 to 9. The stub returns the absent table's answer: `nil`, or `0, 0, false, 1, false`. A
degraded install loses spell names, icons and spec, and never raises; every caller already handles
these values, because they are the documented contract. A stub that re-implemented the top rung would
re-create the duplication this major removes, so it is **not** the recommended shape.

Members 18 to 22 (minor 6) take the same rule. A stub's `ContainerGroups` answers the fallback
groups, so a degraded install scans the bags and no bank; its `CanViewCharacterBank`,
`NumPurchasedBankTabs` and `BankerKind` answer `nil`, so no banker visit is armed.
`UnreadyBankContainers` reads no client, and its absent answer `nil` (ready) disarms the readiness
guard; since no banker is armed on a degraded install, nothing reaches it.

### Guards: the stub re-implements the body

Members 1 to 3. **The stub MUST re-implement the one-rung body**, three to four lines each. For a
guard, "the library is absent" is not "the client has no secrets system". A stub answering
`IsSecret → false` on a 12.x client sends a secret into a comparison and raises in combat, on exactly
the degraded path the stub exists to survive. This is a deliberate, documented duplication, and the
host's copy carries a comment naming this section.

### How a host wires it

The host keeps `core/Compat.lua` as its single seam and keeps `NS.Compat.X` as the call surface, so
every existing call site and every test that replaces a member at runtime keeps working:

```lua
local CompatLib = LibStub and LibStub("LibKa0s-Compat-1.0", true)

-- Reader: the library, or its documented no-rung answer.
Compat.GetSpellName = CompatLib and CompatLib.GetSpellName or function() return nil end

-- Guard: the library, or the same one-rung body. Deliberate duplication: see
-- LibKa0s docs/api/Compat/version-2-docs.md, "Degradation".
Compat.IsSecret = CompatLib and CompatLib.IsSecret or function(v)
    return issecretvalue ~= nil and issecretvalue(v) and true or false
end
```

No separate "library missing" message: a Compat-only absence can arise only from a partial copy,
which `library-stack-§7` forbids, and a whole-payload absence is already announced by the host's
`core/CoreSetup.lua`.

**The gate.** Each adopter adds a degraded-load case (library files skipped, never the member
stubbed, `testing-§8`) asserting every wired member's answer equals the absent table (readers) or the
library's own answer under the same `issecretvalue` fixture (guards). Where a repo wires members onto
one table, `Kit.assertSurfaceParity(NS.Compat, "LibKa0s-Compat-1.0", ignore)`, with `ignore` listing
the members it deliberately does not wire. A member added to the major later then fails parity until
the host decides, which is the intended pressure.

That one call runs as written only when two things hold, and at v1.55.0 one or both fail for six of
the seven adopters:

- **The runner's surface source has to answer this name.** The by-name form looks the live half up
  through the source `Kit.setSurfaceSource` registered. `Kit.expose` wires the mock's `LibStub` as
  that source **only when the runner registered none**. A runner that registers a **table map**
  (because its Options, DebugLog or Slash stubs mirror instances) MUST add a row for this major to
  that map. Without the row the call raises `the surface source answers nil ... the live surface
  never loaded`:

  ```lua
  Kit.setSurfaceSource{
    -- ...the runner's existing rows...
    ["LibKa0s-Compat-1.0"] = mocks.LibStub("LibKa0s-Compat-1.0", true),
  }
  ```

  `mocks` is whatever the runner calls the mock its live load used. AuraMaster, KickCD, LootHistory,
  MultiMeters, PartyFrameEnhanced and WhatGroup register a table map and need the row.
  ConsumableMaster registers none, so `Kit.expose` wires its mock's `LibStub` and it needs nothing.
- **The members have to sit on the table the call names.** AuraMaster and MultiMeters wire the guard
  trio onto `NS.Secrets`, not `NS.Compat`. Their gate is two calls, each ignoring what the other
  table carries:

  ```lua
  local READERS = { "GetSpellInfo", "GetSpellName", "GetSpellTexture", "GetSpellCooldown",
                    "GetSpecialization", "GetSpecializationInfo" }
  -- NS.Compat: ignore the trio (it lives on NS.Secrets) and every reader this host does not wire.
  local notWired = { "IsSecret", "CanAccess", "IsSafeKey" --[[, the unwired readers ]] }
  Kit.assertSurfaceParity(NS.Compat, "LibKa0s-Compat-1.0", notWired)
  -- NS.Secrets: ignore every reader.
  Kit.assertSurfaceParity(NS.Secrets, "LibKa0s-Compat-1.0", READERS)
  ```

  A member added to the major later is ignored by neither call, so it fails at least one of them
  until the host decides where it goes.

## Relation to `LibKa0s-Core-1.0`

Core ships `IsConcatSafe(v)` and `SafeToString(v)`. They answer a **different question**: whether
`table.concat` will accept `v`, probed version-agnostically. On a plain boolean the two verdicts
point opposite ways: `IsConcatSafe(true)` is `false` (concat rejects a boolean), yet `true` is not
secret, so `IsSecret(true)` is `false` too. On a secret, `IsConcatSafe` is `false` and `IsSecret` is
`true`. And `IsConcatSafe` never consults `issecretvalue`. Core
chooses the probe over `issecretvalue` for rendering on purpose, and that choice stands: rendering
keeps going through `SafeToString`, and guards that decide comparability go through this major.
`tests/test_compat.lua` pins the disagreement so nobody later "deduplicates" the two.

The secret guards live in **this** major, not in Core. `issecretvalue` and `canaccessvalue` are 12.0
globals, which makes them version-variant and `compat`'s subject, and a promotion into Core would
raise the Core-floor question for every sibling major.

## What is not here

Recorded because `library-stack-§7` asks for the rejection record, and because the next person to
look at nine `core/Compat.lua` files will ask why these did not move.

### Consumers disagree about correctness

| Shape | Disagreement |
|---|---|
| Spell known / available (WhatGroup `IsSpellKnown`, KickCD `IsSpellAvailable`) | WhatGroup treats `C_SpellBook.IsSpellKnown` as final and forbids an either-says-yes ladder; KickCD's is exactly that ladder. |
| Cast info (KickCD `GetCastingInfo` / `GetChannelInfo`, PartyFrameEnhanced `CastInfo`) | KickCD overrides `notInterruptible` to true for a unit the player cannot attack; PartyFrameEnhanced returns the raw flag. Different answers to "is this interruptible". |
| A secret boolean handed to a C-side setter (PartyFrameEnhanced `BoolValue` / `AlphaFromBool`, KickCD `State.ApplyInterruptibleAlpha`) | PartyFrameEnhanced gates on `IsSecret` first; KickCD calls the setter ungated on purpose. |
| Cooldown remaining with a GCD floor (WhatGroup `GetSpellCooldownRemaining`) | WhatGroup policy (a 1.5 s floor, `GetTime()` arithmetic on plain values). It stays in WhatGroup, built on `GetSpellCooldown`. |
| Item resolver (LootHistory `GetItemInfo`, BankLedger `GetItemDetails`) | Already recorded by `LibKa0s-Item-1.0`: one host guesses, the other refuses. |

### Two consumers, but no content

| Shape | Why it stays inline |
|---|---|
| `Enum.StatusBarInterpolation` read (AuraMaster, MultiMeters, PartyFrameEnhanced inline) | One enum-member presence read: the optional-object-guard shape `library-stack-§7` names as the worked example of what not to promote. A library call would add a stub obligation to each host and remove no logic. |
| `C_StringUtil.CreateNumericRuleFormatter` (AuraMaster, MultiMeters) | A presence guard around one constructor. The rest has one consumer, and the two copies differ on whether a raising constructor propagates or reads as `nil`. |

### One consumer

Everything else in the nine files: AuraMaster's aura-container readers and duration formatters,
KickCD's charges and usability readers, MultiMeters' damage-meter and death-recap blocks,
ConsumableMaster's class-ID spec readers, LootHistory's bind-state scanner and mail readers,
WhatGroup's spell link and activity readers, BankLedger's file outside the container groups and
bank readers that joined at minor 6, PanelMaster's whole file, and
PartyFrameEnhanced's unit readers. Also the non-trio members of the two `core/Secrets.lua` files
(`IsReadableNumber`, `NumberOr`, `CanCompare`, `CanCompare2`, the table members, `SafeIterate`).

### Censused for #49 and rejected

[LibKa0s#49](https://github.com/tusharsaxena/LibKa0s/issues/49) proposed four DropWatcher helpers
for this major. The census of 2026-10-22 read all fourteen roster addons and judged each against
`library-stack-§7`'s three bars (two consumers with the same semantics, no per-consumer escape
hatch, a stable abstraction) and its rule that frequency alone never promotes. None was promoted.
Two more shapes the census found on the way are recorded with them. A row is reopened when its
trigger fires, not before.

| Shape | Consumers counted | Why it is not here | Re-check trigger |
|---|---|---|---|
| Chat sender (`Compat.ChatSender`: `C_ChatInfo.SendChatMessage`, else the global) | **2**: DropWatcher, MultiMeters, same resolution order. QuickComms is not one: it sends only through its secure macro button. No other roster addon sends chat through the API. | Bar 1 is met in the letter and the shape has no content. It is one presence guard whose fallback rung no admitted client can reach (both hosts are on Interface 120105; the namespaced member exists since 11.2.0), the same shape as the `CreateNumericRuleFormatter` row above. Adoption would delete nothing: DropWatcher keeps the host member as a simulator seam that guards it, MultiMeters' suites swap it, and each host would gain a stub and a degraded-load case. Frequency plus low content is what `library-stack-§7` says stays inline. Addon chat-send policy is real shared content, and it belongs in the standard. **Re-ruled 2026-12-22 (`FU-LK-163` of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, LibKa0s#163):** that policy now has a library home, an export's and never Compat's: `LibKa0s-Export-1.0`'s `ExportChat.lua` (`Export.ChatSend`, [its document](../Export/version-2.4.1-docs.md), *Print to Chat*) resolves this sender as its default and carries the channels, the pacing, the hardware-event rule and the whisper rules. The resolver alone still stays out of Compat; a host that sends chat outside an export keeps its own. | Blizzard moves or reshapes the send API again (a new namespace, a changed signature, a restriction-aware send), giving the resolver a reachable second rung or real logic; or a third roster addon sends chat through the API with the same resolution. |
| Tooltip line reader and duration decoder (DropWatcher `ReadTooltipLine`, `DecodeDuration`, `ParseTradeTimeRemaining`) | **1**: DropWatcher, from four of its own members. LootHistory's `ScanBound` and ConsumableMaster's tooltip cache read `C_TooltipInfo` with different semantics. | Bar 1 fails: LootHistory must also say whether the tooltip was built at all (a readable flag, `RETRIEVING_ITEM_INFO` excluded) and matches whole lines; ConsumableMaster gathers every fact from every line and parses English duration fragments, keeping the largest. Bar 2 fails: an adopter would need "report readable", "aggregate" and "English literals" flags. Bar 3 fails: the decoder needed a fix within a week of shipping (12.1.5's unexpanded `\|4hour:hrs;`). The shared `\|4` plural quirk is knowledge for a quirks record, not code. | A second roster addon reads tooltip lines with first-answer semantics keyed by `Enum.TooltipDataLineType`, or a second addon decodes a whole localized duration sentence from the client's GlobalStrings. |
| Restriction tracker (DropWatcher `modules/Restrictions.lua`: the active set, `CanSendChat` / `CanInspect` / `CanTrade`, the reason, the refresh edge) | **2**: DropWatcher and QuickComms, whose copy was declared from DropWatcher on 2026-10-13. AuraMaster, ConsumableMaster and MultiMeters react to the event without tracking. | The fold is identical; the rest is not. The copies drifted the day QuickComms took its copy: the announce edge (DropWatcher signs its four answers, QuickComms the whole blocking set plus a combat flag), the answer set (no `CanInspect` / `CanTrade` in QuickComms) and the combat-edge owner all differ. Bar 2 fails: DropWatcher's simulator answers the client reads through its `NS.Compat`, so a library tracker would need injected readers. Bar 3 fails: the 12.0 restriction system already departs from its documented payload, and which types block chat is policy that can move this year. | Revisit when at least two of these hold: a third roster addon, not a copy, needs a restriction answer set; the two copies converge on one announce edge and one answer set; a major patch (12.2) passes with no change to `Enum.AddOnRestrictionType`, the event payload or the chat-blocking classification. |
| The four restriction readers (`InChatMessagingLockdown`, `RestrictionTypes`, `IsRestrictionStateActive`, `IsRestrictionActive`) — **deferred**, surfaced by the census | **2**: DropWatcher and QuickComms, byte-for-byte the same. MultiMeters (`Secrets.IsRestricted`) and ConsumableMaster (an inline test) read the same API with different absent-API and secret answers, so they are not same-semantics consumers. | Bars 1 and 2 are met in the letter. Under this document's taxonomy they are **guards**, not readers: a library-absent stub answering "not restricted" would send chat during a lockdown, so every host keeps the full body as its stub and promotion removes no host line. The second consumer is a declared copy days old, which is weak evidence for bar 3, and the API is new in 12.0 and already off its documented payload. A member would also take sides against MultiMeters and ConsumableMaster. These are the first to promote when a trigger fires: Compat minor 2, guard arm, additive. | A third roster addon, not a copy, needs one of the four with DropWatcher's answers; or the two copies drift in correctness; or MultiMeters or ConsumableMaster adopts DropWatcher's absent and secret answers; or 12.2 ships with the restriction API unchanged. |
| GlobalString-to-pattern compiler (DropWatcher `TextParse.FormatToPattern`, LootHistory `toLootPattern` and its coin and mail-subject twins, MultiMeters `playerNotFoundPattern`), surfaced by the census | **3** addons, and the copies differ: only DropWatcher maps `%1$s` positionals, and anchoring differs. | A three-to-four-line pure function: the high-frequency, low-content shape `library-stack-§7` keeps inline, and anchoring and positional recovery would become caller options (bar 2). It has no natural home either: it is not version-variant, so not this major, not item identity, so not Item, and a Core promotion raises the Core floor for every major. LootHistory and MultiMeters read only single-argument or enUS-ordered strings, so the missing positional handling is not a live defect. | A non-enUS locale or a positional GlobalString breaks one of the non-positional copies, which turns this into a correctness divergence worth one shared copy. |
| The loot-line parser (#49 item 3) | — | Recorded where it would have lived, with `LibKa0s-Item-1.0`: see [Item version 3, *What this major is not*](../Item/version-3-docs.md#what-this-major-is-not). | — |

### The library's own inline spec read

`LibKa0s/Perf.lua` reads the specialization inline for a perf record's context. It stays: making Perf
call this major would be a new floor for Perf, which `library-stack-§7` treats as a breaking change
to the vendoring, and this release is additive-only.

## Adopting it

Adoption happens with the re-vendor that brings this major, one commit per member group after the
re-vendor commit. Call sites keep calling `NS.Compat.X` (or `NS.Secrets.X`); only the definitions
change, as in [How a host wires it](#how-a-host-wires-it). Each adopter adds the degraded-load case
described there. The six adopters whose runner registers a table-map surface source (AuraMaster,
KickCD, LootHistory, MultiMeters, PartyFrameEnhanced, WhatGroup) add this major's row to
`tests/run.lua`'s `Kit.setSurfaceSource{...}` in the same commit. AuraMaster and MultiMeters gate
`NS.Compat` and `NS.Secrets` in two calls ([the gate](#how-a-host-wires-it)).

## Vendoring

Whole-folder, exactly as every other major in this payload:

```sh
cp -r LibKa0s/. <Addon>/libs/LibKa0s/
diff -r --strip-trailing-cr LibKa0s <Addon>/libs/LibKa0s   # content — MUST be empty
diff -r LibKa0s <Addon>/libs/LibKa0s                       # bytes  — SHOULD be empty
```

`Compat.lua` is a new entry in `LibKa0s.xml`, immediately after `Env.lua`. A consumer whose test
harness derives its load list from that XML picks it up with no edit; a consumer that re-types the
list adds one row after `libs/LibKa0s/Env.lua`.
