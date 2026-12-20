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
On submit, the queued actions SHALL execute sequentially in queue order, updating the ship position and visibility as each action resolves.

#### Scenario: Actions resolve in order
- **WHEN** the player submits a queue `[North, East, Scan]`
- **THEN** the ship moves north, then east, then performs the scan

#### Scenario: Nothing happens before submission
- **WHEN** the player edits the queue without submitting
- **THEN** the ship and world state are unchanged

### Requirement: One world tick per turn
After the final queued action resolves, the world SHALL advance by exactly one tick, regardless of how many actions the queue contained.

#### Scenario: Full and partial queues tick once
- **WHEN** the player submits a queue with fewer than N actions
- **THEN** the world ticks once, exactly as it would for a full queue

### Requirement: Turn limit N
The turn's action limit N SHALL be a fixed value for the PoC that is the same for every turn.

#### Scenario: Limit is constant
- **WHEN** consecutive turns are played
- **THEN** each turn allows the same maximum number of actions
