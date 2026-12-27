# Spec Delta

## ADDED Requirements

### Requirement: Salvage parts from mining
Every run SHALL start with zero salvage parts. A laser hit on mineable debris SHALL add exactly one salvage part with a 50% chance. Salvage parts SHALL only be spent at the station. Moving onto any passable tile SHALL NOT change salvage parts, fuel or oxygen.

#### Scenario: Run starts with no parts
- **WHEN** a new run starts from `START` or `PLAY AGAIN`
- **THEN** the ship has 0 salvage parts

#### Scenario: Mining debris grants a part
- **WHEN** a laser hit on a mineable debris tile rolls its part outcome
- **THEN** salvage parts increase by 1

#### Scenario: No pickup grants a part
- **WHEN** the ship moves onto any passable tile
- **THEN** salvage parts are unchanged

#### Scenario: Only mining adds parts
- **WHEN** a turn contains only moves, scans and pings
- **THEN** salvage parts are unchanged

## REMOVED Requirements

### Requirement: Salvage parts
**Reason**: Fuel and oxygen salvage tiles are removed, so moving onto a pickup no longer grants parts or resources.
**Migration**: Use `Salvage parts from mining` in this delta.
