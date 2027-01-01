# spawner Specification

## Purpose

Defines the spawner tile: a walkable floor tile in a manual level that creates objects (first the enemy ship) on its own tile on every world tick, bounded by a per-level cap.

## Requirements

### Requirement: Spawner tile kind

A manual level SHALL be able to hold a spawner tile: a 1x1 floor tile that does not block movement, path finding or the laser path, is hidden by fog of war until its cell is known like any other tile, has no hit cycles and is never a laser target. Its rotation is the heading of the objects it spawns. A spawner tile SHALL appear only where a manual level's grid places it; seeded runs SHALL never generate one.

#### Scenario: Spawner tile is walkable
- **WHEN** a manual level holds a spawner at `(1, 1)` and a queued move targets `(1, 1)`
- **THEN** the ship moves onto `(1, 1)` and paths route across the spawner tile

#### Scenario: Spawner tile does not block the laser
- **WHEN** a laser shot's path crosses a known spawner tile
- **THEN** the shot is not blocked by it and the spawner is not a laser target

#### Scenario: Spawner is revealed by fog of war
- **WHEN** a manual level holds a spawner on an unknown cell
- **THEN** the tile is not drawn until the cell becomes known, like any other tile

### Requirement: Spawner tile code

The manual-level tile alphabet SHALL hold a spawner as code `4` with a rotation letter (`4a`-`4d`), so a spawner round-trips through the editor export and the level grid and manual-level play draws the objects it spawns at that rotation.

#### Scenario: A `4a`-`4d` grid cell is a spawner
- **WHEN** a manual level's grid holds `4c` at `(1, 1)`
- **THEN** the tile at `(1, 1)` is a spawner and its spawned objects face rotation 2 (south)

### Requirement: One object spawned per spawner per world tick

On every world tick, each spawner tile of the level's grid SHALL add one object onto its own tile, up to the map-wide spawn cap. The spawner tile and its spawned objects SHARE the coordinate; the ship may stand on a spawner tile when the object appears and continues to share it. Spawners SHALL be processed in row-major coordinate order (then by `x`). A spawner SHALL only spawn onto its own tile, never onto a neighbouring tile. A tick with no spawner tile SHALL add no object.

#### Scenario: A tick adds one object to a spawner
- **WHEN** a manual level holds one spawner and the player submits a turn whose world tick runs with the cap not reached
- **THEN** one object is on the spawner's coordinate after the tick

#### Scenario: Each spawner adds its own object
- **WHEN** a manual level holds two spawners and a world tick runs with the cap not reached
- **THEN** each spawner's coordinate holds one more object

#### Scenario: The ship can share a spawner tile
- **WHEN** the ship is on a spawner tile when the world tick spawns an object there
- **THEN** the object is on that coordinate and the ship stays on it

#### Scenario: Spawners are processed in row-major order
- **WHEN** two spawners share a row and the cap allows only one more object during a tick
- **THEN** the spawner with the lower `x` spawns and the other does not

### Requirement: Map-wide spawn cap

A manual level SHALL hold a `spawnCap` property that limits the total number of objects spawned on the map, counting all spawned objects on all spawners. A spawner SHALL skip spawning when the number of spawned objects on the map has reached the cap; already spawned objects SHALL remain. The cap is a level property, not a spawner property.

#### Scenario: Cap stops spawning
- **WHEN** a manual level has `spawnCap = 2`, two objects are already spawned, and a world tick runs
- **THEN** no spawner adds an object and the two existing objects stay

#### Scenario: Cap counts all spawners
- **WHEN** a manual level has two spawners, `spawnCap = 3`, and three objects are spread over them, and a world tick runs
- **THEN** neither spawner adds an object

#### Scenario: Cap is not per spawner
- **WHEN** a manual level has two spawners and `spawnCap = 1`, and a world tick runs with no objects spawned yet
- **THEN** exactly one object is spawned and the other spawner does not spawn

#### Scenario: Spawning resumes below the cap
- **WHEN** the spawned objects on the map are removed so the count is below `spawnCap` and a world tick runs
- **THEN** a spawner adds one object again

### Requirement: Spawned objects are drawn over the spawner

A spawned object SHALL be drawn on its spawner's tile over the spawner floor, using the enemy ship sprite (the player ship sprite in inverted colours) at the spawner's rotation. A tile holding the spawner and one spawned object SHALL read as one object on a pad, and the ship on the same tile SHALL be drawn above the spawned object.

#### Scenario: Spawned object is drawn on the spawner
- **WHEN** a manual level's spawner at `(1, 1)` has spawned an object and the tile is known
- **THEN** the tile is drawn with the spawner pad and the enemy ship sprite on it at the spawner's rotation

#### Scenario: Spawner without a spawned object shows only the pad
- **WHEN** a manual level's spawner tile is known and holds no spawned object
- **THEN** the tile is drawn as the spawner pad with no enemy ship sprite
