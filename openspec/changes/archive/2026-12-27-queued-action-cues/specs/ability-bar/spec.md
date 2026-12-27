# Spec Delta

## ADDED Requirements

### Requirement: Queued ability icon flight

Whenever a Scan, Ping or Laser action enters the queue, its 9 px icon SHALL pop up centred on the tile where its marker stays, starting three tiles across and shrinking in place toward the 9 px tile icon over roughly 250 ms. When the action leaves the queue before the shrink ends (Undo or cycling back to moves only), the animation SHALL be dropped. The animation SHALL NOT change game state.

#### Scenario: Armed commit pops the icon on its tile
- **WHEN** Scan is armed and the player taps a distant reachable tile
- **THEN** the scan icon appears on the tile where the scan marker is committed, three tiles across, shrinks in place to tile size, and ends as the ordinary committed marker

#### Scenario: In-place armed commit pops the icon on the ship tile
- **WHEN** the queue is empty, Scan is armed, and the player taps the ship's tile
- **THEN** the scan icon appears on the ship's tile, shrinks in place, and ends as the committed scan marker there

#### Scenario: Cycle to Scan or Ping pops the icon on the queue-end tile
- **WHEN** the queue ends at a movement tile with moves only and the player taps the queue-end tile
- **THEN** the scan icon appears on that tile, three tiles across, and shrinks in place to tile size

#### Scenario: Laser pops the icon on the mineable tile
- **WHEN** Laser is armed and the player taps a known mineable tile within reach
- **THEN** the laser icon appears on the mineable tile, shrinks in place, and ends as the committed laser marker there

#### Scenario: Cycling back to moves only drops the animation
- **WHEN** a queued Scan or Ping icon is still shrinking and the player cycles the queue-end tile back to moves only
- **THEN** the animation ends immediately and no icon remains

#### Scenario: Undo drops the animation
- **WHEN** a queued Scan or Ping icon is still shrinking and the player presses Undo
- **THEN** the animation ends immediately and the removed action leaves no icon

#### Scenario: Animation does not change game state
- **WHEN** a queued ability icon shrinks on its tile
- **THEN** the ship position, queue, resources, turn and world visibility are unchanged by the animation
