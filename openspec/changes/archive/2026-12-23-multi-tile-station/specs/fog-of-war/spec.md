# Spec Delta

## MODIFIED Requirements

### Requirement: Starting ring is pre-scanned
At the start of every run, the eight tiles adjacent to the ship's starting tile (the 3x3 area centred on the ship, excluding the ship's own tile) and all four tiles of the station footprint SHALL be marked visited without consuming an action, so the ship's immediate surroundings and the full station sprite are visible from the first frame.

#### Scenario: Ring is visited at run start
- **WHEN** a new world is initialised for any seed
- **THEN** the eight tiles around the starting tile are visited

#### Scenario: Station footprint is visited at run start
- **WHEN** a new world is initialised for any seed
- **THEN** all four tiles of the station footprint are visited

#### Scenario: Pre-scan costs no action
- **WHEN** a run starts
- **THEN** the action queue is empty, the turn counter is 0, and the pre-scan does not use an action slot or advance the turn

#### Scenario: Tiles outside the ring stay unseen
- **WHEN** a run starts
- **THEN** tiles beyond the eight neighbours and the station footprint remain unseen

## ADDED Requirements

### Requirement: Restored station is fully known
A run restored from a save SHALL have all four station footprint tiles visited, even when the saved visibility set predates the 2x2 station and only names the station anchor tile.

#### Scenario: Old save after the station grows
- **WHEN** a run saved with only the station anchor tile visited is restored
- **THEN** all four station footprint tiles are visited in the restored run
