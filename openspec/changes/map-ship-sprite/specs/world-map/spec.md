# Spec Delta

## MODIFIED Requirements

### Requirement: Minimap shows a fog-honest window around the camera
The minimap SHALL show a fixed 25x25-tile window centred on the camera tile, drawn with the same fog-honest tile codes as the world view: tiles outside the known set SHALL be drawn as unseen space, and known tiles SHALL show their kind (empty, debris, fuel, oxygen, station). It SHALL mark the ship tile with the heading-facing rocket sprite and outline the current view window.

#### Scenario: Unseen tiles are blank on the minimap
- **WHEN** the minimap is drawn for a new run
- **THEN** every tile in its window outside the known set is drawn as unseen space, with no kind, debris variant or station shown

#### Scenario: Known tiles show their kind
- **WHEN** a tile in the minimap window is in the known set
- **THEN** the minimap draws it as its kind: empty, debris, fuel, oxygen or station, distinct from unseen space and from each other

#### Scenario: Ship and view window are marked
- **WHEN** the minimap is drawn
- **THEN** the ship's tile is marked distinctly with the rocket sprite and the rectangle of tiles currently visible in the world area is outlined

#### Scenario: Ship marker shows the ship's heading
- **WHEN** the ship has turned to a move direction and the minimap is drawn
- **THEN** the minimap's ship marker is the rocket sprite rotated to that heading, distinct from every tile kind and from the view-window outline

#### Scenario: Minimap follows the camera
- **WHEN** the camera moves or the ship moves within the window
- **THEN** the minimap window re-centres on the camera tile and the ship and view-window markers move to their new positions

#### Scenario: Station follows fog on the minimap
- **WHEN** the station glides so that its new footprint is unseen
- **THEN** the minimap shows no station at the new footprint and none at the old footprint, until the footprint tiles become known

### Requirement: Full map shows all known tiles
The full map SHALL be drawn over the canvas on demand and SHALL show the bounding box of every known tile, using the same fog-honest tile codes as the world view, the ship's heading-facing rocket marker at its tile and a map panel with a close button. Tiles outside the known set SHALL NOT be drawn as any kind.

#### Scenario: Map shows the explored bounding box
- **WHEN** the full map is opened
- **THEN** every known tile appears at its relative world coordinate inside the explored bounding box and no tile outside the known set is drawn as a kind

#### Scenario: Map grows as more tiles become known
- **WHEN** a scan or a move adds tiles to the known set and the map is reopened
- **THEN** the bounding box includes the newly known tiles and the map is laid out to fit them

#### Scenario: Collected salvage shows as empty
- **WHEN** a known salvage tile has been collected
- **THEN** the map draws it as an empty tile, matching the world view

#### Scenario: Station follows fog on the full map
- **WHEN** the station glides to a footprint that is not in the known set
- **THEN** the full map draws no station at the new footprint or the old footprint, and draws the station only on footprint tiles that are known

#### Scenario: Ship is marked on the map
- **WHEN** the full map is open
- **THEN** the ship's tile is marked distinctly with the rocket sprite rotated to the ship's heading, distinct from every tile kind

## ADDED Requirements

### Requirement: Minimap clamps the ship marker when the ship is off the window
When the camera is panned so the ship's tile lies outside the minimap's 25x25-tile window, the minimap SHALL draw the ship marker on the panel edge on the side the ship lies, keeping the ship's coordinate on any axis that is still inside the window. It SHALL NOT hide the ship marker while the world view is drawn.

#### Scenario: Panned ship stays marked on the minimap edge
- **WHEN** the camera is panned far to the left of the ship and the minimap is drawn
- **THEN** the ship marker is drawn on the minimap's right edge in the ship's row instead of inside the window

#### Scenario: Off-axis clamp keeps the in-range row or column
- **WHEN** the ship is off the window in both axes and the minimap is drawn
- **THEN** the marker sits in the nearest corner cell of the minimap window on the side the ship lies

#### Scenario: In-window ship is marked on its own tile
- **WHEN** the ship's tile is inside the minimap window
- **THEN** the ship marker is drawn on the ship's own tile, not clamped to an edge
