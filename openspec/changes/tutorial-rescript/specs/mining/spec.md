# Spec Delta

## MODIFIED Requirements

### Requirement: Laser yields from mineable tiles
A mineable debris hit SHALL grant scrap by hit index: hits 1-2 give exactly 1 scrap, later hits give 1 with 50% chance, the exhausting hit gives 1 extra. An ice hit SHALL grant oxygen and fuel: hits 1-2 give exactly 1 oxygen and 4 fuel, later hits 1-4 fuel and 0-1 oxygen, the exhausting hit also gives 1 scrap. Non-mineable debris yields nothing. Outcomes are deterministic per seed, coordinate and hit index. Ring debris `(-1,-1)` (3 cycles) and ring ice `(1,1)` (2 cycles) follow these rules.

#### Scenario: Mineable debris first two hits grant a scrap
- **WHEN** a laser hit is the first or the second hit on a mineable debris tile
- **THEN** scrap increases by 1 and no fuel or oxygen changes

#### Scenario: Mineable debris later hits roll for a scrap
- **WHEN** a laser hit is the third or a later hit on a mineable debris tile
- **THEN** scrap increases by 1 or stays unchanged, deterministically from the seed, the tile coordinate and the hit index

#### Scenario: Exhausting a mineable debris tile grants a scrap
- **WHEN** a laser hit brings a mineable debris tile's remaining cycles to zero
- **THEN** that hit increases scrap by 1 in addition to its own roll (so up to 2 scrap on one hit)

#### Scenario: Non-exhausting later debris hits grant no extra scrap
- **WHEN** a laser hit is a later hit on a mineable debris tile and leaves at least one cycle
- **THEN** scrap only changes by that hit's roll (0 or 1)

#### Scenario: Mineable debris yields a part
- **WHEN** a laser hit on a mineable debris tile rolls its part outcome
- **THEN** scrap increases by 1 and no fuel or oxygen changes

#### Scenario: Mineable debris whiffs
- **WHEN** a laser hit on a mineable debris tile rolls its empty outcome
- **THEN** scrap, fuel and oxygen are unchanged

#### Scenario: Ice yields oxygen
- **WHEN** a laser hit is the first or the second hit on an ice tile
- **THEN** oxygen increases by 1 and fuel increases by 4

#### Scenario: Ice yields fuel
- **WHEN** a laser hit is the third or a later hit on an ice tile
- **THEN** fuel increases by a deterministic amount between 1 and 4 and oxygen increases by a deterministic amount between 0 and 1

#### Scenario: Ice never yields nothing
- **WHEN** any laser hit resolves on an ice tile
- **THEN** fuel increases by at least 1 and oxygen increases by 0 or more

#### Scenario: Exhausting an ice tile yields a scrap
- **WHEN** a laser hit brings an ice tile's remaining cycles to zero
- **THEN** that hit also increases scrap by 1, in addition to its oxygen and fuel

#### Scenario: Non-exhausting ice hits yield no scrap
- **WHEN** a laser hit leaves at least one cycle on an ice tile
- **THEN** scrap is unchanged

#### Scenario: Non-mineable debris yields nothing
- **WHEN** a laser hit targets a non-mineable debris tile
- **THEN** scrap, fuel and oxygen are unchanged and the tile remains

#### Scenario: The same seed and hits give the same yields
- **WHEN** two runs with the same seed mine the same tile on the same hit indices
- **THEN** each hit yields the same scrap, fuel and oxygen amounts in both runs

#### Scenario: The tutorial debris is scripted
- **WHEN** the ring mineable debris at `(-1,-1)` is hit on its first two hits
- **THEN** each grants 1 scrap for any seed, and its third, exhausting hit grants 1 scrap plus its later-hit roll (1 to 2 scrap, deterministic from the seed)

#### Scenario: The tutorial ice is scripted
- **WHEN** the ring ice at `(1,1)` is hit on its first and second hits
- **THEN** each yields 1 oxygen and 4 fuel for any seed, and the second, exhausting hit also grants 1 scrap

### Requirement: Mineable tiles have finite hit cycles
Each mineable tile SHALL have an initial hit-cycle count derived deterministically from the world seed and the tile coordinate, between 2 and 5 for both mineable debris and ice. The tutorial ring debris at `(-1,-1)` SHALL have 3 cycles and the ring ice at `(1,1)` SHALL have 2 cycles. Every laser hit reduces the count by one; at zero the tile becomes empty space and no longer blocks movement or can be mined.

#### Scenario: A whiff still consumes a cycle
- **WHEN** a laser hit on a mineable tile yields nothing
- **THEN** its remaining cycle count decreases by one

#### Scenario: Exhausted tile becomes empty
- **WHEN** a mineable tile's remaining cycle count reaches zero
- **THEN** the tile resolves to empty space, stops blocking movement and can no longer be targeted by Laser

#### Scenario: Ice tiles have 2 to 5 cycles
- **WHEN** an ice tile is generated from any seed
- **THEN** its initial cycle count is between 2 and 5

#### Scenario: Mineable debris tiles have 2 to 5 cycles
- **WHEN** a mineable debris tile is generated from any seed
- **THEN** its initial cycle count is between 2 and 5

#### Scenario: Cycles are seed-deterministic
- **WHEN** two worlds are generated with the same seed
- **THEN** every tile has the same initial cycle count in both worlds

#### Scenario: Exhausting a tile opens a path
- **WHEN** a mineable tile between two passable tiles is exhausted and the player selects the tile beyond it
- **THEN** the path may pass through the now-empty tile
