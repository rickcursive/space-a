# Proposal

## Why

The minimap and the full map mark the player's ship with a single 1 logical px square in the accent colour. Against the 1 px tile grid and the view-window outline that dot is easy to miss, and it says nothing about where the ship is pointed. The world view already draws the ship as a red pixel-art rocket that faces its heading, so the maps should show the player the same recognisable ship.

## What Changes

- The **minimap** and the **full map overlay** draw the ship marker as the player's pixel-art rocket sprite, rotated to the ship's current heading, instead of a flat accent square. The map-scaled rocket uses the ship's red hull palette and is centred on the ship's tile cell.
- When the camera is panned so the ship lies outside the minimap's 25x25-tile window, the minimap clamps the rocket marker to the panel edge on the side the ship lies (same row/column on the axis that is in range) instead of showing no ship at all. The full map always contains the ship, so its marker is never clamped.
- The maps stay a **pure view**: tile codes, fog honesty, layout, hit-testing, zoom/cell sizes and game state are unchanged, and no new state is saved.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `world-map`: the ship marker on the minimap and the full map is drawn as a heading-following rocket sprite; the minimap clamps the marker to the panel edge when the ship is outside the minimap window.
- `canvas-hud`: the minimap and map overlay drawing requirement names the ship marker as a rotated rocket sprite rather than an accent square.

## Impact

- `src/Main.elm`: `MinimapView` and `MapView` gain `shipHeading : String` (from `headingName model.heading`); `minimapView` clamps `shipCol`/`shipRow` to the 0..24 window so the marker sits on the edge when the ship is off the minimap window; no change to `Model`, saves or messages.
- `src/port.js`: a small map-scale rocket mask (plus its 90/180/270 rotations, reusing `rotatedSet`) in the ship palette; `drawMinimap` and `drawMapOverlay` draw it centred on the ship cell from `shipCol`/`shipRow`/`shipHeading` instead of `fillRect` with the accent colour.
- `tests/GameTest.elm`: tests for the heading and (clamped) ship cell on both map payloads, the marker still matching the ship tile, and the minimap payload being unchanged otherwise.
- `openspec/specs/world-map/spec.md` and `openspec/specs/canvas-hud/spec.md`: synced on archive.
