# `LibKa0s-Widgets-1.0` — version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.3

> **This document is the source of truth for this version of this major.** Anything else in this
> repo that describes the Widgets surface points here rather than restating it. It describes the
> contract *as it is at this version* — not as it is now, unless this version is also the current
> one.

| | |
|---|---|
| Major | `LibKa0s-Widgets-1.0` |
| Files and minors | `Widgets.lua` **35** · `WidgetsDropdown.lua` **4** · `WidgetsReorder.lua` **9** · `WidgetsDragHandle.lua` **19** · `WidgetsDragHandleTip.lua` **3** · `WidgetsLineChart.lua` **8** · `WidgetsAutocomplete.lua` **9** · `WidgetsCopyWindow.lua` **10** · `WidgetsHeader.lua` **8** · `WidgetsBar.lua` **2** · `WidgetsDragPlace.lua` **3** · `WidgetsFramePick.lua` **1** · `WidgetsFade.lua` **1** · `WidgetsSearchBox.lua` **2** · `WidgetsLoading.lua` **1** · `WidgetsVirtualList.lua` **1** · `WidgetsReorderPool.lua` **2** · `WidgetsVirtualBand.lua` **2** · `WidgetsMarker.lua` **1** · `WidgetsToolScale.lua` **1** · `WidgetsSaveBox.lua` **3** |
| Shipped in | v1.152.0 |
| Status | **Current** |
| Supersedes | [version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.2](./version-35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.2-docs.md) (v1.151.1) — a save box could lose its bottom line |
| Superseded by | — |
| Requires | `LibKa0s-Core-1.0` minor ≥ 1 (`NEEDS_CORE = 1`, unchanged); a locked grip needs Core minor 22 (`isLocked`), resolved through the grip itself; the pixel edges need Core minor 16 and `opts.pixelStopAt` CorePixel 3 (`PixelStop`), each resolved at call time; `LibKa0s-Skin-1.0` is resolved at call time and is optional |
| Confirm in-game | `LibStub("LibKa0s-Widgets-1.0").MODULES` → `{ Widgets = 35, WidgetsDropdown = 4, WidgetsReorder = 9, WidgetsDragHandle = 19, WidgetsDragHandleTip = 3, WidgetsLineChart = 8, WidgetsAutocomplete = 9, WidgetsCopyWindow = 10, WidgetsHeader = 8, WidgetsBar = 2, WidgetsDragPlace = 3, WidgetsFramePick = 1, WidgetsFade = 1, WidgetsSearchBox = 2, WidgetsLoading = 1, WidgetsVirtualList = 1, WidgetsReorderPool = 2, WidgetsVirtualBand = 2, WidgetsMarker = 1, WidgetsToolScale = 1, WidgetsSaveBox = 3 }` |

## What changed at this version: the bottom line stays (`SB-LK-06`)

Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`. `WidgetsSaveBox.lua` 2 -> **3**; every other file stays at its minor. No member is added.

- **A save box is whole pixels and a quarter tall**, the number of pixels nearest to `SAVE_BOX.HEIGHT` units, and is laid again when the scale changes. At 20 units its bottom could stand a hair off a whole pixel, where the client dropped the line there (the owner, WoW Forever, UI scale 0.64). A height the host sets is left alone, and a client without `PixelUtil` keeps 20 units.
- **It is for an addon's own windows alone**, by the owner's ruling of the same day. A settings page keeps AceGUI's box.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `WidgetsSaveBox` 2 re-pins 3, and one that reads the box's height from the frame reads a fraction over 20.

Cases: `tests/test_widgets_savebox.lua`.

## What changed at version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.2: the green outlives the box (`SB-LK`)

Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`. `WidgetsSaveBox.lua` 1 -> **2**; every other file stays at its minor. No member is added.

- **`"justSaved"` belongs to the key, not to the box.** A box built or bound again for a key saved less than `SAVE_BOX.JUST` seconds ago shows what is left of them. It takes the key in the same `drafts` table and the text that was saved: another key, another table or another stored text is `"saved"`. A box with no `drafts` table of the host's keeps its own, so nothing is carried to its replacement. Text typed since, and Escape, end it.
- **A box built inside `onSave`** for the key being saved hears how the save went: green when it was stored, the text back and unsaved when it was refused. At minor 1 it stayed plain, or empty of the refused text, until the next bind.
- **A bind that changes nothing makes no garbage**, a stored text with spaces around it included.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `WidgetsSaveBox` 1 re-pins 2, and one that expects `"saved"` on a key left and come back to inside the two seconds expects `"justSaved"`.

Cases: `tests/test_widgets_savebox.lua`.

## What changed at version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1.1: the save box (`SB-LK`)

Ka0sAddonsCommonTasks `docs/2026-12-31-SAVE_BOXES/`. `WidgetsSaveBox.lua` **1**, new, loaded after `WidgetsToolScale.lua`; every other file stays at its minor. A one-line box whose text is stored tells the player whether it is.

### The rule

- **It stores on Enter or a click on its Save button, and on nothing else.** Letting go of the keys, hiding the window and a repaint store nothing.
- **Four states**, which `onState` and `SaveBoxState` name:

| State | Meaning | Edge | Button |
|---|---|---|---|
| `"empty"` | Nothing typed and nothing stored | the plain one | `Save`, muted |
| `"unsaved"` | The text differs from what is stored | orange (`sem.warn`), with or without the keys | `Save`, lit (`btnPrimary.*`) |
| `"justSaved"` | Stored within the last `SAVE_BOX.JUST` (2) seconds | green (`sem.good`) | a check mark and `Saved` |
| `"saved"` | The text is what is stored | the plain one | a check mark and `Saved` |

- **Unsaved text stays** until it is saved, taken back with Escape, or the session ends, and is only ever shown for the key it was typed for.
- **Escape** puts the stored text back and lets go of the keys.
- **A refused save** leaves the text, unsaved: `onSave` answered `false`, or raised (which still reaches the error handler), or bound the old stored text back while it ran without answering `true`.
- **Emptying a stored text** is a change, and saves as empty.
- **An add box** (`add = true`) has nothing stored: it is unsaved while it holds text, and a save empties it.
- **A secret or unreadable text** is never compared and never stored.

### `SaveBox(parent, width, opts) -> EditBox` (Since `WidgetsSaveBox` 1)

| `opts` field | Meaning |
|---|---|
| `owner`, `panel` | The skin owner, and `true` for a box on its settings page. |
| `hint` | The words over an empty box. |
| `maxLetters` | `SetMaxLetters`. |
| `add` | An add box. |
| `word`, `savedWord` | The button's words, over `SAVE_BOX_STRINGS`. |
| `tail` | A frame of the host's laid inside the box between the text and the button (a counter). It is parented to the box, and the text clears it as it is sized, shown and hidden. |
| `onSave(text, box)` | Store the text, trimmed. `false` refuses it. A host that repaints the box from here binds what it stored, which the box then shows; one that may tidy the text back to what was stored already answers `true`. The text is out of `drafts` while this runs, and back when refused. |
| `onState(state, box)` | On a change only. |
| `onEscape(box)` | After the text is put back. |
| `drafts` | A table of the host's that keeps unsaved text by key; several boxes may share one. **Session memory: never put it in a SavedVariable.** Without one each box keeps its own. |

`box.save` is the button, `box.hint` the hint and `box.tail` the tail. A host extends the box with `HookScript` and never sets `OnTextChanged`, `OnEnterPressed`, `OnEscapePressed`, `OnEditFocusGained` or `OnEditFocusLost`, nor its text insets. The box is `SAVE_BOX.HEIGHT` (20) tall.

### The calls (Since `WidgetsSaveBox` 1)

| Member | Contract |
|---|---|
| `SaveBoxBind(box, key, stored)` | What the box is for, and what is stored for it. Another key leaves the old one's unsaved text in `drafts`, brings back the new one's and lets go of the keys, so a host that focuses the box binds it first. The same key only moves the stored text. Safe on every paint: it touches the text only when it is not what belongs there. A `nil` key keeps no unsaved text past the next bind to a key, and an unreadable (secret) one none past the next bind at all, as two of those cannot be told apart. An add box ignores `stored`. |
| `SaveBoxState(box)` | The state, or nil for any other frame. |
| `SaveBoxSubmit(box)` | What Enter and the button do. `true` when stored. |
| `SaveBoxRevert(box)` | What Escape does, keeping the keys. |
| `SAVE_BOX` | `{ HEIGHT, INSET, JUST, MIN_BUTTON }`, read-only. |
| `SAVE_BOX_STRINGS` | `{ SAVE, SAVED }`, for a host to translate. |

- **The state edge is drawn over the box's border**, on a frame of its own, so nothing that recolors the border on focus, on blur or at a skin switch can hide it.
- **The check mark is Media's `confirm`**, already in every host's `LibKa0s icons:` line, and the client's check art with no owner.
- Colors are read from existing tokens and follow a skin switch: `sem.warn`, `sem.good`, `btnPrimary.bg`, `btnPrimary.hoverBg`, `btnPrimary.text`, `text.disabled`, `input.border` and `input.borderSize`.

```lua
local box = W.SaveBox(row, 180, {
  owner = "BetterWho", hint = "Add a note", maxLetters = 200, drafts = drafts,
  onSave = function(text) NS.SetNote(row.name, text) end,
})
-- on every paint of the row
W.SaveBoxBind(box, person.name, NS.Note(person.name))
```

**What a consumer owes at its re-vendor:** nothing in code. A harness that loads library files by name adds `WidgetsSaveBox.lua` after `WidgetsToolScale.lua`, and a stand-in held to the surface adds the seven members. **To adopt:** a host's own one-line boxes that store text, each with a smoke row whose Result is blank. Not for a search or filter box, a copy or export box, a dialog with its own Save, Add or Send button, or a slider's number box.

Cases: `tests/test_widgets_savebox.lua` and `tests/test_widgets_savebox_skin.lua`.

## What changed at version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1: a window says its rows are samples (LibKa0s#171)

Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`. An export made while a host's test mode or simulation runs read exactly like a real one. The export dialog (Export's `marker`) and the copy window both have to say so, and this major holds the one place their strip is kept.

### `TitleMarker(frame, spec)` (Since `WidgetsMarker` 1)

Shows one line under `frame`'s title bar, or takes it away, and answers the height the window's body moves down by: `TEST_STRIP.HEIGHT` (18) while a strip shows, else 0. **The caller moves its own body.**

| `spec` field | Meaning |
|---|---|
| `kind` | `"test"` for the amber strip, `"sim"` for the cyan one. Anything else, or no `spec`, is no strip. |
| `text` | The words. Not a string: an empty strip. |
| `owner` | The skin owner, the host's folder name. |
| `titleBar` | The bar the strip hangs under (`TestStrip`'s docking); without it, the frame's top edge. |

- Call it again with another kind, another text or none: the other strip is hidden first. A frame gets at most two strips, one a kind, made on first need and kept on `frame.__markers`; a frame that is never marked gets none.
- The strip is `TestStrip` with `dock = "title"`, `onEnd` and `sim` left out: it states what the rows are and does not end the mode, so it has no menu.
- `tests/test_widgets_marker.lua`: 13 cases, the copy window's among them.

### The copy window's marker: `win:Show(text, marker)` (Since `WidgetsCopyWindow` 10)

`marker` is `{ kind = "test" | "sim", text = "..." }`. With one, the copy window shows the strip under its title bar and the text starts 18 lower; the text itself is exactly what was given. A Show with none hides the strip and moves the text back. A handle never handed a marker makes no strip, so every call written before this version draws the window it drew.

## Also at version 35.4.9.19.3.8.9.10.8.2.3.1.1.2.1.1.2.2.1.1: the tool window scale (LibKa0s#167)

Ka0sAddonsCommonTasks `docs/2026-12-28-ISSUE_BATCH/`, item `LK-167`. The library draws up to seven windows for an addon: the debug console, the copy window, the export dialog, the performance panel, the step panel of a simulation, the icon browser and the skin picker, each at scale 1 whatever the addon's own Master scale. The player gets one setting for them, separate from Master scale, and this major holds the one helper they all call. `WidgetsToolScale.lua` is new at minor **1**; `WidgetsCopyWindow.lua` calls it inside its unreleased minor 10.

| Member | Contract |
|---|---|
| `TOOL_SCALE` | `{ MIN = 0.5, MAX = 2, STEP = 0.05, DEFAULT = 1 }`, read-only. |
| `ToolScale(owner) -> number` | The `toolScale` of the owner's `RegisterFade` source, read at every call and clamped to the range. 1 with no source, no key, or a value that is not a plain number (a string, NaN, a secret). |
| `ApplyToolScale(frame, owner, factor) -> number` | Gives `frame` that scale, times `factor()` when `factor` is a function answering a plain number above 0, and answers the scale. The frame is kept, weakly, with its owner and factor. |
| `RefreshToolScale(owner) -> number` | Applies again to every window kept for `owner`, shown or not, and answers how many there are. For after a write. |

- **Opt-in.** With no `toolScale`, no factor and no scale applied before, `SetScale` is never called: an addon that takes nothing new keeps every window as it is, a scale it set itself included.
- **A window grows around its own center.** It is anchored `CENTER` to `UIParent`'s `BOTTOMLEFT` at the same place in its new units. A window that cannot say where it is (never laid out) changes scale and keeps its points. **A caller that places its window does so after the call**, and divides an offset it means in screen units by the answered scale.
- **An apply at the scale the window already has does nothing**: no `SetScale`, and its points stay. The
  client answers a scale as a 32-bit float, so two within 0.0001 are the same.
- **`frame.__onToolScale(frame, scale)`**, when a frame carries it, is called by `RefreshToolScale` after that frame's scale moved. The step panel re-reads a dragged point there.
- Two things keep scale 1: the shared dropdown menu, one frame for every addon parented to `UIParent`, and the icon browser's full-screen click-catcher.
- `tests/test_widgets_tool_scale.lua` (the helper) and `tests/test_tool_scale_windows.lua` (each window at 1, 2 and 0.5).

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning the `MODULES` table adds `WidgetsToolScale = 1`; a harness that loads library files by name adds `WidgetsToolScale.lua` after `WidgetsMarker.lua`.

**For a host that adopts it**, four things:

1. Pass `toolScale = true` to `FadeRows`.
2. Add `toolScale = 1` beside the fade defaults (`FadeDefaults({ toolScale = true })` answers all four), and to whatever the host's search, reset and settings audit list by key.
3. Make sure the `RegisterFade` source answers `toolScale`. A source that hands over the stored table already does; one that builds a table adds the key.
4. A host that replaces the row's `onChange` calls `W.RefreshToolScale(addonName)` itself.

A host with a Master scale of its own that reaches the export dialog passes `scale = function() return masterScale end` in the export descriptor, and calls `W.RefreshToolScale(addonName)` when Master scale changes instead of `SetScale` on the dialog.

## What changed at version 35.4.9.19.3.8.9.9.8.2.3.1.1.2.1.1.2.2: the search box never re-fires itself (`FU-LK-SBLOOP`)

FU-LK-SBLOOP of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, from the owner's in-game debug log of 2026-12-22 (WoW Forever 1.60.1). `WidgetsSearchBox.lua` 1 -> **2**; every other file stays at its minor, and no member moves.

**What the log showed.** Item Search's box (`debounce = 0`, its `onChange` re-arming the host's own 0.25 s type-ahead timer) handed `onChange` the same text once a frame, hundreds of `typed "frostsabe"` lines a second after the owner had stopped typing, and before any key the empty box ran the host's empty path once a frame. The host's timer, re-armed by every call, never ran, so the type-ahead search waited for Enter; and no caret blinked in any library search box, in any addon.

**The cause.** Minor 1's `OnTextChanged` set the text insets on **every** change (the clear mark's right inset, `syncClear`). In the client `SetTextInsets` re-lays the edit text and fires `OnTextChanged` again (`userInput` false, on the next frame), which set the insets again: a loop, once a frame, for as long as the box was shown, each pass resetting the caret's blink. It arrived with `PL-LK-148` (the clear mark, v1.137.0), which matches when the type-ahead broke.

**The rule from minor 2** (`WidgetsSearchBox.lua`'s header, *THE CLIENT'S RE-FIRE*):

- **Insets.** Set only when the right inset moves, as the clear mark appears or goes; the last one set is kept on the box from construction. A change that leaves the mark where it was sets nothing.
- **No change.** A change that is **not typed** and carries the text the box held at its **previous change** does not reach `onChange` when it arrives inside the box's own inset call, or while a typed change waits (which it leaves waiting, so the debounce still runs it once), or when `onChange` last had that same text. A client re-fire is therefore inert wherever it comes from, at once or on a later frame.
- **Still at once, as documented:** a host's `SetText` of **different** text; a host's first `SetText` before `onChange` had anything (a fresh box's `SetText("")` still runs the host's empty path once); Enter, `SearchFlush` and the focus loss; and the clear mark's click, which always runs the path once, even over a box already empty.
- **What a host no longer gets:** a second `onChange` for `SetText` of the text the box already holds and `onChange` already had. It already has that search. A host that wants its list rebuilt without a text change calls its own refresh, not `SetText`.

`tests/test_widgets_searchbox_debounce.lua` gains four cases over boxes whose `SetTextInsets` re-fires `OnTextChanged`, on the next frame (pumped by the test) and inside the call: the insets move only with the mark; no frame with no key hands `onChange` anything, before typing, after it and after a clear; the re-entrant fire neither recurses nor runs the first key early; a host's same-text `SetText` is inert and different text, a pending key's undo and the mark's click on an empty box still run. All four are red under minor 1.

**What a consumer owes at its re-vendor:** re-pin a suite that pins `WidgetsSearchBox` 1 or the Widgets `MODULES` set to 2. Nothing in code, unless a host relied on `SetText` of unchanged text to run `onChange` again (read at v1.139.1: Bank Ledger, Drop Watcher, Item Search, Loot History and the icon browser each either set only different text or apply their own search after `SetText`).

## What changed at version 35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2: the pooled reorder list's kinds, heights, host widgets and stepped first build (`FU-LK-POOL`)

FU-LK-POOL of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/` (03_SPEC.md 1.2, extensions E1 and E2 (a)-(d) of its `inputs/recon/libka0s-pool-keep.md`), the owner's call C6: **rewrite now, option A (pool the same rows)**, so that the sites that stayed on `ReorderList` (Consumable Master's Category, CategoryComposite, CategoryPoison and MacroBarSlots, Quick Comms' two reorder lists, Character Ledger's BoxList) move onto `ReorderPool` and each keeps its rows as drawn today. `WidgetsReorder.lua` 8 -> **9** and `WidgetsReorderPool.lua` 1 -> **2**. `WidgetsVirtualBand.lua` stays at **2**: in the same unreleased minor it publishes its binary search over tops as the internal `lib.__bandTops`, which the pool's hit test calls, so the layout core has one copy. **Everything is opt-in**: a `ReorderList` controller and a `ReorderPool` list that pass none of the new options draw and drag exactly as at the version before, frame for frame and byte for byte in the perf suite.

### The drag engine's seams (Since `WidgetsReorder` 9)

The drag (`ReorderList`'s, which `ReorderPool` reads through `lib.__reorderEngine`) asks the list being dragged two questions, when the list carries the answer:

- **`list.__dropAt(row, dy)`**: where the carried row lands, `dy` px from where it was picked up (down is positive). The pool's answer is a hit test by tops. Without it the target is `floor(dy / stride + 0.5)` rows away, as before.
- **`list.__clamp(from, to)`**: the index a drop from `from` aimed at `to` lands on. The pool's answer keeps a drag inside its section. Without it the target is clamped to the list's ends and its `boundary`, as before.

Both are `__`-prefixed: internal seams the pool installs, not host options. The insertion line still anchors to the target row's frame, and `onMove` still fires once, only for a drop somewhere new.

### `RowBox(parent, opts)` and `ReleaseRowBox(box)` (Since `WidgetsReorder` 9)

The collection's row box on its own, for a list that draws the boxes and is not reordered (a table of labels, a list whose order is fixed), where a host used a `ReorderList` only for its boxes. `RowBox` takes a box from the same free list a `ReorderList`'s boxes come from, puts it one frame level below `parent` (inset `opts.inset` px, 0 by default), paints it in the plain or the muted pair (`opts.dimmed`), from `opts.owner`'s skin with `opts.panel` as `ReorderList`'s, and answers it. `ReleaseRowBox(box)` gives it back (hidden, unanchored, off `parent`) and answers true; again, or for anything `RowBox` did not hand out, it answers false. A host whose `parent` goes back to a framework's pool releases the box first.

### The extended list (Since `WidgetsReorderPool` 2)

A `ReorderPool` that passes **any** of `kinds`, `height`, `measured`, `firstRows` or `step` is **extended**. Everything minor 1 offered still holds on it, with the differences below. A list that passes none is minor 1's.

**(a) Heights.** Each row is its kind's height: a number, or `height(index, rl)` (under pcall; a raise or an answer that is not a number of 0 or more is `rowHeight`), or, for a **measured** kind, what its `bind` answers: `spec.height`, or a bare number; with no answer, the frame's own height after the bind, else `rowHeight`. Rows sit at cumulative tops, each `gap` px under the last (a kind's `gap`, else `opts.gap`, else `stride - rowHeight`, so a list of one height lays minor 1's tops), and the row and its handle are set to the row's height. `Height()` is the last row's bottom. A drag lands on the row holding the carried row's middle, found by the band's binary search over the tops, not by the stride.

**(b) Kinds.** `opts.kinds = { [name] = kind }` and `opts.kindOf(index, rl)`, which names each index's kind (required with more than one kind; with one, every index is that kind). A kind:

| Field | Meaning |
|---|---|
| `create`, `bind` | As the list's, for this kind's rows; each falls back to `opts.create` / `opts.bind`, and a kind with neither `bind` raises |
| `height`, `measured`, `gap` | (a) above |
| `fixed` | A heading or a rule: no handle and no box, **never a drop target**, and it **splits the list into sections**; a drag stays inside the section it started in. `boundary` (list indexes) splits a section once more |
| `rowBox` | `true` or `false` to box this kind's rows or not; by default every kind that is not `fixed` is boxed, unless `opts.rowBox = false` |
| `release`, `restyle` | (c) below, for this kind's rows |
| `rowType` | This kind's frame type |

Each kind has its own pool of rows, made once and bound again on every repaint; a repaint whose kinds sit at other indexes reuses each kind's rows. An index whose `kindOf` names no kind reaches the error handler and is drawn as the first kind by name. **Indexes are list indexes, headings included**: `bind(row, index, rl)`, `RowFor(index)` and `boundary` take them. **`onMove(from, to)` takes data indexes**, headings left out, so the host moves its data list as it did; `rl:DataIndex(i)` (and `row.dataIndex`) is the data index list index `i` shows, nil for a heading. `Stats()` adds `laid`, `data` (the data rows among the count) and `builtBy` (rows built a kind).

**(c) The host's own widgets.** A row may hold widgets the host acquired in `create`, AceGUI widgets among them, as long as they are parented by frame only (`widget.frame:SetParent(row)`) and are never children of the page's scroll, so the page's `ReleaseChildren` never takes them. The row's height is its kind's, not what a Flow layout measures.

| Member or option | What it does |
|---|---|
| `opts.release(row, rl)` (or a kind's) | Gives back what `create` acquired, under pcall, once a row |
| `rl:Release()` | Every row's `release`, every row hidden, a drag and a stepped build stopped; the list is empty (`Height()` 0) until the next `Refresh`, which dresses each row it shows with `create` again (the frames are kept). A list built with `firstRows` or `step` is built in steps again: that `Refresh` dresses its first K rows and steps the rest. Minor 1's lists take it too |
| `rl:Attach(parent)` | The list's frame onto `parent` (a page's holder), anchored to its top edge and shown |
| `rl:Park()` | The list's frame off its holder and onto the library's hidden attic, a drag and a stepped build stopped, every row kept: the holder can go back to its framework's pool. This is Consumable Master StatPriority's hand-rolled `SetParent(attic())`, promoted |
| `rl:Destroy()` | `Release`, then `Park`, and the list is spent: `Refresh`, `Attach` and a drag do nothing after it. Idempotent |
| `opts.restyle(row, rl)` (or a kind's) | Runs on every dressed row when a `Refresh` finds the owner's skin moved (the box, handle or ghost colors it reads changed), and on `rl:Restyle()`; not on a first build. Minor 1's lists take it too |

**(d) A stepped first build.** `opts.firstRows` (K; with `step` alone, `REORDER_POOL.FIRST_ROWS`, 8) builds and binds the first K rows in the call, and the rest through `LibKa0s-Stepper-1.0`, a step a frame: each step lays out and binds rows until about the step budget (Stepper's, 5 ms) would be passed, or `opts.stepRows` rows (`REORDER_POOL.STEP_ROWS`, 4, with no clock to time it), then sets the list's height and tells `opts.onStep(rl, laid, count)` (the host sets its holder's height there). The Stepper times the whole step, so each step's rows get the budget less what the step before spent after its rows (the height and `onStep`): a host that lays its page out again in `onStep` costs the next step's rows that much. `opts.step = true`, or a table carrying Stepper's `budget`, `combat`, `lifecycle` and `debug` and a `name`. While the build runs:

- `Height()`, `RowFor`, `Stats().laid` and a drag cover the rows built: **a drop lands only on a row built**.
- A `Refresh` binds the rows built so far again and goes on from there (never back to K).
- A hide, `rl:Cancel()` (a host's stand-down) and the Stepper's `lifecycle` latch stop it; the next `Refresh` or show of the list takes it up again.
- `rl:Step(budget[, all])` runs one step now (every row with `all`), answering true once every row is built. With no Stepper loaded, the build is whole in the call.

Once every row is built the build is over, and every later `Refresh` binds every row at once, as a repaint does.

**New members:** `RowBox`, `ReleaseRowBox` (`WidgetsReorder` 9) and `REORDER_POOL` (`WidgetsReorderPool` 2), `{ FIRST_ROWS = 8, STEP_ROWS = 4, BUDGET_MS = 5 }`, read-only in effect. On the list: `DataIndex`, `Step`, `Release`, `Attach`, `Park`, `Destroy`, `Restyle`.

**Measured offline** (`tests/perf.lua`, its Widgets lists in `tests/perf_widgets.lua`, mock frames, one machine): 25 entries, a 12 px heading every sixth and rows of 28 and 44 px, open in 10.7-12.9 ms with 66 frames (a heading makes no handle or box) and 2,004,005 bytes; a repaint makes no frame and binds 25 in 3,328 bytes; a drag clamped at a heading with the host's repaint, 5,152 bytes. A 48-row stepped first build draws 8 rows in its first frame (4.8-5.2 ms, 25 frames) and the other 40 in 4 steps, the largest 4.8-5.0 ms. Minor 1's three scenarios are byte for byte as before. `tests/test_widgets_reorder_pool_ext.lua` (new, 32 cases) pins it; `tests/test_widgets_reorder_pool.lua`'s 18 cases stand unchanged, the minor pin moved.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `WidgetsReorder` 8 or `WidgetsReorderPool` 1, or the Widgets `MODULES` set, re-pins to 9 and 2. **To adopt** (the owner's C6): each site that stayed on `ReorderList` moves by *Migrating a site that stayed on `ReorderList`*, below.

### Migrating a site that stayed on `ReorderList`

*Migrating a `ReorderList` site to `ReorderPool`* (under version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1, below) still applies; these are the steps for the three reasons it gave a site for staying.

1. **Rows of more than one height.** Give the list `height` (a number or `fn(index, rl)`), or kinds with their own heights, or `measured = true` with `bind` answering `{ height = h }` for wrapped text. Keep `stride` and `rowHeight` as the site had them, or set `gap`: the tops then match the old stride's.
2. **Headings or rules inside the list.** Make each one an index of a `fixed` kind (`kinds.head = { fixed = true, height = 12, create, bind }`) and name it in `kindOf`. Its row draws no handle and no box, and a drag stays inside its section, so a site that split one list into a list a section (Character Ledger's `alongside`) or used `boundary` around an AceGUI `Heading` (Consumable Master's MacroBarSlots) may keep one list. `onMove` already reports data indexes; read `rl:DataIndex(i)` (or `row.dataIndex`) in `bind` where the data row is needed.
3. **Rows that hold the host framework's widgets.** Acquire them in `create` and parent their frames to the row (`w.frame:SetParent(row)`, anchored by the host), never `AddChild` them to the page; give them back in `release`. Build the list once per page context and keep it: on a render, `rl:Attach(holder)` and `rl:Refresh()`, and set the holder's height from `rl:Height()`; before the page clears, `rl:Park()`; when the page context ends, `rl:Destroy()`. Repaint the widgets on a skin switch in `restyle`.
4. **A stepped build.** Replace a host's own stepper over the rows (Consumable Master's 8 rows, then 3 a frame) with `firstRows = 8` and `step = { lifecycle = <the host's latch> }`, and set the holder's height and lay the page out again in `onStep`. The host's stand-down calls `rl:Cancel()`.
5. **A list kept only for its boxes.** A table whose rows are never dragged (Quick Comms' What it sends, Character Ledger's lists that do not reorder) needs no reorder list: `W.RowBox(row, { owner = <owner> })` on each row as it is made, `W.ReleaseRowBox(box)` before the row goes back to its framework's pool.

## What changed at version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.2: the band is never redrawn inside its own pass (`FU-LK-VB`)

FU-LK-VB of Ka0sAddonsCommonTasks `docs/2026-12-22-IR_FOLLOWUPS/`, the owner's Lua error of 2026-12-22, folded into that run by the owner's ruling. `WidgetsVirtualBand.lua` moves to minor **2**; no other file moves, and no member is added or removed.

**The fault.** Drop Watcher raised `WidgetsVirtualBand.lua:272: attempt to perform arithmetic on field '?' (a nil value)` when the owner looted a skinned item. `SetItems` read the viewport's height (`scroll:GetHeight()`); the client resolved the scroll frame's size inside that read and fired `OnSizeChanged` there and then; Drop Watcher's hook (`NS.WatchBand`, then `CG.RedrawBand`) called `vb:Redraw()`, and the redraw searched tops and heights the running pass had not laid out for the new entries yet. A bind that redraws, and a `Redraw` over a host's kept list that grew since its last layout, reached the same read.

**The contract now.** While a layout or a draw of a band runs (`SetItems`, `Refresh`, `Remeasure`, `Redraw`, `ScrollTo`'s redraw), that band is **laying**:

- `Redraw` answers **nil** and paints nothing: the running pass draws the band. When the pass ends the band is drawn once more, with no layout, **only if the view moved off the band just drawn**.
- `SetItems`, `Refresh` and `Remeasure` are kept for after the pass and answer the height laid out so far. The pass then lays out once more; with several asks the last list given to `SetItems` wins.
- `Release` is kept for after the pass too.
- What waited runs at most three times after one pass, so a host that asks again from every pass cannot loop.
- A host error inside the pass (from `make`, `create`, `place`, `hostOf`, `kindOf`'s caller, the viewport) still reaches the caller; the band leaves the laying state and drops what waited, so the next call works.

`Redraw` over entries the band has not laid out (none yet, or the host's kept list changed length since) lays them out first, as `Refresh` would keep the measured heights; it answers the frames painted. The binary search and the band's paint never read past the tops and heights the last layout wrote.

**Moving from 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.1.** Nothing to change. A host that redrew from a size or scroll hook keeps doing so; a hook that fires inside a pass now does nothing, which is what it wanted. A suite pinning `MODULES` moves `WidgetsVirtualBand` to 2.

## What changed at version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.1: the virtual band (`IR-LK-162`, LibKa0s#162)

IR-LK-162 of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the lead's call for #162 (Drop Watcher's `WindowSpan`, "a band over the host's own scroll frame", promoted as `VirtualBand`, with row kinds, heights per kind and post-paint measurement, pooled per kind; `VirtualList` keeps its fixed pitch; Drop Watcher and Character Ledger adopt it, the owner's R17). A new paired file, `WidgetsVirtualBand.lua`, arrives at minor **1** (`lib.__vbandMinor`, `lib.__vbandShellMinor`; load order: after `WidgetsReorderPool.lua`), so the version key gains an eighteenth number. No other file moves.

**Why.** `VirtualList` draws rows of one height through its own frame and bar. Drop Watcher's tables mix a group header, a row and an open detail card whose height is known only once it is painted, over scroll frames, skinned bars and a scroll carry between layouts they keep; Character Ledger's window lays blocks of headers, rows of several heights and notes in one or two columns. Each wrote its own band (Drop Watcher's `modules/WindowSpan.lua`, Character Ledger's `W.BindRows`), and each walked every entry again on a scroll. LibKa0s#162 asked for variable heights in `VirtualList`; the lead ruled a second widget instead, so the fixed-pitch list keeps its arithmetic (an offset in whole rows, a bar in rows) and the band keeps the host's scroll frame.

### `VirtualBand(scroll, opts)` (Since `WidgetsVirtualBand` 1)

Builds a band over the host's own `ScrollFrame`: the host keeps its scroll frame, its scroll child and its bar, and hands the band its entries and a table of **kinds**. A **layout** walks every entry once, arithmetic only, recording each one's top and height; a **draw** paints only the entries that cross the band (the viewport and `overscan` px past each edge) on frames from a **pool a kind**. Answers the band:

| Member | What it does |
|---|---|
| `vb:SetItems(items, top)` | Takes the host's list of entries (kept, not copied) and lays it out from `top` px (default 0: the host's own header above the entries, Drop Watcher's *Rolling now*), dropping every kept measured height; then draws the band. The content takes the total height. Answers the total height (`top` included). Inside the band's own pass (from `WidgetsVirtualBand` 2) it is kept for after the pass and answers the height so far |
| `vb:Refresh()` | The same entries laid out again and drawn: their data or their heights changed (a height function reads again, measured entries paint afresh). Answers the total height |
| `vb:Redraw(force)` | Draws the band the scroll shows now over the layout already made: **no layout** (entries not laid out yet are laid out first, from `WidgetsVirtualBand` 2). With the band last drawn still covering the viewport nothing is drawn and nil is answered, unless `force`; else the frames painted. Inside the band's own pass nil, and the band is drawn after the pass if the view moved (from `WidgetsVirtualBand` 2). The band's own scroll hook calls it |
| `vb:Remeasure(item)` | Drops the kept height of one measured entry (every one with no argument), lays out and draws again. Answers the total height |
| `vb:Release()` | Every frame back to its pool, hidden; the layout is kept, and the next scroll, `Redraw` or `SetItems` draws again. For a host that hides the pane or swaps to another layout over the same scroll frame. Inside the band's own pass, right after it (from `WidgetsVirtualBand` 2) |
| `vb:Place(index)` | Entry `index`'s top (px from the content's top) and height, or nil past the list |
| `vb:IndexAt(y)` | The entry at `y` px, or nil above the first or at or below the end |
| `vb:FrameFor(index)` | The frame painted for entry `index` this draw, or nil when it is outside the band (or a spacer) |
| `vb:Band()` | The band last drawn, `lo, hi` px; `nil, nil` when every entry was drawn |
| `vb:Height()`, `vb:Count()` | The laid-out height (`top` included); the number of entries |
| `vb:ScrollTo(index)` | Brings entry `index` into view with the least scroll (`scroll:SetVerticalScroll`), none while it is wholly in view, and draws |
| `vb:Pool(kind)` | That kind's pool, `{ active = { the frames shown this draw }, free = { hidden frames kept for reuse } }`, the shape of `LibKa0s-Pool-1.0`'s |
| `vb:Stats()` | `{ built, builtBy = { [kind] = n }, binds, measures, layouts, draws, painted, count, height }`: frames made, by kind; binds and measurements so far; layouts and draws so far; frames the last draw painted; entries; the height. The figures a host's `tests/perf.lua` holds exact |
| `vb.scroll`, `vb.content`, `vb.items`, `vb.kinds` | The scroll frame; the frame the entries sit on; the entries; the kinds table (read live: a host may change a kind's `height` and `Refresh`) |

`opts`:

| Field | Meaning |
|---|---|
| `kinds` | Required: `{ [name] = kind }`, at least one. Each kind is described below; a kind that is not a table, or has no `bind` (unless a spacer), or no `height` (unless measured), raises |
| `content` | The frame the entries sit on and whose height the band sets. Default `scroll:GetScrollChild()`; with neither the call raises |
| `kindOf` | `kindOf(item, index, vb)` names an entry's kind. Default `item.kind`. An entry naming no kind in `kinds` takes no height and no frame, and is reported to `geterrorhandler()` |
| `keyOf` | `keyOf(item, index, vb)`: the key a measured height is kept under. Default the entry itself (its identity); a host whose entries are rebuilt on every refresh but stable by id passes `function(item) return item.id end` |
| `hostOf` | `hostOf(item, index, vb)`: the frame an entry is anchored to, by default `content` (Character Ledger's columns, below) |
| `overscan` | px drawn past each edge of the viewport: a number, or `overscan(viewHeight, vb)`. Default `VIRTUAL_BAND.OVERSCAN`, **120** (Drop Watcher's figure: a wheel notch or two scrolls without a draw) |
| `viewport` | `viewport(scroll, vb)` answers the viewport's height. Default `scroll:GetHeight()`. 0 or nil means *no height known*: every entry is drawn (below) |
| `sizeContent` | `false`: the band does not set the content's height (the host sizes it, from `Height()`) |
| `watch` | `false`: the band hooks nothing on the scroll frame, and the host calls `Redraw()` from its own scroll and size handlers |

A kind:

| Field | Meaning |
|---|---|
| `height` | A number of px, or `height(item, index, vb)`, read at every layout. A raising function costs its entry (0 px) and is reported |
| `measured` | `true` for an entry whose height is known only once it is painted (an open detail card). Its `bind` **answers the height** it painted at; a `bind` that answers no number has the frame's `GetHeight()` read after it instead. See *Measured entries* |
| `spacer` | `true`: a height and no frame (a gap between blocks). Needs no `bind`; cannot be `measured` |
| `bind` | Required but for a spacer. `bind(frame, item, index, vb, y)`: dress the kind's frame for entry `index` at `y` px. Called for each entry the draw paints, under pcall: a raising `bind` costs its own entry, its error goes to `geterrorhandler()`, and every other entry still paints |
| `make` | `make(content, vb)` answers a new frame for the pool (the host's own builder, Drop Watcher's `newRow(pane.content)`). Without it the band makes a `frameType` frame on the content and `create` dresses it |
| `frameType`, `create` | The frame type when there is no `make` (default `"Frame"`); `create(frame, vb)`, once a frame when it is made: the host's fonts, textures and scripts, through its own skin facade |
| `release` | `release(frame, vb)`, under pcall, each time a frame goes back to the pool (hidden, at the start of every draw): stop a glow, drop a hover |
| `place` | `place(frame, item, y, h, vb)` places the frame instead of the band (`h` is nil for a measured kind). By default the band anchors `TOPLEFT` at (`indent`, `-y`) and `TOPRIGHT` at (0, `-y`) of `hostOf`'s frame and sets a fixed kind's height |
| `indent` | px from the host's left edge for the default placement (Drop Watcher's row indent). Default 0 |

**The band.** The band is `[offset - overscan, offset + viewHeight + overscan]`, in px from the content's top, `offset` the scroll's `GetVerticalScroll()`. An entry is painted when it crosses the band (`y + h > lo and y < hi`). The draw finds the first such entry by a binary search over the tops, so a scroll costs the entries in the band, never the whole list.

**No viewport height draws everything.** While the scroll frame answers no height (the client has not laid it out yet, and a harness's frames) the band is nil and every entry is painted, as a host's list was before it had a band; `Band()` answers `nil, nil`, and no scroll redraws (a nil band covers every view). The scroll frame's `OnSizeChanged` then draws the band once a height arrives and the view leaves it.

**The watch.** The band hooks (`HookScript`, never `SetScript`) the scroll frame's `OnVerticalScroll` and `OnSizeChanged`. Either one checks whether the band last drawn still covers the viewport; if it does, nothing happens; if not, `Redraw()` paints the new band from the pools, with no layout. A scroll inside the band paints nothing at all. Two bands may watch one scroll frame (Character Ledger's two columns). A hook that fires inside the band's own layout or draw (the client resolving the frame's size inside the band's height read) does nothing; the pass draws the band (from `WidgetsVirtualBand` 2, *What changed at this version*).

**Pools.** Each kind has its own pool, made on first use. A draw first puts every frame back (hidden, `bandIndex` and `bandItem` cleared, `release` told), then takes them again for the band, so a pool grows to the most entries of its kind a band has held and never to the data. The pools never shrink. A painted frame carries `frame.bandIndex` and `frame.bandItem`.

**Measured entries.** A measured entry with no kept height is painted **during the layout**, wherever it sits and whether or not the band reaches it, so the entries under it land in the right place; its height is then kept (under `keyOf`) and the entry is painted like any other: only while it crosses the band. One that lands outside the band goes back to its kind's pool (hidden, `release` told) as soon as its height is read, so a list of many measured entries builds frames for the band and not one an entry. `SetItems`, `Refresh` and `Remeasure` drop kept heights; a scroll keeps them. When a band draw paints a measured entry at a height other than the one kept, the band lays the list out again at once and draws again, so the entries under it follow (at most twice a draw). A host whose card is one frame (Drop Watcher's `pane.card`) answers it from `make`, and shows at most one at a time.

**It paints nothing of its own** and makes no scroll frame, bar, backdrop or skin call: every frame is the host's, dressed in `make` / `create` / `bind` through its own skin facade, so no `owner` is taken. It owns no data. It does not follow the content's width: a host whose rows wrap or lay columns on width calls `Refresh()` after a resize, as Drop Watcher's tables already do.

#### Example: a Drop Watcher-shaped table

A sketch in the host's own names: a group header, the rows under it and, under the open row, a detail card measured after it is painted; the *Rolling now* section above them is the host's own, and the band starts below it.

```lua
local W = LibStub("LibKa0s-Widgets-1.0")

-- Once, at build: the pane's scroll frame and its scroll child are the host's.
pane.band = W.VirtualBand(pane.scroll, {
  content = pane.content,
  kinds = {
    header = { height = K.GROUP_H, make = function(content) return newHeader(content) end,
      bind = function(f, e) paintHeader(f, e, GetTime()) end },
    row = { height = function() return pane.metrics.rowH end, indent = K.ROW_INDENT,
      make = function(content) return newRow(content) end,
      bind = function(f, e, index) f.stripe:SetShown(index % 2 == 0); paintRow(f, e.drop, pane.layout, GetTime(), pane.metrics) end,
      release = function(f) NS.Glow.Stop(rowIcon(f)) end },
    card = { measured = true, indent = K.ROW_INDENT, make = function() return pane.card end,
      bind = function(f, e) return NS.DetailCard.Paint(f, e.drop, pane.drawWidth - K.ROW_INDENT) end },
  },
  keyOf = function(e) return e.kind == "card" and e.drop.id or e end,
})

-- A refresh: the entries (with a { kind = "card", drop = d } after the open row), below Rolling now.
local top = NS.WindowPending.Draw(pane, width)
pane.band:SetItems(entries, top)

-- A scroll needs nothing: the band redraws itself when the view leaves what it drew.
-- The compact switch hides the table: pane.band:Release(), and SetItems again on the way back.
```

`Span.Band`, `Span.Shows`, `Span.Drawn`, `Span.Watch`, the draw loop's `y` arithmetic, the two `NS.Pool`s and `RedrawBand` go; the card is painted only while it crosses the band, where `drawEntries` painted it on every draw.

#### Example: a Character Ledger-shaped window

A sketch in the host's own names: blocks of a header, rows of several heights and an optional note, laid in one or two columns, with half a view bound past each edge. One band a column, both watching the one scroll frame, each anchored to its column; the host sizes the scroll child from the taller.

```lua
local W = LibStub("LibKa0s-Widgets-1.0")

local function kinds()
  return {
    header = { height = NS.Blocks.HEADER_H, make = function() return NS.Blocks.NewHeader() end,
      bind = function(h, e) h:SetBlock(e.block.id, e.block.collapsed, true); h:SetNote(e.block.note) end },
    row = { height = function(e) return NS.Rows.HeightFor(e.r) end,
      make = function(content) return NS.Rows.New(content, "row", "main") end,
      bind = function(row, e, _, _, y) NS.Blocks.DressRow(row, e.r, e.i, e.host, y, 0) end },
    note = { spacer = true, height = NS.Blocks.NOTE_H },
    gap = { spacer = true, height = function() return blockGap() end },
  }
end

frame.bands = {}
for i = 1, 2 do
  frame.bands[i] = W.VirtualBand(frame.scroll, {
    content = frame.columns[i],                     -- the column takes its own height
    kinds = kinds(),
    overscan = function(viewH) return viewH * 0.5 end,   -- VIRT_MARGIN
    viewport = function(s)                          -- before the client lays the frame out
      local h = tonumber(s:GetHeight()) or 0
      return h > 0 and h or fitH
    end,
  })
end

-- A layout: shortest-column placement as today, each block flattened to entries in its column.
local cols = { {}, {} }
for _, b in ipairs(blocks) do
  local c = shortest(heights)
  local list = cols[c]
  list[#list + 1] = { kind = "header", block = b }
  if not b.collapsed then
    for i, r in ipairs(b.entries) do list[#list + 1] = { kind = "row", r = r, i = i, host = frame.columns[c] } end
    if b.note then list[#list + 1] = { kind = "note" } end
  end
  list[#list + 1] = { kind = "gap" }
  -- heights[] as today, from the kinds' heights
end
local y = 0
for i = 1, 2 do y = math.max(y, frame.bands[i]:SetItems(cols[i])) end
frame.content:SetHeight(math.max(y, 1))
```

`slots`, `band`, `view()` and `W.BindRows` go; the headers, which `layBlock` acquired for every block whether or not it was in view, are pooled with the band like the rows.

**New members:** `VirtualBand` and `VIRTUAL_BAND` (`{ OVERSCAN = 120 }`, a read-only figure).

**Measured offline** (`tests/perf.lua`, its Widgets lists in `tests/perf_widgets.lua`, mock frames, one machine), 5,000 invented entries (a 24 px header every tenth, 18 px rows) and one measured 140 px card in a 400 px viewport: the first `SetItems` lays out all 5,001 entries and paints 22 (22 frames, one measurement) in 4.5-5.8 ms, 513,328 bytes; a scroll of twenty ten-entry periods from the middle paints the 36 entries of a full band from the pools, no frame made and no layout, in 0.8-1.2 ms, 11,264 bytes; a `Refresh` lays out again and paints 22, measuring the card afresh, in 2.9-3.4 ms, 6,552 bytes. The same entries painted whole, a frame an entry, made 5,001 frames in 35.3-38.6 ms and 26 MB. `tests/test_widgets_virtual_band.lua` (new, 15 cases) pins it.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning the Widgets `MODULES` set exactly adds `WidgetsVirtualBand = 1`; a harness that loads Widgets files by name adds `WidgetsVirtualBand.lua` after `WidgetsReorderPool.lua`. **To adopt** (the owner's R17): Drop Watcher's `modules/WindowSpan.lua` and its three draw loops (`WindowGroup`, `WindowHistory`, `CompactGroup`) move onto the band, by the first example, and the module is deleted; Character Ledger's `W.BindRows` and its `slots` move onto one band a column, by the second. Each keeps its perf ceilings (`tests/perf_ceilings.lua`, `docs/performance.md`) and holds `Stats().built` to the band, not the data.

## What changed at version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1: the pooled reorder list and `IsDragging()` (`IR-LK-161`, LibKa0s#161)

IR-LK-161 of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the lead's call for #161 (a new pooled, data-driven reorder list beside `ReorderList`, and a documented `IsDragging()` replacing reads of `.dragging`; every consumer migrates, and a site that cannot keep its behavior stays on `ReorderList` with the reason recorded). `WidgetsReorder.lua` 7 -> **8**; a new paired file, `WidgetsReorderPool.lua`, arrives at minor **1** (`lib.__reorderPoolMinor`, `lib.__reorderPoolShellMinor`; load order: after `WidgetsVirtualList.lua`), so the version key gains a seventeenth number. `Widgets.lua` stays at **35**.

**Why.** `ReorderList` is a controller for one render: the host builds every row and hands it over, and builds every row again on the next repaint. KickCD's 25-row spell list measured about 18 ms a change offline (and 16 ms for a show after one) against the owner's 16 ms budget, nearly all of it the host's own rebuild, about nine AceGUI widgets a row. A list that owns its rows makes them once and only binds them again.

### `list:IsDragging()` (Since `WidgetsReorder` 8)

On a `ReorderList` controller and on a `ReorderPool` list: answers `true` and the index of the row being carried while a drag is in flight, from the press on a handle to the drop, the `Cancel()` or (on a pool) the next `Refresh()`; else `false`. **It is the documented read.** `list.dragging` (the carried row's record) stays and keeps working, but it is an **internal alias**: its shape is the engine's, not a contract, and a host that reads it moves to `IsDragging()`.

### `ReorderPool(parent, opts)` (Since `WidgetsReorderPool` 1)

Builds a drag-to-reorder list that **owns its rows**: a frame anchored to `parent`'s top edge (`TOPLEFT` and `TOPRIGHT`), as tall as its rows, holding one row frame a data row, a `stride` apart. Each row is made once, with its handle (anchored `LEFT`, `handleSize` wide, the row's height) and its row box (one level below it), and `opts.create(row, rl)` dresses it; every repaint binds rows `1..count` again with `opts.bind(row, index, rl)` and makes no frame. The drag is `ReorderList`'s own, read at call time from `WidgetsReorder` 8's engine: the same handle, ghost, insertion line, clamp, row box and skin, so the two lists cannot drift into two gestures. Answers the list:

| Member | What it does |
|---|---|
| `rl:Refresh()` | Binds every shown row again (the data changed), reading a `count` or `boundary` function again and the owner's skin again. Grows the pool to the count and hides the rows past it. Ends a drag in flight first, with no move |
| `rl:SetCount(n)` | Sets the number of data rows (or a function answering it) and refreshes |
| `rl:Cancel()` | Ends a drag in flight with no move: the ghost down, the line back, the row at full alpha. **Keeps every row**, so the list stays usable. Idempotent. The list's own frame calls it on `OnHide` |
| `rl:IsDragging()` | `true, index` while a drag is in flight, else `false` (above) |
| `rl:RowFor(index)` | The row frame showing data row `index`, or nil past the count |
| `rl:Height()` | The rows' height: `(count - 1) * stride + rowHeight`, 0 with none. The list's frame is set to it on every `Refresh` |
| `rl:Stats()` | `{ built, binds, count }`: rows built (the pool), binds so far, the data count. The figures a host's `tests/perf.lua` holds exact |
| `rl.frame`, `rl.frames` | The list's `Frame`; the pool, top to bottom (`row.index` is the data row a shown row holds, nil on a hidden one; `row.slot` its place; `row.handle` and `row.box` its handle and box) |
| `rl.dragging` | Internal alias of `IsDragging()` (the carried row's record); do not read it |

`opts`:

| Field | Meaning |
|---|---|
| `bind` | Required. `bind(row, index, rl)`: dress `row` for data row `index`, on every `Refresh`, under pcall: a raising `bind` costs its own row, its error goes to `geterrorhandler()`, and every other row still binds. It **may answer a spec**, `ReorderList:AddRow`'s fields for that row: `draggable = false` hides the row's handle (it still counts for indices and still takes the line), `dimmed = true` paints its box in the muted variant, and `ghostText`, `ghostIcon`, `ghostIconColor`, `ghostTextColor` dress the carried copy. nil is the defaults. A missing `bind` raises |
| `stride` | Row top to next row top, in px; the drop target is arithmetic on it, as `ReorderList`'s is. Default **30**; a value that is not a positive number raises |
| `rowHeight` | Each row's height (and its handle's). Default `stride` |
| `count` | The number of data rows, or a function `count(rl)` read on every `Refresh`. Default 0 |
| `create` | `create(row, rl)`: once per row when it is made, after its handle and box, so the host may re-anchor the handle (`row.handle`). The host's fonts, textures and scripts go here, painted through its own skin facade |
| `onMove` | `function(from, to)`, once when a drag lands somewhere new, never for one that lands where it started. The host moves its data and calls `Refresh`, which it may do inside `onMove` |
| `boundary` | How many rows are in the first group (a number, or a function read on every `Refresh`); a drag never leaves its group. nil or 0 is one flat list |
| `rowType` | The rows' frame type (default `"Frame"`) |
| `handleIcon`, `handleSize`, `handleInset`, `handleColor`, `handleHoverColor`, `handleTooltip`, `iconSize`, `rowBox`, `rowBoxInset`, `lineColor`, `owner`, `panel`, `debug` | As `ReorderList`'s (*The reorderable list*, below), with the same fallbacks. `owner`'s palette is read again on every `Refresh`, so a settings page's repaint after a skin switch, or after *Ignore settings panel*, reaches rows made before it |

- **The pool grows and never shrinks.** A row past the count is hidden with its `index` cleared, its handle and box kept with it, for the next longer count. A repaint makes no frame and sets a box's colors only when they moved (a dimmed row, a skin switch).
- **It is not virtual.** Every data row has a frame, because a drag needs every row it can land on to be a frame the line anchors to, and a reorder list is a short list (25 rows is the longest shipped). A long list that is not reordered draws through `VirtualList`.
- **The rows are the library's, not the host framework's.** Nothing is borrowed from an AceGUI pool, so the hazard `ReorderList`'s `Cancel()` exists for (a handle riding a released container back into AceGUI's pool) has no route in, and nothing needs releasing before a page repaints. A host that drops the list hides it or reparents its frame.
- An owner-less list inside a window an owner paints is reported through `OwnerWarnings`, as every constructor's is (`kind` `"ReorderPool"`).
- **No AceGUI widget type.** On a settings page the list sits on a fixed-height AceGUI `SimpleGroup`'s `content` frame, as `VirtualList` does; the host sets the group's height from `rl:Height()` after a `Refresh` that changes the count.

**New members:** `ReorderPool`. `IsDragging` is a method on both lists, not a lib-level member.

**Measured offline** (`tests/perf.lua`, its Widgets lists in `tests/perf_widgets.lua`, mock frames, one machine), 25 rows whose `create` makes a label and a mark and whose `bind` sets the label and answers the ghost's text: the first open makes 76 frames (the list's, and each row's frame, handle and box) and 25 binds in 13.6-17.0 ms, 2,416,472 bytes, most of it the boxes' pixel-exact edges on the mock; a repaint makes no frame and binds 25 rows in 0.12-0.13 ms, 3,848 bytes (the host's spec tables); a drag dropped with the host's `onMove` repaint, 0.15-0.16 ms, 5,032 bytes. `ReorderList` rendered the way its consumers render it (Cancel, a new controller, 25 bare host frames, `AddRow` each) took 4.6-6.2 ms and 1,124,679 bytes before any host widget. `tests/test_widgets_reorder_pool.lua` (new, 18 cases) and one case in `tests/test_widgets_skin.lua` pin it.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `WidgetsReorder` 7 re-pins it at 8; a suite pinning the Widgets `MODULES` set exactly adds `WidgetsReorderPool = 1`; a harness that loads Widgets files by name adds `WidgetsReorderPool.lua` after `WidgetsVirtualList.lua`. **To adopt** (the owner's R17): every `ReorderList` site moves to `ReorderPool` by *Migrating a `ReorderList` site to `ReorderPool`*, below, and every read of `.dragging` moves to `IsDragging()`; a site whose behavior the move cannot keep stays on `ReorderList`, with the reason recorded in the addon's `docs/ARCHITECTURE.md`.

### Migrating a `ReorderList` site to `ReorderPool`

The guide for the rollout's consumers (Character Ledger, Consumable Master's five sites, Item Search, Kick CD, Loot History, Multi Meters, Quick Comms, Range Master, TradeCraft). Characterize first: a test that drags a row and asserts the stored order, and one that repaints the page and asserts the rows, both green on `ReorderList` before the move.

1. **Split the row builder in two.** What the host did per row per render becomes `create(row, rl)` (the row's widgets, fonts, textures, scripts, built once) and `bind(row, index, rl)` (what depends on data row `index`: its text, icon, state, the closures' index). A script that captured the index at build reads `row.index` at fire time instead, since the row now serves whatever index it is bound to.
2. **Move `AddRow`'s spec into `bind`'s answer.** `ghostText`, `ghostIcon`, `ghostIconColor`, `ghostTextColor`, `draggable` and `dimmed` are answered per bind. `spec.height` becomes `opts.rowHeight` (one height for every row); `spec.parent` has no counterpart (the handle is on the row; re-anchor `row.handle` in `create`).
3. **Build the list once, not per render.** `ReorderPool(parent, opts)` where the host used to call `ReorderList(opts)` and `Finish(container)`: `parent` is the frame the rows used to share (the scroll child, or an AceGUI `SimpleGroup`'s `content`). Keep the list on the page's state and, on a repaint, call `rl:Refresh()` (or `rl:SetCount(n)`), never a new list. The same `stride`, `onMove`, `boundary`, `owner`, `panel`, `handleIcon`, `handleTooltip` and color options carry over unchanged.
4. **Delete the Cancel-before-render dance.** `ReorderList` needed `Cancel()` at the very top of a render because its handles rode the host framework's pooled frames. The pool's rows are its own: the repaint needs no `Cancel()`, and a `Refresh()` or a hide already ends a drag in flight. Keep a `Cancel()` only where the host deliberately abandons a drag (a stand-down).
5. **Size the holder.** Under AceGUI, set the `SimpleGroup`'s height from `rl:Height()` after each `Refresh` that changes the count, and lay the page out again. Outside AceGUI the list's frame already carries its height.
6. **Replace every `.dragging` read with `IsDragging()`.** `if list.dragging then` becomes `if list:IsDragging() then`, on either list.
7. **Hold it in the perf suite.** The host's `tests/perf.lua` repaints its longest list (25 rows for Kick CD) and holds `Stats().built` 0 and `Stats().binds` the row count exact across the repaint; the owner's 16 ms repaint budget is the ceiling.

**A site stays on `ReorderList`** when its rows cannot be one height (the pool has one `rowHeight`), when the rows must be the host framework's own widgets for a reason the page cannot drop (a row that must be an AceGUI widget the page's layout measures), or when the list's rows are not one contiguous stack in one frame. Record the reason beside the call site and in `docs/ARCHITECTURE.md`; the site still moves its `.dragging` reads to `IsDragging()`.

## What changed at version 35.4.7.19.3.8.9.9.8.2.3.1.1.1.1.1: the fold's mode word keeps its room after a bounded title (`IR-LK-140`, LibKa0s#140)

IR-LK-140 of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the lead's call for #140 (the word anchored right after the title text, the title sized to its text). `WidgetsHeader.lua` 7 -> **8**; no member moves.

From `LibKa0s-Skin-1.0`'s `SkinPaintTitle` 1, `S.Header` bounds its title between the controls on both sides, so a mode word anchored at the title's RIGHT (`spec.marker`, after the anchor by `gap`) would sit against the marks. Now every `fold:RefreshMarker()`, which every lay-out runs, tells the Skin the room the word takes through `Skin:RelayTitle(anchor, tail)`: `gap` plus the word's width while it shows, 0 while it is hidden. While the word shows the title is one point sized to its own text, at most the room left before the word and the controls, and the word follows the text; hidden, the title is bounded at the controls again. Nothing changes under a host `place` (which owns the word), without a Skin that answers `RelayTitle`, or for an anchor neither `S.Header` nor `S.TitleBar`'s `opts.place` laid.

`tests/test_header_title_bound.lua`'s marker case is red under `WidgetsHeader` 7; the minor pins in `tests/test_header_fold_marker.lua`, `tests/test_header_minimize.lua` and `tests/test_header_buttons_state.lua` move to 8.

**What a consumer owes at its re-vendor:** nothing in code; a suite pinning `WidgetsHeader` 7 re-pins it. A title on a band that `S.Header` lays no longer needs a `place` or an anchor at the text's end for its word (*Adopting it* under the marker, below, still holds for a title the host lays itself).

### Also at version 35.4.7.19.3.8.9.9.8.2.3.1.1.1.1.1: the mode word wears the title role under a skin (`IR-LK-143`, LibKa0s#143 item 2)

IR-LK-143 of the same bundle, the owner's ruling on #143; `WidgetsHeader.lua` changes inside its unreleased minor 8, so it does not move again, and no member moves. Under a registered skin owner (`marker.owner`, else `spec.owner`) the fold's mode word no longer copies the anchor's font once at build, which a skin switch then left behind: it is built in `marker.font`, else `GameFontNormal`, and painted with `LibKa0s-Skin-1.0`'s `S.Font(fs, "title")` (SkinPaintExtras 20, [its document](../Skin/version-20.1.28.11.20.20.1.2.1.22.1.6.10-docs.md)), the title role's face and size without its color. The paint is recorded, so a skin switch and *Ignore fonts* move the word with the title; the color is still the strip's, from the existing switch callback. Without a skin owner the word copies the anchor's font as before.

`tests/test_header_fold_marker.lua`'s new skin-switch case is red before this change.

**What a consumer owes at its re-vendor:** nothing in code. A host whose header title is built from a template other than `GameFontNormal` (its anchor) and wants the word at the title's size names that template in `marker.font`.

## What changed at version 35.4.7.19.3.8.9.9.7.2.3.1.1.1.1.1: the icon crop is 0.08 (`IR-LK-ICON`)

IR-LK-ICON of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, the owner's ruling of 2026-12-21 (R10: every game icon cropped 0.08 a side through LibKa0s; R11: a player's zoom floored at 0.08 at draw time), which supersedes the 0.07 of the lead's call 9 in `docs/2026-11-03-SMOKE_ROUND5/`. `Widgets.lua` 34 -> **35**, `WidgetsAutocomplete.lua` 8 -> **9**; no other file moves.

- **`W.IconText(icon[, size[, width[, z]]])` (Widgets 35)** draws exactly Core's `ICON_CROP` on a 100 grid: `|T<icon>:<size>:<width>:0:0:100:100:8:92:8:92|t`, where it drew `0:0:64:64:5:59:5:59` (0.078, the nearest whole pixel of 64 to the old 0.07 rule). `z` (new, Since 35) sets another inset, rounded to the grid and kept in 0..49 (`0.1` is `10:90`; `0` the whole art); a `z` that is not a number is the crop. `size`, `width` and a nil icon are unchanged.
- **The autocomplete's row icons (WidgetsAutocomplete 9)** are cropped 0.08 a side, the owned list's `S.IconBorder` zoom agreeing.
- Both read Core's `ICON_CROP`, and 0.08 itself under a Core without `CoreIcon.lua`.

`tests/test_icon_rule.lua` re-pins the markup at 8..92 and gains the `z` cases; `tests/test_widgets_draghandle_anchor.lua` re-pins Widgets 35.

**What a consumer owes at its re-vendor:** nothing in code. A suite pinning `W.IconText`'s `64:64:5:59:5:59` string, the 0.07 row crop, `Widgets` 34 or `WidgetsAutocomplete` 8 re-pins it. A host that writes `|T` markup for game icon art by hand takes `W.IconText` in its rollout item (the owner's R18).

## What changed at version 34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1: the search box's clear mark (`PL-LK-148`, LibKa0s#148)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-148`), the owner's rulings of 2026-12-19: every search box in an addon window carries an "x" clear mark at its right edge while it holds text; the mark replaces any clear control a host drew of its own; never on a settings page.

**The search box moves to a file of its own.** `Widgets.lua` stood at 999 lines against a 1000-line trigger whose named seam was the search box (`CLAUDE.md`, *Out of the band, with a standing trigger*), so `lib.SearchBox` moved, unchanged, to the new `WidgetsSearchBox.lua` at minor **1**, a secondary file paired on the shell's minor (`lib.__searchMinor`, `lib.__searchShellMinor`; load order: after `WidgetsFade.lua`), and the mark was written there. `Widgets.lua` goes 33 -> **34** (the box left it; `lib.__dropdownKit` now also feeds the box). Every other file stays at its minor. A payload without `WidgetsSearchBox.lua` has no `lib.SearchBox`.

**The clear mark (`box.clear`, Since `WidgetsSearchBox` 1).**

- **Shown** only while the box's text is non-empty, read in the box's own `OnTextChanged`, so a host's `SetText` shows and hides it too. While it shows, the text's right inset grows from 6 to `SEARCH_BOX.INSET_CLEAR` (20), so the text never runs under it; the left inset is unchanged.
- **A click** empties the box. The client's `SetText` fires `OnTextChanged`, which is the box's own path: the hint, the mark, `opts.onChange("", box)` and every host hook, **once**; where it does not fire, the same handler is run by hand, still once. The box then takes the keys (`SetFocus`).
- **Its tooltip** says `SEARCH_STRINGS.CLEAR_TIP` ("Clear"), or `opts.clearTip`, in the owner's `gtip.title`, attached above the mark through `LibKa0s-Tooltip-1.0`'s `PlaceAttached` (resolved at hover time; without it, above by a relative point), as a window header's marks are.
- **Its look.** A `CLEAR_SIZE` (14) square `Button` inside the right edge, `CLEAR_X` (3) in. An owned box draws the library's `close` art (`CLEAR_ART`, 10 px, snapped to the pixel grid) out of the owner's copy through the internal `lib.__ownedMark`, painted by the owner's facade's `Mark`: `icon.tint` at rest, `icon.hot` under the pointer, followed on every skin switch. `close` is already in every host's `LibKa0s icons:` line (`VendorSync.LIBRARY_MARKS`), so the prune keeps it and no host declares anything new. An owner-less box, an unregistered owner, or a client with no `LibKa0s-Media-1.0` draws an ASCII `x` in `GameFontHighlightSmall`, in the magnifier's gray (0.7, 0.7, 0.72) and white under the pointer. No skin token is added.
- **Absent** with `opts.panel = true` (a box on its owner's settings page, the owner's ruling) and with `opts.clear = false` (a host that keeps a clear control of its own): `box.clear` is nil and the box is minor 33's exactly.
- **Its three scripts** (`OnClick`, `OnEnter`, `OnLeave`) are the constructor's, like the box's five: a host extends them with `HookScript` and never `SetScript`s them.

**New members:** `SEARCH_BOX` (`{ HEIGHT = 20, INSET = 6, INSET_ICON = 21, INSET_CLEAR = 20, CLEAR_SIZE = 14, CLEAR_ART = 10, CLEAR_X = 3 }`, read-only layout figures; writing to it moves nothing) and `SEARCH_STRINGS` (`{ CLEAR_TIP = "Clear" }`, read with `rawget`).

`tests/test_widgets_searchbox_clear.lua` (new) carries the mark's cases (red under Widgets 33, which built no `box.clear`). The suites that load the Widgets files by name (`tests/test_widgets_skin.lua`, `tests/test_widgets_skin_scope.lua`, `tests/test_widgets_pixel_edges.lua`, `tests/test_skin_paint_controls.lua`, `tests/test_skin_follow_shells.lua`) load `WidgetsSearchBox.lua` too, and `tests/test_widgets_draghandle_anchor.lua` re-pins `Widgets` 34.

**What a consumer owes at its re-vendor:** a suite that loads `Widgets.lua` by name and builds a search box loads `WidgetsSearchBox.lua` after it (a suite that loads `LibKa0s.xml` needs nothing); re-pin a suite that pins `Widgets` 33. Every window search box gains the mark with no host change. **To adopt** (the owner's ruling): delete a clear button or "x" the host drew beside or inside its box, since the mark replaces it; a host that must keep its own passes `clear = false`. A settings page's box (`panel = true`) draws none.

## What changed at version 34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1, too: the search box's typing debounce (`PL-LK-X2`)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X2`, X-2 of its `01_AUDIT.md`): hosts repainted their whole list on every keystroke (DropWatcher 13-69 ms a key, LootHistory 23-37 ms), and BankLedger rolled its own 0.2 s timer behind `onChange`. The box now coalesces typing for every host. `WidgetsSearchBox.lua` stays at minor **1**: v1.137.0 is unreleased and the file is new in it.

- **Typed text waits.** `OnTextChanged` with `userInput` true (the player's key) arms one timer, `opts.debounce` seconds (default `SEARCH_BOX.DEBOUNCE`, **0.15**, the Autocomplete's own `AUTOCOMPLETE.DEBOUNCE`); each key re-arms it. When it runs, `opts.onChange(text, box)` gets the text the box holds **then**, once. The hint and the clear mark still follow every key at once.
- **At once.** Enter (the pending change runs **before** the box lets go of the keys, so a host's `OnEnterPressed` hook reads the applied search), the clear mark, and any change that is not typing: a host's `SetText` (the client fires `OnTextChanged` with `userInput` false) or a script call with no argument. Each drops a pending change first, so nothing runs twice and nothing stale runs later.
- **`opts.debounce = 0`** (or negative) is immediate: `onChange` on every key, as before this. A value that is not a number is the default. A client with no `C_Timer` is immediate.
- **`SearchFlush(box)`** (new member) runs a pending change now and answers `true`, else `false` (nothing waiting, or not a search box). A host that redraws the box from its own state, or switches what the box filters, calls it first (`LibKa0s-IconBrowser-1.0`'s browser does, on a tab switch and in `SetSearch`).
- **Letting go of the keys applies it** (`PL-LK-R2`, the independent review of the M2b round): the box's own `OnEditFocusLost` runs `SearchFlush` before it paints the gray line, so Escape, or anything else that takes the keys, applies the last keys typed then, while the window they were typed into is still up, never on a timer after Escape closed it.
- **A contract change under an unchanged signature.** Every host's `onChange` now waits the default 0.15 s after a typed key unless it passes `debounce = 0`; `W.SearchBox`'s signature did not move. The rollout re-checks each host's search box against it (see *What a consumer owes*, `docs/releasing.md` step 8).
- **A host hook on `OnTextChanged`** still runs on every key: the debounce is `onChange`'s, not the script's.
- **`opts.clear = true` with `opts.panel = true`** keeps the clear mark on a panel-scoped box (a companion window opened over a settings page, the icon browser); `panel` alone still draws none.
- **The timer** is a generation stamp under `C_Timer.After`, read at call time: no handle to cancel on either client; a superseded timer finds its stamp moved and does nothing.
- **The Autocomplete** under the box needs no change: it already asked its provider `AUTOCOMPLETE.DEBOUNCE` after the last key, once a burst (`WidgetsAutocomplete.lua` 8, unchanged; pinned again by the new suite's last case), so the audit's "not debounced" reading of BankLedger's `SuggestNames` and LootHistory's suggestions was the host's filter, not the list's. Both now settle on the same default delay.

**New member:** `SearchFlush`. `SEARCH_BOX` gains `DEBOUNCE` (0.15).

`tests/test_widgets_searchbox_debounce.lua` (new) carries the cases (red under the box as `PL-LK-148` built it, which ran `onChange` per key). `tests/test_widgets_searchbox.lua`'s once-per-change case passes `debounce = 0`, and `tests/test_widgets_searchbox_clear.lua` runs its timers after typing.

**What a consumer owes at its re-vendor:** a suite that types into a search box (`OnTextChanged` with `userInput` true) and asserts `onChange`'s effect at once now runs its timers first (the kit's `__fireTimers`), presses Enter, or builds the box with `debounce = 0`. A host whose `onChange` must run per key (a live preview that costs nothing) passes `debounce = 0`. **A host that kept its own debounce behind `onChange`** (BankLedger's 0.2 s `ScheduleApplyFilter`) can drop it and apply at once in `onChange`, or keep exactly its own timing with `debounce = 0`; keeping both delays the filter by both.

## What changed at version 34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1, too: the loading state (`PL-LK-149`, LibKa0s#149)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-149`): a view that waits on a load or a stepped build (`LibKa0s-Stepper-1.0`) shows what it knows at once and repaints when the rest arrives, and meanwhile says so, rather than showing an empty view. A new paired file, `WidgetsLoading.lua`, arrives at minor **1** (`lib.__loadingMinor`, `lib.__loadingShellMinor`; load order: after `WidgetsSearchBox.lua`), so the version key gains a fifteenth number. `Widgets.lua` stays at **34**: v1.137.0 is unreleased, and the shell itself did not change for it.

### `LoadingState(parent, opts)` (Since `WidgetsLoading` 1)

Builds the loading state over `parent`, **hidden**, and answers a table:

| Member | What it does |
|---|---|
| `ls:Show(text)` | Shows it, with `text` for this wait, or the default words |
| `ls:Hide()` | Hides it. The repaint that has the data calls this: the library never guesses when a load ended |
| `ls:IsShown()` | Whether it shows |
| `ls:SetText(text)` | Changes the words (a count, a stage); nil or "" puts the default words back |
| `ls.frame`, `ls.label` | The covering `Frame` and its one `FontString` |

`opts`: `owner` (a registered skin owner), `text` (the default words, else `LOADING_STRINGS.LOADING`), `anchor` (`"CENTER"`, the default, for a pane; `"TOP"` for a list whose first rows may already show) and `y` (with `"TOP"`, px under the top edge, `LOADING_STATE.TOP_Y` by default).

- **Its frame** covers the parent (`SetAllPoints`), `LOADING_STATE.LEVELS` (5) levels above the parent's frame level where the parent answers one, and takes no mouse.
- **Its line** is centered in the frame, or `y` px under its top edge. An owned state paints it through the owner's facade, `Text(label, "muted")`: the owner's `text.muted` and body font, replayed on every skin switch. Owner-less, it is `GameFontDisableSmall` in gray (0.6, 0.6, 0.62). The words are ASCII.
- An owner-less state inside a window an owner paints is reported through `OwnerWarnings`, as every constructor's is (`kind` `"LoadingState"`).

**New members:** `LoadingState`, `LOADING_STRINGS` (`{ LOADING = "Loading..." }`, read with `rawget`) and `LOADING_STATE` (`{ TOP_Y = 8, LEVELS = 5 }`, read-only layout figures).

`tests/test_widgets_loading.lua` (new) carries its cases. **What a consumer owes:** nothing at the re-vendor. **To adopt** (the owner's rulings for LibKa0s#149): a pane or a list that waits on a load or a stepped build shows a `LoadingState` meanwhile and hides it in the repaint that has the data; a host's own "Loading..." or "Reading ..." note is deleted for it.

## What changed at version 34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1, too: the virtual list (`PL-LK-X6`)

Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`PL-LK-X6`, X-6 of its `01_AUDIT.md`): seven addons build a frame per data row, or no list that draws its visible rows first (CharacterLedger's family windows, DropWatcher's tables, ConsumableMaster's Macros, LootHistory's Holdings, PGFE's Blocked Leaders, QuickComms' Groups lists, MultiMeters' Insights panels), so a long list costs a frame a row on its first open and a walk of all of them on every repaint. A new paired file, `WidgetsVirtualList.lua`, arrives at minor **1** (`lib.__vlistMinor`, `lib.__vlistShellMinor`; load order: after `WidgetsLoading.lua`), so the version key gains a sixteenth number. `Widgets.lua` stays at **34**.

### `VirtualList(parent, opts)` (Since `WidgetsVirtualList` 1)

Builds a list over `parent` (all points) that draws any number of data rows through a **fixed pool of row frames sized to its viewport**, and answers a table:

| Member | What it does |
|---|---|
| `vl:SetCount(n)` | Sets the number of data rows (or a function answering it). The offset is kept on the list (clamped), and the visible rows are bound again |
| `vl:Refresh()` | Binds the visible rows again (the data changed); a `count` function is read again |
| `vl:SetOffset(n)` | Shows the list from data row `n + 1` (0-based, clamped to `0 .. Stats().maxOffset`, rounded to a whole row). The same offset binds nothing |
| `vl:GetOffset()` | The 0-based offset |
| `vl:ScrollTo(index)` | Brings data row `index` into view with the least move: no move when it shows, else it becomes the first or the last whole row |
| `vl:Resize()` | Re-reads the viewport's height, grows the pool to it and binds again. The list's own frame calls it on `OnSizeChanged`; a host that sizes the list another way calls it |
| `vl:RowFor(index)` | The pooled row showing data row `index`, or nil when it is not in view |
| `vl:Visible()` | The first and last data rows in view (a part row included), or nil with nothing shown |
| `vl:Stats()` | `{ built, binds, count, offset, maxOffset, capacity }`: rows built (the pool), binds so far, the data count, the offset, its largest value, the rows the viewport holds. The figures a host's `tests/perf.lua` holds as exact ceilings |
| `vl.frame`, `vl.content`, `vl.bar`, `vl.rows` | The covering `Frame`; the rows' area inside it; the scroll bar (`Slider`; nil with `bar = false`); the pool, top to bottom (`row.index` is the data row a shown row holds, nil on a hidden one; `row.slot` its place) |

`opts`:

| Field | Meaning |
|---|---|
| `rowHeight` | Required. A positive number, each row's height in px. A missing or non-positive one raises |
| `bind` | Required. `bind(row, index, vl)`: dress `row` for data row `index`. Called for each shown row whenever the rows it shows change, and only for those, each call under pcall: a raising `bind` costs its own row, its error goes to `geterrorhandler()`, and every other row and the bar still draw (`PL-LK-R2`). A missing one raises |
| `count` | The number of data rows, or a function `count(vl)` read on every `Refresh` (and so on `SetCount` and `Resize`). Default 0 |
| `create` | `create(row, vl)`: called once per pooled row when it is made: the host's fonts, textures and scripts go here, painted through its own skin facade |
| `owner` | A registered skin owner: the bar is painted through the owner's facade, `ScrollBar(bar, { track })`, and follows its skin. Owner-less, the track is black at 0.3 alpha under the stock knob |
| `gap` | px between rows (default 0). The pitch is `rowHeight + gap` |
| `wheel` | Rows a wheel notch moves (default `VIRTUAL_LIST.WHEEL_ROWS`, 3) |
| `bar` | `false` builds no bar and gives the rows the whole width |
| `rowType` | The rows' frame type (default `"Button"`) |

- **The pool** holds `ceil(viewport height / pitch)` rows, a part row at the bottom included (the list's frame clips its children). It is built at once for the viewport the list reads when it is made, and **grows** when the viewport grows; it **never shrinks**: a row past the viewport or past the data is hidden with its `index` cleared and kept for later. 10,000 data rows in 200 px of 20 px rows build ten rows; a scroll builds none.
- **The viewport** is the list frame's height, else, before the client has laid the frame out, the parent's. A list made in a parent with no height yet builds no row until its `OnSizeChanged` (or the host's `Resize`).
- **The offset** runs from 0 to `max(0, count - whole rows shown)`, so the last data row scrolls fully into view. A shrinking `count` pulls it back onto the list.
- **The bar** sits inside the frame's right edge, `VIRTUAL_LIST.BAR_W` (16) px wide, the rows `BAR_GAP` (4) px clear of it. It carries the list's range (`0 .. maxOffset`) and offset, which the list sets without its own `OnValueChanged` moving the list again; dragging it moves the list to the row its value names. With nothing to scroll it stays shown, **disabled**, so the rows' width does not move with the count. The wheel scrolls over the rows and over the bar.
- **It paints no row and owns no data.** Rows are the host's, dressed in `create` and `bind`; a row recorded with the host's facade repaints itself on a skin switch (a hidden pooled row on its next show, `Skin` 20).
- An owner-less list inside a window an owner paints is reported through `OwnerWarnings`, as every constructor's is (`kind` `"VirtualList"`).
- **No AceGUI-page variant.** A settings page that needs a long list gives an AceGUI `SimpleGroup` a fixed height, builds the list on the group's `content` frame and calls `vl:Resize()` when the group's height is set. An AceGUI widget type would be released and acquired again on every page draw, the cost the list exists to avoid.

**New members:** `VirtualList` and `VIRTUAL_LIST` (`{ BAR_W = 16, BAR_GAP = 4, WHEEL_ROWS = 3 }`, read-only layout figures).

**Measured offline** (`tests/perf.lua`, mock frames, one machine): 10,000 data rows in a 400 px viewport of 20 px rows open in 0.26-0.27 ms, 119,072 bytes, 23 frames (the pool's 20, the list's frame, content and bar) and 20 binds; a page down binds 20 rows and makes no frame (1,056 bytes); a doubled viewport makes the 20 new rows only. A frame a data row, bound once, made 10,000 frames in 35-62 ms and 49.8 MB on the same mock. `tests/test_widgets_virtual_list.lua` (new) carries the cases. **What a consumer owes:** nothing at the re-vendor. **To adopt** (X-6, the rollout): a host list that builds a frame per data row, or walks every row on a repaint, draws through `VirtualList` (its row's look in `create`, its data in `bind`, `SetCount` or `Refresh` on a data change), and its `tests/perf.lua` holds the pool's size and the binds exact.

## What changed at version 33.4.7.19.3.8.8.9.7.2.3.1.1: a locked window hides its resize grip (`R8B-LK1`)

Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/` (`R8B-LK1`), the owner's ruling of 2026-12-16 that a locked window shows no resize handle. The grip's lock lives in `LibKa0s-Core-1.0` minor 22 (`MakeResizable`'s `opts.isLocked`, `grip:Sync()`, `grip:IsLocked()`, `SyncResizeGrips([owner])`; see that major's version 22.3 document). Two files here read it: `Widgets.lua` 32 -> **33** and `WidgetsHeader.lua` 6 -> **7**. Every other file stays at its minor. No member is added on the library table.

- **`Fold` (WidgetsHeader 7).** When the host passes no `gripShown`, an expand now asks the grip itself: a grip carrying its own `IsLocked` function (one Core minor 22 built; read with `rawget`, so only a grip Core built answers it) stays hidden while `grip:IsLocked()` answers true. A host `gripShown` still decides when it is given, and any other grip shows on expand as at minor 6. Every lay-out also writes `grip.__folded` (true folded, nil expanded), which Core's `Sync` and the sized frame's `OnShow` read, so neither shows a grip while the window is folded. Folded still hides the grip.
- **`Footer` (Widgets 33).** With `opts.resize`, the right inset follows `foot.grip`: while the grip is hidden (a locked window, Core's `isLocked`) the right side starts `FOOTER.PAD` in rather than `FOOTER.GRIP`, so the marks and the right line close up into the corner. The grip's `OnShow` and `OnHide` re-lay the footer (hooked once each), and the footer's own `OnShow` reads the grip again, because the client fires neither on a child of a hidden window. A `foot:SetGrip(on)` is still honored, AND-ed with the grip's shown state. A footer with `opts.grip = true` and a grip of the host's own is unchanged: the footer does not see that grip, and the host keeps `SetGrip`.
- **The marker's font (comment fix, LibKa0s#143 item 1).** `WidgetsHeader.lua`'s `markerString` comment said the word takes the anchor's font first and `m.font` after it; the code, unchanged, does the opposite: `marker.font` (a template) wins whenever it is given, and the anchor's font is copied only without it, else `GameFontNormal`. The marker table above reads correctly with that order.

`tests/test_core_resize_lock.lua` (new) carries the four fold cases (red under WidgetsHeader 6 where they move behavior), and `tests/test_widgets_footer.lua` the footer case (red under Widgets 32). The minor pins in `tests/test_header_minimize.lua`, `tests/test_header_buttons_state.lua`, `tests/test_header_fold_marker.lua` and `tests/test_widgets_draghandle_anchor.lua` move to 7 and 33.

**What a consumer owes at its re-vendor:** re-pin a suite that pins `Widgets` 32 or `WidgetsHeader` 6. A host footer whose grip it hides by hand now gives the grip's corner back while it is hidden, which is the intended look. **To adopt:** pass `isLocked` in `opts.resize` (or to its own `MakeResizable`), drop a `gripShown` that only mirrored the lock, and sync from the lock's reaction (the Core document).

## What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1: the fade (`LK-FADE`, LibKa0s#98)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FADE`, LibKa0s#98, the lead's calls C1-C5). Windows and HUD displays fade in on show and out on hide. `WidgetsFade.lua` is new at minor **1**, a secondary file of this major paired on the shell's minor (load order: after `WidgetsFramePick.lua`), and `WidgetsCopyWindow.lua` moves 8 -> **9**: the copy window shows and hides through the fader. Every other file stays at its minor. This version also carries `WidgetsHeader.lua` 6 (the fold's mode marker, below): both landed in v1.134.0, so the key `32.4.7.19.3.8.8.8.6.2.3.1` was never released and this document replaces it.

### The fade

One fader per frame. Only alpha animates: no Show, Hide or geometry call is delayed except the fade-out's one real Hide, and nothing hooks a Blizzard frame.

| Member | What it does |
|---|---|
| `W.FADE` | `{ MIN = 0, MAX = 1, STEP = 0.05 }`, the sliders' range and step (C1). Read-only. |
| `W.FADE_DEFAULTS` | `{ fade = true, fadeIn = 0.2, fadeOut = 0.2 }` (C1). A host's `defaults/` copies these three keys under the path its rows write. |
| `W.RegisterFade(owner, source)` | Registers the owner's (the host's folder name) config: `source` is a table or `fn() -> table` with `fade` (bool), `fadeIn`, `fadeOut` (seconds). Read at every show and hide, so a settings write or profile switch needs nothing else. `nil` forgets the owner. |
| `W.FadeConfig(owner)` | Answers `on, fadeIn, fadeOut`. An owner with no registration, or a field missing, not a number or secret, takes the default. Durations clamp to 0..1; 0 is no fade. |
| `W.FadeMode([mode])` | `"live"` or `"instant"` (every show and hide completes in its call). An explicit `nil` goes back to the environment's: the global `LIBKA0S_FADE_MODE`, which the test kit (revision 76) sets to `"instant"`, else `"live"`. With no argument it only reads. |
| `W.Fader(frame, spec)` | Attaches (idempotent; a later call merges spec fields) and answers the fader. `spec.owner` (the config to read), `spec.secure` (bool or `fn(host)`; default `frame:IsProtected()`), `spec.alpha` (the resting alpha, a number or `fn(host)`), `spec.host` (passed to those functions). |
| `fader:Show()`, `fader:Hide()`, `fader:SetShown(on)`, `fader:Toggle()` | Show sets alpha 0, calls the real Show and ramps to the resting alpha; Hide ramps to 0, then calls the real Hide and puts the resting alpha back on the hidden frame. A show during a fade-out reverses it from the alpha now (never re-hidden, never restarted at 0); a hide during a fade-in reverses the other way, at proportional speed. |
| `fader:IsShown()` | The LOGICAL state: false from the moment a fade-out starts, though the frame's own `IsShown()` stays true until the real Hide. A toggle reads it, so a second press during a fade-out reverses it (C5). |
| `fader:IsFading()`, `fader:Finish()`, `fader:Alpha()` | `"in"`, `"out"` or nil; complete the fade now; the alpha now. |
| `fader:RestingAlpha()`, `fader:SetRestingAlpha(a)` | The alpha a fade-in ends at: `spec.alpha`, else the one set here, else the frame's own alpha when the fader attached (1 when that is not a plain number above 0). A display with an opacity setting states it, so the fade never fights it. |
| `W.FaderOf(frame)` | The frame's fader, or nil. |
| `W.FadeShow(frame, owner)`, `W.FadeHide(frame, owner)`, `W.FadeSetShown(frame, on, owner)`, `W.FadeToggle(frame, owner)` | The frame-level calls, attaching a fader for `owner` on first use. |
| `W.FadeShown(frame)` | The logical state through the frame's fader; a frame with none answers its own `IsShown()`. |
| `W.FadeIsFading(frame)` | `"in"`, `"out"` or nil. |
| `W.FadeStep(seconds)`, `W.FadeFinish()`, `W.FadeActive()` | Test seams: advance every running fade by `seconds`; complete them all (answers how many); how many run. |

**Secure frames (C3).** A secure or protected frame fades IN only: its hide is immediate, and in combat the fader calls neither Show nor Hide on it (the call answers false; the host's own combat gating stands). When combat starts (`PLAYER_REGEN_DISABLED`, registered through Core's `SafeRegisterEvent` only while a fade runs) every fade-out and every secure frame's fade completes at once.

**The driver.** One library frame steps every fade from its `OnUpdate`'s `elapsed`, set only while a fade runs, so an idle client pays nothing. The host frame's scripts are never touched. A frame hidden by someone else (Escape through `UISpecialFrames`, a host's own `Hide`) stops its fade at the next step and gets its resting alpha back; a show that arrives before that step, on a frame whose fade-out someone else ended with a Hide, shows it afresh rather than reversing a fade nobody can see (`LK-REV`). The fade-out's real Hide is re-entrant: when the frame's `OnHide` starts a new fade on it (a host reopening the window), that fade keeps its alpha. A frame the fader cannot see re-shown is one shown again by a plain `Show` while a fade-out runs (its `IsShown()` never went false): that fade-out still ends in a Hide, so every show of a routed frame goes through the fader, and a pooled frame is not routed (C8: rows, icons and bars inside a display never fade), or calls `fader:Finish()` before its release.

**What the library routes (C4).** The debug console (DebugLog 25), the copy window (WidgetsCopyWindow 9), the export modal (ExportWindow 2), the perf panel (PerfPanel 15), the sim step panel (SimPanelRender 8) and the waypoint arrow (WaypointArrow 5) fade both ways; the icon browser (IconBrowser 5) and the skin picker (OptionsSkinPicker 14) fade in only, because their close is a teardown done in one pass (the icon browser's catcher, picker and address window; the skin picker's preview revert and its queue's next picker). Left out: `Toast` and `Callout` (each keeps its own animation), `TestStrip` and docked strips (they follow their host), menus, dropdowns, tooltips, popups and the context menu (transient companions of a window that fades), and the Options panel itself (Blizzard's Settings canvas owns its show). Each routed call resolves the fader at call time, so a Widgets copy without one behaves as before.

**Headless.** The kit's mock runs every fade instant, so a consumer's suite asserting a routed hide's end state holds unchanged. A suite testing the ramp calls `W.FadeMode("live")`, advances with `W.FadeStep(s)` or completes with `W.FadeFinish()`, and restores with `W.FadeMode(nil)`.

**Wiring a host's toggle.** `W.RegisterFade(addonName, function() return db.profile.general end)` once (any table holding `fade`, `fadeIn`, `fadeOut`), the three rows from `O.FadeRows{ base = "general" }` (LibKa0s-Options-1.0's OptionsAppearance 9) on the General > Window tab, and the host's own windows' show and hide through `W.FadeShow(frame, addonName)` / `W.FadeHide(frame, addonName)` (or a `W.Fader`) with `W.FadeShown` for any toggle.

## What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1, too: the fold's mode marker (`LK-FOLD`)

Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (`LK-FOLD`, the lead's call C6). A folded window hides its body, and the docked test or sim strip (`TestStrip`, `dock = "title"`) hides with it, so preview-mode's *A minimized window keeps a marker* had each host hand-build a mode word in its title bar: Ka0s Bank Ledger's and Ka0s Loot History's `modeBadge` FontStrings, and Multi Meters', Character Ledger's, Combat Trail's, Item Search's and TradeCraft's title suffixes. The word moves into the fold, opt-in. `WidgetsHeader.lua` moves 5 -> **6**; every other file stays at its minor.

### The marker: `spec.marker`, `fold:RefreshMarker()`, `fold:Marker()`, `fold:MarkerShown()` (Since `WidgetsHeader` 6)

`W.Fold(frame, spec)` takes `spec.marker`, a table:

| Field | Type | Meaning |
|---|---|---|
| `mode` | `fn(host)` | required: the host's live mode, `"test"`, `"sim"` or nil. Any other non-empty string reads as `"test"` (TestStrip's `kind` rule); nil, false, a secret, a raise or a non-string is no mode. |
| `anchor` | region or `fn(host)` | the region the word follows: `LEFT` at its `RIGHT` + `gap`. Default `frame.title`. A title that spans its band with two anchors ends at the band's edge; give the region whose right edge is where the word starts, or use `place`. |
| `word` | string or `fn(host, kind)` | optional flavor word (`SAMPLE`, `PREVIEW`); nil, a secret or a non-string falls back to the default |
| `strips` | frame or list | the host's docked strips, kept hidden while folded |
| `gap` | number | default 8 |
| `place` | `fn(fs, host)` | optional: anchors the word itself, replacing the default point |
| `parent` | frame | the FontString's parent; default the anchor's parent, else the frame |
| `font` | template name | optional; default the anchor's own font (`GetFont`), else `GameFontNormal`. Under a registered skin owner (from IR-LK-143) the anchor's font is not copied: the word is built in `font`, else `GameFontNormal`, and wears the owner's title role over it (`S.Font(fs, "title")`), so a host whose title is built from another template names that template here |
| `owner` | string | the skin owner the color follows; default `spec.owner` (a new `Fold` field, minor 6) |

- **Folded and live:** the word shows after the anchor, `TEST MODE` (`HEADER_STRINGS.MODE_TEST`) or `SIM` (`MODE_SIM`), or the host's word, in the mode's color: the owner's `strip.test` / `strip.sim` token at full strength (the strip's own wash color at alpha 1) when the owner is a registered skin owner, else the library's amber `1, 0.65, 0.15` or cyan `0.35, 0.8, 1`. A skin switch repaints it. While folded the fold also hides `strips`, on every lay-out and every `RefreshMarker`, so a host's strip logic that shows one while folded is undone.
- **Expanded, or no mode:** the word hides. **The fold never shows a strip**: expanded, the strips are the host's own show logic's (which already reads `fold:IsFolded()`), the one author of a shown strip. Restoring a strip from the fold would race a mode that ended while folded.
- **`fold:RefreshMarker()`** re-reads the mode and answers whether the word shows. Every lay-out (`Apply`, `Set`, `Toggle`) runs it after `onFold`. A host calls it after its mode changes (a test mode turned on or off, a sim started or ended) and after its own strip logic.
- **`fold:Marker()`**: the word's FontString once built (the first folded refresh with a live mode), else nil; a host may restyle it. **`fold:MarkerShown()`**: whether the word is on screen.
- A fold without `spec.marker` builds nothing and `RefreshMarker` answers false: every existing fold is unchanged.
- **Secret-safe**: the mode and the word are host answers read under `pcall` and checked with `issecretvalue` before any comparison; the fold reads no geometry for the marker.

### `HEADER_STRINGS` (Since `WidgetsHeader` 6)

Gains `MODE_TEST = "TEST MODE"` and `MODE_SIM = "SIM"`, the words Multi Meters' and Ka0s Loot History's badges say; `spec.L` overrides either.

`tests/test_header_fold_marker.lua` (new) carries eleven cases: the word after the anchor folded and hidden expanded, no mode and no marker, the two colors owner-less, a skinned owner's strip color at full strength, a flavor word and `spec.L`, the strips kept hidden folded and never shown, `RefreshMarker` following a mode change, a raising or secret mode and word, a host `place`, the words and the minor pin; each is red under `WidgetsHeader` 5. `tests/test_header_minimize.lua`'s and `tests/test_header_buttons_state.lua`'s minor pins move to 6.

**What a consumer owes at its re-vendor:** nothing in code; no fold carries a marker until its host passes `spec.marker`. A suite pinning `WidgetsHeader 5` re-pins 6.

**Adopting it.** Delete the hand-built word (a `modeBadge` FontString, or the title-suffix branch) and pass `marker = { mode = <the host's mode read>, anchor = <the title string>, strips = { <test strip>, <sim strip> } }` to the window's `W.Fold`, with `word` for a flavor (Ka0s Bank Ledger's preview sample: `word = function(_, kind) return kind == "test" and L["SAMPLE"] or nil end`). Call `fold:RefreshMarker()` wherever the mode changes, after the host's strip update. A title string that spans its band (Multi Meters' `frame.title`, anchored LEFT and RIGHT) passes `place` or an anchor at the text's end.

## What changed at version 32.4.7.19.3.8.8.8.5.2.3.1: the frame picker (`LK-FP`, for AbsorbTracker#6 and PanelMaster#13)

Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (`LK-FP`, the owner's rulings on AbsorbTracker#6 and PanelMaster#13: both build on one library picker peeled out of Aura Master). Aura Master's `modules/FramePicker.lua` moves into the library with its behavior kept and its host ties cut (no profile write, no chat line, no host locale, no host skin token). New file **`WidgetsFramePick.lua` 1**, after `WidgetsDragPlace.lua`, paired on the shell (`__framePickMinor`, `__framePickShellMinor`); `MODULES.WidgetsFramePick`. Every other file but `WidgetsHeader.lua` (below) stays at its minor.

### The pick: `FramePick(spec)`, `FramePickStop()`, `FramePickActive()` (Since `WidgetsFramePick` 1)

`W.FramePick(spec)` starts a pick and answers true, or false when it refused (no `spec.onPick`, or `InCombatLockdown()`).

| Field | Type | Meaning |
|---|---|---|
| `onPick` | `fn(name, frame)` | required: the picked frame's global name, and the frame |
| `onCancel` | `fn()` | optional: a right-click, Escape, combat beginning, or another pick taking over |
| `onRefuse` | `fn(words)` | optional: says a start refused in combat (default `UIErrorsFrame:AddMessage(words, 1, 0.1, 0.1)`); `words` is `COMBAT` |
| `owner` | string | the skin owner the overlay is painted for, and the default `rejectPrefix` |
| `rejectPrefix` | string or list | name prefixes never picked; default `{ owner }`, so an addon never attaches to its own frames |
| `reject` | `fn(frame, name)` | truthy: skip this frame and offer its named parent (a raising one rejects nothing) |
| `edge` | token name | the outline's color token; default `FRAME_PICK.EDGE_TOKEN`, `sem.info` (Aura Master passes its owner token `am.pick`) |
| `L` | table | word overrides by key: `PICK`, `POINT`, `COMBAT` |

- **The overlay** covers the screen at `FRAME_PICK.STRATA` (`TOOLTIP`, over the frame under the cursor's own GameTooltip) and **never takes the mouse**: if it did, it would be the frame under the cursor. Each frame it reads `MouseFocus()`, walks to the target (`FramePickTarget`), outlines it and writes its name beside the cursor (`FRAME_PICK.OFFSET` 16 up and right) with the `PICK` hint under it; with no target it hides the outline and shows the `POINT` hint.
- **It arms once both buttons are up.** The click on the host's "Pick a frame" button that started it is still down on the first frame, so it cannot pick the frame behind that button. The arming frame draws nothing.
- **Left-click on a target** ends the pick and calls `onPick(name, frame)`. **Right-click** or **Escape** ends it and calls `onCancel()`; the Escape is swallowed for that one key (`SetPropagateKeyboardInput(false)`, handed back next frame) so it does not also close a window. **Combat beginning** ends it with `onCancel()`: the overlay toggles keyboard propagation, which is protected under lockdown.
- **One pick at a time, for the whole client.** One overlay serves every addon, as one popup menu serves every dropdown. A pick started while another runs cancels the first (its `onCancel`) first.
- **`FramePickStop()`** ends a pick with no callback, its `OnUpdate` with it: a host's stand-down (slash-commands-§7). **`FramePickActive()`** answers whether one runs.
- **Every host callback runs under `pcall`**, its error handed to `geterrorhandler()`; the pick has ended before it runs.
- **The paint**, set when each pick starts, for its owner: the outline's edge in `spec.edge`, the name in `text.accent` and the owner's body face (`GameFontNormalLarge` as the template, recorded, so Ignore fonts reaches it), the hints in `cover.text`. An owner-less pick, or one whose owner is not registered, paints Ka0s Default's values (`sem.info` 0.3, 0.8, 1; GameFontNormalLarge's gold; `cover.text` gray). A skin switch during a pick takes effect at the next pick.
- **The outline reads no size.** It anchors to arbitrary frames, another addon's aura container among them, which accepts anchors only from a frame carrying `DisableUntrustedLayoutScriptsTemplate`; covering one makes the outline's size read secret. So it is a plain frame with that template (a plain frame where the client has none) and its edge is four strips `FRAME_PICK.EDGE` (2) thick hung from its corners, never a BackdropTemplate. A target the client refuses to anchor to (`SetAllPoints` raises) is named but not outlined.

### The walk: `FramePickTarget(f [, spec])` (Since `WidgetsFramePick` 1)

Answers the nearest named ancestor of `f`, `f` itself included, that a pick may take, and its name; nil when there is none. A host stores a target by its global name, so an unnamed frame, which cannot be found again after a /reload, hands the pick to its named parent.

- A **forbidden** frame (`IsForbidden() == true`) is asked first and ends the walk: any other method raises on it.
- **Skipped, walking on:** the names in `FRAME_PICK.REJECT` (`UIParent`, `WorldFrame`), a name starting with any of `spec`'s prefixes, a frame `spec.reject` refuses. **Ended:** the picker's own overlay or outline, a frame that is its own parent, and `FRAME_PICK.HOPS` (32) steps.
- Every read is guarded (`pcall`), so a frame whose method raises reads as unnamed or parentless. `spec` may be nil: only the fixed set is rejected.

### The reads: `MouseFocus()`, `ResolveFrame(name)` (Since `WidgetsFramePick` 1)

- **`MouseFocus()`**: the frame under the cursor, the first (topmost) of `GetMouseFoci()`; nil without the function, with an empty answer or when it raises. Both clients have `GetMouseFoci` (`GetMouseFocus` is gone on both); Aura Master's `Compat.GetMouseFocus` is this read.
- **`ResolveFrame(name)`**: the frame a stored name names now, `_G[name]` when it is a table with `GetObjectType` and not forbidden; else nil. What a host calls on `ADDON_LOADED` and `PLAYER_ENTERING_WORLD` to re-resolve a target that loads late (a third-party unit frame), falling back to its own geometry while it answers nil.

### `FRAME_PICK`, `FRAME_PICK_STRINGS`, `ANCHOR_POINTS`, `ANCHOR_POINT_LABELS` (Since `WidgetsFramePick` 1)

- `FRAME_PICK = { REJECT = { UIParent = true, WorldFrame = true }, HOPS = 32, EDGE = 2, STRATA = "TOOLTIP", OFFSET = 16, EDGE_TOKEN = "sem.info" }`. Read-only; writing to it moves nothing a pick already read.
- `FRAME_PICK_STRINGS = { PICK = "Left-click to pick, right-click to cancel", POINT = "Point at a named frame. Right-click to cancel.", COMBAT = "Can't pick a frame in combat." }`; `spec.L` overrides any by key.
- `ANCHOR_POINTS`: the nine points in reading order, `TOPLEFT`, `TOP`, `TOPRIGHT`, `LEFT`, `CENTER`, `RIGHT`, `BOTTOMLEFT`, `BOTTOM`, `BOTTOMRIGHT`, for an anchor-point dropdown; `ANCHOR_POINT_LABELS[point]` its US English label ("Top left", "Center", ...).

### What the host still owns

Everything after the name: where it is stored, the anchor points and offsets, the re-resolve on `ADDON_LOADED` / `PLAYER_ENTERING_WORLD` and the fallback while the target is missing, what a combat refusal says (`onRefuse`), and the settings row (a typed name and a "Pick a frame" button). A host anchoring to a protected or secret-aspect frame guards its own geometry reads; the picker reads none of the target's.

`tests/test_widgets_framepick.lua` (new) carries fourteen cases: the members and minor pin, the walk (named ancestor, the screen, a forbidden frame, the owner's prefix, a prefix list, `reject`, a raising `reject`, a self-parent loop and `HOPS`), the arming, the pick, a click with no target, right-click, Escape and combat, the combat refusal through `onRefuse` and the client's error line, one pick at a time and `FramePickStop`, a raising `onPick`, the paint owner-less and owned with `spec.edge` and `spec.L`, `MouseFocus` and `ResolveFrame`. Each is red under a Widgets major without `WidgetsFramePick.lua`.

**What a consumer owes at its re-vendor:** nothing in code; nothing runs until a host calls `FramePick`. A host whose tests load library files by name adds `WidgetsFramePick` after `WidgetsDragPlace`; a host that stubs the Widgets table by name adds `FramePick`, `FramePickStop`, `FramePickActive`, `FramePickTarget`, `MouseFocus`, `ResolveFrame`, `FRAME_PICK`, `FRAME_PICK_STRINGS`, `ANCHOR_POINTS` and `ANCHOR_POINT_LABELS`. `.luacheckrc` reads `GetMouseFoci`.

**Adopting it.** Aura Master: `FP.Start(pick, cancel)` becomes `W.FramePick({ owner = "AuraMaster", edge = "am.pick", onPick = pick, onCancel = cancel, L = { PICK = L["Left-click to attach, right-click to cancel"], POINT = L["Point at a named frame. Right-click to cancel."] } })`, `FP.NamedAncestor(f)` becomes `W.FramePickTarget(f, { owner = "AuraMaster" })`, `FP.Stop` and `FP.IsActive` become `FramePickStop` and `FramePickActive`, and `Compat.GetMouseFocus` may become `W.MouseFocus`; `FP.PickFor` keeps its own refusal line and container writes, passing `onRefuse` or refusing before it calls. AbsorbTracker#6 and PanelMaster#13: a typed name plus a "Pick a frame" button that calls `W.FramePick({ owner = <folder>, onPick = <store the name> })`, the anchor dropdowns over `ANCHOR_POINTS`, and `ResolveFrame` on `ADDON_LOADED` and `PLAYER_ENTERING_WORLD`.

## What changed at version 32.4.7.19.3.8.8.8.5.2.3.1: the stock minimize mark and the fold (`LK-137`, LibKa0s#137)

Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/` (`LK-137`, the owner's ruling: the library mark, the fold helper, then Multi Meters' adoption; the standard rule and the per-addon HUD rollout are separate follow-ups). Multi Meters drew the collection's only minimize control by hand: `modules/HeaderControls.lua`'s two-state `minimize` control, `Window_Header.lua`'s `ApplyMinimized` and the grip handover with `Window_Frame.lua`'s `ApplyLock`. Both halves move here, opt-in. `WidgetsHeader.lua` moves 4 -> **5**; every other file but the new `WidgetsFramePick.lua` (above) stays at its minor.

### The mark: `spec.minimize`, `hb.minimize`, `btn:SetMinimized(on)`, `btn:GetMinimized()` (Since `WidgetsHeader` 5)

- **`HeaderButtons(bar, { minimize = { fold, get, onClick, shown, tip, expandTip } })`** builds a stock mark keyed `"minimize"`, **inward of settings**: left to right `extras . minimize . settings . close`, Multi Meters' order. It is in `hb.order`, `hb.offsets.minimize` and `hb.right` like any other mark, and the answer carries it as **`hb.minimize`** (not in `hb.extras`). Without `spec.minimize` (or with a non-table) nothing changes: no mark, and the extras keep their slots.
- **Two faces.** Expanded: the `minimise` art (the Media catalog's key, British in the library's catalog; else the glyph `HEADER_STRINGS.MINIMIZE_GLYPH`, `-`) and the tip `MINIMIZE_TIP` ("Minimize window"). Folded: the `expand` art (else `EXPAND_GLYPH`, `+`) and `EXPAND_TIP` ("Expand window"). The tip says what a click does, read on each hover; an open tooltip re-reads it when the face turns. `minimize.tip` and `minimize.expandTip` replace the two tips, and `spec.L` overrides any of the four words by key. A host that prunes its icons declares both `minimise` and `expand`; with `expand` missing the folded face keeps the `minimise` art.
- **`btn:SetMinimized(on)`** turns the face (art or glyph, and the tip) and repaints; **`btn:GetMinimized()`** answers the face's state. The first face is `minimize.fold:IsFolded()`, else `minimize.get()`, else expanded.
- **The click** runs `minimize.onClick(btn, button)` when the host gave one; otherwise it toggles `minimize.fold`, which keeps the face itself. Without either, the click does nothing: a host with no fold calls `SetMinimized` from its own apply.
- **`minimize.shown = false`** builds it hidden; `SetShownState` re-lays the strip as for any extra (a host setting such as Multi Meters' `showMinimize`).
- **Painted as every header mark.** It is an ordinary `HeaderButton`: the owner facade's `Mark` (`icon.tint` at rest, `text.link` under the pointer), recorded, so the owner's skin switch repaints it, and replayed by `S.Header` through `hb.right` exactly as the extras are. No paint path of its own; the face survives a switch.

### The fold: `Fold(frame, spec)` (Since `WidgetsHeader` 5)

`W.Fold(frame, spec)` answers a fold over the window `frame` (nil for a non-table frame). Nothing is laid out until the first `Apply`, `Set` or `Toggle`.

| Field | Type | Meaning |
|---|---|---|
| `header` | number or `fn(host, frame)` | the folded height (Multi Meters: the title band plus its edges). A missing, non-positive or secret answer means no resize. |
| `body` | frame or list of frames | hidden while folded: the body, a column-header strip, a notice |
| `grip` | frame | the resize grip: hidden while folded; shown expanded only when `gripShown` agrees |
| `gripShown` | `fn(host)` | optional: answers false to keep the grip hidden expanded (the lock, the grip's other author) |
| `get`, `set` | `fn(host)`, `fn(host, folded)` | the state in the host's profile (the lock pattern); without `get` the fold keeps its own |
| `host` | any | handed to every callback; default the frame |
| `secure` | bool or `fn(host)` | true when the window hosts secure children: fold and expand are refused under `InCombatLockdown()` |
| `onRefuse` | `fn(host, words)` | optional: says the refusal (default `UIErrorsFrame:AddMessage(words, 1, 0.1, 0.1)`); `words` is `FOLD_COMBAT` |
| `onFold` | `fn(host, folded, changed)` | optional: after every lay-out; `changed` is false when it re-laid the state it already had |
| `resize` | bool | false: the fold sets no height (a host that re-pins its own anchors in `onFold`, as Multi Meters' collapse unpins its frame from the anchor's bottom) |
| `L` | table | optional locale override (`FOLD_COMBAT`) |

- **`fold:Set(folded)`**: writes the state through `set(host, folded)` and lays it out. **Folding** stores the frame's height (skipped when it is secret or already the header's) and sets the header's height; **expanding** a window this fold shrank sets the stored height back. Either way the body list is shown or hidden, the grip follows, the attached mark's face turns and `onFold` runs. The frame itself is never hidden and its movable flag never touched, so the header still drags it. Answers true.
- **In combat** a window whose `secure` is true refuses `Set` and `Toggle`: nothing is written or laid, `onRefuse` (or the client's error line) says `FOLD_COMBAT` once, and it answers false. A window without secure children folds in combat; a frame the host owns is not protected.
- **`fold:Apply()`**: lays the window out from `IsFolded()`, writing nothing. A host that re-lays its config (its body anchors, its size) calls it last, so the next unrelated settings change does not undo a fold. A re-apply while folded keeps the stored height. Under the combat bar it lays nothing and answers false, silently.
- **`fold:Toggle()`**, **`fold:IsFolded()`** (`get(host)`, a raising getter reading as expanded), **`fold:Attach(mark)`** (the mark it keeps the face of; HeaderButtons attaches `minimize.fold`'s), **`fold:ExpandedHeight()`** (the height the last fold left, nil before one; a host saving its size while folded saves this).
- **Every host callback runs under `pcall`**, its error handed to `geterrorhandler()`, so a raising getter, setter or `onFold` never breaks the click.
- **Both clients.** Nothing here is client-specific; Forever answers no secret heights and the same code runs.

### `HEADER_STRINGS` (Since `WidgetsHeader` 5)

Gains `MINIMIZE_TIP = "Minimize window"`, `EXPAND_TIP = "Expand window"`, `MINIMIZE_GLYPH = "-"`, `EXPAND_GLYPH = "+"` and `FOLD_COMBAT = "Can't minimize or expand this window in combat."`. Multi Meters' own words, so its adoption keeps its strings.

`tests/test_header_minimize.lua` (new) carries fourteen cases: the mark's slot and order, its two faces and words, the glyph fallback, the skin switch, the shown flag, the fold's collapse and expand, a persisted fold applied twice, the grip's two authors, `resize = false`, the combat refusal, the mark driving its fold, raising callbacks and a secret height; each but the minor pin is red under `WidgetsHeader` 4. `tests/test_header_buttons_state.lua`'s minor pin moves to 5.

**What a consumer owes at its re-vendor:** nothing in code; no window carries the mark until its host passes `spec.minimize`. A suite pinning `WidgetsHeader 4` re-pins 5; a host that stubs the Widgets table by name adds `Fold`.

**Adopting it (Multi Meters first, LibKa0s#137):** build one fold per window with `header = collapsedHeight`, `body = { self.body, self.headerFrame }`, `grip = self.grip`, `gripShown = function(win) return not win.locked end`, `get`/`set` through the `frame.minimized` write seam, `resize = false` and `onFold` doing the anchor re-pin, the notice and empty hiding, the test strip and the title; call `fold:Apply()` where `ApplyMinimized` ran, and pass `minimize = { fold = fold, shown = frameCfg.showMinimize ~= false }` to HeaderButtons in place of the hand-rolled control. Its `ApplyLock` keeps asking `fold:IsFolded()` for the grip. The window has no secure children, so `secure` stays unset. The standard rule (standalone-windows) and the per-addon rollout are separate issues.

## What changed at version 32.4.7.19.3.8.8.8.4.2.3: `place.width`, the width the host states (`ISS-LK131`, LibKa0s#131)

Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (`ISS-LK131`, from Aura Master's PS-AM review, `docs/revendor/2026-12-01-v1.124.0/03_DECISIONS.md`). `WidgetsDragPlace.lua` 2 -> **3**; `WidgetsDragHandle.lua` 19 (moved by the lint change below, in the same release) remembers the width `ApplyWidth` set.

- **Why.** Under an anchor on secret geometry (an Aura Master container attached to an engine frame) every frame the host builds there reads its width as secret: the extent, the handle and a docked strip. The handle fell back to its label's width, and a strip docked `dock = "anchor"` read nil twice and was never sized (zero width). Aura Master worked around it by overriding its extent's `GetWidth`, which still left a test strip narrower than a handle that overhangs its block.
- **`place.width` (Since `WidgetsDragPlace` 3).** A number or `function() -> number`, in the handle's UI units, read on **every** placement, so a getter follows configuration without a rebuild. Accepted only as a finite number `>= 0`: a getter that raises, a secret (asked about with `issecretvalue` before anything compares it), a negative or non-finite value, or a non-number counts as none. **It replaces the extent read** for the floor: with a valid `width` the extent's `GetWidth` is not called, and the handle is `max(width, handle:Measure())` (never narrower than its label and marks). Without one, the extent's width, as before.
- **The docked strip's width**, in order: the engine's read of the handle's width (so plain geometry is unchanged); the width `ApplyWidth` last gave the handle; `place.width`; the extent's width. On a secret anchor the second gives the handle's true width, an overhang included, so the test strip matches the drag strip; the third sizes a strip whose handle was never fitted (hidden at build, test mode on from login).
- **`ApplyWidth` remembers its width** (`WidgetsDragHandle` 19): an internal field, `__appliedWidth`, written after its `SetWidth`. The host's own `SetWidth` or `SetSize` on the instance clears it with the fit, so a host that sizes the strip itself is never overruled by a stale width. Not a public method.
- **Both clients.** Forever has no `issecretvalue` and its frames do not read secret, so nothing changes there unless a host passes `width`, whose floor is then the host's. In combat an automatic placement still does not re-fit; a strip keeps the handle's last applied width.

`tests/test_widgets_draghandle_anchor.lua` gains thirteen cases (the floor, the max rule, the extent never read, a getter re-read, a raising getter, a secret width asked about first, invalid values, the strip on a secret anchor, the overhang, a never-fitted handle, a host's own `SetWidth`, combat, plain geometry unchanged), eleven red under `WidgetsDragPlace` 2, and its minors case re-pins.

**What a consumer owes at its re-vendor:** nothing unless it opts in. A host on secret geometry states its block's width, `place = { extent = ..., grow = ..., width = function() return container.stripExtent and container.stripExtent.span end }` (Aura Master), and drops any `GetWidth` override on its extent; gate on `WidgetsDragPlace >= 3`, since an older copy ignores `width`. A suite pinning `WidgetsDragPlace` 2 re-pins it.

## What changed at version 32.4.7.19.3.8.8.8.4.2.3: the Footer's pixel watch stops at the host's window (`ISS-LK132`, LibKa0s#132)

Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (`ISS-LK132`, the owner's option 1: opt-in). `Widgets.lua` 31 -> **32**, beside `LibKa0s-Core-1.0`'s CorePixel 3 (`Core.PixelStop`, `Core.RefreshPixels`; the Core document, version 21.3).

- **Why.** Every pixel line and pixel edge here is kept one physical pixel by Core's pixel watch, which post-hooked `SetScale` on the holder and every ancestor: a per-instance `hooksecurefunc` that writes a `SetScale` key onto each, so a footer under a window docked into a frame the host does not own wrote onto that frame.
- **`Footer(parent, { pixelStopAt = frame })` (Since 32).** A frame, normally the host's window (the footer's `parent` or an ancestor of it). The footer registers it with `Core.PixelStop` and its hairline's watch ends there, inclusive: nothing above it gains a hook. The footer's own `OnShow` re-lay then also re-sizes the hairline, so a scale change above the stop, which no hook sees, is picked up on the next show; a UI scale or display-size change re-sizes it at once (UIParent's `OnSizeChanged`, which writes no key). Without the option: the same walk and the same `OnShow` as at 31.
- **Under a Core without `PixelStop`** (older than CorePixel 3) the option is **refused safely**: the hairline is drawn one UI unit high (1 or 2 px) and is not watched at all, since an old Core can only walk to the top and the host asked not to write above its stop.
- **Internal:** `lib.__pixelEdged(frame, stopAt)` and `lib.__pixelLine(texture, holder, horizontal, n, stopAt)` take the stop through to Core (a Core older than CorePixel 3 ignores it on `__pixelEdged`; `__pixelLine` refuses as above).
- **No per-widget option** on Dropdown, SearchBox, LineChart or Bar: a host that hosts those under a frame it does not own calls `Core.PixelStop(root)` once, on its own root, **before** building under it, and every watch under that root (each widget's, and each skin repaint's `P.pxWatch`) ends there. Re-check trigger: a host needs different stops for siblings under one root.

`tests/test_widgets_footer.lua` gains six cases (the default walk, characterized first; a non-owned parent's keys unchanged; a UI scale change; a scale change above the stop picked up on show; an owned footer through a paint and two skin switches; an old Core), four red under 31. Widgets.lua stays at 999 lines (the minors history in its header was condensed to make room).

**What a consumer owes at its re-vendor:** nothing unless it opts in. A host whose footer sits in its own window may pass `pixelStopAt = parent` to stop post-hooking `UIParent:SetScale` too (TradeCraft's `NS.MakeFooter`: `NS.Widgets.Footer(parent, { owner = addonName, pixelStopAt = parent })`). A suite pinning `Widgets` 31 re-pins it.

## What changed at version 32.4.7.19.3.8.8.8.4.2.3: the size readers ask about a secret first (`LKA-25`)

``WidgetsDragHandle.lua` minor 19 (already moved by `LKA-7` on this branch).` A value that may be secret is asked about with `issecretvalue` (read bare, at call time) before
anything compares it, as v1.124.1 did for every reader named `finite` (`F-011` of the library's
2026-12-08 review, `LKA-25` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`). In the
client `type()` of a secret number answers `"number"` and any comparison of it raises. No member,
argument or answer moves for a plain number; no reaching path was known.

- **The drag handle's number reads without a host guard** (**19**): `spec.number`, when a host
  passes one (Aura Master passes `NS.Secrets.NumberOr`), still answers every read. Without it the
  handle read `tonumber(v) or fallback`, and `tonumber` hands a secret number back, so the effective
  scale the measurer matches and the label width were compared as secrets. A secret now answers the
  read's fallback (0, so the measurer is left at scale 1 and a secret width measures 0).

## What changed at version 32.4.7.19.3.8.8.8.4.2.3: lint only (`LKA-7`)

**Lint only; the contract does not move.** `.luacheckrc`'s top-level `ignore = { "212/self", "212/event", "432/self" }` is gone, because the standard's lint section forbids any top-level `ignore` from v2.127.0 (`LKA-7` of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/`, `LK-52` of `docs/audits/2026-12-08/`). In `WidgetsDragHandle.lua` (minor 19) and `WidgetsCopyWindow.lua` (minor 8), every function that declared an implicit `self` and never read it now names that receiver `_`: `function lib.New(_, d)` where it read `function lib:New(d)`, and the same for an instance method that closes over its instance. A host calls each one exactly as before, with a colon, and the receiver lands in `_`. No member, argument, return value, string, chat line or floor moves, so the manifest differs from the previous version's only in the minor.

## What changed at version 31.4.7.18.3.8.8.7.4.2.2: a header mark's rest tint, `btn:SetTint(token)` (Ka0s Loot History #45, F50)

Ka0s Loot History's feedback round 4 (its issue #45), item F50, from that repo's spec `docs/superpowers/specs/2026-12-04-45-feedback-round-4-design.md`: the History window's farm session mark becomes the bare stopwatch tinted in the clock's state color (white not started, green running, yellow paused, orange auto-paused, muted finished), as the Farm session window's title mark is, and the filled badge square goes. The host could not tint the art itself: the mark repaints itself in `icon.tint` on every hover-out and skin switch, which would undo it, so the tint lives on the mark with the badge. `WidgetsHeader.lua` moves 3 -> **4**; every other file stays at its minor.

### `btn:SetTint(token)`, `btn:GetTint()` (Since `WidgetsHeader` 4)

- **`btn:SetTint(token)`**: a token name (a non-empty string: `"sem.good"`, a host token) rests the mark in that token instead of `icon.tint`: an art mark through the owner facade's `Mark(btn.icon, { token = token })` (recorded, so the switch's own replay draws it too), a word or glyph mark's label read from the same token. `false`, nil or `""` takes the tint off and the mark rests in `icon.tint` again. Repainted at once.
- **Under the pointer nothing changes**: the mark lights in `text.link` as any mark does, and hover-out repaints the tint. A tint set while the mark is under the pointer waits for hover-out.
- **A badge wins while badged**: a badged tinted mark draws as a badged mark (the square in the badge's token, the mark on it in `win.bg`); `SetBadge(false)` brings the tint back.
- **It survives a skin switch**: the tint is the mark's state (`btn.__tint`), read by the repaint the strip runs after each of the owner's switches, so the mark takes the new skin's color for the token.
- **A token the owner's skin cannot answer, or a mark with no registered skin owner**, rests in `icon.tint` (Ka0s Default's `0.7, 0.7, 0.72` without an owner); `GetTint()` still answers the stored name.
- **`btn:GetTint()`** answers the tint's token, or nil.

**What a consumer owes at its re-vendor:** nothing in code; no mark is tinted until a host calls `SetTint`. A host suite pinning `WidgetsHeader 3` re-pins. A host that wants to run on an older copy too checks for the method (`if btn.SetTint then ... end`): Loot History falls back to `SetBadge` on a WidgetsHeader 3 mark.

## What changed at version 31.4.7.18.3.8.8.7.3.2.2: the place spec reads a secret without comparing it (Aura Master, 2026-12-02)

`WidgetsDragPlace.lua` moves 1 -> **2**; every other file stays at its minor. No member, field or default changes.

The place spec's number reader (behind `handle:Place()`, the width fit, the flip and the drop) asked `issecretvalue` only after `v ~= v` and `v == math.huge`. In the client `type()` of a secret number answers `"number"` and any comparison of it raises, so a display whose extent reads secret (an Aura Master container anchored under a secret frame) raised "attempt to compare local 'v' (a secret number value)" on the first placement: after a preset was picked, and on `/am unlock`. The reader now asks `issecretvalue` first. A secret reads as "does not read", as minor 1 intended: the natural width, no flip, and a drop that records nothing it cannot measure.

`tests/test_widgets_draghandle_anchor.lua` gains two cases. They run `Place` under the client's view of a secret (`type()` answering `"number"`) and assert that the first inspection of a secret width or edge is the secret test. Both are red under minor 1. The kit's simulator cannot trap a self-comparison in Lua 5.1, so the order is asserted explicitly, as `testkit/secrets.lua` asks.

**What a consumer owes at its re-vendor:** nothing in code. The six place-spec hosts (AbsorbTracker, AuraMaster, ConsumableMaster, KickCD, RangeMaster, QuickComms) re-run their unlock smoke checks. Aura Master's run on a secret-anchored container is the case that raised.

## What changed at version 31.4.7.18.3.8.8.7.3.2.1: the unlock anchor (`LK-120`, LibKa0s#120)

Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/` (`LK-120`; the design `03_UNLOCK_MODE_SPEC.md` and the owner's rulings of 2026-12-01 in its `EXECUTION_RECORD.md`, which win over the spec). `Widgets.lua` moves 30 -> **31**, `WidgetsDragHandle.lua` 17 -> **18**, and a new paired file, `WidgetsDragPlace.lua`, arrives at **1**, loaded last in the major (after `WidgetsBar.lua`), so the version key grows to eleven numbers. Every other file stays at its minor. **Everything here is opt-in**: a strip, a test strip or a drag built as before behaves exactly as before.

The owner's rulings, in short: keep today's look (18px, the solid skin edge, the 2px gap; the label the host's name, no grow words; the tagged-handle marker unchanged); sideways and centered growth put the anchor on top, a compound direction decides by its vertical part; the X is optional on a HUD anchor; only displays already on `DragHandle` are in scope; free drop with opt-in snap; the right-click opens the page and the instance (no tab requirement), one `openSettings` for the gear and every right-click; and the shape is **options on `DragHandle`**, not a new composite.

### The place spec, `spec.place` (Since `WidgetsDragHandle` 18, `WidgetsDragPlace` 1)

`{ extent, grow, side, width, onDrop, snap }` (`width` Since `WidgetsDragPlace` 3). A strip built with one hands its **placement and width** to the library (*The unlock anchor* under *The unlocked drag handle*): it sits centered on the edge its display grows away from (growing up, or a compound whose vertical part is up: under the display; everything else: on top), `DRAG_HANDLE.GAP` clear, as wide as `max(place.width or else the extent's width, handle:Measure())`. It places on `handle:Place()`, on the strip's show and hide, on a frame extent's `OnSizeChanged` and after a free drop; in combat an automatic placement anchors and does not re-measure. New methods on such a strip: `handle:Place()`, `handle:Side()`, `handle:IsFlipped()`, `handle:Extent()`. New lib-level members (all pure but the last): `AnchorSide(grow, side)`, `DropRecord(left, bottom, right, top, W, H, grow)`, `SnapNearest(rect, targets, radius, exclude)`, `SnapRect(rect, hit)`, `ApplyDropRecord(frame, rec)` and the read-only `DRAG_PLACE` (`SNAP_RADIUS` 24, `THROTTLE` 0.05, `GLOW` 3).

### One settings function, `spec.openSettings(button)` (Since `WidgetsDragHandle` 18)

Called with `"LeftButton"` by the gear and `"RightButton"` by every right-click (the strip's, each mark's and a docked test strip's), under pcall, a raise reaching `geterrorhandler()`. It wins over `settings` (a function), `onSettings` and `onRightClick`, so the gear and the right-click cannot open different pages. The host's closure names the page and the instance (feed, unit, container, pad).

### The X is optional on a HUD anchor (Since `WidgetsDragHandle` 18)

The code always built the X only for a host that passes `onClose`; what moves is the contract. Through 17 every host MUST pass one; from 18 a HUD anchor may omit it, because there lock is the close (ruling Q5, the standard's `standalone-windows` to follow in `STD-01`).

### The anchor dock, `dock = "anchor"` (Since `Widgets` 31, `WidgetsDragPlace` 1)

`TestStrip(parent, { dock = "anchor", handle = <strip> })` or `DockTestStrip(strip, { dock = "anchor", handle })`: the test strip stacks **beyond the handle on the same side**, `GAP` apart, as wide as the handle, never over the display; while the handle is hidden (locked) it takes the handle's slot; when the stack on that side would leave the screen the handle and the strip **flip together** (`handle:IsFlipped()`, `strip:IsFlipped()`). While the handle shows the strip takes the mouse and its right-click is the handle's (`openSettings` where passed); while it is hidden the strip takes none. An anchor strip wires no test-mode menu. On a handle with no place spec it sits directly above the handle.

### The free drop and the opt-in snap (Since `WidgetsDragPlace` 1)

With `place.onDrop(rec, hit)`, a drag stop records the moved frame's rect, clamped only to the screen, as `{ point, relPoint, x, y }` relative to UIParent (the point the grow origin), re-anchors the frame to exactly that record and calls `onDrop` before the host's `onDragStop`. With `place.snap = { targets, radius, exclude }` too, the nearest target side within the radius, **measured on the extent** (never on the anchor or the strip), is highlighted while the drag is on and the drop lands flush against it, `hit` passed on. Without `snap`, nothing moves a drop.

**What a consumer owes at its re-vendor:** nothing; nothing changes until a host opts in. A host suite pinning `WidgetsDragHandle 17` or `Widgets 30` re-pins. A host whose test loader lists Widgets files by name adds `WidgetsDragPlace.lua` only if it opts in. Adoption (per display) is the owner's phase: pass `place = { extent, grow }` and `openSettings`, dock the test strip with `dock = "anchor"`, and drop the host's own `SetPoint` / width code for the strip.

## What changed at version 30.4.7.17.3.8.8.7.3.2: a header mark's state, a badge, a crop and a shown flag (`LK-114`, LibKa0s#114)

Ka0sAddonsCommonTasks `docs/2026-11-30-LIBKA0S_ISSUES_112_125/` (`LK-114`); the owner's ruling of 2026-11-30: **a badge state on `HeaderButton`**, not adoption of host-built marks. `WidgetsHeader.lua` moves 2 -> **3**; every other file stays at its minor. Ka0s Character Ledger's block-header marks (dock, collapse, sort, filter, restore; dock all, collapse all) stayed host-built `NS.Chrome.HeaderMark`s beside a library settings mark because they carried three things a library mark did not, and because a library mark repainted itself at `icon.tint` on every skin switch, which would undo a badge. With all three on the mark, those marks can be `HeaderButtons` extras.

### The badge: `btn:SetBadge(on)`, `btn:GetBadge()`, an extra's `badge` (Since `WidgetsHeader` 3)

- **`btn:SetBadge(on)`**: `true` (or `""`) badges the mark in the owner's **`icon.tint`**, the mark's own rest color; a token name (`"sem.good"`, a host token) badges it in that token; `false` or nil takes the badge off. A badged mark draws a filled square, `HEADER.BADGE` (16) px on a mark (a word mark: its width less the slot's 2 px inset, `HEADER.BADGE` tall), an `ARTWORK` texture centered under the art and snapped to the pixel grid, made on first use and kept as `btn.badge`; the art refits to `HEADER.BADGE_ART` (10) and is drawn on the square in **`win.bg`** (a word mark's word too), so it stays readable. Under the pointer the square lights in **`text.link`** and the mark stays in `win.bg`; an unbadged mark lights itself in `text.link` as before.
- **It survives a skin switch.** The state lives on the mark (`btn.__badge`), and the repaint the strip runs after each of the owner's switches reads it: the square takes the new skin's token, the art the new skin's `win.bg` (recorded through the facade's `Mark`, so the switch's own replay draws it too). An unbadged mark stays at the new skin's `icon.tint`. A named token follows the switch the same way.
- **`btn:GetBadge()`** answers the badge's token, or nil.
- **An extra's `badge`** (and `HeaderButton`'s `spec.badge`): `true` or a token name builds the mark badged.
- **Without a registered skin owner** the badge paints in Ka0s Default's constants: the square `0.7, 0.7, 0.72` (its `icon.tint`), `1, 0.5, 0` under the pointer, the mark `0.06, 0.06, 0.08` (its `win.bg`).

### The crop: an extra's `texCoord`, `btn:SetArt(icon, texCoord)`, `btn:GetArt()` (Since `WidgetsHeader` 3)

- **`texCoord = { left, right, top, bottom }`**, each in 0..1 of the art's square: the art is drawn cropped to that ink box (`SetTexCoord`), its longer side `HEADER.ART` (12), or `HEADER.BADGE_ART` (10) while badged, and centered on the slot, so marks whose art leaves different margins read at one size and one vertical center. Left past right (or top past bottom) draws it flipped on that axis, at the same size: `{ 1, 0, 1, 0 }` is the art turned 180 degrees. A malformed value (not four numbers, one outside 0..1, an empty span) is ignored and the whole square drawn, as before. A word or glyph mark has no art to crop.
- **`btn:SetArt(icon, texCoord)`** swaps an art mark's art and crop together at run time, for a mark whose face follows its state (a collapse chevron between `caret-down` and `caret-right`, a sort mark per mode, a detach mark turned 180 degrees into the attach mark by a reversed crop). `icon` names the owner's art as `spec.icon` does (nil keeps the current art); `texCoord` is the new crop, nil or malformed for the whole square (the coordinates reset to `0, 1, 0, 1`). The art is refitted at once, to `BADGE_ART` while badged, and the crop is recorded so a later `SetBadge` fits the new aspect. Answers true once applied; false (nothing changed) for an art name the owner's copy cannot resolve, and on a word or glyph mark. Never set the mark's texture, coordinates or size by hand: the recorded crop would go stale.
- **`btn:GetArt()`** answers the art's name (`spec.icon` or the last `SetArt`), nil on a word or glyph mark.

### The shown flag: an extra's `shown`, `btn:SetShownState(on)`, `btn:GetShownState()`, `spec.onLayout`, `hb:Relayout()` (Since `WidgetsHeader` 3)

- **An extra's `shown = false`** builds it hidden; **`btn:SetShownState(on)`** shows (`true`) or hides (`false`) it, and **`btn:GetShownState()`** answers the flag (true unless set false).
- **A hidden extra takes no slot.** The marks inward of it close the gap: it has no `hb.offsets` entry and no `hb.right` entry, and is anchored where the next shown mark goes, so it keeps a point. `hb.order` still names every mark, the hidden ones too.
- **A change re-lays the strip**: every mark is anchored again (its old anchor cleared), and `hb.offsets` and `hb.right` are **refilled in place**, so a host that handed `hb.right` itself to the skin's `S.Header` sees the collapsed strip when the switch replays its recorded spec. A call that does not change the flag does not re-lay.
- **`spec.onLayout(hb)`**: called after each re-lay, under `pcall` (a raise reaches `geterrorhandler()`), for a host that copied `hb.right` into a longer list (Character Ledger's bands) and calls `S.Header` again.
- **`hb:Relayout()`** places the strip again from its shown marks and calls `onLayout`, for a host that changed a mark another way.
- On a lone `HeaderButton` (not on a strip) `SetShownState` only shows or hides it. The settings and close marks carry no shown flag.

### `HEADER` (Since `WidgetsHeader` 3)

`HEADER` gains `BADGE = 16` and `BADGE_ART = 10`, Character Ledger's measured square and its art. Read-only in effect, as the rest.

`tests/test_header_buttons_state.lua` (twelve cases: the square and the ink; survival across two switches, and an unbadged mark's; the pointer; a named token through a switch and an extra's `badge`; Ka0s Default's constants without a skin; a word mark's badge; the crop, its badged refit, a turned crop and five malformed ones; a hidden extra's slot, the re-lay, the in-place `right` and `onLayout`; `S.Header` replaying the collapsed strip on a switch; a raising `onLayout` and a lone mark's flag; the minor), red under `WidgetsHeader` 2.

**What a consumer owes at its re-vendor:** nothing. A host whose header marks are its own because of a badge, a crop or a shown state (Character Ledger's block-header marks, its standalone-windows *Title-bar controls* deviation) can declare them as `HeaderButtons` extras with `badge`, `texCoord` and `shown`, feature-detected on `MODULES.WidgetsHeader >= 3` while an older copy can still win LibStub (minor 2 ignores the three fields and draws every extra shown, whole and unbadged). A suite that pins `WidgetsHeader 2` re-pins it at 3.

## What changed at version 30.4.7.17.3.8.8.7.2.2: a selected row always stands off a plain row (`FB2-LK-02`)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/R2_SMOKE_FEEDBACK.md` (`FB2-LK-02`, decision D3), the owner on Loot History's character dropdown, 2026-11-24: "current character is not highlighted in gold. It uses the skin color. - in this specific case, make the current selected always be a different color than the other texts - e.g. gold in ka0s default". The rule was amended before the tag (`FB2-LK-04`, the owner's ruling of 2026-11-24): the first cut kept a skin's `menu.textSel` while it stood 20 CIEDE2000 off `menu.text`, so every addon on WoW Forever, which defaults to the WoW Forever skin, painted its selection in that skin's tan accent `#C9A07A`; the owner saw it on Loot History's Character dropdown, said the issue "has not been fixed", and of the gold: "leave it as gold".

- **The selection's contrast (Since `WidgetsDropdown` 4).** An owned menu's selected row paints Ka0s Default's gold, `1, 0.82, 0`, in **every** skin. Only where the gold itself stands under **20 CIEDE2000** (the library's hover floor, the lowest pair the owner accepted) off the skin's `menu.text` does the skin's own `menu.textSel` stand in, and where that is under the floor too, the gold. The pair is judged once per open, from the opener's live tokens, so a host owner's own `menu.text` or `menu.textSel` is held to the same rule. Lightness alone cannot judge it: Ka0s Default's gold stands at almost its gray's luminance and plainly apart by hue.
- **Which skins fall back to their own `menu.textSel`.** None of the nine shipped skins: the gold stands at least 20 off every one's `menu.text` (Azeroth 20.7, the nearest; Ember 26.5, Ka0s Default 29.5, WoW Forever 30.6, High Contrast 30.6, WoW Default 30.6, Obsidian 32.2, Glass 32.4, WoW Midnight 36.3). So every shipped skin's selection is the gold, and the fallback is for a host owner's own `menu.text` near it.
- **Unchanged:** the selected color still replaces a row's value color (`color`: class, quality), a preset row (`isActive`) lights in it exactly as a selected value row does, and a multi-select menu's selected rows take it too. An owner-less menu is Ka0s Default's gold on its gray, as before. A `title` row still draws the skin's raw `menu.textSel`: it is not a selection.
- **A ticked `W.ContextMenu` row paints selected (Since `WidgetsDropdown` 4).** A row with a tick column (`radio`, or `selected`) is selected while it is ticked: its label takes the selected color beside the tick, and an unticked row is plain. Through minor 3 the tick alone marked it, which WowAddonStandards v2.120.0 (skinning-§4, *A selected entry reads apart*: "a mark alone is not enough") rules out. Outfitter Reborn's radio menus are the visible case.
- **`W.SelectedColor(owner)` (Since `WidgetsDropdown` 4).** Answers `r, g, b`, the color the shared menu paints `owner`'s selected row in: the same rule, read at call time from the owner's live tokens, and Ka0s Default's gold for an unregistered or missing owner. A host that draws its own menu or picker list paints its selected row in it, never in the raw `menu.textSel` token, which in every skin but Ka0s Default is the accent the rule replaces (`FB2-LK-REV`).

`tests/test_widgets_menu_selected.lua` (nine cases: every shipped skin walked and the gold asserted, the fallback list pinned (empty), WoW Forever's gold with its title row on the raw accent, value colors, preset rows, multi-select, ticked context-menu rows, the payload's ΔE00 held to `tests/fixture_de00.lua`'s, and `W.SelectedColor` matching the shared menu in every skin). The amended rule's suite was red under the first cut in seven.

**What a consumer owes at its re-vendor:** nothing in code. A suite that pinned an owned menu's selected row at the skin's `menu.textSel` re-pins it at the gold; one that pins `WidgetsDropdown 3` re-pins it at 4. A host that builds its own menu or list selection paints its selected row in `W.SelectedColor(owner)` (WowAddonStandards v2.120.0, skinning-§4). Smoke: under WoW Forever (and any non-default skin), a dropdown's selected row is gold.

## What changed at version 30.3.7.17.3.8.8.7.2.2: a companion window carries no settings mark (`FB-LK-03`)

Ka0sAddonsCommonTasks `docs/2026-11-24-FEEDBACK_BATCH/` (`FB-LK-03`), the owner's 2026-11-24 T finding: "window title bars should all have a gear icon (on non companion windows)", and the standard's v2.119.0 rule (standalone-windows, *Settings is on every window but a companion*).

- **`HeaderButtons`' `spec.companion` (Since `WidgetsHeader` 2).** `true` marks a companion window: a popup, dialog, confirm or docked panel owned by one other frame. It draws no settings mark, needs no `settingsOptOut`, wins over `settings`, and the answer records `hb.companion = true` with `hb.optOut` nil. `settings = false` with a reason stays the waiver for a window that is not a companion. The order, offsets and `right` list hold the close and any extras.
- **The copy window is a companion (Since `WidgetsCopyWindow` 7).** It belongs to the export modal or console that opened it, so its title bar carries the close alone and `f.settingsButton` is nil. The descriptor's `onSettings` is accepted and read by nothing.

`tests/test_header_buttons.lua` (two new cases, two rewritten), red under 1 and 6.

**What a consumer owes at its re-vendor:** a host suite that clicked the copy window's settings mark drops that case. A host window that is a companion moves from `settings = false` + `settingsOptOut` (or from a gear with `hideOnSettings`) to `companion = true`.


## What changed at version 30.3.7.17.3.8.8.6.1.2: a strip's right-click opens what its gear opens (`SRC-LK-01`)

Ka0sAddonsCommonTasks `docs/2026-11-23-STRIP_RIGHT_CLICK/` (`SRC-LK-01`). The owner's words, 2026-11-23: "Right clicking on any unlock strip should open the relevant settings page - same way as clicking the gear icon. This seems to work for AuraMaster but not AbsorbTracker." `WidgetsDragHandle.lua` moves 16 -> **17**; every other file stays at its minor. No member is added or removed.

- **The default right-click (Since `WidgetsDragHandle` 17).** A strip that carries the settings mark (every strip but one built with `settings = false`) and no `onRightClick` answers a right-click, on the strip and on each of its marks (the `?`, the gear and the X), with the settings mark's own action: `settings` when it is a function, else `onSettings`, else `LibKa0s-Core-1.0`'s `OpenSettings(settingsOwner or owner)`, under pcall, a raise reaching `geterrorhandler()`. It is the same function the gear's left click runs, so the two cannot open different pages. Through 16 such a strip registered no click at all.
- **The host's `onRightClick` still wins.** A host that passes one gets it on the strip and on every mark, exactly as through 16; the gear's left click still runs the gear's action. A host whose right-click opened the same page as its gear may drop its `onRightClick`; one whose right-click opened another page (a parent page, a menu) keeps it only by the owner's ruling, since the standard's unlock-strip rule asks for the gear's page.
- **No gear, no click.** A strip built with `settings = false` and no `onRightClick` still registers no click on the strip, the `?` or the X (whose left click is its own), as through 16: a registered click nothing handles is swallowed.
- **A left click on the strip is the drag's**, never the settings'.

The strip resolves its right-click once, at build (`dhRightClick`), and the strip and its three marks share it.

`tests/test_widgets_draghandle_rightclick.lua` (nine cases), red under 16.

**What a consumer owes at its re-vendor:** nothing in code for a host whose gear is the page its strip's right-click should open (it now does). A host suite that pinned "no click registered" on a strip with a gear re-pins it: the strip and the `?` register `RightButtonUp`, the gear and the X `LeftButtonUp, RightButtonUp`. A host that passes an `onRightClick` opening something other than its gear's page reconciles it with the standard.

## What changed at version 30.3.7.16.3.8.8.6.1.2: the footer lays only its shown marks, a secret strip's tooltip opens above its nearest readable ancestor, the bars and menus follow the skin, and an owner-less widget in an owned window is reported (`SD-LK-94`, `SD-LK-99`, `SD-LK-97` Batches B and D, LibKa0s#94, LibKa0s#99, LibKa0s#97)

Ka0sAddonsCommonTasks `docs/2026-11-20-LIBKA0S_94_97_99_100/` (`SD-LK-94`, `SD-LK-99`, `SD-LK-97B`, `SD-LK-97D`). `Widgets.lua` moves 29 -> **30**, `WidgetsDragHandle.lua` 15 -> **16**, `WidgetsDragHandleTip.lua` 2 -> **3**, `WidgetsDropdown.lua` 2 -> **3**, `WidgetsLineChart.lua` 7 -> **8** and `WidgetsBar.lua` 1 -> **2**; every other file stays at its minor. One member is added, `OwnerWarnings` (Batch D, below); before it, no member, no `FOOTER`, `DRAG_HANDLE` or `BAR` figure, no spec key and no `opts` field changes; the footer gains one method, and a `W.BarStyle` gains one field (`glossFromSkin`) and changes one default (`borderFromSkin`).

### An owner-less widget in an owned window is reported, and a host's strip edge follows the skin (`SD-LK-97` Batch D, LibKa0s#97)

The audit's rows SD-LK-97.1 and SD-LK-97.5 (Ka0sAddonsCommonTasks `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/`). A widget reaches a skin only through the owner its host passes, so one built with none inside an owned window draws Ka0s Default under every skin, and nothing said so (Combat Trail's Insights charts, `SD-SK-CT.1`, are the live case).

- **`OwnerWarnings(owner, sink)`, new (Widgets 30).** `owner` a registered skin owner; `sink(message, widget, frame)` a host's debug line writer, or nil to stop. From then every library widget built with no registered owner (none, or a name no addon registered) under a frame that `owner`'s skin paints (the widget's parent or its nearest ancestor with a paint record for a registered owner, `Skin.painted`) is reported to that owner's sink, under pcall (a raise goes to the error handler, never into the constructor), **once per widget**. The message names the kind, the frame (`GetName`, or "an unnamed frame") and the owner to pass: `LibKa0s: a Dropdown was built with no skin owner inside AddonMain, which AddonName's skin paints; pass owner = "AddonName" so it follows the skin`. **Debug-gated**: with no sink registered by any host, no constructor walks anything; a host hands its debug log's writer, which writes only while its logging is on.
- **Which constructors.** `Dropdown` (WidgetsDropdown 3), `SearchBox`, `TestStrip`, `Footer` (Widgets 30), `Bar` (WidgetsBar 2), `DragHandle` (WidgetsDragHandle 16), `LineChart` (WidgetsLineChart 8), and a `LibKa0s-Charts-1.0` context (`Charts:New(content, host)`, Charts 3, through this major's internal `__checkOwner`, read at call time). `ReorderList`, `Autocomplete` and `CopyWindow` take their owner from a descriptor with no parent window to walk and are not checked.
- **The owner is not inferred.** A widget left owner-less on purpose (the Skin Tester's stock twins, the owner's U-20) would change its look at re-vendor; the check says which owner to pass, the host passes it.
- **A host's `spec.edge` follows the skin (97.5, WidgetsDragHandle 16).** An owned strip's repaint calls the host's edge painter again, `edge(handle, 1, r, g, b, a)` with the new `handle.edge`, under pcall, where 15 recolored only the library's own four strips and left a host's pixels at the first skin's color. A painter recolors what it drew; it must not add more. No consumer passes `spec.edge` today.

`tests/test_skin_follow_shells.lua`, red under Widgets 30 as Batch B left it, WidgetsDragHandle 15 and WidgetsLineChart 7. The shell and the strip stay under the 1000-line band (993 and 998): their header notes were condensed.

**What a consumer owes at its re-vendor:** nothing. A host that wants the check registers its sink once, at its skin setup: `W.OwnerWarnings(addonName, function(msg) NS.Debug(msg) end)`.

### The data bar and the menu follow the skin (`SD-LK-97` Batch B, WidgetsBar 2, WidgetsDropdown 3, LibKa0s#97)

The owner's ruling R-2 (2026-11-20; skinning-§6): under any skin every skinnable element takes the skin's value by default, and only an owner-sanctioned override keeps its own look. The audit is Ka0sAddonsCommonTasks `docs/2026-11-20-SKIN_DEFAULTS_AUDIT/` (rows SD-LK-97.2, 97.3, 97.4 and U-21).

- **The bar's border follows the skin (97.2, WidgetsBar 2).** `borderFromSkin` defaults **true**, where it defaulted false, so a host that passes nothing draws a skin's real `bar.borderStyle` and `bar.borderSize` (Azeroth, High Contrast, WoW Default, WoW Midnight) through the owner's `S.BarBorder`. Under a skin of None the style's own three still decide, and `borderShow = false` stays the no-border default. A host that resolves the border itself (Skill Master's `BarStyle`) passes `borderFromSkin = false`, as it already does. An owner-less bar is unchanged.
- **The bar's fill wears the skin's gloss (97.3, WidgetsBar 2).** Every data fill drawn on the skin's texture (the fill, the bonus and each segment) is handed to the owner's `S.BarGloss` (Skin `SkinPaintHud` 2, which takes a Texture), so under Glass (`bar.gloss = true`) it wears the one gloss look a StatusBar does: a region of the bar at the bottom of `OVERLAY`, anchored to the fill, under the bar's text and edges. It shows and hides with its fill on every layout (an empty fill, or a fill the segments replace, shines nowhere) and follows a skin switch with no host call. `style.glossFromSkin` (new, default **true**) is the host's opt-out; a style naming its own `texture` (a player's pick) draws no gloss, as `S.BarGloss(bar, false)` does for a StatusBar. An owner-less bar draws none (Ka0s Default has none).
- **A submenu row's arrow takes the opener's arrow color (97.4, WidgetsDropdown 3).** Through 2 the arrow was tinted gray once, when its row was built, so a skinned menu's arrow stayed gray under every skin and the pooled row carried whatever it was first given. Now every paint tints it from the menu palette: an owned open the opener's `icon.arrow`, desaturated first as a dropdown's arrow is (so the token's hue shows, not the art's), an owner-less open the gray `{ 0.7, 0.7, 0.72 }` on the art's own hue.
- **The menu measures no secret (U-21, WidgetsDropdown 3).** A label `issecretvalue` reports is not measured, and a measured width that answers a secret is not read; that row takes the floor (`W.ContextMenu`'s `opts.width`, or the dropdown's width), so no arithmetic in the width meets a secret and the menu opens. A plain label still grows the menu past the floor, as before (Ka0s Drop Watcher's Filters menu passes its button's width as the floor). Multi Meters' segment picker, whose stored session labels read secret under the Combat restriction, can open the skinned menu then, where it fell back to the client's.

`tests/test_skin_follow_bars.lua` (the bar cases) and `tests/test_widgets_menu_follow.lua` (the menu cases), red under WidgetsBar 1 and WidgetsDropdown 2.

**What a consumer owes at its re-vendor:** a `W.Bar` host that passes no `borderFromSkin` now draws a skin's real border (Range Master's indicator bar: its intended look under R-2); a host that resolves its own passes `false`. A host whose bar must not shine passes `glossFromSkin = false`. A suite that pinned a skinned bar's border hidden, or a submenu arrow's gray under an owner, re-pins. Multi Meters drops its in-combat fallback to the client's segment menu (`SD-SK-MM`).

### A strip whose rect reads secret (`SD-LK-99`, WidgetsDragHandleTip 3, LibKa0s#99)

The owner's ruling R-3 (2026-11-20). Through WidgetsDragHandleTip 2 the strip's tooltip, and its marks', was placed from the strip's own rect; when that rect read secret (an Aura Master container attached under a parent holding auras, in an instance) or not at all, the fallback was a relative point, `BOTTOM` on the strip's `TOP`, which the client refuses in a restricted tree, so the tooltip did not render.

- **Above the strip whenever the strip's rect reads.** Unchanged: centered above it, below only when the screen has no room above, by an absolute point on `UIParent`.
- **Otherwise above the nearest ancestor whose rect reads.** The placement walks `GetParent()` from the strip, up to but not including `UIParent` (whose rect is the screen), at most 32 frames, and attaches the tooltip above the first frame whose left, bottom, right and top all read as plain numbers (`issecretvalue` false), with the same above/below rule, through `LibKa0s-Tooltip-1.0`'s `PlaceAttached`. The point is still an absolute one on `UIParent`, computed from that ancestor's rect, so nothing is anchored into the restricted tree. A mark's tooltip walks from its strip, as it places by its strip.
- **Secret all the way up: no tooltip, and no error.** The tooltip is hidden and its points cleared; no relative point is written into the strip. An unplaced strip with no readable ancestor reads the same way. The relative point survives only in a copy with no Tooltip major loaded, as through 2.
- **No host override.** The walk is automatic; a host passes nothing.

`tests/test_tooltip_sites.lua` gains six cases (a readable strip above itself, not its parent; a secret strip above its readable parent, its mark too; a secret parent skipped for the grandparent; a readable ancestor at the screen's top taking the tooltip below it; secret all the way up, strip and mark, no tooltip and no point; an unreadable strip under UIParent, no tooltip) and the minor's own, the secrets the kit's (`testkit/secrets.lua`), red under 2. The minor 2 case that pinned the relative point on an unreadable strip is replaced by the last.

**What a consumer owes at its re-vendor:** nothing in code. Aura Master's known limitation ("A strip whose position reads secret shows no tooltip") and its smoke line DRAG-20 now read: the tooltip opens above the nearest container whose position reads. A suite that pinned the relative point on an unreadable strip re-pins no tooltip.

### The footer lays only its shown marks (`SD-LK-94`, Widgets 30, LibKa0s#94)

Through 29 the footer's layout chained **every** mark in `foot.marks` from the corner, shown or hidden: the right line anchored beside the last one and the left line ran up to the right line. A host that builds the most marks any of its tabs needs and hides the ones a tab does not bind kept an empty slot, and its status line was cut with "…" short of it (Ka0s Drop Watcher's main window, three marks, about 40 px early on the tabs that bind one).

- **A hidden mark takes no slot.** The layout walks `foot.marks` outermost first and advances the chain only past a mark that `IsShown()`; a hidden one is anchored where the next shown one goes, so it keeps a point and shows in its slot. The right line sits `PAD` clear of the last **shown** mark, or at the corner's inset (`PAD`, or `GRIP` with the grip) when none shows, and the left line runs up to it as before. `IsShown`, not `IsVisible`: a footer laid while its window is hidden lays the marks the host meant to show.
- **The footer re-lays itself.** Each mark's `OnShow` and `OnHide`, and the footer's own `OnShow`, re-lay it (`HookScript`, once per mark and once on the footer, at build), so a host that shows or hides a mark per tab calls nothing. The footer's show covers a mark hidden or shown while the window was hidden, which fires neither script in the client. A host's own scripts on a mark keep running: the hooks are post-hooks, and a host that later calls `SetScript("OnShow" | "OnHide", ...)` on a mark replaces the hook and calls `foot:Relayout()` itself.
- **`foot:Relayout()`** re-lays the footer on demand, for a host that wants it explicit. `SetGrip` still re-lays as it did.

`tests/test_widgets_footer.lua` gains seven cases (a hidden middle and outermost mark, every mark hidden with and without the grip, a mark's hide and show, the footer's show, one re-lay per hide, a host's hook kept), red under 29.

**What a consumer owes at its re-vendor:** nothing in code. A host that re-anchored the footer's lines itself to close the gap drops that workaround. A suite that pinned a hidden mark's slot re-pins it; a stub of the footer that answers a frame owes `Relayout` only where its host calls it.

## What changed at version 29.2.7.15.2.7.8.6.1.1: the drag strip's marks read like a window header, its tooltip opens above it, and the HUD dock reads no secret (`AF-LK-01`, `AF-LK-02`, LibKa0s#96, LibKa0s#95)

Ka0sAddonsCommonTasks `docs/2026-11-19-ADOPTION_FEEDBACK/` (`AF-LK-01`, `AF-LK-02`): the owner's feedback on the LibKa0s v1.105 adoption smoke, images 6-11, and the rulings "All three marks on every strip, as [?][settings][close]" and "Above the strip everywhere". `WidgetsDragHandle.lua` moves 14 -> **15**, `WidgetsDragHandleTip.lua` 1 -> **2** and `Widgets.lua` 28 -> **29**; every other file stays at its minor.

### The HUD dock reads no secret (`Widgets.lua` 29, LibKa0s#95)

`TestStrip`'s `opts.dock = "hud"` and `DockTestStrip` read the display's edges and level, the clear frame's edges, the strip's height and every effective scale through one guard, `num()`. Through 28 it asked only `type(v) == "number"`, which a secret number passes, so the flip test and the level did arithmetic on it and raised ("attempt to perform arithmetic on a secret number value"). An attached display's geometry can read secret out of combat, and the dock's hooks re-place the strip on every show, hide and resize of the display, so the error surfaced long after the strip was docked: the owner's 2026-11-19 report, Aura Master's test-mode exit as its preset picker closed. From 29 a value the client calls secret (`issecretvalue`) reads as no value: an unreadable edge is no flip, an unreadable height is the strip's own 18, an unreadable level sets no level, as a refused read already did at 28. `tests/test_widgets_teststrip_dock.lua` gains the case. No member changes.

### The marks (`AF-LK-01`, WidgetsDragHandle 15)


- **The order is `?`, settings, close, left to right** (image 6 showed settings, close, `?`). The close mark takes the corner, `RIGHT` at `-HELP_INSET`, where the `?` sat; the settings mark is anchored `RIGHT` to the X's `LEFT` at `-CLOSE_GAP`, else to the corner; the `?` to the settings mark's `LEFT`, else the X's, else the corner. That is `HeaderButtons`' order (extras, settings, close), with the `?` as the strip's one extra.
- **The marks sit closer** ("reduce the gap"). Each mark's frame is `HELP_HIT` = **14** px wide (18 through 14) and the strip's full `HEIGHT` (18) tall, around the same 8 px art, so two arts sit `2 * HELP_GUTTER` = **6** px of air apart where they sat 10, and the frames still abut. `HELP_INSET` moves 4 -> **6**, so the corner art keeps its 9 px from the strip's edge, a window header's `PAD + (SIZE - ART) / 2`. `HELP_GUTTER` is 3 (5), `RESERVE` is still **29**, and each mark past the `?` widens the reserve by 14 (18) on each side: a strip with all three keeps 57 each side, where minor 14 kept 65.
- **The tint is the window header's** (images 7-9). At rest every mark wears `icon.tint`; under the pointer the `?` and the settings mark light in **`text.link`** and the X in **`close.hot`**, at rest **`close.rest`**: `HeaderButtons`' paint and Core.MakeCloseButton's, from the same tokens of the strip's `owner` (owner tokens included), and for an owner-less strip Ka0s Default's (`0.7, 0.7, 0.72`; `1, 0.5, 0`; `1, 0.3, 0.3`). Through 14 every mark went `icon.hot` (white) under the pointer and the `?` stayed at rest without an `onRightClick`; from 15 the `?` lights on every strip, as a header mark does. The palette gains `closeTint` and `closeOver`; `over` reads `text.link` where it read `icon.hot`.
- **The settings mark is standard.** It is built unless the host passes `settings = false` (opt-in at 14), and opens `settings` when it is a function, else `onSettings`, else the owner's registered settings (`OpenSettings(settingsOwner or owner)`), as at 14. **The close mark still needs `onClose`**: only the host knows what closing its display means (hide or disable it, keeping its settings), so every host MUST pass one (WowAddonStandards' HUD header rule), and a strip without it shows no X rather than a mark that does nothing.
- **`ApplyLevel` re-levels the settings mark** with the other two (LibKa0s#96): minor 14 named the `?` and the X only, so a re-leveled parent could draw over the gear.

### The tooltip opens above the strip, always (`AF-LK-02`, WidgetsDragHandleTip 2)

The strip's own tooltip and its marks' attach centered **above the strip** through LibKa0s-Tooltip-1.0's `PlaceAttached`, below only when the screen has no room above, which is how every window header's mark tooltip opens (the owner's image 10, Drop Watcher). Through WidgetsDragHandleTip 1 a host's `tooltipPlace` (or a descriptor's `place`) was called after Show and kept its own point on a literal `true`, so Aura Master's, AbsorbTracker's, Consumable Master's and KickCD's strip tooltips opened beside the strip (image 11). **`tooltipPlace` and a descriptor's `place` are retired**: still accepted, so a host not yet updated does not error, never read and never called. Deprecated: a host drops them at its next touch (`AF-STRIP-*`). Aura Master's aura tooltips, which are not strip tooltips, are untouched.

No member, `DRAG_HANDLE` field name or handle method is added or removed; three `DRAG_HANDLE` values move (`HELP_HIT`, `HELP_INSET`, `HELP_GUTTER`), and two spec keys are retired (`tooltipPlace`, a descriptor's `place`).

**What a consumer owes at its re-vendor:** a host's strip `tooltipPlace` hook stops placing (its tooltip opens above the strip), and the host deletes it; a suite that pinned the hook being called, or the tooltip beside the strip, re-pins the attached placement. A strip that passed no `settings` field gains the settings mark and widens by `2 * (HELP_HIT + CLOSE_GAP)` = 28 px; a host passes `settings = false` only with a reason the standard accepts. Every strip passes `onClose` (`AF-STRIP-*`). A suite that pinned a strip's `Reserve()` through `RESERVE + n * (HELP_HIT + CLOSE_GAP)` stays right with the new `n`; one that pinned literals (47, 65, an 18 x 18 mark, a `-4` inset, the `?` at the corner, a white or `icon.hot` hover) re-pins them. Visible, smoke lines: every HUD strip reads `?`, gear, X with the X in the corner, the three marks visibly closer, gray at rest, the `?` and the gear lighting in the skin's link color and the X in its close red, exactly as a window header's marks; every strip's tooltip, and its marks', opens above the strip.


## What changed at version 28.2.7.14.1.7.8.6.1.1: the HUD dock's measurements are guarded (RangeMaster#17)

`Widgets.lua` moves 27 -> **28**; every other file stays at its minor. The client refuses `GetTop`, `GetBottom`, `GetHeight` and their kin on a region anchored to a nameplate, and refuses by **raising** ("Action[FrameMeasurement] failed because[Can't measure restricted regions]"), not by answering nil. The `dock = "hud"` placement (Since 27) measured its target, its `clear` frame and the strip itself to decide the flip and the clearance, from the `OnShow` and `OnSizeChanged` hooks it lays on the target, with no guard. A host that docked a strip on a display riding a nameplate (Ka0s Range Master's nameplate containers in Test mode) therefore raised from the host's frame on every show and resize, blamed on whichever addon's copy of the library had won.

**At 28 every read the dock makes goes through a guarded measure.** A read the client refuses answers nil, which the placement already read as "cannot say": the strip goes on the display's top edge, **unflipped** (`IsFlipped()` is false), and clears nothing it cannot measure. A display on a nameplate is never near the screen's top in practice, so the lost flip costs nothing. No member, option or field changes, and a display that can be measured is placed exactly as at 27.

**What a consumer owes at its re-vendor:** nothing. A host that hand-anchored a strip on a plate-anchored display to dodge the error (Range Master's, at its v0.1.0 build) may dock it like any other HUD strip.

## What changed at version 27.2.7.14.1.7.8.6.1.1: a data bar, `Bar` (`LK-80`, LibKa0s#80)

Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.8, research note R4 §3. `WidgetsBar.lua` is new (minor **1**, paired on the shell, loaded by `LibKa0s.xml` directly after `WidgetsHeader.lua`): Ka0s Skill Master's `modules/Bar.lua` (`NS.Bar`), promoted with its behavior kept and its host ties cut. Every other file stays at its minor. The reference is [The data bar](#the-data-bar) below.

**One consumer, by the owner's ruling (library-stack-§7, bar 1).** library-stack-§7 asks a one-consumer promotion to wait for a second consumer unless the owner rules it a suite-wide component, and asks the ruling to be recorded here. **Who:** the owner. **When:** 2026-11-16. **Where:** the session that opened Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, recorded in its `inputs/owner-rulings.md`, question Q1 ("#80 (bar widget) and #81 (launcher extra entries) have one consumer, Skill Master: **Build both now.** Record the one-consumer ruling in their API docs and in the CHANGELOG."). **The consumer:** Ka0s Skill Master, whose skill and stat rows, detached blocks, row tooltip, journal and broker tooltip draw through its `modules/Bar.lua`. It adopts `W.Bar` in that run's phase [3], after re-homing the edge and color helpers (`MakeEdges`, `PaintBorder`, `Color`, `WithClass`) its other frames share with `Bar.lua`. The ruling takes no deviation-register row.

**What changed from the host copy, and why:**

| Skill Master | Here | Why |
|---|---|---|
| `Bar.Create(parent, styleKey)` and `Bar.ResolveStyle(styleKey)`, reading `profile.bars` | `W.Bar(parent, { owner, style \| preset })` and `W.BarStyle(presetKey, overrides)` | the library never reads a profile: the host resolves its settings into a style |
| colors resolved once from owner tokens (`sm.barFill`, ...) and re-resolved on the host's own bus | token **names** (or literals) resolved at paint time against `owner`, repainted after each of the owner's skin changes | a skin switch follows with no host call |
| `tiers`, `tiered`, `{rank}`, `TIER_SHADE`, `TierShade` | `segments`, `segmented`, `{value}` (`{rank}` an alias), `BAR.SHADE`, `BarShade` | the profession words are Skill Master's |
| `WithClass`, `PlayerColor`, `Swatch`, `ShowMarkers`, `TooltipRowHeight` | not here | profile and class-color logic (options-ui-§16/§17) stays in the host |
| 1 UI unit edges (`MakeEdges`) | pixel-exact edges (the shell's `__pixelLine`) at `borderSize` physical pixels | the house edge (`SF2-L1`); a small visible change, a smoke line at adoption |
| `NS.Pool` | `LibKa0s-Pool-1.0` read at call time, its ordered contract inline without it | the Widgets shell keeps its no-dependency stance |

**What a consumer owes at its re-vendor:** a host whose tests load library files by name adds `WidgetsBar.lua` after `WidgetsHeader.lua` (PGFE, WhatGroup and the Skin Tester's hand-written loaders). Nothing else: no host calls it at the tag.

## What changed at version 27.2.7.14.1.7.8.6.1: one strip of header marks, `HeaderButtons` (`LK-86`, LibKa0s#86)

Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/`, design §3.7, research notes R4 §1 and R9 C2, C8 and M10; the owner's ruling Q3 (2026-11-16): **left to right, extras · settings · close**, settings opening the owning addon's settings, found through its launcher. `WidgetsHeader.lua` is new (minor **1**, paired on the shell, loaded by `LibKa0s.xml` directly after `WidgetsCopyWindow.lua`); `WidgetsCopyWindow.lua` moves 5 -> **6**; `WidgetsDragHandle.lua` stays at **14** (this release's bump). The shell stays at 27.

### `HeaderButtons(bar, spec)`, `HeaderButton(parent, spec)`, `HEADER`, `HEADER_STRINGS` (Since `WidgetsHeader` 1)

- **`HeaderButtons(bar, spec)`** builds a window's header marks on `bar`, right-aligned from its corner (`spec.point`, default `RIGHT`, at `spec.y`, default 0), `PAD` (6) in and `GAP` (6) apart, left to right `spec.extras` in their order, then settings, then close. It answers `hb = { close, settings, extras = { [key] = btn }, order = { keys, left to right }, offsets = { [key] = x }, right = { { frame, x }, ... }, optOut }` (`right` outermost first, which is what `S.Header`'s `right` takes, so an owned window's header places the same marks at the same offsets), and sets `(spec.frame or bar).headerButtons = hb`.
  - `owner` (string): the addon's folder: the Media icon folder, the skin owner when it registered one, and the settings key.
  - `close` (function or `false`): the close mark's click, by default hiding `spec.frame` (else the bar's parent); `false` builds none. `makeClose(parent, onClick, owner)` replaces Core's `MakeCloseButton`, called with three arguments as standalone-windows asks; `closeButton` adopts a close the window already has. Whichever it is carries a tooltip (`SR-L2`): `spec.closeTip`, else `spec.L`'s `CLOSE_TIP`, else LibKa0s-Tooltip-1.0's `CloseTip(owner)`, "Close" (Core's own close already shows that).
  - `settings` (nil, `true`, a function or `false`): nil or `true` opens the owner's registered opener (LibKa0s-Core-1.0 minor 18's `OpenSettings(owner)`, which the launcher fills); a function replaces it; **`false` opts out and needs `settingsOptOut`, the reason, or it raises** at the caller. `hideOnSettings` (a frame) is hidden first, for a window that would cover the settings panel. `settingsTip` replaces the tooltip.
  - `companion` (**Since `WidgetsHeader` 2**): `true` for a companion window (a popup, dialog, confirm or docked panel owned by one other frame). No settings mark, no `settingsOptOut`, and it wins over `settings`; the answer carries `companion = true` and `optOut` nil.
  - `extras`: `{ { key, icon, label, width, glyph, tip, onClick }, ... }`, left to right; **Since `WidgetsHeader` 3** also `badge`, `texCoord` and `shown` (*What changed at version 30.4.7.17.3.8.8.7.3.2*), and `spec.onLayout(hb)`. **Since `WidgetsHeader` 4** every mark also carries `SetTint(token)` and `GetTint()` (*What changed at version 31.4.7.18.3.8.8.7.4.2.2*).
  - `minimize` (**Since `WidgetsHeader` 5**): `{ fold, get, onClick, shown, tip, expandTip }`, the stock two-state minimize mark inward of settings, answered as `hb.minimize` (*What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*).
  - Every mark shows its tooltip: the first cut's `tips = false` (the debug console's, R9 C2) is **retired**, accepted and not read, by smoke round 1's ruling 3 (`SR-L2`).
  - `pad`, `gap`, `place = false` (record the offsets, anchor nothing), `L` (a locale override keyed to `HEADER_STRINGS`, and `CLOSE_TIP`).
- **`HeaderButton(parent, spec)`**, the one mark factory: an 18 px (`HEADER.SIZE`) Button with `spec.icon`'s art at 12 px (`HEADER.ART`), out of the owner's copy through `LibKa0s-Media-1.0`; without the art, `spec.label` as a word `spec.width` wide, else `spec.glyph`. One paint path: a registered skin owner's mark through its facade's `Mark` (`icon.tint` at rest, `text.link` under the pointer since `SR-L3` below, recorded, so a switch repaints it; a word's color read from the same tokens and painted again after each switch), every other mark in Ka0s Default's two colors (0.7, 0.7, 0.72 and the orange 1, 0.5, 0). `spec.tip`, kept as `btn.__tip` and read on each hover, is shown in the game tooltip in the owner's `gtip.title`, owned at `ANCHOR_NONE` and placed by the chrome rule, attached and centered **above the mark** (below only when the screen has no room above; `SR-L1`, smoke round 1), through `LibKa0s-Tooltip-1.0`'s `PlaceAttached` (without it, the same by a relative point).
- **`HEADER`** `{ SIZE = 18, ART = 12, PAD = 6, GAP = 6 }` and **`HEADER_STRINGS`** `{ SETTINGS_TIP = "Open settings", SETTINGS_GLYPH = "*" }`. Read-only in effect.
- **The `help` icon is not used** by any library window: twelve addons do not declare it, and a pruned icon draws blank (R9 M10). The settings mark draws `settings`, which every rostered addon declares; it joins `docs/releasing.md`'s *Library-drawn icons*.

### The library's windows on it

| Window | Marks, left to right | Settings |
|---|---|---|
| Debug console (`LibKa0s-DebugLog-1.0`, DebugLogWindow 5) | Copy, Clear, settings, close, each with a tooltip (`SR-L2`; the toggle and the Diagnostics link too) | the descriptor's `onSettings`, else the registry by `addonName` |
| Copy window (`CopyWindow`, minor 7) | close (a companion, **since CopyWindow 7**; settings, close through 6) | none: `onSettings` is accepted unread |
| Perf panel (PerfPanel 14) | settings, close | `onSettings`, else the registry by `addonName` else `name` |
| Sim panel (SimPanelRender 4) | settings, close (settings alone under `d.close == false`) | the registry by the Sim descriptor's `name`, the host's folder |
| Skin picker (OptionsSkinPicker 12) | settings, close: **the gear moves from the dropdown row into the header** | the gear's own click: save the pending pick, then `spec.onSettings` or the page at `spec.page`, then close |
| Icon browser (IconBrowserWindow 2) | close | **opted out**: opened from a settings row, the panel is already beneath it |
| Drag handle, a HUD strip (`DragHandle`, minor 14) | settings (opt-in), close, help, each with a tooltip (the library's words without the host's, `SR-L2`) | **`spec.settings = true`** (or a function) builds it, left of the X; `onSettings`, else the registry by `settingsOwner` or `owner` |

### `CopyWindow` (minor 6)

The title bar's marks are `HeaderButtons`' (settings beside the close), and the descriptor gains an optional **`onSettings`**. The settings click hides the window first. An owned window's `S.Header` places both marks.

### `DragHandle`'s settings mark (minor 14, opt-in)

`spec.settings` (true, or a function) builds a settings mark, the close mark's twin in frame, art size, tint, drag scripts and right-click pass-through, anchored left of the X, else of the "?", else the corner, and each side of the label keeps its frame clear (the reserve grows by `HELP_HIT + CLOSE_GAP`, as for the X). A left click calls the function, else `spec.onSettings`, else LibKa0s-Core-1.0's `OpenSettings(spec.settingsOwner or spec.owner)`. `spec.settingsIcon` is its art (else an owned strip's Ka0s `settings` icon, else the client's options button) and `spec.settingsTooltip` its tooltip (else `spec.tooltip`). **Opt-in for this run** (R4 Q4): a third mark on every HUD strip would widen it at re-vendor, so the adoption phase turns it on per addon. Without `spec.settings` the strip is exactly minor 13's in this respect.

### Every title-bar control carries a tooltip (`SR-L2`, smoke round 1, ruling 3)

Still WidgetsHeader **1**, DragHandle **14** and WidgetsDragHandleTip **1**. Every library window's title-bar control shows a tooltip on hover, above it (`SR-L1`), in the owner's `gtip.title`, and hides it on leave; the windows' controls, audited, are the table above plus a toast's close (Core's). On `HeaderButtons`, every mark shows its `tip` and every close its close tooltip (above). On a HUD strip, a mark whose host wrote no descriptor for it nor for the strip now shows the library's words, **`DRAG_HANDLE_STRINGS`** (new) `{ HELP_TIP = "Drag to move", SETTINGS_TIP = "Open settings" }`, and on the X LibKa0s-Tooltip-1.0's `CloseTip(owner)`; a new **`spec.L`** overrides `HELP_TIP`, `CLOSE_TIP` and `SETTINGS_TIP` (rawget). A host's `helpTooltip`, `closeTooltip`, `settingsTooltip` and `tooltip` win as before, and a strip with no descriptor still shows nothing on the strip itself. `tests/fixture_title_tips.lua` is the acceptance check each window's suite runs.

### Title-bar control colors (`SR-L3`, smoke round 1, ruling 4)

Still WidgetsHeader **1** (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/SR1_SMOKE_ROUND1.md`, ruling 4). Every title-bar control rests in `icon.tint` and, under the pointer, lights in **`text.link`**, where the first cut lit `icon.hot`: the owner found that brightening barely perceptible, and asked for the hover to stay and take a skin color, the one the debug console's Diagnostics link wore. With no owner the hover is Ka0s Default's `text.link`, orange (1, 0.5, 0), where it was white. The close mark is Core's (`MakeCloseButton`), the host's or the window's own, and keeps its own pair: at rest `close.rest`, which is every skin's `icon.tint` from SkinDefsOthers 10's `SR-L3` (the Skin document), and `close.hot`, red, under the pointer. `tests/test_tool_windows_skin.lua` pins all of them, rest, hover and rest again, in all nine skins and with no owner, on the debug console, whose bar carries every kind. A HUD drag strip's marks are not title-bar controls of a window and keep `icon.tint` / `icon.hot`, as the footer's marks do.

**What a consumer owes at its re-vendor:** a suite that pinned a header mark's hover at `icon.hot` (or Ka0s Default's white) re-pins it at `text.link`. Visible at re-vendor, a smoke line: every library window's header marks light in the skin's link color under the pointer.

### Footer buttons (`SR2-L3`, smoke round 2, the owner's answer 3)

No Widgets minor moves (Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/SR2_SMOKE_ROUND2.md`, answer 3: footer buttons follow ruling 4). The boxed text buttons along the bottom of a library window are not `Footer` marks: the skin picker's Apply and Apply to all are `S.Button`, the icon browser's Choose and Cancel are AceGUI Buttons painted by SkinAce, and the sim panel's footer is its own (the Sim document). Each keeps its hover glow, and its label lights in a color at least 20 ΔE00 off its rest in every skin, legible on its fill (the Skin document, `tests/test_footer_button_hover.lua`), out of the skin's tokens, so nothing here changes. A primary button (the skin picker's Apply) hovers by its fill instead since `SR2-L5`: its label stays `btnPrimary.text` and its box repaints in `btnPrimary.hoverBg`, at least 20 ΔE00 off `btnPrimary.bg` in every skin with the label still legible on it (SkinPaintControls minor 18, the Skin document). `Footer`'s own marks are icon marks, as a HUD strip's are, and keep `icon.tint` / `icon.hot`.

**What a consumer owes at its re-vendor:** nothing in code. A suite that pinned Azeroth's `btn.hover` white, WoW Midnight's `btnPrimary.hover` white, or the sim panel's button hover at `text.accent` re-pins it. A suite that pinned a primary's hovered label at `btnPrimary.hover` reads `btnPrimary.text`, and its fill at `btnPrimary.hoverBg` (`SR2-L5`). Visible, a smoke line: a footer button's label turns clearly another color on hover, and a primary button's fill does, in every skin.

### What a consumer owes at 27.2.7.14.1.7.8.6.1

- A host whose tests load library files by name adds `WidgetsHeader.lua` after `WidgetsCopyWindow.lua` (PGFE, WhatGroup and the Skin Tester's hand-written loaders).
- A suite that pinned a library window's title-bar frames, the console's `titleBarOffsets` (Clear and Copy move 24 px inward for the settings mark) or the skin picker's gear on its dropdown row re-pins it.
- The library windows' settings marks work from the re-vendor alone where the host's launcher `name` is its windows' `addonName` (R9 C8; checked at each re-vendor).
- `W.HeaderButtons` for an addon's own windows is adoption (LibKa0s#86's open adoption), not re-vendor.
- A suite that pinned that a library close, a console control or a descriptor-less strip mark shows no tooltip re-pins it (`SR-L2`).

## What changed at version 27.2.7.14.1.7.8.5: the library's tooltips go through the placers (`LK-92B`, LibKa0s#92)

WowAddonStandards v2.112.0 (standalone-windows, *Tooltip placement*; anti-pattern #119): "a window the library draws is the library's to move, in that same release". Each tooltip below is now owned at `ANCHOR_NONE`, filled, shown, and then placed by `LibKa0s-Tooltip-1.0` (read at call time; [its document](../Tooltip/version-1-docs.md)). Where the geometry cannot be read, or the Tooltip major is absent, it is attached above its element by a relative point instead (`BOTTOM` on its `TOP`, 0, 2), never at the cursor. No member and no field is added or removed.

**Amended before the tag, smoke round 1 (`SR-L1`, ruling 2 of Ka0sAddonsCommonTasks `docs/2026-11-16-LIBKA0S_ISSUES_75_PLUS/SR1_SMOKE_ROUND1.md`):** every attached tooltip, a strip's, a header mark's and every fallback's, opens **above** its element, centered, `TIP_GAP` off it, and flips below only when the screen has no room above. Below, it opened where the pointer hangs. `PlaceAttached`'s `zone` argument is retired ([the Tooltip document](../Tooltip/version-1-docs.md)); still the same minors.

| Site | File (minor) | Was | Now |
|---|---|---|---|
| A dropdown or context-menu entry's string `tooltip` | `WidgetsDropdown.lua` **2** | `SetOwner(row, "ANCHOR_RIGHT")`, over the menu | the body rule beside the entry's **menu level** (`row.__menu`, the group), top level with the entry |
| An entry's host renderer `tooltip = fn(row, opt)` | `WidgetsDropdown.lua` **2** | the renderer's own anchor | the renderer draws as before; a tooltip it **showed, owned by the row** (`IsOwned(row)`), is then placed beside the menu. A renderer that shows nothing is not touched. |
| `ReorderList`'s `handleTooltip` | `WidgetsReorder.lua` **7** | `SetOwner(handle, "ANCHOR_RIGHT")` | beside the window the list sits in (`GroupOf(handle)`; on a Settings page that is the Settings frame, harmless and out of the standard's scope) |
| `DragHandle`'s strip, help mark and close mark | `WidgetsDragHandleTip.lua` **1** (`WidgetsDragHandle.lua` **14**) | the hovered frame at `tooltipAnchor` (`ANCHOR_TOP`), or `UIParent` at `ANCHOR_CURSOR` for `tooltipOwner = "cursor"` | owned by `UIParent` at `ANCHOR_NONE` (restricted-tree safe) and attached, centered, **above the strip** (`PlaceAttached(tip, strip)`; below only without room above, `SR-L1`); a mark places by its strip |

**Retired fields (accepted, no longer read; the frozen -1.0 major removes nothing):** `DragHandle`'s `tooltipOwner` and `tooltipAnchor`, and a tooltip descriptor's `owner` and `anchor`. **`tooltipPlace` and a descriptor's `place` keep working** (minor 4): called after Show under pcall, and a literal `true` keeps the host's point. A raise or any other answer now falls back to the attached placement, where it fell back to the cursor owner with the lines redrawn; the lines are drawn once.

**What a consumer owes at its re-vendor (visible, smoke lines):** library dropdown entries everywhere open beside the menu; a drag strip with no `tooltipPlace` hook (Ka0s Consumable Master's mark, any host's owner-less strip) opens above the strip (below only at the screen's top), never at the cursor; a strip whose hook answers `true` (AbsorbTracker, KickCD, Consumable Master, AuraMaster) is unchanged until its adoption. A suite that pinned `ANCHOR_RIGHT`, `ANCHOR_TOP` or `ANCHOR_CURSOR` on these tooltips re-pins `ANCHOR_NONE` and the placement. A host whose tests load library files by name adds `Tooltip.lua` after `CorePixel.lua` and `WidgetsDragHandleTip.lua` after `WidgetsDragHandle.lua`.

## What changed at version 27.1.6.14.1.7.8.5: the drag handle's tooltip half peels out (`LK-92B`)

An earlier step of this release, unreleased: `WidgetsDragHandle.lua` minor 14 and the new `WidgetsDragHandleTip.lua` minor 1, the half moved unchanged (below).

**`WidgetsDragHandle.lua` moves to minor 14 and a new file, `WidgetsDragHandleTip.lua`, joins the major at minor 1**, loaded by `LibKa0s.xml` directly after it and paired on the shell's minor (`__dragTipMinor`, `__dragTipShellMinor`). The drag handle stood at 1022 lines against the 1100 trigger `CLAUDE.md`'s band census set, with the seam "its tooltip half", and LibKa0s#92 rewrites exactly that half. The descriptor's bands, the owner a tooltip is shown by and the `tooltipPlace` hook move there **unchanged**; `WidgetsDragHandle.lua` reads them through the internal `lib.__dragTipKit` (`show(handle, frame, spec, t, defaultPal)`, `hide()`) at hover time. No member, field or behavior moves: `lib.DragHandle`'s descriptor (below) is the same.

**What a consumer owes at its re-vendor:** a host whose tests load library files by name adds `WidgetsDragHandleTip.lua` directly after `WidgetsDragHandle.lua` (Ka0s Premade Groups Filter Extension, Wago, Ka0s Skin Tester), or its strips show no tooltip in those suites.

## What changed at version 27.1.6.13.7.8.5: the footer and the strip's docking (window chrome)

**`Widgets.lua` moves to minor 27**, for the owner's window-chrome rulings of 2026-11-15 (Drop Watcher `docs/superpowers/specs/2026-11-15-rolls-panel-round2-and-window-chrome-design.md`, part B; WowAddonStandards v2.110.0, standalone-windows' *Window chrome geometry* and *The footer*, preview-mode's *Where the strip sits*). No other file moves. Two additions, and an undocked strip is minor 26's, call for call.

### `Footer(parent, opts)` and `lib.FOOTER` (Since 27)

A window's footer in the look Ka0s Combat Trail's HUD and race windows drew: **no fill**, a hairline along its top, a left and an optional right line, an optional slot of catalog marks on the right, and the resize grip's corner.

| `opts` field | Meaning | With no value |
|---|---|---|
| `left` | The status line, the host's **localized** string. Later changes through `foot:SetLeft(text)`. Anything that is not a string counts as none. | `""` |
| `right` | The optional right line, the same rules (`foot:SetRight(text)`). | `""` |
| `marks` | An array of mark specs, outermost (rightmost) first: `{ icon, onClick(btn, mouseButton), onEnter(btn), onLeave(btn) }`. `icon` is a resolved texture path or a fileID, **host-passed** and declared on the host's `LibKa0s icons:` line, as the strip's `info` is; each is a `Button` `FOOTER.MARK` square with its art `FOOTER.MARK_ART`, `FOOTER.MARK_GAP` apart. A spec that is not a table is skipped. The tooltip is the host's (`onEnter`). | No slot. |
| `grip` | `true`: the window resizes from the footer's corner, so the right side starts `FOOTER.GRIP` in from the edge, clear of the grip. `foot:SetGrip(on)` moves it either way (a host that hides a locked grip). | The right side starts `FOOTER.PAD` in. |
| `resize` | A `Core.MakeResizable` opts table: the footer calls `MakeResizable(parent, copy)` with `gripParent` defaulting to the footer and `owner` to `opts.owner`, so the grip is built on the footer, anchored in its bottom-right corner (the window's) and leveled over it, while sizing, bounds, the user-placed flag and `parent.resizeGrip` stay on the window. Implies `grip`. The host's table is not written. The grip is `foot.grip`. | No grip is built. |
| `inset` | How far in from each side the hairline starts and ends, to meet the window's edge. | `1` |
| `pixelStopAt` | **Since 32.** A frame (the host's window): registered with `Core.PixelStop`, and the hairline's pixel watch ends there, inclusive, so nothing above it gains a `SetScale` hook; the footer's show re-sizes the hairline. Under a Core without `PixelStop` the hairline is one UI unit and unwatched. | The watch walks every ancestor, as before. |
| `owner` | A registered skin owner: the hairline takes its `divider`, both lines its `text.muted` (`S.Text(fs, "muted")`, so *Ignore fonts* reaches them), and the marks `icon.tint` at rest and `icon.hot` under the pointer (`S.Mark`), each recorded, so a skin switch repaints them. A window's footer: the settings-panel half of *Ignore* does not apply, and there is no `panel` option. | Ka0s Default's values: the hairline 0.24, 0.24, 0.27 at 0.85 (`Core.SKIN.divider`), the lines 0.7, 0.7, 0.72, the marks 0.7, 0.7, 0.72 at rest and white under the pointer. |

What it builds: a bare `Frame` parented to `parent`, **born shown**, `FOOTER.HEIGHT` tall, anchored BOTTOMLEFT and BOTTOMRIGHT to the window's bottom edge, with no backdrop and no fill (the window's own background shows through). `foot.line` (`ARTWORK` texture, TOPLEFT `inset`, 0 and TOPRIGHT `-inset`, 0, one **physical** pixel high at any UI scale through the shell's pixel line, re-sized on a scale change), `foot.left` (`OVERLAY`, LEFT at `PAD`, its RIGHT at the right line's LEFT `-PAD`, so it truncates), `foot.right` (`OVERLAY`, RIGHT clear of the marks by `PAD`, or at the corner's inset with none), both from `GameFontHighlightSmall`, one line each (word wrap off), `foot.marks` (the Buttons, each with `.icon`), `foot.grip`, and the methods `SetLeft`, `SetRight` and `SetGrip` (and `Relayout`, **Since 30**). From 30 only the shown marks take a slot, and a mark's show or hide re-lays the footer (*What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*).

| `lib.FOOTER` field | Value | Meaning |
|---|---|---|
| `HEIGHT` | **24** | The footer's height under every skin (skinning-§4's *Geometry is skin-invariant*). A host's body ends this far above the window's bottom edge, plus its own gap, while the footer shows, and gets it back while it is hidden. |
| `PAD` | 8 | The side padding of both lines, and the gap between the right line and the marks. |
| `GRIP` | 22 | The right inset that clears `Core.MakeResizable`'s grip (16 px, 1 px in from the corner) with a gap, the figure the debug console's line counter clears it by. |
| `MARK`, `MARK_ART`, `MARK_GAP` | 16, 12, 4 | A mark's slot, its art and the pitch between two. |

The constructor reads file-locals, so writing these fields moves no footer.

**What the host owns**: every string, each mark's art, action and tooltip, and when the footer shows. A host that lets the player hide the footer hides the frame and gives `FOOTER.HEIGHT` back to its body. A host that hides its footer and keeps the window resizable passes its own `gripParent` in `opts.resize`, because a grip built on a hidden footer hides with it.

### The strip's docking: `opts.dock` and `DockTestStrip(strip, spec)` (Since 27)

The strip can place itself, where the standard now says it sits. `TestStrip(parent, opts)` takes the dock fields in its `opts` and calls `DockTestStrip(strip, opts)` after building; a host can also dock (or re-dock) a strip it built with `DockTestStrip(strip, spec)`. A docked strip is **still born hidden**, and the host still shows and hides it; the dock anchors it and nothing more.

| `spec` field | Meaning |
|---|---|
| `dock = "title"` | In a window, **directly under its title bar**, full width: TOPLEFT at `titleBar`'s BOTTOMLEFT (`inset`, 0) and TOPRIGHT at its BOTTOMRIGHT (`-inset`, 0), above tabs, a filter bar and the body. Needs `titleBar`. |
| `titleBar` | The window's title bar (or header band) frame. |
| `window` | Optional: the window. While the title bar is hidden (a headerless layout that still draws its body) the strip sits on the window's top edge, `inset` in on three sides, and goes back under the title bar when it shows. |
| `inset` | Optional, default 0: pulls both sides in (and the top, on the window's edge). |
| `onOffset` | Optional `function(offset, strip)`: told the body offset on each show and hide of the strip, so the host relays its body without anchoring the strip. |
| `dock = "hud"` | On a HUD display's **top edge, outside it**, where a header would sit, spanning its width (BOTTOMLEFT at `target`'s TOPLEFT, BOTTOMRIGHT at its TOPRIGHT, `gap` up); **flipped under its bottom edge** (TOPLEFT at BOTTOMLEFT, `gap` down) while the strip on top would reach past the screen's top, read in screen pixels through each frame's effective scale. Edges that cannot be read (an unanchored display) keep it on top. The strip's mouse is turned off and its right-click menu is not wired (or is unwired, when a strip built with `onEnd` or `sim` is docked later), it takes the display's strata, and its level is the display's plus 5, the display's chrome band (frame-layering-§2). Needs `target`. |
| `target` | The HUD display. |
| `gap` | Optional, default 0: the space between the display's edge and the strip. |
| `clear` | Optional: a frame the strip must not overlap, the display's drag handle. While it shows, the strip stacks beyond its outer edge on the side it docks to, and comes back to the edge when it hides. |
| `dock = "anchor"` | **Since 31.** Beyond `handle` on the handle's side, `DRAG_HANDLE.GAP` apart, as wide as the handle (from `WidgetsDragPlace` 3: the handle's width read, else the width `ApplyWidth` gave it, else `place.width`, else the extent's); in the handle's slot while it is hidden; flipped with it when the stack would leave the screen; the display's strata and its level plus 5; the mouse only while the handle shows (the handle's own show and hide turn it on and off, with or without a place spec), the right-click the handle's. Placed by `WidgetsDragPlace.lua` through the handle's place spec (*The unlock anchor*); on a handle with none, directly above it. No test-mode menu. Needs `handle`. |
| `handle` | **Since 31.** The display's `DragHandle`. |

Methods a docked strip gains: **`strip:Place()`** anchors it again now (call it after the host **moves** a display, which fires no script); **`strip:BodyOffset()`** answers the strip's height while a title-docked strip shows and `0` otherwise (always `0` on a HUD), what the host moves everything below the title bar down by; **`strip:IsFlipped()`** answers whether a HUD strip sits under its display.

The strip places itself again when it shows, and when the title bar, the window, the display or the clear frame shows, hides or changes size (`HookScript`, once per frame per strip). Docking again replaces the dock. A spec that names no usable dock (no `titleBar`, no `target`, another word) changes nothing and answers `nil`; otherwise `DockTestStrip` answers the strip.

`TEST_STRIP.HEIGHT` is unchanged at 18 and still has no `RESERVE`: the body offset is the strip's own height, through `BodyOffset`.

### What a consumer owes at 27.1.6.13.7.8.5

- **Nothing breaks.** An undocked strip is minor 26's: unanchored, hidden, with no methods.
- **To adopt** (the standard's MUST from the re-vendor of `LibKa0s v1.103.0`): pass `dock = "title"` and the title bar to every window's strip, move the body by `strip:BodyOffset()` (or in `onOffset`) instead of the old filter-bar placement, and drop the header's mode word while the strip shows; pass `dock = "hud"` and the display to every HUD strip, with `clear` = its drag handle, and call `strip:Place()` after a move; build every footer with `Footer` and read `FOOTER.HEIGHT`, passing `resize` (or `grip` with the host's own `MakeResizable(..., { gripParent = foot })`).
- **A stub of the major** gains `Footer`, `FOOTER` and `DockTestStrip` (`members-27.1.6.13.7.8.5.json`). A host's TestStrip stub that answers a frame owes `Place`, `BodyOffset` and `IsFlipped` only where its host calls them on a docked strip.

## What changed at version 26.1.6.13.7.8.5: the dropdown peel (FU-L2)

A pure move, for the owner's ruling on the band files (FU-L2 of Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/`); no public member, option or behavior changes, so the member manifest lists the same names.

**`WidgetsDropdown.lua` minor 1** (new, loaded after `Widgets.lua`) carries the dropdown and the one popup menu every instance of it drops out of `Widgets.lua`, which moves to **minor 26**: `lib.Dropdown`, `lib.ContextMenu`, `lib.CloseMenu`, the cascading levels and their rows, `lib.__rowTip` and `lib.__rowTipOff`, unchanged. It is paired on the shell's minor (`__dropdownMinor`, `__dropdownShellMinor`), with the shell's attach floor (`NEEDS_CORE = 1`). The shell keeps the search box, the mode strip and `lib.IconText`, and hands the file the locals the two share as `lib.__dropdownKit` (the house flat skin, its edge art, the panel opts and the token reader). The mode strip's right-click reads `lib.ContextMenu` at call time. A payload without the file has no dropdown and no shared menu; copy the whole folder.

## What changed at version 26.1.6.13.7.8.5: the line chart's lines in physical pixels (FU-L1)

**`WidgetsLineChart.lua` moves to minor 7** (Ka0sAddonsCommonTasks `docs/2026-11-06-FOLLOWUPS_V1_91/00_PLAN.md`, section 1, the one item v1.90.0's pixel work left open). No member, option or data field is added, removed or renamed.

- **Every `Line` the chart draws has its thickness in PHYSICAL pixels**, at any UI scale: the x axis, each y grid rule, each marker (dashed and solid) and the hover crosshair are one physical pixel, and a series is `series[i].thickness` physical pixels, `1.5` by default. Each called `Line:SetThickness(1)` (`1.5` for a series), which is UI **units**: at the owner's UI scale a one-unit line drew 1 or 2 px. A host's `series[i].thickness` is read as physical pixels too, so a host that passed `3` gets 3 px at every scale.
- **A pixel-scale change re-sizes them with no render.** The chart records itself weakly and watches its own scale through Core minor 16's pixel watch (`__WatchPixels`, `__OnPixelScale`; hooks, never an event): when the UI scale, the display size or a `SetScale` of the chart or an ancestor moves the pixel size, every pooled Line and the crosshair of every chart is laid again at its new size. Each render watches again, so a re-parented chart follows its new ancestors.
- **The area fill is unchanged**: its columns are a spacing, `LINE_CHART.FILL_STEP` (2) UI units apart and that wide, so they stay in UI units and the fill keeps no gap at any scale.
- **Feature-detected**: under a Core older than minor 16 a thickness is UI units, as at minor 6. No `NEEDS_*` floor rises.
- **What a host owes**: nothing. LootHistory and LibKa0sSkinTester pass no `thickness`; a host that does gets the same number in pixels.

## What changed at version 25.6.13.6.8.5: one physical pixel (SF1-L1, SF2-L1)

**`Widgets.lua` moves to minor 25, `WidgetsReorder.lua` to 6, `WidgetsDragHandle.lua` to 13 and `WidgetsAutocomplete.lua` to 8** (Ka0sAddonsCommonTasks `docs/2026-11-06-REVENDOR_LIBKA0S_V1_89/SF1_SMOKE_FEEDBACK.md`, feedback items 3 and 4, and `SF2_REMAINING_EDGES.md`). No member, option or row field is added, removed or renamed. v1.90.0's first local cut carried this document as version 24.5.12.6.8.5 (`Widgets.lua` 24, the backdrops below). Its refresh, before any push, added the three texture lines and moved `Widgets.lua` to 25, and this document replaced that one under the new key. No copy of 24.5.12.6.8.5 was released.

- **Every edge these controls draw is one physical pixel**, at any UI scale and any sub-pixel position, with no skin and under every skin: `W.Dropdown`'s box, `W.SearchBox`, the shared menu and every cascading level (one frame per depth), and `W.Autocomplete`'s list. Each was a BackdropTemplate `edgeSize = 1`, which is one UI **unit**: at the owner's UI scale it drew 1 or 2 px by where the frame landed, so DropWatcher's dropdown measured 2 px on top and 1 at the bottom where LootHistory's, the same widget with the same options, read 1 and 1. Each now passes its frame to Core minor 16's `__PixelBackdrop` after laying its backdrop: the edge and the fill's insets are read as physical pixels, the pieces are snapped to the pixel grid, and the backdrop is laid again, its colors kept, when the UI scale, the display size or an ancestor's `SetScale` moves the pixel size, and on each show.
- **A skin's paint keeps it.** The Skin major lays its flat-control backdrop through the frame's own `SetBackdrop`, so `input.borderSize` and `menu.borderSize` are physical pixels on these controls, the focus line and every recolor included; a non-flat edge on the holder (WoW Default's `bevelIn`) is sized the same way (SkinPaintExtras minor 18's `P.pxEdge`).
- **`GetBackdrop()` answers the table as given** (`edgeSize = 1`), not the drawn size, so a host or a skin that saves and restores a backdrop restores the same pixel count.
- **The three lines drawn as textures are one physical pixel too** (`SF2-L1`), and each is re-sized when the UI scale, the display size or a `SetScale` of its holder or an ancestor moves the pixel size: the shared menu's **divider rule**, at every cascade depth (one physical pixel high, 4 down its row of 8, where it was 1 UI unit), the **ReorderList row box**'s four edges (`lib.ROW_BOX.EDGE_SIZE`, still `1`, is now read as physical pixels; `WidgetsReorder` 6), and a **DragHandle strip**'s own four edges (`WidgetsDragHandle` 13). A row box is sized again on each paint, so a pooled box that moves to a row at another scale takes that row's pixel. No skin painter sizes any of the three: a skin recolors them, and the size holds through a paint and a switch.
- **Internal**: `lib.__pixelEdged(frame)` (minor 24), the one call each constructor makes, and `lib.__pixelLine(texture, holder, horizontal, n)` (minor 25), which sizes a line `n` physical pixels on its holder through Core minor 16's `__PixelSize` and keeps it sized through Core's pixel watch (`__WatchPixels`, `__OnPixelScale`). The two secondaries call the shell's. Under a shell or a Core without it, a line is `n` UI units, as before. Not host contract.
- **What a host owes**: nothing. A host's own `edgeSize = 1` backdrops are its own, and so is the edge a host's `spec.edge` painter draws on a DragHandle (still called with `size = 1`); the scope is the library's controls in addon windows, and a settings panel's AceGUI rows are left alone (the owner's ruling).

## What changed at version 23.5.12.6.7.5: cascading menus (G4)

**`Widgets.lua` moves to minor 23.** Additive (OutfitterReborn `docs/superpowers/specs/2026-11-05-smoke-round-2-design.md`, G4, and its plan's Task 1). Outfitter Reborn's outfit menu has nested levels (Key binding, Title, Bank, Automation and its trigger categories). With no sub-menu here it reopened the one shared frame with the child's rows, so the parent vanished as soon as a level opened. Every single-level menu, a dropdown's and a host's, is unchanged.

- **`W.ContextMenu` row options, a host's rows only** (a dropdown's rows are its values, and a dropdown ignores all three):

| Field | Since | Meaning |
|---|---|---|
| `submenu` | **23** | An array of rows: this row opens them as a child menu, beside itself. A hover opens it, and a click does too. The row's own `onClick` never runs. A `disabled` submenu row opens nothing. The child's rows take every row option, `submenu` too, so a cascade goes as deep as the host's tree. The row draws the client's submenu arrow (`Interface\ChatFrame\ChatFrameExpandArrow`, the art Blizzard's own menus draw there) at its right, in the dropdown arrow's gray. |
| `radio` | **23** | The row keeps a tick column, ticked when `selected` says so. |
| `selected` | **23** | `true`, or a predicate `fn(row)` read on every paint: the row draws the menu's tick (the multi-select tick: `opts.check`, an owned menu's Ka0s `confirm` in `icon.hot`, else the client's check) in a leading column, and its label clears the column. A row with `selected` and no `radio` keeps the column too. **Since `WidgetsDropdown` 4** a ticked row's label takes the menu's selected color; through minor 3 its color was not moved. |

- **`opts.check`** (**Since 23**): the tick's art for a host's menu, as a dropdown's `check` is. Absent, the multi-select tick's rungs apply.
- **One pooled frame per depth.** Depth 1 is the shared menu; each deeper level is a frame of its own, built the first time that depth opens and reused after, all `FULLSCREEN_DIALOG`, each 10 frame levels above its parent. A child opens with its top-left at its row's top-right, its first row level with that row. When that would put it past the screen's right edge it opens to the row's left instead, and every level is clamped to the screen.
- **The parent stays.** Opening a level never hides or repaints the level above it. Opening a sibling's submenu, or hovering a plain row, closes every level below the hovered row's own. Hovering a row whose level is already open leaves it alone.
- **Closing.** A press on any shown level is on the menu, so it closes nothing. A press on none of them (and not on the anchor) closes all of them. `W.CloseMenu()` closes all of them, and so does the depth-1 menu's `OnHide`; each level's `OnHide` closes the levels below it. A new open of the shared menu (a dropdown, another `W.ContextMenu`) closes every level of the cascade it replaces.
- **A pick.** A plain row anywhere in the cascade hides every level before its callback, the minor 21 contract at every depth. A `keepOpen` row holds every level, then repaints its own level and each level above it, so an ancestor row whose `isActive` or `selected` follows the pick reads its new state. A level its callback closed, or that now wears another menu's rows, is not repainted. Labels are read from the row tables on each repaint, so a host that rewrites a row's `label` in a `keepOpen` callback shows the new text.
- **What a consumer owes:** nothing for a flat menu; a re-vendor. A host that faked a submenu by reopening the menu passes the whole tree as `submenu` rows instead. A suite's seeded menu row needs nothing new: a row builds its tick column and its arrow the first time it draws one, so a flat menu's rows carry neither.

Cases: `tests/test_widgets_submenu.lua`.

## What changed at version 22.5.12.6.7.5: the icon rule (`R5-L5`)

Two files move: `Widgets.lua` 21 -> **22** and `WidgetsAutocomplete.lua` 6 -> **7** (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, feedback item 7 and the lead's call 9). Both minors move although v1.85.0 is a local cut, because their earlier copies already sit in every host's vendored tree. Both follow the icon rule ([`../README.md`](../README.md#icon-art-the-rule)).

- **`W.IconText(icon, size, width)`** (new, **Since 22**): inline `|T...|t` markup for Blizzard icon art in a tooltip or chat line, cropped 5..59 of 64 a side (0.078): `|T<icon>:<size>:<width>:0:0:64:64:5:59:5:59|t`. Markup takes no edge, so it is cropped only. `size` is the height, 0 or nil for the line's own; `width` defaults to `size`. A nil icon answers `""`. Not for an atlas glyph or a Ka0s catalog mark, which are drawn whole (`S.MarkText`).
- **`Autocomplete`'s row icons** (`WidgetsAutocomplete` **7**) are cropped 0.07 a side on every paint. An owned list (a registered `opts.owner`, not ignoring a panel-scoped list's panel) edges each one 1 physical px in `icon.outline` through the owner's facade (`IconBorder`, `fromSkin`), shown and hidden with the icon, and read again on the next show after a skin switch. A row an owned paint edged and an owner-less one now draws is given back (unpainted and untracked). Without an owner nothing else moves.
- **What a consumer owes:** a re-vendor; a host that writes `|T<icon>:<s>:<s>:0:0|t` for icon art takes `W.IconText`, or the same 5:59 texcoords, in its own `R5-ICON` item (DpsRace, MultiMeters, KickCD, ConsumableMaster). A degradation stub of this major adds `IconText` (an uncropped markup or `""` is a fair stand-in). One smoke check in BankLedger and LootHistory: the search box's suggestion icons show no bevel and a 1 px outline.

Cases: `tests/test_icon_rule.lua`.

## What changed at version 21.5.12.6.6.5: the copy window's header on the band (`R5-L3`)

`WidgetsCopyWindow.lua` moves to minor **5** (Ka0sAddonsCommonTasks `docs/2026-11-03-SMOKE_ROUND5/`, feedback item 5 and the lead's call 6). No member moves. A skinned copy window hands its header to the facade's `S.Header`: the drag bar takes the band's rect, and the title (by `title.align`) and the close mark are anchored to the band at y 0. The frame records `f.titleBar` and `f.closeButton`. A window with no skin owner, or a host `applySkin`, is as it was.

## What changed at version 21.5.12.6.6.4: the shared menu opens for a host (`FS-FIX`)

**`Widgets.lua` moves to minor 21.** Additive. The hosts of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/` were keeping the client's context menu, or a list of their own, because this menu had no public open and no row but a plain one.

- **`W.ContextMenu(anchor, rows, opts)`** opens the shared menu on rows a host passes and answers it, or nil with no anchor or no rows. A row is a dropdown option with `onClick(value, row)`. `opts`: `owner`, `panel` and `glyphFont` are a dropdown's, `width` is the floor of the menu's width (a secret label is not measured and takes the floor, WidgetsDropdown 3), and `cursor = true` opens at the pointer. A press on `anchor` is no outside press, and a second call on it closes the menu, as a dropdown's second click does, unless `cursor` moves it. `W.CloseMenu()` closes it.
- **Row options, on a dropdown's options too:**

| Field | Meaning |
|---|---|
| `title` | A heading in `menu.textSel`. No click, no highlight. |
| `divider` | A rule in `divider`, on a row 8 high. No label needed. The rule is one physical pixel high (**Since 25**; one UI unit before it). |
| `disabled` | `true`, or a predicate of the opener read on every open. `text.disabled`, no click, no highlight. It keeps its tooltip, which is where it says why. |
| `tooltip` | A string, or `fn(rowFrame, row)` drawing on GameTooltip. Taken off with the row and with the menu. |
| `keepOpen` | The menu stays, and repaints after the callback, so a toggle row shows its new state. It does not repaint a menu the callback closed or replaced. |

- **The menu hides before the callback, and that is contract.** A callback may open another menu, and a hide after it would close that one. A row that must hold the menu says `keepOpen`. `dd.onSelect` also takes the row, as its second argument.
- **Every row takes the mouse, an inert one too.** The menu has no mouse of its own and exempts a press on itself by geometry, so a row that let a press through would keep the menu open and hand the click to whatever is under it.
- A multi-select's collapsed "All" label is the `"all"` row's, wherever it stands, else the first row that is neither a title nor a divider.
- A dropdown's collapsed label is one line: `dd.text:SetWordWrap(false)`, so a long pick truncates rather than wrapping past the button's edge.
- A row's color reads, in order: title, disabled, selected, `color`, plain. **Since `WidgetsDropdown` 4** an owned menu's selected color is Ka0s Default's gold, the skin's `menu.textSel` only where the gold stands under 20 CIEDE2000 off `menu.text` (*What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*). Under an owner the three new colors are `menu.textSel`, `text.disabled` and `divider`, read on every open.
- **What a consumer owes:** a host with a degradation stub of this major gains `ContextMenu`, which may answer nil. A suite's seeded menu row needs `SetHeight`, `EnableMouse`, and `__hl` and `__rule` regions, since every paint writes them.

## What changed at version 20.5.12.6.6.4: an owned dropdown's marks stay live (`FS-FIX`)

**`Widgets.lua` moves to minor 20.** An owned dropdown with no host art follows its skin: `dd.__check` takes the live `icon.hot` and the arrow its art again after each skin change, and a `panel = true` dropdown goes to the client's tick and arrow when its owner ignores its settings panel, and back when the Scope clears, with no rebuild. A host's `opts.chevron` and `opts.check` are left as they are. No member moves. The dropdown keeps `opts` as `dd.__markOpts`.

## What changed at version 19.5.12.6.6.4: one title bar shape (`FS-L9`)

Cause L9 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, the library's half. **`WidgetsCopyWindow.lua` moves to minor 4.** The title bar is 30 high, the skin's `title.height` and the band `S.Shell` paints, not 26. The text keeps its 3 px under the bar, so it starts 4 px lower. No member moves.

## What changed at version 32.4.7.19.3.8.8.8.4.2.3: small misses (`FS-L8`)

Cause L8 of Ka0sAddonsCommonTasks `docs/2026-11-01-FULL_SKINNING/`, the library's rows. **Every file of this major moves.** No member and no field name moves; two field contracts narrow on an **owned** control only, which is the point of the cause. Owner-less controls draw what they drew.

- **A host's face is a template, on an owned control.** `Autocomplete`'s and `LineChart`'s `opts.font` and `DragHandle`'s `spec.labelFont` no longer hold out against the skin: the skin's body face goes over them, and *Ignore fonts* gives them back. The only host in the collection that passes one is LootHistory's line chart seam, whose value is the library's own default, and a host that wants a fixed face passes no `owner`.
- **`CopyWindow`'s `backdrop` is an owner-less window's fill.** A skinned window wears `win.bgDense` whatever `backdrop` says. No host passes one. A host's `applySkin` still takes the window out of the skin entirely; no host passes one of those either.
- **The menu's glyph column** reads the opener's `font.mono` (`S.GetFont("mono")`) at the size it always had. `opts.glyphFont` still turns the column on, and is what an owner-less menu, *Ignore fonts* and a skin whose face does not resolve draw.
- **`ReorderList`'s carried copy**: its text wears the body face and its mark `list.ghostIcon`, unless the row names a `ghostIconColor`. Ka0s Default's token is the white it drew; the face moves to Prototype, as the rest of an owned control's text did at D-13.
- **`Autocomplete`'s list**: a skinned list's fill and edge are `menu.suggestBg` and `menu.suggestBorder`, read on every show, with the alpha floor. Ka0s Default's are the skinned box's colors, so its look does not move. Without a skin, the list follows the box.

## What changed at version 18.4.11.5.5.2: an owned control's marks (`FS-L6`)

**`Widgets.lua` moves to minor 18, `WidgetsDragHandle.lua` to 11 and `WidgetsReorder.lua` to 4.** Host art still wins. An owned control with none draws the Ka0s icon instead of the client rung: a dropdown's `chevron-down` and, in `icon.hot`, `confirm`; a drag handle's `info` and `close`, in the marks' own tints; a skinned reorder list's `move`. A panel-scoped control on an ignored panel keeps the client rung, live on a drag handle's repaint. An owned `W.TestStrip`'s icon wears `icon.tint`. `lib.__ownedMark` is internal.

## What changed at version 17.3.10.5.5.2: the strip's fit (`LK-M2-68`, LibKa0s#68)

No public member moves. **`WidgetsDragHandle.lua` moves to minor 10.**

- **The measure sits at the strip's scale.** Each measure sets the measuring host's scale to the strip's effective scale over UIParent's, read through `spec.number`. An unreadable scale measures at UIParent's. A strip whose parent is at scale 1 measures what it did.
- **The measured text is written fresh.** It is cleared first, because text set before its face loaded stays as it was until it is set again.
- **A fitted strip fits again when it shows.** Out of combat, a strip the default re-fit covers repeats the host's last `ApplyWidth` on `OnShow`, with the same floor. A strip the host never fitted, one it sized with `SetWidth` or `SetSize`, and one with `spec.onRefit` are left alone.

## What a consumer owes at 17.3.10.5.5.2

Nothing. A host that counts `ApplyWidth` calls in its own suite may see one more on show if its frame mock fires `OnShow`.

## What changed at 17.3.9.5.5.2: `ApplyLevel` allocates nothing (`LK-M2-PEEL`)

No public member moves. **`WidgetsDragHandle.lua` moves to minor 9.** `handle:ApplyLevel()` and the strip's repaint name their two marks where each built a throwaway table per call. A client always builds both marks; a headless mock that made no help mark used to stop the walk there, and the close mark is now reached.

## What changed at 17.3.8.5.5.2

**A fitted drag handle re-fits its title after every repaint of its skin, with 2 px of slack.**
`WidgetsDragHandle.lua` moves from **7** to **8**, so the key is 17.3.8.5.5.2; every other file is
at its 17.3.7.5.5.2 minor. **No lib-level member is added, removed or renamed**, so
`members-17.3.8.5.5.2.json` lists the same names as 17.3.7.5.5.2; what is new is one field on
`lib.DRAG_HANDLE`, one `spec` field and the re-fit. LK-09 of Ka0sAddonsCommonTasks
`docs/2026-10-30-SKIN_FONTS_AND_FEEDBACK/` (the owner's item 11, decision D-12): in nearly every
addon an anchor's title was cut off in almost every skin (image-43..45), because the width a host
measured in one face stayed put when a skin switch, *Ignore fonts* or the outline setting drew the
label in another.

- **`DRAG_HANDLE.FIT_SLACK = 2`** (**Since DragHandle 8**). `Measure()` is now
  `ceil(labelWidth) + FIT_SLACK + handle:Reserve() * 2`, so a fractional width, pixel snapping or an
  outline never trips the ellipsis on an exact fit. Every natural width is 2 px wider than at
  DragHandle 7 (a 30 px label: 88 there, 90 here). Published, not per host.
- **Measured unbounded** (**Since DragHandle 8**). The label's width is read with
  `GetUnboundedStringWidth` where the client answers a number, `GetStringWidth` otherwise.
- **Measured on a shown host, in the label's own font** (**Since DragHandle 8**). The measuring
  FontStrings hang off one host frame parked the way the font preload parks its own (1x1, alpha 1,
  shown, `TOPRIGHT` of `UIParent`'s `TOPLEFT`, -64): a hidden host may never load the face it is
  asked to measure. A skinned label lends the measurer its font object while that object still
  draws what the label draws, and its path, size and flags otherwise (the skin set it by path: in the
  client a template-built FontString keeps answering its template object after `SetFont`). `lib.__DragHandleMeasurer(face)` answers the FontString **and its
  host**.
- **The re-fit** (**Since DragHandle 8**). Once the host has fitted an owned strip (its first
  `ApplyWidth`), each repaint of the owner's skin (a skin switch, *Ignore fonts*, the outline
  setting, a font override) re-runs `ApplyWidth` with the floor the host last passed, in the new
  face. A strip the host never fitted is never sized, and an owner-less strip has no repaint, so
  nothing changes for it. **The host's own width wins:** a `SetWidth` or `SetSize` on the strip
  after an `ApplyWidth` ends the default re-fit until the host's next `ApplyWidth`, so a host that
  mixes the two (AuraMaster's capped and uncapped paths) is never re-fitted over its own width.
- **`spec.onRefit`** (**Since DragHandle 8**). `function(handle)`, called under `pcall` after every
  repaint **instead of** the default re-fit, for a host that sizes or shortens the strip itself
  (AuraMaster caps the strip at the element and shortens the name). A raise reaches the error
  handler and costs nothing else.

## What a consumer owes at 17.3.8.5.5.2

- **Re-pin exact strip widths.** A host suite that pinned a natural width (`Measure()`,
  `ApplyWidth()`) moves it by `FIT_SLACK` (2 px).
- **A host that sizes its strip itself passes `onRefit`** and re-places the strip there: AuraMaster's
  capped strips (`modules/Anchors.lua`'s `placeHandle`, `SetWidth` when capped and `ApplyWidth`
  otherwise), whose shortened-name cache also needs the face in its key. Without `onRefit` such a
  strip is safe but stale: its own `SetWidth` stops the default re-fit, so a capped strip keeps its
  cap and is not re-fitted in the new face. A host that anchors a protected frame to the strip
  **MUST** pass `onRefit` and defer its own work to `PLAYER_REGEN_ENABLED`, because a repaint, and so
  the re-fit, can run in combat. KickCD's cast-bar strip, measured once at build, is re-fitted by the library now,
  so its "measured once, never hooked into Reskin" rationale goes.
- **Nothing else is owed.** Every other host calls `ApplyWidth` already and is re-fitted for free.

## What changed at 17.3.7.5.5.2

**A reorder list obeys its owner's "Ignore settings panel", an owned drag handle's tooltip wears
its skin, every owned control obeys both Scope switches, and an owned copy window's grip wears its
skin.** `Widgets.lua` moves from **16** to **17**, `WidgetsReorder.lua` from **2** to **3**,
`WidgetsDragHandle.lua` from **6** to **7**, `WidgetsLineChart.lua` from **4** to **5**,
`WidgetsAutocomplete.lua` from **4** to **5** and `WidgetsCopyWindow.lua` from **1** to **2**, so
the key is 17.3.7.5.5.2. **No lib-level member is added, removed or renamed**, so
`members-17.3.7.5.5.2.json` lists the same names as 16.2.6.4.4.1; what is new is one optional field
per constructor, the tooltip's colors, the strings' face and the copy window's grip. LK-05 of
Ka0sAddonsCommonTasks `docs/2026-10-30-SKIN_LIBRARY_FOLLOWUPS/` (ruling R-5, decisions D-01 and
D-02), LK-08 of the same plan (ruling R-7, decision D-14), LK-06a (ruling R-5, decisions D-01, D-02
and D-13) and LK-06b (ruling R-5, decision D-14). Within the v1.81.0 cycle these changes were first
written up under keys 16.3.6.4.4.1, 16.3.7.4.4.1 and 17.3.7.5.5.1; none of them shipped, and this
document is the same one under the release's key.

- **An owned copy window's resize grip wears its skin** (**Since CopyWindow 2**). The window hands
  its skin owner (the descriptor's `addonName`, when it is a registered owner and the host passed no
  `applySkin`) to `LibKa0s-Core-1.0`'s `MakeResizable` as `opts.owner` (Core minor 14), so the grip's
  art takes the owner's `icon.grip`: the client's art as drawn under Ka0s Default and WoW Default,
  desaturated and tinted the skin's `icon.tint` under the other seven, again after each skin
  switch. A window's grip, so neither *Ignore* switch applies. An older Core ignores the key, and an
  owner-less window's grip is drawn as before.

- **Panel-scoped by default** (**Since Reorder 3**). Every consumer puts a reorder list on a
  settings page, so it is scoped to that page the way an AceGUI row is: while its owner ignores its
  settings panel (the panel half of `LibKa0s-Skin-1.0`'s public `Skin:GetIgnore(owner)`), the list
  draws every color as an owner-less list does, the ghost included (a ghost a skinned list painted
  is put back on the next drag). The switch is live the way a skin switch is: the settings page
  re-renders on it (`SetIgnore` notifies the Options listener), and the next controller reads the
  new answer. Until Reorder 5 Ignore fonts had nothing to give back here; the ghost's text wears the body face since then.
- **`opts.panel = false`** (**Since Reorder 3**) opts a list out, for a list on a window, which
  wears the skin whatever that switch says (D-01). No consumer passes it today.
- **An owned drag handle's tooltip in its skin's tooltip colors** (**Since DragHandle 7**). The
  three bands drew fixed literals (a `1, 0.82, 0` title, a white body, a `0.6` gray footer) whatever
  the owner's skin. They now default to the owner's `gtip.title`, `gtip.value` and `gtip.footer`
  (`LibKa0s-Skin-1.0`'s *The token schema*; `gtip.footer` joined at SkinDefs minor 16), read from
  the handle's palette at every hover, so a skin switch reaches the next hover with no rebuild. The
  strip, its help mark and its close mark draw the same colors, the placed path (`tooltipPlace`)
  included. Ka0s Default's values are those literals, so an owned strip on Ka0s Default draws what
  it drew, and an owner-less strip draws them as before. An entry's own `{ text, r, g, b }` color
  still wins over its band's. The tooltip is the client's `GameTooltip`; only the line colors move,
  never the frame. Neither *Ignore* switch applies: the lines carry no face of ours and are not the
  settings panel.
- **Every string an owned control draws, in its skin's body face** (**Since Widgets 17,
  Autocomplete 5, LineChart 5, DragHandle 7**). The shared menu's rows (and the hidden string the
  menu is measured on, so a wider face never truncates a label), the mode strip's line (now also
  colored `text.accent`, which is the template's gold under Ka0s Default), the autocomplete's rows,
  the chart's tick labels and the drag handle's label drew their template's face in every skin, so
  the owner's *Ignore fonts* had nothing to give back. An owned control now paints them through its
  owner's facade (`S.Font`, `S.Text`), a recorded paint: a skin switch reaches them and *Ignore
  fonts* gives each its template back, live. Under Ka0s Default the face is Oxanium where the
  template drew Friz Quadrata (decision D-13): the one look change of this key. The drag handle's
  label is **measured** in the face it is drawn in (the measurer borrows the label's font object), so
  `ApplyWidth` sizes the strip for it. A face the host named (`Autocomplete`'s and `LineChart`'s
  `opts.font`, `DragHandle`'s `spec.labelFont`) was the host's and never touched until this key,
  which makes it the template (*What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*). The pooled menu rows take the opener's face on every open and their
  template back on an owner-less one.
- **`panel = true` on every owned constructor** (**Since Widgets 17, Autocomplete 5, LineChart 5,
  DragHandle 7**): `Dropdown`, `SearchBox`, `TestStrip`, `Autocomplete` and `LineChart` take
  `opts.panel`, `DragHandle` takes `spec.panel`. It says the control sits on its owner's settings
  page, so while that owner ignores its settings panel the control is drawn as an owner-less one,
  live both ways: the dropdown's button and the search box are given back by their primitives
  (`LibKa0s-Skin-1.0`'s `S.Dropdown` / `S.EditBox` / `S.Strip` take the same `opts.panel` as
  `S.Text`; a given-back search box's focus line is its own gold again), the menu opens owner-less,
  the strip's wash is put back to the library's fill, the chart reads `lib.LINE_CHART` and the drag
  handle draws minor 5's strip; the autocomplete reads it on its next show. Without `panel` a control
  is a window's and wears the skin whatever that switch says (decision D-01). The opposite default
  from `ReorderList`'s, on purpose: every reorder list sits on a settings page, and these controls
  sit on windows and HUD strips unless the host says otherwise (decision D-02).

**What a host must change: nothing.** A host that puts a dropdown, search box, strip, list or
chart on its settings page should pass `panel = true` so "Ignore settings panel" reaches it. A host
that colored its drag handle's title and body lines
itself to follow its skin (AuraMaster's `gtip.title` / `gtip.value` entries) may drop those colors:
the bands now draw the same. A host that hid its reorder list's owner while the panel was
ignored (ConsumableMaster's `KCM.SkinPanelOwner()`) may pass its owner plainly. A host that left the
owner in (MultiMeters' Columns page, LootHistory's lists) now draws those lists as minor 1 did under
"Ignore settings panel", which is the setting's meaning; its smoke checks move with it.

## What a consumer owes at 17.3.7.5.5.2

- **Check each reorder list's scope** (Reorder 3). A `ReorderList` is panel-scoped by default, so
  under its owner's *Ignore settings panel* it draws as an owner-less list does. A list on a settings
  page needs nothing (ConsumableMaster's `settings/Category.lua`, `MacroBar.lua` and
  `StatPriority.lua`, KickCD's `settings/Spells.lua`, MultiMeters' `settings/ColumnBlocks.lua` and
  Ka0s Quick Comms' `settings/Editors.lua` at this version's writing, and LootHistory's
  `NS.MakeReorderList` wrapper, which has no caller). A list on a window passes `panel = false` so it
  keeps the skin whatever the switch says.
- **Nothing else is owed.** The drag handle's tooltip colors, the controls' scope and the copy
  window's grip need no host change; a host that colored those lines or that grip itself may drop
  its own coloring.

## What changed at 16.2.6.4.4.1

**Every widget takes a skin owner, and the copy window has a file of its own.** `Widgets.lua` moves
from **15** to **16**, `WidgetsReorder.lua` from **1** to **2**, `WidgetsDragHandle.lua` from **5**
to **6**, `WidgetsLineChart.lua` from **3** to **4** and `WidgetsAutocomplete.lua` from **3** to
**4**, and the new `WidgetsCopyWindow.lua` joins at **1**, so the key gains a sixth component:
16.2.6.4.4.1. **No lib-level member is added, removed or renamed**, so `members-16.2.6.4.4.1.json`
lists the same names as 15.1.5.3.3; what is new is one optional field per constructor, one series
field, and a peel. LK-06 of Ka0sAddonsCommonTasks `docs/2026-10-25-SKINNING/`.

- **The skin owner** (see *Skin owners* below for every widget's tokens). `Dropdown`, `SearchBox`,
  `TestStrip`, `Autocomplete`, `DragHandle`, `ReorderList` and `LineChart` take `owner` (in `opts`
  or `spec`), an addon folder name; `CopyWindow` reads its descriptor's `addonName`. **A name counts
  only when that addon registered it** with `LibKa0s-Skin-1.0` (`Skin:IsOwner`), resolved at call
  time. Then the control paints from that owner's skin and follows its switches. An unregistered
  name, no name, and a client without the Skin major draw exactly what 15.1.5.3.3 drew, call for
  call (`tests/test_widgets_skin.lua` pins all three spellings to one trace).
- **The shared popup menu follows its opener** (**Since Widgets 16**). The one menu every dropdown
  drops is repainted on **every** open: to the opening dropdown's owner's skin when it has one, and,
  once an owner has painted it, back to Ka0s Default when the opener has none. An owner-less open of
  a menu no owner ever painted touches nothing.
- **The reorder ghost follows its list** (**Since Reorder 2**): the one carried copy every list drags
  is repainted on every drag, the same way.
- **`series[i].colorIndex`** (**Since LineChart 4**): an index into the owner's `chart.series`, so a
  series colored from the skin repaints with it. Without a skin owner it draws `LINE`.
- **`WidgetsCopyWindow.lua`** (**Since CopyWindow 1**): `lib.CopyWindow` moved out of `Widgets.lua`,
  unchanged but for its skin owner, because the skin owner took `Widgets.lua` past the 1000-line
  re-check `layout-§1`'s band named, and the copy window was the seam that ruling named. It is paired
  on the shell's minor (`__copyMinor` / `__copyShellMinor`) like the other secondaries. A payload
  without it has no `CopyWindow`; `DebugLog`'s copy window, which calls it, degrades as it does
  with the major absent.

**What a host must change: nothing.** A host that adopted skins (registered its owner) passes its
folder name as `owner` to the constructors it calls; its `CopyWindow` descriptor already names it.
A host suite that counts paint calls on an owned control sees the facade's calls after the
widget's own (on Ka0s Default they repeat the same colors).

## Skin owners

Each widget below reads these tokens of its owner's skin (`docs/api/Skin`, *The token schema*),
through the facade's primitive where one fits and from `Skin:Token` otherwise. Ka0s Default's value
of every token is the constant the widget drew before, so a registered owner on Ka0s Default looks
exactly as an owner-less widget does. A color the host passes (an option row's `color`, a series'
`color`, a `ReorderList` color option, an item's `color`) is the host's and always wins.

| Widget | Painted through | Tokens | Repaint |
|---|---|---|---|
| `Dropdown` button | `S.Dropdown` | `input.bg`, `input.border`, `icon.tint` (the arrow), `input.text` (nil in Ka0s Default) | on the owner's switch |
| the shared menu | `S.MenuFrame`, then the rows; `S.Font` on each row and on the measuring string (Widgets 17) | `menu.bg`, `menu.border`, `menu.textSel`, `menu.text`, `menu.hover`, the body face | on every open |
| `SearchBox` | `S.EditBox`, then the icon; the clear mark's art through `S.Mark` (`WidgetsSearchBox` 1) | `input.bg`, `input.border`, `input.focus`, `input.text`, `input.placeholder`, `icon.tint`, `icon.hot` (the clear mark under the pointer) | on the owner's switch |
| `TestStrip` | `S.Strip`, `S.Text` (the line, Widgets 17), `S.Mark` (the icon, Widgets 18) | `strip.test` / `strip.sim`, `text.accent` and the body face (the line), `icon.tint` (the icon) | on the owner's switch |
| `CopyWindow` | `Core.ApplySkin(f, nil, owner)` (`S.Shell`), `S.ScrollBar`, `Core.MakeCloseButton`, `Core.MakeResizable`'s `opts.owner` (the grip, CopyWindow 2) | the window tokens, `win.bgDense` (the denser fill, over any `backdrop`, CopyWindow 3), `close.rest` / `close.hot`, `icon.grip` (the grip) | on the owner's switch |
| `Autocomplete` rows | read on each show; `S.Font` on each row (Autocomplete 5; a host's `font` is the template, Autocomplete 6) | `menu.text`, `menu.hover`, the body face, `menu.suggestBg`, `menu.suggestBorder` (the list's fill and edge, Autocomplete 6) | the next show |
| `DragHandle` | `Skin:Token` | `handle.bg`, `handle.edge`, `text.accent` (the label), `icon.tint` / `icon.hot` (the marks), `gtip.title`, `gtip.value`, `gtip.footer` (the tooltip's bands, DragHandle 7), the body face (the label, `S.Font`, DragHandle 7; a host's `labelFont` is the template, DragHandle 12); a host's `spec.edge` painter is called again with the new `handle.edge` (DragHandle 16) | on the owner's switch; the tooltip on every hover |
| `ReorderList` | `Skin:Token`; none while the owner ignores its settings panel, unless `panel = false` (Reorder 3) | `list.box`, `list.boxDim`, `list.boxEdge`, `list.boxEdgeDim`, `handle.rest`, `text.accent` (hover), `list.ghostIcon` and the body face (the carried copy, Reorder 5), `list.dropLine`, `list.ghostBg`, `text.accent` (the ghost's text) | the next render; the ghost on every drag |
| `LineChart` | `S.ChartStyle()`; `S.Font` on each tick label (LineChart 5; a host's `font` is the template, LineChart 6) | `chart.axis`, `chart.grid`, `chart.crosshair`, `chart.marker`, `chart.line`, `chart.series` (`colorIndex`), `text.disabled` and the body face (the tick labels) | re-rendered at its last size on the owner's switch |

The shared menu is given back to Ka0s Default through the facade of a name no addon registers (the
major's own name), so the menu's backdrop calls are the ones it made when it was built. The menu is
marked shared for `LibKa0s-Skin-1.0`, so under the EllesmereUI provider it is never handed to an
EllesmereUI primitive and keeps the library's technique in EllesmereUI's colors.

The repaints a primitive does not cover (the search icon, the copy window's dense fill, the drag
handle, the line chart) are recorded per owner in a weak table on the shell (`lib.__skinned`) and
re-run by one `OnLooksChanged` listener per owner, a trampoline into the live copy of the major.
`lib.__skinOf`, `lib.__onSkin`, `lib.__repaintSkinned`, `lib.__skinned` and
`lib.__skinHooked` are internal (`__`-prefixed: not host contract, not in the manifest), and so are
Widgets 17's `lib.__panelOff` (the `panel` test, `Skin:GetIgnore(owner)`'s panel half),
`lib.__skinFont` (a string's body face through the facade, or its template back) and
`lib.__fonted` (the strings it fonted).

Every constructor but `ReorderList` and `CopyWindow` takes **`panel`** (Widgets 17, Autocomplete 5,
LineChart 5, DragHandle 7): `true` for a control on its owner's settings page, drawn as an
owner-less one while that owner ignores its settings panel, live both ways (*What changed at
17.3.7.5.5.2*). Absent or anything but `true`, the control is a window's and keeps its skin.

## What changed at 15.1.5.3.3

**The drag handle can sit where the frame-layering model puts it, and stay opaque; and both popups
stay on screen.** `Widgets.lua` moves from **14** to **15**, `WidgetsDragHandle.lua` from **4** to
**5** and `WidgetsAutocomplete.lua` from **2** to **3**; `WidgetsReorder.lua` stays at **1** and
`WidgetsLineChart.lua` at **3**, so the key is 15.1.5.3.3. **No lib-level member is added, removed
or renamed**, so `members-15.1.5.3.3.json` lists the same names as 14.1.4.3.2; what is new is two
`spec` fields, one instance method and two clamps. (The DragHandle change was first written up under
key 14.1.5.3.2 within the v1.77.0 cycle; that key never shipped, and this document is the same one
under the release's key.)

- **The dropdown menu is clamped to the screen** (**Since Widgets 15**). The one shared popup every
  dropdown drops calls `SetClampedToScreen(true)` when it is built, right after its
  `FULLSCREEN_DIALOG` strata, so a dropdown near the bottom or right edge of the screen drops a menu
  the client keeps on screen rather than one that runs off it. Its anchoring, its strata, the
  `GLOBAL_MOUSE_DOWN` dismissal and its `OnHide` are unchanged.
- **The autocomplete list is clamped to the screen** (**Since Autocomplete 3**). The list calls
  `SetClampedToScreen(true)` when it is built, right after its strata (`AUTOCOMPLETE.STRATA`, or the
  handle's `opts.strata`), so a search box near the bottom edge keeps its suggestions on screen.
  `lib.AUTOCOMPLETE` is unchanged, and so are the list's anchors, its strata and its close paths.

- **`spec.level`** (**Since DragHandle 5**), a number: the handle's frame level as an **offset** over
  `parent:GetFrameLevel()`, written right after the strip is created and **before** the help and
  close marks are built, so the marks are born at handle + 1. The parent's level is read through
  `spec.number` when the host passed one, `tonumber` otherwise, and a secret or non-number answer
  reads **0**, never computed on. Absent (or not a number), nothing is written and the handle is
  minor 4's implicit parent + 1.
- **`handle:ApplyLevel()`** (**Since DragHandle 5**): with a numeric `spec.level`, re-reads the
  handle's **current** parent's level through the same guard, sets the handle to base + `level`,
  sets `handle.help` and `handle.close` (where present) to that level + 1 explicitly, and answers
  `true`. Without `spec.level` it writes nothing and answers `false`.
- **`spec.ignoreParentAlpha`** (**Since DragHandle 5**), `true` calls `SetIgnoreParentAlpha(true)` on
  the handle (guarded on the method), so a display that fades its content does not fade the strip a
  player must find. The marks are the handle's children and follow it. Anything but `true` leaves
  the handle as minor 4 built it.

**Why (the frame-layering model, `frame-layering-§2` and `§3`).** A child is born at its parent's
level + 1, so the strip tied with the content it edits and drew under any content a host raised
(ABS-S04, KIC-S06, CON-S08; XS-05), and it faded with the display's alpha (ABS-S05). Five hosts
re-leveled the handle by hand after construction (AbsorbTracker ABS-Z04, AuraMaster's L+50,
ConsumableMaster CON-Z08, KickCD KIC-Z07, QuickComms' pad strip), which is after the marks were
born, and a mark left at the old level draws under its own strip. An offset applied before the marks
exist puts all three in order at birth, and `ApplyLevel` puts them back after the host re-levels or
re-parents the parent, because `SetParent` re-derives levels (XS-18). STRATA_MODEL LK-02 of
Ka0sAddonsCommonTasks `docs/2026-10-24-KEYBINDS_LAYOUT_STRATA/`.

**Why the clamps (`frame-layering-§4`; XS-22).** A popup anchored under its control goes wherever the
control is, and a host window moved to the bottom edge of the screen dropped its dropdown's rows, or
its search box's suggestions, below the screen, where the player cannot pick them. LootHistory already
clamps its own row menu (LOO-S09); these two are the library's popups, so the clamp is the library's.
STRATA_MODEL LK-03 of the same bundle.

**What a host must change: nothing.** The clamps need nothing from a host; a menu or a list that
fits on screen sits exactly where it did. A host that passes neither DragHandle field draws exactly
what minor 4 drew. **A host that hand-re-levels its handle switches to the spec field**: pass `level` (the offset
over the handle's parent) instead of calling `handle:SetFrameLevel` after the constructor, and call
`handle:ApplyLevel()` wherever it re-levels or re-parents the handle's parent, not only inside a
memoized restyle that may skip it. A host whose display fades passes `ignoreParentAlpha = true`
rather than calling `SetIgnoreParentAlpha` itself. A host suite that stubs the handle's frame gives
it `SetFrameLevel`, `GetParent` and `SetIgnoreParentAlpha` (the kit's `mock_layers.lua` does).

## What changed at 14.1.4.3.2

**`lib.TestStrip` gains a simulation flavor.** `Widgets.lua` moves from **13** to **14**;
`WidgetsReorder.lua` stays at **1**, `WidgetsDragHandle.lua` at **4**, `WidgetsLineChart.lua` at
**3** and `WidgetsAutocomplete.lua` at **2**, so the key is 14.1.4.3.2. **No member is added,
removed or renamed**: `TestStrip` and `TEST_STRIP` are still the strip's whole surface, so
`members-14.1.4.3.2.json` lists the same names as 13. The four attach files re-pair on the shell's
new minor through their `__*ShellMinor` probes; none of their own minors moves.

- **`opts.kind`** (**Since 14**), `"test"` (the default) or `"sim"`. Exactly `"sim"` gives the
  simulation flavor; anything else, including nil, a non-string or an unknown string such as
  `"Sim"` or `"preview"`, gives `"test"`, so every existing call draws exactly what it drew at 13.
- **Two fixed fills.** `test` is the amber 1, 0.65, 0.15 at 0.12 (DropWatcher's `C.TONE.warn` at
  12%, unchanged); `sim` is the collection's simulation cyan 0.35, 0.80, 1.00 at 0.12 (DropWatcher's
  `TB.SIM_TONE` and LootHistory's `SIM_MARK`, at 12%). A host still cannot pass a color.
- **`strip.kind`** (**Since 14**), `"test"` or `"sim"`: a read-only field, set once at birth, so a
  host suite can ask which flavor a strip is without reading `__fill`, which is not contract.
  Writing it repaints nothing.
- **Nothing else moves.** Height, mark, inset, font, anchors, the birth-only contract and the mouse
  being off are the same for both kinds. Only the band's tint tells them apart; the host's words say
  which mode it is (`TEST MODE: …`, `SIMULATION: …`).
- **Why a flavor and not a new function.** The owner's 2026-10-23 ruling asked for the strip to be
  made generic so a simulation is marked the way test mode is (OWNER_SCOPE A and C of
  Ka0sAddonsCommonTasks `docs/2026-10-23-SIM_PREVIEW_MODE_STRIPS/`). Three alternatives were
  rejected, and `Widgets.lua`'s header records the first:
  - **`lib.ModeStrip`, with `TestStrip` kept as an alias.** A second name for one function, a
    member added purely for naming, and the four existing hosts would keep calling `TestStrip`.
    Re-check trigger: a third kind is asked for.
  - **A host-supplied color (`opts.color`).** The sameness is still the point: two fixed flavors
    are two skins, not N.
  - **A recolor of a live strip (`SetKind`).** The strip has no methods by design. A window that
    marks both modes builds one strip of each kind at the same anchor and shows the one in force,
    which keeps the birth-only contract and lets each carry its own text and tooltip.

Adopters in the v1.76.0 run: **BankLedger**, **DropWatcher**, **LootHistory**, **MultiMeters** and
**KickCD** pass `kind = "sim"` for their simulation strips.

**What a host must change: nothing.** A host that wants the amber strip keeps its call. A host that
passes `kind = "sim"` still declares `info` on its `LibKa0s icons:` line if it passes the `info`
mark.

## What changed at 13.1.4.3.2

**`lib.SearchBox`, the flat filter-bar search box, joins the dropdown it sits beside** (#52),
**and `lib.TestStrip`, the test-mode strip, joins them** (#48). One minor carries both:
`Widgets.lua` moves from **12** to **13**; `WidgetsReorder.lua` stays at **1**,
`WidgetsDragHandle.lua` at **4**, `WidgetsLineChart.lua` at **3** and `WidgetsAutocomplete.lua` at
**2**, so the key is 13.1.4.3.2. Three members are added (`SearchBox`, `TestStrip`, `TEST_STRIP`)
and none is removed or renamed. The four
attach files re-pair on the shell's new minor through their `__*ShellMinor` probes, as every shell
bump has them do; none of their own minors moves, and `AUTOCOMPLETE.BORDER` / `.BG` stay as they
were (they equal the search box's line and fill).

- **`SearchBox(parent, width, opts)`** (**Since 13**). LootHistory, BankLedger and DropWatcher each
  hand-built the same flat `EditBox` for a filter bar: the dropdown's fill and line, a gray hint
  while the box is empty, Escape and Enter to let go of the keys. It is now one member, and the
  owner's ruling adds the **gold focus line** for every adopter: the border goes gold while the box
  has the keys and back to gray when it loses them. See *The search box* below.
- **The dropdown's skin is one file-local table** (no visible change). `MakeDropdown`'s literal
  fill, line and height are hoisted into a `SKIN` table the dropdown and the search box both read.
  It is **not exported**, and there is no applier that paints it.
- **Two flat controls were censused and rejected**, and the rejections are recorded in
  `Widgets.lua`'s header, where the next author will look (`library-stack-§7`), and in full
  under *What is not here* below:
  - **`W.Checkbox`**, a flat checkbox. No consumer draws one. Re-check trigger: a second addon
    hand-builds a flat checkbox.
  - **An exported flat skin** (the `SKIN` table, or an applier). Re-check trigger: a third flat
    control outside `Widgets.lua` copies the literals.
- **`TestStrip(parent, opts)` and `TEST_STRIP`** (**Since 13**). DropWatcher drew a strip between
  its filter bar and its panes while test mode was on; LootHistory and BankLedger put a red word on
  the title bar, and MultiMeters a red title suffix that a hidden header hides with it. The
  owner's 2026-10-22 ruling promoted DropWatcher's strip so all four mark sample data the same way:
  an 18px amber band at 12%, an optional mark and one line of text. The contract is **birth-only**:
  the strip is born hidden and unanchored, and after the constructor returns it never anchors,
  shows, hides, re-measures or changes its height or its text's anchors, so whatever a host sets
  later sticks. `TEST_STRIP` publishes `HEIGHT` (18) and nothing else; a host adds its own gaps.
  See *The test-mode strip* below.

**What a host must change: nothing.** The dropdown looks and behaves exactly as it did. A host
that adopts the search box deletes its hand-built one; one that passes an icon declares that
icon's name on its `LibKa0s icons:` line (BankLedger passes its magnifier), because the icon is
host-passed and joins no set the library draws. The same holds for the strip: its mark is the
host's own `info` icon, resolved by the host and passed in, so **every `TestStrip` adopter declares
`info`** on its `LibKa0s icons:` line. A pruned icon still resolves to a path and draws blank.

## What changed at 12.1.4.3.2

**The chart clips what it draws to the plot and re-syncs its hover on every render, and the
autocomplete can be re-hooked.** `WidgetsLineChart.lua` moves from **2** to **3** and
`WidgetsAutocomplete.lua` from **1** to **2**; `Widgets.lua` stays at **12**, `WidgetsReorder.lua`
at **1** and `WidgetsDragHandle.lua` at **4**, so the key is 12.1.4.3.2. One member is added and
none is removed or renamed. From LibKa0s's 2026-10-07 review (`LK-R-01`, `LK-R-03`, `LK-R-10` for
the chart; `LK-R-02`, `LK-R-07`, `LK-R-08`, `LK-R-09` for the autocomplete). The chart's half was
briefly keyed 12.1.4.3.1 on the release branch; no release carried that key.

- **Every series segment is clipped to the plot rectangle before it is drawn** (`WidgetsLineChart`
  **Since 3**). A host that pins `yMin`/`yMax` (or `xMin`/`xMax`) inside its data used to get a
  segment to a far point drawn straight across the rest of its UI, and, in a dashed range,
  `ChartMath.Dashes` cut the whole unclipped length into one pooled Line per dash: a point at
  `1e6` on a 0..10 axis was some 2.5 million session-lifetime Line regions. The clip runs in one
  place, before the segment is dashed or drawn solid, so a dashed range can now make at most about
  plot diagonal / (`DASH` + `GAP`) Lines per segment. A segment wholly off the plot draws nothing,
  and a one-point series draws its tick only when the point is on the plot. Input values are not
  clamped (a clipped segment keeps the slope of its data) and markers are unchanged: they already
  draw only inside `[xMin, xMax]`, from the plot's bottom to its top.
- **`ChartMath.ClipSegment`** (**Since 3**), the pure Liang-Barsky clip the chart uses, published
  beside `ChartMath.Dashes` so a host drawing its own decorations against the plot can clip the same
  way. See *`lib.ChartMath`* below.
- **A render re-syncs the hover** (**Since 3**). `Render`, and so `SetData` + `Render` and a resize,
  marks the hover stale: the armed `OnUpdate` re-evaluates it against the new scale and data on the
  next frame, moves the crosshair to the point's new pixel and fires `onHover` again, even for the
  same index. A render that leaves no scale (no data, or a zero size) hides the crosshair at once.
  A host's explicit `ClearHover` before repainting is no longer needed; it still works and is still
  idempotent. Under 12.1.4.2.1 a pane resized under a resting cursor left the crosshair at the old
  size's pixel.
- **The `formatX` default is documented as C-runtime English** (no behavior change). See *`opts`*.
- **Calling `lib.Autocomplete` again re-installs the box's hooks** (`WidgetsAutocomplete`
  **Since 2**). A host `SetScript` on a hooked script drops the hooks with the old script; under
  minor 1 the hooks were installed once per box, so a re-call could not bring them back and the
  list stayed dead (a replaced `OnTextChanged`) or stuck up (a replaced `OnEditFocusLost` or
  `OnHide`). Every call now stamps the box with a new generation and installs a fresh set of hooks
  that dispatch only while that generation is current, so the wrappers of an older call stay in
  the chain but do nothing, and a re-call with no `SetScript` between never dispatches twice. The
  set-scripts-first rule is now stated. See *Behavior a host must know* under *The autocomplete*.
- **`opts.maxRows` is an integer** (**Since 2**). A fraction is floored, and one that floors below 1
  falls back to `AUTOCOMPLETE.MAX_ROWS`. Under minor 1, `maxRows = 2.5` drew 2 rows in a list
  2.5 rows tall.
- **The list's backdrop is set once, when the list is built** (**Since 2**; no visible change). Its
  border and background colors are still read from the box on every show, so a restyled box still
  restyles its list.

**What a host must change: nothing.** A host that called `ClearHover` before `SetData` may keep the
call or drop it. A host that sets its box's scripts before calling `lib.Autocomplete`, as both
adopters do, sees no autocomplete change. A host that relied on a segment being drawn off the plot has nothing to rely on: it
was drawn outside the chart's own rectangle.

## What changed at 12.1.4.2.1

**An autocomplete, in a new file** (`WidgetsAutocomplete.lua`, minor **1**). `Widgets.lua` stays at
**12**, `WidgetsReorder.lua` at **1** and `WidgetsDragHandle.lua` at **4**; `WidgetsLineChart.lua`
moves from **1** to **2** (one new option, below); the version key gains a fifth component and
becomes 12.1.4.2.1. No existing member, field or method moves.

- **`opts.pxPerPoint`, per chart** (`WidgetsLineChart` **Since 2**). The thinning budget is
  `floor(plot width / pxPerPoint)`; a chart that sets it to 4 draws half the points, so fewer and
  longer segments and a smoother-looking line. Absent, zero, negative or not a number, the chart
  falls to `LINE_CHART.PX_PER_POINT` (2), so an existing chart draws as before. `ChartMath.Budget`
  takes the spacing as an optional second argument. Thinning is still LTTB, which keeps the first
  and last points and a spike; values are never altered.

- **A secondary file paired on the shell's minor**, exactly as `WidgetsLineChart.lua` is. It records
  `lib.__autocompleteMinor` and `lib.__autocompleteShellMinor`, and steps aside only when both its
  own minor is already met and the shell it would attach to is the shell it attached to before.
- **What this version publishes**: `lib.Autocomplete` and `lib.AUTOCOMPLETE`, both
  `WidgetsAutocomplete` **Since 1**. A suggestion list that hangs directly under a host's `EditBox`,
  the box's width and in the box's own skin, filled by a host provider as the player types and
  picked from with the mouse, Up/Down, Enter or Tab. Pinned by `tests/test_widgets_autocomplete.lua`.
  See *The autocomplete* below.
- **Two consumers at promotion**, LootHistory's search box (every tab) and BankLedger's search box,
  with the same semantics, which is `library-stack-§7`'s promotion bar; no deviation row.

**What a host must change: nothing.** A host that hangs no list owes nothing; the new members are
`nil` on an older copy, so a host that does hang one checks for them first.

## What changed at 12.1.4.1

**A line chart, in a new file** (`WidgetsLineChart.lua`, minor **1**). `Widgets.lua` stays at
**12**, `WidgetsReorder.lua` at **1** and `WidgetsDragHandle.lua` at **4**; the version key gains a
fourth component and becomes 12.1.4.1. No existing member, field or method moves.

- **A secondary file paired on the shell's minor**, exactly as `WidgetsDragHandle.lua` is. It records
  `lib.__chartMinor` and `lib.__chartShellMinor`, and steps aside only when both its own minor is
  already met and the shell it would attach to is the shell it attached to before, so a chart from
  one vendored copy cannot sit beside a shell from another without saying so.
- **What this version publishes** is the chart, its chrome and its math: `lib.LineChart`,
  `lib.LINE_CHART` and `lib.ChartMath`, all **Since 1**. Everything the chart decides without a
  frame (the tick ladder, the thinning, the time labels, the nearest x, the dash cutting) is pinned
  headless by `tests/test_widgets_linechart_math.lua`; the drawn half (the pool, the mapping, the
  dashes, the markers, the hover) by `tests/test_widgets_linechart.lua` on kit revision 37's Line
  regions. See *The line chart* below.
- **Why it is not a major of its own.** A new major costs a setup seam in every consumer, and only
  one draws a chart today.
- **One consumer at release.** `library-stack-§7` asks two or more consumers of the same semantics
  before a surface is promoted into a Ka0s-owned library; this one has one, LootHistory's Timeline.
  The owner ruled on 2026-10-06 to build it here from the start (LootHistory's timeline-ledger
  spec, F3), and the gap is recorded as a row in this repo's `CLAUDE.md` → `## Documented
  deviations`, with its re-check trigger.

**What a host must change: nothing.** A host that draws no chart owes nothing; the new members are
`nil` on an older copy, so a host that does draw one checks for them first.

## What changed at 12.1.4

**The drag handle's tooltip can be placed by the host** (AuraMaster#22). `WidgetsDragHandle.lua`
moves to minor **4**; `Widgets.lua` stays at **12** and `WidgetsReorder.lua` at **1**. The spec
gains one optional field, `tooltipPlace`, and the tooltip descriptor one, `place`, both **Since 4**.
No member, `DRAG_HANDLE` field or handle method is added or removed, so the member manifest lists
the same surface as 12.1.3's.

- **Why it exists.** AuraMaster's anchor inherits `DisableUntrustedLayoutScriptsTemplate`, so the
  client refuses `SetOwner` on the strip or its marks, and through minor 3 the only owner open to it
  was `UIParent` at the cursor. The owner asked for the tooltip beside the strip instead: to its
  right, or to its left when the strip is too close to the right edge of the screen. The widget
  cannot compute that side for every host, and the host cannot own by its own frame, so the widget
  owns by `UIParent` with no anchor and hands the host the placement.
- **The sequence.** With a hook set, a hover owns `GameTooltip` by `UIParent` at `"ANCHOR_NONE"`,
  draws the lines exactly as without one, calls `Show`, and then calls `place(tip, frame)` under
  `pcall`, where `frame` is the frame hovered (the strip, the help mark or the close mark). `Show`
  comes first so the host can read the tooltip's measured width when it picks a side.
- **Only a literal `true` means placed.** A raise, `nil`, `false` or any other value falls back to
  the `"cursor"` owner: the tooltip is owned again by `UIParent` at `"ANCHOR_CURSOR"`, the same lines
  are drawn again, and it is shown again. The lines are evaluated once per hover, so a function
  entry is called once even when the fallback redraws. The fallback exists for a host whose
  geometry read can raise, such as a secret width under an attached anchor.
- **Precedence mirrors `owner` and `anchor`.** A descriptor's own `place` wins over the spec's
  `tooltipPlace`. With a hook in force, the descriptor's and the spec's owner and anchor are not
  read. A value that is not a function is ignored, so the tooltip keeps the owner it had.
- **Without a hook nothing changes.** A host that sets neither field gets minor 3's calls in minor 3's
  order (one `SetOwner`, the lines, one `Show`), for the cursor owner and the frame owner alike.

**What a host must change: nothing.** No member moves, so no degradation stub does. A host that
passes `tooltipPlace` to a minor-3 copy gets its old owner; the field is ignored there.

## What changed at 12.1.3

**`ReorderList` moved to a file of its own, and nothing about it changed** (issue #36).
`Widgets.lua` held three widgets at 1303 lines, in `layout-§1`'s 1000–1500 band, and the issue named
the seam: one file per widget, `ReorderList` first. The list, its ghost, the handle and box pools,
the row box and the drag moved unchanged to `LibKa0s/WidgetsReorder.lua` at minor **1**, loaded by
`LibKa0s.xml` after `Widgets.lua` and before `WidgetsDragHandle.lua`. `Widgets.lua` moves to minor
**12** and is 655 lines, out of the band; `WidgetsDragHandle.lua` stays at **3**. The version key
gains a component, 11.3 → 12.1.3, because the key is every file's minor in load order.

- **The same multi-file idiom as `WidgetsDragHandle.lua`.** The file attaches to the live shell and
  records `lib.__reorderMinor` and `lib.__reorderShellMinor`, so a list from one vendored copy never
  pairs with a shell from another without saying so; `tests/test_versioning.lua`'s pairing guard
  reads both through `tests/majors.lua`.
- **No member, `opts` field or controller method is added or removed**, so the member manifest
  lists the same surface as 11.3's. `lib.ReorderList` and `lib.ROW_BOX` are published by the new
  file. The handle's fallback art, the one file-level value it shared with the dropdown, is restated
  there.
- **A payload without `WidgetsReorder.lua`** loads whole: the dropdown, the copy window and the drag
  handle work, and `lib.ReorderList` and `lib.ROW_BOX` are `nil`. A consumer re-vendors the whole
  folder and its load list derives from `LibKa0s.xml`, so this arises only from a hand-trimmed copy.

**What a host must change: nothing.** No member moves, so no degradation stub does. The drag
reorder in every consumer that draws one is the in-game smoke check after the re-vendor.

## What changed at 11.3

**Every copy window is resizable.** `Widgets.lua` moves to minor **11**; `WidgetsDragHandle.lua`
stays at **3**. No member, descriptor field or handle method is added or removed, so the member
manifest lists the same surface as 10.3's. A `CopyWindow` still opens at its descriptor's `width` and
`height` (640 × 420 by default), and a grip in its bottom-right corner, from `LibKa0s-Core-1.0`'s
`MakeResizable` (Core minor 9), sizes it on both axes. That covers every caller at once: the debug
console's Copy and each host's export windows.

- **The minimum** is 240 × 140, or the descriptor's own size on an axis where that is smaller, so a
  window declared small is its own minimum rather than one it could never be built at. **The maximum**
  is the size of `UIParent`.
- **On a resize** the scroll frame follows its anchors. The `EditBox` inside it is a scroll *child*
  and does not, so a resize sets its width again: the scroll frame's width once the client has laid
  it out, else the window's width less the margin the descriptor's `editWidth` keeps from its `width`
  (50 by default).
- **The scroll bar's down button clears the grip.** The scroll frame's bottom inset moves from 10 to
  **18** px. `UIPanelScrollFrameTemplate` hangs its scroll-down button at the scroll frame's bottom
  edge in the window's right gutter, and the grip covers the window's bottom 17 px there, so at 10 a
  click on the button's lower part started a resize instead of scrolling. The inset is the same with
  or without the grip.
- **`Show` sizes the box for the window as it is.** Through 10.3 it fell back to the declared
  `editWidth`; it now falls back to the same computation from the frame's current width, which is
  identical until the window is resized.
- **Each named window has its own size.** The frame is built once per handle and kept, and nothing
  resizes it on a later `Show`, so a size survives a hide and a show and two windows never share one.
- **Guarded, not floored.** An older Core, with no `MakeResizable`, leaves the fixed window this
  always was.

**The size is session state and lives on the frame.** Each window is built once and kept, so a
size the player drags to survives a hide and a show: nothing stores it and nothing reapplies the
default on a later show. It is never written to SavedVariables (`debug-logging-§1` forbids a host to
save it either), and a `/reload` rebuilds the window at its default.

**The client's layout cache, and what was found about it.** The client keeps `layout-local.txt` for
frames the player moved or sized. `StartMoving` and `StartSizing` both mark a frame *user-placed*,
and a named user-placed frame has its anchor and its size written to that cache at logout and put
back when a frame of that name is created again. Every window here is named, and the drag each has
always had goes through `StartMoving` and never clears the flag, so a **dragged** window is
user-placed today. That is unchanged: position behaves exactly as it did. What the grip prevents is
a resize making a window user-placed that a drag had not, which is the one route by which a chosen
size could reach the next session: it reads `IsUserPlaced()` before `StartSizing` and puts that
answer back after `StopMovingOrSizing`. A window that was only resized stays out of the cache; one
that was dragged as well is in it exactly as it is today, and its builder sets the default size
after `CreateFrame` returns, so a size the cache put back at creation is replaced before the window
is shown. When the client applies the cache is not something a headless suite can observe, so the
in-game smoke check (resize, `/reload`, the default size is back, dragged and undragged) is the
confirmation.

**What a host must change: nothing.** No member moves, so no degradation stub does.

## What changed at 10.3

**`DragHandle` can draw a close mark, and only for a host that asks for one.** `WidgetsDragHandle.lua`
moves to minor **3**; `Widgets.lua` stays at **10**. No lib-level member is added or removed, so the
member manifest lists the same surface as 10.2's. What is new is three `spec` fields, one
`DRAG_HANDLE` field, one instance method and one readable field, all **Since 3**:

- **`spec.onClose`** builds an X immediately left of the help mark and calls this function on its
  left click. **Without it nothing is built and the strip is exactly 10.2's**: the same two frames,
  the same `RESERVE` of 29 on each side of the label, the same `Measure()`. A suite case pins every
  one of those numbers as a literal (`a spec with no onClose draws exactly the minor-2 strip`).
- **`spec.closeIcon`** is the X's art, a resolved path (a host's `Icon("close")`); with none it
  falls back to `Interface\Buttons\UI-StopButton`.
- **`spec.closeTooltip`** is a descriptor of the usual shape, shown by the X alone; with none the X
  shows `tooltip`.
- **`DRAG_HANDLE.CLOSE_GAP = 0`**, the px between the X's frame and the help mark's frame.
- **`handle:Reserve()`** answers what each side of the label keeps clear on this strip, and
  **`handle.close`** (with `handle.close.icon`) is readable, `nil` on a strip without one.

The X is the help mark's twin, which is what the owner asked for (AuraMaster feedback batch 8,
`CX-1`): the same `HELP_HIT` frame around the same `HELP` art, the same resting tint and the same
full-white hover, and the strip's own drag scripts, so a drag that starts on it moves the frame. The
label stays centered, because the reserve grows on **both** sides by `HELP_HIT + CLOSE_GAP` — 47
rather than 29, so a strip with an X is 36px wider than one without. See [The close
mark](#the-close-mark).

**What a host must change: nothing, unless it wants an X.** A host that passes no `onClose` draws
the same pixels and registers the same clicks as at 10.2.

## What changed at 10.2

**A `ReorderList` drag no longer borrows anything from the host but the frames it was handed to
draw on, and gives back everything it parents there.** `Widgets.lua` moves to minor **10**;
`WidgetsDragHandle.lua` stays at **2**. No lib-level member is added or removed, and every `opts`
field and `AddRow` `spec` field means what it meant at 9.2. Two internals moved, and one method's
return with them.

- **The poll runs on the ghost.** At 9.2 `beginDrag` called `row.frame:SetScript("OnUpdate", ...)`
  on the frame the host handed to `AddRow`, and the drop and `Cancel()` cleared it with nil, which
  wiped any `OnUpdate` the host had set on that frame. At 10.2 the poll is the ghost's own
  `OnUpdate` — the process-wide carried copy, a frame this library builds and owns — and it reads the
  row being dragged at fire time, the way a handle reads `__row`. The ghost is shown for exactly as
  long as a drag is in flight, so the client polls it for exactly that long. **A host row frame's
  scripts are never written.**
- **The insertion line comes from a free list, per drag.** At 9.2 `Finish` built one line per
  container and cached it there as `__ka0sDropLine`. Both shipped consumers hand over an
  AceGUI-pooled container, so the line rode back into AceGUI's pool painted in whichever list's
  `lineColor` first drew on it, and a second list handed the same container drew in the first list's
  color. At 10.2 the line is taken when a drag starts, parented to the container `Finish` named,
  repainted in the dragging list's `lineColor` on every take, and given back at the drop and on
  `Cancel()` — hidden, unanchored and reparented off the container, through the same reclaim the
  handles and row boxes use. Nothing of this library's is left on a container between drags.
- **`Finish(container)` returns nothing.** At 9.2 it returned the line it had built. It now only
  names the container; no shipped consumer read the return.

**What a host suite must change.** One that drives a drag by firing the row frame's `OnUpdate` —
the way a suite reaches the poll without a client — must fire the ghost's instead:
`LibStub("LibKa0s-Widgets-1.0").__DragGhost:__fire("OnUpdate", ...)` (or its mock's equivalent).
The ghost exists from the first grab. MultiMeters' `tests/test_columnblocks.lua` is the one such
suite on the 2026-09-24 grep. A suite reading `controller.line` after a drop or a `Cancel()` reads
`nil`: the line is only held while a drag is in flight.

## What changed at 9.2

**The help mark brightens on hover only where a click is wired.** At 9.1 `dhBuildHelp` tinted the
mark to `HELP_TINT_OVER` on `OnEnter` unconditionally, while `dhSetClick` registers no click at all
for a host that passes no `onRightClick`. A host without a right-click therefore shipped a mark that
lit up under the cursor and then did nothing — a control advertising itself and then declining.
The over-tint is now `spec.onRightClick and HELP_TINT_OVER or HELP_TINT`: a host with a click gets
the full-white response unchanged, and a host without one gets a mark that holds its resting gray.

Nothing else moved. A host that passes `onRightClick` sees 9.1's behavior exactly.

## What changed at 9.1

**A second file joins the major, and one new lib-level member comes with it: `lib.DragHandle`.**
`Dropdown`, `CloseMenu`, `CopyWindow`, `ReorderList`, `lib.ROW_BOX` and every instance method are
byte-for-byte unchanged, and `Widgets.lua` does not move — it stays at minor **9**. What is new is
`LibKa0s/WidgetsDragHandle.lua` at minor **1**, carrying `lib.DragHandle`, `lib.DRAG_HANDLE` and
`lib.__DragHandleMeasurer`. A file added to an existing major moves that major's version key, which
is why this document is `9.1` and its predecessor was `9`.

**Why a second file rather than more of `Widgets.lua`:** `layout-§1`'s 1500-line cap, and nothing
else. The surface written into `Widgets.lua` took that file to 1540 lines, which is a breach needing
a disposition; the file was already in the 1000–1500 band at 1232. It is guarded with the same
multi-file idiom the Options family uses — `lib.__dragMinor` paired against `lib.__dragShellMinor ==
lib.MINOR` — so a handle from one vendored copy can never attach to a shell from another in silence.
It is **not** a major of its own, which would have cost a `core/<Name>Setup.lua` seam in all eleven
consumers, nine of which will never draw a handle.

### The drag handle, and why it is the widget's

AuraMaster drew one per container (`modules/Anchors.lua`) and ConsumableMaster drew one over its
macro bar (`modules/MacroBar.lua`), and the two were the same widget twice. Byte-identical in both:
`HANDLE_H = 18`, `HANDLE_GAP = 2`, `HANDLE_PAD = 24`, `HANDLE_HELP = 14`; a centered
`GameFontNormalSmall` label at `1, 0.82, 0`; a help `Button` anchored `RIGHT, -4`; the icon taken
from the host's `help` art with `Interface\FriendsFrame\InformationIcon` as the last rung; and the
width `textW + HANDLE_PAD + HANDLE_HELP * 2`. That is the same argument the dropdown was lifted
under and the same argument `lib.ROW_BOX` was published under — a drag handle over a frame the
player moves is a draggable row's sentence one frame up.

**The mark's art is 8px, not 14 — and it matches the chevron in ink, not in box.** It is a fixed
number, derived from nothing at runtime. The precedent is the dropdown's chevron,
`arrow:SetSize(12, 12)` at the same `RIGHT, -4` inset (`LibKa0s/Widgets.lua:331-333`) — but a box is
not a weight. The chevron's art is the catalog's `chevron-down`, whose glyph inks 44 of its 64 rows,
so a 12px box of it draws **8.25px** of mark. This mark's art is `help`, whose `?` inks all 64, and
the Blizzard fallback is a filled disc and is certainly no more inset: a 12px box draws **12px**.
Both measurements are of the catalog TGAs, which is what both hosts resolve `help` to. Against
the small label face's cap height — FRIZQT\_\_ at 10px, a cap of roughly 7px — that is about
**1.7×** the text the mark annotates, where the chevron is about **1.1×**. At 8 the ink is the
chevron's ink. 8 is a floor rather than a direction of travel: below it the `?` loses the gap
between its hook and its dot at 100% UI scale, and the click target never moved with the art.

> **An intermediate draft shipped 12 and was wrong for a subtler reason than 14 was.** It cited the
> chevron and matched it in the one dimension that does not reach the player's eye, while leaving
> the mark at full white beside a gold label — so the annotation was both larger and brighter than
> the text it annotates. Size was only half the lever; see **the mark's tint** below.

> An earlier draft of this surface computed the art from the label's font height —
> `round(labelHeight × 1.2)`, floored at 10 and capped at `HEIGHT - 6` — and described it as a size
> that grows with a larger face. It was a derivation in name only. The cap equalled the default, so
> the arithmetic could only ever move the size **down**, and the `GameFontNormalSmall is 10px` fact
> the whole thing rested on had no evidence in this repo and is locale-dependent. The number is the
> same 12; what changed is that it no longer claims to have been computed.

**The mark's tint is the chevron's own, and it brightens under the cursor.** Both copies drew the
mark at full white — the brightest element on a strip whose label is gold `1, 0.82, 0` on a dark
fill. The chevron does not: it carries `arrow:SetVertexColor(0.7, 0.7, 0.72)`
(`LibKa0s/Widgets.lua:335`), set by the widget rather than by the host, which is what makes shared
white art wear the widget's gray instead of its own. The mark takes the same tint from the same
place, at **alpha 1** — vertex color multiplies white art, which is what the catalog's art is built
for, where alpha would fade the mark toward the fill behind it. Unlike the chevron the mark is its
own `Button`, so it goes to full white on `OnEnter` and back on `OnLeave`; a mark dimmed at rest
with no response to the cursor reads as decoration rather than as a control.

**The mark's frame is 18px — the full strip height — and that is a different number from its art.**
The art shrank; the click target did not. This control is a destructive-adjacent one on
ConsumableMaster and the only right-click affordance on AuraMaster's strip, so an 8×8 button was
not acceptable. `HELP_HIT` is the `Button`, `HELP` is the texture centered inside it, and
`HELP_GUTTER` is the `(18 - 8) / 2 = 5px` that separates them on all four sides. It is the same
shape `O.IdList`'s remove icon took one layer down — `ID_REMOVE_SIZE = 16` of atlas inside an
`ID_REMOVE_HIT = 26` frame — rather than a second answer to the same question.

**The clearance beside the label is 12px, where both copies spent 8.** That gap was the actual
complaint, and shrinking the art alone did not touch it: both copies reserved
`PAD / 2 + HELP - HELP_INSET` on the label's right, and because `HELP` sat on both sides of that
expression, 14 → 12 left the 8 exactly where it was. `HELP_CLEAR` names the gap so it can be moved
on its own, and it is also the label's own right **bound** — the label is anchored `LEFT` and
`RIGHT` at `RESERVE`, with word wrap off, so a label longer than the strip truncates inside its half
instead of running under the mark, and `RESERVE` — what each side of the label gives up — is computed from
`HELP_INSET + HELP_HIT - HELP_GUTTER + HELP_CLEAR`, never typed.

**The reserve feeds the layout, which is why `Measure()` is on the widget.** `RESERVE` is spent
**twice**: once on the right, where it pays for the inset, the frame and the clearance in front of
the art, and once on the left as the matching empty gap that keeps the label optically centered. At
29 per side against the copies' 26, a strip's natural width grows by **6px**. Invisible wherever
the strip is floored by something wider (ConsumableMaster's bar, AuraMaster's element size); visible
on a narrow strip, which is exactly where the crowding was. Because the arithmetic lives beside the
constants, the two cannot drift apart again — and a host that keeps a local copy of the formula
reintroduces the drift the move exists to remove.

## What this major is

The collection's flat-skin dropdown button, and the one popup menu every instance of it drops.
BankLedger had one, local to `modules/Browser.lua`, and MultiMeters was about to grow a second copy
of the same widget — two skins to keep in step, and the collection stops reading as one author's
work the first time one copy is restyled and the other is not. `Widgets.Dropdown` builds the
dropdown; `Widgets.CloseMenu` closes the shared popup behind every dropdown any host has built. Since
version 6 it also owns `Widgets.CopyWindow`, the collection's one selectable-text export frame — see
*The copy window* below. Since version 13 it owns `Widgets.SearchBox`, the flat search box a filter
bar puts beside the dropdown, in the same skin — see *The search box* below — and
`Widgets.TestStrip`, the band a window lays over sample data — see *The test-mode strip* below;
since version 14 the same strip marks a simulation, in its own cyan (`opts.kind = "sim"`).

Depends on LibStub and `LibKa0s-Core-1.0` (minor 1 or newer), and on no addon framework.

## Why it takes no dependency on `LibKa0s-Media-1.0`

Because it cannot, at load. `Media.Icon` builds a path from the *consuming addon's own name*, and this file is
vendored — every consumer has its own copy at its own path, and a copy cannot know which addon folder
it was copied into. So art arrives as a parameter: `opts.chevron`
and `opts.check` are resolved paths the host already has. **Since 18 there is one call-time lookup:** an
owned control a host gave no art has that folder name in its `owner`, so the internal `lib.__ownedMark`
reads `LibKa0s-Media-1.0` then and draws the Ka0s icon. With no owner, no Media, or a panel-scoped
control on an ignored panel, it falls to the Blizzard texture, and no floor is taken on Media. The same reasoning applies to `opts.glyphFont` — the optional leading glyph is a
*character* in a monospace face, and which face a host draws in is that host's decision, not this
library's.

## Lib-level surface

| Name | Since | Meaning |
|---|---|---|
| `Dropdown(parent, width, opts)` | 1 (`opts.owner` **Since 16**) | Builds one flat-skin dropdown button parented to `parent`, `width` px wide and 20px tall, that opens the shared popup menu on click. Returns the dropdown frame. |
| `SearchBox(parent, width, opts)` | **13** (`opts.owner` **Since 16**; the clear mark, `opts.clear` and `opts.clearTip` **Since `WidgetsSearchBox` 1**) | Builds one flat search box, an `EditBox` parented to `parent`, in the dropdown's skin, with a hint while empty, the gold focus line and, in a window, a clear mark while it holds text. Returns the box. See *The search box*. |
| `SEARCH_BOX` | `WidgetsSearchBox` **1** | `{ HEIGHT = 20, INSET = 6, INSET_ICON = 21, INSET_CLEAR = 20, CLEAR_SIZE = 14, CLEAR_ART = 10, CLEAR_X = 3, DEBOUNCE = 0.15 }`. Read-only in effect. |
| `SearchFlush(box)` | `WidgetsSearchBox` **1** | Runs a search box's pending typed change now (its `onChange`, with the text it holds); `true` when one ran, `false` when none was waiting or `box` is not a search box. See *The search box*. |
| `SEARCH_STRINGS` | `WidgetsSearchBox` **1** | `{ CLEAR_TIP = "Clear" }`, the clear mark's words, read with `rawget`. |
| `TestStrip(parent, opts)` | **13** (`opts.owner` **Since 16**; the dock fields **Since 27**) | Builds one mode strip, a `Frame` parented to `parent`: an amber band (test mode) or, with `opts.kind = "sim"`, a cyan one (a simulation), an optional host-passed mark and one line of text, born hidden and unanchored. Returns the strip. See *The test-mode strip*. |
| `TEST_STRIP` | **13** | `{ HEIGHT = 18 }`, the strip's height, published so a host lays out around it. Read-only in effect: a write moves no strip. See *The test-mode strip*. |
| `TitleMarker(frame, spec)` | `WidgetsMarker` **1** | Shows, changes or hides the test or simulation line under a window's title bar and answers its height, 18 or 0. See *What changed at this version*. |
| `TOOL_SCALE`, `ToolScale(owner)`, `ApplyToolScale(frame, owner, factor)`, `RefreshToolScale(owner)` | `WidgetsToolScale` **1** | The player's one scale for the windows this library draws for an addon. See *Also at this version: the tool window scale*. |
| `DockTestStrip(strip, spec)` | **27** | Docks a strip under a window's title bar (`dock = "title"`) or on a HUD's top edge, flipped under it off-screen (`dock = "hud"`), and gives it `Place`, `BodyOffset` and `IsFlipped`. Answers the strip, or nil for a spec with no usable dock. See *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `Footer(parent, opts)` | **27** (shown marks only, `foot:Relayout()` **Since 30**; `opts.pixelStopAt` **Since 32**) | Builds a window's footer, a `Frame` across `parent`'s bottom edge: no fill, a hairline, a left and a right line, a mark slot and the grip's corner. Returns the footer. See *What changed at version 27.1.6.13.7.8.5* and *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `FOOTER` | **27** | `{ HEIGHT = 24, PAD = 8, GRIP = 22, MARK = 16, MARK_ART = 12, MARK_GAP = 4 }`. Read-only in effect. |
| `HeaderButtons(bar, spec)` | `WidgetsHeader` **1** (`spec.minimize` **Since 5**) | A window's header marks, left to right extras, minimize (opt-in), settings, close. See *What changed at version 27.2.7.14.1.7.8.6.1* and *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `Fold(frame, spec)` | `WidgetsHeader` **5** | Folds a window to its header and back: the expanded height stored, the body and grip hidden, the state through the host's `get`/`set`, refused in combat for a window with secure children. Answers the fold (`IsFolded`, `Apply`, `Set`, `Toggle`, `Attach`, `ExpandedHeight`), or nil. See *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `HeaderButton(parent, spec)` | `WidgetsHeader` **1** | One header mark: art, word or glyph, the one paint path, an optional tooltip above it. |
| `HEADER` | `WidgetsHeader` **1** | `{ SIZE = 18, ART = 12, PAD = 6, GAP = 6 }`. Read-only in effect. |
| `HEADER_STRINGS` | `WidgetsHeader` **1** (`MINIMIZE_TIP`, `EXPAND_TIP`, `MINIMIZE_GLYPH`, `EXPAND_GLYPH`, `FOLD_COMBAT` **Since 5**) | `{ SETTINGS_TIP, SETTINGS_GLYPH, ... }`, the strip's words; a host overrides them through `spec.L`. |
| `DRAG_HANDLE_STRINGS` | `WidgetsDragHandleTip` **1** | `{ HELP_TIP = "Drag to move", SETTINGS_TIP = "Open settings" }`, a strip mark's words where its host wrote no descriptor; `spec.L` overrides them (and `CLOSE_TIP`). |
| `OwnerWarnings(owner, sink)` | **30** | Hand a registered skin owner's debug line writer to the library: each library widget then built with no registered owner under a frame that owner's skin paints is reported to it, once, `sink(message, widget, frame)` under pcall; nil stops it. See *An owner-less widget in an owned window is reported*. |
| `CopyWindow(descriptor)` | **6** (in `WidgetsCopyWindow` **1** from 16; the skin owner **Since 16**; the grip's skin **Since CopyWindow 2**; `onSettings` and the settings mark **Since CopyWindow 6**, the settings mark gone and `onSettings` unread **since CopyWindow 7**, a companion) | Builds a lazy, reusable copy window — a selectable multi-line `EditBox` in a movable frame — and returns a handle, or `nil` with no client and without a `descriptor.addonName`. See *The copy window*. |
| `IconText(icon[, size[, width[, z]]])` | **22** (`z` and the 100 grid: **35**) | Inline `\|T` markup for Blizzard icon art, cropped exactly Core's `ICON_CROP` a side on a 100 grid, `0:0:100:100:8:92:8:92` (5..59 of 64 before 35); `z` sets another inset, rounded to the grid and kept in 0..49. See *What changed at this version* and *What changed at version 22.5.12.6.7.5*. |
| `ContextMenu(anchor, rows[, opts])` | **21** (`submenu`, `radio`, `selected` and `opts.check` **Since 23**) | Opens the shared popup menu on `rows` from `anchor`, a row with `submenu` opening a child menu beside it. Answers the menu (depth 1), or nil with no anchor or no rows. See *What changed at version 21.5.12.6.6.4* and *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `CloseMenu()` | **2** (every cascading level **Since 23**) | Closes the shared popup menu if it is open, and every level of a cascade. Safe no-op if no dropdown has ever opened it, and safe no-op if it is already hidden. Takes no parameters. |
| `SelectedColor([owner])` | `WidgetsDropdown` **4** | `r, g, b`: the color the shared menu paints `owner`'s selected row in, Ka0s Default's gold, the skin's `menu.textSel` only where the gold stands under 20 CIEDE2000 off `menu.text`; the gold for an unregistered or missing owner. For a host's own menu or picker list. See *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*. |
| `ReorderList(opts)` | **8** (`opts.owner`: `WidgetsReorder` **2**; `opts.panel`: **3**; the controller's `IsDragging()`: **`WidgetsReorder` 8**; the drag's `__dropAt` and `__clamp` seams: **`WidgetsReorder` 9**) | Builds a drag-to-reorder controller for one render of a list. Returns the controller. See *The reorderable list*. |
| `ReorderPool(parent, opts)` | `WidgetsReorderPool` **1** (the extended list: kinds, heights, headings, `release`, `Attach`/`Park`/`Destroy`, `restyle` and the stepped first build **Since 2**) | Builds a drag-to-reorder list that owns its rows, made once and bound on every repaint. Returns the list. See *What changed at version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1* and *What changed at this version*. |
| `REORDER_POOL` | `WidgetsReorderPool` **2** | `{ FIRST_ROWS = 8, STEP_ROWS = 4, BUDGET_MS = 5 }`: a stepped first build's rows at once with no `firstRows`, a step's most rows with no clock, and the ms `Step` is given with no budget. Read-only in effect. |
| `RowBox(parent, opts)` | `WidgetsReorder` **9** | One row box behind `parent`, from the reorder lists' free list, plain or muted, in `opts.owner`'s skin. Answers the box. See *What changed at this version*. |
| `ReleaseRowBox(box)` | `WidgetsReorder` **9** | Gives a `RowBox` box back: hidden, unanchored, off its parent. Answers whether it did. |
| `VirtualBand(scroll, opts)` | `WidgetsVirtualBand` **1** | The visible band of the host's own scroll frame drawn first, over entries of several kinds and heights, measured entries included, pooled a kind. Returns the band. See *What changed at version 35.4.8.19.3.8.9.9.8.2.3.1.1.1.1.1.1.1*. |
| `VIRTUAL_BAND` | `WidgetsVirtualBand` **1** | `{ OVERSCAN = 120 }`, the px drawn past each edge of the viewport by default. Read-only in effect. |
| `LineChart(parent, opts)` | `WidgetsLineChart` **1** (`opts.pxPerPoint` **Since 2**; clipping and the hover re-sync **Since 3**; `opts.owner` and `colorIndex` **Since 4**) | Builds one pooled line chart, a `Frame` parented to `parent`. Returns the chart. See *The line chart*. |
| `Autocomplete(editBox, opts)` | `WidgetsAutocomplete` **1** (re-hook on every call, floored `maxRows` **Since 2**; `opts.owner` **Since 4**; row icons cropped and an owned list's edged **Since 7**) | Hangs a suggestion list under `editBox`. Returns a handle, or `nil` with no client, a box that cannot be hooked, or no `opts.provider`. See *The autocomplete*. |
| `AUTOCOMPLETE` | `WidgetsAutocomplete` **1** | The list's chrome and timing constants. See *The autocomplete*. |
| `MODULES` | 1 | `{ Widgets = <minor> }` — the live minor, and the value that picks this document. |

### `Dropdown(parent, width, opts)`

`opts` is optional; every field inside it is optional too, and each has an explicit fallback:

| `opts` field | Since | Meaning | Fallback with no value |
|---|---|---|---|
| `chevron` | 1 | Resolved texture path for the collapsed button's ▼ affordance. | An owned dropdown's Ka0s `chevron-down` (Widgets 18), else `Interface\Buttons\Arrow-Down-Up` (Blizzard's own arrow) |
| `check` | 1 | Resolved texture path for the tick a multi-select row draws in front of a selected value. Built per dropdown into inline `\|T…:0\|t ` markup and stored on `dd.__check`; an owned dropdown with no host art builds it again on each skin change (Widgets 20). | An owned dropdown's Ka0s `confirm` in `icon.hot` (Widgets 18), else `Interface\Buttons\UI-CheckBox-Check` |
| `owner` | **16** | A registered skin owner (an addon folder name): the button, and the shared menu each time this dropdown opens it, wear that owner's skin, the menu's rows in its body face from 17. See *Skin owners*. | Today's flat skin; an unregistered name is the same. |
| `panel` | **17** | `true`: the dropdown sits on its owner's settings page, so while the owner ignores its settings panel the button is given back and the menu opens owner-less, live. | A window's dropdown: it keeps the skin. |
| `glyphFont` | 1 | Resolved font path for the optional leading glyph a row may carry (`opt.glyph`); on an owned menu the skin's `font.mono` goes over it (Widgets 19). **A precondition for any option carrying `glyph`** — see *Behavior a host must know* below. | No glyph column is drawn at all: the glyph `FontString` is hidden on every row regardless of whether that row's option has a `glyph`. |

### `CloseMenu()`

Takes no arguments and returns nothing. **A host cannot do this itself**: the popup is a
process-wide singleton, built lazily by the first dropdown any addon in the process opens and
parented to `UIParent`, not to any one host's frame — it outlives every window that ever opened it,
and no host holds a reference to it. Call it from every place a host closes its own window by a
route that is not a click on the dropdown — an `OnHide` handler, an Escape binding, a slash command
that hides the frame — so the shared menu never outlives the window it dropped from.

## Option rows

Every row handed to `dd:SetOptions` is a table. `value` and `label` are expected; the rest are
optional and each is inert when absent.

| Field | Since | Meaning |
|---|---|---|
| `value` | 1 | What this row selects. For an ordinary row it is also what lands in `_selected` (multi) or `_value` (single). The sentinel `"all"` is special-cased by `ToggleSelected` and `UpdateMultiLabel`. |
| `label` | 1 | The row's text, and the collapsed button's text when this row is the single selection. Inline `\|T…\|t` texture markup is allowed and is measured — a class icon folded into a label is the supported way to put art on a row. |
| `color` | 1 | `{ r, g, b }`. The row's text color when the row is not selected; a selected row is gold regardless (in every skin since `WidgetsDropdown` 4; the skin's `menu.textSel` only where the gold sits under 20 CIEDE2000 off `menu.text`). |
| `glyph` | 1 | A single character drawn in a leading column, in `opts.glyphFont`. **Requires `opts.glyphFont`** — see *Behavior a host must know*. |
| `isActive` | **4** | `function(dd) → boolean`. When present it decides this row's highlight **instead of** the selection set, and its label becomes the collapsed button's label while it reports true. A row that selects something other than its own value has no other way to report itself active. Called on every paint and on every label refresh, so it must be cheap and must not mutate the dropdown. |

## Instance methods

Every method below is a member of the frame `Dropdown` returns, and every one of them has
existed since minor 1. Behavior added to a method at a later minor is marked in that method's own
row rather than by a `Since` column.

| Method | Parameters | Meaning |
|---|---|---|
| `dd:SetOptions(opts)` | `opts` — array of `{ value, label, glyph?, color?, isActive? }` rows | Sets the row list the popup menu populates from. If the dropdown is in multi-select mode, also refreshes the collapsed button's summary label. |
| `dd:SetValue(v, label)` | `v` — the value to store; `label` — text to show on the collapsed button | Single-select only. Stores `v` on `dd._value` and sets the collapsed button's text to `label` (or blank if `label` is nil). Does not consult `_options`. |
| `dd:SelectValue(v)` | `v` — a value expected to appear in the current `_options` | Single-select only. Looks `v` up in `_options` and calls `SetValue` with the matching row's own label; if no row matches, calls `SetValue(v, tostring(v))`. |
| `dd:SetMulti(on)` | `on` — truthy/falsy | Switches the dropdown between single-select (falsy) and multi-select (truthy). Stored as the boolean `dd.multi`. |
| `dd:SetSelected(set)` | `set` — a table of `value = true` pairs, or any non-table (treated as empty) | Multi-select only. Replaces `dd._selected` with a fresh copy of the truthy keys in `set`, then refreshes the collapsed label. |
| `dd:ToggleSelected(value)` | `value` — one option's value, or the sentinel `"all"` | Multi-select only. A value with a handler in `dd.presets` has that handler run instead (**since 4**, and asked before the sentinel); otherwise `"all"` clears the whole selection (the empty set *is* "All") and any other value toggles its membership in `dd._selected`. Refreshes the collapsed label. |
| `dd:UpdateMultiLabel()` | — | Multi-select only. Recomputes the collapsed button's summary text. **Since 4**: the label of the first option whose `isActive` reports true, if any; otherwise the `"all"` row's own label when nothing is picked, the one picked value's label when exactly one is picked, or `"<Prefix>: N selected"` (the prefix is the `"all"` row's label, up to its first `:`) otherwise — counting **every value in `_selected`**, labeled from its option row when there is one and from the raw value when there is not. Called automatically by the methods above; a host that mutates `_selected` directly must call it explicitly. |

## `dd.onSelect` / `dd.onMultiSelect`

Both are plain fields on the dropdown frame, unset by default — a host wires either or both after
building the dropdown:

| Field | Since | Called | Signature |
|---|---|---|---|
| `dd.onSelect` | 1 | Single-select only, after a row click sets the value and the menu closes. | `function(value)` |
| `dd.onMultiSelect` | 1 | Multi-select only, after a row click toggles membership; the menu stays open. | `function(selectedSet)` — the live `dd._selected` table, `value = true` for every chosen row |

## Fields a host may read, and one it may write

| Field | Since | Meaning |
|---|---|---|
| `dd.text` | 1 | The collapsed button's label `FontString`. Read-only from outside; written by `SetValue` / `UpdateMultiLabel`. |
| `dd.arrow` | 1 | The ▼ affordance `Texture`. Kept for the out-of-game art suite; nothing at runtime reads it back. |
| `dd._value` | 1 | Single-select only. The currently stored value, or nil before one is set. |
| `dd._selected` | 1 | Multi-select only. The live selection set, `value = true` for each chosen row. Empty means "All". |
| `dd.multi` | 1 | Boolean, set by `SetMulti`. Whether this dropdown is in multi-select mode. |
| `dd.presets` | **4** | Writable by the host: `{ [value] = function(dd) end }`. A value with a handler has that handler run by `ToggleSelected` in place of the toggle; the handler owns `dd._selected` and is responsible for writing it. Unset by default. It is a field rather than an `opts` entry because the closure it carries usually needs the dropdown the host is still in the middle of building. |

## `__`-prefixed instance fields are INTERNAL

`dd.__check` and `dd.__glyphFont` are implementation state, not contract. This library's own test
suite reads them, because a suite pinning behavior needs some seam to pin it through — but that is
the suite exercising its own library from the inside, not a precedent for a host. **A host may not
read or write a `__`-prefixed field on a dropdown.** This major has no deprecation mechanism: once
published, a field that a host has come to depend on cannot be removed or reshaped without breaking
someone silently. Keeping the internal/contract line explicit here is what keeps the surface above
this line — and only that surface — permanent.

## Behavior a host must know

- **The popup menu is a process-wide singleton.** One shared frame, built lazily on the first click
  of any dropdown in the process, drops for every dropdown built by every addon that has adopted this
  major. Exactly one dropdown is open at a time across the whole client — opening a second closes the
  first, the way a native game menu does. It outlives any one host's window, which is exactly why a
  host cannot reach it through its own frame and must call `CloseMenu()` instead — see below.
- **A host must call `CloseMenu()` from every non-click close path it has.** Because the popup does
  not belong to any one host's frame, hiding a host's window — by `OnHide`, by Escape, by a slash
  command — does not hide the menu. Without the call, closing the host window by any route other
  than a click on the dropdown leaves the menu orphaned: still shown at `FULLSCREEN_DIALOG`, floating
  over the game with nothing left to hide it. **Since version 5 the menu closes itself on a mouse
  press anywhere outside it, and that narrows the window without closing it** — a host window hidden
  by Escape or by a slash command is hidden with no click at all, so there is nothing for the menu
  to hear. The call is still required from every non-click close path.
- **The menu is clamped to the screen (since version 15).** It is anchored under the dropdown that
  opened it, and the client moves it back on screen when that anchor would put any of it off an
  edge, so a dropdown near the bottom of the screen drops a menu that may cover the dropdown itself
  rather than one that runs below the screen.
- **Rows are pooled across dropdowns, and every field is repainted on every pass.** The popup's row
  buttons are reused rather than rebuilt, and they are shared by every dropdown that has ever opened
  in this process, not just the one currently open. Every visible field of a row — its text, its
  color, its glyph, the glyph's own font — is written on every `Populate`, including the fields that
  are blank for this row's option, precisely so that nothing leaks from whichever dropdown last
  painted that pooled row button.
- **A preset row's own value never enters the selection.** `dd.presets[value]` runs *instead of*
  the toggle, so unless the handler puts it there, the row's value is not in `_selected` afterwards
  — which is why such a row needs `isActive` to light up and why its label, not the selection
  count, is what the collapsed button shows. The two seams are independent and each is useful
  alone: a row may report itself active without being a preset (a synthetic "everything matching
  the search" row), and a preset may run without lighting up.
- **The glyph column is absent unless `opts.glyphFont` is given.** Without a face to draw it in, an
  option's `glyph` is silently dropped: the glyph `FontString` stays hidden — it keeps the font
  template it was built with, so nothing raises — and the row's label
  starts at the plain margin rather than indented past a glyph slot. `opts.glyphFont` is therefore a
  **precondition** for any option that will carry `glyph`, not an optional decoration — raising at
  draw time inside a UI widget would be worse than drawing one column less, and this library carries
  no printer to warn a host through. A host that wants glyphed rows must supply the face; a host that
  never sets `glyph` on any option needs never know the field exists.

## The copy window

`Widgets.CopyWindow(descriptor)` answers a **handle**, not a frame. Nothing is created until the
first `Show`, because a host builds this at file load and most sessions never open it.

It answers `nil` in two cases: with no `CreateFrame` (a host with no UI loaded at all), and with a
descriptor that is not a table or carries no string `addonName`. The name is required rather than
optional because the close control — `Core.MakeCloseButton` by default, or whatever `makeCloseButton`
names since version 7 — resolves the collection's own art out of the *consuming addon's* folder, and
a vendored copy cannot know which folder it sits in. That is the same bargain
`LibKa0s-Media-1.0` already strikes, and it is why `addonName` is handed to the close-control
builder as its third argument rather than assumed by it.

### The descriptor

Every field but `addonName` is optional, and the descriptor a host passes is never mutated — the
defaults are filled into a copy.

| Field | Since | Meaning | Default |
|---|---|---|---|
| `addonName` | 6 | **Required.** The consuming addon's name, used to resolve the close control's art. From 16 it is also the skin owner when that addon registered one: the window, its scroll bar, its dense fill and its close control wear that owner's skin (*Skin owners*), unless `applySkin` is given. | — |
| `name` | 6 | The frame's **global** name. It is what goes into `UISpecialFrames`, so it must be unique across the client. | `"<addonName>CopyWindow"` |
| `width` / `height` | 6 | Frame size in px: the size the window opens at. Resizable from 11, down to 240 × 140 (or this size, where smaller) and up to `UIParent`'s size, for the session only. | `640` / `420` |
| `title` | 6 | The title-bar text. | `"Export"` |
| `font` | 6 | A resolved **font path** for the `EditBox`. Not a LibSharedMedia name — `SetFont` does not take one — and a CSV is columns of digits that line up only in a fixed-width face. | Unset: the `EditBox` keeps the client's default face |
| `fontSize` | 6 | Point size, applied only when `font` is given. | `10` |
| `editWidth` | 6 | Fallback `EditBox` width, used when the scroll frame cannot report one. | `width - 50` |
| `applySkin` | 6 | `function(frame)`. Runs **instead of** `Core.ApplySkin` for hosts that skin their own way. | Unset: `Core.ApplySkin` is used when Core offers it |
| `backdrop` | 6 | `{ r, g, b, a }` applied after the skin, on an owner-less window: a skinned one wears `win.bgDense` (CopyWindow 3). Denser than the shared skin on purpose: this frame is a wall of small text, and the world bleeding through costs legibility. | `{ 0.06, 0.06, 0.08, 0.95 }` |
| `anchorTo` | 6 | `function() → frame\|nil`. Consulted on **every** `Show`, never once at build, so the popup follows a window the user has since dragged. A frame that is not shown, or a `nil`, anchors to `UIParent` instead. | Unset: always centered on `UIParent` |
| `scrollName` | **7** | A **global** name for the window's `ScrollFrame`. `UIPanelScrollFrameTemplate` derives its scrollbar children's names from their parent's, so naming the scroll frame is what makes those children findable and skinnable; leaving it anonymous leaves them unnamed. Must be unique across the client, like `name`. | Unset: the scroll frame is anonymous, exactly as at version 6 |
| `makeCloseButton` | **7** | `function(parent, onClick, addonName) → button\|nil`. Builds the title bar's close control. What it returns is anchored to the bar's right edge; a `nil` return draws no control. Present because `LibKa0s-DebugLog-1.0` has published this field on its own descriptor since its minor 4, for both of its windows. | `Core.MakeCloseButton`, when Core offers it |

**Consumer census, v1.67.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these:

- `backdrop`: no consumer as of v1.67.0, kept because `CopyWindow` defaults to Core's skin; the field is the escape hatch for an owner-less window.
- `makeCloseButton`: no consumer as of v1.67.0, kept because DebugLog forwards its own `makeCloseButton` here so that published contract did not narrow (Widgets minor 7).
- `scrollName`: no consumer as of v1.67.0, kept because DebugLog passes it from inside the library, so the copy window keeps its `<name>DebugCopyScroll` global.

### The handle

| Method | Meaning |
|---|---|
| `win:Show(text[, marker])` (`marker` **Since `WidgetsCopyWindow` 10**) | With a `marker`, or after one, shows, changes or hides the marker strip; then re-anchors, sizes the box, sets `text` (or `""`), sends the cursor to the top, shows the frame, focuses and selects. Builds the frame on first call. Returns the frame. |
| `win:Hide()` | Hides the frame if one has been built. A no-op before the first `Show`. |
| `win:GetText()` | The `EditBox`'s current text, or `nil` before the frame exists. |
| `win:GetFrame()` | The frame, **building it if this is the first call**. The escape hatch for a host that needs to reposition or re-parent it. |

### Behavior a host must know

- **The order inside `Show` is load-bearing**: width, then text, then cursor, then show, then focus,
  then highlight. Highlighting before the frame is shown selects nothing, and focusing before the
  text is set leaves the cursor wherever the last export left it. All four hand-rolled copies had
  found this out separately.
- **The frame is built once and reused.** Frames are never destroyed in WoW, so a modal rebuilt per
  open leaks one frame per open for the life of the session.
- **Esc closes it, via `UISpecialFrames`.** The frame's `name` is appended to that list at build,
  guarded on the list actually being a table, so `name` must be globally unique.
- **It sits at `FULLSCREEN` strata**, above the `DIALOG`-strata modal that usually opens it, so the
  modal stays visible underneath and "copy this, then pick a different set" is one trip.
- **Nothing is written back.** The `EditBox` is not read-only in the client's sense — a player can
  type into it — but the handle never consults what they typed, and the next `Show` overwrites it.
- **The scroll frame is anonymous unless `scrollName` says otherwise.** Its scrollbar, and that
  scrollbar's up and down buttons, take their names from it, so with no `scrollName` none of them
  has a name for a skin or a `_G` lookup to reach. A host that never asks for one loses nothing it
  had — which is why the field defaults to absent rather than to a name derived from `name`.
- **The close control is resolved when the frame is built, not at file load.** `makeCloseButton`, or
  `Core.MakeCloseButton` when the host names none, is looked up on the first `Show`, because
  `MakeCloseButton` itself resolves Media at call time and one rule about when the payload is
  resolvable is easier to keep than two.

## The search box

**`Widgets.lua`, minor 13; `WidgetsSearchBox.lua` from Widgets 34 (minor 1), with the clear mark.** The flat filter-bar search box: an `EditBox` (built from
`BackdropTemplate` when the client has it) in the dropdown's skin, 20px tall, the
`GameFontHighlightSmall` face, auto focus off.

### `SearchBox(parent, width, opts)`

| Parameter | Meaning |
|---|---|
| `parent` | The frame to parent it to. |
| `width` | The box's width, set **only when it is a number**. Pass `nil` when the host anchors both edges (LootHistory and DropWatcher do). |
| `opts` | Optional. Eight fields, each optional: the three of version 13, `owner` (16), `panel` (17), and `clear`, `clearTip` and `debounce` (`WidgetsSearchBox` 1). |

| `opts` field | Since | Meaning | With no value |
|---|---|---|---|
| `hint` | 13 | The gray text shown while the box is empty. | An empty hint. |
| `icon` | 13 | A resolved texture path or a fileID, drawn as an 11x11 mark at the box's left edge (+5px), tinted 0.7, 0.7, 0.72. **Host-passed**: `Widgets.lua` cannot call `LibKa0s-Media-1.0` (see *Why it takes no dependency* above), so a host that passes a Media icon declares that icon's name on its `LibKa0s icons:` line. It adds nothing to the set the library draws itself, `VendorSync.LIBRARY_MARKS`. Any other type is ignored. | No icon; `box.icon` is `nil`. |
| `onChange` | 13 | `function(text, box)`, called once per text change, after the hint is toggled. `text` is the box's text, `""` when the client answers `nil`. From `WidgetsSearchBox` 1 a **typed** change waits for `debounce` and runs once a burst with the text then; Enter, the clear mark and a change that is not typing (`SetText`) run at once. | Nothing is called. |
| `owner` | **16** | A registered skin owner: the box, its hint, its focus line and its icon wear that owner's skin, painted after the five scripts are set so the facade's focus hooks run after them. See *Skin owners*. | The flat skin; an unregistered name is the same. |
| `panel` | **17** | `true`: the box sits on its owner's settings page, so while the owner ignores its settings panel the box, its hint, its focus line and its icon are the flat skin's, live. From `WidgetsSearchBox` 1 a panel box also draws no clear mark. | A window's box: it keeps the skin, and carries the clear mark. |
| `clear` | `WidgetsSearchBox` **1** | `false`: no clear mark (a host that keeps a clear control of its own). `true`: the mark even with `panel = true` (a companion window over a settings page). Any other value is the default. | The clear mark (absent with `panel = true`). |
| `clearTip` | `WidgetsSearchBox` **1** | The clear mark's tooltip words. | `SEARCH_STRINGS.CLEAR_TIP`, "Clear". |
| `debounce` | `WidgetsSearchBox` **1** | Seconds typed text waits before `onChange`, re-armed by each key; `0` or less runs `onChange` on every key. Not a number: the default. | `SEARCH_BOX.DEBOUNCE`, 0.15. |

### What it builds

| Field or script | Meaning |
|---|---|
| Skin | Fill 0.1, 0.1, 0.12, 0.9 and line 0.24, 0.24, 0.27, 0.9, the dropdown's, from the one file-local `SKIN` both read. |
| Text insets | Left 21 with an icon, else 6; right 6, and 20 while the clear mark shows; top and bottom 0. |
| `box.hint` | A `FontString` (`GameFontDisableSmall`) at the text inset, holding `opts.hint` or `""`. Shown exactly when the box's text is `""` (a `nil` text counts as `""`). |
| `box.icon` | The icon `Texture` (`ARTWORK`), or `nil` with no icon. |
| `box.clear` | `WidgetsSearchBox` **1**: the clear mark's `Button`, built hidden, with `.icon` (the owner's `close` art) or `.label` (the `x`); `nil` with `panel = true` (unless `clear = true`) or `clear = false`. See *What changed at version 34.4.7.19.3.8.8.9.7.2.3.1.1.1.1.1*. |
| `OnTextChanged` | Toggles the hint and the clear mark (and the right inset with it), then calls `opts.onChange(text, box)`: at once, or for a typed change (`userInput` true) once `debounce` after the last key (`WidgetsSearchBox` 1). |
| `OnEscapePressed` | `ClearFocus`. |
| `OnEnterPressed` | Runs a pending typed change (`SearchFlush`), then `ClearFocus`. |
| `OnEditFocusGained` | Paints the border the **gold focus line**, 1, 0.82, 0, 0.9. |
| `OnEditFocusLost` | Runs a pending typed change (`SearchFlush`, `PL-LK-R2`), then paints the border back to the line color. |

### Behavior a host must know

- **Extend with `HookScript`, never `SetScript`.** The constructor sets the five scripts above, and the clear mark's `OnClick`, `OnEnter` and `OnLeave`; a
  host `SetScript` on any of them replaces the widget's handler and loses the hint, the focus
  line or the key release with it. A hook runs after the widget's handler and keeps it.
- **There are no setters.** A host that changes the hint writes `box.hint:SetText(...)` directly
  (DropWatcher does, from its filter bar's anchor and its compact chrome). Width and anchors are
  the host's, as on any frame.
- **`lib.Autocomplete(box, ...)` composes after construction.** The autocomplete hooks the box's
  scripts, so it keeps the search box's own handlers; build the box first, then hang the list.
- **`onChange` is debounced while typed** (`WidgetsSearchBox` 1). A host that keeps its own state
  of the search and redraws the box from it calls `SearchFlush(box)` first, or what was typed in
  the last 0.15 s is written back over. A host hook on `OnTextChanged` runs on every key.
- **The icon is the host's to declare.** See `opts.icon` above.

## The test-mode strip

**`Widgets.lua`, minor 13** (#48), **with its simulation flavor at minor 14**: the mode strip (test
mode or a simulation). A full-width band a window lays between its chrome and its data, saying the
data under it is not real. It draws itself and nothing else: the host decides when it
shows and what it says. **From 27 it can place itself** (`opts.dock`, *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*), and the standard requires that placement; an undocked strip is placed by the host, as below.

### `TestStrip(parent, opts)`

| Parameter | Meaning |
|---|---|
| `parent` | The frame to parent it to. |
| `opts` | Optional; anything that is not a table counts as none. Every field optional; the dock fields (**Since 27**: `dock`, `titleBar`, `window`, `inset`, `onOffset`, `target`, `gap`, `clear`; **Since 31**: `handle`, with `dock = "anchor"`) are `DockTestStrip`'s spec. |

| `opts` field | Since | Meaning | With no value |
|---|---|---|---|
| `text` | 13 | The host's **localized** line, set once at birth. Later changes go through `strip.text:SetText`. Anything that is not a string counts as none. | `""`. |
| `icon` | 13 | A resolved texture path or a fileID, drawn as a 12x12 mark at the strip's left edge (+6px), the same for both kinds. **Host-passed**: the adopters pass their own `NS.Icon("info")`, so `info` is a **host-declared** icon, declared on each adopter's `LibKa0s icons:` line. The set the library draws itself is `VendorSync.LIBRARY_MARKS`, which names `info` too, so every host declares it from kit revision 48. Any other type is ignored. There is no fallback. | No mark; the text starts at the strip's left edge (+6px). |
| `kind` | **14** | `"test"` or `"sim"`: which flavor, read once at birth. Exactly `"sim"` gives the simulation cyan; anything else (a non-string, `"Sim"`, `"preview"`) is `"test"`. | `"test"`, the amber. |
| `owner` | **16** | A registered skin owner: the wash is that skin's `strip.test` / `strip.sim`. The meaning colors stay the library's; a skin changes only their legibility. From **17** the line is `text.accent` in the skin's body face (`S.Text`), so *Ignore fonts* gives it its template's face back. | The library's two fills. |
| `panel` | **17** | `true`: the strip sits on its owner's settings page, so while the owner ignores its settings panel the wash is the library's fill and the line its template's, live. | A window's strip: it keeps the skin. |
| `sim` | **21** | A `LibKa0s-Sim-1.0` instance. A right-click on the strip opens `ContextMenu` at the pointer with **End sim** (`sim:Stop("stop")`), **Step** (when the instance has steps) and **Restart** (when it offers `Restart`), each only while `sim:IsActive()`. The library ends the sim; the host writes nothing else. | No menu from this field. |
| `onEnd` | **21** | `function()`: the host's end of the mode, for a test mode the library cannot see. It is the menu's **End test** (**End sim** on a sim strip) and wins over the instance's `Stop`. | No End row from this field. |
| `L` | **21** | `{ END_TEST, END_SIM, STEP, RESTART }`: localized menu labels. | English. |

A strip given neither `sim` nor `onEnd` takes no mouse, exactly as before.

### `lib.TEST_STRIP`

| Field | Value | Meaning |
|---|---|---|
| `HEIGHT` | 18 | The strip's height at birth. A host anchors the strip and pushes its body down around this figure, adding its own gaps (DropWatcher and the other adopters leave 2px above and below). The constructor reads a file-local, so writing this field moves no strip. |

There is no `RESERVE` member: the gaps are host layout.

### What it builds

| Field | Meaning |
|---|---|
| The strip | A bare `Frame`, **born hidden and unanchored** (no point at all), `HEIGHT` tall. The mouse is **never** enabled by the constructor. |
| `strip.text` | **Public.** A `FontString`, `OVERLAY`, from `GameFontNormalSmall` (gold); LEFT at the mark's RIGHT +6 (or the strip's LEFT +6 with no mark), RIGHT at the strip's RIGHT -6, `JustifyH("LEFT")`, word wrap **off**, so a long line truncates with an ellipsis. |
| `strip.kind` | **Public, read-only** (**Since 14**). `"test"` or `"sim"`, set once at birth. Writing it repaints nothing. |
| `strip.__fill` | **Internal**, not contract. The `BACKGROUND` texture over all points: for `test`, amber 1, 0.65, 0.15 at 0.12 (DropWatcher's `C.TONE.warn` at 12%); for `sim`, cyan 0.35, 0.80, 1.00 at 0.12 (the collection's simulation cyan, DropWatcher's `TB.SIM_TONE` and LootHistory's `SIM_MARK`, at 12%). |
| `strip.__icon` | **Internal**, not contract. The mark's `ARTWORK` texture, or `nil` with no icon. |

The public surface is exactly the constructor, `TEST_STRIP.HEIGHT`, `strip.text` and `strip.kind`.
The strip has no methods.

### Behavior a host must know

- **Birth-only.** After the constructor returns, the strip never anchors, shows, hides,
  re-measures, or changes its height or its text's anchors. A host's later `strip:SetHeight(h)`,
  `strip.text:SetWordWrap(true)` and `strip.text:SetText(...)` stick; DropWatcher's compact
  two-line variant relies on exactly that, and stays host-side.
- **The host places it.** Anchor it under the chrome, `Show` it while test mode is on and `Hide` it
  when it is off, and push the body down by `TEST_STRIP.HEIGHT` plus the host's own gaps while it
  shows. A host that lays out from config only (MultiMeters) can, because the height is a constant.
- **Both modes, two strips.** A window that marks test mode and a simulation builds one strip of
  each kind at the same anchor and shows the one in force. There is no recolor: `strip.kind` is set
  once at birth.
- **A tooltip is the host's.** Enable the mouse and `HookScript("OnEnter")` / `("OnLeave")` with the
  host's own renderer. A host that wants none leaves the strip mouse-transparent.
- **Declare `info`.** See `opts.icon` above.

### What it deliberately is not

Each of these is recorded in `Widgets.lua`'s header, with one re-check trigger for all of them: *a
consumer needs a different color, a tooltip renderer or a measured height with the same semantics as
another.*

- **No tooltip option** — three hosts draw tooltips three ways, and one wants none.
- **No color option** — the sameness across adopters is the point of promoting it. The two fixed
  flavors (`test`, `sim`) are the library's; a host cannot pass a color.
- **No `ModeStrip` alias and no `SetKind`** — a second name for one function, and a recolor that
  would break the birth-only contract. Re-check trigger: a third kind is asked for.
- **No wrap, no measuring, no `Height()`** — one host wraps, and one must never measure.
- **No test-mode state** — the strip never reads test mode.
- **No placement and no body shift** — that was host layout until 27, when the docking (`opts.dock`, `DockTestStrip`) made it the library's, on the owner's 2026-11-15 ruling.
- **No icon fallback** — no icon is a valid, tested state.

## Known and intentional absences

Inside a frozen `-1.0` major, anything added is permanent — so what is *not* here at version 7 is a
decision, not an oversight, and every one of these is reachable later without a major bump:

- **A per-row disable arrived at minor 21** (`disabled`, *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*). An `isActive` predicate still only reports a state.
- **No setters to restyle a dropdown after it is built.** `chevron`, `check` and `glyphFont` are
  read once, at construction, from `opts`; there is no `dd:SetChevron(...)` or equivalent to change
  them on a live instance.
- **No "is the menu open" query.** `CloseMenu()` is a command, not a toggle, and neither shipped
  consumer needs to ask the question before issuing it — a query added on spec ahead of a caller is
  a surface nobody has tested.
- **No search box inside the dropdown's menu.** The filter bar's search box beside the dropdown is
  `SearchBox` (**Since 13**); the menu itself still has no filter field.
- **No keyboard navigation.**
- **No scrolling for a long option list** — every row in `_options` gets a row in the menu, and the
  menu grows to fit them.
- **Sub-menus arrived at minor 23**, for `W.ContextMenu` only (*What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*). A dropdown's menu still has none: its rows are its values.
- **No "save to file" on the copy window**, because the client has no file I/O — Ctrl+C is the
  whole mechanism.
- **No `win:Destroy()`.** Frames are not destroyable in WoW; a handle whose frame is built stays
  built for the session.

None of these is wanted by either shipped consumer, and a widget that grows features nobody asked for
is a widget whose degraded behavior nobody has tested.

## What is not here

The absences above are features this major's shipped members leave out. This section records the
controls that were proposed as members of their own and rejected, as `library-stack-§7` asks, with
`Widgets.lua`'s header carrying the short form. A row is reopened when its trigger fires, not
before.

| Rejected ([LibKa0s#52](https://github.com/tusharsaxena/LibKa0s/issues/52), 2026-10-22) | Consumers counted | Why | Re-check trigger |
|---|---|---|---|
| `W.Checkbox` — a flat 14px check button in the dropdown's skin | **0**. DropWatcher's only flat checkbox was deleted five hours after it was built (commit `c6871a6`, its three window toggles became multi-select `Dropdown` values), and LootHistory's only checkbox is an AceGUI one in its options panel. PremadeGroupsFilterExtension builds `UICheckButtonTemplate` on purpose to match the panel it extends and must not adopt. No other roster window has a check button. | Bar 1 fails with no consumer, and bar 3 with it: the one instance lasted five hours before both repos independently moved to a multi-select `Dropdown`, which this major already ships. A member added on speculation is surface the library keeps forever. | A second addon hand-builds a flat checkbox: two standalone windows (not AceGUI panels) each need an on/off control beside a `Dropdown` that cannot reasonably be a multi-select value, with the same tick-and-label semantics. |
| A published flat skin — the file-local `SKIN` table exported, or a `FlatSkin(frame)` applier — **deferred** | About **5** sites repaint the same backdrop by hand (LootHistory's and BankLedger's bar buttons, two DropWatcher frames, MultiMeters' whisper row), but MultiMeters themes its copy through its own skin colors, so the semantics are mixed. | Sharing the values inside `Widgets.lua` was enough for the search box. An applier is four lines of backdrop calls: the high-frequency, low-content shape `library-stack-§7` keeps inline, and theming is a plausible divergence this year (bar 3). The real candidate behind it, a flat bar button shared by LootHistory and BankLedger, was not what #52 asked and has not been through the bars. | A third flat control outside `Widgets.lua` copies the literals, or a separate issue nominates a flat bar button with LootHistory's and BankLedger's bar buttons plus a third window as consumers. |

## The reorderable list

In `LibKa0s/WidgetsReorder.lua` from 12.1.3. `ReorderList(opts)` returns a **controller for one render**. It holds the rows of the pass that
built it, so a repaint builds a new one — and `Cancel()` on the old one is what stops a drag
outliving the list it was describing.

### `opts`

Every field is optional except the ones a working list needs.

| Field | Meaning | Fallback |
|---|---|---|
| `stride` | Row top to next row top, in pixels. The drop target is **arithmetic on this**, never a hit test, so nothing depends on the rows having been laid out yet, on the scroll position, or on a layout pass having finished — all three of which are true at different moments during a drag. | `30` |
| `onMove` | `function(from, to)`. Called **once** when a drag lands somewhere new. Never called for a drag that lands where it started, because that would have the host rewrite its list and repaint for no change. | no callback; the drag is inert |
| `boundary` | How many rows are in the **first** group. `nil` or `0` means one flat list. With a boundary, a row may not be dragged out of its own group — the drop clamps at the divide. | `nil`, one flat list |
| `handleIcon` | Resolved texture path for the handle art. A vendored copy cannot know which addon folder it sits in, so art arrives as a parameter — the same reason `chevron` and `check` do. | `Interface\Buttons\UI-SortArrow` |
| `handleSize` | The handle's hit width. Its height is the row's. **The default moved at minor 9** — 30 is the gutter every list in the collection gives its handle, and MultiMeters was already passing it by hand. | `lib.ROW_BOX.HANDLE_W`, **30** |
| `handleInset` | Pixels from the parent's left edge. | `0` |
| `handleColor` | `{ r, g, b }` for the handle at rest. | a neutral gray, `{ 0.7, 0.7, 0.7 }` |
| `handleHoverColor` | `{ r, g, b }` under the pointer. A host whose list has its own palette says so; one that says nothing matches every other list in the collection. | gold, `{ 1, 0.82, 0 }` |
| `handleTooltip` | One line shown on hover, e.g. "Drag to reorder". From Reorder 3 a skinned list draws it in its owner's `gtip.value` (white in all nine skins), read from the list's palette; an unskinned one in white, as before. | no tooltip at all |
| `iconSize` | The art drawn inside the handle. | `16` |
| `rowBox` | **New at 9.** `false` suppresses the bounded box behind every row. Defaults **ON**: the box is half of what makes a list read as blocks you can pick up, and a host that draws its own has to say so — and should instead delete its own, or the two fills stack. Its four edges are `lib.ROW_BOX.EDGE_SIZE` physical pixels at any UI scale (**Since `WidgetsReorder` 6**; UI units before it). | `true` |
| `rowBoxInset` | **New at 9.** Pixels the box is inset from the row frame's edges. | `0` |
| `lineColor` | `{ r, g, b, a }` for the insertion line. | gold, `{ 1, 0.82, 0, 0.9 }` |
| `owner` | **New at Reorder 2.** A registered skin owner: the row boxes, the handle's two tints, the insertion line and the ghost take that owner's skin wherever the options above are absent (*Skin owners*). From Reorder 3, not while the owner ignores its settings panel, unless `panel` is `false`. | the defaults above |
| `panel` | **New at Reorder 3.** `false`: the list is on a window, so it keeps its owner's skin while the owner ignores its settings panel. | a settings page: the defaults above while that switch is on |
| `debug` | `function(fmt, ...)`, called on grab and on drop. | no logging |

### Controller methods

| Method | Meaning |
|---|---|
| `AddRow(frame, spec)` | Registers one row, **in display order** — the index is the call order. Creates the handle as a child of `spec.parent or frame`, anchored `LEFT`, and returns it so the host may re-anchor it. |
| `Finish(container)` | Names the frame the insertion line lives on during a drag — normally the scroll's content frame, or whatever the rows share as a parent. Call once, after the rows. **Builds nothing and returns nothing from 10**: the line is taken when a drag starts and given back when it ends. |
| `Cancel()` | Stops any drag in flight, puts the chrome away, and **gives every handle and every row box back**. Idempotent. **A host must call this before it renders anything** — see below. |
| `IsDragging()` | **Since `WidgetsReorder` 8.** `true` and the carried row's index while a drag is in flight, else `false`. The documented read; `list.dragging` is its internal alias. |

`spec` on `AddRow`, all optional: `ghostText`, `ghostIcon`, `ghostIconColor`, `ghostTextColor`,
`height`, `parent`, `draggable`, and **`dimmed`** (new at 9).

**`draggable = false` registers the row with no handle.** It still counts for indices and still
anchors the insertion line — it is a place a drag can *land*, not one a drag can start from. Use it
for rows that have an order nothing can act on.

**`dimmed = true` paints that row's box in the muted variant**, for a row that is present but inert —
MultiMeters' hidden columns, LootHistory's sources it is not collecting. The box is drawn for **every**
registered row, draggable or not, and before the handle: a row you cannot pick up is still one of the
blocks the list is made of, and a stack where only some rows have an edge reads as a rendering fault
rather than as a rule.

### Behavior a host must know

**The library owns its handles and its row boxes, and `Cancel()` must run before the host renders anything.** Both come from free lists here and are parented to the host's frame only while live; `Cancel()` hides, unanchors and reparents them away in one step, through one shared reclaim so neither can be forgotten without the other.

They are **not** cached on the host's frames, and that distinction cost a release. Both consumers hand over containers their UI framework pools — and AceGUI's pool is process-wide, so a released container goes to whatever asks next. A handle left parented and shown turned up on an unrelated part of the page: on a *Drag to action bar* row, on an ID entry box, on a dropdown. A frame's identity is not the host's to lend, so a cache keyed on it is a cache keyed on nothing.

The same reasoning fixes the timing: a `Cancel()` that runs after the page has begun rebuilding runs after some other widget may already hold the frame. **Cancel at the very top of the render, before the first `AceGUI:Create`.**

**Nothing about a drag closes over anything.** Both shipped consumers hand over a frame
their UI framework *pools*, so `AddRow` caches the handle on it and re-points it rather than building
a new one. It also reads `handle.__row` at fire time, and `beginDrag`/`finishDrag` reach the
controller through `row.list` rather than closing over it. **All three are needed.** A handle built
fresh each render piles up on a recycled frame; one that closes over its row drives the wrong row;
one that closes over its *controller* drives a controller that was `Cancel()`led on the last render
— and that last one is a drag that works exactly once and then freezes, while still passing a test
written against the first two.

**The handle is the library's, deliberately.** It is what a player has to recognize as "drag me",
and a collection whose lists each invented their own affordance would defeat the point of sharing
this. The host still decides where it sits and how big it is; it does not decide what it is.

**Only the handle starts a drag.** Rows in these lists carry other controls — a remove button, a
score button, a toggle glyph — and a row that was draggable anywhere would swallow presses aimed at
those. They sit a few pixels apart.

**Every input path can start the drag and every path can end it.** `OnMouseDown` and `OnDragStart`
both begin it; `OnMouseUp`, `OnDragStop` and a poll of `IsMouseButtonDown` all end it. Both helpers
are idempotent, so whichever order a client delivers them in, one grab begins once and completes
once. This redundancy is not belt-and-braces for its own sake: which of these a client actually
sends inside a Settings canvas turned out not to be something worth betting on, and two earlier
implementations that each picked one pair shipped a drag that did nothing at all.

**The poll may not act alone**, and it has to see the button *held* before it may act on it being
released. If `IsMouseButtonDown` is unavailable, protected, or simply not true yet on the first
frame, a poll that ended on `not held` would finish the drag with zero rows traveled — no error, no
message, and indistinguishable from a press that was never received.

**The ghost is a process-wide singleton on `UIParent`**, and from 10 it carries the drag's poll. It must escape whatever scroll frame the
list sits in to follow the cursor past the ends of the list, which a child of that scroll cannot do.
Its mouse is disabled, and that is load-bearing rather than tidy: a frame sitting under the pointer
that accepts the mouse eats the very button-release that ends the drag it is drawing.

**The insertion line is a frame carrying a texture**, not a bare texture. A texture belongs to its
own frame's draw layers, so one created on the container draws *under* every row — a parent's
`OVERLAY` still loses to a child frame. **From 10 it is the library's, from a free list, for one
drag at a time**: taken when a drag starts, parented to the container `Finish` named, painted in
that list's `lineColor`, and given back at the drop and on `Cancel()` exactly as a handle is. It is
never cached on the container, because the container is a frame the host's framework pools and a
line left on it is a line the next list handed that container inherits, color and all.

**The poll is the ghost's, never the row's.** A drag is polled from the ghost's `OnUpdate`, so this
library writes no script to any frame the host handed it. A host is free to run its own `OnUpdate`
on a row frame, and a drag leaves it where it was.

**A clamped drag still shows the line**, stopped at the divide. A drop that clamps writes nothing,
so the line stopping is the only feedback there is; without it a working clamp is indistinguishable
from a broken drag.

## The unlocked drag handle

**`lib.DragHandle(parent, spec)` → `handle` or `nil`.** A labeled strip with its marks in its far
end (left to right `?`, settings, close from DragHandle 15), shown while a movable frame is unlocked and dragged to move it. A plain constructor with
everything per-instance: AuraMaster calls it once per container and ConsumableMaster exactly once,
and nothing in the file is shared between instances but the measuring FontStrings.

It answers `nil` with no `parent`, and `nil` in a process with no `CreateFrame` — a host must be
ready for that and simply not draw a strip, the same posture every other member here takes.

### `lib.DRAG_HANDLE`

The canonical values, published for the reason `lib.ROW_BOX`'s are: a host that copies them into its
own constants file is the drift this replaces. Read them off the table.

| Field | Value | Meaning |
|---|---|---|
| `HEIGHT` | `18` | the strip's height |
| `GAP` | `2` | the gap a host leaves between the strip and the frame it moves |
| `HELP` | `8` | the mark's **art**: the texture's edge — **14 in both copies before this version** |
| `HELP_HIT` | `14` | the mark's **frame width**, the click target; the frame is the strip's full `HEIGHT` tall (**DragHandle 15**; `18` square through 14) |
| `HELP_INSET` | `6` | px from the strip's right edge to the corner mark's frame (**DragHandle 15**; `4` through 14), so the corner art sits `HELP_INSET + HELP_GUTTER = 9` px in, a window header's `PAD + (SIZE - ART) / 2` |
| `HELP_CLEAR` | `12` | px of empty space between the label's bound and the leftmost mark's art — **8 in both copies** |
| `HELP_GUTTER` | `3` | computed: `(HELP_HIT - HELP) / 2` exactly, never floored, the margin left and right of the art (`5` through DragHandle 14) |
| `RESERVE` | `29` | computed: `HELP_INSET + HELP_HIT - HELP_GUTTER + HELP_CLEAR`, what each side of the label keeps clear on a strip with the `?` alone (`6 + 14 - 3 + 12` from DragHandle 15, `4 + 18 - 5 + 12` before: the same 29) |
| `FIT_SLACK` | `2` | **Since 8.** px `Measure()` adds to the ceiled label width, so an exact fit never truncates |
| `CLOSE_GAP` | `0` | **Since 3.** px between two neighboring marks' frames; at `0` two arts sit `2 * HELP_GUTTER = 6px` apart (`10px` through DragHandle 14) |

`HELP_GUTTER` and `RESERVE` are computed at load from the four fields above them rather than typed,
so a host reading them can never be reading a stale copy of the arithmetic. `PAD` is gone: it was
`24` of "horizontal padding around the label" that in fact carried the clearance, the inset and half
the mark, and splitting it is what made the clearance changeable on its own.

`GAP` is published rather than used: the widget never places itself, so the host spends it. AuraMaster
also spends it in its clamp reach, `HEIGHT + GAP`.

### `spec`

`label` and `moveFrame` are the only required fields.

| Field | Meaning | Absent |
|---|---|---|
| `label` **(required)** | the strip's centered text, already localized | empty |
| `panel` | **DragHandle 7.** `true`: the strip sits on its owner's settings page, so while the owner ignores its settings panel it is minor 5's, live both ways. No consumer's strip does today: a drag handle is a HUD element | a HUD strip: it keeps the skin |
| `moveFrame` **(required)** | the frame `StartMoving` / `StopMovingOrSizing` are called on | the drag moves nothing |
| `owner` | **DragHandle 6.** A registered skin owner: the fill, the edge, the label and the marks' tints come from that owner's skin and follow its switches (*Skin owners*); **from DragHandle 7** the tooltip's band colors too (`gtip.title`, `gtip.value`, `gtip.footer`, read at every hover), and the label's face, the skin's body face, over `labelFont` from DragHandle 12, drawn and measured in it. Not a tooltip owner: that is `tooltipOwner`, and a tooltip descriptor's own `owner` | minor 5's colors |
| `name` | global frame name (`"KCMMacroBarHandle"`) | anonymous |
| `helpIcon` | resolved texture path for the mark, the host's `Icon("help")` | `Interface\FriendsFrame\InformationIcon` |
| `canDrag` | `function() -> boolean`, asked at `OnDragStart` | always allowed |
| `onDragStart` / `onDragStop` | called once the move has started / stopped; a host saves its position in the second | no-op |
| `onRightClick` | `function()`, the strip's right-click, on the strip and on every mark. **Since 17**, without it a strip that carries the settings mark answers a right-click with that mark's own action (`settings`, else `onSettings`, else the owner's opener); a strip with `settings = false` and none registers no click on any frame (a close mark registers its left click alone) | the settings mark's action; with `settings = false`, no right-click |
| `onClose` | **Since 3.** `function()`, called on a left click of the close mark; its presence is what builds the mark, in the strip's corner from DragHandle 15. It hides or disables the display and keeps its settings. Through 17 every host MUST pass one; **from DragHandle 18 it is optional on a HUD anchor** (lock is the close) | no close mark, never one that does nothing |
| `openSettings` | **Since 18.** `function(button)`: the gear's left click (`"LeftButton"`) and every right-click (`"RightButton"`: the strip, each mark, a docked test strip), under pcall. Wins over `settings`, `onSettings` and `onRightClick` | those fields, as before |
| `place` | **Since 18.** `{ extent, grow, side, width, onDrop, snap }` (`width` since `WidgetsDragPlace` 3): the library places and sizes the strip (*The unlock anchor*) | the host places and sizes it |
| `closeIcon` | **Since 3.** resolved texture path for the close mark, the host's `Icon("close")` | `Interface\Buttons\UI-StopButton` |
| `settings` | **Since 14.** `true`, a function or `false`. The settings mark, left of the X (else in the corner); a left click calls the function, else `onSettings`, else LibKa0s-Core-1.0's `OpenSettings(settingsOwner or owner)`. **Standard from DragHandle 15**: built unless this is `false` (opt-in at 14) | the mark, opening the owner's registered settings |
| `onSettings` / `settingsOwner` / `settingsIcon` / `settingsTooltip` | **Since 14.** what the settings mark opens (unless `settings` is a function), the registry key where it is not `owner`, its art (else an owned strip's Ka0s `settings` icon, else the client's options button) and its descriptor (else `tooltip`, else `DRAG_HANDLE_STRINGS.SETTINGS_TIP`) | — |
| `closeTooltip` | **Since 3.** a descriptor of the tooltip shape, shown by the close mark alone | the close mark shows `tooltip` |
| `tooltip` | the descriptor below — shown by the strip, and by the mark unless `helpTooltip` says otherwise | no tooltip |
| `helpTooltip` | a **second** descriptor of the same shape, shown by the help mark alone | the mark shows `tooltip` |
| `tooltipOwner` | **Retired at DragHandle 14** (accepted, not read). Through 13: `"cursor"` owned by `UIParent` at `ANCHOR_CURSOR`, anything else by the frame hovered. From 14 every tooltip is owned by `UIParent` at `ANCHOR_NONE` and attached centered above the strip (`LibKa0s-Tooltip-1.0`'s `PlaceAttached`; below only without room above, `SR-L1`). | — |
| `tooltipAnchor` | **Retired at DragHandle 14**, as `tooltipOwner`. Through 13: the anchor point used when owning by the frame. | — |
| `tooltipPlace` | **Since 4; retired at WidgetsDragHandleTip 2** (accepted, never called; deprecated). Through Tip 1: `function(tip, frame) -> true` when it placed the tooltip, called after Show under `pcall`, its point kept on a literal `true`, else the attached placement. From Tip 2 every strip and mark tooltip attaches above the strip | — |
| `edge` | `function(frame, size, r, g, b, a)` — the host's own 1px edge painter, called with `size = 1`; on an owned strip called again with the new `handle.edge` on each repaint (**Since 16**), so it recolors what it drew | the widget's four strips, one physical pixel each (**Since 13**; one UI unit before it) |
| `number` | `function(v, fallback) -> number` — a secret-safe numeric guard | `tonumber(v) or fallback` |
| `labelFont` | the font object the label is **drawn in and measured in**; on an owned strip the skin's body face goes over it (DragHandle 12) | `"GameFontNormalSmall"` |
| `level` | **Since 5.** a number: the handle's frame level as an **offset** over `parent:GetFrameLevel()` (read through `number`; a secret or non-number reads 0), applied at birth before the help and close marks are built, so the marks are born at handle + 1. Re-applied by `handle:ApplyLevel()` | no level written; the handle is the parent + 1 |
| `onRefit` | **Since 8.** `function(handle)`, called under `pcall` after every repaint of the owner's skin **instead of** the default re-fit (`ApplyWidth` with the host's last floor), for a host that sizes or shortens the strip itself. Never called on an owner-less strip | the default re-fit |
| `ignoreParentAlpha` | **Since 5.** `true` calls `SetIgnoreParentAlpha(true)` on the handle, so a display that fades its content does not fade the strip; the marks are its children and follow it | the handle fades with its parent |

**`labelFont` sets both or neither, and that is the whole point of the field.** An earlier draft
drew the label in a hardcoded face and measured it through a separate `measureFont`, so a host that
set one and not the other measured a width the strip never drew — and a label measured narrower than
it renders runs into the mark. One face, read by `dhBuildLabel` and by `lib.__DragHandleMeasurer`.

**One tooltip or two.** The common case is one descriptor for both frames and stays one field:
AuraMaster shows the container's name and the same two lines whichever of the two the cursor is
over. ConsumableMaster does not — its strip is titled *"Consumable Master"* with a one-line body and
its mark is titled *"Macro bar"* with three body lines, a gray footer and a different anchor
(`MacroBar.lua`). A shape with one descriptor for both frames would have merged those two tooltips
on adoption, silently, in the host this widget exists for. `helpTooltip` is absent in the simple
case and costs the simple host nothing.

**Where the tooltip opens, from DragHandle 14.** The strip's tooltip and both marks' attach
centered **above the strip** (below only when the screen has no room above: `SR-L1` of the run's
smoke round 1, one rule for every attached tooltip, where it opened below), through `LibKa0s-Tooltip-1.0`, owned by `UIParent` at
`ANCHOR_NONE` and placed by an absolute point, which the restricted tree described next accepts. From
WidgetsDragHandleTip 2 a host's `tooltipPlace` no longer moves it (retired, accepted unread). From
WidgetsDragHandleTip 3 a strip whose own rect reads secret places it above its nearest ancestor whose
rect reads, by the same absolute point, and shows none when no ancestor reads (LibKa0s#99; *What
changed at this version*). The history below is why the owner was a
field through minor 13; minor 14 answers it once, for every host.

**`tooltipOwner` was a correctness knob, not a style one, and it is why the field existed.**
AuraMaster's anchor inherits `DisableUntrustedLayoutScriptsTemplate` and the restriction reaches
every frame anchored under it, so the client **refuses** `GameTooltip:SetOwner` on the strip or the
mark — *"Anchoring disallowed as dependent object would inherit forbidden aspects:
UntrustedLayoutScriptExecution"*. That host must own by `UIParent` at the cursor, which depends on
nothing under the anchor. ConsumableMaster owns by the frame hovered — `ANCHOR_TOP` off the strip,
`ANCHOR_TOPRIGHT` off the mark. A widget that hard-coded either would leave the other host with no
tooltip at all, and only in-game — the headless suite cannot see it.

**"The frame hovered" means the frame the cursor is actually on**: the strip owns by the strip and
the mark owns by the mark. An earlier draft documented that in four places and owned by the strip in
all cases; the code is what changed. `owner` and `anchor` may also be set on a descriptor itself,
which is what lets ConsumableMaster's two anchors differ, and a descriptor's own value wins over the
spec-level default.

**`tooltipPlace` (Since 4, retired at WidgetsDragHandleTip 2; the history follows) put the tooltip where the host said, without owning by a restricted
frame.** It is the third option beside the frame owner and the cursor owner, for a host that can
use neither as it wants: the tooltip is owned by `UIParent` at `"ANCHOR_NONE"`, drawn, shown, and
handed to `tooltipPlace(tip, frame)`, which anchors it (typically `tip:ClearAllPoints()` and one
`tip:SetPoint` beside the strip, choosing the side from the strip's and the tooltip's screen
positions) and returns `true`. The call is under `pcall`. If it raises or answers anything but
`true`, the widget falls back to the cursor owner and redraws the same lines, so a placement that
cannot be computed costs the position and never the tooltip. A sketch of AuraMaster's use, the
host's code and not the library's:

```lua
tooltipPlace = function(tip, frame)
  local strip = frame.help and frame or frame:GetParent()          -- a mark's parent is the strip
  local right = strip:GetRight()                                    -- may raise on a secret value
  local fits = right + tip:GetWidth() + 4 <= UIParent:GetRight()
  tip:ClearAllPoints()
  if fits then tip:SetPoint("TOPLEFT", strip, "TOPRIGHT", 4, 0)
  else tip:SetPoint("TOPRIGHT", strip, "TOPLEFT", -4, 0) end
  return true
end
```

### The tooltip descriptor

```lua
tooltip = {
  title  = <entry>,              -- gold, 1, 0.82, 0 (Since 7, an owned strip: gtip.title)
  body   = { <entry>, … },       -- white, wrapped (Since 7, an owned strip: gtip.value)
  footer = { <entry>, … },       -- gray, 0.6, after one blank line (Since 7: gtip.footer)
  owner  = <"cursor" | nil>,     -- retired at DragHandle 14 (accepted, not read)
  anchor = <string | nil>,       -- retired at DragHandle 14 (accepted, not read)
  place  = <function | nil>,     -- Since 4; retired at WidgetsDragHandleTip 2 (accepted, not read)
}

-- <entry> is any of:
--   "text"                     used as it stands, in its band's color
--   function() -> string|nil   called on every hover; a nil return drops the line
--   { <either>, r, g, b }      the same, in a color of its own rather than its band's
```

Three bands, and the host supplies the strings. **Every entry may be a function, and it is called on
every hover** — a string is used as it stands, a function is called and a `nil` return drops that
line entirely. That single rule covers both hosts: ConsumableMaster's last line reads
*"Locked. Unlock the bar…"* or *"Lock the bar…"* off the live config, and AuraMaster's
*"Attached — set its offsets on the Layout page."* appears only while the container is attached. A
descriptor whose strings were resolved once, in the constructor, would tell a player to unlock a bar
they had already unlocked, forever.

The blank spacer is emitted from **what survived the hover**, not from the descriptor: a `footer`
whose every entry answers `nil` draws no spacer either.

**An entry may carry its own color**, which exists for one live line. AuraMaster draws its
conditional *"Attached — set its offsets on the Layout page."* gold, in the body, with no blank line
above it. Bands that were each one color would have recolored that line white or pushed it into the
gray footer behind a spacer — a visual change nobody asked for, arriving under a refactor. Written
as `{ fn, 1, 0.82, 0 }` it is the pixels the host draws today. A `nil` return still drops the line,
colored or not.

### Instance methods

| Member | Meaning |
|---|---|
| `handle:SetLabel(text)` | re-texts the strip. It does **not** re-apply the width |
| `handle:Measure()` | the natural width: `labelWidth + handle:Reserve() * 2`; **since 8** `ceil(labelWidth) + DRAG_HANDLE.FIT_SLACK + handle:Reserve() * 2`, the label measured unbounded where the client can |
| `handle:Reserve()` | **Since 3.** what each side of the label keeps clear: `DRAG_HANDLE.RESERVE` for the `?`, plus `HELP_HIT + CLOSE_GAP` for the close mark and again for the settings mark (Since 14), each where it is built |
| `handle:ApplyWidth(minWidth)` | sets the width to `max(Measure(), minWidth or 0)` and returns it; **since 8** it also records the fit, which each repaint of an owned strip's skin repeats with the same `minWidth` (unless `spec.onRefit` is set); **since 19** it remembers the width it set, which a docked strip reads where the handle's own width does not (cleared by the host's own `SetWidth`/`SetSize`) |
| `handle:ApplyLevel()` | **Since 5.** with a numeric `spec.level`: re-reads the handle's current parent's level through `spec.number`, sets the handle to that + `level` and every mark (the settings mark too from DragHandle 15, LibKa0s#96) to the handle's level + 1 explicitly, and answers `true`. Without `spec.level` it writes nothing and answers `false`. A host calls it after it re-levels or re-parents the handle's parent (`SetParent` re-derives levels, XS-18), never only in a memoized restyle |

`handle.label`, `handle.help`, `handle.help.icon`, `handle.bg`, since 3 `handle.close` and
`handle.close.icon` (`nil` without `onClose`) and since 14 `handle.settings` and `handle.settings.icon` (`nil` with `settings = false`) are readable; the strip itself is a
`Button` and the host shows, hides and anchors it, and levels it unless it passed `spec.level`
(since 5), in which case `ApplyLevel` is the host's lever.

**`SetLabel` deliberately touches no geometry**, and `ApplyWidth` is a method the host calls rather
than a pass the widget runs. Both hosts parent this strip beside a protected frame — AuraMaster's
anchor parents an aura engine, ConsumableMaster's bar holds `SecureActionButtonTemplate` slots — and
both defer layout work to `PLAYER_REGEN_ENABLED`. **After the constructor returns**, nothing here
calls `SetPoint`, `SetShown`, `Show`, `Hide`, `SetWidth` or `SetFrameLevel` of its own accord, and nothing here
listens to an event or runs an `OnUpdate`. **Since 8, one exception:** after the host has fitted an
owned strip, a repaint of its skin repeats the host's own last `ApplyWidth`, with the same floor
(or calls `spec.onRefit` instead). That can run in combat, since a repaint can. It is safe because
the strip is not protected, the measure reads through `number`, and no consumer anchors a protected
frame to the strip (ConsumableMaster's bar sits beside it); a host that did would owe `onRefit`. A widget that re-measured itself on either would poke a
protected frame mid-fight from inside the library, where neither host's combat contract can see it.

The one exception is birth: **the constructor ends on `handle:Hide()`**, and the handle comes back
hidden. A strip is born with no width and no anchor point, because placing and sizing it are the
host's calls, so a handle that returned visible would flash a zero-width box at its parent's center
until the host's first pass. AuraMaster's own copy hid its handle in the same breath it built it.
Nothing shows it again; the host says when.

### `lib.__DragHandleMeasurer(face)`

**Since 8 it answers the FontString and its host**, and the host is **shown**, parked off screen
(1x1, alpha 1, `TOPRIGHT` of `UIParent`'s `TOPLEFT`), one for every face: a hidden host may never
load the face it is asked to measure. Through 7: the hidden, **unanchored** FontString a label is measured on, one per face — `spec.labelFont`, and
`GameFontNormalSmall` by default: the same face the label is drawn in. A test replaces this function to measure on a stand-in; that is what the `__` says.

It is not tidiness. AuraMaster's label hangs off the strip, the strip off an anchor, and an anchor
attached to an engine container inherits its **secret** geometry — reading the label's own width
answered a secret number and the width arithmetic raised *"attempt to perform arithmetic on a secret
number value"* out of combat. That host had already paid for this once; measuring on a string
parented to a hidden frame on `UIParent` is what it had to do, and it is the widget's now. A host
whose frames can read secret must also pass `number`, or the guard is decorative in the one place it
matters.

### Chrome: a plain `Button`, never a `BackdropTemplate`

A fill texture at `0, 0, 0, 0.75` and four 1px edge strips at `1, 0.82, 0, 0.6`, one physical pixel each
at any UI scale since minor 13 (`lib.__pixelLine`; one UI unit before it). Under an anchor
attached to another frame the strip's size can read secret, and `SetBackdrop` does arithmetic on the
size on every set and every resize; four rectangles read nothing. ConsumableMaster's handle **was** a
`BackdropTemplate` and loses it on adoption — the pixels are the same, the hazard is not, and
anything downstream that called `SetBackdropColor` on `bar.handle` would break. Nothing in the
collection does. `spec.name` exists so the frame's global name survives the move, because a named
frame is reachable from a player macro.

### The mark is a big frame around a small texture

The `Button` is `HELP_HIT` wide and the strip's full `HEIGHT` tall — 14 by 18px from DragHandle 15, 18px square
before — and the texture is `HELP` square at 8px, centered, leaving `HELP_GUTTER = 3px` left and right (5px through 14). `handle.help` is the frame and
`handle.help.icon` is the art; a host that reads a size back wants one or the other and they are not
the same number. Both copies sized the button to its art, which on this widget's smaller art would
have left an 8×8 click target on a control that opens a settings page.

**`HELP_GUTTER` is exact, never floored**, and that is what keeps the published clearance honest:
the art is placed by `SetPoint("CENTER")`, which splits `HELP_HIT - HELP` in half whatever its
parity, so a floored term in `RESERVE` would advertise a clearance the layout does not draw the
moment those two values differ by an odd amount.

### The label is bounded, not only centered

The label is anchored `LEFT` at `+handle:Reserve()` and `RIGHT` at `-handle:Reserve()` — `RESERVE`
on a strip without a close mark — with `SetJustifyH("CENTER")`,
`SetWordWrap(false)` and `SetMaxLines(1)`. Equal bounds and a centered justify draw exactly where a
lone `CENTER` point drew, and the difference only shows on a label longer than the strip: a
`FontString` with one center point has no width of its own and grows both ways, under the mark and
out past the gold edge. `Measure()` normally sizes the strip to its own label, so the ways to get
there are the ways the strip stops tracking the label — a host floors the width at something
narrower (`ApplyWidth(minWidth)`), a host calls `SetLabel` and does not call `ApplyWidth` again,
which `SetLabel` deliberately leaves to the host, or a client that cannot build a measurer measures
`0` while still drawing the real string. Bounded, every one of them truncates inside the label's own
half and the mark keeps its `HELP_CLEAR`.

### The mark takes the strip's drag scripts

A left-drag that starts on the `?` moves the frame, rather than landing in a dead zone. AuraMaster's
copy did this and ConsumableMaster's did not; both get it from here.

### The close mark

**Since 3, and only for a host that passes `onClose`** (every host MUST from DragHandle 15 through 17; optional on a HUD anchor from 18). From DragHandle 15 the X is the
**corner mark**, `RIGHT` at `-HELP_INSET`, with the settings mark anchored against it and the `?` against that
(through 14 the X sat immediately left of the help mark, anchored `RIGHT` to its `LEFT` at `-CLOSE_GAP`). It is a
`Button` `HELP_HIT` by `HEIGHT` holding an
`OVERLAY` texture `HELP` square at `CENTER` — the same big-frame-around-small-art geometry as the
`?`, so the X and the `?` are the same size and the same click target.

- **Tint and hover are Core.MakeCloseButton's** (DragHandle 15): `close.rest` at rest (every skin's `icon.tint`; Ka0s Default's
  `0.7, 0.7, 0.72`) and `close.hot` under the cursor (Ka0s Default's red, `1, 0.3, 0.3`). Through 14 it went full white.
- **The click.** A left click calls `onClose`. A right click is passed to the strip's right-click
  (`onRightClick`, else **since 17** the settings mark's action), as the `?` passes it, so the X is
  not a dead zone for the strip's own right-click; with neither the X registers `LeftButtonUp` alone. A press that becomes a drag is not a
  click — the client fires no `OnClick` for it.
- **The drag passes through.** The X takes the strip's `OnDragStart` / `OnDragStop`, as the `?` does,
  so a left-drag that starts on it moves the frame and closes nothing.
- **The tooltip** is `closeTooltip`, read on every hover, falling back to `tooltip`; from DragHandle
  14 it is owned by `UIParent` and attached above the strip, as the strip's is.
- **The label stays centered.** `handle:Reserve()` grows by `HELP_HIT + CLOSE_GAP` (14 from DragHandle 15, 18 before) on
  **each** side for the X, and again for the settings mark, so the clearance between the label's right bound and the leftmost ink is
  `HELP_CLEAR`, exactly what the `?` keeps alone. A strip with all three keeps 57 each side (65 through 14). A host whose clamp or overhang reads `ApplyWidth` gets the
  wider strip without a change of its own.

What the X **does** is the host's: the library calls `onClose` and nothing else. AuraMaster's
disables the container through its settings write seam.

### The unlock anchor (Since `WidgetsDragHandle` 18, `WidgetsDragPlace` 1)

`WidgetsDragPlace.lua`. A strip built with `spec.place` hands its **placement and width** to the library; what it says, when it shows, whether a drag is allowed and where a position is saved stay the host's. The look is today's (18px, the solid skin edge, `GAP` 2px, the label the host's name).

| `place` field | Meaning | Absent |
|---|---|---|
| `extent` | A frame, or `function() -> frame`: the frame whose **width** the anchor matches and whose edge it sits on, the whole visible block (not one element). A frame extent is watched for `OnSizeChanged`. | `moveFrame` |
| `grow` | A string or `function() -> string`, read on every placement: `"UP"`, `"DOWN"`, `"LEFT"`, `"RIGHT"`, `"CENTER"` or a compound (`"right_down"`, `"rightUp"`, `"UP_LEFT"`, ...). | on top |
| `side` | `"TOP"` or `"BOTTOM"` (any case): overrides the side `grow` picks. | from `grow` |
| `width` | **Since `WidgetsDragPlace` 3.** A number or `function() -> number` in the handle's UI units, read on every placement: the floor of the handle's width **instead of** the extent's (whose `GetWidth` is then not read), and the third choice for a docked strip's width. Only a finite number `>= 0` counts; a raising getter, a secret, a negative or non-finite value is none. | the extent's width |
| `onDrop` | `function(rec, hit)`: opt-in **free drop** (below). | the host's `onDragStop` alone, as before |
| `snap` | `{ targets = function() -> { { key, frame \| rect }, ... }, radius, exclude }`: opt-in **snap**, read only with `onDrop`. `rect` is `{ left, top, right, bottom }` in UIParent units; `exclude` a key or a set of keys. | no snap |

- **The side.** `AnchorSide(grow, side)`: `side` wins; else a growth whose text contains `UP` (UP, or a compound whose vertical part is up) puts the anchor **under** the display (`TOP` of the strip on the display's `BOTTOM`, `-GAP`), and every other growth, or none, **on top** (`BOTTOM` on `TOP`, `+GAP`). Centered horizontally.
- **The width.** `ApplyWidth(floor)`: `max(floor, handle:Measure())`, so the anchor is never narrower than its display nor than its own label and marks. The floor is `place.width` where it is valid (from `WidgetsDragPlace` 3; the extent is then not read), else the extent's width; an extent width that does not read (secret, refused) gives the natural width. A docked strip takes the handle's width read, else the width `ApplyWidth` last set, else `place.width`, else the extent's.
- **The stack and the flip.** Docked test strips (`dock = "anchor"`) stack beyond the handle on the same side, `GAP` apart, each as wide as the handle; a hidden handle leaves its slot to the first strip. When the whole stack that shows (the gap, the handle if shown, each shown strip and the gaps between) would pass the screen's edge on that side, read in screen pixels through each frame's effective scale, the handle and every strip go to the **other side together**. A screen or display edge that does not read means no flip.
- **When it places.** `handle:Place()` (the host's call, after a programmatic move, which fires no script), the strip's `OnShow` and `OnHide`, a frame extent's `OnSizeChanged`, a docked test strip's own show and hide (a hidden strip leaves its slot to the next one out, and the flip is decided again), and after a free drop. An automatic placement in combat anchors but does not re-measure the width (*THE SHOW*'s rule).
- **The methods.** `handle:Place()` -> the side (`"TOP"` / `"BOTTOM"`) or `nil` with no extent; `handle:Side()` -> the side of the last placement; `handle:IsFlipped()`; `handle:Extent()` -> the extent frame.
- **The free drop.** With `onDrop`, a drag stop (after `StopMovingOrSizing`) reads the moved frame's rect in UIParent units, keeps it on the screen (`DropRecord` shifts it onto `[0, W]` x `[0, H]`, the only clamp), records `{ point, relPoint, x, y }` relative to UIParent (`point` = `relPoint`, the grow origin: `BOTTOM` growing up, else `TOP`; `LEFT` growing right, `RIGHT` growing left, else centered), calls `SetUserPlaced(false)`, re-anchors the frame to the record in its own units (`ApplyDropRecord`), places the strip, then calls `onDrop(rec, hit)` under pcall, before `onDragStop`. Nothing re-slots or pulls it back: saved where released.
- **The snap.** While a drag with `snap` is on, a throttled `OnUpdate` (every `DRAG_PLACE.THROTTLE` s, armed only then) measures the **extent's** rect (never the anchor's or the strip's, so a wider anchor never widens the reach) against the targets, and `SnapNearest` names the nearest side within `radius` (default `DRAG_PLACE.SNAP_RADIUS`, 24) that overlaps on the other axis; that side is highlighted with a `GLOW` (3) unit bar in the strip's `handle.edge` color, `TOOLTIP` strata. On the drop the extent is moved flush to it (`SnapRect`), the moved frame with it, and `hit` (`{ key, side, dist, rect }`) reaches `onDrop`.

| Lib-level member | Meaning |
|---|---|
| `AnchorSide(grow, side)` -> `"TOP"` \| `"BOTTOM"` | The side rule, pure; `grow` may be a getter (a raising one reads as no growth). |
| `DropRecord(left, bottom, right, top, W, H, grow)` -> `rec` or `nil` | A drop's save record, pure, clamped onto the screen; `nil` when any of the six numbers is not finite. |
| `ApplyDropRecord(frame, rec)` -> `boolean` | Anchor `frame` to `rec` on UIParent, the offsets over the frame's scale relative to UIParent's; `SetUserPlaced(false)` first. |
| `SnapNearest(rect, targets, radius, exclude)` -> `hit` or `nil` | The nearest target side, pure (a port of Character Ledger's `GroupsSnap.Nearest`); ties keep the earlier target, then top, bottom, left, right. |
| `SnapRect(rect, hit)` -> `rect` | A copy of `rect` moved flush to `hit`'s side, the other axis kept, pure. |
| `DRAG_PLACE` | `{ SNAP_RADIUS = 24, THROTTLE = 0.05, GLOW = 3 }`, read-only figures. |

### What the host keeps

Everything about **what it says and where it sits** (but the placement and the width of a strip built with `place`, from DragHandle 18): every string, the placement and the side, the
frame level (as the `level` offset, since 5, or by hand), the clamp, when the strip shows, whether a drag is allowed, what a right-click does when it is not the gear's (since 17 it is, by default), and
where the moved position is saved. AuraMaster keeps `openSettings` and its combat refusal,
`SavePosition` and its `Secrets` guards, `handleLevel` / `placeHandle` / `clampToHandle`, and one
handle per container. ConsumableMaster keeps `savePosition`, the lock model, `applyLock`'s
`SetShown`, the bar's `moveHint` and its own `OnDragStart`, and passes `bar:GetWidth()` to
`ApplyWidth`.

**Neither host needs a `core/…Setup.lua` seam.** Both files are in `LibKa0s.xml` and therefore
already vendored and loaded in both addons, so adoption is one
`LibStub("LibKa0s-Widgets-1.0", true)` at the module that draws a strip, plus a nil-tolerant
fallback — and the honest fallback is that a build with no library draws no handle.

## The line chart

`WidgetsLineChart.lua`, **Since 1**. One file of the Widgets major, paired on the shell's minor
(see *What changed at 12.1.4.1*). This version publishes the widget (`lib.LineChart`), its chrome
constants and its pure math; the constants and the math need no frame, no client and no geometry stub.

### `lib.LINE_CHART`

The chart's published chrome. Read it, never restate it: a host that lines anything up with the plot
reads the paddings here, so a later minor that moves them moves the host too. Every field is
**Since 1**.

| Field | Value | Meaning |
|---|---|---|
| `PAD_LEFT` | `52` | Pixels between the chart's left edge and the plot, room for the y labels. |
| `PAD_RIGHT` | `8` | Pixels between the plot and the chart's right edge. |
| `PAD_TOP` | `8` | Pixels between the chart's top edge and the plot. |
| `PAD_BOTTOM` | `18` | Pixels between the plot and the chart's bottom edge, room for the x labels. |
| `PX_PER_POINT` | `2` | The default thinning budget: at most one drawn point per this many plot pixels (`ChartMath.Budget`), unless a chart sets `opts.pxPerPoint`. |
| `DASH` | `4` | Default dash length in pixels (`ChartMath.Dashes`). |
| `GAP` | `3` | Default gap between dashes in pixels (`ChartMath.Dashes`). |
| `Y_TICKS` | `5` | Default target tick count for `ChartMath.NiceTicks`. |
| `X_TICKS` | `6` | Default tick budget for `ChartMath.TimeTicks`. |
| `LABEL_GAP` | `4` | Pixels between an axis and its labels. |
| `AXIS` | `{ 0.45, 0.45, 0.5, 0.8 }` | RGBA of the axis lines. |
| `GRID` | `{ 1, 1, 1, 0.07 }` | RGBA of the horizontal grid lines. |
| `CROSSHAIR` | `{ 1, 1, 1, 0.35 }` | RGBA of the hover crosshair. |
| `MARKER` | `{ 0.8, 0.8, 0.8, 0.6 }` | RGBA of a dashed vertical marker. |
| `LINE` | `{ 0.4, 0.6, 0.95, 1 }` | RGBA of a series that names no color of its own. |

### `lib.ChartMath`

Seven pure functions: six **Since 1** and `ClipSegment` **Since 3**. They read `lib.LINE_CHART` for their defaults and the
client's `date` and `time` for the time axis, and nothing else.

#### `ChartMath.NiceTicks(lo, hi, maxTicks, integer)` → `ticks, niceLo, niceHi, step`

The y axis. Picks a step from the 1 / 2 / 2.5 / 5 / 10 ladder (times a power of ten) that divides
`hi - lo` into at most about `maxTicks` intervals (default `LINE_CHART.Y_TICKS`), widens the range
outward to multiples of that step, and returns the ticks from `niceLo` to `niceHi` inclusive.

- `0, 97, 5` answers step 20 over 0..100 (six ticks); `13, 47, 5` answers step 10 over 10..50;
  `-30, 70, 5` answers step 20 over -40..80. A range that crosses zero is covered on both sides.
- A `nil` bound reads as 0, and swapped bounds are swapped back.
- **A flat range is widened, never divided by zero.** A positive flat value is drawn from 0 (`5, 5`
  answers 0..5), a negative one up to 0, and an all-zero one (or both `nil`) over 0..1.
- `integer = true` never steps below 1 (`0, 2, 5` steps 0.5 without it and 1 with it), for a count
  that has no fractions.

#### `ChartMath.Budget(plotWidth [, pxPerPoint])` → `maxPoints`

`max(3, floor(plotWidth / pxPerPoint))`: at most one point per `pxPerPoint` pixels of plot, which is
`LINE_CHART.PX_PER_POINT` (2) when the argument is absent or not a positive number (**Since 2**; the
argument is the only change, so a one-argument call answers what it did at 1). A `nil` or zero width
answers 3, never fewer.

#### `ChartMath.Downsample(points, maxPoints)` → `points`

Thins a series for drawing with Largest-Triangle-Three-Buckets. `points` is an array of `{ x =, y = }`
sorted by `x`. The answer holds exactly `maxPoints` of the input's own point tables, in order.

- **The input table itself comes back**, with no copy, when it already fits (`maxPoints >= #points`)
  or when `maxPoints` is under 3.
- The first and the last point always survive, and `x` stays strictly increasing when the input's is.
- **A one-point spike survives.** Each bucket keeps the point that spans the largest triangle with
  its neighbors, rather than an average or every Nth point, because a spike in a balance is what a
  player is looking for.

#### `ChartMath.TimeTicks(xMin, xMax, maxTicks)` → `ticks, step`

The time axis, in epoch seconds. Picks the first step from the ladder 1 h, 3 h, 6 h, 12 h, 1 d,
2 d, 7 d, 14 d, 30 d, 91 d, 182 d, 365 d that fits the span in `maxTicks` (default
`LINE_CHART.X_TICKS`) intervals, and answers the ticks inside `[xMin, xMax]`, at most `maxTicks + 1`
of them.

- **Day steps land on local midnight**, the first one at or after `xMin`. Each next tick re-anchors
  on midnight, with a two-hour nudge, so a 23- or 25-hour day (a daylight-saving change) cannot walk
  the labels off midnight. Thirty days at 6 ticks steps 7 days.
- Hour steps sit on multiples of the step counted from local midnight: one day at 6 ticks steps 6
  hours, at 00:00, 06:00, 12:00, 18:00 and the next 00:00.
- An empty or inverted span, or a `nil` bound, answers an empty table and a `nil` step.

#### `ChartMath.NearestIndex(xs, x)` → `index` or `nil`

The index in the sorted array `xs` whose value is nearest `x`, by binary search. Clamps to 1 below
the first value and to `#xs` above the last; an exact tie between two neighbors picks the lower
index. An empty `xs` answers `nil`.

#### `ChartMath.Dashes(x1, y1, x2, y2, dash, gap)` → `{ { x1, y1, x2, y2 }, ... }`

Cuts the segment from `(x1, y1)` to `(x2, y2)` into dashes of `dash` pixels separated by `gap`
pixels along its length (defaults `LINE_CHART.DASH` and `LINE_CHART.GAP`), any direction. The last
dash is clipped at the segment's end. A zero-length segment has no dashes and answers an empty table.
It is not bounded: it cuts whatever length it is handed, which is why the chart clips every segment
with `ClipSegment` first (**Since 3**).

#### `ChartMath.ClipSegment(x1, y1, x2, y2, left, bottom, right, top)` → `x1, y1, x2, y2` or `nil`

**Since 3.** Clips the segment from `(x1, y1)` to `(x2, y2)` to the rectangle `[left, right]` ×
`[bottom, top]` (Liang-Barsky), and answers the part inside it, in the segment's own direction, or
`nil` when no part of it is inside. Edges count as inside.

- **An end the clip did not move comes back exactly as given**, so a segment wholly inside answers
  its own four numbers bit-for-bit. A cut end is computed, so it can sit a rounding error (about
  `1e-14`) off the edge.
- Vertical and horizontal segments are handled (no division by a zero component): one outside the
  rectangle answers `nil`, one across it is cut at both edges.
- A degenerate segment (a point) answers itself when the point is inside and `nil` when it is not.
- The chart calls it with the plot rectangle, `left, bottom, left + width, bottom + height` from
  `chart:GetPlotRect()`.

### `lib.LineChart(parent, opts)` → `chart`

**Since 1.** Builds one line chart, a `Frame` parented to `parent`, and returns it. The chart draws
nothing until the host hands it data (`SetData`) and a size (`Render`, or the frame's own size
change). Every segment, grid rule, marker dash and the crosshair is a `Line` region on the chart
frame; every axis label is a `FontString` on it.

The crosshair is the chart's **first** `CreateLine`, made at construction and kept out of the pool,
so the chart's lines in creation order are the crosshair, then the pool. **Since 7** every one of
them but the area fill's columns is sized in physical pixels (see *What changed at version 32.4.7.19.3.8.8.9.6.2.3.1.1*).

### `opts`

Read on every render and every hover, never written. Every field is optional and **Since 1**.

| Field | Default | Meaning |
|---|---|---|
| `font` | `"GameFontDisableSmall"` | FontObject name the axis labels are created with. Read when a label is first made, so a change reaches only labels the pool has not made yet. On an owned chart it is the template, with the skin's body face over it (**Since 6**). |
| `onHover` | none | `onHover(chart, index, x)` when the hovered index changes, again on the first hover after a render (**Since 3**, even for the same index), and `onHover(chart, nil, nil)` when a hover clears. `index` is into `data.hoverXs`, `x` is `hoverXs[index]`. The host draws its own tooltip. |
| `pxPerPoint` | `LINE_CHART.PX_PER_POINT` (2) | **Since 2.** Plot pixels per drawn point: the thinning budget is `floor(plot width / pxPerPoint)`. Larger is smoother and draws fewer segments. A non-positive or non-number value falls to the default. Read on every render. |
| `formatY` | integer as-is, otherwise `%.2f` | `formatY(v) → string` for each y tick label. |
| `owner` | none | **Since 4.** A registered skin owner: the axis, grid, crosshair, default marker and default series colors come from `S.ChartStyle()`, the tick labels are tinted `text.disabled`, a series' `colorIndex` indexes `chart.series`, and a skin switch re-renders the chart at its last size (*Skin owners*). **Since 5** the tick labels are in the skin's body face, over `font` from 6. |
| `panel` | none | **Since 5.** `true`: the chart sits on its owner's settings page, so while the owner ignores its settings panel it reads `lib.LINE_CHART` and its labels' template face, live both ways. |
| `formatX` | `date("%H:%M")` under a day step, otherwise `date("%d %b")` | `formatX(x, step) → string` for each x tick label; `step` is `ChartMath.TimeTicks`'s step in seconds. The day-step default is `date("%d %b")`, whose `%b` is the C runtime's month abbreviation (English), so a localized host should pass `formatX`. |

### `data`

What `chart:SetData(data)` takes. Every field is **Since 1**.

| Field | Default | Meaning |
|---|---|---|
| `xMin`, `xMax` | required | The x domain, epoch seconds. Without both the chart draws nothing. |
| `yMin`, `yMax` | the data's | The y range before `ChartMath.NiceTicks` widens it. Used only when both are given; otherwise the lowest and highest `y` across every series. |
| `integer` | `false` | Passed to `NiceTicks`: the y step never goes below 1. |
| `series` | `{}` | Array of series, drawn in order (a later series over an earlier one). |
| `series[i].points` | `{}` | Array of `{ x =, y = }`, sorted by `x`. Thinned with `ChartMath.Downsample` to `ChartMath.Budget(plot width)` before drawing. |
| `series[i].color` | `LINE_CHART.LINE` (the skin's `chart.line` for a skin owner) | RGBA array; a missing alpha reads as 1. |
| `series[i].colorIndex` | none | **Since 4.** Used when `color` is absent: the index into the owner's `chart.series` (wrapping). Without a skin owner it draws the default line color. |
| `series[i].thickness` | `1.5` | Line thickness in pixels. **Since 7** they are physical pixels at any UI scale, re-sized on a pixel-scale change; before 7 they were UI units. |
| `series[i].fill` | none | **Widgets chart minor 6, SF-L8 (#70).** An area fill under the line. `true` fills in the series color at `LINE_CHART.FILL_ALPHA` (0.25); a number is that alpha; an RGBA table is the fill's own color. One vertical Line per `LINE_CHART.FILL_STEP` (2) pixels, from the baseline (zero, held inside the plot) up to the line, drawn under it. A dashed range does not change the fill. Additive: a series without `fill` draws as before. |
| `series[i].dashFrom`, `series[i].dashTo` | none | The x range drawn dashed. `dashTo` absent means "to the end". |
| `markers` | none | Array of vertical rules: `{ x =, color = LINE_CHART.MARKER, dashed = true }`. `dashed = false` draws a solid rule. |
| `hoverXs` | none | Sorted array of the x values a hover can snap to. Without it the chart never hovers. |

### Instance methods

| Method | Since | Meaning |
|---|---|---|
| `chart:SetData(data)` | 1 | Stores the reference. Does not draw. |
| `chart:Render(w, h)` | 1 | Draws `data` at `w` × `h` (default `GetWidth()` / `GetHeight()`), reusing every Line and label from the last render and hiding what this one did not use. A zero size, or no data, draws nothing. **Since 3**: every series segment is clipped to the plot rectangle, and the hover is re-synced on the next frame (see *Behavior a host must know*); a render that draws nothing also hides the crosshair. |
| `chart:Clear()` | 1 | Forgets the data, clears the hover and hides every line and label. |
| `chart:GetPlotRect()` | 1 | `left, bottom, width, height` of the plot in chart-local pixels (BOTTOMLEFT origin). `nil` before the first render that drew. |
| `chart:XToPixel(x)` | 1 | Chart-local x pixel of a domain `x`. `0` before a render. |
| `chart:YToPixel(y)` | 1 | Chart-local y pixel of a value `y`, on the widened tick range. `0` before a render. |
| `chart:PixelToX(px)` | 1 | Domain `x` at chart-local pixel `px`, the inverse of `XToPixel`. |
| `chart:HoverAtPixel(px)` | 1 | Snaps to the `hoverXs` entry nearest `PixelToX(px)` (`ChartMath.NearestIndex`), moves the crosshair there and answers the index; calls `opts.onHover` only when the index changed, or (**Since 3**) when it is the first hover since a render. `nil` with no render or no `hoverXs`. |
| `chart:ClearHover()` | 1 | Hides the crosshair and, when a hover was up, calls `opts.onHover(chart, nil, nil)`. |
| `chart:HoverIndex()` | 1 | The hovered index, or `nil`. |

### Behavior a host must know

- **Pooled by index.** A render hands out Lines and labels in order and hides the leftovers, so the
  same data drawn twice creates no region and a smaller drawing leaves nothing stale. Regions are
  never destroyed in the client; the pool only grows to the largest drawing the chart has made.
- **`SetData` stores a reference.** The host must not mutate `data` between `SetData` and `Render`
  (or a resize, which re-renders); build a new table instead.
- **The y range is the data's** unless both `yMin` and `yMax` are given, then widened outward to
  nice ticks by `ChartMath.NiceTicks`; `integer` keeps the y step at 1 or more.
- **A segment is dashed when its midpoint is in `[dashFrom, dashTo]`.** The host marks the part of
  a line it wants read as provisional; a single-point series draws a 2px tick at the point.
- **Nothing a series draws leaves the plot** (**Since 3**). Every segment is clipped to the plot
  rectangle with `ChartMath.ClipSegment` before it is dashed or drawn solid, so a point far outside
  a host-pinned `yMin`/`yMax` (or outside `[xMin, xMax]`) draws its segments only to the plot's edge,
  and the dashes one segment can make are bounded by the plot's diagonal. A segment wholly off the
  plot draws nothing, and a one-point series off the plot draws no tick. Values are not clamped.
- **Markers outside `[xMin, xMax]` draw nothing.**
- **`onHover` fires on an index change**, and with `nil` when the hover clears: `ClearHover`,
  `OnLeave`, `OnHide` and `Clear` all clear it.
- **Re-rendering re-syncs the hover** (**Since 3**). Every render (`Render`, `SetData` followed by
  `Render`, a resize through `OnSizeChanged`) marks the hover stale, and the armed `OnUpdate` hovers
  again against the new scale and data on the next frame: the crosshair moves to the point's new
  pixel and `onHover` fires again, even when the nearest index did not change. The hovered index is
  kept until then, so a `ClearHover` (or `OnLeave`, `OnHide`) arriving first still calls
  `onHover(chart, nil, nil)`. A render that leaves no scale (no data, or a zero size) hides the
  crosshair at once. **A host no longer needs to call `ClearHover` before repainting**; under
  12.1.4.2.1 it had to, and a resize under a resting cursor left the crosshair at the old size's
  pixel. A host that still calls it is unaffected: `ClearHover` is idempotent.
- **Scripts the chart owns:** `OnEnter` arms an `OnUpdate` that reads `GetCursorPosition` and calls
  `HoverAtPixel`; `OnLeave` and `OnHide` disarm it and clear the hover; `OnSizeChanged` re-renders at
  the new size. A host that replaces one of them takes over that job.
- **The chart is `EnableMouse(true)`**, so it takes the mouse over its whole rectangle.

**Consumer census, v1.69.0** ([`CONSUMERS.md`](../CONSUMERS.md)). `lib.LineChart` has one host,
LootHistory's `NS.MakeLineChart` seam. No host calls, reads or passes by name the ten below:

- `lib.ChartMath`: no consumer as of v1.69.0, kept because a host that draws decorations against the plot needs the chart's own tick, budget and nearest-index math; LootHistory aligns its in/out strip through the instance's `XToPixel` instead.
- `lib.LINE_CHART`: no consumer as of v1.69.0, kept because it is the published chrome a host reads to line anything up with the plot rather than restating the paddings. **It has a consumer from v1.129.0**: LootHistory `core/WidgetsSetup.lua:337` (thin, [`CONSUMERS.md`](../CONSUMERS.md)).
- `hoverXs`: no consumer as of v1.69.0, kept because it is the only way a host turns the hover on; LootHistory builds it in `TimelineModel.lua` and hands it through the seam's table, which the census scan cannot see as a literal pass.
- `integer`: no consumer as of v1.69.0, kept because a count axis needs a y step of 1 or more; passed as `hoverXs` is.
- `markers`: no consumer as of v1.69.0, kept because a vertical rule (LootHistory's ledger-start marker) has no other route into the chart; passed as `hoverXs` is.
- `series`: no consumer as of v1.69.0, kept because it is the chart's data; passed as `hoverXs` is.
- `xMax`: no consumer as of v1.69.0, kept because the chart draws nothing without the x domain; passed as `hoverXs` is.
- `xMin`: no consumer as of v1.69.0, kept for the same reason as `xMax`; passed as `hoverXs` is.
- `yMax`: no consumer as of v1.69.0, kept because a host may pin the y range instead of taking the data's; LootHistory takes the data's range and does not pass it.
- `yMin`: no consumer as of v1.69.0, kept for the same reason as `yMax`; LootHistory does not pass it either.

**Consumer census, v1.70.0.** `lib.LINE_CHART` now has one host, LootHistory's
`core/WidgetsSetup.lua`, so its line above no longer holds; the other nine stand. `opts.pxPerPoint`
is outside the scan (it is read off the chart's stored options, not a descriptor literal);
LootHistory is its planned first host.

**`ChartMath.ClipSegment`, v1.71.0:** no consumer, kept because a host that draws its own
decorations against the plot clips them the way the chart clips its series. The v1.71.0 census
([`CONSUMERS.md`](../CONSUMERS.md)) counts `lib.ChartMath` as one export and finds no host call on
it, so its line above stands.

## The autocomplete

**`WidgetsAutocomplete.lua`, minor 3.** A suggestion list that hangs directly under a host's
`EditBox` and reads as part of it: the box's width, the box's own border and background, one row per
suggestion with an optional icon and the suggestion's own color (an item's quality color, say). The
host supplies what the rows say and what a pick does; the widget owns the list, the debounce, the
keyboard and the focus rules.

### `lib.AUTOCOMPLETE`

Read, never restated. Every field is **Since 1**.

| Field | Value | Meaning |
|---|---|---|
| `MAX_ROWS` | `8` | Rows shown when `opts.maxRows` is absent, or floors below 1. |
| `ROW_H` | `18` | Row height when `opts.rowHeight` is absent. |
| `DEBOUNCE` | `0.15` | Seconds after the last keystroke before the provider is asked; also the floor for `opts.debounce`. |
| `MIN_CHARS` | `1` | Trimmed characters the text needs before the provider is asked, when `opts.minChars` is absent. |
| `PAD` | `1` | Inset of the rows inside the list's 1px border. |
| `OVERLAP` | `1` | The list's top edge sits this many pixels up into the box, so the two borders draw as one line. |
| `ICON` | `14` | Icon size, when a row has one. |
| `TEXT_INSET` | `6` | The label's left and right inset. |
| `STRATA` | `"FULLSCREEN_DIALOG"` | The list's strata, when `opts.strata` is absent. |
| `MIN_BG_ALPHA` | `0.95` | The list's background alpha is the box's or this, whichever is higher, so rows read over what the list covers. |
| `FONT` | `"GameFontHighlightSmall"` | The row label's font object, when `opts.font` is absent. |
| `BORDER`, `BG` | the house flat skin | Used only when the box answers no `GetBackdropBorderColor` / `GetBackdropColor` of its own. |
| `TEXT` | `{ 0.9, 0.9, 0.9 }` | A row's color when its item has none. |
| `HIGHLIGHT` | gold, alpha `0.15` | The row highlight, for the hovered row and the keyboard-selected one. |

### `lib.Autocomplete(editBox, opts)` → `handle`

**Since 1.** Hooks `editBox` (never replaces a script it has) and answers a handle. The list frame is
built on the first list that shows, and **since 3** it is clamped to the screen, so a box near the
bottom edge keeps its suggestions on screen. **Since 2**, every call installs a fresh set of hooks and the
older call's hooks go inert, so calling it again after a host `SetScript` restores the list. Answers `nil` with no `CreateFrame`, an `editBox` without
`HookScript`, or no `opts.provider`.

### `opts`

Read when the handle is made. Every field is **Since 1**.

| Field | Default | Meaning |
|---|---|---|
| `provider` | required | `provider(text) → { item, ... }`, asked `DEBOUNCE` after the last keystroke with the box's text as typed. An `item` is `{ text =, value =, color =, icon = }`: `text` is the row's label, `color` is `{ r, g, b }` or a table with `.r .g .b`, `icon` is a file id or path; `value` and any other field are the host's and come back untouched in `onPick`. A bare string reads as `{ text = string }`. `nil` or an empty table closes the list. |
| `onPick` | none | `onPick(item)`, after the list has closed, with the item exactly as the provider answered it. The widget never writes the box's text; a host that wants the text replaced or cleared does it here. |
| `maxRows` | `AUTOCOMPLETE.MAX_ROWS` | The most rows shown, an integer; the rest of the provider's answer is dropped. **Since 2** a fraction is floored, and a value that floors below 1 (or is not a positive number) falls back to the default. |
| `rowHeight` | `AUTOCOMPLETE.ROW_H` | Row height in pixels. |
| `minChars` | `AUTOCOMPLETE.MIN_CHARS` | Trimmed characters before the provider is asked. |
| `debounce` | `AUTOCOMPLETE.DEBOUNCE` | Seconds; never below `AUTOCOMPLETE.DEBOUNCE`. Under a `SearchBox` on its default delay, the list and the box's `onChange` settle on the same delay. |
| `font` | `AUTOCOMPLETE.FONT` | Font object the row labels are created with. On an owned list it is the template, with the skin's body face over it and *Ignore fonts* giving it back (**Since 6**); an owner-less list keeps it. |
| `strata` | `AUTOCOMPLETE.STRATA` | The list's frame strata. |
| `owner` | none | **Since 4.** A registered skin owner: plain rows in `menu.text`, the highlight in `menu.hover`, read on every show (*Skin owners*); **since 5** the rows in the skin's body face, over `font` from 6. |
| `panel` | none | **Since 5.** `true`: the list hangs under a box on its owner's settings page, so while the owner ignores its settings panel its rows are minor 3's, colors and face, from the next show. |

### Handle methods

| Method | Since | Meaning |
|---|---|---|
| `handle:Refresh()` | 1 | Asks the provider now, for the box's text now, and shows the answer (or closes on nothing). Drops a waiting debounce. |
| `handle:Close()` | 1 | Hides the list, drops the selection and any waiting debounce. The box's text is untouched. |
| `handle:IsShown()` | 1 | `true` while the list is up. |
| `handle:SetEnabled(on)` | 1 | `false` closes the list and ignores the box until `true`. |
| `handle:Release()` | 1 | Closes the list and makes the handle inert for good: its hooks do nothing and its provider and `onPick` are dropped. Hooks cannot be removed in the client, so they stay on the box, inert. |

### Behavior a host must know

- **Hooks, never scripts.** `OnTextChanged`, `OnArrowPressed`, `OnEnterPressed`, `OnTabPressed`,
  `OnEscapePressed`, `OnEditFocusLost`, `OnEditFocusGained` and `OnHide` are hooked, so the host's
  own handler runs first and keeps running. A second `Autocomplete` on the same box releases the
  first; the hooks dispatch to the newest handle. **Set the box's scripts before calling
  `Autocomplete`.** A later `SetScript` on a hooked script replaces the hooks along with the old
  script, and that script's part of the list stops: a replaced `OnTextChanged` never opens it, a
  replaced `OnEditFocusLost` or `OnHide` leaves it up. **Since 2**, calling `lib.Autocomplete` on
  the box again re-installs every hook (the new handle replaces the old, as above); under minor 1
  the hooks were installed once per box and a re-call could not restore them. Each call's hooks
  dispatch only while that call is the box's newest, so a re-call with no `SetScript` between never
  runs a script twice; the older hooks stay on the box, inert, because hooks cannot be removed.
- **Typing is `OnTextChanged` with `userInput` true.** The host's own `SetText` (a box cleared after
  a pick, a restored saved view) closes the list rather than asking the provider.
- **The keyboard.** Down selects the first row, then the next, stopping at the last; Up goes back,
  and from the first row back to the typed text (no row selected). Enter picks the selected row, or
  with none selected closes the list and picks nothing. Tab picks the selected row, or the first.
  Esc closes and keeps the typed text. A new keystroke drops the selection at once, before the
  debounce, so Enter can never take a row the new text no longer matches.
- **The focus.** The list never takes keyboard focus. Focus lost to anywhere but the list closes it
  on the next frame (so an Enter or Tab hook that runs after a host's `ClearFocus` still has the
  selected row); focus regained before then keeps it. Focus lost to a press on the list keeps it and
  hands the box the keys back on the next frame; the row's click, on the release, picks and closes.
  A debounce still waiting when focus goes shows nothing. Focus gained with enough text in the box
  offers the list again.
- **Placement.** The list is parented to the box (it takes the box's scale and hides with it) and
  anchored `TOPLEFT` → box `BOTTOMLEFT` and `TOPRIGHT` → box `BOTTOMRIGHT`, `OVERLAP` up, so it is
  the box's width and follows every resize with no handler. Its height is the shown rows times the
  row height plus the padding.
- **Skin.** The backdrop (a 1px flat edge over a flat fill) is set once, when the list is built
  (**Since 2**; minor 1 set it on every show). A skinned list's colors are `menu.suggestBg` and
  `menu.suggestBorder` (**Since 6**); otherwise they are read from the box on every show:
  `GetBackdropBorderColor` for the border and `GetBackdropColor` for the background (alpha raised
  to `MIN_BG_ALPHA`), each falling back to the house flat skin when the box answers no numbers.
- **Pooled rows.** A row is built for an index that has none and reused for every later list; a
  shorter list hides the leftovers. Every field of a row is repainted on every show.
- **No events, no OnUpdate.** The only timers are the debounce and the one-frame focus checks, all
  through `C_Timer.After` (read at call time; without it they run at once).
- **Combat.** Plain frames, nothing protected: nothing here is refused in combat.
- **Headless.** The base test kit hands back the frame itself for `CreateTexture` and
  `CreateFontString`, so a row's icon is shown or hidden before the row is shown, and a suite reads
  a row's text and selection from its `__text` and `__selected` fields rather than from its label.

**Consumer census, v1.70.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls either member at the
tag; the two named adopters land after it.

- `lib.Autocomplete`: no consumer as of v1.70.0, a host duplicate: LootHistory's Timeline still hand-rolls the list (`makeSuggestRow` / `RenderSuggestions` in `modules/Timeline.lua`). LootHistory adopts it on every tab and deletes the local list, and BankLedger adopts it on its search box (the timeline-ledger plan's tasks B2 and C2). **It has a consumer from v1.129.0**: BankLedger `modules/Browser.lua:219`; LibKa0sSkinTester `modules/ShowroomWidgets.lua:124`; LootHistory `core/WidgetsSetup.lua:355` (consumed, [`CONSUMERS.md`](../CONSUMERS.md)).
- `lib.AUTOCOMPLETE`: no consumer as of v1.70.0, kept because it is the published chrome and timing constants, so a host cites the list's defaults (debounce, row height, overlap) rather than restating them.

**Consumer census, v1.71.0.** `lib.Autocomplete` now has two hosts, BankLedger's search-box seam
in `modules/Browser.lua` and LootHistory's `NS.MakeAutocomplete` seam in `core/WidgetsSetup.lua`,
so its line above no longer holds; LootHistory's Timeline no longer hand-rolls its own list.
`lib.AUTOCOMPLETE`'s line stands.

## The data bar

`WidgetsBar.lua` (minor 1, since this version). A bar of data on any frame: a base fill, a bonus segment past it, segments, threshold marks, a spark, a text and an expiry timer. Not a StatusBar: the bonus, the segments and the marks are textures `Layout` places, which one StatusBar fill cannot carry.

### `lib.Bar(parent, opts)` → `bar`

`parent` is a frame (anything else raises at the caller). `opts`, all optional:

- `owner` (string): the skin owner, the addon's folder name. While it is a registered skin owner, the bar's token names resolve through its skin and the bar repaints after each of its skin changes (the shell's per-owner repaint list). Otherwise the bar paints Ka0s Default's values.
- `style`: a `BarStyle` table. Or `preset`: a preset key (default `row`), for `BarStyle(preset)`.

### `lib.BarStyle(presetKey, overrides)` → `style`

A fresh table: the defaults below, then `BAR.PRESETS[presetKey]` (`row` for an unknown key), then `overrides`. It carries `key`, so `ApplyStyle` takes it whole. The fields:

| Field | Default | Meaning |
|---|---|---|
| `key` | the preset's | marks a full style (see `ApplyStyle`) |
| `height` | the preset's | the bar's height, UI units |
| `showText`, `showMarkers` | the preset's | draw the text; draw the markers |
| `showTimer` | `true` | `false` makes `SetTimer` draw nothing |
| `segmented` | `false` | lay a bar carrying `segments` on a scale to its last cap |
| `fill`, `bg`, `border`, `marker`, `text`, `timer` | `"bar.fill"`, `"bar.bg"`, `"bar.border"`, `"hud.label"`, `"hud.text"`, `"sem.info"` | colors: a token name or `{ r, g, b, a }` |
| `bonusTemp`, `bonusPerm` | `"sem.info"`, `"sem.good"` | the bonus segment's color for `bonusKind` `temp` and `perm` (no new skin token exists for them, R4 Q10) |
| `spark` | `false` | `true` draws a 1 px line at the fill's end in `hud.text`; a color or name draws it in that |
| `borderShow`, `borderStyle`, `borderSize`, `borderFromSkin` | `false`, `"Solid"`, `1`, `true` (WidgetsBar 2; `false` through 1) | the border: through the owner's `S.BarBorder(style, show, size, fromSkin)` (skinning-§6: a skin that states a real style wins over Show border while the companion is on, which it is unless the host passes `false`); `None` or size 0 draws none; Solid is four pixel-exact edges `borderSize` physical pixels thick; any other style is a LibSharedMedia border key, drawn on a `BackdropTemplate` child |
| `glossFromSkin` | `true` (Since WidgetsBar 2) | the skin's gloss (`bar.gloss`, `S.BarGloss` on each data fill Texture) on a fill drawn in the skin's texture; `false` draws none, and a style with its own `texture` draws none |
| `texture` | nil | the fill's texture: a LibSharedMedia statusbar key or a path. Without it an owned bar wears its skin's bar texture (`S.BarTexture`, recorded) and an owner-less bar a flat color |
| `alpha` | `1` | multiplies the fill's and the bonus's alpha |
| `font` | nil | `{ face, flags, shadow, shadowFromSkin, fromSkin }`: an owned bar's text goes through `S.HudFont` at `S.HudFontSize(fontSize, fromSkin)`; an owner-less one keeps `GameFontHighlightSmall` unless `face` is given |
| `fontSize` | `11` | the text's stored size |
| `textAnchor` | `"CENTER"` | `LEFT`, `CENTER` or `RIGHT`; the timer takes the far end, or the near end when the text sits right |
| `reverse` | `false` | fill from the right edge |
| `template` | nil | the text template (`BAR.TEMPLATE` when nil) |

A remap is a name: `BarStyle("row", { bonusTemp = "sm.bonusTemp" })` points the slot at an owner token (registered with `Skin:RegisterOwner(owner, { tokens = ... })`), or at any library token. A name the owner's skin does not answer, and any name on an owner-less bar, reads Ka0s Default's value (the bar's own copy for the default names, `__barFallback`, held to Ka0s Default by the suite; the Skin major's Ka0s Default for any other).

### Instance methods and fields

- **`bar:SetValues(v)`**, `v = { value, max, bonus, bonusKind = "temp" | "perm", segments = { caps... }, markers = { { at, label } }, text, color }`: recomputes `bar.geom`, repaints the fill (`v.color`, a color or a name, else the style's `fill`) and the bonus when their color changed, sets the text (`v.text`, else the template), and lays the bar out.
- **`bar:SetTimer(expires)`**: the time left until `expires` (a `GetTime()` second) inside the bar's far end, redrawn every `BAR.TIMER_TICK` seconds; nil, a past time or `showTimer = false` clears it. **The OnUpdate runs only while a timer does**, and is disarmed when the timer is cleared or runs out.
- **`bar:ApplyStyle(style)`**: a table with `key` (a `BarStyle` answer) **replaces** the current style, its absent fields meaning none; one without `key` merges over it. Then `Repaint`.
- **`bar:Repaint()`**: paints the current style again (height, background, border, spark, text face and colors, then the values). What the owner's skin change runs.
- **`bar:Park()`**: the release hook: the timer off and the points cleared.
- **`bar:Layout()`**: anchors and widths only, from the current width; run by `OnSizeChanged`. A width that is a secret number (a tooltip-anchored bar on tainted WoW Forever) is replaced by the last plain width, `bar.knownWidth`, which a caller may seed.
- **`bar.geom`**: the last `BarCompute`: `fill` and `bonus` as fractions of the inner width, `markers` (`{ at, label }`, `at` a fraction; **the labels are carried here and never drawn**, R4 Q11), `segments` (`{ from, to, tier }`) when segmented, and `text`. Read by tests and tooltips.
- **Regions a host may read:** `bar.bg`, `bar.fill`, `bar.bonus`, `bar.spark`, `bar.edges` (four), `bar.edgeFrame` (made on first non-Solid border), `bar.segmentTextures`, `bar.markerTextures`, `bar.text`, `bar.timer`; and `bar.fillColor`, `bar.bonusColor`, the resolved colors last painted. `__`-prefixed fields are internal.

### The pure helpers

- **`lib.BarCompute(values, template, segmented)`** → `geom`. The base clamps to [0, 1] of the cap (or of the last segment cap when segmented and `values.segments` is non-empty); the bonus reaches at most the end; markers from 0 up to and including the cap; an empty or zero cap is all zeros. The text keeps the full numbers.
- **`lib.BarText(value, bonus, max, template)`** → string. `{value}` (and its alias `{rank}`), `{bonus}` (`+25`, `-3` or nothing), `{max}`, `{pct}` (whole percent of the cap, 0 for an empty cap), `{left}` (to the cap, never negative). A token with nothing to say leaves no double space; an unknown token stays as written.
- **`lib.BarFormatTimer(seconds)`** → `m:ss`, or `h:mm:ss` from an hour; never negative.
- **`lib.BarShade(color, i)`** → `color` times `BAR.SHADE[i]` (its last past the table), the alpha kept.

### The pool

- **`lib.AcquireBar(pool, parent, opts)`** → `bar`: a bar from `pool` (a `LibKa0s-Pool-1.0` `New()` table, or a plain `{ free = {}, active = {} }`), reparented to `parent`, restyled from `opts` (`style` or `preset`, and `owner` when given) so a skin or setting change reaches every bar on the next render, and shown.
- **`lib.ReleaseBars(pool)`**: parks, hides and frees every active bar, last first, so position n gets its bar back on the next render. Both read `LibKa0s-Pool-1.0` at call time; without it the same contract runs inline.

### `lib.BAR`

`{ TIMER_TICK = 0.2, TIMER_W = 38, INSET = 1, TEMPLATE = "{value} {bonus} / {max}", SHADE = { 1, 0.8, 0.64, 0.5 }, PRESETS = { row = { height = 14, showText = true, showMarkers = false }, compact = { height = 14, showText = true, showMarkers = false }, tooltip = { height = 8, showText = false, showMarkers = true }, mini = { height = 10, showText = false, showMarkers = false } } }`. Skill Master's four kinds of bar at its default sizes; a host passes its own through `BarStyle`'s overrides. Read-only in effect.

### What it deliberately is not

No tick lines (what the issue called tier ticks are the segments), no drawn marker labels (Skill Master's row tooltip draws them as lines of its own), no profile reads and no class color.

## Degraded

**With the major absent there is no reorder handle, no row box and — from this version — no drag
handle either.** That is an accepted
cosmetic degradation, stated here so nobody re-solves it host-side: a host-drawn box is the drift the
change exists to remove.

With `LibKa0s-Widgets-1.0` absent — no vendored copy, or a copy whose `NEEDS_CORE` floor the host's
`LibKa0s-Core-1.0` does not meet — `LibStub("LibKa0s-Widgets-1.0", true)` answers `nil`, exactly as
for any other major. The secondary files cannot half-attach: each is paired on the shell's minor,
and one that is missing leaves only its own members `nil` (`ReorderList` and `ROW_BOX` without
`WidgetsReorder.lua`, `DragHandle` without `WidgetsDragHandle.lua`, `LineChart`, `LINE_CHART` and `ChartMath` without
`WidgetsLineChart.lua`, `Autocomplete` and `AUTOCOMPLETE` without `WidgetsAutocomplete.lua`, `CopyWindow`
without `WidgetsCopyWindow.lua`, and `Bar`, `BarStyle`, `BarCompute`, `BarText`, `BarFormatTimer`, `BarShade`,
`AcquireBar`, `ReleaseBars` and `BAR` without `WidgetsBar.lua`).
`TestStrip` and `TEST_STRIP` live in the shell, so they are present exactly when the major is; a
host with no Widgets copy shows no strip, and marks test mode however it did before.
The host must have a plan for `nil`
— both shipped consumers refuse to draw the surface that would use this widget rather than build a
dead control that opens no menu, and a host with no library also has no `CloseMenu()` to call, so any
non-click close path must itself become a no-op alongside the rest of the degraded surface. The same
holds for `CopyWindow`: with the major absent there is nothing to call, and with the major present in
a host that has no UI at all the call answers `nil` rather than raising — a host must be ready for a
`nil` handle and simply not offer the export.

A host with no Widgets copy, or one without `WidgetsAutocomplete.lua`, gets no autocomplete:
`Autocomplete` and `AUTOCOMPLETE` are `nil`, and the host's box keeps working as a plain search box
with no list under it.

A host with no Widgets copy, or one without `WidgetsLineChart.lua`, gets no chart: `LineChart` is
`nil` and there is nothing to draw with. LootHistory's `NS.MakeLineChart` seam answers `nil` in that
case and its Timeline tab says why, rather than drawing a host-side chart.

## Cross-consumer smoke check — recorded, NOT run

**`ReorderList`, at minor 8.** MultiMeters' Columns page and ConsumableMaster's priority list adopt
it together, and the adoption is only correct if a drag feels the same in both. The comparison has
no single host to live in, so it is recorded here:

- Drag a row in **both** addons in one client session. The handle art, the carried copy's alpha and
  offset from the cursor, the gold insertion line and the fade on the picked-up row must be
  identical. Any one differing means a host is overriding something it should not.
- MultiMeters' list has a boundary and ConsumableMaster's does not. Drag a shown column down past
  the divide in MultiMeters: the line must stop at it. Drag the last row of ConsumableMaster's list
  down: it must simply stay put, with no divide to stop at.

This has **not** been run — it needs a live client.


BankLedger, LootHistory and MultiMeters each replaced a hand-rolled export copy window with
`CopyWindow` at Widgets minor 6, and `LibKa0s-DebugLog-1.0` minor 12 joined them at minor 7. They
were copies of one design, so the adoption is only correct if the windows still look identical to
each other. Each host recorded its own single-addon check in its `docs/smoke-tests.md`; the
comparison across all four has no single host to live in, so it is recorded here:

- Open the CSV export copy window in all three addons in **one** client session and compare size,
  strata, backdrop alpha, monospace face and title placement. Any one of them differing from the
  other two means the descriptor is wrong, not that one host is nicer.
- Open the debug log's copy window in the same session and compare it against those three. It is
  the one caller that names its scroll frame, so it is also the one place a `scrollName` collision
  would show — a second window failing to open, or opening on top of the first, is the symptom.

This has **not** been run — it needs a live client. Until someone runs it, treat the descriptor's
visual fidelity as unverified.

**Consumer census, v1.83.0** ([`CONSUMERS.md`](../CONSUMERS.md)). No host calls or passes these, and each is kept:

- `applySkin`: no consumer as of v1.83.0, kept because it remains the whole-job hook for a host that draws `CopyWindow` its own way; every host left it at the skinning rollout for the skin owner path.
