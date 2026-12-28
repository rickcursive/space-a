# Spec Delta

## ADDED Requirements

### Requirement: Tanks never exceed capacity
Current fuel and oxygen SHALL never exceed the ship's current tank maximum (the starting amount raised by owned tank upgrade levels). Every gain from mining ice SHALL be capped at the remaining room in that tank, so a hit that rolls more than the room left lands exactly at the maximum. Restoring a saved run SHALL clamp the stored fuel and oxygen to the current maxima.

#### Scenario: Ice yield is limited by remaining room
- **WHEN** a laser hit on ice rolls 4 fuel while fuel is 2 below its maximum
- **THEN** fuel becomes the maximum and no more

#### Scenario: Ice yield at full tank is not added
- **WHEN** a laser hit on ice rolls fuel or oxygen while that tank is already at its maximum
- **THEN** that tank stays at its maximum

#### Scenario: Restored save is clamped to the tank cap
- **WHEN** a saved run holds fuel or oxygen above the current tank maximum
- **THEN** the restored run's fuel or oxygen is clamped to the maximum
