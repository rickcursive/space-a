# Delta for turn-queue

## MODIFIED Requirements

### Requirement: Submit resolves the queue in order
On submit, the queued actions SHALL execute sequentially in queue order, updating the ship position and visibility as each action resolves. Resolution SHALL play out in real time: each action executes as its own phase with a visible transition before the next action starts, and the world tick runs as a final phase. The final game state SHALL be identical to resolving the whole queue and ticking in one step.

#### Scenario: Actions resolve in order
- **WHEN** the player submits a queue `[North, East, Scan]`
- **THEN** the ship moves north, then east, then performs the scan

#### Scenario: Nothing happens before submission
- **WHEN** the player edits the queue without submitting
- **THEN** the ship and world state are unchanged

#### Scenario: Resolution plays out action by action
- **WHEN** the player submits a queue of several actions
- **THEN** each action's phase completes and its visual transition plays before the next action begins

#### Scenario: Final state matches instant resolution
- **WHEN** a turn finishes executing
- **THEN** the ship position, resources, visibility, turn counter and status equal the result of resolving the queue and ticking in one step

### Requirement: One world tick per turn
After the final queued action resolves, the world SHALL advance by exactly one tick, regardless of how many actions the queue contained. The tick SHALL run as the last phase of the turn's execution, after the final action's phase.

#### Scenario: Full and partial queues tick once
- **WHEN** the player submits a queue with fewer than N actions
- **THEN** the world ticks once, exactly as it would for a full queue

#### Scenario: Tick runs last
- **WHEN** the last queued action's phase finishes
- **THEN** the world tick executes once and the turn ends

## ADDED Requirements

### Requirement: Input is locked while a turn executes
While a submitted turn is executing, the player SHALL NOT be able to edit the queue, add actions, undo, submit again, toggle interactive mode, or open the tile action menu. The action controls SHALL remain disabled until execution finishes.

#### Scenario: Controls disabled during execution
- **WHEN** a submitted turn is still executing
- **THEN** action buttons, Undo and Submit are disabled and ignore input

#### Scenario: Controls re-enabled after execution
- **WHEN** the turn's final phase (the world tick) completes
- **THEN** the controls become available again according to the resulting game status

#### Scenario: Tile input ignored during execution
- **WHEN** the player taps or hovers a tile while a turn is executing
- **THEN** no interactive mode toggle, preview, commit or menu change occurs
