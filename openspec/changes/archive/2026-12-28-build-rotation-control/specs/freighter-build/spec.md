# Spec Delta

## ADDED Requirements

### Requirement: Builder HUD carries a global rotate control
While build mode is active the HUD SHALL show one icon-only rotate control next to `SUBMIT`, drawn with a rotate-arrow. Activating it, or pressing `R`, SHALL advance the build rotation by 90 degrees through north, east, south, west and back to north, and SHALL change no ship, world, resource or placed state. Outside build mode the control SHALL not be shown or activatable.

#### Scenario: Rotate control cycles the build rotation
- **WHEN** build mode is active and the player activates the rotate control four times
- **THEN** the build rotation reads north, east, south, west and returns to north

#### Scenario: R key rotates like the control
- **WHEN** build mode is active and the player presses `R`
- **THEN** the build rotation advances one quarter turn, the same as activating the rotate control

#### Scenario: Rotate control is absent outside build mode
- **WHEN** the ship view is active
- **THEN** no rotate control is drawn and pressing `R` does not change any state

### Requirement: Rotation is shown in the HUD and the world preview
The build rotation SHALL be global to all part kinds and SHALL be reflected wherever the armed part is previewed: every catalogue control SHALL draw its part's world sprite turned to the current rotation, and the world hover preview SHALL draw the armed part turned to the current rotation.

#### Scenario: Catalogue sprites turn with the build rotation
- **WHEN** the build rotation is east
- **THEN** every catalogue control shows its part sprite rotated 90 degrees from north

#### Scenario: Hover preview turns with the build rotation
- **WHEN** build mode is active, a part kind is armed, the world tile is hovered and the build rotation is south
- **THEN** the preview sprite on that tile is drawn rotated 180 degrees from north

### Requirement: Placed parts keep the rotation they were placed with
A placed freighter part SHALL store the build rotation that was active at placement. Later changes to the build rotation SHALL NOT change any already placed part. A placed part SHALL render turned to its stored rotation, and its sprite SHALL keep the light/shadow shading on the top-left and bottom-right of the screen rather than rotating the shading with the sprite.

#### Scenario: Placing records the current rotation
- **WHEN** the build rotation is west, a part kind is armed and the player places it on a valid tile
- **THEN** that tile holds the part turned west

#### Scenario: Rotating after placement leaves placed parts alone
- **WHEN** a part was placed while the build rotation was east and the player then rotates the build rotation to south
- **THEN** the placed part still renders east and only the previews turn south

#### Scenario: Rotated part keeps top-left light
- **WHEN** a part is drawn at any of the four rotations
- **THEN** its bright face is on the top-left of the tile and its shadowed face is on the bottom-right

#### Scenario: Rotated parts survive a save round-trip
- **WHEN** a run with parts placed at different rotations is saved and restored
- **THEN** every restored part is present at its coordinate with its part kind and its placed rotation

## MODIFIED Requirements

### Requirement: Builder HUD swaps the ability row for the part catalogue
While build mode is active the bottom HUD SHALL keep the fuel, oxygen, scrap and turn row, the two cockpit tabs and the Submit button, and SHALL replace the ability slot row with the part catalogue: one control per freighter part showing its key digit, its world sprite at real tile size (drawn rotated to the current build rotation) and its scrap price, plus a placed counter showing the placements used this turn against the action limit. The part name text SHALL NOT be shown. A control SHALL be disabled when the part's price exceeds the held scrap or the budget is exhausted. There SHALL be no `EXIT` control: the spaceship tab is the only way back to the ship view.

#### Scenario: Builder HUD replaces the ability slots with the catalogue
- **WHEN** build mode is active
- **THEN** the HUD shows the fuel, oxygen, scrap, turn row, the two tabs, the four catalogue controls with digit, sprite and scrap price, the rotate control, the placed counter and `SUBMIT`, and no ability slot icons or `EXIT` control

#### Scenario: Catalogue controls show sprites without names
- **WHEN** build mode is active
- **THEN** each catalogue control draws its part's sprite and scrap price and no part name text

#### Scenario: Selecting a catalogue part arms it
- **WHEN** build mode is active, the part is affordable and the budget is not exhausted, and the player taps its catalogue control or presses its digit key
- **THEN** that part kind becomes the armed part kind, its control is highlighted and no tile changes

#### Scenario: Unaffordable or exhausted catalogue part is disabled
- **WHEN** the held scrap is less than a part's price or the per-turn placement budget is exhausted
- **THEN** that catalogue control is drawn disabled and activating it does not arm that part kind

### Requirement: Catalogue parts use the digit keys and fit every window
The catalogue controls SHALL be numbered `1` to `4` and the digit keys and HUD taps SHALL select the matching part kind. The builder HUD layout SHALL fit the logical buffer at wide and narrow window sizes without clipping or scrolling, using the same wrap and size rules as the cockpit HUD.

#### Scenario: Digit key selects a catalogue part
- **WHEN** build mode is active and the player presses `2`
- **THEN** the second catalogue part kind becomes the armed part kind

#### Scenario: Builder HUD works on narrow windows
- **WHEN** build mode is active in a window narrower than 720 px
- **THEN** the catalogue controls, rotate control, placed counter and `SUBMIT` fit inside the HUD bar so every control is drawn without clipping and is hit-testable

### Requirement: Freighter parts render as a world tile kind
A placed freighter part SHALL resolve to a freighter part tile kind, drawn on the world canvas with a per-part sprite distinct from empty space, debris, mineable debris, ice and the station, with the part kind visually distinguishable across Cockpit, Hull, Engine and Cargo. Each placed part SHALL draw turned to the rotation it was placed with; the tile encoding SHALL carry the part kind and the rotation. The world tile layer cache SHALL be invalidated when a part is placed so the new tile draws on the next frame.

#### Scenario: Placed part draws on the world canvas
- **WHEN** a Cockpit, Hull, Engine or Cargo part is placed on a visible known tile
- **THEN** that tile is drawn with the matching freighter part sprite on the next frame

#### Scenario: Part kinds are visibly distinct
- **WHEN** a Cockpit, a Hull, an Engine and a Cargo part are placed on visible tiles
- **THEN** each tile's sprite is distinct from the other part kinds and from every other tile kind

#### Scenario: Placed part draws at its placed rotation
- **WHEN** a part is placed while the build rotation is east
- **THEN** the tile draws the part sprite turned 90 degrees from north

#### Scenario: The static tile layer updates after placement
- **WHEN** a part is placed on a visible tile while the world is drawn
- **THEN** the rendered tile layer shows the new part without waiting for a camera move or pan
