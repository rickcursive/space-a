# Design

## Context

See `proposal.md` - Why. Current state in `src/Main.elm` and `src/port.js`:

- The bottom HUD draws gauges, a button row built from `hud.actions` (`allActions =
  [North, East, South, West, Scan]`), Undo and Submit, then the queue slots
  (`Q [ ][ ][ ][ ]`). `port.js` lays the buttons out in `hudLayout` and routes
  clicks to `hudAction`.
- The tile popup menu is `Model.menu : Maybe Coord`, `MenuView`, `menuLayout` /
  `menuColors` / `lastMenu` in `port.js`, and the `menuAction` port with
  `MenuScan`, `MenuUndo`, `MenuAction` messages. It offers Scan, Undo, Submit.
- Interactive mode (`Model.interactive`) drives `reachableCells` (BFS from
  `queueOrigin` with budget `maxActions - List.length model.queue`), borders,
  `queuePath`, `hoverPath` and `target`. `pathActions` returns the moves from
  `queueOrigin` to the hovered tile; `tapTile` commits them.
- `arrowsFrom` skips `Scan` (its `dirName` is `""`), so committed scans are
  currently invisible in the world preview.
- No keyboard handling exists anywhere; `port.js` only listens to pointer events.

## Goals / Non-Goals

**Goals:**
- Replace the popup menu and HUD action buttons with an ability bar + big red
  Submit, keeping queue display, Undo and path arrows.
- Make Scan a targeted ability with a reduced movement budget while armed.
- Keyboard play: `1`-`4` ability slots, `Space` submit / dialogue advance.

**Non-Goals:**
- No new abilities beyond Scan; slots 2-4 stay empty and inert.
- No change to turn rules, action limit N (still 4), resolution, fog, camera.
- No change to movement mechanics: tapping tiles is the only movement input.
- No new tile kinds, no audio, no DOM controls.

## Decisions

### Armed ability state
Add `armed : Maybe Action` to `Model` (only `Just Scan` occurs; `Nothing`
otherwise). Interactive mode is always on while playing outside the starting
dialogue: `init` starts with `interactive = True`, `startRun` sets it off while
the dialogue is active, `advanceDialogue` re-enables it when the last line is
dismissed and the status is `Playing`, `submit` keeps it on while the status is
`Playing`, and finishing a turn's execution re-enables it while playing. The
draw view gates all preview overlays on `interactive && dialogue == Nothing`.
Tapping the ship tile no longer toggles the mode; it clears the hover, or
commits an armed ability in place when the queue is empty. `markQueueChanged` is
removed since queue edits no longer toggle the mode. Arming keeps `hovered`;
disarming on submit, execution start and commit. `MenuScan`/`MenuUndo`/`MenuAction`
and `menuMessage` are removed; a new `AbilitySlot Int` message and `HudAction`
"Undo"/"Submit" route through `updateGame`. `Model.menu`, `MenuView`, `menu` in
`FrameView`, `menuButtons`, `menuOptionView` and the `menuAction` port go away.

### Reduced budget
`reachableCells` computes `budget = maxActions - List.length model.queue - (if
model.armed /= Nothing then 1 else 0)`. Everything else (borders, `pathActions`,
highlight, hover path) already derives from `reachableCells`, so the N-1 rule
falls out without touching pathfinding. A tile beyond the reduced budget keeps
the existing "target only, click ignored" behaviour.

### Committing with an armed ability
In `tapTile`'s commit branch, after `pathActions` returns moves, append
`armed` to the list before queueing and clear `armed`. When the queue is empty
the queue end is the ship tile; the ship-tile branch runs first and currently
toggles interactive off, so when `armed /= Nothing` and the queue is empty the
ship-tile tap commits `[armed]` instead (via `queueAction`). An armed ability
with a full queue cannot arm (slot disabled), and `addAction` still enforces the
limit.

### Ability markers in the world preview
`FrameView` gains `scanMarks : List TilePos` (camera-relative viewport tiles) for
the committed queue: walk the queue with `previewStep`, and whenever the step is
`Scan`, record the ship position at that point. The hover marker (armed + hovered
reachable tile) reuses the same list from a separate `hoverMarks` field, or is
appended as an extra mark with a dim/bright flag: use `marks : List MarkView`
with `{ col, row, kind, bright }` and keep it one field. `port.js` draws the
scan icon (a small ring/radar glyph built from the existing mask style) on those
tiles after the path arrows. Queue slots still show `Scan` labels via
`actionLabel`.

### Ability bar payload and layout
Replace `HudView.actions : List ButtonView` with `abilities : List AbilityView`
(`{ key : String, ability : String, armed : Bool, enabled : Bool }`) — always
four entries, key `"1"`..`"4"`, ability `"scan"` or `""`, `enabled` false for
empty slots and for Scan when the queue is full / not playing / executing.
Keep `undoEnabled`, `submitEnabled`, `queue`, `maxActions`, `activeSlot`,
`status`.

`hudLayout` in `port.js` builds one action-bar row: four square slots (20x14
logical in the wide bar, 24x24 in the narrow bar) with the key number in a
corner and the scan icon (or empty) inside, then a round red Submit button (a
circle of the action-row height with a submit arrow symbol, no text) after the
slots. The queue row keeps `Q`, the four slots and the Undo button. The
wide bar keeps 48 px height; the narrow bar keeps 88 px and wraps the Submit
button onto a second row when the width does not fit. HUD hit-testing sends
`hudAction` with the slot label (`"1"`..`"4"`, `"Undo"`, `"Submit"`); empty
slots are drawn disabled and ignored. Submit uses a red palette
(`#b3261e` fill, `#ff7f7f` border/text) in `drawButton` via a color set.

### Keyboard
Add `port keyAction : (String -> msg) -> Sub msg` in `Main.elm` and a
`window.addEventListener("keydown", ...)` in `port.js` that maps `Digit1`-
`Digit4`/`Numpad1`-`Numpad4` to `"1"`-`"4"` and `Space` to `"submit"` (with
`preventDefault()` for Space to stop page scroll). The Elm side (`KeyAction
String`) routes digits to `AbilitySlot`, and `"submit"` to: advance dialogue if
`model.dialogue /= Nothing` (same path as `DialogueTap`), else `Submit` when
playing and not executing. Screens other than playing are ignored by the
existing `updateGame` guards. The dialogue gate already blocks everything else
while `model.dialogue /= Nothing`.

### Help and dialogue text
`ScreenHelp` lines change to mention tapping tiles to build a path, the ability
bar/keys `1`-`4`, and `SPACE` to submit. The starting dialogue lines stay
in-world (no control names) so they are unchanged.

## Risks / Trade-offs

- [Armed state lost on mode toggle] → interactive mode is always on while
  playing; execution and run end clear it and the next turn re-enables it, so
  the two states stay consistent.
- [Space scrolls the page] → `preventDefault()` on Space in the keydown handler.
- [Narrow layout overflow] → the narrow bar is 88 px tall with 24 px controls and
  wraps the Submit button onto a second row when needed, as the existing buttons
  already wrap.
- [Scan marker on a blocked/unreachable tile] → markers are only drawn for
  committed queue positions computed with `previewStep`, which already respects
  blocked moves; hover markers only appear for reachable tiles.
- [Touch users lose Scan access if slots are too small] → narrow layout uses the
  existing 24 px touch size for slots and Submit.
- [Existing tests assume HUD `actions` and menu state] → update
  `tests/GameTest.elm` in the same change; the menu tests are deleted and
  replaced with ability-bar tests.
- [Renderer hit-testing untested] → `port.js` has no JS test harness; layout and
  keyboard wiring are verified manually in the browser, as with previous HUD
  changes.

## Open Questions

None.
