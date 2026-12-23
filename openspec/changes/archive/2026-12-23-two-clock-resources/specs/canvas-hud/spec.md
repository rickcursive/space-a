# Spec Delta

## MODIFIED Requirements

### Requirement: Execution feedback cues
While a turn executes, the canvas SHALL show a visible cue for each outcome. A blocked move nudges the ship toward the debris and springs it back while the debris tile is revealed and flashes. A scan expands a ring over the eight neighbouring tiles. A salvage pickup shows a rising, fading ghost of the collected resource sprite, a floating gain amount in that resource's colour, and a flash on the affected HUD gauge. The world tick flashes the oxygen gauge as oxygen drops. Cues SHALL last for the duration of their phase and SHALL clear when the turn finishes.

#### Scenario: Blocked move shows a bump cue
- **WHEN** a queued move targets a debris tile
- **THEN** the ship nudges toward that tile and returns, and the debris tile is shown revealed with a flash

#### Scenario: Scan shows an expanding ring
- **WHEN** a queued Scan action executes
- **THEN** a ring expands outward over the eight neighbouring tiles

#### Scenario: Salvage shows a pickup cue
- **WHEN** a move enters a salvage tile
- **THEN** a ghost of that resource's sprite rises and fades on the pickup tile, a floating `+8` (fuel) or `+2` (oxygen) appears in the resource's colour, and the matching HUD gauge flashes

#### Scenario: Tick flashes the gauges
- **WHEN** the world tick phase runs
- **THEN** the oxygen gauge flashes as oxygen drops and the fuel gauge does not flash

#### Scenario: Cues clear after the turn
- **WHEN** the turn's execution finishes
- **THEN** no execution cue remains on screen

## ADDED Requirements

### Requirement: Empty-fuel stall cue
A move attempted with zero fuel SHALL show a stall cue at the ship: the ship nudges toward the target tile and springs back without revealing it, and a rising `NO FUEL` label appears at the ship.

#### Scenario: Stalled move shows a stall cue
- **WHEN** a queued move executes with fuel at zero
- **THEN** the ship nudges toward the target tile and returns without revealing it, and `NO FUEL` rises above the ship

### Requirement: Resource gauges show tank fill
The fuel and oxygen gauges SHALL fill proportionally to the ship's current resource against that resource's starting amount, so a partially depleted tank always shows a partially filled gauge regardless of tank size. The numeric value SHALL still be drawn beside each gauge.

#### Scenario: Half-full tank shows a half-filled gauge
- **WHEN** a resource is at half of its starting amount
- **THEN** its gauge is filled about half way

#### Scenario: Full tank fills the gauge
- **WHEN** a resource is at or above its starting amount
- **THEN** its gauge is completely filled

#### Scenario: Empty tank empties the gauge
- **WHEN** a resource is zero
- **THEN** its gauge has no filled cells
