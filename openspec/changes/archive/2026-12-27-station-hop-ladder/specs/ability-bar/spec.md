# Spec Delta

## ADDED Requirements

### Requirement: Ping ability in the ability bar
Slot `2` SHALL hold the `Ping` ability and show its icon. `Ping` SHALL behave as a targeted ability like `Scan` and resolve as an ordinary queue action.

#### Scenario: Slot 2 holds Ping
- **WHEN** the cockpit is drawn during play
- **THEN** slot `2` shows the Ping icon and activating it arms or disarms Ping like slot `1` does for Scan

#### Scenario: Arming Ping reserves an action slot
- **WHEN** the queue holds `k` actions, `N` is the action limit, and the player arms Ping
- **THEN** highlighted tiles are those reachable in at most `N - k - 1` cardinal moves from the end of the queue

#### Scenario: Committing Ping queues path plus ping
- **WHEN** Ping is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Ping` are appended to the queue and Ping is disarmed

#### Scenario: Ping costs a turn
- **WHEN** the player submits a turn whose queue ends with `Ping`
- **THEN** the world ticks once and the turn counter advances by one

#### Scenario: Committed ping is marked where it runs
- **WHEN** the queue holds `[East, Ping, East]`
- **THEN** the ping marker is drawn on the tile one step east of the ship, the tile where the ping executes, and not on the final tile

### Requirement: Ping reveals no tiles
Executing `Ping` SHALL NOT reveal any tiles or mark any tile visited, and SHALL NOT move the ship.

#### Scenario: Ping reveals no tiles
- **WHEN** `Ping` executes
- **THEN** the set of visited tiles is unchanged and the world view shows no newly revealed tiles

#### Scenario: Ping leaves the ship in place
- **WHEN** `Ping` executes
- **THEN** the ship stays on the tile it pinged from

## MODIFIED Requirements

### Requirement: Committing an armed ability
Clicking or tapping a reachable tile while an ability is armed SHALL append the shortest cardinal path from the queue end to that tile followed by the armed ability action, never exceeding the action limit N, and SHALL then disarm the ability. The appended actions SHALL be ordinary queue actions, removable with Undo and resolved in queue order on submit. Clicking the ship tile with an empty queue and an armed ability SHALL commit the ability there instead of toggling interactive mode off.

#### Scenario: Clicking a distant tile queues path plus scan
- **WHEN** Scan is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Scan` are appended to the queue and Scan is disarmed

#### Scenario: Clicking a distant tile queues path plus ping
- **WHEN** Ping is armed and the player clicks a tile two moves away within the reduced budget
- **THEN** the two move actions followed by `Ping` are appended to the queue and Ping is disarmed

#### Scenario: Clicking the ship tile scans in place
- **WHEN** the queue is empty, Scan is armed, and the player clicks the ship tile
- **THEN** one `Scan` action is appended to the queue, Scan is disarmed, and interactive mode stays enabled

#### Scenario: Committed ability is an ordinary queue action
- **WHEN** the player commits a scan at a distant tile and then presses Undo once
- **THEN** the `Scan` action is removed from the queue and the preceding moves remain

#### Scenario: Committed ability resolves in queue order
- **WHEN** the queue holds path moves followed by `Scan` and the player submits
- **THEN** the ship moves along the path, then scans from the destination tile, then the world ticks

#### Scenario: Committed ping is an ordinary queue action
- **WHEN** the player commits a ping at a distant tile and then presses Undo once
- **THEN** the `Ping` action is removed from the queue and the preceding moves remain
