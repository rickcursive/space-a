# Spec Delta

## ADDED Requirements

### Requirement: Escape menu is drawn on the canvas
The escape menu SHALL be drawn on the same canvas in the pixel-art style and bitmap font as the other screens: the frozen world and its HUD SHALL remain drawn first behind a dim overlay, and a centered panel SHALL show the `MENU` title and the `RESUME` and `QUIT TO TITLE` buttons as canvas buttons. No DOM controls SHALL be added, and the panel SHALL adapt to the logical buffer size on window resize.

#### Scenario: Escape menu drawn over the frozen world
- **WHEN** the escape menu is open
- **THEN** the frozen world and HUD are drawn first, a dim overlay is drawn over them, and the centered `MENU` panel with its two buttons is drawn above

#### Scenario: Escape menu buttons are hit-testable
- **WHEN** the escape menu is open and the player clicks the `RESUME` or `QUIT TO TITLE` button
- **THEN** that button's action is sent to the game and no tile or HUD input is generated

#### Scenario: Escape menu adapts to the narrow layout
- **WHEN** the window width is below 720 px and the escape menu is open
- **THEN** the menu is drawn at the narrow logical size with buttons large enough to be tapped

## MODIFIED Requirements

### Requirement: Menu screens are drawn on the canvas
The title screen, the how-to-play panel, the end-of-run result screen, the station screen and the escape menu SHALL be drawn on the same canvas in the same pixel-art style and bitmap font as the HUD, with their buttons drawn as canvas buttons. No DOM controls SHALL be added for these screens, and they SHALL adapt to the logical buffer size on window resize.

#### Scenario: Title screen drawn on the canvas
- **WHEN** the title screen is shown
- **THEN** the `SPACE-A` title, `START` and `HOW TO PLAY` buttons are drawn on the canvas in the pixel-art style with no HTML controls visible

#### Scenario: Result screen drawn over the frozen world
- **WHEN** the result screen is shown
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered result panel with its buttons is drawn on the canvas above it

#### Scenario: Station screen drawn over the frozen world
- **WHEN** the station screen is shown
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, stat strip, upgrade rows and `REFUEL` and `UNDOCK` buttons is drawn on the canvas above it

#### Scenario: Escape menu drawn over the frozen world
- **WHEN** the escape menu is open
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered `MENU` panel with its `RESUME` and `QUIT TO TITLE` buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Canvas pointer routing to cockpit and world
Pointer events on the canvas SHALL be routed by screen region: over a HUD control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While the full map overlay is open, pointer input SHALL only reach the map: a click on the close button or outside the map panel closes the map and no world tile, HUD control or screen button is activated; hovering does not set a world tile. While a menu screen (title, help, result, station, escape menu) is shown, pointer input SHALL only reach that screen's controls. While the starting dialogue or a tutorial cue dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control or world tile.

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
- **WHEN** the title, help, result, station or escape menu screen is shown and the player clicks or moves over the canvas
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

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel, result screen, station screen or escape menu is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world or HUD. Screen buttons SHALL carry an action id distinct from their visible label, and an activated button SHALL send its action id. Hover SHALL NOT highlight world tiles while a menu screen is shown.

#### Scenario: Clicking a title button activates it
- **WHEN** the title screen is shown and the player clicks the `START` or `HOW TO PLAY` button
- **THEN** that button's action is sent to the game and no tile input is generated

#### Scenario: Clicking outside menu buttons does nothing
- **WHEN** a menu screen is shown and the player clicks on the canvas outside any button
- **THEN** nothing happens and no world, HUD or tile action is triggered

#### Scenario: Pointer movement does not hover tiles on a menu screen
- **WHEN** a menu screen is shown and the mouse moves over the canvas
- **THEN** no tile becomes hovered

#### Scenario: Clicking a station button activates it
- **WHEN** the station screen is shown and the player clicks an enabled `REFUEL` or `UNDOCK` button
- **THEN** that station action is sent to the game and no tile input is generated

#### Scenario: Clicking a station upgrade buy button activates it
- **WHEN** the station screen is shown and the player clicks an enabled upgrade buy button
- **THEN** that upgrade track's buy action is sent to the game and no tile input is generated

#### Scenario: Clicking an escape menu button activates it
- **WHEN** the escape menu is open and the player clicks the `RESUME` or `QUIT TO TITLE` button
- **THEN** that button's action is sent to the game and no tile, HUD or map input is generated

### Requirement: Map keyboard shortcuts
The keyboard SHALL map `M` to the map toggle and `Escape` to the modal-close and escape-menu actions, in addition to the existing ability and submit shortcuts. `Escape` SHALL close an open escape menu or map first, dismiss a showing dialogue box, and otherwise open the escape menu on the playing screen when no turn is executing; `M` and `Escape` SHALL leave the game state unchanged apart from those actions.

#### Scenario: M key toggles the map
- **WHEN** the game is playing and the player presses `M`
- **THEN** the map opens, and pressing `M` again closes it

#### Scenario: Escape closes the open map
- **WHEN** the full map is open and the player presses `Escape`
- **THEN** the map closes

#### Scenario: Escape with the map closed does nothing
- **WHEN** the map is closed, a turn is executing (or a tutorial cue is blinking) and the player presses `Escape` on the playing screen
- **THEN** the game state, queue, hover and screens are unchanged and no escape menu opens

#### Scenario: Escape opens the menu when the map and dialogue are closed
- **WHEN** the game is playing with no map, dialogue, cue blink or execution active and the player presses `Escape`
- **THEN** the escape menu opens and the game state is unchanged apart from the menu
