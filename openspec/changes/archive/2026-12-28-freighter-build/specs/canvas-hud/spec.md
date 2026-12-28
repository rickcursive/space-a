## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the scrap held, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, a `BUILD` control and a prominent red Submit button. The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. The queue slots, remaining slot count and reachable budget SHALL follow the ship's current action limit (base 4 plus any action slots upgrade). In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden. While build mode is active the ability slot row SHALL be replaced by the builder HUD's part catalogue row and controls as defined by the freighter-build capability.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, scrap gained or spent, queued action, turn resolved, status change, upgrade bought)
- **THEN** the HUD reflects the new fuel, oxygen, their maxima, scrap, turn, status, queue and remaining slots

#### Scenario: HUD shows the ability bar and round red Submit button
- **WHEN** the playing HUD is drawn
- **THEN** the ability slots `1` to `4` are drawn with slot `1` showing the Scan icon, the Submit button is drawn as a round red button with a submit arrow symbol instead of text, and the Undo button sits beside the queue slots

#### Scenario: HUD shows the BUILD control
- **WHEN** the playing cockpit HUD is drawn
- **THEN** a `BUILD` control is drawn in the HUD, enabled when the queue is empty, nothing is executing, the dialogue is finished and the tutorial is not running, and drawn disabled otherwise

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
- **THEN** the HUD bar draws the normal fuel, oxygen, scrap, turn, queue, ability slots, Undo, Submit and BUILD controls again

## ADDED Requirements

### Requirement: Build mode replaces the cockpit HUD with the builder HUD
While build mode is active the HUD bar SHALL draw the builder HUD defined by the freighter-build capability in place of the ability slot row, and pointer events over the builder HUD controls SHALL route to the matching builder actions (`BUILD` entry and exit, catalogue part selection, Submit, Exit) without tapping world tiles. Tile taps in build mode SHALL place the armed part instead of appending a movement path.

#### Scenario: Builder HUD replaces the ability slots
- **WHEN** build mode is active and the HUD bar is drawn
- **THEN** the builder HUD is drawn in place of the ability slot row and the world above the HUD is unchanged

#### Scenario: Builder HUD clicks do not tap tiles
- **WHEN** build mode is active and the player clicks a builder HUD control
- **THEN** that control's builder action is sent and no world tile placement is processed

#### Scenario: Tile taps in build mode place parts
- **WHEN** build mode is active with an armed part kind and the player clicks a world tile
- **THEN** the tile tap is handled as a part placement and no movement path is queued

#### Scenario: Keyboard shortcuts in build mode
- **WHEN** build mode is active and the player presses `1` to `4` or `Space`
- **THEN** the matching catalogue part is selected or the turn is submitted through the same path as the builder HUD controls

### Requirement: Keyboard and map shortcuts during build mode
While build mode is active, keys `1` to `4` SHALL select catalogue part kinds and `Space` SHALL submit the turn; `M` and the minimap tap SHALL keep opening and closing the full map.

#### Scenario: M opens the map during build mode
- **WHEN** build mode is active and the player presses `M` or taps the minimap
- **THEN** the full map overlay opens and the armed part kind is unchanged
