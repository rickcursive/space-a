# Proposal

## Why

The station is the last revealed tile still drawn as a flat pale square (`#c8d4e8`),
in a world whose debris, salvage and ship are now pixel-art sprites. Its flat fill is
the same pale neutral family as the ship hull, so the goal tile blends into the docked
rocket and reads like an overlay highlight rather than a place.

## What Changes

- Draw the station as a 16x16 pixel-art wheel/ring station sprite (octagonal ring,
  central hub, four spokes, cool blue-grey tones on the dark tile base, 1px dark
  outline) instead of a flat fill.
- Single fixed mask, no coordinate variants (there is one station tile).
- No change to game rules, station placement, docking win condition, reachability,
  fog, resources, HUD layout or queue. `empty` stays the only flat-filled tile.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: adds a requirement for the station sprite; the existing
  "Tile kinds are visually distinct" requirement is unchanged (the station is already
  recognizable, this makes it a sprite rather than a flat fill).

## Impact

- `src/port.js`: new `stationMask`, `stationColors` and `drawStation(x, y)`; the tile
  loop routes `kind === "station"` to it; `palette.station` is removed (the flat
  fallback then serves only `empty`).
- No `src/Main.elm` or `tests/GameTest.elm` changes: `TileView` already carries
  `kind = "station"` and the station is a single fixed tile.
- No changes to `openspec/specs/` other than the `canvas-hud` delta.
