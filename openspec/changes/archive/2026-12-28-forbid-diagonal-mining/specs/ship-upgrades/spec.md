# Spec Delta

## MODIFIED Requirements

### Requirement: Mining laser upgrades widen the laser range from level 0
The mining laser track SHALL start at level 0 and have a maximum level of 4. Each laser level SHALL increase the laser's range by 1, so the laser reaches a cross of radius `level + 1` around the ship: every tile on the ship's row or column at a distance of at most `level + 1`, and no diagonal tile. Range 1 (adjacent tiles only) at level 0, range 2 at level 1, range 3 at level 2, range 4 at level 3 and range 5 at level 4. The laser price table SHALL be 5 scrap to buy level 1, 15 scrap to buy level 2, 40 scrap to buy level 3 and 100 scrap to buy level 4, the same prices as the scanner. Buying a laser level SHALL NOT change the ship, queue, fuel, oxygen or world visibility; it widens the laser range for following turns.

#### Scenario: Laser starts at level 0
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the laser is at level 0 and only adjacent mineable tiles are within laser range

#### Scenario: Laser prices are 5, 15, 40 and 100
- **WHEN** the laser is at level 0, 1, 2 or 3 and the player buys the next level
- **THEN** the price is 5, 15, 40 or 100 scrap respectively and the laser level rises by one

#### Scenario: Laser level widens the range by one tile
- **WHEN** the laser is at level 2
- **THEN** the ship can fire at mineable tiles on its row or column at a distance of at most 3

#### Scenario: Diagonal tiles are outside the laser cross at every level
- **WHEN** the laser is at level 1 (range 2)
- **THEN** a mineable tile diagonally adjacent to the ship is not within laser range

#### Scenario: Laser at maximum level
- **WHEN** the laser is at level 4
- **THEN** its range is 5 and its buy option is disabled and activating it changes nothing

#### Scenario: Laser buy is disabled without enough parts
- **WHEN** the player holds fewer scrap than the laser's next price
- **THEN** the laser buy option is disabled and activating it does not change the run state

#### Scenario: Buying a laser level leaves the run untouched
- **WHEN** the player buys a laser level
- **THEN** fuel, oxygen, turn counter, ship position and visible tiles are unchanged
