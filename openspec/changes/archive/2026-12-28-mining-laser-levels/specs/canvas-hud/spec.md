# Spec Delta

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
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, header scrap wallet, fuel and oxygen rows, action slots row, scanner row, mining laser row, and `REFUEL` and `UNDOCK` buttons is drawn on the canvas above it

#### Scenario: Escape menu drawn over the frozen world
- **WHEN** the escape menu is open
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered `MENU` panel with its `RESUME` and `QUIT TO TITLE` buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Station menu fits any window without scrolling
The station screen SHALL lay out its full content (header wallet, fuel and oxygen rows, action slots row, scanner row, mining laser row and footer buttons) inside the logical buffer at every window size without scrolling or clipping. When the preferred layout is taller or wider than the buffer, the layout SHALL progressively reduce spacing, gauge cells and button height, and wrap the footer onto two rows, so every control remains inside the panel and hit-testable.

#### Scenario: Station panel fits a short window
- **WHEN** the station screen is drawn in a small or short window where the preferred layout would exceed the logical height
- **THEN** the whole panel, including the fuel and oxygen rows, the action slots row, the scanner row, the mining laser row and the `REFUEL` and `UNDOCK` buttons, is drawn inside the canvas with no control cut off or off-screen

#### Scenario: Station controls stay tappable after fitting
- **WHEN** the station screen is fitted to a narrow or short window
- **THEN** each upgrade row's buy area and the footer buttons keep a tappable height and their drawn rectangle matches its hit-test area

#### Scenario: Station screen has no scrollbar or scroll input
- **WHEN** the station screen is shown at any window size
- **THEN** no scrollbar is drawn and no pointer or key input scrolls the station menu
