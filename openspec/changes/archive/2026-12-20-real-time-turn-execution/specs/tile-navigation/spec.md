# Delta for tile-navigation

## MODIFIED Requirements

### Requirement: Interactive mode toggles from the ship tile
Tapping the ship's tile on the canvas SHALL enable interactive navigation mode, and tapping the ship's tile again SHALL disable it. Submitting a turn SHALL also disable interactive mode. Tile taps SHALL be ignored while a submitted turn is executing.

#### Scenario: Tapping the ship enables the mode
- **WHEN** interactive mode is off and the player taps the ship's tile
- **THEN** interactive mode becomes enabled

#### Scenario: Tapping the ship again disables the mode
- **WHEN** interactive mode is on and the player taps the ship's tile
- **THEN** interactive mode becomes disabled and any hovered target is cleared

#### Scenario: Submitting disables the mode
- **WHEN** the player submits a turn while interactive mode is on
- **THEN** the turn resolves and interactive mode becomes disabled

#### Scenario: Taps are ignored during execution
- **WHEN** a submitted turn is executing and the player taps the ship's tile or any other tile
- **THEN** interactive mode, hover and menu state do not change

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile is reachable, the extra moves needed to reach it. A hovered tile outside the reachable radius SHALL still be marked as a target but SHALL NOT show an appended path. Preview overlays SHALL be positioned relative to the camera tile, so they remain aligned with the world when the camera is not centred on the ship.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers or taps a tile within the reachable radius
- **THEN** the preview shows the queued path followed by the shortest path to that tile

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers or taps a tile beyond the reachable radius
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Preview does not change game state
- **WHEN** the player hovers or taps tiles without committing a destination
- **THEN** the ship position, queue and world state remain unchanged

#### Scenario: Overlays follow the camera
- **WHEN** interactive mode is on while the camera is offset from the ship
- **THEN** the reachable outline, queue path, hover path, target marker and menu anchor are drawn at the tiles' camera-relative screen positions

### Requirement: Pointer input on mouse and touch
On a mouse device, moving over a tile SHALL set that tile as the hovered target and clicking a reachable tile SHALL commit it. On a touch device, the first tap on a tile SHALL preview it and a second tap on the same tile SHALL commit it; tapping a different tile SHALL preview that tile instead. Pointing outside the world area, onto the HUD bar, or leaving the canvas SHALL clear the hovered target. Tile coordinates SHALL be derived from the camera tile, and tile input SHALL be ignored while a turn is executing.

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

#### Scenario: Hover uses the camera tile
- **WHEN** the camera is not centred on the ship and the player hovers a tile
- **THEN** the hovered world coordinate is computed from the camera tile, not the ship position

#### Scenario: Tile input is ignored during execution
- **WHEN** the player hovers or taps a tile while a turn is executing
- **THEN** the hovered target is not updated and no path is committed or menu opened

### Requirement: Tile action menu at the queue end
While interactive mode is on, committing a reachable tile SHALL open a context menu anchored beside the new queue-end tile. Tapping the queue-end tile while the menu is closed SHALL also open it, instead of committing a path. The menu SHALL offer `Scan`, `Undo` and `Submit`, SHALL be drawn on the canvas in the same pixel-art style as the HUD, clamped inside the world area, and opening it SHALL NOT change the ship, queue, or world state. The menu anchor SHALL be positioned relative to the camera tile.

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

#### Scenario: Menu anchor follows the camera
- **WHEN** the tile action menu is open while the camera is offset from the ship
- **THEN** the menu is drawn beside the queue-end tile's camera-relative screen position
