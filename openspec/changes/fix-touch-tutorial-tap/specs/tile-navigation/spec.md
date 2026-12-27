## MODIFIED Requirements

### Requirement: Pointer input on mouse and touch

On a mouse device, moving over a tile SHALL set that tile as the hovered target and clicking a reachable tile SHALL commit it. On a touch device, the first tap on a tile SHALL preview it and a second tap on the same tile SHALL commit it; tapping a different tile SHALL preview that tile instead. During a tutorial step that asks for a single tile action (path, laser target, scan target), the two-tap touch sequence SHALL NOT apply: a tap on the accepted tile SHALL commit it on the first tap, and a tap on any other tile SHALL be ignored without previewing it. Pointing outside the world area, onto the HUD bar, over the minimap, or leaving the canvas SHALL clear the hovered target. Tile coordinates SHALL be derived from the camera tile, and tile input SHALL be ignored while a turn is executing. Middle-button dragging SHALL NOT set the hovered target, commit a path or open the tile menu; the hovered target SHALL be cleared when a middle-button drag starts and SHALL NOT be updated while the drag continues. While the full map overlay is open, pointing or tapping anywhere SHALL NOT set a hovered tile or commit a path, and SHALL NOT open the tile menu.

#### Scenario: Mouse hover then click commits
- **WHEN** the player hovers a reachable tile and clicks it
- **THEN** the tile is previewed on hover and the path is appended on click

#### Scenario: Touch requires two taps
- **WHEN** the player taps a reachable tile on a touch device outside the tutorial
- **THEN** the first tap previews the path and a second tap on the same tile appends it

#### Scenario: Touch on a different tile moves the preview
- **WHEN** a tile is previewed and the player taps a different reachable tile
- **THEN** the preview moves to the new tile without appending the first path

#### Scenario: Tutorial tap commits on the first touch tap
- **WHEN** a tile-targeting tutorial step is active and the player taps the accepted tile on a touch device
- **THEN** the step's action is performed on that first tap and no hover preview is required

#### Scenario: Pointing onto the HUD clears the hover
- **WHEN** the player moves the pointer from the world area onto the HUD bar or leaves the canvas
- **THEN** the hovered target is cleared

#### Scenario: Hover uses the camera tile
- **WHEN** the camera is not centred on the ship and the player hovers a tile
- **THEN** the hovered world coordinate is computed from the camera tile, not the ship position

#### Scenario: Tile input is ignored during execution
- **WHEN** the player hovers or taps a tile while a turn is executing
- **THEN** the hovered target is not updated and no path or ability is committed

#### Scenario: Middle-button drag does not hover or commit
- **WHEN** the player middle-button drags over a reachable tile
- **THEN** the camera pans, no tile becomes hovered, no path is appended and the tile menu does not open

#### Scenario: Hover after a pan uses the panned camera
- **WHEN** the player finishes a middle-button pan and then moves the mouse over a tile
- **THEN** the hovered world coordinate is computed from the panned camera tile

#### Scenario: Pointing over the minimap clears the hover
- **WHEN** the player moves the pointer from a world tile onto the minimap region
- **THEN** the hovered target is cleared and no world tile becomes hovered

#### Scenario: Open map overlay blocks tile input
- **WHEN** the full map overlay is open and the player hovers or taps over the world, including the world tile under the pointer
- **THEN** no tile becomes hovered, no path is appended, no ability is committed and the tile menu does not open
