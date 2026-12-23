# Spec Delta

## MODIFIED Requirements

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
