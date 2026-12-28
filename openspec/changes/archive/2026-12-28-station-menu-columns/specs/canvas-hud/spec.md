# Spec Delta

## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the scrap held, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, and a prominent red Submit button. The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. The queue slots, remaining slot count and reachable budget SHALL follow the ship's current action limit (base 4 plus any action slots upgrade). In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, scrap gained or spent, queued action, turn resolved, status change, upgrade bought)
- **THEN** the HUD reflects the new fuel, oxygen, their maxima, scrap, turn, status, queue and remaining slots

#### Scenario: HUD shows the ability bar and round red Submit button
- **WHEN** the playing HUD is drawn
- **THEN** the ability slots `1` to `4` are drawn with slot `1` showing the Scan icon, the Submit button is drawn as a round red button with a submit arrow symbol instead of text, and the Undo button sits beside the queue slots

#### Scenario: HUD shows upgraded queue slots
- **WHEN** the ship's action limit is 5 or 6 because of action slots upgrades
- **THEN** the HUD queue draws 5 or 6 slots respectively and the remaining slot count matches the upgraded limit

#### Scenario: Status is visible when the game ends
- **WHEN** the game status becomes lost
- **THEN** the HUD displays the corresponding end status text

#### Scenario: Narrow layout uses larger touch controls
- **WHEN** the window width is below 720 px
- **THEN** the HUD bar is 88 logical px tall and its ability slots, Undo and Submit buttons are 24 logical px tall, wrapping onto another row if they do not fit the width

#### Scenario: Dialogue replaces the HUD controls
- **WHEN** the starting dialogue is active
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, scrap, turn, queue, ability bar and Submit button

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, scrap, turn, queue, ability slots, Undo and Submit controls again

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
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, header scrap wallet, fuel and oxygen rows, action slots row, scanner row, and `REFUEL` and `UNDOCK` buttons is drawn on the canvas above it

#### Scenario: Escape menu drawn over the frozen world
- **WHEN** the escape menu is open
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered `MENU` panel with its `RESUME` and `QUIT TO TITLE` buttons is drawn on the canvas above it

#### Scenario: Narrow windows still show the menu screens
- **WHEN** the window width is below 720 px and a menu screen is shown
- **THEN** the menu screen is drawn at the narrow logical size with its buttons large enough to be tapped

### Requirement: Station menu fits any window without scrolling
The station screen SHALL lay out its full content (header wallet, fuel and oxygen rows, action slots row, scanner row and footer buttons) inside the logical buffer at every window size without scrolling or clipping. When the preferred layout is taller or wider than the buffer, the layout SHALL progressively reduce spacing, gauge cells and button height, and wrap the footer onto two rows, so every control remains inside the panel and hit-testable.

#### Scenario: Station panel fits a short window
- **WHEN** the station screen is drawn in a small or short window where the preferred layout would exceed the logical height
- **THEN** the whole panel, including the fuel and oxygen rows, the action slots row, the scanner row and the `REFUEL` and `UNDOCK` buttons, is drawn inside the canvas with no control cut off or off-screen

#### Scenario: Station controls stay tappable after fitting
- **WHEN** the station screen is fitted to a narrow or short window
- **THEN** each upgrade row's buy area and the footer buttons keep a tappable height and their drawn rectangle matches their hit-test area

#### Scenario: Station screen has no scrollbar or scroll input
- **WHEN** the station screen is shown at any window size
- **THEN** no scrollbar is drawn and no pointer or key input scrolls the station menu
