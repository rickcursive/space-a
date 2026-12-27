# Spec Delta

## MODIFIED Requirements

### Requirement: Minimap shows a fog-honest window around the camera
The minimap SHALL show a fixed 25x25-tile window centred on the camera tile, drawn with the same fog-honest tile codes as the world view: tiles outside the known set SHALL be drawn as unseen space, and known tiles SHALL show their kind (empty, debris, mineable debris, ice, station). It SHALL mark the ship tile with the heading-facing rocket sprite and outline the current view window.

#### Scenario: Unseen tiles are blank on the minimap
- **WHEN** the minimap is drawn for a new run
- **THEN** every tile in its window outside the known set is drawn as unseen space, with no kind, debris variant or station shown

#### Scenario: Known tiles show their kind
- **WHEN** a tile in the minimap window is in the known set
- **THEN** the minimap draws it as its kind: empty, debris, mineable debris, ice or station, distinct from unseen space and from each other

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

## ADDED Requirements

### Requirement: Full map shows all known tiles with mining
The full map SHALL be drawn over the canvas on demand and SHALL show the bounding box of every known tile, using the same fog-honest tile codes as the world view, the ship's heading-facing rocket marker at its tile and a map panel with a close button. Tiles outside the known set SHALL NOT be drawn as any kind.

#### Scenario: Map shows the explored bounding box
- **WHEN** the full map is opened
- **THEN** every known tile appears at its relative world coordinate inside the explored bounding box and no tile outside the known set is drawn as a kind

#### Scenario: Map grows as more tiles become known
- **WHEN** a scan or a move adds tiles to the known set and the map is reopened
- **THEN** the bounding box includes the newly known tiles and the map is laid out to fit them

#### Scenario: Mined-out tile shows as empty
- **WHEN** a known mineable tile has been exhausted by mining
- **THEN** the map draws it as an empty tile, matching the world view

#### Scenario: Station follows fog on the full map
- **WHEN** the station glides to a footprint that is not in the known set
- **THEN** the full map draws no station at the new footprint or the old footprint, and draws the station only on footprint tiles that are known

#### Scenario: Ship is marked on the map
- **WHEN** the full map is open
- **THEN** the ship's tile is marked distinctly with the rocket sprite rotated to the ship's heading, distinct from every tile kind

## REMOVED Requirements

### Requirement: Full map shows all known tiles
**Reason**: The "Collected salvage shows as empty" scenario refers to salvage tiles that no longer exist; mining exhaustion replaces pickup collection.
**Migration**: Use `Full map shows all known tiles with mining` in this delta.
