## MODIFIED Requirements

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
