## ADDED Requirements

### Requirement: HUD queue edits enable interactive mode
Tapping a bottom HUD action button (North, East, South, West, Scan) or HUD Undo SHALL enable interactive navigation mode whenever the action actually changes the queue, so the committed path preview, reachable radius and hover preview appear for the queue built from the HUD. An action rejected because the queue is full SHALL leave interactive mode unchanged.

#### Scenario: HUD action button enables interactive mode
- **WHEN** interactive mode is off, the queue has free slots, and the player taps an HUD action button
- **THEN** the action is appended to the queue and interactive mode becomes enabled

#### Scenario: HUD Undo enables interactive mode
- **WHEN** interactive mode is off, the queue is non-empty, and the player taps HUD Undo
- **THEN** the last action is removed and interactive mode becomes enabled

#### Scenario: Rejected HUD action leaves interactive mode off
- **WHEN** interactive mode is off and the player taps an HUD action button while the queue is full
- **THEN** the queue and interactive mode are unchanged

#### Scenario: HUD edit does not open the tile action menu
- **WHEN** interactive mode is off and the player queues an action from the bottom HUD
- **THEN** interactive mode becomes enabled and no tile action menu opens

## REMOVED Requirements

### Requirement: Interactive auto-submit on full queue
**Reason**: Submitting a turn now has a single entry point (`Submit`), identical in the bottom HUD and the tile action menu; filling the queue no longer starts execution implicitly.
**Migration**: Queue actions until the limit is reached, then choose `Submit` from the bottom HUD or the tile action menu. The queue stays editable (Undo works) at the limit.
