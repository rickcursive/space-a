# Spec Delta

## ADDED Requirements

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
