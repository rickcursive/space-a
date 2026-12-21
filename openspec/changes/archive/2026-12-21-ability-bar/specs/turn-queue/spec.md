# Spec Delta

## MODIFIED Requirements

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
