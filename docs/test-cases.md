# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### the runner (1)

- suite inventory: tests/_kit/test_prose.lua is declined, and the decline is recorded (skipped: CLAUDE.md carries a `## Documented deviations` row keyed `localization-§5`: The kit ships a US-English gate (`tests/_kit/test_prose.lua`) and this repo leaves it unwired, running its own `tests/test_prose.lua` instead. `testing-§9` and `localization-§5` between them permit  ... — tests/test_prose.lua runs in its place)

### test_core.lua (52)

- core: IsConcatSafe is false for a table.concat-hostile value, true for a plain one
- core: SafeToString renders a secret as lib.SECRET and passes nil/booleans through
- core: MakeCloseButton draws the collection's own art when told who is asking
- core: no addon name is the multiplication sign, exactly as before
- core: an addon name the art cannot answer for falls back to the glyph
- core: the art is inset inside the click target, not filling it
- core: the icon reddens under the pointer and goes back
- core: Print joins with a space, prefixes verbatim, and routes through the injected sink
- core: sep separates the prefix from the body and may be empty
- core: a function prefix is re-read on every call
- core: a prefix that has not resolved yet prints the body alone
- core: Format applies the format string with pre-stringified args
- core: Format lands a secret in a numeric specifier as the format and its parts
- core: the default sink is DEFAULT_CHAT_FRAME:AddMessage
- core: :New refuses a descriptor with no prefix
- core: ApplySkin no-ops on a frame without SetBackdrop
- core: ApplySkin applies the skin table and both colors
- core: SKIN is the flat 1px Ka0s edge, not the 12px tooltip border
- core: ApplySkin synthesizes the inner highlight, exactly once
- core: ApplySkin survives a frame whose metatable answers every key
- core: ApplySkin tints a title and hides a divider when the frame carries them
- core: ApplySkin lays the backdrop down before anything drawn on top of it
- core: ApplySkin tolerates a frame with neither a title nor a divider
- core: ApplySkin honors an explicit skin table
- core: RGBA reads the keyed shape
- core: RGBA reads the positional shape
- core: RGBA lets the keyed shape win every channel, never mixing the two
- core: RGBA falls back per channel, so a three-element color keeps its default alpha
- core: RGBA keeps a stored false rather than swallowing it
- core: RGBA returns the defaults unchanged for a non-table
- core: RGBA does not default the defaults
- core: MakeCloseButton returns a button wired to onClick
- core: MakeCloseButton returns nil when CreateFrame is unavailable
- core: the player's class color is the client's, and nil for a class it cannot name
- core: the player's class color is memoized on SUCCESS only
- core: no unit but the player is ever cached
- core: an unresolvable unit answers nil rather than the player's color
- core: ResolveColor keeps the stored alpha under class color
- core: ResolveColor falls through to the stored rgb when the class does not resolve
- core: ResolveColor with the companion off never reaches the class palette
- core: ResolveColor answers four numbers for a swatch that was never stored
- core: SafeRegisterEvents registers around a retired name, front gate
- core: SafeRegisterEvent refuses a retired name for every AceEvent registrant, front gate
- core: SafeRegisterUnitEvent on a frame isolates a retired name, front gate
- core: SafeRegisterEvents registers around a retired name, probe frame
- core: SafeRegisterEvent refuses a retired name for every AceEvent registrant, probe frame
- core: SafeRegisterUnitEvent on a frame isolates a retired name, probe frame
- core: SafeRegisterEvent's front gate rejects without calling RegisterEvent
- core: SafeRegisterEvent on a raw frame, and with no rejected list at all
- core: SafeRegisterEvent on a Bus-stamped target is replayed after a stand-down
- core: Perf refuses to register when Core is missing or below NEEDS_CORE
- core: Perf's own stringifier renders a secret as <secret>

### test_core_follow_color.lua (9)

- core follow color: a stand-in answers for a unit that does not exist
- core follow color: a unit that exists is never replaced by the stand-in
- core follow color: ResolveColor passes the stand-in through and keeps the stored alpha
- core follow color: a class that resolves comes first, whatever the skin companion says
- core follow color: an unresolved class falls to the skin while its companion is on
- core follow color: the stand-in wins over the skin in a preview
- core follow color: the skin's alpha is the stored one when the reader gives none
- core follow color: the stored swatch when neither rung answers
- core follow color: a reader may answer a color table

### test_core_pixel_size.lua (4)

- core pixel size: PixelSize is public and __PixelSize is the same function
- core pixel size: n physical pixels in the frame's UI units, 1 by default
- core pixel size: a colon call answers what a dot call does
- core pixel size: n itself where the client or the frame cannot say

### test_core_pixel_watch.lua (10)

- core pixel watch: with no stop the walk post-hooks the frame and every ancestor (unchanged)
- core pixel watch: stopAt bounds the walk, inclusive; nothing above it gains a key
- core pixel watch: stopAt == frame hooks the frame alone
- core pixel watch: a stopAt not on the chain fails closed: only the watched frame is hooked
- core pixel watch: PixelStop(root) bounds a later walk made with no stopAt (a widget, a skin repaint)
- core pixel watch: PixelStop answers the root, refuses a non-frame, and takes a colon call
- core pixel watch: a stop registered after a walk does not undo hooks already made
- core pixel watch: the screen hook is made under a stop too, and writes no key on UIParent
- core pixel watch: a UI scale change (UIParent OnSizeChanged) still reaches the listeners under a stop
- core pixel watch: RefreshPixels runs every listener once and routes a listener's error to geterrorhandler

### test_core_icon.lua (9)

- core icon: CoreIcon minor 1 is paired on the shell and publishes the crop at 0.08
- core icon: without the shell the file loads to nothing
- core icon: IsIconArt is a file id or an Interface\Icons path, and nothing else
- core icon: IsIconArt answers false for a secret value, asking before it reads one
- core icon: CropIcon insets ICON_CROP a side, or z, and leaves what is not a Texture
- core icon: CropIcon with coords insets inside the sub-rect, a share of its own size
- core icon: SetIcon sets the texture, crops icon art and draws anything else whole
- core icon: IconFloor raises a zoom below the crop to it and keeps one above (R11)
- core icon: the library's readers fall back to 0.08 under a Core without CoreIcon

### test_core_resize.lua (26)

- resize: MakeResizable makes the frame resizable and answers the grip it built
- resize: the bounds are the options' minimum and the screen's size
- resize: explicit maxima win over the screen
- resize: with no minimum the frame's current size is the minimum
- resize: widthOnly pins the height at the minimum
- resize: a client without SetResizeBounds gets SetMinResize and SetMaxResize
- resize: a left mouse-down on the grip starts sizing from the bottom-right
- resize: any other button does not start sizing
- resize: mouse-up stops sizing and hands the new size to onResize
- resize: a resize alone leaves the frame out of the client's layout cache
- resize: a window dragged before the resize stays user-placed, exactly as a drag leaves it
- resize: OnSizeChanged runs the relayout, after any script the frame already had
- resize: no onResize is fine
- resize: without CreateFrame, or on a frame with no sizing API, nothing changes
- resize: canResize answering false refuses the mouse-down, and the mouse-up after it is inert
- resize: canResize is read at every mouse-down, not once at build
- resize: canResize is handed the frame being sized
- resize: a sizing already started finishes even if canResize turns false mid-drag
- resize: canResize never changes the grip's visibility
- resize: a canResize that is not a function is ignored
- resize: onResizeStop runs once per completed sizing, after onResize, and never from OnSizeChanged
- resize: onResizeStop does not run for a right-click or a stray mouse-up
- resize: gripParent builds the grip on another frame while sizing stays on frame
- resize: gripParent that is not a table falls back to the frame
- resize: a frame anchored to a cell comes back onto its anchor, with the new size
- resize: a window anchored to the screen is left where the drag put it

### test_core_resize_lock.lua (14)

- resize lock: Core is at minor 22
- resize lock: a grip built locked is hidden, and one built unlocked is shown
- resize lock: a mouse-down while locked is refused, before canResize is asked
- resize lock: unlocked, canResize still refuses (the two gates are AND-ed)
- resize lock: visibility reads isLocked alone, never canResize
- resize lock: grip:Sync() re-reads the lock either way
- resize lock: SyncResizeGrips(owner) syncs that owner's grips; no owner syncs every one
- resize lock: the sized frame's OnShow re-reads the lock
- resize lock: without isLocked the grip is minor 21's: shown, pressable, and never synced
- resize lock: a non-function isLocked is ignored
- resize lock: expanding a locked window keeps its grip hidden with no gripShown
- resize lock: folded, a Sync or an OnShow never shows the grip; expanded and unlocked it shows
- resize lock: a host's gripShown still decides the expanded grip
- resize lock: a host grip with no IsLocked of its own shows on expand, as at minor 6

### test_tooltip.lua (32)

- tooltip: the major registers minor 2 and publishes TIP_GAP = 2
- tooltip beside: right fits
- tooltip beside: right fits exactly
- tooltip beside: right misses by one, left fits
- tooltip beside: left preferred and fits
- tooltip beside: left preferred, misses: right
- tooltip beside: left fits exactly
- tooltip beside: bottom clamp: slides up to fit
- tooltip beside: top clamp: slides down to the top
- tooltip beside: taller than the screen: top kept
- tooltip beside: neither side fits answers nil, the fallback's cue
- tooltip beside: the tooltip never covers the group on either side
- tooltip attached: fits above: above, centered
- tooltip attached: a retired "top" chooses nothing
- tooltip attached: a retired "bottom" chooses nothing
- tooltip attached: at the screen's bottom: still above
- tooltip attached: fits above exactly
- tooltip attached: no room above: flips below
- tooltip attached: misses above by one: flips below
- tooltip attached: x clamp at the left edge
- tooltip attached: x clamp at the right edge
- tooltip attached: x clamp after the flip
- tooltip attached: no room either side: above
- tooltip attached: no room either side, retired zone
- tooltip attached: a tooltip wider than the screen keeps its left edge on screen
- tooltip launcher: upper right opens toward the center
- tooltip launcher: upper middle opens toward the center
- tooltip launcher: upper left opens toward the center
- tooltip launcher: lower right opens toward the center
- tooltip launcher: lower middle opens toward the center
- tooltip launcher: lower left opens toward the center
- tooltip launcher: the thirds and the half are read from the button's center

### test_tooltip_place.lua (20)

- tooltip place: Own: ANCHOR_NONE on the element, or on opts.owner
- tooltip place: beside: right fits, TOPLEFT on UIParent at the group's right + 2, top level with the row
- tooltip place: beside: right does not fit, TOPRIGHT at the group's left - 2
- tooltip place: beside: the comparison side is set before the point, ANCHOR_NONE-owned
- tooltip place: beside: neither side fits, centered 2 above the row; at the top, below it
- tooltip place: beside: clamped vertically, sliding only as far as needed
- tooltip place: beside: scale, a 0.8 window and a 1.0 tooltip measure in one space
- tooltip place: beside: a 0.5 tooltip's point is written in its own units
- tooltip place: beside: a companion docked right of the main window opens its tips on its right
- tooltip place: beside: a companion docked left prefers the left; the far side when that misses
- tooltip place: beside: a hidden companion drops out of the group
- tooltip place: beside: the group may be a frame, a list, a { main, panels } table or a function
- tooltip place: GroupOf: a registered ancestor decides; else the outermost frame under UIParent
- tooltip place: unreadable geometry places nothing and answers nil
- tooltip place: a secret geometry read counts as unreadable
- tooltip place: attached: above the element, centered; below only when there is no room above
- tooltip place: attached: opts is the third argument (the zone slot is retired)
- tooltip place: launcher: relative to the button, 2 off it, toward the screen's center
- tooltip place: launcher: the button's own scale (the minimap's) is applied before the third is read
- tooltip place: Replace re-runs the last placement after the tooltip grew

### test_tooltip_sites.lua (24)

- tooltip sites: an icon browser cell opens beside the browser window
- tooltip sites: the icon browser's toolbar tips attach above their control
- tooltip sites: a dropdown entry's string tip opens beside the menu
- tooltip sites: a host's tooltip renderer draws, then the library places it beside the menu
- tooltip sites: the reorder handle's tip opens beside its window
- tooltip sites: the sim panel's controls open their tips beside the panel
- tooltip sites: a HUD drag strip's tooltip attaches above the strip, owned by UIParent
- tooltip sites: tooltipOwner = "cursor" and tooltipAnchor are retired to the attached placer
- tooltip sites: a strip's mark places by its strip, not by the mark
- tooltip sites: a host placement that fails changes nothing: above the strip, never the cursor
- tooltip sites: a host placement that answers true no longer moves the strip's tooltip
- tooltip sites: a chart mark's default tooltip opens beside the chart's window group
- tooltip sites: a host's tip seam gets the legacy anchor and a fourth argument, the context
- tooltip sites: the launcher re-places its own minimap button's tooltip, and no one else's
- tooltip sites: the skin picker's toolbar controls attach their tips above
- tooltip sites: unreadable geometry attaches every chrome tip above its element by hand
- tooltip sites: a strip whose rect reads places above the strip, not its readable parent
- tooltip sites: a strip whose rect reads secret places above its nearest readable ancestor
- tooltip sites: the walk skips a secret parent for the nearest readable one further up
- tooltip sites: a readable ancestor at the screen's top takes the tooltip below it
- tooltip sites: a strip secret all the way up shows no tooltip, raises nothing, anchors nothing
- tooltip sites: a strip with unreadable geometry and no readable ancestor shows no tooltip
- tooltip sites: WidgetsDragHandleTip is at minor 3 or later, the readable-ancestor walk
- tooltip sites: a body site with unreadable geometry falls back above its element

### test_tooltip_guard.lua (3)

- tooltip guard: no library file outside the Settings-canvas Options files anchors a tooltip itself
- tooltip guard: the skin picker is read and the Settings-canvas files are not
- tooltip guard: the check is falsifiable, a planted anchor is flagged and a comment is not

### test_tooltip_follow.lua (20)

- tooltip follow: PlaceOr: a body element goes beside its group, as PlaceBeside would
- tooltip follow: PlaceOr: neither side fits, so a body tooltip attaches above (the library's own fallback)
- tooltip follow: PlaceOr: unreadable geometry falls back to BOTTOM on the element's TOP, never unplaced
- tooltip follow: PlaceOr: chrome attaches centered above, launcher points toward the center
- tooltip follow: PlaceOr: a function kind places; when it answers nil the fallback attaches above
- tooltip follow: PlaceOr: remembered as one call, so Replace re-runs the whole chain
- tooltip follow: FollowGrowth: a size change re-places the tooltip while the element owns it
- tooltip follow: FollowGrowth: another owner's tooltip is never moved, and stops the follow
- tooltip follow: FollowGrowth: OnHide ends it; a hidden tooltip is never re-placed
- tooltip follow: FollowGrowth: one next-frame pass re-places the tooltip that grew before any size event
- tooltip follow: FollowGrowth: hooked once per tooltip; a repeat hover arms no second timer
- tooltip follow: FollowGrowth: a re-placement that resizes the tooltip does not re-enter
- tooltip follow: FollowGrowth: nil stops it; a non-table, forbidden or unhookable tooltip answers false
- tooltip follow: HideFor: hides only while the owner still owns the tooltip
- tooltip follow: HideFor: with no GetOwner, IsOwned decides (a plain true only)
- tooltip follow: HideFor: the tooltip defaults to GameTooltip
- tooltip follow: ShowLines: owns at ANCHOR_NONE, fills, shows, then places
- tooltip follow: ShowLines: a skin owner's gtip tokens color the title and lines
- tooltip follow: ShowLines: nothing to show shows nothing; follow = true follows growth
- tooltip follow: ShowLines: follow with opts.owner follows the owner, and Replace still places for el

### test_tooltip_block.lua (28)

- tooltip block: the major is published at minor 5 with its module row
- tooltip block: HookType registers one client post call per data type, resolved by name
- tooltip block: UnhookType swaps the list: the trampoline stays and calls nothing for the removed fn
- tooltip block: one hook's error reaches the error handler and the next hook still runs
- tooltip block: the trampoline reaches a newer dispatcher at call time (a minor upgrade)
- tooltip block: HookType answers false without TooltipDataProcessor, without the type, or without a function
- tooltip block: HookType answers false on a client without TooltipDataProcessor
- tooltip block: HookType answers false where the enum lacks Currency (a client without it)
- tooltip block: ItemID and CurrencyID read data.id, else the hyperlink, and nothing else
- tooltip block: a secret id, hyperlink or data table answers nil and is never compared
- tooltip block: Writable needs AddLine and AddDoubleLine and refuses a forbidden tooltip
- tooltip block: IsComparison matches ShoppingTooltip%d$ by name
- tooltip block: ShownItemID reads a shown tooltip's GetItem link, or its own Item data
- tooltip block: LeftLine, RightLine and NumLines read the named lines; a secret count answers nil
- tooltip block: NewBlock needs a name and answers the same block for the same name
- tooltip block: Guard is per block: a re-entry of the same block writes nothing, another block runs
- tooltip block: Guard releases the busy flag before raising again
- tooltip block: Guard brackets the call into perf.Note while perf.on
- tooltip block: Guard passes perf.Note false, observed at top level, when the spec names no parent
- tooltip block: Guard passes the spec's perfParent as the observed parent
- tooltip block: Guard still records through a host facade whose Note takes two arguments
- tooltip block: Guard's placement reaches a real Perf capture as an observation
- tooltip block: NewBlock refuses a perfParent that is neither a bucket key nor false
- tooltip block: Mark holds until the tooltip clears or hides, hooking each script once (HasScript checked)
- tooltip block: one watch per tooltip across blocks; each block clears only its own mark
- tooltip block: Mark refuses a forbidden tooltip and a nil key
- tooltip block: a raising onClear reaches the error handler and the other blocks still clear
- tooltip block: a block made by an older minor takes this minor's methods (one shared metatable)

### test_tooltip_block_paint.lua (22)

- tooltip block paint: AppendRows writes single and double lines in their tokens and answers the first index
- tooltip block paint: AppendRows paints only the first n of a reused array, and uses the call's colorOf first
- tooltip block paint: AppendRows without colorOf reads the skin as the block's owner (Ka0s Default unregistered)
- tooltip block paint: AppendRows answers true for a secret line count, false for a forbidden tooltip
- tooltip block paint: Separator hangs a one-pixel rule from the spacer line by anchors, inset and tinted
- tooltip block paint: a repeat claim sets nothing; a clear leaves it shown until the next frame's sweep
- tooltip block paint: Separator with no line drops it now; a moved line re-anchors it
- tooltip block paint: Separator answers false for a forbidden, unnamed or textureless tooltip
- tooltip block paint: Separator defaults to the divider token, the white square and an 8 unit inset
- tooltip block paint: a skin change repaints the separator of a block whose owner is a skin owner
- tooltip block paint: Repaint paints every separator again from the block's colors now
- tooltip block paint: LineFont points the string at the block's role font, never SetFont, and the clear puts it back
- tooltip block paint: LineFont reads each font once per call, on a first touch and on a warm refill
- tooltip block paint: LineFont takes a size function of the string's own size (a header offset, a half gap)
- tooltip block paint: LineFont leaves alone a string at the size, an explicit font, a secret font and no CreateFont
- tooltip block paint: LineFont draws nothing on a client without CreateFont
- tooltip block paint: Hang anchors a region on a line, re-anchors only on a move, and sweeps the unclaimed
- tooltip block paint: Hang: a region claimed again by a refill is still swept after a later clear with no refill
- tooltip block paint: Hang answers false for a forbidden tooltip, a missing line or no region
- tooltip block paint: MinWidth widens the shared tooltip and the clear resets width and line spacing
- tooltip block paint: ReleaseAll takes everything down now: separator, hung regions, fonts, width and marks
- tooltip block paint: a repeat hover allocates nothing (separator, font, hang, mark, guard)

### test_tooltip_block_roles.lua (22)

- tooltip block roles: TooltipBlockRoles is published at minor 4, paired on the shell's minor 5
- tooltip block roles: Rule draws one hairline per line asked, each hung from its own line
- tooltip block roles: Rule beside the separator: both kept, neither takes the other's texture
- tooltip block roles: Rule defaults to the divider token, the white square and an 8 unit inset
- tooltip block roles: a refill at the same lines reuses every texture and sets nothing
- tooltip block roles: the sweep hides the rules a refill did not claim, and a later fill reuses them
- tooltip block roles: a hide sweeps every rule; a clear with no refill sweeps them too
- tooltip block roles: Rule answers false for a forbidden, unnamed or textureless tooltip, a missing line or no line
- tooltip block roles: DropRules takes every rule down now; ReleaseAll takes rules and bands down
- tooltip block roles: Repaint paints every rule and band again from the block's colors now
- tooltip block roles: a skin change repaints the rules of a block whose owner is a skin owner
- tooltip block roles: Band tints a strip behind a line: inset, centered on it, its font's size plus the pad
- tooltip block roles: Band takes a token, an inset and a height; several bands on one tooltip
- tooltip block roles: the role table: Character Ledger's tokens and size steps
- tooltip block roles: every role token resolves to a color through the block (Ka0s Default unregistered)
- tooltip block roles: RoleColor reads the role's side; an unknown role reads row
- tooltip block roles: RoleText wraps text in the role's color escape
- tooltip block roles: RoleFont draws a line in its role's size: from a base, or the string's own size
- tooltip block roles: AppendRoles writes each line in its role's colors, sizes, rules and bands
- tooltip block roles: AppendRoles without band draws none; with fonts = false sizes nothing; n paints the first n
- tooltip block roles: AppendRoles answers true for a secret line count and decorates nothing, false when forbidden
- tooltip block roles: a repeat fill allocates nothing (rules, bands, role fonts and colors)

### test_tooltip_block_header.lua (22)

- tooltip block header: the defaults are published, the step is the shared title step
- tooltip block header: a title: the spacer with the separator on it, the title in its color two points up
- tooltip block header: a right side stays at the line's own size, in the value color or the token asked for
- tooltip block header: rule is a Separator opts table, or false: no line and no spacer
- tooltip block header: the separator switched off comes down at once, a plain line count or not
- tooltip block header: a step from 0 to 6: whole points, held in the range, the default when it is no number
- tooltip block header: the step is over the size of the font the string came in, not a fixed 14
- tooltip block header: a step moved to 0 on a tooltip not cleared since draws the title at its own size
- tooltip block header: a small gap under the title: a line of its own at GAP points, or none for a title alone
- tooltip block header: Gap writes one gap line and answers it; nothing where it cannot be sized or written
- tooltip block header: Hint closes the block: the same gap, then the key line in the hint role's color and size
- tooltip block header: Hint: a base size, no gap when told, no text, a forbidden tooltip and no plain line count
- tooltip block header: a repeat fill with a gap and a hint allocates nothing
- tooltip block header: AppendRows goes on under it, its own first line the one after the title
- tooltip block header: two blocks on one tooltip each draw their own header the same
- tooltip block header: a live size change: LineFont with HEADER.font moves every title of the block
- tooltip block header: no plain line count: the lines are written, nothing is decorated, no index is guessed
- tooltip block header: a forbidden tooltip or no title writes nothing
- tooltip block header: without CreateFont the title keeps the line's own size and the rest stands
- tooltip block header: the clear puts the font back; the line waits for the sweep, and a refill keeps it
- tooltip block header: another addon's font on the show is put back on the title, and ReleaseAll takes all of it down
- tooltip block header: a repeat fill allocates nothing and sets no region again

### test_tooltip_block_show.lua (13)

- tooltip block show: TooltipBlock is at minor 5 and TooltipBlockRoles at 4, paired
- tooltip block show: another addon's OnShow repoint is put back on the role fonts, with one re-layout
- tooltip block show: no repoint, no re-layout
- tooltip block show: the re-layout's own show is not reasserted again (re-entry guard)
- tooltip block show: after the clear nothing is reasserted
- tooltip block show: a skin whose hook runs after the library's is put back on the next frame
- tooltip block show: a string the host put back itself through RestoreFonts is not reasserted
- tooltip block show: a role line drawn by AppendRoles is reasserted too
- tooltip block show: OnShow is hooked once per tooltip, by every block, and never on one no block touched
- tooltip block show: every block's held strings on the tooltip are put back
- tooltip block show: a forbidden tooltip is left alone on show
- tooltip block show: a raising re-layout is swallowed and the guard released
- tooltip block show: a warm show allocates nothing

### test_env.lua (9)

- env: GetAddOnMetadata reads the TOC through C_AddOns
- env: GetAddOnMetadata never reads the removed bare global
- env: Version answers the TOC version
- env: Version prefers the TOC over the fallback
- env: Version returns the fallback when the TOC cannot be read
- env: GetPlayerMapID asks C_Map for the player's map
- env: GetPlayerMapID answers nil without C_Map
- env: GetZone answers zone and subzone
- env: GetZone answers empty strings, never nil, when the readers are absent

### test_compat.lua (64)

- compat: registers minor 6 with exactly the twenty-three public members
- compat: the Core floor keeps the major absent from a payload without Core
- compat: the source reads every global bare, never through the global table
- compat: IsSecret is false for every value when the client has no secrets system
- compat: IsSecret asks the client's own test
- compat: IsSecret normalizes a truthy non-boolean answer to true
- compat: CanAccess asks canaccessvalue where it exists
- compat: CanAccess without canaccessvalue is 'accessible unless secret'
- compat: CanAccess with neither global answers true, nil included
- compat: a secret that is accessible is still not a safe key
- compat: IsSafeKey(nil) is false with and without the secrets system
- compat: IsSafeKey is true for plain values, and v ~= nil with no system
- compat: Core's concat probe answers a different question and is not duplicated
- compat: GetSpellInfo flattens C_Spell's table into exactly six values
- compat: GetSpellInfo's modern rung is authoritative when it answers nil
- compat: GetSpellInfo remaps the legacy global's real shape, dropping the rank
- compat: GetSpellInfo answers a single nil when neither rung exists
- compat: GetSpellInfo takes a number or a string and calls no rung for anything else
- compat: GetSpellInfo passes a secret field through untouched
- compat: GetSpellInfo answers a single nil when the legacy global has no name
- compat: GetSpellName answers from C_Spell.GetSpellName first
- compat: GetSpellName falls to C_Spell.GetSpellInfo's name when the top rung is nil
- compat: GetSpellName treats a plain empty string as no answer
- compat: GetSpellName reads C_Spell.GetSpellInfo when C_Spell.GetSpellName is absent
- compat: GetSpellName on the legacy global returns its first value only
- compat: GetSpellName answers nil when no rung exists
- compat: GetSpellName returns a secret untouched and asks IsSecret before anything else
- compat: GetSpellName(nil) answers nil and calls no rung
- compat: GetSpellTexture returns one value, dropping the client's original icon
- compat: GetSpellTexture's modern rung is authoritative when it answers nil
- compat: GetSpellTexture falls back to the legacy global, one value
- compat: GetSpellTexture answers nil with no rung, and for a nil id calls none
- compat: GetSpellCooldown returns the modern table's five values in order
- compat: GetSpellCooldown reads a missing isEnabled as true and only true as active
- compat: GetSpellCooldown answers the inert tuple for a nil info table
- compat: GetSpellCooldown passes secret timings through without touching them
- compat: GetSpellCooldown derives isActive on the legacy global
- compat: GetSpellCooldown reads a zero legacy duration as not active
- compat: GetSpellCooldown reads a legacy isEnabled of 0 or false as disabled
- compat: GetSpellCooldown never orders a secret legacy duration
- compat: GetSpellCooldown is inert with no rung and calls none for a bad id
- compat: GetSpecialization prefers the namespaced reader, even its nil, one value
- compat: GetSpecialization falls back to the global, one value
- compat: GetSpecialization answers nil when neither reader exists
- compat: GetSpecializationInfo passes the namespaced multi-return through exactly
- compat: GetSpecializationInfo uses the global only when the namespaced reader is absent
- compat: GetSpecializationInfo(nil) calls no reader, and nil when none exists
- compat: with every rung removed each member answers the documented absent value
- compat: a host patching the shared table does not change another member's answer
- compat: client retail (the live shape: the Camelot constant is nil) is Retail, not Forever
- compat: client forever is Forever, and never Retail even though MAINLINE is set
- compat: client unknown (both project constants nil) is neither, never Forever
- compat: the client is read at call time, so flipping the mock changes the answer
- compat: ForClient answers nil and both for every client, and a list by membership
- compat: ForClient accepts both inside an array, on every client
- compat: ForClient raises on an unknown token, from any client, before it matches
- compat: the active kit profile is the client the library sees
- compat: the spec readers answer from C_SpecializationInfo on Forever, with no legacy global
- compat: the spec readers answer nil without raising on Forever when the namespace is absent
- compat: with regional names a unit is its whole name, and the realm is nil
- compat: without regional names UnitCharacterName is UnitName's two values
- compat: the character and realm keys are AceDB 40's, on both shapes
- compat: the ruleset follows AceDB 40's order
- compat: a secret name part is never concatenated

### test_compat_containers.lua (30)

- compat containers: the pattern table is published, one row per client, anchored
- compat containers: writing to the published table changes no answer
- compat containers: Retail's groups come by name, the type constants and the keyring excluded
- compat containers: WoW Forever's bags hold the keyring, and it declares no account bank
- compat containers: a client that is neither reads Retail's bags and bank and no account bank
- compat containers: no id belongs to two groups and no group lists an id twice
- compat containers: the patterns are case-sensitive and anchored at both ends
- compat containers: the pre-tab bank series is matched, and two names for one id count once
- compat containers: with no Enum.BagIndex the bags are 0..5 and the bank groups empty
- compat containers: every call answers fresh tables
- compat containers: the client and the enum are read at call time
- compat containers: CanViewCharacterBank asks C_Bank.CanViewBank for Enum.BankType.Character by name
- compat containers: CanViewCharacterBank normalizes the answer to a boolean
- compat containers: CanViewCharacterBank is nil when the build cannot tell
- compat containers: a secret CanViewBank answer reads as cannot tell, never tested
- compat containers: NumPurchasedBankTabs reads the bank type by name
- compat containers: NumPurchasedBankTabs is nil without the API, the member or a plain number
- compat containers: NumPurchasedBankTabs with a name that is not a string calls nothing
- compat containers: BankerKind names the bank each banker type opens
- compat containers: BankerKind reads the enum by name, so a renumbered or older build follows
- compat containers: BankerKind is nil without the enum, and never compares a secret
- compat containers: a bank whose remembered containers all answer is ready
- compat containers: visit 2 with a partly loaded bank names the containers still at 0, sorted
- compat containers: a tab that never had slots, or that the shape does not carry, never blocks
- compat containers: with no memory and no purchase count the first read is taken as found
- compat containers: a first visit with fewer containers answering than bought tabs is the marker
- compat containers: with a memory the purchase count is not consulted
- compat containers: UnreadyBankContainers is pure: it reads no client and changes no input
- compat containers: on the active kit profile the library picks that client's row
- compat containers: on the active kit profile the character bank is viewable

### test_role.lua (29)

- role: registers minor 1 with exactly its public members
- role: the Core floor keeps the major absent from a payload without Core
- role: the source reads every global bare, never through the global table
- role: the talent seed names three valid roles for each of the nine classic classes
- role: Spec answers the active spec's id and name through Compat, exactly two values
- role: Spec answers nil for no spec, a zero id and a secret id
- role: SpecsForClass lists a class's specs from the client, in index order
- role: SpecsForClass with no class reads the player's own
- role: SpecsForClass falls to the globals when the namespaced rungs are absent
- role: SpecsForClass is an empty table for an unknown class, a missing API or a secret
- role: Groups lists Forever's talent groups in display order with the points spent
- role: Groups is empty on Retail even where C_Traits answers
- role: Groups takes the config from GetActiveConfigID and the tree from the spec when needed
- role: Groups reads a group with no currency entry as zero points
- role: Groups is empty when C_Traits, the config or the tree is missing
- role: Resolve answers the player's override first, over every other rung, and never saves it
- role: Resolve ignores an override that is not a role
- role: Resolve answers the group-assigned role next
- role: Resolve passes over NONE, a secret and an absent UnitGroupRolesAssigned
- role: Resolve on Forever answers the talent group with the most points
- role: Resolve on Forever falls through a tie, zero points and an unseeded class
- role: Resolve on Retail never reads the talent groups
- role: Resolve answers the spec API's role, and saves it with the spec id
- role: Resolve answers the saved role when the client cannot, and does not rewrite it
- role: Resolve accepts no store, and answers without writing
- role: a resolved answer updates store.last in place
- role: without Compat, the override and the saved role still answer
- role: SetOverride sets a valid role and clears with nil
- role: SetOverride raises on an unknown role and on a store that is not a table

### test_lifecycle.lua (22)

- lifecycle: the major is registered and floors on Core
- lifecycle: the reserved hold keys are exported rather than spelled per host
- lifecycle: New refuses a descriptor missing any required field
- lifecycle: a fresh latch is up, holds nothing, and has fired nothing
- lifecycle: the first hold stands down, and the callbacks take no arguments
- lifecycle: holding a key already held is a no-op and does NOT stand down again
- lifecycle: releasing a key that is not held is a no-op and does NOT stand up
- lifecycle: Hold(a); Hold(b); Release(a) stands down ONCE and never stands up
- lifecycle: Hold; Release; Hold fires down, up, down — in that order, once each
- lifecycle: hold order is irrelevant to the edge count, in both directions
- lifecycle: the perf hold released under a live disabled hold leaves the addon down
- lifecycle: Set(key, truthy) holds and Set(key, falsy) releases
- lifecycle: Set is idempotent in both directions
- lifecycle: Reevaluate fires nothing when the set has not crossed
- lifecycle: Holds answers a FRESH sorted array, not the internal table
- lifecycle: the library prints nothing unless a line is asked for
- lifecycle: PrintHolds with no host printer answers false rather than raising
- lifecycle: a raising standUp still leaves the hold set empty and the latch up
- lifecycle: a raising standDown leaves the hold taken, so the release path still works
- lifecycle: a standDown that releases a hold fires standUp nested, and the latch ends up
- lifecycle: Hold and Release refuse a key that is not a non-empty string
- lifecycle: two latches share nothing

### test_lifecycle_debug.lua (14)

- lc debug: Lifecycle is at minor 4
- lc debug: the first hold writes one stand-down line with the hold and the set, before standDown
- lc debug: the last release writes one stand-up line with the empty set, before standUp
- lc debug: Set routes to the same lines as Hold and Release
- lc debug: a full down-up-down cycle writes one line per edge, in order
- lc debug: a second hold while down fires no edge and writes no line
- lc debug: releasing one of two holds fires no edge and writes no line
- lc debug: no-op calls write nothing (re-hold, release unheld, Reevaluate, PrintHolds)
- lc debug: a raising standDown still leaves its line in the log
- lc debug: a nested edge from inside standDown logs in the order the edges ran
- lc debug: no debug in the descriptor stays silent and the edges still fire
- lc debug: a non-function debug field is ignored, not called
- lc debug: a sink that raises does not strand the latch half down
- lc debug: PrintHolds' chat line is unchanged by the sink

### test_stepper.lua (19)

- stepper: Stepper is at minor 3, with the owner's 5 ms budget
- stepper: New refuses a descriptor with no name or no step
- stepper: Start never steps in the caller's frame, then one step a frame until done
- stepper: a second Start while armed keeps the one run
- stepper: the descriptor's budget reaches the step
- stepper: Stats counts steps, ms, the largest step and the steps over twice the budget
- stepper: the debug sink gets one line for a step over budget and one when the run ends
- stepper: with no debugprofilestop it still steps and counts, the ms fields nil
- stepper: a new Start after a finished run counts afresh, and runs adds up
- stepper: a step that raises arms nothing, and Start arms it again
- stepper: a step landing in a skipped frame takes no step and goes on the next frame
- stepper: a hold keeps every stepper off until its release, and the release's frame is skipped
- stepper: FrameFree answers false under a hold or in a skipped frame
- stepper: in combat it takes no step and waits for PLAYER_REGEN_ENABLED, then goes on
- stepper: combat = run steps in combat
- stepper: Cancel leaves nothing armed and a later Start goes on
- stepper: Cancel ends a combat wait, so combat's end arms nothing
- stepper: a latch that is down stops a step and refuses Start
- stepper: with no C_Timer.NewTimer, Start arms nothing and answers false

### test_stepper_idle.lua (12)

- stepper idle: the idle delay is a few seconds, the members are there
- stepper idle: a job runs IDLE_DELAY after PLAYER_ENTERING_WORLD, never before, once
- stepper idle: a key queued twice is one job; the first fn is the one kept
- stepper idle: one job a frame, in the order queued
- stepper idle: a job queued after the idle moment runs on the next free frame
- stepper idle: a later loading screen arms nothing again
- stepper idle: only PLAYER_ENTERING_WORLD anchors the moment, IsLoggedIn arms nothing
- stepper idle: in combat it waits for PLAYER_REGEN_ENABLED, then runs on a later frame
- stepper idle: a skipped frame or a hold puts the job off a frame
- stepper idle: RunIdle runs a queued job now and the idle moment skips it
- stepper idle: a job that raises reaches the error handler and costs no other job
- stepper idle: WhenIdle refuses an empty key or a missing fn

### test_stepper_announce.lua (26)

- announce: Stepper is at minor 3 with Announce, its strings, its job keys and a 3 s linger
- announce: Host refuses a missing key or print, and Active says whether any host is registered
- announce: one end line with each job's time once all ended, and no start line
- announce: a job running for many frames prints nothing until its end line
- announce: a job beginning and ending in one frame prints its end line alone
- announce: a job chaining on a done one within the linger joins its end line
- announce: a job beginning after the summary closed opens a new one
- announce: the linger handle is ANNOUNCE_LINGER seconds, and a Begin within it cancels it
- announce: a shared job prints once with two hosts, from the first registered that takes part
- announce: a host is attributed only the shared jobs its `shared` lists
- announce: a disabled host is silent, and the other host takes the shared job
- announce: a host turned off before a line is due drops its summary unprinted
- announce: a raising enabled() reads off and reaches the error handler
- announce: the time is wall time on debugprofilestop, read with no debug gate
- announce: without debugprofilestop the time is GetTime's
- announce: combat starting while a job runs notes it paused; End's paused says the same
- announce: nothing begins in combat
- announce: the host's L and label replace the library's words, and an ANNOUNCE_START it carries is never read
- announce: Drop forgets a job unprinted; a summary left empty closes silently
- announce: a host's print that raises reaches the error handler and costs nothing else
- announce: with no host every call is false, prints nothing, arms nothing and allocates nothing
- announce: New refuses an announce or host that is not a non-empty string
- announce: a stepper with announce begins at its first real step and ends with its steps
- announce: a stepper's combat wait is noted paused, and Stats says so
- announce: a canceled stepper's job is dropped unprinted, and a stepper without announce says nothing
- announce: a stepper whose shared job key another seam runs does not double it

### test_stepper_index.lua (22)

- stepper index: StepperIndex is at minor 1 and the major's key is 3.1
- stepper index: New refuses a descriptor without name, sources or build
- stepper index: unchanged sources do no work
- stepper index: a source that changes mid-build restarts the build
- stepper index: the old index answers until the new one is complete
- stepper index: no step in combat
- stepper index: same keeps the data and adopts the new sources
- stepper index: a same that says no builds
- stepper index: extend answers the new data, and nil falls back to a build
- stepper index: with no source there is nothing to build
- stepper index: Finish goes on from the steps; Finish(true) starts over
- stepper index: a build that raises clears the job and raises from the step
- stepper index: one slice is shared by two indexes
- stepper index: with a clock, a step ends once its budget is spent, and true reads the clock at once
- stepper index: a tick outside a step does nothing, and nil is the owner's budget
- stepper index: the notice begins and ends once, and is dropped when a build raises
- stepper index: New refuses a store without load or save
- stepper index: saved data built from today's sources is done and nothing is built
- stepper index: saved data from other sources answers while same or build works
- stepper index: a load that answers nil builds, and SaveStep saves that once
- stepper index: saving waits for combat and drops a half-saved index that was replaced
- stepper index: a cycle that only loads begins no notice

### test_bus.lua (30)

- bus: the major is registered and reports its file minor
- bus: the major is absent without Core, and with a Core below its floor
- bus: New refuses a descriptor without name, and a non-function isDown
- bus: the documented degradation stub matches the live surface
- bus: NewTarget answers a fresh target per call, and two receivers both hear one message
- bus: SendMessage on a tracked target is left raw, and reaches others while its own are down
- bus: the record follows every wrapper, and UnregisterAllEvents leaves messages alone
- bus: StandDown takes events AND messages down and answers the entry count
- bus: StandDown keeps the record and StandUp replays it
- bus: StandUp replays the record as it is NOW, not a snapshot taken at StandDown
- bus: a registration made while down is recorded and NOT live until StandUp
- bus: StandDown and StandUp are idempotent
- bus: re-registering a key replaces the entry in place and never duplicates it
- bus: every handler form survives the round trip with CallbackHandler's arguments
- bus: a raw register that raises while up reaches the caller and is not recorded
- bus: one entry that raises on replay does not stop the others, and StandUp never raises
- bus: a rejected entry is dropped from the record
- bus: StandUp is refused while isDown answers true, and the bus stays down
- bus: composed with Lifecycle, releasing one hold under another leaves the bus down
- bus: a re-embedded target is re-stamped at the next edge, so later registrations stand down
- bus: after a re-stamp, a registration made while down is recorded and not live
- bus: the re-stamp adopts the new raw member and counts a target once
- bus: a target only CallbackHandler holds survives StandDown and a full GC
- bus: a target emptied by its owner leaves the bus, which then holds nothing of it
- bus: two buses share nothing
- bus: the bus prints nothing across a full cycle
- bus: without AceEvent-3.0, NewTarget answers nil and the rest answer zero
- bus: Catalog accepts a conforming table and answers a fresh copy of it
- bus: Catalog refuses each malformed declaration, naming what is wrong
- bus: the catalog is strict on read and on write

### test_schema.lua (34)

- schema: the major is registered and reports its own live version
- schema: the module refuses to register without Core, and registers with it
- schema: the lib-level surface is exactly the six pure members
- schema: the instance surface is exactly the documented member list
- schema: the reference stub carries the whole surface, lib level and instance
- schema: the reference stub reaches neither the library nor the suite
- schema: the stub completes writes, in the live seam's order and to the same store
- schema: the stub's SetMany is all or nothing, and lands what the live batch lands
- schema: the stub writes a writeThrough path through, as the live seam does
- schema: the stub's Reset All sweep resets rows and keeps the sweep veto
- schema: the stub's lib level answers as the library's does on the same inputs
- schema: L overrides a STRINGS key, and a synthesizing L does not mask the rest
- schema: SplitPath memoizes by identity, drops empty segments, tostrings a number
- schema: Read walks a nested path and answers nil at every absence
- schema: Write creates intermediates and repairs a non-table one
- schema: SameValue compares scalars, -0, nested tables, both directions
- schema: a warm Read allocates nothing
- schema: New refuses a descriptor without rows and holds rows by reference
- schema: FindRow is first-wins, skips path-less rows, and refuses a non-string
- schema: AddRows appends, inserts at the head in order, and clamps past the end
- schema: a head insert re-indexes, so a new duplicate becomes the first
- schema: a host's in-place removal is seen after Reindex and not before
- schema: a healthy schema validates to zero errors and resolves every stored row
- schema: each shape error is counted and printed once
- schema: an unresolvable path is missing; sessionOnly, nil roots and bound rows are exempt
- schema: types defaults to the four widget types and a host set replaces it
- schema: Validate with no print still counts, silently
- schema: one row's errors print in field order, and its missing line prints after them
- schema: a non-string or empty path is labeled as given and is never a stored path
- schema: defaultsRoot gets the split parts and the row, and its first may be a string
- schema: a malformed spec falls back field by field
- schema: two instances share nothing
- schema: a note row needs no path and no value, under any host `types`
- schema: a note with no text or with a path is an authoring error

### test_schema_write.lua (41)

- schema: an unknown path is refused and nothing is stored or called
- schema: a write logs, then reacts, then announces, once each, and copies a table
- schema: a validate refusal names the path and carries why, and nothing happens
- schema: a bare-false validate is refused with why = nil
- schema: an instance-rooted write reaches the named instance, not the active one
- schema: an absent instance is refused with the resolver's reason, after validate
- schema: a resolver answering nil with no reason is refused as NO_ROOT
- schema: a row with its own set stores through it and never resolves a root
- schema: a sessionOnly row without set stores nothing and still reacts and announces
- schema: the inverted minimap row stores the inverse and reads back the value
- schema: debugEnabled false means neither debug nor format runs
- schema: the Set line carries format(row, v) when given and the value otherwise
- schema: with no debug, announce or format the seam still stores and reacts
- schema: a raising onChange propagates after the store and the line, before announce
- schema: Set resolves before it validates, and validate and the tail see the resolved id
- schema: a resolver naming no id leaves the caller's, and a false id is still an id
- schema: a closure or sessionOnly row hands validate and the tail the caller's id as given
- schema: Set answers one value on success, two on a refusal, three on an invalid value
- schema: a format answering nil falls back to the value's text on the Set line
- schema: Get answers an interior node for a path with no row, and nil past a leaf
- schema: every instance member works taken as a bare value, without self
- schema: Default is a deep copy and nil for an unknown path
- schema: ApplyDefault writes through Set, and refuses a row with nothing to restore
- schema: ApplyDefault's table default is stored as a copy
- schema: resetExempt vetoes a sweep inside a bracket and not a named reset outside one
- schema: a bracket mutes per-row lines and closes with one line counting changed rows
- schema: nested brackets are one act, one line, the outermost act and scope
- schema: a profile reset at any level silences the bracket
- schema: an error at any level marks the line stopped
- schema: an unpaired BulkEnd is a no-op and never drives the depth negative
- schema: BulkRun re-raises the same error value, closes the bracket, marks the line
- schema: BulkRun hands fn an info table whose profileReset silences the line
- schema: BulkAdd feeds the open bracket's tally and does nothing outside one
- schema: a closure row that stores what it already held counts 0 (read-back tally)
- schema: a raising onChange inside a bracket still counts the write that landed
- schema: the bulk line honors debugEnabled
- schema: CountOffDefault counts stored rows off default and honors pred
- schema: CountOffDefault with no root counts exactly the rows that have a default
- schema: ResetCounted leaves the count pending for exactly one consumer
- schema: ResetCounted re-raises unchanged and clears the pending count
- schema: ConsumeResetCount while a bracket is open closes it with no line

### test_schema_batch.lua (22)

- schema batch: the instance carries SetMany at minor 2
- schema batch: one invalid entry stores nothing, calls nothing, and names its index
- schema batch: an unknown path refuses the whole batch
- schema batch: a normalize refusal inside a batch refuses it whole
- schema batch: a valid batch stores every entry, runs every onChange, announces once
- schema batch: every store lands before the first onChange runs
- schema batch: without announceBatch, announce runs once per write, after the reactions
- schema batch: with an act the batch is one bracket and one line counting the rows it moved
- schema batch: a raising onChange still closes the batch's bracket, and the stores stand
- schema batch: an empty batch stores nothing and answers true
- schema batch: Set stores normalize's value and hands it to onChange and announce
- schema batch: normalize answering nil, why refuses with INVALID and stores nothing
- schema batch: normalize runs only after validate accepts
- schema batch: a normalize refusal comes before a missing root
- schema batch: Get hands the instance id to a row's own get
- schema batch: ApplyDefault(row, id) writes through Set with that id
- schema batch: a writeThrough path with no row is stored raw, logged and announced
- schema batch: a row-less path NOT in writeThrough is still refused and never stored
- schema batch: a writeThrough path that HAS a row takes the row and its validate
- schema batch: a writeThrough store is a copy, and a missing root still refuses
- schema batch: a writeThrough write inside a bracket joins its tally, and SetMany takes it
- schema batch: a malformed writeThrough list keeps only its non-empty strings

### test_pool.lua (23)

- pool: New hands back an empty pool
- pool: New hands back a DISTINCT pool each call
- pool: Acquire builds when the free list is empty, and shows what it hands back
- pool: a released object is REUSED rather than rebuilt
- pool: ReleaseAll hides every active object and returns it to free
- pool: ReleaseAll on an empty pool is a no-op
- pool: the `before` hook runs on each object, before it is hidden
- pool: a nested release through the hook empties both levels
- pool: acquire-release-acquire preserves object identity
- pool: acquire order survives a release — rank n comes back to rank n
- pool: NewKeyed hands back an empty keyed pool
- pool: AcquireKeyed files the object under its key, and shows it
- pool: AcquireKeyed reuses a released object rather than rebuilding
- pool: ReleaseAllKeyed hides every active object and returns it to free
- pool: ReleaseAllKeyed hands the key to the before hook
- pool: ReleaseAllKeyed on an empty pool is a no-op
- pool: AcquireKeyed twice on one key replaces nothing and leaks nothing
- pool: keyed acquire-release-acquire preserves object identity
- pool: ReleaseAll RAISES on a keyed pool rather than silently recycling nothing
- pool: ReleaseAll still accepts an ordinary array pool untouched
- pool: CountsKeyed counts a keyed active map that Counts cannot see
- pool: the ReleaseAll guard cannot catch keys that are themselves 1..n
- pool: a keyed release is unaffected by ordering — the key is the mapping

### test_item.lua (23)

- item: ItemIDFromLink pulls the id out of a full link
- item: ItemIDFromLink accepts a bare itemString
- item: ItemIDFromLink answers nil for anything that is not a link
- item: BonusIDsFromLink reads the declared bonus ids in link order
- item: BonusIDsFromLink accepts a bare itemString
- item: BonusIDsFromLink answers an empty table for an item with no bonuses
- item: BonusIDsFromLink stops at the declared count when modifiers follow
- item: BonusIDsFromLink keeps empty fields so positions hold
- item: BonusIDsFromLink skips a non-numeric field
- item: BonusIDsFromLink answers nil for anything that is not an item
- item: BonusIDsFromLink answers the same for a |cff link and a |cnIQ link
- item: QualityFromLink reads the quality out of a legacy |cff hex prefix
- item: QualityFromLink reads the 11.1.5+ |cnIQ<n> link color
- item: QualityFromLink retries a quality map that was built empty
- item: QualityFromLink answers nil for an uncolored or absent link
- item: QualityFromLink answers nil for a color no quality uses
- item: QualityLabel prefers the client's localized label
- item: QualityLabel falls back to the static English map
- item: QualityLabel defaults to Poor when given nothing
- item: QualityLabel stringifies a quality it does not know
- item: LoadItem asks the client to cache the id
- item: LoadItem fires the callback once the item is loaded
- item: LoadItem is inert without an id or without the API

### test_foreverdb.lua (36)

- foreverdb: registers minor 12 with exactly its public members
- foreverdb: WorldToMap and Spots are ForeverDBSpots.lua's; the shell alone has neither (minor 11)
- foreverdb: the Core floor keeps the major absent from a payload without Core
- foreverdb: the source reads every global bare, and calls LoadAddOn once per addon
- foreverdb: loading the library loads nothing; the first lookup is the load
- foreverdb: on Retail Available answers false, client, and nothing loads
- foreverdb: without Compat the client is taken as not Forever
- foreverdb: a missing addon answers false, missing, without a load attempt
- foreverdb: a failed load answers the client's reason, once a session
- foreverdb: a global that is not a table answers false, reshaped
- foreverdb: no C_AddOns at all answers missing
- foreverdb: without DoesAddOnExist, GetAddOnInfo's MISSING reason decides
- foreverdb: already loaded by another addon, nothing loads it again
- foreverdb: the answer is kept for the session, and __reset asks again
- foreverdb: in combat the base load is refused with combat, not kept, and loads once out of it
- foreverdb: in combat an addon already loaded by another addon still answers
- foreverdb: off WoW Forever the answer is client, in combat too
- foreverdb: NPC maps the row's positions and the faction
- foreverdb: Item maps the row's first eight positions
- foreverdb: Object answers the row's name, and no answer without one (minor 3)
- foreverdb: Object reads a non-string or empty name as no answer, and a missing obj table
- foreverdb: Quest maps the row and resolves givers and enders by kind
- foreverdb: ItemSources scales chances to 0..1, unknown rates nil and last
- foreverdb: ItemSources sorts the most likely source first
- foreverdb: VendorPrice answers the lowest price seen and its vendor
- foreverdb: Spots scales coordinates to 0..1 per map
- foreverdb: TrainerSpells answers cost and level by spell name
- foreverdb: Meta answers the TOC version, build, hash and a copy of the counts
- foreverdb: every answer is a fresh table, never ForeverDB's own row
- foreverdb: a reshaped row or field reads nil and never raises
- foreverdb: an out-of-range chance or coordinate reads as no value
- foreverdb: a database with no meta answers Meta with the version alone
- foreverdb: Status reports present, loaded and the version, and build and hash once loaded
- foreverdb: the diagnostics report prints the ForeverDB line and never loads it
- foreverdb: a client read that raises costs the report only the ForeverDB line
- foreverdb: Status reads no Version for an addon the client does not know

### test_foreverdb_lookups.lua (45)

- foreverdb lookups: minor 2 and later register the five Item Search members
- foreverdb lookups: missing, loadfails, reshaped and Retail answer {} or nil
- foreverdb lookups: a database without the tables answers {} or nil
- foreverdb lookups: a bad id is no answer, and nothing raises
- foreverdb lookups: the first lookup is the load, and there is only one
- foreverdb lookups: SearchItems orders prefix matches, then shorter names, then id
- foreverdb lookups: SearchItems is plain, trimmed, limited, and silent under two characters
- foreverdb lookups: a query of digits matches that id first
- foreverdb lookups: SearchItems answers fresh rows and skips rows with no name
- foreverdb lookups: the name index is built once and follows a swapped item table
- foreverdb lookups: QuestsForItem maps qx and quest, by quest id
- foreverdb lookups: QuestsForItem skips bad entries and keeps a quest with no quest row
- foreverdb lookups: QuestsForItem reads prequest field 4 when field 3 is absent
- foreverdb lookups: QuestsForItem answers fresh rows and builds its index once
- foreverdb lookups: QuestsSourcingItem maps qx position 18 as QuestsForItem maps position 10
- foreverdb lookups: an item both objective and source of a quest is in both members
- foreverdb lookups: QuestsSourcingItem orders by quest id and keeps a quest with no quest row
- foreverdb lookups: QuestsSourcingItem degrades as QuestsForItem does, and shares its index
- foreverdb lookups: RewardFrom answers rew's quests, in order, once each
- foreverdb lookups: StartsQuest answers start's quest
- foreverdb lookups: SkinnedFrom names and sorts the creatures, chances on 0..1
- foreverdb lookups: ItemSources prefers Full rows when Full loaded
- foreverdb lookups: ItemSources falls back to base when Full not loaded
- foreverdb lookups: Full loaded with no row for the item answers base, origin base
- foreverdb lookups: vendorInfo's limit comes from vlim alone
- foreverdb lookups: a stacked vendor row is not limited
- foreverdb lookups: SkinnedFrom reads Full
- foreverdb lookups: VendorPrice and VendorPriceAt read Full
- foreverdb lookups: Full never answers while Available() is false
- foreverdb lookups: Status().sources says which database answers, and never loads
- foreverdb lookups: ItemVendors answers ItemSources' vendors and vendorInfo, base and Full
- foreverdb lookups: ItemVendors is nil with no vendor, a bad id or no database
- foreverdb lookups: ItemVendors never reads drop, odrop, idrop or world
- foreverdb lookups: ItemVendors answers a fresh table each call
- foreverdb lookups: ItemSources builds only the asked kinds, each as the whole answer's
- foreverdb lookups: ItemSources with no kinds is the whole answer, unchanged
- foreverdb lookups: ItemSources' kinds take a set, skip unknown names, and an empty list builds none
- foreverdb lookups: ItemSources' origin reads the asked kinds alone
- foreverdb lookups: ItemSources reads only the tables its asked kinds need
- foreverdb lookups: ItemSourceCounts counts each kind as ItemSources builds it
- foreverdb lookups: ItemSourceCounts is nil with no source, a bad id or no database
- foreverdb lookups: ItemSourceCounts builds no row, sorts nothing and reads no vendor entry
- foreverdb seen: ItemSources carries it on creatures, objects and items
- foreverdb seen: Full's rows still read the base's sample
- foreverdb seen: without either table no row has the keys

### test_foreverdb_spots.lua (22)

- foreverdb spots: WorldToMap converts by the region's max edges, per zone
- foreverdb spots: in the overlap, the zone whose polygon holds the point wins over the smaller one
- foreverdb spots: WorldToMap answers nil off every region, on an unknown continent and for bad input
- foreverdb spots: without zbord the smallest containing rectangle answers; without umaa nothing does
- foreverdb spots: a malformed umaa row is skipped and the rest still answer
- foreverdb spots: a malformed zbord entry or polygon leaves its zone a rectangle
- foreverdb spots: Spots answers spw world points grouped by the map each lands on
- foreverdb spots: spm wins over spw, and its origin says so
- foreverdb spots: with ForeverDB_Full loaded, spz wins over spm and fills sources spm lacks
- foreverdb spots: a malformed spz row falls through to spm; spz is never read off Forever
- foreverdb spots: malformed spw entries and runs are skipped, and nothing usable is nil
- foreverdb spots: the spw memo hands out fresh tables and follows a swapped spw table
- foreverdb spots: VendorPriceAt reads vendx, then vp, with the origin
- foreverdb spots: VendorPrice takes the lowest across vendx and vp, the first vendor on a tie
- foreverdb spots: FullStatus reads the client's state and never loads anything
- foreverdb spots: a dependency the client reports missing reads as base
- foreverdb spots: after a failed Full load FullStatus answers failed (LibKa0s#155)
- foreverdb spots: LoadFull refuses in combat without caching, then loads once and measures it
- foreverdb spots: LoadFull without debugprofilestop keeps the KB alone
- foreverdb spots: LoadFull's refusals and failures
- foreverdb spots: LoadFull with Full already loaded by another addon loads nothing
- foreverdb spots: Status carries the Full state and cost, and never loads

### test_foreverdb_toys.lua (7)

- foreverdb toys: IsToy is a minor 11 member
- foreverdb toys: an item the base's toy table lists is a toy; any other item is not
- foreverdb toys: a value that is neither a number nor true is not a listing
- foreverdb toys: a bad id answers false, never nil, and nothing raises
- foreverdb toys: without ForeverDB, off Forever or reshaped, IsToy answers false
- foreverdb toys: a base with no toy table answers false until ForeverDB_Full is loaded
- foreverdb toys: a toy table that is not a table is no table

### test_foreverdb_creatures.lua (30)

- foreverdb creatures: minor 6 pairs on the shell's minor and registers its members
- foreverdb creatures: a shell without the seam gets no creature members
- foreverdb creatures: a payload whose Stepper has no Index gets no creature members
- foreverdb creatures: the file reads no ForeverDB global and never loads an addon
- foreverdb creatures: missing, loadfails, reshaped and Retail answer empty
- foreverdb creatures: absent or reshaped tables answer empty, and build nothing
- foreverdb creatures: a bad id is no answer, and nothing raises
- foreverdb creatures: a bad id loads nothing
- foreverdb creatures: DropsOf maps the reversed drop table, most likely first
- foreverdb creatures: SkinsInto maps the reversed skin table
- foreverdb creatures: answers are fresh tables
- foreverdb creatures: an index is kept with its table and rebuilt when the table is swapped
- foreverdb creatures: no index is built in combat; the call answers empty and the next builds
- foreverdb creatures: after PrepareIndexes every member answers in combat
- foreverdb creatures: a lookup in combat before the first load loads nothing
- foreverdb creatures: IndexStatus names every index, its cost and its origin
- foreverdb creatures: without debugprofilestop a build keeps its KB and rows alone
- foreverdb creatures: loading ForeverDB_Full rebuilds the source indexes from Full's rows
- foreverdb creatures: Full loaded by another addon is read too
- foreverdb creatures: VendorItems reads vend, prices, stacks and limits
- foreverdb creatures: VendorItems falls back to iprice and adds the vendor's own price rows
- foreverdb creatures: Full's vlim row replaces the base's
- foreverdb creatures: a vendx row with no vlim row is a stack, never a limit
- foreverdb creatures: QuestsOf gives, ends, kill and drop, by quest then relation
- foreverdb creatures: QuestsOf reads qx's creature objectives and its drop relation
- foreverdb creatures: a quest with no quest row is still answered, its title nil
- foreverdb creatures: SearchNPCs orders prefix, then length, then id, and honors the limit
- foreverdb creatures: a query of digits matches that id first, even before the index
- foreverdb creatures: SearchQuests searches quest titles
- foreverdb creatures: a search too short to answer loads nothing

### test_foreverdb_creatures_step.lua (26)

- foreverdb step: PrepareIndexesStep is a member, and a step of one entry finishes over many calls
- foreverdb step: the stepped answers are exactly the synchronous ones, base and Full
- foreverdb step: with a clock, a step stops once its budget is spent and the costs are measured
- foreverdb step: a combat lockdown advances nothing and keeps the progress
- foreverdb step: loading Full mid-build restarts that build on Full's tables
- foreverdb step: once a host steps, a lookup before any build answers unavailable and builds nothing
- foreverdb step: while Full's rebuild steps, the lookups answer from the base's index
- foreverdb step: once a host steps, a swapped table is not rebuilt by a lookup
- foreverdb step: PrepareIndexes still builds in one go after a host stepped
- foreverdb step: a host that never steps keeps the build-on-first-use behavior
- foreverdb step: PrepareIndexesStep never loads ForeverDB
- foreverdb step: an unloaded ForeverDB answers before a combat lockdown, and combat before work
- foreverdb step: Full with the same skins and vendors keeps both indexes
- foreverdb step: a kept index answers origin full, as a rebuilt one does
- foreverdb step: one changed cell rebuilds
- foreverdb step: the same version with other rows still rebuilds
- foreverdb step: the comparison is stepped
- foreverdb step: the item to quests index is built once and is not listed
- foreverdb step: a long item list is read whole and ticks inside itself
- foreverdb step: a packed entry gives back the item, the rate and its origin exactly
- foreverdb step: itemNames is a stepped index, and IndexReady is a member
- foreverdb step: once a host steps, SearchItems waits for the stepped index; the id row answers
- foreverdb step: a host that never steps keeps SearchItems' build on first use, in combat too
- foreverdb step: PrepareIndexes builds itemNames, which SearchItems then reads, and the reverse
- foreverdb step: once a host steps, a swapped item table answers from the last index until rebuilt
- foreverdb step: IndexReady never loads, and names its reasons

### test_foreverdb_store.lua (18)

- foreverdb store: UseIndexStore is a member that answers nothing, loads nothing and takes anything
- foreverdb store: a second session answers from the saved copy and builds nothing
- foreverdb store: PrepareIndexes and a lookup's own build read the copy too
- foreverdb store: a saved index never answers before its key is checked
- foreverdb store: another version, hash, builder or format discards the whole copy
- foreverdb store: no hash means no copy
- foreverdb store: one bad part is dropped and the others are used
- foreverdb store: the item to quests index is saved with the others
- foreverdb store: an empty table, a string key and a store of rubbish raise nothing
- foreverdb store: Full's drops are never saved
- foreverdb store: Full arriving over a saved copy keeps skins and vendors
- foreverdb store: nothing the shell writes on an index reaches the store
- foreverdb store: saving is stepped and stops in combat
- foreverdb store: with no store the steps end where they do today
- foreverdb store: UseIndexStore(nil) stops writing, and a store handed over late is still filled
- foreverdb store: a copy read from one store is not written to the next in that session
- foreverdb store: an index that cannot be written exactly is not saved
- foreverdb store: a part longer than a chunk is split and read back whole

### test_foreverdb_sources.lua (17)

- foreverdb sources: ChanceText writes one decimal from 1% and two below it
- foreverdb sources: IsTestSource knows the whole word and the three marks
- foreverdb sources: rows come most likely first, unknown last, then creature, object, container, then id
- foreverdb sources: a creature carries level and rank; an unnamed one stays with named false and no name
- foreverdb sources: a nameless object is dropped and counted
- foreverdb sources: dropTest leaves out test creatures and objects, never a container
- foreverdb sources: a canned reader is asked and the library is not
- foreverdb sources: nil, a bad id and an unreadable ForeverDB answer {}, { unnamed = 0, test = 0 }
- foreverdb sources: every row is new, never ItemSources' own
- foreverdb sources: same-named objects become one row
- foreverdb sources: same-named objects pool their samples
- foreverdb sources: a part without a sample counts only when no part has one
- foreverdb sources: a pooled chance stays inside its parts' range
- foreverdb sources: a pooled row takes the place its new chance gives it, and merges again
- foreverdb sources: MergeNamedObjects merges objects alone, joins ids and sorts again
- foreverdb sources: MergeNamedObjects changes none of its input
- foreverdb sources: Readable says whether ForeverDB is loaded and readable, and never loads it

### test_foreverdb_search_topk.lua (6)

- foreverdb search: SearchItems answers the reference's top rows at every limit, typing on and back
- foreverdb search: SearchNPCs answers the reference's top rows, typing on and back
- foreverdb search: math.huge as the limit answers every match, in order
- foreverdb search: a query holding the last one scans only the last one's hits
- foreverdb search: a swapped database forgets the last query's hits
- foreverdb search: a kept hit whose row is gone is refilled from the next hits (PL-LK-R2)

### test_foreverdb_npc_rows.lua (25)

- foreverdb npc rows: missing, loadfails, reshaped and Retail answer nil
- foreverdb npc rows: absent or reshaped tables answer nil
- foreverdb npc rows: a bad id is no answer, and nothing raises
- foreverdb npc rows: answers are fresh tables
- foreverdb npc rows: Services reads nsvc's letters
- foreverdb npc rows: Services reads Full's row once Full is loaded
- foreverdb npc rows: Rare reads rarenpc's row
- foreverdb npc rows: Money reads gold's row, Full's once loaded
- foreverdb npc rows: ItemPrice reads iprice's row, Full's once loaded
- foreverdb npc rows: Trains reads a class trainer's row
- foreverdb npc rows: Trains reads a profession trainer with its recipes
- foreverdb npc rows: Trains falls back to trn when trainer has no row
- foreverdb npc rows: RecipeTaught names a recipe's trainers, in ForeverDB's order
- foreverdb npc rows: RecipeTaught names the items that teach a recipe, once each
- foreverdb npc rows: RecipeTaught answers both ways to learn a recipe, or two empty lists
- foreverdb npc rows: RecipeTaught skips a repeat, a bad id and a creature with no name
- foreverdb npc rows: RecipeTaught reads a scalar as ForeverDB's own list() does, as no entry
- foreverdb npc rows: RecipeTaught answers nil for a bad id, no row, and no ForeverDB
- foreverdb npc rows: RecipeTaught answers a fresh table
- foreverdb npc rows: QuestInfo reads the quest, its qx objectives and its qrw rewards
- foreverdb npc rows: QuestInfo names creature and object objectives and skips bad entries
- foreverdb seen: a drop row carries its sample
- foreverdb seen: seenq wins over seen
- foreverdb seen: a bad entry gives no sample
- foreverdb seen: SkinsInto never has them

### test_foreverdb_load.lua (34)

- foreverdb load: ForeverDBLoad is minor 3, paired on the shell's minor, and loads nothing itself
- foreverdb load: file load arms no timer and loads nothing; its frame hears only the world
- foreverdb load: without the load file the shell's members are unchanged
- foreverdb load: ScheduleLoad and RequestLoad refuse a descriptor with no host or a bad moment
- foreverdb load: idle loads once, the delay after PLAYER_ENTERING_WORLD, never in the timer's frame
- foreverdb load: a host's delay is used, and the shortest of several hosts' wins
- foreverdb load: a host asking after the world is entered arms the idle load from then
- foreverdb load: idle waits out combat, then loads on a frame after combat's end
- foreverdb load: combat starting between the arm and the load frame waits too
- foreverdb load: a second host never loads twice; the strongest moment wins
- foreverdb load: a host asking again replaces its own moment
- foreverdb load: an idle timer already armed is canceled when no host wants idle any more
- foreverdb load: never fires for a host set to never, and its own requests refuse
- foreverdb load: use arms nothing at login; a lookup still loads in its own call
- foreverdb load: RequestLoad loads on the next safe frame and answers a frame after the load
- foreverdb load: RequestLoad in combat waits for combat's end
- foreverdb load: a raising callback costs neither the load nor the other callbacks
- foreverdb load: WithdrawLoad refuses a host that is not a name
- foreverdb load: the one host withdrawing its ask cancels the armed load
- foreverdb load: an ask with no onDone is withdrawn too, keyed by its host
- foreverdb load: another host's waiter keeps the load, and only it is told
- foreverdb load: an idle wish keeps the armed load after the last waiter withdraws
- foreverdb load: a host with no pending ask withdraws nothing
- foreverdb load: a withdrawn ask waiting for combat's end never loads
- foreverdb load: withdrawing a Full ask cancels Full and leaves the base's own ask
- foreverdb load: withdrawing never cancels the base the idle moment armed for a Full idle wish
- foreverdb load: a Full request after a failed Full load is refused with failed
- foreverdb load: off Forever, or with ForeverDB missing, nothing is armed
- foreverdb load: Full through the same gate, the base in one frame and Full in a later one
- foreverdb load: a base and a Full asked in one frame still load in two frames
- foreverdb load: a host's Full moment of idle loads Full on a frame after the idle base
- foreverdb load: each load's ms and MB are kept, and the diagnostics line says them
- foreverdb load: a base another addon loaded reads as such, with no cost
- foreverdb load: the diagnostics report prints the load line once a host asked

### test_fdb_large_fixture.lua (7)

- fdb large fixture: the full size is ForeverDB's order, 185,000 drop pairs
- fdb large fixture: the same scale generates the same tables
- fdb large fixture: PrepareIndexes reports exactly the rows the generator emitted
- fdb large fixture: the stepped build reports the same rows
- fdb large fixture: a stepped build sorts no long list in one call
- fdb large fixture: the shell's item -> quests index is built over several steps
- fdb large fixture: a generated creature answers its drops from the index

### test_recipes.lua (20)

- Recipes: Get returns reagents and madeMin/madeMax
- Recipes: ByMade reverse index
- Recipes: ByReagent
- Recipes: an empty answer survives a host's table.insert, rawset and assignment
- Recipes: GatherNode by name
- Recipes: GatherNode by object id asks ForeverDB first
- Recipes: GatherNode fills what ForeverDB lacks from the list, field by field
- Recipes: GatherNode with an id answers by name when ForeverDB cannot be asked, and never loads it
- Recipes gather: the name says fishing or mining, the node says herbalism and the skill
- Recipes gather: the item tells a pool from a quest's and a herb by its own name
- Recipes gather: a node of another profession lends neither its kind nor its skill
- Recipes gather: a colon call answers the same
- Recipes gather: with no data file the name rules still answer, with no skill
- Recipes: lazy: nothing built before first call
- Recipes: Enchanting recipe with no made is absent from ByMade
- Recipes: Count and the cycle are plain data
- Recipes: with no source every lookup answers empty
- Recipes: the shipped table registers on WoW Forever and reads as recipes
- Recipes: the shipped table is in parts, and stepping it answers what one go does
- Recipes: the shipped table does not register off WoW Forever

### test_recipes_step.lua (17)

- Recipes step: Recipes is at minor 6 with IndexStep, IndexReady and StartIndexing
- Recipes step: the build runs on Stepper.Index
- Recipes step: a payload whose Stepper has no Index registers no Recipes
- Recipes step: a step in combat still advances
- Recipes step: clearing __built or __job from outside starts over
- Recipes step: IndexReady reads unbuilt, pending, then ready, and builds nothing
- Recipes step: a stepped build answers exactly what a build in one go does
- Recipes step: a lookup mid-build is the sync fallback and goes on from where the steps were
- Recipes step: with no data file every step is done and the index reads ready
- Recipes step: a data table swapped in mid-build drops the old build
- Recipes step: a builder that raises clears the build and raises from the step
- Recipes step: colon calls answer the same
- Recipes step: StartIndexing steps the build one a frame through Stepper
- Recipes step: StartIndexing passes the host's name and lifecycle to the stepper
- Recipes step: the large invented table, stepped, answers what one go does
- Recipes step: a builder in parts is run a part a step, and answers what its one call does
- Recipes step: a seam with its one call alone still builds

### test_announce_seams.lua (9)

- announce seams: ForeverDBLoad is minor 3, and the idle base and Full loads print one end line
- announce seams: a Full asked for by a window's open is not load-time work and says nothing
- announce seams: a base another addon loaded first is not announced, and no host means no line
- announce seams: Recipes is minor 6, and two hosts' steppers on the one job announce it once
- announce seams: the sync fallback announces the build it finishes, folded into one line
- announce seams: a recipe job dropped for swapped data, or raising, prints nothing
- announce seams: ForeverDBCreatures is minor 6; the stepped build is one job with its steps
- announce seams: combat during the stepped build is noted paused for combat
- announce seams: with no host the stepped build reads no stale list beyond its own

### test_forever_aggregate.lua (5)

- forever aggregate: LibKa0sForever.xml lists exactly the Forever majors' files, in order
- forever aggregate: the two aggregates partition the payload's Lua
- forever aggregate: LibKa0s.xml alone loads cleanly and registers no Forever major
- forever aggregate: no file outside it asks LibStub for a Forever major without `silent`
- forever aggregate: Loader.libKa0sFiles reads the second aggregate exactly when it is there

### test_verdict.lua (8)

- verdict: the major loads and reports its five files, each paired on the shell
- verdict: the kernel's public members are the major's own
- verdict: no Core means no major, and every secondary loads to nothing without the shell
- verdict: a secondary loaded again on the same shell is a no-op; a newer shell re-runs it
- verdict: New(host) binds a client and raises on a host that names none
- verdict: two instances keep their own hosts, and share the method table
- verdict: the constants keep both clients' slots and slot plans
- verdict: an evaluation's client picks its class list and its slot plans

### test_verdict_classdata.lua (18)

- verdict class data: ForClient names a client's list, Retail's for any other key
- verdict class data: each list carries its data, its lookups and the stat keys; none is installed
- verdict class data: Forever lists nine classes and no Death Knight, Monk, Demon Hunter or Evoker
- verdict class data: ArmorFor("HUNTER", 30) is leather, ArmorFor("HUNTER", 40) is mail
- verdict class data: Forever's rows are keyed by class and talent tree, with the Pawn index
- verdict class data: thirteen classes with their client classIDs, each with an armor type
- verdict class data: every spec row is well-formed and its class lists it
- verdict class data: every spec has its place in its class, 1 to n with none twice
- verdict class data: the Devourer Demon Hunter spec (1480) is an Intellect leather dual wielder
- verdict class data: dual wield and Titan's Grip are the right specs
- verdict class data: dual wield and Titan's Grip by spec, or by class when every spec agrees
- verdict class data: shields go to Protection, Holy, Elemental and Restoration Shaman only
- verdict class data: held off hands go to the caster and healer specs
- verdict class data: a spec of another class is not trusted over the class
- verdict class data: armor type is exact, and an unknown class or subclass cannot tell
- verdict class data: weapon proficiencies by class
- verdict class data: primary stat is the spec's, or the class's when every spec shares one
- verdict class data: lookups never throw on junk input

### test_verdict_tokens.lua (19)

- verdict tier token: a concrete slot is upgrade, sidegrade or downgrade against what is worn there
- verdict tier token: another class's token is cantUse; a slot not read is unknown, reason tierToken
- verdict tier token: a Curio with no class line folds to its best slot
- verdict tier token: a Curio of another class is cantUse, naming no slot
- verdict tier token: the scorer is skipped, and neither the opts nor the facts are written
- verdict tier token: the looter is judged on their own class and gear
- verdict tier token: the Use text names the slot (Midnight's tokens), source use
- verdict tier token: an older token's name names the slot, source name; else any
- verdict tier token: the rungs run in order: table, then use, then name
- verdict tier token: a secret, missing or non-string text reads no slot, never raises
- verdict tier token: every word is the host's locale table's, read by Drop Watcher's keys
- verdict tier token: the word keys are Drop Watcher's locale keys
- verdict tier token: a reader's slot that is not a tier slot, or any, reads any; no facts reads nil
- verdict tier token: the tooltip is not read when the table answers
- verdict tier token: Users: every for a Curio or a listed any, yours for the class phrase, nil for a class list
- verdict tier token text: EscapePattern escapes every magic character
- verdict tier token text: WordMap, FirstWord and EndsWithWord read whole words, any case (TT-1)
- verdict tier token text: TokenUseSlot reads the class phrase and the set <slot> item, in the words it is handed (TT-1)
- verdict tier token: a host locale table missing a key reads that key as its own word

### test_verdict_kernel.lua (44)

- verdict kernel: every equip location in SLOT_PLAN compares against its slot (retail)
- verdict kernel: every equip location in SLOT_PLAN compares against its slot (forever)
- verdict kernel: an equip location with no plan is unknown (not gear)
- verdict kernel: pair compares against the lower of the two slots
- verdict kernel: an empty slot is an upgrade with the emptySlot reason
- verdict kernel: a slot that is not known is unknown, never an upgrade
- verdict kernel: a one-hander compares against the main hand only, unless the candidate dual wields
- verdict kernel: a dual wielder holding a two-hander compares a one-hander against the two-hander
- verdict kernel: a two-hander compares against the average of both hands
- verdict kernel: Titan's Grip compares a two-hander as a pair over both hands
- verdict kernel: `either` marks a baseline picked as the lower of two worn items the drop could take (feedback-21 R5)
- verdict kernel: an off hand against a wielded two-hander compares with the two-hander, never an empty slot
- verdict kernel: ranged weapons are two-handers for hunters and main hand for wand users (retail)
- verdict kernel: ranged weapons are two-handers for hunters and main hand for wand users (forever)
- verdict kernel: a gun, crossbow or wand in the main hand is a two-hander for off hands and one-handers
- verdict kernel: a unique-equipped drop compares against the item holding its category
- verdict kernel: a unique drop whose own slot holds the category replaces that item
- verdict kernel: compareOwned takes the better of equipped and owned per slot
- verdict kernel: a known spec is judged by the item's own spec list
- verdict kernel: a spec list read for another class leaves the candidate to the class tables
- verdict kernel: the primary stat check takes every primary the item carries
- verdict kernel: spec unknown falls back to ClassData for armor, jewelry, shields and off hands
- verdict kernel: a known spec with no item spec list uses the spec's own class data
- verdict kernel: the primary stat decides when every spec agrees, and is ambiguous otherwise
- verdict kernel: an unknown class cannot be judged
- verdict kernel: tier tokens are judged by their class list
- verdict kernel: a class-restricted item refuses other classes
- verdict kernel: an undesired subclass is doesntWant, but only when the item is usable
- verdict kernel: the sidegrade band splits upgrade, sidegrade and downgrade
- verdict kernel: ItemVerdict judges one item level as step 4 does, and the band is kept only when it is not 0
- verdict kernel: with a score, the verdict takes the sign only when ilvl and score agree in sign
- verdict kernel: the scorer is optional, may be pending, and may fail without harm
- verdict kernel: a two-hander's score baseline is the average of both hands' scores
- verdict kernel: scoreFirst, a lower item level with a higher score is an upgrade
- verdict kernel: scoreFirst, a score within 1% defers to item level
- verdict kernel: scoreFirst, no score is item level with reason noScore
- verdict kernel: ilvlFirst unchanged
- verdict kernel: verdict precedence is cant, then doesntWant, then unknown, then the comparison
- verdict kernel: the track delta orders tracks by tier, then rank
- verdict kernel: the output carries every field of spec 5.2 step 5
- verdict kernel: nil and garbage inputs never throw and answer unknown with a reason
- verdict kernel: garbage inside the tables never throws
- verdict kernel: an internal failure is caught and reported as unknown
- verdict kernel: heirloom protection keeps a slot holding an heirloom from being called an upgrade

### test_verdict_forever.lua (5)

- verdict kernel: on Forever a mail drop for a level 30 Hunter is cantUse with reason armorLevel
- verdict kernel: on Forever the item's spec list does not lift the armor level rule
- verdict kernel: on Forever a relic is its class's alone: libram, idol, totem
- verdict kernel: on Retail's class list a relic is not gear, never the relic reason
- verdict kernel: on Forever an item with Strength for a Hunter is not cantUse by stat

### test_verdict_offspec.lua (14)

- verdict offspec: a Protection paladin's Intellect axe is an off-spec upgrade for Holy over an empty hand
- verdict offspec: against the best Holy item owned, the off-spec verdict takes the band
- verdict offspec: a refusal on the class skips the pass; so does a drop the main spec can use
- verdict offspec: an unknown spec is skipped
- verdict offspec: the spec list and the dual-wield flag are spec refusals too
- verdict offspec: the best spec wins: verdict, then the larger difference (an empty slot largest), then the lower id
- verdict offspec: doesntWant, cantUse and unknown are never chosen; with none left there is no off-spec
- verdict offspec: item level only: the scorer is never asked, so it never waits on a score
- verdict offspec: junk off-spec gear and junk undesired lists are tolerated and skip the spec
- verdict offspec: Who derives a spec's candidate from ClassData, never from the main spec
- verdict offspec: WornGear keeps each worn item the spec could wear, false where it could not
- verdict offspec: Enabled(client) answers per client; no client named, no off-spec
- verdict offspec: the pass runs on the evaluation's own client alone
- verdict offspec: Who and WornGear read the class list the client names

### test_verdict_reads.lua (6)

- verdict reads: every member answers its absent value on a client without the API
- verdict reads: a secret answer is no answer
- verdict reads: the tooltip line reader prefers the typed line, then any line
- verdict reads: the class line, the opens line and the recipe line read their GlobalStrings
- verdict reads: the talent tree is the group with the most points, none on a tie
- verdict reads: Pawn is ready by PawnIsReady, else PawnIsInitialized; its error is never the host's

### test_verdict_collect.lua (16)

- verdict collect: CategoryOf names each category
- verdict collect: CategoryOf's precedence
- verdict collect: the out-of-scope classes are not watched; kinds and IsCollectible
- verdict collect: Verdict reads new, collected and no answer; a pet's partial count
- verdict collect: a recipe for a profession you lack is cantUse; a cosmetic reads transmogKnown
- verdict collect: a kind's word, no gain; whitelisted; gear and a token answer nil
- verdict collect: an item of no category reads as gear by the client's slot plans
- verdict collect: Read fills a mount's, a pet's and a toy's collection state
- verdict collect: Read fills a recipe's profession and known line
- verdict collect: Read tells a lockbox from Junk that does not open; a reagent's tooltip is never read
- verdict collect: Read spends the probes only where they decide; a tier token probes nothing
- verdict collect: Read answers its argument, survives no facts, and defaults to lib.Reads
- verdict collect: a quest item that can be traded is questItem, only when asked, and only on the last rung
- verdict collect: a host with questItems = true reads the kind, on both clients
- verdict collect: a host without questItems gets the facts and the verdict it always did
- verdict collect: a burst of collection events reads once, then tells the host

### test_verdict_facts.lua (25)

- verdict facts: a cached ring reads every field
- verdict facts: a chest reads its appearance on Retail alone, its account binds and no specs
- verdict facts: the stats carry every primary stat on the tooltip, not the playing spec's alone
- verdict facts: the track tier, by string id first, then by enUS name, else unset; the tooltip line
- verdict facts: an item unique on its own takes its item id as the category
- verdict facts: a token naming classes is a tier token, its slot from its name; class gear is not
- verdict facts: a class-locked quest item that can be traded is no tier token
- verdict facts: a quest-class token that binds, and any other class with a class line, are still tokens
- verdict facts: a tradeable quest item its Use text or the list names is still a token
- verdict facts: a Use text that never loads is no evidence for a tradeable quest item
- verdict facts: a tier token's use text names the slot it makes, read once; gear's never
- verdict facts: a use spell not loaded yet is waited on, and SPELL_TEXT_UPDATE reads it again
- verdict facts: a relic is gear on Forever, not gear on Retail
- verdict facts: the quality falls back to the link's color
- verdict facts: Facts caches by link, per instance
- verdict facts: at its cap the cache drops its least recently used quarter, never the whole
- verdict facts: garbage links answer nil and never raise
- verdict facts: learning an appearance re-reads the flag from the raw slot, then the collections
- verdict facts: Request answers a cached item at once and never calls back
- verdict facts: an uncached item loads, and every waiter is called back once
- verdict facts: an item that never arrives is given up after MAX_LOAD_TRIES, with nil
- verdict facts: a client that cannot load items answers unavailable
- verdict facts: stood down, the cache and the loads are dropped and a late answer is ignored
- verdict facts: LinkDetail, BetterLink and IdentityKey read how complete a link is
- verdict facts: the level reads, gear's detailed else base, a bag location exact; the quality

### test_verdict_score.lua (19)

- verdict score: a Pawn v1 string imports its stats under GetItemStats' keys
- verdict score: an import that is empty, not a Pawn string, or has no stat is refused
- verdict score: ImportInto replaces one spec's weights in a fresh map and keeps the others
- verdict score: a weights score is the sum of stat times weight; an unknown key counts 0, told
- verdict score: HasWeights, and Resolve picks the adapter for every config
- verdict score: the weights are keyed by spec on Retail and by class and talent tree on Forever
- verdict score: with weights, a higher item level that scores lower is a sidegrade
- verdict score: ScorerInUse and Scorer follow the host's config and whether Pawn is initialized
- verdict score: for you, Pawn values the drop and the baseline on the drop's best visible scale
- verdict score: for you, a drop that upgrades no scale is valued on your spec's (or your shown) scale
- verdict score: for a looter, Pawn uses their class and spec's scale; pending while not read
- verdict score: on Forever your score uses the scale of your top talent tree, else your custom one
- verdict score: on Forever with no tree, and for another player, the best of the class's scales
- verdict score: a Feral Druid tank uses Pawn 3, damage Pawn 2, by the host's role read
- verdict score: ScoreFor with your weights is how = custom, and none without a scorer
- verdict score: pawn not ready then ready -- pending, retried, judged again once Pawn answers
- verdict score: a score that never answers is retried SCORE_TRIES times, then given up
- verdict score: Pawn absent, or loaded but not initialized, never errors and never waits
- verdict score: a stand-down drops the score retry; no onChange until the stand-up

### test_verdict_score_retry.lua (11)

- verdict score retry: a drop Pawn reads nothing on and the client shows no stat for settles at once (retail)
- verdict score retry: a worn item Pawn reads nothing on, with no stat, settles the drop at once (retail)
- verdict score retry: a drop Pawn reads nothing on and the client shows no stat for settles at once (forever)
- verdict score retry: a worn item Pawn reads nothing on, with no stat, settles the drop at once (forever)
- verdict score retry: the no-stat line is said once logging is on, though the scorer had already settled the item
- verdict score retry: a drop with stats Pawn has not read yet still waits (Retail's late tooltip)
- verdict score retry: a pass judges at most SCORE_PER_TICK links and resumes next tick
- verdict score retry: a pass stops once its time budget is spent, one link at least
- verdict score retry: links that settle are told once each; the rest keep their tries
- verdict score retry: a link Pawn still has no data on is not judged again
- verdict score retry: a link given up on is not queued again until your gear moves

### test_verdict_judge_cache.lua (12)

- verdict judge cache: a second judgment on the same snapshot does not value your worn items again
- verdict judge cache: a gear change values your worn items again
- verdict judge cache: a config change starts the scorer afresh
- verdict judge cache: Pawn becoming ready starts the scorer afresh
- verdict judge cache: a pending value is never kept as final
- verdict judge cache: your candidate is built once a snapshot; the undesired list is read each call
- verdict judge cache: another player's candidate is judged on the same kept scorer
- verdict judge cache: on Forever a talent tree change values your worn items on the new scale
- verdict judge cache: the evaluate perf note is split into drop, worn and kernel
- verdict judge cache: a Pawn scale edited in Pawn's window is read once the cache's lifetime ends
- verdict judge cache: a stand-down drops the cache
- verdict judge cache: the Pawn scorer's memo starts afresh past MEMO_CAP and still answers

### test_verdict_gear.lua (25)

- verdict gear: each worn slot is a copy of its facts at the current level; an empty slot is false
- verdict gear: Retail's candidate carries its spec and no tree; the hand flags are the spec's
- verdict gear: WoW Forever's candidate carries the class-wide spec, your talent tree and your level
- verdict gear: a better bag item you can wear is owned for its slot; one you cannot is not
- verdict gear: a pair gets your best two rings; a dual wielder's one-handers fill both hands
- verdict gear: Titan's Grip puts a second two-hander in the off hand on Retail alone
- verdict gear: a bag item with no slot plan is never asked of the item facts
- verdict gear: on Forever a bow compares against slot 18, on Retail against the hands
- verdict gear: OffSpecGear is the best item per slot that spec could wear, memoized per snapshot
- verdict gear: the candidate's off-spec gear lets the kernel judge Holy against the bag mace
- verdict gear: a bag item still loading leaves no off-spec gear; its arrival re-announces
- verdict gear: the gear events share one throttled rebuild, which announces a change once
- verdict gear: sorting your bags moves no gear, so it announces nothing
- verdict gear: the host's deferWhile holds a bag event until PLAYER_REGEN_ENABLED
- verdict gear: a bag-only rebuild keeps the worn slots as read; an equipment change reads them again
- verdict gear: Retail rebuilds on your spec change alone; Forever on talents and levels
- verdict gear: the first lazy read announces nothing; an item still loading is unknown, then rebuilt
- verdict gear: stand-down drops pending refresh, and nothing fires until the stand-up
- verdict gear: VerdictGear is at minor 4 and VerdictScore at 4 (the judge keeps its scorer, LibKa0s#152), the shell at 6
- verdict gear: StandUp{ lazy = true } keeps the handlers and reads and announces nothing
- verdict gear: after a lazy stand-up the first Judge reads your gear, quietly, once
- verdict gear: after a lazy stand-up each first gear ask (Snapshot, Candidate, Signature) reads quietly
- verdict gear: a gear event before the first ask after a lazy stand-up reads and announces
- verdict gear: a lazy stand-up keeps a snapshot it holds; after a stand-down it defers again
- verdict gear: StandUp(), StandUp{} and StandUp{ lazy = false } read and announce at once

### test_verdict_instances.lua (23)

- verdict instances: the major reports its ten files, each secondary paired on the shell
- verdict instances: two instances with different configs judge one item each their own way
- verdict instances: each instance's signature is its own snapshot's, and a cache is never shared
- verdict instances: a newer copy of the shell keeps every instance's host and methods
- verdict instances: a read the host hands over replaces the library's, looked up at each call
- verdict instances: the shell is at minor 6 (host.debugEnabled, LK-175)
- verdict instances: a host that names one read gets its own for it and lib.Reads for the rest
- verdict instances: an instance reads a newer lib.Reads, and a name added after New
- verdict instances: a Sim-covered read answers the seam's provider while a session runs, with no host copy
- verdict instances: a Sim-guarded read is guarded with no host copy, inside Live too
- verdict instances: Config fills the client's verdict mode when the host names none
- verdict instances: StandUp registers the client's events once; StandDown drops them
- verdict instances: JudgeFacts takes another player's candidate, without your heirloom rule
- verdict instances: Judge on an uncached item asks for it and tells the host when it arrives
- verdict instances: a newer copy that bumps one secondary alone re-runs every file after it
- verdict instances: Events answers the client's event set, the one StandUp registers
- verdict instances: a registration the host refuses costs that event alone
- verdict instances: with the host's logging off no debug line is formatted (LibKa0s#175)
- verdict instances: a line said once is still owed when its first call came with logging off
- verdict instances: a host without debugEnabled gets its lines, and one without debug is asked nothing
- verdict instances: a host with no config, or one that leaves a key out, judges on the defaults
- verdict instances: a stood-down instance asks the client for no item
- verdict instances: Judge twice on a loading item tells the host once

### test_verdict_settings.lua (25)

- verdict settings: VerdictSettings is at minor 4, paired on the Verdict shell's minor
- verdict settings: the six defaults are Drop Watcher's (defaults/Profile.lua comparison)
- verdict settings: Rows answers the six rows at the host's root, in Drop Watcher's order and shape
- verdict settings: the rows' checks are Drop Watcher's
- verdict settings: another root, no page, and the host's words
- verdict settings: a weight write is a fresh map; 0 removes the stat and an emptied spec
- verdict settings: a weight slider runs -5..20 and stretches to a stored weight beyond it (LibKa0s#107)
- verdict settings: a spec's stats are its primary stat, Stamina and the four secondaries
- verdict settings: unwanted types are the class's weapons, then shields where a spec carries one
- verdict settings: an unwanted mark is a fresh map, and the last one cleared drops the spec
- verdict settings: the spec strip keeps the remembered spec, else yours, else the first
- verdict settings: on Forever the strip lists your class's talent trees by name
- verdict settings: the import's line says what came in, or why nothing did
- verdict settings: Reads.SpecName and Reads.TalentTreeNames answer their absent values
- verdict settings: Weights draws your class's specs as a sub-strip and one slider per stat
- verdict settings: each tab's note is followed by one ROW_VSPACER gap, through TextRow's gapBelow (LibKa0s#127)
- verdict settings: a weight slider hands the whole map to spec.set, for the spec on screen
- verdict settings: on Forever the strip opens on your top talent tree
- verdict settings: the Pawn import box replaces the spec on screen's weights and says what came in
- verdict settings: an out-of-range Pawn import shows its true values, and a slider write keeps them (LibKa0s#107)
- verdict settings: with no spec.print the import writes and puts no unprefixed line in chat
- verdict settings: Unwanted types lists the class's weapon types and marks one per spec
- verdict settings: the whole section draws Scoring, Weights and Unwanted types, each under its heading
- verdict settings: Tabs answers the two editor tabs, keyed by their rows' group
- verdict settings: nothing to draw into, or a helpers missing a member, builds nothing and raises nothing

### test_verdict_golden.lua (66)

- verdict golden: the table is Drop Watcher's, every kernel case named once
- verdict golden kernel: upgrade: a plate helm 10 levels over the worn one
- verdict golden kernel: downgrade: a plate helm 10 levels under
- verdict golden kernel: sidegrade: equal item level
- verdict golden kernel: sidegrade: at the band's edge (+10, band 10)
- verdict golden kernel: upgrade: one past the band's edge (+11, band 10)
- verdict golden kernel: downgrade: one past the band's lower edge (-11, band 10)
- verdict golden kernel: upgrade: an empty slot
- verdict golden kernel: upgrade: a ring against the lower of two worn rings
- verdict golden kernel: cantUse: plate for a mage
- verdict golden kernel: cantUse: an intellect plate helm for Arms (primary stat)
- verdict golden kernel: cantUse: the item's class list leaves the warrior out
- verdict golden kernel: doesntWant: plate is on Arms' undesired list
- verdict golden kernel: unknown: the slot was never read
- verdict golden kernel: unknown: a tabard is not gear
- verdict golden kernel: unknown: no item level
- verdict golden kernel: unknown: facts that are not a table
- verdict golden kernel: ilvlFirst: item level and score agree
- verdict golden kernel: ilvlFirst: the score disagrees, a sidegrade
- verdict golden kernel: ilvlFirst: Pawn pending, item level alone with scorePending
- verdict golden kernel: ilvlFirst: the weights scorer values strength
- verdict golden kernel: scoreFirst: the score decides over a lower item level
- verdict golden kernel: scoreFirst: a tie within 1% falls to item level
- verdict golden kernel: scoreFirst: no score, item level with noScore
- verdict golden kernel: scoreFirst: Pawn pending, scorePending and noScore
- verdict golden kernel: scoreFirst: the weights scorer by talent tree
- verdict golden kernel: forever: an intellect plate helm passes the soft stat gate
- verdict golden kernel: forever: plate below level 40 is cantUse (armorLevel)
- verdict golden kernel: compareOwned on: a better helm in the bags is the baseline
- verdict golden kernel: compareOwned off: the bags are not read
- verdict golden kernel: heirloomProtect on: an upgrade over an heirloom reads as a sidegrade
- verdict golden kernel: heirloomProtect off: the upgrade stands
- verdict golden kernel: tier token: an omni token folds to its best tier slot
- verdict golden kernel: tier token: another class's token is cantUse
- verdict golden kernel: group: a looter's upgrade over their inspected chest
- verdict golden kernel: group: the item's spec list leaves the looter's spec out
- verdict golden kernel: off-spec: a shield Fury cannot use is an upgrade for Protection
- verdict golden kernel: collect: a mount not yet learned is newCollect
- verdict golden kernel: collect: a known mount is collected
- verdict golden kernel: collect: a pet with no answer yet is collectUnknown
- verdict golden kernel: collect: a pet held 1 of 3 is collected, petPartial
- verdict golden kernel: collect: a recipe of a profession you lack is cantUse
- verdict golden kernel: collect: an appearance not learned is newCollect
- verdict golden kernel: collect: a whitelisted known mount adds whitelisted
- verdict golden kernel: collect: a lockbox answers its kind word
- verdict golden kernel: collect: a whitelisted lockbox adds whitelisted
- verdict golden kernel: collect: an item of no kind is item, category other
- verdict golden kernel: collect: gear has no collection verdict
- verdict golden kernel: collect: a forced item whose class is not read is unknown
- verdict golden: the read half is Drop Watcher's, every case named once
- verdict golden me: retail: a leather helm over the worn one is an upgrade
- verdict golden me: retail: a plate helm is cantUse for a rogue
- verdict golden me: retail: the weights scorer disagrees, a sidegrade
- verdict golden me: retail: compareOwned reads the better helm in the bags
- verdict golden me: retail: leather on the spec's undesired list is doesntWant
- verdict golden me: retail: an upgrade over a worn heirloom is a sidegrade (the default protects)
- verdict golden me: retail: Pawn ready but the drop unread, scorePending
- verdict golden me: retail: Pawn values the drop and the helm on the drop's best scale
- verdict golden me: retail: a mount not yet learned is newCollect
- verdict golden me: retail: a box that reads Locked is a lockbox
- verdict golden me: retail: off-spec, a shield Fury cannot use is an upgrade for Protection
- verdict golden me: forever: a plate helm over the worn one, no score: item level, noScore
- verdict golden me: forever: the weights scorer decides over a lower item level
- verdict golden me: forever: Pawn ready but the drop unread, scorePending
- verdict golden me: forever: plate at level 30 is cantUse (armorLevel)
- verdict golden me: forever: a box that reads Locked is a lockbox

### test_glow.lua (15)

- glow: the major registers with Core, and reports its file minor
- glow: absent LCG -- Start answers false for every style and Stop is quiet
- glow: LCG registered AFTER the driver loads is reached at call time
- glow: pixel maps every knob to its LCG position, key at 10 and frameLevel at 11
- glow: pixelLength 0, negative, a string or nil goes as nil; a positive number passes
- glow: pixelBorder and procStartAnim are false only when false
- glow: a numeric knob that is not a number goes as nil
- glow: autocast maps 9 positions and button 4, button with no key
- glow: proc gets a fresh options table per call, never the caller's knobs
- glow: nil and non-table knobs read as empty, and the call still happens
- glow: an unknown style or a nil frame answers false and calls nothing
- glow: a missing LCG member answers false or is skipped, and others still work
- glow: Stop shapes -- one style, keyless button, stop-all in order, unknown is a no-op
- glow: stateless -- Start never stops, and repeated Starts all reach LCG
- glow: Glow.lua names LibStub(...) only in the Core probe and the LCG resolver

### test_toast.lua (55)

- toast: the major loads at minor 6 and reports its one file
- toast: without Core the major is absent (no NewLibrary)
- toast: New refuses a descriptor without a builder, naming it
- toast: a method called on something that is not an instance raises
- toast: nothing is built before the first Show
- toast: the builder is called with the toast's frame and the payload, and sizes it
- toast: a builder answering no size keeps the descriptor's, else the library's
- toast: a builder answering false skips the payload and the next one shows
- toast: a builder that raises costs its payload, reports through the error handler, and the next shows
- toast: one at a time; the rest wait and show in the order they came
- toast: past the cap the oldest waiting payload is dropped
- toast: a toast closed mid-drag stops moving
- toast: a cap under one still keeps the payload just queued
- toast: Stats names the waiting payloads' keys, oldest first, false for none
- toast: the cap defaults to MAX_QUEUE
- toast: Remove drops queued payloads by key and closes the one on screen
- toast: it closes after the host's duration and the next one shows with its own countdown
- toast: a duration that is missing or not a positive number is DURATION
- toast: hovering pauses the countdown and leaving resumes it with the time it had left
- toast: leaving onto the toast itself (a child control) keeps it paused until the pointer goes
- toast: the countdown resumes off the close mark even after its scripts were set again
- toast: closing a toast while a leave watch runs cancels the watch
- toast: a resumed countdown never has less than a second
- toast: a sticky toast has no countdown and pausing it does nothing
- toast: the close mark closes it and the next one shows
- toast: a right-click anywhere closes it; a left-click does not
- toast: hovering the close mark pauses, and a right-click on it closes
- toast: Attach wires a host control to the pause and the right-click, keeping its own script
- toast: Attach before the first Show builds the frame and wires the control to it
- toast: the frame is the T5 alert tier: HIGH, toplevel, mouse-enabled, clamped
- toast: the alert sound plays when the host says so, on the host's kit or the default
- toast: soundFile plays the host's file on Master, and nothing else plays
- toast: soundFile may be a getter, read as each toast shows
- toast: a soundFile that is no file falls to the kit path as it always did
- toast: soundFile stays behind d.sound, and a client without PlaySoundFile plays nothing
- toast: no sound when the host says no
- toast: the frame takes the host's scale, read again on Refresh
- toast: the saved position is applied in UIParent's units, divided by the scale
- toast: with no saved position it sits at defaultPosition, else POINT
- toast: it drags only while the host says it may
- toast: a drag saves the point times the scale, so the anchor survives a scale change
- toast: ResetPosition hands the host nil and goes back to the default
- toast: Hold puts the toast on screen back at the head and shows nothing until Release
- toast: Hold(true) keeps the toast on screen and holds only what follows it
- toast: a held toast gets its full duration again when it returns
- toast: Preview shows past a Hold without releasing it
- toast: Clear is the stand-down: nothing on screen, nothing waiting, no countdown, no hold
- toast: Clear before anything was shown builds nothing
- toast: Preview shows now, sticky, and the toast it covered waits at the head
- toast: Stats and Current describe the toast
- toast: the debug sink hears the shell, and a sink that raises costs nothing
- toast: the skin and the close mark are Core's, called with the host's owner
- toast: on a Core with no ApplySkin or MakeCloseButton it still shows and closes
- toast: a close mark Core cannot build (no frame) leaves the toast without one
- toast: two instances keep separate queues and frames

### test_toast_stack.lua (36)

- toast stack: with stack = 3, three of five show at once and two wait
- toast stack: each visible toast has its own countdown
- toast stack: closing one re-flows the rest and pulls the next from the queue
- toast stack: the head sits at the saved point and the rest grow DOWN by default
- toast stack: stackGrow = UP stacks above the head, with the host's gap
- toast stack: a saved point on a side keeps the stack aligned to that side
- toast stack: a gap that is not a number of pixels is STACK_GAP
- toast stack: hovering one pauses only that one, and its leave resumes only it
- toast stack: Pause and Resume hold and free every visible countdown
- toast stack: Hold puts every visible toast back at the head of the queue, in order
- toast stack: Hold(true) keeps the stack up and holds what follows
- toast stack: Remove closes a visible toast and drops a waiting one
- toast stack: Remove counts a key both visible and waiting
- toast stack: maxQueue still bounds only what waits
- toast stack: Hold with a full queue sends the stack back without dropping a payload
- toast stack: a cap under the stack's size still keeps every toast sent back to wait
- toast stack: a shrinking stack sends its tail back past a full queue, dropping nothing
- toast stack: Stats keeps every v1 field and adds the stack's
- toast stack: SetStack shrinks the stack, sending the tail back to the head of the queue
- toast stack: stack and stackGrow may be getters, read again on Refresh
- toast stack: Refresh hands the stack back to the descriptor after a SetStack
- toast stack: a stack that is not a count of at least one is one
- toast stack: dragging any toast moves the head, and the saved point is the head's
- toast stack: a head closed mid-drag stops moving and the next head takes the saved point
- toast stack: a drag from a follower holds every countdown, so the head it moves cannot expire
- toast stack: a leave mid-drag does not restart a countdown; the drag's end does
- toast stack: a toast pumped in mid-drag does not yank the moving head, and waits to count
- toast stack: a head taken down mid-drag saves the drag's point, and the next head takes it
- toast stack: a preview put at the head mid-drag ends the drag where the player left it
- toast stack: a host's Pause before a drag is not undone when the drag ends
- toast stack: frames are pooled: a closed toast's frame carries the next one
- toast stack: each frame has its own close mark, closing only its toast
- toast stack: Attach from the builder wires the control to the toast it was drawn on
- toast stack: Preview shows at the head, and a full stack sends its tail back to wait
- toast stack: Clear takes the whole stack down
- toast stack: without the stack field (or with 1) it is the v1 toast: one frame, one at a time

### test_toast_coverage.lua (10)

- toast coverage: Toast is at minor 6 and publishes the sound channels
- toast coverage: with no d.alpha a toast shows fully opaque
- toast coverage: d.alpha, a value or a getter, is the toast's opacity as it shows
- toast coverage: SetAlpha applies to each of a stack of three
- toast coverage: d.alpha clamps to 10% .. 100%, and anything that is no number reads as 1
- toast coverage: Refresh re-reads d.alpha and ends an earlier SetAlpha
- toast coverage: at 10% the close mark ignores the toast's alpha
- toast coverage: with no d.channel the alert plays on Master, file and kit alike
- toast coverage: d.channel, a value or a getter, is the channel both paths play on
- toast coverage: a channel outside the list plays on Master

### test_feed.lua (29)

- feed: the major loads at shell minor 6 and reports its six files
- feed: the published defaults are the design's numbers
- feed: d.strata absent builds the container at lib.STRATA, frame-layering's T5 HIGH
- feed: d.strata = "DIALOG" builds the container at DIALOG, and every client strata is taken
- feed: an invalid d.strata falls back to lib.STRATA rather than raising
- feed: d.strata survives Refresh and Clear, and a rebuilt push keeps it
- feed: without Core, or with a Core under minor 20, the major is absent
- feed: the five secondaries are paired on the shell's minor
- feed: the secondaries load to nothing without the shell
- feed: New raises without d.content, naming it
- feed: a method called on something that is not an instance raises
- feed: every instance member is on a new feed, copied from the shell's method table
- feed: Stats answers its full shape on a new feed
- feed: nothing is built until the first push, which builds the container and answers new
- feed: the newest row sits at the anchor for both grows, the older ones stacked away from it
- feed: past the shown cap the oldest row drops over DROP_FADE and is then released
- feed: Visible answers false for a key-less row, and a key-less push never merges
- feed: content answering false skips the payload and answers false
- feed: content raising reaches geterrorhandler, skips the payload and the feed runs on
- feed: Get answers the live payload; Update repaints in place without moving or pulsing
- feed: Repaint re-runs content for one row; Dismiss drops it
- feed: RepaintAll re-runs content for every live row
- feed: Clear stands the feed down and leaves it reusable
- feed: while held pushes queue, merge in the waiting list, cap at maxQueue and drain the newest shown
- feed: Preview shows sticky preview rows; ClearPreview drops only those
- feed: Stats answers its full shape at every stage
- feed: the frames made stay constant over 200 pushes once the pools are warm
- feed: Refresh re-reads the getters and re-anchors the container
- feed: __Step ticks a built feed whether the clock is armed or not

### test_feed_model.lua (37)

- feed model: an empty descriptor snapshots every published default
- feed model: garbage values fall back to the defaults, and unknown keys are ignored
- feed model: good values are kept, clamped where the contract clamps
- feed model: the countdown bar's look keys default to the old look, clamp and fall back (F25)
- feed model: glowThickness and glowIntensity default to the old glow, clamp and fall back (minor 8)
- feed model: the corner count, the icon's look and the bar's opacity default, clamp and fall back (#43)
- feed model: each group is a value or a getter, and a getter that raises answers nothing
- feed model: SlotOffset adds each slot's inset, inward from the screen edge
- feed model: NudgeFromRect round-trips SlotOffset for every slot, both grows and two scales
- feed model: NudgeFromRect clamps only to the screen, never to NUDGE_MAX (minor 4, LK-120)
- feed model: the snapshot keeps a nudge up to NUDGE_LIMIT and clamps past it (minor 4)
- feed model: PlaceFromRect takes a drop far from the slot to the nearest slot, unclamped (the snap-back)
- feed model: PlaceFromRect keeps a rect at its slot for every slot and both grows
- feed model: PlaceFromRect redraws every drop on a 1920 x 1080 screen where it was dropped
- feed model: PlaceFromRect breaks a tie in SLOTS order
- feed model: on ultrawide screens a drop re-slots to the nearest slot and lands exactly (F40)
- feed model: the 32:9 residual drop LibKa0s#120 named lands exactly from BOTTOM (F40)
- feed model: RowHeight never goes under rowHeight, and sums the filled lines
- feed model: Layout stacks mixed heights with the gap, newest at 0
- feed model: the fade enter eases out over enterTime
- feed model: the four slides start a full width or height away, at full alpha
- feed model: an enter of none is no enter at all
- feed model: hold draws the exact bar, then the fade, then done
- feed model: a drop fades from the alpha it had over DROP_FADE, whatever pauses
- feed model: a sticky entry stops at the end of its enter and draws no bar
- feed model: paused stops t, but not the pulse
- feed model: a merge inside the window restarts the hold without replaying the enter
- feed model: no merge outside the window, with mergeWindow 0, or into a dropping entry
- feed model: a merge into a waiting entry takes only the payload and the time
- feed model: a raising reducer keeps the newer payload and hands back its error
- feed model: a reducer answering nil keeps the newer payload
- feed model: Drain presents only the newest n, oldest first, and frees the rest
- feed model: exit defaults to fade over exitTime, which follows fadeTime
- feed model: the default exit is the old fade, frame for frame
- feed model: each slide exit leaves toward its side by a width or a height, fading as it goes
- feed model: exitTime, not fadeTime, times the exit; exit none ends at the hold's end
- feed model: a drop leaves the way the exit does, over DROP_FADE, from where the row stood

### test_feed_style.lua (49)

- feed style: the container is HIGH, not toplevel, clamped and mouse-off; rows sit above it
- feed style: overlapping rows and peer feeds sit in distinct level bands (frame-layering-§3)
- feed style: from the skin the fill is S.Shell with noTopBar and noBands, recorded
- feed style: each bgType override draws the row's own fill over a keepEdge Shell record
- feed style: a Refresh from the skin's fill to an override hides the skin's fill
- feed style: BarBorder is called with the style's triple and its companion
- feed style: the border color is tint, then class, then the skin's, then the custom color
- feed style: every string goes through S.HudFont and none through a bare SetFont
- feed style: the text color is the spec's, then the class's, then the skin's, then the custom
- feed style: the icon is cropped at 0.08 through S.IconBorder with hud on
- feed style: the glow is the highlight's color, then the skin's glow, then the custom, in ADD
- feed style: the glow's strips are 2 UI units and its breath runs 0.35 + 0.35 sin, untouched (minor 7)
- feed style: glowThickness sizes the strips and glowIntensity is the breath's peak, half its midline
- feed style: a Refresh re-hangs the glow and re-reads its peak on the live row
- feed style: a skin switch keeps the glow's thickness and peak
- feed style: a skin switch repaints the live rows through content
- feed style: the degraded look draws without Skin, an unregistered owner or a Core facade
- feed style: the countdown bar follows the hold, flat white without a skin
- feed style: an untouched bar draws as before: the foot, from the left, 2 px, draining, no track
- feed style: barPosition top runs the bar along the row's top inner edge, the row unmoved
- feed style: barFrom right anchors the bar at the right edge, at the foot or the top
- feed style: barDirection fill draws 1 - frac, growing from empty over the hold
- feed style: barHeight sizes the bar, clamped to 1..12
- feed style: barHeight 1 at 1.6875 px per unit rounds to 2 whole pixels, its offsets on the grid
- feed style: barHeight is UI units snapped to whole pixels, the track's height and offsets too
- feed style: at 2.8 px per unit barHeight 2 draws round(5.6) = 6 pixels, 6 / 2.8 units
- feed style: under one pixel per unit barHeight 1 still draws one whole pixel
- feed style: at one pixel per unit the default bar is the old 2 units
- feed style: rows at different fractional positions draw bars of equal whole-pixel height
- feed style: barTrack draws a full-width track under the bar, shown and hidden with it
- feed style: the track follows the skin's bar.bg unless its companion is off
- feed style: a Refresh that only flips the bar's direction re-sizes it, the clock unmoved
- feed style: a Refresh that turns timerBar off hides every live row's bar, a merge after included
- feed style: a row's height and line steps count the size the skin draws, not the stored one
- feed style: the plain look draws the stored fill and edge and measures the client's fonts
- feed style: the bar's texture and color follow the skin each on its own companion
- feed style: a gradient fill and an LSM border reuse their objects across repaints
- feed style: every row string is built from a template, so the first paint's SetText has a font
- feed style: a part without a style wears the row's font object; a styled part its own
- feed style: two parts with one style share one cached font object, across repaints
- feed style: a part style's font, outline and shadow draw; garbage is ignored and the size clamps
- feed style: a styled size moves the measured height and the line steps
- feed style: a part that loses its style on the next paint goes back to the row's font object
- feed style: the plain look ignores part styles and does not raise
- feed style: parts compose with their separator; an unmeasurable width shows every piece
- feed style: pieces drop from the end until the text fits the width the line leaves it
- feed style: the other strings on the line take their width first
- feed style: the first piece is never dropped, and an overflowing one is bounded to ellipsize
- feed style: a pooled string bounded by one payload is unbounded for the next

### test_feed_style_43.lua (15)

- feed style: defaults draw as before: the count after the title, the 0.08 crop, the skin's icon edge
- feed style: countEdge anchors the count at the right edge, the title ellipsizing before it
- feed style: countEdge bounds a parted title before a plain count, at the same corner
- feed style: countEdge keeps a parted count whole, a long parted title ellipsizing before it
- feed style: countEdge keeps a parted count's first piece at full width before the title's
- feed style: countEdge mirrors under right alignment: the count at the left text edge
- feed style: iconZoom crops the texcoord, plain and skinned, loosening on a Refresh
- feed style: the crop's floor is for game icon art only; other art takes its iconZoom
- feed style: iconAlpha sets the icon texture's alpha
- feed style: an icon border not from the skin draws the style's edge, the skin's hidden
- feed style: an icon border off the skin takes an LSM style on a backdrop, and draws without a skin
- feed style: a spec's iconBorderColor wins over the style's
- feed style: off the skin a spec.tint draws no ring over the icon's own edge
- feed style: barAlpha applies under barColorFromSkin
- feed style: barAlpha applies to the swatch

### test_feed_glow.lua (4)

- feed glow: at thickness 4 the side strips are inset by 4 top and bottom, so no corner is drawn twice
- feed glow: a Refresh to a new thickness re-insets the side strips
- feed glow: the row's own alpha-blended border keeps its full-length strips
- feed glow: at glowIntensity 0 the glow is off, and a sticky highlighted row lets the clock sleep

### test_feed_alloc.lua (3)

- feed alloc: a push of a new key allocates nothing once the pools are warm
- feed alloc: a merge into a live row allocates nothing once the pools are warm
- feed alloc: 100 ticks with one glowing sticky row allocate nothing

### test_feed_motion.lua (17)

- feed motion: the clock arms on the first push and is nil once every row has gone
- feed motion: a feed showing only sticky rows sleeps once their enter is done
- feed motion: a frozen feed sleeps with no pulse, and a merge's pulse wakes it until it ends
- feed motion: one tick advances at most MAX_DT, so a hitch never skips a row's life
- feed motion: a merge inside the window calls d.merge, restarts the hold, pulses and moves to index 1
- feed motion: without d.merge the newer payload replaces the older one
- feed motion: a merge while the row is entering keeps the enter running
- feed motion: past the merge window, or with mergeWindow 0, the same key is a new row
- feed motion: a dropping row is never merged into; the push is a new row
- feed motion: smooth reposition reaches targetY over SLIDE_TIME, calling SetPoint only while it moves
- feed motion: with smooth off a row snaps to its new Y
- feed motion: settle calls content once at paintedAt + settle and never again
- feed motion: an untouched exit fades where the row stands, as before
- feed motion: a slide exit carries the row out toward its side while it fades
- feed motion: exit none takes the row away the moment its hold ends
- feed motion: a dismissed row leaves by the exit, over DROP_FADE
- feed motion: a hovered row holds its exit where it is while the feed is pinned

### test_feed_input.lua (23)

- feed input: with pin, hovering any row freezes the feed: time, Y, queued pushes, merge in place
- feed input: the freeze is derived, so dismissing the hovered row ends it
- feed input: a hovered row dropped by Update, Repaint or a merge's content skip ends the freeze
- feed input: ClearPreview, or a Preview over a hovered preview row, ends the freeze it held
- feed input: the shown cap dropping a hovered row ends the freeze, and so does Refresh turning pin off
- feed input: onEnter and onLeave reach the host once each, a dropped hovered row included
- feed input: without pin only the hovered row pauses; the rest run on
- feed input: a right-click dismisses with rightDismiss on and reaches onClick with it off
- feed input: onClick receives (payload, button, key) for every other click while locked
- feed input: a left click while unlocked is a drag's and never reaches onClick
- feed input: SetClickThrough turns the mouse off on live and later rows, ends hover and freeze, drains
- feed input: SetLocked(false) docks a DragHandle with the host's label on the side the stack grows away from
- feed input: the drag handle is as wide as the toasts, and follows a width a Refresh changes
- feed input: onAnchorClick(button) answers the handle's right-click and its settings mark
- feed input: without onAnchorClick the handle's clicks are the drag handle's own
- feed input: an unlock is refused in combat and answers true without Widgets
- feed input: a drag stop calls onMoved(x, y, slot) with the nudge for the nearest slot and re-anchors
- feed input: a drop far from the slot redraws where it was dropped, from the nearest slot (the snap-back)
- feed input: a drop 2600 units away on a wide UIParent saves where it was released (FeedModel 4, LK-120)
- feed input: SetStrip docks the host's strip through Widgets' HUD docking, clear of the handle
- feed input: the drag handle inherits the feed's strata and the strip copies it, HIGH or d.strata's
- feed input: a strip never overlaps the drag handle, whichever way the stack grows
- feed input: a strip sits on the top edge growing down too, and flips under it near the screen's top

### test_feed_close.lua (11)

- feed close: a row whose life runs out closes once with "fade", its frame and payload in hand
- feed close: the shown cap's drop closes with "drop" when its fade ends, not when it starts
- feed close: a row whose content now skips it drops and closes with "drop"
- feed close: Dismiss and the right-click close with "dismiss"
- feed close: Clear closes live and leaving rows with "clear"; ClearPreview too
- feed close: a hovered row's onLeave comes first, then its onClose
- feed close: a payload never shown closes nothing (content skip, waiting list, held drain)
- feed close: a raising onClose reaches geterrorhandler and the feed runs on
- feed close: without onClose every path runs as before
- feed close: a slide exit closes once with its reason, when the exit ends (FeedModel 5)
- feed close: exit none closes with "fade" at the hold's end, and a capped drop with "drop" at once

### test_feed_preview.lua (15)

- feed preview: PreviewRow answers a handle whose frame sits under the parent, hidden until painted
- feed preview: PreviewRow raises without a parent frame, and a descriptor is optional
- feed preview: a preview row draws exactly what a live row draws for the same spec
- feed preview: on the skinned path a preview row wears the live row's font objects
- feed preview: Paint takes a copy of the spec, and a later paint draws only what it is given
- feed preview: a static bar draws at the fraction given, and none without one
- feed preview: Regions answers every part's rect in the row's own coordinates
- feed preview: an empty part's rect is its slot, at the height it would draw
- feed preview: under right alignment the parts and their empty slots swap sides
- feed preview: under countEdge the count's rect sits at the corner, the title bounded before it
- feed preview: a filled part whose width cannot be measured takes its slot
- feed preview: Release hides the row, retires the handle, and the parent's next preview reuses it
- feed preview: a preview row never touches a feed's machinery
- feed preview: a repaint with the look unchanged takes no new snapshot, and a change takes one
- feed preview: a getter is read at every paint, and only a new answer re-snapshots

### test_feed_opacity.lua (8)

- feed opacity: the shell is at minor 6 and the model at minor 10, with the range published
- feed opacity: an empty layout snapshots alpha 1, today's draw
- feed opacity: layout.alpha clamps to 10% .. 100%, and anything that is no finite number is 1
- feed opacity: with no layout.alpha the container is fully opaque
- feed opacity: layout.alpha reaches the container on the build, and a Refresh re-reads it
- feed opacity: the rows' own alphas are untouched by the feed's
- feed opacity: FeedInput is at minor 4
- feed opacity: at 10% the drag handle and the test and sim strips ignore the container's alpha

### test_secret_first.lua (2)

- secret first: every payload finite() asks issecretvalue before any comparison
- secret first: FeedRowFit's width read asks about a secret width before inspecting it

### test_secret_readers.lua (4)

- secret readers: Toast takes a builder's secret width and height as no size, with no raise
- secret readers: Core's MakeResizable reads a frame's secret size as none, with no raise
- secret readers: a drag handle with no host guard reads a secret scale as the fallback
- secret readers: each of the three asks issecretvalue before any comparison

### test_callout.lua (52)

- callout: the major loads at minor 9 and reports its primary file
- callout: without Core the major is absent (no NewLibrary)
- callout: New refuses a descriptor without a db, naming it
- callout: a method called on something that is not an instance raises
- callout: nothing is built before first use, and nothing wakes
- callout: the frame is the screen alert tier, clamped, and never takes the mouse while locked
- callout: the stock texts, the packs and the lines are data
- texts: every pack folder ships exactly LINES as .ogg, beside its credits
- countdown: the first number shows at the call, and onTick hears it
- countdown: the number flips exactly when ceil(endsAt - now) changes
- countdown: a frame that skips past several integers shows the number now, once
- countdown: nothing shows while the remainder is above `from`
- countdown: from is clamped to 20, and a non-number endsAt is refused
- countdown: at zero the finish shows, onDone is called once, and the clock sleeps after the hold
- countdown: a Show during the count is replaced by the next number, and its hold fades nothing
- countdown: a held call-out fades on its own hold through a lead-in; the first number still shows
- countdown: a finish's GO fades on its hold when onDone starts the next countdown's lead-in
- countdown: finish may be a stock key, a custom spec, or false for none
- countdown: an endsAt already past finishes at the call
- countdown: Cancel takes it down with no finish and no onDone, and disarms the clock
- countdown: a new countdown replaces the running one
- countdown: a raising callback reaches the error handler and the countdown runs on
- show: a stock key shows its text in its kind's color, and fades after the hold
- show: a number, its string, and a custom text with its kind
- show: nothing to show is refused, and logged
- show: opts.hold and a spec's hold replace the setting's
- show: the player's own text for a stock key is shown in its place
- show: the setting's animation plays, opts.anim overrides it, and none plays nothing
- show: Hide takes it down now and disarms the clock
- settings: Set writes into the host's table and Get reads it back
- settings: an invalid value or an unknown key is refused and nothing is written
- settings: a stored value that is not valid reads as the default and is left alone
- settings: a db getter is followed at every read (a profile switch)
- settings: Get hands out a copy, so the caller cannot change a table it holds
- settings: DEFAULTS seeds a profile with every key the instance reads
- settings: a kind's color is written as r, g, b and painted on the text
- settings: the look reaches the text: face, size, outline and shadow
- settings: a face name nothing resolves falls back to the game's
- position: the frame sits at the saved point, a drag writes it, and Reset forgets it
- position: a locked frame does not move on a drag
- sound: a stock key plays its pack line on the chosen channel
- sound: soundsBase and vendorPath move where the packs are found
- sound: a countdown speaks only from speakFrom down
- sound: a missing file falls back to silence, logged once
- sound: no addon and no soundsBase is silence, logged once
- sound: voice off, a spec's voice = false and opts.voice = false are silent
- sound: a custom text plays its own file; with none it is silent on a pack
- sound: text to speech speaks with the chosen voice, else the client's first
- sound: text to speech without C_VoiceChat or without a voice is silent, logged once
- sound: Voices lists the packs, then text to speech and off
- suspend: the countdown stops with no onDone, everything goes, and Show is refused until Resume
- suspend: Stats reports the state a host's diagnostics prints

### test_callout_look.lua (32)

- look: each animation is the setting's, built once from its own steps
- look: slam lands from 2.2x and fades in; pulse swells and settles; shake runs out and back
- look: blink dims twice; glow flashes the halo and leaves it at its final alpha
- look: a new call-out stops the last one's animation; an unknown opts.anim is the setting's
- look: a countdown's every number animates, and the fade waits for the finish's hold
- look: every outline reaches the text as its flags; the halo is always thick
- look: the shadow is on by default at (1, 1), follows its offsets, and off is no shadow at all
- look: the glow is the halo's alpha (its intensity) and its size over the text (its thickness)
- look: the size sets the frame's height, its width is WIDTH
- look: a LibSharedMedia face is drawn by its path; the skin and game choices are the game's here
- look: a face the client cannot load is replaced by the game's at the same size and flags
- colors: every stock key paints its kind's default on the text and the halo
- colors: each kind is the player's own, set alone, and a custom text takes its kind's
- colors: a write repaints the call-out on screen; a broken stored color reads as the default
- position: a point stored before the frame is built is where it first appears
- position: Set moves the frame now; a broken point is refused, and a stored one reads as the default
- position: a drag that ends without a relative point saves the point twice and finite offsets
- unlock: the drag strip is built over the frame, hidden while locked, shown unlocked
- unlock: the strip's own drag saves the point; d.label names it
- strip marks: d.onClose and d.onSettings reach the strip, each under pcall
- strip marks: a raising onClose or onSettings reaches the error handler, not the strip
- strip marks: a descriptor without them builds the strip as before
- strip marks: on the real strip, the X is present and calls onClose; the gear calls onSettings
- strip marks: on the real strip, a descriptor without them has no X, the gear as before
- unlock: locking mid-drag ends the move and saves the point
- unlock: a Suspend mid-drag on the strip ends the move and saves the point
- unlock: a lock with no drag running leaves the point alone
- position: a stored anchor that is not a region point reads as the default
- unlock: without Widgets there is no strip, and the frame drags itself
- unlock: unlocking builds the frame; the sample is silent and stays past any hold
- unlock: the lock is never written into the host's db, and SetLocked twice is one change
- unlock: locking during a countdown leaves the countdown on screen

### test_callout_voice.lua (30)

- speak from: a countdown from 10 speaks 5 to 1 and GO, and shows every number
- speak from: the setting moves the line, from 1 to 20
- speak from: a number shown on its own follows the same line, a stock key never does
- speak from: text to speech speaks the numbers from the line too
- tts: absent C_VoiceChat, the call-out still shows, says nothing, raises nothing
- tts: a C_VoiceChat without SpeakText is absent too; one without GetTtsVoices has no voice
- tts: present, the line's words are spoken at the player's rate and volume, overlapping
- tts: the voice list is the client's, malformed rows dropped, names defaulted
- tts: a custom text with its own sound plays the file, not the voice; muted and voice=false are silent
- custom sound: the path is played exactly as given, on the player's channel
- custom sound: a FileDataID number is played as that number
- custom sound: it needs no addon or soundsBase, and is not under the pack folder
- custom sound: a missing file is silence, logged once by its path; an empty path is no sound
- custom sound: no PlaySoundFile in the client is silence, logged once
- packs: d.packs offers only the shipped packs, and an undeclared pack is never played
- packs: a v1.96.0 host's two packs, without the announcer, keep the female default and its keys
- packs: a stored pack the host no longer ships reads as the first it does; none shipped is off
- finish false: at zero nothing new shows or plays, the 1 fades, onDone runs once
- finish false: an endsAt already past is onDone at the call, with nothing on screen
- finish: a number finish shows that number; nil is GO; an unknown key is no finish
- from: above 20 is 20; nothing shows until the remainder reaches it
- from: nil is 20, a fraction is floored, a numeric string is read, a nonsense one is 20
- from: negative and zero are 1, so only the 1 shows before the finish
- from: MAX_FROM is 20, the last number a pack has a line for
- suspend: a call-out holding on screen goes at once, with no fade and nothing armed
- suspend: an unlocked frame is locked and its sample goes; Resume does not unlock or re-show
- suspend: a running animation is stopped, and the countdown's onTick and onDone never run again
- suspend: before first use it builds nothing; twice is once; Resume twice is harmless
- suspend: after Resume a countdown runs to its finish as new
- suspend: settings still read and write while suspended

### test_callout_settings.lua (34)

- callout settings: CalloutSettings is at minor 9, paired on the Callout shell's minor
- callout settings: the rows are Look, Sound then Texts, each path-less and bound to the instance
- callout settings: the Texts tab has a color per kind, and a text box and a mute per stock key
- callout settings: text to speech rows are there only while the client lists a voice
- callout settings: every row writes the host db
- callout settings: a muted stock key shows without its voice; the rest still speak
- callout settings: Look answers the look the frame draws
- callout settings: one tab builds with the Options instance's own widgets
- callout settings: a widget's change writes the host db and repaints the preview
- callout settings: Test countdown counts the real call-out from 5; Play shows the picked text
- callout settings: the unlock toggle is the instance's lock, never saved
- callout settings: with no tab the three sections draw one under another, each under its heading
- callout settings: SettingsTabs answers three host tabs that draw their tab
- callout settings: words come from opts.L, read with rawget, else US English
- callout settings: nothing to build into, or an unknown tab, answers nil
- callout settings: an Options instance missing a member it calls builds nothing, and raises nothing
- callout settings: without Options, plain frames: a control per row and the preview
- callout settings: each slider carries the setting's own bounds and step
- callout settings: each list offers exactly the major's choices, in its order
- callout settings: the shadow offsets are drawn disabled with no shadow
- callout settings: a row's write the call-out refuses leaves the db as it was
- callout settings: the font list leads with the skin's and the game's faces, then every LSM face
- callout settings: the call-out's display faces lead the font row, each when it can be drawn
- callout settings: FONT_FACES names the default first, Oxanium Bold, then the two Media minor 13 faces
- callout settings: Preview shows the look on the real call-out without a sound
- callout settings: TestCountdown counts from its argument, 5 by default
- callout settings: the plain preview is drawn in the chosen look, capped at 64
- callout settings: the preview's words carry each kind's color, so a color write shows
- callout settings: a plain number stops at its bounds and steps by its own step
- callout settings: a plain list wraps from its last choice to its first
- callout settings: a plain swatch opens the client's color picker; cancel puts the color back
- callout settings: a plain swatch with no color picker does nothing
- callout settings: a plain refresh syncs every control to an outside write
- callout settings: one plain tab builds that tab's rows alone, with no heading of its own

### test_callout_schema.lua (25)

- callout schema: SchemaRows answers a row with a path under the prefix for every setting a control chooses
- callout schema: every stored row's default is what the instance reads with nothing stored
- callout schema: the host's Validate resolves every row against defaults built from them
- callout schema: the voice row offers and defaults to the packs the host ships
- callout schema: the choice rows refuse what the instance refuses, and texts are trimmed
- callout schema: the text to speech rows are schema rows whatever the client lists
- callout schema: SchemaRows takes the descriptor's path when given none, and refuses with neither
- callout schema: New refuses a d.set with no d.path
- callout schema: on the host's route every write the instance makes goes through the host's seam
- callout schema: a whole texts or muted table on the host's route is one write per stock key
- callout schema: a stored array color shows its own color in the host's swatch
- callout schema: a color row's reader counts a profile at its defaults as unchanged
- callout schema: the text to speech voice dropdown names the voice spoken at its default
- callout schema: a value the host's seam refuses is no write, and the instance says so
- callout schema: a drag's point and Reset position go through the host's seam
- callout schema: a raising host seam under a drag reaches the error handler, not the drag
- callout schema: a host write by path reacts on the call-out (slash set reaches it)
- callout schema: the Options build on the host's route draws rows that carry their paths
- callout schema: a widget's change writes only through the host's seam, and the call-out follows
- callout schema: the Texts tab's boxes, mutes and swatches write through the host's seam
- callout schema: the preview block's session rows and buttons work on the host's route
- callout schema: SettingsTabs on the host's route hands its prefix to each tab
- callout schema: the leaf keys read and write one entry of d.db, as minor 1's tables
- callout schema: a stored color is read in either shape
- callout schema: a host's colorEncode decides the shape the instance writes

### test_callout_layout.lua (18)

- callout layout: CalloutSettings is at minor 9, and an instance carries SettingsTab
- callout layout: SettingsTab answers one host tab, Callout, that draws the side layout
- callout layout: a Preview heading over the preview block, then side tabs Look and Sound
- callout layout: Look holds the face rows and the Colors section; no Sound rows, no stock texts
- callout layout: the Sound side tab draws the voice rows, and the choice holds across a redraw
- callout layout: the one tab's preview block draws no sample line (minor 5); the rest stays
- callout layout: the sample line is followed by one ROW_VSPACER gap, not flush on its buttons (LibKa0s#127)
- callout layout: a Look row writes the host db; the legacy tab's preview repaints
- callout layout: an Options copy without SideTabs draws Look and Sound under their headings
- callout layout: an unknown layout answers nil; the layout wins over a tab
- callout layout: the plain build's side layout draws Look and Sound with no stock texts
- callout layout: SchemaRows with texts = false leaves the stock texts' rows out, colors on Look
- callout layout: SettingsRows with texts = false is the one tab's rows
- callout layout: on the route with texts = false, the host's seam refuses a stock text's and a mute's write
- callout layout: Text to play leads with Countdown 10 to 1, then every stock text
- callout layout: Play with Countdown 10 to 1 counts the real call-out from 10 to 1, with no finish
- callout layout: the countdown pick is a session value the route's validate accepts
- callout layout: SettingsTabs and the three-tab build are as they were

### test_callout_glow.lua (16)

- callout glow: on by default, black at full intensity, 1 px thick, 1 px right and down (minor 4)
- callout glow: the setting rules refuse what is out of range
- callout glow: intensity is the halo's alpha, thickness its size over the text, the offsets its point
- callout glow: no OnUpdate is armed for the glow; it is painted with the call-out
- callout glow: Glow color draws the swatch; off, the kind's color
- callout glow: class over skin over the swatch over the kind, each falling through when it answers nothing
- callout glow: the skin's color needs a registered owner answering one, else it falls through
- callout glow: a glow color in either shape is stored in the instance's
- callout glow: a stored off / soft / strong reads as the same look it drew
- callout glow: Set takes an old choice and writes it as the new keys; Get answers the boolean
- callout glow: toggling over a stored old choice keeps the look that choice implied
- callout glow: MigrateGlow rewrites the old choice as the new keys, once
- callout glow: SchemaRows carries every glow row with its path, default, bounds, validate and onChange
- callout glow: AuraMaster's two columns; the swatch and its class companion never dim
- callout glow: the one tab's Look draws the Glow rows beside Colors, and a write reaches the halo
- callout glow: the plain build draws the intensity as a percent

### test_callout_tag.lua (10)

- callout tag: the tag line ships in minor 8; the major loads at minor 9
- callout tag: Show(key, { tag }) draws the tag under the word and keeps the stock voice line
- callout tag: the tag is drawn in the word's kind color, smaller than the word
- callout tag: a following Show with no tag hides the tag line
- callout tag: Countdown{ tag } carries the tag on every number and on the finish
- callout tag: a countdown without a tag draws none
- callout tag: a non-string or empty tag is ignored
- callout tag: a custom entry's own tag is drawn, and opts.tag overrides it
- callout tag: Stats().tag reflects the current entry, and Hide and the fade clear it
- callout tag: the unlocked sample draws no tag

### test_callout_coverage.lua (16)

- callout coverage: Callout is at minor 9 and CalloutSettings at minor 9
- callout coverage: the three defaults are minor 8's literals
- callout coverage: with nothing stored the call-out shows at full opacity and fades from 1
- callout coverage: a stored opacity shows at it, and the end fade runs from it to 0
- callout coverage: an opacity below 10% or above 100% reads as the default
- callout coverage: an opacity change reaches a shown call-out at once
- callout coverage: the unlocked sample shows at the stored opacity
- callout coverage: with nothing stored the tag line is 0.45 of the word, rounded
- callout coverage: a stored tag line size draws the tag at that share of the word
- callout coverage: with nothing stored the end fade takes 0.25 seconds
- callout coverage: a stored fade-out duration is the end fade's length
- callout coverage: a fade-out of 0 hides the call-out at the hold's end, with no fade
- callout coverage: Look answers the three settings
- callout coverage: the three rows carry their bounds, step, readout and default sentence
- callout coverage: Look's main section is 12 rows, Opacity and Tag line scale after Size, Fade-out after Hold
- callout coverage: the schema rows default to minor 8's values and validate the ranges

### test_waypoint_arrow.lua (37)

- arrow: the major loads at minor 6 and reports its two files
- arrow: without Core the major is absent (no NewLibrary)
- arrow: New refuses a descriptor that does not say where the art sits
- arrow: a method called on something that is not an instance raises
- arrow: nothing is built or armed before a target
- arrow: Rotation is the bearing (x north, y west) less the facing, counter-clockwise
- arrow: Rotation folds every answer into -pi .. pi
- arrow: Rotation answers nil for anything that is not a plain number, a secret included
- arrow: Distance, Fade and Mix
- arrow: GroundFrame picks the nearest 5 degrees, counter-clockwise, wrapping at 72
- arrow: GroundTexCoord lays the frames 8 to a row of 64x44 cells on a 512 sheet
- arrow: Raised, the default, draws the fill, its overlay and a shadow offset down and right
- arrow: Flat, Ridge and Faceted swap the overlay and drop the shadow
- arrow: the ground look picks a sheet frame instead of turning
- arrow: scale 1 draws the 48-unit art box at 60 px, 1.25x minor 1's 48
- arrow: the text sits the gap's 2 units under the art box
- arrow: leaving the ground look gives the textures back their full coords
- arrow: a style that is not one reads as Raised, and STYLES lists all five
- arrow: every look's art ships, uncompressed or RLE 32-bit TGA, power-of-two
- arrow: the body fades from the far color to the near color by distance
- arrow: Use the skin's colors draws the skin's accent far and its good color near
- arrow: with no skin, Use the skin's colors falls back to the custom pair
- arrow: SetTarget measures the player against a map point, every tick
- arrow: world targets, another instance, and no facing
- arrow: a secret facing or a secret position is no value
- arrow: within arrive yards onArrive gets the spec and the arrow comes down
- arrow: arrive = false never arrives
- arrow: a provider that raises is no value, and the arrow runs on
- arrow: format(yards) writes the distance
- arrow: Clear hides and disarms; SetTarget refuses a spec without a place
- arrow: the sample shows at its fixed distance and angle, and a real target waits under it
- arrow: Suspend takes everything down and refuses until Resume
- arrow: scale applies to the frame and is clamped to 0.5 .. 2
- arrow: the saved point places the frame; a drag hands the new point back
- arrow: canDrag false holds the frame still
- arrow: SetPosition takes either shape; ResetPosition tells the host to forget
- arrow: a right click reaches onClick

### test_waypoint_arrow_settings.lua (15)

- arrow settings: five rows in order, each on the host's path, page and group
- arrow settings: the defaults are the arrow's: Raised, the skin's colors on, scale 1
- arrow settings: the style row offers the five looks by name
- arrow settings: the color rows gray out while the skin's colors are drawn
- arrow settings: a setting with no path has no row
- arrow settings: encodeColor shapes the color defaults the host's way
- arrow settings: opts.L overrides a word, read raw so a locale fallback never answers the key
- arrow settings: a change configures the arrow, then tells the host
- arrow settings: the rows pass a Schema instance's shape check, and a write reaches the arrow
- arrow settings: ConfigureFrom reads the host's paths
- arrow settings: the Text block is the Font block's six rows, the companions, then three extras
- arrow settings: given an Options instance the Font rows are O.FontGroup's own
- arrow settings: a Text row's change configures the arrow
- arrow settings: every row, the Text block's too, passes a Schema instance's shape check
- arrow settings: opts.L reaches the composed flags choices and the swatch's class-color sentence

### test_waypoint_arrow_text.lua (17)

- arrow text: the defaults follow the skin, below the arrow, in yards, with no label line
- arrow text: a value that is not valid reads as the default
- arrow text: FormatDistance in yards and compact, with the host's strings
- arrow text: compact units reach the text, and d.strings words it
- arrow text: d.format gets the yards and the units, and its string wins
- arrow text: Show the label adds the target's label on a second line
- arrow text: with no distance the label shows alone and dim, the label line or not
- arrow text: the sample previews the label line with its own label
- arrow text: each position anchors the text to its side of the art box
- arrow text: the hit rect grows toward the text's side
- arrow text: Hidden hides the text and the art still points
- arrow text: without a skin, Use the skin's font draws the game's face, outlined, shadowed
- arrow text: the player's font, size, flags and shadow
- arrow text: the color is the swatch's, or the player's class color
- arrow text: with a skin the font goes through its HudFont, the skin's face while it follows
- arrow text: the text never takes the skin's Text role, so a skin switch cannot overwrite the font
- arrow text: ConfigureFrom reads the companion at the font path plus FromSkin

### test_waypoint_arrow_position.lua (11)

- arrow position: x and y place the arrow from the parent's CENTER; the defaults are today's spot
- arrow position: configured x and y win over d.point; SetPosition sets them aside
- arrow position: a drag ends CENTER on the parent's CENTER, written to the host's x and y
- arrow position: the offsets are in the parent's units at every scale
- arrow position: changing Arrow scale leaves the arrow's center where it is
- arrow position: a drag past the range stores the range's edge, which VALID keeps
- arrow position: Lock the arrow holds it still, and canDrag still applies
- arrow position: ResetPosition writes the default spot through the host, then onMoved(nil)
- arrow position: a drag with no centers to read keeps minor 1's point and writes no offsets
- arrow position: the rows are X offset, Y offset and Lock the arrow, on a Position subgroup
- arrow position: with an Options instance the block is O.PositionBlock's, its Reset button hooked

### test_waypoint_arrow_menu.lua (14)

- arrow menu: a right-click opens the menu at the pointer with the stock items, Clear first
- arrow menu: d.menu = false, or no Widgets major, keeps the old right-click
- arrow menu: Clear waypoint goes to the host's onClear with the target, else clears
- arrow menu: Share in chat opens the chat box with the /way line and never sends
- arrow menu: Share in chat prefers ChatFrameUtil.OpenChat where the client has it
- arrow menu: Show on map opens the world map at the target's map, and not in combat
- arrow menu: the sample's map items are disabled and its Clear still works
- arrow menu: Lock and Unlock toggle the lock through the host; Reset position resets
- arrow menu: the host's menuItems adds, reorders or replaces the items
- arrow menu: d.strings words the items
- arrow menu: OpenMenu opens it as a right-click does
- arrow menu: the sample's Clear ends the sample only; the real target under it stays
- arrow menu: Clear acts only on the target the menu opened over
- arrow menu: the arrow coming down closes its menu, and only its own

### test_waypoint_arrow_sample_strip.lua (9)

- arrow strip: the sample strip ships in minor 4; the major loads at minor 6
- arrow strip: with sampleStrip unset, ShowSample builds no strip (existing hosts unchanged)
- arrow strip: sampleStrip = true docks one hud test strip on the frame, with the default text
- arrow strip: a string is the strip's text, and d.strings.SAMPLE_STRIP wins over the default
- arrow strip: a table passes text and icon through; without text it falls back
- arrow strip: HideSample with a waiting target hides the strip and keeps the arrow shown
- arrow strip: HideSample with no target hides the strip and the arrow
- arrow strip: Suspend hides the strip, and a later sample shows it again
- arrow strip: no Widgets major is no strip and no error; ShowSample still answers true

### test_waypoint_arrow_provider.lua (25)

- provider: the file is on the major at minor 1, paired on the arrow's minor
- provider: the shared list is auto, tomtom, arrow, chat with auto the default
- provider: TomTomLoaded asks for the TomTom folder by name and wants its AddWaypoint
- provider: another addon answering TomTom's API without the folder is not TomTom
- provider: the folder loaded with no usable global is not TomTom
- provider: TomTomLoaded is false with no C_AddOns reader, or one that raises
- provider: AddTomTomWaypoint hands TomTom the map point, the title and the source
- provider: AddTomTomWaypoint reads label when there is no title, and passes the three flags
- provider: AddTomTomWaypoint is false without TomTom, without a plain point, or when TomTom raises
- provider: Resolve over every choice and every (TomTom, arrow) pair
- provider: Resolve reads an unknown or missing choice as auto, and only true as present
- provider: ProviderValues names the four choices in order, the arrow's word the host's
- provider: ProviderValues keeps a host's subset in the shared order
- provider: ProviderLabel names a provider, Resolve's answers and auto alike
- provider: ProviderRow is one path row on the host's path with the four choices
- provider: ProviderRow takes a host's default and subset, and no path is no row
- provider: SetLine is the shared chat line, the point in map percent
- provider: SetLine reads the zone from the map, else Map N, and the label when there is no title
- provider: SetLine takes the host's own format, and a broken one falls back to the shared
- provider: SetLine is nil without a plain map point or a provider's name
- provider: MigrateProvider maps Item Search's saved auto / tomtom / arrow one to one
- provider: MigrateProvider maps Trade Craft's saved tomtom / arrow / chat one to one
- provider: MigrateProvider folds Character Ledger's provider and method into one value
- provider: MigrateProvider takes a host's own map table or function, and checks its answer
- provider: the named maps are published for the three addons

### test_waypoint_arrow_opacity.lua (10)

- arrow opacity: WaypointArrow is at minor 6 and WaypointArrowSettings at minor 5
- arrow opacity: alpha defaults to 1, today's draw, and is the setting after scale
- arrow opacity: an opacity under 10% or over 100% reads as the default
- arrow opacity: with no stored value the shown arrow is fully opaque
- arrow opacity: with no Widgets major a stored opacity sets the frame's alpha, live
- arrow opacity: through the fader a stored opacity is the resting alpha a fade-in ends at
- arrow opacity: a live change through the fader reaches the shown arrow and the next fade-in
- arrow opacity: the Arrow opacity row follows Arrow scale, a percent 10 to 100 defaulting to 100
- arrow opacity: a host with no alpha path draws no opacity row
- arrow opacity: at 10% the sample strip ignores the arrow's alpha

### test_charts.lua (15)

- charts: the major loads and reports its three files
- charts: no Core means no major, and the paired files load to nothing without the shell
- charts: New needs a pool, and takes LibKa0s-Pool-1.0's when the host names none
- charts: a host's own pool API is the one used
- charts: truncate counts glyphs, stays inside the cap, and reports the cut
- charts: tipText states the value beside the full label
- charts: fitFontSize shrinks only an overflow, and never under the floor
- charts: StackSegments keeps the top, folds the rest to OTHER, in the global order
- charts: StackSegments with room folds nothing and sorts unlisted keys last, stably
- charts: RangeScale spans the rows, opens when they meet, and answers an empty set
- charts: StripSlots stops widening, and the column stays inside its slot
- charts: StripLabels never lets two collide, and the larger block wins
- charts: StripLabels moves an edge label in, and ties go to the earlier one
- charts: paletteColor cycles, paletteMap keeps a key's color by position
- charts: a palette function is read at every draw, and a bad answer takes the default

### test_charts_draw.lua (31)

- draw: a bar section scales to its longest row, leaves the rows alone, and moves the cursor
- draw: an empty section hides its heading and leaves the cursor
- draw: all-zero rows draw a one-pixel fill, and a row with no color takes the bar color
- draw: a sublabel grows every row and hides again on a row without one
- draw: a second pass reuses every frame
- draw: stacked bars lay their segments end to end and hide the unused ones
- draw: a range bar spans lo to hi on the rows' scale, with its mark and scale line
- draw: a legend wraps, and the first chip on a narrow line stays on it
- draw: a strip's columns scale to the tallest, a zero column is a faint stub
- draw: a strip takes a fixed top, and a top of nothing falls back to the tallest
- draw: an empty strip hides itself and its heading
- draw: a list panel caps its rows, sizes itself, and a reused row forgets its click
- draw: an empty list panel still holds one row's height
- draw: a card states its figure and hover, and a later bind undoes a shrink
- draw: a card's caption stands first, the figure under it, and the card keeps its height
- draw: setCard puts a caption its host moved back over the figure, and leaves its wrap alone
- columns: a section's columns are as wide as its widest label and value, on every bar
- columns: a sublabel counts in the label column
- columns: neither grows past its old fixed width
- columns: a section that names a wider value column gets as much of it as its values need (LibKa0s#178)
- columns: a value column that is no wider width is the default one
- columns: a wide value column leaves the track K.TRACK_MIN, and is never narrower than the default
- columns: the stacked and range sections take a wide value column, and the scale and the legend follow it
- columns: a string the client cannot measure takes the old fixed width
- columns: a secret text's width is never read, and takes the old fixed width
- columns: the unbounded width is read where the client answers one
- columns: a section with no values keeps no room for them
- columns: a reused row is measured afresh, wider and narrower
- columns: stacked and range sections, and a range's scale line, follow their own text
- columns: a legend starts at the track of the section it follows, else at the old fixed column
- draw: a divider's rules flank its title

### test_charts_host.lua (18)

- host: a context with no owner draws Ka0s Default's colors and the font object's face
- host: a host's colors and fonts win, field by field, and a function is read
- host: the text, paint, fill, barFill and panel seams each carry their draws
- host: two contexts keep their own seams, so one addon never paints another's chart
- host: a host fill paints the track and never a bar of data, which only barFill draws (minor 3)
- host: the default tooltip shows a title and its lines, and an empty one shows nothing
- host: a host's tip and hideTip replace it
- host: an owner nobody registered draws the plain way, with no skin
- skin: an owner's context reads its colors and palette from the owner's skin
- skin: the host's color and palette still beat the owner's
- skin: a bar of data goes through the owner's bar texture, and a panel through its Panel
- skin: a label is on the owner's face, recorded for the repaint
- skin: a switch moves the colors in place, repaints both pool lists, then calls onReskin
- skin: an owner's card is the skin's Card, whatever panel the host draws for its lists
- host: with no owner a card stands on the host's panel
- host: a host's heading color is not its cards' figure color, and `figure` is
- skin: Reskin works for a host with no owner, and a card keeps its caller's color
- skin: setCard puts the owner's face back on the figure

### test_charts_heatmap.lua (18)

- charts heatmap: the file is paired on the shell and publishes its constants
- charts heatmap: HeatShade puts any count above zero at step 1 or more, the largest at the top
- charts heatmap: HeatColor runs the ramp from its low color to its high one
- charts heatmap: HeatCellWidth shares the width under the row labels' column, never under 3
- charts heatmap: seven rows by 24 columns, evenly pitched, and the cursor under the axis
- charts heatmap: an empty cell keeps the track, the largest takes the ramp's high color
- charts heatmap: no rows or no columns hides the heading and leaves the cursor
- charts heatmap: a largest count of 0 still draws the grid, every cell in the track color
- charts heatmap: with no ramp the colors run through the palette, green to yellow to red
- charts heatmap: a reskin repaints the cells with the new ramp, with no new render
- charts heatmap: a smaller second render leaves no cell of the first shown, and builds none
- charts heatmap: the caller's grid is only read
- charts heatmap: it forgets the last bar section's columns, drawn or not
- charts heatmap: a cell asks info once, with its row, column and count, and shows the answer
- charts heatmap: with no info a cell's hover is its count
- charts heatmap: a row label and a column label carry their own hover, read when pointed at
- charts heatmap: row labels take rowColor, and the muted color without it
- charts heatmap: the legend stands at the right end of the heading's line, and only when asked for

### test_media.lua (38)

- media: ICON_SETS names the three sets, each with a prefix, a folder and a license
- media: every name in ICONS has a file, and every file has a name, in every set
- media: each icon set's license ships beside its art
- media: the catalog holds every set, not just the first
- media: no Phosphor brand mark ships
- media: the first 113 names are minor 4's, in minor 4's order
- media: every name in TEXTURES, BORDERS and BACKGROUNDS has a file, and every file a name
- media: Texture builds the vendored path, WITHOUT the extension
- media: the texture keys are the labels a player reads
- media: every font in FONTS ships with its license
- media: ICONS holds no duplicate
- media: Icon builds the vendored path, WITHOUT the extension
- media: the file behind an icon path is still <name>.tga on disk
- media: re-attaching the generated catalog never doubles a name, and keeps the table
- media: a prefixed name resolves into its set's folder
- media: an unknown prefix, or a set's name without its prefix, answers nil
- media: IconAuthor names a Game-icons mark's author, and nothing else's
- media: Font builds the vendored path from the catalog's own filename
- media: an unknown name answers nil rather than a plausible path
- media: a missing addon name answers nil rather than a path into nowhere
- media: a consumer that vendors elsewhere passes its own path
- media: RegisterLSM registers every font and every texture, by catalog name
- media: RegisterLSM flags the face western+ruRU, so a ruRU client keeps it
- media: RegisterLSM counts only what LibSharedMedia kept
- media: RegisterLSM counts a face another copy registered first
- media: RegisterLSM never offers a key LibSharedMedia already holds
- media: an LSM without the locale bits gets a plain Register
- media: an LSM without IsValid counts every Register call, as minor 3 did
- media: no LibSharedMedia is 0 registrations, not an error
- media: RegisterLSM offers the flat Solid border LSM does not ship, unless it is held
- media: BORDERS and BACKGROUNDS hold the Glass art, and their paths are extensionless
- media: the Glass art is uncompressed 32-bit TGA, power-of-two on both axes
- media: every statusbar, Ka0s Default's bar among them, is a 256x32 32-bit TGA
- media: every skin's own bar is in TEXTURES, opaque and gray, and tiles along the bar
- media: RegisterLSM registers the Glass border and background, and counts them
- media: dash follows the 113 hand-written names, unprefixed, in media/icons
- media: dash is a white rounded bar as wide as the fat arrow's stem, 12 to 14 of 64 tall
- media: dash's credit ships beside it: drawn for the library, MIT, by its generator

### test_media_fonts.lua (11)

- media: FONTS carries every skin face beside JetBrains Mono
- media: each face names its own locales, and only a face with Cyrillic reaches ruRU
- media: every OFL face ships with its license text beside it
- media: a face off the OFL ships its author's terms verbatim, and the face says the same
- media: Open Sans ships the Apache 2.0 text, and each new face's bytes carry the notice recorded for it
- media: the Callout faces are upstream's static files, unchanged, under their own names
- media: Ka0s Friz Quadrata TT is gone: no key, no file, no record
- media: FONTS.md records every shipped face by file, and the notice of each new one
- media: the README points at FONTS.md and carries no font license or credit of its own
- media: RegisterLSM('X') registers 'Ka0s Nunito' under X's own libs folder, each face with its mask
- media: a ruRU client keeps every Cyrillic face and is refused the western-only ones

### test_icon_browser_sources.lua (28)

- sources: the major registers with the three built-in tabs, in order
- sources: the module is absent without the Media major
- sources: a host tab owns its fileIDs before game does
- sources: hidden built-in tabs are not offered
- sources: a host tab with a built-in's key replaces it; a malformed host tab is skipped
- sources: the built-in descriptors carry label, tooltip and the swatch on glyphs only
- sources: a host's L overrides the built-ins' words, and an L answering its key does not
- sources: TabFor answers each built-in's icons, and nil for a path no tab lists
- sources: List hands the tab's list and filter on, loaded true when the descriptor says nothing
- sources: Markers is the eight raid markers, in order, each named
- sources: Label names a game icon by its texture id, and a host tab by its own name
- sources: Glyphs is every catalog icon at the owner's path, labeled from its key
- sources: a set's prefix is not in its label; the set and its credit are named
- sources: the Glyphs filter lists the library's sets and narrows to one
- sources: Glyphs is built once per owner and set: the same table across reads
- sources: Game icons is both macro lists, filtered All / Spells / Items, each icon once
- sources: a filtered game list holds each icon once (the loose lists overlap the full ones)
- sources: the game list not loaded yet says so, and an empty answer is asked again
- sources: MacroIcons reads both lists, plain texture ids only, never raising
- sources: MacroIcons reads the loose lists first, as the macro icon selector does
- sources: Search matches a marker by name, a glyph by key or label, a game icon by id
- sources: Search narrows its last results, and stays correct when the query widens or the list grows
- sources: WarmSearch builds a list's search text a step at a time, and a search then builds none
- sources: WarmSearch with a clock stops near its budget and goes on from there
- sources: a host tab is searched by its search text, else its names, else the ids
- sources: IsGlyph names a catalog glyph by its path, for any owner, and nothing else
- sources: ColorFrom gives false for white and lowercase hex otherwise
- sources: ValidColor takes none or six lowercase hex digits; Tint reads one as r, g, b

### test_icon_browser.lua (33)

- browser: the major gains New, its two files and the four owner tokens
- browser: New needs the host's folder and its Options instance
- browser: without the window file the browser does not attach
- browser: IconBrowser.lua alone builds and refuses a non-FileDataID, with no lease file
- browser: the window is the template's chrome, titled by the host, above its own catcher
- browser: the window sits in the host's strata and band; its transients go one strata up
- browser: a client without the template gets the plain window, the host's title on its band
- browser: the catcher's dim and the selected cell are the owner tokens, at Quick Comms' pixels
- browser: a host with no skin owner still draws, in the tokens' Ka0s Default values
- browser: tabs in order; the stored icon is preselected and its tab opened
- browser: a host tab is listed first and preselected for its icon
- browser: a hidden built-in tab has no strip button and SetTab refuses it
- browser: a host's words replace the library's, and a locale that answers its key does not
- browser: a click selects, a double-click chooses; Choose hands the opener the icon
- browser: hovering an icon names it, or gives a game icon's texture id
- browser: a long name in the footer stops at the Choose button, on one line
- browser: the grid sits a section gap under the toolbar's row
- browser: Glyphs is every catalog icon at the host's folder
- browser: Game icons is both macro lists, filtered All / Spells / Items
- browser: a filtered game list holds each icon once (the loose lists overlap the full ones)
- browser: the game list not loaded yet says so, and loads on a later visit
- browser: the grid is virtualized: a fixed set of cells re-dressed as it scrolls
- browser: game icon art is cropped and edged; a glyph and a marker are drawn whole
- browser: a scroll under the pointer re-says the hovered cell's tooltip, or hides it
- browser: the wheel over the scrollbar scrolls the grid too
- browser: the area follows the tab band when the chrome learns its width (first open)
- browser: the swatch tints every glyph; Choose hands a glyph its color, white as none
- browser: the color picker its swatch opened closes with the browser, and only that one
- browser: a host's picker tracking is used in place of the browser's
- browser: the swatch's picker tracking leaves nothing on the frame AceGUI pools
- browser: onPickerOpen and onPickerClose hand the host the swatch, with no hook of its own
- icon browser: the window is a companion of the settings row that opened it
- icon browser: its close shows a tooltip on enter and hides it on leave

### test_icon_browser_search.lua (18)

- browser: the search box filters the tab as you type; the count says N of M
- browser: the search box is the library's, with one clear mark and no hand-rolled one
- browser: typing is debounced: Sources.Search runs once a burst, Enter and the clear at once
- browser: a tab switch while a search is pending keeps what was typed
- browser: the Game icons tab warms its search text a step at a time; a close stops it
- browser: a host's SetSearch while a typed search is pending wins, and nothing stale lands later
- browser: the search is kept across tabs and the session's opens, and re-filters each tab
- browser: Game icons carries the Wowhead hint; its button shows the address in a copy window
- browser: a host's copy window is used when it passes one
- browser: [sets] the glyph tab reads the session's list on every keystroke
- browser: [sets] the Glyphs filter lists the library's sets and narrows to one
- browser: [sets] a glyph's tooltip names its set, and a Game-icons mark its author
- browser: Escape over an opener closes the browser only; the opener's Escape comes back after
- browser: Cancel(owner) closes only that owner's browser; Revalidate closes a gone opener's
- browser: Choose in combat answers false, "combat" and calls nothing
- browser: without inCombat the client's combat lockdown refuses Choose
- browser: a stand-down closes it and refuses an open until the stand-up
- browser: two instances do not share selection or search

### test_icon_browser_lease.lua (23)

- icon browser lease: IconBrowser.lua is at minor 7 and IconBrowserLease.lua at minor 1, with ValidFileId, Resolve and Lease
- icon browser lease: the stored pick and the lease live in IconBrowserLease.lua, read at call time
- icon browser lease: ValidFileId takes a positive whole number and nothing else
- icon browser lease: Resolve answers a usable pick as it is, untinted
- icon browser lease: Resolve falls back to the default on every unusable pick
- icon browser lease: an unusable default falls back to the question mark
- icon browser lease: Resolve tints a glyph by its color, white for none, one table per color
- icon browser lease: Resolve never asks the client for its icon lists
- icon browser lease: a FileDataID-only browser offers no Markers and no Glyphs
- icon browser lease: a FileDataID-only browser hands out a FileDataID and refuses anything else
- icon browser lease: one browser is full for one opener and FileDataID-only for the next
- icon browser lease: a browser built FileDataID-only stays so whatever the request says
- icon browser lease: a FileDataID-only request with no tab left to show is refused
- icon browser lease: a lease hands the request's fileIdOnly to its browser
- icon browser lease: Lease needs the host's folder
- icon browser lease: nothing is built until the first ask, and only once
- icon browser lease: a helpers function is read at the first build; nil asks again later
- icon browser lease: a stand-down closes the browser and refuses an Open until the stand-up
- icon browser lease: a profile change, copy or reset on the db closes the browser
- icon browser lease: a db without callbacks, or whose RegisterCallback raises, is skipped
- icon browser lease: the settings window hiding closes it, hooked once on the first build
- icon browser lease: Cancel with an owner closes only that opener's request
- icon browser lease: building the lease's browser does not load the game icon list

### test_skin.lua (36)

- skin: the major registers both files and the sentinel
- skin: the shell refuses without Core, and SkinDefs then attaches to nothing
- skin: without SkinDefs the engine runs and every token is nil
- skin: the schema names each token once, with a known kind
- skin: every registered skin resolves every schema token to its kind
- skin: Ka0s Default sets every token, faces and sizes included
- skin: Ka0s Default's q.* tokens are the client's quality colors exactly
- skin: a skin that sets no q.* token draws the client's quality colors
- skin: Ka0s Default equals the published constants
- skin: Ka0s Default equals the file-local constants it replaces
- skin: Ka0s Default equals LootHistory's constants
- skin: a skin derives from Ka0s Default, and false means none
- skin: RegisterSkin validates, orders and replaces
- skin: the default skin is Ka0s Default on Retail and WoW Forever on Forever
- skin: the default skin falls back to Ka0s Default without Compat or the Forever skin
- skin: on Forever an unregistered owner and an empty skin take WoW Forever
- skin: an unregistered owner is not an owner and reads Ka0s Default
- skin: RegisterOwner reads the host's choice once, in either shape
- skin: SetChoice is idempotent
- skin: SetChoice resolves before the listeners run
- skin: leaving eui after EllesmereUI painted asks for one reload and repaints nothing
- skin: leaving an eui EllesmereUI never painted is an ordinary change
- skin: one owner switching never repaints another's frames
- skin: a repaint replays each recorded frame once, primitives in first-paint order
- skin: a repaint replays frames in the order they were first painted
- skin: the repaint flag is up only while replaying, and a raising primitive stops nothing
- skin: a frame painted for a second owner moves to it; Untrack forgets it
- skin: the frame registry holds its frames weakly
- skin: the facade is late-bound: swapping lib.prim reaches a cached S
- skin: a newer minor keeps every facade table and re-fills it
- skin: Resolve answers the skin's value for the sentinel or a fromSkin companion
- skin: ResetToSkin puts listed keys back on the skin
- skin: ResetToSkin sets a companion named directly to true, stored or not
- skin: ResetToSkin with opts.companions sets every listed pick's companion, stored or not
- skin: DrawsKey answers the key an owner draws by
- skin: DrawsKey answers eui once EllesmereUI paints the owner, Ka0s Default before

### test_skin_override.lua (28)

- skin override: an unregistered owner has none and cannot set one
- skin override: a font and a texture reach every token read, and nothing else moves
- skin override: the override follows a skin switch, over the new skin's table
- skin override: SetChoice itself never clears an override, so the load path keeps the stored pair
- skin override: nil keeps a half, false and the empty string clear it, a repeat changes nothing
- skin override: a painted string takes the override's face on the repaint, and the skin's back on a clear
- skin override: Ignore fonts wins over a font override
- skin override: one owner's override never reaches another owner
- skin override: SetOverride while a reload is pending stores the pair and repaints nothing
- skin override: WriteChoice hands media to the setter as its fourth argument, normalized
- skin override: a stored Ka0s Friz Quadrata TT migrates to Ka0s Ubuntu, Blizzard's Friz does not
- skin override: FROM_SKIN stored as an override means the skin's own
- skin override: a key LibSharedMedia lacks leaves the skin's own, until a pack registers it
- skin override: __BaseTokens is the owner's table without its overrides, EllesmereUI's when it paints
- skin override: BarTexture puts the owner's bar texture on a Texture, tinted
- skin override: BarTexture follows a texture override and its clearing, live
- skin override: with no texture resolved BarTexture is the flat look
- skin override: BarTexture on a StatusBar sets its bar texture and color
- skin override: a nil color keeps the target's current color across repaints
- skin override: a repaint keeps a host's recolor made between paints, nil color or not
- skin override: a flat bar keeps its tint through a texture and back
- skin override: a texture Untrack handed back starts from its own color
- skin override: BarTexture leaves a frame that is neither a Texture nor a StatusBar alone
- skin ignore fonts: the stored HUD face and outline win over a set companion
- skin ignore fonts: Token leaves the HUD face and outline alone, and nothing else
- skin ignore fonts: the stored face wins over a font override, and switching back is live
- skin ignore fonts: BarStyle's font fields are nil, every other field unchanged
- skin ignore fonts: an unregistered owner reads Ka0s Default's HUD face as before

### test_skin_outline.lua (19)

- skin outline: the three modes, in the tab's order, and hud is the default
- skin outline: an owner that never set one draws HUD text only, and the skin's table is untouched
- skin outline: a stored choice stays, all included
- skin outline: every skin states OUTLINE for window and HUD text
- skin outline: all reads the skin, hud drops window text, off drops both
- skin outline: an unknown mode is the default, a repeat changes nothing, listeners fire per change
- skin outline: a painted string takes the mode's flags on the repaint
- skin outline: the mono role is never outlined
- skin outline: Ignore fonts wins whatever the mode
- skin outline: one owner's mode never reaches another, and a font override composes
- skin outline: SetOutline while a reload is pending stores the mode and repaints nothing
- skin outline: WriteChoice hands media.outline to the setter, normalized
- skin font flags: FontFlags is in the vocabulary and the facade
- skin font flags: a picked flag wins, From skin follows the Font outline
- skin font flags: under Ignore fonts From skin answers OUTLINE for the HUD whatever the mode
- skin font flags: under Ignore fonts From skin window text answers none, as its stock text
- skin outline: an owner on the eui source takes the mode over EllesmereUI's derived table
- skin outline: hud survives a later font override and a skin change, and the new face applies
- skin outline: an owner token that follows font.outline follows the mode

### test_skin_owner_tokens.lua (17)

- skin owner tokens: Ka0s Default answers each token's default, exactly
- skin owner tokens: a skin answers its own entry, else the follow token's value in that skin
- skin owner tokens: false in a skin's entry is that skin's none
- skin owner tokens: the library's tokens never move, and an owner with none reads the resolved table
- skin owner tokens: a name with no dot, a schema name and a malformed definition are refused, logged once
- skin owner tokens: with no log hook a refusal reaches the error handler, once
- skin owner tokens: a second registration adds tokens and replaces a name it repeats
- skin owner tokens: one owner's tokens never reach another owner
- skin owner tokens: Divider's token name resolves an owner token and repaints on a skin switch
- skin owner tokens: the owner's font and texture overrides still apply beside them
- skin owner tokens: under Ka0s Default an override still reaches a token that follows it
- skin owner tokens: a name inside a library token family is refused, schema name or not
- skin owner tokens: a follow of another kind is refused; a mistyped skins entry is dropped or flagged
- skin owner tokens: S.Text draws a token name and repaints it on a skin switch
- skin owner tokens: under eui a token answers its follow token's EllesmereUI value
- skin owner tokens: an owner token is no vocabulary entry and needs no SkinDefs change
- skin owner tokens: a shell bump reattaches this file, so its stub never takes the remap

### test_skin_escape.lua (6)

- skin escape: the member and the facade entry exist
- skin escape: a channel past 1 is ff, below 0 is 00, and each rounds to the nearest step
- skin escape: alpha is dropped and a number is written as text
- skin escape: a token the skin leaves alone answers the text alone, through tostring
- skin escape: the facade binds the owner, a dot call works, and one owner's token stays its own
- skin escape: it follows a skin switch, so a caller that caches the string rebuilds it

### test_skin_remap.lua (12)

- skin remap: no opts.tokens, or an empty one, paints exactly what the primitive painted
- skin remap: a danger button paints its fill, edge, label and hover from owner tokens
- skin remap: a skin switch replays the remap, and a fill slot drops the gradient it replaces
- skin remap: a disabled remapped button reads its disabled slot, else text.disabled
- skin remap: an opaque modal Shell paints its window fill flat from the named token
- skin remap: Shell's border, inner rule, top bar and title text slots
- skin remap: a caution callout Panel and Card, an Inset and the nav rail's recolor
- skin remap: a name no token carries, or a value, is ignored for its slot and logged once
- skin remap: a slot named to a token that is not a color is ignored and logged once
- skin remap: a button's hooks reuse its remapped view until the tokens move
- skin remap: the record keeps the caller's remap, so a repaint replays it
- skin remap: under eui a remapped call is the library's, from EllesmereUI's colors

### test_skin_repaint_shown.lua (10)

- skin repaint shown: a shown frame repaints at once, a hidden one waits for its OnShow
- skin repaint shown: Repaint counts only the calls it made now
- skin repaint shown: one watcher a frame, however many changes it misses
- skin repaint shown: an OnShow with nothing pending paints nothing
- skin repaint shown: the paint on show runs as a repaint, and a forgotten frame paints nothing
- skin repaint shown: a target that cannot be hooked or answers no IsVisible paints at once
- skin repaint shown: PaintPending paints the owner's pending frames, or one, at once
- skin repaint shown: a pending frame another owner paints is no longer the first owner's
- skin repaint shown: a host's SetScript("OnShow") after the mark still paints the frame on show
- skin repaint shown: the watcher is the library's own, outside the host's scripts and fades

### test_skin_icon_border.lua (21)

- skin icon border: SkinDefs is at minor 15 and the schema's HUD group carries the family
- skin icon border: Ka0s Default's is Solid 1px, its HUD edge black and its outline #4D4D57
- skin icon border: icon.outline is a nilable HUD color in the schema
- skin icon border: every skin's icon outline shows against its window and the icon's dark art
- skin icon border: icon.outline is the owner's value in every skin, and icon.border kept its own
- skin icon border: every skin sets both tokens itself, each a style the library draws
- skin icon border: without fromSkin IconBorder paints exactly what it did, flat at opts.size or 1
- skin icon border: fromSkin draws a 1 px outline in icon.outline in every skin, never the skin's size
- skin icon border: the 1 px is one physical pixel at any UI scale, with or without fromSkin
- skin icon border: a skin whose icon.borderStyle is None still draws the outline
- skin icon border: SquareIcon's edge is icon.outline, else icon.border
- skin icon border: opts.hud draws icon.border in every skin, black under Ka0s Default, never icon.outline
- skin icon border: without opts.hud, or hud false, the edge is still icon.outline
- skin icon border: opts.hud survives a replay and skin flips, and a skin with no icon.border falls past the outline
- skin icon border: the icon is zoomed 0.08 by default, a frame's icon or a Texture itself
- skin icon border: opts.zoom overrides the zoom, false leaves the coords alone, a frame with no icon is left
- skin icon border: P.unpaint gives the icon its own coords back
- skin icon border: the zoom only tightens, a host's tighter crop stands (SquareIcon crop, then IconBorder)
- skin icon border: the outline and FadeNineSlice's ring re-size when UIParent's size moves, no event registered
- skin icon border: a host's SetScale on an ancestor re-sizes the outline, an unchanged scale costs nothing
- skin icon border: under eui fromSkin is the library's, from the EllesmereUI-derived tokens

### test_skin_stock_default.lua (9)

- skin stock retired: under Ka0s Default a stale stockDefault window is painted the Ka0s look
- skin stock retired: a stale stockDefault paints exactly as the same calls without it
- skin stock retired: every primitive that once read stockDefault ignores it without error
- skin stock retired: a stale stockDefault target's hover and enable hooks run under Ka0s Default
- skin stock retired: opts.stock stays the fade list under Ka0s Default
- skin stock retired: PageButton forwards stock, noBorder and noBg, and a repaint replays them
- skin stock retired: P.unpaint gives a TitleBar's text alignment back
- skin stock retired: under eui the window goes to EllesmereUI; its fallback is painted
- skin stock retired: a refused EllesmereUI (fail closed) is the library's paint

### test_skin_defs.lua (44)

- skin defs: the nine skins register in order with their labels
- skin defs: every skin names only schema tokens, each of its kind
- skin defs: every skin defines every schema token or inherits it from Ka0s Default
- skin defs: geometry tokens equal Ka0s Default in all nine skins
- skin defs: every skin's GameTooltip lines read on the client's dark tooltip
- skin defs: every skin's text reads on its own window
- skin defs: every skin's arrows and check mark wear its own accent
- skin defs: every skin's scroll bar draws a corridor on its window and a knob on the corridor
- skin defs: no flat window frame is thicker than the others
- skin defs: every skin's set drawer label differs from its unset one
- skin defs: every skin's bind-state and danger colors read on its own window
- skin defs: the bind-state tokens inherit Ka0s Default unless a skin overrides for legibility
- skin defs: every skin's split text, icon and signed colors read where they draw
- skin defs: the split tokens inherit Ka0s Default unless a skin overrides for legibility
- skin defs: High Contrast's edges are one pixel, window and popup included
- skin defs: Glass rounds its window and popups only, on the Ka0s Glass nine-slice
- skin defs: WoW Default wears the Blizzard art docs/api/Skin names
- skin defs: WoW Midnight is flat with a 1px gold edge and gradients, no Blizzard art
- skin defs: every flat window, popup, menu and tooltip edge is 1px, in every skin
- skin defs: only WoW Default names Blizzard art
- skin defs: WoW Forever is warm charcoal, black centered titles, tan accent, gold headings
- skin defs: every font, bar texture and border a skin names is shipped or an LSM default
- skin defs: every skin draws one family of its own, for body and titles alike
- skin defs: every skin names a HUD face of its own, its text's family; no skin draws Friz
- skin defs: Ka0s Default's Prototype and its own bar stay its own; a skin naming neither keeps Ubuntu and Blizzard
- skin defs: every skin draws its own bar texture, and WoW Default the client's
- skin defs: every skin sets both sizes, within two points of Ka0s Default's
- skin defs: a hovered row is told apart from a selected one
- skin defs: WoW Default's checkbox art is its only box
- skin defs: in every skin a primary button differs from a normal one
- skin defs: no skin draws a box round a slider's bar
- skin defs: gtip.footer is Ka0s Default's 0.6 gray and every other skin's gtip.muted
- skin defs: the launcher's tooltip tokens keep Ka0s Default's look and read in every other skin
- skin defs: a window's header stands off its content, and the divider rule shows against both
- skin defs: a gradient title band's flat title.bg is its blend
- skin defs: Ka0s Default's header is the owner's dark gold gradient, lighter than its body
- skin defs: a table header wears the skin's color, and its sort arrow another
- skin defs: Ka0s Default states its settings art, and every other skin an edge and a rule
- skin defs: the settings typed-color tokens keep Ka0s Default's yellow and read in every other skin
- skin defs: the CIEDE2000 helper matches Sharma et al.'s published pairs
- skin defs: a title-bar control's hover is clearly another color than its rest in every skin
- skin defs: the hover stays legible on the title band and apart from a link's own hover
- skin defs: the four raised skins hover in their own palette
- skin defs: a shell bump re-registers the eight other skins from the new copy

### test_skin_row_contrast.lua (7)

- skin defs: alternate rows show in every skin
- skin defs: a hovered row still stands off an alternate row
- skin defs: a hovered row shows on its window in every skin
- skin defs: Ka0s Default's selected row stands off its hovered one
- skin defs: a section header's band stands off a row, a stripe and a hover in every skin
- skin defs: a section header's text reads on its band in every skin
- skin defs: a mark goes visibly hot from its rest and from a heading in every skin

### test_skin_hud_tokens.lua (7)

- skin hud tokens: the schema carries them, in the HUD group
- skin hud tokens: Ka0s Default is what the HUD draws today
- skin hud tokens: every other skin states its own, and they read
- skin hud tokens: every skin's HUD shadow sits 1, -1, High Contrast's included
- skin hud tokens: the getters answer the owner's skin and are in the facade
- skin hud tokens: HudShadow tells no shadow from the host's own
- skin hud tokens: an owner token keeps the addon's pixels under Ka0s Default and follows otherwise

### test_skin_hud_members.lua (30)

- skin hud members: BarGloss and HudFont are in the facade
- skin hud members: BarGloss draws one look over the fill's top half, on the fill
- skin hud members: BarGloss builds nothing where the skin sets no gloss
- skin hud members: BarGloss follows a skin change with no host call, and reuses its layer
- skin hud members: a BarGloss repaint moves to the fill the bar wears now
- skin hud members: BarGloss leaves anything but a status bar alone, and keeps the bar's color
- skin hud members: a bar given back hides the gloss
- skin hud members: BarGloss with fromSkin false hides, and a replay keeps it
- skin hud members: BarGloss on a bar with no fill yet builds nothing and hides
- skin hud members: BarGloss leaves a bar alone when the kit's bare stub makes no region
- skin hud members: BarGloss shows under Glass, hides entering EllesmereUI and builds nothing there
- skin hud members: HudFont puts face, size, flags and a skin's shadow on a named font object
- skin hud members: HudFont gives two looks two objects, and a repeat none
- skin hud members: HudFont's false draws no shadow, and clears the last one
- skin hud members: HudFont's nil lets the host's stored shadow stand
- skin hud members: a host's companion off draws its stored shadow under any skin
- skin hud members: HudFont tolerates a client with no CreateFont
- skin hud members: HudFont never hands SetFont what it refuses
- skin hud members: HudFont paints nothing it cannot and records nothing
- skin hud members: HudFont's face follows Ignore fonts as its shadow does
- skin hud members: HudFont with no skin face takes the client's, and reads an empty face as none
- skin hud members: a stored shadow's missing fields default, and a keyed table is none
- skin hud members: HudFont leaves a table with no SetFont alone
- skin hud members: HudFont's face shows on a string given its own SetFont first
- skin hud members: HudFont gives no face of its own to a string that never had one
- skin hud members: S.Text's face shows on a string given its own SetFont first, and goes back
- skin hud members: FollowOnce resets once and records it per profile
- skin hud members: FollowOnce creates only the record's table
- skin hud members: FollowOnce answers false and writes nothing on bad input
- skin hud members: FollowOnce passes opts on, and the colon form works

### test_skin_host_gaps.lua (46)

- skin host gaps: Ka0s Default's bar, icon, glow and cover values stand
- skin host gaps: every other skin answers its own five values
- skin host gaps: a skin's glow is its accent, and its dim sees the screen through it
- skin host gaps: the skins whose palette calls for an edge state a real bar border
- skin host gaps: the eui source answers its own values from EllesmereUI's looks
- skin host gaps: S.Resolve hands back the stored bar border under a skin's None
- skin host gaps: a real bar border style in a skin wins
- skin host gaps: the deferral is the bar's alone
- skin host gaps: S.BarBorder answers style, show and size in one read
- skin host gaps: every skin's bar border style resolves through LibSharedMedia alone
- skin host gaps: S.BarBorder with the sentinel stored
- skin host gaps: HudFont's shadowToken gives a host its shipped shadow under Ka0s Default
- skin host gaps: HudFont's shadowToken follows a skin, a skin's own entry and its false
- skin host gaps: HudFont's shadowToken stands down for the companion and Ignore fonts
- skin host gaps: a name no token carries draws hud.shadow and is logged once
- skin host gaps: S.HudShadow takes the name too, and a non-color token is no shadow
- skin hud count: forty strings of one look spend one font object
- skin hud count: two owners with one look share it, and a new look makes one
- skin hud count: a string moved to another look leaves the first object's look alone
- skin hud count: going back to a look reuses its object
- skin hud count: a repeat call writes an object once
- skin hud count: a face the client refused is tried again on the next call
- skin hud count: a replaced CreateFont starts a fresh table
- skin host gaps: TitleBar's noBg on a frame with no backdrop draws no fill
- skin host gaps: noBg hides a fill an earlier paint made
- skin host gaps: noBg keeps the box's edge on a frame with no backdrop
- skin host gaps: IconBorder on a Texture hangs its edge on a child of the parent
- skin host gaps: IconBorder's child never writes to a secure parent
- skin host gaps: IconBorder on a Texture follows a skin and one holder serves
- skin host gaps: IconBorder follows its Texture's shown state
- skin host gaps: IconBorder leaves a Texture with no parent alone
- skin host gaps: ResetToSkin walks a numeric segment into a list
- skin host gaps: FollowOnce reaches a numeric container, and a string key wins
- skin host gaps: a numeric leaf lands on the list's own entry
- skin host gaps: a numeric leaf with no such entry stays a string key
- skin host gaps: a missing numeric entry is still skipped
- skin host gaps: S.HoverArt tints hover art in list.hoverArt and follows a skin
- skin host gaps: S.HoverArt leaves the client's art where the skin says false
- skin host gaps: S.HoverArt's panel scope and its back
- skin host gaps: S.Mark on an AceGUI widget's texture gives itself back at release
- skin host gaps: a repaint does not stack a second release
- skin host gaps: a second acquire arms again
- skin host gaps: S.Mark's opts.widget covers a texture a level down
- skin host gaps: S.Mark's stock puts the client's art back at release
- skin host gaps: a mark on a plain frame arms no release
- skin host gaps: S.HoverArt on an AceGUI widget's texture gives itself back too

### test_skin_width_parity.lua (18)

- skin width parity: every skin's body, title and HUD sizes are the measured ones
- skin width parity: every skin's text is as wide as Ka0s Default's, never more than 2% wider
- skin width parity: every shipped face has a size for each role, as wide as Ka0s Default's
- skin width parity: a skin's sizes are its faces' rows in the library's table
- skin width parity: Loot History's Date, 02-Nov-2026, fits every skin's body as it fits Ka0s Default's
- skin width parity: WoW Default draws the official static Ubuntu Regular in every role
- skin width parity: High Contrast no longer promises larger type
- skin hud size: HudFontSize is in the vocabulary and the facade
- skin hud size: a stored size scales by the skin's HUD size over Ka0s Default's
- skin hud size: its own face, Ignore fonts and a bad size leave the stored size alone
- skin hud size: the stored value is never rewritten, and the scale follows a live skin change
- skin hud size: an override of a shipped face draws at that face's sizes, HUD and body alike
- skin hud size: a face the library did not measure draws unscaled, whatever the skin
- skin hud size: a skin whose face this locale refuses draws unscaled in the fallback
- skin hud size: a nil owner reads Ka0s Default on a client that refuses its face
- skin hud size: an override's sizes wait for it to resolve, and stay out of its own-face HUD
- skin hud size: BarStyle's fontSize is each skin's own, Ka0s Default's under Ignore fonts
- skin hud size: an EllesmereUI owner reads Ka0s Default's HUD size, unscaled

### test_skin_button_contrast.lua (10)

- skin button contrast: a primary button enabled after a faded disabled paint draws its label opaque (ka0s)
- skin button contrast: a primary button enabled after a faded disabled paint draws its label opaque (obsidian)
- skin button contrast: a primary button enabled after a faded disabled paint draws its label opaque (glass)
- skin button contrast: a plain button's label is opaque again after a faded disabled paint
- skin button contrast: P.color hands a translucent color over as four numbers
- skin button contrast: P.color keeps the three-number call over an opaque target (Ka0s Default's traces)
- skin button contrast: P.color adds the 1 to a SetTextColor over faded text
- skin button contrast: P.color leaves a host's 0.5 vertex alpha alone (the vertex rule is unmeasured)
- skin button contrast: a close button's glyph painted faded is drawn opaque on a hover and after it
- skin button contrast: every skin's enabled button label holds 3:1 on its fill, well clear of disabled

### test_footer_button_hover.lua (46)

- footer button hover: a push button's hovered label is clearly another color than its rest in every skin
- footer button hover: a primary button's hovered fill is clearly another color than its rest in every skin
- footer button hover: a primary's label reads on its hover fill at least as well as at rest, or 4.5:1
- footer button hover: a primary's hover fill is a gradient exactly where its rest fill is one
- footer button hover: the retuned hovers are the link or its own family
- footer button hover: the sim panel's controls hover in the link color, clear of their rest
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (ka0s)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (ka0s)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (ka0s)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (obsidian)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (obsidian)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (obsidian)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (azeroth)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (azeroth)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (azeroth)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (glass)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (glass)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (glass)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (contrast)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (contrast)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (contrast)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (ember)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (ember)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (ember)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (wow)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (wow)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (wow)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (midnight)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (midnight)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (midnight)
- footer button hover: the skin picker's Apply to all lights its label on enter, rest on leave (forever)
- footer button hover: the skin picker's Apply repaints its fill on enter and back on leave, its label kept (forever)
- footer button hover: an AceGUI Button (the icon browser's Choose) lights on enter, rest on leave (forever)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (ka0s)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (obsidian)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (azeroth)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (glass)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (contrast)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (ember)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (wow)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (midnight)
- footer button hover: the sim panel's Start lights in the link color on enter, rest on leave (forever)
- footer button hover: an owner-less sim panel's Start hovers Ka0s Default's link orange
- footer button hover: a disabled primary shows no hover fill under the pointer
- footer button hover: a primary whose fill is remapped hovers only by a remapped hoverBg
- footer button hover: a primary with no backdrop repaints its fill region, the gradient included

### test_skin_primary_disabled.lua (19)

- skin primary disabled: a disabled primary paints the plain button box and the disabled label (ka0s)
- skin primary disabled: enabling restores the primary, disabling takes it back (ka0s)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (obsidian)
- skin primary disabled: enabling restores the primary, disabling takes it back (obsidian)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (azeroth)
- skin primary disabled: enabling restores the primary, disabling takes it back (azeroth)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (glass)
- skin primary disabled: enabling restores the primary, disabling takes it back (glass)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (contrast)
- skin primary disabled: enabling restores the primary, disabling takes it back (contrast)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (ember)
- skin primary disabled: enabling restores the primary, disabling takes it back (ember)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (wow)
- skin primary disabled: enabling restores the primary, disabling takes it back (wow)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (midnight)
- skin primary disabled: enabling restores the primary, disabling takes it back (midnight)
- skin primary disabled: a disabled primary paints the plain button box and the disabled label (forever)
- skin primary disabled: enabling restores the primary, disabling takes it back (forever)
- skin primary disabled: a host's own bg remap still wins while disabled

### test_skin_paint.lua (46)

- skin paint: the three files attach to the shell and fill every vocabulary entry
- skin paint: the extras and controls attach to nothing without SkinPaint's helpers
- skin paint: with no skin registered a primitive paints nothing it has no token for
- skin paint: Shell on Ka0s Default draws Core.SKIN's window from its tokens
- skin paint: Shell paints a skin's window from its tokens
- skin paint: no Shell-painted window draws a line under its title, through every skin switch
- skin paint: a second Shell call makes no new region and paints the same
- skin paint: a skin switch repaints a Shell live, and back to Ka0s Default exactly
- skin paint: a window's edge is one 1px line with no inner rule, as WoW Forever's is
- skin paint: WoW Default's window is the dialog edge on the holder over the tiled art
- skin paint: a window's edge lives on a child frame above the window's children
- skin paint: every skin fades a stock frame's art and draws its own window, Ka0s Default too
- skin paint: two owners on one loaded copy paint and repaint only their own frames
- skin paint: a target painted for a second owner is given back first
- skin paint: a target untracked and painted again reuses its regions and hooks
- skin paint: fills and washes sit under the target's text, edges over it
- skin paint: a bar one level above its window keeps its fill over the window
- skin paint: a fill another fader dimmed comes back at full alpha on the next paint
- skin paint: Panel on Ka0s Default is LootHistory's list panel, call for call
- skin paint: Inset, noBg, noBorder and the nav rail's recolor
- skin paint: FadeRegions fades the stock textures, records their alpha, and spares its own
- skin paint: FadeNineSlice fades the nine pieces under every skin
- skin paint: FadeNineSlice draws a 1 px edge in panel.border under every skin
- skin paint: FadeNineSlice's edge is one physical pixel at any UI scale
- skin paint: FadeNineSlice leaves a frame another primitive edged to that edge, and opts.noBorder
- skin paint: FadeNineSlice's edge falls to divider, then a dim body text, where a skin sets no panel.border
- skin paint: TitleBar on Ka0s Default fills its bar and centers its gold title
- skin paint: TitleBar fills under its text, centers its title, and gives the alignment back
- skin paint: Divider colors a texture in place, as Core's divider is colored
- skin paint: Card on Ka0s Default is LootHistory's KPI card, call for call
- skin paint: Footer draws its band in every skin, Ka0s Default's foot.bg included
- skin paint: Strip and Cover color their textures as TestStrip and the combat cover do
- skin paint: MenuFrame on Ka0s Default is the shared popup menu, call for call
- skin paint: the nav rail takes a skin's edge and keeps its art under Ka0s Default
- skin paint: the suggestion popup takes a skin's edge and keeps its art under Ka0s Default
- skin paint: a popup's and a menu's edge are one 1px line in Azeroth and WoW Midnight
- skin paint: Tooltip colors a library tooltip in every skin, its art kept
- skin paint: Text colors a role, and a skin's font reaches it through the owner's font object
- skin paint: a panel-scoped Text is given back while its owner ignores the panel, live
- skin paint: a Text with no panel scope keeps the skin while the panel is ignored
- skin paint: a panel-scoped Text for an unregistered owner paints Ka0s Default
- skin paint: a panel-scoped Text under Ignore fonts alone keeps the color, not the face
- skin paint: Font and White put the body font and color on a string
- skin paint: the getters answer the owner's skin
- skin paint: a skin's size scales each string from its own, one font object per size
- skin paint: a string reporting no usable size is painted at the token size, never at 0

### test_skin_paint_controls.lua (35)

- skin controls: Button on Ka0s Default is LootHistory's flat button's paint
- skin controls: Button repaints live, primary reads btnPrimary, and the icon is tinted
- skin controls: a stock button is faded and boxed under every skin, Ka0s Default too
- skin controls: Button with keepKeys paints only the label
- skin controls: WhiteButtonLabel and StateButtonLabel
- skin controls: EditBox on Ka0s Default paints the search box's backdrop, call for call
- skin controls: EditBox fades a template's pieces and colors its text and hint in a skin
- skin controls: leaving a skin font puts an EditBox's face back by path, never its anonymous font object
- skin controls: Dropdown on Ka0s Default is Widgets' dropdown, call for call, but its arrow
- skin controls: a WowStyle1DropdownTemplate dropdown is a flat control (#71)
- skin controls: Checkbox draws a box and a mark that follows the check
- skin controls: WoW Default's checkbox is the client's art; Ka0s Default draws a square box
- skin controls: a disabled Button's label reads text.disabled, and comes back when enabled
- skin controls: ScrollBar's knob takes the bar's on / off state, and the console's own bar is filled
- skin controls: one flat knob over the bar's faded thumb art, following the thumb, in every skin
- skin controls: Slider is painted under every skin, Ka0s Default's thin bar included
- skin controls: Tab paints its state, SetTabSelection moves it, and a repaint keeps it
- skin controls: WoW Default's tabs are the client's tab art; a stock tab is faded under every skin
- skin controls: Tab draws the skin's edge, Ka0s Default none and a tab art its own
- skin controls: a Tab with a named fill wears its edge around that fill, not the button
- skin controls: Tab's glow textures take tab.glow, and P.unpaint gives the stock gradient back
- skin controls: CloseButton on Ka0s Default is Core's close button, call for call
- skin controls: a stock close button gets a glyph under every skin, Ka0s Default too
- skin controls: an unpainted CloseButton's icon gets its own tint back
- skin controls: an unpainted CloseButton's glyph gets its own text color back
- skin controls: an own CloseButton handed back hovers in Core's colors again
- skin controls: PageButton, SquareIcon, IconBorder, SortHeaderBar and ApplyBarFill
- skin controls: NavItem on Ka0s Default is OptionsNav's entry paint
- skin controls: Drawer on Ka0s Default is OptionsDrawer's header paint
- skin controls: ListRow washes live under the row and follow the latest state
- skin controls: every primitive's second call makes no new frame, region or hook
- skin controls: every primitive's repaint reuses its regions and paints the new skin
- skin controls: a dark label is shadowless, a light one keeps its shadow
- skin controls: an EditBox hint and a sort header's texts take the skin's face
- skin controls: a slider's track is a thin bar centered in it

### test_skin_eui.lua (33)

- skin eui: SkinEUI attaches to the shell and makes no frame until an owner registers
- skin eui: without SkinEUI the engine keeps eui a stored choice on the owner's Ka0s skin
- skin eui: GetEUIStatus lists the four conditions and holds only when all do
- skin eui: gate with no EllesmereUI at all
- skin eui: gate with the Blizzard Skin child missing
- skin eui: gate with the master switch off
- skin eui: gate with the owner's entry off
- skin eui: gate with another addon's entry off
- skin eui: gate with the owner's entry nil
- skin eui: an owner registered before the EllesmereUI global exists is retried
- skin eui: PLAYER_LOGIN retries too, then lets go of both events
- skin eui: dispatch at login and registration after login both hand the facade
- skin eui: a newer minor loaded after registration still receives the facade
- skin eui: switching ka0s to eui hides the Ka0s paint and hands the frames to EllesmereUI
- skin eui: a facade arriving after the owner chose eui paints the frames then (late arrival)
- skin eui: the owner falls back to its Ka0s skin while the gate is closed
- skin eui: leaving eui after EllesmereUI painted asks for one reload and repaints nothing
- skin eui: leaving an eui EllesmereUI never painted repaints live, with no reload
- skin eui: a gate that closes after the paint asks for a reload and never falls back live
- skin eui: moving between Ka0s skins while on a painted eui with a closed gate asks for the reload
- skin eui: a facade missing a primitive is refused before any paint, latched and logged once
- skin eui: a misshapen facade closes the gate when it arrives, before the owner picks eui
- skin eui: a facade lacking only the optional SetTabSelection is accepted
- skin eui: a primitive that raises stops EllesmereUI painting the owner, once
- skin eui: Ka0s-only option keys are stripped before EllesmereUI sees a call
- skin eui: a Checkbox hands EllesmereUI borderInset and hover, and strips the rest
- skin eui: a Checkbox option of the wrong type never reaches EllesmereUI
- skin eui: an eui-owned AceGUI CheckBox makes zero calls to EllesmereUI
- skin eui: another owner's frames and tokens never see EllesmereUI
- skin eui: every token a Ka0s skin follows from a driven token follows it here too
- skin eui: EllesmereUI's live looks change repaints the Ka0s extras
- skin eui: EllesmereUIDB is read in LibKa0s/SkinEUI.lua and no other payload file
- skin eui: a Font call naming a role takes the library's technique; a bare Font is still EllesmereUI's

### test_skin_ace.lua (28)

- skin ace: an owned page's CheckBox is painted from the owner's skin through O.AceGUI
- skin ace: Ka0s Default paints AceGUI rows like every skin
- skin ace: an owner that ignores its settings panel gets stock rows until it stops
- skin ace: an unregistered owner's instance holds AceGUI itself
- skin ace: the proxy is AceGUI for everything but Create
- skin ace: an owner that registers after lib:New is proxied at CreateOptionsPanel
- skin ace: a released CheckBox is stock for the next acquirer outside Ka0s
- skin ace: another owner acquiring the pooled object wears its own skin, not the first's
- skin ace: every painted type is painted while owned and stock on its next acquisition
- skin ace: a SimpleGroup has no painter and is never wrapped
- skin ace: SetDisabled and SetValue keep the skin's colors and mark
- skin ace: the Slider's edit box keeps the skin's edge through AceGUI's hover recolor
- skin ace: a Label keeps the skin's font through its host's SetFontObject, and gives the host's back
- skin ace: a Heading wears the title role, and its text the heading color
- skin ace: O.Section keeps the title face over its large font, and gives the large font back
- skin ace: O.TextRow and a note keep the body face over the font they name
- skin ace: O.LabelFont is the same seam for a heading a host built, and a second call moves the stock
- skin ace: under the Scope a section stays on the client's large font
- skin ace: a font name the client lacks, and a widget with no label, cost nothing
- skin ace: a raising restore still returns the widget to the pool, logged once
- skin ace: a host OnRelease and the skin's restore both run, and a re-acquire is stock
- skin ace: a widget whose wrapper a host replaced is put back when it is acquired again
- skin ace: the dropdown's pull-out wears the owner's skin while open and is stock on close
- skin ace: Ka0s Default to Obsidian with a page open repaints its rows after the deferred re-render
- skin ace: an eui owner's rows are painted from EllesmereUI's colors with zero EllesmereUI calls
- skin ace: a widget another skinning addon skinned is left to it
- skin ace: PaintAceTree paints a host container's widgets
- skin ace: Skin:OnRelease chains once and answers its function

### test_skin_ace_tree.lua (14)

- skin ace tree: a host widget type has no painter until it is aliased
- skin ace tree: an aliased host type is painted by its base type's painter
- skin ace tree: an aliased widget keeps the skin through its base type's durability hooks
- skin ace tree: a released aliased widget is stock for the next acquirer, pull-out included
- skin ace tree: AliasAceType refuses a bad alias, logs it once and changes nothing
- skin ace tree: a second alias to another base is refused; the same alias again is fine
- skin ace tree: a TreeGroup's panes, rows, selection and scroll bar wear the owner's skin
- skin ace tree: Ka0s Default draws the TreeGroup's stock colors exactly
- skin ace tree: RefreshTree, a later row and the pointer keep the skin
- skin ace tree: a released TreeGroup is stock for the next acquirer, a re-leveled row included
- skin ace tree: a row hook that rides the pooled TreeGroup elsewhere is inert
- skin ace tree: another owner's TreeGroup wears its own skin
- skin ace tree: PaintAceTree paints a host's TreeGroup and the widgets in it
- skin ace tree: an eui owner's TreeGroup and aliased rows never reach EllesmereUI

### test_widgets.lua (58)

- Widgets.Dropdown draws the host's chevron when it is given one
- Widgets.Dropdown falls to Blizzard's arrow with no host art
- Widgets.Dropdown builds its tick markup from the host's check art
- Two dropdowns can carry different art without either winning
- Browser menu: Populate shows one row per option and sizes the menu to them
- Browser menu: a freak label is capped at 320px
- Browser menu: the menu is never narrower than 90px, nor than its own dropdown
- Browser menu: rows are POOLED — a shorter dropdown hides the spares, never rebuilds
- Browser menu: multi-select ticks 'all' exactly when nothing is selected
- Browser menu: single-select marks the active value and never draws a tick
- Browser menu: selected rows go gold, the rest keep the value's own color
- Browser menu: a glyphed row shows its glyph and indents its text past it
- Browser menu: clicking a multi-select row toggles it and leaves the menu open
- Browser menu: clicking a single-select row sets the value and closes the menu
- A glyphed row is painted in the host's face on every pass
- A host that names no face gets no glyph column
- A row built with no face at all paints without raising
- A glyphless row paints without raising even when the host DID name a face
- A second dropdown repaints the pooled rows in ITS face, not the first one's
- A second dropdown ticks the pooled rows with ITS art, not the first one's
- Widgets.CloseMenu hides an open menu
- Widgets.CloseMenu is a no-op when the menu is already hidden
- Widgets.CloseMenu is a no-op when no dropdown has ever opened the menu
- The menu built on the first dropdown open is FULLSCREEN_DIALOG and clamped to the screen
- Widgets.CloseMenu leaves the unregistering to the menu's own OnHide
- A preset row lights up when its own predicate says so
- A preset row stays dark when its predicate says the selection is something else
- isActive is asked INSTEAD of the selection set, not alongside it
- A preset predicate works on a single-select dropdown too
- Clicking a preset row REPLACES the selection instead of toggling into it
- A dropdown with no presets toggles exactly as it did at minor 3
- A preset may override the 'all' sentinel itself
- The collapsed label takes an active preset's own label
- A selected value with no option row still counts in the summary
- A single selection with no option row reads as its raw value
- An empty selection still reads as the 'all' sentinel's own label
- One selection that IS in the option list reads as that row's label
- A preset row survives a REAL row build
- The menu builds no click-catcher at all
- An open menu listens for a mouse press anywhere
- A RIGHT-click outside closes the menu
- A LEFT-click outside closes the menu
- Any other mouse button closes it too
- A press ON the menu does not close it
- A press on the dropdown that dropped it does not close it
- A press on a DIFFERENT dropdown still closes the menu
- An event that is not GLOBAL_MOUSE_DOWN is ignored
- widgets: CopyWindow answers nil with no client
- widgets: CopyWindow requires an addon name
- widgets: CopyWindow fills in the collection's defaults
- widgets: CopyWindow honors an overridden descriptor
- widgets: the frame is built once and reused
- widgets: Show puts the text in the box and leaves it shown
- widgets: Show sets the text BEFORE it highlights
- widgets: the frame registers for Esc under its global name
- widgets: anchorTo is consulted on EVERY show
- widgets: CopyWindow names the scroll frame when asked (minor 7)
- widgets: CopyWindow leaves the scroll frame anonymous when not asked

### test_widgets_menu.lua (23)

- menu: ContextMenu opens the shared menu on rows a host passes
- menu: ContextMenu refuses no anchor and no rows
- menu: a ContextMenu row's onClick runs after the menu has hidden
- menu: a second ContextMenu on one anchor closes, as a dropdown's second click does
- menu: opts.cursor opens at the pointer, and moves rather than closes
- menu: a title row is gold, takes no click and shows no highlight
- menu: a disabled row is gray and takes no click, a predicate read each open
- menu: a divider row is short, drawn as a rule, and the height counts it
- menu: a pooled row leaves its divider and its title behind
- menu: a row's tooltip shows on enter and leaves with the row or the menu
- menu: a tooltip function is the host's renderer
- menu: a disabled row keeps its tooltip, which says why
- menu: keepOpen holds the menu through the callback and repaints the row
- menu: a keepOpen row leaves a menu its callback opened alone
- menu: a keepOpen row leaves a cursor menu on its own anchor alone
- menu: a keepOpen row whose callback closed the menu does not repaint it
- menu: every row takes the mouse, so a press on a title stops at the menu
- menu: a title row first does not name a multi dropdown's All
- menu: a multi dropdown with no all row reads its first real row, as it always did
- menu: a multi dropdown with no options says All
- menu: a dropdown takes the row options too, and onSelect its row
- menu: the dropdown's own label is one line
- menu: an owned menu reads its title, disabled and rule colors from the skin

### test_widgets_menu_selected.lua (9)

- menu selected: every shipped skin's selected row is the gold, standing off its plain row
- menu selected: the skins whose text is too near the gold are the pinned list
- menu selected: WoW Forever paints the gold, not its tan accent, and a title keeps the accent
- menu selected: the selected color replaces a row's value color (class, quality)
- menu selected: a preset row (isActive, Character: Current) paints selected the same way
- menu selected: a multi-select dropdown's selected rows follow the same rule
- menu selected: the rule's ΔE00 is the shared fixture's, and it answers the gold or textSel
- menu selected: a ticked W.ContextMenu row (radio, selected) paints selected, not a tick beside plain text
- menu selected: W.SelectedColor(owner) answers the color the shared menu paints, for a host's own menu

### test_widgets_submenu.lua (18)

- submenu: a click on a submenu row opens its rows beside the row, and the parent stays
- submenu: hovering a submenu row opens it, and hovering it again does not repaint
- submenu: a child that would leave the screen's right edge opens to the row's left, clamped
- submenu: opening a sibling submenu closes every deeper level
- submenu: hovering a plain row closes the levels below its own
- submenu: a disabled submenu row opens nothing
- submenu: a press on none of the levels closes them all, a press on any of them closes none
- submenu: CloseMenu closes every level
- submenu: the root menu's OnHide closes every level
- submenu: a new menu opened while a cascade is up closes the old levels
- submenu: a plain pick in a child closes every level before its callback
- submenu: a keepOpen pick in a child repaints the child and every ancestor
- submenu: a keepOpen pick whose callback closed the menu repaints no level
- submenu: radio and selected rows draw a tick column, a predicate read on every paint
- submenu: a submenu row carries an arrow and its label stops short of it
- submenu: a pooled row leaves its arrow, its tick and its hover behind
- submenu: a dropdown's rows ignore submenu, radio and selected
- submenu: a child wears the opener's skin

### test_widgets_menu_follow.lua (5)

- menu follow: a skinned menu's submenu arrow wears the opener's icon.arrow, desaturated (97.4)
- menu follow: an owner-less open gives the pooled arrow its gray back (97.4)
- menu follow: a secret label is not measured, and the host's width is the floor (U-21)
- menu follow: a plain label still grows the menu past the host's width floor (U-21)
- menu follow: a measured width that answers a secret is not read (U-21)

### test_widgets_reorderlist.lua (24)

- widgets: ReorderList reports where a drag landed
- widgets: ReorderList says nothing for a drag that lands where it started
- widgets: ReorderList clamps a flat list to its own ends
- widgets: ReorderList keeps a drag inside its group when a boundary is set
- widgets: a boundary of 0 or the row count is one flat list
- widgets: a poll that never reports the button held cannot kill the drag
- widgets: every start path begins one drag and every end path completes it once
- widgets: ReorderList carries a copy of the row under the cursor
- widgets: the insertion line is ANCHORED to the target row
- widgets: a clamped drag still shows the line, stopped at the divide
- widgets: Cancel stops a drag in flight and puts the chrome away
- widgets: Cancel takes every handle OFF the host's frame
- widgets: a released handle is reused rather than a second one built
- widgets: a row may be registered with no handle at all
- widgets: a reused handle drives the LIVE controller, not the one it was built for
- widgets: the handle takes the hover color and drops it again
- widgets: a host may override both handle colors
- widgets: only the handle starts a drag
- widgets: every registered row gets a fill and four edges
- widgets: a dimmed row gets the muted variant, and a pooled box does not carry it over
- widgets: Cancel takes every box OFF the host's frame and back to the pool
- widgets: rowBox = false draws no box at all
- widgets: the handle owns the collection's 30px gutter unless the host says otherwise
- widgets: a box frame that cannot make textures is skipped rather than raising

### test_widgets_draghandle.lua (49)

- draghandle: it builds a named strip of the published height, hidden, with a label and a mark
- draghandle: with no parent, and in a process with no CreateFrame, it answers nil
- draghandle: a frame that cannot make textures is drawn without them rather than raising
- draghandle: the mark's ART is 8px -- the chevron's INK rather than the chevron's BOX
- draghandle: the mark is dimmed to the chevron's own tint, and lights in the header's gold
- draghandle: the '?' lights under the cursor on every strip, a click behind it or not
- draghandle: the mark's FRAME is the full strip height and wider than its art
- draghandle: the mark is anchored inside the strip's right end at the published inset
- draghandle: the label is drawn in the same face it is measured in, and one field sets both
- draghandle: the label is bounded by the reserve on both sides, and never wraps
- draghandle: a label far longer than the strip cannot reach the mark
- draghandle: it wears the host's help art, and falls to Blizzard's without any
- draghandle: Measure is the label plus the reserve each side of it keeps clear, twice
- draghandle: the reserve is its own terms, so the clearance beside the label can be changed alone
- draghandle: ApplyWidth floors the natural width at the host's minimum and returns it
- draghandle: SetLabel re-texts and re-measures, and touches no geometry of its own
- draghandle: a measurer the client cannot build is a width of 0, not a raise
- draghandle: the label's width is ceiled and Measure adds FIT_SLACK's 2 px
- draghandle: the label is measured unbounded where the client answers it
- draghandle: an owner-less strip is never re-sized by the widget after the host's fit
- draghandle: the host's numeric guard is what reads every measurement
- draghandle: dragging the strip moves the host's frame and reports both ends
- draghandle: canDrag refuses, and a refused drag stops nothing either
- draghandle: the strip's drag scripts reach the help mark, so the '?' is not a dead zone
- draghandle: a host that passes no right-click leaves both frames unregistered
- draghandle: a host that passes one gets it on the strip and on the mark
- draghandle: no tooltip descriptor means no tooltip at all
- draghandle: the three bands are a gold title, white body lines, then a spacer and gray footer
- draghandle: with no surviving footer line there is no spacer either
- draghandle: the mark shows the same tooltip the strip does
- draghandle: a body line that answers nil is dropped, not drawn empty
- draghandle: a footer line is re-evaluated on EVERY hover, not captured at build time
- draghandle: every tooltip is owned by UIParent at ANCHOR_NONE, whatever owner the host names
- draghandle: a second descriptor gives the mark its own tooltip lines
- draghandle: a descriptor's own owner is retired on the mark as on the strip
- draghandle: a line may carry its own color, so a gold line in a white band stays gold
- draghandle: the strip is a plain Button with a fill, never a BackdropTemplate
- draghandle: a host with its own edge painter gets its own pixels
- draghandle: DragHandle is at minor 3 or later, the close mark's minor
- draghandle: a spec with no onClose and no gear is minor 2's width, number for number
- draghandle: onClose builds an X the same frame and art size as the '?', in the corner
- draghandle: with no closeIcon the X falls to Blizzard's stop button
- draghandle: the X widens the reserve on BOTH sides, so the label stays centered
- draghandle: a left click on the X calls onClose once, and a right click does not
- draghandle: an X on a host with no right-click registers the left click alone
- draghandle: the X takes the strip's drag scripts, so a drag that starts on it moves the frame
- draghandle: the X lights the close red under the cursor and shows closeTooltip
- draghandle: an X with no closeTooltip shows the strip's
- draghandle: a '?' on a strip whose X could not be built sits where the X would

### test_widgets_draghandle_place.lua (5)

- draghandle: without tooltipPlace the calls are own by UIParent, draw, one Show, whatever the owner field
- draghandle: tooltipPlace is accepted and never called, so the hover is the hook-less one
- draghandle: a retired hook of any shape or answer changes nothing and raises nothing
- draghandle: a descriptor's own place is retired with the spec's
- draghandle: WidgetsDragHandleTip is at minor 2 or later, the placement hook's retirement

### test_widgets_draghandle_layers.lua (12)

- DragHandle minor 5: MODULES and the file minor say 5
- DragHandle level: no spec.level keeps minor 4 -- handle at parent + 1, marks at handle + 1
- DragHandle level: level = 50 on a parent at 7 -- handle 57, marks 58, written before the marks exist
- DragHandle ApplyLevel: a parent re-leveled to 20 puts the handle at 70 and the marks at 71
- DragHandle ApplyLevel: the settings mark is re-leveled with the other two (LibKa0s#96)
- DragHandle ApplyLevel: a mark the client did not build leaves the other one reached
- DragHandle ApplyLevel: without spec.level it answers false and writes nothing
- DragHandle level: a secret or non-number parent level reads as 0
- DragHandle level: the host's numeric guard reads the parent's level
- DragHandle ignoreParentAlpha: true sets it, absent leaves it false
- DragHandle ignoreParentAlpha: a frame without SetIgnoreParentAlpha does not error
- DragHandle level: onClose plus level builds both marks at handle + 1

### test_widgets_draghandle_fit.lua (10)

- DragHandle minor 10: MODULES and the file minor say 10 or later
- DragHandle scale: the measuring host sits at the strip's scale over UIParent's
- DragHandle scale: an unreadable scale measures at UIParent's, not at the last strip's
- DragHandle scale: a measurer with no host, the test seam's shape, still measures
- DragHandle measure: the text is cleared first, so a same-string measure is a new one
- DragHandle show: a fit made in a face that had not loaded is corrected on show
- DragHandle show: the fit keeps the host's floor
- DragHandle show: a strip the host never fitted, or sized itself, is not sized
- DragHandle show: an onRefit host sizes its own strip
- DragHandle show: nothing is sized in combat

### test_widgets_draghandle_marks.lua (7)

- draghandle marks: the order is [?][settings][close], the X in the corner
- draghandle marks: a strip without an X puts the gear in the corner and the '?' against it
- draghandle marks: the arts sit 6px of air apart, and the corner art 9px from the edge
- draghandle marks: each mark beyond the '?' widens the reserve by its frame, on both sides
- draghandle marks: an owner-less strip's marks rest and light in a window header's colors
- draghandle marks: the settings mark is built unless the host passes settings = false
- draghandle marks: a strip with no onClose shows no X, never a mark that does nothing

### test_widgets_draghandle_rightclick.lua (9)

- draghandle right-click: a strip whose gear is onSettings opens it on a right-click
- draghandle right-click: a function `settings` is what the right-click runs
- draghandle right-click: with no opener of its own the right-click reaches the owner's
- draghandle right-click: every mark passes the right-click to the gear's action
- draghandle right-click: a left click on the strip is still the drag's
- draghandle right-click: an opener that raises is reported, never thrown at the click
- draghandle right-click: a host's own onRightClick is called instead of the gear's
- draghandle right-click: a strip with settings = false and no onRightClick registers nothing
- draghandle right-click: the minor and its module row moved

### test_widgets_draghandle_anchor.lua (59)

- anchor: WidgetsDragPlace is at minor 3, WidgetsDragHandle 19, Widgets 35
- anchor: AnchorSide puts the anchor under a display growing up and on top of every other
- anchor: a compound direction decides by its vertical part
- anchor: an explicit side wins, and a getter growth is read
- anchor: Place sits on the side the display grows away from, GAP clear, centered
- anchor: the growth is read again on every placement
- anchor: the look is today's: 18px tall, the label the host's name, unchanged
- anchor: the width is the extent's where it is wider than the label
- anchor: the width is the label's where the extent is narrower (max rule)
- anchor: an extent whose width does not read gives the natural width
- anchor: a secret extent width is asked about before anything inspects it (secret anchor)
- anchor: a secret top edge where the stack would clip means no flip, and no raise
- anchor: an extent getter names the frame measured
- anchor: a frame extent re-places on its size change, without a width re-fit in combat
- anchor: place.width floors the width where the extent is narrower
- anchor: place.width never makes the handle narrower than its label (max rule)
- anchor: place.width replaces the extent read, which is never called
- anchor: place.width as a getter is read on every placement
- anchor: a place.width getter that raises falls back to the extent
- anchor: a secret place.width is asked about before anything inspects it
- anchor: a negative or non-finite place.width is ignored
- anchor: on a secret anchor the docked strip takes the width the handle was given
- anchor: on a secret anchor a handle that overhangs gives the strip its own width
- anchor: a strip whose handle was never fitted takes place.width, never zero
- anchor: a host's own SetWidth after a fit drops the remembered width
- anchor: in combat a placement keeps the last applied width for the strip
- anchor: without place.width plain geometry is unchanged
- anchor: the strip stacks beyond the handle on the same side, as wide as it
- anchor: with the handle hidden (locked) the strip takes the handle's slot
- anchor: the strip never covers the display
- anchor: the handle and the strip flip together off the top of the screen
- anchor: the handle and the strip flip together off the bottom of the screen
- anchor: the flip counts what shows: the handle alone fits where handle and strip do not
- anchor: a screen edge that does not read means no flip
- anchor: the strip takes the handle's strata band and the display's chrome level
- anchor: one openSettings drives the gear, the handle's right-click and the strip's
- anchor: openSettings wins over onRightClick, onSettings and a settings function
- anchor: the strip takes the mouse only while the handle shows (unlocked)
- anchor: a raising openSettings is reported, not raised
- anchor: an anchor strip wires no test-mode menu of its own
- anchor: the X is optional on a HUD anchor (ruling Q5)
- anchor: DropRecord keeps the grow origin as the saved point
- anchor: DropRecord clamps only to the screen
- anchor: a drag stop records the drop, re-anchors the frame to it and tells onDrop first
- anchor: a frame at another scale is anchored in its own units
- anchor: without onDrop a drag stop records nothing and leaves the frame to the host
- anchor: a drop beside another frame stays where it was released without snap
- anchor: SnapNearest picks the nearest side within the radius, overlapping on the other axis
- anchor: SnapNearest breaks ties by target order, honors exclude and ignores bad rects
- anchor: SnapRect moves a rect flush to the hit side, keeping the other axis
- anchor: snap measures on the extent, never on the wider anchor
- anchor: a snap drag highlights the target and the drop lands flush, hit passed on
- anchor: snap without onDrop is never read
- anchor: a DragHandle without spec.place is unchanged: no Place, nothing anchored at build
- anchor: an anchor strip on a handle without a place spec sits directly above it
- anchor: hiding the inner of two docked strips closes the stack up
- anchor: a strip's hide refreshes the flip the stack decides
- anchor: without a place spec the strip's mouse follows the handle's show and hide
- anchor: a strip re-docked to another handle no longer follows the first

### test_widgets_linechart_math.lua (21)

- chart math: the file attaches to the Widgets shell and records its minor
- chart math: NiceTicks picks a 1-2-2.5-5 step and covers the data
- chart math: NiceTicks widens a flat or empty range instead of dividing by zero
- chart math: NiceTicks with integer=true never steps below 1
- chart math: NiceTicks handles a range that crosses zero
- chart math: Downsample keeps at most one point per 2px and both endpoints
- chart math: Downsample hands a series that already fits back untouched
- chart math: Downsample keeps a one-point spike
- chart math: Budget never answers fewer than three points
- chart math: Budget takes a per-chart spacing and falls to the default for a bad one
- chart math: a larger spacing draws fewer points yet keeps the series' global min and max
- chart math: TimeTicks lands day steps on local midnight
- chart math: TimeTicks uses hour steps inside one day
- chart math: TimeTicks answers nothing for an empty span
- chart math: NearestIndex snaps to the closest x and clamps at the ends
- chart math: Dashes cuts a segment into dash-gap pieces along its length
- chart math: ClipSegment answers a segment inside the rectangle unchanged
- chart math: ClipSegment answers nil for a segment wholly outside
- chart math: ClipSegment cuts a segment at each edge it crosses, keeping its direction
- chart math: ClipSegment handles vertical and horizontal segments on either side
- chart math: ClipSegment keeps a degenerate point inside and drops one outside

### test_widgets_linechart.lua (22)

- line chart: Render draws the axis, one grid rule per y tick and one line per segment
- line chart: a second Render of the same data creates no new Line objects
- line chart: a smaller render hides the leftovers instead of leaving them drawn
- line chart: the plot never gets more than one point per 2px
- line chart: opts.pxPerPoint sets the point budget per chart; the default is unchanged
- line chart: a series maps its first point onto the plot's bottom-left corner
- line chart: a dashed range draws dashes, an undashed series one line per segment
- line chart: a marker inside the domain draws a dashed rule; outside it draws nothing
- line chart: HoverAtPixel snaps to the nearest x and calls onHover once per change
- line chart: OnLeave clears the hover the way ClearHover does
- line chart: Clear hides every line
- line chart: Render before SetData or at zero size draws nothing and does not raise
- line chart: HoverAtPixel with no scale or no hoverXs answers nil and tells the host nothing
- line chart: a one-point series still draws a visible mark
- line chart: a dashed range through a far off-plot point makes a bounded number of Lines
- line chart: a solid series through a far off-plot point is clipped to the plot rectangle
- line chart: a segment wholly outside the plot draws nothing, and so does a one-point series there
- line chart: a render under a resting cursor re-fires onHover and moves the crosshair to the new scale
- line chart: a render that leaves no scale hides the crosshair, and a later clear still tells the host
- line chart: a series with fill draws columns under its line; without it, none
- line chart: the fill's alpha is published
- line chart: a second Render of a filled series creates no new Lines

### test_widgets_autocomplete.lua (37)

- autocomplete: answers nil without a provider or without a box it can hook
- autocomplete: publishes its chrome, with the 0.15 s debounce floor and 8 rows by default
- autocomplete: typing asks the provider only after the debounce, once for a burst
- autocomplete: an opts.debounce under the floor is raised to it
- autocomplete: empty or blank text closes without asking the provider
- autocomplete: opts.minChars holds the list back until the trimmed text is that long
- autocomplete: an empty or nil provider answer hides the list and never raises
- autocomplete: at most maxRows rows, 8 by default
- autocomplete: Refresh asks the provider at once for the box's text
- autocomplete: the list hangs from the box's bottom corners, the box's width, in its own strata
- autocomplete: the list built on first show is at its strata and clamped to the screen
- autocomplete: the list wears the box's own border and background
- autocomplete: a box with no backdrop colors gets the house flat skin
- autocomplete: each row takes its item's color, in either shape, and plain text without one
- autocomplete: rows are pooled, and a shorter list hides the leftovers
- autocomplete: Down and Up move the selection, Up from the first row goes back to the text
- autocomplete: Enter picks the selected row, closes, and hands the host the item as provided
- autocomplete: Enter still picks when the host's own Enter clears focus first
- autocomplete: Enter with nothing selected closes and picks nothing
- autocomplete: Tab picks the selected row, or the first
- autocomplete: Esc closes and keeps the typed text
- autocomplete: a new keystroke drops the selection at once
- autocomplete: a click on a row picks it and closes
- autocomplete: focus lost elsewhere closes on the next frame
- autocomplete: focus lost to a press on the list keeps it, gives the box the keys back, and the row's click picks
- autocomplete: focus regained before the next frame keeps the list
- autocomplete: a debounce still waiting when focus goes shows nothing
- autocomplete: focus gained with text in the box offers the list again
- autocomplete: the host's own SetText closes the list, and the box hiding closes it
- autocomplete: Close hides the list and drops a waiting update
- autocomplete: SetEnabled(false) closes and ignores typing until enabled again
- autocomplete: Release leaves the hooks inert, and a second Autocomplete on the box replaces the first
- autocomplete: calling it again after a host SetScript dropped the hooks brings the list back
- autocomplete: calling it twice without a SetScript dispatches each script once
- autocomplete: a fractional maxRows is floored, and the list is exactly that many rows tall
- autocomplete: a maxRows that floors below 1 falls back to MAX_ROWS
- autocomplete: the backdrop is set once, and its colors follow a restyled box on every show

### test_widgets_searchbox.lua (16)

- SearchBox: wears the dropdown's skin, fill, line and height 20
- SearchBox: the dropdown's look is unchanged after the SKIN hoist
- SearchBox: small highlight face, no auto focus
- SearchBox: a number width is set, a nil width sets none
- SearchBox: the hint shows when empty, hides on text, shows again on clear
- SearchBox: a nil GetText counts as empty
- SearchBox: no hint opt gives an empty hint, still a FontString
- SearchBox: Escape and Enter clear focus
- SearchBox: focus gained paints the gold line, focus lost the gray one
- SearchBox: onChange gets (text, box) exactly once per change
- SearchBox: an icon path draws an 11x11 mark at LEFT+5 and insets the text 21
- SearchBox: no icon keeps box.icon nil and the text inset 6
- SearchBox: a numeric fileID is an icon too
- SearchBox: host hooks on OnTextChanged and OnEditFocusGained survive and run
- SearchBox: W.Autocomplete composes on it, and the hint still toggles
- SearchBox: the host rewrites the hint through box.hint:SetText

### test_widgets_searchbox_clear.lua (11)

- SearchBox clear: built hidden, shown while the box holds text, hidden again when empty
- SearchBox clear: sits inside the right edge, and the text inset grows only while it shows
- SearchBox clear: a host's SetText shows and hides it too
- SearchBox clear: a click empties the box, runs onChange once with "", and gives it the keys
- SearchBox clear: where SetText fires OnTextChanged (the client), onChange still runs once
- SearchBox clear: a host hook on OnTextChanged hears the clear
- SearchBox clear: its tooltip says Clear, and opts.clearTip says something else
- SearchBox clear: absent on a settings box (panel = true) and with clear = false
- SearchBox clear: an owner-less box draws an ASCII x in the magnifier's gray
- SearchBox clear: an owned box draws the close art in icon.tint, icon.hot under the pointer, and follows the skin
- SearchBox clear: an unregistered owner draws what no owner draws

### test_widgets_searchbox_debounce.lua (16)

- SearchBox debounce: typing waits SEARCH_BOX.DEBOUNCE, then runs onChange once with the text then
- SearchBox debounce: the hint and the clear mark follow each keystroke at once
- SearchBox debounce: Enter runs the pending change at once, before the box lets go of the keys
- SearchBox debounce: letting go of the keys (Escape, a click away, a close) applies the pending change then
- SearchBox debounce: the clear mark fires "" at once and drops the typed change
- SearchBox debounce: a host's SetText (userInput false) fires at once and drops a pending change
- SearchBox debounce: opts.debounce = 0 runs onChange on every keystroke, no timer armed
- SearchBox debounce: a number sets the delay; a negative or non-number one reads as its rule
- SearchBox debounce: W.SearchFlush runs a pending change now and answers whether one ran
- SearchBox debounce: a client with no C_Timer runs onChange at once
- SearchBox debounce: clear = true keeps the mark on a panel-scoped box
- SearchBox debounce: the Autocomplete under the box asks its provider once a burst
- SearchBox re-fire: the insets move only when the clear mark appears or disappears
- SearchBox re-fire: a re-fire on the next frame never loops, and the typed change still runs once
- SearchBox re-fire: a re-fire inside SetTextInsets never recurses, nor runs the typed change early
- SearchBox re-fire: a host's SetText of the text onChange last had is inert; other text runs at once

### test_widgets_savebox.lua (39)

- save box: the four states, each heard once
- save box: a bound stored text is saved, and none is empty
- save box: a click on the button stores, and the text is trimmed
- save box: letting go of the keys, hiding and repainting store nothing and keep the text
- save box: a repaint never strips the space being typed
- save box: another key never shows or stores the old key's draft, and brings its own back
- save box: a draft with no key, and one typed for a key, never cross to an unkeyed box
- save box: two boxes on one drafts table share a key's unsaved text
- save box: the stored value moving under a draft leaves the draft; meeting it saves it
- save box: a refused save stays, unsaved, with the keys
- save box: a save that raises stays unsaved, and the error is not swallowed
- save box: Escape puts the stored text back and lets go; Revert keeps the keys
- save box: emptying a stored text is a change, and saves as empty
- save box: Enter with nothing to save stores nothing and lets go
- save box: typing in the green seconds is unsaved at once, and the old timer changes nothing
- save box: typed away and back in the green seconds is saved, not green again
- save box: the client's re-fire of the same text changes no state and sets no insets
- save box: an add box is lit while it holds text, empties when stored, then is empty
- save box: a host that repaints and tidies the text while it stores is shown what is stored
- save box: a host that moves the box on while it stores leaves the next key alone
- save box: a stored text longer than the box's letters is not a change
- save box: a secret text is never compared or stored, and a secret stored text reads as none
- save box: a client with no timer goes straight to saved
- save box: the calls answer nothing for a frame that is no save box
- save box: text whose OnTextChanged has not come yet is not lost to a repaint or another key
- save box: a late re-fire of old text never overwrites a newer draft another box holds
- save box: a repaint in place writes nothing over a draft the box had to cut
- save box: a cut stored text gives way to a draft typed in another box
- save box: a box painted while the host stores a tidied text never shows the draft again
- save box: a host that paints the old text back while it saves refused it, unless it answers true
- save box: an add box a host repaints while it adds still empties
- save box: text typed for one unreadable key never shows for another
- save box: a paint of the same key makes no table
- save box: a box moved to another key lets go of the keys, so typing never runs on into it
- save box: a window that builds its box again after a save shows the rest of the green, for that key
- save box: a box built inside the save it is for is green, or holds the refused text
- save box: a key left and come back to inside the green seconds is still green; other text is not
- save box: a second save starts its own two seconds, and the first one's end does not cut it
- save box: a repaint that changes nothing makes no garbage, saved or unsaved, with a key or none

### test_widgets_savebox_skin.lua (7)

- save box look: orange unsaved with and without the keys, green for the seconds, plain after
- save box look: Save muted when empty, lit when unsaved, a check mark and Saved when stored
- save box look: the host's own words
- save box look: an owner's tokens, and the state outlives focus, blur and a skin switch
- save box look: a settings page its owner leaves unskinned draws Ka0s Default
- save box look: the hint shows over an empty box alone
- save box look: the text clears the button and a tail, which moves the insets once

### test_widgets_loading.lua (7)

- LoadingState: WidgetsLoading is at minor 1, paired on the shell
- LoadingState: built hidden over its parent, its line saying Loading...
- LoadingState: Show with the default words, the host's words, SetText and Hide
- LoadingState: anchor TOP puts a list's line under the top edge
- LoadingState: an owner-less line is the gray, ASCII words
- LoadingState: it sits above its parent, a few levels up
- LoadingState: an owned line wears the owner's text.muted and follows the skin

### test_widgets_virtual_list.lua (16)

- VirtualList: WidgetsVirtualList is at minor 1, paired on the shell
- VirtualList: 10,000 rows build a pool the viewport's size, bound to rows 1 to 10
- VirtualList: rows sit one pitch apart under the top of the list
- VirtualList: a scroll binds the rows it brings into view, and clamps at both ends
- VirtualList: the wheel moves WHEEL_ROWS rows a notch, the bar sets the offset
- VirtualList: ScrollTo brings a row into view with the least move
- VirtualList: a taller viewport grows the pool, a shorter one hides the spare rows
- VirtualList: a list shorter than its viewport hides the rows it has no data for
- VirtualList: the same offset binds nothing, Refresh binds the visible rows again
- VirtualList: a shrinking count keeps the offset on the list
- VirtualList: a count function is read again on every Refresh
- VirtualList: the bar reads the range and the offset, and is idle with nothing to scroll
- VirtualList: bar = false leaves the rows the whole width and builds no bar
- VirtualList: rowHeight and bind are required
- VirtualList: an owned list's bar is painted through the owner's ScrollBar
- VirtualList: a raising bind costs its row alone, reaches the error handler, and the bar still syncs

### test_widgets_virtual_band.lua (22)

- VirtualBand: WidgetsVirtualBand is at minor 2, paired on the shell
- VirtualBand: refuses a missing scroll, no kinds, a kind with no bind or no height
- VirtualBand: 5,000 mixed entries lay out whole and paint only the band, a pool a kind
- VirtualBand: with no viewport height every entry paints (a frame not laid out yet)
- VirtualBand: a scroll inside the band paints nothing; past it, the new band from the pools
- VirtualBand: a measured entry is painted where it sits, its height kept until Refresh
- VirtualBand: a measured entry outside the band goes back to its pool once its height is read
- VirtualBand: a measured height that moved in a band draw lays the entries under it again
- VirtualBand: a measured entry with no answer is read from its frame; Remeasure drops one
- VirtualBand: a spacer takes its height and paints nothing
- VirtualBand: the host's top, a height function, make, place, indent and hostOf
- VirtualBand: the overscan as a function of the view (Character Ledger's half a view)
- VirtualBand: a raising bind costs its own entry; the others paint
- VirtualBand: frames go back to their pool hidden, release told; Release hides them all
- VirtualBand: ScrollTo moves the least, IndexAt finds the entry at a pixel
- VirtualBand: a taller view paints the band it shows; watch = false hooks nothing
- VirtualBand: a host redraw fired by the size read inside SetItems waits for the pass (owner's error)
- VirtualBand: the same during Refresh, and a redraw from inside a bind waits too
- VirtualBand: Redraw before the first layout of the current entries lays them out first
- VirtualBand: a redraw that waited runs once after the pass, only when the view moved
- VirtualBand: SetItems, Refresh or Release called inside a pass run after it
- VirtualBand: a pass that raises leaves the band usable

### test_widgets_reorder_pool.lua (18)

- ReorderPool: WidgetsReorderPool is at minor 2 and WidgetsReorder at 9, both paired on the shell
- ReorderList: IsDragging answers false, then true and the row while a drag is in flight, then false
- ReorderList: Cancel ends a drag in flight, and IsDragging says so
- ReorderPool: a row, a handle and a box per data row, each made once, bound in order
- ReorderPool: a repaint binds every row again and makes no frame, handle or box
- ReorderPool: a longer count grows the pool; a shorter one hides the spare rows and keeps them
- ReorderPool: a count function is read on every Refresh
- ReorderPool: rows sit a stride apart, rowHeight tall
- ReorderPool: a drag reports where it landed, and IsDragging covers it
- ReorderPool: a drag that lands where it started says nothing; a flat list clamps at its ends
- ReorderPool: a boundary (a number or a function) keeps a drag inside its group
- ReorderPool: onMove may rewrite the data and repaint the list in place
- ReorderPool: a repaint during a drag ends it with no move
- ReorderPool: hiding the list during a drag ends it; Cancel is safe and keeps the rows
- ReorderPool: bind's spec hides a row's handle (draggable = false) and dims its box
- ReorderPool: rowBox = false draws no box
- ReorderPool: a raising bind costs its own row; the others still bind
- ReorderPool: bind is required, and a stride must be a positive number

### test_widgets_reorder_pool_ext.lua (34)

- ReorderPool ext: WidgetsReorder is at minor 9, WidgetsReorderPool at 2, and the band shares its search
- ReorderPool ext: a list that asks for nothing extended carries neither seam (minor 1's drag)
- ReorderPool ext: the engine drops where a list's __dropAt says, clamped by its __clamp
- ReorderPool ext: RowBox puts a box one level below its parent; ReleaseRowBox takes it back once
- ReorderPool ext: rows of a height function sit at cumulative tops, and Height is the last bottom
- ReorderPool ext: the gap defaults to stride - rowHeight, so one height lays minor 1's tops
- ReorderPool ext: a drag over mixed heights lands by tops, not by the stride
- ReorderPool ext: a measured row is as tall as its bind answers, and the rows under it follow
- ReorderPool ext: a measured row that answers nothing is its frame's height, else rowHeight
- ReorderPool ext: each kind has its own pool and create; a heading has no handle and no box
- ReorderPool ext: DataIndex maps a list index to its data row; headings take none
- ReorderPool ext: a drag never leaves its section, either way
- ReorderPool ext: onMove reports data indices, headings left out
- ReorderPool ext: the insertion line is drawn on a row, never on a heading
- ReorderPool ext: boundary splits a section once more (list indexes)
- ReorderPool ext: a repaint with the same kinds makes no frame; a heading moving reuses each pool
- ReorderPool ext: a kind that is named by no index costs nothing; an unknown kind reaches the error handler
- ReorderPool ext: the kinds are checked
- ReorderPool ext: a raising bind costs its own row; the rows under it still lay out
- ReorderPool ext: Release gives every row's widgets back; the next Refresh dresses each again
- ReorderPool ext: Release works on minor 1's list too: release told, create again on Refresh
- ReorderPool ext: Park takes the list off its holder; Attach puts it on another
- ReorderPool ext: Destroy releases and parks; the list is spent after it
- ReorderPool ext: restyle runs on every row on Restyle(), and not on a Refresh that moved nothing
- ReorderPool ext: a Refresh after the panel's colors move restyles every row
- ReorderPool ext: firstRows builds K rows now and the rest a step a frame
- ReorderPool ext: a drag during the build lands only on rows built
- ReorderPool ext: a hide stops the build; the next Refresh goes on from the rows built
- ReorderPool ext: a show takes the build up again; Cancel (the stand-down) stops it
- ReorderPool ext: a stand-down latch in step stops the build
- ReorderPool ext: Step(nil, true) builds every row now; step = true alone defaults firstRows
- ReorderPool ext: a list shorter than firstRows is built at once and arms nothing
- ReorderPool ext: a Release after a stepped build steps the next build again (FU-LK-REV)
- ReorderPool ext: a step's budget takes off what the host's onStep cost the step before (FU-LK-REV)

### test_widgets_teststrip.lua (21)

- TestStrip: born hidden, unanchored and 18 tall, with its regions
- TestStrip: the fill is the collection's amber at 12%, on all points
- TestStrip: an icon path draws a 12x12 mark at LEFT+6, text on its RIGHT+6
- TestStrip: no icon leaves __icon nil and the text at the strip's LEFT+6
- TestStrip: a numeric fileID is an icon too
- TestStrip: the text is GameFontNormalSmall, RIGHT at -6, LEFT-justified, no wrap
- TestStrip: opts.text is set; nil, non-table opts and non-string text give ''
- TestStrip: the constructor never enables the mouse; a host's tooltip hook runs
- TestStrip: a host's SetHeight and SetWordWrap stick
- TestStrip: a write to TEST_STRIP.HEIGHT does not move the next strip
- TestStrip: TEST_STRIP publishes HEIGHT and no RESERVE
- TestStrip: two strips share no regions
- TestStrip: kind = 'sim' fills the collection's simulation cyan at 12% and reads 'sim'
- TestStrip: the default and every kind that is not 'sim' give the amber and 'test'
- TestStrip: a sim strip has a test strip's height, icon, text, anchors, state and mouse
- TestStrip: a test strip and a sim strip side by side share no regions
- TestStrip: a write to strip.kind after birth does not repaint the fill
- TestStrip: a test strip with onEnd takes the right-click and offers End test
- TestStrip: a sim strip with a sim instance ends, steps and restarts it
- TestStrip: a sim without steps offers only End sim; onEnd wins over the instance's Stop
- TestStrip: with neither onEnd nor sim the mouse stays off, as before

### test_widgets_teststrip_dock.lua (22)

- TestStrip dock: 'title' anchors the strip full width directly under the title bar
- TestStrip dock: 'title' with an inset pulls both sides in
- TestStrip dock: BodyOffset is the strip's height while it shows and 0 while hidden
- TestStrip dock: onOffset is told the offset on each show and hide
- TestStrip dock: with the title bar hidden the strip sits on the window's top edge
- TestStrip dock: a title-docked strip keeps its menu and its mouse rule
- TestStrip dock: 'hud' sits on the display's top edge, outside it, full width
- TestStrip dock: 'hud' flips under the bottom edge when the top would leave the screen
- TestStrip dock: a HUD strip that just fits stays on top, and Place re-reads after a move
- TestStrip dock: the flip reads screen pixels, the display's scale and the strip's
- TestStrip dock: a display the client refuses to measure (on a nameplate) docks unflipped, no error
- TestStrip dock: a HUD strip with unreadable edges stays on top
- TestStrip dock: geometry that reads secret is no geometry: no flip, no level, no error
- TestStrip dock: a HUD strip takes no mouse and opens no menu, even given onEnd
- TestStrip dock: docking a menu strip to a HUD later turns the mouse and menu off
- TestStrip dock: a HUD strip takes the display's strata, one chrome band over its level
- TestStrip dock: a HUD strip stacks beyond a shown drag handle, and back when it hides
- TestStrip dock: the display's show and resize re-place its strip
- TestStrip dock: a spec naming no usable dock changes nothing and answers nil
- TestStrip dock: an undocked strip is minor 26's: unanchored, hidden, no methods
- TestStrip dock: docking again replaces the dock, and hooks each frame once
- TestStrip dock: the dock never shows or hides the strip

### test_widgets_marker.lua (13)

- widgets marker: the file is paired on the shell
- widgets marker: no kind answers 0 and creates no frame
- widgets marker: 'test' answers the strip's height with the text shown
- widgets marker: a change of kind hides the one strip and shows the other, two frames ever
- widgets marker: the kind gone hides the strip and answers 0
- widgets marker: any other kind is no kind
- widgets marker: the text of a shown strip can change, and a text that is none is empty
- widgets marker: the strip has no menu, so it takes no mouse
- widgets marker: WidgetsCopyWindow is at minor 10
- widgets marker: a copy window shown with no marker is the window it was
- widgets marker: a copy window's marker strip moves the text's top down, before the text is set
- widgets marker: a copy window shown again with none hides the strip and moves back
- widgets marker: a copy window under a payload with no TitleMarker shows its text alone

### test_widgets_tool_scale.lua (15)

- tool scale: the published range, and the file's minor
- tool scale: no source, a nil key and an unusable value all read 1
- tool scale: the value is clamped to 0.5 and 2
- tool scale: a function source is read on every call
- tool scale: an addon that has not opted in never sees SetScale
- tool scale: an addon that has not opted in keeps a scale it set itself
- tool scale: a refreshed window keeps its center, anchored to UIParent's BOTTOMLEFT
- tool scale: the center holds under a UI scale that is not 1
- tool scale: a window that cannot say where it is changes scale and keeps its points
- tool scale: a second apply at the same scale moves nothing, at every step
- tool scale: a refresh of one addon leaves another's windows alone
- tool scale: a factor multiplies, is read again on a refresh, and is ignored when unusable
- tool scale: going back to 1 is applied to a window that was scaled
- tool scale: a refresh tells a window that asked, once its scale moved
- tool scale: no frame answers the scale and records nothing

### test_widgets_footer.lua (32)

- Footer: FOOTER publishes HEIGHT 24 and the slot's figures
- Footer: a write to FOOTER.HEIGHT does not move the next footer
- Footer: born shown, 24 tall, across the window's bottom edge, with no fill
- Footer: the hairline is one pixel along the top, 1 in from each side, in Ka0s Default's divider
- Footer: opts.inset moves the hairline's ends
- Footer: the left and right lines are one line each, in Ka0s Default's muted gray
- Footer: the left line sits on the padding and runs up to the right line
- Footer: SetLeft and SetRight set the lines; nil and non-strings give ''
- Footer: marks lay right to left from the corner, outermost first, the right line beside them
- Footer: a mark rests gray, lights white under the pointer, and runs the host's scripts
- Footer: a mark spec that is not a table is skipped
- Footer: opts.grip clears the grip's corner; SetGrip moves it either way
- Footer: opts.resize builds Core.MakeResizable's grip on the footer, in its corner
- Footer: a host's own gripParent in opts.resize wins
- Footer: two footers share no regions
- Footer: a hidden middle mark leaves no gap when the footer re-lays (SetGrip)
- Footer: Relayout skips a hidden outermost mark
- Footer: every mark hidden lays the right line at the corner's inset, grip or not
- Footer: a mark's OnHide and OnShow re-lay the footer, with no call from the host
- Footer: the footer's own OnShow re-lays it (a mark hidden while the window was hidden)
- Footer: each mark is hooked once, so one show or hide re-lays once
- Footer: a host's own hook on a mark still runs beside the re-lay
- Footer skin: a registered owner's hairline is its divider and its lines its text.muted
- Footer skin: an owned mark rests in icon.tint and lights in icon.hot
- Footer skin: an unregistered owner draws the owner-less footer
- Footer: without pixelStopAt the watch walks every ancestor, as before
- Footer: opts.pixelStopAt under a non-owned parent leaves that parent's keys unchanged
- Footer: with pixelStopAt the hairline still re-sizes on a UI scale change
- Footer: with pixelStopAt the hairline re-sizes on the footer's show after a scale change above the stop
- Footer: an owned footer with pixelStopAt writes nothing above the stop through a paint and a skin switch
- Footer: pixelStopAt under a Core without PixelStop draws the hairline and watches nothing
- Footer: the grip's inset follows a locked grip (minor 33, Core minor 22's isLocked)

### test_widgets_bar.lua (24)

- bar: a bonus past the cap clamps the base, draws to the end and keeps the full text
- bar: the bonus segment wears the temp or the permanent color
- bar: an empty cap draws nothing and raises nothing
- bar: a segmented bar draws to its last cap, its fill one segment per cap entered
- bar: markers keep the end and drop what is past it; labels are carried in geom, not drawn
- bar: the timer formats m:ss and h:mm:ss
- bar: SetTimer shows the time left, ticks it, and SetTimer(nil) disarms the OnUpdate
- bar: a timer that runs out clears itself, and a style with showTimer false draws none
- bar: the presets carry Skill Master's sizes and switches; overrides win; an unknown key is row
- bar: the pool hands bars back in order and clears their timers on release
- bar: a secret width lays out on the last plain width
- bar: the template's tokens, and {rank} as an alias of {value}
- bar: a reverse fill mirrors the geometry from the right edge
- bar: Park disarms the timer and clears the points
- bar: an invalid parent raises at the caller
- bar: an owner-less bar paints Ka0s Default, with the Skin major and without it
- bar: the owner-less fallback is Ka0s Default's values, token for token
- bar: a registered owner's token names repaint on a skin switch; a literal does not move
- bar: a style slot remapped onto an owner token reads it
- bar: a values color is a literal or a token name, and the segments shade it
- bar: a Solid border draws four edges; None and size 0 draw none; another style a backdrop
- bar: a non-Solid border style draws through LibSharedMedia's border on a backdrop child
- bar: an acquire with no Pool major degrades to the same order
- bar: the suite releases its two benches

### test_skin_follow_bars.lua (15)

- bar follow: a style with no borderFromSkin follows the skin's border (97.2)
- bar follow: borderFromSkin false keeps the host's own border under every skin (97.2)
- bar follow: an owner-less bar still draws no border by default (97.2)
- gloss: S.BarGloss on a Texture lays the look on its parent, anchored to it (97.3)
- gloss: a hidden Texture's gloss is hidden, fromSkin false and Ka0s Default build none (97.3)
- bar follow: under Glass the Bar's fill wears the gloss, which follows a switch (97.3)
- bar follow: the gloss shows only with its fill, a segment's included (97.3)
- bar follow: glossFromSkin false and the style's own texture draw no gloss (97.3)
- bar fill: ApplyBarFill gives a StatusBar with no texture the skin's bar texture (97.17)
- bar fill: ApplyBarFill keeps a host's own texture, and a Texture takes the color only (97.17)
- charts follow: a host fill no longer stands in for a bar of data (97.15)
- charts follow: an owner-less bar of data paints Ka0s Default's bar texture (97.15)
- charts follow: an owner's chart bar wears the skin's gloss under Glass (U-4)
- charts follow: a strip column's gloss fades with its column, a zero stub's included (U-4)
- bar follow: the suite releases its benches

### test_skin_follow_callout.lua (22)

- callout follow: the look's defaults are the skin's (97.10, U-1)
- callout follow: with an owner the text wears the skin's HUD face, outline and shadow (97.10, 97.12)
- callout follow: Use the skin's shadow off draws the stored shadow; Shadow off draws none (97.10)
- callout follow: the halo goes through HudFont too, thick and shadowless (97.12)
- callout follow: a picked face keeps its stored size; a picked outline wins (97.10, 97.12)
- callout follow: the glow takes the skin's glow color by default (97.10)
- callout follow: a skin switch repaints the face and the shadow (97.12)
- callout follow: numbers draw the skin's HUD text color; off, the swatch (97.11)
- callout follow: info, go, stop, warn and error draw the skin's meaning colors (U-2)
- callout follow: a meaning color the player picks wins; one at a default still follows (U-2)
- callout follow: the swatch's reader is the stored color, never the drawn one (U-2)
- callout follow: owner-less, the text is set directly, @skin an outline, the defaults' colors (97.12)
- callout follow: FollowKeys names only the look settings still at their minor-4 defaults (97.10)
- callout follow: MoveToSkin writes the Skin font, @skin and true for the keys FollowKeys names (97.10)
- callout follow: a stored @skin face (ResetToSkin over FollowKeys) still draws the skin's face (97.10)
- callout follow: the rows carry the outline's From skin, the shadow and number companions (CalloutSettings 6)
- callout follow: through the Options engine a stored @skin font row shows the Skin font (97.10)
- arrow follow: the text color is the skin's HUD text color by default; class color first (97.13)
- arrow follow: a skin that answers no HUD text color leaves the swatch (97.13)
- arrow follow: the text shadow follows the skin unless Use the skin's shadow is off (97.14)
- arrow follow: the Text block carries the color and shadow companions at their rows' paths plus FromSkin
- callout follow: the suite releases its bench

### test_skin_follow_shells.lua (12)

- owner check: an owner-less dropdown inside an owned window is reported to its owner (97.1)
- owner check: every Widgets constructor and a chart context run it (97.1)
- owner check: an owned widget, a widget outside the window, and a second build say nothing (97.1)
- owner check: with no sink nothing is walked, and another owner's sink is not told (97.1)
- owner check: a raising sink costs one error, never the constructor (97.1)
- drag handle: a host's spec.edge is called again with the new handle.edge (97.5)
- drag handle: a raising edge painter costs one error and the repaint finishes (97.5)
- host bands: skinBands draws the owner's gradient under the host's own edge (97.16)
- host bands: the art band, a switch, and a host table without skinBands (97.16)
- host bands: a later ApplySkin with no host table is the owner's whole Shell again (97.16)
- host bands: no skinBands, an unregistered owner or no owner is minor 18's paint (97.16)
- skin follow shells: the suite releases its bench

### test_header_buttons.lua (27)

- header buttons: Core's registry records an opener, answers HasSettings, and OpenSettings calls it
- header buttons: a raising opener is caught and answers false
- header buttons: Launcher:New registers openSettings by the addon's folder name (addonName)
- header buttons: a launcher with a different skin owner registers under both
- header buttons: the launcher instance gains no member
- header buttons: left to right extras in their order, settings, close; offsets from the corner
- header buttons: close defaults to hiding the window, and close = false builds none
- header buttons: the close is the host's factory, called with the owner, or one the window has
- header buttons: settings opens the owner's registered opener
- header buttons: a window's own settings function overrides the registry
- header buttons: hideOnSettings hides the window before settings opens
- header buttons: a raising settings override is caught
- header buttons: settings = false needs a reason, and records it
- header buttons: a companion window carries no settings mark and needs no reason
- header buttons: companion wins over settings, and extras still lay out
- header buttons: the art comes from the owner's copy, else the word, else the glyph
- header buttons: a mark's tooltip is attached above it, and tips = false is retired
- header buttons: Core's close mark says Close above itself, and an owner's words replace it
- header buttons: a title-bar tooltip is drawn in the owner's gtip.title
- header buttons: an adopted or host-made close carries the Close tooltip too
- header buttons: a drag strip carries the settings mark unless it opts out
- header buttons: a drag strip's marks each carry a tooltip, the library's words without the host's
- header buttons: the debug console reads Copy, Clear, minimize, settings, close, every control with a tooltip
- header buttons: the console's tooltips are module strings a host's L overrides, rawget-keyed
- header buttons: the console's onSettings overrides the registry; its copy window is a companion
- header buttons: the copy window is a companion, close only, onSettings accepted unread
- header buttons: the perf panel reads settings, close

### test_header_buttons_state.lua (19)

- header state: SetBadge draws the square in icon.tint and the mark on it in win.bg
- header state: the badge survives a skin switch, and its absence does too
- header state: a badged mark lights its square under the pointer and keeps the mark dark
- header state: SetBadge takes a token name for the square, and an extra's badge builds it on
- header state: without a skin owner the badge paints in Ka0s Default's constants
- header state: a word mark wears the badge across its width, the word in win.bg
- header state: texCoord crops the art to its ink box, its longer side ART
- header state: a turned crop (left past right) keeps its size; a malformed one draws the whole art
- header state: SetArt swaps the art and its crop together, and a later SetBadge fits the new aspect
- header state: a hidden extra takes no slot, and showing it re-lays the strip
- header state: S.Header replays the collapsed strip on a skin switch
- header state: a raising onLayout is reported, and a lone HeaderButton shows and hides
- header state: SetTint rests the art in the token through the facade, and clearing puts icon.tint back
- header state: a tinted mark lights text.link under the pointer and rests in its tint after
- header state: the tint survives a skin switch
- header state: a badge wins over a tint while badged, and the tint returns with the badge off
- header state: without a skin owner, or with a token the skin cannot answer, a tint rests in icon.tint
- header state: a word mark's label rests in the tint
- header state: WidgetsHeader is at minor 8

### test_header_minimize.lua (14)

- header minimize: the mark sits inward of settings, keyed minimize, only when asked for
- header minimize: two faces, the minimise art expanded and the expand art folded, each with its tip
- header minimize: without the art the mark draws - and +, and the words follow spec.L and the spec
- header minimize: the mark is painted as every owned mark and keeps its face over a skin switch
- header minimize: shown = false builds the mark hidden and the strip closes the gap
- header minimize: Fold collapses to the header, hides the body and grip, writes the state, and expands back
- header minimize: Apply lays a persisted fold out, and a second Apply keeps the expanded height
- header minimize: the grip's other author, gripShown, keeps it hidden on expand
- header minimize: resize = false sets no height and leaves the geometry to onFold
- header minimize: a window with secure children refuses in combat with one line; any other folds
- header minimize: the mark toggles its fold and the fold keeps the mark's face
- header minimize: raising host callbacks are reported, never raised, and a bad frame answers nil
- header minimize: a secret height is never stored
- header minimize: WidgetsHeader is at minor 8

### test_header_fold_marker.lua (12)

- fold marker: folded in test mode the title bar says TEST MODE after the anchor, and expanded it hides
- fold marker: no live mode, no word; a fold without spec.marker builds none
- fold marker: SIM in cyan, TEST MODE in amber, without a skin owner (the strips' own colors)
- fold marker: a registered owner's word takes its skin's strip color at full strength
- fold marker: a host flavor word (SAMPLE) and spec.L override the defaults
- fold marker: folded, the host's docked strips are kept hidden; expanded the fold never shows one
- fold marker: RefreshMarker follows a mode change while folded, and a mode ending hides the word
- fold marker: a mode or word that raises or is secret reads as no mode or the default word
- fold marker: a host place(fs, host) replaces the default anchoring
- fold marker: HEADER_STRINGS carries the two default words
- fold marker: WidgetsHeader is at minor 8
- fold marker: a registered owner's word wears the skin's title face and size, through a skin switch

### test_widgets_fade.lua (17)

- fade: the library defaults are on, 0.2 s in and 0.2 s out, for an owner that registered none
- fade: an owner's settings are read live from its table or function, a bad field takes the default
- fade: a show fades in from 0 to the resting alpha over fade-in, then stops
- fade: a hide fades out and only then runs the real Hide, putting the resting alpha back
- fade: a show during a fade-out reverses from the alpha it reached, never from 0 and never hidden
- fade: a toggle reads the logical state, so a second press during a fade-out shows again (C5)
- fade: a resting alpha is where a fade-in ends and what a hidden frame keeps
- fade: 0 s or the setting off shows and hides at once
- fade: a secure frame fades in only, hides at once, and in combat is neither shown nor hidden
- fade: combat starting completes a fade-out at once, and a secure frame's fade-in
- fade: one driver steps every fade by its OnUpdate's elapsed, armed only while a fade runs
- fade: the kit runs fades instant by default, and FadeMode switches and restores
- fade: a frame hidden by someone else mid-fade ends its fade, and FadeFinish completes the rest
- fade: a secret setting or opacity reads as the default, and no frame reads nil
- fade: a show after someone else hid a fading-out frame, before the next step, shows it (LK-REV)
- fade: an OnHide that fades the frame in again is not undone by the fade-out's resting alpha (LK-REV)
- fade: WidgetsFade is at minor 1, paired on the shell

### test_fade_windows.lua (9)

- fade windows: the debug console fades in on Show and out on Hide, and IsShown is logical
- fade windows: the copy window fades in on Show and out on its handle's Hide
- fade windows: the export modal fades in on Open and out on Hide
- fade windows: the perf panel fades in and out, and IsPanelShown is logical
- fade windows: the sim step panel fades in and out through its handle
- fade windows: the waypoint arrow, a HUD display, fades in when it comes up and out when taken down
- fade windows: the icon browser fades in on Open and its close stays immediate
- fade windows: the skin picker fades in when it opens
- fade windows: with the kit's instant mode a routed hide is done in the call

### test_widgets_framepick.lua (15)

- frame pick: the file is minor 1, paired on the shell, with its members
- frame pick: the walk reaches the nearest named ancestor and never the screen
- frame pick: a forbidden frame ends the walk before any other call
- frame pick: the owner's frames, a rejectPrefix list and reject() hand the pick to the parent
- frame pick: a frame that is its own parent, or a chain past HOPS, ends the walk
- frame pick: it arms only once both buttons are up, then a left-click takes the frame
- frame pick: a left-click with no named frame under the cursor picks nothing
- frame pick: right-click, Escape and combat cancel
- frame pick: a pick hands the keyboard on, even when an Escape's deferred hand-back never ran
- frame pick: it refuses to start in combat, through onRefuse or the client's error line
- frame pick: one pick at a time; a second cancels the first, and Stop runs no callback
- frame pick: a raising onPick reaches the error handler and the pick still ends
- frame pick: owner-less paints Ka0s Default; an owner's pick paints its skin's tokens
- frame pick: MouseFocus answers the topmost focus, or nil
- frame pick: ResolveFrame answers a live, unforbidden frame by its global name

### test_export.lua (24)

- export: csv quotes comma, quote, CR and LF and doubles embedded quotes
- export: csv is byte-identical to the RFC-4180 reference (LootHistory csvField corpus)
- export: csv ends every line, the last included, with CRLF
- export: tsv replaces tab, CR and LF in a cell with one space
- export: markdown escapes pipe and right-aligns RIGHT columns with ---:
- export: text pads to the widest cell by UTF-8 character, not byte
- export: text caps a column at maxWidth with an ellipsis
- export: nil is an empty cell; NaN and infinity are empty cells
- export: numbers and booleans print as tostring
- export: a table or function cell is empty, never table: 0x
- export: Plain strips |c|r, |T|t, |A|a and keeps a link's [name]
- export: Plain drops |K protected strings and turns || into |
- export: a secret cell is empty and counted in info.secrets
- export: the secret guard runs before tostring
- export: with no canaccessvalue or issecretvalue every value is accessible
- export: column precedence is export, then text (stripped), then row[key]
- export: raw sibling follows its column in csv/tsv and is absent in markdown/text by default
- export: rawLabel defaults to label..Raw
- export: a book in blocks layout heads each table and separates with one empty line, per format
- export: a book in sections layout prepends Section; mismatched column keys raise
- export: header = false omits the header row
- export: an unknown format raises at the call
- export: info counts tables, rows and cells
- export: a FarmList-shaped column table serializes unchanged

### test_export_job.lua (12)

- export job: Export is at minor 2 and ExportWindow at 5; the job's knobs are published
- export job: stepped text is byte for byte Serialize's, every format, table and book layouts
- export job: Step with no budget runs to the end in one call
- export job: a step writes at most JOB_ROWS rows when the clock stands still
- export job: a step stops once the clock passes its budget
- export job: without debugprofilestop the job still steps, on JOB_ROWS alone
- export job: the text format reads each cell once and widens a column from its last row
- export job: lines are joined into pieces as written, and the last join is a step of its own
- export job: Progress climbs from 0 to 1 and never falls
- export job: Cancel ends the job with no text
- export job: Job raises at the call on an unknown format, a bad shape or a sections mismatch
- export job: secrets are withheld and counted, stepped as in one go

### test_export_window.lua (14)

- exportwindow: Window answers nil without addonName or without CreateFrame
- exportwindow: Open builds nothing and answers false,"widgets" without Dropdown or CopyWindow
- exportwindow: the frame is built once under its global name and registered in UISpecialFrames
- exportwindow: one dataset hides the Data set row and shortens the frame
- exportwindow: the button label follows the chosen format
- exportwindow: Export(key, format) serializes the dataset and shows it in the copy window
- exportwindow: the last format is remembered across opens; a missing dataset key falls back to default
- exportwindow: view.formats restricts and orders the Format menu
- exportwindow: OnHide closes the shared menu, then calls descriptor.onHide
- exportwindow: onExport receives format, dataset, chars and counts but never the text
- exportwindow: isLocked() true blocks the title-bar drag
- exportwindow: view.anchorTo overrides descriptor.anchorTo for the copy window
- exportwindow: the header is a companion (close alone)
- exportwindow: a skinned owner paints the shell and the button; an unregistered owner uses Core's skin

### test_export_window_step.lua (13)

- exportwindow step: ExportWindow is at minor 5 (the build is minor 3's), with STEP_ROWS and the Preparing words
- exportwindow step: an export over STEP_ROWS rows is built a step a frame, then shown
- exportwindow step: an export at or under STEP_ROWS is written in the click's frame
- exportwindow step: the button starts the stepped build, and a second click cancels it
- exportwindow step: closing the modal cancels the build
- exportwindow step: the host's latch going down cancels the build, and a stand-up shows nothing
- exportwindow step: text that lands after the modal was hidden is not shown
- exportwindow step: a new format or dataset pick cancels the build
- exportwindow step: a dataset's prepare provider is stepped first, then the serializer
- exportwindow step: Export(key, format) stays synchronous over a large dataset
- exportwindow step: without the Stepper a large export is written at once
- exportwindow step: descriptor.stepRows moves the threshold, and the stepper runs in combat
- exportwindow step: a raising column ends the build and restores the button

### test_export_window_pin.lua (1)

- exportwindow pin: a descriptor with no minor 4 field draws minor 3's modal, call for call

### test_export_chat.lua (21)

- export chat: ExportChat is at minor 1, paired on the shell; the constants are MultiMeters'
- export chat: ChatDelay staggers 0.3 s and adds 1 s after every 5 lines; 41 lines take 20 s
- export chat: ChatNeedsHardware is CHANNEL always, SAY and YELL outdoors, nothing else
- export chat: ChatCut keeps a short line and cuts a long one to 255 bytes on a character boundary
- export chat: ChatRecipient refuses a blank whisper name and trims a real one
- export chat: Whisper my target reads the target at the send: none, not a player, Name-Realm
- export chat: Self only prints every line through `print` and sends nothing
- export chat: no sender prints locally after one notice; Self only says nothing extra
- export chat: a party send goes line 1 in the call and the rest on the stagger
- export chat: Say outdoors goes all at once inside the call, warned above five lines
- export chat: a client with no C_Timer sends every line at once
- export chat: a whisper with no name is refused through print and sends nothing
- export chat: Whisper my target sends to the target's Name-Realm, refusing no target
- export chat: each line sent is cut to 255 bytes; a printed line is not
- export chat: a new send handed the last one as supersede cancels its queued tail
- export chat: Cancel drops the tail and says whether there was one; the latch drops it too
- export chat: the server's no-such-player line cancels a whisper's tail and says so once
- export chat: noteSystem auto listens for CHAT_MSG_SYSTEM only while a whisper tail is queued
- export chat: a later copy's ExportChat keeps the listener's sends: the event still reaches them
- export chat: the host's strings and its debug sink
- export chat: the client's sender is C_ChatInfo.SendChatMessage, else the global

### test_export_window_chat.lua (24)

- exportwindow chat: O1, the host rows then Channel then the two buttons; 86 + 32 per row
- exportwindow chat: Whisper opens its row under Channel and the buttons move down one row
- exportwindow chat: two datasets and four formats keep both rows above the host rows
- exportwindow chat: rows only, no chat: one full-width button and no channel
- exportwindow chat: memory seeds the rows and the channel and takes every pick
- exportwindow chat: a stored value the view does not offer falls back to the default, then the first
- exportwindow chat: a refused set leaves the session's copy; format and dataset reach memory
- exportwindow chat: Print builds the host's lines from the choices and prints Self only
- exportwindow chat: a group send goes line 1 in the click, is confirmed, and survives a hide
- exportwindow chat: CancelSend and a second Print drop the queued tail
- exportwindow chat: a blank whisper is refused before any line is built
- exportwindow chat: Whisper my target refuses no target and a non-player, then sends to Name-Realm
- exportwindow chat: lines answering nil and a reason print the reason and send nothing
- exportwindow chat: Say outdoors warns above five lines and sends them all in the click
- exportwindow chat: NoteSystemMessage cancels a whisper's tail for a host that feeds it
- exportwindow chat: the chat path is never stepped, even over a stepped dataset
- exportwindow chat: available() false disables both buttons and says why; Refresh restores
- exportwindow chat: a dataset get answering false refuses: nothing exported, the reason said
- exportwindow chat: a successful export clears a refusal's status line and its row (FU-LK-REV)
- exportwindow chat: a dataset refusal without ExportChat.lua does not raise and exports nothing (FU-LK-REV)
- exportwindow chat: the descriptor's chevron reaches every dropdown it makes
- exportwindow chat: a host makeButton is handed the chat mark for Print to Chat
- exportwindow chat: a skinned owner paints the whisper row, its caption, its box and the status line
- exportwindow chat: a payload without ExportChat.lua keeps minor 3's modal whatever the host passes

### test_export_window_marker.lua (14)

- exportwindow marker: ExportWindow is at minor 5, with the library's two sentences
- exportwindow marker: a descriptor with none never asks for a strip, and keeps its height
- exportwindow marker: 'test' puts the strip under the title and every row 18 lower
- exportwindow marker: a marker answering nil, or any other kind, leaves the dialog as it was
- exportwindow marker: with no words of the host's, the library's sentence for the kind
- exportwindow marker: the mode ended, Refresh hides the strip and takes the height back
- exportwindow marker: Start and Export read the marker again
- exportwindow marker: the chat rows, the whisper row, the status line and both buttons move too
- exportwindow marker: the exported text is the same with and without a marker
- exportwindow marker: a Widgets with no TitleMarker draws the dialog as it was, with no error
- exportwindow marker: a dataset that is not there leaves the dialog alone
- exportwindow marker: an export hands its marker to the copy window, and none when the rows are real
- exportwindow marker: a stepped export keeps the marker it was started under
- exportwindow marker: Refresh after an export changes the dialog and leaves the copy window

### test_widgets_reorder.lua (7)

- reorder: a host OnUpdate on a row frame survives a drag start and end
- reorder: a row frame with no OnUpdate is never given one
- reorder: two lists with different lineColor show their own color on one pooled container
- reorder: the drop line is released after Cancel
- reorder: the drop line goes back at the drop, and the next drag reuses it
- reorder: ReorderList lives in WidgetsReorder.lua at minor 1, paired on the live shell
- reorder: a payload without WidgetsReorder.lua loads whole, with no ReorderList

### test_widgets_skin.lua (30)

- skin owner: Core.ApplySkin and MakeCloseButton without a registered owner are minor 12's
- skin owner: Core.ApplySkin paints a registered owner's window from its skin and repaints it
- skin owner: a host's own skin table wins over the owner, and is never repainted
- skin owner: Core works with no Skin major, and resolves it at call time
- skin owner: MakeCloseButton takes a registered owner's close colors and follows a switch
- skin owner: Dropdown without a registered owner is minor 15's, button and menu
- skin owner: an owned Dropdown wears its owner's skin, and two owners stay apart
- skin owner: the shared menu follows its opener, and an owner-less open puts Ka0s Default back
- skin owner: a LootHistory open under Obsidian, then an owner-less open, shows Ka0s Default
- skin owner: SearchBox and TestStrip without a registered owner are minor 15's
- skin owner: an owned SearchBox paints its box, focus line and icon from the skin
- skin owner: an owned TestStrip takes its wash from the owner's skin
- skin owner: CopyWindow without a registered owner is minor 15's
- skin owner: a registered addon's CopyWindow wears its skin, dense fill and close button
- skin owner: Autocomplete without a registered owner is minor 3's
- skin owner: an owned Autocomplete colors its rows from the skin on every show
- skin owner: DragHandle without a registered owner is minor 5's
- skin owner: an owned DragHandle paints from its owner's skin and follows a switch alone
- skin owner: ReorderList without a registered owner is minor 1's, ghost included
- skin owner: an owned ReorderList draws boxes, handle, line and ghost from the skin
- skin owner: Ka0s Default draws the reorder list exactly as minor 1 did
- skin owner: an owned ReorderPool paints its boxes and handles from the skin, again on Refresh
- skin owner: a ReorderList is minor 1's while its owner ignores the settings panel
- skin owner: a ReorderList with panel = false keeps the skin while the panel is ignored
- skin owner: a ReorderList's handle tooltip takes gtip.value only while the list is skinned
- skin owner: LineChart without a registered owner reads lib.LINE_CHART as minor 3 did
- skin owner: an owned LineChart takes its chrome and series from ChartStyle and re-renders
- skin owner: Ka0s Default's eight Widgets tokens are the constants they replace
- skin owner: an owned DragHandle's tooltip is minor 6's gold, white and gray under Ka0s Default
- skin owner: an owned DragHandle's tooltip takes its skin's gtip colors and follows a switch

### test_widgets_skin_scope.lua (20)

- skin scope: an owned dropdown's menu rows and measure take the skin's body face
- skin scope: an owner-less open after an owned one gives the rows their template back
- skin scope: a panel-scoped dropdown is owner-less while its owner ignores the panel, live
- skin scope: a dropdown with no panel scope keeps the skin while the panel is ignored
- skin scope: a panel-scoped search box is owner-less while the panel is ignored, focus included
- skin scope: an owned strip's line is text.accent in the body face, and Ignore fonts gives it back
- skin scope: a panel-scoped strip is owner-less while the panel is ignored, live
- skin scope: an owned autocomplete's rows take the body face, a host's face their template
- skin scope: a panel-scoped autocomplete is owner-less while the panel is ignored
- skin scope: an owned chart's labels take the body face, a host's face their template
- skin scope: a panel-scoped chart reads lib.LINE_CHART while the panel is ignored, live
- skin scope: an owned drag handle's label takes the body face, and is measured in it
- skin scope: a panel-scoped drag handle is owner-less while the panel is ignored, live
- skin scope: a fitted drag handle re-fits its title in the new face on a skin switch
- skin scope: the re-fit keeps the host's last floor, and a strip never fitted is not sized
- skin scope: onRefit replaces the default re-fit, and a raise in it costs nothing else
- skin scope: the measurer hangs off a shown host parked off screen, and wears the label's face
- skin scope: a host's own SetWidth after an ApplyWidth ends the default re-fit until its next fit
- skin scope: the outline setting re-fits a fitted strip as a skin switch does
- skin scope: a label set by path that still answers its template object lends the path

### test_widgets_pixel_edges.lua (15)

- pixel edges: the dropdown, the search box and the shared menu are one physical pixel with no skin
- pixel edges: the autocomplete list is one physical pixel
- pixel edges: a UI scale change and an ancestor's SetScale re-size the edge, colors kept
- pixel edges: the shared menu re-sizes on a UI scale change
- pixel edges: a re-laid backdrop's pieces are snapped to the pixel grid
- pixel edges: an owned dropdown and search box keep one physical pixel through a flat skin's paint
- pixel edges: under a non-flat skin the holder's edge is one physical pixel and re-sizes
- pixel lines: the menu's divider rule is one physical pixel high at every cascade depth, and re-sizes
- pixel lines: a ReorderList row box's edges are one physical pixel, and re-size on a scale change
- pixel lines: a DragHandle strip's edges are one physical pixel, and re-size on a scale change
- pixel lines: under a skin the three lines stay one physical pixel through a paint and a switch
- pixel lines: the line chart's axis, grid, markers, crosshair and series are physical pixels, re-sized
- pixel lines: an owned line chart keeps physical pixels through a skin switch
- pixel edges: a Dropdown and a SearchBox under a registered stop write no key above it
- pixel edges: under a non-flat skin an owned dropdown's holder edge stops at a registered stop

### test_debuglog.lua (73)

- dbg: FormatPlain wraps the tag in brackets with single-space separators
- dbg: FormatPlain tolerates a nil tag
- dbg: FormatColored colors the timestamp and tag; pipe and content default
- dbg: both formatters are reachable on an instance as well as on the library
- dbg: the window title is the host's, with the library's suffix appended
- dbg: a host can override the title suffix
- dbg: Add appends the plain form to the buffer and is never gated on the flag
- dbg: the cap is 3000 and the message frame is held to the same number
- dbg: the buffer is capped, dropping the oldest line
- dbg: the buffer stays a dense array of plain strings
- dbg: Clear wipes the buffer and works before the window was ever built
- dbg: BufferSize, LastLine and FindLine answer without reaching into .buffer
- dbg: at 2999 lines every public reader answers the newest MAX_BUFFER
- dbg: at 3000 lines every public reader answers the newest MAX_BUFFER
- dbg: at 3001 lines every public reader answers the newest MAX_BUFFER
- dbg: at 3100 lines every public reader answers the newest MAX_BUFFER
- dbg: the 3001st line drops the first
- dbg: 3129 adds cost at most one compaction, not one table.remove per line
- dbg: the raw buffer holds at most MAX_BUFFER + BUFFER_SLACK lines, and compacts in order
- dbg: the status line counts what the readers answer, not the raw array
- dbg: the sink routes the first arg as the [tag] and every vararg through safeToString
- dbg: the sink is a no-op, and does no work at all, when logging is off
- dbg: the sink is dot-callable, because host call sites bind it bare
- dbg: the sink survives a format the stringified args cannot satisfy
- dbg: an ordinary format is NOT routed through the fallback
- dbg: SetEnabled writes the flag through the host, not into the library
- dbg: SetEnabled normalizes a truthy value to a boolean
- dbg: enabling acks in green, brackets the session, then adds the [Init] summary
- dbg: disabling acks in red and the bracket line still lands after the flag flips
- dbg: disabling adds no [Init] summary
- dbg: a host with no initSummary gets the bracket line and nothing else
- dbg: the header toggle click flips the flag through SetEnabled
- dbg: Show builds and shows; Hide and IsShown never build
- dbg: Toggle builds the window on its first call
- dbg: showing and hiding the console tells the host
- dbg: two instances own separate buffers and separate frames
- dbg: the copy text is the whole buffer, in order, newline-joined
- dbg: Add sends the COLORED form to the console and the plain one to the buffer
- dbg: the window degrades to nothing when CreateFrame is unavailable
- dbg: ConsoleCheckbox get reflects window visibility, not the logging flag
- dbg: ConsoleCheckbox set shows and hides without touching the logging flag
- dbg: the ConsoleCheckbox tooltip names the host's own slash command
- dbg: a host with no slash command gets a tooltip that does not mention one
- dbg: New requires a name, a title, a font and an isEnabled/setEnabled pair
- dbg: a host that overrides a string gets its own wording
- dbg: DebugLog re-exports Core's close button so a host has one factory, not two
- dbg: Add renders a secret message as the sentinel
- an L whose metatable synthesizes every key does NOT mask the module's own strings
- a REAL entry in an L that also has a fallback still overrides
- a plain L table overrides exactly as before
- dbg: with no makeCloseButton, BOTH windows close with Core's x
- dbg: the default chrome IS the Ka0s window edge, on both windows
- dbg: a host can supply its own skin function, for both windows
- dbg: the host's skin function runs AFTER the Hide and the Esc wiring
- dbg: a host that supplies no skin function still gets the library's own
- dbg: a host can supply its own close-button factory, for both windows
- dbg: the host's close button actually closes the window
- dbg: a close-button factory returning nil is survivable, as Core's own is
- dbg: the title-bar offsets are derived from the close button's width
- dbg: with addonName the title bar draws icons, and they are narrower than the words
- dbg: an icon control's tooltip opens above it, never under it on the log
- dbg: the close button is told the addon name too, not just copy and clear
- dbg: the library's own close forwarder passes the name through to Core
- dbg: no addonName is the minor-8 title bar, word for word
- dbg: an addonName the art does not answer for falls back to words
- dbg: a wider host close button pushes settings, minimize, Clear and Copy out of its way
- dbg: a close button with no measurable width falls back to the library's own
- dbg: with no close button at all the settings mark takes the corner
- dbg: the copy window is built by Widgets.CopyWindow, not by this file
- dbg: the converged copy window keeps its named scroll frame
- dbg: the converged copy window keeps its global frame name
- dbg: the copy window still shows the whole buffer, in order
- dbg: the copy window re-anchors to the console instead of a fixed center

### test_debuglog_coreskew.lua (2)

- dbg: a newer Core loading after DebugLog supplies the console's close button
- dbg: an instance built after the upgrade draws the newer Core's button

### test_debuglog_copytiming.lua (10)

- dbgtime: TIME_COPY is off at load, and the timing line's text is published in STRINGS
- dbgtime: with TIME_COPY off, ShowCopy reads no clock, queues nothing and prints nothing
- dbgtime: with TIME_COPY on, the next frame prints one exact timing line through emit
- dbgtime: the timing line never lands in the buffer it measures
- dbgtime: the timed open hands the window exactly CopyText, as the untimed one does
- dbgtime: the line counts the kept lines, not the raw array past the cap
- dbgtime: with no debugprofilestop, TIME_COPY opens the window untimed and prints nothing
- dbgtime: with no C_Timer, TIME_COPY opens the window untimed and prints nothing
- dbgtime: BUFFER_SLACK is published, and is 128 at minor 14
- dbgtime: Add reads BUFFER_SLACK at call time, like MAX_BUFFER

### test_debuglog_diagnostics.lua (47)

- diag: the caps are pinned as literals, and the file registers under the major
- diag: both markers carry the brand, and the end marker counts every line
- diag: with no brandName the markers name the title
- diag: the identity header names the host, the client, the flags and the running minors
- diag: the running-minors header covers every major tests/majors.lua ships
- diag: a combat read that raises prints unreadable and costs nothing else
- diag: an initSummary that raises prints unreadable and the header still follows
- diag: BuildDiagnostics writes nothing
- diag: the report appends, and the trace before it survives
- diag: the report never calls Clear
- diag: a run with logging off turns it on first, through the one seam
- diag: opted out, the report is ungated: it lands with logging off and leaves it off
- diag: only false opts out; true turns logging on like the default
- diag: with logging already on, the run writes no second enable line
- diag: a run never turns logging off, opted out or not
- diag: RunDiagnostics prints one chat line with the count and returns it
- diag: the chat line is the host's when L overrides it
- diag: RunDiagnostics shows a hidden console
- diag: the report repaints once, not once per line
- diag: sections are asked for at run time, so one added after New still reports
- diag: spec.sections replaces the host's list
- diag: a raising section costs exactly one line, and the next section still runs
- diag: a raising section list costs one line
- diag: an over-cap report keeps two lines for the truncated line and the end marker
- diag: the cap is clamped a hundred lines below the buffer
- diag: an uncapped report writes no truncated line
- diag: a per-list cap sets the flag the truncated line reports
- diag: a list under its own cap is written whole and sets nothing
- diag: out:add strips color, texture, atlas and hyperlink escapes
- diag: out:escape doubles the pipe, and the doubled pipe survives the strip
- diag: a secret value goes through safeToString and does not raise
- diag: out:readable refuses what the client calls secret
- diag: out:joined wraps at 200 characters and writes `lead -` for nothing
- diag: out:section nests a pcall of its own
- diag: out:nonDefaults prints what differs, skips session-only and hidden rows
- diag: DebugVerb runs the report for `diagnostics`, in any case
- diag: DebugVerb sets the flag for on and off
- diag: DebugVerb answers false for anything else and writes no report
- diag: the three instance members a consumer's DebugLog stub must carry
- diag: without the secondary file an instance has no report methods
- diag link: the console draws it when the instance has RunDiagnostics
- diag link: its label is a module string the host's L overrides
- diag link: not drawn when the diagnostics file did not install the report
- diag link: anchored to the right edge of the Debug On/Off label, with a gap
- diag link: gray at rest, orange under the pointer, gray again after
- diag link: a click runs the report with logging off, and turns it on first
- diag link: opted out, a click writes the report and leaves logging off

### test_debuglog_gates.lua (20)

- gates: the file registers under the major, paired on the live shell, with its bound pinned
- onClear: absent, Clear empties the buffer and writes nothing (the silent default)
- onClear: a non-function field is ignored, as every optional descriptor field is
- onClear: called once per Clear, after the buffer is empty, and its own line lands
- onClear: a raising hook costs one line, not the Clear
- onClear: not called by turning logging on or off
- DebugOnce: the first call per key writes, formatted as D.Debug formats, and the rest do not
- DebugOnce: logging off writes nothing, remembers nothing and builds nothing
- DebugOnce: Clear re-arms every key
- DebugOnce: turning logging on re-arms every key
- DebugChanged: writes the first line, holds a repeat, and writes a change
- DebugChanged: keys are independent, and a new tag is a change
- DebugChanged: logging off writes nothing, remembers nothing and builds nothing
- DebugChanged: Clear and turning logging on both re-arm it
- DebugForget: re-arms one key in both gates and leaves the others
- gates: a nil key is a key of its own, not a raise
- gates: past GATE_MAX_KEYS keys the memory is wiped rather than grown
- gates: plain functions, bound bare as hosts bind D.Debug
- gates: secret-safe, and an unsatisfiable format still lands as D.Debug's does
- gates: an instance built without DebugLogGates.lua has no gates, and onClear still fires

### test_debuglog_unchanged.lua (7)

- unchanged: DebugLogGates minor 2 and the suffix format exported
- unchanged: the line after held passes carries the count, and compares without it
- unchanged: counts are per key
- unchanged: Clear, turning logging on and DebugForget start the count again
- unchanged: logging off counts nothing and builds nothing
- unchanged: absent, DebugChanged writes exactly as at minor 1
- unchanged: DebugOnce is untouched by the option

### test_debuglog_descriptor.lua (7)

- dbg descriptor: a non-table descriptor is refused like an empty one, naming the first field
- dbg descriptor: fontSize defaults to 10 and a non-number reads as absent
- dbg descriptor: an empty slash is no slash, so the tooltip names none
- dbg descriptor: an L that is not a table reads as absent
- dbg descriptor: with no print the acknowledgment reaches DEFAULT_CHAT_FRAME
- dbg descriptor: a safeToString that is not a function falls back to Core's
- dbg descriptor: a skin that is not a table falls back to Core.SKIN, and a table is handed on

### test_debuglog_plain.lua (10)

- plain: a colored message reaches the view as given and the buffer stripped
- plain: an escaped pipe survives the strip
- plain: a hyperlink keeps its text, and textures, atlases and keys go
- plain: |n becomes a space and a raw newline is kept
- plain: a line with no pipe is byte for byte what FormatPlain makes
- plain: the gated sink's lines are plain in the buffer too
- plain: Clear wipes the view entries with the buffer
- plain: compaction keeps the view entries beside their lines
- plain: a skin switch rebuilds an owned console's log with each message's colors
- plain: a view entry that no longer matches its line is not used

### test_debuglog_report.lua (31)

- report: the pointer string is pinned, and Report and Serialize are on every instance
- report: lands with logging off, under its tag, after a /<slash> <title> header
- report: never turns logging off either, and never clears the console
- report: with no slash the header is the title alone
- report: a tag that is not a string reports as [Report]
- report: reveals a hidden console and leaves a shown one shown
- report: prints exactly one pointer line, naming the title and counting the header
- report: the pointer is the host's through d.L
- report: repaints once, not once per line
- report: a body that writes nothing writes no report, prints nothing and opens nothing
- report: a body that is not a function writes nothing
- report: a raising body writes what it collected and one failure line, and still points
- report: a body that raises before writing still reports the failure
- report: a secret body line renders the sentinel and raises nothing
- report: capped at the diagnostics cap, with one truncated line
- report: a capped raising body keeps its failure line
- serialize: sorts keys, indents nested tables and marks a cycle (ConsumableMaster's case)
- serialize: writes nothing to the console or to chat
- serialize: a table shared by two branches renders under both
- serialize: numbers first, then strings, then every other key; odd strings bracketed
- serialize: a scalar, an empty table and an indent of the caller's
- serialize: a huge table stops at the line cap and says so
- serialize: nesting past the depth cap reads {...}
- serialize: sort = false walks the table in its own order
- serialize: a secret value or table renders the sentinel and is never inspected
- serialize: a secret key renders the sentinel, sorted after every readable key
- serialize: a probe that raises counts as a secret
- serialize: a concat-hostile table is walked rawly and raises nothing
- serialize: a raise inside the walk keeps the lines so far and says it failed
- serialize: the instance's stringifier renders the values, the library's renders them bare
- serialize: composes with a report's out

### test_debuglog_report_step.lua (21)

- report step: the sync and step line counts, and the fill's members
- report step: without stepReports a long report writes in the caller's frame
- report step: a report of REPORT_SYNC_LINES lines writes in the caller's frame
- report step: a long report writes its header now and the rest a step a frame, in order
- report step: a step stops at its budget of clock
- report step: the status line says how many lines are still to come
- report step: a step that lands in combat still writes
- report step: a step under a hold waits for the next frame
- report step: a report made while another fills waits behind it, even a short one
- report step: CancelReport (the stand-down) stops the fill and says so in one line
- report step: Clear drops the fill silently
- report step: Copy writes the rest first, so it carries the whole report
- report step: the diagnostics report queues behind a report that is filling
- report step: without stepReports the diagnostics report flushes a filling one first, as before
- report step: a long diagnostics report writes its first line now and the rest over several frames
- report step: without stepReports a long diagnostics report writes in the verb's frame
- report step: a short diagnostics report writes in the verb's frame even when opted in
- report step: a diagnostics run that turns logging on writes the enable line before the report
- report step: Copy during a diagnostics fill carries the whole report
- report step: with no timer to step on, a long report writes in the caller's frame
- report step: a refused report (no body) still writes nothing and queues nothing

### test_debuglog_footer.lua (7)

- debuglog footer: the status line is one W.Footer on the console, with no owner and no left text
- debuglog footer: the shell's UpdateStatus writes the footer's counter
- debuglog footer: the log and its scrollbar end 4 px above the footer
- debuglog footer: the counter keeps the descriptor's mono face, owned or not, across a switch
- debuglog footer: the counter is drawn in text.muted, where it drew log.count
- debuglog footer: an owned console's hairline follows its skin through S.Divider
- debuglog footer: a Widgets without Footer builds a console with no status line, and it still logs

### test_debuglog_fold.lua (12)

- console fold: the console builds at 700 x 344 with its log, scrollbar, footer and grip shown
- console fold: the copy window carries no minimize mark (D7)
- console fold: the sim step panel carries no minimize mark (D9)
- console fold: the minimize mark sits inward of settings, Copy | Clear | minimize | settings | close
- console fold: a click folds the console to its title bar and hides the log, scrollbar, footer and grip
- console fold: an expand gives back the height the fold left and shows everything again
- console fold: a fold never writes the size it does not own (no SetSize, no saved size)
- console fold: the folded state is the session's, kept across a hide and a show
- console fold: a fold keeps the title bar where it is, pinning the window by its top-left
- console fold: with no readable position the click still folds and anchors nothing
- console fold: it folds in combat, since the console has no secure children
- console fold: without Widgets' Fold the console is today's window, with no mark

### test_debuglog_timing.lua (11)

- timing: the file registers under the major, paired on the live shell, with the owner's budgets
- timing: one line with the parts, the heap and (first) on the label's first open
- timing: an open or a transition over its budget says so
- timing: a second Done writes nothing and answers nil
- timing: logging off writes no line but the counts are kept
- timing: with no debugprofilestop the line says no clock and only the count is kept
- timing: Timings keeps first, last, largest and the count per label, sorted by label
- timing: TimingSection writes one report line per label, or says there were none
- timing: the watch runs only while wanted and logging is on, following SetEnabled
- timing: a long frame names the host's last work and a collector run
- timing: a Done is noted as the host's last work

### test_resize_windows.lua (23)

- resize console: the default size is still 700 x 344
- resize console: it has a grip and bounds that keep the title bar's controls clear
- resize console: the icon controls are narrower, and so is the minimum
- resize console: the Diagnostics link widens the left group, and the minimum grows
- resize console: a resize resyncs the scrollbar and the line counter, and keeps the buffer
- resize console: the line counter sits clear of the grip
- resize console: the size survives a hide and a show
- resize console: two hosts' consoles resize independently
- resize console: with no MakeResizable in Core it is today's fixed window
- resize copy: a copy window opens at its descriptor's size
- resize copy: it has a grip and a minimum on both axes
- resize copy: the scroll bar's down button sits above the grip
- resize copy: a window declared smaller than the minimum is its own minimum
- resize copy: the edit box width tracks a resize
- resize copy: the size, and the edit box's width, survive a hide and a show
- resize copy: two named copy windows resize independently
- resize copy: the debug console's copy window resizes too
- resize copy: with no MakeResizable in Core it is today's fixed window
- resize panel: the panel opens at today's computed size
- resize panel: width only, with today's width the minimum
- resize panel: a resize stretches every step row
- resize panel: the width survives a hide and a show
- resize panel: with no MakeResizable in Core it is today's fixed panel

### test_tool_windows_layering.lua (8)

- tool windows: the console, the perf panel and the sim panel are DIALOG, toplevel and clamped
- tool windows: the console's copy window is FULLSCREEN and not toplevel
- tool windows: showing each window raises a shown StaticPopup once and a hidden one never
- tool windows: with no StaticPopup globals nothing is raised and nothing errors
- tool windows: an erroring Raise on a popup is swallowed
- core: RaiseStaticPopups answers the count raised and honors STATICPOPUP_NUMDIALOGS
- core: RaiseStaticPopups never shows, hides or re-stratas a popup
- tool windows: with no RaiseStaticPopups in Core the three windows build and show

### test_tool_windows_skin.lua (20)

- tool windows skin: without a registered owner each window is the previous minors' paint
- tool windows skin: an unregistered console logs Ka0s Default's colored line, as before
- tool windows skin: a registered owner's console paints from its skin
- tool windows skin: an owned console logs in its skin's colors and re-colors the log on a switch
- tool windows skin: a skin switch repaints the console, and Ka0s Default is today's paint
- tool windows skin: an owned console's copy window wears the owner's skin
- tool windows skin: a host's own skin or applySkin keeps the console out of the owner's skin
- tool windows skin: two owners' consoles stay isolated
- tool windows skin: a registered owner's perf panel paints its window and step colors
- tool windows skin: an owned perf panel on Ka0s Default draws the constants
- tool windows skin: a registered owner's sim panel paints its window, rows and buttons
- tool windows skin: an owned sim panel on Ka0s Default draws the constants
- tool windows skin: an owner-less sim panel's tooltip keeps its literals
- tool windows skin: an owned sim panel's tooltip takes gtip.title and gtip.value, Ignore panel or not
- tool windows skin: under Ka0s Default the sim key column is gtip.title's gold, the rest white
- tool windows skin: Ka0s Default's tool-window tokens are the constants the windows drew
- tool windows skin: every skin's tool-window text reads on its own window
- tool windows skin: the close X rests in icon.tint in every skin, its hover a red of its own
- tool windows skin: every skin's title-bar controls rest in icon.tint and hover text.link, the close close.hot
- tool windows skin: an unowned console's title bar is Ka0s Default's icon.tint, text.link and close.hot

### test_tool_windows_scope.lua (10)

- tool windows scope: an owned console's labels take the skin's face and obey Ignore fonts
- tool windows scope: an owned perf panel's step and command columns take the skin's face
- tool windows scope: an owned sim panel's rows and button labels take the skin's face
- tool windows scope: the console's Diagnostics link is measured in the face it wears
- tool windows scope: an owned sim panel's dropdowns wear its skin
- tool windows scope: an owner-less sim panel's dropdowns are built as before
- tool windows scope: MakeResizable's owner tints the grip with icon.grip, live
- tool windows scope: a grip without a registered owner is drawn as before
- tool windows scope: every library window passes its owner to its grip
- tool windows scope: icon.grip is the client's art in Ka0s Default and WoW Default, icon.tint elsewhere

### test_tool_scale_windows.lua (18)

- tool windows scale: the console opens where it did, at 1, 2 and 0.5
- tool windows scale: a console shown again takes a scale changed with no refresh
- tool windows scale: a console folded at 1.5 pins its top-left in its own units
- tool windows scale: the copy window is scaled and stays centered on its opener
- tool windows scale: the export dialog multiplies the host's scale by the tool scale
- tool windows scale: the export dialog with no host scale leaves onShow the last word
- tool windows scale: the export dialog stays anchored to its opener
- tool windows scale: the performance panel opens where it did
- tool windows scale: the step panel's first build and its float are the same place
- tool windows scale: a docked step panel keeps the 8 px gap
- tool windows scale: a docked step panel stays on its anchor at a scale no float holds
- tool windows scale: the dock side is worked out in UIParent units
- tool windows scale: a step panel dragged at 1 and shown at 2 is where it was dropped
- tool windows scale: a dragged step panel remembers where a live change left it
- tool windows scale: a live change to a docked step panel stores no point
- tool windows scale: the icon browser is scaled, and its full-screen catcher is not
- tool windows scale: the skin picker's center stays 75% of the way up the screen
- tool windows scale: windows over a Widgets without the helper open as they did

### test_slash.lua (77)

- sl: an empty message runs the host's config verb (minor 11), printing no help
- sl: whitespace-only input is treated as empty
- sl: a host with no config verb still gets the help index for an empty message
- sl: `help` prints the help index
- sl: an unknown verb names it, then prints the help index
- sl: the verb is lowercased but the argument keeps its case
- sl: an alias is rewritten to its target verb
- sl: a handler receives the rest of the line, not the verb
- sl: New requires a slash prefix and a commands table
- sl: a help row is gold command, single-spaced em dash, white description
- sl: HelpRows indents for chat; LandingRows does not
- sl: help rows name each verb with the host's own slash prefix
- sl: the help header carries the version and the chat alias
- sl: a host with no chat alias gets a header without the alias clause
- sl: no rendered line ends in a colon
- sl: FormatKV is a gold key, ' = ', a white value, and no trailing colon
- sl: FormatValue renders every schema type the library knows
- sl: a color channel the stored table omits falls back per channel, alpha to 1 and RGB to 0
- sl: a number row with no fmt renders bare
- sl: a row whose value does not fit its declared type falls through to the generic renderer
- sl: FormatValue renders a secret as the sentinel on every formatting branch
- sl: FormatValue reads a POSITIONAL color as well as a named-key one
- sl: a positional color with a secret component still renders the sentinel
- sl: a host color codec round-trips through set and its echo
- sl: CliReset's echo uses the host color codec too
- sl: a guarded FormatValue still survives the FormatKV string.format around it
- sl: SplitVerb lowercases the verb and preserves the remainder's case
- sl: SplitVerb keeps the remainder's internal spacing
- sl: SplitVerb answers two empty strings for empty and nil input
- sl: SplitVerb answers an empty remainder for a bare verb
- sl: FindCommand returns the whole triple for a matching name
- sl: FindCommand compares verbatim and answers nil for a miss
- sl: FindCommand answers nil rather than raising on a missing list
- sl: CommandRows renders one row per entry through the shared formatter
- sl: CommandRows defaults to no indent and applies the one it is given
- sl: CommandRows answers an empty list rather than raising on a missing table
- sl: HelpRows and LandingRows render through CommandRows
- sl: list groups rows under the host's own group keys, indented
- sl: the list keeps its own colors — green header, azure group headings
- sl: list says so when nothing is registered
- sl: get echoes the canonical path and the stored value
- sl: a stored false renders as false, not as nil
- sl: get with no path prints usage; an unknown path says so
- sl: set writes through the host and echoes what was STORED, not what was typed
- sl: set with no path points at the list verb
- sl: a rejected value is not written, and the reason is a second, indented line
- sl: set accepts a value made of several tokens
- sl: reset restores one setting to its default
- sl: reset leaves every other setting alone
- sl: reset with no path prints usage; an unknown path says so
- sl: reset does not lowercase its argument
- sl: resetall applies every row's default
- sl: resetall brackets its walk, and acknowledges after the bracket closes
- sl: a row that raises inside resetall still closes the bracket; the error propagates and nothing is acknowledged
- sl: resetall with no applyDefault still brackets, and counts zero rows written
- sl: resetall hands bulkEnd an info whose profileReset is false, and the host logs [Set] reset all: N rows
- sl: resetall with NO bracket is minor 7's walk — an error escapes with its own stack
- sl: version prints one line and nothing else
- sl: the annotator fires on list, get and set — and on nothing else
- sl: the annotation follows the colored pair rather than interrupting it
- sl: with no annotator set, nothing is appended
- sl: Slash refuses to register without Core
- sl: an L whose metatable synthesizes every key does NOT mask the module's strings
- sl: a REAL entry in an L that also has a fallback still overrides
- sl: a plain L table overrides exactly as before
- slash: a host can supply its own value formatter for a type the library does not know
- slash: the format hook reaches the get, set and reset echoes too
- slash: a host with no format hook renders exactly as it always did
- slash: the format hook takes precedence over the color codec, and gets the raw stored value
- slash: format beats colorDecode at the get, set and reset echoes, and colorEncode still runs
- sl: New refuses a non-table descriptor, an empty slash and non-table commands, in its own words
- sl: with no print the dispatcher writes to DEFAULT_CHAT_FRAME
- sl: with no groupKey the list groups rows by page, and a row with none under 'settings'
- sl: an L, aliases or liveVerbs that is not a table, and a parse that is not a function, read as absent
- sl: /list skips a note row, and a group holding only notes prints no heading
- sl: a schema of notes alone lists as empty
- sl: resetall never hands a note to the host's applyDefault

### test_slash_parse.lua (33)

- sl: ParseBool accepts the same eight words the error string advertises
- sl: ParseBool answers nil, never false, for a non-boolean word
- sl: booleans accept the whole human vocabulary
- sl: a junk boolean is rejected and the accepted words are listed
- sl: a number is clamped to the row's range rather than rejected
- sl: a non-numeric value for a number row is rejected
- sl: a number row refuses nan and infinities with the not-a-number reason
- sl: a finite number still parses, on an unbounded and a bounded row
- sl: a string is validated against its enum, case-sensitively
- sl: an enum declared as an ordered array is offered in declaration order
- sl: an ordered array supplied as a function is evaluated at parse time
- sl: a numeric dropdown rejects an out-of-list value rather than clamping it
- sl: a number row with no values list still clamps to min/max
- sl: a string row with no values list accepts free text
- sl: a free-text string row keeps every word of a multi-word value
- sl: a string enum accepts an entry that contains spaces, in both enum shapes
- sl: a string value is trimmed at both ends before it is stored or validated
- sl: an empty or blank string value is still refused with 'expected a value'
- sl: bool, number and color rows still read tokens exactly as before
- sl: set stores a multi-word free-text value whole, through the dispatcher
- sl: a key SET labels its entries with its keys, not with 'true'
- sl: an enum supplied as a function is evaluated at parse time
- sl: a color parses r g b with an optional alpha
- sl: a color given in 0-255 is rescaled, and all three channels together
- sl: a color missing a channel is rejected with the expected form
- sl: an unknown row type is rejected by name
- sl: the host's L reaches every parse refusal through set
- sl: the host's L reaches the empty-string formatter through get
- sl: a key-echoing L still falls through to the library's parse strings
- sl: ParseValue and FormatValue take an optional resolver, and default to the library's strings
- sl: a host's own parse is handed the instance's resolver as a third argument
- sl: the parser lives in SlashParse.lua at minor 2, paired on the live shell
- sl: a payload without SlashParse.lua loads whole, and set refuses naming the file

### test_slash_disabled.lua (16)

- sl: the refusal line's shape is the collection's, down to the color and the dash
- sl: an absent isEnabled leaves the dispatcher behaving exactly as it did at minor 11
- sl: isEnabled without brandName is refused at New, not rendered as 'nil is disabled'
- sl: a FEATURE verb answers exactly one refusal line and reaches no write seam
- sl: the reserved verbs and the whole schema CLI answer NORMALLY while disabled
- sl: the bare command opens the panel, and a TYPO gets the unknown-command line
- sl: an alias onto a gated verb is refused, and an alias onto a live one is honored
- sl: enable answers normally and is the way back
- sl: disable ECHOES the write rather than refusing, and is idempotent
- sl: help prints the full index with the refusal line under its header, unindented
- sl: help enabled prints no refusal line at all
- sl: liveVerbs defaults to the standard's thirteen reserved verbs and is overridable as DATA
- sl: a disabled host that ships diagnostics runs it, by the default live set (minor 16)
- sl: a reserved verb the host never shipped is not refused, in either state
- sl: the gate is asked per dispatch, so a value that changes mid-session is honored
- sl: the refusal wording is NOT reachable through the locale override

### test_slash_refusal.lua (7)

- sl refusal: a set answering false, err, why prints INVALID and the reason, and no echo
- sl refusal: an err that is not the INVALID line itself is printed indented, before why
- sl refusal: a refusal with no err and no why prints the INVALID line alone
- sl refusal: a set answering true echoes the stored value
- sl refusal: a set answering nothing still echoes, as at minor 14
- sl refusal: CliReset prints NO_DEFAULT when applyDefault answers exactly false
- sl refusal: CliReset echoes when applyDefault answers nil or true

### test_slash_profile.lua (30)

- sl profile: every string is a lib.STRINGS key, worded as the spec gives it
- sl profile: `profile` is neither live while disabled nor added to lib.LIVE_VERBS
- sl profile: bare `profile` lists every profile sorted case-insensitively, current marked
- sl profile: whitespace alone, and an empty pair of quotes, list rather than switch
- sl profile: the list header is colored like the settings list's, and carries no colon
- sl profile: a store that omits the current profile from GetProfiles still lists it
- sl profile: an existing name switches, once, and says so
- sl profile: surrounding double quotes are stripped, and the name inside is trimmed
- sl profile: surrounding single quotes are stripped too
- sl profile: inner spaces are kept, so an unquoted name with a space still switches
- sl profile: only ONE matching pair is stripped; a lone or mismatched quote is part of the name
- sl profile: case is kept — `alt` is not `Alt`, and is refused with a did-you-mean
- sl profile: the current profile answers Already, and SetProfile is not called
- sl profile: an unknown name is refused with the list, and nothing is created
- sl profile: did-you-mean only when exactly one stored name matches case-insensitively
- sl profile: in combat an existing name is refused and SetProfile is not called
- sl profile: combat does not stop the list, Already, or an unknown-name refusal
- sl profile: a client with no InCombatLockdown switches
- sl profile: a host with no `profiles` field prints the unavailable line and nothing else
- sl profile: a `profiles` function answering nil is the same as no field
- sl profile: a store missing any of the three methods is unavailable, and never half-called
- sl profile: the store is asked for at call time, never cached at New
- sl profile: lib.ProfileNames answers the sorted names and the current one
- sl profile: lib.ProfileNames breaks a case-only tie deterministically
- sl profile: lib.ProfileNames on no store, or a store without methods, answers an empty list
- sl profile: ProfileSwitch takes an already-parsed name, keeping its quotes, and answers true on a switch
- sl profile: ProfileSwitch with no store prints the unavailable line and answers false
- sl profile: through OnSlash the name keeps its case and its quotes are stripped
- sl profile: the descriptor's L reaches every profile string
- sl profile: no line any path prints ends in a colon

### test_slash_debug.lua (14)

- sl debug: Slash is at minor 18 or later
- sl debug: the disabled gate refusing a feature verb writes one Cmd line
- sl debug: an unknown verb writes one Cmd line
- sl debug: an unknown verb while disabled is still an unknown verb, not the gate
- sl debug: get's usage and not-found refusals
- sl debug: set's usage, not-found and parse refusals
- sl debug: a write the host's set refuses names the reason
- sl debug: reset's usage, not-found and no-default refusals
- sl debug: the profile verb's refusals, combat included
- sl debug: a command that is answered writes no line
- sl debug: a live verb while disabled writes no line
- sl debug: with no debug passed, every refusal still answers and nothing raises
- sl debug: a non-function debug field is ignored
- sl debug: the chat is byte for byte the same with and without a debug sink

### test_slash_perfheld.lua (9)

- sl perf: Slash is at minor 24 or later and exports PERF_HELD_LINE verbatim
- sl perf: a feature verb under the perf hold alone prints exactly the perf line and writes nothing
- sl perf: both holds taken, the disabled line wins
- sl perf: the live verbs and the schema CLI answer normally under the perf hold
- sl perf: a host that widens liveVerbs to its feature verb keeps it live under the perf hold
- sl perf: the perf hold released, the feature verb acts again (asked at dispatch, never cached)
- sl perf: an absent isPerfHeld leaves the dispatcher as it was at minor 23
- sl perf: isPerfHeld works without isEnabled, and needs no brandName
- sl perf: a host locale's PERF_HELD reaches the line, as every other Slash string

### test_launcher.lua (50)

- launcher: New refuses a descriptor missing name, icon or openSettings
- launcher: a descriptor error names the host's line, not the library's
- launcher: ONE object, of type 'launcher', carrying the host's own icon
- launcher: both registrations use the addon's folder name, and a host may relabel
- launcher: Register is idempotent, so a second call builds no second button
- launcher: IsRegistered is false until BOTH halves are wired
- launcher: the library ALWAYS draws the tooltip, and a host need pass nothing
- launcher: the tooltip title is the label, and the version where one is passed
- launcher: the tooltip's Enabled line is green Yes or red No, read from isEnabled
- launcher: the click hints are fixed, in either state, whatever retired fields are passed
- launcher: every combination of state and status lines draws the fixed shape
- launcher: tooltip Locked and Test mode values are green for Yes/On, red for No/Off
- launcher: the host's tooltip lines are appended ONCE, below the status, above the hints
- launcher: tooltip status is read on EVERY show, never cached
- launcher: a raising tooltip accessor or host hook costs its own line, not the tooltip
- launcher: a tooltip argument with no AddLine is left alone
- launcher: every tooltip string goes through the descriptor's L, rawget-guarded
- launcher: minor 6 is live
- launcher: left-click opens the settings panel, enabled or disabled
- launcher: onClick, leftClickLabel, disabledLine and slash are retired and ignored
- launcher: right-click opens the client's context menu, titled with the label
- launcher: the menu carries one checkbox per supplied toggle, in the one order
- launcher: an accessor without its toggle, or a toggle without its accessor, draws nothing
- launcher: each checkbox shows the state its accessor answers when the menu opens
- launcher: each entry toggles through its host function exactly once
- launcher: while disabled, Enabled stays live and the rest are grayed with the note
- launcher: a grayed entry clicked anyway calls no handler and writes nothing
- launcher: a host with no isEnabled has nothing grayed and no Enabled entry
- launcher: with no MenuUtil, right-click degrades to the settings panel
- launcher: a raising toggle or menu API is reported and never escapes
- launcher: a raising accessor costs its checkmark, not the menu
- launcher: every menu string goes through the descriptor's L, rawget-guarded
- launcher: the host's OWN minimap table is handed to LibDBIcon, never a copy
- launcher: the minimap table is resolved at REGISTER time, not at New
- launcher: IsShown reads LibDBIcon's own `hide` key and inverts it
- launcher: SetShown writes `hide` and drives LibDBIcon's Show / Hide
- launcher: the debug seam reports under the Launcher tag
- launcher: with no LibDataBroker there is no object, and nothing raises
- launcher: with no LibDBIcon the broker plugin still registers; the button does not
- launcher: two Register calls with no LibDBIcon print NO_ICON once
- launcher: STRINGS carry no [LibKa0s] tag, because the host printer adds its own
- launcher: SetShown still records the player's choice where LibDBIcon is absent
- launcher: a descriptor whose minimap answers no table refuses the button and says why
- launcher: a name LibDataBroker already holds takes that object rather than none
- launcher: a host locale overrides a report, and a key-echoing fallback does not
- launcher: with no descriptor print, a report reaches the chat frame
- launcher: Sim mode is a live checkbox that toggles through toggleSim, once
- launcher: Sim mode reads the host's 'window shown or running' and one click closes an idle window (R7-L1)
- launcher: Open settings opens the panel from the menu, enabled or not
- launcher: one Register is one broker object and one minimap button, with no compartment entry (SG-L2)

### test_launcher_skin.lua (8)

- launcher: an owner's tooltip lines take its skin's tokens, and a switch reaches the next show
- launcher: Ka0s Default keeps the tooltip's look to the byte
- launcher: the descriptor's owner names the skin where it is not the folder
- launcher: a host that is no skin owner draws what it drew, call for call
- launcher: a skin that raises leaves the tooltip drawn, and the debug seam hears it
- launcher: the menu ends with Open skin selector for a skin owner that passes openSkinPicker
- launcher: Open skin selector is grayed with the note while the addon is disabled
- launcher: it alone makes a menu, and a host that is no skin owner or passes nothing gets none

### test_launcher_extras.lua (16)

- launcher extras: they sit after Show window and before Open settings, in declared order
- launcher extras: they follow Open skin selector's rule, staying above Open settings
- launcher extras: a host with extras and no toggle still gets them, above Open settings
- launcher extras: no field, or an empty one, leaves the menu exactly as it was
- launcher extras: `checked` makes a checkbox whose tick is asked live; none makes a button
- launcher extras: a click calls the host's onClick once and closes the menu
- launcher extras: gated by default, grayed with the note while disabled, and calling nothing
- launcher extras: `gated = false` stays live while the addon is disabled
- launcher extras: the label is the host's plain string, through no lib.STRINGS key
- launcher extras: a raising onClick is reported as MENU_FAILED, named by its label
- launcher extras: a raising `checked` costs its tick, not the menu
- launcher extras: an entry's `clients` builds it only on those clients
- launcher extras: each malformed field raises at New with a named message
- launcher extras: two well-formed entries register
- launcher extras: the menu reads the list New checked, not a later edit of the host's table
- launcher extras: the instance gains no member

### test_atenable.lua (21)

- atenable: the instance carries DebugAtEnable, with its bound pinned
- atenable: logging on, the line is written at once, formatted as D.Debug formats
- atenable: logging off, nothing is written; turning logging on writes it after the bracket
- atenable: held lines flush in the order they were written
- atenable: the flush is one-shot, a second enable edge does not repeat it
- atenable: an identical line already held is held once
- atenable: past AT_ENABLE_MAX the later lines are dropped, and one line says how many
- atenable: Clear neither drops nor flushes a held line
- atenable: turning logging off does not flush
- atenable: a held line is secret-safe, and an unsatisfiable format still lands
- atenable: plain function, bound bare as hosts bind D.Debug
- atenable: nothing held, turning logging on writes only the bracket (the silent default)
- atenable: an instance built without DebugLogGates.lua has no queue, and enabling still works
- launcher: neither debug nor debugAtEnable passed, Register is silent and does not raise
- launcher: with debugAtEnable, the registration line goes to it, not to debug
- launcher: with debug alone, the registration line goes to debug, as before minor 5
- launcher: a missing minimap table is a state line, held for enable
- launcher: a missing LibDataBroker is a state line, held for enable
- launcher: a missing LibDBIcon is a state line, held for enable
- launcher: event lines (shown / hidden) stay on debug when debugAtEnable is passed
- launcher: end to end, a Register at OnEnable lands the first time logging is turned on

### test_options.lua (57)

- options: the major registers all three of its files
- options: an instance carries the shell, the widget makers and the scroll patch
- options: two instances own separate panel registries
- options: CreatePanel returns a ctx wired to a panel, a body and an empty refresher list
- options: CreatePanel names the panel with the plain title for the category tree
- options: CreatePanel starts the panel hidden and registers it
- options: the header title takes the parent breadcrumb, and isMain opts out
- options: __panelFor finds a registered page by key
- options: SelectTab sets a rendered page's active tab and refreshes
- options: SelectTab refreshes only the target page, not every rendered page
- options: SelectTab reports false for a page that has never been rendered
- options: CreatePanel only DECLARES the Defaults button, never builds it
- options: CreatePanel records no Defaults intent when the page did not ask
- options: EnsureDefaultsButton builds it once, wires the parked handler, then no-ops
- options: EnsureDefaultsButton is a safe no-op without AceGUI and on a nil panel
- options: EnsureDefaultsButton leaves a panel that never wanted one alone
- options: EnsureDefaultsButton survives a vendored copy whose widget makers never attached
- options: RestoreDefaults resets every row on the named page and no other
- options: RestoreDefaults runs the ctx refreshers, and survives one that throws
- options: RestoreDefaults on a page with no rows is a harmless no-op
- options: RestoreDefaults resets a page across EVERY filter value, unlike RenderSchema
- options: RestoreAllDefaults resets every row, then fires the host's afterRestoreAll
- options: with resetProfile supplied, only the sessionOnly rows are walked
- options: resetProfile runs BEFORE afterRestoreAll, which runs before the refresh
- options: the narrowing is applied BEFORE skipRestoreAll is consulted
- options: with NO resetProfile the reset is exactly what it always was
- options: RestoreAllDefaults fires afterRestoreAll BEFORE refreshing the panels
- options: RestoreAllDefaults honors the host's skipRestoreAll veto
- options: LSMValues returns a DEFERRED closure, not a snapshot
- options: LSMValues offers a None placeholder rather than an empty list
- options: EnsureScroll is lazy, created once, and patched
- options: OptionsScroll.lua owns the font preload; without it a show still renders
- options: the scrollbar patch is idempotent
- options: FixScroll disables the bar when the content fits, enables it when it does not
- options: OnRelease restores AceGUI's own FixScroll and clears the marker
- options: CreatePanel stamps the three Blizzard canvas callbacks
- options: OnCommit and OnRefresh are inert and safe to call
- options: OnDefault forwards to a defaultsOnClick parked AFTER CreatePanel
- options: OnDefault and the header Defaults button run the SAME action
- options: a page with no defaults action still has a callable, inert OnDefault
- options: every lib.LAYOUT key is either published on the instance or annotated internal
- options: the published layout scalars are the instance's own, never lib.LAYOUT itself
- options: the landing constants are published on lib.LAYOUT at the promoted values
- options: LANDING_GAP_HEAD and SECTION_BOTTOM_SPACER are the same gap
- options: a host wires the landing body itself, through the buildMain it always had
- options: the shell installs no main renderer of its own, whatever else the descriptor carries
- options: the shell never writes buildMain onto the host's descriptor
- options: a descriptor with no buildMain draws no main body
- options: a disabled bar parks the thumb, dims it, and disables both step buttons
- options: an enabled bar tints the thumb white and enables both step buttons
- options: a state change fires once, not once per FixScroll
- options: a nameless scrollbar resolves no step buttons and still patches
- options: a fresh panel reserves no chrome, so its scroll sits where it always did
- options: reserving chrome pushes the scroll down by exactly that many pixels
- options: reserving chrome AFTER the scroll exists re-anchors the live scroll
- options: ClearScroll leaves the reserved band alone
- options: ClearScroll resets BOTH heading trackers

### test_options_render.lua (28)

- options: RefreshAllPanels runs every registered panel's refreshers, isolating a thrower
- options: registered page builders run in registration order, once, at CreateOptionsPanel
- options: CreateOptionsPanel hands the host the AceGUI it resolved
- options: CreateOptionsPanel says so and returns when AceGUI is missing
- options: the main canvas is registered under the host's brand
- options: the main page's body is deferred to its first OnShow, and built once
- options: a raising page builder costs that page and no other
- options: a page registered after the build is built immediately
- options: SetRenderer draws on first show, and not again
- options: a panel shown during combat is covered, not drawn, and the window is NOT closed
- options: a raising renderer is reported, not propagated
- options: RefreshScalars re-syncs a shown page and flags a hidden one dirty
- options: a dirty hidden page re-renders on its next show
- options: RefreshAllPanels re-renders the page on screen only, a hidden one once on its next show
- options: the two tiers differ — one re-renders, the other only re-syncs
- options: RefreshPanel touches ONE page, on both tiers
- options: a structural refresh of a page on screen keeps its scroll offset
- options: RefreshPanel defers a hidden page to its next show
- options: RefreshPanel ignores a non-ctx rather than raising
- options: a ctx that never went through SetRenderer keeps the old ungated behavior
- options: OpenOptionsPanel REFUSES under combat and does not defer-and-replay
- options: OpenOptionsPanel opens the registered category out of combat
- options: OpenOptionsPanel(pageKey) opens that page's own category, not the landing page
- options: OpenOptionsPanel(pageKey) still refuses in combat and opens nothing
- options: :New refuses a descriptor with no mainPanelName
- options: a host that omits print still sees the combat refusal in the chat frame
- options: CreateOptionsPanel is idempotent in both the category and the refreshers
- options: OpenOptionsPanel is a silent no-op before CreateOptionsPanel has run

### test_options_bulk.lua (11)

- options: RestoreDefaults brackets its page walk — begin, every row, end with the count, then the refresh
- options: RestoreAllDefaults brackets the whole act — rows, afterRestoreAll — and refreshes after the end
- options: with resetProfile the bracket spans the session rows, the profile reset and the hook
- options: a row that raises mid-walk still closes the bracket, then the error propagates
- options: the bracket closes when afterRestoreAll or bulkBegin itself raises
- options: either half of the bracket works alone
- options: a host mutes its seam's [Set] inside the bracket and logs ONE line — the documented worked example, a page reset
- options: a profile-reset RestoreAllDefaults is ONE line, the profile handler's — bulkEnd's info says so and the host adds nothing
- options: without resetProfile, RestoreAllDefaults' info.profileReset is false and the host logs [Set] reset all: N rows, N the rows actually written
- options: a resetProfile that raises leaves info.profileReset false and hands bulkEnd the error
- options: with NO bracket the walk is exactly minor 15's — same calls, same order, and an error escapes with its own stack

### test_options_fontpreload.lua (20)

- fontpreload: a host that does not opt in queues nothing; its first show starts the pass
- fontpreload: lib:New queues the preload on the idle queue and loads nothing
- fontpreload: the idle moment loads every face, stepped, with no panel shown
- fontpreload: a step spends about the stepper's budget, at least one face
- fontpreload: a step with no clock tries four faces
- fontpreload: in combat the stepped preload waits for combat's end
- fontpreload: a show before the idle moment loads nothing in its frame, then each path once
- fontpreload: a show while the idle pass runs starts nothing new and loads nothing
- fontpreload: once the pass is done a show walks in one go and loads only what is new
- fontpreload: the strings live on one shown, full-alpha frame parented to UIParent
- fontpreload: a second show, and a second host's panel, load nothing new
- fontpreload: a font registered after the preload is loaded when it registers
- fontpreload: no LibSharedMedia is no error and creates nothing
- fontpreload: no CreateFrame is no error, and the next show can still load
- fontpreload: a SetFont that raises costs that face and nothing else
- fontpreload: a show locked for combat starts nothing; the next show does
- fontpreload: a page with no renderer starts the preload on its show too
- fontpreload: the main page starts it on its first show, with a buildMain and without
- fontpreload: with no stepper the show loads in one go, as minor 13 did
- fontpreload: __LoadFace loads one face once, and the pass then skips it

### test_options_widgets.lua (55)

- widgets: the cross-slice layout constants are published on the instance
- widgets: a bool row renders a CheckBox labeled and seeded from the schema
- widgets: clicking a checkbox writes through the descriptor's set
- widgets: a checkbox registers a refresher that re-reads after an external change
- widgets: every widget gets tooltip callbacks wired from the schema desc
- widgets: relativeWidth is applied when given, full width otherwise
- widgets: SessionCheckbox reads and writes the caller's get/set, never the store
- widgets: a number row renders a Slider carrying the schema's range and step
- widgets: a slider falls back to the row default when the stored value is not a number
- widgets: releasing a slider snaps the value to the row's step
- widgets: slider snapping is relative to the row's min, not to zero
- widgets: a slider's box puts junk back to the value on Enter and on focus loss
- widgets: the box hook is set once per pooled box and acts only for the library's widget
- widgets: a string row with values renders a Dropdown, sorted alphabetically by default
- widgets: a row with explicit `sorting` keeps that order instead of alphabetizing
- widgets: a dropdown falls back to a plain Dropdown when its dialogControl is unregistered
- widgets: a dropdown uses its dialogControl widget when that IS registered
- widgets: a dropdown writes the chosen value, and its refresher re-applies the LIST
- widgets: a dropdown built from an ordered array keeps declaration order
- widgets: a key set labels its entries with its keys, not with 'true'
- widgets: the dropdown's options and the CLI's allowed values agree, in both shapes
- widgets: a color row opts OUT of alpha by declaring it, and cannot before
- widgets: a tooltip body comes from `tooltip`, with `desc` still accepted
- widgets: a slider does not commit on drag by default
- widgets: sliderCommit = 'change' commits on drag, throttled, last value wins
- widgets: commitOn on a row overrides the descriptor default, both ways
- widgets: a string row asking for an EditBox gets one, not a dropdown
- widgets: an edit box commits on OnEnterPressed and re-reads on refresh
- widgets: a color row renders a ColorPicker seeded through the descriptor's codec
- widgets: a color picker substitutes 1s for a missing or corrupt stored color
- widgets: the color codec is the descriptor's, so an array-storing host is not translated
- widgets: disabledIf grays the swatch out while its sibling toggle is on
- widgets: a function disabledIf disables every maker and is re-evaluated on refresh
- widgets: a path disabledIf disables every maker while that setting is on
- widgets: a row with no disabledIf never has its disabled state touched
- widgets: a disabledIf predicate that raises leaves the row drawn and enabled
- widgets: RenderRows opts.disabled disables every widget it draws, after-group ones included
- widgets: a disabled render's flag never leaks into a later render or into its refresh
- widgets: a render nested inside a disabled render inherits the disable
- widgets: an afterGroup hook that raises still propagates, and the flag is cleared
- widgets: OnValueConfirmed commits immediately — cancel must not wait on the throttle
- widgets: OnValueChanged throttles a drag to ONE timer and commits the LAST value
- widgets: a color drag does NOT refresh every panel
- widgets: every other maker's write DOES refresh every panel
- widgets: RenderField dispatches each schema type to its widget
- widgets: RenderField returns nil for an unrecognized type instead of erroring
- widgets: RenderField adds the widget to the parent it was given
- widgets: a number row carrying a values list renders as a Dropdown, not a Slider
- widgets: the numeric dropdown lists its entries with their own labels
- widgets: the numeric dropdown seeds the STORED number, not a stringified copy
- widgets: choosing an entry writes the number through the host's set
- widgets: a number row with NO values list still renders as a Slider
- widgets: a number row whose values function answers empty falls back to a Slider
- widgets: a string row with no values and no dialogControl prints once and still renders
- widgets: a values-backed row that is momentarily empty does NOT warn

### test_options_choicegrid.lua (22)

- widgets: ChoiceGrid draws a heading, a header line and one line per row
- widgets: ChoiceGrid draws skipRender rows, and a custom label header
- widgets: ChoiceGrid lights the cell holding the stored value and only that one
- widgets: a ChoiceGrid click writes the column value and re-syncs the whole line
- widgets: clicking the lit ChoiceGrid cell keeps it lit and writes nothing
- widgets: a ChoiceGrid value outside the columns lights no cell
- widgets: ChoiceGrid radios re-read the store when the refreshers run
- widgets: ChoiceGrid reads and writes a path-less row through its own get/set
- widgets: ChoiceGrid cells are ordinary checkboxes, never radios and never painted
- widgets: a CheckBox recycled after a ChoiceGrid comes back with an untinted check (G-2)
- widgets: ChoiceGrid disables a row's cells by its disabledIf
- widgets: a ChoiceGrid drawn inside a disabled render is disabled with it
- widgets: ChoiceGrid spec.disabled disables every cell for the call only
- widgets: a ChoiceGrid label carries the row's tooltip
- widgets: a ChoiceGrid row that raises costs its own line, not the grid
- widgets: ChoiceGrid with no AceGUI draws nothing
- widgets: an extraColumn draws a header cell and a clickable per-row link, wired to onClick
- widgets: an extraColumn's nil cell draws a blank of the same width, so rows stay aligned
- widgets: an extraColumn cell that raises costs only that cell, not the line or the grid
- widgets: an extraColumn cell with a non-function onClick draws without wiring a handler
- widgets: an extraColumn narrows the label column, and the line still fits one Flow row
- widgets: with no extraColumn, ChoiceGrid's line shape is unchanged

### test_options_flow.lua (54)

- widgets: a raising row costs that row and no other
- widgets: RenderGrid lays arbitrary items out two per row
- widgets: RenderGrid gives a wide item its own full-width row
- widgets: RenderGrid guards each item the way RenderRows guards each row
- widgets: RenderGrid's default gap is one ROW_VSPACER after every flushed and every wide row
- widgets: RenderGrid draws into a host-owned parent and leaves the page scroll alone
- widgets: RenderGrid's opts.gap: false and 0 draw no spacer, a number sets its height
- widgets: a wide RenderGrid item that raised leaves no blank row and no gap
- widgets: a RenderGrid make that answers false drew nothing and takes no row or cell
- widgets: RenderGrid does not lay out; the caller calls DoLayout after its last render
- widgets: RenderSchema pairs widgets two-to-a-row inside full-width Flow groups
- widgets: a `solo` row is rendered alone on its own line
- widgets: a `solo` row flushes the row in progress rather than joining it
- widgets: a `skipRender` row is left to the host and never drawn
- widgets: RenderRows emits one Heading per group, in first-seen order
- widgets: a group's heading lands BELOW the previous group's tail row, not above it
- widgets: an afterGroup callback fires exactly once, after its group's last row
- widgets: an afterGroup callback runs with its group's tail row already on the page
- widgets: an afterGroup hook fires for a group's FIRST run only, when the group recurs
- widgets: a pairWith partner attaches to the named row, is one-shot, and stays 50/50
- widgets: a pairWith partner declines a row it would make three-wide
- widgets: RenderRows leaves the caller's afterGroup / pairWith tables intact
- widgets: RenderRows runs a layout pass at the end
- widgets: Section emits a full-width Heading and tracks the group
- widgets: ClearScroll releases the children AND resets ctx.refreshers
- widgets: ClearScroll reassigns ctx.refreshers rather than wiping it in place
- widgets: InlineButtonPair lays two inset buttons into one Flow row and pcalls the click
- widgets: InlineButtonPair tolerates a missing second spec
- widgets: InlineButtonPair reports a handler-less button once, and draws it anyway
- widgets: a tabbed page draws ONLY the active group's rows
- widgets: a tabbed page draws no section heading -- the tab IS the heading
- widgets: a tabbed page falls back to the untabbed render when OptionsTabs.lua is absent
- widgets: the tab half draws its banner without the widget half's tooltip attacher
- widgets: an UNtabbed page still draws its headings
- widgets: clicking a tab clears the scroll and renders the new group
- widgets: the active tab survives a re-render, and heals when its group disappears
- widgets: a one-group page draws a ONE-TAB strip
- widgets: a page whose rows carry no group renders untabbed AND says so
- widgets: a host that omits print still sees NO_GROUPS in the chat frame
- widgets: with no AceGUI a tabbed page reports no tabs and draws nothing
- widgets: a subgroup draws a heading INSIDE a tab, where the group's own is suppressed
- widgets: a subgroup repeated under a SECOND group draws again
- widgets: the pending line is flushed before a subsection heading
- widgets: an UNTABBED page draws its group heading AND its subgroup headings
- widgets: a `wide` row renders at FULL width, alone, with the lines around it flushed
- widgets: `startsLine` flushes a half-full line so a declared pair cannot be split
- widgets: `startsLine` on a line that is already empty costs nothing
- widgets: InlineButtonPair with no right-hand button draws one, at the pair's width
- flow: a no-subgroup row after a subsection is reported once, and still drawn under it
- flow: a leading no-subgroup row before the first subsection is not reported
- flow: a no-subgroup row opening a new group is not reported
- flow: skipRender and shownWhen-hidden rows with no subgroup are not reported
- flow: two strays in one group are one report per render, and a second render reports again
- flow: OptionsFlow is at minor 4 or later

### test_options_flow_seams.lua (17)

- seams: beforeGroup runs ahead of its group's heading, with the last group flushed
- seams: beforeGroup fires under noHeadings, and once per render when a group recurs
- seams: a beforeGroup hook is disabled with the page it draws on
- seams: afterSubgroup runs after its block's tail row, before the next heading
- seams: afterSubgroup closes on the page's last row and comes before afterGroup
- seams: a subgroup name shared by two groups closes in each, naming the group
- seams: a block that recurs in one group closes once, and no hook means no flush
- seams: RenderSchema takes the same opts
- seams: RenderTabbedSchema hands both seams to the flow, on a tab click too
- seams: a note row draws dim, at full width, on a line of its own
- seams: a note in RenderGrid and in RenderField draws too, and adds no refresher
- seams: a note counts for no pairWith and no line parity after it
- seams: the two reset walks never hand a note to the host's applyDefault
- seams: PositionBlock emits X | Y under the Position subgroup, on a fresh line
- seams: PositionBlock's hook draws the Reset button under the block
- seams: PositionBlock with no onReset has no hook, and never writes to its spec
- seams: PositionBlock takes the record-backed arm

### test_options_landing.lua (27)

- widgets: TextRow adds a full-width Label carrying the text
- widgets: TextRow left-justifies by default and honors an explicit justify
- widgets: TextRow applies a font object by NAME, and only when the global exists
- widgets: TextRow draws nothing and returns nil when there is no scroll to draw into
- widgets: BuildLandingPage draws the logo block at its declared size, then a spacer
- widgets: BuildLandingPage honors an explicit logoSize
- widgets: a logo whose widget has no backing frame costs the logo, not the page
- widgets: a POOLED frame gains ONE logo texture, and hides it when released
- widgets: a spec with no logo draws no logo block
- widgets: BuildLandingPage calls a notes FUNCTION at render time
- widgets: an empty one-liner skips the notes Label AND its spacer
- widgets: BuildLandingPage renders a heading and one row per section entry
- widgets: a section's rows are re-evaluated on every render
- widgets: a re-render clears the previous body instead of stacking a second copy
- widgets: the second landing heading gets a top spacer and the first does not
- widgets: the gap under a landing heading is emitted once, by Section
- widgets: BuildLandingPage tolerates a nil spec and an empty one
- widgets: the landing page's text rows carry the same justify guard TextRow owns
- widgets: TextRow gapBelow=true adds one ROW_VSPACER spacer after the label
- widgets: TextRow gapBelow=<n> adds a spacer of n
- widgets: TextRow gapBelow=0, false or nil adds no spacer
- widgets: TextRow gapBelow with a bad value draws no spacer and does not raise
- widgets: TextRow with no scroll returns nil and draws nothing, gapBelow or not
- widgets: Section gapAbove emits SECTION_TOP_SPACER with ctx.lastGroup nil
- widgets: Section without opts keeps today's rule
- widgets: Section gapAbove with lastGroup set draws one top spacer, not two
- widgets: AddSpacer registers its widget, and a host SimpleGroup is not a spacer

### test_options_section_parent.lua (6)

- section parent: the heading and its spacers land in the parent, and the page scroll is never made
- section parent: the top gap is drawn only with gapAbove, whatever ctx.lastGroup holds
- section parent: the heading is the page heading's twin, height and font
- section parent: without a parent nothing changes, with or without gapAbove
- section parent: a parent with no AddChild falls back to the page scroll
- section parent: OptionsWidgets is at minor 48 or later

### test_options_ids.lua (35)

- ResolveId: a number is an id, and a known one carries its name and icon
- ResolveId: every link form resolves, for its own kind only
- ResolveId: a spell name the client knows resolves to its id
- ResolveId: a name the client cannot look up is found among the host's candidates
- ResolveId: two candidates with the name are ambiguous, one listed twice is not
- ResolveId: nothing typed is empty, and an unknown name is not found
- ResolveId: a custom kind's resolver is handed everything typed
- ResolveId: with no client APIs a number still resolves and a name finds nothing
- IdInput: an edit box and an Add button share a line, with a status line under them
- IdInput: the Add button is the height of the box it sits beside, not AceGUI's default
- IdInput: Enter with a valid name adds it once and clears the box
- IdInput: the Add button submits what was typed
- IdInput: a name that resolves to nothing says so inline and adds nothing
- IdInput: an ambiguous name asks for the id, in the kind's own plural
- IdInput: the host can reword the button and the messages
- IdInput: a raising onAdd is reported, and the box keeps its text
- IdInput: the box and status line are cleared before onAdd, so onAdd may redraw the page
- IdInput: drawn inside a disabled render, or with spec.disabled, it is disabled
- IdInput: with no AceGUI it draws nothing
- ResolveId: a client name hit another candidate shares its name with is ambiguous
- UnnamedCandidates: the item candidates the client cannot name yet, each once, capped
- IdInput: a name among uncached candidates is looked up, and added once it lands
- IdInput: a lookup waits for every candidate it asked for, then refuses a shared name
- IdInput: a lookup that never lands gives up after a bounded wait, with the honest reason
- IdInput: a second submit, a changed box or a released box drops a pending lookup
- IdInput and IdList: built with item candidates, they ask for the unnamed ones up front
- IdInput: a name that finds nothing says where names work, per kind; the hint is exported
- IdInput: the looking line can be reworded
- IdInput: a client hit on one rank waits for the uncached ranks, then refuses the name
- IdInput: a name hit waits on unnamed candidates, then adds; a number or a link never waits
- IdInput: a host kind with resolve, loads and info is looked up, and refuses a shared name
- IdInput: a second submit of the same text replaces the pending lookup
- IdInput: ids a lookup could not load are skipped, so later candidates get their turn
- IdInput: a lookup runs at most five windows of 200; the next Enter carries on past them
- IdInput and IdList: pre-warm moves past the ids it has asked for, and reads each id once

### test_options_idlist.lua (24)

- IdList: one line per entry -- icon, name and gray id, then Remove or a checkbox
- IdList: an entry's note is drawn under its name, and only when it has one
- IdList: an empty-string or non-string note draws nothing
- IdList: an entry's suffix is drawn inside the label, after the gray id and in the same gray
- IdList: an entry with no suffix renders exactly as it did at minor 24
- IdList: a suffixed entry still pairs up at two columns -- it is not a full-width row
- IdList: a suffix and a note on one entry -- the note wins its line, the suffix stays inline
- IdList: a suffix is concatenated, so a % or a |c in it reaches the client as written
- IdList: Remove and a toggle call the host back, and Remove asks for a rebuild
- IdList: an add through its input reaches onAdd and rebuilds the list
- IdList: with no ctx.rebuild the library's structural refresh redraws it
- IdList: an empty list shows the host's empty text
- IdList: an uncached item asks to load, and the list redraws once its name lands
- IdList: an item's name is colored by its quality; a spell's and a currency's are not
- IdList: an item with no quality yet, or no palette for it, is drawn uncolored
- IdList: uncached items load as one batch -- one timer and one rebuild, however many
- IdList: an item not cached by the check is asked for again, a bounded number of times
- IdList: an entry's label shows the client's own tooltip for it
- IdList: a host kind with base = "item" wears the item kind's color, tooltip and loads
- IdList: a host kind without base, or with a base no library kind has, is drawn as before
- IdList: a based spell kind draws as a spell and keeps its own tooltip
- IdList: a raising entries() is reported and still draws the input
- IdList: drawn disabled, every Remove and checkbox is disabled
- IdList: with no AceGUI it draws nothing

### test_options_idlist_layout.lua (39)

- IdList: with no columns option each entry has its line to itself, at minor 23's widths
- IdList: columns = 2 packs entries two to a line, row-major, at half the widths
- IdList: columns = 2 in the icon style halves the name and leaves the X alone
- IdList: an odd entry count leaves the last line half filled, not stretched
- IdList: inside a two-column list a noted entry takes a full-width line of its own
- IdList: a columns value that is not a usable count is floored, clamped, or read as 1
- IdList: at two columns a failing entry costs itself, not the entry beside it
- IdList: at two columns the FIRST entry of a row fails without stranding the row
- IdList: columns is capped at two, and the cap's arithmetic is the label's and the X's
- IdList: a content width two columns cannot pay for draws one, not a broken grid
- IdList: a content width that covers the floor keeps the columns the host asked for
- IdList: the default style falls back on the LABEL's floor, which is its only one
- IdList: a width that cannot be measured leaves the column count exactly as it was
- IdList: the X's frame is wider than its art, absolute, at every column count
- IdList: a gutter separates each entry from the next, and only at more than one column
- IdList: at more than one column an entry name is one line tall, never wrapped
- IdList: a list where nothing carries help draws no marks at all
- IdList: every entry gets a mark once ANY entry carries help
- IdList: a mark with nothing to say is dimmed and answers no tooltip
- IdList: a string help reads as one line
- IdList: the help mark's width comes out of the NAME
- IdList: a helped list still gets two columns on a canvas that pays for them
- IdList: the mark is drawn big enough to read, in a frame with the X's 5px ring
- IdList: the mark draws this library's own info art when the host names itself
- IdList: the art ladder falls back, and a host that names its own art keeps it
- IdList: a loaded host's name draws the library art
- IdList: a name the client has not loaded falls back, not to a dead path
- IdList: the removed bare IsAddOnLoaded is never read; no C_AddOns trusts the name
- IdList: a raising IsAddOnLoaded is not fatal and trusts the name
- IdList: a fall-through says why, once per instance
- IdList: no help, no question
- IdList: a help level tints the mark, and an entry that names none keeps its gold
- IdList: an unknown level draws the default, and a hover leaves a mark its own color
- IdList: a one-column list still wraps, and now lights too (minor 28)
- IdList: the no-wrap FontString is put back when AceGUI takes the widget back
- IdList: release clears the markers, so a pooled label cannot answer for the next list
- IdList: a label with no FontString still has its markers cleared
- IdList: at more than one column the hovered entry is lit, so the tooltip has an owner
- IdList: a multi-column tooltip hangs off the row, not over the column beside it

### test_options_tabs.lua (41)

- widgets: tab packing fills a row and wraps to the next
- widgets: a tab wider than the strip gets its own row rather than vanishing
- widgets: an empty tab list lays out as no rows at all
- widgets: __tabPlacement puts the first row below the banner, and wraps below that
- widgets: __tabPlacement accumulates x across a row
- widgets: __tabPlacement places every index exactly once
- widgets: __bannerBand widens a real height by the gap/rule/gap, and a zero one not at all
- widgets: __tabBand reserves the wrapped rows at their pitch, plus one full tab
- widgets: a tab is cut from the client's own tab atlases, active art on the selected one
- widgets: a tabbed page gets the client's content panel, drawn as two mirrored halves
- widgets: the content box is drawn WIDER than the content column it encloses
- widgets: wrapped rows are packed by the ART's height, so they sit flush
- widgets: a strip laid out before the canvas has a width re-wraps when the width arrives
- widgets: TabStrip draws one button per tab, marks the active one, and reserves the band
- widgets: clicking the ACTIVE tab does not re-fire onSelect
- widgets: a second TabStrip call replaces the first rather than stacking on it
- widgets: re-selecting the same tabs builds no second set of frames
- widgets: TabStrip refuses politely with no AceGUI and with no tabs
- widgets: PageBanner draws a seeded picker and reserves the banner band
- widgets: banner then strip reserve ONE band between them, not two
- widgets: banner then strip leave no overlap in the reserved band
- widgets: PageBanner refuses politely with no AceGUI and with no spec
- widgets: repeated strip renders do not grow the page-wide chrome ledger
- widgets: a wrapped strip's geometry is IDENTICAL for every value of the selection
- widgets: every tab's hit rect is inset by the same number the rows are packed by
- widgets: the pitch is measured once, off the INACTIVE family, and cached on success only
- widgets: PageHeader reserves the band, and the strip lands beneath it
- widgets: a page draws at most ONE chrome block -- the second replaces the first
- widgets: PageHeader without a divider draws the block and no rule
- widgets: a raising PageHeader builder costs the block, not the page
- widgets: PageHeader refuses politely with no spec and with no height
- widgets: two full renders of a banner page leave ONE Dropdown out, not two
- widgets: a header page after a banner page gives the banner's Dropdown back
- widgets: PageBanner's re-render from inside its own onSelect never hands itself back
- widgets: PageHeader hands the SAME frame back on every render of one page
- widgets: the divider texture is made once per page and hidden, never unparented
- widgets: SubTabStrip draws inside the host's frame and reports the height it took
- widgets: a second SubTabStrip call releases the first rather than stacking on it
- widgets: ClearScroll drains the sub-tab ledger before AceGUI pools the parent
- widgets: a wrapped SUB strip's geometry is invariant under the selected sub tab
- widgets: SubTabStrip refuses politely with no AceGUI, no parent and no tabs

### test_options_tabs_muted.lua (5)

- tabs muted: a muted tab is measured as a plain one, so the strip's geometry never moves
- tabs muted: an unselected muted tab is gray and dim; a selected one keeps its font, dimmed
- tabs muted: a pooled button forgets the muted state at its next dress
- tabs muted: a secondary strip honors `muted` too
- tabs muted: a skin still paints a muted label in the tab roles, and the dim survives a switch

### test_options_tabbed.lua (20)

- widgets: a host tab sits before the group it names and renders through its callback
- widgets: a host tab keyed by a group takes that group's place and is handed its rows
- widgets: a stale active tab heals to the first tab when only host tabs remain
- widgets: disabledFor draws the notice ABOVE the rows, and the rows disabled
- widgets: disabledFor false draws no notice and live rows; a raising one reads as enabled
- widgets: a host tab renders under the page's disable, and the flag never outlives it
- widgets: chrome is called once per render, after the strip and before the rows
- widgets: without untabbedSkipRender an all-skipRender group is still a tab (default)
- widgets: untabbedSkipRender drops an all-skipRender group's tab and keeps a mixed one
- widgets: untabbedSkipRender keeps an all-skipRender group a hook or host tab claims
- widgets: disabledReplaces draws the notice instead of the rows and host tab
- widgets: without disabledReplaces the notice is small and the rows still draw (default)
- widgets: rerender takes over a tab click: activeTab set, no ClearScroll, refreshers kept
- widgets: a raising rerender is reported and the strip stays usable
- widgets: with OptionsTabs.lua absent RenderTabbedSchema takes opts and renders untabbed
- widgets: the tab half alone does not define RenderTabbedSchema over no flow engine
- widgets: PageBanner's action draws a Button whose click calls onClick
- widgets: PageBanner's action button is Released like its picker, never leaked
- widgets: PageBanner's action re-rendering from its own click never hands itself back
- widgets: PageBanner's action is refused in combat, like its picker

### test_options_tabbed_keep.lua (13)

- keep: a schema tab clicked away and back is re-shown, not rebuilt, its values re-read
- keep: the refreshers a re-shown tab brings are the page's again, once
- keep: a ClearScroll outside a tab click releases every kept body
- keep: a structural refresh of a page on screen lets its kept bodies go
- keep: a hidden page a sweep flags keeps its bodies until its next show, which lets them go
- keep: O.ForgetTabs releases the kept bodies of one page
- keep: off by default, and with opts.keep = false: a click rebuilds, as at minor 3
- keep: a host tab is not kept unless it, or the render, says keep
- keep: with keep, a group's host hooks are drawn once and re-shown with it
- keep: a body is rebuilt when the unit, the disable or the width moved
- keep: a host rerender on a tab click keeps too, and O.ViewSwitch keeps a host's own switch
- keep: a body that drew a secondary strip is not kept
- keep: minors

### test_options_tabbed_switch.lua (15)

- switch: a profile switch keeps the bodies, the one on screen re-shown with new values
- switch: a hidden page flagged inside a switch draws as one on its next show
- switch: a hidden page flagged outside a switch too draws hard, letting its bodies go
- switch: a structural refresh outside a switch still lets every kept body go
- switch: a unit switch keeps each unit's body, and switching back re-shows it
- switch: opts.keepKey keys a body by the host's subject
- switch: a page keeps at most KEPT_MAX bodies, the least recently left released first
- switch: a nav rail click is a view switch, so a section clicked back is re-shown
- switch: O.SelectTab keeps the tab it leaves
- switch: a body whose rows changed is built anew, the stale one released
- switch: a probe that answers otherwise rebuilds; the id list takes one of its own
- switch: after a skin change a kept body is painted again, unless it read the skin itself
- switch: a real skin change re-renders as a switch, kept rows painted in the new skin
- switch: O.ViewSwitch(nil, fn) holds for every page and clears, a raise included
- switch: minors

### test_options_tabbed_step.lua (14)

- step: with no viewport height the tab is drawn whole, as at minor 4
- step: a first visit draws above the fold in its frame and steps the rest, in order
- step: the stepper draws the rest a frame at a time on its own
- step: a page drawn in steps is the page drawn whole, line for line
- step: opts.step = false draws a first visit whole
- step: a host tab draws itself whole
- step: a player who scrolls before the rows land has the rows under the view drawn first
- step: a structural refresh draws down to the scroll it carries before it steps
- step: a clear stops the first visit; no row lands on the page after it
- step: a tab switch while stepping keeps nothing half drawn; a finished body is kept
- step: rows a step draws go above what the host put on the scroll after the render
- step: a body moved off the scroll by its host stops the steps
- step: a host fill held open from a stepped first visit lands between steps and is kept (FU-LK-REV)
- step: minors

### test_options_tabbed_own.lua (14)

- own: OptionsTabbed is at minor 6, paired on the shell, with KeepOwn and KeepDefer
- own: outside a recorded draw KeepOwn records nothing and KeepDefer runs parts at once
- own: a tab switch detaches, the click back re-shows, and neither releases
- own: a re-show after a skin change says so
- own: every path that lets a body go calls onRelease, once
- own: a body evicted past KEPT_MAX is released
- own: a body that is not kept (a secondary strip) still releases its objects on the clear
- own: a raising hook is reported and the others still run
- own: a deferred body is kept only after done(), with every part's rows
- own: a part lands under the body, above what the host put on the scroll after the render
- own: a ClearScroll before done() lets the body go; a later part draws nothing
- own: parts and done() inside the draw itself record once and finish at the render's end
- own: a raising part puts the tail back and propagates
- own: a page with a reorder list and a stepped fill survives a tab, skin and profile switch

### test_options_clients.lua (9)

- options clients: a page declared retail registers no builder on Forever, and does on Retail
- options clients: a gated tab has no button on Forever and the strip is laid without it
- options clients: a gated host tab and a gated group's rows leave the tabbed page
- options clients: a gated row acquires no widget on Forever
- options clients: a gated landing section and line are not drawn on Forever
- options clients: a forever-only page, tab and row are absent on Retail
- options clients: an unknown token raises rather than hiding silently
- options clients: the page Defaults and Reset all never write a row gated out for this client
- options clients: a nav-rail entry for another client gets no button

### test_gate_clients.lua (8)

- gate clients: a retail verb is not dispatched, listed or counted on Forever
- gate clients: a forever-only verb is absent on Retail, and no clients means every client
- gate clients: a retail schema row is invisible to list, get, set and reset on Forever
- gate clients: a forever-only schema row is absent on Retail
- gate clients: lib.FindCommand does not find a gated sub-level verb
- gate clients: a retail launcher entry is not built on Forever
- gate clients: a retail keybind row is never drawn on Forever
- gate clients: a clients typo raises at registration and names the entry

### test_options_banner_acts.lua (11)

- acts: a Button and a CheckBox draw beside the picker, third return in act order
- acts: the band splits into equal cells, re-placed when the chrome learns its width
- acts: one act takes the right half, level with a labeled picker's control
- acts: four draw beside the picker in five equal cells, and nothing is reported
- acts: past four, the extra are not drawn and the host is told
- acts: `acts` wins over `action`, and a banner with neither is unchanged
- acts: a re-render releases the old widgets once the new ones exist, never early
- acts: a click and a toggle are refused in combat
- acts: a raising act is reported and costs nothing else
- acts: a checkbox follows a write after a tab click cleared the scroll
- acts: a band redrawn without acts leaves no live refresher behind

### test_options_nav.lua (14)

- nav: the rail inset is zero with no rail and the rail's width plus its 12px gap with one
- nav: the rail's top is measured off the ACTIVE tab art, under the banner's band
- nav: the probe's cap is the drawn selected tab's own art, so the rail's top is level with the strip beside it (spec §2, §4; A2)
- nav: entries stack 20px apart from 8px below the rail's top
- nav: NavRail draws one entry per spec entry, records railWidth, and disables the selected one
- nav: the rail hangs in the body at the content column's left edge, from the art's top to the panel's foot
- nav: with no rail the strip, the content panel and the scroll are anchored exactly as before
- nav: with a rail the strip, the content panel's left edge and the scroll all move by the one inset
- nav: the first render's zero-width chrome re-places the strip, inset included, when the width arrives
- nav: a re-render reuses the pooled entries and builds no frame; a shorter one hides the surplus
- nav: a click on another entry hands its key to onSelect; the selected entry and a raising handler do nothing
- nav: an empty entry list releases the rail and gives the page its full width back
- nav: a live scroll moves right of the rail at once, and back when the rail is released, with or without a band
- nav: with OptionsNav.lua absent there is no NavRail and nothing is inset

### test_options_sidetabs.lua (12)

- side tabs: OptionsNav is at minor 7 or later and every instance carries SideTabs
- side tabs: the group lands where the page has got to, a rail entry per tab, the body drawn by render
- side tabs: a value no drawn entry has selects the first, and clients gates an entry
- side tabs: section headings inside the body start fresh, and the page's trackers come back
- side tabs: a raising render is reported, and the page's scroll still comes back
- side tabs: nothing to draw answers nil and draws nothing
- side tabs: a click hands its key to onSelect, then the page re-renders on the new tab
- side tabs: a click in combat is refused, and nothing changes
- side tabs: a released group hands its rail back, and the next group takes it rather than building one
- side tabs: a released rail goes back to client art before another instance can take it
- side tabs: a registered skin owner's rail and entries paint through its facade
- side tabs: the layout puts the body right of the rail, takes the rest of the width, and sizes the group

### test_options_drawer.lua (26)

- drawer: OptionsDrawer is at minor 1 or later, attached to an Options shell at 29 or later
- drawer: a closed drawer is one full-width group on the page, a header and no body
- drawer: the header carries the label and the summary; set is gold, unset white and gray
- drawer: summary and set may be functions, read when the drawer is drawn
- drawer: a summary function that raises reads as no summary and is reported
- drawer: the chevron points right while closed and down while open
- drawer: a header click hands the host the other state, then re-renders the page once
- drawer: a header click keeps the page's scroll offset across the re-render
- drawer: a header click is refused in combat, and the host is not told
- drawer: an onToggle that raises is reported and the click goes no further
- drawer: an open drawer asks the host for its body, with a ctx whose scroll is the body
- drawer: the ordinary helpers draw into the box, not onto the page
- drawer: the body ctx reads the page's fields and writes through to the page
- drawer: RefreshPanel on a body ctx refreshes the page it is drawn on
- drawer: a body that raises is reported against the drawer and the page goes on
- drawer: a disabled drawer draws its body under the render-disabled flag, and lifts it after
- drawer: a drawer inside a drawer writes to the page and refreshes the page
- drawer: actions sit right-aligned on the box's last line, in the order given
- drawer: a closed drawer draws no actions; a drawer with none draws no action line
- drawer: an action click runs the host's onClick; refused in combat; a raise is reported
- drawer: a disabled drawer's actions are drawn disabled
- drawer: a drawer drawn while the page is render-disabled draws its actions disabled
- drawer: the box pads its content and grows by the padding when it lays out
- drawer: released, the box's methods and the header's button are handed back clean
- drawer: with OptionsDrawer.lua absent there is no Drawer, and the page is untouched
- drawer: with no AceGUI it draws nothing and answers nil

### test_options_keybinds_model.lua (26)

- keybinds: OptionsKeybinds is at minor 4 or later, paired on an Options shell at 30 or later
- keybinds: the Options version key has a component per file, OptionsKeybinds after the drawer
- keybinds: KEYBIND_STRINGS carries the exact default words, all ASCII
- keybinds: the client's own strings win where they exist, with the library's fallbacks
- keybinds: the API is available only when all five binding functions exist
- keybinds: slot 1 on a keyless command binds the key and saves once
- keybinds: slot 2 on a keyless command becomes slot 1
- keybinds: slot 1 on a one-key command replaces that key, which is left free
- keybinds: slot 2 on a one-key command keeps the old key first
- keybinds: on a two-key command the slot's old key is unbound and the order kept
- keybinds: the same key in the same slot is a no-op that writes and saves nothing
- keybinds: moving a key from slot 2 to slot 1 of the same command swaps the two
- keybinds: taking another action's only key names it, left keyless
- keybinds: taking one of another action's two keys names it, not left keyless
- keybinds: a failed SetBinding restores every old binding, the displaced action's too
- keybinds: a failed SetBinding on a keyless command leaves it keyless and saves nothing
- keybinds: SaveBindings runs exactly once, with GetCurrentBindingSet(), for sets 1 and 2
- keybinds: under the combat lock set and clear refuse 'combat' and call no binding API
- keybinds: under InCombatLockdown alone set and clear refuse 'combat' too
- keybinds: clear slot 1 leaves slot 2, clear slot 2 leaves slot 1, nil clears both
- keybinds: clearing with nothing bound succeeds and saves nothing
- keybinds: the set in force is 'account' for 1 and 'character' for 2
- keybinds: the bundled chord builder orders ALT-CTRL-SHIFT-META and converts mouse names
- keybinds: the bundled chord builder reads the modifier keys when no mods are passed
- keybinds: with the client's chord helpers the client route agrees
- keybinds: the client route refuses the left and right buttons its ignore check lets through

### test_options_keybinds.lua (30)

- keybinds tab: OptionsKeybinds is at minor 4 or later and attaches the three members
- keybinds tab: KeybindingsTab's defaults
- keybinds tab: spec.key, spec.before and spec.strings override
- keybinds tab: RenderTabbedSchema puts it LAST, after every group tab, and its render draws rows
- keybinds tab: rows follow spec.bindings in order, labeled by GetBindingName
- keybinds tab: a binding whose command is not a string is skipped and reported
- keybinds tab: one key button per row, then Clear: no second slot widget (minor 4)
- keybinds tab: the button shows the first key, '<key> +1' with a second, NOT_BOUND with none, and a refresher repaints
- keybinds tab: with a second key the tooltip names every key and where the others were set
- keybinds tab: a key bound through the button goes to slot 1 and keeps the second key
- keybinds tab: the button then SHIFT-K binds SHIFT-K to slot 1 and saves once
- keybinds tab: Escape cancels with no SetBinding
- keybinds tab: a modifier alone keeps listening; PRINTSCREEN screenshots and keeps listening
- keybinds tab: a second left click cancels, and so does a right click on the listener
- keybinds tab: Button4 and the wheel bind
- keybinds tab: a right click clears the key shown and the second moves up; Clear clears both
- keybinds tab: starting row 2 stops row 1; one listening slot
- keybinds tab: a taken key names the action left with no key; otherwise KEY_BOUND
- keybinds tab: the set line follows the set in force
- keybinds tab: a capture started in combat is refused with the gray notice, once
- keybinds tab: PLAYER_REGEN_DISABLED stops a capture in progress, writing nothing
- keybinds tab: a right click and Clear in combat call no binding API
- keybinds tab: released slots leave with nothing of ours, and the listener goes home
- keybinds tab: the page's OnHide stops a capture
- keybinds tab: a page drawn disabled draws disabled slots and Clear
- keybinds tab: without SetBinding one UNAVAILABLE row and nil
- keybinds tab: with no AceGUI scroll it draws nothing and answers nil
- keybinds tab: the fixed intro always draws, and spec.intro adds one line under it
- keybinds tab: T.keybindThroughTab binds through a row and answers the outcome line
- keybinds tab: T.keybindThroughTab slot 2 sets the game page's key through the model

### test_options_keybinds_sync.lua (14)

- keybinds sync: OptionsKeybinds is at minor 3 or later
- keybinds sync: UPDATE_BINDINGS is heard only while a keybind row is on screen
- keybinds sync: a page with no keybind rows registers nothing
- keybinds sync: releasing the rows lets go
- keybinds sync: the registration goes through Core's SafeRegisterEvent
- keybinds sync: without SafeRegisterEvent nothing registers, and OnShow still re-reads
- keybinds sync: a key set in Options -> Keybindings shows on the next frame
- keybinds sync: three UPDATE_BINDINGS in one frame give exactly one repaint
- keybinds sync: LoadBindings to the other set repaints the slots and the set line
- keybinds sync: a key changed while the page was hidden shows on the next OnShow, no event
- keybinds sync: an event delivered with no row on screen draws and prints nothing
- keybinds sync: a capture in progress keeps LISTENING through a repaint
- keybinds sync: a repaint runs in combat, since it only reads
- keybinds sync: without C_Timer the repaint runs at once

### test_options_appearance.lua (37)

- appearance: OptionsAppearance is at minor 1 or later and attaches the two members
- appearance: the Skin major answers an owner's label and writes through its setter
- appearance: AppearanceTab's defaults
- appearance: spec.key, spec.before and spec.strings override
- appearance: RenderTabbedSchema puts it immediately before Keybindings, and its render draws rows
- appearance: the rows draw both sources, one choice per skin with swatches, the copy button and the note
- appearance: a spacer separates the skin section's last note from its choices (LibKa0s#127)
- appearance: a skin pick moves the Skin major, then writes through the seam, and repaints live
- appearance: a pick never reaches another owner, and clicking the checked skin keeps it
- appearance: copy is disabled with its hint while no other owner is loaded
- appearance: copy confirms with the other owners' names and writes each through its own setter
- appearance: in combat a skin or source pick writes nothing
- appearance: a copy clicked in combat asks nothing
- appearance: a copy confirmation accepted after combat starts writes no other owner
- appearance: the EllesmereUI choice is disabled while the gate is closed, each condition listed
- appearance: with Media and the Scope cleared the gate's marks are Ka0s icons in their meaning
- appearance: with no Skin EllesmereUI provider the choice is disabled with one line
- appearance: the open gate lets EllesmereUI in, and leaving it raises one reload popup
- appearance: spec.strings translates every string, the skins' names and descriptions included
- appearance: a page drawn disabled draws every control disabled
- appearance: the refresher re-reads the owner's store
- appearance: an owner that never registered, or no Skin major, draws one line and no controls
- appearance: the Scope section draws its two exceptions between the skins and the copy button
- appearance: Ignore fonts moves the Skin major, writes the seam's third argument, and fonts go back live
- appearance: Ignore settings panel applies live both ways, with no reload
- appearance: SetIgnore keeps a nil half, never asks for a reload, and WriteChoice passes it on
- appearance: copy gives every other owner this owner's scope as well as its skin
- appearance: an instance whose owner ignores its panel still hears a skin switch
- appearance: the Font and texture section draws two dropdowns between the skins and the scope
- appearance: a font pick moves the Skin major first, then writes the seam's fourth argument
- appearance: in combat a font or texture pick writes nothing and snaps back
- appearance: sync re-reads the overrides, and the skin's own entry follows a skin switch
- appearance: copy gives every other owner this owner's font and texture
- appearance: without LibSharedMedia each dropdown offers only the skin's own
- appearance: with a Skin copy before minor 6 the section is absent
- appearance: a stored key LibSharedMedia lacks stays listed, and the skin's own names the worn face
- appearance: the skins' heading does not repeat the tab's name (options-ui-§7)

### test_options_fade_rows.lua (15)

- fade rows: three rows on the host's base path, on the General page's Window tab
- fade rows: the owner's words, defaults and slider range (C1, C2)
- fade rows: page, group, subgroup, strings and onChange come from the spec
- fade rows: with an owner the sliders are disabled while that owner's fade is off
- fade rows: no base, no rows; an instance's FadeRows defaults the owner to its addonName
- fade rows: toolScale adds the Tool window scale row, and only when asked (LibKa0s#167)
- fade rows: the row's range is the Widgets major's
- fade rows: toolScale = true names no window a host may not have (LibKa0s#179)
- fade rows: the scale tooltip names the host's windows only, in the library's order
- fade rows: Master scale is named only for a host that says it has one
- fade rows: a window key the library does not know is ignored, and the host's tables are only read
- fade rows: a host translates each word of the scale tooltip, and its own whole sentence wins
- fade rows: FadeDefaults carries toolScale only when asked
- fade rows: writing the tool scale resizes an open window, then tells the host
- fade rows: WINDOW_STRINGS carries the tab's words, and OptionsAppearance is at minor 10

### test_options_default_line.lua (22)

- default line: the version and the published words
- default line: each kind of row reads as the control shows it
- default line: a row with no plain default says nothing
- default line: it goes after the library's words and before any tail
- default line: a body that already says it, or that the host replaced, is unchanged
- default line: the legacy desc field is read too
- default line: a values function that raises costs the sentence, never the words
- default line: a secret body is handed back without being read
- default line: a row changed after composing shows the new default at the next hover
- default line: a row copied field by field still shows it
- default line: a picker and a swatch follow their companion's default
- default line: a companion the host declares itself answers for the swatch
- default line: a tooltip function a host hands a composer is left alone and never raises
- default line: a bound row says its default like a stored one
- default line: Master controls: the host's note counts as words, and each row says it once
- default line: the debug console row says off and still has no default to write
- default line: the Window tab's rows
- default line: the call-out's rows, path-less and as schema rows
- default line: no call-out or arrow word types its default
- default line: the arrow's rows say it once, composed by an Options instance or built alone
- default line: the arrow's words in the host's language keep the sentence after them
- default line: the verdict's rows, and its two maps say nothing

### test_options_savebox.lua (37)

- save box row: Enter and the Save button store, and nothing else does
- save box row: a refresh keeps unsaved text, and moves the stored one
- save box row: unsaved text comes back on a redraw, and only for the instance it was typed for
- save box row: where the instance cannot be told, a redraw drops the text
- save box row: draftKey says what a path-less row is for
- save box row: a path-less row whose stored value moved drops its text
- save box row: a write the host refuses, or the combat lock does, stays unsaved
- save box row: a value the host tidies is shown as stored, and text goes to it untrimmed
- save box row: a save that redraws the page shows the green on the new box, and no draft
- save box row: Escape puts the stored text back
- save box row: a name dropped on the box is typed, not stored
- save box row: our insets stand after each thing AceGUI resets them on
- save box row: a disabled row's button is off
- save box row: the button works on a widget whose last use was disabled
- save box row: a release takes everything off, and the next owner's widget is AceGUI's
- save box row: the page's Defaults and the full reset forget unsaved text
- save box row: the state edge wins over the skin's focus paint and outlives a skin switch
- save box row: without the Widgets major a row stores on Enter as it did
- save box row: a write tidied to what was stored is saved when the host's set says it took
- save box row: a change of spaces alone the combat lock or the host refuses is kept
- save box row: a refused write that draws the page again keeps the text in the new box
- save box row: text typed just before the page is drawn again comes back
- save box row: Defaults forgets the text of a row the host rebuilds on each ask
- save box row: a number, false, nil and a text cut by the box's letters all open as stored
- save box row: the green seconds ending after a release touch nothing on the next owner's widget
- save box row: refreshing a page repaints no box that did not change
- save box row: a page drawn again on the frame after a save keeps the green for the time left
- save box row: the green goes to no other subject, and to no other text
- save box row: draftKey carries the green of a path-less row; with no place it goes
- save box row: text typed or taken back after the save ends the green on the next draw too
- save box row: Defaults forgets a row's text for the subject it reset and no other
- save box row: Defaults keeps the text of a row it did not write
- save box row: Defaults over a table the reset replaces forgets what was typed on the old one
- O.DropSaveDrafts: with rows, only what was typed for the subject on screen; with none, everything
- O.DropSaveDrafts: text typed after it is kept through the next refresh, and a green is forgotten
- save box row: `saveBox = false` is AceGUI's plain box
- save box row: a refresh that changes nothing makes no garbage, saved or unsaved

### test_options_savebox_host.lua (16)

- O.SaveBox: shows the stored text, stores it trimmed, and tells the host each state
- O.SaveBox: called again on a refresh, it keeps unsaved text and moves the stored one
- O.SaveBox: draftKey brings unsaved text back for that key alone; without one it is dropped
- O.SaveBox: another draftKey on the same widget leaves the first one's text behind
- O.SaveBox: an add box empties when stored; one refused keeps its text
- O.SaveBox: the settings combat lock refuses; a box in the host's own window is not under it
- O.SaveBox: a widget with no edit frame, a host's test fake, still stores on Enter
- O.SaveBox: nothing without a widget or an onSave
- O.DropSaveDrafts: puts the stored text back on screen and forgets the rest
- O.SaveBox: an add box whose save draws the page again is empty there, not holding what was added
- O.SaveBox: an onSave that leaves the stored text alone refused it, unless it answers true
- O.SaveBox: text typed with no draftKey does not come back after a spell with one
- O.SaveBox: a box made again on the frame after a save keeps the green, for its draftKey alone
- O.SaveBox: an add box made again on the frame after an add is empty and green
- O.SaveBox: a save that lets the box go and refuses by leaving the text alone keeps it
- O.SaveBox: called again with nothing changed it makes no garbage, saved, unsaved or on a fake

### test_options_appearance_overrides.lua (26)

- appearance: the Font outline dropdown sits in the Font and texture section, All text first
- appearance: an outline pick moves the Skin major first, then writes every media half
- appearance: Ignore fonts grays the Font outline out, and it comes back live
- appearance: in combat an outline pick writes nothing and snaps back
- appearance: a page drawn disabled keeps the Font outline disabled after a sync
- appearance: copy gives every other owner this owner's font outline
- appearance: the copy helper keeps a target's own half for a media half left out
- appearance: the other owners and one owner's skin copy are library-level, for the skin picker
- appearance: a copy carries skin and media to an owner registered keepScope, never its Scope
- appearance: a font pick stores no outline the owner never chose, and keeps one it did
- appearance: the copy gives a target the source's applied outline, the default included
- appearance: a skin pick with both overrides set resets both, live and through the seam
- appearance: re-clicking the checked skin, or a pick with no overrides, writes no media
- appearance: an override picked after a switch sticks until the next switch
- appearance: in combat a skin pick resets nothing
- appearance: a pick keeps the overrides while the look drawn does not change (Skin:DrawsKey)
- appearance: onto an EllesmereUI that paints resets the overrides; a fallback pick under it does not
- appearance: copy gives an other owner whose skin changes this owner's overrides, none for none
- appearance: Reset font and Reset texture sit under their dropdowns, at the dropdowns' width
- appearance: a reset clears only its half, live and then through the seam
- appearance: a reset is refused in combat, and a dropdown pick re-enables it
- appearance: a page drawn disabled keeps both resets disabled after a sync
- appearance: the resets' tooltips name the skin's own, and spec.strings translates them
- appearance: the Scope's check boxes sit on the dropdowns' half-width grid
- appearance: the copy has its own heading, Other Ka0s addons, after the Scope, the tab ending on it
- appearance: the note leads the Look section, ahead of the first skin

### test_options_skin_picker.lua (43)

- skin picker: OptionsSkinPicker is minor 16, paired on the shell, and attaches three members
- skin picker: a newer attach of the file adopts the queue already on the library table
- skin picker: shows one small DIALOG, toplevel, clamped window naming the addon and the skin worn now
- skin picker: the window's center sits 75% of the way up UIParent, re-anchored on every show
- skin picker: the list holds every skin, three swatches each and its name in its own face
- skin picker: the addon's label sits on its own line above the dropdown, as a heading
- skin picker: a long label widens the window to its unbounded width, never cutting it off
- skin picker: a skin change that moves the label's width refits the window
- skin picker: a pick previews: the Skin major moves live, nothing is written, the window stays
- skin picker: Apply saves the pending pick through the owner's seam, then closes
- skin picker: a pick that asks for a reload raises the one popup at Apply, not at the pick
- skin picker: the close control and Escape put the preview back and write nothing
- skin picker: a close puts back the owner's stored choice now, not the one the window opened with
- skin picker: a close with no usable spec.get puts back the choice the window opened with
- skin picker: the eye keeps working while a preview is pending, and keeps the preview
- skin picker: the window the eye opens, HIGH and toplevel, does not cover the picker
- skin picker: showing re-raises a shown StaticPopup, so a reload popup stays above the next picker
- skin picker: in combat a pick, Apply and Apply to all write nothing and leave the window up
- skin picker: in combat the close control still closes, putting a pending preview back unwritten
- skin picker: Apply to all is hidden while no other skin owner is registered
- skin picker: Apply to all saves here and gives every other owner what the Skin tab's copy gives
- skin picker: Apply to all raises one reload popup naming every addon that needs it
- skin picker: Apply to all dismisses every queued picker, each onClose run, none shown
- skin picker: the gear saves, opens the page itself, then the Skin tab, then closes
- skin picker: in combat the gear opens nothing and the window stays up, not marked seen
- skin picker: the reset buttons and the arrow are Media's, and client art without it
- skin picker: the icons come from LibKa0s-Media-1.0, and are glyphs without it
- skin picker: the eye shows only with onPreview, and calls it
- skin picker: spec.strings translates the title, the buttons, the tips and a skin's name
- skin picker: nil with no Skin major, or for an owner that never registered
- skin picker: a pick to another skin previews with the overrides cleared, and writes nothing
- skin picker: a close or Escape puts back the overrides the window opened with
- skin picker: Apply writes the cleared overrides only when the saved skin's look changed
- skin picker: with no overrides a pick and Apply write no media half
- skin picker: a close keeps overrides something else set while a clearing preview was up
- skin picker: a fallback preview under a painting EllesmereUI keeps the overrides
- skin picker: the gear after a clearing preview writes the skin, then every media half
- skin picker: two clearing previews, then Apply, write the media once
- skin picker: a tooltip title takes gtip.title, read at hover, Ignore settings panel or not
- skin picker: a long tooltip wraps
- skin picker: under Ka0s Default a tooltip title is the client's gold, written out
- skin picker: the header reads settings, close, the gear moved into it from the dropdown row
- skin picker: every header control shows a tooltip on enter and hides it on leave

### test_options_skin_picker_shared.lua (10)

- skin picker: two instances on one library: the second owner queues, and shows when the first closes
- skin picker: a queued owner waits out combat and shows when it ends
- skin picker: a queue dismissed while waiting out combat shows nothing when combat ends
- skin picker: a queued owner is shown after Apply and after the gear, too
- skin picker: HideSkinPicker takes a queued owner out unseen, and a shown one down with onClose
- skin picker: one instance's second owner queues behind its first, each refreshed only by its own
- skin picker: with the client's own OnHide, one instance's first owner closing leaves the second up
- skin picker: with the client's own OnHide, onClose still runs once per showing, by every route
- skin picker: a skin registered after the list was built gains its row at the next show's open
- skin picker: onClose runs once per showing, by every route

### test_options_skin_picker_close.lua (13)

- skin picker close: the list listens for GLOBAL_MOUSE_DOWN only while it is open
- skin picker close: a press outside the window closes the list, the window stays up
- skin picker close: a press on a row or the gutter between rows does not close before the pick
- skin picker close: a press on the dropdown button leaves it to the button's own toggle
- skin picker close: a press on the window's body or title closes the list
- skin picker close: a press on the eye closes the list and the eye still runs
- skin picker close: a press on the gear closes the list and the gear still runs
- skin picker close: two open pickers' lists close independently
- skin picker close: Escape still closes the window, the open list and its listener with it
- skin picker close: a list hidden by another route lets go and closes nothing on the next press
- skin picker close: an open list hidden with its window's parent listens again when shown
- skin picker close: a press arriving after the list closed calls nothing and lets go
- skin picker close: without Core's SafeRegisterEvent the list registers nothing and still toggles

### test_options_skin_picker_default.lua (15)

- skin picker default (Retail): the close control on a new profile stores ka0s
- skin picker default (Retail): Escape after a preview undoes it and stores ka0s
- skin picker default (Retail): Apply with no pick stores ka0s
- skin picker default (Retail): a skin the player chose is never overridden
- skin picker default (Retail): the host's own close stores nothing, a later player's close does
- skin picker default (Retail): Apply to all leaves every owner on ka0s
- skin picker default (Forever): the close control on a new profile stores forever
- skin picker default (Forever): Escape after a preview undoes it and stores forever
- skin picker default (Forever): Apply with no pick stores forever
- skin picker default (Forever): a skin the player chose is never overridden
- skin picker default (Forever): the host's own close stores nothing, a later player's close does
- skin picker default (Forever): Apply to all leaves every owner on forever
- skin picker default: a queued picker dismissed with no copy seam still stores the default
- skin picker default: a close in combat writes nothing until combat ends
- skin picker default: a skin chosen during combat is kept when the parked settle runs

### test_options_skin_picker_preview.lua (23)

- skin picker preview: OptionsSkinPicker is minor 16, with the eye's per-mode words
- skin picker preview: a fresh show with the surface hidden and the mode off enters it, then raises
- skin picker preview: a host with no isShown counts as hidden
- skin picker preview: a shown surface, or a mode already on, is not entered and not undone
- skin picker preview: a repeat call while up neither records again nor enters again
- skin picker preview: the eye toggles the mode, lit while on, with an on and an off tooltip
- skin picker preview: the tooltip is worded per mode, and the glyph dims without Media
- skin picker preview: the eye refreshes the window's raise and survives a raising hook
- skin picker preview: every close route turns off what the picker turned on, before onClose
- skin picker preview: Apply to all restores this owner's mode too
- skin picker preview: an eye that turned off a mode on at open turns it back on at the close
- skin picker preview: the eye turned back to the opening state leaves nothing to undo
- skin picker preview: a refused enter changes nothing, so the close undoes nothing
- skin picker preview: a hide of UIParent (Alt-Z) is not a close
- skin picker preview: a restore refused in combat runs when combat ends
- skin picker preview: two owners: each records its own, and A restores before B enters
- skin picker preview: Apply to all dismisses a queued owner without entering or restoring it
- skin picker preview: HideSkinPicker on a queued owner's instance touches nothing of it
- skin picker preview: a spec with only onPreview keeps the one-shot eye: no enter, no restore
- skin picker preview: with both, spec.preview wins and onPreview is never called
- skin picker preview: an incomplete spec.preview is ignored, and the eye hides without onPreview
- skin picker preview: an eye dimmed under spec.preview is lit again for a later onPreview-only show
- skin picker preview: a click on the hovered eye rewords the tooltip it shows

### test_options_skin_picker_faces.lua (15)

- skin picker faces: a SetFont answering false keeps a named row in the template's face
- skin picker faces: a SetFont answering nil keeps a named row in the template's face
- skin picker faces: a SetFont answering a raise keeps a named row in the template's face
- skin picker faces: a SetFont answering true, or nothing with the face read back, keeps the face
- skin picker faces: every skin's body face is preloaded before the list can open, and no other
- skin picker faces: a copy without the preload shows its rows
- skin picker faces: every open dresses each row, then again next frame, font and text through an empty string
- skin picker faces: a list closed before the next frame is left alone
- skin picker faces: a closed list is not dressed by a repaint
- skin picker faces: a skin switch under an open list dresses each row, which keep their names and faces
- skin picker faces: a pick's repaint leaves the next open dressing every row
- skin picker faces: a later showing of the same window still dresses on open
- skin picker faces: a host's name for a skin survives the redress
- skin picker faces: a name that measures nothing next frame takes the template's face, and the next open tries its own
- skin picker faces: a client without C_Timer dresses at once and raises nothing

### test_options_skin_picker_rows.lua (53)

- skin picker rows: Font, Texture, Font outline and Scope, in order, in a window at most 10% wider
- skin picker rows: the rows wear the Skin tab's words, list and leading previewing row
- skin picker rows: a tab copy and the picker read one list (lib-level helpers)
- skin picker rows: a font pick previews with no write, Apply saves it with every media half
- skin picker rows: closing puts back font, texture, outline and scope, with no write
- skin picker rows: an outline taken back to the default in one showing saves nothing
- skin picker rows: Apply saves the outline and the scope through the owner's seam
- skin picker rows: the gear saves them as Apply does
- skin picker rows: a write from elsewhere during a preview survives the close
- skin picker rows: another skin clears the font and texture override, and the rows show it (D-10)
- skin picker rows: a font chosen under a previewed skin goes when the skin moves again
- skin picker rows: a font picked over a cleared override, then Apply, writes the new one
- skin picker rows: a reset button is disabled while its half is the skin's own, and says what it does
- skin picker rows: the reset icons draw the client's art, which no consumer's icon prune can take
- skin picker rows: Ignore fonts disables the Font outline, as on the Skin tab
- skin picker rows: Apply to all carries font, texture, outline and scope, as the Skin tab's copy does
- skin picker rows: combat refuses a row and the row goes back to what is worn
- skin picker rows: a window shown in combat draws its rows disabled
- skin picker rows: the open skin list lays over the rows at T8, and the window keeps its height
- skin picker rows: using a row closes an open skin list
- skin picker rows: the widgets are acquired for a showing and released at its close
- skin picker rows: a reset closes the open pull-out before its list is rebuilt
- skin picker rows: a skin pick, the skin dropdown and the window's body close an open pull-out
- skin picker rows: the eye and a refused Apply close an open pull-out too
- skin picker rows: a change of looks from elsewhere closes an open pull-out
- skin picker rows: another addon's focused dropdown is not the picker's to close
- skin picker rows: a row disabled in combat wakes when combat ends
- skin picker rows: a window shown in combat wakes when combat ends
- skin picker rows: the watch is throttled and redraws once
- skin picker rows: rows never drawn locked run no watch and an open pull-out stays
- skin picker rows: closing a window drawn locked leaves it no watch
- skin picker rows: standing down a window drawn locked leaves it no watch
- skin picker rows: a shown picker registers no event at all, in or out of combat
- skin picker rows: a reset icon's foot is its bar's, AceGUI's labeled height
- skin picker rows: the media rows sit under the Skin tab's heading
- skin picker rows: no Skin:SetOverride draws no heading for rows it did not draw
- skin picker rows: a tab write stores no font the picker only previewed
- skin picker rows: a tab write stores no outline the picker only previewed
- skin picker rows: a tab scope flip stores no half the picker only previewed
- skin picker rows: a tab write stores no override a pending skin pick cleared
- skin picker rows: a tab write moves what the picker measures from
- skin picker rows: a dismissal after a tab write puts back the tab's, not the opened
- skin picker rows: the tab's copy carries no preview to the other owners
- skin picker rows: Apply saves the scope applied now, not the one the row last previewed
- skin picker rows: the rows are painted, repaint on a skin pick, and wear the skin under Ignore settings panel
- skin picker rows: a released row goes back to the pool under the panel's ordinary rule
- skin picker rows: show loads the skins' faces and the override's, and the pull-out loads every face
- skin picker rows: a lazy acquire leaves the next picker's preload as it was
- skin picker rows: with no write seam the picker offers nothing it could not save
- skin picker rows: without LibSharedMedia a media row offers the skin's own entry alone
- skin picker rows: without the stock Dropdown the media rows are plain Dropdowns
- skin picker rows: the EllesmereUI source keeps the rows, as the Skin tab does
- skin picker rows: a Skin major without the seams draws the window as before

### test_options_skin_picker_warm.lua (13)

- skin picker warm: the skin list's rows are made on the list's first open, not in the show
- skin picker warm: a row made on the open wears the state the dropdown shows
- skin picker warm: a later show makes no row, and a pick from a kept row still previews
- skin picker warm: a skin registered after the list was built gains its row at the next open
- skin picker warm: lib.__pickerFaces lists every skin's body face, kept until a skin registers
- skin picker warm: a face LibSharedMedia cannot fetch yet is not kept
- skin picker warm: with LSM's registrations watched, a list missing a face is kept until a font registers
- skin picker warm: skinPickerWarm = "idle" queues the warm once a session; a host without it queues none
- skin picker warm: the warm's step loads skin faces until its budget is spent, at least one a step
- skin picker warm: a show before the warm ran starts it and loads no other skin's face in its frame
- skin picker warm: with no host opted in a show loads the faces itself, as minor 14 did, and arms nothing
- skin picker warm: a show after the warm finished loads nothing new and starts nothing
- skin picker warm: without a stepper the show loads every skin's face itself

### test_options_skin_verb.lua (7)

- skin verb: SkinVerb is a member, and its four words are ASCII
- skin verb: shows the picker on a profile that has already seen it, with the same spec
- skin verb: in combat it shows nothing and prints the gray line on every call
- skin verb: with another owner's picker up it queues, says so, and shows when that one closes
- skin verb: a repeat while its own picker is up refreshes the one window
- skin verb: without the Skin major, or for an unregistered owner, skins are unavailable
- skin verb: spec.strings translate the verb's words

### test_options_skin_notice.lua (6)

- skin notice: the first addon claims it and shows the picker, the next records and stays quiet
- skin notice: an addon that has seen it silences one that loads after it (SG-L3)
- skin notice: a stood-down host records what it can and shows nothing
- skin notice: a recorded version passes it by, and a higher notice version shows it again
- skin notice: in combat nothing is claimed or recorded, and the next ask after it shows
- skin notice: a store without both halves is refused

### test_options_skin_notice_arm.lua (11)

- skin notice arm: OptionsSkinPickerQueue is at minor 4 and every instance carries SkinNoticeArm
- skin notice arm: out of combat Ask shows the notice exactly as SkinNotice does, and arms nothing
- skin notice arm: in combat Ask arms ONE retry, and the retry after combat shows it
- skin notice arm: Cancel puts the retry out, so nothing fires on a stood-down addon
- skin notice arm: a stood-down host records only, and a retry that fires stood down does nothing
- skin notice arm: a stand-down while a retry waits cancels it on the next ask
- skin notice arm: a spec function is built on every ask, the retry's included
- skin notice arm: the host's own scheduler and canceler are used when given
- skin notice arm: with no timer to arm, a combat ask answers combat and never recurses
- skin notice arm: a raising isStoodDown or spec builder costs the ask, not the host
- skin notice arm: a scheduler that runs at once never recurses, and arms nothing

### test_options_idsuggest.lua (29)

- IdInput suggestions: exact, then prefix, then a word, then anywhere; shorter first
- IdInput suggestions: one name's rows sort by rank, then by id
- IdInput suggestions: at most ten rows, then a line saying how many were left out
- IdInput suggestions: digits match ids by prefix; a name needs two letters
- IdInput suggestions: two letters means two characters, not two bytes
- IdInput suggestions: every rank is its own row, labeled, beside the others
- IdInput suggestions: a spell's rank is the client's subtext
- IdInput suggestions: a click adds that row's id once, through onAdd, and closes
- IdInput suggestions: Up and Down move the highlight, and Enter adds it
- IdInput suggestions: Enter with no row highlighted still refuses a shared name
- IdInput suggestions: a shared name the bags or the spellbook carry is refused, not one rank added
- IdInput suggestions: typing drops the highlight, so Enter never takes a row the text left
- IdInput suggestions: a shared name refused by Add, or before the pause, lists its ranks
- IdInput suggestions: a shared name refused after a lookup lists its ranks
- IdList suggestions: a pick reaches onAdd and rebuilds the list
- IdInput suggestions: Escape, focus loss, a hidden panel and a release close it
- IdInput suggestions: typing is debounced, and a released box's pending update is dropped
- IdInput suggestions: items in the bags and spells in the spellbook need no candidates
- IdInput suggestions: a missing source, a raising candidates() or no info costs nothing
- IdInput suggestions: an uncached candidate joins the list once it is named
- IdInput suggestions: a host kind with base = "item" shows each rank's tier and color
- IdInput suggestions: a based host kind's own false wins over its base
- IdInput suggestions: the id a based kind's resolve answers for a pick is the one added
- IdInput suggestions: a based kind built per render is collected with its view
- IdInput suggestions: a based host kind's resolve still decides what a pick adds
- IdInput suggestions: any library kind can be a base; its ranks and fields come with it
- IdInput suggestions: a based host kind is offered its base's client ids, ranked as the base ranks them
- IdInput suggestions: a host kind with no base is offered nothing of the client's
- IdInput suggestions: the shared-name check reads one source through a based kind and its base

### test_options_idsuggest_frames.lua (15)

- IdInput suggestions: one dropdown per instance, whatever the renders
- IdInput suggestions: a box pooled into a second render is hooked once
- IdInput suggestions: a box pooled into another instance wakes no list of the first's
- IdInput suggestions: a released box lets its render's index go
- IdInput suggestions: Enter in a box that no longer owns the dropdown submits its text
- IdInput suggestions: a box that left before the pause shows nothing
- IdInput suggestions: focus lost to the dropdown itself goes back to the box
- IdInput suggestions: one render names at most 2000 ids
- IdInput suggestions: a raising info costs that id's row, not the list
- IdInput suggestions: the dropdown is as wide as the box looks
- IdInput suggestions: a host kind's suggestTag is appended after the id
- IdInput suggestions: the start of combat closes a list a page opened
- IdInput suggestions: a list another page's box opened is not this release's
- IdInput suggestions: a focused pullout and the list both close at combat start
- IdInput suggestions: leaving combat does not reopen a list combat closed

### test_options_idlist_remove.lua (8)

- IdList removeStyle icon: an X leads every line, then the name; no Remove button and no checkbox
- IdList removeStyle icon: a click on the X calls onRemove and rebuilds the list
- IdList removeStyle icon: the X's tooltip is the remove string, a host's override honored
- IdList without removeStyle draws exactly as before: the name, then Remove or a checkbox
- IdList removeStyle icon: drawn disabled, the X is disabled
- IdList removeStyle icon: the X lights its whole hit area, not just the art inside it
- IdList removeStyle icon: the highlight goes back onto the art when AceGUI takes the X back
- IdList removeStyle icon: an AceGUI whose Icon has no textures still draws the X

### test_skin_marks.lua (18)

- skin marks: S.Mark draws the art in icon.tint, and a skin switch repaints it
- skin marks: S.Mark takes a meaning token
- skin marks: a panel-scoped S.Mark keeps the client art on an ignored panel, live both ways
- skin marks: S.Mark ignores a target that is not a texture
- skin marks: S.MarkText writes the mark at its size in the token's bytes
- skin marks: with the Scope cleared the id list's X is the Ka0s close icon
- skin marks: the id list's Ka0s X wears icon.tint
- skin marks: on an ignored panel the id list's X stays the client atlas
- skin marks: lib.__chromeMark answers nil without a registered owner or a known name
- skin marks: an owned dropdown with no art draws the Ka0s chevron and a tinted check
- skin marks: a host's art wins, and an ignored panel's dropdown keeps its client rung
- skin marks: an owned dropdown's marks follow a skin switch and the Scope, live
- skin marks: a skin switch leaves a host's own dropdown art alone
- skin marks: an unowned dropdown is what it was
- skin marks: an owned strip's icon wears icon.tint, a skin switch repaints it
- skin marks: an owned drag handle with no art draws the Ka0s info and close icons
- skin marks: a panel drag handle's marks follow the Scope live, and a host's art stays
- skin marks: lib.__ownedMark answers for an owner, and not for a panel control it ignores

### test_skin_ace_confirm.lua (13)

- confirm box: raised from a Ka0s profile page with the Scope cleared, it wears the skin
- confirm box: the font is on before Ace measures the text
- confirm box: hiding gives every part back, and it is stock for whoever raises it next
- confirm box: it wears the skin every time, Open's redraw included
- confirm box: another addon's delete stays stock, before, after and while ours is open
- confirm box: the shared AceDBOptions tables are not written, nor another database's
- confirm box: the row keeps every field but its confirm, and every other row is the same table
- confirm box: an owner ignoring its settings panel keeps the client's box, live both ways
- confirm box: a table AceDBOptions did not hand out, or another confirm row, is left alone
- confirm box: nested under an addon's own group, the row is found by its path
- confirm box: a box another skinning addon took is left to it
- confirm box: Ka0s Default paints it too
- confirm box: no AceConfigDialog on the client paints nothing and raises nothing

### test_skin_step_arrows.lua (11)

- step arrows: S.ScrollBar draws the Ka0s chevrons in icon.arrow, stock art faded, Ka0s Default too
- step arrows: a skin switch repaints them
- step arrows: a NAMED bar's buttons are found by name when the keys are absent
- step arrows: hover takes icon.hot, a disabled button scroll.thumbOff, both live
- step arrows: unpainted, the stock art is back, the mark gone and its hooks inert
- step arrows: without an owner's art the stock buttons stay
- step arrows: a bar with no step buttons, the console's, paints as before
- step arrows: an AceGUI ScrollFrame's bar wears them, and a release gives the pool stock art
- step arrows: a page's bar painted by both SkinAce and S.ScrollBar is one mark, and comes back whole
- step arrows: an ignored settings panel keeps the client's buttons, live both ways
- step arrows: a MultiLineEditBox's bar wears them

### test_skin_ace_dropdown.lua (7)

- skin ace dropdown: a Dropdown is the skinned dropdown, label left, one chevron, no gold button
- skin ace dropdown: a disabled Dropdown's chevron reads in text.disabled, and back
- skin ace dropdown: a released Dropdown is stock: right-aligned, the gold button back, no chevron
- skin ace dropdown: the media pickers paint the same, their preview's anchors untouched
- skin ace dropdown: Ignore settings panel keeps the stock row, gold button and all
- skin ace dropdown: with no Media to draw a chevron, the gold button stays
- skin ace dropdown: an open pull-out's check marks take check.mark, and are stock on close

### test_widgets_small_misses.lua (12)

- small misses: Ka0s Default's new tokens draw what it drew, every other skin's its own role
- small misses: a stock close button's x wears the skin's body face, and Ignore fonts gives it back
- small misses: a skinned copy window wears win.bgDense over a host's backdrop
- small misses: the carried copy takes the body face and the mark's tint, and a host's color wins
- small misses: an owner-less list after a skinned one gets the ghost's template back
- small misses: an owned menu's glyph column reads font.mono at the host's size
- small misses: Ignore fonts and an owner-less menu keep the host's glyph face
- small misses: S.GetFont('mono') answers font.mono, or nil rather than a proportional face
- small misses: an owned list's fill and edge are the skin's, read on every show
- small misses: an owner-less list, and a panel list on an ignored panel, follow the box
- small misses: a glow naming an owner and no color draws the skin's glow.color
- small misses: a host's glow color wins, and an unregistered owner or none stays LCG's

### test_title_shape.lua (10)

- title shape: the console's bar is the skin's title.height
- title shape: the copy window's bar is the skin's title.height, and the text clears it
- title shape: the perf panel's title sits on the band's middle, with its close
- title shape: the sim panel's title sits on the band's middle, with its close
- title shape: opts.place takes title.height and centers the text under Ka0s Default
- title shape: without opts.place the bar and its anchors are the host's
- title shape: a skin's alignment places the text, clear of what the host reserved
- title shape: a right-aligned skin measures in from the right, 8 px unless reserved
- title shape: a live switch places the text again
- title shape: placing a bar with no text still takes the height

### test_shell_band.lua (8)

- shell band: on a backdrop window the top band draws above the backdrop's fill, in every skin
- shell band: the window gradient, its art and the bottom bar keep their sublevels
- shell band: a window with no backdrop keeps its band at -5 over its own fill
- shell band: a host that paints Shell twice ends with its own title bar as the one band
- shell band: every library window shows the band, through every skin switch
- shell band: no frame the library paints with noTopBar draws a band
- shell band: the skin picker shows the band
- shell band: a toast draws no band, in any skin

### test_header_band.lua (11)

- header band: Shell lays the band at its own inset and title.height, in every skin
- header band: the band is kept under noTopBar, and S.Band before Shell is the same frame
- header band: under the EllesmereUI source the band is its 25 px bar, flush with the top
- header: every child is on the band's middle, in every skin, through every switch
- header: the controls chain in from the band's edges, and the title clears them
- header: an entry may name its own width and offset
- header: the title follows the skin's title.align, and the caller's align wins
- header: a drag strip takes the band's whole rect
- header: every library window's header is on its band, in every skin
- header: the skin picker's title and close are on its band
- header: a window with no skin owner keeps its own anchors

### test_header_title_bound.lua (8)

- title bound: a CENTER title that fits stays centered between symmetric bounds, one line
- title bound: a CENTER title too long to center slides LEFT and stops before the marks
- title bound: LEFT and RIGHT titles take a second anchor at the far side
- title bound: a resize lays the title again, and a skin switch's replay keeps the bound
- title bound: with a tail the title is one point sized to its text, the tail kept clear
- title bound: before the bar has a width the title keeps its one point; an unknown title is nil
- title bound: S.TitleBar's opts.place bounds its title by the reserve on both sides
- title bound: a folded window's mode word follows the title text, clear of the marks

### test_skin_font_role.lua (4)

- skin font role: S.Font(fs, "title") draws the title role's face and size, and keeps the color
- skin font role: a color after the role is painted, and an unknown role draws the body
- skin font role: a skin switch replays the role, and the color stays the host's
- skin font role: Font is still in the facade's vocabulary, and a nil string draws nothing

### test_options_header_layout.lua (10)

- header layout: without layout the builder gets two arguments and no group is made
- header layout: Flow hands a parented, shown, laid-out SimpleGroup as the third argument
- header layout: List and Fill are taken, anything else is no layout
- header layout: the group takes the band frame's width
- header layout: an IconChooser drawn into the group lands in it
- header layout: OnSizeChanged re-flows the live group and does nothing on a stale one
- header layout: a re-render releases the previous group one render late, its hook cleared
- header layout: the band and its divider are the same with or without layout
- header layout: without AceGUI the band is drawn and the builder gets a nil group
- header layout: OptionsHeader is at minor 2 or later

### test_options_switched.lua (25)

- switched: only the subsection the selector names is drawn, its heading with it
- switched: equals may list several values; the row shows for any of them
- switched: a group's afterGroup hook fires after its last DRAWN row, once
- switched: changing the selector re-renders the page once, on the next frame
- switched: a write from anywhere (a slash set, a reset) re-renders too, once per change
- switched: a selector that cannot be read shows its rows rather than losing them
- switched: rows without shownWhen render as before, and no selector watcher is added
- switched: a bound (path-less) selector reads and is watched through its record
- switched: two selectors changing in one frame cost one re-render
- switched any: a section shows while either selector chooses it, both when both differ
- switched any: a change to either selector re-renders once, on the next frame
- switched any: a clause whose read raises reads as shown; a malformed clause is skipped
- switched any: an any with no well-formed clause, or an empty any, switches nothing
- switched: a copy without OptionsSwitch.lua draws every row and adds no watcher
- switched any: the single-path form is unchanged beside it
- switched: OptionsSwitch.lua is its own file of the major, paired on the shell's minor
- switched all: the Character Ledger case -- drawn only while every clause holds
- switched all: a change to either selector re-renders once, on the next frame
- switched all: any and all nest either way, and every nested path is a selector
- switched all: malformed clauses are skipped; an all with none well-formed switches nothing
- switched all: a clause whose read raises reads as holding; the others still decide
- switched all: a cyclic shownWhen neither hangs nor loses its row
- switched all: the part past the depth cap is left out, its formed siblings still decide
- switched all: with both any and all on one node, both must hold
- switched all: OptionsSwitch minor 2 carries the AND form

### test_options_media.lua (43)

- media: lib.__MediaWidgetType maps a kind, its LSM30_* and its own type name to one type
- media: no stock Dropdown registered, so no picker, and the caller draws a plain Dropdown
- media: registering twice leaves the constructors alone and touches no other type
- media: the file is its own file of the major, paired on the shell's minor
- media: the order puts a leading row first and its text is the list's
- media: a list with no order sorts by its text, and no list means every key of the kind
- media: a stored key the list lacks still shows, and the host's table is not written
- media: a value leaving the list leaves no row behind
- media: the closed row and an opened row draw in the entry's own face
- media: a leading row previews the key it stands for, closed and open
- media: a key LSM cannot resolve keeps the plain face and raises nothing
- media: statusbar, border and background entries draw a swatch of that art
- media: a sound row's play button plays that sound, and a click on it is not a pick
- media: CreateMediaPicker makes the picker for a kind, its LSM30_* or its own type name
- media: CreateMediaPicker answers nil for no media kind, and with no stock Dropdown to build on
- media: CreateMediaPicker's lazy option leaves the faces for the first open
- media: CreateMediaPicker takes the host's AceGUI handle when given one
- media: faces are preloaded before the rows draw, and a load dresses them again next frame
- media: a picker drawn in the tick that preloaded its face dresses again next frame
- media: acquired while the stepped preload runs, a font picker loads only its own face
- media: a swatch picker on an acquire asks for no next frame
- media: a picker released before that next frame does nothing
- media: release puts the face, the previews and the rows back, into this type's own pool
- media: a pooled row that made room for a swatch gets its text width back
- media: a released swatch and play button hide, and a stock Dropdown stays stock
- media: disabling dims the swatch
- media: the skin paints a picker as a Dropdown and the preview survives its font
- media: an open pull-out wears the menu tokens
- media: a picker never closes on its first entry: no value is blank, a value is its key
- media: a painted picker's speaker is the Ka0s icon in icon.tint; an unowned one is the client's
- media: a painted picker's swatch takes icon.tint; an unowned one its typed gray
- media: a closed painted picker's swatch takes icon.tint; an unowned one its typed gray
- media: a border swatch sits on input.bg when painted, on its typed fill when not
- media: border and sound rows sit on the stock bar, level with the page's other controls
- media: with no LibSharedMedia the picker still lists, picks and shows its text
- media: with no SharedMediaWidgets an LSM30_* row of every kind draws the matching picker
- media: a registered LSM30_* type does not win: the row is still our picker
- media: a row naming Ka0sMedia_* draws it, a host's own registered type is left alone
- media: with no picker to draw, a registered LSM30_* row keeps its type
- media: with no picker to draw, an LSM30_* row is the stock Dropdown
- media: the Skin tab's font and texture rows are pickers led by a previewing row
- media: a Skin tab pick writes through the same seam and keeps the row a picker
- media: without a picker the Skin tab's rows are stock Dropdowns

### test_options_icon_chooser.lua (22)

- icon chooser: the Options major gains OptionsIconChooser (minor 3) and O.IconChooser
- icon chooser: the label over one row of preview, gap, Choose icon..., clear and swatch
- icon chooser: no pick draws the default, and there is nothing to clear
- icon chooser: a glyph is drawn whole and its swatch is live in its color
- icon chooser: drawing the row builds no browser and loads no game icon list
- icon chooser: Choose icon... opens the browser on the stored pick; Choose writes and repaints
- icon chooser: the clear goes back to the default through choose(nil, nil)
- icon chooser: the swatch writes a glyph's color, white as none, only when it changed
- icon chooser: the swatch hides the color picker it opened when it is released
- icon chooser: the swatch's picker tracking leaves nothing on the frame AceGUI pools
- icon chooser: in combat nothing opens and nothing is written
- icon chooser: a combat that starts while the browser is open refuses its Choose
- icon chooser: with the browser major absent the row is drawn disabled and says why
- icon chooser: a page drawn disabled draws the row disabled
- icon chooser: a FileDataID-only row has no swatch, a game-icons browser and takes ids only
- icon chooser: the host's own lease is opened with the stored pick and the opener's fields
- icon chooser: the host's stand-down closes the instance's lease and refuses opens until stand-up
- icon chooser: a FileDataID-only row hands fileIdOnly to the host's own lease in the request
- icon chooser: the instance's stand-down leaves a host's own lease alone
- icon chooser: the words come from spec.L by key, read with rawget, and spec.label
- icon chooser: a refresh repaints from the store; a released row stops painting
- icon chooser: a raising get draws the default and reports, without costing the page

### test_options_combat.lua (33)

- combat: a page shown in combat is covered and not drawn, and the window is left alone
- combat: the cover is built out of combat, hidden, and takes the mouse and the wheel
- combat: REGEN_DISABLED covers an open tabbed page above its tab strip
- combat: REGEN_DISABLED covers a page's nav rail, and a rail click in combat is refused
- combat: a widget write is refused and the widget put back
- combat: the notice comes back once per combat, not once per session
- combat: the page's Defaults — header button and footer control — are refused
- combat: a library button's click is refused
- combat: a session checkbox is refused and put back
- combat: a color commit is refused and the swatch put back
- combat: a page banner's selection is refused and the dropdown put back
- combat: a tab click is refused and the page stays on its tab
- combat: SelectTab refuses in combat
- combat: a structural refresh in combat waits; the page renders when combat ends
- combat: a page first shown in combat renders when combat ends, and is never re-opened
- combat: a clean open page runs its refreshers when combat ends, not its renderer
- combat: a hidden page is left for its next show
- combat: REGEN_DISABLED closes the library's own dropdown pullout on an open page
- combat: another addon's focused widget is left alone
- combat: out of combat nothing changes
- combat: one event frame for the library, dispatching through lib at call time
- combat: the lock predicate is the flag or the client's lockdown
- combat: with no page shown the library holds no registration and shows no frame
- combat: a page's show registers the events and the last hide unregisters them
- combat: a page hidden in combat drops its cover and lets go of the events
- combat: a page shown mid-combat is locked off InCombatLockdown alone
- combat: a page hidden without OnHide is let go at the next combat edge
- combat: a registration an older copy left is dropped when nothing is shown
- combat: CreateOptionsPanel in combat registers nothing and waits for REGEN_ENABLED
- combat: the end of combat registers the parked panel once and lets go of the event
- combat: a second CreateOptionsPanel while parked is a no-op
- combat: an event other than REGEN_ENABLED leaves the park armed
- combat: OpenOptionsPanel answers false in combat, true when opened, nil with no category

### test_options_combat_debug.lua (16)

- opt combat debug: Options is at 27 or later, with the six files the lines touch at their floor
- opt combat debug: every refused write is one line naming the row; the notice stays once
- opt combat debug: a color commit refused names its row
- opt combat debug: a drag's throttled color and live-slider commits are one line each
- opt combat debug: the page's Defaults, header button, footer control and RestoreDefaults
- opt combat debug: a library button (Reset all settings) names its text
- opt combat debug: a session checkbox names its label
- opt combat debug: a tab click and SelectTab name the tab
- opt combat debug: a nav rail click names the entry
- opt combat debug: a page banner's selection and action name themselves
- opt combat debug: a page shown under the lock writes one line naming it
- opt combat debug: an id list toggle and remove are one line each
- opt combat debug: a parked registration writes the parked line, then the flush line
- opt combat debug: the line is built only under the lock and with a debug to write to
- opt combat debug: no debug on the descriptor is silent, and the chat is unchanged
- opt combat debug: a debug that is not a function is ignored

### test_options_refuse_combat.lua (5)

- refuse combat: O.RefuseInCombat is the library's own refusal, published
- refuse combat: out of combat it answers false, prints nothing and logs nothing
- refuse combat: in combat it answers true, one notice, one Cfg line per distinct act
- refuse combat: the notice and the lines re-arm at the end of combat
- refuse combat: Options is at minor 41 or later

### test_options_pullout_close.lua (24)

- pullout close: opening a dropdown on a Ka0s page listens for a press
- pullout close: a press outside closes it, with any button
- pullout close: a press on the pullout (a row) does not close it
- pullout close: a press on the pullout's scrollbar does not close it
- pullout close: a press on the owning dropdown does not close it
- pullout close: a dropdown on a Ka0s window closes too
- pullout close: an AceDBOptions Profiles dropdown under a Ka0s page closes
- pullout close: another author's AceGUI dropdown keeps AceGUI's behavior
- pullout close: focus moving to another author's dropdown lets go, closing nothing
- pullout close: a focus taker with no pullout registers nothing
- pullout close: a pullout closed by a pick or the toggle lets go on the next press
- pullout close: the library's own closers leave a press that only lets go
- pullout close: a widget released while open is not touched
- pullout close: a widget released and acquired again, closed, is not touched
- pullout close: the panel hiding closes the pullout, and the next press lets go
- pullout close: a hidden page's dropdown left open is not a Ka0s surface
- pullout close: a second dropdown opening reads the current focus
- pullout close: arming twice hooks once
- pullout close: a newer AceGUI minor is hooked again
- pullout close: another addon's hook on SetFocus is not hooked over
- pullout close: no AceGUI, nothing armed
- pullout close: a ClearFocus that raises keeps the handler alive
- pullout close: an outside press in combat still closes it
- pullout close: the handler is looked up on lib when the press arrives

### test_options_compose.lua (39)

- compose: the instance carries every composer and every published constant
- compose: FontGroup emits the six canonical leaves in the canonical order
- compose: BorderGroup emits the four mandated leaves, and the toggle only when asked
- compose: BarGroup emits texture, opacity, color, companion -- in that layout
- compose: ColorPair emits exactly two rows, and names the companion after the swatch
- compose: FontGroup's font row answers a populated list, not a second closure
- compose: BorderGroup's border-style row answers a populated list
- compose: BarGroup's bar-texture row answers a populated list
- compose: a host whose own LSMValues returns a TABLE lands a frozen list, which is the breach
- compose: every color row is immediately followed by its companion, and starts a line
- compose: no composed row anywhere carries disabledIf
- compose: the class-color SOURCE is stamped on both halves of every pair
- compose: prefix composes the path, and page/group/subgroup reach every row
- compose: order starts where the caller said and steps by ten
- compose: keys, labels and defaults override without changing what the block IS
- compose: omit removes a row and leaves the survivors in the same relative order
- compose: extra rows are appended AFTER the mandated block, never interleaved
- compose: a composer never writes to the spec it was handed
- compose: MasterControls emits the six canonical rows and defaults its own group
- compose: testModePath adds one session-only Test mode row, on its own line after the console
- compose: minimapPath adds a stored Minimap button row, opening the line Test mode pairs on
- compose: Minimap button and Test mode render as ONE line, minimap first
- compose: either row alone still opens its own line
- compose: the debug console's path is verbatim and outside the block's prefix
- compose: frameless drops EXACTLY the four frame-only controls and nothing else
- compose: a frameless addon's lead button shares the pair with Reset all settings
- compose: a FRAMED addon's lead button takes its own row above the full pair
- compose: the tail draws the two resets as the tab's closing button pair
- compose: with no resetProfile the Reset all tooltip keeps its minor-4 wording, byte for byte
- compose: with resetProfile the Reset all tooltip says it resets the current profile only
- compose: with resetProfile and profilesPage the tooltip names Profiles -> Reset Profile
- compose: the descriptor moves the Reset all tooltip and nothing else Master controls draws
- compose: a shell that hands __AttachCompose no descriptor keeps the minor-4 tooltip
- compose: StrataTooltip over BACKGROUND..HIGH says the tiers and nothing more
- compose: StrataTooltip adds the dialog sentence when the row offers Dialog or above
- compose: StrataTooltip adds both sentences when the row offers Fullscreen Dialog or Tooltip
- compose: StrataTooltip over a non-table says the tiers alone
- compose: StrataTooltip takes each part from strings, which is how a host localizes it
- compose: StrataTooltip's default text is pure ASCII and names the Settings window

### test_options_compose_arm.lua (12)

- compose: a path-keyed call emits byte-for-byte what compose minor 3 emitted
- compose: the bind arm emits the same rows as the path arm, with the binding in place of path
- compose: a bound row's get and set reach the bind with the record field and the row
- compose: bind.record is enough to read, and an extra's own path is left alone
- compose: a bind with no setter, or with nothing to read, is refused when the block is composed
- compose: every maker reads a bound row through get and writes it through set, never the store
- compose: a bound row's refresher re-reads the record, so a write elsewhere repaints it
- compose: a row WITH a path is read through the descriptor even when it carries get and set
- compose: PanelMaster's three record-backed groups compose, in the order the editor draws them
- compose: a PanelMaster block writes through the registry and repaints off the live record
- compose: a bound row takes its pairWith partner, keyed by its field
- compose: disabledIf on a bound row reads the record through the bind, not the settings store

### test_options_compose_master.lua (20)

- compose master: the alpha row is labeled Master opacity, everything else unchanged
- compose master: each row's note appends one sentence to exactly that row
- compose master: notes.resetAll and notes.resetPosition append to the button tooltips
- compose master: an empty, non-string or omitted-leaf note changes nothing
- compose master: a keys rename does not stop the note
- compose master: the spec and its notes are never written, and two calls agree
- compose master: resetPositionTooltip replaces the Reset position tooltip
- compose master: lockIsPreview gives Lock frame the library's preview sentence
- compose master: the preview sentence names the player's own content (minor 3, LibKa0s#135)
- compose master: lockIsPreview with a testModePath is refused
- compose master: frameless with lockIsPreview emits no Lock frame row and does not raise
- compose master: frameless puts Minimap button beside Debug console
- compose master: framed with Lock frame omitted packs minimap and gives Test mode its own line
- compose master: with the console omitted too, frameless Minimap button opens its line
- compose master: the flow engine draws Debug console and Minimap button on one line
- compose master: the Test mode row declares default = false and stays session-only
- compose master: spec.defaults still overrides the Test mode default
- compose master: a reset through LibKa0s-Schema ends test mode, and a reset while off writes nothing new
- compose master: without testModePath the rows are unchanged by minor 2
- compose master: OptionsCompose is at minor 9 or later

### test_options_compose_sim.lua (19)

- compose sim: without isSimMode and toggleSim the tab is byte for byte what it was
- compose sim: with both hooks the tab gains one session-only Sim mode row
- compose sim: simPath moves the row, notes.simMode follows the tooltip
- compose sim: it follows Test mode and opens its own line when Test pairs beside Minimap
- compose sim: it pairs beside Test mode when Test opens its own line
- compose sim: with no Test mode row it pairs beside Lock frame
- compose sim: with neither Test mode nor Lock frame it takes Test mode's slot
- compose sim: the flow engine draws it beside Test mode and beside Lock frame
- compose sim: the row reads the live sim and toggles only on a change
- compose sim: ticking starts the sim, unticking stops it
- compose sim: a refused start leaves the box unticked
- compose sim: the combat lock's refusal reaches no toggle and leaves the box as it was
- compose sim: a sim started elsewhere shows on the next refresh and on the panel's show
- compose sim: Reset all settings stops a running sim and starts none
- compose sim: the spec is never written and two calls agree
- compose sim: an open, idle sim window reads ticked and one untick closes it (R7-L1)
- compose sim: ticking opens the sim window, the box stays ticked and follows show and hide (R7-L1)
- compose sim: Reset all settings closes an open, idle sim window (R7-L1)
- compose sim: OptionsCompose is at minor 19 or later

### test_options_compose_tooltips.lua (13)

- compose tooltips: an entry replaces exactly its leaf's tooltip, every other row byte-identical
- compose tooltips: a swatch's override ends with the class-color sentence
- compose tooltips: a companion's override has no class-color sentence appended
- compose tooltips: an empty, non-string or omitted-leaf entry changes nothing
- compose tooltips: a function entry is ignored, though a row's own tooltip may be one (LibKa0s#133)
- compose tooltips: a keys rename keeps the override
- compose tooltips: labels and tooltips together both apply
- compose tooltips: a prefixed block keys the override by the leaf, not the path
- compose tooltips: the bind arm applies the override
- compose tooltips: the spec and its tooltips table are never written, and two calls agree
- compose tooltips: MasterControls ignores tooltips (notes is its only route)
- compose tooltips: every golden is unchanged
- compose tooltips: OptionsCompose is at minor 10 or later

### test_options_compose_needs.lua (11)

- compose needs: every row each group composer emits ends with the tail, companions included
- compose needs: the string shorthand is the label
- compose needs: on a swatch the tail follows the class-color sentence
- compose needs: a tooltips override comes first, then the tail
- compose needs: `where` names the parent's place in parentheses
- compose needs: nil, empty or non-string labels emit byte-identical rows
- compose needs: extra rows are the host's and are left alone
- compose needs: the tail sets no disabledIf; it is wording only
- compose needs: MasterControls ignores it
- compose needs: the spec is never written
- compose needs: OptionsCompose is at minor 22 or later

### test_options_reset_tooltip.lua (7)

- reset tooltip: each host answers its own lib.STRINGS wording
- reset tooltip: follows a descriptor changed after New, as the button does
- reset tooltip: equals the tooltip MasterControls gives Reset all settings
- reset tooltip: the key-bindings tail follows after one space
- reset tooltip: an empty, nil or non-string tail adds nothing
- reset tooltip: notes.resetAll is the button's own and does not reach the member
- reset tooltip: OptionsCompose is at minor 11 or later

### test_options_skin.lua (22)

- options skin: a page with no registered owner is today's paint, call for call
- options skin: an owner-less page records nothing in the Skin major
- options skin: an owned page paints its header and an opaque backdrop from the skin
- options skin: a page whose CreateTexture answers the page keeps no backdrop and stays hidden
- options skin: an owned page's tab strip fades the client's art and wears the tab roles
- options skin: a settings tab's edge wraps its face and its glows take tab.glow
- options skin: an owned page's rail, drawer and cover paint from the skin
- options skin: a skin switch repaints the owned page with no reload, Ka0s Default included
- options skin: Ignore settings panel hands every piece of chrome back live, and off paints again
- options skin: Ka0s Default dresses an owned page like every skin
- options skin: an owner that registers after the page was built gets its skin on the next show
- options skin: two owners' pages stay apart
- options skin: the always-shown thumb takes the owner's tints, and is given back on release
- options skin: a pooled drawer head drawn for no owner leaves the owner's repaint
- options skin: the id list's help mark takes the skin's tints away from Ka0s Default
- options skin: the keybind rows take the skin's text roles away from Ka0s Default
- options skin: Ka0s Default colors the keybind rows in its own text roles
- options skin: the id-suggestion popup takes the skin, Ka0s Default's edge included
- options skin: a landing page's command rows take the skin with the Scope cleared
- options skin: Ka0s Default's command rows keep their yellow and white with the Scope cleared
- options skin: a landing page's rows stay as typed under the Scope, with no owner, and off the row shape
- options skin: an id box's status line takes the skin's colors with the Scope cleared

### test_options_tooltip_skin.lua (9)

- tooltip skin: an owner-less page writes the previous minors' tooltip literals
- tooltip skin: an owner ignoring its settings panel gets the literals back
- tooltip skin: Ka0s Default's titles are white and the help mark's lines gtip.body
- tooltip skin: an owned page's titles take gtip.value and the help lines gtip.body
- tooltip skin: an owned page's body lines take gtip.line
- tooltip skin: under Ka0s Default a body line is the client's gold, written out
- tooltip skin: the key button's every body line takes gtip.line
- tooltip skin: a skin with no gtip.line leaves a body line the client's
- tooltip skin: a skin switch reaches the next hover with no rebuild

### test_options_tooltip_fn.lua (11)

- options tooltip fn: a string tooltip draws exactly as before
- options tooltip fn: a function tooltip is not called at build
- options tooltip fn: a function tooltip is called on every hover, and its answer can change
- options tooltip fn: nil, empty or a non-string answer draws the label alone
- options tooltip fn: a raising function draws the label alone and debugs once per row
- options tooltip fn: a raising function with no debug sink raises nothing
- options tooltip fn: a row's function receives its row, and a function desc reads the same
- options tooltip fn: every row maker takes a function
- options tooltip fn: SessionCheckbox and a button pair take a function
- options tooltip fn: a plain frame through HookScript resolves per hover too
- options tooltip fn: a secret answer is asked about first, and never compared or drawn

### test_options_chrome_skin.lua (15)

- chrome skin: an owned drawer's label and summary wear the skin's body face
- chrome skin: Ignore fonts gives the drawer's label and summary their template faces, live
- chrome skin: an owned drawer's chevron is desaturated and colored icon.arrow
- chrome skin: an owner-less drawer keeps the client's chevron, faces and hover art
- chrome skin: the drawer's and the nav entry's hover art take list.hoverArt
- chrome skin: Ignore settings panel gives the drawer and the rail their client look back, live
- chrome skin: a pooled drawer head drawn for no owner takes the client's look back
- chrome skin: an id list entry's highlight takes list.hoverArt and its gray text.disabled
- chrome skin: Ka0s Default and an owner-less list keep the client's highlight and |cff808080
- chrome skin: a released id list entry gives its highlight art back to the pool
- chrome skin: Ignore settings panel draws the id list's next render in the client's look
- chrome skin: an owned suggestion popup's rows, more line and id gray wear the skin
- chrome skin: Ka0s Default's suggestion rows keep the client's gray and highlight art
- chrome skin: an owner-less popup and an ignored panel draw the client's suggestion rows
- chrome skin: list.hoverArt is the client's art in Ka0s Default and WoW Default, the accent elsewhere

### test_icon_rule.lua (14)

- icon rule: the minors move with the icon rule
- icon rule: an id list entry's icon is cropped 0.08 a side through SetImage's own texcoords
- icon rule: an owned id list entry's icon is edged 1 px in icon.outline, over the image
- icon rule: a released id list label hands its edge back, so a pooled label shows none
- icon rule: an owner-less id list entry is cropped and draws no edge
- icon rule: an id suggestion row's icon is cropped 0.08 a side, owned or not
- icon rule: an owned id suggestion row's icon is edged in icon.outline, an owner-less one is not
- icon rule: an autocomplete row's icon is cropped 0.08 a side, owned or not
- icon rule: an owned autocomplete row's icon is edged in icon.outline, live, and hidden with its icon
- icon rule: an autocomplete row reused for an item with no icon keeps no visible edge
- icon rule: W.IconText is inline markup cropped exactly 8..92 of 100, at a size or the line's height
- icon rule: W.IconText takes an inset z, on the 100 grid, kept off the middle
- icon rule: every private crop in the payload reads ICON_CROP, never a literal
- icon rule: the inline crop is what MarkText's full-art markup is not

### test_options_compose_skin.lua (26)

- compose skin: the font and texture companions say where the skin is set; the border's does not
- compose skin: OptionsCompose is at minor 12 or later, and OptionsWidgets at 35 or later
- compose skin: fromSkin = false emits exactly the rows the three groups did
- compose skin: fromSkin appends one companion per picker, after the canonical rows
- compose skin: the canonical rows are unchanged beside the companion, and so is every list
- compose skin: omit and keys reach the companion like any canonical leaf
- compose skin: the picker shows the skin's value while its companion is set, its own otherwise
- compose skin: while the owner ignores fonts the font picker shows the stored face (R-1)
- compose skin: a rendered picker is disabled while the companion is set and the companion writes
- compose skin: a record-backed group reads its companion from the record
- compose skin: ResetToSkin sets companions to true and never writes the sentinel into a pick
- compose skin: Skin is at minor 3 or later
- compose skin: OptionsCompose is at minor 13 or later
- compose skin: BorderGroup fromSkin = 'icon' emits the same rows as fromSkin = true
- compose skin: the bar family is unchanged; the icon family also governs the thickness
- compose skin: the icon family's pickers show the skin's icon border while the companion is set
- compose skin: a rendered icon-family thickness slider is disabled with the style picker
- compose skin: OptionsCompose is at minor 17 or later
- compose skin: every family's companion starts on
- compose skin: a host's own default still wins, which is how a row stays put until its addon moves
- compose skin: the pickers start on Ka0s Default's own values, with or without a companion
- compose skin: a skin's None leaves the bar's rows live, showing the player's
- compose skin: a real style disables the bar's rows and Show border reads true
- compose skin: the icon family keeps its plain companion path
- compose skin: the bar family governs the thickness, and fromSkin = true still does not
- compose skin: flagsFromSkin = false leaves Font flags typed, for a host not drawing through S.FontFlags

### test_options_compose_flags.lua (6)

- compose flags: OptionsCompose is at minor 14 or later
- compose flags: flagsFromSkin = false is minor 13's Font flags row
- compose flags: flagsFromSkin leads with From skin and defaults to it
- compose flags: From skin's tooltip names the Skin tab's place as an options-ui-§21 location
- compose flags: fromSkin and flagsFromSkin together are the minimum font setting
- compose flags: omit, keys, defaults and labels reach the From skin row

### test_options_compose_follow.lua (13)

- compose follow: OptionsCompose is at minor 23
- compose follow: FontGroup with no fromSkin emits Use the skin's font, on and governing the picker
- compose follow: FontGroup with no flagsFromSkin leads Font flags with From skin and defaults to it
- compose follow: flagsFromSkin = false is minor 19's typed Font flags row
- compose follow: FontGroup emits Use the skin's color and Use the skin's shadow, both on
- compose follow: the swatch stays live and Font shadow is disabled while its companion is on
- compose follow: BarGroup, BorderGroup and ColorPair carry a color companion after their picker's
- compose follow: fromSkin = false is minor 19's block for all four composers
- compose follow: colorFromSkin = false and shadowFromSkin = false each take one part back
- compose follow: omit, defaults, labels and keys reach every companion
- compose follow: a companion the host writes in extra is kept and not emitted twice
- compose follow: a record-backed group binds its companions to the record
- compose follow: a rendered block draws the companions and Font shadow follows its own

### test_options_throttle.lua (4)

- throttle: a nil-returning scheduleTimer still gets ONE slider timer per window
- throttle: a nil-returning scheduleTimer still gets ONE color timer per window
- throttle: the window re-arms after it fires, for a nil-returning host
- throttle: a host whose timer answers a handle is unchanged

### test_perf_core.lua (81)

- lib: registers under its major with a schema and a default ring
- lib: New requires a name, an sv global and a lifecycle latch
- lib: New rejects a bucket entry with no key, in the library's own words
- lib: a ring of zero is clamped to one, not left to empty itself
- lib: a negative ring is clamped too
- lib: two instances share no state
- lib: bucket order and nesting come from the descriptor
- lib: the capture gate starts off
- lib: Note accumulates calls, total and max
- lib: Note tracks unrelated buckets independently
- lib: Note takes the observed parent, and defaults to claiming nothing
- lib: two different observed parents for one bucket are flagged, not overwritten
- lib: Note with no key names the caller instead of raising a table-index error
- lib: Reset clears every bucket and both fps arms
- lib: Open records nothing while the probe is off
- lib: Close with no matching open slot is a silent no-op
- lib: Open with no key names the caller instead of raising a table-index error
- lib: a real bracket records its elapsed ms to the named bucket
- lib: Open/Close feed the same buckets P.Note does
- lib: a bracket opened inside another records the enclosing key as its observed parent
- lib: an exit that forgot its Close is discarded, not credited with a later bracket's time
- lib: a leaked Open in window A does not parent a bracket in window B
- lib: EncodeJSON emits object keys in sorted order
- lib: EncodeJSON renders integral numbers without a decimal point
- lib: EncodeJSON renders fractional numbers to four places
- lib: EncodeJSON escapes quotes, backslashes and control characters
- lib: EncodeJSON emits arrays for sequence tables
- lib: EncodeJSON emits an empty table as an object
- lib: EncodeJSON coerces non-finite numbers rather than emitting invalid JSON
- lib: EncodeJSON encodes a whole record, not just its buckets
- lib: BuildRecord carries schema, source and label
- lib: BuildRecord derives avgFps and msPerFrame from the arms
- lib: BuildRecord reports zero delta when only one arm was sampled
- lib: BuildRecord computes the delta when both arms were sampled
- lib: BuildRecord snapshots buckets rather than aliasing them
- lib: a record names the addon that produced it
- lib: a nested bucket carries its parent into the record
- lib: a declared parent that never fired is emitted with zero counts when its child fired
- lib: every ancestor of a fired leaf is emitted, and an unrelated idle bucket is not
- lib: the zero-count parent travels into the JSON and prints as a zero row
- lib: a record stamps the host's interface version and the capture time
- lib: the record's context names the character's class
- lib: a canceled run takes its context stamp with it
- lib: a record built before Start has no context at all
- lib: a Note key the descriptor never declared still lands in the record
- lib: Save creates the perf global and appends the run
- lib: Save stamps the schema on the store
- lib: Save trims the ring to ringMax, dropping the oldest
- lib: Save traces a retention prune to the host log, and only when it prunes
- lib: a ring written under another schema is discarded, not converted
- lib: FormatReport emits its sections in reading order
- lib: FormatReport marks an unsampled arm rather than printing zeros
- lib: FormatReport prints both arms and the delta when both ran
- lib: FormatReport derives ms/s from the active seconds only
- lib: FormatReport warns that buckets nest
- lib: FormatReport omits buckets that never fired
- lib: FormatReport says (no bucket fired) under the header when the record has no bucket
- lib: FormatReport prints no (no bucket fired) line once any bucket fired
- lib: FormatReport indents a nested bucket under its parent
- lib: a declared parent nobody supplied is reported as declared, NOT as observed
- lib: a supplied parent is reported as observed
- lib: a parent observed somewhere other than the declared one is reported as the defect it is
- lib: observed containment travels into the record beside the declared value
- lib: a flat bucket set gets no nesting footer
- lib: Context captures character, spec, zone and group
- lib: Context reports solo when ungrouped
- lib: Context takes the namespaced spec reader before the bare global
- lib: Context reads the namespaced spec name where the bare global is gone (Forever shape)
- lib: Context reports party size and instance type
- lib: Context reports raid size
- lib: ContextLines folds the sub-zone into the location
- lib: ContextLines omits an empty sub-zone cleanly
- lib: ContextLines tolerates a record with no context
- lib: a host passing only the three required fields gets working defaults
- perf: an L whose metatable synthesizes every key does NOT mask the module's strings
- perf: a step label is never its own SCREAMING_SNAKE_CASE key
- perf: a REAL entry in an L that also has a fallback still overrides
- lib: Context captures the class name, not the token
- lib: Context keeps every field's default where its client reader is absent
- lib: Context keeps every field's default where its client reader answers nil
- lib: Context's spec is '?' with no spec index, and with an index reader but no info reader

### test_perf_run.lua (42)

- lib: suspend returns false when already suspended
- lib: resume returns false when not suspended
- lib: the suspended state is session-only, never persisted
- lib: starting an experiment logs it
- lib: stopping an experiment logs both arm durations
- lib: suspend and resume are logged
- lib: a no-op suspend or resume logs nothing
- lib: nothing is logged when no run is happening
- lib: an armed window samples nothing until combat begins
- lib: a window opens on combat and accumulates
- lib: a window closes when combat ends and stops accumulating
- lib: the walk between windows is never measured
- lib: measure b suspends the addon and measure a resumes it
- lib: window B still samples while the addon is suspended
- lib: re-arming a window zeroes it rather than averaging in
- lib: arming a window mid-combat closes the one already open
- lib: Measure is rejected outside an experiment
- lib: Measure rejects an unknown window token
- lib: Measure accepts either case
- lib: Stop closes an open window rather than discarding it
- lib: Stop detaches the sampler so an idle client pays nothing
- lib: the sampler ignores ticks once the experiment is over
- lib: Stop deliberately leaves a suspended host suspended
- lib: two completed windows produce a delta
- lib: recording start and end are announced to chat AND the debug log
- lib: the end announcement carries the duration and frame rate
- lib: the console log is plain text, free of color escapes
- lib: experiments are named A and B, never active/suspended
- lib: the run start is logged with its context
- lib: arming logs which experiment and whether the addon is suspended
- lib: measure b calls the host's suspend, measure a its resume
- lib: canceling a suspended run restores the host
- lib: the stopwatch is driven per window
- latch: Suspend takes the 'perf' hold and Resume gives it back
- latch: p.suspended reads the latch rather than a copy of it
- latch: assigning p.suspended raises rather than shadowing the latch
- latch: releasing the perf hold does NOT resurrect an addon `disabled` still holds down
- latch: the resume log line follows what actually happened
- latch: finish releases the hold before saving, and says which of the two happened
- latch: the perf hold is session-only and reaches no SavedVariables
- sampler: the capture lives in PerfSampler.lua at minor 1, paired on the live probe
- sampler: a probe without PerfSampler.lua builds, records nothing and says why

### test_perf_panel.lua (46)

- lib: before a run Start is the one offered step
- lib: Start reads done while a run is in flight
- lib: Start is offered again once a run has finished
- lib: starting a run makes exactly Measure A ready
- lib: an armed or recording experiment reads busy, not ready
- lib: completing A unlocks B and nothing else
- lib: completing B unlocks Finish
- lib: finishing unlocks Report
- lib: exactly one step is ready at any point in a run
- lib: re-arming a completed experiment sends it back to busy
- lib: re-arming Experiment B relocks Finish
- lib: a step state is always one of the state words, never a value the run holds
- lib: a window that caught no frames still counts as completed
- lib: Reset clears completion, so a fresh run starts from step one
- lib: the panel renders every step and tracks their states
- lib: a locked panel button refuses to act when clicked
- lib: the panel repaints itself on every state transition
- lib: every step row carries a status dot, drawn not glyphed
- lib: labels are plain text with no decoration baked in
- lib: cancel is offered throughout a run and nowhere else
- lib: cancel has its own state, so it never reads as the next step
- lib: canceling discards the run without saving it
- lib: canceling restores a suspended addon
- lib: canceling mid-recording does not announce the experiment as ended
- lib: canceling detaches the sampler
- lib: cancel returns false when there is nothing to cancel
- lib: a canceled run leaves the next one clean
- lib: every row shows its slash command
- lib: a step label is bounded by its command column and never wraps
- lib: cancel stays clickable while a run is mid-experiment
- lib: cancel is not clickable once the run is finished
- lib: hiding the panel never touches the run
- lib: Toggle flips visibility both ways
- lib: decorate is handed the frame and a way to close it
- lib: a host that passes no decorate still gets a working panel
- lib: the fallback close button is told which addon is asking
- lib: an addonName in the descriptor wins over the name
- lib: a host that decorates gets no close button from the library
- lib: report stays clickable after use, but reads as done
- lib: marking a review action twice is a no-op
- lib: MarkReviewed ignores keys that are not review actions
- lib: a fresh run clears the review marks
- lib: the panel titles itself like the debug console
- lib: a locale table filled in after New still reaches the rows
- lib: every step label names what it acts on
- lib: a panel-less instance answers STEPS, PanelStateOf and PanelIsActionable safely

### test_perf_command.lua (22)

- cmd: OnCommand always returns a line table, never nil
- cmd: start begins a run and shows the panel
- cmd: a label is appended to the timestamp, never replaces it
- cmd: measure reports which window armed and whether the host is suspended
- cmd: measure outside a run tells you to start one
- cmd: measure rejects an unknown window token
- cmd: finish resumes the host before it saves
- cmd: finish prints no report
- cmd: report writes the summary to the log sink and opens it
- cmd: report writes the summary AND the JSON, in that order
- cmd: dump is no longer a verb of its own
- cmd: cancel refuses when there is nothing to cancel
- cmd: show, hide and toggle drive the panel and nothing else
- cmd: a bare command reports the phase and prints the usage
- cmd: usage never hard-codes a slash prefix
- cmd: usage never leaves a bare pipe where the client reads an escape
- cmd: usage rows use the library's own row formatter
- cmd: clicking a ready panel row takes the same path as typing it
- cmd: a panel click prints exactly what typing the command prints
- cmd: clicking a locked panel row does nothing
- cmd: the command surface lives in PerfCommands.lua at minor 1, paired on the live probe
- cmd: a probe without PerfCommands.lua answers every command with one line saying so

### test_perf_budget.lua (11)

- budget: a malformed budget is refused in the library's own words
- budget: a well-formed budget is accepted, and a bucket may declare one axis
- budget: the declared budget travels onto its bucket in the record and the JSON
- budget: the record's budget is a copy, not the descriptor's table
- budget: a bucket over its ms/s ceiling and over its max ms reports OVER on both
- budget: a bucket inside both ceilings reports ok, and one axis over reports OVER
- budget: a budgeted bucket that recorded no calls reports not exercised
- budget: a host with no budgets gets a byte-identical report
- budget: a record read back off the ring reports the budget it was built with
- budget: finish says how many buckets went over budget, and nothing gates
- budget: finish with budgets all inside says zero, and with none declared says nothing

### test_perf_toplevel.lua (7)

- perf top: Note takes false as an observation at top level, not as no observation
- perf top: top level and a parent, in either order, are a mix that keeps both observations
- perf top: a bucket observed only at top level is reported as top level, not as unobserved
- perf top: an undeclared bucket seen at top level and inside a parent names both
- perf top: two different parents name both in the mixed sentence
- perf top: an undeclared bucket seen only at top level adds no nesting footer of its own
- perf top: a top-level observation travels into the record and its JSON as false

### test_perf_isolation.lua (12)

- iso: two instances create separate sampler frames
- iso: driving one instance's sampler accumulates into that instance alone
- iso: an instance's sampler is detached without touching the other's
- iso: a dormant Open/Close bracket allocates nothing and records nothing
- iso: an active Open/Close bracket reuses its slots instead of allocating one per open
- iso: armed, recording and label stay raw fields across a window and a cancel
- iso: two instances create separate panel frames
- iso: each panel renders its own host's state and its own slash prefix
- iso: clicking one host's panel drives that host only
- iso: a newer probe loading second brings its own panel with it
- iso: an older copy loading second replaces neither half
- iso: a higher panel minor over the same probe still wins

### test_perf_client.lua (12)

- perf client: this is Perf minor 19
- perf client: Retail records client = retail and keeps Name-Realm
- perf client: Forever records client = forever, the full name and the ruleset realm
- perf client: Forever with no surname or ruleset yet degrades without a dangling separator
- perf client: Forever without regional names keeps today's reads
- perf client: without LibKa0s-Compat-1.0 the probe answers retail and today's reads
- perf client: a Compat with none of the readers is the same as no Compat
- perf client: a raising Compat reader never breaks the capture
- perf client: the record carries context.client and the dump encodes it
- perf client: the report prints the record's own interface, not the live client's
- perf client: a record written before minor 19 reads as it always did
- perf client: an unknown client key prints as itself, and no interface prints no number

### test_sim_seam.lua (32)

- sim seam: the major registers with Core, and reports its file minor
- sim seam: the module is absent without Core
- sim seam: the seam carries exactly SetProvider, Live, Keys and Unwrapped
- sim seam: every non-pure function is wrapped, and Keys() is sorted
- sim seam: pure members are the host's own functions, untouched
- sim seam: Keys() answers a fresh copy each call
- sim seam: NewSeam refuses a bad compat, a missing name and bad opts
- sim seam: a guarded key must be a wrapped member, and its answer a function
- sim seam: one compat table is wrapped once
- sim seam: a dropped compat table and its seam are collected
- sim seam: an idle call goes straight to live, arguments and nil holes intact
- sim seam: idle, a guarded member calls live
- sim seam: idle, a registered provider is never consulted
- sim seam: the idle wrapper allocates nothing
- sim seam: SetProvider raises on a pure key and on an unknown key
- sim seam: a second owner raises; nil releases, and then a new owner is taken
- sim seam: SetProvider raises on a provider that is not a function
- sim seam: Live runs fn with its arguments and keeps nil holes in both
- sim seam: Live nests, and the seam works again after a raise
- sim seam: Live re-raises a table error value unchanged
- sim seam: Live re-raises a string error with no second position prefix
- sim seam: Live writes the traceback to opts.debug before re-raising
- sim seam: a raising debug sink never masks the original error
- sim seam: Live with no debug sink still re-raises
- sim seam: Unwrapped() is empty straight after NewSeam
- sim seam: Unwrapped() lists a late-added and a replaced member, sorted
- sim cover: Sim.lua is at minor 9, and Cover is on the library beside NewSeam
- sim cover: Cover wraps the table's non-pure functions in place and answers their keys
- sim cover: Keys() lists the covered keys once, sorted, and SetProvider takes a cover-only key
- sim cover: Unwrapped() reports a late or replaced member of a covered table
- sim cover: Cover refuses a bad seam, a bad table, a table already wrapped and bad opts
- sim seam: Sim.lua carries no auto-wrap metatable and no guarded-key query

### test_sim_session.lua (58)

- sim session: New is on the library, beside NewSeam
- sim session: every required descriptor field raises by name when missing
- sim session: a seam that NewSeam did not make raises
- sim session: a second New on one seam raises (one seam binds one session)
- sim session: a scenario name with no def, or a def with no timeline, raises
- sim session: d.panel takes presentation fields only (no button, tooltip or store)
- sim session: the instance carries no Live and no public active or delivering field
- sim session: the fallback members answer until their files attach
- sim session: Start prints STARTED and creates the session
- sim session: the seed defaults to an integer, and two starts draw different seeds
- sim session: size reaches prepare only when the def has sizes; 0 is random
- sim session: an unknown scenario is refused first, naming the scenarios
- sim session: Start reads the scenarios live: a def added after New starts (minor 2)
- sim session: a def listed after New is validated on Start, raising as New does
- sim session: prepare receives the caller's extra start options (minor 2)
- sim session: refusal order is unknown, already running, refusal, stood down
- sim session: the stood-down backstop refuses after refusal passes
- sim session: refusal runs inside the seam's Live (it reads the real world)
- sim session: a prepare error becomes Stop('error')
- sim session: ready() is bound to its session; a second call is ignored
- sim session: a stale ready() is ignored after a restart and after stop then start
- sim session: Fire answers 0 when idle
- sim session: Fire delivers any event name with its payload, and counts it
- sim session: an observed stand-down stops the session first and answers 0
- sim session: Fire answers 0 while stopping
- sim session: a deliver error is isolated to a debug line, and Fire answers 0
- sim session: IsDelivering is true only inside Fire, and nesting restores it
- sim session: a Stop inside deliver leaves IsDelivering false afterwards
- sim session: After answers nil when idle
- sim session: After fires within its session, under pcall
- sim session: After never fires into a later session
- sim session: Cancel cancels and forgets; Stop cancels every live handle
- sim session: After refuses while stopping
- sim session: Stop answers false when idle
- sim session: Stop runs guarded, then seam off, then cleanup, then notify, then prints
- sim session: each stop step is pcalled; a raising one does not skip the rest
- sim session: Stop re-entered from deliver, OnStop or a second call is a no-op false (C.1)
- sim session: stop reason lines, host stopText, and the generic reason line
- sim session: stopText overrides a library reason too
- sim session: the panel is hidden on a stood-down stop and repainted otherwise
- sim session: DeliverForCleanup delivers only in the OnStop phase, with the seam off
- sim session: DeliverForCleanup answers 0 while stood down
- sim session: Status answers every field, idle and running
- sim session: host fields go on the session table (the host bag)
- sim session: listeners hear start, ready and stop, with the instance
- sim session: registrations must be functions
- sim session: STRINGS carry every session key
- sim session: d.L overrides a string through rawget; a metatable fallback does not shadow
- sim session: print and debug are read at call time; the defaults need neither
- sim session: active, a provider answers and is handed the live fallback
- sim session: active, a member with no provider answers live
- sim session: a guarded member never reaches live while active, inside Live included
- sim session: active, Live answers live for ordinary members, nested and after a raise
- sim session: once bound, Live's traceback goes to the session's debug sink
- sim session: active, one provider answers the compat and the covered table, each its own fallback
- sim session: active, a cover-only read takes a provider and answers live without one
- sim session: the seam's guard and the cover's own guard hold on the covered table, inside Live too
- sim session: Sim.lua defines one Live, on the seam, and no test hook on it

### test_sim_timeline.lua (41)

- sim timeline: the file registers on the shell's minor and in MODULES
- sim timeline: the STRINGS keys the step machine prints are added to Sim.STRINGS
- sim timeline: the members overwrite the shell's fallbacks, and RunTo is not one of them
- sim timeline: Steps is the live list while running and {} idle
- sim timeline: the timeline is handed the def and the session's opts
- sim timeline: Step answers building until ready(), then plays; a second ready is ignored
- sim timeline: Step stamps ranAt, detail and index, prints STEP_LINE and nothing else
- sim timeline: Step labels a step through panel.stepLabel when the host gives one
- sim timeline: Step answers done after the last step, and the last step prints FINISHED
- sim timeline: Step answers notRunning while idle
- sim timeline: a closed gate answers settling, prints its line and does not advance
- sim timeline: a closed gate with no line prints SETTLING
- sim timeline: once the gate opens, Step plays and settling clears
- sim timeline: with no gate the gate is always open
- sim timeline: Run plays the first step at once and the next after the default 2 s
- sim timeline: Run reads a constant stepDelay
- sim timeline: Run reads stepDelay(step) for the step just played, when each timer is set
- sim timeline: Run answers notRunning, building, playing and done
- sim timeline: a Run tick on a closed gate re-polls after 0.25 s without advancing
- sim timeline: the gate is checked before every step of a Run
- sim timeline: Pause cancels the pending tick and leaves no orphan timer
- sim timeline: Pause answers notPlaying when nothing plays
- sim timeline: Resume continues a paused run; it answers notPaused otherwise
- sim timeline: Restart stops with 'restart' and starts the same scenario with a fresh seed
- sim timeline: Restart carries the caller's extra start options, all but seed (minor 2)
- sim timeline: Restart answers notRunning while idle
- sim timeline: a refused Restart prints the refusal and answers false, refused
- sim timeline: a Restart during an async prepare ignores the old ready() (C.1)
- sim timeline: RunTo plays up to and including index back to back, synchronous on an open gate
- sim timeline: RunTo waits on a closed gate by polling, then continues
- sim timeline: RunTo answers notRunning, building and done
- sim timeline: Run during a pending RunTo poll answers playing; a second RunTo retargets (C.2)
- sim timeline: Pause cancels a pending RunTo poll (C.2)
- sim timeline: Stop cancels a pending RunTo poll (C.2)
- sim timeline: a step failure ends a RunTo
- sim timeline: a play error counts the step as run, pauses the run and prints STEP_FAILED
- sim timeline: a Stop inside play leaves no stamp, no STEP_LINE and no next tick (token)
- sim timeline: a Restart inside play leaves the new session untouched (token)
- sim timeline: listeners fire on start, ready, step, run, pause and stop
- sim timeline: Status carries pos, total, playing, paused, settling and ready
- sim timeline: every timer is a session After, so Stop leaves none

### test_sim_verbs.lua (42)

- sim verbs: RunVerb is SimTimeline's, not the shell's NO_TIMELINE fallback
- sim verbs: the status, usage and state keys are added to Sim.STRINGS
- sim verbs: the empty line prints the status line and the usage, and opens the panel
- sim verbs: a nil or blank line is the empty line
- sim verbs: 'help' is not a verb (C.7): it prints the usage, as any unknown word does
- sim verbs: the usage is formatted with d.slash and appends d.usage
- sim verbs: a usage line is overridable through d.L
- sim verbs: status idle prints STATUS_IDLE with the scenario names, and is free
- sim verbs: status running names the scenario, size, seed, position and state
- sim verbs: status reads random for size 0 and no size for an unsized scenario
- sim verbs: the status state reads building, playing, paused, settling and finished
- sim verbs: status appends d.statusLine, as a line or a list, handed the status and session
- sim verbs: a statusLine that raises is a debug line, and the library's line still prints
- sim verbs: panel toggles the panel, idle or running (a free verb)
- sim verbs: start <name> starts it with no size, and prints exactly Start's lines
- sim verbs: start <name> <size> hands the size to Start
- sim verbs: the verb and the scenario name match regardless of case
- sim verbs: start of an unknown scenario prints the UNKNOWN_SCENARIO line, silently refused
- sim verbs: start with no name prints the usage
- sim verbs: start while running prints ALREADY_RUNNING once (refused is silent)
- sim verbs: a host refusal prints its own line once
- sim verbs: step dispatches to Step and prints exactly its line
- sim verbs: run dispatches to Run
- sim verbs: pause dispatches to Pause
- sim verbs: resume dispatches to Resume
- sim verbs: restart dispatches to Restart
- sim verbs: stop dispatches to Stop with the reason stop
- sim verbs: every non-free generic verb prints NOT_RUNNING while idle
- sim verbs: a failure code prints its library WHY line
- sim verbs: step on a closed gate prints the gate's line once, not a second WHY
- sim verbs: a failing step prints STEP_FAILED once, and failed is silent
- sim verbs: a refused restart is silent past the refusal's own line
- sim verbs: a library WHY line is overridable through d.L
- sim verbs: a host verb is parsed from the words and run with the command and the instance
- sim verbs: a host verb needs a session: idle it prints NOT_RUNNING and is not run
- sim verbs: a free host verb runs idle
- sim verbs: a host failure code prints d.why's line; refused stays silent
- sim verbs: a host verb that answers a library code prints the library's line
- sim verbs: a host verb whose parse answers nil prints the usage
- sim verbs: a host verb that raises prints VERB_FAILED and writes a debug line
- sim verbs: the generic verbs win over a host verb of the same name
- sim verbs: a host 'help' verb is the host's own; the library defines none

### test_sim_autoplay.lua (16)

- sim autoplay: a typed start with a synchronous ready plays on the next frame, then at stepDelay
- sim autoplay: the first tick after a typed start reads d.stepDelay for the next one
- sim autoplay: a typed start with ready held is armed and building; ready() schedules the tick
- sim autoplay: the members arm nothing: sim:Start{} and sim:Restart() leave the run waiting
- sim autoplay: a typed restart arms the new session, and no timer of the old one survives
- sim autoplay: a refused typed start arms nothing
- sim autoplay: Pause while armed and building holds it, and a later ready() schedules nothing
- sim autoplay: Stop while armed and building leaves no timer, and a stale ready() schedules nothing
- sim autoplay: a typed step while a run plays holds it, plays the next step, and stays paused
- sim autoplay: a typed step while armed and building answers building and leaves the run armed
- sim autoplay: a click-ahead while a run plays holds it and plays up to the row
- sim autoplay: a click-ahead short of the last step leaves the run paused
- sim autoplay: a second click-ahead retargets a polling one; Run still answers playing (C.2)
- sim autoplay: a manual step from the waiting state leaves paused; finishing clears it
- sim autoplay: a typed run after a manual step resumes and plays the next step at once
- sim autoplay: the start and run usage lines say a simulation plays at once

### test_sim_panel.lua (41)

- sim panel: the file registers on the shell's minor and in MODULES
- sim panel: the STRINGS keys the panel draws are added to Sim.STRINGS
- sim panel: the floor unmet (no Widgets): no attach, and the shell's fallbacks answer
- sim panel: the floor unmet (Core below 9): no attach
- sim panel: idle, the rows preview the picked scenario at pos 0, every step locked
- sim panel: PanelRows is a fresh list each call, and building it plays nothing
- sim panel: building: Start busy, every step locked and not actionable, Stop cancel
- sim panel: mid-run: done, ready, and ahead rows locked AND actionable
- sim panel: playing: the row at pos is busy
- sim panel: settling: the row at pos is busy while the gate holds the next one
- sim panel: done: every step done and none actionable; Stop still cancels
- sim panel: stopping: nothing is actionable, and the Stop row is locked
- sim panel: after a stop the rows are the idle preview again
- sim panel: d.panel.stepLabel names the rows (step, i, steps)
- sim panel: startTip and stopTip may be functions answering a line list
- sim panel: clicking Start, the ready row and Stop prints what typing them prints
- sim panel: clicking an ahead row runs every step up to it, in order (the internal RunTo)
- sim panel: an ahead click while a run is playing holds it and plays up to the row
- sim panel: clicking the ready row while a run plays holds it and plays one step
- sim panel: a stale click re-composes from the live model and refuses
- sim panel: with no anchor and no dragged point it floats at CENTER +420
- sim panel: it docks right of anchorTo() with DOCK_GAP 8
- sim panel: it docks left when there is no room on the right
- sim panel: it floats when neither side has room
- sim panel: a point dragged this session beats the dock, in memory only
- sim panel: ResetPanelPosition forgets the point and redocks
- sim panel: with no dragged point it redocks on every Show
- sim panel: the panel never names SavedVariables or a store
- sim panel: a row's tip goes to GameTooltip as double lines under the row's label
- sim panel: a step label truncated in its row is whole in the tooltip's first line
- sim panel: a disabled row or button still shows its tip, as the client hovers it
- sim panel: HidePanel closes the shared dropdown menu
- sim panel: Escape (the frame's OnHide, not HidePanel) closes the shared dropdown menu
- sim panel: a typed start that swaps the picker out closes the shared dropdown menu
- sim panel: scenarios filled after New: the idle rows read the first one live (minor 2)
- sim panel: scenarios filled after New: the picker's Start starts the first one (minor 2)
- sim panel: scenarios filled after New: clicking the Start row starts the first one (minor 2)
- sim panel: nothing listed yet: the Start row and the picker's Start are inert
- sim panel: a picked scenario the host drops falls back to the first listed one
- sim panel: every documented optional field filled in place after New is read at use
- sim panel: anchorTo, stepDelay and the required callbacks and slash, reassigned after New, are read at use

### test_sim_panel_controls.lua (19)

- sim panel: the title defaults to PANEL_TITLE ('%s - SIM'), and d.panel.title overrides it
- sim panel: a host's PANEL_TITLE string (d.L) formats the default title
- sim panel: headless, ShowPanel answers false and PanelRows still composes
- sim panel: Show, Hide, Toggle, IsPanelShown
- sim panel: the empty verb opens it and `panel` toggles it
- sim panel: ShowPanel answers false and does nothing while stood down
- sim panel: a stand-down stop hides it; any other stop repaints it
- sim panel: every listener notification repaints a shown panel
- sim panel: the check texture is the host's path, shown on a done row
- sim panel: height bounds are re-pinned when the row count changes
- sim panel: the picker previews the chosen scenario and offers sizes only when it has them
- sim panel: the picker's scenario takes the width the bar leaves, on one line
- sim panel: the picker's Start starts the chosen scenario through the typed verb
- sim panel: the picker's Start leaves the session playing, its first tick on the next frame
- sim panel: running, the controls are Pause, Restart and Stop, spanning the bar
- sim panel: a member start offers Resume, which sends run once ready and starts play
- sim panel: Restart's button arms the new session
- sim panel: running, the controls replace the picker, and Pause swaps with Resume
- sim panel: Restart through the controls prints what the typed verb prints

### test_sim_panel_render.lua (36)

- sim panel render: the renderer is the internal seam lib.__StepPanel, not a Widgets member
- sim panel render: the descriptor's required fields raise when missing
- sim panel render: the handle answers the seven members, and no frame until asked
- sim panel render: headless, Frame() answers nil and nothing raises
- sim panel render: the frame's chrome is Perf's
- sim panel render: the close mark gets the descriptor's addonName
- sim panel render: close=false draws no close mark
- sim panel render: Show, Hide, Toggle and IsShown
- sim panel render: row geometry and the test record
- sim panel render: a long label truncates before the command column, never under it
- sim panel render: a row with no command lets the label run to the row's right inset
- sim panel render: a resize moves the label's bound through its anchors, not a width
- sim panel render: every state paints Perf's palette on the label and the dot
- sim panel render: an unknown state paints as locked
- sim panel render: actionable is explicit row data and nil means false
- sim panel render: command text is repainted on every Refresh
- sim panel render: an actionable row hovers gold and leaves to its palette color
- sim panel render: an actionable cancel row hovers red
- sim panel render: a non-actionable row does not hover
- sim panel render: the tooltip is called on enter only for a row with a tip
- sim panel render: a row with a tip and no tooltip fn shows nothing
- sim panel render: a click re-reads rows() and hands onClick the fresh row and its index
- sim panel render: a row that stopped being actionable after paint is not dispatched
- sim panel render: a click on a row index the list no longer has is not dispatched
- sim panel render: a dispatched click repaints
- sim panel render: height follows the row count, and a shrink hides the extra rows
- sim panel render: a footer adds its height plus PAD, is built once and painted every Refresh
- sim panel render: the title is re-read on every Refresh
- sim panel render: red under: bounds fixed at MakeResizable time are re-pinned when the count moves
- sim panel render: the old SetMinResize / SetMaxResize pair is used where SetResizeBounds is absent
- sim panel render: a width resize stretches every row, and new rows come at the stretched width
- sim panel render: with a check, a done row shows the tinted check over a hidden dot
- sim panel render: with no check, a done row keeps its dot and no check is built
- sim panel render: with no MakeResizable in Core the panel builds fixed
- sim panel render: the title band reads settings, close, opening the host's registered settings
- sim panel render: every title-band control shows a tooltip on enter and hides it on leave

### test_sim_panel_shown.lua (9)

- sim panel shown: Sim minor 7 and SimPanel minor 12 or later
- sim panel shown: ShowPanel and HidePanel each call onShown once
- sim panel shown: Escape and the close mark (the frame hidden directly) call onShown
- sim panel shown: a parent hide (OnHide while still shown) is no edge
- sim panel shown: in the client's order (OnShow inside Show) the show is still one call
- sim panel shown: every start shows the window through the same hook
- sim panel shown: a raising onShown is a debug line, never a failed show
- sim panel shown: the instance's ShowPanel is the library's own (no host wrapper needed)
- sim panel shown: onShown must be a function

### test_sim_panel_close.lua (16)

- sim panel close: SimPanelRender minor 5 or later
- sim panel close: close = false draws no close mark and keeps the panel off UISpecialFrames
- sim panel close: the default (absent, or true) keeps the close mark and the Escape close
- sim panel close: a pinned panel still hides through HidePanel
- sim panel close: close must be a boolean or "session"
- sim panel close: Sim minor 8, SimPanel minor 13 and SimPanelRender minor 6 or later
- sim panel close: close = "session" while idle keeps the close mark and the Escape close
- sim panel close: close = "session" pins at start, settings in the corner
- sim panel close: close = "session" unpins at stop, never duplicated on UISpecialFrames
- sim panel close: close = "session" unpin gives the close mark its slot back (client Show)
- sim panel close: close = "session" pins again for a second session
- sim panel close: close = "session" panel first built by the start is built pinned
- sim panel close: a stood-down stop under close = "session" hides the panel and unpins it
- sim panel close: HidePanel still hides a pinned "session" panel
- sim panel close: close = false and true are unchanged by a session
- sim panel close: any string other than "session" raises at New, naming panel.close

### test_sim_isolation.lua (11)

- sim iso: two hosts' seams are separate objects over separate tables
- sim iso: one host's provider and active flag never reach the other's seam
- sim iso: one host's session, stop and status leave the other's untouched
- sim iso: stopping one host kills its timers only
- sim iso: one host's Run ticks advance that host only
- sim iso: two hosts build separate panel frames, and showing one shows one
- sim iso: each panel composes its own host's rows
- sim iso: a newer shell loading second re-attaches its own timeline and panel
- sim iso: an older copy loading second replaces nothing
- sim iso: a higher SimPanel minor over the same shell still wins
- sim iso: the paired copy actually drives a session (the attach is live, not a stamp)

### test_sim_stub.lua (6)

- sim stub: the session stub answers inert, member by member
- sim stub: the seam stub's Live calls through with every argument and answer
- sim stub: the session stub carries the live instance's whole surface
- sim stub: and carries nothing the live instance does not publish
- sim stub: the seam stub carries the live seam's whole surface, and nothing more
- sim stub: the instance surface is the same with or without the attach files

### test_sim_host.lua (7)

- sim host: after load every non-pure Compat member is wrapped, and Unwrapped() is empty
- sim host: idle, every wrapped member reaches the client
- sim host: the host's refusal stops a start before anything is built
- sim host: start, RunVerb('run') and stop, end to end
- sim host: the host's fields are on its own table, and the instance gained none (C.4)
- sim host: a stand-down mid-run stops first, suppresses cleanup delivery and hides the panel
- sim host: a latch set without a stop is caught by Fire's self-stop backstop

### test_sim_sample.lua (31)

- sim sample: SAMPLE holds a retail and a forever set of five characters, and nothing else
- sim sample: every name, surname and pet is fictional by the convention
- sim sample: names and full names are unique within a set
- sim sample: a retail character is Name-Realm, with a specID and role of its own class
- sim sample: a forever character is First Surname on a forever class and a classic talent tree
- sim sample: a pet only on a class that has one, and each set shows one
- sim sample: each set covers a tank, a healer and damage
- sim sample: Sample names its client, and answers a copy the caller owns
- sim sample: Sample() answers the active client's set through LibKa0s-Compat-1.0
- sim sample: Sample() reads the client at call time, not at load
- sim sample: with no Compat, or a client that is neither, Sample() answers retail
- sim sample: an unknown client raises at the caller's line
- sim sample: SampleCrowd holds enough people for a 40-player raid roster, on both clients
- sim sample: every crowd row follows the convention, rules 1 to 5, on both clients and many seeds
- sim sample: crowd names are unique and never a protagonist's name, surname or pet
- sim sample: a crowd covers every class the client has once it is that large
- sim sample: a crowd's roles are balanced, a tank and a healer for every three damage
- sim sample: a seed replays its crowd, and a crowd is a copy the caller owns
- sim sample: the same seed names the same people on both clients, in the same order
- sim sample: SampleCrowd() reads the client through Compat at call time
- sim sample: SampleCrowd refuses an unknown client, a bad size and a bad seed at the caller's line
- sim sample: SAMPLE_YOU holds one identity per client, and SAMPLE keeps its five
- sim sample: the sample you follows the convention in each client's identity shape
- sim sample: the sample you carries no class or spec: those stay the player's (owner ruling)
- sim sample: the sample you is nobody else: not one of the five, the crowd, a surname or a pet
- sim sample: SampleYou names its client, and answers a copy the caller owns
- sim sample: SampleYou() reads the client through Compat at call time, Retail without it
- sim sample: SampleYouAs keeps the real class and spec, in the client's spec field
- sim sample: SampleYouAs with no spec, or no class, answers what it was given and no more
- sim sample: SampleYou and SampleYouAs refuse an unknown client and bad arguments at the caller's line
- sim sample: the shell's minor is 9

### test_sim_start_panel.lua (11)

- sim start panel: a host's own sim:Start shows the panel
- sim start panel: a typed start shows the panel
- sim start panel: a typed start reopens a panel the player closed
- sim start panel: the bare verb still shows the panel and starts nothing
- sim start panel: a Restart shows the panel again
- sim start panel: the panel's Start row and picker start with the panel shown
- sim start panel: the Master controls Sim box (the host's toggleSim) shows the panel
- sim start panel: a refused start shows nothing
- sim start panel: a headless session (no Widgets, no panel) starts and stays headless
- sim start panel: a session that ended inside prepare shows nothing
- sim start panel: a ShowPanel that raises never fails the start

### test_sim_doc_contract.lua (3)

- sim doc contract: the current Sim document carries none of the overtaken host-contract phrases
- sim doc contract: the current Sim document names the three surfaces and the docked cyan strip
- sim doc contract: SimTimeline.lua's comments carry no slash-only or never-a-schema-row wording

### test_loader.lua (6)

- loader: a cached chunk gives each instance its own global namespace
- loader: a chunk read once is not re-read
- loader: uncache(path) forces the next load to re-read
- loader: uncache() with no argument empties the whole cache
- loader: a missing file raises, and names the path
- loader: a file that fails to compile stays an error until it is fixed

### test_parallel.lua (4)

- parallel: every suite lands in exactly one shard, for every split
- parallel: the shards concatenate back into the original order
- parallel: the split is balanced to within one suite
- parallel: more shards than suites yields empty shards, not overlapping ones

### test_kit_limits.lua (12)

- kit guard: a guarded process sees its depth one deeper and its own arguments unchanged
- kit guard: a runner that starts itself stops at the depth limit instead of forking forever
- kit guard: the guarded child's exit code is the run's exit code
- kit guard: a run past its wall-clock limit is stopped with 124 and says so
- kit guard: KA0S_KIT_GUARD=off runs the process as it was started
- kit guard: exit statuses normalize across Lua 5.1 and 5.2+
- kit limits: a case's CPU ceiling stops a loop, even one that swallows the first error
- kit limits: a bounded call hands back every result, nils included
- kit limits: --jobs is capped by memory, never below one, and unchanged when memory is unknown
- kit limits: a host path in a suite is caught, and a WoW path is not
- kit limits: the heap budget names the case that crossed it
- kit limits: the leak gate counts what is still held, not garbage waiting to be swept

### test_kit_after_suite.lua (6)

- kit afterSuite: called once per suite, in order, after its last case, a skipped one included
- kit afterSuite: the hook runs before the leak gate measures, so its release lowers what the gate sees
- kit afterSuite: the final suite is released before the run's last leak check
- kit afterSuite: an error in the hook, a Kit.skip included, fails the run, names the suite, and the run goes on
- kit afterSuite: no hook runs as before, and a hook that is not a function is refused
- kit afterSuite: a finished suite's case bodies are dropped before the hook is called

### test_kit_asserts.lua (11)

- kit: assertErrorMatches passes on a raise that carries the needle, and returns the error
- kit: assertErrorMatches fails when fn raises something else, naming both strings
- kit: assertErrorMatches fails when fn does not raise
- kit: assertLibraryConstant passes on the live bytes, and on a dotted member path
- kit: assertLibraryConstant fails on a one-byte difference, naming both strings
- kit: assertLibraryConstant fails clearly on an unknown major or member
- kit: assertLibraryConstant falls back to LibStub when the source maps the name to an instance
- kit: assertSurfaceParity's table form passes on a matching stub and compares private keys
- kit: assertSurfaceParity's table form reports every divergence once, under the default label
- kit: assertSurfaceParity's table form honors ignore as a set or an array
- kit: assertSurfaceParity refuses a live or degraded surface that is not a table

### test_kit_secrets.lua (36)

- kit: Kit.SECRET_ERROR is the fixed marker `secret value`
- kit: Kit.secret raises Kit.SECRET_ERROR on + (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on + (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on - (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on - (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on * (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on * (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on / (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on / (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on % (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on % (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on ^ (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on ^ (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on unary -
- kit: Kit.secret raises Kit.SECRET_ERROR on .. (secret on the left)
- kit: Kit.secret raises Kit.SECRET_ERROR on .. (secret on the right)
- kit: Kit.secret raises Kit.SECRET_ERROR on indexing
- kit: Kit.secret raises Kit.SECRET_ERROR on field assignment
- kit: Kit.secret raises Kit.SECRET_ERROR on call
- kit: Kit.secret raises Kit.SECRET_ERROR on < between two secrets
- kit: Kit.secret raises Kit.SECRET_ERROR on <= between two secrets
- kit: Kit.secret raises Kit.SECRET_ERROR on == between two secrets
- kit: a secret compared against a plain value still raises (the VM's own text)
- kit: what Lua 5.1 cannot trap is documented, not pretended
- kit: Kit.reveal returns the plain value, and is the identity on a non-secret
- kit: Kit.isSecret is true for a wrapper and false for 5, nil and a plain table
- kit: installSecretValue sets issecretvalue, and restore puts back an absent global
- kit: installSecretValue's restore puts back a present global
- kit: a secret minted before a second kit load and mock build is still a secret after
- kit: nothing installs issecretvalue by default
- kit: installSecretValue(env) reaches a loaded chunk although the mock defines issecretvalue
- kit: installSecretValue(env)'s restore puts back the mock's and the global's values, nil included
- kit: installSecretType(env) answers the underlying type inside the env and table outside
- kit: installSecretType(env)'s restore puts back a present env type
- kit: installSecretType with no env, or one that is not a table, raises
- kit: Kit.expose carries the simulator's six members and keeps a runner's own

### test_kit_latch.lua (9)

- kit latch: Kit.assertLatchHoldOrder is on the kit table and published by Kit.expose
- kit latch: a conformant host passes both orders and is left up with no hold taken
- kit latch: an enable path that stands up directly fails order B (perf still held)
- kit latch: a disable path that takes no hold fails order A (releasing perf resurrects it)
- kit latch: a rebuild of the same size under different keys fails (compared by key, not count)
- kit latch: an empty R_on fails before anything is held
- kit latch: the label leads every failure message
- kit latch: table registrations are keyed by target, kind, event and unit, or by opts.key
- kit latch: missing or wrong-typed opts raise naming the field

### test_kit_flush_notes.lua (5)

- flushNotes: a Label then a host-drawn holder is reported (index, text, next type)
- flushNotes: Label then Label, Label then Heading, and Label then a library spacer are clean
- flushNotes: the allow set suppresses a listed text and only that one
- flushNotes: an empty container, a non-table and a trailing Label are clean
- flushNotes: a holder shaped like a spacer is not one, and no predicate means every gap is missing

### test_kit_real_name.lua (13)

- real name: the kit publishes the check and its sentinel
- real name: the player's readers answer the sentinel, other units the reader they replaced
- real name: on WoW Forever the player's name comes with the sentinel surname
- real name: a reader the mock does not have is not added
- real name: the sentinel on a frame, a font string, a tooltip and in chat is reported, by where and part
- real name: the surname is reported as the surname, not the name
- real name: a fixture that draws the sample you is clean, one that draws the player is red
- real name: a frame's own text method still runs, and in-place frames are put back
- real name: a frame whose text method comes through its metatable still reaches it
- real name: a frame built before install is not watched until handed to watch()
- real name: a paint region's text is read, and chat can be left out
- real name: an error inside the fixture restores the readers before it propagates
- real name: guardRealName and assertNoRealName refuse a bad argument

### test_kit_bindings.lua (20)

- kit bindings: Kit.assertBindingsXml is on the kit table and published by Kit.expose
- kit bindings: a conforming file passes with string commands and returns the list
- kit bindings: NS.BINDINGS-style records and matching labels are accepted
- kit bindings: a Binding in the ADDONS category fails
- kit bindings: a header= attribute fails
- kit bindings: a default= attribute fails
- kit bindings: a missing BINDING_NAME_ global fails, and so does a wrong label
- kit bindings: the commands out of order fail
- kit bindings: a category global that is not the brand fails
- kit bindings: a file with no Binding fails
- kit bindings: a missing file fails, naming it
- kit bindings: a failure is reported at the caller's line
- kit bindings: Kit.keybindThroughTab is on the kit table and published by Kit.expose
- kit bindings: keybindThroughTab binds a key through an Options instance's row
- kit bindings: keybindThroughTab slot 2 binds the game page's key through the model
- kit bindings: keybindThroughTab slot 2 with a press that binds nothing answers the row's own line
- kit bindings: keybindThroughTab presses through a trailing mock in place of the exposed one
- kit bindings: keybindThroughTab without a mock still presses through the exposed one
- kit bindings: keybindThroughTab fails naming options-ui-§20 on a mock that is not a table
- kit bindings: keybindThroughTab fails naming options-ui-§20 without a row or a slot

### test_kit_degradation.lua (8)

- kit degradation: the check is on the kit table and published by Kit.expose
- kit degradation: a right stub passes
- kit degradation: a wrong value, a wrong second value and an extra key are all in one message
- kit degradation: a missing key, an argument read, a raise, a non-function and a constant are named too
- kit degradation: a missing member is not reported
- kit degradation: an unknown major and a stub that is no table raise
- kit degradation: every public member of the two live majors is in the data
- kit degradation: the live library with no ForeverDB answers the same for every plain read

### test_glyph_guard.lua (12)

- glyph guard: the helpers are on the kit table and published by Kit.expose
- glyph guard: the safe set was generated from exactly the shipped faces, byte for byte
- glyph guard: ASCII and the characters every shipped face draws are safe; the rest are named
- glyph guard: assertGlyphSafe passes a safe string and names an unsafe one
- glyph guard: the scanner reads every literal, escapes decoded, and long strings too
- glyph guard: comments, debug calls, glyph: mono lines and markup are left out
- glyph guard: the decoder takes only valid UTF-8: no lead past 0xF4, no surrogate, no overlong
- glyph guard: a marker region left open, or an end with no begin, fails rather than exempting
- glyph guard: opts.debugNames reads a host's own logger as a debug call
- glyph guard: CRLF sources count lines the same
- glyph guard: a skip needs its reason, and libs/, tests/ and tools/ are never read
- glyph guard: every display string LibKa0s ships uses only characters every shipped face draws

### test_mock_base.lua (33)

- mock: a frame that was never armed answers zero, dressed or not
- mock: __setGeom is the opt-in, and the only thing that arms a frame
- mock: an armed frame takes its height from the published atlas table
- mock: SetAtlas records the name whether or not a size was asked for
- mock: an atlas the table does not publish leaves geometry alone
- mock: the selected and unselected tab atlases are published at different heights
- mock: a new frame is shown until hidden, as in the client
- mock: AceGUI:Release takes a widget back: flagged, frame hidden, recorded in order
- mock: AceGUI:Release fires OnRelease, then drops the children and the callbacks
- mock: a Release reached from the widget's own OnRelease is ignored, as AceGUI's guard ignores it
- mock: AceGUI:Release(nil) raises, as the real one does
- mock: releasing a widget twice raises, as AceGUI's delWidget does
- mock: widget:Release() is AceGUI:Release(widget), as WidgetBase.Release is
- mock: AceGUI:Release wipes userdata in place and the size fields, as the real one does
- mock: an AceEvent embed records game events the way the NewAddon target does
- mock: the embed and the NewAddon target share one event implementation
- mock: UnregisterAllEvents leaves an embed's message registrations alone
- mock: embedding a target a second time keeps what it had registered
- mock: a target reused by a later mock build starts with nothing registered
- mock: a dropped mock build takes every target embedded in it with it
- mock: RegisterEvent refuses what CallbackHandler refuses
- mock: NewAddon clobbers a custom Printf exactly as it clobbers Print
- mock: the console mixins print as AceConsole's do, bare, as methods and to a given frame
- mock: a bare Printf with nothing after the format string raises, as format() does
- mock: the id lookups are absent until a harness installs them
- mock: installing the id lookups fills only what a harness has not defined
- mock: a spell record answers by id and by name, the name in any case
- mock: an uncached item keeps its icon and hides its name until it loads
- mock: an item record answers its quality by id and by link, and none while uncached
- mock: a currency record answers by id, and clearIdRecords empties every kind
- mock: the suggestion sources answer what a suite seeds -- bags, spellbook, tiers, subtext
- mock: installIdSuggestions gives an AceGUI EditBox its editbox frame, and nothing else
- mock: an AceGUI widget answers GetText and records SetType and DisableButton

### test_mock_ace.lua (40)

- ace: NewAddon with a name embeds exactly the libraries it lists
- ace: NewAddon refuses what AceAddon refuses
- ace: NewAddon(name) builds the object itself, named and printable as its name
- ace: a table with no name keeps revision 16's NewAddon, stamps and all
- ace: NewModule makes a named child addon, in creation order
- ace: a module takes its prototype, default libraries and default state
- ace: PLAYER_LOGIN initializes everything queued, then enables the addon before its modules
- ace: ADDON_LOADED initializes; enabling waits for the login
- ace: a module created disabled is skipped by the cascade and enabled on demand
- ace: Disable runs OnDisable, then disables every module, and Enable brings them back
- ace: Enable on an addon still queued for initialization only records the state
- ace: disabling an addon unregisters its events and messages and cancels its timers
- ace: an OnEnable that raises costs only itself, and the cascade reports it afterwards
- ace: RegisterMessage dispatches a string method, a default method and the optional arg
- ace: RegisterMessage refuses what CallbackHandler refuses
- ace: UnregisterAllMessages drops this target's messages and nobody else's
- ace: the library's own SendMessage fans out, and the registry holds a function as given
- ace: a registration made while a message is being sent waits for the send to finish
- ace: unregistering targets that hold no registration leaves a send in flight intact
- ace: __fireEvent dispatches a game event the way CallbackHandler does
- ace: an event the client does not know raises on its first registration
- ace: ScheduleTimer queues a timer __fireTimers runs, with its arguments
- ace: ScheduleTimer refuses what AceTimer refuses
- ace: CancelTimer is honored, answered, and not counted as a run
- ace: a repeating timer fires once per pass until it is canceled, even from inside itself
- ace: CancelAllTimers cancels this object's timers and nobody else's
- ace: TimeLeft reads the clock; a short delay is floored at AceTimer's 0.01
- ace: a C_Timer.NewTimer handle's Cancel is honored too
- ace: RegisterChatCommand records the command and dispatches it as the client would
- ace: where the environment models SlashCmdList, RegisterChatCommand writes the client's globals
- ace: every Embed works when a consumer's wrapper calls it with its own table as self
- ace: a repeating timer keeps its delay and its TimeLeft when the test never moves the clock
- ace: only a lone table argument takes the no-name path; everything else is validated
- ace: the no-name path's CancelTimer is honored by __fireTimers
- ace: a message handler that raises costs only itself, and the send reports it afterwards
- ace: ADDON_LOADED after the login enables a load-on-demand addon, reading IsLoggedIn at call time
- ace: the AceEvent library carries the message registration API, as CallbackHandler publishes it
- ace: AceGUI's layout registry and version table carry their real names
- ace: AceDB's OnProfileCopied carries the SOURCE profile's key, as AceDB-3.0 fires it
- mock_ace: AceDB's ResetProfile fires OnProfileReset with the database alone

### test_mock_record.lua (49)

- record: a fresh build has registered nothing
- record: a raw frame:RegisterEvent is recorded, by frame and by name
- record: entries are REMOVED on unregister and on UnregisterAllEvents
- record: a per-unit registration is one row PER UNIT TOKEN
- record: AceEvent events and messages are recorded under their own kinds
- record: an embedded FRAME loses its raw and per-unit rows to UnregisterAllEvents too
- record: the survey comes back in the same order twice
- record: a bucket registration is a registration, and it is removable
- record: a bucket fires on its interval, through the one timer queue
- record: a bucket unregistered before its tick does NOT call back
- record: __fire reaches the LIVE set only
- record: what __fire allocates is independent of registrations for other events
- record: __fire reaches each registered frame once, in a stable order, buckets ahead
- record: __fire skips a frame whose OnEvent an earlier handler cleared
- record: __fireUnconditional reaches a target whose registration is gone
- record: __fireUnconditional drives an AceEvent handler too
- record: __fireUnconditional reaches a method-name handler after UnregisterAllEvents
- record: __fireUnconditional reaches a function handler after UnregisterEvent
- record: __fireUnconditional reaches the handler of the latest registration
- record: __fireUnconditional answers 0, and does not raise, when nothing was ever registered
- record: a second Embed in the same build keeps what __fireUnconditional can reach
- record: __hooks lists every hooksecurefunc and HookScript install, in install order
- record: __fireHooks fires the recorded hooks, by name, by fields, or all, and answers a count
- record: hooksecurefunc still does not call through, and HookScript still chains
- record: a hooked frame nobody holds is not kept alive by the hook record
- record: the timer queue is both the pending array and the live set
- record: a canceled ticker leaves the live set
- record: a repeating AceTimer stays live across a tick, and leaves on cancel
- record: a frame carrying an OnUpdate is live until the script is cleared
- record: __shownFrames answers what is on screen, in creation order
- record: a frame an addon's own mock built with __stubFrame is surveyed too
- record: every line that reached the chat frame is recorded, and resettable
- record: __printed hands back a copy, not the live log
- record: a host printer that bypasses the chat frame can still be recorded
- record: a write to the profile is reported by path and value
- record: an addon that writes nothing reports zero writes
- record: clearing a key counts as a write
- record: a global SavedVariables table can be watched explicitly
- record: two databases are told apart in the report
- record: CopyProfile onto the active profile raises AceDB's own message
- record: CopyProfile from a missing profile raises unless silent
- record: CopyProfile(missing, true) is silent, and resets the active profile as AceDB does
- record: DeleteProfile on the active profile raises AceDB's own message
- record: DeleteProfile on a missing profile raises unless silent
- record: DeleteProfile(missing, true) is silent, and a real delete still deletes
- record: SetProfile strips values equal to their defaults from the OUTGOING profile
- record: SetProfile keeps a value that differs from its default
- record: __aceguiLive counts a Create per type and gives it back on Release
- record: __aceguiLive ignores a Release it never saw created, and a registered type counts

### test_mock_events.lua (22)

- events: an EventRegistry callback appears in __registrations as kind 'callback'
- events: UnregisterCallback removes the callback from __registrations
- events: one callback per (event, owner) -- a second registration replaces the first
- events: TriggerEvent reaches a live callback as func(owner, ...) and skips a removed one
- events: RegisterCallback refuses what CallbackRegistry refuses
- events: a callback registered with no owner gets a generated numeric owner
- events: callback rows follow the other kinds, ordered by event then registration
- events: each build has its own EventRegistry
- events: frame:RegisterEvent raises on a name in __badEvents, and records nothing
- events: frame:RegisterUnitEvent raises on a name in __badEvents, and records nothing
- events: the frame path reads __badEvents at call time
- events: the frame raise names the caller, not the kit
- events: C_EventUtils.IsEventValid answers false for a bad name and true otherwise
- events: a suite may remove C_EventUtils to model an older client
- events: a frame held only by its RegisterEvent survives a collection and still hears the event
- events: a frame held only by its RegisterUnitEvent survives a collection and still hears the event
- events: a frame that never registered is not held
- events: UnregisterEvent of the last registration releases the hold
- events: UnregisterAllEvents releases the hold
- events: an AceEvent-embedded frame's UnregisterAllEvents releases the hold
- events: a registered frame is collected with its dropped build
- events: the hold adds no closure per frame -- the unregister methods are the stub's own

### test_mock_resize.lua (6)

- resize mock: a new frame is neither resizable nor user-placed
- resize mock: SetResizable is answered back by IsResizable
- resize mock: GetResizeBounds answers the four numbers SetResizeBounds was given
- resize mock: StartSizing records the point and marks the frame user-placed
- resize mock: StartMoving marks the frame user-placed, and SetUserPlaced clears it
- resize mock: a frame's own stub (M.__stubFrame) carries the surface too

### test_mock_client.lua (13)

- mock client: retail is the live Retail shape, with no Camelot constant
- mock client: forever is Camelot, with the spec globals gone
- mock client: an unknown profile name raises
- mock client: applying retail after forever restores the Camelot-free shape
- mock client: retail carries 12.1.5's 20-member Enum.BagIndex, six character and five account tabs
- mock client: forever carries 1.60.1's 27-member Enum.BagIndex, nine tabs of each kind
- mock client: C_Bank.CanViewBank is character-and-account on retail, character only on forever
- mock client: a consumer's own Enum.BagIndex, Enum.BankType and C_Bank win over the profile
- mock client: a consumer's Enum without BagIndex is left without it, the absence it may be testing
- mock client: inside the profile's own Enum a re-apply keeps a member another fake merged in
- mock client: a C_Bank or Enum on the real global table wins over the profile
- mock client: applying retail after forever replaces the profile's own tables
- mock client: every apply builds fresh tables, so a case's edit reaches no other mock set

### test_mock_lines.lua (5)

- line mock: CreateLine answers a distinct object per call, recorded on its frame
- line mock: start, end, thickness and color are answered back
- line mock: a new line is shown, and Hide / Show / SetShown are tracked
- line mock: ClearAllPoints forgets both ends
- line mock: an unmodeled method raises instead of silently succeeding

### test_mock_bindings.lua (17)

- binding mock: GetBindingKey answers every key in bind order, and nil for an unbound command
- binding mock: slot order is kept across a rebind of the first slot
- binding mock: GetBindingAction answers the empty string for a free key
- binding mock: a key taken from another action leaves that action keyless
- binding mock: SetBinding and SaveBindings are refused in combat, recorded, and change nothing
- binding mock: __bindingFailNext refuses one SetBinding for that key, then clears
- binding mock: SaveBindings(2) then LoadBindings round-trips both sets
- binding mock: UPDATE_BINDINGS reaches a registered frame and not an unregistered one
- binding mock: __bindingsFireOnSet = false suppresses only SetBinding's fire
- binding mock: GetBindingName reads BINDING_NAME_ on the mock, then _G, then answers the command
- binding mock: a consumer's own GetBindingKey is kept, and the seams are installed regardless
- binding mock: the constants are the client's
- binding mock: the Enum merge keeps existing members
- binding mock: modifiers are false by default and set by M.setModifiers
- binding mock: bindKey seeds silently and clearBindings empties both sets and every log
- binding mock: the client chord helpers are absent by default
- binding mock: clientChordHelpers installs the client's chord helpers, faithfully

### test_mock_layers.lua (7)

- layer mock: strata and level are inherited through the parent chain
- layer mock: an explicit level survives until SetParent, which re-derives it
- layer mock: toplevel, clamp, parent alpha and fixed strata/level round-trip
- layer mock: Raise and Lower are counted
- layer mock: an unknown strata raises, naming itself
- layer mock: UIParent carries the recorder too
- layer mock: restore() puts CreateFrame back, and later frames are plain

### test_mock_paint.lua (19)

- paint mock: CreateTexture and CreateFontString answer distinct regions the frame owns
- paint mock: texture paint calls are recorded and answered back
- paint mock: SetAtlas on a texture records the art and sizes it from the fixture
- paint mock: font string text, color, font, font object and shadow are recorded
- paint mock: SetTextColor with no alpha keeps the alpha the string already had (revision 45)
- paint mock: regions show, hide and answer IsVisible through their owner
- paint mock: backdrop and its two colors are recorded on the frame
- paint mock: GetChildren answers the frames parented here, in creation order
- paint mock: a NineSlice template carries the standard pieces as regions of a child
- paint mock: HookScript still chains on a recorded frame
- paint mock: a method a region does not have raises, naming itself
- paint mock: UIParent records too, and frames from __paintFrame
- paint mock: off by default, and restore() puts everything back
- paint mock: composes with the layer recorder in either order
- paint mock: a StatusBar records its fill texture and color, and answers them back
- paint mock: only a StatusBar answers the StatusBar family
- paint mock: CreateMaskTexture answers a MaskTexture region the frame owns (revision 79)
- paint mock: a texture adds and removes mask textures, and the survey names them (revision 79)
- paint mock: restore() puts back CreateMaskTexture on a frame decorated in place (revision 79)

### test_mock_screen.lua (4)

- screen mock: UIParent answers the screen's size and scale, and restore puts them back
- screen mock: a frame answers its edges, center, scale, parent and shown state
- screen mock: a tooltip records owner, points and anchor type in one ordered log
- screen mock: rectOf reads a point relative to a frame the screen built, at the tooltip's scale

### test_mock_foreverdb.lua (9)

- foreverdb mock: present hands the database over at the load, and counts it
- foreverdb mock: missing, loadfails and reshaped answer as the client does
- foreverdb mock: the consumer's own C_AddOns members survive, and restore puts them back
- foreverdb mock: loaded and loadNow model another addon's load
- foreverdb mock: client sets the project constants and restore puts them back
- foreverdb mock: the fixture is fresh per call, invented, and in ForeverDB's shape
- foreverdb mock: the ForeverDB_Full fake answers per preset and is counted apart (revision 65)
- foreverdb mock: Full's source rows outnumber the base's for the ore, every id invented (revision 69)
- foreverdb mock: the creature lookups' tables are invented and in ForeverDB's shape (revision 77)

### test_surface_parity.lua (7)

- parity: a stub carrying every public member of a live major passes
- parity: a stub missing one member fails and names it
- parity: every divergence lands in one message
- parity: a member that is a function live and something else degraded is reported
- parity: a member left out on purpose is named as data, not omitted in silence
- parity: a major the surface source cannot resolve fails rather than passes
- parity: with no surface source registered the gate fails rather than passes

### test_versioning.lua (14)

- versioning: every declared major is actually registered
- versioning: every file in every major registers its live version
- versioning: no file registers under a major it does not belong to
- versioning: every registered version is a positive integer
- versioning: file basenames are unique across every major
- versioning: the changelog accounts for the version every file is at
- versioning: releasing.md step 2 names every payload file's minor constant, and only those
- versioning: every paired secondary file records which primary it attached to
- versioning: every major's live version has its API document on disk
- versioning: the adoption prompt's majors index names every registered major
- versioning: every adoption-prompt index row links its major's api folder
- versioning: every adoption-prompt index row's Since is a release the changelog heads
- versioning: every major's published member manifest matches its live surface
- versioning: a dated changelog heading moves releasing.md's two version pointers with it

### test_api_page_integrity.lua (2)

- api page integrity: every members json has its version page, and the page names every member
- api page integrity: every composite Version key row states its own page's key

### test_kitsync.lua (12)

- kitsync: Kit.VERSION is a positive integer and reaches the exposed table
- kitsync: the kit revision has an API document
- kitsync: the kit revision is indexed in docs/api/README.md as the one Current revision
- kitsync: the runner is mode 100755 in the git index, in BOTH copies
- kitsync: testkit/ and tests/_kit/ hold the same set of files
- kitsync: testkit/asserts.lua, inventory.lua, secrets.lua, latch.lua, bindings_xml.lua, glyphs.lua, degradation.lua, prose_lists.lua, prose_coverage.lua and prose_selftests.lua exist in both testkit/ and tests/_kit/
- kitsync: every kit file is byte-identical in testkit/ and tests/_kit/, README included
- kitsync: vendor_sync checks the runner's recorded mode, and this repo's copy passes
- kitsync: the runner-mode case fails on a path the index records 100644
- kitsync: the runner-mode case fails on a path the index does not track
- kitsync: the runner-mode case skips, with a reason, where there is no work tree
- kitsync: the runner-mode case skips, with a reason, where io.popen is unavailable

### test_prose.lua (8)

- prose: no British spelling in the shipped library, the shipped kit or the store roots
- prose: the live API document of a major is its highest version key, compared numerically
- prose: no British spelling in the tests, the live docs or the artwork tools
- prose: the ASCII gate scans LibKa0s/ and not testkit/
- prose: no non-ASCII byte reaches a player, the em dash excepted
- prose: no retired §N.M section reference in the shipped library or the shipped kit
- prose: no `<file>-§N` into one of the standard's eleven unnumbered sections
- prose: no unpinned `path:line` citation in the live docs

### test_lintconfig.lua (4)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lintconfig: no source file carries a bare inline luacheck ignore

### test_register.lua (5)

- every deviation id the register cites is assigned by a bundle in docs/audits/
- the register's prose gives the table's own row count
- no register row cites the repo's code by line number
- CLAUDE.md stays a working brief: under 40 KB, no long prose line, history in docs/measurements.md
- the band is ruled in RESULTS.md alone: each cell its own disposition and trigger, none deferring

### test_kit_inventory.lua (42)

- a kit suite declared with its directory is covered
- a bare declaration does not cover the kit's file of the same name
- an unreferenced kit suite with no local twin is the same hole
- a bare entry whose file ships only in the kit is told which directory it wants
- a recorded decline in docs/ARCHITECTURE.md is a skip, not a hole
- a recorded decline in the root CLAUDE.md is read too
- a decline is reported once however often the inventory is asserted
- a row keyed to the rule but silent about the suite grants nothing
- a row that only mentions the repo's own copy grants nothing
- a row naming the suite but keyed to another rule grants nothing
- a row in a subsection of the register is not a deviation row
- `localization-5` and `localization-§5` are the same key
- the rule each kit gate serves is written down
- no kit string literal cites a section without the section sign
- a repository with no register at all is not accidentally declined
- a listed suite that is not on disk raises, naming the path and the position
- a listed suite that is absent here but ships in the kit is told so
- a `pending` entry with no file registers a skip carrying its reason
- a `pending` entry whose file exists raises
- the kit is revision 84
- a `tests/_kit/` declaration covers the kit against a runner dir of `./tests/`
- a real shadow is still reported when the runner dir is spelled `./tests/`
- a `./` segment inside the runner dir does not fork the pair key
- a doubled slash and a missing trailing slash are the same directory
- the directory normalizer folds only the spellings it claims to
- a relative declaration is not a collision under an absolute runner dir
- an absolute declaration is not a collision under a relative runner dir
- a mixed suites list survives being invoked from another working directory
- the remedy names a `dir` a suites list can actually carry
- the two sides are resolved against each other, and only where they differ
- a remedy under a relative runner dir is printed exactly as it resolved
- characterization: a plain kit hole is reported word for word
- characterization: a kit suite with no rule row names the fallback rule
- characterization: a collision is reported word for word
- characterization: of several shadows, the last declared is the one named
- characterization: a decline's name and reason, word for word
- characterization: a decline over a collision names the file that runs instead
- characterization: a decline with an empty rule cell, and a reason clipped at 200 bytes
- --list Totals: Total counts the cases that run; a declared skip has its own row
- --list Totals: a group whose only case is a declared skip has no count row
- --list Totals: with no declared skip there is no Skipped row
- --list preamble: the badge must equal Total, and declared skips are counted apart

### test_kit_eol.lua (28)

- eol repo kind: a root .toc is the evidence even when a nested one sorts first
- eol repo kind: with no root .toc, the first nested one in tracked order
- eol repo kind: a .toc outranks a libs/ tree
- eol repo kind: a libs/ tree with no .toc, first path in tracked order
- eol repo kind: a libs/ tree outranks a library payload folder
- eol repo kind: only a top-level libs/ counts
- eol repo kind: a payload folder: its own aggregate XML with Lua beside it
- eol repo kind: Lua anywhere under the payload folder counts
- eol repo kind: of two payload folders, the first in tracked order
- eol repo kind: an aggregate XML with no Lua in its folder is not a payload
- eol repo kind: an XML not named after its folder is not a payload
- eol repo kind: an aggregate XML below the folder's top is not a payload
- eol canonical body: WebP is binary in both bodies
- eol canonical body: a file without the WebP line fails, naming it
- eol lone CR: a line ending \r\r\n fails, naming path:line
- eol lone CR: every lone CR is named, including one at end of file
- eol lone CR: a file with a NUL byte is skipped
- eol lone CR: clean CRLF and clean LF files pass
- eol case two: the canonical body passes
- eol case two: a second pin is refused, counted
- eol case two: the wrong pin is refused, naming both
- eol case two: a missing shebang carve-out is named
- eol case two: a short body is refused, with both lengths
- eol case two: an edited comment is reported as a diff
- eol case two: an unterminated last line is one byte short
- eol case two: a line below the body without the delimiter is refused
- eol case two: an appendix's bad entries are each reported
- eol case two: a conforming appendix passes

### test_kit_prose.lua (20)

- prose scan-back: a store-root perf-analysis README is read though its folder is skipped
- prose scan-back: a store-root automated-tests README is read
- prose scan-back: a store-root automated-tests RESULTS.md is read
- prose scan-back: a dated perf-analysis bundle stays skipped
- prose scan-back: a dated automated-tests bundle stays skipped
- prose scan-back: a store-root name one folder down is a bundle file
- prose scan-back: docs/superpowers/ is a frozen store and skipped
- prose scan-back: docs/investigations/ is a frozen store and skipped
- prose scan-back: docs/seed-research/ is a frozen store and skipped
- prose scan-back: docs/test-sim/ is a frozen store and skipped
- prose scan-back: docs/settings-rework/ is a frozen store and skipped
- prose scan-back: beside the skipped test-sim and settings-rework bundles, docs/testing.md is read
- prose lists: the British synchronize stem is published; a root README carrying it is red
- prose lists: synchronism, synchronisms and synchronistic are allowed
- prose scan-back: restating the kit's own folder in skipDirs does not un-scan the root README
- prose scan-back: a restated kit folder in skipDirs is disclosed as suppressing nothing
- prose scan-back: a restated kit folder in skipDirs, not ignored, is refused as matching nothing
- prose scan-back: a skipDirs entry restating docs/test-sim/ is disclosed as suppressing nothing
- prose scan-back: a restated kit folder in skipDirs that .pkgmeta ignores passes the refusal
- prose lists: PUBLISHED_BRITISH == #BRITISH == 92 and PUBLISHED_ALLOWED == #ALLOWED == 33

### test_kit_runner.lua (26)

- runner perf: a performance-§12 register row records skip reason (2), in the manifest and RESULTS.md
- runner perf: a library's root CLAUDE.md register is read when there is no docs/ARCHITECTURE.md
- runner: a library checked out as a git worktree runs, named by its repository
- runner perf: with no performance-§12 row the skip stays reason (1)
- runner perf: a row that disclaims the exemption is not the exemption
- runner perf: an unparseable register exits 2 before any bundle is written
- runner perf: KA0S_PERF_EXEMPT=1 counts only where no register exists
- runner perf: five-column scenario rows are counted and tabled exactly as before
- runner perf: a sixth numeric column is counted, and tabled under its own header
- runner perf: a wide row with a word past the iteration count is not a scenario
- runner perf: budget lines are counted, tabled and summed into the Perf cell
- runner perf: a host that prints no budget line records the bare status, as before
- runner complexity: empty watch-list tables print their header rows, then 'None.'
- runner complexity: a table with rows does not also say 'None.'
- runner complexity: the band table leaves out what Kit.layoutCap.exempt names, and says so
- runner complexity: with no exempt set a generated dump is listed like any other file
- runner complexity: functions lizard's reader drops are measured, methods under their own name
- runner complexity: a file lizard stays blind in fails complexity, names the file, never fails the run
- runner complexity: a function longer than lizard's default 1000 lines is not a warning (-L 1500)
- runner complexity: a lizard Traceback is a fail, figures zeroed, manifest numeric
- runner complexity: a warned run exiting 1 with a valid footer is measured, not crashed
- runner complexity: stderr noise with exit 0 does not reach the parse
- runner complexity: exit 124 is the bound note, numeric manifest, no per-file retry
- runner complexity: a file lizard raises on is crashed, named, and never reported blind
- runner complexity: a raise no single file reproduces is a whole-tree crash
- runner complexity: the real 1.24.0 for-header crash is measured through the shadow

### test_kit_vendor_sync.lua (59)

- parseIconLine: the three forms
- parseIconLine: `all` without a parenthesized reason is refused
- parseIconLine: malformed lists are refused, naming why
- iconDeclaration: absent, placed, misplaced, doubled
- iconDeclaration: anchored, so prose that mentions the line is not a second one
- missingMarks: a list must name what the library draws, and only what the catalog carries
- the library-drawn marks are all real Media icons
- iconCatalog: names and attribution by set folder
- requiredIcons: attribution travels with its set, unknown names come back
- cappedList: ten names, then a count
- parseSoundLine: the three forms
- parseSoundLine: malformed lines are refused, naming why
- soundDeclaration: no line means none, not a transition
- soundDeclaration: placed, misplaced, doubled
- soundCatalog and requiredSounds: a pack is its folder, credits and license included
- vendor sync: a provenance tag the sibling cannot resolve is a skip naming the tag
- vendor sync: once the tag resolves, a copy whose content differs fails
- vendor sync: at a resolvable tag a missing file and an extra file each fail
- vendor sync: an absent sibling checkout is still a skip, before any tag is read
- vendor sync: a byte-identical PDF holding CR LF pairs passes, and one edited byte fails
- vendor sync: a CR LF copy of an LF text blob passes, and one edited byte under it fails
- vendor sync: every extension .gitattributes pins binary is one the gate compares raw
- vendor sync: no `LibKa0s icons:` line is the whole-folder gate
- vendor sync: `none.` ships no icon and no icon license
- vendor sync: a list ships exactly its icons and their sets' attribution
- vendor sync: a list that leaves out a library-drawn icon fails, and says which
- vendor sync: an undeclared icon fails, counted and named
- vendor sync: a name the tag does not carry fails, even if a stray file vouches for it
- vendor sync: a declared icon that differs from the tag fails
- vendor sync: outside media/icons the copy is still compared whole
- vendor sync: `all` needs its reason, and with one is the whole folder
- vendor sync: no `LibKa0s sounds:` line is none, so a copied pack fails until pruned
- vendor sync: a tag without media/sounds and no line passes, as every tag before v1.96.0
- vendor sync: `none.` ships no sound, and an empty folder passes
- vendor sync: a list ships exactly its packs, credits and license included
- vendor sync: an undeclared pack fails, and a declared one that differs from the tag fails
- vendor sync: a pack the tag does not carry fails, even if a stray file vouches for it
- vendor sync: `all.` compares media/sounds whole; a malformed line fails
- vendor sync: outside both carved folders the copy is still compared whole
- prune-icons: a list keeps its icons and attribution, and the gate then passes
- prune-icons: none empties the folder; all and no line remove nothing
- prune-icons: an unknown name is refused and nothing is removed
- prune-icons: no sounds line removes every pack in the same run, and the gate passes
- prune-icons: a sounds list keeps its packs whole; all keeps everything
- prune-icons: an unknown pack is refused and nothing is removed from either folder
- parseForeverLine: yes and no, with a period; everything else refused, naming why
- foreverDeclaration: no line is no; under sounds, or under icons with no sounds line
- foreverDeclaration: misplaced, doubled, malformed and prose mentions
- xmlScripts and foreverFiles: listed .lua in order, comments skipped, the aggregate included
- tocForeverProblems: yes lists it once directly after LibKa0s.xml; no never lists it
- vendor sync: no `LibKa0s forever:` line is no, so the copied Forever files fail until pruned
- vendor sync: under no, a TOC that lists LibKa0sForever.xml fails
- vendor sync: under yes the files ship whole and the TOC lists the aggregate after LibKa0s.xml
- vendor sync: a tag without LibKa0sForever.xml ignores the line, as every tag before v1.138.0
- vendor sync: a malformed Forever line fails, at a tag that carries the aggregate
- vendor sync: with icons and sounds whole, the Forever carve still holds
- prune-icons: no Forever line removes the aggregate and its files, and the gate passes
- prune-icons: yes keeps the Forever files; a TOC at odds with the line is a NOTE
- prune-icons: a malformed Forever line is refused and nothing is removed anywhere

### test_kit_skin_values.lua (39)

- skin values: a planted color of each shape is reported, and only those lines
- skin values: a planted texture of each shape is reported, and only those lines
- skin values: a setter's path is one hit, not two
- skin values: a parenthesis in a string does not end a call
- skin values: a line's trailing comment is cut, and CRLF keeps the count
- skin values: a host's own paint call is read at its named positions
- skin values: a row of numbers past a color's range is data
- skin values: each category takes what its ruling leaves alone
- skin values: a numeric `or` past the color positions is no hit, nor is a token fallback
- skin values: a hit is reported once however many values share a CreateColor
- skin values: a category takes nothing past its ruling
- skin values: the seam, defaults/ and the locales are out by file
- skin values: chat by file is for escapes, never a numeric color
- skin values: a host row excuses its line and is used
- skin values: a row reaches only its own file
- skin values: a stale row fails
- skin values: a row that repeats a category is stale
- skin values: a row needs its file, substring, why and cause id
- skin values: a color kept in a table, a keyed table, an assignment or a return is reported (97.19)
- skin values: each new shape says which it is (97.19)
- skin values: a table over several lines is read whole (97.19)
- skin values: tex coords, an inset or a padding of components is no color (97.19)
- skin values: counters and zero returns are no color (97.19)
- skin values: a kept color of alpha 0 draws nothing, so no hit (97.19)
- skin values: the categories that took a call take the new shapes where they should (97.19)
- skin values: a row may name a kit row category in place of a cause (U-6)
- skin values: three or four numbers that are no color take the "not a color" category (review of SD-LK-GUARD)
- skin values: a row category is one the kit names, and never beside a cause (U-6)
- skin values: it reads the tracked scope, without the seam or a file git does not track
- skin values: a host's paths replace the scope
- skin values: no git fails
- skin values: no io.popen fails
- skin values suite: unset facts are one declared skip that names the rule
- skin values suite: facts that are no table fail at load
- skin values suite: a clean tree passes, its planted value proving the check
- skin values suite: a typed value fails, naming its line
- skin values suite: a stale row fails
- skin values suite: a causeless row fails
- skin values suite: no git fails

### test_kit_skin_switch.lua (55)

- skin switch: the probe gives every token a value of its kind
- skin switch: every probe color is its own, and none is Ka0s Default's
- skin switch: the tokens a real skin shares are apart under the probe
- skin switch: a number, a bool and a list move off Ka0s Default
- skin switch: a string takes another skin's value where one exists
- skin switch: the probe leaves no skin behind, and the owner keeps its choice
- skin switch: a spy sees a frame's regions and children, and comes off again
- skin switch: a spied setter still draws
- skin switch: a run takes its spies off the surface
- skin switch: a surface that follows a token passes
- skin switch: a surface that redraws its literal fails, naming the setter
- skin switch: a surface that draws nothing on a switch fails
- skin switch: a surface built before the switch repaints with no host call
- skin switch: a hidden surface is read as it paints when it shows, and nothing is left pending
- skin switch: a region made on the first repaint is compared on the later two
- skin switch: only one surface's own draws count
- skin switch: a table argument is compared by contents
- skin switch: a change the skin did not cause does not pass a literal surface
- skin switch: noise leaves a surface that does follow the skin passing
- skin switch: a surface that only draws noise is told so
- skin switch: a setter only one skin draws is a change
- skin switch: a host that skips an unchanged repaint still reads as changing
- skin switch: a bar whose texture never moves fails while its color still moves (97.18 b)
- skin switch: a bar whose texture and color follow passes (97.18 b)
- skin switch: a StatusBar drawn on no switch is reported (97.18 c)
- skin switch: a bar's fill Texture drawn by SetTexture is read (97.18 c)
- skin switch: a clear StatusBar is left out when the surface says clear (97.18 c)
- skin switch: a bar color of alpha 0 counts as clear (97.18 c)
- skin switch: a white base under a token tint passes by default (97.18 d)
- skin switch: expect = "texture" asks a Texture fill's path to move (97.18 d)
- skin switch: a surface that expects a texture and draws none fails (97.18 d)
- skin switch: a color that never moves fails while the face still moves (97.18 b)
- skin switch: a string whose face moves and whose color is never set is reported (97.18 b)
- skin switch: a string colored by its font object or a |c escape is not colorless (review of SD-LK-GUARD)
- skin switch: a face that stays put fails in the first pass and is not asked in the second (97.18 b)
- skin switch: a shadow that never moves fails while the color moves (97.18 b)
- skin switch: hold = "texture" leaves a StatusBar's fill out (97.18 b)
- skin switch: a family moves when any one of its setters does
- skin switch: expect, hold and clear take only what they can mean
- skin switch: the live run declares the library's own surfaces (97.18 e)
- skin switch: the fixture's LSM fake paints a distinct bar texture per skin (97.18 a)
- skin switch: the first pass clears the Scope
- skin switch: the first pass turns a companion on
- skin switch: a Scope-ignored surface is excluded from the second pass
- skin switch: a companion surface is excluded from the second pass
- skin switch: a surface with neither still has to change in the second pass
- skin switch: the second pass holds the Scope ignored while it switches
- skin switch: a surface that raises is reported, and state comes back
- skin switch: facts name a registered owner and at least one surface
- skin switch: a surface needs a name, a build and a Scope it can mean
- skin switch: two surfaces may not share a name
- skin switch suite: unset facts are one declared skip that names the rule
- skin switch suite: bad facts fail at load
- skin switch suite: a surface gets a case per pass, and an excluded one its first only
- skin switch suite: a surface that does not change fails its case

### test_kit_client_globals.lua (16)

- client_globals_flags_setdesaturation: a bare call no client has is flagged for both
- client_globals_ignores_guarded: a presence test on the same name excuses the call
- client globals: a name in a comment or a string is neither a call nor a guard
- client globals: what the addon declares is its own, whatever the shape
- client globals: methods, fields and real client functions are no findings
- client globals: a C_ member missing on one client is flagged on that client alone
- client globals: a vendored AceGUI site passes with no addon row, addon code stays checked
- client globals: an addon row's path scopes it, and a built-in is never stale
- client globals: a local in one file never masks an unguarded call in another
- client globals: a table field is no declaration
- client globals: the live and forever sets differ where the data says, and carry their SHAs
- client globals: the TOC picks the clients, forever only on a 16xxx Interface
- client globals: the allowlist excuses, needs a reason and goes stale
- client globals: no git fails rather than passing over nothing
- client globals suite: a clean repo passes, a missing global fails with file:line name client
- client globals suite: tests/ is not scanned, libs/ is, and forever counts on a 16xxx TOC

### test_kit_toc_paths.lua (9)

- toc paths: a comment's paths are found in both slash directions, in order
- toc paths: trailing dots and punctuation are not part of the path
- toc paths: file lines, bare folders, placeholders and other folders are not checked
- toc paths: the Drop Watcher shape, a deleted module named in comments, fails on each line
- toc paths: a live file, a live folder, a case-only difference and a matching glob pass
- toc paths: a tracked file the disk no longer has is stale
- toc paths: only the root TOCs are read
- toc paths: the disk probe and the reader see this checkout
- toc paths: this repository is tracked and has no root TOC, so the live gate is a skip here

### test_kit_perf_budget.lua (12)

- perf budget: the budgets are the owner's, and the default factor is 2
- perf budget: an open within budget times the factor is ok, and prints one line
- perf budget: past the budget times the factor is OVER, and the line says which figure
- perf budget: ms is the largest iteration, never the mean
- perf budget: a host's budget overrides the kind's
- perf budget: bytes are gross with the collector stopped, judged strictly against a ceiling
- perf budget: countCalls counts the client's functions and C_ members, and restores them
- perf budget: rows come from a rows counter, else from the scenario's answer, and exact is exact
- perf budget: a ceiling on a figure the check did not measure raises
- perf budget: stepped work judges its largest step and counts its steps
- perf budget: stepped work that never finishes raises, and finish counts the breaches
- perf budget: finish exits 1 on a breach and 0 without one

### test_kit_foreverdb_loads.lua (7)

- foreverdb loads: the large addons are ForeverDB and every ForeverDB_<Part>
- foreverdb loads: every spelling of a load with a literal name is found
- foreverdb loads: a computed name counts only in a file that names ForeverDB
- foreverdb loads: comments, other addons, definitions and mentions are not loads
- foreverdb loads: a finding prints its file, line, call and reason
- foreverdb loads: the allowlist excuses by path and reports bad and stale rows
- foreverdb loads: this repo's only loads are the gate's own, recorded in the allowlist

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (1)

- skin values: skinning-§1 (skipped: Kit.skinValues is not set in the runner, so this repo's typed colors and textures are not gated yet. Every addon that adopted skins owes skinning-§1; wire Kit.skinValues to adopt it)

### test_skin_switch.lua (19)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: a window's panel changes
- skin switch: a window's panel changes with the Scope ignored
- skin switch: a string changes
- skin switch: a string changes with the Scope ignored
- skin switch: a settings row changes
- skin switch: a Bar changes
- skin switch: a Bar changes with the Scope ignored
- skin switch: a Charts bar row changes
- skin switch: a Charts bar row changes with the Scope ignored
- skin switch: a TestStrip changes
- skin switch: a TestStrip changes with the Scope ignored
- skin switch: a Footer changes
- skin switch: a Footer changes with the Scope ignored
- skin switch: a DragHandle changes
- skin switch: a DragHandle changes with the Scope ignored
- skin switch: a Dropdown row changes
- skin switch: a Dropdown row changes with the Scope ignored

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_core.lua | 52 |
| test_core_follow_color.lua | 9 |
| test_core_pixel_size.lua | 4 |
| test_core_pixel_watch.lua | 10 |
| test_core_icon.lua | 9 |
| test_core_resize.lua | 26 |
| test_core_resize_lock.lua | 14 |
| test_tooltip.lua | 32 |
| test_tooltip_place.lua | 20 |
| test_tooltip_sites.lua | 24 |
| test_tooltip_guard.lua | 3 |
| test_tooltip_follow.lua | 20 |
| test_tooltip_block.lua | 28 |
| test_tooltip_block_paint.lua | 22 |
| test_tooltip_block_roles.lua | 22 |
| test_tooltip_block_header.lua | 22 |
| test_tooltip_block_show.lua | 13 |
| test_env.lua | 9 |
| test_compat.lua | 64 |
| test_compat_containers.lua | 30 |
| test_role.lua | 29 |
| test_lifecycle.lua | 22 |
| test_lifecycle_debug.lua | 14 |
| test_stepper.lua | 19 |
| test_stepper_idle.lua | 12 |
| test_stepper_announce.lua | 26 |
| test_stepper_index.lua | 22 |
| test_bus.lua | 30 |
| test_schema.lua | 34 |
| test_schema_write.lua | 41 |
| test_schema_batch.lua | 22 |
| test_pool.lua | 23 |
| test_item.lua | 23 |
| test_foreverdb.lua | 36 |
| test_foreverdb_lookups.lua | 45 |
| test_foreverdb_spots.lua | 22 |
| test_foreverdb_toys.lua | 7 |
| test_foreverdb_creatures.lua | 30 |
| test_foreverdb_creatures_step.lua | 26 |
| test_foreverdb_store.lua | 18 |
| test_foreverdb_sources.lua | 17 |
| test_foreverdb_search_topk.lua | 6 |
| test_foreverdb_npc_rows.lua | 25 |
| test_foreverdb_load.lua | 34 |
| test_fdb_large_fixture.lua | 7 |
| test_recipes.lua | 20 |
| test_recipes_step.lua | 17 |
| test_announce_seams.lua | 9 |
| test_forever_aggregate.lua | 5 |
| test_verdict.lua | 8 |
| test_verdict_classdata.lua | 18 |
| test_verdict_tokens.lua | 19 |
| test_verdict_kernel.lua | 44 |
| test_verdict_forever.lua | 5 |
| test_verdict_offspec.lua | 14 |
| test_verdict_reads.lua | 6 |
| test_verdict_collect.lua | 16 |
| test_verdict_facts.lua | 25 |
| test_verdict_score.lua | 19 |
| test_verdict_score_retry.lua | 11 |
| test_verdict_judge_cache.lua | 12 |
| test_verdict_gear.lua | 25 |
| test_verdict_instances.lua | 23 |
| test_verdict_settings.lua | 25 |
| test_verdict_golden.lua | 66 |
| test_glow.lua | 15 |
| test_toast.lua | 55 |
| test_toast_stack.lua | 36 |
| test_toast_coverage.lua | 10 |
| test_feed.lua | 29 |
| test_feed_model.lua | 37 |
| test_feed_style.lua | 49 |
| test_feed_style_43.lua | 15 |
| test_feed_glow.lua | 4 |
| test_feed_alloc.lua | 3 |
| test_feed_motion.lua | 17 |
| test_feed_input.lua | 23 |
| test_feed_close.lua | 11 |
| test_feed_preview.lua | 15 |
| test_feed_opacity.lua | 8 |
| test_secret_first.lua | 2 |
| test_secret_readers.lua | 4 |
| test_callout.lua | 52 |
| test_callout_look.lua | 32 |
| test_callout_voice.lua | 30 |
| test_callout_settings.lua | 34 |
| test_callout_schema.lua | 25 |
| test_callout_layout.lua | 18 |
| test_callout_glow.lua | 16 |
| test_callout_tag.lua | 10 |
| test_callout_coverage.lua | 16 |
| test_waypoint_arrow.lua | 37 |
| test_waypoint_arrow_settings.lua | 15 |
| test_waypoint_arrow_text.lua | 17 |
| test_waypoint_arrow_position.lua | 11 |
| test_waypoint_arrow_menu.lua | 14 |
| test_waypoint_arrow_sample_strip.lua | 9 |
| test_waypoint_arrow_provider.lua | 25 |
| test_waypoint_arrow_opacity.lua | 10 |
| test_charts.lua | 15 |
| test_charts_draw.lua | 31 |
| test_charts_host.lua | 18 |
| test_charts_heatmap.lua | 18 |
| test_media.lua | 38 |
| test_media_fonts.lua | 11 |
| test_icon_browser_sources.lua | 28 |
| test_icon_browser.lua | 33 |
| test_icon_browser_search.lua | 18 |
| test_icon_browser_lease.lua | 23 |
| test_skin.lua | 36 |
| test_skin_override.lua | 28 |
| test_skin_outline.lua | 19 |
| test_skin_owner_tokens.lua | 17 |
| test_skin_escape.lua | 6 |
| test_skin_remap.lua | 12 |
| test_skin_repaint_shown.lua | 10 |
| test_skin_icon_border.lua | 21 |
| test_skin_stock_default.lua | 9 |
| test_skin_defs.lua | 44 |
| test_skin_row_contrast.lua | 7 |
| test_skin_hud_tokens.lua | 7 |
| test_skin_hud_members.lua | 30 |
| test_skin_host_gaps.lua | 46 |
| test_skin_width_parity.lua | 18 |
| test_skin_button_contrast.lua | 10 |
| test_footer_button_hover.lua | 46 |
| test_skin_primary_disabled.lua | 19 |
| test_skin_paint.lua | 46 |
| test_skin_paint_controls.lua | 35 |
| test_skin_eui.lua | 33 |
| test_skin_ace.lua | 28 |
| test_skin_ace_tree.lua | 14 |
| test_widgets.lua | 58 |
| test_widgets_menu.lua | 23 |
| test_widgets_menu_selected.lua | 9 |
| test_widgets_submenu.lua | 18 |
| test_widgets_menu_follow.lua | 5 |
| test_widgets_reorderlist.lua | 24 |
| test_widgets_draghandle.lua | 49 |
| test_widgets_draghandle_place.lua | 5 |
| test_widgets_draghandle_layers.lua | 12 |
| test_widgets_draghandle_fit.lua | 10 |
| test_widgets_draghandle_marks.lua | 7 |
| test_widgets_draghandle_rightclick.lua | 9 |
| test_widgets_draghandle_anchor.lua | 59 |
| test_widgets_linechart_math.lua | 21 |
| test_widgets_linechart.lua | 22 |
| test_widgets_autocomplete.lua | 37 |
| test_widgets_searchbox.lua | 16 |
| test_widgets_searchbox_clear.lua | 11 |
| test_widgets_searchbox_debounce.lua | 16 |
| test_widgets_savebox.lua | 39 |
| test_widgets_savebox_skin.lua | 7 |
| test_widgets_loading.lua | 7 |
| test_widgets_virtual_list.lua | 16 |
| test_widgets_virtual_band.lua | 22 |
| test_widgets_reorder_pool.lua | 18 |
| test_widgets_reorder_pool_ext.lua | 34 |
| test_widgets_teststrip.lua | 21 |
| test_widgets_teststrip_dock.lua | 22 |
| test_widgets_marker.lua | 13 |
| test_widgets_tool_scale.lua | 15 |
| test_widgets_footer.lua | 32 |
| test_widgets_bar.lua | 24 |
| test_skin_follow_bars.lua | 15 |
| test_skin_follow_callout.lua | 22 |
| test_skin_follow_shells.lua | 12 |
| test_header_buttons.lua | 27 |
| test_header_buttons_state.lua | 19 |
| test_header_minimize.lua | 14 |
| test_header_fold_marker.lua | 12 |
| test_widgets_fade.lua | 17 |
| test_fade_windows.lua | 9 |
| test_widgets_framepick.lua | 15 |
| test_export.lua | 24 |
| test_export_job.lua | 12 |
| test_export_window.lua | 14 |
| test_export_window_step.lua | 13 |
| test_export_window_pin.lua | 1 |
| test_export_chat.lua | 21 |
| test_export_window_chat.lua | 24 |
| test_export_window_marker.lua | 14 |
| test_widgets_reorder.lua | 7 |
| test_widgets_skin.lua | 30 |
| test_widgets_skin_scope.lua | 20 |
| test_widgets_pixel_edges.lua | 15 |
| test_debuglog.lua | 73 |
| test_debuglog_coreskew.lua | 2 |
| test_debuglog_copytiming.lua | 10 |
| test_debuglog_diagnostics.lua | 47 |
| test_debuglog_gates.lua | 20 |
| test_debuglog_unchanged.lua | 7 |
| test_debuglog_descriptor.lua | 7 |
| test_debuglog_plain.lua | 10 |
| test_debuglog_report.lua | 31 |
| test_debuglog_report_step.lua | 21 |
| test_debuglog_footer.lua | 7 |
| test_debuglog_fold.lua | 12 |
| test_debuglog_timing.lua | 11 |
| test_resize_windows.lua | 23 |
| test_tool_windows_layering.lua | 8 |
| test_tool_windows_skin.lua | 20 |
| test_tool_windows_scope.lua | 10 |
| test_tool_scale_windows.lua | 18 |
| test_slash.lua | 77 |
| test_slash_parse.lua | 33 |
| test_slash_disabled.lua | 16 |
| test_slash_refusal.lua | 7 |
| test_slash_profile.lua | 30 |
| test_slash_debug.lua | 14 |
| test_slash_perfheld.lua | 9 |
| test_launcher.lua | 50 |
| test_launcher_skin.lua | 8 |
| test_launcher_extras.lua | 16 |
| test_atenable.lua | 21 |
| test_options.lua | 57 |
| test_options_render.lua | 28 |
| test_options_bulk.lua | 11 |
| test_options_fontpreload.lua | 20 |
| test_options_widgets.lua | 55 |
| test_options_choicegrid.lua | 22 |
| test_options_flow.lua | 54 |
| test_options_flow_seams.lua | 17 |
| test_options_landing.lua | 27 |
| test_options_section_parent.lua | 6 |
| test_options_ids.lua | 35 |
| test_options_idlist.lua | 24 |
| test_options_idlist_layout.lua | 39 |
| test_options_tabs.lua | 41 |
| test_options_tabs_muted.lua | 5 |
| test_options_tabbed.lua | 20 |
| test_options_tabbed_keep.lua | 13 |
| test_options_tabbed_switch.lua | 15 |
| test_options_tabbed_step.lua | 14 |
| test_options_tabbed_own.lua | 14 |
| test_options_clients.lua | 9 |
| test_gate_clients.lua | 8 |
| test_options_banner_acts.lua | 11 |
| test_options_nav.lua | 14 |
| test_options_sidetabs.lua | 12 |
| test_options_drawer.lua | 26 |
| test_options_keybinds_model.lua | 26 |
| test_options_keybinds.lua | 30 |
| test_options_keybinds_sync.lua | 14 |
| test_options_appearance.lua | 37 |
| test_options_fade_rows.lua | 15 |
| test_options_default_line.lua | 22 |
| test_options_savebox.lua | 37 |
| test_options_savebox_host.lua | 16 |
| test_options_appearance_overrides.lua | 26 |
| test_options_skin_picker.lua | 43 |
| test_options_skin_picker_shared.lua | 10 |
| test_options_skin_picker_close.lua | 13 |
| test_options_skin_picker_default.lua | 15 |
| test_options_skin_picker_preview.lua | 23 |
| test_options_skin_picker_faces.lua | 15 |
| test_options_skin_picker_rows.lua | 53 |
| test_options_skin_picker_warm.lua | 13 |
| test_options_skin_verb.lua | 7 |
| test_options_skin_notice.lua | 6 |
| test_options_skin_notice_arm.lua | 11 |
| test_options_idsuggest.lua | 29 |
| test_options_idsuggest_frames.lua | 15 |
| test_options_idlist_remove.lua | 8 |
| test_skin_marks.lua | 18 |
| test_skin_ace_confirm.lua | 13 |
| test_skin_step_arrows.lua | 11 |
| test_skin_ace_dropdown.lua | 7 |
| test_widgets_small_misses.lua | 12 |
| test_title_shape.lua | 10 |
| test_shell_band.lua | 8 |
| test_header_band.lua | 11 |
| test_header_title_bound.lua | 8 |
| test_skin_font_role.lua | 4 |
| test_options_header_layout.lua | 10 |
| test_options_switched.lua | 25 |
| test_options_media.lua | 43 |
| test_options_icon_chooser.lua | 22 |
| test_options_combat.lua | 33 |
| test_options_combat_debug.lua | 16 |
| test_options_refuse_combat.lua | 5 |
| test_options_pullout_close.lua | 24 |
| test_options_compose.lua | 39 |
| test_options_compose_arm.lua | 12 |
| test_options_compose_master.lua | 20 |
| test_options_compose_sim.lua | 19 |
| test_options_compose_tooltips.lua | 13 |
| test_options_compose_needs.lua | 11 |
| test_options_reset_tooltip.lua | 7 |
| test_options_skin.lua | 22 |
| test_options_tooltip_skin.lua | 9 |
| test_options_tooltip_fn.lua | 11 |
| test_options_chrome_skin.lua | 15 |
| test_icon_rule.lua | 14 |
| test_options_compose_skin.lua | 26 |
| test_options_compose_flags.lua | 6 |
| test_options_compose_follow.lua | 13 |
| test_options_throttle.lua | 4 |
| test_perf_core.lua | 81 |
| test_perf_run.lua | 42 |
| test_perf_panel.lua | 46 |
| test_perf_command.lua | 22 |
| test_perf_budget.lua | 11 |
| test_perf_toplevel.lua | 7 |
| test_perf_isolation.lua | 12 |
| test_perf_client.lua | 12 |
| test_sim_seam.lua | 32 |
| test_sim_session.lua | 58 |
| test_sim_timeline.lua | 41 |
| test_sim_verbs.lua | 42 |
| test_sim_autoplay.lua | 16 |
| test_sim_panel.lua | 41 |
| test_sim_panel_controls.lua | 19 |
| test_sim_panel_render.lua | 36 |
| test_sim_panel_shown.lua | 9 |
| test_sim_panel_close.lua | 16 |
| test_sim_isolation.lua | 11 |
| test_sim_stub.lua | 6 |
| test_sim_host.lua | 7 |
| test_sim_sample.lua | 31 |
| test_sim_start_panel.lua | 11 |
| test_sim_doc_contract.lua | 3 |
| test_loader.lua | 6 |
| test_parallel.lua | 4 |
| test_kit_limits.lua | 12 |
| test_kit_after_suite.lua | 6 |
| test_kit_asserts.lua | 11 |
| test_kit_secrets.lua | 36 |
| test_kit_latch.lua | 9 |
| test_kit_flush_notes.lua | 5 |
| test_kit_real_name.lua | 13 |
| test_kit_bindings.lua | 20 |
| test_kit_degradation.lua | 8 |
| test_glyph_guard.lua | 12 |
| test_mock_base.lua | 33 |
| test_mock_ace.lua | 40 |
| test_mock_record.lua | 49 |
| test_mock_events.lua | 22 |
| test_mock_resize.lua | 6 |
| test_mock_client.lua | 13 |
| test_mock_lines.lua | 5 |
| test_mock_bindings.lua | 17 |
| test_mock_layers.lua | 7 |
| test_mock_paint.lua | 19 |
| test_mock_screen.lua | 4 |
| test_mock_foreverdb.lua | 9 |
| test_surface_parity.lua | 7 |
| test_versioning.lua | 14 |
| test_api_page_integrity.lua | 2 |
| test_kitsync.lua | 12 |
| test_prose.lua | 8 |
| test_lintconfig.lua | 4 |
| test_register.lua | 5 |
| test_kit_inventory.lua | 42 |
| test_kit_eol.lua | 28 |
| test_kit_prose.lua | 20 |
| test_kit_runner.lua | 26 |
| test_kit_vendor_sync.lua | 59 |
| test_kit_skin_values.lua | 39 |
| test_kit_skin_switch.lua | 55 |
| test_kit_client_globals.lua | 16 |
| test_kit_toc_paths.lua | 9 |
| test_kit_perf_budget.lua | 12 |
| test_kit_foreverdb_loads.lua | 7 |
| test_eol.lua | 2 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_switch.lua | 19 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 3 |
| **Total** | **7548** |
