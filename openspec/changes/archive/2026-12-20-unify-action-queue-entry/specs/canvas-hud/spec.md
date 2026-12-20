## MODIFIED Requirements

### Requirement: HUD controls act on the game state
Tapping or clicking a HUD control SHALL send the same semantic action to the game logic as the corresponding game action (add action, undo, submit). A disabled control SHALL be drawn in a visibly disabled style and SHALL NOT change game state when tapped. Action buttons SHALL be disabled while the queue is full or the game is not playing. A HUD control that changes the queue SHALL enable interactive mode and SHALL NOT open the tile action menu.

#### Scenario: Tapping an action button queues the action
- **WHEN** the player taps the North button in the HUD while the queue has free slots and the game is playing
- **THEN** one North action is appended to the queue

#### Scenario: Disabled control ignores taps
- **WHEN** the queue holds the maximum number of actions and the player taps a movement or Scan button
- **THEN** the queue is unchanged and the button is shown in the disabled style

#### Scenario: Undo and Submit work from the HUD
- **WHEN** the player taps Undo or Submit in the HUD
- **THEN** the last queued action is removed or the turn is resolved, respectively

#### Scenario: HUD queue edit shows the interactive preview
- **WHEN** the player taps an action button or Undo in the HUD and the queue changes
- **THEN** interactive mode becomes enabled and the committed path arrows, reachable radius and hover preview are shown for that queue
