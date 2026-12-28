# Spec Delta

## MODIFIED Requirements

### Requirement: Upgrade tracks and levels
The ship SHALL have five upgrade tracks bought with scrap at the station: fuel tank, oxygen tank, action slots, scanner and mining laser. The fuel tank and oxygen tank tracks SHALL each have 5 levels; the action slots track SHALL have 2 levels; the scanner track SHALL have levels 0 to 4 (maximum level 4); the mining laser track SHALL have levels 0 to 4 (maximum level 4). Every run SHALL start with all five tracks at level 0.

#### Scenario: A new run starts with no upgrades
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the fuel tank, oxygen tank, action slots, scanner and mining laser are at level 0

#### Scenario: Running level cannot exceed the maximum
- **WHEN** the player owns every level of a track
- **THEN** the buy option for that track is disabled and activating it changes nothing

### Requirement: Upgrades reset on a new run
All upgrade tracks SHALL reset to their starting levels when a new run starts from `START` or `PLAY AGAIN`: fuel tank, oxygen tank, action slots, scanner and mining laser to level 0. Upgrades SHALL persist across docking and undocking within the same run.

#### Scenario: Play again resets upgrades
- **WHEN** the player activates `PLAY AGAIN` after a run with purchased upgrades
- **THEN** the new run starts with the fuel tank, oxygen tank, action slots, scanner and mining laser at level 0, and the base maxima

#### Scenario: Upgrades persist across docking
- **WHEN** the player buys upgrades and then activates `UNDOCK`
- **THEN** the upgrades and their effects remain in effect

## ADDED Requirements

### Requirement: Mining laser upgrades widen the laser range from level 0
The mining laser track SHALL start at level 0 and have a maximum level of 4. Each laser level SHALL increase the laser's range by 1, so the laser reaches a Manhattan diamond of radius `level + 1` around the ship: range 1 (adjacent tiles only) at level 0, range 2 at level 1, range 3 at level 2, range 4 at level 3 and range 5 at level 4. The laser price table SHALL be 5 scrap to buy level 1, 15 scrap to buy level 2, 40 scrap to buy level 3 and 100 scrap to buy level 4, the same prices as the scanner. Buying a laser level SHALL NOT change the ship, queue, fuel, oxygen or world visibility; it widens the laser range for following turns.

#### Scenario: Laser starts at level 0
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the laser is at level 0 and only adjacent mineable tiles are within laser range

#### Scenario: Laser prices are 5, 15, 40 and 100
- **WHEN** the laser is at level 0, 1, 2 or 3 and the player buys the next level
- **THEN** the price is 5, 15, 40 or 100 scrap respectively and the laser level rises by one

#### Scenario: Laser level widens the range by one tile
- **WHEN** the laser is at level 2
- **THEN** the ship can fire at mineable tiles whose Manhattan distance is at most 3

#### Scenario: Laser at maximum level
- **WHEN** the laser is at level 4
- **THEN** its range is 5 and its buy option is disabled and activating it changes nothing

#### Scenario: Laser buy is disabled without enough parts
- **WHEN** the player holds fewer scrap than the laser's next price
- **THEN** the laser buy option is disabled and activating it does not change the run state

#### Scenario: Buying a laser level leaves the run untouched
- **WHEN** the player buys a laser level
- **THEN** fuel, oxygen, turn counter, ship position and visible tiles are unchanged
