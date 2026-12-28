# Spec Delta

## MODIFIED Requirements

### Requirement: Committing an armed ability on a mineable tile
Clicking or tapping a known mineable tile while Laser is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of it followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL disarm Laser. Laser range SHALL be the cross of radius `1 + laser level` around the ship: a tile within range shares the ship's row or column and is at most that many tiles away, so diagonal tiles are never within range. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking a mineable tile already within laser range of the queue end SHALL append only `Laser`. A known mineable tile with no tile within laser range reachable within the reduced budget SHALL NOT be committable and SHALL leave Laser armed.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** Laser is armed and the player clicks a known mineable tile whose firing tile is one move away within the reduced budget
- **THEN** that move followed by `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** Laser is armed and the player clicks a known mineable tile adjacent to the queue end
- **THEN** only `Laser` on the mineable tile is appended to the queue and Laser is disarmed

#### Scenario: Committed laser is an ordinary queue action
- **WHEN** the player commits a laser at a distant mineable tile and then presses Undo once
- **THEN** the `Laser` action is removed from the queue and the preceding moves remain

#### Scenario: Committed laser resolves in queue order
- **WHEN** the queue holds a path move followed by `Laser` and the player submits
- **THEN** the ship moves to the firing tile, then fires at the mineable tile, then the world ticks

#### Scenario: Unreachable mineable tile leaves Laser armed
- **WHEN** Laser is armed and the player clicks a known mineable tile with no tile within laser range reachable within the reduced budget
- **THEN** nothing is appended to the queue and Laser stays armed

#### Scenario: A diagonal mineable tile leaves Laser armed
- **WHEN** Laser is armed at level 1 (range 2) and the player clicks a known mineable tile whose only reachable neighbours are diagonal to it
- **THEN** nothing is appended to the queue and Laser stays armed
