# Design

## Context

See proposal.md - Why.

Today every visible tile is a flat `fillRect` in `src/port.js` using a fixed `palette` (empty `#1b2233`, debris `#5a6478`, fuel, oxygen, station). Interactive overlays (`src/port.js:499-535`) are also flat fills: `queuePath` and `hoverPath` are lists of viewport positions sent by `drawView` (`src/Main.elm:1698-1708`), drawn as translucent grey/blue squares, plus a 1px `#7fd8ff` outline for `borders` and a 2px stroke for `target`.

`queuePositions` (`src/Main.elm:951-973`) de-dupes stationary steps (so `Scan` adds no marker); `hoveredPath` (`src/Main.elm:1612-1627`) drops the origin. Neither carries direction. Tiles are 16 logical px, drawn at 2x or 3x scale.

## Goals / Non-Goals

**Goals:**
- Debris reads as a rock obstacle, not as a highlight, and varies across adjacent tiles.
- Path previews read as directional arrows, with committed vs hovered clearly distinguished, over a faint tint.

**Non-Goals:**
- An icon language for fuel/oxygen/station (follow-up).
- Numbered path steps; changes to pathfinding, reachability, or turn rules.

## Decisions

### Debris: jagged rock cluster, 2-3 variants by coordinate hash
Draw the rock inside the existing 16x16 tile in `port.js`, not by adding new data. Use a deterministic hash of the tile's world coordinate (`col`/`row` or world `x`/`y`) to pick one of 2-3 pre-defined pixel rock masks. Each variant has a dark tile base, a notched silhouette that does not fill the whole square, a top-left highlight, a bottom-right shadow, and a 1px dark outline.

- Alternative: keep the flat grey square and draw a rock glyph inside. Rejected: the square silhouette stays, which is exactly what makes debris look like a highlight.
- Alternative: change tile kinds or add new tile data. Rejected: purely presentational, so it belongs in `port.js`.

`TileView` currently sends viewport `col`/`row` only (`src/Main.elm:114-119`). Hashing viewport coordinates would make rocks change appearance as the camera pans, so `tileViewAt` (`src/Main.elm:1401-1421`) SHALL compute a `variant : Int` from the tile's world coordinate `c` and include it in `TileView`; `port.js` indexes the rock masks with it. That keeps rock art stable while panning and keeps the hash out of the renderer.

### Path arrows: direction per step in `DrawView`
Extend the path data sent to the renderer from a bare position to an arrow step: `{ col, row, dir }` (dir one of `N`/`E`/`S`/`W`), or equivalently a small `ArrowView` record. Elm computes `dir` from consecutive coordinates: for `queuePositions`, the direction from each step's previous position (starting from the ship); for `hoveredPath`, the direction from the previous path position (the queue end or the ship) to the current step.

- Alternative: compute direction in `port.js` from the list of positions. Rejected: the seam between the queue end and the first hover step is easier and less error-prone to express once in Elm, and keeps `port.js` a pure renderer.

Keep the existing faint tile tint under the arrows, per the chosen option. Make the tint faint enough that it never reads as a tile kind, and draw arrows in a colour not used by any tile kind (e.g. the existing `#7fd8ff` / `#f4f8ff` overlay family).

- Committed arrows: bright/solid.
- Hover arrows: dimmer (lower alpha or outline style).

### Tests
Update the existing `DrawView` path tests in `tests/GameTest.elm:568-617` for the new arrow-step shape, keeping the assertions on path length and membership. No rule logic changes.

### Interactive auto-submit on full queue
When a path commit in `tapTile` or `MenuScan` in `update` makes the queue reach `maxActions`, call `beginExecution` instead of opening/keeping the menu. Auto-submit lives in those two interactive-mode branches only, so HUD `AddAction` (which calls `addAction` without the check) still lets the player fill the queue and press Submit. The existing `beginExecution` already clears `queue`, `interactive`, `hovered`, and `menu` and starts the execution phases.

## Risks / Trade-offs

- [Rock art at 16px is easy to make muddy] -> Keep the silhouette notched and use only 3 tones + outline; verify visually in the dev server at both 2x and 3x scale.
- [Faint tint plus arrow may still look busy] -> Keep the tint very low alpha; the arrow carries the meaning.
- [Direction hash/derivation off-by-one at the queue/hover seam] -> Compute direction in Elm with explicit origin handling and cover the seam in a test.
- [Tile view lacks world coordinates] -> `tileViewAt` adds a `variant` computed from the world coordinate so the rock does not change as the camera pans.
