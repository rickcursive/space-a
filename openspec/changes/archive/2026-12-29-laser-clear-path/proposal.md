# Proposal

## Why

The mining laser's range now grows with the laser upgrade (up to range 5). At
long range the laser can fire through a blocking object (debris, ice, a placed
freighter part, or the station) sitting between the ship and the targeted
mineable tile: the cross-shaped range check only looks at row/column alignment
and distance, and never checks the intervening tiles. A mining path at any
distance must be clear of any object.

## What Changes

- A `Laser` shot is only valid when every tile strictly between the ship and
  the targeted mineable tile on the same row or column is free of blocking
  objects. A tile blocks the laser when it blocks movement (non-mineable
  debris, ice, mineable debris, a freighter part) or is the station. Empty
  space and unknown tiles do not block.
- The same clear-path rule governs every place that decides whether a mineable
  tile can be targeted: arming Laser and hovering/clicking a tile, the
  reachable outline and hover preview, the last-slot Laser shortcut, and the
  execution of a queued `Laser` action.
- Out-of-range rules stay as they are; a shot whose path is blocked behaves
  like an out-of-range shot: not committable while targeting and, if queued
  and then blocked at execution time, fires nothing (no cue, no cycle
  consumed, no yield, no fuel; the action slot is still consumed).
- A blocked mineable tile further down a row/column can still be mined from a
  firing tile that has a clear path to it (the nearest reachable tile on its
  side of the obstruction), since targeting already picks the firing tile.
- Fogged (unseen) tiles strictly between the ship and the target do not block
  targeting. When the `Laser` action executes, the beam reveals the fog it
  crosses: every unseen tile between the ship and the first object the beam
  meets becomes visited (even when the shot is cancelled).
- The beam stops at the first blocking object on its path: if that object is a
  mineable tile (including one that was unseen), the laser mines that nearer
  tile instead of the clicked target; if it is a non-mineable blocker
  (non-mineable debris, freighter part or the station), the shot is cancelled:
  no cue, no cycle consumed, no yield, no fuel, slot still consumed.
- No change to yields, cycles, range values, upgrades, or any drawing code.

## Capabilities

### New Capabilities

(none)

### Modified Capabilities

- `mining`: the laser targeting requirement, the out-of-range/no-fire
  requirement, and the last-slot Laser shortcut now require a clear path
  between the firing tile and the mineable target; a new requirement defines
  the beam revealing fog and stopping at the first object it meets.
- `fog-of-war`: a `Laser` action now reveals the unseen tiles its beam crosses.
- `tile-navigation`: the mineable-tile click, outline and preview requirements
  use the clear-shot condition.

## Impact

- `src/Main.elm`: a line-of-sight check between the ship (or queue-end tile)
  and a mineable target, used by `withinLaserRange`/targeting checks,
  `laserCommit`, `lastSlotLaserTarget`, and `laserWithEvents`; `laserWithEvents`
  walks the shot path, adds the crossed tiles to `known`, and picks the first
  object it meets (mineable hit or cancel).
- `tests/GameTest.elm`: tests for blocked shots (targeting, execution, hover
  outline, last-slot shortcut), clear multi-tile shots, fog reveal along the
  beam, a fogged mineable hit instead of the clicked target, and a fogged
  non-mineable blocker cancelling the shot.
- No changes to `src/port.js` or other capabilities.
