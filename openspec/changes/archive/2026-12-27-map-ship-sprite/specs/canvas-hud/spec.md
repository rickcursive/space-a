# Spec Delta

## MODIFIED Requirements

### Requirement: Minimap and map overlay are drawn on the canvas
The world area SHALL draw the minimap over the world tiles in its top-right corner, as a square panel with a border, the minimap tile grid, a ship marker drawn as the heading-facing rocket sprite and a view-window outline. When the full map is open, the canvas SHALL draw a dim overlay over the world, the map panel with its tile grid, the heading-facing rocket ship marker and title, and a `CLOSE` button, in the same pixel-art style and bitmap font as the HUD. Neither the minimap nor the map overlay SHALL change the HUD bar layout or be drawn below the HUD bar.

#### Scenario: Minimap is drawn in the world area
- **WHEN** the world is drawn on any screen that draws it
- **THEN** the minimap panel is drawn in the top-right corner of the world area above the HUD bar, with its border, tile grid, rocket ship marker and view-window outline

#### Scenario: Ship marker on the maps is the rocket sprite
- **WHEN** the minimap or the map overlay draws the ship
- **THEN** the marker is the player's pixel-art rocket in its hull palette, rotated to the ship's heading, and distinct from the tile fills and the view-window outline

#### Scenario: Map overlay is drawn above the world
- **WHEN** the full map is open
- **THEN** the world is dimmed, the map panel with its tile grid and rocket ship marker is drawn centred in the world area, and the `CLOSE` button is drawn on the panel

#### Scenario: HUD bar is unchanged
- **WHEN** the minimap or the map overlay is drawn
- **THEN** the HUD bar keeps its normal height and controls and the minimap and map overlay stay above the HUD bar

#### Scenario: Minimap adapts to the narrow layout
- **WHEN** the window width is below 720 px and the world is drawn
- **THEN** the minimap is still drawn inside the world area above the HUD bar without covering the HUD controls
