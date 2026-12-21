# Spec Delta

## ADDED Requirements

### Requirement: Static world tile layer cached across frames
The world tile grid SHALL be rendered into a reusable offscreen layer and
SHALL be re-rasterized only when the visible tile content, camera fraction,
tile size or viewport dimensions change. Per-frame draws SHALL composite that
layer and draw the interactive overlays, ship, cues, HUD, tile menu and screens
on top, so the visible result matches a full repaint.

#### Scenario: Idle frames reuse the tile layer
- **WHEN** several frames are drawn during execution without the tiles, camera or viewport changing
- **THEN** the world tiles are not re-rasterized on those frames, while overlays, ship, cues and HUD are drawn each frame

#### Scenario: Tile layer updates on change
- **WHEN** the camera pans, the viewport is resized, or a tile is revealed or collected
- **THEN** the tile layer is re-rendered before compositing

#### Scenario: Overlay changes reuse the tile layer
- **WHEN** the hovered tile or queue path changes while interactive mode is on
- **THEN** the overlays are redrawn over the cached tile layer without re-rasterizing the tiles

#### Scenario: Output matches a full repaint
- **WHEN** any frame is drawn from the cached tile layer
- **THEN** the visible world tiles, overlays, ship, cues and HUD appear as a full repaint would show them

### Requirement: World and per-frame draw payloads are separate
The draw data SHALL describe the static world (dimensions, camera fraction and
a compact tile grid) separately from the per-frame visual state (overlays,
ship, cues, HUD, dialogue, menu and screens). The tile grid SHALL be sent as a
compact encoded string rather than one record per tile, so a frame update does
not carry per-tile records.

#### Scenario: Tile grid is compact
- **WHEN** the draw payload is produced for any viewport
- **THEN** the tile grid is a fixed-width encoded string whose length matches the visible tile count, not a list of per-tile records

#### Scenario: Frame-only change leaves the world unchanged
- **WHEN** only the ship position, a cue or the HUD changes
- **THEN** the world part still describes the same tiles and camera, and the renderer reuses the cached tile layer

#### Scenario: World change is reflected
- **WHEN** a tile is revealed or collected, or the camera or viewport changes
- **THEN** the world part describes the new tiles or camera and the renderer re-renders the tile layer
