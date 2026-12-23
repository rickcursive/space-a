# Spec Delta

## MODIFIED Requirements

### Requirement: Salvage parts
Every run SHALL start with zero salvage parts. Entering a fuel or oxygen salvage tile SHALL add exactly one salvage part in addition to restoring the resource (8 fuel or 2 oxygen). Salvage parts SHALL only be spent at the station.

#### Scenario: Run starts with no parts
- **WHEN** a new run starts from `START` or `PLAY AGAIN`
- **THEN** the ship has 0 salvage parts

#### Scenario: Fuel pickup grants a part
- **WHEN** the ship moves onto a fuel salvage tile
- **THEN** fuel increases by 8 and salvage parts increase by 1

#### Scenario: Oxygen pickup grants a part
- **WHEN** the ship moves onto an oxygen salvage tile
- **THEN** oxygen increases by 2 and salvage parts increase by 1
