# Spec Delta

## MODIFIED Requirements

### Requirement: Salvage restores resources
Entering a salvage tile SHALL restore the resource it carries to the ship: a fuel salvage tile restores 8 fuel and an oxygen salvage tile restores 2 oxygen. During real-time resolution the pickup SHALL show a visible cue (a floating amount matching the resource's gain and a flash on the affected HUD gauge).

#### Scenario: Fuel salvage restores fuel
- **WHEN** the ship moves onto a fuel salvage tile
- **THEN** the ship's fuel increases by 8

#### Scenario: Oxygen salvage restores oxygen
- **WHEN** the ship moves onto an oxygen salvage tile
- **THEN** the ship's oxygen increases by 2

#### Scenario: Pickup is shown during resolution
- **WHEN** a queued move enters a salvage tile during turn execution
- **THEN** the pickup cue shows the resource's gain (`+8` for fuel, `+2` for oxygen) at that tile and the affected gauge flashes before the next phase begins
