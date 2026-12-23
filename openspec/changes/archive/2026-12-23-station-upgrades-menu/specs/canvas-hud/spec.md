# Spec Delta

## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the salvage parts held, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, and a prominent red Submit button. The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. The queue slots, remaining slot count and reachable budget SHALL follow the ship's current action limit (base 4 plus any action slots upgrade). In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, salvage part gained or spent, queued action, turn resolved, status change, upgrade bought)
- **THEN** the HUD reflects the new fuel, oxygen, their maxima, salvage parts, turn, status, queue and remaining slots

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
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, salvage parts, turn, queue, ability bar and Submit button

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, salvage parts, turn, queue, ability slots, Undo and Submit controls again

### Requirement: Resource gauges show tank fill
The fuel and oxygen gauges SHALL fill proportionally to the ship's current resource against its current maximum (the starting amount raised by owned tank upgrades), so a partially depleted tank always shows a partially filled gauge regardless of tank size. The numeric value SHALL still be drawn beside each gauge.

#### Scenario: Half-full tank shows a half-filled gauge
- **WHEN** a resource is at half of its current maximum
- **THEN** its gauge is filled about half way

#### Scenario: Full tank fills the gauge
- **WHEN** a resource is at or above its current maximum
- **THEN** its gauge is completely filled

#### Scenario: Empty tank empties the gauge
- **WHEN** a resource is zero
- **THEN** its gauge has no filled cells

#### Scenario: Upgraded tank rescales the gauge
- **WHEN** a fuel tank upgrade raises maximum fuel from 42 to 46 while current fuel is 30
- **THEN** the fuel gauge is drawn filled proportionally to 30 of 46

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
- **THEN** the frozen world is drawn first, a dim overlay is drawn over it, and the centered station panel with its `STATION` title, stat strip, upgrade rows and `REFUEL`, `UNDOCK` and `END RUN` buttons is drawn on the canvas above it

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
- **WHEN** the station screen is shown and the player clicks an enabled `REFUEL`, `UNDOCK` or `END RUN` button
- **THEN** that station action is sent to the game and no tile input is generated

#### Scenario: Clicking a station upgrade buy button activates it
- **WHEN** the station screen is shown and the player clicks an enabled upgrade buy button
- **THEN** that upgrade track's buy action is sent to the game and no tile input is generated

## ADDED Requirements

### Requirement: Station menu fits any window without scrolling
The station screen SHALL lay out its full content (stat strip, upgrade rows and footer buttons) inside the logical buffer at every window size without scrolling or clipping. When the preferred layout is taller than the buffer, the layout SHALL progressively reduce spacing, button height and detail (such as collapsing the next-effect text into the row label and wrapping the footer onto two rows), so every control remains inside the panel and hit-testable.

#### Scenario: Station panel fits a short window
- **WHEN** the station screen is drawn in a small or short window where the preferred layout would exceed the logical height
- **THEN** the whole panel, including all three upgrade rows and the `REFUEL`, `UNDOCK` and `END RUN` buttons, is drawn inside the canvas with no control cut off or off-screen

#### Scenario: Station controls stay tappable after fitting
- **WHEN** the station screen is fitted to a narrow or short window
- **THEN** each upgrade buy button and footer button keeps a tappable height and its drawn rectangle matches its hit-test area

#### Scenario: Station screen has no scrollbar or scroll input
- **WHEN** the station screen is shown at any window size
- **THEN** no scrollbar is drawn and no pointer or key input scrolls the station menu
