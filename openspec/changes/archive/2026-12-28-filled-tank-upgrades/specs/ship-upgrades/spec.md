# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Tank upgrades raise the maximum only`
- TO: `### Requirement: Tank upgrades raise the maximum and fill the new slots`

## MODIFIED Requirements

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

### Requirement: Upgrade price doubles per level
The price of the next level of the fuel tank, oxygen tank and action slots tracks SHALL be 3 salvage parts at level 0 and SHALL double for each level already owned: 3, 6, 12, 24, 48. Buying a level SHALL deduct its price from salvage parts and raise that track's level by one. Buying an upgrade SHALL NOT change the turn counter or ship position; only a tank upgrade changes current fuel or oxygen.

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
- **WHEN** the player buys an action slots or scanner upgrade
- **THEN** fuel, oxygen, turn counter and ship position are unchanged

#### Scenario: Buying a tank upgrade fills the new slots
- **WHEN** the player buys a fuel tank or oxygen tank upgrade
- **THEN** fuel or oxygen respectively rises by that level's gain, and the turn counter and ship position are unchanged
