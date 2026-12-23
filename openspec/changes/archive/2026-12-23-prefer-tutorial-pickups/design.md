# Design

## Context

See `proposal.md` - Why. Current state:

- `tutorialRoute` in `src/Main.elm` enumerates walkable routes of the remaining
  action budget from `queueOrigin` (`routesFrom`), excluding blocked tiles, the
  ship's tile and already queued tiles, and restricting to known tiles before
  the first Scan.
- Routes are compared by `rank`, currently: longest route, then end tile closest
  to `stationCoord`, then most pending ring pickups visited, then earliest
  pickup step, then lexicographic path order.
- The route is recomputed after every queued tile, so a route that swings right
  after one pickup cannot return over the left column because those tiles are
  already queued.
- Tests in `tests/GameTest.elm` assert the current ordering: the guided route
  test checks end-distance optimality and only requires a pickup on a
  same-distance tie, and the bottom-left fuel test uses seed 50 where both
  pickups cannot fit in one turn.

## Goals / Non-Goals

**Goals:**
- One-turn collection of both ring pickups whenever a route of the remaining
  budget can visit both.
- Keep the existing constraints: fill the budget, avoid blocked/queued tiles,
  stay inside the known cluster before the first Scan, deterministic choice.

**Non-Goals:**
- Changing `pathActions` / reachable-cell pathfinding used by player clicks.
- Changing cue, cockpit staging, Scan placement or action limit behavior.

## Decisions

### Put pending-pickup count ahead of station distance

In `rank`, compare `pickupsVisited` before `stationDistance`. The order becomes:
longest route, most pending ring pickups visited, end tile closest to the
station, earliest pickup step, then path order.

Rationale: making progress on pickups is the tutorial's goal; station distance
is only a tie-breaker for routes that make the same pickup progress. With the
old order, a route visiting one pickup and ending 16 tiles from the station beat
a route visiting both and ending 18 tiles away, forcing an extra turn.

Alternative considered: keep station distance first but require routes to visit
all reachable pickups when any do. That is equivalent to the chosen order for
the relevant layouts but adds a second rule; a single reordered comparison is
simpler and keeps the deterministic ranking.

Alternative considered: allow routes to step on queued tiles. Rejected: the
route is executed as queued moves after the ship has already moved; stepping on
a queued tile would mean revisiting it, which the tutorial prohibits and the
ship may already have collected salvage from.

### Keep station distance as the tie-breaker

Routes that visit the same number of pickups still prefer ending closer to the
station, so the tutorial still moves the ship toward the station overall
(seeds that already visit the maximum pickups keep their current route).

## Risks / Trade-offs

- [Routes can end slightly farther from the station] -> Only when they visit
  more pending pickups; with no pending pickups the station distance decides.
  Acceptable for a tutorial turn.
- [Existing test assumptions change] -> Update the guided-route test to expect
  pickup count before station distance and add a regression test for pickups at
  top-left and bottom-left; seeds that already collect the maximum pickups
  (including seed 50's bottom-left fuel test) keep their behavior.
- [Tutorial timing changes] -> Collecting both pickups earlier may make the Scan
  step available sooner (`pickupsQueued`), but existing whole-tutorial tests
  assert completion without revisits for several seeds.

## Open Questions

None.
