# Spec Delta

## ADDED Requirements

### Requirement: Queue-end tile tap cycles Scan, Ping and moves only

With a non-empty queue and no ability armed, tapping the tile where the queue currently ends SHALL cycle the trailing ability action of the queue: moves only -> Scan -> Ping -> moves only, one step per tap. Adding Scan or Ping SHALL require a free action slot; Scan -> Ping and Ping -> moves only SHALL need none. The cycle SHALL leave every other queued action in order, and an empty queue, an armed ability or an executing turn SHALL keep the existing tap behaviour.

#### Scenario: Tap cycles moves only to Scan to Ping to moves only
- **WHEN** the queue is `[East, East]`, no ability is armed, and the player taps the tile where the queue ends three times
- **THEN** the queue is `[East, East, Scan]` after the first tap, `[East, East, Ping]` after the second, and `[East, East]` after the third

#### Scenario: Adding Scan or Ping needs a free action slot
- **WHEN** the queue ends at a movement tile with moves only and the queue already holds N actions, and the player taps the queue-end tile
- **THEN** the queue is unchanged

#### Scenario: No free slot still cycles Scan to Ping
- **WHEN** the queue ends with a trailing Scan and already holds N actions, and the player taps the queue-end tile
- **THEN** the trailing Scan is replaced by Ping and the queue length is unchanged

#### Scenario: Cycling back to moves only frees the slot
- **WHEN** the queue ends with a trailing Ping and the player taps the queue-end tile
- **THEN** the trailing Ping is removed and the queue holds one fewer action

#### Scenario: Cycling touches no other queued action
- **WHEN** the queue is `[North, East, Scan, East]` and the player taps the tile where the queue ends
- **THEN** the queue becomes `[North, East, Scan, East, Scan]` when a slot is free, leaving the earlier actions in place

#### Scenario: Empty queue ship tap is unchanged
- **WHEN** the queue is empty, no ability is armed, and the player taps the ship's tile
- **THEN** the queue stays empty and interactive mode stays on

#### Scenario: Armed ability tap commits the ability instead of cycling
- **WHEN** Scan is armed and the player taps the tile where the queue ends
- **THEN** the armed Scan is committed and disarmed as before, with no cycle

#### Scenario: Taps while executing do not cycle
- **WHEN** a submitted turn is executing and the player taps the tile where the queue ended
- **THEN** the queue and armed ability state are unchanged

#### Scenario: Cycled ability is an ordinary queue action
- **WHEN** the queue is `[East, East, Scan]` after a tap cycle and the player submits the turn
- **THEN** the ship moves east twice, then scans from the destination tile, then the world ticks
