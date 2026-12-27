# Spec Delta

## MODIFIED Requirements

### Requirement: Tile kinds
Each tile SHALL resolve to exactly one kind: empty space, non-mineable debris, mineable debris, ice, or the station. There SHALL be no fuel or oxygen salvage tile kind.

#### Scenario: Tile resolves to a kind
- **WHEN** a tile is generated for a coordinate
- **THEN** its kind is one of empty, debris, mineable debris, ice, or station

#### Scenario: No salvage tiles exist
- **WHEN** any tile of any world is resolved
- **THEN** it is never a fuel or oxygen salvage tile

### Requirement: Guaranteed corridor from start to station
For every seed, the generated world SHALL contain a simple cardinal path of
non-blocking tiles (the station corridor) connecting the ship's starting tile
to the station anchor tile, the top-left tile of the station footprint. The
corridor SHALL NOT pass through any non-anchor station footprint tile. No
blocking tile kind, present or future, SHALL be
generated on the corridor. The guarantee SHALL hold for any station distance
and offset, and the corridor SHALL be derived from the seed and the start and
station coordinates only.

#### Scenario: Every seed connects start to station
- **WHEN** a world is generated for any seed
- **THEN** a cardinal path of non-blocking tiles exists from the starting tile
  to the station anchor tile

#### Scenario: Station is never surrounded
- **WHEN** a world is generated for any seed
- **THEN** at least one neighbour of the station anchor tile is non-blocking and
  connected to the starting tile

#### Scenario: Start is never boxed in
- **WHEN** a world is generated for any seed
- **THEN** the starting tile can reach the station anchor tile without crossing a
  blocking tile

#### Scenario: Guarantee scales with distance
- **WHEN** the station is placed far from the starting tile
- **THEN** a non-blocking corridor still connects start and station, and
  non-corridor tiles keep their seeded tile kinds

#### Scenario: Corridor enters the station footprint only at its anchor
- **WHEN** a world is generated for any seed
- **THEN** no corridor tile other than its last tile is one of the three
  non-anchor station footprint tiles

#### Scenario: Blocking mineables are cleared from the corridor
- **WHEN** a corridor tile would otherwise seed as mineable debris or ice
- **THEN** it resolves to empty space, so the corridor guarantee still holds for every blocking kind

## ADDED Requirements

### Requirement: Seeded tile distribution
Non-corridor, non-ring tiles SHALL resolve from the seed and coordinate with this distribution: 70% empty space, 15% non-mineable debris, 5% mineable debris, 5% ice. The distribution SHALL NOT include fuel or oxygen salvage tiles.

#### Scenario: Distribution holds across the seeded world
- **WHEN** a large area of a world is generated from its seed
- **THEN** approximately 70% of tiles are empty, 15% non-mineable debris, 5% mineable debris and 5% ice, with no salvage tiles

#### Scenario: Seed and coordinate determine the kind
- **WHEN** the same coordinate is resolved in two worlds with the same seed
- **THEN** it has the same tile kind in both

### Requirement: Starting ring is cleared and stocked with mineables
The eight tiles adjacent to the ship's starting tile SHALL contain no debris and no seeded mineable tiles. Exactly two distinct ring tiles SHALL hold mineable tiles: one mineable debris tile and one ice tile. Their ring positions SHALL be chosen deterministically from the world seed, so the same seed places them identically and different seeds may place them differently.

#### Scenario: Ring holds one mineable debris and one ice
- **WHEN** a world is generated for any seed
- **THEN** among the eight tiles around the starting tile exactly one is mineable debris and exactly one is ice

#### Scenario: Ring has no other tiles
- **WHEN** a world is generated for any seed
- **THEN** every other tile in the starting ring is empty space

#### Scenario: Ring tiles are seed-deterministic
- **WHEN** two worlds are created with the same seed
- **THEN** the mineable debris and ice ring tiles are at the same coordinates in both worlds

#### Scenario: Different seeds may move the ring tiles
- **WHEN** worlds are generated with different seeds
- **THEN** the ring mineable debris and ice positions may differ between seeds

#### Scenario: Ring stays passable
- **WHEN** a world is generated for any seed
- **THEN** every starting-ring tile is non-blocking, so the corridor from start to station is never broken by the ring

#### Scenario: Ring tiles do not collide with corridor tiles
- **WHEN** a corridor tile falls on a ring coordinate
- **THEN** the ring's mineable placement wins and no salvage or debris is placed there

## REMOVED Requirements

### Requirement: Corridor salvage reaches the station at full pace
**Reason**: Fuel and oxygen salvage tiles no longer exist; the corridor carries no forced refill.
**Migration**: Ice and mineable debris off the corridor are the only harvestable supply; the station refill and upgrades cover the rest.

### Requirement: Starting ring is cleared and stocked
**Reason**: The starting ring no longer holds fuel or oxygen pickups; it holds mineable debris and ice instead.
**Migration**: Use `Starting ring is cleared and stocked with mineables` in this delta.
