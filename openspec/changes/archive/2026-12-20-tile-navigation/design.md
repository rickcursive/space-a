# Design

## Context

See `proposal.md` for motivation and `specs/tile-navigation/spec.md` for the required behavior.

Relevant current state (`src/Main.elm`, `src/port.js`):

- The ship is drawn at the viewport centre tile; `tileViewAt` maps a viewport `(col, row)` to a world coord as `ship + (col - cols // 2, row - rows // 2)`.
- The view stays centred on `model.ship` while a queue is being built (`resolve` only runs on submit), so that mapping is stable between turns.
- The canvas is below the HUD overlay (`#app`, `pointer-events: none` except buttons) and currently receives no pointer events.
- `resolve` is pure and yields the position after the queued actions (station stop and `Scan` included), and `step` already implements blocked-by-debris movement. `step` consults the real terrain, so using it for previews would leak unseen debris; previews must simulate moves against known terrain only.

## Goals / Non-Goals

**Goals:**
- Pointer/touch tile targeting through the existing Elm `draw`/port.js split, keeping the queue as the single source of truth.
- Path search that reuses existing tile knowledge (`known`, `collected`, `tileAt`) and stays cheap (search depth is bounded by `maxActions`).

**Non-Goals:**
- No pathfinding beyond the remaining action slots; no queued `Scan` insertion.
- No changes to turn resolution, tick, fog or win/lose rules.
- No keyboard/gamepad input.

## Decisions

### State in `Model` and derived data
Add `interactive : Bool` and `hovered : Maybe Coord` (world coordinate) to `Model`. `hovered` is world-based so it survives viewport resizes; port events carry viewport `(col, row)` and are converted in `update` using the current `gridSize` and `model.ship`. Everything else (origin, reachable set, queue path, hover path) is derived in `drawView`, matching how the rest of the view works (no stored derived state).

### Origin and preview paths from the queue
The path origin is the ship position after simulating the queue with a preview-only step that stops only at known debris and at the station (`Scan` does not move). The committed queue path is the sequence of positions after each queued action, de-duplicated so `Scan` adds no marker. The hover path is the BFS path from origin to `hovered`; appended to the queue path it is the full preview. Because the preview never consults unseen terrain, fog does not reveal obstacles.

### Reachability and path selection via bounded BFS
BFS from origin over cardinal neighbours, depth ≤ `maxActions - length queue`. A tile is blocked when it is in `known` and resolves to `Debris` and is not in `collected`. Unseen tiles are passable. BFS naturally yields shortest paths, the reachable set (all visited cells), and parent links to reconstruct the path. The search space is at most a Manhattan ball of radius 4 (~41 cells), so no optimisation is needed. Tile/Move/Coord helpers already exist.

### Appending a destination
`SelectTile` looks up the hovered/path result: if the target is reachable, append the move actions along the path (each step mapped to `North`/`East`/`South`/`West`). Because reachability is computed against the remaining slots, the appended path never exceeds `maxActions`. Appended actions are ordinary queue entries, so `Undo`, the HUD button limit and the HUD queue text need no changes.

### Pointer events and the two-tap touch rule
`port.js` listens on the canvas:
- `pointermove` with `pointerType === "mouse"` → sends `tileHover { col, row }` (converted from `clientX/Y` via `getBoundingClientRect()` ÷ `scale` ÷ `tileSize`); `pointerleave` → sends `tileHover null`.
- `click` → sends `tileTap { col, row }`.

New incoming ports: `tileHover : (Maybe TilePos -> msg) -> Sub msg` and `tileTap : (TilePos -> msg) -> Sub msg`.

Elm handles taps without branching on device type: a tap on the ship's centre tile toggles `interactive` (clearing `hovered`); a tap on any other tile sets `hovered` to that tile if it differs, and commits the path if `hovered` already equals it. Mouse hover sets `hovered` before the click arrives, so mouse commits in one click; touch needs a second tap on the same tile. Hover on touch is not sent (only mouse `pointermove`).

`Submit` and reaching a non-`Playing` status clear `interactive` and `hovered`.

### Drawing overlays in `port.js`
Extend `DrawView` with `interactive : Bool` and viewport-space lists: `borders` (edge segments of the reachable area), `queuePath`, `hoverPath`, `target : Maybe { col, row }`. Elm computes them with the same `tileViewAt` mapping as tiles. Overlays are drawn only when `interactive` is true: the reachable area is shown as an outline of its outer edges (a tile edge is drawn only when the neighbour across it is neither reachable nor known debris, so blocked tiles don't sprout extra outline fragments); preview path cells are filled (dim for queued, brighter for the hovered segment), without an outline; a target ring marks the hovered cell (shown even when out of range). `port.js` only paints rectangles/rings over the existing tile loop; no coordinate logic moves into JS.

## Risks / Trade-offs

- [Click through the HUD overlay] → The HUD sits in the top-left corner with `pointer-events: none` on `#app`, so canvas events only fire on exposed canvas; no conflict expected.
- [Preview disagrees with resolution on unseen debris] → Unseen tiles are treated as passable by design; a bump reveals the debris and stops the ship as the existing rule already does.
- [Touch devices with mouse-like input] → Taps synthesize `click`; hover only on mouse `pointermove`, so behaviour stays per-device.
- [Coordinate drift after resize] → `hovered` is stored in world coordinates and re-projected with the current `gridSize` on redraw.

## Open Questions

None.
