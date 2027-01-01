# Spec Delta

## ADDED Requirements

### Requirement: Spawned objects survive a reload

The saved run SHALL store the objects spawned on spawner tiles by spawner coordinate and count, so a restored run keeps every spawned object and spawns no duplicates. A save without spawned objects SHALL restore with no spawned objects.

#### Scenario: Spawned objects are saved
- **WHEN** a turn resolves on a manual level with a spawner and the save is written
- **THEN** the stored run includes the number of objects spawned on that spawner coordinate

#### Scenario: Restored run keeps the spawned objects
- **WHEN** a saved run with one object on a spawner is restored through `CONTINUE`
- **THEN** the spawner coordinate holds that one object and no additional object appears without a new tick

#### Scenario: A save predating the spawner restores without objects
- **WHEN** a saved run without a spawned-objects entry is restored
- **THEN** the run has no spawned objects and the run is accepted without error
