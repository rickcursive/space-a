# Spec Delta

## ADDED Requirements

### Requirement: Cockpit controls act on the game state
Tapping or clicking a HUD control SHALL send the same semantic action to the game logic as the corresponding game action (arm or disarm an ability, undo, submit). A disabled control SHALL be drawn in a visibly disabled style and SHALL NOT change game state when tapped. The Scan slot SHALL be disabled while the queue is full or the game is not playing. A HUD control that changes the queue SHALL enable interactive mode.

#### Scenario: Tapping an ability slot arms the ability
- **WHEN** the player taps the Scan slot in the HUD while the queue has free slots and the game is playing
- **THEN** the Scan ability becomes armed or disarmed, and no queue action is added

#### Scenario: Disabled control ignores taps
- **WHEN** the queue holds the maximum number of actions and the player taps the Scan slot
- **THEN** the queue is unchanged, no ability is armed, and the slot is shown in the disabled style

#### Scenario: Undo and Submit work from the HUD
- **WHEN** the player taps Undo or Submit in the HUD
- **THEN** the last queued action is removed or the turn is resolved, respectively

#### Scenario: HUD queue edit shows the interactive preview
- **WHEN** the player taps Undo in the HUD and the queue changes
- **THEN** interactive mode becomes enabled and the committed path arrows, reachable radius and hover preview are shown for that queue

### Requirement: Canvas pointer routing to cockpit and world
Pointer events on the canvas SHALL be routed by screen region: over a HUD control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world. While a menu screen is shown, pointer input SHALL only reach that screen's controls. While the starting dialogue is active, a pointer click anywhere on the canvas SHALL be sent as a dialogue advance rather than reaching any HUD control or world tile.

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
- **WHEN** the title, help or result screen is shown and the player clicks or moves over the canvas
- **THEN** only that screen's buttons respond and the world and HUD receive no input

#### Scenario: Dialogue takes all pointer clicks
- **WHEN** the starting dialogue is active and the player clicks anywhere on the canvas, over the world or the HUD bar
- **THEN** the click is handled as a dialogue advance and no HUD action, tile tap or tile hover is generated

## MODIFIED Requirements

### Requirement: Full-window canvas without scrollbars
The game SHALL render into a single canvas that fills the entire browser viewport, with no page scrollbars and no DOM controls outside the canvas. The page SHALL NOT scroll or overflow when the window is resized.

#### Scenario: No scrollbars at any window size
- **WHEN** the page loads or the window is resized to any width and height
- **THEN** the canvas covers the viewport (up to the sub-scale rounding strip) and no horizontal or vertical scrollbar is shown

#### Scenario: No DOM UI outside the canvas
- **WHEN** the page is rendered in any game state
- **THEN** all visible game UI (world, HUD, status text, screens) is drawn on the canvas and no HTML buttons or labels are visible over it

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the turn counter, the game status, the queued actions with remaining slots and an Undo button, the four numbered ability slots of the ability bar, and a prominent red Submit button. The N/E/S/W/Scan buttons SHALL NOT be drawn. Text SHALL use a pixel bitmap font. In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall) as touch targets. While the starting dialogue is active, the HUD bar SHALL instead draw the dialogue box with the normal HUD controls hidden.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, queued action, turn resolved, status change)
- **THEN** the HUD reflects the new fuel, oxygen, turn, status, queue and remaining slots

#### Scenario: HUD shows the ability bar and round red Submit button
- **WHEN** the playing HUD is drawn
- **THEN** the ability slots `1` to `4` are drawn with slot `1` showing the Scan icon, the Submit button is drawn as a round red button with a submit arrow symbol instead of text, and the Undo button sits beside the queue slots

#### Scenario: Status is visible when the game ends
- **WHEN** the game status becomes won or lost
- **THEN** the HUD displays the corresponding end status text

#### Scenario: Narrow layout uses larger touch controls
- **WHEN** the window width is below 720 px
- **THEN** the HUD bar is 88 logical px tall and its ability slots, Undo and Submit buttons are 24 logical px tall, wrapping onto another row if they do not fit the width

#### Scenario: Dialogue replaces the HUD controls
- **WHEN** the starting dialogue is active
- **THEN** the HUD bar draws the dialogue text box in place of the fuel, oxygen, turn, queue, ability bar and Submit button

#### Scenario: Dialogue text fits the bar
- **WHEN** the dialogue is drawn in the wide or the narrow HUD bar
- **THEN** the dialogue lines and prompt are drawn inside the HUD bar with the pixel bitmap font, including the punctuation glyphs used by the dialogue text

#### Scenario: HUD controls return after the dialogue
- **WHEN** the starting dialogue ends
- **THEN** the HUD bar draws the normal fuel, oxygen, turn, queue, ability slots, Undo and Submit controls again

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel or result screen is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world or HUD. Hover SHALL NOT highlight world tiles while a menu screen is shown.

#### Scenario: Clicking a title button activates it
- **WHEN** the title screen is shown and the player clicks the `START` or `HOW TO PLAY` button
- **THEN** that button's action is sent to the game and no tile input is generated

#### Scenario: Clicking outside menu buttons does nothing
- **WHEN** a menu screen is shown and the player clicks on the canvas outside any button
- **THEN** nothing happens and no world, HUD or tile action is triggered

#### Scenario: Pointer movement does not hover tiles on a menu screen
- **WHEN** a menu screen is shown and the mouse moves over the canvas
- **THEN** no tile becomes hovered

### Requirement: Static world tile layer cached across frames
The world tile grid SHALL be rendered into a reusable offscreen layer and SHALL be re-rasterized only when the visible tile content, camera fraction, tile size or viewport dimensions change. Per-frame draws SHALL composite that layer and draw the interactive overlays, ship, cues, HUD and screens on top, so the visible result matches a full repaint.

#### Scenario: Idle frames reuse the tile layer
- **WHEN** several frames are drawn during execution without the tiles, camera or viewport changing
- **THEN** the world tiles are not re-rasterized on those frames, while overlays, ship, cues and HUD are drawn each frame

#### Scenario: Tile layer updates on change
- **WHEN** the camera pans, the viewport is resized, or a tile is revealed or collected
- **THEN** the tile layer is re-rendered before compositing

#### Scenario: Overlay changes reuse the tile layer
- **WHEN** the hovered tile or queue path changes while interactive mode is on
- **THEN** the overlays are redrawn over the cached tile layer without re-rasterizing the tiles

#### Scenario: Output matches a full repaint
- **WHEN** any frame is drawn from the cached tile layer
- **THEN** the visible world tiles, overlays, ship, cues and HUD appear as a full repaint would show them

### Requirement: World and per-frame draw payloads are separate
The draw data SHALL describe the static world (dimensions, camera fraction and a compact tile grid) separately from the per-frame visual state (overlays, ship, cues, HUD, dialogue and screens). The tile grid SHALL be sent as a compact encoded string rather than one record per tile, so a frame update does not carry per-tile records.

#### Scenario: Tile grid is compact
- **WHEN** the draw payload is produced for any viewport
- **THEN** the tile grid is a fixed-width encoded string whose length matches the visible tile count, not a list of per-tile records

#### Scenario: Frame-only change leaves the world unchanged
- **WHEN** only the ship position, a cue or the HUD changes
- **THEN** the world part still describes the same tiles and camera, and the renderer reuses the cached tile layer

#### Scenario: World change is reflected
- **WHEN** a tile is revealed or collected, or the camera or viewport changes
- **THEN** the world part describes the new tiles or camera and the renderer re-renders the tile layer

## REMOVED Requirements

### Requirement: HUD controls act on the game state
**Reason**: Renamed and replaced by `Cockpit controls act on the game state`; the old action-button scenario no longer applies because the N/E/S/W/Scan buttons are removed.
**Migration**: Use the ability bar (slot `1` or key `1` arms Scan) and tile tapping for movement; Undo and Submit remain HUD controls.

### Requirement: Canvas hit-testing routes pointer input
**Reason**: Renamed and replaced by `Canvas pointer routing to cockpit and world` to drop the tile menu from pointer routing.
**Migration**: No action needed; HUD controls and world tiles keep the same pointer routing.
