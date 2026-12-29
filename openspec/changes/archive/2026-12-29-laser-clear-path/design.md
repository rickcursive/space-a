# Design

## Context

See proposal.md - Why. The laser's range and firing geometry live in
`src/Main.elm`:

- `withinLaserRange model a b` checks same row/column and distance only.
- `laserReachOffsets (laserRange model)` lists offsets around a target, used
  by `laserCommit` (whose `candidates` are reachable tiles from `parents`) and
  `lastSlotLaserTarget` (around the queue-end `origin`).
- `laserWithEvents` executes a queued `Laser`: fires when
  `withinLaserRange model target model.ship && isMineableTile tile`.
- `blocked model c` (for movement/pathfinding) treats `blocksMovement tile`
  as blocking; `blocksMovement` covers `Debris`, `MineableDebris`, `Ice` and
  `FreighterPart _` but not `Station`.
- Visibility is `model.known` (a `Set (Int, Int)`); unseen tiles are fog.

## Goals / Non-Goals

**Goals:**
- One clear-path predicate used by every laser targeting and firing decision
  so commit, outline, hover preview, last-slot shortcut and execution agree.
- The fired beam reveals the fog it crosses and stops at the first object it
  meets (mining a mineable one, cancelling on a non-mineable one).

**Non-Goals:**
- Changing laser range, yields, cycles, or marker drawing.
- Making unknown tiles block targeting (they do not); only actual objects do.
- Changing the `blocked` pathfinding rule.

## Decisions

- **Shot walk helper `laserBeam : Model -> Coord -> Coord -> List Coord`**:
  given ship `from` and target `to` on the same row/column, return the tiles
  strictly between them, nearest first. Unaligned returns `[]`; range is still
  checked separately by `withinLaserRange`.
- **Clear-path predicate `laserPathClear model from to`**: every tile in
  `laserBeam model from to` that is known is neither `blocksMovement` nor
  `Station`; unseen tiles do not block targeting (tiles are looked up with
  `tileInModelAt`).
- **Combined test `canLaserShot model from target`** =
  `withinLaserRange model from target && laserPathClear model from target`.
- **`laserCommit`**: keep candidate enumeration over
  `laserReachOffsets (laserRange model)` and reachable cells, filter by
  `laserPathClear model c target`. Nearest-reachable-first ordering prefers
  the closest clear firing tile; a tile behind an obstruction is mined from a
  clear tile on its far side when reachable. If no reachable firing tile has a
  clear path (e.g. only fogged unknown tiles lie between), the tile is not
  committable by a click; it can still be hit with an explicitly armed/queued
  `Laser` at execution time via the beam's first-object rule.
- **`lastSlotLaserTarget`**: require `laserPathClear model origin c` in
  `mineableAt`.
- **Execution** (`laserWithEvents`): if `withinLaserRange model target model.ship`
  and `isMineableTile (tileInModelAt model target)`:
  - walk `laserBeam model model.ship target`; add each crossed coordinate to
    `known` (fog reveal), stopping at the first tile with `blocksMovement`.
  - if that first blocker exists and is mineable (`isMineableTile`), the hit
    resolves on the blocker instead of `target` (its `hitIndex` = `hitsOn`.
  - if the first blocker exists and is not mineable (or is `Station`), cancel:
    return `(modelWithReveal, [])` — no cue, no cycle, slot already consumed.
  - if no blocker, resolve the hit on `target`.
- Out-of-range or non-mineable target keeps the current early return.
- Hover preview, reachable outline and click commit already route through
  `laserCommit`/`laserWithEvents`, so no separate changes there.
- Fog reveal only mutates `model.known`; no rendering change is required.

## Risks / Trade-offs

- A shot queued from a clear tile can become blocked if the ship is pushed or
  the between tiles change before execution -> consistent with out-of-range:
  the shot silently does not fire (but still reveals crossed fog).
- Unknown (unrevealed) tiles do not block targeting, matching the fog model;
  a revealed blocker does. A fogged mineable in the beam takes the hit rather
  than the clicked target, so aiming past fog can mine the nearer tile.
- The reveal is clipped to the first blocker, so a cancelled shot doesn't
  reveal everything up to the target.
