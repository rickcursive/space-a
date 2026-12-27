# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `MinimapView` and `MapView` in `src/Main.elm` already carry `shipCol` / `shipRow` (the ship tile relative to the grid origin). `drawView` builds them from `model.ship`, `minimapView` centres the 25x25 window on the rounded camera tile and `mapView` derives `originX` / `originY` from the known bounding box or, when clipped, from the ship.
- `FrameView` already has `shipHeading : String` (`headingName model.heading`, one of `"N"`, `"E"`, `"S"`, `"W"`), used by the world view.
- `src/port.js` owns the 16x16 `shipMaskN` rocket, its `shipColors` palette and `rotatedSet` (rotates a mask 90/180/270) which precomputes `shipMasks`. `drawMinimap` and `drawMapOverlay` are pure view code: they draw the panel, the tile grid through `drawMinimapTile`, the view-window outline and the ship marker as a `ctx.fillRect` of `hudColors.accent` at `shipCol`/`shipRow`.
- The minimap window has fixed `cols = rows = 25` and `cell = 1`; the full map has `cell` in 1..4 logical px and always contains the ship tile (origin from the known bbox, made to include the ship).
- The world view draws the ship at `floor(shipX)` in the 16x16 tile with `drawMask(shipMasks[heading], shipColors, x, y)`; the ship is a heading-facing red rocket.

## Goals / Non-Goals

**Goals:**
- The ship on the minimap and the full map reads as the same red pixel-art rocket as the world view, facing its heading.
- The minimap keeps the ship visible (pinned to its edge) while the camera is panned away.
- The change stays a pure view: no new `Model` field, message, port or saved state; tile codes, fog honesty, layout, hit-testing and cell sizes are untouched.

**Non-Goals:**
- Changing the ship's world-view sprite, heading rules or thruster flame.
- A different rocket art style for the maps; a scale/zoom or pan inside the full map; showing the ship's tile tint or heading arrow instead of a sprite.
- Animating the map ship during a move tween (the map uses the discrete ship tile, as today).

## Decisions

### Heading comes from the existing `shipHeading`

Add `shipHeading : String` to `MinimapView` and `MapView`, filled in `minimapView` / `mapView` from `headingName model.heading` (the same value `FrameView.shipHeading` already carries). The renderer needs no model access: like every other marker, the direction is part of the payload and testable in Elm.

Alternative: the renderer reads `frame.shipHeading` directly (rejected: the map payloads are self-contained and already carry `shipCol` / `shipRow`; keeping the heading next to them keeps `drawMinimap`/`drawMapOverlay` driven by their own payload and lets tests check it).

### Clamp the minimap ship cell in Elm

`minimapView` clamps `shipCol` and `shipRow` into `0 .. minimapCells - 1` after subtracting the window origin. Each axis clamps independently: an axis still inside the window keeps its value (the ship's real row/column), an axis outside pins to 0 or 24 on the side the ship lies. When the ship is inside the window the clamp is a no-op, so the existing "ship marker on its tile" behaviour is unchanged. The full map never clamps because its origin always includes the ship.

The clamped cell is exactly the cell the marker is drawn in, so the testable payload matches what the player sees and the minimap tap/hover rect is unaffected (the panel is still the same 25x25 square; hit-testing uses the panel rect, not the ship cell).

Alternative: clamp in `port.js` from the raw ship position (rejected: would duplicate window math in the renderer and leave the edge case untestable in Elm). Alternative: draw a separate off-edge arrow instead of moving the rocket (rejected: a clipped rocket at the edge doubles as the off-window cue; an extra marker type adds drawing code and a second visual language).

### Map-scale rocket sprite in `src/port.js`

Add a small pixel-art rocket mask at map scale (a handful of pixels, nose up, same red hull tones / dark outline / cyan canopy as `shipMaskN`) in `shipColors`, plus its rotations via `rotatedSet`. Both `drawMinimap` and `drawMapOverlay` draw it centred on the ship cell from `shipCol`, `shipRow` and `shipHeading`, replacing the accent `fillRect`.

The minimap cell is 1 logical px, so the minimap uses a compact 7x7 mask that stays centred on the 1 px cell (an odd-sized mask is symmetric around the cell centre; the existing 16x16 world mask at 1 px scale would be a 4-5 px blob off-centre). The **mask shape** was reworked after review: a single-pixel nose, light hull row, cyan canopy, mid hull, flared fins and a notched tail, so it reads as a rocket rather than a tube. The full map's cell is 1..4 px, so the same mask is drawn at a fixed size centred on the cell rather than stretched to the cell, which keeps it a recognisable rocket and avoids masking a whole tile at `cell = 4`.

Alternative: reuse the 16x16 `shipMasks` at 1:1 (rejected: 16 px wide on a 25 px minimap is half the panel and not centred on a 1 px cell; downscaling a 16x16 mask to 5x5 at runtime is more code than a hand-authored small mask). Alternative: highlight the ship cell with a border (rejected by product choice: the user wants the rocket sprite with heading). Alternative: draw at `cell` size scaled (rejected: a 4x4 px marker on a 4 px cell is a flat square again).

## Risks / Trade-offs

- [Small mask at 1 px is hard to read on high-DPI screens] -> keep the mask a high-contrast red with the dark outline from `shipColors` and the 1 px accent-coloured cell behind it stays visible around it; the minimap panel scales with the canvas pixel scale like the rest of the canvas.
- [Clamped rocket looks like a clipped ship at the edge] -> that is the intended off-window cue; the edge cell is the panel border cell so the marker sits clearly against the border.
- [Full map `cell = 4` makes a fixed-size rocket look small next to a 4 px tile] -> acceptable: the rocket's red/dark outline contrasts with every tile fill, and growing the mask with `cell` would flatten it into a square at large cells.
