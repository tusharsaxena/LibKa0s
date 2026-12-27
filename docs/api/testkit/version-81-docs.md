# `testkit` — version 81

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 80](version-80-docs.md) lists |
| Version | **81** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.138.0 |
| Status | Superseded |
| Supersedes | [version 80](version-80-docs.md) — the diagnostics contract read the console's buffer straight after the dispatch, so a host whose report fills a step a frame (`stepReports = true`, from DebugLogDiagnostics 19) saw only the begin marker |
| Superseded by | [version 82](version-82-docs.md) — the canonical `.gitattributes` bodies mark `*.webp` binary (WowAddonStandards#32) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `81` |

Everything revision 80 describes is unchanged here except what follows. `Kit.VERSION` is 81, and
`test_diagnostics_contract.lua` drains a stepped report before it reads the buffer (LibKa0s#154,
item `IR-LK-154` of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`). No other file
changes, and no member is added to the kit table.

## What changed

### `test_diagnostics_contract.lua` drains a stepped report

From LibKa0s-DebugLog-1.0's DebugLogDiagnostics minor 19, `D:RunDiagnostics()` on a console whose
descriptor sets `stepReports = true` goes through `D:Report`'s stepped fill: a report longer than
`REPORT_SYNC_LINES` writes its begin marker in the verb's frame and the rest a step a frame. The
contract's cases read `D.buffer` for the markers, so after every dispatch the suite now calls the
instance's private `D.__flushReport()` when it has one, which writes whatever is still to come at
once, as Copy does. A console without it (a LibKa0s older than DebugLog 26) has nothing to drain and
reads exactly as before. The cases, their wording and the consumer facts (`Kit.diagnostics`) are
unchanged, so a host that does not opt in sees no difference.

This repo's fixture host (`tests/fixture_diagnostics.lua`) opts in and adds a 150-line section, so
the contract runs here against a report that steps; under revision 80 three of its cases fail
(*both forms run the report*, *both markers carry the brand*, *both forms run while the addon is
disabled*). `tests/test_kit_inventory.lua` pins revision 81.

## What a consumer owes

The whole-folder copy of `tests/_kit/`, as at every revision, and a suite that pins `KIT_VERSION` at
80 re-pins it at 81. A host that opts its console in to `stepReports` needs this revision for the
contract to pass; a host's own suite that reads the console straight after `RunDiagnostics` on an
opted-in console drains first, with `D.__flushReport()` or by firing the mock timer frame by frame.

No `NEEDS_*` floor moves.

## Moving to revision 82

Copy the whole folder again, and add `*.webp binary` under `*.gif binary` in the repo's own
`.gitattributes` in the same commit: revision 82's `test_eol.lua` holds the body of WowAddonStandards
v2.145.0 and fails a file without the line. A suite pinning `KIT_VERSION` at 81 re-pins it at 82. See
[version 82](version-82-docs.md).
