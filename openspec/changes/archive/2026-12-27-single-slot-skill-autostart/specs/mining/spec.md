# Spec Delta

## MODIFIED Requirements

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
