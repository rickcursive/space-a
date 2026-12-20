## ADDED Requirements

### Requirement: Tile kinds are visually distinct
Each revealed world tile SHALL be drawn so its kind is recognizable from its shape and colour, not only its flat fill. Debris SHALL be rendered as a jagged rock cluster with a notched silhouette, a dark base, and light/dark tones plus an outline, and SHALL vary between a small number of rock variants chosen from the tile's world coordinate so adjacent debris does not look identical. Debris SHALL NOT be drawn as a plain flat-coloured square that resembles an overlay highlight.

#### Scenario: Debris reads as a rock
- **WHEN** a debris tile is revealed on the canvas
- **THEN** it is drawn as a rock cluster with a notched silhouette and shading, distinct from an empty tile and from any path highlight

#### Scenario: Debris variants vary by position
- **WHEN** several debris tiles are revealed next to each other
- **THEN** the rock variant is chosen deterministically from each tile's world coordinate, so neighbouring rocks are not all identical

### Requirement: Path preview is drawn as arrows
While interactive mode is on, the committed queue path SHALL be drawn as directional arrows on each traversed tile over a faint tile tint, using a bright solid colour, and the hovered extension path SHALL be drawn as directional arrows in a dimmer style. Each arrow SHALL point in the direction the ship moves to enter that tile. Path arrows SHALL NOT use a flat filled square that can be confused with a debris tile. Overlays SHALL stay positioned relative to the camera tile.

#### Scenario: Committed path shows solid arrows
- **WHEN** interactive mode is on and the queue contains moves
- **THEN** each committed move's destination tile shows a faint tint and a bright arrow pointing in the move direction

#### Scenario: Hover path shows dim arrows
- **WHEN** the player hovers a reachable tile
- **THEN** the extra moves needed to reach it show dimmer arrows, visually distinct from the committed arrows

#### Scenario: Arrows are not confused with debris
- **WHEN** a committed or hovered path passes beside a revealed debris tile
- **THEN** the path reads as arrows over a tint and the debris reads as a rock, with no shared flat-square fill
