# Spec Delta

## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the salvage parts held, the turn counter, the game status, the queued actions with remaining action slots, and the action buttons (North, East, South, West, Scan) plus Undo and Submit. Text SHALL be rendered with a pixel bitmap font. In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall buttons, wrapping to a second row when needed) so they are usable as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box: the revealed text of the current line, room for a second line, and a blinking prompt when the line is complete, in the same pixel font and bar height, with the normal HUD controls hidden until the dialogue ends.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, salvage part gained or spent, queued action, turn resolved, status change)
- **THEN** the HUD reflects the new fuel, oxygen, salvage parts, turn, status, queue and remaining slots

#### Scenario: Status is visible when the game ends
- **WHEN** the game status becomes lost
- **THEN** the HUD displays the corresponding end status text

#### Scenario: Narrow layout uses larger touch controls
- **WHEN** the window width is below 720 px
- **THEN** the HUD bar is 88 logical px tall and its buttons are 24 logical px tall, wrapping onto another row if they do not fit the width

#### Scenario: Dialogue replaces the HUD controls
- **WHEN** the starting dialogue is active
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, salvage parts, turn, queue and action buttons

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, salvage parts, turn, queue and action buttons again

### Requirement: Canvas hit-testing routes pointer input
Pointer events on the canvas SHALL be routed by screen region: over a HUD or menu control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While a menu screen (title, help, result, station) is shown, pointer input SHALL only reach that screen's controls as defined by the menu screen hit-testing requirement. While the starting dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control, menu or world tile.

#### Scenario: Pointer over the HUD does not tap a tile
- **WHEN** the player clicks on the HUD bar outside any control
- **THEN** no tile is tapped and the hovered tile is cleared

#### Scenario: Pointer over the world behaves as tile input
- **WHEN** the player moves or clicks over a tile in the world area
- **THEN** the event is handled as tile hover or tile tap using the tile under the pointer

#### Scenario: Menu control clicks are not tile taps
- **WHEN** the player clicks a button inside the open tile menu
- **THEN** the menu option is chosen and no tile tap is processed

#### Scenario: Menu screens take all pointer input
- **WHEN** the title, help, result or station screen is shown and the player clicks or moves over the canvas
- **THEN** only that screen's buttons respond and the world, HUD and tile menu receive no input

#### Scenario: Dialogue takes all pointer clicks
- **WHEN** the starting dialogue is active and the player clicks anywhere on the canvas, over the world or the HUD bar
- **THEN** the click is handled as a dialogue advance and no HUD action, tile tap or tile hover is generated

### Requirement: Menu screens are drawn on the canvas
The title screen, the how-to-play panel, the end-of-run result screen and the station screen SHALL be drawn on the same canvas in the same pixel-art style and bitmap font as the HUD, with their buttons drawn as canvas buttons. No DOM controls SHALL be added for these screens, and they SHALL adapt to the logical buffer size on window resize.

#### Scenario: Title screen drawn on the canvas
- **WHEN** the title screen is shown
- **THEN** the `SPACE-A` title, `START` and `HOW TO PLAY` buttons are drawn on the canvas in the pixel-art style with no HTML controls visible

#### Scenario: Result screen drawn over the frozen world
- **WHEN** the result screen is shown
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered result panel with its buttons is drawn on the canvas above it

#### Scenario: Station screen drawn over the frozen world
- **WHEN** the station screen is shown
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, stat lines and `REFUEL`, `UNDOCK` and `END RUN` buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel, result screen or station screen is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world, HUD or tile menu. Hover SHALL NOT highlight world tiles while a menu screen is shown.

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
- **WHEN** the station screen is shown and the player clicks an enabled `REFUEL`, `UNDOCK` or `END RUN` button
- **THEN** that station action is sent to the game and no tile input is generated
