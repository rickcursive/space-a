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
The station SHALL be generated at a fixed offset from the ship's starting position and SHALL be the same coordinate for every seed.

#### Scenario: Station beside the start
- **WHEN** a world is generated
- **THEN** the station exists at its fixed offset from the ship's starting tile
