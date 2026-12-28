# Spec Delta

## MODIFIED Requirements

### Requirement: Resource gauges show tank fill
The fuel and oxygen gauges SHALL fill proportionally to the ship's current resource against its current maximum (the starting amount raised by owned tank upgrades), so a partially depleted tank always shows a partially filled gauge regardless of tank size. The numeric value SHALL still be drawn beside each gauge.

#### Scenario: Half-full tank shows a half-filled gauge
- **WHEN** a resource is at half of its current maximum
- **THEN** its gauge is filled about half way

#### Scenario: Full tank fills the gauge
- **WHEN** a resource is at or above its current maximum
- **THEN** its gauge is completely filled

#### Scenario: Empty tank empties the gauge
- **WHEN** a resource is zero
- **THEN** its gauge has no filled cells

#### Scenario: Upgraded tank rescales the gauge
- **WHEN** a fuel tank upgrade raises maximum fuel from 42 to 46 while current fuel is 30, taking current fuel to 34
- **THEN** the fuel gauge is drawn filled proportionally to 34 of 46
