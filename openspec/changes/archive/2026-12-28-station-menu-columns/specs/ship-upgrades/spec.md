# Spec Delta

## MODIFIED Requirements

### Requirement: Upgrade tracks and levels
The ship SHALL have four upgrade tracks bought with scrap at the station: fuel tank, oxygen tank, action slots, and scanner. The fuel tank and oxygen tank tracks SHALL each have 5 levels; the action slots track SHALL have 2 levels; the scanner track SHALL have levels 0 to 4 (maximum level 4). Every run SHALL start with all four tracks at level 0.

#### Scenario: A new run starts with no upgrades
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the fuel tank, oxygen tank, action slots and scanner are at level 0

#### Scenario: Running level cannot exceed the maximum
- **WHEN** the player owns every level of a track
- **THEN** the buy option for that track is disabled and activating it changes nothing

### Requirement: Upgrade price doubles per level
The price of the next level of the fuel tank, oxygen tank and action slots tracks SHALL be 3 scrap at level 0 and SHALL double for each level already owned: 3, 6, 12, 24, 48. Buying a level SHALL deduct its price from scrap and raise that track's level by one. Buying an upgrade SHALL NOT change fuel, oxygen, the turn counter or the ship position.

#### Scenario: First level costs 3 parts
- **WHEN** the player buys a level-0 fuel tank, oxygen tank or action slots upgrade with at least 3 scrap
- **THEN** the track becomes level 1 and scrap decreases by 3

#### Scenario: Prices double with level
- **WHEN** the next level of a fuel tank, oxygen tank or action slots track is levels 1, 2, 3 or 4
- **THEN** the price is 6, 12, 24 or 48 scrap respectively

#### Scenario: Buy is disabled without enough parts
- **WHEN** the player holds fewer scrap than the next level's price
- **THEN** that track's buy option is disabled and activating it does not change the run state

#### Scenario: Buying leaves the run untouched
- **WHEN** the player buys an upgrade
- **THEN** fuel, oxygen, turn counter and ship position are unchanged

### Requirement: Scanner upgrades widen the scan radius from level 0
The scanner track SHALL start at level 0 and have a maximum level of 4. Each scanner level SHALL increase the scanner's tile radius by 1, so a `Scan` action reveals a Manhattan diamond of radius `level + 2` around the ship: radius 2 (12 tiles) at level 0, radius 3 (24 tiles) at level 1, radius 4 (40 tiles) at level 2, radius 5 (60 tiles) at level 3 and radius 6 (84 tiles) at level 4. The scanner price table SHALL be 5 scrap to buy level 1, 15 scrap to buy level 2, 40 scrap to buy level 3 and 100 scrap to buy level 4; these prices SHALL NOT use the doubling formula of the other tracks. Buying a scanner level SHALL NOT change the ship, queue, fuel, oxygen or world visibility until a `Scan` executes.

#### Scenario: Scanner starts at level 0
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the scanner is at level 0 and scanning reveals the radius-2 diamond

#### Scenario: Scanner prices are 5, 15, 40 and 100
- **WHEN** the scanner is at level 0, 1, 2 or 3 and the player buys the next level
- **THEN** the price is 5, 15, 40 or 100 scrap respectively and the scanner level rises by one

#### Scenario: Scanner at maximum level
- **WHEN** the scanner is at level 4
- **THEN** its buy option is disabled and activating it changes nothing

#### Scenario: Scanner buy is disabled without enough parts
- **WHEN** the player holds fewer scrap than the scanner's next price
- **THEN** the scanner buy option is disabled and activating it does not change the run state

#### Scenario: Buying a scanner level leaves the world untouched
- **WHEN** the player buys a scanner level
- **THEN** fuel, oxygen, turn counter, ship position and visible tiles are unchanged
