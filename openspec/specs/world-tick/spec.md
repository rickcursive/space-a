# world-tick Specification

## Purpose

Defines what happens on each world tick: the hooks that drain resources and advance time.

## Requirements

### Requirement: Fuel hook
On every world tick, ship fuel SHALL decrease by one.

#### Scenario: Tick consumes fuel
- **WHEN** a turn resolves and the world ticks
- **THEN** fuel is reduced by one

### Requirement: Oxygen hook
On every world tick, ship oxygen SHALL decrease by one.

#### Scenario: Tick consumes oxygen
- **WHEN** a turn resolves and the world ticks
- **THEN** oxygen is reduced by one

### Requirement: Resource floor
Fuel and oxygen SHALL not fall below zero.

#### Scenario: Resource clamps at zero
- **WHEN** a world tick occurs with fuel or oxygen already at zero
- **THEN** the value stays at zero
