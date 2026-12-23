# Spec Delta

## MODIFIED Requirements

### Requirement: Station placement
The station SHALL occupy a 2x2 footprint of four tiles whose top-left anchor tile is at a fixed offset of 16 tiles east of the ship's starting position: `(16, 0)`, `(17, 0)`, `(16, 1)` and `(17, 1)` relative to the start. Every footprint tile SHALL resolve to the station kind, and the footprint SHALL be identical for every seed.

#### Scenario: Station beside the start
- **WHEN** a world is generated
- **THEN** the station occupies a 2x2 footprint whose top-left anchor is 16 tiles east of the ship's starting tile, the same coordinates for every seed

#### Scenario: Station occupies a 2x2 footprint
- **WHEN** a world is generated
- **THEN** the four tiles `(16, 0)`, `(17, 0)`, `(16, 1)` and `(17, 1)` relative to the ship's starting tile all have the station kind

#### Scenario: Station footprint is the same for every seed
- **WHEN** worlds are generated with different seeds
- **THEN** the four station footprint tiles are at the same coordinates in every world

#### Scenario: Footprint tiles ignore seeded content
- **WHEN** any seed generates content around the station
- **THEN** none of the four station footprint tiles is debris, salvage or empty space

### Requirement: Guaranteed corridor from start to station
For every seed, the generated world SHALL contain a simple cardinal path of
non-blocking tiles (the station corridor) connecting the ship's starting tile
to the station anchor tile, the top-left tile of the station footprint. The
corridor SHALL NOT pass through any non-anchor station footprint tile. No
blocking tile kind, present or future, SHALL be
generated on the corridor. The guarantee SHALL hold for any station distance
and offset, and the corridor SHALL be derived from the seed and the start and
station coordinates only.

#### Scenario: Every seed connects start to station
- **WHEN** a world is generated for any seed
- **THEN** a cardinal path of non-blocking tiles exists from the starting tile
  to the station anchor tile

#### Scenario: Station is never surrounded
- **WHEN** a world is generated for any seed
- **THEN** at least one neighbour of the station anchor tile is non-blocking and
  connected to the starting tile

#### Scenario: Start is never boxed in
- **WHEN** a world is generated for any seed
- **THEN** the starting tile can reach the station anchor tile without crossing a
  blocking tile

#### Scenario: Guarantee scales with distance
- **WHEN** the station is placed far from the starting tile
- **THEN** a non-blocking corridor still connects start and station, and
  non-corridor tiles keep their seeded tile kinds

#### Scenario: Corridor enters the station footprint only at its anchor
- **WHEN** a world is generated for any seed
- **THEN** no corridor tile other than its last tile is one of the three
  non-anchor station footprint tiles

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
- **WHEN** a scheduled salvage position coincides with any tile of the station
  footprint
- **THEN** no salvage is placed there and the corridor crossing still reaches
  the station
