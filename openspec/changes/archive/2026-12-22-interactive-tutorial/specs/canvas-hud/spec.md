# Spec Delta

## ADDED Requirements

### Requirement: Tutorial overlay drawn on the canvas
While a tutorial step is active during play, the canvas SHALL draw the tutorial overlay in the HUD's pixel-art style above the world and HUD, with no DOM controls: a highlight outline around the highlighted HUD control or world tile (blinking border for the Scan slot, guided path tile and cockpit cues), and the tutorial's explanation text in the existing dialogue box. No overlay SHALL be drawn while the title, help or result screen is shown.

#### Scenario: HUD control highlight
- **WHEN** a tutorial step highlights the Scan slot, the Submit button, the queue bar or a resource bar
- **THEN** that cockpit control is outlined in the highlight style and the highlighted control blinks when the step asks for it

#### Scenario: Submit button is a big round red button
- **WHEN** the cockpit is drawn
- **THEN** the Submit button is a round red button two rows tall on the right side of the cockpit, spanning the ability row and the queue row, and its click hit area is its bounding square

#### Scenario: World tile highlight
- **WHEN** a tutorial step highlights the next guided path tile or the eligible unseen scan tiles
- **THEN** each highlighted world tile is outlined at its camera-relative screen position, with the path tile's border blinking over time and no arrow drawn on it

#### Scenario: No overlay on screens
- **WHEN** the title, help or result screen is shown
- **THEN** no tutorial highlight is drawn

### Requirement: Tutorial blink is driven by the frame clock
The tutorial's blinking highlight SHALL be driven by the frame clock and the game SHALL keep requesting frames while a tutorial step with a blink is shown.

#### Scenario: Blink toggles over time
- **WHEN** the Scan slot step is shown and frames advance
- **THEN** the Scan slot's blinking border alternates between visible and hidden over time

### Requirement: Cockpit dims around the highlighted control
When a tutorial cue is active the canvas SHALL dim the whole frame except the highlighted cockpit control (queue bar, O2 bar, fuel bar or Submit button), keeping that control bright, and SHALL draw the cue's outline blinking for 3 seconds before the explanation appears in the dialogue box.

#### Scenario: Dimming leaves the control bright
- **WHEN** a cue is active on the queue bar, O2 bar, fuel bar or Submit button
- **THEN** everything except that control is dimmed and the control itself is drawn undimmed and outlined

#### Scenario: Cue ends when the dialogue closes
- **WHEN** the player dismisses the cue's dialogue
- **THEN** the dimming disappears and the tutorial view returns with the revealed cockpit parts

## MODIFIED Requirements

### Requirement: Canvas pointer routing to cockpit and world
Pointer events on the canvas SHALL be routed by screen region: over a HUD control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While a menu screen (title, help, result, station) is shown, pointer input SHALL only reach that screen's controls. While the starting dialogue or a tutorial cue dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control or world tile.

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

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel, result screen or station screen is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world or HUD. Hover SHALL NOT highlight world tiles while a menu screen is shown.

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
