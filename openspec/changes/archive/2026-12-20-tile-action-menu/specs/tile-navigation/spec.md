# Spec Delta

## ADDED Requirements

### Requirement: Tile action menu at the queue end
While interactive mode is on, committing a reachable tile SHALL open a context menu anchored beside the new queue-end tile. Tapping the queue-end tile while the menu is closed SHALL also open it, instead of committing a path. The menu SHALL offer `Scan`, `Undo` and `Submit`, and opening it SHALL NOT change the ship, queue, or world state.

#### Scenario: Committing a reachable tile opens the menu
- **WHEN** interactive mode is on and the player commits a reachable tile
- **THEN** the tile action menu opens beside the new queue-end tile

#### Scenario: Tapping the queue-end tile opens the menu
- **WHEN** interactive mode is on, the queue is non-empty, and the menu is closed, and the player taps the queue-end tile
- **THEN** the tile action menu opens beside that tile and the queue is unchanged

#### Scenario: Committing an unreachable tile does not open the menu
- **WHEN** interactive mode is on and the player taps an unreachable tile twice
- **THEN** no tile action menu opens

#### Scenario: Empty queue does not open the menu
- **WHEN** interactive mode is on, the queue is empty, and the player taps the ship tile
- **THEN** interactive mode toggles off and no tile action menu opens

### Requirement: Tile action menu closes
An open tile action menu SHALL close when the player chooses an option, taps any other tile, taps the queue-end tile again, submits the turn, or turns interactive mode off.

#### Scenario: Tapping the queue-end tile again closes the menu
- **WHEN** the tile action menu is open and the player taps the queue-end tile
- **THEN** the menu closes and the queue is unchanged

#### Scenario: Tapping another tile closes the menu and acts on that tile
- **WHEN** the tile action menu is open and the player taps a tile other than the queue-end tile
- **THEN** the menu closes and that tap is processed normally (preview or commit)

#### Scenario: Submit and mode exit close the menu
- **WHEN** the menu is open and the player submits the turn from the HUD or turns interactive mode off
- **THEN** the menu closes

### Requirement: Tile action menu Scan option
Choosing `Scan` in the tile action menu SHALL append one `Scan` action to the queue and close the menu. The option SHALL be disabled while the queue already holds N actions.

#### Scenario: Choosing Scan appends a scan and closes the menu
- **WHEN** the tile action menu is open, the queue has fewer than N actions, and the player chooses `Scan`
- **THEN** one `Scan` action is appended to the queue and the menu closes

#### Scenario: Scan is unavailable when the queue is full
- **WHEN** the tile action menu is open and the queue already holds N actions
- **THEN** the `Scan` option is disabled and choosing it does not change the queue

### Requirement: Tile action menu Undo option
Choosing `Undo` in the tile action menu SHALL remove the last queued action and keep the menu open, moving it to the new queue end when the remaining queue is non-empty and its end differs from the ship tile. The menu SHALL close when the queue becomes empty or when the new queue end is the ship tile.

#### Scenario: Choosing Undo removes the last action and moves the menu
- **WHEN** the tile action menu is open, the queue holds more than one action, and the player chooses `Undo`
- **THEN** the last action is removed and the menu moves to the new queue-end tile

#### Scenario: Undo emptying the queue closes the menu
- **WHEN** the tile action menu is open, the queue holds one action, and the player chooses `Undo`
- **THEN** the action is removed and the menu closes

#### Scenario: Undo ending at the ship tile closes the menu
- **WHEN** the tile action menu is open and choosing `Undo` leaves the queue ending at the ship tile
- **THEN** the last action is removed and the menu closes, because the ship tile toggles interactive mode

### Requirement: Tile action menu Submit option
Choosing `Submit` in the tile action menu SHALL submit the turn according to the existing turn rules and close the menu.

#### Scenario: Choosing Submit submits the turn
- **WHEN** the tile action menu is open and the player chooses `Submit`
- **THEN** the turn resolves according to the turn rules and the menu closes
