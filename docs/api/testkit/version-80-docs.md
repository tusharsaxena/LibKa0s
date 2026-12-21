# `testkit` — version 80

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 79](version-79-docs.md) lists |
| Version | **80** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.138.0 (unreleased) |
| Status | Superseded |
| Supersedes | [version 79](version-79-docs.md) — the vendor-sync gate compared every LibKa0s file but the icon and sound art whole, so an addon could not leave the WoW Forever data out, and the kit loader read one aggregate |
| Superseded by | [version 81](version-81-docs.md) — the diagnostics contract drains a stepped report before it reads the buffer (LibKa0s#154) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `80` |

Everything revision 79 describes is unchanged here except what follows. `Kit.VERSION` is 80.
`vendor_sync.lua` holds the payload and the root TOCs to a third declaration, and `loader.lua` reads
both of the library's aggregates (LibKa0s#153, the owner's ruling R13 of Ka0sAddonsCommonTasks
`docs/2026-12-21-IS_REDESIGN_LK140/`). No other file changes, and no member is added to the kit
table.

## What changed

### `vendor_sync.lua` holds the Forever data to the `LibKa0s forever:` line

From LibKa0s v1.138.0 the six files only WoW Forever data consumers read (`ForeverDB.lua`,
`ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`)
load from a second aggregate, `LibKa0s/LibKa0sForever.xml`, and `LibKa0s.xml` stops listing them
(`library-stack-§7`, *The Forever data opt-in*, standard v2.137.0). An addon declares whether it keeps
them on one line of its root `CLAUDE.md`, the first non-blank line after its `LibKa0s sounds:` line,
or after its `LibKa0s icons:` line where it has no sounds line:

```
LibKa0s forever: yes.      -- keep LibKa0sForever.xml and every file it lists
LibKa0s forever: no.       -- ship none of them
```

**No line means no**, as for sounds. An optional `- ` or `* ` list marker may open the line, as for
the other two; the value is exactly `yes` or `no` and ends with a period.

The default library pair gains `forever = "LibKa0sForever.xml"`. In its case, after the provenance
tag resolves:

| The tag | The line | What the case holds |
|---|---|---|
| carries no `LibKa0s/LibKa0sForever.xml` (every tag before v1.138.0) | any | nothing new: the line is read only where the tag carries the aggregate |
| carries it | `no.`, or no line | none of the files the TAG's aggregate lists, nor the aggregate, is in `libs/LibKa0s/` (each one left is an undeclared file, named, with the prune tool's command); no root `.toc` lists `libs\LibKa0s\LibKa0sForever.xml` |
| carries it | `yes.` | the files are compared with the rest of the payload, whole and byte for byte; every root `.toc` lists `libs\LibKa0s\LibKa0sForever.xml` exactly once, on the first entry line after `libs\LibKa0s\LibKa0s.xml`, and there is at least one root `.toc` |
| carries it | malformed, misplaced or doubled | the case fails, naming why |

The file set is read from the TAG's aggregate, never the consumer's copy, so a copy already pruned
cannot vouch for what it should have kept. A TOC line is compared trimmed, case-insensitively and with
either slash; a `#` line is a comment, not an entry, and blank lines are skipped. A root `.toc` is
one at the consumer's root (`find -maxdepth 1 -iname "*.toc"`); a nested one (a vendored library's,
a fixture's) is never read. A carve's failure names `libs/LibKa0s/` and the `LibKa0s forever:` line,
and says when there is no such line.

New members, all pure except `rootTocs` (which lists and reads files) and published so
`tools/prune-icons.lua` reads the line and the aggregate with the gate's own code:

| Member | What it answers |
|---|---|
| `VendorSync.parseForeverLine(body)` | `{ mode = "yes" }` or `{ mode = "no" }` from the text after `LibKa0s forever:`, or nil and why (no period, or any other value) |
| `VendorSync.foreverDeclaration(doc, opts)` | the parsed line; with no line `{ mode = "no", implicit = true }`, never nil; nil and why when it is malformed, appears twice, or is not the first non-blank line after the sounds line (after the icons line where there is no sounds line). `opts`: `iconsPattern`, `soundsPattern`, `foreverPattern` |
| `VendorSync.xmlScripts(text)` | the `.lua` files a `<Ui>` aggregate lists, in order, backslashes turned to slashes; a line opening an XML comment is skipped, as `Loader.xmlFiles` skips it |
| `VendorSync.foreverFiles(xmlText, xmlName)` | the payload paths the opt-in governs: `xmlName` and every file it lists, beside it, sorted |
| `VendorSync.tocForeverProblems(tocs, decl, payload, xmlName)` | the TOC rule above as a list of messages, empty when nothing is wrong; `tocs` is `{ { path, text }, ... }`, `payload` the vendored folder (`"libs/LibKa0s"`), `xmlName` the aggregate |
| `VendorSync.rootTocs(root)` | the root `.toc` files of `root`, `{ { path, text }, ... }`, sorted by name |

`register`'s opts gain `foreverPattern` (default `"^[%s%-%*]*LibKa0s forever:%s*(.-)%s*$"`), and a
pair's optional `forever` names its aggregate; a pair with none of `icons`, `sounds` and `forever` is
compared whole, as before. The case names do not change, so a consumer's `docs/test-cases.md` counts
do not move.

### `Loader.libKa0sFiles([dir])`

`Loader.libKa0sFiles(dir)` answers every `.lua` file of a LibKa0s payload in load order: the files of
`<dir>/LibKa0s.xml`, then those of `<dir>/LibKa0sForever.xml` when that file is there. `dir` defaults
to `"libs/LibKa0s"`, either slash and a trailing one are accepted, and the paths come back as
`Loader.xmlFiles` gives them, prefixed with `dir`. A missing `LibKa0s.xml` raises, as `xmlFiles`
does. The second aggregate's presence is the declaration as far as a runner is concerned, so a runner
that loads through it needs no change when its addon's line moves; one that read `LibKa0s.xml` alone
would leave both Forever majors undefined in the addons that use them.

### The prune tool (not in the kit)

`tools/prune-icons.lua` in the library repo prunes the Forever data in the same run as the icons and
sounds, through the members above: under `no` (or no line) it deletes the aggregate and every file it lists
from `<Addon>/libs/LibKa0s/`; under `yes` it keeps them; a copy with no aggregate is left alone. It
never edits a TOC: under either value it prints a `NOTE` for each root TOC at odds with the line. A
malformed or misplaced line refuses before any file goes, in any of the three folders.

`tests/test_kit_vendor_sync.lua` drives the thirteen new cases (each red under revision 79) against a
fixture library tagged with and without the aggregate; `tests/test_forever_aggregate.lua` drives
`Loader.libKa0sFiles`; `tests/test_kit_inventory.lua` pins revision 80.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision, and a suite that pins `KIT_VERSION` at
79 re-pins it at 80. At the re-vendor of LibKa0s v1.138.0 the gate reads the new line, so the same
commit carries it and its consequence:

- **An addon that reads `LibKa0s-ForeverDB-1.0` or `LibKa0s-Recipes-1.0`** (Item Search and TradeCraft
  on 2026-12-21) declares `LibKa0s forever: yes.`, keeps the files, adds
  `libs\LibKa0s\LibKa0sForever.xml` to its TOC on the line after `libs\LibKa0s\LibKa0s.xml`, and loads
  the library in its runners through `Loader.libKa0sFiles()` (or the second aggregate's `xmlFiles`
  after the first).
- **Every other addon** declares `LibKa0s forever: no.` or nothing and runs
  `lua tools/prune-icons.lua <Addon>` from the library checkout. A hand-typed test loader that names
  any of the six files drops them.

No `NEEDS_*` floor moves.

## Moving to revision 81

Copy the whole folder again. Revision 81 changes two files: `test_diagnostics_contract.lua` drains a
stepped report (`D.__flushReport()`) after every dispatch before it reads the buffer, and
`framework.lua`'s `Kit.VERSION` is 81 (LibKa0s#154). A suite pinning `KIT_VERSION` at 80 re-pins it
at 81. See [version 81](version-81-docs.md).
