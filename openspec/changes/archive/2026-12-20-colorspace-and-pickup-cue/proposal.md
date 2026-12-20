# Proposal

## Why

The sprite set now reads well, but the colour hierarchy is inverted: the amber fuel
canister and the cyan oxygen cluster are the brightest, most saturated objects on the
board, while the player's ship (near-white hull with a tiny red stripe) and the goal
station (pale blue-grey) fade into the background. Cyan is also shared by the O2
clusters and the UI chrome, so oxygen competes with everything.

Separately, a salvage pickup is ambiguous: the tile is marked collected the moment the
move resolves, so the ship tween lands on empty space and only a plain white "+2"
floats up. The player never sees what was picked up.

## What Changes

- **Ship**: recoloured to a red hull (`#ff9a8a` / `#e0504a` / `#9c2f33`, dark outline)
  with the former red stripe turned pale cream; canopy and amber thruster flame stay.
- **Station**: recoloured from cool blue-grey to yellow (`#ffe9a0` / `#e6c04a` /
  `#a9862c`, warm dark outline).
- **Fuel canister**: recoloured from amber to a darker green (`#7fc48f` / `#3f8f5a` /
  `#255c3c`, dark green outline); the HUD fuel gauge fill moves to the same green.
- **Oxygen**: unchanged (cyan sprite and gauge).
- **UI accents**: unchanged (cyan borders, hover arrows, menu border, scan ring).
- **Salvage pickup cue**: during the salvage phase the collected resource's sprite is
  drawn as a rising, fading ghost on the pickup tile, and the "+2" text is drawn in the
  resource's colour (green for fuel, cyan for oxygen), alongside the existing gauge
  flash.
- No change to game rules, resource amounts, tile kinds, station placement, docking,
  fog, HUD layout or queue.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `canvas-hud`: the Salvage tile sprites, Station sprite, Ship sprite, heading and
  thrusters and Execution feedback cues requirements change (new palettes, and the
  salvage cue shows the collected sprite and a resource-coloured "+2").

## Impact

- `src/port.js`: palette maps for ship, station, fuel, `hudColors.fuelFill`; the
  salvage branch of `drawCue` draws the matching sprite ghost and coloured "+2".
- `src/Main.elm`: `CueView` gains the salvage resource so the renderer knows which
  sprite and colour to use; `salvageDuration` lengthened slightly for legibility.
- `tests/GameTest.elm`: cover the salvage cue carrying its resource.
- No changes to `openspec/specs/` other than the `canvas-hud` delta.
