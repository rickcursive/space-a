# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `src/Main.elm` is the whole game state machine and layout; `src/port.js` is the canvas renderer and pointer router. `drawView : Model -> DrawView` already splits the payload into `world : WorldView` (`tiles` string, camera fraction) and `frame : FrameView` (HUD, marks, screen, tutorial, debug, `animating`, ...).
- The world tile string is built in Elm (`tileCodeAt`, `tileString`, `src/Main.elm:4850-4895`): two chars per tile, row-major from the top-left visible tile; kind/visibility code `0` unseen, `1` empty, `2` debris, `3` fuel, `4` oxygen, `5` station, then a rock-variant or station-quadrant digit. Visibility comes from `model.known`; collected salvage becomes empty; the station footprint uses `stationVisualAnchor model` (the glide destination while a glide runs) and ignores fog-free panning because coordinates map through `cameraFloat`.
- Fog state is `model.known : Set (Int, Int)`; `collected`, `cleared`, `stationAnchor`, `corridorIndex` and `seed` determine tile kinds (`tileAtWithIndexAt`). Nothing on the map needs new game state.
- Input gating lives in `updateGame` (`playing = screen == ScreenPlaying && dialogue == Nothing`), and `tutorialAllows` filters messages during tutorial steps. `KeyAction String` receives `"1"`-`"4"` and `"submit"` from `port.js` `keydown` (`Digit1`-`Digit4`, `Space`).
- `port.js` routes pointer events off its last drawn payloads (`lastWorld`, `lastFrame`, `lastHud`, `lastScreen`, `lastScreenKind`): `pointermove` sends `tileHover`, `click` sends `shipTap` then dialogue, screen buttons, HUD buttons or `tileTap`. Since the recent middle-mouse pan change (`a546dc2`) `pointerdown` with `button === 1` starts a camera pan (disabled on title/help), `pointermove` sends `pan` moves while dragging, and `pointerup`/`pointercancel`/`lostpointercapture` end it.
- `drawView` runs on every draw including animation frames; the tile layer itself is cached in `port.js` by the tile string and camera fraction, while overlays, HUD, screens and debug/tutorial layers are drawn per frame. Title and help screens draw no world; station/result screens draw the frozen world dimmed under their panel; dialogue and tutorial replace or dim HUD parts.

## Goals / Non-Goals

**Goals:**
- One fog-honest tile-code rule shared by the world view, the minimap and the full map.
- Minimap and full map computed in Elm as view data (tile strings, logical-pixel rectangles, markers), with tests driving `update` and `drawView`.
- No new persisted or saved state; no change to the HUD bar layout or its hit-testing.
- Pointer and keyboard routing that composes with the existing dialogue, screen, HUD, tile and pan routing.
- Keep `port.js` drawing data-driven from the Elm payload so the layout and tile data stay testable in Elm and the drawing stays thin.

**Non-Goals:**
- Pan, zoom, drag or tile-selection inside the full map; recentring the camera from the map; a map fog-of-war of its own.
- A visited-trail overlay, a legendary/seed map, or marking unseen station/corridor tiles.
- Changing the HUD bar, the tile action menu, camera follow rules or the game rules.
- Touch gestures beyond taps on the minimap and close button.

## Decisions

### Shared fog-honest cell code

Extract a pure `cellCode : Model -> Coord -> String` from `tileCodeAt`: it returns the same two-character code (kind/visibility digit + variant/quadrant digit) for any world coordinate, using `model.known`, `model.collected`, `stationVisualAnchor model`, `model.cleared` and `model.corridorIndex`. `tileCodeAt` computes the world coordinate from `cameraFloat` and the column/row and delegates to `cellCode`. The minimap and the full map iterate their coordinates and call the same `cellCode`, so world, minimap and map agree by construction; a fog-honest station (drawn only on known footprint tiles, `stationVisualAnchor` during a glide) is the existing behavior, not special casing.

Alternative: a separate map renderer over tile generation (rejected: would duplicate the known/collected/station rules and drift from the world). Alternative: a stored map image (rejected: new saved state and invalidation).

### Map state is a transient overlay flag

Add `mapOpen : Bool` to `Model` (init `False`), reset in `startRun`, and force `False` whenever the screen leaves `ScreenPlaying` or a dialogue starts. It is not saved and not decoded. The map is not a `Screen`: the station/result screens already use the dimmed frozen world overlay pattern, and a `Screen` value would need persistence encoding, decode, snapshot/save hooks and transitions in `finishPhase`/`updateScreen` for a mode that is automatically closed.

Map opening is gated by `mapAllowed model = model.screen == ScreenPlaying && model.dialogue == Nothing && not (executing model)`. `tutorialAllows` always allows the map messages (like `HoverTile` and pan messages) so the map is read-only during tutorial; the tutorial step, queue and cues are untouched. While `mapOpen` is true, `updateGame` ignores every game message except map toggles/closes, so no action can arm, queue, submit, hover or tap behind the overlay.

### Minimap payload and layout

`MinimapView` on `FrameView` (computed in `drawView`, present whenever the world is drawn and not on title/help):

```
minimap = { x, y, w, h,       -- panel rect in logical px (border included)
            cols, rows,       -- 25 x 25 tiles
            cell,             -- 1 logical px
            tiles,            -- cellCode string, row-major, 2 chars per cell
            shipCol, shipRow, -- ship marker cell in 0..24
            viewCol, viewRow, viewCols, viewRows }  -- visible world rectangle
```

The window is 25x25 tiles centred on the camera tile (`round cameraFloat`), matching the world view's centre tile. The panel is `25 + 2` logical px square (1 px border) placed with a 2 logical px margin from the top and right edges of the world area (above the HUD bar), in the corner opposite the debug panel (top-right). `cell` is 1 logical px in both layouts; at the 2x narrow scale the panel is about 54 CSS px, a usable tap target. Markers are drawn by `port.js` from the cell coordinates: ship cell in the accent colour, view window as a 1 px outline clamped to the panel.

Alternative: draw at 16 px tiles reduced in the renderer (rejected: the renderer would derive coordinates and markers itself). Alternative: reserve a strip of the tile grid for the minimap (rejected: changes `gridSize` and every layout/hit-test).

### Full map payload and layout

`MapView` on `FrameView` when `mapOpen`:

```
map = { x, y, w, h,       -- panel rect including border/title/close button area
        cols, rows, cell, -- grid size and cell size 1..4 logical px
        originX, originY, -- world coordinate of the grid's top-left tile
        tiles,            -- cellCode string, row-major
        shipCol, shipRow, -- ship marker cell
        close : ButtonView }  -- CLOSE button rect in logical px
```

The map grid is the bounding box of `model.known` with a 1-tile padding, computed by folding the known set to min/max x/y. Cell size is the largest of `4, 3, 2, 1` for which `cols * cell <= worldW - 8` and `rows * cell <= worldH - 8` (world area minus a 4 logical px margin on each side); if even 1 px does not fit, the grid stays centred on the ship tile, `cell = 1`, and `originX/Y` is the world coordinate of the visible top-left cell so `cols * rows` matches what fits. The panel is drawn by `port.js` as a dim overlay over the world plus a `panelBg` box with border, a `MAP` title, the grid (unseen/unrendered cells blank), the ship marker, and the `CLOSE` button using the existing `drawButton`/`drawText` style. `port.js` draws the minimap after the world overlays/ship/cues and before `drawScreen`, so station/result dim panels sit on top of it; the map overlay is drawn after those and replaces the need to draw the minimap separately (the map panel covers it).

Drawing all details in `port.js` from the payload keeps the same geometry for drawing and hit-testing (the existing `hudLayout`/`screenLayout` pattern).

### Input routing

Elm messages: `MapAction String` (from a new incoming port `mapAction`, values `"open"` and `"close"`), plus `KeyAction "map"` (toggle) and `KeyAction "escape"` (close). Handlers:

- `KeyAction "map"`: toggle when allowed (open if closed, close if open); ignored on other screens.
- `KeyAction "escape"`: close if `mapOpen`; otherwise no-op.
- `MapAction "open"` (minimap tap): open only when `mapAllowed`.
- `MapAction "close"` (close button or outside tap while open): close.

`port.js` changes:

- `keydown`: `KeyM` sends `keyAction "map"`; `Escape` sends `keyAction "escape"`.
- `pointermove`: if `lastFrame.map` is present or the pointer is inside the minimap rect, send `tileHover null` and return before tile hover.
- `click`: after the existing `shipTap` and dialogue checks, if `lastFrame.map` is present, send `mapAction "close"` only when the click is inside `map.close` or outside the map panel, then return; else if the click is inside the minimap rect, send `mapAction "open"` and return; otherwise keep the existing screen/HUD/tile routing.
- middle-button pan: do not start a pan while `lastFrame.map` is present or when `pointerdown` lands inside the minimap rect; hover is already cleared by the existing pan start.

Because `port.js` keys off the last drawn payload, the routing works before/after any redraw and matches what the player sees.

### Rendering palette

Use existing `hudColors` and the world tile palette in `port.js` (`empty`, `debris`, fuel/oxygen/station tone colours) at 1 logical px per cell; unseen cells are the background colour, known empty cells a faint empty tone, debris the rock mid tone, fuel/oxygen and station their signature colours, the ship the accent, the panel `panelBg`/`accent` border as the debug panel.

## Risks / Trade-offs

- [Minimap computed on every draw frame during animations] -> 625 `cellCode` lookups per draw is small compared to the world tile string; if profiling shows cost, cache by the tuple `(seed, mapOpen, camera, known, collected, cleared, stationAnchor, viewport)` like the tile layer.
- [Full map bounding box over a large known set] -> fold over `known` once per draw while open; map cells only encode the bbox rows/cols, and the map is only open while idle (no execution), so there is no per-frame cost during play.
- [Minimap overlaps world tiles] -> it sits in the top-right corner; pointer routing excludes its rect from hover/tap and pan start so it never eats a reachable behind it.
- [M key typing during dialogues or screens] -> `updateGame` ignores non-map messages while the map is open and the screen/dialogue/executing checks keep `M` inert elsewhere; `Escape` is a no-op with the map closed.
- [Middle-mouse pan is available while worlds are drawn] -> explicitly disabled over the minimap and while the map overlay is open.
