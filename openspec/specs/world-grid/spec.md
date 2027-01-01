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
In seeded runs, tile content SHALL be derived from the world seed and the tile coordinates only, so that two seeded worlds created with the same seed generate identical content at every coordinate.

#### Scenario: Same seed produces the same world
- **WHEN** two seeded runs are created with the same seed
- **THEN** any given coordinate `(x, y)` has the same tile kind in both

#### Scenario: Different seeds may produce different worlds
- **WHEN** two seeded runs are created with different seeds
- **THEN** tile kinds at some coordinates differ between the worlds

### Requirement: Tile kinds
Each tile SHALL resolve to exactly one kind: empty space, non-mineable debris, mineable debris, ice, the station, a freighter part placed by the player, or a spawner placed by a manual level. There SHALL be no fuel or oxygen salvage tile kind.

#### Scenario: Tile resolves to a kind
- **WHEN** a tile is generated for a coordinate
- **THEN** its kind is one of empty, debris, mineable debris, ice, station, a placed freighter part, or a spawner

#### Scenario: No salvage tiles exist
- **WHEN** any tile of any world is resolved
- **THEN** it is never a fuel or oxygen salvage tile

#### Scenario: Seeded runs have no spawner tiles
- **WHEN** any coordinate of a seeded run is resolved
- **THEN** it is never a spawner tile

### Requirement: Placed freighter tiles take precedence over seeded content
A tile that holds a player-placed freighter part SHALL resolve to that freighter part kind, overriding any seeded tile content, cleared-content, ring or corridor content at that coordinate. The station footprint SHALL resolve to the station kind ahead of a placed part, and the station glide SHALL never choose a destination or path tile that holds a placed freighter part, so a station and a freighter part never occupy the same tile.

#### Scenario: Placed part overrides seeded debris
- **WHEN** a freighter part is placed on a coordinate where the seed would generate debris or ice
- **THEN** the tile resolves to the placed freighter part kind

#### Scenario: Station footprint takes precedence
- **WHEN** a tile holds a placed part and is also inside the station footprint
- **THEN** the tile resolves to the station kind

#### Scenario: Station glide avoids freighter parts
- **WHEN** the station computes its glide destination and path after parts have been placed
- **THEN** no destination or path tile is a placed freighter part

### Requirement: Station placement
The station SHALL occupy a 2x2 footprint of four tiles whose top-left anchor tile starts at a fixed offset of 16 tiles east of the ship's starting position: `(16, 0)`, `(17, 0)`, `(16, 1)` and `(17, 1)` relative to the start. Every footprint tile SHALL resolve to the station kind. The footprint SHALL be identical for every seed until the first undock, after which the anchor may move with the station glide.

#### Scenario: Station beside the start
- **WHEN** a world is generated
- **THEN** the station occupies a 2x2 footprint whose top-left anchor is 16 tiles east of the ship's starting tile, the same coordinates for every seed

#### Scenario: Station occupies a 2x2 footprint
- **WHEN** a world is generated
- **THEN** the four tiles `(16, 0)`, `(17, 0)`, `(16, 1)` and `(17, 1)` relative to the ship's starting tile all have the station kind

#### Scenario: Station footprint is the same for every seed
- **WHEN** worlds are generated with different seeds
- **THEN** the four station footprint tiles are at the same coordinates in every world before any station glide

#### Scenario: Footprint tiles ignore seeded content
- **WHEN** any seed generates content around the station
- **THEN** none of the four station footprint tiles is debris, salvage or empty space

#### Scenario: Footprint follows the moved station
- **WHEN** the station has glided to a new anchor
- **THEN** its 2x2 footprint resolves to the station kind at the new anchor and the old footprint tiles no longer resolve to the station

### Requirement: Guaranteed corridor from start to station
In seeded runs, the generated world SHALL contain a simple cardinal path of non-blocking tiles (the station corridor) from the ship's starting tile to the station anchor tile, the top-left footprint tile. The corridor SHALL NOT pass through any non-anchor station footprint tile. No blocking tile kind SHALL be generated on it. The guarantee SHALL hold for any station distance and offset, derived from the seed and the start and station coordinates only.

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

#### Scenario: Blocking mineables are cleared from the corridor
- **WHEN** a corridor tile would otherwise seed as mineable debris or ice
- **THEN** it resolves to empty space, so the corridor guarantee still holds for every blocking kind

### Requirement: Seeded tile distribution
Non-corridor, non-ring tiles SHALL resolve from the seed and coordinate with this distribution: 70% empty space, 15% non-mineable debris, 5% mineable debris, 5% ice. The distribution SHALL NOT include fuel or oxygen salvage tiles.

#### Scenario: Distribution holds across the seeded world
- **WHEN** a large area of a world is generated from its seed
- **THEN** approximately 70% of tiles are empty, 15% non-mineable debris, 5% mineable debris and 5% ice, with no salvage tiles

#### Scenario: Seed and coordinate determine the kind
- **WHEN** the same coordinate is resolved in two worlds with the same seed
- **THEN** it has the same tile kind in both

### Requirement: Starting ring is cleared and stocked with mineables
The starting ring SHALL be static and identical for every seed: the eight tiles adjacent to the ship's starting tile hold mineable debris at `(-1,-1)` and ice at `(1,1)`, and the other six ring tiles are empty space. No other debris or seeded mineable tile is placed in the ring. The corridor SHALL avoid the two ring mineable tiles so it is never broken by them.

#### Scenario: Ring holds one mineable debris and one ice
- **WHEN** a world is generated for any seed
- **THEN** among the eight tiles around the starting tile exactly one is mineable debris and exactly one is ice

#### Scenario: Ring positions are fixed
- **WHEN** a world is generated for any seed
- **THEN** the mineable debris is at `(-1,-1)` and the ice is at `(1,1)` relative to the start

#### Scenario: Ring has no other tiles
- **WHEN** a world is generated for any seed
- **THEN** every other tile in the starting ring is empty space

#### Scenario: Ring tiles are seed-independent
- **WHEN** two worlds are created with different seeds
- **THEN** the mineable debris and ice ring tiles are at the same coordinates in both worlds

#### Scenario: Ring tiles do not collide with corridor tiles
- **WHEN** a corridor path would pass through a ring mineable tile
- **THEN** the corridor routes around it so the tile kind stays the ring's mineable placement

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
