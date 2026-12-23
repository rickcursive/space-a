# world-grid Specification

## Purpose

Defines Spacea's infinite, coordinate-addressed tile grid and the seeded, deterministic generation of tile content.

## Requirements

### Requirement: Unique tile coordinates
Every tile in the world SHALL be identified by an integer pair `(x, y)` that is unique across the world, and the grid SHALL be unbounded in all four directions.

#### Scenario: Coordinates identify a tile
- **WHEN** the game refers to tile `(x, y)`
- **THEN** exactly one tile exists at that coordinate for any integer `x` and `y`

#### Scenario: Grid extends indefinitely
- **WHEN** the ship moves to tiles far from the origin in any direction
- **THEN** those tiles exist and have coordinates consistent with the grid

### Requirement: Seeded world generation
Tile content SHALL be derived from the world seed and the tile coordinates only, so that two worlds created with the same seed generate identical content at every coordinate.

#### Scenario: Same seed produces the same world
- **WHEN** two worlds are created with the same seed
- **THEN** any given coordinate `(x, y)` has the same tile kind in both worlds

#### Scenario: Different seeds may produce different worlds
- **WHEN** two worlds are created with different seeds
- **THEN** tile kinds at some coordinates differ between the worlds

### Requirement: Tile kinds
Each tile SHALL resolve to exactly one kind: empty space, debris, salvage (fuel or oxygen), or the station.

#### Scenario: Tile resolves to a kind
- **WHEN** a tile is generated for a coordinate
- **THEN** its kind is one of empty, debris, salvage, or station

### Requirement: Station placement
The station SHALL be generated at a fixed offset of 16 tiles east of the ship's starting position and SHALL be the same coordinate for every seed.

#### Scenario: Station beside the start
- **WHEN** a world is generated
- **THEN** the station exists 16 tiles east of the ship's starting tile and is the same coordinate for every seed

### Requirement: Guaranteed corridor from start to station
For every seed, the generated world SHALL contain a simple cardinal path of
non-blocking tiles (the station corridor) connecting the ship's starting tile
to the station tile. No blocking tile kind, present or future, SHALL be
generated on the corridor. The guarantee SHALL hold for any station distance
and offset, and the corridor SHALL be derived from the seed and the start and
station coordinates only.

#### Scenario: Every seed connects start to station
- **WHEN** a world is generated for any seed
- **THEN** a cardinal path of non-blocking tiles exists from the starting tile
  to the station tile

#### Scenario: Station is never surrounded
- **WHEN** a world is generated for any seed
- **THEN** at least one neighbour of the station tile is non-blocking and
  connected to the starting tile

#### Scenario: Start is never boxed in
- **WHEN** a world is generated for any seed
- **THEN** the starting tile can reach the station tile without crossing a
  blocking tile

#### Scenario: Guarantee scales with distance
- **WHEN** the station is placed far from the starting tile
- **THEN** a non-blocking corridor still connects start and station, and
  non-corridor tiles keep their seeded tile kinds

### Requirement: Corridor salvage reaches the station at full pace
Fuel and oxygen salvage SHALL be placed along the corridor so that a ship
following the corridor at the full action limit per turn reaches the station
before either resource reaches zero, for any corridor length and starting fuel
and oxygen amounts, given that each move consumes 1 fuel and each turn consumes
1 oxygen. Salvage outside the corridor SHALL keep its seeded placement.

#### Scenario: Short corridor needs no scheduled salvage
- **WHEN** the corridor length is short enough to cross with the starting
  fuel and oxygen at the full action limit per turn
- **THEN** no scheduled salvage is forced onto the corridor

#### Scenario: Long corridor is refilled on the way
- **WHEN** the corridor is longer than the starting fuel and oxygen can cover
- **THEN** fuel and oxygen salvage are placed on corridor tiles before each
  resource would reach zero, and following the corridor at full pace collects
  them in time

#### Scenario: Full-pace corridor crossing reaches the station
- **WHEN** a ship moves along the corridor at the full action limit per turn
- **THEN** it reaches the station before fuel or oxygen reaches zero and docks
  with the station screen shown

#### Scenario: Station tile is never a salvage pickup
- **WHEN** a scheduled salvage position coincides with the station tile
- **THEN** no salvage is placed there and the corridor crossing still reaches
  the station

### Requirement: Starting ring is cleared and stocked
The eight tiles adjacent to the ship's starting tile SHALL contain no debris and no seeded salvage. Exactly two distinct ring tiles SHALL hold salvage: one fuel canister and one oxygen pickup. Their ring positions SHALL be chosen deterministically from the world seed, so the same seed places them identically and different seeds may place them differently. No corridor salvage SHALL be scheduled on a ring tile.

#### Scenario: Ring holds exactly one canister and one oxygen
- **WHEN** a world is generated for any seed
- **THEN** among the eight tiles around the starting tile exactly one is fuel salvage and exactly one is oxygen salvage

#### Scenario: Ring has no debris or other tiles
- **WHEN** a world is generated for any seed
- **THEN** every other tile in the starting ring is empty space

#### Scenario: Ring salvage is seed-deterministic
- **WHEN** two worlds are created with the same seed
- **THEN** the fuel and oxygen ring tiles are at the same coordinates in both worlds

#### Scenario: Different seeds may move the ring salvage
- **WHEN** worlds are generated with different seeds
- **THEN** the fuel and oxygen ring positions may differ between seeds

#### Scenario: Ring salvage does not collide with corridor salvage
- **WHEN** a corridor salvage pickup is scheduled
- **THEN** it is never placed on a tile in the starting ring, and the starting ring keeps exactly one fuel and one oxygen pickup

#### Scenario: Ring stays passable
- **WHEN** a world is generated for any seed
- **THEN** every starting-ring tile is non-blocking, so the corridor from start to station is never broken by the ring
