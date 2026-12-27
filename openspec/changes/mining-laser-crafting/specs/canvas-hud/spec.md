# Spec Delta

## MODIFIED Requirements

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

### Requirement: Station tiles encode their sprite quadrant
Station footprint tiles SHALL carry a quadrant digit in the compact world tile string identifying which quarter of the 2x2 station sprite they draw: `0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right. Non-station tiles SHALL keep encoding their existing variant digit.

#### Scenario: Station tiles carry quadrant codes
- **WHEN** the draw payload is produced with the station footprint visible
- **THEN** the four station footprint tiles encode quadrant digits `0`-`3` in footprint order, and their tile kind code is the station kind code

#### Scenario: Non-station tiles keep their variant digit
- **WHEN** the draw payload is produced for a viewport containing debris, mineable debris and ice tiles
- **THEN** the tile string length is unchanged and non-station tiles keep their existing variant digits

## ADDED Requirements

### Requirement: Mineable tile rendering
Mineable debris SHALL be drawn as a rock with a distinct mineral marking so it reads as harvestable and differs from non-mineable debris. Ice SHALL be drawn as a crystalline or icy sprite in cool tones on a dark tile base, distinct from debris, from the station and from path highlights. Both SHALL show their remaining cycle count (for example cracks or an intensity change) so an exhausted-looking tile reads differently from a fresh one.

#### Scenario: Mineable debris reads as harvestable
- **WHEN** a mineable debris tile is revealed on the canvas
- **THEN** it is drawn as a rock with a distinct marking, different from a non-mineable debris tile

#### Scenario: Ice reads as ice
- **WHEN** an ice tile is revealed on the canvas
- **THEN** it is drawn as a cool-toned crystalline sprite on a dark tile base, distinct from debris, mineable debris, the station and any path highlight

#### Scenario: Remaining cycles are visible
- **WHEN** a mineable tile has been hit and its remaining cycle count is lower than its initial count
- **THEN** its drawn state differs from a fresh tile of the same kind

### Requirement: Execution feedback cues with mining
While a turn executes, the canvas SHALL show a visible cue for each outcome. A blocked move nudges the ship toward the debris and springs it back while the debris tile is revealed and flashes. A scan expands a ring over the eight neighbouring tiles. A laser hit on a mineable tile shows a laser beam or spark on the targeted tile and a floating gain amount in the resource's colour when it yields. The world tick flashes the oxygen gauge as oxygen drops. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Laser hit shows a mining cue
- **WHEN** a queued Laser action hits a mineable tile
- **THEN** a laser beam or spark plays on the targeted tile and, when the hit yields, a floating `+1`, `+2` or `+8` appears in the matching colour

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** the oxygen gauge flashes as oxygen drops and the fuel gauge does not flash

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen

## REMOVED Requirements

### Requirement: Salvage tile sprites
**Reason**: Fuel and oxygen salvage tiles no longer exist in the world.
**Migration**: Fuel and oxygen now come from mining ice, drawn by the mineable tile rendering requirement; the HUD gauge colour families are kept in the existing resource gauges requirement.

### Requirement: Execution feedback cues
**Reason**: The salvage pickup cue is removed with the salvage tiles; the replacement includes the laser mining cue.
**Migration**: Use `Execution feedback cues with mining` in this delta.
