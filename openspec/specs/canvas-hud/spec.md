# canvas-hud Specification

## Purpose

Defines the single full-window canvas that renders the entire game view, including the bottom cockpit HUD and tile menu, using a low-resolution pixel buffer scaled to the window, and routes pointer input on those controls to game actions.

## Requirements

### Requirement: Full-window canvas without scrollbars
The game SHALL render into a single canvas that fills the entire browser viewport, with no page scrollbars and no DOM controls outside the canvas. The page SHALL NOT scroll or overflow when the window is resized.

#### Scenario: No scrollbars at any window size
- **WHEN** the page loads or the window is resized to any width and height
- **THEN** the canvas covers the viewport (up to the sub-scale rounding strip) and no horizontal or vertical scrollbar is shown

#### Scenario: No DOM UI outside the canvas
- **WHEN** the page is rendered in any game state
- **THEN** all visible game UI (world, HUD, status text, tile menu) is drawn on the canvas and no HTML buttons or labels are visible over it

### Requirement: Low-resolution logical buffer with pixel scaling
The canvas SHALL draw at a low-resolution logical pixel size and be CSS-upscaled by an integer scale (3 CSS px per logical px, or 2 CSS px when the window width is below 720 px) with smoothing disabled so pixels stay crisp. The logical buffer dimensions SHALL be derived from the window size divided by the scale, so the canvas fills the viewport and larger windows show more world tiles instead of letterboxing.

#### Scenario: Pixels stay crisp when upscaled
- **WHEN** the canvas is displayed in the window
- **THEN** the logical buffer is upscaled by the integer scale for the window class with image smoothing disabled and no blurring of tile or text pixels

#### Scenario: Narrow windows use the touch scale
- **WHEN** the window width is below 720 px
- **THEN** the canvas uses a 2 CSS px scale so the logical buffer stays wide enough for the HUD controls

#### Scenario: Larger windows show more map
- **WHEN** the window grows while the game is running
- **THEN** the logical buffer grows and the world area displays more tile columns and rows

#### Scenario: Window size not divisible by the scale
- **WHEN** a window dimension is not a multiple of the scale
- **THEN** the canvas covers the floor multiple of the scale and the remaining sub-scale strip shows only the background color

### Requirement: World area reserved above the HUD
The world grid SHALL be laid out in the canvas area above the HUD bar; the HUD bar SHALL occupy a fixed logical height at the bottom of the logical buffer (48 logical px, or 88 logical px when the window width is below 720 px). No world tile SHALL be drawn underneath the HUD bar.

#### Scenario: Grid fits the world area
- **WHEN** the canvas is laid out at the logical size
- **THEN** the number of visible tile rows is derived from the logical height minus the HUD bar height, and the ship stays centred in the world area

#### Scenario: Resizing re-lays out the grid
- **WHEN** the window is resized
- **THEN** the logical buffer, the world grid and the HUD bar update so the world fills the new world area above the HUD

#### Scenario: HUD does not cover world tiles
- **WHEN** the game is drawn in any state
- **THEN** every visible tile lies fully above the top edge of the HUD bar

### Requirement: Bottom cockpit HUD
A retro pixel-art HUD bar SHALL be drawn at the bottom of the canvas showing the ship's fuel and oxygen, the turn counter, the game status, the queued actions with remaining action slots, and the action buttons (North, East, South, West, Scan) plus Undo and Submit. Text SHALL be rendered with a pixel bitmap font. In the narrow-window layout the HUD controls SHALL be larger (24 logical px tall buttons, wrapping to a second row when needed) so they are usable as touch targets.

#### Scenario: HUD shows current game state
- **WHEN** the game state changes (resource change, queued action, turn resolved, status change)
- **THEN** the HUD reflects the new fuel, oxygen, turn, status, queue and remaining slots

#### Scenario: Status is visible when the game ends
- **WHEN** the game status becomes won or lost
- **THEN** the HUD displays the corresponding end status text

#### Scenario: Narrow layout uses larger touch controls
- **WHEN** the window width is below 720 px
- **THEN** the HUD bar is 88 logical px tall and its buttons are 24 logical px tall, wrapping onto another row if they do not fit the width

### Requirement: HUD controls act on the game state
Tapping or clicking a HUD control SHALL send the same semantic action to the game logic as the corresponding game action (add action, undo, submit). A disabled control SHALL be drawn in a visibly disabled style and SHALL NOT change game state when tapped. Action buttons SHALL be disabled while the queue is full or the game is not playing.

#### Scenario: Tapping an action button queues the action
- **WHEN** the player taps the North button in the HUD while the queue has free slots and the game is playing
- **THEN** one North action is appended to the queue

#### Scenario: Disabled control ignores taps
- **WHEN** the queue holds the maximum number of actions and the player taps a movement or Scan button
- **THEN** the queue is unchanged and the button is shown in the disabled style

#### Scenario: Undo and Submit work from the HUD
- **WHEN** the player taps Undo or Submit in the HUD
- **THEN** the last queued action is removed or the turn is resolved, respectively

### Requirement: Canvas hit-testing routes pointer input
Pointer events on the canvas SHALL be routed by screen region: over a HUD or menu control they activate that control, over the world area they act as tile hover or tap, and over the HUD bar outside a control they SHALL NOT act on the world.

#### Scenario: Pointer over the HUD does not tap a tile
- **WHEN** the player clicks on the HUD bar outside any control
- **THEN** no tile is tapped and the hovered tile is cleared

#### Scenario: Pointer over the world behaves as tile input
- **WHEN** the player moves or clicks over a tile in the world area
- **THEN** the event is handled as tile hover or tile tap using the tile under the pointer

#### Scenario: Menu control clicks are not tile taps
- **WHEN** the player clicks a button inside the open tile menu
- **THEN** the menu option is chosen and no tile tap is processed
