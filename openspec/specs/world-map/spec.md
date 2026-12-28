# world-map Specification

## Purpose

Defines the fog-honest minimap and full map views: which tiles they show, how the station and ship are marked, how map cells fit the world area, and how the map is opened and closed.

## Requirements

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

### Requirement: Map cells fit the world area
The full map SHALL use square integer logical-pixel cells, choosing the largest cell size from 1 to 4 logical pixels that fits the explored bounding box plus a 4 logical px margin inside the world area above the HUD bar. When even 1 logical px per tile does not fit, the map SHALL stay centred on the ship tile and clip the known tiles to the world area.

#### Scenario: Small explored area uses larger cells
- **WHEN** the explored bounding box fits the world area at 4 logical px per tile
- **THEN** the map draws cells of 4 logical px per tile

#### Scenario: Cell size shrinks as the explored area grows
- **WHEN** the explored bounding box is too large for 4 logical px per tile but fits at 3, 2 or 1 logical px per tile
- **THEN** the map uses the largest of those sizes that fits with the 4 logical px margin

#### Scenario: Very large explored area is clipped
- **WHEN** the explored bounding box does not fit the world area even at 1 logical px per tile
- **THEN** the map stays centred on the ship tile and draws only the known tiles that fall inside the world area

### Requirement: Map and world share fog-honest tile codes
The minimap, the full map and the world tile view SHALL derive tile visibility and kind from one shared fog-honest rule, so a tile that is known has the same kind in all three views and a tile that is unseen in the world is unseen in the map. No separate map visibility state SHALL be stored or saved. Known freighter parts placed by the player SHALL be part of the shared tile kinds and SHALL be drawn on the minimap and full map with a freighter part tile kind distinct from empty, debris, mineable debris, ice, station and unseen space.

#### Scenario: Known tile has the same kind everywhere
- **WHEN** a tile is in the known set
- **THEN** its world tile code, minimap code and full map code describe the same kind, with collected salvage as empty, the station on its footprint and placed freighter parts as freighter part tiles

#### Scenario: Unseen tile stays unseen everywhere
- **WHEN** a tile is not in the known set
- **THEN** it is unseen in the world view, the minimap and the full map

#### Scenario: Map state is not persisted
- **WHEN** a run is saved and restored
- **THEN** the saved data contains no map data and the restored map reflects the restored known, collected, station, cleared and placed freighter state

#### Scenario: Placed freighter parts show on both maps
- **WHEN** freighter parts have been placed on known tiles
- **THEN** the minimap and the full map draw each known placed part as a freighter part tile and no unseen tile is drawn as a part

### Requirement: Map opens from the minimap or the M key
While the game is playing, no dialogue is active, no turn is executing and the escape menu is closed, tapping the minimap or pressing `M` SHALL open the full map overlay. Opening the map SHALL NOT change the ship, queue, resources, turn, visibility or world state, SHALL NOT tick the world and SHALL be allowed during the tutorial. The minimap tap and `M` SHALL be ignored during a dialogue, while a turn is executing, while the escape menu is open and on the title, help, station and result screens.

#### Scenario: Tap the minimap opens the map
- **WHEN** the game is playing and the player clicks or taps the minimap
- **THEN** the full map overlay opens and no world tile is tapped, no path is queued and no HUD control is activated

#### Scenario: M opens the map
- **WHEN** the game is playing and the player presses `M`
- **THEN** the full map overlay opens

#### Scenario: Opening the map does not change the game
- **WHEN** the player opens the map while playing
- **THEN** ship, queue, fuel, oxygen, parts, turn, known tiles and status are unchanged

#### Scenario: Map is allowed during the tutorial
- **WHEN** a tutorial step is active and the player presses `M`
- **THEN** the full map overlay opens and the tutorial step, queue and cue are unchanged

#### Scenario: Map does not open during a dialogue or execution
- **WHEN** the starting dialogue is active or a turn is executing and the player taps the minimap or presses `M`
- **THEN** the map stays closed

#### Scenario: Map does not open while the escape menu is open
- **WHEN** the escape menu is open and the player taps the minimap or presses `M`
- **THEN** the map stays closed and the escape menu stays open

#### Scenario: Map key and minimap tap are ignored on other screens
- **WHEN** the title, help, station or result screen is shown and the player presses `M` or taps where the minimap would be
- **THEN** the map does not open and the screen state does not change

### Requirement: Full map closes
While the full map overlay is open, pressing `M` or `Escape` SHALL close it, and clicking or tapping the close button or anywhere outside the map panel SHALL close it. Closing the map SHALL NOT change game state. Starting a new run or leaving the playing screen SHALL close the map.

#### Scenario: M toggles the map closed
- **WHEN** the full map is open and the player presses `M`
- **THEN** the map closes and the game state is unchanged

#### Scenario: Escape closes the map
- **WHEN** the full map is open and the player presses `Escape`
- **THEN** the map closes

#### Scenario: Close button closes the map
- **WHEN** the full map is open and the player clicks or taps the close button
- **THEN** the map closes

#### Scenario: Tap outside the panel closes the map
- **WHEN** the full map is open and the player clicks or taps outside the map panel
- **THEN** the map closes and no world tile, HUD control or screen button is activated

#### Scenario: New run or screen change closes the map
- **WHEN** a new run starts or the screen leaves playing while the map is open
- **THEN** the map is closed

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
