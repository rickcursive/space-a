# Proposal

## Why

The blue reachable-range outline breaks around obstacles: edges facing a known
rock are skipped, so the contour opens up at every rock and never encloses the
shadow tiles behind it. At the same time, known mineable tiles (mineable debris
and ice) are obstacles that the player wants to reach, but today they are cut
out of the range and must be mined by arming Laser first.

## What Changes

- The reachable outline becomes the boundary of the reachable tiles plus every
  known blocked tile connected to them, so the line runs smoothly along the
  outer face of an obstacle cluster and cuts out the tiles behind it that the
  ship cannot reach.
- Known mineable tiles that can be mined right now stay inside the outline
  instead of being cut out: those with an adjacent reachable tile whose path
  plus the `Laser` action fits in the remaining action slots.
- Clicking or tapping a known mineable tile directly (no ability armed) queues
  the shortest path to a tile adjacent to it followed by `Laser` targeting that
  tile, when it fits in the remaining action slots. This is the same behaviour
  arming Laser already provides.

## Capabilities

### New Capabilities

### Modified Capabilities
- `tile-navigation`: reachable outline shape around known obstacles, mineable
  tiles kept in the reachable highlight, and direct click on a mineable tile to
  queue path plus `Laser`.

## Impact

- `src/Main.elm`: `bordersForCells` / `reachableBorders` outline computation,
  `tapTile` handling for a known mineable tile, and the highlight cell set used
  for the outline.
- `src/port.js`: no rendering change (still 1px grid-aligned outline edges).
- `tests/GameTest.elm`: the `outline skips edges next to known debris` test
  inverts; new tests for obstacle clusters, mineable tiles in range and direct
  mine clicks.
