# Spec Delta

## MODIFIED Requirements

### Requirement: Execution feedback cues
While a turn executes, the canvas SHALL show a visible cue for each outcome: a blocked move nudges the ship toward the debris and springs it back while the debris tile is revealed and flashes; a scan expands a ring over the eight neighbouring tiles; a salvage pickup shows a rising, fading ghost of the collected resource sprite, a floating "+2" in the resource's colour, and flashes the affected HUD gauge; the world tick flashes both gauges as fuel and oxygen drop. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Salvage shows a pickup cue
- **WHEN** a move enters a salvage tile
- **THEN** a ghost of that resource's sprite rises and fades on the pickup tile, a floating "+2" appears in the resource's colour (green for fuel, cyan for oxygen), and the matching HUD gauge flashes

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** both fuel and oxygen gauges flash as their values drop

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen

### Requirement: Salvage tile sprites
Fuel and oxygen salvage tiles SHALL each be drawn as a pixel-art sprite with a notched silhouette, a dark tile base and shaded tones rather than a flat coloured square: oxygen as a cluster of gas bubbles and fuel as a canister.

#### Scenario: Oxygen reads as a bubble cluster
- **WHEN** an oxygen salvage tile is revealed on the canvas
- **THEN** it is drawn as a cluster of gas bubbles in cyan tones on a dark tile base, distinct from a flat fill, from debris and from a path highlight

#### Scenario: Fuel reads as a canister
- **WHEN** a fuel salvage tile is revealed on the canvas
- **THEN** it is drawn as a canister in dark green tones on a dark tile base, distinct from a flat fill, from debris, from oxygen and from a path highlight

#### Scenario: Fuel gauge matches the canister colour
- **WHEN** the HUD draws the fuel gauge
- **THEN** its filled cells use the same green family as the fuel canister sprite, while the oxygen gauge keeps its cyan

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
The station tile SHALL be drawn as a pixel-art wheel/ring station sprite (ring, central hub and spokes) with a notched silhouette, a dark tile base, shaded tones and an outline, not a flat pale square. The station SHALL be visually distinct from the ship hull, from path arrows and from the other tile sprites.

#### Scenario: Station is drawn as a ring station
- **WHEN** the station tile is revealed on the canvas
- **THEN** it is drawn on a dark tile base as a ring with a central hub and spokes in yellow tones with a 1px outline, and its silhouette does not fill the whole tile square

#### Scenario: Docked ship stays readable over the station
- **WHEN** the ship is drawn on the station tile after docking
- **THEN** the station sprite and the ship sprite remain distinguishable, with the yellow ring visible around the red rocket

#### Scenario: Station is not confused with a path overlay
- **WHEN** a path arrow or target outline is drawn over or beside the station tile
- **THEN** the station reads as a shaded object on its dark base, not as a flat filled square
