# tile-navigation Specification

## Purpose

Defines pointer-driven tile navigation: toggling an interactive mode on the canvas, showing which tiles are reachable and the path to a hovered tile, and translating destination selection into queued move actions.

## Requirements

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
