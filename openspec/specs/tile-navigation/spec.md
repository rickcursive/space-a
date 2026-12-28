# tile-navigation Specification

## Purpose

Defines pointer-driven tile navigation: toggling an interactive mode on the canvas, showing which tiles are reachable and the path to a hovered tile, and translating destination selection into queued move actions.

## Requirements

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
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue, plus, when the hovered tile can be committed, the extra moves a click on that tile would append. The preview SHALL be rendered as directional arrows, each indicating the direction of the move that enters its tile; an arrow SHALL NOT be drawn on a tile that carries an ability marker. The extra moves SHALL be chosen as the commit decision chooses them: for a hovered known mineable tile with no ability armed, they are the shortest cardinal moves from the queue end to a tile within laser range of that tile that fits the remaining slots before the `Laser` action, and no extra moves SHALL be shown when no such firing tile exists within laser range; for any other hovered tile, they are the shortest cardinal moves from the queue end within the remaining budget. Hovering a tile that a click would not append moves for SHALL show no extra path arrows while the tile is still marked as the target. Preview overlays SHALL be positioned relative to the camera tile.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers a tile within the reachable radius with the mouse
- **THEN** the preview shows the committed queue path as bright arrows followed by the shortest path to that tile as dimmer arrows

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers a tile beyond the reachable radius with the mouse
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Hovering an in-range mineable tile previews the mining path
- **WHEN** no ability is armed and the player hovers a known mineable tile that a click could mine within the remaining slots and laser range
- **THEN** the preview shows the committed queue path followed by the dim arrows to the firing tile that committing the `Laser` would choose, and no arrow enters the mineable tile itself

#### Scenario: Hovering an out-of-range mineable tile shows no arrows
- **WHEN** the player hovers a known mineable tile that has no firing tile within laser range reachable within the remaining slots
- **THEN** the tile is marked as the target and no extra path arrows are previewed

#### Scenario: Hovering a non-mineable tile with Laser armed shows no arrows
- **WHEN** Laser is armed and the player hovers a non-mineable tile
- **THEN** no hover path arrows are previewed, because clicking that tile appends nothing

#### Scenario: Preview does not change game state
- **WHEN** the player hovers tiles without committing a destination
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

### Requirement: Queue-end tile tap cycles Scan, Ping and moves only

With a non-empty queue and no ability armed, tapping the tile where the queue currently ends SHALL cycle the trailing ability action of the queue: moves only -> Scan -> Ping -> moves only, one step per tap. Adding Scan or Ping SHALL require a free action slot; Scan -> Ping and Ping -> moves only SHALL need none. The cycle SHALL leave every other queued action in order, and an empty queue, an armed ability or an executing turn SHALL keep the existing tap behaviour.

#### Scenario: Tap cycles moves only to Scan to Ping to moves only
- **WHEN** the queue is `[East, East]`, no ability is armed, and the player taps the tile where the queue ends three times
- **THEN** the queue is `[East, East, Scan]` after the first tap, `[East, East, Ping]` after the second, and `[East, East]` after the third

#### Scenario: Adding Scan or Ping needs a free action slot
- **WHEN** the queue ends at a movement tile with moves only and the queue already holds N actions, and the player taps the queue-end tile
- **THEN** the queue is unchanged

#### Scenario: No free slot still cycles Scan to Ping
- **WHEN** the queue ends with a trailing Scan and already holds N actions, and the player taps the queue-end tile
- **THEN** the trailing Scan is replaced by Ping and the queue length is unchanged

#### Scenario: Cycling back to moves only frees the slot
- **WHEN** the queue ends with a trailing Ping and the player taps the queue-end tile
- **THEN** the trailing Ping is removed and the queue holds one fewer action

#### Scenario: Cycling touches no other queued action
- **WHEN** the queue is `[North, East, Scan, East]` and the player taps the tile where the queue ends
- **THEN** the queue becomes `[North, East, Scan, East, Scan]` when a slot is free, leaving the earlier actions in place

#### Scenario: Empty queue ship tap is unchanged
- **WHEN** the queue is empty, no ability is armed, and the player taps the ship's tile
- **THEN** the queue stays empty and interactive mode stays on

#### Scenario: Armed ability tap commits the ability instead of cycling
- **WHEN** Scan is armed and the player taps the tile where the queue ends
- **THEN** the armed Scan is committed and disarmed as before, with no cycle

#### Scenario: Taps while executing do not cycle
- **WHEN** a submitted turn is executing and the player taps the tile where the queue ended
- **THEN** the queue and armed ability state are unchanged

#### Scenario: Cycled ability is an ordinary queue action
- **WHEN** the queue is `[East, East, Scan]` after a tap cycle and the player submits the turn
- **THEN** the ship moves east twice, then scans from the destination tile, then the world ticks

### Requirement: Reachable outline closes around obstacles
While interactive mode is on, the reachable outline SHALL be the boundary of the region formed by the reachable tiles together with every known mineable tile that can be mined with the remaining slots (a tile within laser range of it reachable within the remaining movement budget plus one slot for `Laser`). Known blocked tiles that take no action (debris rocks) SHALL NOT join the outline region, even when connected to each other or to the reachable tiles. Only the outer face of that region SHALL be outlined: a tile outside the region but enclosed by it joins the outline region for boundary computation and SHALL NOT receive an outline of its own or cut a hole in the surface. An edge SHALL be drawn on each side of a tile in the (filled) region whose orthogonal neighbour is outside it, so the line runs along the outer face of the region and along the face of any obstacle that borders open space. The outline SHALL be drawn as grid-aligned segments.

#### Scenario: Outline closes onto a rock
- **WHEN** interactive mode is on and a known rock lies next to a reachable tile at the outer face of the reachable region
- **THEN** the outline edge between that reachable tile and the rock is drawn, so the contour is closed at the rock

#### Scenario: Whole connected rock cluster joins the outline
- **WHEN** a connected cluster of known debris rock tiles touches the outer face of the reachable region
- **THEN** the outline runs along the cluster face next to the reachable tiles only, with no line drawn on the cluster's outer face and no rock tile inside the contour

#### Scenario: Enclosed rock inside the surface draws no inner contour
- **WHEN** a known rock lies inside the reachable region, with reachable tiles on all four sides
- **THEN** the rock is treated as part of the surface and no outline edge is drawn on any of its sides

#### Scenario: Unreachable tiles behind a rock are cut out
- **WHEN** tiles behind a known obstacle cannot be reached within the remaining slots
- **THEN** the outline closes around the obstacle so those tiles lie outside it, not highlighted as reachable

### Requirement: Clicking a reachable mineable tile queues path and mining
Clicking or tapping a known mineable tile while interactive mode is on and no ability is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of the mineable tile followed by `Laser` targeting that tile, never exceeding the action limit N, and SHALL resolve as ordinary queue actions. Laser range SHALL be the Manhattan diamond of radius `1 + laser level` around the ship. A mineable tile with no tile within laser range reachable within the remaining slots minus one SHALL NOT be committable this way.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** no ability is armed and the player clicks a known mineable tile whose firing tile is reachable within the remaining slots minus one
- **THEN** the path moves to that firing tile followed by `Laser` on the mineable tile are appended to the queue

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** no ability is armed and the player clicks a known mineable tile adjacent to the queue end with a free action slot
- **THEN** only `Laser` on that mineable tile is appended to the queue

#### Scenario: Out-of-range mineable tile is not committable
- **WHEN** no ability is armed and the player clicks a known mineable tile with no tile within laser range reachable within the remaining slots minus one
- **THEN** no path or action is appended and the queue is unchanged

### Requirement: Reachable mineable tiles stay inside the outline
While interactive mode is on, a known mineable tile that can be mined with the remaining slots (a tile within laser range of it reachable within the remaining movement budget plus one slot for `Laser`) SHALL stay inside the reachable outline instead of being cut out like an obstacle. A known mineable tile with no such firing tile SHALL be cut out like any other obstacle.

#### Scenario: Mineable tile in range stays highlighted
- **WHEN** interactive mode is on and a known mineable tile has a tile within laser range reachable within the remaining slots minus one
- **THEN** that mineable tile is inside the reachable outline instead of being cut out

#### Scenario: Mineable tile out of range is cut out like an obstacle
- **WHEN** interactive mode is on and a known mineable tile has no tile within laser range reachable within the remaining slots minus one
- **THEN** the outline treats it as an obstacle and cuts it out

### Requirement: Queued laser opens its mineable tile for routing
While the action queue holds a `Laser` targeting a known mineable tile, SHALL
treat that tile as passable for the rest of the current turn in path selection:
reachable highlight, hover preview, destination commit, the reachable outline,
and the approach path of a queued mine. An armed but unqueued `Laser` and a
queued action from an earlier turn SHALL NOT make it passable. Resolution SHALL
keep the existing blocked-move rule when the queued laser did not exhaust the
tile.

#### Scenario: Queued laser opens a mineable tile for routing
- **WHEN** a known mineable tile lies on the direct route to a reachable
  destination and the action queue holds a `Laser` targeting that tile
- **THEN** the tile is highlighted as reachable, the hover preview and
  committed path pass through it, and the outline includes it instead of
  cutting it out

#### Scenario: Armed laser does not open a tile
- **WHEN** `Laser` is armed but not queued and the player selects a destination
  whose shortest path crosses the armed target's tile
- **THEN** the tile remains an obstacle and the path routes around it or the
  destination is not reachable

#### Scenario: The exemption ends with the turn
- **WHEN** the turn has resolved and the queue no longer holds a `Laser`
  targeting a mineable tile that is still present
- **THEN** the tile blocks path selection again as known debris

#### Scenario: Passing through a tile the laser did not exhaust still bumps
- **WHEN** the queue holds a `Laser` on a mineable tile followed by a move
  entering that tile and the laser hit leaves the tile in place
- **THEN** resolution applies the blocked-move rule and the ship does not enter
  the tile
