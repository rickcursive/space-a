# Spec Delta

## MODIFIED Requirements

### Requirement: Reachable radius highlight
While interactive mode is on, every tile reachable from the end of the current queue by at most N moves SHALL be highlighted, where N is the number of action slots remaining in the turn's limit minus one when an ability is armed. Reachability considers only cardinal moves (north, east, south, west); `Scan` does not change position.

#### Scenario: Radius reflects remaining slots
- **WHEN** interactive mode is on, no ability is armed, and the queue already holds k actions
- **THEN** highlighted tiles are those reachable in at most (N - k) cardinal moves from the position after the queued moves

#### Scenario: Full queue has only the origin highlighted
- **WHEN** interactive mode is on and the queue holds N actions
- **THEN** only the position at the end of the queue is highlighted

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile is reachable, the extra moves needed to reach it. The preview SHALL be rendered as directional arrows, each indicating the direction of the move that enters its tile; an arrow SHALL NOT be drawn on a tile that carries an ability marker. A hovered tile outside the reachable radius SHALL still be marked as a target but SHALL NOT show an appended path. Preview overlays SHALL be positioned relative to the camera tile.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers or taps a tile within the reachable radius
- **THEN** the preview shows the committed queue path as bright arrows followed by the shortest path to that tile as dimmer arrows

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers or taps a tile beyond the reachable radius
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Preview does not change game state
- **WHEN** the player hovers or taps tiles without committing a destination
- **THEN** the ship position, queue and world state remain unchanged

#### Scenario: Overlays follow the camera
- **WHEN** interactive mode is on while the camera is offset from the ship
- **THEN** the reachable outline, queue path, hover path, target marker and ability markers are drawn at the tiles' camera-relative screen positions

#### Scenario: Arrow is skipped on a tile with an ability marker
- **WHEN** a path arrow would enter a tile that carries a committed or hovered ability marker
- **THEN** the ability marker is drawn on that tile and no arrow is drawn over it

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
- **THEN** the hovered target is not updated and no path or ability is committed

## ADDED Requirements

### Requirement: Interactive movement mode is always on
Interactive navigation mode SHALL be enabled whenever the player is playing a turn and no starting dialogue is active: at run start once the dialogue ends, and after each turn finishes while the game is still playing. Tapping the ship's tile SHALL NOT disable it: with an empty queue the tap clears the hover or commits an armed ability in place; with a non-empty queue it selects the ship tile as a destination. It SHALL be off during the dialogue, during execution, and after the run ends.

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
- **THEN** the hovered target is cleared and interactive mode stays enabled

#### Scenario: Tapping the ship with a non-empty queue queues the return path
- **WHEN** the queue ends away from the ship tile and the player taps the ship's tile
- **THEN** the path from the queue end back to the ship tile is appended to the queue (plus the armed ability when one is armed)

#### Scenario: Taps are ignored during execution
- **WHEN** a submitted turn is executing and the player taps the ship's tile or any other tile
- **THEN** interactive mode, hover and armed ability state do not change

### Requirement: HUD Undo removes the last action
Tapping the HUD Undo button SHALL remove the last queued action when the queue is non-empty and leave interactive mode on; with an empty queue it SHALL change nothing.

#### Scenario: HUD Undo removes the last action
- **WHEN** the queue is non-empty and the player taps HUD Undo
- **THEN** the last action is removed and interactive mode stays enabled

#### Scenario: HUD Undo on an empty queue changes nothing
- **WHEN** the player taps HUD Undo while the queue is empty
- **THEN** the queue is unchanged

## REMOVED Requirements

### Requirement: Interactive mode toggles from the ship tile
**Reason**: The movement keys were removed from the cockpit, so the interactive movement interface is always on while playing and is no longer toggled from the ship tile.
**Migration**: Tap tiles directly to preview and commit paths; the reachable highlight is shown automatically each turn.

### Requirement: HUD queue edits enable interactive mode
**Reason**: Interactive mode is always on while playing, so queue edits no longer need to enable it; the HUD action buttons and the tile action menu are removed by the ability bar.
**Migration**: Use the HUD Undo button to remove the last queued action and arm Scan from ability slot `1` or key `1`.

### Requirement: Tile action menu opens on explicit tap
**Reason**: The tile action menu is removed; the cockpit ability bar and its Scan slot replace it.
**Migration**: Use ability slot `1` (click or key `1`) to arm Scan, then click a tile to queue the path plus scan. Submit with the HUD Submit button or `Space`; Undo with the HUD Undo button.

### Requirement: Tile action menu presentation
**Reason**: The tile action menu is removed with no replacement popup; abilities live in the cockpit ability bar.
**Migration**: No action needed; the popup is no longer drawn.

### Requirement: Tile action menu closes
**Reason**: The tile action menu is removed.
**Migration**: No action needed.

### Requirement: Tile action menu Scan option
**Reason**: The tile action menu is removed; Scan is the ability in slot `1` of the cockpit ability bar.
**Migration**: Arm Scan with slot `1` or key `1`, then click a tile to queue the path plus scan.

### Requirement: Tile action menu Undo option
**Reason**: The tile action menu is removed; Undo remains the HUD Undo button beside the queue slots.
**Migration**: Use the HUD Undo button to remove the last queued action.

### Requirement: Tile action menu Submit option
**Reason**: The tile action menu is removed; Submit is the red button in the cockpit and the `Space` key.
**Migration**: Use the red Submit button or press `Space`.
