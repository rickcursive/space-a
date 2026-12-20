# Proposal

## Why

Tile navigation lets the player schedule moves by tapping tiles, but non-movement actions (`Scan`) and finishing the turn (`Submit`) still require leaving the canvas for the HUD. Tapping the last committed tile of the preview is a free gesture slot (it currently appends nothing) and a natural place to offer tile-local actions right where the player is looking.

## What Changes

- Tapping the queue-end tile (the last tile of the committed preview path) while interactive mode is on and the queue is non-empty opens a context menu anchored beside that tile instead of committing anything.
- The menu offers three options:
  - **Scan** — appends one `Scan` action to the queue; disabled when the queue is full.
  - **Undo** — removes the last queued action and moves the menu to the new queue end (closes when the queue empties or ends at the ship tile).
  - **Submit** — submits the turn through the existing submit path.
- Choosing `Scan` or `Submit` closes the menu. Tapping any other tile closes the menu and processes that tap normally (preview/commit). Tapping the queue-end tile again toggles the menu. Submitting or leaving interactive mode also closes it.
- The menu is rendered as an HTML overlay on the existing `#app` layer, positioned beside the canvas tile from the canvas rect reported by `port.js`; no canvas drawing changes for the menu itself.

## Capabilities

### New Capabilities
<!-- None: the behavior extends pointer-driven tile navigation. -->

### Modified Capabilities
- `tile-navigation`: new requirements for a tile action menu opened at the queue end, with scenarios for opening, choosing Scan (and its limit), Undo, choosing Submit, and dismissal.

## Impact

- `src/Main.elm`: `Model.menu : Maybe Coord`, `Model.canvas : Maybe CanvasRect`, the queue-end menu branches in `tapTile`, `MenuScan`/`MenuUndo` messages, and an overlay in `view` positioned from the canvas rect and tile mapping.
- `src/port.js`: `canvasRect` port reporting `canvas.getBoundingClientRect()`.
- `index.html`: no change expected (the `#app` overlay already allows pointer events on buttons).
- `tests/GameTest.elm`: tests for opening the menu, Scan appending and closing, Scan disabled at the limit, Submit, outside tap closing and acting, empty queue unaffected.
- `openspec/specs/turn-queue`: unchanged; `Scan` is already a queue action and the action limit still applies.
