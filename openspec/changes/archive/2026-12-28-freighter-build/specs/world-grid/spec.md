## MODIFIED Requirements

### Requirement: Tile kinds
Each tile SHALL resolve to exactly one kind: empty space, non-mineable debris, mineable debris, ice, the station, or a freighter part placed by the player. There SHALL be no fuel or oxygen salvage tile kind.

#### Scenario: Tile resolves to a kind
- **WHEN** a tile is generated for a coordinate
- **THEN** its kind is one of empty, debris, mineable debris, ice, station, or a placed freighter part

#### Scenario: No salvage tiles exist
- **WHEN** any tile of any world is resolved
- **THEN** it is never a fuel or oxygen salvage tile

## ADDED Requirements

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
