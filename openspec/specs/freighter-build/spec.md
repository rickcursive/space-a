# freighter-build Specification

## Purpose

Defines the freighter under construction in the open world: entering and leaving build mode from the cockpit HUD, the builder HUD and its part catalogue, immediate tile placement with scrap pricing, the adjacency graph check, the per-turn placement budget, and how freighter part tiles render in the world and on the maps.

## Requirements

### Requirement: Cockpit tabs switch between the ship view and the build view
The cockpit HUD SHALL carry two icon-only tabs on its top edge: a spaceship tab showing the ship view and a wrench tab showing the build view. Activating the wrench tab SHALL enter build mode when the game is playing, no turn is executing, the dialogue is finished, the tutorial is not running and the queue is empty; otherwise it SHALL be dimmed and inert. Activating the spaceship tab SHALL be the only way to leave build mode. No `BUILD`/`EXIT` control or build key SHALL exist.

#### Scenario: Wrench tab enters build mode
- **WHEN** the game is playing, the queue is empty, nothing is executing and the tutorial is not running, and the player activates the wrench tab
- **THEN** the build view is shown in place of the ship view and the ship, queue, resources, turn and world are unchanged

#### Scenario: Spaceship tab leaves build mode
- **WHEN** build mode is active and the player activates the spaceship tab
- **THEN** build mode ends, the ship view is shown again and the ship, resources, turn and placed parts are unchanged

#### Scenario: Wrench tab is dimmed with a queued or executing turn
- **WHEN** the queue holds at least one action, or a turn is executing, and the player activates the wrench tab
- **THEN** build mode is not entered and the game state is unchanged

#### Scenario: Wrench tab is dimmed during dialogue, tutorial and other screens
- **WHEN** the starting dialogue is active, the guided tutorial is running, or a screen other than the playing screen is shown, and the player activates the wrench tab
- **THEN** build mode is not entered and the state does not change

#### Scenario: No build button or build key
- **WHEN** the playing cockpit HUD is drawn
- **THEN** no `BUILD` or `EXIT` control is drawn and pressing `B` does not change the cockpit view

### Requirement: Entering and leaving build mode change only HUD state
Entering build mode SHALL clear any armed ability and any hovered tile, and leaving it SHALL clear any armed part kind. Neither entering nor leaving SHALL change the ship, queue, resources, turn, visibility or world state.

#### Scenario: Entering build mode clears armed ability and hover
- **WHEN** Scan is armed and a tile is hovered and build mode is entered
- **THEN** Scan is disarmed and the hovered tile is cleared

#### Scenario: Leaving build mode clears the armed part kind
- **WHEN** a part kind is selected in the builder HUD and build mode is left
- **THEN** the armed part kind is cleared and no placement is pending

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

### Requirement: Part catalogue and scrap pricing
The part catalogue SHALL contain four freighter parts: Cockpit priced 8 scrap, Hull priced 3 scrap, Engine priced 12 scrap and Cargo priced 5 scrap. Placing a part SHALL deduct its price from the held scrap at placement time. A placement SHALL NOT occur when the held scrap is less than the part's price.

#### Scenario: Placing a part pays its price
- **WHEN** the player places a Hull part while holding 10 scrap
- **THEN** 3 scrap is deducted and 7 scrap remains

#### Scenario: Unaffordable placement is rejected
- **WHEN** the player selects a Cargo part while holding 4 scrap and taps a valid tile
- **THEN** no part is placed, the scrap is unchanged and the freighter is unchanged

### Requirement: Placement is immediate on a tapped known tile
While build mode is active, the player SHALL select a part kind from the catalogue and tap or click a world tile to place that part immediately on that tile, with no queue action and no submit. A tap SHALL place the part only on a known non-station tile that is not the ship's tile and does not already hold a freighter part, overwriting any debris, mineable debris or ice content. Placement SHALL NOT cost fuel, SHALL NOT tick the world and SHALL reveal no new tiles.

#### Scenario: A valid tap places the armed part
- **WHEN** build mode is active, the Cockpit part is selected, and the player taps a known empty tile that satisfies the adjacency rule
- **THEN** a Cockpit part appears on that tile, its price is deducted once and the world tick is unchanged

#### Scenario: Placing overwrites a known debris or ice tile
- **WHEN** the player taps a known debris, mineable debris or ice tile that satisfies the placement rules
- **THEN** the tile resolves to the placed freighter part and its debris or ice content is gone

#### Scenario: The ship tile rejects placement
- **WHEN** the player taps the tile the ship is standing on
- **THEN** no part is placed and the state is unchanged

#### Scenario: Station and unseen tiles reject placement
- **WHEN** the player taps a station tile or a tile outside the known set
- **THEN** no part is placed and the state is unchanged

#### Scenario: An occupied freighter tile rejects placement
- **WHEN** the player taps a tile that already holds a freighter part
- **THEN** no part is placed and the state is unchanged

#### Scenario: Placement reveals no fog and costs no fuel
- **WHEN** a part is placed
- **THEN** the known tile set is unchanged and the fuel is unchanged

### Requirement: Freighter part kinds expose connection ports
Each freighter part kind SHALL expose connection ports on fixed sides of its unrotated (north) sprite: Hull and Cargo on all four sides; Cockpit on east, west and south; Engine on north, east and west. Rotating the part by 90-degree steps SHALL turn its ports with it, so the screen sides that connect are the rotated port sides.

#### Scenario: Port sides at north rotation
- **WHEN** parts are placed with north rotation
- **THEN** a Hull or Cargo part connects on north, east, south and west, a Cockpit part connects on east, west and south and has no port on north, and an Engine part connects on north, east and west and has no port on south

#### Scenario: Rotation turns the ports
- **WHEN** a Cockpit part is placed with east rotation
- **THEN** its ports lie on the screen sides the north-rotation ports turn to: south, north and west, and the closed nose face lies on east

#### Scenario: Ports are mirrored by the renderer
- **WHEN** the world or the hover preview draws a part
- **THEN** the connected seam sides drawn match the ports the placement rule used for that part kind and rotation

### Requirement: Placement enforces the adjacency graph check
The first freighter part of a run SHALL be placeable on any tile that otherwise satisfies the placement rules. Every later freighter part SHALL be placed only on a tile orthogonally adjacent to an already placed freighter part with a mutual port on the shared edge. Every already placed orthogonal neighbour of the target tile SHALL form a mutual port seam with the new part; a target tile with any closed shared edge SHALL be rejected.

#### Scenario: First part can go anywhere known
- **WHEN** the run has no freighter parts yet, build mode is active and the player taps any known non-station non-ship tile
- **THEN** the part is placed there regardless of rotation

#### Scenario: Later part requires an adjacent freighter tile
- **WHEN** the freighter already has a part and the player taps a known tile that is not orthogonally adjacent to any freighter part
- **THEN** the placement is rejected and no scrap is deducted

#### Scenario: Adjacent part is accepted
- **WHEN** the freighter already has a part and the player taps a known tile orthogonally adjacent to an existing freighter part whose facing side has a port, with the armed part rotated so its facing side has a port too
- **THEN** the part is placed and the freighter grows by one tile

#### Scenario: Closed side rejects placement
- **WHEN** the player taps a tile adjacent to a placed part where the neighbour's facing side is closed (a Cockpit nose or an Engine exhaust) or the armed part has no port on the side facing that neighbour
- **THEN** the placement is rejected, no scrap is deducted and the hover preview shows the tile as not placeable

#### Scenario: Every shared edge must connect
- **WHEN** the tapped tile touches more than one placed part and one of those neighbours has no mutual port seam with the armed part
- **THEN** the placement is rejected and no scrap is deducted

#### Scenario: Placement is accepted when all shared edges connect
- **WHEN** the tapped tile touches more than one placed part and every neighbour forms a mutual port seam with the armed part at the build rotation
- **THEN** the part is placed

### Requirement: Placements per turn are capped by the action limit
Each turn SHALL allow at most as many placements as the ship's current action limit (base 4 plus the action slots upgrade). Once that many placements have been made in the turn, further taps SHALL NOT place parts and the catalogue controls SHALL be disabled until the turn ends.

#### Scenario: Budget caps placements in one turn
- **WHEN** the action limit is 4, build mode is active, and the player has placed 4 parts without ending the turn
- **THEN** a fifth tap places no part and the catalogue controls are disabled

#### Scenario: Upgraded limit allows more placements
- **WHEN** the action limit is 5 because of an action slots upgrade
- **THEN** up to 5 parts can be placed in one turn before the catalogue disables

### Requirement: Submit ends the turn from build mode
While build mode is active, activating `SUBMIT` SHALL end the turn: the world SHALL tick once (oxygen −1), the turn counter SHALL advance by one, the per-turn placement count SHALL reset to zero, and build mode SHALL stay active with the armed part kind preserved. With nothing placed in the turn, `SUBMIT` SHALL still end the turn once. Ending the turn SHALL follow the existing resource-loss rules.

#### Scenario: Submit ticks the world and keeps build mode
- **WHEN** build mode is active, two parts have been placed this turn, and the player activates `SUBMIT`
- **THEN** the turn ends, the turn counter advances, oxygen drops by one, the placed count resets to zero, and build mode is still active

#### Scenario: Submit with no placement still ends the turn
- **WHEN** build mode is active, no part was placed this turn, and the player activates `SUBMIT`
- **THEN** the turn ends, the turn counter advances and oxygen drops by one

### Requirement: Freighter parts block ship movement
A freighter part tile SHALL block ship movement like debris: a move action onto a freighter part SHALL follow the blocked-move rule and SHALL NOT enter the tile. Path selection SHALL route around known freighter part tiles as it does around known debris.

#### Scenario: A move into a freighter part is blocked
- **WHEN** a queued move targets a tile holding a freighter part
- **THEN** the ship does not enter the tile and the blocked-move rule applies

#### Scenario: Paths route around freighter parts
- **WHEN** the direct route to a destination crosses a known freighter part
- **THEN** the previewed and appended path goes around it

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

### Requirement: Connecting freighter parts fuse into one hull
A freighter part sprite SHALL adapt to its orthogonal neighbours at draw time only where both parts have a port on the shared screen side: on a mutual port seam the rounded rim SHALL be stretched past the seam by sampling the sprite interior out to the tile edge, and every side without a mutual port seam SHALL keep the rim. Merged seams SHALL keep a subtle panel bevel. The hover preview SHALL use the same port-aware drawing.

#### Scenario: Isolated part keeps its rounded outline
- **WHEN** a freighter part has no freighter part on any orthogonal neighbour
- **THEN** it is drawn with the rounded outline on all four sides

#### Scenario: Adjacent parts fuse on the shared side
- **WHEN** two freighter parts are orthogonally adjacent and both have a port on the shared screen side
- **THEN** both sprites extend past the shared tile edge with no gap, rim or outline between them, and the shared seam shows a light/dark bevel

#### Scenario: Closed side does not fuse
- **WHEN** two freighter parts are orthogonally adjacent and either part has no port on the shared screen side
- **THEN** both sprites keep their rounded rim on that side and no bevel is drawn there

#### Scenario: Rotated parts fuse on their rotated sides
- **WHEN** a Cockpit or Engine part is rotated and its port faces an adjacent part's port
- **THEN** the fusion appears on that screen side of the rotated sprite, not on an unrotated side

#### Scenario: Hover preview shows the fused seam
- **WHEN** build mode is active, a part kind is armed, and the player hovers a placeable tile orthogonally adjacent to a placed part whose facing port matches the preview's port
- **THEN** the preview sprite extends past the shared side like the placed part next to it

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

### Requirement: Freighter parts appear on the minimap and full map
The minimap and full map SHALL draw a freighter part tile as a freighter part tile kind when the tile is known, using the same fog-honest tile code as the world view, distinct from empty, debris, mineable debris, ice, station and unseen space.

#### Scenario: Minimap shows a placed part
- **WHEN** a freighter part is placed on a known tile inside the minimap window
- **THEN** the minimap cell shows the freighter part kind

#### Scenario: Full map shows a placed part
- **WHEN** the full map is opened after placing parts
- **THEN** every known freighter part is drawn as a freighter part tile and no unseen tile is drawn as a part
