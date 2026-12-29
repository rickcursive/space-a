# Spec Delta

## MODIFIED Requirements

### Requirement: Station tiles encode their sprite quadrant
Station footprint tiles SHALL carry a quadrant digit in the compact world tile string identifying which quarter of the 2x2 station sprite they draw: `0` top-left, `1` top-right, `2` bottom-left, `3` bottom-right. Non-station tiles SHALL keep encoding their existing second character: the rock variant for debris, the freighter part kind for freighter parts, and the remaining cycle count for mineable tiles.

#### Scenario: Station tiles carry quadrant codes
- **WHEN** the draw payload is produced with the station footprint visible
- **THEN** the four station footprint tiles encode quadrant digits `0`-`3` in footprint order, and their tile kind code is the station kind code

#### Scenario: Non-station tiles keep their variant digit
- **WHEN** the draw payload is produced for a viewport containing debris, mineable debris and ice tiles
- **THEN** the tile string length is unchanged and non-station tiles keep their existing second-character encoding: the rock variant for debris, the freighter part kind for freighter parts, and the remaining cycle count for mineable tiles

## REMOVED Requirements

### Requirement: Mineable tile rendering
**Reason**: Unhit mineable tiles no longer share one full-size intact sprite regardless of durability; the sprite now always matches the tile's remaining hits.
**Migration**: Use `Mineable tile rendering by remaining hits` in this delta.

## ADDED Requirements

### Requirement: Mineable tile rendering by remaining hits
Mineable debris SHALL be drawn as a rock with a distinct mineral marking so it reads as harvestable and differs from non-mineable debris. Ice SHALL be drawn as a crystalline or icy sprite in cool tones on a dark tile base, distinct from debris, the station and path highlights. Both SHALL draw one of five sprites per kind keyed only by remaining hits: the intact sprite at `5`, and damaged sprites at `1`-`4` shrinking as the count drops.

#### Scenario: Mineable debris reads as harvestable
- **WHEN** a mineable debris tile is revealed on the canvas
- **THEN** it is drawn as a rock with a distinct marking, different from a non-mineable debris tile

#### Scenario: Ice reads as ice
- **WHEN** an ice tile is revealed on the canvas
- **THEN** it is drawn as a cool-toned crystalline sprite on a dark tile base, distinct from debris, mineable debris, the station and any path highlight

#### Scenario: Untouched tiles draw their own remaining-hit sprite
- **WHEN** two unhit mineable tiles of the same kind with different initial cycle counts (for example 5 and 2) are revealed
- **THEN** the 5-cycle tile is drawn with the intact sprite and the lower-cycle tile is drawn with the damaged sprite matching its remaining count, so their initial durability is visible before any hit

#### Scenario: Remaining cycles are visible
- **WHEN** a mineable tile has fewer than 5 hits left
- **THEN** it is drawn with the damaged sprite matching its remaining hit count, different from the intact sprite and from the sprite of any other remaining count

#### Scenario: Damaged sprites read as mined
- **WHEN** a mineable tile is drawn in a damaged state
- **THEN** its sprite is a hand-drawn chipped or broken remnant, smaller and more broken the fewer hits remain (state `1` is the smallest remnant) and clearly smaller than the intact sprite, not a scaled copy, still carrying the mineral seam (debris) or crystal shading (ice) so it remains distinguishable from plain debris, empty space and the station
