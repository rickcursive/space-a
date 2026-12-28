# Proposal

## Why

The mining laser's reach is measured as a Manhattan diamond, so a laser upgrade also lets the ship mine diagonally: a level-1 laser can fire at `(1,1)` from `(0,0)`, and a tile on a diagonal from the ship is reachable in the same way as a cardinal one. Diagonal shots should not be possible: the laser may only reach along the ship's row and column.

## What Changes

- **Change the laser range shape from a Manhattan diamond to a cross**: a mineable tile is within laser range of the ship only when it shares the ship's row or column (`dx == 0` or `dy == 0`) and `|dx| + |dy| <= range` (so `|dx| <= range` or `|dy| <= range` on the row/column). Diagonal tiles — any offset with both `dx /= 0` and `dy /= 0`, including exact diagonals like `(1,1)` and off-diagonals like `(2,1)` — are never in range at any laser level.
- **Commit rule** keeps its shape ("some tile within range of the target is reachable within the remaining budget"): the candidate firing tiles around a target, the last-slot shortcut around the queue end, the reachable outline, the clickable mineable ring and the armed-laser hover mark all use the cross-shaped range instead of the diamond.
- **Execution rule** keeps its shape: a queued `Laser` fires only when the targeted tile is a mineable tile within the current cross-shaped range of the ship; an out-of-range `Laser` (for example after a bumped move, or a diagonal target) does not fire at all, consuming the slot without a cue, cycle or yield.
- No change to laser levels (0-4), prices (5/15/40/100), yields, cycles, cue animation, tutorial script, or the station row.

## Capabilities

### New Capabilities
<!-- none -->

### Modified Capabilities
- `mining`: the laser range requirement switches from a Manhattan diamond to a cross (row or column only), and the diagonal scenario covers diagonal tiles at any level.
- `ship-upgrades`: the laser upgrade requirement describes the range as a cross of radius `level + 1` instead of a diamond.
- `ability-bar`: the armed-laser commit requirement and its `N - 1` laser shortcut scenario describe laser range as the cross.
- `tile-navigation`: the reachable outline, clickable mineable ring and direct mineable-tile click requirements describe laser range as the cross.

## Impact

- `src/Main.elm`: `withinLaserRange` (row-or-column test), `laserReachOffsets` (cross offsets instead of diamond), which `laserCommit` and `lastSlotLaserTarget` both use; `outlineCells` and the hover mark follow through `laserCommit`.
- `tests/GameTest.elm`: the range-shape test (`the range is a Manhattan diamond`), the level-1 level-0 companion tests using diagonal tiles, and the level-1 commit/outline/hover/last-slot tests that rely on diagonal reach.
- Specs: `mining`, `ship-upgrades`, `ability-bar`, `tile-navigation`.
