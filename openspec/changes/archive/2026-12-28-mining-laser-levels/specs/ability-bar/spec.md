# Spec Delta

## MODIFIED Requirements

### Requirement: Committing an armed ability on a mineable tile
Clicking or tapping a known mineable tile while Laser is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of it followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL disarm Laser. Laser range SHALL be the Manhattan diamond of radius `1 + laser level` around the ship. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking a mineable tile already within laser range of the queue end SHALL append only `Laser`. A known mineable tile with no tile within laser range reachable within the reduced budget SHALL NOT be committable and SHALL leave Laser armed.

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

### Requirement: Single remaining slot queues the skill immediately
When the queue holds `N - 1` actions and the player activates a skill slot whose skill has a valid action on the queue-end tile, that action SHALL be appended to the queue immediately and the skill SHALL NOT stay armed. Activation SHALL work from the slot, its digit key or its HUD button, with no hover required. `Scan` and `Ping` are always valid there; `Laser` only when a known mineable tile is within laser range of the queue end. Otherwise the slot SHALL arm or disarm as before.

#### Scenario: Scan queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Scan slot
- **THEN** one `Scan` action is appended to the queue, Scan is not armed and no tile hover is required

#### Scenario: Ping queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Ping slot
- **THEN** one `Ping` action is appended to the queue and Ping is not armed

#### Scenario: Laser queues immediately on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is within laser range of the queue-end tile (adjacent at laser level 0), and the player activates the Laser slot
- **THEN** one `Laser` action targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: No valid Laser target arms instead
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is within laser range of the queue-end tile, and the player activates the Laser slot
- **THEN** Laser becomes armed as before and the queue is unchanged

#### Scenario: More than one slot left arms instead
- **WHEN** the queue holds `N - 2` actions and the player activates the Scan slot
- **THEN** Scan becomes armed as before and the queue is unchanged

#### Scenario: Immediate queue works from key and HUD inputs
- **WHEN** the queue holds `N - 1` actions and the player presses `1` or activates HUD slot `1`
- **THEN** one `Scan` action is appended to the queue and Scan is not armed

#### Scenario: Already armed skill disarms with one slot left
- **WHEN** Scan is armed and the queue holds `N - 1` actions and the player activates the Scan slot
- **THEN** Scan is disarmed and the queue is unchanged

#### Scenario: Immediate queued skill is an ordinary queue action
- **WHEN** the last slot queues a skill immediately and the player presses Undo once
- **THEN** the skill action is removed from the queue
