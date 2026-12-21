# Proposal

## Why

Tile generation rolls each tile independently, so a seed can leave the station
unreachable (boxed in by debris, or the start itself boxed in) or leave a route
whose length cannot be crossed within the fuel/oxygen budget. That makes runs
unwinnable through no fault of the player, and moving the station further from
the start makes an unwinnable corridor much more likely. This change moves the
station to 16 tiles east of the start and guarantees a winnable corridor to it.

## What Changes

- Guarantee for every seed that a simple cardinal path of non-blocking tiles
  (the "station corridor") connects the ship's start tile to the station tile.
- Generate the corridor as a bounded seeded DFS walk inside a box around the
  start and station, with backtracking and a straight fallback, so the route
  meanders and is harder to spot.
- Place fuel and oxygen salvage along the corridor on a schedule derived from
  the game's resource constants, so that following the corridor at full pace
  reaches the station before either resource runs out, regardless of distance.
- Route the blocking-tile check through a single `blocksMovement : Tile -> Bool`
  predicate used by tile generation, movement, and pathfinding, so future
  blocking tile kinds are covered automatically.
- Move the station from 3 tiles east of the start to 16 tiles east of the start,
  and update tests that assumed the old station coordinate.

## Capabilities

### New Capabilities

### Modified Capabilities

- `world-grid`: new requirement that every seed generates a corridor of
  non-blocking tiles from start to station, with scheduled salvage pickups
  along it; station placement fixed at 16 tiles east of the start.

## Impact

- `src/Main.elm`: `tileAt`, new corridor construction and membership helpers,
  new `blocksMovement` predicate used by `moveWithEvents` and `blocked`.
- `tests/GameTest.elm`: update tests that assume the station at (3,0) (win
  run, station-stop execution test, coordinate-based navigation tests); add
  connectivity tests across many seeds, corridor salvage schedule tests, and a
  full-pace win simulation over a range of corridor lengths.
