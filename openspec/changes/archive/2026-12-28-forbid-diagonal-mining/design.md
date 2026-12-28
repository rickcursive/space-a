# Design

## Context

See proposal.md - Why. Current state that shapes the approach:

- `withinLaserRange` (src/Main.elm:1483) tests `abs dx + abs dy <= laserRange model`, a Manhattan diamond.
- `laserReachOffsets` (src/Main.elm:1490) enumerates every offset in the diamond, nearest first, and is used by both `laserCommit` (candidate firing tiles around the target, src/Main.5549) and `lastSlotLaserTarget` (mineable tiles around `queueOrigin`, src/Main.6384).
- `laserWithEvents` (src/Main.elm:3981) uses `withinLaserRange model target model.ship` as its only range check and emits no event when out of range.
- `outlineCells` (src/Main.elm:6963) and the armed-laser hover mark (src/Main.elm:7266) already delegate to `laserCommit`, so they follow any change to the reach set automatically.

## Goals / Non-Goals

**Goals:**
- One cross-shaped range definition shared by execution, commit, last-slot shortcut, outline and hover mark.
- Diagonal tiles are never in range at any laser level, in both `laserReachOffsets` and `withinLaserRange`.

**Non-Goals:**
- No change to laser levels (0-4), prices (5/15/40/100), yields, cycles, or the out-of-range "no fire" behaviour.
- No change to the reachable outline's ring construction (still cardinal neighbours of reachable tiles).
- No rendering change in `src/port.js`; it consumes the same marks from the Elm view.

## Decisions

**Cross predicate.** `withinLaserRange model a b` becomes `(a.x == b.x || a.y == b.y) && abs (a.x - b.x) + abs (a.y - b.y) <= laserRange model`. Sharing a row or column plus the Manhattan distance bound is exactly the cross of radius `1 + laser level`: the ship's tile is distance 0, the four adjacent tiles distance 1, and so on. Alternative considered: filtering exact diagonal offsets (`abs dx == abs dy`) - rejected, it would still allow off-diagonal shots like `(2,1)`.

**Cross offset list.** `laserReachOffsets radius` keeps generating the diamond and filters it to the cross: `|> List.filter (\d -> (d.x == 0 || d.y == 0) && abs d.x + abs d.y <= radius)`, still sorted by distance. Both callers (`laserCommit`, `lastSlotLaserTarget`) pick up the new shape with no logic change; the nearest-first order and the existing shortest-path / budget-fit rules stay. Alternative considered: generate offsets from `cardinalDeltas` scaled by 1..radius - rejected, it would change the deterministic tie order for no gain.

**No new range function.** `laserRange` keeps returning `1 + model.upgrades.laser`; only the shape of the reach changes.

**Tests.** The existing diagonal fixtures that assumed in-range shots become cross-case tests:
- `the range is a Manhattan diamond` (tests/GameTest.elm:8536) checks the cross: at level 1 `(2,0)` is in range, `(1,1)`, `(2,1)` and `(3,0)` are not, and at level 2 `(3,0)` is in range while `(2,1)` is not.
- `a level-1 laser fires from two tiles away` (:8571) moves the ship to a tile two steps along the ring debris's column, plus a diagonal case that does not fire.
- `a level-1 laser commits from two tiles away with no move` (:3679) and `an armed laser hover mark only shows for a committable target` (:8581) use the same column fixture instead of the diagonal ship position; a companion commit test covers a diagonal target with no reachable cross firing tile, both armed and unarmed.
- `a level-1 laser keeps a mineable tile in range inside the outline` (:3533) uses a ship position two tiles along the column from the ring debris; the diagonal `(1,1)` from `(0,0)` is now cut out.
- `Laser queues immediately from range with a level-1 laser` (:9243) uses a queue end on the ring debris's column at distance 2, with level 0 arming and level 1 queueing.

## Risks / Trade-offs

- [Diagonal targets that previously committed now get a path to a cardinal firing tile instead] -> intended: `laserCommit` still finds the nearest reachable cross firing tile and fits the remaining slots, so a diagonal click falls back to walking to an adjacent tile.
- [A tile at distance 2 along the row with a blocked tile between it and the only reachable tile is still cut out of the outline] -> pre-existing behaviour of `outlineCells`'s cardinal ring, unchanged by this change.
- [Tutorial script] -> every scripted shot is from an adjacent tile, so the tutorial is unaffected; verified by the tutorial tests.
