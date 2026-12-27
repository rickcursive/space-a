# Spec Delta

## MODIFIED Requirements

### Requirement: Interactive movement mode is always on
Interactive navigation mode SHALL be enabled whenever the player is playing a turn and no starting dialogue is active: at run start once the dialogue ends, and after each turn finishes while the game is still playing. Tapping the ship's tile SHALL NOT disable it: with an empty queue the tap commits an armed ability in place and otherwise changes nothing; with a non-empty queue it selects the ship tile as a destination. It SHALL be off during the dialogue, during execution, and after the run ends.

#### Scenario: Mode is on when a run starts
- **WHEN** a run starts and the starting dialogue ends
- **THEN** interactive mode is enabled with the reachable highlight shown without any tap

#### Scenario: Mode is off during the starting dialogue
- **WHEN** a run starts and the starting dialogue is still active
- **THEN** interactive mode is off and no reachable outline, path arrows or target marker are drawn

#### Scenario: Mode stays on after a turn finishes
- **WHEN** a turn's execution finishes and the game is still playing
- **THEN** interactive mode is enabled again for the next turn

#### Scenario: Tapping the ship does not disable the mode
- **WHEN** interactive mode is on, no ability is armed, the queue is empty, and the player taps the ship's tile
- **THEN** interactive mode stays enabled, nothing is queued and the tap sets no hover

#### Scenario: Tapping the ship with a non-empty queue queues the return path
- **WHEN** the queue ends away from the ship tile and the player taps the ship's tile
- **THEN** the path from the queue end back to the ship tile is appended to the queue (plus the armed ability when one is armed)

#### Scenario: Taps are ignored during execution
- **WHEN** a submitted turn is executing and the player taps the ship's tile or any other tile
- **THEN** interactive mode, hover and armed ability state do not change

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile is reachable, the extra moves needed to reach it. The preview SHALL be rendered as directional arrows, each indicating the direction of the move that enters its tile; an arrow SHALL NOT be drawn on a tile that carries an ability marker. A hovered tile outside the reachable radius SHALL still be marked as a target but SHALL NOT show an appended path. Preview overlays SHALL be positioned relative to the camera tile.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers a tile within the reachable radius with the mouse
- **THEN** the preview shows the committed queue path as bright arrows followed by the shortest path to that tile as dimmer arrows

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers a tile beyond the reachable radius with the mouse
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Preview does not change game state
- **WHEN** the player hovers tiles without committing a destination
- **THEN** the ship position, queue and world state remain unchanged

#### Scenario: Overlays follow the camera
- **WHEN** interactive mode is on while the camera is offset from the ship
- **THEN** the reachable outline, queue path, hover path, target marker and ability markers are drawn at the tiles' camera-relative screen positions

#### Scenario: Arrow is skipped on a tile with an ability marker
- **WHEN** a path arrow would enter a tile that carries a committed or hovered ability marker
- **THEN** the ability marker is drawn on that tile and no arrow is drawn over it

## REMOVED Requirements

### Requirement: Pointer input on mouse and touch
**Reason**: The two-tap touch preview/commit sequence and the tutorial-only first-tap exception are replaced by one rule: a tap commits the tapped tile directly on every device, and hover is mouse-only preview.
**Migration**: Use `Tile tap commits the tapped tile` in this delta.

## ADDED Requirements

### Requirement: Tile tap commits the tapped tile
A tap on the world (touch tap or mouse click) SHALL commit the tapped tile directly on the first tap, with no preview tap and no prior hover. A tap SHALL NOT set or move the hovered target and SHALL NOT show a hover-only preview; the hover preview comes from a mouse pointer moving over a tile only. Moving over a tile with a mouse SHALL set that tile as the hovered target and preview its path, and clicking a tile SHALL commit it. A tap on a tile that cannot be committed SHALL change nothing. Pointing outside the world area, onto the HUD bar, over the minimap, or leaving the canvas SHALL clear the hovered target. Tile coordinates SHALL be derived from the camera tile, and tile input SHALL be ignored while a turn is executing. Middle-button dragging SHALL NOT set the hovered target, commit a path or open the tile menu; the hovered target SHALL be cleared when a middle-button drag starts and SHALL NOT be updated while the drag continues. While the full map overlay is open, pointing or tapping anywhere SHALL NOT set a hovered tile or commit a path, and SHALL NOT open the tile menu.

#### Scenario: Mouse hover then click commits
- **WHEN** the player hovers a reachable tile and clicks it
- **THEN** the tile is previewed on hover and the path is appended on click

#### Scenario: Touch tap commits on the first tap
- **WHEN** the player taps a reachable tile on a touch device
- **THEN** the path is appended on that first tap with no preview tap

#### Scenario: Tap does not set a hover preview
- **WHEN** the player taps a reachable tile and then a different reachable tile, with no mouse movement
- **THEN** each tap commits its tile directly and the hovered target is unchanged by the taps

#### Scenario: Tapping the ship with a queue commits the return path
- **WHEN** the queue is non-empty and the player taps the ship's tile
- **THEN** the path from the queue end to the ship tile is appended on that tap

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
