# mining Specification

## Purpose

Defines the mining laser ability and the mineable world tile kinds it harvests: mineable debris and ice, their deterministic hit cycles, their depleting yields, and their disappearance once exhausted.

## Requirements

### Requirement: Mineable tile kinds
The world SHALL contain two mineable blocking tile kinds in addition to non-mineable debris: mineable debris and ice. Both block ship movement and SHALL be visually distinct from empty space, non-mineable debris, the station and path overlays. Neither is ever a fuel or oxygen salvage tile.

#### Scenario: Mineable debris blocks movement
- **WHEN** a move action targets a mineable debris tile
- **THEN** the ship does not enter that tile and the blocked-move rule applies

#### Scenario: Ice blocks movement
- **WHEN** a move action targets an ice tile
- **THEN** the ship does not enter that tile and the blocked-move rule applies

#### Scenario: Mineable tiles are distinguishable
- **WHEN** a mineable debris tile, an ice tile and a non-mineable debris tile are revealed on the canvas
- **THEN** each is drawn with a distinct sprite and silhouette, and none is drawn as a salvage pickup

### Requirement: Laser ability in slot 3
Ability slot `3` SHALL hold the `Laser` ability and show its icon. Arming, disarming, the reserved action slot, the reduced movement budget, the marker preview and the `3` keyboard shortcut SHALL behave as for `Scan` and `Ping`. Executing `Laser` SHALL cost no fuel and SHALL NOT move the ship.

#### Scenario: Slot 3 holds Laser
- **WHEN** the cockpit is drawn during play
- **THEN** slot `3` shows the Laser icon and activating it arms or disarms Laser like the Scan slot does for Scan

#### Scenario: Arming Laser reserves an action slot
- **WHEN** the queue holds `k` actions, `N` is the action limit, and the player arms Laser
- **THEN** highlighted tiles are those reachable in at most `N - k - 1` cardinal moves from the end of the queue

#### Scenario: Laser costs no fuel
- **WHEN** a queued Laser action executes
- **THEN** fuel is unchanged

#### Scenario: Laser leaves the ship in place
- **WHEN** a queued Laser action executes
- **THEN** the ship stays on the tile it fired from

#### Scenario: Digit key 3 arms Laser
- **WHEN** the game is playing and the player presses `3`
- **THEN** the Laser slot is activated and Laser is armed or disarmed as a click would do

### Requirement: Laser targets a mineable tile from an adjacent tile
While Laser is armed, selecting a known mineable tile that is adjacent to a tile reachable within the reduced budget SHALL append the shortest path to such an adjacent tile followed by `Laser`, targeting the mineable tile. A mineable tile that has no reachable adjacent tile SHALL NOT be committable. The marker SHALL be drawn on the targeted mineable tile. When the queue already holds `N - 1` actions, activating the Laser slot SHALL queue one `Laser` targeting the known mineable tile adjacent to the queue-end tile instead of arming, and SHALL arm Laser as before when no known mineable tile is adjacent to the queue-end tile.

#### Scenario: Mining an adjacent tile queues path and laser
- **WHEN** Laser is armed and the player clicks a known mineable tile with a reachable adjacent tile
- **THEN** the path to that adjacent tile followed by `Laser` is appended to the queue and Laser is disarmed

#### Scenario: Mining from the current tile needs no move
- **WHEN** Laser is armed, the queue ends on a tile adjacent to a known mineable tile, and the player clicks that mineable tile
- **THEN** only `Laser` is appended to the queue

#### Scenario: Unreachable mineable tile is not committable
- **WHEN** Laser is armed and the player clicks a mineable tile with no adjacent tile reachable within the reduced budget
- **THEN** no path or action is appended and Laser stays armed

#### Scenario: Last slot queues laser on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is adjacent to the queue-end tile, and the player activates the Laser slot
- **THEN** one `Laser` targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: Last slot without an adjacent mineable tile arms laser
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is adjacent to the queue-end tile, and the player activates the Laser slot
- **THEN** Laser becomes armed and the queue is unchanged

### Requirement: Laser yields from mineable tiles
A laser hit on a mineable debris tile SHALL have a 50% chance to grant 1 scrap. A laser hit on an ice tile SHALL have a 50% chance to grant 2 oxygen and otherwise a 50% chance to grant 8 fuel. A laser hit on non-mineable debris SHALL grant nothing. The outcome SHALL be deterministic from the world seed, the tile coordinate and the hit index. The two static tutorial tiles are scripted: the ring ice yields oxygen, fuel, oxygen and the ring debris always yields 1 scrap.

#### Scenario: Mineable debris yields a part
- **WHEN** a laser hit on a mineable debris tile rolls its part outcome
- **THEN** scrap increases by 1 and no fuel or oxygen changes

#### Scenario: Mineable debris whiffs
- **WHEN** a laser hit on a mineable debris tile rolls its empty outcome
- **THEN** scrap, fuel and oxygen are unchanged

#### Scenario: Ice yields oxygen
- **WHEN** a laser hit on an ice tile rolls its oxygen outcome
- **THEN** oxygen increases by 2 and fuel is unchanged

#### Scenario: Ice yields fuel
- **WHEN** a laser hit on an ice tile rolls its fuel outcome
- **THEN** fuel increases by 8 and oxygen is unchanged

#### Scenario: Non-mineable debris yields nothing
- **WHEN** a laser hit targets a non-mineable debris tile
- **THEN** scrap, fuel and oxygen are unchanged and the tile remains

#### Scenario: The same seed and hits give the same yields
- **WHEN** two runs with the same seed mine the same tile on the same hit indices
- **THEN** each hit yields the same outcome in both runs

#### Scenario: The tutorial ice is scripted
- **WHEN** the ring ice at `(-1,-1)` is hit three times
- **THEN** its yields are 2 oxygen, 8 fuel, 2 oxygen in that order for any seed

#### Scenario: The tutorial debris is scripted
- **WHEN** the ring mineable debris at `(1,1)` is hit
- **THEN** it yields 1 scrap on every hit for any seed

### Requirement: Mineable tiles have finite hit cycles
Each mineable tile SHALL have an initial hit-cycle count of 1 to 3 derived deterministically from the world seed and the tile coordinate. The static tutorial ring ice at `(-1,-1)` SHALL have 3 cycles and the ring mineable debris at `(1,1)` SHALL have 2 cycles. Every laser hit on a mineable tile, whether it yields or not, SHALL reduce the remaining count by one. When the count reaches zero the tile SHALL become empty space and no longer block movement or be mineable.

#### Scenario: A whiff still consumes a cycle
- **WHEN** a laser hit on a mineable tile yields nothing
- **THEN** its remaining cycle count decreases by one

#### Scenario: Exhausted tile becomes empty
- **WHEN** a mineable tile's remaining cycle count reaches zero
- **THEN** the tile resolves to empty space, stops blocking movement and can no longer be targeted by Laser

#### Scenario: Cycles are seed-deterministic
- **WHEN** two worlds are generated with the same seed
- **THEN** every tile has the same initial cycle count in both worlds

#### Scenario: Exhausting a tile opens a path
- **WHEN** a mineable tile between two passable tiles is exhausted and the player selects the tile beyond it
- **THEN** the path may pass through the now-empty tile

### Requirement: Mining feedback on the canvas
Executing `Laser` SHALL show a visible cue at the targeted tile for its phase: a laser beam or spark on the tile, and a floating yield amount when the hit yields, or a no-yield cue when it does not.

#### Scenario: Mining hit shows a cue
- **WHEN** a queued Laser action yields a part, oxygen or fuel
- **THEN** a laser cue plays on the targeted tile and a floating `+1`, `+2` or `+8` appears in the matching colour

#### Scenario: Mining whiff shows a cue
- **WHEN** a queued Laser action yields nothing
- **THEN** a laser cue plays on the targeted tile and no floating gain is shown

#### Scenario: Mineable tile shows its remaining cycles
- **WHEN** a mineable tile is revealed on the canvas
- **THEN** its drawn state reflects its remaining cycle count so a nearly exhausted tile reads differently from a fresh one
