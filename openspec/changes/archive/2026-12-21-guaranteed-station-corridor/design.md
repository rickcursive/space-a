# Design

## Context

See `proposal.md` - Why. Relevant current code (`src/Main.elm`):

- `tileAt` (`src/Main.elm:254-266`) hashes `(seed, x, y)` and maps the result to
  `Empty`, `Debris`, `Salvage Fuel`, `Salvage Oxygen`, with forced overrides for
  `stationCoord` and `startCoord`. There is no concept of a guaranteed route.
- Blocking is `Debris` only, checked inline in `moveWithEvents`
  (`src/Main.elm:864`) and in `blocked` (`src/Main.elm:1491`).
- Constants: `maxActions = 4` (A), `startFuel = startOxygen = 8` (R0),
  `salvageAmount = 2` (s); one world tick per turn (`fuel -1`, `oxygen -1`),
  docking wins even if a resource reaches 0 on the docking tick
  (`poc-scenario` spec).
- `tileAt` is called for every visible tile on every `drawView`
  (`tileViewAt`, `src/Main.elm:2099`), so it must stay cheap.

## Goals / Non-Goals

**Goals:**
- Prove connectivity start -> station for every seed and every station offset.
- Prove a full-pace corridor crossing wins for every corridor length.
- Make future blocking tile kinds automatically covered by both guarantees.

**Non-Goals:**
- Guaranteeing the player finds the corridor without exploring, or guaranteeing
  a win when the player wanders off the corridor.
- Changing resources or turn rules beyond what the corridor guarantee needs.

**Station distance.**
`stationOffset` becomes `{ x = 16, y = 0 }` in this change, so the station is 16
tiles east of the start. The corridor is a bounded walk, so its length varies per
seed (18-60 moves for seeds 0..199, average 36; many are above the no-salvage
threshold of 29 for today's constants, so scheduled salvage does appear on
longer walks). The guarantee is proved below for any station distance and offset,
not just the current 16-tile offset; a far-station test (`corridorBetween`
with a synthetic start/station pair) also exercises it.

## Decisions

**Corridor = bounded seeded DFS walk with backtracking.**
`corridor(seed)` runs a depth-first walk from `startCoord` toward
`stationCoord` inside a box that spans start and station plus a margin of
`max 2 ((|dx| + |dy|) // 2)` tiles. At each node it orders the unvisited
cardinal neighbours by Manhattan distance to the station; half the time
(seed hash) it visits them in that order, otherwise it rotates the list by a
seeded index, so the route meanders. It backtracks when a branch dead-ends or
when the path reaches the length cap `3*(|dx|+|dy|)+12`, and each attempt is
capped at `walkNodeBudget = 600` node visits. Up to `walkRetries = 4` attempts
run with a derived seed (`seed + attempt * 7919`); if all fail it falls back
to the straight L from start to station. The result is always a simple cardinal
path ending at `stationCoord`. `Model` caches `corridorPath` at `init`, and
`tileAt` skips the walk for tiles outside the box, so per-tile cost stays low.
Measured over seeds 0..199 at the 16-tile offset: 0 straight-line corridors
(previously 44/200), average length 36, range 18-60. Alternative: a polyline
of L-legs through waypoints — rejected as too easy to spot (it hugged the
straight line); a greedy non-backtracking walk — rejected because it fell back
to the straight L on ~22% of seeds and still hugged the direct line. Note: the
seeded world outside the corridor is ~85% open, so the corridor is a guaranteed
safe route but not the only route (a direct line can still be walked).

**Station move updates coordinate-dependent tests.**
`stationOffset` (`src/Main.elm:224`) changes from `{ x = 3, y = 0 }` to
`{ x = 16, y = 0 }`. Tests that construct ship positions or queues relative to
the old station tile — `winRun` in `gameFlowTests`, `station stops the queue
mid-execution`, and coordinate-based navigation/station tests — must use
`stationCoord`-relative coordinates or a queue that reaches the station at its
new position. The `world-grid` station-placement requirement is updated to the
16-tile offset.

**`blocksMovement : Tile -> Bool` predicate.**
Single source of truth for "this tile stops the ship" (today `Debris` only),
used by the corridor carve in `tileAt`, by `moveWithEvents`, and by `blocked`.
Any future blocking kind added to the predicate is excluded from the corridor
and respected by movement/pathfinding without further changes.

**Carve rule: only blocking kinds are overridden.**
On corridor tiles, a seeded `Debris` (or future blocking kind) becomes `Empty`;
a seeded salvage or empty stays. This preserves seeded variety and lets the
player top up on the way. Scheduled pickups (below) are then forced as
`Salvage Fuel` / `Salvage Oxygen` on their corridor positions.

**Salvage schedule along the corridor.**
Let `A = maxActions`, `R0 = startFuel = startOxygen`, `s = salvageAmount`, and
`corridorLength = L` (station tile excluded from pickup positions). The turn at
which the `k`-th refill is needed is `b_k = R0 + k*s` (`k = 0,1,2,...`):

- `A >= 2`: fuel at `A*(b_k - 1) + 1`, oxygen at `A*(b_k - 1) + 2`.
- `A = 1`: oxygen at `b_k - 1`, fuel at `b_k` (staggered by one turn, oxygen
  first so it is collected before the first tick can zero it).

A pickup is placed only while its position is `> 0` and `< L`; a position equal
to the station tile is dropped (docking wins on that tick anyway). With today's
constants this gives fuel at 29, 37, 45, ... and oxygen at 30, 38, 46, ...; for
`L <= 29` no pickups are placed. The schedule is a pure function of the
constants and `L`, so it scales automatically when a later change edits
`maxActions`, `startFuel`, `startOxygen`, or `salvageAmount`. Degenerate case:
`A = 1` with `R0 = 1` cannot be saved for `L >= 2` (both resources hit zero on
the first tick and a tile carries only one resource kind); with `A >= 2` or
`R0 >= 2` the schedule above always works.

**Proof that the corridor always exists, for any start/station pair.**
Let `s = startCoord`, `t = stationCoord`, `dx = |t.x - s.x|`, `dy = |t.y - s.y|`,
`D = dx + dy` (the Manhattan distance).

1. *Box*: `inCorridorBox` is the rectangle `[min(s.x,t.x)-m, max(s.x,t.x)+m] x
   [min(s.y,t.y)-m, max(s.y,t.y)+m]` with `m = max 2 (D // 2)`. It contains `s`
   and `t`, and its dimensions are `dx + 2m` by `dy + 2m`.
2. *Simple path inside the box*: the box is a rectangle of grid cells with `s`
   and `t` inside; a rectangle is connected, so a simple path from `s` to `t`
   exists. `walkCandidates` only ever offers unvisited cardinal neighbours
   inside the box (`inCorridorBox`), so any path the DFS finds stays in the box
   and never repeats a cell.
3. *Length cap*: the walk stops at depth `maxWalkSteps = 3D + 12`. The box has
   `dx + 2m <= 2D + 2` columns and `dy + 2m <= 2D + 2` rows (since `dx,dy <= D`
   and `2m <= D`), so it contains at most `(2D+2)^2` cells; the straight-L
   fallback has length `D <= 3D + 12`. The DFS finds a path of length `<= 3D+12`
   whenever one exists in the box (the box's shortest path has length `D`).
4. *Retries and fallback*: up to `walkRetries + 1 = 5` attempts run with derived
   seeds. If every attempt hits the node budget (`walkNodeBudget = 600`) or the
   depth cap, `corridorBetween` returns `straightCorridorBetween`, the straight
   L from `s` to `t`, which is a simple cardinal path of length `D` inside the
   box. Therefore `corridorBetween s t seed` always returns a simple cardinal
   path from `s` to `t` — **the corridor always exists**.
5. *Non-blocking tiles*: `tileAtWith` sends every corridor tile through
   `corridorTile`; when no scheduled pickup is placed there, a seeded tile that
   `blocksMovement` is replaced by `Empty`. So every corridor tile is
   non-blocking, regardless of the seed or the station position.
6. *Reachability*: the ship only ever occupies non-blocking tiles, and
   `blocksMovement` is the single blocking predicate used by `moveWithEvents`
   and `blocked`. Walking the corridor (cardinal moves, all non-blocking) from
   `s` reaches `t`; hence the station is reachable from the start for every seed
   and every station position.

**Why the schedule is provably sufficient.**
For any turn `t < T = ceil(L/A)` the ship at full pace has reached position
`A*t < L`, so every pickup with `b_k <= t` lies at a position `<= A*t < L` and
is placed and collected. After the tick of turn `t`:

- `t < R0`: resource = `R0 - t >= 1`.
- `t >= R0`, writing `t = R0 + k*s + r` with `0 <= r < s`:
  resource = `R0 - t + s*(k+1) = s - r >= 1`.

Resources therefore never reach 0 before the docking turn `T`, and docking wins
regardless of the tick. `A = 1` is the same argument with the two resources
staggered one turn apart.

## Risks / Trade-offs

- [Corridor membership must stay cheap per `tileAt` call] -> the walk is
  computed once at `init` into `Model.corridorPath`, and `tileAt` skips it for
  tiles outside the corridor box; the walk is bounded by `maxWalkSteps` and
  `walkNodeBudget` per attempt, with at most `walkRetries + 1` attempts.
- [Scheduled salvage can overwrite seeded salvage on a corridor tile] ->
  intended; the guarantee takes precedence on the corridor.
- [Player can still lose by leaving the corridor or dawdling] -> the guarantee
  is "a winning route exists"; the corridor is discoverable through normal
  exploration (fog, scan).
- [Future mid-run blocking tiles or ship teleportation would break the
  invariant] -> both must go through `blocksMovement` / preserve connectivity;
  covered by the spec requirement, checked by tests.
- [Constant changes break the schedule] -> the schedule is derived from the
  constants; tests simulate the corridor at full pace and will fail if a change
  breaks the guarantee.
