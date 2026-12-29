# Spec Delta

## MODIFIED Requirements

### Requirement: Path preview
While interactive mode is on, the game SHALL preview the path the ship would take: the moves already committed by the queue plus, when the hovered tile can be committed, the moves a click on that tile would append, drawn as directional arrows entering each tile and never on a tile with an ability marker. The extra moves follow the commit decision: for a hovered known mineable tile they are the shortest cardinal moves to a firing tile within laser range and with a clear shot that fits the remaining slots before the `Laser` action, and none SHALL be shown when no such firing tile exists; for any other hovered tile they are the shortest cardinal moves within the remaining budget. A tile a click would not append moves for SHALL be marked as a target and show no extra path; a hovered tile beyond the reachable radius SHALL be marked as a target and show no extra path. Overlays SHALL be positioned relative to the camera tile.

#### Scenario: Hovering a reachable tile previews the path
- **WHEN** the player hovers a tile within the reachable radius with the mouse
- **THEN** the preview shows the committed queue path as bright arrows followed by the shortest path to that tile as dimmer arrows

#### Scenario: Hovering beyond the radius shows only a target marker
- **WHEN** the player hovers a tile beyond the reachable radius with the mouse
- **THEN** the tile is marked as the target and no extra path is previewed

#### Scenario: Hovering an in-range mineable tile previews the mining path
- **WHEN** no ability is armed and the player hovers a known mineable tile that a click could mine within the remaining slots and laser range with a clear shot
- **THEN** the preview shows the committed queue path followed by the dim arrows to the firing tile that committing the `Laser` would choose, and no arrow enters the mineable tile itself

#### Scenario: Hovering an out-of-range mineable tile shows no arrows
- **WHEN** the player hovers a known mineable tile that has no firing tile within laser range reachable within the remaining slots
- **THEN** the tile is marked as the target and no extra path arrows are previewed

#### Scenario: Hovering a blocked mineable tile shows no arrows
- **WHEN** the player hovers a known mineable tile that has no firing tile within laser range with a clear shot reachable within the remaining slots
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
- **THEN** that arrow is not drawn

### Requirement: Clicking a reachable mineable tile queues path and mining
Clicking a known mineable tile while interactive mode is on and no ability is armed SHALL append the shortest cardinal path from the queue end to a tile within laser range of it with a clear shot followed by `Laser` on that tile, never exceeding N, as ordinary queue actions. Laser range is the cross of radius `1 + laser level` around the ship (same row or column, no diagonal). A mineable tile with no firing tile reachable within the remaining slots minus one SHALL NOT be committable this way.

#### Scenario: Clicking a distant mineable tile queues path plus laser
- **WHEN** no ability is armed and the player clicks a known mineable tile whose firing tile is reachable within the remaining slots minus one
- **THEN** the path moves to that firing tile followed by `Laser` on the mineable tile are appended to the queue

#### Scenario: Clicking an adjacent mineable tile queues only laser
- **WHEN** no ability is armed and the player clicks a known mineable tile adjacent to the queue end with a free action slot
- **THEN** only `Laser` on that mineable tile is appended to the queue

#### Scenario: Out-of-range mineable tile is not committable
- **WHEN** no ability is armed and the player clicks a known mineable tile with no tile within laser range reachable within the remaining slots minus one
- **THEN** no path or action is appended and the queue is unchanged

#### Scenario: Blocked mineable tile is not committable from afar
- **WHEN** no ability is armed and the player clicks a known mineable tile whose only in-range reachable firing tiles have a blocking object between them and it
- **THEN** no path or action is appended and the queue is unchanged

#### Scenario: A diagonal mineable tile is not committable
- **WHEN** no ability is armed at laser level 1 (range 2) and the player clicks a known mineable tile whose only reachable neighbours are diagonal to it
- **THEN** no path or action is appended and the queue is unchanged

### Requirement: Reachable mineable tiles stay inside the outline
While interactive mode is on, a known mineable tile that can be mined with the remaining slots (a tile within laser range of it with a clear shot reachable within the remaining movement budget plus one slot for `Laser`) SHALL stay inside the reachable outline instead of being cut out like an obstacle. A known mineable tile with no such firing tile SHALL be cut out like any other obstacle.

#### Scenario: Mineable tile in range stays highlighted
- **WHEN** interactive mode is on and a known mineable tile has a tile within laser range with a clear shot reachable within the remaining slots minus one
- **THEN** that mineable tile is inside the reachable outline instead of being cut out

#### Scenario: Mineable tile out of range is cut out like an obstacle
- **WHEN** interactive mode is on and a known mineable tile has no tile within laser range with a clear shot reachable within the remaining slots minus one
- **THEN** the outline treats it as an obstacle and cuts it out
