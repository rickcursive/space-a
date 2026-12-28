# ship-upgrades Specification

## Purpose

Defines the ship upgrades bought at the station with scrap: the three upgrade tracks, their levels and effects, the doubling price, purchase gating, and when upgrades reset.

## Requirements

### Requirement: Upgrade tracks and levels
The ship SHALL have five upgrade tracks bought with scrap at the station: fuel tank, oxygen tank, action slots, scanner and mining laser. The fuel tank and oxygen tank tracks SHALL each have 5 levels; the action slots track SHALL have 2 levels; the scanner track SHALL have levels 0 to 4 (maximum level 4); the mining laser track SHALL have levels 0 to 4 (maximum level 4). Every run SHALL start with all five tracks at level 0.

#### Scenario: A new run starts with no upgrades
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the fuel tank, oxygen tank, action slots, scanner and mining laser are at level 0

#### Scenario: Running level cannot exceed the maximum
- **WHEN** the player owns every level of a track
- **THEN** the buy option for that track is disabled and activating it changes nothing

### Requirement: Tank upgrades raise the maximum and fill the new slots
Each fuel tank level SHALL raise the maximum fuel by 4, taking it from 42 to 62 at level 5. Each oxygen tank level SHALL raise the maximum oxygen by 2, taking it from 8 to 18 at level 5. Buying a fuel tank or oxygen tank level SHALL also raise current fuel or oxygen, respectively, by the same gain, so the new gap between maximum and current is zero: the tank lands at its new maximum.

#### Scenario: Fuel tank level raises the cap
- **WHEN** the player buys a fuel tank level while fuel is 30 of 42
- **THEN** maximum fuel becomes 46 and current fuel becomes 34

#### Scenario: Oxygen tank level raises the cap
- **WHEN** the player buys an oxygen tank level while oxygen is 4 of 8
- **THEN** maximum oxygen becomes 10 and current oxygen becomes 6

#### Scenario: Full tank stays full after an upgrade
- **WHEN** the player buys a fuel tank level while fuel is 42 of 42
- **THEN** maximum fuel becomes 46 and current fuel becomes 46

#### Scenario: Fuel tank at maximum level
- **WHEN** the player owns all 5 fuel tank levels
- **THEN** maximum fuel is 62 and the fuel tank cannot be bought again

#### Scenario: Oxygen tank at maximum level
- **WHEN** the player owns all 5 oxygen tank levels
- **THEN** maximum oxygen is 18 and the oxygen tank cannot be bought again

### Requirement: Action slot upgrades raise the turn action limit
Each action slots level SHALL raise the turn action limit by 1, from the base of 4 up to 6 at level 2. The queue limit, reachable-tile preview, ability slot reservation and HUD queue slots SHALL all use the upgraded action limit. World generation and the corridor salvage schedule SHALL stay on the base limit of 4.

#### Scenario: Action slot level raises the limit
- **WHEN** the player buys the first action slots level
- **THEN** the turn accepts up to 5 queued actions and the HUD shows 5 queue slots

#### Scenario: Action slots at maximum level
- **WHEN** the player owns both action slots levels
- **THEN** the turn accepts up to 6 queued actions and the action slots track cannot be bought again

#### Scenario: Reachability uses the upgraded limit
- **WHEN** the action limit is 5 and the queue is empty
- **THEN** tiles up to 5 cardinal moves away are highlighted as reachable

### Requirement: Upgrade price doubles per level
The price of the next level of the fuel tank, oxygen tank and action slots tracks SHALL be 3 scrap at level 0 and SHALL double for each level already owned: 3, 6, 12, 24, 48. Buying a level SHALL deduct its price from scrap and raise that track's level by one. Buying an upgrade SHALL NOT change the turn counter or the ship position; only a tank upgrade changes current fuel or oxygen.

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
- **WHEN** the player buys an action slots or scanner upgrade
- **THEN** fuel, oxygen, turn counter and ship position are unchanged

#### Scenario: Buying a tank upgrade fills the new slots
- **WHEN** the player buys a fuel tank or oxygen tank upgrade
- **THEN** fuel or oxygen respectively rises by that level's gain, and the turn counter and ship position are unchanged

### Requirement: Upgrades reset on a new run
All upgrade tracks SHALL reset to their starting levels when a new run starts from `START` or `PLAY AGAIN`: fuel tank, oxygen tank, action slots, scanner and mining laser to level 0. Upgrades SHALL persist across docking and undocking within the same run.

#### Scenario: Play again resets upgrades
- **WHEN** the player activates `PLAY AGAIN` after a run with purchased upgrades
- **THEN** the new run starts with the fuel tank, oxygen tank, action slots, scanner and mining laser at level 0, and the base maxima

#### Scenario: Upgrades persist across docking
- **WHEN** the player buys upgrades and then activates `UNDOCK`
- **THEN** the upgrades and their effects remain in effect

### Requirement: Tanks never exceed capacity
Current fuel and oxygen SHALL never exceed the ship's current tank maximum (the starting amount raised by owned tank upgrade levels). Every gain from mining ice SHALL be capped at the remaining room in that tank, so a hit that rolls more than the room left lands exactly at the maximum. Restoring a saved run SHALL clamp the stored fuel and oxygen to the current maxima.

#### Scenario: Ice yield is limited by remaining room
- **WHEN** a laser hit on ice rolls 4 fuel while fuel is 2 below its maximum
- **THEN** fuel becomes the maximum and no more

#### Scenario: Ice yield at full tank is not added
- **WHEN** a laser hit on ice rolls fuel or oxygen while that tank is already at its maximum
- **THEN** that tank stays at its maximum

#### Scenario: Restored save is clamped to the tank cap
- **WHEN** a saved run holds fuel or oxygen above the current tank maximum
- **THEN** the restored run's fuel or oxygen is clamped to the maximum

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
