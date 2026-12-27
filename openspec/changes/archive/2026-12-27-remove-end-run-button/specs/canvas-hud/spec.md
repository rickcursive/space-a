# Spec Delta

## MODIFIED Requirements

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
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, stat strip, upgrade rows and `REFUEL` and `UNDOCK` buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel, result screen or station screen is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world or HUD. Screen buttons SHALL carry an action id distinct from their visible label, and an activated button SHALL send its action id. Hover SHALL NOT highlight world tiles while a menu screen is shown.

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

### Requirement: Station menu fits any window without scrolling
The station screen SHALL lay out its full content (stat strip, upgrade rows and footer buttons) inside the logical buffer at every window size without scrolling or clipping. When the preferred layout is taller than the buffer, the layout SHALL progressively reduce spacing, button height and detail (such as collapsing the next-effect text into the row label and wrapping the footer onto two rows), so every control remains inside the panel and hit-testable.

#### Scenario: Station panel fits a short window
- **WHEN** the station screen is drawn in a small or short window where the preferred layout would exceed the logical height
- **THEN** the whole panel, including all three upgrade rows and the `REFUEL` and `UNDOCK` buttons, is drawn inside the canvas with no control cut off or off-screen

#### Scenario: Station controls stay tappable after fitting
- **WHEN** the station screen is fitted to a narrow or short window
- **THEN** each upgrade buy button and footer button keeps a tappable height and its drawn rectangle matches its hit-test area

#### Scenario: Station screen has no scrollbar or scroll input
- **WHEN** the station screen is shown at any window size
- **THEN** no scrollbar is drawn and no pointer or key input scrolls the station menu
