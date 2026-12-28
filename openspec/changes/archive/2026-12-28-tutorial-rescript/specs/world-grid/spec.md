# Spec Delta

## MODIFIED Requirements

### Requirement: Starting ring is cleared and stocked with mineables
The starting ring SHALL be static and identical for every seed: the eight tiles adjacent to the ship's starting tile hold mineable debris at `(-1,-1)` and ice at `(1,1)`, and the other six ring tiles are empty space. No other debris or seeded mineable tile is placed in the ring. The corridor SHALL avoid the two ring mineable tiles so it is never broken by them.

#### Scenario: Ring holds one mineable debris and one ice
- **WHEN** a world is generated for any seed
- **THEN** among the eight tiles around the starting tile exactly one is mineable debris and exactly one is ice

#### Scenario: Ring positions are fixed
- **WHEN** a world is generated for any seed
- **THEN** the mineable debris is at `(-1,-1)` and the ice is at `(1,1)` relative to the start

#### Scenario: Ring has no other tiles
- **WHEN** a world is generated for any seed
- **THEN** every other tile in the starting ring is empty space

#### Scenario: Ring tiles are seed-independent
- **WHEN** two worlds are created with different seeds
- **THEN** the mineable debris and ice ring tiles are at the same coordinates in both worlds

#### Scenario: Ring tiles do not collide with corridor tiles
- **WHEN** a corridor path would pass through a ring mineable tile
- **THEN** the corridor routes around it so the tile kind stays the ring's mineable placement
