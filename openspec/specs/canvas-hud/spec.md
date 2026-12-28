# canvas-hud Specification

## Purpose

Defines the single full-window canvas that renders the entire game view, including the bottom cockpit HUD, using a low-resolution pixel buffer scaled to the window, and routes pointer input on those controls to game actions.

## Requirements

### Requirement: Full-window canvas without scrollbars
The game SHALL render into a single canvas that fills the entire browser viewport, with no page scrollbars and no DOM controls outside the canvas. The page SHALL NOT scroll or overflow when the window is resized.

#### Scenario: No scrollbars at any window size
- **WHEN** the page loads or the window is resized to any width and height
- **THEN** the canvas covers the viewport (up to the sub-scale rounding strip) and no horizontal or vertical scrollbar is shown

#### Scenario: No DOM UI outside the canvas
- **WHEN** the page is rendered in any game state
- **THEN** all visible game UI (world, HUD, status text, screens) is drawn on the canvas and no HTML buttons or labels are visible over it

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
The world grid SHALL be laid out in the canvas area above the HUD bar; the HUD bar SHALL occupy a fixed logical height at the bottom of the logical buffer (48 logical px, or 88 logical px when the window width is below 720 px). No world tile SHALL be drawn underneath the HUD bar. The world view SHALL be anchored to a camera tile (the tile shown at the centre of the world area) rather than pinned to the ship: the ship SHALL be free to move within a dead-zone margin around the centre and SHALL stay centred only when the camera re-centres.

#### Scenario: Grid fits the world area
- **WHEN** the canvas is laid out at the logical size
- **THEN** the number of visible tile rows is derived from the logical height minus the HUD bar height, and the ship starts centred in the world area

#### Scenario: Resizing re-lays out the grid
- **WHEN** the window is resized
- **THEN** the logical buffer, the world grid and the HUD bar update so the world fills the new world area above the HUD

#### Scenario: HUD does not cover world tiles
- **WHEN** the game is drawn in any state
- **THEN** every visible tile lies fully above the top edge of the HUD bar

#### Scenario: Ship moves within the dead zone without moving the view
- **WHEN** the ship stays within the dead-zone margin around the world-area centre
- **THEN** the camera tile does not change and the world tiles stay put while the ship moves across them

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

### Requirement: Escape menu is drawn on the canvas
The escape menu SHALL be drawn on the same canvas in the pixel-art style and bitmap font as the other screens: the frozen world and its HUD SHALL remain drawn first behind a dim overlay, and a centered panel SHALL show the `MENU` title and the `RESUME` and `QUIT TO TITLE` buttons as canvas buttons. No DOM controls SHALL be added, and the panel SHALL adapt to the logical buffer size on window resize.

#### Scenario: Escape menu drawn over the frozen world
- **WHEN** the escape menu is open
- **THEN** the frozen world and HUD are drawn first, a dim overlay is drawn over them, and the centered `MENU` panel with its two buttons is drawn above

#### Scenario: Escape menu buttons are hit-testable
- **WHEN** the escape menu is open and the player clicks the `RESUME` or `QUIT TO TITLE` button
- **THEN** that button's action is sent to the game and no tile or HUD input is generated

#### Scenario: Escape menu adapts to the narrow layout
- **WHEN** the window width is below 720 px and the escape menu is open
- **THEN** the menu is drawn at the narrow logical size with buttons large enough to be tapped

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

### Requirement: Canvas hit-testing covers menu screens
When the title screen, help panel, result screen, station screen or escape menu is shown, pointer events on the canvas SHALL be routed to that screen's buttons only: a click inside a button activates it, and a click elsewhere, or any pointer movement, SHALL NOT act on the world or HUD. Screen buttons SHALL carry an action id distinct from their visible label, and an activated button SHALL send its action id. Hover SHALL NOT highlight world tiles while a menu screen is shown.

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

#### Scenario: Clicking an escape menu button activates it
- **WHEN** the escape menu is open and the player clicks the `RESUME` or `QUIT TO TITLE` button
- **THEN** that button's action is sent to the game and no tile, HUD or map input is generated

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

### Requirement: Middle-mouse drag pans the camera
While the world is drawn, dragging with the middle mouse button over the canvas SHALL pan the camera 1:1 with the pointer in logical pixels, moving the camera anchor and rendered camera together so tiles, overlays, the ship, the tile menu and hover hit-testing stay aligned. Panning SHALL work whenever the world is drawn and SHALL be disabled on the title and help screens. Dragging with two fingers performs the same pan (see the two-finger touch drag requirement). Wheel and zoom are out of scope.

#### Scenario: Dragging with the middle button pans the view
- **WHEN** the player holds the middle mouse button over the world area and drags right by 32 logical px
- **THEN** the camera anchor and rendered camera move west (left) by two tiles (32 px / 16 px tile size), so the world and its tiles move right with the pointer and the tile under the cursor stays under it

#### Scenario: Pan follows the pointer 1:1
- **WHEN** the player drags with the middle button and then holds still before releasing
- **THEN** the view stays where the pointer left it, with no spring lag or drift under the cursor

#### Scenario: Pan works on every screen that draws the world
- **WHEN** the station or result screen is shown, or the starting dialogue or a tutorial cue dialogue is active, or a turn is executing, and the player drags with the middle button
- **THEN** the camera pans and no screen button, dialogue advance, HUD action or tile input is generated

#### Scenario: Pan is disabled on the title and help screens
- **WHEN** the title or help screen is shown and the player drags with the middle button
- **THEN** the camera does not move and no input is generated

### Requirement: Middle mouse button input is pan only
Middle-button input on the canvas SHALL NOT hover or tap tiles, HUD controls, menu options or screen buttons, SHALL NOT open the tile menu, and SHALL NOT commit a path. The browser's middle-click autoscroll SHALL be suppressed on the canvas, and the hovered target SHALL be cleared when a pan starts.

#### Scenario: Middle button does not tap or hover
- **WHEN** the player presses, drags or releases the middle mouse button over a tile, a HUD control, a menu option or a screen button
- **THEN** no tile hover, tile tap, HUD action, menu action or screen action is generated

#### Scenario: Hover is cleared when a pan starts
- **WHEN** a tile is hovered and the player starts a middle-button drag
- **THEN** the hovered target is cleared and no tile becomes hovered while the drag continues

#### Scenario: Autoscroll is suppressed
- **WHEN** the player presses the middle mouse button on the canvas
- **THEN** the browser's middle-click autoscroll is prevented and the view pans instead

### Requirement: Two-finger touch drag pans the camera

While the world is drawn, dragging with two fingers touching the canvas SHALL pan the camera 1:1 with the midpoint of the two touches in logical pixels, under the same rules as the middle-mouse drag: it SHALL work whenever the world is drawn and SHALL be disabled on the title and help screens.

#### Scenario: Two-finger drag pans the view
- **WHEN** the player touches the canvas with two fingers over the world area and moves their midpoint right by 32 logical px
- **THEN** the camera anchor and rendered camera move west (left) by two tiles (32 px / 16 px tile size), so the world and its tiles move right with the fingers

#### Scenario: Two-finger pan follows the fingers 1:1
- **WHEN** the player drags with two fingers and then holds both still before lifting them
- **THEN** the view stays where the fingers left it, with no spring lag or drift under them

#### Scenario: Two-finger pan works on every screen that draws the world
- **WHEN** the station or result screen is shown, or the starting dialogue or a tutorial cue dialogue is active, or a turn is executing, and the player drags with two fingers
- **THEN** the camera pans and no screen button, dialogue advance, HUD action or tile input is generated

#### Scenario: Two-finger pan is disabled on the title and help screens
- **WHEN** the title or help screen is shown and the player drags with two fingers
- **THEN** the camera does not move and no input is generated

### Requirement: Two-finger pan follows midpoint without zooming

A two-finger pan SHALL move the view only with the midpoint of the two touches, clearing the hovered target and suspending ship-follow re-centring until the ship next moves. Changing the distance between the two fingers SHALL NOT zoom or otherwise change the view.

#### Scenario: Pinch does not zoom
- **WHEN** the player touches the canvas with two fingers and moves them apart or together while keeping their midpoint still
- **THEN** the camera does not move and the view does not zoom

#### Scenario: Two-finger pan suspends ship-follow
- **WHEN** the player pans the view with two fingers and the ship does not move
- **THEN** the camera stays at the panned position and does not re-centre on the ship

### Requirement: Two-finger touch input is pan only

Two-finger touch input on the canvas SHALL NOT tap or preview tiles, activate HUD controls, menu options or screen buttons, open the tile menu or the full map, commit a path or advance a dialogue. A touch gesture that has become a two-finger pan SHALL NOT emit a tap or preview when its fingers lift.

#### Scenario: Two-finger touch does not tap or preview
- **WHEN** the player touches two fingers on a tile, a HUD control, a menu option or a screen button and then lifts them
- **THEN** no tile tap or preview, no path commit, no HUD action, no menu action and no screen action is generated

#### Scenario: No tap after a two-finger pan
- **WHEN** the player starts a two-finger drag and one finger lifts before the other
- **THEN** the pan ends and lifting the remaining finger emits no tile tap, preview or other action

#### Scenario: Single-finger touch still taps
- **WHEN** the player taps the canvas with one finger and lifts it without a second finger touching
- **THEN** the single-touch tap commits the tapped tile directly, as a click does, with no preview tap

### Requirement: Camera dead zone and smooth re-centring
The camera SHALL remain fixed while the ship is inside a dead-zone margin of four tiles (clamped to at most half the visible grid in each axis, so narrow viewports still work). The dead zone SHALL be checked every frame against the ship's animated position. When the ship crosses the margin, the camera SHALL follow to the new centre with a continuous motion that starts from rest and settles softly; it SHALL NOT snap or re-centre on every move. While a player pan holds the view, ship-follow re-centring SHALL be suspended and SHALL resume when the ship next moves; the camera SHALL then follow the ship from the panned view.

#### Scenario: Crossing the margin pans the camera
- **WHEN** the ship moves beyond the four-tile dead-zone margin
- **THEN** the camera follows smoothly to the ship's tile as the new centre

#### Scenario: Crossing mid-tween starts the follow before the move lands
- **WHEN** the ship's animated position passes beyond the margin during a move tween
- **THEN** the camera starts following without waiting for the move to land

#### Scenario: Small moves keep the view still
- **WHEN** the ship stays within the four-tile dead-zone margin
- **THEN** the camera does not move

#### Scenario: Re-centring is smooth
- **WHEN** the camera re-centres
- **THEN** the world shifts continuously over several frames, starting from rest and easing to a stop at the centred position rather than jumping in one frame or halting abruptly

#### Scenario: Margin fits narrow viewports
- **WHEN** the visible grid is too small to hold the default margin
- **THEN** the margin is clamped to at most half the visible columns or rows so the ship can still be centred

#### Scenario: Pan suspends ship-follow
- **WHEN** the player pans the view away from the ship and the ship does not move
- **THEN** the camera stays at the panned position and does not re-centre on the ship

#### Scenario: Next ship move resumes follow
- **WHEN** the player has panned the view away and the ship then moves
- **THEN** ship-follow resumes and the camera eases back toward the ship from the panned view, without snapping

#### Scenario: Next ship move inside the dead zone keeps the panned view
- **WHEN** the player has panned a short distance and the ship then moves but stays within the dead-zone margin of the panned camera anchor
- **THEN** the camera stays where the player panned it

### Requirement: Ship movement animation
During a turn's execution, a move action SHALL animate the ship smoothly from its current tile to the destination tile over a short duration rather than teleporting. The ship SHALL render at a fractional position between the two tiles while the tween runs.

#### Scenario: Move tweens between tiles
- **WHEN** a queued move action executes and the move succeeds
- **THEN** the ship renders at intermediate positions between the origin and destination tiles until the tween completes

#### Scenario: Ship lands on the destination tile
- **WHEN** the move tween completes
- **THEN** the ship is drawn at the destination tile before the next action's phase begins

### Requirement: Empty-fuel stall cue
A move attempted with zero fuel SHALL show a stall cue at the ship: the ship nudges toward the target tile and springs back without revealing it, and a rising `NO FUEL` label appears at the ship.

#### Scenario: Stalled move shows a stall cue
- **WHEN** a queued move executes with fuel at zero
- **THEN** the ship nudges toward the target tile and returns without revealing it, and `NO FUEL` rises above the ship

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
- **WHEN** a fuel tank upgrade raises maximum fuel from 42 to 46 while current fuel is 30, taking current fuel to 34
- **THEN** the fuel gauge is drawn filled proportionally to 34 of 46

### Requirement: HUD queue progress during execution
While a turn executes, the HUD queue SHALL show the remaining actions draining slot by slot as each action completes, with the currently executing action highlighted. Completed actions SHALL disappear from the queue display as they finish.

#### Scenario: Queue drains as actions execute
- **WHEN** a turn with several queued actions executes
- **THEN** each completed action leaves the HUD queue display before the next action starts

#### Scenario: Current action is highlighted
- **WHEN** an action's phase is running
- **THEN** that action's slot is highlighted in the HUD queue display

### Requirement: Frame clock for real-time execution
The game SHALL receive a frame clock from the browser (animation frames) that advances turn execution, ship tweens, feedback cues and the camera follow. Game rules SHALL remain independent of the clock and SHALL be testable without it.

#### Scenario: Frames advance the execution
- **WHEN** the browser delivers animation frames during a turn
- **THEN** the executor advances phases and animations according to elapsed time

#### Scenario: Rules do not depend on the clock
- **WHEN** the rule logic resolves a queue without a clock
- **THEN** it produces the same final state as the timed execution

### Requirement: Tile kinds are visually distinct
Each revealed world tile SHALL be drawn so its kind is recognizable from its shape and colour, not only its flat fill: empty space, non-mineable debris, mineable debris, ice and the station each have a distinct sprite.

#### Scenario: Debris reads as a rock
- **WHEN** a debris tile is revealed on the canvas
- **THEN** it is drawn as a rock cluster with a notched silhouette and shading, distinct from an empty tile and from any path highlight

#### Scenario: Debris variants vary by position
- **WHEN** several debris tiles are revealed next to each other
- **THEN** the rock variant is chosen deterministically from each tile's world coordinate, so neighbouring rocks are not all identical

#### Scenario: Mineable debris and ice are distinct from debris
- **WHEN** a mineable debris tile and an ice tile are revealed next to a non-mineable debris tile
- **THEN** each is drawn with its own sprite so the three kinds are distinguishable

### Requirement: Debris tile rendering
Debris SHALL be rendered as a jagged rock cluster with a notched silhouette, a dark base, and light/dark tones plus an outline, and SHALL vary between a small number of rock variants chosen from the tile's world coordinate so adjacent debris does not look identical. Debris SHALL NOT be drawn as a plain flat-coloured square that resembles an overlay highlight.

#### Scenario: Debris is drawn as a shaded rock
- **WHEN** a debris tile is revealed on the canvas
- **THEN** it is drawn on a dark base with light and dark tones and a 1px outline, with a silhouette that does not fill the whole tile square

#### Scenario: Adjacent debris uses different rock variants
- **WHEN** several debris tiles are revealed next to each other
- **THEN** their rock variants differ deterministically from each tile's world coordinate

### Requirement: Path preview is drawn as arrows
While interactive mode is on, the committed queue path SHALL be drawn as directional arrows on each traversed tile over a faint tile tint, using a bright solid colour, and the hovered extension path SHALL be drawn as directional arrows in a dimmer style. Each arrow SHALL point in the direction the ship moves to enter that tile. Path arrows SHALL NOT use a flat filled square that can be confused with a debris tile. Overlays SHALL stay positioned relative to the camera tile.

#### Scenario: Committed path shows solid arrows
- **WHEN** interactive mode is on and the queue contains moves
- **THEN** each committed move's destination tile shows a faint tint and a bright arrow pointing in the move direction

#### Scenario: Hover path shows dim arrows
- **WHEN** the player hovers a reachable tile
- **THEN** the extra moves needed to reach it show dimmer arrows, visually distinct from the committed arrows

#### Scenario: Arrows are not confused with debris
- **WHEN** a committed or hovered path passes beside a revealed debris tile
- **THEN** the path reads as arrows over a tint and the debris reads as a rock, with no shared flat-square fill

### Requirement: Ship sprite, heading and thrusters
The ship SHALL be drawn as a pixel-art rocket sprite with a notched silhouette, shaded hull tones, an outline and a canopy, not a flat square. The ship SHALL face the direction it is heading, starting East, turning to each move's direction and to a blocked tile on a bump, and keeping its heading on a scan. A thruster flame SHALL be drawn while the ship is thrusting (moving or bumping) and hidden when idle.

#### Scenario: Ship is drawn as a rocket
- **WHEN** the game is drawn in any state
- **THEN** the ship is a pixel-art rocket with a red hull, hull shading, a canopy and an outline, distinct from the flat tile fills and from the path arrows

#### Scenario: Ship starts facing East
- **WHEN** a new game is drawn before any move
- **THEN** the ship sprite points East, toward the station

#### Scenario: Ship turns to face each move
- **WHEN** a queued move executes in some direction
- **THEN** the ship sprite faces that move direction while it tweens to the destination tile

#### Scenario: Ship faces a blocked tile on a bump
- **WHEN** a queued move bumps into a debris tile
- **THEN** the ship sprite faces the debris tile for the bump

#### Scenario: Scan keeps the heading
- **WHEN** a queued Scan executes
- **THEN** the ship keeps the heading it had before the scan

#### Scenario: Thrusters fire only while thrusting
- **WHEN** the ship is moving or bumping, versus idle, scanning, salvaging or ticking
- **THEN** the thruster flame is shown during the move and bump phases and hidden in the idle and other phases

### Requirement: Station sprite
The station SHALL be drawn as one pixel-art wheel/ring station sprite spanning its 2x2 footprint (ring, central hub and spokes) in yellow tones with an outline, a dark base, and no flat pale square, with a notched outer silhouette and no visible seam between the four tiles. The station SHALL be visually distinct from the ship hull, from path arrows and from the other tile sprites.

#### Scenario: Station is drawn as a ring station
- **WHEN** the station footprint is revealed on the canvas
- **THEN** the four tiles together draw one continuous ring with a central hub and spokes in yellow tones with a 1px outline on the dark base, with no seam between the tiles and the silhouette not filling the outer square

#### Scenario: Partial station stays aligned
- **WHEN** only part of the station footprint lies inside the visible world area
- **THEN** the visible part of the station sprite is drawn at the same position and alignment as when the whole footprint is visible

#### Scenario: Docked ship stays readable over the station
- **WHEN** the ship is drawn on a station footprint tile after docking
- **THEN** the station sprite and the ship sprite remain distinguishable, with the yellow ring visible around the red rocket

#### Scenario: Station is not confused with a path overlay
- **WHEN** a path arrow or target outline is drawn over or beside a station footprint tile
- **THEN** the station reads as a shaded object on its dark base, not as a flat filled square

### Requirement: Station tiles encode their sprite quadrant
Station footprint tiles SHALL carry a quadrant digit in the compact world tile string identifying which quarter of the 2x2 station sprite they draw: `0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right. Non-station tiles SHALL keep encoding their existing second character: the rock variant for debris, the freighter part kind for freighter parts, and the damage state for mineable tiles.

#### Scenario: Station tiles carry quadrant codes
- **WHEN** the draw payload is produced with the station footprint visible
- **THEN** the four station footprint tiles encode quadrant digits `0`-`3` in footprint order, and their tile kind code is the station kind code

#### Scenario: Non-station tiles keep their variant digit
- **WHEN** the draw payload is produced for a viewport containing debris, mineable debris and ice tiles
- **THEN** the tile string length is unchanged and non-station tiles keep their existing second-character encoding: the rock variant for debris, the freighter part kind for freighter parts, and the damage state for mineable tiles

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
The draw data SHALL describe the static world (dimensions, camera fraction and a compact tile grid) separately from the per-frame visual state (overlays, ship, cues, HUD, dialogue, tutorial overlay, cockpit and screens). The tile grid SHALL be sent as a compact encoded string rather than one record per tile, so a frame update does not carry per-tile records.

#### Scenario: Tile grid is compact
- **WHEN** the draw payload is produced for any viewport
- **THEN** the tile grid is a fixed-width encoded string whose length matches the visible tile count, not a list of per-tile records

#### Scenario: Frame-only change leaves the world unchanged
- **WHEN** only the ship position, a cue or the HUD changes
- **THEN** the world part still describes the same tiles and camera, and the renderer reuses the cached tile layer

#### Scenario: World change is reflected
- **WHEN** a tile is revealed or collected, or the camera or viewport changes
- **THEN** the world part describes the new tiles or camera and the renderer re-renders the tile layer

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

#### Scenario: Resource cue outline covers the icon and value
- **WHEN** the O2, fuel or scrap cue is active
- **THEN** the highlighted rectangle spans that resource's icon, its gauge (for fuel and oxygen) and its number, and not the neighbouring controls

### Requirement: Minimap and map overlay are drawn on the canvas
The world area SHALL draw the minimap over the world tiles in its top-right corner, as a square panel with a border, the minimap tile grid, a ship marker drawn as the heading-facing rocket sprite and a view-window outline. When the full map is open, the canvas SHALL draw a dim overlay over the world, the map panel with its tile grid, the heading-facing rocket ship marker and title, and a `CLOSE` button, in the same pixel-art style and bitmap font as the HUD. Neither the minimap nor the map overlay SHALL change the HUD bar layout or be drawn below the HUD bar.

#### Scenario: Minimap is drawn in the world area
- **WHEN** the world is drawn on any screen that draws it
- **THEN** the minimap panel is drawn in the top-right corner of the world area above the HUD bar, with its border, tile grid, rocket ship marker and view-window outline

#### Scenario: Ship marker on the maps is the rocket sprite
- **WHEN** the minimap or the map overlay draws the ship
- **THEN** the marker is the player's pixel-art rocket in its hull palette, rotated to the ship's heading, and distinct from the tile fills and the view-window outline

#### Scenario: Map overlay is drawn above the world
- **WHEN** the full map is open
- **THEN** the world is dimmed, the map panel with its tile grid and rocket ship marker is drawn centred in the world area, and the `CLOSE` button is drawn on the panel

#### Scenario: HUD bar is unchanged
- **WHEN** the minimap or the map overlay is drawn
- **THEN** the HUD bar keeps its normal height and controls and the minimap and map overlay stay above the HUD bar

#### Scenario: Minimap adapts to the narrow layout
- **WHEN** the window width is below 720 px and the world is drawn
- **THEN** the minimap is still drawn inside the world area above the HUD bar without covering the HUD controls

### Requirement: Map keyboard shortcuts
The keyboard SHALL map `M` to the map toggle and `Escape` to the modal-close and escape-menu actions, in addition to the existing ability and submit shortcuts. `Escape` SHALL close an open escape menu or map first, dismiss a showing dialogue box, and otherwise open the escape menu on the playing screen when no turn is executing; `M` and `Escape` SHALL leave the game state unchanged apart from those actions.

#### Scenario: M key toggles the map
- **WHEN** the game is playing and the player presses `M`
- **THEN** the map opens, and pressing `M` again closes it

#### Scenario: Escape closes the open map
- **WHEN** the full map is open and the player presses `Escape`
- **THEN** the map closes

#### Scenario: Escape with the map closed does nothing
- **WHEN** the map is closed, a turn is executing (or a tutorial cue is blinking) and the player presses `Escape` on the playing screen
- **THEN** the game state, queue, hover and screens are unchanged and no escape menu opens

#### Scenario: Escape opens the menu when the map and dialogue are closed
- **WHEN** the game is playing with no map, dialogue, cue blink or execution active and the player presses `Escape`
- **THEN** the escape menu opens and the game state is unchanged apart from the menu

### Requirement: Ping warm/cold signal
When a `Ping` action resolves, the game SHALL flash an expanding square border on the ship three times with a short gap between flashes, and the flashes SHALL fade without changing any run state.

#### Scenario: Ping close to the station flashes hot
- **WHEN** `Ping` resolves on a tile within the hot radius of the station anchor
- **THEN** the ship flashes the `hot` colour

#### Scenario: Ping far from the station flashes cold
- **WHEN** `Ping` resolves on a tile far from the station anchor
- **THEN** the ship flashes the `cold` colour

#### Scenario: Intermediate distances use cool or warm
- **WHEN** `Ping` resolves at an intermediate distance from the station anchor
- **THEN** the ship flashes the `cool` or `warm` colour according to the distance step

#### Scenario: Three flashes separated by short gaps
- **WHEN** a `Ping` resolves
- **THEN** the expanding border is drawn three times in sequence with a short gap between each flash

#### Scenario: Flash fades and leaves the world unchanged
- **WHEN** the ping flash has played out
- **THEN** the ship and world look as before the ping and the fog, map and resources are unchanged

### Requirement: Ping border direction hint
Each ping flash SHALL draw a square border around the ship whose four edges use the reading's colour, except the single edge on the side the station lies toward (left, right, top or bottom), which SHALL use the next-hotter step colour (capped at `hot`).

#### Scenario: Station to the left highlights the left edge only
- **WHEN** `Ping` resolves while the station lies mostly to the left of the ship
- **THEN** the left border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Station to the right highlights the right edge only
- **WHEN** `Ping` resolves while the station lies mostly to the right of the ship
- **THEN** the right border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Station above or below highlights the top or bottom edge only
- **WHEN** `Ping` resolves while the station lies mostly above or below the ship
- **THEN** the top or bottom border edge flashes the next-hotter step colour and the other three edges flash the reading's colour

#### Scenario: Level station picks the horizontal side
- **WHEN** `Ping` resolves while the station is equally distant horizontally and vertically
- **THEN** the left edge (station to the left, or level with the ship) or right edge (station to the right) flashes the next-hotter colour

### Requirement: Pickup log overlay on the left of the world
While the world is drawn, the canvas SHALL draw a pickup log panel in the bottom-left corner of the world area, sitting just above the HUD bar, in the same pixel-art panel style and bitmap font as the minimap, listing recent mining yields newest first, each as a resource icon followed by its gain: `<fuel icon> +<amount>` in the fuel colour, `<oxygen icon> +<amount>` in the oxygen colour or `<scrap icon> +<amount>` in the scrap colour, where the amount is the scrap, fuel or oxygen the hit granted (a debris hit can grant 2 scrap). A hit that yields both fuel and oxygen SHALL log both entries. The panel SHALL be display only, with no pointer hit area, and SHALL NOT change the HUD bar layout.

#### Scenario: Fuel yield appears in the log
- **WHEN** a laser hit on ice yields fuel and the world is drawn
- **THEN** the log panel in the bottom-left corner of the world area, just above the HUD bar, shows a fuel entry drawn as the fuel icon followed by `+<amount>` in the fuel colour

#### Scenario: Oxygen yield appears in the log
- **WHEN** a laser hit on ice yields at least 1 oxygen and the world is drawn
- **THEN** the log panel shows an oxygen entry drawn as the oxygen icon followed by `+<amount>` in the oxygen colour

#### Scenario: An ice hit yielding both logs two entries
- **WHEN** a laser hit on ice yields both fuel and oxygen and the world is drawn
- **THEN** the log panel shows a fuel entry and an oxygen entry for that hit, both with their own amounts, and an exhausting ice hit also logs a scrap entry with `+1`

#### Scenario: A zero oxygen roll is not logged
- **WHEN** a laser hit on ice has no room for oxygen in the tank (oxygen already at its maximum)
- **THEN** only the fuel entry is added for that hit and no oxygen entry appears

#### Scenario: Scrap yield appears in the log
- **WHEN** a laser hit on mineable debris yields scrap, or a laser hit exhausts an ice tile, and the world is drawn
- **THEN** the log panel shows a scrap entry drawn as the scrap icon followed by `+<amount>` in the scrap colour, with the amount the hit granted

#### Scenario: Exhausting a debris hit logs both scrap grants
- **WHEN** a laser hit both rolls a scrap on a later hit and exhausts the mineable debris tile
- **THEN** the log panel shows one scrap entry with `+2` for that hit

#### Scenario: A hit that yields nothing is not logged
- **WHEN** a laser hit yields nothing and the world is drawn
- **THEN** no log entry is added for that hit

#### Scenario: Newest yield is shown first
- **WHEN** a fuel yield is followed by an oxygen yield
- **THEN** the oxygen entry is drawn above the fuel entry in the log panel

#### Scenario: Log does not block world input
- **WHEN** the player clicks a world tile under the log panel area
- **THEN** the tile is handled as a normal tile tap and no log control responds

#### Scenario: HUD bar is unchanged by the log
- **WHEN** the pickup log is drawn with one or more entries
- **THEN** the HUD bar keeps its normal height and controls and the log stays inside the world area above the HUD bar

#### Scenario: Log adapts to the narrow layout
- **WHEN** the window width is below 720 px and the world is drawn
- **THEN** the log is still drawn inside the world area above the HUD bar without covering the minimap or the HUD controls

### Requirement: Collected yield flies into the log
When a laser hit yields fuel, oxygen or a part, each yielded resource's sprite SHALL fly from the mined tile along a fast curved path to the log panel border over 0.3 seconds (300 ms), fading out at the end; that yield's entry SHALL then appear in the log and the flying sprite SHALL disappear. A yield SHALL NOT be listed in the log while it is still flying.

#### Scenario: Yield flies from its tile to the log
- **WHEN** a laser hit yields and less than 300 ms of frame time has passed since the hit
- **THEN** the yield's resource sprite is drawn along a path from the mined tile toward the log panel border and the log panel does not yet list that yield

#### Scenario: Entry appears in the log when the flight lands
- **WHEN** 300 ms of frame time have passed since the laser hit resolved
- **THEN** the flying sprite is gone and the yield's entry appears in the log panel

#### Scenario: Both resources of one ice hit fly
- **WHEN** an ice hit yields both fuel and oxygen
- **THEN** both resource sprites fly from the mined tile to the log and both entries appear when the flight lands

#### Scenario: Flight leads the turn's next action
- **WHEN** a queued turn hits two yielding mineable tiles in sequence
- **THEN** each yield flies from its own tile as it resolves, and each is added to the log when its own flight lands

### Requirement: Pickup log entries persist briefly and fade out
Each pickup log entry SHALL stay fully visible for 4 seconds once it appears in the log (after its 0.3 second flight), fading from full to transparent over the last second, then removed — so a yield remains on screen about 4.3 seconds from resolution. The log SHALL hold at most the 5 most recent entries and SHALL be driven by the frame clock, keeping frames requested while any entry is flying or visible.

#### Scenario: Entry stays visible after the turn finishes
- **WHEN** a laser hit yields and the turn execution ends
- **THEN** the yield's log entry is still shown for the remaining part of its 4 second lifetime

#### Scenario: Entry fades before it disappears
- **WHEN** a pickup log entry is in the last second of its lifetime
- **THEN** it is drawn with reduced opacity that falls to transparent as the lifetime ends, and it is removed once the lifetime has elapsed

#### Scenario: Several yields in one turn all appear
- **WHEN** a queued turn hits ice yielding oxygen and then fuel
- **THEN** both entries are shown, newest first, until each entry's own lifetime elapses

#### Scenario: Log keeps only the most recent entries
- **WHEN** more than 5 yields resolve within the log lifetime
- **THEN** only the 5 most recent entries are shown and the oldest is dropped

#### Scenario: Frames continue while the log is visible
- **WHEN** the turn execution has ended and a log entry is still fading
- **THEN** the game keeps requesting animation frames and is not treated as idle until the entry disappears

### Requirement: Pickup log is transient
The pickup log SHALL be ephemeral: it SHALL NOT be stored in the saved run or restored from a save, and starting a new run SHALL clear all entries. Yields resolved without the frame clock SHALL still be logged, with entries ageing only as frames advance.

#### Scenario: New run starts with an empty log
- **WHEN** the player starts a new run or plays again after a run with logged yields
- **THEN** the pickup log has no entries

#### Scenario: Saved run has no log state
- **WHEN** a run with visible log entries is saved and restored
- **THEN** the saved data contains no log entries and the restored run's log is empty

#### Scenario: Log entries age only with frames
- **WHEN** yields resolve without any animation frames being delivered
- **THEN** their entries remain in the log unchanged until frames advance

### Requirement: Mineable tile rendering
Mineable debris SHALL be drawn as a rock with a distinct mineral marking so it reads as harvestable and differs from non-mineable debris. Ice SHALL be drawn as a crystalline or icy sprite in cool tones on a dark tile base, distinct from debris, from the station and from path highlights. Both SHALL show five states per kind: one intact sprite shared by every unhit tile, and four damaged sprites keyed by remaining hits `1`-`4`, shrinking and breaking further as the remaining count drops.

#### Scenario: Mineable debris reads as harvestable
- **WHEN** a mineable debris tile is revealed on the canvas
- **THEN** it is drawn as a rock with a distinct marking, different from a non-mineable debris tile

#### Scenario: Ice reads as ice
- **WHEN** an ice tile is revealed on the canvas
- **THEN** it is drawn as a cool-toned crystalline sprite on a dark tile base, distinct from debris, mineable debris, the station and any path highlight

#### Scenario: Untouched tiles look identical regardless of durability
- **WHEN** two unhit mineable tiles of the same kind with different initial cycle counts are revealed
- **THEN** they are drawn with the same full-size intact sprite

#### Scenario: Remaining cycles are visible
- **WHEN** a mineable tile has been hit and still has cycles left
- **THEN** it is drawn with the damaged sprite matching its remaining hit count, different from the intact sprite and from the sprite of any other remaining count

#### Scenario: Damaged sprites read as mined
- **WHEN** a mineable tile is drawn in a damaged state
- **THEN** its sprite is a hand-drawn chipped or broken remnant, smaller and more broken the fewer hits remain (state `1` is the smallest remnant) and clearly smaller than the intact sprite, not a scaled copy, still carrying the mineral seam (debris) or crystal shading (ice) so it remains distinguishable from plain debris, empty space and the station

### Requirement: Execution feedback cues with mining
While a turn executes, the canvas SHALL show a visible cue for each outcome: a blocked-move bump, a scan ring, a laser mining spark with a floating gain for each yielded resource, and the world-tick oxygen flash. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Laser hit shows a mining cue
- **WHEN** a queued Laser action hits a mineable tile
- **THEN** a laser beam or spark plays on the targeted tile and, when the hit yields, a floating `+<amount>` gain appears in each yielded resource's colour: fuel and oxygen both float when both are yielded (and a `+1` scrap also floats when the hit exhausts an ice tile), a debris hit floats its `+1` or `+2` scrap, and oxygen is not floated when it rolled 0

#### Scenario: Mining whiff shows a cue
- **WHEN** a queued Laser action yields nothing
- **THEN** a laser cue plays on the targeted tile and no floating gain is shown

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** the oxygen gauge flashes as oxygen drops and the fuel gauge does not flash

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen

### Requirement: Station edge arrow when off-screen

While the world is drawn, when the station footprint is known and no footprint tile is inside the shown grid, the canvas SHALL draw a permanent yellow arrow at the world edge pointing toward the station. The arrow SHALL be re-evaluated on every drawn frame and SHALL disappear in the same frame any footprint tile enters the shown grid. It SHALL be static and display only: no animation, no blink, no pointer hit area, and no change to the HUD layout, minimap or game rules.

#### Scenario: Arrow appears when the station is off-screen
- **WHEN** the station footprint is known, every footprint tile lies outside the shown grid and the world is drawn
- **THEN** the canvas draws a yellow arrow inside the world area above the HUD bar pointing toward the station

#### Scenario: Station on the right draws a right-edge arrow
- **WHEN** the station footprint lies beyond the right edge of the shown grid
- **THEN** the arrow sits on the right edge of the world area pointing right

#### Scenario: Station on the left, top or bottom edge
- **WHEN** the station footprint lies beyond the left, top or bottom edge of the shown grid
- **THEN** the arrow sits on that edge of the world area and points outward toward the station

#### Scenario: Arrow stays on the edge nearest the station
- **WHEN** the station lies diagonally off-screen
- **THEN** the arrow is placed on the world edge whose direction matches the station's larger offset, at a position along that edge as close as possible to the station's direction, clamped so the whole arrow stays inside the world area

#### Scenario: No arrow when the station is in view
- **WHEN** any tile of the station footprint is inside the shown grid, including when only part of the footprint has entered the grid
- **THEN** no station edge arrow is drawn

#### Scenario: Arrow disappears as the station enters the view
- **WHEN** the arrow is drawn and a camera pan, station glide or window resize brings any tile of the station footprint inside the shown grid
- **THEN** the next drawn frame has no station edge arrow and the arrow never overlaps the visible station

#### Scenario: Arrow reappears when the station leaves the view again
- **WHEN** the arrow is hidden because the station is in view and the camera then moves so every footprint tile is outside the shown grid again
- **THEN** the next drawn frame shows the station edge arrow on the matching edge

#### Scenario: No arrow when the station is unknown
- **WHEN** none of the station footprint tiles is known and the world is drawn
- **THEN** no station edge arrow is drawn

#### Scenario: Arrow is hidden while the full map is open
- **WHEN** the full map overlay is open
- **THEN** the station edge arrow is not drawn

#### Scenario: Arrow is static and non-interactive
- **WHEN** the world is drawn with the station edge arrow
- **THEN** the arrow does not blink or animate, does not respond to pointer input, and the HUD bar, minimap and game state are unchanged by it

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

### Requirement: Keyboard and map shortcuts during build mode
While build mode is active, keys `1` to `4` SHALL select catalogue part kinds and `Space` SHALL submit the turn; `M` and the minimap tap SHALL keep opening and closing the full map.

#### Scenario: M opens the map during build mode
- **WHEN** build mode is active and the player presses `M` or taps the minimap
- **THEN** the full map overlay opens and the armed part kind is unchanged

### Requirement: Resource quantities are drawn with their icons
Every cockpit quantity of a resource SHALL be drawn as the resource's pixel-art icon followed by its number, matching the station screen, the price pills and the part catalogue: the fuel gauge is preceded by the fuel icon, the oxygen gauge by the oxygen icon, and the scrap count by the scrap icon, with no `FUEL`, `O2` or `SCR` label text in the cockpit. The turn counter SHALL keep the text label `TURN`. The icons SHALL use the same shapes and colour families as the world sprites, drawn small enough to fit the cockpit top row.

#### Scenario: Cockpit shows resource icons instead of words
- **WHEN** the playing cockpit HUD is drawn
- **THEN** the fuel gauge, oxygen gauge and scrap count each have their resource icon beside the number and no `FUEL`, `O2` or `SCR` text label is drawn

#### Scenario: Turn counter keeps its word
- **WHEN** the playing cockpit HUD is drawn
- **THEN** the turn counter is drawn as `TURN` followed by its number

#### Scenario: Cockpit fits the narrow layout with icons
- **WHEN** the window width is below 720 px and the playing cockpit HUD is drawn
- **THEN** the resource icons, gauges and numbers stay inside the HUD bar without overlapping each other or the controls

### Requirement: Prose surfaces name resources in words
Prose surfaces (the starting dialogue, tutorial cue dialogues and the how-to-play panel) SHALL keep naming the resources in words and SHALL NOT place resource icons inline in sentences. The how-to-play panel's legend row is the only place icons and words sit side by side.

#### Scenario: Dialogues keep the resource words
- **WHEN** a tutorial cue dialogue or the starting dialogue is drawn
- **THEN** the resource names are written in words with no resource icon inline in the sentence
