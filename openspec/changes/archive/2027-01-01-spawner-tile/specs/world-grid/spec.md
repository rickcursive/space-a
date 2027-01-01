# Spec Delta

## MODIFIED Requirements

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
