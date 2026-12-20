# Spec Delta

## ADDED Requirements

### Requirement: Station sprite
The station tile SHALL be drawn as a pixel-art wheel/ring station sprite (ring, central hub and spokes) with a notched silhouette, a dark tile base, shaded tones and an outline, not a flat pale square. The station SHALL be visually distinct from the ship hull, from path arrows and from the other tile sprites.

#### Scenario: Station is drawn as a ring station
- **WHEN** the station tile is revealed on the canvas
- **THEN** it is drawn on a dark tile base as a ring with a central hub and spokes in cool blue-grey tones with a 1px outline, and its silhouette does not fill the whole tile square

#### Scenario: Docked ship stays readable over the station
- **WHEN** the ship is drawn on the station tile after docking
- **THEN** the station sprite and the ship sprite remain distinguishable, with the ring visible around the rocket

#### Scenario: Station is not confused with a path overlay
- **WHEN** a path arrow or target outline is drawn over or beside the station tile
- **THEN** the station reads as a shaded object on its dark base, not as a flat filled square
