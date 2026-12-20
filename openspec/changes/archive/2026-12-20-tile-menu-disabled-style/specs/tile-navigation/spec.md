# Spec Delta

## MODIFIED Requirements

### Requirement: Tile action menu Scan option
Choosing `Scan` in the tile action menu SHALL append one `Scan` action to the queue and close the menu. The option SHALL be disabled while the queue already holds N actions, and any disabled option in the menu SHALL be rendered with a visibly disabled style (muted colors, not-allowed cursor) so it is distinguishable from enabled options.

#### Scenario: Choosing Scan appends a scan and closes the menu
- **WHEN** the tile action menu is open, the queue has fewer than N actions, and the player chooses `Scan`
- **THEN** one `Scan` action is appended to the queue and the menu closes

#### Scenario: Scan is unavailable when the queue is full
- **WHEN** the tile action menu is open and the queue already holds N actions
- **THEN** the `Scan` option is disabled and choosing it does not change the queue

#### Scenario: Disabled Scan looks disabled
- **WHEN** the tile action menu is open and the queue already holds N actions
- **THEN** the `Scan` option is shown with the disabled style, visually distinct from the enabled `Undo` and `Submit` options
