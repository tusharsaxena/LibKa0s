# `testkit` — version 71

> **This document is the source of truth for this version of the kit.** Anything else in this repo
> that describes the kit's surface points here rather than restating it. It describes the contract
> *as it is at this version* — not as it is now, unless this version is also the current one.

| | |
|---|---|
| Payload | `testkit/`, the files [version 70](version-70-docs.md) lists |
| Version | **71** (`Kit.VERSION`, top of `framework.lua`) |
| Vendored to | `<Addon>/tests/_kit/` — **never** `libs/`, and never shipped |
| First released in | v1.128.0 |
| Status | Superseded |
| Supersedes | [version 70](version-70-docs.md) — no per-suite hook, so a host that released what a finished suite left behind before the leak gate measured it had to wrap `Kit.test` and read the registry through `Kit.__tests()`, an internal |
| Superseded by | [version 72](version-72-docs.md) (v1.129.0, unreleased) — the mocks name an unread receiver `_` (lint only) |
| Sync gate | Byte-identity, enforced by `tests/test_kitsync.lua` |
| Confirm in a consumer | `_G.<X>_TEST.KIT_VERSION` → `71` |

Everything revision 70 describes is unchanged here except what follows. No file is added or removed.
`framework.lua` gains one `Kit.run` option and drops each case's body once it has run; no public
member is added, removed or renamed, and no kit suite is added, removed or renamed. `Kit.VERSION`
is 71. The item is Ka0s Loot History's #40 follow-up (its plan
`docs/superpowers/plans/2026-12-07-open-items.md`, task K1): its `tests/suite_release.lua` faked
this hook by wrapping `Kit.test` and reading `Kit.__tests()`.

## What changed

### `Kit.run{ afterSuite = fn }`: the per-suite hook (new option)

```lua
Kit.run{ dir = "tests/", suites = { ... }, afterSuite = function(suiteName) end }
```

- **Called** once per suite, with the suite's basename (`"test_panel"` for `tests/test_panel.lua`),
  when the run leaves it: the next case belongs to another suite, or the run ends. That is after the
  suite's last case whether the case ran or was a skip, so a suite of declared skips is finished by
  its last skip. A suite that registered no case gets no call. Under `--jobs` each shard calls it for
  the suites it owns, since every shard runs the same runner with the same options.
- **Before the leak gate.** The gate measures the suite only after the hook returns, so whatever the
  hook releases is not counted against the budget. The final suite is covered the same way: the hook
  runs before the run's last leak check and before the totals line.
- **Errors.** An error raised by the hook prints

  ```text
    FAIL  afterSuite <suite>.lua
            the host's afterSuite hook raised: <error>
  ```

  and counts one failure in the tally; the run then goes on to the leak gate and the next suite, and
  exits 1. The hook runs under the case CPU ceiling (`KA0S_KIT_CASE_S`). It is not called when the
  heap budget stops the run. A `Kit.skip` raised from the hook is a failure as well, since there
  is no case to skip: the line reads `the host's afterSuite hook called Kit.skip, which counts as a
  failure: <reason>`.
- **Refused.** A non-nil `afterSuite` that is not a function raises from `Kit.run` before any suite
  loads: `Kit.run: opts.afterSuite must be a function or nil, got <type>`.
- **Absent.** No option, no call: the run is what revision 70 ran.

### A case's body is dropped once it has run

After a case runs (or is reported as a skip) the runner clears its registry entry's `fn`, so the
registry no longer keeps every suite file's locals alive for the whole run. The entry's `name`,
`suite` and `skip` stay. `--list` never runs a body and is unchanged. `Kit.__tests()` stays an
internal for the kit's own self-tests; a host that read an entry's `fn` after it ran sees nil.

Kit cases: `tests/test_kit_after_suite.lua` (new, six cases driven through a child runner over three
fixture suites: the calls in order, a skipped suite included; a release in the hook lowering what the
gate sees; the final suite; the error report; no hook and a refused hook; the dropped bodies).
`testkit/README.md` gains *Releasing what a suite leaves behind: `afterSuite`*.
`tests/test_kit_inventory.lua` pins revision 71.

## Moving to revision 71

Copy the whole folder again. A suite that pins `KIT_VERSION` at 70 re-pins it at 71. A host that
wrapped `Kit.test` to release a finished suite's case functions, or read `Kit.__tests()` to find a
suite's last case, moves the release into `afterSuite` and drops the wrapper.
