# Spec Delta

## ADDED Requirements

### Requirement: Middle-mouse drag pans the camera
While the world is drawn, dragging with the middle mouse button over the canvas SHALL pan the camera 1:1 with the pointer in logical pixels, moving the camera anchor and rendered camera together so tiles, overlays, the ship, the tile menu and hover hit-testing stay aligned. Panning SHALL work whenever the world is drawn and SHALL be disabled on the title and help screens. Touch panning, wheel and zoom are out of scope.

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

## MODIFIED Requirements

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
