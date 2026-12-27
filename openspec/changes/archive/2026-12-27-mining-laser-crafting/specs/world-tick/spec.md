# Spec Delta

## MODIFIED Requirements

### Requirement: Fuel per move
Ship fuel SHALL decrease by one for each successful ship move. Scanning, a move blocked by debris, and a stalled move SHALL NOT consume fuel. The world tick SHALL NOT change fuel. Executing `Laser` SHALL NOT consume fuel.

#### Scenario: Successful move consumes fuel
- **WHEN** a queued move moves the ship onto a passable tile
- **THEN** fuel is reduced by one

#### Scenario: Blocked move costs no fuel
- **WHEN** a queued move targets a debris tile
- **THEN** fuel is unchanged

#### Scenario: Scan costs no fuel
- **WHEN** a queued Scan action executes
- **THEN** fuel is unchanged

#### Scenario: Laser costs no fuel
- **WHEN** a queued Laser action executes
- **THEN** fuel is unchanged

#### Scenario: Tick leaves fuel unchanged
- **WHEN** a turn's world tick runs
- **THEN** fuel is not changed by the tick
