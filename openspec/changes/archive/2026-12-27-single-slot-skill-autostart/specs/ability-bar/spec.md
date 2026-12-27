# Spec Delta

## MODIFIED Requirements

### Requirement: Arming a targeted ability
Arming an ability SHALL keep the current hovered tile, so the path and ability-marker preview stays visible while the pointer remains on a reachable tile, and SHALL enable interactive navigation mode. At most one ability SHALL be armed at a time. Arming SHALL NOT change the ship, queue or world state. Submitting the turn or turning interactive mode off SHALL disarm any armed ability. Arming SHALL be ignored while a turn is executing or while the starting dialogue is active. When the queue already holds `N - 1` actions and the skill has a valid action on the queue-end tile, activating its slot SHALL queue that action immediately instead of arming.

#### Scenario: Arming enables the preview
- **WHEN** interactive mode is off and the player activates the Scan slot
- **THEN** Scan becomes armed and interactive mode becomes enabled with the reachable highlight and hover preview shown

#### Scenario: Arming keeps the hovered tile and preview
- **WHEN** the player hovers a reachable tile and arms Scan with key `1` or the slot
- **THEN** the hovered tile is unchanged and the hover path and scan marker are still shown for it

#### Scenario: Arming changes no game state
- **WHEN** the player arms Scan
- **THEN** the ship position, queue, resources and world visibility are unchanged

#### Scenario: Submit disarms the ability
- **WHEN** Scan is armed and the player submits the turn
- **THEN** the turn starts executing and no ability remains armed

#### Scenario: Arming is ignored during execution
- **WHEN** a submitted turn is executing and the player activates an ability slot or presses `1`-`4`
- **THEN** no ability is armed and the slot remains disabled

## ADDED Requirements

### Requirement: Single remaining slot queues the skill immediately
When the queue holds `N - 1` actions and the player activates a skill slot whose skill has a valid action on the queue-end tile, that action SHALL be appended to the queue immediately and the skill SHALL NOT stay armed. Activation SHALL work from the slot, its digit key or its HUD button, with no hover required. `Scan` and `Ping` are always valid there; `Laser` only when a known mineable tile is adjacent to the queue end. Otherwise the slot SHALL arm or disarm as before.

#### Scenario: Scan queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Scan slot
- **THEN** one `Scan` action is appended to the queue, Scan is not armed and no tile hover is required

#### Scenario: Ping queues immediately with one slot left
- **WHEN** the queue holds `N - 1` actions and the player activates the Ping slot
- **THEN** one `Ping` action is appended to the queue and Ping is not armed

#### Scenario: Laser queues immediately on an adjacent mineable tile
- **WHEN** the queue holds `N - 1` actions, a known mineable tile is adjacent to the queue-end tile, and the player activates the Laser slot
- **THEN** one `Laser` action targeting that mineable tile is appended to the queue and Laser is not armed

#### Scenario: No valid Laser target arms instead
- **WHEN** the queue holds `N - 1` actions, no known mineable tile is adjacent to the queue-end tile, and the player activates the Laser slot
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
