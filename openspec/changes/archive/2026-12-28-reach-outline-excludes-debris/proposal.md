# Proposal

## Why

The reachable-range outline around the ship currently floods into every known blocked tile connected to the reachable region, so a whole debris cluster is pulled inside the border even when it lies far outside the ship's move range. The border should enclose only what the player can act on within the remaining action slots — the reachable tiles plus in-range mineable tiles — and leave everything else outside.

## What Changes

- The reachable outline SHALL enclose the reachable tiles together with every known tile the player can trigger an action on right now, i.e. a known mineable tile that can be mined with the remaining slots (an adjacent tile reachable within the remaining slots minus one for `Laser`). It SHALL NOT expand into any known blocked tile that takes no action (debris rocks), even when connected to each other or to the reachable tiles.
- Debris clusters SHALL be cut out of the outline: the outline edge runs along the side of the reachable (or in-range mineable) tile facing the obstacle, and no outline is drawn on the obstacle's far face or between the obstacle and tiles behind it.
- The mineable-tile rule is unchanged: a known mineable tile in range stays inside the outline; one out of range is cut out like any other obstacle.

## Capabilities

### New Capabilities

### Modified Capabilities

- `tile-navigation`: the "Reachable outline closes around obstacles" requirement changes so the outline no longer joins connected known blocked clusters; only reachable tiles and in-range mineable tiles are inside the outline region.

## Impact

- `src/Main.elm`: `outlineCells` (no longer floods over blocked neighbours; outline region = reachable tiles plus clickable known mineable tiles).
- `tests/GameTest.elm`: outline tests for known debris and a debris cluster are rewritten to assert the obstacle is cut out; the mineable in-range/out-of-range outline tests stay.
- `src/port.js`: unchanged (it already draws only the emitted edges).
