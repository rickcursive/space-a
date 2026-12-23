# Spec Delta

## MODIFIED Requirements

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

## ADDED Requirements

### Requirement: Station tiles encode their sprite quadrant
Station footprint tiles SHALL carry a quadrant digit in the compact world tile string identifying which quarter of the 2x2 station sprite they draw: `0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right. Non-station tiles SHALL keep encoding their existing variant digit.

#### Scenario: Station tiles carry quadrant codes
- **WHEN** the draw payload is produced with the station footprint visible
- **THEN** the four station footprint tiles encode quadrant digits `0`-`3` in footprint order, and their tile kind code is the station kind code

#### Scenario: Non-station tiles keep their variant digit
- **WHEN** the draw payload is produced for a viewport containing debris and salvage tiles
- **THEN** the tile string length is unchanged and non-station tiles keep their existing variant digits
