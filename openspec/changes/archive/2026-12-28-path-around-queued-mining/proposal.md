# Proposal

## Why

A queued `Laser` on a mineable tile is expected to exhaust it and open the tile
for movement, but path-finding still treats it as a solid obstacle for the rest
of the turn. The player cannot plan a route "through" a tile they just queued a
mine on, so chaining a mining laser with a move past the tile is impossible.

## What Changes

- Path-finding (reachable highlight, hover preview, destination commit, outline
  and mine-approach paths) treats a known mineable tile as passable for the
  rest of the current turn when the action queue already holds a `Laser`
  targeting that tile.
- Only queued `Laser` actions count as an active mining marker: an armed Laser
  (hover preview) or a marker from an earlier turn does not, and the exemption
  ends with the turn.
- The gamble stays a gamble in resolution: queued moves still follow the
  existing blocked-move rule, so a move through a tile the laser did not
  exhaust bumps the ship as before.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `tile-navigation`: path selection, reachability and the reachable outline
  treat a known mineable tile with a queued `Laser` on it as passable for the
  current turn instead of an obstacle.

## Impact

- `src/Main.elm`: `blocked` (or a path-finding-only obstacle check used by
  `reachableCells` / `previewMove` / `pathActions` and `outlineCells`) consults
  the queued `Laser` targets.
- `tests/GameTest.elm`: path-finding tests for a queued `Laser` opening a tile,
  the non-exhausting gamble still bumping at resolution, and the armed Laser
  not opening any tile.
- Main specs synced on archive: `tile-navigation`.
