# tile-navigation Specification

## Purpose

Defines pointer-driven tile navigation: toggling an interactive mode on the canvas, showing which tiles are reachable and the path to a hovered tile, and translating destination selection into queued move actions.

## Requirements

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

### Requirement: HUD queue edits enable interactive mode
Tapping a bottom HUD action button (North, East, South, West, Scan) or HUD Undo SHALL enable interactive navigation mode whenever the action actually changes the queue, so the committed path preview, reachable radius and hover preview appear for the queue built from the HUD. An action rejected because the queue is full SHALL leave interactive mode unchanged.

#### Scenario: HUD action button enables interactive mode
- **WHEN** interactive mode is off, the queue has free slots, and the player taps an HUD action button
- **THEN** the action is appended to the queue and interactive mode becomes enabled

#### Scenario: HUD Undo enables interactive mode
- **WHEN** interactive mode is off, the queue is non-empty, and the player taps HUD Undo
- **THEN** the last action is removed and interactive mode becomes enabled

#### Scenario: Rejected HUD action leaves interactive mode off
- **WHEN** interactive mode is off and the player taps an HUD action button while the queue is full
- **THEN** the queue and interactive mode are unchanged

#### Scenario: HUD edit does not open the tile action menu
- **WHEN** interactive mode is off and the player queues an action from the bottom HUD
- **THEN** interactive mode becomes enabled and no tile action menu opens

### Requirement: Reachable radius highlight
While interactive mode is on, every tile reachable from the end of the current queue by at most N moves SHALL be highlighted, where N is the number of action slots remaining in the turn's limit. Reachability considers only cardinal moves (north, east, south, west); `Scan` does not change position.

#### Scenario: Radius reflects remaining slots
- **WHEN** interactive mode is on and the queue already holds k actions
- **THEN** highlighted tiles are those reachable in at most (N - k) cardinal moves from the position after the queued moves

#### Scenario: Full queue has only the origin highlighted
- **WHEN** interactive mode is on and the queue holds N actions
- **THEN** only the position at the end of the queue is highlighted

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile is reachable, the extra moves needed to reach it. The preview SHALL be rendered as directional arrows, each indicating the direction of the move that enters its tile. A hovered tile outside the reachable radius SHALL still be marked as a target but SHALL NOT show an appended path. Preview overlays SHALL be positioned relative to the camera tile, so they remain aligned with the world when the camera is not centred on the ship.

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
- **THEN** the reachable outline, queue path, hover path, target marker and menu anchor are drawn at the tiles' camera-relative screen positions

### Requirement: Destination appends moves to the queue
Selecting a reachable tile SHALL append the shortest cardinal path from the end of the current queue to that tile to the action queue, never exceeding the action limit N. The appended moves SHALL be ordinary queue actions (visible in the HUD, removable one step at a time with Undo) and SHALL resolve with the queue on submit according to the existing turn rules.

#### Scenario: Selecting a reachable tile extends the queue
- **WHEN** interactive mode is on and the player commits a reachable tile
- **THEN** the cardinal moves from the end of the queue to that tile are appended, up to the remaining action slots

#### Scenario: Selection respects the action limit
- **WHEN** fewer slots remain than the shortest path requires
- **THEN** only paths that fit the remaining slots are offered; a tile is reachable only if the path to it fits

#### Scenario: Appended moves resolve on submit
- **WHEN** the player commits a destination and then submits the turn
- **THEN** the appended moves execute in queue order followed by one world tick

### Requirement: Path avoids known debris
Path selection SHALL route around debris tiles that are already visited, and SHALL treat unseen tiles as passable, so the computed path is the shortest cardinal path that does not enter known debris. A destination whose every fitting path is blocked by known debris SHALL NOT be reachable.

#### Scenario: Path detours around known debris
- **WHEN** the direct route to a reachable tile crosses a visited debris tile
- **THEN** the previewed and appended path goes around the debris

#### Scenario: Unseen tiles are passable
- **WHEN** the shortest path to a tile crosses unseen tiles
- **THEN** the path may include them; a move onto actual debris still follows the blocked-move rule at resolution

#### Scenario: Known debris blocks a destination
- **WHEN** every path within the remaining slots to a tile passes through known debris
- **THEN** that tile is not highlighted as reachable and cannot be selected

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
