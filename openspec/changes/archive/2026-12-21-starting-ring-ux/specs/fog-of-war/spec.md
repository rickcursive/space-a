# Spec Delta

## ADDED Requirements

### Requirement: Starting ring is pre-scanned
At the start of every run, the eight tiles adjacent to the ship's starting tile (the 3x3 area centred on the ship, excluding the ship's own tile) SHALL be marked visited without consuming an action, so the ship's immediate surroundings are visible from the first frame.

#### Scenario: Ring is visited at run start
- **WHEN** a new world is initialised for any seed
- **THEN** the eight tiles around the starting tile are visited

#### Scenario: Pre-scan costs no action
- **WHEN** a run starts
- **THEN** the action queue is empty, the turn counter is 0, and the pre-scan does not use an action slot or advance the turn

#### Scenario: Tiles outside the ring stay unseen
- **WHEN** a run starts
- **THEN** tiles beyond the eight neighbours (other than the station) remain unseen
