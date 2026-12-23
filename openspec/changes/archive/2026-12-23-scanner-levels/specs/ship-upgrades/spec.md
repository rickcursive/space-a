# Spec Delta

## MODIFIED Requirements

### Requirement: Upgrade tracks and levels
The ship SHALL have four upgrade tracks bought with salvage parts at the station: fuel tank, oxygen tank, action slots, and scanner. The fuel tank and oxygen tank tracks SHALL each have 5 levels; the action slots track SHALL have 2 levels; the scanner track SHALL have 4 levels. Every run SHALL start with the fuel tank, oxygen tank and action slots at level 0 and the scanner at level 1.

#### Scenario: A new run starts with no upgrades
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the fuel tank, oxygen tank and action slots are at level 0 and the scanner is at level 1

#### Scenario: Running level cannot exceed the maximum
- **WHEN** the player owns every level of a track
- **THEN** the buy option for that track is disabled and activating it changes nothing

### Requirement: Upgrade price doubles per level
The price of the next level of the fuel tank, oxygen tank and action slots tracks SHALL be 3 salvage parts at level 0 and SHALL double for each level already owned: 3, 6, 12, 24, 48. Buying a level SHALL deduct its price from salvage parts and raise that track's level by one. Buying an upgrade SHALL NOT change fuel, oxygen, the turn counter or the ship position.

#### Scenario: First level costs 3 parts
- **WHEN** the player buys a level-0 fuel tank, oxygen tank or action slots upgrade with at least 3 parts
- **THEN** the track becomes level 1 and salvage parts decrease by 3

#### Scenario: Prices double with level
- **WHEN** the next level of a fuel tank, oxygen tank or action slots track is levels 1, 2, 3 or 4
- **THEN** the price is 6, 12, 24 or 48 parts respectively

#### Scenario: Buy is disabled without enough parts
- **WHEN** the player holds fewer parts than the next level's price
- **THEN** that track's buy option is disabled and activating it does not change the run state

#### Scenario: Buying leaves the run untouched
- **WHEN** the player buys an upgrade
- **THEN** fuel, oxygen, turn counter and ship position are unchanged

### Requirement: Upgrades reset on a new run
All upgrade tracks SHALL reset to their starting levels when a new run starts from `START` or `PLAY AGAIN`: fuel tank, oxygen tank and action slots to level 0, and the scanner to level 1. Upgrades SHALL persist across docking and undocking within the same run.

#### Scenario: Play again resets upgrades
- **WHEN** the player activates `PLAY AGAIN` after a run with purchased upgrades
- **THEN** the new run starts with the fuel tank, oxygen tank and action slots at level 0, the scanner at level 1, and the base maxima

#### Scenario: Upgrades persist across docking
- **WHEN** the player buys upgrades and then activates `UNDOCK`
- **THEN** the upgrades and their effects remain in effect

## ADDED Requirements

### Requirement: Scanner upgrades widen the scan radius
The scanner track SHALL start at level 1 and have 4 levels. Each scanner level SHALL increase the scanner's tile radius by 1, so a `Scan` action reveals a Manhattan diamond of radius `level + 1` around the ship. The scanner price table SHALL be 5 parts for level 2, 15 parts for level 3, and 40 parts for level 4; these prices SHALL NOT use the doubling formula of the other tracks. Buying a scanner level SHALL NOT change the ship, queue, fuel, oxygen or world visibility until a `Scan` executes.

#### Scenario: Scanner starts at level 1
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the scanner is at level 1 and scanning reveals the radius-2 diamond

#### Scenario: Scanner prices are 5, 15 and 40
- **WHEN** the scanner is at level 1, 2 or 3 and the player buys the next level
- **THEN** the price is 5, 15 or 40 parts respectively and the scanner level rises by one

#### Scenario: Scanner at maximum level
- **WHEN** the scanner is at level 4
- **THEN** its buy option is disabled and activating it changes nothing

#### Scenario: Scanner buy is disabled without enough parts
- **WHEN** the player holds fewer parts than the scanner's next price
- **THEN** the scanner buy option is disabled and activating it does not change the run state

#### Scenario: Buying a scanner level leaves the world untouched
- **WHEN** the player buys a scanner level
- **THEN** fuel, oxygen, turn counter, ship position and visible tiles are unchanged
