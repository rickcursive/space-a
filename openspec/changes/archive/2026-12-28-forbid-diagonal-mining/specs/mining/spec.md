# Spec Delta

## MODIFIED Requirements

### Requirement: Laser targets a mineable tile within laser range
While Laser is armed, selecting a known mineable tile that has at least one tile within laser range reachable within the reduced budget SHALL append the shortest path to such a firing tile followed by `Laser`, targeting the mineable tile. A mineable tile with no reachable firing tile SHALL NOT be committable. The marker SHALL be drawn on the targeted mineable tile. When the queue already holds `N - 1` actions, activating the Laser slot SHALL queue one `Laser` targeting the nearest known mineable tile within laser range of the queue-end tile instead of arming, and SHALL arm Laser as before when no known mineable tile is within laser range of the queue-end tile. Laser range SHALL be the cross of radius `1 + laser level` around the ship: a tile within range shares the ship's row or column and is at most that many tiles away, so diagonal tiles are never within range and a level-0 laser reaches only adjacent tiles.

#### Scenario: Mining an adjacent tile queues path and laser
- **WHEN** Laser is armed and the player clicks a known mineable tile with a reachable adjacent tile
- **THEN** the path to that adjacent tile followed by `Laser` is appended to the queue and Laser is disarmed

#### Scenario: Mining from the current tile needs no move
- **WHEN** Laser is armed, the queue ends on a tile adjacent to a known mineable tile, and the player clicks that mineable tile
- **THEN** only `Laser` is appended to the queue

#### Scenario: Unreachable mineable tile is not committable
- **WHEN** Laser is armed and the player clicks a mineable tile with no tile within laser range reachable within the reduced budget
- **THEN** no path or action is appended and Laser stays armed

#### Scenario: Higher laser level lets the ship fire from further away
- **WHEN** the laser is at level 1 (range 2) and the player clicks a known mineable tile with an empty tile on the same row or column two tiles away reachable within the reduced budget
- **THEN** the path to that tile followed by `Laser` is appended to the queue and Laser is disarmed

#### Scenario: Diagonal tiles are outside the diamond
- **WHEN** the laser is at level 1 (range 2) and the only reachable tiles adjacent to a known mineable tile are its four diagonal neighbours
- **THEN** that mineable tile is not committable and Laser stays armed

#### Scenario: Last slot queues laser on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is within laser range of the queue-end tile (adjacent at laser level 0), and the player activates the Laser slot
- **THEN** one `Laser` targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: Last slot without an adjacent mineable tile arms laser
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is within laser range of the queue-end tile, and the player activates the Laser slot
- **THEN** Laser becomes armed and the queue is unchanged

### Requirement: Out-of-range laser does not fire
Executing a `Laser` action SHALL only fire when the targeted tile is a mineable tile within the current laser range of the ship. When the target is not a mineable tile within range, no laser fires: no laser cue plays, no mineable tile cycle is consumed, no yield is granted and the tile is unchanged. The action still consumes its action slot and no fuel.

#### Scenario: Out-of-range shot after a bumped move does nothing
- **WHEN** a queued `Laser` targets a mineable tile that is outside the laser range of the ship at the moment the action executes
- **THEN** no laser cue plays, the tile keeps its remaining cycles, resources are unchanged and the ship stays in place

#### Scenario: In-range shot fires
- **WHEN** a queued `Laser` targets a mineable tile within the laser range of the ship at the moment the action executes
- **THEN** the laser cue plays, the hit cycle resolves and its yield is granted as defined by the mining yield rules

#### Scenario: A diagonal shot does not fire
- **WHEN** a queued `Laser` targets a known mineable tile diagonally adjacent to the ship at laser level 1 (range 2)
- **THEN** no laser cue plays, the tile keeps its remaining cycles, resources are unchanged and the ship stays in place
