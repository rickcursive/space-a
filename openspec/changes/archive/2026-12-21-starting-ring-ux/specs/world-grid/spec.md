# Spec Delta

## ADDED Requirements

### Requirement: Starting ring is cleared and stocked
The eight tiles adjacent to the ship's starting tile SHALL contain no debris and no seeded salvage. Exactly two distinct ring tiles SHALL hold salvage: one fuel canister and one oxygen pickup. Their ring positions SHALL be chosen deterministically from the world seed, so the same seed places them identically and different seeds may place them differently. No corridor salvage SHALL be scheduled on a ring tile.

#### Scenario: Ring holds exactly one canister and one oxygen
- **WHEN** a world is generated for any seed
- **THEN** among the eight tiles around the starting tile exactly one is fuel salvage and exactly one is oxygen salvage

#### Scenario: Ring has no debris or other tiles
- **WHEN** a world is generated for any seed
- **THEN** every other tile in the starting ring is empty space

#### Scenario: Ring salvage is seed-deterministic
- **WHEN** two worlds are created with the same seed
- **THEN** the fuel and oxygen ring tiles are at the same coordinates in both worlds

#### Scenario: Different seeds may move the ring salvage
- **WHEN** worlds are generated with different seeds
- **THEN** the fuel and oxygen ring positions may differ between seeds

#### Scenario: Ring salvage does not collide with corridor salvage
- **WHEN** a corridor salvage pickup is scheduled
- **THEN** it is never placed on a tile in the starting ring, and the starting ring keeps exactly one fuel and one oxygen pickup

#### Scenario: Ring stays passable
- **WHEN** a world is generated for any seed
- **THEN** every starting-ring tile is non-blocking, so the corridor from start to station is never broken by the ring
