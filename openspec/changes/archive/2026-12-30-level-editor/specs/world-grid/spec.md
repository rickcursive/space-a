# Spec Delta

## MODIFIED Requirements

### Requirement: Seeded world generation
In seeded runs, tile content SHALL be derived from the world seed and the tile coordinates only, so that two seeded worlds created with the same seed generate identical content at every coordinate.

#### Scenario: Same seed produces the same world
- **WHEN** two seeded runs are created with the same seed
- **THEN** any given coordinate `(x, y)` has the same tile kind in both runs

#### Scenario: Different seeds may produce different worlds
- **WHEN** two seeded runs are created with different seeds
- **THEN** tile kinds at some coordinates differ between the runs

### Requirement: Guaranteed corridor from start to station
In seeded runs, the generated world SHALL contain a simple cardinal path of non-blocking tiles (the station corridor) from the ship's starting tile to the station anchor tile, the top-left footprint tile. The corridor SHALL NOT pass through any non-anchor station footprint tile. No blocking tile kind SHALL be generated on it. The guarantee SHALL hold for any station distance and offset, derived from the seed and the start and station coordinates only.

#### Scenario: Every seed connects start to station
- **WHEN** a seeded world is generated for any seed
- **THEN** a cardinal path of non-blocking tiles exists from the starting tile
  to the station anchor tile

#### Scenario: Station is never surrounded
- **WHEN** a seeded world is generated for any seed
- **THEN** at least one neighbour of the station anchor tile is non-blocking and
  connected to the starting tile

#### Scenario: Start is never boxed in
- **WHEN** a seeded world is generated for any seed
- **THEN** the starting tile can reach the station anchor tile without crossing a
  blocking tile

#### Scenario: Guarantee scales with distance
- **WHEN** the station is placed far from the starting tile
- **THEN** a non-blocking corridor still connects start and station, and
  non-corridor tiles keep their seeded tile kinds

#### Scenario: Corridor enters the station footprint only at its anchor
- **WHEN** a seeded world is generated for any seed
- **THEN** no corridor tile other than its last tile is one of the three
  non-anchor station footprint tiles

#### Scenario: Blocking mineables are cleared from the corridor
- **WHEN** a corridor tile would otherwise seed as mineable debris or ice
- **THEN** it resolves to empty space, so the corridor guarantee still holds for every blocking kind

## ADDED Requirements

### Requirement: Manual level grid content

In a manual level, tile content SHALL come only from the level's grid of `cols` by `rows` tiles anchored at its exported `originX`/`originY`: a cell in the level's cell set resolves to the tile the level defines, a void cell (`9x`) or any coordinate outside the grid SHALL block movement and path finding like debris whether or not it is known, and the station footprint resolves to the station. Debris, mineable debris and ice tiles carry a rotation used to draw their sprite.

#### Scenario: Grid tile resolves to the level tile
- **WHEN** a manual level is played and the grid holds debris at `(1, 2)`
- **THEN** the tile at `(1, 2)` is debris regardless of the run seed

#### Scenario: Out-of-grid coordinate blocks
- **WHEN** a manual level is played and a move or path targets a coordinate outside the grid
- **THEN** the coordinate blocks like debris and the ship does not enter it

#### Scenario: Void cell inside the bounding box blocks
- **WHEN** a manual level has a void cell between two cells of its cell set and a move targets it
- **THEN** the move is blocked as if it were outside the grid
