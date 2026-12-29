# fog-of-war Specification

## Purpose

Defines how Spacea tracks tile visibility: unseen tiles and visited tiles that stay remembered.

## Requirements

### Requirement: Two visibility states
Every tile SHALL have a visibility state of unseen or visited.

#### Scenario: New world starts fully unseen
- **WHEN** a world is created and no turn has resolved
- **THEN** every tile is unseen except the ship's starting tile and any tiles revealed by the initial observation

### Requirement: Visited tiles stay remembered
A tile SHALL become visited when the ship enters it, and visited tiles SHALL remain visible after the ship leaves them.

#### Scenario: Moving onto a tile marks it visited
- **WHEN** the ship moves onto an unseen tile
- **THEN** that tile becomes visited and is drawn as known

#### Scenario: Visited tiles persist
- **WHEN** the ship moves away from a visited tile
- **THEN** that tile remains visible as visited

### Requirement: Scan reveals the surrounding ring
Executing a `Scan` action SHALL reveal a Manhattan diamond around the ship: every tile whose distance `|dx| + |dy|` from the ship is at most the scanner radius, excluding the ship's own tile, marking them visited so they stay visible permanently. The scanner radius SHALL be the scanner level plus 2: 2 at level 0 (12 tiles), 3 at level 1 (24 tiles), 4 at level 2 (40 tiles), 5 at level 3 (60 tiles) and 6 at level 4 (84 tiles).

#### Scenario: Scan reveals neighbours
- **WHEN** a `Scan` action executes while the ship is at `(x, y)` at scanner level 0
- **THEN** the tiles with `|dx| + |dy| <= 2` around `(x, y)`, excluding `(x, y)`, become visited, including all eight adjacent tiles

#### Scenario: Higher scanner levels widen the reveal
- **WHEN** a `Scan` action executes with the scanner at level 1, 2, 3 or 4
- **THEN** the tiles with `|dx| + |dy| <= 3`, `4`, `5` or `6` respectively become visited

#### Scenario: Tiles beyond the radius stay unseen
- **WHEN** a `Scan` action executes at scanner level N
- **THEN** tiles with `|dx| + |dy| > N + 2` keep their previous visibility

#### Scenario: Scanned tiles stay visible after moving away
- **WHEN** tiles were revealed by a `Scan` and the ship later moves away
- **THEN** those tiles remain visible as visited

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

### Requirement: Restored station is fully known
A run restored from a save SHALL have the four tiles of the initial station footprint visited, even when the saved visibility set predates the 2x2 station and only names the station anchor tile.

#### Scenario: Old save after the station grows
- **WHEN** a run saved with only the station anchor tile visited is restored
- **THEN** all four tiles of the initial station footprint are visited in the restored run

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

### Requirement: No glide animation across unseen positions
The station glide SHALL NOT be animated through unseen positions: it SHALL only be animated over positions whose footprint has at least one visited tile. Ending the glide early SHALL NOT mark any tile visited, including the destination footprint.

#### Scenario: Glide does not animate under fog
- **WHEN** the station leaves the last visible position of its glide route
- **THEN** no further glide frames are shown for unseen positions and the station is not drawn through them

#### Scenario: Early glide end reveals nothing
- **WHEN** the glide ends early at its last visible position
- **THEN** the destination footprint and every skipped position stay unseen

### Requirement: Laser beam reveals fog
Executing a `Laser` action SHALL mark every unseen tile strictly between the ship and the first blocking object along the beam as visited, whether the shot mines a tile or is cancelled. Revealed tiles stay visible permanently like tiles revealed by `Scan`. No tile beyond the first blocking object is revealed, and the blocking object itself is revealed only if the beam's target lies on it.

#### Scenario: Laser reveals fog along the beam
- **WHEN** a queued `Laser` fires toward a tile two or more steps away and unseen tiles lie strictly between the ship and the mined tile
- **THEN** those tiles become visited (known)

#### Scenario: Cancelled shot still reveals crossed fog
- **WHEN** a queued `Laser` is cancelled by a non-mineable blocker and unseen tiles lie strictly between the ship and that blocker
- **THEN** those unseen tiles become visited

#### Scenario: Fog reveal stops at the first blocker
- **WHEN** an unseen non-mineable debris tile lies on the beam and another unseen tile lies beyond it
- **THEN** only the tiles strictly between the ship and that blocker are revealed, the blocker itself and tiles beyond it stay unseen unless already visited

#### Scenario: Adjacent shot reveals nothing
- **WHEN** the ship fires at an adjacent mineable tile with no tiles between
- **THEN** no tile becomes newly visited
