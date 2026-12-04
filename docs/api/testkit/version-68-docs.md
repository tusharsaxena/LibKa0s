# `testkit` — version 68

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 61](version-61-docs.md) lists, **plus `toc_paths.lua` and `test_toc_paths.lua`** |
| Version | **68** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.123.0 |
| Status | Superseded |
| Supersedes | [version 67](version-67-docs.md) — nothing read a TOC's comment lines, so a comment naming a deleted or renamed file survived every gate |
| Superseded by | [version 69](version-69-docs.md) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `68` |

Everything revision 67 describes is unchanged here except what follows. Two files are added,
`toc_paths.lua` (the check) and `test_toc_paths.lua` (the kit suite that runs it). `inventory.lua`'s
gate-rule table gains the row `test_toc_paths = "toc-file-§5"`, `README.md` gains the two file rows
and a section, and `framework.lua`'s `Kit.VERSION` is 68. `bindings_xml.lua`'s
`Kit.keybindThroughTab` takes an optional trailing `mock` (LibKa0s#115, `LK-115`). No other public
member of any other file is added, removed or renamed. The item is LibKa0s#112 (Ka0s Drop Watcher audit DRW-12, U-3), `LK-112` of
Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/`, on the owner's ruling of
2026-11-30: a stale path **fails** the suite, it is not a warning.

## What changed

### `test_toc_paths.lua`: every path a TOC comment names exists

toc-file-§5 makes a TOC's section comments the load order's documentation. The client skips a
comment, and the loader-derived suites read only file lines, so a file renamed or deleted leaves
every comment that named it behind: Drop Watcher's TOC named the deleted `modules\Gear.lua` in three
comments for months. Revision 68 reads them.

**What is read.** Every `.toc` at the repository root (the only place the client looks), so a
vendored library's TOC under `libs/` or a fixture under `tests/` is never read. In each, every
comment line: first non-blank character `#`, which includes `##` lines, since the client treats an
unrecognized `##` as a comment too. A leading UTF-8 BOM is ignored.

**What is a path.** A run of path characters (letters, digits, `_`, `-`, `.`, `/`, `\`, `*`) that
starts with `core`, `modules` or `settings` (lower case, as layout-§1 spells them), then a slash of
either direction, then at least one more character. Trailing dots are dropped (a sentence ending on a
path). Not checked: a bare folder (`settings\ file`, `anything in core/.`), a placeholder
(`modules\<Feature>.lua` stops at `<`), a run under any other folder (`libs\X\core\y.lua`,
`locales\enUS.lua`), and file lines.

**What resolves.** The path, slashes turned forward, taken from the TOC's folder, names a tracked
file that is on disk, or a folder some tracked file sits in. The tracked-set comparison ignores case
(the client's file systems do); the disk probe uses the tracked spelling, so a tracked file deleted in
the working tree is stale. A path carrying `*` (`modules\Anchors_*.lua`) matches within one folder
level and resolves when at least one tracked file matches. Anything else is **stale and fails**, one
line per hit, `<toc>:<line>: <path as written>`.

**When it cannot look.** No `io.popen`, no handle, or `git ls-files` answering nothing is a failure,
never a pass; a root TOC that cannot be opened is a failure. A tracked set holding no root `.toc` (a
library repo) is one skip carrying that reason.

The suite has two cases: the live check, and a self-test that plants a stale path in a fixture TOC and
must see exactly that line fail while a live comment path passes.

### `toc_paths.lua`: the check, mostly pure

| Member | What it does |
|---|---|
| `TP.FOLDERS` | `{ core = true, modules = true, settings = true }` |
| `TP.candidate(token)` | `token` as a checked path (trailing dots dropped), or nil |
| `TP.commentPaths(text)` | `{ { line = n, path = "..." } }`, every checked path the comment lines name, in order |
| `TP.normalize(dir, path)` | Forward slashes, no doubled, leading `./` or trailing slash, joined to `dir` (`""` = root) |
| `TP.index(tracked)` | `{ files = { lower -> tracked spelling }, dirs = { lower -> true } }` |
| `TP.resolves(path, index, exists)` | True for a tracked file `exists(spelling)` confirms (no `exists` = tracked is enough), a tracked folder, or a glob one tracked file matches |
| `TP.tocsOf(tracked)` | The root-level `*.toc` paths (case-insensitive extension), in order |
| `TP.stale(tocs, index, exists)` | `{ "<toc>:<line>: <path>" }` over `{ { path, text } }` |
| `TP.collect(root)` | Every path `git -C root ls-files -z` tracks; raises when it cannot look |
| `TP.read(root, path)` | A file's bytes; raises when it cannot be opened |
| `TP.diskProbe(root)` | `function(path) -> bool`, true when `root/path` opens |

Only `collect`, `read` and `diskProbe` touch git or the disk.

### `bindings_xml.lua`: `Kit.keybindThroughTab` takes a trailing mock

`Kit.keybindThroughTab(row, slot, key, mods, mock)`. Given, `mock` is the table the press goes through,
for `M.setModifiers`, `M.__modifiers` and `M.LibStub` (falling back to the global `LibStub`), in place of
the mock `Kit.expose` recorded from the harness's `mocks` / `mock`. Slot 1 and slot 2 both take it.
Without it, or with `nil`, the driver behaves exactly as at revision 67, so every existing caller is
unchanged. Anything else (a string, a number) fails at the caller's line naming `options-ui-§20`
("mock must be a table when given"). The item is LibKa0s#115 (Ka0s Item Search audit IS-25), `LK-115`:
a case that drives a fresh mock instance had to swap the kit's private `__exposedMock` field around
the press.

```lua
T.keybindThroughTab(rows[1], 1, "F8", nil, m)            -- through the case's own mock
T.keybindThroughTab(rows[1], 2, "F9", { ctrl = true }, m) -- slot 2 too
```

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision, and **one line** in its runner's suites
list, because `Kit.assertSuiteInventory` fails a kit suite on disk that the runner does not declare:

```lua
Kit.run{ dir = "tests/", suites = { ..., { name = "test_toc_paths", dir = "tests/_kit/" } } }
```

No consumer facts are needed. A runner whose repository is not at `.` sets
`Kit.tocPaths = { root = "<path>" }` before `Kit.run`; anything but a table there fails by name.
A repository that cannot take the gate declines it the way every kit gate is declined, with a
`## Documented deviations` row keyed `toc-file-§5` that names `tests/_kit/test_toc_paths`.

If the gate fails, fix the comment: name the file as it is now called, or drop the reference. Measured
on 2026-11-30 across the roster's sibling checkouts, two TOCs carry one stale path each, both a past
tense mention of the retired `modules/DebugLog.lua` (Ka0s Bank Ledger line 64, Ka0s Panel Master line
77); every other roster TOC passes. A suite that pins `KIT_VERSION` at 67 re-pins it at 68.

Nothing is owed for the trailing mock. A suite that swaps `__exposedMock` around
`T.keybindThroughTab` (Ka0s Item Search, `tests/test_item_search_settings.lua`) can pass its mock as
the fifth argument and drop the swap.

## Tests

`tests/test_kit_toc_paths.lua` (nine cases) drives the check over in-memory fixtures: both slash
directions; trailing punctuation; file lines, bare folders, placeholders, other folders, upper case
and a BOM; the Drop Watcher shape failing on each line; a live file, folder, case-only difference and
matching glob passing, an unmatched glob and an empty folder failing; a tracked file gone from disk;
root TOCs only; the disk probe and reader; and this repository answering git with no root TOC.
`tests/run.lua` wires `{ name = "test_toc_paths", dir = "tests/_kit/" }`, whose live case is a skip
here (LibKa0s has no TOC). `tests/test_kit_inventory.lua` pins revision 68 and the new gate-rule row.

`tests/test_kit_bindings.lua` gains three cases for the trailing mock: slot 1 and slot 2 pressed
through a given mock, its `setModifiers` called and the exposed mock's never; without a mock the
exposed one still used and the unused mock untouched; a mock that is not a table failing naming
`options-ui-§20` with nothing bound.

## Moving to revision 69

Copy the whole folder again. Revision 69 changes `mock_foreverdb.lua`'s invented fixture alone: an
ore and ForeverDB_Full source rows for `LibKa0s-ForeverDB-1.0` minor 5. No file, member or kit suite
is added. A suite that pins `KIT_VERSION` at 68 re-pins it at 69. See [version 69](version-69-docs.md).
