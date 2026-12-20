# Spec Delta

## ADDED Requirements

### Requirement: Menu screens are drawn on the canvas
The title screen, the how-to-play panel and the end-of-run result screen SHALL be drawn on the same canvas in the same pixel-art style and bitmap font as the HUD, with their buttons drawn as canvas buttons. No DOM controls SHALL be added for these screens, and they SHALL adapt to the logical buffer size on window resize.

#### Scenario: Title screen drawn on the canvas
- **WHEN** the title screen is shown
- **THEN** the `SPACE-A` title, `START` and `HOW TO PLAY` buttons are drawn on the canvas in the pixel-art style with no HTML controls visible

#### Scenario: Result screen drawn over the frozen world
- **WHEN** the result screen is shown
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered result panel with its buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel or result screen is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world, HUD or tile menu. Hover SHALL NOT highlight world tiles while a menu screen is shown.

#### Scenario: Clicking a title button activates it
- **WHEN** the title screen is shown and the player clicks the `START` or `HOW TO PLAY` button
- **THEN** that button's action is sent to the game and no tile input is generated

#### Scenario: Clicking outside menu buttons does nothing
- **WHEN** a menu screen is shown and the player clicks on the canvas outside any button
- **THEN** nothing happens and no world, HUD or tile action is triggered

#### Scenario: Pointer movement does not hover tiles on a menu screen
- **WHEN** a menu screen is shown and the mouse moves over the canvas
- **THEN** no tile becomes hovered

## MODIFIED Requirements

### Requirement: Canvas hit-testing routes pointer input
Pointer events on the canvas SHALL be routed by screen region: over a HUD or menu control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While a menu screen (title, help, result) is shown, pointer input SHALL only reach that screen's controls as defined by the menu screen hit-testing requirement.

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
- **WHEN** the title, help or result screen is shown and the player clicks or moves over the canvas
- **THEN** only that screen's buttons respond and the world, HUD and tile menu receive no input
