# turn-queue Specification

## Purpose

Defines Spacea's turn structure: an action queue of up to N actions that resolves in order, followed by exactly one world tick.

## Requirements

### Requirement: Action queue
Each turn the player SHALL build an ordered queue of actions from the set `North`, `East`, `South`, `West`, and `Scan`, containing at most N actions, where N is the turn's action limit.

#### Scenario: Queue accepts up to N actions
- **WHEN** the player adds actions to the queue
- **THEN** the queue accepts at most N actions and rejects additions beyond N

#### Scenario: Queue can be edited before submission
- **WHEN** the player removes an action from the queue before submitting
- **THEN** the remaining actions stay in their original order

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
- **THEN** the ship position, resources, salvage parts, visibility, turn counter and status equal the result of resolving the queue and ticking in one step

### Requirement: One world tick per turn
After the final queued action resolves, the world SHALL advance by exactly one tick, regardless of how many actions the queue contained. The tick SHALL run as the last phase of the turn's execution, after the final action's phase.

#### Scenario: Full and partial queues tick once
- **WHEN** the player submits a queue with fewer than N actions
- **THEN** the world ticks once, exactly as it would for a full queue

#### Scenario: Tick runs last
- **WHEN** the last queued action's phase finishes
- **THEN** the world tick executes once and the turn ends

### Requirement: Input is locked while a turn executes
While a submitted turn is executing, the player SHALL NOT be able to edit the queue, add actions, arm an ability, undo, submit again, toggle interactive mode, or use the `1`-`4` and `Space` keyboard shortcuts. The action controls SHALL remain disabled until execution finishes.

#### Scenario: Controls disabled during execution
- **WHEN** a submitted turn is still executing
- **THEN** ability slots, Undo and Submit are disabled and ignore input, and keyboard shortcuts do nothing

#### Scenario: Controls re-enabled after execution
- **WHEN** the turn's final phase (the world tick) completes
- **THEN** the controls become available again according to the resulting game status

#### Scenario: Tile input ignored during execution
- **WHEN** the player taps or hovers a tile while a turn is executing
- **THEN** no interactive mode toggle, preview or commit occurs

### Requirement: Turn limit N
The turn's action limit N SHALL be the base limit of 4 plus the ship's action slots upgrade level (0 to 2), so N is 4, 5 or 6 for a given run. The action limit SHALL stay constant across turns within a run and change only when an action slots upgrade is bought at the station.

#### Scenario: Limit is constant
- **WHEN** consecutive turns are played with no upgrade purchase in between
- **THEN** each turn allows the same maximum number of actions

#### Scenario: Base limit at the start of a run
- **WHEN** a run starts with no action slots upgrades
- **THEN** every turn allows at most 4 actions

#### Scenario: Upgraded limit applies to following turns
- **WHEN** the player buys an action slots upgrade at the station and undocks
- **THEN** following turns allow one more action than before, up to 6
