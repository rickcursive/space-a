# Spec Delta

## MODIFIED Requirements

### Requirement: Canvas pointer routing to cockpit and world
Pointer events on the canvas SHALL be routed by screen region: over a HUD control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While the full map overlay is open, pointer input SHALL only reach the map: a click on the close button or outside the map panel closes the map and no world tile, HUD control or screen button is activated; hovering does not set a world tile. While a menu screen (title, help, result, station) is shown, pointer input SHALL only reach that screen's controls. While the starting dialogue or a tutorial cue dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control or world tile.

#### Scenario: Pointer over the HUD does not tap a tile
- **WHEN** the player clicks on the HUD bar outside any control
- **THEN** no tile is tapped and the hovered tile is cleared

#### Scenario: Pointer over the world behaves as tile input
- **WHEN** the player moves or clicks over a tile in the world area
- **THEN** the event is handled as tile hover or tile tap using the tile under the pointer

#### Scenario: HUD control clicks are not tile taps
- **WHEN** the player clicks an ability slot, Undo or Submit in the HUD
- **THEN** that control's action is sent and no tile tap is processed

#### Scenario: Menu screens take all pointer input
- **WHEN** the title, help, result or station screen is shown and the player clicks or moves over the canvas
- **THEN** only that screen's buttons respond and the world and HUD receive no input

#### Scenario: Dialogue takes all pointer clicks
- **WHEN** the starting dialogue or a tutorial cue dialogue is active and the player clicks anywhere on the canvas, over the world or the HUD bar
- **THEN** the click is handled as a dialogue advance and no HUD action, tile tap or tile hover is generated

#### Scenario: Minimap takes pointer input instead of the world
- **WHEN** the player points at or clicks the minimap region in the world area
- **THEN** no world tile is hovered or tapped, and a click opens the full map when it is allowed and does nothing otherwise

#### Scenario: Open map overlay takes all pointer input
- **WHEN** the full map overlay is open and the player moves or clicks anywhere on the canvas
- **THEN** hovering does not set a world tile, and a click closes the map only when it lands on the close button or outside the map panel, with no world tile, HUD control or screen button activated

## ADDED Requirements

### Requirement: Minimap and map overlay are drawn on the canvas
The world area SHALL draw the minimap over the world tiles in its top-right corner, as a square panel with a border and the minimap tile grid, ship marker and view-window outline. When the full map is open, the canvas SHALL draw a dim overlay over the world, the map panel with its tile grid, ship marker and title, and a `CLOSE` button, in the same pixel-art style and bitmap font as the HUD. Neither the minimap nor the map overlay SHALL change the HUD bar layout or be drawn below the HUD bar.

#### Scenario: Minimap is drawn in the world area
- **WHEN** the world is drawn on any screen that draws it
- **THEN** the minimap panel is drawn in the top-right corner of the world area above the HUD bar, with its border, tile grid, ship marker and view-window outline

#### Scenario: Map overlay is drawn above the world
- **WHEN** the full map is open
- **THEN** the world is dimmed, the map panel with its tile grid and ship marker is drawn centred in the world area, and the `CLOSE` button is drawn on the panel

#### Scenario: HUD bar is unchanged
- **WHEN** the minimap or the map overlay is drawn
- **THEN** the HUD bar keeps its normal height and controls and the minimap and map overlay stay above the HUD bar

#### Scenario: Minimap adapts to the narrow layout
- **WHEN** the window width is below 720 px and the world is drawn
- **THEN** the minimap is still drawn inside the world area above the HUD bar without covering the HUD controls

### Requirement: Map keyboard shortcuts
The keyboard SHALL map `M` to the map toggle and `Escape` to closing the map, in addition to the existing ability and submit shortcuts. `Escape` SHALL be ignored when the map is closed; `M` and `Escape` SHALL leave the game state unchanged apart from opening or closing the map.

#### Scenario: M key toggles the map
- **WHEN** the game is playing and the player presses `M`
- **THEN** the map opens, and pressing `M` again closes it

#### Scenario: Escape closes the open map
- **WHEN** the full map is open and the player presses `Escape`
- **THEN** the map closes

#### Scenario: Escape with the map closed does nothing
- **WHEN** the map is closed and the player presses `Escape`
- **THEN** the game state, queue, hover and screens are unchanged
