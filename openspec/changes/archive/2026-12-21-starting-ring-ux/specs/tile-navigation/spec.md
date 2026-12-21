# Spec Delta

## REMOVED Requirements

### Requirement: Tile action menu at the queue end
**Reason**: Committing a reachable tile no longer opens the tile action menu; the menu now opens only when the player explicitly taps the queue-end tile while the menu is closed.
**Migration**: Commit a path by tapping a reachable tile as before; the queue grows and the menu stays closed. Tap the queue-end tile again to open the menu (`Scan`, `Undo`, `Submit`).

## ADDED Requirements

### Requirement: Tile action menu opens on explicit tap
While interactive mode is on, the tile action menu SHALL open only when the player explicitly taps the queue-end tile while the menu is closed, anchored beside that tile instead of committing a path. Committing a reachable tile SHALL append its moves to the queue without opening the menu. Opening the menu SHALL NOT change the ship, queue, or world state.

#### Scenario: Committing a reachable tile leaves the menu closed
- **WHEN** interactive mode is on and the player commits a reachable tile
- **THEN** the path is appended to the queue and the tile action menu stays closed

#### Scenario: Tapping the queue-end tile opens the menu
- **WHEN** interactive mode is on, the queue is non-empty, and the menu is closed, and the player taps the queue-end tile
- **THEN** the tile action menu opens beside that tile and the queue is unchanged

#### Scenario: Committing an unreachable tile does not open the menu
- **WHEN** interactive mode is on and the player taps an unreachable tile twice
- **THEN** no tile action menu opens

#### Scenario: Empty queue does not open the menu
- **WHEN** interactive mode is on, the queue is empty, and the player taps the ship tile
- **THEN** interactive mode toggles off and no tile action menu opens

### Requirement: Tile action menu presentation
The tile action menu SHALL offer `Scan`, `Undo` and `Submit`, SHALL be drawn on the canvas in the same pixel-art style as the HUD, and SHALL be clamped inside the world area. The menu anchor SHALL be positioned relative to the camera tile.

#### Scenario: Menu is drawn on the canvas inside the world area
- **WHEN** the tile action menu is open near the edge of the world area
- **THEN** the menu is drawn on the canvas beside the anchor tile, flipped and clamped so it stays fully inside the world area above the HUD bar

#### Scenario: Menu anchor follows the camera
- **WHEN** the tile action menu is open while the camera is offset from the ship
- **THEN** the menu is drawn beside the queue-end tile's camera-relative screen position
