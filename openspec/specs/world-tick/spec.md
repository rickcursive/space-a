# world-tick Specification

## Purpose

Defines what happens on each world tick: the hooks that drain resources and advance time.

## Requirements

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

### Requirement: Empty fuel stalls the ship
With fuel at zero, a queued move onto a passable tile SHALL leave the ship on its current tile and SHALL NOT enter the target tile, showing a stall cue. A move into debris still resolves as a blocked move and reveals the debris. The run SHALL NOT be lost on the stalled move itself; it is lost at the turn's world tick when fuel or oxygen is zero and the ship is away from the station, as for resource depletion.

#### Scenario: Move with zero fuel stalls
- **WHEN** a queued move onto a passable tile executes while fuel is zero and the ship is not on the station tile
- **THEN** the ship stays on its current tile, does not consume fuel, and a stall cue is shown at the ship

#### Scenario: Move into debris at zero fuel is a blocked move
- **WHEN** a queued move at zero fuel targets a debris tile
- **THEN** the ship stays in place, the debris tile is revealed, and the move resolves as a blocked move rather than a stall

#### Scenario: Stall away from the station loses at the tick
- **WHEN** a turn ends with fuel at zero and the ship away from the station tile
- **THEN** the run is lost and the result screen shows `GAME OVER`

#### Scenario: Stalled move on the station is safe
- **WHEN** a stalled move leaves the ship on its current tile and that tile is on the station footprint, without having entered the footprint this turn
- **THEN** the docking tick does not lose the run and the station screen does not open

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
