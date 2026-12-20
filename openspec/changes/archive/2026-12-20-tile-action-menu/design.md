# Design

## Context

See `proposal.md` for motivation and `specs/tile-navigation/spec.md` for the required behavior.

Relevant current state (`src/Main.elm`, `src/port.js`, `index.html`):

- `tapTile` has ordered branches: non-`Playing` → ignore; ship tile → toggle `interactive` (clear `hovered`); not interactive → ignore; `world == hovered` → commit `pathActions model world`; else set `hovered`.
- `pathActions` at the queue end returns `Just []` (the path is `[origin]`, dropped to `[]`), so tapping the queue-end tile currently appends nothing. It is a free gesture slot.
- `queueOrigin` is the ship position after simulating the queue; `reachableCells` starts its BFS from it.
- When the queue is empty, the queue-end tile is the ship tile, which the toggle branch handles first.
- The HUD (`view`) renders into `#app`, a fixed overlay with `pointer-events: none` and `pointer-events: auto` on buttons; the canvas sits below it, centered with `margin: 0 auto` at CSS size `view.width * pixelScale`.
- `port.js` sends `tileHover null` on canvas `pointerleave` and `tileTap` on canvas `click`.

## Goals / Non-Goals

**Goals:**
- Open a context menu at the queue-end tile without changing queue, ship, or world state.
- Reuse the existing queue actions and submit path; no new action types or resolution rules.
- Keep the menu positioned over the tile and usable on mouse and touch.

**Non-Goals:**
- No other tile-local actions beyond `Scan` and `Submit`.
- No canvas rendering changes for the menu.
- No changes to `turn-queue`, resolution, or fog.

## Decisions

### Model state and trigger
Add `menu : Maybe Coord` (world coordinate of the queue-end tile) to `Model`. In `tapTile`, committing a path (`pathActions` appending moves) sets `menu = Just (queueOrigin committed)` when the queue changed and the new origin differs from the ship tile (an all-`Scan` queue keeps the menu closed). The queue-end tile also opens the menu when tapped while the menu is closed: when `model.interactive`, `model.menu == Nothing`, `world == model.hovered`, `world == queueOrigin model`, and `model.queue /= []`, set `menu = Just world` and return without appending. Because the menu opens on commit, touch uses preview → commit → menu, while mouse uses hover → click-commit → menu.

`menu` is stored in world coordinates like `hovered`, so it survives viewport resizes.

### Menu actions
`Scan` appends via the existing `addAction Scan` (which already enforces `maxActions`); `Undo` removes the last queued action (same as `removeAction`) and, while the queue stays non-empty and its end differs from the ship tile, re-anchors the menu at the new `queueOrigin` (when the new queue end is the ship tile the menu closes, because that tile toggles interactive mode); `Submit` calls the existing `submit`. `Scan` and `Submit` clear `menu`. `submit` also clears `menu` alongside `interactive` and `hovered`, and toggling `interactive` off clears `menu`.

Choosing `Scan` leaves the queue end where it is, so tapping the endpoint again reopens the menu; no special handling needed.

### Outside tap dismissal
When the menu is open and the player taps a tile other than the queue-end tile, clear `menu` and process the tap through the normal branches in the same update, so no tap is wasted. Tapping the queue-end tile while the menu is open toggles the menu closed.

### HTML overlay, not canvas drawing
Render the menu in Elm's `view` as an absolutely positioned `div` inside the existing `#app` overlay, with `Html.Styled` buttons (`Scan`, `Undo`, `Submit`) using `onClick` messages. `port.js` measures `canvas.getBoundingClientRect()` and sends it through a new `canvasRect` port whenever the canvas size changes or the window resizes/scrolls; `menuPosition` adds the tile's offset (`worldToViewport * tileSize * pixelScale`) to the canvas's actual `left`/`top`, so the menu shares the canvas's real layout origin instead of a derived guess. Alternative considered: draw the menu in `port.js` on the canvas and add pixel hit-testing plus a new port message for clicks — rejected because it duplicates button semantics and styling and adds coordinate logic to JS.

Because moving the mouse from the canvas onto the menu button fires `pointerleave` on the canvas (sending `tileHover null`), the menu's lifetime MUST NOT depend on `hovered`: only the explicit close triggers above close it. `Scan` is rendered disabled when `List.length model.queue >= maxActions`.

### Menu placement
Place the menu box flush against the right edge of the tile, flipping to the left when it would cross the canvas's right edge, top-aligned with the tile and clamped vertically inside the canvas. Clamping keeps it visible on small viewports.

## Risks / Trade-offs

- [Mouse leaves canvas onto menu button] → `pointerleave` clears `hovered`; `menu` is independent state and stays open, and clicking the button still works because `#app button` has `pointer-events: auto`.
- [Menu button click also reaches the canvas] → `#app` has `pointer-events: none` except buttons, and the click target is the button; no canvas `click` fires. Verify during apply.
- [Endpoint equals ship tile when queue is non-empty] → `queueOrigin` can equal `model.ship` when the queue only contains `Scan`s; the ship-tile branch in `tapTile` runs first and toggles mode. This is acceptable; the menu can be opened by tapping the endpoint only when it differs from the ship tile. Note this in tasks to confirm the ordering is intentional.
- [Viewport width stale after resize] → `port.js` reports the canvas's actual `getBoundingClientRect()` through the `canvasRect` port on every draw and on window resize/scroll; `menuPosition` uses that rect and returns `Nothing` until it arrives.
- [Touch third tap] → The menu adds a tap for touch users; acceptable because the menu only opens on an otherwise-inert tap and `Scan`/`Submit` remain available in the HUD.

## Open Questions

None.
