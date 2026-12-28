# Spec Delta

## MODIFIED Requirements

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the scrap held, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, a prominent red Submit button, and two icon-only cockpit tabs on its top edge: a spaceship tab (ship view) and a wrench tab (build view). The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. The queue slots, remaining slot count and reachable budget SHALL follow the ship's current action limit (base 4 plus any action slots upgrade). In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden. While the build view is active the ability slot row SHALL be replaced by the builder HUD's part catalogue row and controls as defined by the freighter-build capability.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, scrap gained or spent, queued action, turn resolved, status change, upgrade bought)
- **THEN** the HUD reflects the new fuel, oxygen, their maxima, scrap, turn, status, queue and remaining slots

#### Scenario: HUD shows the ability bar and round red Submit button
- **WHEN** the playing HUD is drawn
- **THEN** the ability slots `1` to `4` are drawn with slot `1` showing the Scan icon, the Submit button is drawn as a round red button with a submit arrow symbol instead of text, and the Undo button sits beside the queue slots

#### Scenario: HUD shows the BUILD control
- **WHEN** the playing cockpit HUD is drawn
- **THEN** the build view is offered as a wrench tab on the HUD's top edge, enabled when the queue is empty, nothing is executing, the dialogue is finished and the tutorial is not running, and drawn dimmed otherwise

#### Scenario: HUD shows the cockpit tabs
- **WHEN** the playing cockpit HUD is drawn
- **THEN** two icon-only tabs sit on the HUD's top edge, centred on the canvas, straddling the border between the world and the HUD bar: the spaceship tab with a red rocket icon and the wrench tab with a wrench icon, no text labels

#### Scenario: Tabs stay centred regardless of HUD content
- **WHEN** the cockpit HUD content changes width (resource counts grow, the queue grows, the build catalogue replaces the ability slots)
- **THEN** the tab strip stays centred on the canvas and does not move

#### Scenario: Active tab attaches to the bar and the inactive tab is dimmed
- **WHEN** the cockpit HUD is drawn in the ship view
- **THEN** the spaceship tab shares the HUD bar background and accent border and reads as attached to the bar, while the wrench tab is drawn dimmed, outlined and one pixel lower

#### Scenario: Build tab is dimmed when build is unavailable
- **WHEN** the queue holds at least one action, a turn is executing, the tutorial is running or the starting dialogue is active
- **THEN** the wrench tab is drawn dimmed and activating it does not change the cockpit view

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
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, scrap, turn, queue, ability bar, Submit button and cockpit tabs

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, scrap, turn, queue, ability slots, Undo and Submit controls and the cockpit tabs again

### Requirement: Canvas pointer routing to cockpit and world
Pointer events on the canvas SHALL be routed by screen region: over a HUD control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. A click on a cockpit tab SHALL activate that tab even where the tab overhangs the world area above the HUD bar, and the rest of the world area stays tile input. While the full map overlay is open, pointer input SHALL only reach the map: a click on the close button or outside the map panel closes the map and no world tile, HUD control or screen button is activated; hovering does not set a world tile. While a menu screen (title, help, result, station, escape menu) is shown, pointer input SHALL only reach that screen's controls. While the starting dialogue or a tutorial cue dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control or world tile.

#### Scenario: Pointer over the HUD does not tap a tile
- **WHEN** the player clicks on the HUD bar outside any control
- **THEN** no tile is tapped and the hovered tile is cleared

#### Scenario: Pointer over the world behaves as tile input
- **WHEN** the player moves or clicks over a tile in the world area
- **THEN** the event is handled as tile hover or tile tap using the tile under the pointer

#### Scenario: HUD control clicks are not tile taps
- **WHEN** the player clicks an ability slot, Undo or Submit in the HUD
- **THEN** that control's action is sent and no tile tap is processed

#### Scenario: Tab clicks are not tile taps
- **WHEN** the player clicks a cockpit tab, including on the part of the tab that overhangs the world area
- **THEN** the tab action is sent and no tile tap or tile placement is processed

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

### Requirement: Build mode replaces the cockpit HUD with the builder HUD
While build mode is active the HUD bar SHALL draw the builder HUD defined by the freighter-build capability in place of the ability slot row, and pointer events over the builder HUD controls SHALL route to the matching builder actions (catalogue part selection, Submit, cockpit tab activation) without tapping world tiles. Tile taps in build mode SHALL place the armed part instead of appending a movement path.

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
