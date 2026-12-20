# Spec Delta

## MODIFIED Requirements

### Requirement: Pointer input on mouse and touch
On a mouse device, moving over a tile SHALL set that tile as the hovered target and clicking a reachable tile SHALL commit it. On a touch device, the first tap on a tile SHALL preview it and a second tap on the same tile SHALL commit it; tapping a different tile SHALL preview that tile instead. Pointing outside the world area, onto the HUD bar, or leaving the canvas SHALL clear the hovered target.

#### Scenario: Mouse hover then click commits
- **WHEN** the player hovers a reachable tile and clicks it
- **THEN** the tile is previewed on hover and the path is appended on click

#### Scenario: Touch requires two taps
- **WHEN** the player taps a reachable tile on a touch device
- **THEN** the first tap previews the path and a second tap on the same tile appends it

#### Scenario: Touch on a different tile moves the preview
- **WHEN** a tile is previewed and the player taps a different reachable tile
- **THEN** the preview moves to the new tile without appending the first path

#### Scenario: Pointing onto the HUD clears the hover
- **WHEN** the player moves the pointer from the world area onto the HUD bar or leaves the canvas
- **THEN** the hovered target is cleared

### Requirement: Tile action menu at the queue end
While interactive mode is on, committing a reachable tile SHALL open a context menu anchored beside the new queue-end tile. Tapping the queue-end tile while the menu is closed SHALL also open it, instead of committing a path. The menu SHALL offer `Scan`, `Undo` and `Submit`, SHALL be drawn on the canvas in the same pixel-art style as the HUD, clamped inside the world area, and opening it SHALL NOT change the ship, queue, or world state.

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

#### Scenario: Menu is drawn on the canvas inside the world area
- **WHEN** the tile action menu is open near the edge of the world area
- **THEN** the menu is drawn on the canvas beside the anchor tile, flipped and clamped so it stays fully inside the world area above the HUD bar
