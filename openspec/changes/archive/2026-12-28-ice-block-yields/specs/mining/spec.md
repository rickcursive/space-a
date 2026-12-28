# Spec Delta

## MODIFIED Requirements

### Requirement: Laser yields from mineable tiles
A laser hit on a mineable debris tile SHALL have a 50% chance to grant 1 scrap. A laser hit on an ice tile SHALL always yield (100% loot chance) and SHALL grant both oxygen and fuel: the first two hits on an ice tile SHALL each grant exactly 1 oxygen and 4 fuel; every later hit SHALL grant a varied 1 to 4 fuel and 0 to 1 oxygen. The hit that exhausts an ice tile SHALL also grant 1 scrap. A laser hit on non-mineable debris SHALL grant nothing. Every outcome SHALL be deterministic from the world seed, the tile coordinate and the hit index. The ring mineable debris at `(1,1)` always yields 1 scrap; the ring ice at `(-1,-1)` follows the general ice rule.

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
- **THEN** each hit yields the same fuel and oxygen amounts in both runs

#### Scenario: The tutorial ice is scripted
- **WHEN** the ring ice at `(-1,-1)` is hit on its first two hits
- **THEN** each yields 1 oxygen and 4 fuel for any seed, and its third hit follows the general later-hit roll (1 to 4 fuel, 0 to 1 oxygen) deterministically from the seed and also yields 1 scrap because it is the third and last cycle

#### Scenario: The tutorial debris is scripted
- **WHEN** the ring mineable debris at `(1,1)` is hit
- **THEN** it yields 1 scrap on every hit for any seed

### Requirement: Mineable tiles have finite hit cycles
Each mineable tile SHALL have an initial hit-cycle count derived deterministically from the world seed and the tile coordinate: 1 to 3 cycles for mineable debris and 2 to 5 cycles for ice. The static tutorial ring ice at `(-1,-1)` SHALL have 3 cycles and the ring mineable debris at `(1,1)` SHALL have 2 cycles. Every laser hit on a mineable tile, whether it yields or not, SHALL reduce the remaining count by one. When the count reaches zero the tile SHALL become empty space and no longer block movement or be mineable.

#### Scenario: A whiff still consumes a cycle
- **WHEN** a laser hit on a mineable tile yields nothing
- **THEN** its remaining cycle count decreases by one

#### Scenario: Exhausted tile becomes empty
- **WHEN** a mineable tile's remaining cycle count reaches zero
- **THEN** the tile resolves to empty space, stops blocking movement and can no longer be targeted by Laser

#### Scenario: Ice tiles have 2 to 5 cycles
- **WHEN** an ice tile is generated from any seed
- **THEN** its initial cycle count is between 2 and 5

#### Scenario: Cycles are seed-deterministic
- **WHEN** two worlds are generated with the same seed
- **THEN** every tile has the same initial cycle count in both worlds

#### Scenario: Exhausting a tile opens a path
- **WHEN** a mineable tile between two passable tiles is exhausted and the player selects the tile beyond it
- **THEN** the path may pass through the now-empty tile

### Requirement: Mining feedback on the canvas
Executing `Laser` SHALL show a visible cue at the targeted tile for its phase: a laser beam or spark on the tile, and a floating gain for each resource the hit yields, or a no-yield cue when it does not.

#### Scenario: Mining hit shows a cue
- **WHEN** a queued Laser action yields a part, or an ice hit yields oxygen and fuel (plus a part on the exhausting hit)
- **THEN** a laser cue plays on the targeted tile and a floating `+<amount>` gain appears in each yielded resource's colour, floating each resource whose amount is above zero (so an exhausting ice hit floats fuel, oxygen above zero and `+1` scrap)

#### Scenario: Mining whiff shows a cue
- **WHEN** a queued Laser action yields nothing
- **THEN** a laser cue plays on the targeted tile and no floating gain is shown

#### Scenario: Mineable tile shows its remaining cycles
- **WHEN** a mineable tile is revealed on the canvas
- **THEN** its drawn state reflects its remaining cycle count so a nearly exhausted tile reads differently from a fresh one
