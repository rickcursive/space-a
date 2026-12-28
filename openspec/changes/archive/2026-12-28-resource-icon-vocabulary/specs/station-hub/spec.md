# Spec Delta

## MODIFIED Requirements

### Requirement: Scrap from mining
Every run SHALL start with zero scrap. A laser hit on a mineable debris tile SHALL add exactly one scrap with a 50% chance (the static tutorial debris at `(-1,-1)` always adds one). Scrap SHALL only be spent at the station on refuel and upgrades. Moving onto any passable tile SHALL NOT change scrap, fuel or oxygen. The cockpit SHALL show the scrap counter as the scrap icon followed by its number, and the tutorial highlights it with the scrap cue.

#### Scenario: Run starts with no scrap
- **WHEN** a new run starts from `START` or `PLAY AGAIN`
- **THEN** the ship has 0 scrap

#### Scenario: Mining debris grants scrap
- **WHEN** a laser hit on a mineable debris tile rolls its scrap outcome
- **THEN** scrap increases by 1

#### Scenario: No pickup grants scrap
- **WHEN** the ship moves onto any passable tile
- **THEN** scrap is unchanged

#### Scenario: Only mining adds scrap
- **WHEN** a turn contains only moves, scans and pings
- **THEN** scrap is unchanged
