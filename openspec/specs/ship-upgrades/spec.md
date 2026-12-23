# ship-upgrades Specification

## Purpose

Defines the ship upgrades bought at the station with salvage parts: the three upgrade tracks, their levels and effects, the doubling price, purchase gating, and when upgrades reset.

## Requirements

### Requirement: Upgrade tracks and levels
The ship SHALL have three upgrade tracks bought with salvage parts at the station: fuel tank, oxygen tank, and action slots. The fuel tank and oxygen tank tracks SHALL each have 5 levels; the action slots track SHALL have 2 levels. Every run SHALL start with all tracks at level 0.

#### Scenario: A new run starts with no upgrades
- **WHEN** a run starts from `START` or `PLAY AGAIN`
- **THEN** the fuel tank, oxygen tank and action slots are all at level 0

#### Scenario: Running level cannot exceed the maximum
- **WHEN** the player owns every level of a track
- **THEN** the buy option for that track is disabled and activating it changes nothing

### Requirement: Tank upgrades raise the maximum only
Each fuel tank level SHALL raise the maximum fuel by 4, taking it from 42 to 62 at level 5. Each oxygen tank level SHALL raise the maximum oxygen by 2, taking it from 8 to 18 at level 5. Buying a tank level SHALL NOT change the current fuel or oxygen.

#### Scenario: Fuel tank level raises the cap
- **WHEN** the player buys a fuel tank level while fuel is 30 of 42
- **THEN** maximum fuel becomes 46 and current fuel stays 30

#### Scenario: Oxygen tank level raises the cap
- **WHEN** the player buys an oxygen tank level while oxygen is 8 of 8
- **THEN** maximum oxygen becomes 10 and current oxygen stays 8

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
The price of the next level of any upgrade track SHALL be 3 salvage parts at level 0 and SHALL double for each level already owned: 3, 6, 12, 24, 48. Buying a level SHALL deduct its price from salvage parts and raise that track's level by one. Buying an upgrade SHALL NOT change fuel, oxygen, the turn counter or the ship position.

#### Scenario: First level costs 3 parts
- **WHEN** the player buys a level-0 upgrade track with at least 3 parts
- **THEN** the track becomes level 1 and salvage parts decrease by 3

#### Scenario: Prices double with level
- **WHEN** the next level of a track is levels 1, 2, 3 or 4
- **THEN** the price is 6, 12, 24 or 48 parts respectively

#### Scenario: Buy is disabled without enough parts
- **WHEN** the player holds fewer parts than the next level's price
- **THEN** that track's buy option is disabled and activating it does not change the run state

#### Scenario: Buying leaves the run untouched
- **WHEN** the player buys an upgrade
- **THEN** fuel, oxygen, turn counter and ship position are unchanged

### Requirement: Upgrades reset on a new run
All upgrade tracks SHALL reset to level 0 when a new run starts from `START` or `PLAY AGAIN`. Upgrades SHALL persist across docking and undocking within the same run.

#### Scenario: Play again resets upgrades
- **WHEN** the player activates `PLAY AGAIN` after a run with purchased upgrades
- **THEN** the new run starts with all upgrade tracks at level 0 and the base maxima

#### Scenario: Upgrades persist across docking
- **WHEN** the player buys upgrades and then activates `UNDOCK`
- **THEN** the upgrades and upgraded maxima remain in effect
