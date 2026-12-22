# `LibKa0s-Export-1.0` — version 1.2

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Export surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Export-1.0` |
| Files and minors | `Export.lua` minor **1** · `ExportWindow.lua` minor **2** |
| Shipped in | v1.134.0 |
| Status | Superseded |
| Supersedes | [version 1.1](./version-1.1-docs.md) (v1.129.0) — the export modal showed and hid at once |
| Superseded by | [version 2.3](./version-2.3-docs.md) (v1.138.0) — the stepped export job (`Job`) and the modal's stepped build behind a "Preparing... N%" button with cancel |
| Requires | LibStub only. No `NEEDS_*` floor. `Export.lua` calls no client API. `ExportWindow.lua` looks up `LibKa0s-Widgets-1.0` (`Dropdown`, `CopyWindow`, `CloseMenu`, `HeaderButtons`), `LibKa0s-Core-1.0` (`ApplySkin`, `MakeCloseButton`), `LibKa0s-Skin-1.0` (`IsOwner`, `For(owner)`: `Header`, `Button`) and `LibKa0s-Compat-1.0` (`CanAccess`) at call time; only `Widgets.Dropdown` and `Widgets.CopyWindow` are required, and only by `Open` |
| Confirm in-game | `LibStub("LibKa0s-Export-1.0").MODULES` → `{ Export = 1, ExportWindow = 2 }` |

## What changed at this version: the export modal fades (`LK-FADE`, LibKa0s#98)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FADE`, LibKa0s#98, the lead's call C4: every library-built window and HUD display fades with the defaults). `ExportWindow.lua` moves 1 -> **2**; `Export.lua` stays. The modal's `Open` shows its frame and its close mark and `win:Hide()` hide it through LibKa0s-Widgets-1.0's fader (its document's *The fade*, `WidgetsFade.lua` 1) for the descriptor's `addonName`. Under a Widgets copy with no fader (before v1.134.0) every call behaves as before: the fader is resolved at call time.

## What changed at version 1.1: the major is new (`ISS-LK122`, LibKa0s#122)

LibKa0s#122 (Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, item `ISS-LK122`, design note
`inputs/issue-LK-122.md`). Ka0s Loot History and Ka0s Bank Ledger each carried the same export
machinery in their `modules/Export.lua`: an RFC-4180 field quoter, a column-table serializer, a
second sectioned serializer, a Data set modal and a copy-window lease. Ka0s MultiMeters carried a
third quoter, the only secret-aware one. LibKa0s had already promoted the copy window
(`Widgets.CopyWindow`) and stopped there. This major takes the rest: **a view declares its columns
and its rows, and the library supplies the formats, the modal and the copy window.** Two consumers
carry the same serializer and modal, so the promotion bar is met (library-stack-§7, *What earns
promotion*).

It is a major of its own rather than more Widgets because the serializer is pure data with no Widgets
dependency: a host such as MultiMeters can want `Serialize` without the modal. The modal is a
composition of Widgets, Core, Skin and Compat members, each looked up at call time.

Two files, paired on the shell the way Callout and WaypointArrow are:

| File | Minor constant | Content | Needs a client |
|---|---|---|---|
| `Export.lua` (primary) | `MINOR` = **1** | the pure serializer: `Serialize`, `Cell`, `Plain`, `IsBook`, `FORMATS`, `FORMAT_LABEL` | no (headless-testable) |
| `ExportWindow.lua` | `WINDOW_MINOR` = **1**, guarded by `lib.__windowMinor` / `lib.__windowShellMinor` | the export modal handle, `Window(d)`, and its `WINDOW` / `WINDOW_STRINGS` constants | yes |

Loaded by `LibKa0s.xml` directly after `WidgetsDragPlace.lua`. A payload without `ExportWindow.lua`
loads whole and has no `Window`; a modal from one vendored copy never pairs with a serializer from
another, because the window refuses to attach to a shell whose minor it was not built against.

## Members

| Member | Since | Meaning |
|---|---|---|
| `FORMATS` | `Export` **1** | `{ "csv", "tsv", "markdown", "text" }`, the formats in menu order. Read-only in effect. |
| `FORMAT_LABEL` | `Export` **1** | `{ csv = "CSV", tsv = "TSV", markdown = "Markdown", text = "Plain text" }`, the words the Format menu and the button show. |
| `IsBook(data)` | `Export` **1** | `true` for a table carrying a `tables` list (a book), else `false`. |
| `Serialize(data, format, opts)` | `Export` **1** | `text, info`: a table or a book in one format. See *Serialize*. |
| `Cell(v)` | `Export` **1** | `text, wasSecret`: one cell normalized, before format escaping. See *Cell normalization*. |
| `Plain(s)` | `Export` **1** | `s` with the client's UI escapes stripped. A non-string answers `""`. See *Plain*. |
| `Window(descriptor)` | `ExportWindow` **1** | A lazy modal handle, or `nil` with no client or no `descriptor.addonName`. See *The export modal*. |
| `WINDOW` | `ExportWindow` **1** | `{ WIDTH = 372, TITLE_H = 30, ROW_H = 24, GAP = 8, PAD = 16, TOP = 40, HEIGHT = 182, SHORT = 150 }`, the modal's geometry. Read-only in effect. |
| `WINDOW_STRINGS` | `ExportWindow` **1** | `{ title = "Export", dataSet = "Data set: ", format = "Format: ", button = "Export to %s" }`, the modal's words; a descriptor's `strings` overrides them key by key. `button` is a format string taking a `FORMAT_LABEL` value. |
| `MODULES` | `Export` **1** | `{ Export = <minor>, ExportWindow = <minor> }`, the value that picks this document. |
| `MAJOR`, `MINOR` | `Export` **1** | `"LibKa0s-Export-1.0"` and the primary's minor. |

`__`-prefixed fields (`__windowMinor`, `__windowShellMinor`) are internal.

## Data shapes

```lua
-- A COLUMN. Ka0s Loot History's FarmList column spec ({ key, label, align, text, sort, tip }) is a
-- valid Export column as it stands.
column = {
  key      = "qty",                -- unique within its table; row[key] is the last-resort cell
  label    = "Qty",                -- the header cell; default key ("" stays "")
  export   = function(row) end,    -- optional: the export cell (plain). First choice.
  text     = function(row) end,    -- optional: the display cell, escape-stripped by Plain. Second choice.
                                   -- Neither: row[key], when the row is a table.
  raw      = function(row) end,    -- optional: a machine sibling (copper, seconds, epoch), written as a
                                   -- column of its own right after this one when opts.raw is on
  rawLabel = "QtyRaw",             -- optional; default label .. "Raw"
  align    = "RIGHT",              -- optional: "RIGHT" right-aligns in markdown and text; else LEFT
}

-- A TABLE. Rows are any values, in display order.
tbl = { title = "Items", columns = { column, ... }, rows = { row, ... } }

-- A BOOK: several tables in one export.
book = { title = "Farm session", tables = { tbl, ... } }
```

A row is opaque to the library. It is only ever handed to the column's functions, or indexed by `key`
when it is a table, so a view hands over its own row objects (records, list entries, packed log
lines) with no copy. Unknown column fields (`sort`, `tip`, `width`, `color`) are ignored.

## `Serialize(data, format, opts) -> text, info`

| Argument | Meaning |
|---|---|
| `data` | a table `{ columns, rows }` or a book `{ tables }`. Anything else **raises at the call**: a host bug. |
| `format` | one of `FORMATS`. An unknown format **raises at the call**. |
| `opts.raw` | write the raw siblings. Default `true` for csv and tsv, `false` for markdown and text. |
| `opts.eol` | the line end. Default `"\r\n"` for csv (RFC 4180, Loot History's existing bytes), `"\n"` otherwise. |
| `opts.header` | write the header row. Default `true`. **A markdown table always keeps its header** (and its rule): it is not a table without one. |
| `opts.layout` | a book's layout: `"blocks"` (default) or `"sections"`. |
| `opts.sectionLabel` | the column `"sections"` prepends. Default `"Section"`. |
| `opts.maxWidth` | text format: a column is padded to its widest cell, capped here. Default `60`, floor `4`. |

**Every line ends in `eol`, the last one included**, in every format: a csv export is the header and
each row, each followed by CRLF, which is exactly what Loot History's `E:CSV` wrote. An empty book
(no tables) answers `""`.

`info` is `{ tables = n, rows = n, cells = n, secrets = n }`: body rows and body cells written (the
header and book titles are not counted; a raw sibling and a `Section` cell are), and the cells the
secret guard withheld. It is for the host's one debug line (debug-logging-§8: the size, never the
text).

### Cell normalization (`Cell`)

In this order:

1. **The secret guard first**, before any `type`, `tostring`, comparison or pattern call:
   `LibKa0s-Compat-1.0`'s `CanAccess(v)`, resolved at call time, else the client's `canaccessvalue`,
   else `not issecretvalue(v)`, else accessible. Not accessible → `""` and `wasSecret = true`
   (`info.secrets + 1`). It comes first because in the client `tostring` on a secret answers a secret
   string rather than raising, and that string poisons the `find`/`gsub` after it (Ka0s MultiMeters'
   finding).
2. `nil` → `""`.
3. A `number`: NaN, `math.huge` and `-math.huge` → `""`; otherwise `tostring(v)`, which keeps Loot
   History's bytes (its `csvField` used `tostring`).
4. A `boolean` → `tostring(v)`.
5. A `string` → `Plain(v)`.
6. Anything else (a table, a function) → `""`. A column that answers a table is a host bug, and an
   empty cell is better than `table: 0x…` in a spreadsheet.

### `Plain(s)`

Strips the client's UI escapes in one pass. `||` is held aside first, so an escaped pipe never starts
a code:

| In | Out |
|---|---|
| `\|cAARRGGBB`, `\|cn<NAME>:` and `\|r` | removed |
| `\|T…\|t` and `\|A…\|a` | removed |
| `\|H…\|h[text]\|h` | `[text]`: a link keeps its visible name |
| `\|K…\|k` | removed: a protected BattleTag string is never written out |
| `\|n` | one space |
| `\|\|` | one `\|` |

Coin texture markup stripped this way leaves `12 34 56`, which means nothing. That is why a money
column declares `export` (plain `Ng Ns Nc`) and `raw` (copper) rather than relying on `text`; see the
adopter rules below.

### Format escaping (after `Cell`)

| Format | Header | Field rule | Join | Line end |
|---|---|---|---|---|
| `csv` | the labels, through the field rule | RFC 4180: quoted when the cell holds `,` `"` CR or LF, an embedded `"` doubled. **Byte-identical to Loot History's `csvField`** (`tests/fixture_export.lua` carries it verbatim) | `,` | `\r\n` |
| `tsv` | the labels | tab, CR and LF each become one space; no quoting | tab | `\n` |
| `markdown` | `\| a \| b \|` then `\| --- \| ---: \|` (`---:` for a `RIGHT` column) | `\|` → `\\|`; CR and LF → one space | `\| ` … ` \| ` … ` \|` | `\n` |
| `text` | the labels, then a rule of `-` per column | CR and LF → one space; padded to the column's widest cell, counted in UTF-8 characters in pure Lua (no `strlenutf8`), capped at `maxWidth`: a longer cell is cut to `maxWidth - 3` characters plus `...` (three ASCII dots, never U+2026, so no byte the owner's font draws as a box reaches a player), never splitting a multi-byte character; a `RIGHT` column is padded on the left; the last column carries no trailing spaces | two spaces | `\n` |

### Books

- **`layout = "blocks"`** (default): each table in turn, separated by one empty line, headed by its
  title: a one-cell title row in csv and tsv, `### Title` in markdown, and `Title` underlined with
  `=` in text. An untitled table has no title line. The book's own `title` is not written; it is the
  modal's.
- **`layout = "sections"`**: valid only when every table has the same column keys in the same order;
  otherwise it **raises at the call**. It writes **one** table with a leading `sectionLabel` column
  holding each table's title, the layout a spreadsheet pivots on.

A single table (not a book) writes no title.

### The raw sibling

With `opts.raw` on, a column that has `raw` is followed by a column labeled `rawLabel` (default
`label .. "Raw"`, Loot History's existing `*Raw` convention), its cell `Cell(raw(row))`, right-aligned.
A view that already spells its raw columns out as columns of their own (Loot History's History set:
`vendorPrice`, `vendorPriceRaw`, …) declares no `raw` and is unaffected.

## The export modal

```lua
local win = Export.Window(descriptor)   -- a lazy HANDLE: no frame until the first successful Open
```

| Descriptor field | Since | Meaning | Default |
|---|---|---|---|
| `addonName` | **1** | **Required.** The skin owner, the close art's addon and the default names. | — (no handle) |
| `name` | **1** | The modal's global name (`UISpecialFrames`). | `addonName .. "ExportWindow"` |
| `copyName` | **1** | The copy window's global name. | `addonName .. "ExportCopyWindow"` |
| `copyTitle` | **1** | The copy window's title. | `"Export — Ctrl+C, then Esc"` |
| `font`, `fontSize` | **1** | The copy window's face, a font **path** (mono for csv and text), and its size. | none, `10` |
| `anchorTo` | **1** | `function() return frame end`, consulted on every `Open` and every copy `Show`; the modal and the copy window center on it while it is shown, else on `UIParent`. | none |
| `isLocked` | **1** | `function() return bool end`: `true` blocks the title-bar drag. | never locked |
| `strata` | **1** | The modal's strata: above a HIGH window, below the FULLSCREEN copy window. | `"DIALOG"` |
| `makeButton` | **1** | `function(parent, text, width, height, onClick, icon) return button end`, the host's own flat button. `icon` is `"spreadsheet"`. The label is written to `button.text` (a FontString) when the button carries one, else through `button:SetText`; a `button.icon` region is shown for csv and tsv and hidden otherwise. | `UIPanelButtonTemplate`, painted by `S.Button` when `addonName` is a registered skin owner |
| `onShow` | **1** | `function(frame)`, called on every `Open`, just before the frame shows (host chrome: Loot History's scale and opacity). | none |
| `onHide` | **1** | `function(frame)`, the host's after-hook on every close path, called after the shared menu is closed. | none |
| `onExport` | **1** | `function(info)` after each export; `info` is `Serialize`'s info plus `{ format, dataset, chars }`. **Never the text.** | none |
| `formats` | **1** | The handle's default format set and order (unknown names dropped). | `FORMATS` |
| `strings` | **1** | Overrides for `WINDOW_STRINGS`, key by key. | `WINDOW_STRINGS` |

```lua
win:Open(view) -> true | false, reason
view = {
  title    = "Export Holdings",                  -- the modal's title (else WINDOW_STRINGS.title)
  datasets = {                                   -- 1..n; with one, the Data set row is not drawn
    { key = "currentView", label = "Current View", get = function() return tblOrBook end },
    { key = "allData",     label = "All Data",     get = function() return tblOrBook end },
  },
  default  = "currentView",                      -- else datasets[1]
  formats  = { "csv", "tsv" },                   -- optional subset and order for this view
  opts     = { layout = "sections" },            -- optional Serialize opts for this view
  anchorTo = function() return frame end,        -- optional per-view override (a details window)
}
```

| Handle method | Since | Meaning |
|---|---|---|
| `win:Open(view)` | **1** | Shows the modal for `view`. Answers `true`, or `false, "view"` (no datasets) or `false, "widgets"` (no `Widgets.Dropdown` or `Widgets.CopyWindow`: **nothing is created**, and the host prints its own degraded line). |
| `win:Hide()` | **1** | Hides the modal, if built. |
| `win:Export(key, format)` | **1** | The button's body, callable headless once a view is open: `get` → `Serialize(data, format, view.opts)` → the copy window's `:Show(text)` → `onExport`. Answers the text, or `nil` with no view open or no such dataset. A `get` that answers nil exports an empty table. Defaults to the modal's current choice. |
| `win:GetFrame()` | **1** | The modal, or `nil` before the first successful `Open` (a test seam). |
| `win:GetCopyWindow()` | **1** | The `Widgets.CopyWindow` handle, built lazily; `nil` without Widgets (a test seam). |
| `win:GetChoice()` | **1** | `format, datasetKey`, what the modal holds now (a test seam). |

Frame fields a host may read: `frame.title` (the title string), `frame.titleBar`, `frame.dataset` and
`frame.format` (the two `Widgets.Dropdown`s), `frame.button`, `frame.closeButton` and
`frame.headerButtons` (HeaderButtons' answer).

### Behavior

- **Built once, by name**, on the first `Open`. A frame carrying a global name is never rebuilt, and a
  refused build creates nothing: `Open` checks `Widgets.Dropdown` and `Widgets.CopyWindow` before
  creating anything.
- **Layout** (`WINDOW`, 372 wide): the title band 30 high, then the Data set dropdown, the Format
  dropdown and the button, each 24 high at 32 px pitch from 40 px down, 16 px in from each side. The
  height is 182, or 150 when the Data set row is hidden (one dataset). The button reads
  `Export to CSV`, `Export to TSV`, `Export to Markdown` or `Export to Plain text`. The word stays (Loot
  History's "no mark on export" ruling); the mark handed to a host button is `spreadsheet`, shown for
  csv and tsv only.
- **Memory**: within the session the handle remembers the last format and, per view title, the last
  dataset key. A remembered format the view does not offer falls back to the view's first; a
  remembered key the view lacks falls back to `view.default`, else the first dataset. Nothing is
  persisted, so no schema row and no settings-panel row are needed in any adopter.
- **Chrome**: a companion window (standalone-windows): `Widgets.HeaderButtons(bar, { companion =
  true })` draws the close alone (`Core.MakeCloseButton` with no Widgets header). `Core.ApplySkin(f,
  nil, owner)` lays the window, painted by the owner's Shell when `addonName` is a registered skin
  owner, and the owner's `S.Header` lays the title band; an unregistered owner gets Core's skin.
  Toplevel, clamped, movable unless `isLocked()`. Registered in `UISpecialFrames` by name, with the
  type check.
- **Every close path closes the shared menu**: the frame's `OnHide` calls `Widgets.CloseMenu()`, then
  `descriptor.onHide(frame)`.
- **The copy window**: one `Widgets.CopyWindow` per handle, built lazily with `copyName`, `font`,
  `fontSize`, `copyTitle`, and an `anchorTo` reading the open view's `anchorTo`, else the descriptor's.
  Text goes in through `:Show(text)`, so the selection-order contract stays in one place. The copy
  window's own contract is the Widgets document's *The copy window*; it is unchanged.
- **Combat**: allowed. Nothing here is protected. The serializer is synchronous, O(rows × columns);
  the text format makes two passes (widths, then lines).

**Both clients.** Retail (Midnight) and WoW Forever run the same code. Only Frame, Button, EditBox,
Backdrop and UIPanel templates are used, the ones `WidgetsCopyWindow.lua` already relies on in both.
On WoW Forever there is no `issecretvalue` or `canaccessvalue`, so the guard answers "accessible".
UTF-8 width counting is pure Lua. No `C_*` namespace is touched.

**Secret-value safety.** Every cell passes `Cell`, and `Cell` asks first. A secret becomes an empty
cell, counted in `info.secrets`, so a host's debug line can say "3 cells withheld" without the values.
Column functions run in the host's code, and the host remains responsible for not doing arithmetic on
a secret before returning it: return the raw value and let the library guard it.

**Taint safety.** No secure template, no protected call, no hook on a Blizzard frame or function. The
pickers are Widgets' own dropdown, never `UIDropDownMenu`. The only Blizzard global written is
`UISpecialFrames` (a `table.insert` of a name), which the copy window already does.

## Rules for an adopting view

1. Columns describe **what the player sees, in display order**. Rows are the **rows currently shown**:
   filters, sort and group applied, with collapsed or virtualized rows included. Export the data, not
   the viewport.
2. A money column declares `export` (plain `Ng Ns Nc`) and `raw` (copper). A duration declares
   `export` (`1h 23m`) and `raw` (seconds). A timestamp declares `export` (`YYYY-MM-DD HH:MM`) and
   `raw` (epoch).
3. A rate's `raw` is rounded to an integer (`math.floor(x + 0.5)`), so the spreadsheet does not get
   `1234.5678901234`.
4. A column that is only decoration (an icon, a star) declares an `export` with a word (`best`) or is
   left out of the export set.
5. A view with many columns (Loot History's History set, about 55) offers `formats = { "csv", "tsv" }`:
   that many columns are unreadable as Markdown or plain text.

## What a consumer owes

**Nothing until it adopts.** Every TOC loads `LibKa0s.xml`, so a re-vendor brings both files unused
and harmless. A test harness that hand-types the library's file list adds `Export.lua` and
`ExportWindow.lua` after `WidgetsDragPlace.lua`. A host that adopts:

```lua
-- core/ExportSetup.lua (or beside the host's other LibKa0s seams)
local Export = LibStub("LibKa0s-Export-1.0", true)
local handle
function NS.ExportWindow()
  if handle or not (Export and Export.Window) then return handle end
  handle = Export.Window({
    addonName  = addonName,
    name       = "LootHistoryExportWindow",       -- keep a name the host's layer table already names
    copyName   = "LootHistoryExportCopyWindow",
    font       = NS.Constants.FONT_MONO,
    anchorTo   = function() return NS.Browser:GetWindow() end,
    isLocked   = function() return NS.Browser:IsLocked() end,
    makeButton = function(p, text, w, h, onClick, icon)
      return NS.Browser.MakeFlatButton(p, text, w, h, onClick, { icon = icon })
    end,
    onShow     = function(frame) NS.Browser:ApplyChrome(frame) end,
    onHide     = function() --[[ the host's after-hook ]] end,
    onExport   = function(info)
      NS.Debug("UI", "export %s: data set=%s, %d chars, %d cells withheld",
        info.format, tostring(info.dataset), info.chars, info.secrets)
    end,
  })
  return handle
end

-- a tab's Export button
local win = NS.ExportWindow()
local ok = win and win:Open({
  title = "Export Holdings",
  datasets = { { key = "currentView", label = "Current View", get = function() return HT.ExportTable(...) end } },
})
if not ok then NS.Print(NS.LIBKA0S_MISSING .. ", so the export window is unavailable.") end
```

A host's library-absent stub of the major owes `Serialize`, `Cell`, `Plain`, `IsBook`, `Window`,
`FORMATS`, `FORMAT_LABEL`, `WINDOW` and `WINDOW_STRINGS` (the manifest beside this document,
`members-1.1.json`); a `Window` stub that answers nil degrades every Export button to the host's
missing-library line.

## Where this differs from the design note

The design note (`inputs/issue-LK-122.md`) was followed, with these rulings made while building it:

- The text format's ellipsis is three ASCII dots, not U+2026: `tests/test_prose.lua` forbids any
  non-ASCII byte but the em dash in the shipped library, because the owner's font draws one as an
  empty box. The cap's floor is 4 so a cut cell keeps at least one character.
- A markdown table always keeps its header and rule; `opts.header = false` applies to csv, tsv and
  text.
- Every format ends every line in `eol`, the last included (the note said so for csv).
- `WINDOW`, `WINDOW_STRINGS` and `win:GetChoice()` are added: the geometry and words as data, and a
  seam for the modal's current choice.
- `onShow(frame)` runs on every `Open`, before the frame shows.

## Tests

`tests/test_export.lua` (the serializer, 24 cases, headless) and `tests/test_export_window.lua` (the
modal, 14 cases, on the fixture client), sharing `tests/fixture_export.lua` (Loot History's reference
quoter and a corpus of tricky cells). `tests/test_versioning.lua` covers the `tests/majors.lua` row,
the pairing guard, `lib.MODULES` against `CHANGELOG.md`, this document and its manifest.

Smoke (the adopting host's, in-game, both clients): every Export button opens the modal with the
expected datasets and formats; csv and tsv paste into a spreadsheet with the columns lined up and the
raw columns as numbers; Markdown pastes into Discord as a table, **verify that `|` survives the EditBox
and the clipboard as single pipes**; tsv's tabs survive the EditBox; an export in combat raises no
error and no taint report (`/console taintLog 1`). If tabs do not survive, tsv leaves `FORMATS` in a
later minor rather than being worked around.

## Moving to version 2.3

**Take it; nothing to change.** `Serialize` is now the stepped job run in one call and writes the same bytes. The modal builds an export over `STEP_ROWS` (1000) rows a step a frame through LibKa0s-Stepper-1.0 when it is loaded, so a host suite that clicks the button over more rows and reads the copy window in the same call drains the frames first, or calls `win:Export(key, format)`, which stays synchronous. A suite pinning `MODULES` re-pins `{ Export = 2, ExportWindow = 3 }`. See [version 2.3](./version-2.3-docs.md).
