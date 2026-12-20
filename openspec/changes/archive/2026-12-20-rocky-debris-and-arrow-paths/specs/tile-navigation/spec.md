## ADDED Requirements

### Requirement: Interactive auto-submit on full queue
While interactive mode is on, queueing the last remaining action (through a committed path or the `Scan` menu option) SHALL submit the turn automatically instead of opening the tile action menu. Auto-submit SHALL NOT trigger when the queue is filled from the HUD action buttons, and SHALL NOT trigger when the action is rejected because the queue is already full.

#### Scenario: Committing a path that fills the queue submits
- **WHEN** interactive mode is on, the player commits a path whose moves bring the queue to N actions
- **THEN** the turn submits automatically, interactive mode and the menu close, and the queued actions resolve

#### Scenario: Scan filling the queue submits
- **WHEN** interactive mode is on, the tile action menu is open, and choosing `Scan` brings the queue to N actions
- **THEN** the turn submits automatically and the menu closes

#### Scenario: HUD actions do not auto-submit
- **WHEN** the player fills the queue to N actions using the HUD action buttons
- **THEN** the turn is not submitted automatically

#### Scenario: Rejected action does not auto-submit
- **WHEN** the queue already holds N actions and the player chooses `Scan` in the menu
- **THEN** the queue is unchanged and the turn is not submitted

## MODIFIED Requirements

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
