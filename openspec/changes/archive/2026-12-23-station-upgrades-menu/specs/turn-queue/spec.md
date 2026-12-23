# Spec Delta

## MODIFIED Requirements

### Requirement: Turn limit N
The turn's action limit N SHALL be the base limit of 4 plus the ship's action slots upgrade level (0 to 2), so N is 4, 5 or 6 for a given run. The action limit SHALL stay constant across turns within a run and change only when an action slots upgrade is bought at the station.

#### Scenario: Limit is constant
- **WHEN** consecutive turns are played with no upgrade purchase in between
- **THEN** each turn allows the same maximum number of actions

#### Scenario: Base limit at the start of a run
- **WHEN** a run starts with no action slots upgrades
- **THEN** every turn allows at most 4 actions

#### Scenario: Upgraded limit applies to following turns
- **WHEN** the player buys an action slots upgrade at the station and undocks
- **THEN** following turns allow one more action than before, up to 6
