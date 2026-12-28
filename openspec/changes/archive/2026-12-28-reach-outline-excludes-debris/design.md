# Design

## Context

See `proposal.md` — Why.

Relevant current code in `src/Main.elm`:

- `reachableCells` builds a bounded BFS (`Parents`) from the queue end, skipping known blocked tiles (`blocked model` = known && `blocksMovement`); `blocksMovement` is true for `Debris`, `MineableDebris` and `Ice`.
- `reachableBorders` maps `outlineCells model parents` through `bordersForCells`, which emits a side for every cell whose orthogonal neighbour is not in the outline cell set.
- `outlineCells` currently starts from the reachable BFS keys, then flood-fills over `blocked model` tiles from every blocked neighbour of the reachable set (`joins`), so any connected known blocked cluster is pulled into the outline cell set. The only exception in `joins` is a known mineable tile not in `clickable`, which stops the flood.
- `clickable` is the set of ring tiles that are known mineable and for which `laserCommit model c parents` returns a fitting action list (path to an adjacent reachable tile plus one `Laser` within the remaining slots).
- `drawView` builds `frame.borders` from `reachableBorders` only while `interactiveNow`; `src/port.js` paints those edge segments as 1px cyan `fillRect`s.

## Goals / Non-Goals

**Goals:**
- The outline region contains only tiles the player can act on with the remaining slots: reachable tiles and in-range mineable tiles.
- Known non-actionable blocked tiles (debris rocks) are always outside the outline, with the edge drawn on the neighbouring action tile's side.

**Non-Goals:**
- No change to movement reachability (`reachableCells`), pathfinding, tap/commit rules, or the mineable click rule.
- No change to `src/port.js` or the outline colour/style.
- No new tile kinds or action types.

## Decisions

### Outline region = reachable tiles ∪ clickable mineable tiles

Replace the flood-fill in `outlineCells` with a union of the reachable BFS keys and the existing `clickable` set (known mineable ring tiles with a fitting `laserCommit`). Drop the `joins`, `seeds` and `flood` helpers. `bordersForCells` needs no change: it already emits an edge whenever the neighbour is outside the cell set, which is exactly the edge on the reachable side facing an obstacle, without the cluster's outer face.

_Why this matches the rule:_ "everything in reach where an action can be triggered on stays inside, everything else outside." Reachable tiles are where the ship can move; clickable mineable tiles are the only blocked tiles an action (`Laser`) can be triggered on. Debris rocks have no triggerable action, so they are cut out.

_Alternative rejected:_ keep the flood but stop it at debris (`joins` false for mineable tiles). That would still let the outline run around the outer face of a cluster through its mineable tiles and is equivalent to the union only when no mineable tile is part of a cluster; the union is simpler and states the rule directly.

### In-range mineable tiles stay inside

The existing `clickable` computation is preserved unchanged, so the "Reachable mineable tiles stay inside the outline" requirement keeps holding: a mineable tile that can be mined right now stays inside; one out of range is cut out like any other obstacle (it is not in `clickable`, and `bordersForCells` draws the edge on the adjacent reachable tile's side).

### Enclosed tiles draw no inner contour (hole fill)

`reachableBorders` wraps the region in `fillHoles`: flood the complement of the region from the bounding box edge, then add every box cell the exterior flood did not reach to the boundary set before calling `bordersForCells`. The outline is then the outer face of the region (plus any inner holes that touch the region only through non-orthogonal corners); an enclosed rock or unreachable pocket inside the surface gets no outline edges of its own. Coordinates are integer tuples `( x, y )` in this helper, unkeyed inside the box flood and re-keyed naturally because `key` is the identity for integer pairs.

## Risks / Trade-offs

- The flood-fill was the only reason the outline closed around obstacle clusters; tests that assert the old cluster face behaviour (`outline closes around known debris`, `outline runs along a whole connected rock cluster ...`) now contradict the new rule and must be rewritten to assert the obstacle is outside the contour (edge on the reachable tile's side only).
- A debris cluster that contains an in-range mineable tile can still have the mineable tile inside the contour while its rock neighbours are outside; this is the intended "actionable only" rule.
