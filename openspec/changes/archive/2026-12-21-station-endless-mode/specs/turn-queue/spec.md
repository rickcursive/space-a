# Spec Delta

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
- **THEN** the ship position, resources, salvage parts, visibility, turn counter and status equal the result of resolving the queue and ticking in one step
