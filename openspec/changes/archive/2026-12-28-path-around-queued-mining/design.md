# Design

## Context

See `proposal.md` - Why, and `specs/tile-navigation/spec.md` for requirements.
In `src/Main.elm` all navigation planning goes through `blocked : Model ->
Coord -> Bool` (used by `reachableCells`, `previewMove`/`queueOrigin`, and
indirectly by `pathActions`, `outlineCells` and `laserCommit`), which asks
`blocksMovement` on the current tile. Resolution (`moveWithEvents`) does not
use `blocked`: it checks `blocksMovement tile` directly.

## Goals / Non-Goals

**Goals:**
- A known mineable tile targeted by a `Laser` in the current queue stops
  blocking navigation for the rest of the turn.
- Resolution semantics stay untouched (the gamble still bumps if not exhausted).

**Non-Goals:**
- Predicting whether the queued laser will exhaust the tile.
- Changing what counts as known or revealing hidden tiles.

## Decisions

- **Exemption in `blocked` only**: `blocked model c` returns `False` when `c`
  is known-mineable and `model.queue` contains a `Laser` targeting `c`
  (precompute the set of queued laser targets, or a small `List.any` over
  `model.queue`). This automatically covers the reachable highlight, hover
  preview, commit paths, `queueOrigin` (so chained moves after the laser are
  previewed from the mined tile), the outline (`outlineCells`) and mining
  approach paths.
  - Alternative: a separate `pathBlocked` wrapper. Rejected: `blocked` is
    already navigation-only, so no need for two obstacle checks.
- **Resolution untouched**: `moveWithEvents` keeps checking `blocksMovement`,
  so a non-exhausting hit still bumps the ship.
- **Only queued `Laser` actions count**: `model.armed` (armed, not queued) and
  the `Laser` markers drawn from `previewStep` are not consulted; the exemption
  naturally expires when the queue is cleared on submit.

## Risks / Trade-offs

- [Preview shows a route through a tile the laser will not exhaust] → intended
  gamble; resolution bumps and the player can see the blocked-move outcome.
- [A queued `Laser` on a non-exhausted tile followed by a move makes
  `queueOrigin` sit past an obstacle] → harmless: the same path is what the
  player committed; if the laser exhausts the tile it is valid, otherwise the
  move bumps and the queue continues from the actual ship position at
  resolution.
