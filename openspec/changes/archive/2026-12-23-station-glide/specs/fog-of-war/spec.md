# Spec Delta

## MODIFIED Requirements

### Requirement: Restored station is fully known
A run restored from a save SHALL have the four tiles of the initial station footprint visited, even when the saved visibility set predates the 2x2 station and only names the station anchor tile.

#### Scenario: Old save after the station grows
- **WHEN** a run saved with only the station anchor tile visited is restored
- **THEN** all four tiles of the initial station footprint are visited in the restored run

## ADDED Requirements

### Requirement: Station glide reveals nothing
Gliding the station SHALL NOT add any tile to the visited set, including tiles it passes over and its new footprint. Tiles under the fog SHALL stay unseen while the station moves and after it settles.

#### Scenario: Station glide does not reveal tiles
- **WHEN** the station glides across unseen tiles
- **THEN** those tiles stay unseen

#### Scenario: New footprint stays unseen until explored
- **WHEN** the station settles on a destination whose footprint was unseen
- **THEN** its new footprint tiles remain unseen until the ship visits or scans them

#### Scenario: Restoring a moved run does not reveal the destination
- **WHEN** a saved run with a moved station is restored
- **THEN** the destination footprint stays unseen unless it was already visited
