## MODIFIED Requirements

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

## ADDED Requirements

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
- **THEN** the single-touch tile preview / two-tap commit behaviour applies as before
