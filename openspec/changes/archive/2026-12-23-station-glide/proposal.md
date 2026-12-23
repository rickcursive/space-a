# Proposal

## Why

The station is a fixed landmark at `(16, 0)` for every seed and every run, so once the player learns the corridor the station is always in the same place and the extraction loop has no spatial surprise. Making the station glide away on the first undock turns it into a moving home base the player has to re-find, and reuses the ship's own navigation rules so the station moves through the world the same way the player does.

## What Changes

- On the first `UNDOCK` of a run, the station picks a destination tile 32 tiles away and glides there along a cardinal path computed with the player's pathfinding rules (bounded BFS, cardinal moves, unseen tiles passable, only known obstacles block).
- Obstacle clusters smaller than 3 tiles do not block the station's path; larger known clusters route it around.
- The destination is chosen deterministically from the world seed and the turn counter at undock; it lies on the depth-32 BFS frontier (or the deepest reachable layer when the frontier is empty).
- The station glides tile by tile on the frame clock as a purely visual animation while input is frozen; it does not tick the world, consume fuel or oxygen, or reveal any tiles under the fog. Its new footprint is not added to `known` and stays hidden until the player explores there.
- The old 2x2 footprint becomes empty space on departure.
- The station anchor becomes run state (`Model` and saved runs) instead of a fixed constant; the initial anchor stays `(16, 0)` for world generation (corridor, scheduled salvage, tutorial ranking).
- Only the first undock moves the station; later docks and undocks leave it where it is.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `station-hub`: undock can move the station: first undock per run glides the station to a seed+turn-chosen destination 32 tiles away, with the station pathfinding rule (fog-limited, obstacle clusters under 3 tiles ignored), no resource or tick cost, input frozen during the glide, and later undocks leaving it in place.
- `world-grid`: station placement is dynamic after the first undock (the footprint follows the live anchor, old footprint tiles become empty, new footprint tiles mask terrain and are not pre-marked known).
- `fog-of-war`: gliding the station reveals no tiles and does not mark the new footprint visited.
- `state-persistence`: saved runs persist the station anchor and cleared footprint so a restored run keeps the station where it glided to; the save version is bumped.

## Impact

- `src/Main.elm`: station anchor moves from the `stationCoord` constant into `Model` (`stationAnchor`, `cleared`), `onStation`/`stationCells`/`tileAtWithIndex`/`tileCodeAt`/docking checks read the live anchor, new glide execution phase, cluster-aware blocked predicate, destination hash, `SavedRun` fields and `saveVersion` bump, `restoreRun` handling.
- `src/port.js`: no renderer changes expected (station quadrant codes already come from `tileCodeAt`).
- `tests/GameTest.elm`: tests for destination determinism, 32-tile BFS frontier, small-cluster passability, glide animation without fog reveal or resource cost, old footprint cleared, later undocks static, and save/restore of the moved station.
- `openspec/specs/{station-hub,world-grid,fog-of-war,state-persistence}/spec.md`: synced on archive.
