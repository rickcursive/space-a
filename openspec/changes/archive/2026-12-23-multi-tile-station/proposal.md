# Proposal

## Why

Every tile in Spacea is a 16x16 pixel-art sprite, which caps the scale of landmarks: the space station is the game's only unique destination but is drawn as a single 16x16 wheel, leaving most of the tile empty and reading as just another tile. Making the station a 2x2 sprite gives the landmark the visual weight it deserves and establishes the pattern for any future multi-tile sprite.

## What Changes

- The station becomes a 2x2 footprint of four ordinary tiles: `(16,0)`, `(17,0)`, `(16,1)` and `(17,1)`, with `stationCoord` (16 tiles east of start) remaining the top-left anchor.
- All four tiles resolve to `Station`, and landing on any of them triggers docking: the queue stops, the tick runs once, oxygen refills and the station screen opens. This includes moving between station tiles while undocked.
- Docking checks move from `== stationCoord` to a single station-footprint predicate; undocking works from whichever station tile the ship is on.
- The guaranteed corridor may enter the station footprint only at its anchor tile and never places salvage on any station tile.
- All four station tiles are visited (known) at run start so the full sprite is visible from the first frame.
- **BREAKING** (renderer payload): station tiles in the world tile string encode a quadrant (`0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right) in their second character instead of the unused rock variant digit, so the canvas renderer draws one 32x32 station sprite clipped per tile.
- The station is drawn as one 32x32 pixel-art wheel/ring sprite (existing yellow tones) with the 1px tile gap only around the outer silhouette and no internal seam between quadrants.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `world-grid`: station placement describes a 2x2 footprint anchored at the fixed offset; tile kinds include all four station tiles; the corridor guarantee enters the footprint only at the anchor and no scheduled salvage lands on any station tile.
- `station-hub`: docking triggers on any station tile (including from another station tile), docking checks and undock use the footprint, and the station screen opens whenever the ship rests on any station tile.
- `fog-of-war`: all four station tiles are visited at run start, alongside the starting ring.
- `canvas-hud`: the station sprite is a 32x32 sprite drawn across four 16x16 tiles via station quadrant codes, with the docked-ship readability scenarios updated for the larger sprite.

## Impact

- `src/Main.elm`: `stationCells`/`onStation` helpers, `tileAtWithIndex`, `walkCandidates`, `arrivedAtStation`/`resolve`/`startNextPhase`/`evaluate`/`submit`/`finishPhase`, `init` known set, `tileCodeAt` quadrant encoding, `restoreRun` known-set normalisation.
- `src/port.js`: 32x32 `stationMask`, `drawStation(x, y, quadrant)` drawing the clipped quadrant over each station tile.
- `tests/GameTest.elm`: station footprint, docking triggers from each tile and between station tiles, corridor avoidance, quadrant encoding, fog and restore normalisation.
- `openspec/specs/{world-grid,station-hub,fog-of-war,canvas-hud}/spec.md`: synced on archive.
- Independent of the in-flight `pure-elm-webgl-render` change: lands on the current Canvas renderer; the WebGL atlas generator later harvests the same 32x32 mask.
