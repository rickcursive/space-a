# Design

## Context

See proposal.md — Why. The canvas presentation is split between Elm rules and
`src/port.js` drawing: `drawView` in `src/Main.elm` builds the `WorldView`
(tile string, camera fraction) and `FrameView` (HUD, minimap, map, ship at
`shipX`/`shipY`, overlays) from `Model`; `src/port.js` draws it using the
`drawMask` sprite helper and the `drawArrow` 7x7 arrow masks already used for
path previews.

World coordinates map to the logical canvas via
`worldToViewport model c` → `{ col = c.x - round cx + cols // 2 }` (same for
rows), where `(cx, cy)` is `cameraFloat model` and `(cols, rows)` is
`gridSize model.viewport`. The drawn grid corners are therefore
`camX - cols/2 .. camX + cols/2` horizontally and `camY - rows/2 .. camY +
rows/2` vertically (fractional camera positions shift tiles by the
`camFracX`/`camFracY` sub-tile offset). Fog knowledge is `model.known : Set
(Int, Int)` and the station is drawn at `stationVisualAnchor model` (the
destination while a glide is animating, `model.stationAnchor` otherwise).

The world area is the canvas region above the HUD bar: `0..world.width` x
`0..rows * tileSize` logical px. Title and help screens draw no world and
`frame.minimap` is `Nothing` there; the full map overlay is `frame.map` when
`model.mapOpen && mapAllowed model`.

## Goals / Non-Goals

**Goals:**
- One small pure Elm function computes the arrow (shown?, side, logical
  `x`/`y`) so it is testable in `tests/GameTest.elm` without a browser.
- `port.js` only draws the arrow sprite; it does not decide when or where.
- No new model state, port, or save field.

**Non-Goals:**
- Pointer interaction with the arrow, tap-to-pan, or hover effects.
- Changing the minimap or map (they already show the station when known).
- Blinking, pulsing, or animating the arrow.

## Decisions

**Compute the arrow in Elm and send a `stationArrow : Maybe StationArrow`
payload in the frame view.** The payload is `{ side : String, x : Int, y : Int
}` with `side` one of `"left" | "right" | "top" | "bottom"` and `x`/`y` the
logical-pixel top-left of the 7x7 arrow mask (drawn with `drawArrow`, which
adds its 4 px padding). Alternatives: compute it in `port.js` (rejected — the
grid/camera/fog maths and station visibility rules all live in Elm and are
already covered by tests); reuse the `marks` list (rejected — marks are drawn
in tile cells and carry scan/ping/laser semantics).

**Visibility rule: known footprint, off the grid.** The arrow is shown when
`world` is drawn (not title/help), `frame.map` is not open, at least one of
the four `stationCellsAt anchor` tiles is in `model.known`, and none of the
four maps inside the shown grid (`0 <= col < cols` and `0 <= row < rows` via
`worldToViewport`). Note `worldToViewport` rounds the camera, matching the
tile string and camera-relative ship position; the arrow shares that rounding
so it agrees with the drawn tiles. During a glide the anchor is
`stationVisualAnchor model`, matching what the tile string draws.

**Re-evaluated every frame, not cached.** The helper runs inside `drawView`
from the current `cameraFloat`, `gridSize`, `stationVisualAnchor` and
`model.known` on every `draw` (pan, glide step, resize and ship move all
re-run `drawView`), so the arrow disappears on the same frame any footprint
tile enters the grid, including partial entry. The check is the complement of
the visibility rule, so the arrow can never be drawn while a station tile is
drawn.

**Side and placement.** Take the anchor tile centre in logical px:
`centreX = (anchor.x - round camX + cols // 2 + 0.5) * tileSize` (same for
`centreY`; `+ 0.5` is the centre of the anchor tile, the 2x2 footprint's
top-left quadrant). Compare the centre's offset from the world-area centre
along each axis; the larger absolute offset picks the side (ties pick the
horizontal side, matching `pingSide`'s `ax >= ay` rule). The arrow's 7x7 mask
is placed on that edge: for `left`/`right`, `x` is `1` or `worldW - 8`, and
`y` is the anchor centre's logical y minus half the mask, clamped to the
world area above the HUD bar; for `top`/`bottom`, `y` is `1` or
`worldH - 8` and `x` is the clamped anchor centre x. A 1 px inset keeps the
arrow off the canvas edge. This produces the "nearest edge, closest position"
behaviour from the spec and needs no per-tile direction geometry.

**Drawing in `port.js`.** After the pickup log and before the minimap/HUD
block, map the payload `side` (`"left" | "right" | "top" | "bottom"`) to the
`drawArrow` mask key (`"W" | "E" | "N" | "S"`) and call `drawArrow` with
`hudColors.tutorial` — the existing warm yellow `#ffd27a` already used for
tutorial cues — so the arrow is part of the world layer, under the HUD bar
and under the map overlay dimming. `drawArrow` paints the 7x7 mask at `x + 4`,
`y + 4` (its tile-centring padding for path arrows), so the call subtracts 4
from both so the visible mask box starts exactly at the payload's clamped
`x`/`y`. No new colour constant is needed; a dedicated
`stationArrow: "#ffd27a"` entry would duplicate `hudColors.tutorial`.
Trade-off: the arrow shares the tutorial cue colour; acceptable because the
tutorial overlay is separate and the arrow's fixed edge position and pointer
shape keep it distinct.

**Rounded camera.** `worldToViewport`/`cellCode` round the camera, while the
ship sprite is drawn at fractional `shipScreenX/Y`. Using the rounded camera
for the arrow keeps the side/visibility test aligned with the tiles that are
actually drawn (the sub-tile `camFrac` offset is at most one tile and cannot
flip visibility except at the exact boundary). Rejected: fractional camera,
because it would disagree with the tile grid at boundaries and make the
"no footprint tile inside the shown grid" scenario flaky.

## Risks / Trade-offs

- [Arrow overlaps a HUD control or the pickup log on narrow windows] → the
  arrow is clamped inside the world area above the HUD bar; it may visually
  sit on top of the pickup log panel, but both are display-only and the log
  is transient, so this is acceptable. The HUD bar itself is never covered.
- [Station is known only through a partial footprint (e.g. a scan revealed
  one tile)] → "at least one footprint tile known" shows the arrow, which is
  correct: the player has seen the station and can fly toward it.
- [Station glides under fog to an unknown footprint] → the arrow disappears
  once the footprint is no longer known; that matches the fog-honest map.
- [Arrow lingers on the frame the station enters view] → the payload is
  recomputed from the same camera/grid the tiles are drawn with, so the arrow
  is absent on the first frame that draws any footprint tile; a test asserts
  the hidden-at-edge and shown-just-off-edge cases on both sides of the
  boundary.
- [Arrow direction disagrees with the tile grid at a rounding boundary] →
  both use the same rounded camera, so they agree.
- [Existing test "minimap payload ..." compares whole frame payloads] → add
  the arrow field to expected payloads only where tests construct whole
  views; most tests select specific fields, so impact is small.
